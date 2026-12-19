// Recalculo automatico da rota (CONTRATO.md desta pasta, secao 10.11). Pedido do dono em 2026-11-28: "garanta que quando
// eu for executar o levelling de LW, a ferramenta vai recalcular a rota, caso necessario".
// A tarefa "GMS WoW Rota Auto" (rota-auto-tarefa.ps1) roda este script a cada minuto, sem janela. Quando o CompraForever.lua
// da SavedVariables tem um Full mais novo que a fonte do rotas.json (e de ate 6 horas, o prazo do comFullCompra), ele roda
// o estimativas.mjs com o --ate, os --marcos, o --treino-ate e o credito do rotas.json de agora; o Dados.lua novo entra no
// jogo no /reload seguinte. Depois grava a tabela dos materiais (materiais.mjs) em relatorios\ e uma linha no registro.md
// do jogador ativo.
// Uso: node rota-auto.mjs [--simular] [--forcar]
//   --simular: so diz o que faria, sem rodar nem gravar nada.
//   --forcar:  roda mesmo sem Full novo (com o Full de agora, se ainda valer; senao, a foto publica).
// Saida: uma linha "ROTA-AUTO <motivo> ...". Codigo 0 (feito ou nada a fazer), 1 (outra rodada em andamento), 2 (sem
// rotas.json ou sem a pasta SavedVariables), 3 (a conta falhou ou nao leu o Full).
// Exporta decidir() para testes\testar-rota-auto.mjs.
import { spawnSync } from 'node:child_process';
import { appendFileSync, closeSync, existsSync, mkdirSync, openSync, readFileSync, renameSync, statSync, unlinkSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { DADOS, jogadorAtivo, pastaSavedVariables } from './comum.mjs';
import { lerFullCompra } from './baixar-precos.mjs';
import { tabelaMateriais } from './materiais.mjs';

const AQUI = path.dirname(fileURLToPath(import.meta.url));
export const JANELA_FULL = 21600;   // o Full vale 6 horas na conta (comFullCompra)
export const MAX_TENTATIVAS = 3;    // o mesmo Full que nao entrou na rota: tenta de novo nas 3 rodadas seguintes e para
const TRAVA_VELHA = 15 * 60;        // trava com mais de 15 minutos e de uma rodada que morreu
const ARQ_ROTAS = path.join(DADOS, 'rotas.json');
const ARQ_ESTADO = path.join(DADOS, 'rota-auto.json');
const ARQ_TRAVA = path.join(DADOS, 'rota-auto.lock');
const ARQ_LOG = path.join(DADOS, 'rota-auto.log');
const RELATORIOS = path.join(DADOS, 'relatorios');

// Decisao pura. full: { em } ou null; fonte: a do rotas.json ({ tipo, em }) ou null; estado: { full, tentativas } ou null.
// Devolve { rodar, motivo }: motivo e sem-full, full-velho, rota-em-dia, desistiu, full-novo ou forcado.
export function decidir({ full, fonte, estado, agora, forcar = false }) {
  if (forcar) return { rodar: true, motivo: 'forcado' };
  if (!full || typeof full.em !== 'number') return { rodar: false, motivo: 'sem-full' };
  if (agora - full.em > JANELA_FULL) return { rodar: false, motivo: 'full-velho' };
  if (fonte && typeof fonte.em === 'number' && fonte.em >= full.em) return { rodar: false, motivo: 'rota-em-dia' };
  if (estado && estado.full === full.em && (estado.tentativas ?? 0) >= MAX_TENTATIVAS) return { rodar: false, motivo: 'desistiu' };
  return { rodar: true, motivo: 'full-novo' };
}

// Argumentos do estimativas.mjs a partir do rotas.json de agora (a mesma conta, so com os precos novos).
export function argsDaRota(r) {
  const a = ['--ate', String(r?.ate ?? 225), '--marcos', (Array.isArray(r?.marcos) && r.marcos.length ? r.marcos : [150]).join(',')];
  if (r?.treinoAte != null) a.push('--treino-ate', String(r.treinoAte));
  if (r?.credito === false) a.push('--sem-credito');
  // A escolha da receita (secao 6.6): a mesma da rota de agora; rota sem o campo e de antes de 2026-11-28 e fica no padrao.
  if (r && Object.prototype.hasOwnProperty.call(r, 'confianca')) a.push('--confianca', String(r.confianca ?? 0));
  // A especializacao (legado.mjs, 2026-12-18): receita de padrao com especializacao so entra com a magia aqui.
  if (Array.isArray(r?.especializacao) && r.especializacao.length) a.push('--especializacao', r.especializacao.join(','));
  // Receita tirada da conta por escolha do dono (legado.mjs --sem-receita, 2026-12-18): fica fora tambem no recalculo.
  if (Array.isArray(r?.semReceita) && r.semReceita.length) a.push('--sem-receita', r.semReceita.join(','));
  // A folga de compra (secao 10.14): a mesma da rota de agora; rota sem o campo e de antes da folga e fica no padrao (99).
  a.push('--folga', String(r?.folga ?? 99));
  return a;
}

const p2 = (v) => String(v).padStart(2, '0');
const hora = (s) => { const d = new Date(s * 1000); return `${p2(d.getDate())}/${p2(d.getMonth() + 1)} ${p2(d.getHours())}:${p2(d.getMinutes())}`; };
const carimbo = (d = new Date()) => `${d.getFullYear()}-${p2(d.getMonth() + 1)}-${p2(d.getDate())} ${p2(d.getHours())}:${p2(d.getMinutes())}`;
const lerJsonOu = (arq, padrao) => { try { return JSON.parse(readFileSync(arq, 'utf8')); } catch { return padrao; } };
const gravarJson = (arq, obj) => { writeFileSync(arq + '.tmp', JSON.stringify(obj, null, 2)); renameSync(arq + '.tmp', arq); };

function log(texto) {
  try {
    if (existsSync(ARQ_LOG) && statSync(ARQ_LOG).size > 512 * 1024) {
      const t = readFileSync(ARQ_LOG, 'utf8');
      writeFileSync(ARQ_LOG, t.slice(t.length - 256 * 1024));
    }
    appendFileSync(ARQ_LOG, texto.endsWith('\n') ? texto : texto + '\n');
  } catch { /* log nunca derruba a rodada */ }
}

function registrar(linha) {
  const j = jogadorAtivo();
  if (!j) return;
  const arq = path.join(j.pasta, 'estado', 'registro.md');
  try { if (existsSync(path.dirname(arq))) appendFileSync(arq, `- ${carimbo()} | rota-auto | compraforever | ${linha}\n`); } catch { /* idem */ }
}

function pegarTrava(agora) {
  try {
    closeSync(openSync(ARQ_TRAVA, 'wx'));
    return true;
  } catch {
    try {
      if (agora - Math.floor(statSync(ARQ_TRAVA).mtimeMs / 1000) > TRAVA_VELHA) {
        unlinkSync(ARQ_TRAVA);
        closeSync(openSync(ARQ_TRAVA, 'wx'));
        return true;
      }
    } catch { /* outra rodada pegou */ }
    return false;
  }
}

async function principal() {
  const simular = process.argv.includes('--simular');
  const forcar = process.argv.includes('--forcar');
  const agora = Math.floor(Date.now() / 1000);
  if (!existsSync(ARQ_ROTAS)) { console.log('ROTA-AUTO sem-rotas (rode o estimativas.mjs uma vez)'); return 2; }
  let pasta;
  try { pasta = await pastaSavedVariables(); } catch (e) { console.log(`ROTA-AUTO sem-savedvariables ${e.message}`); return 2; }
  let texto = null;
  try { texto = readFileSync(path.join(pasta, 'CompraForever.lua'), 'utf8'); } catch { /* sem o arquivo: sem Full */ }
  const full = texto ? lerFullCompra(texto) : null;
  const rotas = lerJsonOu(ARQ_ROTAS, null);
  const estado = lerJsonOu(ARQ_ESTADO, {});
  const d = decidir({ full: full && full.em ? full : null, fonte: rotas?.fonte, estado, agora, forcar });
  const resumo = `full=${full?.em ? hora(full.em) : '-'} rota=${rotas?.fonte?.em ? hora(rotas.fonte.em) : '-'}`;
  if (simular) { console.log(`ROTA-AUTO ${d.motivo} rodaria=${d.rodar ? 'sim' : 'nao'} ${resumo}`); return 0; }
  if (!d.rodar) {
    gravarJson(ARQ_ESTADO, { ...estado, visto: agora, motivo: d.motivo });
    console.log(`ROTA-AUTO ${d.motivo} ${resumo}`);
    return 0;
  }
  if (!pegarTrava(agora)) { console.log('ROTA-AUTO ocupado (outra rodada em andamento)'); return 1; }
  try {
    const args = argsDaRota(rotas);
    log(`=== ${carimbo()} ${d.motivo} ${resumo}: node estimativas.mjs ${args.join(' ')}`);
    const r = spawnSync(process.execPath, [path.join(AQUI, 'estimativas.mjs'), ...args], { cwd: AQUI, encoding: 'utf8', timeout: 8 * 60 * 1000 });
    log((r.stdout || '') + (r.stderr || ''));
    const codigo = r.status ?? 3;
    const depois = lerJsonOu(ARQ_ROTAS, null);
    // So no full-novo o Full tem de ter entrado na rota (no forcado vale o que a conta escolheu).
    const entrou = d.motivo !== 'full-novo' || (depois?.fonte?.em ?? 0) >= full.em;
    const mesmo = estado.full === full?.em;
    const tentativas = codigo === 0 && entrou ? 0 : (mesmo ? (estado.tentativas ?? 0) : 0) + 1;
    let materiais = null;
    if (codigo === 0) {
      mkdirSync(RELATORIOS, { recursive: true });
      const nome = `rota-materiais-${carimbo().replace(/[- :]/g, '').replace(/^(\d{8})(\d{4})$/, '$1-$2')}.md`;
      materiais = path.join(RELATORIOS, nome);
      const corpo = `# Materiais da rota, recalculada em ${carimbo()} (${d.motivo})\n\n${tabelaMateriais(depois)}\n`;
      writeFileSync(materiais, corpo);
      writeFileSync(path.join(RELATORIOS, 'rota-materiais-ultima.md'), corpo);
    }
    gravarJson(ARQ_ESTADO, { full: full?.em ?? null, tentativas, visto: agora, motivo: d.motivo, ultimaRodada: agora, codigo, entrou, materiais });
    registrar(`motivo=${d.motivo} ${resumo} codigo=${codigo} entrou=${entrou ? 'sim' : 'nao'}${materiais ? ` materiais=${materiais}` : ''}`);
    if (codigo !== 0 || !entrou) {
      console.log(`ROTA-AUTO falhou codigo=${codigo} entrou=${entrou ? 'sim' : 'nao'} tentativa=${tentativas}/${MAX_TENTATIVAS} (log em ${ARQ_LOG})`);
      return 3;
    }
    console.log(`ROTA-AUTO recalculada ${resumo} -> rota=${hora(depois.fonte.em)}; de um /reload no jogo. Materiais: ${materiais}`);
    return 0;
  } finally {
    try { unlinkSync(ARQ_TRAVA); } catch { /* ja saiu */ }
  }
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(await principal());

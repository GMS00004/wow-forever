// Testes da folga de compra (CONTRATO.md desta pasta, secao 10.14): lerFolga, craftsComFolga (A) e creditarIntermediarios
// de ponta a ponta (B) contra os casos de ouro de casos-folga.json, em cada nivel (0, 90, 95, 99, 99.9).
// Saida: linhas "FALHA ..." e o resumo "testar-folga: casos=N erros=E"; codigo 1 com erro. Uso: node testes/testar-folga.mjs
import { readFileSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { craftsComFolga, lerFolga, NIVEIS_FOLGA, FOLGA_PADRAO } from '../folga.mjs';
import { creditarIntermediarios } from '../legado.mjs';

const AQUI = path.dirname(fileURLToPath(import.meta.url));
let casos = 0;
let erros = 0;
const falha = (m) => { erros++; console.log(`FALHA ${m}`); };
const igual = (nome, real, esperado) => {
  casos++;
  if (JSON.stringify(real) !== JSON.stringify(esperado)) falha(`${nome}: ${JSON.stringify(real)} (esperado ${JSON.stringify(esperado)})`);
};

// ---------- lerFolga ----------
igual('lerFolga 0.99', lerFolga('0.99'), 99);
igual('lerFolga 99', lerFolga('99'), 99);
igual('lerFolga 0.999', lerFolga('0.999'), 99.9);
igual('lerFolga 99.9', lerFolga('99.9'), 99.9);
igual('lerFolga 0', lerFolga('0'), 0);
igual('lerFolga 0.9', lerFolga('0.9'), 90);
igual('lerFolga 95', lerFolga('95'), 95);
let erro = null;
try { lerFolga('97'); } catch (e) { erro = e; }
igual('lerFolga 97 lanca Error com a lista', erro instanceof Error && NIVEIS_FOLGA.every((n) => erro.message.includes(String(n))), true);
erro = null;
try { lerFolga('abc'); } catch (e) { erro = e; }
igual('lerFolga texto lanca Error', erro instanceof Error, true);
igual('constantes', [NIVEIS_FOLGA, FOLGA_PADRAO], [[0, 90, 95, 99, 99.9], 99]);

// ---------- casos de ouro ----------
const arquivo = JSON.parse(readFileSync(path.join(AQUI, 'casos-folga.json'), 'utf8'));

const chance = (r, x) => {
  const pontos = r.pontos ?? 1;
  if (pontos <= 0) return 0;
  if (x < r.amarela) return 1;
  if (x >= r.cinza) return 0;
  return Math.min(1, Math.max(0, (r.cinza - x) / (r.cinza - r.amarela)));
};

// A: os pacotes do caso, um por pericia do passo.
function pacotesDe(caso, comCredito) {
  const s = Math.max(caso.s ?? caso.de, caso.de);
  const ate = Math.min(caso.ate, caso.corte ?? caso.ate);
  const out = [];
  for (let x = s; x < ate; x++) {
    const lista = [{ k: 1, c: chance(caso.principal, x), p: caso.principal.pontos ?? 1 }];
    if (comCredito) for (const f of caso.inter ?? []) lista.push({ k: f.num / f.den, c: chance(f, x), p: f.pontos ?? 1 });
    out.push(lista);
  }
  return out;
}

// B: uma rota de um passo e as receitas/custos sinteticos do caso (intermediarios iniciais de fonte F).
function montarB(caso, comInter) {
  const s = Math.max(caso.s ?? caso.de, caso.de);
  const ate = Math.min(caso.ate, caso.corte ?? caso.ate);
  const inter = comInter ? (caso.inter ?? []) : [];
  const principal = { magia: 1, nome: 'Principal', produto: { id: 900, qtd: 1 }, reagentes: inter.map((f, i) => ({ id: 100 + i, qtd: f.num })), amarela: caso.principal.amarela, cinza: caso.principal.cinza, pontos: caso.principal.pontos ?? 1, inicial: true, itemReceita: null };
  const fabricadas = inter.map((f, i) => ({ magia: 10 + i, nome: `Inter ${i}`, produto: { id: 100 + i, qtd: f.den }, reagentes: [], amarela: f.amarela, cinza: f.cinza, pontos: f.pontos ?? 1, inicial: true, itemReceita: null }));
  const receitas = { esquema: 2, receitas: [principal, ...fabricadas], itens: {} };
  const custos = { fonte: (id) => { const i = Number(id) - 100; return i >= 0 && i < fabricadas.length ? { letra: 'F', receita: fabricadas[i] } : { letra: 'L' }; } };
  const rota = { de: s, ate, chegou: ate, parou: null, passos: [{ magia: 1, nome: 'Principal', de: s, ate, crafts: 777, esperado: 0 }], totais: { crafts: 777 } };
  return { receitas, custos, rota };
}

for (const caso of arquivo.casos) {
  const esp = caso.esperado;
  const credito = caso.credito !== false;
  for (const nivel of NIVEIS_FOLGA) {
    const rotulo = `${caso.id} folga ${nivel}`;
    const alvo = esp.quebrado ? null : { media: esp.media, n: nivel === 0 ? esp.media : esp.niveis[String(nivel)].n };
    // A: craftsComFolga direto
    const a = craftsComFolga(pacotesDe(caso, credito), nivel);
    igual(`A ${rotulo}`, a === null ? null : { media: a.media, n: a.n }, alvo);
    // B: creditarIntermediarios de ponta a ponta (credito desligado: sem intermediarios)
    const { receitas, custos, rota } = montarB(caso, credito);
    const b = creditarIntermediarios(receitas, rota, custos, { folga: nivel });
    const p = b.passos[0];
    if (alvo === null) igual(`B ${rotulo} (quebrado fica como estava)`, p.crafts, 777);
    else igual(`B ${rotulo}`, { media: p.media, n: p.crafts, total: b.totais.crafts }, { media: alvo.media, n: alvo.n, total: alvo.n });
  }
}

console.log(`testar-folga: casos=${casos} erros=${erros}`);
process.exit(erros > 0 ? 1 : 0);

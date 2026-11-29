// Testes do gerador de notas (notas.mjs) e da aba Notes do GuiaForever.
// Uso: node testar-notas.mjs   Saida: 0 tudo ok; 1 com falha.
import { mkdtempSync, writeFileSync, readFileSync, rmSync, mkdirSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { tmpdir } from 'node:os';
import { fileURLToPath } from 'node:url';
import { spawnSync } from 'node:child_process';
import { createRequire } from 'node:module';
import { mdParaNota, luaStr, gerarLua, gerarToc, lerNotas, limpar } from './notas.mjs';

const aqui = dirname(fileURLToPath(import.meta.url));
const require = createRequire(import.meta.url);
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require('fengari');

let falhas = 0;
const caso = (nome, ok, detalhe = '') => {
  console.log(`${ok ? 'ok   ' : 'FALHA'} ${nome}${ok ? '' : ' ' + detalhe}`);
  if (!ok) falhas++;
};
const igual = (nome, a, b) => caso(nome, JSON.stringify(a) === JSON.stringify(b), `veio ${JSON.stringify(a)}, esperado ${JSON.stringify(b)}`);

// 1. markdown -> blocos
const md = readFileSync(join(aqui, 'casos-notas', '2026-01-02-exemplo.md'), 'utf8');
const n = mdParaNota(md, '2026-01-02-exemplo.md');
igual('N1 id do nome do arquivo', n.id, '2026-01-02-exemplo');
igual('N2 data do nome do arquivo', n.data, '2026-01-02');
igual('N3 titulo da primeira linha', n.titulo, 'Exemplo: rota de teste');
igual('N4 paragrafo junta as linhas', n.blocos[0], { t: 'nota', s: 'Primeiro parágrafo, com acento e "aspas" que continua na linha de baixo.' });
igual('N5 secao', n.blocos[1], { t: 'sec', s: 'Seção com tabela' });
igual('N6 tabela: cabecalho', n.blocos[2].colunas, ['Quest', 'Nível', 'Onde']);
igual('N7 tabela: sem a linha de tracos, marcacao limpa', n.blocos[2].linhas.slice(0, 2), [['Uma quest', '30', 'Booty Bay 27, 77'], ['Outra \\ barra', '34', 'Southshore']]);
igual('N8 tabela: 7 linhas', n.blocos[2].linhas.length, 7);
igual('N9 passo numerado vira paragrafo e junta a linha recuada', n.blocos[4], { t: 'nota', s: '1. Primeiro passo que continua recuado.' });
igual('N10 sete passos', n.blocos.filter((b) => /^\d+\. /.test(b.s || '')).length, 7);
igual('N11 item solto vira paragrafo', n.blocos[n.blocos.length - 1], { t: 'nota', s: 'item solto vira parágrafo' });
igual('N12 sem titulo usa o nome', mdParaNota('so texto', '2026-02-03-Ã§ x.md').titulo, '2026-02-03-Ã§ x');
igual('N13 id so com a-z, 0-9 e hifen', mdParaNota('x', 'Ação Nova!.md').id, 'a-o-nova');
igual('N14 limpar link, negrito e crase', limpar('**a** `b` [c](http://d)'), 'a b c');

// 2. texto Lua so com ASCII
const s = luaStr('á"\\\nz');
caso('L1 luaStr so ASCII', /^[\x20-\x7e]*$/.test(s), s);
igual('L2 luaStr escapa', s, '"\\195\\161\\"\\\\\\010z"');
igual('L3 \\ddd sempre com 3 digitos (nao come o digito seguinte)', luaStr('á1'), '"\\195\\1611"');

// 3. o Lua gerado carrega e devolve o mesmo texto
const notas = [n, mdParaNota('# Segunda\n\ntexto', '2026-01-01-segunda.md')];
const codigo = gerarLua(notas, '2026-01-02 10:00');
caso('L4 Lua gerado so com ASCII', /^[\x00-\x7f]*$/.test(codigo));
const L = lauxlib.luaL_newstate();
lualib.luaL_openlibs(L);
const st = lauxlib.luaL_dostring(L, to_luastring(codigo + `
local n = GuiaForeverNotas.lista[1]
return n.titulo .. "|" .. n.blocos[1].s .. "|" .. n.blocos[3].linhas[2][1] .. "|" .. #GuiaForeverNotas.lista .. "|" .. n.blocos[3].colunas[2]`));
const volta = st === 0 ? Buffer.from(lua.lua_tostring(L, -1)).toString('utf8') : `erro: ${to_jsstring(lua.lua_tostring(L, -1))}`;
igual('L5 ida e volta pelo Lua', volta, 'Exemplo: rota de teste|Primeiro parágrafo, com acento e "aspas" que continua na linha de baixo.|Outra \\ barra|2|Nível');
caso('L6 TOC com a Interface pedida e o .lua', gerarToc(16001).includes('## Interface: 16001') && gerarToc(16001).includes('GuiaForeverNotas.lua'));

// 4. leitura da pasta: a mais nova primeiro, LEIA-ME fora
const tmp = mkdtempSync(join(tmpdir(), 'notas-'));
try {
  const pasta = join(tmp, 'notas');
  mkdirSync(pasta);
  writeFileSync(join(pasta, '2026-01-01-a.md'), '# A');
  writeFileSync(join(pasta, '2026-03-01-b.md'), '# B');
  writeFileSync(join(pasta, 'LEIA-ME.md'), '# nao e nota');
  igual('P1 ordem e LEIA-ME fora', lerNotas(pasta).map((x) => x.titulo), ['B', 'A']);
  igual('P2 pasta que nao existe', lerNotas(join(tmp, 'nada')), []);

  // 5. a aba Notes desenhada no banco da janela, com e sem notas
  const arq = join(tmp, 'GuiaForeverNotas.lua');
  writeFileSync(arq, codigo);
  const banco = (extra) => spawnSync(process.execPath, [join(aqui, 'rodar-janela.mjs'), '--estrito', '--desenhar', '--abas', 'notas', ...extra], { encoding: 'utf8' });
  const com = banco(['--notas', arq]);
  caso('J1 aba com notas: sem erro nem aviso', com.status === 0 && /RESUMO erros=0 avisos=0/.test(com.stdout), (com.stdout || '').split('\n').filter((l) => /ERRO|AVISO|RESUMO|CARGA/.test(l)).join(' | '));
  // os blocos que a aba entregou ao desenhista (visual\real.json): nota inteira, sem "Show N more"
  const duas = (JSON.parse(readFileSync(join(aqui, 'visual', 'real.json'), 'utf8')).blocos.notas || [])[0] || {};
  const det = duas.detalhe || [];
  const tab = det.find((b) => b.t === 'tabela') || {};
  caso('J2 duas com a nota escolhida e o titulo', duas.t === 'duas' && duas.atual === '2026-01-02-exemplo' && det[0]?.t === 'titulo' && det[0]?.s === 'Exemplo: rota de teste');
  caso('J3 secoes sem limite curto (passam do 7 passos)', det.filter((b) => b.t === 'sec').every((b) => b.limite >= 7) && det.filter((b) => b.t === 'sec').length === 2);
  caso('J4 tabela inteira (limite = 7 linhas) com a barra preservada', tab.limite === 7 && tab.linhas?.[1]?.celulas?.[0] === 'Outra \\ barra');
  caso('J5 os 7 passos chegam ao desenho', det.filter((b) => b.t === 'nota' && /^\d+\. /.test(b.s)).length === 7);
  const sem = banco([]);
  caso('J6 aba sem notas: aviso de vazio, sem erro', sem.status === 0 && /RESUMO erros=0 avisos=0/.test(sem.stdout));
} finally {
  rmSync(tmp, { recursive: true, force: true });
}

console.log(`NOTAS-TESTES falhas=${falhas}`);
process.exitCode = falhas ? 1 : 0;

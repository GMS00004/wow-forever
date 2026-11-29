// Notas do jogador para a aba Notes do GuiaForever (janela J). Le <jogador>/notas/*.md e grava o addon
// privado <jogador>/addons/GuiaForeverNotas (um .toc e um .lua so com ASCII), que define a global
// GuiaForeverNotas lida pelo GuiaForever/Notas.lua. A pasta do addon fica ligada ao AddOns por junction
// (ferramentas/dev-link.ps1), entao uma nota nova vale com /reload. Contrato: GuiaForever/ARQUITETURA.md,
// secao 14.
//
// Uso: node notas.mjs [--jogador <pasta do jogador>] [--saida <pasta do addon>]
// Saida: 0 ok; 2 sem jogador ativo; 3 erro de arquivo.
//
// Markdown aceito (o resto vira paragrafo): "# Titulo" na primeira linha (senao, o nome do arquivo);
// "## Secao" ou "### Secao"; tabela de linhas com "|" (a primeira e o cabecalho, a de tracos some);
// "1. passo" (continua nas linhas recuadas de baixo; vira paragrafo "1. ..."); "- item" vira paragrafo proprio; linha em branco
// fecha o paragrafo. Negrito, crase e link [texto](url) perdem a marcacao. O nome do arquivo
// AAAA-MM-DD-assunto.md da a data e a ordem (a mais nova primeiro).
import { readFileSync, writeFileSync, readdirSync, existsSync, mkdirSync, renameSync } from 'node:fs';
import { join, basename, dirname } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { jogadorAtivo } from '../pregao/comum.mjs';

const aqui = dirname(fileURLToPath(import.meta.url));
const TOC_GUIA = join(aqui, '..', '..', 'addons-proprios', 'GuiaForever', 'GuiaForever.toc');
export const NOME_ADDON = 'GuiaForeverNotas';

// Texto inline sem marcacao de markdown
export function limpar(s) {
  return String(s)
    .replace(/\[([^\]]*)\]\([^)]*\)/g, '$1')
    .replace(/\*\*|__/g, '')
    .replace(/`/g, '')
    .replace(/\s+/g, ' ')
    .trim();
}

const celulas = (linha) => {
  let t = linha.trim();
  if (t.startsWith('|')) t = t.slice(1);
  if (t.endsWith('|')) t = t.slice(0, -1);
  return t.split('|').map(limpar);
};
const ehSeparador = (linha) => /^\|?\s*:?-{2,}:?\s*(\|\s*:?-{2,}:?\s*)*\|?\s*$/.test(linha.trim());

// Um arquivo .md vira { id, titulo, data, blocos }. Funcao pura.
export function mdParaNota(texto, nomeArquivo) {
  const base = basename(nomeArquivo).replace(/\.md$/i, '');
  const id = base.toLowerCase().replace(/[^a-z0-9-]+/g, '-').replace(/^-+|-+$/g, '') || 'nota';
  const data = (base.match(/^(\d{4}-\d{2}-\d{2})/) || [])[1] || null;
  const linhas = String(texto).replace(/^﻿/, '').split(/\r?\n/);
  let titulo = null;
  const blocos = [];
  let paragrafo = [];
  let itemAberto = null;
  let tabela = null;

  const fecharParagrafo = () => {
    if (paragrafo.length) blocos.push({ t: 'nota', s: limpar(paragrafo.join(' ')) });
    paragrafo = [];
  };
  // passo numerado vira paragrafo com o numero na frente (texto livre fica fora da regra C6 da janela)
  const fecharItem = () => { if (itemAberto) blocos.push({ t: 'nota', s: `${itemAberto.n}. ${limpar(itemAberto.s)}` }); itemAberto = null; };
  const fecharTabela = () => { if (tabela && tabela.colunas.length) blocos.push(tabela); tabela = null; };
  const fecharTudo = () => { fecharParagrafo(); fecharItem(); fecharTabela(); };

  for (const bruta of linhas) {
    const linha = bruta.replace(/\s+$/, '');
    const t = linha.trim();
    if (!titulo && !blocos.length && !paragrafo.length && /^#\s+/.test(t)) { titulo = limpar(t.replace(/^#\s+/, '')); continue; }
    if (t.startsWith('|')) {
      fecharParagrafo(); fecharItem();
      if (ehSeparador(t)) continue;
      if (!tabela) tabela = { t: 'tabela', colunas: celulas(t), linhas: [] };
      else tabela.linhas.push(celulas(t));
      continue;
    }
    fecharTabela();
    if (!t) { fecharParagrafo(); fecharItem(); continue; }
    let m;
    if ((m = t.match(/^#{2,6}\s+(.*)$/))) { fecharTudo(); blocos.push({ t: 'sec', s: limpar(m[1]) }); continue; }
    if ((m = t.match(/^(\d+)[.)]\s+(.*)$/))) { fecharParagrafo(); fecharItem(); itemAberto = { n: Number(m[1]), s: m[2] }; continue; }
    if ((m = t.match(/^[-*]\s+(.*)$/))) { fecharParagrafo(); fecharItem(); blocos.push({ t: 'nota', s: limpar(m[1]) }); continue; }
    if (itemAberto && /^\s/.test(linha)) { itemAberto.s += ' ' + t; continue; }
    fecharItem();
    paragrafo.push(t);
  }
  fecharTudo();
  return { id, titulo: titulo || base, data, blocos };
}

// Texto Lua entre aspas so com ASCII: bytes fora de 32..126 viram \ddd (sempre 3 digitos)
export function luaStr(s) {
  let r = '"';
  for (const b of Buffer.from(String(s), 'utf8')) {
    if (b === 0x5c) r += '\\\\';
    else if (b === 0x22) r += '\\"';
    else if (b >= 32 && b <= 126) r += String.fromCharCode(b);
    else r += '\\' + String(b).padStart(3, '0');
  }
  return r + '"';
}

const luaBloco = (b) => {
  const campos = [`t = ${luaStr(b.t)}`];
  if (b.t === 'tabela') {
    campos.push(`colunas = { ${b.colunas.map(luaStr).join(', ')} }`);
    campos.push(`linhas = {\n${b.linhas.map((l) => `        { ${l.map(luaStr).join(', ')} },`).join('\n')}\n      }`);
  } else {
    if (b.nivel !== undefined) campos.push(`nivel = ${Number(b.nivel)}`);
    campos.push(`s = ${luaStr(b.s)}`);
  }
  return `      { ${campos.join(', ')} },`;
};

// Lua do addon de notas. Funcao pura (a hora vem de fora).
export function gerarLua(notas, em) {
  const partes = [
    '-- Gerado por ferramentas/guia/notas.mjs. Nao edite: escreva em <jogador>/notas/*.md e rode o gerador.',
    'GuiaForeverNotas = {',
    `  em = ${luaStr(em)},`,
    '  lista = {',
  ];
  for (const n of notas) {
    partes.push(`    { id = ${luaStr(n.id)}, titulo = ${luaStr(n.titulo)}, data = ${n.data ? luaStr(n.data) : 'nil'}, blocos = {`);
    for (const b of n.blocos) partes.push(luaBloco(b));
    partes.push('    } },');
  }
  partes.push('  },', '}', '');
  return partes.join('\n');
}

export function gerarToc(interfaceNum) {
  return [
    `## Interface: ${interfaceNum}`,
    '## Title: GuiaForever Notes',
    '## Notes: Notes the modder wrote for you, shown in the GuiaForever window (J, Notes tab).',
    '## Author: wow-modder',
    '## Version: 1.0',
    `${NOME_ADDON}.lua`,
    '',
  ].join('\n');
}

// Todas as notas da pasta, a mais nova primeiro (pelo nome do arquivo)
export function lerNotas(pasta) {
  if (!existsSync(pasta)) return [];
  return readdirSync(pasta).filter((f) => /\.md$/i.test(f) && !/^leia-me\.md$/i.test(f)).sort().reverse()
    .map((f) => mdParaNota(readFileSync(join(pasta, f), 'utf8'), f));
}

const gravar = (arq, texto) => { writeFileSync(arq + '.tmp', texto); renameSync(arq + '.tmp', arq); };

function main(argv) {
  const opc = (f) => { const i = argv.indexOf(f); return i >= 0 ? argv[i + 1] : undefined; };
  const pastaJogador = opc('--jogador') || jogadorAtivo()?.pasta;
  if (!pastaJogador) { console.log('PREREQ sem jogador ativo (jogador-ativo.txt) e sem --jogador'); return 2; }
  const saida = opc('--saida') || join(pastaJogador, 'addons', NOME_ADDON);
  const interfaceNum = (readFileSync(TOC_GUIA, 'utf8').match(/^## Interface:\s*(\d+)/m) || [])[1];
  if (!interfaceNum) { console.log(`ERRO sem "## Interface" em ${TOC_GUIA}`); return 3; }
  const notas = lerNotas(join(pastaJogador, 'notas'));
  const em = new Date().toISOString().slice(0, 16).replace('T', ' ');
  mkdirSync(saida, { recursive: true });
  gravar(join(saida, `${NOME_ADDON}.toc`), gerarToc(interfaceNum));
  gravar(join(saida, `${NOME_ADDON}.lua`), gerarLua(notas, em));
  for (const n of notas) console.log(`NOTA id=${n.id} blocos=${n.blocos.length}`);
  console.log(`NOTAS n=${notas.length} pasta=${saida} interface=${interfaceNum}`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try { process.exitCode = main(process.argv.slice(2)); } catch (e) { console.log(`ERRO ${e.message}`); process.exitCode = 3; }
}

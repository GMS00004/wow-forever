#!/usr/bin/env node
// Gera addons-proprios/GuiaForever/GrindDB.lua: os pontos de grind de cada zona do Forever, para a aba
// Grind do J (pedido do dono em 2026-12-20). Contrato: ARQUITETURA.md do GuiaForever, secao 16.
//
// Fontes (nenhuma e o Blackthornes Farmer, cuja licenca proibe reuso):
//   - QuestieDB instalado no cliente (GPL-3.0): QuestieDB_Forever.toc, modo "baked" (cada NPC em CBOR e base64
//     nas linhas "## X-Npc-<id>-<campo>"), com nome, niveis, rank, template de faccao, flags e posicoes ja no mapa
//     do Forever, inclusive os bichos e as zonas novas do Forever (que vem com o template 0, desconhecido).
//   - data/Forever/conversion.json do QuestieDB no GitHub: a lista das zonas do mundo (as 49 de antes e as novas).
//   - wago.tools, build do cliente: FactionTemplate (quem e amigo, hostil ou neutro de cada lado), UiMapAssignment
//     (mapa e tamanho em jardas de cada zona), WorldMapOverlay, UiMapXMapArt e AreaTable (nome da area do ponto).
//
// Ponto de grind (camp): o disco de RAIO jardas com mais bichos de nivel parecido (ate NIVEL de diferenca para o
// centro), escolhido de forma gulosa: o mais cheio primeiro, os bichos dele saem do mapa, repete ate o disco ter
// menos de MINIMO bichos. So entram bichos normais (rank 0), sem funcao (npcFlags 0, sem subtitulo), do nivel 2
// ao 60, que vivem em ate 4 zonas (o que aparece em todo lugar e enfeite) e que nao sao amigos dos dois lados.
// Cada bicho leva quem pode cacar ele (3 os dois lados, 1 so a Alianca, 2 so a Horda): a aba filtra pela faccao.
//
// Uso: node gerar-grind.mjs [--questie <pasta do QuestieDB>] [--cache <pasta>] [--saida <arquivo.lua>]
//        [--raio 100] [--nivel 2] [--minimo 8] [--json <arquivo>] [--zona <areaId>]
//   --questie  padrao: a pasta do jogo do jogador ativo (jogador-ativo.txt e instalacao.json)
//   --cache    guarda e reaproveita conversion.json e as tabelas do wago (padrao: modder/dados/grind, fora do git)
//   --json     grava tambem os dados em JSON (para conferir)
//   --zona     so imprime os pontos de uma zona (nao grava o .lua)
// Saida: 0 ok; 1 dado faltando ou incoerente; 2 pre-requisito ausente; 3 rede.

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { decodificarCbor } from './cbor.mjs';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const RAIZ_REPO = path.resolve(HERE, '..', '..', '..', '..');
const SAIDA_PADRAO = path.resolve(HERE, '..', '..', '..', 'addons-proprios', 'GuiaForever', 'GrindDB.lua');
const UA = 'wow-modder-guia-grind/1.0 (uso pessoal)';
const BUILD_WAGO = '1.60.1.70862';
const CONVERSION_URL = 'https://raw.githubusercontent.com/Questie/QuestieDB/master/data/Forever/conversion.json';
const WAGO = (t) => `https://wago.tools/db2/${t}/csv?build=${BUILD_WAGO}`;
const LARG_MAPA = 1002, ALT_MAPA = 668; // camada do mapa de zona (UiMapArtStyleLayer 1)

// Cidades e campos de batalha: nao sao lugar de grind
const FORA = new Set([1519, 1537, 1657, 1637, 1638, 1497, 2597, 3277, 3358]);
// Templates de bicho de enfeite (critter, presa): nunca entram
const TEMPLATES_ENFEITE = new Set([31, 188]);

// ---------- argumentos ----------

function lerArgs(argv) {
  const a = { raio: 100, nivel: 2, minimo: 8 };
  for (let i = 0; i < argv.length; i++) {
    const k = argv[i];
    const v = () => { if (i + 1 >= argv.length) sair(2, `falta o valor de ${k}`); return argv[++i]; };
    if (k === '--questie') a.questie = v();
    else if (k === '--cache') a.cache = v();
    else if (k === '--saida') a.saida = v();
    else if (k === '--json') a.json = v();
    else if (k === '--zona') a.zona = Number(v());
    else if (k === '--raio') a.raio = Number(v());
    else if (k === '--nivel') a.nivel = Number(v());
    else if (k === '--minimo') a.minimo = Number(v());
    else sair(2, `argumento desconhecido: ${k}`);
  }
  return a;
}

function sair(codigo, msg) {
  console.error(`GRIND erro: ${msg}`);
  process.exit(codigo);
}

function pastaQuestie(arg) {
  if (arg) return arg;
  const ativo = path.join(RAIZ_REPO, 'jogador-ativo.txt');
  if (!fs.existsSync(ativo)) sair(2, 'sem jogador-ativo.txt; passe --questie <pasta>');
  const linha = fs.readFileSync(ativo, 'utf8').split(/\r?\n/).map((s) => s.trim()).find((s) => s && !s.startsWith('#'));
  if (!linha) sair(2, 'jogador-ativo.txt sem linha util');
  const pastaJog = /[\\/]/.test(linha) ? linha : path.join(RAIZ_REPO, 'jogadores', linha);
  const inst = path.join(pastaJog, 'instalacao.json');
  if (!fs.existsSync(inst)) sair(2, `sem ${inst}; passe --questie <pasta>`);
  const j = JSON.parse(fs.readFileSync(inst, 'utf8').replace(/^\uFEFF/, ''));
  return path.join(j.raiz, j.flavor, 'Interface', 'AddOns', 'QuestieDB');
}

async function obter(cache, nome, url) {
  const arq = path.join(cache, nome);
  if (fs.existsSync(arq)) return fs.readFileSync(arq, 'utf8');
  let r;
  try {
    r = await fetch(url, { headers: { 'User-Agent': UA } });
  } catch (e) {
    sair(3, `rede: ${url}: ${e.message}`);
  }
  if (!r.ok) sair(3, `HTTP ${r.status} em ${url}`);
  const txt = await r.text();
  fs.mkdirSync(cache, { recursive: true });
  fs.writeFileSync(arq, txt);
  return txt;
}

// CSV simples com aspas
function lerCsv(txt) {
  const linhas = [];
  let campo = '', linha = [], aspas = false;
  for (let i = 0; i < txt.length; i++) {
    const c = txt[i];
    if (aspas) {
      if (c === '"') {
        if (txt[i + 1] === '"') { campo += '"'; i++; } else aspas = false;
      } else campo += c;
    } else if (c === '"') aspas = true;
    else if (c === ',') { linha.push(campo); campo = ''; }
    else if (c === '\n') { linha.push(campo.replace(/\r$/, '')); linhas.push(linha); linha = []; campo = ''; }
    else campo += c;
  }
  if (campo !== '' || linha.length) { linha.push(campo); linhas.push(linha); }
  const cab = linhas.shift();
  return linhas.filter((l) => l.length === cab.length).map((l) => Object.fromEntries(cab.map((k, i) => [k, l[i]])));
}

// ---------- QuestieDB ----------

function lerToc(arqToc) {
  const meta = new Map();
  for (const l of fs.readFileSync(arqToc, 'utf8').split(/\r?\n/)) {
    if (!l.startsWith('## X-Npc-')) continue;
    const i = l.indexOf(':');
    meta.set(l.slice(3, i).trim(), l.slice(i + 1).trim());
  }
  return meta;
}

function lerValor(meta, chave) {
  const v = meta.get(chave);
  if (v === undefined) return undefined;
  const m = /^~(\d+)~$/.exec(v);
  if (!m) return v;
  const partes = [];
  for (let i = 1; i <= Number(m[1]); i++) {
    const p = meta.get(`${chave}-${i}`);
    if (p === undefined) sair(1, `QuestieDB: ${chave} declara ${m[1]} partes e falta a ${i}`);
    partes.push(p);
  }
  return partes.join('');
}

// Tabela Lua com chaves 1..n vira lista no CBOR: devolve ao formato de chaves (lista[0] e a chave 1).
// Vale para a linha do NPC (so o nome) e para as posicoes (a zona 1, Dun Morogh, vem assim).
const comoTabela = (v) => (Array.isArray(v) ? Object.fromEntries(v.map((x, i) => [i + 1, x])) : v);

const texto = (v) => (v == null ? null : Buffer.isBuffer(v) || v instanceof Uint8Array ? Buffer.from(v).toString('utf8') : String(v));

function lerNpcs(meta) {
  const npcs = [];
  for (const chave of meta.keys()) {
    const m = /^X-Npc-(\d+)-S$/.exec(chave);
    if (!m) continue;
    const id = Number(m[1]);
    const row = comoTabela(decodificarCbor(Buffer.from(meta.get(chave), 'base64')));
    const npc = {
      id,
      nome: texto(row[1]),
      min: row[4] ?? 0,
      max: row[5] ?? row[4] ?? 0,
      rank: row[6] ?? 0,
      faccao: row[12] ?? 0,
      amigo: row[13] != null ? texto(row[13]) : null,
      sub: row[14] != null ? texto(row[14]) : null,
      flags: row[15] ?? 0,
      quest: (((row.p ?? 0) >> 9) & 3) !== 0, // comeca ou termina missao (campos 10 e 11)
      spawns: null,
    };
    if (((row.p ?? 0) >> 6) & 1) {
      const sp = lerValor(meta, `X-Npc-${id}-7`);
      if (sp) npc.spawns = comoTabela(decodificarCbor(Buffer.from(sp, 'base64')));
    }
    npcs.push(npc);
  }
  return npcs;
}

// FactionTemplate do cliente: grupos de amigo e de inimigo (1 jogador, 2 Alianca, 4 Horda, 8 monstro)
function lerTemplates(csv) {
  const mapa = new Map();
  for (const r of csv) mapa.set(Number(r.ID), { amigo: Number(r.FriendGroup), inimigo: Number(r.EnemyGroup) });
  return mapa;
}

const GRUPO_A = 1 | 2, GRUPO_H = 1 | 4;

// Quem pode cacar o bicho: 3 os dois lados, 1 so a Alianca, 2 so a Horda, 0 ninguem (amigo dos dois).
// Template conhecido: amigo de um lado = esse lado nao caca. Template 0 ou fora da tabela (bicho novo do Forever):
// vale o "amigo de" do QuestieDB (nil ou "AH" = os dois; "A" = so a Horda; "H" = so a Alianca).
function quemCaca(n, templates) {
  const t = n.faccao ? templates.get(n.faccao) : undefined;
  if (t) {
    let r = 0;
    if ((t.amigo & GRUPO_A) === 0) r |= 1;
    if ((t.amigo & GRUPO_H) === 0) r |= 2;
    return r;
  }
  if (n.amigo === 'A') return 2;
  if (n.amigo === 'H') return 1;
  return 3;
}

// Bicho de grind: normal, sem funcao, do nivel 2 ao 60, que vive em poucas zonas e que alguem pode cacar
function bichoDeGrind(n, templates) {
  if (!n.nome || n.rank !== 0 || n.flags !== 0 || n.sub) return false;
  if (n.max <= 1 || n.min > 60) return false;
  if (TEMPLATES_ENFEITE.has(n.faccao)) return false;
  if (!n.spawns || Object.keys(n.spawns).length > 4) return false;
  if (/\b(trigger|bunny|dummy|dnd|dnt|invisible|visual|target|controller)\b|\[|\(/i.test(n.nome)) return false;
  n.caca = quemCaca(n, templates);
  n.conhecido = Boolean(n.faccao && templates.has(n.faccao));
  // Bicho novo do Forever sem template: NPC de nome proprio (o povo de Dalaran) tem 1 ou 2 posicoes; bicho de grind
  // tem varias. Com menos de 4 posicoes, fica fora.
  if (!n.conhecido && Object.values(n.spawns).reduce((a, l) => a + (Array.isArray(l) ? l.length : 0), 0) < 4) return false;
  return n.caca !== 0;
}

// ---------- areas (nome de cada ponto) ----------

function montarAreas(overlay, xart, areaTable) {
  const nomeArea = new Map(areaTable.map((r) => [Number(r.ID), r.AreaName_lang]));
  const artDoMapa = new Map();
  for (const r of xart) if (Number(r.PhaseID) === 0) artDoMapa.set(Number(r.UiMapID), Number(r.UiMapArtID));
  const porArt = new Map();
  for (const r of overlay) {
    const art = Number(r.UiMapArtID);
    const area = Number(r.AreaID_0);
    const nome = nomeArea.get(area);
    if (!nome) continue;
    let top = Number(r.HitRectTop), bot = Number(r.HitRectBottom), esq = Number(r.HitRectLeft), dir = Number(r.HitRectRight);
    if (!(bot > top && dir > esq)) {
      top = Number(r.OffsetY); esq = Number(r.OffsetX);
      bot = top + Number(r.TextureHeight); dir = esq + Number(r.TextureWidth);
    }
    if (!porArt.has(art)) porArt.set(art, []);
    porArt.get(art).push({ nome, top, bot, esq, dir });
  }
  return (uiMapId, x, y) => {
    const lista = porArt.get(artDoMapa.get(uiMapId)) ?? [];
    const px = (x / 100) * LARG_MAPA, py = (y / 100) * ALT_MAPA;
    let melhor = null, area = Infinity;
    for (const o of lista) {
      if (px >= o.esq && px <= o.dir && py >= o.top && py <= o.bot) {
        const a = (o.dir - o.esq) * (o.bot - o.top);
        if (a < area) { area = a; melhor = o.nome; }
      }
    }
    if (melhor) return melhor;
    // fora de todo retangulo: a area mais perto, ate 40 pixels do mapa
    let perto = null, dist = 40;
    for (const o of lista) {
      const dx = Math.max(o.esq - px, 0, px - o.dir), dy = Math.max(o.top - py, 0, py - o.bot);
      const d = Math.hypot(dx, dy);
      if (d < dist) { dist = d; perto = o.nome; }
    }
    return perto ? `near ${perto}` : null;
  };
}

// ---------- zonas ----------

// As zonas do mundo: as do conversion.json (as de antes e as novas do Forever), com mapa e tamanho do
// UiMapAssignment do cliente (o retangulo que cobre o mapa inteiro, de 0 a 1). Cidade e campo de batalha ficam fora.
function listarZonas(conv, assign, areaTable) {
  const mapas = new Set([
    ...conv.geometry.transforms.map((t) => t.ui_map_id),
    ...(conv.geometry.added_maps ?? []).map((t) => t.ui_map_id),
  ]);
  const nomeArea = new Map(areaTable.map((r) => [Number(r.ID), r.AreaName_lang]));
  const porArea = new Map();
  for (const r of assign) {
    const mapa = Number(r.UiMapID), area = Number(r.AreaID);
    if (!mapas.has(mapa) || !area || FORA.has(area)) continue;
    if (Number(r.UiMin_0) !== 0 || Number(r.UiMin_1) !== 0 || Number(r.UiMax_0) !== 1 || Number(r.UiMax_1) !== 1) continue;
    if (porArea.has(area)) continue;
    const largJ = Math.abs(Number(r.Region_4) - Number(r.Region_1));
    const altJ = Math.abs(Number(r.Region_3) - Number(r.Region_0));
    if (!(largJ > 0 && altJ > 0)) continue;
    porArea.set(area, { areaId: area, uiMapId: mapa, nome: nomeArea.get(area) ?? `zone ${area}`, largJ: Math.round(largJ), altJ: Math.round(altJ) });
  }
  if (porArea.size < 40) sair(1, `so ${porArea.size} zonas com mapa: o UiMapAssignment mudou?`);
  return [...porArea.values()];
}

// ---------- pontos ----------

// Percentil de uma lista ordenada
const percentil = (ord, f) => ord[Math.min(ord.length - 1, Math.max(0, Math.floor(f * (ord.length - 1))))];

function pontosDaZona(zona, npcs, args, servico) {
  const largJ = zona.largJ, altJ = zona.altJ;
  const brutos = [];
  for (const n of npcs) {
    const lista = n.spawns && n.spawns[zona.areaId];
    if (!Array.isArray(lista)) continue;
    for (const c of lista) {
      if (!Array.isArray(c) || c[0] == null || c[1] == null || c[0] < 0 || c[1] < 0) continue;
      brutos.push({ n, x: c[0], y: c[1], jx: (c[0] / 100) * largJ, jy: (c[1] / 100) * altJ });
    }
  }
  // Bicho de template desconhecido (os novos do Forever) com nivel longe da faixa da zona sai: o QuestieDB nao diz
  // se ele e amigo, e os de cidade (os Pack Kodo nivel 60 da Crossroads) caem aqui. A faixa sai dos bichos de
  // template conhecido (percentis 5 e 95, com 5 niveis de folga); zona sem 30 deles (as novas) nao filtra.
  const nivConhecidos = brutos.filter((p) => p.n.conhecido).map((p) => (p.n.min + p.n.max) / 2).sort((a, b) => a - b);
  let filtrados = brutos;
  if (nivConhecidos.length >= 30) {
    const lo = percentil(nivConhecidos, 0.05) - 5, hi = percentil(nivConhecidos, 0.95) + 5;
    filtrados = brutos.filter((p) => p.n.conhecido || (p.n.max >= lo && p.n.min <= hi));
  }
  // Bicho novo do Forever sem template perto de NPC de servico (vendedor, treinador, quem da missao) e povo de
  // cidade ou acampamento (Dalaran, os kodos da Crossroads): sai. Bicho de template conhecido fica, pela tabela.
  const PERTO_CIDADE = 50;
  const cidade = new Map();
  const celC = (a) => Math.floor(a / PERTO_CIDADE);
  for (const n of servico) {
    const lista = n.spawns && n.spawns[zona.areaId];
    if (!Array.isArray(lista)) continue;
    for (const c of lista) {
      if (!Array.isArray(c) || c[0] == null || c[1] == null || c[0] < 0) continue;
      const jx = (c[0] / 100) * largJ, jy = (c[1] / 100) * altJ;
      const k = `${celC(jx)},${celC(jy)}`;
      if (!cidade.has(k)) cidade.set(k, []);
      cidade.get(k).push([jx, jy]);
    }
  }
  const pertoDeCidade = (p) => {
    const cx = celC(p.jx), cy = celC(p.jy);
    for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) {
      for (const [x, y] of cidade.get(`${cx + dx},${cy + dy}`) ?? []) if (Math.hypot(x - p.jx, y - p.jy) <= PERTO_CIDADE) return true;
    }
    return false;
  };
  filtrados = filtrados.filter((p) => p.n.conhecido || !pertoDeCidade(p));
  // Um ponto de nascimento pode sortear entre varios bichos, e o QuestieDB lista o ponto em cada um: pontos a
  // menos de JUNTAR jardas viram um spawn so, com a lista dos bichos possiveis. Bicho novo do Forever (template
  // desconhecido) tem posicao de quem viu, nao do ponto de nascimento: junta ate JUNTAR_NOVO jardas.
  const JUNTAR = 4, JUNTAR_NOVO = 12;
  const gradeJ = new Map();
  const celJ = (a) => Math.floor(a / JUNTAR_NOVO);
  const pts = [];
  for (const b of filtrados) {
    const cx = celJ(b.jx), cy = celJ(b.jy);
    let achou = null;
    for (let dx = -1; dx <= 1 && !achou; dx++) for (let dy = -1; dy <= 1 && !achou; dy++) {
      for (const s of gradeJ.get(`${cx + dx},${cy + dy}`) ?? []) {
        const limite = b.n.conhecido && s.conhecido ? JUNTAR : JUNTAR_NOVO;
        if (Math.hypot(s.jx - b.jx, s.jy - b.jy) < limite) { achou = s; break; }
      }
    }
    if (achou) { achou.npcs.set(b.n.id, b.n); achou.conhecido = achou.conhecido && b.n.conhecido; continue; }
    const s = { x: b.x, y: b.y, jx: b.jx, jy: b.jy, conhecido: b.n.conhecido, npcs: new Map([[b.n.id, b.n]]) };
    const k = `${cx},${cy}`;
    if (!gradeJ.has(k)) gradeJ.set(k, []);
    gradeJ.get(k).push(s);
    pts.push(s);
  }
  for (const p of pts) {
    const lista = [...p.npcs.values()];
    p.lv = lista.reduce((a, n) => a + (n.min + n.max) / 2, 0) / lista.length;
  }
  // grade para achar vizinhos rapido
  const R = args.raio, R2 = R * R;
  const grade = new Map();
  const cel = (a) => Math.floor(a / R);
  pts.forEach((p, i) => {
    const k = `${cel(p.jx)},${cel(p.jy)}`;
    if (!grade.has(k)) grade.set(k, []);
    grade.get(k).push(i);
  });
  const viz = pts.map((p) => {
    const r = [];
    const cx = cel(p.jx), cy = cel(p.jy);
    for (let dx = -1; dx <= 1; dx++) for (let dy = -1; dy <= 1; dy++) {
      for (const j of grade.get(`${cx + dx},${cy + dy}`) ?? []) {
        const q = pts[j];
        const ddx = q.jx - p.jx, ddy = q.jy - p.jy;
        if (ddx * ddx + ddy * ddy <= R2 && Math.abs(q.lv - p.lv) <= args.nivel) r.push(j);
      }
    }
    return r;
  });
  const vivo = pts.map(() => true);
  const conta = viz.map((r) => r.length);
  const camps = [];
  for (;;) {
    let melhor = -1;
    for (let i = 0; i < pts.length; i++) if (vivo[i] && (melhor < 0 || conta[i] > conta[melhor])) melhor = i;
    if (melhor < 0 || conta[melhor] < args.minimo) break;
    const membros = viz[melhor].filter((j) => vivo[j]);
    for (const j of membros) vivo[j] = false;
    for (const j of membros) for (const k of viz[j]) if (vivo[k]) conta[k]--;
    camps.push(membros.map((j) => pts[j]));
  }
  return camps.map((m) => {
    const x = m.reduce((s, p) => s + p.x, 0) / m.length;
    const y = m.reduce((s, p) => s + p.y, 0) / m.length;
    // cada spawn conta 1, dividido entre os bichos que ele pode sortear
    const porNpc = new Map();
    for (const p of m) {
      const k = p.npcs.size;
      for (const n of p.npcs.values()) {
        const e = porNpc.get(n.id) ?? { nome: n.nome, min: n.min, max: n.max, caca: n.caca, novo: !n.conhecido, n: 0 };
        e.n += 1 / k;
        porNpc.set(n.id, e);
      }
    }
    for (const e of porNpc.values()) e.n = Math.max(1, Math.round(e.n));
    const mobs = [...porNpc.values()].sort((a, b) => b.n - a.n || a.nome.localeCompare(b.nome));
    return {
      x: Math.round(x * 10) / 10,
      y: Math.round(y * 10) / 10,
      total: m.length,
      min: Math.min(...mobs.map((e) => e.min)),
      max: Math.max(...mobs.map((e) => e.max)),
      mobs,
    };
  });
}

// ---------- Lua ----------

function luaTexto(s) {
  let r = '"';
  for (const b of Buffer.from(s, 'utf8')) {
    if (b === 0x22) r += '\\"';
    else if (b === 0x5c) r += '\\\\';
    else if (b < 0x20 || b > 0x7e) r += `\\${b}`;
    else r += String.fromCharCode(b);
  }
  return `${r}"`;
}

function gerarLua(dados, meta) {
  const nomes = [], idx = new Map();
  const nomeIdx = (s) => {
    if (!idx.has(s)) { nomes.push(s); idx.set(s, nomes.length); }
    return idx.get(s);
  };
  const zonasLua = dados.map((z) => {
    const camps = z.camps.map((c) => {
      const m = c.mobs.map((e) => `${nomeIdx(e.nome)},${e.min},${e.max},${e.n},${e.caca + (e.novo ? 4 : 0)}`).join(',');
      return `{${c.x},${c.y},${c.area ? luaTexto(c.area) : 'nil'},{${m}}}`;
    });
    return `  { id = ${z.areaId}, mapa = ${z.uiMapId}, nome = ${luaTexto(z.nome)}, c = {\n    ${camps.join(',\n    ')},\n  } },`;
  });
  return [
    '-- GuiaForever: pontos de grind de cada zona (aba Grind, ARQUITETURA.md secao 16).',
    `-- GERADO por ferramentas/guia/grind/gerar-grind.mjs em ${meta.data}; nao editar a mao.`,
    `-- Dados: QuestieDB ${meta.questie} (GPL-3.0, https://github.com/Questie/QuestieDB), posicoes ja no mapa do`,
    `-- Forever; nomes de area: wago.tools, build ${BUILD_WAGO} (WorldMapOverlay e AreaTable).`,
    `-- Ponto = disco de ${meta.raio} jardas com mais bichos de nivel parecido (ate ${meta.nivel} de diferenca),`,
    `-- escolhido de forma gulosa; minimo ${meta.minimo} bichos. Ponto: { x, y, area, { nome, min, max, qtd, ... } }.`,
    '',
    'local _, ns = ...',
    '',
    `ns.grindDB = {`,
    `  versao = 1, gerado = ${luaTexto(meta.data)}, raio = ${meta.raio},`,
    `  nomes = {\n    ${nomes.map(luaTexto).join(', ')},\n  },`,
    `  zonas = {`,
    ...zonasLua,
    `  },`,
    `}`,
    '',
  ].join('\n');
}

// ---------- principal ----------

async function main() {
  const args = lerArgs(process.argv.slice(2));
  const pasta = pastaQuestie(args.questie);
  const toc = path.join(pasta, 'QuestieDB_Forever.toc');
  if (!fs.existsSync(toc)) sair(2, `sem ${toc}`);
  const versao = (/^## Version:\s*(.+)$/m.exec(fs.readFileSync(toc, 'utf8').slice(0, 4000)) ?? [])[1]?.trim() ?? '?';
  const cache = args.cache ?? path.resolve(HERE, "..", "..", "..", "dados", "grind");

  const conv = JSON.parse(await obter(cache, 'conversion.json', CONVERSION_URL));
  const overlay = lerCsv(await obter(cache, `WorldMapOverlay-${BUILD_WAGO}.csv`, WAGO('WorldMapOverlay')));
  const xart = lerCsv(await obter(cache, `UiMapXMapArt-${BUILD_WAGO}.csv`, WAGO('UiMapXMapArt')));
  const areaTable = lerCsv(await obter(cache, `AreaTable-${BUILD_WAGO}.csv`, WAGO('AreaTable')));
  const faccoes = lerCsv(await obter(cache, `FactionTemplate-${BUILD_WAGO}.csv`, WAGO('FactionTemplate')));
  const assign = lerCsv(await obter(cache, `UiMapAssignment-${BUILD_WAGO}.csv`, WAGO('UiMapAssignment')));

  const meta = lerToc(toc);
  const npcs = lerNpcs(meta);
  if (npcs.length < 5000) sair(1, `so ${npcs.length} NPCs no QuestieDB: o TOC mudou de formato?`);
  const templates = lerTemplates(faccoes);
  const bons = npcs.filter((n) => bichoDeGrind(n, templates));
  const nomeDaArea = montarAreas(overlay, xart, areaTable);
  // NPC de servico: vendedor, treinador etc. (npcFlags) ou quem da e recebe missao
  const servico = npcs.filter((n) => n.spawns && (n.flags !== 0 || n.quest));

  const zonas = listarZonas(conv, assign, areaTable);

  const dados = [];
  let totalCamps = 0, semNome = 0;
  for (const z of zonas) {
    if (args.zona && z.areaId !== args.zona) continue;
    const camps = pontosDaZona(z, bons, args, servico);
    for (const c of camps) {
      c.area = nomeDaArea(z.uiMapId, c.x, c.y);
      if (!c.area) semNome++;
    }
    if (camps.length === 0) continue;
    totalCamps += camps.length;
    dados.push({ ...z, camps });
  }
  dados.sort((a, b) => a.nome.localeCompare(b.nome));

  if (args.zona) {
    for (const z of dados) {
      console.log(`${z.nome} (${z.areaId}, mapa ${z.uiMapId}): ${z.camps.length} pontos`);
      for (const c of z.camps) {
        const mobs = c.mobs.slice(0, 3).map((e) => `${e.nome} ${e.min}-${e.max} x${e.n}`).join('; ');
        console.log(`  ${String(c.total).padStart(3)}  lv ${c.min}-${c.max}  ${c.x},${c.y}  ${c.area ?? '-'}  | ${mobs}`);
      }
    }
    return;
  }

  const data = new Date().toISOString().slice(0, 10);
  const lua = gerarLua(dados, { data, questie: versao, raio: args.raio, nivel: args.nivel, minimo: args.minimo });
  const saida = args.saida ?? SAIDA_PADRAO;
  fs.writeFileSync(saida, lua);
  if (args.json) fs.writeFileSync(args.json, JSON.stringify({ data, questie: versao, args, zonas: dados }, null, 1));
  console.log(`GRIND npcs=${npcs.length} bichos=${bons.length} zonas=${dados.length} pontos=${totalCamps} semNome=${semNome} bytes=${Buffer.byteLength(lua)} saida=${path.relative(process.cwd(), saida)}`);
}

main().catch((e) => sair(1, e.stack || e.message));

// Valor de cada material da rota (CONTRATO.md desta pasta, secao 10.11). Pedido do dono em 2026-11-28: "qual o valor de
// cada material? vc tem que apresentar para mim sempre que recalcular a rota, para eu visualizar melhor".
// Le dados\pregao\rotas.json, o mesmo que vai ao Dados.lua do CompraForever, e imprime uma tabela em Markdown por trecho.
// Uso: node materiais.mjs [--prof leatherworking] [--de 225] [--tolerancia 10] [--rotas <arq.json>]
//   sem --prof: as seis; --de N: so os trechos que terminam acima de N; --tolerancia: a do addon (padrao 10%), para o
//   teto de compra, que e o maximo que o botao paga por unidade (floor(teto x (100 + tolerancia) / 100)).
// Exporta tabelaMateriais(rotas, opcoes) para o rota-auto.mjs e para os testes.
import path from 'node:path';
import { pathToFileURL } from 'node:url';
import { DADOS, acharProfissao, lerJson, moeda } from './comum.mjs';

const p2 = (v) => String(v).padStart(2, '0');
const hora = (s) => { const d = new Date(s * 1000); return `${p2(d.getDate())}/${p2(d.getMonth() + 1)} ${p2(d.getHours())}:${p2(d.getMinutes())}`; };

// Linhas de um trecho: { id, nome, qtd, onde, unid, teto, total } (cobre; null quando nao se aplica), mais caro primeiro.
export function linhasTrecho(trecho, itens, tolerancia = 10) {
  const out = [];
  for (const [id, f] of Object.entries(trecho.fontes ?? {})) {
    const nome = itens?.[id]?.nome ?? `item ${id}`;
    if (f.f === 'L') {
      out.push({ id, nome, qtd: f.qtd, onde: 'leilao', unid: Math.round(f.custo / f.qtd), teto: Math.floor((f.teto * (100 + tolerancia)) / 100), total: f.custo });
    } else if (f.f === 'V') {
      out.push({ id, nome, qtd: f.qtd, onde: 'vendedor', unid: f.preco, teto: null, total: f.preco * f.qtd });
    } else if (f.f === 'F') {
      out.push({ id, nome, qtd: f.qtd, onde: 'fabricar', unid: null, teto: null, total: null });
    }
  }
  return out.sort((a, b) => (b.total ?? -1) - (a.total ?? -1) || a.nome.localeCompare(b.nome));
}

// Markdown das profissoes pedidas. opcoes: { prof (slug ou null), de (numero ou null), tolerancia }.
export function tabelaMateriais(rotas, { prof = null, de = null, tolerancia = 10 } = {}) {
  const L = [];
  const fonte = rotas.fonte ? `${rotas.fonte.tipo === 'full' ? 'Full do CompraForever' : 'foto publica'} de ${hora(rotas.fonte.em)}` : 'fonte desconhecida';
  L.push(`Precos: ${fonte}. Teto de compra = o maximo que o botao paga por unidade (preco da rota + ${tolerancia}%).`);
  if (rotas.folga > 0) L.unshift(`Compra com folga de ${rotas.folga}%: cada passo compra os crafts que o cobrem em ${rotas.folga}% das vezes, mais que a media; o que sobra vende no leilao.`);
  const slugs = prof ? [prof] : Object.keys(rotas.profs ?? {});
  for (const slug of slugs) {
    const p = rotas.profs?.[slug];
    if (!p) { L.push('', `Sem rota de ${slug}.`); continue; }
    for (const t of p.trechos ?? []) {
      if (de != null && t.ate <= de) continue;
      const passos = (t.passos ?? []).map((x) => `${p.receitas?.[x.magia]?.nome ?? x.magia} ${x.de}-${x.ate} (${x.crafts}x)`).join(', ');
      L.push('', `### ${p.nome} ${t.de}-${t.ate}`, '', `Passos: ${passos || 'nenhum'}.`, '');
      L.push('| Material | Qtd | Onde | Preco por unidade | Teto de compra | Total |', '|---|---|---|---|---|---|');
      let soma = 0;
      for (const l of linhasTrecho(t, rotas.itens, tolerancia)) {
        if (l.total != null) soma += l.total;
        L.push(`| ${l.nome} | ${l.qtd} | ${l.onde} | ${l.unid == null ? '-' : moeda(l.unid)} | ${l.teto == null ? '-' : moeda(l.teto)} | ${l.total == null ? '-' : moeda(l.total)} |`);
      }
      L.push(`| Total | | | | | ${moeda(soma)} |`);
    }
  }
  return L.join('\n');
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const a = process.argv.slice(2);
  const val = (k) => { const i = a.indexOf(k); return i >= 0 ? a[i + 1] : null; };
  const pv = val('--prof');
  const CURTOS = { alch: 'alchemy', bs: 'blacksmithing', ench: 'enchanting', eng: 'engineering', lw: 'leatherworking', tail: 'tailoring' };
  const prof = pv ? acharProfissao(CURTOS[pv.toLowerCase()] ?? pv)?.slug : null;
  if (pv && !prof) { console.error(`profissao desconhecida: ${pv}`); process.exit(1); }
  const arq = val('--rotas') ?? path.join(DADOS, 'rotas.json');
  let rotas;
  try { rotas = await lerJson(arq); } catch (e) { console.error(`sem ${arq}: ${e.message}`); process.exit(2); }
  const de = val('--de') != null ? Number(val('--de')) : null;
  const tolerancia = val('--tolerancia') != null ? Number(val('--tolerancia')) : 10;
  console.log(tabelaMateriais(rotas, { prof, de, tolerancia }));
}

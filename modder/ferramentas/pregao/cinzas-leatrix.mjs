// Excecoes do "Sell junk automatically" do Leatrix Plus, fora do jogo. Node 24, sem dependencias.
// Regra do dono (2026-12-18): item cinza (OverallQualityID 0) com preco de vendedor (SellPrice > 0)
// cujo menor preco no leilao (campo min da foto publica do precos.json) e pelo menos --fator vezes o
// preco de vendedor nao vai para o vendedor: entra na lista de excecoes do Leatrix, que guarda os
// cinzas da lista. O preco e o anunciado, nao o de venda: item anunciado a preco absurdo tambem entra.
// Uso:
//   node cinzas-leatrix.mjs [--fator 1.5] [--precos <arq>]           resumo e os 20 maiores multiplos
//   node cinzas-leatrix.mjs [--fator 1.5] [--precos <arq>] --lista   so os ids, separados por virgula
// A lista e o valor de LeaPlusDB.AutoSellExcludeList, gravado pelo ferramentas\wtf-sv.ps1 com o jogo
// fechado e entre aspas simples. O wtf-sv troca o texto inteiro: o que o dono pos a mao nas excecoes
// sai, a menos que se junte a lista atual antes. Saida so em ASCII; dinheiro em cobre (moeda()).
import { ARQ_PRECOS, lerJson, moeda, tabela } from './comum.mjs';

const USO = 'uso: node cinzas-leatrix.mjs [--fator 1.5] [--precos <arq>] [--lista]';

function opcoes(argv) {
  const o = { fator: 1.5, precos: ARQ_PRECOS, lista: false };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--lista') o.lista = true;
    else if (a === '--fator') o.fator = Number(argv[++i]);
    else if (a === '--precos') o.precos = argv[++i];
    else { console.error(USO); process.exit(2); }
  }
  if (!(o.fator > 0) || !o.precos) { console.error(USO); process.exit(2); }
  return o;
}

const o = opcoes(process.argv.slice(2));
const precos = await lerJson(o.precos);
const publico = precos.publico && precos.publico.itens;
if (!publico) { console.error(`sem precos publicos em ${o.precos}`); process.exit(1); }

const itens = await tabela('ItemSparse', ['ID', 'Display_lang', 'SellPrice', 'OverallQualityID', 'InventoryType']);
let cinzas = 0, noLeilao = 0;
const guardar = [];
for (const r of itens) {
  if (String(r.OverallQualityID) !== '0') continue;
  const vendedor = Number(r.SellPrice);
  if (!(vendedor > 0)) continue; // sem preco de vendedor o Leatrix nao vende
  cinzas++;
  const p = publico[r.ID];
  if (!p || !(p.min > 0)) continue;
  noLeilao++;
  if (p.min >= o.fator * vendedor) {
    guardar.push({ id: Number(r.ID), nome: r.Display_lang, vendedor, leilao: p.min, equip: Number(r.InventoryType) > 0 });
  }
}
guardar.sort((a, b) => a.id - b.id);

if (o.lista) {
  console.log(guardar.map((x) => x.id).join(','));
} else {
  const ascii = (s) => String(s).replace(/[^\x20-\x7e]/g, '?');
  console.log(`CINZAS fator=${o.fator} com_preco_de_vendedor=${cinzas} no_leilao=${noLeilao} guardar=${guardar.length} equipamento=${guardar.filter((x) => x.equip).length} precos=${precos.geradoEm}`);
  const top = [...guardar].sort((a, b) => b.leilao / b.vendedor - a.leilao / a.vendedor).slice(0, 20);
  for (const x of top) console.log(ascii(`${x.id} ${x.nome} | vendedor ${moeda(x.vendedor)} | leilao ${moeda(x.leilao)} | x${(x.leilao / x.vendedor).toFixed(1)}`));
}

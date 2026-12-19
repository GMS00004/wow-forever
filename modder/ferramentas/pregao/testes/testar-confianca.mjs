// Testes da escolha da receita pelo custo com 90% de confianca (CONTRATO.md desta pasta, secao 6.6; decisao do dono em
// 2026-11-28, depois de 10 Nightscape Pants sem ponto no 242). Dados sinteticos, sem rede e sem arquivo.
// Uso: node testes/testar-confianca.mjs
import { calcularRota, craftsConfianca } from '../rota.mjs';
import { argsDaRota } from '../rota-auto.mjs';

let casos = 0;
let erros = 0;
function conferir(nome, ok, extra = '') {
  casos++;
  if (!ok) {
    erros++;
    console.log(`FALHOU ${nome}${extra ? ` (${extra})` : ''}`);
  }
}
const igual = (nome, a, b) => conferir(nome, JSON.stringify(a) === JSON.stringify(b), `veio ${JSON.stringify(a)}, esperado ${JSON.stringify(b)}`);

// craftsConfianca: o menor n com 1 - (1 - c)^n >= q
igual('K1 laranja: 1 craft', craftsConfianca(1, 1, 0.9), 1);
igual('K2 15% (calca no 242): 15 crafts', craftsConfianca(0.15, 1, 0.9), 15);
igual('K3 10% (calca no 243): 22 crafts', craftsConfianca(0.1, 1, 0.9), 22);
igual('K4 50% (comeco do verde): 4 crafts', craftsConfianca(0.5, 1, 0.9), 4);
igual('K5 95%: 1 craft', craftsConfianca(0.95, 1, 0.9), 1);
igual('K6 2 pontos por craft a 15%: 7,5', craftsConfianca(0.15, 2, 0.9), 7.5);
igual('K7 chance 0: infinito', craftsConfianca(0, 1, 0.9), Infinity);
conferir('K8 com 15 crafts a 15% a chance de ponto passa de 90%', 1 - 0.85 ** 15 >= 0.9 && 1 - 0.85 ** 14 < 0.9);

// calcularRota: a verde de media mais barata contra a laranja garantida (o caso do 242)
const it = (nome, vende) => ({ nome, vende, compra: 0, pilha: 20, vinculo: 0, qualidade: 1 });
const receitas = {
  itens: { 100: it('Couro', 10), 200: it('Calca', 90), 201: it('Bracadeira', 70) },
  receitas: [
    { magia: 1, nome: 'Calca', produto: { id: 200, qtd: 1 }, reagentes: [{ id: 100, qtd: 1 }], amarela: 225, cinza: 245, pontos: 1, itemReceita: null },
    { magia: 2, nome: 'Bracadeira', produto: { id: 201, qtd: 1 }, reagentes: [{ id: 100, qtd: 2 }], amarela: 260, cinza: 280, pontos: 1, itemReceita: null },
  ],
};
const agora = 1795900000;
const pc = (m) => ({ tipo: 'c', min: m, p25: m, med: m, unid: 100000, lotes: 100, baratos: [[m, 100000]] });
const precos = { esquema: 1, publico: { casa: 'teste', foto: agora, itens: { 100: pc(100) } }, auctionator: null, vendedor: [] };
const passos = (conf) => calcularRota(receitas, precos, { de: 242, ate: 245, agora, confianca: conf }).passos.map((p) => [p.nome, p.de, p.ate, p.crafts]);
// Calca perde 10c por craft (66c por ponto na media a 15%, 150c com 90%); a Bracadeira perde 130c, com ponto garantido.
igual('R1 pela media: 17 calcas do 242 ao 244', passos(null), [['Calca', 242, 244, 17], ['Bracadeira', 244, 245, 1]]);
igual('R2 com 90%: bracadeira desde o 242', passos(0.9), [['Bracadeira', 242, 245, 3]]);
igual('R3 confianca fora de 0 a 1 vale a media', passos(1), passos(null));
// a verde volta a ganhar quando e barata de verdade: calca a 1c de perda por craft (15c por ponto com 90%)
receitas.itens[200].vende = 99;
igual('R4 verde muito mais barata ainda ganha com 90%', passos(0.9)[0][0], 'Calca');

// argsDaRota repete a escolha da rota de agora
igual('A1 rota com 90%', argsDaRota({ ate: 250, marcos: [150, 225], credito: true, treinoAte: null, confianca: 0.9 }), ['--ate', '250', '--marcos', '150,225', '--confianca', '0.9', '--folga', '99']);
igual('A2 rota pela media', argsDaRota({ ate: 250, marcos: [150, 225], credito: true, treinoAte: null, confianca: null }), ['--ate', '250', '--marcos', '150,225', '--confianca', '0', '--folga', '99']);
igual('A3 rota antiga sem o campo: padrao', argsDaRota({ ate: 250, marcos: [150, 225], credito: true, treinoAte: null }), ['--ate', '250', '--marcos', '150,225', '--folga', '99']);

console.log(`testar-confianca: casos=${casos} erros=${erros}`);
process.exitCode = erros > 0 ? 1 : 0;

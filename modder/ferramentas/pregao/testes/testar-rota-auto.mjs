// Testes do rota-auto.mjs (decidir, argsDaRota) e do materiais.mjs (linhasTrecho, tabelaMateriais), sem rede e sem
// tocar em arquivo. Uso: node testes/testar-rota-auto.mjs
import { decidir, argsDaRota, JANELA_FULL, MAX_TENTATIVAS } from '../rota-auto.mjs';
import { linhasTrecho, tabelaMateriais } from '../materiais.mjs';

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

const agora = 1795852000;
const full = { em: agora - 120 };

// decidir
igual('A1 sem Full', decidir({ full: null, fonte: { tipo: 'full', em: 1 }, estado: {}, agora }), { rodar: false, motivo: 'sem-full' });
igual('A2 Full sem em', decidir({ full: {}, fonte: null, estado: {}, agora }), { rodar: false, motivo: 'sem-full' });
igual('A3 Full novo', decidir({ full, fonte: { tipo: 'full', em: agora - 7200 }, estado: {}, agora }), { rodar: true, motivo: 'full-novo' });
igual('A4 rota do mesmo Full', decidir({ full, fonte: { tipo: 'full', em: full.em }, estado: {}, agora }), { rodar: false, motivo: 'rota-em-dia' });
igual('A5 rota mais nova que o Full', decidir({ full, fonte: { tipo: 'publica', em: agora }, estado: {}, agora }), { rodar: false, motivo: 'rota-em-dia' });
igual('A6 Full de 6 h exatas ainda vale', decidir({ full: { em: agora - JANELA_FULL }, fonte: { tipo: 'full', em: 1 }, estado: {}, agora }), { rodar: true, motivo: 'full-novo' });
igual('A7 Full de 6 h e 1 s: velho', decidir({ full: { em: agora - JANELA_FULL - 1 }, fonte: { tipo: 'full', em: 1 }, estado: {}, agora }), { rodar: false, motivo: 'full-velho' });
igual('A8 sem rota anterior', decidir({ full, fonte: null, estado: {}, agora }), { rodar: true, motivo: 'full-novo' });
igual('A9 mesmo Full, tentativas abaixo do limite', decidir({ full, fonte: { em: 1 }, estado: { full: full.em, tentativas: MAX_TENTATIVAS - 1 }, agora }), { rodar: true, motivo: 'full-novo' });
igual('A10 mesmo Full, tentativas no limite: desiste', decidir({ full, fonte: { em: 1 }, estado: { full: full.em, tentativas: MAX_TENTATIVAS }, agora }), { rodar: false, motivo: 'desistiu' });
igual('A11 Full outro depois de desistir: tenta', decidir({ full: { em: full.em + 60 }, fonte: { em: 1 }, estado: { full: full.em, tentativas: MAX_TENTATIVAS }, agora: agora + 60 }), { rodar: true, motivo: 'full-novo' });
igual('A12 forcar sem Full', decidir({ full: null, fonte: { em: agora }, estado: {}, agora, forcar: true }), { rodar: true, motivo: 'forcado' });

// argsDaRota
igual('B1 rota ate 250', argsDaRota({ ate: 250, marcos: [150, 225], credito: true, treinoAte: null }), ['--ate', '250', '--marcos', '150,225', '--folga', '99']);
igual('B2 padrao sem rota', argsDaRota(null), ['--ate', '225', '--marcos', '150', '--folga', '99']);
igual('B4 especializacao', argsDaRota({ ate: 300, marcos: [150, 225, 250], credito: true, treinoAte: null, especializacao: [10660] }), ['--ate', '300', '--marcos', '150,225,250', '--especializacao', '10660', '--folga', '99']);
igual('B5 sem especializacao', argsDaRota({ ate: 300, marcos: [150, 225, 250], credito: true, treinoAte: null, especializacao: [] }), ['--ate', '300', '--marcos', '150,225,250', '--folga', '99']);
igual('B6 sem receita', argsDaRota({ ate: 300, marcos: [150], credito: true, treinoAte: null, especializacao: [10660], semReceita: [6617] }), ['--ate', '300', '--marcos', '150', '--especializacao', '10660', '--sem-receita', '6617', '--folga', '99']);
igual('B7 lista vazia de sem receita', argsDaRota({ ate: 300, marcos: [150], credito: true, treinoAte: null, semReceita: [] }), ['--ate', '300', '--marcos', '150', '--folga', '99']);
igual('B3 treino e sem credito', argsDaRota({ ate: 225, marcos: [150], credito: false, treinoAte: 200 }), ['--ate', '225', '--marcos', '150', '--treino-ate', '200', '--sem-credito', '--folga', '99']);

igual('B8 folga 90 no recalculo', argsDaRota({ ate: 225, marcos: [150], credito: true, treinoAte: null, folga: 90 }), ['--ate', '225', '--marcos', '150', '--folga', '90']);
igual('B9 folga 0 no recalculo', argsDaRota({ ate: 225, marcos: [150], folga: 0 }), ['--ate', '225', '--marcos', '150', '--folga', '0']);
igual('B10 sem o campo: 99', argsDaRota({ ate: 225, marcos: [150] }), ['--ate', '225', '--marcos', '150', '--folga', '99']);

// linhasTrecho e tabelaMateriais (a rota do LW 225-250 de 2026-11-28, 04h44)
const itens = { 4304: { nome: 'Thick Leather' }, 4291: { nome: 'Silken Thread' }, 2320: { nome: 'Coarse Thread' }, 4233: { nome: 'Cured Medium Hide' } };
const trecho = { de: 225, ate: 250, passos: [{ magia: 10548, de: 225, ate: 243, crafts: 42 }],
  fontes: { 4304: { f: 'L', qtd: 588, custo: 330784, teto: 563 }, 4291: { f: 'L', qtd: 168, custo: 84000, teto: 500 },
    2320: { f: 'V', qtd: 70, preco: 10 }, 4233: { f: 'F', magia: 3817, qtd: 10, teto: 440 } } };
const l = linhasTrecho(trecho, itens, 10);
igual('C1 ordem: mais caro primeiro, fabricar no fim', l.map((x) => x.nome), ['Thick Leather', 'Silken Thread', 'Coarse Thread', 'Cured Medium Hide']);
igual('C2 Thick Leather', l[0], { id: '4304', nome: 'Thick Leather', qtd: 588, onde: 'leilao', unid: 563, teto: 619, total: 330784 });
igual('C3 vendedor sem teto', l[2], { id: '2320', nome: 'Coarse Thread', qtd: 70, onde: 'vendedor', unid: 10, teto: null, total: 700 });
igual('C4 fabricar sem preco', l[3].onde + '|' + l[3].total, 'fabricar|null');
igual('C5 tolerancia 0: teto igual ao da rota', linhasTrecho(trecho, itens, 0)[0].teto, 563);
const rotas = { fonte: { tipo: 'full', em: agora }, itens,
  profs: { leatherworking: { nome: 'Leatherworking', receitas: { 10548: { nome: 'Nightscape Pants' } },
    trechos: [{ de: 150, ate: 225, passos: [], fontes: {} }, trecho] } } };
const md = tabelaMateriais(rotas, { prof: 'leatherworking', de: 225 });
conferir('C6 so o trecho acima do 225', md.includes('### Leatherworking 225-250') && !md.includes('150-225'), md);
conferir('C7 passos com o nome', md.includes('Passos: Nightscape Pants 225-243 (42x).'), md);
conferir('C8 linha do Thick Leather', md.includes('| Thick Leather | 588 | leilao | 5s 63c | 6s 19c | 33g 07s 84c |'), md);
conferir('C9 total sem o fabricado', md.includes('| Total | | | | | 41g 54s 84c |'), md);
conferir('C10 fonte na primeira linha', md.startsWith('Precos: Full do CompraForever de '), md.split('\n')[0]);

const mdFolga = tabelaMateriais({ ...rotas, folga: 99 }, { prof: 'leatherworking', de: 225 });
conferir('C11 folga 99 diz o nivel na primeira linha', mdFolga.startsWith('Compra com folga de 99%'), mdFolga.split('\n')[0]);
conferir('C12 sem folga ou folga 0: sem a linha', !md.includes('folga') && !tabelaMateriais({ ...rotas, folga: 0 }).includes('folga'));

console.log(`testar-rota-auto: casos=${casos} erros=${erros}`);
process.exitCode = erros > 0 ? 1 : 0;

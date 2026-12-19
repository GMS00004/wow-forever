// Confere os crafts de um rotas.json contra a conta de referencia da folga (CONTRATO.md desta pasta, secoes 10.14 e 10.15).
// Para cada passo, monta o pacote pela regra do addon (intermediario com fonte F no `fontes` do trecho) e refaz a media e
// o numero com a folga do arquivo pela terceira implementacao (gerar-casos-folga.mjs). O `crafts` e o `media` gravados
// tem de bater: e a mesma conferencia do R20 do ferramentas\compra\testar-rota.mjs, sem precisar do addon.
// Uso: node conferir-rotas.mjs [<rotas.json>]   (padrao: dados\pregao\rotas.json)
// Saida: uma linha por divergencia e o resumo "conferir-rotas: passos=N divergencias=K folga=F"; codigo 1 com divergencia.
import { readFileSync, existsSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { casosDeRotas, referencia } from './gerar-casos-folga.mjs';

const AQUI = path.dirname(fileURLToPath(import.meta.url));
const arq = process.argv[2] ? path.resolve(process.argv[2]) : path.resolve(AQUI, '..', '..', '..', 'dados', 'pregao', 'rotas.json');
if (!existsSync(arq)) { console.log(`conferir-rotas: sem ${arq}`); process.exit(2); }
const rotas = JSON.parse(readFileSync(arq, 'utf8'));
const folga = rotas.folga ?? 0;
const credito = rotas.credito !== false;
let k = 0;
const casos = casosDeRotas(rotas);
for (const c of casos) {
  const r = referencia({ ...c, credito }, folga);
  const p = c.passo;
  const media = p.media ?? p.crafts;
  if (!r) { k++; console.log(`${c.id} ${c.nota}: passo quebrado na referencia, arquivo ${p.crafts}`); continue; }
  if (r.n !== p.crafts || (folga > 0 && r.media !== media)) {
    k++;
    console.log(`${c.id} ${c.nota}: arquivo crafts ${p.crafts} media ${media}, referencia crafts ${r.n} media ${r.media}`);
  }
}
console.log(`conferir-rotas: passos=${casos.length} divergencias=${k} folga=${folga}`);
process.exit(k ? 1 : 0);

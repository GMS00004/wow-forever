// Roda as bancadas da UIForever (rajada do Windfury, teclas e convite de LFG) e, com --mutantes, cada
// defeito plantado de cada uma: a bancada tem de pegar todos (alguma falha, ou o codigo quebrando).
// uso: node rodar.mjs [--mutantes] [--addon <pasta do UIForever>]
// Sai com 0 se tudo passou e todo mutante foi pego; com 1, se nao.
import fs from 'node:fs'; import path from 'node:path'; import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const aqui = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const mutantes = args.includes('--mutantes');
const ia = args.indexOf('--addon');
const extra = ia >= 0 ? ['--addon', args[ia + 1]] : [];
const bancadas = ['rajada.mjs', 'teclas.mjs', 'lfg.mjs'];

// os nomes dos mutantes ficam na tabela M de cada bancada
function nomesDosMutantes(arquivo) {
  const s = fs.readFileSync(path.join(aqui, arquivo), 'utf8');
  const i = s.indexOf('const M = {'); const j = s.indexOf('\n};', i);
  if (i < 0 || j < 0) return [];
  return [...s.slice(i, j).matchAll(/^\s*'([a-z0-9-]+)':\s*\[/gm)].map(m => m[1]);
}

function rodar(arquivo, mut) {
  const r = spawnSync(process.execPath, [path.join(aqui, arquivo), ...(mut ? [mut] : []), ...extra], { encoding: 'utf8' });
  const saida = (r.stdout || '') + (r.stderr || '');
  const m = saida.match(/casos\s+(\d+)\s+falhas\s+(\d+)/);
  return { saida, codigo: r.status, casos: m ? +m[1] : null, falhas: m ? +m[2] : null };
}

let ruim = 0, casos = 0, pegos = 0, total = 0;
for (const b of bancadas) {
  const r = rodar(b);
  if (r.codigo !== 0 || r.falhas !== 0) {
    ruim++;
    console.log('FALHA', b, r.casos === null ? 'nao terminou' : `casos ${r.casos} falhas ${r.falhas}`);
    for (const l of r.saida.split('\n').filter(l => /FALHOU|Error|TIMER/.test(l)).slice(0, 12)) console.log('  ' + l.trim());
    continue;
  }
  casos += r.casos;
  console.log('OK', b, `casos ${r.casos}`);
  if (!mutantes) continue;
  for (const m of nomesDosMutantes(b)) {
    total++;
    const rm = rodar(b, m);
    if (/mutante sem alvo/.test(rm.saida)) { ruim++; console.log('FALHA', b, m, 'mutante sem alvo: o codigo mudou, refaca o mutante'); continue; }
    const pego = rm.codigo !== 0 || rm.falhas === null || rm.falhas > 0;
    if (pego) pegos++; else { ruim++; console.log('FALHA', b, m, 'mutante nao pego'); }
  }
}
const resumo = `bancadas ${bancadas.length} casos ${casos}` + (mutantes ? ` mutantes pegos ${pegos} de ${total}` : '');
console.log(ruim ? 'FALHA ' + resumo : 'OK ' + resumo);
process.exit(ruim ? 1 : 0);

// Casos de ouro da folga de compra (CONTRATO.md desta pasta, secao 13; CompraForever\CONTRATO.md, secao 18).
// Terceira implementacao, independente do rota.mjs/legado.mjs e do Planejador.lua: a formula de referencia (escrita
// a partir do contrato) e o juiz, que e a conta exata do modelo de pacote por programacao dinamica.
//
// Uso:
//   node gerar-casos-folga.mjs            confere o casos-folga.json (refaz referencia e juiz pelas entradas gravadas)
//   node gerar-casos-folga.mjs --gerar    regrava o arquivo: casos sinteticos fixos + os passos do dados\pregao\rotas.json
//
// Saida: linhas "FALHA ..." e um resumo "casos-folga: casos=N erros=E"; codigo 1 com erro.
import { readFileSync, writeFileSync, existsSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const AQUI = path.dirname(fileURLToPath(import.meta.url));
const ARQ = path.join(AQUI, 'casos-folga.json');
const ROTAS = path.resolve(AQUI, '..', '..', '..', 'dados', 'pregao', 'rotas.json');

// Niveis de folga (em por cento) e o z da normal de cada um. 0 desliga a folga (crafts pela media, como antes).
export const NIVEIS = [90, 95, 99, 99.9];
export const Z = { 900: 1.2815515655446004, 950: 1.6448536269514722, 990: 2.3263478740408408, 999: 3.090232306167813 };
const chaveZ = (folga) => Math.floor(folga * 10 + 0.5);
const TOL = 1e-9;
const QUEDA = 0.5; // a cobertura pode ficar ate meio ponto percentual abaixo do nivel pedido

// ---------- modelo ----------

// Chance de ponto de uma receita na pericia x (a mesma regra dos tres lugares: laranja ate a amarela, reta ate a cinza).
function chance(r, x) {
  const pontos = r.pontos ?? 1;
  if (pontos <= 0) return 0;
  if (x < r.amarela) return 1;
  if (x >= r.cinza) return 0;
  return Math.min(1, Math.max(0, (r.cinza - x) / (r.cinza - r.amarela)));
}

// Componentes de um pacote (1 craft da receita do passo mais os intermediarios, quando ha credito) na pericia x:
// [{ k (crafts por pacote), c (chance), p (pontos por acerto) }], a principal primeiro.
function componentes(caso, x, comCredito) {
  const lista = [{ k: 1, c: chance(caso.principal, x), p: caso.principal.pontos ?? 1 }];
  if (comCredito) for (const f of caso.inter ?? []) lista.push({ k: f.num / f.den, c: chance(f, x), p: f.pontos ?? 1 });
  return lista;
}

// Media, variancia e terceiro cumulante dos pontos de um pacote.
function momentos(comp) {
  let g = 0, v = 0, w = 0;
  for (const { k, c, p } of comp) {
    g += k * c * p;
    v += k * c * (1 - c) * p * p;
    w += k * c * (1 - c) * (1 - 2 * c) * p * p * p;
  }
  return { g, v, w };
}

// Formula de referencia (contrato): crafts que cobrem o passo no nivel `folga`. Devolve { media, n } ou null se o passo
// quebra (ganho <= 0 em alguma pericia). folga 0 devolve a media.
export function referencia(caso, folga) {
  const s = Math.max(caso.s ?? caso.de, caso.de);
  const ate = Math.min(caso.ate, caso.corte ?? caso.ate);
  if (s >= ate) return { media: 0, n: 0 };
  const credito = caso.credito !== false;
  let mu = 0, V = 0, K = 0;       // com o credito
  let mu0 = 0, V0 = 0, K0 = 0;    // so a receita do passo
  let semPrincipal = false;
  for (let x = s; x < ate; x++) {
    const { g, v, w } = momentos(componentes(caso, x, credito));
    if (!(g > 0)) return null;
    mu += 1 / g;
    V += v / g ** 3;
    K += (3 * v * v) / g ** 5 - w / g ** 4;
    const m0 = momentos(componentes(caso, x, false));
    if (m0.g > 0) {
      mu0 += 1 / m0.g;
      V0 += m0.v / m0.g ** 3;
      K0 += (3 * m0.v * m0.v) / m0.g ** 5 - m0.w / m0.g ** 4;
    } else semPrincipal = true;
  }
  const media = Math.ceil(mu - TOL);
  if (!folga) return { media, n: media };
  const z = Z[chaveZ(folga)];
  if (!z) throw new Error(`nivel de folga fora da tabela: ${folga}`);
  const quantil = (m, vv, kk) => (vv > 1e-12 ? m + z * Math.sqrt(vv) + ((z * z - 1) / 6) * (kk / vv) : m);
  let t = quantil(mu, V, K);
  if (!semPrincipal) t = Math.min(t, quantil(mu0, V0, K0));
  return { media, n: Math.max(media, Math.ceil(t - TOL)) };
}

// Juiz: a conta exata do modelo de pacote. Em cada pacote, na pericia x do comeco dele, cada componente e uma serie de
// tentativas independentes (a parte inteira de k com chance c, e uma tentativa com chance frac(k) x c); os pontos somam
// e a pericia para no fim do passo. Devolve a funcao cobertura(n) = chance de fechar o passo com ate n pacotes.
export function juiz(caso) {
  const s = Math.max(caso.s ?? caso.de, caso.de);
  const ate = Math.min(caso.ate, caso.corte ?? caso.ate);
  const P = ate - s;
  const credito = caso.credito !== false;
  // distribuicao dos pontos de um pacote em cada pericia
  const saltos = [];
  for (let x = s; x < ate; x++) {
    let dist = new Map([[0, 1]]);
    const tenta = (prob, pts) => {
      if (!(prob > 0)) return;
      const nova = new Map();
      for (const [m, pr] of dist) {
        nova.set(m, (nova.get(m) || 0) + pr * (1 - prob));
        nova.set(m + pts, (nova.get(m + pts) || 0) + pr * prob);
      }
      dist = nova;
    };
    for (const { k, c, p } of componentes(caso, x, credito)) {
      const inteiro = Math.floor(k + 1e-12);
      for (let i = 0; i < inteiro; i++) tenta(c, p);
      const frac = k - inteiro;
      if (frac > 1e-12) tenta(frac * c, p);
    }
    saltos.push([...dist]);
  }
  const cob = [0];
  let est = new Float64Array(P + 1);
  est[0] = 1;
  const cobertura = (n) => {
    while (cob.length <= n) {
      const prox = new Float64Array(P + 1);
      prox[P] = est[P];
      for (let d = 0; d < P; d++) {
        if (!est[d]) continue;
        for (const [m, pr] of saltos[d]) prox[Math.min(P, d + m)] += est[d] * pr;
      }
      est = prox;
      cob.push(est[P]);
    }
    return cob[n];
  };
  const exato = (q) => {
    if (P <= 0) return 0;
    for (let n = 1; n <= 200000; n++) if (cobertura(n) >= q - 1e-12) return n;
    return Infinity;
  };
  return { cobertura, exato };
}

// ---------- casos ----------

const mdc = (a, b) => (b ? mdc(b, a % b) : a);

// Casos sinteticos fixos: as bordas do contrato.
function sinteticos() {
  const R = (amarela, cinza, pontos = 1) => ({ amarela, cinza, pontos });
  return [
    { id: 'sint-laranja', nota: 'tudo laranja: folga nao acrescenta nada', de: 1, ate: 30, principal: R(40, 60) },
    { id: 'sint-um-ponto-50', nota: 'um ponto com chance 50%', de: 100, ate: 101, principal: R(90, 110) },
    { id: 'sint-um-ponto-5', nota: 'um ponto com chance 5%', de: 109, ate: 110, principal: R(90, 110) },
    { id: 'sint-amarelo', nota: 'amarelo inteiro', de: 100, ate: 110, principal: R(100, 120) },
    { id: 'sint-verde-longo', nota: 'passo longo no verde', de: 225, ate: 243, principal: R(205, 245) },
    { id: 'sint-meio', nota: 'comeca no meio do passo', de: 90, ate: 130, s: 117, principal: R(90, 130) },
    { id: 'sint-corte', nota: 'corte antes do fim do passo', de: 70, ate: 90, corte: 75, principal: R(70, 90) },
    { id: 'sint-ate-a-cinza', nota: 'amarelo do comeco ate a cinza (20 pontos)', de: 70, ate: 90, principal: R(70, 90) },
    { id: 'sint-laranja-amarelo', nota: 'laranja ate 120 e amarelo depois', de: 90, ate: 130, principal: R(120, 135) },
    { id: 'sint-dois-pontos', nota: 'receita que da 2 pontos por acerto', de: 50, ate: 70, principal: R(40, 80, 2) },
    { id: 'sint-credito-laranja', nota: 'principal laranja com intermediario amarelo: nunca passa dos pontos', de: 100, ate: 120, principal: R(130, 150), inter: [{ num: 2, den: 1, amarela: 95, cinza: 125, pontos: 1 }] },
    { id: 'sint-credito-teto-principal', nota: 'principal laranja em passo curto: o numero sem credito (5) segura o com credito', de: 100, ate: 105, principal: R(130, 150), inter: [{ num: 1, den: 1, amarela: 0, cinza: 150, pontos: 1 }] },
    { id: 'sint-credito-amarelo', nota: 'principal e intermediario amarelos', de: 163, ate: 170, principal: R(165, 205), inter: [{ num: 2, den: 2, amarela: 150, cinza: 170, pontos: 1 }] },
    { id: 'sint-credito-fracao', nota: 'intermediario de 2 em 3 crafts', de: 200, ate: 215, principal: R(195, 225), inter: [{ num: 2, den: 3, amarela: 190, cinza: 220, pontos: 1 }] },
    { id: 'sint-credito-principal-cinza', nota: 'a principal ja nao da ponto e o intermediario da', de: 118, ate: 122, principal: R(100, 120), inter: [{ num: 1, den: 1, amarela: 115, cinza: 135, pontos: 1 }] },
    { id: 'sint-sem-credito', nota: 'credito desligado ignora o intermediario', de: 163, ate: 170, credito: false, principal: R(165, 205), inter: [{ num: 2, den: 2, amarela: 150, cinza: 170, pontos: 1 }] },
    { id: 'sint-quebrado', nota: 'ganho zero no meio: passo quebrado', de: 100, ate: 125, principal: R(100, 120) },
    { id: 'sint-feito', nota: 'pericia ja no fim do passo', de: 70, ate: 90, s: 90, principal: R(70, 90) },
  ];
}

// Passos das rotas reais (dados\pregao\rotas.json): a receita do passo e o pacote pela regra do addon (intermediario
// com fonte F no trecho, ate 3 niveis, sem ciclo, so o que se aprende ate a pericia de do passo).
function reais() {
  if (!existsSync(ROTAS)) throw new Error(`sem ${ROTAS}: rode o rota-auto.mjs antes de --gerar`);
  const rotas = JSON.parse(readFileSync(ROTAS, 'utf8'));
  return { casos: casosDeRotas(rotas, true), origem: { rotasGeradoEm: rotas.geradoEm, build: rotas.build } };
}

// Um caso por passo de um rotas.json (com `meios`, um em cada quatro tambem a partir do meio). Cada caso leva `passo`,
// o passo do arquivo, para quem quiser comparar com o crafts e o media gravados (conferir-rotas.mjs).
export function casosDeRotas(rotas, meios = false) {
  const casos = [];
  for (const slug of Object.keys(rotas.profs).sort()) {
    const prof = rotas.profs[slug];
    const receitas = prof.receitas;
    prof.trechos.forEach((trecho, ti) => {
      trecho.passos.forEach((p, pi) => {
        const rec = receitas[p.magia];
        if (!rec) return;
        const inter = [];
        const desce = (r, num, den, nivel, caminho) => {
          for (const [id, qtd] of r.reagentes ?? []) {
            const fo = trecho.fontes?.[id];
            if (!fo || fo.f !== 'F') continue;
            const fr = receitas[fo.magia];
            if (!fr || caminho.has(fo.magia)) continue;
            if (fr.origem !== 'inicial' && (fr.aprende ?? 1) > p.de) continue;
            const pq = Math.max(1, fr.qtd ?? 1);
            let n2 = num * qtd, d2 = den * pq;
            const m = mdc(n2, d2);
            n2 /= m; d2 /= m;
            inter.push({ num: n2, den: d2, amarela: fr.amarela ?? 0, cinza: fr.cinza ?? 0, pontos: fr.pontos ?? 1 });
            if (nivel < 3) {
              caminho.add(fo.magia);
              desce(fr, n2, d2, nivel + 1, caminho);
              caminho.delete(fo.magia);
            }
          }
        };
        desce(rec, 1, 1, 1, new Set());
        const base = { nota: `${rec.nome} ${p.de}-${p.ate}`, de: p.de, ate: p.ate, principal: { amarela: rec.amarela ?? 0, cinza: rec.cinza ?? 0, pontos: rec.pontos ?? 1 } };
        if (inter.length) base.inter = inter;
        const caso = { id: `${slug}-t${ti + 1}-p${pi + 1}`, ...base };
        if (!meios) Object.defineProperty(caso, 'passo', { value: p, enumerable: false });
        casos.push(caso);
        // um em cada quatro passos tambem a partir do meio (o addon refaz a conta da pericia de agora)
        if (meios && casos.length % 4 === 0 && p.ate - p.de >= 4) casos.push({ id: `${slug}-t${ti + 1}-p${pi + 1}-meio`, ...base, s: p.de + Math.floor((p.ate - p.de) / 2) });
      });
    });
  }
  return casos;
}

// ---------- esperado e conferencia ----------

function esperadoDe(caso) {
  const r0 = referencia(caso, 0);
  if (r0 === null) return { quebrado: true };
  const J = juiz(caso);
  const esp = { media: r0.media, coberturaMedia: Number((J.cobertura(r0.media) * 100).toFixed(2)), niveis: {} };
  for (const f of NIVEIS) {
    const n = referencia(caso, f).n;
    esp.niveis[String(f)] = { n, exato: J.exato(f / 100), cobertura: Number((J.cobertura(n) * 100).toFixed(2)) };
  }
  return esp;
}

function conferir(arquivo) {
  let erros = 0;
  const falha = (m) => { erros++; console.log(`FALHA ${m}`); };
  const tot = Object.fromEntries(NIVEIS.map((f) => [String(f), { n: 0, exato: 0, pior: 100 }]));
  let media = 0;
  for (const caso of arquivo.casos) {
    const esp = esperadoDe(caso);
    if (JSON.stringify(esp) !== JSON.stringify(caso.esperado)) falha(`${caso.id}: o esperado gravado nao bate com a referencia refeita (${JSON.stringify(caso.esperado)} x ${JSON.stringify(esp)})`);
    if (esp.quebrado) continue;
    media += esp.media;
    let antes = esp.media;
    for (const f of NIVEIS) {
      const e = esp.niveis[String(f)];
      if (e.n < esp.media) falha(`${caso.id} folga ${f}: ${e.n} crafts, abaixo da media ${esp.media}`);
      if (e.n < antes) falha(`${caso.id} folga ${f}: ${e.n} crafts, menos que no nivel anterior (${antes})`);
      if (esp.media > 0 && e.cobertura < f - QUEDA) falha(`${caso.id} folga ${f}: ${e.n} crafts cobrem ${e.cobertura}% (juiz pede ${e.exato})`);
      antes = e.n;
      const t = tot[String(f)];
      t.n += e.n; t.exato += e.exato; t.pior = Math.min(t.pior, esp.media > 0 ? e.cobertura : 100);
    }
    // a conta nao pode crescer quando a pericia sobe dentro do passo
    const fim = Math.min(caso.ate, caso.corte ?? caso.ate);
    for (const f of [0, ...NIVEIS]) {
      let ant = Infinity;
      for (let s = Math.max(caso.s ?? caso.de, caso.de); s <= fim; s++) {
        const r = referencia({ ...caso, s }, f);
        if (r.n > ant) { falha(`${caso.id} folga ${f}: de ${s - 1} para ${s} a conta sobe de ${ant} para ${r.n}`); break; }
        ant = r.n;
      }
    }
  }
  for (const f of NIVEIS) {
    const t = tot[String(f)];
    console.log(`# folga ${f}: crafts ${t.n} (media ${media}, juiz ${t.exato}, a mais que o juiz ${t.n - t.exato}), pior cobertura ${t.pior}%`);
  }
  console.log(`casos-folga: casos=${arquivo.casos.length} erros=${erros}`);
  return erros;
}

function principal() {
  const gerar = process.argv.includes('--gerar');
  let arquivo;
  if (gerar) {
    const { casos, origem } = reais();
    const todos = [...sinteticos(), ...casos].map((c) => ({ ...c, esperado: esperadoDe(c) }));
    arquivo = { esquema: 1, niveis: NIVEIS, z: Z, queda: QUEDA, origem, casos: todos };
    // um caso por linha, para o diff do arquivo se ler
    const cab = JSON.stringify({ esquema: 1, niveis: NIVEIS, z: Z, queda: QUEDA, origem }).slice(0, -1);
    writeFileSync(ARQ, `${cab},"casos":[\n${todos.map((c) => JSON.stringify(c)).join(',\n')}\n]}\n`);
    console.log(`gravado ${ARQ}`);
  } else {
    if (!existsSync(ARQ)) { console.log(`FALHA sem ${ARQ}: rode com --gerar`); console.log('casos-folga: casos=0 erros=1'); process.exit(1); }
    arquivo = JSON.parse(readFileSync(ARQ, 'utf8'));
  }
  process.exit(conferir(arquivo) ? 1 : 0);
}

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) principal();

// Folga de compra (CONTRATO.md desta pasta, secao 10.14): em vez da media, o numero de crafts que cobre o passo num nivel
// escolhido (90, 95, 99 ou 99.9% das vezes). Mesma aritmetica do Planejador.lua do CompraForever (aproximacao de
// Cornish-Fisher do quantil de uma soma). Funcoes puras.

export const NIVEIS_FOLGA = [0, 90, 95, 99, 99.9];
export const FOLGA_PADRAO = 99;

// z da normal de cada nivel; chave = floor(folga * 10 + 0.5).
export const Z_FOLGA = { 900: 1.2815515655446004, 950: 1.6448536269514722, 990: 2.3263478740408408, 999: 3.090232306167813 };

const TOLERANCIA = 1e-9;

// "0.99" e "99" valem 99; "0.999" e "99.9" valem 99.9; "0" desliga. Valor ate 1 e fracao; acima de 1, por cento.
// Fora da lista dos niveis: Error.
export function lerFolga(texto) {
  const v = Number(String(texto ?? '').trim());
  const erro = () => new Error(`--folga fora da lista: ${texto} (valem ${NIVEIS_FOLGA.join(', ')} por cento; 0 desliga)`);
  if (String(texto ?? '').trim() === '' || !Number.isFinite(v) || v < 0) throw erro();
  const pct = Math.round((v <= 1 ? v * 100 : v) * 10) / 10;
  if (!NIVEIS_FOLGA.includes(pct)) throw erro();
  return pct;
}

// pontos: um pacote por pericia do passo; cada pacote e uma lista de componentes { k, c, p } com a receita principal
// primeiro (k = crafts por pacote, c = chance de ponto, p = pontos por acerto). Devolve { media, n, esperado } ou null
// se algum ganho for <= 0. esperado e o mu, sem arredondar.
export function craftsComFolga(pontos, folga) {
  let mu = 0, V = 0, K = 0;       // com o credito
  let mu0 = 0, V0 = 0, K0 = 0;    // so a receita do passo (o primeiro componente)
  let semPrincipal = false;
  for (const pacote of pontos) {
    let g = 0, v = 0, w = 0;
    let g0 = 0, v0 = 0, w0 = 0;
    pacote.forEach(({ k, c, p }, i) => {
      g += k * c * p;
      v += k * c * (1 - c) * p * p;
      w += k * c * (1 - c) * (1 - 2 * c) * p * p * p;
      if (i === 0) {
        g0 = g; v0 = v; w0 = w;
      }
    });
    if (!(g > 0)) return null;
    mu += 1 / g;
    V += v / g ** 3;
    K += (3 * v * v) / g ** 5 - w / g ** 4;
    if (g0 > 0) {
      mu0 += 1 / g0;
      V0 += v0 / g0 ** 3;
      K0 += (3 * v0 * v0) / g0 ** 5 - w0 / g0 ** 4;
    } else semPrincipal = true;
  }
  const media = Math.ceil(mu - TOLERANCIA);
  if (!folga) return { media, n: media, esperado: mu };
  const z = Z_FOLGA[Math.floor(folga * 10 + 0.5)];
  if (!z) throw new Error(`nivel de folga fora da tabela: ${folga}`);
  const quantil = (m, vv, kk) => (vv > 1e-12 ? m + z * Math.sqrt(vv) + ((z * z - 1) / 6) * (kk / vv) : m);
  let t = quantil(mu, V, K);
  if (!semPrincipal) t = Math.min(t, quantil(mu0, V0, K0));
  return { media, n: Math.max(media, Math.ceil(t - TOLERANCIA)), esperado: mu };
}

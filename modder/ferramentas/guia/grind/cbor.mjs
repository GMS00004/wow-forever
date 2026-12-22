// Decodificador CBOR minimo (RFC 8949) para as linhas do QuestieDB "baked" (o TOC guarda cada
// registro em CBOR e base64). So o que o QuestieDB usa: inteiros, bytes, texto, lista, mapa,
// simples (false, true, nil) e float de 16, 32 e 64 bits. Mapa vira objeto JS (chave numerica
// vira texto, como em qualquer objeto JS).

export function decodificarCbor(buf) {
  const dv = new DataView(buf.buffer, buf.byteOffset, buf.byteLength);
  let p = 0;
  function tamanho(info) {
    if (info < 24) return info;
    if (info === 24) { const v = dv.getUint8(p); p += 1; return v; }
    if (info === 25) { const v = dv.getUint16(p); p += 2; return v; }
    if (info === 26) { const v = dv.getUint32(p); p += 4; return v; }
    if (info === 27) { const v = Number(dv.getBigUint64(p)); p += 8; return v; }
    throw new Error(`CBOR: tamanho indefinido ou invalido (${info}) na posicao ${p}`);
  }
  function half(h) {
    const s = (h & 0x8000) ? -1 : 1, e = (h >> 10) & 0x1f, f = h & 0x3ff;
    if (e === 0) return s * 2 ** -14 * (f / 1024);
    if (e === 31) return f ? NaN : s * Infinity;
    return s * 2 ** (e - 15) * (1 + f / 1024);
  }
  function item() {
    const ib = dv.getUint8(p); p += 1;
    const tipo = ib >> 5, info = ib & 0x1f;
    switch (tipo) {
      case 0: return tamanho(info);
      case 1: return -1 - tamanho(info);
      case 2: { const n = tamanho(info); const v = buf.subarray(p, p + n); p += n; return v; }
      case 3: { const n = tamanho(info); const v = new TextDecoder().decode(buf.subarray(p, p + n)); p += n; return v; }
      case 4: { const n = tamanho(info); const a = []; for (let i = 0; i < n; i++) a.push(item()); return a; }
      case 5: { const n = tamanho(info); const o = {}; for (let i = 0; i < n; i++) { const k = item(); o[k] = item(); } return o; }
      case 6: tamanho(info); return item(); // tag: ignora a marca, fica o valor
      case 7:
        if (info === 20) return false;
        if (info === 21) return true;
        if (info === 22 || info === 23) return null;
        if (info === 25) { const v = half(dv.getUint16(p)); p += 2; return v; }
        if (info === 26) { const v = dv.getFloat32(p); p += 4; return v; }
        if (info === 27) { const v = dv.getFloat64(p); p += 8; return v; }
        throw new Error(`CBOR: simples ${info} nao suportado`);
    }
    throw new Error('CBOR: tipo impossivel');
  }
  const v = item();
  if (p !== buf.length) throw new Error(`CBOR: sobraram ${buf.length - p} bytes`);
  return v;
}

// Lista de valores (CBOR em sequencia no mesmo buffer), para conferencia
export function base64Cbor(s) {
  return decodificarCbor(Buffer.from(s, 'base64'));
}

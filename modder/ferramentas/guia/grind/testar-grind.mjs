#!/usr/bin/env node
// Testes da aba Grind (ARQUITETURA.md do GuiaForever, secao 16), sem o jogo:
//   1. o decodificador CBOR (cbor.mjs) contra vetores da RFC 8949;
//   2. o GrindDB.lua gerado: formato, faixas (nivel 1 a 63, nunca so nivel 1) e duas regressoes de 2026-12-20 (Dun Morogh vazia porque a zona 1
//      vinha como lista no CBOR; os Pack Kodo nivel 60 da Crossroads entrando como bicho de grind);
//   3. o Grind.lua com dados de mentira: a ordem "Best for level", o filtro de faccao, vermelho e cinza fora,
//      e a busca (uma linha por zona e por ponto, com sel = { "grind", id }).
// Uso: node testar-grind.mjs        Saida: 0 sem falha; 1 com falha. Imprime "GRIND-TESTE casos=N falhas=M".

import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
import { fileURLToPath } from 'node:url';
import { decodificarCbor } from './cbor.mjs';

const require = createRequire(import.meta.url);
const HERE = path.dirname(fileURLToPath(import.meta.url));
const ADDON = path.resolve(HERE, '..', '..', '..', 'addons-proprios', 'GuiaForever');
const { lua, lauxlib, lualib, to_luastring, to_jsstring } = require('fengari');

let casos = 0, falhas = 0;
function confere(nome, ok, detalhe = '') {
  casos++;
  if (!ok) { falhas++; console.log(`FALHA ${nome}${detalhe ? ': ' + detalhe : ''}`); }
}

// ---------- 1. CBOR ----------
const vetores = [
  ['00', 0], ['17', 23], ['1818', 24], ['190100', 256], ['3901f3', -500], ['20', -1],
  ['f93c00', 1], ['f9c400', -4], ['fa47c35000', 100000], ['fb3ff199999999999a', 1.1],
  ['f4', false], ['f5', true], ['f6', null], ['6161', 'a'], ['83010203', [1, 2, 3]],
  ['a201020304', { 1: 2, 3: 4 }], ['a1616101', { a: 1 }], ['8301820203820405', [1, [2, 3], [4, 5]]],
];
for (const [hex, esperado] of vetores) {
  let v;
  try { v = decodificarCbor(Buffer.from(hex, 'hex')); } catch (e) { v = `erro ${e.message}`; }
  confere(`cbor ${hex}`, JSON.stringify(v) === JSON.stringify(esperado), `${JSON.stringify(v)} != ${JSON.stringify(esperado)}`);
}
const bytes = decodificarCbor(Buffer.from('4401020304', 'hex'));
confere('cbor bytes', bytes instanceof Uint8Array && bytes.length === 4 && bytes[3] === 4);
let sobrou = false;
try { decodificarCbor(Buffer.from('0000', 'hex')); } catch { sobrou = true; }
confere('cbor sobra de bytes vira erro', sobrou);

// ---------- Lua (fengari) ----------
function rodarLua(codigo, globais) {
  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  for (const [k, v] of Object.entries(globais)) {
    lua.lua_pushstring(L, to_luastring(v));
    lua.lua_setglobal(L, to_luastring(k));
  }
  if (lauxlib.luaL_loadstring(L, to_luastring(codigo)) !== lua.LUA_OK) return `carga: ${to_jsstring(lua.lua_tostring(L, -1))}`;
  if (lua.lua_pcall(L, 0, 1, 0) !== lua.LUA_OK) return `execucao: ${to_jsstring(lua.lua_tostring(L, -1))}`;
  return lua.lua_isstring(L, -1) ? to_jsstring(lua.lua_tostring(L, -1)) : '';
}

// Cada linha devolvida pelo Lua e uma falha
function casosLua(grupo, codigo, globais) {
  const r = rodarLua(codigo, globais);
  const linhas = r.split('\n').filter(Boolean);
  const total = Number((/^CASOS (\d+)$/m.exec(r) ?? [])[1] ?? 0);
  for (const l of linhas) {
    if (l.startsWith('CASOS ')) continue;
    falhas++; casos++;
    console.log(`FALHA ${grupo}: ${l}`);
  }
  casos += total;
  if (!total) { falhas++; console.log(`FALHA ${grupo}: o Lua nao rodou os casos (${r.slice(0, 200)})`); }
}

// ---------- 2. GrindDB.lua ----------
const dbLua = fs.readFileSync(path.join(ADDON, 'GrindDB.lua'), 'utf8');
casosLua('GrindDB', `
local ns = {}
assert(load(DB_SRC, "=GrindDB.lua"))("GuiaForever", ns)
local g, erros, n = ns.grindDB, {}, 0
local function ok(c, msg) n = n + 1; if not c then erros[#erros + 1] = msg end end
ok(type(g) == "table" and type(g.zonas) == "table" and type(g.nomes) == "table", "ns.grindDB sem zonas ou nomes")
ok(#g.zonas >= 40, "so " .. #g.zonas .. " zonas")
local porId, pontos, ruins = {}, 0, 0
for _, z in ipairs(g.zonas) do
  porId[z.id] = z
  if not (type(z.mapa) == "number" and type(z.nome) == "string" and type(z.c) == "table") then ruins = ruins + 1 end
  for _, c in ipairs(z.c) do
    pontos = pontos + 1
    local m = c[4]
    if not (c[1] >= 0 and c[1] <= 100 and c[2] >= 0 and c[2] <= 100 and type(m) == "table" and #m > 0 and #m % 5 == 0) then
      ruins = ruins + 1
    else
      for i = 1, #m, 5 do
        local nome, lo, hi, q, caca = g.nomes[m[i]], m[i + 1], m[i + 2], m[i + 3], m[i + 4]
        if not (nome and lo >= 1 and hi >= 2 and hi <= 63 and lo <= hi and q >= 1 and caca >= 1 and caca <= 7) then ruins = ruins + 1 end
      end
    end
  end
end
ok(ruins == 0, ruins .. " zonas, pontos ou bichos fora do formato")
ok(pontos >= 1500, "so " .. pontos .. " pontos")
ok(porId[1] and #porId[1].c >= 20, "Dun Morogh (zona 1) com menos de 20 pontos: a zona 1 voltou a sumir")
local function temBicho(zona, nomeBicho, nomeArea)
  for _, c in ipairs(zona and zona.c or {}) do
    for i = 1, #c[4], 5 do
      if g.nomes[c[4][i]] == nomeBicho and (not nomeArea or c[3] == nomeArea) then return true end
    end
  end
  return false
end
ok(temBicho(porId[17], "Venture Co. Drudger", "The Sludge Fen"), "Barrens sem Venture Co. Drudger na The Sludge Fen")
ok(temBicho(porId[1], "Rockjaw Trogg"), "Dun Morogh sem Rockjaw Trogg")
ok(not temBicho(porId[17], "Pack Kodo") and not temBicho(porId[17], "Off-Duty Pack Kodo"), "Pack Kodo da Crossroads voltou como bicho de grind")
ok(not temBicho(porId[36], "Breanni"), "povo de Dalaran (Breanni) voltou como bicho de grind")
local out = {}
for _, e in ipairs(erros) do out[#out + 1] = e end
out[#out + 1] = "CASOS " .. n
return table.concat(out, "\\n")
`, { DB_SRC: dbLua });

// ---------- 3. Grind.lua com dados de mentira ----------
const grindLua = fs.readFileSync(path.join(ADDON, 'Grind.lua'), 'utf8');
casosLua('Grind.lua', `
local erros, n = {}, 0
local function ok(c, msg) n = n + 1; if not c then erros[#erros + 1] = msg end end
local function limpo(s) return (tostring(s or ""):gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")) end
local function novoNs(faccao)
  local ns = { estado = { faccao = faccao, mapa = 1439 } }
  ns.grindDB = {
    versao = 1, raio = 100,
    nomes = { "Low Mob", "Same Mob", "Horde Target", "Red Mob", "Grey Mob", "Far Mob" },
    zonas = {
      { id = 148, mapa = 1439, nome = "Testshore", c = {
        { 50, 50, "Low Camp", { 1, 12, 12, 30, 3 } },   -- 30 x (1 - 4/9) = 16.7
        { 60, 60, "Same Camp", { 2, 16, 16, 20, 3 } },  -- 20 x 1 = 20
        { 70, 70, "Horde Camp", { 3, 16, 16, 50, 2 } }, -- so a Horda caca
        { 80, 80, "Red Camp", { 4, 22, 22, 60, 3 } },   -- vermelho: fora
        { 10, 10, "Grey Camp", { 5, 5, 5, 80, 3 } },    -- cinza: fora
      } },
      { id = 400, mapa = 1441, nome = "Highlands", c = { { 30, 30, nil, { 6, 40, 42, 25, 3 } } } },
    },
  }
  assert(load(GRIND_SRC, "=Grind.lua"))("GuiaForever", ns)
  return ns
end
local function melhores(b)
  local d, r, dentro = b[1], {}, false
  for _, x in ipairs(d.detalhe) do
    if x.t == "sec" then dentro = (x.id == "grind-voce" or x.id == "grind-melhor") end
    if dentro and x.t == "item" then r[#r + 1] = limpo(x.s) end
  end
  return r, d
end

-- Alianca, nivel 16, na zona de teste
local ns = novoNs("Alliance")
local b = {}
ns.abasConstrutores.grind(b, { nivel = 16 })
ok(b[1] and b[1].t == "duas" and b[1].id == "grind", "a aba nao devolveu um bloco duas com id grind")
local m, d = melhores(b)
ok(d.atual == "148", "nao abriu na zona atual (atual = " .. tostring(d.atual) .. ")")
ok(m[1] and m[1]:find("Same Camp", 1, true), "o primeiro nao e o Same Camp: " .. tostring(m[1]))
ok(m[2] and m[2]:find("Low Camp", 1, true), "o segundo nao e o Low Camp: " .. tostring(m[2]))
ok(#m == 2, "Best for level devia ter 2 pontos (sem Horde, Red e Grey), tem " .. #m)
local lista = {}
for _, e in ipairs(d.lista) do lista[#lista + 1] = e.id end
ok(lista[1] == "_melhor" and lista[2] == "148", "lista da esquerda fora da ordem: " .. table.concat(lista, ","))
ok(#lista == 2, "Highlands (40-42) nao devia aparecer sem Show all")
local b2 = {}
ns.abasConstrutores.grind(b2, { nivel = 16, tudo = true })
ok(#b2[1].lista == 3, "com Show all devia listar as duas zonas")

-- Horda: o Horde Camp passa a primeiro
ns = novoNs("Horde")
b = {}
ns.abasConstrutores.grind(b, { nivel = 16 })
m = melhores(b)
ok(m[1] and m[1]:find("Horde Camp", 1, true), "na Horda o primeiro devia ser o Horde Camp: " .. tostring(m[1]))

-- Busca: uma linha por zona e por ponto, com sel
ns = novoNs("Alliance")
b = {}
ns.abasConstrutores.grind(b, { nivel = 16, busca = true })
local achou, semSel = false, 0
for _, x in ipairs(b) do
  if x.t ~= "item" or type(x.sel) ~= "table" or x.sel[1] ~= "grind" then semSel = semSel + 1 end
  if tostring(x.s):find("Same Camp (Testshore)", 1, true) and x.sel and x.sel[2] == "148" then achou = true end
end
ok(semSel == 0, semSel .. " linhas da busca sem sel")
ok(achou, "a busca nao trouxe Same Camp (Testshore) com sel 148")

-- Escolha salva fora da lista curta (veio da busca): entra na lista
ns = novoNs("Alliance")
ns.ui = { selecionado = function(id, padrao) if id == "grind" then return "400" end return padrao end }
b = {}
ns.abasConstrutores.grind(b, { nivel = 16 })
ok(b[1].atual == "400", "a zona escolhida pela busca (400) nao abriu")

local out = {}
for _, e in ipairs(erros) do out[#out + 1] = e end
out[#out + 1] = "CASOS " .. n
return table.concat(out, "\\n")
`, { GRIND_SRC: grindLua });

console.log(`GRIND-TESTE casos=${casos} falhas=${falhas}`);
process.exit(falhas ? 1 : 0);

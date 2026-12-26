// Bancada do botao de convite da janela de LFG (UIForever 0.18.0 em diante): papeis que faltam,
// espera entre buscas, refazer a busca so por clique ou tecla, e o raide; o codigo real no fengari.
import fs from 'node:fs'; import { createRequire } from 'node:module';
// uso: node lfg.mjs [mutante] [--addon <pasta do UIForever>]  (sem --addon: addons-proprios\UIForever)
import path from 'node:path'; import { fileURLToPath } from 'node:url';
const aqui = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2); const ia = args.indexOf('--addon');
const addon = ia >= 0 ? args.splice(ia, 2)[1] : path.resolve(aqui, '../../../addons-proprios/UIForever');
const guia = path.resolve(aqui, '..'); const mut = args[0];
const require = createRequire(guia + '/package.json');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');
let motor = fs.readFileSync(addon + '/UIForever.lua', 'utf8').replaceAll('\r\n', '\n');
const config = fs.readFileSync(addon + '/Config.lua', 'utf8').replaceAll('\r\n', '\n');
const M = {
  'dano-antes': [`if dungeon and #procura > 1 and procura[#procura][1] == "DAMAGER" then procura[#procura] = nil end`, ''],
  'sem-espera': [`if falta > 0 then return "No "`, `if false then return "No "`],
  'busca-e-convida': [`  elseif b.refaz then`, `  end\n  if b.refaz or nome then`],
  'busca-no-timer': [`    texto, b.refaz = convite.semNinguem(convite.rotulo(papeis) .. convite.rotuloNivel())`, `    texto, b.refaz = convite.semNinguem(convite.rotulo(papeis) .. convite.rotuloNivel()) if b.refaz then convite.buscar() end`],
  'sem-guia': [`if guia and guia:IsVisible() and guia:IsEnabled() then pcall(guia.Click, guia) end`, ''],
};
if (mut) { if (!motor.includes(M[mut][0])) throw new Error('mutante sem alvo ' + mut); motor = motor.replace(M[mut][0], () => M[mut][1]); }
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
const roda = (src, nome) => { if (lauxlib.luaL_loadbuffer(L, to_luastring(src), null, to_luastring('@' + nome)) || lua.lua_pcall(L, 0, 0, 0)) throw new Error(nome + ': ' + lua.lua_tojsstring(L, -1)); };
const q = s => '[====[\n' + s + ']====]';
roda(`
FONTE_MOTOR = ${q(motor)}  FONTE_CONFIG = ${q(config)}
falhas, casos = 0, 0
function espero(nome, a, b) casos = casos + 1; if a ~= b then falhas = falhas + 1; print("FALHOU", nome, "veio:", a, "esperado:", b) end end
AGORA, MAO, COMBATE = 1000, false, false
buscas, convites, bloqueios, sons, erros = {}, {}, 0, 0, {}
GRUPO = { TANK = 0, HEALER = 0, DAMAGER = 1 }; NUM = 1; LIDER = true; RAIDE = false
LISTA, VISIVEL, ATIV, CATEG = {}, true, { 1983 }, 2
quadros = {}
local env = setmetatable({}, { __index = function(_, k) return rawget(_G, k) end }); env._G = env; ENV = env
local espera = {}
function novo(tipo, nome) local o = { _ev = {}, _on = true, _txt = "" }
  local met = {
    SetScript = function(_, ev, fn) o["s_" .. ev] = fn end, RegisterEvent = function(_, e) o._ev[e] = true end,
    SetText = function(_, t) o._txt = t end, GetText = function() return o._txt end,
    GetTextWidth = function() return #o._txt * 6 end, GetWidth = function() return 180 end, GetHeight = function() return 28 end,
    IsVisible = function() return VISIVEL end, IsShown = function() return VISIVEL end, IsEnabled = function() return o._on end,
    Click = function(_, b) if o._on and o.s_OnClick then o.s_OnClick(o, b or "LeftButton") end end,
  }
  setmetatable(o, { __index = function(_, k) return met[k] or (k:match("^%u") and k ~= "GroupInviteButton" and function() end) or nil end })
  quadros[#quadros + 1] = o; if nome then env[nome] = o end; return o end
env.CreateFrame = novo
env.LFGBrowseFrame = { GroupInviteButton = novo(), CategoryDropdown = { GetValue = function() return CATEG end }, ActivityDropdown = { selectedValues = ATIV } }
env.LFGUtil_GetFilteredActivities = function() return { 11, 12, 13 } end
env.date = function() return "d" end; env.print = function() end
env.UnitClass = function() return "Shaman", "SHAMAN" end
env.InCombatLockdown = function() return COMBATE end
env.GetTime = function() return AGORA end
env.C_Timer = { After = function(_, fn) espera[#espera + 1] = fn end }
env.hooksecurefunc = function(t, k, fn) if type(t) ~= "table" or type(t[k]) ~= "function" then return end local v = t[k]; t[k] = function(...) v(...); fn(...) end end
env.IsInGroup = function() return NUM > 1 end; env.IsInRaid = function() return RAIDE end
env.GetNumGroupMembers = function() return NUM end; env.GetGroupMemberCounts = function() return GRUPO end
env.UnitIsGroupLeader = function() return LIDER end; env.UnitIsGroupAssistant = function() return false end
env.PlaySound = function() sons = sons + 1 end
env.GameTooltip = novo(); env.GameTooltip.IsOwned = function() return false end
env.UIErrorsFrame = { AddMessage = function(_, t) erros[#erros + 1] = t end }
env.C_PartyInfo = { InviteUnit = function(n) convites[#convites + 1] = n end }
env.C_LFGList = {
  Search = function(...) if not MAO then bloqueios = bloqueios + 1 end buscas[#buscas + 1] = { ... } end,
  GetFilteredSearchResults = function() local ids = {} for i in ipairs(LISTA) do ids[i] = i end return #ids, ids end,
  GetSearchResultInfo = function(i) local p = LISTA[i]; return p and { leaderName = p[1], numMembers = 1, isDelisted = p.fora or false, hasSelf = false } end,
  GetSearchResultPlayerInfo = function(i) local p = LISTA[i]; return { level = p[3], lfgRoles = { tank = p[2] == "T", healer = p[2] == "H", dps = p[2] == "D" }, classFilename = "WARRIOR" } end,
  HasActiveEntryInfo = function() return true end, GetActiveEntryInfo = function() return nil end,
}
env.ElvUI = { { mynameRealm = "X", db = {} } }; env.ElvDB = { profileKeys = { X = "P" }, profiles = { P = {} } }
env.GetCurrentBindingSet = function() return 1 end; env.GetBindingAction = function() return "" end; env.SetBinding = function() end; env.SaveBindings = function() end
env.SlashCmdList = {}
assert(load(FONTE_CONFIG, "Config", "t", env))(); assert(load(FONTE_MOTOR, "Motor", "t", env))()
local principal for _, o in ipairs(quadros) do if o.s_OnEvent and o._ev.ADDON_LOADED then principal = o end end
principal.s_OnEvent(principal, "ADDON_LOADED", "UIForever"); principal.s_OnEvent(principal, "PLAYER_ENTERING_WORLD", true)
principal.s_OnEvent(principal, "ADDON_LOADED", "Outro")
B = env.UIForeverConviteBotao; assert(B, "botao nao nasceu")
function clicar(b) MAO = true; B:Click(b); MAO = false end
function evento(e, m) for _, o in ipairs(quadros) do if o._ev[e] and o.s_OnEvent then o.s_OnEvent(o, e, m) end end end
function chegou(l) LISTA = l; evento("LFG_LIST_SEARCH_RESULTS_RECEIVED") end
function passar(s) for i = 1, s * 2 do AGORA = AGORA + 0.5; B.s_OnUpdate(B, 0.6) end end
`, 'mundo');
roda(`
-- 1. falta so o tank (o dono de dano, um healer e mais dois de dano)
GRUPO = { TANK = 0, HEALER = 1, DAMAGER = 3 }; NUM = 4
LISTA = { { "Dps Um", "D", 30 } }; passar(1)
espero("sem tank, oferece busca", B:GetText(), "Refresh: no Tank")
clicar(); espero("uma busca", #buscas, 1); espero("nenhum convite", #convites, 0); espero("categoria", buscas[1][1], 2); espero("idioma nil", buscas[1][4], nil); espero("atividade", buscas[1][7][1], 1983)
espero("copia, nao a tabela da Blizzard", buscas[1][7] ~= ATIV, true)
espero("mostra buscando", B:GetText(), "Searching..."); clicar(); clicar(); espero("clique durante a busca nao faz nada", #buscas, 1)
local s0 = sons; AGORA = AGORA + 0.5; chegou({ { "Dps Um", "D", 30 }, { "Tank Bom", "T", 31 } })
espero("tank aparece no botao", B:GetText(), "Tank: Tank Bom 31"); espero("toca o som", sons, s0 + 1)
clicar(); espero("convida o tank", convites[1], "Tank Bom"); espero("um convite", #convites, 1); espero("sem busca junto", #buscas, 1)
espero("conta a espera", B:GetText(), "No Tank, wait 5s"); clicar(); espero("na espera nao busca", #buscas, 1); espero("na espera nao convida", #convites, 1)
passar(5); espero("volta a oferecer", B:GetText(), "Refresh: no Tank"); clicar(); espero("segunda busca", #buscas, 2)
AGORA = AGORA + 0.5; chegou({ { "Tank Bom", "T", 31 }, { "Tank Novo", "T", 29 } }); clicar()
espero("vai no tank novo, nao repete o convidado", convites[2], "Tank Novo"); clicar(); espero("sem repetir", #convites, 2)
passar(120); clicar(); espero("2 min depois ainda nao insiste", #convites, 2); espero("busca de novo", #buscas, 3); AGORA = AGORA + 0.5; chegou(LISTA)
passar(200); clicar(); espero("depois de 5 min pode tentar outra vez", #convites, 3)
-- 2. nenhuma busca sem a mao do dono
passar(400); espero("nada bloqueado", bloqueios, 0); local n = #buscas; passar(60); espero("timer nao busca", #buscas, n)
-- 3. falta tank e um dano: o dano espera
convites = {}; GRUPO = { TANK = 0, HEALER = 1, DAMAGER = 2 }; NUM = 3; LISTA = { { "Dps Dois", "D", 30 } }; passar(1)
espero("dano espera o tank", B:GetText(), "Refresh: no Tank"); clicar(); espero("nao convidou dano", #convites, 0); AGORA = AGORA + 0.5; chegou(LISTA)
-- 4. falta healer
GRUPO = { TANK = 1, HEALER = 0, DAMAGER = 3 }; NUM = 4; LISTA = { { "Cura Boa", "H", 30 }, { "Tank Tres", "T", 30 } }; passar(1)
espero("healer", B:GetText(), "Healer: Cura Boa 30"); clicar(); espero("convida healer", convites[1], "Cura Boa"); passar(6); clicar(); espero("tank a mais nao", #convites, 1); AGORA = AGORA + 0.5; chegou({})
-- 5. so falta dano
GRUPO = { TANK = 1, HEALER = 1, DAMAGER = 2 }; NUM = 4; LISTA = { { "Dps Tres", "D", 30 } }; passar(1); clicar(); espero("convida dano quando so falta dano", convites[2], "Dps Tres")
-- 6. grupo cheio, sem lideranca, combate, sem categoria
GRUPO = { TANK = 1, HEALER = 1, DAMAGER = 3 }; NUM = 5; passar(6); n = #buscas; espero("cheio", B:GetText(), "Group full"); clicar(); espero("cheio nao busca", #buscas, n)
GRUPO = { TANK = 0, HEALER = 1, DAMAGER = 3 }; NUM = 4; LIDER = false; LISTA = { { "Tank Seis", "T", 30 } }; passar(1); clicar(); espero("sem lideranca nao convida", #convites, 2); espero("sem lideranca nao busca", #buscas, n); LIDER = true
LISTA = {}; COMBATE = true; passar(1); espero("combate", B:GetText(), "No Tank (in combat)"); clicar(); espero("combate nao busca", #buscas, n); COMBATE = false
CATEG = 0; passar(1); espero("sem categoria", B:GetText(), "Pick a category first"); clicar(); espero("sem categoria nao busca", #buscas, n); CATEG = 2
-- 7. sem atividade marcada: todas da categoria
ATIV[1] = nil; passar(1); clicar(); espero("todas as atividades", #buscas[#buscas][7], 3)
-- 8. sem resposta: solta em 10 s
passar(9); espero("ainda buscando", B:GetText(), "Searching..."); passar(2); espero("solta", B:GetText(), "Refresh: no Tank")
-- 9. recusada pelo servidor
clicar(); AGORA = AGORA + 0.5; evento("LFG_LIST_SEARCH_FAILED", "throttled"); espero("recusada espera de novo", B:GetText(), "No Tank, wait 5s")
local log = ENV.UIForeverDB.log; espero("anota a recusa", log[#log], "d convite: busca recusada: throttled")
-- 10. com o Forever Guide
passar(6); local g = novo(); ENV.ForeverGuideLFGRefreshButton = g; local pelaGuia = 0
g.s_OnClick = function() pelaGuia = pelaGuia + 1; ENV.C_LFGList.Search(2, 0, 0, { enUS = true, ptBR = true }, false, nil, { 1983 }) end
n = #buscas; clicar(); espero("sai pelo Forever Guide", pelaGuia, 1); espero("uma busca so", #buscas, n + 1); espero("com os idiomas dele", buscas[n + 1][4] and buscas[n + 1][4].ptBR, true)
AGORA = AGORA + 0.5; chegou({}); passar(6); g._on = false; clicar(); espero("botao dele desligado: busca propria", #buscas, n + 2); espero("nao clicou no desligado", pelaGuia, 1); AGORA = AGORA + 0.5; chegou({})
-- 11. busca feita por outro caminho tambem conta para a espera
passar(6); MAO = true; ENV.C_LFGList.Search(2); MAO = false; n = #buscas; AGORA = AGORA + 0.5; chegou({}); clicar(); espero("espera depois da busca da Blizzard", #buscas, n)
-- 12. tecla
passar(6); MAO = true; ENV.UIForever_Convite(); espero("tecla busca", #buscas, n + 1); AGORA = AGORA + 0.5; chegou({ { "Tank Sete", "T", 30 } }); ENV.UIForever_Convite(); espero("tecla convida", convites[#convites], "Tank Sete")
VISIVEL = false; n = #buscas; AGORA = AGORA + 60; ENV.UIForever_Convite(); espero("fechada nao busca", #buscas, n); espero("fechada avisa", erros[1], "Open the Group Finder first"); VISIVEL = true; MAO = false
-- 13. escolha na mao de dano, e texto comprido
ENV.UIForeverDB.convite.tipo, ENV.UIForeverDB.convite.valor = "papel", "DAMAGER"; LISTA = { { "Dps Nove", "D", 30 } }; passar(1); clicar(); espero("Damage na mao", convites[#convites], "Dps Nove")
ENV.UIForeverDB.convite.tipo, ENV.UIForeverDB.convite.valor = "auto", nil
GRUPO = { TANK = 0, HEALER = 0, DAMAGER = 1 }; NUM = 1; LISTA = {}; ENV.ForeverGuideDB = { lfg = { settings = { playerFilters = { roles = {}, minLevel = 28, maxLevel = 34 } } } }; passar(6)
espero("texto comprido encurta", B:GetText(), "Refresh the list")
-- 14. raide: sem conta de papeis, o dano entra
RAIDE = true; NUM = 8; GRUPO = { TANK = 1, HEALER = 1, DAMAGER = 6 }; ENV.ForeverGuideDB = nil; LISTA = { { "Dps Dez", "D", 30 } }; passar(1); clicar(); espero("raide convida dano", convites[#convites], "Dps Dez")
espero("nada bloqueado no fim", bloqueios, 0)
print("casos", casos, "falhas", falhas)
`, 'casos');

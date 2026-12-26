// Bancada das teclas da UIForever: o plano de teclas por classe, as teclas que o dono troca no jogo
// (UIForeverCharDB.teclasDono), a conta dividida e o * no convite de LFG; o codigo real no fengari.
import fs from 'node:fs'; import { createRequire } from 'node:module';
// uso: node teclas.mjs [mutante] [--addon <pasta do UIForever>]  (sem --addon: addons-proprios\UIForever)
import path from 'node:path'; import { fileURLToPath } from 'node:url';
const aqui = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2); const ia = args.indexOf('--addon');
const addon = ia >= 0 ? args.splice(ia, 2)[1] : path.resolve(aqui, '../../../addons-proprios/UIForever');
const guia = path.resolve(aqui, '..'); const mut = args[0];
const require = createRequire(guia + '/package.json');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');
let motor = fs.readFileSync(addon + '/UIForever.lua', 'utf8').replaceAll('\r\n', '\n');
const config = fs.readFileSync(addon + '/Config.lua', 'utf8').replaceAll('\r\n', '\n');
// sem mutantes por ora: os que vinham da bancada do Windfury 0.19.0 perderam o alvo na 0.20.0
const M = {
};
if (mut) { if (!motor.includes(M[mut][0])) throw new Error('mutante sem alvo ' + mut); motor = motor.replace(M[mut][0], () => M[mut][1]); }
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
const roda = (src, nome) => { if (lauxlib.luaL_loadbuffer(L, to_luastring(src), null, to_luastring('@' + nome)) || lua.lua_pcall(L, 0, 0, 0)) throw new Error(nome + ': ' + lua.lua_tojsstring(L, -1)); };
const q = s => '[====[\n' + s + ']====]';
roda(`
FONTE_MOTOR = ${q(motor)}  FONTE_CONFIG = ${q(config)}
falhas, casos = 0, 0
function espero(nome, a, b) casos = casos + 1; if a ~= b then falhas = falhas + 1; print("FALHOU", nome, "veio:", a, "esperado:", b) end end
-- valor secreto: qualquer conta, comparacao, concatenacao ou tostring da erro
local MS = {} for _, k in ipairs({ "__add", "__sub", "__mul", "__div", "__lt", "__le", "__concat", "__tostring", "__len", "__index", "__eq" }) do MS[k] = function() error("tocou num valor secreto: " .. k) end end
local dentro = setmetatable({}, { __mode = "k" })
function S(v) local t = setmetatable({}, MS); dentro[t] = v; return t end
function ehS(v) return dentro[v] ~= nil end
local function ver(v) if ehS(v) then return "<" .. dentro[v] .. ">" end return tostring(v) end
function mundo(classe, grupo, opc)
  opc = opc or {}
  errosTimer = errosTimer or {}; AGORA, espera, quadros, filtrados, chamadas, prints = 1000, {}, {}, false, {}, {}
  GRUPO = grupo
  local env = setmetatable({}, { __index = function(_, k) return rawget(_G, k) end }); env._G = env; ENV = env
  local function novo(tipo, nome) local o = { _ev = {}, _on = true, _txt = "", _tam = 0 }
    local met = {
      SetScript = function(_, ev, fn) o["s_" .. ev] = fn end, HookScript = function() end,
      RegisterEvent = function(_, e) o._ev[e] = true end, RegisterUnitEvent = function(_, e, u) o._ev[e] = u end, UnregisterAllEvents = function() o._ev = {} end,
      SetText = function(_, t) o._txt = t == nil and "" or ver(t) end,
      SetFormattedText = function(_, fmt, ...) local a = { ... } for i = 1, #a do a[i] = ver(a[i]) end o._txt = string.format(fmt, table.unpack(a)) end,
      GetText = function() return o._txt end, SetFont = function(_, _, t) o._tam = t end,
      Show = function() o._on = true end, Hide = function() o._on = false end, IsShown = function() return o._on end, SetShown = function(_, v) o._on = v and true or false end,
      EnableMouse = function(_, v) o._mouse = v end, SetTexture = function(_, t) o._tex = t end,
      SetPoint = function(_, ...) o._ponto = { ... } end,
      GetLeft = function() return 900 end, GetTop = function() return 700 end, GetCenter = function() return 800, 450 end, GetWidth = function() return 100 end, GetHeight = function() return 20 end,
      CreateFontString = function() return novo("fs") end, CreateTexture = function() return novo("tex") end,
      CreateAnimationGroup = function() return novo("anim") end, CreateAnimation = function() return novo("a") end,
      Play = function() o._fim = AGORA + 3.4 end, Stop = function() o._fim = nil end,
    }
    setmetatable(o, { __index = function(_, k) return met[k] or (k:match("^%u") and function() end) or nil end })
    quadros[#quadros + 1] = o; if nome then env[nome] = o end; return o end
  env.CreateFrame = novo; env.UIParent = novo("Frame"); env.ChatFrame2 = novo("Frame"); env.ChatFrame2._on = false
  env.date = function() return "d" end; env.print = function(t) prints[#prints + 1] = t end
  env.issecretvalue = ehS; env.STANDARD_TEXT_FONT = "f"
  env.UnitClass = function() return classe, classe end
  env.InCombatLockdown = function() return false end; env.GetTime = function() return AGORA end
  env.C_Timer = { After = function(s, fn) espera[#espera + 1] = { em = AGORA + s, fn = fn } end }
  env.hooksecurefunc = function() end; env.IsInGroup = function() return GRUPO end; env.IsInRaid = function() return false end
  env.GetInventoryItemTexture = function() return 555 end; env.GetNumGroupMembers = function() return 1 end; env.IsInInstance = function() return false end; env.C_CVar = { GetCVar = function() return "0" end, SetCVar = function() end }
  env.Enum = { CombatLogMessageOrder = { Newest = 0, Oldest = 1 } }
  env.C_Spell = { GetSpellTexture = function(id) return id end, GetSpellName = function(id) return ({ [17364] = "Stormstrike", [8232] = "Windfury Weapon", [8512] = "Windfury Totem", [999001] = "Windfury Weapon", [8050] = "Flame Shock" })[id] or ("s" .. tostring(id)) end }
  env.C_CombatLog = { AreFilteredEventsEnabled = function() return filtrados end, SetFilteredEventsEnabled = function(v) filtrados = v; chamadas[#chamadas + 1] = v end, ApplyFilterSettings = function() error("proibido") end }
  env.Blizzard_CombatLog_Filters = { currentFilter = opc.filtro or 1 }
  env.DODGE = "Dodge"
  env.ElvUI = { { mynameRealm = "X", db = {} } }; env.ElvDB = { profileKeys = { X = "P" }, profiles = { P = {} } }
  env.GetCurrentBindingSet = function() return 1 end; env.GetBindingAction = function(k) return (opc.teclas or {})[k] or "" end; env.SetBinding = function(k, c) if opc.teclas then opc.teclas[k] = c end end; env.SaveBindings = function() salvos = (salvos or 0) + 1 end
  env.SlashCmdList = {}; env.UIForeverCharDB = opc.char
  assert(load(FONTE_CONFIG, "Config", "t", env))(); assert(load(FONTE_MOTOR, "Motor", "t", env))()
  if opc.frases then env.UIForeverConfig.windfury.frases = opc.frases end
  local principal for _, o in ipairs(quadros) do if o.s_OnEvent and o._ev.ADDON_LOADED then principal = o end end
  principal.s_OnEvent(principal, "ADDON_LOADED", "UIForever"); principal.s_OnEvent(principal, "PLAYER_ENTERING_WORLD", false)
  passar(5)
  W = env.UIForeverWindfury
end
function passar(s) local alvo = AGORA + s
  while true do local prox
    for i, e in ipairs(espera) do if e.em <= alvo and (not prox or e.em < espera[prox].em) then prox = i end end
    if not prox then break end
    local e = table.remove(espera, prox); AGORA = math.max(AGORA, e.em); local ok, er = pcall(e.fn); if not ok then errosTimer[tostring(er)] = true end end
  AGORA = alvo
  for _, o in ipairs(quadros) do if o._fim and o._fim <= AGORA then o._fim = nil; if o.s_OnFinished then o.s_OnFinished(o) end end end end
function ev(e, ...) for _, o in ipairs(quadros) do local r = o._ev[e]; if r and o.s_OnEvent and not o._ev.ADDON_LOADED then o.s_OnEvent(o, e, ...) end end end
function balanco() ev("PLAYER_SWING", 3.2, 0) end
function hit(v, marca, escola, acao) ev("UNIT_COMBAT", "target", acao or "WOUND", marca or "", S(v), escola or 1) end
function proc(id) ev("SPELL_UPDATE_COOLDOWN", id) end
function cast(id) ev("UNIT_SPELLCAST_SUCCEEDED", "player", "g", id) end
function frase(t, ordem) ev("COMBAT_LOG_MESSAGE", S(t), 0.7, 0.7, 0.7, ordem or 0) end
function tela() local t = {} for _, o in ipairs(quadros) do if rawget(o, "numero") and o._on then
  t[#t + 1] = (o.frase._txt ~= "" and o.frase._txt) or (o.rotulo._txt .. " " .. o.numero._txt .. (o.numero._tam > 30 and " G" or "")) end end return table.concat(t, " | ") end
`, 'mundo');
roda(`
local T = { ["CTRL-X"] = "SITORSTAND", G = "ACTIONBUTTON12" }
mundo("SHAMAN", false, { teclas = T }); espero("Ctrl+G pinga no xama", T["CTRL-G"], "TOGGLEPINGLISTENER"); espero("G segue na barra", T.G, "ACTIONBUTTON12"); espero("M4 no botao 12", T.BUTTON4, "MULTIACTIONBAR2BUTTON12"); espero("asterisco num", T.NUMPADMULTIPLY, "UIFOREVER_CONVITE"); espero("asterisco 8", T["SHIFT-8"], "UIFOREVER_CONVITE"); espero("Ctrl+T segue", T["CTRL-T"], "MULTIACTIONBAR2BUTTON11")
local xama = ENV.UIForeverCharDB
mundo("PALADIN", false, { teclas = T }); espero("asterisco no paladino", T["SHIFT-8"], "UIFOREVER_CONVITE"); espero("conta dividida: paladino solta", T["CTRL-G"], nil)
mundo("SHAMAN", false, { teclas = T, char = xama }); espero("volta ao xama", T["CTRL-G"], "TOGGLEPINGLISTENER")
mundo("SHAMAN", false, { teclas = T, char = xama }); espero("relogin igual", T["CTRL-G"], "TOGGLEPINGLISTENER")
-- o dono solta no menu do jogo com a tecla ja no lugar: fica solta
T["CTRL-G"] = nil; for _, o in ipairs(quadros) do if o._ev.PLAYER_LOGOUT then o.s_OnEvent(o, "PLAYER_LOGOUT") end end
mundo("SHAMAN", false, { teclas = T, char = xama }); espero("troca do dono fica", T["CTRL-G"], nil)
local u = {}; for _, l in ipairs({ ENV.UIForeverConfig.teclas, ENV.UIForeverConfig.teclasClasse.SHAMAN }) do local v = {}; for _, p in ipairs(l) do espero("repetida " .. p[1], v[p[1]], nil); v[p[1]] = true end end
print("casos", casos, "falhas", falhas)
`, 'teclas');

// Bancada da Rajada do Windfury (UIForever 0.20.0, secao 20): o codigo real no fengari, com um
// BattleText de mentira que entrega os golpes pelo ShowUnitHit como o de verdade e um simulador de
// valor secreto que da erro em qualquer conta, comparacao, concatenacao ou tostring do dano.
import fs from 'node:fs'; import { createRequire } from 'node:module';
// uso: node rajada.mjs [mutante] [--addon <pasta do UIForever>]  (sem --addon: addons-proprios\UIForever)
import path from 'node:path'; import { fileURLToPath } from 'node:url';
const aqui = path.dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2); const ia = args.indexOf('--addon');
const addon = ia >= 0 ? args.splice(ia, 2)[1] : path.resolve(aqui, '../../../addons-proprios/UIForever');
const guia = path.resolve(aqui, '..'); const mut = args[0];
const require = createRequire(guia + '/package.json');
const { lua, lauxlib, lualib, to_luastring } = require('fengari');
let motor = fs.readFileSync(addon + '/UIForever.lua', 'utf8').replaceAll('\r\n', '\n');
const config = fs.readFileSync(addon + '/Config.lua', 'utf8').replaceAll('\r\n', '\n');
// mutantes: cada um quebra uma regra; a bancada tem de pegar todos
const M = {
  'sem-repete': ['repete = { arma = 1, totem = 0.05 }', 'repete = { arma = 0, totem = 0 }'],
  'sem-escola': ['    if escola ~= 1 then return end\n', ''],
  'pega-magia': ['if what ~= "hit" or spell or area', 'if what ~= "hit" or area'],
  'sem-extraOf': ['if r.golpe == h.extraOf then alvo = a break end', ''],
  'toda-classe': ['if vento.base or not (c and c.ligado) or classe ~= "SHAMAN" then return end', 'if vento.base or not (c and c.ligado) then return end'],
  'alt-ligado': ['    db.enabled = false\n  else', '  else'],
  'le-o-valor': ['casa.texto:SetFormattedText("%s", n.valor)', 'casa.texto:SetText(n.valor .. "")'],
  'guarda-valor': ['  n.valor = nil\nend', 'end'],
  'sem-pcall-gancho': ['local ok, erro = pcall(vento.bateu, h, what, spell, area)', 'local ok, erro = true; vento.bateu(h, what, spell, area)'],
  'sem-conferir': ['if not vento.ativo() or b < 6 or o > 0 then return end', 'do return end'],
  'reescreve-sempre': ['if (UIForeverCharDB.battletext or 0) < 1 then', 'if true then'],
  'sem-andar-novo': ['    if not a.r then return a end', '    if true then return a end'],
  'sai-cedo': ['local fim = r.ultimo + cfg.windfury.segura', 'local fim = r.ultimo'],
  'sem-soltar': ['if vento.base:IsShown() then vento.soltar() else', 'if false then vento.soltar() else'],
  'outswings-sempre': ['bt.db.outSwings = not vento.ativo()', 'bt.db.outSwings = true'],
};
if (mut) { if (!motor.includes(M[mut][0])) throw new Error('mutante sem alvo ' + mut); motor = motor.replace(M[mut][0], () => M[mut][1]); }
motor += '\n__VENTO = vento\n';
const L = lauxlib.luaL_newstate(); lualib.luaL_openlibs(L);
const roda = (src, nome) => { if (lauxlib.luaL_loadbuffer(L, to_luastring(src), null, to_luastring('@' + nome)) || lua.lua_pcall(L, 0, 0, 0)) throw new Error(nome + ': ' + lua.lua_tojsstring(L, -1)); };
const q = s => '[====[\n' + s + ']====]';
roda(`
FONTE_MOTOR = ${q(motor)}  FONTE_CONFIG = ${q(config)}
falhas, casos = 0, 0
function espero(nome, a, b) casos = casos + 1; if a ~= b then falhas = falhas + 1; print("FALHOU", nome, "veio:", tostring(a), "esperado:", tostring(b)) end end
function perto(nome, a, b, tol) casos = casos + 1; if type(a) ~= "number" or math.abs(a - b) > (tol or 0.01) then falhas = falhas + 1; print("FALHOU", nome, "veio:", tostring(a), "esperado:", tostring(b)) end end
-- valor secreto: qualquer conta, comparacao, concatenacao ou tostring da erro
local MS = {} for _, k in ipairs({ "__add", "__sub", "__mul", "__div", "__lt", "__le", "__concat", "__tostring", "__len", "__index", "__eq", "__unm", "__mod", "__pow" }) do MS[k] = function() error("tocou num valor secreto: " .. k) end end
local dentro = setmetatable({}, { __mode = "k" })
function S(v) local t = setmetatable({}, MS); dentro[t] = v; return t end
function ehS(v) return rawequal(type(v), "table") and dentro[v] ~= nil end
local function ver(v) if ehS(v) then return "<" .. tostring(dentro[v]) .. ">" end return tostring(v) end
UIALTO = 768 / 0.7 -- ElvUI do dono: UIScale 0.7, tela 2560x1440
function mundo(classe, opc)
  opc = opc or {}
  errosTimer = {}; AGORA, espera, quadros, prints = 1000, {}, {}, {}
  local env = setmetatable({}, { __index = function(_, k) return rawget(_G, k) end }); env._G = env; ENV = env
  local function novo(tipo, nome, pai) local o = { _ev = {}, _on = true, _txt = "", _tam = 0, _escala = 1, _alfa = 1, _pai = pai, _pontos = {} }
    local met = {
      SetScript = function(_, ev, fn) o["s_" .. ev] = fn end, HookScript = function() end,
      RegisterEvent = function(_, e) o._ev[e] = true end, RegisterUnitEvent = function(_, e, u) o._ev[e] = u end, UnregisterAllEvents = function() o._ev = {} end,
      SetText = function(_, t) o._txt = t == nil and "" or ver(t) end,
      SetFormattedText = function(_, fmt, ...) local a = { ... } for i = 1, #a do a[i] = ver(a[i]) end o._txt = string.format(fmt, table.unpack(a)) end,
      GetText = function() return o._txt end, SetFont = function(_, f, t, fl) o._fonte, o._tam, o._flags = f, t, fl end,
      SetTextColor = function(_, r, g, b) o._cor = { r, g, b } end,
      Show = function() o._on = true end, Hide = function() o._on = false end, IsShown = function() return o._on end, SetShown = function(_, v) o._on = v and true or false end,
      IsVisible = function() return o._on end, IsForbidden = function() return o._proibida or false end,
      EnableMouse = function(_, v) o._mouse = v end, SetTexture = function(_, t) o._tex = t end, SetTexCoord = function(_, ...) o._coord = { ... } end,
      SetBlendMode = function(_, m) o._mistura = m end, SetVertexColor = function(_, r, g, b) o._vcor = { r, g, b } end, SetColorTexture = function(_, r, g, b) o._ccor = { r, g, b } end,
      SetPoint = function(_, p, rel, rp, x, y) o._pontos[p] = { rel = rel, rp = rp, x = x or 0, y = y or 0 }; o._ponto = { p, rel, rp, x or 0, y or 0 } end,
      ClearAllPoints = function() o._pontos = {}; o._ponto = nil end,
      SetSize = function(_, w, h) o._w, o._h = w, h end, SetScale = function(_, s) if s <= 0 then error("escala " .. s) end o._escala = s end,
      SetAlpha = function(_, a) o._alfa = a end, SetFrameStrata = function(_, s) o._estrato = s end,
      GetCenter = function() if o._centro then return table.unpack(o._centro) end return 800, 450 end,
      GetLeft = function() return 900 end, GetTop = function() return 700 end, GetWidth = function() return 100 end, GetHeight = function() return o._alto or 20 end,
      CreateFontString = function() return novo("fs", nil, o) end, CreateTexture = function() return novo("tex", nil, o) end,
      CreateAnimationGroup = function() return novo("anim") end, CreateAnimation = function() return novo("a") end,
      Play = function() end, Stop = function() end,
    }
    setmetatable(o, { __index = function(_, k) return met[k] or (k:match("^%u") and function() end) or nil end })
    quadros[#quadros + 1] = o; if nome then env[nome] = o end; return o end
  env.CreateFrame = function(tipo, nome, pai) return novo(tipo, nome, pai) end
  env.UIParent = novo("Frame"); env.UIParent._alto = UIALTO; env.ChatFrame2 = novo("Frame"); env.ChatFrame2._on = false
  env.GetPhysicalScreenSize = function() return 2560, 1440 end
  env.date = function() return "d" end; env.print = function(t) prints[#prints + 1] = t end
  env.issecretvalue = ehS; env.STANDARD_TEXT_FONT = "f"
  local chamadasClasse = 0
  env.UnitClass = function() chamadasClasse = chamadasClasse + 1; if opc.classeTarde and chamadasClasse <= opc.classeTarde then return nil, nil end return classe, classe end
  env.InCombatLockdown = function() return false end; env.GetTime = function() return AGORA end
  env.C_Timer = { After = function(s, fn) espera[#espera + 1] = { em = AGORA + s, fn = fn } end }
  env.hooksecurefunc = function(t, k, fn)
    if type(t) ~= "table" then return end
    local orig = t[k]; if type(orig) ~= "function" then return end
    t[k] = function(...) local r = table.pack(orig(...)); fn(...); return table.unpack(r, 1, r.n) end
  end
  env.IsInGroup = function() return false end; env.IsInRaid = function() return false end
  env.GetInventoryItemTexture = function() return 555 end; env.GetNumGroupMembers = function() return 1 end; env.IsInInstance = function() return false end; env.C_CVar = { GetCVar = function() return "0" end, SetCVar = function() end }
  env.C_Spell = { GetSpellTexture = function(id) return id end, GetSpellName = function(id) return ({ [17364] = "Stormstrike", [8232] = "Windfury Weapon", [8512] = "Windfury Totem", [999001] = "Windfury Weapon" })[id] or ("s" .. tostring(id)) end }
  if not opc.semStringUtil then env.C_StringUtil = { TruncateWhenZero = function(v) return v end } end
  env.LibStub = function() return { Fetch = function(_, tipo, nome) return "Fonts\\\\" .. nome .. ".ttf" end } end
  env.DODGE, env.PARRY, env.MISS, env.ABSORB = "Dodge", "Parry", "Miss", "Absorb"
  env.ElvUI = { { mynameRealm = "X", db = {} } }; env.ElvDB = { profileKeys = { X = "P" }, profiles = { P = {} } }
  env.GetCurrentBindingSet = function() return 1 end; env.GetBindingAction = function() return "" end; env.SetBinding = function() end; env.SaveBindings = function() end
  env.SlashCmdList = {}; env.UIForeverCharDB = opc.char
  env.geterrorhandler = function() return function(e) errosTimer["handler: " .. tostring(e)] = true end end
  -- placas: a do alvo tem a barra de vida do ElvUI (unitFrame.Health)
  PLACAS = {}
  local function placa(nome) local p = novo("Frame"); p.unitFrame = { Health = novo("StatusBar") }; p._nome = nome; return p end
  if not opc.semPlaca then PLACAS.target = placa("alvo") end
  PLACAS.nameplate3 = placa("outro")
  env.C_NamePlate = { GetNamePlateForUnit = function(u) return PLACAS[u] end }
  -- o BattleText de mentira: as opcoes que ele le e o ShowUnitHit que o UIForever ouve
  BTCHAMADAS = 0
  if not opc.semBT then
    env.BattleTextForever = { built = opc.construido or false, aplicou = 0,
      db = opc.btdb or { enabled = true, font = "Default", critFont = "", outline = "OUTLINE", critOutline = "OUTLINE", hideBlizzard = false, outSwings = true, splitExtra = false, friendPlates = true, loginMessage = true, shareReminder = true },
      ShowUnitHit = function(self, h) BTCHAMADAS = BTCHAMADAS + 1; return "auto attacks are turned off" end,
      ApplySettings = function(self) self.aplicou = self.aplicou + 1 end }
    BT_ORIGINAL = env.BattleTextForever.ShowUnitHit
  end
  assert(load(FONTE_CONFIG, "Config", "t", env))(); assert(load(FONTE_MOTOR, "Motor", "t", env))()
  local principal for _, o in ipairs(quadros) do if o.s_OnEvent and o._ev.ADDON_LOADED then principal = o end end
  principal.s_OnEvent(principal, "ADDON_LOADED", "UIForever"); principal.s_OnEvent(principal, "PLAYER_ENTERING_WORLD", false)
  passar(5)
  V = env.__VENTO; W = env.UIForeverWindfury; BT = env.BattleTextForever; PX = UIALTO / 1440
end
function passar(s) local alvo = AGORA + s
  while AGORA < alvo - 1e-9 do
    local prox = math.min(alvo, AGORA + 1 / 30)
    while true do local i_
      for i, e in ipairs(espera) do if e.em <= prox and (not i_ or e.em < espera[i_].em) then i_ = i end end
      if not i_ then break end
      local e = table.remove(espera, i_); AGORA = math.max(AGORA, e.em); local ok, er = pcall(e.fn); if not ok then errosTimer[tostring(er)] = true end end
    AGORA = prox
    local b = ENV.UIForeverWindfury
    if b and b._on and b.s_OnUpdate then b.s_OnUpdate(b) end
  end end
function ev(e, ...) for _, o in ipairs(quadros) do local r = o._ev[e]; if r and o.s_OnEvent and not o._ev.ADDON_LOADED then o.s_OnEvent(o, e, ...) end end end
function proc(id) ev("SPELL_UPDATE_COOLDOWN", id) end
-- um golpe que o BattleText deu ao dono: ele chama ShowUnitHit(h, what, spell, area)
function hit(v, o) o = o or {}
  local h = { kind = o.kind or "damage", school = o.escola or 1, amount = v ~= nil and S(v) or nil, secret = true, crit = o.crit or false, flag = o.flag, action = o.acao or "WOUND", unit = o.unit or "target", extraOf = o.de, petSwing = o.pet }
  ULTIMO_RETORNO = BT:ShowUnitHit(h, o.what or "hit", o.spell, o.area)
  return h end
local function tam(c) return math.floor(c.texto._tam / PX + 0.5) end
function tela() local t = {}
  if not (V and V.base and V.base._on) then return "" end
  local c0 = V.casa0
  if c0.casa._on and c0.casa._alfa > 0 then t[#t + 1] = "golpe " .. c0.texto._txt .. "@" .. tam(c0) end
  for i, a in ipairs(V.andares) do if a.r and a.quadro._on then
    local p = { a.r.tipo .. i }
    for _, l in ipairs({ "esq", "dir" }) do local c = a.casa[l]; if c.casa._on then p[#p + 1] = l .. " " .. c.texto._txt .. "@" .. tam(c) end end
    t[#t + 1] = table.concat(p, " ") end end
  return table.concat(t, " | ") end
function cor(c) local k = c.texto._cor; if not k then return "sem cor" end return string.format("%.2f,%.2f,%.2f", k[1], k[2], k[3]) end
function logTem(trecho) for _, l in ipairs(ENV.UIForeverDB.log or {}) do if l:find(trecho, 1, true) then return true end end return false end
`, 'mundo');
roda(`
-- 1. login do xama: o BattleText fica com as opcoes da rajada e o gancho entra
mundo("SHAMAN")
espero("bt ligado", BT.db.enabled, true); espero("fonte", BT.db.font, "Expressway"); espero("contorno", BT.db.outline, "THICKOUTLINE"); espero("contorno critico", BT.db.critOutline, "THICKOUTLINE")
espero("esconde os numeros do jogo", BT.db.hideBlizzard, true); espero("golpes brancos so na rajada", BT.db.outSwings, false); espero("placas de aliados nao", BT.db.friendPlates, false)
espero("extras um por linha se voltar", BT.db.splitExtra, true); espero("sem aviso no chat", BT.db.loginMessage, false); espero("sem pedido de dados", BT.db.shareReminder, false)
espero("gancho", BT.ShowUnitHit ~= BT_ORIGINAL, true); espero("marcado", ENV.UIForeverCharDB.battletext, 1); espero("nao reaplica sem precisar", BT.aplicou, 0)
espero("quadro nasceu", W ~= nil, true); espero("quadro escondido", W._on, false); perto("pixel", V.px, PX, 1e-6); espero("fonte da ui", V.fonte, "Fonts\\\\Expressway.ttf")
-- 2. a rajada do mock aprovado: proc, golpe 145, extra 213, extra critico 467
local t0 = AGORA
proc(439440); passar(0.18); local blow = hit(145); passar(0.32); hit(213, { de = blow }); passar(0.25); hit(467, { de = blow, crit = true }); passar(0.25)
espero("quadro decisivo", tela(), "golpe <145>@32 | arma1 esq <213>@44 dir <467>@62")
espero("presa na placa do alvo", W._pontos.BOTTOM and W._pontos.BOTTOM.rel, PLACAS.target.unitFrame.Health); espero("por cima da placa", W._estrato, "TOOLTIP")
espero("golpe branco", cor(V.casa0), "1.00,1.00,1.00"); espero("extra dourado", cor(V.andares[1].casa.esq), "1.00,0.85,0.22"); espero("critico dourado", cor(V.andares[1].casa.dir), "1.00,0.85,0.22")
espero("icone da arma", V.andares[1].icone._tex, "Interface\\\\Icons\\\\INV_Mace_04"); espero("filete dourado", V.andares[1].filete._ccor[2] > 0.8, true)
perto("extra encosta pela direita do selo", V.andares[1].casa.esq.casa._pontos.CENTER.x, -30 * PX, 1e-6); espero("texto da esquerda alinhado a direita", V.andares[1].casa.esq.texto._pontos.RIGHT ~= nil, true)
perto("andar da rajada", V.andares[1].quadro._pontos.CENTER.y, (132 + 5) * PX, 0.05); perto("golpe embaixo", V.casa0.casa._pontos.CENTER.y, (74 + 5) * PX, 0.05)
espero("valor do golpe nao guardado", V.g0.valor, nil); espero("valor do extra nao guardado", V.andares[1].r.num.esq.valor, nil)
perto("critico assentado", V.andares[1].casa.dir.zoom._escala, 1, 0.001); espero("anel ja sumiu", V.andares[1].anel._on, false)
-- 3. o totem entra no andar de cima e nada troca de lugar
passar(0.31); proc(10610); passar(0.21); hit(188, { de = {} }); passar(0.2)
espero("totem em cima", tela(), "golpe <145>@32 | arma1 esq <213>@44 dir <467>@62 | totem2 dir <188>@44")
espero("totem azul-gelo", cor(V.andares[2].casa.dir), "0.45,0.93,1.00"); espero("icone do totem", V.andares[2].icone._tex, 136114)
-- 4. tudo sai: a da arma 1,25 s depois do ultimo golpe, junto com o golpe branco que a abriu
passar(0.15); espero("a da arma ainda na tela", tela():find("arma1") ~= nil, true)
passar(0.4); espero("a da arma saiu com o golpe", tela(), "totem2 dir <188>@44")
passar(1.2); espero("tudo saiu", tela(), ""); espero("quadro dorme", W._on, false)
espero("valores nao ficam guardados", V.g0 == nil and V.andares[1].r == nil, true)
-- 4b. o mesmo proc avisado duas vezes no quadro do golpe: uma rajada so
proc(439440); proc(439440); passar(0.1); espero("proc repetido", tela(), "arma1"); passar(3)
-- 5. golpe branco sem proc: 0,9 s; falha com a palavra do jogo
hit(140); passar(0.5); espero("golpe sozinho", tela(), "golpe <140>@32"); passar(0.7); espero("golpe sozinho saiu", tela(), "")
hit(nil, { kind = "miss", acao = "DODGE" }); passar(0.2); espero("esquiva", tela(), "golpe Dodge@26"); espero("falha cinza", cor(V.casa0), "0.75,0.75,0.75"); passar(2)
hit(140, { flag = "ABSORB" }); passar(0.1); espero("absorvido", tela(), "golpe Absorb@26"); passar(2)
hit(150, { crit = true }); passar(0.3); espero("golpe critico", tela(), "golpe <150>@44"); passar(2)
-- 6. extra sem rajada aberta: vai como golpe branco
hit(99, { de = {} }); passar(0.1); espero("extra solto", tela(), "golpe <99>@32"); passar(2)
-- 7. o extra vai para a rajada do golpe que o deu, nao para a mais velha
proc(439440); passar(0.2); local a1 = hit(101); passar(0.85); proc(439440); passar(0.15); local a2 = hit(102); passar(0.1)
hit(201, { de = a2 }); passar(0.05); espero("extra na rajada certa", tela(), "golpe <102>@32 | arma1 | arma2 esq <201>@44")
hit(301, { de = a1 }); passar(0.05); espero("o da primeira", tela(), "golpe <102>@32 | arma1 esq <301>@44 | arma2 esq <201>@44"); passar(4)
-- 8. quatro procs: tres andares, a mais velha sai na hora
proc(439440); passar(0.05); proc(10610); passar(1.1); proc(439440); passar(0.05); proc(10610); passar(0.05)
espero("tres andares", tela(), "totem1 | totem2 | arma3"); passar(4)
-- 9. troca de alvo: tudo sai depressa
proc(439440); passar(0.2); hit(110); passar(0.1); ev("PLAYER_TARGET_CHANGED"); passar(0.1); espero("saindo", W._on, true); passar(0.1); espero("saiu na troca", tela(), ""); passar(2)
-- 10. a placa foi embora com a rajada na tela: termina onde estava
proc(439440); passar(0.2); hit(111); W._centro = { 1200, 820 }; ev("NAME_PLATE_UNIT_REMOVED", "target"); passar(0.1)
espero("solta no lugar", W._pontos.CENTER and W._pontos.CENTER.x, 1200); espero("solta na tela", W._pontos.CENTER and W._pontos.CENTER.rel, ENV.UIParent); espero("segue na tela", tela(), "golpe <111>@32 | arma1")
passar(3); hit(112); passar(0.1); espero("volta para a placa", W._pontos.BOTTOM and W._pontos.BOTTOM.rel, PLACAS.target.unitFrame.Health); passar(2)
-- 11. o golpe em outra placa vai para ela (BattleText: nameplate3)
hit(113, { unit = "nameplate3" }); passar(0.05); espero("placa do golpe", W._pontos.BOTTOM and W._pontos.BOTTOM.rel, PLACAS.nameplate3.unitFrame.Health); passar(2)
-- 12. o que nao e golpe branco fica com o BattleText
local antes = V.ouvidos
hit(500, { what = "cast", spell = { name = "Stormstrike" } }); hit(510, { spell = { name = "Stormstrike" } }); hit(60, { escola = 4 }); hit(70, { area = true }); hit(80, { pet = true }); hit(90, { kind = "heal" }); passar(0.1)
espero("magia, fogo, area, pet e cura fora", tela(), ""); espero("nao contados", V.ouvidos, antes)
espero("retorno do BattleText intacto", ULTIMO_RETORNO, "auto attacks are turned off"); espero("BattleText chamado", BTCHAMADAS > 10, true)
espero("nenhum erro", logTem("windfury: erro"), false)
for e in pairs(errosTimer) do print("TIMER", e) end
-- 13. sem placa: ponto fixo acima do meio da tela
mundo("SHAMAN", { semPlaca = true }); proc(439440); passar(0.1)
espero("ponto fixo", W._pontos.BOTTOM and W._pontos.BOTTOM.rel, ENV.UIParent); perto("altura do ponto fixo", W._pontos.BOTTOM.y, 200 * PX, 1e-6); espero("estrato normal", W._estrato, "HIGH"); passar(3)
-- 13b. cliente sem C_StringUtil: o valor secreto vai direto para o SetFormattedText
mundo("SHAMAN", { semStringUtil = true }); hit(145); passar(0.1); espero("sem StringUtil", tela(), "golpe <145>@32"); espero("sem StringUtil sem erro", logTem("windfury: erro"), false); passar(2)
-- 14. erro no gancho nao quebra o BattleText; tres erros calam a rajada e ele volta a mostrar
mundo("SHAMAN"); V.medir = function() error("quebrado") end
for i = 1, 3 do hit(10 + i); espero("BattleText segue " .. i, ULTIMO_RETORNO, "auto attacks are turned off") end
espero("anotado", logTem("windfury: erro em golpe"), true); espero("calada", V.mudo, true); espero("BattleText mostra de novo", BT.db.outSwings, true)
-- 15. luta sem nenhum aviso do BattleText: ele volta a mostrar os golpes; com aviso, nada muda
mundo("SHAMAN"); ev("PLAYER_REGEN_DISABLED"); for i = 1, 6 do ev("PLAYER_SWING", 3.2, 0); passar(0.5) end; ev("PLAYER_REGEN_ENABLED")
espero("muda", V.mudo, true); espero("BattleText assume", BT.db.outSwings, true); espero("avisa", (prints[#prints] or ""):find("stopped reporting") ~= nil, true)
proc(439440); passar(0.1); espero("calada nao desenha", tela(), "")
mundo("SHAMAN"); ev("PLAYER_REGEN_DISABLED"); for i = 1, 6 do ev("PLAYER_SWING", 3.2, 0); hit(i); passar(0.5) end; ev("PLAYER_REGEN_ENABLED"); espero("com aviso segue", V.mudo, nil); espero("segue com a rajada", BT.db.outSwings, false)
-- 16. /uif wf off e on; /uif wf mostra um exemplo
ENV.SlashCmdList.UIFOREVER("wf off"); espero("off devolve ao BattleText", BT.db.outSwings, true); espero("off sem eventos", next(V.ouvinte._ev), nil); passar(0.3); proc(439440); hit(5); passar(0.1); espero("off nada", tela(), "")
ENV.SlashCmdList.UIFOREVER("wf on"); espero("on", BT.db.outSwings, false); passar(2)
local guardado = ENV.UIForeverCharDB; ENV.SlashCmdList.UIFOREVER("wf off"); mundo("SHAMAN", { char = guardado, btdb = BT.db }); espero("off segue no login", BT.db.outSwings, true); espero("off segue sem rajada", V.ativo(), false)
ENV.SlashCmdList.UIFOREVER("wf on"); ENV.SlashCmdList.UIFOREVER("wf"); passar(1.6)
espero("exemplo", tela(), "golpe 145@32 | arma1 esq 213@44 dir 467@62 | totem2 dir 188@44"); espero("exemplo avisa", (prints[#prints] or ""):find("sample") ~= nil, true); passar(4)
-- 17. segundo login: o que o dono mudou no /btf fica; ligado e golpes brancos voltam ao que a rajada pede
local db = BT.db; db.font = "Bebas Neue"; db.enabled = false; db.outSwings = true
mundo("SHAMAN", { char = ENV.UIForeverCharDB, btdb = db }); espero("fonte do dono fica", BT.db.font, "Bebas Neue"); espero("ligado de novo", BT.db.enabled, true); espero("golpes de novo na rajada", BT.db.outSwings, false)
-- 18. outros personagens: o BattleText desligado (ele devolve os numeros do jogo), sem rajada e sem gancho
for _, c in ipairs({ "HUNTER", "PALADIN", "DRUID" }) do
  mundo(c, { btdb = db }); espero(c .. " bt desligado", BT.db.enabled, false); espero(c .. " sem quadro", W, nil); espero(c .. " sem gancho", BT.ShowUnitHit, BT_ORIGINAL)
end
ENV.SlashCmdList.UIFOREVER("wf"); espero("avisa a classe", (prints[#prints] or ""):find("only for the Shaman") ~= nil, true)
-- 19. sem o BattleText: o xama fica sem rajada e o /uif wf explica
mundo("SHAMAN", { semBT = true }); proc(439440); passar(0.1); espero("sem bt nada", tela(), ""); espero("anotado sem bt", logTem("sem o BattleText"), true)
ENV.SlashCmdList.UIFOREVER("wf"); espero("pede o bt", (prints[#prints] or ""):find("needs BattleText") ~= nil, true)
-- 20. a classe nao veio ao carregar: aplica ao entrar no mundo e manda o BattleText reaplicar
mundo("SHAMAN", { classeTarde = 1, construido = true }); espero("tarde: aplicou", BT.db.font, "Expressway"); espero("tarde: reaplicou", BT.aplicou, 1); espero("tarde: gancho", BT.ShowUnitHit ~= BT_ORIGINAL, true)
-- 21. diario limitado e sem valor
mundo("SHAMAN"); for i = 1, 200 do hit(7777); passar(0.05) end
espero("diario limitado", #ENV.UIForeverCharDB.windfury.diario, 160)
local temValor = false; for _, l in ipairs(ENV.UIForeverCharDB.windfury.diario) do if l:find("7777") then temValor = true end end; espero("diario sem valor", temValor, false)
for e in pairs(errosTimer) do print("TIMER", e) end
print("casos", casos, "falhas", falhas)
`, 'casos');

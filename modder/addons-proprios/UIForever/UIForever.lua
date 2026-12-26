-- UIForever: aplica no login o layout do ElvUI, as teclas, o conteudo das
-- barras por classe, as opcoes do menu (CVars), a barra de experiencia da
-- Blizzard (com a XP das quests do log) e o minimapa grande, tudo
-- vindo de Config.lua.
-- So API oficial, nada em combate. Diario das acoes em UIForeverDB.log
-- (o modder le no arquivo de SavedVariables com o jogo fechado).

local NOME = "UIForever"
local cfg = UIForeverConfig
local f = CreateFrame("Frame")
local E -- ElvUI

local function msg(texto)
  print("|cff66ccffUIForever|r: " .. texto)
end

local function registrar(texto)
  UIForeverDB.log = UIForeverDB.log or {}
  local log = UIForeverDB.log
  log[#log + 1] = date("%Y-%m-%d %H:%M:%S") .. " " .. texto
  while #log > 60 do table.remove(log, 1) end
end

local function emCombate()
  return InCombatLockdown and InCombatLockdown()
end

local function depois(seg, fn)
  if C_Timer and C_Timer.After then C_Timer.After(seg, fn) else fn() end
end

local function copiar(v)
  if type(v) ~= "table" then return v end
  local t = {}
  for k, x in pairs(v) do t[k] = copiar(x) end
  return t
end

local function serializar(v)
  if type(v) ~= "table" then return type(v) .. ":" .. tostring(v) end
  local chaves = {}
  for k in pairs(v) do chaves[#chaves + 1] = tostring(k) end
  table.sort(chaves)
  local partes = {}
  for _, k in ipairs(chaves) do partes[#partes + 1] = k .. "=" .. serializar(v[k]) end
  return "{" .. table.concat(partes, ",") .. "}"
end

local function separar(caminho)
  local t = {}
  for parte in string.gmatch(caminho, "[^%.]+") do t[#t + 1] = parte end
  return t
end

---------------------------------------------------------------------------
-- 1. Perfil do ElvUI, gravado na tabela crua antes de o ElvUI montar a tela
---------------------------------------------------------------------------

local function gravarNoPerfil(perfil, caminho, valor)
  local partes = separar(caminho)
  local t = perfil
  for i = 1, #partes - 1 do
    local k = partes[i]
    if type(t[k]) ~= "table" then t[k] = {} end
    t = t[k]
  end
  t[partes[#partes]] = copiar(valor)
end

-- Lista da classe por cima da comum (0.16.0): { chave, valor } da classe em jogo troca o item
-- de mesma chave, e o que so existe na classe entra no fim. Devolve sempre uma lista nova.
local function comClasse(comum, porClasse)
  local _, classe = UnitClass("player")
  local dela = {}
  local lista = {}
  for _, item in ipairs(porClasse and classe and porClasse[classe] or {}) do dela[item[1]] = item end
  for _, item in ipairs(comum) do
    if not dela[item[1]] then lista[#lista + 1] = item end
  end
  for _, item in ipairs(porClasse and classe and porClasse[classe] or {}) do lista[#lista + 1] = item end
  return lista
end

local function prepararPerfilElvUI()
  if not (ElvDB and ElvDB.profiles and E and E.mynameRealm) then
    registrar("ElvUI sem banco de dados; perfil nao aplicado")
    return
  end
  ElvDB.profileKeys = ElvDB.profileKeys or {}
  local chave = E.mynameRealm
  local nomePerfil = ElvDB.profileKeys[chave]

  -- Personagem novo: usa o perfil compartilhado e pula o assistente do ElvUI.
  if not nomePerfil and UIForeverDB.perfil and ElvDB.profiles[UIForeverDB.perfil] then
    nomePerfil = UIForeverDB.perfil
    ElvDB.profileKeys[chave] = nomePerfil
    registrar("personagem novo " .. chave .. " ligado ao perfil " .. nomePerfil)
    if ElvPrivateDB and UIForeverDB.privadoModelo then
      ElvPrivateDB.profileKeys = ElvPrivateDB.profileKeys or {}
      ElvPrivateDB.profiles = ElvPrivateDB.profiles or {}
      if not ElvPrivateDB.profileKeys[chave] then
        ElvPrivateDB.profileKeys[chave] = chave
        ElvPrivateDB.profiles[chave] = copiar(UIForeverDB.privadoModelo)
        UIForeverCharDB.configurarChat = true
        registrar("perfil privado copiado do modelo (sem assistente)")
      end
    end
  end
  if not nomePerfil or not ElvDB.profiles[nomePerfil] then
    registrar("sem perfil do ElvUI para " .. tostring(chave) .. "; fica para o proximo login")
    return
  end

  -- Primeiro personagem configurado: vira o perfil compartilhado e o modelo privado.
  if not UIForeverDB.perfil then UIForeverDB.perfil = nomePerfil end
  if not UIForeverDB.privadoModelo and ElvPrivateDB and ElvPrivateDB.profileKeys then
    local p = ElvPrivateDB.profileKeys[chave]
    local priv = p and ElvPrivateDB.profiles and ElvPrivateDB.profiles[p]
    if priv and priv.install_complete then UIForeverDB.privadoModelo = copiar(priv) end
  end

  local perfil = ElvDB.profiles[nomePerfil]

  -- Minimapa que ficou grande num logout sem volta: volta ao normal.
  if UIForeverDB.mmGrande then
    gravarNoPerfil(perfil, "general.minimap.scale", UIForeverDB.mmNormal or 1)
    UIForeverDB.mmGrande = false
  end

  UIForeverDB.aplicado = UIForeverDB.aplicado or {}
  local reg = UIForeverDB.aplicado[nomePerfil] or {}
  UIForeverDB.aplicado[nomePerfil] = reg
  local n = 0
  for _, item in ipairs(comClasse(cfg.elvui, cfg.elvuiClasse)) do
    local caminho, valor = item[1], item[2]
    local s = serializar(valor)
    if reg[caminho] ~= s then
      gravarNoPerfil(perfil, caminho, valor)
      reg[caminho] = s
      n = n + 1
    end
  end
  if n > 0 then
    registrar("ElvUI: " .. n .. " ajustes no perfil " .. nomePerfil)
    UIForeverCharDB.resumo = (UIForeverCharDB.resumo or 0) + n
  end
end

---------------------------------------------------------------------------
-- 1b. Fontes de numero da Blizzard (Config.lua, fonteNumeros)
---------------------------------------------------------------------------
-- O ElvUI 16.01 poe estas fontes na fonte geral em E:UpdateBlizzardFonts
-- (General\Fonts.lua, "number fonts"). Aqui so a fonte muda; tamanho e
-- contorno ficam os que o ElvUI deu. Roda depois de cada chamada dele.

local FONTES_NUMERO = {
  "Number11Font", "Number12Font", "Number12Font_o1", "Number13Font",
  "Number13FontGray", "Number13FontWhite", "Number13FontYellow",
  "Number14FontGray", "Number14FontWhite", "Number15Font", "Number18Font",
  "Number18FontWhite", "NumberFontNormal", "NumberFontNormalSmall",
  "NumberFont_OutlineThick_Mono_Small", "NumberFont_Outline_Huge",
  "NumberFont_Outline_Large", "NumberFont_Outline_Med", "NumberFont_Shadow_Med",
  "NumberFont_Shadow_Small", "NumberFont_Small", "UserScaledFontNumberNormalRight",
  "UserScaledFontNumberNormalRightGray", "UserScaledFontNumberNormalRightGreen",
  "UserScaledFontNumberNormalRightRed", "UserScaledFontNumberNormalRightYellow",
}

local fonteNumerosAvisada = false

local function aplicarFonteNumeros()
  local c = cfg.fonteNumeros
  if not (c and c.ligado and c.fonte) then return end
  local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
  local caminho = LSM and LSM:Fetch("font", c.fonte, true)
  if not caminho then
    registrar("fonte dos numeros: " .. tostring(c.fonte) .. " nao registrada no LibSharedMedia")
    return
  end
  local n = 0
  for _, nome in ipairs(FONTES_NUMERO) do
    local obj = _G[nome]
    if obj and obj.GetFont and obj.SetFont then
      local _, tamanho, contorno = obj:GetFont()
      if tamanho and tamanho > 0 then
        obj:SetFont(caminho, tamanho, contorno or "")
        n = n + 1
      end
    end
  end
  if not fonteNumerosAvisada then
    registrar("fonte dos numeros da Blizzard: " .. c.fonte .. " em " .. n .. " fontes")
    fonteNumerosAvisada = true
  end
end

---------------------------------------------------------------------------
-- 2. Teclas
---------------------------------------------------------------------------

local teclasPendentes = false

-- Teclas do dono (0.17.0): o que ele troca no jogo (no /kb do ElvUI ou no menu) vence o plano.
-- No logout, a tecla que nao esta mais como o UIForever a deixou vai para
-- UIForeverCharDB.teclasDono (comando, ou "NONE" se ele soltou), e o login seguinte a usa no
-- lugar do plano. Voltar ao comando do plano, ou /uif keys reset, desfaz.
local teclasPostas -- { conjunto, plano = { tecla = comando }, tem = { tecla = acao }, antes = { tecla = acao } }
local TETO_TECLAS_DONO = 20 -- mais trocas que isto de uma vez e "Reset to Default", nao escolha

local function anotarTeclasDono()
  local p = teclasPostas
  if not (p and GetBindingAction) then return end
  if ((GetCurrentBindingSet and GetCurrentBindingSet()) or 1) ~= p.conjunto then return end
  local mudou, n = {}, 0
  for tecla, posta in pairs(p.tem) do
    local agora = GetBindingAction(tecla) or ""
    -- voltar ao que era antes do login pode ser o servidor devolvendo as teclas velhas: nao conta
    -- (a volta ao comando do plano conta sempre: so apaga a nota)
    local noPlano = (agora ~= "" and agora or "NONE") == p.plano[tecla]
    if agora ~= posta and (noPlano or agora ~= p.antes[tecla]) then mudou[tecla] = agora; n = n + 1 end
  end
  if n == 0 then return end
  if n > TETO_TECLAS_DONO then
    registrar("teclas: " .. n .. " diferentes de uma vez; parece volta ao padrao, nao anotadas")
    return
  end
  UIForeverCharDB.teclasDono = UIForeverCharDB.teclasDono or {}
  for tecla, agora in pairs(mudou) do
    local comando = agora ~= "" and agora or "NONE"
    if comando == p.plano[tecla] then comando = nil end
    UIForeverCharDB.teclasDono[tecla] = comando
    p.tem[tecla] = agora
    registrar("tecla do dono: " .. tecla .. " = " .. (comando or "volta ao plano"))
  end
end

local function aplicarTeclas()
  if emCombate() then teclasPendentes = true; return end
  teclasPendentes = false
  if not (SetBinding and GetBindingAction and SaveBindings) then
    registrar("API de teclas indisponivel")
    return
  end
  anotarTeclasDono() -- segunda passada na mesma sessao: guarda antes de regravar
  local n, falhas = 0, {}
  local dono = UIForeverCharDB.teclasDono or {}
  local lista = comClasse(cfg.teclas, cfg.teclasClasse)
  -- tecla que so outra classe usa e ficou no conjunto da conta: solta (0.16.0)
  local minhas = {}
  for _, par in ipairs(lista) do minhas[par[1]] = true end
  for _, pares in pairs(cfg.teclasClasse or {}) do
    for _, par in ipairs(pares) do
      if not minhas[par[1]] and (dono[par[1]] or GetBindingAction(par[1]) == par[2]) then
        minhas[par[1]] = true
        lista[#lista + 1] = { par[1], "NONE" }
      end
    end
  end
  local postas = { conjunto = (GetCurrentBindingSet and GetCurrentBindingSet()) or 1, plano = {}, tem = {}, antes = {} }
  for _, par in ipairs(lista) do
    postas.plano[par[1]] = par[2]
    postas.antes[par[1]] = GetBindingAction(par[1]) or ""
  end
  for _, par in ipairs(lista) do
    local tecla, comando = par[1], dono[par[1]] or par[2]
    if comando == "NONE" then
      -- tecla solta (0.14.0): tira o que o jogo poe nela por padrao, como o "bind = NONE"
      -- do bindings-cache; SetBinding sem comando desfaz a tecla
      if (GetBindingAction(tecla) or "") ~= "" then
        pcall(SetBinding, tecla)
        if (GetBindingAction(tecla) or "") == "" then n = n + 1 else falhas[#falhas + 1] = tecla end
      end
    elseif GetBindingAction(tecla) ~= comando then
      pcall(SetBinding, tecla, comando)
      if GetBindingAction(tecla) == comando then n = n + 1 else falhas[#falhas + 1] = tecla end
    end
  end
  for tecla in pairs(postas.plano) do
    postas.tem[tecla] = GetBindingAction(tecla) or ""
    if postas.tem[tecla] == postas.antes[tecla] then postas.antes[tecla] = nil end
  end
  teclasPostas = postas
  if n > 0 then
    local conjunto = (GetCurrentBindingSet and GetCurrentBindingSet()) or 1
    SaveBindings(conjunto)
    registrar("teclas: " .. n .. " definidas (conjunto " .. conjunto .. ")")
    msg(n .. " teclas definidas.")
  end
  if #falhas > 0 then
    registrar("teclas que falharam: " .. table.concat(falhas, ", "))
  end
end

---------------------------------------------------------------------------
-- 3. Conteudo das barras por classe
---------------------------------------------------------------------------

local function nomeDaMagia(id)
  if not id then return nil end
  if C_Spell and C_Spell.GetSpellName then return C_Spell.GetSpellName(id) end
  if GetSpellInfo then return (GetSpellInfo(id)) end
end

-- nome -> id da magia (o rank mais alto conhecido), lido do livro de magias.
local function magiasConhecidas()
  local mapa = {}
  if C_SpellBook and C_SpellBook.GetNumSpellBookSkillLines and Enum and Enum.SpellBookSpellBank then
    local banco = Enum.SpellBookSpellBank.Player
    local tipoMagia = Enum.SpellBookItemType and Enum.SpellBookItemType.Spell
    for i = 1, C_SpellBook.GetNumSpellBookSkillLines() do
      local linha = C_SpellBook.GetSpellBookSkillLineInfo(i)
      if linha and linha.itemIndexOffset and linha.numSpellBookItems then
        for s = linha.itemIndexOffset + 1, linha.itemIndexOffset + linha.numSpellBookItems do
          local info = C_SpellBook.GetSpellBookItemInfo(s, banco)
          if info and info.spellID and info.name and not info.isPassive
            and (tipoMagia == nil or info.itemType == tipoMagia) then
            mapa[info.name] = info.spellID
          end
        end
      end
    end
  elseif GetNumSpellTabs and GetSpellTabInfo and GetSpellBookItemInfo then
    local livro = BOOKTYPE_SPELL or "spell"
    for t = 1, GetNumSpellTabs() do
      local _, _, offset, num = GetSpellTabInfo(t)
      for s = offset + 1, offset + num do
        local tipo, id = GetSpellBookItemInfo(s, livro)
        local nome = GetSpellBookItemName and GetSpellBookItemName(s, livro) or nomeDaMagia(id)
        if tipo == "SPELL" and id and nome then mapa[nome] = id end
      end
    end
  end
  return mapa
end

local function pegarMagia(id)
  if C_Spell and C_Spell.PickupSpell then C_Spell.PickupSpell(id)
  elseif PickupSpell then PickupSpell(id) end
end

-- O nome da macro no botao: o Forever documenta C_ActionBar.GetActionText; a
-- global GetActionText funciona no jogo (o diario mostra macros postas), mas nao
-- esta nas listas oficiais, entao fica de reserva (achado do checar-combate, 2026-11-06).
local function textoDaAcao(slot)
  if C_ActionBar and C_ActionBar.GetActionText then return C_ActionBar.GetActionText(slot) end
  if GetActionText then return GetActionText(slot) end
end

local function acaoNoSlot(slot)
  local tipo, id = GetActionInfo(slot)
  if tipo == "spell" then return "magia", nomeDaMagia(id), id end
  if tipo == "macro" then return "macro", textoDaAcao(slot), id end
  return tipo, nil, id
end

-- fora-de-combate (so o aplicarBarras chama, e ele sai em combate)
local function limparSlot(slot)
  ClearCursor()
  PickupAction(slot)
  ClearCursor()
end

-- Rank de um botao do plano (0.14.1, pedido do dono em 2026-12-19: o Lightning
-- Bolt rank 1, posto para puxar de longe, voltava ao rank 3 depois do combate).
-- posto: o id que o UIForever pos no slot (UIForeverCharDB.slotsId; 0 = rank
-- escolhido pelo dono; nil = slot de antes da 0.14.1); id: o que esta la agora;
-- maior: o rank mais alto conhecido. Devolve "trocar" (o UIForever sobe o rank)
-- ou o valor a gravar em slotsId. So sobe o rank que ele mesmo pos.
local function rankDoSlot(posto, id, maior)
  if id == maior then return id end
  if posto ~= nil and posto ~= 0 and posto == id then return "trocar" end
  return 0
end

local barrasPendentes = false
local barrasAgendadas = false

-- Ajusta a barra 5 do ElvUI ao numero de magias da lista (minimo 1) e manda o
-- ElvUI redesenhar. fora-de-combate: o ElvUI mexe em estado seguro ao redesenhar.
local function ajustarBarraRecargas(n)
  if emCombate() then barrasPendentes = true; return end
  local db = E and E.db and E.db.actionbar and E.db.actionbar.bar5
  if not db then return end
  local alvo = math.max(1, n or 0)
  if db.buttons == alvo and db.buttonsPerRow == alvo then return end
  db.buttons = alvo
  db.buttonsPerRow = alvo
  local AB = E.GetModule and E:GetModule("ActionBars", true)
  if AB and AB.PositionAndSizeBar and AB.handledBars and AB.handledBars.bar5 then
    local ok, erro = pcall(AB.PositionAndSizeBar, AB, "bar5")
    if not ok then registrar("erro ao redesenhar a barra 5: " .. tostring(erro)) end
  end
  registrar("barra 5: " .. alvo .. " botoes")
end

-- Plano da classe com a barra 5 compacta (0.6.0): os slots 49 a 59 nao tem plano
-- fixo. As magias conhecidas de cfg.barraRecargas[classe], na ordem, ocupam os
-- slots seguidos a partir do 49; os outros ficam sem plano (a regra do botao do
-- dono vale). Devolve o plano e o numero de magias da barra 5 (nil sem lista).
local function montarPlano(classe, magias)
  local plano = cfg.barras[classe]
  local lista = cfg.barraRecargas and cfg.barraRecargas[classe]
  local nRecargas
  if lista then
    local copia = {}
    for slot, entrada in pairs(plano) do
      if slot < 49 or slot > 59 then copia[slot] = entrada end
    end
    plano = copia
    nRecargas = 0
    for _, nome in ipairs(lista) do
      if magias[nome] and nRecargas < 11 then
        nRecargas = nRecargas + 1
        plano[48 + nRecargas] = { magia = nome }
      end
    end
  end
  return plano, nRecargas
end

-- Acao do plano que existe agora (a macro vence a magia): tipo, nome, id.
local function resolverAcao(entrada, magias)
  if not entrada then return nil end
  local idx = entrada.macro and GetMacroIndexByName and GetMacroIndexByName(entrada.macro) or 0
  -- espera (0.7.0): a macro so entra quando a magia de reserva ja e conhecida
  if entrada.espera and not (entrada.magia and magias[entrada.magia]) then idx = 0 end
  if idx and idx > 0 then return "macro", entrada.macro, idx end
  if entrada.magia and magias[entrada.magia] then return "magia", entrada.magia, magias[entrada.magia] end
end

local function aplicarBarras()
  barrasAgendadas = false
  local _, classe = UnitClass("player")
  local plano = cfg.barras[classe]
  if not plano then return end
  if emCombate() or (GetCursorInfo and GetCursorInfo()) then barrasPendentes = true; return end
  barrasPendentes = false
  if not (GetActionInfo and PlaceAction and PickupAction and ClearCursor) then
    registrar("API de barra indisponivel")
    return
  end

  -- Dono do botao (0.2.0, pedido do dono em 2026-11-05: o que ele arrastava
  -- sumia). O UIForever so mexe num slot enquanto o conteudo dele for o que o
  -- proprio UIForever pos (UIForeverCharDB.slots[slot]). O que o dono arrastar
  -- para o slot, ou tirar dele, fica; slot vazio que o UIForever nunca preencheu
  -- recebe a acao do plano quando ela existir.
  UIForeverCharDB.slots = UIForeverCharDB.slots or {}
  local meus = UIForeverCharDB.slots
  UIForeverCharDB.slotsId = UIForeverCharDB.slotsId or {}
  local ids = UIForeverCharDB.slotsId
  local magias = magiasConhecidas()
  local colocados, limpos, falhas = 0, 0, {}

  local nRecargas
  plano, nRecargas = montarPlano(classe, magias)

  -- fora-de-combate (o aplicarBarras sai no comeco quando ha combate)
  local function colocar(slot, querTipo, querNome, querId)
    ClearCursor()
    if querTipo == "macro" then PickupMacro(querId) else pegarMagia(querId) end
    if GetCursorInfo and GetCursorInfo() then
      PlaceAction(slot)
      ClearCursor()
      colocados = colocados + 1
      ids[slot] = (querTipo == "magia") and querId or nil
      return true
    end
    falhas[#falhas + 1] = querNome
    return false
  end

  -- Dica de login (0.7.0): personagem que o UIForever nunca preencheu, com o
  -- jogo ja tendo posto outra coisa nos botoes do plano. Conta antes do laco.
  if next(meus) == nil and not UIForeverCharDB.dicaLayout then
    for _, faixa in ipairs(cfg.gerenciados) do
      for slot = faixa[1], faixa[2] do
        local qt, qn = resolverAcao(plano[slot], magias)
        if qt then
          local tipo, nome = acaoNoSlot(slot)
          if tipo and (tipo ~= qt or nome ~= qn) then
            UIForeverCharDB.dicaLayout = true
            msg("type /uif bars to apply the " .. classe .. " layout (it replaces what is on the planned buttons)")
            break
          end
        end
      end
      if UIForeverCharDB.dicaLayout then break end
    end
  end

  for _, faixa in ipairs(cfg.gerenciados) do
    for slot = faixa[1], faixa[2] do
      local entrada = plano[slot]
      local querTipo, querNome, querId
      if entrada then
        local idx = entrada.macro and GetMacroIndexByName and GetMacroIndexByName(entrada.macro) or 0
        -- espera (0.7.0): a macro so entra quando a magia de reserva ja e conhecida
        if entrada.espera and not (entrada.magia and magias[entrada.magia]) then idx = 0 end
        if idx and idx > 0 then
          querTipo, querNome, querId = "macro", entrada.macro, idx
        elseif entrada.magia and magias[entrada.magia] then
          querTipo, querNome, querId = "magia", entrada.magia, magias[entrada.magia]
        end
      end
      local quer = querTipo and (querTipo .. ":" .. querNome)
      local tipo, nome, id = acaoNoSlot(slot)
      local atual = tipo and (tostring(tipo) .. ":" .. tostring(nome))
      local meu = meus[slot]

      if atual and atual == quer then
        -- ja e a acao do plano; troca so o rank, so se o slot ja era do UIForever
        -- e so se o rank e o que ele pos (0.14.1: o rank que o dono pos fica)
        if querTipo == "magia" and meu == quer then
          local r = rankDoSlot(ids[slot], id, querId)
          if r == "trocar" then colocar(slot, querTipo, querNome, querId) else ids[slot] = r end
        end
        meus[slot] = quer
      elseif atual and atual ~= meu then
        -- o dono pos outra coisa aqui: nao mexe
      elseif atual then
        -- conteudo do UIForever, e o plano mudou
        if quer then
          if colocar(slot, querTipo, querNome, querId) then meus[slot] = quer end
        else
          limparSlot(slot); limpos = limpos + 1
          meus[slot] = nil
          ids[slot] = nil
        end
      elseif meu then
        -- vazio, mas o UIForever ja preencheu antes: o dono tirou, fica vazio
      elseif quer then
        if colocar(slot, querTipo, querNome, querId) then meus[slot] = quer end
      end
    end
  end
  if colocados + limpos > 0 then
    registrar("barras (" .. classe .. "): " .. colocados .. " colocados, " .. limpos .. " limpos")
  end
  if #falhas > 0 then
    registrar("barras: nao consegui pegar " .. table.concat(falhas, ", "))
  end
  -- livro de magias ainda vazio: nao encolhe a barra por engano
  if nRecargas and next(magias) ~= nil then ajustarBarraRecargas(nRecargas) end
end

local function agendarBarras()
  if barrasAgendadas then return end
  barrasAgendadas = true
  depois(1, aplicarBarras)
end

-- fora-de-combate (so o aplicarLayout chama, e ele sai em combate)
local function colocarNoSlot(slot, tipo, id)
  ClearCursor()
  if tipo == "macro" then PickupMacro(id) else pegarMagia(id) end
  if GetCursorInfo and GetCursorInfo() then
    PlaceAction(slot)
    ClearCursor()
    return true
  end
  return false
end

-- /uif bars: aplica o layout da classe uma vez, trocando o que estiver nos
-- botoes do plano (o dono pediu; e o unico caminho que passa por cima).
local function aplicarLayout()
  if emCombate() then msg("in combat, try again out of combat"); return end
  local _, classe = UnitClass("player")
  if not cfg.barras[classe] then msg("no layout for " .. tostring(classe)); return end
  if GetCursorInfo and GetCursorInfo() then msg("empty the cursor first, then try again"); return end
  if not (GetActionInfo and PlaceAction and PickupAction and ClearCursor) then
    registrar("API de barra indisponivel")
    return
  end
  UIForeverCharDB.slots = UIForeverCharDB.slots or {}
  local meus = UIForeverCharDB.slots
  UIForeverCharDB.slotsId = UIForeverCharDB.slotsId or {}
  local ids = UIForeverCharDB.slotsId
  local magias = magiasConhecidas()
  local plano, nRecargas = montarPlano(classe, magias)
  local colocados, limpos = 0, 0
  local saiu, ficou, falhas = {}, {}, {}

  for _, faixa in ipairs(cfg.gerenciados) do
    for slot = faixa[1], faixa[2] do
      local entrada = plano[slot]
      if entrada then
        local querTipo, querNome, querId = resolverAcao(entrada, magias)
        local quer = querTipo and (querTipo .. ":" .. querNome)
        local tipo, nome, idAtual = acaoNoSlot(slot)
        local atual = tipo and (tostring(tipo) .. ":" .. tostring(nome))
        if quer then
          ficou[querNome] = true
          if atual ~= quer then
            if colocarNoSlot(slot, querTipo, querId) then
              colocados = colocados + 1
              meus[slot] = quer
              ids[slot] = (querTipo == "magia") and querId or nil
              if atual then saiu[#saiu + 1] = nome or tostring(tipo) end
            else
              falhas[#falhas + 1] = querNome
            end
          else
            meus[slot] = quer
            -- mesma magia: o rank que estiver la fica (0.14.1); outro rank vira do dono
            if querTipo == "magia" then ids[slot] = (idAtual == querId) and idAtual or 0 end
          end
        else
          if atual then
            saiu[#saiu + 1] = nome or tostring(tipo)
            limparSlot(slot); limpos = limpos + 1
          end
          meus[slot] = nil
          ids[slot] = nil
        end
      end
    end
  end

  local perdidos, visto = {}, {}
  for _, nome in ipairs(saiu) do
    if not ficou[nome] and not visto[nome] then
      visto[nome] = true
      perdidos[#perdidos + 1] = nome
    end
  end
  local linha = "layout (" .. classe .. "): " .. colocados .. " placed, " .. limpos .. " cleared"
  msg(linha)
  registrar(linha)
  if #perdidos > 0 then
    local lista = table.concat(perdidos, ", ")
    msg("left the planned buttons (drag back from the spellbook if you want): " .. lista)
    registrar("layout: saiu dos botoes: " .. lista)
  end
  if #falhas > 0 then registrar("layout: nao consegui pegar " .. table.concat(falhas, ", ")) end
  UIForeverCharDB.dicaLayout = true
  if nRecargas and next(magias) ~= nil then ajustarBarraRecargas(nRecargas) end
end

-- /uif quem: diz de qual quadro e o que esta sob o mouse (nome, pais, posicao, camada) e como
-- estao as barras de pet conhecidas (a da Blizzard e a do ElvUI). Serve para achar de quem e um
-- quadro que aparece no lugar errado; so le, nao muda nada. O resultado vai para o chat e para
-- o log (UIForeverDB.log), que o modder le no arquivo depois de um /reload.
local function descreverQuadro(q)
  if type(q) ~= "table" then return tostring(q) end
  local function nomeDe(x)
    if type(x) ~= "table" then return "?" end
    local ok, n = pcall(function() return x.GetName and x:GetName() end)
    if ok and type(n) == "string" and n ~= "" then return n end
    local okT, t = pcall(function() return x.GetObjectType and x:GetObjectType() end)
    return "<" .. ((okT and t) or "?") .. ">"
  end
  local partes = { nomeDe(q) }
  local pai = q.GetParent and q:GetParent()
  local n = 0
  while pai and n < 6 do
    partes[#partes + 1] = nomeDe(pai)
    pai = pai.GetParent and pai:GetParent()
    n = n + 1
  end
  local pos = "?"
  if q.GetRect then
    local ok, l, b, w, h = pcall(q.GetRect, q)
    if ok and l then
      local esc = (q.GetEffectiveScale and q:GetEffectiveScale()) or 1
      pos = string.format("esq %.0f base %.0f %.0fx%.0f px", l * esc, b * esc, (w or 0) * esc, (h or 0) * esc)
    end
  end
  local vis, estrato = "?", "?"
  if q.IsShown then vis = tostring(q:IsShown()) .. "/" .. tostring(q.IsVisible and q:IsVisible()) end
  if q.GetFrameStrata then estrato = tostring(q:GetFrameStrata()) end
  return table.concat(partes, " < ") .. " | " .. pos .. " | mostrado/visivel " .. vis .. " | " .. estrato
end

local function quemEstaAqui()
  local linhas = {}
  local foco
  if GetMouseFoci then
    local ok, lista = pcall(GetMouseFoci)
    if ok and type(lista) == "table" then foco = lista[1] end
  elseif GetMouseFocus then
    local ok, q = pcall(GetMouseFocus)
    if ok then foco = q end
  end
  linhas[#linhas + 1] = "sob o mouse: " .. (foco and descreverQuadro(foco) or "nada")
  for _, nome in ipairs({ "PetActionBar", "ElvUI_BarPet", "PetActionButton1", "PetActionButton5",
      "ElvUI_BarPetButton1", "ElvUI_BarPetButton5", "StanceBar", "ElvUI_StanceBar" }) do
    local q = _G[nome]
    linhas[#linhas + 1] = nome .. ": " .. (q and descreverQuadro(q) or "nao existe")
  end
  for _, l in ipairs(linhas) do
    msg(l)
    registrar("quem: " .. l)
  end
end

-- /uif keys: as teclas que o dono trocou neste personagem; /uif keys reset: volta ao plano.
local function teclasDoDono(opcao)
  if opcao == "reset" then
    if emCombate() then msg("not in combat"); return end
    anotarTeclasDono()
    UIForeverCharDB.teclasDono = nil
    teclasPostas = nil
    aplicarTeclas()
    msg("keys back to the plan on this character")
    return
  end
  anotarTeclasDono()
  local linhas = {}
  for tecla, comando in pairs(UIForeverCharDB.teclasDono or {}) do
    linhas[#linhas + 1] = tecla .. " = " .. (comando == "NONE" and "nothing" or comando)
  end
  table.sort(linhas)
  if #linhas == 0 then
    msg("no key changed by you on this character. To change one: /kb, mouse over a button, press the key or mouse button, Save.")
  else
    msg("your keys on this character: " .. table.concat(linhas, ", ") .. ". /uif keys reset goes back to the plan.")
  end
end

SLASH_UIFOREVER1 = "/uif"
SLASH_UIFOREVER2 = "/uiforever"
SlashCmdList.UIFOREVER = function(texto)
  local comando, opcao = string.match(string.lower(texto or ""), "^%s*(%S*)%s*(%S*)")
  if comando == "bars" then
    aplicarLayout()
  elseif comando == "meter" then
    UIForever_RefazerMedidor()
  elseif comando == "hud" then
    UIForever_AlternarHUD()
  elseif comando == "keys" then
    teclasDoDono(opcao)
  elseif comando == "wf" then
    UIForever_Windfury(opcao)
  elseif comando == "quem" then
    local ok, erro = pcall(quemEstaAqui)
    if not ok then msg("erro: " .. tostring(erro)) end
  else
    msg("commands: /uif bars (apply the class button layout once), /uif meter (damage meter windows back to the corner, side by side), /uif hud (hide or show the HUD, same as Ctrl+H), /uif keys (the keys you changed with /kb; /uif keys reset goes back to the plan), /uif wf (Shaman: a sample Windfury burst; /uif wf off turns it off), /uif quem (which frame is under the mouse)")
  end
end

---------------------------------------------------------------------------
-- 4. Minimapa grande (Shift+M, pelo Bindings.xml)
---------------------------------------------------------------------------

function UIForever_AlternarMinimapa()
  local M = E and E.GetModule and E:GetModule("Minimap", true)
  if not (M and M.db and M.UpdateSettings) then return end
  if UIForeverDB.mmGrande then
    M.db.scale = UIForeverDB.mmNormal or 1
    UIForeverDB.mmGrande = false
  else
    UIForeverDB.mmNormal = M.db.scale or 1
    M.db.scale = (UIForeverDB.mmNormal or 1) * (cfg.minimapaEscala or 2)
    UIForeverDB.mmGrande = true
  end
  M:UpdateSettings()
end

---------------------------------------------------------------------------
-- 5. Alca para arrastar a altura dos chats
---------------------------------------------------------------------------

local function criarAlca(painel, chaveAltura)
  if not painel or painel.UIForeverAlca then return end
  local CH = E:GetModule("Chat", true)
  if not CH then return end
  local alca = CreateFrame("Frame", nil, painel)
  alca:SetPoint("BOTTOMLEFT", painel, "TOPLEFT", 0, -3)
  alca:SetPoint("BOTTOMRIGHT", painel, "TOPRIGHT", 0, -3)
  alca:SetHeight(7)
  alca:SetFrameLevel(painel:GetFrameLevel() + 20)
  alca:EnableMouse(true)
  local linha = alca:CreateTexture(nil, "OVERLAY")
  linha:SetPoint("LEFT")
  linha:SetPoint("RIGHT")
  linha:SetHeight(2)
  linha:SetColorTexture(1, 1, 1, 0.5)
  linha:Hide()
  alca:SetScript("OnEnter", function(self)
    linha:Show()
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:SetText("Arraste para mudar a altura do chat")
    GameTooltip:Show()
  end)
  alca:SetScript("OnLeave", function()
    if not alca.arrastando then linha:Hide() end
    GameTooltip:Hide()
  end)
  alca:SetScript("OnMouseDown", function(self, botao)
    if botao ~= "LeftButton" then return end
    local _, y = GetCursorPosition()
    self.y0 = y
    self.h0 = E.db.chat[chaveAltura]
    self.arrastando = true
  end)
  alca:SetScript("OnMouseUp", function(self)
    self.arrastando = false
    if not self:IsMouseOver() then linha:Hide() end
  end)
  alca:SetScript("OnUpdate", function(self)
    if not self.arrastando then return end
    local _, y = GetCursorPosition()
    local escala = painel:GetEffectiveScale()
    local h = math.floor(self.h0 + (y - self.y0) / escala + 0.5)
    if h < cfg.chatAlturaMin then h = cfg.chatAlturaMin end
    if h > cfg.chatAlturaMax then h = cfg.chatAlturaMax end
    if h ~= E.db.chat[chaveAltura] then
      E.db.chat[chaveAltura] = h
      CH:PositionChats()
    end
  end)
  painel.UIForeverAlca = alca
end

---------------------------------------------------------------------------
-- 6. Opcoes do menu do jogo (CVars), uma vez por personagem
---------------------------------------------------------------------------

local cvarsPendentes = false

local function lerCVar(nome)
  local ok, v
  if C_CVar and C_CVar.GetCVar then ok, v = pcall(C_CVar.GetCVar, nome)
  elseif GetCVar then ok, v = pcall(GetCVar, nome) end
  if ok then return v end
end

local function aplicarCVars()
  local _, classe = UnitClass("player")
  local lista = {}
  for _, par in ipairs(cfg.cvars or {}) do lista[#lista + 1] = par end
  for _, par in ipairs(cfg.cvarsClasse and cfg.cvarsClasse[classe] or {}) do lista[#lista + 1] = par end
  if #lista == 0 then return end
  if emCombate() then cvarsPendentes = true; return end
  cvarsPendentes = false
  local gravar = (C_CVar and C_CVar.SetCVar) or SetCVar
  if not gravar then
    registrar("API de CVar indisponivel")
    return
  end
  UIForeverCharDB.cvars = UIForeverCharDB.cvars or {}
  local reg = UIForeverCharDB.cvars
  local feitas, falhas = {}, {}
  for _, par in ipairs(lista) do
    local nome, valor = par[1], tostring(par[2])
    if reg[nome] ~= valor then
      local antes = lerCVar(nome)
      pcall(gravar, nome, valor)
      if lerCVar(nome) == valor then
        reg[nome] = valor
        feitas[#feitas + 1] = nome .. " " .. tostring(antes) .. "->" .. valor
      else
        falhas[#falhas + 1] = nome
      end
    end
  end
  if #feitas > 0 then
    registrar("cvars: " .. table.concat(feitas, ", "))
    msg("opcoes do jogo ajustadas: " .. table.concat(feitas, ", "))
  end
  if #falhas > 0 then
    registrar("cvars que falharam: " .. table.concat(falhas, ", "))
  end
end

---------------------------------------------------------------------------
-- 7. Barra de experiencia da Blizzard, com a XP das quests do log
---------------------------------------------------------------------------
-- Pedido do dono em 2026-11-05: a barra com a cara original do jogo, mais a
-- XP das quests do log e o que falta para o proximo nivel.
-- O ElvUI 16.01 apaga o StatusTrackingBarManager da Blizzard quando as barras
-- de acao dele estao ligadas (AB:DisableBlizzard). Em vez de ressuscitar
-- aquele quadro (que e do Edit Mode), o UIForever cria uma barra nova com o
-- proprio modelo da Blizzard (ExpStatusBarTemplate, o mesmo que a barra
-- original usa no Forever) dentro de uma moldura igual a do container
-- original (atlas UI-HUD-ExperienceBar-Frame e 20 segmentos). O trecho das
-- quests usa o desenho da previsao do descanso, em outra cor. A barra de XP
-- do ElvUI fica desligada pelo Config.lua.

local barraXP -- a barra (ExpStatusBarTemplate)
local trechoQuests
local questsXP = { total = 0, prontas = 0, n = 0 }
local fXP = CreateFrame("Frame")
local xpAgendado = false

local function numero(v)
  if BreakUpLargeNumbers then return BreakUpLargeNumbers(v) end
  return tostring(v)
end

local function podeMostrarXP()
  if GameRulesUtil and GameRulesUtil.CanShowExperienceBar then
    return GameRulesUtil.CanShowExperienceBar()
  end
  local maximo = GetMaxPlayerLevel and GetMaxPlayerLevel() or 60
  return UnitLevel("player") < maximo and not (IsXPUserDisabled and IsXPUserDisabled())
end

local function somarQuests()
  local total, prontas, n = 0, 0, 0
  local Q = C_QuestLog
  if Q and Q.GetNumQuestLogEntries and Q.GetInfo and GetQuestLogRewardXP then
    for i = 1, Q.GetNumQuestLogEntries() do
      local info = Q.GetInfo(i)
      if info and not info.isHeader and not info.isHidden and info.questID then
        local xp = GetQuestLogRewardXP(info.questID) or 0
        if xp > 0 then
          total = total + xp
          n = n + 1
          if Q.ReadyForTurnIn and Q.ReadyForTurnIn(info.questID) then prontas = prontas + xp end
        end
      end
    end
  end
  questsXP.total, questsXP.prontas, questsXP.n = total, prontas, n
end

local function atualizarTrecho()
  if not (barraXP and trechoQuests) then return end
  local atual, maximo = UnitXP("player"), UnitXPMax("player")
  if not maximo or maximo <= 0 or questsXP.total <= 0 or not podeMostrarXP() then
    trechoQuests:Hide()
    return
  end
  local razao = math.min((atual + questsXP.total) / maximo, 1)
  trechoQuests:SetWidth(razao * barraXP:GetWidth())
  trechoQuests:SetTexCoord(0, razao, 0, 1) -- como a Blizzard faz na previsao do descanso
  trechoQuests:Show()
  -- o trecho mais curto (quests ou descanso) fica por cima, para os dois aparecerem
  local descanso = GetXPExhaustion and GetXPExhaustion() or 0
  local questsPorCima = questsXP.total <= descanso
  trechoQuests:SetDrawLayer("ARTWORK", questsPorCima and -1 or -2)
  if barraXP.ExhaustionLevelFillBar then
    barraXP.ExhaustionLevelFillBar:SetDrawLayer("ARTWORK", questsPorCima and -2 or -1)
  end
end

-- Linhas a mais no tooltip que a propria barra da Blizzard abre (XP e descanso).
local function linhasDoTooltip()
  if not (barraXP and podeMostrarXP()) then return end
  local tt = (GetAppropriateTooltip and GetAppropriateTooltip()) or GameTooltip
  if not tt then return end
  local atual, maximo = UnitXP("player"), UnitXPMax("player")
  if not maximo or maximo <= 0 then return end
  if not tt:IsShown() then
    if GameTooltip_SetDefaultAnchor then GameTooltip_SetDefaultAnchor(tt, UIParent)
    else tt:SetOwner(barraXP, "ANCHOR_TOP") end
    tt:AddLine("XP: " .. numero(atual) .. " / " .. numero(maximo), 1, 1, 1)
  end
  local falta = maximo - atual
  tt:AddLine(" ")
  tt:AddDoubleLine("Falta para o nivel " .. (UnitLevel("player") + 1) .. ":",
    numero(falta) .. string.format(" (%.1f%%)", falta / maximo * 100), 1, 0.82, 0, 1, 1, 1)
  if questsXP.total > 0 then
    tt:AddDoubleLine("XP das quests do log (" .. questsXP.n .. "):", numero(questsXP.total), 1, 0.82, 0, 1, 1, 1)
    if questsXP.prontas > 0 then
      tt:AddDoubleLine("   prontas para entregar:", numero(questsXP.prontas), 0.8, 0.8, 0.8, 1, 1, 1)
    end
    local resto = falta - questsXP.total
    if resto > 0 then
      tt:AddDoubleLine("Falta depois de entregar todas:", numero(resto), 1, 0.82, 0, 1, 1, 1)
    else
      tt:AddLine("As quests do log ja fecham o nivel (sobram " .. numero(-resto) .. ").", 0.25, 1, 0.25)
    end
  else
    tt:AddLine("Nenhuma quest do log da XP (ou os dados ainda nao chegaram).", 0.6, 0.6, 0.6)
  end
  tt:Show()
end

local function agendarXP()
  if xpAgendado then return end
  xpAgendado = true
  depois(0.3, function()
    xpAgendado = false
    if not barraXP then return end
    barraXP:GetParent():SetShown(podeMostrarXP())
    somarQuests()
    atualizarTrecho()
  end)
end

local function criarBarraXP()
  local c = cfg.barraXP
  if barraXP or not (c and c.ligada) then return end
  local largura, altura = c.largura or 1192, c.altura or 17

  local cont = CreateFrame("Frame", "UIForeverBarraXP", UIParent)
  cont:SetFrameStrata("MEDIUM") -- como o container da Blizzard: moldura por cima da barra (LOW)
  cont:SetSize(largura, altura)
  local ancora = _G.ElvUI_ExperienceBarHolder
  if c.ponto then
    cont:SetPoint(c.ponto[1], c.ponto[2], c.ponto[3], c.ponto[4], c.ponto[5])
  elseif ancora then
    cont:SetPoint("BOTTOM", ancora, "BOTTOM", 0, 0) -- onde estava a barra do ElvUI
  else
    cont:SetPoint("BOTTOM", UIParent, "BOTTOM", 0, 44)
  end

  local ok, barra = pcall(CreateFrame, "Frame", "UIForeverBarraXPBarra", cont, "ExpStatusBarTemplate")
  if not ok or not barra or not barra.StatusBar then
    cont:Hide()
    registrar("barra de XP: modelo ExpStatusBarTemplate indisponivel (" .. tostring(barra) .. ")")
    msg("nao consegui criar a barra de experiencia da Blizzard; avise o modder.")
    return
  end

  local moldura = cont:CreateTexture(nil, "OVERLAY")
  moldura:SetAtlas("UI-HUD-ExperienceBar-Frame")
  moldura:SetAllPoints(cont)
  local segmentos = c.segmentos or 20
  for i = 1, segmentos - 1 do
    local okD, d = pcall(CreateFrame, "Frame", nil, cont, "StatusBarDividerTemplate")
    if okD and d then d:SetPoint("LEFT", cont, "LEFT", largura / segmentos * i, 0) end
  end

  local ajuste = STATUS_BAR_SIZE_ADJUSTMENT or 3
  local w, h = largura - ajuste, altura - ajuste
  barra:ClearAllPoints()
  barra:SetPoint("BOTTOMLEFT", cont, "BOTTOMLEFT", 1, ajuste - 1)
  barra:SetSize(w, h)
  barra.StatusBar:SetSize(w, h)

  local cor = c.corQuests or { r = 1, g = 0.82, b = 0, a = 0.7 }
  trechoQuests = barra:CreateTexture(nil, "ARTWORK", nil, -2)
  trechoQuests:SetAtlas("UI-HUD-ExperienceBar-Fill-Prediction")
  trechoQuests:SetDesaturated(true)
  trechoQuests:SetVertexColor(cor.r, cor.g, cor.b)
  trechoQuests:SetAlpha(cor.a or 1)
  trechoQuests:SetPoint("BOTTOMLEFT", barra, "BOTTOMLEFT", 0, 0)
  local hPrev = barra.ExhaustionLevelFillBar and barra.ExhaustionLevelFillBar:GetHeight()
  trechoQuests:SetHeight((hPrev and hPrev > 0) and hPrev or h)
  trechoQuests:Hide()

  barra:HookScript("OnEnter", linhasDoTooltip)
  if barra.ExhaustionTick then barra.ExhaustionTick:HookScript("OnEnter", linhasDoTooltip) end

  barraXP = barra
  barra:Show()
  if barra.UpdateStatusBarTextures then
    pcall(barra.UpdateStatusBarTextures, barra, (GetRestState and GetRestState()) == 1)
  end
  if barra.UpdateAll then pcall(barra.UpdateAll, barra) end
  cont:SetShown(podeMostrarXP())
  somarQuests()
  atualizarTrecho()

  fXP:SetScript("OnEvent", agendarXP)
  for _, evento in ipairs({ "QUEST_LOG_UPDATE", "QUEST_TURNED_IN", "PLAYER_XP_UPDATE", "PLAYER_LEVEL_UP",
      "UPDATE_EXHAUSTION", "ENABLE_XP_GAIN", "DISABLE_XP_GAIN", "PLAYER_MAX_LEVEL_UPDATE" }) do
    pcall(fXP.RegisterEvent, fXP, evento)
  end
  registrar("barra de XP da Blizzard criada (" .. largura .. "x" .. altura .. ", "
    .. (c.ponto and "ponto do Config" or (ancora and "lugar da barra do ElvUI" or "ponto padrao")) .. ")")
end

---------------------------------------------------------------------------
-- 8. Margem das janelas do jogo (0.6.0, pedido do dono em 2026-11-06)
---------------------------------------------------------------------------
-- O Forever posiciona vendedor, missao, treinador, talentos e livro a partir
-- de uma margem publica, SetUIPanelLayoutAttribute("LEFT_OFFSET", x), padrao
-- 16 (Blizzard_UIParentPanelManager, Shared\UIPanelLayoutFrame.lua e
-- UIParentPanelManager.lua, linhas 616-725). O UIForever poe essa margem na
-- borda direita da coluna do RestedXP (RXPFrame) com o painel Agora do
-- GuiaForever embaixo, em unidades do UIParent. Contrato: GuiaForever,
-- ARQUITETURA.md, secao 9.

local MARGEM_PADRAO = 16
local margemPendente = false
local margemAgendada = false
local ganchosMargem = false

local function seguro(fn)
  return function(...) return xpcall(fn, geterrorhandler(), ...) end
end

local function calcularMargem()
  local c = cfg.margemJanelas
  if not (c and c.ligado) then return MARGEM_PADRAO end
  local rxp = _G.RXPFrame
  if not (rxp and rxp.GetLeft and rxp.GetWidth and rxp.GetEffectiveScale) then return MARGEM_PADRAO end
  local esquerda = rxp:GetLeft()
  local escalaUI = UIParent:GetEffectiveScale()
  local escalaRxp = rxp:GetEffectiveScale()
  if not (esquerda and escalaUI and escalaUI > 0 and escalaRxp and escalaRxp > 0) then return MARGEM_PADRAO end
  local larguraRxp = (rxp:GetWidth() or 0) * escalaRxp / escalaUI
  local larguraAgora = c.larguraMinima or 360
  local agora = _G.GuiaForeverAgora
  if agora and agora.GetWidth and agora.GetEffectiveScale then
    local escalaAgora = agora:GetEffectiveScale() or escalaUI
    larguraAgora = (agora:GetWidth() or 0) * escalaAgora / escalaUI
  end
  local v = esquerda * escalaRxp / escalaUI + math.max(larguraRxp, larguraAgora)
  if v ~= v or v < 0 then return MARGEM_PADRAO end
  return math.floor(v + (c.folga or 8))
end

-- fora-de-combate
local function aplicarMargem()
  if emCombate() then margemPendente = true; return end
  margemPendente = false
  if not (SetUIPanelLayoutAttribute and GetUIPanelLayoutAttribute) then return end
  local novo = calcularMargem()
  local antes = GetUIPanelLayoutAttribute("LEFT_OFFSET")
  if antes == novo then return end
  SetUIPanelLayoutAttribute("LEFT_OFFSET", novo)
  registrar("margem das janelas: " .. tostring(antes) .. " -> " .. novo)
end

local function agendarMargem()
  if margemAgendada then return end
  margemAgendada = true
  depois(0.2, seguro(function()
    margemAgendada = false
    aplicarMargem()
  end))
end

function UIForever_AtualizarMargem()
  agendarMargem()
end

local function instalarGanchosMargem()
  if ganchosMargem then return end
  local rxp = _G.RXPFrame
  if not (rxp and rxp.HookScript) then return end
  ganchosMargem = true
  pcall(rxp.HookScript, rxp, "OnMouseUp", agendarMargem)
  pcall(rxp.HookScript, rxp, "OnSizeChanged", agendarMargem)
end

---------------------------------------------------------------------------
-- 9. Chat da esquerda no painel de baixo (0.6.0)
---------------------------------------------------------------------------
-- Por que o ChatFrame1 aparece solto no meio da tela. No Forever o chat padrao
-- e do Edit Mode: EditModeSystemMixin:ApplySystemAnchor (Blizzard_EditMode,
-- Shared\EditModeSystemTemplates.lua, 350-383) faz ClearAllPoints e SetPoint na
-- ancora do layout salvo, e FCF_RestorePositionAndDimensions deixa o chat padrao
-- para o Edit Mode (Blizzard_ChatFrameBase, Mainline\FloatingChatFrame.lua,
-- 1475-1478). O ElvUI so devolve o chat ao LeftChatPanel pelo CH:PositionChat
-- (Chat.lua, 1603-1607), e so se o CH:FindChatWindows (1389-1434) o escolher
-- como janela da esquerda. Em E.Modern o ElvUI nao escuta o PLAYER_ENTERING_WORLD
-- (4149-4150); so religa depois do EditModeManagerFrame:UpdateLayoutInfo (4110),
-- por ResnapDock, que chama CH:Unsnapped (1528-1534) e zera o panelSnapLeftID.
-- Sem o id, o FindChatWindows so escolhe o chat se ele SOBREPOR o painel
-- (1408, E:FramesOverlap); se o Edit Mode o deixou em outro lugar, a janela da
-- esquerda fica nula, o PositionChat nao ancora nada e o chat fica onde o Edit
-- Mode o pos. E nada religa se o Edit Mode reancorar o chat sem passar pelo
-- UpdateLayoutInfo.
-- Correcao: depois de cada ApplySystemAnchor do ChatFrame1 e de cada
-- UpdateLayoutInfo (e uma vez no login), se o ChatFrame1 e o chat principal do
-- dock e nao esta no LeftChatPanel, o UIForever grava o id dele como janela da
-- esquerda e chama o CH:PositionChat do proprio ElvUI. Nao mexe em aba, canal
-- nem no layout do Edit Mode, e nao refaz as janelas (nada de E:SetupChat).

local chatPendente = false
local chatAgendado = false
local ganchoChatApply = false
local ganchoChatLayout = false

-- fora-de-combate
local function corrigirChat()
  if emCombate() then chatPendente = true; return end
  chatPendente = false
  if not cfg.chatNoPainel then return end
  local CH = E and E.GetModule and E:GetModule("Chat", true)
  local chat, painel = _G.ChatFrame1, _G.LeftChatPanel
  if not (CH and CH.PositionChat and CH.db and CH.Initialized and chat and painel) then return end
  if not (E.private and E.private.chat and E.private.chat.enable and CH.db.panelSnapping) then return end
  local dock = _G.GeneralDockManager
  if not (dock and dock.primary == chat and chat.isDocked) then return end
  local _, relativo = chat:GetPoint(1)
  if chat:GetParent() == painel and relativo == painel then return end
  if CH.RightChatWindow == chat or CH.db.panelSnapRightID == chat:GetID() then return end
  if CH.LeftChatWindow and CH.LeftChatWindow ~= chat then return end
  if CH.LeftChatWindow ~= chat then
    CH.LeftChatWindow = nil
    CH.db.panelSnapLeftID = chat:GetID()
  end
  local ok, erro = pcall(CH.PositionChat, CH, chat)
  if not ok then
    registrar("erro ao devolver o chat ao painel: " .. tostring(erro))
    return
  end
  local _, depoisRel = chat:GetPoint(1)
  registrar("chat da esquerda devolvido ao LeftChatPanel (ancora: " .. tostring(depoisRel == painel) .. ")")
end

local function agendarChat()
  if chatAgendado then return end
  chatAgendado = true
  depois(0.5, seguro(function()
    chatAgendado = false
    corrigirChat()
  end))
end

local function instalarGanchosChat()
  if not cfg.chatNoPainel then return end
  local chat = _G.ChatFrame1
  if not ganchoChatApply and chat and type(chat.ApplySystemAnchor) == "function" then
    ganchoChatApply = pcall(hooksecurefunc, chat, "ApplySystemAnchor", agendarChat)
  end
  local em = _G.EditModeManagerFrame
  if not ganchoChatLayout and em and type(em.UpdateLayoutInfo) == "function" then
    ganchoChatLayout = pcall(hooksecurefunc, em, "UpdateLayoutInfo", agendarChat)
  end
end

---------------------------------------------------------------------------
-- 10. Icones de cidade do Questie no minimapa (pedido do dono em 2026-11-08)
---------------------------------------------------------------------------
-- O Questie desenha vendedores, reparo, estalagem, voo e afins no mapa e no
-- minimapa (QuestieMenu, "Townsfolk"), lendo Questie.db.profile.townsfolkConfig
-- no QuestieMenu:OnLogin, no fim da inicializacao dele (QuestieInit, Stage3,
-- numa thread que comeca no PLAYER_LOGIN). O UIForever liga as categorias de
-- UIForeverConfig.questie antes disso, no proprio ADDON_LOADED: o Questie
-- carrega antes (ordem alfabetica) e o Questie.db nasce no OnInitialize dele.
-- Se o Questie.db ainda nao existir, tenta de novo 2 s depois de entrar no
-- mundo e, se o Questie ja tiver terminado de iniciar, pede o redesenho pelo
-- proprio QuestieMenu:OnLogin(true), como o Questie faz. Cada item so e gravado
-- quando entra no Config.lua (controle em UIForeverDB.questie).

local function aplicarQuestie(tarde)
  local c = cfg.questie
  if not (c and c.ligado) then return end
  local Q = _G.Questie
  local perfil = Q and Q.db and Q.db.profile
  if not perfil then return end
  UIForeverDB.questie = UIForeverDB.questie or {}
  local feito = UIForeverDB.questie
  local mudou = {}
  if type(perfil.townsfolkConfig) ~= "table" then perfil.townsfolkConfig = {} end
  for _, chave in ipairs(c.cidade or {}) do
    if feito["cidade:" .. chave] ~= true then
      perfil.townsfolkConfig[chave] = true
      feito["cidade:" .. chave] = true
      mudou[#mudou + 1] = chave
    end
  end
  if c.escalaMinimapa and feito.escalaMinimapa ~= c.escalaMinimapa then
    perfil.globalMiniMapTownsfolkScale = c.escalaMinimapa
    feito.escalaMinimapa = c.escalaMinimapa
    mudou[#mudou + 1] = "escala no minimapa " .. tostring(c.escalaMinimapa)
  end
  if #mudou == 0 then return end
  registrar("questie: " .. table.concat(mudou, ", "))
  if tarde and Q.started and _G.QuestieLoader and QuestieLoader.ImportModule then
    local ok, menu = pcall(QuestieLoader.ImportModule, QuestieLoader, "QuestieMenu")
    if ok and menu and menu.OnLogin then
      local okL, erroL = pcall(menu.OnLogin, menu, true)
      if not okL then registrar("questie: erro ao redesenhar: " .. tostring(erroL)) end
    end
  end
end

---------------------------------------------------------------------------
-- 11. Dragao do elite no retrato do alvo (pedido do dono em 2026-11-08)
---------------------------------------------------------------------------
-- A arte e a regra do quadro de alvo da propria Blizzard no Forever
-- (Blizzard_UnitFrame, Camelot\TargetFrameUtils.lua, GetBossPortraitFrameData,
-- usada em Mainline\TargetFrame.lua): chefe = dourado com asas, raro e raro
-- elite = prateado com asas, elite = dragao dourado. No quadro da Blizzard o
-- retrato e um circulo de 58 a (-26, -19) do canto de cima a direita do
-- container, e o dragao prende o canto de cima a direita dele no do container,
-- com o deslocamento de cada arte; logo, em relacao ao centro do circulo, o
-- canto do dragao fica em (29 + 26 + dx, 29 + 19 + dy). Aqui o circulo e
-- imaginario, de 58 x escala, centrado no retrato do ElvUI, e a arte vira de
-- lado quando o retrato fica a esquerda do quadro, para as asas abrirem para
-- fora. UnitClassification e UnitIsBossMob nao devolvem valor secreto
-- (UnitDocumentation.lua do Forever, sem SecretWhen).
-- O quadro do alvo do ElvUI e seguro; o dragao nao se prende a ele: fica no
-- UIParent, num ponto calculado fora de combate (o quadro nao anda em combate),
-- e em combate so troca a arte e aparece ou some.

local ARTES_ELITE = {
  chefe = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold-Winged", 11, -4 },
  raro = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Rare-Silver-Winged", 8, -7 },
  elite = { "UI-HUD-UnitFrame-Target-PortraitOn-Boss-Gold", 0, 1 },
}

local dragao
local geometriaAlvo -- centro do retrato em unidades do UIParent e o lado dele
local avisouAtlas = {}
local fElite = CreateFrame("Frame")
local dragaoInstalado = false

local function segredo(v)
  return issecretvalue and issecretvalue(v)
end

local function arteDoAlvo()
  if not UnitExists("target") then return nil end
  local chefe = UnitIsBossMob and UnitIsBossMob("target")
  if segredo(chefe) then return nil end
  if chefe then return ARTES_ELITE.chefe end
  local c = UnitClassification and UnitClassification("target")
  if c == nil or segredo(c) then return nil end
  if c == "worldboss" then return ARTES_ELITE.chefe end
  if c == "rare" or c == "rareelite" then return ARTES_ELITE.raro end
  if c == "elite" then return ARTES_ELITE.elite end
  return nil
end

-- fora-de-combate
local function lerGeometriaAlvo()
  if emCombate() then return end
  local quadro = _G.ElvUF_Target
  local retrato = quadro and quadro.Portrait
  local base = retrato and (retrato.backdrop or retrato)
  if not (base and base.GetCenter and quadro.GetCenter) then return end
  local bx, by = base:GetCenter()
  local qx = quadro:GetCenter()
  if not (bx and by and qx) or segredo(bx) or segredo(by) or segredo(qx) then return end
  local r = base:GetEffectiveScale() / UIParent:GetEffectiveScale()
  geometriaAlvo = { x = bx * r, y = by * r, esquerda = bx < qx }
end

local function atualizarDragao()
  local c = cfg.elite
  local arte = c and c.ligado and arteDoAlvo()
  if not arte then
    if dragao then dragao:Hide() end
    return
  end
  lerGeometriaAlvo()
  local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo(arte[1])
  if not (geometriaAlvo and info and info.width and info.width > 0) then
    if not info and not avisouAtlas[arte[1]] then
      avisouAtlas[arte[1]] = true
      registrar("dragao do elite: atlas " .. arte[1] .. " nao existe neste cliente")
    end
    if dragao then dragao:Hide() end
    return
  end
  if not dragao then
    dragao = CreateFrame("Frame", "UIForeverDragaoElite", UIParent)
    dragao:SetFrameStrata("MEDIUM")
    dragao:SetFrameLevel(40)
    dragao.tex = dragao:CreateTexture(nil, "OVERLAY")
    dragao.tex:SetAllPoints(dragao)
  end
  local k = c.escala or 1
  local dx = (55 + arte[2]) * k + (c.x or 0)
  local dy = (48 + arte[3]) * k + (c.y or 0)
  dragao:SetSize(info.width * k, info.height * k)
  dragao:ClearAllPoints()
  local tex = dragao.tex
  tex:SetAtlas(arte[1])
  if geometriaAlvo.esquerda then
    dragao:SetPoint("TOPLEFT", UIParent, "BOTTOMLEFT", geometriaAlvo.x - dx, geometriaAlvo.y + dy)
    local ULx, ULy, LLx, LLy, URx, URy, LRx, LRy = tex:GetTexCoord()
    tex:SetTexCoord(URx, URy, LRx, LRy, ULx, ULy, LLx, LLy)
  else
    dragao:SetPoint("TOPRIGHT", UIParent, "BOTTOMLEFT", geometriaAlvo.x + dx, geometriaAlvo.y + dy)
  end
  dragao:Show()
end

local function agendarDragao()
  -- um instante depois, para o quadro do alvo do ElvUI ja estar de pe
  depois(0.05, function()
    local ok, erro = pcall(atualizarDragao)
    if not ok then registrar("erro no dragao do elite: " .. tostring(erro)) end
  end)
end

local function instalarDragao()
  if dragaoInstalado or not (cfg.elite and cfg.elite.ligado) then return end
  dragaoInstalado = true
  fElite:SetScript("OnEvent", function(_, evento, unidade)
    if evento == "UNIT_CLASSIFICATION_CHANGED" and unidade ~= "target" then return end
    agendarDragao()
  end)
  for _, ev in ipairs({ "PLAYER_TARGET_CHANGED", "UNIT_CLASSIFICATION_CHANGED", "PLAYER_REGEN_ENABLED" }) do
    pcall(fElite.RegisterEvent, fElite, ev)
  end
  agendarDragao()
end

---------------------------------------------------------------------------
-- 12. RestedXP menor (0.8.0, pedido do dono em 2026-12-12)
---------------------------------------------------------------------------
-- O RestedXP guarda as opcoes num AceDB: RXPSettings.profiles[<perfil>] e a propria
-- tabela viva do perfil, e RXPSettings.profileKeys diz qual perfil e de cada
-- personagem. O RestedXP carrega antes (ordem alfabetica) e so le a escala e a altura
-- quando monta a janela (RXPGuides.lua:1610 e GuideWindow.lua:1870), entao gravar no
-- ADDON_LOADED do UIForever basta. Na passagem tardia (2 s depois de entrar no mundo)
-- o que ainda nao valeu e aplicado direto no RXPFrame, que e um quadro comum.
-- Cada valor so e gravado quando muda no Config.lua (controle em UIForeverDB.rxp).

local function perfilRXP()
  local sv = _G.RXPSettings
  if type(sv) ~= "table" or type(sv.profiles) ~= "table" then return nil end
  local nome = UnitName and UnitName("player")
  if type(nome) ~= "string" or nome == "" then return nil end
  local chave
  for dono, perfil in pairs(type(sv.profileKeys) == "table" and sv.profileKeys or {}) do
    if dono == nome or string.sub(dono, 1, #nome + 3) == nome .. " - " then chave = perfil end
  end
  if not chave or type(sv.profiles[chave]) ~= "table" then return nil end
  return sv.profiles[chave], chave
end

local function aplicarRXP(tarde)
  local c = cfg.rxp
  if not (c and c.ligado and type(c.valores) == "table") then return end
  local perfil, chave = perfilRXP()
  if not perfil then
    if tarde and _G.RXPFrame then registrar("rxp: perfil nao encontrado") end
    return
  end
  UIForeverDB.rxp = UIForeverDB.rxp or {}
  UIForeverDB.rxp[chave] = UIForeverDB.rxp[chave] or {}
  local feito = UIForeverDB.rxp[chave]
  local mudou = {}
  for _, par in ipairs(c.valores) do
    local nome, valor = par[1], par[2]
    if feito[nome] ~= serializar(valor) then
      mudou[#mudou + 1] = nome .. " " .. tostring(perfil[nome]) .. " -> " .. tostring(valor)
      perfil[nome] = valor
      feito[nome] = serializar(valor)
    end
  end
  if #mudou > 0 then registrar("rxp (" .. chave .. "): " .. table.concat(mudou, ", ")) end
  local q = _G.RXPFrame
  if not (tarde and q and #mudou > 0) then return end
  for _, par in ipairs(c.valores) do
    if par[1] == "windowScale" and q.SetScale then q:SetScale(par[2]) end
    if par[1] == "frameHeight" and q.SetHeight then q:SetHeight(par[2]) end
  end
end

---------------------------------------------------------------------------
-- 13. Esconder a HUD (0.8.0, pedido do dono em 2026-12-12)
---------------------------------------------------------------------------
-- Ctrl+H (UIForeverConfig.teclas) clica no botao UIForeverHUDBotao; /uif hud faz o
-- mesmo. Dois caminhos:
-- a) ElvUI: tudo o que ele desenha pende do ElvUIParent (Core.lua:194), que tem
--    botoes seguros dentro. O UIForever registra nele o controle de visibilidade da
--    propria Blizzard (RegisterStateDriver, o mesmo que o ElvUI usa nas barras), fora
--    de combate, com a regra "[combat] show; hide": some de verdade (sem clique nem
--    tooltip fantasma) e o jogo o devolve sozinho em combate, mesmo que este codigo
--    nao consiga. As teclas das barras continuam valendo com a barra escondida.
-- b) O resto: os filhos do UIParent visiveis no instante da tecla (a foto). Janela
--    sob demanda fica fora da foto (UIPanelWindows, UISpecialFrames, tooltips e as
--    camadas de dialogo), e nada aberto depois e tocado. Quadro de addon, comum e
--    com tamanho, e escondido (Hide); quadro da Blizzard, seguro, sem nome ou de tela
--    inteira so fica transparente (SetAlpha), para nao rodar codigo da Blizzard a
--    partir de addon nem parar o OnUpdate de quem usa o quadro como relogio.
-- Entrar em combate desliga o modo (PLAYER_REGEN_DISABLED chega antes da trava) e a
-- HUD fica ate o dono apertar de novo. Nada disto fica gravado: /reload devolve tudo.

local hud = { ligada = false, quadros = {}, elvPendente = false }
local fHud = CreateFrame("Frame")
local CAMADAS_JANELA = { DIALOG = true, FULLSCREEN = true, FULLSCREEN_DIALOG = true, TOOLTIP = true }

local function nomesEspeciais()
  local t = {}
  for _, nome in ipairs(type(UISpecialFrames) == "table" and UISpecialFrames or {}) do t[nome] = true end
  for _, nome in ipairs((cfg.hud and cfg.hud.manter) or {}) do t[nome] = true end
  return t
end

-- devolve "esconder", "alfa" ou nil (fica como esta)
local function modoDoQuadro(q, especiais, larguraTela, alturaTela)
  if q.IsForbidden and q:IsForbidden() then return nil end
  if q == _G.ElvUIParent or q == fHud then return nil end
  if not q:IsShown() or q:GetAlpha() <= 0.01 then return nil end
  local nome = q:GetName()
  if nome and (especiais[nome] or (type(UIPanelWindows) == "table" and UIPanelWindows[nome])) then return nil end
  if CAMADAS_JANELA[q:GetFrameStrata() or ""] then return nil end
  if q.IsObjectType and q:IsObjectType("GameTooltip") then return nil end
  if not nome or q:IsProtected() or issecurevariable(_G, nome) then return "alfa" end
  local l, a = q:GetWidth() or 0, q:GetHeight() or 0
  if q:GetNumPoints() == 0 or l <= 1 or a <= 1 then return "alfa" end
  if l >= larguraTela * 0.9 and a >= alturaTela * 0.9 then return "alfa" end
  return "esconder"
end

local function manterEscondido()
  if not hud.ligada or emCombate() then return end
  for _, item in ipairs(hud.quadros) do
    local q = item.q
    if item.modo == "esconder" then
      if q:IsShown() then q:Hide() end
    elseif q:GetAlpha() > 0.01 then
      q:SetAlpha(0)
    end
  end
end

local function mostrarElvUI()
  local pai = _G.ElvUIParent
  if not pai then return end
  if emCombate() then hud.elvPendente = true; return end -- em combate o proprio controle mostra
  hud.elvPendente = false
  UnregisterStateDriver(pai, "visibility")
  pai:Show()
end

local function mostrarHUD(motivo)
  if not hud.ligada then return end
  hud.ligada = false
  fHud:SetScript("OnUpdate", nil)
  for _, item in ipairs(hud.quadros) do
    if item.modo == "esconder" then pcall(item.q.Show, item.q) else pcall(item.q.SetAlpha, item.q, item.alfa) end
  end
  hud.quadros = {}
  local ok, erro = pcall(mostrarElvUI)
  if not ok then hud.elvPendente = true; registrar("hud: erro ao devolver o ElvUI: " .. tostring(erro)) end
  registrar("hud: de volta (" .. tostring(motivo) .. ")")
end

local function esconderHUD()
  if hud.ligada then return end
  if emCombate() then msg("HUD: not in combat."); return end
  local especiais = nomesEspeciais()
  local larguraTela, alturaTela = UIParent:GetWidth(), UIParent:GetHeight()
  local escondidos, alfas = {}, 0
  hud.quadros = {}
  hud.ligada = true -- antes do laco: se algo falhar no meio, o mostrarHUD desfaz o que ja foi feito
  for _, q in ipairs({ UIParent:GetChildren() }) do
    local ok, modo = pcall(modoDoQuadro, q, especiais, larguraTela, alturaTela)
    if ok and modo then
      hud.quadros[#hud.quadros + 1] = { q = q, modo = modo, alfa = q:GetAlpha() }
      if modo == "esconder" then
        escondidos[#escondidos + 1] = q:GetName()
        q:Hide()
      else
        alfas = alfas + 1
        q:SetAlpha(0)
      end
    end
  end
  if _G.ElvUIParent then RegisterStateDriver(_G.ElvUIParent, "visibility", "[combat] show; hide") end
  local espera = 0
  fHud:SetScript("OnUpdate", function(_, passou)
    espera = espera + passou
    if espera < 0.3 then return end
    espera = 0
    manterEscondido()
  end)
  registrar("hud: escondida (" .. #escondidos .. " quadros de addon, " .. alfas .. " transparentes): "
    .. string.sub(table.concat(escondidos, " "), 1, 400))
end

local ultimaTroca = -1

function UIForever_AlternarHUD()
  if not (cfg.hud and cfg.hud.ligado) then return end
  -- a tecla pode chegar duas vezes (apertar e soltar): uma troca a cada 0,3 s
  local agora = GetTime and GetTime()
  if agora then
    if agora - ultimaTroca < 0.3 then return end
    ultimaTroca = agora
  end
  local ok, erro
  if hud.ligada then ok, erro = pcall(mostrarHUD, "tecla") else ok, erro = pcall(esconderHUD) end
  if not ok then
    registrar("hud: erro: " .. tostring(erro))
    pcall(mostrarHUD, "erro")
  end
end

-- sem pai (fica fora da foto) e sem desenho: so recebe o clique da tecla
local botaoHud = CreateFrame("Button", "UIForeverHUDBotao")
botaoHud:SetScript("OnClick", function() UIForever_AlternarHUD() end)

---------------------------------------------------------------------------
-- 14. Retrato das barras (0.8.0): so leitura, para o modder propor o layout
---------------------------------------------------------------------------

local function gravarRetrato()
  if not cfg.retrato or emCombate() then return end
  local r = { quando = date("%Y-%m-%d %H:%M:%S"), slots = {}, pet = {}, magias = {}, macros = {} }
  r.classe = select(2, UnitClass("player"))
  r.nivel = UnitLevel("player")
  for slot = 1, 72 do
    local tipo, nome, id = acaoNoSlot(slot)
    if tipo then
      if tipo == "item" and C_Item and C_Item.GetItemNameByID then nome = C_Item.GetItemNameByID(id) end
      r.slots[slot] = tipo .. ":" .. tostring(nome or id)
    end
  end
  if GetPetActionInfo then
    for i = 1, 10 do
      local nome = GetPetActionInfo(i)
      if nome then r.pet[i] = tostring(nome) end
    end
  end
  for nome in pairs(magiasConhecidas()) do r.magias[#r.magias + 1] = nome end
  table.sort(r.magias)
  if GetNumMacros and GetMacroInfo then
    local daConta, doPersonagem = GetNumMacros()
    local base = MAX_ACCOUNT_MACROS or 120
    for i = 1, (daConta or 0) do
      local nome, _, corpo = GetMacroInfo(i)
      if nome then r.macros[#r.macros + 1] = { nome = nome, corpo = corpo, de = "conta" } end
    end
    for i = base + 1, base + (doPersonagem or 0) do
      local nome, _, corpo = GetMacroInfo(i)
      if nome then r.macros[#r.macros + 1] = { nome = nome, corpo = corpo, de = "personagem" } end
    end
  end
  UIForeverCharDB.retrato = r
end

---------------------------------------------------------------------------
-- 15. Convite de um clique na janela de LFG (0.8.0, pedido do dono em 2026-12-12)
---------------------------------------------------------------------------
-- "quero um botao de que se aparecer um tanque (ou qq outra classe q eu quiser), eu o
-- convite em 1 click spammado". A janela e a da Blizzard (LFGBrowseFrame, addon
-- Blizzard_GroupFinder_VanillaStyle; o Forever Guide so poe filtros por cima). O botao
-- nativo "Group Invite" chama C_PartyInfo.InviteUnit(leaderName) para o anuncio
-- selecionado de um jogador sozinho (Blizzard_LFGVanilla_Browse.lua,
-- LFGBrowseUtil_GetInviteActionForResult). Este botao faz a mesma chamada, uma por
-- clique do dono, para o primeiro anuncio de jogador sozinho que sirva (lfgRoles,
-- assignedRole e classFilename de C_LFGList.GetSearchResultPlayerInfo). Nada e convidado
-- sem clique. Quem ja foi convidado fica de fora por UIForeverConfig.convite.repetirDepois
-- segundos, para o clique seguinte ir ao proximo.
-- Os dados do LFG viram valor secreto durante a trava de mensagens de chat
-- (SecretInChatMessagingLockdown): nesse caso o botao mostra "n/a" e nao convida.
--
-- Quem serve (0.15.0, dono, 2026-12-24: "adaptavel pela necessidade do momento"):
--   Auto (padrao): os papeis que faltam no grupo para 1 tank, 1 healer e 3 de dano (a conta
--     da propria janela da Blizzard, LFGBROWSE_DUNGEON_NUM_*_EXPECTED), tank antes de healer
--     antes de dano. Os papeis marcados no painel do Forever Guide estreitam a busca quando
--     ainda faltam no grupo; marca que o grupo ja preencheu nao vale. Raide ou anuncio que nao
--     e de dungeon nao tem conta de papeis: vale so o painel, ou qualquer papel sem marca.
--     Grupo cheio nao convida (o convite a mais viraria raide).
--     Numa dungeon, enquanto faltar tank ou healer, o dano espera (0.18.0): e o papel que
--     sobra na lista, e convida-lo antes nunca deixaria o botao refazer a busca.
--   Escolha na mao (clique direito): um papel ou uma classe, ate o proximo login.
-- O Min e o Max de nivel do painel do Forever Guide valem nos dois casos.
--
-- Refazer a busca (0.18.0, dono, 2026-12-25: "quando eu clicasse, ele desse reload e, ja
-- apertando a tecla novamente, fizesse o convite do tanque"): sem ninguem que sirva, o mesmo
-- clique refaz a busca. Cada clique faz uma coisa so, buscar ou convidar. C_LFGList.Search pede
-- clique ou tecla de verdade (HasRestrictions; sem isso o jogo bloqueia), entao nao ha busca por
-- timer nem busca com convite no mesmo clique. Entre duas buscas passam
-- UIForeverConfig.convite.entreBuscas segundos, a mesma espera do Forever Guide.
-- Com o Forever Guide, a busca sai pelo botao dele (idiomas marcados e registro dele).

local convite = { botao = nil, convidados = {}, havia = {}, ultimaBusca = -math.huge, buscando = false }
-- valor da API, rotulo, chave em lfgRoles, quantos uma dungeon pede
local PAPEIS = {
  { "TANK", "Tank", "tank", 1 }, { "HEALER", "Healer", "healer", 1 }, { "DAMAGER", "Damage", "dps", 3 },
}
local CLASSES = {
  { "WARRIOR", "Warrior" }, { "PALADIN", "Paladin" }, { "HUNTER", "Hunter" }, { "ROGUE", "Rogue" },
  { "PRIEST", "Priest" }, { "SHAMAN", "Shaman" }, { "MAGE", "Mage" }, { "WARLOCK", "Warlock" },
  { "DRUID", "Druid" },
}

local function simples(v)
  return not (issecretvalue and issecretvalue(v))
end

local function tabela(v)
  return simples(v) and type(v) == "table"
end

-- a escolha gravada antes da 0.15.0 passa para o Auto uma vez
function convite.escolha()
  local e = UIForeverDB.convite
  if not e or not e.temAuto then
    e = { tipo = "auto", temAuto = true }
    UIForeverDB.convite = e
  end
  return e
end

-- papeis e niveis marcados no painel do Forever Guide (so leitura; sem o addon, nada marcado)
function convite.painel()
  local db = type(ForeverGuideDB) == "table" and ForeverGuideDB.lfg
  local ajustes = type(db) == "table" and db.settings
  local filtro = type(ajustes) == "table" and ajustes.playerFilters
  if type(filtro) ~= "table" then return {}, nil, nil end
  return type(filtro.roles) == "table" and filtro.roles or {}, tonumber(filtro.minLevel), tonumber(filtro.maxLevel)
end

-- quantos ha de cada papel no grupo, e quantas pessoas. Sozinho, o papel do dono so conta
-- se ele marcou um unico papel na janela de LFG
function convite.contagem()
  local n = { TANK = 0, HEALER = 0, DAMAGER = 0 }
  if IsInGroup() then
    local dados = GetGroupMemberCounts()
    for _, p in ipairs(PAPEIS) do
      local q = tabela(dados) and dados[p[1]]
      if simples(q) and type(q) == "number" then n[p[1]] = q end
    end
    return n, GetNumGroupMembers()
  end
  local meus = C_LFGListRoles and C_LFGListRoles.GetRoles and C_LFGListRoles.GetRoles()
  local unico, marcados = nil, 0
  for _, p in ipairs(PAPEIS) do
    if tabela(meus) and simples(meus[p[3]]) and meus[p[3]] == true then
      unico, marcados = p[1], marcados + 1
    end
  end
  if marcados == 1 then n[unico] = 1 end
  return n, 1
end

-- o grupo segue a conta de papeis de dungeon? e quantas pessoas cabem (nil = nao se sabe)
function convite.tipoDeGrupo()
  if IsInRaid() then return false, 40 end
  local anuncio = C_LFGList.GetActiveEntryInfo and C_LFGList.GetActiveEntryInfo()
  if not (tabela(anuncio) and tabela(anuncio.activityIDs)) then return true, 5 end
  local cabem = 0
  for _, id in ipairs(anuncio.activityIDs) do
    local a = C_LFGList.GetActivityInfoTable(id)
    if tabela(a) then
      local maximo = simples(a.maxNumPlayers) and tonumber(a.maxNumPlayers) or 0
      if a.useDungeonRoleExpectations and maximo <= 5 then return true, 5 end
      if maximo > cabem then cabem = maximo end
    end
  end
  return false, cabem > 0 and cabem or nil
end

-- papeis que o botao procura agora, em ordem (linhas de PAPEIS), e se o grupo esta cheio
function convite.procurados()
  local e = convite.escolha()
  if e.tipo == "classe" then return {}, false end
  if e.tipo == "papel" then
    for _, p in ipairs(PAPEIS) do
      if p[1] == e.valor then return { p }, false end
    end
  end
  local n, pessoas = convite.contagem()
  local dungeon, cabem = convite.tipoDeGrupo()
  if cabem and pessoas >= cabem then return {}, true end
  local marcados = convite.painel()
  local faltam, pedidos = {}, {}
  for _, p in ipairs(PAPEIS) do
    if not dungeon or n[p[1]] < p[4] then
      faltam[#faltam + 1] = p
      if marcados[p[1]] == true then pedidos[#pedidos + 1] = p end
    end
  end
  local procura = #pedidos > 0 and pedidos or faltam
  -- o dano e o ultimo de PAPEIS: com tank ou healer na lista, ele sai
  if dungeon and #procura > 1 and procura[#procura][1] == "DAMAGER" then procura[#procura] = nil end
  return procura, false
end

function convite.temPapel(membro, p)
  local papeis = membro.lfgRoles
  if tabela(papeis) then
    local marcado = papeis[p[3]]
    if simples(marcado) and marcado == true then return true end
  end
  local dado = membro.assignedRole
  return simples(dado) and dado == p[1]
end

-- o que o botao procura, por extenso ("Healer", "Tank/Healer", "Priest")
function convite.rotulo(papeis)
  local e = convite.escolha()
  if e.tipo == "classe" then
    for _, c in ipairs(CLASSES) do
      if c[1] == e.valor then return c[2] end
    end
  end
  local nomes = {}
  for _, p in ipairs(papeis) do nomes[#nomes + 1] = p[2] end
  return table.concat(nomes, "/")
end

function convite.rotuloNivel()
  local _, minimo, maximo = convite.painel()
  if not (minimo or maximo) then return "" end
  return " " .. (minimo or "1") .. "-" .. (maximo or "60")
end

-- anuncios de jogador sozinho que servem: { nome, nivel, papel }, na ordem dos papeis
-- procurados e, dentro de cada papel, na ordem da busca
function convite.candidatos(papeis)
  local lista = {}
  if not (C_LFGList and C_LFGList.GetFilteredSearchResults and C_LFGList.GetSearchResultInfo
    and C_LFGList.GetSearchResultPlayerInfo) then return lista end
  local _, ids = C_LFGList.GetFilteredSearchResults()
  if not tabela(ids) then return lista end
  local e = convite.escolha()
  local porClasse = e.tipo == "classe"
  local _, minimo, maximo = convite.painel()
  local agora = GetTime()
  local repetir = (cfg.convite and cfg.convite.repetirDepois) or 60
  local filas = {}
  for i = 1, porClasse and 1 or #papeis do filas[i] = {} end
  for _, id in ipairs(ids) do
    local info = C_LFGList.GetSearchResultInfo(id)
    if tabela(info) then
      local nome, membros, fora, eu = info.leaderName, info.numMembers, info.isDelisted, info.hasSelf
      if simples(nome) and simples(membros) and simples(fora) and simples(eu)
        and type(nome) == "string" and nome ~= "" and membros == 1 and not fora and not eu then
        local membro = C_LFGList.GetSearchResultPlayerInfo(id, 1)
        local quando = convite.convidados[nome]
        if tabela(membro) and (not quando or agora - quando > repetir) then
          local nivel = simples(membro.level) and tonumber(membro.level) or nil
          local serve = not (minimo or maximo)
            or (nivel and nivel >= (minimo or 0) and nivel <= (maximo or 999))
          if serve and porClasse then
            local classe = membro.classFilename
            if simples(classe) and classe == e.valor then
              table.insert(filas[1], { nome = nome, nivel = nivel, papel = convite.rotulo(papeis) })
            end
          elseif serve then
            for i, p in ipairs(papeis) do
              if convite.temPapel(membro, p) then
                table.insert(filas[i], { nome = nome, nivel = nivel, papel = p[2] })
                break
              end
            end
          end
        end
      end
    end
  end
  for _, fila in ipairs(filas) do
    for _, c in ipairs(fila) do lista[#lista + 1] = c end
  end
  return lista
end

-- toca quando aparece um papel que nao havia na lista. No Auto, so com grupo ou anuncio: sem
-- isso o dono esta so olhando a lista, e qualquer pessoa serviria
function convite.avisar(lista)
  local ha, novo = {}, false
  for _, c in ipairs(lista) do
    if not convite.havia[c.papel] then novo = true end
    ha[c.papel] = true
  end
  convite.havia = ha
  if not (novo and cfg.convite.som and PlaySound) then return end
  if convite.escolha().tipo == "auto" and not IsInGroup()
    and not (C_LFGList.HasActiveEntryInfo and C_LFGList.HasActiveEntryInfo()) then return end
  pcall(PlaySound, (SOUNDKIT and SOUNDKIT.READY_CHECK) or 8960)
end

-- categoria escolhida na janela (0 ou nil = nenhuma: a Blizzard tambem nao busca)
function convite.categoria()
  local menu = LFGBrowseFrame and LFGBrowseFrame.CategoryDropdown
  local id = menu and menu.GetValue and menu:GetValue()
  return type(id) == "number" and id > 0 and id or nil
end

-- segundos ate poder buscar de novo
function convite.esperar()
  local entre = (cfg.convite and cfg.convite.entreBuscas) or 5
  return math.max(0, math.ceil(entre - (GetTime() - convite.ultimaBusca)))
end

-- a resposta costuma vir em meio segundo; sem resposta, o botao se solta em 10 s
function convite.emBusca()
  return convite.buscando and GetTime() - convite.ultimaBusca < 10
end

-- o que o botao mostra sem ninguem para convidar, e se o clique refaz a busca
function convite.semNinguem(quem)
  if not convite.categoria() then return "Pick a category first", false end
  if emCombate() then return "No " .. quem .. " (in combat)", false end
  local falta = convite.esperar()
  if falta > 0 then return "No " .. quem .. ", wait " .. falta .. "s", false end
  return "Refresh: no " .. quem, true
end

-- uma busca, so dentro do clique (ou tecla) do dono. O gancho em C_LFGList.Search anota a hora
function convite.buscar()
  local id = convite.categoria()
  if not id or emCombate() or convite.emBusca() or convite.esperar() > 0 then return end
  local antes = convite.ultimaBusca
  local guia = _G.ForeverGuideLFGRefreshButton
  if guia and guia:IsVisible() and guia:IsEnabled() then pcall(guia.Click, guia) end
  if convite.ultimaBusca ~= antes then return end
  -- sem o Forever Guide: os mesmos argumentos do LFGBrowse_DoSearch, sem escrever na janela da Blizzard
  local atividades = {}
  for i, a in ipairs(LFGBrowseFrame.ActivityDropdown.selectedValues) do atividades[i] = a end
  if #atividades == 0 then atividades = LFGUtil_GetFilteredActivities(id) end
  C_LFGList.Search(id, 0, 0, nil, false, nil, atividades)
end

function convite.dica(b)
  local e = convite.escolha()
  GameTooltip:SetOwner(b, "ANCHOR_TOP")
  GameTooltip:AddLine(b.proximo and ("Invite " .. b.proximo) or b:GetText())
  local ok, papeis, cheio = pcall(convite.procurados)
  if ok then
    local quem = cheio and "nobody, the group is full" or convite.rotulo(papeis)
    GameTooltip:AddLine((e.tipo == "auto" and "Auto, looking for: " or "Your choice: ") .. quem .. convite.rotuloNivel(), 1, 0.82, 0)
  end
  GameTooltip:AddLine("Left click: invites the player shown; with nobody, refreshes the list.", 1, 1, 1)
  GameTooltip:AddLine("Right click: Auto, a role or a class.", 1, 1, 1)
  GameTooltip:Show()
end

function convite.atualizar()
  local b = convite.botao
  if not (b and b:IsVisible()) then return end
  b.proximo, b.papel, b.refaz = nil, nil, false
  if convite.emBusca() then
    b:SetText("Searching...")
    return
  end
  local ok, papeis, cheio, lista = pcall(function()
    local p, c = convite.procurados()
    return p, c, c and {} or convite.candidatos(p)
  end)
  if not ok then
    b:SetText("Invite: n/a")
    return
  end
  if IsInGroup() and not (UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")) then
    convite.havia = {}
    b:SetText("Not the group leader")
    return
  end
  convite.avisar(lista)
  if cheio then
    b:SetText("Group full")
  elseif #lista == 0 then
    local texto
    texto, b.refaz = convite.semNinguem(convite.rotulo(papeis) .. convite.rotuloNivel())
    b:SetText(texto)
    if b.refaz and b:GetTextWidth() > b:GetWidth() - 12 then b:SetText("Refresh the list") end
  else
    local p = lista[1]
    b.proximo, b.papel = p.nome, p.papel
    local resto = (p.nivel and (" " .. p.nivel) or "") .. (#lista > 1 and (" +" .. (#lista - 1)) or "")
    b:SetText(p.papel .. ": " .. p.nome .. resto)
    -- nome comprido: fica o primeiro nome (o inteiro aparece na dica do mouse)
    if b:GetTextWidth() > b:GetWidth() - 12 then
      b:SetText(p.papel .. ": " .. (string.match(p.nome, "^%S+") or p.nome) .. resto)
    end
  end
  if GameTooltip:IsOwned(b) then convite.dica(b) end
end

function convite.definir(tipo, valor)
  local e = convite.escolha()
  e.tipo, e.valor = tipo, valor
  convite.havia = {}
  convite.atualizar()
end

function convite.menu(dono)
  local function opcao(raiz, rotulo, tipo, valor)
    raiz:CreateRadio(rotulo, function()
      local e = convite.escolha()
      return e.tipo == tipo and e.valor == valor
    end, function() convite.definir(tipo, valor) end)
  end
  local ok = MenuUtil and MenuUtil.CreateContextMenu and pcall(MenuUtil.CreateContextMenu, dono, function(_, raiz)
    raiz:CreateTitle("Invite who?")
    opcao(raiz, "Auto (what the group needs)", "auto", nil)
    raiz:CreateDivider()
    for _, p in ipairs(PAPEIS) do opcao(raiz, p[2], "papel", p[1]) end
    raiz:CreateDivider()
    for _, c in ipairs(CLASSES) do opcao(raiz, c[2], "classe", c[1]) end
  end)
  if ok then return end
  -- reserva, se o menu da Blizzard faltar: o clique direito gira entre o Auto e os tres papeis
  local e = convite.escolha()
  local proximo = 1
  for i, p in ipairs(PAPEIS) do
    if e.tipo == "papel" and p[1] == e.valor then proximo = i + 1 end
  end
  if PAPEIS[proximo] then convite.definir("papel", PAPEIS[proximo][1]) else convite.definir("auto") end
end

-- um clique (ou tecla), uma acao: convidar quem o botao mostra ou, sem ninguem, refazer a busca
function convite.apertar()
  local b = convite.botao
  convite.atualizar() -- recalcula na hora do clique
  local nome, papel = b.proximo, b.papel
  if nome then
    convite.convidados[nome] = GetTime()
    local ok, erro = pcall(C_PartyInfo.InviteUnit, nome)
    registrar("convite: " .. papel .. (ok and " enviado" or (" erro " .. tostring(erro))))
  elseif b.refaz then
    local ok, erro = pcall(convite.buscar)
    if not ok then registrar("convite: erro na busca: " .. tostring(erro)) end
  end
  convite.atualizar()
end

-- tecla do menu do jogo (Bindings.xml): so com a janela de LFG aberta
function UIForever_Convite()
  local b = convite.botao
  if b and b:IsVisible() then
    convite.apertar()
  elseif UIErrorsFrame then
    UIErrorsFrame:AddMessage("Open the Group Finder first", 1, 0.82, 0)
  end
end

local function instalarConvite()
  if convite.botao or not UIForeverDB or not (cfg.convite and cfg.convite.ligado) then return end
  local quadro = _G.LFGBrowseFrame
  if not quadro then return end
  local b = CreateFrame("Button", "UIForeverConviteBotao", quadro, "UIPanelButtonTemplate")
  local ancora = quadro.GroupInviteButton
  if ancora then
    b:SetPoint("RIGHT", ancora, "LEFT", -6, 0)
    b:SetSize(cfg.convite.largura or 180, ancora:GetHeight() or 22)
  else
    b:SetPoint("BOTTOM", quadro, "BOTTOM", 0, 8)
    b:SetSize(cfg.convite.largura or 180, 22)
  end
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  b:SetScript("OnClick", function(self, botao)
    if botao == "RightButton" then convite.menu(self) else convite.apertar() end
  end)
  -- toda busca conta (a do botao da Blizzard e a do Forever Guide tambem)
  hooksecurefunc(C_LFGList, "Search", function()
    convite.ultimaBusca, convite.buscando = GetTime(), true
  end)
  pcall(b.RegisterEvent, b, "LFG_LIST_SEARCH_RESULTS_RECEIVED")
  pcall(b.RegisterEvent, b, "LFG_LIST_SEARCH_FAILED")
  b:SetScript("OnEvent", function(_, evento, motivo)
    convite.buscando = false
    if evento == "LFG_LIST_SEARCH_FAILED" then
      convite.ultimaBusca = GetTime() -- recusada: espera de novo antes da proxima
      registrar("convite: busca recusada: " .. (simples(motivo) and tostring(motivo) or "secreto"))
    end
    convite.atualizar()
  end)
  b:SetScript("OnEnter", convite.dica)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b:SetScript("OnShow", convite.atualizar)
  local espera = 0
  b:SetScript("OnUpdate", function(_, passou)
    espera = espera + passou
    if espera < 0.5 then return end
    espera = 0
    convite.atualizar()
  end)
  local S = E and E.GetModule and E:GetModule("Skins", true)
  if S and S.HandleButton then pcall(S.HandleButton, S, b) end
  convite.botao = b
  registrar("convite: botao criado" .. (ancora and "" or " (sem a ancora do Group Invite)"))
  convite.atualizar()
end

---------------------------------------------------------------------------
-- 16. Placas de nome de gente amiga so onde o dono quer (pedido do dono em 2026-12-12)
---------------------------------------------------------------------------
-- Em cidade e no mundo aberto as placas de jogadores e NPCs amigos viram dezenas
-- de barras de vida sobre a tela; em dungeon o dono gosta delas. Este bloco liga
-- os dois CVars (nameplateShowFriendlyPlayers e nameplateShowFriendlyNpcs) quando
-- o tipo de instancia esta em cfg.placasAmigas.ondeMostrar e desliga fora dela.
-- As condicoes de ambiente do ElvUI nao servem: usam nameplateShowFriends, que
-- nao existe na lista de CVars do Forever. Mudar CVar de placa em combate e
-- recusado, entao fica pendente para o PLAYER_REGEN_ENABLED.
local placasPendentes = false

local function aplicarPlacasAmigas()
  local c = cfg.placasAmigas
  if not (c and c.ligado) then return end
  if emCombate() then placasPendentes = true; return end
  placasPendentes = false
  local _, tipo = IsInInstance()
  local mostrar = (tipo and c.ondeMostrar and c.ondeMostrar[tipo]) and "1" or "0"
  local gravar = (C_CVar and C_CVar.SetCVar) or SetCVar
  if not gravar then return end
  local mudou = {}
  for _, nome in ipairs({ "nameplateShowFriendlyPlayers", "nameplateShowFriendlyNpcs" }) do
    if lerCVar(nome) ~= mostrar then
      pcall(gravar, nome, mostrar)
      mudou[#mudou + 1] = nome
    end
  end
  if #mudou > 0 then
    registrar("placas amigas " .. (mostrar == "1" and "ligadas" or "desligadas") .. " (instancia: " .. tostring(tipo) .. ")")
  end
end

---------------------------------------------------------------------------
-- 17. Nome dourado nos NPCs elite (pedido do dono em 2026-12-12)
---------------------------------------------------------------------------
-- O dono engajava elites sem perceber. Tag [uifelite] do ElvUI: devolve o codigo de cor
-- dourada (cfg.eliteNome.cor) quando o NPC e elite, raro elite ou chefe do mundo, e nada
-- no resto. Colocada depois de [reactioncolor] no formato do nome da placa, ela repinta so o
-- texto do nome; a barra nao muda, e neutro (amarelo) e hostil (vermelho) seguem como eram.
-- A [classificationcolor] do proprio ElvUI nao serve: pinta de laranja e de vermelho.
local function registrarTagElite()
  local c = cfg.eliteNome
  if not (c and c.ligado) then return end
  if not (E and type(E.AddTag) == "function") then
    registrar("tag do elite: E:AddTag indisponivel")
    return
  end
  local codigo = "|cFF" .. tostring(c.cor or "FF9F1C")
  -- a tag roda num ambiente proprio do oUF: guarda a funcao como valor, sem depender de global
  local classificacao = UnitClassification
  E:AddTag("uifelite", "UNIT_CLASSIFICATION_CHANGED", function(unit)
    local cls = classificacao(unit)
    if cls == "elite" or cls == "rareelite" or cls == "worldboss" then
      return codigo
    end
  end)
  registrar("tag do elite registrada")
end

---------------------------------------------------------------------------
-- 18. Medidor de dano nativo em duas janelas (0.13.0, pedido do dono em 2026-12-13)
---------------------------------------------------------------------------
-- "Configurar duas barras da Blizzard de DPS, uma do lado da outra", no lugar do Skada: a da
-- esquerda no segmento Current (a luta) e a da direita no Overall (ate o reset), as duas em DPS,
-- que no formato Compact do Edit Mode escreve "DPS (dano total)".
-- O addon nunca chama os metodos do medidor nem escreve nas janelas dele: um campo escrito por
-- addon contamina o codigo da Blizzard, que em combate trabalha com valores secretos e daria
-- erro. Em vez disso, no logout (ou no /reload), uma vez por personagem e por `versao`, grava o
-- que o proprio jogo guarda: tipo e segmento de cada janela (DamageMeterPerCharacterSettings) e o
-- lugar e o tamanho da segunda (o cache de posicao de quadros do motor, pelo nome do quadro). No
-- carregamento seguinte a Blizzard monta as duas sozinha. A cada login so se acerta a posicao do
-- medidor, pela SetPoint do motor, que nao escreve campo nenhum.
local medidorPendente = false
local medidorPronto = false

local function lugarEditMode(dm)
  local info = dm.systemInfo and dm.systemInfo.anchorInfo
  if type(info) ~= "table" then return nil end
  return string.format("%s %s %.0f %.0f", tostring(info.point), tostring(info.relativePoint), info.offsetX or 0, info.offsetY or 0)
end

-- O dono moveu o medidor pelo Edit Mode desde a primeira vez? Entao vale o lugar dele.
local function medidorMovido(dm)
  local lugar = lugarEditMode(dm)
  if not lugar then return false end
  if not UIForeverCharDB.medidorEditMode then UIForeverCharDB.medidorEditMode = lugar end
  return UIForeverCharDB.medidorEditMode ~= lugar
end

local function posicionarMedidor()
  local c = cfg.medidor
  local dm = _G.DamageMeter
  if not (c and c.ligado and c.ponto and dm) then return end
  if EditModeManagerFrame and EditModeManagerFrame:IsShown() then return end
  if emCombate() then medidorPendente = true; return end
  medidorPendente = false
  if medidorMovido(dm) then return end
  -- as versoes Base sao as do motor; as outras, do Edit Mode, escrevem campos no quadro
  local soltar, prender = dm.ClearAllPointsBase or dm.ClearAllPoints, dm.SetPointBase or dm.SetPoint
  soltar(dm)
  prender(dm, c.ponto[1], UIParent, c.ponto[2], c.ponto[3], c.ponto[4])
end

-- A segunda janela a esquerda do medidor, do tamanho dele, com a posicao entregue ao motor.
local function colocarSegunda(w, dm)
  local esquerda, topo, teto = dm:GetLeft(), dm:GetTop(), UIParent:GetTop()
  if segredo(esquerda) or segredo(topo) or not (esquerda and topo and teto) then return false end
  w:SetMovable(true)
  w:ClearAllPoints()
  w:SetSize(dm:GetSize())
  w:SetPoint("TOPRIGHT", UIParent, "TOPLEFT", esquerda - (cfg.medidor.espaco or 2), topo - teto)
  w:SetUserPlaced(true)
  return true
end

-- No logout: as preferencias que a Blizzard le no proximo carregamento.
local function gravarMedidor()
  local c = cfg.medidor
  local dm = _G.DamageMeter
  if not (c and c.ligado and dm) or (UIForeverCharDB.medidor or 0) >= (c.versao or 1) then return end
  local salvo = _G.DamageMeterPerCharacterSettings
  local lista = type(salvo) == "table" and salvo.windowDataList
  local tipos, sessoes = Enum.DamageMeterType, Enum.DamageMeterSessionType
  if type(lista) ~= "table" or not (tipos and sessoes) then
    registrar("medidor: preferencias da Blizzard indisponiveis; fica para o proximo logout")
    return
  end
  for i, j in ipairs(c.janelas) do
    if type(lista[i]) ~= "table" then lista[i] = {} end
    lista[i].damageMeterType = tipos[j.tipo]
    lista[i].sessionType = sessoes[j.sessao]
    lista[i].shown = true
    lista[i].minimized = false
  end
  UIForeverCharDB.medidor = c.versao or 1
  if c.janelas[2] then
    -- sem a janela de verdade, um quadro vazio com o nome dela leva a posicao ao cache
    local w = _G.DamageMeterSessionWindow2 or CreateFrame("Frame", "DamageMeterSessionWindow2", dm)
    colocarSegunda(w, dm)
  end
  registrar("medidor: duas janelas nativas gravadas para o proximo carregamento")
end

local function prepararMedidor()
  local c = cfg.medidor
  local dm = _G.DamageMeter
  if not (c and c.ligado) or medidorPronto then return end
  if not dm then registrar("medidor: DamageMeter nao existe neste cliente"); return end
  medidorPronto = true
  posicionarMedidor()
  if type(dm.ApplySystemAnchor) == "function" then
    hooksecurefunc(dm, "ApplySystemAnchor", function() pcall(posicionarMedidor) end)
  end
  if (UIForeverCharDB.medidor or 0) < (c.versao or 1) then
    for _, nome in ipairs(c.desligar or {}) do
      if C_AddOns and C_AddOns.DisableAddOn then pcall(C_AddOns.DisableAddOn, nome, UnitGUID("player")) end
    end
    registrar("medidor: falta um /reload para as duas janelas")
    msg("damage meter: type /reload once more to get the two Blizzard windows.")
    return
  end
  local w = _G.DamageMeterSessionWindow2
  local como = "ausente (fechada pelo dono?)"
  if w then
    como = "no lugar guardado pelo jogo"
    if not w:IsUserPlaced() and not emCombate() then
      como = colocarSegunda(w, dm) and "posta pelo UIForever" or "sem lugar"
    end
  end
  registrar("medidor: segunda janela " .. como)
end

-- /uif meter (0.14.0, dono, 2026-12-18: "quero que as barras de dps fiquem com o exato msm
-- enquadramento do hexum"). Trocar o layout do Edit Mode muda o lugar do medidor, e o
-- medidorMovido passava a tratar a troca como se o dono tivesse arrastado a janela: o UIForever
-- parava de por a principal no canto. O comando torna o lugar do Edit Mode de agora a nova
-- referencia, devolve a principal ao cfg.medidor.ponto e encosta a segunda a esquerda dela, do
-- mesmo tamanho (o tamanho vem do layout do Edit Mode). O motor guarda a segunda no logout.
-- Mesmas regras da secao: so SetPoint e SetSize do motor, fora de combate e fora do Edit Mode.
function UIForever_RefazerMedidor()
  local c = cfg.medidor
  local dm = _G.DamageMeter
  if not (c and c.ligado and c.ponto and dm) then msg("damage meter: off in the config or missing in this client"); return end
  if emCombate() then msg("in combat, try again out of combat"); return end
  if EditModeManagerFrame and EditModeManagerFrame:IsShown() then msg("close Edit Mode first, then type /uif meter again"); return end
  local lugar = lugarEditMode(dm)
  if not lugar then msg("damage meter: Edit Mode position not ready, try again in a moment"); return end
  UIForeverCharDB.medidorEditMode = lugar
  posicionarMedidor()
  -- a segunda le a posicao da principal, que o motor so recalcula depois do SetPoint
  depois(0.2, function()
    local w = _G.DamageMeterSessionWindow2
    local como
    if not w then
      como = "one window (the second one is closed)"
    elseif emCombate() then
      como = "main window placed; second one waits (combat), type /uif meter again"
    elseif colocarSegunda(w, dm) then
      como = "two windows side by side"
    else
      como = "main window placed; second one could not be read"
    end
    msg("damage meter: " .. como .. ".")
    registrar("medidor (/uif meter): referencia " .. lugar .. "; " .. como)
  end)
end

---------------------------------------------------------------------------
-- 19. Barras de ataque nativas do cacador: tiro com o trecho de ficar parado e melee (0.13.0)
---------------------------------------------------------------------------
-- Pedido do dono em 2026-12-13: usar a barra verde (SwingTimerRangedFrame, a nativa, pintada pelo
-- ElvUI), com um trecho vermelho no fim que diz quando parar de andar, e embaixo dela uma de
-- melee weaving do mesmo tamanho, com ideia semelhante. Substitui a barra do YaHT (0.11.0).
--   tiro: o trecho e o wind-up do Auto Shot (0,5 s na velocidade base da arma; a haste divide o
--     tempo) mais a latencia, porque o servidor so ve a parada depois dela;
--   melee: o trecho e o tempo de atravessar a zona morta (6,67 jardas na velocidade de corrida)
--     mais a latencia: entrando no comeco dele, o dono chega junto com o golpe.
-- Fonte dos dois tempos: comum\fontes\builds\forever-hunter-wiki-melee-weaving.md.
-- O trecho fica apagado ate a hora e aceso quando a barra chega nele, ou quando o ataque ja esta
-- pronto e esperando. So le swingDuration e swingEndTime do quadro nativo (vem do PLAYER_SWING,
-- que nao e secreto) e desenha texturas proprias por cima.
local ataquePendente = false
local ataquePronto = false
local ataqueTentativas = 0
local velocidadeArma = {} -- itemID -> velocidade base
local proximaLeitura = 0

local function numeroLegivel(v)
  return not segredo(v) and type(v) == "number"
end

local function latencia()
  local c = cfg.barrasAtaque
  if not c.somarLatencia or not GetNetStats then return 0 end
  local ok, _, _, _, mundo = pcall(GetNetStats)
  if not ok or not numeroLegivel(mundo) then return 0 end
  return math.min(mundo / 1000, c.latenciaMax or 0.3)
end

-- Velocidade da arma de distancia sem haste, lida do tooltip dela (uma vez por arma).
local function velocidadeBase()
  local id = GetInventoryItemID and GetInventoryItemID("player", 18)
  if not numeroLegivel(id) then return nil end
  if velocidadeArma[id] then return velocidadeArma[id] end
  if GetTime() < proximaLeitura or not (C_TooltipInfo and C_TooltipInfo.GetInventoryItem) then return nil end
  proximaLeitura = GetTime() + 5
  local ok, dado = pcall(C_TooltipInfo.GetInventoryItem, "player", 18)
  if not ok or segredo(dado) or type(dado) ~= "table" or type(dado.lines) ~= "table" then return nil end
  local padrao = (SPEED or "Speed") .. "%s+(%d+[%.,]%d+)"
  for _, linha in ipairs(dado.lines) do
    local texto = linha.rightText
    local achado = not segredo(texto) and type(texto) == "string" and string.match(texto, padrao)
    local v = achado and tonumber((string.gsub(achado, ",", ".")))
    if v and v > 0.5 then
      velocidadeArma[id] = v
      registrar(string.format("barras de ataque: arma de %.2f s", v))
      return v
    end
  end
  return nil
end

local function trechoDoTiro(duracao)
  local c = cfg.barrasAtaque
  local base = velocidadeBase()
  local parado = c.parado or 0.5
  if base then parado = math.min(parado * duracao / base, parado * 1.5) end
  return parado + latencia()
end

local function trechoDoMelee()
  local c = cfg.barrasAtaque
  local corrida = 7
  if GetUnitSpeed then
    local ok, _, v = pcall(GetUnitSpeed, "player")
    if ok and numeroLegivel(v) and v >= 5 and v <= 14 then corrida = v end
  end
  return (c.zonaMorta or 6.67) / corrida + latencia()
end

local function desenharTrecho(d)
  local largura = d.barra:GetWidth()
  if not numeroLegivel(largura) or largura <= 0 then return end
  local dur, fim, agora = d.quadro.swingDuration, d.quadro.swingEndTime, GetTime()
  local correndo = numeroLegivel(dur) and numeroLegivel(fim) and dur > 0 and fim > agora
  if correndo and d.fim ~= fim then
    d.fim = fim
    d.parte = math.min(d.calcular(dur) / dur, 0.9)
  elseif not d.parte then
    d.parte = math.min(d.calcular(3) / 3, 0.9)
  end
  local trecho = largura * d.parte
  if d.trecho ~= trecho then
    d.trecho = trecho
    d.apagado:SetWidth(trecho)
  end
  local aceso = trecho
  if correndo then aceso = (1 - (fim - agora) / dur) * largura - (largura - trecho) end
  if aceso > 0.5 then
    d.aceso:SetWidth(math.min(aceso, trecho))
    d.aceso:Show()
  else
    d.aceso:Hide()
  end
end

local function criarTrecho(quadro, cor, calcular)
  local barra = quadro.StatusBar
  if not barra then return end
  local d = CreateFrame("Frame", nil, barra)
  d:SetAllPoints(barra)
  d.quadro, d.barra, d.calcular = quadro, barra, calcular
  local camada, nivel = "ARTWORK", 0
  local cheio = barra:GetStatusBarTexture()
  if cheio and cheio.GetDrawLayer then camada, nivel = cheio:GetDrawLayer() end
  d.apagado = barra:CreateTexture(nil, "BACKGROUND", nil, 7) -- por baixo do verde
  d.apagado:SetColorTexture(cor[1], cor[2], cor[3], 0.45)
  d.apagado:SetPoint("TOPRIGHT")
  d.apagado:SetPoint("BOTTOMRIGHT")
  d.aceso = barra:CreateTexture(nil, camada, nil, math.min((nivel or 0) + 1, 7)) -- por cima do verde
  d.aceso:SetColorTexture(cor[1], cor[2], cor[3], 1)
  d.aceso:SetPoint("TOPLEFT", d.apagado, "TOPLEFT")
  d.aceso:SetPoint("BOTTOMLEFT", d.apagado, "BOTTOMLEFT")
  d.aceso:Hide()
  d:SetScript("OnUpdate", desenharTrecho)
end

-- A barra de melee com o tamanho e a escala da de tiro, colada embaixo dela.
local function posicionarMelee()
  local tiro, melee = _G.SwingTimerRangedFrame, _G.SwingTimerMainHandFrame
  if not (tiro and melee) then return end
  if EditModeManagerFrame and EditModeManagerFrame:IsShown() then return end
  if emCombate() then ataquePendente = true; return end
  ataquePendente = false
  -- na posicao padrao do Edit Mode, o gerenciador de quadros de baixo a empilharia de novo
  if melee.GetManagedFrameContainer and melee.BreakFromFrameManager and not melee.ignoreFramePositionManager then
    local okC, cont = pcall(melee.GetManagedFrameContainer, melee)
    if okC and cont then pcall(melee.BreakFromFrameManager, melee) end
  end
  local soltar = melee.ClearAllPointsBase or melee.ClearAllPoints
  local prender = melee.SetPointBase or melee.SetPoint
  local escalar = melee.SetScaleBase or melee.SetScale
  escalar(melee, tiro:GetScale())
  melee:SetSize(tiro:GetSize())
  soltar(melee)
  prender(melee, "TOP", tiro, "BOTTOM", 0, -(cfg.barrasAtaque.folga or 0))
end

-- A barra do Auto Shot e a linha de melee do YaHT saem da tela; a roda de tracking dele fica.
local function esconderYaHT()
  if not _G.YaHTMainFrame then return false end
  local oculto = CreateFrame("Frame")
  oculto:Hide()
  for _, nome in ipairs({ "YaHTMainFrame", "YaHTMeleeFrame", "YaHTCastLine" }) do
    if _G[nome] then _G[nome]:SetParent(oculto) end
  end
  local perfil = type(_G.YaHT) == "table" and _G.YaHT.db and _G.YaHT.db.profile
  if perfil then perfil.multicast, perfil.melee = false, false end
  return true
end

local function esconderYaHTComCalma()
  ataqueTentativas = ataqueTentativas + 1
  local ok, feito = pcall(esconderYaHT)
  if ok and not feito and ataqueTentativas < 4 then depois(3, esconderYaHTComCalma) end
end

local function prepararBarrasAtaque()
  local c = cfg.barrasAtaque
  local _, classe = UnitClass("player")
  if ataquePronto or not (c and c.ligado) or classe ~= "HUNTER" then return end
  local tiro, melee = _G.SwingTimerRangedFrame, _G.SwingTimerMainHandFrame
  if not (tiro and melee) then registrar("barras de ataque: Swing Timer nativo ausente"); return end
  ataquePronto = true
  velocidadeBase()
  criarTrecho(tiro, c.corTiro, trechoDoTiro)
  criarTrecho(melee, c.corMelee, trechoDoMelee)
  local function refazer() pcall(posicionarMelee) end
  for _, nome in ipairs({ "ApplySystemAnchor", "UpdateSystemSettingScale", "UpdateSystemSettingWidth", "UpdateSystemSettingHeight" }) do
    if type(melee[nome]) == "function" then hooksecurefunc(melee, nome, refazer) end
    if type(tiro[nome]) == "function" then hooksecurefunc(tiro, nome, refazer) end
  end
  posicionarMelee()
  if c.esconderYaHT then esconderYaHTComCalma() end
  registrar("barras de ataque: trechos criados na de tiro e na de melee")
end

---------------------------------------------------------------------------
-- 20. Rajada do Windfury, so no xama (0.20.0, desenho aprovado pelo dono em 2026-12-26)
---------------------------------------------------------------------------
-- Pedido do dono (2026-12-25): os golpes do Windfury caem quase juntos e os numeros se atropelam em
-- cima do bicho, sem dizer de onde vieram. A coluna da 0.19.0 foi reprovada; o desenho novo saiu de
-- uma mesa de dois modelos, e o dono aprovou a animacao em tamanho real. Em cima da placa do alvo
-- (sem placa na tela: acima do meio da tela):
--   andar do golpe: todo golpe branco do dono, branco, com ou sem proc;
--   andares da rajada: a cada proc, um selo (o icone da origem com filete da cor) e os golpes extras
--     dele: os dois do Windfury da arma em dourado, um de cada lado do selo; o do totem em azul-gelo,
--     a direita. Critico maior, com carimbo e um clarao que some. Dois procs seguidos ficam em
--     andares diferentes e nada troca de lugar. A rajada inteira (e o golpe que a abriu) sai junta.
-- Quem diz se o golpe e do dono e se e extra e o BattleText Forever: o UIForever ouve o ShowUnitHit
-- dele (campo extraOf; issues 27 e 79 do BattleText), que em grupo casa os golpes pelas linhas do
-- combat log. Por isso, no xama, o BattleText esconde os golpes brancos dele (outSwings) e mostra o
-- resto (magias, curas, dano recebido) com a fonte da UI; nos outros personagens ele fica desligado
-- e devolve sozinho os numeros do jogo que tinha escondido (ApplyBlizzardText com enabled = false).
-- O proc vem com o nome no SPELL_UPDATE_COOLDOWN (ids medidos pelo ShamanPower), no quadro do golpe;
-- os numeros caem depois: o golpe branco em 0,2 a 1,5 s, os extras 0,2 a 0,9 s atras dele.
-- Valor secreto: vai do BattleText direto para o SetFormattedText; nada soma, compara, mede ou guarda.
-- Posicoes so de pontos fixos (o texto encosta pela direita, pela esquerda ou pelo centro).
-- Se o BattleText parar de avisar os golpes (versao nova com outro nome), ele volta a mostra-los.
local vento = {
  -- ids dos golpes extras (ShamanPower_WindfuryProc 3.0.9.24)
  ids = {
    [439440] = "arma", [439441] = "arma", [8233] = "arma", [8236] = "arma", [10484] = "arma", [16361] = "arma", [16363] = "arma",
    [8516] = "totem", [10608] = "totem", [10610] = "totem",
    -- encantar a arma e por o totem no chao nao sao golpe
    [8232] = false, [8235] = false, [10486] = false, [16362] = false, [8512] = false, [10613] = false, [10614] = false,
  },
  repete = { arma = 1, totem = 0.05 }, -- o mesmo proc pode ser avisado duas vezes (a arma tem 1,5 s de recarga)
  extras = { arma = 2, totem = 1 },
  falha = { MISS = true, DODGE = true, PARRY = true, BLOCK = true, ABSORB = true, RESIST = true, EVADE = true, IMMUNE = true, DEFLECT = true },
  midia = "Interface\\AddOns\\UIForever\\Media\\",
  aviso = {},    -- hora do ultimo proc de cada tipo
  andares = {},  -- os andares da rajada, de baixo para cima: { quadro, selo, casa = { esq, dir }, r }
  erros = 0, balancos = 0, ouvidos = 0,
  lados = { esq = -1, dir = 1 }, -- o sinal de cada lado do selo
  eventos = { "SPELL_UPDATE_COOLDOWN", "PLAYER_SWING", "PLAYER_TARGET_CHANGED", "NAME_PLATE_UNIT_REMOVED", "PLAYER_REGEN_DISABLED", "PLAYER_REGEN_ENABLED" },
}

function vento.anotar(texto)
  local meu = UIForeverCharDB.windfury
  if not meu then return end
  local d = meu.diario or {}
  meu.diario = d
  d[#d + 1] = string.format("%.2f %s", GetTime(), texto)
  while #d > 160 do table.remove(d, 1) end
end

-- arma, totem ou nil; rank que a lista nao tenha entra pelo nome da magia
function vento.tipoDoProc(id)
  local tipo = vento.ids[id]
  if tipo == nil then
    tipo = false
    local ok, nome = pcall(nomeDaMagia, id)
    if ok and not segredo(nome) and type(nome) == "string" then
      if nome == nomeDaMagia(8232) then tipo = "arma" elseif nome == nomeDaMagia(8512) then tipo = "totem" end
    end
    vento.ids[id] = tipo
  end
  return tipo or nil
end

function vento.lim(x)
  if x < 0 then return 0 elseif x > 1 then return 1 end
  return x
end

function vento.mix(a, b, k)
  return a + (b - a) * k
end

-- desacelera no fim (o "ease out" das animacoes)
function vento.solta(x)
  x = vento.lim(x)
  return 1 - (1 - x) ^ 3
end

-- um pixel da tela em unidades da UI (o desenho foi medido em pixels da tela do dono, 2560x1440)
function vento.medir()
  local alto = 1440
  if GetPhysicalScreenSize then
    local _, h = GetPhysicalScreenSize()
    if numeroLegivel(h) and h > 0 then alto = h end
  end
  local ui = UIParent:GetHeight()
  vento.px = (numeroLegivel(ui) and ui > 0) and ui / alto or 0.75
end

function vento.acharFonte()
  local lsm = LibStub and LibStub("LibSharedMedia-3.0", true)
  local ok, caminho = false, nil
  if lsm then ok, caminho = pcall(lsm.Fetch, lsm, "font", cfg.windfury.fonte, true) end
  vento.fonte = (ok and type(caminho) == "string" and caminho ~= "" and caminho)
    or (E and E.media and E.media.normFont) or STANDARD_TEXT_FONT
end

-- O BattleText e o resto do texto de combate, so no xama. Roda quando o UIForever carrega (depois do
-- BattleText, que le as opcoes ao carregar e so aplica no login); se a classe ainda nao vier, roda ao
-- entrar no mundo e manda o BattleText reaplicar.
function vento.battletext(reaplicar)
  local bt = _G.BattleTextForever
  if type(bt) ~= "table" or type(bt.db) ~= "table" then return end
  local _, classe = UnitClass("player")
  if not classe then return end
  vento.btFeito = true
  local c, db = cfg.windfury, bt.db
  if classe ~= "SHAMAN" or not (c and c.ligado and c.battletext ~= false) then
    db.enabled = false
  else
    db.enabled = true
    -- uma vez por personagem: o que o dono mudar depois no /btf fica
    if (UIForeverCharDB.battletext or 0) < 1 then
      db.font, db.critFont = c.fonte, ""
      db.outline, db.critOutline = "THICKOUTLINE", "THICKOUTLINE"
      db.hideBlizzard = true    -- os numeros do jogo saem (todos juntos: o jogo nao separa)
      db.friendPlates = false   -- as placas de aliados sao do UIForever (secao 7)
      db.splitExtra = true      -- se ele mostrar os golpes de novo, um por linha
      db.loginMessage, db.shareReminder = false, false
      UIForeverCharDB.battletext = 1
      registrar("battletext: opcoes do xama aplicadas")
    end
    UIForeverCharDB.windfury = UIForeverCharDB.windfury or {}
    vento.ligado = not UIForeverCharDB.windfury.desligado
    if not vento.gancho and type(bt.ShowUnitHit) == "function" and hooksecurefunc then
      hooksecurefunc(bt, "ShowUnitHit", vento.ouvir)
      vento.gancho = true
    end
    vento.ajustarBT()
  end
  if reaplicar and bt.built and type(bt.ApplySettings) == "function" then pcall(bt.ApplySettings, bt) end
end

-- quem desenha os golpes brancos: a rajada, ou o BattleText quando ela esta desligada ou muda
function vento.ativo()
  return vento.ligado and vento.gancho and not vento.mudo
end

function vento.ajustarBT()
  local bt = _G.BattleTextForever
  if type(bt) ~= "table" or type(bt.db) ~= "table" or not bt.db.enabled then return end
  bt.db.outSwings = not vento.ativo()
end

function vento.falhou(onde, erro)
  vento.erros = vento.erros + 1
  registrar("windfury: erro em " .. tostring(onde) .. ": " .. tostring(erro))
  if vento.erros < 3 then return end
  vento.mudo = true
  if vento.ouvinte then vento.ouvinte:UnregisterAllEvents() end
  if vento.base then vento.base:Hide() end
  vento.ajustarBT()
end

-- o ShowUnitHit do BattleText: cada golpe que ele deu ao dono; extraOf = o golpe que deu o extra
function vento.ouvir(_, h, what, spell, area)
  if not vento.ativo() then return end
  local ok, erro = pcall(vento.bateu, h, what, spell, area)
  if not ok then vento.falhou("golpe", erro) end
end

-- o nome do jogo para a falha (Dodge, Parry...), ou nil quando ha numero
function vento.palavra(h)
  local acao, marca = h.action, h.flag
  if segredo(acao) or segredo(marca) then return nil end
  if h.kind == "miss" then
    if acao == "WOUND" or type(acao) ~= "string" then return (marca and vento.falha[marca]) and marca or "MISS" end
    return acao
  end
  if marca == "ABSORB" or marca == "BLOCK" or marca == "RESIST" then return marca end
  return nil
end

function vento.bateu(h, what, spell, area)
  if what ~= "hit" or spell or area or type(h) ~= "table" or h.petSwing then return end
  local escola = numeroLegivel(h.school) and h.school or nil
  if h.kind == "damage" then
    if escola ~= 1 then return end
  elseif h.kind ~= "miss" or (escola and escola ~= 1) then
    return
  end
  vento.ouvidos = vento.ouvidos + 1
  if not vento.base then return end
  local n = { crit = h.crit == true, falha = vento.palavra(h), valor = h.amount }
  vento.anotar("GOLPE " .. (h.extraOf and "extra" or "branco") .. (n.crit and " critico" or "") .. (n.falha and (" " .. n.falha) or ""))
  vento.medir()
  if h.extraOf and vento.extra(n, h) then return end
  vento.golpe(n, h)
end

---------------------------------------------------------------------------
-- quadros
---------------------------------------------------------------------------

-- uma casa de numero: a casa fica no lugar, o zoom escala em volta do ponto em que o texto encosta
function vento.novaCasa(pai, ponto, x)
  local casa = CreateFrame("Frame", nil, pai)
  casa:SetSize(1, 1)
  local zoom = CreateFrame("Frame", nil, casa)
  zoom:SetSize(1, 1)
  zoom:SetPoint("CENTER")
  local texto = zoom:CreateFontString(nil, "OVERLAY")
  texto:SetPoint(ponto, zoom, "CENTER", 0, 0)
  texto:SetJustifyH(ponto)
  texto:SetWordWrap(false)
  texto:SetShadowColor(0, 0, 0, 0.6)
  casa:Hide()
  return { casa = casa, zoom = zoom, texto = texto, pai = pai, x = x or 0, y = 0 }
end

function vento.textura(pai, camada, nome, aditiva)
  local t = pai:CreateTexture(nil, camada)
  t:SetTexture(vento.midia .. nome)
  if aditiva then t:SetBlendMode("ADD") end
  t:SetPoint("CENTER")
  t:Hide()
  return t
end

function vento.novoAndar()
  local q = CreateFrame("Frame", nil, vento.base)
  q:SetSize(1, 1)
  local a = { quadro = q, casa = {}, risco = {}, luzC = {} }
  a.luz = vento.textura(q, "BACKGROUND", "brilho", true)
  a.anel = vento.textura(q, "BORDER", "anel", true)
  local x = cfg.windfury.lado / 2 + 13
  for lado, sinal in pairs(vento.lados) do
    a.luzC[lado] = vento.textura(q, "BACKGROUND", "brilho", true)
    a.risco[lado] = vento.textura(q, "BORDER", "risco", true)
    a.casa[lado] = vento.novaCasa(q, sinal < 0 and "RIGHT" or "LEFT", sinal * x)
  end
  a.risco.esq:SetTexCoord(1, 0, 0, 1) -- espelhado: cheio perto do selo
  local selo = CreateFrame("Frame", nil, q)
  selo:SetSize(1, 1)
  selo:SetPoint("CENTER")
  a.selo = selo
  a.preto = selo:CreateTexture(nil, "ARTWORK", nil, 1)
  a.filete = selo:CreateTexture(nil, "ARTWORK", nil, 2)
  a.icone = selo:CreateTexture(nil, "ARTWORK", nil, 3)
  for _, t in ipairs({ a.preto, a.filete, a.icone }) do t:SetPoint("CENTER") end
  a.preto:SetColorTexture(0, 0, 0, 1)
  a.icone:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  q:Hide()
  return a
end

function vento.criar()
  local c = cfg.windfury
  local base = CreateFrame("Frame", "UIForeverWindfury", UIParent)
  base:SetSize(1, 1)
  base:SetFrameStrata("HIGH")
  base:Hide()
  base:SetScript("OnUpdate", function()
    local ok, erro = pcall(vento.desenhar, GetTime())
    if not ok then vento.falhou("desenho", erro) end
  end)
  vento.base = base
  vento.medir()
  vento.acharFonte()
  vento.casa0 = vento.novaCasa(base, "CENTER", 0)
  for i = 1, #c.andares do
    vento.andares[i] = vento.novoAndar()
    vento.andares[i].y = c.andares[i]
  end
  vento.fixar()
end

---------------------------------------------------------------------------
-- onde: em cima da barra de vida da placa da unidade, ou num ponto fixo
---------------------------------------------------------------------------

function vento.barraDe(unidade)
  if not (C_NamePlate and C_NamePlate.GetNamePlateForUnit) then return nil end
  local ok, placa = pcall(C_NamePlate.GetNamePlateForUnit, unidade)
  if not ok or type(placa) ~= "table" then return nil end
  if placa.IsForbidden and placa:IsForbidden() then return nil end
  local visivel = placa.IsVisible and placa:IsVisible()
  if segredo(visivel) or not visivel then return nil end
  local uf = placa.unitFrame or placa.UnitFrame
  local barra = type(uf) == "table" and (uf.Health or uf.healthBar) or nil
  if type(barra) ~= "table" or (barra.IsForbidden and barra:IsForbidden()) then barra = placa end
  return placa, barra
end

function vento.ancorar(unidade)
  local base = vento.base
  local placa, barra = vento.barraDe(unidade or "target")
  if placa then
    if placa == vento.placa then return end
    base:ClearAllPoints()
    if pcall(base.SetPoint, base, "BOTTOM", barra, "TOP", 0, 0) then
      vento.placa, vento.onde = placa, "placa"
      base:SetFrameStrata("TOOLTIP") -- por cima da placa (os addons de placa as levantam)
      return
    end
  end
  -- sem placa: com algo na tela fica onde esta; vazio, vai para o ponto fixo
  if vento.onde == "fixo" or (vento.onde and base:IsShown()) then return end
  vento.fixar()
end

function vento.fixar()
  local base = vento.base
  base:ClearAllPoints()
  base:SetPoint("BOTTOM", UIParent, "CENTER", 0, cfg.windfury.fixo * vento.px)
  base:SetFrameStrata("HIGH")
  vento.placa, vento.onde = nil, "fixo"
end

-- a placa foi embora (o bicho morreu ou saiu da tela): o que esta na tela termina onde estava
function vento.soltar()
  local base = vento.base
  local ok, x, y = pcall(base.GetCenter, base)
  vento.placa = nil
  if ok and numeroLegivel(x) and numeroLegivel(y) then
    base:ClearAllPoints()
    base:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x, y)
    base:SetFrameStrata("HIGH")
    vento.onde = "solta"
  else
    vento.fixar()
  end
end

---------------------------------------------------------------------------
-- rajadas
---------------------------------------------------------------------------

-- quando a rajada comeca a sair: 'segura' depois do ultimo golpe; com extra por cair, espera por ele
function vento.fim(r)
  if r.forcado then return r.forcado end
  local fim = r.ultimo + cfg.windfury.segura
  if r.faltam > 0 and r.espera > fim then fim = r.espera end
  return fim
end

function vento.limparAndar(a)
  a.r = nil
  a.quadro:Hide()
  for _, lado in ipairs({ "esq", "dir" }) do
    a.casa[lado].casa:Hide()
    a.risco[lado]:Hide()
    a.luzC[lado]:Hide()
  end
end

-- o andar livre mais baixo; com todos ocupados, a rajada mais velha sai na hora
function vento.andarLivre()
  local velho
  for _, a in ipairs(vento.andares) do
    if not a.r then return a end
    if not velho or a.r.em < velho.r.em then velho = a end
  end
  velho.r.forcado = GetTime() - 1
  vento.limparAndar(velho)
  return velho
end

function vento.cor(tipo)
  return cfg.windfury.cor[tipo] or cfg.windfury.cor.golpe
end

function vento.proc(tipo)
  local agora = GetTime()
  if vento.aviso[tipo] and agora - vento.aviso[tipo] < vento.repete[tipo] then return end
  vento.aviso[tipo] = agora
  vento.anotar("PROC " .. tipo)
  if not (vento.base and vento.ativo()) then return end
  vento.medir()
  vento.ancorar("target")
  local a = vento.andarLivre()
  a.r = { tipo = tipo, em = agora, faltam = vento.extras[tipo], espera = agora + 1.6, ultimo = agora, num = {}, pulsos = {} }
  local c, px, cor = cfg.windfury, vento.px, vento.cor(tipo)
  a.preto:SetSize((c.lado + 8) * px, (c.lado + 8) * px)
  a.filete:SetSize((c.lado + 4) * px, (c.lado + 4) * px)
  a.icone:SetSize(c.lado * px, c.lado * px)
  a.filete:SetColorTexture(cor[1], cor[2], cor[3], 1)
  a.icone:SetTexture(c.icone[tipo])
  a.luz:SetVertexColor(cor[1], cor[2], cor[3])
  a.anel:SetVertexColor(vento.mix(cor[1], 1, 0.5), vento.mix(cor[2], 1, 0.5), vento.mix(cor[3], 1, 0.5))
  a.luz:Show()
  for _, lado in ipairs({ "esq", "dir" }) do
    a.casa[lado].casa:Hide()
    a.luzC[lado]:SetVertexColor(1, 0.75, 0.2)
  end
  vento.base:Show()
end

-- escreve o numero (ou a falha) na casa; o valor vai direto para o texto e nao fica guardado
function vento.escrever(casa, n, tipo)
  local c = cfg.windfury
  local tamanho
  if n.falha then
    tamanho = c.falha
  elseif tipo == "golpe" then
    tamanho = n.crit and c.extra or c.golpe
  else
    tamanho = n.crit and c.critico or c.extra
  end
  n.cor = n.falha and c.cor.falha or vento.cor(tipo)
  casa.texto:SetFont(vento.fonte, tamanho * vento.px, "THICKOUTLINE")
  casa.texto:SetShadowOffset(0, -3 * vento.px)
  if n.falha then
    casa.texto:SetText(_G[n.falha] or n.falha)
  elseif segredo(n.valor) and C_StringUtil and C_StringUtil.TruncateWhenZero then
    casa.texto:SetFormattedText("%s", C_StringUtil.TruncateWhenZero(n.valor))
  else
    casa.texto:SetFormattedText("%s", n.valor)
  end
  n.valor = nil
end

-- a rajada aberta mais nova que ainda nao tem golpe: o golpe branco que deu o proc cai depois dele
function vento.rajadaSemGolpe(agora)
  local melhor
  for _, a in ipairs(vento.andares) do
    local r = a.r
    if r and not r.forcado and not r.golpe and r.faltam > 0 and agora - r.em <= 1.6 and (not melhor or r.em > melhor.em) then melhor = r end
  end
  return melhor
end

function vento.golpe(n, h)
  local agora = GetTime()
  vento.ancorar(h.unit)
  n.em = agora
  local r = vento.rajadaSemGolpe(agora)
  if r then
    r.golpe, n.r = h, r
    r.espera = math.max(r.espera, agora + 1.1)
  else
    n.sai = agora + cfg.windfury.sozinho
  end
  vento.g0 = n
  vento.escrever(vento.casa0, n, "golpe")
  vento.base:Show()
end

-- o extra vai para a rajada do golpe que o deu; sem ela, para a mais velha que ainda espera extra
function vento.extra(n, h)
  local agora = GetTime()
  local alvo
  for _, a in ipairs(vento.andares) do
    local r = a.r
    if r and not r.forcado and r.faltam > 0 then
      if r.golpe == h.extraOf then alvo = a break end
      if not alvo or r.em < alvo.r.em then alvo = a end
    end
  end
  if not alvo then return false end
  local r = alvo.r
  local lado = (r.tipo == "arma" and not r.num.esq) and "esq" or "dir"
  if r.num[lado] then return false end
  vento.ancorar(h.unit)
  n.em = agora
  r.num[lado] = n
  r.faltam = r.faltam - 1
  r.ultimo = agora
  r.espera = math.max(r.espera, agora + 1.1)
  r.pulsos[#r.pulsos + 1] = agora
  vento.escrever(alvo.casa[lado], n, r.tipo)
  vento.base:Show()
  return true
end

-- troca de alvo: tudo sai depressa
function vento.encerrar()
  local agora = GetTime()
  for _, a in ipairs(vento.andares) do
    if a.r and not a.r.forcado then a.r.forcado = agora end
  end
  if vento.g0 and not vento.g0.forcado then vento.g0.forcado = agora end
end

---------------------------------------------------------------------------
-- desenho: cada quadro e uma funcao do tempo, como no mock aprovado
---------------------------------------------------------------------------

-- alfa e subida (px) de algo que comeca a sair em 'fim'; nil quando ja saiu
function vento.saida(t, fim, rapida)
  if t <= fim then return 1, 0 end
  local k = (t - fim) / (rapida and 0.15 or 0.26)
  if k >= 1 then return nil end
  return 1 - k * k, 14 * k * k
end

function vento.desenharNumero(casa, n, t, alfa)
  local a = t - n.em
  local L, M, S = vento.lim, vento.mix, vento.solta
  local escala, quente, treme
  if n.crit and not n.falha then
    escala = a < 0.13 and M(1.55, 0.95, S(a / 0.13)) or M(0.95, 1, S((a - 0.13) / 0.11))
    quente = 1 - L((a - 0.04) / 0.15)
    treme = a < 0.17 and math.sin(a * 1000 / 13) * 3 * (1 - a / 0.17) or 0
  else
    escala = M(1.3, 1, S(a / 0.12))
    quente = 1 - L(a / 0.13)
    treme = 0
  end
  local cor, k = n.cor, quente * 0.7
  casa.zoom:SetScale(escala)
  casa.texto:SetTextColor(M(cor[1], 1, k), M(cor[2], 1, k), M(cor[3], 1, k))
  casa.casa:SetPoint("CENTER", casa.pai, "CENTER", (casa.x + treme) * vento.px, casa.y * vento.px)
  casa.casa:SetAlpha(L(a / 0.03) * alfa)
  casa.casa:Show()
end

function vento.desenharRajada(a, r, t)
  local alfa, sobe = vento.saida(t, vento.fim(r), r.forcado)
  if not alfa then return false end
  local L, M, S, px = vento.lim, vento.mix, vento.solta, vento.px
  local i = t - r.em
  a.quadro:SetPoint("CENTER", vento.base, "CENTER", 0, (a.y + math.min(8, 5 * i) + sobe) * px)
  a.quadro:SetAlpha(alfa)
  a.quadro:Show()
  -- selo: entra de 1,6x, pulsa a cada extra; clarao e anel no proc
  local pulso = 0
  for _, p in ipairs(r.pulsos) do
    if t >= p then pulso = math.max(pulso, 1 - L((t - p) / 0.18)) end
  end
  a.selo:SetScale(M(1.6, 1, S(i / 0.14)) + 0.12 * pulso)
  a.selo:SetAlpha(L(i / 0.03))
  local forca = math.max(0.75 * (1 - L(i / 0.28)), 0.6 * pulso)
  local luz = 120 * (0.7 + 0.5 * forca) * px
  a.luz:SetSize(luz, luz)
  a.luz:SetAlpha(forca)
  if i < 0.26 then
    local s = 60 * M(0.8, 1.5, S(i / 0.26)) * px
    a.anel:SetSize(s, s)
    a.anel:SetAlpha(0.45 * (1 - i / 0.26))
    a.anel:Show()
  else
    a.anel:Hide()
  end
  -- os extras, a faixa de vento que passa por tras de cada um e o clarao do critico
  for lado, sinal in pairs(vento.lados) do
    local n, casa = r.num[lado], a.casa[lado]
    local d = n and t - n.em
    if n then vento.desenharNumero(casa, n, t, 1) else casa.casa:Hide() end
    local risco = a.risco[lado]
    if d and d <= 0.24 then
      risco:SetSize(180 * M(0.2, 1, S(d / 0.18)) * px, 24 * px)
      risco:ClearAllPoints()
      risco:SetPoint(sinal < 0 and "RIGHT" or "LEFT", a.quadro, "CENTER", sinal * 24 * px, 0)
      risco:SetVertexColor(1, 0.93, 0.63)
      risco:SetAlpha(0.8 * (1 - d / 0.24))
      risco:Show()
    else
      risco:Hide()
    end
    local luzC = a.luzC[lado]
    local f = (n and n.crit and not n.falha) and (d < 0.05 and d / 0.05 or 1 - L((d - 0.05) / 0.35)) or 0
    if f > 0 then
      local k = M(0.55, 1, S(d / 0.17))
      luzC:SetSize(190 * k * px, 120 * k * px)
      luzC:ClearAllPoints()
      luzC:SetPoint("CENTER", a.quadro, "CENTER", sinal * 105 * px, 0)
      luzC:SetAlpha(0.8 * f)
      luzC:Show()
    else
      luzC:Hide()
    end
  end
  return true
end

function vento.desenhar(t)
  local vivo = false
  for _, a in ipairs(vento.andares) do
    if a.r then
      if vento.desenharRajada(a, a.r, t) then vivo = true else vento.limparAndar(a) end
    end
  end
  local g = vento.g0
  if g then
    local r = g.r
    local fim, rapida = g.sai, false
    if r then fim, rapida = vento.fim(r), r.forcado and true end
    if g.forcado and g.forcado < fim then fim, rapida = g.forcado, true end
    local alfa, sobe = vento.saida(t, fim, rapida)
    if alfa then
      vento.casa0.y = cfg.windfury.golpeY + math.min(8, 5 * (t - (r and r.em or g.em))) + sobe
      vento.desenharNumero(vento.casa0, g, t, alfa)
      vivo = true
    else
      vento.g0 = nil
      vento.casa0.casa:Hide()
    end
  end
  if not vivo then vento.base:Hide() end
end

---------------------------------------------------------------------------
-- eventos, ligar e o comando
---------------------------------------------------------------------------

-- a luta acabou: se o BattleText nao avisou nenhum golpe branco, a rajada se cala e ele volta a mostrar
function vento.conferir()
  local b, o = vento.balancos, vento.ouvidos
  vento.balancos, vento.ouvidos = 0, 0
  if not vento.ativo() or b < 6 or o > 0 then return end
  vento.mudo = true
  vento.anotar("MUDO " .. b)
  registrar("windfury: o BattleText nao avisou nenhum dos " .. b .. " golpes brancos da luta; ele volta a mostra-los")
  msg("Windfury: BattleText stopped reporting your swings, so it shows them itself again (/reload tries once more)")
  vento.ajustarBT()
end

function vento.evento(evento, ...)
  if evento == "SPELL_UPDATE_COOLDOWN" then
    local id = ...
    if not numeroLegivel(id) then return end
    local tipo = vento.tipoDoProc(id)
    if tipo then vento.proc(tipo) end
  elseif evento == "PLAYER_SWING" then
    local _, mao = ...
    if numeroLegivel(mao) and mao <= 1 then vento.balancos = vento.balancos + 1 end
  elseif evento == "PLAYER_TARGET_CHANGED" then
    vento.encerrar()
  elseif evento == "NAME_PLATE_UNIT_REMOVED" then
    local unidade = ...
    if not vento.placa or segredo(unidade) then return end
    local ok, placa = pcall(C_NamePlate.GetNamePlateForUnit, unidade)
    if not ok or placa ~= vento.placa then return end
    if vento.base:IsShown() then vento.soltar() else vento.placa, vento.onde = nil, nil end
  elseif evento == "PLAYER_REGEN_DISABLED" then
    vento.balancos, vento.ouvidos = 0, 0
  elseif evento == "PLAYER_REGEN_ENABLED" then
    vento.conferir()
  end
end

function vento.ligar(sim)
  UIForeverCharDB.windfury.desligado = not sim or nil
  vento.ligado = sim and true or false
  local o = vento.ouvinte
  o:UnregisterAllEvents()
  vento.ajustarBT()
  if not sim then
    vento.encerrar()
    return
  end
  for _, e in ipairs(vento.eventos) do pcall(o.RegisterEvent, o, e) end
end

function vento.preparar()
  local c = cfg.windfury
  local _, classe = UnitClass("player")
  if vento.base or not (c and c.ligado) or classe ~= "SHAMAN" then return end
  UIForeverCharDB.windfury = UIForeverCharDB.windfury or {}
  vento.criar()
  vento.ouvinte = CreateFrame("Frame")
  vento.ouvinte:SetScript("OnEvent", function(_, evento, ...)
    local ok, erro = pcall(vento.evento, evento, ...)
    if not ok then vento.falhou(evento, erro) end
  end)
  vento.ligar(not UIForeverCharDB.windfury.desligado)
  if not vento.gancho then registrar("windfury: sem o BattleText Forever a rajada fica desligada") end
  vento.anotar("INICIO " .. date("%Y-%m-%d %H:%M"))
end

-- uma rajada de exemplo com numeros inventados, em cima do alvo ou do meio da tela
function vento.exemplo()
  for _, a in ipairs(vento.andares) do vento.limparAndar(a) end
  vento.g0 = nil
  vento.aviso = {}
  local function golpe(valor, critico, de)
    return { kind = "damage", school = 1, amount = valor, crit = critico, extraOf = de, unit = "target" }
  end
  local primeiro = golpe(145)
  vento.proc("arma")
  depois(0.18, function() vento.ouvir(nil, primeiro, "hit") end)
  depois(0.50, function() vento.ouvir(nil, golpe(213, false, primeiro), "hit") end)
  depois(0.75, function() vento.ouvir(nil, golpe(467, true, primeiro), "hit") end)
  depois(1.31, function() vento.proc("totem") end)
  depois(1.52, function() vento.ouvir(nil, golpe(188, false, {}), "hit") end)
end

-- /uif wf: uma rajada de exemplo; /uif wf off e /uif wf on
function UIForever_Windfury(opcao)
  if not vento.base then msg("the Windfury burst is only for the Shaman"); return end
  if opcao == "off" or opcao == "on" then
    vento.ligar(opcao == "on")
    msg("Windfury burst " .. opcao)
    return
  end
  if not vento.gancho then msg("the Windfury burst needs BattleText Forever"); return end
  if not vento.ativo() then msg("the Windfury burst is off (/uif wf on, or /reload)"); return end
  vento.exemplo()
  msg("a sample Windfury burst over your target (with no target, above the middle of the screen)")
end

---------------------------------------------------------------------------
-- Eventos
---------------------------------------------------------------------------

local function registrarEvento(evento)
  pcall(f.RegisterEvent, f, evento)
end

registrarEvento("ADDON_LOADED")
registrarEvento("PLAYER_ENTERING_WORLD")
registrarEvento("PLAYER_REGEN_ENABLED")
registrarEvento("PLAYER_REGEN_DISABLED")
registrarEvento("ZONE_CHANGED_NEW_AREA")
registrarEvento("UPDATE_MACROS")
registrarEvento("SPELLS_CHANGED")
-- LEARNED_SPELL_IN_TAB nao existe no Forever (Events.lua); o LEARNED_SPELL_IN_SKILL_LINE abaixo cobre
registrarEvento("LEARNED_SPELL_IN_SKILL_LINE")
registrarEvento("PLAYER_LOGOUT")

local entrou = false

f:SetScript("OnEvent", function(_, evento, arg1)
  if evento == "ADDON_LOADED" then
    if arg1 ~= NOME then
      -- a janela de LFG da Blizzard pode carregar depois: o botao de convite entra quando ela existir
      if entrou then pcall(instalarConvite) end
      return
    end
    UIForeverDB = UIForeverDB or {}
    UIForeverCharDB = UIForeverCharDB or {}
    -- o BattleText carrega antes e so aplica as opcoes no login: da tempo de ajusta-las agora
    local okB, erroB = pcall(vento.battletext)
    if not okB then registrar("erro no battletext: " .. tostring(erroB)) end
    E = ElvUI and ElvUI[1]
    if E then
      local okT, erroT = pcall(registrarTagElite)
      if not okT then registrar("erro na tag do elite: " .. tostring(erroT)) end
      local ok, erro = pcall(prepararPerfilElvUI)
      if not ok then registrar("erro no perfil do ElvUI: " .. tostring(erro)) end
      pcall(instalarGanchosChat)
      if cfg.fonteNumeros and cfg.fonteNumeros.ligado and type(E.UpdateBlizzardFonts) == "function" then
        hooksecurefunc(E, "UpdateBlizzardFonts", function()
          local okF, erroF = pcall(aplicarFonteNumeros)
          if not okF then registrar("erro na fonte dos numeros: " .. tostring(erroF)) end
        end)
      end
    else
      registrar("ElvUI ausente")
    end
    local okQ, erroQ = pcall(aplicarQuestie, false)
    if not okQ then registrar("erro no questie: " .. tostring(erroQ)) end
    local okR, erroR = pcall(aplicarRXP, false)
    if not okR then registrar("erro no rxp: " .. tostring(erroR)) end

  elseif evento == "ZONE_CHANGED_NEW_AREA" then
    if entrou then depois(1, aplicarPlacasAmigas) end

  elseif evento == "PLAYER_ENTERING_WORLD" then
    -- toda entrada no mundo (login, /reload, dungeon): as placas amigas seguem o ambiente.
    -- 2 s depois, para valer sobre o que o ElvUI grava ao entrar.
    depois(2, aplicarPlacasAmigas)
    if entrou then return end
    entrou = true
    -- login novo (nao /reload): a escolha do convite feita na mao volta para o Auto
    if arg1 == true and UIForeverDB.convite then UIForeverDB.convite.tipo, UIForeverDB.convite.valor = "auto", nil end
    depois(2, function()
      if E then
        criarAlca(_G.LeftChatPanel, "panelHeight")
        criarAlca(_G.RightChatPanel, "panelHeightRight")
        if UIForeverCharDB.configurarChat and E.SetupChat and not emCombate() then
          local ok, erro = pcall(E.SetupChat, E, true)
          registrar(ok and "chat do personagem novo montado" or ("erro ao montar o chat: " .. tostring(erro)))
          UIForeverCharDB.configurarChat = false
        end
      end
      aplicarTeclas()
      aplicarCVars()
      aplicarBarras()
      local okXP, erroXP = pcall(criarBarraXP)
      if not okXP then registrar("erro na barra de XP: " .. tostring(erroXP)) end
      local okQ, erroQ = pcall(aplicarQuestie, true)
      if not okQ then registrar("erro no questie: " .. tostring(erroQ)) end
      local okD, erroD = pcall(instalarDragao)
      if not okD then registrar("erro no dragao do elite: " .. tostring(erroD)) end
      local okR, erroR = pcall(aplicarRXP, true)
      if not okR then registrar("erro no rxp: " .. tostring(erroR)) end
      local okC, erroC = pcall(instalarConvite)
      if not okC then registrar("erro no botao de convite: " .. tostring(erroC)) end
      local okM, erroM = pcall(prepararMedidor)
      if not okM then registrar("erro no medidor: " .. tostring(erroM)) end
      local okA, erroA = pcall(prepararBarrasAtaque)
      if not okA then registrar("erro nas barras de ataque: " .. tostring(erroA)) end
      if not vento.btFeito then
        local okB, erroB = pcall(vento.battletext, true)
        if not okB then registrar("erro no battletext: " .. tostring(erroB)) end
      end
      local okV, erroV = pcall(vento.preparar)
      if not okV then registrar("erro na rajada do Windfury: " .. tostring(erroV)) end
      if (UIForeverCharDB.resumo or 0) > 0 then
        msg("layout do ElvUI aplicado (" .. UIForeverCharDB.resumo .. " ajustes).")
        UIForeverCharDB.resumo = 0
      end
      if E then
        pcall(instalarGanchosChat)
        agendarChat()
      end
    end)
    -- margem das janelas: 3 s depois de entrar no mundo
    depois(3, seguro(function()
      instalarGanchosMargem()
      aplicarMargem()
    end))

  elseif evento == "PLAYER_REGEN_DISABLED" then
    -- chega antes da trava de combate: a HUD escondida volta e fica
    if hud.ligada then pcall(mostrarHUD, "combate") end

  elseif evento == "PLAYER_REGEN_ENABLED" then
    if hud.elvPendente then pcall(mostrarElvUI) end
    if teclasPendentes then aplicarTeclas() end
    if cvarsPendentes then aplicarCVars() end
    if placasPendentes then aplicarPlacasAmigas() end
    if medidorPendente then pcall(posicionarMedidor) end
    if ataquePendente then pcall(posicionarMelee) end
    if barrasPendentes then agendarBarras() end
    if margemPendente then agendarMargem() end
    if chatPendente then agendarChat() end

  elseif evento == "PLAYER_LOGOUT" then
    if hud.ligada then pcall(mostrarHUD, "saida") end
    local okTec, erroTec = pcall(anotarTeclasDono)
    if not okTec then registrar("erro ao anotar as teclas: " .. tostring(erroTec)) end
    local okRet, erroRet = pcall(gravarRetrato)
    if not okRet then registrar("erro no retrato: " .. tostring(erroRet)) end
    local okM, erroM = pcall(gravarMedidor)
    if not okM then registrar("erro ao gravar o medidor: " .. tostring(erroM)) end
    if UIForeverDB.mmGrande and E and E.db and E.db.general and E.db.general.minimap then
      E.db.general.minimap.scale = UIForeverDB.mmNormal or 1
      UIForeverDB.mmGrande = false
    end

  else -- macros ou magias mudaram
    if entrou then agendarBarras() end
  end
end)

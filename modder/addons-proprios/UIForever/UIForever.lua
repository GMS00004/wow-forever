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
  for _, item in ipairs(cfg.elvui) do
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

local function aplicarTeclas()
  if emCombate() then teclasPendentes = true; return end
  teclasPendentes = false
  if not (SetBinding and GetBindingAction and SaveBindings) then
    registrar("API de teclas indisponivel")
    return
  end
  local n, falhas = 0, {}
  for _, par in ipairs(cfg.teclas) do
    local tecla, comando = par[1], par[2]
    if GetBindingAction(tecla) ~= comando then
      pcall(SetBinding, tecla, comando)
      if GetBindingAction(tecla) == comando then n = n + 1 else falhas[#falhas + 1] = tecla end
    end
  end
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
        -- ja e a acao do plano; troca so o rank, e so se o slot ja era do UIForever
        if querTipo == "magia" and id ~= querId and meu == quer then
          colocar(slot, querTipo, querNome, querId)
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
        local tipo, nome = acaoNoSlot(slot)
        local atual = tipo and (tostring(tipo) .. ":" .. tostring(nome))
        if quer then
          ficou[querNome] = true
          if atual ~= quer then
            if colocarNoSlot(slot, querTipo, querId) then
              colocados = colocados + 1
              meus[slot] = quer
              if atual then saiu[#saiu + 1] = nome or tostring(tipo) end
            else
              falhas[#falhas + 1] = querNome
            end
          else
            meus[slot] = quer
          end
        else
          if atual then
            saiu[#saiu + 1] = nome or tostring(tipo)
            limparSlot(slot); limpos = limpos + 1
          end
          meus[slot] = nil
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
  -- quadros mostrados que cobrem a janela Total do Skada (titulo incluido): o que aparece por
  -- tras do titulo dela (visto no jogo em 2026-12-13: uma fileira de icones de habilidade)
  local alvo = _G.SkadaBarWindowTotal
  if alvo and alvo.GetRect then
    local okR, l, b, w, h = pcall(alvo.GetRect, alvo)
    if okR and l then
      local esc = alvo:GetEffectiveScale() or 1
      local L, B, R, T = l * esc, b * esc, (l + w) * esc, (b + h + 34) * esc
      local achados, vistos, n = {}, {}, 0
      local q = EnumerateFrames()
      while q and n < 6000 do
        n = n + 1
        if q ~= alvo and q.IsShown and q.GetRect then
          local ok1, mostrado = pcall(q.IsShown, q)
          if ok1 and mostrado then
            local ok2, ql, qb, qw, qh = pcall(q.GetRect, q)
            if ok2 and ql and qw and qw > 0 and qh and qh > 0 then
              local qe = q:GetEffectiveScale() or 1
              local ql2, qb2, qr2, qt2 = ql * qe, qb * qe, (ql + qw) * qe, (qb + qh) * qe
              if ql2 < R and qr2 > L and qb2 < T and qt2 > B and (qr2 - ql2) < (R - L) * 1.6 then
                local nome = descreverQuadro(q)
                if not vistos[nome] and not string.find(nome, "^Skada", 1) then
                  vistos[nome] = true
                  achados[#achados + 1] = nome
                end
              end
            end
          end
        end
        q = EnumerateFrames(q)
      end
      linhas[#linhas + 1] = "sobre a janela Total: " .. #achados .. " quadro(s) mostrado(s)"
      for i = 1, math.min(#achados, 14) do linhas[#linhas + 1] = "  " .. achados[i] end
    end
  end
  for _, l in ipairs(linhas) do
    msg(l)
    registrar("quem: " .. l)
  end
end

SLASH_UIFOREVER1 = "/uif"
SLASH_UIFOREVER2 = "/uiforever"
SlashCmdList.UIFOREVER = function(texto)
  local comando = string.lower(string.match(texto or "", "^%s*(%S*)") or "")
  if comando == "bars" then
    aplicarLayout()
  elseif comando == "hud" then
    UIForever_AlternarHUD()
  elseif comando == "quem" then
    local ok, erro = pcall(quemEstaAqui)
    if not ok then msg("erro: " .. tostring(erro)) end
  else
    msg("commands: /uif bars (apply the class button layout once), /uif hud (hide or show the HUD, same as Ctrl+H), /uif quem (which frame is under the mouse)")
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
-- clique do dono, para o primeiro anuncio de jogador sozinho que tenha o papel ou a
-- classe escolhidos (lfgRoles, assignedRole e classFilename de
-- C_LFGList.GetSearchResultPlayerInfo). Nada e convidado sem clique. Clique direito
-- escolhe quem procurar. Quem ja foi convidado fica de fora por
-- UIForeverConfig.convite.repetirDepois segundos, para o clique seguinte ir ao proximo.
-- Os dados do LFG viram valor secreto durante a trava de mensagens de chat
-- (SecretInChatMessagingLockdown): nesse caso o botao mostra "n/a" e nao convida.

local convite = { botao = nil, convidados = {}, tinha = false }
local PAPEIS = { { "TANK", "Tank", "tank" }, { "HEALER", "Healer", "healer" }, { "DAMAGER", "Damage", "dps" } }
local CLASSES = {
  { "WARRIOR", "Warrior" }, { "PALADIN", "Paladin" }, { "HUNTER", "Hunter" }, { "ROGUE", "Rogue" },
  { "PRIEST", "Priest" }, { "SHAMAN", "Shaman" }, { "MAGE", "Mage" }, { "WARLOCK", "Warlock" },
  { "DRUID", "Druid" },
}

local function simples(v)
  return not (issecretvalue and issecretvalue(v))
end

local function escolhaConvite()
  UIForeverDB.convite = UIForeverDB.convite or { tipo = "papel", valor = "TANK" }
  return UIForeverDB.convite
end

local function rotuloEscolha()
  local e = escolhaConvite()
  for _, p in ipairs(PAPEIS) do
    if e.tipo == "papel" and p[1] == e.valor then return p[2] end
  end
  for _, c in ipairs(CLASSES) do
    if e.tipo == "classe" and c[1] == e.valor then return c[2] end
  end
  return "?"
end

local function serveAoConvite(membro, e)
  if e.tipo == "classe" then
    local classe = membro.classFilename
    return simples(classe) and classe == e.valor
  end
  local chave = "dps"
  for _, p in ipairs(PAPEIS) do
    if p[1] == e.valor then chave = p[3] end
  end
  local papeis = membro.lfgRoles
  if simples(papeis) and type(papeis) == "table" then
    local marcado = papeis[chave]
    if simples(marcado) and marcado == true then return true end
  end
  local dado = membro.assignedRole
  return simples(dado) and dado == e.valor
end

-- anuncios de jogador sozinho que servem, na ordem da busca: { nome, nivel }
local function candidatosAoConvite()
  local lista = {}
  if not (C_LFGList and C_LFGList.GetFilteredSearchResults and C_LFGList.GetSearchResultInfo
    and C_LFGList.GetSearchResultPlayerInfo) then return lista end
  local _, ids = C_LFGList.GetFilteredSearchResults()
  if not simples(ids) or type(ids) ~= "table" then return lista end
  local e = escolhaConvite()
  local agora = GetTime()
  local repetir = (cfg.convite and cfg.convite.repetirDepois) or 60
  for _, id in ipairs(ids) do
    local info = C_LFGList.GetSearchResultInfo(id)
    if simples(info) and type(info) == "table" then
      local nome, membros, fora, eu = info.leaderName, info.numMembers, info.isDelisted, info.hasSelf
      if simples(nome) and simples(membros) and simples(fora) and simples(eu)
        and type(nome) == "string" and nome ~= "" and membros == 1 and not fora and not eu then
        local membro = C_LFGList.GetSearchResultPlayerInfo(id, 1)
        if simples(membro) and type(membro) == "table" and serveAoConvite(membro, e) then
          local quando = convite.convidados[nome]
          if not quando or agora - quando > repetir then
            local nivel = membro.level
            lista[#lista + 1] = { nome = nome, nivel = simples(nivel) and nivel or nil }
          end
        end
      end
    end
  end
  return lista
end

local function atualizarBotaoConvite()
  local b = convite.botao
  if not (b and b:IsVisible()) then return end
  local quem = rotuloEscolha()
  local ok, lista = pcall(candidatosAoConvite)
  if not ok then
    b.proximo = nil
    b:SetText("Invite " .. quem .. ": n/a")
    return
  end
  local lider = not IsInGroup() or UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")
  if lider and #lista > 0 then
    local p = lista[1]
    b.proximo = p.nome
    b:SetText("Invite " .. quem .. ": " .. p.nome .. (p.nivel and (" " .. p.nivel) or "")
      .. (#lista > 1 and (" +" .. (#lista - 1)) or ""))
    if not convite.tinha and cfg.convite.som and PlaySound then
      pcall(PlaySound, (SOUNDKIT and SOUNDKIT.READY_CHECK) or 8960)
    end
    convite.tinha = true
  else
    b.proximo = nil
    b:SetText(lider and ("No " .. quem .. " listed") or "Not the group leader")
    convite.tinha = false
  end
end

local function definirEscolhaConvite(tipo, valor)
  local e = escolhaConvite()
  e.tipo, e.valor = tipo, valor
  convite.tinha = false
  atualizarBotaoConvite()
end

local function abrirMenuConvite(dono)
  local ok = MenuUtil and MenuUtil.CreateContextMenu and pcall(MenuUtil.CreateContextMenu, dono, function(_, raiz)
    raiz:CreateTitle("Invite who?")
    for _, p in ipairs(PAPEIS) do
      raiz:CreateRadio(p[2], function()
        local e = escolhaConvite()
        return e.tipo == "papel" and e.valor == p[1]
      end, function() definirEscolhaConvite("papel", p[1]) end)
    end
    raiz:CreateDivider()
    for _, c in ipairs(CLASSES) do
      raiz:CreateRadio(c[2], function()
        local e = escolhaConvite()
        return e.tipo == "classe" and e.valor == c[1]
      end, function() definirEscolhaConvite("classe", c[1]) end)
    end
  end)
  if ok then return end
  -- reserva, se o menu da Blizzard faltar: o clique direito gira entre os tres papeis
  local e = escolhaConvite()
  local proximo = 1
  for i, p in ipairs(PAPEIS) do
    if e.tipo == "papel" and p[1] == e.valor then proximo = (i % #PAPEIS) + 1 end
  end
  definirEscolhaConvite("papel", PAPEIS[proximo][1])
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
    if botao == "RightButton" then abrirMenuConvite(self); return end
    atualizarBotaoConvite() -- recalcula na hora do clique
    local nome = self.proximo
    if not nome then return end
    convite.convidados[nome] = GetTime()
    local ok, erro = pcall(C_PartyInfo.InviteUnit, nome)
    registrar("convite: " .. rotuloEscolha() .. (ok and " enviado" or (" erro " .. tostring(erro))))
    atualizarBotaoConvite()
  end)
  b:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_TOP")
    GameTooltip:AddLine("Invite the next " .. rotuloEscolha())
    GameTooltip:AddLine("Left click: one invite per click.", 1, 1, 1)
    GameTooltip:AddLine("Right click: choose a role or a class.", 1, 1, 1)
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  b:SetScript("OnShow", atualizarBotaoConvite)
  local espera = 0
  b:SetScript("OnUpdate", function(_, passou)
    espera = espera + passou
    if espera < 0.5 then return end
    espera = 0
    atualizarBotaoConvite()
  end)
  local S = E and E.GetModule and E:GetModule("Skins", true)
  if S and S.HandleButton then pcall(S.HandleButton, S, b) end
  convite.botao = b
  registrar("convite: botao criado" .. (ancora and "" or " (sem a ancora do Group Invite)"))
  atualizarBotaoConvite()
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
-- 18. Skada: duas janelas lado a lado (0.9.0, pedido do dono em 2026-12-12)
---------------------------------------------------------------------------
-- Uma janela no segmento Atual (zera a cada luta) e outra, Total, no segmento Total (zera ao
-- entrar numa instancia, ou quando o dono mandar), as duas no modo Damage, que ja traz o DPS,
-- no canto inferior direito e no tamanho da janela nativa do medidor da Blizzard. Roda uma vez
-- por personagem e por `cfg.skadaJanelas.versao`; depois o dono arrasta como quiser.
-- So usa o que o Skada expoe (Skada:GetWindows, CreateWindow, RestoreView, o db de cada janela e
-- o LibWindow que ele mesmo usa) e so mexe em posicao, tamanho e segmento: nenhum valor de
-- combate e lido aqui.
local skadaTentativas = 0

-- Largura, altura (com o titulo), esquerda e topo da janela nativa, em unidades do UIParent
-- (o topo conta a partir de baixo, como o GetRect). Se nao der para ler, vale a reserva em
-- fracao da tela.
local function medidaDaNativa()
  local W, H = UIParent:GetWidth(), UIParent:GetHeight()
  local reserva = (cfg.skadaJanelas and cfg.skadaJanelas.reserva) or {}
  local largura = (reserva.largura or 0.1012) * W
  local altura = (reserva.altura or 0.1689) * H
  local topo = H - (reserva.topo or 0.731) * H
  local esquerda = W - largura
  local origem = "reserva"
  local alvo = _G.DamageMeterSessionWindow1 or _G.DamageMeter
  if alvo and alvo.GetRect then
    local ok, l, b, w, h = pcall(alvo.GetRect, alvo)
    if ok and type(l) == "number" and type(b) == "number" and type(w) == "number" and type(h) == "number" then
      local esc = (alvo:GetEffectiveScale() or 1) / (UIParent:GetEffectiveScale() or 1)
      l, b, w, h = l * esc, b * esc, w * esc, h * esc
      if w >= 120 and w <= W * 0.5 and h >= 80 and h <= H * 0.6 then
        largura, altura, esquerda, topo = w, h, l, b + h
        origem = "nativa"
      end
    end
  end
  return largura, altura, esquerda, topo, origem
end

local function nomeDoModoDano()
  local AL = LibStub and LibStub("AceLocale-3.0", true)
  if AL then
    local ok, loc = pcall(AL.GetLocale, AL, "Skada", true)
    if ok and type(loc) == "table" and loc["Damage"] then return loc["Damage"] end
  end
  return "Damage"
end

local function acharModoSkada(S, nome)
  local ok, lista = pcall(S.GetModes, S)
  if not ok or type(lista) ~= "table" then return nil end
  for _, m in ipairs(lista) do
    if type(m) == "table" and type(m.GetName) == "function" then
      local okN, n = pcall(m.GetName, m)
      if okN and n == nome then return m end
    end
  end
  return nil
end

-- Modos de leitura que o UIForever registrou no Skada nesta sessao (nome -> true), e quais
-- deles trazem o dano entre parenteses (precisam de mais largura para o numero).
local modosSkadaProprios = {}
local modosSkadaComDano = {}

-- Nome do modo de cada janela: o modo proprio (secao abaixo), se foi registrado, ou o Damage.
local function modoDaJanela(ehTotal)
  local c = cfg.skadaJanelas or {}
  local nome = ehTotal and c.modoTotal or c.modoAtual
  if c.modosDps and nome and modosSkadaProprios[nome] then return nome end
  return nomeDoModoDano()
end

-- esquerda e topoFrame em unidades do UIParent; o titulo do Skada fica ACIMA do quadro, entao
-- o quadro comeca um titulo abaixo do topo da janela nativa
local function colocarJanelaSkada(win, esquerda, topoFrame, largura, alturaFundo)
  local db = win.db
  db.point = "TOPLEFT"
  db.x = esquerda
  db.y = topoFrame - UIParent:GetHeight()
  db.barwidth = largura
  db.background = db.background or {}
  db.background.height = alturaFundo
  local lib = LibStub and LibStub("LibWindow-1.1", true)
  if lib and lib.RestorePosition and win.bargroup then pcall(lib.RestorePosition, win.bargroup) end
  if win.display and win.display.ApplySettings then pcall(win.display.ApplySettings, win.display, win) end
end

local function mostrarSegmentoSkada(S, win, segmento, ehTotal)
  local modo = modoDaJanela(ehTotal)
  win.db.set = segmento
  win.db.mode = modo
  pcall(S.RestoreView, S, win, segmento, modo)
end

local function montarSkada()
  local c = cfg.skadaJanelas
  if not (c and c.ligado) then return end
  if (UIForeverCharDB.skada or 0) >= (c.versao or 1) then return end
  local S = _G.Skada
  if not (S and S.GetWindows and S.CreateWindow and S.RestoreView) then
    registrar("skada: ausente, janelas nao montadas")
    return
  end
  local janelas = S:GetWindows()
  if type(janelas) ~= "table" or #janelas == 0 then
    skadaTentativas = skadaTentativas + 1
    if skadaTentativas <= 3 then
      depois(3, function()
        local ok, erro = pcall(montarSkada)
        if not ok then registrar("erro nas janelas do Skada: " .. tostring(erro)) end
      end)
    else
      registrar("skada: nenhuma janela depois de 3 tentativas")
    end
    return
  end

  local atual, total
  for _, w in ipairs(janelas) do
    if w.db and w.db.name == "Total" then
      total = w
    elseif not atual then
      atual = w
    end
  end
  if not atual then registrar("skada: sem janela para o segmento Atual"); return end
  if not total then
    local okC, novo = pcall(S.CreateWindow, S, "Total", nil, "bar")
    if not (okC and type(novo) == "table") then
      registrar("skada: nao criou a janela Total: " .. tostring(novo))
      return
    end
    total = novo
  end

  local largura, altura, esquerda, topo, origem = medidaDaNativa()
  local gap = c.espaco or 2
  local tituloTotal = (total.db.title and total.db.title.height) or 30
  local tituloAtual = (atual.db.title and atual.db.title.height) or 30
  colocarJanelaSkada(total, esquerda, topo - tituloTotal, largura, math.max(40, altura - tituloTotal))
  colocarJanelaSkada(atual, esquerda - largura - gap, topo - tituloAtual, largura, math.max(40, altura - tituloAtual))
  mostrarSegmentoSkada(S, atual, "current", false)
  mostrarSegmentoSkada(S, total, "total", true)

  if c.resetarNaInstancia and S.db and S.db.profile then
    S.db.profile.reset = S.db.profile.reset or {}
    S.db.profile.reset.instance = 2
  end

  UIForeverCharDB.skada = c.versao or 1
  registrar(string.format("skada: janelas Atual e Total montadas (%.0fx%.0f, tamanho da %s)", largura, altura, origem))
  msg("Skada: janela Atual (por luta) e janela Total (zera ao entrar em instancia; /skada reset zera na hora).")
end

-- Skada:Reset() (o /skada reset, o botao de reset da janela, o reset ao entrar em instancia e o
-- DAMAGE_METER_RESET do medidor nativo) devolve TODAS as janelas ao segmento Atual, e a Total
-- passaria a mostrar o mesmo que a Atual (visto no jogo em 2026-12-13). O gancho abaixo roda
-- depois de cada Reset e poe a Total de volta no segmento Total; a mesma funcao roda a cada
-- entrada no mundo, para corrigir uma Total que o jogo salvou como Atual.
local function manterTotalSkada()
  local c = cfg.skadaJanelas
  if not (c and c.ligado) then return end
  local S = _G.Skada
  if not (S and S.GetWindows and S.RestoreView) then return end
  local modo = modoDaJanela(true)
  for _, w in ipairs(S:GetWindows()) do
    if w.db and w.db.name == "Total" and w.selectedset ~= "total" then
      w.db.set = "total"
      w.db.mode = modo
      pcall(S.RestoreView, S, w, "total", modo)
      registrar("skada: janela Total devolvida ao segmento Total")
    end
  end
end

local ganchoSkada = false
local function instalarGanchoSkada()
  if ganchoSkada then return end
  local c = cfg.skadaJanelas
  if not (c and c.ligado) then return end
  local S = _G.Skada
  if not (S and type(S.Reset) == "function") then return end
  ganchoSkada = true
  hooksecurefunc(S, "Reset", function()
    local ok, erro = pcall(manterTotalSkada)
    if not ok then registrar("erro ao devolver a Total apos o reset: " .. tostring(erro)) end
  end)
end

-- Modos de leitura proprios (Config.lua, skadaJanelas). Usam o ModuleBase do Skada, o mesmo
-- que o modo Damage dele usa para ler o medidor nativo: os valores de combate chegam como
-- chegam ao Skada (secretos durante a luta) e so passam por string.format, como o proprio
-- Skada faz; nada aqui compara, soma ou le um valor secreto.
--   modoAtual: so o DPS (a barra enche pelo DPS);
--   modoTotal: o DPS e, entre parenteses, o dano total, no mesmo texto da barra.
local function criarModoSkada(S, MB, dano, nome, comDano)
  local formato = (cfg.skadaJanelas and cfg.skadaJanelas.formatoTotal) or "%s (%s)"
  local modo = {}
  function modo:GetName() return nome end
  function modo:Update(win, set)
    local opcoes = {
      damageType = 0, -- dano causado, o mesmo do modo Damage
      valueKey = "amountPerSecond",
      rateKey = "totalAmount",
      includePercent = false,
    }
    if comDano then opcoes.columns = { true, true, false } end
    MB:UpdatePlayerList(win, set, opcoes)
    if not comDano then return end
    local dados = win.dataset
    if type(dados) ~= "table" then return end
    for i = 1, #dados do
      local d = dados[i]
      if type(d) == "table" and d.valueText1 ~= nil and d.valueText2 ~= nil then
        local ok, texto = pcall(string.format, formato, d.valueText1, d.valueText2)
        if ok then d.valuetext = texto else d.valuetext = d.valueText1 end
      end
    end
  end
  local meta = dano.metadata or {}
  modo.metadata = {
    click1 = meta.click1, click2 = meta.click2, post_tooltip = meta.post_tooltip,
    showspots = true, icon = meta.icon,
  }
  S:AddMode(modo, dano.category)
  modosSkadaProprios[nome] = true
  modosSkadaComDano[nome] = comDano and true or nil
  return modo
end

local function registrarModosSkada()
  local c = cfg.skadaJanelas
  if not (c and c.ligado and c.modosDps) then return end
  local S = _G.Skada
  local MB = S and S.ModuleBase
  if not (S and S.AddMode and S.GetModes and S.NativeAPI and MB and MB.UpdatePlayerList) then
    registrar("skada: sem AddMode/ModuleBase, modos DPS nao registrados")
    return
  end
  local dano = acharModoSkada(S, nomeDoModoDano())
  if not dano then
    registrar("skada: modo Damage nao achado, modos DPS nao registrados")
    return
  end
  for _, par in ipairs({ { c.modoAtual, false }, { c.modoTotal, true } }) do
    local nome = par[1]
    if type(nome) == "string" and nome ~= "" and not modosSkadaProprios[nome] then
      if acharModoSkada(S, nome) then
        registrar("skada: ja existe um modo chamado " .. nome .. "; o UIForever nao registrou o dele")
      else
        local ok, erro = pcall(criarModoSkada, S, MB, dano, nome, par[2])
        registrar(ok and ("skada: modo " .. nome .. " registrado") or ("erro ao registrar o modo " .. nome .. ": " .. tostring(erro)))
      end
    end
  end
end

-- Fonte do Skada nas duas janelas (barras, titulo e cabecalho das colunas), uma vez por
-- personagem e por `estiloVersao`. As janelas que o dono criar depois ficam como ele quiser.
local BRANCO = { r = 1, g = 1, b = 1, a = 1 }

local function aplicarFonteSkada(win, c)
  local db = win.db
  if not db then return end
  local e = c.estilo or {}
  db.barfont = c.fonte
  db.barfontflags = c.contorno or ""
  db.columnheaderfont = c.fonte
  db.columnheaderfontflags = c.contorno or ""
  db.title = db.title or {}
  db.title.font = c.fonte
  if e.tamanhoBarra then db.barfontsize = e.tamanhoBarra end
  if e.tamanhoTitulo then db.title.fontsize = e.tamanhoTitulo end
  if e.alturaBarra then db.barheight = e.alturaBarra end
  if e.escalaIcone then db.iconscale = e.escalaIcone end
  if e.coresVivas then db.classcolormixamount = 0 end
  if e.textoBranco then
    db.labelcolor = { r = BRANCO.r, g = BRANCO.g, b = BRANCO.b, a = BRANCO.a }
    db.valuetextcolor = { r = BRANCO.r, g = BRANCO.g, b = BRANCO.b, a = BRANCO.a }
    db.textcolor = { r = BRANCO.r, g = BRANCO.g, b = BRANCO.b, a = BRANCO.a }
  end
  -- botoes do titulo: so os que o dono usa, para o titulo nao quebrar em duas linhas
  if type(e.botoes) == "table" then
    db.buttons = db.buttons or {}
    for chave, ligado in pairs(e.botoes) do db.buttons[chave] = ligado and true or false end
  end
  if e.tamanhoBotao then db.buttonsize = e.tamanhoBotao end
  if e.espacoBotao then db.buttonspacing = e.espacoBotao end
  if e.margemBotao then db.buttonpaddingright = e.margemBotao end
  if db.title.paddingleft then db.title.paddingleft = math.min(db.title.paddingleft, 10) end
  if win.display and win.display.ApplySettings then pcall(win.display.ApplySettings, win.display, win) end
end

local function estiloSkada()
  local c = cfg.skadaJanelas
  if not (c and c.ligado) then return end
  if (UIForeverCharDB.skadaEstilo or 0) >= (c.estiloVersao or 1) then return end
  local S = _G.Skada
  if not (S and S.GetWindows and S.RestoreView) then return end
  local janelas = S:GetWindows()
  if type(janelas) ~= "table" or #janelas == 0 then return end

  local LSM = LibStub and LibStub("LibSharedMedia-3.0", true)
  local fonteOk = c.fonte and LSM and LSM.IsValid and LSM:IsValid("font", c.fonte)
  if not fonteOk then
    registrar("skada: fonte " .. tostring(c.fonte) .. " nao registrada no LibSharedMedia; estilo adiado")
    return
  end

  local atual
  for _, w in ipairs(janelas) do
    if not (w.db and w.db.name == "Total") and not atual then atual = w end
  end
  for _, w in ipairs(janelas) do
    local ehTotal = w.db and w.db.name == "Total"
    if ehTotal or w == atual then
      aplicarFonteSkada(w, c)
      local modo = modoDaJanela(ehTotal)
      if w.db.mode ~= modo then
        w.db.mode = modo
        pcall(S.RestoreView, S, w, ehTotal and "total" or "current", modo)
      end
    end
  end
  if c.estilo and c.estilo.semOrdem and S.db and S.db.profile then S.db.profile.showranks = false end
  if S.UpdateDisplay then pcall(S.UpdateDisplay, S, true) end
  UIForeverCharDB.skadaEstilo = c.estiloVersao or 1
  registrar("skada: fonte " .. c.fonte .. " e modos " .. modoDaJanela(false) .. " / " .. modoDaJanela(true) .. " nas duas janelas")
end

-- Nome inteiro e titulo em uma linha (0.12.0, print do dono em 2026-12-13: "Hexumli..." e
-- "DPS + Damage:" quebrado em duas linhas). Em combate o Skada nao consegue medir o numero
-- (valor secreto) e da a ele quase a linha toda, deixando umas 53 unidades para o nome. Depois
-- de cada desenho, e so quando a janela mostra um modo do UIForever, a coluna do numero recebe a
-- largura fixa do Config.lua (o nome esta preso a borda esquerda dela, entao ganha o resto); o
-- titulo troca o nome do modo pelo `titulo` curto. So mexe em largura e no texto do titulo, que
-- o Skada monta com nome de modo e de segmento; o numero nao e lido nem medido.
local function nomeDoModoProprio(win)
  local m = win and win.selectedmode
  if type(m) ~= "table" or type(m.GetName) ~= "function" then return nil end
  local ok, nome = pcall(m.GetName, m)
  if ok and modosSkadaProprios[nome] then return nome end
  return nil
end

local function ajustarLinhasSkada(win)
  local e = cfg.skadaJanelas and cfg.skadaJanelas.estilo
  local nome = e and nomeDoModoProprio(win)
  local quadro = nome and win.bargroup
  if not (quadro and type(quadro.rows) == "table") then return end
  local largura = modosSkadaComDano[nome] and e.larguraDpsDano or e.larguraDps
  if not largura then return end
  for _, linha in ipairs(quadro.rows) do
    local numero = linha._singleText and linha.columns and linha.columns[3]
    if numero then numero:SetWidth(largura) end
  end
end

local function ajustarTituloSkada(win, titulo)
  local e = cfg.skadaJanelas and cfg.skadaJanelas.estilo
  if not (e and e.titulo) then return end
  local botao = win and win.bargroup and win.bargroup.button
  local fs = botao and botao.GetFontString and botao:GetFontString()
  if not fs then return end
  fs:SetWordWrap(false)
  local nome = nomeDoModoProprio(win)
  if not nome or (issecretvalue and issecretvalue(titulo)) or type(titulo) ~= "string" then return end
  if titulo:sub(1, #nome) == nome then fs:SetText(e.titulo .. titulo:sub(#nome + 1)) end
end

local telasSkada = {} -- objetos de exibicao do Skada ja com gancho
local function instalarLeituraSkada()
  local c = cfg.skadaJanelas
  if not (c and c.ligado and c.estilo) then return end
  local S = _G.Skada
  if not (S and S.GetWindows) then return end
  for _, w in ipairs(S:GetWindows()) do
    local tela = w.display
    if type(tela) == "table" and not telasSkada[tela]
      and type(tela.Update) == "function" and type(tela.SetTitle) == "function" then
      telasSkada[tela] = true
      hooksecurefunc(tela, "Update", function(_, win) pcall(ajustarLinhasSkada, win) end)
      hooksecurefunc(tela, "SetTitle", function(_, win, titulo) pcall(ajustarTituloSkada, win, titulo) end)
      registrar("skada: nome inteiro e titulo curto ligados")
    end
    pcall(ajustarLinhasSkada, w)
    pcall(ajustarTituloSkada, w, w.metadata and w.metadata.title)
  end
end

-- Tudo do Skada no login, nesta ordem: modos proprios, janelas, estilo, gancho do reset. O
-- Skada registra os modos dele ao ligar; se o Damage ainda nao existe, tenta de novo.
local function prepararSkada(tentativa)
  tentativa = tentativa or 1
  local c = cfg.skadaJanelas
  if not (c and c.ligado) then return end
  local S = _G.Skada
  if c.modosDps and S and S.GetModes and not acharModoSkada(S, nomeDoModoDano()) and tentativa < 4 then
    depois(2, function() pcall(prepararSkada, tentativa + 1) end)
    return
  end
  local okM, erroM = pcall(registrarModosSkada)
  if not okM then registrar("erro nos modos do Skada: " .. tostring(erroM)) end
  local okS, erroS = pcall(montarSkada)
  if not okS then registrar("erro nas janelas do Skada: " .. tostring(erroS)) end
  local okE, erroE = pcall(estiloSkada)
  if not okE then registrar("erro no estilo do Skada: " .. tostring(erroE)) end
  pcall(instalarGanchoSkada)
  local okL, erroL = pcall(instalarLeituraSkada)
  if not okL then registrar("erro na leitura do Skada: " .. tostring(erroL)) end
  pcall(manterTotalSkada)
end

---------------------------------------------------------------------------
-- 19. Barra de swing de melee (nativa) menor e embaixo da barra do Auto Shot (0.11.0)
---------------------------------------------------------------------------
-- Pedido do dono em 2026-12-13: a barra de melee do Swing Timer nativo (Blizzard_SwingTimer,
-- SwingTimerMainHandFrame) "esta legal, mas tem que ficar menor e exatamente embaixo da barra de
-- tiro" (a do YaHT, YaHTMainFrame). O quadro e do Edit Mode (posicao, escala e tamanho vem do
-- layout; sem arrastar, o gerenciador de quadros de baixo o empilha acima das barras de acao).
-- Aqui, fora de combate, ele sai do gerenciador do mesmo jeito que o Edit Mode faz quando o dono
-- o arrasta (BreakFromFrameManager), recebe a escala de `cfg.swingMelee.escala` e se ancora no
-- meio, embaixo do quadro do YaHT, a `folga` de distancia (a linha de melee do YaHT, de 2 de
-- altura, fica logo abaixo da barra). Como e ancora e nao posicao, a barra acompanha o YaHT se o
-- dono o arrastar. Um gancho refaz isso depois de cada vez que o Edit Mode reaplica a ancora ou a
-- escala do quadro. So mexe em posicao e escala; nao le tempo nem valor de combate.
local swingTentativas = 0
local swingPendente = false
local swingGancho = false

local function ajustarSwingMelee()
  local c = cfg.swingMelee
  if not (c and c.ligado) then return end
  local f = _G.SwingTimerMainHandFrame
  local y = _G.YaHTMainFrame
  if not f then return end -- sem Swing Timer nativo (so existe no Forever)
  if not y then return false end
  if emCombate() then swingPendente = true; return end
  swingPendente = false
  local escala = c.escala or 1
  if f.GetManagedFrameContainer and f.BreakFromFrameManager and not f.ignoreFramePositionManager then
    local okC, cont = pcall(f.GetManagedFrameContainer, f)
    if okC and cont then pcall(f.BreakFromFrameManager, f) end
  end
  f:SetScale(escala)
  f:ClearAllPoints()
  f:SetPoint("TOP", y, "BOTTOM", 0, -((c.folga or 8) / escala))
  return true
end

local function prepararSwingMelee()
  local c = cfg.swingMelee
  if not (c and c.ligado) then return end
  local f = _G.SwingTimerMainHandFrame
  if not f then return end
  local ok, res = pcall(ajustarSwingMelee)
  if not ok then registrar("erro na barra de melee: " .. tostring(res)); return end
  if res == false then
    swingTentativas = swingTentativas + 1
    if swingTentativas <= 3 then
      depois(3, function() pcall(prepararSwingMelee) end)
    else
      registrar("swing melee: YaHTMainFrame nao existe (YaHT desligado?); barra deixada como o Edit Mode a pos")
    end
    return
  end
  if not swingGancho then
    swingGancho = true
    for _, nome in ipairs({ "ApplySystemAnchor", "UpdateSystemSettingScale" }) do
      if type(f[nome]) == "function" then
        hooksecurefunc(f, nome, function()
          local okH, erroH = pcall(ajustarSwingMelee)
          if not okH then registrar("erro na barra de melee (gancho " .. nome .. "): " .. tostring(erroH)) end
        end)
      end
    end
    registrar(string.format("swing melee: barra a %.0f%% e a %s de folga, embaixo da barra do YaHT", (c.escala or 1) * 100, tostring(c.folga or 8)))
  end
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
      prepararSkada()
      prepararSwingMelee()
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
    if swingPendente then pcall(ajustarSwingMelee) end
    if barrasPendentes then agendarBarras() end
    if margemPendente then agendarMargem() end
    if chatPendente then agendarChat() end

  elseif evento == "PLAYER_LOGOUT" then
    if hud.ligada then pcall(mostrarHUD, "saida") end
    local okRet, erroRet = pcall(gravarRetrato)
    if not okRet then registrar("erro no retrato: " .. tostring(erroRet)) end
    if UIForeverDB.mmGrande and E and E.db and E.db.general and E.db.general.minimap then
      E.db.general.minimap.scale = UIForeverDB.mmNormal or 1
      UIForeverDB.mmGrande = false
    end

  else -- macros ou magias mudaram
    if entrou then agendarBarras() end
  end
end)

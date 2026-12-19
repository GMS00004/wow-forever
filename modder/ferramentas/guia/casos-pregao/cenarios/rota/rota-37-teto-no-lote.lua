-- rota-37 (CONTRATO 18.2): o maximo do rank treinado cai DENTRO do passo atual e o lote para nele. O caso real foi o 75/75
-- de Apprentice no passo 70-90 de Alchemy em 18/12: o lote de 20 seguiu craftando com a pericia no maximo e 7 crafts
-- gastaram material sem dar ponto. Aqui, na Engineering do fixture eng150: passo 1-59 (Rough Dynamite), pericia 44, maximo 50
-- (o maximo do rank treinado, 50 = onde o Journeyman se treina, fica no meio do passo), material de sobra para um lote maior.
-- Fase 1, modo "sempre": cada craft da um ponto; o texto do botao pede so os crafts ate o teto, a pericia para no 50, nenhum
-- craft acontece com a pericia no maximo, o botao passa a "Train Journeyman Engineering (...)".
-- Fase 2, modo "nunca": nenhum craft da ponto; o lote pedido e o mesmo (faltamTeto) e nao passa dele.
local B = __bancada

local f = B.fixture("eng150", {
  nivel = 10,
  profissoes = { { id = 202, nome = "Engineering", nivel = 44, max = 50 } },
  pericia_modo = "sempre",
  sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
    prof = { engineering = { pericia = 44, max = 50, ids = { [3919] = true }, n = 1, em = 1 } } },
})

local function textos()
  local out = {}
  for _, r in ipairs({ CompraForeverPainel:GetRegions() }) do
    local t = r:GetText()
    if t and t ~= "" then out[#out + 1] = t end
  end
  return out
end
local function linhaNow()
  for _, t in ipairs(textos()) do
    if string.find(t, "^Now ") then return t end
  end
end

local function encher(b)
  for slot = 1, 14 do B.injetar({ "bolsa_trocada", 0, slot, nil, nil }) end
  -- 80 de po e de linho: bem mais que o lote
  for i = 1, 4 do
    B.injetar({ "bolsa_trocada", 0, i, 4357, 20 })
    B.injetar({ "bolsa_trocada", 0, 4 + i, 2589, 20 })
  end
end

local ant = {}
local T

local function fase(nome, modo)
  local pref = nome .. ": "
  return {
    { chamar = function(b)
      B.ROTA.modo = modo
      B.ROTA.profs[1].nivel = 44
      B.ROTA.nCasts = 0
      encher(b)
      ant.crafts, ant.stops = b.contar("CraftRecipe"), b.contar("StopRecipeRepeat")
      ant.prod, ant.po, ant.linho = C_Item.GetItemCount(4358), C_Item.GetItemCount(4357), C_Item.GetItemCount(2589)
    end },
    { abrir_profissao = { nome = "Engineering" } },
    { avancar = 1 },
    { chamar = function(b)
      local A = b.ns.plano.rota.atual
      T = A.faltamTeto
      b.igual(b.ns.plano.rota.pericia, 44, pref .. "pericia 44")
      b.igual(A.magia, 3919, pref .. "passo atual: Rough Dynamite")
      b.igual(A.teto, 50, pref .. "teto = maximo do rank (50), dentro do passo 1-59")
      b.verdadeiro(A.ate == 59 and T ~= nil and T > 0 and T < A.faltam, pref .. "faltamTeto menor que faltam")
      b.verdadeiro(T <= 20, pref .. "o lote ate o teto cabe nos 20 do clique")
      b.igual(CompraForeverAcao:GetText(), "Craft " .. T .. " Rough Dynamite", pref .. "o botao pede so os crafts ate o teto")
      local l = linhaNow()
      b.verdadeiro(l ~= nil and string.find(l, ", cap 50", 1, true) ~= nil and string.sub(l, -8) == ", cap 50",
        pref .. "linha do painel termina em ', cap 50' (" .. tostring(l) .. ")")
      b.verdadeiro(string.find(l, tostring(A.media) .. " left", 1, true) ~= nil, pref .. "a linha mostra a media")
    end },
    { clique = "CompraForeverAcao" },
    { ate_ocioso = true },
    { chamar = function(b)
      b.igual(b.contar("CraftRecipe") - ant.crafts, 1, pref .. "um CraftRecipe")
      b.igual(b.chamadas("CraftRecipe")[b.contar("CraftRecipe")].args, { 3919, T, n = 2 }, pref .. "pediu so " .. T)
      -- cada craft de Rough Dynamite faz 2 e gasta 1 po e 1 linho. Com ponto a cada craft (sempre) so acontecem os 6 do
      -- 44 ao 50 (a formula pedia T = faltamTeto, a chance); sem ponto (nunca) acontecem os T e nenhum a mais.
      local feitos = (modo == "sempre") and 6 or T
      b.igual(C_Item.GetItemCount(4358) - ant.prod, 2 * feitos, pref .. "produtos de " .. feitos .. " crafts")
      b.igual(ant.po - C_Item.GetItemCount(4357), feitos, pref .. "po consumido so dos " .. feitos .. " crafts")
      b.igual(ant.linho - C_Item.GetItemCount(2589), feitos, pref .. "linho consumido so dos " .. feitos .. " crafts")
      b.falso(b.contar("BuyTrainerService") > 0, pref .. "nenhum BuyTrainerService")
      if modo == "sempre" then
        b.igual(C_TradeSkillUI.GetBaseProfessionInfo().skillLevel, 50, pref .. "pericia parou exatamente no maximo (50)")
        b.igual(CompraForeverCharDB.prof.engineering.pericia, 50, pref .. "pericia gravada: 50")
        b.igual(b.contar("StopRecipeRepeat") - ant.stops, 1, pref .. "StopRecipeRepeat: o lote pedido (" .. T .. ") era maior que os 6 pontos")
        b.igual(CompraForeverAcao:GetText(), "Train Journeyman Engineering (" .. b.ns.moeda(500) .. ")",
          pref .. "o botao passa a treinar o rank")
        b.falso(CompraForeverAcao:IsEnabled(), pref .. "botao desligado: o addon nao treina")
        b.verdadeiro(b.ns.plano.rota.atual == nil or b.ns.plano.rota.atual.teto == nil, pref .. "sem teto com a pericia no maximo")
      else
        b.igual(C_TradeSkillUI.GetBaseProfessionInfo().skillLevel, 44, pref .. "pericia segue em 44 (nenhum craft deu ponto)")
        b.igual(b.contar("StopRecipeRepeat") - ant.stops, 0, pref .. "nenhum StopRecipeRepeat: o lote acabou sozinho")
      end
    end },
    { fechar_profissao = true },
  }
end

local passos = {}
for _, fs in ipairs({ fase("sempre", "sempre"), fase("nunca", "nunca") }) do
  for _, p in ipairs(fs) do passos[#passos + 1] = p end
end

return {
  id = "rota-37", grupo = "rota",
  descricao = "teto do rank dentro do passo: o lote pede so os crafts ate o maximo, para nele e passa a Train; sem ponto nao passa de faltamTeto",
  inicio = f,
  passos = passos,
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
    b.igual(b.contar("BuyTrainerService"), 0, "nenhum BuyTrainerService")
  end,
}

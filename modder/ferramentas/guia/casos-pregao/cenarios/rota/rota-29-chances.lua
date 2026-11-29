-- Registro de chance de ponto (CONTRATO 15, 0.5.2): cada craft de receita conhecida vai para
-- CompraForeverDB.chances[magia][pericia do comeco] = { n, p }. Roteiro de subida: sobe, nao sobe, sobe, nao sobe. O falso
-- manda o CHAT_MSG_SKILL antes do UNIT_SPELLCAST_SUCCEEDED; o registro decide 1 s depois do fim do cast, entao a ordem nao
-- importa. Depois, o /compra chances imprime o resumo com a formula da rota.
local TODAS = { [3919] = true, [3923] = true, [3924] = true, [3929] = true, [3931] = true, [8334] = true, [3937] = true,
  [3945] = true, [3946] = true, [3953] = true }

return {
  id = "rota-29", grupo = "rota",
  descricao = "registro de chance: 4 crafts com roteiro sobe/nao/sobe/nao viram n e p por pericia; /compra chances",
  inicio = __bancada.fixture("eng150", {
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 1, max = 75, ids = TODAS, n = 10, em = 1 } } },
    bolsas = { { bolsa = 0, slot = 1, itemID = 4357, qtd = 20 }, { bolsa = 0, slot = 2, itemID = 2589, qtd = 20 } },
    pericia_modo = "roteiro",
    pericia_roteiro = { true, false, true, false },
  }),
  passos = {
    { abrir_profissao = { nome = "Engineering" } },
    { chamar = function(b)
      b.igual(CompraForeverDB.chances, nil, "sem registro antes do primeiro craft")
      C_TradeSkillUI.CraftRecipe(3919, 4)
    end },
    { avancar = 60 },
    { chamar = function(b)
      local m = CompraForeverDB.chances and CompraForeverDB.chances[3919]
      b.verdadeiro(type(m) == "table", "registro da Rough Dynamite")
      if type(m) ~= "table" then return end
      b.igual({ m[1] and m[1].n, m[1] and m[1].p }, { 1, 1 }, "pericia 1: 1 craft, 1 ponto")
      b.igual({ m[2] and m[2].n, m[2] and m[2].p }, { 2, 1 }, "pericia 2: 2 crafts, 1 ponto")
      b.igual({ m[3] and m[3].n, m[3] and m[3].p }, { 1, 0 }, "pericia 3: 1 craft, 0 ponto")
      b.verdadeiro(m[4] == nil, "nada na pericia 4")
    end },
    -- um craft interrompido nao conta
    { chamar = function(b)
      __bancada.ROTA.interromper = 0
      C_TradeSkillUI.CraftRecipe(3919, 1)
    end },
    { avancar = 30 },
    { chamar = function(b)
      local m = CompraForeverDB.chances[3919]
      local total = 0
      for _, e in pairs(m) do total = total + e.n end
      b.igual(total, 4, "o craft interrompido nao entrou")
    end },
    { chamar = function(b) SlashCmdList.COMPRAFOREVER("chances") end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
    b.igual(b.contar("BuyTrainerService"), 0, "nunca BuyTrainerService")
  end,
}

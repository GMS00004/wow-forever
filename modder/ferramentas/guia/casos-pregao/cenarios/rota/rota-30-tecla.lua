-- rota-30 (CONTRATO 16): a tecla do botao de acao (/compra key) vale onde o botao age: AH, vendedor e a janela da profissao
-- do modo. Pedido do dono em 2026-12-17 ("spammar um botao para compras na AH e 1 botao pra craftar tudo"). A isca segue so
-- na AH. Apertar de novo durante o lote nao manda outro CraftRecipe; a janela de outra profissao nao liga a tecla; em combate
-- nada muda nos bindings, e a tecla se acerta quando o combate acaba.
local B = __bancada
local function lig() return B.bindings[CompraForeverPainel] end
return {
  id = "rota-30", grupo = "rota",
  descricao = "tecla do botao de acao na janela da profissao e no vendedor (isca so na AH); spam no lote nao repete o craft",
  inicio = B.fixture("eng150", {
    perto = { Anvil = true },
    profissoes = { { id = 202, nome = "Engineering", nivel = 59, max = 75 },
                   { id = 165, nome = "Leatherworking", nivel = 1, max = 75 } },
    receitas = { [3923] = { aprendida = true } },
    bolsas = {
      { bolsa = 0, slot = 1, itemID = 2840, qtd = 20 }, { bolsa = 0, slot = 2, itemID = 4359, qtd = 20 },
      { bolsa = 0, slot = 3, itemID = 4357, qtd = 20 }, { bolsa = 0, slot = 4, itemID = 4357, qtd = 20 },
      { bolsa = 0, slot = 5, itemID = 2589, qtd = 20 }, { bolsa = 0, slot = 6, itemID = 5956, qtd = 1 },
    },
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 59, max = 75, ids = { [3919] = true, [3923] = true }, n = 2, em = 1 } } },
  }),
  passos = {
    { chamar = function(b)
      SlashCmdList.COMPRAFOREVER("key space")
      SlashCmdList.COMPRAFOREVER("baitkey e")
      b.igual(CompraForeverDB.tecla, "SPACE", "tecla gravada")
      b.igual(CompraForeverDB.teclaIsca, "E", "tecla da isca gravada")
      b.verdadeiro(lig() == nil, "sem janela: nada ligado")
    end },
    { chamar = function(b) CreateFrame("Frame", "ProfessionsFrame", UIParent) end },
    { abrir_profissao = { nome = "Engineering" } },
    { avancar = 1 },
    { chamar = function(b)
      local d = lig()
      b.verdadeiro(d ~= nil, "janela da profissao do modo: tecla ligada")
      b.igual(d and d.SPACE, "CompraForeverAcao", "SPACE clica o botao de acao")
      b.verdadeiro(d == nil or d.E == nil, "a isca nao liga fora da AH")
      b.igual(CompraForeverAcao:GetText(), "Craft 7 Rough Copper Bomb", "o craft no botao")
      b.verdadeiro(CompraForeverAcao:IsEnabled(), "habilitado")
    end },
    -- o aperto da tecla e um clique no botao de acao; o segundo aperto, com o lote em andamento, nao faz nada
    { clique = "CompraForeverAcao" },
    { chamar = function(b)
      b.igual(b.contar("CraftRecipe"), 1, "um CraftRecipe")
      b.falso(CompraForeverAcao:IsEnabled(), "botao desligado enquanto crafta")
      b.igual(lig() and lig().SPACE, "CompraForeverAcao", "a tecla continua ligada durante o lote")
    end },
    { clique = "CompraForeverAcao" },
    { ate_ocioso = true },
    { chamar = function(b)
      b.igual(b.contar("CraftRecipe"), 1, "spam durante o lote: continua um CraftRecipe")
      b.igual(C_Item.GetItemCount(4360), 14, "14 Rough Copper Bomb")
    end },
    { fechar_profissao = true },
    { avancar = 1 },
    { chamar = function(b) b.verdadeiro(lig() == nil, "janela fechada: tecla solta") end },
    -- outra profissao: o botao nao age nela, a tecla fica solta
    { abrir_profissao = { nome = "Leatherworking" } },
    { avancar = 1 },
    { chamar = function(b) b.verdadeiro(lig() == nil, "janela de outra profissao: nada ligado") end },
    { fechar_profissao = true },
    { avancar = 1 },
    -- vendedor: a tecla liga, a isca nao
    { abrir_vendedor = true },
    { avancar = 1 },
    { chamar = function(b)
      local d = lig()
      b.igual(d and d.SPACE, "CompraForeverAcao", "vendedor: SPACE clica o botao de acao")
      b.verdadeiro(d == nil or d.E == nil, "vendedor: a isca nao liga")
    end },
    { fechar_vendedor = true },
    { avancar = 1 },
    { chamar = function(b) b.verdadeiro(lig() == nil, "vendedor fechado: tecla solta") end },
    -- em combate o vendedor abre sem mexer nos bindings; no fim do combate a tecla liga
    { chamar = function(b) B.combate = true end },
    { abrir_vendedor = true },
    { avancar = 1 },
    { chamar = function(b) b.verdadeiro(lig() == nil, "em combate: nada ligado") end },
    { chamar = function(b) B.combate = false end },
    { evento = "PLAYER_REGEN_ENABLED" },
    { chamar = function(b)
      b.igual(lig() and lig().SPACE, "CompraForeverAcao", "fim do combate: a tecla liga")
    end },
    { fechar_vendedor = true },
    { avancar = 1 },
    { chamar = function(b) b.verdadeiro(lig() == nil, "e solta ao fechar") end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
  end,
}

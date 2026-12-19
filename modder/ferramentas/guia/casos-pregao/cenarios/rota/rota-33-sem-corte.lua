-- rota-33 (CONTRATO 17.2, 0.6.3): estacionado, a compra nao para por teto de preco nem por item que o Scan nao trouxe.
-- Pedido do dono em 2026-12-18, no Rurik (Alchemy 1/75, "BUY to 12 (no price)" depois de um "Internal auction error"):
-- "Eu nao quero ficar tendo estado de corte. Eu quero comprar todos os ingredientes de uma vez... Foda-se se o preco
-- deles aumenta". Fixture do rota-07 (Linen Cloth com teto 29), mas o Scan volta sem Linen: a linha existe mesmo assim
-- (estimada pelo teto), o botao busca o Linen uma vez, o mercado aparece a 50 (acima do teto 29, abaixo da alta anormal,
-- que sem historico e o dobro do preco da rota, 54; secao 17.3) e a cotacao confirma.
local function textos()
  local out = {}
  for _, r in ipairs({ CompraForeverPainel:GetRegions() }) do
    local t = r:GetText()
    if t and t ~= "" then out[#out + 1] = t end
  end
  return out
end
local function acha(trecho)
  for _, t in ipairs(textos()) do
    if string.find(t, trecho, 1, true) then return t end
  end
  return nil
end
local function linhaLinen(b)
  for _, l in ipairs(b.ns.plano.leilao) do if l.id == 2589 then return l end end
  return nil
end

return {
  id = "rota-33", grupo = "rota",
  descricao = "sem corte: item sem escada depois do Scan vira linha, Search uma vez, compra a 50 com teto 29 e confirma",
  inicio = __bancada.fixture("eng150", {
    mercado = { [2589] = {} },
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 1, max = 75, ids = { [3919] = true }, n = 1, em = 1 } } },
  }),
  passos = {
    { abrir_leilao = true },
    -- o Dados.lua real pode trazer o limite do historico (alta); o cenario fica no dobro do preco da rota (54)
    { chamar = function() CompraForeverDados.rotas.itens[2589].alta = nil end },
    -- sem Scan: nada de linha nova (as linhas seguem em "Scan at the AH")
    { chamar = function(b)
      b.igual(CompraForeverDB.config.estacionar, true, "estacionado e o padrao")
      b.ns.replanejar()
      b.igual(linhaLinen(b), nil, "sem Scan, nenhuma linha de Linen")
      b.verdadeiro(b.ns.plano.livre ~= true, "sem Scan, o plano nao e livre")
    end },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { chamar = function(b)
      local p = b.ns.plano
      b.igual(p.livre, true, "plano livre")
      b.verdadeiro(p.motivo ~= "semPreco" and p.motivo ~= "preco", "motivo nao e preco (foi " .. tostring(p.motivo) .. ")")
      local l = linhaLinen(b)
      b.verdadeiro(l ~= nil, "linha do Linen mesmo sem escada")
      b.igual({ l.qtd, l.inteiro, l.livre, l.teto }, { 141, false, true, 29 }, "141 por cotacao, teto 29 so de referencia")
      b.igual(acha("(no price)"), nil, "a linha BUY nao diz no price")
      b.igual(CompraForeverAcao:GetText(), "Search Linen Cloth", "o botao busca o Linen antes de cotar")
      -- o mercado do Linen aparece acima do teto, mas abaixo da alta anormal (54)
      __bancada.A.mercado[2589] = { { id = 9101, preco = 50, qtd = 300, donos = 1 } }
    end },
    { clique = "CompraForeverAcao" },
    { ate_ocioso = true },
    { chamar = function(b)
      local ultima = b.chamadas("SendSearchQuery")[b.contar("SendSearchQuery")]
      b.igual(ultima.args[1].itemID, 2589, "a busca e do Linen")
      local l = linhaLinen(b)
      b.igual({ l.qtd, l.custo, l.alta }, { 141, 141 * 50, 54 }, "141 a 50 pela escada nova, alta anormal 54")
      b.igual(CompraForeverAcao:GetText(), "Buy 141 Linen Cloth (" .. b.ns.moeda(141 * 50) .. ")", "agora o botao compra")
    end },
    { clique = "CompraForeverAcao" },
    { avancar = 1 },
    { chamar = function(b)
      b.igual(b.contar("CancelCommoditiesPurchase"), 0, "nao cancela acima do teto")
      b.verdadeiro(string.find(CompraForeverAcao:GetText() or "", "Confirm 141 Linen Cloth", 1, true) ~= nil,
        "o botao pede confirmar (" .. tostring(CompraForeverAcao:GetText()) .. ")")
    end },
    { clique = "CompraForeverAcao" },
    { avancar = 1 },
    { chamar = function(b)
      b.igual(b.contar("ConfirmCommoditiesPurchase"), 1, "confirmou")
      b.igual(CompraForeverCharDB.correio[2589], 141, "141 no correio")
    end },
    -- park off: o teto volta
    { chamar = function(b)
      CompraForeverDB.config.estacionar = false
      b.ns.replanejar()
      b.igual(b.ns.plano.livre, false, "sem estacionar, nao e livre")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
  end,
}

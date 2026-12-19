-- rota-34 (CONTRATO 17.3, 0.6.4): estacionado, a compra so para em alta anormal. Pedido do dono em 2026-12-18, depois
-- do sem corte da 0.6.3: "So quero que pare se o preco de algum material esteja sofrendo uma alta anormal". A alta
-- anormal e o dobro do preco tipico (itens[id].alta, que o gerar-dados.mjs tira do historico publico); sem ela, o dobro
-- do preco da rota. Fixture do rota-07 (Linen Cloth, preco da rota 27, teto 29, sem historico: alta 54).
--   1. mercado a 80: o Scan traz a escada acima de 54, o plano para no Linen (motivo alta, SPIKE no painel)
--   2. com itens[2589].alta = 100 (historico de preco tipico 50), o mesmo mercado a 80 compra
--   3. Scan com o mercado a 40, que sobe para 80 antes da cotacao: a cotacao passa de 141 x 54, cancela e rebusca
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
local function linhaLinen(p)
  for _, l in ipairs(p.leilao) do if l.id == 2589 then return l end end
  return nil
end

return {
  id = "rota-34", grupo = "rota",
  descricao = "alta anormal: Linen a 80 com alta 54 para (SPIKE); com alta 100 compra; alta na hora da cotacao cancela e rebusca",
  inicio = __bancada.fixture("eng150", {
    mercado = { [2589] = { { preco = 80, qtd = 300 } } },
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 1, max = 75, ids = { [3919] = true }, n = 1, em = 1 } } },
  }),
  passos = {
    { abrir_leilao = true },
    -- o Dados.lua real pode trazer o limite do historico (alta); o cenario fica no dobro do preco da rota (54)
    { chamar = function() CompraForeverDados.rotas.itens[2589].alta = nil end },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { chamar = function(b)
      local p = b.ns.plano
      b.igual(p.livre, true, "plano livre")
      b.igual(p.motivo, "alta", "motivo: alta anormal")
      b.igual(linhaLinen(p), nil, "nenhum Linen comprado acima de 54")
      local c = p.rota.curtos[1]
      b.igual({ c.id, c.tipo, c.cap }, { 2589, "alta", 54 }, "curto do Linen por alta, limite 54")
      b.verdadeiro((p.rota.chega or 0) < 75, "a compra para antes do 75 (chega " .. tostring(p.rota.chega) .. ")")
    end },
    { avancar = 1 },
    { chamar = function(b)
      b.verdadeiro(acha("SPIKE Linen Cloth above 54c (2x typical): stopped") ~= nil, "linha SPIKE no painel")
      -- a linha BUY so aparece com algo a comprar; aqui o Linen e do primeiro passo e nada entra
      b.igual(acha("BUY to"), nil, "sem linha BUY: nada a comprar antes do Linen")
      -- 2. com historico de preco tipico 50 (alta 100), o mesmo 80 e normal
      local e = b.ns.entradaRota()
      local itens = {}
      for id, it in pairs(e.itens) do itens[id] = it end
      local linen = {}
      for k, v in pairs(itens[2589]) do linen[k] = v end
      linen.alta = 100
      itens[2589] = linen
      e.itens = itens
      local p2 = b.ns.planejarRota(e)
      local l = linhaLinen(p2)
      b.verdadeiro(l ~= nil, "com alta 100, o Linen entra")
      b.igual({ l.qtd, l.custo, l.alta }, { 141, 141 * 80, 100 }, "141 a 80, alta 100")
      b.verdadeiro(p2.motivo ~= "alta", "com alta 100, o motivo nao e alta")
      -- 3. mercado normal no Scan
      __bancada.A.mercado[2589] = { { id = 9201, preco = 40, qtd = 300, donos = 1 } }
    end },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { chamar = function(b)
      local l = linhaLinen(b.ns.plano)
      b.igual({ l.qtd, l.custo, l.alta }, { 141, 141 * 40, 54 }, "141 a 40, alta 54")
      b.igual(CompraForeverAcao:GetText(), "Buy 141 Linen Cloth (" .. b.ns.moeda(141 * 40) .. ")", "botao compra")
      -- o preco dispara antes da cotacao
      __bancada.A.mercado[2589] = { { id = 9202, preco = 80, qtd = 300, donos = 1 } }
    end },
    { clique = "CompraForeverAcao" },
    { avancar = 1 },
    { chamar = function(b)
      b.igual(b.contar("CancelCommoditiesPurchase"), 1, "cotacao acima de 141 x 54 cancelada")
      b.igual(b.contar("ConfirmCommoditiesPurchase"), 0, "nunca confirmou")
    end },
    { ate_ocioso = true },
    { chamar = function(b)
      local p = b.ns.plano
      b.igual(p.motivo, "alta", "depois da rebusca, o plano para no Linen")
      b.igual(linhaLinen(p), nil, "sem linha de Linen a 80")
      b.igual(CompraForeverCharDB.correio[2589], nil, "nada comprado")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
  end,
}

-- rota-31 (CONTRATO 17): estacionado, o padrao desde a 0.6.0. Pedido do dono em 2026-12-17: "so ir na AH, comprando tudo que
-- preciso e so estacionar do lado do treinador pra craftar tudo". A bolsa do plano conta so o que vem da AH (o do vendedor e
-- comprado na hora, e o craftado que nenhum passo consome e vendido ali); o vendedor compra so o que o passo atual pede; sem o
-- reagente do vendedor, a janela da profissao diz "Buy <item> at the vendor", nao "at the AH". /compra park off volta a conta
-- antiga. /compra tolerance aceita ate 1000.
local B = __bancada
local function comFluxDoVendedor()
  local t = CompraForeverDados.rotas.profs.engineering.trechos[1]
  t.fontes[2880] = { f = "V", qtd = 15, preco = 100 }
  B.A.mercado[2880] = nil
end
return {
  id = "rota-31", grupo = "rota",
  descricao = "estacionado: bolsa so com o da AH, vendedor so do passo atual, texto do vendedor no craft, park off, tolerance 1000",
  inicio = B.fixture("eng150", {
    perto = { Anvil = true },
    profissoes = { { id = 202, nome = "Engineering", nivel = 65, max = 75 } },
    receitas = { [3923] = { aprendida = true }, [3924] = { aprendida = true } },
    vendedor = { { itemID = 5956, preco = 18 }, { itemID = 2880, preco = 100 } },
    bolsas = {
      { bolsa = 0, slot = 1, itemID = 2840, qtd = 20 }, { bolsa = 0, slot = 2, itemID = 5956, qtd = 1 },
    },
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 65, max = 75, ids = { [3919] = true, [3923] = true, [3924] = true }, n = 3, em = 1 } } },
  }),
  passos = {
    { chamar = function(b) comFluxDoVendedor() end },
    -- o Scan da os precos da AH: o plano vai ate o 150 (o fluxo do Practice Lock, no 100, entra no plano inteiro)
    { abrir_leilao = true },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { fechar_leilao = true },
    { chamar = function(b)
      b.ns.replanejar()
      local p = b.ns.plano
      b.igual(p.rota.atual.magia, 3924, "passo atual: Copper Tube")
      local faltam = p.rota.atual.faltam
      b.verdadeiro(faltam > 0, "faltam crafts no passo")
      local flux
      for _, v in ipairs(p.vendedor) do if v.id == 2880 then flux = v end end
      b.verdadeiro(flux ~= nil and flux.qtd > faltam, "o plano inteiro pede mais fluxo que o passo atual (" .. tostring(flux and flux.qtd) .. " contra " .. faltam .. ")")
      b.igual(#p.vendedorAgora, 1, "agora, so uma linha de vendedor")
      b.igual(p.vendedorAgora[1].id, 2880, "o Weak Flux")
      b.igual(p.vendedorAgora[1].qtd, faltam, "so o do passo atual (1 por craft)")
      -- a bolsa do plano: estacionado conta menos que a conta antiga (sem o fluxo e sem os craftados vendidos)
      local e = b.ns.entradaRota()
      b.igual(e.estacionar, true, "estacionado e o padrao")
      local pOn = b.ns.planejarRota(e)
      e.estacionar = false
      local pOff = b.ns.planejarRota(e)
      b.verdadeiro(pOn.totais.espacos < pOff.totais.espacos,
        "pico estacionado (" .. pOn.totais.espacos .. ") menor que o antigo (" .. pOff.totais.espacos .. ")")
      b.igual(#pOff.vendedorAgora, #pOff.vendedor, "sem estacionar, o vendedor compra o plano inteiro")
    end },
    { chamar = function(b) CreateFrame("Frame", "ProfessionsFrame", UIParent) end },
    { abrir_profissao = { nome = "Engineering" } },
    { avancar = 1 },
    { chamar = function(b)
      b.igual(CompraForeverAcao:GetText(), "Buy Weak Flux at the vendor", "sem o fluxo: o vendedor, nao a AH")
      b.falso(CompraForeverAcao:IsEnabled(), "botao desligado na janela")
    end },
    { fechar_profissao = true },
    { abrir_vendedor = true },
    { avancar = 1 },
    { chamar = function(b)
      b.verdadeiro(CompraForeverAcao:IsEnabled(), "no vendedor: botao ligado")
      b.verdadeiro(string.find(CompraForeverAcao:GetText(), "Buy at vendor", 1, true) ~= nil, "compra no vendedor")
    end },
    { clique = "CompraForeverAcao" },
    { ate_ocioso = true },
    { chamar = function(b)
      local faltam = b.ns.plano.rota.atual.faltam
      b.igual(b.contar("BuyMerchantItem"), 1, "um BuyMerchantItem")
      b.igual(C_Item.GetItemCount(2880), b.chamadas("BuyMerchantItem")[1].args[2], "o que comprou esta na bolsa")
      b.igual(C_Item.GetItemCount(2880), faltam, "comprou so o do passo atual")
      b.igual(#b.ns.plano.vendedorAgora, 0, "o passo atual ja tem o fluxo: nada mais agora")
      b.verdadeiro(faltam > 0, "o passo continua")
      -- sobra a vender nao segura o NEXT no vendedor (no jogo: 7 sobras numa pilha maior, botao desligado no vendedor)
      local e = b.ns.entradaRota()
      -- tudo da AH e do vendedor ja na bolsa (como no jogo, depois da ida a AH): nada de leilao no plano
      for _, id in ipairs({ 2838, 4364, 2840, 2592, 2589, 2841, 4359, 4357, 4404, 2836, 2319, 2880 }) do e.bolsa[id] = 5000 end
      e.bolsa[4358] = 7
      e.credVenda = { [4358] = 7 }
      local p1 = b.ns.planejarRota(e)
      b.igual(p1.rota.vender[4358], 7, "7 Rough Dynamite de sobra")
      b.igual(#p1.vendedorAgora, 0, "nada a comprar no vendedor agora")
      b.igual(p1.rota.proximo, "craft", "estacionado: com sobra e craft a fazer, o NEXT e o craft")
      e.estacionar = false
      local p2 = b.ns.planejarRota(e)
      b.igual(p2.rota.proximo, "vendor", "sem estacionar, a sobra chama o vendedor, como antes")
      -- o 138 do Ignatius: sobra na bolsa, material da AH faltando e sem Scan (sem preco): o NEXT e a AH, nao o vendedor
      local e3 = b.ns.entradaRota()
      e3.bolsa[4358] = 7
      e3.credVenda = { [4358] = 7 }
      e3.bolsa[2840] = 0
      e3.escadas = {}
      e3.temScan = false
      local p3 = b.ns.planejarRota(e3)
      b.igual(p3.rota.vender[4358], 7, "a sobra continua la")
      b.igual(#p3.crafts, 0, "sem Copper Bar e sem preco: nenhum craft")
      b.igual(p3.rota.proximo, "ah", "estacionado: sem craft possivel, o NEXT e a AH")
    end },
    -- park off: a conta antiga, o vendedor volta a comprar o resto do plano
    { chamar = function(b)
      SlashCmdList.COMPRAFOREVER("park off")
      b.igual(CompraForeverDB.config.estacionar, false, "park off gravado")
      local p = b.ns.plano
      b.igual(#p.vendedorAgora, #p.vendedor, "sem estacionar, vendedorAgora = vendedor")
      SlashCmdList.COMPRAFOREVER("park on")
      b.igual(CompraForeverDB.config.estacionar, true, "park on gravado")
      SlashCmdList.COMPRAFOREVER("tolerance 1000")
      b.igual(CompraForeverDB.config.tolerancia, 1000, "tolerance 1000 aceita")
      SlashCmdList.COMPRAFOREVER("tolerance 1001")
      b.igual(CompraForeverDB.config.tolerancia, 1000, "tolerance 1001 recusada")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
  end,
}

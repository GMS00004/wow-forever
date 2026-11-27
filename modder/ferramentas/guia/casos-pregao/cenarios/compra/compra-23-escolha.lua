-- Escolha de item (secao 14): o botao Items abre a lista no painel; busca, clique no item, preco em ouro/prata/cobre,
-- Hunt liga a caca, Watch e Unwatch mexem na vigia, Stop hunt desliga, shift-clique poe o item no topo, roda do mouse
-- desce a lista. Nenhum botao da escolha compra nem busca no leilao.
local falas = {}
local restaurar = function() end
local function capturar()
  local antigo = print
  falas = {}
  print = function(...)
    local t = {}
    for i = 1, select("#", ...) do t[#t + 1] = tostring((select(i, ...))) end
    falas[#falas + 1] = table.concat(t, " ")
  end
  return function() print = antigo end
end
local function disse(b, trecho, msg)
  for _, f in ipairs(falas) do
    if string.find(f, trecho, 1, true) then return end
  end
  b.verdadeiro(false, msg .. " (nao achei '" .. trecho .. "' em: " .. table.concat(falas, " | ") .. ")")
end
local function digitar(caixa, texto)
  caixa:SetText(texto)
  local s = caixa:GetScript("OnTextChanged")
  if s then s(caixa, true) end
end
local function linha(i)
  local r = _G["CompraForeverItem" .. i]
  return r, r.nome:GetText()
end
local function contem(b, texto, trecho, msg)
  b.verdadeiro(type(texto) == "string" and string.find(texto, trecho, 1, true) ~= nil,
    msg .. " (texto: " .. tostring(texto) .. ")")
end

return {
  id = "compra-23", grupo = "compra",
  descricao = "escolha de item: Items abre a lista, busca, clique, preco g/s/c, Hunt liga a caca, Watch/Unwatch, Stop hunt, shift-clique, roda do mouse, fecha com a AH",
  inicio = {
    dinheiro = 200000,
    itens = {
      [4304] = { nome = "Thick Leather", vend = 300, pilha = 20 },
      [8170] = { nome = "Rugged Leather", vend = 500, pilha = 20 },
      [99999] = { nome = "Test Widget", vend = 1, pilha = 20 },
    },
  },
  passos = {
    { abrir_leilao = true },
    { avancar = 1 },
    -- abre: a lista sem busca traz os materiais das receitas, as linhas do plano somem
    { clique = "CompraForeverItens" },
    { chamar = function(b)
      b.verdadeiro(CompraForeverEscolha:IsShown(), "escolha aberta")
      local r1 = linha(1)
      b.verdadeiro(r1:IsShown(), "lista com itens")
      b.verdadeiro(#b.ns.escolha.lista > 12, "mais itens que linhas (materiais das receitas)")
      local vendedor = false
      for _, x in ipairs(b.ns.escolha.lista) do
        if x.id == 2320 then vendedor = true end
      end
      b.falso(vendedor, "Coarse Thread (de vendedor) fora da lista sem busca")
      b.falso(CompraForeverEscolhaCacar:IsEnabled(), "Hunt desligado sem item")
      contem(b, CompraForeverPainel:GetHeight() > 440 and "alto" or "baixo", "alto", "painel cresce para caber a escolha")
    end },
    -- roda do mouse desce 3 linhas
    { chamar = function(b)
      local _, antes = linha(1)
      CompraForeverLista:GetScript("OnMouseWheel")(CompraForeverLista, -1)
      b.igual(b.ns.escolha.topo, 3, "desceu 3")
      local _, depois = linha(1)
      b.verdadeiro(antes ~= depois, "a primeira linha mudou")
      CompraForeverLista:GetScript("OnMouseWheel")(CompraForeverLista, 1)
      b.igual(b.ns.escolha.topo, 0, "voltou ao topo")
    end },
    -- busca e clique no item
    { chamar = function(b)
      digitar(CompraForeverBusca, "thick le")
      local _, t = linha(1)
      contem(b, t, "Thick Leather", "busca acha Thick Leather na primeira linha")
      b.igual(b.ns.escolha.topo, 0, "busca volta ao topo")
      digitar(CompraForeverBusca, "coarse thr")
      local _, t2 = linha(1)
      contem(b, t2, "Coarse Thread", "a busca acha tambem item de vendedor")
      digitar(CompraForeverBusca, "thick le")
    end },
    { clique = "CompraForeverItem1" },
    { chamar = function(b)
      b.igual(b.ns.escolha.sel, 4304, "Thick Leather escolhida")
      b.verdadeiro(CompraForeverItem1.marca:IsShown(), "linha marcada")
      b.verdadeiro(CompraForeverEscolhaCacar:IsEnabled(), "Hunt ligado com item")
      b.falso(CompraForeverEscolhaTirar:IsEnabled(), "Unwatch desligado (nao vigiado)")
      b.igual(CompraForeverPrata:GetText(), "", "sem preco visto: caixa vazia")
      b.igual(CompraForeverTrava:GetText(), "5", "trava padrao 5g")
    end },
    -- sem preco: recusa com a mensagem
    { clique = "CompraForeverEscolhaCacar" },
    { chamar = function(b)
      b.verdadeiro(CompraForeverCharDB.caca == nil, "sem preco nao liga a caca")
      b.verdadeiro(CompraForeverEscolha:IsShown(), "escolha continua aberta")
      contem(b, b.ns.escolha.msg, "Type the max price", "pede o preco")
    end },
    -- preco 5s 20c, trava 10g, Hunt
    { chamar = function(b)
      CompraForeverPrata:SetText("5")
      CompraForeverCobre:SetText("20")
      CompraForeverTrava:SetText("10")
    end },
    { clique = "CompraForeverEscolhaCacar" },
    { chamar = function(b)
      local c = CompraForeverCharDB.caca
      b.verdadeiro(c ~= nil, "caca ligada")
      b.igual(c and c.id, 4304, "item da caca")
      b.igual(c and c.alvo, 520, "alvo 5s 20c em cobre")
      b.igual(c and c.trava, 100000, "trava 10g")
      b.falso(CompraForeverEscolha:IsShown(), "Hunt fecha a escolha")
      b.igual(CompraForeverAcao:GetText(), "Hunt Thick Leather <= 5s 20c", "botao de acao da caca")
      b.verdadeiro(CompraForeverParar:IsShown(), "Stop hunt aparece")
      b.igual(CompraForeverDB.recentes[1].id, 4304, "entra nos recentes")
      b.igual(CompraForeverDB.escolhaTrava, 100000, "trava lembrada")
      b.igual(b.contar("SendSearchQuery"), 0, "escolher nao busca")
      b.igual(b.contar("StartCommoditiesPurchase"), 0, "escolher nao compra")
    end },
    -- reabre: a caca vem escolhida, com o preco e a trava dela
    { clique = "CompraForeverItens" },
    { chamar = function(b)
      b.igual(b.ns.escolha.sel, 4304, "item da caca escolhido")
      b.igual(CompraForeverPrata:GetText(), "5", "prata da caca")
      b.igual(CompraForeverCobre:GetText(), "20", "cobre da caca")
      b.igual(CompraForeverTrava:GetText(), "10", "trava da caca")
      local r1, t = linha(1)
      b.igual(r1.id, 4304, "caca no topo")
      contem(b, t, "hunt", "marca hunt na linha")
    end },
    -- Watch e Unwatch em outro item (a escolha fica aberta)
    { chamar = function(b) digitar(CompraForeverBusca, "rugged leather") end },
    { clique = "CompraForeverItem1" },
    { chamar = function(b)
      b.igual(b.ns.escolha.sel, 8170, "Rugged Leather escolhida")
      CompraForeverOuro:SetText("")
      CompraForeverPrata:SetText("11")
      CompraForeverCobre:SetText("0")
    end },
    { clique = "CompraForeverEscolhaVigiar" },
    { chamar = function(b)
      local it = CompraForeverDB.vigia.itens[8170]
      b.verdadeiro(it ~= nil, "Rugged Leather vigiada")
      b.igual(it and it.teto, 1100, "teto 11s")
      b.igual(it and it.qtd, 20, "quantidade padrao da vigia")
      b.verdadeiro(CompraForeverEscolha:IsShown(), "Watch deixa a escolha aberta")
      b.verdadeiro(CompraForeverEscolhaTirar:IsEnabled(), "Unwatch ligado")
      contem(b, b.ns.escolha.msg, "Watching Rugged Leather", "confirma na escolha")
      b.igual(CompraForeverCharDB.caca.id, 4304, "a caca nao mudou")
    end },
    { clique = "CompraForeverEscolhaTirar" },
    { chamar = function(b)
      b.verdadeiro(CompraForeverDB.vigia.itens[8170] == nil, "Unwatch tira da vigia")
      b.falso(CompraForeverEscolhaTirar:IsEnabled(), "Unwatch desliga de novo")
    end },
    -- shift-clique num item fora dos dados: vai para o topo e fica escolhido (o gancho entra na abertura seguinte)
    { clique = "CompraForeverEscolhaFechar" },
    { chamar = function(b)
      ChatFrameUtil = { InsertLink = function() return false end }
    end },
    { clique = "CompraForeverItens" },
    { chamar = function(b)
      ChatFrameUtil.InsertLink("|cffffffff|Hitem:99999::::::::60:::::|h[Test Widget]|h|r")
      b.igual(b.ns.escolha.sel, 99999, "shift-clique escolhe o item")
      local r1, t = linha(1)
      b.igual(r1.id, 99999, "item colado no topo")
      contem(b, t, "Test Widget", "nome do link")
      b.igual(CompraForeverPrata:GetText(), "", "sem preco visto")
    end },
    -- Stop hunt desliga a caca pelo painel
    { clique = "CompraForeverEscolhaFechar" },
    { chamar = function(b) restaurar = capturar() end },
    { clique = "CompraForeverParar" },
    { chamar = function(b)
      restaurar()
      b.verdadeiro(CompraForeverCharDB.caca == nil, "Stop hunt desliga")
      b.falso(CompraForeverParar:IsShown(), "Stop hunt some")
      disse(b, "hunt off: Thick Leather (4304), bought 0, spent 0c", "resumo no chat")
    end },
    -- fechar a AH fecha a escolha; ao abrir de novo ela comeca fechada
    { clique = "CompraForeverItens" },
    { fechar_leilao = true },
    { avancar = 1 },
    { abrir_leilao = true },
    { avancar = 1 },
    { chamar = function(b)
      b.falso(CompraForeverEscolha:IsShown(), "escolha fechada ao reabrir a AH")
      b.igual(b.contar("SendSearchQuery"), 0, "nada buscou")
    end },
    { reload = true },
    { chamar = function(b)
      b.igual(CompraForeverDB.recentes[1].id, 8170, "recentes persistem no reload (ultimo: Rugged Leather)")
      b.igual(CompraForeverDB.escolhaTrava, 100000, "trava persiste")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
  end,
}

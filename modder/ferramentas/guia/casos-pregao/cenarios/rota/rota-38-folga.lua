-- rota-38 (CONTRATO 18.1): a folga da compra. `inicio.folga = "padrao"`: a bancada nao poe folga 0 e vale o padrao do addon (99),
-- sem ninguem configurar. Na Engineering 1-150 do fixture, o passo 1-59 (Rough Dynamite, ponto incerto) pede 119 crafts pela
-- media e mais com a folga: a linha do painel mostra "(+N spare)" e a compra de Linen Cloth no leilao e maior.
-- /compra folga 0 volta aos numeros da media (141 Linen Cloth, linha sem "spare"); /compra folga 97 e erro e nao muda nada;
-- /compra spare 90 troca; depois do reload_real o nivel escolhido continua.
local B = __bancada

local function dizer(cmd)
  local antes = #B.chat
  SlashCmdList.COMPRAFOREVER(cmd)
  local falas = {}
  for i = antes + 1, #B.chat do falas[#falas + 1] = B.chat[i] end
  return falas
end

local function linhaNow()
  for _, r in ipairs({ CompraForeverPainel:GetRegions() }) do
    local t = r:GetText()
    if t and string.find(t, "^Now ") then return t end
  end
end

local function linen(b)
  for _, l in ipairs(b.ns.plano.leilao) do
    if l.id == 2589 then return l.qtd end
  end
end

local ref = {}

return {
  id = "rota-38", grupo = "rota",
  descricao = "folga: padrao 99, (+N spare) no painel, compra maior; /compra folga 0, 97 (erro), spare 90 e reload_real",
  inicio = B.fixture("eng150", {
    folga = "padrao",
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 1, max = 75, ids = { [3919] = true }, n = 1, em = 1 } } },
  }),
  passos = {
    { abrir_leilao = true },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { chamar = function(b)
      b.igual(b.ns.config().folga, 99, "padrao do addon: folga 99 sem ninguem configurar")
      b.igual(CompraForeverDB.config.folga, 99, "gravado na configuracao")
      local R = b.ns.plano.rota
      b.igual(R.folga, 99, "o plano usa a folga 99")
      b.igual(R.atual.media, 119, "media: 119 crafts")
      b.verdadeiro(R.atual.faltam > R.atual.media, "com a folga, faltam > media")
      ref.faltam99, ref.linen99 = R.atual.faltam, linen(b)
      local l = linhaNow()
      b.igual(l, "Now Rough Dynamite 1-59: 119 left (+" .. (R.atual.faltam - 119) .. " spare)", "linha do painel com a sobra")
      b.verdadeiro(ref.linen99 > 141, "a compra de Linen Cloth e maior que a da media (141): " .. tostring(ref.linen99))
    end },
    -- /compra folga: mostra o nivel
    { chamar = function(b)
      b.igual(dizer("folga"), { "CompraForever: folga is 99%" }, "folga sem argumento")
    end },
    -- folga 0: os numeros da media
    { chamar = function(b)
      b.igual(dizer("folga 0"), { "CompraForever: folga off" }, "folga 0")
      b.igual(b.ns.config().folga, 0, "config 0")
      local R = b.ns.plano.rota
      b.igual(R.folga, 0, "plano com folga 0")
      b.igual({ R.atual.faltam, R.atual.media }, { 119, 119 }, "faltam = media = 119")
      b.igual(linen(b), 141, "Linen Cloth: os 141 da media")
      b.igual(linhaNow(), "Now Rough Dynamite 1-59: 119 left", "linha sem spare")
      b.igual(dizer("folga"), { "CompraForever: folga is off (crafts by the average)" }, "folga sem argumento com 0")
    end },
    -- valor invalido: erro e nada muda
    { chamar = function(b)
      b.igual(dizer("folga 97"), { "CompraForever: folga must be 0, 90, 95, 99 or 99.9" }, "folga 97 e erro")
      b.igual(dizer("folga abc"), { "CompraForever: folga must be 0, 90, 95, 99 or 99.9" }, "folga abc e erro")
      b.igual(b.ns.config().folga, 0, "continua 0")
      b.igual(linen(b), 141, "o plano nao mudou")
    end },
    -- spare 90 (sinonimo)
    { chamar = function(b)
      b.igual(dizer("spare 90"), { "CompraForever: folga set to 90%" }, "spare 90")
      b.igual(b.ns.config().folga, 90, "config 90")
      local R = b.ns.plano.rota
      b.igual(R.folga, 90, "plano com folga 90")
      b.verdadeiro(R.atual.faltam > 119 and R.atual.faltam < ref.faltam99, "faltam entre a media e o do 99: " .. R.atual.faltam)
      b.igual(linhaNow(), "Now Rough Dynamite 1-59: 119 left (+" .. (R.atual.faltam - 119) .. " spare)", "linha com a sobra do 90")
      b.igual(dizer("spare"), { "CompraForever: folga is 90%" }, "spare sem argumento")
    end },
    { chamar = function(b) b.igual(dizer("folga 99.9"), { "CompraForever: folga set to 99.9%" }, "folga 99.9") end },
    { chamar = function(b) b.igual(dizer("folga 90"), { "CompraForever: folga set to 90%" }, "volta ao 90") end },
    -- o nivel escolhido sobrevive ao reload
    { reload_real = true },
    { abrir_leilao = true },
    { chamar = function(b)
      b.igual(b.ns.config().folga, 90, "depois do reload a folga continua 90")
      b.igual(CompraForeverDB.config.folga, 90, "gravada")
      b.igual(b.ns.plano.rota.folga, 90, "o plano usa o 90")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
    b.igual(b.contar("BuyTrainerService"), 0, "nenhum BuyTrainerService")
  end,
}

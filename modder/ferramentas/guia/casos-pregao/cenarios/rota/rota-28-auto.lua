-- Recalculo automatico da rota (CONTRATO 12.7, 0.5.1; ferramentas\pregao\rota-auto.mjs): com CompraForeverDados.rotas.auto,
-- o SHORT diz "Full scan, /reload" no lugar de "new estimate"; o Full do jogo mais novo que a fonte diz "Newer Full: /reload,
-- again in 2 min"; a fonte de mais de 6 h sem Full novo diz "Old prices: Full scan, /reload". Sem auto, os textos de antes.
-- O SHORT vem do mesmo mercado do rota-06 (lote a 16 acima do limite 15 do Rough Blasting Powder).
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
local function tem(b, trecho, msg)
  b.verdadeiro(acha(trecho) ~= nil, msg .. " (texto '" .. trecho .. "' nao achado em: " .. table.concat(textos(), " | ") .. ")")
end
local function fonte(em, ultimoFull)
  CompraForeverDados.rotas.fonte = { tipo = "full", em = em, n = 6944 }
  CompraForeverDB.ultimoFull = ultimoFull or 0
  __bancada.ns.replanejar()
end

local TODAS = { [3919] = true, [3923] = true, [3924] = true, [3929] = true, [3931] = true, [8334] = true, [3937] = true,
  [3945] = true, [3946] = true, [3953] = true }

return {
  id = "rota-28", grupo = "rota",
  descricao = "rotas.auto: SHORT pede Full e /reload; Full novo pede dois /reload; fonte velha pede Full; sem auto, os textos de antes",
  inicio = __bancada.fixture("eng150", {
    itens = { [4357] = { nome = "Rough Blasting Powder", vend = 4, pilha = 20, commodity = false } },
    mercado = { [4357] = { { preco = 600, qtd = 50 }, { preco = 700, qtd = 50 }, { preco = 450, qtd = 30 }, { preco = 1600, qtd = 100 } } },
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 1, max = 75, ids = TODAS, n = 10, em = 1 } } },
  }),
  passos = {
    { chamar = function(b) CompraForeverDados.rotas.auto = true end },
    { abrir_leilao = true },
    -- o teto de preco so vale sem estacionar desde a 0.6.3 (secao 17.2: estacionado compra sem corte)
    { chamar = function() CompraForeverDB.config.estacionar = false end },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { avancar = 1 },
    -- a) SHORT com auto
    { chamar = function(b)
      b.igual(b.ns.plano.motivo, "preco", "motivo: preco")
      tem(b, "SHORT 3 Rough Blasting Powder > 15c: Full scan, /reload", "SHORT com auto")
      b.falso(acha("new estimate") ~= nil, "sem o new estimate")
      b.falso(acha("Newer Full") ~= nil or acha("Old prices") ~= nil, "fonte em dia: sem dica de Full")
    end },
    -- b) Full do jogo mais novo que a fonte
    { chamar = function(b)
      local agora = time()
      fonte(agora - 7200, agora)
      b.verdadeiro(b.ns.plano.rota.velho, "velho")
      b.verdadeiro(b.ns.plano.rota.fullNovo, "fullNovo")
      tem(b, "Newer Full: /reload, again in 2 min", "dica dos dois /reload")
      b.falso(acha("say atualiza") ~= nil, "sem o say atualiza")
      b.falso(acha("Old prices") ~= nil, "sem o Old prices")
    end },
    -- c) fonte de mais de 6 h, sem Full do jogo mais novo
    { chamar = function(b)
      fonte(time() - 21601, 0)
      b.verdadeiro(b.ns.plano.rota.velho, "velho por idade")
      b.falso(b.ns.plano.rota.fullNovo == true, "sem fullNovo")
      tem(b, "Old prices: Full scan, /reload", "dica de preco velho")
      b.falso(acha("Newer Full") ~= nil, "sem o Newer Full")
    end },
    -- d) sem auto: os textos de antes
    { chamar = function(b)
      CompraForeverDados.rotas.auto = nil
      local agora = time()
      fonte(agora - 7200, agora)
      tem(b, "Newer Full: say atualiza", "sem auto: say atualiza")
      tem(b, "SHORT 3 Rough Blasting Powder > 15c: new estimate", "sem auto: new estimate")
      b.falso(acha("again in 2 min") ~= nil, "sem auto: sem os dois /reload")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
    b.igual(b.contar("BuyTrainerService"), 0, "nunca BuyTrainerService")
  end,
}

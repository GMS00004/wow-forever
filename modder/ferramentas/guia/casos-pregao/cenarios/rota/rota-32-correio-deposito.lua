-- rota-32 (CONTRATO 17, 0.6.2): estacionado, a bolsa nao corta a compra. Pedido do dono em 2026-12-18, comprando o LW
-- 250-300 inteiro para craftar no dia seguinte: "Vou deixar tudo la dentro mesmo, e so tirar o que eu precisar tirar". O
-- mesmo fixture do rota-04 (10 espacos livres): la, sem estacionar, a compra para no 54 por espaco; aqui ela segue, o
-- motivo nao e espaco e o painel diz quantos espacos a compra pede e quantos estao livres.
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

return {
  id = "rota-32", grupo = "rota",
  descricao = "estacionado com a bolsa curta (10 espacos): a compra passa do 54, motivo nao e espaco, aviso Keep it in the mail",
  inicio = __bancada.fixture("eng150", {
    parametros = { tamanho_bolsa = 2 },
    sv_char = { versao = 2, modo = { tipo = "rota", prof = "engineering", alvo = 150 },
      prof = { engineering = { pericia = 1, max = 75, ids = { [3919] = true }, n = 1, em = 1 } } },
  }),
  passos = {
    { abrir_leilao = true },
    { chamar = function(b)
      b.igual(b.ns.espacosLivres(), 10, "10 espacos livres")
      b.igual(CompraForeverDB.config.estacionar, true, "estacionado e o padrao")
    end },
    { clique = "CompraForeverScan" },
    { ate_ocioso = true },
    { chamar = function(b)
      local p = b.ns.plano
      local R = p.rota
      b.igual(R.estado, "ok", "estado ok")
      b.verdadeiro(p.motivo ~= "espaco", "motivo nao e espaco (foi " .. tostring(p.motivo) .. ")")
      b.verdadeiro((R.chega or 0) > 54, "a compra passa do 54 do rota-04 (chega " .. tostring(R.chega) .. ")")
      b.verdadeiro(p.totais.espacos > 8, "o pico passa do limite da bolsa (" .. tostring(p.totais.espacos) .. ")")
      b.igual(R.bolsaCurta, { pede = p.totais.espacos, livres = 10 }, "bolsaCurta com o pico e os livres")
    end },
    { avancar = 1 },
    { chamar = function(b)
      local p = b.ns.plano
      local t = acha("Keep it in the mail")
      b.igual(t, "Keep it in the mail: needs " .. p.totais.espacos .. " bag slots, 10 free", "aviso no painel")
      b.igual(acha("(bags)"), nil, "a linha BUY nao diz bags")
    end },
    -- park off: volta o corte por espaco, sem o aviso
    { chamar = function(b)
      CompraForeverDB.config.estacionar = false
      b.ns.replanejar()
      local p = b.ns.plano
      b.igual(p.motivo, "espaco", "sem estacionar, motivo espaco")
      b.igual(p.rota.chega, 54, "sem estacionar, chega ao 54 (o do rota-04)")
      b.igual(p.rota.bolsaCurta, nil, "sem estacionar, sem bolsaCurta")
    end },
  },
  conferir = function(b)
    b.igual(#b.violacoes(), 0, "sem violacao")
    b.igual(#b.erros(), 0, "sem erro de Lua")
  end,
}

-- GuiaForever 1.8: aba Grind da janela J (pedido do dono em 2026-12-20: "o melhor grinding spot por zona,
-- pra eu poder pesquisar e olhar"). Os pontos vem de GrindDB.lua, gerado por
-- ferramentas/guia/grind/gerar-grind.mjs a partir do QuestieDB; esta aba so escolhe, ordena e mostra.
-- Melhor para voce = mais XP numa volta no ponto: cada bicho pesa pela regra de XP do Classic (mesmo nivel = 1,
-- acima +5% por nivel, abaixo cai ate zero na "diferenca zero" do nivel), cinza nao conta e vermelho fica de fora
-- (cores pela regra do proprio jogo, DifficultyUtil.GetRelativeDifficultyColor do Forever). So entra ponto com
-- bicho amarelo ou laranja, e so contam os bichos que a sua faccao pode cacar. Nada aqui age no jogo: le dados, poe a seta (ns.seta) quando o dono clica.
-- Contrato: ARQUITETURA.md, secao 16.

local _, ns = ...
ns.abasConstrutores = ns.abasConstrutores or {}
local AB = ns.abasConstrutores

local ICONE = "Interface\\Icons\\Ability_Warrior_Cleave"
local MELHOR = "_melhor"
local PONTO = "\194\183" -- ponto medio (UTF-8)
local COR = {
  vermelho = "ff3030", laranja = "ff8000", amarelo = "ffff00", verde = "40c040", cinza = "9d9d9d",
}

local function dados()
  local g = ns.grindDB
  if type(g) ~= "table" or type(g.zonas) ~= "table" or type(g.nomes) ~= "table" then return nil end
  return g
end

-- 1 Alianca, 2 Horda, 3 sem faccao (os dois lados valem)
local function bitFaccao()
  local f = ns.estado and ns.estado.faccao
  if not f and UnitFactionGroup then f = UnitFactionGroup("player") end
  if f == "Alliance" then return 1 elseif f == "Horde" then return 2 end
  return 3
end

-- caca: 1 so Alianca, 2 so Horda, 3 os dois; +4 = bicho novo do Forever (posicao de quem viu)
local function podeCacar(caca, fb)
  local fac = caca % 4
  if fb == 3 then return fac > 0 end
  if fb == 1 then return fac == 1 or fac == 3 end
  return fac == 2 or fac == 3
end

-- Quantos niveis abaixo ainda dao cor verde (o resto e cinza, sem XP)
local function faixaVerde(nivel)
  if UnitQuestTrivialLevelRange then
    local ok, r = pcall(UnitQuestTrivialLevelRange, "player")
    if ok and type(r) == "number" and r > 0 then return r end
  end
  if nivel <= 39 then return 5 + math.floor(nivel / 10) end
  return 1 + math.floor(nivel / 5)
end

-- Cor de um nivel de bicho para o jogador, pela regra do jogo
local function corDe(nivelBicho, nivel, verde)
  local d = nivelBicho - nivel
  if d >= 5 then return "vermelho" end
  if d >= 3 then return "laranja" end
  if d >= -4 then return "amarelo" end
  if -d <= verde then return "verde" end
  return "cinza"
end

-- "Diferenca zero" da regra de XP do Classic: quantos niveis abaixo o bicho deixa de dar XP
local function diferencaZero(nivel)
  if nivel <= 7 then return 5 elseif nivel <= 9 then return 6 elseif nivel <= 11 then return 7
  elseif nivel <= 15 then return 8 elseif nivel <= 19 then return 9 elseif nivel <= 29 then return 11
  elseif nivel <= 39 then return 12 elseif nivel <= 44 then return 13 elseif nivel <= 49 then return 14
  elseif nivel <= 54 then return 15 elseif nivel <= 59 then return 16 end
  return 17
end

-- XP de um bicho em relacao a um do seu nivel (0 = nada; vermelho tambem 0: fica de fora)
local function pesoXP(nivelBicho, nivel, verde)
  local cor = corDe(nivelBicho, nivel, verde)
  if cor == "cinza" or cor == "vermelho" then return 0 end
  if nivelBicho >= nivel then return 1 + 0.05 * math.min(nivelBicho - nivel, 4) end
  return math.max(0, 1 - (nivel - nivelBicho) / diferencaZero(nivel))
end

local function pintar(cor, s)
  return "|cff" .. (COR[cor] or "ffffff") .. s .. "|r"
end

-- Le um ponto: { x, y, area, { nome, min, max, qtd, caca, ... } } e conta para o jogador
local function lerPonto(g, c, nivel, verde, fb)
  local mobs, lista = {}, c[4]
  local voce, amarelos, total, novo, mn, mx = 0, 0, 0, false, nil, nil
  if type(lista) == "table" then
    for i = 1, #lista - 4, 5 do
      local nome = g.nomes[lista[i]]
      local lo, hi, qtd, caca = lista[i + 1], lista[i + 2], lista[i + 3], lista[i + 4]
      if nome and type(qtd) == "number" and type(caca) == "number" and podeCacar(caca, fb) then
        local meio = (lo + hi) / 2
        local cor = corDe(meio, nivel, verde)
        if cor == "amarelo" or cor == "laranja" then amarelos = amarelos + qtd end
        voce = voce + qtd * pesoXP(meio, nivel, verde)
        total = total + qtd
        if caca >= 4 then novo = true end
        mn = mn and math.min(mn, lo) or lo
        mx = mx and math.max(mx, hi) or hi
        mobs[#mobs + 1] = { nome = nome, min = lo, max = hi, qtd = qtd, novo = caca >= 4 }
      end
    end
  end
  if total == 0 then return nil end
  if amarelos == 0 then voce = 0 end -- so verde: nao e ponto para o seu nivel
  return { x = c[1], y = c[2], area = c[3], mobs = mobs, voce = voce, amarelos = amarelos, total = total, novo = novo, min = mn, max = mx }
end

local function faixaTexto(lo, hi)
  if lo == hi then return tostring(lo) end
  return lo .. "-" .. hi
end

-- Faixa de nivel colorida pela cor do bicho mais alto e do mais baixo
local function faixaCor(p, nivel, verde)
  local a, b = corDe(p.min, nivel, verde), corDe(p.max, nivel, verde)
  if p.min == p.max or a == b then return pintar(b, faixaTexto(p.min, p.max)) end
  return pintar(a, tostring(p.min)) .. "-" .. pintar(b, tostring(p.max))
end

local function distanciaTexto(z, p)
  if not ns.distancia then return nil end
  local d = ns.distancia(z.mapa, p.x / 100, p.y / 100)
  if type(d) ~= "number" or d > 6000 then return nil end
  if d < 1000 then return string.format("%d yd", math.floor(d / 10 + 0.5) * 10) end
  return string.format("%.1fk yd", d / 1000)
end

local function nomesCurtos(p, n)
  local r = {}
  for i = 1, math.min(n, #p.mobs) do r[#r + 1] = p.mobs[i].nome end
  local s = table.concat(r, ", ")
  if #p.mobs > n then s = s .. " +" .. (#p.mobs - n) end
  return s
end

-- Zonas com os pontos ja lidos para o jogador (refeito a cada construcao; e barato)
local function lerZonas(g, nivel, fb)
  local verde = faixaVerde(nivel)
  local zonas = {}
  for _, z in ipairs(g.zonas) do
    if type(z) == "table" and type(z.c) == "table" and type(z.id) == "number" then
      local pts, melhor, mn, mx = {}, 0, nil, nil
      for _, c in ipairs(z.c) do
        local p = type(c) == "table" and lerPonto(g, c, nivel, verde, fb) or nil
        if p then
          pts[#pts + 1] = p
          if p.voce > melhor then melhor = p.voce end
          mn = mn and math.min(mn, p.min) or p.min
          mx = mx and math.max(mx, p.max) or p.max
        end
      end
      if #pts > 0 then
        zonas[#zonas + 1] = { id = z.id, mapa = z.mapa, nome = tostring(z.nome or "?"), pts = pts, melhor = melhor, min = mn, max = mx }
      end
    end
  end
  return zonas, verde
end

local function mapaAtual()
  local m = ns.estado and ns.estado.mapa
  if not m and C_Map and C_Map.GetBestMapForUnit then
    local ok, r = pcall(C_Map.GetBestMapForUnit, "player")
    if ok then m = r end
  end
  return m
end

-- Linha de um ponto. comZona: mostra a zona no texto (lista "Best for you")
local function itemPonto(z, p, nivel, verde, comZona, destaque)
  local area = p.area or string.format("Spot at %d, %d", math.floor(p.x + 0.5), math.floor(p.y + 0.5))
  local s = faixaCor(p, nivel, verde) .. "  " .. area
  -- "~": ponto com bicho novo do Forever (contagem por avistamento, aproximada)
  local partes = { (p.novo and "~" or "") .. p.total .. " mobs" }
  if comZona then partes[#partes + 1] = z.nome end
  partes[#partes + 1] = nomesCurtos(p, comZona and 1 or 2)
  local dist = distanciaTexto(z, p)
  if dist then partes[#partes + 1] = dist end
  local sub = table.concat(partes, " " .. PONTO .. " ")
  local dica = { string.format("%s %s %.1f, %.1f (about %d yards around)", z.nome, PONTO, p.x, p.y, (ns.grindDB and ns.grindDB.raio) or 100) }
  for _, m in ipairs(p.mobs) do
    dica[#dica + 1] = string.format("%s  lv %s  x%d", m.nome, faixaTexto(m.min, m.max), m.qtd)
  end
  if p.amarelos > 0 and p.amarelos < p.total then
    dica[#dica + 1] = p.amarelos .. " of them are yellow or orange for you."
  end
  if p.novo then
    dica[#dica + 1] = "New Forever mobs here: positions come from player sightings, so counts are rough."
  end
  local titulo = area .. " (" .. z.nome .. ")"
  local mapa, x, y = z.mapa, p.x / 100, p.y / 100
  return {
    t = "item", s = s, sub = sub, dica = dica, destaque = destaque or nil,
    botao = { rotulo = "Arrow", acao = function() if ns.seta then ns.seta(mapa, x, y, titulo) end end },
  }
end

local function ordenarParaVoce(a, b)
  if a.voce ~= b.voce then return a.voce > b.voce end
  return a.total > b.total
end

local function ordenarPorNivel(a, b)
  if a.min ~= b.min then return a.min < b.min end
  return a.total > b.total
end

local function detalheMelhor(det, zonas, nivel, verde)
  det[#det + 1] = { t = "titulo", icone = ICONE, s = "Best for you", etiquetas = { "Level " .. nivel } }
  local todos = {}
  for _, z in ipairs(zonas) do
    for _, p in ipairs(z.pts) do
      if p.voce > 0 then todos[#todos + 1] = { z = z, p = p } end
    end
  end
  table.sort(todos, function(a, b) return ordenarParaVoce(a.p, b.p) end)
  det[#det + 1] = { t = "sec", s = "Top spots anywhere", id = "grind-melhor", qtd = #todos, limite = 6 }
  if #todos == 0 then
    det[#det + 1] = { t = "vazio", s = "No spot has yellow or orange mobs for your level." }
  end
  for i = 1, math.min(#todos, 20) do
    det[#det + 1] = itemPonto(todos[i].z, todos[i].p, nivel, verde, true, i == 1)
  end
end

local function detalheZona(det, z, nivel, verde, aqui)
  local etq = { "Mobs " .. faixaTexto(z.min, z.max) }
  if aqui then etq[#etq + 1] = "You are here" end
  det[#det + 1] = { t = "titulo", icone = ICONE, s = z.nome, etiquetas = etq }
  local paraVoce = {}
  for _, p in ipairs(z.pts) do if p.voce > 0 then paraVoce[#paraVoce + 1] = p end end
  table.sort(paraVoce, ordenarParaVoce)
  det[#det + 1] = { t = "sec", s = "Best for level " .. nivel, id = "grind-voce", qtd = #paraVoce, limite = 5 }
  if #paraVoce == 0 then
    det[#det + 1] = { t = "vazio", s = "Nothing at your level here. Mobs are " .. faixaTexto(z.min, z.max) .. "." }
  end
  for i, p in ipairs(paraVoce) do det[#det + 1] = itemPonto(z, p, nivel, verde, false, i == 1) end
  local todos = {}
  for _, p in ipairs(z.pts) do todos[#todos + 1] = p end
  table.sort(todos, ordenarPorNivel)
  det[#det + 1] = { t = "sec", s = "All spots by level", id = "grind-todos", qtd = #todos, aberta = false, limite = 6 }
  for _, p in ipairs(todos) do det[#det + 1] = itemPonto(z, p, nivel, verde, false, false) end
end

local function notaComo(det)
  det[#det + 1] = { t = "sec", s = "How it picks", id = "grind-como", aberta = false }
  det[#det + 1] = { t = "nota", s = "A spot is the circle of about 100 yards with the most mobs of similar level. Best for you = the most XP for one lap: a mob of your level counts 1, higher ones a bit more, lower ones less (the classic XP rule), grey ones nothing. Red mobs, elites, rares, critters and NPCs of your own side are left out." }
  det[#det + 1] = { t = "nota", s = "Counts are spawn points from the open mob database for Forever. New Forever mobs come from player sightings, so their counts are rough. The game is the final word." }
  det[#det + 1] = { t = "nota", s = "Other zones: turn on Show all (bottom left), or type a zone, an area or a mob in the search box." }
end

-- Na busca da janela (ctx.busca): uma linha por zona e por ponto com nome, que abre a zona escolhida
local function blocosBusca(b, zonas, nivel, verde)
  for _, z in ipairs(zonas) do
    b[#b + 1] = { t = "item", s = z.nome, sub = "Grind spots " .. PONTO .. " mobs " .. faixaTexto(z.min, z.max), sel = { "grind", tostring(z.id) } }
    for _, p in ipairs(z.pts) do
      local area = p.area and string.gsub(p.area, "^near ", "") or nil
      b[#b + 1] = {
        t = "item", s = (area or "Spot") .. " (" .. z.nome .. ")",
        sub = "lv " .. faixaTexto(p.min, p.max) .. " " .. PONTO .. " " .. p.total .. " mobs " .. PONTO .. " " .. nomesCurtos(p, 3),
        sel = { "grind", tostring(z.id) },
      }
    end
  end
end

AB.grind = function(b, ctx)
  local g = dados()
  if not g then
    b[#b + 1] = { t = "vazio", s = "No grind data. Restart the game after updating GuiaForever." }
    return
  end
  local nivel = tonumber(ctx and ctx.nivel) or (UnitLevel and UnitLevel("player")) or 1
  local zonas, verde = lerZonas(g, nivel, bitFaccao())
  if ctx and ctx.busca then
    blocosBusca(b, zonas, nivel, verde)
    return
  end
  local mapa = mapaAtual()
  local aqui = nil
  for _, z in ipairs(zonas) do if z.mapa == mapa then aqui = z end end

  -- lista: "Best for you", as zonas com ponto amarelo (a melhor primeiro), a zona atual; o resto com Show all
  local cabem, outras = {}, {}
  for _, z in ipairs(zonas) do
    if z.melhor > 0 then cabem[#cabem + 1] = z else outras[#outras + 1] = z end
  end
  table.sort(cabem, function(a, b2) if a.melhor ~= b2.melhor then return a.melhor > b2.melhor end return a.nome < b2.nome end)
  table.sort(outras, function(a, b2) if a.min ~= b2.min then return a.min < b2.min end return a.nome < b2.nome end)
  local lista = { { id = MELHOR, s = "Best for you", sub = "lv " .. nivel } }
  local porId = {}
  local function por(z)
    porId[tostring(z.id)] = z
    lista[#lista + 1] = { id = tostring(z.id), s = z.nome, sub = faixaTexto(z.min, z.max), marca = (z == aqui) and "HERE" or nil }
  end
  for _, z in ipairs(cabem) do por(z) end
  for _, z in ipairs(outras) do
    if (ctx and ctx.tudo) or z == aqui then por(z) end
  end

  local padrao = (aqui and aqui.melhor > 0) and tostring(aqui.id) or MELHOR
  local atual = ns.ui and ns.ui.selecionado and ns.ui.selecionado("grind", padrao) or padrao
  -- zona escolhida pela busca mas fora da lista curta: entra na lista
  if atual ~= MELHOR and not porId[atual] then
    for _, z in ipairs(outras) do if tostring(z.id) == atual then por(z) end end
  end
  if atual ~= MELHOR and not porId[atual] then atual = MELHOR end

  local det = {}
  if atual == MELHOR then
    detalheMelhor(det, zonas, nivel, verde)
  else
    detalheZona(det, porId[atual], nivel, verde, porId[atual] == aqui)
  end
  notaComo(det)
  b[#b + 1] = { t = "duas", id = "grind", lista = lista, atual = atual, detalhe = det, largura = 190 }
end

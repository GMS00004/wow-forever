-- GuiaForever 1.6: aba Notes da janela J. So mostra o que o agente escreveu para o dono (rotas e
-- planos feitos na conversa), para consultar no jogo sem abrir o editor. O texto vem da global
-- GuiaForeverNotas, definida pelo addon privado GuiaForeverNotas, que mora na pasta do jogador e e
-- gerado por ferramentas/guia/notas.mjs a partir de <jogador>/notas/*.md. Sem ele, um aviso.
-- Nada aqui age no jogo: e so leitura de uma tabela de texto. Contrato: ARQUITETURA.md, secao 14.

local _, ns = ...
ns.abasConstrutores = ns.abasConstrutores or {}
local AB = ns.abasConstrutores

local ICONE = "Interface\\Icons\\INV_Misc_Note_01"
local VAZIO = "No notes yet. Ask the modder to write one."

local function texto(v)
  if type(v) == "string" and v ~= "" then return v end
  return nil
end

-- As notas validas, na ordem dos dados (a mais nova primeiro, pelo gerador)
local function notas()
  local g = rawget(_G, "GuiaForeverNotas")
  if type(g) ~= "table" or type(g.lista) ~= "table" then return {} end
  local r = {}
  for _, n in ipairs(g.lista) do
    if type(n) == "table" and texto(n.id) and texto(n.titulo) and type(n.blocos) == "table" then
      r[#r + 1] = n
    end
  end
  return r
end

-- Copia so os tipos e campos que esta aba aceita; o resto some (dado estranho nao quebra a janela)
local function bloco(bl, prefixo, i)
  if type(bl) ~= "table" then return nil end
  local t = bl.t
  if t == "sec" and texto(bl.s) then
    -- limite alto: nota se le inteira, sem "Show N more"
    return { t = "sec", s = bl.s, id = prefixo .. "-" .. i, aberta = true, limite = 200 }
  elseif t == "nota" and texto(bl.s) then
    return { t = "nota", s = bl.s }
  elseif t == "item" and texto(bl.s) then
    local nivel = bl.nivel
    if type(nivel) ~= "number" and type(nivel) ~= "string" then nivel = nil end
    return { t = "item", nivel = nivel, s = bl.s, sub = texto(bl.sub) }
  elseif t == "tabela" and type(bl.colunas) == "table" and type(bl.linhas) == "table" then
    local colunas, linhas = {}, {}
    for _, c in ipairs(bl.colunas) do colunas[#colunas + 1] = { s = texto(c) or "" } end
    if #colunas == 0 then return nil end
    for _, l in ipairs(bl.linhas) do
      if type(l) == "table" then
        local celulas = {}
        for k = 1, #colunas do celulas[k] = texto(l[k]) or "" end
        linhas[#linhas + 1] = { celulas = celulas }
      end
    end
    return { t = "tabela", id = prefixo .. "-" .. i, colunas = colunas, linhas = linhas, limite = math.max(#linhas, 1) }
  end
  return nil
end

AB.notas = function(b, ctx)
  local lista = notas()
  if #lista == 0 then
    b[#b + 1] = { t = "vazio", s = VAZIO }
    return
  end
  local atual = lista[1].id
  if ns.ui and ns.ui.selecionado then atual = ns.ui.selecionado("notas", atual) end
  local escolhida = lista[1]
  local itens = {}
  for _, n in ipairs(lista) do
    itens[#itens + 1] = { id = n.id, s = n.titulo, sub = texto(n.data) }
    if n.id == atual then escolhida = n end
  end
  local detalhe = {
    { t = "titulo", icone = ICONE, s = escolhida.titulo, etiquetas = texto(escolhida.data) and { escolhida.data } or nil },
  }
  for i, bl in ipairs(escolhida.blocos) do
    local c = bloco(bl, "nota-" .. escolhida.id, i)
    if c then detalhe[#detalhe + 1] = c end
  end
  b[#b + 1] = { t = "duas", id = "notas", lista = itens, atual = escolhida.id, detalhe = detalhe, largura = 170 }
end

-- Quantas notas ha (o /guia e a busca nao precisam; serve ao banco de prova)
function ns.notasQtd()
  return #notas()
end

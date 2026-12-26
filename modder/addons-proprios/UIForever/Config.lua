-- UIForever: o que o modder define para a UI do dono. Mudou aqui, o proximo
-- login aplica (o dono nao configura nada dentro do jogo).

BINDING_HEADER_UIFOREVER = "UIForever"
BINDING_NAME_UIFOREVER_MINIMAPA = "Minimapa grande (liga e desliga)"
BINDING_NAME_UIFOREVER_CONVITE = "Group Finder: refresh the list / invite"

UIForeverConfig = {}

-- 1. Perfil do ElvUI. Caminhos a partir do perfil (ElvDB.profiles[perfil]).
-- Cada valor so e gravado quando muda aqui (o UIForever lembra o ultimo valor
-- aplicado); o que o dono mudar no jogo fica ate este arquivo mudar aquele item.
-- Pedido do dono em 2026-11-05, sobre o print da UI.
UIForeverConfig.elvui = {
  -- botoes menores (eram 50 nas barras 1 e 3, 38 na 2)
  { "actionbar.bar1.buttonSize", 34 },
  { "actionbar.bar1.buttons", 12 },
  { "actionbar.bar1.buttonsPerRow", 12 },
  { "actionbar.bar1.showGrid", false },
  { "actionbar.bar3.buttonSize", 34 },
  { "actionbar.bar3.buttons", 12 },
  { "actionbar.bar3.buttonsPerRow", 12 },
  { "actionbar.bar3.showGrid", false },
  { "actionbar.bar2.buttonSize", 30 },
  { "actionbar.bar2.buttons", 9 },
  { "actionbar.bar2.buttonsPerRow", 9 },
  { "actionbar.bar2.showGrid", false },
  -- Barra 6 (slots 61 a 66: tracks, Beast Lore e Attack_Speed, so clique) desligada em
  -- 2026-12-13 (dono: "Tem uma barra de habilidades de pet orfa aqui, retire-a"): ela ficava no
  -- canto onde hoje esta a janela Total do Skada, por tras do titulo. O tracking sai pela roda
  -- do YaHT. Para voltar: true aqui, outro lugar no mover ElvAB_6 e /reload.
  { "actionbar.bar6.enabled", false },
  { "actionbar.bar6.buttonSize", 30 },
  { "actionbar.bar6.showGrid", false },
  -- Barra de recargas da rotacao (dono, 2026-11-06, noite: "uma barra com as
  -- habilidades da minha rotacao bem discriminadas na tela, a fim de trackear
  -- cooldowns"). Barra 5 do ElvUI (slots 49 a 59), logo abaixo do personagem,
  -- acima dos timers de ataque; so mostra o que o personagem ja aprendeu (o
  -- conteudo vem de UIForeverConfig.barraRecargas, slots 49 a 59). Sem tecla propria:
  -- as teclas continuam as da barra 1. O icone fica cinza enquanto recarrega,
  -- em todas as barras (desaturateOnCooldown, que no Forever le a recarga pelo
  -- objeto de duracao da Blizzard, sem ler valor secreto).
  -- Desligada em 2026-11-15 (dono, com o print da barra: "Tira isso da minha
  -- tela, nao preciso dessa barra"); a lista de magias saiu de uso (secao 4b).
  -- Para voltar: true aqui e o nome barraRecargas de volta na 4b, depois /reload.
  { "actionbar.bar5.enabled", false },
  -- Desde a 0.16.0 (2026-12-24) a barra 5 e a terceira linha do xama, so nele (secao 1d):
  -- os valores daqui sao os que os outros personagens recebem de volta.
  -- buttons e buttonsPerRow: com a lista UIForeverConfig.barraRecargas ligada, o UIForever
  -- ajusta os dois ao numero de magias conhecidas (0.6.0)
  { "actionbar.bar5.buttons", 12 },
  { "actionbar.bar5.buttonsPerRow", 12 },
  { "actionbar.bar5.buttonSize", 44 },
  { "actionbar.bar5.buttonSpacing", 4 },
  { "actionbar.bar5.showGrid", false },
  { "actionbar.bar5.backdrop", false },
  { "actionbar.bar5.hotkeytext", false },
  { "movers.ElvAB_5", "BOTTOM,ElvUIParent,BOTTOM,0,300" },
  { "actionbar.desaturateOnCooldown", true },
  -- barras mais baixas e quadros afastados para caber o retrato
  { "movers.ElvAB_3", "BOTTOM,ElvUIParent,BOTTOM,0,139" },
  { "movers.ElvAB_1", "BOTTOM,ElvUIParent,BOTTOM,0,175" },
  { "movers.ElvUF_PlayerCastbarMover", "BOTTOM,ElvUIParent,BOTTOM,0,215" },
  { "movers.ElvUF_PlayerMover", "BOTTOM,ElvUIParent,BOTTOM,-385,139" },
  { "movers.ElvUF_TargetMover", "BOTTOM,ElvUIParent,BOTTOM,385,139" },
  { "movers.ElvUF_PetMover", "BOTTOM,ElvUIParent,BOTTOM,-385,101" },
  { "movers.ElvUF_TargetTargetMover", "BOTTOM,ElvUIParent,BOTTOM,385,101" },
  { "movers.ElvUF_FocusMover", "BOTTOM,ElvUIParent,BOTTOM,385,60" },
  -- buffs num lugar so (dono, 2026-11-06): os do quadro do jogador saem e a
  -- fileira perto do minimapa fica; debuffs do quadro prendem no proprio quadro
  { "unitframe.units.player.buffs.enable", false },
  { "unitframe.units.player.debuffs.attachTo", "FRAME" },
  -- retrato 3D animado no jogador e no alvo
  { "unitframe.units.player.width", 330 },
  { "unitframe.units.player.portrait.enable", true },
  { "unitframe.units.player.portrait.style", "3D" },
  { "unitframe.units.player.portrait.overlay", false },
  { "unitframe.units.player.portrait.width", 82 },
  { "unitframe.units.target.width", 330 },
  { "unitframe.units.target.portrait.enable", true },
  { "unitframe.units.target.portrait.style", "3D" },
  { "unitframe.units.target.portrait.overlay", false },
  { "unitframe.units.target.portrait.width", 82 },
  -- a vida do jogador e do alvo (atual / maxima) esta na secao 1b, Numeros
  -- chats semitransparentes e com metade da altura (eram 236)
  { "chat.panelColor", { r = 0.06, g = 0.06, b = 0.06, a = 0.3 } },
  { "chat.separateSizes", true },
  { "chat.panelHeight", 118 },
  { "chat.panelHeightRight", 118 },
  { "chat.panelWidthRight", 472 },
  { "LeftChatPanelFaded", false },
  { "RightChatPanelFaded", false },
  -- sem o fundo dos dois paineis de chat (dono, 2026-11-08: "barra fantasma"
  -- nos dois cantos de baixo). O da direita ficava vazio (o Loot / Trade esta
  -- solto) e o da esquerda aparecia vazio quando o Edit Mode tirava o chat
  -- dele. O texto do chat e as barras de dados ficam; as abas somem ate passar
  -- o mouse (fadeTabsNoBackdrop, padrao do ElvUI). Para voltar: "SHOWBOTH".
  { "chat.panelBackdrop", "HIDEBOTH" },
  { "datatexts.panels.LeftChatDataPanel.backdrop", false },
  { "datatexts.panels.RightChatDataPanel.backdrop", false },
  -- a barra de XP da Blizzard (secao 6, barraXP) substitui a do ElvUI;
  -- para voltar a do ElvUI, true aqui e ligada = false la
  { "databars.experience.enable", false },
  -- CentralForever (0.7.1, 2026-11-16, decisao do dono: "a central substitui"). A central de
  -- combate do canto inferior direito (addon CentralForever, de 31 a 107 do chao) toma o lugar
  -- da barra de threat do ElvUI, e o tooltip passa a nascer acima dela: o ElvUI prende o
  -- tooltip no topo do mover (20 de altura) e soma 18, entao a caixa nasce em 126 e a barra de
  -- vida dela termina perto de 111. Vale para os quatro personagens (perfil unico).
  -- Para voltar: true na barra e "BOTTOMRIGHT,RightChatToggleButton,BOTTOMRIGHT,0,0" no mover
  -- (apagar a linha nao desfaz: o UIForever nao restaura valor de linha removida).
  { "databars.threat.enable", false },
  { "movers.TooltipMover", "BOTTOMRIGHT,ElvUIParent,BOTTOMRIGHT,-4,88" },
  -- Terceira barra do centro (0.8.0, dono, 2026-12-12: "preciso de uma terceira action
  -- bar", "nesse espaco abaixo das duas"). Barra 4 do ElvUI (pagina 4, slots 37 a 48,
  -- MULTIACTIONBAR4BUTTON em ActionBars.lua:92), que estava desligada na lateral direita:
  -- vira a terceira linha, 36 abaixo da barra 3 (34 do botao mais 2 de folga, como da 1
  -- para a 3). Teclas na secao 3 (Alt + as 12 da barra 1). point = BOTTOMLEFT e o padrao
  -- das barras 1 e 3 (o da 4 e TOPRIGHT, de barra vertical). A grade fica a mostra
  -- enquanto a barra nao tiver plano, senao ela nasce invisivel. Slots fora de
  -- UIForeverConfig.gerenciados: o UIForever nao poe nem tira nada deles.
  -- Para desfazer: enabled = false aqui e /reload (apagar as linhas nao desfaz).
  { "actionbar.bar4.enabled", true },
  { "actionbar.bar4.buttons", 12 },
  { "actionbar.bar4.buttonsPerRow", 12 },
  { "actionbar.bar4.buttonSize", 34 },
  { "actionbar.bar4.point", "BOTTOMLEFT" },
  { "actionbar.bar4.backdrop", false },
  { "actionbar.bar4.showGrid", true },
  { "movers.ElvAB_4", "BOTTOM,ElvUIParent,BOTTOM,0,103" },
}

-- 1b. Numeros em Expressway (pedido do dono em 2026-11-06: o 5 parecia 6 e o 6
-- parecia 8). No padrao do ElvUI 16.01 os quadros e as barras usam a Homespun,
-- fonte de pixel, e o resto a PT Sans Narrow. So o que e numero muda; nomes,
-- chat, tooltip e menus ficam como estao ("so nos numeros, por enquanto").
-- No ElvUI o nome e a vida do quadro dividem a fonte do modulo, por isso a vida
-- e o recurso do jogador e do alvo saem do texto padrao e viram textos proprios
-- (customTexts), cada um com a sua fonte, no mesmo lugar do texto padrao.
-- Para desfazer: ligado = false e /reload (volta cada item ao padrao do ElvUI).
local NUMEROS = {
  ligado = true,
  fonte = "Expressway", -- ja vem no ElvUI (a dos numeros de recarga)
  contorno = "OUTLINE",
  tamanhoQuadro = 13,   -- vida e recurso do jogador e do alvo
  tamanhoBotao = 12,    -- tecla e contagem nos botoes, contagem das auras
  tamanhoNivel = 14,    -- nivel do alvo (dono, 2026-11-06, noite: "ilegivel")
  tamanhoPlaca = 13,    -- nivel e vida nas placas de nome (o padrao do ElvUI e 11)
}

-- Vida em pontos, atual / maxima (pedido do dono em 2026-11-06). Tags do ElvUI
-- 16.01 no modo moderno (Tags\Modern.lua): o numero sai inteiro (longvalue) e
-- o ElvUI passa o valor da Blizzard direto, sem ler o valor secreto.
local VIDA = "||cFF29CC00[health:current:longvalue] / [health:max:longvalue]||r"
local RECURSO = "||cFF007ACC[perpp<%]||r" -- o padrao do ElvUI no Forever
-- Mana do jogador em numeros, atual / maxima, como a vida (dono, 2026-11-08,
-- madrugada: "preciso que a quantidade de mana seja displayed (em numeros)");
-- era o RECURSO_JOGADOR, sobre a barra de vida. O alvo continua em %
-- (decisao do modder: bicho sem mana mostraria "0 / 100" de furia).
-- Jogador, 2026-11-08 (tarde): numero e % da vida na barra verde, numero e % da
-- mana na barra azul (dono: "tanto em vida quanto em mana vai ter o numero
-- absoluto e a porcentagem"; o numero da mana sai de cima da barra de vida e
-- vai para a barra de mana). A mana fica em branco: o azul de antes some na
-- barra azul (decisao do modder). Tags do modo moderno, como as da vida.
local VIDA_PCT = "||cFF29CC00[perhp<%]||r"
local MANA = "||cFFFFFFFF[power:current:longvalue] / [power:max:longvalue]||r"
local MANA_PCT = "||cFFFFFFFF[perpp<%]||r"

local function numero(caminho, novo, padrao)
  local valor = padrao
  if NUMEROS.ligado then valor = novo end
  table.insert(UIForeverConfig.elvui, { caminho, valor })
end

-- barra: "Health" (padrao) ou "Power" (CustomText.lua:42 do ElvUI 16.01 aceita)
local function textoProprio(formato, lado, x, barra)
  return {
    enable = NUMEROS.ligado, text_format = formato, attachTextTo = barra or "Health",
    justifyH = lado, xOffset = x, yOffset = 0,
    font = NUMEROS.fonte, size = NUMEROS.tamanhoQuadro, fontOutline = NUMEROS.contorno,
  }
end

-- quadros do jogador e do alvo. Jogador: na vida, numero a esquerda e % a
-- direita; na mana, o mesmo. Alvo: vida a direita e recurso em % a esquerda,
-- os dois sobre a barra de vida (como o texto padrao).
-- Desfazer o do jogador: voltar este bloco ao commit db3abcb e por enable = false
-- em UIForeverVidaPct e UIForeverRecursoPct (o UIForever nao apaga texto que sai
-- da lista), depois /reload; ou o backup do WTF sessoes\2026-11-08_1451.
local TEXTOS = {
  player = {
    { "UIForeverVida", VIDA, "LEFT", 2 },
    { "UIForeverVidaPct", VIDA_PCT, "RIGHT", -2 },
    { "UIForeverRecurso", MANA, "LEFT", 2, "Power" },
    { "UIForeverRecursoPct", MANA_PCT, "RIGHT", -2, "Power" },
  },
  target = {
    { "UIForeverVida", VIDA, "RIGHT", -2 },
    { "UIForeverRecurso", RECURSO, "LEFT", 2 },
  },
}
for unidade, textos in pairs(TEXTOS) do
  local base = "unitframe.units." .. unidade
  numero(base .. ".health.text_format", "", VIDA)
  numero(base .. ".power.text_format", "", RECURSO)
  for _, t in ipairs(textos) do
    table.insert(UIForeverConfig.elvui, { base .. ".customTexts." .. t[1], textoProprio(t[2], t[3], t[4], t[5]) })
  end
  numero(base .. ".castbar.customTimeFont.enable", true, false) -- tempo da barra de lancamento
  numero(base .. ".castbar.customTimeFont.font", NUMEROS.fonte, "PT Sans Narrow")
end

-- Nivel do alvo (dono, 2026-11-06, noite: "o nivel do nightsaber esta ilegivel").
-- No ElvUI o nivel vem na mesma linha do nome, na Homespun 10 de pixel, no painel
-- de info embaixo do quadro, e por isso a 0.4.0 o deixou de fora. Agora o nivel
-- sai do nome e vira texto proprio na ponta direita do painel, com a cor de
-- dificuldade e o "+" de elite; o nome continua no centro, na fonte de antes.
numero("unitframe.units.target.name.text_format", "[classcolor][name]",
  "[classcolor][name] [difficultycolor][smartlevel] [shortclassification]")
table.insert(UIForeverConfig.elvui, { "unitframe.units.target.customTexts.UIForeverNivel", {
  enable = NUMEROS.ligado, text_format = "[difficultycolor][smartlevel][shortclassification]",
  attachTextTo = "InfoPanel", justifyH = "RIGHT", xOffset = -4, yOffset = 0,
  font = NUMEROS.fonte, size = NUMEROS.tamanhoNivel, fontOutline = NUMEROS.contorno,
} })

-- 1c. Quadro do pet legivel (dono, 2026-11-06, noite: "como eu cuido do meu pet,
-- com uma UI aceitavel"). A barra do pet ja muda de cor com a felicidade
-- (health.colorHappiness, padrao do ElvUI no Forever: verde Happy, amarelo
-- Content, vermelho Unhappy). Sobre ela, em Expressway: a felicidade em palavra,
-- na mesma cor, a esquerda (tags happiness:color e happiness:full do ElvUI, que
-- so existem no cacador com pet), e a vida em % a direita. O nome fica no centro.
-- Para desfazer: PET.ligado = false e /reload.
local PET = { ligado = true }
for nome, texto in pairs({
  UIForeverFelicidade = { "[happiness:color][happiness:full]", "LEFT", 2 },
  UIForeverVidaPet = { "||cFF29CC00[perhp<%]||r", "RIGHT", -2 },
}) do
  local t = textoProprio(texto[1], texto[2], texto[3])
  t.enable = PET.ligado
  table.insert(UIForeverConfig.elvui, { "unitframe.units.pet.customTexts." .. nome, t })
end

-- contagem das auras nos quadros (pilhas)
for _, unidade in ipairs({ "player", "target", "pet", "targettarget", "focus" }) do
  for _, grupo in ipairs({ "buffs", "debuffs", "auras" }) do
    numero("unitframe.units." .. unidade .. "." .. grupo .. ".countFont", NUMEROS.fonte, "PT Sans Narrow")
  end
end

-- botoes: a tecla (1 a 6, S1, C1...) e a contagem (municao, cargas, reagentes);
-- o nome da macro e texto e fica de fora
for _, barra in ipairs({ "bar1", "bar2", "bar3", "bar4", "bar5", "bar6", "barPet", "stanceBar" }) do
  local base = "actionbar." .. barra
  numero(base .. ".hotkeyFont", NUMEROS.fonte, "Homespun")
  numero(base .. ".hotkeyFontOutline", NUMEROS.contorno, "MONOCHROMEOUTLINE")
  numero(base .. ".hotkeyFontSize", NUMEROS.tamanhoBotao, 10)
  numero(base .. ".countFont", NUMEROS.fonte, "Homespun")
  numero(base .. ".countFontOutline", NUMEROS.contorno, "MONOCHROMEOUTLINE")
  numero(base .. ".countFontSize", NUMEROS.tamanhoBotao, 10)
end

-- auras perto do minimapa: a contagem (o tempo ja sai em Expressway)
for _, grupo in ipairs({ "buffs", "debuffs" }) do
  numero("auras." .. grupo .. ".countFont", NUMEROS.fonte, "Homespun")
  numero("auras." .. grupo .. ".countFontOutline", NUMEROS.contorno, "MONOCHROMEOUTLINE")
  numero("auras." .. grupo .. ".countFontSize", NUMEROS.tamanhoBotao, 10)
end

-- placas de nome: o percentual de vida e o nivel (o nome fica)
for _, placa in ipairs({ "FRIENDLY_PLAYER", "FRIENDLY_NPC", "ENEMY_PLAYER", "ENEMY_NPC" }) do
  numero("nameplates.units." .. placa .. ".health.text.font", NUMEROS.fonte, "PT Sans Narrow")
  numero("nameplates.units." .. placa .. ".level.font", NUMEROS.fonte, "PT Sans Narrow")
  numero("nameplates.units." .. placa .. ".health.text.fontSize", NUMEROS.tamanhoPlaca, 11)
  numero("nameplates.units." .. placa .. ".level.fontSize", NUMEROS.tamanhoPlaca, 11)
end

-- Elite nas placas de nome dos inimigos, sem precisar clicar nem olhar o retrato
-- (pedido do dono em 2026-12-12: "estou dando engage em mobs de elite sem perceber, e isso
-- ja me custou algumas mortes"). O unico sinal que havia era o "+" verde pequeno depois do
-- nivel. Agora, em todo NPC inimigo elite, raro elite ou chefe do mundo: (1) o dragao do
-- ElvUI ao lado da barra, grande; (2) o NOME em dourado (so o texto do nome, a barra nao
-- muda, para nao confundir com mob neutro, em amarelo, nem com hostil, em vermelho).
-- O dourado e a tag [uifelite], registrada pelo UIForever (secao 17 do motor); mob comum
-- nao ganha nada e fica com a cor de reacao de sempre. A cor e ambar, de proposito mais
-- laranja que o amarelo do neutro (E6B300), para nao se confundirem; troque em eliteNome.cor.
-- Para voltar: eliteNome.ligado = false, eliteIcon.enable = false e o formato
-- [reactioncolor][name], e /reload.
UIForeverConfig.eliteNome = { ligado = true, cor = "FF9F1C" }
table.insert(UIForeverConfig.elvui, { "nameplates.units.ENEMY_NPC.eliteIcon.enable", true })
table.insert(UIForeverConfig.elvui, { "nameplates.units.ENEMY_NPC.eliteIcon.size", 32 })
table.insert(UIForeverConfig.elvui, { "nameplates.units.ENEMY_NPC.eliteIcon.position", "LEFT" })
table.insert(UIForeverConfig.elvui, { "nameplates.units.ENEMY_NPC.eliteIcon.xOffset", -2 })
table.insert(UIForeverConfig.elvui, { "nameplates.units.ENEMY_NPC.eliteIcon.yOffset", 0 })
table.insert(UIForeverConfig.elvui, { "nameplates.units.ENEMY_NPC.name.format",
  "[reactioncolor][uifelite][name]" })

-- Placas de nome de jogadores e NPCs amigos (nome, nivel e barra de vida): sem elas na
-- cidade e no mundo aberto, onde eram dezenas de barras sobre a tela (print do dono em
-- 2026-12-12: "spam cabuloso de barras de HP"); com elas nos tipos de instancia abaixo
-- (o dono gosta delas em dungeon). Inimigo segue com placa em todo lugar. Tipos do
-- IsInInstance: party (dungeon), raid, pvp (campo de batalha), arena, scenario.
-- O UIForever liga e desliga os CVars nameplateShowFriendlyPlayers e
-- nameplateShowFriendlyNpcs a cada entrada no mundo (UIForever.lua, secao 16).
UIForeverConfig.placasAmigas = {
  ligado = true,
  ondeMostrar = { party = true, raid = true, pvp = false, arena = true, scenario = true },
}

-- 1d. Layout por classe (0.16.0, dono, 2026-12-24: "o Xama tem botao demais, eu vou precisar
-- de uma quarta linha de action bar"). O perfil do ElvUI e um so para os quatro personagens,
-- entao estas linhas trocam as de mesmo caminho da secao 1 so enquanto a classe esta em jogo;
-- o login de outra classe grava de volta o valor da secao 1. Por isso todo caminho daqui
-- tem de existir la, e o que o dono mudar no jogo nestes caminhos dura ate a troca de classe.
-- Xama: a barra 4 (Alt, slots 37 a 48) desce uma linha com tudo o que tem, e a barra 5
-- (slots 49 a 60, vazia) entra no lugar dela com o Ctrl (teclasClasse, secao 3b). Linhas em
-- 175, 139, 103 e 67; a barra de XP termina em 61. Nos outros nao cabe sem mexer: a barra de
-- posturas (as auras do paladino) fica em 58.
-- Para desfazer: apague a tabela SHAMAN daqui e a da secao 3b e de /reload.
UIForeverConfig.elvuiClasse = {
  SHAMAN = {
    { "movers.ElvAB_4", "BOTTOM,ElvUIParent,BOTTOM,0,67" },
    { "movers.ElvAB_5", "BOTTOM,ElvUIParent,BOTTOM,0,103" },
    { "actionbar.bar5.enabled", true },
    { "actionbar.bar5.buttonSize", 34 },
    { "actionbar.bar5.buttonSpacing", 1 },
    { "actionbar.bar5.showGrid", true },
    { "actionbar.bar5.hotkeytext", true },
  },
}

-- barra de vida do tooltip
numero("tooltip.healthBar.font", NUMEROS.fonte, "PT Sans Narrow")

-- Fontes de numero da propria Blizzard (contagem de itens nas bolsas do
-- Baganator e nas janelas do jogo, NumberFontNormal e afins): o ElvUI as poe na
-- fonte geral; o UIForever troca so a fonte, mantendo tamanho e contorno, logo
-- depois de cada E:UpdateBlizzardFonts (UIForever.lua, secao 1b).
UIForeverConfig.fonteNumeros = { ligado = NUMEROS.ligado, fonte = NUMEROS.fonte }

-- Altura minima e maxima ao arrastar a borda de cima de um chat.
UIForeverConfig.chatAlturaMin = 60
UIForeverConfig.chatAlturaMax = 700

-- 2. Minimapa grande: Shift+M multiplica a escala; outro Shift+M volta.
UIForeverConfig.minimapaEscala = 2.2

-- 3. Teclas (valem para todos os personagens). Desde a 0.17.0 e so o ponto de partida: o que o
-- dono troca no jogo (/kb) fica em UIForeverCharDB.teclasDono e vence esta lista. Esquema escolhido pelo dono em
-- 2026-11-05: A/D andam de lado, habilidades em volta do WASD, Shift dobra a
-- barra, laterais do mouse (Logitech G703) na barra do rodape.
-- Barra 1 do ElvUI = ACTIONBUTTON, barra 3 = MULTIACTIONBAR3BUTTON,
-- barra 2 (rodape) = ELVUIBAR2BUTTON.
-- Fora daqui (do GuiaForever, escolha do dono): Shift+roda e clique da roda
-- para o pet.
UIForeverConfig.teclas = {
  { "A", "STRAFELEFT" },
  { "D", "STRAFERIGHT" },

  { "1", "ACTIONBUTTON1" }, { "2", "ACTIONBUTTON2" }, { "3", "ACTIONBUTTON3" },
  { "4", "ACTIONBUTTON4" }, { "5", "ACTIONBUTTON5" }, { "6", "ACTIONBUTTON6" },
  { "Q", "ACTIONBUTTON7" }, { "E", "ACTIONBUTTON8" }, { "R", "ACTIONBUTTON9" },
  { "F", "ACTIONBUTTON10" }, { "T", "ACTIONBUTTON11" }, { "G", "ACTIONBUTTON12" },
  -- "=" solto, como no bindings-cache do Hexumlite ("bind = NONE"): sem ele o botao 12 mostra
  -- "=" no lugar do G. Pedido do dono em 2026-12-18 (Rurik com as teclas do Hexumlite).
  -- "NONE" desfaz a tecla (UIForever.lua, secao 2, desde a 0.14.0).
  { "=", "NONE" },
  -- o mesmo com o 0 e o "-", que apareciam no lugar do F e do T (dono, 2026-12-24)
  { "0", "NONE" }, { "-", "NONE" },

  { "SHIFT-1", "MULTIACTIONBAR3BUTTON1" }, { "SHIFT-2", "MULTIACTIONBAR3BUTTON2" },
  { "SHIFT-3", "MULTIACTIONBAR3BUTTON3" }, { "SHIFT-4", "MULTIACTIONBAR3BUTTON4" },
  { "SHIFT-5", "MULTIACTIONBAR3BUTTON5" }, { "SHIFT-6", "MULTIACTIONBAR3BUTTON6" },
  { "SHIFT-Q", "MULTIACTIONBAR3BUTTON7" }, { "SHIFT-E", "MULTIACTIONBAR3BUTTON8" },
  { "SHIFT-R", "MULTIACTIONBAR3BUTTON9" }, { "SHIFT-F", "MULTIACTIONBAR3BUTTON10" },
  { "SHIFT-T", "MULTIACTIONBAR3BUTTON11" }, { "SHIFT-G", "MULTIACTIONBAR3BUTTON12" },

  { "Z", "ELVUIBAR2BUTTON1" }, { "X", "ELVUIBAR2BUTTON2" }, { "V", "ELVUIBAR2BUTTON3" },
  { "CTRL-1", "ELVUIBAR2BUTTON4" }, { "CTRL-2", "ELVUIBAR2BUTTON5" },
  { "CTRL-3", "ELVUIBAR2BUTTON6" }, { "CTRL-4", "ELVUIBAR2BUTTON7" },
  { "BUTTON4", "ELVUIBAR2BUTTON8" }, { "BUTTON5", "ELVUIBAR2BUTTON9" },

  -- o que as teclas acima tiraram do lugar
  { "CTRL-R", "REPLY" },
  { "CTRL-V", "NAMEPLATES" },
  { "CTRL-X", "SITORSTAND" }, -- sentar e descer na agua (era o X); pedido do dono em 2026-11-05

  { "SHIFT-M", "UIFOREVER_MINIMAPA" },
  -- "*" no botao de convite da janela de LFG (dono, 2026-12-25): o do teclado numerico e o do
  -- Shift+8 (ABNT2)
  { "NUMPADMULTIPLY", "UIFOREVER_CONVITE" }, { "SHIFT-8", "UIFOREVER_CONVITE" },

  -- Terceira barra (barra 4 do ElvUI, 0.8.0): Alt + as mesmas 12 teclas, na mesma
  -- ordem das barras 1 e 3, para cada coluna da tela ser uma tecla fisica (decisao do
  -- modder, a pedido do dono em 2026-12-12: "sem que eu mude muito o layout de minhas
  -- maos"). Nenhuma dessas teclas tinha uso no bindings-cache da conta nem no do
  -- Hexumlite. Custo: o Alt e a tecla padrao de "lancar em si mesmo", entao magia de
  -- alvo amigo nesta linha vai sempre no proprio personagem.
  { "ALT-1", "MULTIACTIONBAR4BUTTON1" }, { "ALT-2", "MULTIACTIONBAR4BUTTON2" },
  { "ALT-3", "MULTIACTIONBAR4BUTTON3" }, { "ALT-4", "MULTIACTIONBAR4BUTTON4" },
  { "ALT-5", "MULTIACTIONBAR4BUTTON5" }, { "ALT-6", "MULTIACTIONBAR4BUTTON6" },
  { "ALT-Q", "MULTIACTIONBAR4BUTTON7" }, { "ALT-E", "MULTIACTIONBAR4BUTTON8" },
  { "ALT-R", "MULTIACTIONBAR4BUTTON9" }, { "ALT-F", "MULTIACTIONBAR4BUTTON10" },
  { "ALT-T", "MULTIACTIONBAR4BUTTON11" }, { "ALT-G", "MULTIACTIONBAR4BUTTON12" },

  -- Ctrl+H esconde e devolve a HUD (secao 9). A tecla clica num botao sem desenho do
  -- proprio UIForever, entao nao depende do Bindings.xml.
  { "CTRL-H", "CLICK UIForeverHUDBotao:LeftButton" },

  -- J abre o GuiaForever (dono, 2026-11-05, noite); tira a J da janela de guilda,
  -- que continua no menu do jogo.
  { "J", "GUIAFOREVER_JANELA" },
}

-- 3b. Teclas por classe (0.16.0): entram por cima das da secao 3 so na classe dona. As que
-- nao existem na secao 3 sao soltas no login de outra classe, porque o conjunto de teclas da
-- conta e dividido por quem nao tem o proprio.
-- Xama: Ctrl + as 12 teclas da barra 1, na mesma ordem, na barra 5 (terceira linha, secao 1d).
-- Saem do lugar, so no xama: Ctrl+1 a Ctrl+4 da barra do rodape (os botoes 4 a 7 dela ficam no
-- clique) e o Ctrl+R de responder sussurro, que vira Ctrl+Shift+R.
UIForeverConfig.teclasClasse = {
  SHAMAN = {
    { "CTRL-1", "MULTIACTIONBAR2BUTTON1" }, { "CTRL-2", "MULTIACTIONBAR2BUTTON2" },
    { "CTRL-3", "MULTIACTIONBAR2BUTTON3" }, { "CTRL-4", "MULTIACTIONBAR2BUTTON4" },
    { "CTRL-5", "MULTIACTIONBAR2BUTTON5" }, { "CTRL-6", "MULTIACTIONBAR2BUTTON6" },
    { "CTRL-Q", "MULTIACTIONBAR2BUTTON7" }, { "CTRL-E", "MULTIACTIONBAR2BUTTON8" },
    { "CTRL-R", "MULTIACTIONBAR2BUTTON9" }, { "CTRL-F", "MULTIACTIONBAR2BUTTON10" },
    { "CTRL-T", "MULTIACTIONBAR2BUTTON11" },
    -- pings (dono, 2026-12-25): a tecla de fabrica da roda e a G, que aqui e da barra 1
    { "CTRL-G", "TOGGLEPINGLISTENER" },
    { "CTRL-SHIFT-R", "REPLY" },
    -- lateral do mouse no lugar do Ctrl+G no botao 12 (dono, 2026-12-25); o botao 8 do rodape, da
    -- Rage of the Farseer no 40, fica no clique
    { "BUTTON4", "MULTIACTIONBAR2BUTTON12" },
  },
}

-- 4. O que fica em cada botao, por classe. Slot = numero da acao:
-- barra 1 = 1 a 12, barra 2 (rodape) = 13 a 21, barra 3 = 25 a 36,
-- barra 6 (so clique; desligada em 2026-12-13, secao 1) = 61 a 66.
-- { macro = "nome" } usa a macro se ela existir; { magia = "nome" } usa a magia
-- se o personagem ja a conhece (nome em ingles, cliente enUS). Os dois juntos:
-- a macro vence; com espera = true (0.7.0), a macro so entra quando a magia ja e
-- conhecida (antes disso o slot fica vazio, sem o icone "?"). Magia aprendida depois entra sozinha no slot dela, se o slot
-- estiver vazio. Desde a 0.2.0 o que o dono pos ou tirou de um slot fica: o
-- UIForever so mexe no slot enquanto ele tiver o que o proprio UIForever pos.
UIForeverConfig.gerenciados = { { 1, 12 }, { 13, 21 }, { 25, 36 }, { 49, 59 }, { 61, 66 } }

UIForeverConfig.barras = {
  -- Hexumlite (BM). Magias e niveis: Method, guia de leveling de cacador de
  -- 03/11 (ficha do personagem). Macros: GuiaForever (Gladius e leak).
  HUNTER = {
    -- barra 1: 1 2 3 4 5 6 Q E R F T G
    [1] = { macro = "sting_Auto", magia = "Serpent Sting" },  -- macro do GuiaForever (dono, 2026-11-05)
    [2] = { magia = "Arcane Shot" },
    [3] = { magia = "Multi-Shot" },
    [4] = { magia = "Aimed Shot" },
    [5] = { macro = "mark_Conc", magia = "Hunter's Mark" },  -- marca e manda o pet, depois Concussive Shot (dono, 2026-11-06, noite); antes mark_Pet (leak) e a do Gladius
    [6] = { macro = "Burst", magia = "Rapid Fire" },
    [7] = { macro = "raptor_Mongoose", magia = "Raptor Strike" },  -- macro do GuiaForever, Raptor Strike + Mongoose Bite (leak; dono, 2026-11-18)
    [8] = { magia = "Wing Clip" },
    [9] = { macro = "pet_AllInOne", magia = "Mend Pet" },
    [10] = { magia = "Auto Shot" },
    [11] = { magia = "Summon Hawk" },
    [12] = { magia = "Mongoose Bite" },
    -- barra 2 (rodape): Z X V Ctrl+1 Ctrl+2 Ctrl+3 Ctrl+4 mouse4 mouse5
    [13] = { macro = "Taunt" },
    [14] = { macro = "cancel_Cheetah" },
    [15] = { macro = "RXPTargeting" },
    [16] = { macro = "feed_Pet", magia = "Feed Pet" },  -- macro criada pelo GuiaForever depois de aprender o Feed Pet; ate la vale a magia (dono, 2026-11-06)
    [17] = { magia = "Dismiss Pet" },
    [18] = { magia = "Tame Beast" },
    [19] = { macro = "eagle_Eye", magia = "Eagle Eye" },
    [20] = { magia = "Concussive Shot" },
    [21] = { macro = "Freezing Trap", magia = "Freezing Trap" },
    -- barra 3: Shift + 1 2 3 4 5 6 Q E R F T G
    [25] = { macro = "aspect_Hawk", magia = "Aspect of the Hawk" },
    [26] = { magia = "Aspect of the Monkey" },
    [27] = { macro = "aspect_Cheetah", magia = "Aspect of the Cheetah" },
    [28] = { magia = "Frost Trap" },
    [29] = { magia = "Immolation Trap" },
    [30] = { magia = "Explosive Trap" },
    [31] = { magia = "Disengage" },
    [32] = { magia = "Feign Death" },
    [33] = { magia = "Intimidation" },
    [34] = { magia = "Flare" },
    [35] = { magia = "Scare Beast" },
    [36] = { magia = "Distracting Shot" },
    -- barra 5 (recargas da rotacao, sem tecla): slots 49 a 59 sem plano fixo; as
    -- magias vem de UIForeverConfig.barraRecargas.HUNTER, na ordem, sem buracos
    -- barra 6 (clique)
    [61] = { magia = "Track Beasts" },
    [62] = { magia = "Track Humanoids" },
    [63] = { magia = "Track Hidden" },
    [64] = { magia = "Track Undead" },
    [65] = { magia = "Beast Lore" },
    [66] = { macro = "Attack_Speed" },
  },
  -- Ignatius Stonejaw (Human, Paladin Protection). Magias e niveis: tabela 12.6 do
  -- GuiaForever\ARQUITETURA.md (Naowh). Macros: GuiaForeverMacros.PALADIN (Jurdi e
  -- Deadmanfred). Teclas: as do cacador (UIForeverConfig.teclas, sem mudanca).
  PALADIN = {
    -- barra 1: 1 2 3 4 5 6 Q E R F T G
    [1] = { macro = "strike_Holy", magia = "Holy Strike", espera = true },  -- macro do GuiaForever (Jurdi, 2026-11-08)
    [2] = { macro = "judge_Start", magia = "Judgement", espera = true },  -- macro do GuiaForever (Jurdi, 2026-11-08)
    [3] = { magia = "Seal of Fury" },
    [4] = { magia = "Consecration" },
    [5] = { magia = "Exorcism" },
    [6] = { magia = "Hammer of Wrath" },
    [7] = { magia = "Hammer of Justice" },
    [8] = { magia = "Holy Shield" },
    [9] = { magia = "Flash of Light" },
    [10] = { macro = "attack_Start" },  -- so ataque (Deadmanfred, 2026-11-08)
    [11] = { magia = "Lay on Hands" },
    [12] = { macro = "bubble_Cancel", magia = "Divine Shield", espera = true },  -- bolha que lanca e cancela (Jurdi, 2026-11-08)
    -- barra 2 (rodape): Z X V Ctrl+1 Ctrl+2 Ctrl+3 Ctrl+4 mouse4 mouse5
    [13] = { magia = "Blessing of Wisdom" },
    [14] = { macro = "cleanse_Mouse", magia = "Purify" },  -- Purify no 8; Cleanse no 42 (macro refeita pelo Lembretes)
    [15] = { macro = "RXPTargeting" },
    [16] = { magia = "Seal of Justice" },
    [17] = { magia = "Concentration Aura" },
    [18] = { magia = "Turn Undead" },
    [19] = { magia = "Seal of Wisdom" },
    [20] = { macro = "bop_Mouse", magia = "Blessing of Protection", espera = true },
    [21] = { macro = "bof_Mouse", magia = "Blessing of Freedom", espera = true },
    -- barra 3: Shift + 1 2 3 4 5 6 Q E R F T G
    [25] = { magia = "Righteous Fury" },
    [26] = { magia = "Retribution Aura" },
    [27] = { magia = "Blessing of Kings" },
    [28] = { magia = "Blessing of Might" },
    [29] = { magia = "Holy Light" },
    [30] = { magia = "Devotion Aura" },
    [31] = { magia = "Divine Protection" },
    [32] = { magia = "Seal of the Crusader" },
    [33] = { magia = "Seal of Righteousness" },
    [34] = { magia = "Redemption" },
    [35] = { magia = "Seal of Light" },
    [36] = { magia = "Divine Intervention" },
    -- barra 5 (recargas da rotacao, sem tecla): sem slots 49 a 59 fixos; as magias vem de
    -- UIForeverConfig.barraRecargas.PALADIN. Sem barra 6 (clique).
  },
  -- Rurik Thunderfist (Dwarf, Shaman Enhancement), 2026-12-18: mapa aprovado pelo dono, da rotacao do
  -- Nizar GG (comum\fontes\builds\nizargg-shaman.md). Sem macros proprias. Teclas: as de sempre.
  SHAMAN = {
    -- barra 1: 1 2 3 4 5 6 Q E R F T G
    [1] = { magia = "Lightning Bolt" },
    [2] = { magia = "Flame Shock" },
    [3] = { magia = "Earth Shock" },
    [4] = { magia = "Stormstrike" },
    [5] = { magia = "Searing Totem" },
    [6] = { magia = "Fire Nova" },
    [7] = { magia = "Lightning Shield" },
    [8] = { magia = "Ghost Wolf" },
    [9] = { magia = "Healing Wave" },
    [10] = { magia = "Rockbiter Weapon" },
    [11] = { magia = "Flametongue Weapon" },
    [12] = { magia = "Windfury Weapon" },
    -- barra 2 (rodape): Z X V, quatro sem tecla (o Ctrl e da barra 5, secao 3b), mouse4 mouse5
    [13] = { magia = "Cure Poison" },
    [14] = { magia = "Cure Disease" },
    [15] = { macro = "RXPTargeting" },
    [16] = { magia = "Lesser Healing Wave" },
    [17] = { magia = "Chain Lightning" },
    [20] = { magia = "Rage of the Farseer" },
    -- barra 3: Shift + 1 2 3 4 5 6 Q E R F T G
    [25] = { magia = "Strength of Earth Totem" },
    [26] = { magia = "Windfury Totem" },
    [27] = { magia = "Mana Spring Totem" },
    [28] = { magia = "Magma Totem" },
    [29] = { magia = "Stoneclaw Totem" },
    [30] = { magia = "Earthbind Totem" },
    [31] = { magia = "Totemic Recall" },
    [32] = { magia = "Flametongue Totem" },
    [33] = { magia = "Frost Shock" },
    [34] = { magia = "Purge" },
    [35] = { magia = "Tremor Totem" },
    [36] = { magia = "Astral Recall" },
    -- barra 5 (Ctrl, slots 49 a 60) e barra 4 (Alt, 37 a 48): sem plano, sao do dono
  },
}

-- 4b. Barra 5 compacta (0.6.0). Para cada classe, as magias na ordem do nivel em
-- que chegam (Method; Mongoose Bite e Immolation Trap pelo Kargoz e pela
-- MetaGoblin; as armadilhas dividem 30 s, Aimed Shot divide a recarga com o
-- Multi-Shot, Summon Hawk divide 6 s com o Arcane Shot). So as que o personagem
-- ja conhece entram, nos slots seguidos a partir do 49, e a barra 5 do ElvUI
-- ganha esse numero de botoes (minimo 1), centrada no mover dela.
-- Desligada em 2026-11-15 (dono: "nao preciso dessa barra"): a lista mudou de
-- nome e o codigo, que so le barraRecargas, deixa de usa-la. Sem lista, os slots
-- 49 a 59 ficam sem plano, o UIForever limpa os que ele mesmo tinha preenchido
-- (o que o dono pos fica) e nao redimensiona mais a barra 5.
UIForeverConfig.barraRecargasDesligada = {
  HUNTER = { "Raptor Strike", "Arcane Shot", "Concussive Shot", "Mongoose Bite", "Immolation Trap",
    "Multi-Shot", "Aimed Shot", "Summon Hawk", "Rapid Fire", "Intimidation", "Bestial Wrath" },
  PALADIN = { "Judgement", "Holy Strike", "Hammer of Justice", "Consecration", "Exorcism", "Holy Shield", "Hammer of Wrath" },
}

-- 4c. Margem das janelas do jogo (0.6.0, dono, 2026-11-06). O RestedXP fica no
-- alto a esquerda e o painel Agora do GuiaForever logo embaixo dele; vendedor,
-- missao, treinador, talentos e livro abrem a direita dessa coluna. A margem e a
-- borda direita da coluna (lado esquerdo do RXPFrame mais o maior entre a largura
-- dele e a do GuiaForeverAgora, ou larguraMinima se o painel nao existir) mais
-- folga. Desligado, ou sem RestedXP, a margem volta ao padrao do jogo (16).
UIForeverConfig.margemJanelas = { ligado = true, folga = 8, larguraMinima = 360 }

-- 4d. Chat da esquerda de volta no painel de baixo (0.6.0). O Edit Mode da
-- Blizzard reposiciona o ChatFrame1 e o ElvUI so o devolve ao LeftChatPanel se o
-- achar sobre o painel; ver UIForever.lua, secao 9.
UIForeverConfig.chatNoPainel = true

-- 5. Opcoes do menu do jogo (CVars), gravadas pela API oficial (SetCVar).
-- Cada linha e gravada uma vez por personagem, quando o valor daqui muda; o que
-- o dono mudar depois no menu fica ate este arquivo mudar aquela linha.
-- Pedido do dono em 2026-11-05.
UIForeverConfig.cvars = {
  -- Options > Controls > Auto Loot
  { "autoLootDefault", "1" },
  -- Options > Nameplates > NPC Names = All NPCs: nome em todo NPC, de qualquer
  -- cor (escolha do dono). Sao os cinco CVars que o proprio menu grava nessa
  -- opcao (Blizzard_SettingsDefinitions_Frame/Nameplates.lua do Forever).
  { "UnitNameNPC", "1" },
  { "UnitNameHostleNPC", "0" },
  { "UnitNameInteractiveNPC", "0" },
  { "UnitNameFriendlySpecialNPCName", "0" },
  { "ShowQuestUnitCircles", "1" },
  -- Timers nativos do Forever (pedido do dono em 2026-11-05, noite: "timer de
  -- auto attack e outros timers uteis"). Os dois sao da Blizzard e lidam com
  -- os valores secretos de combate por dentro, o que addon nao consegue.
  -- Swing Timer (Options > Advanced): barras de mao principal (melee weave) e a
  -- distancia (Auto Shot), addon Blizzard_SwingTimer, so no Forever. Lugar,
  -- tamanho e "sempre / em combate" ficam no Edit Mode.
  { "showSwingTimer", "1" },
  -- Cooldown Manager (Options > Advanced > Enable Cooldown Manager): recargas e
  -- buffs escolhidos no painel dele, dentro do jogo. Desligado em 2026-11-06,
  -- noite, por escolha do dono: a barra de recargas da rotacao (barra 5) faz o
  -- papel, e os icones pequenos dele, sem magias escolhidas, so duplicavam.
  { "cooldownViewerEnabled", "0" },
  -- M abre o mapa maximizado (dono, 2026-11-08: "o mapa do M e pequeno demais").
  -- E o mesmo CVar que o botao de maximizar do mapa grava
  -- (QuestLogOwnerMixin:HandleUserActionMaximizeSelf); o botao de minimizar
  -- volta para a janela e fica, porque esta linha so e gravada uma vez.
  { "miniWorldMap", "0" },
  -- Medidor de dano nativo a vista (bloco 18) e zerado ao entrar numa instancia nova (dono,
  -- 2026-12-12). Para zerar na mao: engrenagem da janela.
  { "damageMeterEnabled", "1" },
  { "damageMeterResetOnNewInstance", "1" },
}

-- 5b. CVars por classe (pedido do dono em 2026-11-08, para o layout do paladino;
-- decisao do modder). CVar por personagem (CVars.lua do Forever: account false,
-- character true). Com ela em 0 o jogo deixa de por magia nova sozinho na barra do
-- paladino, e o UIForever poe no slot do plano (/uif bars). Gravada uma vez por
-- personagem, so para a classe da linha.
UIForeverConfig.cvarsClasse = {
  PALADIN = { { "AutoPushSpellToActionBar", "0" } },
  SHAMAN = { { "AutoPushSpellToActionBar", "0" } },  -- Rurik, do 1 (2026-12-18), para o mapa da barras.SHAMAN valer
}

-- 6. Barra de experiencia com a cara original da Blizzard (pedido do dono em
-- 2026-11-05), no lugar da barra de XP do ElvUI: o proprio modelo da barra do
-- Forever (ExpStatusBarTemplate), a moldura e os 20 segmentos do container da
-- Blizzard, mais um trecho com a XP das quests do log e, no tooltip, o que
-- falta para o proximo nivel. O texto da barra segue a opcao do jogo (aparece
-- ao passar o mouse, ou sempre, se o "status text" estiver ligado).
UIForeverConfig.barraXP = {
  ligada = true,
  -- metade do comprimento (dono, 2026-11-08), como a propria Blizzard faz no
  -- modo de controle: STATUS_BAR_CONTAINER_WIDTH_GAMEPAD = 1192 / 2 e
  -- STATUS_BAR_NUM_SEGMENTS_GAMEPAD = 20 / 2 (Camelot\StatusTrackingBarConstants.lua).
  -- Para voltar ao tamanho cheio: 1192 e 20.
  largura = 596,  -- era 1192 (STATUS_BAR_CONTAINER_WIDTH)
  altura = 17,    -- STATUS_BAR_CONTAINER_HEIGHT
  segmentos = 10, -- era 20 (STATUS_BAR_NUM_SEGMENTS)
  -- sem "ponto", a barra fica onde estava a barra de XP do ElvUI; para mudar:
  -- ponto = { "BOTTOM", "UIParent", "BOTTOM", 0, 44 },
  corQuests = { r = 1, g = 0.82, b = 0, a = 0.7 }, -- trecho das quests (amarelo de quest)
}

-- 7. Icones de cidade do Questie no minimapa e no mapa (dono, 2026-11-08: "o
-- icone dos vendedores e etc tem que aparecer no meu minimapa, tudo de
-- relevante tem de aparecer no minimapa"). Nomes das categorias do Questie
-- (QuestieMenu.lua e Townsfolk.lua). Os treinadores das profissoes que o
-- personagem tem ja aparecem ("Known Professions", ligado no Questie).
-- Estabulo, municao e comida de pet so existem para o cacador. Cada item so e
-- gravado quando entra nesta lista; o que o dono desmarcar depois no menu do
-- Questie (botao do Questie no minimapa) fica desmarcado.
UIForeverConfig.questie = {
  ligado = true,
  cidade = {
    "Repair", "Innkeeper", "Flight Master", "Stable Master", "Mailbox", "Banker", "Auctioneer",
    "Class Trainer", "Weapon Master",
    -- vendedores (submenu Vendor do Questie); Trade Goods tem linha e sal do Leatherworking
    "Ammo", "Pet Food", "Food", "Drink", "Bags", "Trade Goods",
  },
  escalaMinimapa = 1.0, -- tamanho dos icones de cidade no minimapa (o padrao do Questie e 0.7)
}

-- 8. Dragao do elite no retrato do alvo (dono, 2026-11-08: "preciso que seja
-- melhor indicado visualmente quando um inimigo e elite, eu gosto do dragao
-- dourado da UI da Blizzard"). A arte e a regra sao as do quadro de alvo da
-- Blizzard no Forever: elite = dragao dourado, chefe = dourado com asas, raro e
-- raro elite = prateado com asas. escala = 1 e o tamanho da Blizzard (em volta
-- de um retrato redondo de 58, aqui imaginario e centrado no retrato do ElvUI);
-- x (para fora do retrato) e y (para cima) acertam a posicao depois de ver no
-- jogo. Desligar: ligado = false e /reload.
UIForeverConfig.elite = { ligado = true, escala = 1.0, x = 0, y = 0 }

-- 9. Esconder a HUD (0.8.0, dono, 2026-12-12: "um botao para esconder toda a hud, e
-- abrir apenas os dialogos, auction house, comercios, etc, on demand"). Ctrl+H (secao 3)
-- ou /uif hud. Some o ElvUI inteiro e o que mais estiver na tela naquele instante; a
-- janela aberta depois aparece normal. Ao entrar em combate a HUD volta e fica (escolha
-- do dono). manter: nomes de quadros que nunca somem (ex.: "MinimapCluster").
-- Desligar: ligado = false e /reload (a tecla passa a nao fazer nada).
UIForeverConfig.hud = { ligado = true, manter = {} }

-- 10. RestedXP menor (0.8.0, dono, 2026-12-12: "poderia ser menor e mais discreto,
-- deixando em evidencia as informacoes que eu preciso saber sem necessitar de um
-- tracker gigante de objetivos"). Chaves do perfil do RestedXP (SettingsPanel.lua):
-- windowScale e a escala da janela (0.2 a 2); frameHeight e a altura da janela com a
-- lista de proximos passos, e abaixo de 30 a lista some e ficam o cabecalho e os
-- quadros do passo atual (GuideWindow.lua:2350). Cada valor so e gravado quando muda
-- aqui; o que o dono mudar depois no jogo (opcoes do RestedXP, ou arrastando a borda
-- da janela) fica. Para voltar: ligado = false, escala 1 nas opcoes do RestedXP e
-- arrastar a borda de baixo da janela (os valores de antes ficam no diario).
UIForeverConfig.rxp = {
  ligado = true,
  valores = {
    { "windowScale", 0.8 },
    { "frameHeight", 28 },
  },
}

-- 11. Retrato das barras (0.8.0): a cada saida ou /reload o UIForever grava em
-- UIForeverCharDB.retrato o que esta em cada botao (slots 1 a 72 e a barra do pet), as
-- magias conhecidas e as macros, para o modder propor o layout a partir do que o dono
-- tem de fato (os botoes sao do dono desde a 0.2.0 e nao ficam em disco). So leitura.
UIForeverConfig.retrato = true

-- 12. Convite de um clique na janela de LFG (0.8.0, dono, 2026-12-12: "quero um botao
-- de que se aparecer um tanque (ou qq outra classe q eu quiser), eu o convite em 1 click
-- spammado"). Botao ao lado do "Group Invite" da janela de LFG da Blizzard: cada clique
-- convida o proximo jogador sozinho da lista que sirva. No Auto (0.15.0, padrao), serve quem
-- cobre o que falta no grupo, dentro do papel e do nivel marcados no painel do Forever Guide;
-- o clique direito fixa um papel ou uma classe ate o proximo login. Sem ninguem que sirva, o
-- clique refaz a busca (0.18.0), com entreBuscas segundos entre uma e outra. som: toca o aviso de
-- ready check quando aparece o primeiro que serve. repetirDepois: segundos ate o mesmo jogador
-- poder ser convidado de novo (300 desde a 0.18.0: com um clique atras do outro, 60 insistiria
-- com quem ja recusou). largura: do botao, em unidades da UI.
-- Tecla: "Group Finder: refresh the list / invite", na secao UIForever do menu de teclas do jogo.
-- Desligar: ligado = false e /reload.
UIForeverConfig.convite = { ligado = true, som = true, repetirDepois = 300, entreBuscas = 5, largura = 180 }

-- 13. Medidor de dano nativo em duas janelas (0.13.0, dono, 2026-12-13: "configurar duas barras
-- da Blizzard de DPS, uma do lado da outra, no lugar do Skada; uma com o DPS da luta e a outra
-- com o DPS ate o reset e o dano total"). UIForever.lua, secao 18.
-- janelas[1] e a principal (a da direita) e janelas[2] fica a esquerda dela. sessao: "Current" (a
-- luta) ou "Overall" (ate o reset); tipo: "Dps", "DamageDone" ou outro de Enum.DamageMeterType.
-- O "DPS (dano total)" vem do formato Compact, no Edit Mode do medidor.
-- A gravacao acontece no logout, uma vez por personagem e por `versao`, e vale no carregamento
-- seguinte; depois disso, o que o dono trocar nas janelas fica. Para gravar de novo, suba `versao`.
-- ponto: o lugar da janela principal (o canto em que o Skada ficava). Se o dono mover o medidor
-- no Edit Mode, vale o dele. A segunda janela se arrasta pelo titulo.
-- Zerar na mao: engrenagem da janela, "Reset All Sessions"; por instancia, o CVar do bloco 5.
-- desligar: addons que saem de cena para este personagem (continuam instalados).
UIForeverConfig.medidor = {
  ligado = true,
  versao = 1,
  janelas = {
    { sessao = "Overall", tipo = "Dps" },
    { sessao = "Current", tipo = "Dps" },
  },
  ponto = { "BOTTOMRIGHT", "BOTTOMRIGHT", -2, 111 },
  espaco = 2,
  desligar = { "Skada" },
}

-- 19. Barras de ataque nativas do cacador (0.13.0, dono, 2026-12-13: "quero que use aquela
-- barrinha verde, com um trecho vermelho, para eu parar de me mover logo antes dele e nao
-- atrasar o tiro; embaixo dela, uma de melee weaving do mesmo tamanho"). UIForever.lua, secao 19.
-- A verde e o Swing Timer da Blizzard; lugar e tamanho dela seguem no Edit Mode, e a de melee
-- copia o tamanho e anda junto.
-- parado: tempo do tiro em que nao se pode andar, na velocidade base da arma (a haste divide);
-- zonaMorta: jardas entre o alcance minimo do tiro e o do golpe, atravessadas correndo. Os dois
-- vem de comum\fontes\builds\forever-hunter-wiki-melee-weaving.md.
-- somarLatencia: o servidor ve o passo atrasado pela latencia, entao o trecho cresce com ela
-- (ate latenciaMax segundos). folga: unidades entre as duas barras.
-- esconderYaHT: tira da tela as barras do YaHT; a roda de tracking dele continua.
UIForeverConfig.barrasAtaque = {
  ligado = true,
  folga = 0,
  corTiro = { 0.90, 0.10, 0.10 },
  corMelee = { 1.00, 0.55, 0.05 },
  parado = 0.5,
  zonaMorta = 6.67,
  somarLatencia = true,
  latenciaMax = 0.3,
  esconderYaHT = true,
}

-- 20. Windfury em coluna propria, so no xama (0.19.0, dono, 2026-12-25: "os tres batem na mesma
-- hora, os numeros sao meio que consumidos (...) e nem consigo ver a proveniencia disso").
-- UIForever.lua, secao 20. A Rajada: a cada proc do Windfury, em cima da placa do alvo, um selo com o
-- icone da origem e os golpes extras dele (arma em dourado, um de cada lado; totem em azul-gelo, a
-- direita), e embaixo o golpe branco. Quem diz de quem e cada golpe e o BattleText Forever, que no
-- xama mostra o resto do texto de combate e esconde os numeros do jogo; nos outros personagens ele
-- fica desligado. Sem o BattleText a rajada nao liga.
-- Medidas em pixels da tela (o desenho foi aprovado em 2560x1440); o codigo converte pela escala da UI.
-- golpe, extra, critico, falha: tamanho da letra do golpe branco, do extra, do extra critico e da
--   palavra de falha (Dodge, Parry...); o golpe branco critico usa o tamanho do extra.
-- golpeY: altura do golpe branco acima do topo da barra de vida da placa; andares: a das rajadas
--   (a primeira usa o andar de baixo; um proc antes de a anterior sair sobe um andar).
-- lado: o icone do selo; segura: segundos na tela depois do ultimo golpe da rajada; sozinho: os do
--   golpe branco sem proc; fixo: sem placa na tela, a altura acima do meio da tela.
-- fonte: o nome da fonte no LibSharedMedia (a do ElvUI). battletext = false: o UIForever nao mexe no
--   BattleText (e a rajada fica sem os golpes brancos dele).
-- Desligar: ligado = false e /reload, ou /uif wf off (o BattleText volta a mostrar os golpes brancos).
UIForeverConfig.windfury = {
  ligado = true,
  battletext = true,
  golpe = 32, extra = 44, critico = 62, falha = 26,
  golpeY = 74, andares = { 132, 192, 252 },
  lado = 34,
  segura = 1.25, sozinho = 0.9,
  fixo = 200,
  fonte = "Expressway",
  icone = { arma = "Interface\\Icons\\INV_Mace_04", totem = 136114 },
  cor = {
    golpe = { 1, 1, 1 },
    arma = { 1, 0.847, 0.22 },     -- #FFD838
    totem = { 0.451, 0.929, 1 },   -- #73EDFF
    falha = { 0.75, 0.75, 0.75 },
  },
}

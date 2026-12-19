-- Dados do GuiaForever: so dados, sem logica.
-- Fonte: fichas hexumlite-bull.md e rurik-thunderfist.md (2026-11-05).

GuiaForeverDados = {
  HUNTER = {
    personagem = "Hexumlite Bull",
    ordem = {
      [10] = "Deadly Aspects 1/5",
      [11] = "Deadly Aspects 2/5",
      [12] = "Deadly Aspects 3/5",
      [13] = "Deadly Aspects 4/5",
      [14] = "Deadly Aspects 5/5",
      [15] = "Focused Fire 1/2",
      [16] = "Focused Fire 2/2",
      [17] = "Improved Revive Pet 1/2",
      [18] = "Endurance Training 1/5",
      [19] = "Endurance Training 2/5",
      [20] = "Pathfinding 1/2",
      [21] = "Pathfinding 2/2",
      [22] = "TBD", [23] = "TBD", [24] = "TBD", [25] = "TBD",
      [26] = "TBD", [27] = "TBD", [28] = "TBD", [29] = "TBD",
      [30] = "TBD", [31] = "TBD", [32] = "TBD", [33] = "TBD",
      [34] = "TBD", [35] = "TBD", [36] = "TBD", [37] = "TBD",
      [38] = "TBD", [39] = "TBD", [40] = "TBD", [41] = "TBD",
      [42] = "TBD", [43] = "TBD", [44] = "TBD", [45] = "TBD",
      [46] = "TBD", [47] = "TBD", [48] = "TBD", [49] = "TBD",
      [50] = "TBD", [51] = "TBD", [52] = "TBD", [53] = "TBD",
      [54] = "TBD", [55] = "TBD", [56] = "TBD", [57] = "TBD",
      [58] = "TBD", [59] = "TBD", [60] = "TBD",
    },
    lei = {
      "Deadly Aspects 5/5 from 10 to 14",
      "Pathfinding 2/2, Bestial Swiftness and Unleashed Fury on row 3",
      "Summon Hawk and Ferocity 5/5 on row 4",
      "Intimidation and Bestial Discipline on row 5",
      "Frenzy",
      "Bestial Wrath at 40",
      "After 40: Marksmanship with Lethal Attacks and Careful Aim",
    },
    aberto = {
      { ponto = "Unleashed Fury",
        opcoes = { "Method: 4/5", "Kargoz: 5/5", "MetaGoblin: points, no number; alternates with Ferocity" } },
      { ponto = "Bestial Discipline",
        opcoes = { "Method: 2/2", "Kargoz: 1/2", "MetaGoblin: the key talent, right at 31" } },
      { ponto = "Spirit Bond",
        opcoes = { "Method: no", "Kargoz: 1 optional point", "MetaGoblin: yes" } },
      { ponto = "Improved Aspect of the Monkey",
        opcoes = { "Method: no", "Kargoz: 1 optional point", "MetaGoblin: no (only to solo elites with Screech)" } },
      { ponto = "Frenzy",
        opcoes = { "Method: 4/5", "Kargoz: 4/5", "MetaGoblin: 5/5" } },
      { ponto = "After 40",
        opcoes = {
          "Method: Marksmanship: Lethal Attacks 5/5, Careful Aim 5/5, Rapid Killing 2/2, Efficiency 3/5, Mortal Shots 5/5",
          "Kargoz: Marksmanship: crit, Careful Aim and Hawk Eye (range)",
          "MetaGoblin: Marksmanship (Lethal, Careful Aim, Rapid Killing), or respec to MM or SV at 40",
        } },
    },
  },

  -- Rurik: Nizar GG, video de 2026-12-14 (comum\fontes\builds\nizargg-shaman.md), escolhido pelo dono em
  -- 2026-12-18 ("esse video e a fonte da verdade"); substitui o DoubleZug. Ordem da fala, contada do 10 sem
  -- o perk Talented; nomes e ranks conferidos no SpellName do cliente (71542) e na arvore da Method.
  -- O Rurik tem o Talented 5/5 (dono, 2026-12-19): as chaves ficam contadas do 10 e o addon mostra cada
  -- ponto no nivel real, pelo adiantamento que le do jogo (ns.talentoAdiantado, ARQUITETURA.md secao 15).
  -- O respec do 44 (Elemental Weapons 3 -> 1, Anticipation 1 -> 3) fica em GuiaForeverDicas.SHAMAN.marcos.
  SHAMAN = {
    personagem = "Rurik Thunderfist",
    ordem = {
      [10] = "Thundering Strikes 1/5",
      [11] = "Thundering Strikes 2/5",
      [12] = "Thundering Strikes 3/5",
      [13] = "Thundering Strikes 4/5",
      [14] = "Thundering Strikes 5/5",
      [15] = "Mental Dexterity 1/3",
      [16] = "Mental Dexterity 2/3",
      [17] = "Mental Dexterity 3/3",
      [18] = "Ancestral Knowledge 1/5",
      [19] = "Ancestral Knowledge 2/5",
      [20] = "Shamanistic Focus 1/1",
      [21] = "Elemental Weapons 1/3",
      [22] = "Elemental Weapons 2/3",
      [23] = "Elemental Weapons 3/3",
      [24] = "Anticipation 1/3",
      [25] = "Stormstrike 1/1",
      [26] = "Improved Ghost Wolf 1/2",
      [27] = "Improved Ghost Wolf 2/2",
      [28] = "Flurry 1/5",
      [29] = "Flurry 2/5",
      [30] = "Improved Stormstrike 1/2",
      [31] = "Improved Stormstrike 2/2",
      [32] = "Spirit Weapons 1/1",
      [33] = "Mental Quickness 1/2",
      [34] = "Mental Quickness 2/2",
      [35] = "Maelstrom Weapon 1/5",
      [36] = "Maelstrom Weapon 2/5",
      [37] = "Maelstrom Weapon 3/5",
      [38] = "Maelstrom Weapon 4/5",
      [39] = "Maelstrom Weapon 5/5",
      [40] = "Rage of the Farseer 1/1",
      [41] = "Flurry 3/5",
      [42] = "Flurry 4/5",
      [43] = "Flurry 5/5",
      [44] = "Convection 1/5",
      [45] = "Convection 2/5",
      [46] = "Convection 3/5",
      [47] = "Convection 4/5",
      [48] = "Convection 5/5",
      [49] = "Elemental Devastation 1/3",
      [50] = "Elemental Devastation 2/3",
      [51] = "Elemental Devastation 3/3",
      [52] = "Call of Flame 1/3",
      [53] = "Call of Flame 2/3",
      [54] = "Elemental Focus 1/1",
      [55] = "Call of Flame 3/3",
      [56] = "Reverberation 1/5",
      [57] = "Reverberation 2/5",
      [58] = "Reverberation 3/5",
      [59] = "Trial by Fire 1/2",
      [60] = "Trial by Fire 2/2",
    },
  },

  -- Ignatius Stonejaw (Protection, tanque da dupla). Fonte: jogadores\guilherme\personagens\ignatius-stonejaw.md,
  -- secoes "Lei" e "As tres ordens, nivel a nivel" (2026-11-08), com as decisoes do dono da mesma
  -- noite: Prot no 22 (decisao 1) e Sanctified Judgement 3/3 (decisao 2). A decisao 3 (os 6 pontos
  -- livres de Prot ate o 52) e a 4 (53 a 60) estao abertas. Colunas: A = Perfect Gaming Weather,
  -- B = Deadmanfred, C = Jurdi (Method); a janela nunca mostra o nome da fonte (ARQUITETURA.md C1).
  -- Nomes conferidos no SpellName do cliente (wago.tools, build 1.60.1.70862) em 2026-11-08.
  PALADIN = {
    personagem = "Ignatius Stonejaw",
    ordem = {
      [10] = "Benediction 1/5",
      [11] = "Benediction 2/5",
      [12] = "Benediction 3/5",
      [13] = "Benediction 4/5",
      [14] = "Benediction 5/5",
      [15] = "TBD", [16] = "TBD", [17] = "TBD", [18] = "TBD", [19] = "TBD",  -- opcoes "ret" (B ou C)
      [20] = "Pursuit of Justice 1/2",
      [21] = "Pursuit of Justice 2/2",
      [22] = "Redoubt 1/5",
      [23] = "Redoubt 2/5",
      [24] = "Redoubt 3/5",
      [25] = "Redoubt 4/5",
      [26] = "Redoubt 5/5",
      [27] = "TBD", [28] = "TBD", [29] = "TBD", [30] = "TBD", [31] = "TBD",  -- opcoes "prot" (A, B ou C)
      [32] = "TBD", [33] = "TBD", [34] = "TBD", [35] = "TBD", [36] = "TBD",
      [37] = "TBD", [38] = "TBD", [39] = "TBD", [40] = "TBD", [41] = "TBD",
      [42] = "Holy Shield 1/1",
      [43] = "Reckoning 1/5",
      [44] = "Reckoning 2/5",
      [45] = "Reckoning 3/5",
      [46] = "Reckoning 4/5",
      [47] = "TBD", [48] = "TBD", [49] = "TBD", [50] = "TBD", [51] = "TBD",  -- opcoes "prot"
      [52] = "Shieldsworn 1/1",
      [53] = "TBD", [54] = "TBD", [55] = "TBD", [56] = "TBD",                 -- decisao 4, aberta
      [57] = "TBD", [58] = "TBD", [59] = "TBD", [60] = "TBD",
    },
    lei = {
      "Benediction 5/5 from 10 to 14 (Retribution)",
      "Improved Judgement 2/2 and Sanctified Judgement 3/3 from 15 to 19",
      "Pursuit of Justice 2/2 at 20 and 21",
      "Redoubt 5/5 from 22: Protection starts here, with a one-hander and shield",
      "Precision 3/3, Shield Specialization 2/2, Templar's Bulwark, Swift Judgement and Improved Righteous Fury 3/3 from 27 to 41",
      "Holy Shield at 42",
      "Reckoning 5/5 and Iron Creed 3/3 from 43 to 50",
      "Shieldsworn at 52 (31 points in Protection)",
    },
    aberto = {
      { ponto = "The 6 free Protection points (27 to 51)",
        opcoes = { "A, defense: Sacred Duty 2, Toughness 2, Anticipation 2",
                   "B, mana: Sacred Duty 2, Divine Intellect 4",
                   "C, more mana: Divine Intellect 5, Toughness 1" } },
      { ponto = "From 53 to 60",
        opcoes = { "A: Anticipation 5/5, Sanctified Judgement 3/3, Sacred Arbiter, Toughness 3/5",
                   "B: Conviction 3/3, Sacred Arbiter and 4 free points (Divine Intellect and Toughness, or Deflection)",
                   "C: respec into an endgame build at 60" } },
    },
    -- Opcoes lado a lado (ARQUITETURA.md secao 12.1): cada nivel "TBD" acima com uma decisao aqui
    -- mostra as colunas lado a lado ate o dono escolher. Rank = o ponto daquele nivel.
    opcoes = {
      { id = "ret", s = "Order from 15 to 19",
        colunas = {
          { id = "B", s = "Improved Judgement first" },
          { id = "C", s = "Sanctified Judgement first" },
        },
        niveis = {
          [15] = { B = "Improved Judgement 1/2", C = "Sanctified Judgement 1/3" },
          [16] = { B = "Improved Judgement 2/2", C = "Sanctified Judgement 2/3" },
          [17] = { B = "Sanctified Judgement 1/3", C = "Sanctified Judgement 3/3" },
          [18] = { B = "Sanctified Judgement 2/3", C = "Improved Judgement 1/2" },
          [19] = { B = "Sanctified Judgement 3/3", C = "Improved Judgement 2/2" },
        } },
      { id = "prot", s = "6 free Protection points",
        colunas = {
          { id = "A", s = "Defense", sub = "Sacred Duty 2, Toughness 2, Anticipation 2" },
          { id = "B", s = "Mana", sub = "Sacred Duty 2, Divine Intellect 4" },
          { id = "C", s = "More mana", sub = "Divine Intellect 5, Toughness 1" },
        },
        niveis = {
          [27] = { A = "Precision 1/3", B = "Precision 1/3", C = "Divine Intellect 1/5" },
          [28] = { A = "Precision 2/3", B = "Precision 2/3", C = "Divine Intellect 2/5" },
          [29] = { A = "Precision 3/3", B = "Precision 3/3", C = "Divine Intellect 3/5" },
          [30] = { A = "Sacred Duty 1/2", B = "Sacred Duty 1/2", C = "Divine Intellect 4/5" },
          [31] = { A = "Sacred Duty 2/2", B = "Sacred Duty 2/2", C = "Divine Intellect 5/5" },
          [32] = { A = "Shield Specialization 1/2", B = "Templar's Bulwark 1/1", C = "Precision 1/3" },
          [33] = { A = "Shield Specialization 2/2", B = "Shield Specialization 1/2", C = "Precision 2/3" },
          [34] = { A = "Templar's Bulwark 1/1", B = "Shield Specialization 2/2", C = "Precision 3/3" },
          [35] = { A = "Toughness 1/5", B = "Divine Intellect 1/5", C = "Shield Specialization 1/2" },
          [36] = { A = "Toughness 2/5", B = "Divine Intellect 2/5", C = "Shield Specialization 2/2" },
          [37] = { A = "Swift Judgement 1/1", B = "Swift Judgement 1/1", C = "Improved Righteous Fury 1/3" },
          [38] = { A = "Improved Righteous Fury 1/3", B = "Improved Righteous Fury 1/3", C = "Improved Righteous Fury 2/3" },
          [39] = { A = "Improved Righteous Fury 2/3", B = "Improved Righteous Fury 2/3", C = "Improved Righteous Fury 3/3" },
          [40] = { A = "Improved Righteous Fury 3/3", B = "Improved Righteous Fury 3/3", C = "Templar's Bulwark 1/1" },
          [41] = { A = "Anticipation 1/5", B = "Divine Intellect 3/5", C = "Swift Judgement 1/1" },
          [47] = { A = "Reckoning 5/5", B = "Iron Creed 1/3", C = "Reckoning 5/5" },
          [48] = { A = "Iron Creed 1/3", B = "Iron Creed 2/3", C = "Iron Creed 1/3" },
          [49] = { A = "Iron Creed 2/3", B = "Iron Creed 3/3", C = "Iron Creed 2/3" },
          [50] = { A = "Iron Creed 3/3", B = "Reckoning 5/5", C = "Iron Creed 3/3" },
          [51] = { A = "Anticipation 2/5", B = "Divine Intellect 4/5", C = "Toughness 1/5" },
        } },
    },
  },
}

-- Macros do personagem, criadas no login de cada personagem da classe quando a
-- versao do conjunto sobe (depois, /guia macros recria as que faltarem;
-- /guia macros desfazer apaga e o login nao recria mais).
-- Fontes: Gladius Gaming, video de 2026-11-02 (comum\fontes\builds\gladius-hunter.md),
-- texto transcrito dos prints do dono; leak, documento publico no HackMD
-- (comum\fontes\builds\leak-hunter-macros.md), texto conferido em 2026-11-05.
-- Teclas e escolha das macros do leak: dono, em 2026-11-05.
GuiaForeverMacros = {
  HUNTER = {
    versao = 6,  -- 2: sting_Auto (2026-11-05, noite); 3: mark_Pet (2026-11-06); 4: mark_Conc (2026-11-06, noite); 5: raptor_Mongoose (2026-11-18); 6: Burst sem o trinket (2026-12-12)
    fonte = "Gladius Gaming and leak",
    lista = {
      { nome = "send_Pet", icone = "Ability_GhoulFrenzy", tecla = "SHIFT-MOUSEWHEELUP",
        corpo = "/petattack" },
      { nome = "pet_Return", icone = "INV_MISC_QUESTIONMARK", tecla = "SHIFT-MOUSEWHEELDOWN",
        corpo = "#showtooltip Dismiss Pet\n/petfollow" },
      { nome = "move_Here", icone = "Ability_Hunter_Pet_Goto", tecla = "BUTTON3",
        corpo = "/petmoveto" },
      { nome = "Hunter's Mark", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Hunter's Mark\n/petpassive\n/petfollow\n/cast [@mouseover, harm][] Hunter's Mark" },
      { nome = "Taunt", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Growl\n/cast Growl" },
      { nome = "Freezing Trap", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Freezing Trap\n/petpassive\n/cast Freezing Trap" },
      { nome = "eagle_Eye", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip eagle eye\n/cast !eagle eye" },
      { nome = "Attack_Speed", icone = "Ability_Hunter_BeastTaming",
        corpo = '/run mainSpeed, offSpeed = UnitAttackSpeed("target") print(format("%s: attack speed = %.2f", GetUnitName("target"), mainSpeed))' },
      -- leak: as escolhidas pelo dono
      { nome = "pet_AllInOne", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip\n/cast [@pet,dead] Revive Pet; [nopet] Call Pet; Mend Pet" },
      { nome = "Burst", icone = "INV_MISC_QUESTIONMARK",
        -- sem `/use 13` desde 2026-12-12 (pedido do dono: o trinket dele e um AoE de veneno
        -- em volta do personagem, nao serve para estourar junto com o burst); o corpo
        -- antigo fica em `antigos` para o login trocar o macro que ja existe, se o dono nao o editou
        corpo = "#showtooltip Rapid Fire\n/cast Rapid Fire\n/cast Elune's Light\n/cast Blood Fury\n/cast Berserking\n/cast Bestial Wrath",
        antigos = { "#showtooltip Rapid Fire\n/cast Rapid Fire\n/cast Elune's Light\n/cast Blood Fury\n/cast Berserking\n/cast Bestial Wrath\n/use 13" } },
      { nome = "aspect_Hawk", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip\n/cast [mod:alt] Aspect of the Beast; Aspect of the Hawk" },
      { nome = "aspect_Cheetah", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip\n/cast [mod:alt] Aspect of the Pack; Aspect of the Cheetah" },
      { nome = "cancel_Cheetah", icone = "Ability_Mount_JungleTiger",
        corpo = "/cancelaura Aspect of the Cheetah\n/cancelaura Aspect of the Pack" },
      -- pedido do dono (2026-11-05, noite): Auto Shot primeiro, Serpent Sting no
      -- aperto seguinte, depois so Auto Shot. Fora de combate o [combat] pula a
      -- sequencia e so o Auto Shot sai; em combate sai o Sting uma vez por alvo.
      -- O "!" nunca desliga o Auto Shot. Recomeca: novo alvo, fim do combate, Alt.
      -- Mecanica conferida em Blizzard_ChatFrameBase/Shared/CastSequenceManager.lua
      -- (espelho Ketho/wow-ui-source-forever); "!" e "null" so o teste no jogo confirma.
      { nome = "sting_Auto", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip\n/castsequence [combat] reset=target/combat/alt Serpent Sting, null\n/cast !Auto Shot" },
      -- "Hunter's Mark Leveling" do leak (11:05 do video): marca e manda o pet.
      -- Escolha do dono em 2026-11-06, no nivel 10 e com pet, no lugar da do
      -- Gladius no 5 (que poe o pet em passivo e o chama de volta). O leak avisa:
      -- so sozinho no mundo aberto, em grupo puxa o mob antes da hora.
      { nome = "mark_Pet", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Hunter's Mark\n/petattack\n/cast Hunter's Mark" },
      -- pedido do dono (2026-11-06, noite): "um macro que usa Hunter's Mark e
      -- Concussive Shot", no 5 no lugar da mark_Pet. 1o aperto num alvo novo:
      -- /petattack e Hunter's Mark; depois a sequencia para no "null" e a linha de
      -- baixo solta o Concussive Shot sempre que estiver pronto. No aperto da marca
      -- o Concussive falha pela recarga global (pode aparecer o aviso vermelho).
      -- Recomeca so com alvo novo. Mesmo truque do "null" da sting_Auto.
      { nome = "mark_Conc", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip\n/petattack\n/castsequence reset=target Hunter's Mark, null\n/cast Concussive Shot" },
      -- pedido do dono (2026-11-18): "um macro de Raptor Strike e Mongoose Bite". Texto do leak
      -- (Raptor Strike Macros, 07:46 do video; comum\fontes\builds\leak-hunter-macros.md): o Raptor
      -- Strike entra no proximo golpe e o Mongoose Bite sai quando estiver liberado (depois de uma
      -- esquiva do alvo). Fica no Q (UIForever, slot 7), no lugar do Raptor Strike sozinho.
      { nome = "raptor_Mongoose", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Mongoose Bite\n/cast Raptor Strike\n/cast Mongoose Bite" },
    },
  },

  -- Ignatius Stonejaw. Fonte: jogadores\guilherme\personagens\ignatius-stonejaw.md, secao "Macros" (2026-11-08):
  -- lei do Jurdi e do Deadmanfred (/startattack no Holy Strike e no Judgement, bolha que lanca e
  -- cancela; texto do Libram do Jurdi nas duas primeiras e na bolha); tecla so de ataque e
  -- /cancelaura na Blessing of Protection (Deadmanfred); mouseover (Jurdi). Botoes e teclas:
  -- UIForever\Config.lua, barras.PALADIN (layout aprovado pelo dono em 2026-11-08, noite).
  -- A bolha e a BoP: o /cancelaura roda antes de a aura chegar, entao o 1o aperto lanca e o 2o
  -- tira (o Jurdi avisa: apertar duas vezes tira a bolha).
  PALADIN = {
    versao = 1,
    fonte = "Jurdi and Deadmanfred",
    lista = {
      { nome = "strike_Holy", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Holy Strike\n/startattack\n/cast Holy Strike" },
      { nome = "judge_Start", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Judgement\n/startattack\n/cast Judgement" },
      { nome = "bubble_Cancel", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip\n/cast Divine Shield\n/cancelaura Divine Shield" },
      { nome = "attack_Start", icone = "Ability_MeleeDamage",
        corpo = "/startattack" },
      { nome = "bop_Mouse", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Blessing of Protection\n/cast [@mouseover,help][] Blessing of Protection\n/cancelaura Blessing of Protection" },
      { nome = "bof_Mouse", icone = "INV_MISC_QUESTIONMARK",
        corpo = "#showtooltip Blessing of Freedom\n/cast [@mouseover,help][] Blessing of Freedom" },
    },
    -- Macros refeitas pelo jogo conforme o que o personagem sabe (Lembretes.lua, ARQUITETURA.md 12.4):
    -- a primeira magia conhecida de `magias` entra no %s do `modelo`. Purify no 8, Cleanse no 42
    -- (Naowh, TrainingData.lua linhas 119 e 193).
    gerenciadas = {
      { nome = "cleanse_Mouse", magias = { "Cleanse", "Purify" },
        modelo = "#showtooltip\n/cast [@mouseover,help][] %s" },
    },
  },
}

-- Perfil grafico (aplicado uma vez no login). Fonte: video da Bellular
-- "We Tested Every WoW Forever Graphics Setting" (28/10/2026); nomes e escalas
-- conferidos no codigo da interface do Forever (Blizzard_SettingsDefinitions_Shared/Graphics.lua).
GuiaForeverGraficos = {
  { cvar = "graphicsLiquidDetail", valor = "3" },
  { cvar = "graphicsSpellDensity", valor = "0" },
  { cvar = "raidGraphicsSpellDensity", valor = "0" },
  { cvar = "graphicsViewDistance", valor = "8" },
  { cvar = "groundEffectDensity", valor = "64" },
  { cvar = "bloomUserMult", valor = "0.6" },
}

-- Profissoes de cada personagem, por classe, para a aba Treinos (onde aprender
-- antes de ter a profissao). Fonte: decisoes do dono em 2026-11-04
-- (jogadores\guilherme\jogador.md): nos principais, Cooking e First Aid como secundarias.
GuiaForeverProfissoesPlanejadas = {
  HUNTER = { "Leatherworking", "Skinning", "Cooking", "First Aid" },  -- Hexumlite Bull
  SHAMAN = { "Alchemy", "Leatherworking", "Cooking", "First Aid" },   -- Rurik Thunderfist (dono, 2026-12-18: Alchemy e Leatherworking no lugar de Herbalism e Enchanting)
  DRUID = { "Alchemy", "Tailoring" },                                -- Fingolfin Ironjaw (alt)
  PALADIN = { "Mining", "Blacksmithing", "Cooking", "First Aid" },   -- Ignatius Stonejaw
}

-- Rastreador de profissoes (Rastreador.lua), embaixo do minimapa: a pericia de
-- cada profissao e a meta da area de quest atual. Pedido do dono em 2026-11-06,
-- que escolheu "meta pelo nivel da area, a partir das fontes dele":
--   Skinning: faixas por nivel de bicho do wow-professions (bichos de nivel
--   1-2 ate 75; 10-20 de 75 a 125; 25-27 de 125 a 150);
--   Leatherworking: couro de cada faixa na rota do video do ReptilioPlays
--   (fonte maxima desde 2026-11-13; antes, Gfinity): Light Leather ate 100;
--   Medium Leather e Cured Medium Hide de 100 a 125, e a partir do 125 entram
--   22 Heavy Hide (125-135 e 143-145), por isso 125 e nao mais 150.
--   75 tambem e o teto do Apprentice (o Journeyman pede pericia 50 e nivel 10).
-- Os numeros por faixa foram aprovados pelo dono (o 125 do Leatherworking em
-- 20-30 e rederivacao do agente pela fonte nova, 2026-11-13); a ligacao de cada
-- zona a uma faixa (pelo nivel tipico dos bichos da zona) e do agente, a conferir.
GuiaForeverRastreador = {
  ligado = true,
  esconderEmCombate = true,
  faixas = {
    { nome = "1-10", nivelDe = 1, nivelAte = 9, metas = { Skinning = 75, Leatherworking = 75 } },
    { nome = "10-20", nivelDe = 10, nivelAte = 19, metas = { Skinning = 125, Leatherworking = 100 } },
    { nome = "20-30", nivelDe = 20, nivelAte = 29, metas = { Skinning = 150, Leatherworking = 125 } },
  },
  -- zona (nome do cliente enUS, GetRealZoneText) -> faixa. Fora desta lista
  -- (cidade, zona nova do Forever), vale a faixa do nivel do personagem.
  zonas = {
    ["Teldrassil"] = 1, ["Elwynn Forest"] = 1, ["Dun Morogh"] = 1,
    ["Darkshore"] = 2, ["Westfall"] = 2, ["Loch Modan"] = 2, ["Redridge Mountains"] = 2,
    ["Ashenvale"] = 3, ["Wetlands"] = 3, ["Duskwood"] = 3, ["Stonetalon Mountains"] = 3,
    ["Hillsbrad Foothills"] = 3,
  },
}

-- GuiaForeverPet: dados do pet do cacador para a 1.0 (ARQUITETURA.md secao 7).
-- Conferidos em 2026-11-06 nos arquivos instalados (so leitura), em
-- "C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\":
--   magias (ids de magia do cliente 1.60.1.70790): NaowhForever_Training\Data\TrainingData.lua,
--     classe 3 (HUNTER), linhas 267-276 (883 call, 2641 dismiss, 6991 feed, 982 revive, 1515 tame, 136 mend).
--   missao 6103 "Training the Beast", entregue a Jocaste: RXPGuides\Guides\forever\Alliance-1-10_NightElf.lua, linha 2231.
--   treinadores, Jocaste e Jaeana (coordenadas = Towns.lua / 100): NaowhForever\Shared\Game\Towns.lua,
--     Keldas linha 675 (mapa 1438), Jocaste linha 1443, Jaeana linha 1451, Silvaria linha 1500 (mapa 1457).
GuiaForeverPet = {
  HUNTER = {
    magias = { feed = 6991, call = 883, revive = 982, tame = 1515, dismiss = 2641, mend = 136 },
    missoes = {
      { id = 6103, nome = "Training the Beast", npc = "Jocaste", raca = "NightElf", mapa = 1457, x = 0.404, y = 0.086, fonte = "RestedXP" },
    },
    treinadores = {
      { npc = "Keldas", mapa = 1438, x = 0.568, y = 0.598, fonte = "Naowh" },   -- Towns.lua:675
      { npc = "Silvaria", mapa = 1457, x = 0.425, y = 0.092, fonte = "Naowh" }, -- Towns.lua:1500
    },
    comida = {
      reservados = {},
      vendedores = {
        { npc = "Jaeana", dieta = "Meat", mapa = 1457, x = 0.645, y = 0.717, fonte = "Naowh" },  -- Towns.lua:1451
      },
    },
  },
}

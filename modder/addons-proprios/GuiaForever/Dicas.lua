-- Dicas do GuiaForever por nivel: so dados, sem logica.
-- Fontes e decisoes do dono em 2026-11-05 (fichas em jogadores\guilherme\personagens\).
GuiaForeverDicas = {
  HUNTER = {
    personagem = "Hexumlite Bull",
    magias = {   -- em ordem crescente de nivel
      { nivel = 1, id = 75, texto = "No pet: maximize Auto Shot.", fonte = "Method", magia = "Auto Shot" },  -- origem: hexumlite-bull.md:95
      { nivel = 4, id = 1978, texto = "Serpent Sting when the target won't die quickly.", fonte = "Method", magia = "Serpent Sting" },  -- origem: hexumlite-bull.md:95
      { nivel = 6, id = 3044, texto = "Arcane Shot.", fonte = "Method", magia = "Arcane Shot" },  -- origem: hexumlite-bull.md:95
      { nivel = 6, id = 1130, texto = "Hunter's Mark.", fonte = "Method", magia = "Hunter's Mark" },  -- origem: hexumlite-bull.md:95
      { nivel = 8, id = 5116, texto = "Concussive Shot to slow and kite.", fonte = "Method", magia = "Concussive Shot" },  -- origem: hexumlite-bull.md:95
      { nivel = 10, id = 13165, texto = "Keep Aspect of the Hawk on whenever you fight.", fonte = "Method", magia = "Aspect of the Hawk" },  -- origem: hexumlite-bull.md:96
      { nivel = 12, id = 136, texto = "Mend Pet, for high-level elites.", fonte = "Method", magia = "Mend Pet" },  -- origem: hexumlite-bull.md:97
      { nivel = 18, id = 2643, texto = "Multi-Shot: AoE; shares its cooldown with Aimed Shot.", fonte = "Method", magia = "Multi-Shot" },  -- origem: hexumlite-bull.md:98
      { nivel = 20, id = 19434, texto = "Aimed Shot: single target, 2 s cast.", fonte = "Method", magia = "Aimed Shot" },  -- origem: hexumlite-bull.md:99
      { nivel = 20, id = 5118, texto = "Aspect of the Cheetah: always out of combat when unmounted.", fonte = "Method", magia = "Aspect of the Cheetah" },  -- origem: hexumlite-bull.md:99
      { nivel = 20, id = 1499, texto = "Freezing Trap.", fonte = "Method", magia = "Freezing Trap" },  -- origem: hexumlite-bull.md:99
      { nivel = 24, id = 19885, texto = "Track Hidden.", fonte = "Method", magia = "Track Hidden" },  -- origem: hexumlite-bull.md:100
      { nivel = 25, id = 1293525, texto = "Summon Hawk (talent, new in Forever): keep 2 hawks and your pet out at all times.", fonte = "Method", magia = "Summon Hawk" },  -- origem: hexumlite-bull.md:101
      { nivel = 25, texto = "Hawks last 18 s: recast only in the last second.", fonte = "Method" },  -- origem: hexumlite-bull.md:101
      { nivel = 25, id = 1293525, texto = "Summon Hawk shares a 6 s cooldown with Arcane Shot.", fonte = "Method", magia = "Summon Hawk" },  -- origem: hexumlite-bull.md:101
      { nivel = 25, id = 3044, texto = "After 25, Arcane Shot only in long single-target fights (one every 3 casts).", fonte = "Method", magia = "Arcane Shot" },  -- origem: hexumlite-bull.md:101
      { nivel = 26, id = 3045, texto = "Rapid Fire (5 min cooldown).", fonte = "Method", magia = "Rapid Fire" },  -- origem: hexumlite-bull.md:102
      { nivel = 28, id = 13809, texto = "Frost Trap: 60% slow in an area.", fonte = "Method", magia = "Frost Trap" },  -- origem: hexumlite-bull.md:103
      { nivel = 30, id = 7093, texto = "Intimidation (talent); also works as the pet's taunt.", fonte = "Method", magia = "Intimidation" },  -- origem: hexumlite-bull.md:104
      { nivel = 30, id = 5384, texto = "Feign Death (can resist).", fonte = "Method", magia = "Feign Death" },  -- origem: hexumlite-bull.md:104
      { nivel = 30, texto = "Pet Dash, learned through Wild Taming: tame a pet that knows Dash and use it in combat until the spell-learned message.", fonte = "Method" },  -- origem: hexumlite-bull.md:104
      { nivel = 40, id = 19574, texto = "Bestial Wrath (talent).", fonte = "Method", magia = "Bestial Wrath" },  -- origem: hexumlite-bull.md:105
    },
    armas = {
      { de = 1, ate = 10, texto = "Night Elf: white bow (3.81 DPS) from the Crown of the Earth chain, 7 quests, starts at Tenaron's Summons (Teldrassil).", fonte = "Gladius (beta)", raca = "NightElf" },  -- origem: transcricao Gladius J1kDM4QI3Ks 03:47
      { de = 3, ate = 16, texto = "Vendor bows and guns at levels 3, 11, 14 and 16; the ranged weapon matters less than it seems.", fonte = "Kargoz (beta)" },  -- origem: kargoz-hunter-bm.md:26
      { de = 11, ate = 20, texto = "Daryl's Hunting Bow (5.87 DPS, 1 agi) or Rifle (6.4 DPS): Daryl the Youngling quest, Loch Modan; 15 min timer, best near 14.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 06:29
      { de = 13, ate = 20, texto = "Calibrated Blunderbuss (9.57 DPS, 3 sta): Old Ironforge Incursion quest (Earthseer Pharsone, east Dun Morogh), Hall of Thanes dungeon.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 05:56
      { de = 13, ate = 20, texto = "For the Calibrated quest: Dark Iron Map, dropped by Dark Iron scouts and spies in east Dun Morogh.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 06:29
      { de = 16, ate = 20, texto = "Deadly Blunderbuss (8.27 DPS, 2 agi): Engineering 105 or auction house.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 07:03
      { de = 17, ate = 20, texto = "Owl Sight Rifle (7.88 DPS, 2 agi): The Sleeper Has Awakened escort (Kerlonian Evershade), Darkshore to Ashenvale.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 07:36
      { de = 17, ate = 22, texto = "Impaling Harpoon (9 agi, 5 int): Captain Greenskin, Deadmines.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 10:23
      { de = 19, ate = 22, texto = "Venom Strike (12.08 DPS, poison): Lord Serpentis, Wailing Caverns; the best until 22.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 10:55
      { de = 22, ate = 29, texto = "Raptor's End (12.07 DPS, 2 agi, 2 sta): 3-quest chain from Oromar, Wetlands; pick up at 22, finish before 29.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 11:26
      { de = 22, ate = 29, texto = "Naga Heartpiercer (13.33 DPS; hits for 42 and stuns naga): Lady Sarevess, second boss of Blackfathom Deeps.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 11:59
      { de = 22, ate = 29, texto = "Concealed Hand Crossbow (15.25 DPS, +12 RAP): Bazil Thredd, The Stockades.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 12:31
      { de = 22, ate = 29, texto = "Golem Site Long Gun (16.6 DPS, 6 agi): Relic Guardian, last boss of the Wetlands Excavation.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 12:31
      { de = 28, ate = 43, texto = "Master Hunter's Rifle (19.42 DPS) or bow (19.38 DPS, 6 agi): Hemet Nesingwary elite quest; pick up at 28, soloable near 41, before 43.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 13:36
      { de = 29, ate = 39, texto = "Quillboar Blaster (18.57 DPS, 4 agi): Crown of the Kraul quest, Razorfen Kraul; starts at Henry Gloombrow's journal (Great Lift base).", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 13:04
      { de = 30, ate = 39, texto = "Fel Sever Crossbow (20.83 DPS, +8 AP, interrupting proc): Arcanist Doan, Scarlet Monastery library.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 14:09
      { de = 40, ate = 47, texto = "Truth Seeker's Bow (23.75 DPS, 7 agi): turn in 25 books and documents at the Magus Tower in Stormwind.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 14:44
      { de = 42, ate = 47, texto = "Galgan's Fire Blaster (24.62 DPS, fire proc): Galgan Firehammer, Uldaman.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 15:18
      { de = 45, ate = 48, texto = "Verdant Keeper's Aim (27.32 DPS): Maraudon quest; Corruption of Earth and Seed with Keeper Marandis, north Desolace.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 15:51
      { de = 47, ate = 55, texto = "Thorium Rifle (BoE): Engineering 260 or auction house.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 16:57
      { de = 48, ate = 60, texto = "Mega Shot Rifle (27.4 DPS, +19 RAP): Tinker Gizlock, Maraudon.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 15:51
      { de = 48, ate = 60, texto = "Blackcrow (30.31 DPS, 3 agi, +0.9% crit): Shadow Hunter Vosh'gajin, Blackrock Spire; carries you to 60.", fonte = "Gladius (beta)", tags = { "grupo" } },  -- origem: transcricao Gladius J1kDM4QI3Ks 16:24
      { de = 56, ate = 60, texto = "Flawless Arcanite Rifle (31.17 DPS, 9 sta, +10 RAP; BoE): Engineering 300 or auction house.", fonte = "Gladius (beta)" },  -- origem: transcricao Gladius J1kDM4QI3Ks 18:04
    },
    pets = {
      { de = 1, ate = 60, texto = "As a Night Elf, a nightsaber with Bite.", fonte = "Kargoz (beta)", raca = "NightElf" },  -- origem: kargoz-hunter-bm.md:23
      { de = 1, ate = 10, texto = "Teldrassil: nightsaber (1.4 s, level 5) or boar as a tank.", fonte = "LudiDeo (beta)", zona = "Teldrassil" },  -- origem: ludideo-hunter-pets.md:41
      { de = 1, ate = 10, texto = "Elwynn: prowler (Bite 2 learned at 9 or 10, 1.5 s).", fonte = "LudiDeo (beta)", zona = "Elwynn Forest" },  -- origem: ludideo-hunter-pets.md:41
      { de = 1, ate = 10, texto = "Dun Morogh: Crag Boar (early Charge) or the rare Ghostfang.", fonte = "LudiDeo (beta)", zona = "Dun Morogh" },  -- origem: ludideo-hunter-pets.md:41
      { de = 1, ate = 60, texto = "Pet inherits 100% of the hunter's crit.", fonte = "LudiDeo (beta)" },  -- origem: ludideo-hunter-pets.md:21
      { de = 1, ate = 60, texto = "Inherited armor: check the pet tooltip (sources disagree).", fonte = "LudiDeo (beta)" },  -- origem: ludideo-hunter-pets.md:21
      { de = 1, ate = 60, texto = "Taming an elite or rare: Freezing Trap and Scare Beast.", fonte = "LudiDeo (beta)", requer = "Freezing Trap" },  -- origem: ludideo-hunter-pets.md:47
      { de = 1, ate = 60, texto = "Stable: first slot free, second for 10 silver, third for 5 gold.", fonte = "LudiDeo (beta)" },  -- origem: ludideo-hunter-pets.md:48
      { de = 1, ate = 60, texto = "In a group, Growl off; Cower on to reduce threat.", fonte = "LudiDeo (beta)", tags = { "grupo" } },  -- origem: ludideo-hunter-pets.md:50
      { de = 1, ate = 60, texto = "An unhappy pet does much less damage and may run away: feed it tavern food or fish.", fonte = "LudiDeo (beta)", prio = 1 },  -- origem: ludideo-hunter-pets.md:51
      { de = 1, ate = 60, texto = "Training points grow with loyalty (300 at best friend).", fonte = "LudiDeo (beta)" },  -- origem: ludideo-hunter-pets.md:51
      { de = 1, ate = 60, texto = "Broken Tooth is the fastest pet (1.0 s): procs Frenzy more.", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:53
      { de = 1, ate = 60, texto = "Leveling, damage: cat.", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:32
      { de = 1, ate = 60, texto = "Leveling, single-target tank: boar (Charge holds threat).", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:33
      { de = 1, ate = 60, texto = "Survival use: wolf (Furious Howl, a battle shout for the hunter).", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:34
      { de = 1, ate = 60, texto = "Very heavy elite, solo: turtle (Shell Shield, -50% damage taken).", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:35
      { de = 1, ate = 60, texto = "Area farming: bear (Swipe hits 3 targets, 5 s cooldown).", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:36
      { de = 1, ate = 60, texto = "Balanced: spider (Web roots for 4 s).", fonte = "LudiDeo (beta)", tags = { "escolhapet" } },  -- origem: ludideo-hunter-pets.md:37
      { de = 1, ate = 60, texto = "Endgame PvE: cat, then raptor.", fonte = "LudiDeo (beta)", tags = { "fimdejogo" } },  -- origem: ludideo-hunter-pets.md:38
      { de = 1, ate = 60, texto = "PvP vs casters: bat.", fonte = "LudiDeo (beta)", tags = { "pvp" } },  -- origem: ludideo-hunter-pets.md:39
      { de = 1, ate = 60, texto = "PvP vs healers: crocolisk (Dismember).", fonte = "LudiDeo (beta)", tags = { "pvp" } },  -- origem: ludideo-hunter-pets.md:39
      { de = 1, ate = 60, texto = "PvP vs melee: spider or bird of prey.", fonte = "LudiDeo (beta)", tags = { "pvp" } },  -- origem: ludideo-hunter-pets.md:39
      { de = 1, ate = 60, texto = "PvP as a Night Elf: cat with Prowl.", fonte = "LudiDeo (beta)", tags = { "pvp" }, raca = "NightElf" },  -- origem: ludideo-hunter-pets.md:39
      { de = 10, ate = 10, texto = "Tame your first pet (Call Pet).", fonte = "Method" },  -- origem: hexumlite-bull.md:96
      { de = 10, ate = 10, texto = "Get a pet with a focus dump at 10.", fonte = "Kargoz (beta)" },  -- origem: kargoz-hunter-bm.md:23
      { de = 10, ate = 16, texto = "Darkshore: Moonstalker (1.3 s), teaches Cower.", fonte = "LudiDeo (beta)", zona = "Darkshore" },  -- origem: ludideo-hunter-pets.md:41
      { de = 17, ate = 17, texto = "Darkshore: Moonstalker Sire at 17.", fonte = "LudiDeo (beta)", zona = "Darkshore" },  -- origem: ludideo-hunter-pets.md:41
      { de = 30, ate = 30, texto = "Pet Dash, learned through Wild Taming: tame a pet that knows Dash.", fonte = "Method" },  -- origem: hexumlite-bull.md:104
    },
    petTreino = {   -- habilidades de pet que as fontes mandam treinar; ficam na tela ate o pet saber
      { de = 10, ate = 60, habilidade = "Growl", texto = "Growl: train it at a pet trainer and keep its autocast on while solo.", fonte = "Method" },  -- origem: hexumlite-bull.md:96
      { de = 10, ate = 60, habilidade = "Great Stamina", texto = "Great Stamina: train it at a pet trainer.", fonte = "Method" },  -- origem: hexumlite-bull.md:96
      { de = 10, ate = 60, habilidade = "Natural Armor", texto = "Natural Armor: train it at a pet trainer.", fonte = "Method" },  -- origem: hexumlite-bull.md:96
    },
    rotacao = {
      { de = 1, ate = 4, texto = "Kill starting-zone mobs until 4 and melee weave.", fonte = "Kargoz (beta)" },  -- origem: kargoz-hunter-bm.md:25
      { de = 1, ate = 60, texto = "Auto Shot is a big part of your damage.", fonte = "Method", prio = 1 },  -- origem: hexumlite-bull.md:107
      { de = 1, ate = 60, texto = "If you are pulling the pet's aggro, let the pet land a few hits first.", fonte = "Method" },  -- origem: hexumlite-bull.md:107
      { de = 1, ate = 60, texto = "Since 11/03 all traps share a 30 s cooldown: using Immolation locks Freezing and Frost.", fonte = "Method", requer = "Immolation Trap" },  -- origem: hexumlite-bull.md:103
      { de = 16, ate = 40, texto = "Second mob: Serpent Sting with Immolation Trap and melee.", fonte = "MetaGoblin (beta)", requer = "Immolation Trap" },  -- origem: metagoblin-hunter.md:24
      { de = 16, ate = 60, texto = "Immolation Trap, option 1: leave it out of the rotation; Freezing Trap (20) and Frost Trap (28) serve as control and slow.", fonte = "Method", requer = "Immolation Trap" },  -- origem: hexumlite-bull.md:99-103 (escolha do dono: as duas orientacoes)
      { de = 16, ate = 60, texto = "Immolation Trap, option 2: Raptor Strike together with Immolation Trap.", fonte = "Kargoz (beta)", requer = "Immolation Trap" },  -- origem: kargoz-hunter-bm.md:25
      { de = 25, ate = 60, texto = "Hawk, Immolation Trap, Hawk again.", fonte = "Kargoz (beta)", requer = "Summon Hawk" },  -- origem: kargoz-hunter-bm.md:25
      { de = 25, ate = 60, texto = "Serpent Sting in long fights.", fonte = "Kargoz (beta)" },  -- origem: kargoz-hunter-bm.md:25
      { de = 25, ate = 60, texto = "Multi-Shot on groups.", fonte = "Kargoz (beta)", requer = "Multi-Shot" },  -- origem: kargoz-hunter-bm.md:25
      { de = 25, ate = 60, texto = "Aimed Shot and Rapid Fire on bosses.", fonte = "Kargoz (beta)", requer = "Aimed Shot" },  -- origem: kargoz-hunter-bm.md:25
      { de = 30, ate = 30, texto = "Intimidation.", fonte = "Kargoz (beta)", requer = "Intimidation" },  -- origem: kargoz-hunter-bm.md:25
    },
    atributos = {
      { texto = "Up to 45: Agility (blue Leatherworking pieces from 10). Spirit is worth little for a hunter.", fonte = "Method" },  -- origem: hexumlite-bull.md:80 (decisao do dono 2026-11-05)
      { texto = "From 46 on, with Careful Aim: Intellect and Spirit (the talent converts Intellect into attack power).", fonte = "MetaGoblin (beta)" },  -- origem: metagoblin-hunter.md:22
    },
    notas = {
      { texto = "Rank up whenever you can.", fonte = "Method" },  -- origem: hexumlite-bull.md:85
      { texto = "Traps share a 30 s cooldown since 11/03.", fonte = "Method" },  -- origem: hexumlite-bull.md:103
    },
  },
  -- Rurik Thunderfist. Fonte: Nizar GG, video de 2026-12-14 (comum\fontes\builds\nizargg-shaman.md, com os
  -- tempos), escolhido pelo dono em 2026-12-18 como "fonte da verdade"; substitui o DoubleZug e a Method.
  -- Niveis das magias: Naowh (TrainingData.lua) onde o video nao diz. Armas: os niveis do video sao
  -- aproximados ("early 20s", "30s"); a Greathammer do 15 e a maca com Fiery sao do kit do dono (2026-12-16/18).
  -- talento = true: o nivel conta do 10 sem o perk Talented, como a ordem do Dados.lua; o addon desloca
  -- pelo adiantamento que le do jogo (o Rurik tem o Talented 5/5, dono em 2026-12-19: 5 niveis antes).
  SHAMAN = {
    personagem = "Rurik Thunderfist",
    magias = {   -- em ordem crescente de nivel
      { nivel = 1, id = 8017, texto = "Rockbiter Weapon: train it right away (10 copper); keep it on your weapon until 10.", fonte = "Nizar GG", magia = "Rockbiter Weapon" },
      { nivel = 1, id = 403, texto = "Lightning Bolt to pull; it falls off as Enhancement, so phase it out after 10.", fonte = "Nizar GG", magia = "Lightning Bolt" },
      { nivel = 4, id = 8042, texto = "Earth Shock: your interrupt, every 6 s.", fonte = "Nizar GG", magia = "Earth Shock" },
      { nivel = 6, id = 2484, texto = "Earthbind Totem gets mobs off you in a tight spot.", fonte = "Nizar GG", magia = "Earthbind Totem" },
      { nivel = 8, id = 324, texto = "Lightning Shield: keep it up as much as you can; it damages whoever hits you.", fonte = "Nizar GG", magia = "Lightning Shield" },
      { nivel = 8, id = 5730, texto = "Stoneclaw Totem: the other escape totem for sticky pulls.", fonte = "Nizar GG", magia = "Stoneclaw Totem" },
      { nivel = 10, id = 8050, texto = "Flame Shock: worth it unless the mob dies within a second.", fonte = "Nizar GG", magia = "Flame Shock" },
      { nivel = 10, id = 8024, texto = "Flametongue Weapon: from 10, use whichever imbue you trained last, Flametongue or Rockbiter.", fonte = "Nizar GG", magia = "Flametongue Weapon" },
      { nivel = 10, id = 3599, texto = "Searing Totem on every single-target pull.", fonte = "Nizar GG", magia = "Searing Totem" },
      { nivel = 10, id = 8075, texto = "Strength of Earth Totem: only for long fights until 32; from 32 it is part of your totem set.", fonte = "Nizar GG", magia = "Strength of Earth Totem" },
      { nivel = 12, id = 408341, texto = "Fire Nova with the Searing Totem when you have mana, mainly on two or more mobs.", fonte = "Nizar GG", magia = "Fire Nova" },
      { nivel = 20, id = 2645, texto = "Ghost Wolf (40% speed); instant with the Improved Ghost Wolf talent, two points after Stormstrike.", fonte = "Nizar GG", magia = "Ghost Wolf" },
      { nivel = 20, id = 36936, texto = "Totemic Recall to move your totems, every 30 s.", fonte = "Nizar GG", magia = "Totemic Recall" },
      { nivel = 25, id = 17364, texto = "Stormstrike (talent): the big power spike; your next Earth Shock or Lightning Bolt does 20% more.", fonte = "Nizar GG", magia = "Stormstrike", talento = true },
      { nivel = 26, id = 8190, texto = "Magma Totem for packs and dungeons; Searing Totem for one mob.", fonte = "Nizar GG", magia = "Magma Totem" },
      { nivel = 26, id = 5675, texto = "Mana Spring Totem: your water totem from now on.", fonte = "Nizar GG", magia = "Mana Spring Totem" },
      { nivel = 28, id = 8227, texto = "Optional, 28 to 32: Flametongue Totem with Rockbiter on the weapon.", fonte = "Nizar GG", magia = "Flametongue Totem" },
      { nivel = 30, id = 8232, texto = "Windfury Weapon: your imbue from 30 to 60; drop Rockbiter and Flametongue.", fonte = "Nizar GG", magia = "Windfury Weapon" },
      { nivel = 32, id = 8512, texto = "Windfury Totem together with the Windfury Weapon, always.", fonte = "Nizar GG", magia = "Windfury Totem" },
      { nivel = 35, id = 408498, texto = "Maelstrom Weapon (talent): at 5 stacks, an instant free Lightning Bolt; 4 or fewer is not worth it.", fonte = "Nizar GG", magia = "Maelstrom Weapon", talento = true },
      { nivel = 40, id = 425336, texto = "Rage of the Farseer (talent): 30% attack speed for 25 s.", fonte = "Nizar GG", magia = "Rage of the Farseer", talento = true },
    },
    armas = {
      { de = 1, ate = 14, texto = "With gold from your main: a one-hand mace with the highest top damage, with Fiery Weapon, and a shield with Strength and Intellect.", fonte = "Nizar GG" },
      { de = 15, ate = 21, texto = "Ironforge Greathammer, from the Old Ironforge Incursion (Hall of Thanes), with Fiery Weapon.", fonte = "you" },
      { de = 20, ate = 60, texto = "Skip Rage of the Storm from the class quest: hours of grinding for a weapon a quest reward beats in about 5 levels.", fonte = "Nizar GG" },
      { de = 22, ate = 25, texto = "Early 20s: Headbasher, a quest reward (name from the video captions).", fonte = "Nizar GG" },
      { de = 25, ate = 60, texto = "Always a two-hander after Stormstrike: it hits for 100% weapon damage, so the top damage number matters.", fonte = "Nizar GG", talento = true },
      { de = 26, ate = 31, texto = "A few levels later: Heavehammer, from the excavation dungeon.", fonte = "Nizar GG" },
      { de = 32, ate = 36, texto = "30s: Defender of Dalaran, a quest reward (name from the video captions).", fonte = "Nizar GG" },
      { de = 37, ate = 41, texto = "Late 30s: Bonebiter, a quest reward.", fonte = "Nizar GG" },
      { de = 42, ate = 49, texto = "40s: the 'bigger rock on a bigger stick' quest weapon.", fonte = "Nizar GG" },
      { de = 50, ate = 54, texto = "50s: Bonecrusher, from Dire Maul; pre-BiS from about 55.", fonte = "Nizar GG" },
    },
    pets = {},
    rotacao = {
      { de = 1, ate = 9, texto = "Rockbiter on the weapon, pull with Lightning Bolt, shock it when it reaches you, melee until it dies.", fonte = "Nizar GG", prio = 1 },
      { de = 8, ate = 60, texto = "Keep Lightning Shield up.", fonte = "Nizar GG", requer = "Lightning Shield", prio = 1 },
      { de = 8, ate = 60, texto = "Tight spot: Earthbind Totem and Stoneclaw Totem get mobs off you.", fonte = "Nizar GG", requer = "Stoneclaw Totem" },
      { de = 10, ate = 24, texto = "Searing Totem, Flame Shock, melee, and Earth Shock every time it is ready.", fonte = "Nizar GG", requer = "Flame Shock", prio = 1, talento = true },
      { de = 10, ate = 29, texto = "Imbue: whichever you trained last, Flametongue or Rockbiter (at 16, Rockbiter rank 3).", fonte = "Nizar GG", requer = "Flametongue Weapon" },
      { de = 12, ate = 60, texto = "Pull mobs into your totems instead of moving them; Fire Nova on the Searing Totem for AoE.", fonte = "Nizar GG", requer = "Fire Nova" },
      { de = 25, ate = 60, texto = "Flame Shock to pull, Stormstrike, then Earth Shock; after that, both on cooldown.", fonte = "Nizar GG", requer = "Stormstrike", prio = 1, talento = true },
      { de = 25, ate = 60, texto = "Stormstrike before Earth Shock, unless you must interrupt a cast right now.", fonte = "Nizar GG", requer = "Stormstrike", talento = true },
      { de = 25, ate = 60, texto = "Most mobs die to a Stormstrike and an Earth Shock when Windfury procs; the full rotation is for elites and bosses.", fonte = "Nizar GG", requer = "Stormstrike", talento = true },
      { de = 30, ate = 60, texto = "Windfury Weapon at all times; from 32, Windfury Totem too.", fonte = "Nizar GG", requer = "Windfury Weapon", prio = 1 },
      { de = 32, ate = 60, texto = "Totems right before the pull: Windfury, Strength of Earth, Mana Spring, and Searing (one mob) or Magma (packs).", fonte = "Nizar GG", requer = "Windfury Totem" },
      { de = 35, ate = 60, texto = "At 5 Maelstrom stacks: Lightning Bolt, best right after a Stormstrike or to finish a low mob.", fonte = "Nizar GG", requer = "Maelstrom Weapon", prio = 1, talento = true },
    },
    atributos = {
      { texto = "Strength > Intellect > Spirit > the rest. Agility and Stamina matter little while leveling.", fonte = "Nizar GG" },
      { texto = "On the auction house, anything 'of the Gorilla' has Strength and Intellect; check for upgrades every 5 levels.", fonte = "Nizar GG" },
    },
    notas = {
      { texto = "Longjaw Mud Snapper the whole way: attack power and 5% more XP per kill.", fonte = "Nizar GG" },
      { texto = "Ghost Wolf when the guide arrow says under about 235 yards; mount above that. Ghost Wolf also works indoors.", fonte = "Nizar GG" },
      { texto = "Mana: Mana Well campfire (Alchemy) and the Spirit one (Tailoring); no Restoration points needed.", fonte = "Nizar GG" },
      { texto = "Still short on mana: move the last 8 Elemental points to Mindfulness.", fonte = "Nizar GG" },
      { texto = "For the first two Call of Flame points, Reverberation 2 works too; the video took Call of Flame.", fonte = "Nizar GG" },
      { texto = "Talent levels in this guide already count your Talented perk (at max, every point comes 5 levels earlier).", fonte = "Nizar GG" },
    },
    lembretes = { { nivel = 8, magia = "Lightning Shield", id = 324, texto = "Lightning Shield is off: put it back up.", fonte = "Nizar GG" } },
    marcos = {
      { nivel = 1, ate = 9, magia = "Rockbiter Weapon", id = 8017, texto = "Train Rockbiter Weapon now (10 copper): unlike your other level 1 spells, it must be learned.", fonte = "Nizar GG" },
      { nivel = 44, ate = 44, texto = "Respec before Elemental: Elemental Weapons down to 1/3, Anticipation up to 3/3. The first respec is cheap.", fonte = "Nizar GG", talento = true },
    },
  },
  -- Ignatius Stonejaw (Protection, tanque da dupla). Fontes: jogadores\guilherme\personagens\ignatius-stonejaw.md
  -- (linhas em "origem"); a ficha so cita fonte por nivel na tabela "O que chega", entao cada
  -- linha leva a fonte que a propria ficha ou o arquivo da fonte dao. "Naowh" so vale para o nivel.
  PALADIN = {
    personagem = "Ignatius Stonejaw",
    magias = {   -- em ordem crescente de nivel
      { nivel = 4, id = 20271, texto = "Judgement: off the GCD and no longer uses the seal. Press it whenever it is ready.", fonte = "Perfect Gaming Weather", magia = "Judgement" },  -- origem: ignatius-stonejaw.md:99
      { nivel = 4, id = 19740, texto = "Blessing of Might.", fonte = "Naowh", magia = "Blessing of Might" },  -- origem: ignatius-stonejaw.md:99
      { nivel = 6, id = 679, texto = "Holy Strike: press it whenever it is ready.", fonte = "Perfect Gaming Weather", magia = "Holy Strike" },  -- origem: ignatius-stonejaw.md:100
      { nivel = 6, id = 21082, texto = "Arrives at 6. The tank seal is Seal of Fury, from 10.", fonte = "Perfect Gaming Weather", magia = "Seal of the Crusader" },  -- origem: ignatius-stonejaw.md:100
      { nivel = 6, id = 498, texto = "In trouble: Divine Protection, then heal.", fonte = "Perfect Gaming Weather", magia = "Divine Protection" },  -- origem: ignatius-stonejaw.md:100
      { nivel = 8, id = 853, texto = "Hammer of Justice.", fonte = "Naowh", magia = "Hammer of Justice" },  -- origem: ignatius-stonejaw.md:101
      { nivel = 8, id = 1152, texto = "Arrives at 8. Cleanse comes at 42; the macro uses whichever you know.", fonte = "Naowh", magia = "Purify" },  -- origem: ignatius-stonejaw.md:101
      { nivel = 10, id = 1311649, texto = "The tank seal. Judgement taunts for 3 s at 10 yards; with a shield it absorbs half that damage.", fonte = "Perfect Gaming Weather", magia = "Seal of Fury" },  -- origem: ignatius-stonejaw.md:102
      { nivel = 10, id = 25780, texto = "Righteous Fury: +33% threat and +90% on holy threat. Keep it on; since 03/11 it comes at 10.", fonte = "Perfect Gaming Weather", magia = "Righteous Fury" },  -- origem: ignatius-stonejaw.md:102
      { nivel = 10, id = 633, texto = "Lay on Hands: 20 min cooldown, the emergency heal.", fonte = "Perfect Gaming Weather", magia = "Lay on Hands" },  -- origem: ignatius-stonejaw.md:102
      { nivel = 10, id = 1022, texto = "On others. A mouseover macro is the easiest way to cast it.", fonte = "Jurdi", magia = "Blessing of Protection" },  -- origem: ignatius-stonejaw.md:102
      { nivel = 12, id = 7328, texto = "Class quest: do it right away, in the Cathedral of Light.", fonte = "Deadmanfred", magia = "Redemption" },  -- origem: ignatius-stonejaw.md:103
      { nivel = 16, id = 7294, texto = "The best aura for leveling from 16 on.", fonte = "Perfect Gaming Weather", magia = "Retribution Aura" },  -- origem: ignatius-stonejaw.md:104
      { nivel = 20, id = 26573, texto = "Full damage only on the first 4 enemies. It costs a lot of mana: use it in moderation.", fonte = "Perfect Gaming Weather", magia = "Consecration" },  -- origem: ignatius-stonejaw.md:105
      { nivel = 20, id = 879, texto = "Only on undead and demons.", fonte = "Perfect Gaming Weather", magia = "Exorcism" },  -- origem: ignatius-stonejaw.md:105
      { nivel = 20, id = 19750, texto = "Flash of Light, for every paladin.", fonte = "Perfect Gaming Weather", magia = "Flash of Light" },  -- origem: ignatius-stonejaw.md:105
      { nivel = 20, id = 20217, texto = "The leveling blessing for Protection.", fonte = "Perfect Gaming Weather", magia = "Blessing of Kings" },  -- origem: ignatius-stonejaw.md:105
      { nivel = 30, id = 20165, texto = "Arrives at 30. The tank seal stays Seal of Fury.", fonte = "Perfect Gaming Weather", magia = "Seal of Light" },  -- origem: ignatius-stonejaw.md:106
      { nivel = 30, id = 19752, texto = "Divine Intervention.", fonte = "Perfect Gaming Weather", magia = "Divine Intervention" },  -- origem: ignatius-stonejaw.md:106
      { nivel = 30, id = 26573, texto = "Rank 2 costs almost double the mana, for a little more damage.", fonte = "DwarfLord (beta)", magia = "Consecration" },  -- origem: ignatius-stonejaw.md:106
      { nivel = 34, id = 642, texto = "Now cuts the damage taken by half.", fonte = "Perfect Gaming Weather", magia = "Divine Shield" },  -- origem: ignatius-stonejaw.md:107
      { nivel = 44, id = 24275, texto = "Finishes a target below 20% health.", fonte = "Perfect Gaming Weather", magia = "Hammer of Wrath" },  -- origem: ignatius-stonejaw.md:109
    },
    armas = {
      { de = 1, ate = 21, texto = "Level with a two-handed weapon until 21.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:45
      { de = 1, ate = 60, texto = "The weapon is the biggest jump: spell power and high damage. Rhahk'Zor's Hammer and Scepter of the Abandoned come first.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:115
      { de = 1, ate = 60, texto = "For Protection, a fast one-hander (1.5 to 1.8 speed) gives more Seal of Fury hits.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:115
      { de = 1, ate = 60, texto = "Exception: a weapon with a lot of spell power can be slower.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:115
      { de = 10, ate = 60, texto = "Seal of Fury absorbs damage only with a shield.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:45
      { de = 22, ate = 60, texto = "From 22: a one-hander and shield, with the first Redoubt point.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:45
    },
    pets = {},
    rotacao = {
      { de = 4, ate = 60, texto = "Judgement is off the GCD and does not use up the seal: press it whenever it is ready.", fonte = "Perfect Gaming Weather", requer = "Judgement", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 6, ate = 60, texto = "Holy Strike whenever it is ready.", fonte = "Perfect Gaming Weather", requer = "Holy Strike", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 10, ate = 60, texto = "Before every pull: Righteous Fury on.", fonte = "Perfect Gaming Weather", requer = "Righteous Fury", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 10, ate = 60, texto = "Seal of Fury all the time. Renew it only when its 30 s run out.", fonte = "Perfect Gaming Weather", requer = "Seal of Fury", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 10, ate = 60, texto = "Judgement at 10 yards with Seal of Fury is the taunt: 3 s hold, on the mob coming to you.", fonte = "Perfect Gaming Weather", requer = "Seal of Fury", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 16, ate = 60, texto = "Before a pull: Retribution Aura on, with a blessing up.", fonte = "Perfect Gaming Weather", requer = "Retribution Aura", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 20, ate = 60, texto = "Consecration on melee while mana allows: only the first 4 enemies take full damage.", fonte = "Perfect Gaming Weather", requer = "Consecration" },  -- origem: ignatius-stonejaw.md:95
      { de = 20, ate = 60, texto = "Exorcism on undead and demons only.", fonte = "Perfect Gaming Weather", requer = "Exorcism" },  -- origem: ignatius-stonejaw.md:95
      { de = 42, ate = 60, texto = "Holy Shield on cooldown, whenever you have it.", fonte = "Jurdi", requer = "Holy Shield", prio = 1 },  -- origem: ignatius-stonejaw.md:95
      { de = 44, ate = 60, texto = "Hammer of Wrath to finish a target below 20% health.", fonte = "Perfect Gaming Weather", requer = "Hammer of Wrath" },  -- origem: ignatius-stonejaw.md:95
    },
    atributos = {
      { texto = "For Protection, spell power comes first in the leveling order.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:119
      { texto = "Leveling: stamina and spell power first, then intellect and defensive stats.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:119
      { texto = "Before 30, Blacksmithing is the only mail with spell power. Acolyte set beats Crusader and Protector for leveling.", fonte = "Jurdi" },  -- origem: ignatius-stonejaw.md:120
      { texto = "Endgame: defense up to 440, then stamina, hit up to 8%, expertise, spell power, block, crit.", fonte = "Jurdi", tags = { "fimdejogo" } },  -- origem: ignatius-stonejaw.md:119
    },
    notas = {
      { texto = "Blessing of Kings is the leveling blessing for Protection.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:111
      { texto = "Removed on 03/11: Salvation, Blessing of Light, Improved Seal of Fury and One-Handed Weapon Specialization.", fonte = "Blizzard" },  -- origem: ignatius-stonejaw.md:111
      { texto = "Curse of the Elements (warlock) raises all magic damage, the holy damage of the paladin too.", fonte = "DwarfLord (beta)" },  -- origem: ignatius-stonejaw.md:148
      { texto = "Blacksmithing has gear for all three specs, with a lot of spell power.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:152
    },
    lembretes = { { nivel = 10, magia = "Righteous Fury", id = 25780, texto = "Righteous Fury is off: turn it on before you pull.", fonte = "Jurdi" } },  -- origem: ignatius-stonejaw.md:144
    marcos = {   -- formato da ARQUITETURA.md, secao 12.4
      { nivel = 12, id = 7328, magia = "Redemption", npc = "Duthorian Rall", mapa = 1453, x = 0.5048, y = 0.4749, texto = "Class quest: The Tome of Divinity, from Duthorian Rall in the Stormwind cathedral. It teaches Redemption: do it now.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:103; NPC e coordenadas: RXPGuides Alliance-1-13_Human.lua:4767-4771 e QuestieDB (quest 1641, NPC 6171, Stormwind 50.48 47.49)
      { nivel = 20, ate = 30, missao = 1650, npc = "Duthorian Rall", mapa = 1453, x = 0.5048, y = 0.4749, texto = "Class quests at 20: Test of Righteousness gives Verigan's Fist, a two-handed mace; The Tome of Valor (Duthorian Rall) gives Bastion of Stormwind, a shield.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:105; RXPGuides Alliance-11-20.lua:5740-5750, QuestieDB 1649 e 1650
      { nivel = 22, texto = "Switch to a one-hander and shield now, with your first Redoubt point.", fonte = "Deadmanfred" },  -- origem: ignatius-stonejaw.md:45
      { nivel = 40, ate = 41, texto = "Mount: learned free at the class trainer. Dual spec also opens at 40.", fonte = "Perfect Gaming Weather" },  -- origem: ignatius-stonejaw.md:108
    },
  },
}

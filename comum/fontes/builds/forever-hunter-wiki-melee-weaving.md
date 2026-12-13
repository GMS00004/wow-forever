tema: builds
fonte: wiki da comunidade classic-hunter/forever-hunter (GitHub), páginas "Melee Weaving" e "Shot Mechanics"; sem autor declarado
url: https://github.com/classic-hunter/forever-hunter/wiki (as duas páginas, lidas pelo espelho https://github-wiki-see.page/m/classic-hunter/forever-hunter/wiki/Melee-Weaving e .../Shot-Mechanics)
data: 2026-10-31 (Melee Weaving) e 2026-11-01 (Shot Mechanics), páginas lidas em 2026-12-12
para: Caçador, qualquer spec e facção, no Forever; adotada pelo Guilherme em 2026-12-12 como fonte de melee weaving
seguir: o ciclo do Auto Shot, a zona morta e a janela de tempo do weave, como resumido abaixo. Ignorar o que a própria wiki marca como regra do Classic Era. Divergência aberta com o Kargoz (ver o fim): a decisão de qual vale é do dono, e a medição no jogo desempata.

# Melee weaving no Forever, segundo a wiki forever-hunter

Resumo em palavras próprias, lido por um subagente de pesquisa em 2026-12-12 (as páginas não foram reabertas pelo modder; marca `[página]`). Vale como fonte de configuração dos timers, não como opinião do agente.

## O ciclo do Auto Shot

O ciclo é o tempo de cast (cerca de 0,5 s) mais a recarga da arma; numa arma de 2,9 s, a recarga é 2,4 s. A haste divide os dois tempos. A wiki diz que no Forever o Auto Shot também dispara durante Aimed Shot, Multi-Shot e Sniper Shot, e que a restrição do Classic não deve ser copiada para este modelo.

## O que o golpe melee faz com o ranged

Segundo a wiki, no comportamento atual do Forever um golpe melee reseta o timer do swing ranged, e o ataque ranged não reseta o swing melee. Existe um "retry timer" escondido, que checa a cada 500 ms e atrasa o começo do próximo Auto Shot; o atraso real é o que sobra entre o fim dessa checagem e o momento em que o Auto Shot estaria pronto. Só um gatilho foi confirmado pela Blizzard: o Auto Shot ficar pronto enquanto o personagem se move. Rapid Fire também aumenta a velocidade do ataque melee no Forever.

## Raptor Strike, Mongoose Bite e Strider Kick

Raptor Strike é "on next swing", amarelo, pode dar crítico e não faz glancing; a wiki manda enfileirar depois de entrar no alcance melee, não antes. Mongoose Bite (recarga de 5 s) e Strider Kick (8 s, +30% de velocidade de movimento por 3 s) também entram no weave.

## A zona morta e a janela de tempo

A largura da zona morta é o alcance ranged mínimo (8 jardas mais o alcance do atacante e do alvo) menos o alcance melee parado (os dois alcances mais 4/3); em quase todo alvo de PvE dá cerca de 6,67 jardas. Com a corrida-base perto de 7 jardas por segundo, a ida e volta leva cerca de 1,90 s (1,47 s com +30% de velocidade). Com tempo de reação, recarga global e atrasos do swing, a wiki dá o weave limpo e realista em 2,8 a 3,0 s, o rápido em 2,5 a 2,6 s, e acima de 3,0 s o ranged provavelmente atrasa.

A sequência recomendada: atirar, mover na hora, atravessar a zona, chegar perto do fim do swing melee, usar a habilidade, virar e reativar o Auto Shot já na distância ranged. Se o swing melee acabou de bater, entrar em melee pode obrigar a esperar a haste inteira (a wiki dá 3,8 s como exemplo).

## Erros comuns que a wiki lista

Reativar o Auto Shot antes da hora, deixar ligada a troca automática entre Auto Attack e Auto Shot (a wiki manda desligar) e demorar dentro da zona morta.

## Valor por golpe e espaço na rotação

Para DPS igual, o dano por golpe escala com a velocidade da arma de mão: uma arma de 3,8 s dá cerca de 18,75% a mais por golpe que uma de 3,2 s e cerca de 31% a mais que uma de 2,9 s. Num modelo de 15 s da wiki, o BM com cerca de 15% de haste fica uns 60% ocupado (6 s livres), o MM com Sniper Shot tem cerca de 2,5 s livres e o Survival com Mongoose e Strider fica sem espaço. É modelo, não medição.

## Divergência aberta (não resolvida)

Um resumo de busca do guia do Kargoz no Mobalytics (a página deu 403 e não foi aberta) diz o contrário da wiki: o golpe melee entre dois Auto Shots não reseta o timer do ranged, e com o Multi-Shot em 6 s de recarga o weave é menos atraente que no Classic. Fontes de Classic Era dizem que o ranged é independente; fontes de WotLK Classic dizem que o Auto Shot atrasa ou reseta. Não há fonte oficial da Blizzard para o Forever, e a própria wiki manda verificar o comportamento por conta. Outro aviso, do addon Shot Window (out/2026): a Blizzard reportou que o wind-up de 0,5 s não funciona direito no beta e os tiros saem com wind-up menor. O desempate é medir no jogo (instante do Auto Shot, entrada em melee, golpe, saída, próximo Auto Shot).

# CompraForever 0.6.5

Desde a 0.3.0 há duas modalidades: Profit (lucro, o texto abaixo) e a de rota, para subir uma profissão (seção no fim).
O botão `CompraForeverModo`, no alto do painel, troca entre as duas.

Na modalidade Profit, o fluxo é este: na AH, clicar Scan e seguir o botão grande. O painel diz quanto comprar de cada material, com o dinheiro e
o espaço de bolsa que você tem agora, para craftar receitas de Leatherworking que você conhece e vender no vendedor
com lucro. Desde a 0.2.0, o mesmo botão também compra quando um item vigiado cai no teto (WATCH) e posta no leilão
(SELL). Substitui o PregaoForever, que saiu do jogo em 2026-11-17 (o código continua no git).

## Escolher o item na lista (Items), desde a 0.5.0

Para caçar ou vigiar um item sem decorar comando. Com a AH aberta:

1. Clique `Items`, no alto do painel (ao lado do botão de modo). A lista cobre o painel: no topo, o item da caça, os
   vigiados e os últimos que você escolheu; depois, os materiais das receitas, com o menor preço já visto à direita.
2. Para achar outro item, digite parte do nome na busca (`thick` acha Thick Leather) ou dê shift-clique no item na
   bolsa. A roda do mouse desce a lista.
3. Clique no item. O preço já vem preenchido (o alvo da caça, o teto da vigia ou o menor preço visto); troque o ouro,
   a prata e o cobre pelo máximo que você paga por unidade.
4. Clique `Hunt` (ou aperte Enter numa das caixas de preço). A lista fecha e a caça começa: o botão de ação (e a tecla
   do `/compra key`) faz o resto, como antes. `Spend up to` é a trava de gasto da caça, em ouro (padrão 5g; o último
   valor fica lembrado).
5. Para parar, clique `Stop hunt`, que aparece no painel enquanto a caça está ligada.

`Watch` põe o item na vigia com esse preço como teto (compra 20) e deixa a lista aberta; `Unwatch` tira. Nenhum botão
da lista compra ou busca sozinho: comprar continua sendo o botão de ação. Os comandos `/compra hunt`, `/compra watch` e
os outros continuam valendo.

## Uso

1. Abra uma vez a janela de Leatherworking (o addon grava as receitas que você conhece).
2. Abra a AH. O painel aparece à direita. Clique Scan (busca só os materiais das suas receitas, menos de 1 minuto).
   Full scan busca a AH inteira (recarga de 15 min) e acha também item anunciado abaixo do preço de vendedor.
3. Clique o botão grande quantas vezes ele pedir. Cada clique faz uma coisa: "Buy" cota, "Confirm" compra;
   lote de item é um clique por lote. Compra primeiro o material mais caro da leva. Se o preço subiu um pouco e a leva
   ainda paga, pede Confirm com o total novo; se subiu demais, cancela, busca de novo só aquele item e refaz o plano
   contando o que você já comprou.
4. O que a AH vende chega pelo correio: pegue na caixa de correio (o painel mostra quantos itens faltam).
5. No vendedor (linha, tinta, sal): o botão compra os reagentes de vendedor do plano.
6. Na janela de Leatherworking: o botão crafta, uma receita por clique (intermediários primeiro, como curar hide).
7. No vendedor: o botão vende só o que você craftou nesta sessão pelo plano. Nada mais sai da bolsa.

## Categorias

Cada linha do plano tem cor e etiqueta. Cor pelo lucro: BIG (verde, 1g ou mais), small (amarelo, 30s a 1g), skip
(cinza, abaixo de 30s: "not worth it"). Etiqueta pelo tipo: [CRAFT] crafta com material comprado, [BAGS] usa material
que já está na bolsa (sobra de leva anterior), [RESALE] compra e vende direto no vendedor (só com full scan).

## Vigia de preços (WATCH)

Você diz o item e o teto. Com a AH aberta, o addon busca o preço do item de tempos em tempos e avisa quando o menor
preço chega ao teto ou abaixo dele.

1. Na AH, cole o item no chat com shift-clique (ou digite o número do item) e o teto: `/compra watch <item> <teto> [qtd]`.
   Exemplo: `/compra watch 4304 4s90c` (Thick Leather, teto 4s90c). Sem qtd, a vigia compra 20.
2. Quando o menor preço fica no teto ou abaixo, o addon toca um som e mostra um aviso na tela. Ele avisa uma vez por
   queda: se o preço subir acima do teto e cair de novo, avisa de novo.
3. O botão grande mostra `Buy ... [WATCH]`, antes do plano. Em commodity são dois cliques (cotar, depois confirmar).
   O teto vale por unidade, sem folga: se a cotação passar do teto, cancela e mostra "Price rose above watch".
   Item de leilão inteiro é um clique por lote.
4. O painel tem a seção WATCH: uma linha por item, em verde com BUY quando o menor preço está no teto ou abaixo, com o
   preço atual e as unidades à venda.

Outros comandos:

- `/compra watch` lista os itens vigiados, com o último preço visto.
- `/compra watch <item> <teto> [qtd]` de novo, com o mesmo item, troca o teto ou a quantidade.
- `/compra unwatch <item>` tira o item da vigia.
- `/compra watch every <s>` muda o intervalo da busca, de 10 a 300 s (padrão 30). Cada busca leva só os itens cujo
  intervalo venceu. Com muitos itens, o intervalo sobe sozinho (0,6 s por item) para ficar abaixo de 100 buscas por
  minuto.

A vigia espera enquanto um Scan ou uma compra está em andamento. Ao abrir a AH, ela esquece os preços e os avisos e busca
de novo.

Histórico: cada busca grava, por item, o menor preço e o preço no 25% das unidades à venda (da mais barata para a mais
cara), mais a quantidade. Os registros ficam em `CompraForeverDB.vigia.historico` (SavedVariables), até 2.000 por item;
os mais antigos saem. O jogo grava a SavedVariables ao sair ou dar `/reload`. Para ver a curva fora do jogo:
`node ferramentas\pregao\tendencia.mjs --vigia`.

A busca da vigia roda sozinha enquanto a AH está aberta, sem tecla sua. Não há pausa automática por enquanto (ver
`CONTRATO.md`, seção 10).

## Revenda no leilão (SELL)

Posta no leilão o que está na bolsa, pelo botão grande ou por comando.

1. Pedido: `/compra post <item> <preço|auto> [qtd]`. Preço sem espaço, como `6s09c`. `auto` usa o menor preço visto do
   item (no último Scan ou na vigia). Sem qtd, posta tudo que está na bolsa. Sem preço visto, recusa: "Scan or watch it
   first".
2. Regra de igualar: o pedido posta no menor preço atual, sem baixar dele. Leilão posto depois ao mesmo preço vende
   primeiro no Forever, então o addon não tenta ficar abaixo.
3. Piso: `/compra sell <item> <piso|off>` (só item vigiado). Com piso, o addon sugere sozinho `Post ... [SELL]` quando o
   menor preço está no piso ou acima dele. Sugestão não entra na fila.
4. Fila: `/compra post` lista os pedidos e as sugestões. `/compra post clear` esvazia a fila.
5. Duração: `/compra duration <1-3>` (padrão 3). A correspondência com 2 h, 8 h e 24 h ainda não foi confirmada no jogo.
6. Um clique por pilha. O botão mostra `Post <qtd> <nome> @ <preço> (dep <depósito>) [SELL]`. Se o cliente pedir
   confirmação, o botão vira `Confirm post <qtd> <nome>`, e o clique seguinte confirma.
7. A postagem conta como feita quando a pilha sai da bolsa ou encolhe. Sem resposta em 15 s, mostra "No answer: try
   again". Sem dinheiro para o depósito, mostra "Not enough money for deposit".
8. O painel tem a seção SELL: pedidos, sugestões (marcadas com `(auto)`) e, depois, `[x] posted <qtd> <nome>` para o que
   já foi postado nesta sessão.

## Caça de preço (HUNT), desde a 0.4.0

Para materiais que oscilam em segundos (couro, tecido, minério): você escolhe o item e o preço máximo por unidade, e
aperta o botão de ação sem parar. Cada aperto faz uma coisa só: busca o item, cota ou confirma a compra.

1. Na AH: `/compra hunt [Thick Leather] 5s20c 10g` (shift-clique no item para colar o link, ou o id: `/compra hunt 4304 5s20c 10g`). O último valor é a trava de gasto da caça; sem ele, 5g.
2. Uma vez só: `/compra key BUTTON4` liga o botão lateral do mouse ao botão de ação, só enquanto a AH, um vendedor ou a janela da profissão está aberta (`BUTTON5`, `F9` ou outra tecla também servem). No painel da Logitech, deixe o botão como botão do mouse, sem macro.
3. Aperte: "Hunt Thick Leather <= 5s 20c" busca; se aparecer pilha de 3 ou mais no seu preço, o botão vira "Buy 81 Thick Leather (4g 19s 20c) [HUNT]"; o aperto seguinte cota e o outro confirma. Depois da compra ele já busca de novo.
4. `/compra hunt` mostra quanto comprou, a média e o gasto; `/compra hunt off` desliga e mostra o resumo.

Regras: lote de 1 ou 2 unidades sozinho não dispara (é isca); quando uma pilha no seu preço dispara, a isca mais
barata entra junto, porque o leilão vende sempre do mais barato para cima. Se outro comprar antes, a cotação sai mais
cara, o addon cancela e busca de novo. Com a caça ligada, o painel e o botão são só dela. Trocar só o preço ou a trava
(`/compra hunt 4304 5s30c`) mantém o gasto; item novo zera.

### Isca (botão próprio)

`/compra bait 4304 4s56c` liga a isca (1 unidade por aperto; até 20 com o número no fim) e `/compra baitkey E` liga
uma tecla a ela, só com a AH aberta. O botão "Bait 1 Thick Leather @ 4s 56c" aparece acima do botão de ação; cada
aperto posta uma vez (se o jogo pedir, o aperto seguinte confirma), e a caça continua no espaço. Cada isca paga o
depósito. `/compra bait off` desliga. A quantidade é sempre a da isca: postar pela tela da Blizzard pode levar a pilha
inteira.

## Comandos

| Comando | O que faz |
|---|---|
| `/compra` | mostra ou esconde o painel |
| `/compra reserva 1g` | dinheiro que o plano nunca gasta (padrão 0) |
| `/compra desconto 10` | desconto de reputação no vendedor, em % (padrão 10, o de Darnassus) |
| `/compra lucro 50c` | lucro mínimo por craft (padrão 50c; e 5% do custo) |
| `/compra grande 1g` | a partir de quanto a leva é BIG, em verde (padrão 1g) |
| `/compra pequena 30s` | a partir de quanto é small, em amarelo; abaixo é skip, em cinza (padrão 30s) |
| `/compra sonda` | diagnóstico do leilão (commodity ou item, tempo das buscas) |
| `/compra watch <item> <teto> [qtd]` | vigia o item; avisa e mostra [WATCH] quando o menor preço chega ao teto (qtd padrão 20) |
| `/compra watch` | lista os itens vigiados, com o último preço |
| `/compra watch every <s>` | intervalo da busca da vigia, de 10 a 300 s (padrão 30) |
| `/compra unwatch <item>` | tira o item da vigia |
| `/compra sell <item> <piso\|off>` | piso de venda de item vigiado; sugere a postagem quando o menor preço está no piso ou acima |
| `/compra post <item> <preço\|auto> [qtd]` | põe o item na fila de postagem |
| `/compra post` | lista a fila e as sugestões |
| `/compra post clear` | esvazia a fila |
| `/compra duration <1-3>` | duração do leilão postado (padrão 3; ver a nota na seção SELL) |

## Full scan no disco (0.2.1)

Desde a 0.2.1 (2026-11-23), ao terminar o botão Full, o addon guarda o livro de cada item (unidades, anúncios e os 40
preços mais baratos, com a quantidade de cada um) em `CompraForeverDB.full`. O arquivo só vai ao disco no `/reload` ou
ao sair do jogo. A ferramenta de estimativas (`ferramentas\pregao\estimativas.mjs`) usa esse livro por 6 horas, no
lugar da foto pública e do scan do Auctionator. Fluxo: Full, esperar terminar, `/reload`, e pedir "atualiza" ao agente.
Vale com `/reload` (nenhum arquivo novo no TOC).

## Modalidade de rota (subir profissão)

Desde a 0.3.0 há uma segunda modalidade. A de rota sobe uma profissão de ofício (Alchemy, Blacksmithing, Enchanting,
Engineering, Leatherworking ou Tailoring) do nível atual até o 150, o 225, o 250 (desde a 0.4.1) ou o 300 (desde a 0.6.1), seguindo a rota da ferramenta. O botão
grande compra, crafta e vende como no lucro, mas o plano é a rota, não o lucro, e o painel diz sempre o próximo passo.

Como escolher:

1. Abra a janela da profissão uma vez neste personagem. Sem isso, o addon não sabe a perícia dela.
2. Clique no botão `CompraForeverModo`, no alto do painel, até aparecer, por exemplo, `Eng 150`. Clique esquerdo vai
   para o próximo modo; clique direito volta. `Profit` é a modalidade de lucro.
3. Ou digite `/compra mode eng 150`. A profissão aceita o nome, a sigla (`alch`, `bs`, `ench`, `eng`, `lw`, `tail`) ou o
   nome em inglês. O alvo é 150, 225, 250 ou 300 (o 250 e o 300 só aparecem quando a rota gerada chega lá; pedem o Artisan, nível 35);
   sem alvo, vale 150. Exemplo: `/compra mode lw 300`.
4. Se aparecer "not seen on this character: open it once", o modo fica escolhido mesmo assim. O painel então pede
   `NEXT: open <Prof> once`: abra a profissão.

O ciclo na AH e fora dela

O painel mostra uma linha NEXT, que diz onde ir:

1. `NEXT: AH`: na AH, clique Scan (ou Full, para a rota mais atual). O botão grande compra como no lucro: "Buy" cota,
   "Confirm" compra. As linhas vêm na ordem da rota, cada uma com o teto por unidade. Commodity leva dois cliques.
2. `NEXT: mailbox (N items)`: o que a AH entregou está no correio. Pegue à mão; o painel conta o que falta.
3. `NEXT: vendor`: no vendedor, o botão vende primeiro a sobra craftada na rota e depois compra o que falta de
   vendedor, como o Blacksmith Hammer e as linhas.
4. `NEXT: trainer`: no treinador, aprenda a receita ou o próximo rank à mão. O painel mostra o custo
   (`TRAIN <nome> <custo>`).
5. `NEXT: <Prof> window`: abra a janela da profissão. O botão crafta em lotes de até 20, na ordem da rota: primeiro os
   intermediários (`Make <n> <nome>`), depois o principal (`Craft <n> <nome>`).
6. Repita a partir do passo 1 enquanto o NEXT pedir. O fim é `DONE: <Prof> 150` (ou 225).

O botão só fica ligado quando o passo pode ser feito onde você está. Se não puder, mostra o NEXT e fica desligado.

Estacionado (desde a 0.6.0, o padrão): uma ida à AH compra a rota inteira, e o resto se faz parado no treinador. A
conta da bolsa vale só para o que vem da AH e do correio. O material de vendedor (fluxo, linha, tinta) você compra no
vendedor ao lado do treinador, só o que o passo atual pede, e o que você crafta e nenhum passo usa você vende ali
mesmo, pelo Espaço no vendedor. Sem o material do vendedor, a janela da profissão mostra `Buy <item> at the vendor`.
Desde a 0.6.2, estacionado, a bolsa não corta a compra: o que não cabe fica no correio, e você tira só o que o passo
pede; o painel mostra `Keep it in the mail: needs <n> bag slots, <m> free`.
Desde a 0.6.3, estacionado e depois de um Scan, a compra também não para por item que o Scan não trouxe, e desde a
0.6.4 só para por preço numa alta anormal: quando um material passa do dobro do preço típico dele (a mediana dos
anúncios de um dia normal nas últimas duas semanas). Aí o painel mostra `SPIKE <item> above <limite>` em vermelho. Quando o botão diz `Search <item>`, é um item que o Scan não
trouxe; o Espaço busca uma vez e, no aperto seguinte, compra.
`/compra park off` volta à conta antiga, em que o vendedor compra tudo de uma vez, a bolsa conta também o craftado e
corta a compra, e o teto de preço volta a valer (com ele, `/compra tolerance 1000` deixa o teto tão alto que na prática
não corta).

0.6.5 (2026-12-19): na rota, a compra ganhou folga. Até a 0.6.4 o lote comprava o número médio de crafts de cada passo, e no amarelo e no verde a média não basta (na noite de 18/12 a Alchemy parou duas vezes por falta de material, no 78 e no 129). Agora cada passo compra os crafts que o cobrem em 99% das vezes, e o que sobra se vende no leilão; `/compra folga` troca esse nível (`/compra folga 0` volta à média). No painel, a linha do passo atual mostra a média e a sobra, como `Now Elixir of Wisdom 90-130: 42 left (+4 spare)`. Quando o máximo do rank treinado cai dentro do passo atual, como o Apprentice 75/75 no passo 70-90 de Minor Fortitude, o lote pede só os crafts até o teto, para nele (sem gastar material em craft que não dá ponto), o botão passa a `Train <rank>` e a linha termina em `, cap <teto>`. As compras não mudam por causa do teto.

Uma tecla para tudo (desde a 0.5.3): a tecla do `/compra key` (a do Guilherme é o Espaço) aperta o botão grande na AH,
no vendedor e na janela da profissão do modo, e fica solta no resto do tempo (fora dessas janelas o Espaço volta a
pular). Na AH ela compra, no vendedor vende a sobra e compra o fluxo e o martelo, e na janela da profissão crafta o
próximo lote; apertar de novo enquanto o lote está sendo feito não faz nada, então dá para apertar sem parar. Longe da
bigorna o botão mostra `Need Anvil nearby` e a tecla não faz nada. A tecla da isca continua só na AH.

O que fica à mão, e por quê:

- Treino: o addon nunca compra treino. Você aprende a receita ou o rank no treinador; o painel diz só o que falta e
  quanto custa.
- Correio: o addon não pega item do correio sozinho. Você pega; o addon não compra de novo o que já está lá.
- Encantamento sem item (Enchant Bracer, por exemplo): o botão mostra `Enchant manually (N left)`. Você faz o encanto
  na janela da profissão. O addon compra os materiais e conta a perícia pelo progresso.

Por quê: o addon só compra, crafta ou vende a partir de um clique num botão dele. Essas três ações (treinar, pegar
correio e encantar sem item) ficam fora dos botões.

Limites de segurança:

- Teto: cada compra no leilão tem um teto por unidade, o preço máximo da rota. O addon não compra acima de teto mais a
  tolerância (padrão 10%). Na cotação, o limite também é 5% acima do custo previsto; acima disso, cancela e busca de
  novo aquele item.
- Venda: no vendedor, o addon só vende o que craftou na rota e ainda não vendeu. Nunca vende o que já estava na bolsa
  nem o que a rota ainda precisa.
- Correio: o que está no correio conta como estoque, então não é comprado de novo.
- Quantidade: desde a 0.6.5, cada passo compra os crafts que o cobrem em 99% das vezes (`/compra folga`; `/compra folga 0` volta à média). `/compra margin` põe mais uma porcentagem por cima, se você quiser (padrão 0%).
- Dinheiro e bolsa: compra até onde o dinheiro e os espaços deixam. A linha `BUY to <nível> (<motivo>)` mostra até
  que perícia a compra leva e por que para (dinheiro, espaço, preço).

Atualizar a rota:

A rota vem da ferramenta fora do jogo. Quando a linha do scan mostrar ` old` ou o painel disser
`Newer Full: say atualiza`:

1. Na AH, faça um Full scan e espere terminar.
2. `/reload`, para gravar o livro no disco.
3. Peça ao agente "atualiza". Ele roda `node ferramentas\pregao\estimativas.mjs` e refaz a rota.
4. `/reload` de novo.

Sem Full, a rota usa a foto pública (`public` na linha do scan). Esta versão não traz arquivo novo: `/reload` basta.

Recálculo automático (desde a 0.5.1): com a tarefa "GMS WoW Rota Auto" ligada no PC
(`ferramentas\pregao\rota-auto-tarefa.ps1 -Registrar`), o passo 3 acontece sozinho. A tarefa confere a cada minuto se o
Full gravado no disco é mais novo que a rota e, se for, refaz a rota (uns 40 segundos). O painel avisa assim:

| Aviso | O que fazer |
|---|---|
| `Newer Full: /reload, again in 2 min` | `/reload` agora (grava o Full no disco) e outro `/reload` uns 2 minutos depois (carrega a rota nova) |
| `Old prices: Full scan, /reload` | a rota tem mais de 6 horas: Full scan na AH e siga o aviso de cima |
| `SHORT <n> <item> > <teto>: Full scan, /reload` | o preço passou do teto: Full scan, e a rota se refaz com o preço de agora |

O aviso some quando a rota nova entra. A tabela com o valor de cada material da rota nova fica em
`dados\pregao\relatorios\rota-materiais-ultima.md` (`node ferramentas\pregao\materiais.mjs --prof lw --de 225` imprime
de novo). Sem a tarefa, os avisos são os de antes (`say atualiza`, `new estimate`).

Comandos da rota:

| Comando | O que faz |
|---|---|
| `/compra mode` | mostra o modo atual e os disponíveis |
| `/compra mode profit` | volta para a modalidade de lucro |
| `/compra mode <prof> [150\|225\|250\|300]` | escolhe a rota de uma profissão, como `/compra mode eng 150` ou `/compra mode lw 300` (alvo padrão 150) |
| `/compra tolerance [0-1000]` | folga sobre o teto da rota, em % (padrão 10; até 100 antes da 0.6.0) |
| `/compra park [on\|off]` | estacionado (padrão on): a bolsa conta só o da AH, o vendedor compra só o do passo atual |
| `/compra margin [0-50]` | quantidade a mais comprada, em %, por cima da folga (padrão 0) |
| `/compra folga <0\|90\|95\|99\|99.9>` | folga da compra na rota: compra os crafts que cobrem cada passo em 99% das vezes (padrão 99; 0 volta à média). `/compra spare` é o mesmo comando; `/compra folga` sozinho mostra o nível |
| `/compra steps` | imprime os passos da rota do modo atual, com feito, agora e próximo |
| `/compra chances` | desde a 0.5.2: quantos crafts de cada receita deram ponto, contra a chance da fórmula. O addon anota sozinho cada craft das seis profissões (pela janela da Blizzard ou pelo botão), para medir a chance real no Forever |
| `/compra sonda prof` | diagnóstico das APIs de profissão; grava em `CompraForeverDB.sonda` (vai ao disco no `/reload`) |

## Para desfazer

Com o jogo fechado: `powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\dev-link.ps1 -Pasta addons-proprios\CompraForever -Remover -Aplicar`.
Para voltar o PregaoForever: o mesmo comando com `-Pasta addons-proprios\PregaoForever`, sem `-Remover`.

Para desfazer só a folga de compra (0.6.5): `/compra folga 0` volta à compra pela média, sem reinstalar nada.

O TOC da 0.2.0 ganhou dois arquivos novos (`Vigia.lua` e `Venda.lua`). Na primeira vez com essa versão, reinicie o jogo
(sair e entrar). `/reload` não basta.

Contrato técnico: `CONTRATO.md`. Bancada: `node ferramentas\guia\pregao\bancada-pregao.mjs --addon addons-proprios\CompraForever --cenarios compra`.
Dados: `node ferramentas\compra\gerar-dados.mjs` refaz o `Dados.lua` a partir de `dados\pregao\receitas-lw.json`.

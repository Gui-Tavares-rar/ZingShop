# Zing Shop

Jogo em Godot 4.7 (GDScript): o jogador é caixa de mercado. Escaneia produtos, recebe em
dinheiro ou cartão, dá troco, a partir do Dia 2 confere documentos (idade para cerveja) e, quando
erra, leva bronca do chefe e vai limpar o banheiro. Visão frontal, pixel art com mistura
proposital de estilos (banheiro em foto real com sujeira em pixel; ver `docs/ASSETS.md`).

Tudo em português: textos do jogo, comentários `##`, commits, PRs e conversa com o usuário.

## Rodar e checar

O projeto Godot fica em `zing-shop-game/`. O binário do editor está fora do repo:
`../Godot_v4.7.2-stable_linux.x86_64` (a partir da raiz do repo).

Depois de mexer em script ou cena, confira sem abrir janela:

```bash
cd zing-shop-game
../../Godot_v4.7.2-stable_linux.x86_64 --headless --path . --import
../../Godot_v4.7.2-stable_linux.x86_64 --headless --path . --quit-after 120
```

Pronto quando as duas saem sem linhas de `ERROR`/`SCRIPT ERROR`. O teste de jogabilidade é do
usuário: ele abre o jogo e libera o merge.

Ao salvar cenas/recursos novos o Godot gera ou troca `uid`; commite essas mudanças junto.

## Como o jogo é montado

- **Dados em `.tres`**, código em `data/*.gd` (classes `Resource`): dias em `data/days/`,
  clientes em `data/customers/`, produtos em `data/items/`, falas genéricas em
  `data/dialogues.tres`. Mudança de balanceamento ou de fala é edição de `.tres`, não de script.
- **`scenes/main.gd`** é a cena do dia: fila de clientes, paciência, decisões, bronca e banheiro.
  Foi dividido em partes (`scenes/checkout/`, `scenes/day/`, `scenes/bathroom/`, `scenes/ui/`);
  mantenha ele como orquestrador e ponha lógica nova na parte correspondente.
- **`GameSession`** (`data/game_session.gd`, estático) guarda o dia atual e o dinheiro da semana
  entre recargas da cena, e salva em `user://progresso.cfg` se o tutorial já foi concluído.
- **O tutorial** é o dia `data/days/tutorial.tres` (clientes em `data/customers/tutorial_*.tres`, roteiro em
  `scenes/tutorial/tutorial.gd`). Antes se chamava Prólogo.
- **Chefe fala pelo `BossToast`** (`scenes/ui/boss_toast.gd`).

## Regra de design: uma mecânica por dia

Mecânica nova entra num dia próprio, anunciada pelo chefe no `DayData.boss_intro`, mesmo que o
tutorial já a mostre. Ordem atual:

| Dia | Data no jogo | O que entra |
|---|---|---|
| Tutorial | 15/03 | Tutorial curto (`DayData.tutorial`): 2 clientes (cartão e dinheiro) e o banheiro; sem paciência, sem desconto, não conta para a meta; botão "Pular treino" |
| Dia 1 | 16/03 | Caixa: escanear (soltar na sacola inicia o pagamento), receber (cartão ou dinheiro), troco. Sem documentos |
| Dia 2 | 17/03 | Inspeção de documentos: foto, idade para bebida alcoólica. Humor: Humberto (alienígena disfarçado, deve ser barrado) e Dona Neide (não para de pôr itens) |
| Dia 3 | 18/03 | Mercadoria escondida: "Revistar a bolsa" (`DayData.search_enabled`, `CustomerData.hidden_items`). Quem esconde algo aparece nervoso (treme, transpira, gagueja; `CustomerData.shows_nervousness()`), o sinal para revistar. Humor: Zorg na forma real (pede desculpas, não é barrado) e Seu Arlindo |
| Dia 4 | 19/03 | Cartão recusado: o cliente troca para dinheiro (`CustomerData.card_declined`) |
| Dia 5 | 20/03 | Sexta-feira: tudo junto, mais movimento e o caixa não mostra o troco (`show_change_amount = false`). Meta da semana R$ 230 |

A meta da semana (`week_goal_cents`) fica no último dia da sequência (Dia 5).

Teclas no jogo: **P** pausa, **M** volta ao menu, **T** liga e desliga a ajuda do troco (opcional, salva em
`user://progresso.cfg`). Clientes absurdos usam `CustomerData.late_items` (não para de pôr itens), `Problem.ALIEN`
(sempre caso de segurança), `removed_lines` e `praise_lines` (falas próprias ao serem barrados).

## Jornal da manhã

Depois do cartão "Dia N" aparece a **Folha do Bairro** (`scenes/ui/news_card.tscn`); a fila espera até o jogador
clicar em "Abrir o caixa", e só então o chefe dá o recado. Cada dia lista edições em `DayData.news` (arquivos em
`data/news/`, classe `NewsData`): vale a primeira cuja condição `requires` já aconteceu, e a última da lista fica sem
condição. A condição é uma marca gravada pela decisão na inspeção sobre um cliente com `CustomerData.story_id`:
`"<story_id>_atendido"` ou `"<story_id>_barrado"` (`GameSession.record_story`, apagado no `reset`).

História do alien: Dia 2 avisa da invasão (barrar o Humberto, `story_id = "humberto"`); Dia 3 diz que os aliens são do
bem e que o mês 13 do documento existe no planeta deles (atender o Zorg, `story_id = "zorg"`) e comenta o que o
jogador fez com o Humberto; Dias 4 e 5 comentam o Zorg. Dia sem novidade fala do próprio ZingShop. As notas do rodapé
adiantam a mecânica do dia (documento falso, furto na bolsa, cartão recusado, troco sem ajuda).

## Música

Autoload `Music` (`zing-shop-game/scenes/audio/music.gd`): uma faixa em loop, com fade ao trocar. Cada dia escolhe a sua em
`DayData.music` (`assets/music/*.ogg`, do Convenience Store Audio Pack, CC BY-NC 4.0); o menu usa a Poppy Shop. Em
`--headless` o `Music` não toca (evita o aviso de recurso em uso ao fechar).

## Arte

Os desenhos próprios saem de `tools/gerar_arte.py` (rode de novo ao mudar um desenho); produtos vêm do
Pixel Mart e a fonte é a Jersey 15. Tema e fonte padrão: `assets/theme/zing_theme.tres`. Lista e
licenças em `docs/ASSETS.md`; a aba Créditos do menu (`scenes/menu/credits.tscn`) precisa receber o asset novo. Fonte nova ou texto novo: dimensione para a Jersey 15 (os tamanhos dos
textos já foram multiplicados por 1,3 em relação à fonte antiga).

## Fluxo de trabalho

1. Branch `feat/<assunto>` a partir da `main`.
2. Commit(s) e PR no GitHub (`Gui-Tavares-rar/ZingShop`).
3. O usuário testa e faz o merge. Ajuste pequeno vai direto na `main` só se ele autorizar.

Histórico: PR #1 Dia 1 · #2 inspeção, Dias 1 e 2, menu, falas, sons, meta da semana, pausa ·
#3 Tutorial interativo (então chamado de Prólogo) · #4 Dia 1 sem documentos, inspeção só no Dia 2.

## Próximo trabalho

O primeiro playtest (4 PRs) já foi feito e mesclado. O feedback seguinte virou
`docs/PLANO-PLAYTEST-2.md`: leia antes de começar qualquer PR dele ou ao reportar o progresso.

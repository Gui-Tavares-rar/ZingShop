# Assets do Zing Shop

Lista dos assets escolhidos para substituir os desenhos provisórios feitos por código.
Ao baixar, confira a licença na página e registre o crédito em `CREDITS.md`.

**Direção visual:** base em pixel art, com mistura proposital de estilos quando for engraçado
(ex.: banheiro em foto real com sujeira em pixel). O jogo é em visão frontal, então packs
top-down (16×16 de RPG/mercado) não servem.

## Para baixar

| Asset | Uso no jogo | Licença | Baixado |
|---|---|---|---|
| [Pixel Art Portrait Generator](https://v-ktor.itch.io/pixel-art-portrait-generator) (V-ktor) | Clientes, chefe e segurança. Feito em Godot, com código-fonte: dá para gerar clientes aleatórios no próprio jogo. **Não usado:** os clientes ganharam arte própria em camadas (ver "Arte própria"). | MIT / CC BY 4.0 | [ ] |
| [Pixel Mart](https://ghostpixxells.itch.io/pixel-mart) (ghostpixxells) | Produtos do mercado. **Usado** em `assets/items/`: maçã, ovos (bandeja de ovos brancos), peixe, carne, banana, vinho tinto, pilhas, pato-polvo de borracha, lâmpada, sabonete e a sacola; a lata de cerveja é a lata amarela recolorida. A cenoura saiu do jogo (o sprite de RPG destoava). | Preço livre; o autor disse num comentário "Use it freely!" e que dá para editar, mas isso não cobre uso comercial: confirmar na página. Crédito: `Pixel Mart by ghostpixxells - https://ghostpixxells.itch.io/pixel-mart` | [x] |
| [Coins Asset](https://greenbear8.itch.io/coins-asset) (GreenBear8) | Moedas da gaveta. **Usado**: moedas bronze, prata e dourada (16×16, 8 quadros girando) de `extras/originais/money/`; R$ 0,01 bronze, R$ 0,10 e R$ 0,25 douradas, R$ 0,50 prata e R$ 1 bimetal (anel prateado e miolo dourado, montado pelo script). A moeda gira ao passar o mouse. | CC BY 4.0 — crédito: `Coins Asset by GreenBear8 - https://greenbear8.itch.io/coins-asset - CC BY 4.0` | [x] |
| [Dollar](https://havran.itch.io/dollar) (Havran) | Notas da gaveta. **Usado**: a nota de 23×10 pixels (`single_dollar.png`, em `extras/originais/money/`) recolorida nas cores de cada nota de real (R$ 2 azul-acinzentada, R$ 5 roxa, R$ 10 vermelha, R$ 20 amarela, R$ 50 laranja, R$ 100 azul), com o "$" do meio trocado pelo valor. | Grátis, "pague quanto quiser"; a página não traz licença escrita: conferir. Crédito: `Dollar by Havran - https://havran.itch.io/dollar` | [x] |
| [Convenience Store Audio Pack](https://fulminisictus.itch.io/convenience-store-audio-pack) (Fulminisictus) | Gaveta do caixa, moedas no balcão, bipe do scanner, ambiente da loja. | Preço livre — conferir | [ ] |
| [UI Clicky Sound and FX Pack](https://gmorkh.itch.io/uiscp) (Gmorkh) | Cliques e sons de interface. | Grátis — conferir | [ ] |
| [Dialogue Blips Free](https://heyheythere.itch.io/dialogue-blips-free) (heyheythere) | Vozes "blip" das falas dos NPCs. No projeto ficam só as 5 vozes usadas (bit, bright, calm, marimba, square), em `addons/dialogue_blips/`; o resto do pack e a voz "typewriter" foram removidos por não serem usados. | CC BY 4.0 — crédito: `Dialogue Blips Free by heyheythere - https://heyheythere.itch.io/dialogue-blips-free - CC BY 4.0` | [x] |

## Para desenhar

Ferramentas: [Piskel](https://www.piskelapp.com) (grátis, no navegador) ou Aseprite/LibreSprite.

- [x] Cerveja (lata): lata amarela do Pixel Mart recolorida para âmbar (`assets/items/beer_can.png`)
- [x] Sacola: sacola de papel do Pixel Mart (`assets/items/paper_bag.png`)
- [x] Maquininha de cartão: arte própria (`assets/checkout/card_machine.png`); os textos de aguardando, processando, aprovado e recusado vão na tela
- [x] Notas e moedas de real: moedas do Coins Asset e notas do Dollar recoloridas, em `assets/money/`
- [x] Sujeira do banheiro em pixel (gerada por código em blocos de pixel)
- [x] Clientes, scanner e céu do menu: arte própria (ver abaixo)

## Outras fontes

- Foto do banheiro: [Vaso sanitário de cerâmica branca](https://unsplash.com/pt-br/fotografias/vaso-sanitario-de-ceramica-branca-VCVI5QUvFAY),
  por [Gabor Monori](https://unsplash.com/@gabor) no Unsplash. Licença Unsplash: uso livre, inclusive comercial,
  sem crédito obrigatório (mas vamos creditar mesmo assim). Banheiro abandonado com pichação; a sujeira em pixel vai por cima.
  No projeto: `assets/backgrounds/bathroom.jpg` (reduzida para 1920 px); o original em resolução cheia está em `extras/originais/`.

## Efeitos sonoros (Freesound)

Em `zing-shop-game/assets/sounds/`; os originais estão em `extras/originais/sons/`.
Os arquivos do jogo foram cortados, normalizados e (a água) emendados para repetir sem pausa.

| Som | Arquivo | Origem | Licença |
|---|---|---|---|
| Sino de balcão (chegada do cliente) | `bell.wav` | [Reception Bell](https://freesound.org/s/398281/) por FlashTrauma | CC0 |
| Alarme de erro | `alarm.wav` | [Incorrect Buzzer](https://freesound.org/s/700641/) por Producing_RayLite | CC0 |
| Início do dia (cartão "Dia N"; volume subido 6 dB) | `day_start.wav` | [shop door chime](https://freesound.org/s/879804/) por qvantor | CC0 |
| Fim do dia (resumo; trecho de 7,3 s do original de 35 s, de 0:10,7 até 0:18: duas frases de 4 badaladas) | `day_end.wav` | [machine clock hour ring](https://freesound.org/s/449275/) por dwoboyle | CC BY 4.0, crédito: `machine clock hour ring by dwoboyle - https://freesound.org/s/449275/ - CC BY 4.0` |
| Moeda caindo na mesa de troco | `coin_drop.wav` | [coin drop 26](https://freesound.org/s/699521/) por valenspire | CC0 |
| Nota na mesa de troco (volume subido 20 dB); também é o farfalhar do jornal da manhã | `bill.wav` | [Dollar out of wallet](https://freesound.org/s/444414/) por mtjohnson | CC0 |
| Cartão passando na maquininha | `card_swipe.wav` | [6-o](https://freesound.org/s/159368/) por huminaatio | CC0 |
| Jato de água (mangueira) | `water_spray.wav` | [20060727.kitchen.jet.wav](https://freesound.org/s/21198/) por dobroide | CC BY 4.0, crédito: `20060727.kitchen.jet.wav by dobroide - https://freesound.org/s/21198/ - CC BY 4.0` |

## Música do Convenience Store Audio Pack

Pacote de Tim Reichert ([fulminisictus.itch.io](https://fulminisictus.itch.io), site [tim-reichert.com](https://tim-reichert.com)).
Crédito pedido pelo autor: **Tim Reichert**, com link para o site dele.

| O quê | Arquivo | Licença |
|---|---|---|
| Músicas (menu, Tutorial e Dias 1 a 5; escolhidas em `DayData.music`) | `assets/music/*.ogg` (Poppy Shop, Poppy Shop Midpass, PoppyShop Cutoff, Quircky Shop, Jazzy Shop) | CC BY-NC 4.0 (**uso não comercial**: ok para o trabalho da faculdade; se o jogo for vendido, trocar as músicas) |

As faixas já trazem a cauda do reverb no começo para o loop emendar; o autor manda entrar com fade (o autoload
`Music`, em `scenes/audio/music.gd`, faz isso). PoppyShop Cutoff só vinha em .wav e foi convertida para .ogg.

## Arte própria

Desenhada pelo script [tools/gerar_arte.py](../tools/gerar_arte.py) (`python3 tools/gerar_arte.py`), pixel a pixel, e
salva em `zing-shop-game/assets/`. Sem autor externo nem licença para creditar.

| O quê | Onde |
|---|---|
| Maquininha de cartão e moldura do scanner | `assets/checkout/` |
| Moedas e notas: recoloridas e montadas pelo script a partir do Coins Asset e do Dollar | `assets/money/` |
| Clientes em camadas (corpo, cabeça, rosto por humor, cabelo): desenhadas em tons de cinza, o jogo pinta com as cores de cada cliente | `assets/characters/` |
| Céu do menu (lua, nuvens, estrelas e prateleiras em silhueta), no estilo da apresentação | `assets/ui/menu_sky.png` |
| Lata de cerveja (recolorida do Pixel Mart) | `assets/items/beer_can.png` |
| Fotos do jornal (fachada, fachada com fila, disco voador, alien feliz e triste), em cinza pontilhado como foto impressa | `assets/news/` |

## Fonte

[Jersey 15](https://fonts.google.com/specimen/Jersey+15) por The Soft Type Project Authors, licença SIL Open Font License 1.1
(texto em `assets/fonts/OFL-Jersey15.txt`). É a fonte padrão do tema em `assets/theme/zing_theme.tres`.
Escolhida entre Pixelify Sans, VT323, Press Start 2P e outras por ter os números e o "Z" legíveis, o que importa para
ler datas de nascimento e valores.

## Créditos dentro do jogo

A aba **Créditos** do menu (`scenes/menu/credits.tscn`) lista só os assets de terceiros (sem nomes da equipe nem arte própria): Pixel Mart,
Coins Asset (CC BY 4.0), Dollar, foto do banheiro, fundo do mercado, vozes (CC BY 4.0), jato de água e relógio do fim do dia (CC BY 4.0),
sino, alarme, moeda, nota, cartão e início do dia (CC0), músicas (Tim Reichert) e a fonte Jersey 15 (OFL). O texto está no nó `Text` da cena, em BBCode. Ao incluir um asset
novo, acrescente a linha lá e neste arquivo.

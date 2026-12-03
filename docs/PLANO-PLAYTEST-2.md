# Plano do playtest 2 (dezembro/2026)

Feedback de 12 testadores sobre a build com Tutorial, Dia 1 e Dia 2. Parte dele já foi atendida
pelo plano anterior (4 PRs mesclados, já removido deste repositório); este plano cobre o que sobrou.

## O que apontaram

| Tema | Quem | Situação |
|---|---|---|
| Tutorial longo, só texto, deveria ser jogado; erro de digitação | Laura, Pedro, Carlos, Giovanni, Ingrid, Vicente, Gabriel S. | Em aberto: o tutorial tem ~38 passos de texto para 4 clientes |
| Cobrar e troco pouco intuitivos; conta de troco chata | Maria Eduarda, Pedro, Giovanni, Ingrid, Thiago, Gabriel S., Vicente | Parcial: PR #8 (clique põe 1, "TROCO ?", dica) e PR #10 (sem botão Cobrar) |
| Avisos e visuais pouco destacados; barra do banheiro discreta | Laura, Carlos, Thiago | Quase feito (PR #6); falta a barra do banheiro |
| Tempo é a maior dificuldade; bônus de tempo | João, Vicente, Gabriel | Parcial: pressa variada (PR #9), tempos sem calibrar |
| Faxina: não pular para o banheiro; banheiro confuso | Giovanni, João | Feito (PR #7) |
| Variar clientes e falas | Maria Eduarda, Gabriel | Parcial: pressa (PR #9); falta variar as falas |
| Avisar que o dia muda | Giovanni | Em aberto |
| Destacar a data de hoje | Gabriel S. | Em aberto |
| Foto do documento: a roupa confundiu, não percebeu que era outra pessoa | João | Em aberto |
| Perguntas: não dá para perguntar o nome a todos; perguntas fúteis irritam | Thiago | Em aberto |
| Texto passa rápido demais para ler | Gabriel S. | Em aberto |
| Scanner indiferente / itens reescaneáveis | Ingrid, Thiago | Em aberto, falta entender o que quiseram dizer |
| Esquecer a maquininha de cartão | Thiago | Em aberto |
| Não terminou o jogo | João | Em aberto: só existem Tutorial, Dia 1 e Dia 2 |

Elogios para manter: som, mecânica do scanner e limpeza (Giovanni); não achou repetitivo (Vicente).

## PRs, nesta ordem

Marque `[x]` quando o PR for mesclado.

### [x] 1. `feat/clareza-visual` (PR #11, feito dentro do PR #12)

- Barra do banheiro grande, com borda e cor que sobe de verde para vermelho.
- Data de hoje em destaque no painel de inspeção.
- Foto do documento por rosto (pele e cabelo próprios de cada cliente), sem a cor da roupa.
- Cartão "Dia N" ao começar cada dia (menos no Tutorial), com a fila parada enquanto aparece.
- Leitura mais lenta: recados do chefe ficam mais tempo e a fala dos clientes é digitada mais devagar.

### [x] 2. `feat/cobrar-troco-2` (feito no PR #12)

- Maquininha destacada (pisca) quando o cliente paga no cartão.
- Troco: decisão abaixo; implementar a escolhida (mostrar o valor, ajuda opcional ou só no Dia 1).
- Pagamento começa ao pôr tudo na sacola, sem botão Cobrar (**PR #10**, ainda aberto).

### [x] 3. `feat/tutorial-curto` (feito no PR #12)

- Tutorial com menos clientes e menos texto: ação primeiro, uma frase por passo, destaque no que
  clicar. Botão para pular.
- Revisar a ortografia de todo o texto do tutorial.
- Combinar com quem fez o Tutorial (PR #3) o que cortar.

### [x] 4. `feat/perguntas-falas` (feito no PR #12)

- Perguntar custa um pouco de paciência; cada cliente com suas perguntas (nem todos têm "nome").
- Mais variações de fala por situação e por cliente.

### [x] 5. `feat/tempo-dificuldade` (feito no PR #12)

- Calibrar paciência, gorjeta e meta depois de 1 a 4, com novo playtest.
- Bônus de tempo para quem atende muito rápido (ver decisão abaixo).

### [x] 6. `feat/dias-3-a-5` (feito no PR #12)

- Um dia por mecânica nova (regra de design do `CLAUDE.md`). Dia 3: cliente que mente sobre
  esconder um produto (do GDD); Dias 4 e 5 ainda sem definição.

## Decisões tomadas (padrão escolhido, trocar se discordarem)

O plano inteiro foi feito num só PR (#12), sem esperar as respostas, com estes padrões:

- **Troco:** o monitor mostra o valor do troco por padrão (`DayData.show_change_amount`). Só o Dia 5
  esconde, como desafio; a dica depois de 3 erros seguidos continua valendo nesse dia.
- **Tutorial:** 2 clientes (cartão e dinheiro) mais o treino do banheiro, 8 passos de texto (eram
  ~38), sem inspeção (ela entra no Dia 2) e com botão "Pular treino".
- **Bônus de tempo:** convive com a gorjeta. Atendeu certo com 60% da paciência sobrando: o próximo
  cliente chega com +5 s (`DayData.fast_service_ratio` e `fast_service_bonus_seconds`).
- **Perguntas:** cada uma custa paciência (mostrada no botão); as fúteis custam mais e irritam.
- **Dias 3 a 5:** Dia 3 mercadoria escondida, Dia 4 cartão recusado, Dia 5 tudo junto. Meta R$ 230.
- **Calibragem:** sem novo playtest, os tempos e a meta são palpite. Ajustar nos `.tres` dos dias.

## Decidido: o scanner fica como está

- "Indiferente" (Ingrid) foi a opinião de uma pessoa; os outros testadores gostaram do scanner e da
  física dos itens.
- "Reescaneável" (Thiago) era a ideia de poder escanear errado, passando um item mais de uma vez. Não
  queremos isso: cada item só conta uma vez.

## Ainda em aberto

- Troco físico, como os itens (Thiago): não feito; hoje é clique na gaveta.
- Dificuldade e meta dependem de um novo playtest.

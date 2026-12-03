# Plano do playtest 2 (dezembro/2026)

Feedback de 12 testadores sobre a build com Prólogo, Dia 1 e Dia 2. Parte dele já foi atendida
pelo plano anterior (`docs/PLANO-PLAYTEST.md`, 4 PRs mesclados); este plano cobre o que sobrou.

## O que apontaram

| Tema | Quem | Situação |
|---|---|---|
| Tutorial longo, só texto, deveria ser jogado; erro de digitação | Laura, Pedro, Carlos, Giovanni, Ingrid, Vicente, Gabriel S. | Em aberto: o Prólogo tem ~38 passos de texto para 4 clientes |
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
| Não terminou o jogo | João | Em aberto: só existem Prólogo, Dia 1 e Dia 2 |

Elogios para manter: som, mecânica do scanner e limpeza (Giovanni); não achou repetitivo (Vicente).

## PRs, nesta ordem

Marque `[x]` quando o PR for mesclado.

### [ ] 1. `feat/clareza-visual`

- Barra do banheiro grande, com borda e cor que sobe de verde para vermelho.
- Data de hoje em destaque no painel de inspeção.
- Foto do documento por rosto (pele e cabelo próprios de cada cliente), sem a cor da roupa.
- Cartão "Dia N" ao começar cada dia (menos no Prólogo), com a fila parada enquanto aparece.
- Leitura mais lenta: recados do chefe ficam mais tempo e a fala dos clientes é digitada mais devagar.

### [ ] 2. `feat/cobrar-troco-2`

- Maquininha destacada (pisca) quando o cliente paga no cartão.
- Troco: decisão abaixo; implementar a escolhida (mostrar o valor, ajuda opcional ou só no Dia 1).
- Pagamento começa ao pôr tudo na sacola, sem botão Cobrar (**PR #10**, ainda aberto).

### [ ] 3. `feat/tutorial-curto`

- Prólogo com menos clientes e menos texto: ação primeiro, uma frase por passo, destaque no que
  clicar. Botão para pular.
- Revisar a ortografia de todo o texto do tutorial.
- Combinar com quem fez o Prólogo (PR #3) o que cortar.

### [ ] 4. `feat/perguntas-falas`

- Perguntar custa um pouco de paciência; cada cliente com suas perguntas (nem todos têm "nome").
- Mais variações de fala por situação e por cliente.

### [ ] 5. `feat/tempo-dificuldade`

- Calibrar paciência, gorjeta e meta depois de 1 a 4, com novo playtest.
- Bônus de tempo para quem atende muito rápido (ver decisão abaixo).

### [ ] 6. `feat/dias-3-a-5`

- Um dia por mecânica nova (regra de design do `CLAUDE.md`). Dia 3: cliente que mente sobre
  esconder um produto (do GDD); Dias 4 e 5 ainda sem definição.

## Decisões em aberto (perguntar ao usuário)

- Troco: mostrar o valor por padrão e deixar a dificuldade só em montar, mostrar só no Dia 1, ou
  um botão de ajuda opcional? (Thiago, Pedro, Vicente)
- Tutorial: reduzir para quantos clientes? Sugestão: 2.
- Bônus de tempo (Gabriel): substitui a gorjeta do apressado ou convive com ela?
- Scanner: o que Ingrid e Thiago quiseram dizer com "indiferente" e "reescaneável"?
- Troco físico, como os itens (Thiago): vale o custo? Hoje é clique na gaveta.

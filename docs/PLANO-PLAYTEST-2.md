# Plano do playtest 2 (dezembro/2026)

Feedback de 12 testadores sobre a build com Tutorial, Dia 1 e Dia 2. O primeiro plano (4 PRs) e este
(6 PRs) já foram feitos e mesclados; este arquivo guarda o que cada crítica virou e o que ficou de fora.

## O que cada crítica virou

| Crítica | Quem | Situação |
|---|---|---|
| Tutorial longo, só texto, erro de digitação | Laura, Pedro, Carlos, Giovanni, Ingrid, Vicente, Gabriel S. | Era sobre o texto "Como jogar" antigo, que não existe mais; o tutorial interativo não recebeu essas críticas |
| Cobrar sem destaque; cobrar e troco pouco intuitivos | Maria Eduarda, Pedro, Giovanni, Ingrid, Thiago, Gabriel S., Vicente | Feito: sem botão Cobrar (o pagamento começa ao pôr tudo na sacola), clique põe 1 na mesa de troco, monitor com o troco, dica depois de 3 erros |
| Calcular o troco é chato; "troco faltante" (o jogo calcular quanto falta) | Pedro, Vicente, Gabriel S. | Feito como opção: tecla T liga e desliga "FALTAM R$ x" no monitor (desligada por padrão); o monitor mostra o troco nos Dias 1 a 4 |
| Avisos pouco destacados; barra do banheiro discreta | Laura, Carlos, Thiago | Feito: aviso do chefe colorido e em fila, "-R$ x" no HUD, barra grande |
| Faxina pula direto para o banheiro; banheiro confuso | Giovanni, João | Feito: cartão "Hora da faxina!" com o motivo |
| Clientes variados, pressa diferente | Maria Eduarda | Feito: calmo, normal e apressado, com gorjeta |
| Avisar que o dia muda | Giovanni | Feito: cartão "Dia N" |
| Destacar a data de hoje | Gabriel S. | Feito: etiqueta amarela |
| Foto do documento confunde pela roupa | João | Feito: a foto mostra só o rosto, com roupa neutra |
| Perguntas custam; perguntas fúteis irritam | Thiago | Feito: custam paciência (sem aviso) e as fúteis irritam |
| Esqueceu da maquininha | Thiago | Feito: ela pisca quando o cliente paga no cartão |
| Texto passa rápido demais | Gabriel S. | Feito: fala digitada mais devagar |
| Bônus de tempo para quem atende rápido | Gabriel | Feito: +5 s para o próximo cliente |
| Diversificar as falas; humor | Gabriel | Em andamento: variações de fala e clientes absurdos (ver abaixo) |
| Tempo é a maior dificuldade; dificuldade | João, Vicente | Fica para quando tudo estiver pronto (palpite até lá) |
| Reescanear itens; scanner "indiferente" | Thiago, Ingrid | Decidido: não (ver abaixo) |
| Troco físico, como os itens | Thiago | Decidido: não, complicaria |
| Não terminou o jogo | João | Hoje são 5 dias; depende do próximo playtest |

Elogios para manter: som, mecânica do scanner, física dos itens e limpeza (Giovanni); não achou repetitivo (Vicente).

## Decisões

- **Scanner fica como está.** "Indiferente" foi a opinião de uma pessoa; os outros gostaram do scanner
  e da física dos itens. Cada item só conta uma vez (reescanear era a ideia de escanear errado, que não
  queremos).
- **Troco físico:** não será feito.
- **Ajuda do troco (tecla T):** opcional e desligada por padrão; fica salva em `user://progresso.cfg`.
- **Tutorial:** curto, com as lições de inspeção (documento falso e menor comprando cerveja) de volta.
- **Tempo, bônus, gorjeta e meta (R$ 230):** são palpite; calibrar no fim, com novo playtest.
- **Sinal para revistar a bolsa (Dia 3):** quem esconde algo aparece nervoso: rosto de olhos arregalados
  espiando para o lado, treme, transpira (gota de suor) e fala gaguejando ("O-oi... só... só isso
  mesmo"). Quem não esconde nada não treme nem transpira. O Paulo é a isca: só fala meio ansioso e é
  inocente. O aviso do chefe do Dia 3 explica os sinais.
- **Dias 3 a 5** foram feitos, mas o usuário ainda não os testou: o foco agora é o core dos Dias 1 e 2.

## Humor (clientes absurdos)

Objetivo do jogo desde o início: situações absurdas.

- **Alienígena, em duas partes.** Dia 2: "Humberto", um alienígena disfarçado de humano, fala nada com
  nada e compra pilhas, pato-polvo de borracha, lâmpada e sabonete "para comer"; o jogador deve chamar o
  segurança (`CustomerData.Problem.ALIEN`, sempre caso de segurança). Dia 3: ele volta na forma real
  (verde, antenas), pede desculpas e diz que só quer se enturmar; **não** é caso de segurança (se o
  jogador o barrar, é erro e ele se lamenta).
- **Cliente que não para de pôr itens:** Dona Neide (cartão) e Seu Arlindo (dinheiro). Depois de o
  jogador passar tudo na sacola, "lembram de mais uma coisinha" e jogam outra leva na mesa, três vezes
  (`CustomerData.late_items` e `late_wave_size`).
- **Ideias que ficaram de fora** (para quando quiserem): cachorros dentro de um sobretudo, fantasma que
  só aparece quando o jogador não olha, cliente que paga com o "cartão de fidelidade da padaria",
  cliente que conta uma história de vida inteira.

## O que ainda depende de playtest
- Tempos de paciência, bônus, gorjeta e a meta da semana.
- Os Dias 3 a 5 (revistar a bolsa, cartão recusado e o Dia 5 sem mostrar o troco).

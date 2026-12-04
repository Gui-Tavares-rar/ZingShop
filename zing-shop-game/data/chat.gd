class_name Chat
extends Resource

## Uma conversa que o jogador puxa com o cliente (botão em "PERGUNTAR", junto com as perguntas): o que o jogador diz, o que o
## cliente responde e como ele reage. Não é interrogatório: para investigar o cliente existe `Question`.
## Conversa boa nasce da fala do cliente (a saudação abre o assunto) ou da manchete do dia (ChatTopic).

## Como o cliente reage ao assunto.
enum Reaction {
	## Responde e segue a vida.
	NEUTRAL,
	## Não gostou: fica bravo e perde paciência.
	ANNOYED,
	## Gostou: sorri e, se houver `tip_cents`, dá gorjeta na hora.
	PLEASED,
}

## O que o jogador diz (texto do botão).
@export var prompt: String = ""
@export_multiline var answer: String = ""
@export var reaction: Reaction = Reaction.NEUTRAL
## Segundos de paciência que a conversa custa (o jogador não é avisado: ele nota pela barra).
@export var cost_seconds: float = 2.0
## Gorjeta que o cliente dá ao se agradar (só vale com PLEASED), em centavos.
@export var tip_cents: int = 0

class_name TopicReaction
extends Chat

## Como um cliente específico reage ao assunto do dia (ver ChatTopic). Se `prompt` ficar vazio, vale a
## fala do jogador do próprio assunto.

@export var customer: CustomerData
## Se preenchido, o cliente já chega falando do assunto (no lugar da saudação) e o jogador só responde.
@export_multiline var opener: String = ""

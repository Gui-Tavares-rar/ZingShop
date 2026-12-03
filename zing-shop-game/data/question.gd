class_name Question
extends Resource

## Uma pergunta que o jogador pode fazer ao cliente na inspeção, e a resposta dele.

## Texto do botão que o jogador clica.
@export var prompt: String = ""
## O que o cliente responde. É aqui que ficam as pistas (nervosismo, contradições).
@export_multiline var answer: String = ""
## Segundos de paciência que a pergunta custa (o jogador não é avisado: ele nota pela barra).
@export var cost_seconds: float = 3.0
## Pergunta fútil: o cliente se irrita (o rosto fica bravo).
@export var annoying: bool = false

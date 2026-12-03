class_name BathroomIntro
extends Control

## Cartão "Hora da faxina!" que aparece antes do banheiro: diz o motivo e como lavar.
## O jogo fica parado (fila e paciência dos clientes) enquanto ele está na tela.

signal confirmed

## Tempo em que o botão fica travado ao aparecer, para um clique de quem ainda estava no caixa
## não pular o aviso sem querer.
const BUTTON_LOCK_TIME := 0.6

@onready var _reason_label: Label = %ReasonLabel
@onready var _how_to_label: Label = %HowToLabel
@onready var _button: Button = %StartButton


func _ready() -> void:
	_button.pressed.connect(_on_button_pressed)
	hide()


## `reason` é o que o jogador errou; `how_to` explica o minigame (texto completo ou curto).
func present(reason: String, how_to: String) -> void:
	_reason_label.text = "Motivo: " + reason
	_reason_label.visible = not reason.is_empty()
	_how_to_label.text = how_to
	_button.disabled = true
	show()
	create_tween().tween_callback(_unlock_button).set_delay(BUTTON_LOCK_TIME)


func _unlock_button() -> void:
	_button.disabled = false
	_button.grab_focus()


func _on_button_pressed() -> void:
	hide()
	confirmed.emit()

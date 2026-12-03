class_name PauseMenu
extends Control

## Atalhos de teclado do jogo: P pausa e continua, M volta ao menu e zera a semana, T liga e desliga a
## ajuda do troco.
## Pausa a árvore inteira enquanto a tela está aberta; por isso este nó continua rodando na pausa.

signal leave_requested
## A ajuda do troco foi ligada ou desligada (tecla T).
signal change_assist_toggled(on: bool)

@onready var _message: Label = %Message


func _ready() -> void:
	hide()
	_update_message()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode != KEY_P and key.keycode != KEY_M and key.keycode != KEY_T:
		return
	# Antes de agir: voltar ao menu tira este nó da árvore.
	get_viewport().set_input_as_handled()
	if key.keycode == KEY_P:
		_set_paused(not visible)
	elif key.keycode == KEY_T:
		var on := not GameSession.is_change_assist_on()
		GameSession.set_change_assist(on)
		_update_message()
		change_assist_toggled.emit(on)
	else:
		leave_requested.emit()


func _set_paused(paused: bool) -> void:
	visible = paused
	get_tree().paused = paused


func _update_message() -> void:
	_message.text = "P  continuar\nM  voltar ao menu (perde o dia)\nT  ajuda do troco: %s" % ("ligada" if GameSession.is_change_assist_on() else "desligada")

class_name Credits
extends Control

## Aba de créditos do menu: quem fez o jogo e de quem são a arte, o som e a fonte. O texto fica no nó
## Text, editável no Godot (BBCode). A lista completa, com links e licenças, está em docs/ASSETS.md.

signal closed

@onready var _close_button: Button = %CloseButton


func _ready() -> void:
	_close_button.pressed.connect(_close)
	hide()


func open() -> void:
	show()
	_close_button.grab_focus()


func _close() -> void:
	hide()
	closed.emit()

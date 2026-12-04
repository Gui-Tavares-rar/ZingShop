class_name TalkOptions
extends PanelContainer

## "CONVERSAR": as conversas que o jogador pode puxar com o cliente do caixa (ver Chat). Fica ao lado
## do cliente enquanto ele é atendido, a partir do Dia 2 (junto com a inspeção). Cada conversa só pode ser puxada uma vez.

## O jogador puxou uma conversa; quem responde é o cliente.
signal chosen(chat: Chat)

@onready var _options: VBoxContainer = %Options


func _ready() -> void:
	hide()


## Mostra as conversas do cliente que acabou de chegar. Sem nenhuma, o quadro nem aparece.
func present(chats: Array[Chat]) -> void:
	clear()
	for chat in chats:
		var button := Button.new()
		button.text = chat.prompt
		button.focus_mode = Control.FOCUS_NONE
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.custom_minimum_size = Vector2(0, 40)
		button.pressed.connect(_on_pressed.bind(chat, button))
		_options.add_child(button)
	visible = not chats.is_empty()


func clear() -> void:
	hide()
	for button in _options.get_children():
		_options.remove_child(button)
		button.queue_free()


func _on_pressed(chat: Chat, button: Button) -> void:
	button.disabled = true
	chosen.emit(chat)

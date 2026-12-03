class_name CardMachine
extends Button

## Maquininha de cartão. Quando o cliente paga no cartão, basta clicar nela.

signal payment_approved
## O cartão foi recusado (ver `activate`).
signal payment_declined

const PROCESSING_TIME := 1.2
const TITLE := ""

const PULSE_COLOR := Color(1.5, 1.5, 0.7)
const PULSE_TIME := 0.5
const DECLINED_TEXT_COLOR := Color("ff6b6b")

var _active := false
var _will_decline := false
var _pulse: Tween

@onready var _swipe_sound: AudioStreamPlayer = %SwipeSound


func _ready() -> void:
	pressed.connect(_on_pressed)
	reset()


## Liga a máquina e a faz piscar, para o jogador não esquecer dela. `will_decline`: recusa o cartão.
func activate(will_decline := false) -> void:
	_active = true
	_will_decline = will_decline
	disabled = false
	text = TITLE + "Clique para\npassar o cartão"
	_stop_pulse()
	_pulse = create_tween().set_loops()
	_pulse.tween_property(self, "modulate", PULSE_COLOR, PULSE_TIME)
	_pulse.tween_property(self, "modulate", Color.WHITE, PULSE_TIME)


## Cancela um pagamento em andamento e volta a máquina ao estado inicial.
func reset() -> void:
	_active = false
	_will_decline = false
	_stop_pulse()
	remove_theme_color_override("font_disabled_color")
	disabled = true
	text = TITLE + "- - -"


func _stop_pulse() -> void:
	if _pulse:
		_pulse.kill()
		_pulse = null
	modulate = Color.WHITE


func _on_pressed() -> void:
	if not _active:
		return
	_swipe_sound.play()
	_stop_pulse()
	disabled = true
	text = TITLE + "Processando..."
	await get_tree().create_timer(PROCESSING_TIME, false).timeout
	if not _active:
		return
	_active = false
	if _will_decline:
		add_theme_color_override("font_disabled_color", DECLINED_TEXT_COLOR)
		text = TITLE + "RECUSADO!"
		payment_declined.emit()
		return
	text = TITLE + "APROVADO!"
	payment_approved.emit()

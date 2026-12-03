class_name BossToast
extends PanelContainer

## Recado do chefe: aparece no topo da tela com a cor do tipo (aviso, bronca ou elogio) e some
## depois de um tempo proporcional ao tamanho do texto. Recados que chegam com outro na tela
## entram numa fila e aparecem um de cada vez.

enum Kind { INFO, REPRIMAND, PRAISE }

const MIN_TIME := 4.0
const BASE_TIME := 2.0
## Segundos de leitura por caractere.
const TIME_PER_CHAR := 0.08
const MAX_TIME := 12.0
## Máximo de recados esperando; passando disso, o mais antigo da fila é descartado.
const MAX_PENDING := 3
const FADE_IN := 0.15
const FADE_OUT := 0.3

## Cor de fundo, do texto e título por tipo de recado.
const STYLES := {
	Kind.INFO: {"title": "CHEFE", "background": Color("ff6fa8"), "text": Color("1c1030")},
	Kind.REPRIMAND: {"title": "CHEFE · BRONCA!", "background": Color("e5484d"), "text": Color("ffffff")},
	Kind.PRAISE: {"title": "CHEFE · BOA!", "background": Color("46c46e"), "text": Color("0f2a18")},
}

var _showing := false
var _pending: Array[Dictionary] = []
var _tween: Tween
var _style: StyleBoxFlat

@onready var _title_label: Label = %TitleLabel
@onready var _message_label: Label = %BossLabel


func _ready() -> void:
	hide()
	# Cópia própria do estilo, para trocar a cor sem mexer no recurso da cena.
	_style = (get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	add_theme_stylebox_override("panel", _style)


func say(message: String, kind: Kind = Kind.INFO) -> void:
	_pending.append({"message": message, "kind": kind})
	if _pending.size() > MAX_PENDING:
		_pending.pop_front()
	if not _showing:
		_show_next()


## Tempo que um recado fica na tela, em segundos.
static func display_time(message: String) -> float:
	return clampf(BASE_TIME + message.length() * TIME_PER_CHAR, MIN_TIME, MAX_TIME)


func _show_next() -> void:
	if _pending.is_empty():
		_showing = false
		hide()
		return
	_showing = true
	var next: Dictionary = _pending.pop_front()
	var message: String = next["message"]
	var look: Dictionary = STYLES[next["kind"]]
	_title_label.text = look["title"]
	_title_label.add_theme_color_override("font_color", look["text"])
	_message_label.text = message
	_message_label.add_theme_color_override("font_color", look["text"])
	_style.bg_color = look["background"]
	modulate.a = 0.0
	show()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, FADE_IN)
	_tween.tween_interval(display_time(message))
	_tween.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	_tween.tween_callback(_show_next)

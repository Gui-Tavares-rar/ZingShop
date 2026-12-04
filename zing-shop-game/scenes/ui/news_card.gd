class_name NewsCard
extends Control

## Jornal da manhã ("Folha do Chonga"): aparece depois do cartão do dia, com a manchete de hoje
## (DayData.pick_news). O jogo fica parado (fila e paciência dos clientes) enquanto ele está na tela.

signal confirmed

## Tempo em que o botão fica travado ao aparecer, para quem ainda clicava no cartão do dia não
## pular o jornal sem ler.
const BUTTON_LOCK_TIME := 0.8
const WEEKDAYS := ["Domingo", "Segunda-feira", "Terça-feira", "Quarta-feira", "Quinta-feira", "Sexta-feira", "Sábado"]
const MONTHS := ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto", "setembro",
	"outubro", "novembro", "dezembro"]

@onready var _paper: Control = %Paper
@onready var _date_label: Label = %DateLabel
@onready var _kicker_label: Label = %KickerLabel
@onready var _headline_label: Label = %HeadlineLabel
@onready var _body_label: Label = %BodyLabel
@onready var _picture_frame: Control = %PictureFrame
@onready var _picture: TextureRect = %Picture
@onready var _side_box: Control = %SideBox
@onready var _side_label: Label = %SideLabel
@onready var _button: Button = %OpenButton
@onready var _paper_sound: AudioStreamPlayer = %PaperSound


func _ready() -> void:
	_button.pressed.connect(_on_button_pressed)
	hide()


func present(edition: NewsData, year: int, month: int, day: int) -> void:
	_date_label.text = date_text(year, month, day)
	_kicker_label.text = edition.kicker()
	_kicker_label.add_theme_color_override("font_color", edition.kicker_color())
	_headline_label.text = edition.headline
	_body_label.text = edition.body
	_picture.texture = edition.picture
	_picture_frame.visible = edition.picture != null
	_side_label.text = "Também nesta edição: " + edition.side_note
	_side_box.visible = not edition.side_note.is_empty()
	_button.disabled = true
	modulate.a = 0.0
	show()
	_paper_sound.play()
	# O jornal chega girando de leve, como se fosse jogado no balcão.
	_paper.pivot_offset = _paper.size / 2.0
	_paper.rotation_degrees = -6.0
	_paper.scale = Vector2(0.85, 0.85)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "modulate:a", 1.0, 0.25)
	tween.tween_property(_paper, "rotation_degrees", -1.0, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(_paper, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	create_tween().tween_callback(_unlock_button).set_delay(BUTTON_LOCK_TIME)


## Ex.: "Segunda-feira, 16 de março de 2026".
static func date_text(year: int, month: int, day: int) -> String:
	var unix := Time.get_unix_time_from_datetime_dict({"year": year, "month": month, "day": day, "hour": 12})
	var weekday: int = Time.get_datetime_dict_from_unix_time(unix)["weekday"]
	return "%s, %d de %s de %d" % [WEEKDAYS[weekday], day, MONTHS[clampi(month, 1, 12) - 1], year]


func _unlock_button() -> void:
	_button.disabled = false
	_button.grab_focus()


func _on_button_pressed() -> void:
	hide()
	confirmed.emit()

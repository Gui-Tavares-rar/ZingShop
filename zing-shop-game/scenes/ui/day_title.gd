class_name DayTitle
extends Control

## Cartão que abre cada dia ("Dia 2" e a data). A cena do dia deixa a fila parada enquanto ele aparece.

signal finished

const FADE_IN := 0.3
const HOLD_TIME := 1.8
const FADE_OUT := 0.4

@onready var _title_label: Label = %TitleLabel
@onready var _date_label: Label = %DateLabel
@onready var _chime_sound: AudioStreamPlayer = %ChimeSound


func _ready() -> void:
	hide()


func present(title: String, date_text: String) -> void:
	_title_label.text = title
	_date_label.text = date_text
	modulate.a = 0.0
	show()
	_chime_sound.play()
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 1.0, FADE_IN)
	tween.tween_interval(HOLD_TIME)
	tween.tween_property(self, "modulate:a", 0.0, FADE_OUT)
	tween.tween_callback(_finish)


func _finish() -> void:
	hide()
	finished.emit()

class_name HasteBadge
extends PanelContainer

## Etiqueta que mostra a pressa do cliente: vermelha para apressado, azul para calmo.
## Cliente normal não tem etiqueta. No modo compacto (fila) mostra só um símbolo.

const LOOKS := {
	CustomerData.Haste.APRESSADO: {"text": "APRESSADO", "short": "!!", "background": Color("e5484d"), "font": Color("ffffff")},
	CustomerData.Haste.CALMO: {"text": "CALMO", "short": "zz", "background": Color("4a9bd9"), "font": Color("ffffff")},
}

var _style: StyleBoxFlat

@onready var _label: Label = %Label


func _ready() -> void:
	# Cópia própria do estilo, para trocar a cor sem mexer no recurso da cena.
	_style = (get_theme_stylebox("panel") as StyleBoxFlat).duplicate()
	add_theme_stylebox_override("panel", _style)


func show_for(haste: CustomerData.Haste, compact := false) -> void:
	if not LOOKS.has(haste):
		hide()
		return
	var look: Dictionary = LOOKS[haste]
	_label.text = look["short"] if compact else look["text"]
	_label.add_theme_color_override("font_color", look["font"])
	_style.bg_color = look["background"]
	show()

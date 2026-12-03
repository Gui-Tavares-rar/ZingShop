@tool
class_name PersonFigure
extends Control

## Boneco provisório desenhado por código, até termos sprites de clientes.

enum Mood { NEUTRAL, HAPPY, ANGRY }

const OUTLINE_COLOR := Color("1c1030")
## Roupa de quem aparece na foto do documento (todos iguais, para só o rosto contar).
const NEUTRAL_CLOTHES := Color("d4d8e0")

@export var body_color: Color = Color("8f6ae6"):
	set(value):
		body_color = value
		queue_redraw()
@export var skin_color: Color = Color("f2c4a0"):
	set(value):
		skin_color = value
		queue_redraw()
@export var hair_color: Color = Color("5a3825"):
	set(value):
		hair_color = value
		queue_redraw()
@export var hair_style: CustomerData.HairStyle = CustomerData.HairStyle.SHORT:
	set(value):
		hair_style = value
		queue_redraw()
## Na foto do documento: roupa neutra, sem a cor da roupa do cliente.
@export var neutral_clothes := false:
	set(value):
		neutral_clothes = value
		queue_redraw()
@export var mood: Mood = Mood.NEUTRAL:
	set(value):
		mood = value
		queue_redraw()


func _draw() -> void:
	var line_width := maxf(size.x * 0.02, 1.5)
	var r := size.x * 0.24
	var head := Vector2(size.x * 0.5, r + 2.0)
	var body_top := head.y + r * 0.8
	var body := Rect2(size.x * 0.12, body_top, size.x * 0.76, size.y - body_top)

	draw_rect(body, NEUTRAL_CLOTHES if neutral_clothes else body_color)
	draw_rect(body, OUTLINE_COLOR, false, line_width)
	# Cabelo comprido aparece dos lados, atrás da cabeça.
	if hair_style == CustomerData.HairStyle.LONG:
		for side in [-1.0, 1.0]:
			var strand := Rect2(head.x + side * r * 0.82 - r * 0.2, head.y - r * 0.3, r * 0.4, r * 1.5)
			draw_rect(strand, hair_color)
			draw_rect(strand, OUTLINE_COLOR, false, line_width)
	draw_circle(head, r, skin_color)
	draw_arc(head, r, 0.0, TAU, 32, OUTLINE_COLOR, line_width)
	_draw_hair_cap(head, r, line_width)

	var eye_radius := maxf(r * 0.1, 1.5)
	draw_circle(head + Vector2(-0.38, -0.1) * r, eye_radius, OUTLINE_COLOR)
	draw_circle(head + Vector2(0.38, -0.1) * r, eye_radius, OUTLINE_COLOR)

	match mood:
		Mood.HAPPY:
			draw_arc(head + Vector2(0.0, 0.2) * r, r * 0.35, 0.3, PI - 0.3, 12, OUTLINE_COLOR, line_width)
		Mood.ANGRY:
			draw_arc(head + Vector2(0.0, 0.75) * r, r * 0.3, PI + 0.4, TAU - 0.4, 12, OUTLINE_COLOR, line_width)
			draw_line(head + Vector2(-0.6, -0.45) * r, head + Vector2(-0.18, -0.25) * r, OUTLINE_COLOR, line_width)
			draw_line(head + Vector2(0.6, -0.45) * r, head + Vector2(0.18, -0.25) * r, OUTLINE_COLOR, line_width)
		_:
			draw_line(head + Vector2(-0.25, 0.45) * r, head + Vector2(0.25, 0.45) * r, OUTLINE_COLOR, line_width)


## Franja do cabelo: um capuz no alto da cabeça, que termina acima dos olhos. O coque é uma bolinha.
func _draw_hair_cap(head: Vector2, r: float, line_width: float) -> void:
	if hair_style == CustomerData.HairStyle.NONE:
		return
	var hairline := -0.35
	var edge := asin(-hairline / 1.04)
	var points := PackedVector2Array()
	for step in 13:
		var angle := PI + edge + (PI - 2.0 * edge) * step / 12.0
		points.append(head + Vector2(cos(angle), sin(angle)) * r * 1.04)
	draw_colored_polygon(points, hair_color)
	draw_polyline(points, OUTLINE_COLOR, line_width)
	if hair_style == CustomerData.HairStyle.BUN:
		var bun := head + Vector2(0.0, -r * 1.18)
		draw_circle(bun, r * 0.36, hair_color)
		draw_arc(bun, r * 0.36, 0.0, TAU, 16, OUTLINE_COLOR, line_width)

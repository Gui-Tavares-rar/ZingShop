class_name QueueView
extends HBoxContainer

## Bonecos dos clientes esperando na fila.

const FIGURE_SIZE := Vector2(54.0, 108.0)
const FIGURE_SCENE := preload("res://scenes/customer/person_figure.tscn")
const BADGE_SCENE := preload("res://scenes/customer/haste_badge.tscn")
## Altura, no boneco, onde a etiqueta de pressa fica (no peito).
const BADGE_Y := 58.0


func show_customers(customers: Array[CustomerData]) -> void:
	for figure in get_children():
		remove_child(figure)
		figure.queue_free()
	# A fila cresce para a esquerda: o primeiro da fila fica mais perto do caixa.
	for i in range(customers.size() - 1, -1, -1):
		var figure: PersonFigure = FIGURE_SCENE.instantiate()
		figure.body_color = customers[i].body_color
		figure.skin_color = customers[i].skin_color
		figure.hair_color = customers[i].hair_color
		figure.hair_style = customers[i].hair_style
		figure.custom_minimum_size = FIGURE_SIZE
		figure.size_flags_vertical = Control.SIZE_SHRINK_END
		figure.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(figure)
		_add_haste_badge(figure, customers[i].haste)


func _add_haste_badge(figure: PersonFigure, haste: CustomerData.Haste) -> void:
	var badge: HasteBadge = BADGE_SCENE.instantiate()
	figure.add_child(badge)
	badge.show_for(haste, true)
	badge.position = Vector2((FIGURE_SIZE.x - badge.get_combined_minimum_size().x) * 0.5, BADGE_Y)

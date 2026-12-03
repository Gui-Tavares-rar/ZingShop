class_name FloatingText
extends Label

## Texto que desliza para baixo enquanto some e depois se remove, tipo o "-R$ 5,00" do desconto.

const TRAVEL := Vector2(0.0, 36.0)
const LIFETIME := 1.6


func begin(message: String, color: Color) -> void:
	text = message
	add_theme_color_override("font_color", color)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", position + TRAVEL, LIFETIME).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, LIFETIME * 0.4).set_delay(LIFETIME * 0.6)
	tween.chain().tween_callback(queue_free)

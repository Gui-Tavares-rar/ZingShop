class_name Hud
extends PanelContainer

## Barra do topo: dia, clientes atendidos, ganho do dia, progresso da meta e medidor do banheiro.
## O "-R$ X" dos descontos cai embaixo do ganho do dia e o medidor do banheiro pisca quando sobe.

const FLOATING_TEXT := preload("res://scenes/ui/floating_text.tscn")
const PENALTY_COLOR := Color("ff6b6b")
const BONUS_COLOR := Color("7dffa8")
const BLINK_COLOR := Color(1.0, 0.35, 0.35)
## A barra do banheiro vai de verde (vazia) a vermelho (cheia).
const METER_LOW := Color("46c46e")
const METER_MID := Color("f2c14e")
const METER_HIGH := Color("e5484d")
const BLINK_TIME := 0.18
const BLINK_COUNT := 3
## Distância entre dois "-R$ X" que aparecem juntos, para um não cobrir o outro.
const FLOAT_STAGGER := 28.0

@onready var _day_label: Label = %DayLabel
@onready var _served_label: Label = %ServedLabel
@onready var _earnings_label: Label = %EarningsLabel
@onready var _week_label: Label = %WeekLabel
@onready var _bathroom_meter: Control = %BathroomMeter
@onready var _bathroom_bar: ProgressBar = %BathroomBar
@onready var _float_layer: Control = %FloatLayer

var _last_bathroom_meter := 0.0
var _meter_fill: StyleBoxFlat
var _blink_tween: Tween
var _penalties_showing := 0


func refresh(day_title: String, served: int, customer_count: int, earnings_cents: int, week_cents: int, goal_cents: int, bathroom_meter: float) -> void:
	_day_label.text = day_title
	_served_label.text = "Atendidos: %d/%d" % [served, customer_count]
	_earnings_label.text = "Ganho do dia: " + Money.format(earnings_cents)
	_week_label.text = "Meta da semana: %s / %s" % [Money.format(week_cents), Money.format(goal_cents)]
	if bathroom_meter > _last_bathroom_meter:
		_blink_bathroom_meter()
	_last_bathroom_meter = bathroom_meter
	_bathroom_bar.value = bathroom_meter
	_color_bathroom_bar(bathroom_meter / 100.0)


func _ready() -> void:
	# Cópia própria do preenchimento, para trocar a cor conforme o medidor sobe.
	_meter_fill = (_bathroom_bar.get_theme_stylebox("fill") as StyleBoxFlat).duplicate()
	_bathroom_bar.add_theme_stylebox_override("fill", _meter_fill)


func _color_bathroom_bar(ratio: float) -> void:
	if ratio < 0.5:
		_meter_fill.bg_color = METER_LOW.lerp(METER_MID, ratio * 2.0)
	else:
		_meter_fill.bg_color = METER_MID.lerp(METER_HIGH, (ratio - 0.5) * 2.0)


## Mostra o desconto caindo embaixo do ganho do dia.
func show_penalty(cents: int) -> void:
	_show_floating(Money.format(-cents), PENALTY_COLOR)


## Mostra um ganho extra (gorjeta) caindo embaixo do ganho do dia.
func show_bonus(cents: int) -> void:
	_show_floating("+" + Money.format(cents), BONUS_COLOR)


func _show_floating(message: String, color: Color) -> void:
	var floating: FloatingText = FLOATING_TEXT.instantiate()
	_float_layer.add_child(floating)
	floating.position = _float_layer.get_global_transform().affine_inverse() \
		* (_earnings_label.global_position + Vector2(0.0, _earnings_label.size.y + _penalties_showing * FLOAT_STAGGER))
	floating.begin(message, color)
	_penalties_showing += 1
	floating.tree_exited.connect(func() -> void: _penalties_showing -= 1)


## Aviso curto no alto da tela (ex.: "Ajuda do troco: ligada").
func show_notice(message: String) -> void:
	var floating: FloatingText = FLOATING_TEXT.instantiate()
	_float_layer.add_child(floating)
	floating.position = _float_layer.get_global_transform().affine_inverse() * Vector2(470.0, 52.0)
	floating.begin(message, Color.WHITE)


func _blink_bathroom_meter() -> void:
	if _blink_tween:
		_blink_tween.kill()
	_bathroom_meter.modulate = Color.WHITE
	_blink_tween = create_tween().set_loops(BLINK_COUNT)
	_blink_tween.tween_property(_bathroom_meter, "modulate", BLINK_COLOR, BLINK_TIME)
	_blink_tween.tween_property(_bathroom_meter, "modulate", Color.WHITE, BLINK_TIME)

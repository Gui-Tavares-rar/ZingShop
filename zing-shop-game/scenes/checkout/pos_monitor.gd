class_name PosMonitor
extends PanelContainer

## Tela do computador do caixa: itens registrados, total, valor recebido e troco.

var _total_cents := 0

@onready var _scroll: ScrollContainer = %Scroll
@onready var _lines: VBoxContainer = %Lines
@onready var _total_label: Label = %TotalLabel
@onready var _received_label: Label = %ReceivedLabel
@onready var _change_label: Label = %ChangeLabel
@onready var _missing_label: Label = %MissingLabel
@onready var _status_label: Label = %StatusLabel


func _ready() -> void:
	reset()


func reset(status: String = "Aguardando cliente...") -> void:
	for line in _lines.get_children():
		line.queue_free()
	_total_cents = 0
	_total_label.text = "TOTAL  " + Money.format(0)
	_received_label.hide()
	_change_label.hide()
	_missing_label.hide()
	_status_label.text = status


func add_item(item: ItemData) -> void:
	var line := HBoxContainer.new()
	var name_label := _make_label(item.display_name)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	line.add_child(name_label)
	line.add_child(_make_label(Money.format(item.price_cents)))
	_lines.add_child(line)
	_total_cents += item.price_cents
	_total_label.text = "TOTAL  " + Money.format(_total_cents)
	await get_tree().process_frame
	if is_instance_valid(line):
		_scroll.ensure_control_visible(line)


## Pagamento em dinheiro: mostra o recebido e o troco como "?", para o jogador calcular.
func show_received(cents: int) -> void:
	_received_label.text = "RECEBIDO  " + Money.format(cents)
	_received_label.show()
	_change_label.text = "TROCO  ?"
	_change_label.show()


## Ajuda do troco: quanto falta (positivo), sobra (negativo) ou já está certo (zero) na mesa.
func show_missing(cents: int) -> void:
	if cents > 0:
		_missing_label.text = "FALTAM  " + Money.format(cents)
	elif cents < 0:
		_missing_label.text = "SOBRAM  " + Money.format(-cents)
	else:
		_missing_label.text = "TROCO CERTO!"
	_missing_label.show()


func hide_missing() -> void:
	_missing_label.hide()


## Dica: escreve o valor do troco no lugar do "?".
func reveal_change(cents: int) -> void:
	_change_label.text = "TROCO  " + Money.format(cents)


func set_status(text: String) -> void:
	_status_label.text = text


func _make_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	return label

class_name Checkout
extends Control

## Balcão do caixa: itens do cliente, scanner, sacola, monitor, maquininha, gaveta e mesa de troco.
## Conduz uma venda do escaneamento até o pagamento e avisa o resultado por sinais.

## Todos os itens foram registrados e o jogador cobrou; o pagamento começou.
signal payment_started
## A venda terminou. No dinheiro, traz o troco dado e o esperado; no cartão, os dois são 0.
## O cliente vai pôr mais itens na mesa (ver CustomerData.late_items).
signal customer_adds_items
## O cartão do cliente foi recusado; em seguida ele paga em dinheiro (vem outro payment_started).
signal card_declined
signal sale_finished(correct: bool, given_cents: int, expected_cents: int)
## Todos os itens do cliente passaram pelo scanner.
signal all_items_scanned
## Com retry_wrong_change ligado: o troco entregue estava errado e o jogador pode tentar de novo.
signal change_rejected(given_cents: int, expected_cents: int)

enum State { IDLE, SCANNING, AWAITING_CARD, MAKING_CHANGE }

const ITEM_SCENE := preload("res://scenes/checkout/scannable_item.tscn")
const ITEM_SPACING := Vector2(84.0, 84.0)
const ITEM_THROW_INTERVAL := 0.15
const ITEM_FLIGHT_TIME := 0.6
const BAG_FLIGHT_TIME := 0.35
## Tempo que "RECUSADO!" fica na máquina antes de o cliente pagar em dinheiro.
const DECLINED_TIME := 1.6
## Pausa entre o jogador terminar a sacola e o cliente jogar mais itens.
const LATE_ITEMS_DELAY := 0.9

## Troco errado não encerra a venda: o troco volta para a mesa e o jogador corrige.
## Usado no treinamento (tutorial).
var retry_wrong_change := false

var _state := State.IDLE
var _customer: CustomerData
var _items: Array[ScannableItem] = []
var _scanned_count := 0
## Itens já soltos na sacola. Quando todos estão lá, o pagamento começa sozinho.
var _bagged_count := 0
## Quanto o cliente entrega em dinheiro nesta venda (o que está nos dados, ou a nota do plano B).
var _cash_received := 0
var _paying_cash := false
## De onde o cliente arremessa os itens (para as levas tardias).
var _throw_from := Vector2.ZERO
## Ajuda do troco ligada (tecla T): o monitor mostra quanto falta na mesa de troco.
var _change_assist := false
## Itens que o cliente ainda vai pôr na mesa depois de a sacola encher.
var _late_pending: Array[ItemData] = []

@onready var _monitor: PosMonitor = %Monitor
@onready var _desk: Control = %Desk
@onready var _landing_area: Control = %ItemLandingArea
@onready var _scanner: Scanner = %Scanner
@onready var _bag: Control = %Bag
@onready var _card_machine: CardMachine = %CardMachine
@onready var _cash_drawer: CashDrawer = %CashDrawer
@onready var _change_tray: ChangeTray = %ChangeTray
@onready var _item_layer: Control = %ItemLayer


func _ready() -> void:
	_card_machine.payment_approved.connect(_on_card_payment_approved)
	_card_machine.payment_declined.connect(_on_card_payment_declined)
	_cash_drawer.money_taken.connect(_change_tray.add_money)
	_cash_drawer.money_returned.connect(_change_tray.remove_money)
	_change_tray.total_changed.connect(func(_total: int) -> void: _update_change_assist())
	_change_tray.change_delivered.connect(_on_change_delivered)


## Começa a atender `customer`, que arremessa os itens a partir de `throw_from` (posição global).
func serve(customer: CustomerData, throw_from: Vector2) -> void:
	_customer = customer
	_scanned_count = 0
	_bagged_count = 0
	_cash_received = 0
	_paying_cash = false
	_monitor.reset("Escaneie os itens")
	_throw_from = throw_from
	_late_pending = customer.late_items.duplicate()
	_spawn_items(customer.items, throw_from)
	_state = State.SCANNING


## O cliente desistiu: cancela o pagamento e some com os itens da mesa.
func abandon() -> void:
	_state = State.IDLE
	_monitor.set_status("VENDA CANCELADA")
	_card_machine.reset()
	_set_cash_enabled(false)
	for item in _items:
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		item.create_tween().tween_property(item, "modulate:a", 0.0, 0.4)


## Limpa o balcão para o próximo cliente.
func clear() -> void:
	for item in _items:
		item.queue_free()
	_items.clear()
	_change_tray.clear()
	_card_machine.reset()
	_monitor.reset()
	_late_pending.clear()
	_customer = null
	_state = State.IDLE


## O cliente arremessa os itens, um por um, em cima da mesa.
func _spawn_items(list: Array[ItemData], throw_from: Vector2) -> void:
	var landings := _pick_landing_spots(list.size())
	for i in list.size():
		var item: ScannableItem = ITEM_SCENE.instantiate()
		item.hide()
		_item_layer.add_child(item)
		item.setup(list[i], _scanner)
		item.scanned.connect(_on_item_scanned)
		item.released.connect(_on_item_released)
		_items.append(item)
		var from := throw_from - item.size / 2.0
		get_tree().create_timer(i * ITEM_THROW_INTERVAL, false).timeout.connect(
			item.throw_to.bind(from, landings[i], ITEM_FLIGHT_TIME))


## Sorteia onde cada item cai, sem empilhar: divide a área de pouso em células e embaralha.
func _pick_landing_spots(count: int) -> Array[Vector2]:
	var area := _landing_area.get_global_rect()
	var columns := maxi(int(area.size.x / ITEM_SPACING.x), 1)
	var rows := maxi(int(area.size.y / ITEM_SPACING.y), 1)
	var cells: Array[Vector2] = []
	for row in rows:
		for column in columns:
			cells.append(area.position + Vector2(column, row) * ITEM_SPACING)
	cells.shuffle()
	var spots: Array[Vector2] = []
	for i in count:
		spots.append(cells[i % cells.size()] + Vector2(randf_range(0.0, 12.0), randf_range(0.0, 12.0)))
	return spots


func _on_item_scanned(item: ScannableItem) -> void:
	if _state != State.SCANNING:
		return
	_scanner.beep()
	_monitor.add_item(item.data)
	_scanned_count += 1
	if _scanned_count == _items.size() and _late_pending.is_empty():
		_monitor.set_status("Todos os itens registrados. Solte o último na sacola.")
		all_items_scanned.emit()


## Item escaneado é jogado na sacola ao soltar; os outros caem de volta na mesa se forem soltos no ar.
func _on_item_released(item: ScannableItem) -> void:
	if not item.is_scanned:
		item.drop_to(_desk.get_global_rect().position.y + randf_range(8.0, 40.0))
		return
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bag := _bag.get_global_rect()
	var target := Vector2(
		randf_range(bag.position.x + 8.0, bag.end.x - item.size.x - 8.0),
		randf_range(bag.position.y + 36.0, bag.end.y - item.size.y - 8.0))
	item.throw_to(item.position, target, BAG_FLIGHT_TIME)
	_bagged_count += 1
	if _bagged_count == _items.size():
		if _late_pending.is_empty():
			_start_payment()
		else:
			_add_late_items()


## A sacola encheu, mas o cliente "lembrou de mais uma coisa": joga outra leva de itens na mesa.
func _add_late_items() -> void:
	var wave: Array[ItemData] = []
	for i in mini(_customer.late_wave_size, _late_pending.size()):
		wave.append(_late_pending.pop_front())
	customer_adds_items.emit()
	_monitor.set_status("O cliente lembrou de mais coisas...")
	await get_tree().create_timer(LATE_ITEMS_DELAY, false).timeout
	if _state != State.SCANNING:
		return
	_monitor.set_status("Escaneie os itens")
	_spawn_items(wave, _throw_from)


## Todos os itens foram escaneados e estão na sacola: já cobra, no cartão ou no dinheiro.
func _start_payment() -> void:
	if _state != State.SCANNING:
		return
	match _customer.payment_method:
		CustomerData.PaymentMethod.CARD:
			_monitor.set_status("Pagamento: cartão. Clique na maquininha.")
			_card_machine.activate(_customer.card_declined)
			_state = State.AWAITING_CARD
			payment_started.emit()
		CustomerData.PaymentMethod.CASH:
			_begin_cash_payment(_customer.cash_given_cents)


## Começa a montar o troco de um pagamento em dinheiro de `received_cents`.
func _begin_cash_payment(received_cents: int) -> void:
	_paying_cash = true
	_cash_received = received_cents
	_monitor.show_received(received_cents)
	_monitor.set_status("Dinheiro: clique nas notas e moedas da gaveta para montar o troco.")
	_set_cash_enabled(true)
	_state = State.MAKING_CHANGE
	_update_change_assist()
	payment_started.emit()


## O pagamento em dinheiro está em andamento (ou o cartão foi recusado e o cliente trocou para dinheiro).
func is_paying_cash() -> bool:
	return _paying_cash


## Quanto o cliente entregou em dinheiro nesta venda.
func get_received_cents() -> int:
	return _cash_received


## Liga ou desliga a ajuda do troco ("faltam R$ x" no monitor, durante um pagamento em dinheiro).
func set_change_assist(on: bool) -> void:
	_change_assist = on
	_update_change_assist()


func _update_change_assist() -> void:
	if _change_assist and _state == State.MAKING_CHANGE:
		_monitor.show_missing(_cash_received - _customer.get_total_cents() - _change_tray.get_total())
	else:
		_monitor.hide_missing()


## Escreve o valor certo do troco no monitor (só durante um pagamento em dinheiro).
func reveal_change() -> void:
	if _state == State.MAKING_CHANGE:
		_monitor.reveal_change(_cash_received - _customer.get_total_cents())


func _on_card_payment_approved() -> void:
	if _state == State.AWAITING_CARD:
		_finish(true, 0, 0)


## Cartão recusado: o cliente avisa e, depois de um instante, paga em dinheiro.
func _on_card_payment_declined() -> void:
	if _state != State.AWAITING_CARD:
		return
	card_declined.emit()
	_monitor.set_status("Cartão recusado!")
	await get_tree().create_timer(DECLINED_TIME, false).timeout
	if _state != State.AWAITING_CARD:
		return
	_card_machine.reset()
	_begin_cash_payment(_bill_covering(_customer.get_total_cents()))


## A menor nota que cobre `total_cents` (ou a de R$ 100 múltiplas vezes, para compras enormes).
static func _bill_covering(total_cents: int) -> int:
	for bill in Money.BILLS:
		if bill >= total_cents:
			return bill
	var biggest: int = Money.BILLS[Money.BILLS.size() - 1]
	return ceili(float(total_cents) / biggest) * biggest


func _on_change_delivered(given_cents: int) -> void:
	if _state != State.MAKING_CHANGE:
		return
	var expected := _cash_received - _customer.get_total_cents()
	if retry_wrong_change and given_cents != expected:
		change_rejected.emit(given_cents, expected)
		return
	_finish(given_cents == expected, given_cents, expected)


func _finish(correct: bool, given_cents: int, expected_cents: int) -> void:
	_state = State.IDLE
	_update_change_assist()
	_monitor.set_status("Venda concluída")
	_set_cash_enabled(false)
	sale_finished.emit(correct, given_cents, expected_cents)


func _set_cash_enabled(enabled: bool) -> void:
	_cash_drawer.enabled = enabled
	_change_tray.enabled = enabled

class_name InspectionPanel
extends PanelContainer

## Mesa de inspeção: documento do cliente, perguntas e a decisão entre atender e chamar o segurança.
## Só mostra o que o cliente tem; quem julga a decisão é o dia (ver DayData.active_rules).

## O jogador fez uma pergunta; a resposta deve ser dita pelo cliente.
signal question_asked(question: Question)
signal serve_chosen
signal security_called
## O jogador pediu o documento a um cliente que não o entregou.
signal document_requested
## O jogador revistou a bolsa do cliente.
signal bag_searched

var _customer: CustomerData

@onready var _today_label: Label = %TodayLabel
@onready var _document: Control = %Document
@onready var _holder_label: Label = %HolderLabel
@onready var _birth_label: Label = %BirthLabel
@onready var _photo_view: Control = %PhotoView
@onready var _photo_figure: PersonFigure = %PhotoFigure
@onready var _photo_texture: TextureRect = %PhotoTexture
@onready var _no_document_label: Label = %NoDocumentLabel
@onready var _request_button: Button = %RequestButton
@onready var _cart_label: Label = %CartLabel
@onready var _questions: VBoxContainer = %Questions
@onready var _bag_title: Label = %BagTitle
@onready var _bag_label: Label = %BagLabel
@onready var _search_button: Button = %SearchButton
@onready var _serve_button: Button = %ServeButton
@onready var _security_button: Button = %SecurityButton


func _ready() -> void:
	_serve_button.pressed.connect(serve_chosen.emit)
	_security_button.pressed.connect(security_called.emit)
	_request_button.pressed.connect(_on_request_pressed)
	_search_button.pressed.connect(_on_search_pressed)
	hide()


## `search_cost_seconds` > 0 liga o botão "Revistar a bolsa" (e mostra o custo em segundos).
func open(customer: CustomerData, today: String, search_cost_seconds := 0.0) -> void:
	_customer = customer
	_bag_title.visible = search_cost_seconds > 0.0
	_bag_label.visible = search_cost_seconds > 0.0
	_bag_label.text = "Ainda não revistada."
	_search_button.visible = search_cost_seconds > 0.0
	_search_button.disabled = false
	_search_button.text = "Revistar a bolsa  (−%d s)" % roundi(search_cost_seconds)
	_today_label.text = "HOJE: " + today
	_cart_label.text = _cart_text(customer)
	if customer.id_card != null and not customer.hands_over_id:
		_show_missing_document("O cliente não entregou o documento.", true)
	elif customer.id_card == null:
		_show_missing_document("Este cliente não tem documento.", false)
	else:
		_show_document(customer)
	for button in _questions.get_children():
		button.queue_free()
	for question in customer.questions:
		var button := Button.new()
		button.text = "%s  (−%d s)" % [question.prompt, roundi(question.cost_seconds)]
		button.focus_mode = Control.FOCUS_NONE
		button.pressed.connect(_on_question_pressed.bind(question, button))
		_questions.add_child(button)
	show()


func close() -> void:
	hide()


func _show_missing_document(message: String, can_request: bool) -> void:
	_document.hide()
	_no_document_label.text = message
	_no_document_label.show()
	_request_button.visible = can_request


func _show_document(customer: CustomerData) -> void:
	var id_card := customer.id_card
	_document.show()
	_no_document_label.hide()
	_request_button.hide()
	_holder_label.text = id_card.holder_name
	_birth_label.text = id_card.birth_text()
	# A foto mostra o próprio cliente, a menos que o documento seja de outra pessoa.
	var shown := id_card.photo_of if id_card.photo_of else customer
	_photo_texture.texture = shown.portrait
	_photo_texture.visible = shown.portrait != null
	_photo_figure.skin_color = shown.skin_color
	_photo_figure.hair_color = shown.hair_color
	_photo_figure.hair_style = shown.hair_style
	_photo_view.visible = shown.portrait == null


## "2× Cerveja (lata), Maçã": o que o cliente quer comprar, agrupando repetidos.
func _cart_text(customer: CustomerData) -> String:
	return _items_text(customer.items)


func _items_text(items: Array[ItemData]) -> String:
	var counts := {}
	for item in items:
		counts[item.display_name] = counts.get(item.display_name, 0) + 1
	var parts := PackedStringArray()
	for item_name: String in counts:
		parts.append(item_name if counts[item_name] == 1 else "%d× %s" % [counts[item_name], item_name])
	return ", ".join(parts)


func _on_request_pressed() -> void:
	_show_document(_customer)
	document_requested.emit()


## Mostra o que o cliente esconde na bolsa (ou que não há nada).
func _on_search_pressed() -> void:
	_search_button.disabled = true
	if _customer.hidden_items.is_empty():
		_bag_label.text = "Nada escondido."
	else:
		_bag_label.text = "ESCONDIDO: " + _items_text(_customer.hidden_items)
	bag_searched.emit()


## Cada pergunta só pode ser feita uma vez.
func _on_question_pressed(question: Question, button: Button) -> void:
	button.disabled = true
	question_asked.emit(question)

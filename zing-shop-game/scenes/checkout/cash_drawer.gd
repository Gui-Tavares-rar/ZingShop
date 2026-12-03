class_name CashDrawer
extends PanelContainer

## Gaveta do caixa. Um clique numa moeda ou nota põe 1 na mesa de troco. Segurando o clique,
## o scroll ou as setas do teclado põem (ou tiram) mais unidades na hora. Botão direito ou Esc,
## enquanto segura, desfazem o que esse clique pôs na mesa.

signal money_taken(value_cents: int, quantity: int)
## Unidades tiradas da mesa porque o jogador voltou atrás enquanto segurava o clique.
signal money_returned(value_cents: int, quantity: int)

const MAX_QUANTITY := 20
const HOLD_LABEL_OFFSET := Vector2(20.0, -70.0)
const MONEY_TEXT_COLOR := Color("1c1030")

var enabled := false:
	set(value):
		if value != enabled and is_node_ready():
			(_open_sound if value else _close_sound).play()
		enabled = value
		for button in _buttons:
			button.disabled = not value
		if not value:
			_end_hold()

var _buttons: Array[Button] = []
var _held_value := 0
## Unidades que o clique atual já pôs na mesa.
var _held_quantity := 0

@onready var _coins_row: HBoxContainer = %CoinsRow
@onready var _bills_row: HBoxContainer = %BillsRow
@onready var _hold_label: Label = %HoldLabel
@onready var _open_sound: AudioStreamPlayer = %OpenSound
@onready var _close_sound: AudioStreamPlayer = %CloseSound


## Aplica a aparência de moeda ou nota a um botão. Também usado pela mesa de troco.
## Com `textured`, o botão usa a imagem em pixel da moeda ou nota; senão, uma caixa colorida.
static func style_money_button(button: Button, value_cents: int, textured := false) -> void:
	button.focus_mode = Control.FOCUS_NONE
	if textured:
		var kind := "coin" if Money.is_coin(value_cents) else "bill"
		var texture: Texture2D = load("res://assets/money/%s_%d.png" % [kind, value_cents])
		# A moeda gira ao passar o mouse; a nota só clareia.
		var hover_texture := _spinning_texture(value_cents) if kind == "coin" else texture
		button.add_theme_stylebox_override("normal", _texture_style(texture, Color.WHITE))
		button.add_theme_stylebox_override("hover", _texture_style(hover_texture, Color(1.1, 1.1, 1.1)))
		button.add_theme_stylebox_override("pressed", _texture_style(texture, Color(0.8, 0.8, 0.8)))
		button.add_theme_stylebox_override("hover_pressed", _texture_style(texture, Color(0.8, 0.8, 0.8)))
		button.add_theme_stylebox_override("disabled", _texture_style(texture, Color(0.5, 0.5, 0.55)))
	else:
		var normal := StyleBoxFlat.new()
		normal.bg_color = Money.color_of(value_cents)
		normal.border_color = normal.bg_color.darkened(0.45)
		normal.set_border_width_all(2)
		normal.set_corner_radius_all(32 if Money.is_coin(value_cents) else 4)
		normal.set_content_margin_all(4.0)
		var hover := normal.duplicate() as StyleBoxFlat
		hover.bg_color = normal.bg_color.lightened(0.2)
		var pressed := normal.duplicate() as StyleBoxFlat
		pressed.bg_color = normal.bg_color.darkened(0.15)
		var disabled := normal.duplicate() as StyleBoxFlat
		disabled.bg_color = normal.bg_color.darkened(0.5)
		button.add_theme_stylebox_override("normal", normal)
		button.add_theme_stylebox_override("hover", hover)
		button.add_theme_stylebox_override("pressed", pressed)
		button.add_theme_stylebox_override("hover_pressed", pressed)
		button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color_name, MONEY_TEXT_COLOR)
	button.add_theme_color_override("font_disabled_color", Color(MONEY_TEXT_COLOR, 0.5))
	if textured and Money.is_coin(value_cents):
		# Enquanto a moeda gira, o valor some (a dica mostra qual é).
		button.add_theme_color_override("font_hover_color", Color.TRANSPARENT)
		button.add_theme_color_override("font_hover_pressed_color", Color.TRANSPARENT)
	button.add_theme_font_size_override("font_size", 16)


## Rótulo sobre a imagem: a moeda só mostra o valor (cabe nela); a nota não precisa, o valor está desenhado.
static func _drawer_label(value_cents: int) -> String:
	if Money.is_coin(value_cents):
		@warning_ignore("integer_division")
		return "%d,%02d" % [value_cents / 100, value_cents % 100]
	return ""


## Os quadros da moeda girando (arquivo coin_N_spin.png, 8 quadros de 16x16 lado a lado).
## Cada quadro é uma textura própria: um AtlasTexture dentro do AnimatedTexture mostraria a folha toda.
static func _spinning_texture(value_cents: int) -> AnimatedTexture:
	var sheet: Texture2D = load("res://assets/money/coin_%d_spin.png" % value_cents)
	var image := sheet.get_image()
	var frame_size := image.get_height()
	var frames := int(image.get_width() / frame_size)
	var animated := AnimatedTexture.new()
	animated.frames = frames
	for i in frames:
		animated.set_frame_texture(i, ImageTexture.create_from_image(image.get_region(Rect2i(i * frame_size, 0, frame_size, frame_size))))
		animated.set_frame_duration(i, 0.09)
	return animated


static func _texture_style(texture: Texture2D, tint: Color) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.modulate_color = tint
	return style


func _ready() -> void:
	for value in Money.COINS:
		_coins_row.add_child(_make_button(value))
	for value in Money.BILLS:
		_bills_row.add_child(_make_button(value))
	enabled = false


func _input(event: InputEvent) -> void:
	if _held_value == 0:
		return
	if event is InputEventMouseMotion:
		_hold_label.global_position = get_global_mouse_position() + HOLD_LABEL_OFFSET
		return
	var mouse_button := event as InputEventMouseButton
	if mouse_button:
		if mouse_button.button_index == MOUSE_BUTTON_LEFT and not mouse_button.pressed:
			_end_hold()
			return
		if not mouse_button.pressed:
			return
		match mouse_button.button_index:
			MOUSE_BUTTON_WHEEL_UP:
				_change_quantity(1)
			MOUSE_BUTTON_WHEEL_DOWN:
				_change_quantity(-1)
			MOUSE_BUTTON_RIGHT:
				_undo_hold()
			_:
				return
		get_viewport().set_input_as_handled()
		return
	var key := event as InputEventKey
	if key and key.pressed:
		match key.keycode:
			KEY_UP, KEY_RIGHT:
				_change_quantity(1)
			KEY_DOWN, KEY_LEFT:
				_change_quantity(-1)
			KEY_ESCAPE:
				_undo_hold()
			_:
				return
		get_viewport().set_input_as_handled()


func _make_button(value_cents: int) -> Button:
	var button := Button.new()
	# A nota já traz o valor desenhado; a moeda mostra o valor por cima.
	button.text = _drawer_label(value_cents)
	button.custom_minimum_size = Vector2(48.0, 48.0) if Money.is_coin(value_cents) else Vector2(69.0, 30.0)
	button.tooltip_text = "%s: clique para pôr 1 na mesa de troco. Segure e use o scroll para pôr mais." % Money.format_short(value_cents)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	style_money_button(button, value_cents, true)
	button.button_down.connect(_start_hold.bind(value_cents))
	_buttons.append(button)
	return button


## O clique começa: já põe 1 unidade na mesa e fica "segurando" para o scroll pôr mais.
func _start_hold(value_cents: int) -> void:
	if not enabled:
		return
	_held_value = value_cents
	_held_quantity = 1
	money_taken.emit(_held_value, 1)
	_update_hold_label()
	_hold_label.global_position = get_global_mouse_position() + HOLD_LABEL_OFFSET
	_hold_label.show()


## Põe ou tira unidades da mesa enquanto o clique está segurado (de 0 até MAX_QUANTITY).
func _change_quantity(delta: int) -> void:
	var new_quantity := clampi(_held_quantity + delta, 0, MAX_QUANTITY)
	var difference := new_quantity - _held_quantity
	if difference > 0:
		money_taken.emit(_held_value, difference)
	elif difference < 0:
		money_returned.emit(_held_value, -difference)
	_held_quantity = new_quantity
	_update_hold_label()


## Botão direito ou Esc: devolve o que este clique pôs na mesa.
func _undo_hold() -> void:
	if _held_quantity > 0:
		money_returned.emit(_held_value, _held_quantity)
	_end_hold()


## Soltou o clique (ou a gaveta foi desligada): o que está na mesa fica lá.
func _end_hold() -> void:
	_held_value = 0
	_held_quantity = 0
	if _hold_label:
		_hold_label.hide()


func _update_hold_label() -> void:
	_hold_label.text = "%d × %s = %s\nscroll/setas: mais ou menos" % [_held_quantity, Money.format_short(_held_value),
		Money.format(_held_value * _held_quantity)]

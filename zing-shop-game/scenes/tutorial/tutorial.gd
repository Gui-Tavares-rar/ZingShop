class_name Tutorial
extends Control

## Treinamento guiado do Prólogo: curto e jogado. O chefe pede uma ação por vez, destacando a parte
## da tela, e só segue quando o jogador faz o que foi pedido. O botão "Pular treino" encerra tudo.
##
## O roteiro inteiro está em _run(), na ordem em que acontece. Há dois tipos de passo:
## - _explain(): o chefe fala e espera o botão "Continuar". O resto da tela fica bloqueado.
## - _instruct(): o chefe pede uma ação e a tela fica livre; quem chama espera o sinal dessa ação.
##
## Os clientes do Prólogo ficam em data/customers/prologo_*.tres, na ordem de data/days/prologue.tres.
## Se trocar os clientes, confira se o roteiro ainda bate com eles (pagamento, documento, problemas).

const DIM_EXPLAIN := Color(0.0, 0.0, 0.0, 0.55)
const DIM_INSTRUCT := Color(0.0, 0.0, 0.0, 0.3)
const FRAME_COLOR := Color("ff6fa8")
const FRAME_MARGIN := 6.0
const FRAME_WIDTH := 3.0
## Tempo para o cliente terminar uma fala antes do próximo passo.
const SPEECH_WAIT := 1.6

## O jogador apertou "Pular treino". A cena do dia leva direto ao primeiro dia.
signal skipped

var _main: Control
var _day: DayData
## O Main só chama o próximo cliente quando isto está ligado (ver wants_customer).
var _customer_allowed := false
var _finished := false
## Partes da tela destacadas no passo atual.
var _targets: Array[Control] = []
var _dim_color := Color.TRANSPARENT
var _pulse := 0.0

# Partes do jogo que o roteiro aponta. Preenchidas em begin().
var _inspection: InspectionPanel
var _checkout: Checkout
var _customer_view: CustomerView
var _hud: Hud
var _bathroom: Bathroom

@onready var _blocker: Control = %Blocker
@onready var _coach: PanelContainer = %Coach
@onready var _coach_text: RichTextLabel = %CoachText
@onready var _continue_button: Button = %ContinueButton
@onready var _skip_button: Button = %SkipButton


func _ready() -> void:
	_blocker.hide()
	_coach.hide()
	_skip_button.pressed.connect(skipped.emit)


## Começa o treinamento. `main` é a cena do dia (scenes/main.tscn).
func begin(main: Control, day: DayData) -> void:
	_main = main
	_day = day
	_inspection = main.get_node("%InspectionPanel")
	_checkout = main.get_node("%Checkout")
	_customer_view = main.get_node("%CustomerView")
	_hud = main.get_node("%HUD")
	_bathroom = main.get_node("%Bathroom")
	_checkout.change_rejected.connect(_on_change_rejected)
	_run()


## O Main pergunta isto antes de chamar o próximo cliente da fila.
func wants_customer() -> bool:
	return _customer_allowed


## O roteiro acabou e o dia pode terminar.
func is_finished() -> bool:
	return _finished


func _process(delta: float) -> void:
	if _targets.is_empty() and _dim_color.a == 0.0:
		return
	_pulse += delta
	queue_redraw()


## Escurece a tela fora das partes destacadas e desenha uma moldura piscando em cada uma.
func _draw() -> void:
	var visible_targets := _targets.filter(func(t: Control) -> bool: return is_instance_valid(t) and t.is_visible_in_tree())
	if _dim_color.a > 0.0:
		var hole := Rect2()
		for target: Control in visible_targets:
			var rect := _local_rect(target)
			hole = rect if hole.has_area() == false else hole.merge(rect)
		_draw_dim_around(hole)
	var alpha := 0.6 + 0.4 * sin(_pulse * 6.0)
	for target: Control in visible_targets:
		draw_rect(_local_rect(target), Color(FRAME_COLOR, alpha), false, FRAME_WIDTH)


func _draw_dim_around(hole: Rect2) -> void:
	var screen := Rect2(Vector2.ZERO, size)
	if not hole.has_area():
		draw_rect(screen, _dim_color)
		return
	hole = hole.intersection(screen)
	draw_rect(Rect2(0.0, 0.0, size.x, hole.position.y), _dim_color)
	draw_rect(Rect2(0.0, hole.end.y, size.x, size.y - hole.end.y), _dim_color)
	draw_rect(Rect2(0.0, hole.position.y, hole.position.x, hole.size.y), _dim_color)
	draw_rect(Rect2(hole.end.x, hole.position.y, size.x - hole.end.x, hole.size.y), _dim_color)


func _local_rect(target: Control) -> Rect2:
	var rect := target.get_global_rect()
	rect.position -= global_position
	return rect.grow(FRAME_MARGIN)


# --- Roteiro ---------------------------------------------------------------------------------

func _run() -> void:
	await _explain("Bem-vindo ao [b]Zing Shop[/b]! Hoje é treino: ninguém vai embora e nada sai do seu salário.", [_hud])
	await _teach_card_sale()
	await _teach_cash_sale()
	await _teach_bathroom()
	await _explain("Pronto, você está contratado! Junte [b]%s[/b] até o fim da semana.\n\n[b]P[/b] pausa o jogo e [b]M[/b] volta ao menu." % Money.format(_day.week_goal()))
	_hide_coach()
	_finished = true


## Cliente 1 (Dona Cida): paga no cartão. Ensina o scanner e a maquininha.
func _teach_card_sale() -> void:
	await _call_customer()
	_instruct("[b]Arraste[/b] cada item até o [b]scanner[/b] e solte na [b]sacola[/b].",
		[_part(_checkout, "ItemLandingArea"), _part(_checkout, "Scanner"), _part(_checkout, "Bag")])
	await _checkout.payment_started
	_instruct("Ela paga no cartão: clique na [b]maquininha[/b].", [_part(_checkout, "CardMachine")])
	await _checkout.sale_finished
	await _explain("Venda feita! Sua [b]comissão[/b] aparece aqui.", [_part(_hud, "EarningsLabel")])


## Cliente 2 (Seu Valdir): paga em dinheiro. Ensina a montar o troco.
func _teach_cash_sale() -> void:
	var customer := await _call_customer()
	_instruct("Escaneie os itens e solte na sacola.",
		[_part(_checkout, "ItemLandingArea"), _part(_checkout, "Scanner"), _part(_checkout, "Bag")])
	await _checkout.payment_started
	var change := customer.cash_given_cents - customer.get_total_cents()
	await _explain("Dinheiro! Troco = recebido − total = [b]%s[/b]." % Money.format(change), [_part(_checkout, "Monitor")])
	_instruct("[b]Clique[/b] nas notas e moedas até dar o troco. Depois, [b]Entregar troco[/b].\n\nPara várias de uma vez, segure o clique e use o [b]scroll[/b].",
		[_part(_checkout, "CashDrawer"), _part(_checkout, "ChangeTray")])
	await _checkout.sale_finished


## Medidor do banheiro e o minigame da mangueira.
func _teach_bathroom() -> void:
	await _wait(SPEECH_WAIT)
	await _explain("Cada erro enche o medidor do [b]banheiro[/b]. Quando lota, você vai lavar.", [_part(_hud, "BathroomMeter")])
	_instruct("[b]Segure[/b] o botão do mouse e passe a mangueira na sujeira.")
	_main.start_bathroom_drill()
	await _bathroom.cleaned


# --- Passos ----------------------------------------------------------------------------------

## Libera a entrada do próximo cliente da fila e espera ele chegar ao caixa.
func _call_customer() -> CustomerData:
	_hide_coach()
	_customer_allowed = true
	var customer: CustomerData = await _main.customer_called
	_customer_allowed = false
	await _wait(SPEECH_WAIT)
	return customer


## O chefe fala e espera o jogador clicar em "Continuar". O resto da tela fica bloqueado.
func _explain(text: String, targets: Array[Control] = []) -> void:
	_show_coach(text, targets, true)
	await _continue_button.pressed
	_hide_coach()


## O chefe pede uma ação. A tela fica livre para o jogador fazer o que foi pedido.
func _instruct(text: String, targets: Array[Control] = []) -> void:
	_show_coach(text, targets, false)


func _show_coach(text: String, targets: Array[Control], wait_for_button: bool) -> void:
	_coach_text.text = text
	_continue_button.visible = wait_for_button
	_blocker.visible = wait_for_button
	_targets = targets
	_dim_color = DIM_EXPLAIN if wait_for_button else (DIM_INSTRUCT if not targets.is_empty() else Color.TRANSPARENT)
	_coach.show()
	# O painel cresce com o texto; reset_size() faz ele encolher de novo em falas curtas.
	_coach.reset_size()
	if wait_for_button:
		_continue_button.grab_focus()
	queue_redraw()


func _hide_coach() -> void:
	_coach.hide()
	_blocker.hide()
	_targets = []
	_dim_color = Color.TRANSPARENT
	queue_redraw()


## Pausa entre passos, com a tela bloqueada: assim o jogador não faz a próxima ação antes de o
## roteiro estar esperando por ela.
func _wait(seconds: float) -> void:
	_hide_coach()
	_blocker.show()
	await get_tree().create_timer(seconds, false).timeout
	_blocker.hide()


## Troco errado no treino: o checkout não fecha a venda e o chefe explica.
func _on_change_rejected(given_cents: int, expected_cents: int) -> void:
	var difference := "faltam" if given_cents < expected_cents else "sobram"
	_instruct("Você pôs [b]%s[/b], mas o troco é [b]%s[/b]: %s %s.\n\nClique numa pilha para devolver uma, ou em [b]Recolher tudo[/b]. Depois [b]Entregar troco[/b] de novo." % [
			Money.format(given_cents), Money.format(expected_cents), difference, Money.format(absi(expected_cents - given_cents))],
		[_part(_checkout, "CashDrawer"), _part(_checkout, "ChangeTray")])


## Um nó com nome único (%) dentro da cena `scene`, por exemplo o botão Atender da inspeção.
func _part(scene: Node, unique_name: String) -> Control:
	return scene.get_node("%" + unique_name)

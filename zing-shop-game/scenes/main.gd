extends Control

## Controla um dia de expediente: chama os clientes da fila, acompanha a paciência de quem
## está no caixa e aplica as broncas do chefe. A venda em si fica com o Checkout e a
## conversa com o cliente, com o InspectionPanel. No dia de tutorial (DayData.tutorial), o nó Tutorial
## decide quando cada cliente entra e o que o jogador aprende com ele.

## Um cliente foi chamado ao caixa (já aparece no balcão e na inspeção).
signal customer_called(customer: CustomerData)
## O jogador decidiu na inspeção. `correct` diz se era a decisão certa. No treinamento, uma decisão
## errada não vale: a inspeção continua aberta para o jogador tentar de novo.
signal decision_judged(correct: bool)

enum State { NO_CUSTOMER, INSPECTING, SERVING, CUSTOMER_LEAVING, DAY_OVER }

const MENU_SCENE := "res://scenes/menu/main_menu.tscn"
const CUSTOMER_EXIT_DELAY := 1.8
const BATHROOM_METER_MAX := 100.0
## Fração da paciência em que cada pressa começa a reclamar: o apressado cedo, o calmo só no fim.
const NERVOUS_RATIO := {
	CustomerData.Haste.APRESSADO: 0.6,
	CustomerData.Haste.NORMAL: 0.35,
	CustomerData.Haste.CALMO: 0.2,
}

@export var day: DayData
## Falas fixas do chefe e dos clientes (data/dialogues.tres).
@export var dialogues: DialogueData = preload("res://data/dialogues.tres")

var _state := State.NO_CUSTOMER
var _queue: CustomerQueue
var _results := DayResults.new()
var _current: CustomerData
var _patience_left := 0.0
var _patience_total := 1.0
## O cliente do caixa já reclamou da demora (uma vez só, no ponto de cada pressa).
var _complained := false
## Segundos extras de paciência para o próximo cliente (bônus de quem foi atendido depressa).
var _bonus_seconds := 0.0
## Erro de decisão ao atender (aviso e motivo), cobrado só quando o atendimento termina.
var _pending_mistake := {}
var _bathroom_meter := 0.0
## O assunto de hoje, vindo da edição do jornal (ChatTopic). Null se o dia não tiver jornal ou assunto.
var _topic: ChatTopic

@onready var _hud: Hud = %HUD
@onready var _queue_view: QueueView = %QueueRow
@onready var _customer_view: CustomerView = %CustomerView
@onready var _checkout: Checkout = %Checkout
@onready var _inspection: InspectionPanel = %InspectionPanel
@onready var _bathroom: Bathroom = %Bathroom
@onready var _bathroom_intro: BathroomIntro = %BathroomIntro
@onready var _boss: BossToast = %BossToast
@onready var _day_summary: DaySummary = %DaySummary
@onready var _day_title: DayTitle = %DayTitle
@onready var _news_card: NewsCard = %NewsCard
@onready var _end_screen: EndScreen = %EndScreen
@onready var _pause_menu: PauseMenu = %PauseMenu
@onready var _bell_sound: AudioStreamPlayer = %BellSound
@onready var _alarm_sound: AudioStreamPlayer = %AlarmSound
@onready var _tutorial: Tutorial = %Tutorial


func _ready() -> void:
	day = GameSession.start(day)
	_queue = CustomerQueue.new(day.arrivals)
	_queue.changed.connect(func() -> void: _queue_view.show_customers(_queue.waiting))
	_inspection.question_asked.connect(_on_question_asked)
	_inspection.chat_asked.connect(_on_chat_chosen)
	_inspection.serve_chosen.connect(_on_serve_chosen)
	_inspection.security_called.connect(_on_security_called)
	_inspection.document_requested.connect(_on_document_requested)
	_inspection.bag_searched.connect(_on_bag_searched)
	_checkout.card_declined.connect(_on_card_declined)
	_checkout.customer_adds_items.connect(_on_customer_adds_items)
	_checkout.payment_started.connect(_on_payment_started)
	_checkout.sale_finished.connect(_on_sale_finished)
	_bathroom.cleaned.connect(_on_bathroom_cleaned)
	_bathroom_intro.confirmed.connect(_bathroom.start)
	_day_summary.continue_pressed.connect(_on_next_day_pressed)
	_end_screen.menu_requested.connect(_leave_to_menu)
	_pause_menu.leave_requested.connect(_leave_to_menu)
	_pause_menu.change_assist_toggled.connect(_on_change_assist_toggled)
	_checkout.set_change_assist(GameSession.is_change_assist_on())
	Music.play(day.music)
	_bathroom.hide()
	_day_summary.hide()
	_refresh_hud()
	if day.tutorial:
		_checkout.retry_wrong_change = true
		_boss.hide()
		_tutorial.skipped.connect(_skip_tutorial)
		_tutorial.begin(self, day)
	else:
		_tutorial.queue_free()
		_tutorial = null
		_day_title.finished.connect(_show_news)
		_news_card.confirmed.connect(_announce_day)
		_day_title.present(day.display_title(), day.today_text())


## Depois do cartão do dia vem o jornal da manhã (se o dia tiver um); sem jornal, o chefe já fala.
func _show_news() -> void:
	var edition := day.pick_news()
	if edition == null:
		_announce_day()
	else:
		_topic = edition.chat
		_news_card.present(edition, day.date_year, day.date_month, day.date_day)


## Depois do cartão do dia e do jornal, o chefe abre o expediente.
func _announce_day() -> void:
	if day.boss_intro.is_empty():
		_boss_says(dialogues.boss_day_start, {"day": day.display_title()})
	else:
		_boss.say(day.boss_intro)


func _process(delta: float) -> void:
	# Os cartões do dia e da faxina e o jornal são avisos na tela: a fila e a paciência dos clientes esperam.
	if _state == State.DAY_OVER or _bathroom_intro.visible or _day_title.visible or _news_card.visible:
		return
	_queue.advance(delta)
	match _state:
		State.NO_CUSTOMER:
			if _queue.has_waiting() and _may_call_customer():
				_call_next_customer()
			elif _queue.is_finished() and not _bathroom.visible and _may_end_day():
				_end_day()
		State.INSPECTING, State.SERVING:
			if not day.tutorial:
				_drain_patience(delta)


## No tutorial, o próximo cliente só entra quando o Tutorial pede.
func _may_call_customer() -> bool:
	return _tutorial == null or _tutorial.wants_customer()


func _may_end_day() -> bool:
	return _tutorial == null or _tutorial.is_finished()


func _drain_patience(delta: float) -> void:
	var rate := day.bathroom_patience_multiplier if _bathroom.visible else 1.0
	_patience_left = maxf(_patience_left - delta * rate, 0.0)
	var ratio := _patience_left / _patience_total
	_customer_view.set_patience(ratio)
	_bathroom.set_customer_patience(ratio)
	_complain_if_impatient(ratio)
	if _patience_left <= 0.0:
		_customer_gives_up()


## Quando a paciência baixa do ponto da pressa do cliente, ele fica nervoso e reclama (uma vez).
func _complain_if_impatient(ratio: float) -> void:
	if _complained or ratio > NERVOUS_RATIO[_current.haste]:
		return
	_complained = true
	_customer_view.set_mood(PersonFigure.Mood.ANGRY)
	match _current.haste:
		CustomerData.Haste.APRESSADO:
			_customer_says(dialogues.customer_nervous_hurried)
		CustomerData.Haste.CALMO:
			_customer_says(dialogues.customer_nervous_calm)
		_:
			_customer_says(dialogues.customer_nervous_normal)


func _call_next_customer() -> void:
	_current = _queue.next()
	_bell_sound.play()
	_patience_total = day.patience_for(_current) + _bonus_seconds
	_patience_left = _patience_total
	_complained = false
	_customer_view.present(_current)
	_customer_view.set_patience(1.0)
	var opener := _topic.opener_for(_current) if _topic != null else ""
	_customer_view.say(opener if not opener.is_empty() else _current.pick_greeting())
	if _bonus_seconds > 0.0:
		_customer_view.show_bonus_time(_bonus_seconds)
		_bonus_seconds = 0.0
	if day.inspection_enabled:
		_inspection.open(_current, day.today_text(), day.search_cost_seconds if day.search_enabled else 0.0,
				_chats_for(_current))
		_state = State.INSPECTING
	else:
		_start_serving()
	customer_called.emit(_current)


func _start_serving() -> void:
	_checkout.serve(_current, _customer_view.get_hands_global_position())
	_state = State.SERVING


## As conversas que o cliente abre, na ordem em que entram no painel (cabem poucas, ver InspectionPanel.MAX_OPTIONS):
## primeiro o assunto do dia (se o jornal trouxe um), depois as da saudação dele. Quem já chega falando do
## assunto do dia não usou a saudação, então as conversas dela ficam de fora.
func _chats_for(customer: CustomerData) -> Array[Chat]:
	var chats: Array[Chat] = []
	if day.tutorial:
		return chats
	if _topic != null:
		var topic_chat := _topic.chat_for(customer)
		if topic_chat != null:
			chats.append(topic_chat)
	if _topic == null or _topic.opener_for(customer).is_empty():
		chats.append_array(customer.chats)
	return chats


## O cliente responde e reage: o desagradado fica bravo e perde paciência, o agradado sorri e pode dar gorjeta.
func _on_chat_chosen(chat: Chat) -> void:
	_customer_view.say(chat.answer)
	_patience_left = maxf(_patience_left - chat.cost_seconds, 0.0)
	match chat.reaction:
		Chat.Reaction.ANNOYED:
			_customer_view.set_mood(PersonFigure.Mood.ANGRY)
		Chat.Reaction.PLEASED:
			if not _current.shows_nervousness():
				_customer_view.set_mood(PersonFigure.Mood.HAPPY)
			if chat.tip_cents > 0:
				_results.add_tip(chat.tip_cents)
				_hud.show_bonus(chat.tip_cents)


## A resposta custa paciência; pergunta fútil ainda irrita o cliente.
func _on_question_asked(question: Question) -> void:
	_customer_view.say(question.answer)
	if day.tutorial:
		return
	_patience_left = maxf(_patience_left - question.cost_seconds, 0.0)
	if question.annoying:
		_customer_view.set_mood(PersonFigure.Mood.ANGRY)


## Revistar a bolsa custa paciência; o cliente reage conforme tinha algo escondido ou não.
func _on_bag_searched() -> void:
	if not day.tutorial:
		_patience_left = maxf(_patience_left - day.search_cost_seconds, 0.0)
	if _current.hidden_items.is_empty():
		_customer_view.set_mood(PersonFigure.Mood.ANGRY)
		_customer_says(dialogues.customer_searched_innocent)
	else:
		_customer_says(dialogues.customer_searched_caught)


func _on_document_requested() -> void:
	_customer_says(dialogues.customer_hands_id)


## O jogador decidiu atender. Se o cliente tinha um problema que o dia manda barrar, o erro
## fica anotado e o chefe cobra quando o atendimento terminar.
func _on_serve_chosen() -> void:
	if _state != State.INSPECTING:
		return
	var correct := not day.should_bar(_current)
	if day.tutorial and not correct:
		decision_judged.emit(false)
		return
	_inspection.close()
	if not day.tutorial:
		GameSession.record_story(_current.story_id, true)
	_start_serving()
	if not correct:
		_pending_mistake = {
			"message": dialogues.pick(dialogues.boss_served_should_bar, {"penalty": Money.format(day.wrong_decision_penalty_cents)}),
			"reason": "Atendeu quem devia barrar",
		}
	decision_judged.emit(correct)


## O jogador chamou o segurança. Se o cliente não tinha problema nenhum, o chefe cobra.
func _on_security_called() -> void:
	if _state != State.INSPECTING:
		return
	var correct := day.should_bar(_current)
	if day.tutorial and not correct:
		decision_judged.emit(false)
		return
	_inspection.close()
	if not day.tutorial:
		GameSession.record_story(_current.story_id, false)
	_results.add_removed_customer()
	_customer_view.set_mood(PersonFigure.Mood.ANGRY)
	_customer_says(_current.removed_lines if not _current.removed_lines.is_empty() else dialogues.customer_removed)
	if correct:
		_boss_says(_current.praise_lines if not _current.praise_lines.is_empty() else dialogues.boss_praise_barred, {}, BossToast.Kind.PRAISE)
	else:
		_wrong_decision(dialogues.pick(dialogues.boss_barred_wrongly, {"penalty": Money.format(day.wrong_decision_penalty_cents)}),
			"Barrou quem estava certo")
	_dismiss_customer_later()
	decision_judged.emit(correct)


func _wrong_decision(message: String, reason: String) -> void:
	var report := _book_wrong_decision(message, reason)
	_reprimand(report, day.wrong_decision_bathroom, reason)


## Desconta o erro de decisão do dia e devolve o recado do chefe.
func _book_wrong_decision(message: String, reason: String) -> String:
	_add_penalty(day.wrong_decision_penalty_cents, reason)
	return message


## Desconta do dia e mostra o "-R$ X" no HUD.
func _add_penalty(cents: int, reason: String) -> void:
	_results.add_penalty(cents, reason)
	if cents > 0:
		_hud.show_penalty(cents)


## O atendimento terminou: cobra o erro de decisão anotado (se houve) junto com o recado dado.
## Um só recado do chefe e um só aumento do medidor, mesmo com mais de um erro.
func _settle_service(message: String, bathroom_amount: float, reason: String = "") -> void:
	if not _pending_mistake.is_empty():
		var report := _book_wrong_decision(_pending_mistake["message"], _pending_mistake["reason"])
		message = report if message.is_empty() else report + "\n" + message
		reason = _pending_mistake["reason"] if reason.is_empty() else _pending_mistake["reason"] + " e " + reason.to_lower()
		bathroom_amount += day.wrong_decision_bathroom
		_pending_mistake = {}
	if not message.is_empty():
		_reprimand(message, bathroom_amount, reason)


func _on_payment_started() -> void:
	if not _checkout.is_paying_cash():
		_customer_says(dialogues.customer_pays_card)
		return
	_customer_says(dialogues.customer_pays_cash, {"cash": Money.format(_checkout.get_received_cents())})
	if day.show_change_amount:
		_checkout.reveal_change()
	else:
		_offer_change_hint()


## Tecla T: liga ou desliga a ajuda do troco.
func _on_change_assist_toggled(on: bool) -> void:
	_checkout.set_change_assist(on)
	if not _pause_menu.visible:
		_hud.show_notice("Ajuda do troco: " + ("ligada" if on else "desligada"))


## O cliente lembrou de mais coisas e vai jogar outra leva na mesa.
func _on_customer_adds_items() -> void:
	_customer_says(dialogues.customer_adds_more)


## O cartão foi recusado: o cliente reclama e troca para dinheiro (o Checkout cuida do resto).
func _on_card_declined() -> void:
	_customer_view.set_mood(PersonFigure.Mood.ANGRY)
	_customer_says(dialogues.customer_card_declined)


## Depois de erros seguidos de troco, mostra o valor no monitor e o chefe explica a conta.
func _offer_change_hint() -> void:
	if day.tutorial or not GameSession.take_change_hint():
		return
	_checkout.reveal_change()
	var received := _checkout.get_received_cents()
	var change := received - _current.get_total_cents()
	_boss_says(dialogues.boss_change_hint, {
		"change": Money.format(change),
		"received": Money.format(received),
		"total": Money.format(_current.get_total_cents()),
	})


## Gorjeta de quem é apressado, foi atendido certo e ainda tinha paciência sobrando.
func _tip_for_current(correct: bool) -> int:
	if day.tutorial or not correct or _current.haste != CustomerData.Haste.APRESSADO:
		return 0
	return day.hurried_tip_cents if _patience_left / _patience_total >= day.tip_patience_ratio else 0


func _on_sale_finished(correct: bool, given_cents: int, expected_cents: int) -> void:
	var paid_cash := _checkout.is_paying_cash()
	if paid_cash and not day.tutorial:
		GameSession.register_cash_change(correct)
	_results.add_sale(_current.get_total_cents(), day.commission_rate)
	var tip := _tip_for_current(correct)
	_customer_view.set_mood(PersonFigure.Mood.HAPPY if correct else PersonFigure.Mood.ANGRY)
	if not paid_cash:
		_customer_says(dialogues.customer_thanks_card)
	elif correct:
		_customer_says(dialogues.customer_thanks_cash)
	else:
		_customer_says(dialogues.customer_change_short if given_cents < expected_cents else dialogues.customer_change_wrong)
	if correct and not day.tutorial and day.fast_service_ratio > 0.0 and day.fast_service_bonus_seconds > 0.0 \
			and _patience_left / _patience_total >= day.fast_service_ratio:
		_bonus_seconds = day.fast_service_bonus_seconds
	if tip > 0:
		_results.add_tip(tip)
		_hud.show_bonus(tip)
		_customer_says(dialogues.customer_tip, {"tip": Money.format(tip)})
	_dismiss_customer_later()
	if correct:
		_settle_service("", 0.0)
	else:
		_add_penalty(day.wrong_change_penalty_cents, "Troco errado")
		var shortfall := "faltaram %s" if given_cents < expected_cents else "sobraram %s"
		_settle_service(dialogues.pick(dialogues.boss_wrong_change, {
			"expected": Money.format(expected_cents),
			"given": Money.format(given_cents),
			"difference": shortfall % Money.format(absi(expected_cents - given_cents)),
			"penalty": Money.format(day.wrong_change_penalty_cents),
		}), day.wrong_change_bathroom, "Troco errado")


func _customer_gives_up() -> void:
	_results.add_lost_customer()
	_customer_view.set_mood(PersonFigure.Mood.ANGRY)
	_customer_says(dialogues.customer_gives_up)
	_inspection.close()
	_checkout.abandon()
	_settle_service(dialogues.pick(dialogues.boss_customer_left), day.timeout_bathroom, "Cliente foi embora sem pagar")
	_dismiss_customer_later()


func _dismiss_customer_later() -> void:
	_state = State.CUSTOMER_LEAVING
	_refresh_hud()
	get_tree().create_timer(CUSTOMER_EXIT_DELAY, false).timeout.connect(_dismiss_customer)


func _dismiss_customer() -> void:
	_checkout.clear()
	_customer_view.leave()
	_bathroom.set_customer_patience(-1.0)
	_current = null
	_state = State.NO_CUSTOMER


## Bronca do chefe. Enche o medidor do banheiro e, se lotar, manda o jogador lavar.
## `reason` é o erro, mostrado no cartão da faxina.
func _reprimand(message: String, bathroom_amount: float, reason: String = "") -> void:
	_bathroom_meter = minf(_bathroom_meter + bathroom_amount, BATHROOM_METER_MAX)
	if _bathroom_meter >= BATHROOM_METER_MAX and not _bathroom.visible and not _bathroom_intro.visible:
		message += "\n" + dialogues.pick(dialogues.boss_bathroom_start)
		_bathroom.set_customer_patience(-1.0)
		_show_bathroom_intro(reason)
	_alarm_sound.play()
	message = message.strip_edges()
	if not message.is_empty():
		_boss.say(message, BossToast.Kind.REPRIMAND)
	_refresh_hud()


## Mostra o cartão "Hora da faxina!". A explicação completa só aparece na primeira vez.
func _show_bathroom_intro(reason: String) -> void:
	var lines := dialogues.bathroom_intro_short if GameSession.bathroom_intro_seen else dialogues.bathroom_intro_full
	GameSession.bathroom_intro_seen = true
	_bathroom_intro.present(reason, dialogues.pick(lines))


func _customer_says(lines: Array[String], values: Dictionary = {}) -> void:
	var text := dialogues.pick(lines, values)
	if not text.is_empty():
		_customer_view.say(text)


## No tutorial quem fala é o Tutorial, então os recados soltos do chefe ficam de fora.
func _boss_says(lines: Array[String], values: Dictionary = {}, kind := BossToast.Kind.INFO) -> void:
	if day.tutorial:
		return
	var text := dialogues.pick(lines, values)
	if not text.is_empty():
		_boss.say(text, kind)


## Treino do banheiro no tutorial: suja o banheiro sem ninguém ter errado.
func start_bathroom_drill() -> void:
	_bathroom.set_customer_patience(-1.0)
	_bathroom.start()


func _on_bathroom_cleaned() -> void:
	_bathroom_meter = 0.0
	_refresh_hud()
	_boss_says(dialogues.boss_bathroom_done)


func _end_day() -> void:
	_state = State.DAY_OVER
	var button_text := "Próximo dia" if day.next_day else "Ver resultado"
	var lines := _results.summary_lines(day.customer_count())
	if day.tutorial:
		GameSession.mark_tutorial_done()
		lines.append("O Tutorial é treino: o ganho não conta para a meta.")
		if day.next_day:
			button_text = "Começar o " + day.next_day.display_title()
	else:
		lines.append("Na semana: %s de %s" % [Money.format(_week_cents()), Money.format(day.week_goal())])
	_day_summary.present("Fim do " + day.display_title(), lines, button_text)


func _on_next_day_pressed() -> void:
	if day.next_day:
		GameSession.finish(day, 0 if day.tutorial else _results.earnings_cents())
		get_tree().reload_current_scene()
	else:
		_day_summary.hide()
		_end_screen.present(_week_cents() >= day.week_goal())


## "Pular treino": conta o tutorial como feito e vai direto para o dia seguinte.
func _skip_tutorial() -> void:
	GameSession.mark_tutorial_done()
	GameSession.finish(day, 0)
	get_tree().reload_current_scene()


func _leave_to_menu() -> void:
	GameSession.reset()
	get_tree().paused = false
	get_tree().change_scene_to_file(MENU_SCENE)


## Dinheiro da semana até agora: dias anteriores mais o dia em andamento (o tutorial não conta).
func _week_cents() -> int:
	if day.tutorial:
		return GameSession.banked_cents
	return GameSession.banked_cents + _results.earnings_cents()


func _refresh_hud() -> void:
	_hud.refresh(day.display_title(), _results.served, day.customer_count(), _results.earnings_cents(),
		_week_cents(), day.week_goal(), _bathroom_meter)

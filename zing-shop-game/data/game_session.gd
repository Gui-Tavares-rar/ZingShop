class_name GameSession
extends RefCounted

## Guarda em que dia da semana o jogador está, para a cena do dia poder ser recarregada.
## Também lembra, entre uma vez e outra que o jogo é aberto, se o tutorial já foi concluído.

const SAVE_PATH := "user://progresso.cfg"
const SAVE_SECTION := "progresso"
const SAVE_TUTORIAL_KEY := "tutorial_concluido"
## Nome antigo da chave (quando o tutorial se chamava Prólogo): quem já tinha concluído continua valendo.
const SAVE_OLD_TUTORIAL_KEY := "prologo_concluido"
const SAVE_OPTIONS_SECTION := "opcoes"
const SAVE_CHANGE_ASSIST_KEY := "ajuda_troco"
## Erros de troco seguidos que ativam a dica.
const WRONG_CHANGE_BEFORE_HINT := 3

static var _current_day: DayData
## Dinheiro ganho nos dias já terminados desta semana.
static var banked_cents := 0
## O próximo jogo começa direto no dia depois do tutorial. O menu liga isso antes de começar.
static var skip_tutorial := false
## O jogador já viu a explicação completa do cartão da faxina nesta partida.
static var bathroom_intro_seen := false
## Quantos erros de troco em dinheiro seguidos o jogador tem. Atravessa os dias da semana.
static var consecutive_wrong_change := 0
## Depois de WRONG_CHANGE_BEFORE_HINT erros seguidos, o próximo troco em dinheiro vem com dica.
static var change_hint_pending := false
## O que o jogador decidiu sobre clientes marcados (CustomerData.story_id), para o jornal comentar
## nos dias seguintes. Ex.: {"humberto_barrado": true}.
static var _story := {}


## Chamada pela cena do dia ao abrir: devolve o dia que deve ser jogado.
## Na primeira vez usa o dia configurado na cena (o tutorial), ou o seguinte se for para pular.
static func start(configured_day: DayData) -> DayData:
	if _current_day == null:
		_current_day = configured_day
		if skip_tutorial and configured_day.tutorial and configured_day.next_day:
			_current_day = configured_day.next_day
	return _current_day


## Fim do dia: guarda o ganho e segue para o próximo. No último dia da semana, quem chama usa reset().
static func finish(played_day: DayData, earnings_cents: int) -> void:
	banked_cents += earnings_cents
	_current_day = played_day.next_day


## Registra um troco em dinheiro. Acertar zera a sequência; errar a aumenta e, ao chegar no limite,
## liga a dica para o próximo cliente em dinheiro e zera o contador.
static func register_cash_change(correct: bool) -> void:
	if correct:
		consecutive_wrong_change = 0
		return
	consecutive_wrong_change += 1
	if consecutive_wrong_change >= WRONG_CHANGE_BEFORE_HINT:
		consecutive_wrong_change = 0
		change_hint_pending = true


## Grava a decisão sobre um cliente marcado: "<story_id>_atendido" ou "<story_id>_barrado".
static func record_story(story_id: String, served: bool) -> void:
	if story_id.is_empty():
		return
	_story[story_id + ("_atendido" if served else "_barrado")] = true


static func has_story(flag: String) -> bool:
	return _story.has(flag)


## Pergunta (e gasta) a dica de troco pendente.
static func take_change_hint() -> bool:
	var pending := change_hint_pending
	change_hint_pending = false
	return pending


## Ajuda do troco (tecla T): o caixa mostra quanto falta (ou sobra) na mesa de troco. Fica desligada
## por padrão, é uma opção do jogador e continua salva entre uma vez e outra que o jogo é aberto.
static var _change_assist := false
static var _change_assist_loaded := false


static func is_change_assist_on() -> bool:
	if not _change_assist_loaded:
		var config := ConfigFile.new()
		if config.load(SAVE_PATH) == OK:
			_change_assist = config.get_value(SAVE_OPTIONS_SECTION, SAVE_CHANGE_ASSIST_KEY, false)
		_change_assist_loaded = true
	return _change_assist


static func set_change_assist(on: bool) -> void:
	_change_assist = on
	_change_assist_loaded = true
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value(SAVE_OPTIONS_SECTION, SAVE_CHANGE_ASSIST_KEY, on)
	config.save(SAVE_PATH)


## Novo jogo: esquece o progresso da semana e volta ao dia configurado na cena.
static func reset() -> void:
	banked_cents = 0
	_current_day = null
	skip_tutorial = false
	bathroom_intro_seen = false
	consecutive_wrong_change = 0
	change_hint_pending = false
	_story.clear()


## O jogador já terminou o tutorial alguma vez (fica salvo no computador).
static func is_tutorial_done() -> bool:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return false
	return config.get_value(SAVE_SECTION, SAVE_TUTORIAL_KEY, config.get_value(SAVE_SECTION, SAVE_OLD_TUTORIAL_KEY, false))


static func mark_tutorial_done() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value(SAVE_SECTION, SAVE_TUTORIAL_KEY, true)
	config.save(SAVE_PATH)

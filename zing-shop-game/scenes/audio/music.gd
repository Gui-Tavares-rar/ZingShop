extends Node

## Trilha sonora do jogo (autoload "Music"). Uma faixa por vez, em loop; ao trocar de faixa a antiga some
## e a nova entra devagar. Pedir a faixa que já toca não faz nada, então ela segue de uma tela para a outra.
## As faixas do Tim Reichert trazem a cauda do reverb no começo (para o loop emendar), por isso a entrada suave.
## Continua tocando durante a pausa.

const FADE_IN_SECONDS := 2.5
const FADE_OUT_SECONDS := 0.8
const VOLUME_DB := -9.0
const SILENT_DB := -60.0

var _player := AudioStreamPlayer.new()
## Faixa pedida mais recentemente (pode ainda estar esperando a anterior sumir).
var _wanted: AudioStream
var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player.volume_db = SILENT_DB
	add_child(_player)


## Toca a faixa em loop. Vazio (null) deixa a que está tocando.
func play(track: AudioStream) -> void:
	# Sem janela (testes com --headless) não há quem ouça, e uma faixa tocando na hora de fechar faz o
	# Godot avisar de recurso em uso.
	if track == null or track == _wanted or DisplayServer.get_name() == "headless":
		return
	_wanted = track
	if _tween:
		_tween.kill()
	_tween = create_tween()
	if _player.playing:
		_tween.tween_property(_player, "volume_db", SILENT_DB, FADE_OUT_SECONDS)
	_tween.tween_callback(_start.bind(track))
	_tween.tween_property(_player, "volume_db", VOLUME_DB, FADE_IN_SECONDS).from(SILENT_DB)


## Some com a música aos poucos.
func stop() -> void:
	_wanted = null
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_player, "volume_db", SILENT_DB, FADE_OUT_SECONDS)
	_tween.tween_callback(_player.stop)


func _start(track: AudioStream) -> void:
	var ogg := track as AudioStreamOggVorbis
	if ogg:
		ogg.loop = true
	_player.stream = track
	_player.volume_db = SILENT_DB
	_player.play()

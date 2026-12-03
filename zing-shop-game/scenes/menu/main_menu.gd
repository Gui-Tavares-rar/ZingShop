class_name MainMenu
extends Control

## Tela inicial: começa a semana de trabalho ou fecha o jogo.
## Quem nunca jogou começa pelo Tutorial, o treinamento guiado. Quem já terminou o Tutorial vai
## direto para o Dia 1, mas pode jogar o Tutorial de novo.

const GAME_SCENE := "res://scenes/main.tscn"
const MUSIC_PATH := "res://assets/music/poppy_shop.ogg"

@onready var _start_button: Button = %StartButton
@onready var _tutorial_button: Button = %TutorialButton
@onready var _credits_button: Button = %CreditsButton
@onready var _quit_button: Button = %QuitButton
@onready var _credits: Credits = %Credits


func _ready() -> void:
	Music.play(load(MUSIC_PATH))
	var tutorial_done := GameSession.is_tutorial_done()
	_start_button.pressed.connect(_start_game.bind(tutorial_done))
	_tutorial_button.pressed.connect(_start_game.bind(false))
	_tutorial_button.visible = tutorial_done
	_credits_button.pressed.connect(_credits.open)
	_credits.closed.connect(_credits_button.grab_focus)
	_quit_button.pressed.connect(get_tree().quit)
	_quit_button.visible = not OS.has_feature("web")
	_start_button.grab_focus()


func _start_game(skip_tutorial: bool) -> void:
	GameSession.reset()
	GameSession.skip_tutorial = skip_tutorial
	get_tree().change_scene_to_file(GAME_SCENE)

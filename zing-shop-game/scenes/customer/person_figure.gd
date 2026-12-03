class_name PersonFigure
extends Control

## Boneco de um cliente, em camadas de pixel art: corpo, cabeça, rosto e cabelo. As camadas são
## desenhadas em tons de cinza e o jogo as pinta com as cores do cliente (CustomerData), então um
## só conjunto de imagens serve para todos. O rosto muda com o humor.

enum Mood { NEUTRAL, HAPPY, ANGRY }

## Roupa de quem aparece na foto do documento (todos iguais, para só o rosto contar).
const NEUTRAL_CLOTHES := Color("d4d8e0")
const FACES := {
	Mood.NEUTRAL: preload("res://assets/characters/face_neutral.png"),
	Mood.HAPPY: preload("res://assets/characters/face_happy.png"),
	Mood.ANGRY: preload("res://assets/characters/face_angry.png"),
}
const HAIRS := {
	CustomerData.HairStyle.SHORT: preload("res://assets/characters/hair_short.png"),
	CustomerData.HairStyle.LONG: preload("res://assets/characters/hair_long.png"),
	CustomerData.HairStyle.BUN: preload("res://assets/characters/hair_bun.png"),
	CustomerData.HairStyle.ANTENNA: preload("res://assets/characters/hair_antenna.png"),
}

@export var body_color: Color = Color("8f6ae6"):
	set(value):
		body_color = value
		_refresh()
@export var skin_color: Color = Color("f2c4a0"):
	set(value):
		skin_color = value
		_refresh()
@export var hair_color: Color = Color("5a3825"):
	set(value):
		hair_color = value
		_refresh()
@export var hair_style: CustomerData.HairStyle = CustomerData.HairStyle.SHORT:
	set(value):
		hair_style = value
		_refresh()
## Na foto do documento: roupa neutra, sem a cor da roupa do cliente.
@export var neutral_clothes := false:
	set(value):
		neutral_clothes = value
		_refresh()
@export var mood: Mood = Mood.NEUTRAL:
	set(value):
		mood = value
		_refresh()

@onready var _body: TextureRect = %Body
@onready var _head: TextureRect = %Head
@onready var _face: TextureRect = %Face
@onready var _hair: TextureRect = %Hair


func _ready() -> void:
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	_body.modulate = NEUTRAL_CLOTHES if neutral_clothes else body_color
	_head.modulate = skin_color
	_face.texture = FACES[mood]
	_hair.visible = HAIRS.has(hair_style)
	if _hair.visible:
		_hair.texture = HAIRS[hair_style]
		_hair.modulate = hair_color

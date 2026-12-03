class_name PersonFigure
extends Control

## Boneco de um cliente, em camadas de pixel art: corpo, cabeça, rosto e cabelo. As camadas são
## desenhadas em tons de cinza e o jogo as pinta com as cores do cliente (CustomerData), então um
## só conjunto de imagens serve para todos. O rosto muda com o humor.

enum Mood { NEUTRAL, HAPPY, ANGRY, NERVOUS }

## Roupa de quem aparece na foto do documento (todos iguais, para só o rosto contar).
const NEUTRAL_CLOTHES := Color("d4d8e0")
const FACES := {
	Mood.NEUTRAL: preload("res://assets/characters/face_neutral.png"),
	Mood.HAPPY: preload("res://assets/characters/face_happy.png"),
	Mood.ANGRY: preload("res://assets/characters/face_angry.png"),
	Mood.NERVOUS: preload("res://assets/characters/face_nervous.png"),
}
## Rostos felizes, um por tipo de sorriso.
const HAPPY_FACES := {
	CustomerData.Smile.GENTLE: preload("res://assets/characters/face_happy.png"),
	CustomerData.Smile.GRIN: preload("res://assets/characters/face_happy_grin.png"),
	CustomerData.Smile.SMIRK: preload("res://assets/characters/face_happy_smirk.png"),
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
## Treme e transpira (gota de suor caindo). Não muda o rosto: o humor continua valendo.
@export var nervous := false:
	set(value):
		nervous = value
		_refresh()
## Como o boneco sorri quando está feliz.
@export var smile: CustomerData.Smile = CustomerData.Smile.GENTLE:
	set(value):
		smile = value
		_refresh()
@export var mood: Mood = Mood.NEUTRAL:
	set(value):
		mood = value
		_refresh()

@onready var _body: TextureRect = %Body
@onready var _head: TextureRect = %Head
@onready var _face: TextureRect = %Face
@onready var _hair: TextureRect = %Hair
@onready var _sweat: TextureRect = %Sweat

## Os tremores e a gota de suor, enquanto o cliente está nervoso.
var _nervous_tween: Tween


func _ready() -> void:
	pivot_offset = Vector2(size.x * 0.5, size.y)
	_refresh()


func _refresh() -> void:
	if not is_node_ready():
		return
	_body.modulate = NEUTRAL_CLOTHES if neutral_clothes else body_color
	_head.modulate = skin_color
	_face.texture = HAPPY_FACES.get(smile, FACES[Mood.HAPPY]) if mood == Mood.HAPPY else FACES[mood]
	_hair.visible = HAIRS.has(hair_style)
	if _hair.visible:
		_hair.texture = HAIRS[hair_style]
		_hair.modulate = hair_color
	_set_nervous_animation(nervous)


func _set_nervous_animation(on: bool) -> void:
	if _nervous_tween:
		_nervous_tween.kill()
		_nervous_tween = null
	_sweat.visible = on
	rotation_degrees = 0.0
	_sweat.position = Vector2.ZERO
	_sweat.modulate.a = 1.0
	if not on:
		return
	# Tremida rápida do corpo todo e a gota escorrendo e sumindo, sem parar.
	_nervous_tween = create_tween().set_loops().set_parallel()
	_nervous_tween.tween_property(self, "rotation_degrees", 1.4, 0.05)
	_nervous_tween.chain().tween_property(self, "rotation_degrees", -1.4, 0.05)
	_nervous_tween.chain().tween_property(self, "rotation_degrees", 0.0, 0.05)
	_nervous_tween.parallel().tween_property(_sweat, "position:y", 8.0, 0.9).from(0.0)
	_nervous_tween.parallel().tween_property(_sweat, "modulate:a", 0.0, 0.3).from(1.0).set_delay(0.6)

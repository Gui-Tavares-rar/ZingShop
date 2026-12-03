class_name CustomerData
extends Resource

## Um cliente: quem é, o que compra, como paga, o que diz e que problemas ele tem.
## Cada cliente fica no seu próprio arquivo em data/customers/ e é usado pelos dias.

enum PaymentMethod { CARD, CASH }
## Quanta pressa o cliente tem. Define a paciência dele no caixa (ver DayData).
enum Haste { CALMO, NORMAL, APRESSADO }
## Penteado do boneco. O jogador reconhece o cliente (e a foto do documento) pelo rosto.
enum HairStyle { NONE, SHORT, LONG, BUN }
## Problemas que um cliente pode ter. O dia decide quais deles o jogador deve barrar
## (ver DayData.active_rules).
enum Problem { FAKE_ID, HIDDEN_ITEM }

@export var display_name: String = ""
@export_multiline var greeting: String = "Boa tarde!"
## Outras saudações possíveis; o jogo sorteia entre elas e a `greeting`.
@export var greeting_variants: Array[String] = []
## Cor da roupa do boneco provisório, até termos sprites de clientes.
@export var body_color: Color = Color("8f6ae6")
## Rosto do boneco: é o que a foto do documento mostra (a roupa não aparece na foto).
@export var skin_color: Color = Color("f2c4a0")
@export var hair_color: Color = Color("5a3825")
@export var hair_style: HairStyle = HairStyle.SHORT
## Sprite do cliente. Quando definido, substitui o boneco provisório.
@export var portrait: Texture2D
@export var items: Array[ItemData] = []

@export_group("Pagamento")
@export var payment_method: PaymentMethod = PaymentMethod.CARD
## Quanto o cliente entrega em dinheiro, em centavos. Ignorado no cartão.
@export var cash_given_cents: int = 0
## O cartão deste cliente é recusado: ele troca para dinheiro (ver Checkout).
@export var card_declined: bool = false

@export_group("Tempo")
## Calmo espera bastante, apressado desiste logo. Os segundos de cada um ficam no dia
## (DayData, grupo "Tempo").
@export var haste: Haste = Haste.NORMAL

@export_group("Voz")
## Blips tocados enquanto a fala é digitada no balão. Sem voz, o cliente fala em silêncio.
@export var voice: BlipVoice
## Multiplica o tom da voz, para clientes com a mesma voz soarem diferentes.
@export_range(0.5, 2.0, 0.05) var voice_pitch: float = 1.0

@export_group("Inspeção")
## Documento que o cliente mostra. Sem documento, nada é mostrado.
@export var id_card: IdentityData
## Se o cliente já entrega o documento ao chegar. Senão, o jogador precisa pedir.
@export var hands_over_id: bool = true
## Itens que o cliente esconde na bolsa e não pôs no carrinho. O jogador só descobre ao revistar
## (DayData.search_enabled). Quem esconde algo deve ter HIDDEN_ITEM em `problems`.
@export var hidden_items: Array[ItemData] = []
## Perguntas que o jogador pode fazer a este cliente.
@export var questions: Array[Question] = []
## Problemas reais deste cliente. O jogador só descobre investigando.
@export var problems: Array[Problem] = []


func get_total_cents() -> int:
	var total := 0
	for item in items:
		total += item.price_cents
	return total


func buys_alcohol() -> bool:
	for item in items:
		if item.is_alcoholic:
			return true
	return false


## O cliente tem algum problema que as regras do dia mandam barrar?
func has_violation(active_rules: Array[Problem]) -> bool:
	for problem in problems:
		if problem in active_rules:
			return true
	return false


## Saudação sorteada entre `greeting` e as variações.
func pick_greeting() -> String:
	if greeting_variants.is_empty():
		return greeting
	var options: Array[String] = [greeting]
	options.append_array(greeting_variants)
	return options[randi() % options.size()]

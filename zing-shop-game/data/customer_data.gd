class_name CustomerData
extends Resource

## Um cliente: quem é, o que compra, como paga, o que diz e que problemas ele tem.
## Cada cliente fica no seu próprio arquivo em data/customers/ e é usado pelos dias.

enum PaymentMethod { CARD, CASH }
## Quanta pressa o cliente tem. Define a paciência dele no caixa (ver DayData).
enum Haste { CALMO, NORMAL, APRESSADO }
## Penteado do boneco. O jogador reconhece o cliente (e a foto do documento) pelo rosto.
enum HairStyle { NONE, SHORT, LONG, BUN, ANTENNA }
## Sorriso do boneco quando está feliz: delicado (simétrico), sorrisão com dentes ou de canto (assimétrico).
## AUTO sorteia um deles pelo nome do cliente, sempre o mesmo para a mesma pessoa.
enum Smile { AUTO, GENTLE, GRIN, SMIRK }
## Problemas que um cliente pode ter. O dia decide quais deles o jogador deve barrar
## (ver DayData.active_rules), menos ALIEN: alienígena é sempre caso de segurança.
enum Problem { FAKE_ID, HIDDEN_ITEM, ALIEN }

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
@export var smile: Smile = Smile.AUTO
@export var items: Array[ItemData] = []
## Itens que o cliente só põe na mesa depois que o jogador já passou tudo (de `late_wave_size` em
## `late_wave_size`): "ah, esqueci uma coisinha!", sem parar. Contam no total da compra.
@export var late_items: Array[ItemData] = []
@export_range(1, 6) var late_wave_size: int = 2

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
## Mostra nervosismo (treme, transpira, gagueja): é o sinal de que vale revistar a bolsa. Quem esconde
## itens (`hidden_items`) sempre mostra; ligue isto para fazer uma isca inocente parecer suspeita.
@export var nervous: bool = false
## Fala quando é levado pelo segurança (sem isso, usa as falas genéricas do dialogues.tres).
@export var removed_lines: Array[String] = []
## Comentário do chefe quando o jogador barra este cliente com razão (idem).
@export var praise_lines: Array[String] = []
## Perguntas que o jogador pode fazer a este cliente para investigá-lo (ficam no painel de inspeção).
@export var questions: Array[Question] = []
## Conversas que a saudação do cliente abre ("vim buscar a gelada pro churrasco" -> "vai ter muita gente?").
## Aparecem em "PERGUNTAR" a partir do Dia 2, junto com as perguntas (no máximo 3 opções no total). Todas as saudações do cliente devem levar ao assunto delas.
@export var chats: Array[Chat] = []
## Problemas reais deste cliente. O jogador só descobre investigando.
@export var problems: Array[Problem] = []
## Para o jornal dos dias seguintes: ao decidir sobre este cliente, grava "<story_id>_atendido" ou
## "<story_id>_barrado" (ver GameSession.record_story e NewsData.requires). Vazio não grava nada.
@export var story_id: String = ""


func get_total_cents() -> int:
	var total := 0
	for item in items:
		total += item.price_cents
	for item in late_items:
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
		if problem == Problem.ALIEN or problem in active_rules:
			return true
	return false


## O cliente aparece nervoso (treme e transpira)? Sim se esconde itens ou se `nervous` estiver ligado.
## O sorriso que o boneco usa: o escolhido, ou (em AUTO) um que depende do nome, para o cliente
## sorrir sempre do mesmo jeito.
func smile_style() -> Smile:
	if smile != Smile.AUTO:
		return smile
	var sum := 0
	for i in display_name.length():
		sum += display_name.unicode_at(i)
	return (sum % 3 + 1) as Smile


func shows_nervousness() -> bool:
	return nervous or not hidden_items.is_empty()


## Saudação sorteada entre `greeting` e as variações.
func pick_greeting() -> String:
	if greeting_variants.is_empty():
		return greeting
	var options: Array[String] = [greeting]
	options.append_array(greeting_variants)
	return options[randi() % options.size()]

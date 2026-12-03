class_name DialogueData
extends Resource

## Falas fixas do jogo: reações dos clientes e recados do chefe. Cada situação tem uma lista de
## variações e o jogo sorteia uma. Dentro do texto, {nome} é trocado pelo valor da situação
## (por exemplo {penalty} vira "R$ 5,00"). Deixe a lista vazia para ficar em silêncio.
## As falas particulares de cada cliente (saudação e perguntas) ficam em data/customers/.

@export_group("Cliente")
## Entrega o documento depois de o jogador pedir.
@export var customer_hands_id: Array[String] = []
## É levado pelo segurança.
@export var customer_removed: Array[String] = []
## Vai pagar no cartão.
@export var customer_pays_card: Array[String] = []
## Vai pagar em dinheiro. {cash} = valor entregue.
@export var customer_pays_cash: Array[String] = []
## Agradece depois de pagar no cartão.
@export var customer_thanks_card: Array[String] = []
## Agradece depois de receber o troco certo.
@export var customer_thanks_cash: Array[String] = []
## Recebeu troco a menos.
@export var customer_change_short: Array[String] = []
## Recebeu troco a mais (ou errado).
@export var customer_change_wrong: Array[String] = []
## Perdeu a paciência e foi embora.
@export var customer_gives_up: Array[String] = []
## Está ficando sem paciência (cada pressa tem o seu ponto e o seu jeito de falar).
@export var customer_nervous_hurried: Array[String] = []
@export var customer_nervous_normal: Array[String] = []
@export var customer_nervous_calm: Array[String] = []
## Revistaram a bolsa e não havia nada escondido (ele se ofende) ou havia (ele se atrapalha).
@export var customer_searched_innocent: Array[String] = []
@export var customer_searched_caught: Array[String] = []
## O cliente vai pôr mais itens na mesa depois de o jogador já ter passado tudo.
@export var customer_adds_more: Array[String] = []
## O cartão foi recusado e ele vai pagar em dinheiro.
@export var customer_card_declined: Array[String] = []
## Agradece a gorjeta ao ser atendido depressa. {tip} = valor da gorjeta.
@export var customer_tip: Array[String] = []

@export_group("Chefe")
## Abre o dia. {day} = número do dia.
@export var boss_day_start: Array[String] = []
## O jogador atendeu quem devia ter barrado. {penalty} = desconto.
@export var boss_served_should_bar: Array[String] = []
## O jogador barrou quem estava certo. {penalty} = desconto.
@export var boss_barred_wrongly: Array[String] = []
## O jogador barrou quem devia.
@export var boss_praise_barred: Array[String] = []
## Troco errado. {expected} = troco certo, {given} = troco dado, {difference} = "faltaram R$ x" ou
## "sobraram R$ x", {penalty} = desconto.
@export var boss_wrong_change: Array[String] = []
## Depois de 3 erros seguidos de troco: o chefe diz o valor. {change} = troco certo,
## {received} = recebido, {total} = total da compra.
@export var boss_change_hint: Array[String] = []
## O cliente foi embora sem pagar.
@export var boss_customer_left: Array[String] = []
## O medidor lotou e o jogador vai para o banheiro (vai no fim do recado).
@export var boss_bathroom_start: Array[String] = []
## O banheiro ficou limpo.
@export var boss_bathroom_done: Array[String] = []

@export_group("Faxina")
## Cartão "Hora da faxina!", na primeira vez: explica como lavar o banheiro.
@export var bathroom_intro_full: Array[String] = []
## Cartão "Hora da faxina!" nas outras vezes: só um lembrete.
@export var bathroom_intro_short: Array[String] = []


## Sorteia uma variação da lista e troca os {nome} pelos valores dados.
## Lista vazia devolve texto vazio.
func pick(lines: Array[String], values: Dictionary = {}) -> String:
	if lines.is_empty():
		return ""
	return lines[randi() % lines.size()].format(values)

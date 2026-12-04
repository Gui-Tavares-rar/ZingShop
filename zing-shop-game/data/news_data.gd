class_name NewsData
extends Resource

## Uma edição do jornal da manhã ("Folha do Bairro"), mostrada depois do cartão do dia.
## Cada dia lista as suas edições em DayData.news; vale a primeira cuja condição foi cumprida.
## As edições ficam em data/news/.

## Tom da manchete: muda a cor e o rótulo acima dela.
enum Kind { CITY, ALERT, GOOD, SPORT }

## Marca que precisa ter sido gravada num dia anterior (ver GameSession.record_story), como
## "humberto_barrado". Vazio vale sempre: deixe a edição sem condição por último na lista do dia.
@export var requires: String = ""
@export var kind: Kind = Kind.CITY
@export var headline: String = ""
@export_multiline var body: String = ""
## Foto da matéria (em tons de cinza, como jornal). Vazio esconde a foto.
@export var picture: Texture2D
## Nota curta no rodapé ("Também nesta edição"). Vazio esconde o rodapé.
@export var side_note: String = ""
## Assunto que os clientes podem puxar na conversa naquele dia, por causa desta edição. Vazio: sem assunto.
@export var chat: ChatTopic


## O rótulo acima da manchete.
func kicker() -> String:
	match kind:
		Kind.ALERT:
			return "URGENTE"
		Kind.GOOD:
			return "BOA NOTÍCIA"
		Kind.SPORT:
			return "ESPORTE"
		_:
			return "CIDADE"


func kicker_color() -> Color:
	match kind:
		Kind.ALERT:
			return Color("c8283a")
		Kind.GOOD:
			return Color("2f8f46")
		Kind.SPORT:
			return Color("c76a12")
		_:
			return Color("3b5aa8")

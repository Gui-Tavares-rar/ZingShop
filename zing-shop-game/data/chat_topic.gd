class_name ChatTopic
extends Resource

## O assunto de uma edição do jornal (NewsData.chat): o que o jogador pode puxar na conversa naquele dia e como
## cada cliente reage. Quem não tem reação própria usa a padrão: o apressado se irrita (assunto do nada),
## os outros respondem sem empolgação. Os arquivos ficam em data/chats/.

## O que o jogador diz, igual para todos ("E o Inter ontem, hein?").
@export var prompt: String = ""
## Reação de quem estiver na fila e tiver uma resposta própria.
@export var reactions: Array[TopicReaction] = []
## Resposta de quem tem pressa e não tem reação própria.
@export var hurried_default: Chat
## Resposta de quem não tem pressa e não tem reação própria.
@export var calm_default: Chat


## A conversa deste assunto com `customer`, já com a fala do jogador preenchida. Null se não houver.
func chat_for(customer: CustomerData) -> Chat:
	var chat: Chat = null
	for reaction in reactions:
		if reaction != null and reaction.customer == customer:
			chat = reaction
			break
	if chat == null:
		chat = hurried_default if customer.haste == CustomerData.Haste.APRESSADO else calm_default
	if chat == null:
		return null
	if chat.prompt.is_empty():
		chat = chat.duplicate() as Chat
		chat.prompt = prompt
	return chat


## O que o cliente diz ao chegar, se o assunto já o ocupa (vazio: ele chega com a saudação de sempre).
func opener_for(customer: CustomerData) -> String:
	for reaction in reactions:
		if reaction != null and reaction.customer == customer:
			return reaction.opener
	return ""

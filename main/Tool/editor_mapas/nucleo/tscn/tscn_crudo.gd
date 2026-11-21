class_name TscnCrudo
extends RefCounted
## Valor de una escena que TscnValor no entiende (un Transform3D, un Object(...), un diccionario
## tipado…). Se guarda tal cual y se vuelve a escribir igual: nunca se pierde, pero no se edita.

var texto: String = ""


static func de(texto_crudo: String) -> TscnCrudo:
	var c := TscnCrudo.new()
	c.texto = texto_crudo
	return c


func _to_string() -> String:
	return "TscnCrudo(%s)" % texto

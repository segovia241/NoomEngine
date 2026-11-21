class_name TscnArrayTipado
extends RefCounted
## Array tipado tal como va en la escena: Array[ExtResource("4_kunct")]([SubResource("Resource_1")])
## o Array[int]([1, 2]).

var tipo: String = ""            # crudo de dentro de Array[...]: «ExtResource("4_kunct")», «int», «Dictionary»
var elementos: Array = []        # valores de TscnValor (TscnRef, int…)


static func de(tipo_crudo: String, lista: Array) -> TscnArrayTipado:
	var a := TscnArrayTipado.new()
	a.tipo = tipo_crudo
	a.elementos = lista
	return a


func _to_string() -> String:
	return "Array[%s](%s)" % [tipo, elementos]

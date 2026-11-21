class_name TscnRef
extends RefCounted
## Referencia a un recurso del archivo: ExtResource("id") o SubResource("id").

var clase: StringName = &""      # &"ExtResource" o &"SubResource"
var id: String = ""


static func ext(id_ext: String) -> TscnRef:
	var r := TscnRef.new()
	r.clase = &"ExtResource"
	r.id = id_ext
	return r


static func sub(id_sub: String) -> TscnRef:
	var r := TscnRef.new()
	r.clase = &"SubResource"
	r.id = id_sub
	return r


func es_ext() -> bool:
	return clase == &"ExtResource"


func _to_string() -> String:
	return '%s("%s")' % [clase, id]

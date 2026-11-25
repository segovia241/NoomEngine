class_name BattleEventEffect
extends BattleDexEntry
## Entrada del Dex que puede reaccionar a eventos del combate: movimientos,
## habilidades, objetos, condiciones y especies (el `Effect` de Showdown).
##
## Hay dos formas de darle comportamiento, y se pueden combinar:
## 1. Script propio: el .tres usa un script que extiende su clase (p. ej.
##    `extends BattleAbility`) y define métodos de evento (`func on_base_power(...)`).
##    Los ports de Showdown están en addons/nova_battle/dex/<tabla>/<id>.gd.
## 2. Componentes: añadir BattleEffect parametrizables al array `effects`
##    (sin escribir código). Ver addons/nova_battle/effects/common/.
##
## Ver BattleEffect para las reglas de los manejadores.

## Componentes de efecto reutilizables.
@export var effects: Array[BattleEffect] = []
## Prioridades/órdenes de Showdown: "onBasePowerPriority" -> 21, "onResidualOrder" -> 10...
@export var event_priorities: Dictionary[StringName, int] = {}
## Manejadores constantes de Showdown (el evento devuelve siempre ese valor):
## "onCriticalHit" -> false, "onLockMove" -> "thrash", "onFractionalPriority" -> -0.1...
@export var event_constants: Dictionary[StringName, Variant] = {}
## Callbacks de Showdown que este resource aún no implementa (se rellena al generar el Dex).
@export var pending_callbacks: PackedStringArray = PackedStringArray()


## effectType de Showdown: "Move", "Ability", "Item", "Species", "Status", "Weather"...
func get_effect_type() -> String:
	return "Condition"


## Manejadores de un evento de Showdown ("onBasePower", "basePowerCallback"...), en
## el orden en que se definieron: primero el propio resource, luego sus componentes.
## Cada entrada: {owner, method, constant, has_constant, priority, order, sub_order}.
## El motor (Battle.find_event_handlers) los ordena con las mismas reglas que Showdown.
func get_event_handlers(event: StringName) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var method: StringName = BattleEvents.method_name(event)
	if method.is_empty():
		push_error("Evento desconocido: %s" % event)
		return out
	if has_method(method):
		out.append(_handler(self, method, null, false, event_priorities, event))
	elif event_constants.has(event):
		out.append(_handler(self, &"", event_constants[event], true, event_priorities, event))
	for e in effects:
		if e != null and e.has_method(method):
			var prio: Dictionary = event_priorities.duplicate()
			prio.merge(e.event_priorities, true)
			out.append(_handler(e, method, null, false, prio, event))
	return out


func has_event_handler(event: StringName) -> bool:
	return not get_event_handlers(event).is_empty()


## Métodos de evento definidos por el script propio o los componentes que NO son
## eventos de Showdown (errores de escritura). Lo usan las pruebas.
func find_unknown_handlers() -> PackedStringArray:
	var bad := PackedStringArray()
	var owners: Array = [self]
	owners.append_array(effects)
	for o in owners:
		if o == null:
			continue
		var s: Script = o.get_script()
		if s == null:
			continue
		for m in s.get_script_method_list():
			var mname: String = m["name"]
			if (mname.begins_with("on_") or mname.ends_with("_callback")) and not BattleEvents.is_method(mname):
				bad.append("%s.%s" % [s.resource_path.get_file(), mname])
	return bad


static func _handler(owner: Object, method: StringName, constant: Variant, has_constant: bool,
		prio: Dictionary, event: StringName) -> Dictionary:
	return {
		"owner": owner,
		"method": method,
		"constant": constant,
		"has_constant": has_constant,
		# null = no definido (Showdown distingue "sin orden" de 0 al ordenar).
		"priority": prio.get(StringName(event + "Priority"), null),
		"order": prio.get(StringName(event + "Order"), null),
		"sub_order": prio.get(StringName(event + "SubOrder"), null),
	}

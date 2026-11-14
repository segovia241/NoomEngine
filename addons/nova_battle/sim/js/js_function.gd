class_name JSFunction
extends RefCounted
## Función JS que recibe `this` explícito como primer argumento: los callbacks de datos
## de Showdown (onHit, onBasePower...) se invocan con `callback.call(battle, ...)`.

var callable: Callable
## true: el primer argumento de `callable` es el `this` de JS.
var this_first: bool = true
## Referencia fuerte al objeto del método (un Callable no mantiene vivo un RefCounted).
var owner: Object


func _init(c: Callable = Callable(), with_this: bool = true) -> void:
	callable = c
	this_first = with_this
	owner = c.get_object()


func invoke(this_arg: Variant, args: Array) -> Variant:
	var full: Array = [this_arg] + args if this_first else args
	return callable.callv(JS.fit_args(callable, full))

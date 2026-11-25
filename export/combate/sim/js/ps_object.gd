class_name PSObject
extends RefCounted
## Base de las clases transpiladas de Showdown. `_dyn` guarda las propiedades que se
## añaden en tiempo de ejecución sin estar declaradas (JS permite añadirlas a cualquier
## objeto). Ver JS.getp / JS.setp.

var _dyn: Dictionary = {}
## Campos declarados asignados a undefined (existen para `k in obj`) y campos borrados con
## `delete` (ya no existen aunque el constructor los asignara). Ver JS.has_key.
var _undef_keys: Dictionary = {}
var _deleted_keys: Dictionary = {}

## true mientras JS.deep_clone crea copias: los constructores transpilados no se ejecutan
## (como Object.create(prototype) en JS).
static var _skip_init: bool = false

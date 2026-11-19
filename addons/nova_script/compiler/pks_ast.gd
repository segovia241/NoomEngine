class_name PksAst
extends RefCounted
## Árbol del lenguaje .pks: port de poryscript/ast/ast.go. Los nodos son objetos (el emitter
## usa los bucles y switch como claves de diccionario, por identidad, igual que Go con punteros).
## Los tokens son Dictionary (PksToken.make).


class Text:
	var name := ""
	var value := ""
	var string_type := ""
	var is_global := false
	var token: Dictionary = {}


class Program:
	var top_level_statements: Array = []
	var texts: Array = []   # Text


class Statement:
	var token: Dictionary = {}

	func all_children() -> Array:
		return []


class ScriptStatement extends Statement:
	var name := ""
	var body: BlockStatement
	var scope := PksToken.GLOBAL


class BlockStatement extends Statement:
	var statements: Array = []


class CommandStatement extends Statement:
	var name := ""
	var args: Array = []   # String


class LabelStatement extends Statement:
	var name := ""
	var is_global := false


class RawStatement extends Statement:
	var value := ""


class TextStatement extends Statement:
	var name := ""
	var value := ""
	var string_type := ""
	var scope := PksToken.GLOBAL


class MovementStatement extends Statement:
	var name := ""
	var movement_commands: Array = []   # tokens
	var scope := PksToken.LOCAL


class MartStatement extends Statement:
	var name := ""
	var token_items: Array = []   # tokens
	var items: Array = []         # String
	var scope := PksToken.LOCAL


## Expresión booleana: BinaryExpression u OperatorExpression.
class BooleanExpression:
	pass


class BinaryExpression extends BooleanExpression:
	var left: BooleanExpression
	var operator := ""
	var right: BooleanExpression


const NORMAL_COMPARISON := 0
## value(...): compara con el número tal cual (compare_var_to_value).
const STRICT_VALUE_COMPARISON := 1


## flag(X), var(X), defeated(X) o un comando autovar, con su comparación.
class OperatorExpression extends BooleanExpression:
	var operand: Dictionary = {}
	var operator := ""
	var comparison_value := ""
	var comparison_value_type := 0
	var type := ""
	var preamble_statement: CommandStatement


class ConditionExpression:
	var expression: BooleanExpression
	var body: BlockStatement


class IfStatement extends Statement:
	var consequence: ConditionExpression
	var elif_consequences: Array = []
	var else_consequence: BlockStatement


class WhileStatement extends Statement:
	var consequence: ConditionExpression


class DoWhileStatement extends Statement:
	var consequence: ConditionExpression


class BreakStatement extends Statement:
	var scope_statement: Statement


class ContinueStatement extends Statement:
	var loop_statement: Statement


class SwitchCase:
	var value: Dictionary = {}
	var body: BlockStatement
	var is_default := false


class SwitchStatement extends Statement:
	var operand: Dictionary = {}
	var cases: Array = []
	var default_case: SwitchCase


class MapScript:
	var type: Dictionary = {}
	var name := ""
	var script_stmt: ScriptStatement


class TableMapScriptEntry:
	var condition: Dictionary = {}
	var comparison := ""
	var name := ""
	var script_stmt: ScriptStatement


class TableMapScript:
	var type: Dictionary = {}
	var name := ""
	var entries: Array = []


class MapScriptsStatement extends Statement:
	var name := ""
	var map_scripts: Array = []
	var table_map_scripts: Array = []
	var scope := PksToken.GLOBAL

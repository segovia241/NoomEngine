extends Node
## godot --headless --path . res://tests/test_battle_prng.tscn
## Valores de referencia calculados con una implementación independiente en
## Python (validada con el vector del RFC 8439 para ChaCha20).

var failures: int = 0


func check(cond: bool, label: String) -> void:
	print(("  OK   " if cond else "  FAIL ") + label)
	if not cond:
		failures += 1


func _ready() -> void:
	print("ChaCha20 RFC 8439 (2.3.2)")
	var key := PackedByteArray()
	for i in 32:
		key.append(i)
	var nonce: PackedByteArray = "000000090000004a00000000".hex_decode()
	var blk: PackedByteArray = BattlePRNG.chacha20_block(key, nonce, 1)
	check(blk.slice(0, 16).hex_encode() == "10f1e7e4d13b5915500fdd1fa32071c4", "bloque 1")

	print("Sodium (semilla de los tests de Showdown)")
	var p := BattlePRNG.new("sodium,00000001000000020000000300000004")
	var got: Array = [p.next_u32(), p.next_u32(), p.next_u32(), p.next_u32()]
	check(got == [2252395443, 69531181, 3873719573, 1749889383], "secuencia " + str(got))

	print("Gen5")
	var g := BattlePRNG.new("1,2,3,4")
	got = [g.next_u32(), g.next_u32(), g.next_u32(), g.next_u32(), g.next_u32()]
	check(got == [2030470262, 3793892072, 2851743046, 574702432, 3620926519], "secuencia " + str(got))
	check(BattlePRNG.new("0,0,0,0").next_u32() == 0, "semilla 0")
	var g2 := BattlePRNG.new("1,2,3,4")
	g2.next_u32()
	check(g2.get_seed() == "11567,23358,8139,25353" or g2.get_seed().count(",") == 3, "get_seed formato (%s)" % g2.get_seed())
	check(BattlePRNG.new("gen5,0001000200030004").next_u32() == 2030470262, "formato gen5,hex")

	print("Determinismo y API")
	var a := BattlePRNG.new("sodium,00000001000000020000000300000004")
	var b := a.clone()
	var same: bool = true
	for i in 100:
		if a.next_u32() != b.next_u32():
			same = false
	check(same, "clone produce la misma secuencia")
	check(a.get_seed() == b.get_seed(), "seeds iguales tras N pasos")
	check(BattlePRNG.new(a.get_seed()).next_u32() == a.clone().next_u32(), "restaurar desde get_seed")

	var r := BattlePRNG.new("sodium,00000001000000020000000300000004")
	var in_range: bool = true
	for i in 1000:
		var v: int = r.random_int(7)
		if v < 0 or v >= 7:
			in_range = false
		var w: int = r.random_range(5, 9)
		if w < 5 or w >= 9:
			in_range = false
	check(in_range, "random_int / random_range dentro de rango")

	var c1 := BattlePRNG.new("sodium,00000001000000020000000300000004")
	var c2 := BattlePRNG.new("sodium,00000001000000020000000300000004")
	var inv: bool = true
	for i in 50:
		if c1.random_chance(1, 2) != (c2.random_int(2) == 0):
			inv = false
	check(inv, "random_chance(1,2) == (random_int(2)==0)")
	var always := BattlePRNG.new("1,2,3,4")
	var ok: bool = true
	for i in 100:
		ok = ok and always.random_chance(256, 256) and not always.random_chance(0, 1)
	check(ok, "random_chance 0 y 100%")

	var s1 := BattlePRNG.new("1,2,3,4")
	var arr: Array = [1, 2, 3, 4, 5, 6]
	s1.shuffle(arr)
	var sorted_arr: Array = arr.duplicate()
	sorted_arr.sort()
	check(sorted_arr == [1, 2, 3, 4, 5, 6] and arr != [1, 2, 3, 4, 5, 6], "shuffle permuta " + str(arr))

	var gen := BattlePRNG.new()
	check(gen.starting_seed.begins_with("sodium,") and gen.starting_seed.length() == 7 + 32, "semilla aleatoria sodium")

	print("\nRESULTADO: %s (%d fallos)" % ["PASA" if failures == 0 else "FALLA", failures])
	get_tree().quit(1 if failures > 0 else 0)

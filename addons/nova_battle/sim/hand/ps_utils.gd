class_name PSUtils
extends RefCounted
## Port a mano de las funciones de pokemon-showdown/lib/utils.ts que usa el simulador.


static func getString(s: Variant) -> String:
	return JS.string(s) if (JS.is_string(s) or JS.is_number(s)) else ""


static func deepClone(obj: Variant) -> Variant:
	return JS.deep_clone(obj)


static func deepFreeze(obj: Variant) -> Variant:
	return obj


static func splitFirst(s: Variant, delimiter: Variant, limit: Variant = 1) -> Array:
	var text := JS.string(s)
	var out: Array = []
	var n := int(JS.to_num(limit))
	while out.size() < n:
		var idx := -1
		var length := 0
		if delimiter is JSRegExp:
			var m: Variant = (delimiter as JSRegExp).exec(text)
			if m is Array:
				idx = text.find(m[0])
				length = String(m[0]).length()
		else:
			idx = text.find(JS.string(delimiter))
			length = JS.string(delimiter).length()
		if idx >= 0:
			out.append(text.substr(0, idx))
			text = text.substr(idx + length)
		else:
			out.append(text)
			text = ""
	out.append(text)
	return out


static func clampIntRange(num: Variant, min_v: Variant = null, max_v: Variant = null) -> Variant:
	if not JS.is_number(num):
		num = 0
	num = JS.floor_(num)
	if min_v != null and num < min_v:
		num = min_v
	if max_v != null and num > max_v:
		num = max_v
	return num


static func levenshtein(s: String, t: String, l: Variant = 0) -> int:
	var n := s.length()
	var m := t.length()
	if n == 0:
		return m
	if m == 0:
		return n
	if JS.truthy(l) and absi(m - n) > int(l):
		return absi(m - n)
	var d: Array = []
	for i in n + 1:
		var row: Array = []
		row.resize(m + 1)
		d.append(row)
	for i in n + 1:
		d[i][0] = i
	for j in m + 1:
		d[0][j] = j
	for i in range(1, n + 1):
		var si := s[i - 1]
		for j in range(1, m + 1):
			if i == j and d[i][j] > 4:
				return n
			var tj := t[j - 1]
			var cost := 0 if si == tj else 1
			var mi: int = d[i - 1][j] + 1
			var b: int = d[i][j - 1] + 1
			var c: int = d[i - 1][j - 1] + cost
			if b < mi:
				mi = b
			if c < mi:
				mi = c
			d[i][j] = mi
	return d[n][m]


static func visualize(v: Variant) -> String:
	return JS.string(JS.json_stringify(v))


static func escapeHTML(s: Variant) -> String:
	return JS.string(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&apos;").replace("/", "&#x2f;")

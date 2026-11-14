## Override de Nova: los formatos vienen de PSFormatsList (config/formats.ts transpilado);
## no hay custom-formats, y se omiten los formatos de mods no portados.
func load():
	if not (self.dex.isBase):
		JS.throw_error(JS.string("This should only be run on the base mod"))
		return null
	self.dex.includeMods()
	if JS.truthy(self.formatsListCache):
		return self
	var formatsList = []
	var Formats = JS.deep_clone(PSFormatsList.Formats)
	var section = ""
	var column = 1
	for i in Formats.size():
		var format = Formats[i]
		var id = PSDexDataMod.toID(JS.getp(format, "name"))
		if JS.truthy(JS.getp(format, "section")):
			section = JS.getp(format, "section")
		if JS.truthy(JS.getp(format, "column")):
			column = JS.getp(format, "column")
		if (not (JS.truthy(JS.getp(format, "name")))) and (JS.truthy(JS.getp(format, "section"))):
			continue
		if not (JS.truthy(id)):
			JS.throw_error("Format #%d must have a name with alphanumeric characters" % (i + 1))
			return null
		if not (JS.truthy(JS.getp(format, "section"))):
			JS.setp(format, "section", section)
		if not (JS.truthy(JS.getp(format, "column"))):
			JS.setp(format, "column", column)
		if self.rulesetCache.has(id):
			JS.throw_error("Format #%d has a duplicate ID: '%s'" % [i + 1, id])
			return null
		JS.setp(format, "effectType", "Format")
		JS.setp(format, "baseRuleset", (JS.arr_slice(JS.getp(format, "ruleset")) if JS.truthy(JS.getp(format, "ruleset")) else []))
		for k in ["challengeShow", "searchShow", "tournamentShow"]:
			if JS.getp(format, k) == null:
				JS.setp(format, k, true)
		for k in ["bestOfDefault", "teraPreviewDefault", "itemClauseDefault"]:
			if JS.getp(format, k) == null:
				JS.setp(format, k, false)
		if (JS.getp(format, "mod") == null):
			JS.setp(format, "mod", "gen9")
		if not (JS.truthy(JS.getp(self.dex.dexes, JS.getp(format, "mod")))):
			continue   # formato de un mod aún no portado (Showdown lanzaría un error)
		self.checkDeprecated(format)
		var ruleset = PSFormat.new(format)
		self.rulesetCache.set_(id, ruleset)
		formatsList.append(ruleset)
	self.formatsListCache = formatsList
	return self

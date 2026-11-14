## Override de Nova: los alias salen de PSAliases (data/aliases.ts transpilado).
func loadAliases():
	if not self.isBase:
		return PSDexMod.Dex.loadAliases()
	if JS.truthy(self.aliases):
		return self.aliases
	var aliases_map = JSMap.new()
	for alias in PSAliases.Aliases:
		aliases_map.set_(alias, PSDexDataMod.toID(PSAliases.Aliases[alias]))
	self.aliases = aliases_map
	self.fuzzyAliases = JSMap.new()
	return self.aliases

## Override de Nova: los mods de Showdown (data/mods/*) se registran por nombre; sus datos
## se cargan en loadData (PSDexBridge).
## Solo los mods portados (PSModsRegistry.MODS); el resto de formatos no se cargan.

func includeMods():
	if not self.isBase:
		JS.throw_error("This must be called on the base Dex")
		return null
	if self.modsLoaded:
		return self
	for mod in PSModsRegistry.MODS:
		if not PSDexMod.dexes.has(mod):
			PSDexMod.dexes[mod] = PSModdedDex.new(mod)
	self.modsLoaded = true
	return self

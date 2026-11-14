## Override de Nova: en Showdown lee data/<archivo>.ts o data/mods/<mod>/<archivo>.ts.
## Aquí el mod base sale de los resources del Dex (PSDexBridge) y los mods de los módulos
## transpilados (PSModsRegistry). El resto de loadData (herencia, init) es el de Showdown.
func loadDataFile(basePath = null, dataType = null):
	if self.isBase:
		return PSDexBridge.base_table(dataType)
	return PSModsRegistry.table(self.currentMod, dataType)

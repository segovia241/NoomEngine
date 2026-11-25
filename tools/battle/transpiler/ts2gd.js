#!/usr/bin/env node
// Transpilador TypeScript (Pokémon Showdown) -> GDScript para el port nativo de Nova.
// Usa el type checker de TypeScript para decidir la traducción de cada expresión
// (acceso directo a miembros de clases conocidas, o helpers de JS.gd cuando el tipo
// es dinámico). Ver docs/BATTLE_PORT.md.
//
// Uso: node ts2gd.js [--ps ../../../../pokemon-showdown]
//      node ts2gd.js --perfil exportar --out <carpeta> [--raiz res://combate]
// El perfil «exportar» (docs/EXPORTAR_COMBATE.md, opción B) genera en <carpeta> un motor recortado a
// gen9customgame y gen9doublescustomgame, sin generadores de equipos aleatorios, sin mods, sin validador
// y sin guardado a mitad de combate, con las rutas res:// cambiadas a <raiz>. Sin --perfil, la salida de
// Nova (addons/nova_battle) no cambia.
'use strict';
const ts = require('typescript');
const fs = require('fs');
const path = require('path');

const args = {};
for (let i = 2; i < process.argv.length; i += 2) args[process.argv[i].replace(/^--/, '')] = process.argv[i + 1];
const PS = path.resolve(args.ps || path.join(__dirname, '../../../../pokemon-showdown'));
const ROOT = path.resolve(__dirname, '../../..');
// Perfil de exportación (ver la cabecera).
if (args.perfil && args.perfil !== 'exportar') throw new Error('Perfil desconocido: ' + args.perfil);
const EXPORT = args.perfil === 'exportar';
if (EXPORT && !args.out) throw new Error('--perfil exportar necesita --out <carpeta>');
const EXPORT_OUT = EXPORT ? path.resolve(args.out) : null;
const EXPORT_ROOT = (args.raiz || 'res://combate').replace(/\/+$/, '');
// Formatos que quedan en la exportación.
const EXPORT_FORMATS = new Set(['gen9customgame', 'gen9doublescustomgame']);
// Archivos de Showdown que no entran en la exportación.
const EXPORT_SKIP_FILES = /^(data\/random-battles\/|data\/mods\/[^/]+\/random-teams\.ts$|sim\/team-validator\.ts$|sim\/state\.ts$)/;
// Rutas de Nova -> rutas de la exportación (por orden: la más larga primero).
const EXPORT_PATHS = [
	['res://addons/nova_battle/', EXPORT_ROOT + '/'],
	['res://data/dex_mods', EXPORT_ROOT + '/dex_mods'],
	['res://data/dex', EXPORT_ROOT + '/dex_data'],
	['res://tools/battle/data/gen9/', EXPORT_ROOT + '/build_order/'],
];
function relocate(text) {
	for (const [a, b] of EXPORT_PATHS) text = text.split(a).join(b);
	return text;
}
const OUT_SIM = EXPORT ? path.join(EXPORT_OUT, 'sim/ps') : path.join(ROOT, 'addons/nova_battle/sim/ps');
const OUT_DEX = EXPORT ? path.join(EXPORT_OUT, 'dex') : path.join(ROOT, 'addons/nova_battle/dex');

// ---------------------------------------------------------------------------
// Qué se transpila
// ---------------------------------------------------------------------------
const SIM_FILES_ALL = [
	'sim/dex-data.ts', 'sim/dex-abilities.ts', 'sim/dex-items.ts', 'sim/dex-moves.ts', 'sim/dex-species.ts',
	'sim/dex-conditions.ts', 'sim/dex-formats.ts', 'sim/dex.ts', 'sim/field.ts', 'sim/side.ts', 'sim/pokemon.ts',
	'sim/battle-queue.ts', 'sim/battle-actions.ts', 'sim/battle.ts', 'sim/teams.ts',
	// IA de los bots y generador de equipos aleatorios
	'sim/team-validator.ts', 'sim/state.ts',
	'sim/tools/random-player-ai.ts', 'data/random-battles/gen9/teams.ts',
	'data/random-battles/gen8/teams.ts', 'data/random-battles/gen7/teams.ts', 'data/random-battles/gen6/teams.ts',
	'data/random-battles/gen5/teams.ts', 'data/random-battles/gen4/teams.ts', 'data/random-battles/gen3/teams.ts',
	'data/random-battles/gen2/teams.ts', 'data/random-battles/gen1/teams.ts',
	// Equipos de los mods con generador propio (Super Staff Bros, April Fools)
	'data/mods/gen9ssb/random-teams.ts', 'data/mods/afd/random-teams.ts',
	// Resto de generadores (data/random-battles/<mod>/teams.ts)
	...fs.readdirSync(path.join(PS, 'data/random-battles')).filter(d => !/^gen[1-9]$/.test(d) && fs.existsSync(path.join(PS, 'data/random-battles', d, 'teams.ts'))).sort().map(d => `data/random-battles/${d}/teams.ts`),
];
const SIM_FILES = EXPORT ? SIM_FILES_ALL.filter(f => !EXPORT_SKIP_FILES.test(f)) : SIM_FILES_ALL;
// JSON que se cargan con require(): se copian a addons/nova_battle/data/showdown/<ruta>.
const REQUIRED_JSON_DIR = EXPORT ? path.join(EXPORT_OUT, 'data/showdown') : path.join(ROOT, 'addons/nova_battle/data/showdown');
// Tablas de datos: archivo -> carpeta de resources / clase base del script por entrada.
const DATA_FILES = {
	'data/moves.ts': { table: 'moves', base: 'BattleMove' },
	'data/abilities.ts': { table: 'abilities', base: 'BattleAbility' },
	'data/items.ts': { table: 'items', base: 'BattleItem' },
	'data/conditions.ts': { table: 'conditions', base: 'BattleCondition' },
};
// Módulos de datos sin resources: se emiten como un único script con un diccionario.
const MODULE_DATA_FILES = {
	'data/tags.ts': 'PSTags',
	'data/aliases.ts': 'PSAliases',
	'data/rulesets.ts': 'PSRulesets',
	'config/formats.ts': 'PSFormatsList',
};
// Mods de Showdown (data/mods/<mod>/*.ts): datos con `inherit` y scripts que sobrescriben
// métodos del simulador. Se portan como módulos de datos (los learnsets los usa el
// validador de equipos).
// Todos los mods de data/mods (generaciones, juegos concretos y formatos especiales).
// En la exportación, ninguno: gen9 es el Dex base.
const MODS = EXPORT ? [] : fs.readdirSync(path.join(PS, 'data/mods')).filter(m => fs.statSync(path.join(PS, 'data/mods', m)).isDirectory()).sort();
const MOD_FILES = { abilities: 'Abilities', conditions: 'Conditions', items: 'Items', moves: 'Moves', pokedex: 'Pokedex',
	'formats-data': 'FormatsData', typechart: 'TypeChart', rulesets: 'Rulesets', scripts: 'Scripts', natures: 'Natures',
	learnsets: 'Learnsets' };
const modClass = (mod, file) => 'PSMod' + mod.charAt(0).toUpperCase() + mod.slice(1) + MOD_FILES[file];
for (const mod of MODS) {
	for (const file of Object.keys(MOD_FILES)) {
		const rel = `data/mods/${mod}/${file}.ts`;
		if (fs.existsSync(path.join(PS, rel))) MODULE_DATA_FILES[rel] = modClass(mod, file);
	}
}

// Clases/funciones que se escriben a mano en GDScript (sim/ps_hand/).
const HAND_WRITTEN = {
	'PRNG': 'PSPRNG', 'Utils': 'PSUtils', 'BattlePlayer': 'PSBattlePlayer',
};
// Métodos que se sustituyen por código escrito a mano (overrides/<Clase>.<método>.gd).
const OVERRIDE_DIR = path.join(__dirname, 'overrides');
const EFFECT_CLASSES = new Set(['BasicEffect', 'Condition', 'Ability', 'Item', 'DataMove', 'Species', 'Format', 'Nature', 'TypeInfo', 'Learnset']);
// Clases cuyos métodos pueden sustituir los mods (scripts.ts) o los formatos (format.battle...).
const OVERRIDABLE = new Set(['Battle', 'Pokemon', 'Side', 'Field', 'BattleActions', 'BattleQueue']);
// Miembros que no se transpilan (dependencias de Node, I/O...).
const SKIP_MEMBERS = new Set([
	'ModdedDex.loadTextFile', 'ModdedDex.loadTextData',
	'Battle.inspect',
	// Exportación: sin sim/state.ts (guardar a mitad de combate)
	...(EXPORT ? ['Battle.toJSON', 'Battle.fromJSON', 'Side.toJSON', 'Pokemon.toJSON', 'Field.toJSON'] : []),
]);

// Palabras que no pueden ser identificadores en GDScript (o chocan con nativos).
const GD_RESERVED = new Set(['and', 'as', 'assert', 'await', 'break', 'breakpoint', 'class', 'class_name', 'const',
	'continue', 'elif', 'else', 'enum', 'extends', 'for', 'func', 'if', 'in', 'is', 'match', 'namespace', 'not', 'null',
	'or', 'pass', 'preload', 'return', 'self', 'signal', 'static', 'super', 'trait', 'var', 'void', 'when', 'while', 'yield',
	'true', 'false', 'PI', 'TAU', 'INF', 'NAN', 'int', 'float', 'bool', 'String', 'Array', 'Dictionary', 'Object',
	'str', 'range', 'len', 'print', 'load', 'typeof', 'type_exists', 'char', 'ord', 'abs', 'min', 'max', 'floor', 'ceil',
	'round', 'sign', 'pow', 'sqrt', 'hash', 'seed', 'randi', 'randf', 'is_same', 'convert', 'inst_to_dict', 'tr', 'set',
	'get', 'free', 'call', 'connect', 'emit_signal', 'notification', 'get_class', 'is_class', 'callv', 'has_method',
	'get_script', 'set_script', 'duplicate', 'name', 'JS', 'Color', 'Vector2', 'Node', 'Resource', 'Callable',
	'Signal', 'RID', 'Transform', 'Basis', 'Plane', 'Rect2', 'AABB', 'Time', 'OS', 'Engine', 'Input', 'Math',
]);
// Miembros de clase (propiedades y métodos) que no pueden llamarse igual en GDScript:
// palabras clave y miembros nativos de Object. JS.gd aplica el MISMO mapa en el acceso
// dinámico (JS.getp/setp/call_method), así ambos caminos coinciden.
const MEMBER_RENAMES = new Map(['self', 'class', 'func', 'var', 'const', 'signal', 'static', 'extends', 'in', 'is', 'as',
	'not', 'and', 'or', 'match', 'when', 'enum', 'pass', 'return', 'break', 'continue', 'if', 'elif', 'else', 'for',
	'while', 'await', 'yield', 'super', 'void', 'assert', 'breakpoint', 'preload', 'class_name', 'namespace', 'trait',
	'get', 'set', 'free', 'call', 'callv', 'connect', 'disconnect', 'emit_signal', 'notification', 'get_class',
	'is_class', 'has_method', 'to_string', 'script', 'get_script', 'set_script', 'tr', 'null', 'true', 'false',
	'PI', 'TAU', 'INF', 'NAN'].map(n => [n, n + '_']));

// ---------------------------------------------------------------------------
// Programa TypeScript
// ---------------------------------------------------------------------------
const configPath = path.join(PS, 'tsconfig.json');
const cfg = ts.readConfigFile(configPath, ts.sys.readFile);
const parsed = ts.parseJsonConfigFileContent(cfg.config, ts.sys, PS);
const rootNames = [...SIM_FILES, ...Object.keys(DATA_FILES), ...Object.keys(MODULE_DATA_FILES), 'sim/global-types.ts', 'sim/global-variables.d.ts']
	.map(f => path.join(PS, f)).filter(f => fs.existsSync(f));
const options = { ...parsed.options, noEmit: true, incremental: false, typeRoots: [path.join(PS, 'node_modules/@types')] };
const program = ts.createProgram(rootNames, options);
const checker = program.getTypeChecker();

const warnings = [];
function warn(node, msg) {
	const sf = node.getSourceFile();
	const { line } = sf.getLineAndCharacterOfPosition(node.getStart());
	warnings.push(`${path.relative(PS, sf.fileName)}:${line + 1}: ${msg}`);
}

// ---------------------------------------------------------------------------
// Registro de clases transpiladas
// ---------------------------------------------------------------------------
const classes = new Map();       // ts.Symbol -> {name, gdName, decl, file}
const moduleClassOf = new Map(); // archivo -> nombre del script de módulo
const moduleMembers = new Map(); // ts.Symbol (top-level no clase) -> "PSModulo.nombre"

function gdModuleName(file) {
	// sim/teams.ts -> PSTeamsMod; data/random-battles/gen9/teams.ts -> PSRandomBattlesGen9TeamsMod
	const rel = file.startsWith('sim/') ? path.basename(file, '.ts') : file.replace(/^data\//, '').replace(/\.ts$/, '');
	const base = rel.replace(/(^|[-_./])(\w)/g, (_, a, c) => c.toUpperCase());
	return 'PS' + base + 'Mod';
}

// Nombre de clase GDScript único: si dos archivos declaran la misma clase (p. ej. MoveCounter en
// gen9 y gen8bdsp), la segunda lleva como sufijo la carpeta de su archivo.
const usedClassNames = new Set();
function uniqueClassName(name, file) {
	let gd = 'PS' + name;
	if (usedClassNames.has(gd)) {
		const dir = path.basename(path.dirname(file));
		gd += dir.charAt(0).toUpperCase() + dir.slice(1).replace(/[^A-Za-z0-9]/g, '');
	}
	usedClassNames.add(gd);
	return gd;
}
for (const f of SIM_FILES) {
	const sf = program.getSourceFile(path.join(PS, f));
	if (!sf) throw new Error('No se encontró ' + f);
	moduleClassOf.set(sf.fileName, gdModuleName(f));
	for (const st of sf.statements) {
		if (ts.isClassDeclaration(st) && st.name) {
			const sym = checker.getSymbolAtLocation(st.name);
			classes.set(sym, { name: st.name.text, gdName: uniqueClassName(st.name.text, f), decl: st, file: f });
		} else if (ts.isFunctionDeclaration(st) && st.name) {
			moduleMembers.set(checker.getSymbolAtLocation(st.name), gdModuleName(f) + '.' + safeName(st.name.text));
		} else if (ts.isVariableStatement(st)) {
			for (const d of st.declarationList.declarations) {
				const ce = d.initializer && ts.isNewExpression(d.initializer) && ts.isClassExpression(skipParensEarly(d.initializer.expression)) ? skipParensEarly(d.initializer.expression) : null;
				if (ce) {
					const cname = ce.name ? ce.name.text : d.name.text;
					const csym = ce.name ? checker.getSymbolAtLocation(ce.name) : checker.getTypeAtLocation(ce).symbol;
					classes.set(csym, { name: cname, gdName: uniqueClassName(cname, f), decl: ce, file: f });
				}
				if (ts.isIdentifier(d.name)) {
					const sym = checker.getSymbolAtLocation(d.name);
					// `export const Dex = new ModdedDex()` y similares: estáticos del módulo
					moduleMembers.set(sym, gdModuleName(f) + '.' + safeName(d.name.text));
				}
			}
		}
	}
}
function skipParensEarly(n) { while (n && ts.isParenthesizedExpression(n)) n = n.expression; return n; }
// Funciones y constantes auxiliares de los módulos de datos (no las tablas exportadas).
function registerDataModuleHelpers() {
	for (const [file, cls] of Object.entries(MODULE_DATA_FILES)) {
		const sf = program.getSourceFile(path.join(PS, file));
		if (!sf) continue;
		for (const st of sf.statements) {
			if (ts.isFunctionDeclaration(st) && st.name) moduleMembers.set(checker.getSymbolAtLocation(st.name), `${cls}.${safeName(st.name.text)}`);
			else if (ts.isVariableStatement(st)) {
				for (const d of st.declarationList.declarations) {
					const init = d.initializer && skipParensEarly(d.initializer);
					const isTable = init && (ts.isObjectLiteralExpression(init) || ts.isArrayLiteralExpression(init)) && st.modifiers?.some(m => m.kind === ts.SyntaxKind.ExportKeyword);
					if (ts.isIdentifier(d.name) && !isTable) moduleMembers.set(checker.getSymbolAtLocation(d.name), `${cls}.${safeName(d.name.text)}`);
				}
			}
		}
	}
}

// Nombres de clase GDScript de las clases transpiladas.
const classByName = new Map([...classes.values()].map(c => [c.name, c]));
registerDataModuleHelpers();

function safeName(n) {
	if (GD_RESERVED.has(n)) return n + '_';
	if (n.startsWith('$')) return 'S' + n.slice(1);
	return n;
}

function resolveSymbol(sym) {
	if (sym && sym.flags & ts.SymbolFlags.Alias) {
		try { return checker.getAliasedSymbol(sym); } catch { return sym; }
	}
	return sym;
}

function classInfoOfSymbol(sym) {
	sym = resolveSymbol(sym);
	return sym ? classes.get(sym) : undefined;
}

// ¿El miembro `name` está declarado en una clase transpilada de la cadena de `type`?
function knownClassMember(type, name) {
	if (!type) return null;
	if (type.isUnion()) {
		const parts = type.types.filter(t => !(t.flags & (ts.TypeFlags.Null | ts.TypeFlags.Undefined)));
		// Uniones de varias clases (p. ej. Effect = Ability | Item | Move | Condition...):
		// en Showdown a veces son objetos literales con cast (`{id: ''} as Effect`), así que
		// el acceso es dinámico.
		if (parts.length !== 1) return null;
		type = parts[0];
	}
	// El receptor tiene que ser una instancia de una clase transpilada (no una interfaz o
	// Partial<Clase>: esos valores son diccionarios de datos en tiempo de ejecución).
	if (type.isTypeParameter && type.isTypeParameter()) type = checker.getBaseConstraintOfType(type) || type;
	const tsym = type.getSymbol && type.getSymbol();
	const rtsym = tsym && resolveSymbol(tsym);
	if (!rtsym || !classes.has(rtsym)) return null;
	// Las clases de "efecto" (BasicEffect y derivadas: Condition, Ability, Item, DataMove,
	// Species, Format...) se intercambian en ejecución más de lo que dicen los tipos
	// (casts, reglas usadas como condiciones...): acceso dinámico.
	if (EFFECT_CLASSES.has(classes.get(rtsym).name)) return null;
	const prop = checker.getPropertyOfType(type, name);
	if (!prop) return null;
	for (const d of prop.declarations || []) {
		const parent = d.parent;
		if (parent && (ts.isClassDeclaration(parent) || ts.isClassExpression(parent))) {
			const info = parent.name ? classInfoOfSymbol(checker.getSymbolAtLocation(parent.name)) : [...classes.values()].find(c => c.decl === parent);
			if (info && !SKIP_MEMBERS.has(info.name + '.' + name)) {
				const kind = (ts.isMethodDeclaration(d)) ? 'method' : (ts.isGetAccessor(d) || ts.isSetAccessor(d)) ? 'accessor' : 'property';
				const isStatic = (ts.getCombinedModifierFlags(d) & ts.ModifierFlags.Static) !== 0;
				return { kind, isStatic, cls: info, decl: d };
			}
		}
	}
	return null;
}

// ---------------------------------------------------------------------------
// Utilidades de tipos
// ---------------------------------------------------------------------------
function typeOf(node) {
	try { return checker.getTypeAtLocation(node); } catch { return undefined; }
}
function stripNull(t) {
	if (t && t.isUnion()) {
		const parts = t.types.filter(x => !(x.flags & (ts.TypeFlags.Null | ts.TypeFlags.Undefined | ts.TypeFlags.Void)));
		if (parts.length === 1) return parts[0];
	}
	return t;
}
function everyPart(t, pred) {
	if (!t) return false;
	if (t.isUnion()) return t.types.every(x => (x.flags & (ts.TypeFlags.Null | ts.TypeFlags.Undefined)) ? false : pred(x));
	return pred(t);
}
function everyNonNullPart(t, pred) {
	if (!t) return false;
	if (t.isUnion()) {
		const parts = t.types.filter(x => !(x.flags & (ts.TypeFlags.Null | ts.TypeFlags.Undefined | ts.TypeFlags.Void)));
		return parts.length > 0 && parts.every(pred);
	}
	return pred(t);
}
const F = ts.TypeFlags;
function isStringT(t) { return everyPart(t, x => !!(x.flags & (F.StringLike))); }
function isNumberT(t) { return everyPart(t, x => !!(x.flags & (F.NumberLike))); }
function isBoolT(t) { return everyPart(t, x => !!(x.flags & F.BooleanLike)); }
function isArrayT(t) { return everyNonNullPart(t, x => checker.isArrayType(x) || checker.isTupleType(x) || (x.symbol && x.symbol.name === 'ReadonlyArray')); }
function isNamed(t, name) { return everyNonNullPart(t, x => x.symbol && x.symbol.name === name); }
function maybeNullish(t) {
	if (!t) return true;
	if (t.flags & (F.Any | F.Unknown | F.Null | F.Undefined | F.Void)) return true;
	if (t.isUnion()) return t.types.some(x => x.flags & (F.Null | F.Undefined | F.Void | F.Any | F.Unknown));
	return false;
}
// Tipos cuyo valor puede ser "falso" de forma distinta en GDScript: arrays (vacío),
// diccionarios (vacío), null de JS (centinela) o any.
function needsTruthy(t) {
	if (!t) return true;
	if (t.flags & (F.Any | F.Unknown)) return true;
	if (isBoolT(t)) return false;
	if (isStringT(t) && !maybeNullish(t)) return false;
	if (isNumberT(t) && !maybeNullish(t)) return false;
	return true;
}

// ---------------------------------------------------------------------------
// Emisor
// ---------------------------------------------------------------------------
class Ctx {
	constructor(opts) {
		Object.assign(this, { thisName: 'self', inClass: null, boxed: new Set(), renames: new Map(), usedNames: new Set(), pre: [], loops: [], tmp: 0, isStatic: false }, opts);
	}
	temp(prefix = '_t') { return `${prefix}${++this.tmp}`; }
}

const IND = '\t';

function lit(s) { return JSON.stringify(s).replace(/\$/g, '$'); }

// Declaraciones de variables locales: nombre GDScript único por función.
function localName(ctx, declNode, original) {
	const sym = checker.getSymbolAtLocation(declNode);
	let n = safeName(original);
	if (ctx.usedNames.has(n)) {
		let k = 2;
		while (ctx.usedNames.has(`${n}_${k}`)) k++;
		n = `${n}_${k}`;
	}
	ctx.usedNames.add(n);
	if (sym) ctx.renames.set(sym, n);
	return n;
}

function idRef(ctx, node) {
	const name = node.text;
	if (name === 'undefined') return 'null';
	if (name === 'NaN') return 'NAN';
	if (name === 'Infinity') return 'INF';
	const VALUE_GLOBALS = { Boolean: 'JS.truthy', Number: 'JS.to_num', String: 'JS.string', isNaN: 'JS.is_nan_', isDeepStrictEqual: 'JS.deep_equal', parseInt: 'JS.parse_int', Object: 'JS.OBJECT_CTOR' };
	if (VALUE_GLOBALS[name]) {
		const gsym = checker.getSymbolAtLocation(node);
		const local = gsym && gsym.declarations && gsym.declarations.some(d => (ts.isVariableDeclaration(d) || ts.isParameter(d)) && !d.getSourceFile().isDeclarationFile);
		if (!local) return VALUE_GLOBALS[name];
	}
	let sym = checker.getSymbolAtLocation(node);
	// Shorthand `{foo}` -> símbolo del valor
	if (sym && node.parent && ts.isShorthandPropertyAssignment(node.parent)) sym = checker.getShorthandAssignmentValueSymbol(node.parent) || sym;
	const rsym = resolveSymbol(sym);
	if (sym && ctx.renames.has(sym)) {
		const n = ctx.renames.get(sym);
		return ctx.boxed.has(sym) ? `${n}[0]` : n;
	}
	if (rsym && classes.has(rsym)) return classes.get(rsym).gdName;
	if (rsym && moduleMembers.has(rsym)) return moduleMembers.get(rsym);
	if (rsym && (rsym.flags & ts.SymbolFlags.ValueModule) && rsym.valueDeclaration && moduleClassOf.has(rsym.valueDeclaration.getSourceFile?.().fileName)) {
		return moduleClassOf.get(rsym.valueDeclaration.getSourceFile().fileName);
	}
	if (HAND_WRITTEN[name]) return HAND_WRITTEN[name];
	// Globales de Node / de sim/global-variables.d.ts
	const NODE_GLOBALS = { Dex: 'PSDexMod.Dex', toID: 'PSDexDataMod.toID', global: 'JS.global_obj', require: 'JS.require', TeamValidator: 'JS.NULL', Config: 'JS.NULL', FS: 'PSUtils.FS', __dirname: '""' };
	if (name === 'FS' && rsym && rsym.declarations && rsym.declarations.some(d => path.relative(PS, d.getSourceFile().fileName).startsWith('lib'))) return NODE_GLOBALS.FS;
	if (NODE_GLOBALS[name] !== undefined && (!rsym || !rsym.declarations || rsym.declarations.every(d => d.getSourceFile().isDeclarationFile))) return NODE_GLOBALS[name];
	if (rsym && rsym.declarations) {
		for (const d of rsym.declarations) {
			const rel = path.relative(PS, d.getSourceFile().fileName);
			if (MODULE_DATA_FILES[rel] && ts.isVariableDeclaration(d)) return MODULE_DATA_FILES[rel] + '.' + d.name.text;
		}
	}
	if (rsym && rsym.declarations) {
		for (const d of rsym.declarations) {
			const sf = d.getSourceFile().fileName;
			if (moduleClassOf.has(sf) && (ts.isFunctionDeclaration(d) || ts.isVariableDeclaration(d)) && d.parent && (ts.isSourceFile(d.parent) || ts.isSourceFile(d.parent.parent?.parent))) {
				return moduleClassOf.get(sf) + '.' + safeName(name);
			}
		}
	}
	return safeName(name);
}

// --- expresiones -------------------------------------------------------------

function cond(ctx, node) {
	// Expresión en contexto booleano.
	node = skipParens(node);
	if (ts.isPrefixUnaryExpression(node) && node.operator === ts.SyntaxKind.ExclamationToken) {
		return `not (${cond(ctx, node.operand)})`;
	}
	if (ts.isBinaryExpression(node)) {
		const op = node.operatorToken.kind;
		if (op === ts.SyntaxKind.AmpersandAmpersandToken || op === ts.SyntaxKind.BarBarToken) {
			const and = op === ts.SyntaxKind.AmpersandAmpersandToken;
			const lc = cond(ctx, node.left);
			const r = lazySub(ctx, node.right, cond);
			if (!r.pre) return `((${lc}) ${and ? 'and' : 'or'} (${r.e}))`;
			return lowerLazy(ctx, `(${lc})`, x => and ? x : `not ${x}`, r);
		}
	}
	const e = expr(ctx, node);
	const t = typeOf(node);
	if (isComparison(node) || nativeTruthy(t)) return e;
	return `JS.truthy(${e})`;
}

// La veracidad de GDScript coincide con la de JS para texto, números, booleanos, null,
// undefined y objetos de clase. Difiere en arrays y diccionarios (vacíos son verdaderos en JS).
function nativeTruthy(t) {
	if (!t) return false;
	if (t.flags & (F.Any | F.Unknown)) return false;
	const parts = t.isUnion() ? t.types : [t];
	return parts.every(x => {
		// Números no: NaN es falso en JS y verdadero en GDScript.
		if (x.flags & (F.StringLike | F.BooleanLike | F.Null | F.Undefined | F.Void)) return true;
		const sym = x.getSymbol && x.getSymbol();
		return !!(sym && classes.has(resolveSymbol(sym)));
	});
}

function isComparison(node) {
	node = skipParens(node);
	if (ts.isBinaryExpression(node)) {
		return [ts.SyntaxKind.EqualsEqualsEqualsToken, ts.SyntaxKind.ExclamationEqualsEqualsToken, ts.SyntaxKind.EqualsEqualsToken,
			ts.SyntaxKind.ExclamationEqualsToken, ts.SyntaxKind.LessThanToken, ts.SyntaxKind.GreaterThanToken,
			ts.SyntaxKind.LessThanEqualsToken, ts.SyntaxKind.GreaterThanEqualsToken, ts.SyntaxKind.InstanceOfKeyword,
			ts.SyntaxKind.InKeyword].includes(node.operatorToken.kind);
	}
	if (ts.isPrefixUnaryExpression(node) && node.operator === ts.SyntaxKind.ExclamationToken) return true;
	return false;
}

function skipParens(node) {
	while (ts.isParenthesizedExpression(node) || ts.isAsExpression(node) || ts.isNonNullExpression(node) || ts.isTypeAssertionExpression(node) || (ts.isSatisfiesExpression && ts.isSatisfiesExpression(node))) node = node.expression;
	return node;
}

// ¿Se puede evaluar dos veces sin efectos secundarios?
function isPure(node) {
	node = skipParens(node);
	if (ts.isIdentifier(node) || node.kind === ts.SyntaxKind.ThisKeyword || ts.isLiteralExpression(node)) return true;
	if (ts.isPropertyAccessExpression(node)) return isPure(node.expression);
	if (ts.isElementAccessExpression(node)) return isPure(node.expression) && isPure(node.argumentExpression);
	return false;
}

// Lista de expresiones en el orden de evaluación de JS. Una expresión puede necesitar
// pre-sentencias (temporales de ||, ?:, ++...) que se emiten ANTES de la línea que la usa; si
// eso le pasa a un elemento, los anteriores con efectos (llamadas) se guardan antes en
// temporales, en su orden. Si no, `{teraType: sample(a), item: sample(b) || ""}` sortearía el
// objeto antes que el teratipo (el || va a un temporal previo) y cambiaría la secuencia aleatoria.
// specs: [{emit: () => texto, pure: bool}]
function orderedExprs(ctx, specs) {
	const items = specs.map(sp => {
		const start = ctx.pre.length;
		const e = sp.emit();
		return { e, pure: sp.pure, start, end: ctx.pre.length };
	});
	let lastPre = -1;
	items.forEach((it, i) => { if (it.end > it.start) lastPre = i; });
	let shift = 0;
	for (let j = 0; j < lastPre; j++) {
		const it = items[j];
		if (it.pure) continue;
		const t = ctx.temp();
		ctx.pre.splice(it.end + shift, 0, `var ${t} = ${it.e}`);
		shift++;
		it.e = t;
	}
	return items.map(it => it.e);
}

function exprSpecs(ctx, nodes) {
	return nodes.map(n => ({ emit: () => expr(ctx, n), pure: isPure(n) }));
}

// Valor reutilizable: si no es puro, se guarda en un temporal (pre-sentencia).
function hoist(ctx, node) {
	const e = expr(ctx, node);
	if (isPure(node)) return e;
	const t = ctx.temp();
	ctx.pre.push(`var ${t} = ${e}`);
	return t;
}

// --- encadenamiento opcional: a?.b.c(d) se anula entero si `a` es null/undefined ---
function isOpt(ctx, n) { return !!n.questionDotToken && !(ctx.handledOpt && ctx.handledOpt.has(n)); }

function innermostOptional(ctx, node) {
	let n = node;
	let found = null;
	while (n && (ts.isPropertyAccessExpression(n) || ts.isElementAccessExpression(n) || ts.isCallExpression(n) || ts.isNonNullExpression(n))) {
		if (isOpt(ctx, n)) found = n;
		n = n.expression;
	}
	return found;
}

function optChain(ctx, node, link) {
	if (!ctx.handledOpt) ctx.handledOpt = new Set();
	if (!ctx.optBase) ctx.optBase = new Map();
	// En `f?.()` la base es la propia función; en `a?.b` / `a?.[k]` es `a`.
	const baseNode = link.expression;
	const base = hoist(ctx, baseNode);
	ctx.handledOpt.add(link);
	ctx.optBase.set(baseNode, base);
	const sub = subCtx(ctx);
	const e = expr(sub, node);
	ctx.tmp = Math.max(ctx.tmp, sub.tmp);
	if (!impurePre(sub.pre)) {
		ctx.pre.push(...sub.pre);
		return `(null if JS.nullish(${base}) else ${e})`;
	}
	const t = ctx.temp();
	ctx.pre.push(`var ${t} = null`, `if not JS.nullish(${base}):`, ...sub.pre.map(l => indentBlock(l, 1)), `${IND}${t} = ${e}`);
	return t;
}

function expr(ctx, node) {
	if (ctx.optBase && ctx.optBase.has(node)) return ctx.optBase.get(node);
	const k = node.kind;
	if (k === ts.SyntaxKind.PropertyAccessExpression || k === ts.SyntaxKind.ElementAccessExpression || k === ts.SyntaxKind.CallExpression) {
		const link = innermostOptional(ctx, node);
		if (link) return optChain(ctx, node, link);
	}
	switch (k) {
	case ts.SyntaxKind.ParenthesizedExpression:
		return `(${expr(ctx, node.expression)})`;
	case ts.SyntaxKind.AsExpression:
	case ts.SyntaxKind.NonNullExpression:
	case ts.SyntaxKind.TypeAssertionExpression:
	case ts.SyntaxKind.SatisfiesExpression:
		return expr(ctx, node.expression);
	case ts.SyntaxKind.NumericLiteral: {
		const v = Number(node.text);
		if (Number.isInteger(v) && Math.abs(v) < 2 ** 53) return String(v);
		return String(v).includes('e') || String(v).includes('.') ? String(v) : String(v) + '.0';
	}
	case ts.SyntaxKind.StringLiteral:
	case ts.SyntaxKind.NoSubstitutionTemplateLiteral:
		return lit(node.text);
	case ts.SyntaxKind.TemplateExpression: {
		const parts = [];
		if (node.head.text) parts.push(lit(node.head.text));
		for (const span of node.templateSpans) {
			const t = typeOf(span.expression);
			const e = expr(ctx, span.expression);
			parts.push(isStringT(t) && !maybeNullish(t) ? e : `JS.string(${e})`);
			if (span.literal.text) parts.push(lit(span.literal.text));
		}
		return parts.length ? `(${parts.join(' + ')})` : '""';
	}
	case ts.SyntaxKind.RegularExpressionLiteral: {
		const m = /^\/(.*)\/([a-z]*)$/s.exec(node.text);
		return `JS.regex(${lit(m[1])}, ${lit(m[2])})`;
	}
	case ts.SyntaxKind.TrueKeyword: return 'true';
	case ts.SyntaxKind.FalseKeyword: return 'false';
	case ts.SyntaxKind.NullKeyword: return 'JS.NULL';
	case ts.SyntaxKind.ThisKeyword: return ctx.thisName;
	case ts.SyntaxKind.SuperKeyword: return 'super';
	case ts.SyntaxKind.Identifier: return idRef(ctx, node);
	case ts.SyntaxKind.ArrayLiteralExpression: {
		if (node.elements.some(ts.isSpreadElement)) {
			// `[...a]` crea un array NUEVO (JS.iter devuelve el mismo array: hay que copiar)
			const parts = orderedExprs(ctx, node.elements.map(e => ts.isSpreadElement(e)
				? { emit: () => `JS.iter(${expr(ctx, e.expression)})`, pure: isPure(e.expression) }
				: { emit: () => `[${expr(ctx, e)}]`, pure: isPure(e) }));
			return `([] + ${parts.join(' + ')})`;
		}
		return `[${orderedExprs(ctx, node.elements.map(e => e.kind === ts.SyntaxKind.OmittedExpression
			? { emit: () => 'null', pure: true } : { emit: () => expr(ctx, e), pure: isPure(e) })).join(', ')}]`;
	}
	case ts.SyntaxKind.ObjectLiteralExpression: return objectLiteral(ctx, node);
	case ts.SyntaxKind.PropertyAccessExpression: return propAccess(ctx, node);
	case ts.SyntaxKind.ElementAccessExpression: return elemAccess(ctx, node);
	case ts.SyntaxKind.CallExpression: return callExpr(ctx, node);
	case ts.SyntaxKind.NewExpression: return newExpr(ctx, node);
	case ts.SyntaxKind.PrefixUnaryExpression: return prefixUnary(ctx, node);
	case ts.SyntaxKind.PostfixUnaryExpression: {
		// x++ como valor: el valor previo.
		const target = node.operand;
		const t = ctx.temp();
		ctx.pre.push(`var ${t} = ${expr(ctx, target)}`);
		ctx.pre.push(assign(ctx, target, `${t} ${node.operator === ts.SyntaxKind.PlusPlusToken ? '+' : '-'} 1`));
		return t;
	}
	case ts.SyntaxKind.BinaryExpression: return binary(ctx, node);
	case ts.SyntaxKind.ConditionalExpression: {
		const c = cond(ctx, node.condition);
		const a = lazySub(ctx, node.whenTrue);
		const b = lazySub(ctx, node.whenFalse);
		if (!a.pre && !b.pre) return `(${a.e} if ${c} else ${b.e})`;
		const t = ctx.temp();
		ctx.pre.push(`var ${t} = null`, `if ${c}:`, ...(a.pre || []).map(l => indentBlock(l, 1)), `${IND}${t} = ${a.e}`,
			'else:', ...(b.pre || []).map(l => indentBlock(l, 1)), `${IND}${t} = ${b.e}`);
		return t;
	}
	case ts.SyntaxKind.TypeOfExpression:
		return `JS.type_of(${expr(ctx, node.expression)})`;
	case ts.SyntaxKind.DeleteExpression: {
		const target = skipParens(node.expression);
		if (ts.isPropertyAccessExpression(target)) return `JS.del(${expr(ctx, target.expression)}, ${lit(target.name.text)})`;
		if (ts.isElementAccessExpression(target)) return `JS.del(${expr(ctx, target.expression)}, ${expr(ctx, target.argumentExpression)})`;
		warn(node, 'delete no soportado');
		return 'true';
	}
	case ts.SyntaxKind.ArrowFunction:
	case ts.SyntaxKind.FunctionExpression:
		return lambda(ctx, node);
	case ts.SyntaxKind.SpreadElement:
		return `JS.iter(${expr(ctx, node.expression)})`;
	case ts.SyntaxKind.VoidExpression:
		ctx.pre.push(expr(ctx, node.expression));
		return 'null';
	case ts.SyntaxKind.ClassExpression:
		warn(node, 'class expression no soportada');
		return 'null';
	}
	warn(node, 'expresión no soportada: ' + ts.SyntaxKind[k]);
	return `null # TODO ${ts.SyntaxKind[k]}`;
}

function objectLiteral(ctx, node) {
	// Primero las claves y los valores en orden (orderedExprs), luego se arma el literal.
	const specs = [];
	const shape = [];   // por propiedad: {spread} | {key}
	for (const p of node.properties) {
		if (ts.isSpreadAssignment(p)) {
			specs.push({ emit: () => expr(ctx, p.expression), pure: isPure(p.expression) });
			shape.push({ spread: true });
			continue;
		}
		let keySpec = null;
		if (p.name && ts.isComputedPropertyName(p.name)) keySpec = { emit: () => `JS.key(${expr(ctx, p.name.expression)})`, pure: isPure(p.name.expression) };
		const keyLit = p.name && !ts.isComputedPropertyName(p.name) ? lit(p.name.text) : null;
		let val;
		if (ts.isPropertyAssignment(p)) val = { emit: () => expr(ctx, p.initializer), pure: isPure(p.initializer) };
		else if (ts.isShorthandPropertyAssignment(p)) val = { emit: () => idRef(ctx, p.name), pure: true };
		else if (ts.isMethodDeclaration(p)) val = { emit: () => lambda(ctx, p, true), pure: true };
		else if (ts.isGetAccessor(p)) val = { emit: () => `${lambda(ctx, p, true)}.call()`, pure: false };
		else { warn(p, 'propiedad de objeto no soportada'); continue; }
		if (keySpec) specs.push(keySpec);
		specs.push(val);
		shape.push({ computed: !!keySpec, keyLit });
	}
	const vals = orderedExprs(ctx, specs);
	const groups = [];
	let cur = [];
	let k = 0;
	for (const sh of shape) {
		if (sh.spread) {
			if (cur.length) groups.push(`{${cur.join(', ')}}`);
			cur = [];
			groups.push(vals[k++]);
			continue;
		}
		const key = sh.computed ? vals[k++] : sh.keyLit;
		cur.push(`${key}: ${vals[k++]}`);
	}
	if (!groups.length) return `{${cur.join(', ')}}`;
	if (cur.length) groups.push(`{${cur.join(', ')}}`);
	return `JS.merge([${groups.join(', ')}])`;
}

// Nombre GDScript de un miembro de clase.
function memberName(n) {
	if (MEMBER_RENAMES.has(n)) return MEMBER_RENAMES.get(n);
	if (n.startsWith('$')) return 'S' + n.slice(1);
	return n;
}

const MATH = { floor: 'JS.floor_', ceil: 'JS.ceil_', round: 'JS.round_', trunc: 'JS.trunc_', max: 'JS.max_', min: 'JS.min_', abs: 'absf', sqrt: 'sqrt', log: 'log', pow: 'pow', sign: 'signf', exp: 'exp' };

function propAccess(ctx, node, forCall = false) {
	const obj = node.expression;
	const name = node.name.text;
	// Encadenamiento opcional a?.b
	if (isOpt(ctx, node)) {
		const o = hoist(ctx, obj);
		return `(null if JS.nullish(${o}) else ${propOn(ctx, node, o, obj, name)})`;
	}
	// import * as Data from './dex-data': Data.X
	if (ts.isIdentifier(obj)) {
		const osym = checker.getSymbolAtLocation(obj);
		if (osym && (osym.flags & ts.SymbolFlags.Alias) && resolveSymbol(osym).flags & ts.SymbolFlags.ValueModule) {
			const msym = resolveSymbol(checker.getSymbolAtLocation(node.name));
			if (msym && classes.has(msym)) return classes.get(msym).gdName;
			if (msym && moduleMembers.has(msym)) return moduleMembers.get(msym);
		}
		if (obj.text === 'Math' && MATH[name]) return MATH[name];
		if (HAND_WRITTEN[obj.text] && !checker.getSymbolAtLocation(obj)?.declarations?.some(d => ts.isParameter(d) || ts.isVariableDeclaration(d) && !d.getSourceFile().fileName.includes('lib/'))) {
			return `${HAND_WRITTEN[obj.text]}.${memberName(name)}`;
		}
	}
	// Math.PI, Number.MAX_SAFE_INTEGER...
	if (ts.isIdentifier(obj)) {
		if (obj.text === 'Math' && name === 'PI') return 'PI';
		if (obj.text === 'Math' && name === 'E') return 'exp(1.0)';
		if (obj.text === 'Number' && name === 'MAX_SAFE_INTEGER') return '9007199254740991';
		if (obj.text === 'Number' && name === 'MIN_SAFE_INTEGER') return '-9007199254740991';
	}
	return propOn(ctx, node, expr(ctx, obj), obj, name);
}

// Tipo del receptor; si viene de un cast (`x as Side`) no es fiable.
function recvType(objNode) {
	let n = objNode;
	while (ts.isParenthesizedExpression(n) || ts.isNonNullExpression(n)) n = n.expression;
	if (ts.isAsExpression(n) || ts.isTypeAssertionExpression(n)) return undefined;
	return typeOf(objNode);
}

function propOn(ctx, node, o, objNode, name) {
	const t = recvType(objNode);
	// Acceso estático a una clase transpilada
	const sym = objNode.kind === ts.SyntaxKind.ThisKeyword ? null : resolveSymbol(checker.getSymbolAtLocation(objNode));
	if (sym && classes.has(sym)) return `${classes.get(sym).gdName}.${memberName(name)}`;
	if (isStringT(t) && !maybeNullish(t)) {
		// Variable de un for-of: los tipos de los JSON de Showdown no siempre son ciertos
		// (factory-sets: `moves` es string[] según el tipo pero contiene arrays de variantes).
		const vsym = ts.isIdentifier(objNode) ? checker.getSymbolAtLocation(objNode) : null;
		const fromForOf = vsym?.valueDeclaration && ts.isVariableDeclaration(vsym.valueDeclaration) &&
			vsym.valueDeclaration.parent?.parent && ts.isForOfStatement(vsym.valueDeclaration.parent.parent);
		if (name === 'length') return fromForOf ? `JS.getp(${o}, "length")` : `${o}.length()`;
	}
	if (isArrayT(t) && !maybeNullish(t)) {
		if (name === 'length') return `${o}.size()`;
	}
	if ((isNamed(t, 'Map') || isNamed(t, 'Set')) && name === 'size') return `${o}.size`;
	const m = knownClassMember(t, name);
	if (m && !maybeNullish(t)) {
		if (m.kind === 'method') return `Callable(${o}, ${lit(memberName(name))})`;
		return `${o}.${memberName(name)}`;
	}
	if (m && m.kind !== 'method') return `${o}.${memberName(name)}`;
	return `JS.getp(${o}, ${lit(name)})`;
}

function elemAccess(ctx, node) {
	const obj = node.expression;
	const t = recvType(obj);
	let o = expr(ctx, obj);
	if (isOpt(ctx, node)) {
		o = hoist(ctx, obj);
		return `(null if JS.nullish(${o}) else ${elemOn(ctx, node, o, t)})`;
	}
	return elemOn(ctx, node, o, t);
}

function elemOn(ctx, node, o, t) {
	const arg = node.argumentExpression;
	const at = typeOf(arg);
	if (isArrayT(t) && isNumberT(at) && !maybeNullish(t)) return `JS.getp(${o}, ${expr(ctx, arg)})`;
	if (ts.isStringLiteral(arg) && knownClassMember(t, arg.text)) return `${o}.${memberName(arg.text)}`;
	return `JS.getp(${o}, ${expr(ctx, arg)})`;
}

// Asignación a un destino (identificador, propiedad, elemento, destructuring).
function assign(ctx, target, valueExpr) {
	target = skipParens(target);
	if (ts.isIdentifier(target)) return `${idRef(ctx, target)} = ${valueExpr}`;
	if (ts.isPropertyAccessExpression(target)) {
		const t = recvType(target.expression);
		const o = expr(ctx, target.expression);
		const name = target.name.text;
		const sym = target.expression.kind === ts.SyntaxKind.ThisKeyword ? null : resolveSymbol(checker.getSymbolAtLocation(target.expression));
		if (sym && classes.has(sym)) return `${classes.get(sym).gdName}.${memberName(name)} = ${valueExpr}`;
		if (isArrayT(t) && name === 'length') return `${o}.resize(${valueExpr})`;
		const m = knownClassMember(t, name);
		if (m && m.kind !== 'method') return `${o}.${memberName(name)} = ${valueExpr}`;
		return `JS.setp(${o}, ${lit(name)}, ${valueExpr})`;
	}
	if (ts.isElementAccessExpression(target)) {
		const t = recvType(target.expression);
		const o = expr(ctx, target.expression);
		const arg = target.argumentExpression;
		if (ts.isStringLiteral(arg) && knownClassMember(t, arg.text)) return `${o}.${memberName(arg.text)} = ${valueExpr}`;
		return `JS.setp(${o}, ${expr(ctx, arg)}, ${valueExpr})`;
	}
	if (ts.isArrayLiteralExpression(target)) {
		const tmp = ctx.temp();
		const lines = [`var ${tmp} = ${valueExpr}`];
		target.elements.forEach((el, i) => {
			if (el.kind === ts.SyntaxKind.OmittedExpression) return;
			lines.push(assign(ctx, el, `JS.getp(${tmp}, ${i})`));
		});
		return lines.join('\n');
	}
	warn(target, 'destino de asignación no soportado: ' + ts.SyntaxKind[target.kind]);
	return `pass # TODO asignación`;
}

function binary(ctx, node) {
	const op = node.operatorToken.kind;
	const L = node.left, R = node.right;
	const S = ts.SyntaxKind;
	switch (op) {
	case S.EqualsToken: {
		// Asignación como expresión: se emite antes y se devuelve el destino.
		const v = expr(ctx, R);
		ctx.pre.push(assign(ctx, L, v));
		return expr(ctx, L);
	}
	case S.PlusEqualsToken: case S.MinusEqualsToken: case S.AsteriskEqualsToken: case S.SlashEqualsToken:
	case S.PercentEqualsToken: case S.BarBarEqualsToken: case S.AmpersandAmpersandEqualsToken: case S.QuestionQuestionEqualsToken:
	case S.BarEqualsToken: case S.AmpersandEqualsToken: case S.LessThanLessThanEqualsToken: case S.GreaterThanGreaterThanEqualsToken:
	case S.GreaterThanGreaterThanGreaterThanEqualsToken: case S.AsteriskAsteriskEqualsToken: case S.CaretEqualsToken: {
		ctx.pre.push(compoundAssign(ctx, node));
		return expr(ctx, L);
	}
	case S.AmpersandAmpersandToken: {
		const t = typeOf(node);
		if (isBoolT(t)) {
			const lc = cond(ctx, L);
			const r = lazySub(ctx, R, cond);
			if (!r.pre) return `((${lc}) and (${r.e}))`;
			return lowerLazy(ctx, lc, x => x, r);
		}
		const l = hoist(ctx, L);
		const r = lazySub(ctx, R);
		if (!r.pre) return `(${r.e} if ${truthyOf(ctx, L, l)} else ${l})`;
		return lowerLazy(ctx, l, x => truthyOf(ctx, L, x), r);
	}
	case S.BarBarToken: {
		const t = typeOf(node);
		if (isBoolT(t) && isBoolT(typeOf(L))) {
			const lc = cond(ctx, L);
			const r = lazySub(ctx, R, cond);
			if (!r.pre) return `((${lc}) or (${r.e}))`;
			return lowerLazy(ctx, lc, x => `not ${x}`, r);
		}
		const l = hoist(ctx, L);
		const r = lazySub(ctx, R);
		if (!r.pre) return `(${l} if ${truthyOf(ctx, L, l)} else ${r.e})`;
		return lowerLazy(ctx, l, x => `not ${truthyOf(ctx, L, x)}`, r);
	}
	case S.QuestionQuestionToken: {
		const l = hoist(ctx, L);
		const r = lazySub(ctx, R);
		if (!r.pre) return `(${r.e} if JS.nullish(${l}) else ${l})`;
		return lowerLazy(ctx, l, x => `JS.nullish(${x})`, r);
	}
	case S.EqualsEqualsEqualsToken: case S.ExclamationEqualsEqualsToken: {
		const neg = op === S.ExclamationEqualsEqualsToken;
		return equality(ctx, L, R, neg, true);
	}
	case S.EqualsEqualsToken: case S.ExclamationEqualsToken: {
		const neg = op === S.ExclamationEqualsToken;
		return equality(ctx, L, R, neg, false);
	}
	case S.PlusToken: {
		const lt = typeOf(L), rt = typeOf(R);
		const l = expr(ctx, L), r = expr(ctx, R);
		// Un acceso por índice puede ser undefined aunque el tipo diga number (undefined + 1 = NaN)
		const idx = n => ts.isElementAccessExpression(skipParens(n));
		if (isNumberT(lt) && isNumberT(rt) && !maybeNullish(lt) && !maybeNullish(rt) && !idx(L) && !idx(R)) return `(${l} + ${r})`;
		if ((isStringT(lt) && !maybeNullish(lt)) && (isStringT(rt) && !maybeNullish(rt))) return `(${l} + ${r})`;
		if (isStringT(lt) || isStringT(rt)) return `(${strOf(l, lt)} + ${strOf(r, rt)})`;
		return `JS.add(${l}, ${r})`;
	}
	case S.MinusToken: return `(${numOf(ctx, L)} - ${numOf(ctx, R)})`;
	case S.AsteriskToken: return `(${numOf(ctx, L)} * ${numOf(ctx, R)})`;
	case S.SlashToken: return `JS.div(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.PercentToken: return `JS.mod(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.AsteriskAsteriskToken: return `JS.num(pow(${expr(ctx, L)}, ${expr(ctx, R)}))`;
	case S.LessThanToken: return `(${cmpOf(ctx, L)} < ${cmpOf(ctx, R)})`;
	case S.GreaterThanToken: return `(${cmpOf(ctx, L)} > ${cmpOf(ctx, R)})`;
	case S.LessThanEqualsToken: return `(${cmpOf(ctx, L)} <= ${cmpOf(ctx, R)})`;
	case S.GreaterThanEqualsToken: return `(${cmpOf(ctx, L)} >= ${cmpOf(ctx, R)})`;
	case S.GreaterThanGreaterThanGreaterThanToken: return `JS.urshift(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.GreaterThanGreaterThanToken: return `JS.rshift(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.LessThanLessThanToken: return `JS.lshift(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.AmpersandToken: return `JS.bit_and(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.BarToken: return `JS.bit_or(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.CaretToken: return `JS.bit_xor(${expr(ctx, L)}, ${expr(ctx, R)})`;
	case S.InstanceOfKeyword: {
		const sym = resolveSymbol(checker.getSymbolAtLocation(R));
		if (sym && classes.has(sym)) return `(${expr(ctx, L)} is ${classes.get(sym).gdName})`;
		if (ts.isIdentifier(R) && R.text === 'Array') return `(${expr(ctx, L)} is Array)`;
		if (ts.isIdentifier(R) && R.text === 'Map') return `(${expr(ctx, L)} is JSMap)`;
		if (ts.isIdentifier(R) && R.text === 'Set') return `(${expr(ctx, L)} is JSSet)`;
		if (ts.isIdentifier(R) && R.text === 'RegExp') return `(${expr(ctx, L)} is JSRegExp)`;
		if (ts.isIdentifier(R) && R.text === 'Function') return `(JS.type_of(${expr(ctx, L)}) == "function")`;
		warn(node, 'instanceof ' + R.getText());
		return 'false';
	}
	case S.InKeyword: return `JS.has_key(${expr(ctx, R)}, ${expr(ctx, L)})`;
	case S.CommaToken: {
		ctx.pre.push(expr(ctx, L));
		return expr(ctx, R);
	}
	}
	warn(node, 'operador no soportado: ' + S[op]);
	return 'null';
}

// ¿Las pre-sentencias tienen efectos? (las definiciones de lambdas `var _fN = func` no).
function impurePre(pre) {
	return pre.some(l => !/^var _f\d+ = func\(/.test(l));
}

// Evalúa `node` en un subcontexto. Si necesita pre-sentencias con efectos, el llamador
// debe ejecutarlas solo en la rama correspondiente (cortocircuito de JS).
function lazySub(ctx, node, fn = expr) {
	const sub = subCtx(ctx);
	const e = fn(sub, node);
	ctx.tmp = Math.max(ctx.tmp, sub.tmp);
	if (!impurePre(sub.pre)) {
		ctx.pre.push(...sub.pre);
		return { e, pre: null };
	}
	return { e, pre: sub.pre };
}

// `tmp = L; if <guard(tmp)>: pre_R; tmp = R` -> devuelve tmp.
function lowerLazy(ctx, leftExpr, guard, right) {
	const t = ctx.temp();
	ctx.pre.push(`var ${t} = ${leftExpr}`);
	ctx.pre.push(`if ${guard(t)}:`, ...right.pre.map(l => indentBlock(l, 1)), `${IND}${t} = ${right.e}`);
	return t;
}

function strOf(e, t) { return (isStringT(t) && !maybeNullish(t)) ? e : `JS.string(${e})`; }
function numOf(ctx, n) {
	const t = typeOf(n);
	const e = expr(ctx, n);
	return (isNumberT(t) && !maybeNullish(t) && !ts.isElementAccessExpression(skipParens(n))) ? e : `JS.to_num(${e})`;
}
function cmpOf(ctx, n) {
	const t = typeOf(n);
	const e = expr(ctx, n);
	const k = skipParens(n);
	if (isStringT(t) && !maybeNullish(t) && !ts.isElementAccessExpression(k)) return e;
	// Solo es seguro dejarlo nativo si no puede ser undefined en ejecución: literales,
	// variables locales, llamadas y aritmética (los accesos a índices/propiedades pueden
	// serlo aunque TypeScript diga `number`; en JS `undefined >= 2` es false).
	if (isNumberT(t) && !maybeNullish(t)) {
		if (ts.isNumericLiteral(k) || ts.isCallExpression(k)) return e;
		if (ts.isPrefixUnaryExpression(k) && ts.isNumericLiteral(k.operand)) return e;
		if (ts.isIdentifier(k)) return e;
		if (ts.isBinaryExpression(k) && [ts.SyntaxKind.PlusToken, ts.SyntaxKind.MinusToken, ts.SyntaxKind.AsteriskToken, ts.SyntaxKind.SlashToken, ts.SyntaxKind.PercentToken].includes(k.operatorToken.kind)) return e;
		if (ts.isPropertyAccessExpression(k) && k.name.text === 'length') return e;
	}
	return `JS.to_num(${e})`;
}
function truthyOf(ctx, node, e) {
	const t = typeOf(node);
	if (nativeTruthy(t)) return `(${e})`;
	return `JS.truthy(${e})`;
}

function equality(ctx, L, R, neg, strict) {
	const isNullLit = n => skipParens(n).kind === ts.SyntaxKind.NullKeyword;
	const isUndef = n => ts.isIdentifier(skipParens(n)) && skipParens(n).text === 'undefined';
	let res;
	if (isNullLit(R) || isNullLit(L)) {
		const other = isNullLit(R) ? L : R;
		res = strict ? `JS.is_null(${expr(ctx, other)})` : `JS.nullish(${expr(ctx, other)})`;
	} else if (isUndef(R) || isUndef(L)) {
		const other = isUndef(R) ? L : R;
		res = strict ? `(${expr(ctx, other)} == null)` : `JS.nullish(${expr(ctx, other)})`;
	} else if (skipParens(L).kind === ts.SyntaxKind.TypeOfExpression && ts.isStringLiteral(skipParens(R))) {
		res = `(JS.type_of(${expr(ctx, skipParens(L).expression)}) == ${lit(skipParens(R).text)})`;
	} else {
		const lt = typeOf(L), rt = typeOf(R);
		const l = expr(ctx, L), r = expr(ctx, R);
		// `==` nativo solo con un literal de texto y el otro lado tipado como texto: en
		// GDScript comparar tipos distintos (int == bool, String == int) es un error en
		// ejecución, y los tipos de TypeScript no lo garantizan.
		const strLit = (n) => ts.isStringLiteral(skipParens(n)) || ts.isNoSubstitutionTemplateLiteral(skipParens(n));
		if ((strLit(R) && isStringT(lt)) || (strLit(L) && isStringT(rt))) res = `(${l} == ${r})`;
		else res = strict ? `JS.seq(${l}, ${r})` : `JS.leq(${l}, ${r})`;
	}
	return neg ? `(not ${res})` : res;
}

function compoundAssign(ctx, node) {
	const S = ts.SyntaxKind;
	const op = node.operatorToken.kind;
	const L = node.left;
	const cur = expr(ctx, L);
	const R = node.right;
	let v;
	switch (op) {
	case S.PlusEqualsToken: {
		const lt = typeOf(L), rt = typeOf(R);
		const r = expr(ctx, R);
		if (isNumberT(lt) && isNumberT(rt) && !maybeNullish(lt) && !maybeNullish(rt)) v = `${cur} + ${r}`;
		else if (isStringT(lt) && isStringT(rt) && !maybeNullish(rt)) v = `${cur} + ${r}`;
		else if (isStringT(lt) || isStringT(rt)) v = `${strOf(cur, lt)} + ${strOf(r, rt)}`;
		else v = `JS.add(${cur}, ${r})`;
		break;
	}
	case S.MinusEqualsToken: v = `${numOf(ctx, L)} - ${numOf(ctx, R)}`; break;
	case S.AsteriskEqualsToken: v = `${numOf(ctx, L)} * ${numOf(ctx, R)}`; break;
	case S.SlashEqualsToken: v = `JS.div(${cur}, ${expr(ctx, R)})`; break;
	case S.PercentEqualsToken: v = `JS.mod(${cur}, ${expr(ctx, R)})`; break;
	case S.BarEqualsToken: v = `JS.bit_or(${cur}, ${expr(ctx, R)})`; break;
	case S.AmpersandEqualsToken: v = `JS.bit_and(${cur}, ${expr(ctx, R)})`; break;
	case S.CaretEqualsToken: v = `JS.bit_xor(${cur}, ${expr(ctx, R)})`; break;
	case S.LessThanLessThanEqualsToken: v = `JS.lshift(${cur}, ${expr(ctx, R)})`; break;
	case S.GreaterThanGreaterThanEqualsToken: v = `JS.rshift(${cur}, ${expr(ctx, R)})`; break;
	case S.GreaterThanGreaterThanGreaterThanEqualsToken: v = `JS.urshift(${cur}, ${expr(ctx, R)})`; break;
	case S.AsteriskAsteriskEqualsToken: v = `JS.num(pow(${cur}, ${expr(ctx, R)}))`; break;
	case S.BarBarEqualsToken: {
		const sub = new Ctx({ ...ctx, pre: [] });
		Object.setPrototypeOf(sub, Ctx.prototype);
		const r = expr(sub, R);
		const lines = [`if not ${truthyOf(ctx, L, cur)}:`, ...sub.pre.map(l => IND + l), IND + assign(ctx, L, r)];
		ctx.tmp = sub.tmp;
		return lines.join('\n');
	}
	case S.AmpersandAmpersandEqualsToken: {
		return `if ${truthyOf(ctx, L, cur)}:\n${IND}${assign(ctx, L, expr(ctx, R))}`;
	}
	case S.QuestionQuestionEqualsToken: {
		return `if JS.nullish(${cur}):\n${IND}${assign(ctx, L, expr(ctx, R))}`;
	}
	}
	return assign(ctx, L, v);
}

function prefixUnary(ctx, node) {
	const S = ts.SyntaxKind;
	switch (node.operator) {
	case S.ExclamationToken: return `(not ${cond(ctx, node.operand)})`;
	case S.MinusToken: {
		if (ts.isNumericLiteral(node.operand)) return '-' + expr(ctx, node.operand);
		return `(-${numOf(ctx, node.operand)})`;
	}
	case S.PlusToken: return `JS.to_num(${expr(ctx, node.operand)})`;
	case S.TildeToken: return `JS.bit_xor(${expr(ctx, node.operand)}, -1)`;
	case S.PlusPlusToken: case S.MinusMinusToken: {
		ctx.pre.push(assign(ctx, node.operand, `${numOf(ctx, node.operand)} ${node.operator === S.PlusPlusToken ? '+' : '-'} 1`));
		return expr(ctx, node.operand);
	}
	}
	warn(node, 'unario no soportado');
	return 'null';
}

function argList(ctx, argsNodes) {
	if (argsNodes.some(ts.isSpreadElement)) {
		const parts = orderedExprs(ctx, argsNodes.map(a => ts.isSpreadElement(a)
			? { emit: () => `JS.iter(${expr(ctx, a.expression)})`, pure: isPure(a.expression) }
			: { emit: () => `[${expr(ctx, a)}]`, pure: isPure(a) }));
		return { spread: true, text: parts.join(' + ') };
	}
	const parts = orderedExprs(ctx, exprSpecs(ctx, argsNodes));
	return { spread: false, text: parts.join(', '), list: `[${parts.join(', ')}]` };
}

function arrList(ctx, argsNodes) {
	const a = argList(ctx, argsNodes);
	return a.spread ? `(${a.text})` : `[${a.text}]`;
}

function newExpr(ctx, node) {
	const callee = node.expression;
	const args = node.arguments || [];
	const sym = resolveSymbol(checker.getSymbolAtLocation(callee));
	if (sym && classes.has(sym)) {
		const a = argList(ctx, args);
		if (a.spread) return `${classes.get(sym).gdName}.new.callv(${a.text})`;
		return `${classes.get(sym).gdName}.new(${a.text})`;
	}
	if (ts.isIdentifier(callee)) {
		const n = callee.text;
		if (n === 'Map') return `JSMap.new(${args.length ? expr(ctx, args[0]) : ''})`;
		if (n === 'Set') return `JSSet.new(${args.length ? expr(ctx, args[0]) : ''})`;
		if (/Error$/.test(n)) return `JS.error(${args.length ? expr(ctx, args[0]) : '""'}, ${lit(n)})`;
		if (n === 'Array') return `JS.new_array(${arrList(ctx, args)})`;
		if (n === 'RegExp') return `JS.regex(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
		if (HAND_WRITTEN[n]) return `${HAND_WRITTEN[n]}.new(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
	}
	if (callee.getText() === 'Utils.Multiset') return `PSMultiset.new(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
	// Constructor dinámico (p. ej. `new this.Foo(...)`) o clase escrita a mano.
	const c = expr(ctx, callee);
	return `${c}.new(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
}

// --- llamadas ------------------------------------------------------------------

function callExpr(ctx, node) {
	const callee = skipParens(node.expression);
	const args = node.arguments;
	const optionalCall = isOpt(ctx, node);

	if (callee.kind === ts.SyntaxKind.SuperKeyword) {
		return `super(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
	}
	if (ts.isPropertyAccessExpression(callee) || ts.isElementAccessExpression(callee)) {
		const objNode = callee.expression;
		const name = ts.isPropertyAccessExpression(callee) ? callee.name.text : (ts.isStringLiteral(callee.argumentExpression) ? callee.argumentExpression.text : null);
		// Globales: Math, Object, JSON, Array, Number, String
		if (ts.isIdentifier(objNode) && name) {
			const g = globalCall(ctx, objNode.text, name, args, node);
			if (g !== undefined) return g;
			const nsym = checker.getSymbolAtLocation(objNode);
			if (nsym && (nsym.flags & ts.SymbolFlags.Alias) && resolveSymbol(nsym).flags & ts.SymbolFlags.ValueModule) {
				const msym = resolveSymbol(checker.getSymbolAtLocation(callee.name));
				if (msym && moduleMembers.has(msym)) return `${moduleMembers.get(msym)}(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
			}
			if (HAND_WRITTEN[objNode.text]) {
				const a = argList(ctx, args);
				const fn = `${HAND_WRITTEN[objNode.text]}.${memberName(name)}`;
				return a.spread ? `${fn}.callv(${a.text})` : `${fn}(${a.text})`;
			}
		}
		if (callee.kind === ts.SyntaxKind.PropertyAccessExpression && callee.expression.kind === ts.SyntaxKind.SuperKeyword) {
			return `super.${memberName(name)}(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
		}
		if (name) {
			const objT = typeOf(objNode);
			// f.call(thisArg, ...args) / f.apply(thisArg, args) sobre funciones
			if ((name === 'call' || name === 'apply') && isFunctionType(objT)) {
				// función de módulo con parámetro `this` (static func f(this_, ...))
				if (ts.isIdentifier(objNode)) {
					const fsym = checker.getSymbolAtLocation(objNode);
					const decl = fsym?.declarations?.find(d => ts.isFunctionDeclaration(d));
					if (decl && moduleMembers.has(fsym) && decl.parameters.some(pp => ts.isIdentifier(pp.name) && pp.name.text === 'this')) {
						if (name === 'call') return `${moduleMembers.get(fsym)}(${orderedExprs(ctx, exprSpecs(ctx, args)).join(', ')})`;
						return `${moduleMembers.get(fsym)}.callv([${args.length ? expr(ctx, args[0]) : 'null'}] + JS.iter(${args[1] ? expr(ctx, args[1]) : '[]'}))`;
					}
				}
				const f = (isOpt(ctx, callee) || isOpt(ctx, node)) ? hoist(ctx, objNode) : expr(ctx, objNode);
				const thisArg = args.length ? expr(ctx, args[0]) : 'null';
				const rest = name === 'call' ? arrList(ctx, args.slice(1)) : (args[1] ? `JS.iter(${expr(ctx, args[1])})` : '[]');
				const res = `JS.call_fn(${f}, ${thisArg}, ${rest})`;
				return (isOpt(ctx, callee) || isOpt(ctx, node)) ? `(null if JS.nullish(${f}) else ${res})` : res;
			}
			if (name === 'bind' && isFunctionType(objT)) return expr(ctx, objNode);
			let o;
			if (isOpt(ctx, callee)) {
				o = hoist(ctx, objNode);
				return `(null if JS.nullish(${o}) else ${methodCall(ctx, node, objNode, o, name, args)})`;
			}
			const res = methodCall(ctx, node, objNode, null, name, args);
			return optionalCall ? wrapOptional(ctx, node, callee, res) : res;
		}
		if (ts.isElementAccessExpression(callee) && callee.argumentExpression.getText() === 'Symbol.iterator') return `JS.iter(${expr(ctx, objNode)})`;
		// o[expr](args)
		const o = hoist(ctx, objNode);
		return `JS.call_method(${o}, JS.key(${expr(ctx, callee.argumentExpression)}), ${arrList(ctx, args)})`;
	}
	// Llamada a identificador
	if (ts.isIdentifier(callee)) {
		const n = callee.text;
		const sym = resolveSymbol(checker.getSymbolAtLocation(callee));
		if (n === 'require' && args.length === 1) {
			const a0 = skipParens(args[0]);
			const dir = path.dirname(path.relative(PS, node.getSourceFile().fileName));
			if (ts.isStringLiteral(a0) || ts.isNoSubstitutionTemplateLiteral(a0)) {
				const rel = path.normalize(path.join(dir, a0.text)).replace(/\\/g, '/');
				if (rel.endsWith('.json')) copyJson(rel);
				return `JS.require(${lit(rel)})`;
			}
			// Ruta calculada: relativa al archivo
			return `JS.require(JS.resolve_path(${lit(dir)}, ${expr(ctx, a0)}))`;
		}
		const builtin = globalFunction(ctx, n, args, sym);
		if (builtin !== undefined) return builtin;
		if (sym && moduleMembers.has(sym) && sym.declarations?.some(d => ts.isFunctionDeclaration(d))) {
			const a = argList(ctx, args);
			return a.spread ? `${moduleMembers.get(sym)}.callv(${a.text})` : `${moduleMembers.get(sym)}(${a.text})`;
		}
		const f = expr(ctx, callee);
		const res = `JS.invoke(${f}, ${arrList(ctx, args)})`;
		if (optionalCall) return `(null if JS.nullish(${f}) else ${res})`;
		return res;
	}
	const f = hoist(ctx, callee);
	const res = `JS.invoke(${f}, ${arrList(ctx, args)})`;
	return optionalCall ? `(null if JS.nullish(${f}) else ${res})` : res;
}

function copyJson(rel) {
	const src = path.join(PS, rel);
	const dst = path.join(REQUIRED_JSON_DIR, rel);
	fs.mkdirSync(path.dirname(dst), { recursive: true });
	fs.copyFileSync(src, dst);
}

function wrapOptional(ctx, node, callee, res) {
	if (!isOpt(ctx, node)) return res;
	const f = expr(ctx, callee);
	return `(null if JS.nullish(${f}) else ${res})`;
}

function isFunctionType(t) {
	t = stripNull(t);
	if (!t) return false;
	if (t.flags & F.Any) return true;
	return checker.getSignaturesOfType(t, ts.SignatureKind.Call).length > 0;
}

function methodCall(ctx, node, objNode, oPre, name, args) {
	const t = recvType(objNode);
	const o = oPre || expr(ctx, objNode);
	const A = () => orderedExprs(ctx, exprSpecs(ctx, args));
	const sym = objNode.kind === ts.SyntaxKind.ThisKeyword ? null : resolveSymbol(checker.getSymbolAtLocation(objNode));
	// Método estático de una clase transpilada
	if (sym && classes.has(sym)) {
		const a = argList(ctx, args);
		const fn = `${classes.get(sym).gdName}.${memberName(name)}`;
		return a.spread ? `${fn}.callv(${a.text})` : `${fn}(${a.text})`;
	}
	const strT = isStringT(t) && !maybeNullish(t);
	const arrT = isArrayT(t) && !maybeNullish(t);
	if (strT) {
		const s = stringMethod(ctx, o, name, args);
		if (s !== undefined) return s;
	}
	if (arrT) {
		const s = arrayMethod(ctx, o, name, args, objNode);
		if (s !== undefined) return s;
	}
	if (isNamed(t, 'Map') || isNamed(t, 'Set')) {
		const n = name === 'get' ? 'get_' : name === 'set' ? 'set_' : name;
		return `${o}.${n}(${A().join(', ')})`;
	}
	if (isNamed(t, 'RegExp')) {
		if (name === 'test') return `${o}.test(${A()[0]})`;
		if (name === 'exec') return `${o}.exec(${A()[0]})`;
	}
	const m = knownClassMember(t, name);
	if (m && m.kind === 'method' && !maybeNullish(t)) {
		const a = argList(ctx, args);
		return a.spread ? `${o}.callv(${lit(memberName(name))}, ${a.text})` : `${o}.${memberName(name)}(${a.text})`;
	}
	if (m && m.kind !== 'method') {
		// Propiedad que contiene una función
		return `JS.call_fn(${o}.${memberName(name)}, ${o}, ${arrList(ctx, args)})`;
	}
	if (m && m.kind === 'method') {
		const a = argList(ctx, args);
		return a.spread ? `${o}.callv(${lit(memberName(name))}, ${a.text})` : `${o}.${memberName(name)}(${a.text})`;
	}
	return `JS.call_method(${o}, ${lit(name)}, ${arrList(ctx, args)})`;
}

function stringMethod(ctx, o, name, args) {
	const a = args.map(x => expr(ctx, x));
	switch (name) {
	case 'toLowerCase': return `${o}.to_lower()`;
	case 'toUpperCase': return `${o}.to_upper()`;
	case 'trim': return `${o}.strip_edges()`;
	case 'startsWith': return a.length > 1 ? `JS.starts_with(${o}, ${a.join(', ')})` : `${o}.begins_with(${a[0]})`;
	case 'endsWith': return `${o}.ends_with(${a[0]})`;
	case 'includes': return `${o}.contains(${a[0]})`;
	case 'indexOf': return a.length > 1 ? `JS.str_index_of(${o}, ${a.join(', ')})` : `${o}.find(${a[0]})`;
	case 'lastIndexOf': return `${o}.rfind(${a[0]})`;
	case 'slice': return `JS.str_slice(${o}, ${a.join(', ')})`;
	case 'substr': return `JS.substr(${o}, ${a.join(', ')})`;
	case 'substring': return `JS.substring(${o}, ${a.join(', ')})`;
	case 'charAt': return `JS.char_at(${o}, ${a[0]})`;
	case 'charCodeAt': return `JS.char_code_at(${o}, ${a[0] || 0})`;
	case 'split': return `JS.split(${o}, ${a.join(', ')})`;
	case 'replace': return `JS.replace(${o}, ${a.join(', ')})`;
	case 'replaceAll': return `JS.replace_all(${o}, ${a.join(', ')})`;
	case 'repeat': return `${o}.repeat(${a[0]})`;
	case 'padStart': return `JS.pad_start(${o}, ${a.join(', ')})`;
	case 'padEnd': return `JS.pad_end(${o}, ${a.join(', ')})`;
	case 'match': return `${a[0]}.match_all(${o})`;
	case 'toString': case 'valueOf': return o;
	case 'concat': return `(${[o, ...a.map(x => `JS.string(${x})`)].join(' + ')})`;
	case 'trimStart': return `${o}.strip_edges(true, false)`;
	case 'trimEnd': return `${o}.strip_edges(false, true)`;
	case 'localeCompare': return `${o}.casecmp_to(${a[0]})`;
	}
	return undefined;
}

function arrayMethod(ctx, o, name, args, objNode) {
	// Callbacks en línea: se emiten como lambdas.
	const a = () => args.map(x => expr(ctx, x));
	switch (name) {
	case 'push': {
		const aa = argList(ctx, args);
		if (aa.spread) return `JS.push(${o}, ${aa.text})`;
		if (args.length === 1 && ts.isExpressionStatement(objNode.parent?.parent?.parent ?? {})) return `${o}.append(${aa.text})`;
		return `JS.push(${o}, [${aa.text}])`;
	}
	case 'pop': return `${o}.pop_back()`;
	case 'shift': return `${o}.pop_front()`;
	case 'unshift': return `JS.unshift(${o}, ${arrList(ctx, args)})`;
	case 'slice': return `JS.arr_slice(${o}${args.length ? ', ' + a().join(', ') : ''})`;
	case 'splice': {
		const head = args.slice(0, 2).map(x => expr(ctx, x));
		const items = arrList(ctx, args.slice(2));   // admite ...spread
		return `JS.splice(${o}, ${head[0] ?? 0}, ${head[1] ?? 'null'}, ${items})`;
	}
	case 'indexOf': return `JS.index_of(${o}, ${a().join(', ')})`;
	case 'lastIndexOf': return `JS.last_index_of(${o}, ${a()[0]})`;
	case 'includes': return `JS.includes(${o}, ${a()[0]})`;
	case 'join': return `JS.join(${o}${args.length ? ', ' + a()[0] : ''})`;
	case 'map': return `JS.map(${o}, ${a()[0]})`;
	case 'filter': return `JS.filter(${o}, ${a()[0]})`;
	case 'some': return `JS.some(${o}, ${a()[0]})`;
	case 'every': return `JS.every(${o}, ${a()[0]})`;
	case 'find': return `JS.find(${o}, ${a()[0]})`;
	case 'findIndex': return `JS.find_index(${o}, ${a()[0]})`;
	case 'forEach': return `JS.for_each(${o}, ${a()[0]})`;
	case 'reduce': return `JS.reduce(${o}, ${a().join(', ')})`;
	case 'concat': return `JS.concat(${o}, ${arrList(ctx, args)})`;
	case 'sort': return `JS.sort(${o}${args.length ? ', ' + a()[0] : ''})`;
	case 'reverse': return `JS.call_method(${o}, "reverse", [])`;
	case 'fill': return `JS.fill(${o}, ${a()[0]})`;
	case 'entries': return `JS.entries_of(${o})`;
	case 'keys': return `range(${o}.size())`;
	case 'values': return o;
	case 'flat': return `JS.flat(${o})`;
	case 'toString': return `JS.string(${o})`;
	}
	return undefined;
}

function globalCall(ctx, g, name, args, node) {
	const a = () => args.map(x => expr(ctx, x));
	if (g === 'Math') {
		if (name === 'random') { warn(node, 'Math.random'); return 'randf()'; }
		if (MATH[name]) {
			const x = a();
			if (name === 'abs') return `JS.num(abs(${x[0]}))`;
			if (['sqrt', 'log', 'exp'].includes(name)) return `JS.num(${MATH[name]}(${x.join(', ')}))`;
			if (name === 'pow') return `JS.num(pow(${x.join(', ')}))`;
			if (name === 'sign') return `JS.num(signf(${x[0]}))`;
			if ((name === 'max' || name === 'min') && args.some(ts.isSpreadElement)) return `JS.${name}_.callv(${argList(ctx, args).text})`;
			return `${MATH[name]}(${x.join(', ')})`;
		}
	}
	if (g === 'Object') {
		switch (name) {
		case 'keys': return `JS.keys(${a()[0]})`;
		case 'values': return `JS.values(${a()[0]})`;
		case 'entries': return `JS.entries(${a()[0]})`;
		case 'assign': return `JS.assign(${a().join(', ')})`;
		case 'fromEntries': return `JS.from_entries(${a()[0]})`;
		case 'freeze': return a()[0];
		case 'create': return args.length && skipParens(args[0]).kind === ts.SyntaxKind.NullKeyword ? '{}' : `JS.deep_clone(${a()[0]})`;
		case 'getPrototypeOf': return a()[0];
		case 'getOwnPropertyNames': return `JS.keys(${a()[0]})`;
		}
	}
	if (g === 'JSON') {
		if (name === 'stringify') return `JS.json_stringify(${a().join(', ')})`;
		if (name === 'parse') return `JS.json_parse(${a()[0]})`;
	}
	if (g === 'Array') {
		if (name === 'isArray') return `(${a()[0]} is Array)`;
		if (name === 'from') return `JS.array_from(${a().join(', ')})`;
	}
	if (g === 'Number') {
		if (name === 'isInteger') return `JS.is_integer(${a()[0]})`;
		if (name === 'isNaN') return `JS.is_nan_(${a()[0]})`;
		if (name === 'isFinite') return `(not is_inf(float(JS.to_num(${a()[0]}))) and not JS.is_nan_(${a()[0]}))`;
		if (name === 'parseInt') return `JS.parse_int(${a().join(', ')})`;
		if (name === 'parseFloat') return `JS.parse_float(${a()[0]})`;
	}
	if (g === 'String' && name === 'fromCharCode') return `JS.from_char_code(${a().join(', ')})`;
	if (g === 'Date' && name === 'now') return 'Time.get_unix_time_from_system() * 1000.0';
	if (g === 'console') return `print(${a().map(x => `JS.string(${x})`).join(', ')})`;
	return undefined;
}

function globalFunction(ctx, n, args, sym) {
	const a = () => args.map(x => expr(ctx, x));
	// Solo si no es un símbolo local con ese nombre
	if (sym && sym.declarations && sym.declarations.some(d => (ts.isFunctionDeclaration(d) || ts.isVariableDeclaration(d) || ts.isParameter(d) || ts.isClassDeclaration(d)) && d.getSourceFile().fileName.startsWith(PS) && !d.getSourceFile().isDeclarationFile)) return undefined;
	switch (n) {
	case 'Number': return `JS.to_num(${a()[0] ?? 0})`;
	case 'String': return `JS.string(${a()[0] ?? '""'})`;
	case 'Boolean': return args.length ? `JS.truthy(${a()[0]})` : 'false';
	case 'parseInt': return `JS.parse_int(${a().join(', ')})`;
	case 'parseFloat': return `JS.parse_float(${a()[0]})`;
	case 'isNaN': return `JS.is_nan_(${a()[0]})`;
	case 'isFinite': return `(not is_inf(float(JS.to_num(${a()[0]}))) and not JS.is_nan_(${a()[0]}))`;
	case 'Array': return `JS.new_array(${arrList(ctx, args)})`;
	case 'Error': case 'TypeError': case 'RangeError': return args.length ? `JS.string(${a()[0]})` : '""';
	}
	return undefined;
}

// --- funciones / lambdas ------------------------------------------------------------

// Variables locales capturadas por closures y reasignadas: se encajonan ([valor]).
function findBoxed(fnNode) {
	const declared = new Map(); // sym -> declaring function node
	const boxed = new Set();
	const fnStack = [];
	const visit = (n) => {
		const isFn = ts.isFunctionLike(n) && n.body;
		if (isFn) fnStack.push(n);
		if ((ts.isVariableDeclaration(n) || ts.isParameter(n)) && ts.isIdentifier(n.name)) {
			const sym = checker.getSymbolAtLocation(n.name);
			if (sym) declared.set(sym, fnStack[fnStack.length - 1]);
		}
		if (ts.isBindingElement(n) && ts.isIdentifier(n.name)) {
			const sym = checker.getSymbolAtLocation(n.name);
			if (sym) declared.set(sym, fnStack[fnStack.length - 1]);
		}
		ts.forEachChild(n, visit);
		if (isFn) fnStack.pop();
	};
	visit(fnNode);
	// Asignaciones y referencias dentro de funciones anidadas
	const assignedAfterDecl = new Set();
	const capturedIn = new Map();
	const fn2 = [];
	const visit2 = (n) => {
		const isFn = ts.isFunctionLike(n) && n.body;
		if (isFn) fn2.push(n);
		if (ts.isIdentifier(n)) {
			const sym = checker.getSymbolAtLocation(n);
			if (sym && declared.has(sym)) {
				const owner = declared.get(sym);
				const cur = fn2[fn2.length - 1];
				if (cur !== owner) capturedIn.set(sym, true);
				const p = n.parent;
				const isWrite = (ts.isBinaryExpression(p) && p.left === n && p.operatorToken.kind >= ts.SyntaxKind.FirstAssignment && p.operatorToken.kind <= ts.SyntaxKind.LastAssignment)
					|| ((ts.isPrefixUnaryExpression(p) || ts.isPostfixUnaryExpression(p)) && (p.operator === ts.SyntaxKind.PlusPlusToken || p.operator === ts.SyntaxKind.MinusMinusToken));
				if (isWrite) assignedAfterDecl.add(sym);
			}
		}
		ts.forEachChild(n, visit2);
		if (isFn) fn2.pop();
	};
	visit2(fnNode);
	for (const sym of capturedIn.keys()) if (assignedAfterDecl.has(sym)) boxed.add(sym);
	return boxed;
}

function paramsOf(ctx, fn, prologue) {
	const ps = [];
	for (const p of fn.parameters) {
		if (ts.isIdentifier(p.name) && p.name.text === 'this') continue;
		if (p.dotDotDotToken) {
			const n = localName(ctx, p.name, p.name.text);
			ps.push(`...${n}`);
			continue;
		}
		if (!ts.isIdentifier(p.name)) {
			const tmp = ctx.temp('_p');
			ps.push(`${tmp} = null`);
			if (p.initializer) {
				const sub = subCtx(ctx);
				const v = expr(sub, p.initializer);
				prologue.push(`if ${tmp} == null:`, ...sub.pre.map(l => IND + l), `${IND}${tmp} = ${v}`);
			}
			destructure(ctx, p.name, tmp, prologue);
			continue;
		}
		const n = localName(ctx, p.name, p.name.text);
		const sym = checker.getSymbolAtLocation(p.name);
		ps.push(`${n} = null`);
		if (p.initializer) {
			const sub = subCtx(ctx);
			const v = expr(sub, p.initializer);
			prologue.push(`if ${n} == null:`);
			for (const l of sub.pre) prologue.push(IND + l);
			prologue.push(`${IND}${n} = ${v}`);
		}
		if (sym && ctx.boxed.has(sym)) prologue.push(`${n} = [${n}]`);
	}
	return ps;
}

function subCtx(ctx) {
	const c = Object.create(Ctx.prototype);
	Object.assign(c, ctx);
	c.pre = [];
	return c;
}

function lambda(ctx, fn, isObjectMethod = false) {
	// Se emite como variable local antes de la sentencia (lambda multilínea).
	const sub = Object.create(Ctx.prototype);
	Object.assign(sub, ctx, { pre: [], loops: [], inConstructor: false });
	if (fn.kind === ts.SyntaxKind.FunctionExpression || isObjectMethod) {
		// function() {} tiene su propio `this`: en Showdown solo aparece en datos (this = battle)
		if (ctx.dataMode) sub.thisName = ctx.thisName;
	}
	for (const s of findBoxed(fn)) sub.boxed.add(s);
	const prologue = [];
	const ps = paramsOf(sub, fn, prologue);
	let bodyLines;
	if (ts.isBlock(fn.body)) bodyLines = block(sub, fn.body.statements);
	else {
		const e = expr(sub, fn.body);
		bodyLines = [...sub.pre, `return ${e}`];
	}
	ctx.tmp = Math.max(ctx.tmp, sub.tmp);
	const all = [...prologue, ...bodyLines];
	if (!all.length) all.push('pass');
	const name = ctx.temp('_f');
	ctx.pre.push(`var ${name} = func(${ps.join(', ')}):\n${all.map(l => indentBlock(l, 1)).join('\n')}`);
	return name;
}

function indentBlock(text, n) {
	const pad = IND.repeat(n);
	return text.split('\n').map(l => (l.length ? pad + l : l)).join('\n');
}

function destructure(ctx, pattern, source, out) {
	if (ts.isObjectBindingPattern(pattern)) {
		for (const el of pattern.elements) {
			const key = el.propertyName ? el.propertyName.text : el.name.text;
			if (ts.isIdentifier(el.name)) {
				const n = localName(ctx, el.name, el.name.text);
				out.push(`var ${n} = JS.getp(${source}, ${lit(key)})`);
				if (el.initializer) out.push(`if ${n} == null: ${n} = ${expr(ctx, el.initializer)}`);
				const sym = checker.getSymbolAtLocation(el.name);
				if (sym && ctx.boxed.has(sym)) out.push(`${n} = [${n}]`);
			} else {
				const tmp = ctx.temp();
				out.push(`var ${tmp} = JS.getp(${source}, ${lit(key)})`);
				destructure(ctx, el.name, tmp, out);
			}
		}
		return;
	}
	if (ts.isArrayBindingPattern(pattern)) {
		pattern.elements.forEach((el, i) => {
			if (ts.isOmittedExpression(el)) return;
			if (el.dotDotDotToken) {
				const n = localName(ctx, el.name, el.name.text);
				out.push(`var ${n} = JS.arr_slice(JS.iter(${source}), ${i})`);
				return;
			}
			if (ts.isIdentifier(el.name)) {
				const n = localName(ctx, el.name, el.name.text);
				out.push(`var ${n} = JS.getp(${source}, ${i})`);
				if (el.initializer) out.push(`if ${n} == null: ${n} = ${expr(ctx, el.initializer)}`);
				const sym = checker.getSymbolAtLocation(el.name);
				if (sym && ctx.boxed.has(sym)) out.push(`${n} = [${n}]`);
			} else {
				const tmp = ctx.temp();
				out.push(`var ${tmp} = JS.getp(${source}, ${i})`);
				destructure(ctx, el.name, tmp, out);
			}
		});
	}
}

// --- sentencias ------------------------------------------------------------------

function block(ctx, statements) {
	const out = [];
	for (const s of statements) out.push(...stmt(ctx, s));
	return out;
}

function withPre(ctx, fn) {
	const saved = ctx.pre;
	ctx.pre = [];
	const main = fn();
	const pre = ctx.pre;
	ctx.pre = saved;
	return [...pre, ...(Array.isArray(main) ? main : [main])];
}

function bodyOf(ctx, s) {
	const lines = ts.isBlock(s) ? block(ctx, s.statements) : stmt(ctx, s);
	return lines.length ? lines : ['pass'];
}

function ind(lines) { return lines.map(l => indentBlock(l, 1)); }

function stmt(ctx, s) {
	const S = ts.SyntaxKind;
	switch (s.kind) {
	case S.Block: {
		const b = block(ctx, s.statements);
		return b.length ? ['if true:', ...ind(b)] : [];
	}
	case S.EmptyStatement: return [];
	case S.ExpressionStatement: return exprStatement(ctx, s.expression);
	case S.VariableStatement: return varDecl(ctx, s.declarationList);
	case S.ReturnStatement: {
		if (!s.expression) return [ctx.inConstructor ? 'return' : 'return null'];
		if (ctx.inConstructor) return withPre(ctx, () => `return`);
		return withPre(ctx, () => `return ${expr(ctx, s.expression)}`);
	}
	case S.IfStatement: {
		const out = [];
		let cur = s;
		let first = true;
		// if / elif / else (las pre-sentencias de condiciones elif fuerzan anidar)
		const pre0 = withPre(ctx, () => `if ${cond(ctx, cur.expression)}:`);
		out.push(...pre0);
		out.push(...ind(bodyOf(ctx, cur.thenStatement)));
		while (cur.elseStatement) {
			const e = cur.elseStatement;
			if (ts.isIfStatement(e)) {
				const sub = subCtx(ctx);
				// Copia de las cadenas opcionales ya resueltas: si hay pre-sentencias la condición
				// se vuelve a traducir dentro de un else y no debe reutilizar temporales descartados.
				sub.handledOpt = new Set(ctx.handledOpt || []);
				sub.optBase = new Map(ctx.optBase || []);
				const c = cond(sub, e.expression);
				if (!sub.pre.length) {
					ctx.tmp = sub.tmp;
					ctx.handledOpt = sub.handledOpt;
					ctx.optBase = sub.optBase;
					out.push(`elif ${c}:`);
					out.push(...ind(bodyOf(ctx, e.thenStatement)));
					cur = e;
					continue;
				}
				out.push('else:');
				out.push(...ind(stmt(ctx, e)));
				break;
			}
			out.push('else:');
			out.push(...ind(bodyOf(ctx, e)));
			break;
		}
		void first;
		return out;
	}
	case S.ForOfStatement: return forOf(ctx, s);
	case S.ForInStatement: {
		const out = withPre(ctx, () => '');
		const it = ctx.temp('_k');
		const objE = expr(ctx, s.expression);
		const pre = ctx.pre; ctx.pre = [];
		let decl;
		if (ts.isVariableDeclarationList(s.initializer)) {
			const d = s.initializer.declarations[0];
			decl = localName(ctx, d.name, d.name.text);
		} else decl = expr(ctx, s.initializer);
		ctx.loops.push({ kind: 'for' });
		const body = bodyOf(ctx, s.statement);
		ctx.loops.pop();
		return [...pre, `for ${it} in JS.keys(${objE}):`, ...ind([`${ts.isVariableDeclarationList(s.initializer) ? 'var ' : ''}${decl} = ${it}`, ...body])].filter((l, i) => l !== '' || i > 0);
	}
	case S.ForStatement: {
		const out = [];
		if (s.initializer) {
			if (ts.isVariableDeclarationList(s.initializer)) out.push(...varDecl(ctx, s.initializer));
			else out.push(...exprStatement(ctx, s.initializer));
		}
		const update = s.incrementor ? exprStatement(subCtx(ctx), s.incrementor) : [];
		const condLines = s.condition ? withPre(ctx, () => cond(ctx, s.condition)) : ['true'];
		ctx.loops.push({ kind: 'for', update });
		const body = bodyOf(ctx, s.statement);
		ctx.loops.pop();
		if (condLines.length === 1) {
			out.push(`while ${condLines[0]}:`);
			out.push(...ind([...body, ...update]));
		} else {
			const c = condLines.pop();
			out.push('while true:');
			out.push(...ind([...condLines, `if not (${c}):`, IND + 'break', ...body, ...update]));
		}
		return out;
	}
	case S.WhileStatement: {
		const condLines = withPre(ctx, () => cond(ctx, s.expression));
		ctx.loops.push({ kind: 'while' });
		const body = bodyOf(ctx, s.statement);
		ctx.loops.pop();
		if (condLines.length === 1) return [`while ${condLines[0]}:`, ...ind(body)];
		const c = condLines.pop();
		return ['while true:', ...ind([...condLines, `if not (${c}):`, IND + 'break', ...body])];
	}
	case S.DoStatement: {
		ctx.loops.push({ kind: 'do' });
		const body = bodyOf(ctx, s.statement);
		ctx.loops.pop();
		const condLines = withPre(ctx, () => cond(ctx, s.expression));
		const c = condLines.pop();
		return ['while true:', ...ind([...body, ...condLines, `if not (${c}):`, IND + 'break'])];
	}
	case S.BreakStatement: {
		if (s.label) warn(s, 'break con etiqueta');
		const loop = ctx.loops[ctx.loops.length - 1];
		if (loop && loop.kind === 'switch' && loop.breakVar) return [`${loop.breakVar} = true`, 'break'];
		return ['break'];
	}
	case S.ContinueStatement: {
		if (s.label) warn(s, 'continue con etiqueta');
		// En un for(;;), continue debe ejecutar el incremento. Dentro de un switch-loop
		// hay que salir del switch y continuar el bucle exterior.
		const out = [];
		for (let i = ctx.loops.length - 1; i >= 0; i--) {
			const l = ctx.loops[i];
			if (l.kind === 'switch') {
				return [`${l.contVar} = true`, 'break'];
			}
			if (l.update) out.push(...l.update);
			break;
		}
		return [...out, 'continue'];
	}
	case S.ThrowStatement:
		return withPre(ctx, () => [`JS.throw_error(${expr(ctx, s.expression)})`, ctx.inConstructor ? 'return' : 'return null']);
	case S.TryStatement: {
		const out = block(ctx, s.tryBlock.statements);
		if (s.finallyBlock) out.push(...block(ctx, s.finallyBlock.statements));
		return out.length ? ['if true: # try', ...ind(out)] : [];
	}
	case S.SwitchStatement: return switchStmt(ctx, s);
	case S.FunctionDeclaration: {
		// Función anidada: lambda local
		const n = localName(ctx, s.name, s.name.text);
		const pre = [];
		const saved = ctx.pre; ctx.pre = pre;
		const f = lambda(ctx, s);
		ctx.pre = saved;
		return [...pre, `var ${n} = ${f}`];
	}
	case S.LabeledStatement:
		warn(s, 'etiqueta');
		return stmt(ctx, s.statement);
	case S.ClassDeclaration: case S.InterfaceDeclaration: case S.TypeAliasDeclaration: return [];
	}
	warn(s, 'sentencia no soportada: ' + S[s.kind]);
	return [`pass # TODO ${S[s.kind]}`];
}

function exprStatement(ctx, e) {
	e = skipParens(e);
	const S = ts.SyntaxKind;
	return withPre(ctx, () => {
		if (ts.isBinaryExpression(e)) {
			const op = e.operatorToken.kind;
			if (op === S.EqualsToken) return assign(ctx, e.left, expr(ctx, e.right)).split('\n');
			if (op >= S.FirstCompoundAssignment && op <= S.LastCompoundAssignment) return compoundAssign(ctx, e).split('\n');
			if (op === S.AmpersandAmpersandToken) {
				const c = cond(ctx, e.left);
				const sub = subCtx(ctx);
				const r = exprStatement(sub, e.right);
				ctx.tmp = sub.tmp;
				return [`if ${c}:`, ...ind(r)];
			}
			if (op === S.BarBarToken) {
				const c = cond(ctx, e.left);
				const sub = subCtx(ctx);
				const r = exprStatement(sub, e.right);
				ctx.tmp = sub.tmp;
				return [`if not (${c}):`, ...ind(r)];
			}
			if (op === S.CommaToken) return [...exprStatement(ctx, e.left), ...exprStatement(ctx, e.right)];
		}
		if ((ts.isPostfixUnaryExpression(e) || ts.isPrefixUnaryExpression(e)) && (e.operator === S.PlusPlusToken || e.operator === S.MinusMinusToken)) {
			const operand = skipParens(e.operand);
			const cur = ts.isIdentifier(operand) ? numOf(ctx, operand) : `JS.to_num(${expr(ctx, operand)})`;
			return assign(ctx, e.operand, `${cur} ${e.operator === S.PlusPlusToken ? '+' : '-'} 1`).split('\n');
		}
		if (ts.isConditionalExpression(e)) {
			const c = cond(ctx, e.condition);
			const a = exprStatement(subCtx(ctx), e.whenTrue);
			const b = exprStatement(subCtx(ctx), e.whenFalse);
			return [`if ${c}:`, ...ind(a), 'else:', ...ind(b)];
		}
		if (ts.isCallExpression(e) && e.questionDotToken === undefined && ts.isPropertyAccessExpression(e.expression) && e.expression.questionDotToken && !['call', 'apply'].includes(e.expression.name.text)) {
			// a?.b() como sentencia
			const o = hoist(ctx, e.expression.expression);
			const sub = subCtx(ctx);
			const call = methodCall(sub, e, e.expression.expression, o, e.expression.name.text, e.arguments);
			return [`if not JS.nullish(${o}):`, ...ind([...sub.pre, call])];
		}
		const x = expr(ctx, e);
		// Un identificador o literal suelto no es una sentencia válida en GDScript
		if (/^[A-Za-z_][\w.]*$/.test(x) || x === 'null' || /^\(.*\)$/s.test(x) && !/\(.*\(/s.test(x)) return [`var _discard = ${x}`].slice(0, 0);
		return [x];
	});
}

function varDecl(ctx, list) {
	const out = [];
	for (const d of list.declarations) {
		if (ts.isIdentifier(d.name)) {
			const sub = subCtx(ctx);
			const v = d.initializer ? expr(sub, d.initializer) : 'null';
			ctx.tmp = Math.max(ctx.tmp, sub.tmp);
			const n = localName(ctx, d.name, d.name.text);
			const sym = checker.getSymbolAtLocation(d.name);
			out.push(...sub.pre);
			out.push(`var ${n} = ${sym && ctx.boxed.has(sym) ? `[${v}]` : v}`);
		} else {
			const sub = subCtx(ctx);
			const v = expr(sub, d.initializer);
			ctx.tmp = Math.max(ctx.tmp, sub.tmp);
			out.push(...sub.pre);
			const tmp = ctx.temp();
			out.push(`var ${tmp} = ${v}`);
			destructure(ctx, d.name, tmp, out);
		}
	}
	return out;
}

function forOf(ctx, s) {
	const out = [];
	const it = ctx.temp('_it');
	const idx = ctx.temp('_i');
	const t = typeOf(s.expression);
	const e = withPre(ctx, () => expr(ctx, s.expression));
	const src = e.pop();
	out.push(...e);
	out.push(`var ${it} = ${isArrayT(t) && !maybeNullish(t) ? src : `JS.iter(${src})`}`);
	out.push(`var ${idx} = 0`);
	const head = [];
	const d = ts.isVariableDeclarationList(s.initializer) ? s.initializer.declarations[0] : null;
	const valueExpr = `${it}[${idx}]`;
	if (d) {
		if (ts.isIdentifier(d.name)) {
			const n = localName(ctx, d.name, d.name.text);
			const sym = checker.getSymbolAtLocation(d.name);
			head.push(`var ${n} = ${sym && ctx.boxed.has(sym) ? `[${valueExpr}]` : valueExpr}`);
		} else {
			const tmp = ctx.temp();
			head.push(`var ${tmp} = ${valueExpr}`);
			destructure(ctx, d.name, tmp, head);
		}
	} else {
		head.push(assign(ctx, s.initializer, valueExpr));
	}
	head.push(`${idx} += 1`);
	ctx.loops.push({ kind: 'forof' });
	const body = bodyOf(ctx, s.statement);
	ctx.loops.pop();
	out.push(`while ${idx} < ${it}.size():`);
	out.push(...ind([...head, ...body]));
	return out;
}

function endsWithJump(stmts) {
	if (!stmts.length) return false;
	const last = stmts[stmts.length - 1];
	if (ts.isBlock(last)) return endsWithJump(last.statements);
	return ts.isBreakStatement(last) || ts.isReturnStatement(last) || ts.isThrowStatement(last) || ts.isContinueStatement(last);
}

function containsBreakOutsideTail(stmts) {
	// ¿Hay `break` (del switch) en otro sitio que no sea el final de la cláusula?
	let found = false;
	const visit = (n, depth) => {
		if (found) return;
		if (ts.isBreakStatement(n) && depth === 0 && !n.label) { found = true; return; }
		if (ts.isIterationStatement(n, false) || ts.isSwitchStatement(n) || ts.isFunctionLike(n)) return;
		ts.forEachChild(n, c => visit(c, depth));
	};
	stmts.forEach((st, i) => {
		if (i === stmts.length - 1 && ts.isBreakStatement(st)) return;
		visit(st, 0);
	});
	return found;
}

function switchStmt(ctx, s) {
	const clauses = s.caseBlock.clauses;
	const out = [];
	const sw = ctx.temp('_sw');
	out.push(...withPre(ctx, () => `var ${sw} = ${expr(ctx, s.expression)}`));
	const simple = clauses.every((c, i) => !containsBreakOutsideTail(c.statements) && (c.statements.length === 0 ? i < clauses.length - 1 || true : endsWithJump(c.statements) || i === clauses.length - 1));
	// Agrupar casos vacíos que caen en el siguiente
	const groups = [];
	let pending = [];
	for (const c of clauses) {
		pending.push(c);
		if (c.statements.length) {
			groups.push(pending);
			pending = [];
		}
	}
	if (pending.length) groups.push(pending);
	const cmp = (c) => ts.isDefaultClause(c) ? 'true' : `JS.seq(${sw}, ${expr(ctx, c.expression)})`;
	if (simple) {
		let first = true;
		let defaultGroup = null;
		for (const g of groups) {
			if (g.some(ts.isDefaultClause) && g.length === 1 && g === groups[groups.length - 1]) { defaultGroup = g; continue; }
			const conds = g.filter(c => !ts.isDefaultClause(c)).map(cmp);
			const isDefault = g.some(ts.isDefaultClause);
			const condText = isDefault ? 'true' : conds.join(' or ');
			const stmts = g[g.length - 1].statements.filter((st, i, arr) => !(i === arr.length - 1 && ts.isBreakStatement(st)));
			ctx.loops.push({ kind: 'switchsimple' });
			const body = block(ctx, stmts);
			ctx.loops.pop();
			out.push(`${first ? 'if' : 'elif'} ${condText}:`);
			out.push(...ind(body.length ? body : ['pass']));
			first = false;
		}
		if (defaultGroup) {
			const stmts = defaultGroup[0].statements.filter((st, i, arr) => !(i === arr.length - 1 && ts.isBreakStatement(st)));
			ctx.loops.push({ kind: 'switchsimple' });
			const body = block(ctx, stmts);
			ctx.loops.pop();
			if (first) out.push(...body);
			else { out.push('else:'); out.push(...ind(body.length ? body : ['pass'])); }
		}
		return out;
	}
	// Caso general: bucle de una iteración con caída (fallthrough)
	const ft = ctx.temp('_ft');
	const contVar = ctx.temp('_cont');
	out.push(`var ${ft} = false`);
	out.push(`var ${contVar} = false`);
	const body = [];
	const loopInfo = { kind: 'switch', contVar };
	ctx.loops.push(loopInfo);
	const hasDefault = clauses.some(ts.isDefaultClause);
	for (const g of groups) {
		const conds = g.map(cmp);
		body.push(`if ${ft} or ${conds.join(' or ')}:`);
		const inner = [`${ft} = true`, ...block(ctx, g[g.length - 1].statements)];
		body.push(...ind(inner));
	}
	void hasDefault;
	ctx.loops.pop();
	body.push('break');
	out.push('while true:');
	out.push(...ind(body));
	// continue que apuntaba al bucle exterior
	const outer = ctx.loops[ctx.loops.length - 1];
	out.push(`if ${contVar}:`);
	out.push(...ind([...(outer && outer.update ? outer.update : []), outer ? 'continue' : 'pass']));
	return out;
}

// --- clases ------------------------------------------------------------------

function loadOverride(cls, member) {
	const f = path.join(OVERRIDE_DIR, `${cls}.${member}.gd`);
	return fs.existsSync(f) ? fs.readFileSync(f, 'utf8').replace(/\s+$/, '') : null;
}

function emitFunction(ctx, header, fn, isCtor, superCallFirst, fieldInits) {
	const sub = Object.create(Ctx.prototype);
	Object.assign(sub, ctx, { pre: [], loops: [], tmp: 0, renames: new Map(), usedNames: new Set(), boxed: findBoxed(fn), inConstructor: isCtor });
	const prologue = [];
	const ps = paramsOf(sub, fn, prologue);
	let body = [];
	const exprBody = fn.body && !ts.isBlock(fn.body) ? fn.body : null;
	const stmts = fn.body && !exprBody ? [...fn.body.statements] : [];
	let superLine = null;
	if (isCtor && stmts.length && ts.isExpressionStatement(stmts[0]) && ts.isCallExpression(stmts[0].expression) && stmts[0].expression.expression.kind === ts.SyntaxKind.SuperKeyword) {
		superLine = stmts.shift();
	}
	if (isCtor) body.push('if PSObject._skip_init:', IND + 'return');
	if (superLine) body.push(...withPre(sub, () => expr(sub, superLine.expression)));
	if (fieldInits) body.push(...fieldInits(sub));
	body.push(...prologue.splice(0));
	body.push(...block(sub, stmts));
	if (exprBody) body.push(...withPre(sub, () => `return ${expr(sub, exprBody)}`));
	if (!body.length) body.push('pass');
	const hdr = header.includes('(PARAMS)') ? header.replace('(PARAMS)', `(${ps.join(', ')})`) : header.replace(ps.length ? 'PARAMS' : ', PARAMS', ps.join(', '));
	return [hdr, ...ind(body)];
}

// Parámetros del constructor más cercano en la cadena de herencia transpilada.
function ancestorCtorParamCount(info) {
	let h = info.decl.heritageClauses?.find(x => x.token === ts.SyntaxKind.ExtendsKeyword);
	while (h) {
		const sym = resolveSymbol(checker.getSymbolAtLocation(h.types[0].expression));
		const pinfo = sym && classes.get(sym);
		if (!pinfo) return 0;
		const ctor = pinfo.decl.members.find(ts.isConstructorDeclaration);
		if (ctor) return ctor.parameters.length;
		h = pinfo.decl.heritageClauses?.find(x => x.token === ts.SyntaxKind.ExtendsKeyword);
	}
	return 0;
}

// Máximo número de parámetros de un método con ese nombre en las clases base transpiladas.
function ancestorParamCount(info, name) {
	let max = 0;
	let h = info.decl.heritageClauses?.find(x => x.token === ts.SyntaxKind.ExtendsKeyword);
	while (h) {
		const sym = resolveSymbol(checker.getSymbolAtLocation(h.types[0].expression));
		const pinfo = sym && classes.get(sym);
		if (!pinfo) break;
		for (const mm of pinfo.decl.members) {
			if (ts.isMethodDeclaration(mm) && mm.name && mm.name.getText() === name) {
				max = Math.max(max, mm.parameters.filter(p => !(ts.isIdentifier(p.name) && p.name.text === 'this')).length);
			}
		}
		h = pinfo.decl.heritageClauses?.find(x => x.token === ts.SyntaxKind.ExtendsKeyword);
	}
	return max;
}

function emitClass(info) {
	const decl = info.decl;
	const lines = [];
	let ext = 'PSObject';
	if (decl.heritageClauses) {
		for (const h of decl.heritageClauses) {
			if (h.token === ts.SyntaxKind.ExtendsKeyword) {
				const sym = resolveSymbol(checker.getSymbolAtLocation(h.types[0].expression));
				if (sym && classes.has(sym)) ext = classes.get(sym).gdName;
				else if (h.types[0].expression.getText() === 'Map') ext = 'JSMap';
				else if (HAND_WRITTEN[h.types[0].expression.getText()]) ext = HAND_WRITTEN[h.types[0].expression.getText()];
				else if (h.types[0].expression.getText() === 'Utils.Multiset') ext = 'PSMultiset';
				else warn(h, 'extends de clase desconocida: ' + h.types[0].getText());
			}
		}
	}
	lines.push(`class_name ${info.gdName}`);
	lines.push(`extends ${ext}`);
	lines.push(`## GENERADO por tools/battle/transpiler/ts2gd.js desde pokemon-showdown/${info.file} (${info.name}).`);
	lines.push('## No editar a mano: cambiar el transpilador o tools/battle/transpiler/overrides/.');
	lines.push('');
	const ctx = new Ctx({ inClass: info });
	const fields = [];
	const staticFields = [];
	const methods = [];
	let ctor = null;
	const accessors = new Map();
	for (const m of decl.members) {
		const name = m.name && (ts.isIdentifier(m.name) || ts.isStringLiteral(m.name)) ? m.name.text : null;
		if (name && SKIP_MEMBERS.has(info.name + '.' + name)) continue;
		if (!name && !ts.isConstructorDeclaration(m) && !ts.isIndexSignatureDeclaration(m) && !ts.isSemicolonClassElement(m)) {
			// [Symbol.iterator]() -> _js_iter()
			if (ts.isMethodDeclaration(m) && m.name && ts.isComputedPropertyName(m.name) && m.name.getText().includes('iterator')) {
				methods.push({ name: '_js_iter', node: m, isStatic: false });
			} else warn(m, 'miembro con nombre calculado');
			continue;
		}
		const isStatic = (ts.getCombinedModifierFlags(m) & ts.ModifierFlags.Static) !== 0;
		if (ts.isPropertyDeclaration(m)) {
			if (m.modifiers?.some(x => x.kind === ts.SyntaxKind.DeclareKeyword)) { fields.push({ name, init: null }); continue; }
			(isStatic ? staticFields : fields).push({ name, init: m.initializer, node: m });
		} else if (ts.isConstructorDeclaration(m)) {
			ctor = m;
		} else if (ts.isMethodDeclaration(m)) {
			if (!m.body) continue;
			methods.push({ name, node: m, isStatic });
		} else if (ts.isGetAccessor(m) || ts.isSetAccessor(m)) {
			const a = accessors.get(name) || {};
			if (ts.isGetAccessor(m)) a.get = m; else a.set = m;
			accessors.set(name, a);
		} else if (ts.isIndexSignatureDeclaration(m) || ts.isSemicolonClassElement(m)) {
			// nada
		} else warn(m, 'miembro de clase no soportado');
	}
	// Propiedades de parámetros del constructor (constructor(public x))
	if (ctor) for (const p of ctor.parameters) {
		if (p.modifiers?.some(x => [ts.SyntaxKind.PublicKeyword, ts.SyntaxKind.PrivateKeyword, ts.SyntaxKind.ProtectedKeyword, ts.SyntaxKind.ReadonlyKeyword].includes(x.kind))) fields.push({ name: p.name.text, init: null, fromParam: p });
	}
	const parentHas = (n) => {
		// No redeclarar variables ya declaradas en la clase base transpilada
		let h = decl.heritageClauses?.find(x => x.token === ts.SyntaxKind.ExtendsKeyword);
		while (h) {
			const sym = resolveSymbol(checker.getSymbolAtLocation(h.types[0].expression));
			const pinfo = sym && classes.get(sym);
			if (!pinfo) return false;
			if (pinfo.decl.members.some(mm => (ts.isPropertyDeclaration(mm) || ts.isGetAccessor(mm)) && mm.name && mm.name.text === n)) return true;
			const pc = pinfo.decl.members.find(ts.isConstructorDeclaration);
			if (pc && pc.parameters.some(p => p.modifiers && ts.isIdentifier(p.name) && p.name.text === n)) return true;
			h = pinfo.decl.heritageClauses?.find(x => x.token === ts.SyntaxKind.ExtendsKeyword);
		}
		return false;
	};
	for (const f of staticFields) {
		const sub = new Ctx({ inClass: info, isStatic: true });
		const v = f.init ? expr(sub, f.init) : 'null';
		if (sub.pre.length) {
			lines.push(`static var ${memberName(f.name)} = _static_init_${f.name}()`);
			methods.push({ name: `_static_init_${f.name}`, raw: [`static func _static_init_${f.name}():`, ...ind([...sub.pre, `return ${v}`])] });
		} else lines.push(`static var ${memberName(f.name)} = ${v}`);
	}
	for (const f of fields) {
		if (parentHas(f.name)) continue;
		lines.push(`var ${memberName(f.name)} = null`);
	}
	// Campos que el constructor asigna (aunque sea a undefined): con useDefineForClassFields
	// false (como compila Showdown) solo esos existen para `k in obj` (JS.has_key).
	{
		const assigned = new Set();
		for (const f of fields) if (f.init || f.fromParam) assigned.add(memberName(f.name));
		// Solo las asignaciones que siempre se ejecutan (sentencias de primer nivel); las
		// condicionales las registra JS.setp en tiempo de ejecución.
		const visit = (n) => {
			if (ts.isBinaryExpression(n) && n.operatorToken.kind === ts.SyntaxKind.EqualsToken) {
				if (ts.isPropertyAccessExpression(n.left) && n.left.expression.kind === ts.SyntaxKind.ThisKeyword) assigned.add(memberName(n.left.name.text));
				visit(n.right);
			}
		};
		if (ctor && ctor.body) for (const st of ctor.body.statements) if (ts.isExpressionStatement(st)) visit(st.expression);
		if (assigned.size) lines.push(`const _CTOR_FIELDS_${info.gdName} = {${[...assigned].sort().map(n => JSON.stringify(n) + ': true').join(', ')}}`);
	}
	for (const [name, a] of accessors) {
		if (parentHas(name)) {
			// Redefinir el getter de una propiedad heredada: método virtual
		}
		lines.push(`var ${memberName(name)}:`);
		if (a.get) lines.push(`${IND}get:`, `${IND}${IND}return _js_get_${name}()`);
		if (a.set) lines.push(`${IND}set(value):`, `${IND}${IND}_js_set_${name}(value)`);
		else lines.push(`${IND}set(value):`, `${IND}${IND}pass`);
	}
	lines.push('');
	// Constructor: inicializadores de campos tras super()
	const fieldInits = (sub) => {
		const out = [];
		if (ctor) for (const p of ctor.parameters) {
			if (p.modifiers?.some(x => [ts.SyntaxKind.PublicKeyword, ts.SyntaxKind.PrivateKeyword, ts.SyntaxKind.ProtectedKeyword, ts.SyntaxKind.ReadonlyKeyword].includes(x.kind))) {
				out.push(`self.${memberName(p.name.text)} = ${sub.renames.get(checker.getSymbolAtLocation(p.name)) || p.name.text}`);
			}
		}
		for (const f of fields) {
			if (!f.init) continue;
			const s2 = subCtx(sub);
			const v = expr(s2, f.init);
			sub.tmp = s2.tmp;
			out.push(...s2.pre, `self.${memberName(f.name)} = ${v}`);
		}
		return out;
	};
	const ov = loadOverride(info.name, 'constructor');
	if (ov) lines.push(ov, '');
	else if (ctor) {
		lines.push(...emitFunction(ctx, 'func _init(PARAMS) -> void:', ctor, true, true, fieldInits));
		lines.push('');
	} else if (fields.some(f => f.init)) {
		// Constructor implícito de JS: constructor(...args) { super(...args); <campos> }.
		// En GDScript se repiten los parámetros del constructor del ancestro.
		const sub = new Ctx({ inClass: info, inConstructor: true });
		const body = fieldInits(sub);
		const n = ancestorCtorParamCount(info);
		const ps = Array.from({ length: n }, (_, i) => `a${i + 1}`);
		lines.push(`func _init(${ps.map(p => p + ' = null').join(', ')}) -> void:`);
		lines.push(`${IND}if PSObject._skip_init:`, `${IND}${IND}return`);
		if (ext !== 'PSObject' && n > 0) lines.push(`${IND}super(${ps.join(', ')})`);
		lines.push(...ind(body.length ? body : ['pass']), '');
	}
	for (const [name, a] of accessors) {
		if (a.get) {
			const ov2 = loadOverride(info.name, 'get_' + name);
			if (ov2) lines.push(ov2, '');
			else lines.push(...emitFunction(ctx, `func _js_get_${name}(PARAMS):`, a.get, false), '');
		}
		if (a.set) lines.push(...emitFunction(ctx, `func _js_set_${name}(PARAMS) -> void:`, a.set, false), '');
	}
	for (const m of methods) {
		if (m.raw) { lines.push(...m.raw, ''); continue; }
		const ov2 = loadOverride(info.name, m.name);
		if (ov2) { lines.push(ov2, ''); continue; }
		const sctx = new Ctx({ inClass: info, isStatic: m.isStatic });
		const fnLines = emitFunction(sctx, `${m.isStatic ? 'static ' : ''}func ${memberName(m.name)}(PARAMS):`, m.node, false);
		// GDScript exige que un método sobrescrito acepte al menos los parámetros del padre
		const own = m.node.parameters.filter(p => !(ts.isIdentifier(p.name) && p.name.text === 'this')).length;
		const inherited = !m.isStatic ? ancestorParamCount(info, m.name) : 0;
		if (inherited > own && !fnLines[0].includes('...')) {
			const extra = Array.from({ length: inherited - own }, (_, i) => `_unused${i + 1} = null`);
			fnLines[0] = fnLines[0].replace(/\):$/, (own ? ', ' : '') + extra.join(', ') + '):').replace('(, ', '(');
		}
		if (OVERRIDABLE.has(info.name) && !m.isStatic) {
			// Los mods y formatos sustituyen métodos con Object.assign(instancia, scripts): si la
			// instancia tiene su propia versión, se usa esa (como en JS).
			const params = m.node.parameters.filter(p => !(ts.isIdentifier(p.name) && p.name.text === 'this'));
			const names = fnLines[0].replace(/^.*?\(/, '').replace(/\):$/, '').split(', ').filter(x => x).map(x => x.replace(/ = .*$/, ''));
			const rest = names.find(n => n.startsWith('...'));
			const argList2 = rest ? `[${names.filter(n => !n.startsWith('...')).join(', ')}] + ${rest.slice(3)}` : `[${names.join(', ')}]`;
			void params;
			fnLines.splice(1, 0, `${IND}if _dyn.has(${lit(m.name)}):`, `${IND}${IND}return JS.call_fn(_dyn[${lit(m.name)}], self, ${argList2})`);
		}
		lines.push(...fnLines, '');
	}
	// Overrides adicionales (métodos que no existen en TS)
	if (fs.existsSync(OVERRIDE_DIR)) {
		for (const f of fs.readdirSync(OVERRIDE_DIR)) {
			const m = /^(\w+)\.\+(\w+)\.gd$/.exec(f);
			if (m && m[1] === info.name) lines.push(fs.readFileSync(path.join(OVERRIDE_DIR, f), 'utf8').replace(/\s+$/, ''), '');
		}
	}
	return lines.join('\n').replace(/\n{3,}/g, '\n\n') + '\n';
}

// Módulo: funciones y constantes de nivel superior -> clase estática. Las variables se
// declaran como `static var` y TODO el código de nivel superior (inicializadores y
// sentencias) se ejecuta en `_static_init()` en el orden del archivo, como en JS.
function emitModule(file) {
	const sf = program.getSourceFile(path.join(PS, file));
	const name = moduleClassOf.get(sf.fileName);
	const lines = [`class_name ${name}`, 'extends RefCounted', `## GENERADO por ts2gd.js: código de nivel superior de pokemon-showdown/${file}.`, ''];
	const vars = [];
	const init = [];
	const funcs = [];
	const ctx = new Ctx({ isStatic: true, usedNames: new Set(), renames: new Map() });
	let any = false;
	for (const st of sf.statements) {
		if (ts.isFunctionDeclaration(st) && st.name && st.body) {
			any = true;
			const ov = loadOverride(name, st.name.text);
			if (ov) { funcs.push(ov, ''); continue; }
			funcs.push(...emitFunction(new Ctx({}), `static func ${safeName(st.name.text)}(PARAMS):`, st, false), '');
		} else if (ts.isVariableStatement(st)) {
			for (const d of st.declarationList.declarations) {
				if (!ts.isIdentifier(d.name)) continue;
				any = true;
				const vn = safeName(d.name.text);
				vars.push(`static var ${vn} = null`);
				const ov = loadOverride(name, d.name.text);
				if (ov) { init.push(...ov.split('\n')); continue; }
				if (!d.initializer) continue;
				const ce = ts.isNewExpression(d.initializer) && ts.isClassExpression(skipParens(d.initializer.expression)) ? skipParens(d.initializer.expression) : null;
				if (ce) {
					const info = [...classes.values()].find(c => c.decl === ce);
					init.push(`${vn} = ${info.gdName}.new()`);
					continue;
				}
				ctx.pre = [];
				const v = expr(ctx, d.initializer);
				init.push(...ctx.pre, `${vn} = ${v}`);
			}
		} else if (ts.isExpressionStatement(st) || ts.isIfStatement(st) || ts.isForOfStatement(st) || ts.isForStatement(st)) {
			any = true;
			init.push(...stmt(ctx, st));
		}
	}
	if (!any) return null;
	lines.push(...vars, '');
	if (init.length) lines.push('static func _static_init() -> void:', ...ind(init), '');
	lines.push(...funcs);
	return lines.join('\n').replace(/\n{3,}/g, '\n\n') + '\n';
}

// --- datos (moves.ts, abilities.ts...) -----------------------------------------------

function snake(n) {
	// Mismo algoritmo que String.to_snake_case de Godot (para nombres de evento).
	return n.replace(/([a-z0-9])([A-Z])/g, '$1_$2').replace(/([A-Z]+)([A-Z][a-z])/g, '$1_$2').toLowerCase();
}

function dataTableObject(sf) {
	for (const st of sf.statements) {
		if (ts.isVariableStatement(st)) {
			const d = st.declarationList.declarations[0];
			if (d.initializer && ts.isObjectLiteralExpression(d.initializer)) return d.initializer;
		}
	}
	return null;
}

// Recorre una entrada y devuelve [{path: ['condition','onStart'], fn}]
function collectFunctions(obj, prefix = []) {
	const out = [];
	for (const p of obj.properties) {
		if (!p.name) continue;
		const key = ts.isIdentifier(p.name) || ts.isStringLiteral(p.name) ? p.name.text : null;
		if (!key) continue;
		if (ts.isMethodDeclaration(p)) out.push({ path: [...prefix, key], fn: p });
		else if (ts.isPropertyAssignment(p)) {
			const v = skipParens(p.initializer);
			if (ts.isArrowFunction(v) || ts.isFunctionExpression(v)) out.push({ path: [...prefix, key], fn: v });
			else if (ts.isObjectLiteralExpression(v)) out.push(...collectFunctions(v, [...prefix, key]));
			else if (ts.isArrayLiteralExpression(v)) v.elements.forEach((el, i) => {
				if (ts.isObjectLiteralExpression(el)) out.push(...collectFunctions(el, [...prefix, `${key}_${i}`]));
			});
		}
	}
	return out;
}

// Mismos nombres que BattleEvents (los genera Godot con String.to_snake_case).
const GD_EVENT_METHODS = (() => {
	const f = path.join(ROOT, 'addons/nova_battle/effects/battle_events.gd');
	const m = new Map();
	if (fs.existsSync(f)) for (const x of fs.readFileSync(f, 'utf8').matchAll(/&"(\w+)": &"(\w+)"/g)) m.set(x[1], x[2]);
	return m;
})();

function methodNameForPath(p) {
	const last = p[p.length - 1];
	const prefix = p.slice(0, -1).join('__');
	return (prefix ? prefix + '__' : '') + (GD_EVENT_METHODS.get(last) || snake(last));
}

function emitDataEntry(base, id, obj, fileRel) {
	const fns = collectFunctions(obj);
	if (!fns.length) return null;
	const lines = [`extends ${base}`, `## GENERADO por ts2gd.js desde pokemon-showdown/${fileRel} (${id}).`,
		'## Manejadores de eventos de Showdown: el primer argumento es `battle` (el `this` de Showdown).', ''];
	for (const { path: p, fn } of fns) {
		const thisName = fn.parameters && fn.parameters.some(pp => ts.isIdentifier(pp.name) && pp.name.text === 'battle') ? 'this_battle' : 'battle';
		const ctx = new Ctx({ thisName, dataMode: true });
		const header = `func ${methodNameForPath(p)}(${thisName}, PARAMS):`;
		const body = emitFunction(ctx, header, fn, false);
		body[0] = body[0].replace(`(${thisName}, )`, `(${thisName})`);
		lines.push(...body, '');
	}
	return lines.join('\n').replace(/\n{3,}/g, '\n\n') + '\n';
}

function emitModuleData(file, className) {
	const sf = program.getSourceFile(path.join(PS, file));
	const obj = dataTableObject(sf);
	const ctx = new Ctx({ thisName: 'battle', dataMode: true, isStatic: true });
	const lines = [`class_name ${className}`, 'extends RefCounted', `## GENERADO por ts2gd.js desde pokemon-showdown/${file}.`, ''];
	const funcs = [];
	let n = 0;
	// Los callbacks se emiten como funciones estáticas y se referencian como JSFunction.
	const dataExpr = (node, entryName) => {
		node = skipParens(node);
		if (ts.isObjectLiteralExpression(node)) {
			const parts = [];
			for (const p of node.properties) {
				if (ts.isSpreadAssignment(p)) { parts.push(`"...": ${dataExpr(p.expression, entryName)}`); continue; }
				const key = p.name && (ts.isIdentifier(p.name) || ts.isStringLiteral(p.name) || ts.isNumericLiteral(p.name)) ? p.name.text : null;
				if (!key) continue;
				if (ts.isMethodDeclaration(p) || (ts.isPropertyAssignment(p) && (ts.isArrowFunction(skipParens(p.initializer)) || ts.isFunctionExpression(skipParens(p.initializer))))) {
					const fn = ts.isMethodDeclaration(p) ? p : skipParens(p.initializer);
					const fname = `_${entryName}_${key}_${++n}`.replace(/[^\w]/g, '_');
					const usesThis = !ts.isArrowFunction(fn);
					const thisName = file.endsWith('/scripts.ts') ? 'this_' : (fn.parameters.some(pp => ts.isIdentifier(pp.name) && pp.name.text === 'battle') ? 'this_battle' : 'battle');
					const body = emitFunction(new Ctx({ thisName, dataMode: true, isStatic: true }), `static func ${fname}(${usesThis ? thisName + ', ' : ''}PARAMS):`, fn, false);
					body[0] = body[0].replace(`(${thisName}, )`, `(${thisName})`);
					funcs.push(...body, '');
					parts.push(`${lit(key)}: JSFunction.new(${className}.${fname}, ${usesThis})`);
				} else if (ts.isPropertyAssignment(p)) {
					parts.push(`${lit(key)}: ${dataExpr(p.initializer, entryName)}`);
				} else if (ts.isShorthandPropertyAssignment(p)) {
					parts.push(`${lit(key)}: ${expr(ctx, p.name)}`);
				}
			}
			return `{${parts.join(', ')}}`;
		}
		if (ts.isArrayLiteralExpression(node)) return `[${node.elements.map(e => dataExpr(e, entryName)).join(', ')}]`;
		const sub = subCtx(ctx);
		const v = expr(sub, node);
		if (sub.pre.length) warn(node, 'expresión de datos compleja');
		return v;
	};
	const table = [];
	const helperInit = [];
	for (const st of sf.statements) {
		if (ts.isFunctionDeclaration(st) && st.name && st.body) {
			// function f(this: Battle, ...): `this` pasa a ser el primer parámetro (f.call(battle, ...)).
			const hasThis = st.parameters.some(pp => ts.isIdentifier(pp.name) && pp.name.text === 'this');
			const body = emitFunction(new Ctx({ isStatic: true, thisName: hasThis ? 'this_' : 'self' }), `static func ${safeName(st.name.text)}(${hasThis ? 'this_, ' : ''}PARAMS):`, st, false);
			if (hasThis) body[0] = body[0].replace('(this_, )', '(this_)');
			funcs.push(...body, '');
			continue;
		}
		if (!ts.isVariableStatement(st)) continue;
		const exported = st.modifiers?.some(m => m.kind === ts.SyntaxKind.ExportKeyword);
		for (const d of st.declarationList.declarations) {
			if (!ts.isIdentifier(d.name) || !d.initializer) continue;
			const init = skipParens(d.initializer);
			if (!exported || !(ts.isObjectLiteralExpression(init) || ts.isArrayLiteralExpression(init))) {
				const hctx = new Ctx({ isStatic: true });
				const v = expr(hctx, init);
				table.push(`static var ${safeName(d.name.text)} = null`);
				helperInit.push(...hctx.pre, `${safeName(d.name.text)} = ${v}`);
				continue;
			}
			if (ts.isObjectLiteralExpression(init)) {
				const entries = [];
				for (const p of init.properties) {
					if (ts.isMethodDeclaration(p)) {
						// p. ej. Scripts.init(): se emite como una entrada más (JSFunction)
						const one = dataExpr(ts.factory.createObjectLiteralExpression([p]), d.name.text);
						entries.push(`${IND}${one.slice(1, -1)},`);
						continue;
					}
					if (!ts.isPropertyAssignment(p)) continue;
					const key = p.name.text;
					entries.push(`${IND}${lit(key)}: ${dataExpr(p.initializer, key)},`);
				}
				table.push(`static var ${d.name.text}: Dictionary = {`, ...entries, '}', '');
			} else if (ts.isArrayLiteralExpression(init)) {
				let elements = init.elements;
				if (EXPORT && file === 'config/formats.ts') elements = elements.filter(exportedFormat);
				table.push(`static var ${d.name.text}: Array = [`, ...elements.map(e => `${IND}${dataExpr(e, 'f')},`), ']', '');
			}
		}
	}
	lines.push(...table, '');
	if (helperInit.length) lines.push('static func _static_init() -> void:', ...ind(helperInit), '');
	lines.push(...funcs);
	return lines.join('\n').replace(/\n{3,}/g, '\n\n') + '\n';
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------
function writeFile(p, content) {
	fs.mkdirSync(path.dirname(p), { recursive: true });
	fs.writeFileSync(p, EXPORT ? relocate(content) : content);
}

// Exportación: ¿es este elemento de config/formats.ts uno de EXPORT_FORMATS? (las secciones no)
function exportedFormat(node) {
	node = skipParens(node);
	if (!ts.isObjectLiteralExpression(node)) return false;
	const name = node.properties.find(p => ts.isPropertyAssignment(p) && p.name && p.name.text === 'name');
	if (!name || !ts.isStringLiteralLike(name.initializer)) return false;
	return EXPORT_FORMATS.has(name.initializer.text.toLowerCase().replace(/[^a-z0-9]+/g, ''));
}

function main() {
	const only = args.only ? new Set(args.only.split(',')) : null;
	fs.mkdirSync(OUT_SIM, { recursive: true });
	let count = 0;
	for (const info of classes.values()) {
		if (only && !only.has(info.name)) continue;
		writeFile(path.join(OUT_SIM, snake(info.gdName.slice(2)).replace(/^_/, '') + '.gd'), emitClass(info));
		count++;
	}
	for (const f of SIM_FILES) {
		if (only) break;
		const m = emitModule(f);
		if (m) writeFile(path.join(OUT_SIM, 'mod_' + (f.startsWith('sim/') ? path.basename(f, '.ts') : f.replace(/^data\//, '').replace(/\.ts$/, '')).replace(/[-/]/g, '_') + '.gd'), m);
	}
	let dataCount = 0;
	if (!only || only.has('data')) {
		for (const [file, { table, base }] of Object.entries(DATA_FILES)) {
			const sf = program.getSourceFile(path.join(PS, file));
			const obj = dataTableObject(sf);
			const dir = path.join(OUT_DEX, table);
			fs.mkdirSync(dir, { recursive: true });
			// Borrar scripts generados anteriores (los hechos a mano no llevan la marca)
			for (const f of fs.readdirSync(dir)) {
				const fp = path.join(dir, f);
				if (f.endsWith('.gd') && fs.readFileSync(fp, 'utf8').includes('GENERADO por ts2gd.js')) fs.unlinkSync(fp);
			}
			for (const p of obj.properties) {
				if (!ts.isPropertyAssignment(p) || !ts.isObjectLiteralExpression(p.initializer)) continue;
				const id = p.name.text;
				const content = emitDataEntry(base, id, p.initializer, file);
				if (!content) continue;
				const target = path.join(dir, id + '.gd');
				if (fs.existsSync(target) && !fs.readFileSync(target, 'utf8').includes('GENERADO por ts2gd.js')) {
					warnings.push(`${file}: ${id} tiene script escrito a mano; se conserva`);
					continue;
				}
				writeFile(target, content);
				dataCount++;
			}
		}
		for (const [file, cls] of Object.entries(MODULE_DATA_FILES)) {
			const dir = file.startsWith('data/mods/') ? path.join(OUT_SIM, 'mods') : OUT_SIM;
			writeFile(path.join(dir, snake(cls.slice(2)) + '.gd'), emitModuleData(file, cls));
		}
		// PSRequireRegistry: módulos que se pueden pedir con require() en tiempo de ejecución
		const LAZY_CLS = ['', '## Carga perezosa por nombre de clase: nombrar la clase aquí haría que Godot compilase',
			'## todos los módulos al cargar este registro (segundos); así solo se compila el que se pide.',
			'static var _paths: Dictionary = {}', '', 'static func _cls(name: String) -> Script:',
			`${IND}if _paths.is_empty():`, `${IND}${IND}for c in ProjectSettings.get_global_class_list():`,
			`${IND}${IND}${IND}_paths[String(c["class"])] = c["path"]`, `${IND}return load(_paths[name])`, ''];
		const rq = ['class_name PSRequireRegistry', 'extends RefCounted', '## GENERADO por ts2gd.js: módulos de Showdown disponibles para JS.require().',
			...LAZY_CLS, 'static func module(path: String) -> Variant:'];
		const rqHead = rq.length;
		rq.push(`${IND}match path:`);
		const byFile = new Map();
		for (const info of classes.values()) {
			if (!info.file.startsWith('data/random-battles/') && !/^data\/mods\/[^/]+\/random-teams\.ts$/.test(info.file)) continue;
			if (!byFile.has(info.file)) byFile.set(info.file, []);
			byFile.get(info.file).push(info);
		}
		for (const [file, infos] of byFile) {
			const sf = program.getSourceFile(path.join(PS, file));
			const def = sf.statements.find(ts.isExportAssignment);
			const defName = def ? def.expression.getText() : infos[0].name;
			const defInfo = infos.find(i => i.name === defName) || infos[0];
			const entries = [`"default": _cls(${lit(defInfo.gdName)})`, ...infos.map(i => `${lit(i.name)}: _cls(${lit(i.gdName)})`)];
			rq.push(`${IND}${IND}${lit(file.replace(/\.ts$/, ''))}: return {${entries.join(', ')}}`);
		}
		if (rq.length === rqHead + 1) rq.pop();   // sin módulos (exportación): sin match vacío
		rq.push(`${IND}return null`);
		writeFile(path.join(OUT_SIM, 'require_registry.gd'), rq.join('\n') + '\n');
		// PSModsRegistry: mod -> tipo de dato -> tabla
		const reg = ['class_name PSModsRegistry', 'extends RefCounted', '## GENERADO por ts2gd.js: tablas de datos de cada mod de Showdown portado.', '',
			`const MODS: Array = [${MODS.map(m => lit(m)).join(', ')}]`, ...LAZY_CLS, 'static func table(mod: String, data_type: String) -> Variant:'];
		const regHead = reg.length;
		reg.push(`${IND}match [mod, data_type]:`);
		for (const [file, cls] of Object.entries(MODULE_DATA_FILES)) {
			const m = /^data\/mods\/([^/]+)\/([^/]+)\.ts$/.exec(file);
			if (!m) continue;
			const sf = program.getSourceFile(path.join(PS, file));
			const exp = sf.statements.filter(st => ts.isVariableStatement(st) && st.modifiers?.some(mm => mm.kind === ts.SyntaxKind.ExportKeyword))
				.flatMap(st => st.declarationList.declarations).map(d => d.name.text)
				.sort((a, b) => (b === MOD_FILES[m[2]]) - (a === MOD_FILES[m[2]]))[0];   // el export con el nombre de la tabla
			reg.push(`${IND}${IND}[${lit(m[1])}, ${lit(MOD_FILES[m[2]])}]: return _cls(${lit(cls)}).get(${lit(exp)})`);
		}
		if (reg.length === regHead + 1) reg.pop();   // sin mods (exportación): sin match vacío
		reg.push(`${IND}return null`);
		writeFile(path.join(OUT_SIM, 'mods', 'mods_registry.gd'), reg.join('\n') + '\n');
	}
	if (EXPORT) {
		if (warnings.length) console.log(warnings.join('\n'));
	} else {
		fs.writeFileSync(path.join(__dirname, 'warnings.txt'), warnings.join('\n') + '\n');
	}
	console.log(`clases: ${count}, scripts de datos: ${dataCount}, avisos: ${warnings.length}${EXPORT ? '' : ' (warnings.txt)'}`);
}

main();

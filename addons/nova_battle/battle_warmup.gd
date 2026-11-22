class_name BattleWarmup
extends RefCounted
## Calienta el simulador de combate en segundo plano para que el primer combate (y el primer mapa,
## que arrastra al simulador por sus clases: el jugador, Surf, la mochila...) no se queden parados.
##
## La primera vez que se usa, el simulador (la conversión de Pokémon Showdown) cuesta unos 2 s:
## compilar sus scripts y cargar sus datos (Pokédex, movimientos, habilidades, equipos aleatorios).
## Después, cada combate se prepara en unos 0,25 s. `start()` hace ese trabajo en un hilo con un
## combate de prueba que no se ve, mientras el jugador está en una pantalla que espera (la de
## título, la presentación del profesor). `wait()` lo espera (lo llama el combate antes de
## preparar el suyo, para no hacer el mismo trabajo dos veces a la vez).
##
## Sin nombres de clase del simulador en este script: así cargarlo no compila el simulador en el
## hilo principal (se cargan por ruta dentro del hilo).

const RUNNER := "res://addons/nova_battle/sim/hand/ps_battle_runner.gd"
const TEAMS := "res://addons/nova_battle/sim/ps/mod_teams.gd"
const PRNG := "res://addons/nova_battle/sim/hand/ps_prng.gd"
## Formato del combate de prueba (el de los combates de la plantilla).
const FORMAT := "gen9randombattle"

static var _task := -1
static var _waited := false
static var _mutex := Mutex.new()
## Milisegundos que tardó (o -1 si no ha terminado o no empezó).
static var elapsed_ms := -1


## Empieza a calentar (una sola vez por partida; las siguientes no hacen nada).
static func start() -> void:
	if _task >= 0 or Engine.is_editor_hint():
		return
	if not ResourceLoader.exists(RUNNER):
		return
	_task = WorkerThreadPool.add_task(_run, false, "Calentar el combate")


## ¿Ya empezó?
static func started() -> bool:
	return _task >= 0


## Espera a que termine (si empezó). Se puede llamar desde el hilo de carga de un combate.
static func wait() -> void:
	# Cada tarea del WorkerThreadPool se espera una sola vez: el cerrojo hace que, si la esperan a la
	# vez el hilo principal y el de carga del combate, solo uno llame a wait_for_task_completion.
	_mutex.lock()
	if _task >= 0 and not _waited:
		WorkerThreadPool.wait_for_task_completion(_task)
		_waited = true
	_mutex.unlock()


static func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var runner_script: GDScript = load(RUNNER)
	var teams_script: GDScript = load(TEAMS)
	var prng_script: GDScript = load(PRNG)
	if runner_script == null or teams_script == null or prng_script == null:
		elapsed_ms = Time.get_ticks_msec() - t0
		return
	var seed := "1,2,3,4"
	# Un equipo aleatorio (los datos de los equipos) y un combate con él hasta el primer turno (la
	# Pokédex, los movimientos, las habilidades y los objetos de los Pokémon que salen).
	var gen: Array = teams_script.Teams.generate(FORMAT, {"seed": prng_script.new(seed)})
	var team: String = teams_script.Teams.pack(gen)
	var runner: Object = runner_script.new()
	runner.start(FORMAT, seed, {"p1": team, "p2": team}, {"p1": "p1", "p2": "p2"})
	runner.run()
	elapsed_ms = Time.get_ticks_msec() - t0

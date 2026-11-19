// Scripts del Pueblo de prueba (scenes/maps/map_test.tscn, script_file del mapa).
// Lenguaje de Poryscript; guía y lista de comandos: docs/SCRIPTING.md.
// Cada NPC usa una etiqueta en su ObjectEvent.script_label (p. ej. MapTest_EventScript_Profesora).

const LOCALID_LUCARIO = 2
const VAR_CLIMA = VAR_MAPTEST_CLIMA

mapscripts MapTest_MapScripts {
    // Al llegar al mapa: el clima que eligió la Meteoróloga (se guarda en una var de la partida).
    MAP_SCRIPT_ON_TRANSITION {
        switch (var(VAR_CLIMA)) {
            case 1: setweather(WEATHER_RAIN)
            case 2: setweather(WEATHER_DROUGHT)
            case 3: setweather(WEATHER_SNOW)
        }
    }
}

// Combate de entrenador: si ya está vencido, trainerbattle_single sigue al momento.
script MapTest_EventScript_JovenTeo {
    lock
    faceplayer
    trainerbattle_single(TRAINER_JOVEN_TEO, "¡Eh, tú! ¡Si nuestras miradas se cruzan, hay que luchar!", "¡Vaya! ¡Qué fuerte eres!")
    msgbox("Perdí... Tengo que entrenar más con mis Pokémon.")
    release
    end
}

// Pokémon fijo: grita, combate salvaje y, si se le vence o captura, se va para siempre
// (FLAG_HIDE_MAPTEST_LUCARIO es su event_flag en la escena).
script MapTest_EventScript_Lucario {
    lock
    faceplayer
    playmoncry(SPECIES_LUCARIO, 0)
    msgbox("¡Gruaah!")
    closemessage
    waitmoncry
    setwildbattle(SPECIES_LUCARIO, 10)
    dowildbattle
    // Al volver del combate el script sigue aquí, con VAR_RESULT = B_OUTCOME_*.
    if (var(VAR_RESULT) == B_OUTCOME_WON || var(VAR_RESULT) == B_OUTCOME_CAUGHT) {
        removeobject(LOCALID_LUCARIO)
        msgbox("Lucario se ha marchado...")
    } else {
        msgbox("Lucario sigue aquí, mirándote fijamente.")
    }
    release
    end
}

// Pokémon de regalo (una sola vez) y unas Poké Balls.
script MapTest_EventScript_Profesora {
    lock
    faceplayer
    if (flag(FLAG_MAPTEST_RECIBIO_EEVEE)) {
        msgbox("¿Qué tal con Eevee? ¡Cuídalo mucho!")
    } else {
        msgbox("¡Hola, {PLAYER}! Estudio a los Pokémon de este pueblo.
                Toma, te regalo este Eevee. ¿Lo quieres?", MSGBOX_YESNO)
        if (var(VAR_RESULT) == NO) {
            msgbox("Vaya... Si cambias de idea, aquí estaré.")
        } else {
            givemon(SPECIES_EEVEE, 5)
            if (var(VAR_RESULT) == 2) {
                msgbox("Uy, no te cabe ningún Pokémon más...")
            } else {
                setflag(FLAG_MAPTEST_RECIBIO_EEVEE)
                if (var(VAR_RESULT) == 1) {
                    msgbox("¡{PLAYER} ha recibido un Eevee! Lo he mandado al PC.")
                } else {
                    msgbox("¡{PLAYER} ha recibido un Eevee!")
                }
                giveitem(ITEM_POKE_BALL, 5)
            }
        }
    }
    release
    end
}

// Clima: elegir con multichoice; la var VAR_CLIMA hace que dure al volver (mapscripts).
script MapTest_EventScript_Meteorologa {
    lock
    faceplayer
    message("Puedo cambiar el tiempo del pueblo. ¿Qué te apetece?")
    waitmessage
    multichoice(0, 0, "Lluvia|Sol intenso|Nieve|Despejado", FALSE)
    switch (var(VAR_RESULT)) {
        case 0:
            setvar(VAR_CLIMA, 1)
            setweather(WEATHER_RAIN)
        case 1:
            setvar(VAR_CLIMA, 2)
            setweather(WEATHER_DROUGHT)
        case 2:
            setvar(VAR_CLIMA, 3)
            setweather(WEATHER_SNOW)
        case 3:
            setvar(VAR_CLIMA, 0)
            resetweather
        default:
            msgbox("¿No? Pues lo dejo como está.")
            release
            end
    }
    doweather
    msgbox("¡Listo! Y se quedará así aunque te vayas y vuelvas.")
    release
    end
}

// Vars: cuenta las veces que se le habla; a la quinta, un regalo (una vez).
script MapTest_EventScript_Contador {
    lock
    faceplayer
    addvar(VAR_MAPTEST_CHARLAS, 1)
    buffernumberstring(STR_VAR_1, VAR_MAPTEST_CHARLAS)
    if (var(VAR_MAPTEST_CHARLAS) == 1) {
        msgbox("¡Hola! Llevo la cuenta de las veces que hablamos.")
    } elif (var(VAR_MAPTEST_CHARLAS) < 5) {
        msgbox("Ya hemos hablado {STR_VAR_1} veces.")
    } elif (!flag(FLAG_MAPTEST_PREMIO_CHARLAS)) {
        msgbox("¡{STR_VAR_1} veces! Toma, por ser tan hablador.")
        giveitem(ITEM_RARE_CANDY)
        setflag(FLAG_MAPTEST_PREMIO_CHARLAS)
    } else {
        msgbox("{STR_VAR_1} veces... ¡Qué buena memoria tengo!")
    }
    release
    end
}

// Un Charmander de nivel 34 al que le falta 1 punto de experiencia para el 35: para probar la
// subida de nivel en combate (barra, fanfarria, ventana de estadísticas) y la evolución.
// setmonexpleft es un comando de Nova (docs/SCRIPTING_REFERENCIA.md). Se puede pedir más de una vez.
script MapTest_EventScript_Criadora {
    lock
    faceplayer
    msgbox("¡Hola, {PLAYER}! Este Charmander está a punto de subir de nivel:
            le falta un solo punto de experiencia para el 35.

            ¿Lo quieres?", MSGBOX_YESNO)
    if (var(VAR_RESULT) == NO) {
        msgbox("Cuando quieras, aquí estaré.")
    } else {
        givemon(SPECIES_CHARMANDER, 34)
        switch (var(VAR_RESULT)) {
            case 0:
                // Es el último del equipo: puesto = tamaño del equipo - 1.
                getpartysize
                setmonexpleft(VAR_RESULT - 1, 1)
                msgbox("¡{PLAYER} ha recibido un Charmander!
                        Gana un combate con él y verás cómo sube.")
            case 1:
                msgbox("Tu equipo está lleno: lo he mandado al PC.
                        Desde el PC no puedo ajustarle la experiencia...")
            default:
                msgbox("Uy, no te cabe ningún Pokémon más...")
        }
    }
    release
    end
}

// Tienda: pokemart abre COMPRAR / VENDER con la lista de abajo (precio de cada GameItem).
mart MapTest_Mart {
    ITEM_POKE_BALL
    ITEM_GREAT_BALL
    ITEM_POTION
    ITEM_SUPER_POTION
    ITEM_ANTIDOTE
    ITEM_REPEL
    ITEM_ESCAPE_ROPE
    ITEM_NONE
}

script MapTest_EventScript_Tendera {
    lock
    faceplayer
    msgbox("¡Bienvenido a la tienda del pueblo!")
    pokemart(MapTest_Mart)
    msgbox("¡Vuelve cuando quieras!")
    release
    end
}

// Objetos en el suelo: finditem los coge y quita el objeto del mapa (su event_flag se pone y no
// vuelve a salir). Si la mochila está llena, se queda donde está.
script MapTest_EventScript_Pocion {
    lock
    finditem(ITEM_POTION)
    release
    end
}

script MapTest_EventScript_Pokeballs {
    lock
    finditem(ITEM_POKE_BALL, 3)
    release
    end
}

// Objeto oculto: un ObjectEvent sin gráfico (invisible) con su script.
script MapTest_EventScript_BayaOculta {
    lock
    finditem(ITEM_ORAN_BERRY)
    release
    end
}

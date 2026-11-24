// Gimnasio de Prueba (scenes/maps/gimnasio_prueba.tscn; lo hace tools/rpg/build_gimnasio_prueba.py).
// docs/ENTRENADORES.md (entrenadores que te ven y gimnasio).

// Colegial Pablo: entrenador con visión (trainer_type NORMAL, trainer_range 4 en la escena). Al verte
// se acerca con el «!» (RpgTrainerSight) y corre este script; si le hablas, también.
script GimnasioPrueba_EventScript_Colegial {
    lock
    faceplayer
    trainerbattle_single(TRAINER_COLEGIAL_PABLO, "¡Alto ahí! ¡Para ver al líder tendrás que ganarme!", "¡Me has ganado! ¡Lo apuntaré en mi cuaderno!")
    msgbox("Los entrenadores del gimnasio te ven desde lejos. ¡Si pasas por delante, te toca luchar!")
    release
    end
}

// La Chica Lidia no tiene script: es un entrenador solo de inspector (trainer = TRAINER_CHICA_LIDIA),
// con las frases de su data/trainers/chica_lidia.tres.

// El líder, como el de Ciudad Hiún en B2W2 (pokebw2 res/field/scripts/aspertia_city_gym.s): si ya tienes
// la medalla (TrainerCardHasBadge 0), su frase; si no, combate y, al ganar, TrainerCardAddBadge 0 con la
// fanfarria SEQ_ME_BADGE, y la MT83 (Avivar) de premio.
script GimnasioPrueba_EventScript_Lider {
    lock
    faceplayer
    checkbadge(BADGE_BASIC)
    if (var(VAR_RESULT) == 1) {
        msgbox("En Teselia hay ocho gimnasios y ocho medallas.\pSi eres entrenador, ¡intenta conseguirlas todas!")
        release
        end
    }
    trainerbattle_single(TRAINER_LIDER_CHEREN, "Soy Cheren, el líder de este gimnasio.\pIgual que este es tu primer desafío, este es mi primer combate como líder.\p¡Demos lo mejor de nosotros!", "Ya veo... Has sacado lo mejor de tus Pokémon.", GimnasioPrueba_EventScript_LiderVencido)
    release
    end
}

script GimnasioPrueba_EventScript_LiderVencido {
    msgbox("Me alegro mucho de que hayas sido mi primer aspirante.\pToma esto, en honor a la fuerza que habéis demostrado tú y tus Pokémon.")
    setbadge(BADGE_BASIC)
    playfanfare(MUS_OBTAIN_BADGE)
    message("¡{PLAYER} ha recibido la Medalla Básica de Cheren!")
    waitmessage
    waitfanfare
    closemessage
    msgbox("Esta es tu primera medalla, la Medalla Básica.\pY quiero que te lleves también esto.")
    giveitem(ITEM_TM83)
    msgbox("La MT83 contiene Avivar: sube el Ataque y el Ataque Especial de quien lo usa.\pLas MT se pueden usar tantas veces como quieras.")
    release
    end
}

script GimnasioPrueba_EventScript_Guia {
    lock
    faceplayer
    msgbox("¡Hola, aspirante! Este es el Gimnasio de Prueba.\pLos entrenadores te verán si pasas por delante. ¡Prepárate bien!")
    release
    end
}

// La salida (disparador de casillas de la fila de abajo): al Pueblo de Prueba, junto al guía.
script GimnasioPrueba_EventScript_Salida {
    warp(MAP_MAP_TEST, 42, 21)
    end
}

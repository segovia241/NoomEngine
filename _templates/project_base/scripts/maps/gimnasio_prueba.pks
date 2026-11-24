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

// El líder (la medalla llega con setbadge).
script GimnasioPrueba_EventScript_Lider {
    lock
    faceplayer
    msgbox("Soy Cheren, el líder de este gimnasio.")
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

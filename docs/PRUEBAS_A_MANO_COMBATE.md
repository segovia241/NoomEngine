# Pruebas a mano: combate (UI, dobles, megaevolución)

Lo de los prompts 205-210 (rama `claude-megaevolucion`). Antes de probar, cierra el juego y vuelve a
lanzarlo desde Nova (el sandbox copia la plantilla al arrancar). Marca cada punto al comprobarlo.

Pruebas automáticas que pasan: `test_megaevolucion`, `test_battle_stage`, `test_combate_doble`,
`test_battle_fx`. `test_battle_sequence` ya fallaba antes de estos cambios. `test_climas_combate` pasó
en las tandas anteriores; en la última se paró a mano.

## Caja de mensajes y menús
- [ ] La caja de mensajes es solo un fondo gris medio transparente con letra blanca (sin marco ni sombra).
- [ ] Las acciones (LUCHAR, MOCHILA, POKéMON, HUIR) son solo texto; la elegida en blanco con «> », las
      demás en gris. Las flechas mueven en una cuadrícula de 2×2.
- [ ] Los movimientos salen en texto con sus PP («Lanzallamas  15/15»).
- [ ] Un clic en una opción la elige.
- [ ] Al elegir el ataque desaparece el menú de abajo; la caja solo se ve cuando hay mensaje.
- [ ] Mientras se ve una animación (ataque, megaevolución) la caja de mensajes se oculta y vuelve con
      el siguiente mensaje; entre dos mensajes seguidos no parpadea.
- [ ] Debajo de la caja transparente se ve el fondo del escenario (hierba), no un hueco.

## Posiciones y escala
- [ ] Individual: tu Pokémon a ×1,5 y algo más abajo que antes; el rival igual que siempre.
- [ ] Dobles: tus dos Pokémon a ×1,5, a la misma altura, más separados y algo a la izquierda.
- [ ] Dobles: los dos rivales a la misma altura (antes el de la izquierda estaba más alto) y algo a la derecha.
- [ ] Los suelos (plataformas) no se ven.
- [ ] Una animación de estado (parálisis) no encoge a tu Pokémon.

## Megaevolución (tu Pokémon con Megapiedra y el Mega Aro)
- [ ] Al megaevolucionar entra desde la izquierda una franja con un retrato provisional (silueta 64×64).
- [ ] La caja dice «¡Presta atención a la llamada de mi corazón, Piedra Activadora!» y **espera a que
      pulses A** (o hagas clic en la caja); luego «Trasciende la evolución... ¡Mega Evolución!» y espera otra vez.
- [ ] Al acabar la frase la franja se va y empieza la animación: todo se oscurece menos tu Pokémon.
- [ ] La cámara se acerca un poco, centrada en el Pokémon, y se ve entero.
- [ ] Rayos largos y ordenados caen hacia el Pokémon; estelas lo rodean (la mitad de atrás por detrás de él).
- [ ] Ninguna partícula queda detrás del suelo; la esfera blanca va por delante y lo tapa entero.
- [ ] No sale el icono de la Megapiedra en la animación.
- [ ] Debajo de la luz cambia a la forma mega: fogonazo, onda y rayos hacia fuera; la cámara tiembla.
- [ ] «¡X ha megaevolucionado!», vuelve la luz y la cámara al encuadre normal.
- [ ] Mega Charizard X animado; Mega Lucario con su sprite fijo (no hay animado de momento).
- [ ] La megaevolución del rival: sin franja ni frase, con «¡X reacciona a la Megapiedra!».
- [ ] Con Opciones > Animaciones de combate: NO, cambia de forma sin la transición.

## Climas (prompt 200)
- [ ] Granizo / tormenta de arena: mensaje al empezar, daño con «salvaje» / «enemigo», mensaje al acabar.
- [ ] En los turnos que sigue el clima no sale mensaje (como B2W2).

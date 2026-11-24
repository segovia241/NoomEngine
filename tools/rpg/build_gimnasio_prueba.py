#!/usr/bin/env python3
"""El gimnasio de ejemplo de la plantilla: _templates/project_base/scenes/maps/gimnasio_prueba.tscn.

Una sala de 13 × 18 casillas con los tiles del Centro Pokémon de Teselia (unova_pokecenter: suelo de
baldosas y pared), dos entrenadores que te ven (docs/ENTRENADORES.md) y el líder, que da la medalla y
una MT (docs/GIMNASIO.md). Sus scripts están en scripts/maps/gimnasio_prueba.pks (a mano).

  - Colegial Pablo (TRAINER_COLEGIAL_PABLO): con script (.pks), mira a la derecha y ve 4 casillas.
  - Chica Lidia (TRAINER_CHICA_LIDIA): sin script, solo con el inspector (`trainer`), ve a los cuatro
    lados 4 casillas y habla con las frases de su TrainerData.
  - El líder (TRAINER_LIDER_CHEREN): al fondo; checkbadge / setbadge (Medalla Básica) y la MT.
  - La salida: un disparador de casillas en la fila de abajo que lleva al Pueblo de Prueba.

Se entra desde el Pueblo de Prueba hablando con el guía del gimnasio (map_test.pks).
Uso: python3 tools/rpg/build_gimnasio_prueba.py
"""
import base64
import os
import struct

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "_templates", "project_base", "scenes", "maps", "gimnasio_prueba.tscn")

ANCHO, ALTO = 13, 18
TILE = 16
# Tiles de unova_pokecenter.tres (los mismos que pokecenter.tscn): pared (2 filas que alternan
# columnas 2 y 3) y suelo (patrón de 8 × 4 de las filas 8 a 11).
PARED = [[(2, 4), (3, 4)], [(2, 5), (3, 5)]]
# Plantas de las esquinas (2 casillas de alto) y alfombra de la salida.
PLANTA_IZQ = [(6, 34), (6, 35)]
PLANTA_DER = [(7, 34), (7, 35)]
ALFOMBRA = [(1, 21), (2, 21)]
# Permisos: columna 0 pasable, 1 bloqueado; fila 3 = elevación 3.
PASA, BLOQUEA = (0, 3), (1, 3)

SALIDA_X = 6


def tile_data(cells):
    """PackedByteArray de un TileMapLayer: versión 0 y, por casilla, x, y, fuente, atlas x, atlas y,
    alternativa (int16)."""
    b = bytearray(struct.pack("<H", 0))
    for (x, y), (ax, ay) in sorted(cells.items(), key=lambda kv: (kv[0][1], kv[0][0])):
        b += struct.pack("<hhhhhh", x, y, 0, ax, ay, 0)
    return base64.b64encode(bytes(b)).decode()


def capas():
    bottom, middle, perm = {}, {}, {}
    for y in range(ALTO):
        for x in range(ANCHO):
            if y < 2:
                bottom[(x, y)] = PARED[y][x % 2]
                perm[(x, y)] = BLOQUEA
            else:
                bottom[(x, y)] = (x % 8, 8 + (y - 2) % 4)
                perm[(x, y)] = PASA
    for i, y in enumerate((2, 3)):
        middle[(0, y)] = PLANTA_IZQ[i]
        middle[(ANCHO - 1, y)] = PLANTA_DER[i]
        perm[(0, y)] = BLOQUEA
        perm[(ANCHO - 1, y)] = BLOQUEA
    middle[(SALIDA_X, ALTO - 1)] = ALFOMBRA[0]
    middle[(SALIDA_X + 1, ALTO - 1)] = ALFOMBRA[1]
    return bottom, middle, perm


def pos(x, y):
    return "Vector2(%d, %d)" % (x * TILE, y * TILE)


def main():
    bottom, middle, perm = capas()
    out = f'''[gd_scene format=4]

[ext_resource type="Script" path="res://scripts/maps/map_test.gd" id="1_map"]
[ext_resource type="Resource" path="res://data/music/aspertia_city.tres" id="2_music"]
[ext_resource type="TileSet" path="res://data/tilesets/unova_pokecenter.tres" id="3_tiles"]
[ext_resource type="TileSet" path="res://data/tilesets/permissions.tres" id="4_perm"]
[ext_resource type="Script" path="res://addons/nova_rpg/player_avatar.gd" id="5_player"]
[ext_resource type="Resource" path="res://data/characters/brendan_mach_bike.tres" id="6_mach"]
[ext_resource type="Resource" path="res://data/characters/brendan_acro_bike.tres" id="7_acro"]
[ext_resource type="Resource" path="res://data/characters/brendan_surfing.tres" id="8_surf"]
[ext_resource type="Resource" path="res://data/characters/brendan_field_move.tres" id="9_move"]
[ext_resource type="Resource" path="res://data/characters/player_normal.tres" id="10_normal"]
[ext_resource type="Script" path="res://addons/nova_rpg/object_event.gd" id="11_obj"]
[ext_resource type="Resource" path="res://data/characters/bw2/youngster.tres" id="12_young"]
[ext_resource type="Resource" path="res://data/characters/bw2/lass.tres" id="13_lass"]
[ext_resource type="Resource" path="res://data/characters/bw2/ace_trainer_m.tres" id="14_leader"]
[ext_resource type="Resource" path="res://data/characters/bw2/scientist_m.tres" id="15_guide"]
[ext_resource type="Script" path="res://addons/nova_rpg/rpg_coord_event.gd" id="16_coord"]

[node name="GimnasioPrueba" type="Node2D"]
script = ExtResource("1_map")
map_size = Vector2i({ANCHO}, {ALTO})
script_file = "res://scripts/maps/gimnasio_prueba.pks"
start_menu_items = PackedStringArray()
environment = "indoor"
post_fx = false
map_name = "Gimnasio de Prueba"
show_map_name = false
music = ExtResource("2_music")

[node name="Void" type="ColorRect" parent="."]
z_index = -1
offset_left = -400.0
offset_top = -400.0
offset_right = {ANCHO * TILE + 400}.0
offset_bottom = {ALTO * TILE + 400}.0
color = Color(0, 0, 0, 1)

[node name="Bottom" type="TileMapLayer" parent="."]
tile_map_data = PackedByteArray("{tile_data(bottom)}")
tile_set = ExtResource("3_tiles")

[node name="Middle" type="TileMapLayer" parent="."]
tile_map_data = PackedByteArray("{tile_data(middle)}")
tile_set = ExtResource("3_tiles")

[node name="Top" type="TileMapLayer" parent="."]
tile_set = ExtResource("3_tiles")

[node name="Permissions" type="TileMapLayer" parent="."]
modulate = Color(1, 1, 1, 0.5)
tile_map_data = PackedByteArray("{tile_data(perm)}")
tile_set = ExtResource("4_perm")

[node name="Objects" type="Node2D" parent="."]

[node name="Player" type="Node2D" parent="Objects"]
position = {pos(SALIDA_X, ALTO - 2)}
script = ExtResource("5_player")
graphics_mach_bike = ExtResource("6_mach")
graphics_acro_bike = ExtResource("7_acro")
graphics_surfing = ExtResource("8_surf")
graphics_field_move = ExtResource("9_move")
graphics = ExtResource("10_normal")
movement_type = 11

[node name="Colegial" type="Node2D" parent="Objects"]
position = {pos(2, 12)}
script = ExtResource("11_obj")
graphics = ExtResource("12_young")
movement_type = 10
trainer_type = 1
trainer_range = 4
local_id = 1
script_label = "GimnasioPrueba_EventScript_Colegial"

[node name="Chica" type="Node2D" parent="Objects"]
position = {pos(10, 8)}
script = ExtResource("11_obj")
graphics = ExtResource("13_lass")
movement_type = 9
trainer_type = 2
trainer_range = 4
trainer = "TRAINER_CHICA_LIDIA"
local_id = 2

[node name="Lider" type="Node2D" parent="Objects"]
position = {pos(SALIDA_X, 3)}
script = ExtResource("11_obj")
graphics = ExtResource("14_leader")
movement_type = 8
local_id = 3
script_label = "GimnasioPrueba_EventScript_Lider"

[node name="Guia" type="Node2D" parent="Objects"]
position = {pos(SALIDA_X + 2, ALTO - 3)}
script = ExtResource("11_obj")
graphics = ExtResource("15_guide")
movement_type = 9
local_id = 4
script_label = "GimnasioPrueba_EventScript_Guia"

[node name="Eventos" type="Node2D" parent="."]

[node name="Salida" type="Node2D" parent="Eventos"]
position = {pos(SALIDA_X - 1, ALTO - 1)}
script = ExtResource("16_coord")
script_label = "GimnasioPrueba_EventScript_Salida"
size = Vector2i(3, 1)

[node name="Warps" type="Node2D" parent="."]
'''
    with open(OUT, "w", encoding="utf-8") as f:
        f.write(out)
    print("Escrito", os.path.relpath(OUT, ROOT))


if __name__ == "__main__":
    main()

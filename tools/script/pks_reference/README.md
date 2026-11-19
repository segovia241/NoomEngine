# Referencia del compilador .pks

Genera `tests/data/pks_reference.json`: los programas de las pruebas de Poryscript (`../poryscript`,
sus `*_test.go`), cada uno compilado por Poryscript con optimize sí/no y con marcadores de línea. La
salida, o el error, es lo que `tests/test_pks_compiler.gd` exige al compilador de
`addons/nova_script/compiler/`.

```
cd tools/script/pks_reference
GOFLAGS=-mod=mod go run . ../../../tests/data/pks_reference.json [más.pks ...]
```

Necesita Go y el repositorio de Poryscript al lado de NoomEngine. Guía: `docs/guia_claude/05_scripting.md`.

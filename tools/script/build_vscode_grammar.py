#!/usr/bin/env python3
"""Coloreado de los .pks para VS Code: tools/vscode/pks-language/syntaxes/pks.tmLanguage.json.

Gramática TextMate con las palabras clave de Poryscript, los comandos de
addons/nova_script/runtime/pks_commands.gd (los c["nombre"]) y los movimientos de
addons/nova_script/config/movements.json (más los de Nova: NOVA_MOVEMENTS de nova_script.gd). Volver a lanzarla tras añadir comandos al addon (los
registrados desde el juego con NovaScript.register_command se pueden añadir en EXTRA_COMMANDS).

Uso: python3 tools/script/build_vscode_grammar.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
COMMANDS = os.path.join(ROOT, "addons", "nova_script", "runtime", "pks_commands.gd")
MOVEMENTS = os.path.join(ROOT, "addons", "nova_script", "config", "movements.json")
NOVA_SCRIPT = os.path.join(ROOT, "addons", "nova_script", "runtime", "nova_script.gd")
OUT = os.path.join(ROOT, "tools", "vscode", "pks-language", "syntaxes", "pks.tmLanguage.json")
## Comandos propios del juego (NovaScript.register_command) que también se quieren colorear.
EXTRA_COMMANDS = []


def alternation(words):
    return "|".join(re.escape(w) for w in sorted(set(words), key=len, reverse=True))


def main():
    with open(COMMANDS, encoding="utf-8") as f:
        cmds = set(re.findall(r'c\["([a-z_0-9]+)"\]', f.read()))
    for cond in ("lt", "eq", "gt", "le", "ge", "ne"):
        cmds.update(("goto_if_" + cond, "call_if_" + cond))
    cmds.update(EXTRA_COMMANDS)
    with open(MOVEMENTS, encoding="utf-8") as f:
        moves = set(json.load(f).keys())
    with open(NOVA_SCRIPT, encoding="utf-8") as f:
        block = re.search(r"const NOVA_MOVEMENTS := \{(.*?)\}", f.read(), re.S)
    if block:
        moves.update(re.findall(r'"([a-z_0-9]+)"\s*:', block.group(1)))
    grammar = {
        "$schema": "https://raw.githubusercontent.com/martinring/tmlanguage/master/tmlanguage.json",
        "name": "Nova Script (.pks)",
        "scopeName": "source.pks",
        "fileTypes": ["pks"],
        "patterns": [{"include": "#comment"}, {"include": "#raw"}, {"include": "#toplevel"}, {"include": "#body"}],
        "repository": {
            "comment": {"patterns": [
                {"name": "comment.line.double-slash.pks", "match": "//.*$"},
                {"name": "comment.line.number-sign.pks", "match": "#.*$"}]},
            "raw": {"name": "meta.embedded.raw.pks", "begin": "\\b(raw)\\s*(`)", "end": "`",
                    "beginCaptures": {"1": {"name": "storage.type.raw.pks"}, "2": {"name": "punctuation.definition.raw.begin.pks"}},
                    "endCaptures": {"0": {"name": "punctuation.definition.raw.end.pks"}},
                    "patterns": [
                        {"name": "entity.name.label.pks", "match": "^\\s*\\w+::?"},
                        {"name": "string.quoted.double.pks", "match": "\"(?:[^\"\\\\]|\\\\.)*\""},
                        {"name": "keyword.other.directive.pks", "match": "\\.[a-z0-9]+\\b"},
                        {"name": "constant.numeric.pks", "match": "\\b(0x[0-9a-fA-F]+|\\d+)\\b"}]},
            "toplevel": {"patterns": [
                {"match": "\\b(script|text|movement|mart|mapscripts)\\b(?:\\s*\\(\\s*(global|local)\\s*\\))?\\s+([A-Za-z_]\\w*)",
                 "captures": {"1": {"name": "storage.type.pks"}, "2": {"name": "storage.modifier.pks"},
                              "3": {"name": "entity.name.function.pks"}}},
                {"match": "\\b(const)\\s+([A-Za-z_]\\w*)",
                 "captures": {"1": {"name": "storage.type.const.pks"}, "2": {"name": "variable.other.constant.pks"}}}]},
            "body": {"patterns": [
                {"include": "#comment"},
                {"include": "#string"},
                {"name": "keyword.control.pks", "match": "\\b(if|elif|else|while|do|break|continue|switch|case|default|poryswitch)\\b"},
                {"name": "keyword.control.flow.pks", "match": "\\b(end|return|goto|call)\\b"},
                {"name": "support.function.operator.pks", "match": "\\b(flag|var|defeated|value|moves|format)\\s*(?=\\()"},
                {"name": "constant.language.boolean.pks", "match": "\\b(TRUE|FALSE|true|false|YES|NO)\\b"},
                {"name": "entity.name.label.pks", "match": "^\\s*(?!(?:default|case)\\b)[A-Za-z_]\\w*(?:\\s*\\(\\s*(?:global|local)\\s*\\))?\\s*:(?!:)\\s*$"},
                {"name": "support.constant.map-script.pks", "match": "\\bMAP_SCRIPT_[A-Z0-9_]+\\b"},
                {"name": "variable.other.flag.pks", "match": "\\bFLAG_[A-Za-z0-9_]+\\b"},
                {"name": "variable.other.var.pks", "match": "\\b(VAR_[A-Za-z0-9_]+|STR_VAR_[1-3])\\b"},
                {"name": "constant.other.game.pks",
                 "match": "\\b(SPECIES|ITEM|MOVE|TRAINER|WEATHER|MSGBOX|B_OUTCOME|DIR|OBJ_EVENT_ID|LOCALID|SE|MUS|MAP|CAMERA|EMOTE|SPEED|AXIS|FADE)_[A-Z0-9_]+\\b"},
                {"name": "support.function.command.pks", "match": "\\b(" + alternation(cmds) + ")\\b"},
                {"name": "support.function.movement.pks", "match": "\\b(" + alternation(moves) + ")\\b"},
                {"name": "constant.numeric.pks", "match": "-?\\b(0x[0-9a-fA-F]+|\\d+)\\b"},
                {"name": "keyword.operator.pks", "match": "==|!=|<=|>=|&&|\\|\\||[<>!*=]"},
                {"name": "variable.other.constant.pks", "match": "\\b[A-Z][A-Z0-9_]+\\b"}]},
            "string": {"patterns": [
                {"name": "string.quoted.double.pks", "begin": "(?:\\b([a-z]+))?(\")", "end": "\"",
                 "beginCaptures": {"1": {"name": "storage.type.string.pks"}, "2": {"name": "punctuation.definition.string.begin.pks"}},
                 "endCaptures": {"0": {"name": "punctuation.definition.string.end.pks"}},
                 "patterns": [
                     {"name": "constant.character.escape.linebreak.pks", "match": "\\\\[nlpN]"},
                     {"name": "constant.character.escape.pks", "match": "\\\\."},
                     {"name": "variable.parameter.placeholder.pks", "match": "\\{[A-Z0-9_]+\\}"},
                     {"name": "punctuation.terminator.string.pks", "match": "\\$(?=\")"}]}]},
        },
    }
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as f:
        json.dump(grammar, f, indent=1, ensure_ascii=False)
    print(f"{OUT}: {len(cmds)} comandos, {len(moves)} movimientos")


if __name__ == "__main__":
    main()

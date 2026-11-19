
#!/usr/bin/env bash
set -euo pipefail

# Instalador Nova Script (.pks)
# Code - OSS / VS Code / VSCodium
# Requiere: python3

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=================================="
echo " Nova Script - Instalador"
echo "=================================="

if ! command -v python3 >/dev/null 2>&1; then
    echo "ERROR: Necesitas python3"
    exit 1
fi

# Seleccionar editor
if command -v code-oss >/dev/null 2>&1; then
    EDITOR="code-oss"
elif command -v codium >/dev/null 2>&1; then
    EDITOR="codium"
elif command -v code >/dev/null 2>&1; then
    EDITOR="code"
else
    echo "ERROR: No se encontró un editor compatible"
    exit 1
fi

echo "Editor detectado: $EDITOR"

# Crear VSIX válido desde los archivos de la extensión
VSIX="$(python3 - "$SRC" <<'PY'
import json
import os
import sys
import zipfile
import xml.etree.ElementTree as ET

src = sys.argv[1]

with open(os.path.join(src, "package.json"), encoding="utf-8") as f:
    pkg = json.load(f)

name = pkg["name"]
publisher = pkg["publisher"]
version = pkg["version"]
display = pkg.get("displayName", name)
description = pkg.get("description", "")
engine = pkg["engines"]["vscode"]

required = [
    "package.json",
    "language-configuration.json",
    "syntaxes/pks.tmLanguage.json",
    "snippets/pks.json",
]

for path in required:
    if not os.path.isfile(os.path.join(src, path)):
        sys.exit(f"ERROR: Falta {path}")

vsix = os.path.join(src, f"{publisher}.{name}-{version}.vsix")

# Manifiesto VSIX
ns = "http://schemas.microsoft.com/developer/vsx-schema/2011"
ET.register_namespace("", ns)

root = ET.Element(f"{{{ns}}}PackageManifest", {
    "Version": "2.0.0"
})

metadata = ET.SubElement(root, f"{{{ns}}}Metadata")
ET.SubElement(metadata, f"{{{ns}}}Identity", {
    "Id": name,
    "Version": version,
    "Publisher": publisher,
    "Language": "en-US"
})
ET.SubElement(metadata, f"{{{ns}}}DisplayName").text = display
ET.SubElement(metadata, f"{{{ns}}}Description").text = description
ET.SubElement(metadata, f"{{{ns}}}Categories").text = ",".join(
    pkg.get("categories", ["Programming Languages"])
)

installation = ET.SubElement(root, f"{{{ns}}}Installation")
ET.SubElement(installation, f"{{{ns}}}InstallationTarget", {
    "Id": "Microsoft.VisualStudio.Code"
})

dependencies = ET.SubElement(root, f"{{{ns}}}Dependencies")

assets = ET.SubElement(root, f"{{{ns}}}Assets")
ET.SubElement(assets, f"{{{ns}}}Asset", {
    "Type": "Microsoft.VisualStudio.Code.Manifest",
    "Path": "extension/package.json"
})

# Tipos de contenido OPC
types_ns = "http://schemas.openxmlformats.org/package/2006/content-types"
ET.register_namespace("", types_ns)
types = ET.Element(f"{{{types_ns}}}Types")

for ext, content in [
    ("json", "application/json"),
    ("xml", "text/xml"),
    ("md", "text/markdown"),
    ("png", "image/png"),
    ("txt", "text/plain"),
    ("svg", "image/svg+xml"),
]:
    ET.SubElement(types, f"{{{types_ns}}}Default", {
        "Extension": ext,
        "ContentType": content
    })

ET.SubElement(types, f"{{{types_ns}}}Override", {
    "PartName": "/extension.vsixmanifest",
    "ContentType": "text/xml"
})

with zipfile.ZipFile(vsix, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr(
        "extension.vsixmanifest",
        ET.tostring(root, encoding="utf-8", xml_declaration=True)
    )
    z.writestr(
        "[Content_Types].xml",
        ET.tostring(types, encoding="utf-8", xml_declaration=True)
    )

    for current, dirs, files in os.walk(src):
        dirs[:] = [
            d for d in dirs
            if d not in (".git", "node_modules", ".vscode")
        ]
        for filename in files:
            full = os.path.join(current, filename)
            rel = os.path.relpath(full, src)

            if filename.endswith(".vsix"):
                continue
            if rel in ("install.sh",):
                continue

            z.write(full, "extension/" + rel)

print(vsix)
PY
)"

echo "VSIX generado: $VSIX"

# Instalar mediante el gestor del editor
echo "Instalando extensión..."
"$EDITOR" --install-extension "$VSIX" --force

echo ""
echo "Verificando instalación..."

if "$EDITOR" --list-extensions |
    grep -Fxiq "nova.pks-language"; then
    echo "OK: nova.pks-language instalada correctamente"
else
    echo "AVISO: La extensión no aparece en la lista."
    echo "Revisa los mensajes del instalador."
    exit 1
fi

echo ""
echo "=================================="
echo " Instalación completada"
echo "=================================="
echo "Reinicia Code - OSS."

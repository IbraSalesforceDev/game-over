"""Genera ComederoJugoso.rbxlx a partir de los scripts Luau de la skill.

Uso: python3 generar-rbxlx.py
El .rbxlx resultante se abre en Roblox Studio (Archivo > Abrir) y se prueba con Play.
"""
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SKILL = AQUI.parents[1] / ".claude" / "skills" / "roblox-modelos-jugosos" / "assets"


def cdata(texto: str) -> str:
    # "]]>" no puede aparecer dentro de un CDATA: se parte en dos bloques.
    return "<![CDATA[" + texto.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def script(clase: str, nombre: str, ref: str, fuente: str) -> str:
    return f"""    <Item class="{clase}" referent="{ref}">
      <Properties>
        <string name="Name">{nombre}</string>
        <ProtectedString name="Source">{cdata(fuente)}</ProtectedString>
      </Properties>
    </Item>
"""


def main() -> None:
    modulo = (SKILL / "ModeloJugoso.lua").read_text(encoding="utf-8")
    ejemplo = (SKILL / "ejemplo-comedero.lua").read_text(encoding="utf-8")
    xml = f"""<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">
  <Item class="Workspace" referent="RBX0">
    <Properties>
      <string name="Name">Workspace</string>
    </Properties>
  </Item>
  <Item class="ReplicatedStorage" referent="RBX1">
    <Properties>
      <string name="Name">ReplicatedStorage</string>
    </Properties>
{script("ModuleScript", "ModeloJugoso", "RBX2", modulo)}  </Item>
  <Item class="ServerScriptService" referent="RBX3">
    <Properties>
      <string name="Name">ServerScriptService</string>
    </Properties>
{script("Script", "Comedero", "RBX4", ejemplo)}  </Item>
</roblox>
"""
    destino = AQUI / "ComederoJugoso.rbxlx"
    destino.write_text(xml, encoding="utf-8")
    print("Escrito", destino)


if __name__ == "__main__":
    main()

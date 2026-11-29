"""Genera MundoJugoso.rbxlx a partir de los scripts Luau de la skill roblox-modelos-jugosos.

Uso: python3 generar-rbxlx.py
El .rbxlx resultante se abre en Roblox Studio (Archivo > Abrir) y se prueba con Play.
"""
from pathlib import Path

AQUI = Path(__file__).resolve().parent
SKILL = AQUI.parents[1] / ".claude" / "skills" / "roblox-modelos-jugosos" / "assets"
_ref = 0


def cdata(texto: str) -> str:
    # "]]>" no puede aparecer dentro de un CDATA: se parte en dos bloques.
    return "<![CDATA[" + texto.replace("]]>", "]]]]><![CDATA[>") + "]]>"


def item(clase: str, nombre: str, hijos: str = "", fuente: str | None = None) -> str:
    global _ref
    _ref += 1
    props = f'<string name="Name">{nombre}</string>'
    if fuente is not None:
        props += f'<ProtectedString name="Source">{cdata(fuente)}</ProtectedString>'
    return f'<Item class="{clase}" referent="RBX{_ref}"><Properties>{props}</Properties>{hijos}</Item>\n'


def leer(nombre: str) -> str:
    return (SKILL / nombre).read_text(encoding="utf-8")


def main() -> None:
    modulos = "".join(item("ModuleScript", n, fuente=leer(f"{n}.lua")) for n in ("ModeloJugoso", "Mascotas", "Escenario", "InterfazJugosa"))
    xml = (
        '<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n'
        + item("Workspace", "Workspace")
        + item("ReplicatedStorage", "ReplicatedStorage", modulos)
        + item("ServerScriptService", "ServerScriptService", item("Script", "Escaparate", fuente=leer("ejemplo-escaparate.lua")))
        + item("StarterPlayer", "StarterPlayer",
               item("StarterPlayerScripts", "StarterPlayerScripts", item("LocalScript", "InterfazMuestra", fuente=leer("ejemplo-interfaz.lua"))))
        + "</roblox>\n"
    )
    viejo = AQUI / "ComederoJugoso.rbxlx"
    if viejo.exists():
        viejo.unlink()
    destino = AQUI / "MundoJugoso.rbxlx"
    destino.write_text(xml, encoding="utf-8")
    print("Escrito", destino)


if __name__ == "__main__":
    main()

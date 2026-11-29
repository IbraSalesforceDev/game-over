# Mundo jugoso

Prueba de la skill `roblox-modelos-jugosos` (en `.claude/skills/`), que es lo
que se pasa a otra sesión de Claude para que cree skins y mundos de Roblox con
este estilo.

## Versión Roblox

`MundoJugoso.rbxlx`: ábrelo en Roblox Studio (Archivo → Abrir) y pulsa Play.
Lleva exactamente los scripts de la skill:

| Dónde | Qué |
|---|---|
| ReplicatedStorage | ModuleScripts `ModeloJugoso`, `Mascotas`, `Escenario` |
| ServerScriptService | Script `MundoJugoso` (mundo + reglas) |
| StarterPlayer > StarterPlayerScripts | LocalScript `HUDJugoso` (interfaz) |

Para que salgan los studs y la tierra pixelada, sube
`.claude/skills/roblox-modelos-jugosos/assets/texturas/studs.png` y `tierra.png`
con el Asset Manager y pega sus IDs en el `CONFIG` del script `MundoJugoso`.
Sin ellas se ve con colores planos. Los sonidos van igual (`TU_ID`).

Si cambias los scripts de la skill, regenera el archivo:

```bash
python3 generar-rbxlx.py
```

## Vista previa web

`index.html`: la misma idea hecha con three.js, para ver el aspecto buscado sin
abrir Studio. Es la imagen de referencia de la skill (`assets/objetivo-visual.png`).

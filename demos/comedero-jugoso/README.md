# Prueba del kit de estilo

Prueba de la skill `roblox-modelos-jugosos` (en `.claude/skills/`), que es lo
que se pasa a otra sesión de Claude para que cree skins, mapas e interfaz de
Roblox con el estilo de los simuladores de bloques.

## En Roblox Studio

`MundoJugoso.rbxlx`: ábrelo en Roblox Studio (Archivo → Abrir) y pulsa **Play**
(en modo edición está vacío: los scripts construyen todo al empezar).

| Dónde | Qué |
|---|---|
| ReplicatedStorage | ModuleScripts `ModeloJugoso`, `Mascotas`, `Escenario`, `InterfazJugosa` |
| ServerScriptService | Script `Escaparate` (trozo de mapa con todas las piezas y las 5 skins) |
| StarterPlayer > StarterPlayerScripts | LocalScript `InterfazMuestra` (HUD, hotbar, Índice y Tienda) |

Para que salgan los studs, sube
`.claude/skills/roblox-modelos-jugosos/assets/texturas/studs.png` con el Asset
Manager y pega su ID en `texturaStuds` del script `Escaparate`.

Si cambias los scripts de la skill, regenera el archivo:

```bash
python3 generar-rbxlx.py
```

## Imágenes de referencia

Las de `.claude/skills/roblox-modelos-jugosos/assets/referencias/` muestran el
aspecto buscado. `index.html` es una vista previa web anterior (con más brillo y
otro estilo de animales) y ya no es la referencia.

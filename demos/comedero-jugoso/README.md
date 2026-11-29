# Comedero jugoso

Prueba de la skill `roblox-modelos-jugosos`: un mini juego de lanzar fruta a
animales coloridos, en dos versiones.

## Versión web (se ve ya, sin instalar nada)

`index.html`: escena 3D hecha con three.js. Ábrelo en el navegador.

- Toca un animal, el cesto o el botón **¡Lanzar!** (o la barra espaciadora).
- Cada bocado da dinero; 1 de cada 10 es **crítico** (×3, efectos dorados).
- Con el dinero desbloqueas animales de más rareza en la **Tienda**:
  Pollito (común) → Cerdito (raro) → Zorro (épico) → Dragoncito (legendario).
- Mejoras: lanzador automático y fruta dorada (×2).
- Cada 45 s hay **lluvia dorada**: 12 s con recompensas ×2.
- Arrastra para girar la cámara; rueda o pellizco para acercar.
- El progreso se guarda en el navegador.

## Versión Roblox

`ComederoJugoso.rbxlx`: ábrelo en Roblox Studio (Archivo → Abrir) y pulsa
Play. Lleva el módulo `ModeloJugoso` en ReplicatedStorage y el script
`Comedero` en ServerScriptService, sacados tal cual de la skill. Construye el
suelo, el pollito en su pedestal y el cesto: haz clic en el cesto para lanzar.

Los sonidos están como `rbxassetid://TU_ID` en el `CONFIG` del script: pon
IDs de la Toolbox (busca "munch" y "coin").

Si cambias los scripts de la skill, regenera el archivo:

```bash
python3 generar-rbxlx.py
```

# Muestra del kit de estilo

`MuestraIsla.rbxlx` enseña en Roblox Studio cómo queda lo que hace la skill
`roblox-modelos-jugosos` (en `.claude/skills/`).

- **Al abrirlo** (Archivo → Abrir) ya se ve la isla flotante construida: suelo
  de studs, césped que gotea, casita, estanque, corral con las 5 mascotas voxel,
  incubadora con su huevo e islotes alrededor. La cámara empieza mirándola.
- **Al pulsar Play** las mascotas flotan y reaccionan al clic, salen sus nombres
  y aparece la interfaz: contadores, Mochila, ficha de mascota e Incubadora.

Para ver los studs, sube
`.claude/skills/roblox-modelos-jugosos/assets/texturas/studs.png` con el Asset
Manager y pega esto en la barra de comandos de Studio, cambiando el número por
el ID de la imagen:

```lua
for _, t in ipairs(workspace:GetDescendants()) do if t:IsA("Texture") then t.Texture = "rbxassetid://123" end end
```

Para regenerarlo después de cambiar la skill (necesita `npm i fengari`):

```bash
node .claude/skills/roblox-modelos-jugosos/scripts/exportar-rbxlx.cjs demos/muestra-isla/MuestraIsla.rbxlx
```

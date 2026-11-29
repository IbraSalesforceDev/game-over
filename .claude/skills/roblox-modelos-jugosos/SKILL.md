---
name: roblox-modelos-jugosos
description: 'Kit de estilo gráfico para crear en Roblox skins de mascotas voxel, piezas de mapa e interfaz con el acabado de los simuladores de bloques: suelo a cuadros con studs, mesetas con césped que gotea, vegetación de bloques, animales hechos de bloques con ojos de píxel, colores vivos sin brillo y texto gordo con borde. Trae módulos Luau (ModeloJugoso, Mascotas, Escenario, InterfazJugosa), una muestra completa (isla flotante con interfaz), la textura de studs, imágenes de referencia y herramientas para comprobar el código y exportar un .rbxlx que se ve en Studio sin pulsar Play. Úsala siempre que alguien quiera hacer en Roblox o Roblox Studio skins, mascotas, pets, animales, huevos, un mapa, una isla, una interfaz, una tienda o "que parezca un juego de Roblox", aunque no diga la palabra "skill".'
---

# Kit de estilo gráfico para Roblox

Esta skill sirve para que todo lo que se cree en Roblox tenga **el acabado
gráfico** de los simuladores de bloques populares. Es un estilo, no un juego:
el contenido (qué hay en el mapa, qué animales, qué pantallas, cómo se
colocan) se inventa en cada encargo.

## La regla más importante: copiar el acabado, no el contenido

Cuando el usuario trae capturas de otros juegos, son **referencias de gráficos**:
cómo son los bloques, los studs, los colores, los bordes del texto. Nunca:

- copiar la composición de una pantalla (qué va dónde, cuántas tarjetas, qué textos),
- repetir sus animales, objetos, nombres, eventos o cifras,
- calcar un mapa o una zona.

Antes de construir, escribe en 3-5 viñetas qué rasgos *gráficos* vas a tomar
(p. ej. "studs cuadrados en el suelo", "texto blanco con borde negro grueso",
"animales voxel") y qué vas a inventar tú. Si una idea se parece demasiado a
algo de la captura, cámbiala.

## Cómo se ve

Mira `assets/referencias/` (todo salió de los módulos de esta skill):

| Imagen | Qué enseña |
|---|---|
| `isla.png`, `corral.png` | La muestra: isla flotante con suelo de studs, césped que gotea, casita, estanque, corral, incubadora, islotes |
| `skins-voxel.png` | Las 6 skins voxel y el huevo (el pingüino lo creó otra sesión solo con esta skill) |
| `interfaz-hud.png` | Contadores en pastilla, botones gordos, aviso con cinta |
| `interfaz-ficha.png` | Ficha de mascota: peana redonda, nivel, barras, botones |
| `interfaz-mochila.png` | Mochila en lista con franja de rareza |
| `interfaz-incubadora.png` | Incubadora con probabilidades visibles |

## Rasgos gráficos del estilo

1. **Todo de bloques.** Mapa, árboles y animales con Parts de caja. Lo redondo, en escalones.
2. **Studs en las superficies grandes**: tablero de dos tonos del mismo color con
   studs cuadrados de esquinas redondeadas (`studs.png` teñida).
3. **Colores vivos y mates.** Nada de neón en superficies grandes, bloom fuerte,
   aros brillantes ni destellos fijos. Si la escena parece que emite luz, está mal.
4. **El césped gotea** por los bordes de mesetas e islas, en escalones de píxel.
5. **Animales voxel**: proporciones reales simplificadas, cabeza algo grande,
   ojos de píxel negros con un píxel blanco, dibujos con bloques finos.
6. **Interfaz de texto gordo**: FredokaOne blanca con borde casi negro; botones
   y piezas con degradado vertical del mismo tono y borde grueso más oscuro.
7. **El "jugo" es respuesta, no brillo**: rebotes, partículas cortas, números flotantes.

Detalles: `references/estilo-visual.md` (3D) y `references/interfaz.md` (UI).

## Qué trae

| Archivo | Dónde va en Roblox | Qué es |
|---|---|---|
| `assets/ModeloJugoso.lua` | ModuleScript `ModeloJugoso` en ReplicatedStorage | Piezas, studs, soldar, flotar, aparecer, pop, chispas, carteles, números flotantes, sonido, luz sin brillo |
| `assets/Mascotas.lua` | ModuleScript `Mascotas` | 6 skins voxel (pollito, cerdito, rana, pingüino, zorro, búho rey), huevo voxel, rarezas, probabilidades y sorteo |
| `assets/Escenario.lua` | ModuleScript `Escenario` | Suelo, camino, agua, meseta con goteo, isla flotante, casita, estanque, flores, camino de piedras, incubadora, cartel, árboles, palmera, bambú, helecho, roca, valla |
| `assets/InterfazJugosa.lua` | ModuleScript `InterfazJugosa` | Botones, contadores, cintas, etiquetas de rareza, barras, ventanas, ficha de mascota, mochila, incubadora con eclosión, avisos, números (1.25K, 47.2Qi) |
| `assets/muestra-isla-servidor.lua` | Script en ServerScriptService | Construye la isla (si no existe) y le da vida al pulsar Play |
| `assets/muestra-isla-cliente.lua` | LocalScript en StarterPlayerScripts | La interfaz de la muestra |
| `assets/muestra-galeria-servidor.lua` | Script en ServerScriptService | Todas las skins en fila sobre peanas: para revisar una skin nueva |
| `assets/texturas/studs.png` | Subir con el Asset Manager | Textura gris de studs para teñir |
| `scripts/comprobar.cjs` | (fuera de Studio) | Ejecuta módulos y muestra con una imitación de la API de Roblox y avisa de errores |
| `scripts/exportar-rbxlx.cjs` | (fuera de Studio) | Genera un .rbxlx con la escena ya construida, cámara colocada y scripts dentro |

Los módulos se requieren entre sí con `script.Parent`: los cuatro van juntos en ReplicatedStorage.

## Cómo trabajar

1. **Entiende el encargo** (skin, pieza de mapa, pantalla de interfaz, escena entera).
   Si hay capturas, aplica la regla de arriba. Si falta un dato que no bloquea, decide y dilo.
2. **Construye con los módulos.**
   - Skin nueva (cualquier animal u objeto, aunque no exista en la skill):
     `constructores.<id>` en `Mascotas.lua`, junto a las demás (antes de `Mascotas.construir`),
     y su entrada en `ESPECIES`. Reparte las probabilidades para que sumen 100.
     Usa `B(nombre, pos, tam, color, giro)` (giro opcional en grados: `Vector3.new(0, 0, 18)`
     para abrir una aleta) y `ojos(...)`. Apoyada en el suelo (y = 0), mirando a -Z,
     15-45 bloques visibles (el comprobador suma 1 más: la zona invisible de clic);
     devuelve `cuerpo, cabeza`. Animales negros: usa un azul o marrón muy oscuro
     (38,56,110), nunca negro puro, que se ve gris.
     Para verla: exporta la galería (paso 4) y ábrela en Studio.
   - Pieza de mapa: función nueva en `Escenario.lua` (Parts ancladas, `MJ.studs`, `MJ.Paleta`).
   - Pantalla: compón con `InterfazJugosa`; los modelos se enseñan con `UI.vistaModelo`.
   - Escena: un script de servidor como `muestra-isla-servidor.lua`, con tu propia composición.
3. **Comprueba** (si puedes ejecutar comandos; necesita `npm i fengari`):
   `node scripts/comprobar.cjs [carpeta] [servidor.lua] [cliente.lua]`.
   Escribe Luau que también sea Lua válido (`x = x + 1`, no `x += 1`).
4. **Entrega una muestra que se vea en Studio**:
   `node scripts/exportar-rbxlx.cjs Muestra.rbxlx [servidor.lua] [cliente.lua] [carpeta]`
   crea un archivo que al abrirlo ya enseña la escena (sin Play); al pulsar Play cobra vida.
   Para revisar skins: `node scripts/exportar-rbxlx.cjs Galeria.rbxlx muestra-galeria-servidor.lua ""`.
   Si tu script crea una Part llamada `CamaraMuestra`, la cámara del archivo empieza ahí.

```lua
-- Patrón de skin nueva en Mascotas.lua
function constructores.vaca(m, cf)
	local B = kit(m, cf)
	local blanco, rosa = Color3.fromRGB(245, 245, 240), Color3.fromRGB(250, 170, 180)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.9, 0), Vector3.new(2, 1.6, 3), blanco)
	local cabeza = B("Cabeza", Vector3.new(0, 2.3, -1.9), Vector3.new(1.4, 1.3, 1.1), blanco)
	B("Morro", Vector3.new(0, 1.95, -2.5), Vector3.new(1.1, 0.6, 0.3), rosa)
	ojos(B, 0.4, 2.5, -2.45, 0.24)
	B("Mancha", Vector3.new(1.01, 2.1, 0.3), Vector3.new(0.04, 0.8, 1.1), MJ.Paleta.Negro)
	-- patas, cuernos, cola...
	return cuerpo, cabeza
end
```

## Revisión antes de entregar
- [ ] ¿Nada copiado de las capturas salvo el acabado gráfico?
- [ ] ¿Bloques, studs y colores como en `assets/referencias/`, sin neón ni bloom fuerte?
- [ ] ¿Skins solo de bloques, apoyadas en el suelo, mirando a -Z?
- [ ] ¿Texto FredokaOne con borde y piezas de UI con degradado y borde grueso?
- [ ] ¿Todo lo interactivo responde (rebote, chispas, número, sonido)?
- [ ] ¿IDs de sonidos o imágenes desconocidos como `TU_ID` o vacíos? No inventes IDs.
- [ ] ¿Si algo aleatorio cuesta Robux, se ven las probabilidades y se sortea en el servidor?
  (El público de Roblox es en gran parte menor de edad: engancha con diversión, no con presión.)

## Puesta en marcha (díselo al usuario)

1. Abrir el .rbxlx exportado: la escena se ve directamente. O, a mano: los cuatro
   ModuleScripts en ReplicatedStorage, el script de servidor en ServerScriptService
   y el de cliente en StarterPlayer > StarterPlayerScripts.
2. Subir `assets/texturas/studs.png` (Asset Manager > Importar) y aplicar su ID:
   en un .rbxlx exportado, en la barra de comandos de Studio:
   `for _, t in ipairs(workspace:GetDescendants()) do if t:IsA("Texture") then t.Texture = "rbxassetid://ID" end end`;
   en scripts propios, `texturaStuds` del CONFIG. Sin ella se ve con colores planos.
3. Pulsar Play para la interfaz y las animaciones.

## Formato de respuesta

1. Qué tomas del estilo y qué inventas (3-5 viñetas).
2. Código en bloques ```lua separados, cada uno con un comentario que diga dónde va.
3. Cómo probarlo (y el .rbxlx si se pudo exportar).
4. Las 3-5 variables que más cambian el resultado.

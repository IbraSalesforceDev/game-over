---
name: roblox-modelos-jugosos
description: 'Kit de estilo para crear en Roblox skins de mascotas voxel, piezas de mapa y la interfaz con el aspecto de los simuladores populares: suelo a cuadros con studs, mesetas de tierra con césped que gotea, vegetación de bloques, animales hechos de bloques, tarjetas por rareza con silueta "???", tienda con huevos y probabilidades, hotbar, estadísticas con números gigantes (47.2Qi) y botones gordos con borde. Trae módulos Luau listos (ModeloJugoso, Mascotas, Escenario, InterfazJugosa), ejemplos, la textura de studs e imágenes de referencia. Úsala siempre que alguien quiera hacer en Roblox o Roblox Studio skins, mascotas, pets, animales, huevos, un mapa, una tienda, un índice o colección, una hotbar, un HUD o "que parezca un simulador de Roblox", aunque no diga la palabra "skill".'
---

# Kit de estilo: simulador de bloques para Roblox

Esta skill no es un juego. Es un **kit de estilo**: reglas y piezas para que
todo lo que se cree en Roblox tenga el aspecto de los simuladores populares
(granjas de mascotas, "pet simulators", tycoons). Mira primero las imágenes de
`assets/referencias/`:

| Imagen | Qué enseña |
|---|---|
| `escaparate.png` | Mapa: suelo a cuadros con studs, mesetas con césped que gotea, camino de arena, agua, selva de bloques |
| `skins-voxel.png` | Skins: animales hechos solo de bloques, ojos de píxel, manchas con bloques finos, huevo voxel |
| `interfaz-hud.png` | HUD: multiplicador arriba, cartel de zona, estadísticas a la izquierda, botones, hotbar con $/s |
| `interfaz-indice.png` | Índice: barra de progreso, tarjeta de categoría, tarjetas por color de rareza, siluetas "???" |
| `interfaz-tienda.png` | Tienda: cabecera naranja, "Destacado", huevo con % de cada premio y botones de compra |

Todas salen de los módulos de esta skill (las de 3D se generaron ejecutándolos),
así que es el resultado que se obtiene usándolos tal cual.

## Las reglas del estilo

1. **Todo es de bloques.** Mapa, árboles y animales se hacen con Parts de caja.
   Nada de esferas ni de formas lisas: lo redondo se insinúa con escalones.
2. **Studs en todas las superficies grandes.** Suelo a cuadros de dos tonos del
   mismo color, con studs cuadrados de esquinas redondeadas (la textura
   `studs.png`, teñida). También en la tierra de las paredes, las copas de los
   árboles y los caminos.
3. **Colores vivos pero mates.** Saturados y planos, sin brillo. Prohibido el
   neón en superficies grandes, el bloom fuerte, los aros brillantes y los
   destellos permanentes. Si el mapa "emite luz", algo está mal: revisa
   `MJ.ambienteJugoso` y quita el `Neon`.
4. **El césped gotea.** Las mesetas llevan una tapa de césped que sobresale y
   tiras de 2 studs que cuelgan 1-3 studs por los lados, en escalones de píxel.
5. **Animales voxel con proporciones reales simplificadas**, cabeza un poco
   grande, ojos de píxel negros con un píxel blanco de brillo, dibujos (manchas,
   rayas, caparazón) con bloques finos pegados.
6. **Interfaz de texto gordo**: FredokaOne blanca (o de color) con borde casi
   negro grueso; tarjetas y botones con degradado vertical claro→oscuro del
   mismo tono y borde grueso de ese tono oscurecido; paneles azul marino con
   estrellitas; cada rareza con su color.
7. **El "jugo" está en la respuesta, no en el brillo**: rebotes al tocar,
   partículas cortas, números flotantes, contadores que hacen pop.

Detalles y medidas: `references/estilo-visual.md` (3D) y `references/interfaz.md` (UI).

## Qué trae

| Archivo | Dónde va en Roblox | Qué es |
|---|---|---|
| `assets/ModeloJugoso.lua` | ModuleScript `ModeloJugoso` en ReplicatedStorage | Piezas, studs, soldar, flotar, aparecer, pop, chispas, carteles, números flotantes, sonido y luz sin brillo |
| `assets/Mascotas.lua` | ModuleScript `Mascotas` | 5 skins voxel (pollito, cerdito, tortuga, jirafa, zorro), huevo voxel, rarezas y catálogo |
| `assets/Escenario.lua` | ModuleScript `Escenario` | Suelo, camino, agua, meseta con goteo, pared de mesetas, árbol de selva con lianas, árbol de cubos, palmera, bambú, helecho, roca, valla |
| `assets/InterfazJugosa.lua` | ModuleScript `InterfazJugosa` | Kit de UI: botones, ventana con cabecera, sección, insignia, tarjeta de rareza, tarjeta de categoría, barra de progreso, tarjeta de huevo, hotbar, estadísticas, cartel de zona, multiplicador, números 47.2Qi |
| `assets/ejemplo-escaparate.lua` | Script en ServerScriptService | Monta un trozo de mapa con todas las piezas y las 5 skins |
| `assets/ejemplo-interfaz.lua` | LocalScript en StarterPlayerScripts | Enseña todo el kit de UI con datos de ejemplo |
| `assets/texturas/studs.png` | Subir con Asset Manager | Textura gris de studs para teñir; su ID va en `texturaStuds` |
| `assets/referencias/*.png` | (solo referencia) | Cómo debe verse |
| `scripts/comprobar.cjs` + `scripts/roblox-simulado.lua` | (fuera de Studio) | Ejecuta los módulos con una imitación de la API de Roblox para cazar errores |

Los módulos se requieren entre sí con `script.Parent`: los cuatro van juntos en ReplicatedStorage.

## Cómo trabajar

### 1. Entiende el encargo
- ¿Es una **skin**, una **pieza de mapa**, una **pantalla de interfaz** o varias cosas?
- Si el usuario trae capturas de referencia, describe en 3-5 viñetas el estilo
  (bloques, paleta, bordes, tipografía) antes de escribir código. Copia el
  lenguaje visual, nunca los personajes, nombres o recursos de un juego concreto.
- Si falta un dato y no bloquea, elige algo con sentido y dilo.

### 2. Parte de los módulos
- **Skin nueva**: añade `constructores.<id>` en `Mascotas.lua` y su entrada en
  `ESPECIES`. Usa la función `B(nombre, pos, tam, color)` del kit, `ojos(...)`
  para los ojos de píxel, y apoya el animal en el suelo (y = 0 bajo las patas),
  mirando a -Z. Devuelve `cuerpo, cabeza`. 15-45 piezas.
- **Pieza de mapa**: añade una función a `Escenario.lua`: Parts ancladas,
  `MJ.studs` en las caras grandes, colores de `MJ.Paleta`.
- **Pantalla de UI**: compón con `InterfazJugosa`. Los modelos se enseñan con
  `UI.vistaModelo` (ViewportFrame); una silueta es la misma vista con
  `ImageColor3` negro.
- Si el usuario ya tiene los módulos, entrega solo lo que cambia y di en qué archivo va.

```lua
-- Skin nueva en Mascotas.lua (patrón)
function constructores.vaca(m, cf)
	local B = kit(m, cf)
	local blanco, negro, rosa = Color3.fromRGB(245, 245, 240), MJ.Paleta.Negro, Color3.fromRGB(250, 170, 180)
	local cuerpo = B("Cuerpo", Vector3.new(0, 1.9, 0), Vector3.new(2, 1.6, 3), blanco)
	local cabeza = B("Cabeza", Vector3.new(0, 2.3, -1.9), Vector3.new(1.4, 1.3, 1.1), blanco)
	B("Morro", Vector3.new(0, 1.95, -2.5), Vector3.new(1.1, 0.6, 0.3), rosa)
	ojos(B, 0.4, 2.5, -2.45, 0.24)
	B("Mancha", Vector3.new(1.01, 2.1, 0.3), Vector3.new(0.04, 0.8, 1.1), negro) -- dibujos: bloques finos
	-- patas, cuernos, cola...
	return cuerpo, cabeza
end
```

### 3. Comprueba antes de entregar
- [ ] ¿Se parece a las imágenes de `assets/referencias/` en bloques, studs y colores?
- [ ] ¿Cero neón en superficies grandes y luz con `MJ.ambienteJugoso`?
- [ ] ¿Skins solo de bloques, apoyadas en el suelo, mirando a -Z y soldadas a una raíz anclada?
- [ ] ¿Texto con FredokaOne y borde; tarjetas con el color de su rareza?
- [ ] ¿Todo lo interactivo responde (pop, chispas, número flotante, sonido)?
- [ ] ¿IDs de sonidos e imágenes que no conoces como `TU_ID` o vacíos? No inventes IDs.
- [ ] Si puedes ejecutar comandos: `node scripts/comprobar.cjs` (necesita `npm i fengari`)
  ejecuta los módulos y el escaparate fuera de Studio y avisa de errores. Escribe
  Luau que también sea Lua válido (`x = x + 1`, no `x += 1`) para que funcione.

### 4. Monedas y Robux, con cabeza
El público de Roblox es en gran parte menor de edad. Engancha con diversión:
recompensas frecuentes, colección con siluetas, rarezas, eventos con hora. Si
algo aleatorio se compra con Robux, **muestra las probabilidades** (las normas
de Roblox lo exigen; por eso `UI.tarjetaHuevo` trae el botón y los % visibles) y
decide el premio en el servidor (`ProcessReceipt`), nunca en el cliente. No
presiones para pagar ni castigues por no conectarse.

## Puesta en marcha (díselo al usuario)

1. ReplicatedStorage: ModuleScripts `ModeloJugoso`, `Mascotas`, `Escenario`, `InterfazJugosa`.
2. ServerScriptService: Script con `ejemplo-escaparate.lua` (o el tuyo).
3. StarterPlayer > StarterPlayerScripts: LocalScript con `ejemplo-interfaz.lua` (o el tuyo).
4. Subir `assets/texturas/studs.png` (Asset Manager > Importar) y pegar el ID en
   `texturaStuds`. Sin la textura se verá con colores planos.
5. Pulsar **Play**: los scripts construyen el mapa al empezar; en modo edición no se ve nada.

## Formato de respuesta

1. **Idea en 2-3 líneas**.
2. **Código** en bloques ```lua separados, cada uno con un comentario arriba que diga dónde va.
3. **Cómo probarlo** en 2-4 pasos.
4. **Qué ajustar**: las 3-5 variables que más cambian el resultado.

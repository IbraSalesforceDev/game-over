---
name: roblox-modelos-jugosos
description: 'Crea skins, mascotas, animales, objetos, escenarios, interfaces y efectos para Roblox con el estilo "simulador" colorido y jugoso que engancha: mundo de bloques con studs, terrazas de tierra pixelada, animales cabezones con ojos enormes, neón, cristales, rarezas por color, rebotes, chispas, números flotantes y botones gordos. Trae módulos Luau listos (ModeloJugoso, Mascotas, Escenario), un mundo de ejemplo completo con su HUD, texturas de studs y una imagen del resultado buscado. Úsala siempre que el usuario hable de Roblox, Roblox Studio, Luau, skins, mascotas, pets, animales, avatares, UGC, tycoon, simulador, obby, mapa, "que se vea más bonito", "más dopamina", "más llamativo", "que la gente se quede" o pase una captura de un juego de Roblox como referencia, aunque no diga la palabra "skill".'
---

# Modelos jugosos para Roblox

Esta skill sirve para que Claude cree contenido de Roblox con un aspecto muy
concreto: el de los simuladores coloridos que enganchan. Mira
`assets/objetivo-visual.png` antes de empezar: es el resultado que se busca
(césped de studs a cuadros, terrazas escalonadas con tierra pixelada, animales
gorditos en pedestales con aro de rareza, una estructura de cristal brillante
como imán visual, cartel de evento con cuenta atrás, botones gordos en los bordes).

Lo que hace que este estilo funcione son tres cosas juntas:

1. **Lectura instantánea**: siluetas gorditas, colores planos y saturados, ojos
   grandes, todo hecho de bloques. Se entiende de un vistazo, incluso en móvil.
2. **Respuesta a todo**: cada clic, compra o bocado provoca algo (rebote,
   chispas, sonido, número que sube). Sin respuesta, el juego parece muerto.
3. **Progreso visible**: rarezas por color, colección "1/4", siluetas "?" con
   precio, dinero por bocado encima de cada animal, eventos con hora.

Claude no genera mallas 3D, pero sí **scripts Luau que construyen todo con
Parts** dentro de Studio. Es lo mejor para iterar: el usuario pega, pulsa Play,
lo ve y pide "más cabeza" u "otro color".

## Qué trae

| Archivo | Dónde va en Roblox | Qué es |
|---|---|---|
| `assets/ModeloJugoso.lua` | ModuleScript `ModeloJugoso` en ReplicatedStorage | Piezas (parte, elipsoide, cuña, cilindro, ojo, mofletes), studs y tierra, soldar, flotar, aparecer, pop, chispas, aura, carteles, números flotantes, lanzar en arco, estela, anillo de neón, sonido, ambiente (bloom + neblina), botón gordo, pop de GUI y giros en el cliente |
| `assets/Mascotas.lua` | ModuleScript `Mascotas` en ReplicatedStorage | 4 skins (pollito, cerdito, zorro, dragoncito), parpadeo y catálogo de especies, rarezas y mejoras |
| `assets/Escenario.lua` | ModuleScript `Escenario` en ReplicatedStorage | Suelo, caminos, vallas, árboles de cubos, cactus, acacias, pinos nevados, terrazas por biomas, santuario de cristal, máquina de hielo con cartel de evento, puesto de vender, pedestal con rareza, cesto |
| `assets/mundo-servidor.lua` | Script en ServerScriptService | Mundo de ejemplo completo: granja, lanzar fruta, comer, críticos, tienda, mejoras, nevada ×2 |
| `assets/hud-cliente.lua` | LocalScript en StarterPlayer > StarterPlayerScripts | HUD: dinero, evento, Índice/Tienda/Animales, ¡Lanzar!, colección, avisos y paneles |
| `assets/texturas/studs.png`, `tierra.png` | Subir con Asset Manager | Texturas grises para teñir; sus IDs van en `CONFIG` |
| `assets/objetivo-visual.png` | (solo referencia) | Cómo debe verse |
| `references/estilo-visual.md` | — | Paleta, proporciones, materiales, terrazas, biomas, santuario, iluminación |
| `references/game-feel.md` | — | Efectos, tiempos, sonido, UI gorda y bucle de recompensas |

Los módulos se requieren entre sí con `script.Parent`, así que los tres van
juntos en ReplicatedStorage.

## Flujo de trabajo

### 1. Entiende qué se pide
- ¿Es una **skin** (animal, mascota, accesorio), un **objeto**, una **zona del
  mapa**, la **interfaz**, un **efecto** o el **juego entero**?
- ¿Qué rareza tiene? Decide paleta y cuánto brilla (tabla abajo).
- Si el usuario pasa una **captura de referencia**, antes de escribir código
  describe en 3-5 viñetas lo que ves (paleta, formas, materiales, efectos, UI)
  para que pueda corregir el rumbo pronto. Copia el *lenguaje visual*, no los
  personajes, nombres ni recursos de un juego concreto.

Si falta un dato y no bloquea, elige algo con sentido y dilo. No hagas un
interrogatorio.

### 2. Parte de lo que ya existe
- **Juego desde cero o "quiero ver cómo queda"**: entrega los tres módulos +
  `mundo-servidor.lua` + `hud-cliente.lua` y explica dónde va cada uno. Funciona
  al pulsar Play.
- **Skin nueva**: añade un constructor a `Mascotas.lua` siguiendo la receta de
  abajo y una entrada en `Mascotas.ESPECIES`. El mundo de ejemplo crea su
  pedestal, su silueta y su tienda solo.
- **Zona o decorado nuevo**: añade una función a `Escenario.lua` con el mismo
  estilo (Parts ancladas, `MJ.studs` en las caras de arriba, colores de la
  paleta, un toque de neón como mucho).
- **Solo interfaz**: usa `MJ.botonGordo`, `MJ.textoGordo` y `MJ.popGui`.

Devuelve solo lo que cambia si el usuario ya tiene los módulos, pero di en qué
archivo va.

### 3. Receta de una skin
Lee `references/estilo-visual.md` para las medidas. Lo esencial:

- **Mira a -Z** (el delante de Roblox). El centro del cuerpo es `cf`.
- **Cuerpo** (bola o `MJ.elipsoide`) + **cabeza enorme** (60-90 % del cuerpo)
  algo adelantada y arriba.
- **Ojos** con `MJ.ojo` (blanco grande, pupila, brillo de neón), separados y algo bajos.
- **Mofletes** con `MJ.mofletes`. Multiplican lo adorable.
- **1-2 rasgos exagerados** que definan la silueta: cresta, orejas de cuña,
  cola enorme, cuernos de neón, alas.
- **Patas cortas** con `MJ.cilindro`.
- **3 colores principales + acento**. `SmoothPlastic` por defecto; `Neon` solo
  para lo que deba brillar.
- **15-40 Parts**. El constructor devuelve `cuerpo, cabeza, ojos`;
  `Mascotas.construir` añade la zona para comer y suelda todo al cuerpo.

```lua
function constructores.gatito(m, cf)
	local b = Color3.fromRGB(255, 190, 120)
	local cuerpo = E({ Name = "Cuerpo", Size = Vector3.new(2.8, 2.6, 3.2), Color = b, CFrame = cf, Parent = m })
	local cc = cf * CFrame.new(0, 2, -0.8)
	local cabeza = bola(m, "Cabeza", 2.8, b, cc)
	local ojos = { MJ.ojo(m, cc * CFrame.new(-0.55, 0.15, -1.08), 0.8), MJ.ojo(m, cc * CFrame.new(0.55, 0.15, -1.08), 0.8) }
	MJ.mofletes(m, cc, 0.95, 0.55, -1.1)
	-- rasgos: orejas de cuña, bigotes, cola curvada...
	return cuerpo, cabeza, ojos
end
```

### 4. Añade el jugo
Lee `references/game-feel.md` si hay interacción. Mínimo:

| Momento | Respuesta |
|---|---|
| En reposo | `MJ.flotar` + parpadeo (`Mascotas.parpadear`); nunca totalmente quieto |
| Aparece | `MJ.aparecer` (rebote desde casi nada) + ráfaga de chispas + sonido |
| Al tocar o comer | `MJ.pop` + `chispas:Emit()` + `MJ.numeroFlotante` + sonido corto |
| Rareza épica o más | `MJ.aura` (chispas suaves continuas); legendario: `PointLight` |
| Decorado que gira | `MJ.marcarGiro` (lo gira el cliente con `MJ.iniciarGirosCliente`) |

Respuesta en menos de 0,1 s, animaciones de 0,1-0,4 s.

### 5. Bucle de "quedarse", pero sano
El público de Roblox es en gran parte menor de edad. Engancha con diversión,
no con trampas:

- **Sí**: recompensas pequeñas y frecuentes, críticos ocasionales, colección
  con siluetas "?", rarezas, eventos con temporizador, metas visibles ("te
  faltan $40"), mejoras que se notan.
- **No**: presionar para gastar Robux, cajas de pago sin mostrar probabilidades
  (las normas de Roblox lo exigen), castigar por no conectarse, botones
  engañosos. Si el usuario lo pide, explica en una línea por qué no conviene y
  ofrece una alternativa que enganche igual.

### 6. Revisa antes de entregar
- [ ] ¿Se parece a `objetivo-visual.png` en paleta, bloques y brillo?
- [ ] ¿La silueta se entiende a 30 studs?
- [ ] ¿Todo lo interactivo responde con movimiento + partícula + sonido?
- [ ] ¿Las piezas de cada modelo están soldadas a una raíz anclada?
- [ ] ¿`CanCollide = false` en lo decorativo que estorba?
- [ ] ¿Las animaciones de decorado van en el cliente (etiqueta de giro) y no en un bucle del servidor?
- [ ] ¿Menos de ~40 Parts por skin y menos de 31 `Highlight` en todo el juego?
- [ ] ¿Los IDs de sonido o imagen que no conoces están como `TU_ID` o vacíos?
  No inventes IDs de assets: casi nunca son correctos.
- [ ] Usa solo sintaxis que también sea Lua 5.1 válido cuando sea posible
  (`x = x + 1` en vez de `x += 1`): así se puede comprobar fuera de Studio.

## Puesta en marcha (díselo al usuario)

1. ReplicatedStorage: tres ModuleScripts `ModeloJugoso`, `Mascotas` y `Escenario`.
2. ServerScriptService: Script con `mundo-servidor.lua`.
3. StarterPlayer > StarterPlayerScripts: LocalScript con `hud-cliente.lua`.
4. Opcional: subir `studs.png` y `tierra.png` (Asset Manager > Importar) y pegar
   los IDs en `CONFIG.texturaStuds` y `CONFIG.texturaTierra`. Sin ellas se ve con
   colores planos.
5. Sonidos: IDs de la Toolbox en el `CONFIG` ("munch", "coin", "fanfare").
6. Pulsar Play. Las terrazas se construyen en segundo plano durante uno o dos segundos.

## Formato de respuesta

1. **Idea en 2-3 líneas**: qué vas a construir y por qué se verá bien.
2. **Código** en bloques ```lua separados, con un comentario arriba de cada uno
   diciendo dónde va.
3. **Cómo probarlo**: 2-4 pasos en Studio.
4. **Perillas para ajustar**: las 3-5 variables del `CONFIG` o de la tabla de
   especies que más cambian el resultado.

## Rarezas

| Rareza | Color | Extras |
|---|---|---|
| Común | `#B8C2CC` gris claro | aro |
| Raro | `#3FA9FF` azul | aro + 4 rombos que giran |
| Épico | `#B455FF` morado | aro + 6 rombos + aura de chispas |
| Legendario | `#FFC93C` dorado | aro + 8 rombos + aura + `PointLight` |
| Mítico | `#FF5AC8` rosa | todo lo anterior + aura más densa |

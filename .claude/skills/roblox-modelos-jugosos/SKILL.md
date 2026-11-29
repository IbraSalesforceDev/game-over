---
name: roblox-modelos-jugosos
description: 'Diseña y construye modelos, mascotas, animales, skins, objetos, escenarios, UI y efectos para Roblox con el estilo "simulador" colorido y jugoso que engancha: formas gorditas, colores saturados, brillos, partículas, rebotes, números flotantes y recompensas constantes. Entrega scripts Luau listos para pegar en Roblox Studio. Úsala siempre que el usuario hable de Roblox, Roblox Studio, Luau, modelos, skins, mascotas, animales, avatares, UGC, tycoon, simulador, "que se vea más bonito", "más dopamina", "más llamativo", "que la gente se quede" o pase una captura de un juego de Roblox como referencia, aunque no diga la palabra "skill" ni "modelo".'
---

# Modelos jugosos para Roblox

El objetivo es que todo lo que Claude cree para Roblox se *sienta bien*: que dé
gusto mirarlo, tocarlo y volver a por más. En los simuladores de Roblox que
enganchan (comprar animales, darles de comer, coleccionar), eso no lo da un
modelo detallado, sino tres cosas juntas:

1. **Lectura instantánea**: siluetas gorditas, colores planos y saturados, ojos
   grandes. Se entiende en un vistazo, incluso en un móvil pequeño.
2. **Respuesta a todo**: cada clic, compra o bocado provoca algo (rebote,
   chispas, sonido, número que sube). Sin respuesta, el juego parece muerto.
3. **Progreso visible**: rarezas por color, colecciones "3/16", dinero por
   segundo encima de cada cosa. El jugador siempre ve qué es lo siguiente.

Claude no puede generar mallas 3D, pero sí **scripts Luau que construyen el
modelo con Parts** dentro de Studio. Es lo mejor para iterar: el usuario lo
pega, lo ve, y pide "más grande la cabeza" o "otro color".

## Flujo de trabajo

### 1. Entiende qué se pide
- ¿Qué es? Animal o mascota, comida u objeto, edificio o puesto, terreno, UI o efecto.
- ¿Para qué sirve en el juego? (se compra, se le da de comer, decora, da dinero...)
- ¿Qué rareza tiene? Decide la paleta y cuánto brilla (ver tabla abajo).
- Si el usuario pasa una **captura de referencia**, antes de escribir código
  describe en 3-5 viñetas lo que ves: paleta, formas, tipografía, efectos. Así
  el usuario puede corregir el rumbo pronto, y tú copias el *lenguaje visual*
  sin copiar un juego concreto.

Si falta un dato y no bloquea, elige algo con sentido y dilo. No hagas un
interrogatorio.

### 2. Aplica el lenguaje visual
Lee `references/estilo-visual.md` para la paleta, proporciones y materiales.
Lo esencial:

- **Proporciones de juguete**: cabeza grande (60-90 % del cuerpo), patas cortas,
  todo redondeado (`Ball`, `Cylinder`, bloques con esquinas suavizadas a base de bolas).
- **Ojos que venden**: blanco grande, pupila oscura y un puntito de brillo
  `Neon`. Unos mofletes rosas semitransparentes multiplican lo adorable.
- **Color**: 1 color base saturado + 1 secundario + 1 acento. Nada de grises
  sucios salvo en la piedra. Usa `SmoothPlastic` (aspecto de juguete); `Neon`
  solo para lo que debe brillar.
- **Pocas piezas, bien colocadas**: 15-40 Parts por animal. Más piezas no lo
  hacen mejor, lo hacen más lento en móvil.

### 3. Construye con el módulo
Usa `assets/ModeloJugoso.lua` (ModuleScript con utilidades: `parte`, `ojo`, `soldar`, `flotar`, `pop`, `chispas`,
`numeroFlotante`, `lanzar`, `botonGordo`, `anilloRareza`, `ambienteJugoso`).
Incluye el módulo en la respuesta (o recuérdale al usuario dónde ponerlo si ya
lo tiene) y escribe un script corto que lo use. `assets/ejemplo-comedero.lua`
es un ejemplo completo: un pollito que flota en un pedestal, y un cesto que al
hacer clic lanza comida en arco; al comer, el pollito rebota, suelta corazones
y aparece "+$25".

Indica siempre dónde va cada cosa:
- ModuleScript → `ReplicatedStorage` con el nombre `ModeloJugoso`.
- Script de construcción → `ServerScriptService` (o barra de comandos de Studio
  si solo es para generar el modelo una vez y guardarlo).
- UI → `LocalScript` en `StarterPlayerScripts` o `StarterGui`.

### 4. Añade el jugo
Lee `references/game-feel.md` cuando el pedido incluya interacción. Mínimo para
cualquier cosa interactiva:

| Momento | Respuesta |
|---|---|
| En reposo | flotar suave o respirar (nunca totalmente quieto) |
| Al tocar/clicar | `pop` (escala 1 → 1,2 → 1 con rebote elástico) + sonido corto |
| Al ganar algo | partículas + número flotante con borde grueso + sonido de moneda |
| Algo raro/épico | anillo de rareza, luz `PointLight`, partículas permanentes suaves |

Los tiempos importan: respuesta en menos de 0,1 s, animaciones de 0,1-0,4 s.
Más lento se siente pesado; más rápido no se ve.

### 5. Bucle de "quedarse", pero sano
El público de Roblox es en gran parte menor de edad. Engancha con diversión,
no con trampas:

- **Sí**: recompensas pequeñas y frecuentes, colecciones con índice, rarezas,
  eventos con temporizador ("EVENTO en 0:10"), metas visibles, mejoras que se
  notan.
- **No**: presionar para gastar Robux, cajas de pago sin mostrar probabilidades
  (las normas de Roblox exigen mostrarlas), castigar por no conectarse, botones
  engañosos. Si el usuario lo pide, explica en una línea por qué no conviene y
  ofrece una alternativa que enganche igual.

### 6. Revisa antes de entregar
- [ ] ¿Se entiende la silueta a 30 studs de distancia?
- [ ] ¿Hay como mucho 3 colores principales + acento?
- [ ] ¿Todo lo interactivo responde en < 0,1 s con movimiento + sonido + partícula?
- [ ] ¿Las piezas están soldadas a una raíz anclada (para que las animaciones no lo desmonten)?
- [ ] ¿`CanCollide` desactivado en las piezas decorativas?
- [ ] ¿Menos de ~40 Parts por modelo y menos de 31 `Highlight` a la vez en el juego?
- [ ] ¿Los IDs de sonido/textura que no sabes con certeza están marcados como `TU_ID`?
  No inventes IDs de assets: casi nunca son correctos.

## Formato de respuesta

1. **Idea en 2-3 líneas**: qué vas a construir y por qué se verá bien.
2. **Código**: módulo (si hace falta) + script, en bloques ```lua separados,
   con un comentario arriba de cada uno diciendo dónde va.
3. **Cómo probarlo**: 2-4 pasos en Studio.
4. **Perillas para ajustar**: las 3-5 variables del inicio del script que
   cambian más el resultado (colores, tamaño, velocidad de flote, recompensa).

Pon las constantes ajustables arriba del script en una tabla `CONFIG`, para
que el usuario pueda iterar sin leer el resto.

## Rarezas

| Rareza | Color del anillo/texto | Extras |
|---|---|---|
| Común | `#B8C2CC` gris claro | ninguno |
| Raro | `#3FA9FF` azul | anillo |
| Épico | `#B455FF` morado | anillo + chispas suaves |
| Legendario | `#FFC93C` dorado | anillo + chispas + `PointLight` |
| Mítico | arcoíris (`UIGradient` girando) | todo lo anterior + aura `ForceField` |

## Referencias
- `references/estilo-visual.md`: paleta exacta, proporciones, materiales, terreno a cuadros, iluminación.
- `references/game-feel.md`: catálogo de efectos, tiempos, sonidos, UI gorda y el bucle de recompensas.
- `assets/ModeloJugoso.lua`: módulo de utilidades.
- `assets/ejemplo-comedero.lua`: ejemplo completo de "lanzar comida a un animal".

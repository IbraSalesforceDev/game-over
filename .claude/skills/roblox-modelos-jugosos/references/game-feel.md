# Game feel: que todo responda

## Catálogo de efectos (de más barato a más caro)

| Efecto | Cómo | Tiempo |
|---|---|---|
| Pop de escala | `MJ.pop(modelo, 0.2)`: Model:ScaleTo con Quad y luego Elastic | 0,08 s + 0,4 s |
| Aparición | `MJ.aparecer(modelo)`: de 0,05 a 1 con Back | 0,6 s |
| Flote/respiración | `MJ.flotar(raiz, 0.4, 1.2)`: Sine InOut, infinito, ida y vuelta | 1-1,5 s por ciclo |
| Parpadeo | `Mascotas.parpadear(ojos, colorPiel)` | cada 2-5 s |
| Giro lento | `MJ.marcarGiro(modelo, 0.12)` + `MJ.iniciarGirosCliente()` en un LocalScript | 4-10 s por vuelta |
| Aura | `MJ.aura(parte, color, ritmo)`: chispas suaves continuas | siempre |
| Ráfaga de partículas | `MJ.chispas(parte, color):Emit(15)` | instantáneo |
| Número flotante | `MJ.numeroFlotante(parte, "+$25")`: sube y se desvanece | 0,9 s |
| Pop de interfaz | `MJ.popGui(marco)` al subir el dinero | 0,35 s |
| Destello | `Highlight` con FillTransparency de 0,2 → 1 | 0,25 s |
| Sacudida de cámara | pequeño offset aleatorio en `Humanoid.CameraOffset` (LocalScript) | 0,15 s, solo para cosas grandes |
| Luz | `PointLight` que sube de brillo y vuelve | 0,3 s |

Combina 2-3 por evento. Un bocado: pop + corazones + número + sonido. Una
compra legendaria: todo, más un mensaje grande en pantalla.

## Curvas (EasingStyle)

- Entrar/aparecer: `Back` Out (se pasa un poco y vuelve; da vida).
- Rebotar a reposo: `Elastic` Out.
- Movimientos en bucle: `Sine` InOut.
- Desvanecer: `Quad` Out.
- Evita `Linear` salvo en giros continuos.

## Sonido

No inventes IDs. Escribe `"rbxassetid://TU_ID"` y dile al usuario qué buscar en
la Creator Store (Toolbox → Audio): "pop", "coin", "munch", "sparkle",
"level up". Consejos:
- `MJ.sonar` ignora los IDs que sigan siendo `TU_ID`, así que el juego funciona sin sonidos.
- Varía el tono en cada reproducción: `sonido.PlaybackSpeed = 0.9 + math.random() * 0.25`.
  Así el mismo sonido repetido 100 veces no cansa.
- Volumen 0,4-0,6 para sonidos frecuentes; los raros pueden ir más altos.

## UI gorda (como en los simuladores)

- Botones cuadrados redondeados (`UICorner` 0,18), fondo oscuro o degradado,
  borde `UIStroke` grueso (3-5 px) casi negro.
- Icono grande en el centro; etiqueta debajo con fuente `LuckiestGuy` o
  `FredokaOne`, texto con `UIGradient` amarillo→naranja y `UIStroke` negro de 3 px.
- Al pasar el ratón: `UIScale` a 1,08 con `Back`. Al pulsar: 0,92. Al soltar: vuelve.
- Contadores ("0/16", dinero) con icono a la izquierda y número grande. Cuando
  cambian, haz pop del número.
- En móvil: botones de al menos 80 px y a los lados, no en el centro.

`MJ.botonGordo(padre, texto, emoji, tamaño)` hace todo esto; el icono puede ser un emoji (📘 🧺 🐾 🍎) o un `rbxassetid://`. `hud-cliente.lua` es un HUD completo de ejemplo.

## El bucle de recompensas (por qué la gente se queda)

1. **Acción simple** (lanzar comida, clicar) → respuesta inmediata y vistosa.
2. **Recompensa pequeña y constante** (dinero por segundo, "+$25").
3. **Meta cercana visible** ("te faltan $300 para el siguiente animal").
4. **Sorpresa ocasional** (bocado crítico ×3 con efectos dorados, 1 de cada 10).
5. **Colección** (índice con siluetas de lo que falta, rarezas por color).
6. **Eventos con hora** (cada X minutos pasa algo especial para todos).

Cada nivel debe *verse* distinto: un animal mejorado es más grande, brilla más
o tiene otro color, no solo un número mayor.

Límites éticos (público joven): nada de presión para pagar, probabilidades
visibles en todo lo aleatorio que cueste Robux, sin castigos por ausencia.
Diversión que engancha, sí; trampas, no.

# Game feel: que todo responda

## Catálogo de efectos (de más barato a más caro)

| Efecto | Cómo | Tiempo |
|---|---|---|
| Pop de escala | `pop(modelo, 0.2)`: Model:ScaleTo con Quad y luego Elastic | 0,08 s + 0,35 s |
| Flote/respiración | `flotar(raiz, 0.4, 1.2)`: Sine InOut, infinito, ida y vuelta | 1-1,5 s por ciclo |
| Giro lento | anillos de rareza, monedas: `CFrame.Angles` en bucle con Heartbeat | 4-6 s por vuelta |
| Ráfaga de partículas | `chispas(parte, color):Emit(15)` | instantáneo |
| Número flotante | `numeroFlotante(parte, "+$25")`: sube y se desvanece | 0,9 s |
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

`botonGordo()` del módulo hace todo esto.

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

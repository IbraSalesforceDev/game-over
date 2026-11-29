# Interfaz

Referencias: `assets/referencias/interfaz-*.png`. Todo está en `assets/InterfazJugosa.lua`;
`assets/muestra-isla-cliente.lua` lo usa junto.

Recuerda: de las capturas de otros juegos se toma el acabado (texto, bordes,
degradados), no la disposición de sus pantallas. Diseña cada pantalla para lo
que necesita tu juego.

## Acabado común

- **Fuente**: `Enum.Font.FredokaOne`.
- **Texto**: blanco (o de color) con `UIStroke` casi negro (21,21,31) de 2-4 px y
  `LineJoinMode.Round`. Más grande el texto, más grueso el borde.
- **Piezas con relleno**: fondo blanco + `UIGradient` vertical claro→oscuro del
  mismo tono + `UIStroke` de 3-5 px del tono oscurecido + esquinas grandes. Los
  botones llevan una franja clara semitransparente arriba.
- **Ventanas**: crema (255,246,226 → 244,222,184) con borde marrón de 6 px, filo
  interior blanco, título en una cinta de color que sobresale arriba y botón
  redondo rojo de cerrar en la esquina.
- **Movimiento**: `UI.rebote` en todo lo pulsable y `UI.pop` al abrir o al
  cambiar un número. Nada de brillos.

## Estilos y rarezas

Estilos (`UI.ESTILOS`): amarillo, verde, rojo, azul, morado, rosa, turquesa, madera.
Rarezas (`UI.ESTILO_RAREZA`): común = madera, raro = turquesa, épico = rosa,
legendario = amarillo, mítico = morado. Cambia la tabla si tu juego usa otras.

## Piezas

| Función | Qué es |
|---|---|
| `UI.pantalla(nombre)` | ScreenGui sin reinicio al morir y sin hueco arriba |
| `UI.texto(padre, texto, props)` | Texto gordo (Size, Position, Color, Grosor, Alineacion, Max) |
| `UI.boton(padre, texto, estilo, tam, emoji)` | Botón con degradado, borde, franja de brillo y rebote |
| `UI.botonCerrar(padre)` | Botón redondo rojo con ✕ |
| `UI.contador(padre, emoji, valor, estilo)` | Pastilla con el icono en un círculo blanco que sobresale |
| `UI.cinta(padre, texto, estilo)` | Pastilla de título |
| `UI.etiquetaRareza(padre, rareza, nombre)` | Pastilla pequeña con el color de la rareza |
| `UI.barra(padre, nombre, valor, max, estilo)` | Estadística con nombre y barra |
| `UI.aviso(padre, texto, estilo)` | Cinta que aparece en el centro y se va sola |
| `UI.vistaModelo(padre, modelo, silueta, angulo, girar)` | Modelo en ViewportFrame; `girar` = vueltas/s |
| `UI.ventana(padre, titulo, estilo, tam)` | Ventana crema con cinta y cerrar; devuelve ventana y cuerpo |
| `UI.fichaMascota(padre, datos)` | Peana redonda con el modelo girando, nivel, nombre, rareza, 3 barras, Equipar/Soltar |
| `UI.mochila(padre, lista, alElegir)` | Lista con franja de rareza, miniatura, nombre, nivel y ✓ |
| `UI.incubadora(padre, datos)` | Huevo, probabilidades, ¡Abrir! → tiembla, destello, aparece la mascota |
| `UI.numero(n)` | 950 → "950"; 1250 → "1.25K"; 4.72e19 → "47.2Qi" |

## Disposición de la muestra (una de muchas posibles)

Contadores arriba a la derecha, botones de menú abajo a la derecha, avisos
arriba al centro, ventanas centradas. Cambia la disposición según el juego.
En móvil, botones de 60 px o más y nada importante en el centro de la pantalla.

## Dinero real

Si algo aleatorio se compra con Robux, muestra las probabilidades antes de
comprar (la incubadora ya las enseña) y sortea y entrega en el servidor
(`MarketplaceService.ProcessReceipt`), nunca en el cliente.

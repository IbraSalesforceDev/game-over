# Interfaz

Referencias: `assets/referencias/interfaz-hud.png`, `interfaz-indice.png`, `interfaz-tienda.png`.
Todo está en `assets/InterfazJugosa.lua`; `assets/ejemplo-interfaz.lua` lo enseña junto.

## Reglas comunes

- **Fuente**: `Enum.Font.FredokaOne` en todo.
- **Texto**: blanco o de color, con `UIStroke` casi negro (21,21,31) de 2-5 px y
  `LineJoinMode.Round`. Cuanto más grande el texto, más grueso el borde.
- **Tarjetas y botones**: fondo blanco + `UIGradient` vertical del tono claro al
  oscuro, `UIStroke` de 4 px del tono oscurecido, esquinas grandes. Los botones
  llevan además una franja clara semitransparente arriba.
- **Paneles**: azul marino (30,33,62) con borde negro de 5 px y estrellitas tenues.
- **Nada brilla**: sin neón, sin destellos fijos. El movimiento son rebotes
  (`UI.rebote`, `UI.pop`) al tocar o al cambiar un número.

## Colores de rareza (degradado arriba → abajo, borde)

| Rareza | Arriba | Abajo | Borde |
|---|---|---|---|
| Común | 238,239,243 | 176,180,192 | 104,108,122 |
| No común | 150,240,100 | 58,188,50 | 28,118,30 |
| Raro | 120,192,255 | 42,112,236 | 22,60,160 |
| Épico | 216,142,255 | 150,62,236 | 88,30,160 |
| Legendario | 255,216,92 | 255,142,22 | 176,80,10 |
| Mítico | 255,132,152 | 230,42,82 | 148,20,50 |

## Piezas

| Función | Qué es |
|---|---|
| `UI.pantalla(nombre)` | ScreenGui sin reinicio al morir y sin hueco arriba |
| `UI.texto(padre, texto, props)` | Texto gordo (props: Size, Position, Color, Grosor, Alineacion, Max) |
| `UI.boton(padre, texto, estilo, tam, emoji)` | Estilos: amarillo, rojo, azul, verde, naranja, oscuro |
| `UI.botonCerrar(padre)` | Cuadrado rojo con X |
| `UI.ventana(padre, titulo, {color})` | Panel con cabecera de color, título, X y cuerpo con scroll. `UI.abrir(v)` |
| `UI.seccion(cuerpo, "Destacado", orden)` | Pastilla oscura centrada con líneas a los lados |
| `UI.insignia(padre, "¡Nuevo!", arcoiris)` | Etiqueta pequeña; con borde arcoíris si se pide |
| `UI.vistaModelo(padre, modelo, silueta)` | ViewportFrame encuadrado a 3/4; silueta = negro |
| `UI.tarjetaRareza(padre, datos)` | Nombre, modelo y rareza; sin descubrir = "???" + silueta |
| `UI.tarjetaCategoria(padre, datos)` | Tarjeta alta de zona con borde blanco y "(38%)" |
| `UI.barraProgreso(padre, a, total, emoji)` | Pista oscura, relleno lima→amarillo, "3/8", icono al final |
| `UI.tarjetaHuevo(cuerpo, datos)` | Huevo destacado: título, ¡Nuevo!, PROBABILIDADES, premios con %, compras ×1 ×3 ×10 |
| `UI.filaStat(padre, emoji, valor, color)` | Icono + número grande (contador, fuerza, dinero) |
| `UI.ranura` / `UI.hotbar(padre, lista)` | Ranuras oscuras translúcidas con $/s arriba, modelo, número y ORO/DIAMANTE |
| `UI.bannerZona` / `UI.anunciarZona` | Banda oscura difuminada con el nombre de la zona en color |
| `UI.pastillaMultiplicador(padre, "10.65X", "SUERTE")` | Pastilla azul translúcida arriba al centro |
| `UI.numero(n)` | 2033 → "2033"; 4.72e19 → "47.2Qi" (K, M, B, T, Qa, Qi, Sx...) |

## Disposición en pantalla

- Arriba al centro: multiplicador o dinero. Debajo, el cartel de zona al entrar (2-3 s).
- Izquierda: estadísticas abajo (contador, fuerza, dinero, en ese orden) y botones
  de menú a media altura (Índice, Tienda).
- Abajo al centro: hotbar de 10 ranuras.
- Ventanas centradas, 80-90 % de la pantalla, con `UISizeConstraint`.
- En móvil, botones de al menos 60 px y nada importante en el centro.

## Icono de Robux

`UI.ICONO_ROBUX` usa el glifo de texto `utf8.char(0xE002)`. Si en Studio se ve
un cuadrado, cámbialo por "R$" o por una imagen oficial. No inventes IDs de imagen.

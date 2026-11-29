# Estilo visual "simulador jugoso"

## Paleta base

Saturada, clara y con contraste. Estos valores ya funcionan juntos:

| Uso | RGB | Nota |
|---|---|---|
| Césped claro | 98, 214, 60 | casilla A del suelo a cuadros |
| Césped oscuro | 76, 186, 44 | casilla B |
| Tierra | 150, 92, 52 | laterales de bloques |
| Tierra oscura | 120, 70, 38 | puntitos/cuadros en la tierra |
| Camino | 255, 170, 60 | caminos naranjas a cuadros |
| Cielo/agua | 80, 190, 255 | |
| Hielo/cristal | 140, 220, 255 | `Glass` o `Neon` con transparencia 0,3 |
| Oro | 255, 201, 60 | marcos, monedas, legendario |
| Rosa moflete | 255, 140, 170 | transparencia 0,35 |
| Contorno UI | 20, 20, 28 | casi negro, nunca negro puro |
| Texto dinero | 120, 255, 90 | verde lima con borde oscuro |

Animales: elige un color base vivo (amarillo pollito 255, 220, 70; naranja
zorro 255, 140, 50; rosa cerdito 255, 170, 190; azul fantasía 90, 170, 255;
lila 190, 140, 255) y deriva el secundario aclarando (tripa, hocico) y el
acento por complementario (pico, cuernos, cresta).

Regla rápida para aclarar: `base:Lerp(Color3.new(1,1,1), 0.45)`.
Para oscurecer (sombra de patas): `base:Lerp(Color3.new(0,0,0), 0.2)`.

## Proporciones de juguete

- Cabeza: 60-90 % del tamaño del cuerpo. Cuanto más bebé, más cabeza.
- Ojos: diámetro ≈ 25-30 % del ancho de la cabeza, separados, algo bajos.
- Patas: cilindros o bolas cortas, 15-25 % de la altura total.
- Orejas/cuernos/cresta: exagerados. Son lo que hace reconocible la silueta.
- Nada de detalles pequeños que no se lean a 30 studs.

## Materiales

| Material | Cuándo |
|---|---|
| `SmoothPlastic` | por defecto: aspecto de juguete limpio |
| `Neon` | brillos de ojos, anillos de rareza, cristales mágicos, monedas |
| `Glass` | hielo, gemas (con transparencia 0,2-0,4) |
| `ForceField` | auras de mítico, escudos |
| `Wood`/`WoodPlanks` | vallas, puestos ("VENDER"), cestas |
| `Grass`/`Ground` | solo si el usuario quiere realista; en este estilo, mejor SmoothPlastic con colores planos |

## Terreno de bloques

El look de la captura (bloques escalonados con césped a cuadros y laterales de
tierra con puntitos) sale de:
- Losas de césped en cuadrícula alternando césped claro/oscuro (casillas de 4×4 studs).
- Laterales de tierra con algún bloque pequeño más oscuro encima, para el "pixelado".
- Árboles hechos de un tronco cuadrado y 2-3 cubos verdes desplazados.
- Mesetas a distintas alturas para dar profundidad.

Para suelos grandes (más de ~30×30 casillas) usa una sola Part con `Texture`
a cuadros en vez de cientos de Parts.

## Iluminación

Un poco de bloom y saturación hacen que todo "salte". `ambienteJugoso()` del
módulo pone:
- `BloomEffect`: Intensity 0,6, Size 24, Threshold 0,9
- `ColorCorrectionEffect`: Saturation 0,25, Contrast 0,1, Brightness 0,03
- `Lighting.ClockTime = 14`, `Brightness = 2.5`, `OutdoorAmbient` claro

En las propiedades de Lighting (a mano en Studio) recomienda `Technology =
Future` si el juego no es muy pesado: los `PointLight` de los legendarios se
ven mucho mejor.

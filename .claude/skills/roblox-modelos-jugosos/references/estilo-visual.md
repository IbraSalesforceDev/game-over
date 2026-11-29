# Estilo visual "simulador jugoso"

Referencia: `assets/objetivo-visual.png`.

## Índice
1. Paleta
2. Proporciones de las skins
3. Materiales
4. Mundo de bloques: suelo, terrazas y biomas
5. El imán visual (santuario de cristal)
6. Objetos de ambiente (máquina, puesto, pedestal)
7. Iluminación

## 1. Paleta

Saturada, clara y con contraste. Estos valores funcionan juntos (están en `MJ.Paleta`):

| Uso | RGB | Nota |
|---|---|---|
| Césped | 99, 217, 58 | la textura de studs ya trae el tablero de dos tonos |
| Tierra | 142, 86, 49 | laterales de las terrazas |
| Camino | 255, 173, 61 | caminos naranjas a cuadros |
| Hielo/cristal | 127, 208, 255 | `Glass` transparencia 0,25 + núcleo `Neon` |
| Oro | 255, 201, 60 | cuchillas, cuernos, monedas, legendario |
| Moflete | 255, 140, 170 | transparencia 0,3 |
| Contorno UI | 21, 21, 31 | casi negro, nunca negro puro |
| Dinero | 125, 255, 92 | verde lima con borde oscuro |
| Madera | 201, 140, 82 / 138, 90, 50 | vallas, puesto, troncos |

Skins: un color base vivo (amarillo 255,220,70; rosa 255,170,192; naranja
255,138,50; lila 185,140,255; azul 90,170,255), un secundario aclarado
(tripa, hocico: `MJ.aclarar(base, 0.5)`) y un acento complementario (pico,
cuernos, cresta).

## 2. Proporciones de las skins

- Cuerpo de 3 studs; cabeza de 2,7-2,9 (casi igual que el cuerpo: es un bebé).
- Cabeza adelantada 0,3-1,2 studs hacia -Z y elevada 1,5-2,3.
- Ojos: diámetro 0,76-0,84, a ±0,55 del centro, un poco bajos, empujados hacia delante (-1,05).
- Mofletes: 0,5-0,6, a ±0,95, debajo de los ojos.
- Patas: cilindros de 0,6-0,8 de diámetro y 0,45-0,6 de alto.
- Un rasgo exagerado que se lea a 30 studs: cresta de 3 bolas, orejas de cuña
  altas, cola esponjosa del tamaño del cuerpo, cuernos de neón, alas rosas.
- Nada de detalles menores de 0,2 studs.

## 3. Materiales

| Material | Cuándo |
|---|---|
| `SmoothPlastic` | por defecto: juguete limpio |
| `Neon` | brillos de ojos, aros de rareza, núcleos de cristal, cuernos legendarios, anillos |
| `Glass` | cristales y tubos (transparencia 0,25-0,5) |
| `Ice` | bloques de hielo del santuario |
| `ForceField` | vórtices, auras, escudos (brillo animado gratis) |
| `WoodPlanks` | cestos y cajas |

Con bloom activado, el neón brilla solo: no hace falta más.

## 4. Mundo de bloques: suelo, terrazas y biomas

Lo que da el look de juguete:

- **Studs**: textura gris `studs.png` teñida con `Texture.Color3` (el tablero 2×2
  sale en dos tonos del mismo color). `StudsPerTile = 8` → casillas de 4 studs.
  Sin textura subida, `MJ.studs` pone `TopSurface = Studs`.
- **Terrazas**: columnas de 8×8 studs que suben de 4 en 4 al alejarse de la zona
  de juego. Cada columna es tierra pixelada (`tierra.png` teñida) y encima una
  **tapa** de 1,4 studs un poco más ancha (8,3) con studs: esa pestaña que
  sobresale es lo que las hace parecer bloques de juguete.
- **Biomas** en los anillos lejanos: pasto cerca; desierto (arena y cactus) a
  un lado; meseta (tierra naranja y acacias) al fondo; nieve (tapa blanca y
  pinos nevados) al otro lado. La neblina (`Atmosphere`) los funde con el cielo.
- **Árboles de cubos**: tronco cuadrado y 3 cubos de hojas con studs, de verdes distintos.
- **Caminos** naranjas a cuadros que guían la vista hacia lo importante
  (pedestales, puesto, santuario).
- **Vallas** de madera bajas para delimitar zonas, y alguna azul para variar.

`Escenario.terrazas` hace todo esto con un ruido determinista, así que el mapa
sale igual cada vez.

## 5. El imán visual (santuario de cristal)

Todo mapa de simulador tiene algo enorme y brillante que se ve desde todas
partes y da ganas de ir. La receta de `Escenario.santuario`:

1. Montón de 100 bloques girados al azar: piedra gris (55 %), hielo azul (30 %), oro (15 %).
2. 40 cristales de vidrio azul con núcleo de neón, apuntando hacia fuera.
3. Corona de 16 cuchillas doradas (neón y plástico alternos) abiertas hacia arriba.
4. 4 anillos de neón verde lima, inclinados, que giran en sentidos alternos.
5. Vórtice encima: esfera de `ForceField` morada + núcleo de neón + partículas que giran.
6. Chispas por todo el volumen y dos `PointLight` (azul y morada).

Para otros temas cambia los colores (fuego: naranja/rojo/oro; bosque: verde/rosa/blanco).

## 6. Objetos de ambiente

- **Máquina de hielo**: cilindros blanco y azul, tubo de vidrio con núcleo de
  neón, cúpula, copo ❄ en el frontal y consola con pantalla. A su lado, poste
  con cartel flotante "EVENTO / PRÓXIMA NEVADA EN 0:20".
- **Puesto de vender**: mostrador de madera con studs, toldo de 9 tiras
  rojas y blancas inclinado, flecos y cajas de fruta de colores. Letrero "VENDER".
- **Pedestal**: cilindro blanco, aro de neón del color de la rareza, halo
  translúcido en el suelo y rombos de neón que giran. Mientras está bloqueado,
  silueta oscura con "?" y cartel con nombre y precio.

## 7. Iluminación

`MJ.ambienteJugoso()` deja:
- `BloomEffect`: Intensity 0,7, Size 28, Threshold 0,92 (solo brilla el neón).
- `ColorCorrectionEffect`: Saturation 0,3, Contrast 0,08.
- `Atmosphere`: Density 0,28, Haze 1,4, color azul muy claro (la neblina del fondo).
- `SunRaysEffect` suave, `ClockTime` 13,5, `Brightness` 2,6.

En Lighting (a mano en Studio) recomienda `Technology = Future` si el juego no
es muy pesado: las luces de los legendarios y del santuario se ven mucho mejor.

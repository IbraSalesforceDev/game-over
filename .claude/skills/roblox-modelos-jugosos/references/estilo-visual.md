# Estilo visual en 3D

Referencias: `assets/referencias/isla.png`, `corral.png` y `skins-voxel.png`.

De las capturas de otros juegos se toma solo el acabado gráfico (bloques, studs,
colores, goteo). La composición, los animales y los objetos se inventan.

## Índice
1. Paleta y luz (sin brillo)
2. Suelo con studs
3. Mesetas y paredes
4. Vegetación
5. Skins voxel
6. Errores típicos

## 1. Paleta y luz (sin brillo)

Colores de `MJ.Paleta`: saturados y planos.

| Uso | RGB |
|---|---|
| Césped | 96, 214, 62 |
| Tierra | 110, 72, 48 |
| Arena | 236, 214, 160 |
| Naranja de zona/camino | 255, 166, 40 |
| Agua | 40, 150, 235 (transparencia 0,1) |
| Hojas | 46, 170, 70 y 88, 200, 80 |
| Madera | 150, 98, 60 y 96, 62, 40 |
| Roca | 140, 146, 158 |

Luz (`MJ.ambienteJugoso`): Bloom casi apagado (Intensity 0,15, Threshold 1,6),
saturación +0,12, neblina suave, `Brightness` 2. **Sin neón** salvo un detalle
diminuto (una gema). `SmoothPlastic` en todo. Las partículas con `LightEmission`
bajo. Si la escena parece que emite luz, baja eso antes de tocar colores.

## 2. Suelo con studs

- `studs.png` es gris: tablero 2×2 de dos tonos con 2×2 studs cuadrados de
  esquinas redondeadas por casilla. Se tiñe con `Texture.Color3`, así que un
  solo archivo sirve para césped, arena, tierra o naranja.
- `StudsPerTile = 8` → casillas de 4×4 studs. Mantén el mismo valor en todo el
  mapa para que los cuadros encajen.
- Zonas especiales (aparición, tienda, zona de evento): suelo naranja a cuadros
  rodeado de césped. Caminos de arena a cuadros.

## 3. Mesetas y paredes

`Escenario.meseta(padre, base, tam)`:
- Bloque de tierra (studs en los cuatro lados, tierra 110,72,48 → los dos tonos
  del tablero dan el "marrón a cuadros").
- Tapa de césped 1,2 studs más alta, 0,2 más ancha por lado, con studs en todas las caras.
- **Goteo**: cada 2 studs de borde cuelga una tira de césped de 0,6 / 1,2 / 2 / 2,8 studs.
  Es el detalle que más "Roblox" hace el mapa.
- Alturas en múltiplos de 2 studs. Varias mesetas pegadas con alturas distintas
  forman una pared de cañón (`Escenario.pared`).

### Isla flotante y construcciones

- `Escenario.isla`: meseta con goteo y, debajo, capas de tierra y roca que se
  estrechan en escalones. Varias islas a distintas alturas dan profundidad sin suelo.
- `Escenario.casita`: paredes de madera con studs, esquinas oscuras, tejado
  escalonado en dos tonos, puerta, ventanas con jardinera y chimenea.
- `Escenario.estanque`: agua con borde de piedras con studs y nenúfares.
- `Escenario.incubadora`: base de piedra con ribete dorado y nido de paja.
- `Escenario.cartel`, `Escenario.flores`, `Escenario.caminoPiedras` para los detalles.

## 4. Vegetación

- **Árbol de selva**: tronco en dos tramos desplazados, dos ramas, 4 copas planas
  en capas de verdes distintos con studs, 3 lianas finas por copa.
- **Palmera**: tronco de cubos que alternan dos marrones y se curva, 7 hojas largas
  que caen con punta doblada, cocos.
- **Bambú**: cañas verde claro de 0,6 con nudos más oscuros cada 1,4 studs.
- **Helecho**: 6 láminas abiertas desde el centro, flor opcional.
- **Árbol de cubos**: tronco y dos cubos de hojas, para granjas y bosques.
- Reparte sin cuadrícula: alterna tipos y tamaños; pon vegetación encima de las mesetas.

## 5. Skins voxel

Receta (todas las de `Mascotas.lua` la siguen):

- **Solo cajas.** Cuerpo, cabeza, patas, cola. Lo curvo, en escalones (orejas de
  zorro = 3 bloques que se estrechan; corona del búho = aro y tres puntas).
- **Proporciones del animal real**, simplificadas: la rana baja y ancha, el búho
  erguido, el cerdo ancho. Cabeza un 20-30 % más grande de lo real.
- **Ojos de píxel**: bloque negro de ~0,25 × 0,3 pegado a la cara, con un píxel
  blanco de brillo arriba a la derecha. Si el animal tiene ojos especiales, se
  exageran con bloques (la rana los lleva saltones encima de la cabeza; el búho,
  grandes y amarillos con la pupila de píxel).
- **Dibujos** con bloques finos (0,03-0,06 de grosor) que sobresalen apenas: manchas,
  rayas, placas, pecho blanco, mejillas, antifaz. Las tripas grandes pueden ir algo más gruesas (0,1).
- **Animales oscuros** (pingüino, cuervo, pantera): azul noche o marrón muy oscuro en vez
  de negro puro, que en Roblox se ve gris; el negro se reserva para los ojos.
- **Piezas giradas** (aletas abiertas, orejas inclinadas, colas levantadas): quinto
  argumento de `B`, en grados.
- **Paleta por animal**: un color base, un secundario (tripa, morro, pecho) y un
  oscuro para pezuñas, nariz y puntas.
- Apoyada en el suelo, mirando a -Z, 15-45 piezas, soldada a la pieza del cuerpo.
- La rareza no se nota en brillos: se nota en el color de su etiqueta, en el
  tamaño, en detalles extra (la corona del búho rey) o en variantes de color.

## 6. Errores típicos

- Esferas, cilindros lisos o mallas suaves → rompen el estilo voxel.
- Neón, bloom alto, `ForceField`, aros brillantes → "brilla demasiado".
- Studs redondos tipo bola → los de este estilo son cuadrados con esquinas redondeadas.
- Ojos enormes y blancos de dibujo animado → aquí son píxeles negros pequeños.
- Colores pastel o grisáceos → aquí son vivos y planos.

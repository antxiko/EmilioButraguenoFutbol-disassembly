# Por dentro

## Las cifras

| | |
|---|---|
| Volcado | sha1 `2ec712e52016fdb9409498c3546931c4b5d6f69c` |
| Bytes en los listados | 58.066 |
| Código | 14.404 bytes |
| Datos, todos con nombre | 43.662 bytes |
| Instrucciones | 7.319, comentadas 5.992: el 81,9 % |

Reensamblados, los ocho listados dan **la cinta entera, byte a byte**.

A mano van los nombres de las rutinas, de las variables y de los datos, y unos cuatrocientos comentarios. Los demás los escribe un programa nuestro a partir de esos nombres.

## Los listados

| | |
|---|---|
| `topo.asm` | la presentación de Topo Soft |
| `cargador.asm`, `ranuras.asm` | buscar los 64 KB de RAM y quitar el BASIC de en medio |
| `lectura.asm` | leer los cuatro bloques grandes |
| `portada.asm` | la pantalla de carga |
| `bajo.asm` | el partido |
| `medio.asm` | los dibujos de los jugadores |
| `alto.asm` | el menú, el marcador, el campo y el sonido |

![la presentación](../imagenes/presentacion.gif)

## Cuatro imágenes por segundo

En cada vuelta el juego mueve a los 22, pinta el trozo de campo entero en la memoria, pone encima a los jugadores y lo manda todo a la pantalla: 4.600 bytes. Tarda un cuarto de segundo. Solo en mandar la imagen se le van más de tres pantallazos de televisor, y por eso a veces se ve a medio cambiar.

## Dos colores

El campo solo tiene dos colores, verde y negro. Cada jugador es un dibujo de 24 por 24 puntos con dos versiones, una por equipo, y una silueta para recortarlo. Para mirar hacia abajo no hay dibujo nuevo: es el mismo **puesto del revés**. Las baldosas del campo hacen lo mismo.

![el balón y su sombra](../imagenes/balon.png)

El balón es lo único en color. Son **tres sprites** del MSX, uno negro, uno gris y uno blanco. Crece cuando sube. Junto a las porterías se pinta como los jugadores, para que lo tape la red.

## Una ficha para cada cosa

Los 22 jugadores, los dos liniers, el árbitro, el balón y su sombra son lo mismo por dentro: 27 fichas de 25 bytes. Dentro van su sitio, su rumbo, sus tarjetas, su zona y el dibujo que toca.

| En `bajo.asm` | |
|---|---|
| `una_vuelta` (0x1093) | una vuelta entera del partido |
| `pinta_el_campo` (0x11FB) | pintar el campo |
| `pinta_una_figura` (0x14E1) | pintar una figura con su silueta |
| `mueve_a_todos` (0x24D8) | mover las 26 fichas |
| `balon_por_la_linea_de_fondo` (0x2949) | gol, poste, córner o saque de puerta |
| `choca_con_alguien` (0x2D04) | los choques y las faltas |
| `quien_lleva_la_flecha` (0x302B) | a quién llevas |
| `trayectoria_del_chute` (0x3405) | los chutes |
| `piensa_el_ordenador` (0x35E1) | lo que piensa el ordenador |
| `el_ordenador_con_el_balon` (0x3682) | el ordenador con el balón |
| `saque_preparado` (0x3AFD) | los saques |

| En `alto.asm` | |
|---|---|
| `un_segundo_menos` (0x8A4F) | el reloj |
| `interrupcion` (0x8B0F) | cincuenta veces por segundo |
| `firma_escondida` (0x8B9B) | la firma escondida |
| `el_menu` (0x9788) | el menú |
| `toca_la_musica` (0xA444) | el sonido |


## Huellas del Spectrum

La cinta se lee con la rutina del Spectrum, cambiándole los puertos. Los cuadros del menú guardan los colores como el Spectrum y se traducen con una tabla (0x6A99).

## Comprobado

- El campo de esta web, contra el que pinta el juego: ni un punto distinto en siete sitios. La pantalla de carga y el tablero, igual.
- Los tiros a once distancias, las tres faltas, la entrada fuera de la pantalla, el portero que no suelta, los saques, los nueve goles, parar y abandonar.
- El letrero en todos los casos, la firma, el reloj, SHIFT, el hueco del cargador y los quince bytes de las copias.

**Sin comprobar:** no lo hemos probado en un MSX de verdad, ni con joystick, ni hemos jugado un partido entero. A casi todas las jugadas se ha llegado colocando a los jugadores en la memoria. Y nadie ha oído estos sonidos al lado de los originales.

## Rehacerlo

Pon tu cinta en la raíz como `butragueno.tsx` y ejecuta `make`. Con la BIOS de un MSX1 en la variable `MSX_BIOS`, `make imagenes`, `make gif`, `make sonidos` y `make test_juego` rehacen lo demás.

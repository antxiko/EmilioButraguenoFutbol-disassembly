# Under the hood

## The numbers

| | |
|---|---|
| Dump | sha1 `2ec712e52016fdb9409498c3546931c4b5d6f69c` |
| Bytes in the listings | 58,066 |
| Code | 14,404 bytes |
| Data, all of it named | 43,662 bytes |
| Instructions | 7,319, 5,992 commented: 81.9% |

Reassembled, the eight listings give **the whole tape, byte for byte**.

The names of routines, variables and data are written by hand, and so are about four hundred comments. The rest are written by a program of ours from those names. The listings are in Spanish.

## The listings

| | |
|---|---|
| `topo.asm` | Topo Soft's intro |
| `cargador.asm`, `ranuras.asm` | finding the 64 KB of RAM and moving BASIC out of the way |
| `lectura.asm` | reading the four big blocks |
| `portada.asm` | the loading screen |
| `bajo.asm` | the match |
| `medio.asm` | the drawings of the players |
| `alto.asm` | the menu, the scoreboard, the pitch and the sound |

![the intro](imagenes/presentacion.gif)

## Four pictures a second

On every turn the game moves all 22 players, paints the whole visible piece of pitch in memory, puts the players on top and sends everything to the screen: 4,600 bytes. It takes a quarter of a second. Sending the picture alone lasts more than three TV frames, which is why you sometimes see it half changed.

## Two colours

The pitch has only two colours, green and black. Each player is a drawing of 24 by 24 dots in two versions, one per team, plus a silhouette to cut it out. Looking down needs no new drawing: it is the same one **turned upside down**. The tiles of the pitch do the same.

![the ball and its shadow](imagenes/balon.png)

The ball is the only thing in colour. It is **three sprites** of the MSX, one black, one grey and one white. It grows as it rises. Next to the goals it is painted like the players, so that the net can cover it.

## One record for everything

The 22 players, the two linesmen, the referee, the ball and its shadow are the same thing inside: 27 records of 25 bytes. They hold their place, their direction, their cards, their zone and the drawing to use.

| In `bajo.asm` | |
|---|---|
| `una_vuelta` (0x1093) | one whole turn of the match |
| `pinta_el_campo` (0x11FB) | painting the pitch |
| `pinta_una_figura` (0x14E1) | painting a figure with its silhouette |
| `mueve_a_todos` (0x24D8) | moving the 26 records |
| `balon_por_la_linea_de_fondo` (0x2949) | goal, post, corner or goal kick |
| `choca_con_alguien` (0x2D04) | bumps and fouls |
| `quien_lleva_la_flecha` (0x302B) | whom you control |
| `trayectoria_del_chute` (0x3405) | the shots |
| `piensa_el_ordenador` (0x35E1) | what the computer thinks |
| `el_ordenador_con_el_balon` (0x3682) | the computer with the ball |
| `saque_preparado` (0x3AFD) | the restarts |

| In `alto.asm` | |
|---|---|
| `un_segundo_menos` (0x8A4F) | the clock |
| `interrupcion` (0x8B0F) | fifty times a second |
| `firma_escondida` (0x8B9B) | the hidden signature |
| `el_menu` (0x9788) | the menu |
| `toca_la_musica` (0xA444) | the sound |


## Traces of the Spectrum

The tape is read with the Spectrum's routine, with its ports changed. The boxes on the menu keep their colours as the Spectrum does, and they are translated with a table (0x6A99).

## Checked

- The pitch on this site against the one the game paints: not one dot different in seven places. The loading screen and the scoreboard, the same.
- Shots from eleven distances, the three fouls, the tackle off the screen, the goalkeeper who will not let go, restarts, nine goals, pausing and giving up.
- The sign in every case, the signature, the clock, SHIFT, the loader's slot and the fifteen bytes of the copies.

**Not checked:** we have not tried it on a real MSX, or with a joystick, or played a whole match. Almost every move was reached by placing the players in memory. And nobody has heard these sounds next to the originals.

## Rebuilding it

Put your tape in the root as `butragueno.tsx` and run `make`. With an MSX1 BIOS in the `MSX_BIOS` variable, `make imagenes`, `make gif`, `make sonidos` and `make test_juego` rebuild the rest.

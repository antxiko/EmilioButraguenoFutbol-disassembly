# Secretos y fallos

## El gol de Butragueño que nunca verás

Cuando marca el número 9 sale un letrero:

![gol de Butragueño](../imagenes/gol_de_butragueno.gif)

*Con dos jugadores, marca el 9 del primer equipo. Se han quitado los demás.*

Pero **si juegas solo, no te sale nunca**. El mismo gol, con el mismo jugador:

![el mismo gol sin letrero](../imagenes/gol_sin_letrero.gif)

Con un jugador, el programa busca al 9 **del otro equipo** (0x2973). Es decir, en tu partido contra la máquina, Butragueño juega con ella: el letrero solo aparece cuando [el 9 del ordenador](EL-ORDENADOR.html) te marca a ti.

*Comprobado en el emulador, en los cuatro casos.* Si es un despiste o una broma, la cinta no lo dice.

## Vale también en propia puerta

El letrero solo mira quién tocó el balón el último. Si el 9 marca **en su propia portería**, también es `GOL DE BUTRAGUEÑO!!`, aunque el tanto suba al marcador del rival. *Comprobado con dos jugadores.*

## La firma escondida

Durante el partido, mantén pulsadas **C, U y P** a la vez:

![la firma](../imagenes/firma.gif)

`© ANIMAGIC JUNIO/1988`. Es el único sitio donde sale ese nombre: la pantalla de carga solo lleva los de Topo y Ocean, y la firma del dibujo, `KANTXO DESIGN`.

## El reloj miente

Los 15 minutos duran **casi diecinueve**. El juego cuenta los segundos con la interrupción de la pantalla, cincuenta por segundo, pero mientras manda cada imagen tarda tanto que **se pierde unas cuantas**. De cada cinco segundos, uno no se cuenta.

*Medido: en tres minutos de verdad, el reloj baja 2:23. En un MSX de 60 Hz se atrasa menos: 2:43.*

## El nombre de SHIFT

Al redefinir las teclas, elige SHIFT:

![shift](../imagenes/redefinir_con_shift.gif)

En vez del nombre sale **basura**. SHIFT es la primera de la lista, la cuenta empieza en cero y el programa se pasa de largo: busca el nombre 256 textos más allá. La tecla funciona igual.

## El hueco para los trucos

Antes de arrancar, el cargador mira una dirección que la cinta no toca, 0xDAC0. Si alguien ha dejado allí tres bytes con el valor 201, **cambia en el juego los bytes que le digan** y luego empieza. Es una puerta para meter trucos sin tocar la cinta. *Comprobado; para qué la usaban, no lo sabemos.*

## Las copias italianas

El juego salió en Italia con otros nombres, en cintas de revista. Las hemos comparado byte a byte.

**Violli** (*Calcio '90*, de Edigamma, 1990) cambia la pantalla de carga y traduce los textos. El letrero dice `GOAL DI VIOLLI !`, y la firma escondida, `C & C SOFT 1990`.

**Soccer 3** (*C16-MSX*, número 36, 1990) no cambia ni un texto: solo quita la pantalla de carga. A la copia que tenemos le faltan trozos del programa; no parece que pueda funcionar, pero no la hemos ejecutado.

Las dos arrastran **el mismo error**: quince bytes cambiados en 0x37F9, dentro de lo que piensa el ordenador. Donde la rutina debía terminar, vuelve a colocar a **los 22 jugadores en el centro** y perdona a los expulsados, en mitad de la jugada. *Comprobado poniendo esos bytes.* El mismo fallo, byte a byte, está en dos copias pirata en disco, y de ahí parecen venir las italianas. Otra copia en disco, la de Fun Soft, tiene el programa intacto.

## Cosas que nadie usa

- Una rutina que hace **rebotar el balón en los jugadores** (0x2A8E). Está entera y nadie la llama.
- Nueve listas de carreras cortas (0x1F6F).
- Un número que el juego apunta en cada saque, gol y chute, y que nadie lee (0x11CC).

## Si la cinta falla, no te enteras

El cargador lee cuatro bloques y **no mira si han salido bien**. Con un error de lectura, el juego arranca igual, con lo que haya llegado.

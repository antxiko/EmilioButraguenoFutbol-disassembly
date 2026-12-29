# Cómo juega el ordenador

El ordenador lleva a **un solo jugador**, el de las flechas, igual que tú. Sus compañeros van solos, como los tuyos. No corre más ni chuta más fuerte, y no hay niveles.

## Con el balón: un mapa de flechas

No mira dónde estás ni busca a quién pasar. Tiene **el campo dividido en casillas, y en cada una, una flecha**. Está en la cinta tal cual (0x8C5A):

[![el mapa del ordenador](../imagenes/mapa_del_ordenador_peq.png)](../imagenes/mapa_del_ordenador.png)

*Ataca hacia abajo. Azul: corre hacia ahí. Rojo: corre hacia ahí y chuta. La casilla se mira cada ocho pasos.*

Fíjate en las bandas: todas las flechas del borde son rojas y apuntan hacia dentro. Es su forma de no salirse.

Como el mapa es siempre el mismo, **sus ataques se repiten**. Lo que cambia es que, de cada dos veces que le toca chutar, solo lo hace una, al azar.

## Las fintas

Si te acercas mucho, deja el mapa y hace uno de **cuatro quiebros** aprendidos, elegido al azar. Cuando llega a tu área ya no hace fintas.

## Sin el balón

- Va derecho hacia él.
- Solo se tira al suelo a por ti cuando **te persigue hacia su portería**, y la mitad de las veces.
- Su portero se mueve de lado siguiéndote, pero **la cuarta parte** de lo que te mueves tú: sirve para taparte el ángulo. Si el balón está suelto cerca, se tira.

## Si se atasca, dispara

Si pasa dos pasos en el mismo sitio, pulsa el disparo. Por eso a veces hace cosas sin sentido: es su manera de desatascarse. Y es también la forma en que saca las faltas.

## Un gol suyo

![gol del ordenador](../imagenes/gol_del_ordenador.gif)

*Se le ha dejado solo, sin portero.* El letrero tiene [su miga](SECRETOS-Y-FALLOS.html).

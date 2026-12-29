# How the computer plays

The computer controls **a single player**, the one with the arrows, just like you. His team-mates move by themselves, as yours do. It does not run faster or shoot harder, and there are no levels.

## With the ball: a map of arrows

It does not look at where you are, or for someone to pass to. It has **the pitch divided into squares, and in each one, an arrow**. It is on the tape as it is (0x8C5A):

[![the computer's map](imagenes/mapa_del_ordenador_peq.png)](imagenes/mapa_del_ordenador.png)

*It attacks downwards. Blue: run that way. Red: run that way and shoot. It looks at the square every eight steps.*

Look at the touchlines: all the arrows on the edge are red and point inwards. That is how it stays on the pitch.

As the map never changes, **its attacks repeat themselves**. What does change is that, every two times it should shoot, it only does it once, at random.

## Feints

If you get very close it leaves the map and does one of **four dribbles** it knows, picked at random. Once it reaches your area it stops doing them.

## Without the ball

- It goes straight for it.
- It only slides at you when **it is chasing you towards its own goal**, and only half of the time.
- Its goalkeeper follows you sideways, but moves **a quarter** of what you move: that covers the angle. If the ball is loose nearby, he dives.

## When it gets stuck, it shoots

If it spends two steps in the same place, it presses shoot. That is why it sometimes does odd things: it is freeing itself. It is also how it takes free kicks.

## One of its goals

![a goal by the computer](imagenes/gol_del_ordenador.gif)

*It was left alone, with no goalkeeper.* There is [a story](SECRETS-AND-BUGS.html) behind that sign: it says "goal by Butragueño".

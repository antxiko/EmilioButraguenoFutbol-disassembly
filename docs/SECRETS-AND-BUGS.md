# Secrets and bugs

## The Butragueño goal you will never see

When number 9 scores, a sign comes up: `GOL DE BUTRAGUEÑO!!`, "goal by Butragueño".

![goal by Butragueño](imagenes/gol_de_butragueno.gif)

*With two players, the first team's 9 scores. The rest were removed.*

But **if you play alone, you never get it**. The same goal, by the same player:

![the same goal, no sign](imagenes/gol_sin_letrero.gif)

With one player, the program looks for number 9 **of the other team** (0x2973). So in your match against the machine, Butragueño plays for the machine: the sign only appears when [the computer's 9](THE-COMPUTER.html) scores against you.

*Checked on the emulator, in all four cases.* Whether it is a slip or a joke, the tape does not say.

## Own goals count too

The sign only looks at who touched the ball last. If the 9 scores **in his own goal**, it is `GOL DE BUTRAGUEÑO!!` as well, even though the goal goes to the other side. *Checked with two players.*

## The hidden signature

During the match, hold **C, U and P** down together:

![the signature](imagenes/firma.gif)

`© ANIMAGIC JUNIO/1988`, that is, June 1988. It is the only place where that name appears: the loading screen only carries those of Topo and Ocean, and the signature on the drawing, `KANTXO DESIGN`.

## The clock lies

The 15 minutes last **almost nineteen**. The game counts seconds with the screen interrupt, fifty per second, but sending each picture takes so long that **it misses a few**. One second in every five is not counted.

*Measured: in three real minutes the clock goes down 2:23. On a 60 Hz MSX it falls behind less: 2:43.*

## The name of SHIFT

When redefining the keys, choose SHIFT:

![shift](imagenes/redefinir_con_shift.gif)

Instead of the name you get **garbage**. SHIFT is the first on the list, the count starts at zero and the program runs past the end: it looks for the name 256 texts further on. The key itself works.

## The slot for cheats

Before starting, the loader looks at an address the tape never touches, 0xDAC0. If someone has left three bytes with the value 201 there, **it changes whatever bytes of the game they ask for** and then starts. It is a door for adding cheats without touching the tape. *Checked; what they used it for, we do not know.*

## The Italian copies

The game came out in Italy under other names, on magazine tapes. We compared them byte by byte.

**Violli** (*Calcio '90*, by Edigamma, 1990) changes the loading screen and translates the texts. The sign says `GOAL DI VIOLLI !`, and the hidden signature, `C & C SOFT 1990`.

**Soccer 3** (*C16-MSX*, issue 36, 1990) does not change a single text: it just drops the loading screen. The copy we have is missing pieces of the program; it does not look as if it could work, but we have not run it.

Both carry **the same error**: fifteen bytes changed at 0x37F9, inside the computer's thinking. Where the routine should end, it puts **all 22 players back in their kick-off places** and forgives those sent off, in the middle of play. *Checked by putting those bytes in.* The very same fault, byte for byte, is in two pirate copies on disk, and the Italian ones seem to come from there. Another disk copy, Fun Soft's, has the program intact.

## Things nobody uses

- A routine that makes **the ball bounce off players** (0x2A8E). It is complete and nobody calls it.
- Nine lists of short runs (0x1F6F).
- A number the game writes down at every restart, goal and kick, and nobody reads (0x11CC).

## If the tape fails, you are not told

The loader reads four blocks and **does not check whether they came out right**. With a read error the game starts all the same, with whatever arrived.

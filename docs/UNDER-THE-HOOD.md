# Under the hood

| | |
|---|---|
| Bytes explained | 16,384, 100% |
| Code | 12,805 bytes |
| Data | 3,579 bytes |
| Instructions | 5,987 |
| Commented | 2,912, 48.6% |
| Routines and labels | 615 |
| sha1 of the dump | `5c7a13b64b48065231f05c35b4c8b209534f3a8b` |

The listing reassembles into **the same cartridge, byte for byte**. Of the comments, 895 were written by hand, besides the routine names; the rest say which variable, piece of data or routine each thing is. The comments are in Spanish.

## Two MSX computers and a cable

![the question](imagenes/dos.png)

F2 starts a game of **one against one, each on their own MSX**. It needs no device: a cable joins joystick port 2 of both computers.

On every turn of the loop each side sends twenty bytes and receives twenty: position, heading, speed, whether it is firing and whether it has hit. They travel bit by bit over two wires, **one with the data and another that flips whenever there is a new bit** (`envia_por_el_cable`, 0xA8D8; `recibe_los_datos`, 0xA985).

From what the code says, the cable crosses pins 6 and 7 on each side with 1 and 2 on the other. **We have not tried it.** And if the other MSX does not answer, the program waits for ever: there is a count for giving up, but nobody counts it down.

## A horizon made of dots

The whole view is drawn again on every turn of the loop, in 4 KB of RAM, and then copied to the screen. It takes time: the game runs at **about four pictures a second**.

The horizon and the lines on the ground are drawn with **one dot in every four**, to finish sooner. There are eight almost identical routines to trace them, one for each eighth of a turn (`raya_izquierda_arriba`, 0x8D58, and the seven after it).

## Trigonometry in 97 bytes

The cartridge keeps a quarter of the sine wave, 64 bytes, and builds the full sine and cosine tables from it (`monta_las_tablas`, 0xABA5). The arctangent, which tells the direction of each enemy, fits in 33: it only says **how many times in a row each angle comes up** (`descomprime_el_arcotangente`, 0x8373).

## Planes turned at switch-on

There are two drawings of each plane: level and banked. At start-up the game doubles their size and turns them through the four quarters until it has **eight bank angles** (`amplia_un_dibujo`, 0xAB10).

When a plane burns there is no animation: dots are taken away at random until it is gone (`deshace_el_dibujo`, 0x9967).

## Doors that lead nowhere

Seven addresses in RAM are called that hold nothing but the order to return (`llena_de_ret`, 0x877C). They look like hooks for adding things while the game was being written. They were left in.

## What has been checked

- The scenes were set up by writing to memory where the enemy is, which missile is coming or how fast you fly, and then letting the game run on our emulator.
- For the missile and gun scenes one byte of the cartridge was changed so that the enemies fly straight.
- That a missile adds 40; that nine shots bring a plane down; that BS lowers the odds; that the hidden message comes up with its three keys; and that HOME pays.
- The game between two MSX computers: read, not played.
- The screen says 1984. Collections give the cartridge as 1985.
- There is an Italian tape, *Falcon*, that collections give as a copy of this game. We have not opened it.
- It has not been tried on a real MSX.

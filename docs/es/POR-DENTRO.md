# Por dentro

| | |
|---|---|
| Bytes explicados | 16.384, el 100 % |
| Código | 12.805 bytes |
| Datos | 3.579 bytes |
| Instrucciones | 5.987 |
| Comentadas | 2.912, el 48,6 % |
| Rutinas y etiquetas | 615 |
| sha1 del volcado | `5c7a13b64b48065231f05c35b4c8b209534f3a8b` |

El listado reensambla en **el mismo cartucho, byte a byte**. De los comentarios, 895 están escritos a mano, además de los nombres de las rutinas; el resto dicen qué variable, qué dato o qué rutina es cada cosa.

## Dos MSX con un cable

![la pregunta](../imagenes/dos.png)

Con F2 se juega **uno contra otro, cada uno en su MSX**. No usa ningún aparato: los une un cable entre los dos puertos 2 de los mandos.

Cada vuelta, uno manda veinte bytes y recibe otros veinte: posición, rumbo, velocidad, si dispara y si ha dado. Van bit a bit por dos hilos, **uno con el dato y otro que cambia cada vez que hay un bit nuevo** (`envia_por_el_cable`, 0xA8D8; `recibe_los_datos`, 0xA985).

Por lo que se lee en el código, el cable cruza las patillas 6 y 7 de cada lado con la 1 y la 2 del otro. **No lo hemos probado.** Y si el otro MSX no contesta, el programa se queda esperando: hay una cuenta para rendirse, pero nadie la descuenta.

## Un horizonte a base de puntos

Todo el visor se dibuja de nuevo en cada vuelta, en 4 KB de RAM, y luego se copia entero a la pantalla. Tarda: el juego va a **unas cuatro imágenes por segundo**.

El horizonte y las rayas del suelo son líneas con **un punto de cada cuatro**, para acabar antes. Hay ocho rutinas casi iguales para trazarlas, una por cada octavo de vuelta (`raya_izquierda_arriba`, 0x8D58, y las siete siguientes).

## Trigonometría en 97 bytes

El cartucho guarda un cuarto de la onda del seno, 64 bytes, y con él monta las tablas completas de seno y coseno (`monta_las_tablas`, 0xABA5). El arcotangente, que dice en qué dirección está cada enemigo, cabe en 33: solo pone **cuántas veces seguidas sale cada ángulo** (`descomprime_el_arcotangente`, 0x8373).

## Aviones girados al encender

De cada avión hay dos dibujos: recto e inclinado. Al arrancar, el juego los amplía al doble y los gira en los cuatro cuartos hasta tener **ocho inclinaciones** (`amplia_un_dibujo`, 0xAB10).

Cuando arde, no hay animación: se le van quitando puntos al azar hasta que desaparece (`deshace_el_dibujo`, 0x9967).

## Puertas que no llevan a ningún sitio

El programa llama a siete direcciones de la RAM donde solo hay la orden de volver (`llena_de_ret`, 0x877C). Parecen enganches para añadir cosas mientras se escribía. Se quedaron puestos.

## Qué se ha comprobado

- Las escenas se han montado escribiendo en la memoria dónde está el enemigo, qué misil viene o a qué velocidad se vuela, y dejando luego correr el juego en nuestro emulador.
- En las del misil y el cañón se ha cambiado un byte del cartucho para que los enemigos vuelen recto.
- Que un misil suma 40; que nueve disparos derriban; que BS baja la probabilidad; que la dedicatoria sale con sus tres teclas; y que HOME paga.
- El juego entre dos MSX: leído, no jugado.
- En la pantalla pone 1984. Las colecciones dan el cartucho como de 1985.
- Hay una cinta italiana, *Falcon*, que las colecciones dan como copia de este juego. No la hemos abierto.
- No está probado en un MSX de verdad.

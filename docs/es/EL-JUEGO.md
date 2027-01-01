# El juego

![la portada](../imagenes/portada.png)

Un simulador de vuelo en 16 KB: estás en la cabina de un F-16 y hay que **derribar a todos los aviones del nivel**. Lo escribió Les Watts para Nexa, y ASCII lo sacó en cartucho en Japón.

![volar](../imagenes/vuelo.gif)

*Alabeo, tirar del mando y otra vez recto. Un avión inclinado que sube el morro, gira: así se dan las vueltas.*

## El visor

![la cabina](../imagenes/cabina.png)

| | |
|---|---|
| Arriba | El rumbo |
| Izquierda | La velocidad |
| Derecha | La altitud, en cientos de pies |
| El círculo | Sigue al blanco. **Verde, lejos; rojo, a tiro** |
| Abajo a la derecha | Los segundos hasta el blanco, con una S |
| Abajo a la izquierda | Lo que queda del arma elegida |

![el panel](../imagenes/panel.png)

| | |
|---|---|
| **WRN** | Parpadea y pita: te han lanzado un misil |
| **EJT** | Te han derribado |
| **ECM** | Has usado las contramedidas |
| **FUL** | El combustible |
| La esfera | Dónde está cada enemigo, visto desde arriba |
| La pantalla verde | El radar, y los datos del blanco: **R**, distancia; **I**, en qué dirección está; **A**, altitud; **S**, velocidad |

F2 cambia hacia dónde mira el radar. Los mismos tres aviones, de las dos maneras:

| | |
|---|---|
| ![hacia abajo](../imagenes/radarabajo.png)<br>**LOOK-DOWN** | ![hacia arriba](../imagenes/radararriba.png)<br>**LOOK-UP** |

*Hacia abajo, dos de ellos quedan fuera. Están colocados a mano.*

## Los misiles

![un misil](../imagenes/misil.gif)

40 puntos, y el avión explota con un solo impacto. Solo puede haber uno en el aire. *El enemigo se ha colocado delante y vuela recto.*

**No aciertan siempre.** El misil sale de un lado de la pantalla y tiene que llegar hasta el blanco antes de que se acabe la cuenta. Si el avión está muy cerca, no le da tiempo a cruzar.

![blanco a tiro](../imagenes/blanco.png)

*El círculo en rojo: ya se puede lanzar.*

## El cañón

![el cañón](../imagenes/canon.gif)

500 balas. Solo da si el avión está **dentro de la mira y casi encima**. Cada disparo que acierta vale 7 puntos, y hacen falta nueve. *El enemigo se ha colocado delante hasta que cae.*

## Te disparan

![un misil enemigo](../imagenes/contramedida.gif)

Con WRN encendido queda poco tiempo. **La tecla BS** pone las contramedidas: la probabilidad de que te den baja, y desde ese momento cada vuelta que pases muy inclinado la baja un poco más. *El misil se ha puesto escribiendo en la memoria, y se ha hecho que falle.*

![te alcanzan](../imagenes/alcanzado.gif)

*Este se ha hecho que acierte.* También te derriban si un enemigo se te pone encima, apuntándote, demasiadas veces: aguantas seis más el número del nivel.

![las contramedidas](../imagenes/contramedida.png)

*ECM, encendido: ya no se puede usar otra vez contra ese misil.*

## Solo hay un avión

Si te derriban, te estrellas o te quedas sin combustible, **se acaba la partida**.

![derribado](../imagenes/derribado.gif)

*La caída, montada a mano.*

![se acabó](../imagenes/final.png)

## Los mandos

| | |
|---|---|
| Mando o cursores | Inclinar; **adelante baja el morro y atrás lo sube** |
| Botón o SHIFT | Disparar |
| F1, o el botón del segundo mando | Otro blanco |
| F2 | El radar: hacia abajo o hacia arriba |
| F3 | Piloto automático |
| F5 | Cañón o misiles |
| W | Acelerar |
| X o Z | Frenar |
| A | Posquemador |
| C | Mantener la velocidad |
| BS | Contramedidas |
| Del 0 al 7 | Cuánto responde el mando |
| STOP | Pausa; se sigue con la barra |
| HOME | Acabar la partida |
| ESC | Volver a la portada |

**El segundo mando es la palanca de gases**: hacia atrás acelera y hacia delante frena.

[Los diez niveles](LOS-NIVELES.html).

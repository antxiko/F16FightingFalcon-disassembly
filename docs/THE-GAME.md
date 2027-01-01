# The game

![the title screen](imagenes/portada.png)

A flight simulator in 16 KB: you sit in the cockpit of an F-16 and have to **shoot down every plane in the level**. Les Watts wrote it for Nexa, and ASCII released it on cartridge in Japan.

![flying](imagenes/vuelo.gif)

*Bank, pull the stick and level out again. A banked plane that pulls its nose up turns: that is how you come round.*

## The head-up display

![the cockpit](imagenes/cabina.png)

| | |
|---|---|
| Top | Heading |
| Left | Speed |
| Right | Altitude, in hundreds of feet |
| The circle | Follows the target. **Green, far; red, in range** |
| Bottom right | Seconds to the target, with an S |
| Bottom left | What is left of the chosen weapon |

![the panel](imagenes/panel.png)

| | |
|---|---|
| **WRN** | Blinks and beeps: a missile is coming at you |
| **EJT** | You have been shot down |
| **ECM** | You have used the countermeasures |
| **FUL** | Fuel |
| The dial | Where each enemy is, seen from above |
| The green screen | The radar, and the target's data: **R**, range; **I**, which direction it is in; **A**, altitude; **S**, speed |

F2 changes where the radar looks. The same three planes, both ways:

| | |
|---|---|
| ![looking down](imagenes/radarabajo.png)<br>**LOOK-DOWN** | ![looking up](imagenes/radararriba.png)<br>**LOOK-UP** |

*Looking down, two of them are left out. They were placed by hand.*

## The missiles

![a missile](imagenes/misil.gif)

40 points, and one hit blows the plane up. There can only be one in the air. *The enemy has been placed in front and flies straight.*

**They do not always hit.** The missile starts at one side of the screen and has to reach the target before the count runs out. If the plane is very close, it has no time to get across.

![target in range](imagenes/blanco.png)

*The circle in red: ready to launch.*

## The gun

![the gun](imagenes/canon.gif)

500 rounds. It only hits if the plane is **inside the sight and almost on top of you**. Each shot that hits is worth 7 points, and it takes nine. *The enemy has been placed in front until it falls.*

## They shoot at you

![an enemy missile](imagenes/contramedida.gif)

With WRN lit there is not much time. **The BS key** sets off the countermeasures: the chance of being hit drops, and from then on every turn of the loop spent in a steep bank takes a little more off. *The missile was set up by writing to memory, and made to miss.*

![you get hit](imagenes/alcanzado.gif)

*This one was made to hit.* You also go down if an enemy gets on top of you, aiming at you, too many times: you can take six plus the level number.

![the countermeasures](imagenes/contramedida.png)

*ECM lit: it cannot be used again against that missile.*

## There is only one plane

If you are shot down, crash or run out of fuel, **the game is over**.

![shot down](imagenes/derribado.gif)

*The fall, staged by hand.*

![game over](imagenes/final.png)

## The controls

| | |
|---|---|
| Stick or cursors | Bank; **forward puts the nose down, back pulls it up** |
| Button or SHIFT | Fire |
| F1, or the second stick's button | Another target |
| F2 | Radar: looking down or looking up |
| F3 | Autopilot |
| F5 | Gun or missiles |
| W | Speed up |
| X or Z | Slow down |
| A | Afterburner |
| C | Hold the speed |
| BS | Countermeasures |
| 0 to 7 | How strongly the stick responds |
| STOP | Pause; the space bar resumes |
| HOME | End the game |
| ESC | Back to the title screen |

**The second joystick is the throttle**: back speeds up, forward slows down.

[The ten levels](THE-LEVELS.html).

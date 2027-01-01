#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'F16 Fighting Falcon'
EDITOR = 'ASCII'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/F16FightingFalcon-disassembly'
SHA1 = '5c7a13b64b48065231f05c35b4c8b209534f3a8b'
TAM = 16384
CODIGO = 12805
DATOS = 3579
RUTINAS = 615
INSTRUCCIONES = 5987
COMENTARIOS = 2912


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>F16 Fighting Falcon</em> es un juego de ASCII de 1985 para MSX. Todos los derechos sobre el juego siguen siendo de '
       'sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y la imagen del original no se '
       'distribuye.',
 'en': '<em>F16 Fighting Falcon</em> is a 1985 ASCII game for the MSX. All rights in the game remain with their holders. This is '
       'preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'F16 Fighting Falcon - desensamblado comentado',
        'claim': 'Un simulador de combate en 16 KB, con partidas entre <b>dos MSX unidos por un cable</b>. Aqu&iacute; '
                 'est&aacute;n todas las teclas de la cabina, lo que cambia en cada nivel y <b>un coraz&oacute;n escondido</b>.',
        'ficha': ['<b>ASCII, 1985</b>',
                  '<b>De Les Watts, para Nexa</b>',
                  'en la pantalla, <b>1984</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>5c7a13b6...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'F16 Fighting Falcon - commented disassembly',
        'claim': 'A combat simulator in 16 KB, with games between <b>two MSX computers joined by a cable</b>. Here is every key '
                 'in the cockpit, what changes at each level, and <b>a hidden heart</b>.',
        'ficha': ['<b>ASCII, 1985</b>',
                  '<b>By Les Watts, for Nexa</b>',
                  'on screen, <b>1984</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>5c7a13b6...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'the cockpit and its keys', 'la cabina y sus teclas'),
  ('THE-LEVELS.html',
   'LOS-NIVELES.html',
   'The levels',
   'Los niveles',
   'ten, and how the enemy thinks',
   'diez, y c&oacute;mo piensa el enemigo'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'six, in MP3', 'seis, en MP3')],
 [('SECRETS.html', 'SECRETOS.html', 'Secrets', 'Secretos', 'a message with three keys', 'un mensaje con tres teclas')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'two MSX and a cable', 'dos MSX y un cable')]]

VIEJAS = {}

LOGOTIPO = 'rotulo.png'

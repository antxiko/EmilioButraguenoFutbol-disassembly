#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Emilio Butragueño Fútbol'
EDITOR = 'Topo Soft'
ANIO = 1988
REPOSITORIO = 'https://github.com/antxiko/EmilioButraguenoFutbol-disassembly'
SHA1 = '2ec712e52016fdb9409498c3546931c4b5d6f69c'
TAM = 58066
CODIGO = 14404
DATOS = 43662
RUTINAS = 837
INSTRUCCIONES = 7319
COMENTARIOS = 5992


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Emilio Butrague&ntilde;o F&uacute;tbol</em> es un juego de Topo Soft y Ocean de 1988 para MSX. Todos los derechos '
       'sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y documentaci&oacute;n, y '
       'la imagen del original no se distribuye.',
 'en': '<em>Emilio Butrague&ntilde;o F&uacute;tbol</em> is a 1988 Topo Soft and Ocean game for the MSX. All rights in the game '
       'remain with their holders. This is preservation, study and documentation work, and the image of the original is not '
       'distributed.'}

PORTADA = {'es': {'titulo': 'Emilio Butrague&ntilde;o F&uacute;tbol - desensamblado comentado',
        'claim': 'F&uacute;tbol visto desde arriba. Con <b>el mapa de flechas que sigue el ordenador</b>, <b>la franja desde la '
                 'que todos los tiros se van altos</b> y <b>el gol de Butrague&ntilde;o que nunca ver&aacute;s jugando solo</b>.',
        'ficha': ['Topo Soft / Ocean - <b>1988</b>',
                  '<b>uno o dos</b> jugadores',
                  '<b>cinta</b>',
                  '<b>MSX</b>, 64 KB',
                  'Volcado <b>2ec712e5...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>los datos de la cinta</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro.'},
 'en': {'titulo': 'Emilio Butrague&ntilde;o F&uacute;tbol - commented disassembly',
        'claim': 'Football seen from above. With <b>the map of arrows the computer follows</b>, <b>the strip from which every '
                 'shot goes over</b> and <b>the Butrague&ntilde;o goal you will never see playing alone</b>.',
        'ficha': ['Topo Soft / Ocean - <b>1988</b>',
                  '<b>one or two</b> players',
                  '<b>tape</b>',
                  '<b>MSX</b>, 64 KB',
                  'Dump <b>2ec712e5...</b>'],
        'aviso': "<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>the tape's own "
                 'data</b> or from <b>running it</b> on an emulator of ours.'}}

PAGINAS = [[('THE-GAME.html', 'EL-JUEGO.html', 'The game', 'El juego', 'keys, menu and clock', 'teclas, men&uacute; y reloj'),
  ('THE-PITCH.html', 'EL-CAMPO.html', 'The pitch', 'El campo', "whole, with everyone's zone", 'entero, con la zona de cada uno'),
  ('SHOTS-AND-FOULS.html',
   'TIROS-Y-FALTAS.html',
   'Shots and fouls',
   'Tiros y faltas',
   'where to shoot from and what is a foul',
   'desde d&oacute;nde tirar y qu&eacute; se pita'),
  ('THE-COMPUTER.html', 'EL-ORDENADOR.html', 'The computer', 'El ordenador', 'the map it plays with', 'el mapa con el que juega'),
  ('THE-SOUND.html', 'EL-SONIDO.html', 'The sound', 'El sonido', 'six sounds, no music', 'seis sonidos, sin m&uacute;sica'),
  ('THE-TEXTS.html', 'LOS-TEXTOS.html', 'The texts', 'Los textos', 'everything it says, translated', 'todo lo que dice')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the sign, the signature and a slow clock',
   'el letrero, la firma y un reloj lento')],
 [('UNDER-THE-HOOD.html', 'POR-DENTRO.html', 'Under the hood', 'Por dentro', 'how it is made', 'c&oacute;mo est&aacute; hecho')]]

VIEJAS = {}

LOGOTIPO = 'pantalla_carga.png'

#!/usr/bin/env python3
"""Como estan guardadas las cosas en la cinta: el campo, las figuras, las trayectorias del balon, el mapa del ordenador, las zonas y los textos.

Sin numpy ni PIL: los tests del listado lo usan con el Python de Windows.
"""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
M = bytearray(65536)                                          # la memoria, como la deja la cinta
for _m, _o in (("bajo", 0x1000), ("medio", 0x4000), ("alto", 0x8400)):
    with open(os.path.join(RAIZ, "work", _m + ".raw"), "rb") as _f:
        _d = _f.read()
    M[_o:_o + len(_d)] = _d
with open(os.path.join(RAIZ, "work", "portada.raw"), "rb") as _f:
    PORTADA = _f.read()[0x64:]                                # 6.144 bytes de puntos y otros tantos de colores

RUMBOS, CAMPO, PIEZAS = 0x8C5A, 0x8EDA, 0xACB7                # 32 filas de 20
JUGADORES, OTRAS = 0x18D6, 0x1A26                             # las tablas de dibujos
ZONAS, FORMACION, CENTRO = 0x3880, 0x38E4, 0x3914
RECTA, LADO, DIAGONAL = 0x2119, 0x2011, 0x2095
FUEGO = 0x10                                                  # el bit de chutar


def w(a):
    return M[a] | M[a + 1] << 8


def bits(d, ancho):
    """Filas de puntos (0 o 1) de una tira de bytes"""
    return [[d[i + k // 8] >> (7 - k % 8) & 1 for k in range(8 * ancho)] for i in range(0, len(d), ancho)]


def pieza(v):
    """32 por 32 puntos del campo. Con el bit 7, puesta de abajo arriba."""
    a = PIEZAS + 128 * (v & 31)
    b = bits(M[a:a + 128], 4)
    return b[::-1] if v & 0x80 else b


def campo():
    """El campo entero: 640 por 1.024 puntos"""
    o = []
    for f in range(32):
        p = [pieza(M[CAMPO + 20 * f + c]) for c in range(20)]
        o += [sum((x[y] for x in p), []) for y in range(32)]
    return o


def figura(n, equipo=1):
    """El dibujo n (con el bit 7, del reves), de tres bytes de ancho. Las 42 primeras son de jugador y hay una por equipo."""
    k = n & 0x7F
    if k < 42:
        a, al = w(JUGADORES + 8 * k + (0 if equipo == 1 else 4)), 24
    else:
        q = OTRAS + 6 * (k - 42)
        a, al = w(q), M[q + 4]
    b = bits(M[a:a + 3 * al], 3)
    return b[::-1] if n & 0x80 else b


def rumbo(f, c):
    """Lo que dice el mapa del ordenador en esa casilla: (columna, linea, chuta), con -1, 0 o 1"""
    v = M[RUMBOS + 20 * f + c]
    return (v & 1) - (v >> 1 & 1), (v >> 2 & 1) - (v >> 3 & 1), bool(v & FUEGO)


def trayectoria(a):
    """[(columna, linea, por encima del larguero)] de un chute, paso a paso, desde el pie"""
    x = y = alto = 0
    o = []
    while True:
        dx, dy, f = M[a], M[a + 1], M[a + 2]
        x, y = x + dx - 256 * (dx > 127), y + dy - 256 * (dy > 127)
        o.append((x, y, bool(alto)))
        alto ^= f >> 7
        if f & 0x40:
            return o
        a += 6


def zonas():
    """El rectangulo de cada uno de los 22, el primer equipo delante: (izquierda, arriba, derecha, abajo)"""
    return [tuple(M[ZONAS + 4 * k:ZONAS + 4 * k + 4]) for k in range(22)]


def texto(a):
    """Hasta la letra con el bit 7. El % es la enie y el & el signo de copyright."""
    t = ""
    while True:
        t += chr(M[a] & 0x7F)
        if M[a] & 0x80:
            return t.replace("%", "Ñ").replace("&", "©")
        a += 1


def digito(n):
    """Del marcador: cuatro casillas de alto por dos de ancho"""
    a = 0x86E2 + 64 * n
    return M[a:a + 64]

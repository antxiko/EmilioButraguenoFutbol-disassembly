"""El juego en el emulador: el menu, un partido y cualquier momento de el."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import INICIO, VUELTA, Maquina  # noqa: E402

BASE = {}


def cuadros(g, n):
    for _ in range(n):
        g.un_cuadro()


def toca(g, *t, n=12, luego=10):
    g.pulsa(*t)
    cuadros(g, n)
    g.pulsa()
    cuadros(g, luego)


def _pon(k):
    g = BASE["g"].vuelve(BASE[k])
    g.pulsa()
    return g


def menu():
    if "menu" not in BASE:
        g = Maquina().carga(INICIO)
        BASE["g"] = g
        cuadros(g, 120)
        BASE["menu"] = g.guarda()
    return _pon("menu")


# donde esta cada cosa (src/variables_partido.txt)
UNO, DOS, LARGO = 0x1CCB, 0x1DDE, 25                          # las once fichas de cada equipo
BALON, COLUMNA, LINEA = 0x1F3C, 0x1F40, 0x1F41
GOLES, RELOJ, ESPERA, TIENE = 0x86DE, 0x8B92, 0x1C97, 0x1CA2


def jugador(equipo, n):
    """La direccion de la ficha del jugador n (0, el portero; 9, el delantero centro) del equipo 1 o 2"""
    return (UNO if equipo == 1 else DOS) + LARGO * n


def vueltas(g, n=1):
    for _ in range(n):
        for _k in range(400):
            if g.un_cuadro(VUELTA) == VUELTA:
                break
        else:
            raise RuntimeError("se ha parado: %04X" % g.pc)


def partido(solo=True):
    """Un partido recien empezado, saltandose el desfile, con el balon en el centro; con un jugador o con dos"""
    k = "solo" if solo else "dos"
    if k not in BASE:
        g = menu()
        if solo:
            toca(g, "2", luego=100)
        g.pulsa("0")
        g.hasta_pc(0x2E5F)
        g.pulsa()
        cuadros(g, 30)
        g.pulsa("RETURN")
        g.hasta_pc(VUELTA)
        g.pulsa()
        BASE[k] = g.guarda()
    return _pon(k)


def jugando(solo=True):
    """El mismo partido, ya sacado de centro"""
    k = "jugando%d" % solo
    if k not in BASE:
        g = partido(solo)
        vueltas(g, 70)
        g.pulsa("espacio")
        vueltas(g, 3)
        g.pulsa()
        vueltas(g, 12)
        BASE[k] = g.guarda()
    return _pon(k)


def situa(g, f, x, y):
    g.mem[f + 4], g.mem[f + 5] = x, y


def quita(g, *fichas):
    """Fuera del campo, como un expulsado"""
    for f in fichas:
        g.mem[f + 9] = 0xFF


def dale_el_balon(g, f, x, y):
    """Ese jugador en ese sitio, y el balon en su pie"""
    situa(g, f, x, y)
    g.mem[COLUMNA], g.mem[LINEA], g.mem[BALON + 11] = x, y, 0
    g.pon(BALON + 13, [0x8F, 0x20])                           # la trayectoria de estar quieto
    g.mem[0x1CAC] = 0
    g.pon(0x11B9, [min(0x38, max(0, x // 2 - 12)), min(0x68, max(0, y // 2 - 12))])

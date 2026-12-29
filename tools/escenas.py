#!/usr/bin/env python3
"""Los GIF: el juego ejecutado (tools/maquina.py) y las imagenes que pinta el haz, a su ritmo (50 cuadros por segundo).

En casi todas se coloca antes a los jugadores. TOCADO dice que se ha cambiado.
Uso: escenas.py carpeta [escena ...]
"""
import os
import sys

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import pantalla  # noqa: E402
import partida as P  # noqa: E402

TOCADO, ESCENAS = {}, {}


class Camara:
    def __init__(self, g, caja=(0, 0, 256, 192), cada=1):
        self.g, self.im, self.t, self.k, self.caja, self.cada = g, [], [], 0, caja, cada

    def cuadros(self, n, *pcs):
        for _ in range(n):
            r = self.g.un_cuadro(*pcs)
            if r is not None and r in pcs:
                return r
            if self.k % self.cada == 0:
                x, y, z, w = self.caja
                i = np.frombuffer(bytes(self.g.cuadro), np.uint8).reshape(192, 256)[y:w, x:z]
                if not self.im or (i != self.im[-1]).any():
                    self.im.append(i.copy())
                    self.t.append(self.k)
            self.k += 1
        return None

    def vueltas(self, n):
        for _ in range(n):
            while self.cuadros(1, P.VUELTA) is None:
                pass

    def guarda(self, ruta, escala=2, cola=1.0):
        """El GIF cuenta en centesimas y un cuadro son dos."""
        t = [2 * k for k in self.t] + [2 * self.k + int(100 * cola)]
        ims = [pantalla.a_imagen(i, escala) for i in self.im]
        ims[0].save(ruta, save_all=True, append_images=ims[1:], duration=[10 * (b - a) for a, b in zip(t, t[1:])], loop=0, disposal=1, optimize=False)
        print("%-24s %5d imagenes %6.1f s %6d KB" % (os.path.basename(ruta), len(ims), t[-1] / 100, os.path.getsize(ruta) // 1024), flush=True)


def graba(nombre, tocado=None):
    def d(f):
        ESCENAS[nombre] = f
        if tocado:
            TOCADO[nombre] = tocado
        return f
    return d


PUESTOS = "los jugadores se colocan en su sitio antes de empezar"
FUERA = "se quitan los demas jugadores"


def solos(g, *f):
    P.quita(g, *[P.jugador(e, n) for e in (1, 2) for n in range(11) if P.jugador(e, n) not in f])


@graba("presentacion")
def presentacion(r):
    P.BASE.clear()
    g = P.Maquina()
    g.carga(0x9470)
    c = Camara(g, cada=2)
    c.cuadros(3000, 0xD6D8, 0xE1)
    c.guarda(r)


@graba("menu")
def menu(r):
    g = P.menu()
    c = Camara(g)
    c.cuadros(30)
    for t, n in (("espacio", 200), ("espacio", 200), ("espacio", 200), ("2", 90), ("1", 90)):
        g.pulsa(t)
        c.cuadros(8)
        g.pulsa()
        c.cuadros(n)
    c.guarda(r)


def redefine(nombre, fuego):
    @graba(nombre)
    def f(r):
        g = P.menu()
        P.toca(g, "espacio", luego=230)
        c = Camara(g)
        c.cuadros(30)
        for t in ("RETURN", fuego, "W", "S", "A", "D"):
            g.pulsa(t)
            c.cuadros(10)
            g.pulsa()
            c.cuadros(35)
        c.guarda(r)


redefine("redefinir", "M")
redefine("redefinir_con_shift", "SHIFT")


@graba("desfile")
def desfile(r):
    g = P.menu()
    g.pulsa("0")
    g.hasta_pc(0x2E5F)
    g.pulsa()
    P.cuadros(g, 40)
    c = Camara(g)
    for _ in range(4000):
        if c.cuadros(1, P.VUELTA) == P.VUELTA:
            break
    c.guarda(r)


def mueve(c, *pasos):
    """pasos: (teclas, vueltas)"""
    for t, n in pasos:
        c.g.pulsa(*t)
        c.vueltas(n)
    c.g.pulsa()


@graba("jugando")
def jugando(r):
    g = P.partido()
    P.vueltas(g, 56)
    c = Camara(g)
    mueve(c, (("espacio",), 2), ((), 6), (("Q",), 8), (("Q", "P"), 6), (("Q", "espacio"), 1), (("Q",), 10), (("P",), 5), (("P", "espacio"), 1), (("Q",), 12), (("O", "espacio"), 1), ((), 8))
    c.guarda(r)


def al_gol(solo, quien, x, y, nombre):
    @graba(nombre, FUERA + " y el portero contrario")
    def f(r):
        g = P.jugando(solo)
        a, b = P.jugador(quien, 9), P.jugador(3 - quien, 5)
        solos(g, a, b)
        P.situa(g, b, 20, 200 if quien == 1 else 30)
        P.dale_el_balon(g, a, x, y)
        P.vueltas(g, 2)
        c = Camara(g)
        if quien == 1:
            mueve(c, (("Q",), 4), (("Q", "espacio"), 1))
        for _ in range(70):
            c.vueltas(1)
            if g.mem[0x1CAD]:
                break
        else:
            raise RuntimeError("no hay gol")
        print("   letrero:", g.mem[0x1CA5])
        c.vueltas(75)
        c.guarda(r)


al_gol(False, 1, 80, 44, "gol_de_butragueno")
al_gol(True, 1, 80, 44, "gol_sin_letrero")
al_gol(True, 2, 64, 0xB4, "gol_del_ordenador")


@graba("tiro_alto", FUERA)
def tiro_alto(r):
    g = P.jugando(False)
    a, b = P.jugador(1, 9), P.jugador(2, 5)
    solos(g, a, b)
    P.situa(g, b, 20, 200)
    P.dale_el_balon(g, a, 80, 66)
    P.vueltas(g, 2)
    c = Camara(g)
    mueve(c, (("Q",), 3), (("Q", "espacio"), 1), ((), 45))
    c.guarda(r)


def falta(nombre, llevaba):
    @graba(nombre, FUERA + ("" if not llevaba else " y se le da por hecha %s" % ("una falta" if llevaba == 1 else "dos faltas")))
    def f(r):
        g = P.jugando(False)
        a, b = P.jugador(1, 9), P.jugador(2, 5)
        solos(g, a, b)
        g.mem[a + 9] = llevaba
        P.dale_el_balon(g, b, 80, 128)
        P.situa(g, a, 58, 128)
        g.pulsa("P")
        c = Camara(g)
        c.vueltas(4)
        mueve(c, (("P", "espacio"), 1), ((), 52))
        print("   faltas:", g.mem[a + 9])
        c.guarda(r)


falta("falta_aviso", 0)
falta("falta_amarilla", 1)
falta("falta_roja", 2)


def saque(nombre, tecla, x, y, toca, tocado=PUESTOS):
    """El que lleva el balon lo echa fuera; luego se espera al saque"""
    @graba(nombre, tocado)
    def f(r):
        g = P.jugando(False)
        a = P.jugador(toca, 9)
        for e in (1, 2):
            for n in range(1, 11):
                if P.jugador(e, n) != a and abs(g.mem[P.jugador(e, n) + 5] - y) < 36:
                    g.mem[P.jugador(e, n) + 5] = y + 50
        P.dale_el_balon(g, a, x, y)
        P.vueltas(g, 1)
        c = Camara(g)
        t = {1: "espacio", 2: "RETURN"}[toca]
        mueve(c, ((tecla,), 2), ((tecla, t), 1))
        for _ in range(90):
            c.vueltas(1)
            if g.mem[0x3CF0]:
                break
        else:
            raise RuntimeError("no hay saque")
        print("   gesto %d, saca %d desde %d,%d" % (g.mem[0x3CF9], g.mem[0x3CF1], g.mem[0x3CEE], g.mem[0x3CEF]))
        c.vueltas(10)
        g.pulsa("espacio", "RETURN")
        c.vueltas(2)
        g.pulsa()
        c.vueltas(14)
        c.guarda(r)


saque("saque_de_banda", "O", 36, 128, 1)
saque("corner", "arriba", 104, 34, 2)
saque("saque_de_puerta", "Q", 110, 34, 1)


@graba("portero_se_tira", FUERA)
def portero(r):
    g = P.jugando(False)
    a, b = P.jugador(1, 9), P.jugador(2, 0)
    solos(g, a, b)
    P.situa(g, b, 78, 24)
    P.dale_el_balon(g, a, 88, 46)
    P.vueltas(g, 1)
    c = Camara(g)
    mueve(c, (("Q",), 1), (("Q", "espacio"), 1), (("derecha",), 1), (("derecha", "RETURN"), 2), ((), 40))
    c.guarda(r)


@graba("firma")
def firma(r):
    g = P.jugando()
    c = Camara(g)
    c.vueltas(4)
    g.pulsa("C", "U", "P")
    c.vueltas(16)
    g.pulsa()
    c.vueltas(4)
    c.guarda(r)


@graba("se_acaba", "se ponen dos segundos en el reloj y un 2 a 1 en el marcador")
def se_acaba(r):
    g = P.partido()
    P.vueltas(g, 40)
    g.mem[0x86DE], g.mem[0x86DF] = 2, 1
    g.llama(0x86AD)
    g.pon(P.RELOJ, [0, 2])
    c = Camara(g)
    c.cuadros(700)
    c.guarda(r)


if __name__ == "__main__":
    os.makedirs(sys.argv[1], exist_ok=True)
    for e in sys.argv[2:] or ESCENAS:
        ESCENAS[e](os.path.join(sys.argv[1], e + ".gif"))

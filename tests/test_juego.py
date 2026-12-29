"""El juego ejecutado (tools/maquina.py): lo que dice la web, comprobado. Necesita numpy, PIL y la BIOS de un MSX1."""
import os
import sys
import unittest

import numpy as np

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import escenas as E  # noqa: E402
import formatos as F  # noqa: E402
import imagenes as I  # noqa: E402
import partida as P  # noqa: E402
import sonidos as S  # noqa: E402
from maquina import Maquina  # noqa: E402


def segundos(g):
    m, s = g.mem[0x8B92], g.mem[0x8B93]
    return (m >> 4) * 600 + (m & 15) * 60 + (s >> 4) * 10 + (s & 15)


def sitios(g):
    return [(g.mem[0x1CCB + 25 * k + 4], g.mem[0x1CCB + 25 * k + 5]) for k in range(22)]


def mano_a_mano(solo, equipo, x, y, n=9):
    """Uno con el balon y un rival lejos; nadie mas"""
    g = P.jugando(solo)
    a, b = P.jugador(equipo, n), P.jugador(3 - equipo, 5)
    E.solos(g, a, b)
    P.situa(g, b, 20, 200 if equipo == 1 else 30)
    P.dale_el_balon(g, a, x, y)
    P.vueltas(g, 2)
    return g


def chuta(g):
    g.pulsa("Q", "espacio")
    P.vueltas(g, 1)
    g.pulsa()
    y = g.mem[P.LINEA]
    for _ in range(40):
        P.vueltas(g, 1)
        if g.mem[0x1CAD]:
            return y, "gol"
        if g.mem[P.ESPERA]:
            return y, "fuera"
    return y, "se queda corto"


class Dibujos(unittest.TestCase):
    def test_el_campo_dibujado_es_el_del_juego(self):
        c = I.en_verde(F.campo())
        for cx, cy in ((0, 0), (56, 104), (13, 37), (30, 2), (7, 99), (31, 63), (50, 18)):
            g = P.partido()
            g.pon(0x11B9, [cx, cy])
            g.llama(0x11FB)
            b = np.unpackbits(np.frombuffer(bytes(g.mem[0xE500:0xFA00]), np.uint8).reshape(192, 28), axis=1)
            x = 8 * (cx & 3)
            d = np.where(b[:, x:x + 192], 1, 2) != c[8 * cy:8 * cy + 192, 8 * cx:8 * cx + 192]
            self.assertEqual(int(d.sum()), 0, (cx, cy))

    def test_la_pantalla_de_carga(self):
        P.BASE.clear()
        g = Maquina().carga(0xD6F0)
        v = I.casillas(F.PORTADA[:6144], F.PORTADA[6144:12288], 32)
        w = g.indices()
        self.assertEqual(int((np.where(v == 0, 1, v) != np.where(w == 0, 1, w)).sum()), 0)

    def test_el_tablero(self):
        g = P.menu()
        g.llama(0x8442)
        self.assertEqual(int((g.indices()[:, 192:] != np.where(I.por_lineas(F.M[0xBCB7:0xC2B7], F.M[0xC2B7:0xC8B7], 8) == 0, g.vr[7] & 15, I.por_lineas(F.M[0xBCB7:0xC2B7], F.M[0xC2B7:0xC8B7], 8))).sum()), 0)


class Reglas(unittest.TestCase):
    def test_los_tiros_que_se_van_altos(self):
        """Recto y sin portero: gol desde cerca y desde lejos, y por encima desde la franja que se dibuja."""
        a, b = I.desde_donde_se_va_alto()
        self.assertEqual((a, b), (47, 82))
        for y in range(26, 108, 8):
            linea, r = chuta(mano_a_mano(False, 1, 80, y))
            self.assertEqual(r, "fuera" if a <= linea <= b else "gol", linea)

    def test_el_letrero(self):
        """Con dos jugadores, el 9 del primero. Con uno, el 9 del ordenador y no el tuyo."""
        for solo, letrero in ((False, 1), (True, 0)):
            g = mano_a_mano(solo, 1, 80, 40)
            self.assertEqual(chuta(g)[1], "gol")
            P.vueltas(g, 1)
            self.assertEqual((g.mem[0x1CA4], g.mem[0x1CA5]), (9, letrero))
        for n, letrero in ((9, 1), (8, 0)):
            for x in range(60, 104, 4):                       # hasta que el ordenador marque
                g = mano_a_mano(True, 2, x, 0xC0, n)
                for _ in range(60):
                    P.vueltas(g, 1)
                    if g.mem[0x1CAD]:
                        break
                else:
                    continue
                break
            P.vueltas(g, 1)
            self.assertEqual((g.mem[0x1CA4], g.mem[0x1CA5]), (0x80 + n, letrero))

    def test_el_letrero_en_propia_puerta(self):
        """El 9 del primero, en su porteria: el gol es del otro equipo y el letrero sale."""
        g = P.jugando(False)
        a, b = P.jugador(1, 9), P.jugador(2, 5)
        E.solos(g, a, b)
        P.situa(g, b, 20, 30)
        P.dale_el_balon(g, a, 80, 0xD4)
        for t, n in (((), 2), (("A",), 2), (("A", "espacio"), 1), ((), 12)):
            g.pulsa(*t)
            for _ in range(n):
                P.vueltas(g, 1)
        self.assertEqual((g.mem[0x1CAD], g.mem[0x1CAF], g.mem[0x1CA4], g.mem[0x1CA5]), (1, 2, 9, 1))

    def entrada(self, g, a, b, camara=None):
        for k in (0x3CF0, 0x3CF2, 0x1C97, 0x3CF1, 0x1CA2):
            g.mem[k] = 0
        for f in (a, b):
            g.pon(f + 6, [0, 0, 0])
        P.dale_el_balon(g, b, 80, 128)
        P.situa(g, a, 62, 128)
        for t, n in ((("P",), 2), (("P", "espacio"), 1), ((), 12)):
            g.pulsa(*t)
            for _ in range(n):
                if camara:
                    g.pon(0x11B9, camara)
                P.vueltas(g, 1)
                if g.mem[b + 8] == 3:
                    return

    def test_a_la_tercera_falta_a_la_calle(self):
        g = P.jugando(False)
        a, b = P.jugador(1, 9), P.jugador(2, 5)
        E.solos(g, a, b)
        v = []
        for _ in range(3):
            self.entrada(g, a, b)
            self.assertEqual(g.mem[0x3CF2], 1)
            gesto = g.mem[0x3CF9]
            for _ in range(80):
                P.vueltas(g, 1)
                if g.mem[0x3CF0]:
                    break
            v.append((gesto, g.mem[a + 9]))
        self.assertEqual(v, [(4, 1), (6, 2), (5, 0xFF)])

    def test_lo_que_no_se_ve_no_se_pita(self):
        g = P.jugando(False)
        a, b = P.jugador(1, 9), P.jugador(2, 5)
        E.solos(g, a, b)
        self.entrada(g, a, b, [0, 0x68])
        self.assertEqual((g.mem[b + 8], g.mem[0x3CF2], g.mem[a + 9]), (3, 0, 0))

    def test_el_reloj_se_atrasa(self):
        """Tres minutos de verdad son unos dos y veinte del reloj, a 50 Hz."""
        g = P.jugando()
        t = segundos(g)
        P.cuadros(g, 9000)
        self.assertTrue(130 <= t - segundos(g) <= 155, t - segundos(g))

    def test_nueve_goles_y_se_acaba(self):
        g = mano_a_mano(True, 1, 80, 40)
        g.mem[P.GOLES] = 8
        self.assertEqual(chuta(g)[1], "gol")
        self.assertTrue(any(g.un_cuadro(0x114C) == 0x114C for _ in range(1500)))
        self.assertEqual(g.mem[P.GOLES], 9)

    def test_en_cada_saque_se_recolocan_todos(self):
        """21 de los 22 aparecen en la formacion; el otro es el que saca."""
        g = P.jugando()
        f = [(F.M[F.FORMACION + 2 * k], F.M[F.FORMACION + 2 * k + 1]) for k in range(22)]
        for _ in range(400):
            P.vueltas(g, 1)
            if g.mem[0x3CF0]:
                break
        self.assertEqual(sum(a == b for a, b in zip(sitios(g), f)), 21)

    def test_el_portero_no_puede_guardarla(self):
        """A la septima vuelta con ella en las manos hay saque de puerta."""
        g = P.jugando(False)
        b = P.jugador(1, 0)
        E.solos(g, b, P.jugador(2, 5))
        P.situa(g, P.jugador(2, 5), 20, 30)
        P.dale_el_balon(g, b, 80, 220)
        for v in range(40):
            P.vueltas(g, 1)
            if g.mem[P.ESPERA]:
                break
        self.assertTrue(7 <= v <= 10, v)
        self.assertEqual(g.mem[0x3CF9], 7)

    def test_parar_y_abandonar(self):
        g = P.jugando()
        g.pulsa("STOP")
        g.hasta_pc(0x119B)
        g.pulsa()
        P.cuadros(g, 60)
        a = sitios(g), g.mem[0x1F40], g.mem[0x8B93]
        P.cuadros(g, 200)
        self.assertEqual(a, (sitios(g), g.mem[0x1F40], g.mem[0x8B93]))
        g = P.jugando()
        g.pulsa("STOP", "CTRL")
        self.assertEqual(g.hasta_pc(0x114C), 0x114C)


class Secretos(unittest.TestCase):
    def test_la_firma(self):
        """C, U y P a la vez; con una menos, no."""
        for t, sale in ((("C", "U", "P"), True), (("C", "U"), False)):
            g = P.jugando()
            g.pulsa(*t)
            self.assertEqual(any(g.un_cuadro(0x8BB3) == 0x8BB3 for _ in range(60)), sale)

    def test_el_hueco_del_cargador(self):
        P.BASE.clear()
        g = Maquina().carga(0xD71A)
        g.pon(0xDAC0, [0xC9, 0xC9, 0xC9, 2, 0x00, 0x20, 0x77, 0x01, 0x20, 0x88])
        g.hasta_pc(0x1000)
        self.assertEqual(bytes(g.mem[0x2000:0x2002]), b"\x77\x88")

    def test_los_quince_bytes_de_las_copias(self):
        """La rutina que devolvia el rumbo del ordenador recoloca a los 22 y perdona a los expulsados."""
        for mal in (False, True):
            g = P.jugando()
            P.vueltas(g, 30)
            a = P.jugador(1, 4)
            g.mem[a + 9] = 0xFF
            if mal:
                g.pon(0x37F9, bytes.fromhex("211439dd21cb1c111900061aafdddd"))
            antes = sitios(g)
            g.llama(0x37F9)
            centro = [(F.M[F.CENTRO + 2 * k], F.M[F.CENTRO + 2 * k + 1]) for k in range(22)]
            self.assertEqual((sitios(g), g.mem[a + 9]), (centro, 0) if mal else (antes, 0xFF))

    def test_shift_sale_con_basura(self):
        """El nombre de SHIFT se busca 256 textos mas alla: DE acaba fuera de la lista de nombres."""
        g = P.menu()
        g.z.a = 1
        g.z.sp -= 2
        g.mem[g.z.sp], g.mem[g.z.sp + 1] = 0xF6, 0xFF
        g.z.pc = 0xA069
        g.hasta_pc(0x999C)
        self.assertFalse(0xA0B5 <= (g.z.d << 8 | g.z.e) < 0xA103)


class Sonidos(unittest.TestCase):
    def test_los_seis_suenan(self):
        for n, v in S.SONIDOS.items():
            self.assertTrue(any(r in (8, 9, 10) and x & 15 for e in S.toca(v) for r, x in e), n)


if __name__ == "__main__":
    unittest.main()

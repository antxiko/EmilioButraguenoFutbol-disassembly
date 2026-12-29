#!/usr/bin/env python3
"""Los sonidos del partido: se apuntan sus partituras como hace el juego (prepara_la_voz, 0xA421), se toca la musica cincuenta veces por segundo
(toca_la_musica, 0xA444), se apunta lo que escribe en el PSG y se sintetiza a su ritmo.

Uso: sonidos.py carpeta
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import partida as P  # noqa: E402

MS, PREPARA, TOCA, CALLA = 50, 0xA421, 0xA444, 0xAAD1
SONIDOS = {"silbato": ((0, 0xAA0E),), "silbato_del_saque": ((0, 0xAA25),), "silbato_del_final": ((0, 0xAA36),), "silbato_del_gol": ((0, 0xAABA),),
           "chute": ((1, 0xAA58), (2, 0xAA69)), "publico": ((1, 0xAA7A), (2, 0xAA8B))}


def toca(voces, tope=60 * MS):
    """[escrituras de cada cuadro], hasta que las tres fichas se quedan quietas"""
    g = P.partido()
    g.z.iff = 0
    g.z.sp = 0x0F00
    g.llama(CALLA)
    g.llama(TOCA)
    for v, a in voces:
        g.llama(PREPARA, a=v, de=a)
    g.al_psg()
    out, ant = [], None
    for _ in range(tope):
        g.llama(TOCA)
        out.append([(r, v) for _t, r, v in g.al_psg() if r < 14])
        e = bytes(g.mem[0xA917:0xA9B9])
        if e == ant:
            return out
        ant = e
    return out


def main(d):
    import numpy as np
    from psg_sintesis import MUESTREO, a_mp3, desarrolla, sintetiza
    os.makedirs(d, exist_ok=True)
    for n, v in SONIDOS.items():
        cu = toca(v)
        todo, fundido = desarrolla(cu, None, hz=MS, fundido=4.0)
        w = sintetiza(todo, hz=MS, psg0={7: 0xB8})
        if len(w) < MUESTREO:
            w = np.concatenate([w, np.zeros(MUESTREO - len(w), np.int16)])
        a_mp3(w, os.path.join(d, n + ".mp3"), fundido, hz=MS)
        print("%-18s %6.2f s, %d bytes, maximo %d" % (n, len(cu) / MS, os.path.getsize(os.path.join(d, n + ".mp3")), abs(w).max()))


if __name__ == "__main__":
    main(sys.argv[1])

#!/usr/bin/env python3
"""Las imagenes de la web, dibujadas desde los datos de la cinta (tools/formatos.py).

Uso: imagenes.py carpeta
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pantalla  # noqa: E402

VERDE, NEGRO = 2, 1


def dibuja(i, s=1):
    return pantalla.a_imagen(np.asarray(i, np.uint8), s).convert("RGB")


def en_verde(b):
    return np.where(np.asarray(b, np.uint8) > 0, NEGRO, VERDE).astype(np.uint8)


def casillas(puntos, colores, ancho):
    """Un bloque de casillas de la VRAM: ocho bytes por casilla"""
    p, c = (np.frombuffer(bytes(x), np.uint8).reshape(-1, ancho, 8) for x in (puntos, colores))
    b = np.unpackbits(p[..., None], axis=3)
    o = np.where(b, (c >> 4)[..., None], (c & 15)[..., None])
    return o.transpose(0, 2, 1, 3).reshape(-1, 8 * ancho)


def por_lineas(puntos, colores, ancho):
    """Un bloque guardado linea a linea, como lo manda bloque_a_la_vram (0x8420)"""
    p, c = (np.frombuffer(bytes(x), np.uint8).reshape(-1, ancho) for x in (puntos, colores))
    b = np.unpackbits(p[..., None], axis=2)
    return np.where(b, (c >> 4)[..., None], (c & 15)[..., None]).reshape(-1, 8 * ancho)


def tira(filas, s=2, hueco=8):
    """Filas de figuras, cada una de (dibujo, equipo)"""
    f = [[en_verde(F.figura(n, e)) for n, e in fi] for fi in filas]
    al = [max(x.shape[0] for x in fi) for fi in f]
    o = np.full((sum(al) + hueco * (len(f) + 1), max(len(fi) for fi in f) * (24 + hueco) + hueco), VERDE, np.uint8)
    y = hueco
    for fi, h in zip(f, al):
        for k, x in enumerate(fi):
            o[y:y + x.shape[0], hueco + k * (24 + hueco):hueco + k * (24 + hueco) + 24] = x
        y += h + hueco
    return dibuja(o, s)


def letra(n):
    return ImageFont.truetype("C:/Windows/Fonts/arialbd.ttf", n)


def suave(im, x=0.5):
    """El campo mas palido, para dibujar encima"""
    return Image.blend(im, Image.new("RGB", im.size, (255, 255, 255)), x)


def flecha(d, x, y, dx, dy, r, color, grueso):
    n = (dx * dx + dy * dy) ** 0.5
    ux, uy = dx / n, dy / n
    a, b = (x - ux * r, y - uy * r), (x + ux * r, y + uy * r)
    d.line([a, b], fill=color, width=grueso)
    p = r * 0.8
    d.polygon([(b[0] + ux * 3, b[1] + uy * 3), (b[0] - ux * p - uy * p * 0.7, b[1] - uy * p + ux * p * 0.7), (b[0] - ux * p + uy * p * 0.7, b[1] - uy * p - ux * p * 0.7)], fill=color)


def mapa_del_ordenador(cam):
    im = suave(cam)
    d = ImageDraw.Draw(im)
    for f in range(1, 31):
        for c in range(1, 19):
            x, y, chuta = F.rumbo(f, c)
            if x or y:
                flecha(d, 32 * c + 16, 32 * f + 16, x, y, 10, (215, 20, 20) if chuta else (25, 40, 160), 4)
    return im


def zonas_de_los_jugadores(cam, equipo):
    im = suave(cam)
    col = (20, 60, 200) if equipo == 1 else (200, 30, 30)
    capa = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(capa)
    z = F.zonas()[11 * (equipo - 1):][:11]
    for a, b, c, e in z:
        d.rectangle([4 * a, 4 * b, 4 * c, 4 * e], fill=col + (26,), outline=col + (255,), width=3)
    im = Image.alpha_composite(im.convert("RGBA"), capa).convert("RGB")
    d, t = ImageDraw.Draw(im), letra(30)
    for k, (a, b, c, e) in enumerate(z):
        x, y = 2 * (a + c), 2 * (b + e)
        d.ellipse([x - 22, y - 22, x + 22, y + 22], fill=col, outline="white", width=3)
        d.text((x, y), str(F.M[(0x1CCB if equipo == 1 else 0x1DDE) + 25 * k + 1] & 0x7F), fill="white", font=t, anchor="mm")
    return im


def desde_donde_se_va_alto():
    """Las lineas desde las que un tiro recto pasa la de gol (15) por encima del larguero"""
    o, ant = [], 0
    for _x, y, alto in F.trayectoria(F.RECTA):
        if alto:
            o += [n for n in range(ant + 1, -y + 1)]
        ant = -y
    return 15 + min(o) - 1, 15 + max(o) - 1


def tiro_recto(cam):
    """La mitad de arriba del campo, con la franja desde la que un tiro recto sale alto"""
    im = suave(cam.crop((0, 0, 640, 560)), 0.25)
    a, b = desde_donde_se_va_alto()
    capa = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(capa)
    d.rectangle([40, 4 * a, 600, 4 * b + 3], fill=(230, 30, 30, 110))
    im = Image.alpha_composite(im.convert("RGBA"), capa).convert("RGB")
    d = ImageDraw.Draw(im)
    for y, color in ((a - 8, (20, 60, 200)), ((a + b) // 2, (170, 0, 0)), (b + 14, (20, 60, 200))):
        flecha(d, 330, 4 * y - 20, 0, -1, 26, color, 8)
    return im


def main(d):
    os.makedirs(d, exist_ok=True)

    def pon(n, im):
        im.save(os.path.join(d, n + ".png"), optimize=True)
        print("%-26s %s" % (n, im.size))
    pon("pantalla_carga", dibuja(casillas(F.PORTADA[:6144], F.PORTADA[6144:12288], 32), 2))
    cam = dibuja(en_verde(F.campo()))
    pon("campo", cam)
    pon("campo_peq", cam.resize((320, 512), Image.LANCZOS))
    m = mapa_del_ordenador(cam)
    pon("mapa_del_ordenador", m)
    pon("mapa_del_ordenador_peq", m.resize((420, 672), Image.LANCZOS))
    for e, n in ((1, "zonas_del_primero"), (2, "zonas_del_segundo")):
        z = zonas_de_los_jugadores(cam, e)
        pon(n, z)
        pon(n + "_peq", z.resize((340, 544), Image.LANCZOS))
    pon("tiro_recto", tiro_recto(cam))
    pon("tablero", dibuja(por_lineas(F.M[0xBCB7:0xC2B7], F.M[0xC2B7:0xC8B7], 8), 2))
    pon("dos_equipos", tira([[(n, 1) for n in (0, 1, 2, 3, 4, 5, 6, 7, 8)], [(n, 2) for n in (0, 1, 2, 3, 4, 5, 6, 7, 8)]]))
    pon("jugadas", tira([[(n, e) for n in (0x0C, 0x0D, 0x09, 0x0A, 0x01, 0x16, 0x0F, 0x04, 0x10, 0x15, 0x18, 0x12, 0x13, 0x14)] for e in (1, 2)]))
    pon("porteros", tira([[(n, e) for n in (0x21, 0x22, 0x24, 0x25, 0x27, 0x28, 0x1A, 0x1B, 0x1C, 0x1D, 0x1E, 0x1F, 0x20)] for e in (1, 2)]))
    pon("jueces", tira([[(n, 1) for n in (0x40, 0x41, 0x42, 0x43, 0x44, 0x45, 0xC6, 0xC7, 0xC8, 0xC9)]]))
    pon("balon", tira([[(n, 1) for n in range(0x2A, 0x36)] + [(n, 1) for n in (0x39, 0x3A, 0x3B, 0x3C)]]))


if __name__ == "__main__":
    main(sys.argv[1])

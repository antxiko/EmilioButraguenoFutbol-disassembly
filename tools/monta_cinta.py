#!/usr/bin/env python3
"""La cinta (TSX), en las dos direcciones.

  prepara   de los bloques a los binarios que se desensamblan, cada uno en la direccion donde carga y se ejecuta:
              topo.raw      0x9470  la presentacion de Topo Soft
              cargador.raw  0xD6D8  busca la RAM, lee los cuatro bloques y salta al juego
              ranuras.raw   0xAFC8  viene en 0xD802: la ENASLT de la BIOS, copiada en RAM
              lectura.raw   0xD87C  viene detras: la LD-BYTES del Spectrum
              portada.raw   0x88B8  la pantalla de carga
              bajo.raw      0x1000  el principio del programa, con la entrada
              medio.raw     0x4000
              alto.raw      0x8400
  monta     de lo ensamblado (work/monta/*.bin) y src/cinta.json a la cinta entera, y mira que su sha256 es el de la original
"""
import hashlib
import json
import os
import struct
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
W = os.path.join(RAIZ, "work")
SHA = "3f33d8100248e4ee1f5251520930a3cd2386e22278aa0f12a81c0a2b30ba881a"
NOMBRES = {4: b"\xEA" * 10 + b"Buitre", 6: b"\xD0" * 10 + b"TOPO  ", 8: b"\xD0" * 10 + b"LOADER"}
CABECERA = {7: (0x9470, 0xA50D, 0x9470), 9: (0xD6D8, 0xD93D, 0xD6D8)}
# de que listados sale cada bloque, y cuanto mide cada uno
TROZOS = {7: (("topo", 4254),), 9: (("cargador", 0x12A), ("ranuras", 0x7A), ("lectura", 0xC2)), 10: (("portada", 0x3064),), 11: (("bajo", 0x3000),), 12: (("medio", 0x2AB2),), 13: (("alto", 0x44B8),)}
BASIC = {5: "autoejecutable.bas"}


def lee(*r):
    with open(os.path.join(*r), "rb") as f:
        return f.read()


def bloques():
    """{numero de bloque del TSX: datos}, los que llevan"""
    return {n: lee(W, "cinta", "block%02d.raw" % n) for n in range(4, 14)}


def cierra(d):
    """Un bloque como los del Spectrum: la marca (aqui, cero), los datos y el XOR de todo."""
    x = 0
    for v in d:
        x ^= v
    return b"\0" + d + bytes([x])


def prepara():
    b, sale = bloques(), {}
    for n, x in NOMBRES.items():
        assert b[n] == x, n
    for n, t in TROZOS.items():
        if n in CABECERA:
            assert b[n][:6] == struct.pack("<HHH", *CABECERA[n]), n
            d = b[n][6:]
        else:
            d = b[n][1:-1]
            assert b[n] == cierra(d), n
        i = 0
        for m, k in t:
            sale[m], i = d[i:i + k], i + k
        assert i == len(d), n
    for m, d in sale.items():
        with open(os.path.join(W, m + ".raw"), "wb") as f:
            f.write(d)


def monta(d):
    datos = dict(NOMBRES)
    for n, t in TROZOS.items():
        x = b"".join(lee(d, m + ".bin") for m, _k in t)
        datos[n] = struct.pack("<HHH", *CABECERA[n]) + x if n in CABECERA else cierra(x)
    for n, f in BASIC.items():
        with open(os.path.join(RAIZ, "src", f), encoding="ascii") as h:
            datos[n] = (h.read().rstrip("\n").replace("\n", "\r\n").encode("ascii") + b"\r\n").ljust(256, b"\x1A")
    with open(os.path.join(RAIZ, "src", "cinta.json"), encoding="utf-8") as f:
        man = json.load(f)
    out = bytearray(b"ZXTape!\x1a" + bytes(man["version"]))
    for n, b in enumerate(man["blocks"]):
        head, pay = bytes.fromhex(b["head"]), datos.get(n, b"")
        out.append(b["id"])
        if b["id"] == 0x4B:
            out += struct.pack("<I", len(head) + len(pay))
        elif b["id"] == 0x10:
            head += struct.pack("<H", len(pay))
        out += head + pay
    return bytes(out)


def main():
    if sys.argv[1] == "prepara":
        prepara()
        return 0
    t = monta(sys.argv[2])
    h = hashlib.sha256(t).hexdigest()
    print("  la cinta: %d bytes  %s  %s" % (len(t), h, "IDENTICA a la original" if h == SHA else "DISTINTA"))
    return h != SHA


if __name__ == "__main__":
    sys.exit(main())

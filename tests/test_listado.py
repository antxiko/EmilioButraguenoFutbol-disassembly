"""Lo que dicen los listados, comprobado sin ejecutar el juego. Sin numpy ni PIL."""
import glob
import hashlib
import json
import os
import re
import shutil
import sys
import tempfile
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402
import monta_cinta  # noqa: E402

ORG = {"topo": 0x9470, "cargador": 0xD6D8, "ranuras": 0xAFC8, "lectura": 0xD87C, "portada": 0x88B8, "bajo": 0x1000, "medio": 0x4000, "alto": 0x8400}
CODIGO = list(ORG)


def lee(*p):
    with open(os.path.join(RAIZ, *p), encoding="utf-8") as f:
        return f.read()


def crudo(m):
    with open(os.path.join(RAIZ, "work", m + ".raw"), "rb") as f:
        return f.read()


class Cinta(unittest.TestCase):
    def test_la_cinta_se_monta(self):
        """Con los trozos sale el sha256 de la original. make verify lo hace con lo reensamblado."""
        d = tempfile.mkdtemp(dir=os.path.join(RAIZ, "work"))
        try:
            for m in tuple(ORG):
                with open(os.path.join(d, m + ".bin"), "wb") as f:
                    f.write(crudo(m))
            self.assertEqual(hashlib.sha256(monta_cinta.monta(d)).hexdigest(), monta_cinta.SHA)
        finally:
            shutil.rmtree(d)


class Listados(unittest.TestCase):
    def test_todo_explicado(self):
        for m, org in ORG.items():
            n = len(crudo(m))
            hecho = bytearray(n)
            for k, a, b in json.loads(lee("work", m + ".trace.json"))["blocks"]:
                if k == "c":
                    hecho[a - org:b - org] = b"\1" * (b - a)
            for ln in lee("src", m + ".notes").splitlines():
                if ln.startswith("D "):
                    a, b = (int(x, 0) for x in ln.split()[1:3])
                    hecho[max(0, a - org):b - org] = b"\1" * (min(b, org + n) - max(a, org))
            self.assertEqual(hecho.count(0), 0, m)

    def test_el_liston(self):
        """El de la serie: 40 % de instrucciones comentadas como minimo, y 0 rutinas flojas."""
        import subprocess
        for m in CODIGO:
            t = subprocess.run([sys.executable, os.path.join(RAIZ, "tools", "densidad.py"), os.path.join(RAIZ, "src", m + ".asm")], capture_output=True, text=True, check=True).stdout
            self.assertGreaterEqual(float(re.search(r"([0-9.]+) %\s*$", t)[1]), 40.0, m)
            self.assertRegex(t, r"---- 0 rutinas por debajo del 10 %")

    def test_los_comentarios_dicen_algo(self):
        """Ninguno se queda en "vuelve", "lo aparta" o "avanza en la tabla"."""
        import contexto
        for m in CODIGO[1:]:
            t = [ln.split(" ", 2)[2] for ln in lee("src", m + ".notes").splitlines() if ln.startswith("C ")]
            self.assertEqual([x for x in t if contexto.generico(x) or x == contexto.PONE], [], m)

    def test_ninguna_rutina_llamada_sin_nombre(self):
        for m in ORG:
            self.assertEqual(re.findall(r"call L_[0-9A-F]{4}", lee("src", m + ".asm")), [], m)

    def test_segunda_linea(self):
        for m in ORG:
            self.assertRegex(lee("src", m + ".asm").splitlines()[1], r"^; EMILIO BUTRAGUENO FUTBOL - MSX \(Topo Soft\) - ")

    def test_nada_de_mas(self):
        self.assertEqual({os.path.basename(x)[:-4] for x in glob.glob(os.path.join(RAIZ, "src", "*.asm"))}, set(ORG))

    def test_nada_de_otros_juegos(self):
        malos = ["guillermo" + " tell", "living" + "stone", "last" + " mission", "goo" + "dy", "gonz" + "zalezz", "cor" + "sarios", "cosa " + "nostra", "cosmic" + " sheriff", "turbo" + " girl", "mega" + "nova", "phan" + "tis", "hun" + "dra", "nona" + "med", "chi" + "cago", "gang" + "ster", "despe" + "rado", "sur" + "vivor", "con" + "sola"]
        for f in glob.glob(os.path.join(RAIZ, "src", "*")) + glob.glob(os.path.join(RAIZ, "tools", "*.*")) + [os.path.join(RAIZ, "Makefile")]:
            if os.path.isfile(f) and "contenido_web" not in f and not f.endswith("z80msx.dll"):
                with open(f, encoding="utf-8", errors="replace") as h:
                    t = h.read().lower()
                for x in malos:
                    self.assertNotRegex(t, r"\b%s\b" % re.escape(x), os.path.basename(f))


class Datos(unittest.TestCase):
    def test_los_textos(self):
        t = [F.texto(a) for a in (0x11CD, 0x8BBF, 0x99D5, 0x99E2, 0x99F1, 0x9A00, 0xA07B, 0xA080)]
        self.assertEqual(t, ["GOL DE BUTRAGUEÑO!!", "© ANIMAGIC JUNIO/1988", "1.- SELECCION", "2.- 1 JUGADOR  ", "2.- 2 JUGADORES", "0.- COMENZAR", "FUEGO", "ARRIBA"])

    def test_solo_el_tiro_recto_sube_por_encima(self):
        self.assertEqual([[k + 1 for k, p in enumerate(F.trayectoria(a)) if p[2]] for a in (F.RECTA, F.LADO, F.DIAGONAL)], [list(range(5, 12)), [], []])
        self.assertEqual([F.trayectoria(a)[-1][:2] for a in (F.RECTA, F.LADO, F.DIAGONAL)], [(0, -96), (48, 0), (48, -48)])

    def test_el_mapa_del_ordenador(self):
        """640 casillas; el borde, vacio; y cuantas mandan chutar."""
        v = [F.rumbo(f, c) for f in range(32) for c in range(20)]
        self.assertEqual((len(v), sum(1 for x, y, _c in v if x or y), sum(c for _x, _y, c in v)), (640, 540, 107))

    def test_los_once_de_cada_equipo(self):
        """Clases del 1 al 10, con el 5 dos veces; las del segundo equipo llevan el bit 7."""
        for a, k in ((0x1CCB, 0), (0x1DDE, 0x80)):
            self.assertEqual([F.M[a + 25 * n + 1] - k for n in range(11)], [1, 2, 3, 4, 5, 5, 6, 7, 8, 9, 10])

    def test_el_nueve_del_letrero(self):
        t = lee("src", "bajo.asm")
        i = t.index("\nes_gol:")
        self.assertRegex(t[i:i + 700], r"(?s)ld d,009h.*09776h.*jr nz.*ld d,089h")

    def test_nadie_mira_si_la_cinta_se_ha_leido_bien(self):
        """Detras de cada lectura no hay ningun salto con el acarreo."""
        t = lee("src", "cargador.asm")
        t = t[t.index("\ncarga_y_ejecuta:"):t.index("\nmira_si_hay_un_cambio:")]
        self.assertEqual(t.count("0d87ch"), 4)
        self.assertNotRegex(t, r"\t(jr|jp|call|ret) (nc|c|nz|z)\b")


if __name__ == "__main__":
    unittest.main()

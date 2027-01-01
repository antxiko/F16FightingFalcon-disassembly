#!/usr/bin/env python3
"""Todas las imagenes y los sonidos, de una pasada. Las escenas se montan escribiendo en las variables del juego: donde esta el enemigo,
que misil viene, cuanto aguanta el avion. Los sonidos sueltos se piden a la rutina B17Bh, la misma que usa el juego.
Uso: escenas.py <imagenes> <sonidos> [cuales]"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import numpy as np  # noqa: E402
import partida as J  # noqa: E402
import psg_sintesis as ps  # noqa: E402
import vdp  # noqa: E402
from maquina import Maquina, imagen  # noqa: E402
from PIL import Image  # noqa: E402

CAR = sys.argv[1] if len(sys.argv) > 1 else "work/web/img"
SON = sys.argv[2] if len(sys.argv) > 2 else "work/web/audio"
CPU = 3579545.0


def gif(t, nombre, corte=None, escala=1, pausa=0):
    ims, cu = [], []
    for c, ix in t:
        im = imagen(ix)
        im = im.crop(corte) if corte else im
        im = im.resize((im.width * escala, im.height * escala), Image.NEAREST) if escala > 1 else im
        if ims and ims[-1].tobytes() == im.tobytes():
            continue
        ims.append(im)
        cu.append(c)
    cu.append(t[-1][0] + 2)
    ms = [10 * max(2, round(b * 100 / 60) - round(a * 100 / 60)) for a, b in zip(cu, cu[1:])]
    ms[-1] += pausa
    p = os.path.join(CAR, nombre + ".gif")
    ims[0].save(p, save_all=True, append_images=ims[1:], duration=ms, loop=0, optimize=False, disposal=1)
    print("%-16s %4d imagenes %5.1f s %5d KB" % (nombre, len(ims), sum(ms) / 1000, os.path.getsize(p) // 1024), flush=True)


def png(m, nombre, corte=None, escala=2):
    im = imagen(m.indices())
    im = im.crop(corte) if corte else im
    im.convert("RGB").resize((im.width * escala, im.height * escala), Image.NEAREST).save(os.path.join(CAR, nombre + ".png"))


def onda(ev, ini, fin):
    """Los registros del PSG, escritos cada uno en su momento, a sonido."""
    reg, cuadros, k = [0] * 16, [], 0
    reg[7] = 0xBF
    paso = CPU / 240
    for q in range(int((fin - ini) / paso) + 1):
        c = {}
        while k < len(ev) and ev[k][0] < ini + (q + 1) * paso:
            if ev[k][1] < 16:
                c[ev[k][1]] = ev[k][2]
            k += 1
        cuadros.append(sorted(c.items()))
    return ps.sintetiza(cuadros, 240, {7: 0xB8})


def graba(m, nombre, corre):
    m.sonidos()
    a, antes = m.reloj, [(m.reloj, r, m.psg[r]) for r in range(14) if r != 13]      # como estaban los registros
    corre()
    o = onda(antes + m.sonidos(), a, m.reloj)
    ps.a_mp3(o, os.path.join(SON, nombre + ".mp3"))
    print("%-16s %5.1f s  maximo %.2f" % (nombre, len(o) / ps.MUESTREO, float(np.abs(o).max())), flush=True)


class Cinta:
    """Lo que se va viendo, de dos en dos cuadros, para un GIF."""
    def __init__(self, m=None, cada=3):
        self.m, self.t, self.cada = m, [], cada

    def __call__(self):
        if self.m and (not self.t or self.m.cuadro - self.t[-1][0] >= self.cada):
            self.t.append((self.m.cuadro, self.m.indices()))


def portada():
    m = Maquina()
    m.hasta(0xAD1A, tope=3000)
    m.cuadros(3)
    png(m, "portada")
    m.pulsa("f2")
    m.hasta(0xB058, tope=900)
    m.pulsa()
    m.cuadros(3)
    png(m, "dos")


def niveles():
    p = J.Partida(volar=False)
    p.ve = v = Cinta(p.m)
    for n in range(10):
        p.m.mem[0xD6F8] = n
        p.m.z.pc = 0xADD9
        p.m.hasta(0xAE31, tope=900)
        p.cuadros(45)
        v.t = v.t[:-1] + [(p.m.cuadro, p.m.indices())]
    gif([t for t in v.t], "niveles")


def cabina():
    p = J.Partida(1)
    p.vueltas(3)
    png(p.m, "cabina")
    png(p.m, "panel", (0, 124, 256, 192), 3)
    for n, k in ((5, "noche"), (7, "niebla")):
        p = J.Partida(n, J.QUIETOS)
        p.enemigo(0, 1500, 150, 40)
        p.enemigo(1, 1900, -250, 20)
        p.vueltas(2)
        png(p.m, k)


def vuelo():
    p = J.Partida(1)
    p.m.mem[0xC112] = 31
    p.vueltas(2)
    p.ve = v = Cinta(p.m)
    for k, n in (("derecha", 6), (None, 2), ("abajo", 8), (None, 4), ("arriba", 6), ("izquierda", 10), (None, 8)):
        p.m.pulsa(*([k] if k else []))
        p.vueltas(n)
    gif(v.t, "vuelo")


def canon():
    p = J.Partida(1, J.QUIETOS)
    m = p.m
    p.vueltas(2)
    m.pulsa("f5")
    p.vueltas(1)
    m.pulsa()
    p.vueltas(5)
    p.ve = v = Cinta(m)
    p.enemigo(0, 330, 0, 30)
    p.vueltas(2)
    m.pulsa("shift")
    for _ in range(14):
        if not m.mem[0xC12A] and m.mem[0xC129] < 9:
            p.enemigo(0, 330, 0, 30)
        p.vueltas(1)
    m.pulsa()
    p.vueltas(10)
    print("canon: puntos", p.w(0xD6A9), "aguanta", m.mem[0xC129])
    gif(v.t, "canon")


def misil():
    p = J.Partida(1, J.QUIETOS)
    m = p.m
    p.vueltas(2)
    p.enemigo(0, 1300, 60, 30)
    p.ve = v = Cinta(m)
    p.vueltas(2)
    png(m, "blanco")
    m.pulsa("shift")
    p.vueltas(2)
    m.pulsa()
    for _ in range(60):
        p.vueltas(1)
        if m.mem[0xC12A]:
            break
    print("misil: puntos", p.w(0xD6A9))
    p.vueltas(10)
    gif(v.t, "misil")


def viene():
    for nombre, prob, ecm in (("contramedida", 0x50, True), ("alcanzado", 0xFF, False)):
        p = J.Partida(1, J.QUIETOS)
        m = p.m
        p.enemigo(0, 2600, 200, 60, 0x80, 300)
        p.vueltas(2)
        p.ve = v = Cinta(m)
        m.mem[0xD637] = 0x1C
        p.pw(0xD638, 0xC115)
        m.mem[0xD63A] = m.mem[0xD63B] = prob
        p.vueltas(12)
        if ecm:
            m.pulsa("bs")
            p.vueltas(1)
            m.pulsa()
            print("contramedida: queda", m.mem[0xD63B])
            png(m, "contramedida")
            m.mem[0xD63B] = 0
            p.vueltas(20)
        else:
            p.cuadros(390)
        gif(v.t, nombre)


def radar():
    for nombre, v in (("radarabajo", 0x6E), ("radararriba", 0x1D6)):
        p = J.Partida(6, J.QUIETOS)
        p.vueltas(2)
        if v != 0x6E:
            p.m.pulsa("f2")
            p.vueltas(1)
            p.m.pulsa()
            p.vueltas(1)
        for k, (x, y, z) in enumerate(((2400, 500, -60), (3000, -900, 120), (2000, 100, 330))):
            p.enemigo(k, x, y, z)
        p.vueltas(1)
        assert p.w(0xD6CF) == v, hex(p.w(0xD6CF))
        png(p.m, nombre, (0, 124, 256, 192), 3)


def tres():
    p = J.Partida(6)
    p.m.mem[0xC112] = 31
    for k, (x, y, z) in enumerate(((1900, 350, 60), (1500, -250, 20), (1100, 60, 90))):
        p.enemigo(k, x, y, z, (0, 10, 246)[k])
    p.vueltas(2)
    p.ve = v = Cinta(p.m)
    p.vueltas(30)
    gif(v.t, "tres")


def cerca():
    p = J.Partida(1, J.QUIETOS)
    p.vueltas(2)
    p.ve = v = Cinta(p.m)
    for d in (9000, 7000, 5000, 3600, 2500, 1900, 1400, 1000, 700, 500, 380, 300, 240, 200, 160, 120):
        p.enemigo(0, d, 0, 10 + d // 30)
        p.vueltas(2)
    gif(v.t, "cerca")


def perdida():
    p = J.Partida(1)
    p.m.mem[0xC112] = 31
    p.vueltas(2)
    p.pw(0xC103, 92)
    p.m.mem[0xC106] = 4
    p.ve = v = Cinta(p.m)
    p.vueltas(24)
    gif(v.t, "perdida")


def sonico():
    p = J.Partida(1)
    p.vueltas(2)
    p.pw(0xC103, 355)
    p.ve = v = Cinta(p.m)
    p.vueltas(26)
    gif(v.t, "barrera")


def final():
    p = J.Partida(1)
    p.vueltas(2)
    p.pw(0xD6A9, 347)
    p.pw(0xC10F, 900)
    p.m.mem[0xC106] = 220
    p.m.mem[0xC112] = 255
    p.vueltas(1)
    p.ve = v = Cinta(p.m)
    p.vueltas(14)
    gif(v.t, "derribado")
    p.ve = None
    p.m.mem[0xD6F8] = 9
    p.m.z.pc = 0xA326
    p.m.hasta(0xAA96, tope=3000)
    png(p.m, "final")


def aviones():
    """Los dibujos del enemigo, ya girados y ampliados por el programa: tres vistas, ocho inclinaciones, tres tamanos."""
    m = J.Partida(1).m
    for v in range(3):
        for nombre, base, paso, lado, e in (("grande", 0xC78A, 0x400, 32, 3), ("medio", 0xC18A, 0x100, 16, 4), ("chico", 0xC48A, 0x100, 16, 4)):
            ims = []
            for k in range(8):
                im = Image.new("RGB", (lado, lado), tuple(vdp.PALETA[4]))
                a = base + paso * v + k * lado * lado // 8
                for y in range(lado):
                    for x in range(lado):
                        if m.mem[a + 64 * (x // 16) + 32 * (y // 16) + 16 * (x % 16 // 8) + y % 16] >> (7 - x % 8) & 1:
                            im.putpixel((x, y), tuple(vdp.PALETA[14]))
                ims.append(im.resize((lado * e, lado * e), Image.NEAREST))
            ims[0].save(os.path.join(CAR, "a-%s%d.gif" % (nombre, v + 1)), save_all=True, append_images=ims[1:], duration=250, loop=0, optimize=False, disposal=1)


def dedicatoria():
    p = J.Partida(1)
    p.vueltas(3)
    p.m.pulsa("ctrl", "shift", ":")
    p.vueltas(1)
    p.m.pulsa()
    p.cuadros(2)
    png(p.m, "dedicatoria", (0, 124, 128, 192), 4)


def sonidos():
    p = J.Partida(1, J.con((0x8234, 0xC9)))                                  # sin el ruido del motor, que lo pone esa rutina
    m = p.m
    p.vueltas(2)
    for k, nombre in enumerate(("aviso", "explosion", "impacto", "misil", "canon")):
        foto = m.guarda()

        def pide(k=k):
            m.hasta(0x80B7, tope=900)
            sp = m.z.sp - 2
            m.pw(sp, 0x80B7)
            m.z.sp, m.z.a, m.z.pc = sp, k, 0xB17B
            m.cuadros(150)
        graba(m, nombre, pide)
        m.recupera(foto)
    p = J.Partida(1)
    p.vueltas(2)

    def motor():
        for v in (200, 300, 400, 500, 600, 700, 800, 900):
            p.pw(0xC103, v)
            p.cuadros(50)
    graba(p.m, "motor", motor)


TODO = (portada, niveles, cabina, vuelo, canon, misil, viene, radar, tres, cerca, perdida, sonico, final, aviones, dedicatoria, sonidos)
if __name__ == "__main__":
    os.makedirs(CAR, exist_ok=True)
    os.makedirs(SON, exist_ok=True)
    for f in TODO:
        if len(sys.argv) < 4 or f.__name__ in sys.argv[3:]:
            f()

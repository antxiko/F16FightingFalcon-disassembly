#!/usr/bin/env python3
"""De la portada al nivel que se quiera, escribiendo su numero en D6F8; y lo justo para montar cada escena con las variables del listado."""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from maquina import ROM, Maquina  # noqa: E402

FICHAS = (0xC115, 0xC13C, 0xC163)


class Partida:
    def __init__(self, nivel=1, rom=None, volar=True):
        m = self.m = Maquina(rom)
        self.ve = None
        assert m.hasta(0xAD1A, tope=3000) == 0xAD1A
        m.cuadros(3)
        m.pulsa("f1")
        assert m.hasta(0xAE31, tope=900) == 0xAE31
        m.pulsa()
        if not volar:
            return
        m.mem[0xD6F8] = nivel - 1
        m.pulsa("espacio")
        assert m.hasta(0x8411, tope=900) == 0x8411
        m.pulsa()
        assert m.hasta(0x80B7, tope=900) == 0x80B7
        m.mem[0xD80A] = 0                                                   # que no cuente como demostracion

    def b(self, a):
        return self.m.mem[a]

    def w(self, a):
        return self.m.mem[a] | self.m.mem[a + 1] << 8

    def pw(self, a, v):
        self.m.mem[a], self.m.mem[a + 1] = v & 255, v >> 8 & 255

    def vueltas(self, n):
        """n vueltas enteras del bucle de 80B7h."""
        for _ in range(n):
            a = self.b(0xD6E3)
            for _ in range(120):
                self.cuadros(1)
                if self.b(0xD6E3) != a:
                    break

    def cuadros(self, n):
        for _ in range(n):
            self.m.cuadros(1)
            if self.ve:
                self.ve()

    def enemigo(self, k=0, dx=2000, dy=0, dz=0, rumbo=0, vel=None):
        """Coloca al enemigo k a esa distancia del jugador."""
        f = FICHAS[k]
        for o, base, d in ((5, 0xC107, dx), (9, 0xC10B, dy), (13, 0xC10F, dz)):
            self.pw(f + o, self.w(base) + d & 0xFFFF)
        self.m.mem[f] = rumbo
        self.m.mem[f + 3] = self.m.mem[f + 4] = 0
        self.pw(f + 1, self.w(0xC103) if vel is None else vel)


def con(*cambios):
    """El cartucho con esos bytes cambiados."""
    r = bytearray(ROM)
    for a, v in cambios:
        r[a - 0x8000] = v
    return bytes(r)


QUIETOS = con((0x985E, 0xC9))                                               # los enemigos no persiguen: vuelan rectos

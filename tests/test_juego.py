"""El cartucho ejecutado. Hace falta la BIOS de un MSX japones (variable MSX_BIOS)."""
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import partida as J  # noqa: E402


class Juego(unittest.TestCase):
    def test_un_misil_suma_cuarenta(self):
        p = J.Partida(1, J.QUIETOS)
        p.vueltas(2)
        p.enemigo(0, 1300, 60, 30)
        p.vueltas(2)
        p.m.pulsa("shift")
        p.vueltas(2)
        p.m.pulsa()
        p.vueltas(36)
        self.assertEqual(p.w(0xD6A9), 40)
        self.assertEqual(p.b(0xD6A0), 1)

    def test_nueve_disparos(self):
        """Dispara dos veces por vuelta: con ocho sigue entero, con diez ya cae."""
        p = J.Partida(1, J.QUIETOS)
        p.vueltas(2)
        p.m.mem[0xD6A2] = 0
        p.enemigo(0, 330, 0, 30)
        p.vueltas(2)
        p.m.pulsa("shift")
        n = []
        for _ in range(30):
            p.enemigo(0, 330, 0, 30)
            p.vueltas(1)
            n.append((p.w(0xD6A9) // 7, p.b(0xC129) >= 9))
            if n[-1][1]:
                break
        self.assertEqual(n[-2:], [(8, False), (10, True)])

    def test_las_contramedidas(self):
        """Inclinado no baja nada; con BS bajan 32 y luego dos por vuelta."""
        p = J.Partida(1, J.QUIETOS)
        p.vueltas(2)
        m = p.m.mem
        m[0xD637], m[0xD63A], m[0xD63B] = 60, 100, 100
        p.pw(0xD638, 0xC115)
        m[0xC105] = 60
        p.vueltas(4)
        self.assertEqual(m[0xD63B], 100)
        p.m.pulsa("bs")
        p.vueltas(1)
        p.m.pulsa()
        self.assertIn(m[0xD63B], (68, 66))
        m[0xC105] = 60
        a = m[0xD63B]
        p.vueltas(3)
        self.assertEqual(a - m[0xD63B], 6)

    def test_home_paga(self):
        p = J.Partida(10)
        p.vueltas(2)
        p.m.pulsa("home")
        self.assertEqual(p.m.hasta(0xA35E, tope=300), 0xA35E)
        self.assertEqual(p.w(0xD6A9), 76)

    def test_la_dedicatoria(self):
        def fila(*t):
            p = J.Partida(1)
            p.vueltas(3)
            p.m.pulsa(*t)
            p.vueltas(1)
            return bytes(p.m.vram[0x1508:0x1550])
        normal = fila()
        self.assertEqual(fila(":"), normal)
        self.assertNotEqual(fila("ctrl", "shift", ":"), normal)


if __name__ == "__main__":
    unittest.main()

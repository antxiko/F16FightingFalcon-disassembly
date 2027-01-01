"""Lo que el reensamblado no puede cazar. Sin numpy ni PIL ni BIOS: solo la ROM y el listado."""
import collections
import hashlib
import json
import os
import re
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


with open(os.path.join(RAIZ, "f16falcon.rom"), "rb") as _f:
    ROM = _f.read()
ASM, NOTAS = lee("src", "f16falcon.asm"), lee("src", "f16falcon.notes")
INS = [(int(m.group(2), 16), ";" in m.group(3)) for m in re.finditer(r"^\t(?!def[bwms])([^;\n]+?)\s*;([0-9a-f]{4})(.*)$", ASM, re.M)]
DATOS = [(int(a, 16), int(b, 16)) for a, b in re.findall(r"^D 0x([0-9A-F]{4}) 0x([0-9A-F]{4})", NOTAS, re.M)]


class Listado(unittest.TestCase):
    def test_la_rom(self):
        self.assertEqual(hashlib.sha1(ROM).hexdigest(), "5c7a13b64b48065231f05c35b4c8b209534f3a8b")

    def test_cuarenta_por_ciento_comentado(self):
        self.assertGreaterEqual(100 * sum(c for _, c in INS), 40 * len(INS))

    def test_las_llamadas_tienen_nombre(self):
        self.assertLessEqual(set(re.findall(r"call (?:n?[zc],|p[oe]?,|m,)?(L_[0-9A-F]{4})", ASM)), set())

    def test_notas_en_su_sitio(self):
        donde, hay = [int(x, 16) for x in re.findall(r"^C 0x([0-9A-F]{4})", NOTAS, re.M)], {a for a, _ in INS}
        self.assertEqual([hex(d) for d in donde if d not in hay], [])
        self.assertEqual([hex(d) for d, n in collections.Counter(donde).items() if n > 1], [])

    def test_ni_un_byte_sin_explicar(self):
        dueno = bytearray(0x4000)
        for k, a, b in json.loads(lee("work", "f16falcon.trace.json"))["blocks"]:
            if k == "c":
                dueno[a - 0x8000:b - 0x8000] = b"\x01" * (b - a)
        for a, b in DATOS:
            self.assertFalse(any(dueno[a - 0x8000:b - 0x8000]), hex(a))
            dueno[a - 0x8000:b - 0x8000] = b"\x02" * (b - a)
        self.assertEqual(dueno.count(0), 0)

    def test_los_niveles(self):
        self.assertEqual(list(ROM[0x3A31:0x3A3B]), [2, 3, 4, 4, 4, 4, 4, 6, 6, 6])
        self.assertEqual(list(ROM[0x3A3B:0x3A45]), [2, 2, 3, 4, 5, 3, 4, 6, 7, 8])

    def test_el_seno_y_el_arcotangente(self):
        import math
        for k in range(64):
            self.assertLessEqual(abs(ROM[0x3759 + k] - 255 * math.sin(k * math.pi / 128)), 2.5, k)
        self.assertGreaterEqual(sum(ROM[0x3822:0x3842]), 250)

    def test_los_veinte_bytes_del_cable(self):
        w = lambda a: ROM[a] | ROM[a + 1] << 8   # noqa: E731
        self.assertEqual((w(0x3E47), w(0x3E6F)), (0xD62C, 0xD62B))

    def test_la_dedicatoria(self):
        self.assertEqual(ROM[0x3269:0x3272], b"\0I\0\x81\0AK\0\0")


if __name__ == "__main__":
    unittest.main()

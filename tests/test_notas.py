import os
import sys
import unittest

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "app"))
import notas  # noqa: E402


class TesteNotas(unittest.TestCase):
    def test_media(self):
        self.assertAlmostEqual(notas.media([8, 6, 10]), 8.0)

    def test_media_lista_vazia(self):
        self.assertEqual(notas.media([]), 0.0)

    def test_aprovado(self):
        self.assertEqual(notas.situacao(7.5, 90), "Aprovado")

    def test_reprovado(self):
        self.assertEqual(notas.situacao(5.0, 90), "Reprovado")

    def test_reprovado_por_falta(self):
        self.assertEqual(notas.situacao(9.0, 60), "Reprovado por falta")


if __name__ == "__main__":
    unittest.main()

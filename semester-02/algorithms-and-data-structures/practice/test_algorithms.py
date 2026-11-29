"""Deterministic regression tests for the ten additional algorithms."""
import math
import random
import unittest

from optimization_methods import (
    uniform_search, interval_halving, newton_raphson, powell, midpoint, secant,
)
from graph_algorithms import kruskal, prim, floyd_warshall
from rabin_karp import rabin_karp


class OptimizationTests(unittest.TestCase):
    def test_uniform(self):
        self.assertAlmostEqual(uniform_search(lambda x: (x-2)**2, -4, 6), 2)
        self.assertEqual(uniform_search(lambda x: x, 0, 1), 0)

    def test_interval_halving(self):
        self.assertAlmostEqual(interval_halving(lambda x: (x-1.23)**2, -4, 6), 1.23, places=6)

    def test_newton(self):
        self.assertAlmostEqual(newton_raphson(lambda x: 2*(x-3), lambda x: 2, -4), 3)
        with self.assertRaises(ZeroDivisionError):
            newton_raphson(lambda x: 1, lambda x: 0, 0)

    def test_powell(self):
        for target in (-3.99, -2.7, 0, 1.23, 5.99):
            with self.subTest(target=target):
                self.assertAlmostEqual(powell(lambda x: (x-target)**4+(x-target)**2, -4, 6),
                                       target, places=6)
        self.assertAlmostEqual(powell(lambda x: x, 0, 2), 0, places=6)
        self.assertAlmostEqual(powell(lambda x: -x, 0, 2), 2, places=6)

    def test_midpoint(self):
        self.assertAlmostEqual(midpoint(lambda x: 2*(x-1.23), -4, 6), 1.23, places=6)
        with self.assertRaises(ValueError):
            midpoint(lambda x: 1, 0, 2)

    def test_secant(self):
        self.assertAlmostEqual(secant(lambda x: 2*(x-3), -4, 7), 3)
        with self.assertRaises(ZeroDivisionError):
            secant(lambda x: 1, 0, 1)

    def test_invalid_bracket(self):
        for method in (uniform_search, interval_halving, powell, midpoint):
            with self.subTest(method=method.__name__), self.assertRaises(ValueError):
                method(lambda x: x*x, 2, 1)


class GraphTests(unittest.TestCase):
    def test_kruskal(self):
        edges = [(0, 1, 4), (0, 2, 2), (1, 2, 1), (1, 3, 5), (2, 3, 8)]
        chosen, total = kruskal(4, edges)
        self.assertEqual((len(chosen), total), (3, 8))

    def test_prim(self):
        edges = [(0, 1, 4), (0, 2, 2), (1, 2, 1), (1, 3, 5), (2, 3, 8)]
        chosen, total = prim(4, edges)
        self.assertEqual((len(chosen), total), (3, 8))

    def test_forest_and_random_agreement(self):
        edges = [(0, 1, -3), (0, 1, 4), (2, 3, 8), (2, 2, -10)]
        for method in (prim, kruskal):
            self.assertEqual(method(5, edges)[1], 5)
            self.assertEqual(len(method(5, edges)[0]), 2)
        rng = random.Random(42)
        for _ in range(30):
            edges = [(u, v, rng.randint(-10, 20)) for u in range(10)
                     for v in range(u + 1, 10) if rng.random() < .4]
            self.assertEqual(prim(10, edges)[1], kruskal(10, edges)[1])

    def test_floyd_warshall(self):
        dist = floyd_warshall(4, [(0, 1, 4), (0, 1, 3), (1, 2, -2), (0, 2, 8)])
        self.assertEqual(dist[0], [0, 3, 1, math.inf])
        self.assertEqual(dist[2][0], math.inf)
        with self.assertRaises(ValueError):
            floyd_warshall(2, [(0, 1, -2), (1, 0, 1)])

    def test_invalid_vertex(self):
        for method in (kruskal, prim, floyd_warshall):
            with self.assertRaises(ValueError):
                method(2, [(0, 2, 1)])


class StringTests(unittest.TestCase):
    def test_rabin_karp(self):
        self.assertEqual(rabin_karp("aaaaa", "aa"), [0, 1, 2, 3])
        self.assertEqual(rabin_karp("abc", ""), [0, 1, 2, 3])
        self.assertEqual(rabin_karp("a", "long"), [])
        self.assertEqual(rabin_karp("тест тест", "тест"), [0, 5])

    def test_hash_collisions(self):
        self.assertEqual(rabin_karp("abcabc", "bc", base=2, modulus=2), [1, 4])
        rng = random.Random(42)
        for _ in range(50):
            text = "".join(rng.choices("abc", k=30))
            pattern = "".join(rng.choices("abc", k=3))
            self.assertEqual(rabin_karp(text, pattern, modulus=3),
                             [i for i in range(len(text)) if text.startswith(pattern, i)])


if __name__ == "__main__":
    unittest.main()

"""One-dimensional minimization: six independent numerical methods.

Bracket-based methods assume a continuous unimodal objective; derivative
methods seek a stationary point (a minimum for a strictly convex objective).
"""
import math


def _check_interval(a, b, tol):
    if not (math.isfinite(a) and math.isfinite(b) and a < b and tol > 0
            and math.isfinite(tol)):
        raise ValueError("require finite a < b and positive tolerance")


def _value(f, x):
    y = f(x)
    if not math.isfinite(y):
        raise ValueError("non-finite function value")
    return y


def uniform_search(f, a, b, points=1001):
    """Return the best point in an equally spaced grid (including endpoints)."""
    _check_interval(a, b, 1)
    if not isinstance(points, int) or points < 2:
        raise ValueError("at least two grid points required")
    return min((a + (b - a) * i / (points - 1) for i in range(points)),
               key=lambda x: _value(f, x))


def interval_halving(f, a, b, tol=1e-8, max_iter=1000):
    """Compare the midpoint with quarter points; halve a unimodal bracket."""
    _check_interval(a, b, tol)
    for _ in range(max_iter):
        if b - a <= tol:
            return (a + b) / 2
        m = (a + b) / 2
        l, r = (a + m) / 2, (m + b) / 2
        fl, fm, fr = (_value(f, x) for x in (l, m, r))
        if fl < fm:
            b = m
        elif fr < fm:
            a = m
        else:
            a, b = l, r
    raise RuntimeError("interval halving did not converge")


def newton_raphson(df, ddf, x0, tol=1e-8, max_iter=100):
    """Newton's iteration on f'=0, requiring first and second derivatives."""
    if not math.isfinite(x0) or not math.isfinite(tol) or tol <= 0:
        raise ValueError("invalid initial point or tolerance")
    x = x0
    for _ in range(max_iter):
        g = _value(df, x)
        if abs(g) <= tol:
            return x
        curvature = _value(ddf, x)
        if curvature == 0:
            raise ZeroDivisionError("zero second derivative")
        x_next = x - g / curvature
        if not math.isfinite(x_next) or x_next == x:
            raise RuntimeError("Newton iteration stagnated or diverged")
        x = x_next
    raise RuntimeError("Newton iteration did not converge")


def powell(f, a, b, tol=1e-8, max_iter=1000):
    """Safeguarded successive quadratic interpolation (1-D Powell method).

    Use three points and the vertex of their interpolating parabola. When
    the vertex is unusable, bisect the wider side. Retain the best point
    and its adjacent bracket. For a boundary minimum return that endpoint.
    """
    _check_interval(a, b, tol)
    x = (a + b) / 2
    fa, fx, fb = (_value(f, t) for t in (a, x, b))
    for _ in range(max_iter):
        if b - a <= tol:
            return min((a, x, b), key=lambda t: _value(f, t))
        # The initial midpoint may not bracket the minimizer; move through
        # the better half until it does (or the bracket is sufficiently small).
        if fa < fx or fb < fx:
            if fa <= fb:
                b, fb = x, fx
            else:
                a, fa = x, fx
            x = (a + b) / 2
            fx = _value(f, x)
            continue
        left, right = x - a, x - b
        denominator = 2 * (left * (fx - fb) - right * (fx - fa))
        candidate = (x - (left * left * (fx - fb) - right * right * (fx - fa))
                     / denominator) if denominator else x
        # Guarantee meaningful bracket progress even near the exact vertex.
        margin = (b - a) * 0.05
        if (not math.isfinite(candidate) or candidate <= a + margin
                or candidate >= b - margin or abs(candidate - x) < margin):
            candidate = (a + x) / 2 if x - a >= b - x else (x + b) / 2
        fc = _value(f, candidate)
        if candidate < x:
            if fc < fx:
                b, fb, x, fx = x, fx, candidate, fc
            else:
                a, fa = candidate, fc
        else:
            if fc < fx:
                a, fa, x, fx = x, fx, candidate, fc
            else:
                b, fb = candidate, fc
    raise RuntimeError("quadratic interpolation did not converge")


def midpoint(df, a, b, tol=1e-8, max_iter=1000):
    """Bisection of a sign-changing first derivative (negative to positive)."""
    _check_interval(a, b, tol)
    ga, gb = _value(df, a), _value(df, b)
    if ga == 0:
        return a
    if gb == 0:
        return b
    if not ga < 0 < gb:
        raise ValueError("derivative must change from negative to positive")
    for _ in range(max_iter):
        x = (a + b) / 2
        gx = _value(df, x)
        if gx == 0 or b - a <= tol:
            return x
        if gx < 0:
            a = x
        else:
            b = x
    raise RuntimeError("midpoint method did not converge")


def secant(df, x0, x1, tol=1e-8, max_iter=100):
    """Secant iteration on f'=0 without a second derivative."""
    if not all(math.isfinite(x) for x in (x0, x1, tol)) or tol <= 0 or x0 == x1:
        raise ValueError("invalid initial points or tolerance")
    g0, g1 = _value(df, x0), _value(df, x1)
    for _ in range(max_iter):
        if abs(g0) <= tol:
            return x0
        if abs(g1) <= tol:
            return x1
        if g0 == g1:
            raise ZeroDivisionError("equal derivative values")
        x2 = x1 - g1 * (x1 - x0) / (g1 - g0)
        if not math.isfinite(x2) or x2 == x1:
            raise RuntimeError("secant iteration stagnated or diverged")
        x0, x1, g0, g1 = x1, x2, g1, _value(df, x2)
    raise RuntimeError("secant method did not converge")


if __name__ == "__main__":
    def f(x): return (x - 1.75)**4 + (x - 1.75)**2 + 3
    def df(x): return 4 * (x - 1.75)**3 + 2 * (x - 1.75)
    def ddf(x): return 12 * (x - 1.75)**2 + 2

    results = {
        "Uniform search": uniform_search(f, -2, 5),
        "Interval halving": interval_halving(f, -2, 5),
        "Newton-Raphson": newton_raphson(df, ddf, 0),
        "Powell": powell(f, -2, 5),
        "Midpoint": midpoint(df, -2, 5),
        "Secant": secant(df, 0, 3),
    }
    for name, x in results.items():
        print(f"{name:18s} x={x:.8f} f(x)={f(x):.8f}")

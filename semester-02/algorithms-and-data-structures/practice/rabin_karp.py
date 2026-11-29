"""Rabin-Karp substring search with a rolling polynomial hash."""


def rabin_karp(text, pattern, base=257, modulus=1_000_000_007):
    """Return all matching start indices, including overlapping matches.

    Verify equal-hash candidates directly to avoid collision false positives.
    The empty pattern matches every boundary, including the end of the text.
    """
    if base < 2 or modulus < 2:
        raise ValueError("base and modulus must be >= 2")
    n, m = len(text), len(pattern)
    if m == 0:
        return list(range(n + 1))
    if m > n:
        return []
    high = pow(base, m - 1, modulus)
    ph = th = 0
    for i in range(m):
        ph = (ph * base + ord(pattern[i])) % modulus
        th = (th * base + ord(text[i])) % modulus
    matches = []
    for i in range(n - m + 1):
        if ph == th and text[i:i + m] == pattern:
            matches.append(i)
        if i < n - m:
            th = ((th - ord(text[i]) * high) * base + ord(text[i + m])) % modulus
    return matches


if __name__ == "__main__":
    print(rabin_karp("abracadabra", "abra"))

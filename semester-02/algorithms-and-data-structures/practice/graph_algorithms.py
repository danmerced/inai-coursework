"""Kruskal, Prim and Floyd-Warshall on vertices numbered 0 through n-1."""
import heapq
import math


def _edges(n, edges):
    if not isinstance(n, int) or n < 0:
        raise ValueError("n must be a non-negative integer")
    result = list(edges)
    for u, v, w in result:
        if not all(isinstance(i, int) and 0 <= i < n for i in (u, v)):
            raise ValueError("vertex outside graph")
        if not math.isfinite(w):
            raise ValueError("edge weight must be finite")
    return result


def kruskal(n, edges):
    """Minimum spanning forest of an undirected graph; return (edges, weight)."""
    edges = _edges(n, edges)
    parent = list(range(n))
    size = [1] * n

    def find(x):
        while x != parent[x]:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    chosen = []
    total = 0
    for u, v, w in sorted(edges, key=lambda edge: edge[2]):
        a, b = find(u), find(v)
        if a == b:
            continue
        if size[a] < size[b]:
            a, b = b, a
        parent[b] = a
        size[a] += size[b]
        chosen.append((u, v, w))
        total += w
    return chosen, total


def prim(n, edges):
    """Minimum spanning forest using a heap (one tree per component)."""
    edges = _edges(n, edges)
    adj = [[] for _ in range(n)]
    for u, v, w in edges:
        adj[u].append((w, u, v))
        adj[v].append((w, v, u))
    visited = set()
    chosen = []
    total = 0
    for start in range(n):
        if start in visited:
            continue
        visited.add(start)
        heap = adj[start].copy()
        heapq.heapify(heap)
        while heap:
            w, u, v = heapq.heappop(heap)
            if v in visited:
                continue
            visited.add(v)
            chosen.append((u, v, w))
            total += w
            for edge in adj[v]:
                if edge[2] not in visited:
                    heapq.heappush(heap, edge)
    return chosen, total


def floyd_warshall(n, edges):
    """All-pairs shortest distances in a directed graph; inf if unreachable.

    Parallel edges use the minimum weight. Negative edges are allowed;
    negative cycles raise ValueError.
    """
    edges = _edges(n, edges)
    dist = [[math.inf] * n for _ in range(n)]
    for v in range(n):
        dist[v][v] = 0
    for u, v, w in edges:
        dist[u][v] = min(dist[u][v], w)
    for k in range(n):
        for i in range(n):
            if dist[i][k] == math.inf:
                continue
            for j in range(n):
                if dist[k][j] != math.inf:
                    dist[i][j] = min(dist[i][j], dist[i][k] + dist[k][j])
    if any(dist[i][i] < 0 for i in range(n)):
        raise ValueError("graph contains a negative cycle")
    return dist


if __name__ == "__main__":
    edges = [(0, 1, 4), (0, 2, 2), (1, 2, 1), (1, 3, 5), (2, 3, 8)]
    for algorithm in (kruskal, prim):
        print(algorithm.__name__, algorithm(4, edges))
    for row in floyd_warshall(4, edges):
        print(row)

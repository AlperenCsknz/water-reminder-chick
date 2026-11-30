"""32x32 pixel civciv üretici. Kullanım: python3 tools/chick.py <asset klasörü>"""
import sys, json, os
from PIL import Image

O, Y, S, H = (59, 42, 26), (255, 210, 63), (240, 165, 0), (255, 241, 168)
B, P, E, W, C = (255, 140, 26), (255, 143, 163), (43, 29, 18), (255, 255, 255), (79, 195, 247)
N = 32


def base():
    g = [[None] * N for _ in range(N)]
    cx, cy, rx, ry = 15.5, 18, 11, 10
    for y in range(N):
        for x in range(N):
            d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            if d <= 1:
                g[y][x] = Y
                if d > 0.55 and y > cy + 2:
                    g[y][x] = S
                if (x - 9) ** 2 + (y - 11) ** 2 <= 2:
                    g[y][x] = H
    # dış çizgi
    for y in range(N):
        for x in range(N):
            if g[y][x] is None and any(
                0 <= x + dx < N and 0 <= y + dy < N and g[y + dy][x + dx] not in (None, O)
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                g[y][x] = O
    # tepe tüyü
    for x, y in ((15, 7), (16, 6), (17, 5), (14, 6), (13, 5)):
        g[y][x] = O
    # kanat
    for x, y in ((21, 19), (22, 20), (22, 21), (21, 22), (20, 22)):
        g[y][x] = O
    for x, y in ((21, 20), (21, 21), (20, 21), (20, 20)):
        g[y][x] = S
    # gaga
    for x, y in ((14, 17), (15, 17), (16, 17), (17, 17), (15, 18), (16, 18)):
        g[y][x] = B
    # ayaklar
    for x in (11, 12, 13, 18, 19, 20):
        g[29][x] = B
    return g


def put(g, pts, c):
    for x, y in pts:
        if 0 <= x < N and 0 <= y < N:
            g[y][x] = c


def eyes_open(g):
    put(g, [(x, y) for x in (11, 12) for y in (13, 14, 15)] + [(x, y) for x in (19, 20) for y in (13, 14, 15)], E)
    put(g, [(11, 13), (19, 13)], W)


def cheeks(g):
    put(g, [(8, 17), (9, 17), (22, 17), (23, 17)], P)


def idle():
    g = base(); eyes_open(g); cheeks(g); return g


def thirsty():
    g = base()
    put(g, [(11, 15), (12, 15), (19, 15), (20, 15)], E)          # yarı kapalı göz
    put(g, [(10, 13), (11, 13), (20, 13), (21, 13)], O)          # üzgün kaş
    put(g, [(15, 19), (16, 19), (15, 20), (16, 20)], P)                               # dil
    put(g, [(27, 8), (26, 9), (27, 9), (28, 9), (26, 10), (27, 10), (28, 10), (27, 11)], C)  # ter damlası
    return g


def happy():
    g = base(); cheeks(g)
    put(g, [(10, 15), (11, 14), (12, 14), (13, 15), (18, 15), (19, 14), (20, 14), (21, 15)], E)  # ^ ^
    put(g, [(3, 6), (2, 7), (3, 7), (4, 7), (3, 8), (28, 9), (27, 10), (28, 10), (29, 10), (28, 11)], C)  # pırıltı
    return g


def sleep():
    g = base()
    put(g, [(10, 15), (11, 16), (12, 16), (13, 15), (18, 15), (19, 16), (20, 16), (21, 15)], E)  # kapalı göz
    cheeks(g)
    put(g, [(24, 6), (25, 6), (26, 6), (25, 7), (24, 8), (25, 8), (26, 8),
            (27, 2), (28, 2), (29, 2), (30, 2), (29, 3), (28, 4), (27, 5), (28, 5), (29, 5), (30, 5)], C)        # Zz
    return g


def save(g, path):
    im = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    for y in range(N):
        for x in range(N):
            if g[y][x]:
                im.putpixel((x, y), g[y][x] + (255,))
    im.save(path)
    return im


if __name__ == "__main__":
    root = sys.argv[1]
    os.makedirs(root, exist_ok=True)
    with open(os.path.join(root, "Contents.json"), "w") as f:
        json.dump({"info": {"author": "xcode", "version": 1}}, f)
    sheet = Image.new("RGBA", (N * 4, N), (230, 240, 250, 255))
    for i, (name, fn) in enumerate(
            [("idle", idle), ("thirsty", thirsty), ("happy", happy), ("sleep", sleep)]):
        d = os.path.join(root, f"chick-{name}.imageset")
        os.makedirs(d, exist_ok=True)
        im = save(fn(), os.path.join(d, f"chick-{name}.png"))
        with open(os.path.join(d, "Contents.json"), "w") as f:
            json.dump({"images": [{"idiom": "universal", "filename": f"chick-{name}.png"}],
                       "info": {"author": "xcode", "version": 1},
                       "properties": {"preserves-vector-representation": False}}, f)
        sheet.alpha_composite(im, (i * N, 0))
    sheet.resize((N * 4 * 8, N * 8), Image.NEAREST).save("/tmp/chick-preview.png")

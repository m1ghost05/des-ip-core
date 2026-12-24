"""Draw report figures from des_wave.vcd. Run from the repo root."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

SIG = ["clk", "rst_n", "start", "mode", "done", "rnd", "l", "r", "data_out"]
ids, data, scope, t = {}, {s: [] for s in SIG}, [], 0
for line in open("des_wave.vcd"):
    p = line.split()
    if not p:
        continue
    if p[0] == "$scope":
        scope.append(p[2])
    elif p[0] == "$upscope":
        scope.pop()
    elif p[0] == "$var" and p[4] in SIG and scope[-1] == ("dut" if p[4] in ("rnd", "l", "r") else "tb_des_wave"):
        ids.setdefault(p[3], []).append(p[4])
    elif p[0][0] == "#":
        t = int(p[0][1:]) / 1000  # ps -> ns
    elif p[0][0] == "b" and len(p) == 2:
        for s in ids.get(p[1], []):
            data[s].append((t, None if set(p[0][1:]) & set("xz") else int(p[0][1:], 2)))
    elif p[0][0] in "01xz":
        for s in ids.get(p[0][1:], []):
            data[s].append((t, None if p[0][0] in "xz" else int(p[0][0])))
end = t

def draw(name, t0, t1, title):
    fig, ax = plt.subplots(figsize=(16, 8))
    for i, s in enumerate(SIG):
        y = len(SIG) - i - 1
        ch = data[s] + [(end, None)]
        segs = [(max(a, t0), min(b, t1), v) for (a, v), (b, _) in zip(ch, ch[1:]) if b > t0 and a < t1]
        if s in ("clk", "rst_n", "start", "mode", "done"):
            ax.step([x for a, b, v in segs for x in (a, b)],
                    [y + 0.6 * (v or 0) for a, b, v in segs for x in (a, b)], color="green", lw=1)
        else:
            for a, b, v in segs:
                ax.add_patch(plt.Rectangle((a, y), b - a, 0.6, fill=False, ec="navy", lw=0.8))
                txt = "x" if v is None else (str(v) if s == "rnd" else f"{v:0{16 if s == 'data_out' else 8}X}")
                if s != "data_out" or b - a > 25:
                    ax.text((a + b) / 2, y + 0.3, txt, ha="center", va="center", fontsize=7,
                            rotation=90 if s in ("l", "r") and t1 - t0 > 200 else 0)
    ax.set_yticks([len(SIG) - i - 0.7 for i in range(len(SIG))], SIG)
    ax.set_xlim(t0, t1); ax.set_ylim(-0.2, len(SIG)); ax.set_xlabel("time (ns)"); ax.set_title(title)
    fig.tight_layout(); fig.savefig(f"docs/img/{name}.png", dpi=150); plt.close(fig)

starts = [a for a, v in data["start"] if v == 1]
draw("wave_encrypt", starts[0] - 10, starts[0] + 200, "DES encryption: key 133457799BBCDFF1, plaintext 0123456789ABCDEF")
draw("wave_decrypt", starts[1] - 10, starts[1] + 200, "DES decryption: ciphertext 85E813540F0AB405")

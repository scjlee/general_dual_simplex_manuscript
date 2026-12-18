"""Generate the Option A2 Panels 2A and 2B visual review prototype.

Outputs (in figure/fig2/):
    figure2_AB_draft.svg
    fig2_AB_data.json
    package_commit.txt

Design follows the 2026-12-18 committee-revised Option A2 layout
(artifact/20261218_figure2_option_a2_layout.md), dropping the sum(V~) = 1
requirement (arbitrary positive grand total T = sum_{ij} V~_{ij} > 0).

All synthetic values are illustrative. Panels A and B use:
- Panel A: Fig. 1A Okabe-Ito matrix palette (teal/yellow data tiles, orange W,
  blue H), 2 physical rows (Row 1: Uniform miniature | parent positive scaling |
  Observed/Expression V~ = V* miniature; Row 2: normalized feature & sample
  convex-combination lanes joined by D_r V_ss = V~ = V_fs D_c).
- Panel B: Exact synthetic nonnegative rank-3 factorization (m = 360, n = 240,
  arbitrary positive total T != 1) verifying Z = D_r^{-1/2} V~ D_c^{-1/2},
  sigma_1 = 1, constant first coordinate 1/sqrt(T), Omega M X = Phi V~ Psi^T =
  Sigma_3, conditional recovery M_{tt} = sqrt(T) (X^{-1})_{1,t}, and
  nonnegative realizability (X X^T >= 0, Omega^T Omega >= 0) to machine
  precision.

Run from the repository root:
    python3 -B figure/fig2/make_fig2_AB_draft.py
"""
import json
import math
import random
import re
import subprocess
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
PACKAGE = Path("../general_dual_simplex")

PT = 25.4 / 72.0
T5, T51, T52, T54, T56, T58, T6, T62, T65, T68, T72, T8 = (
    p * PT for p in (5.0, 5.1, 5.2, 5.4, 5.6, 5.8, 6.0, 6.2, 6.5, 6.8, 7.2, 8.0)
)
THIN = 0.40 * PT
LINE = 0.48 * PT
ARROW_W = 0.55 * PT
FONT = "font-family:'Liberation Sans',Arial,sans-serif"

# Colours matching Fig. 1A (schematic.py) and prior Fig. 2 sheets
SIGNAL_STOPS = ["#56B4E9", "#009E73", "#E69F00"]
W_COLOUR = "#D55E00"
H_COLOUR = "#0072B2"
M_COLOUR = "#CC79A7"

BOX_FILL = "#f4f5f7"
BOX_LIGHT = "#f8f9fa"
BOX_STROKE = "#595959"
BOX_LIGHT_STROKE = "#b8bcc2"
ARROW = "#262626"
GREY = "#4d4d4d"
MUTED = "#555555"
AXIS_GREY = "#8c8c8c"
AXIS_TEXT = "#666666"

FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY = "#e69f00", "#d98f00", 0.14
SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY = "#56b4e9", "#3b9ed4", 0.16
FEATURE_TEXT, SAMPLE_TEXT = "#9a6300", "#1b6ca8"
BAR_ROW_FILL, BAR_COL_FILL = "#c98b49", "#5c9bc7"

TILDE = "\u0303"
WIDTH = 180.0
HEIGHT = 128.0


# ---------------------------------------------------------------- Colour helpers
def blend(low, high, t):
    t = max(0.0, min(1.0, t))
    channels = [(int(low[i:i + 2], 16), int(high[i:i + 2], 16)) for i in (1, 3, 5)]
    return "#" + "".join(f"{round(x + (y - x) * t):02x}" for x, y in channels)


def gradient(stops, t):
    t = max(0.0, min(1.0, t))
    pos = t * (len(stops) - 1)
    seg = min(int(pos), len(stops) - 2)
    return blend(stops[seg], stops[seg + 1], pos - seg)


def signal_colours(mat):
    vals = [x for row in mat for x in row]
    lo, hi = math.log(min(vals)), math.log(max(vals))
    span = max(hi - lo, 1e-12)
    return [[gradient(SIGNAL_STOPS, (math.log(x) - lo) / span) for x in row] for row in mat]


def mono_colours(mat, base_colour):
    vals = sorted(x for row in mat for x in row)
    stops = [blend("#ffffff", base_colour, 0.14), base_colour]
    denom = max(len(vals) - 1, 1)
    return [[gradient(stops, vals.index(x) / denom) for x in row] for row in mat]


def strip_colours(vec, base_colour=None, vmin=None, vmax=None):
    lo = min(vec) if vmin is None else vmin
    hi = max(vec) if vmax is None else vmax
    span = max(hi - lo, 1e-12)
    if base_colour is None:
        return [gradient(SIGNAL_STOPS, (x - lo) / span) for x in vec]
    stops = [blend("#ffffff", base_colour, 0.15), base_colour]
    return [gradient(stops, (x - lo) / span) for x in vec]


# ---------------------------------------------------------------- Pure-Python LA (k = 3)
def matmul(A, B):
    m, k, n = len(A), len(B), len(B[0])
    Bt = [[B[r][c] for r in range(k)] for c in range(n)]
    return [[sum(a * b for a, b in zip(row, col)) for col in Bt] for row in A]


def transpose(A):
    return [[A[r][c] for r in range(len(A))] for c in range(len(A[0]))]


def inv_3x3(A):
    a, b, c = A[0]
    d, e, f = A[1]
    g, h, i = A[2]
    det = a * (e * i - f * h) - b * (d * i - f * g) + c * (d * h - e * g)
    return [
        [(e * i - f * h) / det, (c * h - b * i) / det, (b * f - c * e) / det],
        [(f * g - d * i) / det, (a * i - c * g) / det, (c * d - a * f) / det],
        [(d * h - e * g) / det, (b * g - a * h) / det, (a * e - b * d) / det],
    ]


def thin_qr(A):
    m, k = len(A), len(A[0])
    Q_cols = [[A[i][j] for i in range(m)] for j in range(k)]
    R = [[0.0] * k for _ in range(k)]
    for j in range(k):
        v = Q_cols[j][:]
        for _ in range(2):
            for i in range(j):
                dot = sum(Q_cols[i][row] * v[row] for row in range(m))
                R[i][j] += dot
                v = [v[row] - dot * Q_cols[i][row] for row in range(m)]
        norm = math.sqrt(sum(val * val for val in v))
        R[j][j] = norm
        Q_cols[j] = [val / norm for val in v]
    return [[Q_cols[j][i] for j in range(k)] for i in range(m)], R


def sym_jacobi_3x3(A):
    M = [row[:] for row in A]
    V = [[1.0 if i == j else 0.0 for j in range(3)] for i in range(3)]
    for _ in range(60):
        if abs(M[0][1]) + abs(M[0][2]) + abs(M[1][2]) < 1e-16:
            break
        for p, q in ((0, 1), (0, 2), (1, 2)):
            if abs(M[p][q]) < 1e-17:
                continue
            tau = (M[q][q] - M[p][p]) / (2.0 * M[p][q])
            t = math.copysign(1.0 / (abs(tau) + math.sqrt(1.0 + tau * tau)), tau)
            c = 1.0 / math.sqrt(1.0 + t * t)
            s_val = t * c
            app, aqq, apq = M[p][p], M[q][q], M[p][q]
            M[p][p] = app - t * apq
            M[q][q] = aqq + t * apq
            M[p][q] = M[q][p] = 0.0
            for r in range(3):
                if r != p and r != q:
                    arp, arq = M[r][p], M[r][q]
                    M[r][p] = M[p][r] = c * arp - s_val * arq
                    M[r][q] = M[q][r] = s_val * arp + c * arq
            for r in range(3):
                vrp, vrq = V[r][p], V[r][q]
                V[r][p] = c * vrp - s_val * vrq
                V[r][q] = s_val * vrp + c * vrq
    eigs = [M[i][i] for i in range(3)]
    order = sorted(range(3), key=lambda idx: eigs[idx], reverse=True)
    return [eigs[i] for i in order], [[V[r][i] for i in order] for r in range(3)]


def svd_3x3(C):
    eigs, V = sym_jacobi_3x3(matmul(transpose(C), C))
    sig = [math.sqrt(max(val, 0.0)) for val in eigs]
    CV = matmul(C, V)
    U = [[CV[r][c] / sig[c] for c in range(3)] for r in range(3)]
    return U, sig, V


# ---------------------------------------------------------------- Synthetic rank-3 model (T != 1)
def build_synthetic_model(seed=20261215):
    """Exact nonnegative rank-3 factorization V* = W H and arbitrary positive
    scaling V~ = D_a V* D_b = W~ M H~ WITHOUT enforcing sum(V~) = 1.
    """
    rng = random.Random(seed)
    m, n = 360, 240

    W = []
    arm_counts = [115, 72, 93]
    arm_peaks = [(0.95, 0.025, 0.025), (0.03, 0.94, 0.03), (0.025, 0.025, 0.95)]
    arm_beta = [(2.2, 1.15), (1.75, 1.35), (2.15, 1.25)]
    center_mix = (0.38, 0.27, 0.35)
    for comp, count in enumerate(arm_counts):
        ba, bb = arm_beta[comp]
        for idx in range(count):
            if idx == 0:
                p = [1.0 if c == comp else 0.0 for c in range(3)]
            else:
                u = rng.betavariate(ba, bb)
                base = [(1.0 - u) * center_mix[c] + u * arm_peaks[comp][c] for c in range(3)]
                jitter = [max(0.002, b + rng.gauss(0.0, 0.032 * (1.0 - 0.72 * u))) for b in base]
                tot = sum(jitter)
                p = [v / tot for v in jitter]
            scale = rng.uniform(0.35, 2.10) * (1.26 if comp == 0 else (0.78 if comp == 1 else 1.04))
            W.append([scale * v for v in p])

    for _ in range(m - sum(arm_counts)):
        g = [rng.gammavariate(2.5, 1.0), rng.gammavariate(1.9, 1.0), rng.gammavariate(2.3, 1.0)]
        tot = sum(g)
        scale = rng.uniform(0.45, 1.75)
        W.append([scale * v / tot for v in g])

    H_cols = []
    alphas = (0.68, 0.48, 0.62)
    for j in range(n):
        if j < 3:
            col = [1.0 if c == j else 0.0 for c in range(3)]
        else:
            g = [rng.gammavariate(alphas[c], 1.0) for c in range(3)]
            g[0] *= 1.30
            g[1] *= 0.76
            g[2] *= 0.96
            tot = sum(g)
            col = [v / tot for v in g]
        sample_scale = rng.uniform(0.45, 2.05)
        H_cols.append([sample_scale * v for v in col])
    H = [[H_cols[j][c] for j in range(n)] for c in range(3)]

    # Arbitrary positive row and column scaling factors (NO sum(V~) = 1 constraint!)
    a = [rng.uniform(0.65, 1.55) for _ in range(m)]
    b = [rng.uniform(0.70, 1.45) for _ in range(n)]

    DaW = [[a[i] * W[i][c] for c in range(3)] for i in range(m)]
    HDb = [[H[c][j] * b[j] for j in range(n)] for c in range(3)]
    w_sum = [sum(DaW[i][c] for i in range(m)) for c in range(3)]
    h_sum = [sum(HDb[c][j] for j in range(n)) for c in range(3)]
    mu = [w_sum[c] * h_sum[c] for c in range(3)]  # diag(M): component totals summing to T
    T = sum(mu)
    inv_sqrt_T = 1.0 / math.sqrt(T)

    W_tilde = [[DaW[i][c] / w_sum[c] for c in range(3)] for i in range(m)]
    H_tilde = [[HDb[c][j] / h_sum[c] for j in range(n)] for c in range(3)]

    r = [sum(W_tilde[i][t] * mu[t] for t in range(3)) for i in range(m)]
    c_marg = [sum(mu[t] * H_tilde[t][j] for t in range(3)) for j in range(n)]

    B_ss = [[mu[t] * W_tilde[i][t] / r[i] for t in range(3)] for i in range(m)]
    B_fs = [[mu[t] * H_tilde[t][j] / c_marg[j] for j in range(n)] for t in range(3)]

    # Exact rank-3 SVD of Z = D_r^{-1/2} V~ D_c^{-1/2} = U0 V0^T
    U0 = [[W_tilde[i][t] * mu[t] / math.sqrt(r[i]) for t in range(3)] for i in range(m)]
    V0 = [[H_tilde[t][j] / math.sqrt(c_marg[j]) for t in range(3)] for j in range(n)]
    Qu, Ru = thin_qr(U0)
    Qv, Rv = thin_qr(V0)
    Uc, sig, Vc = svd_3x3(matmul(Ru, transpose(Rv)))

    S_k = transpose(matmul(Qu, Uc))  # 3 x m (unit-norm rows)
    R_k = transpose(matmul(Qv, Vc))  # 3 x n (unit-norm rows)

    if sum(S_k[0][i] * math.sqrt(r[i]) for i in range(m)) < 0:
        S_k[0] = [-v for v in S_k[0]]
        R_k[0] = [-v for v in R_k[0]]

    # Projection matrices Phi = S_{1..k,*} D_r^{-1/2}, Psi = R_{1..k,*} D_c^{-1/2}
    Phi = [[S_k[t][i] / math.sqrt(r[i]) for i in range(m)] for t in range(3)]
    Psi = [[R_k[t][j] / math.sqrt(c_marg[j]) for j in range(n)] for t in range(3)]

    # Orient axes 2 and 3 consistently so corner 1 sits right (+dim2), corner 3 above corner 2
    X_tmp = matmul(H_tilde, transpose(Psi))
    sign2 = 1.0 if X_tmp[0][1] >= 0 else -1.0
    sign3 = 1.0 if X_tmp[2][2] >= X_tmp[1][2] else -1.0
    for dim, sgn in ((1, sign2), (2, sign3)):
        if sgn < 0:
            S_k[dim] = [-v for v in S_k[dim]]
            R_k[dim] = [-v for v in R_k[dim]]
            Phi[dim] = [-v for v in Phi[dim]]
            Psi[dim] = [-v for v in Psi[dim]]

    Omega = matmul(Phi, W_tilde)
    X = matmul(H_tilde, transpose(Psi))

    V_tilde = [[sum(W_tilde[i][t] * mu[t] * H_tilde[t][j] for t in range(3))
                for j in range(n)] for i in range(m)]
    Z = [[V_tilde[i][j] / math.sqrt(r[i] * c_marg[j]) for j in range(n)] for i in range(m)]
    Z_rec = [[sum(S_k[t][i] * sig[t] * R_k[t][j] for t in range(3))
              for j in range(n)] for i in range(m)]
    max_z_err = max(abs(Z[i][j] - Z_rec[i][j]) for i in range(m) for j in range(n))

    V_ss = [[V_tilde[i][j] / r[i] for j in range(n)] for i in range(m)]
    V_fs = [[V_tilde[i][j] / c_marg[j] for j in range(n)] for i in range(m)]
    F_proj = matmul(V_ss, transpose(Psi))
    S_proj = matmul(Phi, V_fs)
    F_bary_proj = matmul(B_ss, X)
    S_bary_proj = matmul(Omega, B_fs)
    max_f_proj_err = max(abs(F_proj[i][t] - F_bary_proj[i][t]) for i in range(m) for t in range(3))
    max_s_proj_err = max(abs(S_proj[t][j] - S_bary_proj[t][j]) for t in range(3) for j in range(n))

    M_mat = [[mu[t] if t == u else 0.0 for u in range(3)] for t in range(3)]
    Sigma_mat = [[sig[t] if t == u else 0.0 for u in range(3)] for t in range(3)]
    OMX = matmul(Omega, matmul(M_mat, X))
    PhiVPsi = matmul(Phi, matmul(V_tilde, transpose(Psi)))
    max_link_err = max(abs(OMX[t][u] - Sigma_mat[t][u]) for t in range(3) for u in range(3))
    max_proj_link_err = max(abs(PhiVPsi[t][u] - Sigma_mat[t][u]) for t in range(3) for u in range(3))

    # Verify conditional recovery under arbitrary T: M_{tt} = sqrt(T) (X^{-1})_{1,t}, Omega = Sigma X^{-1} M^{-1}
    X_inv = inv_3x3(X)
    mu_rec = [math.sqrt(T) * X_inv[0][t] for t in range(3)]
    max_mu_rec_err = max(abs(mu_rec[t] - mu[t]) for t in range(3))
    Sigma_Xinv = matmul(Sigma_mat, X_inv)
    Omega_rec = [[Sigma_Xinv[r_idx][c_idx] / mu_rec[c_idx] for c_idx in range(3)] for r_idx in range(3)]
    max_omega_rec_err = max(abs(Omega_rec[r_idx][c_idx] - Omega[r_idx][c_idx])
                            for r_idx in range(3) for c_idx in range(3))

    XXt = matmul(X, transpose(X))
    OmTOm = matmul(transpose(Omega), Omega)

    return {
        "seed": seed,
        "m": m,
        "n": n,
        "T": T,
        "inv_sqrt_T": inv_sqrt_T,
        "mu": mu,
        "sigma": sig,
        "X": X,
        "Omega": Omega,
        "F_proj": F_proj,
        "S_proj_cols": transpose(S_proj),
        "invariants": {
            "T_grand_total": T,
            "inv_sqrt_T": inv_sqrt_T,
            "sum_r": sum(r),
            "sum_c": sum(c_marg),
            "sum_M": sum(mu),
            "r_range": [min(r), max(r)],
            "c_range": [min(c_marg), max(c_marg)],
            "max_Z_svd_err": max_z_err,
            "max_F_proj_err": max_f_proj_err,
            "max_S_proj_err": max_s_proj_err,
            "max_OMX_Sigma_err": max_link_err,
            "max_PhiVPsi_Sigma_err": max_proj_link_err,
            "max_Phi1_const_err": max(abs(v - inv_sqrt_T) for v in Phi[0]),
            "max_Psi1_const_err": max(abs(v - inv_sqrt_T) for v in Psi[0]),
            "max_X_col1_const_err": max(abs(X[t][0] - inv_sqrt_T) for t in range(3)),
            "max_Omega_row1_const_err": max(abs(Omega[0][t] - inv_sqrt_T) for t in range(3)),
            "max_cond_M_rec_err": max_mu_rec_err,
            "max_cond_Omega_rec_err": max_omega_rec_err,
            "min_XXt": min(XXt[t][u] for t in range(3) for u in range(3)),
            "min_OmegaT_Omega": min(OmTOm[t][u] for t in range(3) for u in range(3)),
        },
    }


# ---------------------------------------------------------------- SVG primitives
def rect(id_, x, y, w, h, fill="none", stroke="none", width=LINE, rx=0, extra=""):
    corner = f' rx="{rx:.2f}"' if rx else ""
    return (f'<rect id="{id_}" x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}"{corner} '
            f'style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>')


def path(id_, d, stroke="#1a1a1a", width=LINE, fill="none", extra=""):
    return f'<path id="{id_}" d="{d}" style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>'


def circle(id_, cx, cy, r, fill="none", stroke="none", width=LINE, extra=""):
    return (f'<circle id="{id_}" cx="{cx:.3f}" cy="{cy:.3f}" r="{r:.3f}" '
            f'style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>')


def arrowhead(id_, x, y, dx, dy, colour=ARROW, size=1.0):
    norm = math.hypot(dx, dy)
    ux, uy = dx / norm, dy / norm
    bx, by = x - ux * size, y - uy * size
    px, py = -uy * size * 0.46, ux * size * 0.46
    d = f"M {x:.3f},{y:.3f} L {bx + px:.3f},{by + py:.3f} L {bx - px:.3f},{by - py:.3f} Z"
    return f'<path id="{id_}" d="{d}" style="fill:{colour};stroke:none"/>'


def arrow(id_, points, colour=ARROW, width=ARROW_W, size=1.0):
    (x1, y1), (x2, y2) = points[-2], points[-1]
    norm = math.hypot(x2 - x1, y2 - y1)
    trimmed = points[:-1] + [(x2 - (x2 - x1) / norm * size * 0.78,
                              y2 - (y2 - y1) / norm * size * 0.78)]
    d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in trimmed)
    return group(id_, [path(f"{id_}_line", d, colour, width),
                       arrowhead(f"{id_}_head", x2, y2, x2 - x1, y2 - y1, colour, size)])


def group(id_, items):
    return f'<g id="{id_}">\n' + "\n".join(items) + "\n</g>"


def layer(id_, label, items):
    return f'<g id="{id_}" inkscape:groupmode="layer" inkscape:label="{label}">\n' + "\n".join(items) + "\n</g>"


def parse(markup):
    """Markup: _{..} sub, ^{..} sup, ** bold toggle, ~~ muted toggle."""
    runs, bold, muted, i, buf = [], False, False, 0, ""
    while i < len(markup):
        if markup.startswith("**", i):
            runs.append((buf, "", bold, muted))
            buf, bold, i = "", not bold, i + 2
        elif markup.startswith("~~", i):
            runs.append((buf, "", bold, muted))
            buf, muted, i = "", not muted, i + 2
        elif markup[i] in "_^" and markup.startswith("{", i + 1):
            close = markup.index("}", i)
            runs.append((buf, "", bold, muted))
            runs.append((markup[i + 2:close], "sub" if markup[i] == "_" else "sup", bold, muted))
            buf, i = "", close + 1
        else:
            buf += markup[i]
            i += 1
    runs.append((buf, "", bold, muted))
    return [r for r in runs if r[0]]


def text(id_, x, y, markup, size=T58, anchor="middle", bold=False, colour="#1a1a1a", italic=False):
    spans = []
    for idx, (content, kind, run_bold, run_muted) in enumerate(parse(markup), 1):
        style = f"font-weight:{'bold' if (run_bold ^ bold) else 'normal'}"
        if italic:
            style += ";font-style:italic"
        if run_muted:
            style += f";fill:{MUTED}"
        if kind:
            style += f";font-size:{max(T5, 0.78 * size):.4f}px;baseline-shift:{'sub' if kind == 'sub' else 'super'}"
        spans.append(f'<tspan id="{id_}_r{idx}" style="{style}">{escape(content)}</tspan>')
    return (f'<text id="{id_}" x="{x:.3f}" y="{y:.3f}" xml:space="preserve" '
            f'style="{FONT};font-size:{size:.4f}px;text-anchor:{anchor};fill:{colour}">'
            + "".join(spans) + "</text>")


def middle(y_centre, size):
    return y_centre + 0.35 * size


def tile_grid(id_, colours, x, y, cw, ch=None, frame_w=LINE):
    ch = cw if ch is None else ch
    cells = [rect(f"{id_}_r{i}_c{j}", x + (j - 1) * cw, y + (i - 1) * ch,
                  cw, ch, fill, "#ffffff", THIN)
             for i, row in enumerate(colours, 1) for j, fill in enumerate(row, 1)]
    frame = rect(f"{id_}_frame", x, y, len(colours[0]) * cw, len(colours) * ch,
                 "none", "#262626", frame_w)
    return group(id_, [group(f"{id_}_cells", cells), frame])


# ---------------------------------------------------------------- Illustrative Panel A matrices
def build_panel_a_matrices():
    rng = random.Random(20261109)
    m, k, n = 5, 3, 4
    W = [[rng.gammavariate(7 if j == i % 3 else 1.4, 1) for j in range(k)] for i in range(m)]
    H_cols = []
    for _ in range(n):
        d = [rng.gammavariate(0.85, 1) for _ in range(k)]
        s = sum(d)
        H_cols.append([v / s for v in d])
    H = [[H_cols[j][c] for j in range(n)] for c in range(k)]
    V = matmul(W, H)

    # Uniform Sinkhorn on tiny 5x4 illustrative matrix (arbitrary total T = 20)
    a_u, b_u = [1.0] * m, [1.0] * n
    r_u = [4.0] * m
    c_u = [5.0] * n
    for _ in range(80):
        a_u = [r_u[i] / sum(V[i][j] * b_u[j] for j in range(n)) for i in range(m)]
        b_u = [c_u[j] / sum(V[i][j] * a_u[i] for i in range(m)) for j in range(n)]
    V_unif = [[a_u[i] * V[i][j] * b_u[j] for j in range(n)] for i in range(m)]

    # Convex-combination illustrative vectors (unit-sum 4-cell profiles)
    h_bases = [
        [0.62, 0.22, 0.10, 0.06],
        [0.12, 0.58, 0.21, 0.09],
        [0.08, 0.14, 0.26, 0.52],
    ]
    alpha_shares = [0.55, 0.30, 0.15]
    row_mix = [sum(alpha_shares[t] * h_bases[t][j] for t in range(4 if False else 3)) for j in range(4)]

    w_bases = [
        [0.58, 0.24, 0.11, 0.07],
        [0.10, 0.55, 0.25, 0.10],
        [0.08, 0.13, 0.28, 0.51],
    ]
    beta_shares = [0.50, 0.35, 0.15]
    col_mix = [sum(beta_shares[t] * w_bases[t][i] for t in range(3)) for i in range(4)]

    return {
        "W": W, "H": H, "V": V, "V_unif": V_unif,
        "h_bases": h_bases, "alpha_shares": alpha_shares, "row_mix": row_mix,
        "w_bases": w_bases, "beta_shares": beta_shares, "col_mix": col_mix,
    }


# ---------------------------------------------------------------- Panel A builder (strictly 2 rows)
def build_panel_a(a_data):
    items = [
        text("panel_label_A", 2.0, 5.2, "A", T8, "start", bold=True, colour="#000000"),
        text("panel_title_A", 6.8, 5.2,
             "Positive scaling preserves the two-simplex structure ~~(noiseless rank-k)~~",
             T72, "start", bold=True, colour="#1a1a1a"),
    ]

    # ---------- ROW 1: y = 8.2 .. 34.0 (height 25.8 mm) ----------
    r1_y, r1_h = 8.2, 25.8

    # 1a) Left box: Uniform totals (x = 2.0 .. 52.5, w = 50.5)
    lx, lw = 2.0, 50.5
    items += [
        rect("A_unif_box", lx, r1_y, lw, r1_h, BOX_LIGHT, BOX_LIGHT_STROKE, LINE, rx=1.0),
        text("A_unif_hdr", lx + lw / 2, r1_y + 3.6,
             "**Uniform totals** ~~(Fig. 1; Sinkhorn)~~", T56),
    ]
    # Uniform miniature V~ + flat bars (x = 9.5 .. 16.5, y = 16.6 .. 25.35)
    ucell = 1.72
    ux, uy = lx + 7.6, r1_y + 8.6
    items.append(tile_grid("A_unif_mat", signal_colours(a_data["V_unif"]), ux, uy, ucell))
    # Flat top column bars (4 equal bars)
    bar_gap = 0.25
    for j in range(4):
        bx = ux + j * ucell + bar_gap / 2
        items.append(rect(f"A_unif_cbar_{j + 1}", bx, uy - 3.0, ucell - bar_gap, 2.4,
                          BAR_COL_FILL, "none", 0))
    # Flat left row bars (5 equal bars)
    for i in range(5):
        by = uy + i * ucell + bar_gap / 2
        items.append(rect(f"A_unif_rbar_{i + 1}", ux - 4.4, by, 3.8, ucell - bar_gap,
                          BAR_ROW_FILL, "none", 0))
    items += [
        text("A_unif_r_lbl", ux - 2.5, uy - 1.1, "**r**", T5, "middle", colour="#7a4c1d"),
        text("A_unif_c_lbl", ux + 4 * ucell + 1.5, uy - 1.1, "**c**", T5, "start", colour="#1f5d8a"),
        text("A_unif_eq1", lx + 34.4, r1_y + 10.6, "r_{i} = T/m,  c_{j} = T/n", T54, colour=MUTED),
        text("A_unif_eq2", lx + 34.4, r1_y + 15.2, "**V_{ss} = (m/n) V_{fs}**", T58, colour="#1a1a1a"),
        text("A_unif_eq3", lx + 34.4, r1_y + 18.8, "proportional views", T52, colour=MUTED, italic=True),
        text("A_unif_foot", lx + lw / 2, r1_y + 23.6,
             "special case: equal row & column totals", T51, colour=MUTED),
    ]

    # 1b) Center box: Parent scaling (x = 58.5 .. 121.5, w = 63.0)
    cx, cw = 58.5, 63.0
    cmid = cx + cw / 2
    items += [
        rect("A_parent_box", cx, r1_y, cw, r1_h, BOX_FILL, BOX_STROKE, LINE, rx=1.0),
        text("A_parent_hdr", cmid, r1_y + 3.6, "**Any positive scaling**", T6),
    ]
    # Compact Fig. 1A-style visual: W x H = V* --D_a, D_b--> V~ (strictly centered in cw=63.0)
    mcell = 1.25
    my = r1_y + 5.6
    # Total strip width: W(3.75) + 3.8 + H(5.0) + 3.8 + V*(5.0) + 10.6 + V~(5.0) = 36.95 mm
    strip_w = (3 + 4 + 4 + 4) * mcell + 3.8 + 3.8 + 10.6
    wx = cx + (cw - strip_w) / 2
    hx = wx + 3 * mcell + 3.8
    vsx = hx + 4 * mcell + 3.8
    vtx = vsx + 4 * mcell + 10.6
    mid_y = my + 2.5 * mcell
    items += [
        tile_grid("A_parent_W", mono_colours(a_data["W"], W_COLOUR), wx, my, mcell),
        text("A_parent_times", wx + 3 * mcell + 1.9, middle(mid_y, T62), "×", T62, bold=True),
        tile_grid("A_parent_H", mono_colours(a_data["H"], H_COLOUR), hx, my + mcell, mcell),
        text("A_parent_eq", hx + 4 * mcell + 1.9, middle(mid_y, T62), "=", T62, bold=True),
        tile_grid("A_parent_Vstar", signal_colours(a_data["V"]), vsx, my, mcell),
        arrow("A_parent_scale_arr", [(vsx + 4 * mcell + 1.0, mid_y), (vtx - 1.0, mid_y)], ARROW, LINE, 0.85),
        text("A_parent_scale_lbl", (vsx + 4 * mcell + vtx) / 2, mid_y - 1.3,
             "D_{a}, D_{b}", T5, colour=MUTED),
        tile_grid("A_parent_Vtilde", signal_colours(a_data["V_unif"]), vtx, my, mcell),
        text("A_parent_lbl_W", wx + 1.5 * mcell, my + 5 * mcell + 2.5, "W", T52, bold=True, colour=W_COLOUR),
        text("A_parent_lbl_H", hx + 2.0 * mcell, my + 5 * mcell + 2.5, "H", T52, bold=True, colour=H_COLOUR),
        text("A_parent_lbl_Vs", vsx + 2.0 * mcell, my + 5 * mcell + 2.5, "V^{*}", T52, bold=True),
        text("A_parent_lbl_Vt", vtx + 2.0 * mcell, my + 5 * mcell + 2.5, "Ṽ", T52, bold=True),
        text("A_parent_eq_main", cmid, r1_y + 19.3,
             f"**Ṽ = D_{{a}} V^{{*}} D_{{b}} = W{TILDE} M H{TILDE}**", T65),
        text("A_parent_note", cmid, r1_y + 23.6,
             f"**a**, **b** > 0;  W{TILDE}^{{T}}**1** = **1**,  H{TILDE}**1** = **1**;  diag M (totals, sum T)",
             T51, colour=MUTED),
    ]

    # 1c) Right box: Observed / Expression totals (x = 127.5 .. 178.0, w = 50.5)
    rx, rw = 127.5, 50.5
    items += [
        rect("A_expr_box", rx, r1_y, rw, r1_h, BOX_LIGHT, BOX_LIGHT_STROKE, LINE, rx=1.0),
        text("A_expr_hdr", rx + rw / 2, r1_y + 3.6,
             "**Observed / Expression** ~~(Ṽ = V^{*})~~", T56),
    ]
    ex, ey = rx + 8.0, r1_y + 8.6
    items.append(tile_grid("A_expr_mat", signal_colours(a_data["V"]), ex, ey, ucell))
    col_bar_h = [1.0, 2.8, 1.6, 2.3]
    row_bar_w = [4.9, 3.5, 2.3, 1.4, 0.8]
    for j, bh in enumerate(col_bar_h):
        bx = ex + j * ucell + bar_gap / 2
        items.append(rect(f"A_expr_cbar_{j + 1}", bx, ey - 0.6 - bh, ucell - bar_gap, bh,
                          BAR_COL_FILL, "none", 0))
    for i, bw in enumerate(row_bar_w):
        by = ey + i * ucell + bar_gap / 2
        items.append(rect(f"A_expr_rbar_{i + 1}", ex - 0.6 - bw, by, bw, ucell - bar_gap,
                          BAR_ROW_FILL, "none", 0))
    items += [
        text("A_expr_r_lbl", ex - 3.0, ey - 1.1, "**r**", T5, "middle", colour="#7a4c1d"),
        text("A_expr_c_lbl", ex + 4 * ucell + 1.5, ey - 1.1, "**c**", T5, "start", colour="#1f5d8a"),
        text("A_expr_eq1", rx + 34.4, r1_y + 10.6, "D_{a} = I,  D_{b} = I", T54, colour=MUTED),
        text("A_expr_eq2", rx + 34.4, r1_y + 15.2, "**unequal r, c**", T58, colour="#1a1a1a"),
        text("A_expr_eq3", rx + 34.4, r1_y + 18.8, "generally not proportional", T51, colour=MUTED, italic=True),
        text("A_expr_foot", rx + rw / 2, r1_y + 23.6,
             "illustrative unequal row & column totals", T51, colour=MUTED),
    ]

    # Outward connectors from Center parent to Uniform & Observed/Expression
    items += [
        arrow("A_parent_to_unif", [(cx - 0.4, r1_y + 12.9), (lx + lw + 0.5, r1_y + 12.9)], ARROW, LINE, 0.9),
        arrow("A_parent_to_expr", [(cx + cw + 0.4, r1_y + 12.9), (rx - 0.5, r1_y + 12.9)], ARROW, LINE, 0.9),
    ]

    # ---------- ROW 2: y = 37.5 .. 63.0 (height 25.5 mm) ----------
    r2_y, r2_h = 37.5, 25.5

    # Vertical connector from Row 1 Parent V~ down to Row 2 Center identity
    items.append(arrow("A_r1_to_r2", [(cmid, r1_y + r1_h + 0.3), (cmid, r2_y + 1.3)], ARROW, LINE, 0.85))

    # 2b) Center bridge: Shared identity D_r V_ss = V~ = V_fs D_c (x = 71.5 .. 108.5, w = 37.0)
    bx, bw = 71.5, 37.0
    by, bh = r2_y + 1.5, 22.5
    items += [
        rect("A_bridge_box", bx, by, bw, bh, BOX_FILL, BOX_STROKE, LINE, rx=0.9),
        text("A_bridge_hdr", cmid, by + 4.4, "**Shared conversion**", T56),
        text("A_bridge_eq", cmid, by + 10.0, "**D_{r} V_{ss} = Ṽ = V_{fs} D_{c}**", T62),
        text("A_bridge_n1", cmid, by + 14.8, "holds for every positive scaling", T51, colour=MUTED),
        text("A_bridge_n2", cmid, by + 19.0, "**r** = Ṽ**1**,  **c** = Ṽ^{T}**1**  (sum T)", T51, colour=MUTED),
    ]

    # 2a) Left pale orange lane: Row normalization (x = 2.0 .. 66.0, w = 64.0)
    flx, flw = 2.0, 64.0
    items += [
        rect("A_feat_lane", flx, r2_y, flw, r2_h, FEATURE_FILL, FEATURE_STROKE, LINE, rx=1.0,
             extra=";fill-opacity:0.07;stroke-opacity:0.65"),
        text("A_feat_hdr", flx + 2.4, r2_y + 3.8,
             "**Row normalization (features)**", T58, "start", colour=FEATURE_TEXT),
        text("A_feat_eq", flx + 2.4, r2_y + 7.9,
             f"**V_{{ss}} = D_{{r}}^{{−1}} Ṽ = B_{{ss}} H{TILDE}**  ~~(rows sum to 1)~~", T58, "start"),
    ]
    # Horizontal convex-combination strips (teal/yellow data row = a_i1 h~_1 + a_i2 h~_2 + a_i3 h~_3)
    all_h_vals = a_data["row_mix"] + [v for row in a_data["h_bases"] for v in row]
    h_lo, h_hi = min(all_h_vals), max(all_h_vals)
    scw, sch = 1.65, 2.25  # 4 cells -> 6.60 x 2.25 mm
    sy = r2_y + 13.0
    x_row = flx + 2.6
    items += [
        text("A_feat_mix_lbl0", x_row + 2 * scw, sy - 1.3, "row i", T5, colour="#262626"),
        tile_grid("A_feat_mix_row", [strip_colours(a_data["row_mix"], None, h_lo, h_hi)],
                  x_row, sy, scw, sch, THIN),
        text("A_feat_mix_eq", x_row + 4 * scw + 1.9, middle(sy + sch / 2, T58), "=", T58, bold=True),
    ]
    term_xs = [flx + 14.0, flx + 31.2, flx + 48.4]
    for idx, (tx, sh, vec) in enumerate(zip(term_xs, a_data["alpha_shares"], a_data["h_bases"]), 1):
        if idx > 1:
            items.append(text(f"A_feat_mix_p{idx}", tx - 1.6, middle(sy + sch / 2, T56), "+", T56, bold=True))
        items += [
            text(f"A_feat_mix_a{idx}", tx + 2.6, middle(sy + 0.35 * sch, T52), f"α_{{i{idx}}}", T52, colour=MUTED),
            text(f"A_feat_mix_v{idx}", tx + 2.6, sy + sch + 2.4, f"({sh:.2f})", T5, colour=MUTED),
            text(f"A_feat_mix_h{idx}_lbl", tx + 6.4 + 2 * scw, sy - 1.3,
                 f"**h{TILDE}_{{{idx}}}**", T51, colour=H_COLOUR),
            tile_grid(f"A_feat_mix_h{idx}", [strip_colours(vec, H_COLOUR, h_lo, h_hi)],
                      tx + 6.4, sy, scw, sch, THIN),
        ]
    items.append(text("A_feat_foot", flx + 2.4, r2_y + 23.4,
                      "α_{iℓ} = (B_{ss})_{iℓ} ≥ 0, ∑_{ℓ} α_{iℓ} = 1  (illustrative scaled shares)",
                      T5, "start", colour=MUTED))

    # 2c) Right pale blue lane: Column normalization (x = 114.0 .. 178.0, w = 64.0)
    slx, slw = 114.0, 64.0
    items += [
        rect("A_samp_lane", slx, r2_y, slw, r2_h, SAMPLE_FILL, SAMPLE_STROKE, LINE, rx=1.0,
             extra=";fill-opacity:0.08;stroke-opacity:0.65"),
        text("A_samp_hdr", slx + 2.4, r2_y + 3.8,
             "**Column normalization (samples)**", T58, "start", colour=SAMPLE_TEXT),
        text("A_samp_eq", slx + 2.4, r2_y + 7.9,
             f"**V_{{fs}} = Ṽ D_{{c}}^{{−1}} = W{TILDE} B_{{fs}}**  ~~(cols sum to 1)~~", T58, "start"),
    ]
    # Vertical convex-combination strips (teal/yellow data col = b_1j w~_1 + b_2j w~_2 + b_3j w~_3)
    all_w_vals = a_data["col_mix"] + [v for col in a_data["w_bases"] for v in col]
    w_lo, w_hi = min(all_w_vals), max(all_w_vals)
    vcw, vch = 2.35, 1.75  # 4 cells vertical -> 2.35 x 7.0 mm
    vy = r2_y + 12.1
    vx_col = slx + 8.5
    col_mix_grid = [[c] for c in strip_colours(a_data["col_mix"], None, w_lo, w_hi)]
    items += [
        text("A_samp_mix_lbl0", vx_col + vcw / 2, vy - 1.0, "col j", T5, colour="#262626"),
        tile_grid("A_samp_mix_col", col_mix_grid, vx_col, vy, vcw, vch, THIN),
        text("A_samp_mix_eq", vx_col + vcw + 2.6, middle(vy + 2 * vch, T58), "=", T58, bold=True),
    ]
    vterm_xs = [slx + 17.8, slx + 33.3, slx + 48.8]
    for idx, (tx, sh, vec) in enumerate(zip(vterm_xs, a_data["beta_shares"], a_data["w_bases"]), 1):
        if idx > 1:
            items.append(text(f"A_samp_mix_p{idx}", tx - 2.4, middle(vy + 2 * vch, T56), "+", T56, bold=True))
        w_grid = [[c] for c in strip_colours(vec, W_COLOUR, w_lo, w_hi)]
        items += [
            text(f"A_samp_mix_b{idx}", tx + 2.2, middle(vy + 1.3 * vch, T52), f"β_{{{idx}j}}", T52, colour=MUTED),
            text(f"A_samp_mix_v{idx}", tx + 2.2, middle(vy + 2.9 * vch, T5), f"({sh:.2f})", T5, colour=MUTED),
            text(f"A_samp_mix_w{idx}_lbl", tx + 6.4 + vcw / 2, vy - 1.0,
                 f"**w{TILDE}_{{{idx}}}**", T51, colour=W_COLOUR),
            tile_grid(f"A_samp_mix_w{idx}", w_grid, tx + 6.4, vy, vcw, vch, THIN),
        ]
    items.append(text("A_samp_foot", slx + 2.4, r2_y + 23.4,
                      "β_{ℓj} = (B_{fs})_{ℓj} ≥ 0, ∑_{ℓ} β_{ℓj} = 1  (scaled shares, not raw H_{·j})",
                      T5, "start", colour=MUTED))

    # Outward arrows from Center bridge to Left & Right normalization lanes
    items += [
        arrow("A_bridge_to_feat", [(bx - 0.4, by + 11.2), (flx + flw + 0.5, by + 11.2)], ARROW, LINE, 0.85),
        text("A_bridge_to_feat_lbl", (bx + flx + flw) / 2, by + 9.5, "D_{r}^{−1}", T5, colour=MUTED),
        arrow("A_bridge_to_samp", [(bx + bw + 0.4, by + 11.2), (slx - 0.5, by + 11.2)], ARROW, LINE, 0.85),
        text("A_bridge_to_samp_lbl", (bx + bw + slx) / 2, by + 9.5, "D_{c}^{−1}", T5, colour=MUTED),
    ]

    return layer("layer_panelA", "Panel A", items)


# ---------------------------------------------------------------- Panel B builder
def simplex_plane_card(prefix, x0, y0, w, h, title, subtitle, fill, stroke, opacity,
                       title_colour, axis_char, vertex_char, verts_2d, pts_2d,
                       cx, cy, scale, vertex_offsets, obs_label, corner_label):
    vertices = [(cx + scale * u, cy - scale * v) for u, v in verts_2d]
    tri_d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z"

    # Plot window inside the card (comfortable right margin for axis_x_lbl)
    px0, px1 = x0 + 2.6, x0 + w - 6.0
    py0, py1 = y0 + 11.2, y0 + h - 5.2

    axes_group = group(f"{prefix}_axes", [
        arrow(f"{prefix}_axis_x", [(px0, cy), (px1 + 1.4, cy)], AXIS_GREY, THIN, 0.82),
        arrow(f"{prefix}_axis_y", [(cx, py1), (cx, py0 - 1.2)], AXIS_GREY, THIN, 0.82),
        text(f"{prefix}_axis_x_lbl", px1 + 1.9, middle(cy, T52), f"{axis_char}_{{2}}", T52,
             "start", colour=AXIS_TEXT),
        text(f"{prefix}_axis_y_lbl", cx - 1.3, py0 + 0.8, f"{axis_char}_{{3}}", T52,
             "end", colour=AXIS_TEXT),
    ])

    dots = group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{cx + scale * u:.3f}" cy="{cy - scale * v:.3f}" '
        f'r="0.17" style="fill:{GREY};stroke:none"/>'
        for i, (u, v) in enumerate(pts_2d, 1)
    ])

    v_bold = (vertex_char == "ω")
    corners = []
    for i, ((vx, vy), (dx, dy, anchor)) in enumerate(zip(vertices, vertex_offsets), 1):
        corners.append(circle(f"{prefix}_corner_marker_{i}", vx, vy, 0.78,
                              "#ffffff", "#1a1a1a", ARROW_W))
        corners.append(text(f"{prefix}_corner_lbl_{i}", vx + dx, vy + dy,
                            f"{vertex_char}_{{{i}}}", T58, anchor, bold=v_bold, colour="#1a1a1a"))

    leg_y = y0 + h - 2.3
    return group(f"{prefix}_card", [
        rect(f"{prefix}_frame", x0, y0, w, h, fill, stroke, LINE, rx=1.0,
             extra=";fill-opacity:0.065;stroke-opacity:0.65"),
        text(f"{prefix}_title", x0 + w / 2, y0 + 3.8, f"**{title}**", T58, colour=title_colour),
        text(f"{prefix}_subtitle", x0 + w / 2, y0 + 7.2, subtitle, T51, colour=MUTED),
        axes_group,
        path(f"{prefix}_tri_fill", tri_d, "none", LINE, fill, f";fill-opacity:{opacity}"),
        dots,
        path(f"{prefix}_tri_outline", tri_d, "#1a1a1a", LINE, "none",
             extra=";stroke-dasharray:1.05,0.60"),
        group(f"{prefix}_corners", corners),
        # Matched SVG circle markers in micro-legend
        circle(f"{prefix}_leg_dot", x0 + 3.0, leg_y, 0.45, GREY, "none", 0),
        text(f"{prefix}_leg_obs", x0 + 4.2, middle(leg_y, T5), obs_label, T5, "start", colour=MUTED),
        circle(f"{prefix}_leg_open", x0 + 21.8, leg_y, 0.62, "#ffffff", "#1a1a1a", LINE),
        text(f"{prefix}_leg_corner", x0 + 23.2, middle(leg_y, T5), corner_label, T5, "start", colour=MUTED),
    ])


def build_panel_b(model):
    items = [
        text("panel_label_B", 2.0, 68.0, "B", T8, "start", bold=True, colour="#000000"),
        text("panel_title_B", 6.8, 68.0,
             "One marginal-weighted SVD gives paired simplex planes and links unknown corners",
             T72, "start", bold=True, colour="#1a1a1a"),
    ]

    # Center boxes: x = 55.5 .. 124.5 (w = 69.0 mm)
    cx, cw = 55.5, 69.0
    cmid = cx + cw / 2

    # Top-center SVD box: y = 71.2 .. 100.4 (h = 29.2 mm)
    svd_y, svd_h = 71.2, 29.2
    items += [
        rect("B_svd_box", cx, svd_y, cw, svd_h, BOX_FILL, BOX_STROKE, LINE, rx=0.9),
        text("B_svd_l1", cmid, svd_y + 3.8,
             "**Marginal-weighted SVD** ~~(CA SVD of Ṽ, first dim retained)~~", T56),
        text("B_svd_l2", cmid, svd_y + 8.3,
             "**Z = D_{r}^{−1/2} Ṽ D_{c}^{−1/2} = S^{T} Σ R**", T65),
        text("B_svd_l3", cmid, svd_y + 12.2,
             "Z_{ij} = √((V_{ss})_{ij} (V_{fs})_{ij});   Z √**c** = √**r**,  Z^{T} √**r** = √**c**  ⇒  σ_{1} = 1",
             T52, colour=MUTED),
        text("B_svd_l4", cmid, svd_y + 16.0,
             "chosen unit pair:  S_{1,*} = (√**r**)^{T}/√T,   R_{1,*} = (√**c**)^{T}/√T",
             T52, colour=MUTED),
        text("B_svd_l5", cmid, svd_y + 20.8,
             "**Φ = S_{1..k,*} D_{r}^{−1/2},    Ψ = R_{1..k,*} D_{c}^{−1/2}**", T6),
        text("B_svd_l6", cmid, svd_y + 25.3,
             "Φ_{1,*} = Ψ_{1,*} = (1/√T) **1**^{T}  ~~(constant 1st coord; = 1 if T = 1)~~",
             T52, colour="#262626"),
    ]

    # Bottom-center Link box: y = 103.6 .. 121.6 (h = 18.0 mm)
    lnk_y, lnk_h = 103.6, 18.0
    items += [
        rect("B_link_box", cx, lnk_y, cw, lnk_h, BOX_FILL, BOX_STROKE, LINE, rx=0.9),
        text("B_link_l1", cmid, lnk_y + 3.7, "**Linked unknown vertices**", T58),
        text("B_link_l2", cmid, lnk_y + 8.3, "**Ω M X = Φ Ṽ Ψ^{T} = Σ_{k}**", T68),
        text("B_link_l3", cmid, lnk_y + 12.2,
             "X_{*,1} = (1/√T) **1**,   Ω_{1,*} = (1/√T) **1**^{T}   (Σ_{k}: top-k singular values)",
             T51, colour=MUTED),
        text("B_link_l4", cmid, lnk_y + 16.0,
             "In these coordinates, either valid vertex set determines the other",
             T52, colour="#1a1a1a", italic=True),
    ]

    # Left & Right 2D simplex plane cards: w = 42.5, h = 47.0 (y = 74.6 .. 121.6)
    card_y, card_h, card_w = 74.6, 47.0, 42.5
    lx0, rx0 = 2.0, WIDTH - 2.0 - card_w

    # Scale coordinates isotropically across both clouds (independent of T because both scale by 1/sqrt(T))
    f_verts = [(row[1], row[2]) for row in model["X"]]
    s_verts = [(model["Omega"][1][c], model["Omega"][2][c]) for c in range(3)]
    f_pts = [(row[1], row[2]) for row in model["F_proj"]]
    s_pts = [(row[1], row[2]) for row in model["S_proj_cols"]]

    all_u = [u for u, _ in f_verts + s_verts]
    all_v = [v for _, v in f_verts + s_verts]
    scale = min(24.5 / (max(all_u) - min(all_u)), 21.0 / (max(all_v) - min(all_v)))

    def card_origin(x0, verts):
        us = [u for u, _ in verts]
        vs = [v for _, v in verts]
        cx_p = x0 + 0.47 * card_w - scale * 0.5 * (min(us) + max(us))
        cy_p = card_y + 11.2 + 0.52 * (card_h - 16.4) + scale * 0.5 * (min(vs) + max(vs))
        return cx_p, cy_p

    cx_f, cy_f = card_origin(lx0, f_verts)
    cx_s, cy_s = card_origin(rx0, s_verts)

    f_offsets = [(1.6, -1.0, "start"), (-1.5, 2.5, "end"), (-1.5, -1.2, "end")]
    s_offsets = [(1.6, -1.0, "start"), (-1.5, 2.5, "end"), (-1.5, -1.2, "end")]

    items += [
        simplex_plane_card(
            "B_feat", lx0, card_y, card_w, card_h,
            "Feature simplex plane", f"data: V_{{ss}} Ψ^{{T}};   unknown: X = H{TILDE} Ψ^{{T}}",
            FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY, FEATURE_TEXT,
            "ψ", "x", f_verts, f_pts, cx_f, cy_f, scale, f_offsets,
            "observed features", "unknown corners (X)",
        ),
        simplex_plane_card(
            "B_samp", rx0, card_y, card_w, card_h,
            "Sample simplex plane", f"data: Φ V_{{fs}};   unknown: Ω = Φ W{TILDE}",
            SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY, SAMPLE_TEXT,
            "φ", "ω", s_verts, s_pts, cx_s, cy_s, scale, s_offsets,
            "observed samples", "unknown corners (Ω)",
        ),
    ]

    # Directed projection arrows: SVD -> Feature plane (Psi) and SVD -> Sample plane (Phi)
    proj_y = 87.6
    items += [
        arrow("B_svd_to_feat", [(cx - 0.4, proj_y), (lx0 + card_w + 0.5, proj_y)], ARROW, ARROW_W, 0.95),
        text("B_svd_to_feat_t1", (cx + lx0 + card_w) / 2, proj_y - 1.6, "**Ψ**", T58),
        text("B_svd_to_feat_t2", (cx + lx0 + card_w) / 2, proj_y + 3.0, "axes 2..k", T5, colour=MUTED),
        arrow("B_svd_to_samp", [(cx + cw + 0.4, proj_y), (rx0 - 0.5, proj_y)], ARROW, ARROW_W, 0.95),
        text("B_svd_to_samp_t1", (cx + cw + rx0) / 2, proj_y - 1.6, "**Φ**", T58),
        text("B_svd_to_samp_t2", (cx + cw + rx0) / 2, proj_y + 3.0, "axes 2..k", T5, colour=MUTED),
    ]

    # UNDIRECTED coupling connectors (no arrowheads!) between Link box and X / Omega
    coup_y = 112.4
    items += [
        path("B_couple_feat_line", f"M {lx0 + card_w + 0.4:.3f},{coup_y:.3f} L {cx - 0.4:.3f},{coup_y:.3f}",
             ARROW, ARROW_W),
        circle("B_couple_feat_l", lx0 + card_w + 0.6, coup_y, 0.55, "#ffffff", ARROW, LINE),
        circle("B_couple_feat_r", cx - 0.6, coup_y, 0.55, "#ffffff", ARROW, LINE),
        text("B_couple_feat_t1", (cx + lx0 + card_w) / 2, coup_y - 1.6, "couples", T5, colour=MUTED),
        text("B_couple_feat_t2", (cx + lx0 + card_w) / 2, coup_y + 3.2, "**X**", T56),

        path("B_couple_samp_line", f"M {cx + cw + 0.4:.3f},{coup_y:.3f} L {rx0 - 0.4:.3f},{coup_y:.3f}",
             ARROW, ARROW_W),
        circle("B_couple_samp_l", cx + cw + 0.6, coup_y, 0.55, "#ffffff", ARROW, LINE),
        circle("B_couple_samp_r", rx0 - 0.6, coup_y, 0.55, "#ffffff", ARROW, LINE),
        text("B_couple_samp_t1", (cx + cw + rx0) / 2, coup_y - 1.6, "couples", T5, colour=MUTED),
        text("B_couple_samp_t2", (cx + cw + rx0) / 2, coup_y + 3.2, "**Ω**", T56),
    ]

    # Bottom key line
    items.append(
        text("B_bottom_key", WIDTH / 2, 125.8,
             "**Key:**  V_{ss} = row-normalized features (sample space);   "
             "V_{fs} = column-normalized samples (feature space);   "
             "T = ∑_{ij} Ṽ_{ij} > 0 (arbitrary positive total).",
             T51, colour=MUTED)
    )

    return layer("layer_panelB", "Panel B", items)


def write_package_commit(path):
    def pgit(*args):
        return subprocess.run(["git", "-C", str(PACKAGE), *args], capture_output=True, text=True).stdout

    version = re.search(r"^Version: (.+)$", (PACKAGE / "DESCRIPTION").read_text(), re.M)[1]
    path.write_text(
        "Panels 2A and 2B use illustrative synthetic data (pure Python; no package code run).\n"
        f"commit {pgit('rev-parse', 'HEAD')}version {version}\n"
        f"git status --porcelain R src:\n{pgit('status', '--porcelain', 'R', 'src')}"
    )


def main():
    out_svg = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "figure2_AB_draft.svg"
    model = build_synthetic_model()
    a_data = build_panel_a_matrices()

    layers = [build_panel_a(a_data), build_panel_b(model)]
    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="figure2_AB_draft" version="1.1" width="{WIDTH}mm" height="{HEIGHT}mm" viewBox="0 0 {WIDTH} {HEIGHT}"
   sodipodi:docname="{out_svg.name}"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg" xmlns:svg="http://www.w3.org/2000/svg">
<title id="figure2_AB_draft_title">Figure 2 Option A2 draft (Panels A and B)</title>
<sodipodi:namedview id="figure2_AB_draft_namedview" inkscape:document-units="mm" pagecolor="#ffffff"
   inkscape:pageopacity="1" inkscape:current-layer="layer_panelA"/>
<rect id="canvas_bg" x="0" y="0" width="{WIDTH}" height="{HEIGHT}" style="fill:#ffffff;stroke:none"/>
{chr(10).join(layers)}
</svg>
"""
    out_svg.write_text(svg)

    summary = {
        "seed": model["seed"],
        "m": model["m"],
        "n": model["n"],
        "mu": model["mu"],
        "sigma": model["sigma"],
        "invariants": model["invariants"],
    }
    (HERE / "fig2_AB_data.json").write_text(json.dumps(summary, indent=2) + "\n")
    write_package_commit(HERE / "package_commit.txt")

    inv = model["invariants"]
    print(f"Wrote {out_svg} ({WIDTH} x {HEIGHT} mm)")
    print(f"Synthetic noiseless rank-3 model (m={model['m']}, n={model['n']}, seed={model['seed']}):")
    print(f"  Grand total T = {inv['T_grand_total']:.6f} (NOT forced to 1); 1/sqrt(T) = {inv['inv_sqrt_T']:.8f}")
    print(f"  diag(M) = {[round(x, 4) for x in model['mu']]} (sum = {inv['sum_M']:.6f})")
    print(f"  sigma   = {[round(x, 6) for x in model['sigma']]}")
    print(f"  max |Z - S_3^T Sigma_3 R_3|     = {inv['max_Z_svd_err']:.3e}")
    print(f"  max |Omega M X - Sigma_3|       = {inv['max_OMX_Sigma_err']:.3e}")
    print(f"  max |Phi V~ Psi^T - Sigma_3|    = {inv['max_PhiVPsi_Sigma_err']:.3e}")
    print(f"  max |Phi_1 - 1/sqrt(T)|         = {inv['max_Phi1_const_err']:.3e}")
    print(f"  max |Psi_1 - 1/sqrt(T)|         = {inv['max_Psi1_const_err']:.3e}")
    print(f"  max |X_{'{*,1}'} - 1/sqrt(T)|       = {inv['max_X_col1_const_err']:.3e}")
    print(f"  max |Omega_{'{1,*}'} - 1/sqrt(T)|   = {inv['max_Omega_row1_const_err']:.3e}")
    print(f"  max |cond M_rec - M|            = {inv['max_cond_M_rec_err']:.3e}")
    print(f"  max |cond Omega_rec - Omega|    = {inv['max_cond_Omega_rec_err']:.3e}")
    print(f"  min(X X^T) = {inv['min_XXt']:.6e} >= 0;  min(Omega^T Omega) = {inv['min_OmegaT_Omega']:.6e} >= 0")


if __name__ == "__main__":
    main()

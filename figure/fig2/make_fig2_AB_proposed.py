"""Generate proposed Figure 2 (Panels A and B, new bottom-up narrative, no _k subscripts).

Outputs (in figure/fig2/):
    figure2_AB_proposed.svg
    fig2_AB_proposed_data.json

Follows the 2026-12-19 committee-reconciled narrative and layout (Claude Opus 5.5 +
Codex GPT-6.3-Astra,
artifact/handoff/20261219-1511_committee_fig2_new_narrative_arc_response.md)
and user choices:
  1. New bottom-up narrative: Panel A contrasts Uniform sums (proportional V_ss, V_fs)
     vs. Original sums (generally nonproportional V_ss, V_fs) with paired row- and
     column-normalized matrix tiles (each scaled to its own maximum so proportional
     views appear identical), bridging via the shared normalization identity and
     entrywise geometric mean Z_ij = sqrt((V_ss)_ij (V_fs)_ij) = V~_ij / sqrt(r_i c_j).
  2. Panel B preserves the user's hand-edited flat 2D simplex planes and stacked
     double-bordered theorem boxes with NO _k subscripts (compact rank-k SVD factors
     S, Sigma, R to be stated in caption) and adds a thin scaling strip showing
     V* = W H -> V~ = D_a V* D_b = W~ M H~ for any positive scaling (a, b > 0).
  3. No unit-total constraint in artwork; all text strictly within NRJ 5-7 pt
     (Liberation Sans / Arial), RGB, house line weights 0.4-0.6 pt.

Run from the repository root:
    python3 -B figure/fig2/make_fig2_AB_proposed.py
"""
import json
import math
import random
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent

PT = 25.4 / 72.0
# Strict NRJ 5-7 pt typography scale (no element below 5.0 pt or above 7.0 pt)
T50, T51, T52, T53, T54, T55, T56, T58, T60, T62, T64, T66, T68, T70 = (
    p * PT for p in (5.0, 5.1, 5.2, 5.3, 5.4, 5.5, 5.6, 5.8, 6.0, 6.2, 6.4, 6.6, 6.8, 7.0)
)
THIN = 0.40 * PT
LINE = 0.48 * PT
ARROW_W = 0.56 * PT
FONT = "font-family:'Liberation Sans',Arial,'DejaVu Sans',sans-serif"

# Colours matching Fig. 1A (Okabe-Ito palette)
SIGNAL_STOPS = ["#56B4E9", "#009E73", "#E69F00"]

BOX_FILL = "#f4f5f7"
BOX_LIGHT = "#f8f9fa"
THEOREM_FILL = "#f7f8fa"
BOX_STROKE = "#595959"
BOX_INNER_STROKE = "#9aa0a6"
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
HEIGHT = 110.0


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


def norm_colours_relmax(mat):
    """Linear scaling relative to each matrix's own maximum (0 -> 1).

    Applied consistently across all Panel A tile matrices so any two proportional
    matrices (such as V~, V_ss, and V_fs under uniform sums) render identically.
    """
    mx = max(x for row in mat for x in row)
    return [[gradient(SIGNAL_STOPS, x / mx) for x in row] for row in mat]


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


# ---------------------------------------------------------------- Panel A illustrative matrices
def build_panel_a_matrices():
    """Small illustrative noiseless nonnegative rank-3 matrix V* = W H (5 x 4)
    with genuinely unequal row and column sums, plus its uniform-sum Sinkhorn
    scaling V_unif, row-normalized V_ss, column-normalized V_fs, and geometric
    mean Z = D_r^{-1/2} V~ D_c^{-1/2}.
    """
    rng = random.Random(20261109)
    m, k, n = 5, 3, 4
    row_scales = [3.6, 2.3, 1.5, 0.95, 0.55]
    W = [[row_scales[i] * rng.gammavariate(6 if j == i % 3 else 1.2, 1) for j in range(k)]
         for i in range(m)]
    col_scales = [0.65, 1.95, 1.05, 1.55]
    H_cols = []
    for j in range(n):
        d = [rng.gammavariate(0.85, 1) for _ in range(k)]
        s = sum(d)
        H_cols.append([col_scales[j] * v / s for v in d])
    H = [[H_cols[j][c] for j in range(n)] for c in range(k)]
    V = matmul(W, H)

    # Uniform sums (arbitrary grand total T = 20: row sums = 4, col sums = 5)
    a_u, b_u = [1.0] * m, [1.0] * n
    r_u, c_u = [4.0] * m, [5.0] * n
    for _ in range(200):
        a_u = [r_u[i] / sum(V[i][j] * b_u[j] for j in range(n)) for i in range(m)]
        b_u = [c_u[j] / sum(V[i][j] * a_u[i] for i in range(m)) for j in range(n)]
    V_unif = [[a_u[i] * V[i][j] * b_u[j] for j in range(n)] for i in range(m)]

    def decompose(M):
        rs = [sum(row) for row in M]
        cs = [sum(M[i][j] for i in range(m)) for j in range(n)]
        Vss = [[M[i][j] / rs[i] for j in range(n)] for i in range(m)]
        Vfs = [[M[i][j] / cs[j] for j in range(n)] for i in range(m)]
        Z_mat = [[M[i][j] / math.sqrt(rs[i] * cs[j]) for j in range(n)] for i in range(m)]
        Z_gm = [[math.sqrt(Vss[i][j] * Vfs[i][j]) for j in range(n)] for i in range(m)]
        max_gm_err = max(abs(Z_mat[i][j] - Z_gm[i][j]) for i in range(m) for j in range(n))
        return rs, cs, Vss, Vfs, Z_mat, max_gm_err

    ru, cu, Vss_u, Vfs_u, Z_u, gm_err_u = decompose(V_unif)
    rv, cv, Vss_v, Vfs_v, Z_v, gm_err_v = decompose(V)

    mx_ss_u = max(x for r in Vss_u for x in r)
    mx_fs_u = max(x for r in Vfs_u for x in r)
    mx_ss_v = max(x for r in Vss_v for x in r)
    mx_fs_v = max(x for r in Vfs_v for x in r)

    unif_prop_err = max(abs(Vss_u[i][j] - (m / n) * Vfs_u[i][j]) for i in range(m) for j in range(n))
    unif_relmax_err = max(abs(Vss_u[i][j] / mx_ss_u - Vfs_u[i][j] / mx_fs_u)
                          for i in range(m) for j in range(n))
    orig_relmax_diff = max(abs(Vss_v[i][j] / mx_ss_v - Vfs_v[i][j] / mx_fs_v)
                           for i in range(m) for j in range(n))

    return {
        "m": m,
        "n": n,
        "V": V,
        "V_unif": V_unif,
        "V_r": rv,
        "V_c": cv,
        "V_unif_r": ru,
        "V_unif_c": cu,
        "Vss_unif": Vss_u,
        "Vfs_unif": Vfs_u,
        "Vss_orig": Vss_v,
        "Vfs_orig": Vfs_v,
        "checks": {
            "unif_max_prop_err": unif_prop_err,
            "unif_max_relmax_diff": unif_relmax_err,
            "orig_max_relmax_diff": orig_relmax_diff,
            "unif_max_geom_mean_err": gm_err_u,
            "orig_max_geom_mean_err": gm_err_v,
            "unif_row_sums": [round(x, 6) for x in ru],
            "unif_col_sums": [round(x, 6) for x in cu],
            "orig_row_sums": [round(x, 4) for x in rv],
            "orig_col_sums": [round(x, 4) for x in cv],
        },
    }


# ---------------------------------------------------------------- Synthetic rank-3 model (Panel B)
def build_synthetic_model(seed=20261215):
    """Exact noiseless nonnegative rank-3 factorization V* = W H (ordinary rank 3)
    under arbitrary positive scaling V~ = D_a V* D_b = W~ M H~ (arbitrary total T).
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

    a = [rng.uniform(0.65, 1.55) for _ in range(m)]
    b = [rng.uniform(0.70, 1.45) for _ in range(n)]

    DaW = [[a[i] * W[i][c] for c in range(3)] for i in range(m)]
    HDb = [[H[c][j] * b[j] for j in range(n)] for c in range(3)]
    w_sum = [sum(DaW[i][c] for i in range(m)) for c in range(3)]
    h_sum = [sum(HDb[c][j] for j in range(n)) for c in range(3)]
    mu = [w_sum[c] * h_sum[c] for c in range(3)]
    T = sum(mu)
    inv_sqrt_T = 1.0 / math.sqrt(T)

    W_tilde = [[DaW[i][c] / w_sum[c] for c in range(3)] for i in range(m)]
    H_tilde = [[HDb[c][j] / h_sum[c] for j in range(n)] for c in range(3)]

    r = [sum(W_tilde[i][t] * mu[t] for t in range(3)) for i in range(m)]
    c_marg = [sum(mu[t] * H_tilde[t][j] for t in range(3)) for j in range(n)]

    B_ss = [[mu[t] * W_tilde[i][t] / r[i] for t in range(3)] for i in range(m)]
    B_fs = [[mu[t] * H_tilde[t][j] / c_marg[j] for j in range(n)] for t in range(3)]

    U0 = [[W_tilde[i][t] * mu[t] / math.sqrt(r[i]) for t in range(3)] for i in range(m)]
    V0 = [[H_tilde[t][j] / math.sqrt(c_marg[j]) for t in range(3)] for j in range(n)]
    Qu, Ru = thin_qr(U0)
    Qv, Rv = thin_qr(V0)
    Uc, sig, Vc = svd_3x3(matmul(Ru, transpose(Rv)))

    S = transpose(matmul(Qu, Uc))  # compact 3 x m
    R = transpose(matmul(Qv, Vc))  # compact 3 x n

    if sum(S[0][i] * math.sqrt(r[i]) for i in range(m)) < 0:
        S[0] = [-v for v in S[0]]
        R[0] = [-v for v in R[0]]

    Phi = [[S[t][i] / math.sqrt(r[i]) for i in range(m)] for t in range(3)]
    Psi = [[R[t][j] / math.sqrt(c_marg[j]) for j in range(n)] for t in range(3)]

    X_tmp = matmul(H_tilde, transpose(Psi))
    sign2 = 1.0 if X_tmp[0][1] >= 0 else -1.0
    sign3 = 1.0 if X_tmp[2][2] >= X_tmp[1][2] else -1.0
    for dim, sgn in ((1, sign2), (2, sign3)):
        if sgn < 0:
            S[dim] = [-v for v in S[dim]]
            R[dim] = [-v for v in R[dim]]
            Phi[dim] = [-v for v in Phi[dim]]
            Psi[dim] = [-v for v in Psi[dim]]

    Omega = matmul(Phi, W_tilde)
    X = matmul(H_tilde, transpose(Psi))

    V_tilde = [[sum(W_tilde[i][t] * mu[t] * H_tilde[t][j] for t in range(3))
                for j in range(n)] for i in range(m)]
    Z = [[V_tilde[i][j] / math.sqrt(r[i] * c_marg[j]) for j in range(n)] for i in range(m)]
    Z_rec = [[sum(S[t][i] * sig[t] * R[t][j] for t in range(3))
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

    X_inv = inv_3x3(X)
    mu_rec = [math.sqrt(T) * X_inv[0][t] for t in range(3)]
    max_mu_rec_err = max(abs(mu_rec[t] - mu[t]) for t in range(3))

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
            "max_Z_svd_err": max_z_err,
            "max_F_proj_err": max_f_proj_err,
            "max_S_proj_err": max_s_proj_err,
            "max_OMX_Sigma_err": max_link_err,
            "max_PhiVPsi_Sigma_err": max_proj_link_err,
            "max_Phi1i_const_err": max(abs(v - inv_sqrt_T) for v in Phi[0]),
            "max_Psi1j_const_err": max(abs(v - inv_sqrt_T) for v in Psi[0]),
            "max_X_col1_const_err": max(abs(X[t][0] - inv_sqrt_T) for t in range(3)),
            "max_Omega_row1_const_err": max(abs(Omega[0][t] - inv_sqrt_T) for t in range(3)),
            "max_cond_M_rec_err": max_mu_rec_err,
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


def text(id_, x, y, markup, size=T56, anchor="middle", bold=False, colour="#1a1a1a", italic=False):
    spans = []
    for idx, (content, kind, run_bold, run_muted) in enumerate(parse(markup), 1):
        style = f"font-weight:{'bold' if (run_bold ^ bold) else 'normal'}"
        if italic:
            style += ";font-style:italic"
        if run_muted:
            style += f";fill:{MUTED}"
        if kind:
            # Keep every subscript/superscript strictly >= 5.0 pt (NRJ floor)
            style += f";font-size:{max(T50, 0.78 * size):.4f}px;baseline-shift:{'sub' if kind == 'sub' else 'super'}"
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


# ---------------------------------------------------------------- Panel A builder (left-to-right Steps 1 -> 2 -> 2->3)
def build_comparison_box(prefix, x0, y0, w, h, header, mat, r_sums, c_sums, mat_lbl,
                         Vss, Vfs, vss_sub, vfs_sub, rel_sym, rel_size,
                         takeaway, consequence, flat_bars=False):
    """Build one Panel A contrast card (input matrix + r,c bars -> paired V_ss and V_fs tiles)."""
    items = [
        rect(f"{prefix}_box", x0, y0, w, h, BOX_LIGHT, BOX_LIGHT_STROKE, LINE, rx=1.0),
        text(f"{prefix}_hdr", x0 + w / 2, y0 + 3.8, header, T56),
    ]

    # Matrix block positions (centered within w = 56.0 mm)
    # Input matrix (5x4, cell = 1.65 -> 6.60 x 8.25 mm)
    incell = 1.65
    bar_gap = 0.22
    max_rbar = 4.4
    max_cbar = 2.6
    ix = x0 + 8.0
    iy = y0 + 10.1

    # Paired normalized matrices V_ss and V_fs (5x4, cell = 1.85 -> 7.40 x 9.25 mm)
    ncell = 1.85
    ny = y0 + 9.6
    vss_x = x0 + 25.0
    vfs_x = x0 + 44.2
    mid_norm_x = (vss_x + 4 * ncell + vfs_x) / 2  # 38.3 relative to x0

    # Input matrix + computed marginal bars (same 0..max relative scale as V_ss, V_fs)
    data_items = [tile_grid(f"{prefix}_in_mat", norm_colours_relmax(mat), ix, iy, incell)]
    rmax = max(r_sums)
    cmax = max(c_sums)
    r_frac = 0.76 if flat_bars else 1.0
    c_frac = 0.78 if flat_bars else 1.0
    for j, val in enumerate(c_sums):
        bh = max_cbar * (val / cmax) * c_frac
        bx = ix + j * incell + bar_gap / 2
        data_items.append(rect(f"{prefix}_cbar_{j + 1}", bx, iy - 0.50 - bh, incell - bar_gap, bh,
                               BAR_COL_FILL, "none", 0))
    for i, val in enumerate(r_sums):
        bw = max_rbar * (val / rmax) * r_frac
        by = iy + i * incell + bar_gap / 2
        data_items.append(rect(f"{prefix}_rbar_{i + 1}", ix - 0.50 - bw, by, bw, incell - bar_gap,
                               BAR_ROW_FILL, "none", 0))

    # Normalized tiles colored relative to each matrix's own maximum
    data_items += [
        tile_grid(f"{prefix}_Vss_mat", norm_colours_relmax(Vss), vss_x, ny, ncell),
        tile_grid(f"{prefix}_Vfs_mat", norm_colours_relmax(Vfs), vfs_x, ny, ncell),
    ]
    items.append(group(f"data_{prefix}_tiles", data_items))

    arr_y = ny + 2.5 * ncell
    items += [
        text(f"{prefix}_r_lbl", ix - 2.6, iy - 1.1, "**r**", T52, "middle", colour="#7a4c1d"),
        text(f"{prefix}_c_lbl", ix + 4 * incell + 1.1, iy - 1.1, "**c**", T52, "start", colour="#1f5d8a"),
        text(f"{prefix}_in_lbl", ix + 2 * incell, ny + 5 * ncell + 3.0, mat_lbl, T56, bold=True),

        arrow(f"{prefix}_norm_arr", [(ix + 4 * incell + 1.4, arr_y), (vss_x - 1.4, arr_y)],
              ARROW, LINE, 0.85),

        text(f"{prefix}_Vss_top", vss_x + 2 * ncell, ny - 1.3, "**V_{ss}** ~~(÷ **r**)~~", T54, colour=FEATURE_TEXT),
        text(f"{prefix}_Vfs_top", vfs_x + 2 * ncell, ny - 1.3, "**V_{fs}** ~~(÷ **c**)~~", T54, colour=SAMPLE_TEXT),
        text(f"{prefix}_Vss_sub", vss_x + 2 * ncell, ny + 5 * ncell + 3.0, vss_sub, T56, colour=MUTED),
        text(f"{prefix}_Vfs_sub", vfs_x + 2 * ncell, ny + 5 * ncell + 3.0, vfs_sub, T56, colour=MUTED),

        text(f"{prefix}_rel", mid_norm_x, middle(arr_y, rel_size), rel_sym, rel_size, bold=True, colour="#1a1a1a"),

        text(f"{prefix}_takeaway", x0 + w / 2, y0 + 27.1, takeaway, T56),
        text(f"{prefix}_conseq", x0 + w / 2, y0 + 31.1, consequence, T51, colour=MUTED, italic=True),
    ]
    return items


def build_panel_a(a_data):
    items = [
        text("panel_label_A", 2.0, 5.0, "A", T70, "start", bold=True, colour="#000000"),
        text("panel_title_A", 6.2, 5.0,
             "Uniform sums make normalized views proportional; unequal sums generally do not",
             T68, "start", bold=True, colour="#1a1a1a"),
    ]

    r1_y, r1_h = 8.2, 34.0
    bw = 56.0
    x1, x2, x3 = 2.0, 62.0, 122.0

    # Box 1 (Left — Step 1): Uniform sums
    items += build_comparison_box(
        "A_unif", x1, r1_y, bw, r1_h,
        "**Uniform sums** ~~(Fig. 1; Sinkhorn)~~",
        a_data["V_unif"], a_data["V_unif_r"], a_data["V_unif_c"], "Ṽ",
        a_data["Vss_unif"], a_data["Vfs_unif"], "D_{r}^{−1} Ṽ", "Ṽ D_{c}^{−1}",
        "∝", T68,
        "**V_{ss} = (m/n) V_{fs}**  ~~(proportional views)~~",
        "one ordinary SVD gives coordinates for both planes",
        flat_bars=True,
    )

    # Gap 1 separator ("vs.")
    items.append(text("A_gap_vs", (x1 + bw + x2) / 2, middle(r1_y + r1_h / 2, T54),
                      "vs.", T54, colour=MUTED, italic=True))

    # Box 2 (Middle — Step 2): Original unequal sums
    items += build_comparison_box(
        "A_orig", x2, r1_y, bw, r1_h,
        "**Original sums** ~~(Ṽ = V^{*})~~",
        a_data["V"], a_data["V_r"], a_data["V_c"], "V^{*}",
        a_data["Vss_orig"], a_data["Vfs_orig"], "D_{r}^{−1} V^{*}", "V^{*} D_{c}^{−1}",
        "not ∝", T52,
        "**V_{ss}, V_{fs} generally not proportional**",
        "DualSimplex proportionality shortcut fails",
        flat_bars=False,
    )

    # Gap 2 connector (-> into Symmetric bridge)
    arr_y = r1_y + r1_h / 2
    items.append(arrow("A_to_bridge", [(x2 + bw + 0.5, arr_y), (x3 - 0.5, arr_y)], ARROW, ARROW_W, 0.9))

    # Box 3 (Right — Step 2 -> 3): Shared normalization + entrywise geometric mean Z
    bmid = x3 + bw / 2
    items += [
        rect("A_bridge_box", x3, r1_y, bw, r1_h, BOX_FILL, BOX_STROKE, LINE, rx=1.0),
        text("A_bridge_hdr", bmid, r1_y + 3.8, "**Symmetric bridge** ~~(any positive sums)~~", T56),
        text("A_bridge_eq1", bmid, r1_y + 9.6, "**D_{r} V_{ss} = Ṽ = V_{fs} D_{c}**", T60),
        text("A_bridge_rc", bmid, r1_y + 13.5, "row sums **r** = Ṽ**1**,   col sums **c** = Ṽ^{T}**1**", T51, colour=MUTED),
        path("A_bridge_div", f"M {x3 + 4.5:.3f},{r1_y + 16.3:.3f} H {x3 + bw - 4.5:.3f}", "#cfd4dc", THIN),
        text("A_bridge_eq2", bmid, r1_y + 21.2, "**Z_{ij} = √[(V_{ss})_{ij} (V_{fs})_{ij}]**", T60),
        text("A_bridge_eq3", bmid, r1_y + 25.8, "**Z = D_{r}^{−1/2} Ṽ D_{c}^{−1/2}**", T60),
        text("A_bridge_note", bmid, r1_y + 31.0,
             "geometric mean of both views (∝ Ṽ if uniform)", T51, colour=MUTED, italic=True),
    ]

    return layer("layer_panelA", "Panel A", items)


# ---------------------------------------------------------------- Panel B builder (Steps 3-4, no _k subscripts)
def simplex_plane_card(prefix, x0, y0, w, h, title, subtitle, fill, stroke, opacity,
                       title_colour, vertex_char, verts_2d, pts_2d,
                       cx, cy, scale, vertex_offsets, pt_label):
    vertices = [(cx + scale * u, cy - scale * v) for u, v in verts_2d]
    tri_d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z"

    px0, px1 = x0 + 2.8, x0 + w - 9.0
    py0, py1 = y0 + 11.4, y0 + h - 5.4

    axes_group = group(f"{prefix}_axes", [
        arrow(f"{prefix}_axis_x", [(px0, cy), (px1 + 1.2, cy)], AXIS_GREY, THIN, 0.82),
        arrow(f"{prefix}_axis_y", [(cx, py1), (cx, py0 - 1.2)], AXIS_GREY, THIN, 0.82),
        text(f"{prefix}_axis_x_lbl", px1 + 1.8, middle(cy, T50), "Axis 2", T50, "start", colour=AXIS_TEXT),
        text(f"{prefix}_axis_y_lbl", cx - 1.3, py0 + 0.6, "Axis 3", T50, "end", colour=AXIS_TEXT),
    ])

    dots = group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{cx + scale * u:.3f}" cy="{cy - scale * v:.3f}" '
        f'r="0.18" style="fill:{GREY};stroke:none"/>'
        for i, (u, v) in enumerate(pts_2d, 1)
    ])

    corner_markers = []
    corner_labels = []
    for i, ((vx, vy), (dx, dy, anchor)) in enumerate(zip(vertices, vertex_offsets), 1):
        corner_markers.append(circle(f"{prefix}_corner_marker_{i}", vx, vy, 0.82,
                                     "#ffffff", "#1a1a1a", ARROW_W))
        corner_labels.append(text(f"{prefix}_corner_lbl_{i}", vx + dx, vy + dy,
                                  f"{vertex_char}_{{{i}}}", T60, anchor, bold=True, colour="#1a1a1a"))

    # Centered clean legend matching user's hand-edited Panel B
    leg_y = y0 + h - 2.3
    dot_x = x0 + 13.0
    open_x = x0 + 27.6
    return group(f"{prefix}_card", [
        rect(f"{prefix}_frame", x0, y0, w, h, fill, stroke, LINE, rx=1.0,
             extra=";fill-opacity:0.065;stroke-opacity:0.65"),
        text(f"{prefix}_title", x0 + w / 2, y0 + 3.9, f"**{title}**", T60, colour=title_colour),
        text(f"{prefix}_subtitle", x0 + w / 2, y0 + 7.4, subtitle, T56, colour=MUTED),
        axes_group,
        group(f"data_{prefix}_plane", [
            path(f"{prefix}_tri_fill", tri_d, "none", LINE, fill, f";fill-opacity:{opacity}"),
            dots,
            path(f"{prefix}_tri_outline", tri_d, "#1a1a1a", LINE, "none",
                 extra=";stroke-dasharray:1.10,0.62"),
            group(f"{prefix}_corner_markers", corner_markers),
        ]),
        group(f"{prefix}_corner_labels", corner_labels),
        circle(f"{prefix}_leg_dot", dot_x, leg_y, 0.45, GREY, "none", 0),
        text(f"{prefix}_leg_obs", dot_x + 1.2, middle(leg_y, T50), pt_label, T50, "start", colour=MUTED),
        circle(f"{prefix}_leg_open", open_x, leg_y, 0.62, "#ffffff", "#1a1a1a", LINE),
        text(f"{prefix}_leg_corner", open_x + 1.3, middle(leg_y, T50), "corners", T50, "start", colour=MUTED),
    ])


def build_panel_b(model):
    items = [
        text("panel_label_B", 2.0, 48.0, "B", T70, "start", bold=True, colour="#000000"),
        text("panel_title_B", 6.2, 48.0,
             "For any positive scaling, one marginal-weighted SVD identifies both simplex planes ~~(noiseless, nonnegative rank-k)~~",
             T68, "start", bold=True, colour="#1a1a1a"),
    ]

    # Thin scaling strip (Step 4: preserves factorization for any positive a, b > 0)
    sy, sh = 50.8, 7.0
    items += [
        rect("B_scale_strip", 2.0, sy, WIDTH - 4.0, sh, BOX_FILL, BOX_LIGHT_STROKE, LINE, rx=1.0),
        text("B_scale_text", WIDTH / 2, middle(sy + sh / 2, T55),
             f"Any positive scaling (**a**, **b** > 0):   "
             f"**Ṽ = D_{{a}} V^{{*}} D_{{b}} = W{TILDE} M H{TILDE}**   "
             f"~~(V^{{*}} = W H;  W{TILDE}^{{T}}**1** = **1**,  H{TILDE}**1** = **1**;  M = diagonal matrix of component masses)~~",
             T55),
    ]

    # Enlarged flat 2D plane cards: w = 47.5, h = 47.0 (y = 60.6 .. 107.6)
    card_y, card_h, card_w = 60.6, 47.0, 47.5
    lx0, rx0 = 2.0, WIDTH - 2.0 - card_w

    f_verts = [(row[1], row[2]) for row in model["X"]]
    s_verts = [(model["Omega"][1][c], model["Omega"][2][c]) for c in range(3)]
    f_pts = [(row[1], row[2]) for row in model["F_proj"]]
    s_pts = [(row[1], row[2]) for row in model["S_proj_cols"]]

    all_u = [u for u, _ in f_verts + s_verts]
    all_v = [v for _, v in f_verts + s_verts]
    scale = min(26.5 / (max(all_u) - min(all_u)), 21.8 / (max(all_v) - min(all_v)))

    def card_origin(x0, verts):
        us = [u for u, _ in verts]
        vs = [v for _, v in verts]
        cx_p = x0 + 0.45 * card_w - scale * 0.5 * (min(us) + max(us))
        cy_p = card_y + 11.4 + 0.52 * (card_h - 16.8) + scale * 0.5 * (min(vs) + max(vs))
        return cx_p, cy_p

    cx_f, cy_f = card_origin(lx0, f_verts)
    cx_s, cy_s = card_origin(rx0, s_verts)

    f_offsets = [(1.7, -1.0, "start"), (-1.6, 2.6, "end"), (-1.6, -1.2, "end")]
    s_offsets = [(1.7, -1.0, "start"), (-1.6, 2.6, "end"), (-1.6, -1.2, "end")]

    items += [
        simplex_plane_card(
            "B_feat", lx0, card_y, card_w, card_h,
            "Feature simplex plane", f"V_{{ss}} Ψ^{{T}}   (corners: X = H{TILDE} Ψ^{{T}})",
            FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY, FEATURE_TEXT,
            "x", f_verts, f_pts, cx_f, cy_f, scale, f_offsets,
            "features",
        ),
        simplex_plane_card(
            "B_samp", rx0, card_y, card_w, card_h,
            "Sample simplex plane", f"Φ V_{{fs}}   (corners: Ω = Φ W{TILDE})",
            SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY, SAMPLE_TEXT,
            "ω", s_verts, s_pts, cx_s, cy_s, scale, s_offsets,
            "samples",
        ),
    ]

    # Center stacked double-bordered boxes (preserving user's hand-edited Panel B split, NO _k subscripts)
    tx, tw = 63.5, 53.0
    tmid = tx + tw / 2

    # Top box: Marginal-weighted SVD identifies projections (y = 63.0 .. 82.8, h = 19.8)
    by1, bh1 = 63.0, 19.8
    eq1_y = by1 + 11.9
    items.append(group("B_svd_box", [
        rect("B_svd_outer", tx, by1, tw, bh1, THEOREM_FILL, BOX_STROKE, LINE, rx=1.0),
        rect("B_svd_inner", tx + 0.85, by1 + 0.85, tw - 1.70, bh1 - 1.70,
             "none", BOX_INNER_STROKE, THIN, rx=0.6),
        text("B_svd_hdr", tmid, by1 + 4.8, "**Marginal-weighted SVD identifies projections**", T58),
        text("B_svd_eq1_lhs", tmid + 3.2, eq1_y, "**Z = D_{r}^{−1/2} Ṽ D_{c}^{−1/2}**", T62, "end"),
        text("B_svd_eq1_eq", tmid + 5.8, eq1_y, "**=**", T66, "middle"),
        text("B_svd_eq1_svd", tmid + 5.8, eq1_y - 2.6, "SVD", T50, "middle", colour=MUTED),
        text("B_svd_eq1_rhs", tmid + 8.4, eq1_y, "**S^{T} Σ R**", T62, "start"),
        text("B_svd_cap1", tmid, by1 + 16.5,
             "1st coord is constant; axes 2..k give both (k − 1)-D planes",
             T51, colour="#262626", italic=True),
    ]))

    # Bottom box: Generalized Dual Simplex Formulation (y = 89.8 .. 105.2, h = 15.4)
    by2, bh2 = 89.8, 15.4
    eq2_y = by2 + 11.5
    items.append(group("B_gds_box", [
        rect("B_gds_outer", tx, by2, tw, bh2, THEOREM_FILL, BOX_STROKE, LINE, rx=1.0),
        rect("B_gds_inner", tx + 0.85, by2 + 0.85, tw - 1.70, bh2 - 1.70,
             "none", BOX_INNER_STROKE, THIN, rx=0.6),
        text("B_gds_hdr", tmid, by2 + 5.1, "**Generalized Dual Simplex Formulation**", T58),
        text("B_gds_eq2", tmid, eq2_y, "**Ω M X = Φ Ṽ Ψ^{T} = Σ**", T66),
    ]))

    # Directed projection arrows (NO _k subscripts; base >= 5.6 pt so sub/sup hierarchy reads cleanly)
    proj_y = eq1_y - 0.5
    lmid = (lx0 + card_w + tx) / 2
    rmid = (tx + tw + rx0) / 2
    items += [
        arrow("B_svd_to_feat", [(tx - 0.4, proj_y), (lx0 + card_w + 0.5, proj_y)], ARROW, ARROW_W, 0.95),
        text("B_svd_to_feat_t1", lmid, proj_y - 2.0, "**Ψ = R D_{c}^{−1/2}**", T56),
        text("B_svd_to_feat_t2", lmid, proj_y + 3.2, "projects V_{ss}", T54, colour=MUTED),

        arrow("B_svd_to_samp", [(tx + tw + 0.4, proj_y), (rx0 - 0.5, proj_y)], ARROW, ARROW_W, 0.95),
        text("B_svd_to_samp_t1", rmid, proj_y - 2.0, "**Φ = S D_{r}^{−1/2}**", T56),
        text("B_svd_to_samp_t2", rmid, proj_y + 3.2, "projects V_{fs}", T54, colour=MUTED),
    ]

    # Undirected coupling connectors (open circles, no arrowheads)
    coup_y = eq2_y - 0.8
    items += [
        path("B_couple_feat_line", f"M {lx0 + card_w + 0.5:.3f},{coup_y:.3f} L {tx - 0.5:.3f},{coup_y:.3f}",
             ARROW, ARROW_W),
        circle("B_couple_feat_l", lx0 + card_w + 0.65, coup_y, 0.55, "#ffffff", ARROW, LINE),
        circle("B_couple_feat_r", tx - 0.65, coup_y, 0.55, "#ffffff", ARROW, LINE),
        text("B_couple_feat_t1", lmid, coup_y - 1.6, "links", T50, colour=MUTED),
        text("B_couple_feat_t2", lmid, coup_y + 3.2, "**X**", T56),

        path("B_couple_samp_line", f"M {tx + tw + 0.5:.3f},{coup_y:.3f} L {rx0 - 0.5:.3f},{coup_y:.3f}",
             ARROW, ARROW_W),
        circle("B_couple_samp_l", tx + tw + 0.65, coup_y, 0.55, "#ffffff", ARROW, LINE),
        circle("B_couple_samp_r", rx0 - 0.65, coup_y, 0.55, "#ffffff", ARROW, LINE),
        text("B_couple_samp_t1", rmid, coup_y - 1.6, "links", T50, colour=MUTED),
        text("B_couple_samp_t2", rmid, coup_y + 3.2, "**Ω**", T56),
    ]

    return layer("layer_panelB", "Panel B", items)


def update_named_data_groups(target_svg, fresh_svg_text):
    """Replace only named data_* groups inside an existing hand-edited SVG."""
    import xml.etree.ElementTree as ET
    for prefix, uri in (
        ("", "http://www.w3.org/2000/svg"),
        ("inkscape", "http://www.inkscape.org/namespaces/inkscape"),
        ("sodipodi", "http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"),
    ):
        ET.register_namespace(prefix, uri)
    target_tree = ET.parse(target_svg)
    target_root = target_tree.getroot()
    fresh_root = ET.fromstring(fresh_svg_text)
    fresh_groups = {
        el.attrib["id"]: el
        for el in fresh_root.iter()
        if el.attrib.get("id", "").startswith("data_")
    }
    replaced = []
    for parent in target_root.iter():
        for idx, child in enumerate(list(parent)):
            cid = child.attrib.get("id", "")
            if cid in fresh_groups:
                parent.remove(child)
                parent.insert(idx, fresh_groups[cid])
                replaced.append(cid)
    target_tree.write(target_svg, encoding="utf-8", xml_declaration=True)
    return replaced


def main():
    args = sys.argv[1:]
    overwrite = "--overwrite" in args
    update_data = "--update-data" in args
    pos = [a for a in args if not a.startswith("--")]
    out_svg = Path(pos[0]) if pos else HERE / "figure2_AB_proposed.svg"

    a_data = build_panel_a_matrices()
    model = build_synthetic_model()

    layers = [build_panel_a(a_data), build_panel_b(model)]
    svg = f"""<?xml version="1.0" encoding="UTF-8" standalone="no"?>
<svg id="figure2_AB_proposed" version="1.1" width="{WIDTH}mm" height="{HEIGHT}mm" viewBox="0 0 {WIDTH} {HEIGHT}"
   sodipodi:docname="{out_svg.name}"
   xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape"
   xmlns:sodipodi="http://sodipodi.sourceforge.net/DTD/sodipodi-0.dtd"
   xmlns="http://www.w3.org/2000/svg" xmlns:svg="http://www.w3.org/2000/svg">
<title id="figure2_AB_proposed_title">Figure 2: Marginal-weighted SVD identifies linked dual simplex planes for any positive scaling</title>
<sodipodi:namedview id="figure2_AB_proposed_namedview" inkscape:document-units="mm" pagecolor="#ffffff"
   inkscape:pageopacity="1" inkscape:current-layer="layer_panelA"/>
<rect id="canvas_bg" x="0" y="0" width="{WIDTH}" height="{HEIGHT}" style="fill:#ffffff;stroke:none"/>
{chr(10).join(layers)}
</svg>
"""
    if out_svg.exists() and not overwrite:
        if update_data:
            replaced = update_named_data_groups(out_svg, svg)
            print(f"Updated named data groups in {out_svg}: {replaced}")
        else:
            raise SystemExit(
                f"Refusing to overwrite existing {out_svg}. "
                "Use --update-data to refresh only data_* groups, or --overwrite to rebuild from scratch."
            )
    else:
        out_svg.write_text(svg)

    summary = {
        "panelA_checks": a_data["checks"],
        "panelB_seed": model["seed"],
        "panelB_m": model["m"],
        "panelB_n": model["n"],
        "panelB_mu": model["mu"],
        "panelB_sigma": model["sigma"],
        "panelB_invariants": model["invariants"],
    }
    (HERE / "fig2_AB_proposed_data.json").write_text(json.dumps(summary, indent=2) + "\n")

    ac = a_data["checks"]
    inv = model["invariants"]
    print(f"Wrote {out_svg} ({WIDTH} x {HEIGHT} mm)")
    print(f"Panel A checks: unif_prop_err={ac['unif_max_prop_err']:.3e}, "
          f"unif_relmax_diff={ac['unif_max_relmax_diff']:.3e}, "
          f"orig_relmax_diff={ac['orig_max_relmax_diff']:.3f}, "
          f"geom_mean_err=({ac['unif_max_geom_mean_err']:.3e}, {ac['orig_max_geom_mean_err']:.3e})")
    print(f"Panel B checks: T={inv['T_grand_total']:.4f}, "
          f"Z_svd_err={inv['max_Z_svd_err']:.3e}, "
          f"OMX_err={inv['max_OMX_Sigma_err']:.3e}, "
          f"PhiVPsi_err={inv['max_PhiVPsi_Sigma_err']:.3e}, "
          f"Phi1_err={inv['max_Phi1i_const_err']:.3e}, "
          f"Psi1_err={inv['max_Psi1j_const_err']:.3e}")


if __name__ == "__main__":
    main()

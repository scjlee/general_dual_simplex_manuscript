"""Generate the 5-panel cone-to-simplex Figure 2 comparison draft.

Leaves the promoted Inkscape master (figure/fig2/figure2.svg) untouched and
writes a separate comparison draft:
    figure/fig2/figure2-cone-draft.svg
    figure/fig2/cone_draft_data.json

Design follows the 2026-12-15 committee consensus (Opus 5.5 + GPT-6.3-Astra,
artifact/handoff/20261215-0343_committee_figure2_cone_draft_response.md) and
user art refinements:
- Five panels A–E at 180 x 206 mm:
    A: One scaled matrix Ṽ = W̃ M H̃, two flat-filled translucent orange/blue
       pyramids inside nonnegative orthant coordinate arrows (sample_1, sample_2,
       sample_j / feature_1, feature_2, feature_i), black component arrows and
       black dashed unit-sum triangles matching B and C (dots strictly below sum = 1).
    B: Row/column normalization moves each cloud outward onto a tilted simplex
       plane floating clearly above origin 0 with matching orthant coordinate arrows;
       center shows D_r V_ss = Ṽ = V_fs D_c.
    C: One SVD of Z gives paired (k - 1)-D coordinates for both planes, with
       realizable coupled triangles and clouds derived from ONE synthetic
       nonnegative rank-3 factorization (σ_2 != σ_3), gray coordinate axes placed
       underneath the simplex triangles, and no corner-to-edge highlight.
    D: Verified seed-1000 Sinkhorn-Knopp scaling examples (from panelC/coordinates.csv).
    E: Generalized DualSimplex workflow (orange Ŵ, blue Ĥ matching Fig. 1A).

Run from the repository root:
    python3 -B figure/fig2/make_fig2_cone_draft.py
"""
import csv
import json
import math
import random
import re
import sys
from pathlib import Path
from xml.sax.saxutils import escape

HERE = Path(__file__).parent
sys.path.insert(0, str(HERE))
import schematic as s  # noqa: E402

PT = 25.4 / 72.0
T5, T52, T55, T58, T6, T62, T65, T7, T75, T8 = (
    p * PT for p in (5.0, 5.2, 5.5, 5.8, 6.0, 6.2, 6.5, 7.0, 7.5, 8.0)
)
LINE = 0.45 * PT
THIN = 0.40 * PT
FONT = "font-family:'Liberation Sans',Arial,sans-serif"

BOX_FILL, BOX_STROKE, ARROW = "#f4f4f4", "#595959", "#262626"
GREY = "#4d4d4d"
MUTED = "#555555"
AXIS_GREY = "#8c8c8c"
AXIS_TEXT = "#6e6e6e"
FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY = "#e69f00", "#d98f00", 0.14
SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY = "#56b4e9", "#3b9ed4", 0.16
FEATURE_TEXT, SAMPLE_TEXT = "#9a6300", "#1b6ca8"

TILDE = "\u0303"
WIDTH = 180.0
HEIGHT = 206.0
CENTER_WIDTH = 77.0
CENTER_MID = WIDTH / 2
CENTER_LEFT = CENTER_MID - CENTER_WIDTH / 2
CENTER_RIGHT = CENTER_MID + CENTER_WIDTH / 2
CENTER_TITLE_SIZE, CENTER_EQUATION_SIZE, CENTER_NOTE_SIZE = T65, T75, T55


# ---------------------------------------------------------------- Pure-Python linear algebra (k = 3)
def matmul(A, B):
    m, k, n = len(A), len(B), len(B[0])
    Bt = [[B[r][c] for r in range(k)] for c in range(n)]
    return [[sum(a * b for a, b in zip(row, col)) for col in Bt] for row in A]


def transpose(A):
    return [[A[r][c] for r in range(len(A))] for c in range(len(A[0]))]


def thin_qr(A):
    """Exact thin QR for tall m x 3 matrix via twice-reorthogonalized Gram-Schmidt."""
    m = len(A)
    k = len(A[0])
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
    Q = [[Q_cols[j][i] for j in range(k)] for i in range(m)]
    return Q, R


def sym_jacobi_3x3(A):
    """Exact symmetric eigendecomposition of a 3 x 3 matrix via cyclic Jacobi rotations."""
    M = [row[:] for row in A]
    V = [[1.0 if i == j else 0.0 for j in range(3)] for i in range(3)]
    for _ in range(60):
        off = abs(M[0][1]) + abs(M[0][2]) + abs(M[1][2])
        if off < 1e-16:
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
    eigs = [eigs[i] for i in order]
    V = [[V[r][i] for i in order] for r in range(3)]
    return eigs, V


def svd_3x3(C):
    """Exact SVD C = U diag(sig) V^T for a nonsingular 3 x 3 matrix."""
    CtC = matmul(transpose(C), C)
    eigs, V = sym_jacobi_3x3(CtC)
    sig = [math.sqrt(max(val, 0.0)) for val in eigs]
    CV = matmul(C, V)
    U = [[CV[r][c] / sig[c] for c in range(3)] for r in range(3)]
    return U, sig, V


# ---------------------------------------------------------------- Synthetic nonnegative rank-3 model
def build_synthetic_model(seed=20261215):
    """Construct one explicit nonnegative rank-3 factorization V = W H and
    positive scaling Ṽ = D_a V D_b = W̃ M H̃ driving Panels A, B, and C.
    """
    rng = random.Random(seed)
    m, n = 360, 240

    # 1) Nonnegative feature profiles W (m x 3): crisp Y-shaped marker cloud with
    #    unequal shares (mu_1 > mu_3 > mu_2) and asymmetric arm purities so:
    #      - σ_2 > σ_3 are clearly separated (unique axes),
    #      - X and Omega are both generous and visibly non-congruent at shared scale,
    #      - corner 1 sits in the upper-right (+dim2, +dim3), corner 3 upper-left,
    #        corner 2 lower-left, keeping bottom-right wide open for mini-tables.
    W = []
    arm_counts = [115, 72, 93]  # comp 1 largest, comp 3 middle, comp 2 smallest
    arm_peaks = [
        (0.95, 0.025, 0.025),
        (0.03, 0.94, 0.03),
        (0.025, 0.025, 0.95),
    ]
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

    # Interior mixed features (housekeeping / shared across all three components)
    for _ in range(m - sum(arm_counts)):
        g = [rng.gammavariate(2.5, 1.0), rng.gammavariate(1.9, 1.0), rng.gammavariate(2.3, 1.0)]
        tot = sum(g)
        scale = rng.uniform(0.45, 1.75)
        W.append([scale * v / tot for v in g])

    # 2) Nonnegative sample proportions H (3 x n): broad triangular mixture cloud
    #    with different component spread than W so X and Omega are visibly non-congruent.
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

    # 3) Positive row and column scaling factors a (m), b (n)
    a = [rng.uniform(0.65, 1.55) for _ in range(m)]
    b = [rng.uniform(0.70, 1.45) for _ in range(n)]

    # Compute raw V = W H and scaled Ṽ = D_a V D_b normalized to unit total
    DaW = [[a[i] * W[i][c] for c in range(3)] for i in range(m)]
    HDb = [[H[c][j] * b[j] for j in range(n)] for c in range(3)]
    w_sum = [sum(DaW[i][c] for i in range(m)) for c in range(3)]
    h_sum = [sum(HDb[c][j] for j in range(n)) for c in range(3)]
    total = sum(w_sum[c] * h_sum[c] for c in range(3))

    # Absorb total into a so ∑_{ij} Ṽ_{ij} = 1 strictly
    a = [v / total for v in a]
    DaW = [[a[i] * W[i][c] for c in range(3)] for i in range(m)]
    w_sum = [sum(DaW[i][c] for i in range(m)) for c in range(3)]
    mu = [w_sum[c] * h_sum[c] for c in range(3)]  # diag(M), sums to 1

    W_tilde = [[DaW[i][c] / w_sum[c] for c in range(3)] for i in range(m)]
    H_tilde = [[HDb[c][j] / h_sum[c] for j in range(n)] for c in range(3)]

    # Marginals r = W̃ μ, c = H̃^T μ
    r = [sum(W_tilde[i][t] * mu[t] for t in range(3)) for i in range(m)]
    c_marg = [sum(mu[t] * H_tilde[t][j] for t in range(3)) for j in range(n)]

    # Barycentric coordinates in ambient space
    # V_ss = D_r^{-1} Ṽ = B_ss H̃,  (B_ss)_{it} = μ_t W̃_{it} / r_i
    B_ss = [[mu[t] * W_tilde[i][t] / r[i] for t in range(3)] for i in range(m)]
    # V_fs = Ṽ D_c^{-1} = W̃ B_fs,  (B_fs)_{tj} = μ_t H̃_{tj} / c_j
    B_fs = [[mu[t] * H_tilde[t][j] / c_marg[j] for j in range(n)] for t in range(3)]

    # Exact rank-3 SVD of Z = D_r^{-1/2} Ṽ D_c^{-1/2} = U0 V0^T
    U0 = [[W_tilde[i][t] * mu[t] / math.sqrt(r[i]) for t in range(3)] for i in range(m)]
    V0 = [[H_tilde[t][j] / math.sqrt(c_marg[j]) for t in range(3)] for j in range(n)]
    Qu, Ru = thin_qr(U0)
    Qv, Rv = thin_qr(V0)
    core = matmul(Ru, transpose(Rv))
    Uc, sig, Vc = svd_3x3(core)

    S_k = transpose(matmul(Qu, Uc))  # 3 x m
    R_k = transpose(matmul(Qv, Vc))  # 3 x n

    # Canonical sign for dim 1: positive (√r, √c)
    if sum(S_k[0][i] * math.sqrt(r[i]) for i in range(m)) < 0:
        S_k[0] = [-v for v in S_k[0]]
        R_k[0] = [-v for v in R_k[0]]

    # Projection matrices Φ = S_k D_r^{-1/2}, Ψ = R_k D_c^{-1/2}
    Phi = [[S_k[t][i] / math.sqrt(r[i]) for i in range(m)] for t in range(3)]
    Psi = [[R_k[t][j] / math.sqrt(c_marg[j]) for j in range(n)] for t in range(3)]

    # Orient dims 2 and 3 identically on S_k and R_k so corner 1 sits on +dim2
    # and corner 3 sits above corner 2 (+dim3), keeping bottom-right open for mini-tables.
    X_tmp = matmul(H_tilde, transpose(Psi))
    sign2 = 1.0 if X_tmp[0][1] >= 0 else -1.0
    sign3 = 1.0 if X_tmp[2][2] >= X_tmp[1][2] else -1.0
    for dim, sgn in ((1, sign2), (2, sign3)):
        if sgn < 0:
            S_k[dim] = [-v for v in S_k[dim]]
            R_k[dim] = [-v for v in R_k[dim]]
            Phi[dim] = [-v for v in Phi[dim]]
            Psi[dim] = [-v for v in Psi[dim]]

    # Theoretical corners Ω = Φ W̃ (3 x 3), X = H̃ Ψ^T (3 x 3)
    Omega = matmul(Phi, W_tilde)
    X = matmul(H_tilde, transpose(Psi))

    # Direct full-matrix verification of Ṽ, Z, projections, link, nonnegativity, moments
    V_tilde = [[sum(W_tilde[i][t] * mu[t] * H_tilde[t][j] for t in range(3))
                for j in range(n)] for i in range(m)]
    Z = [[V_tilde[i][j] / math.sqrt(r[i] * c_marg[j]) for j in range(n)] for i in range(m)]
    Z_rec = [[sum(S_k[t][i] * sig[t] * R_k[t][j] for t in range(3))
              for j in range(n)] for i in range(m)]
    max_z_err = max(abs(Z[i][j] - Z_rec[i][j]) for i in range(m) for j in range(n))

    V_ss = [[V_tilde[i][j] / r[i] for j in range(n)] for i in range(m)]
    V_fs = [[V_tilde[i][j] / c_marg[j] for j in range(n)] for i in range(m)]
    F_proj = matmul(V_ss, transpose(Psi))  # m x 3
    S_proj = matmul(Phi, V_fs)             # 3 x n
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

    XXt = matmul(X, transpose(X))
    OmTOm = matmul(transpose(Omega), Omega)
    min_XXt = min(XXt[t][u] for t in range(3) for u in range(3))
    min_OmTOm = min(OmTOm[t][u] for t in range(3) for u in range(3))

    # Weighted moments of projected clouds (dims 2 and 3)
    f_mean = [sum(r[i] * F_proj[i][d] for i in range(m)) for d in (1, 2)]
    s_mean = [sum(c_marg[j] * S_proj[d][j] for j in range(n)) for d in (1, 2)]
    f_cov = [[sum(r[i] * F_proj[i][d1] * F_proj[i][d2] for i in range(m))
              for d2 in (1, 2)] for d1 in (1, 2)]
    s_cov = [[sum(c_marg[j] * S_proj[d1][j] * S_proj[d2][j] for j in range(n))
              for d2 in (1, 2)] for d1 in (1, 2)]

    # Select deterministic representative subsets (~52 features, ~48 samples) for Panel A cones
    # ensuring all 3 arms / interior are represented and strictly 0 < s_i < 1.
    r_min, r_max = min(r), max(r)
    c_min, c_max = min(c_marg), max(c_marg)
    f_cone_idx = [0, arm_counts[0], arm_counts[0] + arm_counts[1]] + list(range(4, m, 7))
    s_cone_idx = [0, 1, 2] + list(range(5, n, 5))

    def radial_exaggerate(val, vmin, vmax, lo=0.25, hi=0.88):
        # Strictly monotone power transform in [lo, hi] < 1 so dots fill the 3D cone volume cleanly
        t = (val - vmin) / (vmax - vmin)
        return lo + (hi - lo) * (t ** 0.62)

    f_cone_radii = [radial_exaggerate(r[i], r_min, r_max) for i in f_cone_idx]
    s_cone_radii = [radial_exaggerate(c_marg[j], c_min, c_max) for j in s_cone_idx]

    return {
        "seed": seed,
        "m": m,
        "n": n,
        "mu": mu,
        "sigma": sig,
        "r": r,
        "c": c_marg,
        "B_ss": B_ss,
        "B_fs_cols": transpose(B_fs),
        "X": X,
        "Omega": Omega,
        "F_proj": F_proj,
        "S_proj_cols": transpose(S_proj),
        "f_cone_idx": f_cone_idx,
        "s_cone_idx": s_cone_idx,
        "f_cone_radii": f_cone_radii,
        "s_cone_radii": s_cone_radii,
        "invariants": {
            "sum_V_tilde": sum(sum(row) for row in V_tilde),
            "min_V_tilde": min(min(row) for row in V_tilde),
            "r_range": [r_min, r_max],
            "c_range": [c_min, c_max],
            "max_Z_svd_err": max_z_err,
            "max_F_proj_err": max_f_proj_err,
            "max_S_proj_err": max_s_proj_err,
            "max_OMX_Sigma_err": max_link_err,
            "max_PhiVPsi_Sigma_err": max_proj_link_err,
            "max_Phi1_err": max(abs(v - 1.0) for v in Phi[0]),
            "max_Psi1_err": max(abs(v - 1.0) for v in Psi[0]),
            "max_X_col1_err": max(abs(X[t][0] - 1.0) for t in range(3)),
            "max_Omega_row1_err": max(abs(Omega[0][t] - 1.0) for t in range(3)),
            "XXt": XXt,
            "OmegaT_Omega": OmTOm,
            "min_XXt": min_XXt,
            "min_OmegaT_Omega": min_OmTOm,
            "feature_weighted_mean": f_mean,
            "sample_weighted_mean": s_mean,
            "feature_weighted_cov": f_cov,
            "sample_weighted_cov": s_cov,
            "sigma_sq": [sig[1] ** 2, sig[2] ** 2],
        },
    }


# ---------------------------------------------------------------- SVG primitives
def rect(id_, x, y, w, h, fill="none", stroke="none", width=LINE, rx=0, extra=""):
    corner = f' rx="{rx:.2f}"' if rx else ""
    return (f'<rect id="{id_}" x="{x:.3f}" y="{y:.3f}" width="{w:.3f}" height="{h:.3f}"{corner} '
            f'style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>')


def path(id_, d, stroke="#000000", width=LINE, fill="none", extra=""):
    return f'<path id="{id_}" d="{d}" style="fill:{fill};stroke:{stroke};stroke-width:{width:.4f}{extra}"/>'


def arrowhead(id_, x, y, dx, dy, colour=ARROW, size=0.95):
    norm = math.hypot(dx, dy)
    ux, uy = dx / norm, dy / norm
    bx, by = x - ux * size, y - uy * size
    px, py = -uy * size * 0.48, ux * size * 0.48
    d = f"M {x:.3f},{y:.3f} L {bx + px:.3f},{by + py:.3f} L {bx - px:.3f},{by - py:.3f} Z"
    return f'<path id="{id_}" d="{d}" style="fill:{colour};stroke:none"/>'


def arrow(id_, points, colour=ARROW, width=LINE, size=0.95):
    (x1, y1), (x2, y2) = points[-2], points[-1]
    norm = math.hypot(x2 - x1, y2 - y1)
    trimmed = points[:-1] + [(x2 - (x2 - x1) / norm * size * 0.8,
                              y2 - (y2 - y1) / norm * size * 0.8)]
    d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in trimmed)
    return group(id_, [path(f"{id_}_line", d, colour, width),
                       arrowhead(f"{id_}_head", x2, y2, x2 - x1, y2 - y1, colour, size)])


def group(id_, items, transform=None):
    placement = f' transform="{transform}"' if transform else ""
    return f'<g id="{id_}"{placement}>\n' + "\n".join(items) + "\n</g>"


def layer(id_, label, items):
    return f'<g id="{id_}" inkscape:groupmode="layer" inkscape:label="{label}">\n' + "\n".join(items) + "\n</g>"


def parse(markup):
    """Runs of (text, kind, bold): _{..} subscript, ^{..} superscript, ** toggles bold."""
    runs, bold, i, buf = [], False, 0, ""
    while i < len(markup):
        if markup.startswith("**", i):
            runs.append((buf, "", bold))
            buf, bold, i = "", not bold, i + 2
        elif markup[i] in "_^" and markup.startswith("{", i + 1):
            close = markup.index("}", i)
            runs.append((buf, "", bold))
            runs.append((markup[i + 2:close], "sub" if markup[i] == "_" else "sup", bold))
            buf, i = "", close + 1
        else:
            buf += markup[i]
            i += 1
    runs.append((buf, "", bold))
    return [r for r in runs if r[0]]


def text(id_, x, y, markup, size=T6, anchor="middle", bold=False, colour="#1a1a1a",
         rotate=None, italic=False, note=None):
    spans = []
    for idx, (content, kind, run_bold) in enumerate(parse(markup), 1):
        style = f"font-weight:{'bold' if (run_bold ^ bold) else 'normal'}"
        if italic:
            style += ";font-style:italic"
        if kind:
            style += f";font-size:{max(T5, 0.78 * size):.4f}px;baseline-shift:{'sub' if kind == 'sub' else 'super'}"
        spans.append(f'<tspan id="{id_}_run{idx}" style="{style}">{escape(content)}</tspan>')
    if note is not None:
        spans.append(f'<tspan id="{id_}_note" style="font-size:{CENTER_NOTE_SIZE:.4f}px;'
                     f'fill:{MUTED}">{escape(note)}</tspan>')
    transform = f' transform="rotate({rotate},{x:.3f},{y:.3f})"' if rotate is not None else ""
    return (f'<text id="{id_}" x="{x:.3f}" y="{y:.3f}"{transform} xml:space="preserve" '
            f'style="{FONT};font-size:{size:.4f}px;text-anchor:{anchor};fill:{colour}">'
            + "".join(spans) + "</text>")


def middle(y_centre, size):
    return y_centre + 0.355 * size


def panel_letter(letter, x, y):
    return text(f"panel_label_{letter}", x, y, letter, T7, "start", bold=True, colour="#000000")


def box(id_, x, y, w, h, lines, size=T55, bold=True, rx=0.7, fill=BOX_FILL,
        stroke=BOX_STROKE, width=LINE, line_gap=1.24, colours=None):
    line_height = line_gap * size
    first = y + h / 2 - (len(lines) - 1) * line_height / 2 + 0.355 * size
    items = [rect(f"{id_}_box", x, y, w, h, fill, stroke, width, rx)]
    for i, line in enumerate(lines, 1):
        c = colours[i - 1] if colours else "#1a1a1a"
        items.append(text(f"{id_}_line{i}", x + w / 2, first + (i - 1) * line_height,
                          line, size, bold=bold, colour=c))
    return group(id_, items)


def matrix(id_, colours, x, y, cell, frame=LINE):
    cells = [rect(f"{id_}_r{i}_c{j}", x + (j - 1) * cell, y + (i - 1) * cell,
                  cell, cell, fill, "#ffffff", THIN)
             for i, row in enumerate(colours, 1) for j, fill in enumerate(row, 1)]
    outline = rect(f"{id_}_frame", x, y, len(colours[0]) * cell, len(colours) * cell,
                   "none", "#1a1a1a", frame)
    return group(id_, [group(f"{id_}_cells", cells), outline])


def combine_2d(bary, vertices):
    return (sum(b * v[0] for b, v in zip(bary, vertices)),
            sum(b * v[1] for b, v in zip(bary, vertices)))


# ---------------------------------------------------------------- Shared 3D cone & tilted-plane geometry (Panels A & B)
# Relative offsets from origin 0 = (0, 0) in mm (SVG y increases downward):
#   v1 = front-right corner (h̃1 / w̃1)
#   v2 = front-left corner  (h̃2 / w̃2)
#   v3 = rear-top corner    (h̃3 / w̃3)
# All three corners sit well above origin 0 so the floating plane clears 0 cleanly.
RAY_VECS = [
    (11.4, -7.8),   # v1: front-right
    (-11.2, -9.0),  # v2: front-left
    (0.8, -16.8),   # v3: back-top
]


def orthant_axes(prefix, ox, oy, axis_word, third_sub):
    """Three grey coordinate arrows radiating from origin 0 to indicate the
    nonnegative orthant (e.g., sample_1, sample_2, sample_j or feature_1, feature_2, feature_i).
    All three axes clear both the pyramid edges (Panel A) and the floating plane (Panel B).
    """
    specs = [
        # (name, dx, dy, sub, label_dx, label_dy, rotate)
        ("1", -7.8, 3.6, "1", -4.05, 3.85, -24.8),
        ("2", 11.2, -2.0, "2", 6.1, 0.85, -10.1),
        ("k", -9.4, -3.7, third_sub, -5.85, -0.65, 21.5),
    ]
    items = []
    for name, dx, dy, sub, ldx, ldy, rot in specs:
        items.append(
            arrow(f"{prefix}_coord_{name}", [(ox, oy), (ox + dx, oy + dy)],
                  AXIS_GREY, LINE, 0.95)
        )
        items.append(
            text(f"{prefix}_coord_{name}_label", ox + ldx, oy + ldy,
                 f"{axis_word}_{{{sub}}}", T5, "middle", colour=AXIS_TEXT, rotate=rot)
        )
    return group(f"{prefix}_orthant_axes", items)


def cone_3d(prefix, ox, oy, fill_colour, face_opacities, vertex_char,
            axis_word, third_sub, bary_all, cone_idx, cone_radii):
    """Translucent 3D pyramid (Panel A) strictly bounded by origin 0 and the
    three unit-sum generator tips (flat fills, no gradient), black component
    arrows and black dashed unit-sum triangle matching Panels B and C, plus
    grey orthant coordinate arrows and representative dots strictly below sum=1.
    """
    tips = [(ox + vx, oy + vy) for vx, vy in RAY_VECS]
    v1, v2, v3 = tips
    op_bl, op_br, op_fr = face_opacities

    def poly_d(pts):
        return "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in pts) + " Z"

    items = [
        # Nonnegative orthant coordinate arrows behind the pyramid
        orthant_axes(prefix, ox, oy, axis_word, third_sub),
        # Back-left and back-right pyramid faces (flat fills strictly inside pyramid)
        path(f"{prefix}_face_back_left", poly_d([(ox, oy), v2, v3]),
             "none", THIN, fill_colour, f";fill-opacity:{op_bl:.2f}"),
        path(f"{prefix}_face_back_right", poly_d([(ox, oy), v3, v1]),
             "none", THIN, fill_colour, f";fill-opacity:{op_br:.2f}"),
        # Rear component arrow (origin -> v3): same black colour, dashed as rear edge
        path(f"{prefix}_ray_3_inner", f"M {ox:.3f},{oy:.3f} L {v3[0]:.3f},{v3[1]:.3f}",
             "#1a1a1a", LINE, extra=";stroke-dasharray:0.90,0.55"),
        arrowhead(f"{prefix}_ray_3_head", v3[0], v3[1], RAY_VECS[2][0], RAY_VECS[2][1], "#1a1a1a", 0.90),
    ]

    # Representative interior dots strictly inside the pyramid (0 < s_i < 1)
    dot_els = []
    for k_idx, (pt_idx, rad) in enumerate(zip(cone_idx, cone_radii), 1):
        b = bary_all[pt_idx]
        px_sum1, py_sum1 = combine_2d(b, tips)
        dx = ox + rad * (px_sum1 - ox)
        dy = oy + rad * (py_sum1 - oy)
        dot_els.append(
            f'<circle id="{prefix}_dot_{k_idx:03d}" cx="{dx:.3f}" cy="{dy:.3f}" r="0.24" '
            f'style="fill:#262626;stroke:none"/>'
        )
    items.append(group(f"{prefix}_dots", dot_els))

    # Front flat translucent face (gives crisp 3D pyramid volume strictly inside 0-v1-v2-v3)
    items.append(path(f"{prefix}_face_front", poly_d([(ox, oy), v2, v1]),
                      "none", THIN, fill_colour, f";fill-opacity:{op_fr:.2f}"))

    # Two front component arrows in black (#1a1a1a) stopping cleanly at the tips
    for idx_ray, (tip, vec) in enumerate(((v1, RAY_VECS[0]), (v2, RAY_VECS[1])), 1):
        items += [
            path(f"{prefix}_ray_{idx_ray}_inner", f"M {ox:.3f},{oy:.3f} L {tip[0]:.3f},{tip[1]:.3f}",
                 "#1a1a1a", LINE),
            arrowhead(f"{prefix}_ray_{idx_ray}_head", tip[0], tip[1], vec[0], vec[1], "#1a1a1a", 0.90),
        ]

    # Black dashed triangle connecting arrowheads (same style as Panels B and C)
    items.append(path(f"{prefix}_edges", poly_d(tips), "#1a1a1a", LINE, "none",
                      extra=";stroke-dasharray:1.0,0.6"))

    # Origin 0 marker placed cleanly in the open lower wedge between coord 1 and coord 2
    items += [
        f'<circle id="{prefix}_origin_dot" cx="{ox:.3f}" cy="{oy:.3f}" r="0.42" style="fill:#1a1a1a;stroke:none"/>',
        text(f"{prefix}_origin_label", ox + 0.45, oy + 2.35, "0", T52, "middle", bold=True, colour="#1a1a1a"),
    ]

    # Generator labels: regular weight for row vectors h̃_t, bold for column vectors w̃_t
    v_bold = (vertex_char == "w")
    offsets = [(1.8, 1.3, "start"), (-1.7, 1.0, "end"), (1.8, 0.7, "start")]
    for i, ((tx, ty), (dx, dy, anchor)) in enumerate(zip(tips, offsets), 1):
        items.append(text(f"{prefix}_vertex_{i}", tx + dx, ty + dy,
                          f"{vertex_char}{TILDE}_{{{i}}}", T58, anchor, bold=v_bold, colour="#1a1a1a"))
    return items


def tilted_simplex_3d(prefix, ox, oy, fill, stroke, opacity, plane_text_colour,
                      vertex_char, axis_word, third_sub, bary_all):
    """Tilted simplex plane (Panel B) floating strictly above origin 0 with the
    exact same 3D ray geometry and nonnegative orthant coordinate arrows as Panel A.
    """
    tips = [(ox + vx, oy + vy) for vx, vy in RAY_VECS]

    # Floating plane parallelogram/trapezoid containing v1, v2, v3 whose entire
    # lower edge stays ~5.1-5.8 mm above origin 0 and clears the orthant arrows.
    plane_poly = [
        (ox - 11.4, oy - 18.8),  # top-left
        (ox + 12.0, oy - 18.8),  # top-right
        (ox + 18.8, oy - 5.1),   # bottom-right (5.1 mm above origin 0!)
        (ox - 18.4, oy - 5.8),   # bottom-left  (5.8 mm above origin 0!)
    ]
    plane_d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in plane_poly) + " Z"
    tri_d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in tips) + " Z"

    items = [
        # Nonnegative orthant coordinate arrows radiating from origin 0 below the floating plane
        orthant_axes(prefix, ox, oy, axis_word, third_sub),
        # Faint rays rising from origin 0 up to the underside of the floating plane
        *[path(f"{prefix}_origin_ray_{i}", f"M {ox:.3f},{oy:.3f} L {tx:.3f},{ty:.3f}",
               "#8c8c8c", THIN, extra=";stroke-dasharray:0.55,0.50")
          for i, (tx, ty) in enumerate(tips, 1)],
        # Floating tinted plane (drawn over the ray segments so rays pierce up to the corners)
        path(f"{prefix}_plane", plane_d, stroke, LINE, fill, f";fill-opacity:{opacity}"),
        text(f"{prefix}_plane_note_l1", plane_poly[0][0] + 0.8, plane_poly[0][1] + 2.3,
             "simplex", T5, "start", colour=plane_text_colour, italic=True),
        text(f"{prefix}_plane_note_l2", plane_poly[0][0] + 0.8, plane_poly[0][1] + 4.2,
             "plane", T5, "start", colour=plane_text_colour, italic=True),
        # Re-draw faint ray portions inside the plane lightly so corners stay anchored to 0
        *[path(f"{prefix}_origin_ray_top_{i}", f"M {ox:.3f},{oy:.3f} L {tx:.3f},{ty:.3f}",
               "#8c8c8c", THIN * 0.8, extra=";stroke-dasharray:0.45,0.55;stroke-opacity:0.45")
          for i, (tx, ty) in enumerate(tips, 1)],
        # Origin 0 visibly below the floating plane
        f'<circle id="{prefix}_origin_dot" cx="{ox:.3f}" cy="{oy:.3f}" r="0.42" style="fill:#1a1a1a;stroke:none"/>',
        text(f"{prefix}_origin_label", ox + 0.45, oy + 2.35, "0", T52, "middle", bold=True, colour="#1a1a1a"),
    ]

    # Full normalized dot cloud mapped by exact barycentric coordinates
    coords = [combine_2d(b, tips) for b in bary_all]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{x:.3f}" cy="{y:.3f}" r="0.16" style="fill:{GREY};stroke:none"/>'
        for i, (x, y) in enumerate(coords, 1)
    ]))
    items.append(path(f"{prefix}_edges", tri_d, "#1a1a1a", LINE, extra=";stroke-dasharray:1.0,0.6"))

    v_bold = (vertex_char == "w")
    offsets = [(1.2, 1.5, "start"), (-1.1, 1.4, "end"), (1.4, 0.8, "start")]
    for i, ((tx, ty), (dx, dy, anchor)) in enumerate(zip(tips, offsets), 1):
        items.append(text(f"{prefix}_vertex_{i}", tx + dx, ty + dy,
                          f"{vertex_char}{TILDE}_{{{i}}}", T58, anchor, bold=v_bold, colour="#1a1a1a"))
    return items


# ---------------------------------------------------------------- Panel C: 2D sheets & mini-tables
def ones_matrix(prefix, name, x, y, cell, first, labels, coord_symbol):
    """k x k vertex matrix with greyed-out constant-1 column (X) or row (Omega)."""
    items = []
    for i in range(3):
        for j in range(3):
            is_one = (j == 0) if first == "column" else (i == 0)
            fill = "#e6e6e6" if is_one else "#ffffff"
            items.append(rect(f"{prefix}_cell_r{i}_c{j}", x + j * cell, y + i * cell,
                              cell, cell, fill, "#262626", THIN))
    for i in range(3):
        row, col = (i, 0) if first == "column" else (0, i)
        items.append(text(f"{prefix}_one_{i + 1}", x + (col + 0.5) * cell,
                          middle(y + (row + 0.5) * cell, T52), "1", T52, bold=True))
        if first == "column":
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 0.75,
                              middle(y + (i + 0.5) * cell, T5),
                              f"{labels}_{{{i + 1}}}", T5, "start", colour="#1a1a1a"))
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 0.8,
                              f"{coord_symbol}_{{{i + 1}}}", T5, colour=MUTED))
        else:
            items.append(text(f"{prefix}_col_label_{i + 1}", x + (i + 0.5) * cell, y - 0.8,
                              f"**{labels}**_{{{i + 1}}}", T5, colour="#1a1a1a"))
            items.append(text(f"{prefix}_row_label_{i + 1}", x + 3 * cell + 0.75,
                              middle(y + (i + 0.5) * cell, T5),
                              f"{coord_symbol}_{{{i + 1}}}", T5, "start", colour=MUTED))
    items.append(text(f"{prefix}_name", x - 0.9, middle(y + 1.5 * cell, T52), f"{name} =", T52, "end"))
    return group(prefix, items)


def projection_sheet(prefix, x0, y0, w, h, cx, cy, scale, fill, stroke, opacity,
                     plane_text_colour, axis, vertex_char, verts_2d, pts_2d,
                     vertex_offsets, inset):
    """Exact 2D GSVD coordinate sheet at shared isotropic scale (no highlight)."""
    vertices = [(cx + scale * u, cy - scale * v) for u, v in verts_2d]
    tri_d = "M " + " L ".join(f"{x:.3f},{y:.3f}" for x, y in vertices) + " Z"

    plane_pad_x, plane_pad_y = 0.5, 0.4
    axes_group = group(f"{prefix}_axes", [
        arrow(f"{prefix}_axis_x", [(x0 - 0.4, cy), (x0 + w + 1.2, cy)], AXIS_GREY, THIN, 0.85),
        arrow(f"{prefix}_axis_y", [(cx, y0 + h + 0.4), (cx, y0 - 3.6)], AXIS_GREY, THIN, 0.85),
        text(f"{prefix}_axis_x_label", x0 + w + 1.8, middle(cy, T55), f"{axis}_{{2}}", T55,
             "start", colour=AXIS_TEXT),
        text(f"{prefix}_axis_y_label", cx - 1.2, y0 - 1.7, f"{axis}_{{3}}", T55,
             "end", colour=AXIS_TEXT),
    ])
    items = [
        rect(f"{prefix}_estimated_plane", x0 + plane_pad_x, y0 + plane_pad_y,
             w - plane_pad_x - 0.4, h - plane_pad_y - 0.5,
             fill, stroke, THIN, rx=0.6, extra=";fill-opacity:0.06;stroke-opacity:0.45"),
        text(f"{prefix}_plane_badge", x0 + w - 1.1, y0 + 2.8, "simplex plane from data",
             T5, "end", colour=plane_text_colour, italic=True),
        # Gray coordinate axes placed underneath the simplex triangle and dots
        axes_group,
        path(f"{prefix}_triangle_fill", tri_d, "none", LINE, fill, f";fill-opacity:{opacity}"),
    ]
    items.append(group(f"{prefix}_dots", [
        f'<circle id="{prefix}_dot_{i:03d}" cx="{cx + scale * u:.3f}" cy="{cy - scale * v:.3f}" r="0.16" '
        f'style="fill:{GREY};stroke:none"/>'
        for i, (u, v) in enumerate(pts_2d, 1)
    ]))
    items.append(path(f"{prefix}_triangle_outline", tri_d, "#1a1a1a", LINE, "none",
                      extra=";stroke-dasharray:1.0,0.6"))
    v_bold = (vertex_char == "ω")
    for i, ((vx, vy), (dx, dy, anchor)) in enumerate(zip(vertices, vertex_offsets), 1):
        items.append(text(f"{prefix}_vertex_{i}", vx + dx, vy + dy,
                          f"{vertex_char}_{{{i}}}", T58, anchor, bold=v_bold, colour="#1a1a1a"))
    items.append(inset)
    return items


# ---------------------------------------------------------------- Panel builders (A–E)
def panel_a(y0, model):
    oy = y0 + 28.8
    items = [
        panel_letter("A", 2.0, y0 + 4.2),
        # Header boxes (compact, without "(across ...)" text)
        box("A_title_feature", 8.5, y0 + 1.4, 29.0, 6.0,
            ["**Feature cone**", "each dot is a feature"], T5, bold=False,
            colours=["#1a1a1a", MUTED]),
        box("A_title_sample", 142.5, y0 + 1.4, 29.0, 6.0,
            ["**Sample cone**", "each dot is a sample"], T5, bold=False,
            colours=["#1a1a1a", MUTED]),
        # Center factorization box
        rect("A_factorization_box", CENTER_LEFT, y0 + 2.0, CENTER_WIDTH, 21.8,
             BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("A_fact_l1", CENTER_MID, y0 + 6.1,
             "**Scaled nonnegative rank-k signal V = WH**", CENTER_TITLE_SIZE),
        text("A_fact_l2", CENTER_MID, y0 + 11.4,
             f"Ṽ = D_{{a}} V D_{{b}} = W{TILDE} M H{TILDE}", CENTER_EQUATION_SIZE),
        text("A_fact_l3", CENTER_MID, y0 + 16.5,
             "∑_{ij} Ṽ_{ij} = 1;   row sums **r**;   column sums **c**",
             CENTER_NOTE_SIZE, colour=MUTED),
        text("A_fact_l4", CENTER_MID, y0 + 21.0,
             "M: component shares of total scaled signal", CENTER_NOTE_SIZE, colour=MUTED),
        # Outward connectors from shared matrix Ṽ to both cones
        arrow("A_to_feature_cone", [(CENTER_LEFT - 0.4, y0 + 15.6), (41.0, y0 + 15.6)]),
        text("A_to_feature_label", 46.0, y0 + 14.2, "rows", T52, colour="#333333"),
        arrow("A_to_sample_cone", [(CENTER_RIGHT + 0.4, y0 + 15.6), (139.0, y0 + 15.6)]),
        text("A_to_sample_label", 134.0, y0 + 14.2, "columns", T52, colour="#333333"),
        # Vertically stacked footers placed clear of orthant coordinate arrows
        text("A_feature_footer_l1", 2.0, oy + 3.8,
             "Dots: rows of Ṽ", T5, "start", colour=MUTED),
        text("A_feature_footer_l2", 2.0, oy + 6.0,
             f"Rays: rows of H{TILDE}", T5, "start", colour=MUTED),
        text("A_sample_footer_l1", 160.2, oy + 3.8,
             "Dots: columns of Ṽ", T5, "start", colour=MUTED),
        text("A_sample_footer_l2", 160.2, oy + 6.0,
             f"Rays: columns of W{TILDE}", T5, "start", colour=MUTED),
    ]
    feature = cone_3d(
        "A_feature", 23.0, oy, FEATURE_FILL, (0.09, 0.13, 0.11),
        "h", "sample", "j", model["B_ss"], model["f_cone_idx"], model["f_cone_radii"],
    )
    sample = cone_3d(
        "A_sample", 157.0, oy, SAMPLE_FILL, (0.11, 0.15, 0.12),
        "w", "feature", "i", model["B_fs_cols"], model["s_cone_idx"], model["s_cone_radii"],
    )
    items += [group("A_feature_cone", feature), group("A_sample_cone", sample)]
    return layer("layer_panelA", "Panel A", items)


def panel_b(y0, model):
    # A -> B vertical normalization arrows sit right above y0 (clearing orthant arrows in Panel A)
    oy = y0 + 25.0  # plane top edge at oy - 18.8 = y0 + 6.2 -> 1.8 mm below header boxes
    items = [
        # Single vertical normalization arrows on left and right
        arrow("AB_norm_rows_arrow", [(23.0, y0 - 7.4), (23.0, y0 - 0.5)]),
        text("AB_norm_rows_l1", 25.0, y0 - 4.7, "**Row normalization**", T52, "start"),
        text("AB_norm_rows_l2", 25.0, y0 - 1.9, "V_{ss} = D_{r}^{−1} Ṽ  (rows sum to 1)", T5, "start", colour=MUTED),
        arrow("AB_norm_cols_arrow", [(157.0, y0 - 7.4), (157.0, y0 - 0.5)]),
        text("AB_norm_cols_l1", 155.0, y0 - 4.7, "**Column normalization**", T52, "end"),
        text("AB_norm_cols_l2", 155.0, y0 - 1.9, "V_{fs} = Ṽ D_{c}^{−1}  (columns sum to 1)", T5, "end", colour=MUTED),
        # Panel B header and side labels (compactly seated above the tilted planes)
        panel_letter("B", 2.0, y0 + 3.0),
        box("B_title_feature", 10.5, y0 + 0.2, 25.0, 4.2,
            ["**Feature simplex**"], T52, bold=False, colours=["#1a1a1a"]),
        box("B_title_sample", 144.5, y0 + 0.2, 25.0, 4.2,
            ["**Sample simplex**"], T52, bold=False, colours=["#1a1a1a"]),
        # Shared central statement
        rect("B_center_box", CENTER_LEFT, y0 + 4.4, CENTER_WIDTH, 17.6,
             BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("B_center_l1", CENTER_MID, y0 + 8.7,
             "**Normalization moves each cloud onto a simplex plane**", CENTER_TITLE_SIZE),
        text("B_center_l2", CENTER_MID, y0 + 14.4,
             "D_{r} V_{ss} = Ṽ = V_{fs} D_{c}", CENTER_EQUATION_SIZE),
        text("B_center_l3", CENTER_MID, y0 + 19.3,
             "With unequal totals, generally not proportional, but linked by **r** and **c**",
             CENTER_NOTE_SIZE, colour=MUTED),
        # Vertically stacked footers placed strictly below the orthant arrows
        text("B_feature_footer_l1", 2.0, oy + 7.4,
             "Dots: normalized features", T5, "start", colour=MUTED),
        text("B_feature_footer_l2", 2.0, oy + 9.6,
             f"Corners: rows of H{TILDE}", T5, "start", colour=MUTED),
        text("B_sample_footer_l1", 157.5, oy + 7.4,
             "Dots: normalized samples", T5, "start", colour=MUTED),
        text("B_sample_footer_l2", 157.5, oy + 9.6,
             f"Corners: columns of W{TILDE}", T5, "start", colour=MUTED),
    ]
    feature = tilted_simplex_3d(
        "B_feature", 23.0, oy, FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY,
        FEATURE_TEXT, "h", "sample", "j", model["B_ss"],
    )
    sample = tilted_simplex_3d(
        "B_sample", 157.0, oy, SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY,
        SAMPLE_TEXT, "w", "feature", "i", model["B_fs_cols"],
    )
    items += [group("B_feature_simplex", feature), group("B_sample_simplex", sample)]
    return layer("layer_panelB", "Panel B", items)


def panel_c(y0, model):
    # Central arrow from Panel B (Ṽ) into Panel C top SVD box
    top = y0 + 20.6
    w, h = 37.5, 30.2

    # Shared isotropic scale so both realizable coupled triangles fill their sheets cleanly
    f_verts_2d = [(row[1], row[2]) for row in model["X"]]
    s_verts_2d = [(model["Omega"][1][c], model["Omega"][2][c]) for c in range(3)]
    f_pts_2d = [(row[1], row[2]) for row in model["F_proj"]]
    s_pts_2d = [(row[1], row[2]) for row in model["S_proj_cols"]]

    # Compute common isotropic scale leaving comfortable margins for labels & mini-tables
    all_u = [u for u, _ in f_verts_2d + s_verts_2d]
    all_v = [v for _, v in f_verts_2d + s_verts_2d]
    span_u = max(all_u) - min(all_u)
    span_v = max(all_v) - min(all_v)
    scale = min(22.5 / span_u, 20.0 / span_v)

    # Center each sheet's (0, 0) axis crossing so vertices sit comfortably inside its frame
    # while leaving the bottom-right corner clear for the mini-table.
    def compute_origin(x0, verts):
        us = [u for u, _ in verts]
        vs = [v for _, v in verts]
        u_mid = 0.5 * (min(us) + max(us))
        v_mid = 0.5 * (min(vs) + max(vs))
        cx = x0 + 0.42 * w - scale * u_mid
        cy = top + 0.46 * h + scale * v_mid
        return cx, cy

    cx_f, cy_f = compute_origin(5.2, f_verts_2d)
    cx_s, cy_s = compute_origin(135.5, s_verts_2d)

    # Vertex label offsets: corner 1 sits in upper-right (+dim2, +dim3), corner 3 upper-left,
    # corner 2 lower-left -> clean outward offsets with zero axis or mini-table collisions.
    def smart_offsets(verts):
        return [
            (1.3, -0.4, "start"),   # corner 1 (upper-right)
            (-1.2, 1.8, "end"),     # corner 2 (lower-left)
            (-1.2, -0.8, "end"),    # corner 3 (upper-left)
        ]

    x_inset = ones_matrix("C_X", "X", 29.8, top + 20.6, 2.80, "column", "x", "ψ")
    omega_inset = ones_matrix("C_Omega", "Ω", 159.8, top + 20.6, 2.80, "row", "ω", "φ")

    feature = projection_sheet(
        "C_feature", 5.2, top, w, h, cx_f, cy_f, scale,
        FEATURE_FILL, FEATURE_STROKE, FEATURE_OPACITY, FEATURE_TEXT,
        "ψ", "x", f_verts_2d, f_pts_2d, smart_offsets(f_verts_2d), x_inset,
    )
    sample = projection_sheet(
        "C_sample", 135.5, top, w, h, cx_s, cy_s, scale,
        SAMPLE_FILL, SAMPLE_STROKE, SAMPLE_OPACITY, SAMPLE_TEXT,
        "φ", "ω", s_verts_2d, s_pts_2d, smart_offsets(s_verts_2d), omega_inset,
    )

    link_top = top + 9.2
    arrow_y = link_top + 8.8
    link_box = group("C_link_block", [
        rect("C_link_frame", CENTER_LEFT, link_top, CENTER_WIDTH, 17.6,
             "#ffffff", "#8c8c8c", LINE, rx=0.8),
        text("C_link_title", CENTER_MID, link_top + 4.3,
             "**Linked dual-simplex equation**", CENTER_TITLE_SIZE),
        text("C_link_equation", CENTER_MID, link_top + 10.0,
             "Ω M X = Φ Ṽ Ψ^{T} = Σ_{k}", CENTER_EQUATION_SIZE),
        text("C_link_gloss", CENTER_MID, link_top + 14.9,
             f"X = H{TILDE}Ψ^{{T}};  Ω = ΦW{TILDE};  Σ_{{k}}: diag. top-k singular values",
             CENTER_NOTE_SIZE, colour=MUTED),
        arrow("C_link_feature", [(CENTER_LEFT - 0.5, arrow_y), (44.6, arrow_y)]),
        arrow("C_link_sample", [(CENTER_RIGHT + 0.5, arrow_y), (134.8, arrow_y)]),
    ])

    # Vertical projection lines placed symmetrically clear of ψ3 (~x=22) and φ3 (~x=152)
    left_ax_x = 29.0
    right_ax_x = 158.0
    join_y = y0 + 8.8

    items = [
        panel_letter("C", 2.0, y0 + 2.8),
        # Central downward arrow from Panel B's Ṽ box into Panel C's Z SVD box
        arrow("BC_center_arrow", [(CENTER_MID, y0 - 14.7), (CENTER_MID, y0 + 0.5)]),
        # Top SVD box
        rect("C_header_box", CENTER_LEFT, y0 + 0.8, CENTER_WIDTH, 15.6,
             BOX_FILL, BOX_STROKE, LINE, rx=0.8),
        text("C_hdr_l1", CENTER_MID, y0 + 4.9,
             "**One SVD of Z gives coordinates for both simplex planes**", CENTER_TITLE_SIZE),
        text("C_hdr_l2", CENTER_MID, y0 + 9.7,
             "Z = D_{r}^{−1/2} Ṽ D_{c}^{−1/2} = S^{T} Σ R", CENTER_EQUATION_SIZE,
             note="  (marginal-weighted SVD)"),
        text("C_hdr_l3", CENTER_MID, y0 + 14.0,
             "Ψ = R_{1..k,*} D_{c}^{−1/2};   Φ = S_{1..k,*} D_{r}^{−1/2}", CENTER_EQUATION_SIZE,
             note="  (projection matrices)"),
        # Left projection path: normalized features V_ss downward + Ψ joining from Z box
        arrow("C_map_feature_arrow", [(left_ax_x, y0 - 0.8), (left_ax_x, y0 + 16.0)]),
        arrow("C_psi_feed", [(CENTER_LEFT - 0.3, join_y), (left_ax_x + 0.5, join_y)]),
        text("C_psi_label", 37.8, join_y - 1.3, "**Ψ**", T58, colour="#1a1a1a"),
        text("C_map_feature_l1", left_ax_x - 2.0, y0 + 6.4, "**V_{ss} Ψ^{T}**", T55, "end"),
        text("C_map_feature_l2", left_ax_x - 2.0, y0 + 9.3, "coordinates (ψ_{2}, ψ_{3})", T5, "end", colour=MUTED),
        # Right projection path: normalized samples V_fs downward + Φ joining from Z box
        arrow("C_map_sample_arrow", [(right_ax_x, y0 - 0.8), (right_ax_x, y0 + 16.0)]),
        arrow("C_phi_feed", [(CENTER_RIGHT + 0.3, join_y), (right_ax_x - 0.5, join_y)]),
        text("C_phi_label", 145.8, join_y - 1.3, "**Φ**", T58, colour="#1a1a1a"),
        text("C_map_sample_l1", right_ax_x + 2.0, y0 + 6.4, "**Φ V_{fs}**", T55, "start"),
        text("C_map_sample_l2", right_ax_x + 2.0, y0 + 9.3, "coordinates (φ_{2}, φ_{3})", T5, "start", colour=MUTED),
        group("C_feature_projection", feature),
        group("C_sample_projection", sample),
        link_box,
    ]
    return layer("layer_panelC", "Panel C", items), scale


# ---------------------------------------------------------------- Panel D (seed-1000 verified CSV)
def read_projections():
    with (HERE / "panelC" / "coordinates.csv").open() as handle:
        rows = list(csv.DictReader(handle))
    return [(row["marginal"], row["simplex"], row["type"], row["id"],
             float(row["dim2"]), float(row["dim3"]))
            for row in rows]


def data_plot(prefix, x, y, rows, limit, tick, fill, opacity, axis):
    size = 19.6

    def project(u, v):
        return (x + size * (0.5 + u / (2 * limit)), y + size * (0.5 - v / (2 * limit)))

    vert_rows = [(rid, u, v) for kind, rid, u, v in rows if kind == "vertex"]
    vert_rows.sort(key=lambda item: int(re.search(r"(\d+)$", item[0]).group(1)))
    vertices = [project(u, v) for _, u, v in vert_rows]
    triangle = "M " + " L ".join(f"{u:.4f},{v:.4f}" for u, v in vertices) + " Z"

    items = [
        rect(f"{prefix}_plane_bg", x + 0.3, y + 0.3, size - 0.6, size - 0.6,
             fill, "none", THIN, extra=";fill-opacity:0.04"),
        path(f"{prefix}_triangle_fill", triangle, "none", LINE, fill, f";fill-opacity:{opacity}"),
        arrow(f"{prefix}_axis_x", [(x, y + size), (x + size + 0.7, y + size)], size=0.75),
        arrow(f"{prefix}_axis_y", [(x, y + size), (x, y - 0.7)], size=0.75),
        text(f"{prefix}_axis_x_label", x + size / 2, y + size + 5.1, f"{axis}_{{2}}", T5),
        text(f"{prefix}_axis_y_label", x - 1.4, y + 0.4, f"{axis}_{{3}}", T5, "end"),
    ]
    for i, value in enumerate((-tick, 0, tick)):
        tx, ty = project(value, value)
        label = f"{value:g}".replace("-", "\u2212")
        items += [
            path(f"{prefix}_x_tick_{i}", f"M {tx:.3f},{y + size:.3f} v 0.65", ARROW, THIN),
            path(f"{prefix}_y_tick_{i}", f"M {x:.3f},{ty:.3f} h -0.65", ARROW, THIN),
            text(f"{prefix}_x_tick_label_{i}", tx, y + size + 2.6, label, T5),
            text(f"{prefix}_y_tick_label_{i}", x - 1.0, middle(ty, T5), label, T5, "end"),
        ]

    dot_elements = []
    pt_idx = 0
    for kind, rid, u, v in rows:
        if kind != "point":
            continue
        pt_idx += 1
        px, py = project(u, v)
        dot_elements.append(
            f'<circle id="{prefix}_point_{pt_idx}" cx="{px:.4f}" cy="{py:.4f}" r="0.12" '
            f'style="fill:{GREY};fill-opacity:0.58"/>'
        )
    items.append(group(f"{prefix}_dots", dot_elements))
    items.append(path(f"{prefix}_triangle_outline", triangle, "#262626", LINE,
                      extra=";stroke-dasharray:0.85,0.55"))
    return group(prefix, items)


def panel_d(y0, rows):
    items = [
        panel_letter("D", 2.0, y0 + 2.8),
        text("D_scaling_input", 34.4, y0 + 6.4, "V + feasible (**r**, **c**)", T62),
        arrow("D_scaling_arrow", [(52.0, y0 + 5.6), (94.0, y0 + 5.6)]),
        text("D_scaling_method", 73.0, y0 + 4.0, "Sinkhorn–Knopp algorithm", T52),
        text("D_scaling_find", 73.0, y0 + 8.7, "Find D_{a} and D_{b}", T5, colour="#333333"),
        text("D_scaling_output", 127.6, y0 + 6.4,
             "D_{a} V D_{b} = Ṽ with row sums **r** and column sums **c**", T62),
    ]
    headings = [
        ("Uniform", ["**Uniform marginals** (used in Fig. 1)", "equal totals: r_{i} = 1/m, c_{j} = 1/n"]),
        ("Expression", ["**Expression marginals** (grand-total scaling)", "observed totals: Ṽ = V/T (classical CA)"]),
        ("Random", ["**Random feasible marginals**", "positive random totals (**r**, **c**)"]),
    ]
    spaces = [
        ("feature", "Feature simplex", FEATURE_FILL, FEATURE_OPACITY, "ψ", 0.5),
        ("sample", "Sample simplex", SAMPLE_FILL, SAMPLE_OPACITY, "φ", 0.2),
    ]
    limits = {
        space: 1.15 * max(max(abs(u), abs(v)) for _, simplex, _, _, u, v in rows if simplex == space)
        for space, *_ in spaces
    }
    for i, (marginal, heading_lines) in enumerate(headings):
        x = 2.0 + i * 60.0
        prefix = f"D_{marginal.lower()}"
        items.append(box(f"{prefix}_heading", x, y0 + 11.4, 56.0, 6.2, heading_lines,
                         size=T52, bold=False, colours=["#1a1a1a", MUTED]))
        for j, (space, label, colour, opacity, axis, tick) in enumerate(spaces):
            plot_x = x + 5.6 + j * 28.4
            pts = [(kind, rid, u, v) for choice, sp, kind, rid, u, v in rows
                   if choice == marginal and sp == space]
            items += [
                text(f"{prefix}_{space}_title", plot_x + 9.8, y0 + 20.6, label, T52, bold=True),
                data_plot(f"{prefix}_{space}", plot_x, y0 + 22.2, pts, limits[space], tick,
                          colour, opacity, axis),
            ]
    by = y0 + 48.6
    items += [
        path("D_shared_bracket", f"M 6,{by - 1.2:.3f} L 6,{by:.3f} L 174,{by:.3f} L 174,{by - 1.2:.3f}",
             "#595959", THIN),
        text("D_shared_note", 90.0, by + 3.0,
             "**The link** (Ω M X = Σ_{k}) **holds for every positive scaling**",
             T52, colour="#1a1a1a"),
    ]
    return layer("layer_panelD", "Panel D", items)


# ---------------------------------------------------------------- Panel E (Workflow)
def panel_e(y0):
    top, h = y0 + 5.4, 9.6
    xs = [33.0, 62.0, 97.5, 128.5]
    widths = [24.5, 31.0, 26.5, 18.0]
    mid = top + h / 2
    cell = 1.50
    items = [
        panel_letter("E", 2.0, y0 + 2.8),
        text("E_heading", 7.2, y0 + 2.8, "**Generalized DualSimplex workflow**", T6, "start"),
        text("E_data_label", 3.2 + 2.5 * cell, top - 0.1, "V (data)", T55, bold=True),
        matrix("E_data_grid", s.log_colours(s.V), 3.2, top + 0.6, cell, THIN),
        text("E_plus", 13.8, middle(mid + 0.2, T65), "+", T65),
        text("E_marginal_label", 21.0, mid - 1.0, "Target totals", T55),
        text("E_marginal_symbols", 21.0, middle(mid + 1.0, T6), "(**r**, **c**)", T6),
        arrow("E_arrow_in", [(28.5, mid), (xs[0] - 0.3, mid)]),
    ]
    steps = [
        ("scale", ["**Scale to target**", "**totals** (**r**, **c**)"]),
        ("planes", ["**Weight by totals &**", "**estimate planes**"]),
        ("corners", ["**Fit linked corners**", "(Ω, X)"]),
        ("reverse", ["**Undo**", "**scaling**"]),
    ]
    items += [box(f"E_step_{name}", x, top, w, h, lines, size=T58, bold=False)
              for x, w, (name, lines) in zip(xs, widths, steps)]
    items += [arrow(f"E_arrow_{i}", [(xs[i - 1] + widths[i - 1] + 0.4, mid), (xs[i] - 0.3, mid)])
              for i in range(1, len(xs))]
    last_edge = xs[-1] + widths[-1]
    ex, ew, eh = last_edge + 5.5, 25.5, 13.2
    ey = mid - 6.1
    w_x, h_x = ex + 3.2, ex + 14.3
    w_top = ey + 3.3
    h_top = w_top + 1.5 * cell
    items += [
        arrow("E_arrow_out", [(last_edge + 0.4, mid), (ex - 0.3, mid)]),
        text("E_estimate_title", ex + ew / 2, ey - 1.0, "Estimate", T58, bold=True),
        rect("E_estimate_frame", ex, ey, ew, eh, "none", "#666666", LINE, extra=";stroke-dasharray:0.65,0.45"),
        text("E_estimate_W_label", w_x + 1.5 * cell, ey + 2.4, "Ŵ", T58, bold=False),
        text("E_estimate_H_label", h_x + 2.5 * cell, ey + 2.4, "Ĥ", T58, bold=False),
        matrix("E_estimate_W", s.rank_colours(s.W, s.W_COLOUR), w_x, w_top, cell, THIN),
        text("E_estimate_times", ex + 11.0, middle(w_top + 3.0 * cell, T7), "×", T7),
        matrix("E_estimate_H", s.rank_colours(s.H, s.H_COLOUR), h_x, h_top, cell, THIN),
    ]
    return layer("layer_panelE", "Panel E", items)


def build_document(model, rows):
    layer_c, c_scale = panel_c(79.0, model)
    body = "\n".join([
        layer("layer_page", "Page", [rect("page_white", 0, 0, WIDTH, HEIGHT, "#ffffff")]),
        panel_a(0.0, model),
        panel_b(41.8, model),
        layer_c,
        panel_d(132.8, rows),
        panel_e(187.2),
    ])
    svg = (f'<?xml version="1.0" encoding="UTF-8"?>\n'
           f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:inkscape="http://www.inkscape.org/namespaces/inkscape" '
           f'id="figure2_cone_draft" width="{WIDTH:.0f}mm" height="{HEIGHT:.0f}mm" '
           f'viewBox="0 0 {WIDTH:.0f} {HEIGHT:.0f}" version="1.1">\n'
           f'<title id="figure2_cone_draft_title">Figure 2 (5-panel cone-to-simplex comparison draft)</title>\n'
           f'{body}\n</svg>\n')
    return svg, c_scale


def main():
    out_svg = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "figure2-cone-draft.svg"
    if out_svg.resolve() == (HERE / "figure2.svg").resolve():
        raise SystemExit("Refusing to overwrite hand-edited master figure2.svg.")

    model = build_synthetic_model(seed=20261215)
    rows = read_projections()
    svg, c_scale = build_document(model, rows)
    out_svg.write_text(svg, encoding="utf-8")

    # Save exact synthetic summary for independent review & caption provenance
    summary_path = HERE / "cone_draft_data.json"
    summary_payload = {
        "seed": model["seed"],
        "m": model["m"],
        "n": model["n"],
        "mu": model["mu"],
        "sigma": model["sigma"],
        "X": model["X"],
        "Omega": model["Omega"],
        "panel_c_isotropic_scale_mm_per_unit": c_scale,
        "cone_subset_counts": {"features": len(model["f_cone_idx"]), "samples": len(model["s_cone_idx"])},
        "invariants": model["invariants"],
    }
    summary_path.write_text(json.dumps(summary_payload, indent=2) + "\n", encoding="utf-8")

    inv = model["invariants"]
    print(f"Wrote {out_svg} ({WIDTH:.0f} x {HEIGHT:.0f} mm) and {summary_path}")
    print(f"Synthetic factorization: m={model['m']}, n={model['n']}, seed={model['seed']}")
    print(f"  M = diag({', '.join(f'{v:.6f}' for v in model['mu'])})  (sum={sum(model['mu']):.12f})")
    print(f"  Sigma_3 = diag({', '.join(f'{v:.6f}' for v in model['sigma'])})")
    print(f"  sum(V_tilde)={inv['sum_V_tilde']:.15f}, min(V_tilde)={inv['min_V_tilde']:.3e}")
    print(f"  r range=[{inv['r_range'][0]:.3e}, {inv['r_range'][1]:.3e}], "
          f"c range=[{inv['c_range'][0]:.3e}, {inv['c_range'][1]:.3e}]")
    print(f"  max |Z - S_k^T Sigma_k R_k| = {inv['max_Z_svd_err']:.3e}")
    print(f"  max |Omega M X - Sigma_3|   = {inv['max_OMX_Sigma_err']:.3e}")
    print(f"  max |Phi V_tilde Psi^T - Sigma_3| = {inv['max_PhiVPsi_Sigma_err']:.3e}")
    print(f"  max |F_proj - B_ss X| = {inv['max_F_proj_err']:.3e}, max |S_proj - Omega B_fs| = {inv['max_S_proj_err']:.3e}")
    print(f"  min(X X^T) = {inv['min_XXt']:.6f} (>= 0),  min(Omega^T Omega) = {inv['min_OmegaT_Omega']:.6f} (>= 0)")
    print(f"  X = {[[round(v, 4) for v in row] for row in model['X']]}")
    print(f"  Omega = {[[round(v, 4) for v in row] for row in model['Omega']]}")
    print(f"  Panel C shared isotropic scale = {c_scale:.3f} mm/unit")
    print(f"  Feature weighted mean = {[f'{v:.2e}' for v in inv['feature_weighted_mean']]}, "
          f"cov = {[[f'{v:.5f}' for v in r_] for r_ in inv['feature_weighted_cov']]}")
    print(f"  Sample  weighted mean = {[f'{v:.2e}' for v in inv['sample_weighted_mean']]}, "
          f"cov = {[[f'{v:.5f}' for v in r_] for r_ in inv['sample_weighted_cov']]}")
    print(f"  sigma_2^2, sigma_3^2  = {[f'{v:.5f}' for v in inv['sigma_sq']]}")


if __name__ == "__main__":
    main()

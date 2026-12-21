Independent committee review in /workspace/dual_simplex_functional/general_dual_simplex_manuscript, PASEO_WORKSPACE_ID=wks_abf130d2b9ce4603. Read README.md first, then figure/fig2/README.md. Directly open figure/fig2/figure2_C_simple.png (current review version, master figure/fig2/figure2_C_simple.svg), figure/fig2/figure2_A_simple.png and figure/fig2/figure2_B_simple.png (matching SVG masters), figure/extra/rnaseq_gene_view/fig4_weighted.png, and figure/fig2/backup_20261218/figure2-cone-draft.png (D only). Original references:
Kleverov 2e /home/paseo/.paseo/paseo-attachments/39914a3eb491270adc3cb2b178081c9c7090deae2704efdf811e8202020fcc98.png
User hand sketch /home/paseo/.paseo/paseo-attachments/b7d8b0ec9efc44980c3a84545f3f5730bf4b8656ad7e8ba747608c3d6c8e7ebd.png

User's feedback verbatim:

Looks better, but still something missing:
  1) The sample_n and feature_m coordinates are dropped. I use them to indicate high dimensional space.
  2) Why Vss D_c^-1/2 and  D_r^-1/2 Vfs? They are confusing.
  3) The sqrt(cT) and sqrt(rT) do not convey the message the first dimension is constant.
  4) x and omega leble in the ambient space is misleading. I prefer my design, h~ = x Psi D_c if space allow.
  5) I will drop the center title "Same first coordinate" because it is unclear.
Please send the current version and my feedback to the committee.

Give a concise drawable solution respecting the tilted ambient views and full center equation box, dropping the headline. Address all five. Check what is actually drawn and whether unweighted profiles + a local translated normal and a constant-coordinate annotation would work, compared with keeping weighted axes. Specify the normal, its placement, projection and corner notation for general T without confusing spaces. No CA credit. V = WH and V_obs perturbed. No new calculations or delegation.

Also consider user's recorded 2D rationale (todo.md and latest decision log via script/decision-log.py): "As for random marginals in 2D, the main message is to show simplex structures are still recognizable under random scaling, which is no difference." Reassess retaining the archived Random pair by this criterion, avoid implying identical geometry. Keep your answer under 450 words.

Analysis only. Do not edit files, write code or run experiments. Read-only inspection of supplied sources and existing results is permitted. State which visual materials you actually opened and identify any unavailable evidence.

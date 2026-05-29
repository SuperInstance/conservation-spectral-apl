#!/usr/bin/env apl
⍝ ============================================================
⍝ laplacian.apl — Graph Laplacian Construction
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ The Laplacian is THE fundamental operator in spectral graph theory.
⍝ L = D - W where:
⍝   W = adjacency/weight matrix
⍝   D = diagonal degree matrix (row sums of W)
⍝
⍝ In APL, this is naturally an array operation.
⍝

⍝ ─── Unnormalized Laplacian: L = D - W ───────────────────────
⍝ D is the diagonal matrix of row sums
⍝ One-liner: create identity matrix × degree vector, subtract W

    ∇ L ← LAPLACIAN W
      ⍝ Build graph Laplacian from weight matrix W
      ⍝ L = D - W, where D = diag(+⌿W) = diag of column sums
      ⍝
      ⍝ (⍴W)[1] gives number of rows = n
      ⍝ ⍳n generates 1..n
      ⍝ ∘.= builds identity matrix
      ⍝ (+/W) gives row sums (degree vector)
      ⍝ ∘.× with identity gives diagonal matrix
      ⍝ Subtract W to get L
      L ← ((⍳(⍴W)[1])∘.=⍳(⍴W)[1])∘.×(+/W) - W
    ∇

⍝ ─── Normalized (Symmetric) Laplacian: L_norm = I - D^{-1/2} W D^{-1/2} ─
    ∇ L ← LAPLACIAN_NORM W
      ⍝ Symmetric normalized Laplacian
      ⍝ L = I - D^{-1/2} W D^{-1/2}
      n ← (⍴W)[1]
      D ← (+/W)                    ⍝ degree vector
      D_inv_sqrt ← ÷(D*0.5) ⊣ D ← D + D=0  ⍝ handle zero degrees
      S ← (D_inv_sqrt ∘.× D_inv_sqrt) × W    ⍝ D^{-1/2} W D^{-1/2}
      L ← (⍳n)∘.=⍳n) - S         ⍝ I - normalized adjacency
    ∇

⍝ ─── Random Walk Laplacian: L_rw = I - D^{-1}W ─────────────
    ∇ L ← LAPLACIAN_RW W
      ⍝ Random walk normalized Laplacian
      ⍝ L = I - D^{-1} W
      n ← (⍴W)[1]
      D ← (+/W)
      D_inv ← ÷D ⊣ D ← D + D=0
      L ← ((⍳n)∘.=⍳n) - D_inv ∘.× W
    ∇

⍝ ─── Demo ───────────────────────────────────────────────────
    ⍝ Example: 4-vertex path graph  1 - 2 - 3 - 4
    ⍝ W = 0 1 0 0
    ⍝     1 0 1 0
    ⍝     0 1 0 1
    ⍝     0 0 1 0

    W_PATH ← 4 4 ⍴ 0 1 0 0  1 0 1 0  0 1 0 1  0 0 1 0
    L_PATH ← LAPLACIAN W_PATH

    ⎕ ← 'Weight matrix W:'
    ⎕ ← W_PATH
    ⎕ ← ''
    ⎕ ← 'Laplacian L = D - W:'
    ⎕ ← L_PATH
    ⎕ ← ''
    ⎕ ← 'Row sums (should all be 0 — Laplacian property):'
    ⎕ ← +/L_PATH
    ⎕ ← ''
    ⎕ ← 'Expected: 1 -1  0  0 / -1  2 -1  0 /  0 -1  2 -1 /  0  0 -1  1'

#!/usr/bin/env apl
⍝ ============================================================
⍝ spectral_gap.apl — Spectral Gap Detection
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ The spectral gap is the largest gap between consecutive eigenvalues.
⍝ It reveals the "natural" number of clusters in a graph.
⍝ A large gap between eigenvalues k and k+1 suggests k clusters.
⍝
⍝ In APL, this is almost embarrassingly simple.
⍝

⍝ ─── Spectral gap: ONE-LINER ────────────────────────────────
⍝ Maximum gap between consecutive eigenvalues
⍝ gaps = (1 ↓ λ) - (¯1 ↓ λ)   ← pairwise differences
⍝ spectral_gap = ⌈/gaps        ← maximum
⍝ 
⍝ Combined: ⌈/2 -/ λ

    ∇ gap ← SPECTRAL_GAP eigenvalues
      ⍝ Largest gap between consecutive eigenvalues
      ⍝ ONE-LINER: ⌈/(1↓eigenvalues) - (¯1↓eigenvalues)
      gap ← ⌈/ (1 ↓ eigenvalues) - (¯1 ↓ eigenvalues)
    ∇

⍝ ─── Gap location (which gap is the spectral gap?) ─────────
    ∇ result ← GAP_LOCATION eigenvalues;gaps;idx
      ⍝ Find the spectral gap and its location
      ⍝ Returns: (gap_value gap_index)
      gaps ← (1 ↓ eigenvalues) - (¯1 ↓ eigenvalues)
      idx ← (gaps ⍳ ⌈/gaps)    ⍝ index of maximum gap
      result ← (⌈/gaps) idx
    ∇

⍝ ─── Number of natural clusters ─────────────────────────────
    ∇ k ← N_CLUSTERS eigenvalues;gaps;idx
      ⍝ Estimate number of clusters from spectral gap
      ⍝ The spectral gap after eigenvalue k suggests k clusters
      gaps ← (1 ↓ eigenvalues) - (¯1 ↓ eigenvalues)
      idx ← gaps ⍳ ⌈/gaps      ⍝ gap location (0-indexed in gaps)
      k ← idx + 1               ⍝ number of eigenvalues below the gap
    ∇

⍝ ─── All gaps (for visualization) ──────────────────────────
    ∇ gaps ← ALL_GAPS eigenvalues
      ⍝ All consecutive eigenvalue gaps
      gaps ← (1 ↓ eigenvalues) - (¯1 ↓ eigenvalues)
    ∇

⍝ ─── Algebraic connectivity (2nd smallest eigenvalue) ──────
    ∇ ac ← ALGEBRAIC_CONNECTIVITY eigenvalues
      ⍝ λ₂ — the Fiedler value
      ⍝ Measures how well-connected the graph is
      ac ← eigenvalues[2]       ⍝ 2nd smallest (1-indexed in APL)
    ∇

⍝ ─── Demo ───────────────────────────────────────────────────
    ⍝ Two disconnected triangles (should have gap after λ₂)
    ⍝ Triangle 1: vertices 1-2-3
    ⍝ Triangle 2: vertices 4-5-6
    ⍝ Connected by single edge 3-4
    
    W ← 6 6 ⍴ 0 1 1 0 0 0  1 0 1 0 0 0  1 1 0 1 0 0
    W ← W, 0 0 1 0 1 1  0 0 0 1 0 1  0 0 0 1 1 0
    L ← ((⍳6)∘.=⍳6)∘.×(+/W) - W
    
    ⎕ ← 'Two triangles connected by bridge edge:'
    ⎕ ← 'Laplacian:'
    ⎕ ← L
    ⎕ ← ''
    
    eigen ← L EIGENDECOMP 6
    evals ← 1 ⊃ eigen
    
    ⎕ ← 'Eigenvalues:'
    ⎕ ← evals
    ⎕ ← ''
    ⎕ ← 'Spectral gap:'
    ⎕ ← SPECTRAL_GAP evals
    ⎕ ← ''
    ⎕ ← 'Gap location:'
    ⎕ ← GAP_LOCATION evals
    ⎕ ← ''
    ⎕ ← 'Estimated clusters:'
    ⎕ ← N_CLUSTERS evals
    ⎕ ← 'Algebraic connectivity (λ₂):'
    ⎕ ← ALGEBRAIC_CONNECTIVITY evals

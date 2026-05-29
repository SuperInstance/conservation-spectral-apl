#!/usr/bin/env apl
⍝ ============================================================
⍝ cheeger.apl — Cheeger Constant Approximation
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ The Cheeger constant h(G) measures how "bottlenecked" a graph is.
⍝ It's the minimum, over all subsets S of vertices, of:
⍝   |∂S| / min(vol(S), vol(V\S))
⍝ where ∂S = edges crossing the cut, vol(S) = sum of degrees in S.
⍝
⍝ Computing exact Cheeger is NP-hard, but the Fiedler vector gives
⍝ a good approximation via Cheeger's inequality:
⍝   λ₂/2 ≤ h(G) ≤ √(2λ₂)
⍝
⍝ We approximate using the sign partition of the Fiedler vector.
⍝

⍝ ─── Cheeger constant from Fiedler vector ───────────────────
    ∇ h ← L CHEEGER_CONSTANT fiedler;n;S;cut;vol_S;vol_comp;total_vol
      ⍝ Approximate Cheeger constant using Fiedler vector sign partition
      ⍝ L: Laplacian, fiedler: Fiedler eigenvector
      
      n ← (⍴L)[1]
      
      ⍝ Partition: S = vertices where Fiedler < 0
      S ← fiedler < 0
      
      ⍝ Cut: edges crossing from S to complement
      ⍝ Weighted adjacency A = -L (off-diagonal)
      A ← -L
      ⍝ Zero the diagonal
      A ← A × (~ (⍳n)∘.=⍳n)
      
      ⍝ Cut = sum of A[i,j] where i∈S, j∉S
      cut ← +/ (,S ∘.× (~S)) × ,A
      
      ⍝ Volume of S = sum of degrees in S
      degrees ← 0 0 ⍉ L     ⍝ diagonal of L = degrees
      vol_S ← +/ S × degrees
      total_vol ← +/ degrees
      vol_comp ← total_vol - vol_S
      
      ⍝ Cheeger = cut / min(vol_S, vol_comp)
      min_vol ← vol_S ⌊ vol_comp
      
      :If min_vol < 1E¯15
        h ← 0
      :Else
        h ← cut ÷ min_vol
      :EndIf
    ∇

⍝ ─── Cheeger bounds from algebraic connectivity ────────────
    ∇ bounds ← CHEEGER_BOUNDS lambda2
      ⍝ Cheeger's inequality: λ₂/2 ≤ h(G) ≤ √(2λ₂)
      bounds ← (lambda2 ÷ 2) , ((2 × lambda2) * 0.5)
    ∇

⍝ ─── Sweep cut (threshold-based Cheeger optimization) ──────
    ∇ h ← L SWEEP_CHEEGER fiedler;n;order;sorted;A;degrees;best_h;threshold;S;cut;vol_S;vol_comp;min_vol;i
      ⍝ Better Cheeger approximation using sweep cut
      ⍝ Sort vertices by Fiedler value, try all prefixes
      
      n ← (⍴L)[1]
      
      ⍝ Sort Fiedler vector
      order ← ⍋ fiedler
      
      ⍝ Adjacency matrix (off-diagonal of -L)
      A ← -L × (~ (⍳n)∘.=⍳n)
      degrees ← 0 0 ⍉ L
      
      best_h ← 1E30
      
      ⍝ Try each prefix of sorted vertices
      :For i :In ⍳n-1
        S ← (⍳n) ∊ order[⍳i]
        
        ⍝ Cut size
        cut ← +/ (,S ∘.× (~S)) × ,A
        
        ⍝ Volumes
        vol_S ← +/ S × degrees
        vol_comp ← (+/ degrees) - vol_S
        min_vol ← vol_S ⌊ vol_comp
        
        :If min_vol > 1E¯15
          h_i ← cut ÷ min_vol
          :If h_i < best_h
            best_h ← h_i
          :EndIf
        :EndIf
      :EndFor
      
      h ← best_h
    ∇

⍝ ─── Conductance (generalized Cheeger for weighted graphs) ──
    ∇ phi ← L CONDUCTANCE S;n;A;cut;vol_S;vol_comp;degrees
      ⍝ Conductance of a given set S
      n ← (⍴L)[1]
      A ← -L × (~ (⍳n)∘.=⍳n)
      degrees ← 0 0 ⍉ L
      
      cut ← +/ (,S ∘.× (~S)) × ,A
      vol_S ← +/ S × degrees
      vol_comp ← (+/ degrees) - vol_S
      min_vol ← vol_S ⌊ vol_comp
      
      :If min_vol < 1E¯15
        phi ← 0
      :Else
        phi ← cut ÷ min_vol
      :EndIf
    ∇

⍝ ─── Demo ───────────────────────────────────────────────────
    ⍝ Barbell graph: two triangles connected by single edge
    W ← 6 6 ⍴ 0 1 1 0 0 0  1 0 1 0 0 0  1 1 0 1 0 0
    W ← W, 0 0 1 0 1 1  0 0 0 1 0 1  0 0 0 1 1 0
    L ← ((⍳6)∘.=⍳6)∘.×(+/W) - W
    
    eigen ← L EIGENDECOMP 6
    evals ← 1 ⊃ eigen
    vecs ← 2 ⊃ eigen
    fiedler ← vecs[;2]        ⍝ 2nd eigenvector (1-indexed)
    
    ⎕ ← 'Barbell graph eigenvalues:'
    ⎕ ← evals
    ⎕ ← ''
    ⎕ ← 'Fiedler vector:'
    ⎕ ← fiedler
    ⎕ ← ''
    ⎕ ← 'Cheeger constant (sign partition):'
    ⎕ ← L CHEEGER_CONSTANT fiedler
    ⎕ ← ''
    ⎕ ← 'Cheeger constant (sweep cut):'
    ⎕ ← L SWEEP_CHEEGER fiedler
    ⎕ ← ''
    ⎕ ← 'Cheeger bounds (λ₂/2, √2λ₂):'
    ⎕ ← CHEEGER_BOUNDS evals[2]

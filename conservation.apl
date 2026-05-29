#!/usr/bin/env apl
⍝ ============================================================
⍝ conservation.apl — Conservation Ratio Computation
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ Conservation ratio measures how well an attribute vector
⍝ aligns with the graph structure defined by the Laplacian.
⍝
⍝   ratio(a) = ||L a||² / ||a||²
⍝
⍝ This is the Rayleigh quotient — a fundamental quantity in
⍝ spectral analysis. Low ratio = conserved (smooth on graph).
⍝ High ratio = rapidly changing (potentially anomalous).
⍝

⍝ ─── Conservation ratio: ONE-LINER ──────────────────────────
⍝ ratio = (||L+.×a||²) ÷ (||a||²)
⍝ = (+/,(L+.×a)*2) ÷ (+/a*2)

    ∇ r ← L CONSERVATION_RATIO a
      ⍝ Conservation ratio (Rayleigh quotient) of attribute a under Laplacian L
      ⍝ ||L·a||² / ||a||²
      La ← L +.× a
      r ← (+/(,La)*2) ÷ (+/(,a)*2)
    ∇

⍝ ─── All eigenvector conservation ratios ────────────────────
    ∇ ratios ← L ALL_CONSERVATION eigen;vecs;a;n
      ⍝ Compute conservation ratio for each eigenvector against vertex attributes
      ⍝ eigen = (eigenvalues eigenvectors) from EIGENDECOMP
      
      vecs ← 2 ⊃ eigen       ⍝ eigenvector matrix
      n ← (⍴vecs)[1]          ⍝ number of vertices
      
      ⍝ For each eigenvector (column), compute Rayleigh quotient
      ⍝ This is just the eigenvalue itself (by definition!)
      ⍝ But we also compute it against the attribute vector
      
      ratios ← ⍬
      :For i :In ⍳(⍴vecs)[2]
        vec ← vecs[;i]
        La ← L +.× vec
        r ← (+/(,La)*2) ÷ (+/(,vec)*2)
        ratios ← ratios, r
      :EndFor
    ∇

⍝ ─── Gradient variance (alternative conservation metric) ───
⍝ Project attribute onto eigenvector, measure gradient variance
    ∇ var ← eigen GRADIENT_VAR attr;n;proj;grad;mean
      ⍝ Gradient variance of attribute projected onto eigenvector
      n ← ⍴attr
      
      ⍝ Projection: element-wise product
      proj ← attr × eigen
      
      ⍝ Gradient: consecutive differences
      grad ← (1 ↓ proj) - ¯1 ↓ proj
      
      ⍝ Variance of gradient
      mean ← (+/grad) ÷ n - 1
      var ← (+/(grad - mean)*2) ÷ n - 1
    ∇

⍝ ─── Full conservation analysis for all eigenvectors ────────
    ∇ report ← L CONSERVATION_ANALYSIS attr;eigen;vecs;n;ratios;grads;i;vec
      ⍝ Compute conservation ratios for all eigenvectors against attribute
      
      eigen ← L EIGENDECOMP 0   ⍝ all eigenvalues
      vecs ← 2 ⊃ eigen
      n ← (⍴vecs)[1]
      
      ratios ← ⍬
      grads ← ⍬
      
      :For i :In ⍳(⍴vecs)[2]
        vec ← vecs[;i]
        ⍝ Rayleigh quotient
        La ← L +.× vec
        r ← (+/(,La)*2) ÷ (+/(,vec)*2)
        ratios ← ratios, r
        ⍝ Gradient variance against attribute
        proj ← attr × vec
        grad ← (1 ↓ proj) - ¯1 ↓ proj
        gv ← (+/(grad - ((+/grad)÷n-1))*2) ÷ n-1
        grads ← grads, gv
      :EndFor
      
      report ← (1 ⊃ eigen) ratios grads  ⍝ eigenvalues, ratios, gradients
    ∇

⍝ ─── Demo ───────────────────────────────────────────────────
    ⍝ Path graph with smooth attribute (should have low ratio)
    W_PATH ← 4 4 ⍴ 0 1 0 0  1 0 1 0  0 1 0 1  0 0 1 0
    L_PATH ← ((⍳4)∘.=⍳4)∘.×(+/W_PATH) - W_PATH
    
    smooth ← 1 2 3 4          ⍝ smooth (conserved)
    rough ← 1 ¯1 1 ¯1         ⍝ oscillating (not conserved)
    
    ⎕ ← 'Conservation ratio (smooth attribute):'
    ⎕ ← L_PATH CONSERVATION_RATIO smooth
    ⎕ ← ''
    ⎕ ← 'Conservation ratio (rough attribute):'
    ⎕ ← L_PATH CONSERVATION_RATIO rough
    ⎕ ← ''
    ⎕ ← 'Smooth should be LOW, rough should be HIGH'

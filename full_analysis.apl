#!/usr/bin/env apl
⍝ ============================================================
⍝ full_analysis.apl — Complete Conservation Spectral Pipeline
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ This file ties together all modules into a complete analysis
⍝ pipeline: Laplacian → Eigendecomposition → Conservation ratios
⍈ Spectral gap → Cheeger constant → Report
⍝
⍝ In C this is ~500 lines. In APL, the core math is ~30 lines.
⍝

⍝ ─── Load components (in GNU APL, use )COPY or include inline) ─

⍝ === LAPLACIAN ===
    ∇ L ← LAPLACIAN W
      L ← ((⍳(⍴W)[1])∘.=⍳(⍴W)[1])∘.×(+/W) - W
    ∇

⍝ === POWER ITERATION ===
    ∇ result ← M POWER_IT v0;MAXITER;TOL;v;w;lambda;new_lambda;iter;nrm
      MAXITER ← 2000
      TOL ← 1E¯12
      v ← v0
      lambda ← 0
      :For iter :In ⍳MAXITER
        w ← M +.× v
        nrm ← (+/w*2) * 0.5
        →(nrm < 1E¯30) / PDONE
        v ← w ÷ nrm
        new_lambda ← +/v × M +.× v
        →(|new_lambda - lambda < TOL) / PCONV
        lambda ← new_lambda
      :EndFor
      →PDONE
     PCONV:
      lambda ← new_lambda
     PDONE:
      result ← lambda v
    ∇

    ∇ eigen ← L EIGENDECOMP k;n;shift;M;R;v0;result;lambda;vec;i;evals;evecs;order
      n ← (⍴L)[1]
      :If k = 0
        k ← n
      :EndIf
      shift ← ⌈/0 0 ⍉ L
      M ← (shift × (⍳n)∘.=⍳n) - L
      R ← M
      evals ← ⍬
      evecs ← ⍬
      :For i :In ⍳k
        v0 ← ÷(⍳n) + i
        result ← R POWER_IT v0
        lambda ← result[1]
        vec ← 1 ↓ result
        evals ← evals, (shift - lambda)
        :If i = 1
          evecs ← vec
        :Else
          evecs ← evecs, vec
        :EndIf
        R ← R - lambda × vec ∘.× vec
      :EndFor
      order ← ⍋evals
      evals ← evals[order]
      evecs ← ((k, n) ⍴ evecs)[order;]
      eigen ← evals evecs
    ∇

⍝ === CONSERVATION RATIO ===
    ∇ r ← L CONSERVATION_RATIO a
      La ← L +.× a
      r ← (+/(,La)*2) ÷ (+/(,a)*2)
    ∇

⍝ === SPECTRAL GAP ===
    ∇ gap ← SPECTRAL_GAP eigenvalues
      gap ← ⌈/ (1 ↓ eigenvalues) - (¯1 ↓ eigenvalues)
    ∇

⍝ === CHEEGER CONSTANT ===
    ∇ h ← L CHEEGER_CONSTANT fiedler;n;S;A;cut;degrees;vol_S;vol_comp;min_vol
      n ← (⍴L)[1]
      S ← fiedler < 0
      A ← -L × (~ (⍳n)∘.=⍳n)
      cut ← +/ (,S ∘.× (~S)) × ,A
      degrees ← 0 0 ⍉ L
      vol_S ← +/ S × degrees
      vol_comp ← (+/ degrees) - vol_S
      min_vol ← vol_S ⌊ vol_comp
      :If min_vol < 1E¯15
        h ← 0
      :Else
        h ← cut ÷ min_vol
      :EndIf
    ∇

⍝ ============================================================
⍝ FULL ANALYSIS — The pipeline
⍝ ============================================================
    ∇ report ← GRAPH_ANALYZE W;n;L;eigen;evals;vecs;fiedler;gap;cheeger;ratios;attrs;i
      ⍝ Complete spectral analysis of a graph
      ⍝ Input: weight matrix W
      ⍝ Output: structured report
      
      n ← (⍴W)[1]
      
      ⎕ ← '═══════════════════════════════════════════'
      ⎕ ← '  CONSERVATION SPECTRAL ANALYSIS (APL)'
      ⎕ ← '═══════════════════════════════════════════'
      ⎕ ← ''
      ⎕ ← 'Graph size: ', (⍕n), ' vertices'
      
      ⍝ Step 1: Build Laplacian
      L ← LAPLACIAN W
      ⎕ ← ''
      ⎕ ← 'Laplacian L = D - W:'
      ⎕ ← L
      
      ⍝ Step 2: Eigendecomposition
      eigen ← L EIGENDECOMP n
      evals ← 1 ⊃ eigen
      vecs ← 2 ⊃ eigen
      
      ⎕ ← ''
      ⎕ ← 'Eigenvalues (sorted ascending):'
      ⎕ ← evals
      
      ⍝ Step 3: Spectral gap
      gap ← SPECTRAL_GAP evals
      ⎕ ← ''
      ⎕ ← 'Spectral gap: ', ⍕gap
      
      ⍝ Step 4: Cheeger constant (from Fiedler vector)
      :If n ≥ 2
        fiedler ← vecs[;2]
        cheeger ← L CHEEGER_CONSTANT fiedler
        ⎕ ← 'Cheeger constant: ', ⍕cheeger
        ⎕ ← 'Fiedler vector: ', ⍕fiedler
      :EndIf
      
      ⍝ Step 5: Conservation ratios for each eigenvector
      ⎕ ← ''
      ⎕ ← 'Conservation ratios (Rayleigh quotients):'
      ratios ← ⍬
      :For i :In ⍳n
        vec ← vecs[;i]
        La ← L +.× vec
        r ← (+/(,La)*2) ÷ (+/(,vec)*2)
        ratios ← ratios, r
        ⎕ ← '  λ', (⍕i), ' = ', (⍕evals[i]), '  ratio = ', ⍕r
      :EndFor
      
      ⍝ Step 6: Algebraic connectivity
      :If n ≥ 2
        ⎕ ← ''
        ⎕ ← 'Algebraic connectivity (λ₂): ', ⍕evals[2]
      :EndIf
      
      ⎕ ← ''
      ⎕ ← '═══════════════════════════════════════════'
      ⎕ ← '  ANALYSIS COMPLETE'
      ⎕ ← '═══════════════════════════════════════════'
      
      report ← evals gap cheeger ratios
    ∇

⍝ ============================================================
⍝ DEMO: Run analysis on example graphs
⍝ ============================================================

    ⎕ ← ''
    ⎕ ← '╔══════════════════════════════════════════╗'
    ⎕ ← '║  Example 1: Path Graph (4 vertices)      ║'
    ⎕ ← '╚══════════════════════════════════════════╝'
    ⎕ ← ''
    
    W_PATH ← 4 4 ⍴ 0 1 0 0  1 0 1 0  0 1 0 1  0 0 1 0
    r1 ← GRAPH_ANALYZE W_PATH
    
    ⎕ ← ''
    ⎕ ← '╔══════════════════════════════════════════╗'
    ⎕ ← '║  Example 2: Barbell (2 triangles)        ║'
    ⎕ ← '╚══════════════════════════════════════════╝'
    ⎕ ← ''
    
    W_BELL ← 6 6 ⍴ 0 1 1 0 0 0  1 0 1 0 0 0  1 1 0 1 0 0
    W_BELL ← W_BELL, 0 0 1 0 1 1  0 0 0 1 0 1  0 0 0 1 1 0
    r2 ← GRAPH_ANALYZE W_BELL
    
    ⎕ ← ''
    ⎕ ← '╔══════════════════════════════════════════╗'
    ⎕ ← '║  Example 3: Complete Graph (4 vertices)  ║'
    ⎕ ← '╚══════════════════════════════════════════╝'
    ⎕ ← ''
    
    W_COMPLETE ← 4 4 ⍴ 0 1 1 1  1 0 1 1  1 1 0 1  1 1 1 0
    r3 ← GRAPH_ANALYZE W_COMPLETE

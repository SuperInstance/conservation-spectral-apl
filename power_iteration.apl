#!/usr/bin/env apl
⍝ ============================================================
⍝ power_iteration.apl — Eigendecomposition via Power Method
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ Power iteration finds the dominant eigenvector of a matrix.
⍝ With deflation, we can find all eigenvalues.
⍝
⍝ For the Laplacian (positive semidefinite), smallest eigenvalue = 0.
⍝ We shift: M = shift*I - L, then find largest of M.
⍝ Eigenvalue of L = shift - eigenvalue of M.
⍝

⍝ ─── Single power iteration step ─────────────────────────────
⍝ v_new = M +.× v; then normalize
⍝ In one line: normalize(M +.× v) = (M+.×v) ÷ ((+/(M+.×v)*2)*0.5)

    ∇ v_new ← STEP M;v;w;nrm
      ⍝ One power iteration step (d/f syntax — see POWER_IT)
      ⍝ Defined inside POWER_IT as a nested operation
    ∇

⍝ ─── Full power iteration ───────────────────────────────────
    ∇ result ← M POWER_IT v0;MAXITER;TOL;v;w;lambda;new_lambda;iter;nrm
      ⍝ Power iteration to find dominant eigenvalue/eigenvector
      ⍝ M: matrix, v0: initial vector
      ⍝ result: (eigenvalue eigenvector)
      
      MAXITER ← 2000
      TOL ← 1E¯12
      v ← v0
      lambda ← 0
      
      :For iter :In ⍳MAXITER
        w ← M +.× v
        nrm ← (+/w*2) * 0.5
        →(nrm < 1E¯30) / DONE
        v ← w ÷ nrm
        new_lambda ← +/v × M +.× v   ⍝ Rayleigh quotient
        →(|new_lambda - lambda < TOL) / CONVERGED
        lambda ← new_lambda
      :EndFor
      
      →DONE
      
     CONVERGED:
      lambda ← new_lambda
     DONE:
      result ← lambda v
    ∇

⍝ ─── Eigendecomposition (k eigenvalues via deflation) ───────
    ∇ eigen ← L EIGENDECOMP k;n;shift;M;R;v0;result;lambda;vec;i
      ⍝ Find k eigenvalues/eigenvectors of Laplacian L
      ⍝ Uses shift-and-invert + deflation
      
      n ← (⍴L)[1]
      :If k = 0
        k ← n
      :EndIf
      
      ⍝ Shift: M = shift*I - L (find largest of M = smallest of L)
      shift ← ⌈/0 0 ⍉ L    ⍝ max diagonal element
      
      M ← (shift × (⍳n)∘.=⍳n) - L
      R ← M                  ⍝ Residual matrix for deflation
      
      eigenvalues ← ⍬
      eigenvectors ← ⍬
      
      :For i :In ⍳k
        ⍝ Initial vector with varied seed
        v0 ← ÷(⍳n) + i
        
        ⍝ Power iteration on residual matrix
        result ← R POWER_IT v0
        lambda ← result[1]
        vec ← 1 ↓ result     ⍝ drop eigenvalue, keep vector
        
        ⍝ Store: eigenvalue of L = shift - lambda_M
        eigenvalues ← eigenvalues, (shift - lambda)
        
        ⍝ Store eigenvector
        :If i = 1
          eigenvectors ← vec
        :Else
          eigenvectors ← eigenvectors, vec  ⍝ ravel — reshape later
        :EndIf
        
        ⍝ Deflate: R = R - lambda × v v^T
        R ← R - lambda × vec ∘.× vec
      :EndFor
      
      ⍝ Sort eigenvalues ascending
      order ← ⍋eigenvalues
      eigenvalues ← eigenvalues[order]
      
      ⍝ Reshape eigenvectors into n×k matrix, reorder
      eigenvectors ← ((k, n) ⍴ eigenvectors)[order;]
      
      eigen ← eigenvalues eigenvectors
    ∇

⍝ ─── Demo ───────────────────────────────────────────────────
    ⍝ Path graph Laplacian eigenvalues should be:
    ⍝ 0, 2-sqrt(2), 2, 2+sqrt(2) ≈ 0, 0.586, 2, 3.414
    
    W_PATH ← 4 4 ⍴ 0 1 0 0  1 0 1 0  0 1 0 1  0 0 1 0
    L_PATH ← ((⍳4)∘.=⍳4)∘.×(+/W_PATH) - W_PATH
    
    ⎕ ← 'Path graph Laplacian:'
    ⎕ ← L_PATH
    ⎕ ← ''
    
    eigen ← L_PATH EIGENDECOMP 4
    ⎕ ← 'Eigenvalues (should be ≈ 0, 0.586, 2, 3.414):'
    ⎕ ← 1 ⊃ eigen

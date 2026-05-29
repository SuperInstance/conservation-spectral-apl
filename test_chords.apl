#!/usr/bin/env apl
⍝ ============================================================
⍝ test_chords.apl — Test Conservation Spectral Analysis
⍝                        with Musical Chord Progressions
⍝ Conservation Spectral SDK — APL Implementation
⍝ ============================================================
⍝
⍝ Music is inherently spectral. Chords = graphs where vertices
⍝ are notes and edges are harmonic relationships.
⍝
⍝ We model a chord progression as a sequence of graphs,
⍝ then analyze the conservation of musical "energy" (harmonic
⍝ tension/release) through the Laplacian spectrum.
⍝

⍝ === Core functions (inline for standalone testing) ===

    ∇ L ← LAPLACIAN W
      L ← ((⍳(⍴W)[1])∘.=⍳(⍴W)[1])∘.×(+/W) - W
    ∇

    ∇ result ← M POWER_IT v0;MAXITER;TOL;v;w;lambda;new_lambda;nrm
      MAXITER ← 1000
      TOL ← 1E¯10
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

    ∇ r ← CONSERVATION_RATIO L_a
      ⍝ Expects (L attribute) as left argument
      r ← (+/(,(1⊃L_a)+.×(2⊃L_a))*2) ÷ (+/(,(2⊃L_a))*2)
    ∇

⍝ ============================================================
⍝ MUSICAL NOTE ENCODING
⍝ ============================================================
⍝ 
⍝ Notes as MIDI numbers (C4=60):
⍝ C=0, C#=1, D=2, D#=3, E=4, F=5, F#=6, G=7, G#=8, A=9, A#=10, B=11
⍝ We normalize to 0-11 for pitch class

⍝ Chord definitions as pitch class sets
    C_MAJ    ← 0 4 7        ⍝ C E G
    G_MAJ    ← 7 11 2       ⍝ G B D
    A_MIN    ← 9 0 4        ⍝ A C E
    F_MAJ    ← 5 9 0        ⍝ F A C
    DIM      ← 0 3 6        ⍝ C D# F# (diminished)
    AUG      ← 0 4 8        ⍝ C E G# (augmented)
    DOM7     ← 0 4 7 10     ⍝ C E G Bb (dominant 7th)
    MAJ7     ← 0 4 7 11     ⍝ C E G B (major 7th)

⍝ ============================================================
⍝ Build weight matrix from chord intervals
⍝ ============================================================
    ∇ W ← CHORD_WEIGHTS notes;n;i;j;interval
      ⍝ Build weight matrix from chord notes
      ⍝ Weight = 1 / interval (closer notes = stronger connection)
      ⍝ Plus consonance bonus for perfect intervals
      
      n ← ⍴notes
      W ← (n, n) ⍴ 0
      
      :For i :In ⍳n
        :For j :In ⍳n
          :If i ≠ j
            interval ← |notes[i] - notes[j]
            interval ← interval ⌊ (12 - interval)  ⍝ wrap around octave
            :If interval = 0
              interval ← 12
            :EndIf
            
            ⍝ Base weight: inverse interval distance
            W[i;j] ← 1 ÷ interval
            
            ⍝ Consonance bonus
            :If interval = 7  ⍝ perfect fifth
              W[i;j] ← W[i;j] × 1.5
            :ElseIf interval = 5  ⍝ perfect fourth
              W[i;j] ← W[i;j] × 1.3
            :ElseIf interval = 4  ⍝ major third
              W[i;j] ← W[i;j] × 1.2
            :ElseIf interval = 3  ⍝ minor third
              W[i;j] ← W[i;j] × 1.1
            :ElseIf interval = 6  ⍝ tritone (dissonant)
              W[i;j] ← W[i;j] × 0.5
            :EndIf
          :EndIf
        :EndFor
      :EndFor
    ∇

⍝ ============================================================
⍝ Analyze a single chord
⍝ ============================================================
    ∇ CHORD_ANALYZE (name notes);W;L;eigen;evals;gap
      ⍝ Analyze spectral properties of a chord
      
      ⎕ ← '────────────────────────────────────'
      ⎕ ← 'Chord: ', name
      ⎕ ← 'Notes: ', ⍕notes
      
      W ← CHORD_WEIGHTS notes
      L ← LAPLACIAN W
      eigen ← L EIGENDECOMP (⍴notes)
      evals ← 1 ⊃ eigen
      
      ⎕ ← 'Eigenvalues: ', ⍕evals
      ⎕ ← 'Spectral gap: ', ⍕(⌈/(1↓evals) - (¯1↓evals))
      :If (⍴notes) ≥ 2
        ⎕ ← 'Algebraic connectivity: ', ⍕evals[2]
      :EndIf
      ⎕ ← ''
    ∇

⍝ ============================================================
⍝ TEST: Analyze chord progression
⍝ ============================================================

    ⎕ ← '╔══════════════════════════════════════════╗'
    ⎕ ← '║  SPECTRAL ANALYSIS OF CHORD PROGRESSION  ║'
    ⎕ ← '║  I → V → vi → IV (Pop Progression)       ║'
    ⎕ ← '╚══════════════════════════════════════════╝'
    ⎕ ← ''
    
    CHORD_ANALYZE 'C Major (I)' C_MAJ
    CHORD_ANALYZE 'G Major (V)' G_MAJ
    CHORD_ANALYZE 'A Minor (vi)' A_MIN
    CHORD_ANALYZE 'F Major (IV)' F_MAJ
    
    ⎕ ← '╔══════════════════════════════════════════╗'
    ⎕ ← '║  COLOR CHORDS (tension analysis)          ║'
    ⎕ ← '╚══════════════════════════════════════════╝'
    ⎕ ← ''
    
    CHORD_ANALYZE 'Diminished (max tension)' DIM
    CHORD_ANALYZE 'Augmented (unresolved)' AUG
    CHORD_ANALYZE 'Dominant 7th (V7)' DOM7
    CHORD_ANALYZE 'Major 7th (Cmaj7)' MAJ7
    
    ⎕ ← ''
    ⎕ ← '═══════════════════════════════════════════'
    ⎕ ← 'INTERPRETATION:'
    ⎕ ← ''
    ⎕ ← 'Higher algebraic connectivity = more '
    ⎕ ← '"connected" chord (harmonically tight)'
    ⎕ ← ''
    ⎕ ← 'Diminished chords should show LOW '
    ⎕ ← 'connectivity (unstable/tense)'
    ⎕ ← ''
    ⎕ ← 'Major triads should show HIGHER '
    ⎕ ← 'connectivity (stable/resolved)'
    ⎕ ← '═══════════════════════════════════════════'
    
    ⎕ ← ''
    ⎕ ← 'Chord progression spectral analysis complete.'
    ⎕ ← 'Conservation Spectral SDK — APL Edition ✓'

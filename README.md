# Conservation Spectral SDK — APL Implementation

> *"APL is a mistake, carried through to perfection. It is the language of the future for the programming techniques of the past."* — Edsger Dijkstra (he was wrong)

This is the **vector thinking** implementation of the Conservation Spectral SDK, expressed in APL — the 1966 array language that was doing GPU-style thinking 60 years before GPUs existed.

## Why APL?

Every operation in APL is an **implicit loop over arrays**. This is literally how GPUs work:

| C code | APL equivalent | What it does |
|--------|---------------|--------------|
| `for(i=0;i<n;i++) s+=a[i]` | `+/a` | Sum array |
| `for(i=0;i<n;i++) c[i]=a[i]*b[i]` | `a×b` | Element-wise multiply |
| Matrix multiply (triple loop) | `A+.×B` | One operator |
| Transpose | `⍉A` | One character |

The entire conservation spectral pipeline can be expressed in **a handful of one-liners**.

## APL Notation Reference

| Symbol | ASCII | Meaning |
|--------|-------|---------|
| `+/` | `+/` | Reduce by addition (sum) |
| `×/` | `×/` | Reduce by multiplication (product) |
| `⌹` | `⌹` | Matrix inverse (domino) |
| `⍉` | `⍉` | Transpose |
| `∘.×` | `∘.×` | Outer product |
| `⌽` | `⌽` | Reverse |
| `⍋` | `⍋` | Grade up (sort indices) |
| `⍴` | `⍴` | Shape / reshape |
| `,` | `,` | Ravel (flatten) |
| `⍳` | `⍳` | Index generator |
| `/` | `/` | Compress (filter) |
| `⌿` | `⌿` | First-axis compress |
| `+.×` | `+.×` | Matrix multiply |
| `*` | `*` | Power (exponential) |
| `⍟` | `⍟` | Natural logarithm |

## Files

| File | Purpose | Lines |
|------|---------|-------|
| `laplacian.apl` | Graph Laplacian from adjacency matrix | ~20 |
| `power_iteration.apl` | Eigendecomposition via power method | ~40 |
| `conservation.apl` | Conservation ratio computation | ~15 |
| `spectral_gap.apl` | Spectral gap detection | ~15 |
| `cheeger.apl` | Cheeger constant approximation | ~20 |
| `full_analysis.apl` | Complete pipeline | ~50 |
| `test_chords.apl` | Test with chord progression | ~40 |

## The One-Liners

```apl
⍝ Laplacian: L = D - W where D = diag(+⌿W)
LAPLACIAN ← {(⍳=⍳⍨⍳⍴⍵)×(+/⍵)-0 0⍉⍵}

⍝ Conservation ratio: ||L+.×a||² ÷ ||a||²
CONSERVATION ← {(+/,(⍺+.×⍵)*2)÷+/⍵*2}

⍝ Spectral gap: maximum gap between consecutive eigenvalues
SPECTRALGAP ← {⌈/2-/⍵}

⍝ Cheeger constant from Fiedler vector
CHEEGER ← {(+/∨⌿(⍺≠0)∧(⍉⍺≠0))÷⌊/(+/⍺),(+/1-⍺)}
```

## Installation

```bash
# Install GNU APL
# Ubuntu/Debian: build from source (see below)
# macOS: brew install gnu-apl

# From source:
wget https://ftp.gnu.org/gnu/apl/apl-1.9.tar.gz
tar xzf apl-1.9.tar.gz
cd apl-1.9
./configure && make && sudo make install
```

## Running

```bash
apl -f test_chords.apl
apl -f full_analysis.apl
```

## Philosophy

The C implementation has ~500 lines for the core pipeline. The APL implementation expresses the same mathematics in ~30 lines of actual computation. That's not cleverness — that's the natural density of array thinking.

When you write `A+.×B` in APL, you're writing the same thing a GPU does: "multiply these arrays element-wise along matching dimensions and sum the results." The language was designed in 1966. We spent 60 years reinventing it.

## License

MIT

Part of the [SuperInstance OpenConstruct](https://github.com/SuperInstance/OpenConstruct) ecosystem.

# Day 1 · Nanopore basics, POD5 data and RNA004 chemistry

**Goal:** understand what a direct RNA read physically is, open and subset raw POD5 files, look at the current signal, and QC a basecalled run.

| Notebook | Colab | Time |
| --- | --- | --- |
| `Day1_Nanopore_basics_POD5.ipynb` | [Open in Colab](https://colab.research.google.com/github/LedaKatopodi/dRNAseq_Course_2026/blob/main/day1/Day1_Nanopore_basics_POD5.ipynb) | 2 h hands-on |
| `Day1_Extra_exercises.ipynb` (optional) | [Open in Colab](https://colab.research.google.com/github/LedaKatopodi/dRNAseq_Course_2026/blob/main/day1/Day1_Extra_exercises.ipynb) | 1–2 h extra |

Runtime: T4 GPU (for the basecalling steps).

## Contents

**Lecture (90 min):** how nanopores read RNA, RNA002 vs RNA004 chemistry, POD5 / BAM formats, basecalling models, the dRNA library (adapter, poly(A), 3′→5′ reading).

**Main notebook**
1. RNA002 vs RNA004 raw files and a basecalling smoke test
2. Explore the public ONT UHRR/HG002 RNA004 release
3. Inspect reads and build a 5,000-read teaching subset (`uhrr_5k.pod5`, **needed on Day 2**)
4. Look at the raw signal
5. What a basecalled dRNA read carries (tags: poly(A), modifications, moves)
6. Read-level QC (length, Q-score)

**Extra exercises**
- E1 RNA002 vs RNA004: run information, signal, current distributions
- E2 From signal to sequence: moves, dwell time, poly(A) signal
- E3 Processing POD5 files: filter, split, merge, convert FAST5
- E4 Run-level QC from POD5 metadata
- E5 Discussion

## Data

ONT UHRR/HG002 direct RNA release (`s3://ont-open-data/UHRR_HG002_2026.06/`), streamed from the public bucket. No account needed.

## Tools

Dorado, pod5, samtools, nanoq, matplotlib.

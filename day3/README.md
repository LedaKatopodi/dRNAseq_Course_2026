# Day 3 · Poly(A) tails and RNA modifications

**Goal:** measure poly(A) tail length per gene and isoform, and call, compare and question RNA modifications from direct RNA reads.

| Notebook | Colab | Time |
| --- | --- | --- |
| `Day3_PolyA_and_RNA_modifications.ipynb` | [Open in Colab](https://colab.research.google.com/github/LedaKatopodi/dRNAseq_Course_2026/blob/main/day3/Day3_PolyA_and_RNA_modifications.ipynb) | 2.5 h hands-on |

Runtime: CPU is enough. Self-contained: a background job (Part 0, ~10 min) prepares the data during the lecture.

## Contents

**Lecture (45 min):** poly(A) estimation in Dorado; three routes to modifications (dedicated models, basecalling errors, signal comparison); tRNA and rRNA modifications; the Diensthuber *et al.* 2026 benchmark of Dorado modification models.

**Notebook**

| Section | What you do |
| --- | --- |
| 0 | Choose release BAMs, chr19 transcripts, background job: stream tagged reads, map, `modkit pileup` |
| Hands-on A: poly(A) | |
| 1–3b | Tail lengths per sample, signal check of Dorado's boundaries, tails by gene and isoform, significance between isoforms |
| Hands-on B: modifications | |
| 4–5 | Per-site census of m6A, m5C, inosine, pseudouridine calls; DRACH motif enrichment |
| 6 | Single molecules |
| 7–7c | UHRR vs HG002: per-site test, `modkit dmr`, transcript-level test |
| 8 | Basecalling errors at called sites |
| 9 | Controls: unmodified IVT RNA (curlcake) as a false-positive baseline |

## Data

- ONT UHRR/HG002 RNA004 BAMs with poly(A) (`pt`/`pa`) and modification (`MM`/`ML`) tags, chr19 reads
- UCSC RefSeq mRNA sequences
- IVT controls from Diensthuber *et al.* 2026: https://github.com/novoalab/ONT_basecalling_models (ENA PRJEB91026)

## Tools

samtools, minimap2, modkit, pysam, scipy, matplotlib, igv-notebook.

# Day 4 · Scenario 2 — Translating tRNAs with tRIBO-seq

**Question:** under stress, which tRNAs change in the ribosome compared with the whole cell, and is the change in abundance, modifications or fragmentation?

**Runs on:** Google Colab (CPU). All data come from GitHub; nothing to prepare.

[Open in Colab](https://colab.research.google.com/github/USER/REPO/blob/main/day4/scenario2_tRIBOseq/Day4_S2_tRIBOseq_Colab.ipynb) · `Day4_S2_tRIBOseq_Colab.ipynb`

## Data

The public example data of the tRIBO-seq repository (https://github.com/novoalab/tRIBO-seq): 8 libraries.

- 2 fractions: total tRNA and ribosome-embedded tRNA
- × 2 conditions: control and treatment
- × 2 replicates

Reads are re-extracted from the BAMs and mapped again.

## Steps (following the paper's methods)

| Section | Method |
| --- | --- |
| 1 Reads | BAM → FASTQ |
| 2 Mapping | minimap2 `-ax splice -k 7 -w 3 -n 1 -m 13 -s 30 -A 2 -B 1 -O 1,32 -E 1,0` (+ `--score-N 0`) to tRNAs with splint adapters |
| 3 Filtering, counting | `nanoCount.py`: MAPQ ≥ 10, 3′ adapter present; all / full-length / fragment reads |
| 4 QC | Replicate agreement, composition by isotype |
| 5 Abundance | DESeq2 per fraction, isoacceptor and amino-acid level |
| 6 Modifications | Mismatch + indel counts per Sprinzl position, DESeq2 `~ Condition * Type` |
| 7 Fragmentation | edgeR full-length vs fragment; 5′ read ends (`bam2ends.py`) |
| 8 Synthesis | Which stress does the treatment look like? |

## Reference

Monti M, Yilmaz H, *et al.* Selective profiling of translationally active tRNAs and their dynamics under stress. bioRxiv 2026, doi:10.64898/2026.03.02.709006. Protocol: doi:10.17504/protocols.io.kqdg3n91zv25/v2.

# Day 2 · Basecalling, mapping and isoform quantification

**Goal:** go from raw signal to isoform counts, check the transcript models with SQANTI3, and test for differential isoform usage between two samples.

| Notebook | Colab | Time |
| --- | --- | --- |
| `Day2_Basecalling_mapping_isoforms.ipynb` | [Open in Colab](https://colab.research.google.com/github/LedaKatopodi/dRNAseq_Course_2026/blob/main/day2/Day2_Basecalling_mapping_isoforms.ipynb) | 2.5 h hands-on |

Runtime: T4 GPU. Needs `uhrr_5k.pod5` from Day 1 in `MyDrive/drna_course/data/`.

## Contents

**Lecture (45 min):** basecalling models (fast / HAC / SUP), spliced mapping, which isoform tool for which job, SQANTI3 categories, differential isoform usage.

**Notebook**

| Section | What you do |
| --- | --- |
| 0 | Setup; chr19 reference, RefSeq annotation and mRNA sequences from UCSC; a curated panel of 25 chr19 genes with known alternative isoforms |
| 1 Basecalling | Fast vs HAC on the Day 1 subset: speed and Q-scores |
| 2 Mapping | Error types (mismatch / insertion / deletion) per model; stream panel reads for UHRR and HG002 (2 replicates each); view alignments |
| 3 Quantification | IsoQuant (read assignment, counts per replicate) vs NanoCount |
| 4 SQANTI3 | Structural categories (FSM, ISM, NIC, NNC…), artefact flags, rules filter |
| 5 Differential isoform usage | Per-gene test, ΔIF, isoform switches without gene-level change |

## Data

- Day 1 POD5 subset (basecalling)
- ONT UHRR/HG002 RNA004 aligned BAMs (reads from the gene panel only)
- UCSC hg38: chr19, `hg38.ncbiRefSeq.gtf`, `refMrna.fa`

## Tools

Dorado, minimap2, samtools, IsoQuant, NanoCount, SQANTI3 (light install: QC + rules filter), igv-notebook.

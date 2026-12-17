# dRNAseq_Course_2026: a 4-day bioinformatics course
Course material on the bioinformatics course of dRNAseq data analysis for [Physalia Courses](https://www.physalia-courses.org/courses-workshops/course59c/).

**From raw nanopore signal to isoforms, poly(A) tails, and RNA modifications, with public data only.**

- **Format:** 4 days × 4 h. Each day is a 45–60 min lecture followed by hands-on notebooks; Day 1 is more lecture-heavy, Day 4 is fully hands-on.
- **Where it runs:** Google Colab (Days 1–3; Day 4 scenarios 2 and 3). Day 4 scenario 1 runs on your own Linux server.
- **Data:** all public, mostly the ONT UHRR/HG002 direct RNA release (RNA004 chemistry).

> Replace `USER/REPO` in the links below with this repository's GitHub path to make the "Open in Colab" links work.

## 🖼️ Outline

| Day | Topic | Folder |
| --- | --- | --- |
| 1 | Nanopore basics, POD5 raw data, RNA002 vs RNA004, read QC | [day1](day1/) |
| 2 | Basecalling, mapping, isoform quantification, SQANTI3, differential isoform usage | [day2](day2/) |
| 3 | Poly(A) tail length and RNA modifications (m6A, m5C, inosine, pseudouridine) | [day3](day3/) |
| 4 | Three hands-on scenarios: an isoform pipeline, tRIBO-seq, rRNA fingerprinting | [day4](day4/) |

Slides: [slides](slides/).

## 📔 How to use the Colab notebooks

1. Open a notebook with its "Open in Colab" link (see each day's README).
2. Days 1–2: choose **Runtime → Change runtime type → T4 GPU** (basecalling needs a GPU).
3. Run the setup cells (section 0) first. The first time, they install the software (5–10 min) and cache it on your Google Drive. Later sessions restore it in about a minute.
4. Files are kept in Google Drive under `MyDrive/drna_course/`:
   - `data/`: inputs shared between days
   - `results/<day>/`: what you save
   - `cache/`: software and basecalling models

Every cell is designed to finish in under 5 minutes. Days build on each other: Day 2 needs the POD5 subset made on Day 1. Day 3 is self-contained.

## 📅 Main data sources

| Data | Used on | Link |
| --- | --- | --- |
| ONT UHRR / HG002 direct RNA release (RNA004) | Days 1–4 | https://epi2me.nanoporetech.com/ (bucket `s3://ont-open-data/UHRR_HG002_2026.06/`) |
| Unmodified in vitro transcribed (IVT) controls, Diensthuber *et al.* 2026 | Day 3 | https://github.com/novoalab/ONT_basecalling_models |
| tRIBO-seq example data | Day 4 | https://github.com/novoalab/tRIBO-seq |
| rRNA modification tables + lung reads (GEO GSE264668) | Day 4 | https://github.com/novoalab/epitranscriptomic_fingerprinting |
| Human reference and annotation | all | UCSC hg38 (https://hgdownload.soe.ucsc.edu/), GENCODE (https://www.gencodegenes.org/) |

## 🧰 Main tools

Dorado · pod5 · minimap2 · samtools · IsoQuant · Bambu · FLAIR · NanoCount · SQANTI3 · modkit · EpiNano · DESeq2 / DRIMSeq / DEXSeq / satuRn / IsoformSwitchAnalyzeR · IGV

## 📚 Key references

- Monzó C, *et al.* Transcriptomics in the era of long-read sequencing. _Nature Reviews Genetics_ 2025;26:681–701.
- Pardo-Palacios FJ, *et al.* Systematic assessment of long-read RNA-seq methods for transcript identification and quantification. *Nat Methods* 2024.
- Diensthuber G, *et al.* Benchmarking of Dorado modification models for direct RNA nanopore sequencing. *Nucleic Acids Res* 2026;54(11):gkag349.
- Monti M, Yilmaz H, *et al.* Selective profiling of translationally active tRNAs and their dynamics under stress (tRIBO-seq). bioRxiv 2026, doi:10.64898/2026.03.02.709006.
- Milenkovic I, *et al.* Epitranscriptomic rRNA fingerprinting reveals tissue-of-origin and tumor-specific signatures. *Mol Cell* 2025;85(1):177–190.e7.
- Lucas MC, *et al.* Quantitative analysis of tRNA abundance and modifications by nanopore RNA sequencing. *Nat Biotechnol* 2024;42:72–86.
- Pardo-Palacios FJ, *et al.* SQANTI3: curation of long-read transcriptomes for accurate identification of known and novel isoforms. *Nat Methods* 2024.

Course materials draw on the SIB "Nanopore course 2026" repository (imilenkovic/Nanopore_course_SIB_2026) and the papers above. The material was created with Claude AI.

# Day 4 · Scenario 1 — A standard direct RNA isoform pipeline

**Question:** how do isoform discovery tools differ, how do you QC their output, and what changes between two RNA sources at the gene, transcript and isoform-usage level?

**Runs on:** your own Linux server (8 cores, 16 GB RAM, ~30 GB disk). The notebook is a guide of `%%bash` cells to fill in.

## Files

| File | What it is |
| --- | --- |
| `Day4_S1_dRNA_isoform_pipeline_bash.ipynb` | The guided notebook |
| `download_day4_s1_data.sh` | Downloads the reference (chr19 + GENCODE) and the reads |
| `drna_core.yml` | minimap2, samtools, IsoQuant, StringTie, gffcompare, JupyterLab |
| `drna_flair.yml` | FLAIR |
| `drna_R.yml` | R with Bambu, DESeq2, DRIMSeq, DEXSeq, stageR, satuRn, IsoformSwitchAnalyzeR |
| `README_day4_scenario1.md` | Detailed server setup |

## Quick start

```bash
mamba env create -f drna_core.yml
mamba env create -f drna_flair.yml
mamba env create -f drna_R.yml
git clone https://github.com/ConesaLab/SQANTI3.git ~/SQANTI3
mamba env create -f ~/SQANTI3/SQANTI3.conda_env.yml

conda activate drna_core
bash download_day4_s1_data.sh ~/day4_isoforms      # 15–40 min, run before class
jupyter lab
```

If conda tries to reach `repo.anaconda.com` and fails, add `--override-channels` or run `conda config --remove channels defaults`.

## Data

ONT UHRR vs HG002 direct RNA (RNA004), 3 barcoded libraries per sample, chr19 reads only.

- **UHRR**: pooled RNA from 10 cancer cell lines (many tissues).
- **HG002**: EBV-transformed B-lymphoblastoid line (Genome in a Bottle).

Replicates are technical (libraries of the same RNA). Add chromosomes with `CHROMS="chr19 chr17 chr22"`.

## Steps

1. Mapping (minimap2 `-ax splice -uf -k14`)
2. Isoform discovery and quantification: IsoQuant, Bambu, FLAIR (+ StringTie2)
3. SQANTI3: structural categories, artefact flags, rules filter
4. DGE (DESeq2), DTE (DESeq2), DTU (DRIMSeq + stageR, DEXSeq / satuRn, IsoformSwitchAnalyzeR)
5. Summary figure

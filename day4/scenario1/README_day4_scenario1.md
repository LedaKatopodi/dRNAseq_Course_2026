# Day 4 · Scenario 1 — set up your server (≈ 15 min, do it before the session)

You need Linux (x86-64), ~30 GB free disk, 8 cores and 16 GB RAM, internet access, and conda (Miniforge recommended: https://github.com/conda-forge/miniforge).

## 1. Create the environments

```bash
mamba env create -f drna_core.yml     # minimap2, samtools, IsoQuant, StringTie, gffcompare, gffread, JupyterLab, AWS CLI
mamba env create -f drna_flair.yml    # FLAIR (kept separate: its pins conflict with IsoQuant)
mamba env create -f drna_R.yml        # R 4.4 + Bambu, DESeq2, edgeR, DEXSeq, DRIMSeq, stageR, satuRn, IsoformSwitchAnalyzeR
```

Use `conda env create` if you don't have `mamba`. The files list `nodefaults`, so conda never contacts repo.anaconda.com (often blocked on institutional servers); if `conda create` still tries it, add `--override-channels` or run `conda config --remove channels defaults`. The three files were solved together in December 2026 (IsoQuant 4.2, FLAIR 3.0, Bambu 3.12, R 4.4.3).

## 2. Install SQANTI3 (its own environment, from its repository)

```bash
git clone https://github.com/ConesaLab/SQANTI3.git ~/SQANTI3
cd ~/SQANTI3
mamba env create -f SQANTI3.conda_env.yml    # creates the environment "sqanti3"
conda activate sqanti3 && python sqanti3_qc.py --help | head   # quick check
```

If the environment file has a different name in your clone, use the `.yml` at the top of the repository. The notebook calls SQANTI3 with `--report skip`, so its R report packages are not needed.

## 3. Start Jupyter

```bash
conda activate drna_core
jupyter lab --no-browser --port 8888
```

Download the data first (Section 0.2 of the notebook):

```bash
bash download_day4_s1_data.sh ~/day4_isoforms
```

Open `Day4_S1_dRNA_isoform_pipeline_bash.ipynb`. Every cell is a `%%bash` cell; cell 0.3 writes `config.sh` (paths, threads, SQANTI3 location), which every other cell loads. FLAIR, R and SQANTI3 run in their own environments through the `inenv <env> <command>` helper, so you don't need to switch kernels.

On a remote server, forward the port from your laptop: `ssh -L 8888:localhost:8888 user@server`, then open the link Jupyter prints.

## Run times on 8 cores

| Step | Time |
| --- | --- |
| Section 0: reference + read extraction (6 libraries) | 15–30 min, depends on your network. Run it before the session |
| minimap2, 6 × 150k reads on chr19 | < 2 min |
| IsoQuant / Bambu / FLAIR | 5–10 min each |
| SQANTI3 QC per tool | 2–5 min |
| DE analyses | < 2 min each |

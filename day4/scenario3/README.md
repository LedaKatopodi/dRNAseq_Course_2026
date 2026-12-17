# Day 4 · Scenario 3 — Epitranscriptomic rRNA fingerprinting

**Question:** can the modification pattern of ribosomal RNA tell tissues apart, and normal lung from tumour, from only a few hundred reads?

**Runs on:** Google Colab (CPU). Parts A and D need reads prepared once on a server and shared via Google Drive. Parts B and C run on their own.

[Open in Colab](https://colab.research.google.com/github/USER/REPO/blob/main/day4/scenario3_rRNA_fingerprinting/Day4_S3_rRNA_fingerprinting_Colab.ipynb) · `Day4_S3_rRNA_fingerprinting_Colab.ipynb`

## Data

| Part | Data | Source |
| --- | --- | --- |
| A, D | 20,000 reads per sample, 5 lung patients (normal + tumour) | GEO GSE264668 / SRA SRP503573, prepared with `prepare_day4_rRNA_subset.sh` |
| B | Per-site tables, mouse tissues × developmental stages | https://github.com/novoalab/epitranscriptomic_fingerprinting |
| C | Per-site tables, 20 lung patients (normal + tumour) | same repository |

### Preparing Parts A and D (instructor, once)

```bash
bash prepare_day4_rRNA_subset.sh day4_rRNA 20000
```

- **If the lung runs are not matched automatically:** write `meta/selected_runs.tsv` (columns: sample, patient, status, run) by hand and run the script again.
- **Share with students:** upload `day4_rRNA/fastq/` to Google Drive as `MyDrive/drna_course/data/day4_rRNA/fastq/`, then share the folder. Students add a shortcut to it in their own Drive.

## Steps

| Part | What you do |
| --- | --- |
| A | Map with minimap2 (`-ax map-ont`, short k-mer), per-site errors with EpiNano, summed error (SE) |
| B | Differentially modified sites across mouse tissues and development, PCA |
| C | Top-20 tumour sites, random forest (ntree 500, mtry 3), train on one flow cell, test on the other |
| D | Subsample to 1,200 … 100 reads and test classification accuracy |

## Reference

Milenkovic I, Cruciani S, Llovera L, *et al.* Epitranscriptomic rRNA fingerprinting reveals tissue-of-origin and tumor-specific signatures. *Mol Cell* 2025;85(1):177–190.e7. doi:10.1016/j.molcel.2024.11.014.

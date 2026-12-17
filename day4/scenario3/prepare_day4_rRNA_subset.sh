#!/usr/bin/env bash
# Day 4 · Scenario 3 — prepare the lung rRNA read subset for the Colab notebook (run on a server, not in Colab)
#
# What it does
#   1. finds the SRA runs behind GEO GSE264668 (Milenkovic et al., Mol Cell 2025)
#   2. keeps matched normal + tumour samples of 5 lung patients (flow cell 1 = the paper's test set)
#   3. downloads reads, converts U -> T, and keeps a random subset of N reads per sample
#   4. (optional, RUN_KEY=1) maps with minimap2 (-ax map-ont -k 5) and runs EpiNano, so you have reference outputs to check students against
# Then upload OUTDIR/fastq/ to Google Drive as  MyDrive/drna_course/data/day4_rRNA/fastq/  and share it.
#
# Usage:   bash prepare_day4_rRNA_subset.sh [OUTDIR] [N_READS]
# Needs:   conda/mamba; internet access to NCBI (eutils, SRA). About 15–40 min, depending on run sizes.
set -euo pipefail
OUT=${1:-day4_rRNA}
N=${2:-20000}
PATIENTS=${PATIENTS:-"1727 1812 1868 2388 2416"}
THREADS=${THREADS:-8}
RUN_KEY=${RUN_KEY:-0}
mkdir -p "$OUT"/{fastq,tmp,meta}
cd "$OUT"

# ---------------------------------------------------------------- 0. can we reach the sites we need?
for url in https://conda.anaconda.org/conda-forge/noarch/repodata.json \
           https://eutils.ncbi.nlm.nih.gov/entrez/eutils/einfo.fcgi \
           https://raw.githubusercontent.com/novoalab/EpiNano/main/README.md; do
  if curl -s -o /dev/null -m 20 -r 0-0 "$url"; then echo "ok       $url"
  else echo "BLOCKED  $url"; BLOCKED=1; fi
done
if [ -n "${BLOCKED:-}" ]; then
  echo "This machine cannot reach the sites above. Set a proxy (export https_proxy=...),"
  echo "or run the script on a node with internet access (often the login node, not a compute node)."
  exit 1
fi

# ---------------------------------------------------------------- software
# --override-channels: use only conda-forge + bioconda (never repo.anaconda.com 'defaults', often blocked)
ENV=day4_rrna_prep
if ! conda env list | grep -q "^$ENV "; then
  conda create -y -q -n $ENV --override-channels -c conda-forge -c bioconda \
    python=3.11 pysradb sra-tools seqtk samtools minimap2 pysam numpy=1.26 pandas
fi
RUN="conda run --no-capture-output -n $ENV"

# ---------------------------------------------------------------- 1. run table
if [ ! -s meta/runs.tsv ]; then
  SRP=$($RUN pysradb gse-to-srp GSE264668 | awk 'NR>1{print $2}' | head -1)
  [ -n "$SRP" ] || { echo "Could not map GSE264668 to an SRA study. Look it up on GEO and set SRP by hand."; exit 1; }
  echo "SRA study: $SRP"
  $RUN pysradb metadata "$SRP" --detailed --saveto meta/runs.tsv
fi
echo "$(($(wc -l < meta/runs.tsv) - 1)) runs in the study"

# ---------------------------------------------------------------- 2. choose samples
# Matches patient ID + normal/tumour anywhere in the run's metadata (titles differ between submissions).
$RUN python - "$PATIENTS" <<'EOF'
import sys, re, pandas as pd
m = pd.read_csv('meta/runs.tsv', sep='\t', dtype=str).fillna('')
text = m.apply(lambda r: ' '.join(r.values), axis=1)
rows = []
for p in sys.argv[1].split():
    for status in ['normal', 'tumor']:
        hit = m[text.str.contains(rf'\b{p}\b', regex=True) & text.str.contains(status, case=False)]
        hit = hit[~text[hit.index].str.contains('cDNA|CMC', case=False)]
        if len(hit) == 0:
            print(f'!! no run found for {p} {status}'); continue
        for run in hit['run_accession']:
            rows.append(dict(sample=f'{p}_{status}', patient=p, status=status, run=run))
sel = pd.DataFrame(rows)
sel.to_csv('meta/selected_runs.tsv', sep='\t', index=False)
print(sel.to_string(index=False))
if sel.empty or sel['sample'].nunique() < 2:
    print('\nNo usable match. Open meta/runs.tsv, find the lung runs, and write meta/selected_runs.tsv by hand '
          '(columns: sample, patient, status, run).'); sys.exit(1)
EOF

# ---------------------------------------------------------------- 3. download + subsample
tail -n +2 meta/selected_runs.tsv | while IFS=$'\t' read -r sample patient status run; do
  out=fastq/${sample}.fastq.gz
  [ -s "$out" ] && { echo "$out exists"; continue; }
  echo "== $sample ($run)"
  $RUN prefetch -q -O tmp "$run" < /dev/null
  $RUN fasterq-dump -e "$THREADS" -O tmp/"$run"_fq tmp/"$run" < /dev/null
  cat tmp/"$run"_fq/*.fastq >> tmp/"$sample".fastq          # several runs per sample are pooled
  rm -rf tmp/"$run" tmp/"$run"_fq
done
for fq in tmp/*.fastq; do
  [ -e "$fq" ] || continue
  sample=$(basename "$fq" .fastq)
  # random subset; RNA base calls (U) -> T so they match the DNA reference
  $RUN seqtk sample -s 11 "$fq" "$N" | awk 'NR%4==2{gsub(/U/,"T")} {print}' | gzip > fastq/"$sample".fastq.gz
  rm "$fq"
done
for f in fastq/*.fastq.gz; do echo "$f  $(( $(zcat "$f" | wc -l) / 4 )) reads"; done

# ---------------------------------------------------------------- 4. optional reference outputs
if [ "$RUN_KEY" = 1 ]; then
  mkdir -p key/{bam,epinano} ref
  curl -sL https://raw.githubusercontent.com/novoalab/epitranscriptomic_fingerprinting/main/fasta_files/human_all_rRNAs.fa > ref/rRNA.fa
  [ -d EpiNano ] || git clone -q https://github.com/novoalab/EpiNano.git
  $RUN samtools faidx ref/rRNA.fa
  for f in fastq/*.fastq.gz; do
    s=$(basename "$f" .fastq.gz)
    $RUN minimap2 -ax map-ont -k 5 -t "$THREADS" ref/rRNA.fa "$f" > key/bam/$s.sam 2> /dev/null
    $RUN samtools view -b -F 2324 key/bam/$s.sam | $RUN samtools sort -o key/bam/$s.bam && $RUN samtools index key/bam/$s.bam
    rm key/bam/$s.sam
    $RUN python EpiNano/Epinano_Variants.py -b key/bam/$s.bam -r ref/rRNA.fa -c "$THREADS" -o key/epinano/$s > /dev/null
  done
  echo "Reference outputs in $OUT/key/"
fi
echo "Done. Upload $OUT/fastq/ to Google Drive: MyDrive/drna_course/data/day4_rRNA/fastq/"

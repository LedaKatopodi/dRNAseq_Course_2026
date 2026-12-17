#!/usr/bin/env bash
# Day 4 · Scenario 1 — download reference + reads (UHRR vs HG002, direct RNA, RNA004) on a server
#
# Usage (inside the drna_core environment):
#   conda activate drna_core
#   bash download_day4_s1_data.sh [WORKDIR]
# Settings (environment variables, all optional):
#   CHROMS="chr19"          chromosomes to keep (e.g. "chr19 chr17 chr22" for ~3x more genes)
#   N_REPS=3                libraries (replicates) per sample
#   READS_PER_REP=0         random subset per library after keeping CHROMS reads; 0 = keep all
#   GENCODE=47              GENCODE release
#   THREADS=8
# Output in WORKDIR:  ref/{genome.fa, annotation.gtf, transcripts.fa}  reads/<sample>_repN.fastq.gz  samples.tsv
set -euo pipefail
WORK=$(realpath -m "${1:-$HOME/day4_isoforms}")
CHROMS=${CHROMS:-chr19}
N_REPS=${N_REPS:-3}
READS_PER_REP=${READS_PER_REP:-0}
GENCODE=${GENCODE:-47}
THREADS=${THREADS:-8}
RELEASE=UHRR_HG002_2026.06
mkdir -p "$WORK"/{ref,reads,meta}
cd "$WORK"

for tool in samtools gffread aws curl; do
  command -v $tool > /dev/null || { echo "$tool not found: run 'conda activate drna_core' first"; exit 1; }
done

# ---------------------------------------------------------------- 0. network check
BLOCKED=0
for url in "https://ont-open-data.s3.amazonaws.com/$RELEASE/" \
           https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/ \
           "https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_$GENCODE/"; do
  if curl -s -o /dev/null -m 20 -r 0-0 "$url"; then echo "ok       $url"; else echo "BLOCKED  $url"; BLOCKED=1; fi
done
[ $BLOCKED = 0 ] || { echo "Fix network access (proxy, or run on a node with internet) and run again."; exit 1; }

# ---------------------------------------------------------------- 1. reference
if [ ! -s ref/genome.fa.fai ]; then
  : > ref/genome.fa
  for c in $CHROMS; do
    curl -sL "https://hgdownload.soe.ucsc.edu/goldenPath/hg38/chromosomes/$c.fa.gz" | gunzip >> ref/genome.fa
  done
  samtools faidx ref/genome.fa
fi
if [ ! -s ref/annotation.gtf ]; then
  pattern=$(printf '^%s\t|' $CHROMS); pattern=${pattern%|}
  curl -sL "https://ftp.ebi.ac.uk/pub/databases/gencode/Gencode_human/release_$GENCODE/gencode.v$GENCODE.annotation.gtf.gz" \
    | gunzip | grep -E "$pattern" > ref/annotation.gtf
fi
[ -s ref/transcripts.fa ] || gffread -w ref/transcripts.fa -g ref/genome.fa ref/annotation.gtf
echo "reference: $(cut -f1 ref/genome.fa.fai | tr '\n' ' ')| $(awk '$3=="gene"' ref/annotation.gtf | wc -l) genes, $(awk '$3=="transcript"' ref/annotation.gtf | wc -l) transcripts"

# ---------------------------------------------------------------- 2. choose libraries
# All release BAMs are aligned to GRCh38 and indexed. Barcoded (DRB004) libraries first: same kit, several per run.
aws s3 ls --no-sign-request --recursive "s3://ont-open-data/$RELEASE/analysis/dRNA/HAC/" > meta/listing.txt
grep -E 'alignment/reads\.bam$' meta/listing.txt | awk '{print $4}' > meta/bams.txt
: > meta/libraries.tsv
for s in UHRR HG002; do
  { grep "/$s/" meta/bams.txt | grep DRB004 || true; grep "/$s/" meta/bams.txt | grep -v DRB004 || true; } \
    | head -n "$N_REPS" | awk -v s=$s '{printf "%s_rep%d\t%s\t%d\t%s\n", s, NR, s, NR, $0}' >> meta/libraries.tsv
done
echo "libraries:"; cut -f1,4 meta/libraries.tsv

# ---------------------------------------------------------------- 3. stream CHROMS reads, subsample, FASTQ
# Every release BAM is called reads.bam and htslib caches a remote index as ./reads.bam.bai:
# stream each library from its own empty folder so no library reuses another's index.
printf "name\tsample\treplicate\tfastq\treads\n" > samples.tsv
while IFS=$'\t' read -r name sample rep key; do
  fq=reads/$name.fastq.gz
  if [ ! -s "$fq" ]; then
    tmp=reads/tmp_$name; rm -rf "$tmp"; mkdir -p "$tmp"
    ( cd "$tmp" && samtools view -b -F 0x904 -@ 4 -o sub.bam "https://ont-open-data.s3.amazonaws.com/$key" $CHROMS )
    n=$(samtools view -c "$tmp/sub.bam")
    if [ "$READS_PER_REP" -gt 0 ] && [ "$n" -gt "$READS_PER_REP" ]; then
      frac=$(awk -v k="$READS_PER_REP" -v n="$n" 'BEGIN{printf "%.4f", k/n}')
      samtools view -b -s "11${frac#0}" "$tmp/sub.bam" | samtools fastq - 2> /dev/null | gzip > "$fq"
    else
      samtools fastq "$tmp/sub.bam" 2> /dev/null | gzip > "$fq"
    fi
    rm -rf "$tmp"
    echo "$name: $n reads on $CHROMS"
  fi < /dev/null
  kept=$(( $(zcat "$fq" | wc -l) / 4 ))
  printf "%s\t%s\t%s\t%s\t%s\n" "$name" "$sample" "$rep" "$WORK/$fq" "$kept" >> samples.tsv
done < meta/libraries.tsv
column -t samples.tsv 2>/dev/null || cat samples.tsv
echo "Done: $WORK"

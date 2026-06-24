#!/bin/bash

THREADS=8
INPUT_DIR="../results/star/rnaseq"
SAMPLES=("MoPh7" "MoPh11" "MoPh14" "MoPh15")
CHROM_SIZES="../../day1_HiC_practice/data/reference/chrom.sizes"
STAR_INDEX="../../day1_HiC_practice/data/reference/star_index"

mkdir -p "results/star/cage"
mkdir -p "results/tracks/cage"

for SAMPLE in "${SAMPLES[@]}"; do
    R1="data/raw/cage/${SAMPLE}_R1.fastq.gz"
    PREFIX="results/star/cage/${SAMPLE}_"

    STAR \
    --runThreadN "$THREADS" \
    --genomeDir "$STAR_INDEX" \
    --readFilesIn "$R1" \
    --readFilesCommand zcat \
    --outSAMtype BAM SortedByCoordinate \
    --outFileNamePrefix "$PREFIX" \
    --outSAMattrRGline "ID:${SAMPLE}_cage" "SM:${SAMPLE}" "PL:ILLUMINA"

    mv \
    "results/star/cage/${SAMPLE}_Aligned.sortedByCoord.out.bam" \
    "results/star/cage/${SAMPLE}.cage.STAR.bam"

    samtools index -@ "$THREADS" "results/star/cage/${SAMPLE}.cage.STAR.bam"

    samtools view \
    -@ "$THREADS" \
    -b \
    -q 30 \
    "results/star/cage/${SAMPLE}.cage.STAR.bam" \
    > "results/star/cage/${SAMPLE}.cage.STAR.q30.bam"

    samtools index -@ "$THREADS" "results/star/cage/${SAMPLE}.cage.STAR.q30.bam"

    BAM="results/star/cage/${SAMPLE}.cage.STAR.bam"

    bedtools genomecov \
    -ibam "$BAM" \
    -bg \
    -split \
    > "results/tracks/cage/${SAMPLE}.cage.STAR.bedGraph"

    sort -k1,1 -k2,2n \
    "results/tracks/cage/${SAMPLE}.cage.STAR.bedGraph" \
    > "results/tracks/cage/${SAMPLE}.cage.STAR.sorted.bedGraph"

    bedGraphToBigWig \
    "results/tracks/cage/${SAMPLE}.cage.STAR.sorted.bedGraph" \
    "$CHROM_SIZES" \
    "results/tracks/cage/${SAMPLE}.cage.STAR.bw"
done
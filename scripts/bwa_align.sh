#!/bin/bash

THREADS=8
INPUT_DIR="../results/star/rnaseq"
OUTPUT_DIR="../results/tracks/rnaseq"
SAMPLES=("MoPh7" "MoPh11" "MoPh14" "MoPh15")
CHROM_SIZES="../../day1_HiC_practice/data/reference/chrom.sizes"
BWA_INDEX="../../day1_HiC_practice/data/reference/T2T_human.fna"

mkdir -p results/bwa/rnaseq

for SAMPLE in "${SAMPLES[@]}"; do
    R1="data/raw/rnaseq/${SAMPLE}_R1.fastq.gz"
    R2="data/raw/rnaseq/${SAMPLE}_R2.fastq.gz"

    echo "Align $SAMPLE"
    bwa mem \
    -t "$THREADS" \
    "$BWA_INDEX" \
    "$R1" "$R2" \
    | samtools sort \
        -@ "$THREADS" \
        -o "../results/bwa/rnaseq/${SAMPLE}.rnaseq.BWA.bam"

    samtools index -@ "$THREADS" "../results/bwa/rnaseq/${SAMPLE}.rnaseq.BWA.bam"

    samtools view \
    -@ "$THREADS" \
    -b \
    -q 30 \
    "../results/bwa/rnaseq/${SAMPLE}.rnaseq.BWA.bam" \
    > "../results/bwa/rnaseq/${SAMPLE}.rnaseq.BWA.q30.bam"

    samtools index -@ "$THREADS" "../results/bwa/rnaseq/${SAMPLE}.rnaseq.BWA.q30.bam"

    mkdir -p ../results/tracks/bwa

    BAM="../results/bwa/rnaseq/${SAMPLE}.rnaseq.BWA.q30.bam"

    bedtools genomecov \
    -ibam "$BAM" \
    -bg \
    > "../results/tracks/bwa/${SAMPLE}.rnaseq.BWA.q30.bedGraph"

    sort -k1,1 -k2,2n \
    "../results/tracks/bwa/${SAMPLE}.rnaseq.BWA.q30.bedGraph" \
    > "../results/tracks/bwa/${SAMPLE}.rnaseq.BWA.q30.sorted.bedGraph"

    bedGraphToBigWig \
    "../results/tracks/bwa/${SAMPLE}.rnaseq.BWA.q30.sorted.bedGraph" \
    "$CHROM_SIZES" \
    "../results/tracks/bwa/${SAMPLE}.rnaseq.BWA.q30.bw"

    echo "Finished $SAMPLE"

done
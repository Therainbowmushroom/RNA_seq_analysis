#!/bin/bash

THREADS=8
INPUT_DIR="../results/star/rnaseq"
OUTPUT_DIR="../results/tracks/rnaseq"
CHROM_SIZES="../../day1_HiC_practice/data/reference/chrom.sizes"

mkdir -p "$OUTPUT_DIR"

for bam in "$INPUT_DIR"/*_Aligned.sortedByCoord.out.bam; do
    [[ -f "$bam" ]] || continue
    # Извлекаем имя образца (удаляем суффикс "_Aligned.sortedByCoord.out.bam")
    sample=$(basename "$bam" "_Aligned.sortedByCoord.out.bam")
    echo "Processing STAR bigWig for $sample"

    bedtools genomecov -ibam "$bam" -bg -split > "${OUTPUT_DIR}/${sample}.rnaseq.STAR.bedGraph"
    sort -k1,1 -k2,2n "${OUTPUT_DIR}/${sample}.rnaseq.STAR.bedGraph" > "${OUTPUT_DIR}/${sample}.rnaseq.STAR.sorted.bedGraph"
    bedGraphToBigWig "${OUTPUT_DIR}/${sample}.rnaseq.STAR.sorted.bedGraph}" "$CHROM_SIZES" "${OUTPUT_DIR}/${sample}.rnaseq.STAR.bw"

    # Удаляем промежуточные файлы (опционально)
    rm "${OUTPUT_DIR}/${sample}.rnaseq.STAR.bedGraph" "${OUTPUT_DIR}/${sample}.rnaseq.STAR.sorted.bedGraph"
    echo "Finished $sample -> ${OUTPUT_DIR}/${sample}.rnaseq.STAR.bw"
done

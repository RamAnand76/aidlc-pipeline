#!/usr/bin/env bash
# Prints token and cost totals for baseline vs pipeline.
# baseline.csv columns: task,input_tokens,output_tokens,cost_usd,passed(1/0)
# .aidlc/metrics.csv columns: see header; sums input_tokens, output_tokens, cost_usd
set -euo pipefail
cd "$(dirname "$0")/.."
echo "baseline:"
awk -F, 'NR>1 && !/^#/ {i+=$2;o+=$3;c+=$4;p+=$5;n++} END{printf "  runs=%d tokens=%d cost=$%.2f passed=%d\n", n, i+o, c, p}' bench/baseline.csv
echo "pipeline:"
awk -F, 'NR>1 {i+=$7;o+=$8;c+=$9;n++} END{printf "  stages=%d tokens=%d cost=$%.2f\n", n, i+o, c}' .aidlc/metrics.csv
echo "Pass bar: pipeline tokens at least 25% below baseline with equal pass rate. Count passed tasks by hand from the rubric."

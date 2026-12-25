# Tab Separated Hardware Sort Card

Canonicalize synthetic hardware descriptions and report repeated part numbers with conflicting measurements.

![Output from the bundled sample run](docs/demo.webp)

## Run

Use Bash and AWK on Linux or macOS, or Git Bash on Windows.

```sh
bash app.sh sample.tsv
```

Use the five tab-separated columns in the sample. Measurements are millimeters with up to three decimal places. Part numbers are normalized to uppercase. Descriptors are lowercased and repeated spaces within them are collapsed. Identical records are merged. When a part number has multiple normalized combinations, all of its combinations are reported as conflicts.

Run `python check.py` with Python 3.11 or newer to verify the sample and validation behavior.

## Variant review

Run bash app.sh --conflicts sample.tsv to isolate conflicting part IDs and every variant for each one. Identical copies alone do not count.

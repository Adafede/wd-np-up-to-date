# wd-np-up-to-date

A small service to get up-to-date compounds found in taxon lists.

Published table: <https://adafede.github.io/wd-np-up-to-date/>

A daily GitHub Actions job runs `inst/scripts/prettyStructuresTable.R` and
publishes the resulting table to GitHub Pages. The taxon is set in
`params.yaml` (`organisms: wikidata:`, exactly one `name: QID` entry; currently
*Swertia*, Q163970). Compounds come from Wikidata at build time; chemical
classes come from the latest LOTUS release on Zenodo, and the table subtitle
names the LOTUS record used. Helper code is sourced from
[Adafede/cascade](https://github.com/Adafede/cascade) at the commit pinned in
the script.

## Run locally

Requires R (>= 4.1.0) and network access to GitHub, Wikidata and Zenodo. Run
from the repository root, because the script reads `params.yaml` and
`R/prettyTables_progress.R` by relative path.

```sh
Rscript -e 'install.packages("pak", repos = "https://cloud.r-project.org")'
Rscript -e 'pak::local_install_deps()'
Rscript inst/scripts/prettyStructuresTable.R
```

The table is written to `output/index.html`. The LOTUS file is kept in
`data/source/libraries/`, one file per Zenodo record, and reused by later runs.

To build the table for another taxon, comment out the current entry in
`params.yaml` and uncomment or add one `name: QID` line.

`prettyTables_progress()`, in `R/`, needs `format_gt()` from the sourced cascade
code. It fails if called from the installed package alone.

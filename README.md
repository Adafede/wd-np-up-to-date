# wd-np-up-to-date

A small service to get up-to-date compounds found in taxon lists.

A daily GitHub Actions job runs `inst/scripts/prettyStructuresTable.R` and
publishes the resulting table to GitHub Pages. The taxon is set in
`params.yaml` (`organisms: wikidata:`, exactly one `name: QID` entry; currently
*Swertia*, Q163970). Compounds come from Wikidata at build time; chemical
classes come from the latest LOTUS release on Zenodo, and the table subtitle
names the LOTUS record used. Helper code is sourced from
[Adafede/cascade](https://github.com/Adafede/cascade) at the commit pinned in
the script.

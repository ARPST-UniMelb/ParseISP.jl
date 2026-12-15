# REZ granularity investigation

Start with [`investigate_rez_conservation.py`](investigate_rez_conservation.py) and its [executed notebook](investigate_rez_conservation.ipynb) for the spatial result and `src/` handoff.
[`investigate_rez_coverage.py`](investigate_rez_coverage.py) is the authoritative Jupytext inventory source; [`investigate_rez_coverage.ipynb`](investigate_rez_coverage.ipynb) retains its executed evidence.

The proposed output split preserves dated station MW, `LSPV_<rez>`/`WIND_<rez>` expansion, explicit non-REZ and distributed-solar components, and `RTPV_<subregion>`.
It explains `trace × capacity`, expansion without double counting, and aggregate reconciliation separately from station-specific changes.

Utility solar and wind cover all three scenarios over 28 FYs in 2024 and 24 in 2026:

1. Measure inventory REZ coverage before changing any mapping.
2. Compare literal joins with simple general rules: prefer the published REZ ID, use a unique canonical name within the same subregion when the source has no REZ ID, and admit split IDs only where Summary Mapping gives unique child geography and the parent is canonical.
3. Inspect unresolved identities, geography conflicts, and the signed differences between REZ capacity and Core subregion capacity before proposing individual corrections.

Non-REZ capacity remains explicit; an accounting residual does not identify a physical REZ.
The coverage notebook reads released workbooks directly. Production normalisers, commissioning histories, and schedules are checked through the exporter and conservation notebook.

Run from the ParseISP repository root with the Python environment described in [`../README.md`](../README.md):

```sh
scripts/run_notebooks.sh scripts/python/rez_granularity/investigate_rez_coverage.py
```

Inputs are `data/ISP24/pisp-downloads/` and `data/ISP26/pisp-downloads/`. Set `PARSEISP_REZ_DATA_ROOT` to another directory containing `ISP24/` and `ISP26/`.
CSV evidence goes to ignored `outputs/`; no download or dataset build runs.

[`export_rez_reconciliation.jl`](export_rez_reconciliation.jl) reads production normalisers, dated PLEXOS stock, trace manifests, and reference-2017 weather samples.
Exports include source corrections, the distributed-solar census, all-year scheduler coefficients, sampled output, and the copied-input membership trial. Allow several minutes; progress identifies the edition and evidence table.

```sh
julia --project=. scripts/python/rez_granularity/export_rez_reconciliation.jl
scripts/run_notebooks.sh scripts/python/rez_granularity/investigate_rez_conservation.py
```

The exporter needs the 2026 auxiliary outlook cache and reads 2024 Core workbooks directly under this checkout's `data/`.
Run coverage before conservation, which also uses its inventory evidence. Weather samples cover 1 July 2024, 1 July 2035, and 1 July 2026 in their respective editions, across all three scenarios.

Regrouping differences are accepted numerical noise. Production acceptance still needs bus/technology/scenario/date/reference-year and installed-capacity comparisons.
The adopted normalised Core basis stays fixed; raw Core and Guthries-corrected values remain visible. Material membership-induced profile changes are not adopted.

Seven supported 2024 physical tags leave the bus-profile operator unchanged when kept separate from accounting membership.
The all-year unit-profile check applies to any weather values under unchanged bindings; it is not an execution of every weather-file/reference-year dataset.
For the first source patch, follow **From the EDA to `src/`** in the conservation notebook.

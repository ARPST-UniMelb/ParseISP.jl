# Where is storage located?

Start with **Full-horizon continuation** below for the full-period findings and `src/` handoff.
[`investigate_ess_rez_locations.py`](investigate_ess_rez_locations.py) is the authoritative Jupytext inventory source; its paired notebook retains executed results from both editions and all six scenario models.
Named BESS, pumped hydro, New Entrant options, and distributed storage stay separate.

Use the Python environment described in [`../README.md`](../README.md), with both editions' workbooks and extracted scenario XMLs in `data/ISP24/pisp-downloads/` and `data/ISP26/pisp-downloads/`.
Set `PARSEISP_ESS_DATA_ROOT` to use another data root containing `ISP24/` and `ISP26/`.
From the package root, run:

```sh
scripts/run_notebooks.sh scripts/python/ess_rez_granularity/investigate_ess_rez_locations.py
```

CSV evidence, a coverage figure, relative input paths, and SHA-256 hashes are written to ignored `outputs/`.
Source non-REZ labels, unresolved locations, and constraint memberships remain distinct. Build quantities come from the adopted ODP ledger, not candidate presence or limits.
The inventory supplies location evidence; the continuation notebooks split the fixed stock.

[`investigate_ess_odp_spatial_split.py`](investigate_ess_odp_spatial_split.py) is the preliminary materialised-snapshot comparison: output IDs receive location evidence while sizes, dates, families, durations, and energy conventions stay fixed.
It separates unique REZs, bus-level locations, and pending splits. Run this comparison after the inventory if needed:

```sh
scripts/run_notebooks.sh scripts/python/ess_rez_granularity/investigate_ess_odp_spatial_split.py
```

Inputs are `pisp-datasets/ESS.csv`, `Bus.csv`, and each edition's available schedule slices. Their fingerprints and year coverage identify the snapshot, whose generating revision is unrecorded.
The two named-geography cases cover 2026 FY2040-41 and FY2041-42, retaining signed REZ remainders and source conflicts.
Only unique shares produce children; discharge/charging MW and nominal/operational MWh must sum to the unchanged parents.

The [`isp2026_buildout/`](../isp2026_buildout/) proofs define the adopted Core-minus-named storage reconstruction.

## Full-horizon continuation

[`investigate_ess_all_years.py`](investigate_ess_all_years.py) and its executed notebook use fresh production-normalised trajectories for all three scenarios over FY2024-25–2051-52 and FY2026-27–2049-50.
Run the inventory first, then:

```sh
julia --project=. scripts/python/ess_rez_granularity/export_ess_fixed_odp.jl
scripts/run_notebooks.sh scripts/python/ess_rez_granularity/investigate_ess_all_years.py
```

The exporter uses adopted source normalisers and in-memory ID registries; only ignored investigation CSVs are written.
Allow a few minutes for the first Julia load and export; progress identifies each edition and named-contribution batch.
[`verify_ess_spatial_events.jl`](verify_ess_spatial_events.jl) checks the complete child histories through the adopted seasonal power-event function. Explicit zero states at inactive locations preserve retirement and step-schedule behaviour.

The 2026 split is identified throughout the horizon, preserving REZ controls to floating-point precision.
Only the 2024 NNSW 8-hour N2/bus split remains open in FY2027-28–2051-52. The fixed NNSW stock is retained with bounds and alternative location witnesses; the report's counterfactual figure does not supply an annual split.

For the first source patch, follow **From the EDA to `src/`** in the all-years notebook.

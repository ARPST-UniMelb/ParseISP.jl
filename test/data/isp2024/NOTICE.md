# Third-Party Data Notice

The files under `pisp-downloads/` in this directory are taken from the Australian Energy Market Operator's (AEMO) Integrated System Plan (ISP) material and used as a fixed, version-controlled fixture for the `ParseISP.jl` 2024 ISP regression check (`scripts/audit_pipeline_regression_2024.jl`). This is **not** a complete copy of AEMO's ISP data.

## Source

`scripts/audit_pipeline_regression_2024.jl slice` writes every file a 2024 ISP build prepares, keeping AEMO's file names and folder layout. Most files are **modified** to hold only what the build reads; retained rows and values are unchanged:

- Workbooks keep only the sheets the build reads, as values at their original cell positions. Formatting, formulas, and other sheets are removed.
- The 2024 ISP PLEXOS model XMLs keep every object, the `Units` property, the System memberships, and the `Units` data and dates. All other records are removed.
- Half-hourly traces (demand, solar, wind, and load subtractor files with `Year`, `Month`, `Day`, and `01` to `48` columns) keep the dates their regression cases read, plus one day either side. A trace no case reads keeps only its first row.
- Hydro traces and other CSV files keep every row and column. Every CSV file is rewritten as plain CSV, so line endings and the text of some floating-point numbers differ from AEMO's files while the values read are the same.
- The RefYear4006 cache in `Traces/refyear4006/` is not AEMO files. `ParseISP.jl` composes it from AEMO's reference-year traces, and it is cropped the same way.

Base AEMO publication: *2024 Integrated System Plan (ISP)* and associated
Inputs and Assumptions workbooks, copyright Australian
Energy Market Operator Limited (AEMO),
<https://www.aemo.com.au/energy-systems/major-publications/integrated-system-plan-isp/2024-integrated-system-plan-isp>.

## Attribution and permission

AEMO's [Copyright Permissions
notice](https://www.aemo.com.au/privacy-and-legal-notices/copyright-permissions)
is summarised (as of 2026-08-09, from secondary reports of that page —
**not read verbatim**; the page returned an automated-fetch error when
checked) to grant general permission to use "AEMO Material" for any
purpose, provided that use carries accurate and appropriate attribution
of the material and of AEMO as its author, and provided the material is
not a confidential document or third-party-owned content excluded from
that permission. The AEMO files are AEMO Material under that description, and the composed RefYear4006 traces are derived from AEMO Material, to the best of
the preparer's knowledge; no material identified by AEMO as confidential
or third-party-owned was knowingly included.

This attribution notice, plus each file's retained name and the source above, is intended to
satisfy that attribution condition. **This file is not a legal opinion,
was not legally reviewed, and its summary of AEMO's terms was not
verified against the primary source** — if AEMO's terms change, or if in
doubt, verify current terms directly at the URL above before relying on
this notice.

## Disclaimer

- `ParseISP.jl` is an independent, unofficial project. It is not
  produced, endorsed, or reviewed by AEMO.
- This fixture must not be used as a source of
  accurate or current ISP inputs, assumptions, or forecasts. Obtain
  current, complete data directly from AEMO for any purpose other than
  running this project's test suite.
- No warranty of accuracy, completeness, or fitness for any purpose is
  made about this fixture data.

# 2026 ISP workbook discovery/parsing

Discovers and parses the semantic tables in the 2026 ISP Inputs and Assumptions workbook. Verify the table ranges, headers, notes, and fill-down behaviour against the workbook before defining the corresponding runtime `SourceSpec`. The discovery and parsing output provides evidence for that verification.

## Why this exists

The workbook has 84 worksheets. Excel's reported sheet dimension (`ws.max_row`/`ws.max_column`) is not a reliable table boundary: some sheets report dimensions like `XFC1014` or `XDX768` when the populated content is a few hundred rows by a few dozen columns, because formatting extends past the real data. Trusting a rendered view or a prior range assumption over the literal file has already produced wrong answers in this project. A documented "117 option rows" range on one sheet contains only 62 real semantic records in the workbook. A documented "these two columns are both merged/fill-down" claim was only half right — one column was genuinely blank, not inherited. This toolkit derives ranges from the raw OOXML (populated cells, formula cells, `mergeCell` XML) instead of a rendered view. Its discovery footer asserts that every one of the 84 worksheets has an explicit entry, so none can be silently skipped.

## Two streams, one build step

- `discovery/` — one file per worksheet (`001_disclaimer.py` .. `084_...py`). Each shows that sheet's reported-vs-actual extent and previews candidate table ranges. Plus `_setup.py` (the OOXML scanner and shared `SHEET_RANGES` map) and `_footer.py` (the 84-sheet coverage assertion).
- `parsing/` — the same per-worksheet split. Reads each physical table set from explicit title, note/footnote, and table ranges. Plus `_setup.py` (shared range/table-set helpers) and `_footer.py`.
- `assemble.py` — concatenates each stream's `_setup.py`, its 84 numbered files, and `_footer.py` into `scripts/python/eda_isp2026_inputs_workbook_tables.py` and `scripts/python/parse_isp2026_inputs_workbook_tables.py`. It fails if a sheet prefix is missing or out of sequence. **Edit the numbered files here, never the generated output** — `assemble.py` overwrites the generated files, and they are not tracked.

## The table-set contract

Each physical table is represented by a `TableSet` and read with separate source-range requests:

1. `title_range` — the table title;
2. `note_ranges` — zero or more note/provenance/footnote ranges;
3. `table_range` — the table itself, beginning at the actual column header and including all table data.

These are separate `read_source_range()` calls. The helper keeps a sheet-wide in-memory cache so the workbook is not rescanned for every range; the cache does not change the source-range boundaries.

A worksheet can contain any number of table sets. Repeated physical blocks such as flow-path augmentation options, flow-path cost forecasts, REZ cost forecasts, and hydro inflow tables are therefore parsed separately instead of reading one broad region and splitting it afterwards. Multi-row headers are declared explicitly with `header_rows`; there is no header-row guessing.

Text-only sections are kept as title/note reads and are not fabricated into tables. `Summary Mapping` is the one workbook-layout exception: its later data blocks do not repeat the three-row header at `B4:AF6`, so those blocks declare that shared header explicitly while still reading each data block from its own exact range.

## Running it

See `scripts/python/README.md` for setup and the exact commands.

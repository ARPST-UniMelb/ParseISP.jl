# 2024 ISP workbook discovery/parsing

Pure-Python source inspection for the 2024 ISP Inputs and Assumptions workbook.
The tooling is workbook-first: it does **not** import or derive its ranges from
ParseISP.jl source specifications.

## Two streams

- `discovery/` scans the raw OOXML for the real stored-cell extent of all 76 worksheets, then reads every contiguous source row block. Raw OOXML payloads, visible semantic values, stored blank strings, and non-anchor payloads hidden by merged cells are counted separately. Array formulas are exposed as formula text rather than `openpyxl` formula objects. Hyperlinks, workbook-defined names, drawings, drawing text, charts, and images are inventoried separately from worksheet-cell data.
- `parsing/` records explicit semantic source partitions. A table set makes three independent source reads: `title_range`, zero or more `note_ranges`, and `table_range`. Text, navigation, calculation, helper, and mixed-layout regions are represented explicitly instead of being fabricated into tables. Its footer requires every visible semantically populated cell to be declared, allows a title or note cell to be shared as context by several table sets or text sections (as the runtime source specs share sheet-level notes), lets a table set's own note reuse cells of its own table (such as the header row a Notes row is read against), requires every other cell to be declared exactly once, and rejects table ranges that cut through merged Excel records.
- `assemble.py` concatenates the two streams into `scripts/python/eda_isp2024_inputs_workbook_tables.py` and `scripts/python/parse_isp2024_inputs_workbook_tables.py`. Those assembled files are generated output and are not tracked.

The semantic partitions describe the literal workbook layout; they are not
ParseISP runtime source contracts. Review downstream meaning separately before
transcribing a range into a runtime source specification.

Semantic role coverage applies to visible meaningful worksheet values/formulas.
Stored blank strings and raw payloads hidden beneath merged-cell anchors are
inventoried separately rather than counted as semantic table data. Drawing text
and object relationships are inventoried, but chart/image graphics are not
interpreted as if they were worksheet tables.

## Workbook

Default:

```text
data/ISP24/pisp-downloads/2024-isp-inputs-and-assumptions-workbook.xlsx
```

Override:

```sh
PARSEISP_2024_INPUTS_WORKBOOK=/path/to/2024-isp-inputs-and-assumptions-workbook.xlsx \
  python scripts/python/eda_isp2024_inputs_workbook_tables.py
```

## Run

```sh
python scripts/python/isp2024_workbook/assemble.py

PARSEISP_2024_INPUTS_WORKBOOK=/path/to/2024-isp-inputs-and-assumptions-workbook.xlsx \
  python scripts/python/eda_isp2024_inputs_workbook_tables.py

PARSEISP_2024_INPUTS_WORKBOOK=/path/to/2024-isp-inputs-and-assumptions-workbook.xlsx \
  python scripts/python/parse_isp2024_inputs_workbook_tables.py
```

The files use `# %%` cells so they can also be opened interactively in editors that support Python notebook cells.

# %% [markdown]
# ## Coverage check
#
# The discovery stream accounts for every raw OOXML cell payload, while also
# distinguishing the visible semantic cells used by parsing from stored blank
# strings and non-anchor payloads hidden by merged Excel cells.

# %%
from collections import Counter

assert list(SHEET_BLOCKS) == workbook_formula.sheetnames
assert len(SHEET_BLOCKS) == 76
for sheet_name, blocks in SHEET_BLOCKS.items():
    _enrich_cell_inventory(sheet_name)
    source = _sheet_source_frame(sheet_name)
    source_rows = {int(row) for row in source.index if source.loc[row].notna().any()}
    covered_rows = set()
    covered_refs = set()
    for cell_range in blocks:
        min_col, min_row, max_col, max_row = range_boundaries(cell_range)
        covered_rows.update(range(min_row, max_row + 1))
        for ref in DISCOVERY[sheet_name]["populated_cells"]:
            row, col = _cell_position(ref)
            if min_row <= row <= max_row and min_col <= col <= max_col:
                covered_refs.add(ref)
    assert source_rows == covered_rows, (
        sheet_name,
        sorted(source_rows - covered_rows),
        sorted(covered_rows - source_rows),
    )
    assert covered_refs == DISCOVERY[sheet_name]["populated_cells"], (
        sheet_name,
        sorted(
            DISCOVERY[sheet_name]["populated_cells"] - covered_refs, key=_cell_position
        ),
        sorted(
            covered_refs - DISCOVERY[sheet_name]["populated_cells"], key=_cell_position
        ),
    )

for frame in _SHEET_CACHE.values():
    assert not any(isinstance(value, ArrayFormula) for value in frame.to_numpy().flat)

_hyperlinks = sum(len(info["hyperlinks"]) for info in DISCOVERY.values())
_drawings = sum(len(info["drawings"]) for info in DISCOVERY.values())
_drawing_texts = sum(
    len(drawing["texts"]) for info in DISCOVERY.values() for drawing in info["drawings"]
)
_drawing_objects = Counter(
    obj["type"]
    for info in DISCOVERY.values()
    for drawing in info["drawings"]
    for obj in drawing["objects"]
)
_broken_defined_names = sum(
    "#REF!" in (item["refers_to"] or "") for item in DEFINED_NAMES
)
_raw_payload_cells = sum(len(info["raw_payload_cells"]) for info in DISCOVERY.values())
_semantic_cells = sum(
    len(info["semantic_populated_cells"]) for info in DISCOVERY.values()
)
_stored_blank_cells = sum(
    len(info["stored_blank_cells"]) for info in DISCOVERY.values()
)
_stored_blank_payloads = sum(
    len(info["stored_blank_payload_cells"]) for info in DISCOVERY.values()
)
_merged_non_anchor_payloads = sum(
    len(info["merged_non_anchor_payload_cells"]) for info in DISCOVERY.values()
)

print(
    f"covered worksheets: {len(SHEET_BLOCKS)}; "
    f"populated row blocks: {sum(map(len, SHEET_BLOCKS.values()))}; "
    f"raw OOXML payload cells: {_raw_payload_cells}; "
    f"semantic visible cells: {_semantic_cells}; "
    f"formula cells: {sum(info['formula_cells'] for info in DISCOVERY.values())}"
)
print(
    f"stored blank string payloads: {_stored_blank_payloads}; "
    f"non-merged stored blanks excluded from semantics: {_stored_blank_cells}; "
    f"merged non-anchor payloads: {_merged_non_anchor_payloads}"
)
print(
    f"hyperlinks inventoried: {_hyperlinks}; drawings: {_drawings}; "
    f"drawing text runs: {_drawing_texts}; drawing objects: {dict(sorted(_drawing_objects.items()))}"
)
print(
    f"defined names inventoried: {len(DEFINED_NAMES)}; broken references preserved: {_broken_defined_names}"
)

# %% [markdown]
# ## Validation
#
# The checks below confirm worksheet coverage and the three source contracts already verified for ParseISP.

# %%
from workbook_table_audit import assert_table_structure


@cache
def _semantic_table_cells(sheet_name: str) -> frozenset[str]:
    frame = _sheet_source_frame(sheet_name)
    merged_non_anchors = set()
    for merged_range in _merged_ranges(WORKBOOK_PATH, sheet_name):
        min_col, min_row, max_col, max_row = range_boundaries(merged_range)
        for row in range(min_row, max_row + 1):
            for col in range(min_col, max_col + 1):
                if (row, col) != (min_row, min_col):
                    merged_non_anchors.add(f"{get_column_letter(col)}{row}")

    result = set()
    for row in frame.index:
        for col in frame.columns:
            ref = f"{col}{row}"
            if ref in merged_non_anchors:
                continue
            value = frame.at[row, col]
            if value is None:
                continue
            try:
                if pd.isna(value):
                    continue
            except TypeError, ValueError:
                pass
            if isinstance(value, str) and not value.replace("\u00a0", " ").strip():
                continue
            result.add(ref)
    result.update(
        ref
        for ref in _formula_refs(WORKBOOK_PATH, sheet_name)
        if ref not in merged_non_anchors
    )
    return frozenset(result)


assert list(SHEET_RANGES) == workbook.sheetnames
assert (
    network_capability_flow_path_transfer_capability.shape == (18, 10)
    if len(SHEET_RANGES) >= 32
    else True
)
assert (
    transmission_reliability_transmission_unplanned_outage_rates.shape == (6, 4)
    if len(SHEET_RANGES) >= 34
    else True
)
assert (
    sum(
        table_set.shape[0]
        for table_set in flow_path_augmentation_options_flow_path_augmentation_options
    )
    == 62
    if len(SHEET_RANGES) >= 38
    else True
)
assert all(
    table_set.shared_header_range
    or table_set.header_rows[0] == range_boundaries(table_set.table_range)[1]
    for table_set in PARSED_TABLE_SETS
)

_table_structure_audit = assert_table_structure(
    PARSED_TABLE_SETS,
    _semantic_table_cells,
    lambda sheet_name: _merged_ranges(WORKBOOK_PATH, sheet_name),
)
print(
    f"shared table audit: {_table_structure_audit['table_count']} tables; "
    f"raw blank-axis candidates: {len(_table_structure_audit['raw_blank_axes'])}; "
    "merge-aware blank axes: 0; merge cuts: 0"
)

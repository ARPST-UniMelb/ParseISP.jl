# %% [markdown]
# ## Coverage and structural checks
#
# Every visible, semantically populated worksheet cell must be declared. A
# table, calculation, helper, navigation or mixed cell is declared exactly once;
# a title or note cell may be shared as context by several table sets and text
# sections, as the runtime source specs share sheet-level notes. A table set's own
# note may also reuse cells of its own table, e.g. the header row that a Notes row
# is read against. Raw OOXML payloads hidden under merged cells and stored blank
# strings are inventoried separately. Tables must not split merged Excel records.

# %%
from collections import Counter, defaultdict

from workbook_table_audit import assert_table_structure

assert workbook.sheetnames == EXPECTED_SHEETS
assert list(DISCOVERY) == EXPECTED_SHEETS

_coverage: dict[str, dict[str, list[SourceRegion]]] = {
    sheet_name: defaultdict(list) for sheet_name in EXPECTED_SHEETS
}
for _region in READ_REGIONS:
    for _ref in _region.populated_refs:
        _coverage[_region.source_sheet][_ref].append(_region)

_CONTEXT_ROLES = {"title", "note"}


def _allowed_overlap(regions) -> bool:
    """Shared title/note context, or one table plus notes of that same table set."""
    if all(region.role in _CONTEXT_ROLES for region in regions):
        return True
    owners = [region for region in regions if region.role not in _CONTEXT_ROLES]
    if len(owners) != 1 or owners[0].role != "table":
        return False
    return all(
        region.role == "note" and region.name == owners[0].name
        for region in regions
        if region is not owners[0]
    )


_uncovered = {}
_overlap = {}
for _sheet_name in EXPECTED_SHEETS:
    _expected = _enrich_cell_inventory(_sheet_name)["semantic_populated_cells"]
    _covered = set(_coverage[_sheet_name])
    _missing = sorted(_expected - _covered, key=_cell_position)
    _extra = sorted(_covered - _expected, key=_cell_position)
    _multiple = {
        ref: regions
        for ref, regions in _coverage[_sheet_name].items()
        if len(regions) != 1 and not _allowed_overlap(regions)
    }
    if _missing or _extra:
        _uncovered[_sheet_name] = {"missing": _missing, "extra": _extra}
    if _multiple:
        _overlap[_sheet_name] = _multiple

assert not _uncovered, _uncovered
assert not _overlap, {
    sheet: {
        ref: [(region.role, region.name, region.cell_range) for region in regions]
        for ref, regions in refs.items()
    }
    for sheet, refs in _overlap.items()
}

_table_structure_audit = assert_table_structure(
    READ_TABLE_SETS,
    lambda sheet_name: _enrich_cell_inventory(sheet_name)["semantic_populated_cells"],
    lambda sheet_name: DISCOVERY[sheet_name]["merged_ranges"],
)

for _frame in _SHEET_CACHE.values():
    assert not any(isinstance(value, ArrayFormula) for value in _frame.to_numpy().flat)

_role_counts = Counter()
for _sheet_name in EXPECTED_SHEETS:
    for _ref, _regions in _coverage[_sheet_name].items():
        _role_counts[_regions[0].role] += 1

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
_raw_payload_cells = sum(
    len(_enrich_cell_inventory(name)["raw_payload_cells"]) for name in EXPECTED_SHEETS
)
_stored_blank_cells = sum(
    len(_enrich_cell_inventory(name)["stored_blank_cells"]) for name in EXPECTED_SHEETS
)
_stored_blank_payloads = sum(
    len(_enrich_cell_inventory(name)["stored_blank_payload_cells"])
    for name in EXPECTED_SHEETS
)
_merged_non_anchor_payloads = sum(
    len(_enrich_cell_inventory(name)["merged_non_anchor_payload_cells"])
    for name in EXPECTED_SHEETS
)

print(
    f"semantic tables: {len(READ_TABLE_SETS)}; text sections: {len(READ_TEXT_SECTIONS)}; "
    f"other source blocks: {len(READ_SOURCE_BLOCKS)}"
)
print(
    f"shared table audit: {_table_structure_audit['table_count']} tables; "
    f"raw blank-axis candidates: {len(_table_structure_audit['raw_blank_axes'])}; "
    "merge-aware blank axes: 0; merge cuts: 0"
)
print(
    f"covered worksheets: {len(EXPECTED_SHEETS)}; "
    f"covered semantic cells: {sum(_role_counts.values())}; roles: {dict(sorted(_role_counts.items()))}"
)
print(
    f"raw OOXML payload cells: {_raw_payload_cells}; "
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

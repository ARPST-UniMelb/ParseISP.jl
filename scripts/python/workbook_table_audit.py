"""Shared structural audit for explicit workbook table ranges."""

from __future__ import annotations

from openpyxl.utils.cell import coordinate_to_tuple, get_column_letter, range_boundaries


def _cell_positions(cells) -> set[tuple[int, int]]:
    result = set()
    for cell in cells:
        if isinstance(cell, str):
            result.add(coordinate_to_tuple(cell))
        else:
            result.add(tuple(cell))
    return result


def audit_table_structure(
    table_sets, semantic_cells_for_sheet, merged_ranges_for_sheet
):
    """Audit table boundaries with one merge-aware process for every ISP edition."""
    table_sets = tuple(table_sets)
    raw_blank_axes = []
    blank_axes = []
    merge_cuts = []
    semantic_cache = {}
    merge_cache = {}

    for table in table_sets:
        sheet_name = table.source_sheet
        semantic = semantic_cache.setdefault(
            sheet_name,
            _cell_positions(semantic_cells_for_sheet(sheet_name)),
        )
        merged_ranges = merge_cache.setdefault(
            sheet_name,
            tuple(merged_ranges_for_sheet(sheet_name)),
        )
        min_col, min_row, max_col, max_row = range_boundaries(table.table_range)
        occupied = {
            (row, col)
            for row, col in semantic
            if min_row <= row <= max_row and min_col <= col <= max_col
        }

        raw_blank_rows = [
            row
            for row in range(min_row, max_row + 1)
            if not any((row, col) in occupied for col in range(min_col, max_col + 1))
        ]
        raw_blank_columns = [
            get_column_letter(col)
            for col in range(min_col, max_col + 1)
            if not any((row, col) in occupied for row in range(min_row, max_row + 1))
        ]
        if raw_blank_rows or raw_blank_columns:
            raw_blank_axes.append(
                (
                    sheet_name,
                    table.name,
                    table.table_range,
                    raw_blank_rows,
                    raw_blank_columns,
                )
            )

        expanded = set(occupied)
        for merged_range in merged_ranges:
            mmin_col, mmin_row, mmax_col, mmax_row = range_boundaries(merged_range)
            intersects = not (
                mmax_col < min_col
                or mmin_col > max_col
                or mmax_row < min_row
                or mmin_row > max_row
            )
            contained = (
                min_col <= mmin_col <= mmax_col <= max_col
                and min_row <= mmin_row <= mmax_row <= max_row
            )
            if intersects and not contained:
                merge_cuts.append(
                    (sheet_name, table.name, table.table_range, merged_range)
                )
            if contained and (mmin_row, mmin_col) in semantic:
                for row in range(mmin_row, mmax_row + 1):
                    for col in range(mmin_col, mmax_col + 1):
                        expanded.add((row, col))

        blank_rows = [
            row
            for row in range(min_row, max_row + 1)
            if not any((row, col) in expanded for col in range(min_col, max_col + 1))
        ]
        blank_columns = [
            get_column_letter(col)
            for col in range(min_col, max_col + 1)
            if not any((row, col) in expanded for row in range(min_row, max_row + 1))
        ]
        if blank_rows or blank_columns:
            blank_axes.append(
                (
                    sheet_name,
                    table.name,
                    table.table_range,
                    blank_rows,
                    blank_columns,
                )
            )

    return {
        "table_count": len(table_sets),
        "raw_blank_axes": raw_blank_axes,
        "blank_axes": blank_axes,
        "merge_cuts": merge_cuts,
    }


def assert_table_structure(
    table_sets, semantic_cells_for_sheet, merged_ranges_for_sheet
):
    """Assert shared table-boundary invariants and return audit diagnostics."""
    audit = audit_table_structure(
        table_sets,
        semantic_cells_for_sheet,
        merged_ranges_for_sheet,
    )
    assert not audit["merge_cuts"], audit["merge_cuts"]
    assert not audit["blank_axes"], audit["blank_axes"]
    return audit

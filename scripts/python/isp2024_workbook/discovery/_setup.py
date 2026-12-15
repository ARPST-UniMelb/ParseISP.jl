# %% [markdown]
# # 2024 ISP inputs and assumptions workbook — exhaustive discovery
#
# This notebook scans the literal 2024 workbook. It does not import ParseISP.jl
# source specifications or assume one table per worksheet. Reported Excel dimensions
# can include style-only cells, so populated-cell extents are derived from OOXML.
# Every contiguous populated row block on every worksheet is inspected. Formula,
# hyperlink, and drawing metadata are inventoried without changing cell semantics.

# %%
from __future__ import annotations

import os
import posixpath
import re
import warnings
import zipfile
from pathlib import Path
from xml.etree import ElementTree as ET

import pandas as pd
from openpyxl import load_workbook
from openpyxl.utils.cell import get_column_letter, range_boundaries
from openpyxl.worksheet.formula import ArrayFormula

try:
    from IPython import get_ipython
    from IPython.display import display
except ImportError:

    def get_ipython():
        return None

    display = print

_NS = "http://schemas.openxmlformats.org/spreadsheetml/2006/main"
_NS_REL_DOC = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
_NS_REL_PKG = "http://schemas.openxmlformats.org/package/2006/relationships"
_NS_DRAWING = "http://schemas.openxmlformats.org/drawingml/2006/main"
_CELL_RE = re.compile(r"([A-Z]+)(\d+)")
warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module="openpyxl.worksheet._reader",
)


def _repo_root() -> Path:
    start = (
        Path(__file__).resolve().parent
        if "__file__" in globals()
        else Path.cwd().resolve()
    )
    for candidate in (start, *start.parents):
        if (candidate / "Project.toml").is_file() and (
            candidate / "src" / "ParseISP.jl"
        ).is_file():
            return candidate
    raise RuntimeError("Could not locate the ParseISP.jl repository root.")


_PROJECT = _repo_root()
_DEFAULT_WORKBOOK = (
    _PROJECT
    / "data"
    / "2024"
    / "pisp-downloads"
    / "2024-isp-inputs-and-assumptions-workbook.xlsx"
)
WORKBOOK_PATH = (
    Path(os.environ.get("PARSEISP_2024_INPUTS_WORKBOOK", _DEFAULT_WORKBOOK))
    .expanduser()
    .resolve()
)
if not WORKBOOK_PATH.is_file():
    raise FileNotFoundError(f"2024 ISP inputs workbook not found: {WORKBOOK_PATH}")


def _column_number(label: str) -> int:
    value = 0
    for char in label:
        value = value * 26 + ord(char) - 64
    return value


def _cell_position(ref: str) -> tuple[int, int]:
    match = _CELL_RE.fullmatch(ref)
    if match is None:
        raise ValueError(f"Invalid cell reference: {ref}")
    return int(match.group(2)), _column_number(match.group(1))


def _rels_path(part: str) -> str:
    directory, name = posixpath.split(part)
    return posixpath.join(directory, "_rels", name + ".rels")


def _resolve_part(base_part: str, target: str) -> str:
    if target.startswith("/"):
        return target.lstrip("/")
    return posixpath.normpath(posixpath.join(posixpath.dirname(base_part), target))


def _relationship_map(
    archive: zipfile.ZipFile, part: str
) -> dict[str, tuple[str, str]]:
    path = _rels_path(part)
    try:
        root = ET.fromstring(archive.read(path))
    except KeyError:
        return {}
    return {
        rel.attrib["Id"]: (rel.attrib.get("Target", ""), rel.attrib.get("Type", ""))
        for rel in root.findall(f"{{{_NS_REL_PKG}}}Relationship")
    }


def scan_workbook_structure(path: Path) -> dict[str, dict]:
    """Inventory literal worksheet cells plus hyperlink and drawing metadata."""
    with zipfile.ZipFile(path) as archive:
        workbook_xml = ET.fromstring(archive.read("xl/workbook.xml"))
        workbook_rels = ET.fromstring(archive.read("xl/_rels/workbook.xml.rels"))
        rel_map = {
            rel.attrib["Id"]: rel.attrib["Target"]
            for rel in workbook_rels.findall(f"{{{_NS_REL_PKG}}}Relationship")
        }
        result: dict[str, dict] = {}
        for sheet in workbook_xml.find(f"{{{_NS}}}sheets"):
            name = sheet.attrib["name"]
            target = rel_map[sheet.attrib[f"{{{_NS_REL_DOC}}}id"]].lstrip("/")
            xml_path = target if target.startswith("xl/") else "xl/" + target
            root = ET.fromstring(archive.read(xml_path))
            dimension = root.find(f"{{{_NS}}}dimension")
            reported = dimension.attrib.get("ref") if dimension is not None else None

            rows: list[int] = []
            cols: list[int] = []
            populated: list[str] = []
            formulas = 0
            for cell in root.findall(f".//{{{_NS}}}c"):
                ref = cell.attrib.get("r")
                has_value = (
                    cell.find(f"{{{_NS}}}v") is not None
                    or cell.find(f"{{{_NS}}}is") is not None
                )
                has_formula = cell.find(f"{{{_NS}}}f") is not None
                if ref and (has_value or has_formula):
                    row, col = _cell_position(ref)
                    rows.append(row)
                    cols.append(col)
                    populated.append(ref)
                    formulas += int(has_formula)

            bbox = None
            if rows:
                bbox = f"{get_column_letter(min(cols))}{min(rows)}:{get_column_letter(max(cols))}{max(rows)}"

            sheet_rels = _relationship_map(archive, xml_path)
            hyperlinks = []
            for link in root.findall(f".//{{{_NS}}}hyperlink"):
                rid = link.attrib.get(f"{{{_NS_REL_DOC}}}id")
                target_url = sheet_rels.get(rid, (None, None))[0] if rid else None
                hyperlinks.append(
                    {
                        "ref": link.attrib["ref"],
                        "target": target_url,
                        "location": link.attrib.get("location"),
                        "tooltip": link.attrib.get("tooltip"),
                        "display": link.attrib.get("display"),
                    }
                )

            drawings = []
            for drawing in root.findall(f".//{{{_NS}}}drawing"):
                rid = drawing.attrib.get(f"{{{_NS_REL_DOC}}}id")
                rel = sheet_rels.get(rid)
                if rel is None:
                    continue
                drawing_path = _resolve_part(xml_path, rel[0])
                drawing_root = ET.fromstring(archive.read(drawing_path))
                drawing_rels = _relationship_map(archive, drawing_path)
                texts = tuple(
                    text.text or ""
                    for text in drawing_root.iter(f"{{{_NS_DRAWING}}}t")
                    if (text.text or "").strip()
                )
                objects = tuple(
                    {
                        "relationship_id": object_rid,
                        "type": object_type.rsplit("/", 1)[-1],
                        "part": _resolve_part(drawing_path, object_target),
                    }
                    for object_rid, (object_target, object_type) in drawing_rels.items()
                )
                drawings.append(
                    {"part": drawing_path, "texts": texts, "objects": objects}
                )

            merged_ranges = tuple(
                m.attrib["ref"] for m in root.findall(f".//{{{_NS}}}mergeCell")
            )
            raw_payload_cells = frozenset(populated)
            merged_non_anchor_payload_cells = set()
            for merged_range in merged_ranges:
                min_col, min_row, max_col, max_row = range_boundaries(merged_range)
                anchor = f"{get_column_letter(min_col)}{min_row}"
                for ref in raw_payload_cells:
                    row, col = _cell_position(ref)
                    if (
                        ref != anchor
                        and min_row <= row <= max_row
                        and min_col <= col <= max_col
                    ):
                        merged_non_anchor_payload_cells.add(ref)

            result[name] = {
                "reported_dimension": reported,
                "content_bbox": bbox,
                "populated_cells": raw_payload_cells,
                "raw_payload_cells": raw_payload_cells,
                "nonempty_cells": len(populated),
                "formula_cells": formulas,
                "merged_ranges": merged_ranges,
                "merged_non_anchor_payload_cells": frozenset(
                    merged_non_anchor_payload_cells
                ),
                "hyperlinks": tuple(hyperlinks),
                "drawings": tuple(drawings),
            }
        return result


def scan_defined_names(path: Path) -> tuple[dict[str, str | None], ...]:
    """Inventory workbook-level defined names without resolving or repairing them."""
    with zipfile.ZipFile(path) as archive:
        workbook_xml = ET.fromstring(archive.read("xl/workbook.xml"))
    root = workbook_xml.find(f"{{{_NS}}}definedNames")
    if root is None:
        return ()
    return tuple(
        {
            "name": item.attrib.get("name"),
            "local_sheet_id": item.attrib.get("localSheetId"),
            "hidden": item.attrib.get("hidden"),
            "refers_to": item.text,
        }
        for item in root
    )


DISCOVERY = scan_workbook_structure(WORKBOOK_PATH)
DEFINED_NAMES = scan_defined_names(WORKBOOK_PATH)
workbook_formula = load_workbook(
    WORKBOOK_PATH, read_only=True, data_only=False, keep_links=False
)
_SHEET_CACHE: dict[str, pd.DataFrame] = {}


def _normalise_source_value(value: object) -> object:
    if isinstance(value, ArrayFormula):
        return value.text
    return value


def _sheet_source_frame(sheet_name: str) -> pd.DataFrame:
    if sheet_name in _SHEET_CACHE:
        return _SHEET_CACHE[sheet_name]
    bbox = DISCOVERY[sheet_name]["content_bbox"]
    if bbox is None:
        return pd.DataFrame()
    min_col, min_row, max_col, max_row = range_boundaries(bbox)
    ws = workbook_formula[sheet_name]
    values = [
        [_normalise_source_value(cell.value) for cell in row]
        for row in ws.iter_rows(
            min_row=min_row,
            max_row=max_row,
            min_col=min_col,
            max_col=max_col,
            values_only=False,
        )
    ]
    frame = pd.DataFrame(
        values,
        index=pd.Index(range(min_row, max_row + 1), name="excel_row"),
        columns=[get_column_letter(c) for c in range(min_col, max_col + 1)],
    )
    _SHEET_CACHE[sheet_name] = frame
    return frame


def _trim_source(frame: pd.DataFrame) -> pd.DataFrame:
    return frame.dropna(axis=0, how="all").dropna(axis=1, how="all")


def read_source_range(sheet_name: str, cell_range: str) -> pd.DataFrame:
    min_col, min_row, max_col, max_row = range_boundaries(cell_range)
    columns = [get_column_letter(c) for c in range(min_col, max_col + 1)]
    rows = range(min_row, max_row + 1)
    return _sheet_source_frame(sheet_name).reindex(index=rows, columns=columns).copy()


def _is_missing_source_value(value: object) -> bool:
    if value is None:
        return True
    try:
        return bool(pd.isna(value))
    except TypeError, ValueError:
        return False


def _is_semantically_blank_text(value: object) -> bool:
    return isinstance(value, str) and not value.replace("\u00a0", " ").strip()


def _enrich_cell_inventory(sheet_name: str) -> dict:
    """Separate raw OOXML payloads from visible, meaningful cell values."""
    info = DISCOVERY[sheet_name]
    if "semantic_populated_cells" in info:
        return info

    source = _sheet_source_frame(sheet_name)
    reader_payload_cells = set()
    stored_blank_payload_cells = set()
    stored_blank_cells = set()
    semantic_populated_cells = set()
    merged_non_anchor_payload_cells = set(info["merged_non_anchor_payload_cells"])
    for ref in info["raw_payload_cells"]:
        row, _ = _cell_position(ref)
        col = _CELL_RE.fullmatch(ref).group(1)
        value = (
            source.at[row, col]
            if row in source.index and col in source.columns
            else None
        )
        if _is_missing_source_value(value):
            continue
        reader_payload_cells.add(ref)
        if _is_semantically_blank_text(value):
            stored_blank_payload_cells.add(ref)
        if ref in merged_non_anchor_payload_cells:
            continue
        if _is_semantically_blank_text(value):
            stored_blank_cells.add(ref)
        else:
            semantic_populated_cells.add(ref)

    reader_missing_raw_payloads = set(info["raw_payload_cells"]) - reader_payload_cells
    assert reader_missing_raw_payloads <= set(
        info["merged_non_anchor_payload_cells"]
    ), (
        sheet_name,
        sorted(reader_missing_raw_payloads, key=_cell_position),
        sorted(info["merged_non_anchor_payload_cells"], key=_cell_position),
    )
    assert set(info["raw_payload_cells"]) == (
        semantic_populated_cells | stored_blank_cells | merged_non_anchor_payload_cells
    )
    assert not (semantic_populated_cells & stored_blank_cells)

    info["reader_payload_cells"] = frozenset(reader_payload_cells)
    info["stored_blank_payload_cells"] = frozenset(stored_blank_payload_cells)
    info["stored_blank_cells"] = frozenset(stored_blank_cells)
    info["semantic_populated_cells"] = frozenset(semantic_populated_cells)
    info["reader_hidden_merged_payload_cells"] = frozenset(reader_missing_raw_payloads)
    return info


def populated_row_blocks(sheet_name: str) -> tuple[str, ...]:
    frame = _sheet_source_frame(sheet_name)
    if frame.empty:
        return ()
    rows = [int(row) for row in frame.index if frame.loc[row].notna().any()]
    if not rows:
        return ()
    groups = [[rows[0]]]
    for row in rows[1:]:
        if row == groups[-1][-1] + 1:
            groups[-1].append(row)
        else:
            groups.append([row])
    result = []
    for group in groups:
        block = frame.loc[group]
        used = [col for col in block.columns if block[col].notna().any()]
        result.append(f"{used[0]}{group[0]}:{used[-1]}{group[-1]}")
    return tuple(result)


SHEET_BLOCKS = {
    name: populated_row_blocks(name) for name in workbook_formula.sheetnames
}


def inspect_candidate(sheet_name: str, cell_range: str) -> pd.DataFrame:
    return _trim_source(read_source_range(sheet_name, cell_range))


def hyperlink_inventory(sheet_name: str) -> pd.DataFrame:
    rows = []
    source = _sheet_source_frame(sheet_name)
    for link in DISCOVERY[sheet_name]["hyperlinks"]:
        ref = link["ref"]
        match = _CELL_RE.fullmatch(ref)
        display_value = None
        if match is not None:
            row = int(match.group(2))
            col = match.group(1)
            if row in source.index and col in source.columns:
                display_value = source.at[row, col]
        rows.append({**link, "display_value": display_value})
    return pd.DataFrame(rows)


def show_sheet_discovery(sheet_name: str) -> None:
    info = DISCOVERY[sheet_name]
    drawing_texts = sum(len(drawing["texts"]) for drawing in info["drawings"])
    drawing_objects = sum(len(drawing["objects"]) for drawing in info["drawings"])
    print(f"reported dimension: {info['reported_dimension']}")
    print(f"populated-cell extent: {info['content_bbox']}")
    print(
        f"populated cells: {info['nonempty_cells']}; formula cells: {info['formula_cells']}; "
        f"merged ranges: {len(info['merged_ranges'])}"
    )
    print(
        f"hyperlinks: {len(info['hyperlinks'])}; drawings: {len(info['drawings'])}; "
        f"drawing text runs: {drawing_texts}; drawing objects: {drawing_objects}"
    )
    print(f"contiguous populated row blocks: {len(SHEET_BLOCKS[sheet_name])}")

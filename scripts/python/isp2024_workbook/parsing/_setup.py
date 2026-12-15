# %% [markdown]
# # 2024 ISP inputs and assumptions workbook — semantic source reads
#
# Reads are workbook-first and use explicit source ranges. Semantic roles are
# registered as they are read so the footer can prove exact populated-cell
# coverage, detect overlap, and reject table ranges that split merged records.

# %%
from __future__ import annotations

import os
import posixpath
import re
import warnings
import zipfile
from dataclasses import dataclass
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
    """Inventory populated cells plus link/drawing metadata directly from OOXML."""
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
                objects = []
                for object_rid, (object_target, object_type) in drawing_rels.items():
                    objects.append(
                        {
                            "relationship_id": object_rid,
                            "type": object_type.rsplit("/", 1)[-1],
                            "part": _resolve_part(drawing_path, object_target),
                        }
                    )
                drawings.append(
                    {
                        "part": drawing_path,
                        "texts": texts,
                        "objects": tuple(objects),
                    }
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
workbook = load_workbook(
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
    ws = workbook[sheet_name]
    rows = [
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
        rows,
        index=pd.Index(range(min_row, max_row + 1), name="excel_row"),
        columns=[get_column_letter(c) for c in range(min_col, max_col + 1)],
    )
    _SHEET_CACHE[sheet_name] = frame
    return frame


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


def _trim_source(frame: pd.DataFrame) -> pd.DataFrame:
    return frame.dropna(axis=0, how="all").dropna(axis=1, how="all")


def _populated_refs_in_range(sheet_name: str, cell_range: str) -> frozenset[str]:
    min_col, min_row, max_col, max_row = range_boundaries(cell_range)
    result = set()
    for ref in _enrich_cell_inventory(sheet_name)["semantic_populated_cells"]:
        row, col = _cell_position(ref)
        if min_row <= row <= max_row and min_col <= col <= max_col:
            result.add(ref)
    return frozenset(result)


@dataclass(frozen=True)
class SourceRegion:
    source_sheet: str
    name: str
    role: str
    cell_range: str

    @property
    def populated_refs(self) -> frozenset[str]:
        return _populated_refs_in_range(self.source_sheet, self.cell_range)


@dataclass
class TableSet:
    name: str
    source_sheet: str
    title_range: str | None
    note_ranges: tuple[str, ...]
    table_range: str
    title: pd.DataFrame | None
    notes: tuple[pd.DataFrame, ...]
    table: pd.DataFrame

    @property
    def shape(self) -> tuple[int, int]:
        return self.table.shape


@dataclass
class TextSection:
    name: str
    source_sheet: str
    title_range: str | None
    note_ranges: tuple[str, ...]
    title: pd.DataFrame | None
    notes: tuple[pd.DataFrame, ...]


@dataclass
class SourceBlock:
    name: str
    source_sheet: str
    role: str
    cell_range: str
    data: pd.DataFrame


READ_TABLE_SETS: list[TableSet] = []
READ_TEXT_SECTIONS: list[TextSection] = []
READ_SOURCE_BLOCKS: list[SourceBlock] = []
READ_REGIONS: list[SourceRegion] = []


def _register_region(
    sheet_name: str, name: str, role: str, cell_range: str
) -> pd.DataFrame:
    if role not in {
        "navigation",
        "title",
        "note",
        "table",
        "calculation",
        "helper",
        "mixed",
    }:
        raise ValueError(f"Unknown source role: {role}")
    READ_REGIONS.append(SourceRegion(sheet_name, name, role, cell_range))
    return read_source_range(sheet_name, cell_range)


def read_table_set(
    sheet_name: str,
    name: str,
    *,
    title_range: str | None,
    note_ranges: tuple[str, ...] = (),
    table_range: str,
) -> TableSet:
    """Read one physical table with independent title, note, and table requests."""
    title = (
        _register_region(sheet_name, name, "title", title_range)
        if title_range
        else None
    )
    notes = tuple(
        _register_region(sheet_name, name, "note", cell_range)
        for cell_range in note_ranges
    )
    table = _register_region(sheet_name, name, "table", table_range)
    result = TableSet(
        name,
        sheet_name,
        title_range,
        tuple(note_ranges),
        table_range,
        title,
        notes,
        table,
    )
    READ_TABLE_SETS.append(result)
    return result


def read_text_section(
    sheet_name: str,
    name: str,
    *,
    title_range: str | None,
    note_ranges: tuple[str, ...] = (),
) -> TextSection:
    title = (
        _register_region(sheet_name, name, "title", title_range)
        if title_range
        else None
    )
    notes = tuple(
        _register_region(sheet_name, name, "note", cell_range)
        for cell_range in note_ranges
    )
    result = TextSection(
        name, sheet_name, title_range, tuple(note_ranges), title, notes
    )
    READ_TEXT_SECTIONS.append(result)
    return result


def read_source_block(
    sheet_name: str, name: str, *, role: str, cell_range: str
) -> SourceBlock:
    """Read an explicit non-table region without inventing table semantics."""
    data = _register_region(sheet_name, name, role, cell_range)
    result = SourceBlock(name, sheet_name, role, cell_range, data)
    READ_SOURCE_BLOCKS.append(result)
    return result


def show_table(table_set: TableSet) -> None:
    print(
        f"{table_set.name}: {table_set.shape[0]} rows × {table_set.shape[1]} columns "
        f"[{table_set.source_sheet}!{table_set.table_range}]"
    )
    if get_ipython() is not None:
        if table_set.title is not None:
            display(_trim_source(table_set.title))
        for note in table_set.notes:
            display(_trim_source(note))
        display(_trim_source(table_set.table))


def show_text_section(section: TextSection) -> None:
    print(f"{section.name}: text [{section.source_sheet}]")
    if get_ipython() is not None:
        if section.title is not None:
            display(_trim_source(section.title))
        for note in section.notes:
            display(_trim_source(note))


def show_source_block(block: SourceBlock) -> None:
    print(f"{block.name}: {block.role} [{block.source_sheet}!{block.cell_range}]")
    if get_ipython() is not None:
        display(_trim_source(block.data))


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


EXPECTED_SHEETS = [
    "Disclaimer",
    "Change Log",
    "Assumptions Summary",
    "Scenarios",
    "Renewable Energy Zones",
    "New Entrant Data Summary",
    "Existing Gen Data Summary",
    "Fuel Price Summary",
    "Regional Build Costs Summary",
    "Energy Policy Targets",
    "Carbon Budgets",
    "Demand and Energy Forecasts",
    "DSP",
    "Economic Growth Forecasts",
    "Energy Efficiency",
    "Rooftop PV",
    "PVNSG",
    "Battery & Plug-in EVs",
    "Fuel cell EVs",
    "EV V2G",
    "Electrification",
    "Embedded energy storages",
    "Aggregated energy storages",
    "Sub-regional demand allocation",
    "Network representation",
    "Network losses",
    "Network Capability",
    "Flow Path Augmentation options",
    "Flow Path costs forecast",
    "Transmission Reliability",
    "Maximum capacity",
    "Seasonal ratings",
    "Reserves",
    "Generation limits",
    "Maintenance",
    "Generator Reliability Settings",
    "Hydro Climate Factor",
    "Hydro Scheme Inflows",
    "Build costs",
    "Locational Cost Factors",
    "Lead time and project life",
    "Financial parameters",
    "Capacity Factors ",
    "Connection cost",
    "Connection Costs forecast",
    "REZ Augmentations Options",
    "REZ Costs forecast",
    "Non-REZ Assumptions",
    "Build limits - PHES",
    "Build limits",
    "Power System Constraints",
    "Storage properties",
    "Coal and Biomass price",
    "Gas, Liquid fuel, H2 price",
    "Retirement",
    "Heat rates",
    "Auxiliary",
    "Fixed OPEX",
    "Variable OPEX",
    "Emissions intensity",
    "H2 GPG_emissions reduction ",
    "GPG emissions reduction - BioM",
    "Marginal Loss Factors",
    "Affine Heat rates",
    "Max Ramp Rates",
    "CCGT Unit Max Capacity",
    "GPG Min Stable Level",
    "Min Up&Down Times",
    "Costs Summary - PEM",
    "Build Costs - PEM",
    "Hydrogen demand - Domestic",
    "Hydrogen demand_Export&Steel",
    "Hydrogen monthly profiles",
    "Hydrogen export ports",
    "Other hydrogen assumptions",
    "Summary Mapping",
]

# Navigation links are workbook metadata, not source-table titles.
for _sheet_name in EXPECTED_SHEETS:
    _source = _sheet_source_frame(_sheet_name)
    if (
        1 in _source.index
        and "B" in _source.columns
        and _source.at[1, "B"] == "Go to Assumptions Summary"
    ):
        _register_region(
            _sheet_name, "Assumptions Summary navigation", "navigation", "B1:B1"
        )

"""Reconstruct the Slower Growth FY2049-50 TAS deep Core residual.

The proof reads the 2026 IASR, Core workbook, and Slower Growth PLEXOS model.
It tests whether the enabled Cethana 20 h and TAS pumped-hydro 24 h candidates
can represent the residual exactly, and reports the Storage properties row
selected by ParseISP's candidate reader. Set
`PARSEISP_2026_CATALOGUE_PROJECT` when the active project lacks that reader.
`Max Units Built` sets candidate buildability limits; the proof applies no
residual-magnitude cutoff or rounding.

AEMO's 2025 ISP Methodology, §§2.1 and 2.4.6, describes linearised capacity-
outlook investment decisions and continuous, unrounded VRE, battery-storage,
and pumped-hydro development:
https://www.aemo.com.au/-/media/files/stakeholder_consultation/consultations/nem-consultations/2024/2026-isp-methodology/isp-methodology-june-2025.pdf?rev=e88a1f1bbeef447ba27692b785069a0a&sc_lang=en
"""

from __future__ import annotations

import os
import shutil
import subprocess
import xml.etree.ElementTree as ET
from datetime import date
from decimal import Decimal, localcontext
from pathlib import Path

from openpyxl import load_workbook
from openpyxl.utils import get_column_letter

SCENARIO = "Slower Growth"
CDP = "CDP4 (ODP)"
REGION = "TAS"
SUBREGION = "TAS"
DEPTH = "Deep utility-scale storage"
FINANCIAL_YEAR = "2049-50"
FY_START = date(2049, 7, 1)
CETHANA = "BOTN - Cethana - 20h"
TAS_24H = "TAS Pumped Hydro - 24h"
TAS_48H = "TAS Pumped Hydro - 48h"
PLEXOS_CANDIDATES = (CETHANA, TAS_24H, TAS_48H)
METHODOLOGY_REFERENCE = "2025 ISP Methodology §2.4.6, pp. 50 and 53"


def dec(value, label: str) -> Decimal:
    if not isinstance(value, (int, float)):
        raise TypeError(f"{label} is not numeric: {value!r}")
    return Decimal(str(value))


def show(value: Decimal) -> str:
    return format(value.normalize(), "f")


def find_header(worksheet, required: tuple[str, ...]) -> tuple[int, tuple]:
    for row_number, row in enumerate(worksheet.iter_rows(values_only=True), start=1):
        if all(label in row for label in required):
            return row_number, row
    raise KeyError(f"Header {required!r} not found on {worksheet.title}")


def unique_row(worksheet, header_row: int, header: tuple, key_field: str, key: str):
    key_column = header.index(key_field)
    matches = [
        (row_number, row)
        for row_number, row in enumerate(
            worksheet.iter_rows(min_row=header_row + 1, values_only=True),
            start=header_row + 1,
        )
        if row[key_column] == key
    ]
    if len(matches) != 1:
        raise ValueError(
            f"Expected one {key!r} row on {worksheet.title}; found {len(matches)}"
        )
    return matches[0]


def read_iasr_evidence(path: Path) -> dict:
    workbook = load_workbook(path, read_only=True, data_only=True)
    try:
        summary = workbook["Summary Mapping"]
        summary_header_row, summary_header = find_header(
            summary,
            (
                "IASR ID / DLT names",
                "Power Station",
                "Technology Type",
                "Sub-region",
                "Status",
            ),
        )
        summary_row_number, summary_row = unique_row(
            summary,
            summary_header_row,
            summary_header,
            "IASR ID / DLT names",
            CETHANA,
        )
        summary_fields = {
            name: summary_row[summary_header.index(name)]
            for name in ("Power Station", "Technology Type", "Sub-region", "Status")
        }

        storage = workbook["Storage properties"]
        storage_header_row, storage_header = find_header(
            storage,
            (
                "Power Station / Technology",
                "Installed capacity (MW)",
                "Storage capacity (hours)",
            ),
        )
        storage_rows = {}
        storage_key_column = storage_header.index("Power Station / Technology")
        storage_power_column = storage_key_column + 1
        storage_duration_column = storage_key_column + 2
        if (
            storage_header[storage_power_column] != "Installed capacity (MW)"
            or storage_header[storage_duration_column] != "Storage capacity (hours)"
        ):
            raise ValueError("Unexpected New Entrant Storage properties column order")
        for row_number, row in enumerate(
            storage.iter_rows(min_row=storage_header_row + 1, values_only=True),
            start=storage_header_row + 1,
        ):
            key = row[storage_key_column]
            if key in (
                CETHANA,
                "Pumped Hydro (24hrs storage)",
                "Pumped Hydro (48hrs storage)",
            ):
                if key in storage_rows:
                    raise ValueError(
                        f"Duplicate New Entrant storage-properties key {key!r}"
                    )
                storage_rows[key] = {
                    "row": row_number,
                    "installed_capacity_mw": dec(
                        row[storage_power_column], f"{key} installed capacity"
                    ),
                    "duration_hours": dec(
                        row[storage_duration_column], f"{key} duration"
                    ),
                }
        if set(storage_rows) != {
            CETHANA,
            "Pumped Hydro (24hrs storage)",
            "Pumped Hydro (48hrs storage)",
        }:
            raise KeyError(
                f"Missing required New Entrant Storage properties rows: {storage_rows}"
            )
        return {
            "summary_row": summary_row_number,
            "summary": summary_fields,
            "storage_rows": storage_rows,
        }
    finally:
        workbook.close()


def read_core_target(path: Path) -> dict:
    workbook = load_workbook(path, read_only=True, data_only=True)
    try:
        result = {}
        for sheet in ("Storage Capacity", "Storage Energy"):
            worksheet = workbook[sheet]
            header = next(worksheet.iter_rows(min_row=3, max_row=3, values_only=True))
            year_column = header.index(FINANCIAL_YEAR)
            matches = [
                (row_number, row)
                for row_number, row in enumerate(
                    worksheet.iter_rows(min_row=4, values_only=True), start=4
                )
                if row[:4] == (CDP, REGION, SUBREGION, DEPTH)
            ]
            if len(matches) != 1:
                raise ValueError(
                    f"Expected one {sheet} TAS deep row; found {len(matches)}"
                )
            row_number, row = matches[0]
            result[sheet] = {
                "row": row_number,
                "cell": f"{get_column_letter(year_column + 1)}{row_number}",
                "value": dec(row[year_column], f"{sheet} {FINANCIAL_YEAR}"),
            }
        result["power_mw"] = result["Storage Capacity"]["value"]
        result["energy_gwh"] = result["Storage Energy"]["value"]
        result["energy_mwh"] = result["energy_gwh"] * Decimal(1000)
        result["capacity_cell"] = result["Storage Capacity"]["cell"]
        result["energy_cell"] = result["Storage Energy"]["cell"]
        return result
    finally:
        workbook.close()


def read_plexos_storage(path: Path) -> dict[str, dict]:
    root = ET.parse(path).getroot()
    namespace = root.tag[1 : root.tag.index("}")]
    ns = {"x": namespace}

    def text(element, field):
        return element.findtext(f"x:{field}", namespaces=ns)

    objects = {}
    for element in root.findall("x:t_object", ns):
        name = text(element, "name") or ""
        if name in PLEXOS_CANDIDATES and text(element, "class_id") == "7":
            object_id = text(element, "object_id")
            if name in objects:
                raise ValueError(
                    f"Multiple exact class-7 PLEXOS objects named {name!r}"
                )
            objects[name] = object_id
    if set(objects) != set(PLEXOS_CANDIDATES):
        raise KeyError(f"Missing exact class-7 PLEXOS candidate objects: {objects}")

    property_names = {
        text(element, "property_id"): text(element, "name")
        for element in root.findall("x:t_property", ns)
    }
    memberships = {
        text(element, "membership_id"): text(element, "child_object_id")
        for element in root.findall("x:t_membership", ns)
        if text(element, "parent_class_id") == "1"
        and text(element, "child_class_id") == "7"
    }
    object_memberships = {
        name: {
            membership
            for membership, object_id in memberships.items()
            if object_id == target_id
        }
        for name, target_id in objects.items()
    }
    if any(not member_ids for member_ids in object_memberships.values()):
        raise ValueError(
            f"A PLEXOS candidate has no system membership: {object_memberships}"
        )

    date_from = {
        text(element, "data_id"): date.fromisoformat(text(element, "date")[:10])
        for element in root.findall("x:t_date_from", ns)
    }
    records = {
        name: {prop: [] for prop in ("Max Power", "Capacity", "Max Units Built")}
        for name in objects
    }
    for element in root.findall("x:t_data", ns):
        membership = text(element, "membership_id")
        property_name = property_names.get(text(element, "property_id"))
        if property_name not in ("Max Power", "Capacity", "Max Units Built"):
            continue
        owner = next(
            (
                name
                for name, member_ids in object_memberships.items()
                if membership in member_ids
            ),
            None,
        )
        if owner is None:
            continue
        data_id = text(element, "data_id")
        value = Decimal(text(element, "value"))
        records[owner][property_name].append((date_from.get(data_id), value))

    result = {}
    for name, properties in records.items():
        result[name] = properties
    return result


def unique_static_value(
    records: list[tuple[date | None, Decimal]], label: str
) -> Decimal:
    values = {value for _, value in records}
    if len(values) != 1:
        raise ValueError(f"Expected one static {label} value; found {records!r}")
    return next(iter(values))


def production_catalogue_probe(
    root: Path,
) -> tuple[dict, list[str], list[tuple[str, Decimal]]]:
    iasr_path = (
        root
        / "data"
        / "ISP26"
        / "pisp-downloads"
        / "2026-isp-inputs-and-assumptions-workbook.xlsm"
    )
    if not iasr_path.is_file():
        raise FileNotFoundError(f"IASR workbook not found: {iasr_path}")
    julia = shutil.which("julia")
    if julia is None:
        raise FileNotFoundError(
            "Julia is required to query ParseISP's production catalogue reader"
        )
    project_root = Path(
        os.environ.get("PARSEISP_2026_CATALOGUE_PROJECT", str(root))
    ).resolve()
    if not (project_root / "Project.toml").is_file():
        raise FileNotFoundError(f"ParseISP catalogue project not found: {project_root}")
    project_revision = subprocess.run(
        ["git", "-C", str(project_root), "rev-parse", "HEAD"],
        check=True,
        capture_output=True,
        text=True,
    ).stdout.strip()
    project_dirty_paths = [
        line[3:]
        for line in subprocess.run(
            ["git", "-C", str(project_root), "status", "--porcelain"],
            check=True,
            capture_output=True,
            text=True,
        ).stdout.splitlines()
        if line[3:] != "data"
    ]
    expression = r"""
using ParseISP
iasr = ARGS[1]
catalogue = ParseISP.build_isp2026_asset_properties(ParseISP.read_isp2026_inputs_workbook(iasr))
candidates = ParseISP.build_isp2026_new_entrant_storage_candidates(catalogue)
key = "BOTN - Cethana - 20h"
ci = findfirst(==(key), candidates.candidate_asset_key)
ai = findfirst(==(key), catalogue.asset_key)
(ci === nothing || ai === nothing) && error("Cethana candidate is missing from production catalogue")
println("PRODUCTION\t", key, "\t", candidates.technology[ci], "\t", candidates.duration_hours[ci], "\t", catalogue.storage_source_row[ai], "\t", catalogue.duration_hours[ai], "\t", catalogue.source_row[ai])
named_tas_deep = [i for i in 1:size(catalogue, 1) if catalogue.source_section[i] == :named_asset && catalogue.subregion[i] == "TAS" && !ismissing(catalogue.duration_hours[i]) && catalogue.duration_hours[i] > 12]
println("NAMED_TAS_DEEP\t", join(catalogue.asset_key[named_tas_deep], ","))
tas_candidates = [i for i in 1:size(candidates, 1) if candidates.subregion[i] == "TAS" && candidates.depth[i] == :deep]
println("TAS_CANDIDATES\t", join([string(candidates.candidate_asset_key[i], "=", candidates.duration_hours[i]) for i in tas_candidates], ","))
"""
    probe = subprocess.run(
        [julia, f"--project={project_root}", "-e", expression, str(iasr_path)],
        cwd=project_root,
        check=False,
        capture_output=True,
        text=True,
        timeout=180,
    )
    if probe.returncode:
        raise RuntimeError(
            "ParseISP production-catalogue probe failed "
            f"(exit {probe.returncode}):\n{probe.stderr}\n{probe.stdout}"
        )
    output = probe.stdout.splitlines()
    results = {}
    for line in output:
        fields = line.split("\t")
        if fields[0] in ("PRODUCTION", "NAMED_TAS_DEEP", "TAS_CANDIDATES"):
            results[fields[0]] = fields[1:]
    if set(results) != {"PRODUCTION", "NAMED_TAS_DEEP", "TAS_CANDIDATES"}:
        raise RuntimeError(
            f"Production catalogue probe returned incomplete output: {output!r}"
        )
    production = {
        "project_root": project_root,
        "project_revision": project_revision,
        "project_dirty_paths": project_dirty_paths,
        "key": results["PRODUCTION"][0],
        "technology": results["PRODUCTION"][1],
        "candidate_duration": Decimal(results["PRODUCTION"][2]),
        "storage_source_row": int(results["PRODUCTION"][3]),
        "canonical_duration": Decimal(results["PRODUCTION"][4]),
        "summary_source_row": int(results["PRODUCTION"][5]),
    }
    named_tas_deep = [key for key in results["NAMED_TAS_DEEP"] if key]
    tas_candidates = []
    for item in results["TAS_CANDIDATES"][0].split(","):
        if item:
            key, hours = item.rsplit("=", 1)
            tas_candidates.append((key, Decimal(hours)))
    return production, named_tas_deep, tas_candidates


def main() -> None:
    root = Path(__file__).resolve().parents[3]
    cache = root / "data" / "ISP26" / "pisp-downloads"
    iasr_path = cache / "2026-isp-inputs-and-assumptions-workbook.xlsm"
    core_path = cache / "Core scenarios" / f"2026 ISP - {SCENARIO} - Core.xlsx"
    plexos_path = (
        cache
        / "2026 ISP Model"
        / f"2026 ISP {SCENARIO}"
        / f"2026 ISP {SCENARIO} Model.xml"
    )
    for path in (iasr_path, core_path, plexos_path):
        if not path.is_file():
            raise FileNotFoundError(path)

    iasr = read_iasr_evidence(iasr_path)
    core = read_core_target(core_path)
    plexos = read_plexos_storage(plexos_path)
    production, named_tas_deep, production_tas_candidates = production_catalogue_probe(
        root
    )

    if iasr["summary"]["Technology Type"] != "Pumped Hydro (24hrs storage)":
        raise AssertionError(iasr["summary"])
    if (
        iasr["summary"]["Sub-region"] != SUBREGION
        or iasr["summary"]["Status"] != "New Entrant"
    ):
        raise AssertionError(iasr["summary"])

    properties = iasr["storage_rows"]
    cethana_source_hours = properties[CETHANA]["duration_hours"]
    generic_24_source_hours = properties["Pumped Hydro (24hrs storage)"][
        "duration_hours"
    ]
    generic_48_source_hours = properties["Pumped Hydro (48hrs storage)"][
        "duration_hours"
    ]
    if (
        cethana_source_hours,
        generic_24_source_hours,
        generic_48_source_hours,
    ) != tuple(Decimal(value) for value in (20, 24, 48)):
        raise AssertionError(
            (cethana_source_hours, generic_24_source_hours, generic_48_source_hours)
        )

    if production["candidate_duration"] != production["canonical_duration"]:
        raise AssertionError(production)
    if production["candidate_duration"] not in (Decimal("20.0"), Decimal("24.0")):
        raise AssertionError(production)
    if production["storage_source_row"] not in {
        properties[CETHANA]["row"],
        properties["Pumped Hydro (24hrs storage)"]["row"],
    }:
        raise AssertionError(production)
    if named_tas_deep:
        raise AssertionError(
            f"TAS has named deep storage rows not included in this residual proof: {named_tas_deep}"
        )
    expected_production_candidates = {
        CETHANA: production["candidate_duration"],
        TAS_24H: Decimal("24.0"),
        TAS_48H: Decimal("48.0"),
    }
    if dict(production_tas_candidates) != expected_production_candidates:
        raise AssertionError(production_tas_candidates)

    candidate_data = {}
    for name in PLEXOS_CANDIDATES:
        candidate_data[name] = {}
        for property_name in ("Max Power", "Capacity"):
            candidate_data[name][property_name] = unique_static_value(
                plexos[name][property_name], f"{name} {property_name}"
            )
        candidate_data[name]["Max Units Built"] = plexos[name]["Max Units Built"]
        if not candidate_data[name]["Max Units Built"]:
            raise ValueError(f"{name} has no Max Units Built record")
        latest = max(
            (
                record
                for record in candidate_data[name]["Max Units Built"]
                if record[0] is not None
            ),
            key=lambda record: record[0],
        )
        candidate_data[name]["max_units_built"] = latest[1]
        candidate_data[name]["max_units_date"] = latest[0]
        candidate_data[name]["enabled"] = latest[1] > 0
        candidate_data[name]["duration_hours"] = (
            candidate_data[name]["Capacity"] / candidate_data[name]["Max Power"]
        )
        if latest[0] > FY_START:
            raise AssertionError(f"{name} is not available by {FINANCIAL_YEAR}")

    if not candidate_data[CETHANA]["enabled"] or not candidate_data[TAS_24H]["enabled"]:
        raise AssertionError(
            "Cethana 20 h and TAS 24 h must have positive build limits"
        )
    if candidate_data[TAS_48H]["enabled"]:
        raise AssertionError("TAS 48 h must be explicitly disabled in this scenario")
    model_duration_20 = candidate_data[CETHANA]["duration_hours"]
    model_duration_24 = candidate_data[TAS_24H]["duration_hours"]
    if (
        model_duration_20,
        model_duration_24,
        candidate_data[TAS_48H]["duration_hours"],
    ) != (
        Decimal(20),
        Decimal(24),
        Decimal(48),
    ):
        raise AssertionError(candidate_data)

    p = core["power_mw"]
    e = core["energy_mwh"]
    with localcontext() as context:
        context.prec = 50
        x24 = (e - model_duration_20 * p) / (model_duration_24 - model_duration_20)
        x20 = p - x24
        implied_duration = e / p
        if min(x20, x24) <= 0:
            raise AssertionError((x20, x24))
        if x20 + x24 != p or x20 * model_duration_20 + x24 * model_duration_24 != e:
            raise AssertionError((x20, x24, p, e))

    print(
        f"AEMO method: continuous, unrounded storage builds ({METHODOLOGY_REFERENCE})"
    )
    print(f"Core {FINANCIAL_YEAR} TAS deep: {p} MW / {e} MWh")
    print(
        f"Core source cells: Storage Capacity!{core['capacity_cell']}; Storage Energy!{core['energy_cell']}"
    )
    print(
        f"IASR Summary Mapping row {iasr['summary_row']}: {CETHANA} is "
        f"{iasr['summary']['Technology Type']}"
    )
    print(
        "IASR New Entrant Storage properties rows: "
        f"Cethana row {properties[CETHANA]['row']} = {cethana_source_hours} h; "
        f"generic 24 h row {properties['Pumped Hydro (24hrs storage)']['row']} = "
        f"{generic_24_source_hours} h; generic 48 h "
        f"row {properties['Pumped Hydro (48hrs storage)']['row']} = {generic_48_source_hours} h"
    )
    selected_storage_identity = next(
        key
        for key, row in properties.items()
        if row["row"] == production["storage_source_row"]
    )
    print("Catalogue reader revision:", production["project_revision"])
    print(
        "Catalogue reader source has uncommitted changes:",
        bool(production["project_dirty_paths"]),
    )
    print("Production named TAS deep assets: none")
    print(
        "Production canonical candidate: "
        f"{production['key']} -> {production['technology']}, "
        f"duration={production['candidate_duration']} h, "
        f"storage source row={production['storage_source_row']} "
        f"({selected_storage_identity})"
    )
    if production["candidate_duration"] == cethana_source_hours:
        print(
            "Finding: the inspected candidate reader uses Cethana's source-specific 20 h row."
        )
    else:
        print(
            "Finding: the inspected candidate reader uses the generic 24 h row, not Cethana's source-specific 20 h row."
        )
    print(
        "Production TAS deep candidate pool: "
        + ", ".join(
            f"{key}={show(hours)} h" for key, hours in production_tas_candidates
        )
    )
    for name in PLEXOS_CANDIDATES:
        item = candidate_data[name]
        state = "enabled" if item["enabled"] else "explicitly disabled"
        print(
            f"PLEXOS class-7 {name}: Max Power={item['Max Power']} MW, "
            f"Capacity={item['Capacity']} MWh, Max Units Built={item['max_units_built']} "
            f"from {item['max_units_date']} ({state})"
        )
    print(
        "Exact continuous mix using PLEXOS ratios: "
        f"Cethana 20 h = {show(x20)} MW; TAS 24 h = {show(x24)} MW; "
        f"total = {show(x20 + x24)} MW / "
        f"{show(x20 * model_duration_20 + x24 * model_duration_24)} MWh"
    )
    print(f"Core implied duration: {show(implied_duration)} h")
    print(
        "PASS: the enabled 20 h/24 h PLEXOS candidates exactly reproduce the Core TAS deep residual without rounding it to zero."
    )


if __name__ == "__main__":
    main()

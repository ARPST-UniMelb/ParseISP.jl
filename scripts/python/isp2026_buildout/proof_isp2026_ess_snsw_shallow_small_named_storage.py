"""Reconcile 2026 ISP Slower Growth Core SNSW shallow storage to named assets.

Sources: the 2026 ISP Inputs and Assumptions workbook, Slower Growth Core
workbook, and Slower Growth PLEXOS model XML.
"""

from __future__ import annotations

import re
import xml.etree.ElementTree as ET
from datetime import date, datetime
from decimal import Decimal
from pathlib import Path

from openpyxl import load_workbook

SCENARIO = "Slower Growth"
CDP = "CDP4 (ODP)"
REGION = "NSW"
SUBREGION = "SNSW"
DEPTH = "Shallow utility-scale storage"
LEGACY_POWER_CUTOFF_MW = Decimal(30)
SOURCE_PRECISION = Decimal("0.1")
CHECK_FYS = ("2026-27", "2032-33", "2033-34")
EXPECTED_ASSETS = {
    "2026-27": {
        "DPNTB1",
        "QBYNB1",
        "RESS1G",
        "RIVNB2",
        "BHBG1",
        "CAPBES1",
        "Lockhart Hybrid Facility - Battery",
        "Williamsdale BESS",
    },
    "2032-33": {
        "DPNTB1",
        "QBYNB1",
        "RESS1G",
        "RIVNB2",
        "BHBG1",
        "CAPBES1",
        "Lockhart Hybrid Facility - Battery",
        "Williamsdale BESS",
        "Blind Creek Solar Farm BESS",
    },
    "2033-34": {
        "DPNTB1",
        "RESS1G",
        "RIVNB2",
        "BHBG1",
        "CAPBES1",
        "Lockhart Hybrid Facility - Battery",
        "Williamsdale BESS",
        "Blind Creek Solar Farm BESS",
    },
}
EXPECTED_SMALL_ASSETS = {
    "DPNTB1",
    "QBYNB1",
    "Lockhart Hybrid Facility - Battery",
}


def source_number(value, label: str) -> Decimal:
    if not isinstance(value, (int, float)):
        raise TypeError(f"{label} is not numeric: {value!r}")
    return Decimal(str(value))


def published_tenth(value: Decimal) -> Decimal:
    # Core energy is published to 0.0001 GWh, equivalent to 0.1 MWh.
    return value.quantize(SOURCE_PRECISION)


def source_date(value, label: str) -> date | None:
    if value is None:
        return None
    if isinstance(value, datetime):
        return value.date()
    if isinstance(value, date):
        return value
    raise TypeError(f"{label} is not a date: {value!r}")


def indexed_rows(
    worksheet, key_label: str, header_match
) -> dict[str, tuple[int, list, tuple]]:
    iterator = enumerate(worksheet.iter_rows(values_only=True), start=1)
    for header_number, header in iterator:
        if header_match(header):
            break
    else:
        raise KeyError(f"Header not found on {worksheet.title}")

    key_index = header.index(key_label)
    rows = {}
    for row_number, row in iterator:
        key = row[key_index]
        if not isinstance(key, str) or not key.strip():
            continue
        if key in rows:
            raise ValueError(f"Duplicate {key_label} {key!r} on {worksheet.title}")
        rows[key] = (row_number, list(header), row)
    return rows


def read_core_targets(path: Path) -> tuple[dict, dict]:
    workbook = load_workbook(path, read_only=True, data_only=True)
    try:
        outputs = {}
        for sheet in ("Storage Capacity", "Storage Energy"):
            worksheet = workbook[sheet]
            header = next(worksheet.iter_rows(min_row=3, max_row=3, values_only=True))
            years = {
                value: index
                for index, value in enumerate(header)
                if isinstance(value, str)
            }
            matches = []
            for row_number, row in enumerate(
                worksheet.iter_rows(min_row=4, values_only=True), start=4
            ):
                if row[:4] == (CDP, REGION, SUBREGION, DEPTH):
                    matches.append((row_number, row))
            if len(matches) != 1:
                raise ValueError(
                    f"Expected one {sheet} SNSW shallow row, found {len(matches)}"
                )
            outputs[sheet] = {
                fy: source_number(matches[0][1][index], f"{sheet} {fy}")
                for fy, index in years.items()
                if fy in CHECK_FYS
            }
        return outputs["Storage Capacity"], outputs["Storage Energy"]
    finally:
        workbook.close()


def read_named_assets(workbook_path: Path) -> list[dict]:
    workbook = load_workbook(workbook_path, read_only=True, data_only=True)
    try:
        summary = indexed_rows(
            workbook["Summary Mapping"],
            "IASR ID / DLT names",
            lambda row: "IASR ID / DLT names" in row,
        )
        maximum = indexed_rows(
            workbook["Maximum capacity"],
            "IASR ID",
            lambda row: "IASR ID" in row,
        )
        seasonal = indexed_rows(
            workbook["Seasonal ratings"],
            "IASR ID",
            lambda row: len(row) > 34 and row[1] == "IASR ID" and row[25] == 2025,
        )
        retirement = indexed_rows(
            workbook["Retirement"],
            "IASR ID",
            lambda row: (
                "IASR ID" in row and "Expected Closure Year (Calendar year)" in row
            ),
        )

        assets = []
        named_statuses = {"Existing", "Committed", "Anticipated"}
        for asset_key, (summary_row, summary_header, summary_values) in summary.items():
            summary_columns = {
                name: summary_header.index(name)
                for name in (
                    "Power Station",
                    "Technology Type",
                    "Region",
                    "Sub-region",
                    "Status",
                )
            }
            if (
                summary_values[summary_columns["Region"]] != REGION
                or summary_values[summary_columns["Sub-region"]] != SUBREGION
                or summary_values[summary_columns["Status"]] not in named_statuses
            ):
                continue

            technology = str(summary_values[summary_columns["Technology Type"]])
            duration_match = re.search(
                r"\((\d+(?:\.\d+)?)\s*hrs? storage\)", technology
            )
            if not technology.startswith("Battery storage") or duration_match is None:
                continue
            if Decimal(duration_match.group(1)) >= 4:
                continue
            if (
                asset_key not in maximum
                or asset_key not in seasonal
                or asset_key not in retirement
            ):
                raise KeyError(
                    f"Named shallow SNSW asset {asset_key!r} lacks a source row"
                )

            max_row, max_header, max_values = maximum[asset_key]
            seasonal_row, seasonal_header, seasonal_values = seasonal[asset_key]
            retirement_row, retirement_header, retirement_values = retirement[asset_key]
            max_columns = {
                name: max_header.index(name)
                for name in (
                    "Power Station",
                    "Installed capacity (MW)",
                    "Storage Capacity (MWh)",
                    "Commissioning date",
                )
            }
            retirement_columns = {
                "Expected Closure Year (Calendar year)": retirement_header.index(
                    "Expected Closure Year (Calendar year)"
                )
            }
            winter_years = seasonal_header[25:35]
            if winter_years != tuple(range(2025, 2035)) and winter_years != list(
                range(2025, 2035)
            ):
                raise ValueError(f"Unexpected Winter-year headers: {winter_years!r}")

            commission = source_date(
                max_values[max_columns["Commissioning date"]],
                f"{asset_key} commissioning date",
            )
            status = summary_values[summary_columns["Status"]]
            if commission is None and status != "Existing":
                raise ValueError(
                    f"{asset_key} has no commissioning date and is not Existing"
                )
            closure_value = retirement_values[
                retirement_columns["Expected Closure Year (Calendar year)"]
            ]
            if not isinstance(closure_value, int):
                raise TypeError(f"{asset_key} has no numeric expected closure year")

            assets.append(
                {
                    "key": asset_key,
                    "station": max_values[max_columns["Power Station"]],
                    "status": status,
                    "nameplate_mw": source_number(
                        max_values[max_columns["Installed capacity (MW)"]],
                        f"{asset_key} Maximum capacity MW",
                    ),
                    "energy_mwh": source_number(
                        max_values[max_columns["Storage Capacity (MWh)"]],
                        f"{asset_key} Storage capacity MWh",
                    ),
                    "commission": commission,
                    "closure_year": closure_value,
                    "winter_mw": {
                        int(year): source_number(
                            seasonal_values[25 + offset],
                            f"{asset_key} Winter {year} MW",
                        )
                        for offset, year in enumerate(winter_years)
                    },
                    "rows": {
                        "Summary Mapping": summary_row,
                        "Maximum capacity": max_row,
                        "Seasonal ratings": seasonal_row,
                        "Retirement": retirement_row,
                    },
                }
            )
        return assets
    finally:
        workbook.close()


def active_in_fy(asset: dict, financial_year: str) -> bool:
    fy_start = int(financial_year[:4])
    next_july = date(fy_start + 1, 7, 1)
    commissioned = asset["commission"] is None or asset["commission"] < next_july
    not_retired_at_fy_start = asset["closure_year"] > fy_start
    return commissioned and not_retired_at_fy_start


def summed_stock(assets: list[dict], financial_year: str) -> tuple[Decimal, Decimal]:
    winter_year = int(financial_year[:4]) + 1
    return (
        sum((asset["winter_mw"][winter_year] for asset in assets), Decimal(0)),
        sum((asset["energy_mwh"] for asset in assets), Decimal(0)),
    )


def model_retirement_date(path: Path, asset_key: str) -> date:
    root = ET.parse(path).getroot()
    namespace = root.tag[1 : root.tag.index("}")]
    ns = {"x": namespace}
    text = lambda element, field: element.findtext(f"x:{field}", namespaces=ns)

    objects = [
        element
        for element in root.findall("x:t_object", ns)
        if text(element, "name") == asset_key and text(element, "class_id") == "7"
    ]
    if len(objects) != 1:
        raise ValueError(
            f"Expected one class-7 PLEXOS object for {asset_key}, found {len(objects)}"
        )
    object_id = text(objects[0], "object_id")

    units_property_ids = {
        text(element, "property_id")
        for element in root.findall("x:t_property", ns)
        if text(element, "name") == "Units"
    }
    membership_ids = {
        text(element, "membership_id")
        for element in root.findall("x:t_membership", ns)
        if text(element, "parent_class_id") == "1"
        and text(element, "child_class_id") == "7"
        and text(element, "child_object_id") == object_id
    }
    dates = {
        text(element, "data_id"): text(element, "date")[:10]
        for element in root.findall("x:t_date_from", ns)
    }
    records = []
    for element in root.findall("x:t_data", ns):
        if (
            text(element, "membership_id") in membership_ids
            and text(element, "property_id") in units_property_ids
        ):
            data_id = text(element, "data_id")
            records.append(
                (date.fromisoformat(dates[data_id]), Decimal(text(element, "value")))
            )
    records.sort()
    if [value for _, value in records] != [Decimal(1), Decimal(0)]:
        raise ValueError(f"Unexpected {asset_key} PLEXOS Units records: {records!r}")
    return records[-1][0]


def main() -> None:
    root = Path(__file__).resolve().parents[3]
    cache = root / "data" / "ISP26" / "pisp-downloads"
    iasr_path = cache / "2026-isp-inputs-and-assumptions-workbook.xlsm"
    core_path = cache / "Core scenarios" / f"2026 ISP - {SCENARIO} - Core.xlsx"
    model_path = (
        cache
        / "2026 ISP Model"
        / f"2026 ISP {SCENARIO}"
        / f"2026 ISP {SCENARIO} Model.xml"
    )
    for path in (iasr_path, core_path, model_path):
        if not path.is_file():
            raise FileNotFoundError(path)

    assets = read_named_assets(iasr_path)
    core_mw, core_gwh = read_core_targets(core_path)
    qby_retirement = model_retirement_date(model_path, "QBYNB1")
    qby = next(asset for asset in assets if asset["key"] == "QBYNB1")

    if qby["closure_year"] != 2033 or qby_retirement != date(2033, 7, 1):
        raise AssertionError((qby["closure_year"], qby_retirement))

    summaries = {}
    for financial_year in CHECK_FYS:
        active = [asset for asset in assets if active_in_fy(asset, financial_year)]
        observed_ids = {asset["key"] for asset in active}
        if observed_ids != EXPECTED_ASSETS[financial_year]:
            raise AssertionError((financial_year, sorted(observed_ids)))

        all_named = summed_stock(active, financial_year)
        legacy_named_assets = [
            asset for asset in active if asset["nameplate_mw"] > LEGACY_POWER_CUTOFF_MW
        ]
        excluded_assets = [
            asset for asset in active if asset["nameplate_mw"] <= LEGACY_POWER_CUTOFF_MW
        ]
        legacy_named = summed_stock(legacy_named_assets, financial_year)
        excluded = summed_stock(excluded_assets, financial_year)
        core = (
            core_mw[financial_year],
            core_gwh[financial_year] * Decimal(1000),
        )
        residual = (core[0] - legacy_named[0], core[1] - legacy_named[1])
        full_residual = (core[0] - all_named[0], core[1] - all_named[1])

        expected_small = (
            EXPECTED_SMALL_ASSETS
            if financial_year != "2033-34"
            else EXPECTED_SMALL_ASSETS - {"QBYNB1"}
        )
        if {asset["key"] for asset in excluded_assets} != expected_small:
            raise AssertionError(
                (financial_year, sorted(asset["key"] for asset in excluded_assets))
            )
        if tuple(published_tenth(value) for value in all_named) != tuple(
            published_tenth(value) for value in core
        ):
            raise AssertionError((financial_year, all_named, core))
        if tuple(published_tenth(value) for value in full_residual) != (
            Decimal("0.0"),
            Decimal("0.0"),
        ):
            raise AssertionError((financial_year, full_residual))

        summaries[financial_year] = {
            "active": active,
            "core": core,
            "all_named": all_named,
            "legacy_named": legacy_named,
            "excluded": excluded,
            "residual": residual,
        }

    expected_residuals = {
        "2026-27": (Decimal("44.9"), Decimal("90.1")),
        "2032-33": (Decimal("44.9"), Decimal("90.1")),
        "2033-34": (Decimal("34.9"), Decimal("70.1")),
    }
    for financial_year, expected in expected_residuals.items():
        actual = tuple(
            published_tenth(value) for value in summaries[financial_year]["residual"]
        )
        if actual != expected:
            raise AssertionError((financial_year, actual, expected))

    small_2026 = summaries["2026-27"]["excluded"]
    nominal_two_hour_energy = small_2026[0] * Decimal(2)
    energy_above_nominal_two_hour = small_2026[1] - nominal_two_hour_energy
    if energy_above_nominal_two_hour != Decimal("0.3"):
        raise AssertionError(energy_above_nominal_two_hour)

    core_drop = (
        summaries["2033-34"]["core"][0] - summaries["2032-33"]["core"][0],
        summaries["2033-34"]["core"][1] - summaries["2032-33"]["core"][1],
    )
    if core_drop != (Decimal("-10.0"), Decimal("-20.0")):
        raise AssertionError(core_drop)

    print(f"Source: {iasr_path.name}; Core: {core_path.name}")
    print("SNSW shallow named assets in FY2026-27 (Winter 2027 MW / source MWh):")
    for asset in sorted(summaries["2026-27"]["active"], key=lambda item: item["key"]):
        print(
            f"  {asset['key']} ({asset['station']}): {asset['winter_mw'][2027]} MW / "
            f"{asset['energy_mwh']} MWh ({asset['status']})"
        )
    print("Small assets selected by the old cutoff, with IASR worksheet rows:")
    for asset in sorted(
        (
            asset
            for asset in summaries["2026-27"]["active"]
            if asset["nameplate_mw"] <= LEGACY_POWER_CUTOFF_MW
        ),
        key=lambda item: item["key"],
    ):
        print(
            f"  {asset['key']}: Summary Mapping row {asset['rows']['Summary Mapping']}, "
            f"Maximum capacity row {asset['rows']['Maximum capacity']}, "
            f"Seasonal ratings row {asset['rows']['Seasonal ratings']}, "
            f"Retirement row {asset['rows']['Retirement']}"
        )
    print("\nCore and named-side reconstruction (MW / MWh):")
    for financial_year in CHECK_FYS:
        result = summaries[financial_year]
        core_mwh = published_tenth(result["core"][1])
        named_mwh = published_tenth(result["all_named"][1])
        omitted_mwh = published_tenth(result["excluded"][1])
        residual = tuple(published_tenth(value) for value in result["residual"])
        print(
            f"  {financial_year}: Core {published_tenth(result['core'][0])}/{core_mwh}; "
            f"all named {published_tenth(result['all_named'][0])}/{named_mwh}; "
            f"old >30 MW selection residual {residual}; excluded small stock "
            f"{published_tenth(result['excluded'][0])}/{omitted_mwh}"
        )
    print(
        f"\nQueanbeyan expected closure year: {qby['closure_year']}; "
        f"Slower Growth class-7 PLEXOS Units retirement: {qby_retirement.isoformat()}"
    )
    print(
        "Core stock change from FY2032-33 to FY2033-34: "
        f"{core_drop[0]} MW / {core_drop[1]} MWh"
    )
    print(
        "Small named energy above a nominal 2 h comparator: "
        f"{energy_above_nominal_two_hour} MWh"
    )
    print(
        "PASS: the 44.9/90.1 residual is exactly named stock omitted by the 30 MW filter."
    )
    print(
        "PASS: the later 34.9/70.1 residual is the same stock after Queanbeyan retires."
    )
    print("PASS: Core SNSW shallow stock is fully explained by named assets.")


if __name__ == "__main__":
    main()

# ---
# jupyter:
#   jupytext:
#     formats: ipynb,py:percent
#     text_representation:
#       extension: .py
#       format_name: percent
#       format_version: '1.3'
#   kernelspec:
#     display_name: Python 3
#     language: python
#     name: python3
# ---

# %% [markdown]
# # Can REZ detail preserve the bus totals?
#
# A finer location is useful only if its membership is defensible and its sum preserves the existing bus representation. Three questions guide this investigation: how much of the named utility-VRE inventory already has a usable REZ; which general mapping rule improves coverage without guessing; and which remaining cases need individual source evidence?
#
# The 2024 and 2026 ISP workbooks remain separate sources. Solar and wind are examined together, with offshore wind included in the wind schedule family, as in `src/parsers/ParseISP-output-generator.jl`.
#
# **Boundary.** This is a source investigation. A signed balancing residual can expose missing accounting, but cannot identify a physical REZ or prove that half-hourly availability is unchanged. Production output equality remains a separate gate.

# %% [markdown]
# ## Read the released sources
#
# Inventory geography and nameplate MW come from `Existing Gen Data Summary`. The 2024 sample follows the existing and committed blocks used by `ParseISP-2024traces.jl`; the 2026 sample retains all named utility-VRE statuses separately. Future projects are coverage evidence, not extra capacity to add to Core.
#
# Canonical REZ identities come from each edition's own `Renewable Energy Zones` sheet. The three Core scenario workbooks supply `Capacity` and `REZ Generation Capacity`, restricted to `CDP14` in 2024 and `CDP4 (ODP)` in 2026. Those sheets describe installed capacity on 1 July; nameplate MW is not a dated installed-capacity history.
#
# The inventory denominators differ between editions. Use within-edition coverage gains to assess the rules; the percentages do not rank the editions on an identical fleet sample.

# %%
import os
import re
import warnings
from contextlib import closing
from decimal import Decimal
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from IPython.display import Markdown, display
from openpyxl import load_workbook

ROOT = next(
    path
    for path in (Path.cwd(), *Path.cwd().parents)
    if (path / "Project.toml").is_file() and (path / "scripts/python").is_dir()
)
DATA = Path(os.environ.get("PARSEISP_REZ_DATA_ROOT", ROOT / "data"))
OUTPUT = ROOT / "scripts/python/rez_granularity/outputs"
OUTPUT.mkdir(parents=True, exist_ok=True)
SCENARIOS = {
    2024: ("Progressive Change", "Step Change", "Green Energy Exports"),
    2026: ("Slower Growth", "Step Change", "Accelerated Transition"),
}
CDP = {2024: "CDP14", 2026: "CDP4 (ODP)"}
ABSENT = {"", "n/a", "not applicable"}
plt.rcParams.update({"figure.figsize": (10, 4), "font.size": 11})
warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module=r"openpyxl\.",
)


def text(value):
    return "" if value is None else " ".join(str(value).split())


def table(workbook, sheet, header_row, last_row=None):
    rows = list(
        workbook[sheet].iter_rows(
            min_row=header_row, max_row=last_row, values_only=True
        )
    )
    columns = [text(value) or f"unused_{i}" for i, value in enumerate(rows[0])]
    frame = pd.DataFrame(rows[1:], columns=columns)
    frame["source_row"] = range(header_row + 1, header_row + len(rows))
    return frame


def save(name, frame):
    frame.to_csv(OUTPUT / f"{name}.csv", index=False)


identities, inventories, sources, split_sources = [], [], [], []
for edition in SCENARIOS:
    cache = DATA / f"ISP{str(edition)[-2:]}" / "pisp-downloads"
    suffix = "xlsx" if edition == 2024 else "xlsm"
    path = cache / f"{edition}-isp-inputs-and-assumptions-workbook.{suffix}"
    with closing(load_workbook(path, read_only=True, data_only=True)) as workbook:
        sheet = (
            "Renewable Energy Zones" if edition == 2024 else "Renewable energy zones"
        )
        identity = table(
            workbook, sheet, 7 if edition == 2024 else 6, 50 if edition == 2024 else 53
        )
        identity = identity.rename(
            columns={
                "ID": "rez",
                "Name": "rez_name",
                "ISP Sub-region": "subregion",
                "ISP sub-region": "subregion",
            }
        )
        identity = identity.loc[
            identity.rez.notna(), ["rez", "rez_name", "subregion", "source_row"]
        ].copy()
        identity["edition"] = edition
        identities.append(identity)
        if edition == 2024:
            blocks = []
            for first, last, status in [(10, 264, "Existing"), (268, 297, "Committed")]:
                block = table(workbook, "Existing Gen Data Summary", first, last)
                block["status"] = status
                blocks.append(block)
            inventory = pd.concat(blocks, ignore_index=True).rename(
                columns={
                    "Generator": "asset",
                    "Generator type": "source_technology",
                    "ISP sub-region": "subregion",
                    "REZ location": "source_location",
                    "Maximum capacity (MW)": "nameplate_mw",
                }
            )
            inventory["source_rez"] = ""
            technology = {"Large scale Solar PV": "solar", "Wind": "wind"}
        else:
            inventory = table(workbook, "Existing Gen Data Summary", 10).rename(
                columns={
                    "IASR ID": "asset",
                    "Technology Type": "source_technology",
                    "Sub-region": "subregion",
                    "REZ Location": "source_location",
                    "REZ ID": "source_rez",
                    "Status": "status",
                    "Maximum capacity (MW)": "nameplate_mw",
                }
            )
            technology = {"Large scale Solar PV": "solar", "Wind": "wind"}
            split_source = table(workbook, "Summary Mapping", 4)
            split_source = split_source.rename(
                columns={
                    "REZ ID": "rez",
                    "REZ Location": "rez_name",
                    "Sub-region": "subregion",
                }
            )
            split_source["edition"] = edition
            split_sources.append(
                split_source[["edition", "rez", "rez_name", "subregion", "source_row"]]
            )
            sources.append(
                {"edition": edition, "file": path.name, "sheets": "Summary Mapping"}
            )
        inventory["technology"] = inventory.source_technology.map(technology)
        inventory = inventory.loc[
            inventory.technology.notna() & inventory.asset.notna()
        ].copy()
        assert not inventory.empty, f"No utility VRE selected for {edition}"
        assert set(inventory.technology) == {"solar", "wind"}, edition
        inventory["edition"] = edition
        inventories.append(
            inventory[
                [
                    "edition",
                    "asset",
                    "technology",
                    "status",
                    "subregion",
                    "source_rez",
                    "source_location",
                    "nameplate_mw",
                    "source_row",
                ]
            ]
        )
        sources.append(
            {
                "edition": edition,
                "file": path.name,
                "sheets": f"{sheet}; Existing Gen Data Summary",
            }
        )

identity = pd.concat(identities, ignore_index=True)
inventory = pd.concat(inventories, ignore_index=True)
assert not identity.duplicated(["edition", "rez"]).any()
assert not inventory.duplicated(["edition", "asset"]).any()
inventory["nameplate_mw"] = pd.to_numeric(inventory.nameplate_mw, errors="raise")
assert inventory.nameplate_mw.notna().all() and inventory.nameplate_mw.ge(0).all()
display(
    inventory.groupby(["edition", "technology", "status"]).agg(
        assets=("asset", "size"), nameplate_mw=("nameplate_mw", "sum")
    )
)

# %% [markdown]
# ## 1. How much geography is available without a patch?
#
# The initial rule accepts a literal REZ ID, or an exact canonical name when the source supplies no ID. A published ID takes priority over a conflicting location label. A valid identity in another subregion remains a bus conflict; it is not counted as usable coverage.
#
# The comparison rule only normalises whitespace and case in names and requires a unique match within the source subregion. It does not infer a child REZ from its parent, select a nearest zone, overwrite an unknown published ID, or map an explicit non-REZ label into a REZ.

# %%
split_source = pd.concat(split_sources, ignore_index=True)
split_evidence = split_source.loc[
    split_source.rez.map(text).str.fullmatch(r"[A-Z]+\d+[a-z]+")
].copy()
extensions = []
for (edition, rez), rows in split_evidence.groupby(["edition", "rez"]):
    parent = re.fullmatch(r"([A-Z]+\d+)[a-z]+", rez).group(1)
    zones = identity.loc[identity.edition.eq(edition)]
    if rez in set(zones.rez) or parent not in set(zones.rez):
        continue
    subregions = {text(value) for value in rows.subregion if text(value)}
    if len(subregions) != 1:
        continue
    names = {text(value) for value in rows.rez_name if text(value)}
    extensions.append(
        {
            "edition": edition,
            "rez": rez,
            "rez_name": next(iter(names)) if len(names) == 1 else rez,
            "subregion": next(iter(subregions)),
            "source_row": int(rows.source_row.min()),
        }
    )
extensions = pd.DataFrame(extensions, columns=identity.columns)
expanded_identity = pd.concat([identity, extensions], ignore_index=True)
assert not expanded_identity.duplicated(["edition", "rez"]).any()
save("split_rez_source_evidence", split_evidence)
display(extensions)

# %% [markdown]
# **A second general rule uses explicit source geography.** A split ID absent from the canonical table is admitted only when its numeric parent exists in that edition and Summary Mapping gives exactly one non-empty subregion for the child. The child ID is retained; its bus is read from Summary Mapping rather than inherited from the parent. The displayed source rows make this a testable candidate rule, not a universal claim about suffixes.


# %%
def locate(row, normalise, use_splits):
    catalogue = expanded_identity if use_splits else identity
    zones = catalogue.loc[catalogue.edition.eq(row.edition)]
    source_id = text(row.source_rez)
    location = (
        text(row.source_location) if normalise else str(row.source_location or "")
    )
    if source_id.casefold() not in ABSENT:
        matches = zones.loc[zones.rez.eq(source_id)]
        method = "published ID"
    elif text(location).casefold() in ABSENT:
        return pd.Series(
            {
                "rez": None,
                "mapping": "explicit non-REZ"
                if text(location)
                else "missing geography",
            }
        )
    else:
        names = zones.rez_name.map(text) if normalise else zones.rez_name
        if normalise:
            matches = zones.loc[
                names.str.casefold().eq(location.casefold())
                & zones.subregion.eq(row.subregion)
            ]
        else:
            matches = zones.loc[names.eq(location)]
        method = "canonical name"
    if len(matches) != 1:
        return pd.Series({"rez": None, "mapping": "unresolved / ambiguous"})
    zone = matches.iloc[0]
    return pd.Series(
        {
            "rez": zone.rez,
            "mapping": method
            if zone.subregion == row.subregion
            else "subregion conflict",
        }
    )


coverage_frames = []
for rule, normalise, use_splits in [
    ("literal", False, False),
    ("ID then unique local name", True, False),
    ("source split geography", True, True),
]:
    mapped = pd.concat(
        [
            inventory,
            inventory.apply(locate, axis=1, normalise=normalise, use_splits=use_splits),
        ],
        axis=1,
    )
    mapped["rule"] = rule
    mapped["usable"] = mapped.mapping.isin(["published ID", "canonical name"])
    coverage_frames.append(mapped)
coverage = pd.concat(coverage_frames, ignore_index=True)
summary = coverage.groupby(["edition", "technology", "rule"], sort=False).agg(
    assets=("asset", "size"),
    usable_assets=("usable", "sum"),
    nameplate_mw=("nameplate_mw", "sum"),
)
covered_mw = (
    coverage.loc[coverage.usable]
    .groupby(["edition", "technology", "rule"])
    .nameplate_mw.sum()
)
summary["usable_nameplate_mw"] = covered_mw.reindex(summary.index, fill_value=0)
summary["asset_coverage_pct"] = 100 * summary.usable_assets / summary.assets
summary["mw_coverage_pct"] = 100 * summary.usable_nameplate_mw / summary.nameplate_mw
display(summary)
save("inventory_coverage", coverage)
save("coverage_summary", summary.reset_index())
axis = summary.asset_coverage_pct.unstack("rule").plot.bar(
    rot=0,
    xlabel="Edition and technology",
    ylabel="REZ mapping coverage (% of inventory assets)",
    title="REZ identity coverage before individual corrections",
)
axis.legend(title="Mapping rule", loc="upper left", bbox_to_anchor=(1.02, 1))
plt.ylim(0, 100)
plt.tight_layout()
plt.show()

# %% [markdown]
# Name normalisation alone adds no coverage in this sample. The improvement comes from explicit split geography in Summary Mapping. Non-REZ assets still belong in the bus representation; a higher REZ percentage is not a reason to move them into a zone.

# %% [markdown]
# ## 2. Does the simplest rule account for Core capacity?
#
# Identity coverage does not establish capacity coverage. Each Core REZ row is joined by its published ID to its own edition's identity table, then to the source-supported split identities above. Unknown IDs remain in a separate evidence table. No MW is silently allocated to a bus.
#
# The bus ledger compares Core `Capacity` with the sum of canonically mapped REZ MW for the same scenario, financial year, subregion, and technology. A positive residual means the mapped REZ subtotal is smaller; a negative residual means it is larger. Neither sign establishes a source error. Decimal arithmetic preserves the decimal values read from the workbooks for this accounting check.

# %%
capacity_tables, rez_tables = [], []
for edition, scenarios in SCENARIOS.items():
    cache = DATA / f"ISP{str(edition)[-2:]}" / "pisp-downloads"
    for scenario in scenarios:
        path = (
            cache
            / ("Core" if edition == 2024 else "Core scenarios")
            / f"{edition} ISP - {scenario} - Core.xlsx"
        )
        with closing(load_workbook(path, read_only=True, data_only=True)) as workbook:
            for sheet, destination in [
                ("Capacity", capacity_tables),
                ("REZ Generation Capacity", rez_tables),
            ]:
                frame = table(workbook, sheet, 3)
                vocab = {
                    "Utility solar": "solar",
                    "Utility-scale solar": "solar",
                    "Solar": "solar",
                    "Wind": "wind",
                    "Offshore wind": "wind",
                    "Offshore Wind": "wind",
                }
                frame = frame.loc[
                    frame.CDP.eq(CDP[edition]) & frame.Technology.isin(vocab)
                ].copy()
                assert not frame.empty, (edition, scenario, sheet)
                years = [
                    column for column in frame if re.fullmatch(r"\d{4}-\d{2}", column)
                ]
                assert years, (path.name, sheet)
                frame["technology"] = frame.Technology.map(vocab)
                ids = [
                    "Region",
                    "technology",
                    "Technology",
                    "source_row",
                    "REZ" if sheet.startswith("REZ") else "Subregion",
                ]
                frame = frame.melt(
                    id_vars=ids,
                    value_vars=years,
                    var_name="financial_year",
                    value_name="mw",
                )
                frame["mw"] = frame.mw.map(lambda value: Decimal(str(value)))
                assert frame.mw.map(
                    lambda value: value.is_finite() and value >= 0
                ).all()
                frame["edition"], frame["scenario"] = edition, scenario
                destination.append(frame)
                sources.append({"edition": edition, "file": path.name, "sheets": sheet})

capacity = pd.concat(capacity_tables, ignore_index=True).rename(
    columns={"Subregion": "subregion"}
)
rez_capacity = pd.concat(rez_tables, ignore_index=True).rename(columns={"REZ": "rez"})
rez_capacity = rez_capacity.merge(
    identity[["edition", "rez", "subregion"]],
    on=["edition", "rez"],
    how="left",
    validate="many_to_one",
)
rez_capacity = rez_capacity.rename(columns={"subregion": "canonical_subregion"}).merge(
    expanded_identity[["edition", "rez", "subregion"]],
    on=["edition", "rez"],
    how="left",
    validate="many_to_one",
)
unmapped = rez_capacity.loc[rez_capacity.subregion.isna()].copy()
keys = ["edition", "scenario", "financial_year", "subregion", "technology"]
bus = capacity.groupby(keys).mw.sum().rename("core_bus_mw")
mapped = (
    rez_capacity.dropna(subset=["subregion"])
    .groupby(keys)
    .mw.sum()
    .rename("mapped_rez_mw")
)
assert mapped.index.difference(bus.index).empty, (
    "REZ MW references a bus absent from Core Capacity"
)
canonical = (
    rez_capacity.dropna(subset=["canonical_subregion"])
    .groupby(
        ["edition", "scenario", "financial_year", "canonical_subregion", "technology"]
    )
    .mw.sum()
)
canonical.index = canonical.index.set_names(keys)
ledger = (
    bus.to_frame().join(mapped).join(canonical.rename("canonical_rez_mw")).reset_index()
)
available = set(
    map(
        tuple,
        rez_capacity[["edition", "scenario", "financial_year"]]
        .drop_duplicates()
        .to_numpy(),
    )
)
ledger["rez_year_available"] = [
    tuple(row) in available
    for row in ledger[["edition", "scenario", "financial_year"]].to_numpy()
]
ledger["mapped_rez_mw"] = ledger.mapped_rez_mw.map(
    lambda value: value if isinstance(value, Decimal) else Decimal(0)
)
ledger["signed_residual_mw"] = ledger.core_bus_mw - ledger.mapped_rez_mw
ledger["canonical_rez_mw"] = ledger.canonical_rez_mw.map(
    lambda value: value if isinstance(value, Decimal) else Decimal(0)
)
ledger["canonical_residual_mw"] = ledger.core_bus_mw - ledger.canonical_rez_mw
ledger.loc[
    ~ledger.rez_year_available,
    [
        "mapped_rez_mw",
        "signed_residual_mw",
        "canonical_rez_mw",
        "canonical_residual_mw",
    ],
] = None
comparable = ledger.loc[ledger.rez_year_available].copy()
assert (
    (comparable.mapped_rez_mw + comparable.signed_residual_mw)
    .eq(comparable.core_bus_mw)
    .all()
)
save("source_inventory", pd.DataFrame(sources))
save("core_bus_rez_ledger", ledger)
save("unmapped_core_rez", unmapped)
display(
    ledger.loc[
        ~ledger.rez_year_available, ["edition", "scenario", "financial_year"]
    ].drop_duplicates()
)
display(
    unmapped.groupby(["edition", "rez", "technology"]).agg(
        cells=("mw", "size"), maximum_mw=("mw", "max")
    )
)
display(
    comparable.groupby(["edition", "technology"]).agg(
        cells=("signed_residual_mw", "size"),
        minimum_residual_mw=("signed_residual_mw", "min"),
        maximum_residual_mw=("signed_residual_mw", "max"),
    )
)

# %% [markdown]
# ## 3. Which cases need evidence before an individual correction?
#
# The exception table retains asset keys, worksheet rows, source locations, source subregions, and candidate REZ identities. The capacity ledger ranks the largest absolute discrepancies separately. A name mismatch can be a harmless label difference; a bus mismatch can change which aggregate receives the capacity. They need different decisions.
#
# For an individual correction, establish the exact source tuple, confirm its intended bus and REZ using the edition's Summary Mapping, Core model records, and trace binding, and measure the effect before and after the correction. A hard-coded alias must name that evidence and its scope. A regional balancing offset is not a substitute for finding the project responsible.

# %%
general = coverage.loc[coverage.rule.eq("source split geography")].copy()
exceptions = general.loc[~general.usable].copy()
label_checks = general.merge(
    expanded_identity[["edition", "rez", "rez_name"]],
    on=["edition", "rez"],
    how="left",
    validate="many_to_one",
)
label_checks = label_checks.loc[
    label_checks.rez.notna()
    & label_checks.source_location.map(text)
    .str.casefold()
    .ne(label_checks.rez_name.map(text).str.casefold())
]
save("inventory_exceptions", exceptions)
save("location_label_differences", label_checks)
display(
    exceptions.groupby(["edition", "technology", "mapping"]).agg(
        assets=("asset", "size"), nameplate_mw=("nameplate_mw", "sum")
    )
)
display(
    label_checks[
        [
            "edition",
            "asset",
            "source_rez",
            "source_location",
            "rez_name",
            "subregion",
            "mapping",
            "source_row",
        ]
    ].head(20)
)
ranked = comparable.assign(
    absolute_residual_mw=comparable.signed_residual_mw.abs()
).sort_values("absolute_residual_mw", ascending=False)
save("ranked_bus_residuals", ranked)
display(
    ranked[
        [
            *keys,
            "core_bus_mw",
            "canonical_rez_mw",
            "mapped_rez_mw",
            "signed_residual_mw",
        ]
    ].head(16)
)
peaks = (
    ranked.groupby(["edition", "subregion", "technology"])
    .absolute_residual_mw.max()
    .unstack("technology")
    .astype(float)
)
peaks.plot.bar(
    rot=90,
    xlabel="Edition and subregion",
    ylabel="Largest absolute capacity difference (MW)",
    title="Core bus minus mapped REZ: maximum over scenarios and financial years",
)
plt.tight_layout()
plt.show()

# %% [markdown]
# ## What must stay identical when REZ rows are introduced?
#
# The installed-capacity check is `sum(candidate capacity by bus and technology) = Core Capacity` at each 1 July, after applying the same production source normalisation. The availability check is `sum(candidate pmax by bus and technology) = baseline bus pmax` at every half-hour. Scenarios, reference years, commissioning dates, retirement dates, and the key universe must all match. Report the first differing key and both values; an annual sum or a rounded comparison cannot establish identity.
#
# The existing processor has three relevant branches: remaining positive MW use the eligible average profile; targets below the existing fleet scale its profile; and overallocated REZ residuals are clipped while explicit profiles remain whole. A REZ decomposition must preserve the contribution of each branch. Unresolved bus contributions need an explicit identity until their source geography is established. Assigning those contributions to an arbitrary REZ would preserve arithmetic while inventing geography.
#
# Raw REZ outlook totals and current bus profiles can impose incompatible constraints. If they do, retain the discrepancy and resolve the governing source contract before changing a capacity or profile. These workbook comparisons do not establish that either production equality gate has passed.

# %%
display(
    Markdown(
        f"The source investigation retained **{len(inventory)} inventory assets**, **{len(comparable)} comparable bus/FY/technology cells**, and **{len(unmapped)} Core REZ cells without a bus join after the general rule**. "
        "The signed ledger conserves Core MW as an accounting identity. **Production installed-capacity equality and half-hourly availability equality remain untested.**"
    )
)

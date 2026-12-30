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
# # Which storage assets belong to a REZ?
#
# Storage needs two location fields: its published geography and its transmission-limit memberships.
# A REZ label can support spatial aggregation, while a constraint membership explains how charging or discharge interacts with a transmission limit.
# The absence of a single-REZ constraint does not establish that an asset is outside a REZ.
#
# We first measure the geography already available in each edition's IASR workbook, then compare it with all three released scenario models.
# The adopted ODP reconstruction already supplies ESS, VRE, and thermal New Entrant sizes and dates in production.
# Those schedules are fixed inputs here; the continuation concerns only their REZ/bus assignment and spatial splitting.
# Named BESS, named pumped hydro, generic New Entrant options, and distributed storage are kept separate.
# Here EES means electrical energy storage; `ESS` is the existing ParseISP output name.
# Solar-thermal storage and natural hydro reservoirs without pumping are outside this ESS location sample.

# %% [markdown]
# ## Start with each edition's own sources
#
# `Summary Mapping` supplies identities, technology, status, subregion, and REZ geography.
# The dedicated `Renewable Energy Zones` / `Renewable energy zones` table supplies canonical REZ IDs and names.
# In 2024 the join uses the published location name; 2026 supplies a REZ ID directly.
# Case and whitespace normalisation are tested separately from an exact location-name join.
# An explicit `N/A` or `Not Applicable` is retained as **source non-REZ**; an empty cell remains **unresolved**.
# For a generic subregion option, source non-REZ means that the catalogue identifies no REZ, not that every future installation must physically lie outside REZ boundaries.
#
# PLEXOS `Battery` includes some pumped hydro as well as BESS.
# Pump-capable `Generator` objects are selected using an explicit positive `Pump Load` property; their station crosswalk also retains the other units of Tumut 3.
# Consequently, the XML class alone does not define the technology family.

# %%
import hashlib
import os
import re
import warnings
from collections import defaultdict
from contextlib import closing
from pathlib import Path

import matplotlib.pyplot as plt
import pandas as pd
from IPython.display import display
from lxml import etree
from openpyxl import load_workbook

ROOT = next(
    path
    for path in (Path.cwd(), *Path.cwd().parents)
    if (path / "Project.toml").is_file() and (path / "scripts/python").is_dir()
)
DATA = Path(os.environ.get("PARSEISP_ESS_DATA_ROOT", ROOT / "data"))
OUTPUT = ROOT / "scripts/python/ess_rez_granularity/outputs"
OUTPUT.mkdir(parents=True, exist_ok=True)
SCENARIOS = {
    2024: ("Progressive Change", "Step Change", "Green Energy Exports"),
    2026: ("Slower Growth", "Step Change", "Accelerated Transition"),
}
ABSENT = {"n/a", "not applicable"}
manifest = []
warnings.filterwarnings(
    "ignore",
    message="Data Validation extension is not supported and will be removed",
    category=UserWarning,
    module=r"openpyxl\.",
)
pd.set_option("display.max_colwidth", 65)


def text(value):
    return "" if value is None else " ".join(str(value).split())


def name_key(value):
    return re.sub(r"[^a-z0-9]", "", text(value).casefold())


def save(name, frame):
    frame.to_csv(OUTPUT / f"{name}.csv", index=False)


def record(path):
    with path.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    manifest.append({"source": path.relative_to(DATA).as_posix(), "sha256": digest})


def xml_rows(root, tag, namespace):
    return [
        {etree.QName(child).localname: child.text for child in element}
        for element in root.findall(f"x:{tag}", namespace)
    ]


def read_model(path, edition, scenario):
    record(path)
    root = etree.parse(str(path)).getroot()
    namespace = {"x": root.nsmap[None]}
    classes = {r["class_id"]: r["name"] for r in xml_rows(root, "t_class", namespace)}
    objects = {r["object_id"]: r for r in xml_rows(root, "t_object", namespace)}
    memberships = {
        r["membership_id"]: r for r in xml_rows(root, "t_membership", namespace)
    }
    properties = {r["property_id"]: r for r in xml_rows(root, "t_property", namespace)}
    data = xml_rows(root, "t_data", namespace)
    pumps = set()
    for row in data:
        if properties[row["property_id"]]["name"] != "Pump Load":
            continue
        member = memberships[row["membership_id"]]
        child = objects[member["child_object_id"]]
        if classes[child["class_id"]] == "Generator" and float(row["value"]) > 0:
            pumps.add(child["object_id"])

    links = defaultdict(list)
    for mid, member in memberships.items():
        links[member["parent_object_id"]].append((mid, member["child_object_id"]))
    selected = {
        oid
        for oid, obj in objects.items()
        if classes[obj["class_id"]] == "Battery" or oid in pumps
    }
    pump_stations = {
        objects[child]["name"]
        for oid in pumps
        for _, child in links[oid]
        if classes[objects[child]["class_id"]] == "Power Station"
    }
    for oid, obj in objects.items():
        if classes[obj["class_id"]] == "Generator" and any(
            classes[objects[child]["class_id"]] == "Power Station"
            and objects[child]["name"] in pump_stations
            for _, child in links[oid]
        ):
            selected.add(oid)

    rows, edges = [], []
    system_properties = defaultdict(set)
    for entry in data:
        member = memberships[entry["membership_id"]]
        if classes[objects[member["parent_object_id"]]["class_id"]] == "System":
            system_properties[member["child_object_id"]].add(
                properties[entry["property_id"]]["name"]
            )
    for oid in sorted(selected, key=lambda key: objects[key]["name"]):
        obj = objects[oid]
        grouped = defaultdict(list)
        for mid, child_id in links[oid]:
            child = objects[child_id]
            kind = classes[child["class_id"]]
            if kind not in {"Node", "Power Station", "Constraint"}:
                continue
            grouped[kind].append(child["name"])
            edges.append(
                {
                    "edition": edition,
                    "scenario": scenario,
                    "model_object": obj["name"],
                    "model_class": classes[obj["class_id"]],
                    "membership_id": mid,
                    "target_class": kind,
                    "target": child["name"],
                }
            )
        rows.append(
            {
                "edition": edition,
                "scenario": scenario,
                "model_object": obj["name"],
                "model_class": classes[obj["class_id"]],
                "pump_capable": oid in pumps,
                "explicit_system_properties": " | ".join(
                    sorted(system_properties[oid])
                ),
                "nodes": " | ".join(sorted(set(grouped["Node"]))),
                "stations": " | ".join(sorted(set(grouped["Power Station"]))),
            }
        )
    return rows, edges, pump_stations


model_rows, model_edges, pumped_stations = [], [], defaultdict(set)
for edition, scenarios in SCENARIOS.items():
    cache = DATA / f"ISP{str(edition)[-2:]}" / "pisp-downloads"
    for scenario in scenarios:
        path = (
            cache
            / f"{edition} ISP Model"
            / f"{edition} ISP {scenario}"
            / f"{edition} ISP {scenario} Model.xml"
        )
        rows, edges, stations = read_model(path, edition, scenario)
        model_rows.extend(rows)
        model_edges.extend(edges)
        pumped_stations[edition].update(stations)
models = pd.DataFrame(model_rows)
edges = pd.DataFrame(model_edges)
save("model_storage_objects", models)
save("model_memberships", edges)
display(
    models.groupby(["edition", "scenario", "model_class"])
    .size()
    .rename("objects")
    .to_frame()
)

# %% [markdown]
# ## How much geography is already published?
#
# The inventory below includes all named statuses, not only operational plants.
# In 2024, `Additional projects` are retained separately from the 54-row battery capacity table used by the production named-BESS path (`Maximum capacity!P8:U62`).
# In 2026, unit-level IASR IDs remain separate even when several units share one station.
# Counts across editions therefore describe their own source catalogues, not a like-for-like operating fleet.
#
# `Lower Tumut` in the model is the `Tumut 3` station in Summary Mapping, as documented in the existing pumped-storage adapters.
# This identity crosswalk does not assign a REZ.

# %%
inventories, zones = [], []
pump_source = (ROOT / "src/parsers/ParseISP-plexos-model.jl").read_text()
pump_block = pump_source.split("const _ISP_PHES_PLEXOS_PUMP_UNITS = Dict(", 1)[1].split(
    "\n)", 1
)[0]
unit_station = {
    unit: text(station)
    for station, units in re.findall(r'"([^"]+)"\s*=>\s*\[([^\]]+)\]', pump_block)
    for unit in re.findall(r'"([^"]+)"', units)
}
assert len(set(unit_station.values())) == 4, (
    "Pumped-storage station crosswalk was not read"
)
for edition in SCENARIOS:
    cache = DATA / f"ISP{str(edition)[-2:]}" / "pisp-downloads"
    extension = "xlsx" if edition == 2024 else "xlsm"
    path = cache / f"{edition}-isp-inputs-and-assumptions-workbook.{extension}"
    record(path)
    with closing(load_workbook(path, read_only=True, data_only=True)) as workbook:
        sheet = (
            "Renewable Energy Zones" if edition == 2024 else "Renewable energy zones"
        )
        header = 7 if edition == 2024 else 6
        end = 50 if edition == 2024 else 53
        for row_number, row in enumerate(
            workbook[sheet].iter_rows(
                min_row=header + 1, max_row=end, values_only=True
            ),
            header + 1,
        ):
            if not re.fullmatch(r"[NQSTV]\d+", text(row[1])):
                continue
            zones.append(
                {
                    "edition": edition,
                    "rez": text(row[1]),
                    "rez_name": text(row[2]),
                    "subregion": text(row[5 if edition == 2024 else 4]),
                    "source_sheet": sheet,
                    "source_row": row_number,
                }
            )
        summary = list(workbook["Summary Mapping"].values)
        stations = {
            "Tumut 3" if s == "Lower Tumut" else s for s in pumped_stations[edition]
        } | set(unit_station.values())
        for row_number, row in enumerate(summary, 1):
            if edition == 2024:
                asset, station, technology = text(row[1]), text(row[1]), text(row[2])
                subregion, location, rez, status = (
                    text(row[4]),
                    text(row[5]),
                    "",
                    text(row[6]),
                )
            else:
                asset, station, technology = text(row[2]), text(row[3]), text(row[4])
                subregion, location, rez, status = (
                    text(row[6]),
                    text(row[7]),
                    text(row[8]),
                    text(row[9]),
                )
            if (
                not asset
                or not status
                or not (
                    "batter" in technology.casefold()
                    or "pumped hydro" in technology.casefold()
                    or station in stations
                )
            ):
                continue
            family = "BESS" if "batter" in technology.casefold() else "PHES"
            role = "New Entrant option" if status == "New Entrant" else "Named"
            if "distributed resources" in technology.casefold():
                role = "Distributed aggregate"
            inventories.append(
                {
                    "edition": edition,
                    "source_sheet": "Summary Mapping",
                    "source_row": row_number,
                    "asset": asset,
                    "station": station,
                    "technology": technology,
                    "family": family,
                    "role": role,
                    "status": status,
                    "subregion": subregion,
                    "source_rez": rez,
                    "source_location": location,
                }
            )
inventory = pd.DataFrame(inventories)
canonical = pd.DataFrame(zones)
assert not inventory.duplicated(["edition", "source_row"]).any()
assert not canonical.duplicated(["edition", "rez"]).any()


def source_geography(row):
    local = canonical.loc[canonical.edition == row.edition]
    if row.edition == 2026:
        exact = local.loc[local.rez == row.source_rez]
        if len(exact) == 1:
            zone = exact.iloc[0]
            return zone.rez, "IASR REZ", zone.rez_name, zone.subregion
        split = re.fullmatch(r"([NQSTV]\d+)[a-z]", row.source_rez)
        if split and split[1] in set(local.rez):
            return row.source_rez, "IASR split REZ", row.source_location, row.subregion
        if re.fullmatch(r"DN\d+", row.source_rez) and row.source_location.startswith(
            "DREZ_"
        ):
            return (
                row.source_rez,
                "IASR distributed REZ",
                row.source_location,
                row.subregion,
            )
        if row.source_rez.casefold() in ABSENT:
            return "", "Source non-REZ", "", ""
        return "", "Unresolved", "", ""
    exact = local.loc[local.rez_name == row.source_location]
    folded = local.loc[local.rez_name.str.casefold() == row.source_location.casefold()]
    match = exact if len(exact) == 1 else folded
    if len(match) != 1:
        match = local.loc[
            local.rez_name.map(name_key).eq(name_key(row.source_location))
        ]
    if len(match) == 1:
        zone = match.iloc[0]
        return zone.rez, "IASR REZ", zone.rez_name, zone.subregion
    if row.source_location.casefold() in ABSENT:
        return "", "Source non-REZ", "", ""
    return "", "Unresolved", "", ""


inventory[["rez", "geography", "rez_name", "rez_subregion"]] = pd.DataFrame(
    [source_geography(row) for row in inventory.itertuples()], index=inventory.index
)
inventory["subregion_conflict"] = inventory.rez.ne("") & inventory.subregion.ne(
    inventory.rez_subregion
)
inventory["location_label_conflict"] = (
    inventory.edition.eq(2026)
    & inventory.rez.ne("")
    & inventory.source_location.str.casefold().ne(inventory.rez_name.str.casefold())
)
save("source_storage_inventory", inventory)
save("canonical_rez", canonical)
coverage = (
    inventory.groupby(["edition", "role", "family", "geography"])
    .size()
    .rename("source_rows")
    .reset_index()
)
save("source_coverage", coverage)
display(coverage)
display(
    inventory.loc[
        inventory.subregion_conflict | inventory.location_label_conflict,
        [
            "edition",
            "asset",
            "source_row",
            "source_location",
            "rez",
            "rez_name",
            "subregion",
            "rez_subregion",
        ],
    ]
)

# %% [markdown]
# ## Does a simpler rule recover more coverage?
#
# Compare the canonical join with case, whitespace, and punctuation normalisation, requiring a unique canonical location.
# A REZ tag does not replace the asset's source subregion: incompatible bus mappings remain explicit diagnostics.
# For 2026 split IDs, Summary Mapping itself supplies the child ID, location, and subregion; the numeric parent must exist in that edition's REZ table.
# Distributed REZ identifiers (`DN*`, `DREZ_*`) remain a distinct category rather than being collapsed into conventional REZs.
# We do not infer a named asset's location from its name, coordinates, nearby generator, or bus.

# %%
rule_rows = []
for edition in SCENARIOS:
    selected = inventory.loc[inventory.edition == edition]
    local = canonical.loc[canonical.edition == edition]
    exact = (
        selected.source_location.isin(local.rez_name)
        if edition == 2024
        else selected.source_rez.isin(local.rez)
    )
    rule_rows.append(
        {
            "edition": edition,
            "source_rows": len(selected),
            "exact_canonical_rez": int(exact.sum()),
            "normalised_or_source_split_rez": int(
                selected.geography.isin(["IASR REZ", "IASR split REZ"]).sum()
            ),
            "distributed_rez": int(selected.geography.eq("IASR distributed REZ").sum()),
            "source_non_rez": int(selected.geography.eq("Source non-REZ").sum()),
            "unresolved": int(selected.geography.eq("Unresolved").sum()),
        }
    )
rules = pd.DataFrame(rule_rows)
save("mapping_rule_coverage", rules)
display(rules)

named = inventory.loc[inventory.role.eq("Named")].copy()
save("named_rez_assets", named.loc[named.rez.ne("")])
save("named_source_non_rez_assets", named.loc[named.geography.eq("Source non-REZ")])
named_by_rez = (
    named.loc[named.rez.ne("")]
    .groupby(["edition", "family", "rez", "rez_name"])
    .agg(source_rows=("asset", "size"), stations=("station", "nunique"))
    .reset_index()
)
save("named_assets_by_rez", named_by_rez)
display(
    named.groupby(["edition", "family", "geography"]).agg(
        source_rows=("asset", "size"), stations=("station", "nunique")
    )
)
plot = coverage.pivot_table(
    index=["edition", "role", "family"],
    columns="geography",
    values="source_rows",
    fill_value=0,
)
ax = plot.plot.barh(stacked=True, figsize=(11, 7), colormap="tab20c")
ax.set(
    xlabel="Source rows (not operating capacity)", ylabel="Edition, source role, family"
)
ax.legend(title="Published geography", loc="upper left", bbox_to_anchor=(1.01, 1))
ax.figure.tight_layout()
ax.figure.savefig(
    OUTPUT / "storage_location_coverage.png", dpi=150, bbox_inches="tight"
)
plt.show()

# %% [markdown]
# ## Do the model memberships agree?
#
# Identity matching starts with exact IASR ID or station name.
# The 2024 named-BESS aliases are read from the maintained `databess` dictionary in `src/parameters/ess2024ISP.jl`, which the production adapter uses.
# The shared `_ISP_PHES_PLEXOS_PUMP_UNITS` dictionary identifies 2024 station-level pumped-hydro rows from their model units.
# Two explicit existing adapter crosswalks are retained: model `Lower Tumut` → IASR `Tumut 3`, and `QEJP - Borumba` → the edition's named Borumba row (`ParseISP-2024odp-storage.jl`, `ParseISP-2026storage.jl`, and `ParseISP-2026catalogue.jl`).
# These are identity links, not geographical patches.
# Unmatched objects and catalogue rows remain visible.
# Named punctuation variants must match uniquely on the source bus.
# The coarser 2024 option catalogue is joined by family, duration, and bus; this identifies a compatible catalogue option, not an observed candidate build.
# For 2026 distributed REZ name variants, the model REZ limit, duration, and bus must identify one Summary Mapping row.
#
# Single-REZ network constraints are `REZLimit_<ID>_*` in 2024 and `ExportLimit_<ID>_*` / `ImportLimit_<ID>_*` in 2026.
# Other group, access-scheme, resource, policy, and operating limits are retained in the full edge table but do not independently establish physical REZ membership.
# Import and export memberships are retained separately; a union is used only for the comparison below.

# %%
alias_source = ROOT / "src/parameters/ess2024ISP.jl"
aliases = dict(
    re.findall(
        r'^\s*"([^"]+)"\s*=>\s*\[\[[^\n]*?\],\s*"([^"]+)"\]',
        alias_source.read_text(),
        re.MULTILINE,
    )
)
assert aliases, "The maintained 2024 BESS alias dictionary was not read"
alias_to_station = {text(alias): text(station) for station, alias in aliases.items()}
limit_edges = edges.loc[edges.target_class.eq("Constraint")].copy()
limit_edges["limit_rez"] = limit_edges.target.str.extract(
    r"^(?:REZLimit|ExportLimit|ImportLimit)_([^_]+)_", expand=False
).fillna("")
limit_edges = limit_edges.loc[limit_edges.limit_rez.ne("")]
valid_ids = set(zip(inventory.edition, inventory.rez)) | set(
    zip(canonical.edition, canonical.rez)
)
limit_edges["canonical_or_source_rez"] = [
    (ed, rez) in valid_ids
    for ed, rez in zip(limit_edges.edition, limit_edges.limit_rez)
]
save("single_rez_limit_memberships", limit_edges)
limit_sets = limit_edges.groupby(["edition", "scenario", "model_object"]).limit_rez.agg(
    lambda values: " | ".join(sorted(set(values)))
)


def source_duration(row):
    matched = re.search(
        r"(\d+)hrs? storage", row.asset + " " + row.technology, re.IGNORECASE
    )
    return int(matched[1]) if matched else None


inventory["duration_hours"] = [source_duration(row) for row in inventory.itertuples()]
save("source_storage_inventory", inventory)
identity_rows = []
for row in models.itertuples(index=False):
    local = inventory.loc[inventory.edition == row.edition]
    exact = local.loc[local.asset == row.model_object]
    method = "Exact source identity"
    if exact.empty:
        station = (
            alias_to_station.get(row.model_object, row.model_object)
            if row.edition == 2024
            else row.model_object
        )
        if row.model_object == "QEJP - Borumba":
            station = "Borumba" if row.edition == 2024 else "Borumba Pumped Hydro"
        if row.edition == 2024:
            station = unit_station.get(row.model_object, station)
        stations = {
            station,
            *(
                "Tumut 3" if s == "Lower Tumut" else s
                for s in row.stations.split(" | ")
            ),
        }
        exact = local.loc[local.station.isin(stations) & local.role.eq("Named")]
        method = "Named station / maintained alias"
    if exact.empty:
        model_name = (
            row.model_object.removesuffix(" - 20h")
            if row.edition == 2024
            else row.model_object
        )
        exact = local.loc[
            local.asset.map(name_key).eq(name_key(model_name))
            & local.subregion.eq(row.nodes)
        ]
        method = "Unique normalised source name and bus"
    if exact.empty:
        option = re.search(r"(Battery|Pumped Hydro) - (\d+)h$", row.model_object)
        if option:
            family = "BESS" if option[1] == "Battery" else "PHES"
            compatible = local.loc[
                local.role.eq("New Entrant option")
                & local.family.eq(family)
                & local.duration_hours.eq(int(option[2]))
                & local.subregion.eq(row.nodes)
            ]
            if row.edition == 2024:
                exact = compatible
                method = "Compatible catalogue family, duration and bus"
            else:
                limit = limit_sets.get(
                    (row.edition, row.scenario, row.model_object), ""
                )
                exact = compatible.loc[
                    compatible.rez.eq(limit)
                    & compatible.geography.eq("IASR distributed REZ")
                ]
                method = "Distributed REZ limit, duration and bus"
    candidates = exact.source_row.unique()
    if len(candidates) == 1:
        source = exact.iloc[0]
        source_row, asset, family, role, rez, geography, source_subregion = (
            source.source_row,
            source.asset,
            source.family,
            source.role,
            source.rez,
            source.geography,
            source.subregion,
        )
    else:
        source_row, asset, rez, geography = None, "", "", "Unmatched model object"
        source_subregion = ""
        family = (
            "PHES"
            if "Pumped Hydro" in row.model_object
            or "Cethana" in row.model_object
            or row.model_class == "Generator"
            else "BESS"
        )
        role = (
            "New Entrant option"
            if re.search(
                r"(?:Battery|Pumped Hydro) - \d+h$|^BOTN - Cethana", row.model_object
            )
            else "Unresolved model role"
        )
        if "Coordinated CER" in row.model_object:
            role = "Coordinated CER aggregate"
        elif "Distributed" in row.model_object:
            role = "Distributed aggregate"
        elif " V2G" in row.model_object:
            role = "V2G aggregate"
        method = "Ambiguous identity" if len(candidates) > 1 else "No source identity"
    identity_rows.append(
        {
            **row._asdict(),
            "source_row": source_row,
            "asset": asset,
            "family": family,
            "role": role,
            "identity_method": method,
            "source_rez": rez,
            "source_geography": geography,
            "source_subregion": source_subregion,
        }
    )
comparison = pd.DataFrame(identity_rows)
comparison = comparison.join(
    limit_sets.rename("limit_rez"), on=["edition", "scenario", "model_object"]
)
comparison["limit_rez"] = comparison.limit_rez.fillna("")
comparison["model_node_conflict"] = comparison.asset.ne("") & comparison.nodes.ne(
    comparison.source_subregion
)


def membership_agreement(row):
    if not row.limit_rez:
        return "No single-REZ limit"
    if " | " in row.limit_rez:
        return "Multiple REZ limits"
    if not row.asset:
        return "Model REZ evidence only"
    if not row.source_rez:
        if row.role == "New Entrant option":
            return "Model refines subregion option"
        if row.source_geography != "Source non-REZ":
            return "Unresolved source / model REZ evidence"
        return "Source non-REZ / model REZ conflict"
    if row.source_rez == row.limit_rez:
        return "REZ agreement"
    return "Different source / model REZ"


comparison["agreement"] = [membership_agreement(row) for row in comparison.itertuples()]
save("source_model_comparison", comparison)
agreement = (
    comparison.groupby(["edition", "scenario", "agreement"])
    .size()
    .rename("model_objects")
    .reset_index()
)
save("membership_agreement", agreement)
display(agreement)
conflicts = comparison.loc[
    comparison.agreement.isin(
        [
            "Source non-REZ / model REZ conflict",
            "Different source / model REZ",
            "Multiple REZ limits",
        ]
    )
]
save("geography_conflicts", conflicts)
display(
    conflicts[
        [
            "edition",
            "scenario",
            "model_object",
            "asset",
            "source_row",
            "source_rez",
            "limit_rez",
            "nodes",
        ]
    ]
)

# %% [markdown]
# ## Which cases still need individual evidence?
#
# The following queues distinguish an identity gap from a geographical disagreement.
# A model-only REZ candidate can carry network-membership evidence without gaining a fabricated IASR row.
# Conversely, an IASR catalogue option absent from a scenario model remains an option in the catalogue; absence does not establish its selected build, retirement, or physical location.

# %%
unmatched = comparison.loc[comparison.asset.eq("")]
save("unmatched_model_objects", unmatched)
matched_keys = set(zip(comparison.edition, comparison.source_row))
not_matched = inventory.loc[
    [
        (ed, row) not in matched_keys
        for ed, row in zip(inventory.edition, inventory.source_row)
    ]
]
save("source_rows_without_model_match", not_matched)
model_only_rez = unmatched.loc[unmatched.limit_rez.ne("")]
save("model_only_rez_objects", model_only_rez)
display(model_only_rez[["edition", "scenario", "model_object", "nodes", "limit_rez"]])
display(
    not_matched.groupby(["edition", "role", "family", "geography"])
    .size()
    .rename("source_rows_without_match")
    .to_frame()
)

# %% [markdown]
# ## What do the differences mean?
#
# **2024 — Eraring.** `Summary Mapping!F331` says `Hunter Central Coast`; the canonical N9 name is `Hunter-Central Coast` (`Renewable Energy Zones!C25`).
# Unique punctuation normalisation recovers N9, and all three models place Eraring in `REZLimit_N9_Hunter-Central Coast`.
# The source asset bus is SNW, while the canonical 2024 REZ row says CNSW.
# Retain the station on SNW and retain this disagreement; a location tag must not silently move it to CNSW.
# This improves the mapped named-BESS sample from 38 to 39 of 62 source rows.
# Named pumped hydro adds two REZ-tagged stations, Snowy 2.0 (N7) and Borumba (Q9), and four source non-REZ stations.
#
# **2026 — published geography.** Named BESS has 85 conventional/split-REZ source rows and 67 source non-REZ rows.
# Named pumped hydro has 22 unit/project rows across seven stations, all marked `Not Applicable` in this edition; the 2024 Snowy/Borumba REZ labels are not copied across editions.
# Broadsound BESS spells its location `Issac`, but its published Q4 ID resolves to canonical Isaac; retain the spelling discrepancy rather than inventing an alias or changing the ID.
#
# **2026 — Bowmans Creek.** `Summary Mapping!I683` says `Not Applicable`, while every released scenario places the exact BESS object on CNSW in N9a import and export limits.
# This is a source/model disagreement, not a reason to overwrite the IASR location silently.
#
# **2026 — model-only geography.** `Tallawang Solar Hybrid BESS` is on CNSW in N3 import/export limits but has no matching named storage row in Summary Mapping.
# Its system membership has no explicit `Units`, `Max Power`, `Capacity`, or `Max Units Built` records; memberships alone do not establish its operating capacity or a selected build.
# Forty other model-only utility options retain their node and group constraints without an invented single REZ.
# Coordinated CER, distributed resources, and V2G objects remain separately labelled aggregates.
#
# **Future stock.** The 2024 models expose four REZ battery options (N2/T3, 2 h/8 h) beneath the coarser catalogue.
# The 2026 catalogue has 120 conventional/split-REZ BESS options, nine distributed-REZ BESS options, 60 subregion BESS options, and 34 subregion PHES options.
# These are option inventories, not selected builds or installed MW.
# Every named source row has an identity match somewhere in the three models for its own edition; this does not establish scenario/FY buildability for every candidate.
#
# **Keep the bus evidence separate.** Seven source rows disagree with the canonical REZ subregion: 2024 Borumba and Eraring; 2026 Armidale East BESS, Guthries Gap Solar Power Station BESS, and the N13 2 h/4 h/8 h options.
# The models retain the named stations' source buses, including SQ for Guthries Gap BESS; its Q6 label is not itself an instruction to transfer storage to CQ.
# For the two N13 options present in the models (2 h and 8 h), the model node is SNSW while Summary Mapping says CNSW; canonical N13 also says SNSW.
# The 4 h catalogue option has no exact selected model object.

# %%
case_names = {
    2024: {"Eraring Big Battery"},
    2026: {"Bowmans Creek BESS", "Tallawang Solar Hybrid BESS"},
}
case_evidence = comparison.loc[
    [row.model_object in case_names[row.edition] for row in comparison.itertuples()]
]
save("case_evidence", case_evidence)
display(
    case_evidence[
        [
            "edition",
            "scenario",
            "model_object",
            "source_row",
            "source_geography",
            "source_rez",
            "limit_rez",
            "nodes",
            "explicit_system_properties",
        ]
    ]
)
save(
    "unmatched_model_role_summary",
    unmatched.groupby(["edition", "role"])
    .agg(
        scenario_objects=("model_object", "size"),
        unique_model_objects=("model_object", "nunique"),
    )
    .reset_index(),
)
model_nodes = (
    comparison.loc[comparison.asset.ne("")]
    .groupby(["edition", "source_row"])
    .nodes.agg(lambda values: " | ".join(sorted(set(values))))
    .rename("model_nodes")
)
bus_disagreements = inventory.loc[inventory.subregion_conflict].join(
    model_nodes, on=["edition", "source_row"]
)
save("rez_bus_disagreements", bus_disagreements)
node_disagreements = comparison.loc[comparison.model_node_conflict]
save("source_model_node_disagreements", node_disagreements)
display(
    bus_disagreements[
        [
            "edition",
            "asset",
            "source_row",
            "subregion",
            "rez",
            "rez_subregion",
            "model_nodes",
        ]
    ]
)
display(
    node_disagreements[
        ["edition", "scenario", "model_object", "source_subregion", "nodes"]
    ]
)

# %% [markdown]
# ## What does a REZ tag preserve?
#
# A location tag is metadata on an existing asset or source component.
# It should preserve its identity, bus, dates, technology, status, MW, and MWh.
# Adding metadata does not require changing the sum of storage capability on each bus.
# Storage dispatch is constrained by charging power, discharge power, and stored energy; it is not a weather trace multiplied by installed capacity.
# Named pumped-hydro schemes can share reservoirs, so energy must continue to follow the current scheme owner rather than being duplicated across REZ members.
# A future network constraint implementation also needs the released charging/discharging coefficients and signs; a REZ tag or membership alone does not supply that equation.
#
# The parent `STORAGE_<family>_<duration>_<subregion>` schedules are already solved and adopted.
# The 2026 sequential ESS proof defines the capability contract, and its REZ proof explicitly defines REZ rows as spatial slices of those existing parents.
# The 2024 ESS and thermal proofs, plus the 2026 gas-unitisation proof, underpin the other adopted ODP paths.
# Current production materialises the storage result through `ParseISP-2024core.jl`, `ParseISP-2026core-static.jl`, `ParseISP-2026core.jl`, and `_new_entrant_storage_trajectories_from_reconstruction` in `ParseISP-new-entrant-storage.jl`.
# Keep each parent's dates, family, duration, `pmax`, `lmax`, nominal MWh, and operational `emax` fixed while determining its spatial shares.
# `Max Units Built` may constrain eligible locations; it does not replace the already solved parent stock.
# A remaining spatial ambiguity is not an unresolved build amount or date.

# %%
assert len(comparison) == len(models)
assert not comparison.duplicated(
    ["edition", "scenario", "model_class", "model_object"]
).any()
assert all(
    set(models.loc[models.edition.eq(ed), "scenario"]) == set(labels)
    for ed, labels in SCENARIOS.items()
)
assert int(coverage.source_rows.sum()) == len(inventory)
save("source_manifest", pd.DataFrame(manifest))
display(
    pd.DataFrame(
        {
            "check": [
                "Catalogue rows retained",
                "Model objects retained",
                "Scenario models read",
                "Inputs fingerprinted",
            ],
            "count": [len(inventory), len(comparison), 6, len(manifest)],
        }
    )
)

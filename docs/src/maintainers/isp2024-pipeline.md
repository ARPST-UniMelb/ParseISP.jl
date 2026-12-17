# 2024 ISP pipeline map

This page maps the implemented 2024 ISP build from the public entry point through source preparation, edition-specific normalisation, shared output population, optional build-outs, and the CSV/Arrow writers.

Use [2024 ISP source data](../generated/isp2024/reference/source-data.md) for file, worksheet, range, key, field, and unit details.
Use [2024 ISP output tables](../generated/isp2024/reference/output-tables.md) for final columns, identifiers, units, and join rules.
The [preprocessing workflow](../editions/isp2024-preprocessing.md) gives the shorter data-flow explanation for package users.

## What the 2024 PLEXOS model contributes

Every 2024 build reads the `2024 ISP Model` folder under the download root, extracted from `2024-isp-model.zip`. Each scenario has its own PLEXOS model, `2024 ISP <scenario> Model.xml`, beside its `Traces/hydro` folder.

| Step | PLEXOS model | Other sources | Result |
| :--- | :--- | :--- | :--- |
| Committed and anticipated units | `Units` start date of each generator the IASR lists as commissioning after 2020 or without a date | IASR workbook: which generators commission | Unit count rises on that date |
| Wind and solar retirements | `Units` retirement date of each wind and solar unit | IASR `Retirement` sheet: unit IDs of each farm | A farm leaves the existing set on its last unit's date |
| Offshore wind | `Max Units Built` 0 for every floating (`WFL`) generator | Core REZ outlook: offshore MW per REZ | Offshore REZs use the fixed (`WFX`) trace |
| Hydro | Monthly natural inflow and annual energy limit traces in `Traces/hydro` | IASR workbook: hydro schemes | Inflows for hydro generators and pumped hydro |

## Implementation ownership

| Concern | Primary owner | Maintainer entry point |
| --- | --- | --- |
| Public 2024 ISP orchestration | `src/parsers/ParseISP-2024builder.jl` | `build_ISP24_datasets` |
| Download, extraction, auxiliary outlooks | `src/scrappers/ParseISP-scrapper-build.jl` | preparation helpers; `build_pipeline` for standalone preprocessing |
| RefYear4006 composition | `src/ParseISPsynthetic_traces.jl`, shared with RefYear5000 | `_cached_isp_reftrace` |
| 2024 ISP source selection and provenance | `src/source_specs/ParseISP-2024*.jl` | domain `SourceSpec` definitions |
| 2024 ISP source reads and source-specific transformations | `src/parsers/ParseISP-2024{network,generation,storage,traces,demand,hydro,ev}.jl` | source-specific parser functions and `SourceSpec` consumers |
| 2024 ISP normalisation into source-free bundles | `src/parsers/ParseISP-2024core.jl` | `prepare_isp_build`, `prepare_isp_window_inputs`, `prepare_isp_weather` |
| Shared static-output pipeline | `src/parsers/ParseISP-output-pipeline.jl` | `populate_static_outputs!` |
| Table-level output builders | `src/parsers/ParseISP-output-*.jl` | `populate_*_output!`, `append_*`, and schedule builders |
| Optional manual build-outs | `src/parsers/ParseISP-2024buildout.jl` | `_manual_buildout_sources`, `_apply_manual_buildouts!`, and standalone `add_buildouts!` |
| CSV/Arrow filenames and writing | `src/utils/writing/ParseISPutils-writing.jl` | `write_time_data`, `ParseISPwritedataCSV`, `ParseISPwritedataArrow` |

The shared static-output pipeline is source-free. Workbook paths, worksheet selections, trace filenames, and edition-specific normalisation belong in the edition adapter or source-preparation layers, not in `ParseISP-output-pipeline.jl`.

## End-to-end call chain

```text
build_ISP24_datasets
|-- _isp_build_request -> resolve_isp_windows
`-- build_isp_datasets(Val(2024), ...)
    +-- prepare_isp_build
    |   +-- selected source acquisition and extraction
    |   +-- ensure_core_outlook_auxiliary -> isp2024_source_paths
    |   `-- _isp2024_prepared_build
    +-- _materialize_isp_static
    |   +-- optional identical-unit grouping
    |   +-- populate_static_outputs!
    |   `-- _apply_manual_buildouts!         [optional]
    +-- _write_isp_data -> write_time_data  [static tables]
    +-- bind_isp_projection_inputs
    `-- for each window
        +-- read missing shared schedules from a complete requested reference year [if any]
        +-- prepare_isp_window_inputs -> populate_isp_common_window!   [first incomplete reference year]
        `-- for each incomplete reference year and POE
            +-- prepare_isp_weather                  [this window, reference year and POE]
            +-- prepare_isp_window_inputs -> populate_isp_common_window!   [later reference years, Timeslice tables only]
            +-- populate_isp_weather_window!         [first reference year, into the common schedules]
            `-- _write_isp_data -> write_time_data
```

The shared builder prepares static identities once and the Timeslice-dependent generator `pmax`, storage `pmax`, and line inputs once per requested reference year. It builds the common schedules once per window from the first incomplete reference year. `populate_isp_common_window!` also applies the unit-count limits (`_materialize_lifecycle_capabilities!`) before any weather rows are added. The first reference year completes the common schedules in place with its weather rows and writes every selected table. Each later reference year runs `populate_isp_common_window!` again for the Timeslice tables (`Generator_pmax`, `ESS_pmax`, `Line_fwcap`, `Line_rvcap`, `Line_n_tl`, and `Line_n_cir`) from its own calendar, adds its weather and inflow rows, and writes those tables with its demand tables. The other tables are written straight from the common schedules. Each window is written before the next one starts. With `overwrite=false`, complete windows and reference years are skipped. Missing reference-year-independent files are read from a complete requested reference year instead of rebuilt. That window then runs the common step only for the assets of the reference-year tables: Generator and Demand, plus ESS and Line when their Timeslice tables are selected. Demand inputs are loaded for the current POE only, and rooftop and utility-VRE inputs are prepared for the first POE. The builder returns `nothing`.

## Source preparation

`build_pipeline` owns the preprocessing that changes the downloaded source layout or creates ParseISP intermediates.

| Stage | Function | Main result |
| --- | --- | --- |
| Acquire configured 2024 ISP material | `download_isp2024_assets` and `download_ISP24_model` | Inputs workbook, EV workbook, 2019 supplement, outlook archive, and REZ boundaries; the model archive and its timeslice trace archive (`download_ISP24_model` also fetches the 2024 model solar and wind trace archives when called directly) |
| Expand source archives | `extract_downloads` | Extracted model, outlook, and trace directories, after downloading any missing trace archive the build needs |
| Normalise generation outlook | `build_capacity_outlook_aux` | `Auxiliary/CapacityOutlook2024.parquet` |
| Normalise storage outlook | `build_storage_outlook_aux` | `Auxiliary/StorageEnergyOutlook2024.parquet` and `Auxiliary/StorageCapacityOutlook2024.parquet` |
| Extract REZ capacity tables | `build_rez_capacity_aux` | `Auxiliary/REZCapacityOutlook2024.parquet` |

`download_files` controls acquisition only. Extraction still runs when the files exist locally. Every run rebuilds the Core outlook Parquet from the Core workbooks and replaces it, warning when it changes. Optional audit CSV is generated from Parquet with `save_auxiliary_csv=true`.
The builder composes RefYear4006 traces when it reads them, as [Creating RefYear4006](../editions/isp2024-preprocessing.md#Creating-RefYear4006) describes.

## Static construction: source adapter then shared output

The shared builder separates 2024 ISP source semantics from the output contract.

### 1. Prepare 2024 ISP inputs

`_isp2024_prepared_build` uses 2024 ISP source readers and normalised builders to construct the prepared build directly. It holds the static tables, the Generator and ESS histories, the source tables later steps read, and the ODP bundles:

```text
Bus and Demand identities
-> base and investment Line rows
-> complete Generator rows and source tables for later Generator events
-> complete ESS rows and ESS unit-count events
-> DSP and EV DER identities
```

The complete static Generator and ESS row sets are assembled in the same preparation stage:

- `build_rooftop_generator_rows` prepares rooftop-PV Generator identities;
- `_build_isp2024_vre_aggregate_rows` prepares utility solar/wind Generator identities;
- `_build_isp2024_vpp_rows` prepares coordinated-CER/VPP ESS identities.

These builders materialise static identities without writing the heavy time-series schedules.

### 2. Populate static outputs

`populate_static_outputs!` consumes only normalised inputs. Its order is part of the output contract because later identities and schedule foreign keys depend on earlier identity maps:

```text
Bus
-> Demand
-> base Line rows
-> Line investment rows
-> complete Generator rows
-> complete ESS rows
-> DSP DER identities
-> EV DER identities
```

**Bus is first.** Do not move Generator, ESS, Demand, or Line construction ahead of the bus identity map without treating the change as an output-contract change and updating dependent foreign-key logic and output tests.

## Time-varying construction

The public builder prepares and populates each window in two steps, `prepare_isp_window_inputs` -> `populate_isp_common_window!` for the common schedules of one reference year and `prepare_isp_weather` -> `populate_isp_weather_window!` for each reference year and POE.

### 1. Prepare 2024 ISP window inputs

`prepare_isp_window_inputs` takes the reference year whose Timeslice calendar selects the seasonal inputs and returns the window bundle. It prepares:

- windowed generator unit counts from the commissioning and retirement events retained from static preparation (`generator_events`) when Generator is selected;
- windowed generator `pmax` events from that reference year's seasonal ratings and retirements, and capacity reductions from the retained `generator_capacity_events`;
- Line forward and reverse capacity events from the static network inputs and that reference year's Timeslice calendar when Line is selected;
- ESS unit counts, the power, charge, and energy trajectories from the VPP outlooks, and that reference year's seasonal storage `pmax` when ESS is selected.

When `write_traces = true`, `prepare_isp_build` also loads the hydro, DSP, and EV sources. The window bundle then includes DSP availability, allocation, identity, and date inputs and EV charging inputs. Hydro inflow follows the reference year, so `prepare_isp_weather` builds it.

`prepare_isp_weather` separately prepares the operational-demand profiles for the current POE and, for the first POE, the rooftop-PV profiles and capacity targets plus the utility solar and wind assets, subregion targets, REZ targets, and profiles. With `write_traces = false`, it reads no trace profiles, while the rooftop and utility-VRE capacity targets are still prepared.

### 2. Populate common and weather outputs

`populate_isp_common_window!` passes the window inputs to shared table-level schedule builders in this order:

```text
Line Timeslice forward/reverse capacity schedules
-> Generator unit-count events
-> Generator pmax/capacity events and hydro inflow
-> ESS unit counts, trajectories, and hydro inflow
-> DSP and EV DER prediction schedules
-> lifecycle capability materialisation
```

`populate_isp_weather_window!` then adds the reference-year rows in this order:

```text
Demand load schedule
-> rooftop-PV and utility-VRE pmax schedules
-> rooftop-PV and utility-VRE capacity schedules   [first reference year]
-> Generator capacity seeds                       [first reference year]
-> manual build-out window rows                   [later reference years, Timeslice tables only]
```

The public shared builder resolves complete output tables through `resolve_output_selection`; `write_traces=false` retains selected count, capacity, storage-capability and Line schedules, not just unit counts.

### 3. Utility wind and solar

`_isp2024_normalized_utility_vre_inputs` builds the subregion and REZ targets through `_isp2024_vre_targets`, which reads the Core capacity and REZ capacity outlooks and passes them to the same builders 2026 uses, `_utility_vre_subregion_targets` and `_utility_vre_rez_targets`. Offshore wind adds to the wind target. REZ capacity rows outside the IASR Renewable Energy Zones sheet (`N0`, `V0`, and `T5`) must carry no more than 0.01 MW and are dropped.

Offshore REZ wind targets use the `WFX` (fixed) trace of each REZ. Every `<REZ>_WFL_*` (floating) generator in the 2024 PLEXOS models has `Max Units Built` 0, so 2024 offshore wind has no floating capacity. The 2024 IASR `Build limits` sheet gives nonzero floating limits, for example V7 5,000 MW and V8 3,330 MW, and the parser follows the PLEXOS models.

Named wind and solar farms take the traces their PLEXOS `Rating` names, which `ISP24_VRE_RATING_TRACES` holds (see `scripts/generate_vre_rating_traces.jl`). `_isp2024_vre_model_inputs` maps each IASR Existing, Committed, Anticipated, and Additional farm to its PLEXOS units through the IASR `Retirement` sheet, and a farm whose units name different traces becomes one piece per trace. Each piece takes its units' PLEXOS capacity in each financial year, and retires on its last unit's PLEXOS `Units` retirement date, read through `_isp_read_model_retirement_dates`. Existing and Committed farms keep their IASR capacity as static MW, split equally across a farm's pieces; Anticipated and Additional farms have zero. `populate_utility_vre_pmax_schedule!` and `populate_utility_vre_capacity_schedule!` drop a retired piece from the first financial year starting on or after its date.

`normalize_isp2024_generator_rows` gives each thermal station one Generator row per DUID on the IASR `Seasonal ratings` sheet, keyed by that DUID and named after the station. Fuel comes from `Summary Mapping` column I, and a combined-cycle unit takes its gas or steam turbine type from the minimum-load and ramp sheets, which also supply its own minimum load and ramp rates. A combined-cycle unit takes its capacity from the IASR `CCGT Unit Max Capacity` sheet; the 2024 PLEXOS models swap Darling Downs DDPS1_GT1 (IASR 121.5 MW) and DDPS1_ST (IASR 280 MW). `_isp_generator_unit_capacity` sizes every other unit with its 2024 PLEXOS `Max Capacity` times `Units`, and a later `Max Capacity` change, such as Mt Piper MP2 rising to 690 MW on 2027-07-01, becomes a `Generator_capacity_sched` event. A unit absent from PLEXOS takes an equal share of its station's IASR capacity. Hydro stations keep one row per station. The shared identical-unit grouping can merge equal units of a station again.

`_build_isp2024_generator_retirement_events` reads each thermal unit's PLEXOS `Units` retirement date with the same reader as 2026 and emits the events through the shared `_unit_retirement_events`. Only stations the IASR `Retirement` sheet closes within the schedule are read. Units of one station can retire on different dates; Hallett's AGLHALRE retires in 2050, the other twelve units in 2032.

## Build-outs and output writing

The shared builder appends manual static assets after source static projection and retains a source-only static view for source-backed schedules. `_append_buildout_window!` adds manual counts and capabilities after common/weather projection; standalone `add_buildouts!` applies manual build-outs to a given static and varying container.
A supplied `buildout_filepath` enables the manual build-out path; `sc_buildouts` optionally selects a sheet for each requested scenario. No automatic thermal/storage solver is used.
`_apply_manual_buildouts!` normalises the manual rows with the approved 2024 ISP manual properties and adds Generator or ESS identities and their unit-count schedules.
Because the writer runs afterwards, those additions are included in the final static and unit-count output files.

`_write_isp_data` writes the static tables once and each selected schedule as it is built through `write_time_data`, which keeps existing files unless `overwrite=true`.
`alt_names` in `src/utils/writing/ParseISPutils-writing.jl` is the filename authority:

| Container field | Output basename |
| --- | --- |
| `bus` | `Bus` |
| `dem` | `Demand` |
| `der` | `DER` |
| `ess` | `ESS` |
| `gen` | `Generator` |
| `line` | `Line` |
| `dem_load` | `Demand_load_sched` |
| `der_pred` | `DER_pred_sched` |
| `ess_emax` | `ESS_emax_sched` |
| `ess_lmax` | `ESS_lmax_sched` |
| `ess_n` | `ESS_n_sched` |
| `ess_pmax` | `ESS_pmax_sched` |
| `ess_inflow` | `ESS_inflow_sched` |
| `gen_n` | `Generator_n_sched` |
| `gen_pmax` | `Generator_pmax_sched` |
| `gen_inflow` | `Generator_inflow_sched` |
| `line_fwcap` | `Line_fwcap_sched` |
| `line_rvcap` | `Line_rvcap_sched` |
| `line_n_tl` | `Line_n_tl_sched` |
| `line_n_cir` | `Line_n_cir_sched` |

`dem_load` is the one exception: `write_time_data` overrides its `alt_names` basename per requested POE, so the file actually written is `Demand_load_poe<poe>_sched.csv`, not `Demand_load_sched.csv`.

The file extension is selected by the writer (`.csv` or `.arrow`). The [output-tables reference](../generated/isp2024/reference/output-tables.md) remains the field-level output contract.

## Output lineage

Use this section when maintenance starts from an output file rather than from a parser function.
Each output traces back to its producer path and calls out the columns whose identity, derivation, schedule overlay, or multi-source construction is not obvious from the schema alone.
Use the [output-tables reference](../generated/isp2024/reference/output-tables.md) for the complete column list and the [source-data reference](../generated/isp2024/reference/source-data.md) for exact workbook, worksheet, range, key, field, and unit definitions.

### Static outputs

#### `Bus.csv`

Lineage:

```text
_build_isp2024_bus_rows
-> _isp2024_prepared_build.static_tables.bus
-> populate_static_outputs!
-> populate_bus_output!
-> ts.bus
-> Bus.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_bus` | Assigned as `1:n` after normalised bus rows are sorted by `output_order`. `populate_bus_output!` returns the `name -> id_bus` map used by later static outputs. |
| `name` | Must be unique. It is the shared-layer identity key used to resolve Demand, Line, and EV relationships. |
| `id_area` | Copied from the normalised 2024 ISP bus row. It is not derived in the shared output layer. |
| `latitude`, `longitude` | Copied from the normalised bus row. Source-specific location selection remains upstream of `populate_bus_output!`. |

`Bus.csv` is the first static output by contract. A change to bus ordering or naming can change foreign keys in several later tables even when their source data do not change.

#### `Demand.csv`

Lineage:

```text
dem_load
-> source_ts.dem
-> _isp2024_prepared_build.static_tables.demand
-> populate_demand_output!
-> ts.dem
-> Demand.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_dem` | Assigned as `1:n` after normalised demand rows are sorted by `output_order`. The returned demand identity is used by demand schedules and DER construction. |
| `id_bus` | Re-resolved from the normalised `bus_name` through the final `Bus` identity map. A missing bus is a hard error. |
| `load_` | Static load baseline copied from normalised `load_mw`. `Demand_load_sched.value` overlays this field for a scenario and timestamp. |
| `controllable` | Controls DSP identity creation. DSP rows are created only for Demand rows with `controllable = true` on a selected DSP Bus. |
| `voll` | Copied from normalised `voll_per_mwh`; the shared output layer does not derive it. |

#### `Line.csv`

Lineage:

```text
read_isp2024_network_sources
-> normalize_isp2024_line_inputs
-> _isp2024_prepared_build.static_tables.network.lines
-> populate_static_outputs!
-> populate_line_output!

_build_isp2024_line_investment_rows
-> _isp2024_prepared_build.static_tables.network.investments
-> populate_static_outputs!
-> append_line_investment_output!

-> ts.line
-> Line.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_lin` | Base rows are numbered after `output_order` sorting. Investment rows are appended with IDs starting after the final base-line ID. |
| `alias` | The 2024 ISP adapter uses the existing Line alias as the normalised `line_key` that connects staged and seasonal capacity inputs to the final line identity. |
| `id_bus_from`, `id_bus_to` | Resolved from normalised bus names through the final `Bus` identity map. Missing endpoints are hard errors. |
| `fwcap`, `rvcap` | Static forward and reverse transfer-capacity values. `Line_fwcap_sched` and `Line_rvcap_sched` overlay them for a scenario and timestamp. |
| `n` | Unit count used with `fwcap` and `rvcap` when reconstructing aggregate transfer capacity. It is 1, so `fwcap` and `rvcap` hold the whole flow-path capacity. |
| `n_tl`, `n_cir` | Transmission lines and circuits on the flow path, read by `read_line_circuit_counts` from the IASR `Network representation!B3:C17` table. Both CNSW-SNW limits carry the corridor's counts. Investment rows take the counts that `_option_circuit_counts` reads from a single, unambiguous line item in the `Augmentation Description` column of `Flow Path Augmentation options!B11:N94`; otherwise they are empty. |
| `investment` | Distinguishes the investment rows appended after the existing network from the base line rows. |

The shared `line_ids` map includes baseline and investment rows. The schedule stage uses these same persistent identities for seasonal ratings, baseline revisions and candidate commissioning.

#### `Generator.csv`

Lineage:

```text
read_isp2024_generator_sources -> normalize_isp2024_generator_rows
+ build_rooftop_generator_rows
+ _build_isp2024_vre_aggregate_rows
-> _isp2024_prepared_build.static_tables.generator.rows
-> populate_static_outputs!
-> append_generator_output!

optional _apply_manual_buildouts!
-> final ts.gen
-> Generator.csv
```

The append order is base generators, rooftop-PV generators, utility solar/wind generators, then any optional build-out additions.

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_gen` | Generated in the shared static order: existing generators, then new entrants, each by technology, type, fuel, Bus, and name. It is not copied as a permanent source identifier. Schedule foreign keys depend on the resulting IDs. |
| `id_bus` | Copied from the normalised Generator row. Unlike Demand and Line, `append_generator_output!` does not resolve a bus name; the 2024 ISP adapter must already supply an `id_bus` consistent with the final Bus contract. |
| `pmax` | Static per-unit maximum output. `Generator_pmax_sched.value` overlays it. Aggregate maximum output is reconstructed from the applicable `pmax * n`. |
| `n` | Static unit count. `Generator_n_sched.value` overlays it. Build-outs can add both Generator identities and unit-count schedule rows. |
| `forate` | Derived only in the shared output layer as `1 - (fullout + partialout * (1 - derate))`. Do not source or calculate a second independent `forate` in the edition adapter. |
| `cfom` | Shared output converts normalised `fom_per_kw_year` to the final value with `* 1000`. The current 2024 ISP adapter normalises the legacy `source_ts.gen.cfom` with `/ 1000` before this projection. |
| `fuel`, `tech`, `type` | Copied from normalised rows. Source-specific classification and mapping belong upstream of the shared output layer. |
| commitment fields | `down_time`, `up_time`, `last_state*`, start/shut cost, and start/shut time fields are projected from the normalised row; the shared layer does not infer commitment state. |

For rooftop PV and utility VRE, the static row establishes the Generator identity and static parameters. Trace- and outlook-dependent availability belongs in `Generator_pmax_sched.csv`; do not treat static `pmax` as the time-series availability value.

#### `ESS.csv`

Lineage:

```text
read_isp2024_storage_sources -> normalize_isp2024_storage_rows
+ _build_isp2024_vpp_rows
-> _isp2024_prepared_build.static_tables.storage.rows
-> populate_static_outputs!
-> append_ess_output!

optional _apply_manual_buildouts!
-> final ts.ess
-> ESS.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_ess` | Generated in the shared static order: existing storage, then new entrants, then coordinated-CER/VPP storage, each by technology, type, Bus, and name. |
| `id_bus` | Copied from the normalised ESS row. The adapter must supply an ID consistent with the final Bus identity contract. |
| `pmax` | Static per-unit maximum discharging output. `ESS_pmax_sched.value` can overlay it; aggregate output uses the applicable `pmax * n`. |
| `lmax` | Static per-unit maximum charging input. `ESS_lmax_sched.value` can overlay it; aggregate charging input uses `lmax * n`. |
| `emax` | Static maximum stored-energy quantity for the unit. `ESS_emax_sched.value` can overlay it. |
| `emin`, `eini` | Used with the applicable `emax` when reconstructing minimum and initial stored energy. |
| `n` | Static unit count. `ESS_n_sched.value` overlays it. |

The shared ESS projection mostly preserves the normalised fields. Capacity and energy trajectories are materialised separately as schedules rather than rewritten into the static row for each planning date.

#### `DER.csv`

Lineage:

```text
dsp_der_bands(ISP24_DSP_PRICE_BANDS)
-> populate_dsp_der_identities!

build_ev_der_identity_rows
-> populate_ev_der_identities!

-> ts.der
-> DER.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_der` | Assigned to all DSP identities first, by Bus and band, then to EV identities by Bus. `DER_pred_sched` joins through this generated ID. |
| `tech` | Set to `DSP` for demand-side participation identities and `EV` for electric-vehicle identities. |
| `id_dem` | DSP identities attach directly to the controllable Demand row of each selected DSP Bus. EV identities resolve `bus_name -> id_bus -> id_dem`, so the Bus and Demand maps must already be final. |
| `pred_max` | Static prediction/availability baseline is zero for the current 2024 ISP DSP and EV identities. Time-varying availability is written to `DER_pred_sched`. |
| `cost_red` | Supplied by the 2024 ISP static-band or EV adapter rows. The shared identity functions copy the value; they do not choose the economic assumption. |
| `n` | Set to one for the current 2024 ISP DSP and EV identities. |

The 2024 ISP adapter defines five ordered DSP bands and one selected DSP Bus per region: SQ, SNW, VIC, TAS and CSA. Each of these controllable Demand identities receives one DER row for each band; EV identities are appended afterwards.

### Schedule outputs

Every schedule uses the common row shape `id`, asset foreign key, `scenario`, `date`, `value`.
The schedule `id` is a row identifier; the asset foreign key (`id_dem`, `id_gen`, `id_ess`, `id_lin`, or `id_der`) is the relationship back to the static table.

#### `Demand_load_sched.csv` (written per POE as `Demand_load_poe<poe>_sched.csv`)

Lineage:

```text
_isp2024_normalized_profiles
-> populate_demand_load_schedule!
-> tv.dem_load
-> Demand_load_poe<poe>_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_dem` | Taken from the subregion-to-Demand mapping prepared from the final `ts.dem` identities. |
| `scenario`, `date` | The requested problem blocks select scenario and date coverage. Daily 48-value source profiles are written as 30-minute rows at the default `tstep = 30`. With `tstep = 60`, `pair_halfhours_to_hourly` first averages adjacent half-hours into hourly rows. |
| `value` | Demand load in MW at the timestamp. It overlays `Demand.load_`. Profile selection also depends on the requested reference year and POE. |

#### `Generator_n_sched.csv`

Lineage:

```text
_build_isp2024_generator_commissioning_events
+ _build_isp2024_generator_retirement_events
-> generator_events
-> project_lifecycle_events
-> append_generator_n_events!

optional build-outs
-> tv.gen_n
-> Generator_n_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_gen` | Resolved from normalised `asset_key` through the complete Generator identity map. Unknown generator keys are hard errors. |
| `scenario`, `date` | Events are validated against the active scenario set and sorted deterministically by output order, scenario, and date. |
| `value` | Installed generator-unit count. It overlays `Generator.n`. |

Commissioning dates come from the 2024 PLEXOS `Units` records (`_isp_read_model_commissioning_dates`) for the generators the IASR lists as commissioning after 2020 or without a date. The PLEXOS models represent Kurri Kurri OCGT as two unit objects. The 2024 ISP adapter combines the commissioning events with the model retirement events before the shared append stage.

#### `Generator_pmax_sched.csv`

Lineage:

```text
read_isp2024_named_seasonal_ratings
-> normalize_isp2024_generator_seasonal_ratings
-> build_isp2024_generator_seasonal_pmax_events

read_isp2024_technology_seasonal_ratings
-> _thermal_candidate_seasonal_pmax_events

-> _window_generator_events
-> append_generator_pmax_events!

_isp2024_normalized_profiles(...; rooftop = true)
-> populate_rooftop_pv_schedule!

_isp2024_normalized_utility_vre_inputs
-> populate_utility_vre_pmax_schedule!

-> tv.gen_pmax
-> Generator_pmax_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_gen` | Joins each capacity event or profile row to the final merged Generator identity map. |
| `scenario`, `date` | Seasonal-rating and retirement events are event-dated; rooftop and utility-VRE rows follow the requested problem windows. |
| `value` | Maximum generator output in MW at the timestamp and overlays `Generator.pmax`. The table deliberately combines several producer paths, so diagnose a row by Generator identity before choosing which source path to inspect. |

`normalize_isp2024_generator_seasonal_ratings` gives each thermal unit its own DUID's ratings from the IASR `Seasonal ratings` sheet. For a hydro station, it sums the station's DUID ratings and divides by its unit count. The builder then sets static `n` to 0 for units awaiting commissioning. Thermal candidates use their unit size multiplied by the technology rating percentage.

Static `capacity` is nameplate power per unit. Static `pmax` uses the highest FY2024-25 rating (Summer Peak, Summer Typical, and Winter 2024). Unrated and unbuilt stations retain nameplate power.

`Generator_pmax_sched` follows the regional Timeslice and retains the last published rating for each season until retirement. Retirement sets `pmax` to 0. Unrated generators have only retirement events. See [Seasonal ratings and timeslices](../editions/seasonal-ratings-and-timeslices.md) for the calendar and year columns.

Rooftop profiles follow the same `tstep` rule as demand (30-minute rows by default, adjacent-pair hourly means with `tstep = 60`) and are rounded to four decimal places before schedule rows are appended.
Utility-VRE construction consumes named-farm pieces, subregion targets, REZ targets, profiles, and the pieces' retirement dates. Each financial year uses its own targets. Source selection and target normalisation remain in the 2024 ISP adapter, as described under Utility wind and solar above.

#### `Generator_inflow_sched.csv`

Lineage:

```text
_isp2024_hydro_inflows + _isp2024_hydro_annual_limits
+ _isp2024_hydro_snowy_monthly, read once for the selected scenarios
-> _isp2024_hydro_assets, bound to the static generators
-> build_isp2024_generator_hydro_inflow with scope_hydro_inflows + scope_hydro_annual
-> build_generator_hydro_inflow_schedule
-> gen_inflow_sched scratch output
-> append_generator_hydro_inflow! into final varying output
-> tv.gen_inflow
-> Generator_inflow_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_gen` | Identifies the hydro Generator that receives the inflow allocation. |
| `scenario`, `date` | A step schedule at each source's own cadence: one row per month for the `MonthlyNaturalInflow_*` traces and the Snowy scheme, and per financial year on 1 July for an annual energy limit. Each requested problem window opens with a row at its `dstart` carrying the value in force then, followed by every source row inside the window. |
| `value` | MW-equivalent inflow rate for one generator unit, held until the unit's next row. It relates to `Generator.n` rather than replacing a static Generator field. An annual limit becomes GWh × 1000 ÷ the hours in its own financial year. |

`build_generator_hydro_inflow_schedule` is source-free: it allocates each grouped inflow row across generators using capacity shares and unit counts, then slices each unit's rows to the problem windows. The 2024 ISP adapter owns the source reads and normalisation that produce its asset, monthly, annual, and Snowy inputs; `build_monthly_snowy` gives the Snowy scheme one row per month. `read_isp2024_hydro_inflow_sources` reads those sources once for the selected scenarios, `_isp2024_bind_hydro_inflow_inputs` binds them to the static generators, and `build_isp2024_generator_hydro_inflow` restricts the prepared monthly and annual tables to the requested problems with `scope_hydro_inflows` and `scope_hydro_annual`, the same scoping the 2026 ISP adapter uses. Scoping keeps the row in force at the first problem start and the annual entry after the last one, so a window starting after the last source row still receives that row.

#### `ESS_n_sched.csv`

Lineage:

```text
normalize_isp2024_storage_rows(...).n_events
-> _isp2024_prepared_build.histories.ess_events
-> project_lifecycle_events
-> append_ess_n_events!

optional build-outs
-> tv.ess_n
-> ESS_n_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_ess` | Resolved from the ESS `asset_key` through the final ESS identity map. |
| `scenario`, `date` | Base 2024 ISP commissioning/unit events are created during static preparation and retained in the varying container. |
| `value` | Installed storage-unit count. It overlays `ESS.n`. |

`normalize_isp2024_storage_rows` creates the base commissioning events during static preparation. Optional build-outs can append later unit-count events.

#### `ESS_pmax_sched.csv`

Lineage:

```text
_build_isp2024_vpp_trajectories
-> prepare_isp_window_inputs(...).storage.trajectories
-> populate_ess_trajectory_schedules!

read_isp2024_named_seasonal_ratings
-> _isp2024_ess_seasonal_members
-> _member_seasonal_pmax_events

read_isp2024_technology_seasonal_ratings
-> _storage_stock_seasonal_pmax_events

-> _replace_ess_seasonal_pmax!
-> tv.ess_pmax
-> ESS_pmax_sched.csv
```

A named ESS row takes the summed ratings of its IASR members from the `Seasonal ratings` named tables. New-entrant storage stock multiplies its dated MW by the technology percentages. New-entrant pumped hydro has 100% in every season, so it has no seasonal events. `_replace_ess_seasonal_pmax!` replaces the trajectory rows of each ESS and scenario that has seasonal events. `_materialize_lifecycle_capabilities!` then sets `pmax` to 0 on every date where `ESS_n_sched` is 0, so a retired storage row has no rating. For example, Goulburn River BESS and Limondale BESS retire on 1 July 2045, the date of their PLEXOS `Units` change to 0.

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_ess` | Resolved from the trajectory or seasonal-event `asset_key` through the final ESS identity map. |
| `scenario`, `date` | Copied from the normalised ESS trajectory row, or the seasonal event date, after deterministic sorting. |
| `value` | Maximum discharging output in MW and overlays `ESS.pmax`. A trajectory row with missing `pmax` produces no `ESS_pmax_sched` row. |

#### `ESS_lmax_sched.csv`

Lineage:

```text
_build_isp2024_vpp_trajectories
-> prepare_isp_window_inputs(...).storage.trajectories
-> populate_ess_trajectory_schedules!
-> tv.ess_lmax
-> ESS_lmax_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_ess` | Uses the same trajectory identity resolution as `ESS_pmax_sched`. |
| `scenario`, `date` | Copied from the normalised ESS trajectory row. |
| `value` | Maximum charging input in MW and overlays `ESS.lmax`. A trajectory row with missing `lmax` produces no `ESS_lmax_sched` row. |

#### `ESS_emax_sched.csv`

Lineage:

```text
_build_isp2024_vpp_trajectories
-> prepare_isp_window_inputs(...).storage.trajectories
-> populate_ess_trajectory_schedules!
-> tv.ess_emax
-> ESS_emax_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_ess` | Uses the same trajectory identity resolution as the ESS power schedules. |
| `scenario`, `date` | Copied from the normalised ESS trajectory row. |
| `value` | Maximum stored-energy capacity in MWh and overlays `ESS.emax`. A trajectory row with missing `emax` produces no `ESS_emax_sched` row. |

#### `ESS_inflow_sched.csv`

Lineage:

```text
gen_inflow_sched
-> ess_inflow_sched
-> scratch ESS inflow output
-> append_ess_hydro_inflow! into final varying output
-> tv.ess_inflow
-> ESS_inflow_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_ess` | Identifies the storage asset receiving the hydro inflow allocation. |
| `scenario`, `date` | A monthly step schedule from the Snowy scheme series, windowed and seeded the same way as `Generator_inflow_sched`. |
| `value` | MW-equivalent inflow rate for one storage unit, held until the next row. It relates to `ESS.n` rather than replacing a static ESS field. |

#### `Line_fwcap_sched.csv`

Lineage:

```text
normalize_isp2024_line_inputs(...).capacity_states and .revisions
+ 2024 ISP Timeslice trace (normalize_timeslice_trace)
+ Core Timings (read_isp2024_core_timings -> build_isp2024_line_buildout_events)
-> line_capacity_resolver
-> build_line_capacity_schedule_events
-> append_line_capacity_events!
-> tv.line_fwcap
-> Line_fwcap_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_lin` | Resolved through the shared baseline/investment identity map. |
| `scenario`, `date` | Each window starts with the capacity in force at its start. Baseline rows change with the receiving-bus region's Timeslice state and dated revisions (Project EnergyConnect stages, Stage 2 on Heywood and SESA-CSA, and Waratah uplifts and their SIPS end). Candidate rows commission from that scenario's Core `Timings` selection for `CDP14`; ParseISP anchors `StartFYE` at 1 July of the preceding calendar year. This financial-year step is not an exact commissioning-date claim. |
| `value` | Maximum forward transfer capacity in MW, overlaying `Line.fwcap`. Baseline capacity follows the receiving-bus region's Peak, Summer or Winter rating, as PLEXOS tags `Max Flow`. Candidates start at zero and step to their IASR option capacity when selected; unselected candidates remain zero. Zero-MW control options and REZ-only timings do not create positive Line capacity. |

#### `Line_rvcap_sched.csv`

Lineage:

```text
normalize_isp2024_line_inputs(...).capacity_states and .revisions
+ 2024 ISP Timeslice trace (normalize_timeslice_trace)
+ Core Timings (read_isp2024_core_timings -> build_isp2024_line_buildout_events)
-> line_capacity_resolver
-> build_line_capacity_schedule_events
-> append_line_capacity_events!
-> tv.line_rvcap
-> Line_rvcap_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_lin` | Uses the same baseline/investment identity mapping as the forward schedule. |
| `scenario`, `date` | Uses the same timing rules as `Line_fwcap_sched`, but follows the sending-bus region's Timeslice state. |
| `value` | Maximum reverse transfer capacity in MW, overlaying `Line.rvcap`. Baseline capacity follows the sending-bus region's Peak, Summer or Winter rating, as PLEXOS tags `Min Flow`. Candidate capacity follows the same commissioning rule as the forward schedule, using the option's reverse MW. |

#### `Line_n_tl_sched.csv` and `Line_n_cir_sched.csv`

Lineage:

```text
Line.n_tl, Line.n_cir, and revision n_tl_delta, n_cir_delta
-> line_capacity_resolver (with the capacities above)
-> build_line_capacity_schedule_events
-> append_line_capacity_events!
-> tv.line_n_tl, tv.line_n_cir
-> Line_n_tl_sched.csv, Line_n_cir_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_lin` | Uses the same identity mapping as the capacity schedules. A Line with an unknown count has no rows. |
| `scenario`, `date` | A row is written at each window start and wherever the count changes. A count change must coincide with a `fwcap` or `rvcap` change; `build_line_capacity_schedule_events` throws otherwise. |
| `value` | Lines or circuits in service: zero while the Line has no capacity in either direction (an unbuilt candidate, or Project EnergyConnect before its first stage), otherwise `Line.n_tl` or `Line.n_cir` plus any dated revision delta. |

#### `DER_pred_sched.csv`

Lineage:

```text
DSP availability + allocations + dates + DSP identities
-> populate_dsp_schedule!

EV profiles + vehicle numbers + charging shares + subregional allocation + EV identities
-> build_ev_der_schedule
-> append_ev_der_schedule!

-> tv.der_pred
-> DER_pred_sched.csv
```

Important columns:

| Column | Maintainer rule |
| --- | --- |
| `id_der` | DSP rows resolve by `(subregion, band_order)`; EV rows resolve through the EV identity associated with each allocated bus. |
| `scenario`, `date` | DSP dates come from the normalised period/season date table, where a period is a financial-year label for summer and a calendar-year label for winter. EV rows are built over the requested problem timestamps. |
| `value` | Available demand-reduction quantity in MW and overlays `DER.pred_max`. DSP rows write `available_mw` on the selected Bus of each region; EV values are constructed from the normalised charging profiles, vehicle counts, charging shares, and subregional allocations. |

### Cross-output contracts

The output hierarchy depends on a small set of contracts that span more than one CSV:

1. **Bus identity comes first.** Demand and Line resolve bus names through the final Bus map, while EV identity construction resolves bus to Demand. Generator and ESS adapters must already carry bus IDs that agree with the same final Bus ordering.
2. **Static IDs are generated output identities.** `id_bus`, `id_dem`, `id_lin`, `id_gen`, `id_ess`, and `id_der` are produced by deterministic output ordering. Do not treat a source workbook row number or source-side temporary ID as a stable substitute.
3. **Schedule row IDs are not asset IDs.** The schedule `id` identifies a schedule row. The asset foreign key is the `id_*` column and must resolve to the corresponding static output.
4. **Schedules overlay specific static fields.** Demand load, Generator `n`/`pmax`, ESS `n`/`pmax`/`lmax`/`emax`, Line `fwcap`/`rvcap`, and DER `pred_max` use schedule values for the selected scenario and timestamp. Hydro inflow schedules are related per-unit quantities rather than overlays of a static inflow column.
5. **Append order is part of identity stability.** Base Generator rows precede rooftop and utility-VRE rows; base ESS rows precede coordinated-CER/VPP rows; optional build-outs are applied later. Reordering these families can renumber IDs and therefore changes schedule foreign keys and output files.
6. **Source semantics stop at the adapter boundary.** Workbook paths, worksheet names, source labels, release-specific mappings, and source-row interpretations stay in 2024 ISP source preparation and normalisation. Shared `ParseISP-output-*.jl` builders receive normalised facts and own only the source-independent output transformations described above.

## Trace a maintenance change

| Change | Start here | Follow through |
| --- | --- | --- |
| AEMO workbook, sheet, range, or trace path changes | the relevant `src/source_specs/ParseISP-2024*.jl` definition | matching 2024 ISP domain parser -> `ParseISP-2024core.jl` normalisation -> affected shared output builder |
| Auxiliary outlook shape changes | `ParseISP-scrapper-build.jl` | generated `Auxiliary/` workbook -> source spec/reader -> normalised bundle -> Generator or ESS output |
| Asset identity or static ordering changes | `ParseISP-2024core.jl` and `ParseISP-output-pipeline.jl` | identity maps -> schedule foreign keys -> output tables |
| Demand, VRE, hydro, DSP, or EV schedule semantics change | `prepare_isp_window_inputs`, `prepare_isp_weather`, and the source-specific parser | corresponding `populate_*_schedule!` or `append_*` shared builder -> schedule output |
| Output filename changes | `ParseISPutils-writing.jl` | `alt_names` -> CSV/Arrow outputs -> documentation and downstream consumers |
| Build-out behaviour changes | `ParseISP-2024buildout.jl` | `_apply_manual_buildouts!` -> static Generator/ESS plus unit-count schedules -> writer |

For exact source selections, follow the source ID into [2024 ISP source data](../generated/isp2024/reference/source-data.md).
For exact output fields and joins, follow the affected basename into [2024 ISP output tables](../generated/isp2024/reference/output-tables.md).

## Validation paths

Use the narrowest test that covers the changed layer, then run the broader pipeline checks before merging a cross-layer change:

- `test/test_output_pipeline.jl` checks the source-free shared static-output pipeline;
- `test/test_buildout_defaults_documentation_2024.jl` covers build-out defaults and injection behaviour;
- `test/README.md` lists the maintained test roles and data requirements;
- `docs/check.jl` checks source-link routing plus Literate page selection and data preflight; `docs/make.jl` validates report-registry parity, the committed documentation tree, registry outputs, navigation, and Documenter doctests.

Run the package suite with:

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

Run the lightweight documentation check with:

```sh
julia --project=docs docs/check.jl
```

Build the committed documentation with:

```sh
julia --project=docs docs/make.jl
```

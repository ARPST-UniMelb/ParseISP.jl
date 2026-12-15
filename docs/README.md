# ParseISP documentation maintenance

This guide describes the maintained documentation sources, the Literate rendering workflow, and the checks required before publishing the Documenter site.
It is for maintainers; ordinary readers should begin with the rendered site.

## Fresh-clone setup

ParseISP's root `Project.toml` declares Julia `1.11` compatibility.
Clone the canonical repository, then instantiate the package and documentation environments separately:

```sh
git clone https://github.com/ARPST-UniMelb/ParseISP.jl.git
cd ParseISP.jl
julia --project=. -e 'using Pkg; Pkg.instantiate()'
julia --project=docs -e 'using Pkg; Pkg.instantiate()'
```

The root environment contains ParseISP and its runtime and test dependencies.
`docs/Project.toml` is a separate environment for Documenter, Literate, plotting, workbook inspection, and documentation tests.
Its committed source override resolves ParseISP from the same checkout:

```toml
[sources]
ParseISP = {path = ".."}
```

These are the local-maintainer environment defaults.
The documentation scripts use the project selected when Julia starts and do not activate `docs/Project.toml` themselves.
A separate environment with the required documentation dependencies can therefore be selected with `--project=<environment>`; `build_all.jl` and `render_changed.jl` preserve that active project when they start another documentation stage.

The repository does not commit `Manifest.toml` files.
Instantiate each environment from its `Project.toml`, and change dependency constraints only when dependencies are intentionally updated.
After pulling commits that change dependencies in `Project.toml`, re-resolve an existing checkout with `julia --project=docs -e 'using Pkg; Pkg.resolve()'` (and the same for `--project=.`).
The lightweight documentation check is data-free.
Literate pages with `data_requirements` need the configured report, download, or generated-output roots described below.

To instantiate the documentation environment and build the site from the committed generated Markdown:

```sh
julia --project=docs -e 'using Pkg; Pkg.instantiate()'
julia --project=docs docs/make.jl
open docs/build/index.html  # macOS; xdg-open on Linux, start on Windows
```

This build does not execute Literate pages and does not require local ISP data.

While iterating on Literate sources, re-render only the pages whose source changed instead of the whole published set:

```sh
julia --project=docs docs/render_changed.jl
```

`render_changed.jl` resolves the changed `docs/literate/**/*.jl` files (staged, unstaged, or untracked, versus `HEAD`) to their registry page IDs and re-renders just those in place through `ParseISP_LITERATE_PAGES`.
It reports changed documentation `.jl` files that are not registered page sources, including shared files under `docs/utils/`, since those can affect many pages.
Run the full `docs/render_literate.jl` before committing regenerated Markdown; the changed-only path skips the whole-set completeness and atomic-replacement checks.

## Prepare local data for complete regeneration

Regenerating every published Literate page requires the referenced ISP report PDFs, extracted source assets, and generated datasets for both ISP editions.
The REZ weather-grid and subregional network pages use NaturalEarth.jl's package cache for their country basemap. Its first render downloads the 1:50m data; subsequent renders reuse that cache. A site build from committed figures does not fetch the basemap.
Start Julia at the repository root with `julia --project=.` and run:

```julia
using ParseISP

repo = pwd()

reports_2024   = joinpath(repo, "data", "ISP24", "pisp-reports")
downloads_2024 = joinpath(repo, "data", "ISP24", "pisp-downloads")
datasets_2024  = joinpath(repo, "data", "ISP24", "pisp-datasets")

reports_2026   = joinpath(repo, "data", "ISP26", "pisp-reports")
downloads_2026 = joinpath(repo, "data", "ISP26", "pisp-downloads")
datasets_2026  = joinpath(repo, "data", "ISP26", "pisp-datasets")

# Reports referenced by the documentation.
ParseISP.download_ISP24_reports(
    outdir = reports_2024,
    overwrite = false,
)

ParseISP.download_ISP26_reports(
    outdir = reports_2026,
    overwrite = false,
)

poe = [10, 50]
target_years = [2030, 2035, 2040, 2041, 2042, 2045]
ParseISP.build_ISP24_datasets(
    downloadpath          = downloads_2024,
    poe                   = poe,
    reftrace              = [2017, 4006],
    years                 = target_years,
    output_root           = datasets_2024,
    write_csv             = false,
    write_arrow           = true,
    scenarios             = [1, 2, 3],
    overwrite             = false,
    add_trace_formats     = [:parquet],
    remove_trace_formats  = [:zip, :csv],
    save_auxiliary_csv    = true,
)

poe = [10, 50, 90]  # build_ISP26_datasets support POE 90
ParseISP.build_ISP26_datasets(
    downloadpath          = downloads_2026,
    poe                   = poe,
    reftrace              = [2017, 5000],
    years                 = target_years,
    output_root           = datasets_2026,
    write_csv             = false,
    write_arrow           = true,
    scenarios             = [1,2,3],
    overwrite             = false,
    add_trace_formats     = [:parquet],
    remove_trace_formats  = [:zip, :csv],
    save_auxiliary_csv    = true,
)

# REZ-resolution dataset for Step Change, POE 10, and reference year 2017.
ParseISP.build_ISP26_datasets(
    downloadpath          = downloads_2026,
    poe                   = [10],
    reftrace              = [2017],
    years                 = [2030, 2035, 2040, 2045, 2050],
    output_root           = joinpath(repo, "data", "ISP26", "pisp-datasets-rez"),
    write_csv             = false,
    write_arrow           = true,
    scenarios             = [2],
    spatial_resolution    = :rez,
    overwrite             = false,
    add_trace_formats     = [:parquet],
    remove_trace_formats  = [:zip, :csv],
)
```

The 2024 ISP build writes the schedule used by the default documentation profile under `data/ISP24/pisp-datasets/ODP/ref4006/schedule-2030`, with the static tables consumed by the same profile shared directly under `data/ISP24/pisp-datasets/`.
The 2024 seasonal pmax tutorial reads the 2024 `schedule-2045` for storage retirement.
The recipe writes Zstd-compressed Arrow outputs and keeps only the Parquet copy of each source trace.
Downloaded and generated files remain under `data/`, which is ignored by Git.

After preparing the local data, regenerate the published pages and build the site:

```sh
julia --project=docs docs/render_literate.jl
julia --project=docs docs/make.jl
```

The combined entry point runs those stages in sequence:

```sh
julia --project=docs docs/build_all.jl
```

Local data are required for complete Literate regeneration, but not for a site build from the committed generated Markdown with `julia --project=docs docs/make.jl`.

## Documentation architecture

| Surface | Responsibility |
| --- | --- |
| `docs/src/index.md` | Package entry points, written for the latest edition. |
| `docs/src/quickstart.md` | Package-user installation, a first build of the latest edition, output checks, and next steps. |
| `docs/src/contributing.md` | Contributor workspace setup, package and documentation tests, and documentation-change checks. |
| `docs/src/editions/` | Edition overviews, "New in" pages, preprocessing workflows, and the source-material, output-model, trace, and seasonal pages. |
| `docs/src/concepts.md` | Edition-neutral explanation of the asset, scenario, trace, and static/schedule model. |
| `docs/src/assumptions.md` | Edition-neutral modelling scope, caveats, validation responsibilities, and external checks. |
| `docs/src/api.md` | Public 2024 ISP build and source-acquisition API boundary. |
| `docs/literate/shared/source_material/` | Edition-neutral source documentation organised by subject. |
| `docs/literate/isp2026/` and `docs/literate/isp2024/` | Executable reference, tutorial, validation, and analysis sources of each edition. |
| `docs/config/source-material-coverage.toml` | Machine-readable ownership ledger for active source reads, parameter files, and mapping families. |
| `docs/config/page-registry.toml` | Explicit list of page registry files under `docs/config/pages/`. |
| `docs/config/pages/` | Explicit page declarations grouped by track and workbook. |
| `docs/config/source-links.toml` | Local-to-public source-link registry used by the Documenter staging step. |
| `docs/utils/ParseISPDocUtils.jl` | Module facade for reference-catalogue and build-helper utilities used with qualified `ParseISPDocUtils.*` calls. |
| `docs/utils/` | Reusable documentation build helpers and reference-catalogue utilities. |
| `docs/workbook_helpers.jl` | `WorkbookDocs` module: real workbook access for the 2024 ISP and 2026 ISP inputs-and-assumptions sheet pages (title/note/table range reads, rendered as a row-truncated, horizontally scrollable data preview). Shared via `Main`, loaded once per render run. |
| `docs/src/generated/` | Committed Markdown and extracted PNG figures installed from registered Literate pages. |
| `docs/render_literate.jl` | Literate selection, profile resolution, data preflight, execution, and generated-output installation. |
| `docs/make.jl` | Target-specific source-link staging and Documenter site build. |

`WorkbookDocs` renders cached calculated workbook values in reader-facing table previews.
The Python workbook audits retain a formula view where source expressions matter: 2024 ISP parsing opens the workbook with `data_only=false`, while 2026 ISP parsing uses cached values and its discovery audit opens a separate `data_only=false` formula view.
Do not treat a formula expression and its cached calculated value as a cross-language mismatch.

### Edition structure

The site is written for the latest edition first.

- Home, Quickstart, and the "Understand ParseISP and ISP data" pages are edition-neutral and use the latest edition in examples.
- The latest edition's section follows them. Earlier editions sit under "Older editions", near the bottom of the navigation. When a new edition becomes the latest, its section takes the top place and the previous edition moves under "Older editions".
- Each edition after the first has one hand-written "New in <edition>" page, second in its section, that lists only what the edition adds, removes, or renames relative to the previous edition. It stays unchanged when a later edition arrives, and a later edition compares with its predecessor only. There is no page that compares more than two editions.
- No shared page presents two editions side by side: no edition columns and no paired tables or prose. Edition facts live on edition pages.
- Edition sections are symmetric. Each edition has the same overview sections, a preprocessing workflow, and a tutorial with the same title after the prefix for every tutorial subject that exists in that edition, so a new edition's section can start as a copy of the latest one.
- Paired tutorials share their `nav_order`: 10 Reading inputs workbook tables, 20 Reading schedules, 25 Joining schedules to static tables, 30 Capacity, unit count, and seasonal pmax, 40 Rooftop PV in the Generator tables, and 50 Building a problem table.

### Source-material page ownership

| Subject | Authoritative Literate source | Generated Markdown |
| --- | --- | --- |
| Coverage and ownership | `docs/literate/shared/source_material/coverage_and_ownership.jl` | `docs/src/generated/shared/source-material/coverage-and-ownership.md` |
| Scenarios and sensitivities | `docs/literate/shared/source_material/scenarios_and_sensitivities.jl` | `docs/src/generated/shared/source-material/scenarios-and-sensitivities.md` |
| Existing generation and storage | `docs/literate/shared/source_material/existing_generation_and_storage.jl` | `docs/src/generated/shared/source-material/existing-generation-and-storage.md` |
| Generator operation | `docs/literate/shared/source_material/generator_operation.jl` | `docs/src/generated/shared/source-material/generator-operation.md` |
| Generator reliability and retirement | `docs/literate/shared/source_material/generator_reliability_and_retirement.jl` | `docs/src/generated/shared/source-material/generator-reliability-and-retirement.md` |
| Generation and storage outlook | `docs/literate/shared/source_material/generation_and_storage_outlook.jl` | `docs/src/generated/shared/source-material/generation-and-storage-outlook.md` |
| Network and transmission | `docs/literate/shared/source_material/network_and_transmission.jl` | `docs/src/generated/shared/source-material/network-and-transmission.md` |
| Renewable energy zones | `docs/literate/shared/source_material/renewable_energy_zones.jl` | `docs/src/generated/shared/source-material/renewable-energy-zones.md` |
| Demand and distributed resources | `docs/literate/shared/source_material/demand_and_distributed_resources.jl` | `docs/src/generated/shared/source-material/demand-and-distributed-resources.md` |
| Demand-side participation | `docs/literate/shared/source_material/demand_side_participation.jl` | `docs/src/generated/shared/source-material/demand-side-participation.md` |
| Electric vehicles | `docs/literate/shared/source_material/electric_vehicles.jl` | `docs/src/generated/shared/source-material/electric-vehicles.md` |
| Hydro inflows and energy constraints | `docs/literate/shared/source_material/hydro_inflows_and_energy_constraints.jl` | `docs/src/generated/shared/source-material/hydro-inflows-and-energy-constraints.md` |

Each subject page explains the subject once, links the latest edition's worksheet pages, and says how ParseISP uses the subject. It reads no data, so its registry entry has `snapshot = false` and `data_requirements = []`. Edition-specific tables belong on each edition's worksheet and Source data pages.

Edition pages that read sources resolve the canonical `ParseISP.SourceSpec`, derive the path with `ParseISP.source_path`, and read through the corresponding ParseISP source reader where one exists, or through explicit `XLSX.jl` access otherwise.
`ParseISPDocUtils` receives already-read matrices or tables for documentation-specific preparation and presentation; it does not own workbook paths, worksheet names, cell ranges, or source-file discovery.

### One reader tutorial per cross-cutting contract, plus per-edition validation

A behavioural contract that applies identically across every static/schedule asset class (Generator, ESS, Line, DER, Demand, hydro) gets one `tutorial`-kind page, not one page per class. The tutorial teaches the contract through whichever asset class tells it most clearly with real data; a reader who follows it understands every other class without ten near-duplicate pages to maintain.

Confirming that the same contract actually holds for every other class is a separate concern from teaching it, and belongs in a `validation`-kind page instead, one per edition. A validation page is terse and assertion-driven: it walks each class's static and schedule tables against a real build and states pass/fail per class, without re-teaching the concept. It also distinguishes step-state schedules (installed count, capability trajectories, where "self-contained window" means seeding and carrying state) from dense time-series schedules (demand, VRE availability, hydro inflow, where the concept does not apply the same way); a dense series is recorded as such, not forced into a step-state frame it doesn't fit.

Both page kinds already exist in the registry (`kind = "tutorial"` / `"validation"`) and need no separate visibility mechanism: `status = "published"` for the reader-facing tutorial, and `status = "published"` or `"draft"` for a validation page depending on whether its evidence is meant for the public site or only for maintainers running local checks.

## Page registry

Each `[[page]]` entry in a TOML file listed by `docs/config/page-registry.toml` describes one executable Literate page.
The root registry lists its files explicitly, and each page declaration keeps all metadata fields explicit.
The loader validates the combined page list, including metadata, source and output paths, navigation positions, related pages, registered sources, and generated Markdown.
Navigation groups and page order follow page metadata, including `track`, `kind`, `data_layer`, `nav_order`, and `id`, not file-list order.

| Field | Meaning |
| --- | --- |
| `id` | Stable page identity, independent of filenames. |
| `title` | Reader-facing page title. |
| `kind` | `reference`, `tutorial`, `validation`, or `analysis`. |
| `track` | `shared`, `isp2024`, or `isp2026`. |
| `editions` | Edition scope declared by the page. `isp2024` requires `["2024"]`; `isp2026` requires `["2026"]`. |
| `data_layer` | `package-workflow`, `source-data`, `pisp-dataset`, or `cross-layer`. |
| `source` | Literate source path relative to `docs/`. |
| `output` | Generated Markdown path relative to `docs/src/`. |
| `status` | Publication and render selection state. |
| `nav_order` | Position within a track and kind. |
| `snapshot` | Whether the page describes a dated source or generated-data state. |
| `data_requirements` | Typed local files or directories required before page execution. |
| `related_reference_pages` | Static or generated pages defining the relevant package contract. |

Use relative paths in registry metadata; paths that escape their declared root are rejected.
The registry also rejects duplicate IDs, titles, outputs, and renderable `(track, kind, nav_order)` positions.

### Titles and navigation labels

- A Literate page's first heading equals its registry `title`, in sentence case.
- Shared pages use a plain topic title with no edition prefix.
- Edition pages start their title with `2024 ISP: ` or `2026 ISP: `. The prefix keeps titles unique across the site, and the navigation drops it inside the edition section.
- Workbook sheet pages use AEMO's sheet name exactly, and their `nav_order` follows the workbook's sheet order.
- A static page's label in `docs/utils/navigation.jl` equals the page's first heading.

### Status and selection

| Status | Navigation | Default render selection | Generated-output requirement |
| --- | --- | --- | --- |
| `published` | Included in the published navigation. | Included by `ParseISP_LITERATE_SET=published`, the default. | Required before `docs/make.jl` can build the site. |
| `draft` | Omitted from published navigation. | Included only by `ParseISP_LITERATE_SET=draft` or `all`. | Not required by `docs/make.jl`. |
| `archived` | Omitted. | Never renderable, including through an explicit page-ID selection. | Not required. |

`ParseISP_LITERATE_SET` accepts `published`, `draft`, or `all`; `eda-drafts` is also accepted as a draft alias.
`ParseISP_DOCS_TRACK` filters the selected status set by `shared`, `isp2024`, or `isp2026`.
`ParseISP_LITERATE_PAGES` selects explicit comma-separated page IDs, but it cannot be combined with a non-default set or with a track filter.

For example, render the current published 2024 ISP track with:

```sh
ParseISP_DOCS_TRACK=isp2024 julia --project=docs docs/render_literate.jl
```

Render one known page by its registry ID with:

```sh
ParseISP_LITERATE_PAGES=isp2024-historical-trace-years julia --project=docs docs/render_literate.jl
```

### Edition-parallel raw-source documentation

Each edition uses the same two executable page contracts:

- `isp<edition>-source-data` records the reports, files, selections, keys, fields, and units;
- `isp<edition>-source-files` checks that the downloaded sources hold every selected worksheet and folder, and lists the reference years of each trace family from the source manifest.

Render the pair after changing source definitions. For 2026 ISP:

```sh
ParseISP_LITERATE_PAGES=isp2026-source-data,isp2026-source-files \
    julia --project=docs docs/render_literate.jl
```

### Navigation placement by track

`isp2024` and `isp2026` pages are placed automatically, grouped by `kind` under their track's section.
`edition_navigation` in `docs/utils/navigation.jl` adds each edition's hand-written Overview, "New in <edition>", and Preprocessing workflow pages, and `registry_navigation` places the latest edition first and earlier editions under "Older editions".
Published `shared` pages in the `source-data` layer are placed automatically under "Understand ParseISP and ISP data" in registry order.
`docs/make.jl` fails if any published registry page is not reachable from the built navigation.

## Edition profiles and data preflight

`docs/utils/edition_profiles.jl`, loaded through `ParseISPDocUtils`, centralises local roots and schedule defaults used by documentation rendering.
Relative environment-variable values are resolved from the repository root.

| Edition | Environment variable | Default |
| --- | --- | --- |
| 2024 ISP | `ParseISP_DOCS_ISP2024_REPORT_ROOT` | `data/ISP24/pisp-reports` |
| 2024 ISP | `ParseISP_DOCS_ISP2024_DOWNLOAD_ROOT` | `data/ISP24/pisp-downloads` |
| 2024 ISP | `ParseISP_DOCS_ISP2024_OUTPUT_ROOT` | `data/ISP24/pisp-datasets` |
| 2024 ISP | `ParseISP_DOCS_ISP2024_REFTRACE_TAG` | `ref4006` |
| 2024 ISP | `ParseISP_DOCS_ISP2024_SCHEDULE_TAG` | `schedule-2030` |
| 2026 ISP | `ParseISP_DOCS_ISP2026_DOWNLOAD_ROOT` | `data/ISP26/pisp-downloads` |
| 2026 ISP | `ParseISP_DOCS_ISP2026_REPORT_ROOT` | `data/ISP26/pisp-reports` |
| 2026 ISP | `ParseISP_DOCS_ISP2026_OUTPUT_ROOT` | Unset unless explicitly configured. |
| 2026 ISP | `ParseISP_DOCS_ISP2026_REFTRACE_TAG` | Unset unless explicitly configured. |
| 2026 ISP | `ParseISP_DOCS_ISP2026_SCHEDULE_TAG` | Unset unless explicitly configured. |

A `data_requirements` item is an inline TOML table with `root`, `path`, and `type`; `download` and `output` requirements also need an `edition` that the page declares.
The allowed roots are `repo`, `report`, `download`, and `output`, while the allowed types are `file`, `directory`, and `path`.

```toml
data_requirements = [{ root = "download", edition = "2024", path = "2024-isp-inputs-and-assumptions-workbook.xlsx", type = "file" }]
```

Data-dependent shared pages declare edition-qualified report and download requirements. Their preflight is mandatory for a selected Literate render: provide the declared roots, render the selected page, and inspect the generated Markdown. An absent root is not skipped by selected-page rendering.

Before any Literate page runs, the renderer resolves each selected requirement through the relevant edition profile and checks its type.
The render plan prints selected page IDs, track and edition scope, resolved profiles, and resolved requirements.

## Validation commands

Run checks from the repository root.

| Lifecycle action | Command | Reads and writes | Local ISP data required? |
| --- | --- | --- | --- |
| Package tests | `julia --project=. -e 'using Pkg; Pkg.test()'` | Reads the package and root test environment; writes normal Julia caches and temporary test artefacts. | No for fixture-based checks; local source-root checks skip when configured material is absent. |
| Documentation check | `julia --project=docs docs/check.jl` | Checks source-link routing plus Literate page selection and data preflight without loading ParseISP or building the site. | No. |
| Literate render | `julia --project=docs docs/render_literate.jl` | Reads registered sources and their declared data requirements; writes committed generated Markdown and extracted PNG figures under `docs/src/generated/`. | Yes for selected data-dependent pages. |
| Local-link site build | `julia --project=docs docs/make.jl` | Reads maintained and committed generated Markdown; writes `docs/.documenter-source/` and `docs/build/`. | No. |
| Public-link site build | `ParseISP_DOCS_LINK_TARGET=public julia --project=docs docs/make.jl` | Reads source-link mappings and documentation sources; writes staged public-link pages and `docs/build/`. | No. |
| Render and local build | `julia --project=docs docs/build_all.jl` | Runs the registered Literate render followed by the local-link site build. | Yes for data-dependent published pages. |

Package tests and the lightweight documentation check are normal contributor checks.
A complete Literate render and both link-target builds are publication checks because they validate committed generated sources and the rendered reader experience.

## Rendering and site builds

Regenerate all published Literate pages before a complete local site build:

```sh
julia --project=docs docs/render_literate.jl
```

When this selection is exactly the published registry set, rendering uses a staging tree and replaces `docs/src/generated/` only after every page succeeds and the registry validates the results.
During rendering, `tutorial` pages keep their Julia code blocks expanded on the page, while `reference`, `validation`, and `analysis` pages wrap Julia blocks in `<details class="source-code"><summary>Show source code</summary>` so figures and tables lead while the code stays inspectable.
For selected-page renders, inspect the generated Markdown and figures before building the site.

Build the site from the maintained Markdown and generated outputs with local source links:

```sh
julia --project=docs docs/make.jl
```

Run rendering followed by the site build in one command sequence with:

```sh
julia --project=docs docs/build_all.jl
```

`docs/make.jl` never executes Literate pages.
It requires every published registry output to exist, stages `docs/src/` under `docs/.documenter-source/`, and builds the site under `docs/build/`.
It does not resolve or evaluate `data_requirements`; it builds from committed
generated Markdown and therefore does not require local source roots.

## Source links and validation

Maintained Markdown keeps repository-local links to registered source PDFs.
`docs/config/source-links.toml` maps those local paths to official publisher URLs for public builds, while `docs/make.jl` stages a target-specific copy rather than rewriting `docs/src/`.

Build the public-link variant with:

```sh
ParseISP_DOCS_LINK_TARGET=public julia --project=docs docs/make.jl
```

## Adding or changing a registry-managed page

### Literate page structure

Use two complementary structures for executable documentation:

1. **Setup block** — keep dependencies, edition-profile source selection, path configuration, and reusable helper definitions reader-visible near the start of the page. Add only a trailing `nothing #hide` to suppress the setup block's meaningless return value; do not hide the setup itself.
2. **Section-local executable narrative** — keep each section's source selection, transformation, and rendered evidence together under that section's heading. Do not compute every table in one early hidden block for later headings to reference.

`docs/literate/isp2024/validation/temperature_data_coverage.jl` is the local reference pattern.

1. Choose the page's reader purpose, track, edition scope, and data layer.
2. Add or update the Literate source and its registry entry together. Published `shared` source-data pages, `isp2024`, and `isp2026` pages are placed automatically by their registry metadata.
3. Declare every direct local input through typed `data_requirements` instead of embedding untracked path assumptions in the renderer.
4. Use the edition profile for source or output roots in edition-specific Literate pages.
5. Render the affected page, inspect its Markdown and figures, then run the appropriate site and source-link checks.
6. Update related reference pages whenever a source, output, mapping, or support boundary changes.

Executable validation and analysis pages should keep reader-facing evidence and interpretation with the code that computes them.
Keep executable page work in the registered source under `docs/literate/` or in a shared helper under `docs/`; do not route a page through a repository-external script.

### Tables

During rendering, `docs/render_literate.jl` routes bare `AbstractDataFrame` cell outputs through `ParseISPDocUtils.markdown_table`, so standalone tutorial and study scripts can end a cell with a plain `DataFrame` and still publish Markdown pipe tables.
`ParseISPDocUtils.markdown_table` keeps intraword underscores bare (such as `id_bus_from`) so committed Markdown stays readable and matches GitHub Flavored Markdown; `docs/utils/source_links.jl` escapes intraword underscores in table rows when `docs/make.jl` stages Markdown for Documenter, preventing Julia's `Markdown` parser from italicising `_bus_`.
Tokens with non-intraword underscores (leading, trailing, or punctuation-adjacent such as `WIND_*`) are wrapped in a code span so neither GitHub nor Documenter treats them as emphasis.
Code spans, links, and autolinks in a cell stay as written, and a bare URL becomes an autolink.
Use `column_labels` for a reader-facing header in place of a column name.
Use `ParseISPDocUtils.markdown_code_table` or `ParseISPDocUtils.code_cell(parts...)` when a cell should explicitly render as code.
`julia --project=docs docs/check.jl` verifies the staging underscore escaper and fails when a committed generated table row contains `\_` or an unnormalised non-intraword underscore.

### Capability and coverage claims

`src/` changes daily. Do not enumerate specific supported or not-yet-supported features, table names, or schedule series in reader-facing prose. A closed list goes stale on the next unrelated commit, in either direction: an "only supports X" claim breaks the moment Y is added, and a "does not yet support Y" claim breaks the moment someone adds it. Describe behaviour at the level of the entry point instead. Name the function to call and the kind of output it produces, and point to that function's own docstring or the real schema definition for the current, authoritative list rather than duplicating it in Markdown.

## Implementation locations

| Concern | Source location |
| --- | --- |
| 2024 ISP source download targets | `src/scrappers/ParseISP-scrapper-2024files.jl` |
| 2024 ISP trace configuration | `src/scrappers/ParseISP-scrapper-traces.jl` |
| 2026 ISP source-asset download targets | `src/scrappers/ParseISP-scrapper-2026files.jl` |
| 2026 ISP report-download targets | `src/scrappers/ParseISP-scrapper-2026reports.jl` |
| Static and schedule schemas | `src/datamodel/` |
| Exported filename mapping | `src/utils/writing/ParseISPutils-writing.jl` |
| 2024 ISP scenario, bus, area, and weather-year mappings | [`src/parameters/general2024ISP.jl`](https://github.com/ARPST-UniMelb/ParseISP.jl/blob/main/src/parameters/general2024ISP.jl) |
| ISP parser include aggregator | [`src/ParseISPparsers.jl`](https://github.com/ARPST-UniMelb/ParseISP.jl/blob/main/src/ParseISPparsers.jl) |
| 2024 ISP domain readers and transformations | `src/parsers/ParseISP-2024{network,generation,storage,traces,demand,hydro,ev}.jl` |
| 2024 ISP source specifications | `src/source_specs/ParseISP-2024*.jl` |

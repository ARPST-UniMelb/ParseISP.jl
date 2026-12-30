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

The root environment contains ParseISP and its runtime dependencies, and `test/Project.toml` lists the packages that the tests use.
`docs/Project.toml` is a separate environment for Documenter, Literate, plotting, workbook inspection, and documentation tests.
Its committed source override resolves ParseISP from the same checkout:

```toml
[sources]
ParseISP = {path = ".."}
```

`docs/make.jl` always activates and instantiates the `docs/` environment.
The other documentation scripts use the project that Julia starts with, so `--project=<environment>` can select another environment that has the documentation dependencies.
`build_all.jl` and `render_changed.jl` start the next script with the same project.

The repository does not commit `Manifest.toml` files.
Instantiate each environment from its `Project.toml`, and change dependency constraints only when dependencies are intentionally updated.
After pulling commits that change dependencies in `Project.toml`, re-resolve an existing checkout with `julia --project=docs -e 'using Pkg; Pkg.resolve()'` (and the same for `--project=.`).
The documentation check, `docs/check.jl`, needs no ISP data.
Literate pages that read AEMO's files or ParseISP's datasets need them in the [data folders](#data-folders-and-preflight) described below.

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

`render_changed.jl` finds the `docs/literate/**/*.jl` files that differ from `HEAD` (staged, unstaged, or untracked) and renders only their pages, through `ParseISP_LITERATE_PAGES`.
It lists other changed documentation `.jl` files, such as the shared files under `docs/utils/`, but does not render the pages that use them.
Run the full `docs/render_literate.jl` before committing regenerated Markdown, because only a full render checks that the set of pages is complete and replaces all pages together.

## Prepare local data for complete regeneration

Regenerating every published Literate page needs AEMO's extracted files and the ParseISP datasets of both ISP editions, and the links of a local site open the downloaded report PDFs.
The REZ weather-grid and subregional network pages draw their country basemap with NaturalEarth.jl.
The first render downloads the 1:50m data to the package cache, and later renders use the cache.
A site build from the committed figures does not need the basemap.
A build downloads only the archives that it needs and unpacks only the files that its tables use, and `remove_trace_formats = [:zip, :csv]` then deletes the archives.
Some pages also read other components of AEMO's regional demand traces, and the solar and wind traces of every reference year.
The Source files pages also need the folders of the PLEXOS models and the sensitivity workbooks.
The recipe therefore unpacks the complete archives first, and the builds use the unpacked files.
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
ParseISP.download_reports(ISP24();
    outdir = reports_2024,
    overwrite = false,
)

ParseISP.download_reports(ISP26();
    outdir = reports_2026,
    overwrite = false,
)

# AEMO's complete archives. The builds below unpack only the files that their tables use.
for (edition, manifest, data_root) in (
    (ISP24(), ParseISP.ISP24_SOURCE_MANIFEST, downloads_2024),
    (ISP26(), ParseISP.ISP26_SOURCE_MANIFEST, downloads_2026),
)
    ParseISP.download_assets(edition; outdir = data_root, overwrite = false)
    ParseISP.ISPdatabuilder.extract_downloads(;
        data_root,
        manifest,
        download_from_AEMO   = true,
        remove_trace_formats = [:zip, :csv],
    )
end

poe = [10, 50]
target_years = [2030, 2035, 2040, 2041, 2042, 2045]
ParseISP.build_datasets(ISP24();
    downloadpath          = downloads_2024,
    poe                   = poe,
    reftrace              = [2017, 4006],
    years                 = target_years,
    output_root           = datasets_2024,
    write_csv             = false,
    write_arrow           = true,
    scenarios             = [1, 2, 3],
    overwrite             = false,
    remove_trace_formats  = [:zip, :csv],
    save_auxiliary_csv    = true,
)

poe = [10, 50, 90]  # build_datasets(ISP26()) supports POE 90
ParseISP.build_datasets(ISP26();
    downloadpath          = downloads_2026,
    poe                   = poe,
    reftrace              = [2017, 5000],
    years                 = target_years,
    output_root           = datasets_2026,
    write_csv             = false,
    write_arrow           = true,
    scenarios             = [1,2,3],
    overwrite             = false,
    remove_trace_formats  = [:zip, :csv],
    save_auxiliary_csv    = true,
)

# REZ-resolution dataset for Step Change, POE 10, and reference year 2017.
ParseISP.build_datasets(ISP26();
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
    remove_trace_formats  = [:zip, :csv],
)

# Dataset with the 2024 ISP hydro climate factor, for POE 10 and reference year 2017.
ParseISP.build_datasets(ISP26();
    downloadpath                = downloads_2026,
    poe                         = [10],
    reftrace                    = [2017],
    years                       = [2030, 2045],
    output_root                 = joinpath(repo, "data", "ISP26", "pisp-datasets-hydro"),
    write_csv                   = false,
    write_arrow                 = true,
    scenarios                   = [1, 2, 3],
    climate_factor_hydro_inflow = true,
    overwrite                   = false,
    remove_trace_formats        = [:zip, :csv],
)
```

Each build writes its static tables to its `output_root`, such as `data/ISP24/pisp-datasets/`, and the schedules of each year to `ODP/ref<reftrace>/schedule-<year>` below it.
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
| `docs/src/concepts.md` | How the tables, assets, scenarios, and traces of a dataset fit together, described for the latest edition. |
| `docs/src/assumptions.md` | Limits on what a study can conclude from the tables, described for the latest edition. |
| `docs/src/api.md` | Public functions and options to download AEMO's files, build datasets, and read tables, for both editions. |
| `docs/literate/shared/source_material/` | Pages about AEMO's source material, organised by subject. |
| `docs/literate/isp2026/` and `docs/literate/isp2024/` | Executable reference, tutorial, validation, and analysis sources of each edition. |
| `docs/config/source-material-coverage.toml` | List of the source reads, parameter files, and mapping families of the 2024 ISP, each with the page that documents it. |
| `docs/config/page-registry.toml` | Explicit list of page registry files under `docs/config/pages/`. |
| `docs/config/pages/` | Explicit page declarations grouped by track and workbook. |
| `docs/config/source-links.toml` | Local-to-public source-link registry used by the Documenter staging step. |
| `docs/utils/ParseISPDocUtils.jl` | Module facade for reference-catalogue and build-helper utilities used with qualified `ParseISPDocUtils.*` calls. |
| `docs/utils/` | Reusable documentation build helpers and reference-catalogue utilities. |
| `docs/workbook_helpers.jl` | `WorkbookDocs` module: real workbook access for the 2024 ISP and 2026 ISP inputs-and-assumptions sheet pages (title/note/table range reads, rendered as a row-truncated, horizontally scrollable data preview). Shared via `Main`, loaded once per render run. |
| `docs/src/generated/` | Committed Markdown and extracted PNG figures installed from registered Literate pages. |
| `docs/render_literate.jl` | Literate selection, data preflight, execution, and generated-output installation. |
| `docs/make.jl` | Target-specific source-link staging and Documenter site build. |

`WorkbookDocs` renders cached calculated workbook values in reader-facing table previews.
The Python workbook audits retain a formula view where source expressions matter: 2024 ISP parsing opens the workbook with `data_only=false`, while 2026 ISP parsing uses cached values and its discovery audit opens a separate `data_only=false` formula view.
A formula in a Python audit and its calculated value on a Julia page are therefore not a mismatch.

### Edition structure

The site is written for the latest edition first.

- Home, Quickstart, and the "Understand ParseISP and ISP data" pages describe the latest edition, and link to an earlier edition's pages for its differences.
- The latest edition's section follows them. Earlier editions are under "Older editions", near the bottom of the navigation. When a new edition becomes the latest, its section takes the top place and the previous edition moves under "Older editions".
- Each edition after the first has one hand-written "New in <edition>" page, second in its section, that lists only what the edition adds, removes, or renames relative to the previous edition. It stays unchanged when a later edition arrives, and a later edition compares with its predecessor only. There is no page that compares more than two editions.
- No shared page presents two editions side by side: no edition columns and no paired tables or prose. Facts that are only about an earlier edition belong on the pages of that edition.
- Edition sections are symmetric, so a new edition's section can start as a copy of the latest one. Each edition has the same overview sections, a preprocessing workflow, and a tutorial for every tutorial subject that exists in that edition. Tutorials about the same subject have the same title after the prefix.
- Paired tutorials share their `nav_order`: 10 Reading inputs workbook tables, 20 Reading schedules, 25 Joining schedules to static tables, 30 Capacity, unit count, and seasonal pmax, 35 Operating cost from generated and sent-out energy, 40 Rooftop PV in the Generator tables, and 50 Building a problem table.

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

Each page except Coverage and ownership explains its subject once, links to the latest edition's worksheet pages, and says how ParseISP uses the subject.
It reads no data, so its registry entry has `snapshot = false` and `data_requirements = []`.
Edition-specific tables belong on each edition's worksheet and Source data pages.

Edition pages that read sources resolve the canonical `ParseISP.SourceSpec`, derive the path with `ParseISP.source_path`, and read through the corresponding ParseISP source reader where one exists, or through explicit `XLSX.jl` access otherwise.
`ParseISPDocUtils` receives already-read matrices or tables for documentation-specific preparation and presentation; it does not own workbook paths, worksheet names, cell ranges, or source-file discovery.

### One tutorial for each rule that all tables share

A rule that works the same way in the static tables and schedules of every kind of asset (Generator, ESS, Line, DER, Demand, and hydro) gets one `tutorial` page, not one page for each kind.
The tutorial explains the rule with the kind of asset that shows it most clearly in real data, and a reader can then apply it to the others.
This avoids ten pages that say almost the same.

A check that the other kinds of asset follow the rule belongs in the package tests under `test/`, not on a page.

### Paired studies and validation pages

An `analysis` page answers a question that a reader has about the data, and its opening gives the answer. A `validation` page compares ParseISP's output or its source files with what they should contain, and its opening says what it compares.
Each 2024 ISP page of these kinds has a 2026 ISP page with the same title after the prefix, and the two pages have the same sections where AEMO publishes the data for both editions. The 2026 ISP section can have more studies.
A table of values that a worksheet page already shows is not a study. Put a useful fact about such a table on the worksheet page.

## Page registry

`docs/config/page-registry.toml` lists the registry files, and each `[[page]]` entry in them describes one executable Literate page.
An entry may leave out `data_requirements`, `related_reference_pages`, `workbook_id`, and `consumption`.
Give the other fields for every page.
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
| `data_requirements` | Local files or folders that the page needs, each with its type. |
| `related_reference_pages` | Pages that explain the tables or sources that the page uses. |
| `workbook_id` | Workbook of a worksheet page. The navigation groups the pages of a workbook. |
| `consumption` | Where ParseISP uses the worksheet: `static`, `schedule`, `static+schedule`, or `out-of-flow` for a worksheet that no table uses. |

Use relative paths in registry metadata; paths that escape their declared root are rejected.
The registry also rejects duplicate IDs, titles, outputs, and renderable `(track, kind, nav_order)` positions.
The titles of worksheet pages need to be unique only within their workbook and track.

### Titles and navigation labels

- A Literate page's first heading equals its registry `title`, in sentence case, except on worksheet pages and on the overview page of each workbook, whose `title` is `Overview`.
- Shared pages use a plain topic title with no edition prefix.
- Edition pages start their title with `2024 ISP: ` or `2026 ISP: `. The prefix keeps titles unique across the site, and the navigation drops it inside the edition section.
- The `title` of a worksheet page is AEMO's sheet name exactly, and only its heading has the edition prefix. Its `nav_order` follows the workbook's sheet order.
- A static page's label in `docs/utils/navigation.jl` equals the page's first heading, without the edition when the page is inside an edition section. `Home` and the `Overview` of each edition are the exceptions.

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
ParseISP_LITERATE_PAGES=isp2026-solar-and-wind-by-reference-year julia --project=docs docs/render_literate.jl
```

### Edition-parallel raw-source documentation

Each edition has the same two pages about AEMO's files:

- `isp<edition>-source-data` lists the reports, files, selections, keys, fields, and units.
- `isp<edition>-source-files` checks that the downloaded files contain every selected worksheet and folder, and lists the reference years of each trace family from the source manifest.

Render both pages after changing source definitions. For the 2026 ISP:

```sh
ParseISP_LITERATE_PAGES=isp2026-source-data,isp2026-source-files \
    julia --project=docs docs/render_literate.jl
```

### Navigation placement by track

`isp2024` and `isp2026` pages are placed automatically, grouped by `kind` under their track's section.
`edition_navigation` in `docs/utils/navigation.jl` adds each edition's hand-written Overview, "New in <edition>", and Preprocessing workflow pages, and `registry_navigation` places the latest edition first and earlier editions under "Older editions".
Published `shared` pages are placed automatically under "Understand ParseISP and ISP data" in the order of `nav_order`: the `source-data` layer under "ISP source data", and the `pisp-dataset` layer under "ParseISP datasets".
`docs/make.jl` fails if any published registry page is not reachable from the built navigation.

## Data folders and preflight

`docs/utils/edition_profiles.jl` sets the data folders for each edition, relative to the repository root:

| Root | 2024 ISP | 2026 ISP |
| --- | --- | --- |
| `report` | `data/ISP24/pisp-reports` | `data/ISP26/pisp-reports` |
| `download` | `data/ISP24/pisp-downloads` | `data/ISP26/pisp-downloads` |
| `output` | `data/ISP24/pisp-datasets` | `data/ISP26/pisp-datasets` |

A `data_requirements` item is an inline TOML table with `root`, `path`, and `type`.
`report`, `download`, and `output` requirements also need an `edition` that the page declares.
The allowed roots are `repo`, `report`, `download`, and `output`, while the allowed types are `file`, `directory`, and `path`.

```toml
data_requirements = [{ root = "download", edition = "2024", path = "2024-isp-inputs-and-assumptions-workbook.xlsx", type = "file" }]
```

Before any Literate page runs, the renderer checks that every file and folder that the selected pages declare exists and has the declared type.
The render stops when one is missing, also for a single selected page, so provide the declared files first and inspect the generated Markdown afterwards.
The render plan prints the selected page IDs, their track and editions, the data folders, and the path of each requirement.

## Validation commands

Run checks from the repository root.

| Lifecycle action | Command | Reads and writes | Local ISP data required? |
| --- | --- | --- | --- |
| Package tests | `julia --project=. -e 'using Pkg; Pkg.test()'` | Reads the package and `test/Project.toml`; writes normal Julia caches and temporary test artefacts. | No for fixture-based checks; local source-root checks skip when configured material is absent. |
| Documentation check | `julia --project=docs docs/check.jl` | Checks the table rows of the generated pages, the trace inventory of the source manifests, and the code for source links, page selection, data preflight, and the page registry, without building the site. | No. |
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
It builds from the committed generated Markdown and does not look for the files in `data_requirements`, so it needs no local ISP data.

## Source links and validation

Maintained Markdown keeps repository-local links to registered source PDFs.
`docs/config/source-links.toml` maps those local paths to official publisher URLs for public builds, while `docs/make.jl` stages a target-specific copy rather than rewriting `docs/src/`.

Build the public-link variant with:

```sh
ParseISP_DOCS_LINK_TARGET=public julia --project=docs docs/make.jl
```

## Adding or changing a registry-managed page

### Literate page structure

The code of a page has two parts:

1. **The setup block**, near the start of the page, loads the packages, selects the sources and paths, and defines the helpers. Keep it visible to the reader, and hide only its last line, `nothing #hide`, which stops the block from printing a meaningless value.
2. **The code of each section** selects, transforms, and shows the data of that section under its own heading. Do not compute every table in one hidden block at the start, because the reader then cannot see where a table comes from.

`docs/literate/isp2026/reference/demand_components.jl` is an example of both.

To add or change a page:

1. Choose the page's reader purpose, track, edition scope, and data layer.
2. Add or update the Literate source and its registry entry together. Published pages are placed automatically by their registry metadata.
3. Declare every local file or folder that the page reads in `data_requirements`, instead of assuming its path in the renderer.
4. Build source and output paths from `working_directory`, as the other pages do.
5. Render the affected page, inspect its Markdown and figures, then run the appropriate site and source-link checks.
6. Update related reference pages whenever a source, output, mapping, or support boundary changes.

On validation and analysis pages, keep each result and its interpretation together with the code that computes it.
Keep the code of a page in its registered source under `docs/literate/` or in a shared helper under `docs/`, and not in a script outside the repository.

### Tables

During rendering, `docs/render_literate.jl` routes bare `AbstractDataFrame` cell outputs through `ParseISPDocUtils.markdown_table`, so standalone tutorial and study scripts can end a cell with a plain `DataFrame` and still publish Markdown pipe tables.
`ParseISPDocUtils.markdown_table` does not escape underscores inside a word, such as `id_bus_from`, so the committed Markdown stays readable and matches GitHub Flavored Markdown.
When `docs/make.jl` stages the Markdown for Documenter, `docs/utils/source_links.jl` escapes these underscores in table rows, because Julia's `Markdown` parser would otherwise show `_bus_` in italics.
Tokens with non-intraword underscores (leading, trailing, or punctuation-adjacent such as `WIND_*`) are wrapped in a code span so neither GitHub nor Documenter treats them as emphasis.
Code spans, links, and autolinks in a cell stay as written, and a bare URL becomes an autolink.
Use `column_labels` for a reader-facing header in place of a column name.
Use `ParseISPDocUtils.markdown_code_table` or `ParseISPDocUtils.code_cell(parts...)` when a cell should explicitly render as code.
`julia --project=docs docs/check.jl` verifies the staging underscore escaper and fails when a committed generated table row contains `\_` or an unnormalised non-intraword underscore.

### Capability and coverage claims

Do not list the features, tables, or schedules that ParseISP supports, or does not support yet, in reader-facing text.
A change in `src/` can make such a list wrong without anyone noticing: both "only supports X" and "does not yet support Y" become false when someone adds Y.
Instead, name the function to call and the kind of output it gives, and link to the function's docstring or the schema definition, which have the current list.

The only exception is a warning box that a maintainer asks for, titled `… not yet supported`. It says what ParseISP gives now, what goes wrong in a study, and where AEMO gives the value. The change that adds the data also deletes the box, so search the docs for `not yet supported` when you add an output.

## Implementation locations

| Concern | Source location |
| --- | --- |
| Download targets of AEMO's files | `src/scrappers/ParseISP-scrapper-2024files.jl` and `src/scrappers/ParseISP-scrapper-2026files.jl` |
| Download targets of AEMO's reports | `src/scrappers/ParseISP-scrapper-2024reports.jl` and `src/scrappers/ParseISP-scrapper-2026reports.jl` |
| Download pages of the traces, for both editions | `src/scrappers/ParseISP-scrapper-traces.jl` |
| Static and schedule schemas | `src/datamodel/` |
| Exported filename mapping | `src/utils/writing/ParseISPutils-writing.jl` |
| Area IDs and names of both editions, and 2024 ISP buses and scenarios | [`src/parameters/general2024ISP.jl`](https://github.com/ARPST-UniMelb/ParseISP.jl/blob/main/src/parameters/general2024ISP.jl) |
| 2026 ISP buses | `ISP26_BUS_CONVENTION` in `src/parsers/ParseISP-2026network.jl` |
| 2026 ISP scenarios | `src/parameters/scenarios2026ISP.jl` |
| Historical years in RefYear4006 and RefYear5000 | `src/parameters/reftrace2024ISP.jl` and `src/parameters/reftrace2026ISP.jl` |
| List of the parser files, in load order | [`src/ParseISPparsers.jl`](https://github.com/ARPST-UniMelb/ParseISP.jl/blob/main/src/ParseISPparsers.jl) |
| Readers and transformations | `src/parsers/ParseISP-2024*.jl` and `src/parsers/ParseISP-2026*.jl` |
| Table builders of both editions | `src/parsers/ParseISP-output-*.jl` |
| Source specifications | `src/source_specs/ParseISP-2024*.jl` and `src/source_specs/ParseISP-2026*.jl`, with the worksheets in `src/source_specs/isp2024/` and `src/source_specs/isp2026/` |

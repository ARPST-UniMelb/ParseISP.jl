const _ISP24_SNOWY_MONTHS =
    (:Jul, :Aug, :Sep, :Oct, :Nov, :Dec, :Jan, :Feb, :Mar, :Apr, :May, :Jun)

# NOTE: the 2024 IASR `Hydro Scheme Inflows` Snowy block (Blowering, Eucumbene, and Guthega)
# holds FYE 2011 to 2022 and `Dry`, and no FYE 2023 row. The 2022-23 hydrological year is read
# from AEMO's 2024 PLEXOS model instead (`plexos_2023`): the `Natural Inflow` of `Murray
# Pondage` and `Tumut Pondage` at their `Efficiency Incr`, used as is.
"""Return the 2024 ISP Snowy block's monthly GWh, July to June, by `Reference Year (FYE)` label."""
function read_isp2024_snowy_block(workbook::XlsxWorkbook)
    data = ParseISP.read_xlsx_with_header(workbook, ISP24_HYDRO_SCHEME_INFLOWS_SOURCE)
    return Dict(
        string(row[Symbol("Reference Year (FYE)")]) =>
            Float64[row[month_name] for month_name in _ISP24_SNOWY_MONTHS] for
        row in eachrow(data)
    )
end

"""Return `1 + factor` from the 2024 ISP `Hydro Climate Factor` sheet by financial-year start,
for each sheet area and scenario ID."""
function read_isp2024_hydro_climate_scalars(workbook::ISP2024InputsWorkbook)
    scenario_ids = Dict(name => id for (id, name) in ISP24_SCENARIO_NAME_BY_ID)
    scalars = Dict{Tuple{String,Int},Dict{Int,Float64}}()
    for spec in ISP24_HYDRO_CLIMATE_FACTOR_SOURCES
        # Row 1 holds the area, `RCP`, and the financial years.
        cells = read_xlsx_cells(workbook, spec)
        years =
            [Dates.year(financial_year_bounds(label).start) for label in cells[1, 3:end]]
        for row in eachrow(cells[2:end, :])
            scalars[(cells[1, 1], scenario_ids[row[1]])] =
                Dict(years .=> 1 .+ Float64.(row[3:end]))
        end
    end
    return scalars
end

"""Read the climate scalars from the 2024 workbook in the download folder `root`."""
read_isp2024_hydro_climate_scalars(root::AbstractString) =
    read_isp2024_hydro_climate_scalars(
        ISP2024InputsWorkbook(
            read_xlsx_sources(
                source_path(root, first(ISP24_HYDRO_CLIMATE_FACTOR_SOURCES)),
                collect(ISP24_HYDRO_CLIMATE_FACTOR_SOURCES),
            ),
        ),
    )

# NOTE: each Snowy `Natural Inflow` row is effective from 1 July Y (`t_date_from`, no
# `t_date_to`) and tagged with one month timeslice, `M1` (January) to `M12` (December), so it
# holds that month of the year from 1 July Y. The rows run from 1 July 2023 to 1 July 2051,
# so FY2023-24 to FY2051-52, and the three scenario files differ by up to 1.75%.
"""Read the Snowy storages' `Natural Inflow` from one 2024 ISP PLEXOS model as one row per
storage and month at the 1st, in m³/s, with each value's PLEXOS `data_id`."""
function _isp2024_read_snowy_natural_inflow(path::AbstractString)
    storages = keys(ParseISP.HYDRO2024_SNOWY_EFFICIENCY_MW_PER_M3S)
    # Class 8 is Storage in the 2024 ISP model.
    objects, records = _isp_read_model_properties(
        path,
        ("Natural Inflow",);
        class_ids = ("8",),
        object_label = "Snowy storages",
        include_data_id = true,
        include_tag = true,
    ) do fields
        name = get(fields, "name", "")
        name in storages ? parse(Int, fields["object_id"]) => name : nothing
    end
    names = Dict{Int,String}()
    _isp_each_plexos_record(path, Set(["t_object"])) do _, fields
        names[parse(Int, fields["object_id"])] = get(fields, "name", "")
    end
    rows = DataFrame(
        storage = String[],
        date = DateTime[],
        inflow_m3s = Float64[],
        data_id = Int[],
    )
    for ((object, _), object_records) in records, record in object_records
        storage = objects[object]
        tag_names = record.tag === nothing ? String[] : [names[record.tag]]
        matched =
            length(tag_names) == 1 ? match(r"^M(1[0-2]|[1-9])$", only(tag_names)) : nothing
        matched === nothing && throw(
            ArgumentError(
                "PLEXOS storage $(storage) has a `Natural Inflow` value tagged $(tag_names); " *
                "expected one month timeslice M1 to M12.",
            ),
        )
        from = record.date_from
        (
            from !== nothing &&
            record.date_to === nothing &&
            (month(from), day(from)) == (7, 1)
        ) || throw(
            ArgumentError(
                "PLEXOS storage $(storage) has a `Natural Inflow` value not effective " *
                "from 1 July.",
            ),
        )
        calendar_month = parse(Int, matched.captures[1])
        calendar_year = calendar_month >= 7 ? year(from) : year(from) + 1
        push!(
            rows,
            (
                storage,
                DateTime(calendar_year, calendar_month, 1),
                record.value,
                record.data_id,
            ),
        )
    end
    sort!(rows, [:storage, :date])
    allunique(zip(rows.storage, rows.date)) ||
        throw(ArgumentError("ISP PLEXOS model XML $(path) repeats a Snowy storage month."))
    return rows
end

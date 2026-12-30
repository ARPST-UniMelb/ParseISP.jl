function _build_isp2024_ess_commissioning_events(
    bess_rows,
    bess_capacity,
    pumped_storage_rows,
    pumped_storage,
)
    # Each unit commissions on the first day of its commissioning month in every scenario.
    ess_events = _empty_identity_events()
    function commission!(row, date)
        for scenario in keys(ParseISP.ISP24_SCENARIO_NAME_BY_ID)
            push!(
                ess_events,
                _identity_event(
                    row.id_ess,
                    row.name,
                    scenario,
                    DateTime(year(date), month(date), 1),
                    1,
                    :commissioning,
                ),
            )
        end
    end
    for (row, source) in zip(eachrow(bess_rows), eachrow(bess_capacity))
        source[Symbol("Project status")] == "Existing" ||
            commission!(row, source[Symbol("Indicative commissioning date")])
    end
    for (row, source) in zip(eachrow(pumped_storage_rows), eachrow(pumped_storage))
        row.name == "Cethana" && continue
        date = source[Symbol("Commissioning date")]
        date >= DateTime(2024, 1, 1) && commission!(row, date)
    end
    return ess_events
end

function _isp2024_additional_bess_inputs(
    root,
    inputs_workbook,
    storage_sources,
    seasonal,
    buses;
    scenarios,
    output_order_start,
)
    capacity = read_xlsx_with_header(
        inputs_workbook,
        source_spec(:maximum_capacity_additional, 2024),
    )
    mapping = _isp2024_summary_mapping_table(inputs_workbook, "B372:AB387")
    rows = build_isp2024_additional_bess_rows(
        capacity,
        mapping,
        storage_sources.bess_properties,
        storage_sources.new_reliability,
        seasonal,
        buses;
        output_order_start,
    )
    models = _isp2024_named_storage_models(root)
    events = build_isp2024_additional_bess_events(rows, capacity, models, scenarios)
    return (; rows, events)
end

function build_isp2024_additional_bess_events(rows, capacity, models, scenarios)
    events = _empty_identity_events()
    for row in eachrow(rows)
        name = String(row.name)
        key = String(row.asset_key)
        source = only(filter(:Project => ==(name), capacity))
        commissioning = DateTime(source[Symbol("Indicative commissioning date")])
        units = models[key].properties["Units"]
        retirement = minimum(
            DateTime(r.date_from) for r in units if r.value == 0 &&
                r.date_from !== nothing &&
                DateTime(r.date_from) > commissioning
        )
        # NOTE: IASR gives commissioning dates and closure years; fixed PLEXOS Units supply exact retirement dates.
        for scenario in scenarios
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    key,
                    Int(scenario),
                    commissioning,
                    1,
                    :commissioning,
                ),
            )
            push!(
                events,
                _identity_event(
                    nrow(events) + 1,
                    key,
                    Int(scenario),
                    retirement,
                    0,
                    :retirement,
                ),
            )
        end
    end
    return events
end

function _isp2024_ess_seasonal_members(ess, seasonal; source_stations = String[])
    members =
        DataFrame(asset_key = String[], member_asset_key = String[], region = String[])
    for owner in eachrow(ess)
        source = unique(
            select(
                filter(:station => ==(String(owner.name)), seasonal),
                :asset_key,
                :region,
            ),
        )
        for row in eachrow(source)
            push!(
                members,
                (String(owner.asset_key), String(row.asset_key), String(row.region)),
            )
        end
    end
    expected = Set(
        String(row.asset_key) for row in eachrow(seasonal) if row.source_section ==
        :seasonal_ratings_existing_committed_and_anticipated_batteries ||
            String(row.station) in source_stations
    )
    missing_members = setdiff(expected, Set(members.member_asset_key))
    isempty(missing_members) || throw(
        ArgumentError(
            "2024 rated ESS members have no output owner: $(sort!(collect(missing_members))).",
        ),
    )
    return members
end

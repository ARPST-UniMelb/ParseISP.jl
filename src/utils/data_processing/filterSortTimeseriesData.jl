"""
    filterSortTimeseriesData(timeseries_data, units, start_dt, end_dt, static_data, static_data_column, scenario, filter_by, filter_values)

Expand sparse step changes onto `start_dt:units.T(units.L):end_dt`, filtered by `scenario` and optional `filter_by` identifiers.
Seed each identifier from its latest event at/before `start_dt`, otherwise `static_data`/`static_data_column`; apply matching in-range events and forward-fill.
Reject in-range timestamps off the requested grid. Return a wide `DataFrame` with `date` and one column per selected identifier.

# Example
```julia
fwcap_hourly = filterSortTimeseriesData(
    line_fwcap_sched,
    (T = Hour, L = 1),
    DateTime(2030, 1, 1),
    DateTime(2030, 12, 31, 23),
    line,
    "fwcap",
    2,
    "id_lin",
    [line_id],
)
```
"""
function filterSortTimeseriesData(
    timeseries_data,
    units::NamedTuple,
    start_dt::DateTime,
    end_dt::DateTime,
    static_data::DataFrame = DataFrame(),
    static_data_column::String = "",
    scenario::Int = 2,
    filter_by::String = "dem_id",
    filter_values::Union{Nothing,Vector{Any},Vector{Int},Vector{String}} = nothing,
)
    # ========================================

    if !("date" in names(timeseries_data))
        error("Date column not found in timeseries_data for $static_data_column!")
    end

    # ========================================
    # If filter_values is empty (i.e. [], hence no values requested), return an empty DataFrame with the correct date range
    if filter_values !== nothing && isempty(filter_values)
        date_range = DataFrame(date = start_dt:units.T(units.L):end_dt)
        return date_range
    end

    # ========================================
    # Filter the data based on the provided parameters
    filtered_data = filter(row -> row[:scenario] == scenario, timeseries_data)

    # Then filter by dem_ids, gen_ids, and ess_ids if provided
    if filter_by in names(filtered_data)
        if filter_values !== nothing && !isempty(filter_values)
            filtered_data = filter(row -> row[filter_by] in filter_values, filtered_data)
        end
    else
        error(
            "$filter_by column not found in data! Did you mean $(names(timeseries_data)[2])?",
        )
    end

    # ========================================
    # Sort the data by date
    sorted_data = sort(filtered_data, :date)

    # ========================================
    # Now convert the data into the required FORMAT
    # (based on units, start_dt and end_dt)

    # Step 1: Remove all the timesteps after the relevant period
    filter!(row -> row[:date] .<= end_dt, sorted_data)

    # Get all the relevant ids for which there are any changes before or in the selected time
    unique_ids = unique(sorted_data[!, filter_by])

    # Step 2: Get the latest value before start_dt for each filter_by value
    until_start_data = filter(row -> row[:date] <= start_dt, sorted_data)

    if nrow(until_start_data) > 0
        # Group by filter_by column and get the latest (maximum date) for each group
        latest_until_start = combine(groupby(until_start_data, filter_by)) do group_df
            return group_df[end, :]
        end
        start_data = unstack(latest_until_start, [], filter_by, :value)
        start_data.date .= start_dt
    else
        start_data = DataFrame(date = start_dt)
    end

    # And add the missing columns with the default value
    # (in case there is a change within the time-window, but no value beforehand)
    for id in unique_ids
        if !(string(id) in names(start_data))
            if static_data_column == "" # if no static data provided, return missing
                error(
                    "No static/initial value found for $filter_by $id. The required start date might be before the first available time-series data point.",
                )
                #initial_value = Vector{Union{Missing, Int64, Float64}}([missing])
            else
                initial_value =
                    static_data[static_data[!, filter_by] .== id, static_data_column]
            end
            start_data[!, string(id)] = initial_value
        end
    end

    # Step 3: Create full date range
    resampled_data = DataFrame(date = start_dt:units.T(units.L):end_dt)

    # Step 4: Combine with start data
    result = leftjoin(resampled_data, start_data, on = :date)

    # Step 5: Now add the time-series data within the time-window
    filter!(row -> row[:date] >= start_dt, sorted_data)
    for row in eachrow(sorted_data)
        value_name = string(row[filter_by])  # Convert gen_id to string (column name)
        target_date = DateTime(row.date)     # Extract date for row matching

        # Find the row index where date matches
        date_idx = findfirst(==(target_date), result.date)

        # Update the value if both column and row exist
        if !isnothing(date_idx)
            result[date_idx, value_name] = row.value
        else
            error(
                "Could not find date $target_date within the selected range of $(start_dt:units.T(units.L):end_dt). Check the schedule timestamps against the requested grid.",
            )
        end
    end


    # Step 6: Add the time-series data within the time-window and forward fill missing values
    for col in names(result)
        if col != "date"
            # Simple forward fill
            col_data = result[!, col]
            for i in eachindex(col_data)[2:end] # skip the first row since it cannot be filled from earlier
                if ismissing(col_data[i]) && !ismissing(col_data[i-1])
                    col_data[i] = col_data[i-1]
                end
            end
        end
    end

    return result
end

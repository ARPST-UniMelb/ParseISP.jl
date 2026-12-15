function _coordinated_cer_base_fixture()
    bus_rows = DataFrames.DataFrame(
        output_order = [1, 2],
        name = ["AAA", "BBB"],
        latitude = [-10.0, -20.0],
        longitude = [140.0, 141.0],
    )
    bus_ids = Dict("AAA" => 1, "BBB" => 2)
    battery = DataFrames.DataFrame(
        :source_row => [1, 2],
        Symbol("Technology") =>
            ["VPP (aggregated ESS) - Coordinated CER", "VPP (aggregated ESS) - V2G"],
        Symbol("Maximum power (MW)") => [1.0, 1.0],
        Symbol("Energy capacity (hours)") => [2.2, 2.2],
        Symbol("Charge efficiency (%)") => [92.2, 92.2],
        Symbol("Discharge efficiency (%)") => [92.2, 92.2],
        Symbol("Allowable max state of charge (%)") => [85.0, 85.0],
        Symbol("Allowable min state of charge (%)") => [0.0, 0.0],
        Symbol("Round trip efficiency (%)") => [85.0, 85.0],
        Symbol("Annual degradation (%)") => [1.6, 1.6],
    )
    baseline_capacity = DataFrames.DataFrame(
        :CDP => ["CDP4 (ODP)", "CDP4 (ODP)"],
        :Subregion => ["AAA", "BBB"],
        Symbol("storage category") =>
            ["Coordinated CER storage", "Coordinated CER storage"],
        Symbol("2026-27") => [10.0, 20.0],
        Symbol("2027-28") => [11.0, 21.0],
    )
    baseline_energy = DataFrames.DataFrame(
        :CDP => ["CDP4 (ODP)", "CDP4 (ODP)"],
        :Subregion => ["AAA", "BBB"],
        :Technology => ["Coordinated CER storage", "Coordinated CER storage"],
        Symbol("2026-27") => [0.02, 0.04],
        Symbol("2027-28") => [0.022, 0.041],
    )
    return (;
        bus_rows,
        bus_ids,
        battery,
        baseline_capacity,
        baseline_energy,
        core_storage_capacity = Dict(1 => baseline_capacity, 2 => baseline_capacity),
        core_storage_energy = Dict(1 => baseline_energy, 2 => baseline_energy),
    )
end

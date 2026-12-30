const ISP26_SCENARIOS = (
    (id = 1, label = "Slower Growth"),
    (id = 2, label = "Step Change"),
    (id = 3, label = "Accelerated Transition"),
)

isp2026_scenarios() = ISP26_SCENARIOS

"""
    ParseISP.isp2026_scenario_label(id::Integer)

Return the 2026 scenario name for ID 1 (Slower Growth), 2 (Step Change), or 3 (Accelerated Transition). Other IDs raise an `ArgumentError`.
"""
function isp2026_scenario_label(id::Integer)
    for scenario in ISP26_SCENARIOS
        scenario.id == id && return scenario.label
    end

    throw(ArgumentError("Unknown 2026 ISP scenario ID: $(repr(id))"))
end

"""
    ParseISP.isp2026_scenario_id(label::AbstractString)

Return 1 for `"Slower Growth"`, 2 for `"Step Change"`, or 3 for `"Accelerated Transition"`. Other labels raise an `ArgumentError`.
"""
function isp2026_scenario_id(label::AbstractString)
    for scenario in ISP26_SCENARIOS
        scenario.label == label && return scenario.id
    end

    throw(ArgumentError("Unknown 2026 ISP scenario label: $(repr(label))"))
end

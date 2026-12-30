using ParseISP
using DataFrames

function benchmark_outlook_auxiliary(root, edition)
    mktempdir() do cache_root
        reader =
            (_, edition, kind, scenario) ->
                ParseISP._read_raw_core_outlook(root, edition, kind, scenario)
        for kind in ParseISP._CORE_OUTLOOK_KINDS
            cold = @elapsed ParseISP._ensure_core_outlook_table(
                cache_root,
                edition,
                kind;
                reader,
            )
            odp = ParseISP._isp_development_path(edition)
            raw = reader(cache_root, edition, kind, 2)
            cdps = unique(String.(raw.CDP))
            selected = filter(:CDP => ==(odp), raw)
            direct = @elapsed filter(:CDP => ==(odp), reader(cache_root, edition, kind, 2))
            for requested in ([odp], cdps)
                ParseISP.read_core_outlook_aux(
                    cache_root,
                    edition,
                    kind;
                    scenario_ids = [2],
                    cdps = requested,
                )
                stats = Dict{Symbol,Int}()
                warm = @elapsed result = ParseISP.read_core_outlook_aux(
                    cache_root,
                    edition,
                    kind;
                    scenario_ids = [2],
                    cdps = requested,
                    stats,
                )
                if requested == [odp]
                    order = [
                        :scenario_id,
                        :CDP,
                        :Region,
                        :Subregion,
                        ParseISP._outlook_dimension(kind),
                    ]
                    isequal(result, sort(selected, order)) ||
                        error("selected outlook differs from raw Core source")
                end
                println((
                    edition = ParseISP._isp_year(edition),
                    table = kind,
                    cdps = requested,
                    cold_seconds_including_compilation = cold,
                    direct_xlsx_seconds = direct,
                    warm_seconds = warm,
                    stats = stats,
                ))
            end
        end
    end
end

if abspath(PROGRAM_FILE) == @__FILE__
    length(ARGS) == 2 || error(
        "usage: julia --project=. scripts/benchmark_outlook_auxiliary.jl INPUT_ROOT EDITION",
    )
    benchmark_outlook_auxiliary(
        abspath(ARGS[1]),
        Dict("2024" => ISP24(), "2026" => ISP26())[ARGS[2]],
    )
end

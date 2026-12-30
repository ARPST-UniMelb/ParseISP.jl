Base.@kwdef struct EditionProfile
    edition::String
    label::String
    report_root::String
    download_root::String
    output_root::String
end

function edition_profiles(repo_root::AbstractString)
    return map((("2024", "ISP24"), ("2026", "ISP26"))) do (edition, folder)
        data_root(name) = joinpath(abspath(repo_root), "data", folder, name)
        EditionProfile(;
            edition,
            label = "$edition ISP",
            report_root = data_root("pisp-reports"),
            download_root = data_root("pisp-downloads"),
            output_root = data_root("pisp-datasets"),
        )
    end
end

module ISPReportDownloader

using HTTP
using ParseISP.ParseISPScrapperUtils: DEFAULT_FILE_HEADERS

export ISPReportTarget, ReportDownloadFailure, ReportDownloadResult, download_report_targets

struct ISPReportTarget
    key::Symbol
    title::String
    filename::String
    url::String
end

ISPReportTarget(
    key::Symbol,
    title::AbstractString,
    filename::AbstractString,
    url::AbstractString,
) = ISPReportTarget(key, String(title), String(filename), String(url))

struct ReportDownloadFailure
    target::ISPReportTarget
    error::String
end

struct ReportDownloadResult
    paths::Vector{String}
    failures::Vector{ReportDownloadFailure}
end

function download_report_targets(
    targets::Union{AbstractVector{ISPReportTarget},Tuple{Vararg{ISPReportTarget}}};
    outdir::AbstractString,
    overwrite::Bool = false,
    throttle_seconds::Union{Nothing,Real} = nothing,
    download_function::Function = download_report_file,
)
    throttle_seconds !== nothing &&
        throttle_seconds < 0 &&
        throw(ArgumentError("throttle_seconds must be non-negative."))

    paths = String[]
    failures = ReportDownloadFailure[]
    for target in targets
        try
            destination = joinpath(outdir, target.filename)
            if !overwrite && isfile(destination)
                push!(paths, destination)
                continue
            end
            mkpath(dirname(destination))
            download_function(target.url, destination; headers = DEFAULT_FILE_HEADERS)
            push!(paths, destination)
            throttle_seconds !== nothing && sleep(throttle_seconds)
        catch err
            push!(failures, ReportDownloadFailure(target, sprint(showerror, err)))
            @warn "Failed to download ISP report; continuing with later targets" target =
                target.key exception = (err, catch_backtrace())
        end
    end

    return ReportDownloadResult(paths, failures)
end

function download_report_file(
    url::AbstractString,
    destination::AbstractString;
    headers::Vector{Pair{String,String}} = DEFAULT_FILE_HEADERS,
)
    response = HTTP.get(url; headers = headers, status_exception = false)
    response.status == 200 ||
        throw(ArgumentError("HTTP GET returned status $(response.status)."))

    open(destination, "w") do io
        write(io, response.body)
    end
    return destination
end

end

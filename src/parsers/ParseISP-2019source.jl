"""The 2019 inputs and assumptions workbook, read once. It holds the legacy minimum up times."""
struct ISP2019InputsWorkbook <: XlsxWorkbook
    tables::Dict{Symbol,NamedTuple}
end

"""Read the 2019 inputs and assumptions workbook in one open."""
read_isp2019_inputs_workbook(path::AbstractString; tables::Symbol = :used) =
    ISP2019InputsWorkbook(
        _read_edition_workbook(2019, path, ISP2019_INPUTS_WORKBOOK; tables),
    )

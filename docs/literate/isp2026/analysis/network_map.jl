#src # NOTE: Purpose: Locate AEMO’s subregional reference substations and show their modelled flow-path connections.
# # 2026 ISP: Subregions and reference-node network
#
# AEMO represents the NEM as 15 subregions, each a node in the ISP model.
# The 2026 ISP Inputs and Assumptions Workbook names each node's reference substation and voltage in the [Sub-regional reference nodes table](../reference/sources/inputs_and_assumptions/network-representation.md#Sub-regional-reference-nodes) (`Network representation!B26:D41`).
#
# ## Original AEMO figure
#
# [![Original Figure 76, ISP sub-regional model, extracted from the 2025 IASR PDF](../../../assets/isp2026-network/iasr-figure76.jpg)](../../../assets/isp2026-network/iasr-figure76.jpg)
#
# *Figure 76, ISP sub-regional model. Source: [2025 Inputs, Assumptions and Scenarios Report, p. 179](../../../../../data/ISP26/pisp-reports/2025-inputs-assumptions-and-scenarios-report.pdf#page=179). © AEMO 2025.*

using Colors, DataFrames, LibGEOS, NaturalEarth, ParseISP, Plots, XML, ZipArchives

working_directory = get(ENV, "ParseISP_DOCS_REPO_ROOT", pwd())
download_root = joinpath(working_directory, "data", "ISP26", "pisp-downloads")
nothing #hide

# ## Subregional boundaries and flow paths
#
# `download_assets(ISP26(); outdir = download_root)` downloads the subregional boundaries in KMZ format with the other 2026 reference assets.

archive = ZipReader(
    read(joinpath(download_root, "indicative-subregional-boundaries-2026-gis-data.kmz")),
)
document = parse(XML.Node, zip_readentry(archive, "doc.kml", String))
read_ring(node) =
    [parse.(Float64, split(token, ',')[1:2]) for token in split(XML.simple_value(node))]
subregions = map(XML.xpath(document, "//Placemark")) do placemark
    name = strip(XML.simple_value(only(XML.xpath(placemark, "name"))))
    parts = map(XML.xpath(placemark, ".//Polygon")) do polygon
        read_ring.(
            vcat(
                XML.xpath(polygon, "outerBoundaryIs/LinearRing/coordinates"),
                XML.xpath(polygon, "innerBoundaryIs/LinearRing/coordinates"),
            ),
        )
    end
    (name = name, parts = parts)
end;
states = ("QLD", "NSW", "VIC", "SA", "TAS");
nodes = [
    node for state in states for
    node in ParseISP.ISP26_BUS_CONVENTION if node.nem_region == state
];
@assert Set(region.name for region in subregions) == Set(node.name for node in nodes) #hide
base_colours = Dict(
    "QLD" => colorant"darkorange",
    "NSW" => colorant"royalblue",
    "VIC" => colorant"purple",
    "SA" => colorant"firebrick",
    "TAS" => colorant"forestgreen",
);
colours = Dict{String,RGB{Float64}}()
for state in states
    names = [node.name for node in nodes if node.nem_region == state]
    base = RGB(base_colours[state])
    gradient = cgrad([
        weighted_color_mean(0.65, base, RGB(1, 1, 1)),
        base,
        weighted_color_mean(0.6, base, RGB(0, 0, 0)),
    ])
    positions =
        length(names) == 1 ? [0.5] : [0.0; range(0.5, 1; length = length(names) - 1)]
    for (name, position) in zip(names, positions)
        colours[name] = RGB(gradient[position])
    end
end
bus_by_name = Dict(node.name => node for node in nodes);
line_pairs =
    unique([(line.bus_from, line.bus_to) for line in ParseISP.ISP26_LINE_CONVENTION]);
coast = only(
    feature.geometry for
    feature in naturalearth("50m_admin_0_countries"; version = v"5.1.2") if
    feature.ADM0_A3 == "AUS"
);
coordinates = [
    point for region in subregions for part in region.parts for ring in part for
    point in ring
];
west, east = extrema(first.(coordinates));
south, north = extrema(last.(coordinates));

function network_map(;
    xlims = (west - 0.5, east + 0.5),
    ylims = (south - 0.5, north + 0.5),
    size = (800, 1100),
    labels = true,
)
    figure = plot(
        coast;
        fillcolor = :whitesmoke,
        linecolor = :grey50,
        linewidth = 0.5,
        label = "",
        aspect_ratio = :equal,
        xlims,
        ylims,
        size,
        dpi = 300,
        widen = false,
        grid = false,
        legend = false,
        xlabel = "Longitude (° E)",
        ylabel = "Latitude (° N)",
        margin = 4Plots.mm,
    )
    for region in subregions
        geometry = LibGEOS.MultiPolygon(region.parts)
        plot!(
            figure,
            geometry;
            fillcolor = colours[region.name],
            fillalpha = 0.35,
            linecolor = colours[region.name],
            linewidth = 0.8,
            label = "",
        )
        if labels
            x, y = LibGEOS.GeoInterface.coordinates(LibGEOS.pointOnSurface(geometry))
            label_x, label_y, alignment = x, y, :center
            if region.name == "GG"
                label_x = LibGEOS.getXMax(geometry) + 0.6
                alignment = :left
            elseif region.name == "SESA"
                label_x = LibGEOS.getXMin(geometry) - 0.6
                label_y = LibGEOS.getYMin(geometry) + 0.35
                alignment = :right
            elseif region.name in ("MEL", "SEV")
                label_y = LibGEOS.getYMin(geometry) - 0.5
            elseif region.name == "SNW"
                label_y -= 0.55
            end
            if region.name in ("GG", "MEL", "SEV", "SESA")
                arrow_x =
                    label_x +
                    (region.name == "GG" ? -0.2 : region.name == "SESA" ? 0.2 : 0.0)
                arrow_y = label_y + (region.name in ("GG", "SESA") ? 0.0 : 0.25)
                edge_x, edge_y = LibGEOS.GeoInterface.coordinates(
                    first(LibGEOS.nearestPoints(geometry, LibGEOS.Point(arrow_x, arrow_y))),
                )
                distance = hypot(edge_x - arrow_x, edge_y - arrow_y)
                ux, uy = (edge_x - arrow_x) / distance, (edge_y - arrow_y) / distance
                head_length = min(0.16, distance / 2)
                head_width = head_length / 2
                base_x, base_y = edge_x - head_length * ux, edge_y - head_length * uy
                plot!(
                    figure,
                    [arrow_x, base_x],
                    [arrow_y, base_y];
                    color = colours[region.name],
                    linewidth = 0.9,
                    label = "",
                )
                plot!(
                    figure,
                    Plots.Shape(
                        [edge_x, base_x + head_width * uy, base_x - head_width * uy],
                        [edge_y, base_y - head_width * ux, base_y + head_width * ux],
                    );
                    fillcolor = colours[region.name],
                    linecolor = colours[region.name],
                    fillalpha = 1,
                    linewidth = 0.5,
                    label = "",
                )
            end
            annotate!(figure, label_x, label_y, text(region.name, 9, :black, alignment))
        end
    end
    for (from_name, to_name) in line_pairs
        from_bus, to_bus = bus_by_name[from_name], bus_by_name[to_name]
        plot!(
            figure,
            [from_bus.longitude, to_bus.longitude],
            [from_bus.latitude, to_bus.latitude];
            color = :black,
            linewidth = 1.1,
            label = "",
        )
    end
    scatter!(
        figure,
        [node.longitude for node in nodes],
        [node.latitude for node in nodes];
        color = :black,
        markersize = 2.5,
        label = "",
    )
    return figure
end

network_map()

# The subregion boundaries come from AEMO's [indicative subregional boundaries KMZ](https://www.aemo.com.au/-/media/files/major-publications/isp/2026/supporting-materials/indicative-subregional-boundaries-2026-gis-data.kmz).
# AEMO's other GIS dataset, the indicative REZ boundaries, is mapped in [REZ weather-grid points](rez-weather-points.md).
# [NaturalEarth.jl](https://github.com/JuliaGeo/NaturalEarth.jl) supplies the country basemap.
# Black dots mark the model reference substations at the coordinates stored in ParseISP, which locate each named site in Geoscience Australia's National Electricity Infrastructure substation layer ([DOI 10.26186/150022](https://doi.org/10.26186/150022)).
# Each black line connects two reference substations to show the [transmission corridor](../../shared/source-material/network-and-transmission.md) between their subregions.
# The workbook's [Sub-regional flow-path representation table](../reference/sources/inputs_and_assumptions/network-representation.md#Sub-regional-flow-path-representation) gives the AEMO flow paths and their circuits. ParseISP represents those flow paths as [baseline lines in `Line.csv`](../reference/output-tables.md#Line).
#
# ## Reference substations and coordinates
#
# Latitude and longitude are in degrees (GDA2020).

reference_nodes = DataFrame([
    (
        node = row.name,
        reference_substation = row.reference_node,
        latitude = row.latitude,
        longitude = row.longitude,
    ) for
    row in sort(collect(ParseISP.ISP26_BUS_CONVENTION); by = row -> row.output_order)
]);
DataFrame([name => string.(column) for (name, column) in pairs(eachcol(reference_nodes))])

# ## Line endpoint coordinates
#
# The baseline `Line.latitude` and `Line.longitude` columns each give the coordinates of the two endpoint buses as a string, in `id_bus_from;id_bus_to` order.
# `Line.length` is the great-circle distance in km between the same two reference substations.

line_endpoints = DataFrame([
    (
        line = row.source_name,
        from_lat = bus_by_name[row.bus_from].latitude,
        from_lon = bus_by_name[row.bus_from].longitude,
        to_lat = bus_by_name[row.bus_to].latitude,
        to_lon = bus_by_name[row.bus_to].longitude,
    ) for row in ParseISP.ISP26_LINE_CONVENTION
]);
DataFrame([name => string.(column) for (name, column) in pairs(eachcol(line_endpoints))])

# The two CNSW–SNW lines share a pair of endpoints, as do NNSW–SQ and NNSW–SQ (Terranora). Each line keeps its own identity and limits.
# Candidate augmentations, including Project Marinus, have blank coordinate strings.
#
# ## Reading the AEMO figure
#
# Figure 76 draws flow paths as short schematic markers between subregions. The map above draws each corridor between reference substation coordinates, so its layout differs.

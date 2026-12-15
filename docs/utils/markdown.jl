# Renders a Tables.jl-compatible table as a Markdown pipe table.
# Literate captures this MIME instead of DataFrames' richer HTML representation.
struct MarkdownTable
    text::String
end

Base.show(io::IO, ::MIME"text/markdown", table::MarkdownTable) = print(io, table.text)
Base.show(io::IO, ::MIME"text/plain", table::MarkdownTable) = print(io, table.text)

struct RawMarkdown
    markdown::String
end

Base.show(io::IO, ::MIME"text/markdown", value::RawMarkdown) = print(io, value.markdown)

const _CODE_SPAN_RE = r"(?<!`)(`+)(?!`).*?(?<!`)\1(?!`)"

# A literal, unescaped `$` outside a code span starts Documenter interpolation.
function _escape_dollar_signs_plain(text::AbstractString)
    output = IOBuffer()
    preceding_backslashes = 0
    for character in text
        if character == '\\'
            preceding_backslashes += 1
            continue
        end
        print(output, repeat("\\", preceding_backslashes))
        character == '$' && iseven(preceding_backslashes) && print(output, '\\')
        print(output, character)
        preceding_backslashes = 0
    end
    print(output, repeat("\\", preceding_backslashes))
    return String(take!(output))
end

function escape_dollar_signs(text::AbstractString)
    output = IOBuffer()
    cursor = firstindex(text)
    for matched in eachmatch(_CODE_SPAN_RE, text)
        start = matched.offset
        finish = start + ncodeunits(matched.match) - 1
        start > cursor &&
            print(output, _escape_dollar_signs_plain(text[cursor:prevind(text, start)]))
        print(output, matched.match)
        cursor = nextind(text, finish)
    end
    cursor <= lastindex(text) && print(output, _escape_dollar_signs_plain(text[cursor:end]))
    return String(take!(output))
end

# PrettyTables escapes `_`, `*`, `~`, and `\` everywhere when `allow_markdown_in_cells`
# is false, including inside inline code spans where backslashes render literally.
function _unescape_pretty_code_spans(text::AbstractString)
    return replace(text, _CODE_SPAN_RE => span -> replace(span, r"\\([_*~\\])" => s"\1"))
end

function normalise_markdown_text(text::AbstractString)
    return escape_dollar_signs(replace(strip(text), r"\s*\n\s*" => " "))
end

# Generated tables keep intraword underscores bare (such as `id_bus_from`) so committed
# Markdown stays readable and matches GitHub Flavored Markdown; `docs/utils/source_links.jl`
# escapes intraword underscores when staging Markdown for Documenter. A token with a
# non-intraword underscore (leading, trailing, or adjacent to punctuation such as `WIND_*`)
# is wrapped in a code span so neither GitHub nor Documenter treats it as emphasis. Code
# spans of any backtick count stay as written. Link targets, reference labels, and
# autolinks lose PrettyTables' escapes, and a bare URL becomes an autolink.
const _TABLE_TOKEN =
    r"(?<!`)(`+)(?!`).*?(?<!`)\1(?!`)|\]\((?:[^()]|\([^()]*\))*\)|\]\[[^\]]*\]|<[^<>\s]+>|https?://[^\s|<>()]+|(?:\\[^|]|[^\s|`\[\]()<>\\])+"
const _INTRAWORD_UNDERSCORE_RE = r"(?<=[\p{L}\p{N}])_+(?=[\p{L}\p{N}])"

normalise_table_markdown(text::AbstractString) = replace(text, _TABLE_TOKEN => _table_token)

function _table_token(token)
    startswith(token, '`') && return token
    unescaped(text) = replace(text, r"\\(.)" => s"\1")
    occursin(r"^[\]<]", token) && return unescaped(token)
    core, punct = match(r"^((?:\\.|[^\\])*?)([.,;:!?]*)$", token).captures
    lead = ""
    word = core
    tail = punct
    stars = match(r"^(\*+)(.*)\1$", core)
    if stars !== nothing && !isempty(stars.captures[2])
        lead = stars.captures[1]
        word = stars.captures[2]
        tail = lead * punct
    end
    startswith(word, r"https?://") && return string(lead, '<', unescaped(word), '>', tail)
    unescaped_underscores = replace(word, "\\_" => "_")
    if occursin('_', replace(unescaped_underscores, _INTRAWORD_UNDERSCORE_RE => ""))
        return string(lead, '`', unescaped(word), '`', tail)
    end
    return string(lead, escape_dollar_signs(unescaped_underscores), tail)
end

"""Return a table cell that shows each part as one code span, joined by an em dash."""
function code_cell(parts...)
    content = Any[]
    for part in parts
        isempty(content) || push!(content, " — ")
        push!(content, Markdown.Code(part))
    end
    return Markdown.MD(Markdown.Paragraph(content))
end

function markdown_cell(value; nothing_text = "")
    text = value === nothing ? nothing_text : string(value)
    return replace(text, "\n" => " ", "\r" => "", "|" => "\\|")
end

function markdown_items(values; nothing_text = "")
    isempty(values) && return "—"
    return join(
        ("`$(markdown_cell(value; nothing_text = nothing_text))`" for value in values),
        ", ",
    )
end

# Writes every comma-separated item of every cell as a code span, with or without an underscore.
function markdown_code_table(headers::AbstractVector, table::AbstractDataFrame)
    rows = (
        [markdown_items(split(value, ", "; keepempty = false)) for value in row] for
        row in eachrow(table)
    )
    return markdown_table(headers, rows)
end

function bess_derating_table(contracts)
    factor(value) = string(round(value; digits = 6))
    rows = (
        [
            "$(round(Int, contract.duration_hours)) h",
            "$(factor(contract.annual_degradation)) fraction/year",
            factor(1 - contract.effective_fraction),
            factor(contract.effective_fraction),
        ] for
        contract in sort(collect(contracts); by = contract -> contract.duration_hours)
    )
    return markdown_table(
        ["Duration", "Annual degradation", "Constant reduction", "Effective fraction"],
        rows;
        alignment = [:r, :r, :r, :r],
    )
end

function markdown_table(
    headers::AbstractVector,
    rows;
    alignment = fill(:left, length(headers)),
    nothing_text = "",
)
    length(alignment) == length(headers) ||
        error("Table alignment does not match the columns")
    separators = Dict(
        :left => ":---",
        :right => "---:",
        :centre => ":---:",
        :l => ":---",
        :r => "---:",
        :c => ":---:",
    )
    all(item -> haskey(separators, item), alignment) ||
        error("Unsupported Markdown alignment")
    cell(value) =
        normalise_table_markdown(markdown_cell(value; nothing_text = nothing_text))

    lines = String[]
    push!(lines, "| " * join(cell.(headers), " | ") * " |")
    push!(lines, "| " * join((separators[item] for item in alignment), " | ") * " |")
    for row in rows
        length(row) == length(headers) || error("Table row does not match the headers")
        push!(lines, "| " * join(cell.(row), " | ") * " |")
    end
    return MarkdownTable(join(lines, "\n"))
end

function numeric_markdown_column(column)
    nonmissing_type = Base.nonmissingtype(eltype(column))
    nonmissing_type <: Bool && return false
    nonmissing_type <: Number && return true
    nonmissing_type !== Any && return false

    observed = collect(skipmissing(column))
    return !isempty(observed) &&
           all(value -> value isa Number && !(value isa Bool), observed)
end

function infer_markdown_alignment(table::AbstractDataFrame)
    return [numeric_markdown_column(column) ? :r : :l for column in eachcol(table)]
end

function markdown_table(
    table;
    column_labels = nothing,
    alignment = nothing,
    formatters = (),
    kwargs...,
)
    render_table = table isa AbstractDataFrame ? table : DataFrame(table)
    resolved_labels = isnothing(column_labels) ? names(render_table) : column_labels
    resolved_alignment =
        isnothing(alignment) ? infer_markdown_alignment(render_table) : alignment
    escaped_labels = [normalise_markdown_text(string(label)) for label in resolved_labels]
    text_formatter =
        (value, _row, _column) ->
            value isa AbstractString ? normalise_markdown_text(value) : value
    additional_formatters = formatters isa Function ? [formatters] : collect(formatters)

    # PrettyTables escapes `<`, `>`, `[`, `]`, backticks, `_`, `*`, `~`, and `\` when
    # `allow_markdown_in_cells` is false. Julia Markdown shows backslashes before `<`, `>`,
    # backticks, and `$`, does not parse escaped links or code spans, and prints backslashes
    # literally inside code spans.
    table_text = _unescape_pretty_code_spans(
        replace(
            pretty_table(
                String,
                render_table;
                backend = :markdown,
                column_labels = escaped_labels,
                table_format = MarkdownTableFormat(compact_table = true),
                style = MarkdownTableStyle(first_line_column_label = MarkdownStyle()),
                alignment = resolved_alignment,
                formatters = [text_formatter, additional_formatters...],
                kwargs...,
            ),
            "\\<" => "<",
            "\\>" => ">",
            "\\[" => "[",
            "\\]" => "]",
            "\\`" => "`",
            "\\\\\$" => "\\\$",
        ),
    )
    return MarkdownTable(join(normalise_table_markdown.(split(table_text, '\n')), '\n'))
end

# Tests

## Test `src/`

Tests for `src/`. Run with:

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

| File | What it tests | Needs real local data? |
| --- | --- | --- |
| `test_zip_extraction.jl` | Unpacking zip archives, ignoring macOS AppleDouble sidecar files. Uses its own synthetic zip. | No |
| `test_report_downloader_2024.jl` | Report download skip-existing/overwrite/failure handling using synthetic targets. Mocked, no network. | No |
| `test_buildout_defaults_documentation_2024.jl` | Build-out default injection logic, against a synthetic in-memory table. | No |

For running a specific test file mimic this example,

```sh
julia --project=. -e '
using ParseISP, Test, Dates

include("test/test_report_downloader_2024.jl")
'
```

## Other checks

Tests for `scripts/` live under `scripts/test/`. Lightweight documentation checks and site builds live under `docs/`.

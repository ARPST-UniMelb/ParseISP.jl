#!/usr/bin/env bash
# Treat paired Jupytext .py files as authoritative: convert .py → .ipynb while
# preserving prior outputs, then execute the notebook in place. A .py file with
# no paired .ipynb is run as a standalone script. Pass explicit paths — never a
# recursive "all notebooks" sweep.
#
# Usage (from ParseISP package root):
#   scripts/run_notebooks.sh \
#     scripts/python/scratch/proof_isp2026_ess_shoalhaven_residual.py \
#     scripts/python/scratch/proof_isp2026_ess_phoenix_residual.py
#
# Tools: prefers jupytext/jupyter already on PATH; otherwise the nearest
# ParseISP .venv (this checkout or the primary projects/ParseISP.jl/.venv).

set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "Usage: $0 <paired.py|notebook.ipynb|standalone.py> [...]" >&2
    exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

_resolve_tool() {
    local name="$1"
    if command -v "${name}" >/dev/null 2>&1; then
        command -v "${name}"
        return 0
    fi
    local candidate
    for candidate in \
        "${REPO_ROOT}/.venv/bin/${name}" \
        "${REPO_ROOT}/../ParseISP.jl/.venv/bin/${name}"; do
        if [[ -x "${candidate}" ]]; then
            printf '%s\n' "${candidate}"
            return 0
        fi
    done
    echo "Could not find ${name} on PATH or in a ParseISP .venv" >&2
    exit 1
}

JUPYTEXT="$(_resolve_tool jupytext)"
JUPYTER="$(_resolve_tool jupyter)"

for src in "$@"; do
    case "$src" in
        *.py)
            nb="${src%.py}.ipynb"
            if [[ -f "${nb}" ]]; then
                echo "Updating notebook from Python source: $src"
                "${JUPYTEXT}" "$src" --to ipynb --update --output "$nb"
            else
                echo "Executing standalone Python proof: $src"
                PYTHON="$(_resolve_tool python)"
                "${PYTHON}" "$src"
                continue
            fi
            ;;
        *.ipynb)
            nb="$src"
            ;;
        *)
            echo "Unsupported file: $src" >&2
            exit 2
            ;;
    esac

    echo "Executing: $nb"
    "${JUPYTER}" nbconvert \
        --to notebook \
        --execute "$nb" \
        --inplace \
        --ExecutePreprocessor.timeout=-1
done

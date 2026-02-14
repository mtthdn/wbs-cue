# mthdn Portfolio

Real portfolio data tracking 6 active projects across infrastructure automation, tooling development, and research applications of CUE.

## Projects

1. **quicue** (85% complete) - CUE infrastructure framework with vocab, patterns, templates, and examples
2. **uott** (38% complete) - University of Ottawa infrastructure project (apercue rename and consolidation)
3. **finglonger** (93% complete) - Futurama MUD with realm federation and knowledge graph
4. **lacuene** (90% complete) - Neural crest gene reconciliation using CUE lattice unification
5. **infosphere** (53% complete) - Futurama-themed CTF platform with network simulation
6. **wbs-cue** (66% complete) - Work Breakdown Structure toolkit in CUE (this project)

## Overall Status

- **Total tasks:** 82
- **Completed:** 57 (69%)
- **In progress:** 8
- **Not started:** 17
- **Health:** On track

## Usage

```bash
# Validate the portfolio
cue vet ./portfolio/

# Export summary with health metrics
cue export ./portfolio/ -e summary --out json

# Generate TOON text outline
cue export ./portfolio/ -e toon --out text

# Generate Mermaid Gantt chart
cue export ./portfolio/ -e gantt --out text

# Export to CSV for spreadsheet analysis
cue export ./portfolio/ -e csv --out text

# View detailed rollup
cue export ./portfolio/ -e rollup --out json
```

## Files

- `portfolio.cue` - Complete portfolio definition with all 6 projects
- `output.cue` - Output wiring for rollup and projections

## Data Source

All project data was gathered by inspecting actual repository state:
- Git logs for commit history
- File counts for completeness verification
- README files for project descriptions
- Existing project.cue files (uott)
- NEXT_WORK.md files (infosphere)

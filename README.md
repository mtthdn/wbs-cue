# wbs-cue

Work Breakdown Structure engine built on [CUE](https://cuelang.org/), importing [quicue.ca](https://quicue.ca) graph algorithms for dependency analysis.

## What it does

Define a portfolio as structured CUE data. Get computed metrics and exports for free:

```
Portfolio → Project → Phase → Deliverable → Task
    │           │        │          │          │
    └── rollup ─┴── graph┴── impact ┴── effort ┘
         │
         ├── summary (JSON)     — status counts, health, % complete
         ├── toon (text)        — token-efficient for LLM context
         ├── gantt (mermaid)    — visual timeline
         ├── csv (spreadsheet)  — flat export for Excel/Sheets
         ├── critical path      — longest effort chain, bottleneck
         ├── risk / SPOF        — blast radius, person bottlenecks
         └── burndown           — completion time series
```

## Quick start

```bash
# Validate all schemas
make validate

# Run the demo portfolio
cue export ./examples/demo/ -e summary --out json

# See it as a Gantt chart
cue export ./examples/demo/ -e gantt --out text

# Compact TOON for LLM context
cue export ./examples/demo/ -e toon --out text

# CSV for spreadsheet
cue export ./examples/demo/ -e csv --out text
```

## Example output

### Summary (JSON)

```json
{
  "name": "demo-portfolio",
  "status": "in_progress",
  "health": {
    "total": 22,
    "done": 10,
    "in_progress": 1,
    "not_started": 11,
    "pct_complete": 45.45,
    "health": "at_risk"
  }
}
```

### TOON (token-efficient)

```
project|phase|deliverable|task|status|priority|assignee|est_hrs|act_hrs
website|design|wireframes|homepage|done|-|alice|4|3
website|development|frontend|pages|in_progress|-|bob|16|5
infra|monitoring|alerting|pagerduty|not_started|-|charlie|4|-
```

### Mermaid Gantt

```mermaid
gantt
    title demo-portfolio
    dateFormat YYYY-MM-DD
    section website / design
    homepage :done, website_design_wireframes_homepage, 4h
    about :done, website_design_wireframes_about, 4h
    section website / development
    setup :done, website_development_frontend_setup, 4h
    components :done, website_development_frontend_components, 16h
    pages :active, website_development_frontend_pages, 16h
    section infra / monitoring
    install :done, infra_monitoring_prometheus_install, 4h
    pagerduty : infra_monitoring_alerting_pagerduty, 4h
```

## Schema

Five-level hierarchy with structural enforcement — CUE won't let you put a Phase inside a Task:

| Level | Type | Contains | Key Fields |
|-------|------|----------|------------|
| 1 | `#Portfolio` | projects | owner, computed rollups |
| 2 | `#Project` | phases | repo, remote, domain, team |
| 3 | `#Phase` | deliverables | depends_on phases, gate |
| 4 | `#Deliverable` | tasks | verification, acceptance |
| 5 | `#Task` | (leaf) | effort, assignee, schedule |

Every level embeds `#WBSCommon`: name, description, status, priority, tags, depends_on, effort, schedule, assignment, @type.

### Effort model

```cue
effort: {
    estimated_hours: 16
    actual_hours:    12
    t_shirt:         "M"       // XS=2h, S=4h, M=8h, L=16h, XL=32h
    story_points:    5
}
schedule: {
    start_date: "2026-02-01"
    deadline:   "2026-03-31"
}
assigned_to: {
    person: "alice"
    team:   "infra"
    role:   "lead"
}
```

### Work types (struct-as-set)

```cue
"@type": {Feature: true, Infrastructure: true}
```

Available: Feature, BugFix, Refactor, Infrastructure, Documentation, Research, Security, Migration, Testing, DevEx.

## Architecture

```
wbs-cue/
├── cue.mod/pkg/quicue.ca/   # Vendored: graph algorithms, #Resource
├── vocab/                     # WBS schemas (#Portfolio..#Task)
├── patterns/                  # Computed: rollup, critical path, risk
├── projections/               # Exports: TOON, Gantt, CSV
├── examples/demo/             # Working 2-project portfolio
└── portfolio/                 # Real portfolio data (yours)
```

Imports quicue.ca's `#InfraGraph` for dependency computation. WBS nodes flatten into a graph where each item gets `_depth`, `_ancestors`, topology layers. All quicue.ca patterns (impact queries, blast radius, SPOF detection, deployment plans) work via the `#ToResource` bridge.

### Performance note

CUE's transitive closure is O(n²). For portfolios with >20 total items, graph-heavy analyses (critical path, risk/SPOF) should use pre-computed depth:

```cue
graph: patterns.#WBSGraph & {
    Input: portfolio
    // Pre-computed by external tool (Python topological sort)
    _flat: nodes: Precomputed: depth: {
        "website":                          0
        "website/design":                   1
        "website/design/wireframes":        2
        "website/design/wireframes/homepage": 3
    }
}
```

Status rollup and all projections (TOON, Gantt, CSV) work on raw hierarchy — no graph computation needed, instant on any size.

## Dependencies

- [CUE v0.15.3+](https://cuelang.org/docs/introduction/installation/)
- [quicue.ca](https://quicue.ca) (vendored in `cue.mod/pkg/`)

Refresh vendored dependency:

```bash
make vendor
```

# wbs-cue Design Document

**Date:** 2026-02-14
**Status:** Approved
**Approach:** Parallel Vocabulary (imports quicue.ca graph engine)

## Problem

Multiple active projects (quicue.ca, uott/apercue, finglonger, lacuene, infosphere,
wbs-cue itself) need a unified work breakdown structure with:

- Structurally enforced hierarchy (portfolio → project → phase → deliverable → task)
- Full effort/schedule/assignment tracking
- Dependency graph analysis reusing quicue.ca patterns
- Every computable metric: critical path, rollup, burndown, risk, SPOF, blocking chains
- Full projection suite: JSON, TOON, Mermaid Gantt, CSV, wiki, Jupyter, JSON-LD, Cytoscape

## Architecture

### Module Relationship

```
quicue.ca (imported dependency)
├── patterns/graph.cue      → #InfraGraph, #ImpactQuery, #CriticalityRank
├── patterns/projections.cue → #ToJupyter, #ToRundeck
├── patterns/toon.cue       → #TOON export
├── patterns/visualization.cue → #ToCytoscape
└── wiki/wiki.cue           → #WikiProjection

wbs-cue (this module)
├── vocab/       → WBS-specific types (#Portfolio, #Project, #Phase, etc.)
├── patterns/    → WBS-specific algorithms (critical path, rollup, burndown)
├── projections/ → Export adapters (WBS → #Resource bridge + native exports)
├── examples/    → Demo portfolio
└── portfolio/   → Real portfolio data
```

### Directory Layout

```
wbs-cue/
├── cue.mod/
│   └── module.cue            # module: "wbs-cue.quicue.ca", deps: quicue.ca
├── vocab/
│   ├── node.cue              # #Portfolio, #Project, #Phase, #Deliverable, #Task
│   ├── status.cue            # #Status, #Priority, #Health
│   ├── effort.cue            # #Effort, #Schedule, #Assignment
│   ├── types.cue             # WBS type registry
│   └── verification.cue      # #Verification
├── patterns/
│   ├── graph.cue             # WBS → #InfraGraph adapter
│   ├── critical_path.cue     # Critical path, slack, earliest/latest start
│   ├── rollup.cue            # Status + effort rollup
│   ├── burndown.cue          # Time-series burndown data
│   ├── risk.cue              # Risk scoring, SPOF, blocking chains
│   └── milestones.cue        # Milestone tracking
├── projections/
│   ├── resource.cue          # WBS → #Resource (bridge to quicue.ca exports)
│   ├── toon.cue              # Token-efficient compact export
│   ├── gantt.cue             # Mermaid Gantt syntax
│   ├── csv.cue               # Flat spreadsheet rows
│   ├── wiki.cue              # MkDocs pages
│   ├── notebook.cue          # Jupyter notebook
│   ├── jsonld.cue            # JSON-LD with WBS ontology
│   └── cytoscape.cue         # Graph viz data
├── examples/
│   └── demo/
│       ├── portfolio.cue     # 2-project demo
│       └── output.cue        # All computed outputs
├── portfolio/
│   ├── portfolio.cue         # Top-level portfolio
│   ├── quicue.cue            # quicue.ca project
│   ├── uott.cue              # uott/apercue project
│   ├── finglonger.cue        # mud-futurama project
│   ├── lacuene.cue           # lacuene project
│   ├── infosphere.cue        # infosphere CTF project
│   └── wbs-cue.cue           # this project (meta)
├── Makefile
└── README.md
```

## Core Schemas

### Hierarchy (vocab/node.cue)

Five distinct types, each containing the level below:

```cue
#Portfolio: #WBSCommon & {
    projects: {[string]: #Project}
    // computed: rollups across all projects
}

#Project: #WBSCommon & {
    repo?:    string
    remote?:  string
    domain?:  string
    team?:    [...string]
    phases:   {[string]: #Phase}
}

#Phase: #WBSCommon & {
    deliverables: {[string]: #Deliverable}
    gate?:        #GateCondition  // manual_approval, auto, blocked_until
}

#Deliverable: #WBSCommon & {
    tasks:        {[string]: #Task}
    verification: #Verification
}

#Task: #WBSCommon & {
    // Leaf node — no children
    verification?: #Verification
}
```

### Common Mixin (embedded in all levels)

```cue
#WBSCommon: {
    name:          string
    description:   string
    status:        #Status
    priority?:     #Priority
    tags?:         {[string]: true}   // struct-as-set
    depends_on?:   {[string]: true}   // cross-item dependencies
    effort?:       #Effort
    schedule?:     #Schedule
    assigned_to?:  #Assignment
    "@type"?:      {[string]: true}   // semantic work type tags
}
```

### Status & Priority (vocab/status.cue)

```cue
#Status:   "not_started" | "in_progress" | "done" | "blocked" | "cancelled"
#Priority: "critical" | "high" | "medium" | "low"
#Health:   "on_track" | "at_risk" | "off_track" | "completed"

#GateCondition: {
    type:         "auto" | "manual_approval" | "blocked_until"
    condition?:   string
    approved_by?: string
    approved_at?: string  // ISO 8601
}
```

### Effort & Schedule (vocab/effort.cue)

```cue
#Effort: {
    estimated_hours?: number
    actual_hours?:    number
    t_shirt?:         "XS" | "S" | "M" | "L" | "XL"
    story_points?:    number
    // computed from t_shirt if estimated_hours not set
    _estimated_from_shirt: {
        if t_shirt != _|_ {
            XS: 2, S: 4, M: 8, L: 16, XL: 32
        }
    }
}

#Schedule: {
    start_date?:    string  // ISO 8601 date
    end_date?:      string
    deadline?:      string  // hard deadline
    actual_start?:  string
    actual_end?:    string
}

#Assignment: {
    person?:  string
    team?:    string
    role?:    string
}
```

### Work Type Registry (vocab/types.cue)

```cue
#WorkType: {
    [string]: {
        description: string
        default_priority?: #Priority
    }
}

work_types: #WorkType & {
    Feature:        {description: "New functionality"}
    BugFix:         {description: "Fix defective behavior", default_priority: "high"}
    Refactor:       {description: "Restructure without behavior change"}
    Infrastructure: {description: "Build/CI/deploy/hosting work"}
    Documentation:  {description: "Docs, wiki, README, design docs"}
    Research:       {description: "Investigation, spike, proof of concept"}
    Security:       {description: "Security hardening, audit, CVE response", default_priority: "critical"}
    Migration:      {description: "Move data, services, or repos between systems"}
    Testing:        {description: "Test creation, coverage improvement"}
    DevEx:          {description: "Developer experience improvements"}
}
```

### Verification (vocab/verification.cue)

```cue
#Verification: {
    command?:            string    // shell command to verify
    acceptance_criteria: string    // human-readable criteria
    automated:           bool | *false
}
```

## Computed Patterns

### Graph Adapter (patterns/graph.cue)

Flatten the 5-level hierarchy into a flat resource map suitable for `#InfraGraph`:

```cue
#WBSGraph: {
    Input: #Portfolio

    // Flatten: portfolio.projects.phases.deliverables.tasks → flat map
    _flat: { /* comprehension over all levels */ }

    // Feed into quicue.ca graph engine
    graph: patterns.#InfraGraph & {Input: _flat}

    // All quicue.ca computations now available:
    // graph.resources[name]._depth
    // graph.resources[name]._ancestors
    // graph.topology
    // graph.roots
    // graph.leaves
}

#WBSImpact: {
    Graph:  #WBSGraph
    Target: string
    // Delegates to patterns.#ImpactQuery
    affected:       {[string]: true}
    affected_count: int
}
```

### Critical Path (patterns/critical_path.cue)

```cue
#CriticalPath: {
    Graph: #WBSGraph

    // For each item: earliest_start, latest_start, slack
    // Critical path = items where slack == 0
    // Uses _depth + effort to compute forward/backward pass

    items: {[string]: {
        earliest_start: number  // hours from project start
        latest_start:   number
        slack:          number  // latest_start - earliest_start
        on_critical_path: bool  // slack == 0
        effort_hours:   number
    }}

    critical_items: [...string]  // ordered by earliest_start
    total_duration:  number      // sum of critical path effort
    bottleneck:      string      // item with most dependents on critical path
}
```

### Rollup (patterns/rollup.cue)

```cue
#StatusRollup: {
    Input: #Portfolio

    // Per project, per phase, per deliverable:
    // - count by status
    // - % complete (by count)
    // - health (derived from % complete + deadline proximity)

    projects: {[string]: {
        total:        int
        done:         int
        in_progress:  int
        blocked:      int
        not_started:  int
        cancelled:    int
        pct_complete: number  // done / (total - cancelled)
        health:       #Health
    }}

    portfolio: {
        total_items:  int
        pct_complete: number
        health:       #Health
    }
}

#EffortRollup: {
    Input: #Portfolio

    // Sum estimated_hours and actual_hours up each level
    projects: {[string]: {
        estimated_hours: number
        actual_hours:    number
        remaining_hours: number  // estimated - actual (for incomplete items)
        burn_rate:       number  // actual / estimated
    }}

    portfolio: {
        estimated_hours: number
        actual_hours:    number
        remaining_hours: number
    }
}
```

### Burndown (patterns/burndown.cue)

```cue
#BurndownData: {
    Input: #Portfolio

    // Time-series: for each completed item, record (date, remaining_count)
    // Sorted by actual_end date
    series: [...{
        date:             string
        remaining_count:  int
        remaining_effort: number
        completed_item:   string
    }]

    // Ideal burndown line
    ideal: [...{
        date:             string
        remaining_count:  int
    }]
}
```

### Risk & SPOF (patterns/risk.cue)

```cue
#RiskAnalysis: {
    Graph: #WBSGraph

    items: {[string]: {
        risk_score:       number  // 0-100
        factors: {
            dependency_depth: number  // deep chains = fragile
            dependent_count:  number  // many dependents = high impact
            no_assignee:      bool
            past_deadline:    bool
            blocked:          bool
            single_assignee_bottleneck: bool
        }
    }}

    spof_items:   [...string]  // items where failure cascades widely
    spof_persons: [...string]  // persons assigned to many critical items
    blocking_chains: [...{
        chain:  [...string]   // ordered blocked → blocking
        length: int
        root_blocker: string
    }]
}
```

### Milestones (patterns/milestones.cue)

```cue
#MilestoneTracker: {
    Input: #Portfolio

    milestones: [...{
        name:           string
        project:        string
        phase:          string
        deadline:       string
        status:         #Status
        days_remaining: int  // negative = overdue
        health:         #Health
        blocking:       [...string]  // items blocking this milestone
    }]

    overdue:  [...string]
    upcoming: [...string]  // within 14 days
}
```

## Projections

### WBS → #Resource Bridge (projections/resource.cue)

The critical adapter that unlocks all quicue.ca exports:

```cue
#ToResource: {
    Input: #Portfolio

    resources: {
        // Each WBS item becomes a #Resource:
        // - name: "project/phase/deliverable" (hierarchical ID)
        // - @type: {WBSProject: true, Feature: true, ...}
        // - depends_on: mapped from WBS dependencies
        // - actions.wbs.verify: verification command
        // - tags: from WBS tags
        // - description: from WBS description
    }
}
```

### Mermaid Gantt (projections/gantt.cue)

```cue
#ToMermaidGantt: {
    Input: #Portfolio
    // Output: string containing Mermaid gantt chart syntax
    output: string & =~"^gantt\n"
}
```

### CSV (projections/csv.cue)

```cue
#ToCSV: {
    Input: #Portfolio
    // Flat rows: project, phase, deliverable, task, status, priority,
    //            assignee, estimated_hours, actual_hours, deadline
    header: string
    rows:   [...string]
    output: string  // header + joined rows
}
```

### TOON (projections/toon.cue)

```cue
#ToTOON: {
    Input: #Portfolio
    // Token-efficient notation (~55% reduction)
    // Columnar format with headers and pipe-separated values
    output: string
}
```

### Other Projections

- **wiki.cue** — MkDocs pages: index, per-project, per-phase, dependency diagrams
- **notebook.cue** — Jupyter with burndown charts, dependency graphs
- **jsonld.cue** — JSON-LD with WBS ontology terms
- **cytoscape.cue** — Node/edge data for graph visualization

## Makefile Targets

```makefile
# Validation
validate:       cue vet ./vocab/ ./patterns/
portfolio:      cue vet ./portfolio/
examples:       cue vet ./examples/...
all:            validate portfolio examples

# Analysis
summary:        cue export ./portfolio/ -e rollup --out yaml
critical-path:  cue export ./portfolio/ -e critical_path --out yaml
impact:         cue export ./portfolio/ -e 'impact & {Target: "$(TARGET)"}' --out yaml
spof:           cue export ./portfolio/ -e risk.spof_items --out yaml
blocking:       cue export ./portfolio/ -e risk.blocking_chains --out yaml
burndown:       cue export ./portfolio/ -e burndown --out json
risk:           cue export ./portfolio/ -e risk --out yaml
milestones:     cue export ./portfolio/ -e milestones --out yaml
effort:         cue export ./portfolio/ -e effort_rollup --out yaml
progress:       cue export ./portfolio/ -e progress --out yaml

# Exports
json:           cue export ./portfolio/ --out json
toon:           cue export ./portfolio/ -e toon --out text
gantt:          cue export ./portfolio/ -e gantt --out text
csv:            cue export ./portfolio/ -e csv --out text
wiki:           cue export ./portfolio/ -e wiki --out json
notebook:       cue export ./portfolio/ -e notebook --out json
jsonld:         cue export ./portfolio/ -e jsonld --out json
graph:          cue export ./portfolio/ -e cytoscape --out json
```

## Portfolio Data Plan

Initial portfolio will include these projects with phases derived from
existing project state:

| Project | Source | Phases |
|---------|--------|--------|
| quicue.ca | repo inspection | vocab stabilization, provider coverage, CAB completion |
| uott/apercue | ~/uott/project.cue | foundation (done), build pipeline, telfer, consolidation |
| finglonger | repo inspection | realm federation, NPC system, deployment |
| lacuene | repo inspection | source coverage, API completion, grant gap analysis |
| infosphere | repo inspection | network provisioning, CTF scenarios, deployment |
| wbs-cue | this design | schema, patterns, projections, portfolio data |

## Implementation Order

1. **CUE module setup** — cue.mod with quicue.ca dependency
2. **vocab/** — All type definitions
3. **patterns/graph.cue** — WBS → #InfraGraph adapter (unlocks everything)
4. **patterns/rollup.cue** — Status + effort rollup
5. **patterns/critical_path.cue** — Critical path algorithm
6. **patterns/risk.cue** — Risk, SPOF, blocking chains
7. **patterns/burndown.cue + milestones.cue** — Time-series and milestone tracking
8. **projections/resource.cue** — Bridge to quicue.ca exports
9. **projections/** — Gantt, TOON, CSV, wiki, notebook, JSON-LD, Cytoscape
10. **examples/demo/** — Minimal working example
11. **portfolio/** — Real portfolio data
12. **Makefile** — Build targets

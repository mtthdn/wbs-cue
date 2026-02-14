# wbs-cue: A Work Breakdown Structure Engine Built on CUE

## What This Is

wbs-cue is a project management engine that turns structured data into computed project intelligence. You define your portfolio as typed data using the CUE configuration language, and the engine gives you — for free — status rollups, Gantt charts, burndown tracking, risk analysis, critical path detection, CSV exports, and more.

It's not a GUI. It's not a SaaS product. It's a schema and a set of pure computations that run over your project data. Think of it as "infrastructure as code" applied to project management.

The key insight: if your work breakdown structure is machine-readable and type-checked, every interesting metric becomes a deterministic computation over that structure. You don't need a project management tool — you need a type system.

## Why CUE?

CUE (Configure, Unify, Execute) is a data validation language created by Marcel van Lohuizen, who previously worked on Go and the Borg configuration system at Google. CUE sits at the intersection of configuration, validation, and computation.

What makes CUE special for this problem:

1. **Types ARE values.** In CUE, there's no hard line between a schema and data. A type like `#Status: "not_started" | "in_progress" | "done" | "blocked" | "cancelled"` is both a constraint and a value. When you write `status: #Status`, CUE guarantees at evaluation time that the field can only contain one of those five strings. No runtime, no tests needed — the language itself prevents invalid states.

2. **Structural typing with closed definitions.** When you define `#Task` as having specific fields, CUE won't let you accidentally put a Phase inside a Task, or add a field called "proirity" (note the typo). The schema catches structural errors before anything runs.

3. **Declarative computation.** CUE supports comprehensions — you can iterate over structures and compute derived values. The rollup pattern, for example, walks the entire hierarchy with a single nested comprehension: `for _, proj in Input.projects for _, phase in proj.phases for _, deliv in phase.deliverables for _, task in deliv.tasks`. The result is deterministic and cached.

4. **Export flexibility.** `cue export` can output JSON, YAML, or text. Combined with expression selectors (`-e summary`, `-e gantt`), one data file can produce dozens of different outputs.

CUE's main limitation for this project: its transitive closure algorithm (used for dependency graph computation) is O(n²). For portfolios with more than about 20 nodes, graph-heavy analyses like critical path and risk scoring need pre-computed depth values from an external tool. Status rollups and all projections work instantly on any size because they operate on the raw hierarchy without graph computation.

## The Architecture

### Five-Level Hierarchy

The schema enforces a strict five-level hierarchy. Each level can only contain the level below it:

```
Portfolio → Project → Phase → Deliverable → Task
```

- **Portfolio**: The top level. Contains projects, owns computed rollups.
- **Project**: A distinct effort with its own repo, domain, and team.
- **Phase**: A stage of work within a project (e.g., "design", "development", "launch"). Can have gate conditions — manual approvals or automatic checks that must pass before proceeding.
- **Deliverable**: A concrete output within a phase. Must have verification criteria — either a shell command that proves it's done, or human-readable acceptance criteria.
- **Task**: The leaf node. The actual unit of work that someone does.

Every level shares a common mixin called `#WBSCommon` that provides: name, description, status, priority, tags, dependencies, effort tracking, schedule, assignment, and semantic work type tags.

### The Effort Model

Each item can track effort in multiple ways:

- **Estimated hours**: Direct numeric estimate
- **Actual hours**: Time actually spent
- **T-shirt sizes**: XS (2h), S (4h), M (8h), L (16h), XL (32h) — automatically converted to hours
- **Story points**: For teams that use relative estimation
- **Schedule**: Start date, end date, deadline, actual start, actual end (all ISO 8601)
- **Assignment**: Person, team, and role

This means you can mix estimation styles. Some tasks have precise hour estimates. Others just have "M" for a medium t-shirt. The computation engine normalizes everything.

### Work Types

Tasks are tagged with semantic work types using CUE's struct-as-set pattern:

```
"@type": {Feature: true, Infrastructure: true}
```

Available types: Feature, BugFix, Refactor, Infrastructure, Documentation, Research, Security, Migration, Testing, DevEx.

This uses O(1) set membership checking — to test if something is Infrastructure, you just check `"@type".Infrastructure`. No array scanning.

### Dependencies

Dependencies use the same struct-as-set pattern:

```
depends_on: {"design/wireframes": true, "infra/monitoring": true}
```

These are hierarchical path references — "project/phase/deliverable/task" — that create a dependency graph across the entire portfolio. The graph engine can then compute which items block others, find the critical path, identify single points of failure, and calculate blast radius.

## What It Computes

### Status Rollup (patterns/rollup.cue)

Walks the entire hierarchy and aggregates task statuses upward. At every level you get:
- Count by status (done, in_progress, not_started, blocked, cancelled)
- Percentage complete
- Health assessment (on_track, at_risk, off_track, completed)

Health is derived from completion percentage: above 70% is on_track, 40-70% is at_risk, below 40% is off_track.

### Burndown Tracking (patterns/burndown.cue)

Collects all tasks that have `actual_end` dates and builds a time series showing cumulative completion. Each point on the timeline records: date, how many tasks were done by that date, how many remain. This is the data you'd feed into a burndown chart.

### Milestone Tracking (patterns/milestones.cue)

Finds all phases with deadlines, compares them against a reference date, and categorizes each as overdue, upcoming, or completed. Computes health per milestone: a phase past its deadline that isn't done is "off_track"; one that's in progress and not yet due is "on_track"; one that hasn't started is "at_risk".

### Critical Path (patterns/critical_path.cue)

Finds the longest effort-weighted chain through the dependency graph. Items on the critical path have zero slack — any delay to them delays the entire project. Also identifies the bottleneck: the single item with the most dependents on the critical path.

### Risk and SPOF Detection (patterns/risk.cue)

Wraps the quicue.ca graph engine's `#SinglePointsOfFailure` and `#RiskScore` patterns. Identifies:
- **Person load**: Which people are assigned to the most tasks? If one person is a bottleneck across multiple critical items, that's a SPOF.
- **Blocked items**: Items in "blocked" status and what's blocking them.
- **Blast radius**: If a given item fails, how many downstream items are affected?

### Graph Analysis (patterns/graph.cue)

The adapter that bridges WBS data into the quicue.ca graph engine. Flattens the 5-level hierarchy into a flat map with hierarchical IDs (like "website/development/frontend/components"), then feeds it into `#InfraGraph` which computes: depth, ancestors, topology layers, roots, and leaves.

## What It Exports

### TOON — Token-Oriented Object Notation (projections/toon.cue)

A pipe-separated columnar format designed to be token-efficient for LLM context windows. About 55% fewer tokens than equivalent JSON:

```
project|phase|deliverable|task|status|priority|assignee|est_hrs|act_hrs
website|design|wireframes|homepage|done|-|alice|4|3
website|development|frontend|pages|in_progress|-|bob|16|5
infra|monitoring|alerting|pagerduty|not_started|-|charlie|4|-
```

This is significant because when you're feeding project status into an LLM for analysis or reporting, you want maximum information density. TOON gives you the full task-level breakdown in a fraction of the tokens that JSON would require.

### Mermaid Gantt Chart (projections/gantt.cue)

Generates Mermaid syntax that renders as a visual Gantt chart. Tasks are grouped by project/phase sections, with done/active/critical states and hour-based durations:

```
gantt
    title demo-portfolio
    dateFormat YYYY-MM-DD
    section website / design
    homepage :done, website_design_wireframes_homepage, 4h
    about :done, website_design_wireframes_about, 4h
    section website / development
    setup :done, website_development_frontend_setup, 4h
    pages :active, website_development_frontend_pages, 16h
```

Paste this into any Mermaid renderer (GitHub, GitLab, Notion, Obsidian) and you get a visual timeline.

### CSV (projections/csv.cue)

Flat spreadsheet export with 13 columns: project, phase, deliverable, task, status, priority, assignee, team, estimated hours, actual hours, t-shirt size, story points, deadline. Open in Excel or Google Sheets and you have a traditional project tracker.

### JSON-LD (projections/jsonld.cue)

Linked data export with a WBS ontology `@context`. Each hierarchy level gets `@type` and `@id` URN identifiers. This makes the WBS data consumable by semantic web tools, knowledge graphs, and any system that speaks JSON-LD.

### Cytoscape (projections/cytoscape.cue)

Graph visualization format with nodes and edges. Each WBS item becomes a node with metadata (type, depth, status, parent), and dependencies become directed edges. Load this into Cytoscape.js or any compatible graph visualization tool to see your project as a network diagram.

### MkDocs Wiki (projections/wiki.cue)

Generates markdown pages for MkDocs documentation. An index page with portfolio overview, plus per-project pages with phase breakdowns, task tables, and verification criteria. Deploy this and you have a living project wiki that's always in sync with the data.

### quicue.ca Resource Bridge (projections/resource.cue)

Bridges WBS items into quicue.ca's `#Resource` format. This unlocks the full quicue.ca pattern library: impact queries, blast radius calculation, deployment planning, and any future patterns added to the framework.

## The quicue.ca Connection

wbs-cue doesn't exist in isolation. It imports quicue.ca, a CUE framework for modeling infrastructure as typed graphs.

quicue.ca was originally built for infrastructure-as-code: modeling servers, services, DNS records, network topologies, and their dependencies. Its core abstraction is `#InfraGraph` — a graph engine that takes a flat map of resources with `depends_on` relationships and computes transitive closure, depth, ancestors, topology layers, impact queries, criticality rankings, and single points of failure.

The key architectural decision in wbs-cue was: don't reinvent graph algorithms. Instead, build a bridge. The `#Flatten` pattern in `patterns/graph.cue` takes a 5-level WBS hierarchy and converts it into a flat resource map that `#InfraGraph` understands. Once flattened, all of quicue.ca's graph patterns work automatically.

Three approaches were considered:

1. **WBS-as-Resource** — extend quicue.ca's `#Resource` type directly. Rejected because it would have polluted WBS items with infrastructure-specific fields like `ip`, `fqdn`, `ssh_user`.

2. **Parallel Vocabulary** (chosen) — create dedicated WBS types (`#Portfolio`, `#Project`, etc.) and import quicue.ca's graph engine as a computation dependency. Clean separation of concerns.

3. **Recursive Node** — a single recursive `#WBSNode` type that could contain children of the same type. Rejected because it loses type safety — you could accidentally nest a portfolio inside a task.

## The Real Portfolio

The project includes a real portfolio tracking 6 active projects:

1. **quicue** (85% complete, 14 tasks) — The CUE infrastructure framework itself. Core vocabulary and patterns are done; template coverage and documentation are in progress.

2. **finglonger** (93% complete, 15 tasks) — A Futurama-themed MUD (multi-user dungeon) server. Has 74 realms built from 122 episodes with 9,490 scripted actions. Core engine, content, and deployment are done. Currently enriching with a knowledge graph system.

3. **lacuene** (90% complete, 10 tasks) — A bioinformatics project that uses CUE's lattice unification to reconcile neural crest gene data across 16 biomedical databases. Data sources and projections are complete; deployment is in progress.

4. **infosphere** (54% complete, 13 tasks) — A Futurama-themed CTF (capture the flag) platform with network simulation. The CUE graph modeling and data pipeline are done; network materialization and live play infrastructure are in progress.

5. **wbs-cue** (67% complete, 12 tasks) — This project, tracking itself. Schema and patterns are done; projections and portfolio data are in progress. It's a meta-project: the tool is one of its own work items.

6. **apercue** (39% complete, 18 tasks) — An infrastructure consolidation project. Foundation phase is complete; build pipeline, datacenter modeling, and final consolidation phases are not yet started.

Overall: 82 tasks, 57 done, 8 in progress, 17 not started. 69% complete. Health: on track.

The portfolio data was gathered by inspecting actual repository state — git logs, file counts, README files, and existing project tracking files. All task statuses reflect observable evidence, not estimates.

## Technical Challenges and Lessons Learned

### CUE Definitions Are Closed by Default

The biggest early bug: CUE definitions (types prefixed with `#`) are closed structs by default. When `#WBSCommon` was defined without an open marker, extending types like `#Portfolio` (which adds a `projects` field) failed with "field not allowed." The fix was adding `...` to `#WBSCommon` to allow extension fields.

This is actually a feature — CUE's closed-by-default behavior catches typos and structural errors. But you need to explicitly design your base types for extension.

### Import Aliasing Syntax

CUE's import aliasing follows Go convention: `alias "path"`, not `"path:alias"`. The colon syntax (`"quicue.ca/patterns:qcpatterns"`) is CUE's package name selector, which selects a specific package within a directory — a completely different feature. This caused confusing error messages until the syntax was corrected to `qcpatterns "quicue.ca/patterns"`.

### O(n²) Transitive Closure

CUE's graph computation performs transitive closure to calculate which nodes can reach which other nodes. This is O(n²) in the number of nodes. For the demo portfolio (22 nodes), this is fine — sub-second. But the real portfolio (82 tasks, which flatten to ~100+ nodes with intermediate hierarchy levels) caused `cue vet` to hang.

The solution: separate graph-heavy analysis from hierarchy-only computation. Status rollups, burndown, milestones, and all projections (TOON, Gantt, CSV, etc.) work on the raw hierarchy — no graph needed, instant on any size. Critical path, risk, and SPOF analysis use the graph engine and need pre-computed depth values for large portfolios.

This separation is documented in the README with a `Precomputed` pattern — you run a Python topological sort externally and feed the results back into CUE:

```cue
graph: patterns.#WBSGraph & {
    Input: portfolio
    _flat: nodes: Precomputed: depth: {
        "website":                          0
        "website/design":                   1
        "website/design/wireframes":        2
        "website/design/wireframes/homepage": 3
    }
}
```

### Module Path Requirements

CUE v0.15.3 requires that module paths contain a dot in the first path element (like a domain name). The initial module name "wbs-cue" failed validation. It was changed to "quicue.ca/wbs" — which also makes it a proper importable CUE module for other projects.

### Struct-as-Set Pattern

One of quicue.ca's idioms that carries over to wbs-cue: using structs instead of arrays for set membership. Instead of `tags: ["frontend", "urgent"]`, the pattern is `tags: {frontend: true, urgent: true}`.

Why? CUE structs have O(1) field lookup. To check if something is tagged "urgent", you write `tags.urgent` — no iteration. Arrays would require scanning. For dependency checking, type tagging, and set operations throughout the codebase, this pattern makes everything faster and more declarative.

## Philosophy

The underlying philosophy is: project management data should be as rigorous as source code.

Most project management lives in tools like Jira, Asana, or spreadsheets — systems where the data model is implicit, validation is optional, and computing derived metrics requires custom integrations or manual work.

wbs-cue inverts this. The data model is explicit (CUE schemas). Validation is automatic (CUE evaluation). Derived metrics are deterministic (CUE computation). And because it's all text files in a git repository, you get version control, diff, blame, branching, and code review — for your project plan.

The WBS itself is the single source of truth. Everything else — the Gantt chart, the CSV, the burndown data, the risk analysis — is a projection of that truth. Change a task's status from "in_progress" to "done" and every metric, chart, and export updates deterministically.

This approach works particularly well for technical projects where the people managing the work are also comfortable with text files, git, and command-line tools. It's not trying to replace Jira for a 500-person organization. It's trying to give a small technical team (or a solo developer managing multiple projects) the same analytical power without the overhead.

## Usage Examples

Validate all schemas:
```bash
cue vet ./vocab/ ./patterns/ ./projections/
```

Run the demo portfolio:
```bash
cue export ./examples/demo/ -e summary --out json
```

See it as a Gantt chart:
```bash
cue export ./examples/demo/ -e gantt --out text
```

Get a token-efficient TOON for LLM context:
```bash
cue export ./examples/demo/ -e toon --out text
```

Export to CSV for spreadsheet analysis:
```bash
cue export ./examples/demo/ -e csv --out text
```

The real portfolio works the same way — just replace `./examples/demo/` with `./portfolio/`.

## Summary

wbs-cue demonstrates that a configuration language designed for infrastructure can model project management just as effectively. By treating work breakdown structures as typed, validated, dependency-linked data, you get:

- **Structural correctness** — CUE won't let you put a Phase inside a Task
- **Automatic rollups** — status, effort, health computed from leaf nodes up
- **Dependency intelligence** — critical path, risk, SPOF, blast radius from the graph engine
- **Multi-format export** — one data source, seven+ output formats
- **Git-native workflow** — version control, branching, diff, code review for your project plan
- **LLM-ready output** — TOON format for efficient AI analysis

The real portfolio tracks 82 tasks across 6 projects at 69% completion, all validated and computing correctly. The entire engine — schemas, patterns, projections, demo, and real data — is about 5,000 lines of CUE.

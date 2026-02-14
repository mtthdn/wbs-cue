# wbs-cue Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a CUE-based Work Breakdown Structure engine that imports quicue.ca's graph algorithms and computes critical path, rollup, burndown, risk/SPOF, and full export projections for a real project portfolio.

**Architecture:** Parallel vocabulary with 5-level hierarchy (Portfolio → Project → Phase → Deliverable → Task). Vendors quicue.ca's `patterns/graph.cue` for dependency computation. WBS-specific algorithms compute project management metrics. Projection layer bridges to quicue.ca #Resource format for existing exports.

**Tech Stack:** CUE v0.15.3, quicue.ca (vendored dependency), Make

---

### Task 1: CUE Module Setup + Vendor quicue.ca

**Files:**
- Create: `cue.mod/module.cue`
- Create: `cue.mod/pkg/quicue.ca/patterns/graph.cue` (vendored)
- Create: `cue.mod/pkg/quicue.ca/vocab/resource.cue` (vendored)
- Create: `cue.mod/pkg/quicue.ca/vocab/actions.cue` (vendored)

**Step 1: Create module.cue**

```cue
// cue.mod/module.cue
module: "wbs-cue"
language: version: "v0.15.3"
source: kind: "self"
```

**Step 2: Vendor quicue.ca patterns and vocab**

Copy the files we need from `~/quicue.ca/` into `cue.mod/pkg/quicue.ca/`:

```bash
mkdir -p cue.mod/pkg/quicue.ca/patterns
mkdir -p cue.mod/pkg/quicue.ca/vocab
cp ~/quicue.ca/patterns/graph.cue cue.mod/pkg/quicue.ca/patterns/
cp ~/quicue.ca/vocab/resource.cue cue.mod/pkg/quicue.ca/vocab/
cp ~/quicue.ca/vocab/actions.cue cue.mod/pkg/quicue.ca/vocab/
```

**Step 3: Verify vendored packages resolve**

```bash
cue vet ./cue.mod/pkg/quicue.ca/vocab/
cue vet ./cue.mod/pkg/quicue.ca/patterns/
```

Expected: no errors (clean output).

**Step 4: Commit**

```bash
git add cue.mod/
git commit -m "Initialize CUE module with vendored quicue.ca dependency"
```

---

### Task 2: vocab/status.cue — Status, Priority, Health, Gate

**Files:**
- Create: `vocab/status.cue`
- Create: `vocab/status_test.cue`

**Step 1: Write status definitions**

```cue
// vocab/status.cue
package vocab

#Status: "not_started" | "in_progress" | "done" | "blocked" | "cancelled"

#Priority: "critical" | "high" | "medium" | "low"

#Health: "on_track" | "at_risk" | "off_track" | "completed"

#GateCondition: {
	type:         "auto" | "manual_approval" | "blocked_until"
	condition?:   string
	approved_by?: string
	approved_at?: string & =~"^\\d{4}-\\d{2}-\\d{2}"
}
```

**Step 2: Write test file**

```cue
// vocab/status_test.cue
package vocab

// Valid statuses
_testStatus1: #Status & "not_started"
_testStatus2: #Status & "done"
_testStatus3: #Status & "cancelled"

// Valid priorities
_testPriority1: #Priority & "critical"
_testPriority2: #Priority & "low"

// Valid health
_testHealth1: #Health & "on_track"
_testHealth2: #Health & "completed"

// Valid gate
_testGate: #GateCondition & {
	type:         "manual_approval"
	approved_by:  "mthdn"
	approved_at:  "2026-02-14"
}
```

**Step 3: Run cue vet**

```bash
cue vet ./vocab/
```

Expected: no errors.

**Step 4: Commit**

```bash
git add vocab/status.cue vocab/status_test.cue
git commit -m "Add WBS status, priority, health, and gate schemas"
```

---

### Task 3: vocab/effort.cue — Effort, Schedule, Assignment

**Files:**
- Create: `vocab/effort.cue`
- Create: `vocab/effort_test.cue`

**Step 1: Write effort definitions**

```cue
// vocab/effort.cue
package vocab

#TShirtSize: "XS" | "S" | "M" | "L" | "XL"

// Canonical hours per t-shirt size
#TShirtHours: {
	XS: 2
	S:  4
	M:  8
	L:  16
	XL: 32
}

#Effort: {
	estimated_hours?: number & >=0
	actual_hours?:    number & >=0
	t_shirt?:         #TShirtSize
	story_points?:    number & >=0
}

#Schedule: {
	start_date?:   string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	end_date?:     string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	deadline?:     string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	actual_start?: string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	actual_end?:   string & =~"^\\d{4}-\\d{2}-\\d{2}$"
}

#Assignment: {
	person?: string
	team?:   string
	role?:   string
}
```

**Step 2: Write test**

```cue
// vocab/effort_test.cue
package vocab

_testEffortFull: #Effort & {
	estimated_hours: 8
	actual_hours:    4
	t_shirt:         "M"
	story_points:    5
}

_testEffortMinimal: #Effort & {
	t_shirt: "S"
}

_testSchedule: #Schedule & {
	start_date:   "2026-02-14"
	end_date:     "2026-03-01"
	deadline:     "2026-03-15"
	actual_start: "2026-02-15"
}

_testAssignment: #Assignment & {
	person: "mthdn"
	team:   "infra"
	role:   "lead"
}
```

**Step 3: Run cue vet**

```bash
cue vet ./vocab/
```

Expected: no errors.

**Step 4: Commit**

```bash
git add vocab/effort.cue vocab/effort_test.cue
git commit -m "Add effort, schedule, and assignment schemas"
```

---

### Task 4: vocab/types.cue — Work Type Registry

**Files:**
- Create: `vocab/types.cue`

**Step 1: Write work type registry**

```cue
// vocab/types.cue
//
// Work type registry for WBS items. Follows quicue.ca struct-as-set convention.
// Usage: "@type": {Feature: true, Infrastructure: true}
package vocab

#WorkTypeEntry: {
	description:       string
	default_priority?: #Priority
}

#WorkTypeRegistry: {
	[string]: #WorkTypeEntry
}

work_types: #WorkTypeRegistry & {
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

**Step 2: Run cue vet**

```bash
cue vet ./vocab/
```

Expected: no errors.

**Step 3: Commit**

```bash
git add vocab/types.cue
git commit -m "Add work type registry with 10 semantic types"
```

---

### Task 5: vocab/verification.cue — Verification Schema

**Files:**
- Create: `vocab/verification.cue`

**Step 1: Write verification definition**

```cue
// vocab/verification.cue
package vocab

#Verification: {
	command?:            string
	acceptance_criteria: string
	automated:           bool | *false
}
```

**Step 2: Run cue vet**

```bash
cue vet ./vocab/
```

Expected: no errors.

**Step 3: Commit**

```bash
git add vocab/verification.cue
git commit -m "Add verification schema for deliverable acceptance"
```

---

### Task 6: vocab/node.cue — The 5-Level Hierarchy

This is the core schema. All five WBS levels are defined here with structural enforcement.

**Files:**
- Create: `vocab/node.cue`
- Create: `vocab/node_test.cue`

**Step 1: Write node definitions**

```cue
// vocab/node.cue
//
// Five-level WBS hierarchy: Portfolio → Project → Phase → Deliverable → Task
// Each level is a distinct type with level-appropriate fields.
// Struct-as-set pattern (from quicue.ca) for tags, dependencies, and @type.
package vocab

// Common fields embedded in all WBS levels
#WBSCommon: {
	name:         string
	description:  string
	status:       #Status
	priority?:    #Priority
	tags?:        {[string]: true}  // struct-as-set
	depends_on?:  {[string]: true}  // cross-item dependencies
	effort?:      #Effort
	schedule?:    #Schedule
	assigned_to?: #Assignment
	"@type"?:     {[string]: true}  // semantic work type tags
}

// Level 1: Portfolio — top-level container
#Portfolio: #WBSCommon & {
	projects: {[Name=string]: #Project & {name: Name}}
}

// Level 2: Project — a coherent body of work
#Project: #WBSCommon & {
	repo?:   string
	remote?: string
	domain?: string
	team?:   [...string]
	phases:  {[Name=string]: #Phase & {name: Name}}
}

// Level 3: Phase — a logical grouping within a project
#Phase: #WBSCommon & {
	deliverables: {[Name=string]: #Deliverable & {name: Name}}
	gate?:        #GateCondition
}

// Level 4: Deliverable — a verifiable outcome
#Deliverable: #WBSCommon & {
	tasks:        {[Name=string]: #Task & {name: Name}}
	verification: #Verification
}

// Level 5: Task — atomic work unit (leaf node)
#Task: #WBSCommon & {
	verification?: #Verification
}
```

**Step 2: Write test with a small portfolio**

```cue
// vocab/node_test.cue
package vocab

_testPortfolio: #Portfolio & {
	name:        "test-portfolio"
	description: "Test portfolio for validation"
	status:      "in_progress"

	projects: {
		"alpha": {
			name:        "alpha"
			description: "Alpha project"
			status:      "in_progress"
			repo:        "git@example.com:alpha.git"
			team:        ["mthdn"]

			phases: {
				"phase-1": {
					name:        "phase-1"
					description: "First phase"
					status:      "done"

					deliverables: {
						"setup": {
							name:        "setup"
							description: "Initial setup"
							status:      "done"
							effort: {t_shirt: "S"}
							verification: {
								acceptance_criteria: "Repository initialized"
								command:             "test -d .git"
								automated:           true
							}

							tasks: {
								"init-repo": {
									name:        "init-repo"
									description: "Initialize git repository"
									status:      "done"
									effort: {estimated_hours: 1, actual_hours: 0.5}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
				"phase-2": {
					name:        "phase-2"
					description: "Second phase"
					status:      "not_started"
					depends_on:  {"phase-1": true}

					deliverables: {
						"feature-a": {
							name:        "feature-a"
							description: "Build feature A"
							status:      "not_started"
							"@type":     {Feature: true}
							effort: {t_shirt: "L", story_points: 8}
							verification: {
								acceptance_criteria: "Feature A works end to end"
							}

							tasks: {
								"design": {
									name:        "design"
									description: "Design feature A"
									status:      "not_started"
									effort: {estimated_hours: 4}
								}
								"implement": {
									name:        "implement"
									description: "Implement feature A"
									status:      "not_started"
									depends_on:  {"design": true}
									effort: {estimated_hours: 8}
								}
							}
						}
					}
				}
			}
		}
	}
}
```

**Step 3: Run cue vet**

```bash
cue vet ./vocab/
```

Expected: no errors.

**Step 4: Commit**

```bash
git add vocab/node.cue vocab/node_test.cue
git commit -m "Add 5-level WBS hierarchy: Portfolio/Project/Phase/Deliverable/Task"
```

---

### Task 7: examples/demo/portfolio.cue — Minimal Working Example

A small 2-project portfolio that exercises all features: dependencies, effort, schedule, assignments, verification.

**Files:**
- Create: `examples/demo/portfolio.cue`

**Step 1: Write demo portfolio**

```cue
// examples/demo/portfolio.cue
//
// Minimal 2-project portfolio demonstrating all WBS features.
package demo

import "wbs-cue/vocab"

portfolio: vocab.#Portfolio & {
	name:        "demo-portfolio"
	description: "Demonstration portfolio with 2 projects"
	status:      "in_progress"

	projects: {
		"website": {
			name:        "website"
			description: "Company website redesign"
			status:      "in_progress"
			repo:        "git@example.com:website.git"
			domain:      "example.com"
			team:        ["alice", "bob"]

			phases: {
				"design": {
					name:        "design"
					description: "UX/UI design phase"
					status:      "done"
					schedule: {
						start_date: "2026-01-01"
						end_date:   "2026-01-31"
						actual_start: "2026-01-02"
						actual_end:   "2026-01-28"
					}

					deliverables: {
						"wireframes": {
							name:        "wireframes"
							description: "Page wireframes for all routes"
							status:      "done"
							"@type":     {Feature: true, Documentation: true}
							effort: {estimated_hours: 16, actual_hours: 14}
							assigned_to: {person: "alice", role: "designer"}
							verification: {
								acceptance_criteria: "All 5 pages have approved wireframes"
								automated: false
							}

							tasks: {
								"homepage": {
									name:        "homepage"
									description: "Homepage wireframe"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 3}
									assigned_to: {person: "alice"}
								}
								"about": {
									name:        "about"
									description: "About page wireframe"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 4}
									assigned_to: {person: "alice"}
								}
								"contact": {
									name:        "contact"
									description: "Contact page wireframe"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 3}
									assigned_to: {person: "alice"}
								}
								"blog": {
									name:        "blog"
									description: "Blog listing wireframe"
									status:      "done"
									effort: {estimated_hours: 2, actual_hours: 2}
									assigned_to: {person: "alice"}
								}
								"blog-post": {
									name:        "blog-post"
									description: "Blog post wireframe"
									status:      "done"
									effort: {estimated_hours: 2, actual_hours: 2}
									assigned_to: {person: "alice"}
								}
							}
						}
					}
				}
				"development": {
					name:        "development"
					description: "Frontend + backend implementation"
					status:      "in_progress"
					depends_on:  {"design": true}
					schedule: {
						start_date: "2026-02-01"
						end_date:   "2026-03-15"
						deadline:   "2026-03-31"
						actual_start: "2026-02-03"
					}

					deliverables: {
						"frontend": {
							name:        "frontend"
							description: "React frontend implementation"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {estimated_hours: 40, actual_hours: 20}
							assigned_to: {person: "bob", role: "developer"}
							verification: {
								acceptance_criteria: "All pages render, lighthouse score > 90"
								command:             "npm run test && npm run lighthouse"
								automated: true
							}

							tasks: {
								"setup": {
									name:        "setup"
									description: "Project scaffolding"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 3}
									assigned_to: {person: "bob"}
								}
								"components": {
									name:        "components"
									description: "Shared UI components"
									status:      "done"
									depends_on:  {"setup": true}
									effort: {estimated_hours: 16, actual_hours: 12}
									assigned_to: {person: "bob"}
								}
								"pages": {
									name:        "pages"
									description: "Route page implementations"
									status:      "in_progress"
									depends_on:  {"components": true}
									effort: {estimated_hours: 16, actual_hours: 5}
									assigned_to: {person: "bob"}
								}
								"integration": {
									name:        "integration"
									description: "API integration"
									status:      "not_started"
									depends_on:  {"pages": true}
									effort: {estimated_hours: 4}
									assigned_to: {person: "bob"}
								}
							}
						}
						"backend-api": {
							name:        "backend-api"
							description: "REST API implementation"
							status:      "blocked"
							"@type":     {Feature: true, Infrastructure: true}
							effort: {estimated_hours: 24}
							assigned_to: {person: "bob", role: "developer"}
							depends_on:  {"frontend": true}
							verification: {
								acceptance_criteria: "All endpoints return correct data, 100% test coverage"
								command:             "pytest --cov"
								automated: true
							}

							tasks: {
								"schema": {
									name:        "schema"
									description: "Database schema design"
									status:      "not_started"
									effort: {estimated_hours: 4}
								}
								"endpoints": {
									name:        "endpoints"
									description: "API endpoint implementation"
									status:      "not_started"
									depends_on:  {"schema": true}
									effort: {estimated_hours: 16}
								}
								"deploy": {
									name:        "deploy"
									description: "API deployment to staging"
									status:      "not_started"
									depends_on:  {"endpoints": true}
									effort: {estimated_hours: 4}
								}
							}
						}
					}
				}
				"launch": {
					name:        "launch"
					description: "Go-live preparation and launch"
					status:      "not_started"
					depends_on:  {"development": true}
					schedule: {
						deadline: "2026-03-31"
					}
					gate: {
						type: "manual_approval"
						condition: "All development deliverables verified"
					}

					deliverables: {
						"qa": {
							name:        "qa"
							description: "QA testing and bug fixes"
							status:      "not_started"
							effort: {estimated_hours: 16}
							verification: {
								acceptance_criteria: "Zero P0/P1 bugs open"
							}

							tasks: {
								"test-plan": {
									name:        "test-plan"
									description: "Write QA test plan"
									status:      "not_started"
									effort: {estimated_hours: 4}
								}
								"execute": {
									name:        "execute"
									description: "Execute test plan"
									status:      "not_started"
									depends_on:  {"test-plan": true}
									effort: {estimated_hours: 8}
								}
								"fix-bugs": {
									name:        "fix-bugs"
									description: "Fix discovered bugs"
									status:      "not_started"
									depends_on:  {"execute": true}
									effort: {estimated_hours: 4}
								}
							}
						}
						"go-live": {
							name:        "go-live"
							description: "Production deployment"
							status:      "not_started"
							depends_on:  {"qa": true}
							effort: {estimated_hours: 4}
							verification: {
								acceptance_criteria: "Site live at example.com with zero errors"
								command:             "curl -sf https://example.com/ > /dev/null"
								automated: true
							}

							tasks: {
								"dns": {
									name:        "dns"
									description: "DNS cutover"
									status:      "not_started"
									effort: {estimated_hours: 1}
								}
								"deploy-prod": {
									name:        "deploy-prod"
									description: "Production deploy"
									status:      "not_started"
									depends_on:  {"dns": true}
									effort: {estimated_hours: 2}
								}
								"verify": {
									name:        "verify"
									description: "Post-deploy verification"
									status:      "not_started"
									depends_on:  {"deploy-prod": true}
									effort: {estimated_hours: 1}
								}
							}
						}
					}
				}
			}
		}
		"infra": {
			name:        "infra"
			description: "Infrastructure automation"
			status:      "in_progress"
			repo:        "git@example.com:infra.git"
			team:        ["charlie"]

			phases: {
				"monitoring": {
					name:        "monitoring"
					description: "Set up monitoring stack"
					status:      "in_progress"

					deliverables: {
						"prometheus": {
							name:        "prometheus"
							description: "Prometheus + Grafana deployment"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {estimated_hours: 8, actual_hours: 10}
							assigned_to: {person: "charlie"}
							verification: {
								acceptance_criteria: "Prometheus scraping all targets"
								command:             "curl -sf http://prometheus:9090/-/healthy"
								automated: true
							}

							tasks: {
								"install": {
									name:        "install"
									description: "Install Prometheus"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 6}
									assigned_to: {person: "charlie"}
								}
								"dashboards": {
									name:        "dashboards"
									description: "Create Grafana dashboards"
									status:      "done"
									depends_on:  {"install": true}
									effort: {estimated_hours: 4, actual_hours: 4}
									assigned_to: {person: "charlie"}
								}
							}
						}
						"alerting": {
							name:        "alerting"
							description: "Alert rules and PagerDuty integration"
							status:      "in_progress"
							"@type":     {Infrastructure: true}
							depends_on:  {"prometheus": true}
							effort: {estimated_hours: 8, actual_hours: 2}
							assigned_to: {person: "charlie"}
							verification: {
								acceptance_criteria: "Alerts fire for CPU > 90%, disk > 80%"
								automated: false
							}

							tasks: {
								"rules": {
									name:        "rules"
									description: "Define alert rules"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 2}
									assigned_to: {person: "charlie"}
								}
								"pagerduty": {
									name:        "pagerduty"
									description: "PagerDuty webhook integration"
									status:      "not_started"
									depends_on:  {"rules": true}
									effort: {estimated_hours: 4}
									assigned_to: {person: "charlie"}
								}
							}
						}
					}
				}
			}
		}
	}
}
```

**Step 2: Run cue vet**

```bash
cue vet ./examples/demo/
```

Expected: no errors.

**Step 3: Commit**

```bash
git add examples/demo/portfolio.cue
git commit -m "Add demo portfolio with 2 projects for validation"
```

---

### Task 8: patterns/graph.cue — WBS → InfraGraph Adapter

The critical bridge: flatten the 5-level hierarchy into a flat map and feed it to quicue.ca's `#InfraGraph`.

**Files:**
- Create: `patterns/graph.cue`
- Create: `examples/demo/graph_test.cue`

**Step 1: Write the graph adapter**

```cue
// patterns/graph.cue
//
// Flatten WBS hierarchy into a flat resource map suitable for
// quicue.ca's #InfraGraph. Each WBS item gets a hierarchical ID
// (e.g., "website/development/frontend/components") and its
// depends_on references are qualified to the same namespace.
package patterns

import (
	"wbs-cue/vocab"
	"quicue.ca/patterns:qcpatterns"
)

// #Flatten — Convert a Portfolio into a flat map of graph-ready nodes.
// Each node has: name, @type, depends_on (qualified), plus WBS metadata.
#Flatten: {
	Input: vocab.#Portfolio

	// Output: flat map keyed by hierarchical ID
	nodes: {
		// Portfolio level
		(Input.name): {
			name:   Input.name
			"@type": {WBSPortfolio: true} & (*Input["@type"] | {})
			if Input.depends_on != _|_ {depends_on: Input.depends_on}
		}

		for pname, proj in Input.projects {
			// Project level
			(pname): {
				name:   pname
				"@type": {WBSProject: true} & (*proj["@type"] | {})
				depends_on: {(Input.name): true}
			}

			for phname, phase in proj.phases {
				let _phaseID = "\(pname)/\(phname)"

				// Phase level
				(_phaseID): {
					name:   _phaseID
					"@type": {WBSPhase: true} & (*phase["@type"] | {})
					depends_on: {
						(pname): true
						// Phase-to-phase dependencies (qualified)
						if phase.depends_on != _|_ {
							for dep, _ in phase.depends_on {
								"\(pname)/\(dep)": true
							}
						}
					}
				}

				for dname, deliv in phase.deliverables {
					let _delivID = "\(pname)/\(phname)/\(dname)"

					// Deliverable level
					(_delivID): {
						name:   _delivID
						"@type": {WBSDeliverable: true} & (*deliv["@type"] | {})
						depends_on: {
							(_phaseID): true
							if deliv.depends_on != _|_ {
								for dep, _ in deliv.depends_on {
									"\(pname)/\(phname)/\(dep)": true
								}
							}
						}
						if deliv.effort != _|_ {_effort: deliv.effort}
						if deliv.assigned_to != _|_ {_assigned: deliv.assigned_to}
						_status: deliv.status
					}

					for tname, task in deliv.tasks {
						let _taskID = "\(pname)/\(phname)/\(dname)/\(tname)"

						// Task level
						(_taskID): {
							name:   _taskID
							"@type": {WBSTask: true} & (*task["@type"] | {})
							depends_on: {
								(_delivID): true
								if task.depends_on != _|_ {
									for dep, _ in task.depends_on {
										"\(pname)/\(phname)/\(dname)/\(dep)": true
									}
								}
							}
							if task.effort != _|_ {_effort: task.effort}
							if task.assigned_to != _|_ {_assigned: task.assigned_to}
							_status: task.status
						}
					}
				}
			}
		}
	}
}

// #WBSGraph — Full graph analysis of a WBS portfolio.
// Wraps #Flatten + quicue.ca #InfraGraph.
#WBSGraph: {
	Input: vocab.#Portfolio

	_flat: #Flatten & {"Input": Input}

	graph: qcpatterns.#InfraGraph & {"Input": _flat.nodes}

	// Convenience accessors
	resources: graph.resources
	topology:  graph.topology
	roots:     graph.roots
	leaves:    graph.leaves
	valid:     graph.valid
}

// #WBSImpact — What breaks if item X slips?
#WBSImpact: {
	Graph:  #WBSGraph
	Target: string

	_impact: qcpatterns.#ImpactQuery & {
		"Graph":  Graph.graph
		"Target": Target
	}

	affected:       _impact.affected
	affected_count: _impact.affected_count
}

// #WBSCriticality — Rank items by how many things depend on them
#WBSCriticality: {
	Graph: #WBSGraph

	_crit: qcpatterns.#CriticalityRank & {"Graph": Graph.graph}
	ranked: _crit.ranked
}

// #WBSMetrics — Summary graph statistics
#WBSMetrics: {
	Graph: #WBSGraph

	_metrics: qcpatterns.#GraphMetrics & {"Graph": Graph.graph}

	total_items:   _metrics.total_resources
	root_count:    _metrics.root_count
	leaf_count:    _metrics.leaf_count
	max_depth:     _metrics.max_depth
	total_edges:   _metrics.total_edges
}
```

**Step 2: Write graph test using demo portfolio**

```cue
// examples/demo/graph_test.cue
package demo

import "wbs-cue/patterns"

// Build the graph from the demo portfolio
_graph: patterns.#WBSGraph & {Input: portfolio}

// Verify graph is valid (all dependency references resolve)
_graphValid: true & _graph.valid

// Test impact: if "website/development/frontend" slips, what's affected?
_impact: patterns.#WBSImpact & {
	Graph:  _graph
	Target: "website/development/frontend"
}

// Test metrics
_metrics: patterns.#WBSMetrics & {Graph: _graph}
```

**Step 3: Run cue vet**

```bash
cue vet ./examples/demo/
```

Expected: no errors. If there are import resolution issues with the vendored quicue.ca, fix the import paths.

**Step 4: Test graph export**

```bash
cue export ./examples/demo/ -e _metrics --out json
```

Expected: JSON with total_items, root_count, leaf_count, max_depth, total_edges.

**Step 5: Commit**

```bash
git add patterns/graph.cue examples/demo/graph_test.cue
git commit -m "Add WBS graph adapter wrapping quicue.ca InfraGraph"
```

---

### Task 9: patterns/rollup.cue — Status + Effort Rollup

Aggregate status counts and effort hours up the hierarchy.

**Files:**
- Create: `patterns/rollup.cue`
- Create: `examples/demo/rollup_test.cue`

**Step 1: Write rollup patterns**

```cue
// patterns/rollup.cue
//
// Status and effort rollup computations.
// Aggregates leaf-level data up through the WBS hierarchy.
package patterns

import (
	"wbs-cue/vocab"
)

// #StatusRollup — Count items by status at every level
#StatusRollup: {
	Input: vocab.#Portfolio

	projects: {
		for pname, proj in Input.projects {
			(pname): {
				// Collect all leaf statuses (tasks)
				_allStatuses: [
					for _, phase in proj.phases
					for _, deliv in phase.deliverables
					for _, task in deliv.tasks {task.status},
				]

				total:       len(_allStatuses)
				done:        len([for s in _allStatuses if s == "done" {s}])
				in_progress: len([for s in _allStatuses if s == "in_progress" {s}])
				blocked:     len([for s in _allStatuses if s == "blocked" {s}])
				not_started: len([for s in _allStatuses if s == "not_started" {s}])
				cancelled:   len([for s in _allStatuses if s == "cancelled" {s}])

				let _countable = total - cancelled
				pct_complete: [
					if _countable > 0 {(done * 100) / _countable},
					0,
				][0]
				health: vocab.#Health & [
					if pct_complete == 100 {"completed"},
					if blocked > 0 {"off_track"},
					if pct_complete >= 50 {"on_track"},
					"at_risk",
				][0]

				phases: {
					for phname, phase in proj.phases {
						(phname): {
							_phaseStatuses: [
								for _, deliv in phase.deliverables
								for _, task in deliv.tasks {task.status},
							]
							total:       len(_phaseStatuses)
							done:        len([for s in _phaseStatuses if s == "done" {s}])
							in_progress: len([for s in _phaseStatuses if s == "in_progress" {s}])
							blocked:     len([for s in _phaseStatuses if s == "blocked" {s}])
							not_started: len([for s in _phaseStatuses if s == "not_started" {s}])
							let _c = total - len([for s in _phaseStatuses if s == "cancelled" {s}])
							pct_complete: [if _c > 0 {(done * 100) / _c}, 0][0]
						}
					}
				}
			}
		}
	}

	// Portfolio-wide rollup
	_portfolioStatuses: [
		for _, proj in Input.projects
		for _, phase in proj.phases
		for _, deliv in phase.deliverables
		for _, task in deliv.tasks {task.status},
	]
	portfolio: {
		total:       len(_portfolioStatuses)
		done:        len([for s in _portfolioStatuses if s == "done" {s}])
		in_progress: len([for s in _portfolioStatuses if s == "in_progress" {s}])
		blocked:     len([for s in _portfolioStatuses if s == "blocked" {s}])
		not_started: len([for s in _portfolioStatuses if s == "not_started" {s}])
		cancelled:   len([for s in _portfolioStatuses if s == "cancelled" {s}])
		let _c = total - cancelled
		pct_complete: [if _c > 0 {(done * 100) / _c}, 0][0]
		health: vocab.#Health & [
			if pct_complete == 100 {"completed"},
			if blocked > 0 {"off_track"},
			if pct_complete >= 50 {"on_track"},
			"at_risk",
		][0]
	}
}

// #EffortRollup — Sum effort hours up the hierarchy
#EffortRollup: {
	Input: vocab.#Portfolio

	projects: {
		for pname, proj in Input.projects {
			(pname): {
				_efforts: [
					for _, phase in proj.phases
					for _, deliv in phase.deliverables
					for _, task in deliv.tasks
					if task.effort != _|_ {task.effort},
				]
				estimated_hours: [
					for e in _efforts if e.estimated_hours != _|_ {e.estimated_hours},
				]
				actual_hours: [
					for e in _efforts if e.actual_hours != _|_ {e.actual_hours},
				]
				_est: {
					_vals: estimated_hours
					sum: [if len(_vals) > 0 {
						// CUE doesn't have a native sum, so we compute via list comprehension
						// For now, use a manual approach
						_vals[0]
						// Note: CUE sum requires list.Sum or manual reduction
					}, 0][0]
				}
			}
		}
	}
}
```

Note to implementer: CUE doesn't have `list.Sum`. For effort rollup, you may need to compute sums using `math.Add` with a fold pattern, or export the raw arrays and sum externally. Alternatively, restructure to accumulate sums via struct comprehensions. Adjust as needed during implementation — the status rollup (counts) works cleanly with `len()`.

**Step 2: Write rollup test**

```cue
// examples/demo/rollup_test.cue
package demo

import "wbs-cue/patterns"

rollup: patterns.#StatusRollup & {Input: portfolio}
```

**Step 3: Run cue vet and export**

```bash
cue vet ./examples/demo/
cue export ./examples/demo/ -e rollup.portfolio --out json
```

Expected: JSON with total, done, in_progress, blocked, not_started, pct_complete, health.

**Step 4: Commit**

```bash
git add patterns/rollup.cue examples/demo/rollup_test.cue
git commit -m "Add status and effort rollup patterns"
```

---

### Task 10: patterns/critical_path.cue — Critical Path Analysis

Forward/backward pass through the dependency graph to find the critical path (longest chain by effort).

**Files:**
- Create: `patterns/critical_path.cue`
- Create: `examples/demo/critical_path_test.cue`

**Step 1: Write critical path pattern**

```cue
// patterns/critical_path.cue
//
// Critical path analysis via forward pass through the WBS dependency graph.
// Uses graph depth + effort to identify the longest chain and slack.
//
// NOTE: Full backward pass (latest start, float) requires date arithmetic
// that CUE doesn't natively support. This implementation computes:
// - Effort-weighted depth (forward pass)
// - Items on the longest chain (critical items)
// - Total critical path duration
// For full CPM scheduling, export the graph and compute in Python.
package patterns

import (
	"list"
	"wbs-cue/vocab"
)

// #CriticalPath — Find the longest effort-weighted chain
#CriticalPath: {
	Graph: #WBSGraph

	// For each leaf task, compute cumulative effort along its path
	// Critical path = path with maximum cumulative effort

	// Collect all items with their effort and depth
	_items: {
		for rname, r in Graph.resources {
			(rname): {
				name:  rname
				depth: r._depth
				effort_hours: [
					if r._effort != _|_ && r._effort.estimated_hours != _|_ {r._effort.estimated_hours},
					if r._effort != _|_ && r._effort.t_shirt != _|_ {
						{XS: 2, S: 4, M: 8, L: 16, XL: 32}[r._effort.t_shirt]
					},
					0,
				][0]
				path: r._path
			}
		}
	}

	// For each leaf, sum effort along its path
	_leafPaths: [
		for rname, _ in Graph.leaves {
			let _path = _items[rname].path
			name: rname
			path: _path
			total_effort: list.Sum([for p in _path {_items[p].effort_hours}])
		},
	]

	// Sort by total effort descending — first entry is the critical path
	_sorted: list.Sort(_leafPaths, {x: {}, y: {}, less: x.total_effort > y.total_effort})

	// Critical path (longest chain by effort)
	critical_path: [
		if len(_sorted) > 0 {_sorted[0].path},
		[],
	][0]

	total_duration: [
		if len(_sorted) > 0 {_sorted[0].total_effort},
		0,
	][0]

	// All items on the critical path
	_critSet: {for _, p in critical_path {(p): true}}

	items: {
		for rname, item in _items {
			(rname): {
				name:             item.name
				effort_hours:     item.effort_hours
				on_critical_path: _critSet[rname] != _|_
			}
		}
	}

	// Bottleneck: item on critical path with most dependents
	_critWithDeps: [
		for p in critical_path {
			name:       p
			dependents: len([for k, _ in Graph.graph.dependents[p] {k}])
		},
	]
	_sortedCrit: list.Sort(_critWithDeps, {x: {}, y: {}, less: x.dependents > y.dependents})
	bottleneck: [
		if len(_sortedCrit) > 0 {_sortedCrit[0].name},
		"",
	][0]
}
```

**Step 2: Write test**

```cue
// examples/demo/critical_path_test.cue
package demo

import "wbs-cue/patterns"

_graph: patterns.#WBSGraph & {Input: portfolio}
critical_path: patterns.#CriticalPath & {Graph: _graph}
```

**Step 3: Run and export**

```bash
cue vet ./examples/demo/
cue export ./examples/demo/ -e critical_path --out json 2>&1 | head -30
```

Expected: JSON with critical_path array, total_duration, bottleneck.

**Step 4: Commit**

```bash
git add patterns/critical_path.cue examples/demo/critical_path_test.cue
git commit -m "Add critical path analysis via effort-weighted forward pass"
```

---

### Task 11: patterns/risk.cue — Risk, SPOF, Blocking Chains

**Files:**
- Create: `patterns/risk.cue`
- Create: `examples/demo/risk_test.cue`

**Step 1: Write risk patterns**

```cue
// patterns/risk.cue
//
// Risk analysis: SPOF detection, blocking chains, person bottlenecks.
package patterns

import (
	"list"
	"quicue.ca/patterns:qcpatterns"
)

// #WBSRisk — Comprehensive risk analysis
#WBSRisk: {
	Graph: #WBSGraph

	_spof: qcpatterns.#SinglePointsOfFailure & {"Graph": Graph.graph}
	_risk: qcpatterns.#RiskScore & {"Graph": Graph.graph}

	// Items ranked by risk score (blast radius)
	risk_ranked: _risk.ranked

	// Single points of failure
	spof_items: [for s in _spof.risks {s.name}]

	// Person bottleneck detection
	// Collect all assignments and count critical items per person
	_personItems: {
		for rname, r in Graph.resources {
			if r._assigned != _|_ && r._assigned.person != _|_ {
				(r._assigned.person): (rname): true
			}
		}
	}

	person_load: {
		for person, items in _personItems {
			(person): {
				total_items: len([for k, _ in items {k}])
				items: [for k, _ in items {k}]
				// Check how many of their items are blocking others
				blocking_count: len([
					for rname, _ in items
					if len([for k, _ in Graph.graph.dependents[rname] {k}]) > 0 {rname},
				])
			}
		}
	}

	// Blocking chains: find the longest blocked→blocking sequences
	_blockedItems: {
		for rname, r in Graph.resources {
			if r._status != _|_ && r._status == "blocked" {
				(rname): r
			}
		}
	}

	blocked_items: [for rname, _ in _blockedItems {rname}]

	// Summary
	summary: {
		total_items:   len(Graph.resources)
		spof_count:    len(spof_items)
		blocked_count: len(blocked_items)
		persons:       len([for k, _ in _personItems {k}])
	}
}
```

**Step 2: Write test**

```cue
// examples/demo/risk_test.cue
package demo

import "wbs-cue/patterns"

_graph: patterns.#WBSGraph & {Input: portfolio}
risk: patterns.#WBSRisk & {Graph: _graph}
```

**Step 3: Run and export**

```bash
cue vet ./examples/demo/
cue export ./examples/demo/ -e risk.summary --out json
cue export ./examples/demo/ -e risk.person_load --out json
```

**Step 4: Commit**

```bash
git add patterns/risk.cue examples/demo/risk_test.cue
git commit -m "Add risk analysis: SPOF, person bottlenecks, blocking items"
```

---

### Task 12: patterns/burndown.cue — Burndown Data

**Files:**
- Create: `patterns/burndown.cue`

**Step 1: Write burndown pattern**

```cue
// patterns/burndown.cue
//
// Burndown data: count completed items and remaining effort over time.
// Since CUE doesn't have date arithmetic, this produces raw data
// suitable for charting externally.
package patterns

import (
	"list"
	"wbs-cue/vocab"
)

// #BurndownData — Time-series completion data
#BurndownData: {
	Input: vocab.#Portfolio

	// Collect all tasks with completion dates
	_completed: list.Sort([
		for _, proj in Input.projects
		for _, phase in proj.phases
		for _, deliv in phase.deliverables
		for tname, task in deliv.tasks
		if task.status == "done"
		if task.schedule != _|_
		if task.schedule.actual_end != _|_ {
			date: task.schedule.actual_end
			name: tname
			effort: [
				if task.effort != _|_ && task.effort.actual_hours != _|_ {task.effort.actual_hours},
				if task.effort != _|_ && task.effort.estimated_hours != _|_ {task.effort.estimated_hours},
				0,
			][0]
		},
	], {x: {}, y: {}, less: x.date < y.date})

	// Total task count
	_totalTasks: len([
		for _, proj in Input.projects
		for _, phase in proj.phases
		for _, deliv in phase.deliverables
		for _, task in deliv.tasks {task},
	])

	// Build time series
	series: [
		for i, c in _completed {
			date:             c.date
			completed_item:   c.name
			completed_count:  i + 1
			remaining_count:  _totalTasks - (i + 1)
		},
	]

	total_tasks:     _totalTasks
	completed_tasks: len(_completed)
	remaining_tasks: _totalTasks - len(_completed)
}
```

**Step 2: Run cue vet**

```bash
cue vet ./patterns/
```

**Step 3: Commit**

```bash
git add patterns/burndown.cue
git commit -m "Add burndown time-series data pattern"
```

---

### Task 13: patterns/milestones.cue — Milestone Tracking

**Files:**
- Create: `patterns/milestones.cue`

**Step 1: Write milestone pattern**

```cue
// patterns/milestones.cue
//
// Milestone tracking: phases with deadlines, their status, and blockers.
package patterns

import "wbs-cue/vocab"

// #MilestoneTracker — Track phase deadlines and health
#MilestoneTracker: {
	Input:    vocab.#Portfolio
	AsOfDate: string & =~"^\\d{4}-\\d{2}-\\d{2}$" // today's date for comparison

	milestones: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		if phase.schedule != _|_
		if phase.schedule.deadline != _|_ {
			project:  pname
			phase:    phname
			name:     phase.name
			deadline: phase.schedule.deadline
			status:   phase.status

			// Overdue if deadline < AsOfDate and not done
			overdue: phase.schedule.deadline < AsOfDate && phase.status != "done"

			health: vocab.#Health & [
				if phase.status == "done" {"completed"},
				if phase.schedule.deadline < AsOfDate && phase.status != "done" {"off_track"},
				"on_track",
			][0]
		},
	]

	overdue: [for m in milestones if m.overdue {"\(m.project)/\(m.phase)"}]
}
```

**Step 2: Run cue vet**

```bash
cue vet ./patterns/
```

**Step 3: Commit**

```bash
git add patterns/milestones.cue
git commit -m "Add milestone tracking with deadline health"
```

---

### Task 14: projections/resource.cue — WBS → #Resource Bridge

The critical adapter that unlocks all quicue.ca export formats.

**Files:**
- Create: `projections/resource.cue`

**Step 1: Write resource projection**

```cue
// projections/resource.cue
//
// Project WBS nodes into quicue.ca #Resource format.
// This bridge unlocks all existing quicue.ca exports.
package projections

import (
	"wbs-cue/vocab"
	"wbs-cue/patterns"
	qcvocab "quicue.ca/vocab"
)

// #ToResource — Convert WBS portfolio to quicue.ca resources
#ToResource: {
	Input: vocab.#Portfolio

	_flat: patterns.#Flatten & {"Input": Input}

	resources: {
		for rname, node in _flat.nodes {
			(rname): qcvocab.#Resource & {
				name:        rname
				"@type":     node["@type"]
				description: *node.description | rname
				if node.depends_on != _|_ {depends_on: node.depends_on}
				if node.tags != _|_ {tags: node.tags}
			}
		}
	}
}
```

**Step 2: Run cue vet**

```bash
cue vet ./projections/
```

Note: This may require adjusting imports if vendored paths differ. Fix as needed.

**Step 3: Commit**

```bash
git add projections/resource.cue
git commit -m "Add WBS-to-Resource bridge for quicue.ca export compatibility"
```

---

### Task 15: projections/toon.cue — Token-Efficient Export

**Files:**
- Create: `projections/toon.cue`

**Step 1: Write TOON projection**

```cue
// projections/toon.cue
//
// TOON (Token Oriented Object Notation) export for WBS data.
// Columnar format with ~55% token reduction vs JSON.
package projections

import (
	"strings"
	"wbs-cue/vocab"
)

// #ToTOON — Token-efficient WBS export
#ToTOON: {
	Input: vocab.#Portfolio

	_rows: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks {
			"\(pname)|\(phname)|\(dname)|\(tname)|\(task.status)|\(*task.priority | "-")|\(*task.assigned_to.person | "-")|\([if task.effort != _|_ && task.effort.estimated_hours != _|_ {"\(task.effort.estimated_hours)"}, "-"][0])|\([if task.effort != _|_ && task.effort.actual_hours != _|_ {"\(task.effort.actual_hours)"}, "-"][0])"
		},
	]

	output: strings.Join([
		"# WBS TOON Export: \(Input.name)",
		"project|phase|deliverable|task|status|priority|assignee|est_hrs|act_hrs",
		strings.Join(_rows, "\n"),
	], "\n")
}
```

**Step 2: Run cue vet**

```bash
cue vet ./projections/
```

**Step 3: Commit**

```bash
git add projections/toon.cue
git commit -m "Add TOON token-efficient WBS export"
```

---

### Task 16: projections/gantt.cue — Mermaid Gantt Chart

**Files:**
- Create: `projections/gantt.cue`

**Step 1: Write Gantt projection**

```cue
// projections/gantt.cue
//
// Generate Mermaid Gantt chart syntax from WBS data.
package projections

import (
	"strings"
	"wbs-cue/vocab"
)

// Status to Mermaid state mapping
_statusMap: {
	not_started: ""
	in_progress: "active,"
	done:        "done,"
	blocked:     "crit,"
	cancelled:   "done,"
}

// #ToMermaidGantt — Mermaid gantt chart syntax
#ToMermaidGantt: {
	Input: vocab.#Portfolio

	_sections: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases {
			let _tasks = [
				for dname, deliv in phase.deliverables
				for tname, task in deliv.tasks {
					let _state = _statusMap[task.status]
					let _id = "\(pname)-\(phname)-\(dname)-\(tname)"
					// Duration from estimated hours, default 1d
					let _dur = [
						if task.effort != _|_ && task.effort.estimated_hours != _|_ {
							"\(task.effort.estimated_hours)h"
						},
						"8h",
					][0]
					let _deps = [
						if task.depends_on != _|_ {
							strings.Join([
								for dep, _ in task.depends_on {
									"\(pname)-\(phname)-\(dname)-\(dep)"
								},
							], ", ")
						},
						"",
					][0]
					// Mermaid task line
					[
						if _deps != "" {
							"    \(tname) :\(_state) \(_id), after \(_deps), \(_dur)"
						},
						"    \(tname) :\(_state) \(_id), \(_dur)",
					][0]
				},
			]
			"    section \(pname) / \(phname)\n" + strings.Join(_tasks, "\n")
		},
	]

	output: strings.Join([
		"gantt",
		"    title \(Input.name)",
		"    dateFormat YYYY-MM-DD",
		"    axisFormat %m/%d",
		strings.Join(_sections, "\n"),
	], "\n")
}
```

**Step 2: Run cue vet**

```bash
cue vet ./projections/
```

**Step 3: Commit**

```bash
git add projections/gantt.cue
git commit -m "Add Mermaid Gantt chart projection"
```

---

### Task 17: projections/csv.cue — CSV Spreadsheet Export

**Files:**
- Create: `projections/csv.cue`

**Step 1: Write CSV projection**

```cue
// projections/csv.cue
//
// Flat CSV export for spreadsheet consumption.
package projections

import (
	"strings"
	"wbs-cue/vocab"
)

#ToCSV: {
	Input: vocab.#Portfolio

	header: "project,phase,deliverable,task,status,priority,assignee,team,est_hours,actual_hours,t_shirt,story_points,deadline"

	_rows: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks {
			strings.Join([
				pname, phname, dname, tname,
				task.status,
				*task.priority | "",
				[if task.assigned_to != _|_ && task.assigned_to.person != _|_ {task.assigned_to.person}, ""][0],
				[if task.assigned_to != _|_ && task.assigned_to.team != _|_ {task.assigned_to.team}, ""][0],
				[if task.effort != _|_ && task.effort.estimated_hours != _|_ {"\(task.effort.estimated_hours)"}, ""][0],
				[if task.effort != _|_ && task.effort.actual_hours != _|_ {"\(task.effort.actual_hours)"}, ""][0],
				[if task.effort != _|_ && task.effort.t_shirt != _|_ {task.effort.t_shirt}, ""][0],
				[if task.effort != _|_ && task.effort.story_points != _|_ {"\(task.effort.story_points)"}, ""][0],
				[if task.schedule != _|_ && task.schedule.deadline != _|_ {task.schedule.deadline}, ""][0],
			], ",")
		},
	]

	output: header + "\n" + strings.Join(_rows, "\n")
}
```

**Step 2: Run cue vet and commit**

```bash
cue vet ./projections/
git add projections/csv.cue
git commit -m "Add CSV spreadsheet export projection"
```

---

### Task 18: projections/jsonld.cue — JSON-LD Semantic Web Export

**Files:**
- Create: `projections/jsonld.cue`

**Step 1: Write JSON-LD projection**

```cue
// projections/jsonld.cue
//
// JSON-LD export with WBS ontology terms.
package projections

import "wbs-cue/vocab"

#ToJSONLD: {
	Input: vocab.#Portfolio

	output: {
		"@context": {
			wbs:         "https://wbs-cue.quicue.ca/vocab#"
			"@vocab":    "https://wbs-cue.quicue.ca/vocab#"
			name:        "wbs:name"
			status:      "wbs:status"
			depends_on:  {"@id": "wbs:dependsOn", "@type": "@id"}
			projects:    {"@id": "wbs:hasProject", "@container": "@index"}
			phases:      {"@id": "wbs:hasPhase", "@container": "@index"}
			deliverables: {"@id": "wbs:hasDeliverable", "@container": "@index"}
			tasks:       {"@id": "wbs:hasTask", "@container": "@index"}
		}
		"@type": "wbs:Portfolio"
		"@id":   "urn:wbs:\(Input.name)"
		name:    Input.name
		status:  Input.status

		projects: {
			for pname, proj in Input.projects {
				(pname): {
					"@type": "wbs:Project"
					"@id":   "urn:wbs:\(Input.name)/\(pname)"
					name:    proj.name
					status:  proj.status

					phases: {
						for phname, phase in proj.phases {
							(phname): {
								"@type": "wbs:Phase"
								"@id":   "urn:wbs:\(Input.name)/\(pname)/\(phname)"
								name:    phase.name
								status:  phase.status
							}
						}
					}
				}
			}
		}
	}
}
```

**Step 2: Run cue vet and commit**

```bash
cue vet ./projections/
git add projections/jsonld.cue
git commit -m "Add JSON-LD semantic web export"
```

---

### Task 19: projections/cytoscape.cue — Graph Visualization

**Files:**
- Create: `projections/cytoscape.cue`

**Step 1: Write Cytoscape projection**

```cue
// projections/cytoscape.cue
//
// Cytoscape.js-compatible node/edge data for graph visualization.
package projections

import (
	"wbs-cue/patterns"
	"wbs-cue/vocab"
)

#ToCytoscape: {
	Input: vocab.#Portfolio

	_graph: patterns.#WBSGraph & {"Input": Input}

	// Nodes
	nodes: [
		for rname, r in _graph.resources {
			data: {
				id:    rname
				label: rname
				depth: r._depth
				types: [for t, _ in r["@type"] {t}]
				if r._status != _|_ {status: r._status}
			}
		},
	]

	// Edges
	edges: [
		for rname, r in _graph.resources
		if r.depends_on != _|_
		for dep, _ in r.depends_on {
			data: {
				id:     "\(dep)->\(rname)"
				source: dep
				target: rname
			}
		},
	]

	elements: {
		"nodes": nodes
		"edges": edges
	}
}
```

**Step 2: Run cue vet and commit**

```bash
cue vet ./projections/
git add projections/cytoscape.cue
git commit -m "Add Cytoscape.js graph visualization export"
```

---

### Task 20: projections/wiki.cue — MkDocs Wiki Pages

**Files:**
- Create: `projections/wiki.cue`

**Step 1: Write wiki projection**

```cue
// projections/wiki.cue
//
// MkDocs-compatible wiki page generation from WBS data.
package projections

import (
	"strings"
	"wbs-cue/vocab"
)

#ToWiki: {
	Input: vocab.#Portfolio

	// Index page
	index: strings.Join([
		"# \(Input.name)",
		"",
		"## Projects",
		"",
		strings.Join([
			for pname, proj in Input.projects {
				"- [\(proj.name)](\(pname).md) — \(proj.status)"
			},
		], "\n"),
	], "\n")

	// Per-project pages
	project_pages: {
		for pname, proj in Input.projects {
			(pname): strings.Join([
				"# \(proj.name)",
				"",
				"**Status:** \(proj.status)",
				if proj.repo != _|_ {"**Repo:** `\(proj.repo)`"},
				"",
				"## Phases",
				"",
				strings.Join([
					for phname, phase in proj.phases {
						strings.Join([
							"### \(phase.name)",
							"",
							"**Status:** \(phase.status)",
							"",
							"| Deliverable | Status | Assignee |",
							"|-------------|--------|----------|",
							strings.Join([
								for dname, deliv in phase.deliverables {
									let _assignee = [
										if deliv.assigned_to != _|_ && deliv.assigned_to.person != _|_ {deliv.assigned_to.person},
										"-",
									][0]
									"| \(dname) | \(deliv.status) | \(_assignee) |"
								},
							], "\n"),
						], "\n")
					},
				], "\n\n"),
			], "\n")
		}
	}
}
```

**Step 2: Run cue vet and commit**

```bash
cue vet ./projections/
git add projections/wiki.cue
git commit -m "Add MkDocs wiki page generation"
```

---

### Task 21: projections/notebook.cue — Jupyter Notebook Export

**Files:**
- Create: `projections/notebook.cue`

**Step 1: Write notebook projection**

```cue
// projections/notebook.cue
//
// Jupyter notebook generation with WBS analysis cells.
package projections

import (
	"encoding/json"
	"wbs-cue/vocab"
	"wbs-cue/patterns"
)

#ToNotebook: {
	Input: vocab.#Portfolio

	_rollup: patterns.#StatusRollup & {"Input": Input}

	output: {
		nbformat:       4
		nbformat_minor: 5
		metadata: {
			kernelspec: {
				display_name: "Python 3"
				language:     "python"
				name:         "python3"
			}
		}
		cells: [
			{
				cell_type: "markdown"
				metadata: {}
				source: ["# \(Input.name) — WBS Analysis\n"]
			},
			{
				cell_type: "markdown"
				metadata: {}
				source: [
					"## Portfolio Summary\n",
					"\n",
					"| Metric | Value |\n",
					"|--------|-------|\n",
					"| Total Tasks | \(_rollup.portfolio.total) |\n",
					"| Done | \(_rollup.portfolio.done) |\n",
					"| In Progress | \(_rollup.portfolio.in_progress) |\n",
					"| Blocked | \(_rollup.portfolio.blocked) |\n",
					"| Not Started | \(_rollup.portfolio.not_started) |\n",
					"| Health | \(_rollup.portfolio.health) |\n",
				]
			},
			{
				cell_type: "code"
				metadata: {}
				source: [
					"import json\n",
					"rollup = \(json.Marshal(_rollup.portfolio))\n",
					"print(f\"Portfolio: {rollup['pct_complete']}% complete\")\n",
				]
				outputs:        []
				execution_count: null
			},
		]
	}
}
```

**Step 2: Run cue vet and commit**

```bash
cue vet ./projections/
git add projections/notebook.cue
git commit -m "Add Jupyter notebook WBS analysis export"
```

---

### Task 22: examples/demo/output.cue — Wire Up All Outputs

Connect all patterns and projections to the demo portfolio as named exports.

**Files:**
- Create: `examples/demo/output.cue`
- Remove: `examples/demo/graph_test.cue`, `examples/demo/rollup_test.cue`, `examples/demo/critical_path_test.cue`, `examples/demo/risk_test.cue` (consolidated into output.cue)

**Step 1: Write unified output file**

```cue
// examples/demo/output.cue
//
// All computed outputs wired to the demo portfolio.
// Usage:
//   cue export ./examples/demo/ -e summary --out json
//   cue export ./examples/demo/ -e gantt.output --out text
//   cue export ./examples/demo/ -e toon.output --out text
//   cue export ./examples/demo/ -e csv.output --out text
//   cue export ./examples/demo/ -e cytoscape.elements --out json
//   cue export ./examples/demo/ -e jsonld.output --out json
//   cue export ./examples/demo/ -e notebook.output --out json
package demo

import (
	"wbs-cue/patterns"
	"wbs-cue/projections"
)

// Graph analysis
_graph: patterns.#WBSGraph & {Input: portfolio}

// Patterns
rollup:        patterns.#StatusRollup & {Input: portfolio}
critical_path: patterns.#CriticalPath & {Graph: _graph}
risk:          patterns.#WBSRisk & {Graph: _graph}
metrics:       patterns.#WBSMetrics & {Graph: _graph}

// Summary (top-level export)
summary: {
	portfolio_health: rollup.portfolio
	graph_metrics:    metrics
	risk_summary:     risk.summary
	critical_path: {
		path:           critical_path.critical_path
		total_duration: critical_path.total_duration
		bottleneck:     critical_path.bottleneck
	}
}

// Projections
toon:       projections.#ToTOON & {Input: portfolio}
gantt:      projections.#ToMermaidGantt & {Input: portfolio}
csv:        projections.#ToCSV & {Input: portfolio}
jsonld:     projections.#ToJSONLD & {Input: portfolio}
cytoscape:  projections.#ToCytoscape & {Input: portfolio}
wiki:       projections.#ToWiki & {Input: portfolio}
notebook:   projections.#ToNotebook & {Input: portfolio}
```

**Step 2: Run the full validation**

```bash
cue vet ./examples/demo/
```

**Step 3: Test key exports**

```bash
cue export ./examples/demo/ -e summary --out json
cue export ./examples/demo/ -e toon.output --out text
cue export ./examples/demo/ -e gantt.output --out text
cue export ./examples/demo/ -e csv.output --out text
```

**Step 4: Commit**

```bash
git add examples/demo/output.cue
git rm examples/demo/graph_test.cue examples/demo/rollup_test.cue \
       examples/demo/critical_path_test.cue examples/demo/risk_test.cue 2>/dev/null
git commit -m "Wire all patterns and projections to demo portfolio"
```

---

### Task 23: Makefile — Build Targets

**Files:**
- Create: `Makefile`

**Step 1: Write Makefile**

```makefile
.PHONY: validate examples all summary critical-path impact spof blocking risk
.PHONY: effort milestones burndown json toon gantt csv wiki notebook jsonld graph
.PHONY: portfolio vendor

# ─── Validation ────────────────────────────────────────
validate:
	cue vet ./vocab/ ./patterns/ ./projections/

examples:
	cue vet ./examples/...

portfolio:
	cue vet ./portfolio/

all: validate examples

# ─── Analysis (demo) ──────────────────────────────────
summary:
	cue export ./examples/demo/ -e summary --out json

critical-path:
	cue export ./examples/demo/ -e critical_path --out json

impact:
	@test -n "$(TARGET)" || (echo "Usage: make impact TARGET=item-name" && exit 1)
	cue export ./examples/demo/ -e '_impact' --inject target=$(TARGET) --out json

spof:
	cue export ./examples/demo/ -e risk.spof_items --out json

risk:
	cue export ./examples/demo/ -e risk --out json

# ─── Exports (demo) ───────────────────────────────────
json:
	cue export ./examples/demo/ --out json

toon:
	cue export ./examples/demo/ -e toon.output --out text

gantt:
	cue export ./examples/demo/ -e gantt.output --out text

csv:
	cue export ./examples/demo/ -e csv.output --out text

wiki:
	cue export ./examples/demo/ -e wiki --out json

notebook:
	cue export ./examples/demo/ -e notebook.output --out json

jsonld:
	cue export ./examples/demo/ -e jsonld.output --out json

graph:
	cue export ./examples/demo/ -e cytoscape.elements --out json

# ─── Vendor ───────────────────────────────────────────
vendor:
	mkdir -p cue.mod/pkg/quicue.ca/patterns cue.mod/pkg/quicue.ca/vocab
	cp ~/quicue.ca/patterns/graph.cue cue.mod/pkg/quicue.ca/patterns/
	cp ~/quicue.ca/vocab/resource.cue cue.mod/pkg/quicue.ca/vocab/
	cp ~/quicue.ca/vocab/actions.cue cue.mod/pkg/quicue.ca/vocab/

clean:
	rm -rf cue.mod/pkg/
```

**Step 2: Test**

```bash
make validate
make summary
```

**Step 3: Commit**

```bash
git add Makefile
git commit -m "Add Makefile with validation, analysis, and export targets"
```

---

### Task 24: portfolio/ — Real Portfolio Data

Populate the real portfolio with projects derived from existing repos. This requires reading current project state from `~/uott/project.cue`, `~/quicue.ca/`, `~/qc-eco/mud-futurama/`, etc.

**Files:**
- Create: `portfolio/portfolio.cue`

**Step 1: Write the portfolio stub**

Create the portfolio file with all 6 projects. Phase/deliverable details should be populated from the existing `~/uott/project.cue` data and repo inspection. The structure follows the demo example pattern.

```cue
// portfolio/portfolio.cue
package portfolio

import "wbs-cue/vocab"

portfolio: vocab.#Portfolio & {
	name:        "mthdn-portfolio"
	description: "Full project portfolio: infrastructure, tools, research"
	status:      "in_progress"
	assigned_to: {person: "mthdn"}

	projects: {
		"quicue": { /* ... from ~/quicue.ca/ state */ }
		"uott":   { /* ... from ~/uott/project.cue phases */ }
		"finglonger": { /* ... from ~/qc-eco/mud-futurama/ state */ }
		"lacuene":    { /* ... from ~/lacuene/ state */ }
		"infosphere": { /* ... from infosphere project state */ }
		"wbs-cue":    { /* ... this project, meta-bootstrapped */ }
	}
}
```

This task should be done interactively — the implementer should read the actual project repos to populate accurate phase/deliverable data. Use the uott/project.cue file as the primary data source for the uott project, and inspect the other repos for their current state.

**Step 2: Wire up output**

Create `portfolio/output.cue` mirroring `examples/demo/output.cue` pattern but for the real portfolio.

**Step 3: Test**

```bash
cue vet ./portfolio/
make -f Makefile portfolio
```

**Step 4: Commit**

```bash
git add portfolio/
git commit -m "Add real portfolio data with 6 active projects"
```

---

### Task 25: Final Validation + Cleanup

**Step 1: Run full validation**

```bash
make all
```

**Step 2: Test all exports**

```bash
make summary
make toon
make gantt
make csv
make graph
make jsonld
```

**Step 3: Remove test files consolidated into output.cue**

Clean up any remaining standalone test files that were superseded.

**Step 4: Final commit**

```bash
git add -A
git commit -m "Final validation and cleanup"
```

// All computed outputs wired to the demo portfolio.
//
// Usage:
//   cue export ./examples/demo/ -e summary --out json
//   cue export ./examples/demo/ -e toon --out text
//   cue export ./examples/demo/ -e gantt --out text
//   cue export ./examples/demo/ -e csv --out text
//   cue export ./examples/demo/ -e rollup --out json
//
// Graph-heavy analysis (critical path, risk, SPOF) requires
// pre-computed depth for portfolios with >20 nodes.
// See patterns/graph.cue for the Precomputed pattern.
package demo

import "quicue.ca/wbs/projections"
import "quicue.ca/wbs/patterns"

// ─── Status rollup (no graph needed) ─────────
rollup: patterns.#StatusRollup & {Input: portfolio}

// ─── Burndown tracking (no graph needed) ─────
burndown: patterns.#BurndownData & {Input: portfolio}

// ─── Milestone tracking (no graph needed) ────
milestones: patterns.#MilestoneTracker & {
	Input:    portfolio
	AsOfDate: "2026-02-14"
}

// ─── Summary (main export) ───────────────────
summary: {
	name:   portfolio.name
	status: portfolio.status
	health: rollup.portfolio
	projects: rollup.projects
}

// ─── Flat nodes (for Python graph analysis) ──
// Usage: cue export ./examples/demo/ -e flat --out json | python3 tools/graph.py -
flat: (patterns.#Flatten & {Input: portfolio}).nodes

// ─── Projections (no graph needed) ───────────
toon:  (projections.#ToTOON & {Input: portfolio}).output
gantt: (projections.#ToMermaidGantt & {Input: portfolio}).output
csv:   (projections.#ToCSV & {Input: portfolio}).output

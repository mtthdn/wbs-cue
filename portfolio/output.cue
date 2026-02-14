// Output wiring for mthdn portfolio
//
// Usage:
//   cue export ./portfolio/ -e summary --out json
//   cue export ./portfolio/ -e toon --out text
//   cue export ./portfolio/ -e gantt --out text
//   cue export ./portfolio/ -e csv --out text
//   cue export ./portfolio/ -e rollup --out json
package portfolio

import (
	"quicue.ca/wbs/patterns"
	"quicue.ca/wbs/projections"
)

// Status rollup across all hierarchy levels
rollup: patterns.#StatusRollup & {Input: portfolio}

// Summary export with health metrics
summary: {
	name:     portfolio.name
	status:   portfolio.status
	health:   rollup.portfolio
	projects: rollup.projects
}

// Flat nodes for Python graph analysis: python3 tools/graph.py ./portfolio/
flat: (patterns.#Flatten & {Input: portfolio}).nodes

// Text-based TOON format (hierarchical outline)
toon: (projections.#ToTOON & {Input: portfolio}).output

// Mermaid Gantt chart
gantt: (projections.#ToMermaidGantt & {Input: portfolio}).output

// CSV export for spreadsheet analysis
csv: (projections.#ToCSV & {Input: portfolio}).output

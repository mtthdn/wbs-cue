package tiny

import "quicue.ca/wbs/patterns"

graph: patterns.#WBSGraph & {Input: portfolio}

// Full graph analysis
impact: patterns.#WBSImpact & {
	Graph:  graph
	Target: "p1"
}

criticality: patterns.#WBSCriticality & {Graph: graph}
metrics:     patterns.#WBSMetrics & {Graph: graph}

// Risk analysis: SPOF detection, person bottlenecks, blocking items.
package patterns

import qcpatterns "quicue.ca/patterns"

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
				blocking_count: len([
					for rname, _ in items
					if len([for k, _ in Graph.graph.dependents[rname] {k}]) > 0 {rname},
				])
			}
		}
	}

	blocked_items: [
		for rname, r in Graph.resources
		if r._status != _|_ && r._status == "blocked" {rname},
	]

	summary: {
		total_items:   len(Graph.resources)
		spof_count:    len(spof_items)
		blocked_count: len(blocked_items)
		persons:       len([for k, _ in _personItems {k}])
	}
}

// Flatten WBS hierarchy into a flat resource map suitable for
// quicue.ca's #InfraGraph. Each WBS item gets a hierarchical ID
// (e.g., "website/development/frontend/components") and its
// depends_on references are qualified to the same namespace.
package patterns

import (
	"quicue.ca/wbs/vocab"
	qcpatterns "quicue.ca/patterns"
)

// #Flatten — Convert a Portfolio into a flat map of graph-ready nodes.
#Flatten: {
	Input: vocab.#Portfolio

	nodes: {
		// Portfolio level
		(Input.name): {
			name:   Input.name
			"@type": {WBSPortfolio: true}
			if Input["@type"] != _|_ {
				"@type": Input["@type"]
			}
		}

		for pname, proj in Input.projects {
			// Project level
			(pname): {
				name:   pname
				"@type": {WBSProject: true}
				if proj["@type"] != _|_ {
					"@type": proj["@type"]
				}
				depends_on: {(Input.name): true}
			}

			for phname, phase in proj.phases {
				let _phaseID = "\(pname)/\(phname)"

				// Phase level
				(_phaseID): {
					name:   _phaseID
					"@type": {WBSPhase: true}
					if phase["@type"] != _|_ {
						"@type": phase["@type"]
					}
					depends_on: {
						(pname): true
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
						"@type": {WBSDeliverable: true}
						if deliv["@type"] != _|_ {
							"@type": deliv["@type"]
						}
						depends_on: {
							(_phaseID): true
							if deliv.depends_on != _|_ {
								for dep, _ in deliv.depends_on {
									"\(pname)/\(phname)/\(dep)": true
								}
							}
						}
						if deliv.effort != _|_ {_effort:   deliv.effort}
						if deliv.assigned_to != _|_ {_assigned: deliv.assigned_to}
						_status: deliv.status
					}

					for tname, task in deliv.tasks {
						let _taskID = "\(pname)/\(phname)/\(dname)/\(tname)"

						// Task level
						(_taskID): {
							name:   _taskID
							"@type": {WBSTask: true}
							if task["@type"] != _|_ {
								"@type": task["@type"]
							}
							depends_on: {
								(_delivID): true
								if task.depends_on != _|_ {
									for dep, _ in task.depends_on {
										"\(pname)/\(phname)/\(dname)/\(dep)": true
									}
								}
							}
							if task.effort != _|_ {_effort:   task.effort}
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

	total_items: _metrics.total_resources
	root_count:  _metrics.root_count
	leaf_count:  _metrics.leaf_count
	max_depth:   _metrics.max_depth
	total_edges: _metrics.total_edges
}

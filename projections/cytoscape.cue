// Cytoscape.js graph visualization export.
// Flattens WBS hierarchy into nodes and edges for dependency graph visualization.
package projections

import (
	"encoding/json"
	"quicue.ca/wbs/vocab"
)

#ToCytoscape: {
	Input: vocab.#Portfolio

	// Flatten hierarchy into nodes - manually build to avoid expensive graph patterns
	_nodes: [
		// Portfolio node
		{
			data: {
				id:     "portfolio:\(Input.name)"
				label:  Input.name
				type:   "portfolio"
				depth:  0
				status: Input.status
			}
		},
		// Project nodes
		for pname, proj in Input.projects {
			{
				data: {
					id:     "project:\(pname)"
					label:  pname
					type:   "project"
					depth:  1
					status: proj.status
					parent: "portfolio:\(Input.name)"
					if proj.priority != _|_ {
						priority: proj.priority
					}
				}
			}
		},
		// Phase nodes
		for pname, proj in Input.projects
		for phname, phase in proj.phases {
			{
				data: {
					id:     "phase:\(pname):\(phname)"
					label:  phname
					type:   "phase"
					depth:  2
					status: phase.status
					parent: "project:\(pname)"
					if phase.priority != _|_ {
						priority: phase.priority
					}
				}
			}
		},
		// Deliverable nodes
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables {
			{
				data: {
					id:     "deliverable:\(pname):\(phname):\(dname)"
					label:  dname
					type:   "deliverable"
					depth:  3
					status: deliv.status
					parent: "phase:\(pname):\(phname)"
					if deliv.priority != _|_ {
						priority: deliv.priority
					}
				}
			}
		},
		// Task nodes
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks {
			{
				data: {
					id:     "task:\(pname):\(phname):\(dname):\(tname)"
					label:  tname
					type:   "task"
					depth:  4
					status: task.status
					parent: "deliverable:\(pname):\(phname):\(dname)"
					if task.priority != _|_ {
						priority: task.priority
					}
					if task.assigned_to != _|_ && task.assigned_to.person != _|_ {
						assignee: task.assigned_to.person
					}
					if task.effort != _|_ && task.effort.estimated_hours != _|_ {
						estimated_hours: task.effort.estimated_hours
					}
				}
			}
		},
	]

	// Build dependency edges directly from depends_on fields
	_edges: [
		// Project dependencies
		for pname, proj in Input.projects
		if proj.depends_on != _|_
		for dep, _ in proj.depends_on {
			{
				data: {
					id:     "edge:\(pname)->\(dep)"
					source: "project:\(pname)"
					target: "project:\(dep)"
					type:   "depends_on"
				}
			}
		},
		// Phase dependencies
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		if phase.depends_on != _|_
		for dep, _ in phase.depends_on {
			{
				data: {
					id:     "edge:\(pname):\(phname)->\(dep)"
					source: "phase:\(pname):\(phname)"
					target: "phase:\(pname):\(dep)"
					type:   "depends_on"
				}
			}
		},
		// Deliverable dependencies
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		if deliv.depends_on != _|_
		for dep, _ in deliv.depends_on {
			{
				data: {
					id:     "edge:\(pname):\(phname):\(dname)->\(dep)"
					source: "deliverable:\(pname):\(phname):\(dname)"
					target: "deliverable:\(pname):\(phname):\(dep)"
					type:   "depends_on"
				}
			}
		},
		// Task dependencies
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks
		if task.depends_on != _|_
		for dep, _ in task.depends_on {
			{
				data: {
					id:     "edge:\(pname):\(phname):\(dname):\(tname)->\(dep)"
					source: "task:\(pname):\(phname):\(dname):\(tname)"
					target: "task:\(pname):\(phname):\(dname):\(dep)"
					type:   "depends_on"
				}
			}
		},
	]

	output: json.Marshal({
		nodes: _nodes
		edges: _edges
	})
}

// Bridge WBS nodes to quicue.ca #Resource format.
// Flattens all WBS items into a flat map of resources for infra-as-graph integration.
package projections

import (
	"quicue.ca/wbs/vocab"
	qcvocab "quicue.ca/vocab"
)

#ToResource: {
	Input: vocab.#Portfolio

	// Flatten all WBS items into resources - manually build to avoid expensive patterns
	output: {
		// Portfolio as a resource
		"portfolio:\(Input.name)": qcvocab.#Resource & {
			name: "portfolio:\(Input.name)"
			"@type": {
				WBSPortfolio: true
			}
			description: Input.description
			if Input.tags != _|_ {
				tags: Input.tags
			}
		}

		// Projects as resources
		for pname, proj in Input.projects {
			"project:\(pname)": qcvocab.#Resource & {
				name: "project:\(pname)"
				"@type": {
					WBSProject: true
				}
				description: proj.description
				if proj.depends_on != _|_ {
					depends_on: proj.depends_on
				}
				if proj.tags != _|_ {
					tags: proj.tags
				}
				if proj.repo != _|_ {
					repo: proj.repo
				}
				if proj.remote != _|_ {
					remote: proj.remote
				}
				if proj.domain != _|_ {
					fqdn: proj.domain
				}
			}
		}

		// Phases as resources
		for pname, proj in Input.projects
		for phname, phase in proj.phases {
			"phase:\(pname):\(phname)": qcvocab.#Resource & {
				name: "phase:\(pname):\(phname)"
				"@type": {
					WBSPhase: true
				}
				description: phase.description
				if phase.depends_on != _|_ {
					depends_on: phase.depends_on
				}
				if phase.tags != _|_ {
					tags: phase.tags
				}
				// Link to parent project
				hosted_on: "project:\(pname)"
			}
		}

		// Deliverables as resources
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables {
			"deliverable:\(pname):\(phname):\(dname)": qcvocab.#Resource & {
				name: "deliverable:\(pname):\(phname):\(dname)"
				"@type": {
					WBSDeliverable: true
				}
				description: deliv.description
				if deliv.depends_on != _|_ {
					depends_on: deliv.depends_on
				}
				if deliv.tags != _|_ {
					tags: deliv.tags
				}
				// Link to parent phase
				hosted_on: "phase:\(pname):\(phname)"
			}
		}

		// Tasks as resources
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks {
			"task:\(pname):\(phname):\(dname):\(tname)": qcvocab.#Resource & {
				name: "task:\(pname):\(phname):\(dname):\(tname)"
				"@type": {
					WBSTask: true
					// Merge work type tags
					if task["@type"] != _|_ {
						task["@type"]
					}
				}
				description: task.description
				if task.depends_on != _|_ {
					depends_on: task.depends_on
				}
				if task.tags != _|_ {
					tags: task.tags
				}
				// Link to parent deliverable
				hosted_on: "deliverable:\(pname):\(phname):\(dname)"
				// Add assignee as ssh_user if available (semantic bridge)
				if task.assigned_to != _|_ && task.assigned_to.person != _|_ {
					ssh_user: task.assigned_to.person
				}
			}
		}
	}
}

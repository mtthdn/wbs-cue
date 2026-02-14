// TOON (Token Oriented Object Notation) export for WBS data.
// Columnar format with ~55% token reduction vs JSON.
package projections

import (
	"strings"
	"quicue.ca/wbs/vocab"
)

#ToTOON: {
	Input: vocab.#Portfolio

	_rows: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks {
			let _pri = [if task.priority != _|_ {task.priority}, "-"][0]
			let _person = [if task.assigned_to != _|_ && task.assigned_to.person != _|_ {task.assigned_to.person}, "-"][0]
			let _est = [if task.effort != _|_ && task.effort.estimated_hours != _|_ {"\(task.effort.estimated_hours)"}, "-"][0]
			let _act = [if task.effort != _|_ && task.effort.actual_hours != _|_ {"\(task.effort.actual_hours)"}, "-"][0]
			"\(pname)|\(phname)|\(dname)|\(tname)|\(task.status)|\(_pri)|\(_person)|\(_est)|\(_act)"
		},
	]

	output: strings.Join([
		"# WBS TOON Export: \(Input.name)",
		"project|phase|deliverable|task|status|priority|assignee|est_hrs|act_hrs",
		strings.Join(_rows, "\n"),
	], "\n")
}

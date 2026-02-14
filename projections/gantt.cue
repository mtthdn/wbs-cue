// Mermaid Gantt chart generation from WBS data.
package projections

import (
	"strings"
	"quicue.ca/wbs/vocab"
)

_statusToMermaid: {
	not_started: ""
	in_progress: "active,"
	done:        "done,"
	blocked:     "crit,"
	cancelled:   "done,"
}

#ToMermaidGantt: {
	Input: vocab.#Portfolio

	_sections: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases {
			let _tasks = [
				for dname, deliv in phase.deliverables
				for tname, task in deliv.tasks {
					let _state = _statusToMermaid[task.status]
					let _id = strings.Replace(strings.Replace(strings.Replace("\(pname)_\(phname)_\(dname)_\(tname)", "-", "_", -1), "/", "_", -1), " ", "_", -1)
					let _dur = [
						if task.effort != _|_ && task.effort.estimated_hours != _|_ {
							"\(task.effort.estimated_hours)h"
						},
						"8h",
					][0]
					"    \(tname) :\(_state) \(_id), \(_dur)"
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

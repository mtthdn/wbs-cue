// Flat CSV export for spreadsheet consumption.
package projections

import (
	"strings"
	"quicue.ca/wbs/vocab"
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
				[if task.priority != _|_ {task.priority}, ""][0],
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

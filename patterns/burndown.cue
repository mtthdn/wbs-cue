// Burndown analysis - time-series tracking of task completion.
// Collects all tasks with actual_end dates and builds a completion timeline.
package patterns

import (
	"list"
	"quicue.ca/wbs/vocab"
)

// #BurndownData — Time-series burndown tracking
#BurndownData: {
	Input: vocab.#Portfolio

	// Collect all tasks across the portfolio with their completion dates
	_allTasks: [
		for pname, proj in Input.projects
		for phname, phase in proj.phases
		for dname, deliv in phase.deliverables
		for tname, task in deliv.tasks {
			id:      "\(pname)/\(phname)/\(dname)/\(tname)"
			status:  task.status
			actual_end: [
				if task.schedule != _|_ && task.schedule.actual_end != _|_ {task.schedule.actual_end},
				"",
			][0]
		},
	]

	// Total task counts
	total_tasks: len(_allTasks)
	completed_tasks: len([for t in _allTasks if t.status == "done" {t}])
	remaining_tasks: total_tasks - completed_tasks

	// Collect completed items with valid actual_end dates
	_completedWithDates: [
		for t in _allTasks if t.status == "done" && t.actual_end != "" {
			id:   t.id
			date: t.actual_end
		},
	]

	// Sort by completion date
	_sorted: list.Sort(_completedWithDates, {x: {}, y: {}, less: x.date < y.date})

	// Build timeline: for each completed task, compute cumulative state
	// Group by unique dates using struct-as-set pattern
	_dateSet: {
		for t in _sorted {
			(t.date): true
		}
	}

	_uniqueDates: [for d, _ in _dateSet {d}]
	_sortedDates: list.Sort(_uniqueDates, {x: string, y: string, less: x < y})

	timeline: [
		for d in _sortedDates {
			let _completedByDate = len([for t in _sorted if t.date <= d {t}])
			date:             d
			completed_count:  _completedByDate
			remaining_count:  total_tasks - _completedByDate
			completed_item: [
				for t in _sorted if t.date == d {t.id},
			]
		},
	]

	// Latest snapshot
	latest_date: [
		if len(_sortedDates) > 0 {_sortedDates[len(_sortedDates)-1]},
		"",
	][0]

	latest_completed: [
		if len(timeline) > 0 {timeline[len(timeline)-1].completed_count},
		0,
	][0]

	latest_remaining: [
		if len(timeline) > 0 {timeline[len(timeline)-1].remaining_count},
		total_tasks,
	][0]
}

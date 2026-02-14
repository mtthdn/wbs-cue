// Milestone tracking - deadline health monitoring for phases.
// Identifies overdue and upcoming phase deadlines.
package patterns

import (
	"list"
	"quicue.ca/wbs/vocab"
)

// #MilestoneTracker — Track phase deadlines and health
#MilestoneTracker: {
	Input:     vocab.#Portfolio
	AsOfDate:  string & =~"^\\d{4}-\\d{2}-\\d{2}$"  // "2026-02-14" for comparison

	// Collect all phases with deadlines
	_phasesWithDeadlines: [
		for pname, proj in Input.projects
		for phname, ph in proj.phases
		if ph.schedule != _|_ && ph.schedule.deadline != _|_ {
			project:    pname
			phase:      phname
			name:       "\(pname)/\(phname)"
			deadline:   ph.schedule.deadline
			status:     ph.status
			overdue:    ph.schedule.deadline < AsOfDate && ph.status != "done"
			actual_end: [if ph.schedule.actual_end != _|_ {ph.schedule.actual_end}, ""][0]

			// Health calculation
			health: vocab.#Health & [
				if ph.status == "done" {"completed"},
				if ph.schedule.deadline < AsOfDate && ph.status != "done" {"off_track"},
				if ph.status == "blocked" {"off_track"},
				if ph.schedule.deadline >= AsOfDate && ph.status == "in_progress" {"on_track"},
				"at_risk",
			][0]
		},
	]

	// Sort by deadline
	_sorted: list.Sort(_phasesWithDeadlines, {x: {}, y: {}, less: x.deadline < y.deadline})

	// All milestones
	milestones: _sorted

	total_milestones: len(_sorted)

	// Overdue milestones
	overdue: [
		for m in _sorted if m.overdue {m},
	]

	overdue_count: len(overdue)

	// Upcoming milestones (not done, deadline in future)
	upcoming: [
		for m in _sorted if !m.overdue && m.status != "done" {m},
	]

	upcoming_count: len(upcoming)

	// Completed milestones
	completed: [
		for m in _sorted if m.status == "done" {m},
	]

	completed_count: len(completed)

	// Health summary
	health_summary: {
		completed:  len([for m in _sorted if m.health == "completed" {m}])
		on_track:   len([for m in _sorted if m.health == "on_track" {m}])
		at_risk:    len([for m in _sorted if m.health == "at_risk" {m}])
		off_track:  len([for m in _sorted if m.health == "off_track" {m}])

		overall_health: vocab.#Health & [
			if overdue_count > 0 {"off_track"},
			if at_risk > 0 {"at_risk"},
			if upcoming_count > 0 {"on_track"},
			"completed",
		][0]
	}

	// Next deadline (earliest upcoming or overdue)
	next_deadline: [
		if len(overdue) > 0 {overdue[0]},
		if len(upcoming) > 0 {upcoming[0]},
		{
			project:    ""
			phase:      ""
			name:       ""
			deadline:   ""
			status:     "not_started"
			overdue:    false
			health:     "completed"
			actual_end: ""
		},
	][0]
}

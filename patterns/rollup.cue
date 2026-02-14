// Status and effort rollup computations.
// Aggregates leaf-level data up through the WBS hierarchy.
package patterns

import "quicue.ca/wbs/vocab"

// #StatusRollup — Count items by status at every level
#StatusRollup: {
	Input: vocab.#Portfolio

	projects: {
		for pname, proj in Input.projects {
			(pname): {
				_allStatuses: [
					for _, phase in proj.phases
					for _, deliv in phase.deliverables
					for _, task in deliv.tasks {task.status},
				]

				total:       len(_allStatuses)
				done:        len([for s in _allStatuses if s == "done" {s}])
				in_progress: len([for s in _allStatuses if s == "in_progress" {s}])
				blocked:     len([for s in _allStatuses if s == "blocked" {s}])
				not_started: len([for s in _allStatuses if s == "not_started" {s}])
				cancelled:   len([for s in _allStatuses if s == "cancelled" {s}])

				let _countable = total - cancelled
				pct_complete: [
					if _countable > 0 {(done * 100) / _countable},
					0,
				][0]
				health: vocab.#Health & [
					if pct_complete == 100 {"completed"},
					if blocked > 0 {"off_track"},
					if pct_complete >= 50 {"on_track"},
					"at_risk",
				][0]

				phases: {
					for phname, phase in proj.phases {
						(phname): {
							_phaseStatuses: [
								for _, deliv in phase.deliverables
								for _, task in deliv.tasks {task.status},
							]
							total:       len(_phaseStatuses)
							done:        len([for s in _phaseStatuses if s == "done" {s}])
							in_progress: len([for s in _phaseStatuses if s == "in_progress" {s}])
							blocked:     len([for s in _phaseStatuses if s == "blocked" {s}])
							not_started: len([for s in _phaseStatuses if s == "not_started" {s}])
							let _c = total - len([for s in _phaseStatuses if s == "cancelled" {s}])
							pct_complete: [if _c > 0 {(done * 100) / _c}, 0][0]
						}
					}
				}
			}
		}
	}

	// Portfolio-wide rollup
	_portfolioStatuses: [
		for _, proj in Input.projects
		for _, phase in proj.phases
		for _, deliv in phase.deliverables
		for _, task in deliv.tasks {task.status},
	]
	portfolio: {
		total:       len(_portfolioStatuses)
		done:        len([for s in _portfolioStatuses if s == "done" {s}])
		in_progress: len([for s in _portfolioStatuses if s == "in_progress" {s}])
		blocked:     len([for s in _portfolioStatuses if s == "blocked" {s}])
		not_started: len([for s in _portfolioStatuses if s == "not_started" {s}])
		cancelled:   len([for s in _portfolioStatuses if s == "cancelled" {s}])
		let _c = total - cancelled
		pct_complete: [if _c > 0 {(done * 100) / _c}, 0][0]
		health: vocab.#Health & [
			if pct_complete == 100 {"completed"},
			if blocked > 0 {"off_track"},
			if pct_complete >= 50 {"on_track"},
			"at_risk",
		][0]
	}
}

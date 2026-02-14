package tiny

import "quicue.ca/wbs/vocab"

portfolio: vocab.#Portfolio & {
	name:        "tiny"
	description: "Minimal graph test"
	status:      "in_progress"

	projects: {
		"p1": {
			name:        "p1"
			description: "Project one"
			status:      "in_progress"
			phases: {
				"ph1": {
					name:        "ph1"
					description: "Phase one"
					status:      "in_progress"
					deliverables: {
						"d1": {
							name:        "d1"
							description: "Deliverable one"
							status:      "in_progress"
							verification: {acceptance_criteria: "done"}
							tasks: {
								"t1": {
									name:        "t1"
									description: "Task one"
									status:      "done"
									effort: {estimated_hours: 4}
								}
								"t2": {
									name:        "t2"
									description: "Task two"
									status:      "in_progress"
									effort: {estimated_hours: 8}
								}
							}
						}
					}
				}
			}
		}
	}
}

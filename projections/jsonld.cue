// JSON-LD semantic web export with WBS ontology terms.
package projections

import (
	"encoding/json"
	"quicue.ca/wbs/vocab"
)

#ToJSONLD: {
	Input: vocab.#Portfolio

	_context: {
		"@vocab":       "https://quicue.ca/wbs/vocab#"
		wbs:            "https://quicue.ca/wbs/vocab#"
		name:           "wbs:name"
		description:    "wbs:description"
		status:         "wbs:status"
		priority:       "wbs:priority"
		projects:       "wbs:projects"
		phases:         "wbs:phases"
		deliverables:   "wbs:deliverables"
		tasks:          "wbs:tasks"
		depends_on:     "wbs:depends_on"
		effort:         "wbs:effort"
		schedule:       "wbs:schedule"
		assigned_to:    "wbs:assigned_to"
		verification:   "wbs:verification"
		tags:           "wbs:tags"
		estimated_hours: "wbs:estimated_hours"
		actual_hours:   "wbs:actual_hours"
		t_shirt:        "wbs:t_shirt"
		story_points:   "wbs:story_points"
		person:         "wbs:person"
		team:           "wbs:team"
		deadline:       "wbs:deadline"
		start_date:     "wbs:start_date"
	}

	_projects: {
		for pname, proj in Input.projects {
			"\(pname)": {
				"@type": "wbs:Project"
				"@id":   "urn:wbs:\(Input.name):\(pname)"
				name:    pname
				description: proj.description
				status:  proj.status
				if proj.priority != _|_ {
					priority: proj.priority
				}
				if proj.repo != _|_ {
					repo: proj.repo
				}
				if proj.remote != _|_ {
					remote: proj.remote
				}
				if proj.domain != _|_ {
					domain: proj.domain
				}
				if proj.team != _|_ {
					team: proj.team
				}
				if proj.tags != _|_ {
					tags: [for t, _ in proj.tags {t}]
				}
				if proj.depends_on != _|_ {
					depends_on: [for d, _ in proj.depends_on {d}]
				}
				phases: {
					for phname, phase in proj.phases {
						"\(phname)": {
							"@type": "wbs:Phase"
							"@id":   "urn:wbs:\(Input.name):\(pname):\(phname)"
							name:    phname
							description: phase.description
							status:  phase.status
							if phase.priority != _|_ {
								priority: phase.priority
							}
							if phase.tags != _|_ {
								tags: [for t, _ in phase.tags {t}]
							}
							if phase.depends_on != _|_ {
								depends_on: [for d, _ in phase.depends_on {d}]
							}
							deliverables: {
								for dname, deliv in phase.deliverables {
									"\(dname)": {
										"@type": "wbs:Deliverable"
										"@id":   "urn:wbs:\(Input.name):\(pname):\(phname):\(dname)"
										name:    dname
										description: deliv.description
										status:  deliv.status
										if deliv.priority != _|_ {
											priority: deliv.priority
										}
										if deliv.tags != _|_ {
											tags: [for t, _ in deliv.tags {t}]
										}
										if deliv.depends_on != _|_ {
											depends_on: [for d, _ in deliv.depends_on {d}]
										}
										verification: deliv.verification
										tasks: {
											for tname, task in deliv.tasks {
												"\(tname)": {
													"@type": "wbs:Task"
													"@id":   "urn:wbs:\(Input.name):\(pname):\(phname):\(dname):\(tname)"
													name:    tname
													description: task.description
													status:  task.status
													if task.priority != _|_ {
														priority: task.priority
													}
													if task.tags != _|_ {
														tags: [for t, _ in task.tags {t}]
													}
													if task.depends_on != _|_ {
														depends_on: [for d, _ in task.depends_on {d}]
													}
													if task["@type"] != _|_ {
														work_type: [for t, _ in task["@type"] {t}]
													}
													if task.effort != _|_ {
														effort: {
															if task.effort.estimated_hours != _|_ {
																estimated_hours: task.effort.estimated_hours
															}
															if task.effort.actual_hours != _|_ {
																actual_hours: task.effort.actual_hours
															}
															if task.effort.t_shirt != _|_ {
																t_shirt: task.effort.t_shirt
															}
															if task.effort.story_points != _|_ {
																story_points: task.effort.story_points
															}
														}
													}
													if task.schedule != _|_ {
														schedule: {
															if task.schedule.deadline != _|_ {
																deadline: task.schedule.deadline
															}
															if task.schedule.start_date != _|_ {
																start_date: task.schedule.start_date
															}
														}
													}
													if task.assigned_to != _|_ {
														assigned_to: {
															if task.assigned_to.person != _|_ {
																person: task.assigned_to.person
															}
															if task.assigned_to.team != _|_ {
																team: task.assigned_to.team
															}
														}
													}
													if task.verification != _|_ {
														verification: task.verification
													}
												}
											}
										}
									}
								}
							}
						}
					}
				}
			}
		}
	}

	output: json.Marshal({
		"@context": _context
		"@type":    "wbs:Portfolio"
		"@id":      "urn:wbs:\(Input.name)"
		name:       Input.name
		description: Input.description
		status:     Input.status
		projects:   _projects
	})
}

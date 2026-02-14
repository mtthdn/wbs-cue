// MkDocs wiki page generation from WBS hierarchy.
package projections

import (
	"strings"
	"quicue.ca/wbs/vocab"
)

#ToWiki: {
	Input: vocab.#Portfolio

	// Main index page
	index: strings.Join([
		"# \(Input.name)",
		"",
		Input.description,
		"",
		"**Status:** \(Input.status)",
		if Input.priority != _|_ {
			"**Priority:** \(Input.priority)"
		},
		"",
		"## Projects",
		"",
		strings.Join([
			for pname, proj in Input.projects {
				let _status = proj.status
				let _desc = proj.description
				"- [\(pname)](\(pname).md) - \(_status) - \(_desc)"
			},
		], "\n"),
		"",
	], "\n")

	// Per-project pages
	project_pages: {
		for pname, proj in Input.projects {
			"\(pname)": strings.Join([
				"# Project: \(pname)",
				"",
				proj.description,
				"",
				"**Status:** \(proj.status)",
				if proj.priority != _|_ {
					"**Priority:** \(proj.priority)"
				},
				if proj.repo != _|_ {
					"**Repository:** `\(proj.repo)`"
				},
				if proj.remote != _|_ {
					"**Remote:** \(proj.remote)"
				},
				if proj.domain != _|_ {
					"**Domain:** \(proj.domain)"
				},
				if proj.team != _|_ {
					"**Team:** \(strings.Join(proj.team, ", "))"
				},
				if proj.tags != _|_ {
					"**Tags:** \(strings.Join([for t, _ in proj.tags {t}], ", "))"
				},
				if proj.depends_on != _|_ {
					"**Dependencies:** \(strings.Join([for d, _ in proj.depends_on {d}], ", "))"
				},
				"",
				"## Phases",
				"",
				strings.Join([
					for phname, phase in proj.phases {
						strings.Join([
							"### \(phname)",
							"",
							phase.description,
							"",
							"**Status:** \(phase.status)",
							if phase.priority != _|_ {
								"**Priority:** \(phase.priority)"
							},
							if phase.tags != _|_ {
								"**Tags:** \(strings.Join([for t, _ in phase.tags {t}], ", "))"
							},
							if phase.depends_on != _|_ {
								"**Dependencies:** \(strings.Join([for d, _ in phase.depends_on {d}], ", "))"
							},
							"",
							"#### Deliverables",
							"",
							strings.Join([
								for dname, deliv in phase.deliverables {
									strings.Join([
										"##### \(dname)",
										"",
										deliv.description,
										"",
										"**Status:** \(deliv.status)",
										if deliv.priority != _|_ {
											"**Priority:** \(deliv.priority)"
										},
										if deliv.tags != _|_ {
											"**Tags:** \(strings.Join([for t, _ in deliv.tags {t}], ", "))"
										},
										if deliv.depends_on != _|_ {
											"**Dependencies:** \(strings.Join([for d, _ in deliv.depends_on {d}], ", "))"
										},
										"",
										"**Verification:**",
										if deliv.verification.method != _|_ {
											"- Method: \(deliv.verification.method)"
										},
										if deliv.verification.criteria != _|_ {
											"- Criteria: \(deliv.verification.criteria)"
										},
										if deliv.verification.evidence != _|_ {
											"- Evidence: \(deliv.verification.evidence)"
										},
										"",
										"###### Tasks",
										"",
										"| Task | Status | Priority | Assignee | Est Hours | Actual Hours |",
										"| ---- | ------ | -------- | -------- | --------- | ------------ |",
										strings.Join([
											for tname, task in deliv.tasks {
												let _pri = [if task.priority != _|_ {task.priority}, "-"][0]
												let _person = [if task.assigned_to != _|_ && task.assigned_to.person != _|_ {task.assigned_to.person}, "-"][0]
												let _est = [if task.effort != _|_ && task.effort.estimated_hours != _|_ {"\(task.effort.estimated_hours)"}, "-"][0]
												let _act = [if task.effort != _|_ && task.effort.actual_hours != _|_ {"\(task.effort.actual_hours)"}, "-"][0]
												"| \(tname) | \(task.status) | \(_pri) | \(_person) | \(_est) | \(_act) |"
											},
										], "\n"),
										"",
									], "\n")
								},
							], "\n\n"),
							"",
						], "\n")
					},
				], "\n\n"),
				"",
			], "\n")
		}
	}
}

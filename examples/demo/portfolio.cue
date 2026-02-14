// Minimal 2-project portfolio demonstrating all WBS features.
//
// Usage:
//   cue vet ./examples/demo/
//   cue export ./examples/demo/ -e summary --out json
//   cue export ./examples/demo/ -e toon --out text
//   cue export ./examples/demo/ -e gantt --out text
package demo

import "quicue.ca/wbs/vocab"

portfolio: vocab.#Portfolio & {
	name:        "demo-portfolio"
	description: "Demonstration portfolio with 2 projects"
	status:      "in_progress"

	projects: {
		"website": {
			name:        "website"
			description: "Company website redesign"
			status:      "in_progress"
			repo:        "git@example.com:website.git"
			domain:      "example.com"
			team:        ["alice", "bob"]

			phases: {
				"design": {
					name:        "design"
					description: "UX/UI design phase"
					status:      "done"
					schedule: {
						start_date:   "2026-01-01"
						end_date:     "2026-01-31"
						actual_start: "2026-01-02"
						actual_end:   "2026-01-28"
					}

					deliverables: {
						"wireframes": {
							name:        "wireframes"
							description: "Page wireframes for all routes"
							status:      "done"
							"@type":     {Feature: true, Documentation: true}
							effort: {estimated_hours: 16, actual_hours: 14}
							assigned_to: {person: "alice", role: "designer"}
							verification: {
								acceptance_criteria: "All 5 pages have approved wireframes"
							}

							tasks: {
								"homepage": {
									name:        "homepage"
									description: "Homepage wireframe"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 3}
									assigned_to: {person: "alice"}
									schedule: {actual_end: "2026-01-10"}
								}
								"about": {
									name:        "about"
									description: "About page wireframe"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 4}
									assigned_to: {person: "alice"}
									schedule: {actual_end: "2026-01-14"}
								}
								"contact": {
									name:        "contact"
									description: "Contact page wireframe"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 3}
									assigned_to: {person: "alice"}
									schedule: {actual_end: "2026-01-18"}
								}
								"blog": {
									name:        "blog"
									description: "Blog listing wireframe"
									status:      "done"
									effort: {estimated_hours: 2, actual_hours: 2}
									assigned_to: {person: "alice"}
									schedule: {actual_end: "2026-01-22"}
								}
								"blog-post": {
									name:        "blog-post"
									description: "Blog post detail wireframe"
									status:      "done"
									effort: {estimated_hours: 2, actual_hours: 2}
									assigned_to: {person: "alice"}
									schedule: {actual_end: "2026-01-24"}
								}
							}
						}
					}
				}
				"development": {
					name:        "development"
					description: "Frontend + backend implementation"
					status:      "in_progress"
					depends_on:  {"design": true}
					schedule: {
						start_date:   "2026-02-01"
						end_date:     "2026-03-15"
						deadline:     "2026-03-31"
						actual_start: "2026-02-03"
					}

					deliverables: {
						"frontend": {
							name:        "frontend"
							description: "React frontend implementation"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {estimated_hours: 40, actual_hours: 20}
							assigned_to: {person: "bob", role: "developer"}
							verification: {
								acceptance_criteria: "All pages render, lighthouse score > 90"
								command:             "npm run test && npm run lighthouse"
								automated:           true
							}

							tasks: {
								"setup": {
									name:        "setup"
									description: "Project scaffolding"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 3}
									assigned_to: {person: "bob"}
									schedule: {actual_end: "2026-02-04"}
								}
								"components": {
									name:        "components"
									description: "Shared UI components"
									status:      "done"
									depends_on:  {"setup": true}
									effort: {estimated_hours: 16, actual_hours: 12}
									assigned_to: {person: "bob"}
									schedule: {actual_end: "2026-02-10"}
								}
								"pages": {
									name:        "pages"
									description: "Route page implementations"
									status:      "in_progress"
									depends_on:  {"components": true}
									effort: {estimated_hours: 16, actual_hours: 5}
									assigned_to: {person: "bob"}
								}
								"integration": {
									name:        "integration"
									description: "API integration"
									status:      "not_started"
									depends_on:  {"pages": true}
									effort: {estimated_hours: 4}
									assigned_to: {person: "bob"}
								}
							}
						}
						"backend-api": {
							name:        "backend-api"
							description: "REST API implementation"
							status:      "not_started"
							"@type":     {Feature: true, Infrastructure: true}
							effort: {estimated_hours: 24}
							assigned_to: {person: "bob", role: "developer"}
							verification: {
								acceptance_criteria: "All endpoints return correct data, 100% test coverage"
								command:             "pytest --cov"
								automated:           true
							}

							tasks: {
								"schema": {
									name:        "schema"
									description: "Database schema design"
									status:      "not_started"
									effort: {estimated_hours: 4}
									assigned_to: {person: "bob"}
								}
								"endpoints": {
									name:        "endpoints"
									description: "API endpoint implementation"
									status:      "not_started"
									depends_on:  {"schema": true}
									effort: {estimated_hours: 16}
									assigned_to: {person: "bob"}
								}
								"deploy": {
									name:        "deploy"
									description: "API deployment to staging"
									status:      "not_started"
									depends_on:  {"endpoints": true}
									effort: {estimated_hours: 4}
									assigned_to: {person: "bob"}
								}
							}
						}
					}
				}
				"launch": {
					name:        "launch"
					description: "Go-live preparation and launch"
					status:      "not_started"
					depends_on:  {"development": true}
					schedule: {deadline: "2026-03-31"}
					gate: {
						type:      "manual_approval"
						condition: "All development deliverables verified"
					}

					deliverables: {
						"qa": {
							name:        "qa"
							description: "QA testing and bug fixes"
							status:      "not_started"
							"@type":     {Testing: true}
							effort: {estimated_hours: 16}
							verification: {
								acceptance_criteria: "Zero P0/P1 bugs open"
							}

							tasks: {
								"test-plan": {
									name:        "test-plan"
									description: "Write QA test plan"
									status:      "not_started"
									effort: {estimated_hours: 4}
								}
								"execute": {
									name:        "execute"
									description: "Execute test plan"
									status:      "not_started"
									depends_on:  {"test-plan": true}
									effort: {estimated_hours: 8}
								}
								"fix-bugs": {
									name:        "fix-bugs"
									description: "Fix discovered bugs"
									status:      "not_started"
									depends_on:  {"execute": true}
									effort: {estimated_hours: 4}
								}
							}
						}
						"go-live": {
							name:        "go-live"
							description: "Production deployment"
							status:      "not_started"
							depends_on:  {"qa": true}
							effort: {estimated_hours: 4}
							verification: {
								acceptance_criteria: "Site live at example.com"
								command:             "curl -sf https://example.com/"
								automated:           true
							}

							tasks: {
								"dns": {
									name:        "dns"
									description: "DNS cutover"
									status:      "not_started"
									effort: {estimated_hours: 1}
								}
								"deploy-prod": {
									name:        "deploy-prod"
									description: "Production deployment"
									status:      "not_started"
									depends_on:  {"dns": true}
									effort: {estimated_hours: 2}
								}
								"verify": {
									name:        "verify"
									description: "Post-deploy smoke test"
									status:      "not_started"
									depends_on:  {"deploy-prod": true}
									effort: {estimated_hours: 1}
								}
							}
						}
					}
				}
			}
		}

		"infra": {
			name:        "infra"
			description: "Infrastructure automation"
			status:      "in_progress"
			repo:        "git@example.com:infra.git"
			team:        ["charlie"]

			phases: {
				"monitoring": {
					name:        "monitoring"
					description: "Set up monitoring stack"
					status:      "in_progress"

					deliverables: {
						"prometheus": {
							name:        "prometheus"
							description: "Prometheus + Grafana deployment"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {estimated_hours: 8, actual_hours: 10}
							assigned_to: {person: "charlie"}
							verification: {
								acceptance_criteria: "Prometheus scraping all targets"
								command:             "curl -sf http://prometheus:9090/-/healthy"
								automated:           true
							}

							tasks: {
								"install": {
									name:        "install"
									description: "Install Prometheus"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 6}
									assigned_to: {person: "charlie"}
									schedule: {actual_end: "2026-01-15"}
								}
								"dashboards": {
									name:        "dashboards"
									description: "Create Grafana dashboards"
									status:      "done"
									depends_on:  {"install": true}
									effort: {estimated_hours: 4, actual_hours: 4}
									assigned_to: {person: "charlie"}
									schedule: {actual_end: "2026-01-20"}
								}
							}
						}
						"alerting": {
							name:        "alerting"
							description: "Alert rules and PagerDuty integration"
							status:      "in_progress"
							"@type":     {Infrastructure: true}
							depends_on:  {"prometheus": true}
							effort: {estimated_hours: 8, actual_hours: 2}
							assigned_to: {person: "charlie"}
							verification: {
								acceptance_criteria: "Alerts fire for CPU > 90%, disk > 80%"
							}

							tasks: {
								"rules": {
									name:        "rules"
									description: "Define alert rules"
									status:      "done"
									effort: {estimated_hours: 4, actual_hours: 2}
									assigned_to: {person: "charlie"}
									schedule: {actual_end: "2026-02-01"}
								}
								"pagerduty": {
									name:        "pagerduty"
									description: "PagerDuty webhook integration"
									status:      "not_started"
									depends_on:  {"rules": true}
									effort: {estimated_hours: 4}
									assigned_to: {person: "charlie"}
								}
							}
						}
					}
				}
			}
		}
	}
}

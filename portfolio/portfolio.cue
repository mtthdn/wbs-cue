// mthdn Portfolio — Infrastructure, Tools, Research
//
// This portfolio tracks 6 active projects across infrastructure automation,
// tooling development, and research applications of CUE.
//
// Usage:
//   cue vet ./portfolio/
//   cue export ./portfolio/ -e summary --out json
//   cue export ./portfolio/ -e toon --out text
//   cue export ./portfolio/ -e gantt --out text
package portfolio

import "quicue.ca/wbs/vocab"

portfolio: vocab.#Portfolio & {
	name:        "mthdn-portfolio"
	description: "Infrastructure, tools, research portfolio"
	status:      "in_progress"
	assigned_to: {person: "mthdn"}

	projects: {
		"quicue": {
			name:        "quicue"
			description: "CUE infrastructure framework - vocab, patterns, templates, examples"
			status:      "in_progress"
			repo:        "git@git.infra.grdn:quique/quicue.ca.git"
			domain:      "quicue.ca"
			team:        ["mthdn"]

			phases: {
				"core-vocab": {
					name:        "core-vocab"
					description: "Core vocabulary definitions for infrastructure"
					status:      "done"

					deliverables: {
						"vocab-definitions": {
							name:        "vocab-definitions"
							description: "Define core types, actions, context, resources, CLI"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "6 vocab files with complete type definitions"
								command:             "cd ~/quicue.ca && find vocab -name '*.cue' | wc -l | grep -q 6"
								automated:           true
							}

							tasks: {
								"types": {
									name:        "types"
									description: "Core type definitions"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"actions": {
									name:        "actions"
									description: "Action schema and registry"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"context": {
									name:        "context"
									description: "Context and environment schemas"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"patterns": {
					name:        "patterns"
					description: "Reusable infrastructure patterns"
					status:      "done"

					deliverables: {
						"pattern-library": {
							name:        "pattern-library"
							description: "Graph traversal, binding, deployment, networking patterns"
							status:      "done"
							"@type":     {Feature: true, Documentation: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "14 pattern files including graph, bind, deploy, network, projections"
								command:             "cd ~/quicue.ca && find patterns -name '*.cue' | wc -l | grep -q 14"
								automated:           true
							}

							tasks: {
								"graph-patterns": {
									name:        "graph-patterns"
									description: "Graph traversal and analysis patterns"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"binding-patterns": {
									name:        "binding-patterns"
									description: "Resource binding and validation"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"deployment-patterns": {
									name:        "deployment-patterns"
									description: "Deployment orchestration"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"network-patterns": {
									name:        "network-patterns"
									description: "Network topology patterns"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"templates": {
					name:        "templates"
					description: "Provider templates for infrastructure resources"
					status:      "in_progress"

					deliverables: {
						"provider-templates": {
							name:        "provider-templates"
							description: "29 provider templates (DNS, containers, VMs, storage, etc.)"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "All 29 provider templates with examples and READMEs"
							}

							tasks: {
								"core-providers": {
									name:        "core-providers"
									description: "DNS, container, VM, storage providers"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"specialized-providers": {
									name:        "specialized-providers"
									description: "Technitium, homelab, database providers"
									status:      "in_progress"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"provider-docs": {
									name:        "provider-docs"
									description: "Complete README for each provider"
									status:      "in_progress"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"examples": {
					name:        "examples"
					description: "Real-world usage examples"
					status:      "done"

					deliverables: {
						"example-collection": {
							name:        "example-collection"
							description: "10 examples covering major use cases"
							status:      "done"
							"@type":     {Documentation: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "10 working examples with documentation"
								command:             "cd ~/quicue.ca && find examples -mindepth 1 -maxdepth 1 -type d | wc -l | grep -q 10"
								automated:           true
							}

							tasks: {
								"basic-examples": {
									name:        "basic-examples"
									description: "Simple DNS, container, network examples"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"advanced-examples": {
									name:        "advanced-examples"
									description: "Complex multi-resource examples"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"documentation": {
					name:        "documentation"
					description: "CI, contributing guides, module docs"
					status:      "in_progress"

					deliverables: {
						"ci-setup": {
							name:        "ci-setup"
							description: "GitHub Actions CI with CUE validation"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "CI runs on every push, validates CUE"
								command:             "cd ~/quicue.ca && test -f .github/workflows/ci.yml"
								automated:           true
							}

							tasks: {
								"github-actions": {
									name:        "github-actions"
									description: "Set up GitHub Actions workflow"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"knowledge-graph": {
							name:        "knowledge-graph"
							description: ".kg file documenting project structure"
							status:      "done"
							"@type":     {Documentation: true}
							effort: {t_shirt: "S"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: ".kg file exists with project metadata"
								command:             "cd ~/quicue.ca && test -f .kg/knowledge.cue"
								automated:           true
							}

							tasks: {
								"kg-structure": {
									name:        "kg-structure"
									description: "Define .kg structure"
									status:      "done"
									effort: {t_shirt: "XS"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
			}
		}

		"uott": {
			name:        "uott"
			description: "University of Ottawa infrastructure project - apercue rename and consolidation"
			status:      "in_progress"
			repo:        "git@git.infra.grdn:apercue/apercue.git"
			domain:      "apercue.ca"
			team:        ["mthdn"]

			phases: {
				"1-foundation": {
					name:        "1-foundation"
					description: "Rename & Foundation - register apercue.ca, move repos to ~/uott/"
					status:      "done"

					deliverables: {
						"domain-setup": {
							name:        "domain-setup"
							description: "Register apercue.ca domain and configure DNS"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "S"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Domain registered at webnames.ca, DNS configured"
								command:             "python3 -c \"import socket; socket.getaddrinfo('apercue.ca', 80)\""
								automated:           true
							}

							tasks: {
								"register-domain": {
									name:        "register-domain"
									description: "Register apercue.ca"
									status:      "done"
									effort: {t_shirt: "XS"}
									assigned_to: {person: "mthdn"}
								}
								"configure-dns": {
									name:        "configure-dns"
									description: "Set up DNS records"
									status:      "done"
									effort: {t_shirt: "XS"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"repo-migration": {
							name:        "repo-migration"
							description: "Move all 5 repos to ~/uott/ and rename imports"
							status:      "done"
							"@type":     {Migration: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "All repos in ~/uott/, imports renamed, CUE vet passes"
								command:             "ls ~/uott/apercue ~/uott/infra-graph ~/uott/telfer ~/uott/sid-integration ~/uott/site"
								automated:           true
							}

							tasks: {
								"move-repos": {
									name:        "move-repos"
									description: "Move repos to ~/uott/"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"rename-imports": {
									name:        "rename-imports"
									description: "Replace quicue.ca with apercue.ca"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"update-ci": {
									name:        "update-ci"
									description: "Update CI configs"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"reverse-proxy": {
							name:        "reverse-proxy"
							description: "Configure Caddy for apercue.ca subdomains"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "cat.apercue.ca and imp.apercue.ca accessible"
								command:             "curl -sS -o /dev/null -w '%{http_code}' http://cat.apercue.ca/"
								automated:           true
							}

							tasks: {
								"caddyfile": {
									name:        "caddyfile"
									description: "Add Caddyfile blocks"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"test-routes": {
									name:        "test-routes"
									description: "Verify routing works"
									status:      "done"
									effort: {t_shirt: "XS"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"2-build-pipeline": {
					name:        "2-build-pipeline"
					description: "Build Pipeline Completion - CUE precomputes all analytical outputs"
					status:      "not_started"
					depends_on:  {"1-foundation": true}

					deliverables: {
						"precompute-pipeline": {
							name:        "precompute-pipeline"
							description: "Move analysis from Python to CUE exports"
							status:      "not_started"
							"@type":     {Refactor: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Zone, risk, vizdata all generated by CUE"
							}

							tasks: {
								"zone-precompute": {
									name:        "zone-precompute"
									description: "Zone analysis via CUE export"
									status:      "not_started"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"risk-precompute": {
									name:        "risk-precompute"
									description: "Risk analysis via CUE export"
									status:      "not_started"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"vizdata-precompute": {
									name:        "vizdata-precompute"
									description: "VizData JSON via CUE"
									status:      "not_started"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"deprecate-analysis": {
									name:        "deprecate-analysis"
									description: "Remove Python analysis.py"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"integration-test": {
							name:        "integration-test"
							description: "CI integration test for full pipeline"
							status:      "not_started"
							"@type":     {Testing: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "CI job validates end-to-end pipeline"
							}

							tasks: {
								"ci-job": {
									name:        "ci-job"
									description: "Add integration test job"
									status:      "not_started"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"3-telfer": {
					name:        "3-telfer"
					description: "Telfer Completion - All 21 VMs submission-ready"
					status:      "not_started"
					depends_on:  {"1-foundation": true}

					deliverables: {
						"intake-pipeline": {
							name:        "intake-pipeline"
							description: "Commit intake pipeline and archetypes"
							status:      "not_started"
							"@type":     {Feature: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "generate_overlays.py committed"
							}

							tasks: {
								"commit-scripts": {
									name:        "commit-scripts"
									description: "Commit intake scripts"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"update-imports": {
									name:        "update-imports"
									description: "Update CUE imports to apercue.ca"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"complete-data": {
							name:        "complete-data"
							description: "Fill all TODO fields for 21 VMs"
							status:      "not_started"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Zero TODO fields across all VMs"
							}

							tasks: {
								"fill-todos": {
									name:        "fill-todos"
									description: "Complete all TBD/TODO fields"
									status:      "not_started"
									effort: {t_shirt: "XL"}
									assigned_to: {person: "mthdn"}
								}
								"validate-sids": {
									name:        "validate-sids"
									description: "Validate SID documents"
									status:      "not_started"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"4-consolidation": {
					name:        "4-consolidation"
					description: "Consolidation & Polish - Public-facing quality"
					status:      "not_started"
					depends_on:  {"2-build-pipeline": true, "3-telfer": true}

					deliverables: {
						"public-site": {
							name:        "public-site"
							description: "Rebrand public site to apercue"
							status:      "not_started"
							"@type":     {Feature: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Graph explorer live at apercue.ca"
							}

							tasks: {
								"rebrand": {
									name:        "rebrand"
									description: "Update site branding"
									status:      "not_started"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"cleanup": {
							name:        "cleanup"
							description: "Archive old code and update docs"
							status:      "not_started"
							"@type":     {Documentation: true}
							effort: {t_shirt: "S"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "No orphaned code, docs updated"
							}

							tasks: {
								"archive-repos": {
									name:        "archive-repos"
									description: "Archive recueil and dead code"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
			}
		}

		"finglonger": {
			name:        "finglonger"
			description: "Futurama MUD with realm federation and knowledge graph"
			status:      "in_progress"
			repo:        "git@git.infra.grdn:quique/mud-futurama.git"
			domain:      "finglonger.quique.ca"
			team:        ["mthdn"]

			phases: {
				"core-engine": {
					name:        "core-engine"
					description: "MUD server core with WebSocket and HTTP APIs"
					status:      "done"

					deliverables: {
						"server-foundation": {
							name:        "server-foundation"
							description: "WebSocket + HTTP server with basic MUD functionality"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Server running on port 8800, WebSocket and HTTP working"
							}

							tasks: {
								"websocket-server": {
									name:        "websocket-server"
									description: "Implement WebSocket server"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"http-api": {
									name:        "http-api"
									description: "HTTP API endpoints"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"health-check": {
									name:        "health-check"
									description: "Health check endpoint"
									status:      "done"
									effort: {t_shirt: "XS"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"realm-federation": {
							name:        "realm-federation"
							description: "74 realms with Kerberos-style trust relationships"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "74 realms defined, trust graph navigable, BFS pathfinding"
							}

							tasks: {
								"realm-definitions": {
									name:        "realm-definitions"
									description: "Define 74 Futurama realms in CUE"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"trust-graph": {
									name:        "trust-graph"
									description: "Implement trust relationships"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"path-calculation": {
									name:        "path-calculation"
									description: "BFS pathfinding for realm access"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"content": {
					name:        "content"
					description: "Episode transcripts, actions, knowledge graph"
					status:      "done"

					deliverables: {
						"action-corpus": {
							name:        "action-corpus"
							description: "9,490 actions from 122 episode transcripts"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "122 episode files, 9,490+ actions, schema validated"
							}

							tasks: {
								"transcript-extraction": {
									name:        "transcript-extraction"
									description: "Extract actions from episodes"
									status:      "done"
									effort: {t_shirt: "XL"}
									assigned_to: {person: "mthdn"}
								}
								"action-schema": {
									name:        "action-schema"
									description: "Define action CUE schema"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"memory-system": {
							name:        "memory-system"
							description: "Planescape:Torment style dialogue and NPC memory"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "NPC memory persists, dialogue trees work"
							}

							tasks: {
								"memory-backend": {
									name:        "memory-backend"
									description: "Implement memory storage"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"dialogue-engine": {
									name:        "dialogue-engine"
									description: "Dialogue tree system"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"deployment": {
					name:        "deployment"
					description: "Docker deployment and live hosting"
					status:      "done"

					deliverables: {
						"docker-deployment": {
							name:        "docker-deployment"
							description: "Docker Compose for local deployment"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "docker-compose.yml works, containers start cleanly"
								command:             "cd ~/qc-eco/mud-futurama && docker compose config"
								automated:           true
							}

							tasks: {
								"containerfile": {
									name:        "containerfile"
									description: "Write Containerfile"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"docker-compose": {
									name:        "docker-compose"
									description: "Create docker-compose.yml"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"live-deployment": {
							name:        "live-deployment"
							description: "Deploy to finglonger.quique.ca via GitLab CI"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Live at finglonger.quique.ca, GitLab CI working"
							}

							tasks: {
								"gitlab-ci": {
									name:        "gitlab-ci"
									description: "Set up GitLab CI pipeline"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"enrichment": {
					name:        "enrichment"
					description: "Overnight compute for embeddings and combat profiles"
					status:      "in_progress"

					deliverables: {
						"action-embeddings": {
							name:        "action-embeddings"
							description: "Compute embeddings for 6,596 actions"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Embeddings computed, stored in overnight/"
							}

							tasks: {
								"embedding-pipeline": {
									name:        "embedding-pipeline"
									description: "Build embedding compute pipeline"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"combat-profiles": {
							name:        "combat-profiles"
							description: "Generate combat profiles for entities"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Combat profiles generated for main entities"
							}

							tasks: {
								"profile-generation": {
									name:        "profile-generation"
									description: "Generate entity combat stats"
									status:      "in_progress"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
			}
		}

		"lacuene": {
			name:        "lacuene"
			description: "Neural crest gene reconciliation using CUE lattice unification"
			status:      "in_progress"
			repo:        "git@git.infra.grdn:quique/lacuene.git"
			team:        ["mthdn"]

			phases: {
				"data-sources": {
					name:        "data-sources"
					description: "Integrate 16 biomedical databases"
					status:      "done"

					deliverables: {
						"normalizers": {
							name:        "normalizers"
							description: "16 normalizer scripts for data sources"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "All 16 sources have normalizers"
								command:             "cd ~/lacuene && ls -1 data/ | wc -l | grep -q 17"
								automated:           true
							}

							tasks: {
								"go-omim-hpo": {
									name:        "go-omim-hpo"
									description: "GO, OMIM, HPO normalizers"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"uniprot-facebase": {
									name:        "uniprot-facebase"
									description: "UniProt, FaceBase normalizers"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"clinical-sources": {
									name:        "clinical-sources"
									description: "ClinVar, PubMed, ClinicalTrials normalizers"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"genomic-sources": {
									name:        "genomic-sources"
									description: "gnomAD, GTEx, STRING normalizers"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"specialty-sources": {
									name:        "specialty-sources"
									description: "NIH Reporter, Orphanet, OpenTargets, models, structures"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"schema-definition": {
							name:        "schema-definition"
							description: "CUE schema with 90+ fields from 16 sources"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "#Gene type unifies all sources"
							}

							tasks: {
								"gene-schema": {
									name:        "gene-schema"
									description: "Define #Gene type"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"projections": {
					name:        "projections"
					description: "Computed views and analysis"
					status:      "done"

					deliverables: {
						"gap-analysis": {
							name:        "gap-analysis"
							description: "Research gap reports and priority scoring"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Gap reports generated, weighted scores computed"
							}

							tasks: {
								"gap-projection": {
									name:        "gap-projection"
									description: "Implement gap analysis projections"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"dashboard": {
							name:        "dashboard"
							description: "Grant Gap Finder web dashboard"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Single-file HTML dashboard generated"
							}

							tasks: {
								"site-generator": {
									name:        "site-generator"
									description: "Build dashboard generator"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"deployment": {
					name:        "deployment"
					description: "Deployment pipeline and documentation"
					status:      "in_progress"

					deliverables: {
						"justfile": {
							name:        "justfile"
							description: "Complete build automation with just"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "All pipeline steps automated"
								command:             "cd ~/lacuene && just --list"
								automated:           true
							}

							tasks: {
								"recipes": {
									name:        "recipes"
									description: "Write justfile recipes"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"live-deployment": {
							name:        "live-deployment"
							description: "Deploy dashboard to public URL"
							status:      "in_progress"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "S"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Dashboard live and accessible"
							}

							tasks: {
								"deploy-script": {
									name:        "deploy-script"
									description: "Create deployment script"
									status:      "in_progress"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
			}
		}

		"infosphere": {
			name:        "infosphere"
			description: "Futurama-themed CTF platform with network simulation"
			status:      "in_progress"
			repo:        "git@git.infra.grdn:quique/infosphere.git"
			team:        ["mthdn"]

			phases: {
				"0-enrichment": {
					name:        "0-enrichment"
					description: "LLM enrichment of episode manifests"
					status:      "in_progress"

					deliverables: {
						"manifest-enrichment": {
							name:        "manifest-enrichment"
							description: "LLM passes on episode manifests"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Enriched manifests for all episodes"
							}

							tasks: {
								"llm-passes": {
									name:        "llm-passes"
									description: "Run qwen2.5 enrichment passes"
									status:      "in_progress"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"1-cue-graph": {
					name:        "1-cue-graph"
					description: "CUE graph generation from episodes"
					status:      "done"

					deliverables: {
						"graph-pipeline": {
							name:        "graph-pipeline"
							description: "CUE-based graph generation pipeline"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Episode manifests generate network graphs"
							}

							tasks: {
								"schema": {
									name:        "schema"
									description: "Define network schema in CUE"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"generators": {
									name:        "generators"
									description: "Build graph generators"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"2-pipeline": {
					name:        "2-pipeline"
					description: "Full build pipeline from source to deployable CTF"
					status:      "done"

					deliverables: {
						"build-system": {
							name:        "build-system"
							description: "Complete Makefile build system"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "make all produces deployable CTF"
							}

							tasks: {
								"makefile": {
									name:        "makefile"
									description: "Write comprehensive Makefile"
									status:      "done"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"3-materialization": {
					name:        "3-materialization"
					description: "Docker and LXC materialization"
					status:      "in_progress"

					deliverables: {
						"docker-compose": {
							name:        "docker-compose"
							description: "Docker Compose for local play"
							status:      "done"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "make play works locally"
							}

							tasks: {
								"episode-compose": {
									name:        "episode-compose"
									description: "Per-episode docker-compose files"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"provision-verify": {
									name:        "provision-verify"
									description: "Provision and verification scripts"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"lxc-network": {
							name:        "lxc-network"
							description: "PLANET.EXPRESS LXC network on Proxmox"
							status:      "not_started"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "XL"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "5-10 LXC containers running with real DNS"
							}

							tasks: {
								"lxc-setup": {
									name:        "lxc-setup"
									description: "Create LXC containers"
									status:      "not_started"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"dns-integration": {
									name:        "dns-integration"
									description: "PowerDNS integration"
									status:      "not_started"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"ssh-access": {
									name:        "ssh-access"
									description: "xterm.js or direct SSH"
									status:      "not_started"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"4-live-play": {
					name:        "4-live-play"
					description: "Browser integration and game experience"
					status:      "in_progress"

					deliverables: {
						"websocket-bridge": {
							name:        "websocket-bridge"
							description: "WebSocket bridge agent for browser play"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Browser can connect and play"
							}

							tasks: {
								"agent": {
									name:        "agent"
									description: "Build bridge agent"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"browser-client": {
									name:        "browser-client"
									description: "Browser integration"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
							}
						}

						"registry-images": {
							name:        "registry-images"
							description: "Pre-baked images for fast start"
							status:      "not_started"
							"@type":     {Infrastructure: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "Cold start <30s with registry images"
							}

							tasks: {
								"image-baking": {
									name:        "image-baking"
									description: "Commit and push images"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"registry-compose": {
									name:        "registry-compose"
									description: "Create registry-based compose file"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
			}
		}

		"wbs-cue": {
			name:        "wbs-cue"
			description: "Work Breakdown Structure toolkit in CUE (this project)"
			status:      "in_progress"
			repo:        "git@git.infra.grdn:quique/wbs-cue.git"
			team:        ["mthdn"]

			phases: {
				"schema": {
					name:        "schema"
					description: "Core WBS schema definitions"
					status:      "done"

					deliverables: {
						"vocab": {
							name:        "vocab"
							description: "5-level hierarchy: Portfolio, Project, Phase, Deliverable, Task"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "M"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "All vocab types defined with validation"
								command:             "cd /home/mthdn/wbs-cue && cue vet ./vocab/"
								automated:           true
							}

							tasks: {
								"node-types": {
									name:        "node-types"
									description: "Define WBS node types"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"enums": {
									name:        "enums"
									description: "Status, priority, health enums"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
								"effort-schedule": {
									name:        "effort-schedule"
									description: "Effort and schedule types"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"patterns": {
					name:        "patterns"
					description: "Reusable WBS patterns"
					status:      "done"

					deliverables: {
						"rollup-patterns": {
							name:        "rollup-patterns"
							description: "Status rollup, burndown, milestone tracking"
							status:      "done"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "StatusRollup, BurndownData, MilestoneTracker work"
								command:             "cd /home/mthdn/wbs-cue && cue vet ./patterns/"
								automated:           true
							}

							tasks: {
								"status-rollup": {
									name:        "status-rollup"
									description: "Hierarchical status aggregation"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"burndown": {
									name:        "burndown"
									description: "Burndown data computation"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"milestones": {
									name:        "milestones"
									description: "Milestone tracking"
									status:      "done"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"projections": {
					name:        "projections"
					description: "Output format projections"
					status:      "in_progress"

					deliverables: {
						"export-formats": {
							name:        "export-formats"
							description: "TOON, Mermaid Gantt, CSV projections"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "All projections produce valid output"
							}

							tasks: {
								"toon": {
									name:        "toon"
									description: "TOON text format"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"gantt": {
									name:        "gantt"
									description: "Mermaid Gantt charts"
									status:      "done"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"csv": {
									name:        "csv"
									description: "CSV export"
									status:      "in_progress"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}

				"portfolio": {
					name:        "portfolio"
					description: "Real portfolio data for mthdn projects"
					status:      "in_progress"

					deliverables: {
						"portfolio-data": {
							name:        "portfolio-data"
							description: "Complete portfolio with 6 real projects"
							status:      "in_progress"
							"@type":     {Feature: true}
							effort: {t_shirt: "L"}
							assigned_to: {person: "mthdn"}
							verification: {
								acceptance_criteria: "portfolio.cue validates, all 6 projects complete"
								command:             "cd /home/mthdn/wbs-cue && cue vet ./portfolio/"
								automated:           true
							}

							tasks: {
								"project-inspection": {
									name:        "project-inspection"
									description: "Inspect repos for current state"
									status:      "in_progress"
									effort: {t_shirt: "M"}
									assigned_to: {person: "mthdn"}
								}
								"portfolio-cue": {
									name:        "portfolio-cue"
									description: "Write portfolio.cue"
									status:      "in_progress"
									effort: {t_shirt: "L"}
									assigned_to: {person: "mthdn"}
								}
								"output-wiring": {
									name:        "output-wiring"
									description: "Wire up rollup and projections"
									status:      "not_started"
									effort: {t_shirt: "S"}
									assigned_to: {person: "mthdn"}
								}
							}
						}
					}
				}
			}
		}
	}
}

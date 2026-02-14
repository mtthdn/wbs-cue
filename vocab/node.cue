// Five-level WBS hierarchy: Portfolio → Project → Phase → Deliverable → Task
//
// Each level is a distinct type with level-appropriate fields.
// Struct-as-set pattern (from quicue.ca) for tags, dependencies, and @type.
//
// Usage:
//   import "quicue.ca/wbs/vocab"
//   myPortfolio: vocab.#Portfolio & { name: "my-portfolio", ... }
package vocab

// Common fields embedded in all WBS levels
#WBSCommon: {
	name:         string
	description:  string
	status:       #Status
	priority?:    #Priority
	tags?:        {[string]: true}  // struct-as-set
	depends_on?:  {[string]: true}  // cross-item dependencies
	effort?:      #Effort
	schedule?:    #Schedule
	assigned_to?: #Assignment
	"@type"?:     {[string]: true}  // semantic work type tags
	...
}

// Level 1: Portfolio — top-level container for all projects
#Portfolio: #WBSCommon & {
	projects: {[Name=string]: #Project & {name: Name}}
}

// Level 2: Project — a coherent body of work with its own repo/domain
#Project: #WBSCommon & {
	repo?:   string
	remote?: string
	domain?: string
	team?:   [...string]
	phases:  {[Name=string]: #Phase & {name: Name}}
}

// Level 3: Phase — a logical grouping within a project
#Phase: #WBSCommon & {
	deliverables: {[Name=string]: #Deliverable & {name: Name}}
	gate?:        #GateCondition
}

// Level 4: Deliverable — a verifiable outcome
#Deliverable: #WBSCommon & {
	tasks:        {[Name=string]: #Task & {name: Name}}
	verification: #Verification
}

// Level 5: Task — atomic work unit (leaf node, no children)
#Task: #WBSCommon & {
	verification?: #Verification
}

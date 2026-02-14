// Work type registry for WBS items.
// Follows quicue.ca struct-as-set convention: "@type": {Feature: true}
package vocab

#WorkTypeEntry: {
	description:       string
	default_priority?: #Priority
}

#WorkTypeRegistry: {
	[string]: #WorkTypeEntry
}

work_types: #WorkTypeRegistry & {
	Feature:        {description: "New functionality"}
	BugFix:         {description: "Fix defective behavior", default_priority: "high"}
	Refactor:       {description: "Restructure without behavior change"}
	Infrastructure: {description: "Build/CI/deploy/hosting work"}
	Documentation:  {description: "Docs, wiki, README, design docs"}
	Research:       {description: "Investigation, spike, proof of concept"}
	Security:       {description: "Security hardening, audit, CVE response", default_priority: "critical"}
	Migration:      {description: "Move data, services, or repos between systems"}
	Testing:        {description: "Test creation, coverage improvement"}
	DevEx:          {description: "Developer experience improvements"}
}

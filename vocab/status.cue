// Status, priority, health, and gate condition enums for WBS items.
package vocab

#Status: "not_started" | "in_progress" | "done" | "blocked" | "cancelled"

#Priority: "critical" | "high" | "medium" | "low"

#Health: "on_track" | "at_risk" | "off_track" | "completed"

#GateCondition: {
	type:         "auto" | "manual_approval" | "blocked_until"
	condition?:   string
	approved_by?: string
	approved_at?: string & =~"^\\d{4}-\\d{2}-\\d{2}"
}

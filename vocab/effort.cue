// Effort, schedule, and assignment schemas for WBS items.
package vocab

#TShirtSize: "XS" | "S" | "M" | "L" | "XL"

// Canonical hours per t-shirt size
#TShirtHours: {
	XS: 2
	S:  4
	M:  8
	L:  16
	XL: 32
}

#Effort: {
	estimated_hours?: number & >=0
	actual_hours?:    number & >=0
	t_shirt?:         #TShirtSize
	story_points?:    number & >=0
}

#Schedule: {
	start_date?:   string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	end_date?:     string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	deadline?:     string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	actual_start?: string & =~"^\\d{4}-\\d{2}-\\d{2}$"
	actual_end?:   string & =~"^\\d{4}-\\d{2}-\\d{2}$"
}

#Assignment: {
	person?: string
	team?:   string
	role?:   string
}

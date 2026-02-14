// Critical path analysis via forward pass through the WBS dependency graph.
// Finds the longest effort-weighted chain and identifies bottlenecks.
package patterns

import "list"

// #CriticalPath — Find the longest effort-weighted chain
#CriticalPath: {
	Graph: #WBSGraph

	_items: {
		for rname, r in Graph.resources {
			(rname): {
				name:  rname
				depth: r._depth
				effort_hours: [
					if r._effort != _|_ && r._effort.estimated_hours != _|_ {r._effort.estimated_hours},
					if r._effort != _|_ && r._effort.t_shirt != _|_ {
						{XS: 2, S: 4, M: 8, L: 16, XL: 32}[r._effort.t_shirt]
					},
					0,
				][0]
				path: r._path
			}
		}
	}

	// For each leaf, sum effort along its path
	_leafPaths: [
		for rname, _ in Graph.leaves {
			let _path = _items[rname].path
			name:         rname
			path:         _path
			total_effort: list.Sum([for p in _path {_items[p].effort_hours}])
		},
	]

	_sorted: list.Sort(_leafPaths, {x: {}, y: {}, less: x.total_effort > y.total_effort})

	critical_path: [
		if len(_sorted) > 0 {_sorted[0].path},
		[],
	][0]

	total_duration: [
		if len(_sorted) > 0 {_sorted[0].total_effort},
		0,
	][0]

	_critSet: {for _, p in critical_path {(p): true}}

	items: {
		for rname, item in _items {
			(rname): {
				name:             item.name
				effort_hours:     item.effort_hours
				on_critical_path: _critSet[rname] != _|_
			}
		}
	}

	_critWithDeps: [
		for p in critical_path {
			name:       p
			dependents: len([for k, _ in Graph.graph.dependents[p] {k}])
		},
	]
	_sortedCrit: list.Sort(_critWithDeps, {x: {}, y: {}, less: x.dependents > y.dependents})
	bottleneck: [
		if len(_sortedCrit) > 0 {_sortedCrit[0].name},
		"",
	][0]
}

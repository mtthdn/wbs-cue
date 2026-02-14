#!/usr/bin/env python3
"""
Compute WBS dependency graph externally (Python topological sort).

Reads flattened WBS nodes from CUE, computes everything #InfraGraph would:
depth, ancestors, dependents, topology, roots, leaves, criticality, SPOF.

Usage:
    # From repo root — defaults to ./examples/demo/
    python3 tools/graph.py

    # Specify a package
    python3 tools/graph.py ./portfolio/

    # Impact query
    python3 tools/graph.py ./examples/demo/ --impact website

    # Output pre-computed depth for CUE consumption
    python3 tools/graph.py ./examples/demo/ --cue-depth
"""
import json
import subprocess
import sys
from collections import defaultdict, deque


def export_flat(pkg_path: str) -> dict:
    """Run cue export -e flat to get flattened WBS nodes."""
    if pkg_path == "-":
        return json.load(sys.stdin)
    cmd = ["cue", "export", pkg_path, "-e", "flat", "--out", "json"]
    result = subprocess.run(cmd, capture_output=True, text=True, timeout=30)
    if result.returncode != 0:
        print(f"cue export failed: {result.stderr.strip()}", file=sys.stderr)
        sys.exit(1)
    return json.loads(result.stdout)


def build_graph(nodes: dict) -> tuple[dict, dict]:
    """Build adjacency lists from flat nodes. Returns (children, parents)."""
    children = defaultdict(set)  # node -> set of nodes that depend on it
    parents = defaultdict(set)   # node -> set of nodes it depends on
    for name, node in nodes.items():
        deps = node.get("depends_on", {})
        for dep in deps:
            parents[name].add(dep)
            children[dep].add(name)
    return children, parents


def toposort(nodes: dict, parents: dict) -> list[str]:
    """Kahn's algorithm. Returns nodes in topological order (roots first)."""
    in_degree = {n: len(parents.get(n, set())) for n in nodes}
    queue = deque(n for n, d in in_degree.items() if d == 0)
    order = []
    while queue:
        node = queue.popleft()
        order.append(node)
        for child in sorted(children.get(node, set())):
            in_degree[child] -= 1
            if in_degree[child] == 0:
                queue.append(child)
    if len(order) != len(nodes):
        remaining = set(nodes) - set(order)
        print(f"WARNING: cycle detected, {len(remaining)} nodes unreachable: {remaining}",
              file=sys.stderr)
    return order


def compute_depth(order: list[str], parents: dict) -> dict[str, int]:
    """Compute depth for each node (max parent depth + 1)."""
    depth = {}
    for node in order:
        if not parents.get(node):
            depth[node] = 0
        else:
            depth[node] = max(depth.get(p, 0) for p in parents[node]) + 1
    return depth


def compute_ancestors(order: list[str], parents: dict) -> dict[str, set]:
    """Compute transitive ancestors for each node."""
    ancestors = {n: set() for n in order}
    for node in order:
        for p in parents.get(node, set()):
            ancestors[node].add(p)
            ancestors[node] |= ancestors[p]
    return ancestors


def compute_dependents(nodes: dict, ancestors: dict) -> dict[str, set]:
    """Compute transitive dependents (inverse of ancestors)."""
    dependents = {n: set() for n in nodes}
    for node, ancs in ancestors.items():
        for anc in ancs:
            dependents[anc].add(node)
    return dependents


def compute_topology(depth: dict) -> dict[int, list[str]]:
    """Group nodes by depth layer."""
    layers = defaultdict(list)
    for node, d in depth.items():
        layers[d].append(node)
    return dict(sorted(layers.items()))


def criticality_rank(dependents: dict) -> list[dict]:
    """Rank nodes by number of transitive dependents."""
    ranked = [
        {"name": n, "dependents": len(deps)}
        for n, deps in dependents.items()
    ]
    return sorted(ranked, key=lambda x: -x["dependents"])


def find_spof(nodes: dict, depth: dict, dependents: dict) -> list[dict]:
    """Find single points of failure (no peer of same type at same layer)."""
    # Group by (type, depth)
    type_layer = defaultdict(set)
    for name, node in nodes.items():
        for t in node.get("@type", {}):
            type_layer[(t, depth[name])].add(name)

    spofs = []
    for name, deps in dependents.items():
        if not deps:
            continue
        node = nodes[name]
        types = list(node.get("@type", {}).keys())
        d = depth[name]
        has_peer = any(
            len(type_layer.get((t, d), set()) - {name}) > 0
            for t in types
        )
        if not has_peer:
            spofs.append({
                "name": name,
                "dependents": len(deps),
                "types": types,
                "depth": d,
            })
    return sorted(spofs, key=lambda x: -x["dependents"])


def impact_query(target: str, dependents: dict) -> dict:
    """What breaks if target slips?"""
    affected = sorted(dependents.get(target, set()))
    return {
        "target": target,
        "affected": affected,
        "affected_count": len(affected),
    }


def blast_radius(target: str, depth: dict, dependents: dict) -> dict:
    """Full blast radius with rollback/startup order."""
    affected = dependents.get(target, set())
    # Rollback: deepest first, then target
    rollback = sorted(affected, key=lambda n: -depth[n]) + [target]
    return {
        "target": target,
        "affected_count": len(affected),
        "rollback_order": rollback,
        "startup_order": list(reversed(rollback)),
    }


def format_cue_depth(depth: dict) -> str:
    """Output CUE-compatible Precomputed depth block."""
    lines = ["Precomputed: depth: {"]
    for name in sorted(depth, key=lambda n: (depth[n], n)):
        lines.append(f'\t"{name}": {depth[name]}')
    lines.append("}")
    return "\n".join(lines)


if __name__ == "__main__":
    pkg = sys.argv[1] if len(sys.argv) > 1 and not sys.argv[1].startswith("--") else "./examples/demo/"
    flags = set(sys.argv[1:])

    nodes = export_flat(pkg)
    children, parents = build_graph(nodes)

    order = toposort(nodes, parents)
    depth = compute_depth(order, parents)
    ancestors = compute_ancestors(order, parents)
    dependents = compute_dependents(nodes, ancestors)
    topology = compute_topology(depth)
    roots = [n for n, d in depth.items() if d == 0]
    leaves = [n for n in nodes if not children.get(n)]

    if "--cue-depth" in flags:
        print(format_cue_depth(depth))
        sys.exit(0)

    if any(f.startswith("--impact") for f in flags):
        # Find target after --impact
        args = sys.argv[1:]
        idx = next(i for i, a in enumerate(args) if a == "--impact")
        target = args[idx + 1]
        result = impact_query(target, dependents)
        print(json.dumps(result, indent=2))
        sys.exit(0)

    if "--blast" in flags:
        args = sys.argv[1:]
        idx = next(i for i, a in enumerate(args) if a == "--blast")
        target = args[idx + 1]
        result = blast_radius(target, depth, dependents)
        print(json.dumps(result, indent=2))
        sys.exit(0)

    # Full analysis
    result = {
        "nodes": len(nodes),
        "edges": sum(len(p) for p in parents.values()),
        "max_depth": max(depth.values()) if depth else 0,
        "roots": roots,
        "leaves": sorted(leaves),
        "topology": {f"layer_{k}": sorted(v) for k, v in topology.items()},
        "criticality": criticality_rank(dependents)[:20],
        "spof": find_spof(nodes, depth, dependents),
        "metrics": {
            "total_nodes": len(nodes),
            "total_edges": sum(len(p) for p in parents.values()),
            "root_count": len(roots),
            "leaf_count": len(leaves),
            "max_depth": max(depth.values()) if depth else 0,
        },
    }
    print(json.dumps(result, indent=2))

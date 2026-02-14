.PHONY: validate examples all summary toon gantt csv json clean vendor graph impact blast

# ─── Validation ────────────────────────────────
validate:
	cue vet ./vocab/ ./patterns/ ./projections/

examples:
	cue vet ./examples/demo/ ./examples/tiny/

all: validate examples

# ─── Analysis (CUE only) ─────────────────────
summary:
	cue export ./examples/demo/ -e summary --out json

rollup:
	cue export ./examples/demo/ -e rollup --out json

# ─── Graph analysis (Python) ─────────────────
# Works on any size portfolio — bypasses CUE transitive closure
graph:
	python3 tools/graph.py $(or $(PKG),./examples/demo/)

impact:
	python3 tools/graph.py $(or $(PKG),./examples/demo/) --impact $(TARGET)

blast:
	python3 tools/graph.py $(or $(PKG),./examples/demo/) --blast $(TARGET)

cue-depth:
	python3 tools/graph.py $(or $(PKG),./examples/demo/) --cue-depth

# ─── Exports ──────────────────────────────────
json:
	cue export ./examples/demo/ --out json

toon:
	cue export ./examples/demo/ -e toon --out text

gantt:
	cue export ./examples/demo/ -e gantt --out text

csv:
	cue export ./examples/demo/ -e csv --out text

# ─── Vendor ───────────────────────────────────
vendor:
	mkdir -p cue.mod/pkg/quicue.ca/patterns cue.mod/pkg/quicue.ca/vocab
	cp ~/quicue.ca/patterns/graph.cue cue.mod/pkg/quicue.ca/patterns/
	cp ~/quicue.ca/vocab/resource.cue cue.mod/pkg/quicue.ca/vocab/
	cp ~/quicue.ca/vocab/actions.cue cue.mod/pkg/quicue.ca/vocab/

clean:
	rm -rf cue.mod/pkg/

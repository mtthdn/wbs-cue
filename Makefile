.PHONY: validate examples all summary toon gantt csv json clean vendor

# ─── Validation ────────────────────────────────
validate:
	cue vet ./vocab/ ./patterns/ ./projections/

examples:
	cue vet ./examples/demo/

all: validate examples

# ─── Analysis ─────────────────────────────────
summary:
	cue export ./examples/demo/ -e summary --out json

rollup:
	cue export ./examples/demo/ -e rollup --out json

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

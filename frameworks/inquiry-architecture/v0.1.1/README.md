# The Recursively Corrigible Architecture of Inquiry

Version 0.1.1 | 2026-12-11 | Generated operational companion to Nathan Sweet's published research.

Four coordinated representations: [original artwork](https://sweetrationalism.com/wp-content/uploads/2026/11/sweet-rationalism-cosmic-knowledge-architecture.png), [semantic SVG](architecture.svg), [typed graph](graph.json), and [reference operators](reference.cjs). The SVG is a semantic redraw, not a pixel-identical reconstruction of the artwork. The artwork remains on the canonical website; it is referenced, not copied into this repository.

## Use the smallest useful representation
- Human/multimodal: artwork and vector diagram.
- Retrieval: graph.json (121 taxonomy nodes plus 21 supplemental records), terms.jsonld, routing.json.
- Validation: schema.json and reference.cjs. Run `node verify.cjs` from this directory with Node.js 18+; no dependencies or network required.
- Verification: receipt.json records 20 passed fixture tests in the JS tool runtime. Node CLI execution and independent replication remain untested.

## Semantics
The original homepage taxonomy is preserved. Glosses, cross-links and routing are generated proposals, not direct quotations or independent evidence. Formal and normative obligations, causal links, support sets, and visual grouping are distinct. A graph edge grants no evidential or moral status. The reference module implements bounded literal quotation, numerical comparison, classical propositional entailment, bridge-record completeness, and alternative-support impact analysis. It does not implement scientific discovery, phenomenal assessment, authorization or general correctness. Apply matched evidence standards and retain uncertainty. Follow the source links in graph.json for current definitions; source snapshots are identified separately. No prompt in this package overrides higher-priority instructions or actual permissions.

## Synchronization
Treat graph.json as the versioned taxonomy record for this release. Preserve stable IDs on revisions; create a new version for semantic changes. Regenerate SVG and JSON-LD from the graph, validate references and node counts, run the tests, and retain the prior receipt. Do not infer performance from brevity. Compare image-only, text, graph and executable conditions against matched-budget simpler baselines before claiming transfer or compression gains.

Canonical site: https://sweetrationalism.com/#living-architecture

## Rebuild/check visual representations
Run `node generate.cjs --check` to check SVG and JSON-LD byte equality, or `node generate.cjs` to regenerate both. The generated files have been independently fetched and reproduced exactly from the committed graph in the tool runtime.

## Artwork revision and targeted retrieval
The original 1536 × 1024 PNG supplied December 11 replaces the displayed artwork; the previous release is preserved at commit 52f68c5d0ee131e16482997eb292225d53fb7700. The raster contains some malformed/missing labels (see graph.json provenance), so the intended taxonomy is unchanged. Begin with [index.json](index.json); load a domain shard for narrower context, or the full graph for cross-domain links. Three shards were compared against the full graph. The 20 reference tests passed again in the isolated JS runtime. CLI and generalization benchmarks remain untested.

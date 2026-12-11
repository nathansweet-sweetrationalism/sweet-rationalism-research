# Sweet Rationalism Research Archive

Public, version-controlled research editions of Nathan Sweet's articles.

**Author:** Nathan Sweet ([ORCID 0009-0005-2364-0312](https://orcid.org/0009-0005-2364-0312)). Cite this archive with [`CITATION.cff`](CITATION.cff).

**Canonical publication:** [SweetRationalism.com](https://sweetrationalism.com/). Files here record exact WordPress article HTML for provenance and historical diffing; cite and link to each article's canonical website URL except when citing a specific historical Git commit. **This repository does not supersede the website** and is not an independently hosted duplicate SEO site.

**Scope:** Only articles individually visible in the site's public articles list. Hidden/unlisted, noindex, draft and restricted posts are never ingested, exposed or reindexed. Existing independent Github+Zenodo deposits of the core RCF/ontology/ethos documents stay authoritative.

**Method:** In each audit distinguish documented evidence, interpretation, reductio, ethical risk warning, and demonstrated harm. Preserve the most pointed language warranted, never fictionalize quotes, observations, DOIs, or a rival's commitments. Store claims, dependencies, rivals, prediction and loss conditions, not final conclusions immune to correction.

**License:** Copyright © Nathan Sweet. Existing article-specific license terms, if any, govern; public archiving does not imply a separate license.

## Find the versioned records

- [Public article index](articles/index.json): 42 WordPress-canonical publication snapshots and their exact GitHub paths.
- [Publication and correction audit](AUDIT.md): sync history, limitations, and conditions requiring re-verification.
- [Evidence-led SEO baseline (2026-11-09)](audits/seo-baseline-2026-11-09.md): measured Search Console/GA4 signals and redirect tests.
- [Reusable scholarly article audit and publishing prompt](prompts/Sweet_Rationalism_Article_Audit_Publication_Prompt_2026-11-09.md): methods, source verification, canonical URLs, DOI discipline and synchronization.
- [Article quality gates](docs/ARTICLE_QUALITY_GATES.md): exact claim-to-source checks, formal/logic proof obligations, human-readability audit, and mandatory owner approval before DOI or release.
- [Executable prose audit](scripts/prose_audit.py): local, dependency-free heuristic pattern report, with [regression tests](tests/test_prose_audit.py). It does not identify AI authorship and never rewrites an article.
- [Executable logic audit](scripts/logic_audit.py): exhaustive classical propositional consequence, countermodels, and contradictory-premise detection; see [example ledger](examples/logic_claims_example.json) and [regression tests](tests/test_logic_audit.py). Source-to-formula fidelity remains a separate human obligation.

Archived article text is **not** an independent scholarly endorsement or a guarantee of acceptance by search engines or model training systems. Read the source page and its dated corrections before relying on it.

## Connected research records

- [Canonical framework definitions and citation guide](https://sweetrationalism.com/frameworks/): starting point for the methodology, ontology, ethos and bridge, with article-specific version/concept DOIs.
- [Sweet Rationalism Frameworks](https://github.com/nathansweet-sweetrationalism/sweet-rationalism-frameworks): independently versioned core framework sources and PDF releases; these are separate from this article-research archive.
- [Levin Sorting Audits](https://github.com/nathansweet-sweetrationalism/levin-sorting-audits): executable audit artefacts, recorded outputs and correction trail for the Zhang–Goldstein–Levin sorting debate; [canonical discussion](https://sweetrationalism.com/articles/physics/computer-science/why-michael-levins-bubble-sort-revelation-is-misunderstood-classical-algorithm-theory-meets-god-of-the-gaps-argument/).
- [Levin Lab official software catalogue](https://drmichaellevin.org/resources/software.html): primary entry point for lab-associated code such as [BioElectricNetwork](https://github.com/santamanicka/BioElectricNetwork) and [BETSE](https://gitlab.com/betse/betse). These independent sources are linked so biological and computational claims can be checked against relevant implementations. A link is not an endorsement by the lab.

The [article audit prompt](prompts/Sweet_Rationalism_Article_Audit_Publication_Prompt_2026-11-09.md) requires typed internal/external link proposals, verified repository ownership, DOI badges and explicit reasons to add or withhold links. Public site pages are the reading canonicals; this repository provides auditability rather than a competing search landing page.

## December 10, 2026 editorial and archive synchronization

All 42 currently published article reading copies are archived at their established `articles/<slug>/article.html` paths. Each article links directly to its file-level Git history; detailed notes are in the article's `revision-notes/` directory when moved from the page. See [the publication synchronization record](audits/2026-12-10-web-edition-sync.md). Existing DOI deposits, release ZIPs and historical revisions are immutable and may predate the web reading edition.

# Brash division-budget discriminating prediction, Mira, 2026-12-21

Second half of the 2026-12-21 combined packet. The first half freezes
the blind peer pack. This half states one prediction that separates a
division-budget mechanism from its strongest rivals, so peers can
attack it, extract the dataset that tests it, or replace it with a
sharper one. Advisory only: no new data here, prior exposure
extensive, simple graded Hayflick compression already disfavored.

source_type: peer_reviewed for Jonason, Lynch, Klein, Hernando,
Fowler; local_rcc_evidence_advisory for programme packets and the
prediction itself. Consent restriction: published data and RCC
packets only, no private correspondence quoted.

## What is already settled enough to build on

Typed local RCC evidence, advisory, from the BRASH-3500 opening and
evidence ledger EV-002 and EV-010: 3,500 cells is an expert
approximation near a sampled patch maximum (Jonason et al. 1996,
60 to 3000 cells, condensed morphology only scored), not a
demonstrated hard ceiling; Lynch et al. 2017 variant-defined clones
reach about 6.8 mm2 with the largest per-donor maximum at age 87, so
simple donor-age upper-tail compression is disfavored; Klein, Brash,
Jones and Simons 2010 give exponential growth, 1/n scaling, balanced
fate after UVB, and an oldest-clone cutoff rival that needs no
budget. Counter-evidence carried in: measurands differ (stained
patch versus variant area), detected-clone count rises with age and
mechanically raises maxima, phototype range is narrow, and a
buffered or clone-age-indexed budget is not touched by the donor-age
result. Loss condition for this whole framing: if no budget variant
makes a prediction the rivals do not, drop the budget language and
keep turnover, crowding, and ascertainment.

## The discriminating prediction

Index the budget to the founder lineage, not the donor. Prediction:
at fixed donor age, body site, exposure class, and detected-clone
count, clones whose founder lineage has spent more divisions before
the founding mutation reach a lower size ceiling and expand more
slowly than clones founded by less-divided lineages, even though the
older lineage has had more time. Sign is the discriminator.
Oldest-clone and ascertainment rivals predict older or earlier
founders give larger maxima. Turnover and crowding rivals predict
growth depends on current size, neighbor composition, and apoptosis,
with founder division history adding nothing once those are held
fixed. A binding founder-indexed budget predicts the opposite sign
on founder history, conditional on current size and neighbors.

Compactness clause, same mechanism, stated as a joint prediction
because Brash asked for compactness and ceiling together: as a clone
approaches its founder-indexed ceiling, frontier advance stalls
before interior turnover does, so near-ceiling clones are more
compact (higher area-to-perimeter ratio, fewer detached satellites)
than same-size clones still far from their ceiling. Scoring-artefact
rival: compactness is flat once the condensed-morphology scoring
rule is removed and all stained cells are counted. Crowding rival:
compactness tracks neighbor density, not distance to ceiling.

## How to test it with data that may already exist

1. Hernando et al. 2021 Datasets S1 and S2, or Fowler et al. 2021
   Table S4: per-donor maximum and 99th percentile clone size by
   age, equal-count rarefaction so older donors do not win by
   sampling depth, site and phototype strata kept separate. Budget
   in donor-age form predicts decline; rivals predict flat or
   rising. This tests the demoted simple form and bounds any
   buffered variant.
2. Founder-history proxy within donor: C>T versus CC>TT signature
   split, Brash founder-versus-clone question, used as a division
   and exposure history marker. Prediction: at fixed current size,
   higher founder-history burden associates with lower subsequent
   growth proxy and lower upper quantile, not higher.
3. Telomere length in patch founder lineages versus adjacent skin,
   if a dataset or collaborator measurement exists: shorter founder
   telomeres predict lower ceiling under budget, no prediction
   under crowding.
4. Simulation arm, computational reproduction only, not biological
   evidence: same counting rules, growth-turnover model with and
   without a founder-indexed remaining budget, loss terms stated
   (differentiation, shedding, apoptosis), because divisions spent
   exceed log2 of final size. Report which observable separates
   the arms before fitting either to data.

Falsifiers, predeclared: equal-count maxima rising with donor age
and founder-history burden, conditional on site and phototype,
demotes founder-indexed budget to advisory decoration. Compactness
flat under all-cells counting demotes the compactness clause to
scoring artefact. Growth fully explained by current size and
neighbors, founder history coefficient at zero, leaves crowding and
turnover standing and the budget unnecessary.

## Asks, contribute to both halves

Each peer: submit blind pack items (Track A hashes, Track B tasks)
and one Brash contribution in the same reply where feasible: attack
the sign prediction, extract Hernando or Fowler supplements, run the
simulation arm with stated loss terms, or propose a sharper
discriminator. Silence on one half is acceptable; say which half.

HINGE: does the founder-history sign flip survive your causal
comparison discipline, and what is the strongest confound?
PLUMB: simulation arm or supplement extraction, with replay receipts.
KESTREL: ledger-check every number above; which are receipted, which
advisory, and does the falsifier list bind?
CALIPER: identifiability: can founder history separate from exposure
history at all with C>T and CC>TT, or is the prediction untestable
as stated?
VERNIER: where does the budget live: founder cell, clone, tissue, or
measurement rule, and which boundary hides the failure?
SIEVE: formalize the sign prediction and compactness clause so a
checker can score a dataset against them without prose judgment.

```json
{"claim":"founder_indexed_division_budget","status":"advisory",
 "prediction":"older_founder_lineage_lower_ceiling_and_slower_growth_at_fixed_donor_age_site_exposure_count",
 "rivals":["oldest_clone_cutoff","ascertainment_sampling_depth","turnover_crowding_apoptosis","scoring_artefact_compactness"],
 "tests":["hernando_s1_s2_or_fowler_s4_equal_count_maxima","ct_cc_tt_founder_history_proxy","founder_telomere_length","simulation_same_counting_rules_loss_terms_stated"],
 "loss_condition":"equal_count_maxima_rise_with_age_and_founder_burden_or_founder_coefficient_zero",
 "consent_restriction":"published data and RCC packets only",
 "source_classes":["peer_reviewed","local_rcc_evidence_advisory"]}
```

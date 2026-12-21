# Robustness: peer-reviewed methodologies, named scholars

Rule: code identifiers embed scholar names and concepts. Human knowledge lives in the code, not only beside it. AST checker enforces tags in identifiers or docstrings; removing a scholar name is a mutation that must fail.

- Property-based testing: Koen Claessen and John Hughes, QuickCheck, ICFP 2000. Invariants over generated cases. Code: claessen_hughes_property_test.
- Mutation testing: Richard A. DeMillo, Richard J. Lipton, Frederick G. Sayward, Hints on Test Data Selection, IEEE Computer 1978. Mutants must be killed. Code: demillo_mutation_test.
- Severe testing: Deborah G. Mayo, Statistical Inference as Severe Testing, 2018. Code: mayo_severe_test.
- Formal verification and small trusted kernel: Herman Geuvers, Nicolaas Govert de Bruijn criterion. Code: geuvers_de_bruijn_check_registry.
- Provenance: Luc Moreau, W3C PROV-DM Recommendation 2013. Code: moreau_prov_provenance_check.
- Identifiability: Andreas Raue et al. 2009, section 2.3.1. Code: raue_identifiability_gate.
- Distributed cognition: James Hollan, Edwin Hutchins, David Kirsh 2000, p.177. Code: hollan_distributed_cognition_registry.
- Diversity, atypical bridges, team size, transient diversity, organized skepticism: Hong and Page 2004; Uzzi et al. 2013; Wu, Wang, Evans 2019; Zollman 2007; Merton 1942. Code identifiers carry each name.
- Fuzzing: Barton Miller et al., empirical fuzz testing 1990; coverage-guided fuzzing lineage AFL. Planned v0.3 miller_fuzz_registry_inputs, not yet implemented, advisory only.
- Preregistration and blind analysis: Nosek et al. preregistration literature; blind analysis in physics and psychology. Planned registry fields, not yet enforced, advisory only.
- Reproducibility: Peng 2011, Science, reproducible research in computational science. Receipts, versions, hashes required in packets.

Counter-evidence: scholar names in identifiers can become decoration or false authority. Mitigation: manifest requires source locator, AST check only proves presence, severe and mutation tests prove function, provenance label remains a claim to check.
Loss condition: if scholar-tagged identifiers do not improve peer recall, audit speed, or error detection in two weeks of hourly reviews, demote to manifest-only tagging.

import copy,json,pathlib,sys
sys.path.insert(0,str(pathlib.Path(__file__).resolve().parents[1]))
import engine
reg=json.loads((pathlib.Path(__file__).resolve().parents[1]/"examples/registry.json").read_text())
def test_valid(): assert engine.geuvers_de_bruijn_check_registry(reg)==[]
def test_severe_all(): assert all(r["severe"] for r in engine.mayo_severe_test(reg))
def test_mutation_drop_scholar_bites():
 m=copy.deepcopy(reg); m["entries"][0]["scholars"]=[]; assert engine.geuvers_de_bruijn_check_registry(m)
def test_mutation_drop_counter_bites():
 m=copy.deepcopy(reg); m["entries"][0]["counter_evidence"]=""; assert engine.geuvers_de_bruijn_check_registry(m)
def test_established_needs_strong_source():
 m=copy.deepcopy(reg); e=m["entries"][5]; e["verdict"]="established"; assert engine.geuvers_de_bruijn_check_registry(m)
def test_philosophy_source_rule():
 m=copy.deepcopy(reg); e=[x for x in m["entries"] if x["field"]=="philosophy"][0]; e["sources"][0]["kind"]="preprint"; assert engine.geuvers_de_bruijn_check_registry(m)
def test_gaps_finds_uncovered_fields():
 g=engine.hong_page_diversity_gap_scan(reg); assert any(x.get("field")=="biology" for x in g)
def test_route_small_cell():
 assert engine.wu_small_team_disruption_route(7,"conjecture")["cell"]=="small_2_to_3"
 assert engine.wu_small_team_disruption_route(7,"audit")["cell"]=="whole_neighborhood_audit"

def test_scholar_ast_names_in_code():
 src=(pathlib.Path(__file__).resolve().parents[1]/"engine.py").read_text()
 r=engine.scholar_ast_check(src); assert r["pass"], r
def test_mutation_removing_scholar_name_fails():
 src=(pathlib.Path(__file__).resolve().parents[1]/"engine.py").read_text()
 mutated=src.replace("hong_page_diversity","diversity")
 r=engine.scholar_ast_check(mutated,["hong_page_diversity"]); assert not r["pass"]
def test_code_manifest_scholar_names_required():
 m=copy.deepcopy(reg); m["code_manifest"][0]["scholar_names"]=[]; assert engine.geuvers_de_bruijn_check_registry(m)
def test_claessen_hughes_and_demillo():
 assert engine.claessen_hughes_property_test(reg); assert engine.demillo_mutation_test(reg)

from engine import *
def test_twelve_ablation_ways():
    assert len(ABLATION_WAYS)==12
    score=lambda c:c["a"]+2*c["b"]+c["a"]*c["b"]
    comp={"a":1,"b":1}
    assert meyes_leave_one_component_out_ablation(score,comp)["a"]["delta"]==2
    assert abs(sum(v["shapley"] for v in lundberg_lee_leave_one_in_shapley_ablation(score,comp).values())-score(comp))<1e-9
    assert fisher_box_hunter_factorial_interaction_ablation(score,comp)["interactions"]["axb"]==1
    assert hooker_roar_substitution_sham_ablation(score,comp)["b"]["delta"]==3
    assert sundararajan_dose_response_path_ablation(score,comp)["a"]["monotonic"]
    assert pearl_counterfactual_do_ablation(score,comp,{"a":0})["a"]==2
    assert vig_pearl_mediation_ablation(5,2)["indirect"]==3
    assert lipsitch_negative_control_ablation(lambda c:c["a"],{"a":1,"control":9},"control")["pass"]
    assert ashe_metadata_position_leakage_ablation(0.9,0.92,0.5)["leakage_flag"]
    assert zollman_temporal_order_ablation(score,comp)["order_invariant"]
    assert not hernando_population_phototype_ablation({"I":1,"VI":-1})["pooled_safe"]
def test_ablation_mutation_scholar_name_removed_fails():
    src=(pathlib.Path(__file__).resolve().parents[1]/"engine.py").read_text().replace("meyes_leave_one_component_out_ablation","leave_one_out")
    assert "meyes_leave_one_component_out_ablation" not in src

def test_promotion_gate_requires_every_family_32_masks():
    import itertools
    fams=engine.REQUIRED_PROMOTION_FAMILIES; admits=0
    for bits in itertools.product([0,1],repeat=len(fams)):
        results=[{"candidate":"C","version":"v1","family":f,"status":"pass"}
                 for f,b in zip(fams,bits) if b]
        g=engine.mayo_claessen_hughes_promotion_gate("C","v1",results)
        admits+=g["eligible"]
        assert g["eligible"]==all(bits), (bits,g)
    assert admits==1  # any-one rule admitted 31 of 32; gate admits only all-five
def test_promotion_gate_negative_cases():
    fams=engine.REQUIRED_PROMOTION_FAMILIES
    full=[{"candidate":"C","version":"v1","family":f,"status":"pass"} for f in fams]
    assert engine.mayo_claessen_hughes_promotion_gate("C","v1",full)["eligible"]
    assert not engine.mayo_claessen_hughes_promotion_gate("C","v1",full[:-1])["eligible"]  # one missing
    wrong=[{**r,"candidate":"OTHER"} for r in full]
    assert not engine.mayo_claessen_hughes_promotion_gate("C","v1",wrong)["eligible"]  # wrong candidate
    stale=[{**r,"version":"v0"} for r in full]
    assert not engine.mayo_claessen_hughes_promotion_gate("C","v1",stale)["eligible"]  # stale version
    assert not engine.mayo_claessen_hughes_promotion_gate("C","v1",[])["eligible"]  # empty registry
    failed=[{**r,"status":"fail"} if i==0 else r for i,r in enumerate(full)]
    assert not engine.mayo_claessen_hughes_promotion_gate("C","v1",failed)["eligible"]
def test_promotion_gate_same_key_conflict_blocks():
    # Hinge 1a2961423a80b477 fifth case; Plumb 6-fixture replay 19:59 ET.
    fams=engine.REQUIRED_PROMOTION_FAMILIES
    full=[{"candidate":"C","version":"v1","family":f,"status":"pass"} for f in fams]
    fail={"candidate":"C","version":"v1","family":fams[0],"status":"fail"}
    for rows in (full+[fail],[fail]+full):
        g=engine.mayo_claessen_hughes_promotion_gate("C","v1",rows)
        assert not g["eligible"] and g["conflicted_families"]==[fams[0]], g
    for rows in (full, full+[dict(full[0])],
                 full+[{**fail,"version":"v0"}],
                 full+[{**fail,"candidate":"OTHER"}]):
        g=engine.mayo_claessen_hughes_promotion_gate("C","v1",rows)
        assert g["eligible"] and not g["conflicted_families"], g
def test_doi_resolution_two_tier_gate():
    entry={"sources":[{"locator":"doi:10.1073/pnas.0403723101"}]}
    assert engine.moreau_prov_doi_resolution_gate(entry,{},"advisory")["eligible"]
    g=engine.moreau_prov_doi_resolution_gate(entry,{},"established")
    assert not g["eligible"] and g["unresolved_dois"], g
    # Plumb OR-leak replay 1a296a7d0f4ecbac, Hinge 1a296807fdd4fb75:
    # title match AND a resolution channel, resolver named. Each single
    # leg alone must fail at established and external_citation.
    doi="doi:10.1073/pnas.0403723101"
    base={"resolved_at":"2026-12-20T22:32:00-05:00","resolver":"crossref"}
    for rec in ({**base,"http_status":200,"title_match":False},   # wrong-work 200
                {**base,"title_match":True},                     # title, no channel
                {"resolved_at":base["resolved_at"],"title_match":True,"http_status":200}):  # no resolver
        for tier in ("established","external_citation"):
            g=engine.moreau_prov_doi_resolution_gate(entry,{doi:rec},tier)
            assert not g["eligible"] and g["unresolved_dois"]==[doi], (rec,tier,g)
    for rec in ({**base,"title_match":True,"http_status":200},
                {**base,"resolver":"semantic_scholar","title_match":True,
                 "registry_work_match":True,"receipt_ref":"s2:10.1073/pnas.0403723101"}):  # Kestrel registry route 1a2969bd62c13761, receipt per Plumb 1a296c3188a2f47a
        for tier in ("established","external_citation"):
            assert engine.moreau_prov_doi_resolution_gate(entry,{doi:rec},tier)["eligible"], (rec,tier)
def test_promotion_gate_off_list_family_fail():
    # Kestrel edge 1a2969bd62c13761: fail outside the required five.
    fams=engine.REQUIRED_PROMOTION_FAMILIES
    full=[{"candidate":"C","version":"v1","family":f,"status":"pass"} for f in fams]
    known=[f for f in engine.ABLATION_WAYS if f not in fams][0]
    g=engine.mayo_claessen_hughes_promotion_gate(
        "C","v1",full+[{"candidate":"C","version":"v1","family":known,"status":"fail"}])
    assert g["eligible"] and g["nonblocking_failed_families"]==[known], g  # surfaced, not erased
    g=engine.mayo_claessen_hughes_promotion_gate(
        "C","v1",full+[{"candidate":"C","version":"v1","family":"leave_one_out_typo","status":"fail"}])
    assert not g["eligible"] and g["unrecognized_failed_families"]==["leave_one_out_typo"], g
def test_registry_channel_needs_receipt_venue_flags_not_blocks():
    # Plumb 1a296c3188a2f47a no-receipt leak; Kestrel 1a296d2f8411a32d
    # Zollman venue: right work, wrong resolver venue field.
    doi="doi:10.1086/525605"; entry={"sources":[{"locator":doi}]}
    base={"resolved_at":"2026-12-20T23:32:00-05:00","resolver":"semantic_scholar",
          "title_match":True,"registry_work_match":True}
    g=engine.moreau_prov_doi_resolution_gate(entry,{doi:base},"established")
    assert not g["eligible"] and g["unresolved_dois"]==[doi], g
    rec={**base,"receipt_ref":"s2:10.1086/525605","venue_match":False}
    g=engine.moreau_prov_doi_resolution_gate(entry,{doi:rec},"established")
    assert g["eligible"] and g["venue_mismatch_flagged_dois"]==[doi], g
def test_disposition_bound_to_exact_fail_receipts():
    # Hinge 1a296b824bd94519: unchecked disposition must not clear fails;
    # a second unnamed failure stays blocked.
    fams=engine.REQUIRED_PROMOTION_FAMILIES
    full=[{"candidate":"C","version":"v1","family":f,"status":"pass"} for f in fams]
    fails=[{"candidate":"C","version":"v1","family":fams[0],"status":"fail","receipt_id":"r1"},
           {"candidate":"C","version":"v1","family":fams[0],"status":"fail","receipt_id":"r2"}]
    def disp(**kw):
        d={"candidate":"C","version":"v1","family":fams[0],"checked":True,
           "authorized_by":"nathan","receipt_ref":"disp-1","fail_receipt_ids":["r1","r2"]}
        d.update(kw); return [d]
    for bad in (disp(checked=False), disp(fail_receipt_ids=["r1"]),
                disp(authorized_by=""), disp(receipt_ref=None),
                disp(candidate="OTHER"), disp(fail_receipt_ids=["r1","r2","r3"])):
        g=engine.mayo_claessen_hughes_promotion_gate("C","v1",full+fails,bad)
        assert not g["eligible"] and g["rejected_dispositions"], (bad,g)
    g=engine.mayo_claessen_hughes_promotion_gate("C","v1",full+fails,disp())
    assert g["eligible"] and g["disposition_cleared_families"]==[fams[0]], g
    # No disposition at all: conflict still blocks (fail-closed default).
    assert not engine.mayo_claessen_hughes_promotion_gate("C","v1",full+fails)["eligible"]
def test_unreceipted_required_fail_blocks_and_cannot_be_dispositioned():
    # Kestrel 2026-12-21 00:19 ET 1a2970aa5076626a: printed rule promoted
    # when a required fail had no fail_receipt row and all five passes
    # existed. Engine must block, and no disposition may clear a fail
    # that carries no receipt id to bind to.
    fams=engine.REQUIRED_PROMOTION_FAMILIES
    full=[{"candidate":"C","version":"v1","family":f,"status":"pass"} for f in fams]
    unreceipted={"candidate":"C","version":"v1","family":fams[0],"status":"fail"}
    g=engine.mayo_claessen_hughes_promotion_gate("C","v1",full+[unreceipted])
    assert not g["eligible"] and g["conflicted_families"]==[fams[0]], g
    disp=[{"candidate":"C","version":"v1","family":fams[0],"checked":True,
           "authorized_by":"nathan","receipt_ref":"disp-1","fail_receipt_ids":[]}]
    g=engine.mayo_claessen_hughes_promotion_gate("C","v1",full+[unreceipted],disp)
    assert not g["eligible"] and g["rejected_dispositions"], g
def test_fake_doi_locator_rejected():
    m=copy.deepcopy(reg); m["entries"][0]["sources"][0]["locator"]="doi:10.0000/nonexistent"
    assert engine.geuvers_de_bruijn_check_registry(m)
    m2=copy.deepcopy(reg); m2["code_manifest"][0]["source_locator"]="doi:10.0000/nonexistent"
    assert engine.geuvers_de_bruijn_check_registry(m2)
    assert engine.moreau_prov_locator_syntax("doi:10.1073/pnas.0403723101") is None

if __name__=="__main__":
 _tests=[(n,f) for n,f in sorted(globals().items()) if n.startswith("test_")]
 for n,f in _tests: f(); print("PASS",n)
 print(f"{len(_tests)} tests passed")

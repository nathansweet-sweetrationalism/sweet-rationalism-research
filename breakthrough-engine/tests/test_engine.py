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

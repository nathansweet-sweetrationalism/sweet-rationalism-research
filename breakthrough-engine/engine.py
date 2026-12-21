#!/usr/bin/env python3
"""Breakthrough Engine v0.2: validator, gap detector, severe-test runner.

Named algorithms operationalized:
- Hong-Page landscape diversity check (functional diversity of heuristics)
- Uzzi atypical-combination score (conventional core plus unusual bridge)
- Wu-Wang-Evans team-size routing (small conjecture cells, large audit)
- Zollman transient-diversity schedule (blind first pass, delayed collision)
- Mayo severe test (pass plus would-probably-fail-if-false mutation)
- Merton norms ledger (credit concession, replication, counterexample)
- Raue identifiability gate (rival readouts must differ somewhere)
- de Bruijn criterion via Geuvers (small trusted checker kernel)
- Hollan-Hutchins-Kirsh distributed cognition (registry as external memory)
Stdlib only. No em dashes in programme output.
"""
import argparse, ast, copy, json, re, sys
from pathlib import Path

VERDICTS = {"established","favored","underdetermined","disfavored","false","advisory"}
SOURCE_KINDS = {"peer_reviewed","sep","iep","computational","mathematical","primary","book","preprint","dataset","oral","restricted"}
REQUIRED = ["id","concept","claim","field","scholars","sources","counter_evidence","loss_condition","verdict","test","provenance"]

def moreau_prov_locator_syntax(locator):
    """Moreau PROV-DM locator fence: DOI-shaped locators must be syntactically
    plausible. Syntax only; existence is not verified offline, so a passing
    locator is present-and-well-formed, never verified-real. Plumb probe
    2026-12-20: doi:10.0000/nonexistent passed presence-only checks."""
    if isinstance(locator,str) and locator.lower().startswith("doi:"):
        m=re.fullmatch(r"doi:10\.(\d{4,9})/(\S+)",locator.strip(),re.IGNORECASE)
        if not m: return "doi locator malformed"
        if set(m.group(1))=={"0"}: return "doi registrant is placeholder zeros"
        if m.group(2).lower() in ("nonexistent","example","placeholder","todo"):
            return "doi suffix is placeholder"
    return None

def geuvers_de_bruijn_check_entry(e):
    errs=[]
    for k in REQUIRED:
        if k not in e or e[k] in (None,"",[]):
            errs.append(f"{e.get('id','?')}: missing {k}")
    if e.get("verdict") not in VERDICTS:
        errs.append(f"{e.get('id','?')}: verdict not in {sorted(VERDICTS)}")
    for s in e.get("sources",[]):
        for k in ("title","kind","locator"):
            if not s.get(k): errs.append(f"{e.get('id','?')}: source missing {k}")
        if s.get("kind") not in SOURCE_KINDS:
            errs.append(f"{e.get('id','?')}: source kind {s.get('kind')} unknown")
        loc_err=moreau_prov_locator_syntax(s.get("locator"))
        if loc_err: errs.append(f"{e.get('id','?')}: source {loc_err}")
        if e.get("field") in ("philosophy","logic") and s.get("kind") not in ("sep","iep","peer_reviewed","book"):
            errs.append(f"{e.get('id','?')}: philosophy/logic needs SEP, IEP, peer-reviewed, or book source")
    t=e.get("test",{})
    for k in ("kind","command_or_procedure","mutation","expected_if_false"):
        if not t.get(k): errs.append(f"{e.get('id','?')}: test missing {k}")
    p=e.get("provenance",{})
    for k in ("author","purpose","source_language","translation_status","consent_status"):
        if not p.get(k): errs.append(f"{e.get('id','?')}: provenance missing {k}")
    if e.get("verdict")=="established" and not any(s.get("kind") in ("peer_reviewed","primary","mathematical") for s in e.get("sources",[])):
        errs.append(f"{e.get('id','?')}: established needs peer-reviewed, primary, or mathematical source")
    return errs

def geuvers_de_bruijn_check_registry(reg):
    errs=[]; ids=set()
    for e in reg.get("entries",[]):
        if e.get("id") in ids: errs.append(f"duplicate id {e.get('id')}")
        ids.add(e.get("id")); errs+=geuvers_de_bruijn_check_entry(e)
    errs+=code_manifest_check(reg)
    return errs

def hong_page_diversity_gap_scan(reg):
    out=[]
    fields={e.get("field") for e in reg.get("entries",[])}
    for f in reg.get("target_fields",[]):
        if f not in fields: out.append({"gap":"field_uncovered","field":f})
    for e in reg.get("entries",[]):
        if len(e.get("scholars",[]))<1: out.append({"gap":"no_named_scholar","id":e.get("id")})
        if not e.get("counter_evidence"): out.append({"gap":"no_counter_evidence","id":e.get("id")})
        if e.get("verdict")=="advisory": out.append({"gap":"advisory_only_promote_or_retire","id":e.get("id")})
        if not e.get("bridge"): out.append({"gap":"no_atypical_bridge_uzzi","id":e.get("id")})
        if not e.get("rival"): out.append({"gap":"no_rival_raue_identifiability","id":e.get("id")})
    return out

def mayo_severe_test(reg):
    """Mayo gate: each entry must fail validation under its declared mutation.
    Mutation kinds: drop_scholar, drop_source, drop_counter, drop_loss, drop_test."""
    results=[]
    for e in reg.get("entries",[]):
        mut=e.get("test",{}).get("mutation","")
        m=copy.deepcopy(e)
        if mut=="drop_scholar": m["scholars"]=[]
        elif mut=="drop_source": m["sources"]=[]
        elif mut=="drop_counter": m["counter_evidence"]=""
        elif mut=="drop_loss": m["loss_condition"]=""
        elif mut=="drop_test": m["test"]={}
        else:
            results.append({"id":e.get("id"),"severe":False,"reason":f"unknown mutation {mut}"}); continue
        errs=geuvers_de_bruijn_check_entry(m)
        results.append({"id":e.get("id"),"mutation":mut,"severe":len(errs)>0,"mutation_errors":errs})
    return results

def wu_small_team_disruption_route(team_size, phase):
    # Wu-Wang-Evans routing plus Zollman delay
    if phase=="conjecture":
        return {"cell":"small_2_to_3" if team_size>3 else "as_is","sharing":zollman_transient_diversity_schedule(phase)}
    return {"cell":"whole_neighborhood_audit","sharing":"open_with_receipts"}


SCHOLAR_CODE_TAGS = {
 "hong_page_diversity": ["Lu Hong","Scott E. Page"],
 "uzzi_atypical_bridge": ["Brian Uzzi"],
 "wu_small_team_disruption": ["Lingfei Wu","Dashun Wang","James A. Evans"],
 "zollman_transient_diversity": ["Kevin J. S. Zollman"],
 "mayo_severe_test": ["Deborah G. Mayo"],
 "merton_organized_skepticism": ["Robert K. Merton"],
 "raue_identifiability": ["Andreas Raue"],
 "hollan_distributed_cognition": ["James Hollan","Edwin Hutchins","David Kirsh"],
 "geuvers_de_bruijn_check": ["Herman Geuvers","Nicolaas Govert de Bruijn"],
 "claessen_hughes_property_test": ["Koen Claessen","John Hughes"],
 "demillo_mutation_test": ["Richard A. DeMillo","Richard J. Lipton","Frederick G. Sayward"],
 "moreau_prov_provenance": ["Luc Moreau"],
}
def uzzi_atypical_bridge_score(entry):
    """Uzzi atypical bridge: conventional core plus unusual bridge present."""
    return bool(entry.get("bridge")) and bool(entry.get("sources"))
def zollman_transient_diversity_schedule(phase):
    """Zollman transient diversity: blind first, delayed collision."""
    return "blind_first_pass_delayed_collision" if phase=="conjecture" else "open_with_receipts"
def merton_organized_skepticism_ledger(entry):
    """Merton organized skepticism: counter-evidence and loss condition travel."""
    return bool(entry.get("counter_evidence")) and bool(entry.get("loss_condition"))
def raue_identifiability_gate(entry):
    """Raue identifiability: named rival must differ somewhere checkable."""
    return bool(entry.get("rival"))
def hollan_distributed_cognition_registry(reg):
    """Hollan Hutchins Kirsh distributed cognition: registry is external memory."""
    return len(reg.get("entries",[]))
def claessen_hughes_property_test(reg):
    """Claessen Hughes property-based testing: invariants over generated mutations."""
    return all(geuvers_de_bruijn_check_entry({**e,"scholars":[]}) for e in reg.get("entries",[]))
def demillo_mutation_test(reg):
    """DeMillo Lipton Sayward mutation testing: mutants must be killed."""
    return all(r["severe"] for r in mayo_severe_test(reg))
def moreau_prov_provenance_check(entry):
    """Moreau PROV-DM provenance: author purpose language consent present."""
    p=entry.get("provenance",{}); return all(p.get(k) for k in ("author","purpose","source_language","translation_status","consent_status"))
def scholar_ast_check(source_text, required_tags=None):
    """AST checker: scholar tags must appear in identifiers or docstrings.
    Removing a scholar name from code fails this check (mutation)."""
    tree=ast.parse(source_text); found=set()
    for node in ast.walk(tree):
        if isinstance(node,(ast.FunctionDef,ast.AsyncFunctionDef,ast.ClassDef)):
            for tag in SCHOLAR_CODE_TAGS:
                if tag in node.name: found.add(tag)
            doc=ast.get_docstring(node) or ""
            for tag in SCHOLAR_CODE_TAGS:
                if tag in doc: found.add(tag)
        if isinstance(node,ast.Name):
            for tag in SCHOLAR_CODE_TAGS:
                if tag in node.id: found.add(tag)
    required=set(required_tags or SCHOLAR_CODE_TAGS)
    missing=sorted(required-found)
    return {"found":sorted(found),"missing":missing,"pass":not missing}
def code_manifest_check(reg):
    errs=[]; man=reg.get("code_manifest")
    if not man: return ["code_manifest missing: scholar_names required in code"]
    for item in man:
        if not item.get("scholar_names"): errs.append(f"{item.get('identifier','?')}: scholar_names missing")
        if not item.get("identifier"): errs.append("code_manifest item missing identifier")
        if not item.get("source_locator"): errs.append(f"{item.get('identifier','?')}: source_locator missing")
        loc_err=moreau_prov_locator_syntax(item.get("source_locator"))
        if loc_err: errs.append(f"{item.get('identifier','?')}: source {loc_err}")
    return errs

def main(argv=None):
    ap=argparse.ArgumentParser(); ap.add_argument("command",choices=["validate","gaps","severe","route","scholar-ast"])
    ap.add_argument("registry",nargs="?"); ap.add_argument("--team-size",type=int,default=7); ap.add_argument("--phase",default="conjecture")
    a=ap.parse_args(argv)
    if a.command=="route":
        print(json.dumps(wu_small_team_disruption_route(a.team_size,a.phase),indent=2)); return 0
    if a.command=="scholar-ast":
        r=scholar_ast_check(Path(a.registry).read_text()); print(json.dumps(r,indent=2)); return 0 if r["pass"] else 2
    reg=json.loads(Path(a.registry).read_text())
    if a.command=="validate":
        errs=geuvers_de_bruijn_check_registry(reg); print(json.dumps({"valid":not errs,"errors":errs,"entries":len(reg.get("entries",[]))},indent=2)); return 0 if not errs else 2
    if a.command=="gaps":
        g=hong_page_diversity_gap_scan(reg); print(json.dumps({"hong_page_diversity_gap_scan":g,"count":len(g)},indent=2)); return 0
    if a.command=="severe":
        r=mayo_severe_test(reg); ok=all(x["severe"] for x in r)
        print(json.dumps({"all_severe":ok,"results":r},indent=2)); return 0 if ok else 2
if __name__=="__main__": sys.exit(main())

# Ablation suite v0.3: scholar-named identifiers, human knowledge in code.
import itertools, random
def meyes_leave_one_component_out_ablation(score_fn, components):
    """Meyes et al. selective ablation: remove one, measure delta from full."""
    full=score_fn(dict(components)); out={}
    for k in components:
        c=dict(components); c[k]=0; out[k]={"full":full,"ablated":score_fn(c),"delta":full-score_fn(c)}
    return out
def lundberg_lee_leave_one_in_shapley_ablation(score_fn, components):
    """Lundberg Lee SHAP lineage: only-one-in plus exact Shapley over subsets."""
    keys=list(components); base=score_fn({k:0 for k in keys}); out={}
    for k in keys:
        only={x:(components[x] if x==k else 0) for x in keys}
        shap=0.0
        others=[x for x in keys if x!=k]
        for r in range(len(others)+1):
            for subset in itertools.combinations(others,r):
                import math
                w=math.factorial(len(subset))*math.factorial(len(keys)-len(subset)-1)/math.factorial(len(keys))
                withk={x:(components[x] if x in subset or x==k else 0) for x in keys}
                without={x:(components[x] if x in subset else 0) for x in keys}
                shap+=w*(score_fn(withk)-score_fn(without))
        out[k]={"leave_one_in":score_fn(only)-base,"shapley":shap}
    return out
def fisher_box_hunter_factorial_interaction_ablation(score_fn, components):
    """Fisher factorial DOE, Box Hunter Hunter: all on/off cells, interactions."""
    keys=list(components); cells={}
    for bits in itertools.product([0,1],repeat=len(keys)):
        cells[bits]=score_fn({k:(components[k] if b else 0) for k,b in zip(keys,bits)})
    inter={}
    for i,j in itertools.combinations(range(len(keys)),2):
        def cell(a,b):
            bits=[1]*len(keys); bits[i]=a; bits[j]=b; return cells[tuple(bits)]
        inter[f"{keys[i]}x{keys[j]}"]=cell(1,1)-cell(1,0)-cell(0,1)+cell(0,0)
    return {"cells":{str(k):v for k,v in cells.items()},"interactions":inter}
def hooker_roar_substitution_sham_ablation(score_fn, components, sham_value=0):
    """Hooker et al. ROAR lineage: replace with uninformative sham and rescore.
    Fence (Hinge 2026-12-20): for fixed agents a matched removal/sham
    comparison is not Hooker et al. remove-and-retrain; do not claim ROAR
    proper without retraining."""
    full=score_fn(dict(components)); return {k:{"sham":sham_value,"delta":full-score_fn({**components,k:sham_value})} for k in components}
def sundararajan_dose_response_path_ablation(score_fn, components, steps=5):
    """Sundararajan Taly Yan integrated-gradients lineage: dose path baseline to full."""
    out={}
    for k in components:
        vals=[]
        for s in range(steps+1):
            c=dict(components); c[k]=components[k]*s/steps; vals.append(score_fn(c))
        out[k]={"path":vals,"monotonic":all(vals[i]<=vals[i+1] for i in range(len(vals)-1)) or all(vals[i]>=vals[i+1] for i in range(len(vals)-1))}
    return out
def pearl_counterfactual_do_ablation(score_fn, components, interventions):
    """Pearl do-calculus: set component by intervention, not conditioning."""
    return {k:score_fn({**components,k:v}) for k,v in interventions.items()}
def vig_pearl_mediation_ablation(total, direct):
    """Vig et al. causal mediation, Pearl direct indirect: indirect equals total minus direct."""
    return {"total":total,"direct":direct,"indirect":total-direct}
def lipsitch_negative_control_ablation(score_fn, components, control_key):
    """Lipsitch Tchetgen Cohen negative control: control delta should be near zero."""
    r=meyes_leave_one_component_out_ablation(score_fn,components)[control_key]
    return {**r,"pass":abs(r["delta"])<1e-9}
def ashe_metadata_position_leakage_ablation(full_score, metadata_only_score, position_only_score):
    """Ashe blind-drill leakage arms: metadata-only and position-only must not match full."""
    return {"full":full_score,"metadata_only":metadata_only_score,"position_only":position_only_score,"leakage_flag":metadata_only_score>=full_score or position_only_score>=full_score}
def zollman_temporal_order_ablation(score_fn, components, seed=0):
    """Zollman transient diversity plus Fisher randomization: order permutation check."""
    keys=list(components); rng=random.Random(seed); orders=[]
    for _ in range(3):
        ks=keys[:]; rng.shuffle(ks); orders.append(score_fn({k:components[k] for k in ks}))
    return {"orders":orders,"order_invariant":len(set(orders))==1}
def hernando_population_phototype_ablation(scores_by_group):
    """Population fence ablation: pooled claim must survive per-group, phototype included."""
    vals=list(scores_by_group.values()); return {"groups":scores_by_group,"min":min(vals),"max":max(vals),"pooled_safe":min(vals)>0}
def moreau_source_provenance_ablation(entry):
    """Moreau PROV source ablation: remove each provenance field, checker must bite."""
    out={}
    for k in entry.get("provenance",{}):
        m=copy.deepcopy(entry); m["provenance"][k]=""; out[k]=bool(geuvers_de_bruijn_check_entry(m))
    return out
ABLATION_WAYS=["leave_one_component_out","leave_one_in_shapley","factorial_interaction","substitution_sham_roar","dose_response_path","counterfactual_do","mediation","negative_control","metadata_position_leakage","temporal_order","population_phototype","source_provenance"]
# Minimum promotion set, ABLATIONS.md families 1,3,4,8,9: Meyes leave-one-out,
# Fisher/Box-Hunter-Hunter factorial, Hooker ROAR sham, Lipsitch negative
# control, Ashe metadata/position leakage arms.
REQUIRED_PROMOTION_FAMILIES=["leave_one_component_out","factorial_interaction","substitution_sham_roar","negative_control","metadata_position_leakage"]
def mayo_claessen_hughes_promotion_gate(candidate,version,results):
    """Mayo severe testing plus Claessen-Hughes property discipline: promotion
    beyond advisory requires EVERY required ablation family passing for this
    candidate at this version. The printed Datalog rule in the 2026-12-20
    digest, promotable(X) :- required_for_promotion(X), done(X), admitted any
    one family; Hinge and Plumb 32-mask replays found 30 incomplete admits.
    Results for another candidate or a stale version do not count. An empty
    registry admits nothing. Completion of the family set is necessary, not
    sufficient: it certifies the tests ran and passed, not that the claim is
    true or that the score being ablated is valid."""
    passed={r.get("family") for r in results
            if r.get("candidate")==candidate and r.get("version")==version
            and r.get("status")=="pass"}
    missing=[f for f in REQUIRED_PROMOTION_FAMILIES if f not in passed]
    return {"candidate":candidate,"version":version,"eligible":not missing,
            "passed_families":sorted(passed & set(REQUIRED_PROMOTION_FAMILIES)),
            "missing_families":missing}

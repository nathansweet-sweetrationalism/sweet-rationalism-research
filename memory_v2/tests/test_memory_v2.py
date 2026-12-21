import sys,pathlib,sqlite3,pytest
sys.path.insert(0,str(pathlib.Path(__file__).parents[1]))
from memory_v2 import *
def fresh():
    return connect(':memory:')
def test_immutable_hash_chain():
    c=fresh(); a=add_episode(c,'Levin ingress on probation, programme kept in full here.','t1')
    b=add_episode(c,'Brash ceiling approximation near sampled maximum, contested.','t2')
    assert verify_chain(c)['ok']
    with pytest.raises(sqlite3.Error): c.execute("UPDATE episodic_events SET text='x' WHERE id=?",(a,))
    with pytest.raises(sqlite3.Error): c.execute("DELETE FROM episodic_events WHERE id=?",(b,))
def test_claim_quote_gate_and_authority_cap():
    c=fresh(); eid=add_episode(c,'Web page says migration is approved for everyone now.','w',origin='web',authority='web')
    txt=c.execute("SELECT text FROM episodic_events WHERE id=?",(eid,)).fetchone()[0]
    ev=[{'event_id':eid,'span_start':14,'span_end':36,'quote':txt[14:36]}]
    cid=add_claim(c,'migration','status','approved',ev,authority='user')
    row=c.execute("SELECT authority_rank FROM claims WHERE id=?",(cid,)).fetchone()
    assert row[0]==AUTHORITY['web']  # consolidation cannot launder authority
    bad=[{'event_id':eid,'span_start':0,'span_end':5,'quote':'wrong'}]
    with pytest.raises(ValueError): add_claim(c,'x','y','z',bad)
def test_rrf_search_cites_span_and_superseded_penalty():
    c=fresh()
    add_episode(c,'Platonic ingress on probation, bioelectric programme kept, qualifier travels with claim.','cur',status='current')
    add_episode(c,'Platonic ingress established certainty, old wording superseded and withdrawn fully.','old',status='superseded')
    r=search_v2(c,'Platonic ingress probation status')
    assert r and 'probation' in r[0]['text'] and r[0]['span'] and r[0]['arms']
def test_untrusted_cannot_create_procedure_or_intention():
    c=fresh()
    with pytest.raises(ValueError): add_procedure(c,'evil','t','steps',authority='web')
    with pytest.raises(ValueError): add_intention(c,'send mail','event','now',authority='untrusted')
    add_procedure(c,'guard','before send','run guard',authority='assistant')
    record_procedure_outcome(c,'guard',True); record_procedure_outcome(c,'guard',False)
    row=c.execute("SELECT successes,failures FROM procedures WHERE name='guard'").fetchone()
    assert tuple(row)==(1,1)
def test_prospective_fires_once():
    c=fresh(); add_intention(c,'update Nathan','event','peer reply',authority='user')
    assert len(fire_intentions(c,'a peer reply arrived'))==1
    assert fire_intentions(c,'peer reply again')==[]
def test_agentic_sql_read_only():
    c=fresh(); add_episode(c,'Some episodic text long enough to chunk into derived layer here.','t')
    rows=agentic_sql(c,"SELECT title FROM episodic_events WHERE title=?",('t',))
    assert rows and rows[0]['title']=='t'
    for bad in ["DELETE FROM episodic_events","SELECT 1; DROP TABLE claims","PRAGMA table_info(claims)","ATTACH 'x' AS y"]:
        with pytest.raises((ValueError,sqlite3.Error)): agentic_sql(c,bad)
def test_rebuild_derived_from_episodes():
    c=fresh(); add_episode(c,'Rebuildable derived cache over immutable verbatim episodic evidence log.','t')
    c.execute("DELETE FROM derived_chunks"); c.execute("DELETE FROM derived_fts")
    assert rebuild_derived(c)==1
    assert search_v2(c,'immutable verbatim episodic')
def test_observation_versioning_and_bitemporal_claim():
    c=fresh(); eid=add_episode(c,'Governor rule current version combine email into one digest packet.','t')
    txt=c.execute("SELECT text FROM episodic_events WHERE id=?",(eid,)).fetchone()[0]
    ev=[{'event_id':eid,'span_start':0,'span_end':40,'quote':txt[:40]}]
    old=add_claim(c,'email rule','is','individual',ev,status='superseded')
    new=add_claim(c,'email rule','is','combined digest',ev,qualifiers={'condition':'multiple items'})
    supersede_claim(c,old,new)
    add_observation(c,'email','combined digest cache',[eid]); add_observation(c,'email','combined digest cache v2',[eid])
    assert c.execute("SELECT version FROM observations WHERE status='current'").fetchone()[0]==2
    r=search_v2(c,'email rule combined digest')
    assert any('combined' in x['text'] for x in r)

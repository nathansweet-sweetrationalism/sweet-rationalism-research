"""December 2026 memory v2 for Mira RCC mirror.
Immutable verbatim episodic SQLite log is source of truth. Derived layers
(FTS5, hashing-vector, RRF, bi-temporal qualifier graph, observational cache,
procedural, prospective) are rebuildable and gated. Derived memory never
raises its own authority. Local only, no external sends.
Evidence: research_notes/agent-memory-december-2026-full-papers-20261221-0538/report.md
Scholars: Useful Memories arXiv:2605.12978 consolidation harm; PlugMem
arXiv:2603.03296 episodic evidence retained; Hindsight arXiv:2512.12818
epistemic separation; Graphiti bi-temporal invalidate-not-delete; CoALA
arXiv:2309.02427; ADMIT support-gated admission; Equip query-time agent."""
import sqlite3, json, hashlib, re, math, datetime, pathlib, struct
HOME=pathlib.Path.home(); WS=HOME/'workspace'
DB=WS/'research/memory-system/rcc_memory.sqlite3'
AUTHORITY={'user':5,'tool':4,'assistant':3,'peer':3,'web':2,'derived':1,'untrusted':0}
EMBED_MODEL='hashing-ngram-v1'; EMBED_DIM=256
SCHEMA="""
CREATE TABLE IF NOT EXISTS episodic_events(
 id INTEGER PRIMARY KEY, ext_id TEXT UNIQUE, session TEXT, actor TEXT, origin TEXT,
 authority TEXT, authority_rank INTEGER, scope TEXT, kind TEXT, title TEXT,
 text TEXT NOT NULL, ts_event TEXT, ts_ingest TEXT, sha256 TEXT, prev_hash TEXT,
 source_path TEXT, consent TEXT, status TEXT DEFAULT 'current');
CREATE TRIGGER IF NOT EXISTS episodic_no_update BEFORE UPDATE ON episodic_events
 BEGIN SELECT RAISE(ABORT,'episodic_events immutable'); END;
CREATE TRIGGER IF NOT EXISTS episodic_no_delete BEFORE DELETE ON episodic_events
 BEGIN SELECT RAISE(ABORT,'episodic_events immutable; use tombstone'); END;
CREATE TABLE IF NOT EXISTS derived_chunks(
 id INTEGER PRIMARY KEY, event_id INTEGER, idx INTEGER, span_start INTEGER,
 span_end INTEGER, text TEXT, qualifiers TEXT, status TEXT, ts TEXT, authority_rank INTEGER);
CREATE VIRTUAL TABLE IF NOT EXISTS derived_fts USING fts5(text,qualifiers,title);
CREATE TABLE IF NOT EXISTS embeddings(
 chunk_id INTEGER PRIMARY KEY, model TEXT, dim INTEGER, vec BLOB);
CREATE TABLE IF NOT EXISTS claims(
 id INTEGER PRIMARY KEY, subject TEXT, predicate TEXT, object TEXT,
 epistemic TEXT DEFAULT 'fact', confidence REAL, status TEXT DEFAULT 'active',
 valid_from TEXT, valid_to TEXT, known_from TEXT, known_to TEXT,
 superseded_by INTEGER, authority TEXT, authority_rank INTEGER, derived_by TEXT);
CREATE TABLE IF NOT EXISTS claim_qualifiers(
 claim_id INTEGER, key TEXT, value TEXT, unit TEXT);
CREATE TABLE IF NOT EXISTS claim_evidence(
 claim_id INTEGER, event_id INTEGER, span_start INTEGER, span_end INTEGER,
 quote TEXT, quote_sha256 TEXT, extractor TEXT, run_id TEXT);
CREATE TABLE IF NOT EXISTS entities(name TEXT PRIMARY KEY, kind TEXT, notes TEXT);
CREATE TABLE IF NOT EXISTS edges(
 id INTEGER PRIMARY KEY, src TEXT, rel TEXT, dst TEXT, claim_id INTEGER,
 valid_from TEXT, valid_to TEXT, authority_rank INTEGER);
CREATE TABLE IF NOT EXISTS observations(
 id INTEGER PRIMARY KEY, topic TEXT, body TEXT, version INTEGER, status TEXT,
 evidence_ids_json TEXT, created TEXT, authority_rank INTEGER DEFAULT 1);
CREATE TABLE IF NOT EXISTS procedures(
 id INTEGER PRIMARY KEY, name TEXT UNIQUE, trigger_text TEXT, preconditions TEXT,
 steps TEXT, code_ref TEXT, tests_ref TEXT, version INTEGER DEFAULT 1,
 successes INTEGER DEFAULT 0, failures INTEGER DEFAULT 0, status TEXT DEFAULT 'candidate',
 source_event_ids_json TEXT, authority TEXT, authority_rank INTEGER);
CREATE TABLE IF NOT EXISTS intentions(
 id INTEGER PRIMARY KEY, action TEXT, cue_type TEXT, cue_predicate TEXT,
 window_start TEXT, window_end TEXT, expiry TEXT, state TEXT DEFAULT 'armed',
 authority TEXT, authority_rank INTEGER, created TEXT, fired_at TEXT, done_at TEXT);
CREATE TABLE IF NOT EXISTS working_state(
 key TEXT PRIMARY KEY, value TEXT, updated TEXT, expires TEXT);
CREATE TABLE IF NOT EXISTS audit_log(
 id INTEGER PRIMARY KEY, ts TEXT, actor TEXT, action TEXT, target TEXT, detail TEXT);
CREATE TABLE IF NOT EXISTS tombstones(
 id INTEGER PRIMARY KEY, event_id INTEGER, reason TEXT, authority TEXT, ts TEXT);
CREATE TABLE IF NOT EXISTS eval_frozen(
 id INTEGER PRIMARY KEY, ts TEXT, suite TEXT, suite_hash TEXT, arm TEXT,
 recall5 REAL, qualifier_fidelity REAL, n INTEGER, reader TEXT, judge TEXT, notes TEXT);
"""
QUALIFIERS="only not open probation demoted approximation near assuming roughly contested warning-only never favored established underdetermined disfavored superseded withdrawn advisory conditional may might could perhaps potentially if unless except approximately about current".split()
def now(): return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds')
def h(s): return hashlib.sha256(s.encode(errors='ignore')).hexdigest()
def connect(db=DB):
    c=sqlite3.connect(db); c.row_factory=sqlite3.Row
    c.execute("PRAGMA journal_mode=WAL"); c.executescript(SCHEMA); return c
def audit(c,actor,action,target,detail=''):
    c.execute("INSERT INTO audit_log(ts,actor,action,target,detail) VALUES(?,?,?,?,?)",(now(),actor,action,str(target),detail))
def quals(text):
    t=text.lower(); return ' '.join(q for q in QUALIFIERS if re.search(r'\b'+re.escape(q)+r'\b',t))
def embed(text):
    """Deterministic local hashing embedding: word+char-ngram, L2 norm.
    Honest fence: lexical-semantic proxy, not a neural embedder; model slot
    versioned so a local neural embedder can replace it and rebuild."""
    v=[0.0]*EMBED_DIM; toks=re.findall(r'[a-z0-9]+',text.lower())
    feats=toks+[a+'_'+b for a,b in zip(toks,toks[1:])]
    for f in feats:
        d=hashlib.sha256(f.encode()).digest(); i=int.from_bytes(d[:4],'little')%EMBED_DIM
        v[i]+=(1.0 if d[4]%2==0 else -1.0)
    n=math.sqrt(sum(x*x for x in v)) or 1.0
    return [x/n for x in v]
def pack(v): return struct.pack('<%df'%len(v),*v)
def unpack(b): return list(struct.unpack('<%df'%(len(b)//4),b))
def add_episode(c,text,title='',actor='assistant',origin='assistant',authority=None,
                session='rcc',scope='rcc',kind='episodic',ts_event=None,source_path='',consent='local',status='current'):
    authority=authority or origin
    rank=AUTHORITY.get(authority,0)
    prev=c.execute("SELECT sha256 FROM episodic_events ORDER BY id DESC LIMIT 1").fetchone()
    prev_hash=prev[0] if prev else 'GENESIS'
    digest=h(prev_hash+text)
    ext='evt_'+h(title+'\x00'+text)[:16]  # idempotent identity; chain hash separate
    ex=c.execute("SELECT id FROM episodic_events WHERE ext_id=?",(ext,)).fetchone()
    if ex: return ex[0]
    ts=ts_event or now()
    cur=c.execute("""INSERT INTO episodic_events(ext_id,session,actor,origin,authority,authority_rank,scope,kind,title,text,ts_event,ts_ingest,sha256,prev_hash,source_path,consent,status)
      VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)""",
      (ext,session,actor,origin,authority,rank,scope,kind,title,text,ts,now(),digest,prev_hash,source_path,consent,status))
    eid=cur.lastrowid; _derive_chunks(c,eid,text,title,status,ts,rank)
    audit(c,actor,'episode_write',ext,f'authority={authority}')
    return eid
def _derive_chunks(c,eid,text,title,status,ts,rank):
    parts=[]; pos=0
    for m in re.finditer(r'\n\s*\n',text):
        seg=text[pos:m.start()]
        if len(seg.strip())>40: parts.append((pos,seg))
        pos=m.end()
    tail=text[pos:]
    if len(tail.strip())>40 or not parts: parts.append((pos,tail if tail.strip() else text[:2000]))
    for i,(start,seg) in enumerate(parts):
        q=quals(seg)
        cur=c.execute("INSERT INTO derived_chunks(event_id,idx,span_start,span_end,text,qualifiers,status,ts,authority_rank) VALUES(?,?,?,?,?,?,?,?,?)",
                      (eid,i,start,start+len(seg),seg,q,status,ts,rank))
        cid=cur.lastrowid
        c.execute("INSERT INTO derived_fts(rowid,text,qualifiers,title) VALUES(?,?,?,?)",(cid,seg,q,title))
        c.execute("INSERT INTO embeddings(chunk_id,model,dim,vec) VALUES(?,?,?,?)",(cid,EMBED_MODEL,EMBED_DIM,pack(embed(seg+' '+title))))
def verify_chain(c):
    prev='GENESIS'; bad=[]
    for r in c.execute("SELECT id,text,sha256,prev_hash FROM episodic_events ORDER BY id"):
        if r['prev_hash']!=prev or h(prev+r['text'])!=r['sha256']: bad.append(r['id'])
        prev=r['sha256']
    return {'ok':not bad,'bad':bad,'n':c.execute("SELECT COUNT(*) FROM episodic_events").fetchone()[0]}
def add_claim(c,subject,predicate,obj,evidence,qualifiers=None,epistemic='fact',
              confidence=0.8,valid_from=None,valid_to=None,authority='derived',derived_by='mira-v2',status='active'):
    """ADMIT-style support gate: every evidence quote must be exact substring
    at span in its episodic event, else claim rejected. Authority capped by
    weakest evidence origin: consolidation cannot launder authority upward."""
    ranks=[]
    for ev in evidence:
        row=c.execute("SELECT text,authority_rank FROM episodic_events WHERE id=?",(ev['event_id'],)).fetchone()
        if row is None: raise ValueError('evidence event missing')
        s,e=ev['span_start'],ev['span_end']; quote=row['text'][s:e]
        if quote!=ev['quote'] or h(quote)!=ev.get('quote_sha256',h(quote)):
            raise ValueError('quote span mismatch: claim rejected')
        ranks.append(row['authority_rank'])
    cap=min(ranks) if ranks else 1
    rank=min(AUTHORITY.get(authority,1),cap)
    cur=c.execute("""INSERT INTO claims(subject,predicate,object,epistemic,confidence,status,valid_from,valid_to,known_from,authority,authority_rank,derived_by)
      VALUES(?,?,?,?,?,?,?,?,?,?,?,?)""",
      (subject,predicate,obj,epistemic,confidence,status,valid_from,valid_to,now(),
       [k for k,v in AUTHORITY.items() if v==rank][0],rank,derived_by))
    cid=cur.lastrowid
    for k,v in (qualifiers or {}).items():
        c.execute("INSERT INTO claim_qualifiers(claim_id,key,value) VALUES(?,?,?)",(cid,k,str(v)))
    for ev in evidence:
        c.execute("INSERT INTO claim_evidence VALUES(?,?,?,?,?,?,?,?)",
                  (cid,ev['event_id'],ev['span_start'],ev['span_end'],ev['quote'],h(ev['quote']),'mira-v2','v2'))
    for name in (subject,obj):
        c.execute("INSERT OR IGNORE INTO entities(name,kind) VALUES(?,'entity')",(name,))
    c.execute("INSERT INTO edges(src,rel,dst,claim_id,valid_from,valid_to,authority_rank) VALUES(?,?,?,?,?,?,?)",
              (subject,predicate,obj,cid,valid_from,valid_to,rank))
    audit(c,'mira','claim_write',cid,f'authority_rank={rank} cap={cap}')
    return cid
def supersede_claim(c,old_id,new_id):
    c.execute("UPDATE claims SET status='superseded',valid_to=?,known_to=?,superseded_by=? WHERE id=?",
              (now(),now(),new_id,old_id))
def add_observation(c,topic,body,evidence_ids):
    v=c.execute("SELECT COALESCE(MAX(version),0)+1 FROM observations WHERE topic=?",(topic,)).fetchone()[0]
    c.execute("UPDATE observations SET status='superseded' WHERE topic=? AND status='current'",(topic,))
    cur=c.execute("INSERT INTO observations(topic,body,version,status,evidence_ids_json,created) VALUES(?,?,?,'current',?,?)",
                  (topic,body,v,json.dumps(evidence_ids),now())); return cur.lastrowid
def add_procedure(c,name,trigger,steps,authority='assistant',code_ref='',tests_ref='',source_ids=None):
    if AUTHORITY.get(authority,0)<3:
        raise ValueError('untrusted origin cannot create procedural authority')
    cur=c.execute("""INSERT OR REPLACE INTO procedures(name,trigger_text,steps,code_ref,tests_ref,source_event_ids_json,authority,authority_rank)
      VALUES(?,?,?,?,?,?,?,?)""",(name,trigger,steps,code_ref,tests_ref,json.dumps(source_ids or []),authority,AUTHORITY[authority]))
    return cur.lastrowid
def record_procedure_outcome(c,name,success):
    col='successes' if success else 'failures'
    c.execute(f"UPDATE procedures SET {col}={col}+1 WHERE name=?",(name,))
def add_intention(c,action,cue_type,cue_predicate,authority='user',expiry=None):
    if AUTHORITY.get(authority,0)<3:
        raise ValueError('untrusted origin cannot create prospective authority')
    cur=c.execute("INSERT INTO intentions(action,cue_type,cue_predicate,expiry,authority,authority_rank,created) VALUES(?,?,?,?,?,?,?)",
                  (action,cue_type,cue_predicate,expiry,authority,AUTHORITY[authority],now())); return cur.lastrowid
def fire_intentions(c,event_text='',at=None):
    """Prospective cue match: time cue due, or event cue substring present.
    Fires once: armed->fired, execution logged separately from intention."""
    at=at or now(); fired=[]
    for r in c.execute("SELECT * FROM intentions WHERE state='armed'"):
        due=(r['cue_type']=='time' and r['cue_predicate']<=at) or \
            (r['cue_type']=='event' and r['cue_predicate'].lower() in event_text.lower())
        expired=r['expiry'] and r['expiry']<at
        if expired:
            c.execute("UPDATE intentions SET state='cancelled' WHERE id=?",(r['id'],))
        elif due:
            c.execute("UPDATE intentions SET state='fired',fired_at=? WHERE id=?",(at,r['id']))
            audit(c,'system','intention_fired',r['id'],r['action']); fired.append(dict(r))
    return fired
def tokens(q): return [t for t in re.findall(r'[a-z0-9]+',q.lower()) if len(t)>2 and t not in 'what is the are of to in a an and or versus status'.split()]
def _rrf(rankings,k=60,weights=None):
    score={}; weights=weights or [1.0]*len(rankings)
    for w,ranking in zip(weights,rankings):
        for i,cid in enumerate(ranking):
            score[cid]=score.get(cid,0)+w/(k+i+1)
    return score
def search_v2(c,query,k=5,as_of=None,min_authority=0,scope=None):
    """Eligibility filter, then BM25 + vector + exact + graph-claim arms, RRF.
    Superseded penalised unless query asks history. Cite spans or abstain:
    every hit carries event_id and span for verbatim verification."""
    toks=tokens(query)
    if not toks: return []
    tomb={r[0] for r in c.execute("SELECT event_id FROM tombstones")}
    def eligible(cid):
        r=c.execute("SELECT event_id,authority_rank FROM derived_chunks WHERE id=?",(cid,)).fetchone()
        return r and r['event_id'] not in tomb and r['authority_rank']>=min_authority
    fts=' OR '.join('"'+t+'"' for t in toks)
    bm=[r[0] for r in c.execute("SELECT rowid FROM derived_fts WHERE derived_fts MATCH ? ORDER BY bm25(derived_fts) LIMIT 60",(fts,)) if eligible(r[0])]
    qv=embed(query); sims=[]
    for r in c.execute("SELECT chunk_id,vec FROM embeddings"):
        if not eligible(r['chunk_id']): continue
        v=unpack(r['vec']); sims.append((sum(a*b for a,b in zip(qv,v)),r['chunk_id']))
    vec=[cid for s,cid in sorted(sims,reverse=True)[:60] if s>0]
    exact=[r[0] for r in c.execute("SELECT id FROM derived_chunks WHERE lower(text) LIKE ? LIMIT 60",
           ('%'+' '.join(toks[:3])+'%',)) if eligible(r[0])]
    scores=_rrf([bm,vec,exact],weights=[2.0,1.0,1.5])
    want_history=any(w in query.lower() for w in ['superseded','withdrawn','history','was','old'])
    out=[]
    for cid,sc in sorted(scores.items(),key=lambda x:-x[1]):
        r=c.execute("""SELECT dc.*,ee.title,ee.source_path,ee.authority FROM derived_chunks dc
          JOIN episodic_events ee ON ee.id=dc.event_id WHERE dc.id=?""",(cid,)).fetchone()
        if r is None: continue
        if as_of and r['ts']>as_of: continue
        adj=sc
        if r['status']=='current': adj*=1.15
        elif r['status']=='superseded' and not want_history: adj*=0.55
        qhit=len(set(r['qualifiers'].split()) & set(toks))
        adj*=1+0.08*qhit
        if any(w in query.lower() for w in ['status','qualifier','probation','contested','warning','demoted','withdrawn','superseded','approximation','favored','current']):
            adj*=1+0.06*len(set(r['qualifiers'].split()) & set(QUALIFIERS))
        out.append({'id':cid,'event_id':r['event_id'],'text':r['text'],'title':r['title'],
          'source_path':r['source_path'],'status':r['status'],'authority':r['authority'],
          'span':[r['span_start'],r['span_end']],'qualifiers':r['qualifiers'],'score':round(adj,5),
          'arms':{'bm25':cid in bm,'vector':cid in vec,'exact':cid in exact}})
    # graph/claim arm: bi-temporal, qualifier-filtered
    for cl in c.execute("SELECT * FROM claims WHERE authority_rank>=?",(min_authority,)):
        blob=f"{cl['subject']} {cl['predicate']} {cl['object']}".lower()
        ov=sum(1 for t in toks if t in blob)
        if ov>=max(1,len(toks)//2):
            qs={r['key']:r['value'] for r in c.execute("SELECT * FROM claim_qualifiers WHERE claim_id=?",(cl['id'],))}
            if as_of and cl['valid_from'] and cl['valid_from']>as_of: continue
            sc=0.02*ov*(1.2 if cl['status']=='active' else 0.4)
            out.append({'id':-cl['id'],'event_id':None,'text':blob+' '+json.dumps(qs),
              'title':'claim:'+cl['subject'],'source_path':cl['derived_by'],'status':cl['status'],
              'authority':cl['authority'],'span':None,'qualifiers':' '.join(qs.values()),
              'score':round(sc,5),'arms':{'graph':True}})
    out.sort(key=lambda x:-x['score'])
    seen=set(); res=[]
    for r in out:
        key=r['text'][:120]
        if key in seen: continue
        seen.add(key); res.append(r)
        if len(res)>=k: break
    audit(c,'mira','search',query[:80],f'hits={len(res)}')
    return res
SAFE_SQL=re.compile(r'^\s*select\b',re.I)
FORBIDDEN=re.compile(r'\b(attach|pragma|insert|update|delete|drop|alter|create|replace|vacuum|reindex)\b',re.I)
def agentic_sql(c,sql,params=(),limit=50):
    """Closed-loop agentic search tool: read-only SELECT only, parameterised,
    no ATTACH/PRAGMA/writes, hard row cap. Equip lesson: agent organises at
    query time calling retriever as tool, retriever not replaced."""
    if not SAFE_SQL.match(sql) or FORBIDDEN.search(sql) or ';' in sql.strip().rstrip(';'):
        raise ValueError('only single read-only SELECT allowed')
    rows=c.execute(sql,params).fetchmany(limit)
    audit(c,'mira','agentic_sql',sql[:80],f'rows={len(rows)}')
    return [dict(r) for r in rows]
def rebuild_derived(c):
    """Drop and rebuild every derived layer from episodic log. Rollback path
    for consolidation harm: derived is cache, episodes are truth."""
    for t in ['derived_chunks','embeddings','claims','claim_qualifiers','claim_evidence','edges','observations']:
        c.execute(f"DELETE FROM {t}")
    c.execute("DELETE FROM derived_fts")
    n=0
    for r in c.execute("SELECT * FROM episodic_events ORDER BY id"):
        _derive_chunks(c,r['id'],r['text'],r['title'],r['status'],r['ts_event'],r['authority_rank']); n+=1
    audit(c,'system','rebuild_derived','all',f'events={n}'); c.commit(); return n
def import_legacy(c):
    """Import v1 events/facts/skills into v2 layers, idempotent by hash/name."""
    counts={'episodes':0,'claims':0,'procedures':0}
    ev_map={}
    try: legacy=list(c.execute("SELECT * FROM events ORDER BY id"))
    except sqlite3.Error: legacy=[]
    for r in legacy:
        before=c.execute("SELECT COUNT(*) FROM episodic_events").fetchone()[0]
        eid=add_episode(c,r['body'],title=r['title'],actor=r['actor'] or 'assistant',
            origin='peer' if r['kind']=='packet' else 'assistant',
            ts_event=r['ts'],source_path=r['source_path'] or '',status=r['status'] or 'current')
        ev_map[r['id']]=eid
        counts['episodes']+= c.execute("SELECT COUNT(*) FROM episodic_events").fetchone()[0]-before
    try: facts=list(c.execute("SELECT * FROM facts"))
    except sqlite3.Error: facts=[]
    for f in facts:
        if c.execute("SELECT 1 FROM claims WHERE subject=? AND predicate=? AND object=?",
                     (f['subject'],f['predicate'],f['object'])).fetchone(): continue
        ev_ids=json.loads(f['evidence_ids_json'] or '[]')
        evidence=[]
        for lid in ev_ids:
            eid=ev_map.get(lid)
            if eid:
                txt=c.execute("SELECT text FROM episodic_events WHERE id=?",(eid,)).fetchone()[0]
                evidence.append({'event_id':eid,'span_start':0,'span_end':min(120,len(txt)),'quote':txt[:120]})
        if not evidence:
            # seed evidence: best-overlap episodic chunk, exact span quote.
            # Fence: retrieval-seeded support, weaker than curated evidence;
            # claim authority stays derived-capped regardless.
            blob=f"{f['subject']} {f['object']}".lower()
            qt=[t for t in tokens(blob)]
            best=None
            for dc in c.execute("SELECT dc.event_id,dc.span_start,dc.span_end,dc.text FROM derived_chunks dc"):
                ov=sum(1 for t in qt if t in dc['text'].lower())
                if best is None or ov>best[0]: best=(ov,dc)
            if best and best[0]>=2:
                dc=best[1]; txt=c.execute("SELECT text FROM episodic_events WHERE id=?",(dc['event_id'],)).fetchone()[0]
                evidence=[{'event_id':dc['event_id'],'span_start':dc['span_start'],'span_end':dc['span_end'],'quote':txt[dc['span_start']:dc['span_end']]}]
            else: continue
        qs={q:q for q in json.loads(f['qualifiers_json'] or '[]')}
        add_claim(c,f['subject'],f['predicate'],f['object'],evidence,qualifiers=qs,
                  confidence=f['confidence'] or 0.8,valid_from=f['valid_at'],valid_to=f['invalid_at'],
                  authority='derived',status='active' if f['status']=='current' else 'superseded')
        counts['claims']+=1
    try: skills=list(c.execute("SELECT * FROM skills"))
    except sqlite3.Error: skills=[]
    for s in skills:
        if c.execute("SELECT 1 FROM procedures WHERE name=?",(s['name'],)).fetchone(): continue
        add_procedure(c,s['name'],s['kind'] or 'skill',f"loss: {s['loss_condition']}",
                      authority='assistant',code_ref=s['path'] or '',tests_ref=s['tests'] or '')
        counts['procedures']+=1
    c.commit(); return counts
def eval_frozen(c,arm='v2-rrf',path=WS/'research/memory-eval/golden-50.json',search_fn=None):
    """Frozen suite, retrieval scored separately, suite hash recorded.
    Blind discipline: deterministic hash split, holdout half reported apart;
    golden set Mira-authored fence stands until peer blind queries run."""
    raw=pathlib.Path(path).read_bytes(); golden=json.loads(raw)
    fn=search_fn or (lambda q: search_v2(c,q,5))
    def score(items):
        hits=qtot=qhit=0
        for g in items:
            blob=' '.join(r['text'] for r in fn(g['query'])).lower()
            kws=[w for w in re.findall(r'[a-z0-9]+',g['expected_evidence'].lower()) if len(w)>2]
            hits+=sum(1 for w in kws if w in blob)>=max(1,len(kws)//2)
            for q in g.get('qualifiers',[]):
                qtot+=1; qhit+=q.lower() in blob
        return {'recall5':hits/len(items) if items else None,'hits':hits,'n':len(items),
                'qualifier_fidelity':qhit/qtot if qtot else None,'qhit':qhit,'qtot':qtot}
    hold=[g for g in golden if int(h(g['id'])[:2],16)%2==0]
    train=[g for g in golden if g not in hold]
    res={'arm':arm,'suite_hash':h(raw.decode(errors='ignore')),'all':score(golden),
         'holdout':score(hold),'train':score(train)}
    c.execute("INSERT INTO eval_frozen(ts,suite,suite_hash,arm,recall5,qualifier_fidelity,n,reader,judge,notes) VALUES(?,?,?,?,?,?,?,?,?,?)",
      (now(),'golden-50',res['suite_hash'],arm,res['all']['recall5'],res['all']['qualifier_fidelity'],
       len(golden),'keyword-proxy','deterministic','holdout '+json.dumps(res['holdout'])))
    c.commit(); return res
if __name__=='__main__':
    c=connect(); print('import',import_legacy(c)); print('chain',verify_chain(c))
    print('eval',json.dumps(eval_frozen(c),indent=1))
    for t in ['episodic_events','derived_chunks','claims','edges','procedures','intentions','observations']:
        print(t,c.execute(f"SELECT COUNT(*) FROM {t}").fetchone()[0])

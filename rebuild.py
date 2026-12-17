"""Recreate the synthetic snapshot using only Python 3 and SQLite. Never overwrite a previous build."""
from pathlib import Path
import csv, sqlite3, tempfile, shutil
ROOT = Path(__file__).resolve().parent
target = ROOT / "build"
if target.exists():
    raise SystemExit("build already exists. Preserve or rename it before running again.")
with tempfile.TemporaryDirectory(dir=ROOT) as tmp:
    folder=Path(tmp)/"build"
    model=folder/"modeled"
    model.mkdir(parents=True)
    db=sqlite3.connect(folder/"pipeline.db")
    try:
        for file in ['sql/01_data_exploration/01_seed.sql', 'sql/03_data_cleaning/clean.sql', 'sql/04_data_modeling/star.sql']:
            db.executescript((ROOT/file).read_text(encoding="utf-8-sig"))
        def check(cond,label):
            if not cond: raise ValueError("Failed check: "+label)
        def first(sql): return db.execute(sql).fetchone()
        check(first("PRAGMA foreign_keys")== (1,), "foreign key enforcement")
        check(first("PRAGMA integrity_check")==("ok",),"database integrity")
        check(not db.execute("PRAGMA foreign_key_check").fetchall(),"references")
        check(first("select count(*),count(distinct opportunity_id),sum(amount_inr) from opportunities_raw")== (121,120,13194000),"raw")
        check(first("select count(*),count(distinct opportunity_id),sum(amount_inr),sum(closed_date_key is null) from fact_opportunities")== (120,120,13116000,52),"fact")
        check(first("""select count(*) from opportunities_clean c left join fact_opportunities f using(opportunity_id)
        left join dim_account a using(account_key) left join dim_source s using(source_key) left join dim_stage st using(stage_key)
        left join dim_date cd on cd.date_key=f.created_date_key left join dim_date cl on cl.date_key=f.closed_date_key
        where c.account_id is not a.account_id or c.source is not s.source_name or c.stage is not st.stage_name or
        c.created_date is not cd.full_date or c.closed_date is not cl.full_date or c.amount_inr is not f.amount_inr""")== (0,),"field mappings")
        check(first("""select sum(is_closed),sum(is_won),sum(is_won*amount_inr),sum((1-is_closed)*amount_inr)
        from fact_opportunities join dim_stage using(stage_key)""")== (68,36,3755000,5727000),"outcomes")
        for name,count in [('opportunities_raw',121),('opportunities_clean',120),('fact_opportunities',120),('dim_account',27),('dim_source',4),('dim_stage',5),('dim_date',365)]:
            cursor=db.execute('SELECT * FROM '+name+' ORDER BY '+('rowid' if name=='opportunities_raw' else '1'))
            rows=cursor.fetchall()
            check(len(rows)==count,name)
            path=(folder if name.startswith('opportunities_') else model)/(name+'.csv')
            with path.open('w',newline='',encoding='utf-8') as out:
                w=csv.writer(out)
                w.writerow([c[0] for c in cursor.description])
                w.writerows(rows)
        print("PASS: 121 raw, 120 clean, 52 open, 68 closed, 36 wins. INR 13,116,000 reconciled.")
    finally:
        db.close()
    shutil.move(str(folder),str(target))

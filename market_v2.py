"""Standalone dashboard for Portfolio Daily Brief, Python 3.9+."""
import argparse
import json
import math
import re
from datetime import date,timedelta
from pathlib import Path
from statistics import mean,pstdev

ROOT=Path(__file__).resolve().parent

def read(p):
    return p.read_text(encoding="utf-8-sig")

def require(ok,msg):
    if not ok:
        raise ValueError(msg)

def indicators(rows,day):
 a=[r[:] for r in rows[-50:]]
 prev=[r[:] for r in rows[:-50]]
 dates=[date.fromisoformat(r[0]) for r in rows]
 require(len(a)==50 and dates==sorted(set(dates)) and a[-1][0]==day,'Missing, stale or unordered bars')
 require(all(len(r)==6 and 0<r[3]<=min(r[1],r[4])<=max(r[1],r[4])<=r[2] for r in rows),'Bad OHLC')
 require(all(r[5]>0 for r in a),'Volume unavailable')
 x={'a':a}
 b=prev+a;c=[r[4] for r in b];x['n']=len(b)
 def ema(v,k):
  z=[v[0]]
  for p in v[1:]:z.append(z[-1]+2/(k+1)*(p-z[-1]))
  return z
 dif=[u-v for u,v in zip(ema(c,12),ema(c,26))];sig=ema(dif,9)
 def wild(v):
  z=[None]*14+[mean(v[:14])]
  for p in v[14:]:z.append((z[-1]*13+p)/14)
  return z
 delta=[v-u for u,v in zip(c,c[1:])];up=wild([max(d,0) for d in delta]);dn=wild([max(-d,0) for d in delta]);atr=wild([max(r[2],last)-min(r[3],last) for r,last in zip(b[1:],c)])
 for i in range(len(prev),len(c)):
  p=c[i-19:i+1] if i>=19 else []
  mid=mean(p) if p else None;sd=2*pstdev(p) if p else None
  b[i].extend([round(t,5) if t!=None else None for t in [mid,mid+sd if p else None,mid-sd if p else None,mean(c[i-49:i+1]) if i>=49 else None,100*up[i]/(up[i]+dn[i]) if i>=14 and up[i]+dn[i] else None,dif[i],sig[i],atr[i]]])
 x['ratio']=round(a[-1][5]/mean(r[5] for r in a[-21:-1]),2)

 return x

def example():
    end=date(2025,3,28)
    dates=[end-timedelta(days=i) for i in range(110) if (end-timedelta(days=i)).weekday()<5][::-1]
    data={}
    for k,s in enumerate(['SPYM','QQQM','VXUS','DEMO']):
        rows=[]
        for i,d in enumerate(dates):
            p=50+20*k+i*.13+5*math.cos(i/6+k)
            rows.append([d.isoformat(),p,p+2,p-2,p+math.sin(i),110000+i*200])
        data[s]={'a':rows}
    return dict(as_of=end.isoformat(),positions=dict(SPYM=8,QQQM=2,VXUS=1),cash=400,fee_per_trade=1,high_52w=75),data,{}

def build(pf,market,extra,base,policy,demo=False):
    day=pf['as_of']
    date.fromisoformat(day)
    qty=pf['positions']
    require('SPYM' in qty and set(qty)<=market.keys(),'Incomplete holdings')
    require(all(re.fullmatch('[A-Z][A-Z0-9.-]{0,11}',s) for s in market),'Ticker format')
    require(all(isinstance(n,(int,float)) and math.isfinite(n) and n>=0 for n in [*qty.values(),pf['cash'],pf['fee_per_trade'],pf.get('budget',0)]),'Account values')
    require(not extra or extra.get('as_of')==day,'Stale signal snapshot')
    if extra.get('survey'):
        require(0<=(date.fromisoformat(day)-date.fromisoformat(extra['survey']['date'])).days<=7,'Survey age')
    data={}
    for s in dict.fromkeys([*qty,*market]):
        item=market[s]
        x=indicators(item['a'],day)
        require([r[0] for r in x['a']]==[r[0] for r in market['SPYM']['a'][-50:]],'Sessions differ')
        x['ma']=float(item.get('ma') or 0)
        for k in ['short','prev','now','days']:
            v=item.get(k)
            if v is not None:
                require(re.fullmatch(r'[\d,.%A-Z -]{1,20}',str(v)),k)
                x[k]=v
        data[s]=x
    rules=dict(active=base['targets'],limits=base['limits'],max_fee_pct=1,
        tiers=policy['buy_rules']['tiers'],future_inactive='未启用',
        extra='额外预算默认关闭。每轮回撤同档只加码一次，按成交记录复核。',
        rebalancing='先补低配，保留现金下限。',research={'商业模式':20,'财务':20,'成长':20,'估值':20,'风险':10,'组合':10},
        gates=['基本面先行','每股 2.5 ATR ≤ 净值 2%','潜在空间至少为风险两倍','收盘和 MA50 高于 MA200'],
        tracking=['TWR','XIRR','最大回撤','费用','基准'])
    high=pf.get('high_52w')
    if high is not None:
        require(high>=max(r[2] for r in data['SPYM']['a']),'52-week high inconsistent')
    acct=dict(date=day,qty=qty,cash=pf['cash'],fee=pf['fee_per_trade'],high=high)
    out=read(ROOT/'market_v2.tpl')
    for key,value in dict(ACCOUNT=acct,DATA=data,SIGNALS=extra,RULES=rules).items():
        payload=json.dumps(value,ensure_ascii=False,allow_nan=False,separators=(',',':')).replace('<',r'\u003c')
        out=out.replace('@@'+key+'@@',payload)
    out=out.replace('@@DAY@@',day).replace('@@BUDGET@@',str(pf.get('budget',0))).replace('@@MODE@@','模拟数据 · 非真实行情' if demo else '个人快照 · 仅研究')
    return out

def run():
    cli=argparse.ArgumentParser()
    cli.add_argument('--demo',action='store_true')
    cli.add_argument('--folder',type=Path,default=ROOT/'.private')
    args=cli.parse_args()
    folder=args.folder
    load=lambda p:json.loads(read(p))
    if args.demo:
        pf,m,d=example()
    else:
        pf=load(folder/'portfolio.json')
        m=load(folder/'markets.json')
        d=load(folder/'signals.json') if (folder/'signals.json').exists() else {}
    html=build(pf,m,d,load(ROOT/'targets.json'),load(ROOT/'drawdown_policy.json'),args.demo)
    folder.mkdir(parents=True,exist_ok=True)
    dest=folder/('market-demo.html' if args.demo else 'market.html')
    dest.write_text(html,encoding='utf8')
    print(dest)

if __name__=='__main__':
    run()


"""Optional public data adapters. No broker or portfolio access."""
import argparse
import csv
import html
import io
import json
import os
import re
import time
import urllib.request
from datetime import date
from pathlib import Path


def fetch(url):
    time.sleep(.45)
    agent = 'PortfolioDailyBrief/2.0'
    if url.startswith('https://data.sec.gov/'):
        agent += ' ' + os.environ['SEC_CONTACT']
    req = urllib.request.Request(url, headers={'User-Agent':agent})
    with urllib.request.urlopen(req,timeout=15) as h:
        return h.read().decode('utf-8-sig')


def plain(text):
    return ' '.join(html.unescape(re.sub(r'<[^>]+>', ' ', text)).split())


def options(raw, day):
    text = plain(raw)
    stamp = day.strftime('%b ')+str(day.day)+day.strftime(', %Y')
    ratio = re.search(r'put/call volume ratio was ([\d.]+) on '+re.escape(stamp), text, re.I)
    rank = re.search(r'IV rank is (\d+).{0,80}?volatility of ([\d.]+)%', text, re.I)
    if not (ratio and rank):
        raise ValueError('Unconfirmed session or IV')
    rows = []
    for tr in re.findall(r'<tr\b[^>]*>(.*?)</tr>',raw,re.I|re.S):
        td = [plain(x) for x in re.findall(r'<td\b[^>]*>(.*?)</td>',tr,re.I|re.S)]
        if len(td)>=5 and 'DTE' in td[0] and re.fullmatch('[0-9,]+',td[3]) and re.fullmatch('[0-9.]+',td[4]):
            rows.append([td[0].split(' DTE')[0].rsplit(' ',1)[0],td[3],td[4]])
    return dict(iv=float(rank[2]),rank=int(rank[1]),pc=float(ratio[1]),oi=rows[:3])


def volatility(index, day):
    data = fetch('https://cdn.cboe.com/api/global/us_indices/daily_prices/'+index+'_History.csv')
    for row in csv.DictReader(io.StringIO(data)):
        r={k.strip().upper():v for k,v in row.items()}
        if r.get('DATE') in (day.strftime('%m/%d/%Y'),day.isoformat()):
            return float(r.get('CLOSE') or r[index])
    raise ValueError('VIX session missing')


def breadth(raw, day):
    stamp=day.strftime('%B ')+str(day.day)+day.strftime(', %Y')
    match=re.search(re.escape(stamp)+r', ([\d,]+) NYSE, Nasdaq and NYSE American stocks rose and ([\d,]+) fell.{1,120}?([\d,]+) made new 52-week highs and ([\d,]+) new lows',plain(raw))
    if not match:
        raise ValueError('Breadth unverified')
    return dict(zip(['up','down','high','low'],[int(n.replace(',','')) for n in match.groups()]))


def disclosures(cik,day,symbol):
    obj=json.loads(fetch('https://data.sec.gov/submissions/CIK'+cik.zfill(10)+'.json'))
    recent=obj['filings']['recent']
    result=[]
    for form,stamp,acc in zip(recent['form'],recent['filingDate'],recent['accessionNumber']):
        if form not in ('4','4/A','13F-HR','13F-HR/A') or stamp>day.isoformat():
            continue
        if not re.fullmatch(r'\d{10}-\d{2}-\d{6}',acc):
            continue
        result.append(dict(symbol=symbol,title=obj['name']+' · '+form+' · '+stamp,
            url='https://www.sec.gov/Archives/edgar/data/'+str(int(cik))+'/'+acc.replace('-','')+'/'+acc+'-index.htm'))
    return result[:3]


def main():
    cli=argparse.ArgumentParser()
    cli.add_argument('day',type=date.fromisoformat)
    cli.add_argument('symbols',nargs='*')
    cli.add_argument('--sec',action='append',default=[],help='SYMBOL=CIK or ALL=CIK for an investment manager')
    cli.add_argument('--folder',type=Path,default=Path(__file__).parent/'.private')
    args=cli.parse_args()
    day=args.day
    result=dict(as_of=day.isoformat(),options={},filings=[])
    def attempt(key,fn):
        try:
            return fn()
        except Exception as err:
            print(key,'unavailable:',type(err).__name__)
    for s in args.symbols:
        if not re.fullmatch('[A-Z]{1,6}',s):
            raise ValueError('Symbol')
        item=attempt(s,lambda:options(fetch('https://optioncharts.io/options/'+s),day))
        if item:
            result['options'][s]=item
    for spec in args.sec:
        symbol,cik=spec.split('=')
        if not re.fullmatch('[0-9]{1,10}',cik):
            raise ValueError('CIK')
        result['filings']+=attempt(symbol,lambda:disclosures(cik,day,'' if symbol=='ALL' else symbol)) or []
    result['vix']=attempt('VIX',lambda:[volatility(i,day) for i in ['VIX9D','VIX','VIX3M']])
    result['breadth']=attempt('breadth',lambda:breadth(fetch('https://www.insiderfinance.io/market-breadth'),day))
    if not any([result['vix'],result['breadth'],result['options'],result['filings']]):
        raise SystemExit('No verified data. Existing snapshot unchanged.')
    args.folder.mkdir(parents=True,exist_ok=True)
    path=args.folder/'signals.json'
    if path.exists():
        raise SystemExit('Snapshot exists. Select a fresh --folder.')
    with path.open('x',encoding='utf8') as h:
        json.dump(result,h,ensure_ascii=False,indent=2)


if __name__=='__main__':
    main()


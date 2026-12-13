<!doctype html><html lang=zh-CN><meta charset=utf-8><meta name=viewport content="width=device-width,initial-scale=1"><title>美股观察台 · v2</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#edf2f6;color:#162d44;font:14px/1.6 "Microsoft YaHei",sans-serif;font-variant-numeric:tabular-nums}header{background:#10293e;color:white;padding:18px 3%;display:flex;align-items:center;gap:24px;flex-wrap:wrap}header b{font-size:20px}header span{color:#bad4df}main{max-width:1600px;margin:auto;padding:16px 2%}section,aside,details{background:white;border:1px solid #dde5eb;border-radius:14px;padding:16px;min-width:0}.layout{display:grid;grid-template-columns:196px minmax(0,1fr) 278px;gap:12px}button,select,input{font:inherit;color:inherit;padding:6px 10px;border-radius:7px;border:1px solid #d7e2ea;background:white;cursor:pointer}button:hover,button.on{background:#133c54;color:white}h2,h3,p{margin:0 0 9px}h3{font-size:15px}small,.dim{font-size:12px;color:#577184}strong{font-size:22px}.row{display:flex;gap:9px;flex-wrap:wrap;align-items:center}.spread{justify-content:space-between}.up{color:#008671}.down{color:#c04637}.box{background:#eff7f8;border-radius:8px;padding:12px;margin:12px 0}.bar{display:flex;overflow:hidden;border-radius:6px;height:10px;margin:10px 0}.bar i{display:block}#list{padding:10px}#list button{width:100%;display:flex;justify-content:space-between;align-items:center;border:0;margin:2px 0;text-align:left;padding:7px 9px}#list button span{font-size:12px}#list .on span,#list .on small{color:white}#list h3{margin:6px 9px}canvas{width:100%;display:block;height:465px;cursor:crosshair;touch-action:pan-y}#tools{margin:8px 0;font-size:12px}#stats{font-size:13px;padding:6px 0}#quote{min-height:22px}details{margin-top:12px}summary{cursor:pointer;font-weight:bold;font-size:15px}a{color:#006c85}hr{border:none;border-top:1px solid #e0e9ee;margin:16px 0}input{width:90px}.scroll{overflow:auto}table{border-collapse:collapse;width:100%;white-space:nowrap;text-align:right}td,th{padding:7px 12px;border-bottom:1px solid #e7edf2}td:first-child,th:first-child{text-align:left}tr:hover{background:#eef7fa}tbody tr{cursor:pointer}#note{line-height:1.85}#brief{margin-bottom:14px}.pill{border-radius:20px;background:#daf3ed;color:#006458;font-weight:bold;padding:4px 10px}
@media(max-width:1150px){.layout{grid-template-columns:160px minmax(0,1fr)}#side{grid-column:1/-1;display:grid;gap:14px;grid-template-columns:1fr 1fr}#side hr{display:none}}@media(max-width:760px){.layout{display:block}#list{display:flex;overflow:auto}#list h3{display:none}#list button{min-width:120px}section,aside{padding:10px;margin-bottom:10px}header{gap:8px;font-size:12px}#side{display:block}canvas{height:405px}strong{font-size:18px}}
</style>
<header><b>美股观察台　/　收盘</b><span>@@DAY@@　美东 · 日线快照 · USD</span><span style="margin-left:auto">@@MODE@@　 /　仅研究</span></header>
<main><section class="row spread" id="brief"></section>
<div class="layout"><aside id="list"></aside>
<section><div class="row spread"><div class=row id=title></div><select id=period><option value=30>近 30 日</option><option value=20>近 20 日</option><option value=50>近 50 日</option></select></div>
<div id=stats class=row></div>
<div class=row id=tools><button class=on id=look>十字线</button><button id=trend>趋势线</button><button id=level>水平线</button><button id=undo>撤销</button><button id=clear>清空</button><button id=save>导出画线</button><button id=restore>导入</button><input hidden type=file id=file accept=".json"></div>
<div class=dim id=quote></div><canvas id=chart></canvas>
<div class=row><label><input style="width:auto" id=boll type=checkbox checked>布林带</label><label><input style="width:auto" id=ma type=checkbox checked>MA50</label><label><input style="width:auto" id=range type=checkbox checked>前20日高低</label><select id=sub><option>MACD</option><option>RSI</option></select><small id=hint></small></div>
</section>
<aside id=side><div><h3>收盘解读</h3><div id=note></div><div class=box id=gate></div></div><hr><div><h3>个股空头数据</h3><div id=short></div><hr><h3>市场情绪与波动</h3><div id="sent"></div></div></aside></div>
<details open><summary>期权与披露　·　随图表切换</summary><div id="opt" class="box"></div><div id="sec"></div></details>
<details open><summary>横向比较　·　点击行切换图表</summary><div class=scroll><table><thead><tr><th>代码</th><th>收盘</th><th>下轨</th><th>中轨</th><th>上轨</th><th>RSI 14</th><th>量 / 前20日均量</th><th>MA50</th><th>MA200</th><th>空头 / 流通股</th></tr></thead><tbody id=matrix></tbody></table></div></details>
<details open><summary>入金试算　·　SPYM 整股，未计入实盘</summary><p></p><div class=row>净到账 $<input type=number min=0 id=dep value=@@BUDGET@@>单笔费用 $<input id=fee type=number min=0 step=.01>冻结 $<input id=frozen type=number min=0 value=0></div><div id=plan class=box></div><small>按收盘价比较，假设本月尚未用掉入金额度。历史加码记录未核实，额外预算锁定。成交前需以券商可用余额及实际费用重算。</small></details>
<details><summary>投资纪律 v2　 /　业绩台账　 /　来源与计算方法</summary><div id=rules></div><p>行情按本地输入的交易日展示，最近 50 日可见。短样本下 MA50 及布林带早期留空，平滑指标对起点敏感。</p>
<p>布林带为 20 日均线 ± 2 倍总体标准差。RSI 和 ATR 用 Wilder 14 日平滑，MACD 为 EMA12−EMA26，信号线 EMA9，柱为两者差值。横虚线取截至昨日的 20 日高低，仅作观察参考。收盘越轨不代表反转。每只股票单独保存画线，换文件前建议导出。</p>
<a href="https://www.aaii.com/sentimentsurvey">AAII 调查</a>　<a href="https://www.finra.org/investors/insights/short-interest">FINRA 空头说明</a>　<a href="https://www.fidelity.com/learning-center/trading-investing/technical-analysis/technical-indicator-guide/bollinger-bands">布林带说明</a></details></main>
<script>
const D=@@SIGNALS@@;const M=@@DATA@@,R=@@RULES@@,A=@@ACCOUNT@@,$=k=>document.getElementById(k),keys=Object.keys(M),fmt=n=>n==null?'—':n.toFixed(2),last=s=>M[s].a.at(-1),price=s=>last(s)[4],pct=s=>(price(s)/M[s].a.at(-2)[4]-1)*100,nav=A.cash+Object.entries(A.qty).reduce((v,[k,q])=>v+q*price(k),0),change=s=>'<span class="'+(pct(s)>=0?'up':'down')+'">'+(pct(s)>=0?'+':'')+fmt(pct(s))+'%</span>';
let sym='SPYM',mode='look',anchor=null,lines={},geom={},cv=$('chart'),ctx=cv.getContext('2d'),storage='portfolio-desk-v2';
try{lines=JSON.parse(localStorage.getItem(storage)||'{}')}catch{}
$('brief').innerHTML='<div>账户净值　<strong>$'+fmt(nav)+'</strong></div>'+Object.entries(A.qty).map(([s,q])=>'<div><b>'+s+'</b>　'+q+' 股　'+fmt(100*q*price(s)/nav)+'%</div>').join('')+'<div>现金　<b>$'+A.cash+'</b></div><span class=pill>仅试算 · 不下单</span>';
$('fee').value=A.fee;
function plan(){
 if(!A.high){$('plan').textContent='未核实 52 周高点，暂停试算';return} let [x,f,h]=['dep','fee','frozen'].map(i=>$(i).valueAsNumber),p=price('SPYM'),v=nav+x,b=A.cash+x-h,dd=100*(p/A.high-1),tier=R.tiers.filter(t=>dd<=t.from_high+1e-7).at(-1),floor=tier.cash_floor/100,min=Math.max(R.limits.min_trade_add,f*100/R.max_fee_pct),cap=Math.floor((b-f-(v-f)*floor+1e-7)/p),q=0,delta=Math.abs(A.qty.SPYM*p/v-R.active.SPYM/100);
 if(![x,f,h].every(t=>t>=0&&t<=1e6)||h>A.cash+x){$('plan').textContent='请检查金额与冻结资金';return}
 for(let i=Math.ceil(min/p-1e-8);i<=cap&&i*p+f<=x;i++){let d=Math.abs((A.qty.SPYM+i)*p/(v-f)-R.active.SPYM/100);if(d<delta){q=i;delta=d}}
 $('plan').innerHTML='现金下限 '+tier.cash_floor+'%　·　最低加仓 $'+fmt(min)+'　·　现金最多支持 '+Math.max(0,cap)+' 股　·　<b>本次试算 '+q+' 股</b>　·　剩余可用 $'+fmt(b-(q?q*p+f:0))+'<br>'+(cap*p<min?'现金所能买入的整股金额未达费用或金额门槛。':'限已到账预算，优先缩小与目标的偏差。')+' 回撤档 '+tier.mult+' 倍，额外加仓未启用。'
}
for(let i of ['dep','fee','frozen'])$(i).oninput=plan;plan();
$('rules').innerHTML='<p>当前目标 '+JSON.stringify(R.active)+'（%）。远期方案未启用 '+JSON.stringify(R.future_inactive)+'。'+R.rebalancing+R.extra+'</p><p>研究权重（%） '+Object.entries(R.research).map(t=>t.join(' ')).join('、')+'。'+R.gates.join('；')+'。新仓至少 $300，单股上限 10%。</p><p>待补齐逐笔现金流、成交、分红与费用后核算：'+R.tracking.join('、')+'。缺失项目不按 0 处理。</p>';
for(let [i,s] of keys.entries()){
 let r=last(s);$('list').insertAdjacentHTML('beforeend',(i==0?'<h3>我的持仓</h3>':i==Object.keys(A.qty).length?'<h3>观察名单</h3>':'')+'<button data-s="'+s+'"><div><b>'+s+'</b><br><small>'+fmt(r[4])+'</small></div>'+change(s)+'</button>');
 $('matrix').insertAdjacentHTML('beforeend','<tr data-s="'+s+'">'+[s,...[4,8,6,7,10].map(j=>fmt(r[j])),M[s].ratio+'×',fmt(r[9]),fmt(M[s].ma||null),M[s].short||'—'].map(t=>'<td>'+t+'</td>').join('')+'</tr>')
}
function signals(s){
 const d=D.options?.[s],info=$('opt'),v=D.vix,b=D.breadth,a=D.survey;
 info.textContent=d?s+'　IV30 '+d.iv+'%　IV Rank '+d.rank+'/100　成交量 Put/Call '+d.pc:'暂无当日期权数据';
 if(d){
 const row=document.createElement('div');row.textContent='到期日 / 未平仓合约数 / 持仓 Put/Call　　'+d.oi.map(r=>r.join(' · ')).join('　　');info.append(row);
 const link=document.createElement('a');link.href='https://optioncharts.io/options/'+s;link.textContent='OptionCharts ↗';link.target='_blank';info.append(link);
 info.append('　成交量和持仓口径分列，均不能推算上涨概率。')}
 $('sent').style.whiteSpace='pre-line';
 $('sent').textContent=[a?'AAII '+a.date+' 展望未来六个月\n多 '+a.bull+'%　平 '+a.flat+'%　空 '+a.bear+'%':'调查待核',
 v?'VIX 9日 / 30日 / 3月\n'+v.join('  /  '):'波动率待核',
 b?'美股涨 / 跌　'+b.up+' / '+b.down+'\n52周新高 / 新低　'+b.high+' / '+b.low:'市场宽度待核'].join('\n');
 if(a){let bar=document.createElement('div');bar.className='bar';[a.bull,a.flat,a.bear].forEach((p,i)=>{let e=document.createElement('i');e.style.width=Number(p)+'%';e.style.background=['#008671','#a7bac7','#ce5746'][i];bar.append(e)});$('sent').append(bar)}
 $('sec').textContent='SEC 披露索引 · 申报日与交易日分开核对。';
 for(let f of D.filings||[]){if(f.symbol&&f.symbol!==s)continue;let el=document.createElement('a');if(!/^https:\/\/www\.sec\.gov\/Archives\//.test(f.url))continue;el.href=f.url;el.target='_blank';el.textContent='　'+f.title+' ↗';$('sec').append(el)}
}
function choose(s){
 signals(s);
 sym=s;anchor=null;let x=M[s],r=last(s),p=r[4],stock=!(s in R.active),url='https://stockanalysis.com/'+(stock?'stocks':'etf')+'/'+s.toLowerCase()+'/',trend=x.ma&&p>x.ma&&r[9]>x.ma;
 document.querySelectorAll('button[data-s]').forEach(b=>b.classList.toggle('on',b.dataset.s==s));
 $('title').innerHTML='<strong>'+s+'　$'+fmt(p)+'</strong>'+change(s)+'<a target=_blank href="'+url+'history/">行情 ↗</a>';
 $('stats').innerHTML='<b style="color:#2566b4">BOLL　'+[8,6,7].map(j=>fmt(r[j])).join(' / ')+'</b>　<span style="color:#985609">MA50 '+fmt(r[9])+'</span>　RSI '+fmt(r[10])+'　ATR '+fmt(r[13]);
 $('note').innerHTML='<b>'+(p>r[7]?'突破上轨':p<r[8]?'跌破下轨':p>r[6]?'处在布林带上半区':'处在布林带下半区')+' · '+(r[11]>r[12]?'MACD 快线在上':'MACD 快线在下')+'</b><p>'+(p>r[7]?'观察能否守住上轨 $'+fmt(r[7])+'，防范冲高回落。':p>r[6]?'观察回踩中轨 $'+fmt(r[6])+' 时能否企稳。':'先看能否收复中轨 $'+fmt(r[6])+'，下轨 $'+fmt(r[8])+' 仅为波动参考。')+'成交量为前 20 日均量的 '+x.ratio+' 倍。'+(s=='SPYM'?'价格未计股息。':'')+'</p>';
 $('gate').innerHTML=stock?'<b>趋势关 '+(!x.ma?'待核':trend?'通过':'未过')+'　·　仅观察</b><br>MA200　'+fmt(x.ma||null)+'<br>每股 2.5 ATR　$'+fmt(2.5*r[13])+' / 预算 $'+fmt(nav*.02)+'<br><small>估值待核。单股金额上限 $'+fmt(nav*R.limits.single_satellite_max/100)+'，新仓至少 $'+R.limits.min_trade_new+'。</small>':'<b>持仓 '+A.qty[s]+' 股</b><br>实际 '+fmt(A.qty[s]*p/nav*100)+'%　目标 '+R.active[s]+'%<br><small>宽基按配置管理，不用个股趋势关决定卖出。</small>';
 $('short').innerHTML=stock&&x.short?'<strong>'+x.short+'</strong>　占流通股<br>回补天数 '+x.days+' 天　<a target=_blank href="'+url+'statistics/">来源 ↗</a><div class=dim>空头股数 '+x.now+'，上月 '+x.prev+'。统计页未注明结算日，不能当作当日交易方向。</div>':'<p class=dim>本期未核实该标的 空头比例。下方调查只代表市场情绪。</p>';
 tool('look')
}
document.querySelectorAll('[data-s]').forEach(b=>b.onclick=()=>{choose(b.dataset.s);if(b.tagName=='TR')$('title').scrollIntoView({block:'center'})});
function draw(mouse){
 let w=cv.clientWidth,h=cv.clientHeight,dpr=devicePixelRatio||1;cv.width=w*dpr;cv.height=h*dpr;ctx.scale(dpr,dpr);
 let a=M[sym].a.slice(-Number($('period').value)),n=a.length,L=6,W=w-69,dx=W/n,X=i=>L+dx*(i+.5),top=23,H=h-238,bot=top+H,prior=M[sym].a.slice(-21,-1),high=Math.max(...prior.map(r=>r[2])),low=Math.min(...prior.map(r=>r[3])),vals=a.flatMap(r=>[r[2],r[3],...($('boll').checked?[r[7],r[8]]:[]),...($('ma').checked?[r[9]]:[])]).filter(v=>v!=null);
 if($('range').checked)vals.push(high,low);
 let lo=Math.min(...vals),hi=Math.max(...vals),pad=(hi-lo)*.08;lo-=pad;hi+=pad;
 let Y=v=>top+H*(hi-v)/(hi-lo),P=y=>hi-(y-top)*(hi-lo)/H,idx=x=>Math.min(n-1,Math.max(0,Math.floor((x-L)/dx)));
 geom={idx,P,a,bot,top};const teal='#008878',red='#d35b4a',blue='#4581ce',gray='#63788a',gold='#cc8621',grid='#e5edf3';
 function line(x,y,u,v,c,width=1,dash=[]){ctx.beginPath();ctx.strokeStyle=c;ctx.lineWidth=width;ctx.setLineDash(dash);ctx.moveTo(x,y);ctx.lineTo(u,v);ctx.stroke();ctx.setLineDash([])}
 function label(x,y,t,c=gray){ctx.fillStyle=c;ctx.font='11px Segoe UI, Microsoft YaHei';ctx.fillText(t,x,y)}
 function curve(j,fn,c){a.forEach((r,i)=>{if(i&&r[j]!=null&&a[i-1][j]!=null)line(X(i-1),fn(a[i-1][j]),X(i),fn(r[j]),c,1.5)})}
 for(let i=0;i<=4;i++){let p=lo+i*(hi-lo)/4;line(L,Y(p),L+W,Y(p),grid);label(L+W+6,Y(p)+4,fmt(p))}
 if($('boll').checked){let b=a.map((r,i)=>[i,r]).filter(t=>t[1][7]!=null);ctx.fillStyle='#387bde13';ctx.beginPath();for(let [i,r] of b)ctx.lineTo(X(i),Y(r[7]));for(let [i,r] of b.reverse())ctx.lineTo(X(i),Y(r[8]));ctx.fill();curve(7,Y,blue);curve(8,Y,blue);curve(6,Y,'#2656a0')}
 if($('ma').checked)curve(9,Y,gold);
 if($('range').checked)for(let v of [high,low]){line(L,Y(v),L+W,Y(v),gray,1,[4,4]);label(L+3,Y(v)-4,fmt(v),'#42596d')}
 let vol=Math.max(...a.map(r=>r[5])),vb=bot+73,mb=vb+68,isRSI=$('sub').value=='RSI',mx=Math.max(...a.flatMap(r=>[Math.abs(r[11]),Math.abs(r[12]),Math.abs(r[11]-r[12])])),Z=v=>mb-(isRSI?(v-50)*.76:v*31/mx);
 label(L,bot+18,'成交量  /  百万股');label(L,vb+17,isRSI?'RSI 14   ·   30 / 70':'MACD 12,26,9   ·   蓝 DIF   橙 DEA');line(L,vb,W+L,vb,grid);
 for(let v of isRSI?[30,70]:[0]){line(L,Z(v),W+L,Z(v),gray,.6,[4,3]);label(W+L+6,Z(v)+4,v)}
 a.forEach((r,i)=>{let x=X(i),c=r[4]>=r[1]?teal:red,bw=Math.max(2,dx*.57);line(x,Y(r[2]),x,Y(r[3]),c,1.2);ctx.fillStyle=c;ctx.fillRect(x-bw/2,Math.min(Y(r[1]),Y(r[4])),bw,Math.max(1,Math.abs(Y(r[4])-Y(r[1]))));ctx.globalAlpha=.58;ctx.fillRect(x-bw/2,vb,bw,-48*r[5]/vol);if(!isRSI){ctx.fillStyle=r[11]>r[12]?teal:red;ctx.fillRect(x-bw/2,mb,bw,Z(r[11]-r[12])-mb)}ctx.globalAlpha=1;if(i%Math.ceil(n/(w<500?4:7))==0)label(x-5,h-8,r[0].slice(5))});
 if(isRSI)curve(10,Z,'#7651b5');else{curve(11,Z,blue);curve(12,Z,gold)}
 const I=t=>M[sym].a.findIndex(r=>r[0]===t)-(50-n);
 ctx.save();ctx.beginPath();ctx.rect(L,top,W,H);ctx.clip();
 for(let [date,v,end,val] of lines[sym]||[]){if(!end){line(L,Y(v),W+L,Y(v),'#9e48be',1.8);label(W-40,Y(v)-4,fmt(v),'#9e48be')}else if(M[sym].a.some(r=>r[0]==date)&&M[sym].a.some(r=>r[0]==end))line(X(I(date)),Y(v),X(I(end)),Y(val),'#9e48be',2.3)}
 if(anchor)line(X(I(anchor[0])),Y(anchor[1]),mouse?mouse.x:X(I(anchor[0]))+3,mouse?mouse.y:Y(anchor[1]),'#9e48be',2,[3,3]);ctx.restore();
 let j=mouse?idx(mouse.x):n-1,r=a[j];if(mouse){line(X(j),top,X(j),h-21,gray,1,[3,3]);if(mouse.y>=top&&mouse.y<=bot){line(L,mouse.y,W+L,mouse.y,gray,1,[3,3]);ctx.fillStyle='#143452';ctx.fillRect(W+L,mouse.y-10,65,20);label(W+L+4,mouse.y+4,fmt(P(mouse.y)),'white')}}
 $('quote').textContent=r[0]+'　开 '+fmt(r[1])+'　高 '+fmt(r[2])+'　低 '+fmt(r[3])+'　收 '+fmt(r[4])+'　量 '+fmt(r[5]/1e6)+'M　RSI '+fmt(r[10])+'　DIF '+fmt(r[11])+'　DEA '+fmt(r[12])
}
function tool(k){mode=k;anchor=null;for(let b of ['look','trend','level'])$(b).classList.toggle('on',k==b);$('hint').textContent=k=='look'?'移动查看历史数据':k=='trend'?'依次点选两个端点':'点选价格位置';draw()}
for(let k of ['look','trend','level'])$(k).onclick=()=>tool(k);
function persist(){try{localStorage.setItem(storage,JSON.stringify(lines))}catch{$('hint').textContent='浏览器未允许保存，请导出画线'}draw()}
cv.onpointermove=e=>draw({x:e.offsetX,y:e.offsetY});cv.onpointerleave=()=>draw();
cv.onclick=e=>{if(mode=='look'||e.offsetY<geom.top||e.offsetY>geom.bot)return;let pt=[geom.a[geom.idx(e.offsetX)][0],geom.P(e.offsetY)];lines[sym]??=[];if(mode=='level')lines[sym].push(pt);else if(!anchor){anchor=pt;$('hint').textContent='请选择第二点';draw();return}else lines[sym].push([...anchor,...pt]);tool('look');persist()};
$('undo').onclick=()=>{if(!anchor)lines[sym]?.pop();tool('look');persist()};$('clear').onclick=()=>{if(confirm('清空 '+sym+' 的画线？')){lines[sym]=[];tool('look');persist()}};
$('save').onclick=()=>{let a=document.createElement('a');a.href=URL.createObjectURL(new Blob([JSON.stringify(lines)],{type:'application/json'}));a.download='chart-lines.json';a.click();setTimeout(()=>URL.revokeObjectURL(a.href),1000)};
$('restore').onclick=()=>$('file').click();$('file').onchange=async e=>{try{let data=JSON.parse(await e.target.files[0].text());if(!data||Array.isArray(data)||typeof data!='object'||!Object.entries(data).every(([k,v])=>keys.includes(k)&&Array.isArray(v)&&v.every(t=>Array.isArray(t)&&[2,4].includes(t.length)&&t.every((u,i)=>i%2?Number.isFinite(u):/^\d{4}-\d\d-\d\d$/.test(u)))))throw Error();if(confirm('用导入文件替换当前画线？')){lines=data;tool('look');persist()}}catch{alert('文件格式不正确')}e.target.value=''};
for(let k of ['period','sub','boll','ma','range'])$(k).onchange=()=>tool('look');window.onresize=()=>draw();choose(sym);
</script></html>


/* Настраиваемая Главная */
const homeView = $('#personalHome');
const homeModes = $('#homeModes');
const homeTiles = $('#homeTiles');
const homeSource = $('#homeWidgetSource');
const homeStatus = $('#homeDashboardStatus');
const homeSourceCards = {
  latest: $('#latestVisitWidget'),
  events: $('#visitEvents')
};
const homeGlyphs = {
  metric: '<path d="M3 12h5l2-5 4 10 2-5h5"/>',
  clock: '<circle cx="12" cy="12" r="8"/><path d="M12 7v5l3 2"/>',
  arrow: '<path d="m9 6 6 6-6 6"/>',
  expand: '<path d="M14 4h6v6m-8 2 8-8M10 20H4v-6m8-2-8 8"/>',
  collapse: '<path d="M20 4l-7 7m0-5v5h5M4 20l7-7m-5 0h5v5"/>',
  grip: '<circle cx="9" cy="5" r="1"/><circle cx="15" cy="5" r="1"/><circle cx="9" cy="12" r="1"/><circle cx="15" cy="12" r="1"/><circle cx="9" cy="19" r="1"/><circle cx="15" cy="19" r="1"/>'
};
const homeSpecialWidgets = [
  {key:'latest', name:'Последняя сдача', description:'Результаты и сравнение', icon:homeGlyphs.clock},
  {key:'events', name:'События к сдаче', description:'Болезни, препараты и жалобы', icon:launchIcons.event},
  {key:'history', name:'Динамика анализов', description:'Таблица результатов', icon:NAVI.files},
  {key:'diary', name:'Дневник измерений', description:'Сахар, давление и сон', icon:launchIcons.diary}
];
const homeSystemWidgets = G.map(g => ({
  key: 'system:'+g.gi,
  name: g.title,
  description: g.sub,
  icon: ICONS[IKEYS[g.gi]] || homeGlyphs.metric,
  color: supOf(g.gi).c,
  system: g
}));
const homeMetricWidgets = ALL.map(m => ({
  key: 'metric:'+m.gi+','+m.ri,
  name: m.n,
  description: G[m.gi].title,
  icon: homeGlyphs.metric,
  metric: m
}));
const homeWidgetByKey = new Map(
  [...homeSpecialWidgets,...homeSystemWidgets,...homeMetricWidgets].map(w => [w.key,w])
);
const homeExampleWidgets = ['metric:0,1','metric:0,0','system:1','system:0'];
const savedHomeWidgets = store.get('oh-home-widgets',EXAMPLE?homeExampleWidgets:[]);
let homeOrder = [...new Set(Array.isArray(savedHomeWidgets)?savedHomeWidgets:[])].filter(key => homeWidgetByKey.has(key));
let homeMode = store.get('oh-home-mode','classic') === 'personal' ? 'personal' : 'classic';
let homeEditing = false;
let homeGuideMode = null;
let homeExpandedSystem = null;
let homeSystemPreview = store.get('oh-home-system-preview','chart')==='comparison'?'comparison':'chart';
let personalSystemFormats = store.get('oh-home-system-formats',{});
const homeStatusLabel = {ok:'в референсе', high:'выше', low:'ниже', none:'нет референса'};
const homeColors = {ok:'#11804e', high:'#ab5300', low:'#275d9b', none:'#6f647f'};

const homeChartStyles=document.createElement('style');
homeChartStyles.textContent=`
  .more-menu{grid-auto-rows:1fr}
  .more-menu .more-option{margin:0;min-height:62px}
  #blocks .tiles{gap:10px}
  #homeTiles{--home-columns:4;--home-gap:10px;gap:var(--home-gap);position:relative}
  #homeTiles > .home-widget{--home-span:2}
  #homeTiles > :is(.metric-widget,.system-widget:not(.is-expanded)){--home-span:1}
  @media(max-width:720px){
    #homeTiles{--home-columns:2}
    #homeTiles > .visit-widget{--home-span:1}
  }
  #homeTiles.is-packed{height:var(--home-height,0px)}
  #homeTiles.is-packed > .home-widget{
    --home-column-width:calc((100% - (var(--home-columns) - 1)*var(--home-gap))/var(--home-columns));
    position:absolute;
    grid-area:auto;
    inset-block-start:var(--home-top,0px);
    inset-inline-start:calc(var(--home-column,0)*(var(--home-column-width) + var(--home-gap)));
    width:calc(var(--home-span)*var(--home-column-width) + (var(--home-span) - 1)*var(--home-gap));
    height:auto;
  }
  .metric-widget .metric-face{display:flex;flex-direction:column;justify-content:flex-start}
  #homeTiles .metric-face,#homeTiles .visit-widget .visit17{height:auto}
  .widget-trend{display:block;width:100%;height:auto;overflow:visible;margin:3px 0 6px}
  .widget-trend text{font-variant-numeric:tabular-nums}
  #visitHistory svg.widget-trend{width:100%;height:auto;fill:none;stroke:none}
  .home-history-preview .widget-trend{max-height:102px}
  #demoSummary .sec:has(.classic-preview-choice){flex-wrap:wrap;justify-content:space-between;gap:8px}
  #demoSummary .sec:has(.classic-preview-choice) h2{width:auto}
  .classic-preview-choice{max-width:100%;min-height:36px;border:1px solid var(--line);border-radius:9px;padding:4px 7px;background:var(--card);color:var(--ink);font-size:12px;font-weight:700}
  #blocks .tile .tile-f .why{color:var(--ink2)}
  #blocks .tile-h .bic,#blocks .tile-h .bic svg{width:42px;height:42px}
  #homeTiles .system-widget-header>svg{width:42px;height:42px;flex-basis:42px}
  #homeTiles .system-widget-toggle svg{width:24px;height:24px}
  .home-history .home-history-icon{width:40px;height:40px}
  .home-history .home-history-icon svg{width:24px;height:24px}
  .home-dashboard-actions .btn svg{width:20px;height:20px}
  .visit-widget .visit-icon svg{width:20px;height:20px}
  .system-widget-preview:has(.widget-trend){padding-bottom:4px}
  .system-widget-preview-label{display:block;font-size:11px;font-weight:750;color:var(--ink2)}
  .system-widget-comparison{display:grid;grid-template-columns:1fr auto 1fr;align-items:start;gap:6px;padding:10px 0 7px;text-align:center}
  .system-widget-comparison b{display:block;font-size:clamp(13px,3.7vw,20px);font-variant-numeric:tabular-nums}
  .system-widget-comparison small{display:block;color:var(--ink3);font-size:10px}
  .system-widget-comparison > i{color:var(--accent);font-style:normal}
  .home-system-config{--format-column:58px;--include-column:68px}
  .home-system-config .home-system-row,.home-system-columns{display:grid;grid-template-columns:minmax(0,1fr) calc(2*var(--format-column)) var(--include-column);gap:0;align-items:center}
  .home-system-columns{font-size:11px;font-weight:750;color:var(--ink2);padding:4px 5px 5px 11px}
  .home-format-caption{grid-column:2;grid-row:1;text-align:center;color:var(--ink2);padding-block:1px 4px;border-bottom:1px solid var(--line)}
  .home-system-formats,.home-system-columns .format-headings{display:grid;grid-template-columns:repeat(2,var(--format-column));text-align:center}
  .home-system-columns .format-headings{grid-column:2;grid-row:2}
  .home-system-columns .format-headings>span,.home-system-columns .include-heading{display:grid;align-content:center;text-align:center;min-height:29px;padding:2px;line-height:1.12}
  .home-system-columns .format-headings>span{white-space:nowrap}
  .home-system-format+.home-system-format{border-inline-start:1px solid var(--line)}
  .home-system-columns .include-heading{grid-column:3;grid-row:2;border-inline-start:1px solid var(--line)}
  .home-system-config .home-config-row{padding:6px 4px 6px 10px;cursor:default}
  .home-system-name{display:flex;min-width:0;gap:8px;align-items:center;padding-right:4px;overflow-wrap:anywhere}
  .home-system-format,.home-system-include{display:grid;place-items:center;min-height:44px;cursor:pointer}
  .home-system-format input{appearance:none;display:grid;place-items:center;margin:0;border:1px solid #8b8299;border-radius:4px;background:var(--card);color:#fff}
  .home-system-format input:checked{background:var(--accent);border-color:var(--accent)}
  .home-system-format input:checked::after{content:"";width:9px;height:5px;border-left:2px solid;border-bottom:2px solid;transform:rotate(-45deg) translateY(-1px)}
  .home-system-include{border-left:1px solid var(--line)}
  .home-help-button.btn{display:grid;place-items:center;width:40px;min-width:40px;height:40px;padding:0;color:var(--accent)}
  .home-help-button[hidden]{display:none!important}
  @media(max-width:520px){
    .home-system-config{--format-column:51px;--include-column:62px}
  }
  @media(max-width:370px){
    .home-system-config{--format-column:46px;--include-column:56px}
    .home-system-columns{font-size:10px}
    .home-system-name .home-config-icon{width:25px;height:25px}
  }
  #homeTiles [data-home-tile="diary"]{grid-column:span 2}
  .home-diary-face .home-history-icon{background:#e1f2e9;color:#246343}
  .home-diary-content{display:block;margin:12px 0 10px}
  .home-diary-reading{display:grid;grid-template-columns:minmax(85px,.38fr) minmax(0,1fr);align-items:center;gap:10px;padding:9px 0;border-top:1px solid var(--line)}
  .home-diary-meta{display:grid;align-content:start;gap:2px}
  .home-diary-name{font-size:12px;font-weight:800}
  .home-diary-value{font-size:clamp(17px,5vw,26px);font-weight:800;line-height:1.2;font-variant-numeric:tabular-nums}
  .home-diary-meta small,.home-diary-legend{color:var(--ink2);font-size:10px}
  .home-diary-graph{display:block;min-width:0}
  .home-diary-legend{display:flex;flex-wrap:wrap;justify-content:center;gap:2px 14px}
  .home-diary-legend i{display:inline-block;width:7px;height:7px;border-radius:50%;margin-right:5px}
`;
document.head.append(homeChartStyles);
const helpIcon='<circle cx="12" cy="12" r="9"/><path d="M9 9a3 3 0 1 1 4 2.8c-.7.3-1 1-1 1.7M12 17h.01"/>';
const homeHelpButton=`<button class="btn home-help-button" type="button" data-home-help aria-label="Как пользоваться экраном «Мой экран»" title="Как пользоваться экраном «Мой экран»" aria-haspopup="dialog">${svgI(helpIcon,20)}</button>`;
homeView.querySelector('.home-dashboard-actions').insertAdjacentHTML('beforeend',homeHelpButton);
$('#firstHome').insertAdjacentHTML('beforeend',homeHelpButton);

function hasHomeData(){
  return EXAMPLE||Boolean(P.diary?.length)||Object.values(EV).some(entries=>Array.isArray(entries)&&entries.length)||pending.some(upload=>upload.st==='Проверено')||Boolean(ownLabReport.dates.length);
}
let classicUsesSample;
function renderClassicHome(){
  classicUsesSample=sampleLabs();
  renderBlocks();
  if($('#q').value)$('#q').oninput();
  renderClassicSystemPreviews();
  $('#visitHistory').innerHTML=historyCardContent('classic');
}
function refreshHomeData(){
  renderClassicHome();
  renderHome();
}
function syncHomeMode(){
  const shared = document.body.classList.contains('viewmode');
  const hasData=hasHomeData();
  const visibleMode=homeGuideMode||homeMode;
  const personal = !shared && visibleMode === 'personal' && hasData;
  homeModes.hidden = shared;
  homeView.hidden = !personal;
  const ownResults=Boolean(ownLabReport.dates.length);
  $('#firstHome').hidden=EXAMPLE||shared;
  $('.first-analysis').hidden=EXAMPLE||shared||ownResults||personal;
  $('#homeShortcutArea').hidden=EXAMPLE||shared;
  $('#demoSummary').hidden=!shared&&(personal||(!EXAMPLE&&!ownResults));
  $('#demoSummary .visit-print').hidden=!sampleLabs();
  if(classicUsesSample!==sampleLabs())renderClassicHome();
  const settingsCard=$('#v-settings [data-home-config]')?.closest('.panel');
  if(settingsCard)settingsCard.hidden=!hasData;
  $('#firstHome [data-home-help]').hidden=shared||visibleMode!=='personal'||personal;
  homeModes.querySelectorAll('[data-home-mode]').forEach(button=>{
    button.setAttribute('aria-pressed', String(button.dataset.homeMode === visibleMode));
  });
  if(personal)packHomeTiles();
  if (!$('#demoSummary').hidden) requestAnimationFrame(eqHeads);
}
function setHomeMode(mode){
  stopHomePress();
  setHomeEditing(false);
  homeMode = mode;
  store.set('oh-home-mode',homeMode);
  syncHomeMode();
}
function setHomeGuide(active,mode='classic'){
  homeGuideMode=active?mode:null;
  syncHomeMode();
}

function homeNumeric(value){
  return String(value).replace('.',',');
}

function homeScale(m,{showUnit=false}={}){
  const readings=m.prev?[m.prev,m.cur]:[m.cur];
  const anchors=readings.map(p=>p.val).concat([m.lo,m.hi].filter(v=>v!=null));
  const lo=Math.min(...anchors), hi=Math.max(...anchors);
  const span=hi-lo||Math.max(Math.abs(hi)*.1,.1);
  const start=lo-span*.16, end=hi+span*.16;
  const pos=v=>100*(v-start)/(end-start);
  const status=m.lo!=null||m.hi!=null?m.st:'none';
  const marker=(p,isCurrent)=>{
    const cls=isCurrent?'current':'previous';
    const style=`--point:${pos(p.val)}%;--series:${isCurrent?homeColors[status]:'#7855bb'}`;
    const unit=isCurrent&&showUnit?U(m.u):'';
    return `<span class="home-comparison-point ${cls}" style="${style}"></span>
      <span class="home-comparison-reading ${cls}${unit?' with-unit':''}" style="${style}">${esc(homeNumeric(p.raw))}${unit?` <small class="comparison-unit">${esc(unit)}</small>`:''}</span>`;
  };
  const limits=[m.lo,m.hi].filter(v=>v!=null).map(v=>`<span class="home-comparison-limit" style="--point:${pos(v)}%">${esc(homeNumeric(fmtNum(v)))}</span>`).join('');
  const zone=limits?`<span class="home-comparison-reference" style="--lo:${m.lo==null?0:pos(m.lo)}%;--hi:${m.hi==null?100:pos(m.hi)}%"></span>`:'';
  const hasCloseMarkers=m.prev&&Math.abs(pos(m.prev.val)-pos(m.cur.val))<12;
  const desc=readings.map(p=>(p===m.cur?'Сейчас ':'Было ')+homeNumeric(p.raw)+' · '+p.d).join('. ');
  return `<span class="home-comparison" role="img" aria-label="${esc(desc)}. Референс лаборатории ${esc(refText(m))}">
      <span class="home-comparison-plot${hasCloseMarkers?' close-points':''}" aria-hidden="true">
        <span class="home-comparison-track">${zone}</span>${m.prev?marker(m.prev,false):''}${marker(m.cur,true)}${limits}
        </span>
    </span>`;
}
function widgetTrendPlot(series,dates,{id,title,width,height,metric}){
  const values=series.flatMap(items=>items.map(p=>p.val));
  let lo=Math.min(...values),hi=Math.max(...values);
  const span=Math.max(hi-lo,Math.abs(hi)*.035,.01);
  const limits=[metric?.lo,metric?.hi].filter(v=>v!=null);
  for(const v of limits){
    if(v>=lo-span*.7&&v<=hi+span*.7){lo=Math.min(lo,v);hi=Math.max(hi,v)}
  }
  lo-=span*.12;
  hi+=span*.12;
  const left=limits.length?28:17,right=width-18,baseline=height-18;
  const x=i=>left+i*(right-left)/(dates.length-1);
  const y=v=>baseline-2-(v-lo)/(hi-lo)*(baseline-22);
  const reference=limits.filter(v=>v>=lo&&v<=hi).map(v=>`<line x1="${left-2}" x2="${right+2}" y1="${y(v)}" y2="${y(v)}" stroke="#c7bfd7" stroke-dasharray="3 3"/><text x="${left-5}" y="${y(v)+3}" text-anchor="end" fill="var(--ink3)" font-size="9">${esc(homeNumeric(fmtNum(v)))}</text>`).join('');
  const curves=series.map((points,s)=>{
    const color=p=>limits.length?homeColors[p.st || stOf(metric,p.val,p.raw)]:(p.color||homeColors.none);
    const slopes=points.slice(1).map((p,i)=>p.val-points[i].val);
    const tangents=[slopes[0],...slopes.slice(1).map((b,i)=>{const a=slopes[i];return a*b>0?2*a*b/(a+b):0}),slopes.at(-1)];
    let paths='';
    for(let i=1;i<points.length;i++){
      const a=points[i-1],b=points[i],ya=y(a.val),yb=y(b.val),dx=(x(i)-x(i-1))/3;
      const stops=[0,...limits.map(v=>(v-a.val)/(b.val-a.val)).filter(r=>r>0&&r<1).sort((a,b)=>a-b),1];
      const sections=stops.slice(1).map((end,j)=>({start:stops[j],end,color:color({val:a.val+(b.val-a.val)*(stops[j]+end)/2,color:a.color})}));
      let stroke=sections[0].color;
      if(sections.length>1){
        const gradientId=`widget-trend-${id}-${s}-${i}`;
        const markers=sections.map(({start,end,color})=>`<stop offset="${start}" stop-color="${color}"/><stop offset="${end}" stop-color="${color}"/>`).join('');
        paths+=`<defs><linearGradient id="${gradientId}" gradientUnits="userSpaceOnUse" x1="0" x2="0" y1="${ya}" y2="${yb}">${markers}</linearGradient></defs>`;
        stroke=`url(#${gradientId})`;
      }
      paths+=`<path d="M${x(i-1)} ${ya} C${x(i-1)+dx} ${ya+tangents[i-1]*(y(1)-y(0))/3} ${x(i)-dx} ${yb-tangents[i]*(y(1)-y(0))/3} ${x(i)} ${yb}" fill="none" stroke="${stroke}" stroke-width="1.75" stroke-linecap="round"/>`;
    }
    return paths+points.map((p,i)=>{
      const col=color(p),cx=x(i),cy=y(p.val);
      return `<circle cx="${cx}" cy="${cy}" r="2.9" fill="${i===points.length-1?col:'var(--card)'}" stroke="${col}" stroke-width="1.4"><title>${esc(p.d)} · ${esc(homeNumeric(p.raw))}</title></circle><text x="${cx}" y="${cy-7}" text-anchor="middle" font-size="11" font-weight="750" fill="${col}" paint-order="stroke" stroke="var(--card)" stroke-width="2.5">${esc(homeNumeric(p.raw))}</text>`;
    }).join('');
  }).join('');
  const datesSVG=dates.map((d,i)=>`<text x="${x(i)}" y="${height-4}" text-anchor="middle" fill="var(--ink3)" font-size="9.5">${esc(d)}</text>`).join('');
  return `<svg class="widget-trend" viewBox="0 0 ${width} ${height}" role="img" aria-label="${esc(title)}"><line x1="${left-2}" x2="${right+2}" y1="${baseline}" y2="${baseline}" stroke="var(--line)"/>${reference}${curves}${datesSVG}</svg>`;
}
function homeChart(m,{compact=false,context='personal'}={}){
  const series=compact?m.pts.slice(-3):m.pts;
  if(series.length<2)return '';
  const dates=series.map((p,i)=>compact||series.some((q,j)=>i!==j&&q.d.slice(3)===p.d.slice(3))?p.d.slice(0,5):p.d.slice(3));
  return widgetTrendPlot([series],dates,{metric:m,id:`${context}-${compact?'compact':'full'}-${m.gi}-${m.ri}`,title:`${m.n} по датам сдач. ${series.map(p=>p.d+': '+homeNumeric(p.raw)).join(', ')}`,width:compact?170:385,height:compact?69:113});
}
function homeMetricFace(widget){
  const base=widget.metric;
  const rows=summaryGroups()[base.gi].rows;
  const m=EXAMPLE?base:rows.find(metric=>metric.ri===base.ri)||rows.find(metric=>metric.catalogIndex===base.ri)||base;
  const hasReading=Boolean(m.cur&&(EXAMPLE||m!==base));
  const status=hasReading&&(m.lo!=null||m.hi!=null)?m.st:'none';
  return `<button type="button" class="metric-face" ${hasReading?`data-home-detail="${m.gi},${m.ri}" aria-haspopup="dialog"`:'data-home-upload aria-haspopup="dialog"'}>
    <h3 class="home-widget-title">${esc(m.gi===0&&m.ri===0?'HbA1c':m.n)}</h3>
    ${hasReading?`<span class="metric-status ${status}">${homeStatusLabel[status]}</span>
      <span class="metric-number" style="color:${homeColors[status]}">${esc(homeNumeric(m.cur.raw))}<small>${esc(U(m.u))}</small></span>
      ${homeScale(m)}`:'<span class="home-widget-summary">Нет результатов</span>'}
    </button>`;
}
function homeSystemFace(widget){
  const {system,color,key} = widget;
  const g=summaryGroups()[system.gi];
  const latestRows=g.rows.filter(m=>m.cur);
  const chartMetric = systemHighlight(latestRows);
  const latestDate=latestRows.length?(EXAMPLE?DATES:ownLabReport.dates)[Math.max(...latestRows.map(m=>m.cur.i))]:'';
  const abnormal=latestRows.filter(m=>m.st==='high'||m.st==='low').length;
  const preview=chartMetric?systemPreviewPlot(chartMetric):'';
  const title = `<button type="button" class="system-widget-hit" ${latestRows.length?`data-home-detail="${g.gi}"`:'data-home-upload'} aria-haspopup="dialog">
    <span class="system-widget-header${color==='#C98410'?' warm':''}">${widget.icon}
      <span><span class="home-widget-title">${esc(g.title)}</span><small class="system-widget-subtitle">${esc(g.sub)}</small></span>
    </span>
    ${preview}
    <span class="system-widget-brief">${latestRows.length?`<span>${latestRows.length} показ. · ${latestDate}</span>
        <b class="${abnormal?'abnormal':''}">${abnormal?abnormal+' вне референса':latestRows.some(m=>m.st==='none')?'Есть результаты':'В пределах референса'}</b>`:'Нет результатов'}</span>
  </button>`;
  if(!chartMetric) return title;
  const expanded=homeExpandedSystem===key;
  const toggleLabel=systemToggleLabel(widget,expanded);
  const previewRows=latestRows.slice(0,3);
  const currentColors=[...new Set(previewRows.map(m=>homeColors[m.lo!=null||m.hi!=null?m.st:'none']))];
  const samples = previewRows.map(m=>{
    const status=m.lo!=null||m.hi!=null?m.st:'none';
    return `<button type="button" class="system-metric" data-home-detail="${m.gi},${m.ri}" aria-haspopup="dialog">
      <span class="system-metric-name">${esc(m.n)} <small class="metric-status ${status}">${homeStatusLabel[status]}</small></span>
      <span class="home-range">${homeScale(m,{showUnit:true})}</span>
    </button>`;
  }).join('');
  return title+`<button class="system-widget-toggle" type="button" data-home-expand="${key}" aria-controls="homeSystem${g.gi}" aria-expanded="${expanded}" aria-label="${esc(toggleLabel)}" title="${esc(toggleLabel)}">
      ${svgI(expanded?homeGlyphs.collapse:homeGlyphs.expand,19)}
    </button>
    <div class="system-widget-body" id="homeSystem${g.gi}" ${expanded?'':'hidden'}>
      <div class="system-widget-content">
      ${chartMetric.pts.length>1?`<div class="home-chart-title"><b>Динамика · ${esc(chartMetric.n)}</b><small>${esc(U(chartMetric.u))}</small></div>${homeChart(chartMetric)}`:''}
      ${samples.length?`<div class="home-comparison-legend" role="group" aria-label="Условные обозначения шкал">
        <span style="--series:#7855bb"><i aria-hidden="true"></i>Было</span>
        <span class="current">${currentColors.map(color=>`<i style="--series:${color}" aria-hidden="true"></i>`).join('')}Сейчас</span>
      </div>`:''}
      ${samples}</div>
      <button class="system-widget-footer" type="button" data-home-detail="${g.gi}" aria-haspopup="dialog">Все показатели системы →</button>
    </div>`;
}
function systemToggleLabel(widget,expanded){
  return (expanded?'Свернуть: ':'Развернуть: ')+widget.name;
}
function toggleHomeSystem(key){
  homeExpandedSystem=homeExpandedSystem===key?null:key;
  homeTiles.querySelectorAll('[data-home-expand]').forEach(button=>{
    const tile=button.closest('.system-widget');
    const expanded=button.dataset.homeExpand===homeExpandedSystem;
    const label=systemToggleLabel(homeWidgetByKey.get(button.dataset.homeExpand),expanded);
    tile.classList.toggle('is-expanded',expanded);
    tile.querySelector('.system-widget-body').hidden=!expanded;
    button.setAttribute('aria-expanded',String(expanded));
    button.setAttribute('aria-label',label);
    button.title=label;
    button.innerHTML=svgI(expanded?homeGlyphs.collapse:homeGlyphs.expand,19);
  });
}

function systemHighlight(rows){
  return rows.find(m=>m.pts.length>1)||rows[0];
}
function systemPreviewPlot(m,context='personal'){
  const label=m.gi===0&&m.ri===0?'HbA1c':m.n;
  const format=context==='classic'?homeSystemPreview:personalSystemFormats?.[m.gi];
  const readings=m.pts.slice(-2);
  const showChart=format!=='comparison'&&m.pts.length>=(context==='classic'?3:2);
  const comparison=readings.map((p,i)=>`<span><b style="color:${i===readings.length-1?homeColors[m.lo!=null||m.hi!=null?p.st:'none']:'var(--ink2)'}">${esc(homeNumeric(p.raw))}</b><small>${esc(p.d.slice(0,5))}</small></span>`).join('<i aria-hidden="true">→</i>');
  return `<span class="system-widget-preview">
    <span class="system-widget-preview-label">${esc(label)}${U(m.u)?` · ${esc(U(m.u))}`:''}</span>
    ${showChart?homeChart(m,{compact:true,context}):`<span class="system-widget-comparison">${comparison}</span>`}
  </span>`;
}
function renderClassicSystemPreviews(){
  for(const button of document.querySelectorAll('#blocks [data-sys]')){
    button.querySelector('.system-widget-preview')?.remove();
    const metric=systemHighlight(summaryGroups()[Number(button.dataset.sys)].rows.filter(m=>m.cur));
    if(metric)button.querySelector('.tile-f').insertAdjacentHTML('beforebegin',systemPreviewPlot(metric,'classic'));
  }
}
const classicPreviewChoices=document.createElement('select');
classicPreviewChoices.className='classic-preview-choice';
classicPreviewChoices.setAttribute('aria-label','Вид карточек систем');
classicPreviewChoices.innerHTML='<option value="chart">График</option><option value="comparison">Две последние сдачи</option>';
classicPreviewChoices.value=homeSystemPreview;
$('#demoSummary .sec').append(classicPreviewChoices);
function setSystemPreview(value){
  homeSystemPreview=value;
  store.set('oh-home-system-preview',value);
  classicPreviewChoices.value=value;
  renderClassicSystemPreviews();
}
classicPreviewChoices.addEventListener('change',()=>{
  setSystemPreview(classicPreviewChoices.value);
});
function historyCardContent(context){
  const sample=sampleLabs();
  const dates=sample?DATES:ownLabReport.dates;
  const metrics=sample?[G[0].rows[1],G[1].rows[0]]:ownLabReport.groups.flatMap(g=>g.rows)
    .sort((a,b)=>b.cur.i-a.cur.i||b.pts.length-a.pts.length).slice(0,2);
  const previews=metrics.filter(m=>m?.cur).map(m=>`
    <span class="home-history-preview"><b>${esc(m.n)}${U(m.u)?` · <small class="history-unit">${esc(U(m.u))}</small>`:''}</b>
      ${homeChart(m,{compact:true,context:`${context}-history`})||`<strong style="color:${homeColors[m.st]}">${esc(homeNumeric(m.cur.raw))}</strong>`}</span>`).join('');
  const count=new Intl.NumberFormat('ru').format(dates.length);
  const form={one:'сдача',few:'сдачи',many:'сдач',other:'сдачи'};
  const countLabel=count+' '+form[new Intl.PluralRules('ru').select(dates.length)];
  const caption=dates.length>1?dates[0]+' – '+dates.at(-1):dates[0]||'';
  return `<span class="home-history-top">
      <span class="home-history-icon">${svgI(NAVI.files,24)}</span>
      <span><span class="home-history-title">Динамика анализов</span><span class="home-history-caption">${caption?countLabel+' · '+caption:'Пока нет сдач'}</span></span>
    </span>
    ${previews?`<span class="home-history-previews">${previews}</span>`:''}
    <span class="home-history-action">Открыть таблицу ${svgI(homeGlyphs.arrow,14)}</span>`;
}
function homeDiaryCard(widget){
  return `<button type="button" class="home-history home-diary-face" data-diary aria-haspopup="dialog">
    <span class="home-history-top"><span class="home-history-icon">${svgI(widget.icon,24)}</span>
      <span class="home-history-title">${esc(widget.name)}</span>
    </span>
    <span class="home-diary-content">${homeDiaryRows()}</span>
    <span class="home-history-action">Открыть дневник ${svgI(homeGlyphs.arrow,14)}</span>
  </button>`;
}
function homeDiaryRows(){
  const records=Array.isArray(P.diary)?P.diary:[];
  const diaryColors=['#7050bc','#117d75'];
  const rows=Object.entries(diaryKinds).map(([kind,definition])=>{
    const fieldCount=definition.fields.length;
    const readingTime=r=>r.day+(r.time||'');
    const timeline=records.filter(r=>r.kind===kind&&r.day&&Array.isArray(r.values)&&r.values.length>=fieldCount&&r.values.slice(0,fieldCount).every(v=>v!=null&&String(v).trim()&&Number.isFinite(Number(v))))
      .sort((a,b)=>readingTime(a).localeCompare(readingTime(b))).slice(-5);
    const latest=timeline.at(-1);
    if(!latest)return '';
    const dateLabel=r=>dfmt(r.day)+(r.time?' · '+r.time:'');
    const value=latest.values.slice(0,fieldCount).map(homeNumeric).join('/');
    const unit={glucose:'ммоль/л',pressure:'мм рт. ст.',sleep:'ч'}[kind];
    const series=definition.fields.map((_,i)=>timeline.map(r=>({d:dateLabel(r),raw:r.values[i],val:Number(r.values[i]),color:diaryColors[i]})));
    const dates=timeline.map((r,i)=>r.time&&timeline.some((q,j)=>i!==j&&q.day===r.day)?r.time:dfmt(r.day).slice(0,5));
    const graph=timeline.length<2?'':widgetTrendPlot(series,dates,{id:`diary-${kind}`,title:`${definition.name}, ${unit}. ${timeline.map(r=>dateLabel(r)+': '+r.values.slice(0,fieldCount).map(homeNumeric).join('/')).join('; ')}`,width:250,height:kind==='pressure'?104:83});
    const legend=graph&&kind==='pressure'?`<span class="home-diary-legend"><span><i style="background:${diaryColors[0]}"></i>Верхнее</span><span><i style="background:${diaryColors[1]}"></i>Нижнее</span></span>`:'';
    return `<span class="home-diary-reading"><span class="home-diary-meta"><b class="home-diary-name">${esc(definition.name)}</b><span class="home-diary-value"${kind==='glucose'?` style="color:${diaryColors[0]}"`:''}>${esc(value)}</span><small>${unit}</small><small>${esc(dateLabel(latest))}</small></span>${graph?`<span class="home-diary-graph">${graph}${legend}</span>`:''}</span>`;
  }).join('');
  return rows||'<span class="home-history-caption">Пока нет записей. Можно добавить сахар, давление или сон.</span>';
}
let shownDiaryCount=P.diary?.length||0;
new MutationObserver(()=>{
  if(!EXAMPLE)syncHomeMode();
  const count=P.diary?.length||0;
  if(count===shownDiaryCount)return;
  shownDiaryCount=count;
  const body=homeTiles.querySelector('.home-diary-content');
  if(body)body.innerHTML=homeDiaryRows();
}).observe($('#mB'),{childList:true});
function homeWidgetFace(widget){
  if (widget.key==='diary') return homeDiaryCard(widget);
  if (widget.metric) return homeMetricFace(widget);
  if (widget.system) return homeSystemFace(widget);
  if (homeSourceCards[widget.key] && EXAMPLE) return '';
  if (widget.key==='history'&&(EXAMPLE||ownLabReport.dates.length)) return `<button type="button" class="home-history" data-home-history aria-haspopup="dialog">${historyCardContent('personal')}</button>`;
  return `<div class="home-widget-summary"><h3 class="home-widget-title">${esc(widget.name)}</h3>
    <p>Появится после добавления анализов.</p></div>`;
}
function packHomeTiles(){
  if(!homeTiles.clientWidth)return;
  homeTiles.classList.add('is-packed');
  const style=getComputedStyle(homeTiles);
  const gap=parseFloat(style.getPropertyValue('--home-gap'));
  const columns=Array.from({length:Number(style.getPropertyValue('--home-columns'))},()=>[]);
  const tiles=Array.from(homeTiles.children,tile=>({tile,height:tile.getBoundingClientRect().height,span:Number(getComputedStyle(tile).getPropertyValue('--home-span'))}));
  let contentHeight=0;
  for(const {tile,height,span} of tiles){
    let top=Infinity,left=0;
    for(let col=0;col+span<=columns.length;col++){
      const occupied=columns.slice(col,col+span).flat().sort((a,b)=>a.top-b.top);
      let candidate=0;
      for(const slot of occupied){
        if(candidate+height+gap<=slot.top)break;
        candidate=Math.max(candidate,slot.bottom);
      }
      if(candidate<top){top=candidate;left=col}
    }
    const slot={top,bottom:top+height+gap};
    for(const col of columns.slice(left,left+span))col.push(slot);
    tile.style.setProperty('--home-top',top+'px');
    tile.style.setProperty('--home-column',left);
    contentHeight=Math.max(contentHeight,top+height);
  }
  homeTiles.style.setProperty('--home-height',contentHeight+'px');
}
let homePackingFrame=0;
const homePackingObserver=new ResizeObserver(()=>{
  if(homePackingFrame)return;
  homePackingFrame=requestAnimationFrame(()=>{
    homePackingFrame=0;
    packHomeTiles();
  });
});
function renderHomeWidgets(){
  if(!homeOrder.includes(homeExpandedSystem))homeExpandedSystem=null;
  homeSource.append(...Object.values(homeSourceCards));
  homeTiles.innerHTML=homeOrder.map(key=>{
    const widget=homeWidgetByKey.get(key);
    const variant=widget.metric?' metric-widget':widget.system?' system-widget':homeSourceCards[key]?' visit-widget':'';
    return `<article class="home-widget${variant}${key===homeExpandedSystem?' is-expanded':''}" data-home-tile="${key}" aria-label="${esc(widget.name)}" ${widget.color?`style="--widget-color:${widget.color}"`:''}>
      <div class="home-drag-tools">
        <span class="home-move-grip">${svgI(homeGlyphs.grip,15)}Перетащить</span>
        <button class="btn" type="button" data-home-shift="-1" aria-label="Поднять: ${esc(widget.name)}">↑</button>
        <button class="btn" type="button" data-home-shift="1" aria-label="Опустить: ${esc(widget.name)}">↓</button>
      </div>${homeWidgetFace(widget)}</article>`;
  }).join('');
  if (!homeOrder.length) {
    homeTiles.insertAdjacentHTML('beforebegin','<div class="home-widget-placeholder" id="homeWidgetsEmpty"><h3 class="home-widget-title">Добавьте виджеты</h3><p>Выберите показатели и системы, которые хотите видеть на Главной.</p><button type="button" class="btn pri" data-home-config>Выбрать виджеты</button></div>');
  }
  if (EXAMPLE) for (const [key,card] of Object.entries(homeSourceCards)){
    homeTiles.querySelector(`[data-home-tile="${key}"]`)?.append(card);
  }
  $('#homeOrder').hidden=!homeOrder.length;
  refreshHomeMoves();
  homePackingObserver.disconnect();
  homePackingObserver.observe(homeTiles);
  for(const tile of homeTiles.children)homePackingObserver.observe(tile);
}
function refreshHomeMoves(){
  const cards = Array.from(homeTiles.children);
  cards.forEach((card,i)=>{
    card.querySelector('[data-home-shift="-1"]').disabled = i===0;
    card.querySelector('[data-home-shift="1"]').disabled = i===cards.length-1;
  });
}
function renderHome(){
  $('#homeWidgetsEmpty')?.remove();
  renderHomeWidgets();
  syncHomeMode();
}

function configRow(widget,checked){
  return `<label class="home-config-row">
    <span class="home-config-icon">${svgI(widget.icon,17)}</span>
    <span class="home-config-label">${esc(widget.name)}<small>${esc(widget.description)}</small></span>
    <input type="checkbox" data-home-option="${widget.key}" ${checked?'checked':''}>
  </label>`;
}
function systemConfigRow(widget,checked){
  const {gi}=widget.system;
  const format=personalSystemFormats?.[gi]==='comparison'?'comparison':'chart';
  const choice=(value,label)=>`<label class="home-system-format" title="${label}"><input type="radio" name="home-format-${gi}" data-home-format="${gi}" value="${value}" aria-label="${label}" ${format===value?'checked':''}></label>`;
  return `<div class="home-config-row home-system-row" style="--widget-color:${widget.color}">
      <span class="home-system-name"><span class="home-config-icon" aria-hidden="true">${widget.icon}</span>
      <span class="home-config-label"><b id="home-config-system-${gi}">${esc(widget.name)}</b><small>${esc(widget.description)}</small></span>
    </span>
    <span class="home-system-formats" role="radiogroup" aria-labelledby="home-config-system-${gi}">
      ${choice('chart','График')}${choice('comparison','Две последние сдачи')}
    </span>
    <label class="home-system-include" title="Добавить на экран"><input type="checkbox" data-home-option="${widget.key}" aria-label="Добавить ${esc(widget.name)}" ${checked?'checked':''}></label>
  </div>`;
}
function openHomeConfig({back=false}={}){
  if(!hasHomeData())return;
  const chosen=new Set(homeOrder);
  openModal('Добавить виджеты',`<div class="home-config">
    <div class="opts" role="group" aria-label="Что добавить">
      <button type="button" class="opt" data-home-catalog="widgets" aria-pressed="true">Виджеты</button>
      <button type="button" class="opt" data-home-catalog="metrics" aria-pressed="false">Показатели</button>
    </div>
    <div data-home-catalog-view="widgets">
      <section class="home-config-group"><h4>Другие виджеты</h4><div class="home-config-list">${homeSpecialWidgets.map(w=>configRow(w,chosen.has(w.key))).join('')}</div></section>
      <section class="home-config-group home-system-config"><h4>По системам</h4>
        <div class="home-system-columns" aria-hidden="true"><span class="home-format-caption">Что отобразить</span><span class="format-headings"><span>График</span><span title="Две последние сдачи">2 сдачи</span></span><span class="include-heading"><span>Добавить<br>виджет</span></span></div>
        <div class="home-config-list">${homeSystemWidgets.map(w=>systemConfigRow(w,chosen.has(w.key))).join('')}</div></section>
    </div>
    <div data-home-catalog-view="metrics" hidden>
      <input type="search" class="home-metric-search" placeholder="Найти показатель" aria-label="Найти показатель">
      <section class="home-config-group" data-home-pinned><h4>Выбраны</h4><div class="home-selected-metrics"></div></section>
      <section class="home-config-group"><h4>Показатели</h4><div class="home-config-list home-metric-options"></div></section>
    </div>
    <div class="row-end"><button class="btn pri" type="button" data-home-save>Готово</button></div>
  </div>`,{back});
  const config = $('#mB .home-config');
  const search = config.querySelector('.home-metric-search');
  const metricList = config.querySelector('.home-metric-options');
  function renderMetrics(){
    const query=search.value.trim().toLowerCase().replace(/ё/g,'е');
    const matches=homeMetricWidgets.filter(w=>(w.name+' '+w.description).toLowerCase().replace(/ё/g,'е').includes(query));
    metricList.innerHTML=matches.length?matches.map(w=>configRow(w,chosen.has(w.key))).join(''):'<p class="home-widget-summary">Ничего не найдено.</p>';
    const pinned=[...chosen].map(k=>homeWidgetByKey.get(k)).filter(w=>w.metric);
    config.querySelector('[data-home-pinned]').hidden = !pinned.length;
    config.querySelector('.home-selected-metrics').innerHTML=pinned.map(w=>`<button type="button" class="btn" data-home-unselect="${w.key}" aria-label="Убрать ${esc(w.name)}">${esc(w.name)} <span aria-hidden="true">×</span></button>`).join('');
  }
  config.addEventListener('change',event=>{
    const key=event.target.dataset.homeOption;
    if(!key)return;
    if (event.target.checked) chosen.add(key); else chosen.delete(key);
    if(key.startsWith('metric:')){
      renderMetrics();
      metricList.querySelector(`[data-home-option="${key}"]`)?.focus({preventScroll:true});
    }
  });
  config.addEventListener('click', event=>{
    const tab=event.target.closest('[data-home-catalog]');
    if (tab){
      config.querySelectorAll('[data-home-catalog]').forEach(b=>b.setAttribute('aria-pressed',String(b===tab)));
      config.querySelectorAll('[data-home-catalog-view]').forEach(p=>p.hidden=p.dataset.homeCatalogView!==tab.dataset.homeCatalog);
      if(tab.dataset.homeCatalog==='metrics')search.focus();
    }
    const remove=event.target.closest('[data-home-unselect]');
    if(remove){
      chosen.delete(remove.dataset.homeUnselect);
      renderMetrics();
      (config.querySelector('[data-home-unselect]')||search).focus({preventScroll:true});
    }
    if(event.target.closest('[data-home-save]')){
      homeOrder=[...chosen];
      const comparisonChoices=config.querySelectorAll('[data-home-format][value="comparison"]:checked');
      personalSystemFormats=Object.fromEntries(Array.from(comparisonChoices,input=>[input.dataset.homeFormat,'comparison']));
      store.set('oh-home-system-formats',personalSystemFormats);
      store.set('oh-home-widgets',homeOrder);
      setHomeMode('personal');
      renderHome();
      navigateFromModal('summary');
    }
  });
  search.addEventListener('input',renderMetrics);
  renderMetrics();
}

const homeTourSeenKey='oh-home-tour-seen';
function openHomeOverview(){
  if(guide.classList.contains('on'))return;
  const modal=$('#modal');
  const config=selector=>$('#mB .home-config')?.querySelector(selector);
  const systemKey=homeOrder.find(key=>key.startsWith('system:'))||homeSystemWidgets[0]?.key;
  const row=()=>config(`.home-system-row:has([data-home-option="${systemKey}"])`);
  const expand=()=>homeTiles.querySelector('[data-home-expand]');
  const step=(title,body,target,action,options={})=>({title,body,target,action,...options});
  const steps=hasHomeData()?[
    step('Настройте «Мой экран»','Выберите, что будет на Главной. Настройки можно менять в любое время.',()=>homeView.querySelector('[data-home-config]'),'Настроить'),
    step('Добавьте полезный виджет','Здесь можно выбрать дневник, события или историю анализов. Попробуйте переключить галочку у дневника.',()=>config('[data-home-option="diary"]'),'Переключить дневник',{tab:'widgets',stay:true}),
    step('Выберите отдельные показатели','Откройте вкладку «Показатели», чтобы найти нужное по названию и добавить его на Главную.',()=>config('[data-home-catalog="metrics"]'),'Открыть показатели',{tab:'widgets'}),
    step('Добавьте показатель','Отметьте галочкой показатель, за которым хотите следить. Для остальных есть поиск над списком.',()=>config('.home-metric-options [data-home-option]'),'Переключить показатель',{tab:'metrics',stay:true}),
    step('Выберите формат системы','Нажмите на одну из двух галочек. По умолчанию виден график. «2 последние сдачи» показывает два последних результата.',()=>row()?.querySelector('.home-system-formats'),'Переключить формат',{tab:'widgets',stay:true}),
    step('Добавьте систему на Главную','Галочка «Добавить виджет» управляет тем, будет ли видна эта карточка на Главной.',()=>row()?.querySelector('[data-home-option]'),'Переключить видимость',{tab:'widgets',stay:true}),
    step('Сохраните выбор','«Готово» обновит Главную. «Дальше» продолжит обучение без сохранения.',()=>config('[data-home-save]'),'Сохранить виджеты',{tab:'widgets'}),
    step('Раскройте карточку','Диагональные стрелки раскрывают график и показатели системы. Нажатие на заголовок открывает подробности.',expand,'Развернуть или свернуть',{stay:true}),
    step('Поменяйте порядок','Удерживайте карточку и перетащите её или откройте режим «Порядок», чтобы увидеть стрелки.',()=>$('#homeOrder'),'Открыть порядок'),
    step('Передвиньте виджет','Попробуйте стрелку, чтобы переместить карточку. Изменение порядка сохраняется сразу.',()=>homeTiles.querySelector('[data-home-shift]:not(:disabled)'),'Передвинуть виджет',{editing:true,stay:true})
  ]:[
    step('Добавьте первый анализ','После первой записи на «Моём экране» можно выбрать нужные виджеты. Начните с фото, PDF или ручного ввода.',()=>$('#firstAdd'),'Добавить анализ',{upload:true})
  ];
  function closeConfig(){
    if(!modal.classList.contains('on')||!config('.row-end'))return;
    closeModal({all:true});
  }
  store.set(homeTourSeenKey,true);
  openTut(null,{
    steps:steps.map(({title,body,target,action})=>['summary',target,title,body,action,'personal']),
    prepare(index){
      const {tab,editing}=steps[index];
      setHomeEditing(Boolean(editing&&homeOrder.length));
      if(tab){
        if(!config('.row-end')||!modal.classList.contains('on')||modal.classList.contains('closing'))openHomeConfig();
        config(`[data-home-catalog="${tab}"][aria-pressed="false"]`)?.click();
        modal.inert=true;
      }else{
        closeConfig();
      }
    },
    activate(index,target,event){
      const {stay,upload}=steps[index];
      if(upload){endGuide();target.click();return}
      if(target.matches('.home-system-formats')){
        const [chart,comparison]=target.querySelectorAll('input');
        const clicked=event.currentTarget===spot
          ? (event.clientX<comparison.parentElement.getBoundingClientRect().left?chart:comparison)
          : target.querySelector('input:not(:checked)');
        clicked?.click();
        return;
      }
      target.click();
      if(stay)drawTut();else advanceGuide(true);
    },
    close(){
      closeConfig();
      modal.inert=false;
      setHomeEditing(false);
    }
  });
}
function maybeOpenHomeOverview(){
  if(cur==='summary'&&homeMode==='personal'&&!homeGuideMode&&!document.body.classList.contains('viewmode')&&!$('#modal.on')&&!$('#tut.on')&&!store.get(homeTourSeenKey,false))openHomeOverview();
}

function setHomeEditing(next){
  homeEditing=next;
  homeView.classList.toggle('editing',next);
  $('#homeDashboardHeading').textContent=next?'Порядок виджетов':'Мои виджеты';
  $('#homeReorderHelp').hidden=!next;
  $('#homeOrderDone').hidden=!next;
  $('#homeOrder').hidden=next||!homeOrder.length;
  homeView.querySelector('[data-home-config]').hidden=next;
  if(next)refreshHomeMoves();
}
function moveHomeTile(card,to){
  const cards=Array.from(homeTiles.children);
  const from=cards.indexOf(card);
  if(from<0||to===from||to<0||to>=cards.length)return;
  const target=cards[to];
  homeTiles.insertBefore(card,to<from?target:target.nextElementSibling);
  homeOrder=Array.from(homeTiles.children,c=>c.dataset.homeTile);
  store.set('oh-home-widgets',homeOrder);
  refreshHomeMoves();
  packHomeTiles();
  homeStatus.textContent=`${homeWidgetByKey.get(card.dataset.homeTile).name}. Место ${to+1} из ${cards.length}.`;
}
let homePress=null;
let blockHomeTapUntil=0;
function stopHomePress(){
  if(!homePress)return;
  clearTimeout(homePress.timer);
  if(homePress.drag){
    blockHomeTapUntil=performance.now()+350;
    homePress.card.classList.remove('is-moving');
    cancelAnimationFrame(homePress.frame);
  }
  homePress=null;
}
function startHomePress(card,x,y,id,kind,grip){
  stopHomePress();
  const press={card,x,y,id,kind,drag:false,lastTarget:null,timer:null,frame:0};
  const start=()=>{
    if(homePress!==press)return;
    setHomeEditing(true);
    press.drag=true;
    card.classList.add('is-moving');
  };
  homePress=press;
  if(grip)start(); else press.timer=setTimeout(start,450);
}
function advanceHomePress(x,y,id,kind,event){
  const press=homePress;
  if(!press||press.id!==id||press.kind!==kind)return;
  if(!press.drag){
    if(Math.hypot(x-press.x,y-press.y)>10)stopHomePress();
    return;
  }
  if(event.cancelable)event.preventDefault();
  press.x=x;
  press.y=y;
  reorderAt(press);
  if(!press.frame)scrollWhileMoving(press);
}
function reorderAt(press){
  const target=document.elementFromPoint(press.x,press.y)?.closest('[data-home-tile]');
  if(!target||target===press.card||target===press.lastTarget||!homeTiles.contains(target))return;
  press.lastTarget=target;
  moveHomeTile(press.card,Array.from(homeTiles.children).indexOf(target));
}
function scrollWhileMoving(press){
  press.frame=0;
  if(homePress!==press||!press.drag)return;
  const step=press.y<85?-7:press.y>innerHeight-100?7:0;
  if(!step)return;
  const before=scrollY;
  window.scrollBy(0,step);
  if(scrollY===before)return;
  reorderAt(press);
  press.frame=requestAnimationFrame(()=>scrollWhileMoving(press));
}
function pressedHomeCard(target){
  if(target.closest('[data-home-shift]'))return null;
  return target.closest('[data-home-tile]');
}
homeTiles.addEventListener('pointerdown',event=>{
  if(event.pointerType==='touch'||event.button!==0||!event.isPrimary)return;
  const card=pressedHomeCard(event.target);
  if(card)startHomePress(card,event.clientX,event.clientY,event.pointerId,'pointer',!!event.target.closest('.home-move-grip'));
});
window.addEventListener('pointermove',event=>advanceHomePress(event.clientX,event.clientY,event.pointerId,'pointer',event));
['pointerup','pointercancel'].forEach(type=>window.addEventListener(type,event=>{
  if(homePress?.kind==='pointer'&&homePress.id===event.pointerId)stopHomePress();
}));
homeTiles.addEventListener('touchstart',event=>{
  if(event.touches.length!==1){stopHomePress();return;}
  const card=pressedHomeCard(event.target);
  const touch=event.changedTouches[0];
  if(card)startHomePress(card,touch.clientX,touch.clientY,touch.identifier,'touch',!!event.target.closest('.home-move-grip'));
},{passive:true});
window.addEventListener('touchmove',event=>{
  if(homePress?.kind!=='touch')return;
  const touch=Array.from(event.touches).find(t=>t.identifier===homePress.id);
  if(touch)advanceHomePress(touch.clientX,touch.clientY,touch.identifier,'touch',event);
},{passive:false});
['touchend','touchcancel'].forEach(type=>window.addEventListener(type,event=>{
  if(homePress?.kind==='touch'&&Array.from(event.changedTouches).some(t=>t.identifier===homePress.id))stopHomePress();
}));
window.addEventListener('blur',stopHomePress);
homeTiles.addEventListener('contextmenu',event=>{if(homePress||homeEditing)event.preventDefault()});
homeTiles.addEventListener('click',event=>{
  if(event.target.closest('[data-home-shift]'))return;
  if(homeEditing||performance.now()<blockHomeTapUntil){
    event.preventDefault();
    event.stopImmediatePropagation();
  }
},true);
function finishHomeEditing(){
  stopHomePress();
  setHomeEditing(false);
  $('#homeOrder').focus({preventScroll:true});
}
$('#homeOrder').onclick=()=>{
  setHomeEditing(true);
  $('#homeOrderDone').focus({preventScroll:true});
};
$('#homeOrderDone').onclick=finishHomeEditing;
homeView.addEventListener('keydown',event=>{
  if(event.key==='Escape'&&homeEditing){
    event.preventDefault();
    finishHomeEditing();
  }
});
homeModes.addEventListener('click',event=>{
  const mode=event.target.closest('[data-home-mode]');
  if(mode){
    setHomeMode(mode.dataset.homeMode);
    maybeOpenHomeOverview();
  }
});
document.addEventListener('click',event=>{
  const target=event.target;
  if(!target.closest)return;
  if(target.closest('[data-home-help]'))openHomeOverview();
  if(target.closest('[data-home-config]'))openHomeConfig();
  if(target.closest('[data-home-upload]'))openAdd();
  if(target.closest('[data-home-history]'))openHistory();
  const expand=target.closest('[data-home-expand]');
  if(expand)toggleHomeSystem(expand.dataset.homeExpand);
  const detail=target.closest('[data-home-detail]');
  if(detail){
    const [group,result]=detail.dataset.homeDetail.split(',').map(Number);
    openSystem(group,result??null);
  }
  const shift=target.closest('[data-home-shift]');
  if(shift){
    const card=shift.closest('[data-home-tile]');
    moveHomeTile(card,Array.from(homeTiles.children).indexOf(card)+Number(shift.dataset.homeShift));
    if(shift.disabled)(card.querySelector('[data-home-shift]:not(:disabled)')||$('#homeOrderDone')).focus({preventScroll:true});
  }
});
refreshHomeData();
document.addEventListener('DOMContentLoaded',maybeOpenHomeOverview,{once:true});


// UI compatibility with the published Pages shell.
(function(){
 const uploadTable=$('#upTable');
 if(uploadTable.tHead.rows[0].cells.length!==6||uploadTable.tHead.querySelector('.lab-source-cell'))return;
 document.querySelector('#tut .tsp')?.remove();
 const styles=document.createElement('style');
 styles.textContent="#tut{padding:0;overflow:hidden;background:transparent;backdrop-filter:none;z-index:1500}\n#tut::before{content:\"\";position:absolute;inset:0;background:rgb(46 46 52 / 44%);backdrop-filter:blur(2px);clip-path:var(--tour-mask,none)}\n.tour-target{position:absolute;border-radius:12px;background:transparent;border:2px solid #ffa45e;box-shadow:0 0 0 2px #fff8;cursor:pointer}\n#tut .tour-target[hidden]{display:none}\n#tut .tbox{position:absolute;max-width:350px;width:calc(100% - 16px);max-height:65dvh;overflow:auto;background:rgb(249 249 251 / 93%);color:#282630;border:1px solid #d1cfd6;border-radius:15px;box-shadow:0 8px 26px #15141c26}\n#tut .tbox-h,#tut .tbox-b,#tut .tbox-f{background:none;color:inherit}\n#tut .tbox-h{padding:14px 16px 0}#tut .tbox-b{padding:8px 16px 12px;font-size:14px}\n#tut .tbox-f{display:grid;grid-template-columns:repeat(3,minmax(0,1fr));gap:6px;padding:8px 12px 12px;border:0}\n#tut .tbox-f .btn{min-height:44px;padding:6px 4px;white-space:normal;font-size:12px;line-height:1.2}\n#tut #tPrev{grid-column:2}#tut #tNext{grid-column:3;background:#ffac65;color:#321900;border-color:transparent}\n#tP{display:flex;gap:4px;margin-top:7px}#tP i{height:3px;width:16px;border-radius:3px;background:#c8c5ce}#tP i.active{background:#b64a15}\n#tut #tSkip,#tut #tPrev{color:#292733;background:#fff;border-color:#cfcbd5}\n#tut button:focus-visible{outline:2px solid #6944be;outline-offset:2px}\n#tut .tour-try{min-height:44px;margin:0 16px 5px;border-color:#cec3e2;background:#f1ebfa;color:#4f308c;font-weight:750}\n#tut .tour-try[hidden]{display:none}\n";
 document.head.append(styles);
 const columns=uploadTable.tHead.rows[0];
 columns.deleteCell(3);
 for(const column of columns.cells)column.scope='col';
 columns.cells[4].setAttribute('aria-label','Файл');

 const renderExistingUploads=renderUploads;
 renderUploads=function(){
  renderExistingUploads.apply(this,arguments);
  Array.from(uploadTable.tBodies[0].rows).forEach((row,i)=>{
   const entry=pending[i];
   row.deleteCell(3);
   const cell=row.cells[3];
   if(!entry||entry.st==='Проверено'){
    cell.innerHTML='<span class="chip c-ok">Проверено</span>';
    return;
   }
   const button=document.createElement('button');
   button.type='button';
   button.className='btn pri';
   button.dataset.check=entry.id;
   button.textContent='Нужна проверка';
   button.disabled=!entry.btn;
   if(button.disabled){
    button.title='Распознаём бланк';
    button.setAttribute('aria-label','Нужна проверка. Идёт распознавание');
   }
   cell.replaceChildren(button);
  });
 };
 renderUploads();

 window.removeEventListener('resize',placeGuide);
 window.removeEventListener('scroll',placeGuide);
 tourSteps.splice(0,tourSteps.length,...[
 ['files','#filesAdd','Добавьте анализ','Подойдёт фото, скриншот или PDF, даже с прошлой сдачи. Перед сохранением сверьте значения с бланком.','Добавить анализ'],
 EXAMPLE
  ? ['summary','#visitHistory','Посмотрите динамику','Откройте историю, чтобы сравнить сдачи по датам. Нажмите на показатель в таблице, чтобы открыть его график.','Открыть историю']
  : ['summary','#firstHome a','Посмотрите динамику','После второй сдачи вы сможете сравнить результаты. На примере видно, как устроены таблица и графики.','Посмотреть пример'],
 EXAMPLE
  ? ['summary','#personalHome [data-home-config]','Настройте «Мой экран»','Выберите показатели и виджеты для Главной. В разделе «Порядок» их можно переставить.','Настроить виджеты','personal']
  : ['summary','[data-home-mode="personal"]','Настройте «Мой экран»','После первой записи здесь можно выбрать нужные показатели и виджеты.',''],
 ['files','.files-action[data-diary]','Ведите дневник измерений','Записывайте сахар, давление и сон. Повторные измерения отображаются на графиках в виджете дневника.','Открыть дневник'],
 ['files','.files-action[data-capture]','Отмечайте события','Добавьте болезнь, жалобу или курс препарата, чтобы видеть, что происходило между сдачами.','Добавить событие'],
 ['profile','[data-psec="base"]','Заполните профиль','В «Основном» можно указать дату рождения и рост. Остальные данные можно дополнить позже.','Открыть основные данные'],
 ['book','#bq','Найдите, где сдать анализ','Введите название анализа. В списке лабораторий можно сравнить расстояние и доступные цены.',''],
 ['docs','#sqs','Найдите врача рядом','Введите специальность или фамилию. Для записи можно перейти из карточки на сайт клиники.',''],
 ['share','.share-access','Поделитесь результатами','Покажите QR-код на приёме или отправьте ссылку. Когда будете готовы, добавьте свой бланк.','']
]);
let customTour=null;
function activeTourSteps(){return customTour?.steps||tourSteps}
guideTarget=function guideTarget(){
 const [section,selector]=activeTourSteps()[ts];
 if(typeof selector==='function')return selector();
 return document.querySelector(`#v-${section}.on`)?.querySelector(selector);
}
placeGuide=function placeGuide(){
 if(!guide.classList.contains('on'))return;
 const target=guideTarget();
 if(!target||!target.getClientRects().length)return;
 const bounds=target.getBoundingClientRect();
 const w=document.documentElement.clientWidth,h=innerHeight;
 const x=Math.max(2,bounds.left-4),y=Math.max(2,bounds.top-4);
 const right=Math.min(w-2,bounds.right+4),bottom=Math.min(h-2,bounds.bottom+4);
 if(right<=x||bottom<=y){spot.hidden=true;guide.style.removeProperty('--tour-mask');return;}
 const radius=Math.min(12,(right-x)/2,(bottom-y)/2);
 const hole=`M ${x+radius} ${y} H ${right-radius} Q ${right} ${y} ${right} ${y+radius} V ${bottom-radius} Q ${right} ${bottom} ${right-radius} ${bottom} H ${x+radius} Q ${x} ${bottom} ${x} ${bottom-radius} V ${y+radius} Q ${x} ${y} ${x+radius} ${y} Z`;
 guide.style.setProperty('--tour-mask',`path(evenodd, "M0 0H${w}V${h}H0Z ${hole}")`);
 spot.hidden=false;
 Object.assign(spot.style,{left:x+'px',top:y+'px',width:Math.max(0,right-x)+'px',height:Math.max(0,bottom-y)+'px'});
 const top=bottom+12+guideCard.offsetHeight<h-8?bottom+12:y-guideCard.offsetHeight-12;
 guideCard.style.top=Math.max(8,Math.min(h-guideCard.offsetHeight-8,top))+'px';
 guideCard.style.left=Math.max(8,Math.min(w-guideCard.offsetWidth-8,x))+'px';
}
drawTut=function drawTut(animate=false){
 cancelAnimationFrame(tourFrame);
 const steps=activeTourSteps();
 const [page,,title,body,action,mode]=steps[ts];
 setHomeGuide(true,mode);
 if(!$('#v-'+page).classList.contains('on')||cur!==page)show(page);
 customTour?.prepare(ts);
 $('#tS').textContent='Шаг '+(ts+1)+' из '+steps.length;
 $('#tT').textContent=title;$('#tB').textContent=body;
 $('#tP').innerHTML=steps.map((_,i)=>'<i class="'+(i===ts?'active':'')+'"></i>').join('');
 const prev=$('#tPrev'),next=$('#tNext');
 if((!ts&&document.activeElement===prev)||!guide.contains(document.activeElement))next.focus({preventScroll:true});
 prev.hidden=ts===0;next.textContent=ts===steps.length-1?(customTour?'Готово':'Добавить анализ'):'Дальше';
 const tryButton=$('#tTry');
 if(document.activeElement===tryButton)next.focus({preventScroll:true});
 tryButton.hidden=true;tryButton.textContent=action;
 spot.hidden=true;
 spot.classList.remove('is-action');
 guide.style.removeProperty('--tour-mask');
 if(!guideCard.style.top||customTour){guideCard.style.top='30%';guideCard.style.left='max(8px, calc(50% - 175px))'}
 let positioned=false;
 const followUntil=performance.now()+(customTour&&!RM?330:0);
 const until=performance.now()+800;
 function align(){
  const target=guideTarget();
  if(target&&target.getClientRects().length){
   if(!positioned){
    const canOpen=Boolean(action&&(customTour||target.matches('button,a[href]'))&&!target.matches(':disabled'));
    tryButton.hidden=!canOpen;
    spot.classList.toggle('is-action',canOpen);
    target.scrollIntoView({block:'center',behavior:'instant'});
    if(animate&&!RM){
     const easing=getComputedStyle(guide).getPropertyValue('--ease-out').trim();
     guideCard.getAnimations().forEach(animation=>animation.cancel());
     guideCard.animate([{opacity:.65,transform:'translateY(6px)'},{opacity:1,transform:'translateY(0)'}],{duration:180,easing});
    }
    positioned=true;
   }
   placeGuide();
   if(!target.closest('.view.enter')&&performance.now()>=followUntil)return;
  }
  if(performance.now()<until)tourFrame=requestAnimationFrame(align);
 }
 tourFrame=requestAnimationFrame(align);
}
endGuide=function endGuide(){
 tourResume?.disconnect();tourResume=null;dismissGuide();
 tourAfterNavigation=false;
 if(customTour)customTour.close();
 else store.set('oh10-tour',1);
 customTour=null;
 setHomeGuide(false);
}
openTut=function openTut(event,custom=null){
 if(guide.classList.contains('on'))return;
 customTour=custom;
 tourTrigger=document.activeElement;tourOrigin=cur;ts=0;
 guide.classList.add('on');$('#app').inert=true;drawTut();$('#tNext').focus();
}

advanceGuide=function advanceGuide(animate=false){
 if(ts<activeTourSteps().length-1){ts++;drawTut(animate);return}
 if(customTour)closeTut();else finishGuide();
}

 $('#tNext').onclick=e=>advanceGuide(e.detail>0);
$('#tPrev').onclick=e=>{if(ts){ts--;drawTut(e.detail>0)}};
openGuideTarget=function openGuideTarget(event){
 const button=guideTarget();
 if(!spot.classList.contains('is-action')||!button)return;
 if(customTour){customTour.activate(ts,button,event);return}
 if(button.matches('a[href]')){window.open(button.href,'_blank','noopener');return;}
 dismissGuide();
 button.focus({preventScroll:true});
 button.click();
 const modal=$('#modal');
 function resume(){
  if(modal.classList.contains('on')||document.body.classList.contains('preview'))return;
  tourResume?.disconnect();tourResume=null;
  guide.classList.add('on');$('#app').inert=true;advanceGuide();$('#tNext').focus();
 }
 tourResume=new MutationObserver(resume);
 tourResume.observe(modal,{attributes:true,attributeFilter:['class']});
 tourResume.observe(document.body,{attributes:true,attributeFilter:['class']});
 resume();
}
spot.onclick=openGuideTarget;
$('#tTry').onclick=openGuideTarget;
window.addEventListener('resize',placeGuide);
window.addEventListener('scroll',placeGuide,{passive:true});
$('#mB').addEventListener('scroll',()=>{if(customTour)placeGuide()},{passive:true});
$('#tSkip').onclick=closeTut;$('#tutOpen').onclick=openTut;

 $('#visitTour').onclick=openTut;
 queueFirstTour();
})();

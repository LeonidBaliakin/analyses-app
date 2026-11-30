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
  {key:'diary', name:'Дневник измерений', description:'Сахар, давление и сон', icon:launchIcons.diary},
  {key:'latest', name:'Последняя сдача', description:'Результаты и сравнение', icon:homeGlyphs.clock},
  {key:'events', name:'События к сдаче', description:'Болезни, препараты и жалобы', icon:launchIcons.event},
  {key:'history', name:'История анализов', description:'Таблица результатов', icon:NAVI.files}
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
let homeInTour = false;
let homeExpandedSystem = null;
const homeStatusLabel = {ok:'в референсе', high:'выше', low:'ниже', none:'нет референса'};
const homeColors = {ok:'#11804e', high:'#ab5300', low:'#275d9b', none:'#6f647f'};

function syncHomeMode(){
  const shared = document.body.classList.contains('viewmode');
  const personal = !shared && !homeInTour && homeMode === 'personal';
  homeModes.hidden = shared || homeInTour;
  homeView.hidden = !personal;
  $('#firstHome').hidden = EXAMPLE || personal || shared;
  $('#demoSummary').hidden = !shared && (!EXAMPLE || personal);
  homeModes.querySelectorAll('[data-home-mode]').forEach(button=>{
    button.setAttribute('aria-pressed', String(button.dataset.homeMode === homeMode));
  });
  if (!$('#demoSummary').hidden) requestAnimationFrame(eqHeads);
}
function setHomeMode(mode){
  stopHomePress();
  setHomeEditing(false);
  homeMode = mode;
  store.set('oh-home-mode',homeMode);
  syncHomeMode();
}
function setHomeGuide(active){
  homeInTour=active;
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
function homeChart(m){
  if (m.pts.length < 2) return '';
  const series = m.pts.slice(-8);
  const values = series.map(p=>p.val);
  let lo = Math.min(...values);
  let hi = Math.max(...values);
  if (m.hi != null) hi = Math.max(hi,m.hi);
  if (m.lo != null && m.lo >= lo-(hi-lo)) lo = Math.min(lo,m.lo);
  const span = Math.max(hi-lo,Math.abs(hi)*.02,.01);
  const y = value => 78 - (value-lo)/span*57;
  const xs = series.map((_,i)=>36+i*326/(series.length-1));
  const pointStatus = p => m.lo == null && m.hi == null ? 'none' : p.st;
  const lineParts = [];
  const referenceLines = [m.lo,m.hi].filter(v=>v!=null&&v>=lo&&v<=hi);
  for (let i=1;i<series.length;i++){
    const a=series[i-1], b=series[i];
    const cuts=referenceLines.map(v=>(v-a.val)/(b.val-a.val)).filter(t=>t>0&&t<1).sort((a,b)=>a-b);
    const ratios=[0,...cuts,1];
    ratios.slice(1).forEach((t,j)=>{
      const start=ratios[j];
      const status=pointStatus({st:stOf(m,a.val+(b.val-a.val)*(start+t)/2,'')});
      const xAt=ratio=>xs[i-1]+(xs[i]-xs[i-1])*ratio;
      const yAt=ratio=>y(a.val+(b.val-a.val)*ratio);
      lineParts.push(`<line x1="${xAt(start)}" y1="${yAt(start)}" x2="${xAt(t)}" y2="${yAt(t)}" stroke="${homeColors[status]}" stroke-width="1.65"/>`);
    });
  }
  const marks=series.map((p,i)=>{
    const color=homeColors[pointStatus(p)];
    return `<circle cx="${xs[i]}" cy="${y(p.val)}" r="3" fill="${i===series.length-1?color:'#fff'}" stroke="${color}" stroke-width="1.6"/>
      <text class="home-chart-value" x="${xs[i]}" y="${y(p.val)-8}" text-anchor="middle" fill="${color}">${esc(homeNumeric(p.raw))}</text>
      <text x="${xs[i]}" y="99" text-anchor="middle" fill="#625973">${p.d.length===8&&series.some((q,j)=>i!==j&&q.d.slice(3)===p.d.slice(3))?p.d:p.d.slice(3)}</text>`;
  }).join('');
  const reference=referenceLines.map(v=>`<line x1="32" x2="366" y1="${y(v)}" y2="${y(v)}" stroke="#c7bfd7" stroke-dasharray="3 3"/>
    <text x="29" y="${y(v)+3}" text-anchor="end" fill="#625973">${esc(homeNumeric(fmtNum(v)))}</text>`).join('');
  return `<svg class="home-chart" viewBox="0 0 385 105" role="img">
      <title>${esc(m.n)} по датам сдач. ${esc(series.map(p=>p.d+': '+homeNumeric(p.raw)).join(', '))}</title>
      <line x1="32" x2="366" y1="84" y2="84" stroke="#e2dced"/>${reference}${lineParts.join('')}${marks}
    </svg>`;
}
function homeMetricFace(widget){
  const m = widget.metric;
  const hasReading=EXAMPLE&&m.cur;
  const status=hasReading&&(m.lo!=null||m.hi!=null)?m.st:'none';
  return `<button type="button" class="metric-face" ${hasReading?`data-home-detail="${m.gi},${m.ri}" aria-haspopup="dialog"`:'data-home-upload aria-haspopup="dialog"'}>
    <h3 class="home-widget-title">${esc(m.gi===0&&m.ri===0?'HbA1c':m.n)}</h3>
    ${hasReading?`<span class="metric-status ${status}">${homeStatusLabel[status]}</span>
      <span class="metric-number" style="color:${homeColors[status]}">${esc(homeNumeric(m.cur.raw))}<small>${esc(U(m.u))}</small></span>
      ${homeScale(m)}`:'<span class="home-widget-summary">Нет результатов</span>'}
    </button>`;
}
function homeSystemFace(widget){
  const {system:g,color,key} = widget;
  const latestRows = EXAMPLE ? g.rows.filter(m=>m.cur) : [];
  const chartMetric = latestRows.find(m=>m.pts.length>1) || latestRows[0];
  const latestDate=latestRows.length?DATES[Math.max(...latestRows.map(m=>m.cur.i))]:'';
  const abnormal=latestRows.filter(m=>m.st==='high'||m.st==='low').length;
  const preview=chartMetric?.pts.length>1?systemPreviewPlot(chartMetric,color):'';
  const title = `<button type="button" class="system-widget-hit" ${latestRows.length?`data-home-detail="${g.gi}"`:'data-home-upload'} aria-haspopup="dialog">
    <span class="system-widget-header${color==='#C98410'?' warm':''}">${widget.icon}
      <span><span class="home-widget-title">${esc(g.title)}</span><small class="system-widget-subtitle">${esc(g.sub)}</small></span>
    </span>
    ${preview}
    <span class="system-widget-brief">${latestRows.length?`<span>${latestRows.length} показ. · ${latestDate}</span>
        <b class="${abnormal?'abnormal':''}">${abnormal?abnormal+' вне референса':'В пределах референса'}</b>`:'Нет результатов'}</span>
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

function systemPreviewPlot(m,color){
  const label=m.gi===0&&m.ri===0?'HbA1c':m.n;
  return `<span class="system-widget-preview">
    <span class="system-widget-preview-label"><span>${esc(label)}</span><b>${esc(homeNumeric(m.cur.raw))}</b></span>
    ${historyPreviewPlot(m,color)}
  </span>`;
}
function historyPreviewPlot(m,color='#7954c2'){
  const series=m.pts.slice(-5);
  const lo=Math.min(...series.map(p=>p.val)), hi=Math.max(...series.map(p=>p.val));
  const y=v=>34-(hi===lo?.5:(v-lo)/(hi-lo))*23;
  const coords=series.map((p,i)=>[5+i*144/(series.length-1),y(p.val)]);
  const last=coords.at(-1);
  const line=coords.map(([x,y])=>x+','+y).join(' ');
  return `<svg class="history-plot" viewBox="0 0 154 38" preserveAspectRatio="none" aria-hidden="true">
    <polygon points="5,37 ${line} 149,37" fill="${color}" fill-opacity=".12" stroke="none"/>
    <polyline points="${line}" fill="none" stroke="${color}" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" vector-effect="non-scaling-stroke"/>
    <circle cx="${last[0]}" cy="${last[1]}" r="2.8" fill="${homeColors[m.st]}" stroke="#fff" stroke-width="1"/>
  </svg>`;
}
function historyCardContent(){
  const previews=[G[0].rows[1],G[1].rows[0]].filter(m=>m?.pts.length>1).map(m=>`
    <span class="home-history-preview"><b>${esc(m.n)}</b>
      <span class="history-number">${esc(homeNumeric(m.cur.raw))} <small class="history-unit">${esc(U(m.u))}</small></span>
      ${historyPreviewPlot(m)}</span>`).join('');
  const count=new Intl.NumberFormat('ru').format(DATES.length);
  const form={one:'сдача',few:'сдачи',many:'сдач',other:'сдачи'};
  const countLabel=count+' '+form[new Intl.PluralRules('ru').select(DATES.length)];
  return `<span class="home-history-top">
      <span class="home-history-icon">${svgI(NAVI.files,20)}</span>
      <span><span class="home-history-title">История анализов</span><span class="home-history-caption">${countLabel} · ${DATES[0]} – ${DATES.at(-1)}</span></span>
    </span>
    <span class="home-history-previews">${previews}</span>
    <span class="home-history-action">Открыть историю ${svgI(homeGlyphs.arrow,14)}</span>`;
}
function homeDiaryCard(widget){
  const records=Array.isArray(P.diary)?P.diary:[];
  const latest=Object.keys(diaryKinds).flatMap(kind=>{
    const entry=records.filter(r=>r.kind===kind&&r.day&&r.values?.length>=diaryKinds[kind].fields.length)
      .reduce((best,r)=>!best||r.day+(r.time||'')>best.day+(best.time||'')?r:best,null);
    if(!entry)return [];
    const values=entry.values.map(homeNumeric);
    const value=kind==='pressure'?values.join('/')+' мм рт. ст.':values[0]+(kind==='sleep'?' ч':' ммоль/л');
    return `<span class="home-history-caption"><b>${esc(diaryKinds[kind].name)}</b> · ${esc(value)} · ${esc(dfmt(entry.day))}</span>`;
  });
  return `<button type="button" class="home-history home-diary-face" data-diary aria-haspopup="dialog">
    <span class="home-history-top"><span class="home-history-icon" style="background:#e1f2e9;color:#246343">${svgI(widget.icon,20)}</span>
      <span class="home-history-title">${esc(widget.name)}</span>
    </span>
    <span style="display:block;margin:8px 0 10px">${latest.join('')||'<span class="home-history-caption">Пока нет записей. Можно добавить сахар, давление или сон.</span>'}</span>
    <span class="home-history-action">Открыть дневник ${svgI(homeGlyphs.arrow,14)}</span>
  </button>`;
}

let displayedDiarySize=P.diary?.length||0;
new MutationObserver(()=>{
  const size=P.diary?.length||0;
  if(size===displayedDiarySize)return;
  displayedDiarySize=size;
  const card=homeTiles.querySelector('[data-home-tile="diary"] .home-diary-face');
  if(card)card.outerHTML=homeDiaryCard(homeWidgetByKey.get('diary'));
}).observe($('#mB'),{childList:true});
function homeWidgetFace(widget){
  if (widget.key==='diary') return homeDiaryCard(widget);
  if (widget.metric) return homeMetricFace(widget);
  if (widget.system) return homeSystemFace(widget);
  if (homeSourceCards[widget.key] && EXAMPLE) return '';
  if (widget.key==='history'&&EXAMPLE) return `<button type="button" class="home-history" data-home-history aria-haspopup="dialog">${historyCardContent()}</button>`;
  return `<div class="home-widget-summary"><h3 class="home-widget-title">${esc(widget.name)}</h3>
    <p>Появится после добавления анализов.</p></div>`;
}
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
  return `<label class="home-config-row" ${widget.color?`style="--widget-color:${widget.color}"`:''}>
    <span class="home-config-icon">${widget.system?widget.icon:svgI(widget.icon,17)}</span>
    <span class="home-config-label">${esc(widget.name)}<small>${esc(widget.description)}</small></span>
    <input type="checkbox" data-home-option="${widget.key}" ${checked?'checked':''}>
  </label>`;
}
function openHomeConfig(){
  const chosen=new Set(homeOrder);
  openModal('Добавить виджеты',`<div class="home-config">
    <div class="opts" role="group" aria-label="Что добавить">
      <button type="button" class="opt" data-home-catalog="widgets" aria-pressed="true">Виджеты</button>
      <button type="button" class="opt" data-home-catalog="metrics" aria-pressed="false">Показатели</button>
    </div>
    <div data-home-catalog-view="widgets">
      <section class="home-config-group"><h4>По системам</h4><div class="home-config-list">${homeSystemWidgets.map(w=>configRow(w,chosen.has(w.key))).join('')}</div></section>
      <section class="home-config-group"><h4>Другие виджеты</h4><div class="home-config-list">${homeSpecialWidgets.map(w=>configRow(w,chosen.has(w.key))).join('')}</div></section>
    </div>
    <div data-home-catalog-view="metrics" hidden>
      <input type="search" class="home-metric-search" placeholder="Найти показатель" aria-label="Найти показатель">
      <section class="home-config-group" data-home-pinned><h4>Выбраны</h4><div class="home-selected-metrics"></div></section>
      <section class="home-config-group"><h4>Показатели</h4><div class="home-config-list home-metric-options"></div></section>
    </div>
    <div class="row-end"><button class="btn pri" type="button" data-home-save>Готово</button></div>
  </div>`);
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
      store.set('oh-home-widgets',homeOrder);
      setHomeMode('personal');
      renderHome();
      navigateFromModal('summary');
    }
  });
  search.addEventListener('input',renderMetrics);
  renderMetrics();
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
  if(mode)setHomeMode(mode.dataset.homeMode);
});
document.addEventListener('click',event=>{
  const target=event.target;
  if(!target.closest)return;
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
if(EXAMPLE)$('#visitHistory').innerHTML=historyCardContent();
renderHome();

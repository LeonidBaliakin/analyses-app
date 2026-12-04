/* Собственные анализы в локальной веб-сборке. */
const labBookKey=EXAMPLE?'oh-example:oh-lab-book':'oh-lab-book';
let labBook=store.get('oh-lab-book',{visits:[],sources:[],metrics:[]});
const labKey=value=>value.trim().toLocaleLowerCase('ru').replaceAll('ё','е').replace(/\s+/g,' ');
const labNumber=value=>Number(value.replace(',','.').trim());
const validLabNumber=value=>/^[+-]?(?:\d+(?:[.,]\d+)?|[.,]\d+)$/.test(value.trim())&&Number.isFinite(labNumber(value));
const labCatalog=new Map(ALL.map(metric=>[labKey(metric.n),{name:metric.n,unit:U(metric.u),gi:metric.gi,ri:metric.ri}]));
const labDate=day=>day.split('-').reverse().join('.');

function saveLabBook(next){
  try{localStorage.setItem(labBookKey,JSON.stringify(next))}
  catch{toast('Не удалось сохранить данные в браузере');return false}
  labBook=next;
  return true;
}
function labOptions(list,values){
  list.innerHTML=values.map(value=>`<option value="${esc(value)}"></option>`).join('');
}
function labField(label,name,attributes=''){
  return `<label class="lab-field"><span>${label}</span><input name="${name}" ${attributes}><small class="lab-field-error" aria-live="polite" hidden></small></label>`;
}
function labResultFields(){
  return `<details class="lab-result-row" open>
  <summary hidden><strong></strong><span></span></summary>
  <fieldset class="lab-result-fields">
    <legend class="sr-only-dashboard">Данные показателя</legend>
    <div class="lab-result-name">
      ${labField('Показатель','indicator','list="labIndicators" autocomplete="off" placeholder="Начните вводить название" required')}
      <button type="button" class="btn" data-lab-remove-line aria-label="Убрать показатель" title="Убрать показатель">×</button>
    </div>
    <button type="button" class="link lab-remember" data-lab-remember="indicator" hidden></button>
    <div class="lab-field-pair">
      ${labField('Значение','value','inputmode="decimal" required')}
      ${labField('Единица измерения','unit','placeholder="Например, ммоль/л"')}
    </div>
    <div class="lab-reference-heading">
      <span>Референс из бланка</span>
      <select name="reference" aria-label="Тип референса">
        <option value="both">От и до</option><option value="low">Только от</option><option value="high">Только до</option>
      </select>
    </div>
    <div class="lab-field-pair lab-bounds">
      ${labField('От','low','inputmode="decimal" required')}
      ${labField('До','high','inputmode="decimal" required')}
    </div>
  </fieldset></details>`;
}

function openLabEntry(upload){
  const source=upload&&files[upload.id];
  const uploadDetails=source?`<details class="lab-entry-block"><summary>Открыть загруженный бланк</summary>
    <p class="why">Заполните значения по бланку.</p><div class="filebox">${fileView(upload.id)}</div></details>`:'';
  const title=upload?'Проверить бланк':'Внести анализ вручную';
  openModal(title,`<form id="labEntryForm" class="lab-entry" novalidate>
    ${uploadDetails}
    <section class="lab-entry-block">
      ${labField('Источник','source','list="labSources" autocomplete="off" placeholder="Лаборатория или клиника" required')}
      <button type="button" class="link lab-remember" data-lab-remember="source" hidden></button>
      <div class="lab-field-pair">
        ${labField('Дата сдачи','day','type="date" required')}
        ${labField('Время · необязательно','time','type="time"')}
      </div>
    </section>
    <section class="lab-results" aria-label="Показатели">
      <h3>Показатели</h3><div class="lab-result-list"></div>
      <button type="button" class="btn lab-add-result" data-lab-add-line>＋ Добавить показатель</button>
    </section>
    <datalist id="labSources"></datalist><datalist id="labIndicators"></datalist>
    <div class="lab-entry-actions"><button class="btn pri" type="submit">Сохранить</button></div>
  </form>`,{back:!upload});
  const form=$('#labEntryForm');
  const rows=form.querySelector('.lab-result-list');
  const sourceField=form.elements.source;
  form.elements.day.value=upload?'':todayISO();
  function knownMetric(value){
    const key=labKey(value);
    return labCatalog.get(key)||labBook.metrics.find(item=>labKey(item.name)===key);
  }
  function sourceOptions(){
    return [...new Map([...labBook.sources,...LABS].map(name=>[labKey(name),name])).values()];
  }
  function refreshOptions(){
    labOptions(form.querySelector('#labSources'),sourceOptions());
    labOptions(form.querySelector('#labIndicators'),[...labCatalog.values(),...labBook.metrics].map(item=>item.name));
  }
  function fieldError(input,message=''){
    const hint=input.closest('.lab-field').querySelector('.lab-field-error');
    if(message){
      hint.id||=`lab-error-${++labErrorId}`;
      input.setAttribute('aria-describedby',hint.id);
      input.setAttribute('aria-invalid','true');
    }else{
      input.removeAttribute('aria-invalid');
      input.removeAttribute('aria-describedby');
    }
    hint.hidden=!message;
    hint.textContent=message;
  }
  function updateRemember(input){
    const source=input===sourceField;
    const button=(source?input.closest('.lab-entry-block'):input.closest('fieldset')).querySelector('[data-lab-remember]');
    const value=input.value.trim();
    const known=source?sourceOptions().some(name=>labKey(name)===labKey(value)):knownMetric(value);
    button.hidden=!value||Boolean(known);
    button.textContent=value?`Сохранить «${value}»`:'';
    return button;
  }
  function appendRow(focus=false){
    const preceding=rows.lastElementChild;
    if(preceding&&updateRowSummary(preceding))preceding.open=false;
    rows.insertAdjacentHTML('beforeend',labResultFields());
    const row=rows.lastElementChild;
    if(focus)row.querySelector('[name="indicator"]').focus();
  }
  function updateRowSummary(row){
    const name=row.querySelector('[name="indicator"]').value.trim();
    const value=row.querySelector('[name="value"]').value.trim();
    const unit=row.querySelector('[name="unit"]').value.trim();
    const summary=row.querySelector('summary');
    const ready=Boolean(name)&&validLabNumber(value);
    summary.hidden=!ready;
    summary.querySelector('strong').textContent=name;
    summary.querySelector('span').textContent=[value,unit].filter(Boolean).join(' ');
    return ready;
  }
  function saveLabel(input){
    const value=input.value.trim();
    if(!value)return;
    const next=input===sourceField
      ? {...labBook,sources:[...labBook.sources,value]}
      : {...labBook,metrics:[...labBook.metrics,{name:value,unit:input.closest('fieldset').querySelector('[name="unit"]').value.trim()}]};
    if(saveLabBook(next)){refreshOptions();updateRemember(input)}
  }
  function setReference(row,kind){
    for(const side of ['low','high']){
      const input=row.querySelector(`[name="${side}"]`);
      input.disabled=kind!=='both'&&side!==kind;
      input.closest('label').hidden=input.disabled;
      fieldError(input);
    }
  }
  form.addEventListener('input',event=>{
    const input=event.target;
    if(!input.matches('input'))return;
    fieldError(input);
    if(input===sourceField){updateRemember(input);return}
    const row=input.closest('.lab-result-row');
    if(input.name==='indicator'){
      const unit=row.querySelector('[name="unit"]');
      const metric=knownMetric(input.value);
      if(metric?.unit){unit.value=metric.unit;unit.dataset.auto=metric.unit;fieldError(unit)}
      else if(unit.value===unit.dataset.auto){unit.value='';delete unit.dataset.auto}
      updateRemember(input);
    }
    if(row)updateRowSummary(row);
  });
  form.addEventListener('change',event=>{
    if(event.target.name==='reference')setReference(event.target.closest('fieldset'),event.target.value);
  });
  form.addEventListener('keydown',event=>{
    if(event.key!=='Enter'||!event.target.matches('[list]'))return;
    const input=event.target;
    const optionNames=input===sourceField?sourceOptions():[...labCatalog.values(),...labBook.metrics].map(item=>item.name);
    if(input.value&&optionNames.some(name=>labKey(name).startsWith(labKey(input.value))))return;
    event.preventDefault();
    if(!updateRemember(input).hidden)saveLabel(input);
  });
  form.addEventListener('click',event=>{
    if(event.target.closest('[data-lab-add-line]')){appendRow(true);return}
    const remove=event.target.closest('[data-lab-remove-line]');
    if(remove){
      const row=remove.closest('.lab-result-row');
      if(rows.children.length===1)appendRow();
      const next=row.nextElementSibling||row.previousElementSibling;
      row.remove();
      next.querySelector('[name="indicator"]').focus();
      return;
    }
    const remember=event.target.closest('[data-lab-remember]');
    if(remember)saveLabel(remember.dataset.labRemember==='source'?sourceField:remember.closest('fieldset').querySelector('[name="indicator"]'));
  });
  form.onsubmit=event=>{
    event.preventDefault();
    let firstInvalid=null;
    const mark=(input,message)=>{
      fieldError(input,message);
      if(message&&!firstInvalid)firstInvalid=input;
    };
    mark(sourceField,sourceField.value.trim()?'':'Укажите источник');
    mark(form.elements.day,form.elements.day.validity.valid?'':'Укажите дату сдачи');
    const results=Array.from(rows.children,row=>{
      const field=name=>row.querySelector(`[name="${name}"]`);
      const indicator=field('indicator'), value=field('value'), unit=field('unit');
      const low=field('low'),high=field('high');
      const lowVal=low.disabled?null:labNumber(low.value);
      const highVal=high.disabled?null:labNumber(high.value);
      mark(indicator,indicator.value.trim()?'':'Выберите или введите показатель');
      mark(value,validLabNumber(value.value)?'':'Введите число из бланка');
      mark(low,low.disabled||validLabNumber(low.value)?'':'Внесите нижнюю границу из бланка');
      mark(high,high.disabled||validLabNumber(high.value)?'':'Внесите верхнюю границу из бланка');
      if(!low.disabled&&!high.disabled&&validLabNumber(low.value)&&validLabNumber(high.value)&&lowVal>highVal){
        mark(high,'Верхняя граница должна быть не ниже нижней');
      }
      return {name:knownMetric(indicator.value)?.name||indicator.value.trim(),value:labNumber(value.value),unit:unit.value.trim(),lo:lowVal,hi:highVal};
    });
    if(firstInvalid){
      const row=firstInvalid.closest('.lab-result-row');
      if(row)row.open=true;
      firstInvalid.focus({preventScroll:true});
      firstInvalid.closest('.lab-field').scrollIntoView({block:'center',behavior:RM?'instant':'smooth'});
      return;
    }
    const visit={id:crypto.randomUUID(),source:sourceField.value.trim(),day:form.elements.day.value,time:form.elements.time.value,results,fileId:upload?.id||null};
    openChildModal('Подтвердите данные',`<div class="lab-confirm">
      <p>Сверьте значения, единицы и референсы с бланком. Вы подтверждаете корректность введённых данных. Приложение их не проверяет.</p>
      <button type="button" class="btn pri" data-lab-confirm>Подтвердить и сохранить</button>
      <button type="button" class="btn" data-mclose>Вернуться к форме</button>
    </div>`);
    $('#mB [data-lab-confirm]').onclick=()=>{
      if(upload&&!pending.includes(upload)){toast('Бланк больше недоступен');return}
      const sources=new Map(labBook.sources.map(name=>[labKey(name),name]));
      sources.set(labKey(visit.source),visit.source);
      const metrics=new Map(labBook.metrics.map(item=>[labKey(item.name),item]));
      for(const {name,unit} of results)if(!labCatalog.has(labKey(name)))metrics.set(labKey(name),{name,unit});
      if(!saveLabBook({visits:[visit,...labBook.visits],sources:[...sources.values()],metrics:[...metrics.values()]}))return;
      if(upload){
        pending=pending.filter(item=>item!==upload);
        if(RSN[upload.id]){RSN[visit.id]=RSN[upload.id];delete RSN[upload.id];saveRsn()}
      }
      refreshLabViews();
      navigateFromModal('files');
      toast('Анализ сохранён');
    };
  };
  refreshOptions();
  appendRow();
}
let labErrorId=0;

function sortedLabVisits(){
  return labBook.visits.slice().sort((a,b)=>(b.day+b.time).localeCompare(a.day+a.time));
}
function labValue(result){
  return `${esc(homeNumeric(result.value))}${result.unit?' '+esc(result.unit):''}`;
}
function labReference(result){
  const {lo,hi}=result;
  if(lo==null)return 'до '+homeNumeric(hi);
  if(hi==null)return 'от '+homeNumeric(lo);
  return homeNumeric(lo)+' – '+homeNumeric(hi);
}
function labResultList(visit,showReference=false){
  return `<dl class="lab-result-values">${visit.results.map(result=>`<div><dt>${esc(result.name)}
    ${showReference?`<small>Референс ${esc(labReference(result))}</small>`:''}</dt><dd>${labValue(result)}</dd></div>`).join('')}</dl>`;
}
function projectLabResults(visits){
  const groups=G.map(g=>({...g,rows:[]}));
  const extraGroup={gi:G.length,title:'Другие показатели',rows:[]};
  const metrics=new Map();
  const dates=visits.map(visit=>dfmt(visit.day));
  visits.forEach((visit,i)=>{
    for(const result of visit.results){
      const name=labKey(result.name), unit=labKey(result.unit);
      const catalog=labCatalog.get(name);
      const key=JSON.stringify([name,unit]);
      let metric=metrics.get(key);
      if(!metric){
        const group=catalog?groups[catalog.gi]:extraGroup;
        const ri=catalog&&unit===labKey(catalog.unit)?catalog.ri:(G[group.gi]?.rows.length||0)+group.rows.length;
        metric={n:catalog?.name||result.name,u:result.unit,gi:group.gi,ri,catalogIndex:catalog?.ri,reportId:'own-'+encodeURIComponent(key),points:[]};
        metrics.set(key,metric);
        group.rows.push(metric);
      }
      const st=result.lo==null&&result.hi==null?'none':stOf(result,result.value,result.value);
      metric.points.push({i,d:dates[i],raw:String(result.value),val:result.value,st,lo:result.lo,hi:result.hi,source:visit.source});
    }
  });
  for(const metric of metrics.values()){
    const cur=metric.points.at(-1);
    const compatible=point=>labKey(point.source)===labKey(cur.source)&&point.lo===cur.lo&&point.hi===cur.hi;
    const matches=metric.points.filter(compatible);
    const pointsByDate=new Map(matches.map(point=>[point.d,point]));
    const pts=[...pointsByDate.values()];
    Object.assign(metric,{pts,cur,prev:pts.at(-2),lo:cur.lo,hi:cur.hi,st:cur.st,ref:'не указан'});
  }
  if(extraGroup.rows.length)groups.push(extraGroup);
  return {dates,labs:visits.map(visit=>visit.source),days:visits.map(visit=>visit.day),groups};
}

function openOwnLabSystem(gi,ri,back=false){
  const group=ownLabReport.groups[gi];
  if(!group)return;
  const rows=ri==null?group.rows:group.rows.filter(metric=>metric.ri===ri);
  openModal(group.title,rows.length?rows.map(metric=>`<section class="lab-record-detail own-lab-detail">
    <h3>${esc(metric.n)}${metric.u?` <small>${esc(metric.u)}</small>`:''}</h3>
    ${metric.pts.length>1?homeChart(metric,{context:'own-detail'}):''}
    <dl class="lab-result-values">${metric.points.slice().reverse().map(point=>`<div>
      <dt>${esc(point.d)} · ${esc(point.source)}<small>Референс ${esc(labReference(point))}</small></dt>
      <dd style="color:${homeColors[point.st]}">${esc(homeNumeric(point.raw))}</dd></div>`).join('')}</dl>
  </section>`).join(''):'<div class="nodata">В загруженных файлах таких анализов нет. <button class="link" data-addfrom>Добавить анализ</button></div>',{back});
  $('#modal .mbox').classList.add('wide');
  if(ICONS[IKEYS[gi]])$('#mT').insertAdjacentHTML('afterbegin',`<span class="bic mic" aria-hidden="true">${ICONS[IKEYS[gi]]}</span>`);
}
function refreshLabViews(){
  const visits=sortedLabVisits();
  renderUploads();
  ownLabReport=projectLabResults(visits.slice().reverse());
  refreshHomeData();
}
function removeLabAttachment(id){
  if(!id)return;
  if(files[id])URL.revokeObjectURL(files[id].url);
  delete files[id];
}
function confirmLabRemoval(title,description,action,remove){
  const row=document.activeElement?.closest('#upTable tr');
  const index=row?.sectionRowIndex??0;
  openModal(title,`<div class="lab-confirm">
    <p>${esc(description)}</p>
    <button class="btn danger" type="button" data-lab-confirm-delete>${action}</button>
    <button class="btn" type="button" data-mclose>Отмена</button>
  </div>`);
  $('#mB [data-lab-confirm-delete]').onclick=()=>{
    if(!remove())return;
    refreshLabViews();
    closeModal();
    const rows=[...document.querySelectorAll('#upTable tbody tr:not([hidden])')];
    const next=rows[Math.min(index,rows.length-1)]?.querySelector('.lab-row-open');
    (next||$('#filesAdd')).focus({preventScroll:true});
    toast(action==='Удалить анализ'?'Анализ удалён':'Бланк удалён');
  };
}
function deletePendingLab(upload){
  confirmLabRemoval('Удалить бланк?',`«${upload.src}» исчезнет из списка анализов.`,'Удалить бланк',()=>{
    if(!pending.includes(upload)||upload.st==='Проверено')return false;
    pending=pending.filter(item=>item!==upload);
    removeLabAttachment(upload.id);
    if(RSN[upload.id]){delete RSN[upload.id];saveRsn()}
    return true;
  });
}
function deleteSavedLab(visit){
  const description=`Сдача от ${labDate(visit.day)} · ${visit.source}. Результаты${visit.fileId?' и бланк':''} будут удалены. Они исчезнут из истории и графиков.`;
  confirmLabRemoval('Удалить анализ?',description,'Удалить анализ',()=>{
    const current=store.get('oh-lab-book',null);
    if(!current){toast('Не удалось прочитать сохранённые анализы');return false}
    const visits=current.visits.filter(record=>record.id!==visit.id);
    if(visits.length<current.visits.length&&!saveLabBook({...current,visits}))return false;
    if(visits.length===current.visits.length)labBook=current;
    if(!visits.some(record=>record.fileId===visit.fileId))removeLabAttachment(visit.fileId);
    if(RSN[visit.id]){delete RSN[visit.id];saveRsn()}
    return true;
  });
}
document.addEventListener('click',event=>{
  const target=event.target.closest('button');
  if(!target)return;
  if(target.matches('[data-lab-open]')){openLabEntry();return}
  if(target.matches('[data-lab-add]')){openAdd(Boolean(target.closest('#modal')));return}
  if(target.dataset.check||target.dataset.labDelete){
    const entry=pending.find(upload=>upload.id===(target.dataset.check||target.dataset.labDelete));
    if(!entry)return;
    if(target.dataset.labDelete)deletePendingLab(entry);else openLabEntry(entry);
    return;
  }
  if(target.dataset.labVisit||target.dataset.labDeleteVisit){
    const visit=labBook.visits.find(record=>record.id===(target.dataset.labVisit||target.dataset.labDeleteVisit));
    if(!visit)return;
    if(target.dataset.labDeleteVisit){deleteSavedLab(visit);return}
    openModal(`Анализ от ${labDate(visit.day)}`,`<div class="lab-record-detail">
      <p>${esc(visit.source)} · ${visit.fileId?'Из бланка':'Внесено вручную'}</p>
      ${labResultList(visit,true)}
      ${files[visit.fileId]?`<button type="button" class="btn" data-file="${visit.fileId}">Открыть бланк</button>`:''}
    </div>`);
  }
});
refreshLabViews();

/* Локальная демонстрация входа. */
const localSignInCode='123456';
function openLogin(note){
  loginCb=null;
  openChildModal('Демо-вход',`<form class="local-login" novalidate>
    ${note?`<p class="lnote">${esc(note)}</p>`:''}
    <p class="why">Укажите тестовый номер или почту. Сообщения не отправляются.</p>
    <div data-sign-in-method>
      <div class="opts" role="group" aria-label="Способ входа">
        <button class="opt" type="button" aria-pressed="true" data-sign-in="phone">По телефону</button>
        <button class="opt" type="button" aria-pressed="false" data-sign-in="email">По почте</button>
      </div>
      <label class="lab-field field"><span data-contact-label>Номер телефона</span>
        <input name="contact" type="tel" autocomplete="tel" placeholder="+7 (___) ___-__-__" required>
      </label>
    </div>
    <div data-sign-in-code hidden>
      <p data-code-destination></p>
      <label class="lab-field"><span data-code-label>Код из SMS</span>
        <input name="code" inputmode="numeric" autocomplete="one-time-code" maxlength="6" placeholder="000000">
      </label>
      <p class="why">Тестовый код — <b>${localSignInCode}</b>. Сообщения не отправляются.</p>
      <div class="local-login-links">
        <button class="link" type="button" data-resend-code>Получить код снова</button>
        <button class="link" type="button" data-edit-contact>Изменить номер</button>
      </div>
    </div>
    <p class="local-login-error" role="alert" hidden></p>
    <button class="btn pri" type="submit">Получить код</button>
  </form>`);
  const form=$('#mB .local-login');
  const contact=form.elements.contact, code=form.elements.code;
  const stepOne=form.querySelector('[data-sign-in-method]'),stepTwo=form.querySelector('[data-sign-in-code]');
  const submit=form.querySelector('[type="submit"]'), error=form.querySelector('[role="alert"]');
  let method='phone';
  function clearError(){
    error.hidden=true;
    contact.removeAttribute('aria-invalid');code.removeAttribute('aria-invalid');
  }
  function showError(field,message){
    error.textContent=message;error.hidden=false;
    field.setAttribute('aria-invalid','true');field.focus();
  }
  function setMethod(value){
    method=value;
    const phone=value==='phone';
    for(const button of form.querySelectorAll('[data-sign-in]'))button.setAttribute('aria-pressed',String(button.dataset.signIn===method));
    form.querySelector('[data-contact-label]').textContent=phone?'Номер телефона':'Электронная почта';
    form.querySelector('[data-code-label]').textContent=phone?'Код из SMS':'Код из письма';
    form.querySelector('[data-edit-contact]').textContent=phone?'Изменить номер':'Изменить почту';
    contact.type=phone?'tel':'email';
    contact.autocomplete=phone?'tel':'email';
    contact.placeholder=phone?'+7 (___) ___-__-__':'name@mail.ru';
    contact.value='';
    clearError();
    contact.focus();
  }
  form.addEventListener('input',event=>{
    if(event.target===contact&&method==='phone')maskAccountPhone(contact);
    clearError();
  });
  form.addEventListener('click',event=>{
    const choice=event.target.closest('[data-sign-in]');
    if(choice&&choice.dataset.signIn!==method)setMethod(choice.dataset.signIn);
    if(event.target.closest('[data-resend-code]')){
      code.value='';clearError();code.focus();toast('Тестовый код — '+localSignInCode);
    }
    if(event.target.closest('[data-edit-contact]')){
      stepOne.hidden=false;stepTwo.hidden=true;submit.textContent='Получить код';
      clearError();contact.focus();
    }
  });
  form.onsubmit=event=>{
    event.preventDefault();
    clearError();
    const value=contact.value.trim();
    if(stepTwo.hidden){
      const phoneDigits=value.replace(/\D/g,'');
      const valid=method==='phone'?/^(?:[78])?\d{10}$/.test(phoneDigits):contact.validity.valid;
      if(!valid){showError(contact,method==='phone'?'Проверьте номер телефона':'Проверьте адрес почты');return}
      form.querySelector('[data-code-destination]').textContent=method==='phone'?`Номер телефона: ${value}`:`Электронная почта: ${value}`;
      code.value='';stepOne.hidden=true;stepTwo.hidden=false;submit.textContent='Войти';code.focus();
      return;
    }
    if(code.value.trim()!==localSignInCode){showError(code,'Код не совпадает. Проверьте и введите ещё раз.');return}
    LOG=true;store.set('oh2-login',true);
    P[method==='phone'?'phone':'email']=value;
    store.set('oh2-profile',P);
    const callback=loginCb;loginCb=null;
    closeModal();updLogin();fillForm();toast('Демо-вход выполнен');startAfterLogin(callback);
  };
  contact.focus();
}

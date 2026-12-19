'use strict';
let info = {}, cat = 0, query = '';

function drawList() {
  const box = h('div');
  const fill = () => {
    const q = query.trim().toLowerCase();
    const rows = arr(info.jobs).filter((j) => j.has && (!cat || j.cat === cat) && (!q || (j.label + (j.title || '')).toLowerCase().includes(q)));
    box.replaceChildren(...(rows.length ? rows.map((j) => h('button', { class: 'card', onclick: () => openSheet(j.job) },
      h('div', { class: 'title' }, j.title || j.label), h('div', { class: 'sub' }, j.title ? j.label + '  ' : '', ago(j.updated)))) : [empty(T('まだ表がありません'))]));
  };
  const chips = h('div', { class: 'chips' }, [T('すべて'), ...arr(info.cats)].map((c, i) => h('button', { class: i === cat ? 'on' : '', onclick: () => { cat = i; go('list'); } }, c)));
  const search = h('input', { placeholder: T('さがす'), value: query, oninput: (e) => { query = e.target.value; fill(); } });
  fill();
  return [chips, h('div', { class: 'field' }, search), box];
}
async function openSheet(job) {
  const [d] = await call('sheet', job);
  if (!d) return toast(T('うまくいきませんでした'), true);
  const s = d.sheet;
  show([
    back(refresh),
    h('div', { class: 'row' }, h('div', { class: 'grow' }, h('div', { class: 'title' }, (s && s.title) || d.label), h('div', { class: 'sub' }, d.label)),
      d.edit && h('button', { class: 'small main', onclick: () => edit(d) }, T('書き換える'))),
    s && s.description && h('div', { class: 'body' }, s.description),
    s ? arr(s.sections).map((sec) => [h('h2', {}, sec.name), h('div', { class: 'card' }, arr(sec.items).map((it) => h('div', { class: 'row', style: 'padding:6px 0' },
      it.image && h('img', { src: it.image, referrerPolicy: 'no-referrer', style: 'width:52px;height:52px;object-fit:cover;border-radius:8px', onerror: (e) => e.target.remove() }),
      h('div', { class: 'grow' }, it.name, it.note && h('div', { class: 'sub' }, it.note)), h('b', {}, price(it.price)))))]) : empty(T('まだ表がありません')),
    s && h('p', { class: 'sub' }, fmt(T('更新: %s（%s）'), ago(d.updated), d.by || '-')),
  ]);
}
const price = (p) => /^\d+$/.test(p || '') ? money(p) : (p || '');

function edit(d) {
  const L = info.limits;
  const s = d.sheet ? JSON.parse(JSON.stringify(d.sheet)) : { title: d.label, description: '', sections: [] };
  s.sections = arr(s.sections).map((x) => ({ name: x.name, items: arr(x.items) }));
  const bind = (o, k, props) => h(k === 'description' ? 'textarea' : 'input', { ...props, value: o[k] || '', oninput: (e) => { o[k] = e.target.value; } });
  const box = h('div');
  const move = (list, i, by) => { const j = i + by; if (j < 0 || j >= list.length) return; [list[i], list[j]] = [list[j], list[i]]; draw(); };
  const tools = (list, i) => h('div', { class: 'actions' }, h('button', { class: 'small', onclick: () => move(list, i, -1) }, '▲'), h('button', { class: 'small', onclick: () => move(list, i, 1) }, '▼'),
    h('button', { class: 'small bad', onclick: () => { list.splice(i, 1); draw(); } }, T('消す')));
  const draw = () => box.replaceChildren(...s.sections.map((sec, i) => h('div', { class: 'card' },
    field(T('見出し'), bind(sec, 'name', { maxLength: L.section })), tools(s.sections, i),
    sec.items.map((it, n) => h('div', { style: 'border-top:1px solid var(--line);padding-top:8px' },
      h('div', { class: 'row' }, h('div', { class: 'grow' }, bind(it, 'name', { maxLength: L.item, placeholder: T('品名') })), h('div', { style: 'width:34%' }, bind(it, 'price', { maxLength: L.price, placeholder: T('値段') }))),
      h('div', { style: 'margin-top:6px' }, bind(it, 'note', { maxLength: L.note, placeholder: T('説明') })),
      h('div', { style: 'margin-top:6px' }, bind(it, 'image', { placeholder: T('画像のリンク（なくてもよい）') })), tools(sec.items, n))),
    h('button', { class: 'small', onclick: () => { sec.items.push({}); draw(); } }, T('＋ 品を足す')))));
  draw();
  const grade = h('input', { type: 'number', min: 0, max: 100, value: d.grade === undefined || d.grade === null ? '' : d.grade, placeholder: T('空ならボスだけ') });
  show([
    back(() => openSheet(d.job)),
    field(T('題名'), bind(s, 'title', { maxLength: L.title })), field(T('説明'), bind(s, 'description', { maxLength: L.description })), box,
    h('div', { class: 'actions' }, h('button', { onclick: () => { if (s.sections.length < L.sections) { s.sections.push({ name: '', items: [{}] }); draw(); } } }, T('＋ 見出しを足す')),
      button(T('保存する'), 'main', async () => { if (await act('save', d.job, s, d.updated || 0)) openSheet(d.job); })),
    h('div', { class: 'actions' }, button(T('前の版'), 'small', () => versions(d)),
      d.manage && d.sheet && sureButton(T('一覧から消す'), 'small bad', async () => { if (await act('remove', d.job)) refresh(); })),
    d.manage && h('div', { class: 'card' }, field(T('書き換えられる階級（この数字以上）'), grade), button(T('決める'), 'small', () => act('grade', d.job, grade.value === '' ? -1 : Number(grade.value)))),
  ]);
}
async function versions(d) {
  const rows = arr((await call('history', d.job))[0]);
  show([back(() => openSheet(d.job)), h('h2', {}, T('前の版')), rows.length ? rows.map((r) => h('div', { class: 'card row' }, h('span', { class: 'grow' }, `${ago(r.saved)}  ${r.saved_by || ''}`),
    sureButton(T('戻す'), 'small', async () => { if (await act('restore', d.job, r.id)) openSheet(d.job); }))) : empty(T('前の版はありません'))]);
}
function drawEdit() {
  const rows = arr(info.jobs).filter((j) => j.edit).sort((a, b) => Number(b.mine) - Number(a.mine));
  return rows.map((j) => h('button', { class: 'card', onclick: () => openSheet(j.job) }, h('div', { class: 'title' }, j.label), h('div', { class: 'sub' }, j.has ? ago(j.updated) : T('まだ表がありません'))));
}
async function refresh() {
  const [d] = await call('open');
  if (!d) return show(empty(T('うまくいきませんでした')));
  info = d;
  const canEdit = arr(d.jobs).some((j) => j.edit);
  setTabs([{ id: 'list', label: T('一覧'), draw: drawList }, ...(canEdit ? [{ id: 'edit', label: T('書き換える'), draw: drawEdit }] : [])]);
  go(tab === 'edit' && canEdit ? 'edit' : 'list');
}
boot(refresh);

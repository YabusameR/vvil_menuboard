'use strict';
// Shared helpers. Text always goes in through textContent, so player input cannot inject HTML
const RES = location.host.replace('cfx-nui-', '');
const PHONE = new URLSearchParams(location.search).get('mode') === 'phone';
const $ = (s) => document.querySelector(s);

function h(tag, props, ...kids) {
  const el = document.createElement(tag);
  for (const [k, v] of Object.entries(props || {})) {
    if (v === undefined || v === null || v === false) continue;
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k === 'class') el.className = v;
    else if (k in el && k !== 'list') el[k] = v;
    else el.setAttribute(k, v);
  }
  for (const c of kids.flat(Infinity)) if (c !== null && c !== undefined && c !== false) el.append(c);
  return el;
}
const fmt = (s, ...a) => s.replace(/%[ds]/g, () => a.shift());
const money = (n) => '$' + Number(n || 0).toLocaleString('en-US');
// Lua sends an empty table as [] or {}
const arr = (v) => Array.isArray(v) ? v : Object.values(v || {});

let toastTimer;
function toast(msg, bad) {
  const t = $('#toast');
  t.textContent = msg; t.className = 'toast' + (bad ? ' bad' : '');
  clearTimeout(toastTimer); toastTimer = setTimeout(() => t.classList.add('hidden'), 3500);
}
async function call(fn, ...args) {
  try {
    const r = await fetch(`https://${RES}/call`, { method: 'POST', headers: { 'Content-Type': 'application/json; charset=UTF-8' }, body: JSON.stringify({ fn, args }) });
    const d = await r.json();
    return d && d.ok ? [d.a, d.b] : [false, T('うまくいきませんでした')];
  } catch (e) { return [false, T('うまくいきませんでした')]; }
}
// For actions: shows the message and returns whether it worked
async function act(fn, ...args) {
  const [ok, msg] = await call(fn, ...args);
  if (msg) toast(msg, !ok);
  return !!ok;
}
// A button that cannot be pressed twice while it works
function button(label, cls, fn) {
  const b = h('button', { class: cls, onclick: async () => { b.disabled = true; try { await fn(); } finally { b.disabled = false; } } }, label);
  return b;
}
// Asks again in place, because confirm() does not work inside the phone
function sureButton(label, cls, fn) {
  let armed = false;
  const b = button(label, cls, async () => {
    if (!armed) { armed = true; b.textContent = T('もう一度押すと実行'); setTimeout(() => { armed = false; b.textContent = label; }, 3000); return; }
    armed = false; b.textContent = label; await fn();
  });
  return b;
}
const field = (label, input) => h('label', { class: 'field' }, h('span', {}, label), input);
const ago = (sec) => {
  const d = Math.max(0, Date.now() / 1000 - sec);
  return d < 3600 ? fmt(T('%d分前'), Math.floor(d / 60)) : d < 86400 ? fmt(T('%d時間前'), Math.floor(d / 3600)) : fmt(T('%d日前'), Math.floor(d / 86400));
};

let TABS = [], tab, drawing = 0;
function setTabs(list) { TABS = list; drawTabs(); }
function drawTabs() {
  $('#tabs').replaceChildren(...TABS.map((t) => h('button', { class: t.id === tab ? 'on' : '', onclick: () => go(t.id) }, t.label)));
}
async function go(id) {
  tab = id; drawTabs();
  const mine = ++drawing, t = TABS.find((x) => x.id === id);
  const els = await t.draw();
  if (mine === drawing) show(els);
}
function show(els) { $('#view').replaceChildren(...[els].flat(Infinity).filter(Boolean)); $('#view').scrollTop = 0; }
const back = (fn) => h('button', { class: 'back', onclick: fn }, '‹ ' + T('もどる'));
const empty = (text) => h('p', { class: 'empty' }, text);

function boot(start) {
  const open = () => { document.documentElement.lang = LANG; $('#title').textContent = T($('#title').dataset.t); $('#app').classList.remove('hidden'); start(); };
  const close = () => fetch(`https://${RES}/close`, { method: 'POST', body: '{}' }).catch(() => {});
  if (PHONE) { document.body.classList.add('phone'); open(); return; }
  $('#close').onclick = close;
  window.addEventListener('keydown', (e) => { if (e.key === 'Escape') close(); });
  window.addEventListener('message', (e) => {
    const d = e.data || {};
    if (d.type === 'open') { LANG = d.lang || LANG; open(); } else if (d.type === 'close') $('#app').classList.add('hidden');
  });
}

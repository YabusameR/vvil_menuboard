'use strict';
// Text on the screen. The Japanese text is the key
const TEXT = { en: {
  "うまくいきませんでした": "Something went wrong",
  "もう一度押すと実行": "Press again to confirm",
  "%d分前": "%d min ago",
  "%d時間前": "%d h ago",
  "%d日前": "%d days ago",
  "もどる": "Back",
  "まだ表がありません": "Nothing here yet",
  "すべて": "All",
  "さがす": "Search",
  "書き換える": "Edit",
  "更新: %s（%s）": "Updated %s (%s)",
  "消す": "Delete",
  "見出し": "Heading",
  "品名": "Item",
  "値段": "Price",
  "説明": "Description",
  "画像のリンク（なくてもよい）": "Image link (optional)",
  "＋ 品を足す": "+ Add an item",
  "空ならボスだけ": "Empty: bosses only",
  "題名": "Title",
  "＋ 見出しを足す": "+ Add a heading",
  "保存する": "Save",
  "前の版": "Earlier versions",
  "一覧から消す": "Remove from the list",
  "書き換えられる階級（この数字以上）": "Lowest grade that can edit",
  "決める": "Save",
  "戻す": "Restore",
  "前の版はありません": "No earlier versions",
  "一覧": "All menus",
  "メニュー表": "Menus"
} };
let LANG = new URLSearchParams(location.search).get('lang') || 'ja';
function T(s) { const d = TEXT[LANG]; return d && d[s] !== undefined ? d[s] : s; }

# vvil_menuboard

お店のメニュー・料金表・罰金表を、職業ごとに作って、だれでも見られるスマホのアプリです。

[English](#english)

## できること

- ボスがアプリの中で書き換える。階級を決めて任せることもできる
- 見出し、品、値段、説明、画像
- 20個前までの版に戻せる
- ほかの人が先に書き換えていたら、上書きを止める

## 必要なもの

- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)
- qbx_core / qb-core / es_extended のどれか（自動で見分けます）
- sky_phone（スマホで使うときだけ。なくてもコマンドで開けます）

## 入れ方

1. `vvil_menuboard` フォルダを `resources` に入れます
2. `server.cfg` に `ensure vvil_menuboard` を足します（上の必要なものより後）
3. `config.lua` で言語（`Config.Locale = 'ja'`）と設定を変えます

データベースの表は、はじめて動かしたときに自動で作られます。

## コマンド

| コマンド | 内容 |
| --- | --- |
| `/menuboard` | 窓で開く |

## 状態

サーバー側の計算は自動テストで確かめました。ゲームの中での動作確認は、これからです。

## もとにしたもの

[FiveTownJP](https://github.com/FiveTownJP) の ft_menuboard の機能を参考に、コードは新しく書きました。

## English

A phone app with menus, price lists and fines for every job. Everyone can read them.

### Features

- Bosses edit in the app and can allow lower grades to edit
- Headings, items, prices, notes and images
- Restore any of the last 20 versions
- Refuses to overwrite a change someone else just made

### Requirements

- [ox_lib](https://github.com/overextended/ox_lib)
- [oxmysql](https://github.com/overextended/oxmysql)
- qbx_core, qb-core or es_extended (detected automatically)
- sky_phone (only for the phone app; the command works without it)

### Installation

1. Put the `vvil_menuboard` folder in `resources`
2. Add `ensure vvil_menuboard` to `server.cfg`, after the requirements
3. Set the language (`Config.Locale`) and options in `config.lua`

Database tables are created on first start.

### Commands

| Command | What it does |
| --- | --- |
| `/menuboard` | Open as a window |

### Status

Server logic is covered by automated tests. It has not been tested in game yet.

### Credits

Inspired by the features of ft_menuboard by [FiveTownJP](https://github.com/FiveTownJP). The code was written from scratch.

### License

MIT

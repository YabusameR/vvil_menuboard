fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'vvil_menuboard'
description 'A phone app with menus and price lists of every job, edited in game by the boss'
author 'Virtual Village'
version '1.0.0'
repository 'https://github.com/YabusameR/vvil_menuboard'

shared_scripts { '@ox_lib/init.lua', 'config.lua', 'locales.lua' }
client_script 'client.lua'
server_scripts { '@oxmysql/lib/MySQL.lua', 'bridge.lua', 'server.lua' }

ui_page 'html/index.html'
files { 'html/index.html', 'html/style.css', 'html/locales.js', 'html/ui.js', 'html/app.js', 'html/icon.svg' }

dependencies { 'ox_lib', 'oxmysql' }

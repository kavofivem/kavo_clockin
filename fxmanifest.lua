fx_version 'cerulean'
game 'gta5'

author 'kavofivem'
description 'Clock In System - Time Management'
version '1.0.0'

lua54 'yes'

shared_scripts {
    'config.lua'
}

client_scripts {
    'client/client.lua'
}

server_scripts {
    'server/server.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/script.js'
}

ui_page 'html/index.html'

dependencies {
    '/server:7290',
    '/onesync'
}

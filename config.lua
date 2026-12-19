Config = {}

-- 'en' or 'ja'
Config.Locale = 'en'

Config.App = {
    phone = true,                -- add the app to sky_phone
    command = 'menuboard',       -- also opens as a window. false to turn off
    name = 'Menus',
    description = 'Menus, price lists and fines of every shop and job',
    category = 'business',
    calls = { open = true, sheet = true, save = true, grade = true, history = true, restore = true, remove = true },
}

-- ACE permission that can edit every sheet
Config.AdminAce = 'command'

Config.HiddenJobs = { unemployed = true }

-- First match wins. Match by job name or job type. Everything else goes to OtherCategory
Config.Categories = {
    { label = 'Police & EMS', types = { 'leo', 'ems' } },
    { label = 'Mechanics', types = { 'mechanic' } },
    { label = 'Vehicles', jobs = { 'cardealer', 'taxi', 'bus', 'trucker', 'tow' } },
    { label = 'Real estate', types = { 'realestate' } },
}
Config.OtherCategory = 'Other'

Config.Limits = { title = 40, description = 300, sections = 12, section = 30, items = 200, item = 40, price = 16, note = 120, history = 20 }
Config.SaveCooldown = 3

-- Images must be https links on one of these sites
Config.ImageHosts = { 'ibb.co', 'fivemanage.com', 'fmfile.com', 'discordapp.com', 'discordapp.net', 'r2.qbox.re' }

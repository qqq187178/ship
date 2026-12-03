--前后端奖励格式映射表
local rewardForm = {
    ctoserver = {u = 'userinfo', p = 'props', e = 'accessory', h = 'hero', r = 'alien', a = 'head', t = 'title', w = 'weapon', f = 'equip', m = 'userarena', n = 'userexpedition', se = 'sequip', am = 'armor', pl = 'plane', ac = 'active', l = 'limit', at = 'aitroops', rg = 'rebel', sk = 'tankskin', as = 'airship', o = 'troops', rc = 'rcenter', b = 'exterior', pi = 'imporve', me = "memoir", ct = "crazytank", ce = 'ctequip', cm = 'ctmount', pe = 'crazypet'}, --前端转后端
    stoclient = {userinfo = 'u', props = 'p', accessory = 'e', hero = 'h', alien = 'r', head = 'a', title = 't', weapon = 'w', equip = 'f', userarena = 'm', userexpedition = 'n', sequip = 'se', armor = 'am', plane = 'pl', active = 'ac', limit = 'l', aitroops = 'at', rebel = 'rg', tankskin = 'sk', airship = 'as', troops = 'o', rcenter = 'rc', exterior = 'b', improve = 'pi', memoir = "me", crazytank = 'ct', ctequip = 'ce', ctmount = 'cm', crazypet = 'pe'}, --后端转前端
}

return rewardForm

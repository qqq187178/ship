-- local crazytankVo = require "luascript/script/game/gamemodel/crazytank/crazytankVo"
local crazytankActiveVo = require "luascript/script/game/gamemodel/crazytank/crazytankActiveVo"
local crazytankMineVoApi = require "luascript/script/game/gamemodel/crazytank/crazytankMineVoApi"
local CTB_Tank_BattleCfg = G_requireLua("game/scene/crazytank/CTB_Tank_BattleCfg")
G_requireLua("config/gameconfig/crazyfCfg")
G_requireLua("config/gameconfig/crazyhCfg")

crazytankVoApi = {
    eindex = {a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7, h = 8, i = 9, j = 10, k = 11, l = 12},
    ecolor = {ccc3(235, 235, 235), ccc3(1, 255, 240), ccc3(103, 184, 255), ccc3(179, 103, 255), ccc3(255, 255, 130), ccc3(255, 214, 30), ccc3(255, 71, 71), ccc3(115, 255, 255), ccc3(255, 130, 255)},
    attributesKeySort = {"spd", "hp", "atk", "def", "bs", "ca", "da", "dg", "cr", "vt", "abs", "aca", "ada", "adg", "acr", "avt",  "hpa", "ata"},
    attributesIndex = {spd = 1, hp = 2, atk = 3, def = 4, bs = 5, ca = 6, da = 7, dg = 8, cr = 9, vt = 10, abs = 11, aca = 12, ada = 13, adg = 14, acr = 15, avt = 16,  hpa = 21, ata = 22},
    auto = {ew = 1, eq = 1, con = {{0, 0, 0}, {0, 0, 0}}, heq = 0, bn = 1, tz = 0},
    savedata = {ew = 1},
    task = {},
    attributes = {},
    allShowedDialogTb = {},
    allShowedDialogCount = 0,
    isInCrazytankGame = false,
    battlePassOpenTime = 0, --关卡战令的开启时间
    isAuto = false, --是否自动开箱子
    isBoxOpening = false, --是否箱子在开启过程中，特效播放中
    newBoxNum = 0,
    oldExtraAwardPic = nil,
    chatType = 5000,
}

function crazytankVoApi:isOpen()
    return true -- (base.ctk and (tonumber(base.ctk) == 1))
end

function crazytankVoApi:getVo()
    if not self.vo then
        -- self.vo = crazytankVo:create()
        self.vo = activityVoApi:getActivityVo("kxz")
    end
    return self.vo
end

function crazytankVoApi:getActiveVo()
    if not self.activeVo then
        self.activeVo = crazytankActiveVo:create()
    end
    self.activeVo:getLevel()
    return self.activeVo
end

function crazytankVoApi:getCfg()
    G_requireLua("config/gameconfig/crazytank")
    return crazytankCfg
end

function crazytankVoApi:getTowerCfg()
    return G_requireLua("config/gameconfig/crazytower")
end

function crazytankVoApi:getActivityCfg()
    G_requireLua("config/gameconfig/crazyactivity")
    return crazyactivityCfg
end

function crazytankVoApi:getBossCfg()
    return G_requireLua("config/gameconfig/crazyboss")
end

function crazytankVoApi:getAllianceCfg()
    return G_requireLua("config/gameconfig/crazycorps")
end

function crazytankVoApi:formatData(data)
    local vo = self:getVo()
    vo:updateSpecialData(data)
end

function crazytankVoApi:formatTowerData(data)
    local vo = self:getVo()
    vo:refreshTower(data)
end


function crazytankVoApi:showMainDialog()
    if self:getAcEndTime() then
        G_showTipsDialog(getlocal("activity_over"))
        do return end
    end
    require "luascript/script/game/scene/scene/crazytankScene"
	require "luascript/script/game/gamemodel/crazytank/crazytankVoApi"
	require "luascript/script/game/gamemodel/crazytank/crazytankMath"
	require "luascript/script/game/newguid/crazyTankGuideMgr"
	require "luascript/script/config/gameconfig/crazyTankGuideCfg"
	require "luascript/script/componet/LabelTTFWithOutline"
	require "luascript/script/componet/LabelTTFWrapWithOutline"

    local cfg = self:getCfg()
    if not cfg then
        return 
    end

	if playerVoApi:getPlayerLevel() < cfg.levelLimit then
		-- G_showTipsDialog("指挥官等级不足，暂未开放")
		return
	end

	crazytankVoApi:sockRequest("get", {}, function ( ... )
		crazyTankGuideMgr:init()
		crazytankScene:setShow()
	end)
end
--竞技场数据
function crazytankVoApi:formatArenaData(data, rankPageId)
    if data.ranklist and rankPageId then --排行信息
        if rankPageId == 1 then
            self.arenaRankList = data.ranklist
        else
            local num = #self.arenaRankList
            local pageId = math.floor(num / 10)
            local addr = #data.ranklist
            local startId
            if pageId == rankPageId then
                startId = pageId - 1
            elseif rankPageId > pageId then
                startId = pageId
            end
            if startId ~= nil then
                for k = 1, addr do
                    self.arenaRankList[startId * 10 + k] = data.ranklist[k]
                end
            end
        end
    end
    if data.list then --自己的攻击列表
        self.arenaAttackList = data.list
    end
    if data.protect then --被频繁打的话有保护时间
        self.customArenaProtectTime = data.protect
    end
    if data.log then --被攻击日志
        self.arenaBeAttackedLog = data.log
    end
    if data.rank then --当前排名
        self.customArenaRank = data.rank
    end
    if data.weekrank then --周排名
        self.customArenaWeekRank = data.weekrank
    end
    if data.dayrank then --日排行
        self.customArenaDayRank = data.dayrank
    end
    if data.point then --奖杯数
        self.customArenaPoint = data.point
    end
    if data.win then --累计胜场次数
        self.customArenaWinCount = data.win
    end
end

--巅峰竞技场数据
function crazytankVoApi:formatKuafuArenaData(data)
    if data.ranklist then --排行信息
        self.arenaRankList = data.ranklist
    end
    if data.list then --自己的攻击列表
        self.arenaAttackList = data.list
    end
    if data.protect then --被频繁打的话有保护时间
        self.advanceArenaProtectTime = data.protect
    end
    if data.log then --被攻击日志
        self.arenaBeAttackedLog = data.log
    end
    if data.rank then --当前排名
        self.advanceArenaRank = data.rank
    end
    if data.weekrank then --周排名
        self.advanceArenaWeekRank = data.weekrank
    end
    if data.dayrank then --日排行
        self.advanceArenaDayRank = data.dayrank
    end
    if data.point then --奖杯数
        self.advanceArenaPoint = data.point
    end
    if data.win then --累计胜场次数
        self.advanceArenaWinCount = data.win
    end
    if data.index then --分区号，GM设置服务器分组
        self.roomid = data.index
    end
    if data.address then --跨服地址
        self.kfhost = data.address[1]
        self.kfport = data.address[2]
    end
    if data.p30 then --巅峰竞技场挑战券
        self.p30 = data.p30
    end
end

function crazytankVoApi:sockRequest(cmd, args, callback, waiting, errorCallback)
    local isNetWaiting = true
    if waiting == false then
        isNetWaiting = false
    end
    if cmd == "box.lottery" or cmd == "equip.use" then
        isNetWaiting = false
    end
    
    local vo = self:getVo()
    local level, boxlv = vo.level, vo.boxlv

    socketHelper:sendReq(string.format("crazytank.%s", cmd), args, function (fn, data)

        local ret, sData = base:checkServerData(data)

        if ret then
            local data = {}
            if sData.data.crazytank then
                self:formatData(sData.data.crazytank)
                if sData.data.crazytank.active then
                    self:updateActiveData(sData.data)
                end
            end
            if sData.data.kxz then
                self:formatData(sData.data.kxz)
            end
            if sData.data.crazywk then
                local vo = crazytankMineVoApi:getVo()
                vo:updateSpecialData(sData.data.crazywk)
            end
            if sData.data.war then
                self.battlePassOpenTime = sData.data.war
            end
            if sData.data.crazyarena then
                if cmd == "arena.get" then
                    self:formatArenaData(sData.data.crazyarena, args.page)
                else
                    self:formatArenaData(sData.data.crazyarena)
                end
            elseif sData.data.crazykarena then
                self:formatKuafuArenaData(sData.data.crazykarena)
            end
            if sData.data.crazytower then
                self:formatTowerData(sData.data.crazytower)
            end

            if callback then
                if cmd == "arena.rankreward" then
                    if args.method == 1 then
                        self.customArenaDayRank = 0
                    elseif args.method == 2 then
                        self.customArenaWeekRank = 0
                    end
                end
                callback(sData.data)
            end
            if self:isTaskChanged() then
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "task.changed"})
            end
            if cmd == "wing.upgrade" then
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "airship.refresh"})
            elseif cmd == "active.mine" then
                G_dadian2("crazytank_xb_num", 1)
            elseif cmd == "equip.viewreward" then
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
            end

            local vo = self:getVo()
            if vo.level > level then
                self:sendLevelUpgradeTrackEvent(vo.level)
            end
            if vo.boxlv > boxlv then
                self:sendBoxLevelUpgradeTrackEvent(vo.boxlv)
            end
        else    -- 竞技场保护期
            if sData and sData.ret == -5004 then
                if sData.data.crazykarena then
                    self:formatKuafuArenaData(sData.data.crazykarena)
                end
            end
            if errorCallback and type(errorCallback) == "function" then
                errorCallback()
            end
        end
    end, isNetWaiting)
end

function crazytankVoApi:openMainDialog(layerNum, moveEndCallBack)
    local crazytankDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankDialog")
    local td = crazytankDialog:create(layerNum)
    local titleStr = getlocal("crazytank_title")
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, titleStr, true, layerNum, false, moveEndCallBack, 1, true)
    sceneGame:addChild(dialog, layerNum)
end

-- function crazytankVoApi:showMainDialog(layerNum, moveEndCallBack)
--     if not self:isOpen(true) then
--         do return end
--     end

--     self:sockRequest("get", {}, function ()
--         self:openMainDialog(layerNum, moveEndCallBack)
--     end)
-- end

function crazytankVoApi:getEquipIndexById(eId)
    local etype = string.sub(eId, 1, 1)
    return string.format("e%d", tonumber(self.eindex[etype]))
end

function crazytankVoApi:getEquipPic(eId)
    return string.format("crazytank_equip_%s.png", self:getCfg().eqlsit2[eId].icon)
end

function crazytankVoApi:getEquipQuality(eId)
    return self:getCfg().eqlsit2[eId].q
end

function crazytankVoApi:getEquipNameAndColor(eId, eQuality)
    local s1 = getlocal(string.format("crazytank_ep%s_name", self:getEquipIndexById(eId)))
    local s2 = getlocal(string.format("crazytank_equip_color%d", eQuality))
    local name = getlocal("crazytank_equip_name", {s2, s1})
    local color = self.ecolor[eQuality]
    return name, color
end

function crazytankVoApi:getAttributeDesc(attrikey)
    return getlocal(string.format("crazytank_propertydesc_%s", attrikey))
end

function crazytankVoApi:getAttributeSimpleDesc(attrikey)
    return getlocal(string.format("crazytank_simpledesc_%s", attrikey))
end

function crazytankVoApi:getEquipIcon(eId, eLevel, eQuality, callback)
    local iconBg = LuaCCSprite:createWithSpriteFrameName(string.format("crazytank_eq%d.png", eQuality), function (...)

        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end

        if callback and type(callback) == "function" then
            callback()
        end

    end)

    local eq = self:getCfg().eqlsit2[eId]
    G_addSp(iconBg, getCenterPoint(iconBg), string.format("crazytank_equip_%s.png", eq.icon), {anchorCcp = Anchor.MiddleCenter, noTouch = true, scale = 0.4})

    --屏蔽星星
    -- local starBg = G_addSp(iconBg, ccp(G_getW(iconBg) - 4, G_getH(iconBg) - 4), "crazytank_starbg.png", {anchorCcp = Anchor.UpperRight, noTouch = true})
    -- for k = 1, eq.s do
    --     G_addSp(starBg, ccp(G_getW(starBg) - 6.5 - (k - 1) * (13 + 1), G_getH(starBg) * 0.5), "crazytank_star.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true})
    -- end

    if eLevel and eLevel > 0 then
        local equipLevelLb = LabelTTFWithOutline:create(getlocal("fightLevel", {eLevel}), 16, false, G_ColorWhite, G_ColorBlack)
        equipLevelLb:setAnchorPoint(ccp(0.5, 0))
        equipLevelLb:setPosition(ccp(G_getW(iconBg) * 0.5, 5))
        iconBg:addChild(equipLevelLb,1)
    end

    return iconBg
end

function crazytankVoApi:getAttributes(ctvo, battletype)
    local cfg = self:getCfg()
    local all = G_clone(cfg.roleproperties)

    local vo = nil
    if ctvo then
        vo = ctvo
    else
        vo = self.vo
    end
    -- 这里是*(1+v)
    local ecsxattr = {bsp = 1, cap = 1, dap = 1, dgp = 1, crp = 1, vtp = 1, sxp = 2, spdp = 1}
    local mapattr = {bsp = "bs", cap = "ca", dap = "da", dgp = "dg", crp = "cr", vtp = "vt", spdp = "spd"}

    for k, v in pairs(vo.used) do
        local va = v[4] or {}

        local attr = {}
        attr['spd'] = (attr['spd'] or 0) + (va[1] or 0)
        attr['hp'] = (attr['hp'] or 0) + (va[2] or 0)
        attr['atk'] = (attr['atk'] or 0) + (va[3] or 0)
        attr['def'] = (attr['def'] or 0) + (va[4] or 0)

        if va[5] and next(va[5]) then
            for pk, pv in pairs(va[5]) do
                attr[pv[1]] = (attr[pv[1]] or 0) + pv[2]
            end
        end

        -- -- 附魔
        -- if v[5] and type(v[5]) == "table" then
        --     if v[5][3] and v[5][3] > base.serverTime then
        --         local lvl = v[5][1]
        --         local eindex = tonumber(RemoveFirstChar(k))
        --         if cfg.ecsx[eindex] then
        --             local atr = cfg.ecsx[eindex].sxtpye
        --             local val = 0
        --             if cfg.ecsx[eindex].lvsx[lvl + 1] then
        --                 val = val + cfg.ecsx[eindex].lvsx[lvl + 1]
        --             else
        --                 val = val + cfg.ecsx[eindex].lvsx[#cfg.ecsx[eindex].lvsx]
        --             end
        --             if val > 0 then
        --                 local akey = mapattr[atr] or atr
        --                 if ecsxattr[atr] == 1 then
        --                     attr[akey] = (attr[akey] or 0) * (1 + val)
        --                 else
        --                     if ecsxattr[atr] == 2 then
        --                         attr['hp'] = attr['hp'] * (1 + val)
        --                         attr['atk'] = attr['atk'] * (1 + val)
        --                         attr['def'] = attr['def'] * (1 + val)
        --                     else
        --                         attr[akey] = (attr[akey] or 0) + val
        --                     end
        --                 end
        --             end
        --         end
        --     end
        -- end

        for ak, av in pairs(attr) do
            all[ak] = (all[ak] or 0) + av
        end
    end

    -- 翅膀的加成
    local wing = vo.wing or {0, 0, 1, 0, {}}
    if wing and vo.level >= cfg.wingunlock then
        local plvl = wing[1] or 0
        local pexp = wing[2] or 0
        local wingstage = cfg.wingstage --需要plvl >0
        if plvl > 0 then
            for k, v in pairs(wingstage) do
                local atr = v.sxtpye
                local val = v.stagesx[plvl] or v.stagesx[#v.stagesx]
                all[atr] = (all[atr] or 0) + val
            end
        end
        --等级加成
        local winglvsx = cfg.winglvsx
        local level = self:getAirshipLevel(pexp)
        for k, v in pairs(winglvsx) do
            all[k] = (all[k] or 0) + v.itxs + (v.lvsx * level)
        end
        --类型加成
        local ptype = wing[4] or 1
        local wingtype = cfg.wingtype
        if wingtype[ptype] then
            local atr = wingtype[ptype].extra
            local val = 0
            if wingtype[ptype].stagesx[plvl + 1] then
                val = wingtype[ptype].stagesx[plvl + 1]
            else
                val = wingtype[ptype].stagesx[#wingtype[ptype].stagesx]
            end
            all[atr] = (all[atr] or 0) + val
        end
        -- 赋能
        -- local power = wing[3] or {}
        -- local wingfnsx = cfg.wingfnsx
        -- for k, v in pairs(power) do
        --     if v > 0 then
        --         if wingfnsx[k] then
        --             local atr = wingfnsx[k].sxtype
        --             local val = wingfnsx[k].num * v
        --             all[atr] = (all[atr] or 0) + val
        --         end
        --     end
        -- end
    end

    --试炼之塔加成（演武）
    local crazytowercfg = self:getTowerCfg()
    local initAttr = {hp = 1, atk = 1, def = 1}
    local mAttr = {}
    local crazytower = vo.crazytower or {}
    if battletype == 3 and crazytower.info and crazytower.info.ubuff then
        local towerbuff = crazytowercfg.towerbuff
        -- for k, v in pairs(crazytower.info.ubuff) do
        --     if next(v) then
        --         if crazytowercfg[v[1]] then
        --             local atr = crazytowercfg[v[1]].buff
        --             local buffval = crazytowercfg[v[1]].buffvalue
        --             attri[atr] = (attri[atr] or 0) + buffval * (v[2] or 0)
        --         end
        --     end
        -- end
    end
    if crazytower.attr and type(crazytower.attr) == "table" and next(crazytower.attr) then
        local tallvl = 0
        local sysfight = crazytowercfg.sysfight
        local sysfightvalue = crazytowercfg.sysfightvalue
        local sysfightitl = crazytowercfg.sysfightitl
        local syslist = crazytowercfg.syslist

        -- 属性算法不是+的
        for k, v in pairs(crazytower.attr.list or {}) do
            if v > 0 then
                local buff = syslist[k]
                for atk, atr in pairs(buff.sx) do
                    if initAttr[atr] == 1 then
                        mAttr[atr] = (mAttr[atr] or 0) + buff.extranum[1] * v
                    else
                        all[atr] = (all[atr] or 0) + buff.extranum[1] * v
                    end
                end
            end
            tallvl = tallvl + v
        end
        if tallvl > 0 then
            if sysfight[crazytower.attr.fid] then
                local atr = sysfight[crazytower.attr.fid]
                all[atr] = (all[atr] or 0) + (sysfightvalue * tallvl + sysfightitl)
            end
        end
    end

    -- --军衔属性关联
    -- local info = vo.info or {}
    -- if type(info['bkattr']) == "table" then
    --     if info['bkattr'][1] then
    --         if info['bkattr'][1] then
    --             for k, v in pairs(info['bkattr'][1] or {}) do
    --                 all[k] = (all[k] or 0) + v
    --             end
    --         end
    --     end
    -- end

    -- --终身卡加成
    -- if vo.active and vo.active.lc and vo.active.lc[1] == 1 then
    --     local func2 = cfg.func2
    --     for k, v in pairs(func2.sx) do
    --         all[v] = all[v] + func2.sxvalue[k]
    --     end
    -- end

    -- --挖矿加成
    -- local mineTb = crazytankMineVoApi:getAddAttTb()
    -- for k, v in pairs(mineTb) do
    --     if all[k] then
    --         all[k] = all[k] + v
    --     end
    -- end

    -- -- 坐骑加成(坐骑加成永远放在最后面。。。)
    -- if self:isFuncOpen(12, vo) and type(vo.mount) == "table" and vo.level >= cfg.mountunlock and vo.mount.m then
    --     local useid = vo.mount.u or 1
    --     local mountslvup = cfg.mountslvup
    --     local mountjcsx = cfg.mountjcsx
    --     local mountslist = cfg.mountslist
    --     local mattr = {}
    --     if vo.mount.m[useid] then
    --         local mid = vo.mount.m[useid][1]
    --         local mlvl = vo.mount.m[useid][2]
    --         local eattr = vo.mount.m[useid][3] or {}
    --         if mountslist[mid] then
    --             local plvl = mountslist[mid].ra
    --             local extra = mountslist[mid].extra
    --             local extranum = mountslist[mid].extranum
    --             local itxs = mountslvup[plvl].itxs
    --             local lvsx = mountslvup[plvl].lvsx
    --             local val = itxs + mlvl * lvsx
    --             local extraflag = false
    --             for k, v in pairs(mountjcsx) do
    --                 mattr[v] = val
    --                 if extra == v then
    --                     extraflag = true
    --                     mattr[v] = val + extranum
    --                 end
    --                 if initAttr[v] == 1 then
    --                     mAttr[v] = (mAttr[v] or 0) + mattr[v]
    --                 else
    --                     all[v] = (all[v] or 0) * (1 + mattr[v])
    --                 end
    --             end
    --             if extraflag == false then
    --                 all[extra] = (all[extra] or 0) + extranum
    --             end
    --         end
    --         if next(eattr) then
    --             for k, v in pairs(eattr) do
    --                 all[k] = (all[k] or 0) + v
    --             end
    --         end
    --     end
        
    --     -- 羁绊的算法
    --     if vo.mount.t then
    --         local mountspartner = cfg.mountspartner
    --         for k, v in pairs(vo.mount.t) do
    --             local flag = true
    --             local tallvl = 0
    --             for pk, pv in pairs(v) do
    --                 if pv <= 0 then
    --                     flag = false
    --                     break
    --                 else
    --                     tallvl = tallvl + vo.mount.m[pv][2]
    --                 end
    --             end
    --             if flag == true then
    --                 local index = tonumber(string.sub(k, 2))
    --                 if mountspartner[index] then
    --                     local sxkey = 1
    --                     if tallvl > 0 then
    --                         for sk, sv in pairs(mountspartner[index].lv) do
    --                             if tallvl >= sv  then
    --                                 sxkey = sk
    --                             end
    --                         end
    --                     end
    --                     for sxk, atr in pairs(mountspartner[index].sx) do
    --                         local  attrval = mountspartner[index].sxvalue[sxk][sxkey]
    --                         if initAttr[atr] == 1 then
    --                             mAttr[atr] = (mAttr[atr] or 0) + attrval
    --                         else
    --                             if atr == "igr" then --特殊属性加的多
    --                                 local igrattrs = {'abs', 'aca', 'ada', 'adg', 'acr', 'avt'}
    --                                 for igk, igv in pairs(igrattrs) do
    --                                     all[igv] = all[igv] + attrval
    --                                 end
    --                             else
    --                                 all[atr] = all[atr] + attrval
    --                             end
    --                         end
    --                     end
    --                 end
    --             end
    --         end
    --     end
    -- end
    
    --攻防血的算法特殊
    if mAttr then
        for atr, v in pairs(mAttr) do
            all[atr] = (all[atr] or 0) * (1 + v)
        end
    end

    if not ctvo then
        self.attributes = all
    end

    return all
end

function crazytankVoApi:equipCompare(e1, e2)
    local up_num = 0
    local up = {}
    local ishasUp = nil--不能有小于的 最少要有一个大于的
    if (not e2) or (not next(e2)) then
        up_num = 4
        up = {1, 1, 1, 1}
    else
        for k = 1, 4 do
            up[k] = 0
            if e1[4][k] > e2[4][k] then
                up_num = up_num + 1
                up[k] = 1
                if ishasUp == nil then
                    ishasUp = true
                end
            elseif e1[4][k] < e2[4][k] then
                up[k] = -1
                ishasUp = false
            end
        end
    end
    return ishasUp and true or false, up
    -- return (up_num >= 4) and true or false, up
end

function crazytankVoApi:isHasLastLotteryEquip()
    local vo = self:getVo()
    if vo.lastlottery and next(vo.lastlottery) then
        return true
    end
    return false
end

function crazytankVoApi:formatAttributeValue(ek, ev)
    if ek == "spd" or ek == "hp" or ek == "atk" or ek == "def" or ek == "mu" or ek == "dl" then
        return math.floor(ev)
    else
        if ev == 0 then
            return "0%"
        end
        return string.format("%.2f%%", ev * 100)
    end
end

function crazytankVoApi:getItemIcon(itype, ikey, callback)
    local bgname = self:getItemBgname(itype, ikey)
    local pic = self:getItemPic(itype, ikey)
    local iconBg = LuaCCSprite:createWithSpriteFrameName(bgname, function (...)
        if callback and type(callback) == "function" then
            callback()
        end
    end)
    
    local icon = CCSprite:createWithSpriteFrameName(pic)
    icon:setPosition(getCenterPoint(iconBg))
    icon:setScale((G_getW(iconBg) - 10) / G_getW(icon))
    iconBg:addChild(icon)

    return iconBg
end

function crazytankVoApi:getPropSimpleIcon(pid, callback)
    local icon = LuaCCSprite:createWithSpriteFrameName(self:getPropPic(pid), function (...)
        if callback and type(callback) == "function" then
            callback()
        end
    end)

    return icon
end

function crazytankVoApi:getPropPic(pid)
    
    return string.format("commonPropIcon_crazytank_%s.png", pid)
    -- return string.format("crazytank_p30.png")
end

function crazytankVoApi:getPropNum(pid)
    -- if pid == "p30" then
    --     return self.p30 or 0
    -- end
    local vo = self:getVo()
    if vo[pid] then
        return vo[pid] or 0
    end
    return 0
end

function crazytankVoApi:getResourceNum(rid)
    if rid == "gems" then
        return playerVoApi:getGems()
    end
    local vo = self:getVo()
    if vo and vo[rid] then
        return vo[rid]
    end
    return 0
end

--附魔消耗
function crazytankVoApi:getFumoCost(fumoIndex, fumoLv)
    local cfg = self:getCfg()
    local r1 = cfg.eccost[fumoLv].r1
    local cost = {}
    for k, v in pairs(cfg.eccost[fumoLv]) do
        if k ~= "r1" then
            if type(v) == "table" then
                if v[fumoIndex] > 0 then
                    cost[k] = v[fumoIndex]
                end
            elseif v > 0 then
                cost[k] = v
            end
        end
    end
    return r1, cost
end

--附魔数据
function crazytankVoApi:getFumoData(fumoIndex, ctvo)
    local vo = nil
    if ctvo then
        vo = ctvo
    else
        vo = self:getVo()
    end
    local eindex = string.format("e%d", fumoIndex)
    if vo.used[eindex] then
        return vo.used[eindex][5] or {}
    end
    return {}
end

function crazytankVoApi:getFumoNum()
    local num = 0
    local vo = self:getVo()
    for k, v in pairs(vo.used) do
        if v and v[5] and v[5][3] and v[5][3] > base.serverTime then
            num = num + 1
        end
    end
    return num
end

function crazytankVoApi:getTreasureBoxAutoLotterySettings()
    local str = CCUserDefault:sharedUserDefault():getStringForKey(string.format("crazytank@autolottery@%s", tostring(playerVoApi:getUid())))
    if str ~= "" then
        self.auto = G_Json.decode(str)
    end

    return self.auto
end

function crazytankVoApi:setTreasureBoxAutoLotterySettings(settings)
    local str = G_Json.encode(settings)
    CCUserDefault:sharedUserDefault():setStringForKey(string.format("crazytank@autolottery@%s", tostring(playerVoApi:getUid())), str)
    CCUserDefault:sharedUserDefault():flush()
end

function crazytankVoApi:getSaveData()
    local str = CCUserDefault:sharedUserDefault():getStringForKey(string.format("crazytank@data@%s", tostring(playerVoApi:getUid())))
    if str ~= "" then
        self.savedata = G_Json.decode(str)
    end

    return self.savedata
end

function crazytankVoApi:setSaveData(data)
    local str = G_Json.encode(data)
    CCUserDefault:sharedUserDefault():setStringForKey(string.format("crazytank@data@%s", tostring(playerVoApi:getUid())), str)
    CCUserDefault:sharedUserDefault():flush()
end

--附魔材料转化消耗
function crazytankVoApi:getFumoMaterialsExchangeCost(ids)
    local cost = 0
    local ectransform = self:getCfg().ectransform
    for k, v in pairs(ids) do
        cost = cost + ectransform[k][2] * v
    end
    return cost
end

function crazytankVoApi:getChallengeData()
    local vo = self:getVo()
    if vo.challenge and not next(vo.challenge) then
        vo.challenge = {1, 0, 0}
    else
        local saodTs = vo.challenge[3] or 0
        if not G_isToday(saodTs) then
            vo.challenge[2] = 0
            vo.challenge[3] = base.serverTime
        end
    end
    return (vo.challenge[1] or 0), (vo.challenge[2] or 0), (vo.challenge[3] or 0)
end

function crazytankVoApi:isTaskChanged()
    local vo = self:getVo()
    if vo.task then
        if not next(self.task) then
            self.task = vo.task
        else
            if vo.task[1] ~= self.task[1] or vo.task[2] ~= self.task[2] then
                self.task = vo.task
                return true
            end
        end
    end
    return false
end

--主线有没有奖励？
function crazytankVoApi:haveTaskReward()
    local vo = self:getVo()
    if vo.task then
        local curTaskIndex, curTaskFinishNum = vo.task[1] or 1, vo.task[2] or 0
        local curTaskCfg = self:getTaskCfg(curTaskIndex)
        if curTaskCfg and curTaskFinishNum < curTaskCfg.p1 then
            return false, curTaskCfg
        end
        return true, curTaskCfg
    end
    return false, {}
end
 --    开箱委托 type 18
function crazytankVoApi:onLyFirstRedPointType()
    local isShowByNumb = CCUserDefault:sharedUserDefault():getIntegerForKey(string.format("crazytank@onLyFirstRedPointType@%s", tostring(playerVoApi:getUid())))
    -- print("isShowByNumb----->",isShowByNumb)

    if isShowByNumb == 0 and crazytankVoApi:isFuncOpen(18) then
        self.checkAutoBoxingRedPointTip = true
        CCUserDefault:sharedUserDefault():setIntegerForKey(string.format("crazytank@onLyFirstRedPointType@%s", tostring(playerVoApi:getUid())),1)
        CCUserDefault:sharedUserDefault():flush()
    end        
end

function crazytankVoApi:setOnLyFirstRedPointType()
    self.checkAutoBoxingRedPointTip = false
end
function crazytankVoApi:getOnLyFirstRedPointType()
    return self.checkAutoBoxingRedPointTip
end

--挑战券上限
function crazytankVoApi:getpkpropMax()
    local pvpmumax = self:getCfg().newpvpmumax
    return pvpmumax --+ (self.attributes["mu"] or 0)
end

--获取任务描述
function crazytankVoApi:getTaskDescById(id)
    local task = self:getTaskCfg(id)
    local desckey = string.format("crazytank_taskdesc_%s", task.type)
    local desc = ""
    if task.type == "ep" then
        desc = getlocal(desckey, {task.p1, getlocal(string.format("crazytank_equip_color%d", task.p2))})
    elseif task.type == "f1" then
        desc = getlocal(desckey, {getlocal(string.format("commonPropName_crazytank_%s", task.p2)), task.p1})
        if task.p2 and task.p2 == "exp" then
            desc = getlocal(desckey, {getlocal("commonPropName_crazytank_p7"), task.p1})
        end
    elseif task.type == "cg" then
        local arr = Split(self:getCfg().levelPve[task.p1].level, ",")
        desc = getlocal(desckey, {string.format("%d-%d", arr[1], arr[2])})
    else
        desc = getlocal(desckey, {task.p1})
    end
    return desc
end

--当前竞技场排行列表
function crazytankVoApi:getArenaRankList()
    return self.arenaRankList or {}
end

--当前匹配到的攻击玩家列表
function crazytankVoApi:getArenaAttackList()
    return self.arenaAttackList or {}
end

--已攻打过的玩家日志
function crazytankVoApi:getArenaBeAttackedLog()
    return self.arenaBeAttackedLog or {}
end

function crazytankVoApi:getMyRankInfo(arenaType)
    if arenaType == 2 then
        return self.advanceArenaRank or 0, self.advanceArenaWeekRank or 0, self.advanceArenaDayRank or 0
    else
        return self.customArenaRank or 0, self.customArenaWeekRank or 0, self.customArenaDayRank or 0
    end
end

function crazytankVoApi:setMyRankInfo(arenaType, rankType, va)
    if arenaType == 2 then
        if rankType == 1 then
            self.advanceArenaDayRank = va
        elseif rankType == 2 then
            self.advanceArenaWeekRank = va
        end
    else
        if rankType == 1 then
            self.customArenaDayRank = va
        elseif rankType == 2 then
            self.customArenaWeekRank = va
        end
    end
end

function crazytankVoApi:getMyPoint(arenaType)
    if arenaType == 2 then
        return self.advanceArenaPoint or 0
    else
        return self.customArenaPoint or 0
    end
end

function crazytankVoApi:getPower()
    local vo = self:getVo()
    if vo.power then
        return vo.power
    end
    return 0
end

function crazytankVoApi:getPvpAIPlayerInfo(aiId)
    local pvprobot = self:getCfg().pvprobot[aiId]
    local name = getlocal(string.format("crazytank_pvprt%d", aiId))
    return name ,pvprobot.jf--{aiId, pvprobot.jf, pvprobot.lv, name, 0, "", "h1", "f1"}
end

--周奖励可领取时间戳
function crazytankVoApi:getArenaWeekrewardAvailableTime()
    local weeTs = G_getWeeTs(base.serverTime)
    local r_et = weeTs + 22 * 3600
    local weekday = G_getFormatWeekDay(base.serverTime)
    if weekday <= 6 then
        return r_et + (6 - weekday) * 86400
    else
        return r_et + 7 * 86400
    end
end

--日奖励可领取时间戳
function crazytankVoApi:getArenaDailyrewardAvailableTime()
    local weeTs = G_getWeeTs(base.serverTime)
    local r_et = weeTs + 22 * 3600
    if base.serverTime < r_et then
        return r_et
    end
    return r_et + 86400
end

--飞艇id
function crazytankVoApi:getEquipAirshipId(ctvo)
    local vo = ctvo or self:getVo()
    if vo.wing then
        return vo.wing[4] or 1
    end
    return 1
end

function crazytankVoApi:getUnlockAirshipList()
    local vo = self:getVo()
    if vo.wing and vo.wing[5] then
        return vo.wing[5]
    end
    return {}
end

function crazytankVoApi:isAirshipUnlock(airshipId)
    if airshipId == 1 then
        return true
    end
    local airshipList = self:getUnlockAirshipList()
    if G_table_contains(airshipList, airshipId) then
        return true
    end
    return false
end

--获取飞艇的属性
function crazytankVoApi:getAirshipAttributes(airshipId, arg_advanceLv, arg_level, ctvo)
    local vo = ctvo or self:getVo()
    local cfg = self:getCfg()
    local attributes = {}
    local advanceLv, level = 0, 0 --阶位
    if vo.wing then
        advanceLv = vo.wing[1] or 0
        level = self:getAirshipLevel(vo.wing[2] or 0)
    end
    if arg_advanceLv then
        advanceLv = arg_advanceLv
    end
    if arg_level then
        level = arg_level
    end

    for k, v in pairs(cfg.winglvsx) do
        attributes[k] = v.itxs + level * v.lvsx
    end

    for k, v in pairs(cfg.wingstage) do
        attributes[v.sxtpye] = (attributes[v.sxtpye] or 0) + (v.stagesx[advanceLv] or 0)
    end

    local wingcfg = cfg.wingtype[airshipId]

    attributes[wingcfg.extra] = (attributes[wingcfg.extra] or 0) + (wingcfg.stagesx[advanceLv + 1] or 0)

    return attributes
end

function crazytankVoApi:getAirshipLevel(totalExp)
    local wingexp = self:getCfg().wingexp
    local level, nextlevel_curExp, nextlevel_needExp = 0, 0, 0
    for k, v in pairs(wingexp) do
        if totalExp >= v.exp then --如果大于当前经验 
            nextlevel_needExp = v.exp
            local bi = 1
            if wingexp[k-1] then
                bi = wingexp[k-1].maxlv + 1
            end
            for i = bi, v.maxlv do
                totalExp = totalExp - v.exp
                level = level + 1
                if i == v.maxlv then
                    if wingexp[k + 1] then
                        nextlevel_needExp = wingexp[k + 1].exp
                    end
                end
                if totalExp < v.exp then
                    break
                end
            end
        else
            if nextlevel_needExp == 0 then
                nextlevel_needExp = v.exp
            end
            break
        end
    end

    nextlevel_curExp = totalExp

    return level, nextlevel_curExp, nextlevel_needExp
end

function crazytankVoApi:getAirshipAdvanceLevelInfo()
    local vo, cfg = self:getVo(), self:getCfg()

    local subLv, needLv = 0, 0
    local advanceLv, maxAdvanceLv = vo.wing[1] or 0, #cfg.wingsj
    local level = self:getAirshipLevel(vo.wing[2] or 0)

    if advanceLv >= maxAdvanceLv then
        return advanceLv, level, subLv, needLv, maxAdvanceLv
    end
    
    needLv = cfg.wingsj[advanceLv + 1].maxlv - level
    if advanceLv == 0 then
        subLv = level
    else
        subLv = level - cfg.wingsj[advanceLv].maxlv
    end

    return advanceLv, level, subLv, needLv, maxAdvanceLv
end

function crazytankVoApi:getAirshipAdvanceInfoByLevel(level)
    local advanceLv, subLv = 0, 0

    local cfg = self:getCfg()
    for k, v in pairs(cfg.wingsj) do
        if level >= v.maxlv then
            advanceLv = k
            subLv = level - v.maxlv
        else
            if cfg.wingsj[k - 1] then
                subLv = level - cfg.wingsj[k - 1].maxlv
            else
                subLv = level
            end
            do break end
        end
    end

    return advanceLv, subLv
end

--0：已达最大阶位，1：可升级，2：可进阶
function crazytankVoApi:getAirshipUpgradeStatus()
    local vo, cfg = self:getVo(), self:getCfg()
    local advanceLv, exp = vo.wing[1] or 0, vo.wing[2] or 0
    local maxAdvanceLv = #cfg.wingsj
    if advanceLv >= maxAdvanceLv then
        return 0
    end
    local maxexp = cfg.wingsj[advanceLv + 1].exp
    if exp >= maxexp then
        return 2
    else
        return 1
    end
end

--赋能数据
function crazytankVoApi:getAirshipPowerInfo()
    local vo = self:getVo()
    return vo.wing[3] or {0, 0, 0, 0, 0, 0}
end

function crazytankVoApi:getAirshipPowerValue(id, lv)
    local cfg = self:getCfg()
    local wingfnsx = cfg.wingfnsx[id]
    return wingfnsx.num * lv
end

function crazytankVoApi:getMainTankId()
    local vo = self:getVo()
    return vo.view or 20115
end

function crazytankVoApi:clear()
    self.oldExtraAwardPic = nil
    self.vo = nil
    self.activeVo = nil
    self.arenaRankList = {}
    self.arenaAttackList = {}
    self.arenaBeAttackedLog = {}
    self.customArenaProtectTime = 0
    self.customArenaRank = 0
    self.customArenaWeekRank = 0
    self.customArenaDayRank = 0
    self.advanceArenaProtectTime = 0
    self.advanceArenaRank = 0
    self.advanceArenaWeekRank = 0
    self.advanceArenaDayRank = 0
    self.attributes = {}
    self.allShowedDialogTb = {}
    self.allShowedDialogCount = 0
    self.task = {}
    self.isInCrazytankGame = false
    self.battlePassOpenTime = 0
    self.roomid = nil
    self.kfhost = nil
    self.kfport = nil
    self.kfSocketConnected = nil
    self.p30 = 0
    self.isAuto = false
    self.isBoxOpening = false
    self.newBoxNum = 0
    self.petPicRedPointTipType = nil
    self.heroMnyFullTipType = nil
    self.getMountFreeTip = nil
    self.equipRedPointTipType = nil
    self.funcAreaFmtTb = nil
    self.newGiftAwardChose = nil
    self.curNewJoinSelectTabIndex = nil
    self.choseAwardIndexData = nil
end

--打开军团
function crazytankVoApi:openAllianceDialog(layerNum)
    local crazytankAllianceDialog = require "luascript/script/game/scene/gamedialog/crazytank/alliance/crazytankAllianceDialog"
    crazytankAllianceDialog:create(layerNum + 2)
end

--军团设置
function crazytankVoApi:openAllianceSetDialog(layerNum)
    local crazytankAllianceSetDialog = require "luascript/script/game/scene/gamedialog/crazytank/alliance/crazytankAllianceSetDialog"
    crazytankAllianceSetDialog:create(layerNum + 2)
end

--军团申请列表
function crazytankVoApi:openAllianceApplyDialog(layerNum)
    local crazytankAllianceApplyDialog = require "luascript/script/game/scene/gamedialog/crazytank/alliance/crazytankAllianceApplyDialog"
    crazytankAllianceApplyDialog:create(layerNum + 2)
end

--设置页面
function crazytankVoApi:openSetDialog(layerNum)
    local crazytankSetDialog = require "luascript/script/game/scene/gamedialog/crazytank/set/crazytankSetDialog"
    crazytankSetDialog:create(layerNum + 5)
end

--旗帜
function crazytankVoApi:openAllianceBannerDialog(layerNum)
    local crazytankAllianceBannerDialog = require "luascript/script/game/scene/gamedialog/crazytank/alliance/crazytankAllianceBannerDialog"
    crazytankAllianceBannerDialog:create(layerNum)
end

--更改头像头像框
function crazytankVoApi:openSetHeadChangeDialog(layerNum, callback)
    self:sockRequest("get", {}, function ()
        local crazytankSetHeadChangeDialog = require "luascript/script/game/scene/gamedialog/crazytank/set/crazytankSetHeadChangeDialog"
        crazytankSetHeadChangeDialog:create(layerNum, callback)
    end)
end

--打开礼包入口列表
function crazytankVoApi:openGiftListDialog(layerNum)
    local crazytankGiftListDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankGiftListDialog"
    crazytankGiftListDialog:create(layerNum)
end
--打开月卡
function crazytankVoApi:openMonthCardDialog(layerNum)
    local crazytankMonthCardDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankMonthCardDialog"
    crazytankMonthCardDialog:create(layerNum)
end

--打开终身卡
function crazytankVoApi:openLifelongCardDialog(layerNum)
    local crazytankLifelongCardDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankLifelongCardDialog"
    crazytankLifelongCardDialog:create(layerNum)
end

--成长礼包
function crazytankVoApi:openGrowUpDialog(layerNum, giftType)
    local crazytankGrowUpDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankGrowUpDialog"
    crazytankGrowUpDialog:create(layerNum, giftType)
end

--新人礼包
function crazytankVoApi:openNewJoinDialog(layerNum)
    self:sockRequest("get", {}, function (...)
        local crazytankNewJoinDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankNewJoinDialog"
        crazytankNewJoinDialog:create(layerNum)
    end)
end

--打开坐骑
function crazytankVoApi:openMountDialog(layerNum)
    local crazytankMountDialog = require "luascript/script/game/scene/gamedialog/crazytank/crazytankMountDialog"
    crazytankMountDialog:create(layerNum + 5)
end

--获取坐骑
function crazytankVoApi:openGetMountDialog(layerNum)
    local crazytankGetMountDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankGetMountDialog"
    crazytankGetMountDialog:create(layerNum)
end

--是否招募？
function crazytankVoApi:openMountAskDialog(layerNum, info, sureCallback)
    local crazytankMountAskDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankMountAskDialog"
    crazytankMountAskDialog:create(layerNum, info, sureCallback)
end

--确定是否放生？
function crazytankVoApi:openMountFreeAskDialog(layerNum, info, sureCallback)
    local crazytankMountFreeAskDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankMountFreeAskDialog"
    crazytankMountFreeAskDialog:create(layerNum, info, sureCallback)
end

--坐骑概率
function crazytankVoApi:openMountProbDialog(layerNum)
    local crazytankMountProbDialog = require "luascript/script/game/scene/gamedialog/crazytank/mount/crazytankMountProbDialog"
    crazytankMountProbDialog:create(layerNum)
end

--打开商店
--defaultId --默认点击的ID
function crazytankVoApi:openShopDialog(layerNum, tabIndex, defaultId)
    local crazytankShopDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankShopDialog"
    crazytankShopDialog:create(layerNum, tabIndex, defaultId)
end

--打开探宝
function crazytankVoApi:openDlbzDialog(layerNum)
    local crazytankDlbzDialog = G_requireLua("game/scene/gamedialog/crazytank/activity/crazytankDlbzDialog")
    local td = crazytankDlbzDialog:create(layerNum)
    local titleStr = getlocal("crazytank_search")
    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, titleStr, true, layerNum, false, moveEndCallBack, 1, true)
    sceneGame:addChild(dialog, layerNum)
end

--打开排行榜
function crazytankVoApi:openRankDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/crazytank/acOpenBoxRankDialog"
    require "luascript/script/game/scene/gamedialog/crazytank/acOpenBoxRankTab1"
    require "luascript/script/game/scene/gamedialog/crazytank/acOpenBoxRankTab2"

    local td = acOpenBoxRankDialog:new(layerNum)
    local titleStr = getlocal("mainRank")
    local tabTb = {getlocal("ac_kxz_rank_tab1"),getlocal("ac_kxz_rank_tab2")}
    local vd = td:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, titleStr, true, layerNum);
    sceneGame:addChild(vd,layerNum)
end


--探宝列表
function crazytankVoApi:openTBListDialog(layerNum, getTb)
    local crazytankListDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankListDialog"
    crazytankListDialog:create(layerNum, getTb)
end

--打开批量购买
function crazytankVoApi:openBuyDialog(layerNum, targetItem, costItem, maxNum, callback, extra)
    local propBatchBusinessSmallDialog = G_requireLua("game/scene/gamedialog/propBatchBusinessSmallDialog")
    propBatchBusinessSmallDialog:showBuyDialog(targetItem, costItem, maxNum, callback, layerNum, { costIconSize = 30, isCrazyTank = true})
end

--首充
function crazytankVoApi:openFirstDialog(layerNum)
    --目前改动：无平台限制

    -- if G_isGermony() then
        local crazytankJFPurchaseDialog = G_requireLua("game/scene/gamedialog/crazytank/activity/crazytankJFPurchaseDialog")
        local td = crazytankJFPurchaseDialog:create(layerNum)
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("dbsc_militaryFei"), true, layerNum, nil, nil, 1)
        sceneGame:addChild(dialog, layerNum)
    -- else
    --     if acDbscVoApi then
    --         local acDbscMilitaryFeiDialog = G_requireLua("game/scene/gamedialog/activityAndNote/acDbscMilitaryFeiDialog")
    --         local td = acDbscMilitaryFeiDialog:create(layerNum)
    --         local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_dbsc_junfeibuy"), true, layerNum, nil, nil, 1)
    --         sceneGame:addChild(dialog, layerNum)
    --     else
    --         local tipStr = getlocal("activity_notstart")
    --         --飘字
    --         smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
    --         tipStr, 28)
    --     end
    -- end
end

--将领首充礼包
function crazytankVoApi:openMountFirstDialog(layerNum)
    local crazytankMountFirstDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankMountFirstDialog"
    crazytankMountFirstDialog:create(layerNum)
end

--宠物首充礼包
function crazytankVoApi:openPetFirstDialog(layerNum)
    local crazytankPetFirstDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankPetFirstDialog"
    crazytankPetFirstDialog:create(layerNum)
end

--头像框
function crazytankVoApi:getHfid()
    local vo = self:getVo()
    local bpic = vo.bpic or "f1"
    if bpic and type(bpic) == "number" and bpic == 0 then
        bpic = "f1"
    end

    return bpic
end

--头像
function crazytankVoApi:getHead()
    local vo = self:getVo()
    local pic = vo.pic or "h1"
    if vo.pic and vo.pic == 0 then
        pic = "h1"
    end
    return pic
end

--头像数据
function crazytankVoApi:getHeadData()
    local vo = self:getVo()
    local ulimit = vo.ulimit or {}
    local hb = ulimit.hb or {} --头像
    local tmpTb = {}
    if next(hb) then
        for __, key in pairs(hb) do
            tmpTb[key] = true
        end
    end

    local list = {}
    for headId, value in pairs(crazyhCfg.list) do
        local item = G_clone(value)
        item.headId = headId

        local status = 0 -- 0 解锁 1 活动获取 2 花钱购买
        if item.getway == 1 then --军费获取
            if item.get1 > 0 then --要花钱买
                if tmpTb[headId] then --已经买了
                    status = 0
                else
                    status = 1 --没买
                end
            else --直接给
                status = 0
            end
        else --活动获取
            if tmpTb[headId] then --已经获得了
                status = 0
            else
                status = 2 --没获得
            end
        end
        item.status = status

        if item.isShow == 1 then
            table.insert(list, item)
        else
            if item.status == 0 then
                table.insert(list, item)
            end
        end
    end

    table.sort(list, function(aa, bb)
        if aa.status == 0 and bb.status == 0 then
            return aa.sortId < bb.sortId
        else
            return aa.status < bb.status
        end
    end)

    return list
end

--头像框数据
function crazytankVoApi:getHeadFrameData()
    local vo = self:getVo()
    local ulimit = vo.ulimit or {}
    local fb = ulimit.fb or {} --头像框
    local tmpTb = {}
    if next(fb) then
        for __, key in pairs(fb) do
            tmpTb[key] = true
        end
    end

    local list = {}
    for headFrameId, value in pairs(crazyfCfg.list) do
        local item = G_clone(value)
        item.headFrameId = headFrameId

        local status = 0 -- 0 解锁 1 活动获取 2 花钱购买
        if item.getway == 1 then --军费获取
            if item.get1 > 0 then --要花钱买
                if tmpTb[headFrameId] then --已经买了
                    status = 0
                else
                    status = 1 --没买
                end
            else --直接给
                status = 0
            end
        else --活动获取
            if tmpTb[headFrameId] then --已经获得了
                status = 0
            else
                status = 2 --没获得
            end
        end
        item.status = status

        if item.isShow == 1 then
            table.insert(list, item)
        else
            if item.status == 0 then
                table.insert(list, item)
            end
        end
    end

    table.sort(list, function(aa, bb)
        if aa.status == 0 and bb.status == 0 then
            return aa.sortId < bb.sortId
        else
            return aa.status < bb.status
        end
    end)

    return list
end

--塔-是否在开放时间？
function crazytankVoApi:isTowerOpen()
    local toweropen = self:getTowerCfg().toweropen
    local week = G_getFormatWeekDay()
    if week == toweropen[1] then
        local passTime = base.serverTime - G_getWeeTs(base.serverTime)
        local startTime = toweropen[2] * 3600
        if passTime < startTime then
            return false
        end
    end
    return true
end

--打开塔的页面？
function crazytankVoApi:openTowerDialog(layerNum)

    self:sockRequest("tower.get", {}, function ()
        local crazytankTowerMainDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerMainDialog"
        crazytankTowerMainDialog:create(layerNum )
    end)
end

--塔 养成
function crazytankVoApi:openTowerProvideOverviewDialog(layerNum, isPreview, previewVo)
    if isPreview then
        local crazytankTowerProvideOverviewDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerProvideOverviewDialog"
        crazytankTowerProvideOverviewDialog:create(layerNum, isPreview, previewVo)
        do return end
    end
    self:sockRequest("tower.get", {}, function ()
        local crazytankTowerProvideOverviewDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerProvideOverviewDialog"
        crazytankTowerProvideOverviewDialog:create(layerNum)
    end)
end

--塔 养成
function crazytankVoApi:openTowerProvideMainDialog(layerNum)
    local crazytankTowerProvideMainDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerProvideMainDialog"
    crazytankTowerProvideMainDialog:create(layerNum)
end

function crazytankVoApi:openTowerProvideAttChangeDialog(layerNum)
    local crazytankTowerProvideAttChangeDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerProvideAttChangeDialog"
    crazytankTowerProvideAttChangeDialog:create(layerNum)
end

--奖励预览
function crazytankVoApi:openTowerPreviewDialog(layerNum)
    local crazytankTowerPreviewDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerPreviewDialog"
    crazytankTowerPreviewDialog:create(layerNum)
end

--排行
function crazytankVoApi:openTowerRankDialog(layerNum)
    local crazytankTowerRankDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerRankDialog"
    crazytankTowerRankDialog:create(layerNum)
end
--塔 挑战
function crazytankVoApi:openTowerChallengeDialog(layerNum)
    local crazytankTowerChallengeDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerChallengeDialog"
    crazytankTowerChallengeDialog:create(layerNum)
end

--塔 boss 详情
function crazytankVoApi:openTowerDetailsDialog(layerNum)
    local crazytankTowerDetailsDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerDetailsDialog"
    crazytankTowerDetailsDialog:create(layerNum)
end

--塔 选战利品
function crazytankVoApi:openTowerSpoilsDialog(layerNum)
    local crazytankTowerSpoilsDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerSpoilsDialog"
    crazytankTowerSpoilsDialog:create(layerNum)
end

--塔 替换战利品
function crazytankVoApi:openTowerChangeDialog(layerNum, data)
    local crazytankTowerChangeDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerChangeDialog"
    crazytankTowerChangeDialog:create(layerNum, data)
end

--塔 打开商店
function crazytankVoApi:openTowerShopDialog(layerNum)
    local crazytankTowerShopDialog = require "luascript/script/game/scene/gamedialog/crazytank/tower/crazytankTowerShopDialog"
    crazytankTowerShopDialog:create(layerNum)
end

--月卡buff
function crazytankVoApi:getMonthCardBuff()
    local ret = self:getMonthCardData()
    if ret.haveCard then
        return G_clone(self:getCfg().func)
    end
end

--月卡数据
function crazytankVoApi:getMonthCardData()
    local cfg = self:getCfg()
    local func = cfg.func
    local cardCfg = G_clone(func)

    local vo = self:getVo()
    local active = vo.active or {}
    local mc = active.mc or {}
    local endTime = mc[1] --是月卡结束的时间
    local getTime = mc[2] --是最近一次领取月卡的时间戳非凌晨

    local haveCard = false
    local canGetReward = false --是否能领奖励
    if endTime and endTime > base.serverTime then
        haveCard = true

        if not getTime then --没领过
            canGetReward = true
        else --领过
            local time1 = G_getWeeTs(base.serverTime)
            local time2 = G_getWeeTs(getTime)
            if time1 ~= time2 then --同一天没领过
                canGetReward = true
            end
        end
    end

    local ret = {}
    ret.cardCfg = cardCfg
    ret.haveCard = haveCard --是否买月卡
    ret.canGetReward = canGetReward
    ret.endTime = endTime --结束时间

    return ret
end

--终身卡数据
function crazytankVoApi:getLifelongCardData()
    local cfg = self:getCfg()
    local func2 = cfg.func2
    local cardCfg = G_clone(func2)

    local vo = self:getVo()
    local active = vo.active or {}
    local lc = active.lc or {}
    local status = lc[1] --是否购买?
    local getTime = lc[2] --是最近一次领取月卡的时间戳非凌晨

    local haveCard = false
    local canGetReward = false --是否能领奖励
    if status and status > 0 then
        haveCard = true

        if not getTime then --没领过
            canGetReward = true
        else --领过
            local time1 = G_getWeeTs(base.serverTime)
            local time2 = G_getWeeTs(getTime)
            if time1 ~= time2 then --同一天没领过
                canGetReward = true
            end
        end
    end

    local ret = {}
    ret.cardCfg = cardCfg
    ret.haveCard = haveCard --是否买月卡
    ret.canGetReward = canGetReward

    return ret
end

--角色成长
function crazytankVoApi:getRoleGrowUpData()
    local cfg = self:getCfg()
    local rolefdlist = G_clone(cfg.rolefdlist)
    local vo = self:getVo()

    local level = vo.level or 1 --宝箱等级
    local active = vo.active or {}
    local lr = active.lr or {}
    local free = lr[1] or {}
    local flag = active.giftCharge[2]  --lr[2] --是否解锁
    local unlock = lr[3] or {}

    local freeTb = {}
    if next(free) then
        for _, value in pairs(free) do
            freeTb[tonumber(value)] = true
        end
    end
    local unlockTb = {}
    if next(unlock) then
        for _, value in pairs(unlock) do
            unlockTb[tonumber(value)] = true
        end
    end

    for id, item in ipairs(rolefdlist) do
        local state = 0 --没完成
        if level >= item.num then --能领了
            if flag and flag == 1 then --解锁了
                if freeTb[id] and unlockTb[id] then --全都领了
                    state = 2
                else --能领
                    state = 1
                end
            else --没解锁
                if freeTb[id] then --免费的领完了
                    state = 2
                else --能领
                    state = 1
                end
            end
        else
            state = 0 --没完成
        end
        item.state = state
        item.id = id

        local nextItem = rolefdlist[id + 1]
        if nextItem then --算进度
            local percent = 0
            local total = nextItem.num - item.num
            local curNum = level - item.num
            if curNum <= 0 then
                percent = 0
            else
                percent = math.ceil(curNum / total * 100)
            end
            item.percent = percent
        end
    end

    local ret = {}
    ret.rolefdlist = rolefdlist
    ret.rolefd = G_clone(cfg.rolefd)
    ret.giftCfg = cfg.giftCharge
    if flag and flag == 1 then
        ret.unlock = true --是否解锁
    else
        ret.unlock = false --是否解锁
    end
    return ret
end

function crazytankVoApi:checkGiftChargeState()
    local able = false
    local vo = self:getVo()
    local active = vo.active or {}

    for k, v in ipairs(active.giftCharge) do
        if v and v == 1 then
            able = true
        end
    end
    return true
end


--宝箱成长数据
function crazytankVoApi:getBoxGrowUpData()
    local vo = self:getVo()
    local level = vo.boxlv or 1 --宝箱等级
    local cfg = self:getCfg()
    local boxfdlist = G_clone(cfg.boxfdlist)

    local active = vo.active or {}
    local br = active.br or {}
    local free = br[1] or {}
    local flag = active.giftCharge[3]  --lr[2] --是否解锁
    local unlock = br[3] or {}

    local freeTb = {}
    if next(free) then
        for _, value in pairs(free) do
            freeTb[tonumber(value)] = true
        end
    end
    local unlockTb = {}
    if next(unlock) then
        for _, value in pairs(unlock) do
            unlockTb[tonumber(value)] = true
        end
    end

    for id, item in ipairs(boxfdlist) do
        local state = 0 --没完成
        if level >= item.num then --能领了
            if flag and flag == 1 then --解锁了
                if freeTb[id] and unlockTb[id] then --全都领了
                    state = 2
                else --能领
                    state = 1
                end
            else --没解锁
                if freeTb[id] then --免费的领完了
                    state = 2
                else --能领
                    state = 1
                end
            end
        else
            state = 0 --没完成
        end
        item.state = state
        item.id = id

        local nextItem = boxfdlist[id + 1]
        if nextItem then --算进度
            local percent = 0
            local total = nextItem.num - item.num
            local curNum = level - item.num
            if curNum <= 0 then
                percent = 0
            else
                percent = math.ceil(curNum / total * 100)
            end
            item.percent = percent
        end
    end

    local ret = {}
    ret.boxfdlist = boxfdlist
    ret.boxfd = G_clone(cfg.boxfd)
    ret.giftCfg = cfg.giftCharge
    if flag and flag == 1 then
        ret.unlock = true --是否解锁
    else
        ret.unlock = false --是否解锁
    end

    return ret
end

--活动商店数据
function crazytankVoApi:getAcShopData()
    local vo = self:getVo()
    local b1 = vo["p2"] or 0
    local active = vo.active or {}
    local shop = active.shop or {}
    local sb = shop.b or {{},{}}   --第一位  道具商店  第二位  金币商店
    local time = shop.ts --时间戳
    local cfg = self:getCfg()

    local gems = playerVoApi:getGems()
    local r1shop = G_clone(cfg.r1shop)
    for k, item in ipairs(r1shop) do
        local status = 0 --不可以买
        local buyNum = 0
        if sb[2] and sb[2]["i" .. k] then
            buyNum = sb[2]["i" .. k]
        end
        if isZero then
            buyNum = 0
        end
        local max = nil
        local rd = FormatItem(item.free)[1]
        if rd.num ~= 0 then
            max = math.floor(gems / rd.num)
        else
            if item.limit then
                max = item.limit
            else
                --走到这配置表就错了
            end
        end

        if item.limit then
            --判断下是否超过限购
            if buyNum >= item.limit then
                status = 3 --不可以买
            else
                if gems >= rd.num then
                    status = 1 --可以买

                    local lastNum = item.limit - buyNum
                    if max > lastNum then
                        max = lastNum
                    end
                else --不可以买

                end
            end
        else
            if gems >= rd.num then
                status = 1 --可以买
            end
        end
        item.max = max --最大购买数量
        item.status = status
        item.reward = FormatItem(item.r)[1]
        item.buyNum = buyNum
        item.num = rd.num
        item.pic = rd.pic
    end

    local isZero = false
    if time and G_getWeeTs(time) ~= G_getWeeTs(base.serverTime) then
        isZero = true --跨天，清零
    end

    local propshop = G_clone(cfg.propshop)
    for key, item in ipairs(propshop) do
        local status = 0 --不可以买
        local buyNum = 0
        if sb[1] and sb[1]["i" .. key] then
            buyNum = sb[1]["i" .. key]
        end
        if isZero then
            buyNum = 0
        end

        local max = nil
        local rd = FormatItem(item.free)[1]
        if rd.num ~= 0 then
            max = math.floor(b1 / rd.num)
        else
            if item.limit then
                max = item.limit
            else
                --走到这配置表就错了
            end
        end

        if item.limit then
            --判断下是否超过限购
            if buyNum >= item.limit then
                status = 3 --不可以买
            else
                if b1 >= rd.num then
                    status = 1 --可以买

                    local lastNum = item.limit - buyNum
                    if max > lastNum then
                        max = lastNum
                    end
                else --不可以买

                end
            end
        else
            if b1 >= rd.num then
                status = 1 --可以买
            end
        end
        item.max = max --最大购买数量
        item.status = status
        item.reward = FormatItem(item.r)[1]
        item.buyNum = buyNum
        item.num = rd.num
        item.pic = rd.pic
    end

    return propshop, r1shop, b1
end

--属性数据
function crazytankVoApi:getCorrData()
    local cfg = self:getCfg()
    local vo = self:getVo()
    local hb = cfg.hb --属性手册
    local active = vo.active or {}
    local bk = active.bk or {} --手册数据
    local level = vo.level or 1 --系统等级
    local boxlv = vo.boxlv or 1 --宝箱等级
    local adventure = vo.adventure or {1, 0} --关卡数据
    local canReward = false
    local propList = {}
    for key, value in ipairs(hb) do
        local item = {}
        local maxNum = SizeOfTable(value.conditionnum)
        local getIndex = bk[value.condition] or 0 --领取到哪里
        local conditionnum = nil
        local buff1Value = nil
        local buff2Value = nil
        local status = nil
        local current = nil
        local point = nil
        if maxNum == getIndex then --全领完了
            status = 2
            buff1Value = value.buffvalue1[maxNum]
            buff2Value = value.buffvalue2[maxNum]
            conditionnum = value.conditionnum[maxNum]
            current = conditionnum
            point = value.hbjx[maxNum]
        else
            local compareNum = nil
            if value.condition == "lv" then --角色等级
                compareNum = level
            elseif value.condition == "bl" then --宝箱等级
                compareNum = boxlv
            elseif value.condition == "pj" then --竞技场累计胜场
                compareNum = self:getArenaTotalWin()
            elseif value.condition == "pl" then --冒险通关
                compareNum = adventure[1]
            elseif value.condition == "wl" then --翅膀等级
                local _, tmp = self:getAirshipAdvanceLevelInfo()
                compareNum = tmp
            elseif value.condition == "zl" then --战斗力
                compareNum = self:getPower()
            elseif value.condition == "zq" then --任意将领等级
                compareNum = crazytankVoApi:getHbTaskValue(value.condition)
            elseif value.condition == "gz" then --改装总等级
                compareNum = crazytankVoApi:getHbTaskValue(value.condition)
            elseif value.condition == "wk" then
                compareNum = crazytankMineVoApi:getCurrentDepth() or 0
            end

            local nextIndex = getIndex + 1 --将要领取
            conditionnum = value.conditionnum[nextIndex]
            if compareNum and compareNum < conditionnum then --没有完成
                status = 1
            else --可领取
                status = 0
                canReward = true
            end
            buff1Value = value.buffvalue1[nextIndex]
            buff2Value = value.buffvalue2[nextIndex]
            current = compareNum
            point = value.hbjx[nextIndex]
        end

        item.status = status
        item.buff1 = value.buff1
        item.buff1Value = buff1Value
        item.buff2 = value.buff2
        item.buff2Value = buff2Value
        item.condition = value.condition
        item.conditionnum = conditionnum
        item.current = current
        item.key = key
        item.point = point
        table.insert(propList, item)
    end

    table.sort(propList, function(aa, bb)
        return aa.status < bb.status
    end)

    local boxTb = self:getCorrBoxBuff()
    local tankTb = self:getCorrTankBuff()
    local boxList = {}
    local tankList = {}
    for key, value in pairs(boxTb) do
        local item = {}
        item.key = key
        item.num = value
        table.insert(boxList, item)
    end
    for key, value in pairs(tankTb) do
        local item = {}
        item.key = key
        item.num = value
        table.insert(tankList, item)
    end
    return propList, boxList, tankList, canReward
end

--属性关联 加成
--返回：开宝箱加成，
function crazytankVoApi:getCorrBoxBuff()
    local vo = self:getVo()
    local info = vo.info or {}
    local bkattr = info.bkattr or {}
    return (bkattr[1] or {})
end

--坦克加成
function crazytankVoApi:getCorrTankBuff()
    local vo = self:getVo()
    local info = vo.info or {}
    local bkattr = info.bkattr or {}
    return (bkattr[2] or {})
end

--军衔信息
function crazytankVoApi:getMilitaryData()
    local cfg = self:getCfg()
    local hbjx = cfg.hbjx
    local vo = self:getVo()
    local title = vo.title or {}
    local currentPoint = title[1] or 0
    local currentLv = title[2] or 0 --当前军衔
    local nextLv = currentLv + 1 --下一级军衔
    if nextLv > SizeOfTable(hbjx) then
        nextLv = SizeOfTable(hbjx)
    end

    local needPoint = nil
    if title[2] then
        needPoint = hbjx[nextLv].lvnum
        if hbjx[nextLv - 1] then
            needPoint = needPoint - hbjx[nextLv - 1].lvnum
        end
        currentPoint = currentPoint - hbjx[currentLv].lvnum
    else
        if currentPoint < hbjx[1].lvnum then
            needPoint = hbjx[1].lvnum
            currentLv = 0
        elseif currentPoint < hbjx[2].lvnum then
            currentLv = 1
            needPoint = hbjx[2].lvnum - hbjx[1].lvnum
        end
    end

    local ret = {}
    ret.currentLv = currentLv
    ret.currentPoint = currentPoint
    ret.needPoint = needPoint

    return ret
end

function crazytankVoApi:getNewGiftStrUseToDialog()
    local vo = self:getVo()
    local acCfg = self:getActivityCfg()
    if acCfg and acCfg.newgf2lvl and vo.level >= acCfg.newgf2lvl then
        return getlocal("crazytank_newplayergift2")
    end
    return getlocal("crazytank_newplayergift")
end
--首充礼包
function crazytankVoApi:getFirstGiftData()
    local vo = self:getVo()
    local active = vo.active or {}
    local nf = active.nf or {} --是否购买
    local eb = active.eb or {}
    local buylogTb

    local buyNum = 0

    local newgf,choseSelfPool = {},nil
    
    local acCfg = self:getActivityCfg()
    if acCfg and acCfg.newgf2lvl and vo.level >= acCfg.newgf2lvl then
        
        newgf = G_clone(acCfg.newgf)
        choseSelfPool = acCfg.pool1

        buylogTb = eb
    else
        local cfg = self:getCfg()
        newgf = G_clone(cfg.newgf)

        buylogTb = nf
    end
    local cfgNum = SizeOfTable(newgf)

    -- for _, info in ipairs(newgf) do
    --     info.rewardList = crazytankVoApi:FormatItem(info.r)--FormatItem(info.r)
    --     local isBuy = false
    --     local sID = "i" .. info.id
    --     if buylogTb[sID] and buylogTb[sID] == 1 then
    --         isBuy = true
    --         buyNum = buyNum + 1
    --     end
    --     info.isBuy = isBuy
    -- end

    local allBuy = false --全都买过？
    if buyNum >= cfgNum then
        allBuy = true
    end

    return newgf, allBuy, choseSelfPool
end

function crazytankVoApi:isNewGiftCfg()
    if self:getVo().level and self:getActivityCfg().newgf2lvl and self:getVo().level >= self:getActivityCfg().newgf2lvl then
        return true
    end
    return false
end

function crazytankVoApi:setNewJoinSelectTabIndex(index)
    self.curNewJoinSelectTabIndex = index
end
function crazytankVoApi:getNewJoinSelectTabIndex( )
    return self.curNewJoinSelectTabIndex
end


function crazytankVoApi:setChoseAwardInNewGiftCfg(award)
    if not self.newGiftAwardChose then
        self.newGiftAwardChose = {}
    end
    local index = self:getNewJoinSelectTabIndex()
    self.newGiftAwardChose[index] = award
end

function crazytankVoApi:getChoseAwardInNewGiftCfg()
    if self.newGiftAwardChose then
        local index = self:getNewJoinSelectTabIndex()
        return self.newGiftAwardChose[index] or nil   
    end
    return nil
end

function crazytankVoApi:clearChoseAwardAnyTbByCloseDialog()
    self.newGiftAwardChose = {}
    self.curNewJoinSelectTabIndex = nil
end

function crazytankVoApi:openChoseAwardDialog(layerNum,info,callback)
    local crazytankChoseAwardDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankChoseAwardDialog"
    crazytankChoseAwardDialog:create(layerNum, info, callback)
end


function crazytankVoApi:getNewPlGift2RewardByZgPid(useZgPid)
    if not useZgPid or useZgPid == 0 then
        do return end
    end
    local activeCfg = self:getActivityCfg().newgf
    for ii,jj in pairs(activeCfg) do
        if jj.pid and ( useZgPid == jj.pid or useZgPid == jj.depid ) then
            -- local vo = self:getVo()
            -- local active = vo.active or {}
            -- local yc = active.yc or {}
            -- local pool1 = self:getActivityCfg().pool1
            -- local choseAwardTb = pool1[jj.pool].prop
            -- local choseAwardIdx = yc["i"..ii]
            -- local fmtChoseAward = crazytankVoApi:FormatItem(choseAwardTb,nil,true)[choseAwardIdx]
            -- local fmtAllAward = crazytankVoApi:FormatItem(jj.r,nil,true)
            -- table.insert(fmtAllAward,fmtChoseAward)
            G_SyncData(function() 
                G_showRewardTip(fmtAllAward,true)
                FormatItem2(jj.r,false,true)
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox.equip"})
            end )
            do return true end
        end 
    end
end


---- 这里存储的自选奖励index 用于选定后告知服务器 以及校验使用，
---
--
function crazytankVoApi:setCurChoseAwardIndexInTb(newIndexTb)
    if not self.choseAwardIndexData or not newIndexTb then--创建 或者 清除数据
        self.choseAwardIndexData = {}
    end
    
    self.choseAwardIndexData = newIndexTb or {}
end
function crazytankVoApi:getCurChoseAwardIndexInTb(tabIndex)
    if tabIndex then
        return self.choseAwardIndexData["i"..tabIndex]
    end
    return self.choseAwardIndexData
end

function crazytankVoApi:isBuyedInThisTabIndex(tabIndex)
    local vo = self:getVo()
    local active = vo.active or {}
    local eb = active.eb or {}
    local yc = active.yc or {}

    if eb["i"..tabIndex] then
        local newgf,pool1 = {},{}
        local acCfg = self:getActivityCfg()
        newgf = acCfg.newgf
        pool1 = acCfg.pool1
        local awardTb = pool1[newgf[tabIndex].pool].prop
        local fmtAwardTb = FormatItem(awardTb,nil,true)

        return true, fmtAwardTb[yc["i"..tabIndex]]
    end
end

function crazytankVoApi:socketSaveChoseAwardIndex(tabIndex,awardIndex,overHandl)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data.crazytank then
                self:formatData(sData.data.crazytank)
                if sData.data.crazytank.active then
                    self:updateActiveData(sData.data)
                    if sData.data.crazytank.active.yc then
                        self:setCurChoseAwardIndexInTb(sData.data.crazytank.active.yc)

                        if overHandl then
                            overHandl()
                        end
                    end
                end
            end
        end
    end
    local parms = {id=tabIndex, t=awardIndex}
    socketHelper:saveChoseAwardIndex(socketCallback,parms)
end



--一轮数量
function crazytankVoApi:getDlbzRound()
    return #self:getCfg().treasuredispaly
end

--已经获得的奖励的下标
function crazytankVoApi:getDlbzRewardTb()
    local vo = self:getVo()
    local active = vo.active or {}
    local bz = active.bz or {}
    local ly = bz.ly or {}
    return ly
end
--清理已经获得奖励
function crazytankVoApi:clearDlbzGetRewardIndex(callback)
    local oneNum = self:getDlbzRound()
    local vo = self:getVo()
    local active = vo.active or {}
    local bz = active.bz or {}
    local ly = self:getDlbzRewardTb()
    if (SizeOfTable(ly) % oneNum == 0) then
        bz.ly = {}
        if callback then
            callback()
        end
    end
end

--当前
function crazytankVoApi:getDlbzRoundIndex()
    local getRewardIndexTb = self:getDlbzRewardTb()
    return SizeOfTable(getRewardIndexTb)
end

--累计次数 对应额外奖励
function crazytankVoApi:getDlbzRoundAddUp()
    local vo = self:getVo()
    local active = vo.active or {}
    local bz = active.bz or {}
    local curReCount = bz.lc or 0
    return curReCount
end

--剩余
function crazytankVoApi:getDlbzLastNum()
    local roundNum = self:getDlbzRound()
    local index = self:getDlbzRoundIndex()
    return roundNum - index, roundNum
end

--最大累计数量
function crazytankVoApi:getDlbzMaxRoundAddUp()
    local cfg = self:getCfg()
    local treasureextra = cfg.treasureextra
    local maxItem = treasureextra[SizeOfTable(treasureextra)]
    return maxItem.needNum
end

--抽奖花费
function crazytankVoApi:getDlbzLotteryCost()
    local cfg = self:getCfg()
    local vo = self:getVo()
    local active = vo.active or {}
    local bz = active.bz or {}
    
    local num = 1
    if vo.active and vo.active.bz and vo.active.bz.t then
        num = (vo.active.bz.t[1] or 0) + 1
    end

    local max = #cfg.treasurecost
    num = math.min(num, max)

    return cfg.treasurecost[num]
end

--获取寻宝每次剩余次数
function crazytankVoApi:getDailyLeftLotteryNum()
    local cfg = self:getCfg()
    local vo = self:getVo()
    local active = vo.active or {}
    local bz = active.bz or {}
    
    local max = cfg.treasuremax
    if vo.active and vo.active.bz and vo.active.bz.t then
        if not G_isToday(vo.active.bz.t[3] or base.serverTime) then
            vo.active.bz.t[2] = 0
            vo.active.bz.t[3] = base.serverTime
        end
        local num = math.min((vo.active.bz.t[2] or 0), max)
        return max - num
    end
    return max
end

function crazytankVoApi:getEndRewardTb(idx)
    local ly = self:getDlbzRewardTb()
    if ly then
        if idx then
            for k, v in pairs(ly) do
                if v == idx then
                    return true
                end
            end
            return false
        end
        return ly
    end
    return {}
end

function crazytankVoApi:getPoolReward(idx)
    local cfg = self:getCfg()
    local treasuredispaly = cfg.treasuredispaly

    local poolRewardTb = {}

    for _, value in ipairs(treasuredispaly) do
        local reward = self:FormatItem(value.re)[1]
        table.insert(poolRewardTb, reward)
    end

    if idx then
        return poolRewardTb[idx]
    end

    return poolRewardTb
end

function crazytankVoApi:specicalMarkShow(icon, key, newScale)
    local specShowTb = {[1] = "r", [6] = "y", [13] = "y", [18] = "y"}
    local specNumTb = {[1] = 5, [6] = 3, [13] = 3, [18] = 3}
    if specShowTb[key] then
        G_addRectFlicker2(icon, newScale or 1.1, newScale or 1.1, specNumTb[key], specShowTb[key], nil, 55)
    end
end

function crazytankVoApi:getCurExtraRewardToShow()
    local cfg = self:getCfg()
    local treasureextra = cfg.treasureextra
    local addup = self:getDlbzRoundAddUp()
    for _, value in ipairs(treasureextra) do
        if addup < value.needNum then
            local award = self:FormatItem(value.reward)[1]
            local isChange = false
            if award.pic ~= self.oldExtraAwardPic then
                self.oldExtraAwardPic = award.pic
                isChange = true
            end
            return award, (value.needNum - addup), isChange
        end
    end

    return nil
end

function crazytankVoApi:getExtraRewardTb()
    local num = self:getDlbzRoundAddUp()
    local cfg = self:getCfg()
    local treasureextra = cfg.treasureextra
    for _, value in pairs(treasureextra) do
        if value.needNum == num then
            return self:FormatItem(value.reward)[1]
        end
    end
end

function crazytankVoApi:getExtraRewardTbNums()
    local cfg = self:getCfg()
    local treasureextra = cfg.treasureextra
    return SizeOfTable(treasureextra)
end

function crazytankVoApi:getExtraRewardToShow(showIdx)
    local cfg = self:getCfg()
    local treasureextra = cfg.treasureextra
    local addup = self:getDlbzRoundAddUp()
    local item = treasureextra[showIdx]
    return self:FormatItem(item.reward)[1], (item.needNum - addup)
end

function crazytankVoApi:getDlbzRewardIndex()
    local ly = self:getDlbzRewardTb()
    local newIndex = ly[SizeOfTable(ly)] or 1
    local cfg = self:getCfg()
    local treasuredispaly = cfg.treasuredispaly
    local reward = FormatItem(treasuredispaly[newIndex].re)
    return newIndex, reward
end

function crazytankVoApi:getR1()
    local vo = self:getVo()
    return (vo.r1 or 0)
end

--竞技场累计胜场次数
function crazytankVoApi:getArenaTotalWin()
    return self.customArenaWinCount or 0
end

function crazytankVoApi:getDailyPkpropInfo()
    local vo = self:getVo()
    if vo.pkprop and next(vo.pkprop) then
        if not G_isToday(vo.pkprop[2] or base.serverTime) then
            self.vo.pkprop = {{0, 0, 0}, base.serverTime}
        end
        if type(self.vo.pkprop[1]) == "number" then
            return {{self.vo.pkprop[1], 0, 0}, self.vo.pkprop[2] or 0}
        end
        return self.vo.pkprop
    end
    return {{0, 0, 0}, 0}
end

function crazytankVoApi:addProp(pid, num)
    -- if pid == "p30" then
    --     self.p30 = (self.p30 or 0) + num
    --     do return end
    -- end
    -- local vo = self:getVo()
    -- if vo[pid] then
    --     vo[pid] = (vo[pid] or 0) + num
    -- end
end

function crazytankVoApi:consumeProp(pid, num)
    -- if pid == "p30" then
    --     self.p30 = (self.p30 or 0) - num
    --     self.p30 = math.max(self.p30, 0)
    --     do return end
    -- end
    -- local vo = self:getVo()
    -- if vo[pid] then
    --     vo[pid] = (vo[pid] or 0) - num
    --     if vo[pid] <= 0 then
    --         vo[pid] = 0
    --     end
    -- end
end

function crazytankVoApi:consumeRes(rid, num)
    -- if rid == "b1" then
    --     -- playerVoApi:setB1(playerVoApi:getGems() - num)
    --     do return end
    -- end
    -- local vo = self:getVo()
    -- if vo[rid] and vo[rid] > 0 then
    --     vo[rid] = vo[rid] - num
    -- end
end

function crazytankVoApi:addRes(rid, num)
    -- local vo = self:getVo()
    -- if vo[rid] then
    --     vo[rid] = vo[rid] + num
    -- else
    --     vo[rid] = num
    -- end
end

function crazytankVoApi:formatAEquip(eId, eLevel, eQuality, eAttributes)
    local equip = {eId, eLevel, eQuality, {}}
    local attri = {}
    attri[1] = eAttributes['spd'] or 0
    attri[2] = eAttributes['hp'] or 0
    attri[3] = eAttributes['atk'] or 0
    attri[4] = eAttributes['def'] or 0
    for k, v in pairs(eAttributes) do
        if k == 'spd' then
            attri[1] = v
        elseif k == 'hp' then
            attri[2] = v
        elseif k == 'atk' then
            attri[3] = v
        elseif k == 'def' then
            attri[4] = v
        else
            if not attri[5] then
                attri[5] = {}
            end
            table.insert(attri[5], {k, v})
        end
    end
    equip[4] = attri

    return equip
end

function crazytankVoApi:getShowedDialogCount()
    return self.allShowedDialogCount
end

function crazytankVoApi:createTank(tankId, isMonster)
    -- local tid = string.format("t%d", tankId)
    local iconStr = "info_IconTank_" .. tankId .. ".png"
    local container = CCSprite:createWithSpriteFrameName("BlackBg.png")
    -- if CTB_Tank_BattleCfg.tankCfg.isPaoTaiFire[tid] then
        -- local ShadowSp = G_addSp(container, getCenterPoint(container), string.format("CTB_Tk%d_Area2_SD.png", tankId), {anchorCcp = Anchor.MiddleCenter})
        --坦克主体
        local MainSp = G_addSp(container, getCenterPoint(container), iconStr, {anchorCcp = Anchor.MiddleCenter})
        --炮管
        -- local PGSp = G_addSp(container, getCenterPoint(container), string.format("CTB_Tk%d_Area2_PG1_Fire1.png", tankId), {anchorCcp = Anchor.MiddleCenter})
        --炮头
        -- local PTSp = G_addSp(container, getCenterPoint(container), string.format("CTB_Tk%d_Area2_PT1.png", tankId), {anchorCcp = Anchor.MiddleCenter})

        -- local frameCount = 12
        -- if tankId == 2 then
        --     frameCount = 9
        -- end

        -- local PTSeekFrameArr = CCArray:create()
        -- local PGSeekFrameArr = CCArray:create()
        -- for k = 1, frameCount do
        --     PTSeekFrameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area2_PT%d.png", tankId, k)))
        --     PGSeekFrameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("CTB_Tk%d_Area2_PG%d_Fire1.png", tankId, k)))
        -- end
        -- local ptAnimation = CCAnimation:createWithSpriteFrames(PTSeekFrameArr)
        -- ptAnimation:setDelayPerUnit(0.35)
        -- local pgAnimation = CCAnimation:createWithSpriteFrames(PGSeekFrameArr)
        -- pgAnimation:setDelayPerUnit(0.35)
        -- local ptAnim = CCAnimate:create(ptAnimation)
        -- local pgAnim = CCAnimate:create(pgAnimation)
        -- PTSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(ptAnim, ptAnim:reverse())))
        -- PGSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(pgAnim, pgAnim:reverse())))

        -- if tid == "t1" then
        --     local RadarSp = G_addSp(container, getCenterPoint(container), "CTB_Tk1_Area2_Radar.png", {anchorCcp = Anchor.MiddleCenter})
        -- end
    -- else
    --     local mainSp = G_addSp(container, getCenterPoint(container), string.format("CTB_Tk%d_Area2_Main1.png", tankId), {anchorCcp = Anchor.MiddleCenter})
    -- end
    if isMonster == false then
        G_setSpriteFlip(container, {x = true, y = false}, false)
    end
    return container
end

function crazytankVoApi:createAirShipEffect(airId,isSp,isTank)
    local sp 
    local container = CCNode:create()
    -- container:setOpacity(0)
    if isSp then        --是单图
        sp = G_addSp(container, getCenterPoint(container), "ac_kxz_eff_" .. airId .. ".png", {tag = 9527,scale=0.85,anchorCcp = Anchor.MiddleCenter})
    elseif isTank then  --如果加在船上
        local mainTankId = crazytankVoApi:getMainTankId()
        local mainTankSp = crazytankVoApi:createTank(mainTankId, false)
        container:addChild(mainTankSp)
        sp = G_addOneEff(container, getCenterPoint(container), 10,"ac_kxz_eff_" .. airId .. "_", {delay = 0.1,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    else
        sp = G_addOneEff(container, getCenterPoint(container), 10,"ac_kxz_eff_" .. airId .. "_", {delay = 0.1, childNum=1, scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    return container
end

--功能解锁判断，根据任务完成情况解锁
function crazytankVoApi:isFuncOpen(fid, ctvo)
    local funcopen = self:getCfg().funcopen
    --砍掉的功能
    if funcopen[fid] and funcopen[fid].task and funcopen[fid].task == -1 then
        return false
    end

    if (not funcopen[fid]) or (not funcopen[fid].task) then
        return true
    end

    local vo = nil
    if ctvo then
        vo = ctvo
    else
        vo = self:getVo()
    end

    local taskId = 0
    if vo.task and type(vo.task) == "table" then
        taskId = (vo.task[1] or 1)
        local taskCfg = self:getTaskCfg(taskId)
        if taskCfg then
            taskId = taskCfg.id - 1
        else
            taskId = taskId - 1
        end
    end

    if taskId < funcopen[fid].task then
        return false, funcopen[fid].task
    end

    return true
end

--检测引导
function crazytankVoApi:checkFuncGuide()
    local addGuide = false
    local funcopen = self:getCfg().funcopen
    for index, value in ipairs(funcopen) do
        local isOpen = self:isFuncOpen(index)
        if isOpen then --解锁了
            if index == 20 then --演武
                if self:isTowerOpen() and not self:checkTowerSpoils() then
                    eventDispatcher:dispatchEvent("crazytank.guide.type" .. index)
                    addGuide = true
                end
            elseif index == 33 then --军团
                if self:isAllianceFuncOpen() then
                    eventDispatcher:dispatchEvent("crazytank.guide.type" .. index)
                    addGuide = true
                end
            else
                eventDispatcher:dispatchEvent("crazytank.guide.type" .. index)
                addGuide = true
            end
        end
    end

    if addGuide and not crazyTankGuideMgr.isGuiding then --不在引导中立即检测
        crazyTankGuideMgr:tick()
    end
end

function crazytankVoApi:setEquipUnlockTipType(newType)
    self.equipRedPointTipType = newType
end
function crazytankVoApi:getEquipUnlockTipType()
    return self.equipRedPointTipType
end
function crazytankVoApi:isTankUnlockTbCheckOne()
    local cfg = self:getCfg()
    local tanklist = cfg.tanklist
    for k, v in pairs(tanklist) do
        if crazytankVoApi:isTankCanReward(v.id) then
            return true
        end
    end
    return false
end

function crazytankVoApi:isTankUnlock(id)
    local vo = self:getVo()
    local cfg = self:getCfg()
    local tanklist = cfg.tanklist
    local concfg = {}
    for k, v in pairs(tanklist) do
        if id == v.id then
            concfg = v
            do break end
        end
    end
    if concfg.condition3 then
        for k, v in pairs(concfg.condition3) do
            if not G_table_contains(vo.haveowned, v) then
                return false
            end
        end
    end
    if concfg.condition1 then
        local eqlsit2 = cfg.eqlsit2
        local count = 0
        for k, v in pairs(vo.haveowned) do
            if eqlsit2[v] then
                if eqlsit2[v].q >= concfg.condition1 then
                    count = count + 1
                end
            end
        end
        if count < concfg.condition2 then
            return false
        end
    end
    if concfg.condition4 then
        if vo and vo.ulimit and vo.ulimit.tb then
            for k,v in pairs(vo.ulimit.tb) do
                if tostring(v) == tostring(self:tankIDConvert(concfg.id,true)) then
                    return true
                end
            end
            -- if G_table_contains(vo.ulimit.tb, tonumber(self:tankIDConvert(concfg.id,true))) then
            --     return true
            -- end
        end
        return false
    end

    return true
end

function crazytankVoApi:getTankUnlockConditionTip(id)
    local vo = self:getVo()
    local cfg = self:getCfg()
    local tanklist = cfg.tanklist
    local concfg = {}
    for k, v in pairs(tanklist) do
        if id == v.id then
            concfg = v
            do break end
        end
    end
    if concfg.condition1 then
        local eqlsit2 = cfg.eqlsit2
        local count = 0
        for k, v in pairs(vo.haveowned) do
            if eqlsit2[v] then
                if eqlsit2[v].q >= concfg.condition1 then
                    count = count + 1
                end
            end
        end
        return getlocal("crazytank_tankunlock_contip1",{count,concfg.condition2,getlocal("crazytank_equip_color"..concfg.condition1)})
    elseif concfg.condition2 then
        return getlocal("crazytank_tankunlock_contip2")
    elseif concfg.condition3 then
        return getlocal("crazytank_tankunlock_contip3")
    elseif concfg.condition4 then
        return getlocal("crazytank_tankunlock_contip4")
    end

    return ""
end

--头像
function crazytankVoApi:getPersonPhotoName(useHead)
    if useHead then

    else
        useHead = self:getHead()
    end

    local pic = "crazy_head_1.png"
    if crazyhCfg.list[useHead] then
        pic = crazyhCfg.list[useHead].pic
    end
    return pic
end

function crazytankVoApi:createPlayerHead(headId, headFrameId, rank, callback)



    -- local photoSp = nil
    -- local headFirst = string.sub(headId, 1, 1)
    -- if headFirst ~= "h" then
    --     headId = "h1"
    -- end

    -- photoSp = self:GetPlayerBgIcon(self:getPersonPhotoName(headId), callback)

    -- if not headFrameId or headFrameId == "" or tonumber(headFrameId) == 0 then
    --     headFrameId = "f1"
    -- end

    -- local frameFirst = string.sub(headFrameId, 1, 1)
    -- if frameFirst ~= "f" then
    --     headFrameId = "f1"
    -- end

    -- local frameSp = self:getPlayerHeadFrameSp(headFrameId)
    -- if frameSp then
    --     frameSp:setPosition(photoSp:getContentSize().width / 2, photoSp:getContentSize().height / 2)
    --     frameSp:setScale((photoSp:getContentSize().width + 15) / frameSp:getContentSize().width)
    --     photoSp:addChild(frameSp)
    -- end

    -- if rank then
    --     local militaryRankIcon = G_addSp(photoSp, ccp(0, 0), string.format("crazytank_rank_small_icon%d.png", rank), {anchorCcp = ccp(0.5, 0.5), scale = 1})
    --     militaryRankIcon:setTag(8888)
    --     G_setP(militaryRankIcon, ccp(G_getW(photoSp) - G_getW(militaryRankIcon, true) * 0.5, G_getH(militaryRankIcon, true) * 0.5))
    -- end

    return photoSp
end

function crazytankVoApi:GetPlayerBgIcon(icon, callback)
    local iconSp = CCSprite:createWithSpriteFrameName(icon)
    if iconSp == nil then
        iconSp = CCSprite:create(icon)
    end
    local iconBg
    if callback then
        iconBg = LuaCCSprite:createWithSpriteFrameName("icon_bg_gray.png", callback)
    else
        iconBg = CCSprite:createWithSpriteFrameName("icon_bg_gray.png")
    end

    iconSp:setPosition(getCenterPoint(iconBg))
    iconBg:addChild(iconSp)
    iconBg:setOpacity(0)

    local iw, ih = G_getW(iconSp), G_getH(iconSp)
    if iw > ih then
        iconSp:setScale((G_getW(iconBg) - 10) / iw)
    else
        iconSp:setScale((G_getH(iconBg) - 10) / ih)
    end

    return iconBg
end

function crazytankVoApi:getPlayerHeadFrameSp(hfid)
    if hfid and crazyfCfg.list[hfid] then
        local function touchHandler() end
        local frameSp = LuaCCSprite:createWithSpriteFrameName(crazyfCfg.list[hfid].pic, touchHandler)
        local HeadFrameCtrl = require "luascript/script/game/gamemodel/player/HeadFrameCtrl"
        HeadFrameCtrl:playHeadFrameAnim(frameSp, sid)
        return frameSp
    end
end

function crazytankVoApi:getMilitaryRank()
    local vo = self:getVo()
    if vo.title and type(vo.title) == "table" and next(vo.title) then
        return vo.title[2] or 0
    end
    return 0
end

function crazytankVoApi:formatCrazytankData(data)
    local vo = crazytankVo:new()
    vo:updateSpecialData(data.crazytank)

    if data.crazytower then
        vo:refreshTower(data.crazytower)
    end

    local crazywkVo = nil
    if data.crazywk then
        local crazytankMineVo = require "luascript/script/game/gamemodel/crazytank/crazytankMineVo"
        crazywkVo = crazytankMineVo:create()
        crazywkVo:updateSpecialData(data.crazywk)
    end

    return vo, crazywkVo
end

--服务器坐骑信息
function crazytankVoApi:getMountData()
    local vo = self:getVo()
    local mount = vo.mount or {}
    return mount
end

--根据槽位找将领信息
function crazytankVoApi:getMountInfoBySlot(slotId)
    local mount = self:getMountData()
    local mmmm = mount.m or {}
    return mmmm[slotId]
end

--最大获取多少将领？
function crazytankVoApi:getMountGetMax()
    local mount = self:getMountData()
    local mmmm = mount.m or {}
    return SizeOfTable(mmmm)
end

--当前携带的
function crazytankVoApi:getCurrentMountUse()
    local mount = self:getMountData()
    return (mount.u or 1)
end

--当前收益是否已满
function crazytankVoApi:getHeroMoneyFullRedPointTipType()
    local totalYield, totalGetYield, getMax
    totalYield, totalGetYield, getMax = self:getExpTotalYield()
    return totalGetYield >= getMax
end
function crazytankVoApi:setHeroMnyFullTipType(newType)
    self.heroMnyFullTipType = newType
end
function crazytankVoApi:getHeroMnyFullTipType()
    return self.heroMnyFullTipType
end


--当前上阵将领ID
function crazytankVoApi:getCurrentMountId(ctvo)
    if ctvo then
        local mount = ctvo.mount or {}
        local u = mount.u or 1
        local m = mount.m or {}
        if m[u] and m[u][1] then
            return m[u][1]
        end
        return 1
    else
        local slot = self:getCurrentMountUse()
        local info = self:getMountInfoBySlot(slot)
        return info[1]
    end
end

--坐骑槽位
function crazytankVoApi:getMountSlot()
    local mountpos = G_clone(self:getCfg().mountpos)
    local mount = self:getMountData()
    mountpos.unlocknum = mountpos.itlpos + (mount.p or 0) --已经解锁的数量

    return mountpos
end

--探索
function crazytankVoApi:getMountExplore()
    local mount = self:getMountData()
    local explore = mount.e or {} --正在探索的
    return explore
end

--探索的状态
function crazytankVoApi:getMountExpStatus(slotId)
    local baseMaxSlot = self:getMountBaseExpMax() --基础最大探索位
    local maxslot = self:getMountExpMax() --最大探索位

    local expSlot = nil
    local expNum = 0 --正在探索的数量
    local status = 0 --可以探索
    local explore = self:getMountExplore() --正在探索的
    if explore and next(explore) then
        for expId, vvv in pairs(explore) do
            if vvv[1] and vvv[1] == slotId then
                status = 1 --正在探索中
                if expId > baseMaxSlot then
                    status = 2 --月卡探索中
                end
                expSlot = expId
            end

            if vvv[1] and vvv[1] > 0 then
                expNum = expNum + 1
            end
        end
    end

    if status ~= 1 and status ~= 2 then
        if expNum >= maxslot then
            status = 3 --探索位已满
        end
    end

    return status, expSlot
end

--当前探索数量和最大探索数量
function crazytankVoApi:getMountExploreNum()
    local maxslot = self:getMountExpMax()
    local explore = self:getMountExplore() --正在探索的

    local expNum = 0
    for _, value in pairs(explore) do
        if value[1] and value[1] > 0 then
            expNum = expNum + 1
        end
    end

    return expNum, maxslot
end

--基础探索位
function crazytankVoApi:getMountBaseExpMax()
    local maxslot = self:getCfg().mountproduct.maxslot --基础探索次数
    return maxslot
end

--探索最大数量
function crazytankVoApi:getMountExpMax()
    local maxslot = self:getMountBaseExpMax()
    --月卡会加个buff
    local buffTb = self:getMonthCardBuff()
    if buffTb then
        maxslot = maxslot + buffTb.mountslot
    end

    return maxslot
end

--探索收益
function crazytankVoApi:getExpYield(currentSlot)
    local ret = {}
    ret.totalYield, ret.totalGetYield, ret.getMax = self:getExpTotalYield()
    ret.curYield = self:getExpYieldBySlot(currentSlot)

    return ret
end

--总收益率
function crazytankVoApi:getExpTotalYield()
    local explore = self:getMountExplore() --正在探索的
    local totalNum = 0 --总收益率
    local totalGetNum = 0 --已经获得
    local cardData = self:getMonthCardData()
    if explore and next(explore) then
        local baseMaxSlot = self:getMountBaseExpMax() --基础最大探索位
        for index, vvv in pairs(explore) do
            if index > baseMaxSlot then --月卡
                if vvv and vvv[1] and vvv[1] > 0 then --槽位id
                    local yield = self:getExpYieldBySlot(vvv[1])
                    if cardData.haveCard then --月卡生效
                        totalNum = totalNum + yield --总收益率
                        local getNum = math.floor(((base.serverTime - vvv[2]) / 3600) * yield)
                        totalGetNum = totalGetNum + getNum
                    else
                        if cardData.endTime and vvv[2] < cardData.endTime then
                            local getNum = math.floor(((cardData.endTime - vvv[2]) / 3600) * yield)
                            totalGetNum = totalGetNum + getNum
                        end
                    end
                end
            else
                if vvv and vvv[1] and vvv[1] > 0 then --槽位id
                    local yield = self:getExpYieldBySlot(vvv[1])
                    totalNum = totalNum + yield --总收益率
                    local getNum = math.floor(((base.serverTime - vvv[2]) / 3600) * yield)
                    totalGetNum = totalGetNum + getNum
                end
            end
        end
    end
    local mount = self:getMountData()
    totalGetNum = totalGetNum + (mount.ec or 0) --把换坐骑产生的加上
    local mountgrassmax = self:getCfg().mountproduct.mountgrassmax
    if totalGetNum > mountgrassmax then --不能超过上限
        totalGetNum = mountgrassmax
    end

    return totalNum, totalGetNum, mountgrassmax
end

--根据槽位找收益率
function crazytankVoApi:getExpYieldBySlot(slotId)
    local mountslvup = self:getCfg().mountslvup --坐骑升级属性
    local info = self:getMountInfoBySlot(slotId)
    if info and info[1] > 0 then --将领id
        local hero = self:getMountCfgById(info[1])
        local product = mountslvup[hero.ra].product
        return product
    end
    return 0
end

--根据ID获取坐骑
function crazytankVoApi:getMountCfgById(mountId)
    local mountslist = self:getCfg().mountslist
    return mountslist[mountId]
end

--获取坐骑列表
function crazytankVoApi:getMountList()
    local sortArr = {"atk", "hp", "def", "bs", "ca", "da", "dg", "cr", "vt"} --排序用的

    local slotData = self:getMountSlot()
    local maxpos = slotData.maxpos --最大数量
    local mountList = {}
    local currentUse = self:getCurrentMountUse()
    for slotId = 1, maxpos do
        local item = {}
        if slotId <= slotData.unlocknum then
            item.unlock = true --解锁了
            local info = self:getMountInfoBySlot(slotId)
            if info then
                item.slotId = slotId
                item.id = info[1] -- mountslist
                item.lv = info[2] or 0 --等级

                local heroInfo = self:getMountCfgById(item.id)
                item.ra = heroInfo.ra
                item.name = crazytankVoApi:getMountNameStr(item.id)
                item.pic = "crazytank_mount_head" .. item.id .. ".png"

                --统计下属性
                local attTb = self:getMountAtt(item.id, item.lv, info[3])
                local att = {}
                for _, key in ipairs(sortArr) do
                    if attTb[key] then
                        local attItem = {}
                        attItem.key = key
                        attItem.value = attTb[key]
                        table.insert(att, attItem)
                    end
                end
                item.att = att

                if currentUse == slotId then
                    item.use = true --当前正在上阵使用
                end

                item.exploreStatus, item.expSlot = self:getMountExpStatus(slotId) --探索状态
                item.lvup = self:getMountLvupData(item.id, item.lv) --升级信息
            end
        end
        table.insert(mountList, item)
    end

    return mountList
end

--获取坐骑属性
--mountId:坐骑id
--currentLevel:当前等级
--adatt:附加属性
function crazytankVoApi:getMountAtt(mountId, currentLevel, adatt)
    local mountjcsx = self:getCfg().mountjcsx --坐骑基础属性
    local mountslvup = self:getCfg().mountslvup --坐骑升级属性

    local heroInfo = self:getMountCfgById(mountId)
    local mountslvupItem = mountslvup[heroInfo.ra]
    local attTb = {} --基础属性
    for ___, attKey in ipairs(mountjcsx) do
        local baseValue = mountslvupItem.itxs -- 初始属性 0级就有
        for lv = 1, currentLevel do --每级提升属性
            baseValue = baseValue + mountslvupItem.lvsx
        end
        attTb[attKey] = baseValue
    end

    if attTb[heroInfo.extra] then --额外属性
        attTb[heroInfo.extra] = attTb[heroInfo.extra] + heroInfo.extranum
    else
        attTb[heroInfo.extra] = heroInfo.extranum
    end

    --把随机出来的属性加上
    if adatt and next(adatt) then
        for attKey, value in pairs(adatt) do
            if attTb[attKey] then
                attTb[attKey] = attTb[attKey] + value
            else
                attTb[attKey] = value
            end
        end
    end
    return attTb
end

--升级信息
function crazytankVoApi:getMountLvupData(mountId, currentLevel)
    local mountsj = self:getCfg().mountsj --坐骑阶级
    local adv = math.floor(currentLevel / mountsj) --当前阶
    local cellNum = currentLevel % mountsj --显示几个绿格子
    local heroInfo = self:getMountCfgById(mountId)
    local mountlv = self:getCfg().mountlv --坐骑等级-不同品质最大等级不同
    local item = G_clone(mountlv[heroInfo.ra])
    item.adv = adv
    if currentLevel == item.maxlv then
        cellNum = mountsj
    end
    item.cellNum = cellNum

    return item
end

--将领免费招募 红点提示，每次进游戏只有一次
function crazytankVoApi:isShowGetMountFreeTip( )
    --已经点开过
    if self.getMountFreeTip and self.getMountFreeTip == 1 then
        return false
    end

    local normal = crazytankVoApi:getMountNormalRecruit()
    if normal.status == 1 then
        return true
    end
    return false
end
function crazytankVoApi:setOneceShowGetMountFreeTip(newType)
    self.getMountFreeTip = newType
end


--能招募的将领
function crazytankVoApi:getMountRecruitList()
    local mount = self:getMountData()
    local canGet = mount.g or {}
    return canGet
end

--普通招募的数据
function crazytankVoApi:getMountNormalRecruit()
    local mount = self:getMountData()
    local gts = mount.gts --最近一次免费的时间
    local rf = mount.rf or {}
    local normalNum = rf[1] or 0 --刷新次数
    local time = rf[3] --凌晨时间戳
    local mountrefmax = self:getCfg().mountrefmax --坐骑每日刷新上限
    local residue = mountrefmax - normalNum --剩余次数
    local pay = self:getCfg().mountref1.r1 --花费数量
    local mountregoldp = self:getCfg().mountregoldp --坐骑金币免费刷间隔

    local lefttime = nil
    local status = nil
    if not gts then --免费
        status = 1
    else
        local freeEndTime = gts + mountregoldp

        if base.serverTime < freeEndTime then --倒计时中 不免费
            status = 2
            lefttime = freeEndTime - base.serverTime
        else --免费
            status = 1
        end
    end

    if residue == 0 then --今天全领完了
        status = 0
    end

    local ret = {}
    ret.residue = residue --剩余次数
    ret.max = mountrefmax --最大次数
    ret.status = status
    ret.pay = pay
    ret.lefttime = lefttime --倒计时

    return ret
end

--高级招募数据
function crazytankVoApi:getMountHighRecruit()
    local mount = self:getMountData()
    local rf = mount.rf or {}
    local normalNum = rf[2] or 0 --刷新次数
    local time = rf[3] --凌晨时间戳
    local mountrefmax = self:getCfg().mountrefmax --坐骑每日刷新上限
    local residue = mountrefmax - normalNum --剩余次数
    local pay = self:getCfg().mountref2.b1 --花费数量
    local status = 1 --可以买
    if residue == 0 then --今天全领完了
        status = 0
    end

    local ret = {}
    ret.residue = residue --剩余次数
    ret.max = mountrefmax --最大次数
    ret.status = status
    ret.pay = pay

    return ret
end

--招募-跨天把数据清除下
function crazytankVoApi:checkMountRecruit()
    local mount = self:getMountData()
    local rf = mount.rf or {}
    local time = rf[3]
    if time and G_getWeeTs(time) ~= G_getWeeTs(base.serverTime) then --跨天
        mount.rf = nil
    end
end

--招募大奖概率
function crazytankVoApi:getMountBigPercent()
    local mount = self:getMountData()
    local gc = mount.gc or 0
    local mountrednum = self:getCfg().mountrednum

    local current = gc
    if current > mountrednum then
        current = mountrednum
    end

    local ret = {}
    ret.max = mountrednum
    ret.current = current
    ret.percent = math.floor(current / mountrednum * 100)
    return ret
end

--放生返还 固定饭50%
function crazytankVoApi:getMountFreeBack(mountId, level)
    local heroInfo = self:getMountCfgById(mountId)
    local mountlv = self:getCfg().mountlv --坐骑等级-不同品质最大等级不同
    local item = mountlv[heroInfo.ra]
    local backNum = 0
    for index = 1, level do
        local num = item.costnum[index]
        if num then
            backNum = backNum + num
        end
    end

    backNum = math.floor(backNum * 0.5)

    local ret = {}
    ret.num = backNum
    ret.key = item.cost
    ret.ra = heroInfo.ra
    return ret
end

--关闭疯狂小队系统所有已打开的面板
function crazytankVoApi:closeAllShowedDialog()
    for k, v in pairs(self.allShowedDialogTb) do
        if v and v.closeNew and type(v.closeNew) == "function" then
            v:closeNew()
        elseif v and v.close and type(v.close) == "function" then
            v:close()
        end
    end
end

function crazytankVoApi:addShowedDialog(dialog)
    table.insert(self.allShowedDialogTb, dialog)
    self.allShowedDialogCount = self.allShowedDialogCount + 1
end

function crazytankVoApi:removeShowedDialog(dialog)
    for k, v in pairs(self.allShowedDialogTb) do
        if v == dialog then
            table.remove(self.allShowedDialogTb, k)
            self.allShowedDialogCount = self.allShowedDialogCount - 1
            break
        end
    end
end

function crazytankVoApi:jumpToFunction(fid, layerNum)
    self:closeAllShowedDialog()

    if fid == "airship" then
        if not self:isFuncOpen(4) then
            do return end
        end

        local crazytankAirshipSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankAirshipSmallDialog")
        crazytankAirshipSmallDialog:showAirshipAtrributesDialog(layerNum)
    elseif fid == "mount" or fid == "z1" then --将领
        if not self:isFuncOpen(12) then
            do return end
        end
        self:openMountDialog(layerNum)
    elseif fid == "equip" or fid == "bx" or fid == "ce" or fid == "fe" or fid == "lv" or fid == "ep" then
    elseif fid == "p1" or fid == "p2" then --竞技场
        crazytankVoApi:sockRequest("arena.get", {page = 1}, function (...)

            local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
            crazytankArenaSmallDialog:showArenaRankDialog(layerNum)

        end)
    elseif fid == "c1" then --升级飞艇

    end
end

--将领首充礼包
function crazytankVoApi:getMountFirstGiftData()
    local cfg = self:getCfg()
    local vo = self:getVo()
    local active = vo.active or {}
    local mf = active.mf or {} --是否购买

    local buyNum = 0
    local mountgf = G_clone(cfg.mountgf)
    for _, info in ipairs(mountgf) do
        info.rewardList = FormatItem(info.r)
        local isBuy = false
        local sID = "i" .. info.id
        if mf[sID] and mf[sID] == 1 then
            isBuy = true
            buyNum = buyNum + 1
        end
        info.isBuy = isBuy
    end

    local allBuy = false --全都买过？
    if buyNum >= SizeOfTable(cfg.mountgf) then
        allBuy = true
    end

    return mountgf, allBuy
end

--宠物首充礼包
function crazytankVoApi:getPetFirstGiftData()
    local cfg = self:getActivityCfg()
    local vo = self:getVo()
    local active = vo.active or {}
    local pf = active.pf or {} --是否购买

    local buyNum = 0
    local petgf = G_clone(cfg.petgf)
    for _, info in ipairs(petgf) do
        info.rewardList = FormatItem(info.r)
        local isBuy = false
        local sID = "i" .. info.id
        if pf[sID] and pf[sID] == 1 then
            isBuy = true
            buyNum = buyNum + 1
        end
        info.isBuy = isBuy
    end

    local allBuy = false --全都买过？
    if buyNum >= SizeOfTable(cfg.petgf) then
        allBuy = true
    end
    -- dump(petgf, "petgf ===>")
    return petgf, allBuy
end
function crazytankVoApi:gethbFinishedNum(hbid)
    local num = 0
    local vo, cfg = self:getVo(), self:getCfg()
    local active = vo.active or {}
    local bk = active.bk or {} --手册数据

    local maxNum = SizeOfTable(value.conditionnum)
    local getIndex = bk[value.condition] or 0 --领取到哪里

    local compareNum = nil
    if value.condition == "lv" then --角色等级
        compareNum = level
    elseif value.condition == "bl" then --宝箱等级
        compareNum = boxlv
    elseif value.condition == "pj" then --竞技场累计胜场
        compareNum = self:getArenaTotalWin()
    elseif value.condition == "pl" then --冒险通关
        compareNum = adventure[1]
    elseif value.condition == "wl" then --翅膀等级
        local _, tmp = self:getAirshipAdvanceLevelInfo()
        compareNum = tmp
    elseif value.condition == "zl" then --战斗力
        compareNum = self:getPower()
    end

    local nextIndex = getIndex + 1 --将要领取
    conditionnum = value.conditionnum[nextIndex]
end

--塔 排行
function crazytankVoApi:getTowerRankList()
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local ranklist = crazytower.ranklist
    return ranklist or {}
end

--塔 本周最高记录
function crazytankVoApi:getTowerPassMax()
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    return (crazytower.max or 0)
end

--塔 当前已过关卡
function crazytankVoApi:getTowerPass()
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    return (crazytower.cid or 0)
end

--塔 现在要打哪层
function crazytankVoApi:getTowerFightLevel()
    local cid = self:getTowerPass()
    local fightId = nil --这次要打的
    if self:isTowerFinish() then
        fightId = cid
    else
        fightId = cid + 1
    end

    return fightId
end

--是否通关？
function crazytankVoApi:isTowerFinish()
    local levelPve = self:getTowerCfg().levelPve
    local pass = self:getTowerPass()
    if pass >= SizeOfTable(levelPve) then
        return true
    end
end

--塔 本周剩余进场次数
function crazytankVoApi:getTowerSurplus()
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local rest = info.rest or 0 --重置次数
    local weekmax = self:getTowerCfg().towerchall.weekmax --每周最大轮次
    local num = weekmax - rest
    local maxPassNum = self:getTowerPassMax()
    local passNum = self:getTowerPass()
    if maxPassNum == 0 and passNum == 0 then --本周一次没玩过

    else --玩过
        num = num - 1
    end

    return num
end

--购买挑战币数据
function crazytankVoApi:getTowerChallCoinData()
    local towerchall = G_clone(self:getTowerCfg().towerchall)
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local bc = info.bc or 0 --购买过挑战币的次数
    towerchall.bc = bc

    return towerchall
end

--塔 挑战层信息
function crazytankVoApi:getTowerBossDetails()
    local levelPve = self:getTowerCfg().levelPve
    local fightId = self:getTowerFightLevel() --这次要打的
    return levelPve[fightId]
end

--塔 战利品槽数量
function crazytankVoApi:getTowerSpoilsSlot()
    local itlpos = self:getTowerCfg().towerbuffpos.itlpos
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local pos = crazytower.pos or 0
    return (itlpos + pos)
end

--塔 我的战利品信息
function crazytankVoApi:getTowerMySpoils()
    local unlockNum = self:getTowerSpoilsSlot() --解锁的槽
    local buffmaxlv = self:getTowerCfg().buffmaxlv --试炼buff最大等级
    local towerbuffpos = self:getTowerCfg().towerbuffpos
    local towerbuff = self:getTowerCfg().towerbuff
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local ubuff = info.ubuff or {}
    local getnum = 0 --已经获取的数量
    local slotsList = {}
    for index = 1, towerbuffpos.maxpos do
        local item = {}
        if index <= unlockNum then --这个位置解锁了

            local spoils = ubuff[index]
            if spoils and next(spoils) then
                local id = spoils[1] --战利品ID
                local lv = spoils[2] --战利品等级
                item = G_clone(towerbuff[id])
                item.id = id
                item.lv = lv
                item.index = index
                if item.lv >= buffmaxlv then
                    item.isMaxLv = true --最大等级了
                end
                getnum = getnum + 1
            end
            item.unlock = true
        end

        table.insert(slotsList, item)
    end

    return slotsList, getnum
end

--塔 解锁槽位花费
function crazytankVoApi:getTowerUnlockPay()
    local cost = self:getTowerCfg().towerbuffpos.cost
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local pos = crazytower.pos or 0

    local ret = {}
    ret.pay = cost[pos + 1] --支付数量
    ret.propId = self:getTowerCfg().towerprop --使用的道具ID
    return ret
end

--塔 本次攻打是否要花道具
function crazytankVoApi:checkTowerFight()
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local r = info.r
    if r and r == -1 then
        return true --要花道具了
    end
end

--塔 检测是否有未选的战利品
function crazytankVoApi:checkTowerSpoils()
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local buff = info.buff or {}

    if buff and next(buff) then
        return true
    end
end

--塔 待选择的战利品
function crazytankVoApi:getTowerSelectSpoils()
    local towerbuff = self:getTowerCfg().towerbuff
    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local buff = info.buff or {}

    local selectList = {}
    for index, value in ipairs(buff) do
        local item = G_clone(towerbuff[value])
        item.lv = 1
        item.index = index
        item.id = value
        table.insert(selectList, item)
    end

    return selectList
end

--塔 战利品是否满了
function crazytankVoApi:checkTowerFull()
    local _, getNum = self:getTowerMySpoils()
    local unlockNum = self:getTowerSpoilsSlot() --解锁的槽
    if getNum >= unlockNum then
        return true --没位置了
    end
end

--塔 是否给已有战利品升级？
function crazytankVoApi:checkTowerUpLv(spoliId)
    local slotsList = self:getTowerMySpoils()

    for _, item in pairs(slotsList) do
        if item.id and spoliId and spoliId == item.id then
            return true, item.isMaxLv
        end
    end
end

--塔 商店
function crazytankVoApi:getTowerShopData()
    local towerprop = self:getTowerCfg().towerprop --消耗的道具
    local propNum = self:getPropNum(towerprop) --拥有的数量

    local vo = self:getVo()
    local crazytower = vo.crazytower or {}
    local info = crazytower.info or {}
    local shop = info.shop or {}

    local towershop = G_clone(self:getTowerCfg().towershop)

    for key, item in ipairs(towershop) do
        local status = 0 --不可以买
        local buyNum = shop["i" .. key] or 0

        local max = nil
        if item.num ~= 0 then
            max = math.floor(propNum / item.num)
        else
            if item.limit then
                max = item.limit
            else
                --走到这配置表就错了
            end
        end

        if item.limit then
            --判断下是否超过限购
            if buyNum >= item.limit then
                status = 3 --不可以买
            else
                if propNum >= item.num then
                    status = 1 --可以买

                    local lastNum = item.limit - buyNum
                    if max > lastNum then
                        max = lastNum
                    end
                else --不可以买

                end
            end
        else
            if propNum >= item.num then
                status = 1 --可以买
            end
        end
        item.max = max --最大购买数量
        item.status = status
        item.reward = FormatItem(item.r)[1]
        item.buyNum = buyNum
    end

    return towershop, propNum, towerprop
end

--转换属性花费
function crazytankVoApi:getTowerProvideChangePay()
    local syschange = self:getTowerCfg().syschange
    local total = self:getTowerProvideTotalLv() --总等级
    local num = math.ceil(syschange[2] * total)
    local payTb = {}
    payTb.propId = syschange[1]
    payTb.num = num
    return payTb
end

--塔 获取指定系统等级
function crazytankVoApi:getTowerProvideLv(index, ctvo)
    local vo = ctvo or self:getVo()
    local crazytower = vo.crazytower or {}
    local attr = crazytower.attr or {}
    local list = attr.list or {}
    return (list[index] or 0)
end

--塔 养成的品质
function crazytankVoApi:getTowerProvideQuality(ctvo)
    local total = self:getTowerProvideTotalLv(ctvo)
    local targetLvList = self:getTowerCfg().rachange[1]
    local qualityList = self:getTowerCfg().rachange[2]

    local index = 1
    for idx, needLv in ipairs(targetLvList) do
        if total < needLv then
            break
        end
        index = idx
    end

    return qualityList[index]
end

--塔 养成总等级
function crazytankVoApi:getTowerProvideTotalLv(ctvo)
    local total = 0
    local syslist = self:getTowerCfg().syslist
    for index, _ in ipairs(syslist) do
        total = total + self:getTowerProvideLv(index, ctvo)
    end
    return total
end

--塔 当前使用的作战属性
function crazytankVoApi:getTowerProvideCurrentFight(ctvo)
    local sysfightmo = self:getTowerCfg().sysfightmo --默认属性
    local vo = ctvo or self:getVo()
    local crazytower = vo.crazytower or {}
    local attr = crazytower.attr or {}
    local fid = attr.fid or sysfightmo -- 主作战属性
    local freeFlag = attr.f --有值就不免费
    return fid, freeFlag
end

--塔 作战属性
function crazytankVoApi:getTowerProvideFight(ctvo)
    local sysfightvalue = self:getTowerCfg().sysfightvalue --试炼作战属性=总等级*数值
    local sysfightitl = self:getTowerCfg().sysfightitl
    local sysfight = self:getTowerCfg().sysfight ----试炼作战属性选择
    local fid, freeFlag = self:getTowerProvideCurrentFight(ctvo) -- 主作战属性
    local total = self:getTowerProvideTotalLv(ctvo) --总等级

    local currentValue = sysfightitl + sysfightvalue * total
    local list = {}
    for index, attrKey in ipairs(sysfight) do
        local item = {}
        item.index = index
        item.attrKey = attrKey
        item.value = currentValue
        if fid and index == fid then
            item.use = true
        end
        if freeFlag and freeFlag > 0 then
            --不免费了
        else
            item.isFree = true
        end
        table.insert(list, item)
    end

    return list
end

--塔 当前作战属性
function crazytankVoApi:getTowerProvideCurrentFightAtt(ctvo)
    local fid = self:getTowerProvideCurrentFight(ctvo)
    if fid then
        local fightAttList = self:getTowerProvideFight(ctvo)
        return fightAttList[fid]
    end
    return {}
end

--塔 系统信息
function crazytankVoApi:getTowerProvideSys(ctvo)
    local syslist = self:getTowerCfg().syslist
    local syslv = self:getTowerCfg().syslv
    local total = self:getTowerProvideTotalLv(ctvo) --总等级
    local maxLv = SizeOfTable(syslv)

    local list = {}
    for index, info in ipairs(syslist) do
        local item = {}
        item.lv = self:getTowerProvideLv(index, ctvo)
        item.key = info.sx[1]
        item.value = info.extranum[1] * item.lv
        item.costKey = info.cost

        item.extranum = info.extranum[1]
        if info.unlcok then --是否解锁？
            if total >= info.unlcok then
                item.isOpen = true
            else
                item.unlcok = info.unlcok
            end
        else
            item.isOpen = true
        end

        local nextLv = item.lv + 1
        if item.lv >= maxLv then
            item.isMaxLv = true --满级了
            nextLv = maxLv
        end
        item.upNeed = syslv[nextLv]

        table.insert(list, item)
    end

    return list
end

function crazytankVoApi:FormatItem(reward)
    local rewardList = FormatItem(reward, nil, true)
    for k, v in pairs(rewardList) do
        if v.type == "u" and v.key == "b1" then
            v.bgname = "crazytank_eq4.png"
            do break end
        end
    end
    return rewardList
end

function crazytankVoApi:showPlayerDetail(arenaType, player, layerNum)
    local taruid = tonumber(player.uid)
    if taruid > 1000000 then
        if arenaType == 1 then
            crazytankVoApi:sockRequest("equip.getuse", {taruid = taruid}, function (data)

                if data.tarcrazytank then
                    data.tarcrazytank.player = player
                    local pdata = {}
                    pdata.crazytank = data.tarcrazytank
                    pdata.crazytower = data.tarcrazytower
                    pdata.crazywk = data.tarcrazywk

                    local crazytankPlayerDetailSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPlayerDetailSmallDialog")
                    crazytankPlayerDetailSmallDialog:showPlayerDetailDialog(pdata, layerNum)
                end

            end)
        elseif arenaType == 2 then
            local function getuserinfo()
                crazytankVoApi:kuafuSockRequest(taruid, function (data)
                    if data.user and data.user.crazytank then
                        local pdata = {}
                        pdata.crazytank = data.user.crazytank
                        pdata.crazytower = data.user.crazytower
                        pdata.crazywk = data.user.crazywk
                        pdata.crazytank.player = player
                        if data.user.attr then --跨服存储的玩家属性详情
                            pdata.crazytank.attributesDetail = data.user.attr
                        end

                        local crazytankPlayerDetailSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPlayerDetailSmallDialog")
                        crazytankPlayerDetailSmallDialog:showPlayerDetailDialog(pdata, layerNum)
                    end
                end)
            end
            if self.kfSocketConnected ~= true then
                if self.kfhost and self.kfport then
                    self:connectKuafuSocket(function (...)
                        getuserinfo()
                    end)
                end
            else
                getuserinfo()
            end
        end
    else
        G_showTipsDialog(getlocal("crazytank_playerinfonull"))
    end
end

function crazytankVoApi:formatDate(dateNum)--返回key是年月日的表格，参数是年月日八位数字
    local resultTb = {}
    resultTb.year = tonumber(string.sub(tostring(dateNum), 1, 4))
    resultTb.month = tonumber(string.sub(tostring(dateNum), 5, 6))
    resultTb.day = tonumber(string.sub(tostring(dateNum), 7, 8))
    return resultTb
end

function crazytankVoApi:minusDate(dateA, dateB)--B减A，剩余几天
    local monthTb = {31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
    if dateA.year % 4 == 0 then
        monthTb = {31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31}
    end
    if dateB.month and dateA.month and dateB.day and dateA.day then
        local temp1, temp2 = dateB.day, dateA.day
        if dateB.month > dateA.month then
            for i = dateA.month, dateB.month - 1, 1 do
                temp1 = temp1 + monthTb[i]
            end
        elseif dateB.month < dateA.month then
            return 0
        end
        return math.max((temp1 - temp2), 0)
    end

    return 0
end

function crazytankVoApi:checkBattlePassState(type)--type1关卡战令，2pvp战令 3任务战令，返回是否在活动期内以及当前战令版本
    if type == 1 then
    

    end
    -- local activeCfg = self:getActivityCfg()
    -- local vo = self:getActiveVo()
    -- function compareDate(dateA, dateB) --A大于等于B返回true
    --     if dateA.year > dateB.year then
    --         return true
    --     elseif dateA.year == dateB.year then
    --         if dateA.month > dateB.month then
    --             return true
    --         elseif dateA.month == dateB.month then
    --             if dateA.day >= dateB.day then
    --                 return true
    --             else
    --                 return false
    --             end
    --         else
    --             return false
    --         end
    --     else
    --         return false
    --     end
    -- end
    -- if type == 1 then
    --     local curTime = base.serverTime
    --     local startTime = self.battlePassOpenTime
    --     local version = vo.bp1Ver
    --     local endTime
    --     if startTime == nil or startTime == 0 then
    --         return false, version
    --     end
    --     if version > 1 then
    --         startTime = vo.bp1St
    --     end
    --     endTime = startTime + activeCfg.aclv[version].times * 86400
    --     if startTime <= curTime and curTime < endTime then
    --         vo:setStEt(startTime, endTime, type)
    --         return true, version
    --     end
    --     startTime = endTime
    --     vo:setStEt(startTime, endTime, type)
    --     return false, version
    -- elseif type == 2 then
    --     -- local curTime = G_getDate(base.serverTime)
    --     -- local openTime = activeCfg.acpvpopen
    --     -- local changeCfgTime = activeCfg.acpvpchange[1].rf
    --     -- local version = vo.bp2Ver

    --     -- if compareDate(curTime, self:formatDate(openTime)) == false then
    --     --     return false, version
    --     -- else
    --         return true, 1--version
    --     -- end
    -- elseif type == 3 then
    --     local curTime = G_getDate(base.serverTime)
    --     local openTime = activeCfg.rwzlopen
    --     local changeCfgTime = activeCfg.rwzlchange[1].rf
    --     local version = vo.bp3Ver
    --     if compareDate(curTime, self:formatDate(openTime)) == false then
    --         return false, version
    --     else
    --         return true, version
    --     end
    -- end
end

function crazytankVoApi:updateActiveData(data)
    local vo = self:getActiveVo()
    vo:refresh(data)
end

function crazytankVoApi:openBattlePassSD(bpType, layerNum)
    local function showPassSD()
        require "luascript/script/game/scene/gamedialog/crazytank/crazytankBattlePassDialog"
        local td = crazytankBattlePassDialog:new(bpType, layerNum)
        local tbArr = {}
        local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tbArr, nil, nil, getlocal("crazytank_battlePass"..bpType.."_title"), true, layerNum)
        sceneGame:addChild(dialog, layerNum)
    end
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self:updateActiveData(sData.data)
            if bpType == 3 then
                socketHelper:crazyTankTask_refresh(function (fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        self:updateActiveData(sData.data)
                        showPassSD()
                    end
                end)
            else
                showPassSD()
            end
        end
    end
    socketHelper:crazyTankBP_refresh(socketCallback)
end

function crazytankVoApi:checkCanZG(type) --关卡战令，是否显示往期高级奖励购买入口。判断是否已经购买高级奖励，是否有未领取的高级奖励
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    local isOpen, curCfg = self:checkBattlePassState(type)
    if isOpen == true then
        if curCfg > 1 then
            for i = 1, curCfg - 1, 1 do
                if vo.bp1VIPTb["k"..i] == nil then
                    if vo.bp1LvLog["d"..i] and vo.bp1LvLog["d"..i] > 0 then
                        return true
                    end
                end
            end
            return false
        end
        return false
    end
    return false
end

function crazytankVoApi:openRZGSD(layerNum, callBack)
    local params = {}
    params.layerNum = layerNum + 1
    params.titleStr = getlocal("crazytank_battlePass_lb1")
    params.width = 570
    params.height = 480

    params.dataTb = {}
    params.dataTb.callFunc = callBack

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankBattlePassRZGSD"
    local td = crazytankBattlePassRZGSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankVoApi:getBattlePassZGState(type, ZGIdx) --0未购买（可购买） 1已购买在生效期间
    local vo = self:getVo()
    if type == 1 then
        return vo.active.giftCharge[1] or 0
        -- local state, version = self:checkBattlePassState(type)
        -- if vo.bp1VIPTb and vo.bp1VIPTb["k"..version] and vo.bp1VIPTb["k"..version] == 1 then
        --     return 1
        -- end
        -- return 0
    elseif type == 2 then
        return vo.bp2VIPTime
    elseif type == 3 then
        if ZGIdx == 2 then
            return vo.bp3ZG2
        elseif ZGIdx == 3 then
            return vo.bp3ZG3
        end
        return 0
    end
end

function crazytankVoApi:getBattlePassRewardState(type, idx, rewardType) --0未解锁 1已解锁 2已领取
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    if type == 1 then
        local temp1, temp2 = self:checkBattlePassState(type)
        local curLv = vo.bp1Lv
        local needLv = activeCfg.aclvlist[idx].num
        if curLv >= needLv then
            if rewardType == 1 then--免费奖励
                if vo.bp1Log and vo.bp1Log.w1 and vo.bp1Log.w1 >= idx then
                    return 2
                end
            elseif rewardType == 2 then--付费奖励
                if vo.bp1Log and vo.bp1Log.w2 and vo.bp1Log.w2 >= idx then
                    return 2
                end
                if self:getBattlePassZGState(type) == 0 then
                    return 0
                end
            end
            return 1
        else
            return 0
        end
    elseif type == 2 then
        local temp1, temp2 = self:checkBattlePassState(type)
        local curPro = vo.bp2EXP
        local lvCfg = activeCfg.acpvplist[temp2][idx]
        local needExp = activeCfg.acpvpexp[lvCfg.lv]
        if curPro >= needExp then
            if rewardType == 1 then--免费奖励
                if vo.bp2Log["w"..idx] then
                    return 2
                end
            elseif rewardType == 2 then--付费奖励
                if vo.bp2Log["w"..idx] and vo.bp2Log["w"..idx] == 2 then
                    return 2
                end
                if self:getBattlePassZGState(type) == 0 then
                    return 0
                end
            end
            return 1
        else
            return 0
        end
    elseif type == 3 then
        local temp1, temp2 = self:checkBattlePassState(type)
        local curPro = vo.bp3Score
        local lvCfg = activeCfg.rwreward[temp2][idx]
        local needExp = activeCfg.rwexp[lvCfg.mb]
        if curPro >= needExp then
            if rewardType == 1 then--免费奖励
                if vo.bp3Log[1] and vo.bp3Log[1] >= idx then
                    return 2
                end
            elseif rewardType == 3 then--付费奖励
                if vo.bp3Log[2] and vo.bp3Log[2] >= idx then
                    return 2
                end
                if self:getBattlePassZGState(type, 2) == 0 then
                    return 0
                end
            elseif rewardType == 2 then--军费奖励
                if vo.bp3Log[3] and vo.bp3Log[3] >= idx then
                    return 2
                end
                if self:getBattlePassZGState(type, 3) == 0 then
                    return 0
                end
            end
            return 1
        else
            return 0
        end
    end
end

function crazytankVoApi:getBattlePassPro(type)--当前值，升级所需值，当前等级
    if type == 1 then

    elseif type == 2 then
        local temp1, temp2 = self:checkBattlePassState(type)
        local vo = self:getActiveVo()
        local activeCfg = self:getActivityCfg()
        local result1 = activeCfg.acpvpexp[#activeCfg.acpvpexp] - activeCfg.acpvpexp[#activeCfg.acpvpexp - 1]
        local result2 = activeCfg.acpvpexp[#activeCfg.acpvpexp] - activeCfg.acpvpexp[#activeCfg.acpvpexp - 1]
        local result3 = #activeCfg.acpvpexp
        for k, v in pairs(activeCfg.acpvpexp) do
            if vo.bp2EXP < v then
                result2 = v
                result3 = k - 1
                if k - 1 > 0 then
                    result1 = vo.bp2EXP - activeCfg.acpvpexp[k - 1]
                    result2 = v - activeCfg.acpvpexp[k - 1]
                else
                    result1 = vo.bp2EXP
                end
                break
            end
        end
        return result1, result2, result3
    elseif type == 3 then
        local temp1, temp2 = self:checkBattlePassState(type)
        local vo = self:getActiveVo()
        local activeCfg = self:getActivityCfg()
        local result1 = activeCfg.rwexp[#activeCfg.rwexp] - activeCfg.rwexp[#activeCfg.rwexp - 1]
        local result2 = activeCfg.rwexp[#activeCfg.rwexp] - activeCfg.rwexp[#activeCfg.rwexp - 1]
        local result3 = #activeCfg.rwexp
        for k, v in pairs(activeCfg.rwexp) do
            if vo.bp3Score < v then
                result2 = v
                result3 = k - 1
                if k - 1 > 0 then
                    result1 = vo.bp3Score - activeCfg.rwexp[k - 1]
                    result2 = v - activeCfg.rwexp[k - 1]
                else
                    result1 = vo.bp3Score
                end
                break
            end
        end
        return result1, result2, result3
    end
end

--购买 国外的用这个买
function crazytankVoApi:buy(packId, cost, callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret and sData.data then
            self:updateActiveData(sData.data)
            playerVoApi:setGems(playerVoApi:getGems() - cost)
            if sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:crazyTankBP_buy(packId, socketCallback)
end

function crazytankVoApi:showTaskSD(layerNum, closeCallBack)
    local params = {}
    params.layerNum = layerNum + 1
    params.titleStr = getlocal("task")
    params.width = 546
    params.height = 765
    params.closeCallBack = closeCallBack
    params.isCrazyTank = true

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankTaskSD"
    local td = crazytankTaskSD:new()
    local initData = {isCrazyTank = params.isCrazyTank,closeCallBack = params.closeCallBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    self:sockRequest("get", {}, function ()
        td:init(initData)
    end)
end

function crazytankVoApi:getTaskPro(type) --获取任务奖励进度条进度 1每日2每周 返回进度 进度数值 上限数值
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    local result1, result2, result3
    if type == 1 then
        result2 = vo.task1Score
        result3 = activeCfg.dailyre[#activeCfg.dailyre].mb
    elseif type == 2 then
        result2 = vo.task2Score
        result3 = activeCfg.weeklre[#activeCfg.weeklre].mb
    end
    result1 = result2 / result3
    return result1, result2, result3
end

--跨服请求数据
function crazytankVoApi:kuafuSockRequest(targetuid, callback)
    socketHelper2:crazykarenaGetUserinfo(self.roomid, targetuid, function (fn, data)

        local ret, sData = base:checkServerData2(data)
        if ret then
            if callback and type(callback) == "function" then
                callback(sData.data)
            end
        end

    end,self.vo.st)
end

--跨服连接
function crazytankVoApi:connectKuafuSocket(onConnectedCallback)
    require "luascript/script/netapi/socketHelper2"
    socketHelper2:socketConnect(self.kfhost, self.kfport, function (...)

        print("疯狂小队巅峰竞技场 成功连接socket2!")
        self.kfSocketConnected = true

        if onConnectedCallback and type(onConnectedCallback) == "function" then
            onConnectedCallback()
        end

    end)
end

--断开跨服连接
function crazytankVoApi:disconnectKuafuSocket()
    require "luascript/script/netapi/socketHelper2"
    socketHelper2:disConnect()
    socketHelper2:dispose()
    self.kfSocketConnected = false

    print("疯狂小队巅峰竞技场 断开连接socket2!")
end

function crazytankVoApi:checkTaskProReState(type, idx) --返回任务进度奖励领取状态 0未完成 1可领取 2已领取
    local curPro, needNum
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    if type == 1 then
        curPro = vo.task1Score
        needNum = activeCfg.dailyre[idx].mb
    elseif type == 2 then
        curPro = vo.task2Score
        needNum = activeCfg.weeklre[idx].mb
    end
    if curPro < needNum then
        return 0
    else
        if vo and vo["task"..type.."ProReward"] and vo["task"..type.."ProReward"]["s"..idx] and vo["task"..type.."ProReward"]["s"..idx] == 1 then
            return 2
        else
            return 1
        end
    end
end

function crazytankVoApi:checkTaskState(type, taskType) --返回任务状态和任务进度 0未完成 1可领取 2已领取
    local curPro, needNum,pro  = 0,0,0--当前进度 需要进度 最大完成次数 当前完成次数
    local limit = 9999
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    if type == 1 then
        if vo.task1Re[taskType] then
            curPro = vo.task1Re[taskType][1] 
            pro = vo.task1Re[taskType][2]
        end
       
        for k, v in pairs(activeCfg.dailyrw) do
            if v.type == taskType then
                needNum = v.value1
                if v.limit then
                    limit = v.limit
                end
            end
        end
    end

    if pro >= limit then    --大于可完成次数
        return 2,needNum,pro
    end
    if curPro < needNum then
        return 0, curPro,pro
    else
        return 1,needNum,pro
    end
end

function crazytankVoApi:checkFuncOpen(fid)
    local flag, unlockTaskId = self:isFuncOpen(fid)
    if not flag then
        -- if unlockTaskId then
        --     local desc = self:getTaskDescById(unlockTaskId)
        --     G_showTipsDialog(getlocal("crazytank_funcopen_tip", {desc}))
        -- else
        --     G_showTipsDialog(getlocal("ac_kxz_unlock_tips"))
        -- end
        if unlockTaskId then
            -- local desc = crazytankVoApi:getTaskDescById(unlockTaskId)
            local task = self:getCurTask()
            local id = self:getTaskCfg(task[1]).id
            G_showTipsDialog(getlocal("crazytank_funcopen_tip", {unlockTaskId - id + 1}))
        else
            G_showTipsDialog(getlocal("ac_kxz_unlock_tips"))
        end
    end

    return flag
end

function crazytankVoApi:taskGoto(taskType, layerNum)
    self:closeAllShowedDialog()
    if taskType == "dl" or taskType == "bx" or taskType == "xh" or taskType == "xf" then
        self:closeAllShowedDialog()
        return
    elseif taskType == "task" then
        self:closeAllShowedDialog()
        crazytankVoApi:showTaskSD(layerNum, function ()end)
    elseif taskType == "p1" then
        if not self:checkFuncOpen(3) then
            do return end
        end
        self:closeAllShowedDialog()
        crazytankVoApi:sockRequest("arena.get", {page = 1}, function (...)

            local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
            crazytankArenaSmallDialog:showArenaRankDialog(1, layerNum)

        end)
    elseif taskType == "c1" then
        if not self:checkFuncOpen(4) then
            do return end
        end
        self:jumpToFunction("airship", layerNum)
    elseif taskType == "sd" then
        if not self:checkFuncOpen(6) then
            do return end
        end
        self:closeAllShowedDialog()
        local crazytankFubenSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankFubenSmallDialog")
        crazytankFubenSmallDialog:showFubenDialog(layerNum + 1)
    elseif taskType == "lc" then
        if not self:isFuncOpen(12) then
            do return end
        end
        self:jumpToFunction("mount", layerNum)
    elseif taskType == "xb" then
        if not self:checkFuncOpen(16) then
            do return end
        end
        self:closeAllShowedDialog()
        self:openDlbzDialog(layerNum)
    elseif taskType == "hc" then --宠物相关暂未开放
        if not self:checkFuncOpen(19) then
            do return end
        end
        self:closeAllShowedDialog()
        self:openPetMainDialog(layerNum)
    elseif taskType == "yw" then
        if not self:checkFuncOpen(20) then
            do return end
        end
        self:closeAllShowedDialog()
        crazytankVoApi:openTowerDialog(layerNum)
    elseif taskType == "gz1" then
        if not self:checkFuncOpen(21) then
            do return end
        end
        self:closeAllShowedDialog()
        self:openTowerProvideOverviewDialog(layerNum)
    elseif taskType == "f2" then
        if not self:checkFuncOpen(2) then
            do return end
        end
        self:closeAllShowedDialog()
        local vo = self:getVo()
        for i = 1, 12, 1 do
            if vo and vo.used and vo.used["e"..i] then
                local crazytankEquipEnchantmentSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankEquipEnchantmentSmallDialog")
                crazytankEquipEnchantmentSmallDialog:showEquipEnchantmentDialog(i, layerNum + 1)
                return
            end
        end
    end
end

function crazytankVoApi:checkBattlePass1RedPoint() --关卡战令入口 是否显示红点
    local temp1, temp2 = self:checkBattlePassState(1)
    if temp1 ~= true then
        return false
    end
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    for k, v in pairs(activeCfg.aclvlist[temp2]) do
        for i = 1, 2, 1 do
            if self:getBattlePassRewardState(1, k, i) == 1 then
                return true
            end
        end
    end
    return false
end


function crazytankVoApi:checkTaskRedPointInPanel(tabIdx) --任务入口 是否显示红点
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    if not self:isFuncOpen(22) then
        return false
    end

    if tabIdx == 1 then
        for k, v in pairs(activeCfg.dailyrw) do
            if self:checkTaskState(1, v.type) == 1 then
                return true
            end
        end

        for k, v in pairs(activeCfg.dailyre) do
            if self:checkTaskProReState(1, k) == 1 then
                return true
            end
        end
    elseif tabIdx == 2 then
        -- for k, v in pairs(activeCfg.weeklyrw) do
        --     if self:checkTaskState(2, v.type) == 1 then
        --         return true
        --     end
        -- end
        
        -- for k, v in pairs(activeCfg.weeklre) do
        --     if self:checkTaskProReState(2, k) == 1 then
        --         return true
        --     end
        -- end
    end

    return false
end

function crazytankVoApi:checkTaskRedPoint() --任务入口 是否显示红点
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    if not self:isFuncOpen(22) then
        return false
    end

    for k, v in pairs(activeCfg.dailyrw) do
        if self:checkTaskState(1, v.type) == 1 then
            return true
        end
    end
    -- for k, v in pairs(activeCfg.weeklyrw) do
    --     if self:checkTaskState(2, v.type) == 1 then
    --         return true
    --     end
    -- end
    for k, v in pairs(activeCfg.dailyre) do
        if self:checkTaskProReState(1, k) == 1 then
            return true
        end
    end
    -- for k, v in pairs(activeCfg.weeklre) do
    --     if self:checkTaskProReState(2, k) == 1 then
    --         return true
    --     end
    -- end

    return false
end

function crazytankVoApi:checkBattlePass3RedPoint() --任务战令 是否显示红点
    local temp1, temp2 = self:checkBattlePassState(3)
    if temp1 ~= true then
        return false
    end
    local vo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    for k, v in pairs(activeCfg.rwreward[temp2]) do
        for i = 1, 3, 1 do
            if self:getBattlePassRewardState(3, k, i) == 1 then
                return true
            end
        end
    end
    return false
end

function crazytankVoApi:checkBattlePass2RedPoint() --PVP战令 是否显示红点
    return false
    -- local temp1, temp2 = self:checkBattlePassState(2)
    -- if temp1 ~= true then
    --     return false
    -- end
    -- local vo = self:getActiveVo()
    -- local activeCfg = self:getActivityCfg()
    -- for k, v in pairs(activeCfg.acpvplist[temp2]) do
    --     for i = 1, 2, 1 do
    --         if self:getBattlePassRewardState(2, k, i) == 1 then
    --             return true
    --         end
    --     end
    -- end
    -- return false
end

--宠物主面板
function crazytankVoApi:openPetMainDialog(layerNum)
    local crazytankPetMainDialog = require "luascript/script/game/scene/gamedialog/crazytank/crazytankPetMainDialog"
    crazytankPetMainDialog:showPetMainDialog(layerNum)
end

---宠物图鉴
function crazytankVoApi:openPetPicDialog(layerNum)
    local crazytankPetPicDialog = require "luascript/script/game/scene/gamedialog/crazytank/crazytankPetPicDialog"
    crazytankPetPicDialog:showPetPicDialog(layerNum)
end

function crazytankVoApi:getCurrentPet(ctvo)
    local vo = ctvo or self:getVo()
    if vo.pet and vo.pet and vo.pet.war and next(vo.pet.war) then
        return vo.pet.war
    end
    return {}
end

function crazytankVoApi:getPetCfg()
    return G_requireLua("config/gameconfig/crazypet")
end

function crazytankVoApi:getPeteggNum(eggid)
    local num, isFreeMax = 0, false
    if eggid == 1 then
        local petcfg = self:getPetCfg()
        local vo = self:getVo()
        local pet = vo.pet or {}
        num = (pet.ps or 0)
        if pet.ref and pet.ref > 0 and base.serverTime >= (pet.ref + petcfg.petfree.ref) then
            num = num + 1
            pet.ref = base.serverTime
        elseif (not pet.ref) or pet.ref == 0 then
            num = petcfg.petfree.maxnum
        end

        if num >= petcfg.petfree.maxnum then
            num = petcfg.petfree.maxnum
            isFreeMax = true
        end

        num = num + self:getPropNum("p17")
    end

    return num, isFreeMax
end

--获取宠物剩余的空格子数量
function crazytankVoApi:getPetLeftGrid()
    local petcfg = self:getPetCfg()
    local vo = self:getVo()
    local pet = vo.pet or {}

    local num, max = 0, 0

    if pet.li and type(pet.li) == "table" then
        for k, v in pairs(pet.li) do
            max = max + 1
            if type(v) == "table" and v[1] then
                num = num + 1
            end
        end
    end

    if max == 0 then
        max = petcfg.petpos.itlpos
    end

    num = math.min(num, max)

    return max - num, max
end

--宠物总属性
--isPetSelfAttributs：是否是佣兵自身属性
function crazytankVoApi:getPetAttributes(pet, isPetSelfAttributs)
    local all = {}
    local petId, level = pet[1], pet[2]
    local petcfg = self:getPetCfg().petlist[petId]

    --基础属性
    for k, v in pairs(petcfg.base) do
        all[k] = (all[k] or 0) + v
    end

    --继承主角的属性加成
    if not isPetSelfAttributs then
        local mAttr = self:getAttributes()
        for k, v in pairs(petcfg.extend) do
            all[k] = (all[k] or 0) + math.floor((mAttr[k] or 0) * v)
        end
    end

    --自身属性成长（成长等级解锁）
    local growup = petcfg.growup
    for k, v in pairs(petcfg.grow) do
        local n = #v
        for i = 1, n do
            if growup[k][i + 1] then
                if level > growup[k][i] and level <= growup[k][i + 1] then
                    all[k] = (all[k] or 0) + (level - growup[k][i]) * v[i]
                elseif level > growup[k][i + 1] then
                    all[k] = (all[k] or 0) + (growup[k][i + 1] - growup[k][i]) * v[i]
                else
                    do break end
                end
            else
                all[k] = (all[k] or 0) + (level - growup[k][i]) * v[i]
            end
        end
    end

    --忽视属性
    if not isPetSelfAttributs then
        local igridx = 0
        for k, v in pairs(petcfg.igrgup) do
            if level < v then
                do break end
            end
            igridx = k
        end

        for k, v in pairs(petcfg.igr) do
            all[v] = (all[v] or 0) + (petcfg.igrvalue[igridx] or 0)
        end
    end

    -- 宠物技能
    if petcfg.skills and not isPetSelfAttributs then
        local mAttr = {def = 0, spd = 0, atk = 0, hp = 0}
        local petskills = self:getPetCfg().petskills
        for sk, sv in pairs(petcfg.skills) do
            if petskills[sv] then
                if petskills[sv].buff then
                    local valkey = 0
                    for k, v in pairs(petskills[sv].slv) do
                        if level >= v then
                            valkey = k
                        else
                            break
                        end
                    end

                    if valkey > 0 then
                        for k, v in pairs(petskills[sv].buff) do
                            local val = petskills[sv].v1[k][valkey]

                            if mAttr[v] ~= nil then --基础的是乘法放最后
                                mAttr[v] = mAttr[v] + val
                            else
                                if v == "igr" then --特殊属性加的多
                                    local attrs = {'abs', 'aca', 'ada', 'adg', 'acr', 'avt'}
                                    for igk, igv in pairs(attrs) do
                                        all[igv] = all[igv] + val
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
        --最后要算基础的是乘法
        for k, v in pairs(mAttr) do
            all[k] = math.ceil(all[k] * (1 + v))
        end
    end

    return all
end

function crazytankVoApi:getPetByGridId(id)
    local vo = self:getVo()
    local pet = vo.pet or {}
    if id == 0 then
        return pet.war
    elseif pet.li and pet.li[id] then
        return pet.li[id]
    end
    return nil
end

--宠物的格子是否解锁
function crazytankVoApi:isPetGridUnlock(id)
    local vo = self:getVo()
    if vo.pet and vo.pet.li and next(vo.pet.li) and vo.pet.li[id] and type(vo.pet.li[id]) == "table" then
        return true
    end
    return false
end

function crazytankVoApi:showPetGrowupDialog(pet, slotId, isPreview, isPlayer, layerNum, callback)
    local crazytankPetSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPetSmallDialog")
    crazytankPetSmallDialog:showPetGrowupDetailDialog(pet, slotId, isPreview, isPlayer, layerNum, callback)
end

--获取宠物可以升级的最大等级所需要的经验数
function crazytankVoApi:getPetExpNeedMax(slotId)
    local pet = self:getPetByGridId(slotId)
    if pet and next(pet) then
        local level, exp = pet[2], pet[3]
        local petcfg = self:getPetCfg()
        local maxLv = #petcfg.petlv
        if level >= maxLv then
            return 0
        end
        local start = level + 1
        local max = 0
        for k = start, maxLv do
            if k == start then
                max = petcfg.petlv[k] - exp
            else
                max = max + petcfg.petlv[k]
            end
        end
        return max
    end
    return 0
end

--根据使用的经验点数，获取能够升到的等级和对应等级的经验数
function crazytankVoApi:getPetGrowupByAddExp(slotId, addExp)
    local pet = self:getPetByGridId(slotId)
    if pet and next(pet) then
        local level, totalExp = pet[2] or 0, (pet[3] or 0) + addExp
        local petcfg = self:getPetCfg()
        local maxLv = #petcfg.petlv
        local start = level + 1
        local add, exp = 0, 0
        for k = start, maxLv do
            add = add + petcfg.petlv[k]
            if totalExp >= add then
                level = k
            else
                exp = petcfg.petlv[k] - (add - totalExp)
                do break end
            end
        end
        return level, exp
    end

    return 0, 0
end

function crazytankVoApi:enterChallengeBossSD(layerNum)
    local vo = self:getActiveVo()
    local params = {}
    params.layerNum = layerNum + 1
    params.titleStr = getlocal("crazytank_allyboss")
    params.width = 546
    params.height = 790
    params.closeCallBack = closeCallBack

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankBossSD"
    local td = crazytankBossSD:new()
    local initData = {isCrazyTank = true,layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankVoApi:isJFActiveOpen()
    return self:isFuncOpen(28)
end

function crazytankVoApi:enterJFActiveSD(layerNum)
    local params = {}
    params.layerNum = layerNum + 1
    params.titleStr = " "
    params.width = 640
    params.height = 415
    params.closeCallBack = closeCallBack

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankJFActiveSD"
    local td = crazytankJFActiveSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankVoApi:setJFActiveOpenType(newType)
    self.isJFActiveOpenNow = newType
end
function crazytankVoApi:getJFActiveOpenType()--用于非免费状态  true 已开启
    return self.isJFActiveOpenNow
end
function crazytankVoApi:checkJFActiveRedPoint()
    local activeCfg = self:getActivityCfg()
    local vo = self:getActiveVo()
    local curBoxNum = vo.JFData.c
    local needBoxNum = activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].num
    if curBoxNum < needBoxNum then
        return false
    else
        if self:isJFActiveFree() or not self:getJFActiveOpenType() then
            return true
        else
            return false
        end
    end
end
--免费领取
function crazytankVoApi:isJFActiveFree()
    local activeCfg = self:getActivityCfg()
    local vo = self:getActiveVo()
    --0 免费
    local freeType = vo.JFData and vo.JFData.s and vo.JFData.n and activeCfg.boxopennum1[vo.JFData.s][vo.JFData.n].free or nil

    if freeType == 0 then
        return true
    end
    return false
end

function crazytankVoApi:getPetGrowupCost(slotId)
    local pet = self:getPetByGridId(slotId)
    if pet and next(pet) then
        local level, exp = pet[2] or 0, (pet[3] or 0)
        local petcfg = self:getPetCfg()
        local maxLv = #petcfg.petlv
        if level >= maxLv then
            return 999999
        end
        return petcfg.petlv[level] - exp
    end
    return 0
end

function crazytankVoApi:getPetPic(petId)
    local petcfg = self:getPetCfg().petlist
    local tankId = petcfg[petId].id

    return string.format("cttank_icon_t%d.png", tankId)
end

function crazytankVoApi:getPetCfgById(petId)
    return self:getPetCfg().petlist[petId]
end

--宠物图鉴没有点击，红点提示
function crazytankVoApi:getPetPicRedPointTipType()
    local pet = self.vo.pet or {}
    --pet.bo["p"..thisData.idx]
    if pet.bo and next(pet.bo) then
        for k,v in pairs(pet.bo) do
            if v and v == 0 then--有任意红点没有点击，返回true
                return true
            end
        end
    end
    return false
end

function crazytankVoApi:setPetPicRedPointTipSpType(newType)
    self.petPicRedPointTipType = newType
end
function crazytankVoApi:getPetPicRedPointTipSpType()
    return self.petPicRedPointTipType or false
end

function crazytankVoApi:getTujianPic(parent, layerNum, callBack, thisData, ptb)
    if not parent then
        print " ==== e r r o r  in getTujianPic ==== "
        do return end
    end

    local anCenter = ccp(0.5, 0.5)
    local qualityIdx = thisData.ra
    local tId = thisData.id

    local bgSpPos = ptb and ptb.pos or getCenterPoint(parent)
    local bgSpAncp = ptb and ptb.anchorCcp or anCenter

    local tScale = ptb and ptb.tkSpScale or 0.67

    local tujianBgSp = G_addSp(parent, bgSpPos, "crazypet_tujian_quality"..qualityIdx..".png", {anchorCcp = bgSpAncp})

    local tankSp = G_addSp(tujianBgSp, ccp(G_getW(tujianBgSp)/2,G_getH(tujianBgSp)/2+18), string.format("cttank_icon_t%d.png", tId), {anchorCcp = anCenter, scale = tScale})

    local tCpx, tCpy = G_getSpSize(tujianBgSp, true)
    local qltBgSp = G_addSp(tujianBgSp, ccp(tCpx, tCpy - 60), "crazytank_arenaricon.png", {anchorCcp = anCenter,opacity = 0})
    local qltSp = G_addSp(qltBgSp, ccp(G_getW(qltBgSp)/2,G_getH(qltBgSp)/2+10), "crazypet_zimu_quality"..qualityIdx..".png", {anchorCcp = anCenter})

    local pet = self.vo.pet or {}
    local showType = pet and pet.bo and pet.bo["p"..thisData.idx] or nil
    local clickBgSp, redpointSp, rewardIconSp, rewardNumLb
    local function clickHandl()
        if showType == 0 then
            print('~~~~clickHandl~~~')
            PlayEffect(audioCfg.mouseClick)
            local function socketOver(data)
                showType = 1
                if data.reward then
                    local rewardList = crazytankVoApi:FormatItem(data.reward)
                    G_takeReward(rewardList, data, true)
                end

                if redpointSp and tolua.cast(redpointSp, "CCSprite") then
                    redpointSp:removeFromParentAndCleanup(true)
                    rewardIconSp:removeFromParentAndCleanup(true)
                    rewardNumLb:removeFromParentAndCleanup(true)

                    redpointSp = nil
                    rewardIconSp = nil
                    rewardNumLb = nil
                end
                if callBack then
                    callBack()
                end
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
            end
            crazytankVoApi:sockRequest("pet.patbook", {p = thisData.idx}, socketOver)
        else
            crazytankVoApi:showPetGrowupDialog({thisData.idx, 1, 0, self:getPetCfg().petlist[thisData.idx].positon}, nil, true, false, layerNum + 1)
        end
    end
    local tjW, tjH = G_getSpSize(tujianBgSp)
    clickBgSp = G_addScale9Sp(tujianBgSp, ccp(tCpx, tCpy), "BlackBg.png", CCRect(5, 5, 1, 1), CCSizeMake(tjW - 2, tjH - 2), {anchorCcp = anCenter, childNum = 10, opacity = 0, layerNum = layerNum, touchNum = 2, callFun = clickHandl, clickWait = true})

    if not showType then--没有领取状态
        self:defaultTujianShow(clickBgSp, getCenterPoint(clickBgSp))
    elseif showType == 0 then--可领取状态
        local reward = FormatItem(self:getPetCfg().petlist[thisData.idx].re)[1]
        redpointSp = G_addSp(clickBgSp, ccp(tjW - 15, tjH - 15), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
        rewardIconSp = G_getItemIcon2(reward, 40, true, layerNum + 1, nil, {isNumShow = false})
        rewardIconSp:setAnchorPoint(ccp(0.5, 0.5))
        rewardIconSp:setPosition(ccp(20, tjH - 20))
        clickBgSp:addChild(rewardIconSp)
        rewardNumLb = G_addLb(clickBgSp, ccp(G_getPx(rewardIconSp) + G_getW(rewardIconSp, true) * 0.5 + 10, G_getPy(rewardIconSp) - G_getH(rewardIconSp, true) * 0.5), string.format("x%d", reward.num), 16, {anchorCcp = ccp(1, 0)})
    end
    -- return tujianBgSp
end
function crazytankVoApi:defaultTujianShow(blackSp, pos)
    local anCenter = ccp(0.5, 0.5)
    blackSp:setOpacity(100)
    G_addSp(blackSp, getCenterPoint(blackSp), "crazypet_tujian_tipbg.png", {anchorCcp = anCenter})
    G_addLb(blackSp, getCenterPoint(blackSp), getlocal("emblem_noHad"), G_getLS(20, 16), {anchorCcp = anCenter, bold = true, fColor = G_ColorYellow})
end

--图鉴格式化
--isNeedFmt 强制从新fmt
function crazytankVoApi:formatPetListToShow(isNeedFmt)
    -- if self.fPetList and next(self.fPetList) and not isNeedFmt then
    --     return self.fPetList
    -- end

    local petcfg = self:getPetCfg().petlist
    local fPetList = {}

    local curRa = 0
    for k, v in pairs(petcfg) do
        if not fPetList[v.ra] then
            fPetList[v.ra] = {}
        end
        table.insert(fPetList[v.ra], {id = v.id, ra = v.ra, idx = k})
    end

    -- self.fPetList = fPetList
    -- print("fPetList---->>>>",fPetList,SizeOfTable(fPetList))

    local cellHeightTb = {}
    for k, v in pairs(fPetList) do
        local vNums = SizeOfTable(v)
        cellHeightTb[k] = math.ceil(vNums / 4)
    end
    return fPetList, SizeOfTable(fPetList), cellHeightTb
end

function crazytankVoApi:getPetSkillIcon(skillId, callback, ptb)
    local skillCfg = self:getPetCfg().petskills[skillId]
    local ra = skillCfg.ra

    ptb = ptb or {}

    local qualityPic = string.format("crazytank_eq%d.png", ra)
    if ra == 6 then
        qualityPic = "crazytank_eq7.png"
    end
    local skillQualitySp = LuaCCSprite:createWithSpriteFrameName(qualityPic, function (...)
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end

        if callback and type(callback) == "function" then
            callback()
        end

    end)

    local iconSp = G_addSp(skillQualitySp, getCenterPoint(skillQualitySp), string.format("crazypet_skill_icon%d.png", skillId), {anchorCcp = ccp(0.5, 0.5)})

    if ptb.shadow then
        local shadowSp = G_addSp(iconSp, getCenterPoint(iconSp), string.format("crazypet_skill_icon%d.png", skillId), {anchorCcp = ccp(0.5, 0.5)})
        shadowSp:setColor(G_ColorBlack)
        shadowSp:setOpacity(255 * 0.75)
    end

    return skillQualitySp
end

function crazytankVoApi:isPetSkillUnlock(petId, level, skillId)
    local skillCfg = self:getPetCfg().petskills[skillId]
    if level >= skillCfg.slv[1] then
        return true
    else
        return false, skillCfg.slv[1]
    end
end

--获取当前拥有宠物的最高等级，用于坦克的属性关联和宠物徽章计算
function crazytankVoApi:getCurrentPetMaxLv()
    local maxLv = 0

    local vo = self:getVo()

    if vo and vo.pet then
        if vo.pet.war and next(vo.pet.war) then
            maxLv = math.max(maxLv, (vo.pet.war[2] or 0))
        end

        if vo.pet.li and next(vo.pet.li) then
            for k, v in pairs(vo.pet.li) do
                maxLv = math.max(maxLv, (v[2] or 0))
            end
        end
    end

    return maxLv
end

--宠物的关联属性
function crazytankVoApi:getPetTankAttributes()
    local all = {}

    local maxLv = self:getCurrentPetMaxLv()

    local tankhb = self:getPetCfg().tankhb

    for k, v in pairs(tankhb) do
        if maxLv >= v.num then
            all[v.bf] = (all[v.bf] or 0) + v.vl
        end
    end

    return all
end

function crazytankVoApi:getPetSkillDesc(sid, level)
    local skillCfg = self:getPetCfg().petskills[sid]

    local args = {}
    for i = 1, 4 do
        if skillCfg['v'..i] and next(skillCfg['v'..i]) then
            local iv = 0
            if i == 1 then
                for bk, bv in pairs(skillCfg.buff) do
                    iv = skillCfg.v1[bk][level]
                    if isFloat(iv) then
                        iv = (iv * 100) .. "%%"
                    end
                    table.insert(args, iv)
                end
            else
                local iv = skillCfg['v'..i][level]
                if isFloat(iv) or (iv == 1 and sid == 32) then
                    iv = (iv * 100) .. "%%"
                end
                table.insert(args, iv)
            end
        end
    end

    return getlocal(string.format("crazypet_skill_desc_%d", tonumber(sid)), args)
end

function crazytankVoApi:getHbTaskValue(taskKey)
    if taskKey == "zq" then
        local mountList = self:getMountList()
        local result = 0
        for k, v in pairs(mountList) do
            if v.lv and v.lv > result then
                result = v.lv
            end
        end
        return result
    elseif taskKey == "gz" then
        return self:getTowerProvideTotalLv()
    end
end

function crazytankVoApi:isAutoFinished(equip)
    self.vo = self:getVo()

    local bn = self.auto.bn or 1

    if self.vo["p1"] <= bn then
        return true
    end

    if self.auto.tz == 1 then
        local p1num, p1max = self:getPropNum("p4"), self:getpkpropMax()
        if p1num >= p1max then --委托挑战券数量已达上限
            return true,999
        end
    end
    
    local eId, eLevel, eQuality = equip[1], equip[2], equip[3]
    if self.auto.heq == 1 then --天赐品质委托
        if eQuality >= 7 then
            return true
        end
    end

    if eQuality >= self.auto.eq then --委托品质满足要求
        --判断委托属性是否满足
        local con = {}
        local akeys = self.attributesKeySort
        for k = 1, 2 do
            if self.auto.con[k][3] == 1 and equip[4] and equip[4][5] then
                local eqt = equip[4][5]
                local i1, i2 = (self.auto.con[k][1] or 0), (self.auto.con[k][2] or 0)
                local f1, f2 = (i1 == 0) and true or false, (i2 == 0) and true or false

                if i1 > 0 then
                    for ek, ev in pairs(eqt) do
                        if ev[1] == akeys[i1] then
                            f1 = true
                        end
                    end
                end

                if i2 > 0 then
                    for ek, ev in pairs(eqt) do
                        if ev[1] == akeys[i2] then
                            f2 = true
                        end
                    end
                end

                if f1 and f2 then
                    con[k] = true
                end
            end
        end
        
        --一个属性条件都没有选择的话，品质满足就中断自动模式
        if not next(con) then
            if self.auto.con and next(self.auto.con) and (self.auto.con[1][3] == 1 or self.auto.con[2][3] == 1) then
                return false
            else
                return true
            end
        end

        --两个属性条件其中任何一个满足则中断自动模式
        if con[1] == true or con[2] == true then
            return true
        end
    end

    return false
end

function crazytankVoApi:isAutoLottery()
    return self.isAuto
end

function crazytankVoApi:setAutoLotteryStatus(flag)
    self.isAuto = flag
end

function crazytankVoApi:isTreasureBoxOpening()
    return self.isBoxOpening
end

function crazytankVoApi:setTreasureBoxOpeningStatus(flag)
    self.isBoxOpening = flag
end

function crazytankVoApi:setNewBoxNum(num)
    self.newBoxNum = num
end

function crazytankVoApi:getNewBoxNum()
    return self.newBoxNum
end

function crazytankVoApi:getMountNameStr(mountId)
    local name = getlocal(string.format("crazytank_mount_name%d", mountId))
    -- if G_isRjoygnml() or G_isCrazyna() then
    --     name = getlocal(string.format("crazytank_mount_otherplat_name%d", mountId))
    -- elseif G_isZhCNorZhTW() then
    --     name = getlocal(string.format("crazytank_mount_name%d", mountId))
    -- elseif G_isGermony() then
    --     name = getlocal(string.format("crazytank_mount_foreign_name%d", mountId))
    -- end
    return name
end

function crazytankVoApi:isHasPet()
    local vo = self:getVo()
    if vo.pet and vo.pet.li then
        for k, v in pairs(vo.pet.li) do
            if v and v[1] then
                return true
            end
        end
    end
    return false
end

--获取宠物剩余的空格子数量
function crazytankVoApi:isPetGridFull()
    local petcfg = self:getPetCfg()
    local vo = self:getVo()
    local pet = vo.pet or {}

    local num = 0
    if pet.li and type(pet.li) == "table" then
        num = #pet.li
    end

    if num >= petcfg.petpos.maxpos then
        return true
    end

    return false
end

function crazytankVoApi:getPropCfg()
    return G_requireLua("config/gameconfig/crazyprop")
end

function crazytankVoApi:tankIDConvert(num,isIDToIdx)
    local cfg = self:getCfg().tanklist
    if isIDToIdx == true then
        for k, v in pairs(cfg) do
            if tonumber(v.id) == tonumber(num) then
                return k
            end
        end
    else
        return cfg[tonumber(num)].id
    end
end

function crazytankVoApi:isTankCanReward(id) --坦克外观首次解锁的奖励是否可领取
    if self:isTankUnlock(id) == false then
        return false
    else
        local cfg = self:getCfg().tanklist
        local idx = self:tankIDConvert(id,true)
        local vo = self:getVo()
        if cfg[idx].r == nil then
            return false
        end
        if vo and vo.info and vo.info.tlr then
            if G_table_contains(vo.info.tlr, idx) then
                return false
            else
                return true
            end
        else
            return true
        end
    end
end

function crazytankVoApi:getItemBgname(itype, ikey)
    local bgname = "crazytank_eq1.png"
    local eType = string.sub(ikey, 1, 1) --疯狂小队
    local id = tonumber(RemoveFirstChar(ikey))
    if itype == "ct" then
        if eType == "p" then
            local ra = self:getPropCfg().prop[ikey].ra
            bgname = string.format("crazytank_eq%d.png", ra)
        elseif eType == "t" then --坦克外观
            bgname = "crazytank_eq2.png"
        elseif eType == "h" then --头像框
            bgname = "crazytank_eq2.png"
        elseif ikey == "r1" then
            bgname = "crazytank_eq2.png"
        elseif ikey == "r2" then
            bgname = "crazytank_eq4.png"
        elseif ikey == "b1" then
            bgname = "crazytank_eq2.png"
        elseif eType == "e" then
            bgname = "crazytank_eq5.png"
        end
    elseif itype == "ce" then
        local ra = self:getEquipQuality(ikey)
        bgname = string.format("crazytank_eq%d.png", ra)
    elseif itype == "cm" then
        local ra = self:getCfg().mountslist[id].ra
        bgname = string.format("crazytank_hq%d.png", ra)
    elseif itype == "pe" then
        if ikey == "exp" then
            bgname = "crazytank_eq2.png"
        elseif eType == "t" then
            local ra = self:getPetCfg().petlist[id].ra
            bgname = string.format("crazytank_eq%d.png", ra)
        end
    elseif itype == "u" and ikey == "b1" then
        bgname = "crazytank_eq4.png"
    end
    return bgname

end

function crazytankVoApi:getItemPic(itype, ikey)
    local pic = ""
    local eType = string.sub(ikey, 1, 1) --疯狂小队
    if itype == "ct" then
        if eType == "t" then
            pic = string.format("cttank_icon_t%s.png", self:tankIDConvert(RemoveFirstChar(ikey)))
        elseif eType == "h" then
            pic = string.format("crazy_head_%s.png", RemoveFirstChar(ikey))
        elseif eType == "f" then
            pic = string.format("crazy_frame_%s.png", RemoveFirstChar(ikey))
        else
            pic = string.format("crazytank_%s.png", ikey)
        end
    elseif itype == "cm" then
        pic = string.format("crazytank_mount_icon%s.png", RemoveFirstChar(ikey))
    elseif itype == "ce" then --疯狂小队装备
        pic = crazytankVoApi:getEquipPic(ikey)
    elseif itype == "pe" then --疯狂小队宠物
        if ikey == "exp" then
            pic = "crazypet_exp.png"
        else
            eType = string.sub(ikey, 1, 1)
            if eType == "t" then
                local petId = tonumber(RemoveFirstChar(ikey))
                local cfg = crazytankVoApi:getPetCfgById(petId)
                pic = crazytankVoApi:getPetPic(petId)
            end
        end
    elseif itype == "u" and ikey == "b1" then
        pic = "commonPropIcon_crazytank_p1.png"
    end
    return pic
end

function crazytankVoApi:isJFCanWeekGive(id)
    local activeVo = self:getActiveVo()
    if activeVo and activeVo.db and activeVo.db.wp then
        local w1 = activeVo.db.w or 0
        local weeTs = G_getWeeTs(base.serverTime)
        local w2 = tonumber(os.date("%W", weeTs))
        if w1 ~= w2 then
            activeVo.db.wp = {}
        end
        for k, v in pairs(activeVo.db.wp) do
            if v == id then
                return false
            end
        end
    end
    return true
end

function crazytankVoApi:getTaskCfg(taskId)
    return self:getCfg().maintask['t'..taskId]
end

function crazytankVoApi:isMainTaskFinished()
    local vo = self:getVo()
    if vo.task and vo.task[1] then
        local taskId = vo.task[1]
        if not self:getTaskCfg(taskId) then
            return true
        end
        return false
    end
    return true
end

function crazytankVoApi:getCurTask()
    local vo = self:getVo()
    if vo and vo.task[1] then
        return vo.task
    end
end

--邮件面板
function crazytankVoApi:showMailListDialog(layerNum)
    local crazytankMailListDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankMailListDialog")
    crazytankMailListDialog:showMailListDialog(layerNum)
end

--邮件红点
function crazytankVoApi:isMailRedPoint( )
    -- if not emailVoApi or not emailVoApi.getEmailsByType or not emailVoApi.getReadedAllFlag then 
    --     return false
    -- end
    -- --一键领取 有可领取 返回true
    -- if emailVoApi:getReadedAllFlag(5) == 1 then
    --     return true
    -- end
    -- local mailList = emailVoApi:getEmailsByType(5)
    -- if not next(mailList) then
    --     return false
    -- end
    -- for k,v in pairs(mailList) do
    --     if v.isRead == 0 then
    --         return true
    --     end
    -- end
    return false
end

--飞艇改造红点提示
--改造红点提示
function crazytankVoApi:isAirShipPowerRedPointTip( )
    return false
    -- local cfg = crazytankVoApi:getCfg()
    -- local power = crazytankVoApi:getAirshipPowerInfo()
    -- local powerId = nil
    -- local powerLv = nil--power[self.powerId] or 0

    -- for k,v in pairs(power) do
    --     if not v or v == 0 then
    --         powerId = k
    --         powerLv = 0
    --         do break end
    --     end
    --     if not powerLv or v < powerLv then
    --         powerId = k
    --         powerLv = v
    --     end
    -- end

    -- if not powerId or not powerLv then
    --     return false
    -- end

    -- if powerLv >= cfg.wingfnmaxlv then
    --     --改造等级已经达到最大，不需要再提示可改造
    --     return false
    -- end

    -- local powerCfg = cfg.wingfn[powerLv + 1]
    -- local r1cost, p9cost = powerCfg.cost.r1, powerCfg.cost.p9
    -- local r1own, p9own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p9")
    -- if r1cost > r1own or p9cost > p9own then
    --     return false
    -- end
    -- return true
end

--飞艇升级或进阶红点提示
function crazytankVoApi:isAirShipUpgradeRedPointTip( )
    local isTip = true
    local cfg = crazytankVoApi:getCfg()
    local vo = crazytankVoApi:getVo()

    --进阶满级
    local advanceLv, level, subLv, needLv = crazytankVoApi:getAirshipAdvanceLevelInfo()
    local maxAdvanceLv = #cfg.wingsj
    if advanceLv >= maxAdvanceLv then
        return false
    end

    --升级
    local advanceLv = vo.wing[1] or 0
    local costcfg = cfg.winglvup[advanceLv + 1]
    local r1cost, p7cost = costcfg.p2, costcfg.p5
    local r1own, p7own = crazytankVoApi:getResourceNum("p2"), crazytankVoApi:getPropNum("p5")
    if r1cost > r1own or p7cost > p7own then
        isTip = false
    end

    --可升级
    if isTip then
        return true
    end
    --进阶
    local costcfg = cfg.wingsj[advanceLv + 1]
    if costcfg.cost then
        local p8cost = costcfg.cost["p6"]
        local p8own = crazytankVoApi:getPropNum("p6")
        if p8cost > p8own then
            return false
        end
    end
    return isTip
end

--飞艇红点提示
function crazytankVoApi:isAirShipRedPointTip(isBoth)
--    local isPowerRedPoint   = self:isAirShipPowerRedPointTip()
   local isUpgradeRedPoint = self:isAirShipUpgradeRedPointTip()
   if isBoth then
        return {isUpgradeRedPoint}
   end
   return isUpgradeRedPoint or false
end


---礼包列表红点 isCheckOne :条件达到就返回
function crazytankVoApi:isGiftListGetAward(isCheckOne)
    local growData = crazytankVoApi:getRoleGrowUpData()
    local rolefdlist = growData.rolefdlist

    local isGrowupAward,isBoxupAward,isGkzlAward
    if rolefdlist and next(rolefdlist) then
        for index, info in ipairs(rolefdlist) do
            if info.state == 1 then
                if isCheckOne then
                    return true
                else
                    isGrowupAward = true
                    do break end
                end
            end
        end
    end

    local boxData = crazytankVoApi:getBoxGrowUpData()
    local boxfdlist = boxData.boxfdlist

    if boxfdlist and next(boxfdlist) then
        for index, info in ipairs(boxfdlist) do
            if info.state == 1 then
                if isCheckOne then
                    return true
                else
                    isBoxupAward = true
                    do break end
                end
            end
        end
    end

    -- local isGiftChargeState = self:checkGiftChargeState()

    -- if isGiftChargeState then
    --     return true
    -- end

    --关卡战令
    local aclvlist = self:getActivityCfg().aclvlist or {}
    for k, v in pairs(aclvlist) do
        local rewardType
        local state1 = crazytankVoApi:getBattlePassRewardState(1, k, 1) 
        local state2 = crazytankVoApi:getBattlePassRewardState(1, k, 2) 
        if state1 == 1 or state2 == 1 then
            if isCheckOne then
                return true
            else
                isGkzlAward = true
                do break end
            end
        end
    end
    

    if isCheckOne then
        return false
    end

    return {isGkzlAward,isGrowupAward, isBoxupAward}
end



function crazytankVoApi:checkIsShowNewJoinDialog()--60级前战斗失败弹出，每天最多弹出5次
    local vo = self:getVo()
    local count = 0
    if tonumber(G_getCache("CTNewJoinDialogCount"..G_getWeeTs(base.serverTime))) then
        count = tonumber(G_getCache("CTNewJoinDialogCount"..G_getWeeTs(base.serverTime)))
    end
    local _, firstGiftAllBuy = self:getFirstGiftData()
    if vo and vo.level and ( vo.level <= 60 or ( vo.level >79 and vo.level < 101 ) ) then
        if not firstGiftAllBuy and count < 5 then
            return true
        end
    end
    return false
end

function crazytankVoApi:addNewJoinDialogCount()
    local result = 0
    if tonumber(G_getCache("CTNewJoinDialogCount"..G_getWeeTs(base.serverTime))) then
        result = tonumber(G_getCache("CTNewJoinDialogCount"..G_getWeeTs(base.serverTime)))
    end
    result = result + 1
    G_setCache("CTNewJoinDialogCount"..G_getWeeTs(base.serverTime),result)
end

function crazytankVoApi:checkNewPlayerGiftRedPoint()
    if G_getCache("CTNewJoinDialog"..G_getWeeTs(base.serverTime)) == "1" then
        return false
    end
    return true
end

function crazytankVoApi:addCrazytankItem(itype, ikey, addnum)
    if itype == "ct" then
        local etype = string.sub(ikey, 1, 1)
        if etype == "p" then
            self:addProp(ikey, addnum)
        elseif etype == "b" then
            local vo = self:getVo()
            vo["p1"] = (vo["p1"] or 0) + addnum
        end
    end
end

function crazytankVoApi:dailyRewardState(idx) --0不可领取 1未领取 2已领取
    local activeVo = self:getActiveVo().DRData
    if activeVo[idx] == nil then
        return 0
    elseif activeVo[idx] == 0 then
        return 1
    elseif activeVo[idx] == 1 then
        return 2
    end
    return 0
end

function crazytankVoApi:dailyRewardCanReward()
    local activeVo = self:getActiveVo().DRData
    local activeCfg = self:getActivityCfg().weeksign
    for k, v in pairs(activeVo) do
        if v == 0 and k <= #activeCfg then
            return true
        end
    end
    return false
end

function crazytankVoApi:showDailyRewardEntry()
    local activeVo = self:getActiveVo().DRData
    local activeCfg = self:getActivityCfg().weeksign
    if crazytankVoApi:isFuncOpen(32) == true then
        if activeVo and #activeVo < #activeCfg then
            return true
        elseif activeVo and #activeVo == #activeCfg then
            for k, v in pairs(activeVo) do
                if v == 0 then
                    return true
                end
            end
        end
    end
    return false
end

function crazytankVoApi:dailyRewardOverDay()
    local activeVo = self:getActiveVo()
    local activeCfg = self:getActivityCfg().weeksign
    if activeVo.DRData and #activeVo.DRData < #activeCfg then
        if activeVo.DRTime and G_isToday(activeVo.DRTime) == false then
            table.insert(activeVo.DRData,0)
        end
    end
end

function crazytankVoApi:enterDailyRewardSD(layerNum)
    local params = {}
    params.layerNum = layerNum + 10
    params.titleStr = " "
    params.width = 640
    params.height = 689
    params.closeCallBack = closeCallBack

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankDailyRewardSD"
    local td = crazytankDailyRewardSD:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    self:sockRequest("get", {}, function ()
        td:init(initData)
    end)
end

function crazytankVoApi:isHasAlliance()
    local vo = self:getVo()
    if vo.aid and tonumber(vo.aid) and tonumber(vo.aid) > 0 then
        return true
    end
end

function crazytankVoApi:isAllianceFuncOpen()
    if base.xdalliance == 1 and self:isFuncOpen(33) then
        return true
    end
    return false
end

function crazytankVoApi:allianceCanReward()--军团入口红点
    return crazytankAllianceVoApi:isNewMember()
end

function crazytankVoApi:showCrazyTankAllianceDialog(layerNum)
    local vo = self:getVo()
    print("vo.aid---->>>>",vo.aid)
    if vo.aid and vo.aid ~= 0 then
        G_getCrazyalliance(function ( ... )
            self:openAllianceDialog(layerNum)
        end)
    else
        self:showAllianceListDialog(layerNum)
    end
end

function crazytankVoApi:showAllianceShopDialog(layerNum)
    local params = {}
    params.layerNum = layerNum + 3
    params.titleStr = getlocal("acMayDay_tab2_title")
    params.width = 546
    params.height = 765
    params.closeCallBack = closeCallBack
    params.isCrazyTank = true

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankAllianceShopDialog"
    local td = crazytankAllianceShopDialog:new()
    local initData = {isCrazyTank = params.isCrazyTank,closeCallBack = params.closeCallBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    local activeVo = self:getActiveVo()
    if G_isToday(activeVo.aShopTime) == false then
        self:sockRequest("army.sx", {}, function ()
            td:init(initData)
        end)
    else
        td:init(initData)
    end
end

function crazytankVoApi:showAllianceListDialog(layerNum)
    local params = {}
    params.layerNum = layerNum + 3
    params.titleStr = getlocal("alliance_list_scene_name")
    params.width = 550
    params.height = 765
    params.closeCallBack = closeCallBack
    params.isCrazyTank = true

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankAllianceListDialog"
    local td = crazytankAllianceListDialog:new()
    local initData = {isCrazyTank = params.isCrazyTank,closeCallBack = params.closeCallBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankVoApi:showAllianceApplyListDialog(layerNum)
    local params = {}
    params.layerNum = layerNum + 3
    params.titleStr = getlocal("friend_newSys_list_b1")
    params.width = 550
    params.height = 765
    params.closeCallBack = closeCallBack
    params.isCrazyTank = true

    params.dataTb = {}

    require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankAllianceApplyListDialog"
    local td = crazytankAllianceApplyListDialog:new()
    local initData = {isCrazyTank = params.isCrazyTank,closeCallBack = params.closeCallBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankVoApi:showAllianceSignDialog(layerNum)
    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
    crazytankSmallDialog:showAllianceSignDialog(layerNum + 3)
end

function crazytankVoApi:openCreatAllianceDialog(layerNum)
    local allianceCreateDialog = require "luascript/script/game/scene/gamedialog/allianceDialog/allianceCreateDialog"
    allianceCreateDialog:showCreateDialog(layerNum + 2)
end

--玩家等级升级打点
function crazytankVoApi:sendLevelUpgradeTrackEvent(level)
    if not level or level == 0 then
        do return end
    end
    --德国要求 1-15级每级都打，15-50 每5级打一次，50以上每10级打一次
    if (level >= 1 and level <= 15) or (level > 15 and level <= 50 and (level % 5) == 0) or (level > 50 and (level % 10) == 0) then
        local eventName = string.format("chest_character_%d", level)
        self:sendAndroidmovgaTrackEvent(eventName)
    end
end

--支付打点
function crazytankVoApi:sendPaymentTrackEvent(eventName)    
    self:sendAndroidmovgaTrackEvent(eventName)
end

--宝箱升级打点
function crazytankVoApi:sendBoxLevelUpgradeTrackEvent(level)
    if not level or level == 0 then
        do return end
    end
    --德国要求 1-15级每级都打，15-50 每5级打一次，50以上每10级打一次
    if (level >= 1 and level <= 15) or (level > 15 and level <= 30 and (level % 5) == 0) then
        local eventName = string.format("chest_level_%d", level)
        self:sendAndroidmovgaTrackEvent(eventName)
    end
end

function crazytankVoApi:sendAndroidmovgaTrackEvent(eventName)
    if G_curPlatName() ~= "androidmovga" then
        do return end
    end

    local trackEventConfig = G_requireLua("config/gameconfig/AndroidmovgaTrackEventConfig")
    local tokenCfg = trackEventConfig.token
    local token = tokenCfg[eventName] or ""

    local tmpTb = {}
    tmpTb["action"] = "sendTrackEvent"
    tmpTb["name"] = eventName
    tmpTb["data"] = {token = token}
    local cjson = G_Json.encode(tmpTb)
    G_accessCPlusFunction(cjson)
end

--触发支付打点（即点击支付按钮）
function crazytankVoApi:sendPaymentTriggerEvent(payId)
    if G_isRjoygnml() then
        payId = tonumber(payId)
        local payids = G_requireLua("config/gameconfig/CrazytankPaymentTrackEventConfig").payids
        if G_table_contains(payids, payId) then
            G_dadian2(string.format("pay_trigger_%d", payId))
        end
    end
end

function crazytankVoApi:sendRjoygnmlPayEvent(payment)
    if (not payment) or (not next(payment)) then
        do return end
    end
    local vo = self:getVo()

    local tmpTb = {}
    tmpTb["action"] = "customAction"
    tmpTb["parms"] = {}

    tmpTb["parms"]["price"] = tostring(payment.amount) --价格
    tmpTb["parms"]["gameUserId"] = tostring(playerVoApi:getUid()) --游戏角色 ID
    tmpTb["parms"]["roleLevel"] = tostring(vo.level or 1) --游戏角色等级
    tmpTb["parms"]["roleVipLevel"] = tostring(playerVoApi:getVipLevel()) --VIP 等级
    tmpTb["parms"]["gameUserName"] = tostring(playerVoApi:getPlayerName()) --游戏角色名
    tmpTb["parms"]["serverId"] = tostring(base.curZoneID) --区服 ID
    tmpTb["parms"]["serverName"] = tostring(base.curZoneID) --区服名称
    tmpTb["parms"]["orderId"] = payment.orderId or "" --订单号
    tmpTb["parms"]["coinNum"] = tostring(payment.num or 0) --钻石/金币数量
    tmpTb["parms"]["productCount"] = "1" --商品份数
    tmpTb["parms"]["productType"] = "gold" --商品类型
    tmpTb["parms"]["currency"] = G_getCurrency() --币种代码

    local other = {paymentId = tostring(payment.itemId or ""), paymentChannel = "weixinpay"}
    tmpTb["parms"]["other"] = G_Json.encode(other) --扩展参数，用于传入其他特殊字段

    
    tmpTb["parms"]["value"] = "payEvent"
    local cjson = G_Json.encode(tmpTb)
    return G_accessCPlusFunction(cjson)
end

--国内买量巨量 adjust 自定义事件打点
function crazytankVoApi:sendRjoygnmlCustomEvent(eventName)
    local tmpTb = {}
    tmpTb["action"] = "customAction"
    tmpTb["parms"] = {}
    tmpTb["parms"]["value"] = "customEvent"
    tmpTb["parms"]["customEventName"] = eventName
    tmpTb["parms"]["other"] = ""
    local cjson = G_Json.encode(tmpTb)
    return G_accessCPlusFunction(cjson)
end

function crazytankVoApi:clearAllianceData()
    local vo = self:getVo()
    vo.alliance = nil
    vo.alliancename = nil
    vo.aid = 0
end

function crazytankVoApi:setPlayerAid(aid)
    local vo = self:getVo()
    vo.alliance = aid
    vo.aid = aid
end

--发送聊天公告
function crazytankVoApi:sendChatAnnouncement(catype, params)
    if catype == 2 then
        local petId = params.petId
        local petcfg = self:getPetCfgById(petId)
        if not petcfg or petcfg.ra < 5 then
            do return end
        end
    elseif catype == 3 then
        local mountId = params.mountId
        local mountCfg = self:getMountCfgById(mountId)
        if not mountCfg or mountCfg.ra < 5 then
            do return end
        end
    end
    local vo = crazytankVoApi:getVo()
    
    local reciverName = ""
    local sender = playerVoApi:getUid()
    local senderName = tostring(playerVoApi:getPlayerName())
    local level = vo.level or 1
    local rank = crazytankVoApi:getMilitaryRank()
    local power = vo.power or 0
    local pic = crazytankVoApi:getHead()
    local bpic = crazytankVoApi:getHfid()
    local contentType = 3
    local language = G_getCurChoseLanguage()

    local content = {subType = 4, contentType = contentType, message = "chat announcement", level = level, rank = rank, power = power, uid = sender, name = senderName, pic = pic, bpic = bpic, ts = base.serverTime, language = language, cfid = playerVoApi:getCfid(), catype = catype, params = params}

    chatVoApi:sendChatMessage(self.chatType, playerVoApi:getUid(), playerVoApi:getPlayerName(), 0, "", content)
end

--聊天公告
function crazytankVoApi:getChatAnnouncementInfo(catype, content)
    local msg, color = "", {}
    local params = content.params
    if catype == 1 then --礼包类的聊天公告
        local args = {content.name}
        local giftId = params.giftId
        if giftId == 1 then --新人礼包
            args[2] = getlocal("crazytank_giftlist_gk")
        elseif giftId == 2 then --终身卡
            args[2] = getlocal("crazytank_giftlist_zs")
        elseif giftId == 3 then --角色成长礼包
            args[2] = getlocal("crazytank_giftlist_cz")
        elseif giftId == 4 then --宝箱升级礼包
            args[2] = getlocal("crazytank_giftlist_sj")
        elseif giftId == 5 then --开箱回馈礼包
            args[2] = getlocal("crazyactive_JF_title")
        end
        msg = getlocal("crazytank_rewardChatMsg1", args)
        color = {G_ColorYellow, G_ColorRed, G_ColorYellow, G_ColorRed, G_ColorYellow}
    elseif catype == 2 then --佣兵获取类聊天公告
        local petId = params.petId
        local name = getlocal("crazypet_name", {getlocal(string.format("crazypet_name%d", petId))})
        local args = {content.name, name}
        
        msg = getlocal("crazytank_rewardChatMsg2", args)
        color = {G_ColorYellow, G_ColorRed, G_ColorYellow}

        local petcfg = self:getPetCfgById(petId)
        if petcfg and petcfg.ra then
            if petcfg.ra == 6 then
                table.insert(color, self.ecolor[7])
            else
                table.insert(color, self.ecolor[petcfg.ra])
            end
        end
        table.insert(color, G_ColorYellow)
    elseif catype == 3 then --将领获取类聊天公告
        local mountId = params.mountId
        local args = {content.name, self:getMountNameStr(mountId)}
        
        msg = getlocal("crazytank_rewardChatMsg2", args)
        color = {G_ColorYellow, G_ColorRed, G_ColorYellow}

        local mountCfg = self:getMountCfgById(mountId)
        if mountCfg and mountCfg.ra then
            table.insert(color, self.ecolor[mountCfg.ra])
        end
        table.insert(color, G_ColorYellow)
    end
    return msg, color
end

function crazytankVoApi:chatAnnouncementHandle(catype, content, layerNum)
    local params = content.params
    if catype == 1 then --礼包类的聊天公告
        local giftId = params.giftId
        if giftId == 1 then --新人礼包
            local _, firstGiftAllBuy = crazytankVoApi:getFirstGiftData()
            if not firstGiftAllBuy and crazytankVoApi:isFuncOpen(8) then
                crazytankVoApi:openNewJoinDialog(layerNum)
                return true
            end
        elseif giftId == 2 then --终身卡
            if self:checkFuncOpen(7) then
                crazytankVoApi:openLifelongCardDialog(layerNum)
                return true
            end
        elseif giftId == 3 then --角色成长礼包
            if self:checkFuncOpen(7) then
                crazytankVoApi:openGrowUpDialog(layerNum, 1)
                return true
            end
        elseif giftId == 4 then --宝箱升级礼包
            if self:checkFuncOpen(7) then
                crazytankVoApi:openGrowUpDialog(layerNum, 2)
                return true
            end
        elseif giftId == 5 then --开箱回馈礼包
            if self:checkFuncOpen(28) then
                crazytankVoApi:enterJFActiveSD(layerNum)
                return true
            end
        end
    elseif catype == 2 then --佣兵获取类聊天公告
        if self:checkFuncOpen(19) then
            crazytankVoApi:openPetMainDialog(layerNum + 1)
            return true
        end
    elseif catype == 3 then --将领获取类聊天公告
        if self:checkFuncOpen(12) then
            crazytankVoApi:openMountDialog(layerNum)
            crazytankVoApi:openGetMountDialog(layerNum + 1)
            return true
        end
    end
    return false
end

function crazytankVoApi:getPlayerAid()
    local vo = self:getVo()
    return vo.aid
end

--巅峰竞技场是否开启
function crazytankVoApi:isAdvanceArenaOpen(isTip)
    return self:isFuncOpen(15)
    -- local dfpvptl = self:getCfg().dfpvptl
    -- local serverStartTs = G_getWeeTs(base.startTs)
    -- local openDay = math.floor((base.serverTime - serverStartTs) / 86400)
    -- if openDay < dfpvptl then --巅峰竞技场开服时间限制 
    --     if isTip then
    --         G_showTipsDialog(getlocal("crazytank_karenaopen_lefttime", {dfpvptl - openDay}))
    --     end
    --     return false
    -- end
    -- if isTip then
    --     return self:checkFuncOpen(15)
    -- end
    -- return self:isFuncOpen(15)
end

--触发礼包
-- "cflb": {
--             "t": 1703692800,
--             "g": {       触发的开始时间, 出现次数于前台无关 ,是否购买充值的，领取过免费的idkey
--             礼包id拼上了i  "i2": [1703710490, 1, 0, [1]]    
--             }
--         },
function crazytankVoApi:getTriggerGiftData(isPush)
    local vo = isPush and self:getVo().active or self:getActiveVo()
    local cflb = vo.cflb and vo.cflb.g or {}
    local activeCfg = self:getActivityCfg().triggergf

    if not next(cflb) then
        print  " ============ e r r o r : 触发礼包数据 为 空 ============ "
    end

    if next(cflb) then
        for k,v in pairs(cflb) do
            if v[1] + 1800 > base.serverTime and v[3] and v[3] == 0 then
                local i = tonumber(RemoveFirstChar(k))
                return i,cflb["i"..i], activeCfg[i]            
            end
        end
    end
    return nil
end



--触发礼包 免费
function crazytankVoApi:triggerGiftFreeSocket(clickCallBack,id)
   local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self:updateActiveData(sData.data)
            if sData.data.crazytank then
                self:formatData(sData.data.crazytank)
                if sData.data.crazytank.active then
                    self:updateActiveData(sData.data)
                end
            end
            -- self:sockRequest("get", {}, function (...)
                
                    if sData.reward then
                        -- FormatItem2(sData.reward, true, true)
                        local rewardList = self:FormatItem(sData.reward)
                        G_takeReward(rewardList, sData, true)
                    elseif sData.data.reward then
                        -- FormatItem2(sData.data.reward, true, true)

                        local rewardList = self:FormatItem(sData.data.reward)
                        G_takeReward(rewardList, sData.data, true)
                    end
                    if clickCallBack then
                        clickCallBack()
                    end

            -- end)

        end
    end
    socketHelper:crazyTank_cflbGift(socketCallback,id) 
end

function crazytankVoApi:enterTriggerGift(layerNum,curGiftData,closeCallBack)
    local params = {}
    params.layerNum = layerNum + 1
    params.titleStr = " "
    params.width = 640
    params.height = 415
    params.closeCallBack = closeCallBack

    params.dataTb = curGiftData

    require "luascript/script/game/scene/gamedialog/crazytank/crazytankTriggerGift"
    local td = crazytankTriggerGift:new()
    local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg = params.jpgBg, dataTb = params.dataTb}
    td:init(initData)
end

function crazytankVoApi:setCurTriggerGiftZgPid(curPid)
    self.triggerGiftZgPid = curPid
end
function crazytankVoApi:getCurTriggerGiftZgPid( )
    return self.triggerGiftZgPid
end
function crazytankVoApi:getTriggerGiftRewardByZgPid(useZgPid)
    if not useZgPid or useZgPid == 0 then
        do return end
    end
    self:setCurTriggerGiftZgPid()
    local activeCfg = self:getActivityCfg().triggergf
    for k,v in pairs(activeCfg) do
        -- for m,n in pairs(v) do
            for ii,jj in pairs(v) do
                if jj.pid and ( useZgPid == jj.pid or useZgPid == jj.depid ) then
                    G_SyncData(function() 
                        FormatItem2(jj.r,false,true)
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                        eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                    end )
                    do return end
                end 
            end
        -- end
    end
end


---------------------------- 功能开启奖励 ----------------------------

function crazytankVoApi:isFuncAreaOpen( )
    --如果需要加开关在这写就可以
    return self:checkFuncOpen(35)
end

function crazytankVoApi:openFuncAreaDialog(layerNum)
    local crazytankFuncAreaDialog = require "luascript/script/game/scene/gamedialog/crazytank/activity/crazytankFuncAreaDialog"
    crazytankFuncAreaDialog:create(layerNum)
end
--是否有奖励没有领取
function crazytankVoApi:isFuncAreaAwardRedTip( )
    if not self.funcAreaFmtTb then
        print " ====== self.funcAreaFmtTb is not over fmt ====== "
        do return false end
    end
    -- local lockTb = self:getActiveVo().lockTb
    local funcAreaFmtTb = self.funcAreaFmtTb

    for k,v in pairs(funcAreaFmtTb) do
        local isOpen = self:isFuncOpen(v.fid)
        -- if isOpen and not lockTb["t"..v.type] then--lockTb["t"..v.type] 对应功能领奖记录
        --         do return true end
        -- end
        if not v.locked and isOpen then
            do return true end
        end
    end
    return false
end

--按照index 格式化funcopen表
function crazytankVoApi:FormtFuncopenTbToUseBeFuncAreaAward(isForceFmt)
    if not isForceFmt then
        if not self.funcAreaFmtTb then
            self.funcAreaFmtTb = {}
        else
            return true
        end
    else
        self.funcAreaFmtTb = {}
    end
    local lockTb = self:getActiveVo().lockTb
    local funcopen = self:getCfg().funcopen
    local useIndex = 1
    for k,v in pairs(funcopen) do
        if v.index then
            self.funcAreaFmtTb[useIndex] = G_clone(v)
            self.funcAreaFmtTb[useIndex].fid = k
            if lockTb["t"..v.type] then
                self.funcAreaFmtTb[useIndex].locked = true
            end
            useIndex = useIndex + 1
        end
    end

    local function sortHandl(a, b)
        if a.index and b.index then
            return a.index < b.index
        end
    end
    table.sort(self.funcAreaFmtTb,sortHandl)
    return true
end

--显示奖励排序 
function crazytankVoApi:getShowFuncAreaAwardListTb()
    if not self.funcAreaFmtTb then
        print " ====== self.funcAreaFmtTb is not over fmt 22 ====== "
        do return false end
    end

    local lockTb = self:getActiveVo().lockTb
    local funcAreaFmtTb = self.funcAreaFmtTb

    local RewardTb = {}
    local noOpenTb = {}
    local showList = {}

    for k,v in pairs(funcAreaFmtTb) do
        local isOpen = self:isFuncOpen(v.fid)
        if isOpen then 
            if v.locked or lockTb["t"..v.type] then--lockTb["t"..v.type] 对应功能领奖记录
                table.insert(RewardTb,v)
            else
                funcAreaFmtTb[k].unReward = true
                table.insert(showList,v)
            end
        elseif not isOpen then
            table.insert(noOpenTb,v)
        end
    end

    for k,v in pairs(noOpenTb) do
        table.insert(showList,v)
    end
    for k,v in pairs(RewardTb) do
        table.insert(showList,v)
    end
    -- print(" -------- showList --------")
    -- G_dayin(showList)
    return showList
end

function crazytankVoApi:socketFuncAreaAward(callback,typeId)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            self:updateActiveData(sData.data)
            if sData.data.crazytank then
                self:formatData(sData.data.crazytank)
                -- if sData.data.crazytank.active then
                --     self:updateActiveData(sData.data)
                -- end
            end
            if sData.reward then
                local rewardList = self:FormatItem(sData.reward)
                G_takeReward(rewardList, sData, true)
            elseif sData.data.reward then
                local rewardList = self:FormatItem(sData.data.reward)
                G_takeReward(rewardList, sData.data, true)
            end
            self:FormtFuncopenTbToUseBeFuncAreaAward(true)
            if callback then
                callback()
            end
        end
    end
    socketHelper:crazyTank_unlockSocket(socketCallback,typeId) 
end

function crazytankVoApi:createBeAttEff(selectBeAttEffId)
    --CTB_Bomb_COM1
    local effStr = "CTB_Bomb_COM"
    if selectBeAttEffId > 1 then
        effStr = "ct_beAttEff_"..selectBeAttEffId.."_"
    end
    local container = CCSprite:createWithSpriteFrameName(effStr.."1.png")
    local beAttEffArr = CCArray:create()
    for k = 1, 10 do
        print(effStr..k..".png")
        beAttEffArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(effStr..k..".png"))
    end
    local beAttEffAnimation = CCAnimation:createWithSpriteFrames(beAttEffArr)
    beAttEffAnimation:setDelayPerUnit(0.1)
    local beAttEffAnim = CCAnimate:create(beAttEffAnimation)
    local det = CCDelayTime:create(1)
    container:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(beAttEffAnim,det)))

    return container
end

function crazytankVoApi:getCurBeAttEffId()
   local vo = self:getVo()
   return vo.beAtteffview or 1 
end

function crazytankVoApi:isBeAttEffUnlock(id)
    local vo = self:getVo()

    if id == 1 then
        return true
    end

    if next(vo.haveeffowned) and G_table_contains(vo.haveeffowned,id) then
        return true
    end

    if vo and vo.ulimit and vo.ulimit.eb then
        for k,v in pairs(vo.ulimit.eb) do
            if tonumber(v) == tonumber(id) then
                return true
            end
        end
    end

    return false
end

function crazytankVoApi:getBattleDataInCrazytankNewJoinDialog(choseType)
    if not choseType then
        return '{"uid":1000640,"msg":"Success","ts":1763123373,"ret":0,"data":{"reward":{"p":{"p20":1}},"report":{"r":1,"p":[{"ap":0,"t":[[35,200]],"h":1},{"ap":0,"t":[[1,200]],"h":0}],"d":[["z11-21-50-150","z21-11-50-150"],["z11-21-50-100","z21-11-50-100"],["z11-21-50-50","z21-11-50-50"],["z11-21-50-0"]]}},"rnum":42,"zoneid":1,"cmd":"crazytank.battle.adventure"}'
    elseif choseType == 1 then 
        return '{"uid":1000640,"msg":"Success","ts":1763123373,"ret":0,"data":{"reward":{"p":{"p20":1}},"report":{"r":1,"p":[{"ap":0,"t":[[35,200]],"h":1,"eb":3},{"ap":0,"t":[[1,200]],"h":0}],"d":[["z11-21-50-150","z21-11-50-150"],["z11-21-50-100","z21-11-50-100"],["z11-21-50-50","z21-11-50-50"],["z11-21-50-0"]]}},"rnum":42,"zoneid":1,"cmd":"crazytank.battle.adventure"}'
    end
end

--羁绊数据
function crazytankVoApi:getFetterData()
    local cfg = self:getCfg()
    local mountData = self:getMountData()
    local have = mountData.m or {}
    local fetterData = mountData.t or {} --羁绊

    local fetter = {}
    local totalBuff = {}
    for key, item in ipairs(cfg.mountspartner) do
        local info = {}
        info.key = key

        local sKey = "i" .. key
        local sItem = fetterData[sKey] or {}

        local totalLv = 0
        local num = 0
        local hero = {}
        for kkk, slotId in pairs(sItem) do
            if slotId > 0 then
                totalLv = totalLv +  have[slotId][2]
                num = num + 1

                hero[kkk] = {}
                hero[kkk].slotId = slotId
                hero[kkk].mountId = have[slotId][1]
                hero[kkk].lv = have[slotId][2]

                local mountCfg = self:getMountCfgById(hero[kkk].mountId)
                hero[kkk].ra = mountCfg.ra
            end
        end

        local active = false
        if num == SizeOfTable(item.condition) then
            active = true
        end  

        local valueIndex = 1
        local showInfo = {}
        for index, lv in ipairs(item.lv) do
            local isUp = false
            if totalLv >= lv then
                valueIndex = index
                isUp = true
            end

            local buffInfo = {}
            for kkkkkk, vvvvvvvv in ipairs(item.sx) do
                buffInfo[vvvvvvvv] = item.sxvalue[kkkkkk][index]
            end
            local stateInfo = {}
                  stateInfo.buff = buffInfo
                  stateInfo.lv = lv
                  stateInfo.active = active
                  stateInfo.isUp = isUp
            table.insert(showInfo, stateInfo)
        end


        local sx = {}
        for iiiiii, key in ipairs(item.sx) do
            sx[key] = item.sxvalue[iiiiii][valueIndex]

            if active then
                totalBuff[key] = totalBuff[key] or 0
                totalBuff[key] = totalBuff[key] + item.sxvalue[iiiiii][valueIndex]
            end
        end

        info.condition = G_clone(item.condition)
        info.sx = sx
        info.active = active
        info.hero = hero

        info.showInfo = showInfo

        table.insert(fetter, info)

    end

    -- dump(fetter, "fetter ====> ", 10)
    return fetter, totalBuff
end


function crazytankVoApi:getCanSelectMount(_qua, skipId)
    local mountData = self:getMountData()
    local have = G_clone((mountData.m or {}))
    local cfg = self:getCfg()
    local fetterData = mountData.t or {} --羁绊

    local raTmp = {}
    for slotId, vvv in pairs(have) do
        local mountId = vvv[1]
        local mountCfg = self:getMountCfgById(mountId)
        raTmp[mountCfg.ra] = raTmp[mountCfg.ra] or {}
        raTmp[mountCfg.ra][slotId] = vvv
        vvv[4] = slotId
    end

    local needTmp = raTmp[_qua]
    local ret = {}
    if needTmp and next(needTmp) then
        for key, item in ipairs(cfg.mountspartner) do
            local sKey = "i" .. key
            local sItem = fetterData[sKey] or {}
            for kkk, slotId in pairs(sItem) do
                if skipId and skipId == slotId then

                else
                    needTmp[slotId] = nil
                end
            end
        end

        for _, vvv in pairs(needTmp) do
            local info = {}
                  info.ra = _qua
                  info.lv = vvv[2]
                  info.mountId = vvv[1]
                  info.slotId = vvv[4]

            table.insert(ret, info)
        end

        table.sort( ret, function(aaa, bbb)
            return aaa.lv > bbb.lv
        end)
    end

    return ret
end

function crazytankVoApi:isFetterOpen()
    local mountData = self:getMountData()
    local fetterData = mountData.t or {} --羁绊
    if next(fetterData) then
        return true
    end
    return false
end

function crazytankVoApi:checkFetterOpen()
    local mountData = self:getMountData()
    local have = mountData.m or {}
    local fetterData = mountData.t or {} --羁绊

    if not next(fetterData) then
        if next(have) then
            local mountlv = self:getCfg().mountlv --坐骑等级-不同品质最大等级不同
            local isOpen = false
            for _, vvv in pairs(have) do
                local mountId = vvv[1]
                local lv = vvv[2]
                local ra =  self:getMountCfgById(mountId).ra
                local maxlv = mountlv[ra].maxlv
                if lv >= maxlv then
                    isOpen = true
                    break
                end
            end

            if isOpen then
                crazytankVoApi:sockRequest("mount.trammels", {index = 1, id = 0, slot = 1 }, function (...) end) 
            end

        end
    end
end

-- 当前是活动开启的第几天
-- function crazytankVoApi:getCurDay()
-- 	local day = 1
-- 	local vo=self:getVo()
--     if vo and vo.list and vo.list[1] then
--         day = SizeOfTable(vo.list[1])
--     end
-- 	return day
-- end

function crazytankVoApi:getCurDay()
	local vo=self:getVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end

-- 日榜天数信息
function crazytankVoApi:getDayList()
    local nameList, idList = {}, {}
    local num = self:getCurDay()
    for k = 1, num, 1 do
        local nameStr = getlocal("activity_sevendays_dayCount", {k})
        table.insert(nameList, nameStr)
        table.insert(idList, 1)
    end
    return nameList, idList
end

function crazytankVoApi:getGiftRMB(giftTb)
    local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil, true)
    local moneyNum = RMBTb[giftTb.chargeCN].rmb
    local payCfg = G_getPayCfg("platCfgStoreCfg")
    if G_isZhCN() == false then
        moneyNum = G_getMoney_new(giftTb.chargeDe)
    end
    local mType = payCfg.moneyType[GetMoneyName()]
    local costStr = getlocal("ac_dybjj_lb1", {moneyNum, mType})
    return costStr
end



function crazytankVoApi:getB1()
    local vo = self:getVo()
    if vo["p1"] then
        return vo["p1"]
    end
    return 0
end

function crazytankVoApi:canReward()
    return false
end

-- 是否是领奖时间
function crazytankVoApi:acIsStop()
    local vo = self:getVo()
    if vo and base.serverTime < self:getTaskEndTime() then
        return false
    end
    return true
end

function crazytankVoApi:getTaskEndTime()
    local endTime = self:getVo().et or 0
    local time = endTime - (24*3600)
    return time
end

function crazytankVoApi:getAcEndTime()
    local vo = self:getVo()
    if vo then 
        local endTime = vo.et or 0
        local time = endTime - (23*3600)
        if vo and base.serverTime < time then
            return false
        end
    end
    return true
end






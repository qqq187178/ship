local acLhljBoxActiveVo = require "luascript/script/game/gamemodel/acLhljBox/acLhljBoxActiveVo"

acLhljBoxVoApi = {
	eindex = {a = 1, b = 2, c = 3, d = 4, e = 5, f = 6, g = 7, h = 8, i = 9, j = 10, k = 11, l = 12},
    ecolor = {ccc3(235, 235, 235), ccc3(1, 255, 240), ccc3(103, 184, 255), ccc3(179, 103, 255), ccc3(255, 255, 130), ccc3(255, 214, 30), ccc3(255, 71, 71), ccc3(115, 255, 255), ccc3(255, 130, 255)},
    attributesKeySort = {"speed", "life", "attack", "defence", "bs", "ca", "da", "dg", "cr", "vt", "abs", "aca", "ada", "adg", "acr", "avt",  "hpa", "ata"},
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
    eak = {"fight", "speed", "life", "attack", "defence", "block", "pierce", "accurate", "avoid", "critical", "decritical", "critDmg", "decritDmg"},

    arenaRankList = {},
    arenaAttackList = {},
}

function acLhljBoxVoApi:clearAll()
    self:clear()
	self:clearArenaData()
    if(self.vo and self.vo.clear)then
		self.vo:clear()
	end
end

function acLhljBoxVoApi:clearArenaData()
    self.roomid = nil
    self.kfhost = nil
    self.kfport = nil
    self.kfSocketConnected = nil
    self.arenaRankList = {}
    self.arenaAttackList = {}
    self.arenaBeAttackedLog = {}
    self.advanceArenaProtectTime = 0
    self.advanceArenaRank = 0
    self.advanceArenaWeekRank = 0
    self.advanceArenaDayRank = 0
end

function acLhljBoxVoApi:clear()
	if self == nil then
		do return end
	end
    self.isAuto = false
    self.allShowedDialogCount = 0
end

function acLhljBoxVoApi:getVo()
    if not self.vo then
        -- self.vo = crazytankVo:create()
        self.vo = activityVoApi:getActivityVo("lhljBox")
    end
    return self.vo
end

function acLhljBoxVoApi:getActiveVo()
    if not self.activeVo then
        self.activeVo = acLhljBoxActiveVo:create()
    end
    self.activeVo:getLevel()
    return self.activeVo
end

function acLhljBoxVoApi:updateActiveData(data)
    local vo = self:getActiveVo()
    vo:refresh(data)
end

function acLhljBoxVoApi:isOpen()
	return base.shipFormationSwitch == 1
end

-- 是不是领奖期
function acLhljBoxVoApi:checkIsRewardTime(showTips)
    local isRewardTime = false
    local vo = self:getVo()
    local rewardBeginTime
    local acEt
    if vo and vo.et and vo.et > 0 then
        acEt = vo.et
        rewardBeginTime = vo.et - 86400 - 3600*2 + 60
    end
    if rewardBeginTime and base.serverTime >= rewardBeginTime then
        isRewardTime = true
    end
    if showTips and isRewardTime == true then
        G_showTipsDialog(getlocal("lldj_gameEndTip"))
    end
    return isRewardTime, rewardBeginTime, acEt
end

function acLhljBoxVoApi:isCanEnter(isShowTips)
	-- if self:isOpen() == false then
	-- 	if isShowTips then
	-- 		G_showTipsDialog(getlocal("backstage180"))
	-- 	end
	-- 	return false
	-- end
	local openLv = self:getOpenLv()
	if playerVoApi:getPlayerLevel() < openLv then
		if isShowTips then
			G_showTipsDialog(getlocal("elite_challenge_unlock_level", {openLv}))
		end
		return false
	end
	return true
end

function acLhljBoxVoApi:isOpen2( )
	if not self:isOpen() then
		return false
	end

	local openLv = self:getOpenLv()
	return playerVoApi:getPlayerLevel() >= openLv
end


function acLhljBoxVoApi:getOpenLv()
	local cfg = self:getCfg()
	return cfg.levelLimit
end

--获取配置
function acLhljBoxVoApi:getCfg()
	if self.lhljBoxCfg == nil then
		G_requireLua("config/gameconfig/lhljBoxCfg")
		self.lhljBoxCfg = lhljBoxCfg
	end
	return self.lhljBoxCfg
end

--获取活动配置
function acLhljBoxVoApi:getActivityCfg()
	G_requireLua("config/gameconfig/lhdkActivityCfg")
	return lhdkActivityCfg
end

--获取
function acLhljBoxVoApi:getGrowCfg()
	if self.playerGrowCfg == nil then
		G_requireLua("config/gameconfig/playerGrowCfg")
		self.playerGrowCfg = playerGrowCfg
	end
	return self.playerGrowCfg
end

--获取战舰配置
function acLhljBoxVoApi:getTroopsCfg()
	if self.troopsCfg == nil then
		G_requireLua("config/gameconfig/troopsCfg")
		self.troopsCfg = troopsCfg
	end
	return self.troopsCfg
end

function acLhljBoxVoApi:getTroopsCfgById(id)
	local cfg = self:getTroopsCfg()
	if cfg and cfg.tList and cfg.tList[id] then
		return cfg.tList[id]
	end
end


function acLhljBoxVoApi:getCurTask()
    local vo = self:getVo()
    if vo and vo.task[1] then
        return vo.task
    end
end

--功能解锁判断，根据任务完成情况解锁
function acLhljBoxVoApi:isFuncOpen(id, ctvo)
    -- if true then
    --     return true
    -- end
    local funcopen = self:getCfg().funcopen
    local fid = "func" .. id 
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

function acLhljBoxVoApi:sockRequest(cmd, args, callback, waiting, errorCallback)
    local isNetWaiting = true
    if waiting == false then
        isNetWaiting = false
    end
    if cmd == "box.lottery" or cmd == "equip.use" then
        isNetWaiting = false
    end
    
    local vo = self:getVo()
    local level, boxlv 
    if vo then
        level, boxlv = vo.level, vo.boxlv
    end

    socketHelper:sendReq(string.format("lhljBox.%s", cmd), args, function (fn, data)

        local ret, sData = base:checkServerData(data)

        if ret then
            local data = {}
            if sData.data.lhljBox then
                self:formatData(sData.data.lhljBox)
                if sData.data.lhljBox.active then
                    self:updateActiveData(sData.data)
                end
            end
            if sData.data.war then
                self.battlePassOpenTime = sData.data.war
            end
            if sData.data.lhljkarena then
                self:formatArenaData(sData.data.lhljkarena)
            end
            -- if sData.data.crazytower then
            --     self:formatTowerData(sData.data.crazytower)
            -- end
            -- if sData.data.cut then
            --     self:updateActiveData(sData.data)
            -- end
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
 
            --刷新道具  battle.challenge "battle.raid" "box.buyupgrade"
            if cmd == "box.buyupgrade" or cmd == "battle.raid" or cmd == "battle.challenge" or cmd == "karena.battle" or cmd == "equip.sale" or cmd == "box.lottery" or cmd == "box.upgrade" then
                eventDispatcher:dispatchEvent("shipFormation.ChangeGem", {type = "changeProp"})
            end

            --刷新宝箱数量
            if cmd == "battle.raid" or cmd == "battle.challenge" then
                eventDispatcher:dispatchEvent("LhljBox.message", {type = "box.upgrade"})
            end

            if self:isTaskChanged() then
                eventDispatcher:dispatchEvent("LhljBox.message", {type = "task.changed"})
            end
            -- if cmd == "wing.upgrade" then
            --     eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
            -- elseif cmd == "active.mine" then
            --     G_dadian2("crazytank_xb_num", 1)
            -- end

            -- local vo = self:getVo()
            -- if vo.level > level then
            --     self:sendLevelUpgradeTrackEvent(vo.level)
            -- end
            -- if vo.boxlv > boxlv then
            --     self:sendBoxLevelUpgradeTrackEvent(vo.boxlv)
            -- end
        else
            if errorCallback and type(errorCallback) == "function" then
                errorCallback()
            end
            --容错 
            if cmd == "equip.useShip" or cmd == "equip.use" or cmd == "equip.addShip" or cmd == "box.lottery" or cmd == "task.reward" then
                if otherGuideMgr.isGuiding then
                    otherGuideMgr:endNewGuid()
                end
            end
        end
    end, isNetWaiting)
end

function acLhljBoxVoApi:isTaskChanged()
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

function acLhljBoxVoApi:getShipList()
	local troops = self.vo.troops or {}
	local temp = {}
    local temp1 = {}
	for key, value in pairs(troops) do
        local data = {troopID = key,num = value}
        local cfg = self:getTroopsCfgById(key)
        if cfg.tType == 8 then
            data = nil
        else
            data.cfg = self:getTroopsCfgById(key)
        end
        if data  then
            table.insert(temp,data)
        end
	end

    table.sort(temp, function(t1, t2)
        local cfg1 = t1.cfg
        local cfg2 = t2.cfg
        return cfg1.quality > cfg2.quality
    end)

    local function sortFunc(data)
		local sub = 1
		local idx = 1
		for key, value in ipairs(data) do		--组装成4个一组
			if not temp1[sub] then
				temp1[sub] = {}
			end
			table.insert(temp1[sub],value)
			idx = idx + 1
			if idx > 4 then
				idx = 1
				sub = sub + 1
			end
		end
	end
    sortFunc(temp)
	return temp1
end

function acLhljBoxVoApi:formatData(data)
    local vo = self:getVo()
    vo:updateSpecialData(data)
end

function acLhljBoxVoApi:isHasLastLotteryEquip()
    local vo = self:getVo()
    if vo.lastlottery and next(vo.lastlottery) then
        return true
    end
    return false
end

function acLhljBoxVoApi:equipCompare(e1, e2)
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

function acLhljBoxVoApi:formatAttributeValue(ek, ev)
    if ek == "fight" or ek == "speed" or ek == "life" or ek == "attack" or ek == "defence" or ek == "mu" then
        if ek == "fight" then
            return math.floor(ev + 0.5)
        else
            return math.floor(ev)
        end
    else
        if ev == 0 then
            return "0%"
        end
        return string.format("%.2f%%", ev * 100)
    end
end

function acLhljBoxVoApi:getEquipNameAndColor(eId, eQuality)
    local s1 = getlocal(string.format("ac_lhlj_ep%s_name", self:getEquipIndexById(eId)))
    local s2 = getlocal(string.format("ac_lhlj_equip_color%d", eQuality))
    local name = getlocal("crazytank_equip_name", {s2, s1})
    local color = self.ecolor[eQuality]
    return name, color
end

function acLhljBoxVoApi:getEquipIndexById(eId)
    local etype = string.sub(eId, 1, 1)
    return string.format("e%d", tonumber(self.eindex[etype]))
end

function acLhljBoxVoApi:formatData(data)
    local vo = self:getVo()
    vo:updateSpecialData(data)
end

function acLhljBoxVoApi:getEquipPic(eId)
    return string.format("crazyship_equip_%s.png", self:getCfg().eqlsit2[eId].icon)
end

function acLhljBoxVoApi:getShipPic(troopId)
    local tCfg = self:getTroopsCfgById(troopId)
    if tCfg and tCfg.tType == 8 then
        return self:getShipInfoPic(troopId)
    else
        return string.format("ac_lhlj_ship_%s.png", troopId)
    end
end

function acLhljBoxVoApi:getShipIconPic(troopId)
    return string.format("lhlj_ship_icon_%s.png", troopId)
end

function acLhljBoxVoApi:getShipName(troopId)
    return getlocal(string.format("ac_lhlj_ship_name_%s", troopId))
end

function acLhljBoxVoApi:getShipInfoPic(troopId)
    return string.format("ac_lhlj_ship_big_%s.png", troopId)
end

-- 带兵量
function acLhljBoxVoApi:getTroopsNum()
    local growCfg = self:getGrowCfg()
    local tNum = 0
    if self.vo and self.vo.level then
        tNum = growCfg.troopNums[self.vo.level]
    end
    return tNum
end

--主入口界面
function acLhljBoxVoApi:main(layerNum)
	if self:isCanEnter(true) == true then
		acLhljBoxVoApi:sockRequest("get",{},function()
			require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxCfg"
			require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxMainDialog"
			local td = acLhljBoxMainDialog:new(layerNum)
		    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil,"", true, layerNum)
		    sceneGame:addChild(dialog, layerNum)
		end)
	end
end

--道具列表
function acLhljBoxVoApi:showPropListNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxPropNode"
	local td = acLhljBoxPropNode:new(layerNum)
	local dialog = td:init(layerNum,parent)
	return dialog
end

--军港
-- function acLhljBoxVoApi:showNavalPortNode(layerNum,parent)
-- 	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxNavalPortNode"
-- 	local td = acLhljBoxNavalPortNode:new(layerNum)
-- 	local dialog = td:init(layerNum,parent)
-- 	return dialog
-- end

--切换装备界面
function acLhljBoxVoApi:showChangeEquipNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxChangeEquipNode"
	local td = acLhljBoxChangeEquipNode:new(layerNum)
	local dialog = td:init(layerNum,parent)
	return dialog
end

--战舰入军港界面
function acLhljBoxVoApi:showAddShipNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxAddShipSD"
	local td = acLhljBoxAddShipSD:new(layerNum)
	local dialog = td:init(layerNum,parent)
	return dialog
end

--战舰详情
function acLhljBoxVoApi:showEquipDetailSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxEquipDetailSD"
	local td = acLhljBoxEquipDetailSD:new()
	local initData = {
		pos = params.pos,
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = "", --getlocal("planeRefit_attributeDetails"),
		noTouch = true, 
        isShip = params.isShip,
		dataTb = params.data
	}
    td:init(initData)
end


--军港详情
function acLhljBoxVoApi:showBoxNavalSD(layerNum,parent,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxNavalPortNode"
	local td = acLhljBoxNavalPortNode:new(layerNum,parent)
	local initData = {
		layerNum = layerNum,
		width = G_SW,
		height = G_SH,
		titleStr = "", --getlocal("planeRefit_attributeDetails"),
		noTouch = true,
        pos = params.pos,
		dataTb = {

		}
	}
    td:init(initData)
end

--宝箱升级
function acLhljBoxVoApi:showBoxUpSD(layerNum,parent,closeCallBack)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxUpSD"
	local td = acLhljBoxUpSD:new(closeCallBack)
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
		noTouch = true,
        needRefresh = true,
        closeCallBack = closeCallBack,
		dataTb = {

		}
	}
    td:init(initData)
end

--结算界面
function acLhljBoxVoApi:showBattleResult(layerNum,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleResult"
	local td = lhljBoxBattleResult:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
		-- noTouchBg = true,
        isWin = params.isWin,
        closeCallBack = params.closeCallBack,
		dataTb = params.dataTb,
	}
    td:init(initData)
end

--竞技场结算界面
function acLhljBoxVoApi:showArenaBattleResult(layerNum,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleArenaResult"
	local td = lhljBoxBattleArenaResult:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
		-- noTouchBg = true,
        isWin = params.isWin,
        closeCallBack = params.closeCallBack,
		dataTb = params.dataTb,
	}
    td:init(initData)
end

--关卡详情小界面
function acLhljBoxVoApi:showChapterSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/battle/lhljBoxChapterSD"
	local td = lhljBoxChapterSD:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
        closeCallBack = params and params.closeCallBack or nil,
		dataTb = {

		}
	}
    td:init(initData)
end

--Boss详情小界面
function acLhljBoxVoApi:showBossSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/battle/lhljBoxBossSD"
	local td = lhljBoxBossSD:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
        closeCallBack = params and params.closeCallBack or nil,
		dataTb = {

		}
	}
    td:init(initData)
end

--任务详情小界面
function acLhljBoxVoApi:showTaskSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/acLhljBox/battle/lhljBoxTaskSD"
	local td = lhljBoxTaskSD:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
        closeCallBack = params and params.closeCallBack or nil,
		dataTb = {

		}
	}
    td:init(initData)
end

--宝箱升级
function acLhljBoxVoApi:showBoxSpeedSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxSpeedSD"
	local td = acLhljBoxSpeedSD:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
		noTouch = true,
		dataTb = {

		}
	}
    td:init(initData)
end


--自动开箱
function acLhljBoxVoApi:showBoxAutoSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxAuto"
	local td = acLhljBoxAuto:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
		noTouch = true,
		dataTb = {

		}
	}
    td:init(initData)
end


--获得切换装备品质底图
function acLhljBoxVoApi:getEquipInfoQuaityBg(quality)
	return "ac_lhlj_change_bg" ..quality .. ".png"
end

--获得装备info品质底图
function acLhljBoxVoApi:getEquipInfoBg(quality)
	return "ac_lhlj_info_bg" ..quality .. ".png"
end


--获得装备品质底图
function acLhljBoxVoApi:getEquipQuaityBg(eqIndex,eqId)
    local cfg = self:getTroopsCfgById(eqId)
	local quality = cfg and cfg.quality or 1
	if cfg and cfg.tType == 8 then
		return "ac_lhlj_ship_big_bg" ..quality .. ".png", quality
	else
		return "ac_lhlj_ship_bg" ..quality .. ".png", quality
	end
end

--获得配件品质底图
function acLhljBoxVoApi:getPjQuaityBg(eqId,quality)
	local quality = quality or 2
	local cfg = acLhljBoxCfg.accessoryCfg[eqId] 
	return "ac_lhlj_pj_bg" .. cfg.eqBgType .. "_" .. quality .. ".png"
end

function acLhljBoxVoApi:getPower()
    local vo = self:getVo()
    if vo.power then
        return vo.power
    end
    return 0
end

function acLhljBoxVoApi:getTaskPro(type) --获取任务奖励进度条进度 1每日2每周 返回进度 进度数值 上限数值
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

function acLhljBoxVoApi:checkTaskProReState(type, idx) --返回任务进度奖励领取状态 0未完成 1可领取 2已领取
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


--获得抽到的奖励 图片和 品质
function acLhljBoxVoApi:getLotteryPicAndQuaity(index,equip)
	local epic,quality = "",1
    local equipData = equip or self.vo.lastlottery[index]
	if equipData and equipData.isShip then
        local cfg = self:getTroopsCfgById(equipData.troopID)
        epic = self:getShipPic(equipData.troopID)
        quality = cfg.quality
    else
        epic = self:getEquipPic(equipData[1])
        quality = equipData[3] or 1
    end
	return epic,quality
end

function acLhljBoxVoApi:canReward()
	return false
end

function acLhljBoxVoApi:isAutoLottery()
    return self.isAuto
end

function acLhljBoxVoApi:setAutoLotteryStatus(flag)
    self.isAuto = flag
end

function acLhljBoxVoApi:getResourceNum(rid)
    if rid == "gems" then
        return playerVoApi:getGems()
    end
    local vo = self:getVo()
    if vo and vo[rid] then
        return vo[rid]
    end
    return 0
end

function acLhljBoxVoApi:consumeRes(rid, num)
    if rid == "gems" then
        playerVoApi:setGems(playerVoApi:getGems() - num)
        do return end
    end
    local vo = self:getVo()
    if vo.props then
        vo.props[rid] = (vo.props[rid] or 0) - num
        if vo.props[rid] <= 0 then
            vo.props[rid] = 0
        end
    end
end

function acLhljBoxVoApi:getShipAttr(troopID)
	local temp = {}
	local eak = self.eak--{"fight","speed", "life", "attack", "defence"}
	local cfg = self:getTroopsCfgById(troopID)
	for k,v in pairs(eak) do
        local num = cfg[v]
        if num and num > 0 then
            table.insert(temp,{key = v,value = num})
        end
	end
	return temp
end

function acLhljBoxVoApi:getAccessoryAttr(data,power)
	local temp = {}
    local eak = {"speed", "life", "attack", "defence", "block", "pierce", "accurate", "avoid", "critical", "decritical", "critDmg", "decritDmg"}
	for k,v in ipairs(data) do
        if v and type(v) == "table" then
            for kk, vv in pairs(v) do
                local t = {}
                t.key = vv[1]
                t.value = vv[2]
                if vv[2] > 0 then
                    -- t.isFj = true
                    table.insert(temp,t)
                end
            end
        elseif v and v > 0 then
            table.insert(temp,k,{key = eak[k],value = v})
        end
	end
    if not power or type(power) ~= "number" then
        power = 0
    end
    table.insert(temp,1,{key = "fight",value = power})
	return temp
end

function acLhljBoxVoApi:getShipDetailData(troopID)
	local temp = {}
    local eak = self.eak--{"fight", "speed", "life", "attack", "defence", "block", "pierce", "accurate", "avoid", "critical", "decritical", "critDmg", "decritDmg"}
	local cfg = self:getTroopsCfgById(troopID)
    temp[1] = troopID   --名字
    temp[2] = cfg.lv
    temp[3] = cfg.quality
    temp[4] = {}
	for k,v in pairs(eak) do
		local num = cfg[v]
        if num and num > 0 then
            table.insert(temp[4],{key = v,value = num})
        end
	end
	return temp
end

function acLhljBoxVoApi:getTreasureBoxAutoLotterySettings()
    local vo = self:getVo()
    local key = string.format("lhljBox@autolottery@%s", tostring(playerVoApi:getUid()))
    key = key .. "@" .. vo.et
    local str = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if str ~= "" then
        self.auto = G_Json.decode(str)
    end
    return self.auto
end

function acLhljBoxVoApi:getPropNum(key)
    local ownNum = 0
    local vo = self:getVo()
    if vo and vo.props and vo.props[key] then
        ownNum = vo.props[key]
    end
    return ownNum
end

function acLhljBoxVoApi:setTreasureBoxAutoLotterySettings(settings)
    local vo = self:getVo()
    local str = G_Json.encode(settings)
    local key = string.format("lhljBox@autolottery@%s", tostring(playerVoApi:getUid()))
    key = key .. "@" ..vo.et
    CCUserDefault:sharedUserDefault():setStringForKey(key, str)
    CCUserDefault:sharedUserDefault():flush()
end

--挑战券上限
function acLhljBoxVoApi:getpkpropMax()
    local pvpmumax = self:getCfg().newpvpmumax
    return pvpmumax --+ (self.attributes["mu"] or 0)
end

function acLhljBoxVoApi:isAutoFinished()
    self.vo = self:getVo()
    local equip = self.vo.lastlottery[1] or {}
    if equip.isShip then    --如果是战舰
        return false
    end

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

function acLhljBoxVoApi:getEquipQuality(eId)
    return self:getCfg().eqlsit2[eId].q
end

--1 够买升级进度 2升级 3 加速 4已满级
function acLhljBoxVoApi:getBoxUpState()
    local cfg = acLhljBoxVoApi:getCfg()
    local nextboxlvcfg = nil
    if self.vo.boxlv >= cfg.maxboxlv then
        return 4
    else
        nextboxlvcfg = cfg.boxlv[self.vo.boxlv + 1]
    end
    if self.vo.boxup_et > base.serverTime then
        return 3
    elseif self.vo.boxup < nextboxlvcfg.lvup then
        return 1
    elseif self.vo.boxup >= nextboxlvcfg.lvup then
        return 2
    end
end

function acLhljBoxVoApi:getTaskCfg(taskId)
    return self:getCfg().maintask['t'..taskId]
end

--获取任务描述
function acLhljBoxVoApi:getTaskDescById(id)
    local task = self:getTaskCfg(id)
    local desckey = string.format("ac_lhlj_taskdesc_%s", task.type)
    local desc = ""
    if task.type == "ep" then
        desc = getlocal(desckey, {task.p1, getlocal(string.format("ac_lhlj_equip_color%d", task.p2))})
    elseif task.type == "f1" then       --ac_lhlj_p1_name
        desc = getlocal(desckey, {getlocal(string.format("ac_lhlj_%s_name", task.p2)), task.p1})
        if task.p2 and task.p2 == "exp" then
            desc = getlocal(desckey, {getlocal("ac_lhlj_p7_name"), task.p1})
        end
    elseif task.type == "cg" then
        local arr = Split(self:getCfg().levelPve[task.p1].level, ",")
        desc = getlocal(desckey, {string.format("%d-%d", arr[1], arr[2])})
    elseif task.type == "cg2" or task.type == "cg3" then
        desc = getlocal(desckey, {string.format("%d", task.p1)})
    elseif task.type == "sc" then
        desc = getlocal(desckey, {task.p1,getlocal("ac_lhlj_color"..task.p2), getlocal("ac_lhlj_ship_type"..task.p3)})
    else
        desc = getlocal(desckey, {task.p1})
    end
    return desc
end

function acLhljBoxVoApi:getPropList()
	local temp = {}
	local cfg = {u={{gems=1,index=1,extend="lhlj"}},lhlj={{p2=1,index=2}}}
	local rd = FormatItem(cfg,nil,true)
	for key, value in pairs(rd) do
		value.num = self:getResourceNum(value.key)
		table.insert(temp,value)
	end
	return temp
end

function acLhljBoxVoApi:isMainTaskFinished()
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

--主线有没有奖励？
function acLhljBoxVoApi:haveTaskReward()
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

function acLhljBoxVoApi:getEquipAttrTb(attrData)
    local temp = {}
    for k, v in ipairs(attrData) do
        local t = {}
        if type(v) == "table" then
            for kk, vv in pairs(v) do
                t.key = vv[1]
                t.value = vv[2]
                table.insert(temp,t)
            end
        else
            t.key = nil
            t.value = v
            table.insert(temp,k,t)
        end
    end
    return temp
end

function acLhljBoxVoApi:getAttributeSimpleDesc(attrikey)
    return getlocal(string.format("crazytank_simpledesc_%s", attrikey))
end

-- buff配置
function acLhljBoxVoApi:getBuffCfg(bid)
    if self.buffCfg == nil then
		G_requireLua("config/gameconfig/lhljBuffCfg")
		self.buffCfg = lhljBuffCfg
	end
    if bid then
        return self.buffCfg[bid]
    else
        return self.buffCfg
    end
end

-- 配件战力 attList -- 格式化之后的属性数据 {{key="speed", value=1}, {key="life", value=1}}
function acLhljBoxVoApi:getEquipedAccPower(attList)
    local powerNum = 0
    local fightValueCfg = self:getCfg().fightValue

    for k, v in pairs(attList) do
        local rate = 1
        if fightValueCfg[v.key] then
            rate = fightValueCfg[v.key]
        end
        powerNum = powerNum + rate*v.value
    end
    return math.floor(powerNum)
end

-- 当前已经通关的最大关卡id
function acLhljBoxVoApi:getCheckPointPassedLv()
    local vo = self:getVo()
    if vo then
        return math.max(0, vo.adventure[1]-1)
    end
    return 0
end

-- 显示先解锁界面需要判断的通关数
function acLhljBoxVoApi:getShowHelpLv()
    return self:getCfg().levelPveNeed
end

function acLhljBoxVoApi:showHelpSD(layerNum)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxHelpSD"
    local td = acLhljBoxHelpSD:new()
    local params = {layerNum = layerNum, titleStr = "", rankType=rankType, callBack=getRewardCallFunc, width = G_SW, height = G_SH}
    td:init(params)
end
-------------------------------------------- 航母相关 --------------------------------------------
function acLhljBoxVoApi:getAllTroops()
    local vo = self:getVo()
    local gainTroops = {}
    if vo and vo.troops then
        gainTroops = vo.troops
    end
    return gainTroops
end

function acLhljBoxVoApi:getEquipedHMData()
    local vo = self:getVo()
    if vo and vo.used then
        return vo.used["ac"]
    end
end

-- 当前已经获得的某类型的部队 {"a10138", "a10137", ……}
function acLhljBoxVoApi:getOwnTroopsList(troopType, sortFlag)
    local allTroops = self:getAllTroops()
    local list = {}
    for k, v in pairs(allTroops) do
        local tempCfg = self:getTroopsCfgById(k)
        if tempCfg.tType == troopType then
            if troopType == 8 then
                local hmData = self:getEquipedHMData()
                if hmData and hmData[1] and k == hmData[1] then
                else
                    table.insert(list, k)
                end
            else
                table.insert(list, k)
            end
        end
    end
    if sortFlag == nil or sortFlag == true then
        local function sortFunc(a, b)
            local q1 = self:getTroopsCfgById(a).quality
            local q2 = self:getTroopsCfgById(b).quality
            return q1 > q2
        end
        table.sort(list, sortFunc)
    end
    return list
end

-- 航母抽奖配置
function acLhljBoxVoApi:getDrawAcCfg(key)
	if self.drawAcCfg == nil then
		G_requireLua("config/gameconfig/drawAcCfg")
		self.drawAcCfg = drawAcCfg
	end
    if key then
        return self.drawAcCfg[key]
    else
        return self.drawAcCfg
    end
end

-- 抽奖消耗道具
function acLhljBoxVoApi:getHMDrawProp()
    return FormatItem(self:getDrawAcCfg("drawP"))[1]
end

-- 抽奖消耗 ret: 物品, 需求数量, 拥有数量
function acLhljBoxVoApi:getHMDrawConsume(time)
    local drawProp = self:getHMDrawProp()
    local ownPNum = self:getPropNum(drawProp.key) or 0
    local ownGemNum = playerVoApi:getGems()

    local gemOneCost = self:getDrawAcCfg("cost") -- 单次钻石抽奖消耗钻石

    local costCoin -- 消耗的代币
    local costNum -- 消耗数量
    local own

    -- 有免费次数
    local fTime = self:getHMFreeDrawTime()
    if fTime > 0 and fTime >= time then
        do return costCoin end
    end

    if ownPNum >= time then -- 消耗抽奖道具
        own = ownPNum
        costNum = drawProp.num * (time-fTime)

        costCoin = drawProp
        costCoin.num = costNum
    else
        costNum = gemOneCost * (time-fTime)
        own = ownGemNum

        costCoin = FormatItem({u={{gems=costNum, extend="lhlj"}}})[1]
    end
    return costCoin, costNum, own
end

-- 航母抽奖相关数据
function acLhljBoxVoApi:getHMDrawData()
    local vo = self:getVo()
    if vo then
        return vo.aircraft
    end
    return {}
end

-- 上次抽奖日期的零点时间戳
function acLhljBoxVoApi:getHMDrawZeroTS()
    local vo = self:getVo()
    return self:getHMDrawData().lt or 0
end

-- 当前钻石抽奖的次数
function acLhljBoxVoApi:getHMGemDrawTime()
    local vo = self:getVo()
    local num = 0
    local lastDrawTime = acLhljBoxVoApi:getHMDrawZeroTS()
    if G_isToday(lastDrawTime) == false then
        num = 0
    else
        if vo and vo.aircraft then
            num = vo.aircraft.lNum or 0
        end
    end
    return num
end


-- 重置免费抽奖次数
function acLhljBoxVoApi:resetHMFreeDrawTime()
    local vo = self:getVo()
    if vo and vo.aircraft then
        vo.aircraft.fln = 0
        vo.aircraft.lNum = 0
    end
end

-- 航母道具图标
function acLhljBoxVoApi:getTroopsIcon(troopID, callback, isBigBg)
    local picStr = acLhljBoxVoApi:getShipIconPic(troopID)
    local tCfg = self:getTroopsCfgById(troopID)
    local tType = tCfg.tType
    local qPicStr, quality = acLhljBoxVoApi:getEquipQuaityBg(nil, troopID)

    local function touch()
        if callback then
            callback()
        end
    end
    -- 品质框
    local bgPic = "lhlj_item_bkg"..(quality)..".png"
    if isBigBg == true then
        bgPic = "lhlj_item2_bkg"..(quality)..".png"
    end
    local bgSp = LuaCCSprite:createWithSpriteFrameName(bgPic, touch)
    -- 图标
    local shipIcon = G_addSp(bgSp, getCenterPoint(bgSp),picStr,{noTouch=true, childNum=0, anchorCcp=ccp(0.5, 0.5)})
    shipIcon:setScale(G_getW(bgSp)/G_getW(shipIcon))
    -- 航母角标
    if tType == 8 then
        local shipLv = tCfg.lv
        -- local tagBg = G_addSp(bgSp, ccp(G_getW(bgSp)-20, 25),"ac_lhlj_hm_tagBg.png",{noTouch=true, childNum=1, scale=0.8, anchorCcp=ccp(0.5, 0.5)})
        -- G_addSp(tagBg, getCenterPoint(tagBg),"ac_lhlj_hm_t"..shipLv..".png",{noTouch=true, childNum=0, anchorCcp=ccp(0.5, 0.5)})
        G_addSp(bgSp, ccp(G_getW(bgSp)-20, 20),"ac_lhlj_hm_t"..shipLv..".png",{noTouch=true, childNum=1, scale=0.8, anchorCcp=ccp(0.5, 0.5)})
    end
    return bgSp
end

-- 当天剩余的免费抽奖次数
function acLhljBoxVoApi:getHMFreeDrawTime()
    local vo = self:getVo()
    local maxFree = self:getDrawAcCfg("dailyFree")
    local useFreeTime = 0
    local lastDrawTime = acLhljBoxVoApi:getHMDrawZeroTS()
    if G_isToday(lastDrawTime) == false then
        useFreeTime = 0
    else
        if vo then
            useFreeTime = vo.aircraft.fln or 0
        end
    end

    return maxFree - useFreeTime
end

-- 航母技能图标信息
function acLhljBoxVoApi:getHMBuffInfo(buffId)
    local bCfg = self:getBuffCfg(buffId)
    local pic = bCfg.icon
    local name = getlocal("acLhlj_hm_bName_"..buffId)

    local descParam = bCfg.attrValue
    local pTb = {}
    for k, v in pairs(descParam) do
        table.insert(pTb, (v*100).."%%")
    end
    local desc = getlocal("acLhlj_hm_bDesc_"..buffId, pTb)
    return pic, name, desc
end

-- 航母上阵&&抽奖弹板
function acLhljBoxVoApi:showHMPanel(layerNum, equipCallBack)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxHMSD"
    local td = acLhljBoxHMSD:new(equipCallBack)
    local initData = {
        layerNum = layerNum,
        width = G_SW,
        height = G_SH,
        titleStr = "",
        noTouch = true,
        dataTb = {

        }
    }
    td:init(initData)
end

-- 飞机详情
function acLhljBoxVoApi:showplanePanel(layerNum)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljPlaneSD"
    local td = acLhljPlaneSD:new()
    local initData = {
        layerNum = layerNum + 1,
        width = G_SW,
        height = G_SH,
        titleStr = "",
        noTouch = true,
        needRefresh = true,
        dataTb = {

        }
    }
    td:init(initData)
end

-- 船信息弹板
function acLhljBoxVoApi:showTroopInfoSD(layerNum, otherParams)
	require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxHMDetailSD"
	local td = acLhljBoxHMDetailSD:new()
	local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, noTouch=true, otherParams=otherParams}
	td:init(params)
end

-- 航母总属性弹板（带上各种配件的）
function acLhljBoxVoApi:showHMAttInfoSD(layerNum)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxHMAttSD"
	local td = acLhljBoxHMAttSD:new()
	local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH}
	td:init(params)
end

function acLhljBoxVoApi:powerFormat(number)
    -- 将整数转换为字符串
    local num_str = tostring(number)
    
    -- 判断数字的长度
    local length = #num_str
    
    -- 初始化一个空字符串来存放结果
    local result = ""
    
    -- 从后往前遍历字符串，每三位插入一个逗号
    for i = 1, length do
        if i > 1 and (length - i + 1) % 3 == 0 then
            result = "h" .. result  -- 插入逗号
        end
        result = string.sub(num_str, -i, -i) .. result
    end
    
    return result
end


function acLhljBoxVoApi:getPropsCfg(key)
    local cfg = self:getCfg().props
    if cfg and cfg[key] then
        return cfg[key]
    else 
        return nil
    end
end

function acLhljBoxVoApi:getFleetInfo()
    local fleetinfo = {}
    local used = self.vo.used 
    for i = 1,6 do
        fleetinfo[i] = {}
        if used and used["s" .. i] then
            local data = used["s" .. i]
            fleetinfo[i][1] = tostring(string.match(data[1], "%d+"))
            fleetinfo[i][2] = data[3]
        end
    end
    fleetinfo[7] = {}
    if used and used["ac"] then
        fleetinfo[7][1] = used["ac"][1]
        fleetinfo[7][2] = 1
    end
    return fleetinfo
end

function acLhljBoxVoApi:getChallengeData()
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
-------------------------------------------- 军事演习 --------------------------------------------
-- 竞技场数据
function acLhljBoxVoApi:formatArenaData(data)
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
end

-- 竞技场挑战道具
function acLhljBoxVoApi:getPvpCostProp()
    return FormatItem(self:getCfg().dfpvpcost)[1]
end

function acLhljBoxVoApi:getArenaRankList()
    return self.arenaRankList or {}
end

-- 机器人配置
function acLhljBoxVoApi:getPvpAIPlayerInfo(aiId)
    local pvprobot = self:getCfg().pvprobot[aiId]
    local name = getlocal(string.format("crazytank_pvprt%d", aiId))
    return name ,pvprobot.jf, pvprobot.zl
end

--当前匹配到的攻击玩家列表
function acLhljBoxVoApi:getArenaAttackList()
    return self.arenaAttackList or {}
end

--已攻打过的玩家日志
function acLhljBoxVoApi:getArenaBeAttackedLog()
    return self.arenaBeAttackedLog or {}
end

function acLhljBoxVoApi:getMyRankInfo()
    return self.advanceArenaRank or 0, self.advanceArenaWeekRank or 0, self.advanceArenaDayRank or 0
end

function acLhljBoxVoApi:getSaveData()
    local str = CCUserDefault:sharedUserDefault():getStringForKey(string.format("lhljBox@data@%s", tostring(playerVoApi:getUid())))
    if str ~= "" then
        self.savedata = G_Json.decode(str)
    end

    return self.savedata
end

function acLhljBoxVoApi:setSaveData(data)
    local str = G_Json.encode(data)
    CCUserDefault:sharedUserDefault():setStringForKey(string.format("lhljBox@data@%s", tostring(playerVoApi:getUid())), str)
    CCUserDefault:sharedUserDefault():flush()
end

function acLhljBoxVoApi:setMyRankInfo(rankType, va)
    if rankType == 1 then
        self.advanceArenaDayRank = va
    elseif rankType == 2 then
        self.advanceArenaWeekRank = va
    end
end

function acLhljBoxVoApi:getMyPoint()
    return self.advanceArenaPoint or 0
end

--周奖励可领取时间戳
function acLhljBoxVoApi:getArenaWeekrewardAvailableTime()
    local weeTs = G_getWeeTs(base.serverTime)
    local r_et = weeTs + 22 * 3600
    local weekday = G_getFormatWeekDay(base.serverTime)
    if weekday <= 6 then
        return r_et + (6 - weekday) * 86400
    else
        return r_et + 7 * 86400
    end
end

function acLhljBoxVoApi:getPvpScorePic()
    return "ac_lhljPVP_score.png"
end

--日奖励可领取时间戳
function acLhljBoxVoApi:getArenaDailyrewardAvailableTime()
    local weeTs = G_getWeeTs(base.serverTime)
    local r_et = weeTs + 22 * 3600
    if base.serverTime < r_et then
        return r_et
    end
    return r_et + 86400
end

function acLhljBoxVoApi:showPlayerDetail(player, layerNum)
    local taruid = tonumber(player.uid)
    if taruid > 1000000 then
        local function getuserinfo()
            self:kuafuSockRequest({taruid}, function (data)
                if data.user and data.user[1] and data.user[1].lhljBox then
                    local pdata = {}
                    pdata.lhljBox = data.user[1].lhljBox
                    pdata.lhljBox.player = player
                    if data.user.attr then --跨服存储的玩家属性详情
                        pdata.lhljBox.attributesDetail = data.user.attr
                    end
                    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxArenaPlayerDetailSD"
                    local td = acLhljBoxArenaPlayerDetailSD:new()
                    local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, pdata = pdata}
                    td:init(params)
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
    else
        G_showTipsDialog(getlocal("crazytank_playerinfonull"))
    end
end

--跨服请求玩家数据
function acLhljBoxVoApi:kuafuSockRequest(targetuid, callback)
    local vo = self:getVo()
    local st = vo.st
    socketHelper2:lhljkarenaGetUserinfo(self.roomid, targetuid, st, function (fn, data)
        local ret, sData = base:checkServerData2(data)
        if ret then
            if callback and type(callback) == "function" then
                callback(sData.data)
            end
        end

    end)
end

--跨服连接
function acLhljBoxVoApi:connectKuafuSocket(onConnectedCallback)
    require "luascript/script/netapi/socketHelper2"
    socketHelper2:socketConnect(self.kfhost, self.kfport, function (...)

        self.kfSocketConnected = true

        if onConnectedCallback and type(onConnectedCallback) == "function" then
            onConnectedCallback()
        end

    end)
end

--断开跨服连接
function acLhljBoxVoApi:disconnectKuafuSocket()
    require "luascript/script/netapi/socketHelper2"
    socketHelper2:disConnect()
    socketHelper2:dispose()
    self.kfSocketConnected = false
end

-- 竞技场排行弹板
function acLhljBoxVoApi:showPvpRankSD(layerNum)
    local function showSD()
        require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxArenaRankSD"
        local td = acLhljBoxArenaRankSD:new()
        local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH}
        td:init(params)
    end

    self:sockRequest("karena.get", {page=1}, showSD)
end

-- 竞技场排行奖励弹板
function acLhljBoxVoApi:showRankRewardSD(rankType, layerNum)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxArenaRankRewardSD"
    local td = acLhljBoxArenaRankRewardSD:new()
    local params = {layerNum = layerNum, titleStr = "", rankType=rankType, width = G_SW, height = G_SH, needRefresh=true}
    td:init(params)
end

-- 竞技场排行奖励领取弹板
function acLhljBoxVoApi:showRankRewardGetSD(rankType, layerNum, getRewardCallFunc)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxArenaRankRewardGetSD"
    local td = acLhljBoxArenaRankRewardGetSD:new()
    local params = {layerNum = layerNum, titleStr = "", rankType=rankType, callBack=getRewardCallFunc, width = G_SW, height = G_SH}
    td:init(params)
end

-- 竞技场挑战记录
function acLhljBoxVoApi:showArenaLogSD(layerNum, callback)
    require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxArenaLogSD"
    local td = acLhljBoxArenaLogSD:new()
    local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, callBack=callback}
    td:init(params)
end

-- 竞技场挑战列表
function acLhljBoxVoApi:showPvpBattleListSD(layerNum)
    local function showSD()
        require "luascript/script/game/scene/gamedialog/acLhljBox/acLhljBoxArenaAttackListSD"
        local td = acLhljBoxArenaAttackListSD:new()
        local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, needRefresh = true}
        td:init(params)
    end

    self:sockRequest("karena.getlist", {}, showSD)
end
---------------------------------------------------------------------------------------
-- 获取飞机信息
function acLhljBoxVoApi:getPlaneInfoTbByIdx()
	local quality,lv = self:getAirshipAdvanceLevelInfo()
    return {
        lv = lv,
        quality = quality,
        isJinJie = self:getAirshipUpgradeStatus()==2, --是否需要进阶
    }
end

-- 获取飞机特有属性
function acLhljBoxVoApi:getPlaneExtraStr(planeIdx)
    local planeInfo = self:getPlaneInfoTbByIdx()
    local planeCfg = lhljBoxCfg.wingtype[planeIdx]
    local sx=planeCfg.extra
    local curValue=planeCfg.stagesx[planeInfo.quality]
    local str = getlocal(string.format("crazytank_property_%s", sx)).."+ "..crazytankVoApi:formatAttributeValue(sx, curValue)
    return str
end

-- 获取飞机属性，用于展示当前和下一级
function acLhljBoxVoApi:getPlaneSxTbByIdx(planeIdx)
	local cfg = self:getCfg()
    local planeInfo = self:getPlaneInfoTbByIdx()
    local planeCfg = lhljBoxCfg.wingtype[planeIdx]
    local tb = {}
    local index = 1
    tb[1] = {sx="fight", curValue=0, nextValue=0, index=-20000, isUp=true}
    tb[2] = {sx=planeCfg.extra, curValue=planeCfg.stagesx[planeInfo.quality], nextValue=planeCfg.stagesx[planeInfo.quality+1], isUp=planeInfo.isJinJie, index=planeInfo.isJinJie and index-100 or index, isQuality=true, extra=planeCfg.extra}

    for k,v in pairs(lhljBoxCfg.winglvsx) do
        for i=1,7 do
            index = index + 1
            local obj = {sx=k}
            obj.curValue = math.floor(planeInfo.lv/v.circle)*v.lvsx
            if (planeInfo.lv%v.circle)+1>i then
                obj.curValue = obj.curValue+v.lvsx
            end
            obj.extra=k
            obj.nextValue = obj.curValue + v.lvsx
            obj.isUp = (planeInfo.lv%v.circle)+1==i and planeInfo.isJinJie==false
            obj.pos = i
            obj.index = obj.isUp and index-100 or index
            table.insert(tb, obj)
        end
    end

    table.sort(tb, function(a,b)
        return a.index<b.index
    end)

    local fightNum_cur_lv = 0
    local fightNum_cur_qu = 0
    local fightNum_next = 0

    -- 等级对应的战斗力
    for k,v in pairs(cfg.winglvsx) do
    	fightNum_cur_lv = fightNum_cur_lv + v.lvsx * cfg.fightValue[k] * planeInfo.lv
    end
    -- 品阶对应的战斗力
    local qCfg = cfg.wingtype[planeIdx]
    fightNum_cur_qu = qCfg.stagesx[planeInfo.quality] * cfg.fightValue[qCfg.extra] * qCfg.fightRate
    
    
    if planeInfo.isJinJie then
	    -- 品阶对应的战斗力
	    local nextNum = qCfg.stagesx[planeInfo.quality+1] * cfg.fightValue[qCfg.extra] * qCfg.fightRate
	    fightNum_next = nextNum + fightNum_cur_lv
	else
		-- 等级对应的战斗力
		local nextNum = 0
	    for k,v in pairs(cfg.winglvsx) do
	    	nextNum = nextNum + v.lvsx * cfg.fightValue[k] * (planeInfo.lv+1)
	    end
	    fightNum_next = nextNum + fightNum_cur_qu
	end

    tb[1].curValue = math.floor(fightNum_cur_lv+fightNum_cur_qu)
    tb[1].nextValue = math.floor(fightNum_next)
    return tb
end

-- 获取飞机名字
function acLhljBoxVoApi:getPlaneNameAndColor(planeIdx)
    local planeInfo = self:getPlaneInfoTbByIdx()
    local s1 = getlocal("fighter_name_"..planeIdx)
    -- local s2 = getlocal(string.format("crazytank_equip_color%d", planeInfo.quality))
    -- local name = getlocal("crazytank_equip_name", {s2, s1})
    -- local color = self.ecolor[planeInfo.quality]
    -- return name, color
    return s1, self.ecolor[3]
end

function acLhljBoxVoApi:getAirshipLevel(totalExp)
    local wingexp = self:getCfg().wingexp
    local level, nextlevel_curExp, nextlevel_needExp = 0, 0, 0
    for k, v in pairs(wingexp) do
        if totalExp >= v.exp then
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

function acLhljBoxVoApi:getAirshipAdvanceLevelInfo()
    local vo, cfg = self:getVo(), self:getCfg()

    local subLv, needLv = 0, 0
    local advanceLv, maxAdvanceLv = vo.wing[1] or 1, #cfg.wingsj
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

    return math.max(advanceLv,1), level, subLv, needLv, maxAdvanceLv
end

function acLhljBoxVoApi:getPropIsEnough(id, needNum)
	return true
end

--0：已达最大阶位，1：可升级，2：可进阶
function acLhljBoxVoApi:getAirshipUpgradeStatus()
    local vo, cfg = self:getVo(), self:getCfg()
    local advanceLv, exp = vo.wing[1] or 1, vo.wing[2] or 0
    local maxexp = cfg.wingsj[advanceLv + 1].exp

    if exp >= maxexp then
        if cfg.wingsj[advanceLv + 1].cost==nil then
            return 0
        else
            return 2
        end
    else
        return 1
    end
end

function acLhljBoxVoApi:getUnlockAirshipList()
    local vo = self:getVo()
    if vo.wing and vo.wing[5] then
        return vo.wing[5]
    end
    return {}
end

function acLhljBoxVoApi:isAirshipUnlock(planeIdx)
    if planeIdx == 1 then
        return true
    end
    local airshipList = self:getUnlockAirshipList()
    if table.contains(airshipList, planeIdx) then
        return true
    end
    return false
end

--飞艇id
function acLhljBoxVoApi:getEquipAirshipId()
    local vo = self:getVo()
    if vo.wing then
        return vo.wing[4] or 1
    end
    return 1
end

function acLhljBoxVoApi:getPlaneImgById(planeIdx)
	return "ac_lhlj_plane_img"..planeIdx..".png"
end

function acLhljBoxVoApi:getPlaneIconById(planeIdx)
	return "ac_lhlj_plane_icon"..planeIdx..".png"
end

function acLhljBoxVoApi:getPlaneUiById(planeIdx)
	return "ac_lhlj_plane_ui"..planeIdx..".png"
end


--副本列表
function acLhljBoxVoApi:getFuBenList()
    local cfg = self:getCfg()
    local fubenList = {}
    local curFubenId, saodNum, saodTs = acLhljBoxVoApi:getChallengeData()
    for k, v in pairs(cfg.bossPve) do
        table.insert(fubenList, k)
    end
    table.sort(fubenList, function (a, b)
        local w1 = (a < (curFubenId - 1)) and (100 + a) or a
        local w2 = (b < (curFubenId - 1)) and (100 + b) or b
        if w1 < w2 then
            return true
        end
        return false
    end)
    return fubenList
end

function acLhljBoxVoApi:getRoleGrowUpData()
    local cfg = self:getCfg()
    local rolefdlist = G_clone(cfg.rolefdlist)
    local vo = self:getVo()

    local level = vo.level or 1 --宝箱等级
    local active = vo.active or {}
    local lr = active.lr or {}
    local free = lr[1] or {}
    local flag = vo.active.giftCharge and vo.active.giftCharge[2] --是否解锁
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
    if flag and flag == 1 then
        ret.unlock = true --是否解锁
    else
        ret.unlock = false --是否解锁
    end
    return ret
end

function acLhljBoxVoApi:getPowerUpJump(type,layerNum)
    if type == 3 then
        acLhljBoxVoApi:showHMPanel(layerNum+1)
    elseif type == 1 then
        if not self:checkFuncOpen(2) then
            do return end
        end
        acLhljBoxVoApi:showplanePanel(layerNum+1)
    end
end

function acLhljBoxVoApi:getPowerUpCfg()
    local temp = {}
    local battledefeat = self:getCfg().battledefeat
    for k, v in pairs(battledefeat) do
        if self:isFuncOpen(v) then
            local t = {icon = "ac_lhlj_zlts_"..k..".png", key = v,name = getlocal("ac_lhlj_zlts_title"..k)}
            table.insert(temp, t)
        end
    end
    return temp
end

function acLhljBoxVoApi:canDraw_czlb()
    if true then        --报错暂时处理
        return false
    end
    local list = acLhljBoxVoApi:getRoleGrowUpData().rolefdlist
    for k,v in pairs(list) do
        if v.state==1 then
            return true
        end
    end
    return false
end

function acLhljBoxVoApi:checkTaskState(type, taskType) --返回任务状态和任务进度 0未完成 1可领取 2已领取
    local curPro, needNum,pro  = 0,0,0--当前进度 需要进度 最大完成次数 当前完成次数
    local limit = 9999
    local activeVo = self:getActiveVo()
    local activeCfg = self:getActivityCfg()
    if type == 1 then
        if activeVo.task1Re[taskType] then
            curPro = activeVo.task1Re[taskType][1] 
            pro = activeVo.task1Re[taskType][2]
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

function acLhljBoxVoApi:getCurDay()
	local vo=self:getVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end


--关闭系统所有已打开的面板
function acLhljBoxVoApi:closeAllShowedDialog()
    for k, v in pairs(self.allShowedDialogTb) do
        if v and v.closeNew and type(v.closeNew) == "function" then
            v:closeNew()
        elseif v and v.close and type(v.close) == "function" then
            v:close()
        end
    end
end

function acLhljBoxVoApi:addShowedDialog(dialog)
    table.insert(self.allShowedDialogTb, dialog)
    self.allShowedDialogCount = self.allShowedDialogCount + 1
end

function acLhljBoxVoApi:removeShowedDialog(dialog)
    for k, v in pairs(self.allShowedDialogTb) do
        if v == dialog then
            table.remove(self.allShowedDialogTb, k)
            self.allShowedDialogCount = self.allShowedDialogCount - 1
            break
        end
    end
end

function acLhljBoxVoApi:getShowedDialogCount()
    return self.allShowedDialogCount
end

function acLhljBoxVoApi:checkFuncOpen(fid)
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
            G_showTipsDialog(getlocal("ac_lhlj_unlock_tips"))
        end
    end

    return flag
end

function acLhljBoxVoApi:taskGoto(taskType, layerNum)
    self:closeAllShowedDialog()
    if taskType == "dl" or taskType == "ac_bx" or taskType == "xf" or taskType == "ac_xh2" then
        self:closeAllShowedDialog()
        return
    elseif taskType == "ac_p1" then
        if not self:checkFuncOpen(9) then
            do return end
        end
        self:closeAllShowedDialog()
        acLhljBoxVoApi:showPvpRankSD(layerNum)
    elseif taskType == "ac_c1" then
        if not self:checkFuncOpen(2) then
            do return end
        end
        acLhljBoxVoApi:showplanePanel(layerNum)
    elseif taskType == "ac_gq" then
        if not self:checkFuncOpen(3) then
            do return end
        end
        acLhljBoxVoApi:showChapterSD(layerNum)
    end
end

function acLhljBoxVoApi:getAcIconSp()
    return CCSprite:createWithSpriteFrameName("ac_lhlj_icon.png")
end
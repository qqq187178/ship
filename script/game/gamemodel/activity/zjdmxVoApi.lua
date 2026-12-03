G_requireLua("game/scene/gamedialog/survivorIo/sioFightVoApi")
require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxSoundMag"
zjdmxVoApi = {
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
    arenaRankList = {},
    arenaAttackList = {},
}

function zjdmxVoApi:clearAll()
    self:clear()
	self:clearArenaData()
    local vo = self:getVo()
    if vo.clear then
		vo:clear()
	end
end

function zjdmxVoApi:clearArenaData()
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

function zjdmxVoApi:clear()
	if self == nil then
		do return end
	end
    self.isAuto = false
    self.allShowedDialogCount = 0
end

function zjdmxVoApi:getVo()
    return activityVoApi:getActivityVo("zjdmx")
end

function zjdmxVoApi:updateActiveData(data)
    local vo = self:getVo()
    vo:refresh(data)
end

-- 是不是领奖期
function zjdmxVoApi:checkIsRewardTime(showTips)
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

function zjdmxVoApi:isCanEnter(isShowTips)
	local openLv = self:getOpenLv()
	if playerVoApi:getPlayerLevel() < openLv then
		if isShowTips then
			G_showTipsDialog(getlocal("elite_challenge_unlock_level", {openLv}))
		end
		return false
	end
	return true
end

function zjdmxVoApi:getOpenLv()
	local cfg = self:getCfg()
	return cfg.levelLimit
end

--获取配置
function zjdmxVoApi:getCfg()
	if self.zjdmxCfg == nil then
		G_requireLua("config/gameconfig/zjdmxCfg")
		self.zjdmxCfg = zjdmxCfg
	end
	return self.zjdmxCfg
end


--获取
function zjdmxVoApi:getGrowCfg()
	if self.playerGrowCfg == nil then
		G_requireLua("config/gameconfig/playerGrowCfg")
		self.playerGrowCfg = playerGrowCfg
	end
	return self.playerGrowCfg
end

function zjdmxVoApi:getCurTask()
    local vo = self:getVo()
    if vo and vo.task[1] then
        return vo.task
    end
end

--功能解锁判断，根据任务完成情况解锁
function zjdmxVoApi:isFuncOpen(id, ctvo)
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

function zjdmxVoApi:isUnlockFight()
    local taskId
    local vo = self:getVo()
    if vo.task and type(vo.task) == "table" then
        taskId = (vo.task[1] or 1)
        local taskCfg = self:getTaskCfg(taskId)
        if taskCfg then
            taskId = taskCfg.id - 1
        else
            taskId = taskId - 1
        end
    end

    local funcopen = self:getCfg().funcopen
    local fid = "func1"
    return taskId == funcopen[fid].task, taskId >= funcopen[fid].task
end

function zjdmxVoApi:sockRequest(cmd, args, callback, waiting, errorCallback)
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

    socketHelper:sendReq(string.format("zjdmx.%s", cmd), args, function (fn, data)

        local ret, sData = base:checkServerData(data)

        if ret then
            -- if sData.data.zjdmx then
            --     self:updateData(sData.data.zjdmx)
            --     if sData.data.zjdmx.active then
            --         self:updateActiveData(sData.data)
            --     end
            -- end
            zjdmxVoApi:updateData(sData.data.zjdmx)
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
                eventDispatcher:dispatchEvent("zjdmx.message", {type = "box.upgrade"})
            end

            if self:isTaskChanged() then
                eventDispatcher:dispatchEvent("zjdmx.message", {type = "task.changed"})
            end
        else
            if errorCallback and type(errorCallback) == "function" then
                errorCallback()
            end
        end
    end, isNetWaiting)
end

function zjdmxVoApi:isTaskChanged()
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

function zjdmxVoApi:isHasLastLotteryEquip()
    local vo = self:getVo()
    if vo.lastlottery and next(vo.lastlottery) then
        return true
    end
    return false
end

function zjdmxVoApi:equipCompare(e1, e2)
    local up_num = 0
    local up = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0}
    local ishasUp = nil--不能有小于的 最少要有一个大于的
    if (not e2) or (not next(e2)) then
        up_num = 18
        up = {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}
    else
        for k = 1, 3 do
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
        -- 第4位弃用了，第一位改成随机的了，只有2，3位才是必有得，需要特殊处理下
        local startIdx = 4
        if e1[4][1]==0 and e2[4][1]==0 then
            up[1] = up[2]
            up[2] = up[3]
            startIdx = 3
        end
        local tb1 = e1[4][5]
        local tb2 = e2[4][5]
        for k2,v2 in pairs(tb1) do
            local isFind = false
            for k3,v3 in pairs(tb2) do
                if v2[1]==v3[1] then
                    isFind=true
                    if v2[2]>v3[2] then
                        up_num = up_num + 1
                        up[startIdx] = 1
                        if ishasUp == nil then
                            ishasUp = true
                        end
                    elseif v2[2]<v3[2] then
                        up[startIdx] = -1
                        ishasUp = false
                    end
                end
            end
            if isFind==false then
                up[startIdx] = 1
            end
            startIdx = startIdx + 1
        end
    end
    return ishasUp and true or false, up
    -- return (up_num >= 4) and true or false, up
end

function zjdmxVoApi:formatAttributeValue(ek, ev)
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

function zjdmxVoApi:getEquipNameAndColor(eId, eQuality)
    local skillId = self:getCfg().eqlsit2[eId].sid
    local s1 = getlocal(string.format("zjdmx_ep%s_name", self:getEquipIndexById(eId)))
    if skillId then
        s1 = getlocal("zjdmx_skill_name_"..string.sub(skillId, 1, 2))
    end
    local s2 = getlocal(string.format("ac_lhlj_equip_color%d", eQuality))
    local name = getlocal("crazytank_equip_name", {s2, s1})
    local color = self.ecolor[eQuality]
    return name, color
end

function zjdmxVoApi:getEquipIndexById(eId)
    local etype = string.sub(eId, 1, 1)
    return string.format("e%d", tonumber(self.eindex[etype]))
end

function zjdmxVoApi:updateData(data)
    local vo = self:getVo()
    vo:updateData(data)
    activityVoApi:updateShowState(vo)
end

function zjdmxVoApi:getEquipPic(eId)
    return string.format("zjdmx_equip_%s.png", self:getCfg().eqlsit2[eId].icon)
end

-- 带兵量
function zjdmxVoApi:getTroopsNum()
    local growCfg = self:getGrowCfg()
    local tNum = 0
    local vo = self:getVo()
    if vo.level then
        tNum = growCfg.troopNums[vo.level]
    end
    return tNum
end

--主入口界面
function zjdmxVoApi:main(layerNum)
	if self:isCanEnter(true) == true then
		zjdmxVoApi:sockRequest("get",{},function(data)
            local vo = self:getVo()
            require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxMainDialog"
			local td = zjdmxMainDialog:new(layerNum)
		    local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil,"", true, layerNum)
		    sceneGame:addChild(dialog, layerNum)
		end)
	end
end

function zjdmxVoApi:showDialog(layerNum)
    self:main(layerNum)
end

--道具列表
function zjdmxVoApi:showPropListNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxPropNode"
	local td = zjdmxPropNode:new(layerNum)
	local dialog = td:init(layerNum,parent)
	return dialog
end

--军港
-- function zjdmxVoApi:showNavalPortNode(layerNum,parent)
-- 	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxNavalPortNode"
-- 	local td = zjdmxNavalPortNode:new(layerNum)
-- 	local dialog = td:init(layerNum,parent)
-- 	return dialog
-- end

--切换装备界面
function zjdmxVoApi:showChangeEquipNode(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxChangeEquipNode"
	local td = zjdmxChangeEquipNode:new()
	local dialog = td:init(layerNum,parent)
	return dialog
end

--宝箱升级
function zjdmxVoApi:showBoxUpSD(layerNum,parent,closeCallBack)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxUpSD"
	local td = zjdmxUpSD:new(closeCallBack)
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

--关卡详情小界面
function zjdmxVoApi:showChapterSD(layerNum,params)
	local function openChapterSD()
        require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxChapterSD"
        local td = zjdmxChapterSD:new()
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

    local cacheStr=G_getCache("sioFightCache")
    if cacheStr and cacheStr~="" then
        local cacheTb = G_Json.decode(cacheStr)
        zjdmxVoApi:showSureSD(layerNum, getlocal("zjdmx_fight_goon"), function()
            logTb=G_Json.decode(cacheStr)
            G_closeAllCommonDialog()
            require "luascript/script/game/scene/gamedialog/survivorIo/sioVoApi"
            sioVoApi:startGame(layerNum, cacheTb.chapterId, cacheTb)
        end, function()
            G_setCache("sioFightCache", "")
            openChapterSD()
        end)
    else
        openChapterSD()
    end
end

--Boss详情小界面
function zjdmxVoApi:showBossSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/lhljBoxBossSD"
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
function zjdmxVoApi:showTaskSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/lhljBoxTaskSD"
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
function zjdmxVoApi:showBoxSpeedSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxSpeedSD"
	local td = zjdmxSpeedSD:new()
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
function zjdmxVoApi:showBoxAutoSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxAuto"
	local td = zjdmxAuto:new()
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

--获得装备info品质底图
function zjdmxVoApi:getEquipInfoBg(quality)
	return "ac_lhlj_info_bg" ..quality .. ".png"
end

--获得配件品质底图
function zjdmxVoApi:getPjQuaityBg(quality)
	local quality = quality or 2
	return "zjdmx_ship_bg" .. quality .. ".png"
end

function zjdmxVoApi:getPower()
    local vo = self:getVo()
    if vo.fc then
        return vo.fc
    end
    return 0
end

function zjdmxVoApi:getTaskPro(type) --获取任务奖励进度条进度 1每日2每周 返回进度 进度数值 上限数值
    local vo = self:getVo()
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

function zjdmxVoApi:checkTaskProReState(type, idx) --返回任务进度奖励领取状态 0未完成 1可领取 2已领取
    local curPro, needNum
    local vo = self:getVo()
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
function zjdmxVoApi:getLotteryPicAndQuaity(index,equip)
    local vo = self:getVo()
	local epic,quality = "",1
    local equipData = equip or vo.lastlottery[index]
	-- if equipData and equipData.isShip then
 --        local cfg = self:getTroopsCfgById(equipData.troopID)
 --        epic = self:getShipPic(equipData.troopID)
 --        quality = cfg.quality
 --    else
        epic = self:getEquipPic(equipData[1])
        quality = equipData[3] or 1
    -- end
	return epic,quality
end

function zjdmxVoApi:canReward()
	return false
end

function zjdmxVoApi:isAutoLottery()
    return self.isAuto
end

function zjdmxVoApi:setAutoLotteryStatus(flag)
    self.isAuto = flag
end

function zjdmxVoApi:getResourceNum(rid)
    if rid == "gems" then
        return playerVoApi:getGems()
    end
    local vo = self:getVo()
    if vo and vo.props and vo.props[rid] then
        return vo.props[rid]
    end
    return 0
end

function zjdmxVoApi:consumeRes(rid, num)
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


function zjdmxVoApi:getAccessoryAttr(info,noPower)
    local eId = info[1]
    local data = info[4]
    local power = info[5]
    if noPower==true then
        power = nil
    end
	local temp = {}
    local eak = self:getCfg().sort
	for k,v in ipairs(data) do
        if v and type(v) == "table" then
            for kk, vv in pairs(v) do
                local t = {}
                t.key = vv[1]
                t.value = vv[2]
                if vv[2] > 0 then
                    -- t.isFj = true
                    local keySortIdx = 1
                    for k9,v9 in pairs(eak) do
                        if v9==t.key then
                            t.sortIdx = k9
                            table.insert(temp, t)
                        end
                    end
                end
            end
        elseif v and v > 0 and k~=4 then --第4位是防守，没有用，后端用0占位了，前端不用
            table.insert(temp,k,{key = eak[k],value = v, sortIdx=k})
        end
	end
    if not power or type(power) ~= "number" then
        power = 0
    end
    table.insert(temp,1,{key = "fight",value = power, sortIdx=0})
    local function sortFun(a,b)
        if  a and b and tonumber(a.sortIdx)<tonumber(b.sortIdx) then
            return true
        end
    end
    table.sort(temp, sortFun)
	return temp
end

function zjdmxVoApi:getTreasureBoxAutoLotterySettings()
    local vo = self:getVo()
    local key = string.format("zjdmx@autolottery@%s", tostring(playerVoApi:getUid()))
    key = key .. "@" .. vo.et
    local str = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if str ~= "" then
        self.auto = G_Json.decode(str)
    end
    return self.auto
end

function zjdmxVoApi:getPropNum(key)
    local ownNum = 0
    local vo = self:getVo()
    if vo and vo.props and vo.props[key] then
        ownNum = vo.props[key]
    end
    return ownNum
end

function zjdmxVoApi:setTreasureBoxAutoLotterySettings(settings)
    local vo = self:getVo()
    local str = G_Json.encode(settings)
    local key = string.format("zjdmx@autolottery@%s", tostring(playerVoApi:getUid()))
    key = key .. "@" ..vo.et
    CCUserDefault:sharedUserDefault():setStringForKey(key, str)
    CCUserDefault:sharedUserDefault():flush()
end

--挑战券上限
function zjdmxVoApi:getpkpropMax()
    local pvpmumax = self:getCfg().newpvpmumax
    return pvpmumax --+ (self.attributes["mu"] or 0)
end

--获得切换装备品质底图
function zjdmxVoApi:getEquipInfoQuaityBg(quality)
    return "ac_lhlj_change_bg" ..quality .. ".png"
end

function zjdmxVoApi:isAutoFinished()
    local vo = self:getVo()
    local equip = vo.lastlottery[1] or {}
    if equip.isShip then    --如果是战舰
        return false
    end

    local bn = self.auto.bn or 1

    if vo["p1"] <= bn then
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

function zjdmxVoApi:getEquipQuality(eId)
    return self:getCfg().eqlsit2[eId].q
end

--1 够买升级进度 2升级 3 加速 4已满级
function zjdmxVoApi:getBoxUpState()
    local vo = self:getVo()
    local cfg = zjdmxVoApi:getCfg()
    local nextboxlvcfg = nil
    if vo.boxlv >= cfg.maxboxlv then
        return 4
    else
        nextboxlvcfg = cfg.boxlv[vo.boxlv + 1]
    end
    if vo.boxup_et > base.serverTime then
        return 3
    elseif vo.boxup < nextboxlvcfg.lvup then
        return 1
    elseif vo.boxup >= nextboxlvcfg.lvup then
        return 2
    end
end

function zjdmxVoApi:getTaskCfg(taskId)
    return self:getCfg().maintask['t'..taskId]
end

--获取任务描述
function zjdmxVoApi:getTaskDescById(id)
    local task = self:getTaskCfg(id)
    local desckey = string.format("ac_zjdmx_taskdesc_%s", task.type)
    local desc = ""
    if task.type == "ep" then
        desc = getlocal(desckey, {task.p1, getlocal(string.format("ac_lhlj_equip_color%d", task.p2))})
    elseif task.type == "f1" then       --ac_lhlj_p1_name
        desc = getlocal(desckey, {getlocal(string.format("ac_lhlj_%s_name", task.p2)), task.p1})
        if task.p2 and task.p2 == "exp" then
            desc = getlocal(desckey, {getlocal("ac_lhlj_p7_name"), task.p1})
        end
    elseif task.type == "cg" then
        desc = getlocal(desckey, {self:getCfg().levelPve[task.p1].level})
    elseif task.type == "cg2" or task.type == "cg3" then
        desc = getlocal(desckey, {string.format("%d", task.p1)})
    elseif task.type == "sc" then
        desc = getlocal(desckey, {task.p1,getlocal("ac_lhlj_color"..task.p2), getlocal("ac_lhlj_ship_type"..task.p3)})
    else
        desc = getlocal(desckey, {task.p1})
    end
    return desc
end

function zjdmxVoApi:getPropList()
	local temp = {}
	local cfg = {u={{gems=1,index=1}},zjdmx={{p2=1,index=2}}}
	local rd = FormatItem(cfg,nil,true)
	for key, value in pairs(rd) do
		value.num = self:getResourceNum(value.key)
		table.insert(temp,value)
	end
	return temp
end

function zjdmxVoApi:isMainTaskFinished()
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
function zjdmxVoApi:haveTaskReward()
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

function zjdmxVoApi:getEquipAttrTb(attrData)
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

function zjdmxVoApi:getAttributeSimpleDesc(attrikey)
    return getlocal(string.format("crazytank_simpledesc_%s", attrikey))
end

-- buff配置
function zjdmxVoApi:getBuffCfg(bid)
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
function zjdmxVoApi:getEquipedAccPower(attList)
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
function zjdmxVoApi:getCheckPointPassedLv()
    local vo = self:getVo()
    if vo then
        return math.max(0, vo.adventure[1]+1)
    end
    return 0
end

-- 显示先解锁界面需要判断的通关数
function zjdmxVoApi:getShowHelpLv()
    return self:getCfg().levelPveNeed
end

function zjdmxVoApi:showHelpSD(layerNum)
    require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxHelpSD"
    local td = zjdmxHelpSD:new()
    local params = {layerNum = layerNum, titleStr = "", rankType=rankType, callBack=getRewardCallFunc, width = G_SW, height = G_SH}
    td:init(params)
end
-------------------------------------------- 航母相关 --------------------------------------------
function zjdmxVoApi:getAllTroops()
    local vo = self:getVo()
    local gainTroops = {}
    if vo and vo.troops then
        gainTroops = vo.troops
    end
    return gainTroops
end

-- 航母总属性弹板（带上各种配件的）
function zjdmxVoApi:showHMAttInfoSD(layerNum)
    require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxHMAttSD"
	local td = zjdmxHMAttSD:new()
	local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH}
	td:init(params)
end

function zjdmxVoApi:powerFormat(number)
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


function zjdmxVoApi:getPropsCfg(key)
    local cfg = self:getCfg().props
    if cfg and cfg[key] then
        return cfg[key]
    else 
        return nil
    end
end

function zjdmxVoApi:getChallengeData()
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

--副本列表
function zjdmxVoApi:getFuBenList()
    local cfg = self:getCfg()
    local fubenList = {}
    local curFubenId, saodNum, saodTs = zjdmxVoApi:getChallengeData()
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

function zjdmxVoApi:getRoleGrowUpData()
    local cfg = self:getCfg()
    local rolefdlist = G_clone(cfg.rolefdlist)
    local vo = self:getVo()

    local level = vo.level or 1 --宝箱等级
    local active = vo.active or {}
    local lr = active.lr or {}
    local freeNum = lr[1] or 0
    local flag = vo.active.giftCharge and vo.active.giftCharge[2] --是否解锁
    local unlockNum = lr[3] or 0

    for id, item in ipairs(rolefdlist) do
        local state = 0 --没完成
        if level >= item.num then --能领了
            if flag and flag == 1 then --解锁了
                if freeNum>=id and unlockNum>=id then --全都领了
                    state = 2
                else --能领
                    state = 1
                end
            else --没解锁
                if freeNum>=id then --免费的领完了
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

-- function zjdmxVoApi:getPowerUpCfg()
--     local temp = {}
--     local battledefeat = self:getCfg().battledefeat
--     for k, v in pairs(battledefeat) do
--         if self:isFuncOpen(v) then
--             local t = {icon = "ac_lhlj_zlts_"..k..".png", key = v,name = getlocal("ac_lhlj_zlts_title"..k)}
--             table.insert(temp, t)
--         end
--     end
--     return temp
-- end

function zjdmxVoApi:canDraw_czlb()
    if true then        --报错暂时处理
        return false
    end
    local list = zjdmxVoApi:getRoleGrowUpData().rolefdlist
    for k,v in pairs(list) do
        if v.state==1 then
            return true
        end
    end
    return false
end

function zjdmxVoApi:checkTaskState(type, taskType) --返回任务状态和任务进度 0未完成 1可领取 2已领取
    local curPro, needNum,pro  = 0,0,0--当前进度 需要进度 最大完成次数 当前完成次数
    local limit = 9999
    local acVo = self:getVo()
    local activeCfg = self:getActivityCfg()
    if type == 1 then
        if acVo.task1Re[taskType] then
            curPro = acVo.task1Re[taskType][1] 
            pro = acVo.task1Re[taskType][2]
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

function zjdmxVoApi:getCurDay()
	local vo=self:getVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end


--关闭系统所有已打开的面板
function zjdmxVoApi:closeAllShowedDialog()
    for k, v in pairs(self.allShowedDialogTb) do
        if v and v.closeNew and type(v.closeNew) == "function" then
            v:closeNew()
        elseif v and v.close and type(v.close) == "function" then
            v:close()
        end
    end
end

function zjdmxVoApi:addShowedDialog(dialog)
    table.insert(self.allShowedDialogTb, dialog)
    self.allShowedDialogCount = self.allShowedDialogCount + 1
end

function zjdmxVoApi:removeShowedDialog(dialog)
    for k, v in pairs(self.allShowedDialogTb) do
        if v == dialog then
            table.remove(self.allShowedDialogTb, k)
            self.allShowedDialogCount = self.allShowedDialogCount - 1
            break
        end
    end
end

function zjdmxVoApi:getShowedDialogCount()
    return self.allShowedDialogCount
end

function zjdmxVoApi:checkFuncOpen(fid)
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

function zjdmxVoApi:taskGoto(taskType, layerNum)
    self:closeAllShowedDialog()
    if taskType == "dl" or taskType == "ac_bx" or taskType == "xf" or taskType == "ac_xh2" then
        self:closeAllShowedDialog()
        return
    elseif taskType == "ac_gq" then
        if not self:checkFuncOpen(1) then
            do return end
        end
        zjdmxVoApi:showChapterSD(layerNum)
    end
end

function zjdmxVoApi:getAcIconSp()
    return CCSprite:createWithSpriteFrameName("ac_lhlj_icon.png")
end

-- 排行弹板
function zjdmxVoApi:showRankSD(layerNum)
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxRankSD"
            local td = zjdmxRankSD:new()
            local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, rlist = sData.data.rlist}
            td:init(params)
        end
    end
    socketHelper:zjdmx_battle_getrank(callback)
end

-- 排行奖励弹板
function zjdmxVoApi:showRankRewardSD(layerNum)
    require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxRankRewardSD"
    local td = zjdmxRankRewardSD:new()
    local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH}
    td:init(params)
end

-- 确定弹板
function zjdmxVoApi:showSureSD(layerNum, descStr, sureFun, cancelFun)
    require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxSureSD"
    local td = zjdmxSureSD:new()
    local params = {layerNum = layerNum, titleStr = "", width = G_SW, height = G_SH, descStr=descStr, sureFun=sureFun, cancelFun=cancelFun}
    td:init(params)
end

function zjdmxVoApi:getPlayerInfoTb()
    local vo = zjdmxVoApi:getVo()
    local allAttTb = {} -- 所有属性
    local hmPower = 0 -- 航母战力
    local acCfg = zjdmxVoApi:getCfg()
    local playerCfg = sioFightVoApi:getCfg().player
    for k,v in pairs(acCfg.sort) do
        allAttTb[v] = 0
    end
    allAttTb.life = playerCfg.baseHp --基础血量
    allAttTb.attack = playerCfg.baseDmg --基础伤害
    allAttTb.moveSpeed = playerCfg.moveSpeed --基础玩家移动速度
    allAttTb.dr = playerCfg.dr --基础拾取范围
    hmPower = playerCfg.fight --基础战力
    allAttTb.fix = playerCfg.fix

    --配件列表
    local accessoryAtt = {}
    for i = 1, 10, 1 do
        local sData = vo.used["e" ..i]
        if sData then
            local accAtt = zjdmxVoApi:getAccessoryAttr(sData, true)
            local accPower = zjdmxVoApi:getEquipedAccPower(accAtt)
            for k, v in pairs(accAtt) do
                if accessoryAtt[v.key] == nil then
                    accessoryAtt[v.key] = v.value
                else
                    accessoryAtt[v.key] = accessoryAtt[v.key] + v.value
                end
                allAttTb[v.key] = allAttTb[v.key] and (allAttTb[v.key] + v.value) or v.value
            end

            hmPower = hmPower + accPower
        end
    end

    return hmPower, accessoryAtt, allAttTb
end

function zjdmxVoApi:getChapterReward(chapterId)
    local rdCfg = self:getCfg().levelPve[chapterId].r
    local rdTb = FormatItem(rdCfg, true, true)
    return rdTb
end

--战舰详情
function zjdmxVoApi:showEquipDetailSD(layerNum,params)
    require "luascript/script/game/scene/gamedialog/survivorIo/zjdmx/zjdmxEquipDetailSD"
    local td = zjdmxEquipDetailSD:new()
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

function zjdmxVoApi:isToday()
    local isToday=false
    local vo=self:getVo()
    if vo and vo.info and vo.info.b and vo.info.b[1] then
        isToday=G_isToday(vo.info.b[1])
    end
    return isToday
end

function zjdmxVoApi:getShipPicTb()
    local accessoryCfg = zjdmxPosCfg.accessoryCfg
    local picTb = {}
    for ridx=0,7 do
        picTb[ridx] = {}
        for k,v in pairs(accessoryCfg) do
            if not k then return end
            local vo = zjdmxVoApi:getVo()
            local data = vo.used["e" ..k]
            local cfg = zjdmxPosCfg.accessoryCfg[k]
            local isChange = zjdmxVoApi:getCfg().cSkin[k]==1
            if isChange==true then
                if data then
                    local pa = string.sub(data[1], 1, 1)
                    local pb = zjdmxVoApi:getCfg().eqlsit2[data[1]].icon
                    pb = string.sub(pb, 3, 4)
                    table.insert(picTb[ridx], "zjdmx_ship_"..pa.."_"..pb.."_"..ridx..".png")
                else
                    table.insert(picTb[ridx], "zjdmx_ship_"..v.idxStr.."_0_"..ridx..".png")
                end
            end
        end 
    end
    return picTb
end

function zjdmxVoApi:getPlayeSkillId()
    local vo = self:getVo()
    local cfg = self:getCfg()
    local eid = vo.used.e1[1]
    local sid = cfg.eqlsit2[eid].sid
    return sid
end
acCcmzVoApi = {
    rankNum = -1,
}

function acCcmzVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("ccmz")
    return self.vo
end

function acCcmzVoApi:updateData(data)
    local vo = self:getAcVo()
    if vo and vo.updateData then
        vo:updateData(data)
    end
    activityVoApi:updateShowState(vo)
end

function acCcmzVoApi:isOpen()
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acCcmzVoApi:main(layerNum)
    local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

    --  local function realSwitchSubTab(fn,data)
	-- 	local ret,sData=base:checkServerData(data)
	-- 	if ret==true and sData.data.qxzz then
    --         if sData.data.qxzz then
    --             acCcmzVoApi:updateData(sData.data.qxzz)
    --         end
			require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzDialog"
            local openDialog = acCcmzDialog:new()
            local acTitle = getlocal('activity_ksdb_title_v1')
            local tabTb = {getlocal("ac_ksdb_tab1_v1"), getlocal("ac_ksdb_tab2_v1")}
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum, nil, nil, 1)
            sceneGame:addChild(vd, layerNum + 1)
	-- 	end
	-- end
	-- socketHelper:qxzz_get(realSwitchSubTab)
    
end

function acCcmzVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.b and vo.b[1] then
        isToday = G_isToday(vo.b[1])
    end
    return isToday
end

function acCcmzVoApi:getAcCfg(key)
    local vo = self:getAcVo()
    if vo and vo.acCfg then
        if key then
            return vo.acCfg[key]
        else
            return vo.acCfg
        end
    end
    return nil
end

function acCcmzVoApi:getProNum(key)
    local vo = self:getAcVo()
    if vo and key and vo[key] then
        return vo[key]
    end
    return 0
end

function acCcmzVoApi:getBuyCost()
    local buyCost = tonumber(self:getAcCfg("buyCost") or 0) or 0
    if buyCost <= 0 then
        buyCost = tonumber(self:getAcCfg("gem") or 0) or 0
    end
    return buyCost
end

function acCcmzVoApi:getDrawCost()
    local cfg = self:getAcCfg("drawCost") or {}
    local vo = self:getAcVo()
    local v = 0
    if vo and vo.v then
        v = tonumber(vo.v) or 0
    end
    local idx = v + 1
    if idx < 1 then
        idx = 1
    end
    if idx > #cfg then
        idx = #cfg
    end
    return cfg[idx] or 0
end

function acCcmzVoApi:getDrawOriginalCost()
    local cfg = self:getAcCfg("drawCost") or {}
    return cfg[#cfg] or 0
end

function acCcmzVoApi:hasStone()
    local vo = self:getAcVo()
    return vo and vo.se and vo.se[1] ~= nil
end

function acCcmzVoApi:isFreeStone()
    local vo = self:getAcVo()
    return vo and tonumber(vo.c or 0) == 0
end

function acCcmzVoApi:isFreeRefresh()
    local vo = self:getAcVo() or {}
    return (tonumber(vo.f or 0) or 0) == 0
end

-- 活动期内首次开箱免费：v 不存在或为 0
function acCcmzVoApi:isFirstOpenFree()
    local vo = self:getAcVo() or {}
    local usedTimes = tonumber(vo.v)
    if usedTimes == nil then
        return true
    end
    return usedTimes <= 0
end

function acCcmzVoApi:getRefreshGemCost()
    return tonumber(self:getAcCfg("gem") or 0) or 0
end

function acCcmzVoApi:getRefreshCostItem()
    local refProp = self:getAcCfg("refProp")
    if not refProp then
        return nil
    end
    return FormatItem(refProp, nil, true)[1]
end

function acCcmzVoApi:getRemainBoxNum()
    local vo = self:getAcVo() or {}
    local b = vo.b or {}
    local boxNum = tonumber(self:getAcCfg("boxNum") or 0) or 0
    if boxNum <= 0 then
        boxNum = SizeOfTable(b)
    end
    local remainNum = 0
    if boxNum <= 0 then
        return 0
    end
    for i = 1, boxNum do
        local cellData = b[i]
        if cellData == nil then
            remainNum = remainNum + 1
        elseif type(cellData) == "number" then
            remainNum = remainNum + 1
        elseif type(cellData) == "string" and tonumber(cellData) then
            remainNum = remainNum + 1
        end
    end
    return remainNum
end

function acCcmzVoApi:hasRemainQualityBox(quality)
    local targetQuality = tonumber(quality)
    if targetQuality == nil then
        return false
    end
    local vo = self:getAcVo() or {}
    local b = vo.b or {}
    local boxNum = tonumber(self:getAcCfg("boxNum") or 0) or 0
    if boxNum <= 0 then
        boxNum = SizeOfTable(b)
    end
    if boxNum <= 0 then
        return false
    end
    for i = 1, boxNum do
        local boxData = b[i]
        if type(boxData) == "number" or type(boxData) == "string" then
            if tonumber(boxData) == targetQuality then
                return true
            end
        end
    end
    return false
end

function acCcmzVoApi:getOneKeyNeedPropNum(perBoxCost)
    local perCost = tonumber(perBoxCost or 0) or 0
    if perCost <= 0 then
        return 0
    end
    return perCost * self:getRemainBoxNum()
end

-- 获取外观版本
function acCcmzVoApi:getAppear()
    local appearValue = 1
    local vo = self:getAcVo()
    if vo and vo.appear then
        appearValue = vo.appear
    end
    return appearValue
end

-- 是不是领奖期
function acCcmzVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and (vo.et and vo.et - base.serverTime < 86400) then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- ==================== 其他辅助方法 ====================

-- 检查是否有可领取的奖励
function acCcmzVoApi:canReward()
    return self:checkTaskReward()
end

function acCcmzVoApi:checkTaskReward()
    local vo = self:getAcVo()
    if vo and vo.acCfg and vo.acCfg.taskList then
        for key, _ in pairs(vo.acCfg.taskList) do
            local state = self:checkTaskState(key)
            if state == 2 or state == 3 then
                return true
            end
        end
    end
    return false
end

--任务状态 1未完成 2 已完成未领取第一次  3已完成未继续领取 4 已领取
function acCcmzVoApi:checkTaskState(id)
    local vo = self:getAcVo()
    if not vo then
        return 1
    end

    local task = vo.task
    local cfg = vo.acCfg and vo.acCfg.taskList and vo.acCfg.taskList[id]
    if not cfg then
        return 1
    end
    if not task or not task[id] then
        return 1
    end

    local progress = task[id][1] or 0
    local receiveState = task[id][2] or 0 -- 0=未领取，1=已领取单倍，2=已领取双倍
    local needValue = cfg.v or 0

    if receiveState == 2 then
        return 4
    end
    if receiveState == 1 and (not vo.zg or vo.zg == 0) then
        return 4
    end
    if receiveState == 1 and vo.zg and vo.zg > 0 then
        return 3
    end
    if progress >= needValue then
        return 2
    end
    return 1
end

-- 返回值：status（状态），finishNum（完成进度），isContinue（是否是继续领取），needRecharge（是否需要充值）
-- status: 0 可领奖  1 未完成   2 已领取
function acCcmzVoApi:getTaskStatus(taskIndex)
    local vo = self:getAcVo()
    local status = 1
    local finishNum = 0
    local isContinue = false
    local needRecharge = false

    if not vo or not vo.task or not vo.task[taskIndex] then
        return status, finishNum, isContinue, needRecharge
    end

    local taskSInfo = vo.task[taskIndex]
    local cfg = vo.acCfg and vo.acCfg.taskList and vo.acCfg.taskList[taskIndex]
    if taskSInfo and cfg then
        local needFinishNum = cfg.v or 0
        finishNum = taskSInfo[1] or 0
        local receiveState = taskSInfo[2] or 0

        if receiveState == 2 then
            status = 2
        elseif receiveState == 1 and (not vo.zg or vo.zg == 0) then
            status = 0
            isContinue = true
            needRecharge = true
        elseif receiveState == 1 and vo.zg and vo.zg > 0 then
            status = 0
            isContinue = true
        elseif receiveState == 0 and finishNum >= needFinishNum then
            status = 0
        else
            status = 1
        end
    end

    return status, finishNum, isContinue, needRecharge
end

-- 获取任务数据（用于UI显示）
function acCcmzVoApi:getAcTaskInfo()
    local vo = self:getAcVo()
    if not vo or not vo.acCfg or not vo.acCfg.taskList then
        return {}
    end

    local allTaskCfg = vo.acCfg.taskList
    local taskData = {}
    local hasR = false

    for k, v in pairs(allTaskCfg) do
        local taskIndex = k
        local tStatus, finishNum, isContinue, needRecharge = self:getTaskStatus(taskIndex)
        local sortIndex = tStatus * 1000 + taskIndex

        table.insert(taskData, {
            tCfg = v,
            tIndex = taskIndex,
            sortIndex = sortIndex,
            tStatus = tStatus,
            finishNum = finishNum,
            isContinue = isContinue,
            needRecharge = needRecharge
        })

        if tStatus == 0 then
            hasR = true
        end
    end

    table.sort(taskData, function(a, b)
        return a.sortIndex < b.sortIndex
    end)

    return taskData, hasR
end

-- 领取任务奖励
function acCcmzVoApi:getTaskReward(taskIndex, callback)
    local vo = self:getAcVo()
    if not vo then
        return
    end

    local tStatus = self:getTaskStatus(taskIndex)
    if tStatus ~= 0 then
        return
    end

    local taskSInfo = vo.task and vo.task[taskIndex]
    local receiveState = taskSInfo and taskSInfo[2] or 0
    local isDouble = 1
    if receiveState == 1 and vo.zg and vo.zg > 0 then
        isDouble = 2
    end

    local function requestCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data and sData.data.ccmz then
                self:updateData(sData.data.ccmz)
            end
            if sData.data then
                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                elseif sData.data.ccmz and sData.data.ccmz.reward then
                    FormatItem2(sData.data.ccmz.reward, true, true)
                end
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:ccmz_receive(isDouble, requestCallback)
end

function acCcmzVoApi:showGiftSD(layerNum,parent,callback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzZGSD"
    local td = acCcmzZGSD:new()
    local initData = {
        layerNum = layerNum + 1,
        width = G_SW,
        height = G_SH,
        titleStr = getlocal(""),
        parent = parent,
        dataTb = {
             callback = callback
        }
    }
    td:init(initData)
end

function acCcmzVoApi:getRechargeState()
    local vo = self:getAcVo() or {}
    return (tonumber(vo.zg or 0) or 0) > 0
end

-- 任务奖励预览（去重，不合并）
function acCcmzVoApi:getDoubleRewardList()
    local taskList = self:getAcCfg("taskList") or {}
    local tb = {}
    local keyTb = {}
    for _, cfg in pairs(taskList) do
        if cfg and cfg.r then
            local itemTb = FormatItem(cfg.r, nil, true) or {}
            for _, item in pairs(itemTb) do
                local key = tostring(item.key) .. "_" .. tostring(item.type)
                if keyTb[key] == nil then
                    local itemData = {}
                    for k, v in pairs(item) do
                        itemData[k] = v
                    end
                    table.insert(tb, itemData)
                    keyTb[key] = true
                end
            end
        end
    end
    return tb
end

-- 战令高级奖励总览（按同道具累加）
function acCcmzVoApi:getBpAdvancedRewardList()
    local bpList = self:getAcCfg("bpList") or {}
    local tb = {}
    local keyTb = {}
    for _, cfg in pairs(bpList) do
        if cfg and cfg.r1 then
            local itemTb = FormatItem(cfg.r1, nil, true) or {}
            for _, item in pairs(itemTb) do
                local key = tostring(item.key) .. "_" .. tostring(item.type)
                local itemNum = tonumber(item.num) or 0
                local pos = keyTb[key]
                if pos == nil then
                    local itemData = {}
                    for k, v in pairs(item) do
                        itemData[k] = v
                    end
                    itemData.num = itemNum
                    table.insert(tb, itemData)
                    keyTb[key] = #tb
                else
                    tb[pos].num = (tonumber(tb[pos].num) or 0) + itemNum
                end
            end
        end
    end
    return tb
end

function acCcmzVoApi:isShowSupply()
    local vo = self:getAcVo() or {}
    return (tonumber(vo.zg or 0) or 0) > 1
end

function acCcmzVoApi:isupply()
    local vo = self:getAcVo() or {}
    return (tonumber(vo.bl or 0) or 0) == 1
end

function acCcmzVoApi:getCurrentActDay()
    local vo = self:getAcVo() or {}
    local st = tonumber(vo.st or 0) or 0
    if st <= 0 then
        return 1
    end

    local nowTs = base.serverTime
    if nowTs < st then
        return 1
    end

    local stWee = G_getWeeTs(st)
    local nowWee = G_getWeeTs(nowTs)
    local day = math.floor((nowWee - stWee) / 86400) + 1
    if day < 1 then
        day = 1
    end

    local et = tonumber(vo.et or 0) or 0
    if et > 0 then
        local etWee = G_getWeeTs(et - 1)
        local maxDay = math.floor((etWee - stWee) / 86400) + 1
        if maxDay > 0 and day > maxDay then
            day = maxDay
        end
    end
    return day
end

function acCcmzVoApi:hasSupplyReward()
    if self:isupply() == true then
        return false
    end
    local supplyList = self:getSupplyRewardList()
    return SizeOfTable(supplyList) > 0
end

-- 可补领奖励（同道具累加）
function acCcmzVoApi:getSupplyRewardList()
    local taskList = self:getAcCfg("taskList") or {}
    local vo = self:getAcVo() or {}
    local zgDay = tonumber(vo.zg or 0) or 0
    local dnum = 0
    if zgDay > 0 then
        dnum = zgDay - 1
    else
        dnum = self:getCurrentActDay() - 1
    end
    if dnum <= 0 then
        return {}
    end

    local tb = {}
    local keyTb = {}
    for _, cfg in pairs(taskList) do
        if cfg and cfg.r then
            local itemTb = FormatItem(cfg.r, nil, true) or {}
            for _, item in pairs(itemTb) do
                local key = tostring(item.key) .. "_" .. tostring(item.type)
                local itemNum = (tonumber(item.num) or 0) * dnum
                local pos = keyTb[key]
                if pos == nil then
                    local itemData = {}
                    for k, v in pairs(item) do
                        itemData[k] = v
                    end
                    itemData.num = itemNum
                    table.insert(tb, itemData)
                    keyTb[key] = #tb
                else
                    tb[pos].num = (tonumber(tb[pos].num) or 0) + itemNum
                end
            end
        end
    end
    return tb
end

function acCcmzVoApi:claimSupplyReward(callback)
    if self:hasSupplyReward() == false then
        do return end
    end
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data and sData.data.ccmz then
                self:updateData(sData.data.ccmz)
            end
            if sData.data then
                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                elseif sData.data.ccmz and sData.data.ccmz.reward then
                    FormatItem2(sData.data.ccmz.reward, true, true)
                end
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:ccmz_claim(socketCallback)
end

-- 获取活动图标
function acCcmzVoApi:getAcIconSp()
    local vo = self:getAcVo()
    local picStr = "ac_ksdb_icon_v1.png"
    return CCSprite:createWithSpriteFrameName(picStr)
end

-- 跳过动画标记
function acCcmzVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "ccmz_jump" .. zoneId .. "@" .. uid 
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acCcmzVoApi:getJumpFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "ccmz_jump" .. zoneId .. "@" .. uid 
    local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

function acCcmzVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzLotteryLogSD"
        local td=acCcmzLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ccmz_record_title"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:getLog(showDialog)
end

-- cmd: active.ccmz.reward
function acCcmzVoApi:requestBpReward(callback)
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acData = sData.data and sData.data.ccmz
            if acData then
                self:updateData(acData)
            end
            if callback then
                callback()
            end
            if acData then
                local rewardData = acData.reward
                if rewardData then
                    FormatItem2(rewardData, true, true)
                end
            end
        end
    end
    socketHelper:ccmz_reward(socketCallback)
end

-- 根据总经验计算当前战令等级与下一等级进度
-- return {level=当前等级, curExp=当前等级进度, maxExp=下一等级所需经验, totalExp=总经验, nextLevel=下一等级, isMax=是否满级}
function acCcmzVoApi:getBpLvExpInfo()
    local vo = self:getAcVo() or {}
    local bpList = self:getAcCfg("bpList") or {}
    local totalExp = tonumber(vo.exp or 0) or 0
    if totalExp < 0 then
        totalExp = 0
    end
    local maxLevel = #bpList
    if maxLevel <= 0 then
        return {
            level = 0,
            curExp = 0,
            maxExp = 1,
            totalExp = totalExp,
            nextLevel = 0,
            isMax = true,
        }
    end

    -- e 字段按累计经验阈值处理：达到第 i 条配置的 e 即视为达到等级 i
    local level = 0
    local currentNeed = 0
    for i, cfg in ipairs(bpList) do
        local needExp = tonumber(cfg.e or 0) or 0
        if needExp < currentNeed then
            needExp = currentNeed
        end
        if totalExp >= needExp then
            level = i
            currentNeed = needExp
        else
            break
        end
    end

    local nextLevel = level + 1
    local isMax = (nextLevel > maxLevel)
    local maxExp = 1
    local curExp = 0

    if isMax then
        local prevNeed = 0
        if maxLevel > 1 then
            prevNeed = tonumber(bpList[maxLevel - 1].e or 0) or 0
        end
        local maxNeed = tonumber(bpList[maxLevel].e or 0) or 0
        if maxNeed < prevNeed then
            maxNeed = prevNeed
        end
        maxExp = maxNeed - prevNeed
        if maxExp <= 0 then
            maxExp = 1
        end
        curExp = maxExp
        nextLevel = maxLevel
    else
        local baseNeed = 0
        if level > 0 then
            baseNeed = tonumber(bpList[level].e or 0) or 0
        end
        local nextNeed = tonumber(bpList[nextLevel].e or 0) or 0
        if nextNeed < baseNeed then
            nextNeed = baseNeed
        end
        maxExp = nextNeed - baseNeed
        if maxExp <= 0 then
            maxExp = 1
        end
        curExp = totalExp - baseNeed
        if curExp < 0 then
            curExp = 0
        elseif curExp > maxExp then
            curExp = maxExp
        end
    end

    return {
        level = level,
        curExp = curExp,
        maxExp = maxExp,
        totalExp = totalExp,
        nextLevel = nextLevel,
        isMax = isMax,
    }
end

-- 0=未通关,1=可领取,2=已领取,3=需解锁
-- 返回 {basic=状态, advanced=状态}
function acCcmzVoApi:getZlState(index)
    local vo = self:getAcVo() or {}
    local bpInfo = self:getBpLvExpInfo()
    local level = tonumber(bpInfo.level or 0) or 0
    local vr = vo.vr or {0, 0}
    local unlocked = (tonumber(vo.zg or 0) or 0) > 0
    local result = {basic = 0, advanced = 0}
    local isCleared = level >= index

    if not isCleared then
        result.basic = 0
    elseif (vr[1] or 0) >= index then
        result.basic = 2
    else
        result.basic = 1
    end

    if not isCleared then
        result.advanced = 0
    elseif unlocked ~= true then
        result.advanced = 3
    elseif (vr[2] or 0) >= index then
        result.advanced = 2
    else
        result.advanced = 1
    end

    return result
end

-- 排行榜数据
function acCcmzVoApi:requestRankData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.rlist then
                -- for k, v in pairs(sData.data.rlist) do
                --     if G_checkIsSameNumber(v[2], playerVoApi:getUid()) == true then
                --         self.rankNum = k
                --     end
                -- end
                if callback then
                    callback(sData.data.rlist)
                end
            end
		end
	end
	socketHelper:qxzz_getrank(realSwitchSubTab)
end

-- 奖励预览弹板
function acCcmzVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzRewardSD"
    local td = acCcmzRewardSD:new()
    local initData = {
        layerNum = layerNum + 1,
		width = 550,
		height = 644,
        titleStr = getlocal("ac_ryml_tab1"),
        noTouch = true,
    }
    td:init(initData)
end

-- 回收弹板
function acCcmzVoApi:showRecycleDialog(layerNum,callback)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQxzzRecycleSD"
    local td = acQxzzRecycleSD:new()
    local initData = {
        layerNum = layerNum + 1,
		width = 544,
		height = 804,
        titleStr = getlocal("ac_qxzz_btn_ljhs"),
        noTouch = true,
        dataTb = {callback = callback},
    }
    td:init(initData)
end

function acCcmzVoApi:getPropList()
    local rd = FormatItem(self.vo.acCfg["p3"], true, true) or {}
    return rd
end

-- 抽奖记录
function acCcmzVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.log then
			if callback then
				callback(sData.data.log)
			end
		end
	end
	socketHelper:ccmz_getlog(reqCallBack)
end

function acCcmzVoApi:getShopList()
    local vo = self:getAcVo()
    if not vo or not vo.acCfg or not vo.acCfg.shopList then
        return {}
    end
    local list = {}
    for k, v in ipairs(vo.acCfg.shopList) do
        local idx = tonumber(k) or 0 -- active.ccmz.shopbuy 的 id 使用配置下标（数组序号）
        if idx > 0 then
            local costCfg = v.c
            local costItemTb = FormatItem(costCfg, nil, true) or {}
            local costItem = costItemTb[1]
            local costNum = 0
            if costItem and costItem.num then
                costNum = tonumber(costItem.num) or 0
            end
            list["i"..idx] = {
                index = idx,
                cfgId = tonumber(v.i) or idx,
                day = 0,
                limit = v.limit,
                refresh = 0,
                cost = costNum,
                costItem = costItem,
                costCfg = costCfg,
                r = v.r,
                openTs = vo.st or 0,
            }
        end
    end
    return list
end

function acCcmzVoApi:getPowderItem()
    local prop = self:getAcCfg("shopProp")
    if not prop then
        return nil
    end
    return FormatItem(prop, nil, true)[1]
end

function acCcmzVoApi:getPowderNum()
    local item = self:getPowderItem()
    if not item then
        return 0
    end
    return self:getProNum(item.key)
end

function acCcmzVoApi:getShopLeftNum(key)
    if not key then
        return 0
    end
    if type(key) == "number" then
        key = "i"..key
    end
    local cfg = self:getShopList()[key]
    if not cfg or not cfg.limit then
        return nil
    end
    local vo = self:getAcVo()
    local buyNum = 0
    if vo and vo.s and vo.s[key] then
        buyNum = tonumber(vo.s[key]) or 0
    end
    local left = cfg.limit - buyNum
    if left < 0 then
        left = 0
    end
    return left
end

function acCcmzVoApi:requestShopBuy(key, num, callback)
    if type(key) == "number" then
        key = "i"..key
    end
    local idx = tonumber(string.sub(key, 2)) or 0
    if idx <= 0 then
        return
    end
    local buyNum = tonumber(num) or 0
    local shopCfg = self:getShopList()[key]
    local costItem = shopCfg and shopCfg.costItem or nil
    local costPer = tonumber(shopCfg and shopCfg.cost or (costItem and costItem.num) or 0) or 0

    local function reqCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acData = sData.data and sData.data.ccmz
            if acData then
                self:updateData(acData)
            end

            if costItem and costItem.id and buyNum > 0 and costPer > 0 then
                bagVoApi:useItemNumId(costItem.id, costPer * buyNum)
            end

            if sData.data and sData.data.reward then
                FormatItem2(sData.data.reward, true, true)
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:ccmz_shopbuy(idx, num, reqCallback)
end

function acCcmzVoApi:clear()
    self.vo.se = nil
end

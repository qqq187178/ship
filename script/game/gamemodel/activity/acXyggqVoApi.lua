acXyggqVoApi = {
    rankNum = -1,
}

function acXyggqVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("xyggq")
    return self.vo
end

function acXyggqVoApi:updateData(data)
    local vo = self:getAcVo()
    if vo and vo.updateData then
        vo:updateData(data)
    end
    activityVoApi:updateShowState(vo)
end

function acXyggqVoApi:isOpen()
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acXyggqVoApi:main(layerNum)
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
	-- 	if ret==true and sData.data.ccmz then
    --         if sData.data.ccmz then
    --             acXyggqVoApi:updateData(sData.data.ccmz)
    --         end
	-- 		require "luascript/script/game/scene/gamedialog/activityAndNote/acCcmzDialog"
    --         local openDialog = acCcmzDialog:new()
    --         local vo = acXyggqVoApi:getAcVo()
    --         local acTitle = vo and getlocal("activity_ccmz_title_v"..vo.appear) or getlocal("activity_ccmz_title_v1")
	-- 	    local tabTb = {getlocal("ac_ccmz_tab1_v"..vo.appear),getlocal("ac_ccmz_tab2_v"..vo.appear),getlocal("ac_ccmz_tab3_v"..vo.appear)}
    --         local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum, nil, nil, 1)
    --         sceneGame:addChild(vd, layerNum + 1)
	-- 	end
	-- end
	-- socketHelper:ccmz_get(realSwitchSubTab)
end

-- 检查是否有可领取的奖励
function acXyggqVoApi:canReward()
    return false
end

function acXyggqVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.t then
        isToday = G_isToday(vo.t)
    end
    return isToday
end

function acXyggqVoApi:resetFreeTime()
    local vo = self:getAcVo()
    if vo then
        vo.t = base.serverTime
        vo.f = 0
    end
end

function acXyggqVoApi:getAcCfg(key)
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

function acXyggqVoApi:getProNum(key)
    local vo = self:getAcVo()
    if vo and key and vo[key] then
        return vo[key]
    end
    return 0
end

function acXyggqVoApi:getBuyCost()
    return self:getOpenGemCost()
end

function acXyggqVoApi:getOpenGemCost()
    local gemCfg = self:getAcCfg("gem")
    if type(gemCfg) == "table" then
        local vo = self:getAcVo()
        local drawNum = tonumber(vo and vo.v or 0) or 0
        local idx = drawNum + 1
        return tonumber(gemCfg[idx] or gemCfg[#gemCfg] or 0) or 0
    end
    return tonumber(gemCfg) or 0
end

function acXyggqVoApi:getRefreshGemCost()
    return tonumber(self:getAcCfg("refGem") or 0) or 0
end

function acXyggqVoApi:getRefreshLimit()
    return tonumber(self:getAcCfg("refLimit") or 0) or 0
end

function acXyggqVoApi:getPowderItem()
    local prop = self:getAcCfg("shopProp")
    if not prop then
        return nil
    end
    return FormatItem(prop, nil, true)[1]
end

function acXyggqVoApi:getShopList()
    local vo = self:getAcVo()
    if not vo or not vo.acCfg or not vo.acCfg.shopList then
        return {}
    end
    local list = {}
    for k, v in ipairs(vo.acCfg.shopList) do
        local idx = tonumber(k) or 0 -- active.ccmz.shopbuy 的 id 使用配置下标（数组序号）
        if idx > 0 then
            local costCfg = G_clone(self:getAcCfg("shopProp")) or {}
            local costItemTb = FormatItem(costCfg, nil, true) or {}
            local costItem = costItemTb[1]
            costCfg.c = tonumber(v and v.c) or 0
            local costNum = tonumber(costCfg.c) or 0
            if costItem then
                costItem.num = costNum
            end
            list["i"..idx] = {
                index = idx,
                cfgId = tonumber(v.i) or idx,
                day = 0,
                limit = v.l,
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

function acXyggqVoApi:showSelectRwdSD(layerNum,parent,rwdIdx)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acXyggqSeleRwdSD"
	local td=acXyggqSeleRwdSD:new()
	local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("tradeWar_trainSelectRwd"), jpgBg=true, width=530, height=530, rwdIdx=rwdIdx}
	td:init(params)
end

function acXyggqVoApi:requestSelectRwd(callBack, idx)
    local chooseIdx = tonumber(idx) or 0
    if chooseIdx <= 0 then
        do return end
    end
	local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData and sData.data and sData.data.xyggq then
                self:updateData(sData.data.xyggq)
            end
            if callBack then
            	callBack(sData and sData.data and sData.data.xyggq)
            end
        end
    end
    socketHelper:xyggq_choose(chooseIdx, requestCallBack)
end

function acXyggqVoApi:getSelectRewardList()
    return FormatItem(self:getAcCfg("chooseProp"), nil, true) or {}
end

function acXyggqVoApi:getGiftSelectRwdIdx()
    local vo = self:getAcVo()
    return tonumber(vo and vo.r or 0) or 0
end

function acXyggqVoApi:getGiftSelectRwd()
    local idx = self:getGiftSelectRwdIdx()
    local rwdTb = self:getSelectRewardList()
    return rwdTb[idx]
end

function acXyggqVoApi:getCurDiceValueTb()
    local vo = self:getAcVo() or {}
    local diceTb = vo.dice
    local d1, d2 = 0, 0
    if type(diceTb) == "table" then
        d1 = tonumber(diceTb[1] or 0) or 0
        d2 = tonumber(diceTb[2] or 0) or 0
    end
    return {d1, d2}, d1 + d2
end

-- 当前轮次是否已经至少抽过一次：只根据字段 o 是否存在判断
function acXyggqVoApi:hasDrawOnceInRound(data)
    local target = data
    if type(target) ~= "table" then
        target = self:getAcVo()
    end
    if type(target) ~= "table" then
        return false
    end
    local roundFlag = target.o
    if roundFlag == nil or type(roundFlag) == "userdata" then
        return false
    end
    return true
end

function acXyggqVoApi:requestOpen(callBack, isFree)
    local freeFlag = (isFree == true) and 1 or nil
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acData = sData and sData.data and sData.data.xyggq
            if callBack then
                callBack(true, acData, sData and sData.data and sData.data.reward, sData)
            end
        elseif callBack then
            callBack(false, nil, nil, sData)
        end
    end
    socketHelper:xyggq_open(freeFlag, requestCallBack)
end

function acXyggqVoApi:requestRefresh(callBack)
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acData = sData and sData.data and sData.data.xyggq
            if acData then
                self:updateData(acData)
            end
            if callBack then
                callBack(true, acData, sData)
            end
        elseif callBack then
            callBack(false, nil, sData)
        end
    end
    socketHelper:xyggq_refresh(requestCallBack)
end

function acXyggqVoApi:isFree()
    local vo = self:getAcVo() or {}
    local usedTimes = tonumber(vo.f)
    if usedTimes == nil then
        return true
    end
    return usedTimes <= 0
end

function acXyggqVoApi:checkHadSelectRwd()
    local idx = self:getGiftSelectRwdIdx()
    local rwdTb = self:getSelectRewardList()
    return idx > 0 and rwdTb[idx] ~= nil
end

function acXyggqVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXyggqLotteryLogSD"
        local td=acXyggqLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_xyggq_record_title"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:getLog(showDialog)
end

-- 抽奖记录
function acXyggqVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.log then
			if callback then
				callback(sData.data.log)
			end
		end
	end
	socketHelper:xyggq_getlog(reqCallBack)
end

-- 跳过动画标记
function acXyggqVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "xyggq_jump" .. zoneId .. "@" .. uid 
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acXyggqVoApi:getJumpFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "xyggq_jump" .. zoneId .. "@" .. uid 
    local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

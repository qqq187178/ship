acKsdbVoApi = {
    rankNum = -1,
}

function acKsdbVoApi:getAcVo()
    self.vo = activityVoApi:getActivityVo("ksdb")
    return self.vo
end

function acKsdbVoApi:updateData(data)
    local vo = self:getAcVo()
    if vo and vo.updateData then
        vo:updateData(data)
    end
    activityVoApi:updateShowState(vo)
end

function acKsdbVoApi:isOpen()
    local vo = self:getAcVo()
    if vo and activityVoApi:isStart(vo) then
        return true
    end
    return false
end

function acKsdbVoApi:main(layerNum)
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
    --             acKsdbVoApi:updateData(sData.data.qxzz)
    --         end
			require "luascript/script/game/scene/gamedialog/activityAndNote/acKsdbDialog"
            local openDialog = acKsdbDialog:new()
            local acTitle = getlocal('activity_ksdb_title_v1')
            local tabTb = {getlocal("ac_ksdb_tab1_v1"), getlocal("ac_ksdb_tab2_v1")}
            local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum, nil, nil, 1)
            sceneGame:addChild(vd, layerNum + 1)
	-- 	end
	-- end
	-- socketHelper:qxzz_get(realSwitchSubTab)
    
end

function acKsdbVoApi:isToday()
    local isToday = false
    local vo = self:getAcVo()
    if vo and vo.b and vo.b[1] then
        isToday = G_isToday(vo.b[1])
    end
    return isToday
end

function acKsdbVoApi:getAcCfg(key)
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

function acKsdbVoApi:getProNum(key)
    local vo = self:getAcVo()
    if vo and key and vo[key] then
        return vo[key]
    end
    return 0
end

function acKsdbVoApi:getBuyCost()
    return self:getAcCfg("buyCost") or 0
end

function acKsdbVoApi:getDrawCost()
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

function acKsdbVoApi:getDrawOriginalCost()
    local cfg = self:getAcCfg("drawCost") or {}
    return cfg[#cfg] or 0
end

function acKsdbVoApi:hasStone()
    local vo = self:getAcVo()
    return vo and vo.se and vo.se[1] ~= nil
end

function acKsdbVoApi:isFreeStone()
    local vo = self:getAcVo()
    return vo and tonumber(vo.c or 0) == 0
end

-- 获取外观版本
function acKsdbVoApi:getAppear()
    local appearValue = 1
    local vo = self:getAcVo()
    if vo and vo.appear then
        appearValue = vo.appear
    end
    return appearValue
end

-- 是不是领奖期
function acKsdbVoApi:isRewardTime(showTips)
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
function acKsdbVoApi:canReward()
    return false
end

-- 获取活动图标
function acKsdbVoApi:getAcIconSp()
    local vo = self:getAcVo()
    local picStr = "ac_ksdb_icon_v1.png"
    return CCSprite:createWithSpriteFrameName(picStr)
end

-- 跳过动画标记
function acKsdbVoApi:setJumpFlag(flag)
    local flagValue = flag
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "ksdb_jump" .. zoneId .. "@" .. uid 
    CCUserDefault:sharedUserDefault():setStringForKey(cacheKey, flagValue)
    CCUserDefault:sharedUserDefault():flush()
end

function acKsdbVoApi:getJumpFlag()
    local zoneId = base.curZoneID
    local uid = playerVoApi:getUid()
    local cacheKey = "ksdb_jump" .. zoneId .. "@" .. uid 
    local str = CCUserDefault:sharedUserDefault():getStringForKey(cacheKey)
    return str
end

function acKsdbVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acKsdbLotteryLogSD"
        local td=acKsdbLotteryLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=list}
        td:init(params)
    end
	self:getLog(showDialog)
end

-- 排行榜数据
function acKsdbVoApi:requestRankData(callback)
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
function acKsdbVoApi:showRewardDialog(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acKsdbRewardSD"
    local td = acKsdbRewardSD:new()

    local rewardList = {}
    local titleTb = {}
    local addDescTb = {}
    local arr = {"p1","sp3","sp2","sp1"}
    for i=1,4 do
        local rd =  FormatItem(self.vo.acCfg[arr[i]], true, true)
        table.insert(rewardList, rd)
        table.insert(titleTb, getlocal("ac_ksdb_rd_title"..i))
        if i == 1 then
            table.insert(addDescTb, getlocal("ac_ksdb_rd_title"))
        else
            table.insert(addDescTb,getlocal("ac_ddp_lp_title2"))
        end
    end
	
    local initData = {
        layerNum = layerNum + 1,
		width = 550,
		height = 644,
        titleStr = getlocal("ac_ryml_tab1"),
        noTouch = true,
		rankList = rewardList,
		titleTb = titleTb,
        addDescTb = addDescTb,
        noFormatR = true,
    }
    td:init(initData)
end

-- 回收弹板
function acKsdbVoApi:showRecycleDialog(layerNum,callback)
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

function acKsdbVoApi:getPropList()
    local rd = FormatItem(self.vo.acCfg["p3"], true, true) or {}
    return rd
end

-- 抽奖记录
function acKsdbVoApi:getLog(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.log then
			if callback then
				callback(sData.data.log)
			end
		end
	end
	socketHelper:ksdb_getlog(reqCallBack)
end

function acKsdbVoApi:getShopList()
    local vo = self:getAcVo()
    if not vo or not vo.acCfg or not vo.acCfg.shopList then
        return {}
    end
    local list = {}
    for _, v in pairs(vo.acCfg.shopList) do
        local idx = tonumber(v.i) or 0
        if idx > 0 then
            list["i"..idx] = {
                index = idx,
                day = tonumber(v.d) or 0,
                limit = v.l,
                refresh = v.rf,
                cost = v.c or 0,
                r = v.r,
                openTs = (vo.st or 0) + (tonumber(v.d) or 0) * 86400,
            }
        end
    end
    return list
end

function acKsdbVoApi:getPowderItem()
    local prop = self:getAcCfg("powderProp")
    if not prop then
        return nil
    end
    return FormatItem(prop, nil, true)[1]
end

function acKsdbVoApi:getPowderNum()
    local item = self:getPowderItem()
    if not item then
        return 0
    end
    return self:getProNum(item.key)
end

function acKsdbVoApi:getShopLeftNum(key)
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
    if vo then
        if cfg.refresh == 1 then
            local todayZero = G_getWeeTs(base.serverTime)
            local voZero = vo.t and G_getWeeTs(vo.t) or 0
            if voZero == todayZero and vo.b and vo.b[key] then
                buyNum = vo.b[key]
            end
        elseif vo.b and vo.b[key] then
            buyNum = vo.b[key]
        end
    end
    local left = cfg.limit - buyNum
    if left < 0 then
        left = 0
    end
    return left
end

function acKsdbVoApi:requestShopBuy(key, num, callback)
    if type(key) == "number" then
        key = "i"..key
    end
    local idx = tonumber(string.sub(key, 2)) or 0
    if idx <= 0 then
        return
    end
    local function reqCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data then
                local acData = sData.data.ksdb
                if acData then
                    self:updateData(acData)
                end
                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                end
            end
            if callback then
                callback()
            end
        end
    end
    socketHelper:ksdb_buy(num, idx, reqCallback)
end

function acKsdbVoApi:clear()
    self.vo.se = nil
end

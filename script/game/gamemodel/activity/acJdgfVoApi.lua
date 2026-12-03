-- 活动 据点攻防
acJdgfVoApi={
	rankList = nil,
}

function acJdgfVoApi:getAcVo()
	self.vo = activityVoApi:getActivityVo("jdgf")
	return self.vo
end

function acJdgfVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end


function acJdgfVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acJdgfVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acJdgfVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJdgfVoApi:canReward()
	return false
end

function acJdgfVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJdgfVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,G_getWeeTs(vo.et-40000)
end

function acJdgfVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acJdgfVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acJdgfVoApi:requestGet(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jdgf then
			self:updateData(sData.data.jdgf)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:acFyjh_init(requestCallBack)
end

function acJdgfVoApi:getAcCfg(key)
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

function acJdgfVoApi:getMapDataByIndex(index)
	local stageList = self:getAcCfg("stageList")
	if stageList and stageList[index] then
		return stageList[index]
	end
	return nil
end

-- 获取当前关卡数据
function acJdgfVoApi:getCurrentStageData(id)
	local stageList = self:getAcCfg("stageList")
	if not stageList then
		return nil
	end
    return stageList[id]
end

--type=关卡难度1简单 2困难
function acJdgfVoApi:checkLevelType()
	local type = self:getJdgfLevelType()
	if type then
		return type
	end
	local stageList = self:getAcCfg("stageList")
	local level = self.vo.level + 1
	level = math.min(level, SizeOfTable(stageList))
	local cfg = stageList[level]
	if not cfg then
		return 1
	end
	return cfg.type
end

--0未解锁 1当前关卡 2已通关
function acJdgfVoApi:getLevelState(level)
	local slevel = self.vo.level or 0   --已经通关的
	
	local size = SizeOfTable(self:getAcCfg("stageList"))

	-- 边界值检查
	if level <= 0 or level > size then
		return 0  -- 无效关卡返回未解锁
	end
	
	-- 当前关卡判断（优先级最高）
	if level == slevel + 1 then
		return 1  -- 当前关卡
	end
	
	-- 已通关判断
	if level <= slevel and slevel > 0 then
		return 2  -- 已通关
	end
	
	-- 未解锁（level > slevel + 1 或 slevel = 0且level > 1）
	return 0
end

function acJdgfVoApi:requestEnterLevel(lv,callback)
	local socketCallback = self:createSocketCallback(callback, false)
	socketHelper:jdgf_enterlevel(lv, socketCallback)
end

function acJdgfVoApi:requestTest(callback)
	local socketCallback = self:createSocketCallback(callback, false)
	socketHelper:jdgf_test(socketCallback)
end

-- 通用的回调处理函数
function acJdgfVoApi:createSocketCallback(callback, needReturnData)
	return function(fn, data)
		local ret, sData = base:checkServerData(data)
        if ret == true then
        	if sData and sData.data then
				acJdgfVoApi:updateData(sData.data.jdgf)
        		if type(callback) == "function" then
        			if needReturnData then
        				callback(sData.data)
        			else
        				callback()
        			end
        		end
				if sData.data.reward then
					FormatItem2(sData.data.reward, true, true)
				end
        	end
        end
	end
end

function acJdgfVoApi:requestInit(callback)
	local socketCallback = self:createSocketCallback(callback, false)
	socketHelper:jdgf_get(socketCallback)
end

--jdgf_stageclear
function acJdgfVoApi:requestRoundOver(lv,clear,callback)
	local socketCallback = self:createSocketCallback(callback, false)
	socketHelper:jdgf_stageclear(lv,clear,socketCallback)
end

--cmd: active.jdgf.bpreward
function acJdgfVoApi:requestBpReward(callback)
	local socketCallback = self:createSocketCallback(callback, false)
	socketHelper:jdgf_bpreward(socketCallback)
end

--jdgf_levelreward
function acJdgfVoApi:requestLevelReward(callback)
	local socketCallback = self:createSocketCallback(callback, false)
	socketHelper:jdgf_levelreward(socketCallback)
end


function acJdgfVoApi:getChangeTicketNum()
	if self.vo and self.vo.ct then
		return self.vo.ct
	end
	return 0
end

--0 未完成 1可领奖 2已领奖
-- 获取战令奖励状态
-- @param index: 关卡索引
-- @return table: {basic=状态, advanced=状态, extra=状态}
--   状态值: 0=未通关, 1=可领取, 2=已领取, 3=需购买战令
function acJdgfVoApi:getZlState(index)
    local level = self.vo.level or 0           -- 已通关关卡
    local bp1 = self.vo.bp1 or 0               -- 进阶战令购买状态
    local bp2 = self.vo.bp2 or 0               -- 额外战令购买状态
    local bprd = self.vo.bprd or {0, 0, 0}     -- 战令奖励领取情况
    
    local result = {
        basic = 0,      -- 基础奖励状态
        advanced = 0,   -- 进阶奖励状态
        extra = 0       -- 额外奖励状态
    }
    
    -- 检查是否通关
    local isCleared = level >= index
    
    -- 1. 基础奖励（普通奖励）- 通关即可领取
    if not isCleared then
        result.basic = 0  -- 未通关
    elseif (bprd[1] or 0) >= index then
        result.basic = 2  -- 已领取
    else
        result.basic = 1  -- 可领取
    end
    
    -- 2. 进阶奖励（钻石解锁）
    if not isCleared then
        result.advanced = 0  -- 未通关
    elseif bp1 ~= 1 then
        result.advanced = 3  -- 需购买进阶战令
    elseif (bprd[2] or 0) >= index then
        result.advanced = 2  -- 已领取
    else
        result.advanced = 1  -- 可领取
    end
    
    -- 3. 额外奖励（直购解锁）
    if not isCleared then
        result.extra = 0  -- 未通关
    elseif bp2 ~= 1 then
        result.extra = 3  -- 需购买额外战令
    elseif (bprd[3] or 0) >= index then
        result.extra = 2  -- 已领取
    else
        result.extra = 1  -- 可领取
    end
    
    return result
end



-- 获取战令按钮状态
-- @param btnType: 1=一键领取, 2=钻石购买进阶奖励, 3=直购购买额外奖励
-- @return 状态值: 
--   type=1: 0=不可点击(无可领奖励), 1=可点击(有可领奖励)
--   type=2/3: 0=未购买(显示购买按钮), 1=已购买(显示已解锁)
function acJdgfVoApi:getZlBtnState(btnType)
    if btnType == 1 then
        -- 一键领取按钮：检查所有关卡是否有任何可领取的奖励
        local level = self:getLevel() or 0
        if level <= 0 then
            return 0  -- 未通关任何关卡，不可点击
        end
		
        -- 遍历所有已通关关卡，检查是否有可领取奖励
        for i = 1, level do
            local zlState = self:getZlState(i)
            -- 任何类型的奖励只要有一个可领取，就返回可点击
            if zlState.basic == 1 or zlState.advanced == 1 or zlState.extra == 1 then
                return 1  -- 有可领取奖励，可点击
            end
        end
        
        return 0  -- 没有可领取奖励，不可点击
        
    elseif btnType == 2 then
        -- 钻石购买进阶战令按钮
        local bp1 = self.vo.bp1 or 0
        return bp1 == 1 and 1 or 0  -- 1=已购买(已解锁), 0=未购买(显示购买)
        
    elseif btnType == 3 then
        -- 直购购买额外战令按钮
        local bp2 = self.vo.bp2 or 0
        return bp2 == 1 and 1 or 0  -- 1=已购买(已解锁), 0=未购买(显示购买)
        
    end
    
    return 0  -- 默认返回不可点击/未购买状态
end

-- 检查战令是否有可领取的奖励（红点提醒）
function acJdgfVoApi:hasZlReward()
    -- 【优化】直接使用一键领取按钮的状态判断
    return self:getZlBtnState(1) == 1
end

-- 检查进阶战令购买状态
function acJdgfVoApi:isAdvancedBattlePassBought()
    return (self.vo.bp1 or 0) == 1
end

-- 检查额外战令购买状态  
function acJdgfVoApi:isExtraBattlePassBought()
    return (self.vo.bp2 or 0) == 1
end

-- 获取战令奖励领取进度
-- @param rewardType: 1=基础, 2=进阶, 3=额外
function acJdgfVoApi:getZlProgress(rewardType)
    local bprd = self.vo.bprd or {0, 0, 0}
    return bprd[rewardType] or 0
end

-- 获取已通关关卡数
function acJdgfVoApi:getLevel()
    return self.vo.level or 0
end

--获得当前关卡列表 简单模式从开始取到最后一个type为1的  困难模式从type为2的开始取到最后
function acJdgfVoApi:getMapList()
	local list = {}
	local type = self:checkLevelType()
	local stageList = self:getAcCfg("stageList")
	if type == 1 then
		for k,v in pairs(stageList) do
			if v.type == 1 then
				table.insert(list, v)
			end
		end
	end
	if type == 2 then
		for k,v in pairs(stageList) do
			if v.type == 2 then
				table.insert(list, v)
			end
		end
	end
	table.sort(list, function(a,b) return a.id < b.id end)
	return list
end
function acJdgfVoApi:getCjList()
	local list = {}
	local rd = self.vo.rd or 0
	local stageList = self:getAcCfg("stageList")
	for k, v in pairs(stageList) do
		local str = v.type == 1 and getlocal("ac_jdgf_cj_title1",{k}) or getlocal("ac_jdgf_cj_title2",{k})
		list[k] = {r = v.r, type = v.type, str = str, state = self:getCjState(k), index = k}
		list[k].sort = list[k].state == 1 and 300 or list[k].state == 2 and 100 or 200
	end
	table.sort(list, function(a,b) 
		if a.sort == b.sort then
			return a.index < b.index
		end
		return a.sort > b.sort 
	end)
	return list
end

--0未完成 1可领奖 2已领奖
function acJdgfVoApi:getCjState(index)
	local rd = self.vo.rd or 0
	local level = self.vo.level or 0
	if rd >= index then
		return 2
	end
	if level >= index then
		return 1
	end
	return 0
end

function acJdgfVoApi:getPropNum(key)
    local ownNum = 0
    if self.vo and self.vo[key] then
        ownNum = self.vo[key]
    end
    return ownNum
end

--是否已经通关
function acJdgfVoApi:isDone()
	if self.vo.level and self.vo.level >= SizeOfTable(self:getAcCfg("stageList")) then
		return true
	end
	return false
end

function acJdgfVoApi:showDialog(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

    local function realSwitchSubTab()
		require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfDialog"
		local openDialog=acJdgfDialog:new()
		local acTitle =  getlocal('activity_jdgf_title')
		local tabTb = {}
		local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, acTitle, true, layerNum,nil,nil,1);
		sceneGame:addChild(vd,layerNum + 1)
    end
    self:requestInit(realSwitchSubTab)
end

function acJdgfVoApi:getPropList()
	--每关使用上限（每个道具独立）
	local pl = self:getAcCfg("pl") or 5
	-- "levelData": {--在进入关卡和结束关卡的时候会重置
    --             "total": 1,--关卡内道具总使用数量(已废弃)
    --             "pp1": 1,--道具p1使用数量 按propKey记
    --             "pp2": 2,--道具p2使用数量 按propKey记
    --             "pp3": 0,--道具p3使用数量 按propKey记
    --         },

	-- a)数量展示玩家持有量
	-- i.若未持有该道具且有剩余使用次数，则展示加号按钮，点击弹出购买弹窗
	-- ii.若持有该道具，显示拥有数量
	-- b)点击图标并滑动至道具指定类型的区域即可使用该道具
	-- i.若该道具本关使用次数已耗尽，则点击弹出tips：已达本关使用次数上限，无法使用
	local list = {}
	local propList = self:getAcCfg("propList")
	for k,v in pairs(propList) do
		local temp = G_clone(v)
		local rd = FormatItem(v.p,nil,true)[1]
		local propKey = rd.key  -- 道具key，如 "p1", "p2", "p3"
		local ownedNum = self:getPropNum(propKey)  -- 玩家实际拥有的数量
		
		-- 【修改】获取该道具的已使用次数（独立计算）
		local usedCountKey = propKey  -- 生成键名，如 "pp1", "pp2", "pp3"
		local usedCount = (self.vo.levelData and self.vo.levelData[usedCountKey]) or 0  -- 该道具已使用次数
		local remainingUses = math.max(0, pl - usedCount)  -- 该道具剩余可使用次数
		
		-- 【修改】显示数量直接取拥有数量
		rd.num = ownedNum
		
		-- 【新增】状态信息用于UI区分显示
		rd.ownedNum = ownedNum           -- 实际拥有数量
		rd.usedCount = usedCount         -- 已使用次数
		rd.remainingUses = remainingUses -- 剩余可使用次数
		rd.usageStatus = "normal"        -- 默认状态
		
		-- 判断状态
		if ownedNum == 0 and remainingUses > 0 then
			rd.usageStatus = "not_owned"     -- 未拥有道具但有剩余使用次数，显示+号
		elseif remainingUses == 0 then
			rd.usageStatus = "usage_limit"   -- 该道具达到使用上限
		end
		
		temp.rd = rd
		table.insert(list, temp)
	end
	return list
end

function acJdgfVoApi:getPlanList()
	local noLockNum= 99
    local nameList, idList = {}, {}
    local num = 2
    for k = 1, num, 1 do
		local id = 1
        local nameStr = getlocal("ac_jdgf_level_type" .. k)
		local state = 1
		-- if not state then
		-- 	id = 99
		-- 	nameStr = getlocal("armyUniform_unlock", {getlocal("heroTrial_difficulty_" .. k)})
		-- 	if k < noLockNum then
		-- 		noLockNum = k
		-- 	end
		-- end
        table.insert(nameList, nameStr)
        table.insert(idList, id)
    end
    return nameList, idList,noLockNum
end

function acJdgfVoApi:showMapDialog(layerNum,params)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfMapDialog"
	local td = acJdgfMapDialog:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
        closeCallBack = params and params.closeCallBack or nil,
		dataTb = {
			mapIndex = params and params.mapIndex or 1,
		}
	}
    td:init(initData)
end

function acJdgfVoApi:showMapSD(layerNum,params)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfMapSD"
	local td = acJdgfMapSD:new()
	local initData = {
		layerNum = layerNum + 1,
		titleStr = getlocal("xxl_fight_title",{params.mapIndex}),
		noTouch = true,
		type = "ddp",
		dataTb = {
			mapIndex = params.mapIndex,
		}
	}
	td:init(initData)
end

function acJdgfVoApi:getMapPosCfg(mapIndex)		--简单和困难共用一个配置
	local t2Sign = 0	
	local stageList = self:getAcCfg("stageList")
	for k, v in pairs(stageList) do
		if v.type == 1 then
			t2Sign = t2Sign + 1
		end
	end
	local posIndex = mapIndex
	if mapIndex > t2Sign then		--困难模式的关卡
		posIndex = mapIndex - t2Sign
	end
	return acJdgfCfg.mapPos[posIndex] or acJdgfCfg.mapPos[1]
end


function acJdgfVoApi:showCjSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfCjSD"
    local td = acJdgfCjSD:new()
    local initData = {
        layerNum = layerNum + 1,
        titleStr = getlocal("ac_jdgf_btn_cj"),
        noTouch = true,
        dataTb = {
            -- log = params.log,
        },
    }
    td:init(initData)
end

--结算界面
function acJdgfVoApi:showResultDialog(layerNum,params)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfResult"
	local td = acJdgfResult:new()
	local initData = {
		layerNum = layerNum + 1,
		width = G_SW,
		height = G_SH,
		titleStr = getlocal(""),
		-- noTouchBg = true,
        isWin = params.isWin,
        closeCallBack = params.closeCallBack,
		dataTb = params.dataTb,
		mapIndex = params.mapIndex,   -- 当前关卡
        parentDialog = params.parentDialog,        -- 父对话框引用
	}
    td:init(initData)
end

--购买弹窗
function acJdgfVoApi:buyItem(layerNum,callBack)
    local buyLimit = acJdgfVoApi:getAcCfg("bChallenge")
    local onePrice = acJdgfVoApi:getAcCfg("gem")
    local maxNum
    local proNum = playerVoApi:getGems()
    local canNum = math.floor(proNum / onePrice)

    local function gotoPayHandler()
        G_goToDialog("gb", layerNum + 1, true)
    end
    
    if canNum == 0 then 
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        return 
    end

    if buyLimit then
        maxNum = buyLimit - self.vo.f
    else
        maxNum = canNum
    end
    maxNum = maxNum > canNum and canNum or maxNum
    if maxNum <= 0 then
        G_showTipsDialog(getlocal("ac_cskf_todayBuyLimit"))
        return 
    end
    local function confirmFunc(selectNum)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jdgf then
				acJdgfVoApi:updateData(sData.data.jdgf)
				FormatItem2(sData.data.reward, true, true)
				playerVoApi:setGems(playerVoApi:getGems() - selectNum * onePrice)
				if callBack then
					callBack()
				end
            end
        end
        socketHelper:jdgf_buyct(selectNum,callback)
    end
    local params = {} -- newSmall的基础参数
    params.layerNum = layerNum + 1
    params.titleStr = " "
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = confirmFunc
    params.dataTb.item = FormatItem(acJdgfVoApi:getAcCfg("cProp"))[1]
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = FormatItem({u={{gem=onePrice,index=1}}})[1]
    params.dataTb.costItem.scale=0.4
    G_showSelectNumNewSD(params)
end

function acJdgfVoApi:showRestartDialog(layerNum,params)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfreStartSD"
	local td = acJdgfreStartSD:new()
	local initData = {
		layerNum = layerNum + 1,
		titleStr = getlocal("signAgainBtn"),
		dataTb = params.dataTb,
		mapIndex = params.mapIndex,   -- 当前关卡
        parentDialog = params.parentDialog,        -- 父对话框引用
	}
    td:init(initData)
end

--编辑方案界面
function acJdgfVoApi:showPlanEditDialog(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acJdgfZlDialog"
	local td = acJdgfZlDialog:new(layerNum)
	local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal("ac_jdgf_btn_zl"), true, layerNum)
	sceneGame:addChild(dialog, layerNum)
end

function acJdgfVoApi:setJdgfLevelType(type)
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = zoneId .. "@" .. uid .. "@" .. "jdgfLevelType" .. "@" .. self.vo.st
    CCUserDefault:sharedUserDefault():setStringForKey(key, type)
    CCUserDefault:sharedUserDefault():flush()
end

function acJdgfVoApi:getJdgfLevelType()
    local zoneId = base.curZoneID -- 服id
    local uid = playerVoApi:getUid() -- 玩家uid
    local key = zoneId .. "@" .. uid .. "@" .. "jdgfLevelType" .. "@" .. self.vo.st
    local giftNums = CCUserDefault:sharedUserDefault():getStringForKey(key)
    if giftNums ~= nil and giftNums ~= "" then
        return tonumber(giftNums)
    end
end

function acJdgfVoApi:isRewardTime(showTips)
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

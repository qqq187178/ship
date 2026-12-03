acDlftVoApi={
	
}

function acDlftVoApi:getAcVo()
	return activityVoApi:getActivityVo("dlft")
end

function acDlftVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acDlftVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acDlftVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acDlftVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo and vo.task then -- 任务奖励
		local hasReward
		for k,v in pairs(vo.acCfg.taskList) do -- 任务奖励
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 1 then -- 可领奖的
				hasReward = true
				break
			end
		end
		if hasReward == true then
			do return true end
		end
	end

	-- 有拼图碎片
    local itemCfg = self:getAcCfg("acProp")
    local itemNeedInfo = FormatItem(itemCfg)[1]
	local leftNum = acDlftVoApi:getAcItemNum(itemNeedInfo.type, itemNeedInfo.key) -- 剩余活动道具数量
	if leftNum > 0 then
		do return true end
	end

	-- 有拼图完成的奖励
	local allGet = self:checkGetFragment(true) -- 是不是获得了全部碎片
	if allGet == true then
		do return true end
	end

	-- 有礼包奖励
	local showGiftId, rewardBeginIndex = self:getFirstShowGiftId()
	if rewardBeginIndex > 0 then
		do return true end
	end

	return canReward
end

function acDlftVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acDlftVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acDlftVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 活动道具数量
function acDlftVoApi:getAcItemNum(type, key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo.itemData and vo.itemData[type.."_"..key] then
		itemNum = vo.itemData[type.."_"..key]
	end
	return itemNum
end

-- 点亮拼图奖励log
function acDlftVoApi:getRewardLog()
	local vo=self:getAcVo()
	local logData = {}
	if vo and vo.rewardLog then
		logData = vo.rewardLog
	end
	return logData
end

-- 是不是可以领取最终奖励（当期轮拼图碎片全部点亮）isAll==true 是不是全部获得  posIndex 某个位置的是不是已经获得了
function acDlftVoApi:checkGetFragment(isAll, posIndex)
	local get = false
	if isAll == true then -- 全部位置
		local lightNum = self:getLightPicNum()
		local picTotalNum = self:getAcCfg("fragments")
		if lightNum >= picTotalNum then
			get = true
		end
	elseif posIndex ~= nil then -- 某个位置
		get = self:checkGetFragmentByPos(posIndex)
	end
	return get
end

-- 已经点亮的拼图的数据
function acDlftVoApi:getPicFragmentData()
	local vo=self:getAcVo()
	local data = {}
	if vo and vo.lightPicTb then
		data = vo.lightPicTb
	end
	return data
end

-- 某个位置的拼图是否点亮
function acDlftVoApi:checkGetFragmentByPos(posIndex)
	local picKey = "c"..posIndex
	local lightTb = self:getPicFragmentData()
	local light = false
	if lightTb[picKey] and lightTb[picKey] == 1 then
		light = true
	end
	return light
end

-- 已经点亮拼图的块数
function acDlftVoApi:getLightPicNum()
	local lightTb = self:getPicFragmentData()
	local lightNum = 0
	for k, v in pairs(lightTb) do
		if v == 1 then
			lightNum = lightNum + 1
		end
	end
	return lightNum
end

-- 已经完成的轮数
function acDlftVoApi:getCurFinishRound()
	local vo=self:getAcVo()
	local roundNum = 0
	if vo and vo.roundNum then
		roundNum = vo.roundNum
	end
	return roundNum
end

-- 当前轮拼图全部点亮后应该获得的大奖
function acDlftVoApi:getCurRoundReward()
	local curFinishRoundNum = self:getCurFinishRound()
	local vo=self:getAcVo()
	local reward = {}
	if vo then
		local curRoundNum = curFinishRoundNum + 1 -- 当前是第几轮
		local turnsCfg = self:getAcCfg("turns")
		if curRoundNum <= turnsCfg then
			reward = self:getAcCfg("finishReward1")
		else
			reward = self:getAcCfg("finishReward2")
		end
	end
	return reward
end

-- 获取任务数据
function acDlftVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[k]
		local sortIdx=cfg.index
		local originIndex=k
		local taskAwardState = self:getTaskAwardState(k)
		if taskAwardState == 2 then  -- 完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acDlftVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]

		if taskData[1] >= taskCfg.value then --已经完成的
			if taskData[2] > 0 then -- 奖励已领取
				state = 2
			else
				state = 1
			end
		else -- 进度不够
			state = 0
		end
	end
	return state
end

-- 是否有任务奖励可领取
function acDlftVoApi:canReward_tab2()
	local vo=self:getAcVo()
	for k,v in pairs(vo.acCfg.taskList) do
		local taskCfg = vo.acCfg.taskList[k]
		if self:getTaskAwardState(taskCfg.index) == 1 then
			return true
		end
	end
	return false
end

-- 某个礼包的配置
function acDlftVoApi:getGiftCfg(giftId)
	if giftId ~= nil then
		return self:getAcCfg("giftList")[giftId]
	else
		return self:getAcCfg("giftList")
	end
end

-- 礼包的类型数量
function acDlftVoApi:getGiftCount()
	local giftCount = 0
	local allGift = acDlftVoApi:getGiftCfg()
	for k, v in pairs(allGift) do
		if v~= nil then
			giftCount = giftCount + 1
		end
	end
	return giftCount
end

-- 当前第一个可购买或者可领取奖励的礼包对应的id
function acDlftVoApi:getFirstShowGiftId()
	local giftId = "g1"
    local giftCount = self:getGiftCount()
	local rewardBeginIndex = -1
    for i = 1, giftCount, 1 do
        local gId = "g"..i
		if self:checkHasGiftReward(gId) == true then
			giftId = gId
			rewardBeginIndex = i
			do break end
		end

		if self:checkCanBuyByGiftId(gId) == true then
			giftId = gId
			do break end
		end
    end
	return giftId, rewardBeginIndex
end

-- 某个礼包的当前购买数据
function acDlftVoApi:getGiftDataById(giftId)
	local buyData = {
		0, -- 购买次数
		0  -- 领取奖励的次数
	}
	local vo=self:getAcVo()
	if vo and vo.giftBuyRecord and vo.giftBuyRecord[giftId] then
		buyData = vo.giftBuyRecord[giftId]
	end
	return buyData
end

-- 某个礼包是不是有可以领取的奖励
function acDlftVoApi:checkHasGiftReward(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local hasReward = false
	local buyNum = giftData[1]
	if giftCfg.buyType == 1 then
		buyNum = giftData[2]
	end
	-- 购买次数大于0 && 领取次数小于购买次数 && 购买次数不大于礼包购买次数上限
	if buyNum > 0 and giftData[2] <= giftCfg.limit and giftData[2] < giftData[1] then
		hasReward = true
	end
	return hasReward
end

-- 判断某个礼包购买次数是不是达到了上限
function acDlftVoApi:checkGetBuyLimit(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = self:getGiftCfg(giftId)
	local buyLimit = giftCfg.limit
	local curBuyNum = giftData[1] or 0
	if giftCfg.buyType == 1 then
		curBuyNum = giftData[2] or 0
	end
	local getLimit = false
	if curBuyNum >= buyLimit then
		getLimit = true
	end
	return getLimit, curBuyNum, buyLimit
end

-- 判断某个礼包是不是可以购买
function acDlftVoApi:checkCanBuyByGiftId(giftId)
	local giftData = self:getGiftDataById(giftId)
	local giftCfg = acDlftVoApi:getGiftCfg(giftId)
	local buyLimit = giftCfg.limit
	local curBuyNum = giftData[1] or 0
	if giftCfg.buyType == 1 then
		curBuyNum = giftData[2] or 0
	end
	local canBuy = false

	-- 当前购买次数大于0
	if curBuyNum > 0 then
		if curBuyNum < buyLimit then -- 买过并且有剩余的购买次数
			canBuy = true
		end
	else
		if giftCfg.preGid ~= nil then -- 有前置礼包
			-- 前置礼包的购买次数达到上限才可以购买
			if self:checkGetBuyLimit(giftCfg.preGid) == true then
				canBuy = true
			end
		else -- 没有前置礼包
			if self:checkGetBuyLimit(giftId) == false then
				canBuy = true
			end
		end
	end
	return canBuy
end

-- 刷新接口
function acDlftVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.dlft then
			acDlftVoApi:updateData(sData.data.dlft)
			if callback then
				callback()
			end
		end
	end
	socketHelper:dlft_refresh(realSwitchSubTab)
end

-- 领任务奖励
function acDlftVoApi:getTaskReward(taskIndex, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acDlftVoApi:updateData(sData.data.dlft)
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)	
			end
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_dlft_task_"..taskIndex, 1)
		end
	end
	-- 领任务奖励
	socketHelper:dlft_task(taskIndex, requestCallBack)
end

-- 点亮
function acDlftVoApi:lightPic(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acDlftVoApi:updateData(sData.data.dlft)
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)
			end
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_dlft_lightPic", 1)
		end
	end
	socketHelper:dlft_lightPic(requestCallBack)
end

-- 领取大奖
function acDlftVoApi:getSuperReward(callback)
	local rewardCfg = self:getCurRoundReward()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			FormatItem2(rewardCfg, true, true)
			acDlftVoApi:updateData(sData.data.dlft)
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_dlft_lightPic_bigReward", 1)
		end
	end
	socketHelper:dlft_getBigReward(requestCallBack)
end

-- 领取充值奖励或者钻石购买道具
function acDlftVoApi:getChargeReward(giftId, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acDlftVoApi:updateData(sData.data.dlft)
			if sData.data.rewards then
				FormatItem2(sData.data.rewards, true, true)
			end
			
			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_dlft_giftReward_"..giftId, 1)
		end
	end
	socketHelper:dlft_getChargeReward(giftId, requestCallBack)
end

-- 直购测试
function acDlftVoApi:chargeTest(giftId, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if callback then
				callback()
			end
		end
	end
	socketHelper:dlft_testCharge(giftId, requestCallBack)
end

-- 点亮拼图的奖励获取log
-- function acDlftVoApi:lightLog(callback)
-- 	local function requestCallBack(fn,data)
-- 		local ret,sData=base:checkServerData(data)
-- 		if ret==true and sData.data.list then
-- 			local tmpList = {}
-- 			-- 按时间排序
-- 			local function sortfunction(a,b)
-- 				return a[2]<b[2]
-- 			end
-- 			table.sort(tmpList, sortfunction)

-- 			if callback then
-- 				callback(tmpList)
-- 			end
-- 		end
-- 	end
-- 	socketHelper:dlft_lightLog(requestCallBack)
-- end

-- 打开主界面
function acDlftVoApi:showDialog(layerNum, refreshCallFunc)
	local acTitle = "activity_dlft_title"
	local openDialog=acDlftDialog:new()
	local tabTb ={getlocal('ac_dlft_tab1'),getlocal('ac_dlft_tab1')}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 抽奖log展示弹板
function acDlftVoApi:showLogSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acDlftLogSD"
	local td = acDlftLogSD:new()
	local titleStr = getlocal("ac_dlft_lb_logTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 520}
	td:init(params)
end

-- 奖励预览弹板
function acDlftVoApi:showRewardPreviewSD(layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acDlftRewardPreviewSD"
	local td = acDlftRewardPreviewSD:new()
	local titleStr = getlocal("ac_dlft_lb_rewardPreviewTitle")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 510}
	td:init(params)
end

-- 买礼包的界面
function acDlftVoApi:showGiftBuyDialog(layerNum, callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acDlftGiftBuyDialog"
	local openDialog=acDlftGiftBuyDialog:new(callBack)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

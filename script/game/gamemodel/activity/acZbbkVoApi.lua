acZbbkVoApi={
	curPoolId=nil, -- 当前所处的宝库id
}

function acZbbkVoApi:getAcVo()
	return activityVoApi:getActivityVo("zbbk")
end

function acZbbkVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZbbkVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZbbkVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acZbbkVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo == nil or activityVoApi:isStart(vo) == false then
		do return false end
	end

	-- 任务奖励
	local hasTaskR = self:checkHasTaskR()
	if hasTaskR == true then
		do return true end
	end

	return canReward
end

-- 活动时间的字符串
function acZbbkVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acZbbkVoApi:getAcCfg(key)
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
function acZbbkVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		if vo[key] then
			itemNum = vo[key]
		end
	end
	return itemNum
end

-- 抽奖道具的信息
function acZbbkVoApi:getDrawPropInfo()
	local proCfg = self:getAcCfg("drawProp")
	return FormatItem(proCfg)[1]
end

-- 商店折扣道具信息
function acZbbkVoApi:getShopPropInfo()
	local proCfg = self:getAcCfg("shopProp")
	return FormatItem(proCfg)[1]
end

function acZbbkVoApi:addAcItem(key, num)
	local vo=self:getAcVo()
	if vo == nil then
		do return end
	end
	local oldNum = self:getAcItemNum(key)
	if vo[key] then
		vo[key] = oldNum + num
	else
		vo[key] = num
	end
end

-- 获得抽奖道具的两个途径：循环充值 || 购买
function acZbbkVoApi:getAllTaskInfo(tid)
	local vo = self:getAcVo()
	local tInfo = {}
	for i = 1, 2, 1 do
		local taskType -- 类型
		local limitNum -- 限制次数
		local value -- 进度需求
		local price -- 价格
		local reward = self:getDrawPropInfo() -- 奖励
		local taskSch -- 任务进度
		local buyNum -- 礼包购买次数
		if i == 1 then -- 循环充值的任务
			taskType = "lc"
			value = self:getAcCfg("chargeNeed")
			taskSch = vo.chargeNum or 0

		elseif i == 2 then -- 礼包购买
			taskType = "zbbk"
			price = self:getAcCfg("price")
			limitNum = self:getAcCfg("numLimit")
			buyNum = vo.buyNum or 0
		end

		tInfo[i] = {type=taskType, limitNum=limitNum, value=value, price=price, r=reward, index=i, sch=taskSch, buyNum=buyNum}
	end

	if tid then
		return tInfo[tid]
	else
		return tInfo
	end
end

-- 判断任务奖励是否可领取 0 没完成 1 可领奖 2 完成了
function acZbbkVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local canGetRTime = 0 -- 可领取奖励的次数
	local tData = self:getAllTaskInfo(k)

	if tData.type == "lc" then
		canGetRTime = math.floor(tData.sch/tData.value)
		if canGetRTime > 0 then
			state = 1
		end
	elseif tData.type == "zbbk" then
		if tData.buyNum >= tData.limitNum then
			state = 2		
		end
	end

	return state, canGetRTime
end

-- 是不是有可以领取的任务奖励
function acZbbkVoApi:checkHasTaskR()
	local hasReward = false
	local vo=self:getAcVo()
	if vo then -- 目前只判断循环充值的任务就可以
		hasReward = (self:getTaskAwardState(1) == 1)
	end
	return hasReward
end

-- 获取触发宝库的id集合
function acZbbkVoApi:checkRandomIdTb()
	local allPoolCfg = self:getTreasureCfg()
	local idTb = {}
	for k, v in pairs(allPoolCfg) do
		if v.treasureType ~= 1 then
			table.insert(idTb, v.treasureID)
		end
	end
	return idTb
end

-- 某个商品的配置
function acZbbkVoApi:getShopItemCfg(groupId, itemId)
	if groupId and itemId then
		return self:getAcCfg("shopList")[groupId][itemId]
	end
end

-- 获取某个商品的购买次数
function acZbbkVoApi:getShopBuyNum(groupId, itemIndex)
	local curBuyNum = 0
	local vo=self:getAcVo()
	if vo and vo.shopList and vo.shopList[groupId] and vo.shopList[groupId][itemIndex] then
		curBuyNum = vo.shopList[groupId][itemIndex]
	end
	return curBuyNum
end

-- 获取某个宝库的配置 treasureID 宝库id
function acZbbkVoApi:getTreasureCfg(treasureID)
	local treasureList = self:getAcCfg("treasureList")
	if treasureID then
		local retData
		for k, v in pairs(treasureList) do
			if v.treasureID == treasureID then
				retData = v
				do break end
			end
		end
		do return retData end
	else
		return treasureList
	end
end

-- 获取限量宝库的配置信息
function acZbbkVoApi:getLimitTreasureTb()
	local retTb = {}
	local treasureList = self:getTreasureCfg()
	for k, v in pairs(treasureList) do
		if v.numLimit > 0 then
			table.insert(retTb, v)
		end
	end
	return retTb
end

-- 获取当前的抽奖进度
function acZbbkVoApi:getCurDrawSch()
	local sch = 0
	local vo=self:getAcVo()
	if vo and vo.point then
		sch = vo.point
	end
	return sch
end

-- 礼券的领取次数
function acZbbkVoApi:getShopItemGetTime(poolID)
	local vo=self:getAcVo()
	local getNum = 0
	local id = tostring(poolID)
	if vo and vo.pr and vo.pr[id] then
		getNum = vo.pr[id]
	end
	return getNum
end

-- 剩余的苗费抽奖次数
function acZbbkVoApi:getFreeDrawNum(treasureID)
	local freeNum = 0 -- 只有主题宝库有免费抽奖次数
	local treasureCfg = self:getTreasureCfg(treasureID)
	local vo=self:getAcVo()
	if vo and treasureCfg and treasureCfg.treasureType == 1 then
		freeNum = vo.freenum
	end
	return freeNum
end

-- 使用礼券的勾选状态
function acZbbkVoApi:setCoinUseFlag(flag)
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@zbbk.useCoin_"..startT
    local valueStr=flag
    CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
    CCUserDefault:sharedUserDefault():flush()
end

function acZbbkVoApi:getCoinUseFlag()
	local vo = self:getAcVo()
	local startT = 0
	if vo and vo.st then
		startT = vo.st
	end

	local key=base.curZoneID.."@"..playerVoApi:getUid().."@zbbk.useCoin_"..startT
	local valueStr=CCUserDefault:sharedUserDefault():getStringForKey(key)
	local useFlag = 1
	if valueStr and valueStr~="" and tonumber(valueStr)==0 then
		useFlag = 0
	end
	return useFlag
end

-- 获取某种限量触发宝库的剩余数量
function acZbbkVoApi:getTreasureLeftNum(treasureID)
	local leftN
	local vo = self:getAcVo()
	if vo and vo.leftNumTb then
		for k, v in pairs(vo.leftNumTb) do
			if v[1] == treasureID then
				leftN = v[2]
				do break end
			end
		end
	end
	return leftN
end

-- 刷新接口
function acZbbkVoApi:requestInitData(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.zbbk then
			self:updateData(sData.data.zbbk)
			if callback then
				callback()
			end
		end
	end
	socketHelper:zbbk_refresh(reqCallBack)
end

-- 抽奖 drawNum 抽奖次数
function acZbbkVoApi:draw(drawNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.zbbk)

			if callback then
				callback(sData.data.zbbk)
			end
			-- 打点 主题宝库抽抽奖
			G_dadian2("ac_zbbk_draw", drawNum)
		end
	end
	socketHelper:zbbk_draw(drawNum, requestCallBack)
end

-- 返场宝库抽奖
function acZbbkVoApi:drawOther(poolID, drawNum, callback, cfgPoolId)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.zbbk)

			if callback then
				callback(sData.data.zbbk)
			end
			-- 打点 返厂宝库抽抽奖
			G_dadian2("ac_zbbk_drawOther_"..cfgPoolId, drawNum)
		end
	end
	socketHelper:zbbk_drawOther(poolID, drawNum, requestCallBack)
end

-- 购买抽奖道具  isDraw 抽奖道具
function acZbbkVoApi:buyProp(buyNum, buyCallFunc, isDraw)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.zbbk.reward then
				FormatItem2(sData.data.zbbk.reward, true, true)
			end

			self:updateData(sData.data.zbbk)
			
			if buyCallFunc then
				buyCallFunc()
			end		
			-- 打点 购买道具
			G_dadian2("ac_zbbk_buyDrawItem", buyNum)
		end
	end
	socketHelper:zbbk_buyProp(buyNum, requestCallBack)
end

-- 获取宝库列表
function acZbbkVoApi:getPoolList(getCallFunc)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.zbbk)
			if getCallFunc then
				getCallFunc(sData.data)
			end
		end
	end
	socketHelper:zbbk_poolList(requestCallBack)
end

-- 购买商店道具
function acZbbkVoApi:buyShopItem(groupIndex, itemIndex, buyNum, callBack, useCoin)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.zbbk and sData.data.zbbk.reward then
				FormatItem2(sData.data.zbbk.reward, true, true)
			end

			self:updateData(sData.data.zbbk)
			
			if callBack then
				callBack()
			end		
			-- 打点 购买道具
			G_dadian2("ac_zbbk_buyShopItem_"..groupIndex.."_"..itemIndex, buyNum)
		end
	end
	socketHelper:zbbk_shop(buyNum, groupIndex, itemIndex, requestCallBack, useCoin)
end

-- 领任务奖励 getNum 领奖次数
function acZbbkVoApi:getTaskReward(getNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.zbbk.reward then
				FormatItem2(sData.data.zbbk.reward, true, true)
			end
			self:updateData(sData.data.zbbk)
			if callback then
				callback()
			end
			-- 打点 任务奖励
			G_dadian2("ac_zbbk_taskReward", getNum)
		end
	end
	socketHelper:zbbk_task(requestCallBack)
end

-- 获取抽奖记录
function acZbbkVoApi:getDrawRecord(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and callback then
			callback(sData.data.zbbk.report)
		end
	end
	socketHelper:zbbk_drawRecord(requestCallBack)
end

-- 领兑换券奖励
function acZbbkVoApi:getShopReward(poolId, callback, getNum)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.zbbk.reward then
				FormatItem2(sData.data.zbbk.reward, true, true)
			end
			self:updateData(sData.data.zbbk)
			if callback then
				callback()
			end
			-- 打点 领礼券奖励
			G_dadian2("ac_zbbk_shopItemReward", getNum)
		end
	end
	socketHelper:zbbk_getShopItem(poolId, requestCallBack)
end

-- 活动主界面
function acZbbkVoApi:showDialog(layerNum, poolInfo)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkDialog"
	local openDialog=acZbbkDialog:new(poolInfo)
	local tabTb ={getlocal("ac_zbbk_tab1"), getlocal("ac_zbbk_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 任务弹板
function acZbbkVoApi:showGetTaskSD(layerNum, confirmCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkTaskSD"
	local td = acZbbkTaskSD:new()
	local titleStr = getlocal("ac_nqct_lb9")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 630, noTouch=true, dataTb={confirmFun=confirmCallBack}}
	td:init(params)
end

-- 切换宝库的弹板
function acZbbkVoApi:showSwitchPoolSD(layerNum, confirmCallBack, selfPoolList, allPoolList, curSelectID)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkSwitchPoolSD"
	local td = acZbbkSwitchPoolSD:new(selfPoolList, allPoolList, curSelectID)
	local titleStr = getlocal("ac_zbbk_lbSelectPool")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 630, noTouch=true, dataTb={confirmFun=confirmCallBack}}
	td:init(params)
end

-- 装扮宝库奖励预览弹板
function acZbbkVoApi:showRewardPreSD(layerNum, treasureID, callFun, withoutBtn, poolData)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkRewardPreSD"
	local td = acZbbkRewardPreSD:new(treasureID, withoutBtn, poolData)
	local titleStr = getlocal("ac_zbbk_lbPoolTitle1")
	local vo = self:getAcVo()
	if vo and vo.appear > 1 then
		titleStr = getlocal("ac_zbbk_lbPoolTitle1_v"..vo.appear)
	end
	local poolCfg = self:getTreasureCfg(treasureID)
	if poolCfg.treasureType ~= 1 then
		titleStr = getlocal("ac_zbbk_lbPoolTitle2")
	end
	local height = 600
	if withoutBtn == true then
		height = 550
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = height, noTouch=true, dataTb={confirmFun=callFun}}
	td:init(params)
end

-- 我的宝库弹板
function acZbbkVoApi:showPoolListSD(layerNum, changePoolCallFunc, tabIndex, poolData, closeCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkPoolListSD"
	local td = acZbbkPoolListSD:new(tabIndex, poolData)
	local titleStr = getlocal("ac_zbbk_lbPoolTitle3")
	local height = 650
	local params = {layerNum = layerNum, closeCallBack=closeCallBack, titleStr = titleStr, width = 540, height = height, noTouch=true, dataTb={confirmFun=changePoolCallFunc}}
	td:init(params)
end

-- 抽奖记录弹板
function acZbbkVoApi:showDrawRecordSD(layerNum, recordSData)
	local record={}
	for k,v in pairs(recordSData) do
		local reward = {} -- 奖励
		local tempR = v[2]
		for kk, vv in pairs(tempR) do
			local tempR = FormatItem(vv)[1]	
			table.insert(reward, tempR)
		end
		
		local drawNum = v[3] -- 抽奖次数

		local color = {G_ColorWhite}
		local titleStr = getlocal("ac_zbbk_btnExplore", {drawNum})
		table.insert(record,{award=reward,desc=titleStr,time=v[1],colorTb=color})
	end
	local function confirmHandler()
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
	acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,layerNum,confirmHandler,true,10)
end

-- 商店选择购买数量的弹板
function acZbbkVoApi:showSelectNumSD(layerNum, groupId, itemIndex, maxBuyNum, selectCallBack, shopItemCfg, usePropFlag, shopProp, shopPropNum, checkStr)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkSelectNumSD"
	local shopCfg = shopItemCfg or self:getShopItemCfg(groupId, itemIndex)
	local td = acZbbkSelectNumSD:new()
	local titleStr = getlocal("tender_select_num_title")
	local btnInfo = {str=getlocal("confirm")}
	local height = 510
	if shopCfg.isBulk == 0 then
		height = 510-125
	end
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = height, noTouch=true, dataTb={checkStr = checkStr, usePropFlag=usePropFlag, shopProp=shopProp, shopPropNum=shopPropNum, selectMax=maxBuyNum, selectMin=1, btn=btnInfo, shopCfg=shopCfg, confirmFunc=selectCallBack}}
	td:init(params)
end

-- 返还道具的弹板
function acZbbkVoApi:showRetSD(layerNum, closeCallFunc, num)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acZbbkRetItemSD"
	local td = acZbbkRetItemSD:new(num)
	local titleStr = getlocal("ac_zbbk_lbPoolClose")
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 270, noTouch=true, dataTb={confirmFun=closeCallFunc}}
	td:init(params)
end
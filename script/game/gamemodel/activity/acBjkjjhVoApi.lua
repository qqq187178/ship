acBjkjjhVoApi={
	
}

function acBjkjjhVoApi:getAcVo()
	return activityVoApi:getActivityVo("kjjh")
end

function acBjkjjhVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBjkjjhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBjkjjhVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acBjkjjhVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	-- 有礼包奖励
	local hasChargeR = self:checkHasGiftR()
	if hasChargeR == true then
		do return true end
	end
	-- 任务奖励
	local hasTaskR = self:checkHasTaskR()
	if hasTaskR == true then
		do return true end
	end
	-- 累充奖励
	local hasChargeR = self:checkHasChargeR()
	if hasChargeR == true then
		do return true end
	end
	return canReward
end

-- 活动时间的字符串
function acBjkjjhVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acBjkjjhVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 活动buff配置
function acBjkjjhVoApi:getBuffInfo(buffID)
	if buffID then
		local buffTb = self:getAcCfg("buffList")
		for k, v in pairs(buffTb) do
			if buffID == v.buffID then
				return v
			end
		end
	else
		return self:getAcCfg("buffList")
	end
end

function acBjkjjhVoApi:getAcPropCfg(propKey)
	local pCfg = self:getAcCfg("propList")
	local retInfo
	if pCfg and propKey then
		for k, v in pairs(pCfg) do
			local itemInfo = FormatItem(v.p)[1]
			if itemInfo.key == propKey then
				retInfo = v
				retInfo.timeDecrease = v.reduce
				do break end
			end
		end
	end
	if retInfo ~= nil then
		retInfo.name = "ac_kjjh_"..propKey.."_name"
		retInfo.description = "ac_kjjh_"..propKey.."_desc"
		retInfo.icon = "ac_kjjh_icon_"..propKey..".png"
		if propKey == "k2" or propKey == "k3" or propKey == "k4" or propKey == "k5" then
			retInfo.icon = "tendTechSpeedUp.png"
		end
	end

	return retInfo
end

-- 活动道具数量
function acBjkjjhVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo and vo[key] then
		itemNum = vo[key]
	end
	return itemNum
end

-- 某个商品的折扣值和当前价格
function acBjkjjhVoApi:getDiscountNumAndPrice(index)
	local discount = 0
	local chargeFlag = self:hasCharge()
	local shopCfg = self:getShopItemCfg(index)
	local price = shopCfg.price
	if chargeFlag == true then
		discount = shopCfg.showRate
		price = shopCfg.price * (1-discount)
	end
	return discount, price
end

-- 是不是充值过
function acBjkjjhVoApi:hasCharge()
	local flag = false
	local giftData = self:getGiftData()
	if giftData[1] and giftData[1] > 0 then
		flag = true
	end
	return flag
end

function acBjkjjhVoApi:addAcItem(key, num)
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

-- 某个礼包的当前购买数据
function acBjkjjhVoApi:getGiftData()
	local buyData = {
		0, -- 购买次数
		0  -- 领取奖励的次数
	}

	local vo=self:getAcVo()
	if vo and vo.buyRecord and vo.buyRecord[1] then
		buyData = vo.buyRecord[1]
	end
	return buyData
end

-- 判断礼包是不是有可以领取的奖励
function acBjkjjhVoApi:checkHasGiftR()
	local giftData = self:getGiftData()
	local hasReward = false
	local buyNum = giftData[1] -- 已经购买的次数
	local getRewardNum = giftData[2] -- 已经领取奖励的次数
	if buyNum > 0 and buyNum > getRewardNum then
		hasReward = true
	end

	return hasReward
end

-- 判断礼包是不是可以购买
function acBjkjjhVoApi:checkCanBuy()
	local giftData = self:getGiftData()
	local canBuy = false
	local buyNum = giftData[1] -- 已经购买的次数
	local getRewardNum = giftData[2] -- 已经领取奖励的次数
	if getRewardNum >= buyNum then
		canBuy = true
	end
	return canBuy
end

-- 判断某个道具是不是可以额外获得
function acBjkjjhVoApi:checkCanAddNum(type, key)
	local canAdd = false
	local addNum = 0
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local b2Cfg = self:getBuffInfo("b2")
		local rTb = FormatItem(b2Cfg.propAdd)
		for k, v in pairs(rTb) do
			if key == v.key and type == v.type then
				canAdd = true
				addNum = b2Cfg.value
				do break end
			end
		end			
	end

	return canAdd, addNum
end

-- 判断某个补给舰任务是不是需要特殊处理
function acBjkjjhVoApi:checkNeedDeal(taskId)
	local tenTaskIdTb = self:getAcCfg("showMission")
	local needFlag = false
	for k, v in pairs(tenTaskIdTb) do
		if v == taskId then
			needFlag = true
			do break end
		end
	end
	return needFlag
end

-- 累计充值的进度
function acBjkjjhVoApi:getTotalChargeValue()
	local vo = self:getAcVo()
	local sumGems = 0
	if vo and vo.totalGem then
		sumGems = vo.totalGem
	end
	return sumGems
end

function acBjkjjhVoApi:getChargeInfo()
	local vo = self:getAcVo()
	local chargeInfo = {}
	if vo and vo.charge then
		chargeInfo = vo.charge
	end
	return chargeInfo
end

-- 判断是不是有充值任务的奖励可以领取
function acBjkjjhVoApi:checkHasChargeR()
	local hasChargeR = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local chargeCfg = self:getAcCfg("chargeList")
		local chargeInfo = self:getChargeInfo()
		local rechargeValue = self:getTotalChargeValue()
		for k, v in pairs(chargeInfo) do
			local singleCfg = chargeCfg[k]
			if v[2] <= 0 and rechargeValue >= singleCfg.value then
				hasChargeR = true
				do break end
			end
		end
	end	
	return hasChargeR
end

-- 某个任务的配置
function acBjkjjhVoApi:getTaskCfg(k)
	local vo=self:getAcVo()
	local cfg = {}
	if vo and vo.acCfg and vo.acCfg.missionList then
		cfg = vo.acCfg.missionList[k]
	end
	return cfg
end

-- 任务数据
function acBjkjjhVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	if vo then
		for k,v in pairs(vo.acCfg.missionList) do
			local cfg=v
			local info=self:getTaskSData(k)
			local sortIdx=cfg.index
			local originIndex=k
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 2 then  -- 完成的
				sortIdx=cfg.index+10000
			elseif taskAwardState == 1 then -- 可领奖的
				sortIdx=cfg.index+10
			else -- 没完成的
				sortIdx=cfg.index+1000
			end
			table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx, originIndex=originIndex})
		end
	
		local function sortFun(a,b)
			return a.sortIdx<b.sortIdx
		end
		table.sort(tb, sortFun)
	end
	return tb
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acBjkjjhVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local taskData = self:getTaskSData(k)
	local taskCfg = self:getTaskCfg(k)

	if taskData[2] == 1 then -- 领过奖励了
		state = 2
	else
		if taskData[1] >= taskCfg.value then -- 可领奖
			state = 1
		else -- 没完成
			state = 0
		end
	end
	return state
end

-- 某个任务的服务器数据
function acBjkjjhVoApi:getTaskSData(k)
	local sData = {0, 0}
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		sData = vo.task[k]
	end
	return sData
end

-- 是不是有可以领取的任务奖励
function acBjkjjhVoApi:checkHasTaskR()
	local hasReward = false
	local vo=self:getAcVo()
	if vo then
		for k,v in pairs(vo.acCfg.missionList) do
			local taskAwardState = self:getTaskAwardState(k)
			if taskAwardState == 1 then
				hasReward = true
				do break end
			end
		end
	end
	return hasReward
end

-- 某个商品的配置
function acBjkjjhVoApi:getShopItemCfg(itemId, isAll)
	if itemId ~= nil then
		return self:getAcCfg("shopList")[itemId]
	elseif isAll == true then
		return self:getAcCfg("shopList")
	end
end

-- 刷新接口
function acBjkjjhVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.kjjh then
			self:updateData(sData.data.kjjh)
			if callback then
				callback()
			end
		end
	end
	socketHelper:bjkjjh_refresh(realSwitchSubTab)
end

-- 钻石购买道具
function acBjkjjhVoApi:buyR(itemId, num, callback, totalCost)
	local shopItemCfg = self:getShopItemCfg(itemId)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.kjjh)
			if sData.data.kjjh and sData.data.kjjh.reward then
				FormatItem2(sData.data.kjjh.reward, true, true)
			end

			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_bjkjjh_shop_"..itemId, num)
		end
	end
	socketHelper:bjkjjh_shop(itemId, num, requestCallBack)
end

-- 领直购礼包奖励
function acBjkjjhVoApi:getChargeR(callback, idx)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.kjjh)
			if sData.data.kjjh and sData.data.kjjh.reward then
				FormatItem2(sData.data.kjjh.reward, true, true)
			end

			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_bjkjjh_chargeReward", 1)
		end
	end
	socketHelper:bjkjjh_getChargeReward(requestCallBack, idx)
end

-- 领任务奖励 taskType == 0 普通任务 taskType == 1 累计充值任务
function acBjkjjhVoApi:getTaskReward(taskId, taskType, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.kjjh)
			if sData.data.kjjh and sData.data.kjjh.reward then
				FormatItem2(sData.data.kjjh.reward, true, true)
			end

			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("ac_bjkjjh_taskReward_"..taskType.."_"..taskId, 1)
		end
	end
	socketHelper:bjkjjh_getTaskReward(requestCallBack, taskId, taskType)
end

-- 直购测试
function acBjkjjhVoApi:chargeTest(product_name, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
			if callback then
				callback()
			end
		end
	end
	socketHelper:bjkjjh_testCharge(product_name, requestCallBack)
end

-- 活动主界面
function acBjkjjhVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acBjkjjhDialog"
	local openDialog=acBjkjjhDialog:new()
	local tabTb ={getlocal("ac_kjjh_tab1"), getlocal("ac_kjjh_tab2"), getlocal("ac_kjjh_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end
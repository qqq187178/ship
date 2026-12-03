acYzrqVoApi={
	
}

function acYzrqVoApi:getAcVo()
	return activityVoApi:getActivityVo("yzrq")
end

function acYzrqVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYzrqVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acYzrqVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acYzrqVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	if self:getPriRewardStatus() == 1 then -- 是不是有特权奖励可领取
		canReward = true
	end

	return canReward
end

-- 活动时间的字符串
function acYzrqVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acYzrqVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 活动代币配置
function acYzrqVoApi:getAcPropInfo()
	return FormatItem(self:getAcCfg("shopitem"))[1]
end

-- 当前的活动道具数量
function acYzrqVoApi:getCurPNum()
	local vo=self:getAcVo()
	local acProp = self:getAcPropInfo()
	local pNum = 0
	if vo and vo[acProp.key] then
		pNum = vo[acProp.key]
	end
	return pNum
end

-- 商品兑换的数量
function acYzrqVoApi:getExchangeNum(shopIndex)
	local vo=self:getAcVo()
	if vo and vo.shop then
		if shopIndex then
			return vo.shop["i"..shopIndex] or 0
		else
			return vo.shop
		end
	end
	if shopIndex then
		return 0
	else
		return {}
	end

end

-- 获取某商品的剩余兑换数量
function acYzrqVoApi:getShopLeftNum(shopIndex)
	local curBuyNum = self:getExchangeNum(shopIndex)
	local leftNum
	local shopCfg = self:getAcCfg("shopList")[shopIndex]
	if shopCfg.limit then
		leftNum = math.max(0, shopCfg.limit - curBuyNum)
	end
	return leftNum
end

-- 当前已经充值的额度
function acYzrqVoApi:getChargeSche()
	local chargeNum = 0
	local vo=self:getAcVo()
	if vo and vo.vip then
		chargeNum = vo.vip[1] or 0
	end
	return chargeNum
end

-- 特权解锁没
function acYzrqVoApi:checkPriUnlock()
	local needSch = self:getAcCfg("Amount")
	local curSch = self:getChargeSche()
	if curSch >= needSch then
		return true
	else
		return false
	end
end

-- 特权奖励状态 0 进度不够 1 可领奖 2 已领奖
function acYzrqVoApi:getPriRewardStatus()
	local vo=self:getAcVo()

	local status = 0
	local needSch = self:getAcCfg("Amount")
	local curSch = self:getChargeSche()
	local rFlag = 0 -- 0 未领取 1 已领取
	if vo and vo.vip then
		rFlag = vo.vip[2] or 0
	end
	if curSch >= needSch then
		if rFlag == 0 then
			status = 1
		else
			status = 2
		end
	end
	return status
end

-- 刷新接口
function acYzrqVoApi:requestInitData(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.yzrq then
			self:updateData(sData.data.yzrq)
			if callback then
				callback()
			end
		end
	end
	socketHelper:yzrq_refresh(reqCallBack)
end

-- 领特权奖励
function acYzrqVoApi:getPriReward(callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if sData.data.yzrq then
				self:updateData(sData.data.yzrq)
			end
			if callback then
				callback()
			end
		end
	end
	socketHelper:yzrq_priReward(reqCallBack)
end

-- 兑换物品
function acYzrqVoApi:exchangeItem(callback, idx, num)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if sData.data.yzrq then
				self:updateData(sData.data.yzrq)
			end

			if callback then
				callback()
			end

			-- 打点
			G_dadian2("ac_yzrq_exchange_"..idx, num)
		end
	end
	socketHelper:yzrq_exchange(reqCallBack, idx, num)
end

-- 领情报站奖励
function acYzrqVoApi:getReward(callback, idx)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
			if sData.data.yzrq then
				self:updateData(sData.data.yzrq)
			end

			if sData.data.infostation~=nil then
            	infoStationVoApi:initData(sData.data.infostation)
            end

			if callback then
				callback()
			end
		end
	end
	socketHelper:yzrq_getrwd(reqCallBack, idx)
end

-- 活动主界面
function acYzrqVoApi:showDialog(layerNum)
	local acVo = self:getAcVo()
	if self:getAcCfg("levelLimit") and playerVoApi:getPlayerLevel() < self:getAcCfg("levelLimit") then
		G_showTipsDialog(getlocal("exchangeGrade", {self:getAcCfg("levelLimit")}))
		do return end
	end
	local acTitle="activity_yzrq_title"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYzrqDialog"
	local openDialog=acYzrqDialog:new()
	local tabTb = {}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 特权展示界面
function acYzrqVoApi:showPriDialog(layerNum, getRCallBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYzrqPriDialog"
	local openDialog=acYzrqPriDialog:new(gid, getRCallBack)
	local tabTb ={}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 选择兑换数量弹板
function acYzrqVoApi:showExchangeSD(layerNum, selectCallBack, costProp, gainItem, price, shopIndex, maxCanBuyNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acYzrqExchangeSD"
    local td = acYzrqExchangeSD:new(selectCallBack, costProp, gainItem, price)
    local params = {layerNum = layerNum, titleStr = getlocal("tender_select_num_title"), width = 540, height = 512, noTouch = true, maxCanBuyNum=maxCanBuyNum, shopIndex=shopIndex, exchangeType="yzrq", dataTb={}}
    params.btnStr = getlocal("code_gift")
	td:init(params)
end

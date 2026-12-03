acCskfVoApi={
	
}

function acCskfVoApi:getAcVo()
	return activityVoApi:getActivityVo("cskf")
end

function acCskfVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCskfVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acCskfVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acCskfVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end

	return canReward
end

-- 活动时间的字符串
function acCskfVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acCskfVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 当前的商店代币数量
function acCskfVoApi:getShopCoinNum()
	local shopProp = self:getShopPropInfo()
	local vo=self:getAcVo()
	local coinNum = 0
	if vo and vo[shopProp.key] then
		coinNum = vo[shopProp.key]
	end
	return coinNum
end

-- 当前已经累计获得的VIP点数
function acCskfVoApi:getCurVP()
	local vo=self:getAcVo()
	local vipPoint = 0
	if vo and vo.vp then
		vipPoint = vo.vp
	end
	return vipPoint
end

-- 当前已经达到的积分倍率的对应配置的下标
function acCskfVoApi:getRateIndex()
	local rateIndex = 0
	local curVP = self:getCurVP()
	local multiple, vip = self:getRateCfg()
	for k, v in pairs(vip) do
		if curVP >= v then
			rateIndex = rateIndex + 1
		end
	end

	return rateIndex
end

-- 积分倍率已经对应需要的VIP点数
function acCskfVoApi:getRateCfg(rateIndex)
	if rateIndex then
		return self:getAcCfg("multiple")[rateIndex], self:getAcCfg("vip")[rateIndex]
	else
		return self:getAcCfg("multiple"), self:getAcCfg("vip")
	end
end

-- 当日已经购买道具的次数
function acCskfVoApi:getPropBuyNum()
	local curBuyNum = 0
	local buyLimit = self:getAcCfg("dnum")
	local vo=self:getAcVo()
	if vo.dts == 0 or G_isToday(vo.dts) == false then -- 跨天或者没买过
		curBuyNum = 0
	else
		if vo and vo.dnum then
			curBuyNum = vo.dnum
		end
	end
	return curBuyNum, buyLimit
end

function acCskfVoApi:getDrawPropInfo()
	local proCfg = self:getAcCfg("Uitem")
	return FormatItem(proCfg)[1]
end

function acCskfVoApi:getAcItemNum(key)
	local vo=self:getAcVo()
	local itemNum = 0
	if vo then
		if vo[key] then
			itemNum = vo[key]
		end
	end
	return itemNum
end

function acCskfVoApi:addAcItem(key, num)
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

function acCskfVoApi:getShopBuyNum(itemIndex)
	local curBuyNum = 0
	local vo=self:getAcVo()
	if vo and vo.shopList and vo.shopList["i"..itemIndex] then
		curBuyNum = vo.shopList["i"..itemIndex]
	end
	return curBuyNum
end

-- 商店消耗道具信息
function acCskfVoApi:getShopPropInfo()
	local proCfg = self:getAcCfg("Sitem")
	return FormatItem(proCfg)[1]
end

-- 刷新接口
function acCskfVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.cskf then
			self:updateData(sData.data.cskf)
			if callback then
				callback()
			end
		end
	end
	socketHelper:cskf_refresh(realSwitchSubTab)
end

-- 选择道具
function acCskfVoApi:buyItem_SP(itemIndex, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			-- if sData.data.cskf and sData.data.cskf.reward then
			-- 	FormatItem2(sData.data.cskf.reward, true, true)
			-- end
			
			self:updateData(sData.data.cskf)

			if callback then
				callback(sData.data.cskf)
			end
		end
	end
	socketHelper:cskf_selectItem(itemIndex, requestCallBack)
end

-- 抽奖
function acCskfVoApi:draw(drawNum, callback, drawIndex)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then

			-- if sData.data.cskf and sData.data.cskf.reward then
			-- 	FormatItem2(sData.data.cskf.reward, true, true)
			-- end

			self:updateData(sData.data.cskf)

			if callback then
				callback(sData.data.cskf)
			end
			-- 打点 抽奖
			if drawNum > 1 then -- 十连次数
				G_dadian2("ac_cskf_draw_ten", 1)
			else -- 单抽次数
				G_dadian2("ac_cskf_draw_one", 1)
			end
		end
	end
	socketHelper:cskf_draw(drawNum, requestCallBack, drawIndex)
end

-- 购买抽奖道具
function acCskfVoApi:buyProp(buyNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.cskf and sData.data.cskf.reward then
				FormatItem2(sData.data.cskf.reward, true, true)
			end

			local price = self:getAcCfg("price")
			-- 更新钻石数量
			local totalCost = buyNum * price
            playerVoApi:setGems(playerVoApi:getGems()-totalCost)

			self:updateData(sData.data.cskf)

			if callback then
				callback()
			end

			-- 打点 买道具
			G_dadian2("ac_cskf_buyProp", buyNum)
		end
	end
	socketHelper:cskf_buyAcProp(buyNum, requestCallBack)
end

-- 商店兑换
function acCskfVoApi:buyShopItem(idx, exchangeNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			if sData.data.cskf and sData.data.cskf.reward then
				FormatItem2(sData.data.cskf.reward, true, true)
			end

			self:updateData(sData.data.cskf)

			if callback then
				callback()
			end

			-- 打点 买道具
			G_dadian2("ac_cskf_exchange_"..idx, exchangeNum)
		end
	end
	socketHelper:cskf_shop(idx, exchangeNum, requestCallBack)
end

-- 用来判断某个大奖是不是已经买过
function acCskfVoApi:getBuyInfo_SP()
	local vo = acCskfVoApi:getAcVo()
    local curBuyInfo = vo.otb or {}
	local retTb = {}
	for k, v in pairs(curBuyInfo) do
		retTb["s"..v] = 1
	end
	return retTb
end

-- 抽奖记录
function acCskfVoApi:getDrawRecord(callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.log and callback then
			callback(sData.data.log)
		end
	end
	socketHelper:cskf_drawRecord(requestCallBack)
end

-- 活动主界面
function acCskfVoApi:showDialog(layerNum, refreshCallFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acCskfDialog"
	local openDialog=acCskfDialog:new()
	local tabTb={getlocal("ac_cskf_tab1"), getlocal("ac_cskf_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, "", true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

-- 抽奖记录弹板
function acCskfVoApi:showDrawRecordSD(layerNum, recordSData)
	local record={}
	for k,v in pairs(recordSData) do
		local reward = FormatItem(v[3]) -- 奖励
		-- local tempR = v[2]
		-- for kk, vv in pairs(tempR) do
		-- 	local tempR = FormatItem(vv)[1]	
		-- 	table.insert(reward, tempR)
		-- end
		
		local drawNum = v[2] -- 抽奖次数
		local addScore = v[5] -- 获得积分

		local color = {G_ColorWhite}
		local titleStr = getlocal("ac_cskf_lbLog1", {addScore})
		if drawNum > 1 then
			titleStr = getlocal("ac_cskf_lbLog2", {addScore})
		end
		table.insert(record,{award=reward,desc=titleStr,time=v[4],colorTb=color})
	end
	local function confirmHandler()
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
	acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(540, 758),CCRect(130, 50, 1, 1),getlocal("ac_lpbx_record_title"),record,false,layerNum,confirmHandler,true,20)
end
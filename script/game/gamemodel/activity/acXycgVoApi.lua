acXycgVoApi={
	
}

function acXycgVoApi:getAcVo()
	return activityVoApi:getActivityVo("xycg")
end

function acXycgVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXycgVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXycgVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acXycgVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	-- 宝箱奖励
	if self:checkHasTab1R() == true then
		do return true end
	end
	return canReward
end

-- 判断是否有宝箱奖励可以领取
function acXycgVoApi:checkHasTab1R()
	local typeNum = self:getGiftTypeNum()
	local centerShowIndex = 1 -- 中心位置展示的是那个类型的礼包
	local hasChargeR = false
	for i = 1, typeNum, 1 do
		if self:checkHasGiftR(i) == true then
			hasChargeR = true
			centerShowIndex = i
			do break end
		end
	end
	return hasChargeR, centerShowIndex
end

-- 活动时间的字符串
function acXycgVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 活动配置
function acXycgVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acXycgVoApi:getGiftTypeNum()
	return #self:getAcCfg("giftList")
end

-- 商店代币的配置
function acXycgVoApi:getCoinInfo()
	return FormatItem(self:getAcCfg("shopProp"))[1]
end

-- 商店代币数量
function acXycgVoApi:getCoinNum()
	local num = 0
	local vo=self:getAcVo()
	if vo and vo.p1 then
		num = vo.p1
	end
	return num
end

-- 商店的配置
function acXycgVoApi:getShopCfg(shopIndex)
	local allShopCfg = self:getAcCfg("shopList")
	if shopIndex then
		return allShopCfg[shopIndex]
	else
		return allShopCfg
	end
end

-- 获取某个商品的购买数量
function acXycgVoApi:getShopBuyInfo(shopIndex)
	local vo=self:getAcVo()
	local shopSData = vo.shop or {}
	local buyNum = 0
	if shopData and shopData["s"..shopIndex] then
		buyNum = shopData["s"..shopIndex]
	end
	return buyNum
end

-- 商品的数据
function acXycgVoApi:getShopInfo()
	local shopData = {}
	local allShopCfg=self:getShopCfg()
	local shopNum = #allShopCfg
	for i = 1, shopNum, 1 do
		local shopCfg = allShopCfg[i]
		local buyNum = self:getShopBuyInfo(i)
		local sortIndex = shopCfg.index
		if shopCfg.limit and buyNum >= shopCfg.limit then
			sortIndex = shopCfg.index + 10000
		end
		local data = {
			cfg = shopCfg,
			buyNum = buyNum,
			sortIdx = sortIndex
		}
		table.insert(shopData, data)
	end
	local function sortFunc(a,b)
		if a and b and a.sortIdx and b.sortIdx then
			return a.sortIdx<b.sortIdx
		end
	end
	table.sort(shopData,sortFunc)
	
	return shopData
end

-- 某个礼包是不是有可以领取的奖励
function acXycgVoApi:checkHasGiftR(giftIndex)
	local hasReward = false
	local giftData = self:getGiftDataById(giftIndex)
	if giftData and giftData[2] > 0 and giftData[3] == 1 then
		hasReward = true
	end
	return hasReward
end

-- 某个礼包的当前购买数据
function acXycgVoApi:getGiftDataById(giftIndex)
	local buyData = {
		1, -- 当前可以购买的礼包
		0, -- 购买次数
		0  -- 是否可以领取 1 可 0 不可
	}
	local vo=self:getAcVo()
	local giftKey = "i"..giftIndex
	if vo and vo.zg and next(vo.zg) and vo.zg[giftKey] and self:isToday() == true then
		buyData = vo.zg[giftKey]
	end
	return buyData
end

-- 某个商品的购买数量、限购数量
function acXycgVoApi:getShopBuyInfo(shopIdx)
	local curBuyNum = 0
	local shopCfg = self:getAcCfg("shopList")[shopIdx]
	local buyLimit = shopCfg.limit
	local vo=self:getAcVo()

	if vo and vo.shop and next(vo.shop) and vo.shop["s"..shopIdx] then
		curBuyNum = vo.shop["s"..shopIdx]
	end
	return curBuyNum, buyLimit
end

-- 直购领奖
function acXycgVoApi:getGiftR(giftType, callback, subGiftIndex)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.xycg then
			self:updateData(sData.data.xycg)
			if sData.data.xycg.rewards then
				FormatItem2(sData.data.xycg.rewards, true, true)
			end
			if callback then
				callback()
			end

			G_dadian2("ac_xycg_giftR_"..giftType.."_"..subGiftIndex,1)

		end
	end
	socketHelper:xycg_getChargeR(giftType, reqCallBack)
end

-- 购买商品
function acXycgVoApi:exchangeItem(itemId, itemNum, callback)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.xycg then
			self:updateData(sData.data.xycg)
			if sData.data.xycg.rewards then
				FormatItem2(sData.data.xycg.rewards, true, true)
			end
			if callback then
				callback()
			end
			G_dadian2("ac_xycg_exchange_"..itemId, itemNum)
		end
	end
	socketHelper:xycg_shop(itemId, itemNum, reqCallBack)
end
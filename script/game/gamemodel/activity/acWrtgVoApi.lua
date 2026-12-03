acWrtgVoApi={
	
}

function acWrtgVoApi:getAcVo()
	return activityVoApi:getActivityVo("wrtg")
end

function acWrtgVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acWrtgVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acWrtgVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acWrtgVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acWrtgVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	-- 到了返钻石的时间并且钻石没领
	if acWrtgVoApi:checkCanGetGem() == true and vo.r == 0 then
		canReward = true
	end
	for k,v in pairs(vo.acCfg.scoreRewardList) do -- 积分奖励
		local scoreRewardState = self:getScoreRewardState(k)
		if scoreRewardState == 1 then -- 可兑换的
			canReward = true
			break
		end
	end
	return canReward
end

function acWrtgVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acWrtgVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et - 86400)
	end
	return str
end

-- 是否到了能领钻石的时间
function acWrtgVoApi:checkCanGetGem()
	local canDraw = false
	local vo = self:getAcVo()
	if vo.et and base.serverTime >= (vo.et - 86400) then
		canDraw = true
	end
	return canDraw
end

-- 获取奖励兑换数据
function acWrtgVoApi:getAllRewardInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.scoreRewardList) do
		local cfg=v
		local info=vo.score[k] -- 换没换
		local sortIdx=cfg.index
		local originIndex=k
		local scoreRewardState = self:getScoreRewardState(k)
		if scoreRewardState == 2 then  -- 换完的
			sortIdx=cfg.index+1000
		elseif scoreRewardState == 1 then -- 可以兑换的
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

-- 判断积分奖励是否可兑换 0 积分不够 1 积分够且可以兑换 2 换完了
function acWrtgVoApi:getScoreRewardState(k) -- 第几个奖励
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.score and vo.score[k] then
		local scoreRewardData = vo.score[k]
		-- local curScore = vo.tscore
		local curScore = self:getCurScore()
		local rewardCfg = vo.acCfg.scoreRewardList[k]

		if curScore >= rewardCfg.score and scoreRewardData == 0 then -- 积分够并且没兑换
			state = 1
		elseif scoreRewardData == 1 then
			state = 2
		end
	end
	return state
end

-- 某商品当前是第几个价格
function acWrtgVoApi:getPriceIndex(itemIndex) -- 第几个奖励
	local priceIndex = 1
	local vo=self:getAcVo()
	local itemCfg = acWrtgVoApi:getItemCfg(itemIndex)
	if vo.cinfo and vo.cinfo[itemIndex] then
		for i = 1, #itemCfg.counts do
			if vo.cinfo[itemIndex] >= itemCfg.counts[i] then
				priceIndex = i
			end
		end
	end
	return priceIndex
end

function acWrtgVoApi:getItemCfg(itemIndex) -- 第几个奖励
	local vo=self:getAcVo()
	if vo.acCfg then
		return vo.acCfg.shopList[itemIndex]
	end
end

-- 折扣的艺术字
function acWrtgVoApi:addNumSp(parent, num, isPositive, scaleNum)
	local bkgH=parent:getContentSize().height
	local midY=bkgH/2

	local scale=1
	if scaleNum then
		scale =scaleNum
	end
	local spPic="ac_zglb_yellow"
	local vo=self:getAcVo()
	if vo and vo.version == 2 then
		spPic="ac_wrtg_sz_"
	elseif vo and vo.version == 3 then
		spPic="ac_wrtg_sz3_"
	end

	local sx = 0
	if isPositive == true then
	else
		local sp=G_addSp(parent, ccp(0,midY), spPic.."10.png", {anchorCcp=ccp(0,0.5)})
		sx=sp:getPositionX()+sp:getContentSize().width*scale
		sp:setScale(scale)
	end

	local len = string.len(num)
	for i=1,len do
		local picStr=spPic..string.sub(num, i, i)..".png"
		local sp2=G_addSp(parent, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0.5)})
		sp2:setScale(scale)
		sx = sp2:getPositionX()+sp2:getContentSize().width*scale
	end

	local sp=G_addSp(parent, ccp(sx,midY), spPic.."11.png", {anchorCcp=ccp(0,0.5)})
	sp:setScale(scale)

end

-- 可以返回来的钻石数量
function acWrtgVoApi:getReturnGemNum()
	local vo=self:getAcVo()
	local curCostTotal = 0 -- 当前花费的钻石总数
	local realCost = 0 -- 最后实际应该花总数
	local buyNumTb = {}
	local curCostTb = {}
	for i = 1, #vo.acCfg.shopList do
		if vo.shop and vo.shop[i] then
			local buyNum, curCost = acWrtgVoApi:getTotalBuyNum(i) -- 购买的总数量
			table.insert(buyNumTb, buyNum)
			table.insert(curCostTb, curCost)
		end
	end

	for j = 1, #buyNumTb do
		local curPrcie = acWrtgVoApi:getCurPrice(j) -- 当前价格
		realCost = realCost + (curPrcie * buyNumTb[j])
		curCostTotal = curCostTotal + curCostTb[j]
	end
	return curCostTotal - realCost
end

-- 可以当前剩余的积分
function acWrtgVoApi:getCurScore()
	local vo=self:getAcVo()
	local curScoreTotal = 0 -- 应该得到的总积分数
	local curCostTotal = 0

	for i = 1, #vo.acCfg.shopList do
		local buyNum, curCost = acWrtgVoApi:getTotalBuyNum(i) -- 购买的总数量
		curCostTotal = curCostTotal + curCost
		
	end
	curScoreTotal = (math.floor(curCostTotal/vo.acCfg.GemScore[1]) * vo.acCfg.GemScore[2])
	return curScoreTotal
end

-- 某商品的当前价格
function acWrtgVoApi:getCurPrice(itemIndex)
	local vo=self:getAcVo()
	local itemCfg = vo.acCfg.shopList[itemIndex]
	local discount = acWrtgVoApi:getPriceIndex(itemIndex) -- 当前是第几当价位
	local curPrcie = itemCfg.price[discount] -- 当前价格
	return curPrcie
end

-- 某个商品已经购买的次数以及当前花费的总钻石数量
function acWrtgVoApi:getTotalBuyNum(itemIndex)
	local vo=self:getAcVo()
	local curBuyNum = 0 -- 当前买的数量
	local curCost = 0 -- 当前花费的钻石总数
	if vo.shop and vo.shop[itemIndex] then
		for i = 1, #vo.shop[itemIndex] do
			curBuyNum = curBuyNum + vo.shop[itemIndex][i]
			curCost = curCost + vo.shop[itemIndex][i] * vo.acCfg.shopList[itemIndex].price[i]
		end
	end
	return curBuyNum,curCost
end

-- 是否有积分奖励可以兑换
function acWrtgVoApi:canReward_tab2()
	local vo=self:getAcVo()
	for k,v in pairs(vo.acCfg.scoreRewardList) do
		local taskCfg = vo.acCfg.scoreRewardList[k]
		if self:getScoreRewardState(taskCfg.index) == 1 then
			return true
		end
	end
	return false
end

-- 刷新接口
function acWrtgVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.wrtg then
			self:updateData(sData.data.wrtg)
			if callback then
				callback()
			end
		end
	end
	socketHelper:wrtg_refresh(realSwitchSubTab)
end

-- 买道具
function acWrtgVoApi:buyItem(itemIndex, buyNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.wrtg) 

			local item=FormatItem(sData.data.wrtg.reward)
			for k,v in pairs(item) do
				if v.type == "h" then -- 将领魂魄
					heroVoApi:addSoul(v.key,v.num)
				else
					G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
				end
			end

			G_showRewardTip(item)

			if callback then
				callback()
			end		
			-- 打点
			G_dadian2("wrtg_buy_"..itemIndex, buyNum)
		end
	end
	socketHelper:wrtg_buy(itemIndex, buyNum, requestCallBack)
end

-- 领积分奖励
function acWrtgVoApi:rechargeReward(rewardIndex, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.wrtg) 
			FormatItem2(sData.data.wrtg.reward, true, true)	
			if callback then
				callback()
			end
			-- 打点
			G_dadian2("ac_wrtg_recharge_"..rewardIndex, 1)
		end
	end
	socketHelper:wrtg_rechargeReward(rewardIndex, requestCallBack)
end

-- 领取返回来的钻石
function acWrtgVoApi:getGem(gemNum, callback)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			self:updateData(sData.data.wrtg) 
			FormatItem2(sData.data.wrtg.reward, true, true)	
			if callback then
				callback()
			end
			-- 打点
			G_dadian2("ac_wrtg_getGem", 1)
		end
	end
	socketHelper:wrtg_getGem(gemNum, requestCallBack)
end

-- 购买记录
function acWrtgVoApi:log(callback)
	local vo = self:getAcVo()
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data and sData.data.report then
			-- 按时间排序
			local function sortfunction(a,b)
				return a[1]>b[1]
			end
			table.sort(sData.data.report, sortfunction)

			if callback then
				callback(sData.data.report)
			end
		end
	end
	socketHelper:wrtg_getLog(requestCallBack)
end
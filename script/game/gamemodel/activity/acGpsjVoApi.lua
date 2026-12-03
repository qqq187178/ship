acGpsjVoApi={
	
}

function acGpsjVoApi:getAcVo()
	return acFFAcVoApi:getActivityVo("gpsj")
end

function acGpsjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	acFFAcVoApi:updateShowState(vo)
end

function acGpsjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acGpsjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acGpsjVoApi:canReward()
	return false
end

function acGpsjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acGpsjVoApi:acIsStop() 
	return false
end

-- 是否开启
function acGpsjVoApi:isOpen()
	local isOpen = false
	if playerVoApi:getPlayerLevel() >= gpsjCfg.openLv and base.gpsjSwitch > 0 and base.gpsjSwitch <= base.serverTime then
		isOpen = true
	end
	return isOpen
end

-- 判断当前是platList里面哪一个平台的配置
function acGpsjVoApi:getPlatCfg()
	local vo = self:getAcVo()
	local platId = vo.plat
	return gpsjCfg.platList[platId]
end

-- 积分页签中某一组选择的奖励类型
function acGpsjVoApi:getCurAwardTypebyGroup(groupIndex)
	local vo = self:getAcVo()
	local showType = 1
	local typeIndex = 0
	local groupData = self:getCurGroupData(groupIndex)
	local rewardShowList = self:getScoreCfg(groupIndex).rewardShowList[groupIndex]
	if groupData and groupData.t then
		typeIndex = groupData.t
	end
	if rewardShowList and typeIndex ~= 0 then
		showType = rewardShowList[typeIndex].rewardType
	end
	return typeIndex, showType
end

-- 获取当前某一组积分的奖励数据
function acGpsjVoApi:getCurGroupData(groupIndex)
	local groupData = nil
	local vo=self:getAcVo()
	if vo and vo.totalScorePageData and vo.totalScorePageData[groupIndex] then
		groupData = vo.totalScorePageData[groupIndex]
	end
	return groupData
end

-- 获取当前某一组商城的奖励数据
function acGpsjVoApi:getCurShopData(groupIndex)
	local shopData = nil
	local vo=self:getAcVo()
	if vo.totalShopPageData and vo.totalShopPageData[groupIndex] then
		shopData = vo.totalShopPageData[groupIndex]
	end
	return shopData
end

-- 判断是否选择了奖励类型
function acGpsjVoApi:checkHasChoosed(groupIndex)
	local groupData = self:getCurGroupData(groupIndex)
	return (groupData and groupData.t > 0)
end

-- 是否可以更换选中的奖励
function acGpsjVoApi:canChangeType(groupIndex) -- 没领过对应的积分奖励
	local groupData = self:getCurGroupData(groupIndex)
	return (groupData.l <= 0)
end

-- 获取能看到的积分分组数据
function acGpsjVoApi:getTotalScoreTabCount()
	local vo=self:getAcVo()
	local curPlatCfg = acGpsjVoApi:getPlatCfg()
	local groupIndexTb = {}
	if vo and vo.scoreGroupCfgIndexData then
		for i = 1, #vo.scoreGroupCfgIndexData do
			-- 数据不为空，组别的开关开着并且等级够
			if curPlatCfg.groupLevelLimit[i] and vo.scoreGroupCfgIndexData[i] ~= nil and curPlatCfg.openFunc[i] == 1 and playerVoApi:getPlayerLevel() >= curPlatCfg.groupLevelLimit[i] then
				table.insert(groupIndexTb, i)
			end
		end
	end
	return groupIndexTb
end

-- 获取总的商城分组数据
function acGpsjVoApi:getTotalShopTabCount()
	local vo=self:getAcVo()
	local curPlatCfg = acGpsjVoApi:getPlatCfg()
	local groupIndexTb = {}
	for i = 1, #vo.shopGroupCfgIndexData do
		if curPlatCfg.shopLevelLimit[i] and vo.shopGroupCfgIndexData[i] ~= nil and playerVoApi:getPlayerLevel() >= curPlatCfg.shopLevelLimit[i] then
			table.insert(groupIndexTb, i)
		end
	end
	return groupIndexTb
end

-- 某个积分Group需要展示的对应的配置
function acGpsjVoApi:getScoreCfg(groupIndex)
	local vo = self:getAcVo()
	local cfgIndex = 1
	if vo.scoreGroupCfgIndexData and vo.scoreGroupCfgIndexData[groupIndex] and vo.scoreGroupCfgIndexData[groupIndex].c then
		cfgIndex = vo.scoreGroupCfgIndexData[groupIndex].c -- 需要读取的是第几份配置
	end
	return gpsjCfg.data[cfgIndex]
end

-- 某一组需要展示的商城配置
function acGpsjVoApi:getShopCfg(groupIndex)
	local vo = self:getAcVo()
	local cfgIndex = 1
	if vo.shopGroupCfgIndexData and vo.shopGroupCfgIndexData[groupIndex] and vo.shopGroupCfgIndexData[groupIndex].c then
		cfgIndex = vo.shopGroupCfgIndexData[groupIndex].c -- 需要读取的是第几份配置
	end
	return gpsjCfg.data[cfgIndex]
end

-- 判断某个分类（组）充值奖励是否解锁
function acGpsjVoApi:checkUnlock(groupIndex)
	local unlock = false
	local groupData = self:getCurGroupData(groupIndex)
	if groupData and  groupData.b > 0 and groupData.g > 0 then
		unlock = true
	end
	return unlock
end

--限购数量描述（配置加后端返回）
function acGpsjVoApi:limitedPurchaseQuantityDes(idx, groupIndex)
    local vo = self:getAcVo()
    local purchaseNum = self:purchaseQuantity(idx, groupIndex)  --后端返回的已购买的数量
	local shopSellList,itemCost,itemCount = self:shopSell(idx, groupIndex) --配置里的限购数量
    return getlocal("activity_mjcs_tab1_des4",{purchaseNum,itemCount})
end

--后端返回的购买数量
function acGpsjVoApi:purchaseQuantity(idx, groupIndex)
    local vo = self:getAcVo()
    local purchaseNum = 0  --后端返回的已购买的数量
    if vo.totalShopPageData and vo.totalShopPageData[groupIndex] and vo.totalShopPageData[groupIndex].r then
        if vo.totalShopPageData[groupIndex].r[idx] ~= nil then
            purchaseNum = vo.totalShopPageData[groupIndex].r[idx]
        end
    end
    return purchaseNum
end

--判断购买是否达到上限
function acGpsjVoApi:shopIsNotFinish(idx, groupIndex)
    local vo = self:getAcVo()
    local purchaseNum = self:purchaseQuantity(idx, groupIndex)  --后端返回的已购买的数量
    local shopSellList,itemCost,itemCount = self:shopSell(idx, groupIndex) --配置里的限购数量
    if purchaseNum<itemCount then
        return true
    end
    return false
end

--购买项的配置
function acGpsjVoApi:shopSell(idx, groupIndex)
	local vo = self:getAcVo()
    local shopSellList = nil
    local itemCost = ""
    local itemCount = 0

	local itemList = acGpsjVoApi:getShopCfg(groupIndex).shopList[groupIndex]
	if vo and itemList and itemList[idx] then
        local itemTb = itemList[idx].r
        shopSellList = FormatItem(itemTb)
        itemCost = itemList[idx].needCoin
		itemCount = itemList[idx].limit

    end
    return shopSellList,itemCost,itemCount
end

-- 积分刷新时间的字符串
function acGpsjVoApi:getScoreRefreshTime(groupIndex)
	local vo = self:getAcVo()
	local lefttime = 0
	local groupData = self:getCurGroupData(groupIndex)
	local curPlatCfg = acGpsjVoApi:getPlatCfg()
	if groupData and groupData.st then
		local curTurnSt = groupData.st -- 本轮的开始时间
		local curTurnEndTime = curTurnSt + (curPlatCfg.groupCircleWeeks[groupIndex] * 7 * 86400) -- 本轮的结束时间（配置单位是周）
		lefttime = math.max(curTurnEndTime - base.serverTime, 0)
	end
	return lefttime
end

-- 商城刷新时间的字符串
function acGpsjVoApi:getShopRefreshTime(groupIndex)
	local vo = self:getAcVo()
	local lefttime = 0
	local groupData = self:getCurShopData(groupIndex)
	local curPlatCfg = acGpsjVoApi:getPlatCfg()
	if groupData and groupData.st then
		local curTurnSt = vo.shopGroupCfgIndexData[groupIndex].st -- 本轮的开始时间
		local curTurnEndTime = curTurnSt + (curPlatCfg.shopCircleWeeks[groupIndex] * 7 * 86400) -- 本轮的结束时间（配置单位是周）
		lefttime = math.max(curTurnEndTime - base.serverTime, 0)
	end
	return lefttime
end

-- 某组是否有能领取的奖励
function acGpsjVoApi:canRewardByGroupIndex(groupIndex)
	local canGet, index = false, 1
	local groupData = self:getCurGroupData(groupIndex)
	if groupData then
		for i = 1, #groupData.r do
			local state = self:getAwardState(groupIndex, i)
			if state == 0 then
				canGet, index = true, i
				break
			end
		end
	end
	return canGet, index
end

-- 某组是否有可领取直购奖励
function acGpsjVoApi:hasGotChargeRewardByGroupIndex(groupIndex)
	local hasGot = false
	local groupData = self:getCurGroupData(groupIndex)
	if groupData and groupData.b > 0 and groupData.g >= groupData.b then -- 领取次数大于等于购买次数
		hasGot = true
	end
	return hasGot
end

-- 某一组积分当前的进度
function acGpsjVoApi:getPerbyGroup(groupIndex)
	local scoreList = self:getScoreCfg(groupIndex).scoreList[groupIndex]
	local awardTbSize = #scoreList
	local maxPoint=scoreList[awardTbSize].needScore
	local scoreTotal = self:getTotalScore(groupIndex) -- 总积分
	local acPoint= math.min(scoreTotal, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
		return scoreList[i1].needScore
	end

	local function getPer()
		local pW=100/awardTbSize
		local per=0
		for i=1,awardTbSize do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if acPoint>=curNum then
				per=per+pW
			else
				per=per+(acPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

-- 判断积分奖励是否可领取 0 可领取 1 已经领取 2 积分不足 （要判断额外奖励是否解锁，是否领取）
function acGpsjVoApi:getAwardState(groupIndex, i)
	local awardState = 2
	local vo = self:getAcVo()
	local awardCfg = acGpsjVoApi:getScoreCfg(groupIndex).scoreList[groupIndex][i] -- 这一行的奖励配置数据
	local totalScore = self:getTotalScore(groupIndex) -- 这一组的当前积分总值
	local groupData = self:getCurGroupData(groupIndex)
	if totalScore < awardCfg.needScore then -- 积分不够
		awardState = 2
	elseif totalScore >= awardCfg.needScore and groupData.r[i][1] == 0 then -- 积分值够普通奖励没领
		awardState = 0
	elseif groupData and groupData.r[i][1] ~= 0 then -- 普通奖励已经领过
		local unlock = acGpsjVoApi:checkUnlock(groupIndex)
		if unlock == true then
			if groupData.r[i][2] ~= 0 then
				awardState = 1
			else
				awardState = 0
			end
		else
			awardState = 1
		end
	end
	return awardState
end

-- 获取积分奖励中某组普通奖励的状态
function acGpsjVoApi:getCommonAwardState(groupIndex, i)
	local awardState = 2
	local vo = self:getAcVo()
	local awardCfg = acGpsjVoApi:getScoreCfg(groupIndex).scoreList[groupIndex][i] -- 这一行的奖励配置数据
	local totalScore = self:getTotalScore(groupIndex) -- 这一组的当前积分总值
	local groupData = self:getCurGroupData(groupIndex)
	if totalScore < awardCfg.needScore then -- 积分不够
		awardState = 2
	elseif totalScore >= awardCfg.needScore and groupData.r[i][1] == 0 then -- 积分值够普通奖励没领
		awardState = 0
	elseif groupData and groupData.r[i][1] ~= 0 then -- 普通奖励已经领过
		awardState = 1
	end
	return awardState
end

-- 获取积分奖励中某组充值奖励的状态
function acGpsjVoApi:getChargeAwardState(groupIndex, i)
	local awardState = 2
	local vo = self:getAcVo()
	local awardCfg = acGpsjVoApi:getScoreCfg(groupIndex).scoreList[groupIndex][i] -- 这一行的奖励配置数据
	local totalScore = self:getTotalScore(groupIndex) -- 这一组的当前积分总值
	local groupData = self:getCurGroupData(groupIndex)
	if totalScore < awardCfg.needScore then -- 积分不够
		awardState = 2
	else -- 积分值够奖励没领
		local unlock = acGpsjVoApi:checkUnlock(groupIndex)
		if unlock == true then -- 解锁了
			if groupData and groupData.r[i][2] == 0 then -- 没领
				awardState = 0
			else -- 领过了
				awardState = 1
			end
		end
	end
	return awardState
end

-- 某一组的当前积分值
function acGpsjVoApi:getTotalScore(groupIndex)
	local totalScore = 0
	local vo = self:getAcVo()
	if vo.totalScoreNumPageData and vo.totalScoreNumPageData["score_s"..groupIndex] then
		totalScore = vo.totalScoreNumPageData["score_s"..groupIndex]
	end
	return totalScore
end

-- 某商品组对应的狗牌数量
function acGpsjVoApi:getTotalCoin(groupIndex)
	local coinCount = 0
	local vo = self:getAcVo()
	if vo.totalCoinNumPageData and vo.totalCoinNumPageData["coin_c"..groupIndex] then
		coinCount = vo.totalCoinNumPageData["coin_c"..groupIndex]
	end
	return coinCount
end

-- 请求刷新数据
function acGpsjVoApi:requestInitData(callFun)
	local function callBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true then
            local acVo = acFFAcVoApi:getActivityVo("gpsj")
			acVo:updateSpecialData(sData.data)
			if callFun then
				callFun()
			end
        end
    end
    socketHelper:gpsj_refresh(callBack)
end

-- 选择奖励类型
function acGpsjVoApi:chooseRewardType(groupIndex, tag, callFun)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acGpsjVoApi:updateData(sData.data) 
			if callFun then
				callFun()
			end
		end
	end
	socketHelper:gpsj_gpsjSelect(groupIndex, tag, realSwitchSubTab)
end

-- 领取充值奖励
function acGpsjVoApi:getChargeReward(groupIndex, callFun)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acGpsjVoApi:updateData(sData.data)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callFun then
				callFun(sData.data.reward)
			end
		end
	end
	socketHelper:gpsj_getChargeReward(groupIndex, realSwitchSubTab)
end

-- 买东西
function acGpsjVoApi:gpsjShop(refreshFunc,groupIndex,index,shopNum)
    local function callBack(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
			self:updateData(sData.data)
			
            local reward={}
            if sData and sData.data and sData.data.reward then
                local item=FormatItem(sData.data.reward)
                for k,v in pairs(item) do
                    table.insert(reward,v)
					G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
                end
            end
            -- 打点
			G_dadian2("ac_gpsj_exchange_"..groupIndex.."_"..index, num)
            if refreshFunc then
                refreshFunc(reward)
            end
        end
	end
	socketHelper:gpsj_gpsjShop(groupIndex, index, shopNum, callBack)
end

-- 领积分奖励
function acGpsjVoApi:getReward(groupIndex, itemIndex, callFun)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data then
			acGpsjVoApi:updateData(sData.data)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callFun then
				callFun()
			end
		end
	end
	socketHelper:gpsj_getReward(groupIndex, itemIndex, realSwitchSubTab)
end

-- 选择奖励类型的弹板
function acGpsjVoApi:showSelectDialog(groupIndex, layerNum, callFun)
    local function sureFun(tag, tabIndex)
        if tag == nil or tabIndex == nil then
            do return end
        end
		local function requestCallback()
			if callFun then
				callFun(tag)
			end
        end
		self:chooseRewardType(groupIndex, tabIndex, requestCallback)
	end
    if self:canChangeType(groupIndex) == true then -- 当前没选择奖励类型
        require "luascript/script/game/scene/gamedialog/activityAndNote/acGpsjSelectDialog"
        local sd=acGpsjSelectDialog:new()
        sd:init(layerNum+1,groupIndex,sureFun)
    end
end

function acGpsjVoApi:checkCanReward()
	local totalGroupCount = #gpsjCfg.shopCoin -- 当前分组数量
    for i=1,totalGroupCount do
        if acGpsjVoApi:canRewardByGroupIndex(i)==true or self:hasGotChargeRewardByGroupIndex(i)==true then
			return true
		end
    end
	return false
end
acJjzbVoApi={
	
}

function acJjzbVoApi:getAcVo()
	return activityVoApi:getActivityVo("jjzb")
end

function acJjzbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJjzbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acJjzbVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acJjzbVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	-- canReward = self:hasDailyTaskR()

	-- 礼包奖励
	canReward = self:hasGiftReward()

	-- if canReward == false then
	-- 	canReward = self:hasOthterReward()
	-- end
	
	return canReward
end

-- 活动时间的字符串
function acJjzbVoApi:getTimeStr()
	local str1,str2="",""
	local vo=self:getAcVo()
	if vo then
		str1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str1
end

-- 活动配置
function acJjzbVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

function acJjzbVoApi:getResolveTimesById(cfgIndex)
	local vo=self:getAcVo()
	if vo.resolveTb and vo.resolveTb[cfgIndex] then
		return tonumber(vo.resolveTb[cfgIndex])
	end
	return 0
end

function acJjzbVoApi:getExchangeTimesById(cfgIndex)
	local vo=self:getAcVo()
	if vo.exchangeTb and vo.exchangeTb[cfgIndex] then
		return tonumber(vo.exchangeTb[cfgIndex])
	end
	return 0
end

function acJjzbVoApi:getResolveListCfgForShow()
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		local cfg =  vo.acCfg.resolveList
		local showList = {}
		for i=1,SizeOfTable(cfg) do
			local rewardItem = FormatItem(cfg[i].r)[1]
			local hadNum = mechaVoApi:getStorePropList(rewardItem.key) -- 拥有数量        
			showList[i] = cfg[i]
			if true then--有分解次数 num < cfg[i].count
				if hadNum >= rewardItem.num then--有可分解道具
					showList[i].index2 = 2
				else
                    showList[i].index2 = 1
				end
			else
				showList[i].index2 = 0
			end
		end
		local function sortFunc(a,b)
            if a and b then
            	if a.index2 == b.index2 then
	                return a.index<b.index
	            end
	            return a.index2 > b.index2
            end
        end
        table.sort(showList,sortFunc)
        return showList
	end
	return nil
end

function acJjzbVoApi:getGemMaxNum()
	local vo=self:getAcVo()
	return vo.acCfg.max
end

-- 特殊礼包奖励状态 0 没领 1 已领取
function acJjzbVoApi:isGetSpecialReward()
	local flag = 0
	local vo=self:getAcVo()
	if vo and vo.r then
		flag = vo.r
		if self:isToday() == false then
			flag = 0
		end
	end
	return flag
end

-- 礼包购买数据 -- 0 没充值 1 充值没领奖 2 领完奖励了
function acJjzbVoApi:getGiftFlag(gIdx)
	local giftFlag = 0
	local vo=self:getAcVo()
	if vo and vo.gift and vo.gift[gIdx] then
		giftFlag = vo.gift[gIdx]
		if self:isToday() == false then
			giftFlag = 0
		end
	end
	return giftFlag
end

-- 免费礼包
function acJjzbVoApi:hasGiftReward()
	local hasR = false
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		for k, v in pairs(vo.acCfg.giftList) do
			local buyFlag = acJjzbVoApi:getGiftFlag(v.i)
            if (buyFlag == 0 and v.t == 1) or (v.t == 3 and buyFlag == 1) then
				hasR = true
				do break end
			end
		end
	end
	return hasR
end

-- 累计收益、直购奖励
function acJjzbVoApi:hasOthterReward(gIdx)
	local hasR = false
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		if gIdx then
			local gInfo = vo["g"..gIdx] or {}
			for kk, vv in pairs(gInfo) do
				local income = self:getIncomeInfo(gIdx, kk)
				if vv[1] == 1 or (vv[1] == 2 and self:isRewardTime() == true and vv[2] == 0 and income > 0) then
					hasR = true
					do break end
				end
			end
		else
			for i = 1, #vo.acCfg.giftList, 1 do
				local gInfo = vo["g"..i] or {}
				local hasR1 = false
				for kk, vv in pairs(gInfo) do
					local income = self:getIncomeInfo(i, kk)
					if vv[1] == 1 or (vv[1] == 2 and self:isRewardTime() == true and vv[2] == 0 and income > 0) then
						hasR1 = true
						do break end
					end
				end
				if hasR1 == true then
					hasR = true
					do break end
				end
			end

		end
		
	end
	return hasR
end

-- 每日奖励领取状态
function acJjzbVoApi:isGetReward(idx)
	local isGot = false
	local vo=self:getAcVo()
	if vo and vo.dw and vo.dw[idx] then
		isGot = vo.dw[idx] == 1
	end
	if self:isToday() == false and vo.dw and vo.dw[i] then
		vo.dw[idx] = 0
		isGot = false
	end
	return isGot
end


-- 是不是领奖期
function acJjzbVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	return isRewardTime
end

function acJjzbVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
	local maxLimit = 0
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
	end
    return maxLimit - (vo.f or 0), maxLimit
end

function acJjzbVoApi:getDGMaxBuyNum()
	local vo = self:getAcVo()

    local maxLimit = 0
	local priceTb = {{},{}}
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
		table.insert(priceTb[1],maxLimit)
		table.insert(priceTb[2],v[1])
	end

    if (vo.f or 0) >= priceTb[1][#priceTb[1]] then
        return 0
    else
        local result = 0
        for k, v in pairs(priceTb[1]) do
            if (vo.f or 0) < v then
                result = v - (vo.f or 0)
                break
            end
        end
        return result
    end
end

function acJjzbVoApi:getDailyGiftProp()
	local vo = self:getAcVo()
    return FormatItem(vo.acCfg.suProp,nil,true)[1]
end

function acJjzbVoApi:getDailyGiftCostGems()
	local vo = self:getAcVo()
    local maxLimit = 0
	local priceTb = {{},{}}
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
		table.insert(priceTb[1],maxLimit)
		table.insert(priceTb[2],v[1])
	end
    if (vo.f or 0) >= priceTb[1][#priceTb[1]] then
        return priceTb[2][#priceTb[2]]
    else
        local result = priceTb[2][#priceTb[2]]
        for k, v in pairs(priceTb[1]) do
            if (vo.f or 0) < v then
                result = priceTb[2][k]
                break
            end
        end
        return result
    end
end

-- 当前累计收益，最大累计收益
function acJjzbVoApi:getIncomeInfo(pIdx, gIdx)
	local vo = self:getAcVo()
	local cur, max = 0, 0
	local da = vo.da or {}
	local pointCfg = vo.acCfg.taskTarget
	local numCfg = vo.acCfg.giftList[pIdx][gIdx].n
	for i = 1, vo.acCfg.day, 1 do
		local value = da[i] or 0 -- 当天活跃点
		for ii = 1, #pointCfg, 1 do
			if value >= pointCfg[ii] then
				cur = cur + numCfg[i][ii]
			end
			max = max + numCfg[i][ii]
		end
	end
	return cur, max
end

-- 加速道具剩余购买次数、最大限购次数
function acJjzbVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
    local hasBuy = vo.f or 0
    local maxNum = vo.acCfg.buyLimit
    return (maxNum-hasBuy), maxNum
end

-- 任务数据
function acJjzbVoApi:getTaskList()
	local vo = self:getAcVo()
	local bRet1, bRet2, bRet3 = {}, {}, {}
	local taskInfo = vo.tk or {}
	local cfg = self:getAcCfg("taskList")
	local tCfg = G_clone(cfg)
	for k, v in pairs(tCfg) do
		local curSch, isGot = 0 , 0
		if taskInfo["t"..(v.i)] then
			curSch = taskInfo["t"..(v.i)][1]
			isGot = taskInfo["t"..(v.i)][2]
		end

		v.curSch = curSch
		v.isGot = isGot
		if isGot == 1 then
			table.insert(bRet3, v)
		elseif curSch >= v.v then
			table.insert(bRet1, v)
		else
			table.insert(bRet2, v)
		end
	end
	local function sortFunc(a,b)
		return a.i < b.i
	end
	table.sort(bRet1, sortFunc)
	table.sort(bRet2, sortFunc)
	table.sort(bRet3, sortFunc)
	for k, v in pairs(bRet2) do
		table.insert(bRet1, v)
	end
	for k, v in pairs(bRet3) do
		table.insert(bRet1, v)
	end
	return bRet1
end

function acJjzbVoApi:checkTaskCanReward(taskIdx)
	local cfg = self:getAcCfg("taskList")[taskIdx]
	local vo = self:getAcVo()
	local taskInfo = {}
	if vo.tk and vo.tk["t"..cfg.i] then
		taskInfo = vo.tk["t"..cfg.i]
	end
	if taskInfo[1] and taskInfo[2] and taskInfo[1] >= cfg.v and taskInfo[2] == 0 then
		return true
	end
	return false
end

-- 是不是有可领取的活跃度奖励
function acJjzbVoApi:hasDailyTaskR()
	local hasR = false
	if self:isRewardTime() then
		hasR = false
	else
		local tData = self:getTaskList()
		for k, v in pairs(tData) do
			local tIndex = v.i
			if self:checkTaskCanReward(tIndex) == true then
				hasR = true
				do break end
			end
		end
	end
	return hasR
end

-- 累计充值额度
function acJjzbVoApi:getTotalChargeNum()
	local cfg = self:getAcCfg()
	local vo = self:getAcVo()
	local num = 0
	local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]

	local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)

	for i = 1, #vo.acCfg.giftList, 1 do
		local info = vo["g"..i]
		if info and next(info) then
			for k, v in pairs(info) do
				if v[1] == 1 or v[1] == 2 then
					local giftCfg = vo.acCfg.giftList[i][k]
					local moneyNum = RMBTb[giftCfg.rechargeCN].rmb
					if G_checkPlatIsUs()==true then
						moneyNum=G_getMoneyName(giftCfg.rechargeNA)
					elseif G_isZhCN() == false then
						moneyNum=G_getMoney_new(giftCfg.rechargeGEM)
					end

					num = num + moneyNum
				end
			end
		end
	end
	return num, mType
end

-- 刷新接口
function acJjzbVoApi:requestInitData(callback)
	local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.tzjh then
			self:updateData(sData.data.tzjh)
			if callback then
				callback()
			end
		end
	end
	socketHelper:tzjh_get(realSwitchSubTab)
end

-- 买加速道具
function acJjzbVoApi:requestDailyGiftBuy(callBack,num)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh and sData.data.reward then

            FormatItem2(sData.data.reward, true, true)
			self:updateData(sData.data.tzjh)
            
			if callBack then
                callBack()
            end
        end
	end
    socketHelper:tzjh_buysuprop(num,realSwitchSubTab)
end

-- 解锁槽位
function acJjzbVoApi:unlockSlotGem(callBack,idx,costGem)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh then
            self:updateData(sData.data.tzjh)
			playerVoApi:setGems(playerVoApi:getGems()-costGem)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:tzjh_unlockslot(idx,realSwitchSubTab)
end

-- 派遣
function acJjzbVoApi:send(callBack,idx)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh then
            self:updateData(sData.data.tzjh)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:tzjh_send(idx,realSwitchSubTab)
end

-- 加速
function acJjzbVoApi:accelerate(callBack,idx)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh then
            self:updateData(sData.data.tzjh)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:tzjh_accelerate(idx,realSwitchSubTab)
end

-- 领奖
function acJjzbVoApi:takeReward(callBack,idx)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh and sData.data.reward then
            self:updateData(sData.data.tzjh)
            FormatItem2(sData.data.reward, true, true)
            if callBack then
                callBack()
            end
        end
	end
    socketHelper:tzjh_takereward(idx,realSwitchSubTab)
end

-- 自动派遣
function acJjzbVoApi:doauto(callBack)
    local function realSwitchSubTab(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh then
            self:updateData(sData.data.tzjh)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
                callBack(sData.data.costNum)
            end
        end
	end
    socketHelper:tzjh_doauto(realSwitchSubTab)
end

-- 领取累计收益
function acJjzbVoApi:getIncome(gid, idx, callBack)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh then
            self:updateData(sData.data.tzjh)
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end
            if callBack then
                callBack()
            end
        end
	end
	socketHelper:getTotalIncome(gid, idx, reqCallBack)
end

-- 领每日奖励
function acJjzbVoApi:getDailyReward(idx, callBack)
	local function reqCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if sData.data.tzjh then
			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			self:updateData(sData.data.tzjh)
            if callBack then
                callBack()
            end
        end
	end
	socketHelper:getDailyReward(idx, reqCallBack)
end

-- 每日任务奖励
function acJjzbVoApi:requestTaskRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.tzjh then
			if sData.data.reward then
				FormatItem2(sData.data.reward,true,true)
			end
			self:updateData(sData.data.tzjh)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:tzjh_taskRwd(requestCallBack)
end

-- 领奖记录
function acJjzbVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.log then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:tzjh_rLog(requestCallBack)
end

-- 直购测试接口
function acJjzbVoApi:testCharge(parStr, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.tzjh then
			if sData.data.reward then
				FormatItem2(sData.data.reward,true,true)
			end
			self:updateData(sData.data.tzjh)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:tzjh_zgTest(parStr, requestCallBack)
end

-- 每日任务
function acJjzbVoApi:showDailyTaskSD(layerNum, callFunc)
	if self:isRewardTime(true) then
        do return end
    end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhDailyTaskSD"
    local td = acTzjhDailyTaskSD:new(callFunc)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_get"), width = 540, height = 869, noTouch=true}
    td:init(params)
end

-- 收益预览
function acJjzbVoApi:showIncomePreview(pIdx, gIdx, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhIncomePreviewSD"
    local td = acTzjhIncomePreviewSD:new(pIdx, gIdx)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_income"), width = 540, height = 610}
    td:init(params)
end

-- 奖励日志
function acJjzbVoApi:showLogSD(data, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhLogSD"
    local td = acTzjhLogSD:new(data)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_log"), width = 540, height = 610}
    td:init(params)
end

-- 奖励预览
function acJjzbVoApi:showRewardSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhRewardSD"
    local td = acTzjhRewardSD:new()
    local titleStr = getlocal("ac_ryml_tab1")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 758, noTouch=true}
    td:init(params)
end

-- 队列解锁弹板
function acJjzbVoApi:showUsePropSD(layerNum,item,callfunc,tipStr,markKey)
	if self:isRewardTime(true) then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhUsePropSD"
    local td = acTzjhUsePropSD:new(item,callfunc,tipStr)
    local params = {layerNum = layerNum, titleStr = getlocal("dialog_title_prompt"), width = 540, height = 390, markKey = markKey}
    td:init(params)
end
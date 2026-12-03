acTzjhVoApi={
	
}

function acTzjhVoApi:getAcVo()
	return activityVoApi:getActivityVo("tzjh")
end

function acTzjhVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acTzjhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acTzjhVoApi:acIsStop()
	local vo=self:getAcVo()
	local isStart = activityVoApi:isStart(vo)
	if isStart == true then
		return false
	else
		return true
	end
end

function acTzjhVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if activityVoApi:isStart(vo) == false then
		do return false end
	end
	canReward = self:hasDailyTaskR()

	-- 每日馈赠
	if canReward == false then
		canReward = self:hasFreeGift()
	end

	if canReward == false then
		canReward = self:hasOthterReward()
	end
	
	return canReward
end

-- 活动时间的字符串
function acTzjhVoApi:getTimeStr()
	local str1,str2="",""
	local vo=self:getAcVo()
	if vo then
		str1=activityVoApi:getActivityTimeStr(vo.st, vo.et - 86400)
		str2=activityVoApi:getActivityTimeStr(vo.st + 86400*vo.acCfg.day, vo.et)
	end
	return str1,str2
end

-- 活动配置
function acTzjhVoApi:getAcCfg(key)
	local cfgData
	local vo=self:getAcVo()
	if key then
		cfgData = vo.acCfg[key]
	else
		cfgData = vo.acCfg
	end
	return cfgData
end

-- 免费礼包
function acTzjhVoApi:hasFreeGift(gIdx)
	local hasR = false
	local vo=self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true and self:isRewardTime() == false then
		if gIdx then
			hasR = (self:isGetReward(gIdx) == false)
		else
			for i = 1, #vo.acCfg.giftList, 1 do
				if self:isGetReward(i) == false then
					hasR = true
					do break end
				end
			end
		end
	end
	return hasR
end

-- 累计收益、直购奖励
function acTzjhVoApi:hasOthterReward(gIdx)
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

-- 当前是活动第几天
function acTzjhVoApi:getAcCurDay()
	local vo=self:getAcVo()
	local days = 1
	if vo and vo.st then
		local acSt = vo.st
		local duringTime = base.serverTime - acSt
		days = math.ceil(duringTime/86400)
	end
	return days
end

-- 每日奖励领取状态
function acTzjhVoApi:isGetReward(idx)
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

-- 高级投资计划是不是解锁了
function acTzjhVoApi:checkSuperPlanUnlock()
	local vo = self:getAcVo()
	
	local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    local mNum = vo.acCfg.chargeNumCN
    if G_checkPlatIsUs()==true then
        mNum = vo.acCfg.chargeNumNA
    elseif G_isZhCN() == false then
        mNum = vo.acCfg.chargeNumGEM
    end

	local numCur = acTzjhVoApi:getTotalChargeNum()
	return numCur >= mNum
end

-- 是不是领奖期
function acTzjhVoApi:isRewardTime(showTips)
	local isRewardTime = false
	local vo = self:getAcVo()
	if self:getAcCurDay() > vo.acCfg.day then
		isRewardTime = true
	end
	if showTips == true and isRewardTime == true then
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
	end
	return isRewardTime
end

-- 礼包购买数据 -- 0 可领奖 -1 没买 -2 领完奖励了
function acTzjhVoApi:getGiftFlag(planIdx, gIdx)
	local buyFlag, rFlag = 0, 0
	local isRewardTime = self:isRewardTime()
	local vo=self:getAcVo()
	if vo and vo["g"..planIdx] and vo["g"..planIdx][gIdx] then
		local data = vo["g"..planIdx][gIdx]

		buyFlag = data[1]
		rFlag = data[2]
	end
	return buyFlag, rFlag
end

function acTzjhVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
	local maxLimit = 0
	for k, v in pairs(vo.acCfg.suGem) do
		maxLimit = maxLimit + v[2]
	end
    return maxLimit - (vo.f or 0), maxLimit
end

function acTzjhVoApi:getDGMaxBuyNum()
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

function acTzjhVoApi:getDailyGiftProp()
	local vo = self:getAcVo()
    return FormatItem(vo.acCfg.suProp,nil,true)[1]
end

function acTzjhVoApi:getDailyGiftCostGems()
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
function acTzjhVoApi:getIncomeInfo(pIdx, gIdx)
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
function acTzjhVoApi:getDailyGiftLeftNum()
	local vo = self:getAcVo()
    local hasBuy = vo.f or 0
    local maxNum = vo.acCfg.buyLimit
    return (maxNum-hasBuy), maxNum
end

-- 任务数据
function acTzjhVoApi:getTaskList()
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

function acTzjhVoApi:checkTaskCanReward(taskIdx)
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
function acTzjhVoApi:hasDailyTaskR()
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
function acTzjhVoApi:getTotalChargeNum()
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
function acTzjhVoApi:requestInitData(callback)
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
function acTzjhVoApi:requestDailyGiftBuy(callBack,num)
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
function acTzjhVoApi:unlockSlotGem(callBack,idx,costGem)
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
function acTzjhVoApi:send(callBack,idx)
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
function acTzjhVoApi:accelerate(callBack,idx)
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
function acTzjhVoApi:takeReward(callBack,idx)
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
function acTzjhVoApi:doauto(callBack)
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
function acTzjhVoApi:getIncome(gid, idx, callBack)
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
function acTzjhVoApi:getDailyReward(idx, callBack)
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
function acTzjhVoApi:requestTaskRwd(callBack)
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
function acTzjhVoApi:requestLog(callBack)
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
function acTzjhVoApi:testCharge(parStr, callBack)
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
function acTzjhVoApi:showDailyTaskSD(layerNum, callFunc)
	if self:isRewardTime(true) then
        do return end
    end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhDailyTaskSD"
    local td = acTzjhDailyTaskSD:new(callFunc)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_get"), width = 540, height = 869, noTouch=true}
    td:init(params)
end

-- 收益预览
function acTzjhVoApi:showIncomePreview(pIdx, gIdx, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhIncomePreviewSD"
    local td = acTzjhIncomePreviewSD:new(pIdx, gIdx)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_income"), width = 540, height = 610}
    td:init(params)
end

-- 奖励日志
function acTzjhVoApi:showLogSD(data, layerNum)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhLogSD"
    local td = acTzjhLogSD:new(data)
    local params = {layerNum = layerNum, titleStr = getlocal("ac_tzjh_log"), width = 540, height = 610}
    td:init(params)
end

-- 奖励预览
function acTzjhVoApi:showRewardSD(layerNum)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhRewardSD"
    local td = acTzjhRewardSD:new()
    local titleStr = getlocal("ac_ryml_tab1")
    local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 758, noTouch=true}
    td:init(params)
end

-- 队列解锁弹板
function acTzjhVoApi:showUsePropSD(layerNum,item,callfunc,tipStr,markKey)
	if self:isRewardTime(true) then
        do return end
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acTzjhUsePropSD"
    local td = acTzjhUsePropSD:new(item,callfunc,tipStr)
    local params = {layerNum = layerNum, titleStr = getlocal("dialog_title_prompt"), width = 540, height = 390, markKey = markKey}
    td:init(params)
end
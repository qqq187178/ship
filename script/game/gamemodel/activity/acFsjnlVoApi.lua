-- 活动 仿生聚能炉
acFsjnlVoApi={
	rankList = nil,
}

function acFsjnlVoApi:getAcVo()
	return activityVoApi:getActivityVo("fsjnl")
end

function acFsjnlVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acFsjnlVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acFsjnlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.last then
		isToday=G_isToday(vo.last)
	end
	return isToday
end

function acFsjnlVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acFsjnlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFsjnlVoApi:canReward()
	if self:getRechargeCanRewardNum() > 0 then
		return true
	end
	if self:checkTaskCanReward() == true then
		return true
	end
	return false
end

function acFsjnlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acFsjnlVoApi:getActiveDate()
	local vo=self:getAcVo()
	return vo.st,vo.et-86400
end

function acFsjnlVoApi:getDisplayDate()
	local vo=self:getAcVo()
	return G_getWeeTs(vo.et-40000), vo.et
end

function acFsjnlVoApi:checkIsDisplayStatus()
	local st, et = self:getDisplayDate()
	if base.serverTime >= st and base.serverTime < et then
		return true
	else
		return false
	end
end

function acFsjnlVoApi:requestLottery(callBack,num,free)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.fsjnl then
            self:updateData(sData.data.fsjnl)
			G_dadian2("acFsjnl_lotteryNum_"..num, 1)
			if sData.data.fsjnl and sData.data.fsjnl.clintres and sData.data.fsjnl.clintres[2] then
				for k, v in pairs(sData.data.fsjnl.clintres[2]) do
					local vo = FormatItem(v,nil,true)[1]
					if vo then
						G_addPlayerAward(vo.type,vo.key,vo.id,tonumber(vo.num))
					end
				end
			end
            if callBack then
            	callBack(sData.data.fsjnl.clintres)
            end
        end
    end
    socketHelper:fsjnl_lottery(requestCallBack,num,free)
end

function acFsjnlVoApi:requestBuyItem(callBack,num)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
			if sData.data and sData.data.fsjnl then
				self:updateData(sData.data.fsjnl)
				if sData.data.fsjnl.reward then
					FormatItem2(sData.data.fsjnl.reward, true, true)
				end
				playerVoApi:setGems(playerVoApi:getGems() - self:getCfg("buy")[1]*num)
			end
			G_dadian2("acFsjnl_buyPropNum", num)
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fsjnl_lotteryBuyItem(requestCallBack,num)
end

function acFsjnlVoApi:requestLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if callBack then
            	callBack(sData.data.log)
            end
        end
    end
    socketHelper:fsjnl_lotteryLog(requestCallBack)
end

function acFsjnlVoApi:requestTaskRwd(callBack,taskKey,lv)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.fsjnl then
				self:updateData(sData.data.fsjnl)
				if sData.data.fsjnl.reward then
					FormatItem2(sData.data.fsjnl.reward,true,true)
				end
				G_dadian2("acFsjnl_taskReward_"..taskKey..lv, 1)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fsjnl_taskRwd(requestCallBack,taskKey,{lv})
end

function acFsjnlVoApi:requestRank(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data.rlist then
				self:setRankList(sData.data.rlist)
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fsjnl_rank(requestCallBack)
end

function acFsjnlVoApi:requestRankRwd(callBack,rank)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.fsjnl then
				self:updateData(sData.data.fsjnl)
				if sData.data.fsjnl.reward then
					FormatItem2(sData.data.fsjnl.reward,true,true)
				end
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fsjnl_rankRwd(requestCallBack,rank)
end

function acFsjnlVoApi:requestRechargeRwd(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
			if sData.data and sData.data.fsjnl then
				self:updateData(sData.data.fsjnl)
				if sData.data.fsjnl.reward then
					FormatItem2(sData.data.fsjnl.reward,true,true)
				end
			end
            if callBack then
            	callBack()
            end
        end
    end
    socketHelper:fsjnl_rechargeRwd(requestCallBack)
end

function acFsjnlVoApi:showLogSD(layerNum,parent)
    local function showDialog(list)
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlLogSD"
        local td=acFsjnlLogSD:new()
        local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("acFsjnl_logTitle"), width=530, height=650, logList=list}
        td:init(params)
    end
	acFsjnlVoApi:requestLog(showDialog)
end

function acFsjnlVoApi:showRwdDisplaySD(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlRwdDisplaySD"
    local td=acFsjnlRwdDisplaySD:new()
    local params = {layerNum=layerNum, parent=parent, titleStr=getlocal("ac_ryml_tab1"), width=530, height=530}
    td:init(params)
end

function acFsjnlVoApi:showLotteryRwdSD(layerNum,parent,clintres)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlLotteryRwdSD"
    local td=acFsjnlLotteryRwdSD:new()
    local height = 650
    local params = {layerNum=layerNum, parent=parent, width=G_SW, height=height, clintres=clintres, bkg="acFsjnl_reward_bg.png", bkgRect=CCRect(0, 340, G_SW, 2), blackOpacity=255}
    td:init(params)
end

function acFsjnlVoApi:showTaskRwdSD(layerNum,parent,taskIdx,callBack)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlTaskLvRwdSD"
    local td=acFsjnlTaskLvRwdSD:new()
    local params = {layerNum=layerNum, parent=parent, width=530, height=600, titleStr=getlocal("acFsjnl_taskLvRwd"), operateCallBack=callBack, taskIdx=taskIdx}
    td:init(params)
end

function acFsjnlVoApi:showRankRewardSD(layerNum,parent)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlRankRewardSD"
	local td = acFsjnlRankRewardSD:new()
	local params = {layerNum = layerNum, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 538, height = 720}
	td:init(params)
end

function acFsjnlVoApi:getVoData(key)
	local vo=self:getAcVo()
	if vo and vo[key] then
		return vo[key]
	end
end

function acFsjnlVoApi:getTaskSchedule(key)
	local list = self:getVoData("task")
	if list and list[key] then
		return list[key]
	end
	return 0
end

function acFsjnlVoApi:getTaskRewardFlag(taskKey,lv)
	local data = self:getVoData("taskFlag")
	if data and data[taskKey] then
		for k, v in pairs(data[taskKey]) do
			if v == lv then
				return 1
			end
		end
	end
	return 0
end

-- 任务状态 0=未完成 1=可领取 2=已领取完
function acFsjnlVoApi:getTaskStatus(taskIdx,lv)
	local cfg = self:getCfg("dtask")[taskIdx]
	if cfg and cfg[lv] then
		local taskKey = cfg[lv].key
		local curExp = self:getTaskSchedule(taskKey)
		local needExp = cfg[lv].num
		if curExp >= needExp then
			if self:getTaskRewardFlag(taskKey, lv) == 0 then
				return 1
			else
				return 2
			end
		else
			return 0
		end
	end
	return 0
end

function acFsjnlVoApi:getEnergyPercent()
    local item = self:getScoreItem()
    local score = self:getPropNum(item.key)
    return score / self:getCfg("progress"), score
end

-- 充值将领可领取次数
function acFsjnlVoApi:getRechargeCanRewardNum()
    return self:getVoData("rechargeRwdNum") or 0
end

function acFsjnlVoApi:getLotteryItem()
    return FormatItem(self:getCfg("item"))[1]
end

function acFsjnlVoApi:getScoreItem()
    return FormatItem(self:getCfg("jnpoints"))[1]
end

function acFsjnlVoApi:getRankItem()
    return FormatItem(self:getCfg("rankpoints"))[1]
end

function acFsjnlVoApi:getPropNum(key)
    return self:getVoData(key) or 0
end

function acFsjnlVoApi:checkHasFree()
    if self:getVoData("free") == 0 then
        return true
    else
        return false
    end
end

-- 抽奖道具可购买数量
function acFsjnlVoApi:getBuyNumLeft()
    return self:getCfg("buy")[2] - self:getVoData("buyNum")
end

-- 获取当前任务等级
function acFsjnlVoApi:getTaskLv(taskIdx)
	local cfg = self:getCfg("dtask")[taskIdx]
	local lv = 0
	local curExp, lvUpNeed, curCfg, totalExp, lastNeed = nil, nil, nil, nil, nil
	if cfg then
		for k, v in pairs(cfg) do
			if totalExp == nil then
				totalExp = self:getTaskSchedule(v.key)
				curExp = totalExp
			end
			if totalExp >= v.num then
				lv = k
				curCfg = v
				lvUpNeed = v.num - (lastNeed or 0)
				lastNeed = v.num
				if k == #cfg then
					curExp = lvUpNeed
				end
			else
				curCfg = v
				lvUpNeed = v.num
				if lastNeed then
					curExp = totalExp - lastNeed
					lvUpNeed = lvUpNeed - lastNeed
				end
				do break end
			end
		end
	end
	return lv, curExp, lvUpNeed, curCfg
end

function acFsjnlVoApi:getTaskDescStr(taskCfg)
	local bRet = ""
	local params = {}
	if taskCfg.key == "au5" or taskCfg.key == "au6" then
		for k, v in pairs(taskCfg.par1) do
			table.insert(params, getlocal("alienArms_shipColor"..v))
		end
		for k, v in pairs(taskCfg.exp) do
			table.insert(params, v)
		end
	else
		table.insert(params, taskCfg.par1)
		table.insert(params, taskCfg.exp)
	end
	bRet = getlocal("acFsjnl_taskDesc_"..taskCfg.key, params)
	return bRet
end

-- 是否领过排行榜奖励
function acFsjnlVoApi:checkRankRwdFlag()
	local rank = self:getVoData("rankRwdFlag")
	if rank and rank > 0 then
		return true
	end
	return false
end

function acFsjnlVoApi:showBuyLotteryPropSD(layerNum, rCallBack)
	local function selectNumCallBack(selectNum)
		self:requestBuyItem(rCallBack,selectNum)
	end
	local params = {} -- newSmall的基础参数
	params.layerNum = layerNum
	params.titleStr = " "
	params.width = 540
	params.height = 500
	params.jpgBg = true

	params.dataTb = {} -- newSmall的特殊处理参数
	params.dataTb.selectCallBack = selectNumCallBack
	params.dataTb.item = self:getLotteryItem()
	params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("code_gift")}
	params.dataTb.selectMax = self:getBuyNumLeft()
	params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
	params.dataTb.costItem = { pic = "IconGold.png", num = self:getCfg("buy")[1], scale = 1}
	
	G_showSelectNumNewSD(params)
end

function acFsjnlVoApi:getMyRankScore()
	local item = self:getRankItem()
	return self:getPropNum(item.key)
end

function acFsjnlVoApi:checkTaskIdxCanReward(taskIdx)
	local cfg = self:getCfg("dtask")[taskIdx]
	if cfg then
		for k, v in pairs(cfg) do
			if self:getTaskStatus(taskIdx,k) == 1 then
				return true
			end
		end
	end
	return false
end

function acFsjnlVoApi:checkTaskCanReward()
	local cfg = self:getCfg("dtask")
	if cfg then
		for k, v in pairs(cfg) do
			if self:checkTaskIdxCanReward(k) == true then
				return true
			end
		end
	end
	return false
end

function acFsjnlVoApi:setRankList(list)
	self.rankList = list
end

function acFsjnlVoApi:getRankList()
	return self.rankList or {}
end
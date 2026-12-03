acNqctVoApi={
	
}

function acNqctVoApi:getAcVo()
	return activityVoApi:getActivityVo("nqct")
end

function acNqctVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNqctVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acNqctVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acNqctVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNqctVoApi:canReward()
	local hasReward = false
	for i = 1, 2 do
		hasReward = self:checkHasAward(i)
		if hasReward == true then
			break
		end
	end
	return hasReward
end

function acNqctVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNqctVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

-- 总经验值
function acNqctVoApi:getTotalExp()
	local totalExp = 0
	local vo=self:getAcVo()
	if vo and vo.exp then
		totalExp = vo.exp
	end
	return totalExp
end

-- 特别奖励是否解锁
function acNqctVoApi:checkSpecialRewawrdUnlock(isZg)
	local unlock = false
	local vo=self:getAcVo()
	if vo and vo.u then
		unlock = (vo.u ~= 0)
	end
	if isZg == true then
		if vo and vo.ch then
			unlock = (vo.ch ~= 0)
		end
	end
	return unlock
end

-- 饲料道具的配置
function acNqctVoApi:getPropCfg()
	local vo=self:getAcVo()
	local reward
	if vo and vo.acCfg then
		reward = FormatItem(vo.acCfg.drawProp)[1]
	end
	return reward
end

-- 饲料数量
function acNqctVoApi:getPropNum()
	local reward = self:getPropCfg()
	local num = 0
	if reward then
		num = bagVoApi:getItemNumId(reward.id)
	end
	return num
end


-- 等级奖励的配置
function acNqctVoApi:getLvRewardCfg()
	local lvRewardList = {}
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		lvRewardList = vo.acCfg.lvRewardList
	end
	return lvRewardList
end

-- 金牛最大等级
function acNqctVoApi:getMaxLv()
	local maxLv = 0
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		maxLv = #self:getLvRewardCfg()
	end
	return maxLv
end

-- 当前的金牛等级
function acNqctVoApi:getCurLv()
	local vo=self:getAcVo()
	local curLv = 0 -- 当前等级
	local nextLv = 1 -- 下一等级
	local lvUpNeedTotalExp -- 升到下一级需要的总经验值
	local leftExp -- 升级到下一级剩下的经验值
	local curTotalExp = acNqctVoApi:getTotalExp() -- 当前经验值

	local rewardList = self:getLvRewardCfg()
	local len = #rewardList
	if curTotalExp >= rewardList[len].exp then -- 满级
		curLv = len
		nextLv = len
	else -- 中间的等级
		for i = 1, len do
			if rewardList[i].exp > curTotalExp then
				curLv = i - 1
				nextLv = i
				local beforExp = 0
				if rewardList[i-1] then
					beforExp = rewardList[i-1].exp
				end
				lvUpNeedTotalExp = rewardList[i].exp
				leftExp = curTotalExp - beforExp
				break
			end
		end
	end

	return curLv, nextLv, lvUpNeedTotalExp, leftExp
end

-- 牛当前是什么阶段（1，2，3 -- 对应showType字段）
function acNqctVoApi:getCurStage()
	local vo=self:getAcVo()
	local stage = 1
	local curLv = self:getCurLv()
	local rewardList = self:getLvRewardCfg()
	for i = 1, #rewardList do
		if curLv == rewardList[i].lv then
			stage = rewardList[i].showType
			break
		end
	end
	return stage
end

-- 某个等级的后端奖励数据 type = 1 普通奖励 type = 2 特别奖励
function acNqctVoApi:getRewardSDate(lv, type)
	local vo=self:getAcVo()
	local rewardState = 0 -- 默认没领
	if vo.r and vo.r[lv] then
		if type == 1 then
			rewardState = vo.r[lv][1]
		elseif type == 2 then
			rewardState = vo.r[lv][2]
		elseif type == 3 then
			rewardState = vo.r[lv][3]
		end
	end
	return rewardState
end

-- 某个等级的奖励状态 type = 1 普通奖励 type = 2 特别奖励
function acNqctVoApi:getAwardState(lv, type)
	-- 0 等级不够 1 等级够可领取 2 已经领取 3 特别奖励没解锁
	local state = 0
	local vo = self:getAcVo()
	local curLv = self:getCurLv() -- 当前等级
	local unlock = self:checkSpecialRewawrdUnlock() -- 特别奖励是否解锁
	local zgUnlock = self:checkSpecialRewawrdUnlock(true) -- 特别奖励解锁状态
	local sData = self:getRewardSDate(lv, type) -- 奖励的后端数据

	if unlock == false and type == 2 then -- 没解锁
		state = 3
	elseif zgUnlock == false and type == 3 then
		state = 3
	else
		if curLv < lv then -- 等级不够
			state = 0
		else -- 等级够的
			if sData == 0 then -- 没领
				state = 1
			else -- 领过了
				state = 2
			end
		end
	end
	return state
end

-- 是否有可领取的普通奖励（特别奖励）1 普通奖励 2 特别奖励
function acNqctVoApi:checkHasAward(type)
	local hasReward = false
	local vo = self:getAcVo()
	local unlock = self:checkSpecialRewawrdUnlock() -- 特别奖励是否解锁
	if unlock == false and type == 2 then
		hasReward = false
	else
		local rewardList = self:getLvRewardCfg()
		for i = 1, #rewardList do
			if self:getAwardState(i, type) == 1 then
				hasReward = true
				break
			end
		end
	end
	return hasReward
end

-- 刷新
function acNqctVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nqct then
			self:updateData(sData.data.nqct)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:nqct_refresh(requestCallBack)
end

-- 喂养
function acNqctVoApi:feed(num, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nqct then
			self:updateData(sData.data.nqct)
			G_dadian2("ac_nqct_feed", num) -- 打点
            if callBack then
            	callBack(sData.data.nqct)
            end
        end
    end
	socketHelper:nqct_feed(num, requestCallBack)
end

-- 解锁
function acNqctVoApi:unlock(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nqct then
			self:updateData(sData.data.nqct)
			G_dadian2("ac_nqct_unlock", 1) -- 打点
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:nqct_unlock(requestCallBack)
end

-- 领奖
function acNqctVoApi:reward(rewardIndex, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.nqct then
			self:updateData(sData.data.nqct)
			G_dadian2("ac_nqct_reward_"..rewardIndex, 1) -- 打点
			FormatItem2(sData.data.nqct.reward,true,true)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:nqct_getReward(rewardIndex, requestCallBack)
end

-- 牛气冲天主界面
function acNqctVoApi:showDialog(layerNum, refreshCallFunc)
	local acTitle=zdyhdzVoApi:getAcNameByKey("nqct")
	if acTitle == "" or acTitle == nil then
		acTitle = "activity_nqct_title"
	end
	local openDialog=acNqctDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end



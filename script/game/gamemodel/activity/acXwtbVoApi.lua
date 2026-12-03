acXwtbVoApi={
	
}

function acXwtbVoApi:getAcVo()
	return activityVoApi:getActivityVo("xwtb")
end

function acXwtbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXwtbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXwtbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acXwtbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acXwtbVoApi:canReward()
	return self:canReward_tab2()
end

function acXwtbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 活动时间的字符串
function acXwtbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 获取任务数据
function acXwtbVoApi:getAllTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[k]
		local sortIdx=cfg.index
		local originIndex=k
		local taskAwardState = self:getTaskAwardState(k)
		if cfg.type=="lc" then
			sortIdx=cfg.index - 100 --充值第一位
		elseif taskAwardState == 2 then  -- 完成的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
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

-- 判断当前配置有没有秘宝层
function acXwtbVoApi:checkHasSuperRewardLayer()
	local vo=self:getAcVo()
	local hasSuperReward = false
	if vo and vo.acCfg and vo.acCfg.giftPerFloor ~= nil and vo.acCfg.giftPerFloor > 0 then
		hasSuperReward = true
	end
	return hasSuperReward
end

-- 是不是秘宝层
function acXwtbVoApi:isSuperAwardRound()
	local vo=self:getAcVo()
	local timesCfg = vo.acCfg.giftPerFloor -- 秘宝层对应的倍数
	local isSuperAward = false
	local curRound = vo.lv -- 当前是多少层
	if curRound > 0 and timesCfg and curRound%timesCfg == 0 then
		isSuperAward = true
	end
	return isSuperAward
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 完成了
function acXwtbVoApi:getTaskAwardState(k) -- 第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]

		local taskSchedual = taskData[1]%taskCfg.value -- 进度
		local taskFinishNum = math.floor(taskData[1]/taskCfg.value) -- 任务完成次数
		local canGet = taskData[2] < taskFinishNum -- 领取状态
		if taskCfg.limit then
			canGet = taskData[2] < math.min(taskFinishNum, taskCfg.limit)
		end

		if taskCfg.limit and taskFinishNum >= taskCfg.limit then -- 完成次数达到最大
			if canGet then -- 奖励没领
				state = 1
			else
				state = 2
			end
		else -- 没完成呢
			if canGet then
				state = 1
			else
				state = 0
			end
		end
	end
	return state
end

-- 判断某个大奖是否能被选择
function acXwtbVoApi:checkCanSelect(superRewwardIndex)
	local canSelect = true
	local vo = self:getAcVo()
	for i = 1, #vo.acCfg.chooseRewardList do
		local superRewardCfg = vo.acCfg.chooseRewardList[i]
		if superRewardCfg.index == index then
			-- 层级限制
			local curLayer = vo.curLayer or 1 -- 当前层数
			if superRewardCfg.needLv and curLayer < superRewardCfg.needLv then
				canSelect = false
			end
			-- 数量限制
			local curSelectNum = vo.curSelTb[superRewardCfg.index] or 0 -- 当选所选奖励的已选择次数
			if superRewardCfg.limit and curSelectNum >= superRewardCfg.limit then
				canSelect = false
			end
		end
	end
	return canSelect
end

-- 是否有任务奖励可领取
function acXwtbVoApi:canReward_tab2()
	local vo=self:getAcVo()
	for k,v in pairs(vo.acCfg.taskList) do
		local taskCfg = vo.acCfg.taskList[k]
		if acXwtbVoApi:getTaskAwardState(taskCfg.index) == 1 then
			return true
		end
	end
	return false
end

-- 当前是否已经选择了大奖
function acXwtbVoApi:checkHasChoosed()
	local state = false
	local vo=self:getAcVo()
	if vo.b ~= 0 then
		state = true
	end
	return state
end

-- 所有奖励是不是都选完了
function acXwtbVoApi:checkAllGetLimit()
	local state = true
	local vo=self:getAcVo()
	if vo.acCfg.chooseRewardList then
		for k,v in pairs(vo.acCfg.chooseRewardList) do
			local rCfg = v
			local curNum = vo.binfo and vo.binfo[rCfg.index] or 0 -- 已经选择的次数
			if curNum < rCfg.limit then
				state = false
				break
			end
		end
	end

	if vo.acCfg.chooseRewardList2 then
		for k1,v1 in pairs(vo.acCfg.chooseRewardList2) do
			local rCfg = v1
			local curNum = vo.binfo2 and vo.binfo2[rCfg.index] or 0 -- 已经选择的次数
			if curNum < rCfg.limit then
				state = false
				break
			end
		end
	end


	return state
end

-- 道具获取途径的展示弹板
function acXwtbVoApi:showPropGetWaysSD(layerNum, titleStr, acType)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXwtbPropGetSD"
	local td = acXwtbPropGetSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 730, dataTb={acType=acType}}
	td:init(params)
end

-- 判断翻过牌没有
function acXwtbVoApi:checkIsNewTurn()
    local isNew = false
	local vo = self:getAcVo()
	if vo.n == 0 then
		isNew = true
	end
    return isNew
end

-- 判断某张牌的状态
-- status 0 没翻过 1 翻过
-- rewardIndex 翻到的是哪个奖励
function acXwtbVoApi:getCardStatus(index)
	local vo = self:getAcVo()
	local status = 0
	local rewardIndex = 0 -- 翻到的是那个奖励，对pool中的奖励顺序

	if vo.r2 and vo.r2[index] ~= 0 then
		status = 1
		rewardIndex = vo.r2[index]
	end
	return status, rewardIndex
end

-- 获取牌面中某个位置是否已经被翻过，以及对应的奖励内容
function acXwtbVoApi:getCardAwardByIndex(index)
	local vo = self:getAcVo()
    local cardStatus, rewardIndex = self:getCardStatus(index)
    local bRet = nil
    if cartStatus == 1 then
        local rwd = FormatItem(vo.acCfg.pool, nil, true)
        bRet = rwd[rewardIndex]
    end
    return bRet
end

-- 判断大奖是不是已经被抽中了
function acXwtbVoApi:hasGotBigReward()
    return false
end

-- 获取普通奖励已经抽中的次数 rewardIndex对应poolRewardList
function acXwtbVoApi:getCurGetNum(rewardIndex)
	local num = 0
	local vo = self:getAcVo()
	local tarItem = FormatItem(vo.acCfg.poolRewardList["r"..rewardIndex].r)[1]
	local poolReward = FormatItem(vo.acCfg.pool, true, true)
	for i = 1, #vo.r1 do
		if vo.r1[i] ~= 0 then
			local reward = poolReward[i]
			if tarItem.type == reward.type and tarItem.key == reward.key and tarItem.num == reward.num then
				num = num + 1
			end
		end
	end
	return num
end

function acXwtbVoApi:showDialog(layerNum, tabIndex)
	local vo=self:getAcVo()
	local acTitle="activity_xwtb2_title"
	local openDialog=acXwtbDialog:new(tabIndex)
	local tabArr = {getlocal('ac_xwtb_tab1'),getlocal('ac_xwtb_tab2')} 
	if vo.appear == 2 then
		tabArr = {getlocal('ac_xwtb2_tab1'),getlocal('ac_xwtb2_tab2')} 
	end
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabArr, nil, nil, getlocal(acTitle), true, layerNum+1);
	sceneGame:addChild(vd,layerNum + 1)
end

-- 选择大奖的弹板
function acXwtbVoApi:showSelectRewardSD(layerNum, dialogSize, callFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXwtbRewardDialog"
	local sd=acXwtbRewardDialog:new()
	sd:init(layerNum,dialogSize,callFunc)
end

-- 区分秘宝层的带两个页签的奖励选择弹板
function acXwtbVoApi:showSelectRewardWithTabSD(layerNum, callFunc)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acXwtbRewardWithTabSD"
	local tabArr = {getlocal("ac_xwtb_SD_tab1"), getlocal("ac_xwtb_SD_tab2")}
	local titleStr = getlocal("ac_concharge_lab2")
	local td = acXwtbRewardWithTabSD:new()
	local params = {layerNum = layerNum, titleStr = titleStr, width = 540, height = 760, dataTb={tabArr=tabArr, callFunc=callFunc}}
	td:init(params)
end
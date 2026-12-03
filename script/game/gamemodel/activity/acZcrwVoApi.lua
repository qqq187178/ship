acZcrwVoApi={
	
}

function acZcrwVoApi:getAcVo()
	return activityVoApi:getActivityVo("zcrw")
end

function acZcrwVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZcrwVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZcrwVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZcrwVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZcrwVoApi:canReward()
	return false
end

function acZcrwVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZcrwVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end
	return str
end

function acZcrwVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if acVo.acCfg and acVo.acCfg.levelLimit and playerVoApi:getPlayerLevel() >= acVo.acCfg.levelLimit then
			acVo.refreshTs = base.serverTime + 86400
			self:requestInitData()
		end
	end
end

-- 宝箱进度 返回的是可领奖的宝箱的总个数，包括领过的
function acZcrwVoApi:getBoxRewardPro()
	local vo = self:getAcVo()
	local boxNum = 0
	for i = 1, #vo.acCfg.scoreRewardList do
		local scoreRewardCfg = vo.acCfg.scoreRewardList[i]
		if scoreRewardCfg and vo.s and scoreRewardCfg.score <= vo.s then
			boxNum = boxNum + 1
		end
	end
	return boxNum
end

-- 积分宝箱是否可领取
function acZcrwVoApi:checkCanGetBoxReward(boxIndex)
	local vo = self:getAcVo()
	local canGet = false
	local scoreRewardCfg = vo.acCfg.scoreRewardList[boxIndex]
	if vo.s and scoreRewardCfg.score <= vo.s and self:isDrawn(boxIndex) == false then
		canGet = true
	end
	return canGet
end

-- 判断某个宝箱是否领取过
function acZcrwVoApi:isDrawn(boxIndex)
	local vo=self:getAcVo()
	local hasDrawn = false;
	if vo and vo.box and vo.box[boxIndex] == 1  then
		hasDrawn = true;
	end
	return hasDrawn
end

-- 获取任务数据 g -- 哪个分组
function acZcrwVoApi:getTaskInfo(g)
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskRewardList[g]) do
		local cfg=v
		local info=vo.task[g][cfg.index]
		local sortIdx=cfg.index
		local taskAwardState = self:getTaskAwardState(g, k)
		if taskAwardState == 2 then  -- 领过奖励的
			sortIdx=cfg.index+1000
		elseif taskAwardState == 1 then -- 可领奖的
			sortIdx=cfg.index+10
		else -- 其他的
			sortIdx=cfg.index+100
		end
		table.insert(tb, {cfg=cfg, info=info, sortIdx=sortIdx})
	end

	local function sortFun(a,b)
		return a.sortIdx<b.sortIdx
	end
	table.sort(tb, sortFun)
	return tb
end

-- 判断任务奖励是否可领取 0 未完成 1 可领取但是没领取 2 领完了
function acZcrwVoApi:getTaskAwardState(g, k) -- 第几组第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[g] and vo.task[g][k] then
		local taskData = vo.task[g][k]
		local taskCfg = vo.acCfg.taskRewardList[g][k]
		if taskData[1] >= taskCfg.value then -- 完成了
			if taskData[2] == 0 then
				state = 1 -- 没领
			else
				state = 2 -- 领完的
			end
		else -- 没完成
			state = 0
		end
	end
	return state
end

-- 初始化活动数据
function acZcrwVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zcrw then
            self:updateData(sData.data.zcrw)
            if callBack then
            	callBack()
            end
        end
		if ret == true and sData.data.alien then
			local prop = sData.data.alien.prop
			require("luascript/script/game/gamemodel/alienTech/alienTechVoApi")
			alienTechVoApi:setAlienResByType("r4",prop.r4)
			alienTechVoApi:setAlienResByType("r5",prop.r5)
			alienTechVoApi:setAlienResByType("r6",prop.r6)
		end
    end
	socketHelper:zcrw_refresh(requestCallBack)
end

-- 领取宝箱奖励
function acZcrwVoApi:getBoxReward(i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zcrw then
			self:updateData(sData.data.zcrw)
			G_dadian2("ac_zcrw_getBoxReward_"..i, 1) -- 领箱子打点
			if sData.data.zcrw.reward then
				FormatItem2(sData.data.zcrw.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:zcrw_getBoxReward(i, requestCallBack)
end

-- 领取任务奖励
function acZcrwVoApi:getTaskReward(g, i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.zcrw then
			self:updateData(sData.data.zcrw)
			G_dadian2("ac_zcrw_getTaskReward_"..g.."_"..i, 1) -- 领任务奖励打点
			if sData.data.zcrw.reward then
				FormatItem2(sData.data.zcrw.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:zcrw_getTaskReward(g, i, requestCallBack)
end

-- 打开宝箱奖励预览界面 todo
function acZcrwVoApi:openBoxRewardPreviewDialog(tag, reward, layerNum, btnStr, callBack)
	do return end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acHgwjBoxRewardPreviewDialog"
	local td=acHgwjBoxRewardPreviewDialog:new()
	local award = FormatItem(reward,nil,true)
    local dialog=td:init("aD_smallBg.png",CCSizeMake(550,350),false,layerNum,award,btnStr,tag,callBack)
    sceneGame:addChild(dialog,layerNum)
end

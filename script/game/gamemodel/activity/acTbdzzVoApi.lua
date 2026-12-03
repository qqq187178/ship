acTbdzzVoApi = {
	flag={0,0,0},
	isToday=true,
	lastListTime=0,
}

function acTbdzzVoApi:clearAll()
	self.flag={0,0,0}
	self.isToday=true
	self.lastListTime=0
end


function acTbdzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("tbdzz")
end

function acTbdzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acTbdzzVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.l then
		isToday=G_isToday(vo.l)
	end
	return isToday
end

function acTbdzzVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acTbdzzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acTbdzzVoApi:canReward()
	return false
end

function acTbdzzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acTbdzzVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

-- 刷新的flag
function acTbdzzVoApi:getFlag(idx)
	return self.flag[idx]
end
function acTbdzzVoApi:setFlag(idx,value)
	if idx then
		if value then
			self.flag[idx]=value
		else
			self.flag[idx]=1
		end
	else
		if value then
			self.flag={value,value,value}
		else
			self.flag={1,1,1}
		end

	end
end

-- 获取所有的任务数据
function acTbdzzVoApi:getTaskInfo()
	local vo=self:getAcVo()
	local tb={}
	for k,v in pairs(vo.acCfg.taskList) do
		local cfg=v
		local info=vo.task[cfg.index]
		local sortIdx=cfg.index
		local taskAwardState = self:getTaskAwardState(k)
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
function acTbdzzVoApi:getTaskAwardState(k) -- 第几组第几个任务
	local state = 0
	local vo=self:getAcVo()
	if vo and vo.task and vo.task[k] then
		local taskData = vo.task[k]
		local taskCfg = vo.acCfg.taskList[k]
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

-- 获取抽奖道具数量
function acTbdzzVoApi:getItemNum()
	local vo = self:getAcVo()
	local itemCfg = FormatItem(vo.acCfg.needProp)[1]
	local itemCount = bagVoApi:getItemNumId(itemCfg.id)
	if vo and vo.tbdzz_p1 and vo.appear and vo.appear == 3 then
        itemCount = vo.tbdzz_p1
    end
	return itemCount
end

-- 抽奖次数够奖励的箱子的个数
function acTbdzzVoApi:getBoxCanGetNum()
	local vo = self:getAcVo()
	local boxNum = 0
	for i = 1, #vo.acCfg.rewardList do
		local boxRewardCfg = vo.acCfg.rewardList[i]
		if boxRewardCfg and vo.n and boxRewardCfg.needNums <= vo.n then
			boxNum = boxNum + 1
		end
	end
	return boxNum
end

-- 宝箱是否可领取
function acTbdzzVoApi:checkCanGetBoxReward(boxIndex)
	local vo = self:getAcVo()
	local canGet = false
	local boxRewardCfg = vo.acCfg.rewardList[boxIndex]
	if vo.n and boxRewardCfg.needNums <= vo.n and self:isDrawn(boxIndex) == false then
		canGet = true
	end
	return canGet
end

-- 判断某个宝箱是否领取过
function acTbdzzVoApi:isDrawn(boxIndex)
	local vo=self:getAcVo()
	local hasDrawn = false;
	if vo and vo.box and vo.box[boxIndex] == 1  then
		hasDrawn = true;
	end
	return hasDrawn
end

-- 初始化活动数据
function acTbdzzVoApi:requestInitData(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.tbdzz then
            self:updateData(sData.data.tbdzz)
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:tbdzz_refresh(requestCallBack)
end

-- 领取任务奖励
function acTbdzzVoApi:getTaskReward(i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.tbdzz then
			G_dadian2("ac_tbdzz_getTaskReward_"..i, 1) -- 领任务奖励打点
			self:updateData(sData.data.tbdzz)
			if sData.data.tbdzz.reward then
				FormatItem2(sData.data.tbdzz.reward,true,true)
			end
			if callBack then
            	callBack()
            end
        end
    end
	socketHelper:tbdzz_task(i, requestCallBack)
end

-- 探宝大作战抽奖 n 连续抽几次（1或者10）
function acTbdzzVoApi:tbdzzLottery(n, callBack)
	local function requestCallBack(fn,data)
		local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.tbdzz then
			-- 抽奖打点
			if n > 1 then -- 十连抽打点
				G_dadian2("ac_tbdzz_tenDraw", 1)
			else -- 单抽打点
				G_dadian2("ac_tbdzz_oneDraw", 1)
			end
			self:updateData(sData.data.tbdzz)
			if callBack then
				callBack(sData.data.tbdzz.reward, sData.data.tbdzz.hReward)
            end
        end
    end
	socketHelper:tbdzz_lottery(n, requestCallBack)
end

-- 领箱子奖励
function acTbdzzVoApi:getBoxReward(i, callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.tbdzz then
			G_dadian2("ac_tbdzz_getBoxReward_"..i, 1) -- 领箱子奖励打点
			self:updateData(sData.data.tbdzz)
			if sData.data.tbdzz.reward then
				FormatItem2(sData.data.tbdzz.reward,true,true)
			end
            if callBack then
            	callBack()
            end
        end
    end
	socketHelper:tbdzz_box(i, requestCallBack)
end

-- 探宝大作战抽奖日志
function acTbdzzVoApi:getLog(callBack)
	local function requestCallBack(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.report then
			self:updateData(sData)
			if sData.data.report and #sData.data.report==0 then
				smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_bjbz_no_history"),30)
				do return end
			else
				if callBack then
					callBack(sData.data.report)
				end
			end
        end
    end
	socketHelper:tbdzz_log(requestCallBack)
end
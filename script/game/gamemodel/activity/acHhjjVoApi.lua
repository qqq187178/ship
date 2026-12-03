acHhjjVoApi={
	
}

function acHhjjVoApi:getAcVo()
	return activityVoApi:getActivityVo("hhjj")
end

function acHhjjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHhjjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHhjjVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.get then
		for k,v in pairs(vo.get) do
			local canRd=self:canRewardByDay(k)
			if canRd==true then
				return true
			end
		end
	end
	return false
end

-- 当前是第几天 领奖之前是-1，-2，领奖开始第一天是1
function acHhjjVoApi:getCurDay()
	local vo=self:getAcVo()
	local curDay=math.ceil((base.serverTime-vo.st)/(24*3600))
	local proDay=vo.acCfg.unlockLimitDays
	if curDay<=proDay then
		return -1*curDay
	else
		return curDay-proDay
	end
end

function acHhjjVoApi:canRewardByDay(day)
	local vo=self:getAcVo()
	local curDay=self:getCurDay()
	if curDay>0 then
		-- G_dayin(vo.get)
		-- G_dayin(vo.unlock)
		-- print(day)
		-- print(curDay)
		if vo.get and vo.get[day] and vo.get[day][curDay] and vo.get[day][curDay][1]==0 and vo.unlock and vo.unlock[day]==1 then
			return true
		end
	else
		return false
	end
end

function acHhjjVoApi:showReward(layerNum, callBack, six)
  local sd=acHhjjRewardDialog:new()
  sd:init(layerNum+1, callBack, six)
end

function acHhjjVoApi:showDialog(layerNum,version,titleKey)
	local acTitle="activity_hhjj_title"
	local openDialog=acHhjjDialog:new()
	local acVo=acHhjjVoApi:getAcVo()
	if acVo.version and acVo.version==2 then
		acTitle = "activity_hhjj_title_v5"
		openDialog = acHhjjDialog_v2:new()
	end
	if titleKey then
		acTitle = titleKey
	end
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end


acRjdjVoApi={
	
}

function acRjdjVoApi:getAcVo()
	return activityVoApi:getActivityVo("rjdj")
end

function acRjdjVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRjdjVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRjdjVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acRjdjVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRjdjVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.boxState then
		for k, v in pairs(vo.boxState) do
			if v == "2" then
				return true
			end
		end
	end
	return false
end

function acRjdjVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRjdjVoApi:getCurDay()
	local vo=self:getAcVo()
	local curDay = 1
	local maxDay = 5
	if vo and vo.acCfg then
		maxDay = #vo.acCfg.taskList

		curDay = math.min(vo.d, maxDay)
	end
	return curDay
end

function acRjdjVoApi:showMainDialog(layerNum, closeCallFunc)
	local acTitle="activity_rjdj_title"
    require("luascript/script/game/scene/gamedialog/activityAndNote/acRjdjDialog")
	local openDialog=acRjdjDialog:new(closeCallFunc)
	self.opendl = openDialog
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end


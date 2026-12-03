acRjdj2VoApi={
	
}

function acRjdj2VoApi:getAcVo()
	return activityVoApi:getActivityVo("rjdj2")
end

function acRjdj2VoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acRjdj2VoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acRjdj2VoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

-- 活动时间的字符串
function acRjdj2VoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
	return str
end

function acRjdj2VoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRjdj2VoApi:canReward()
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

function acRjdj2VoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acRjdj2VoApi:showDialog(layerNum, closeCallFunc, titleKey)
	self:showMainDialog(layerNum, closeCallFunc, titleKey)
end

function acRjdj2VoApi:showMainDialog(layerNum, closeCallFunc)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end
	
	local acTitle="activity_rjdj2_title_v2"
	if titleKey and titleKey ~= "" then
		acTitle = titleKey
	end
    require("luascript/script/game/scene/gamedialog/activityAndNote/acRjdj2Dialog")
	local openDialog=acRjdj2Dialog:new(closeCallFunc)
	self.opendl = openDialog
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum+1)
end


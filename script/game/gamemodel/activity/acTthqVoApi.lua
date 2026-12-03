acTthqVoApi={
	
}

function acTthqVoApi:getAcVo()
	return activityVoApi:getActivityVo("tthq")
end

function acTthqVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acTthqVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acTthqVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acTthqVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 今天是否可以领奖
function acTthqVoApi:canReward()
    local vo=self:getAcVo()
    if vo and vo.last ~= nil and vo.last<G_getWeeTs(base.serverTime) and base.serverTime<=vo.et then
        return true
    else
        return false
    end
end

function acTthqVoApi:getAndUpdateData()
	return false
end

function acTthqVoApi:getCfg()
	require "luascript/script/config/gameconfig/tthqCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return tthqCfg.cfg1
	end
end

function acTthqVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acTthqVoApi:showDialog(layerNum, refreshCallFunc,titleKey)
	local vo=self:getAcVo()
	local acTitle= titleKey or zdyhdzVoApi:getAcNameByKey("tthq")
	local openDialog
	if vo.appear == 4 or vo.appear == 5 or vo.appear == 6 or vo.appear == 7 or vo.appear == 8 or vo.appear == 9 or vo.appear == 10 or vo.appear == 11 or vo.appear == 12 or vo.appear >= 13 then	
		openDialog= acTthqDialog_Thanksgiving:new(layerNum,refreshCallFunc)
	else
		openDialog=acTthqDialog:new(layerNum,refreshCallFunc)
	end
	local vd
	if vo and (vo.version == 5 or vo.version == 6) then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layerNum, {bgUseParam=true});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	end
	sceneGame:addChild(vd,layerNum + 1)
end

acBzdlVoApi={
	
}

function acBzdlVoApi:getAcVo()
	return activityVoApi:getActivityVo("bzdl")
end

function acBzdlVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acBzdlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBzdlVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acBzdlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acBzdlVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.s and vo.day and vo.gemNum and vo.acCfg then
		if vo.gemNum < vo.acCfg.chargeGems then
			return false
		end
		for k, v in pairs(vo.s) do
			if k <= vo.day then
				if v[2] > 0 then
					return true
				end
			end
		end
	end
	return false
end

function acBzdlVoApi:getAndUpdateData(cB)
	local vo=self:getAcVo()
	if vo and base.serverTime < vo.et and base.serverTime > vo.st then
		local function realSwitchSubTab(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret == true and sData.data.bzdl then
				self:updateData(sData.data.bzdl)
				
				if cB then
					cB()
				end
			end
		end
		socketHelper:bzdl_refresh(realSwitchSubTab)
	end
end

function acBzdlVoApi:getCfg()
	require "luascript/script/config/gameconfig/bzdlCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return bzdlCfg.cfg1
	end
end

function acBzdlVoApi:showDialog(layerNum)
	local vo=self:getAcVo()
	local openDialog=acBzdlDialog:new()
	local vd = openDialog:init("ac_bzdl_bgLayer.png", nil, CCSizeMake(540, 830), nil, CCRect(168, 86, 10, 10), nil, nil, nil, nil, true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acBzdlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acBzdlVoApi:showQuickIcon()
	if acBzdlVoApi:acIsStop() == false then
		local vo=self:getAcVo()
		if vo and (vo.showIcon == nil or vo.showIcon == 1) then
			return true
		end
	end
	return false
end

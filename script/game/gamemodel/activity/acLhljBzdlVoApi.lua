acLhljBzdlVoApi={
	
}

function acLhljBzdlVoApi:getAcVo()
	return activityVoApi:getActivityVo("lhljBzdl")
end

function acLhljBzdlVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acLhljBzdlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acLhljBzdlVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acLhljBzdlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLhljBzdlVoApi:canReward()
	local vo=self:getAcVo()
	if vo and vo.s and vo.day and vo.gemNum and vo.acCfg then
		if vo.gemNum == 0 then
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

function acLhljBzdlVoApi:getAndUpdateData(cB)
	local vo=self:getAcVo()
	if vo and base.serverTime < vo.et and base.serverTime > vo.st then
		local function realSwitchSubTab(fn, data)
			local ret, sData = base:checkServerData(data)
			if ret == true and sData.data.lhljBzdl then
				self:updateData(sData.data.lhljBzdl)
				
				if cB then
					cB()
				end
			end
		end
		socketHelper:lhljBzdl_refresh(realSwitchSubTab)
	end
end

function acLhljBzdlVoApi:getCfg()
	require "luascript/script/config/gameconfig/lhljBzdlCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return lhljBzdlCfg.cfg1
	end
end

function acLhljBzdlVoApi:showDialog(layerNum)
	local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.lhljBzdl then
            acLhljBzdlVoApi:updateData(sData.data.lhljBzdl)
            local vo=self:getAcVo()
		    local td = acLhljBzdlDialog:new()
		    local params = {layerNum = layerNum+1, titleStr = "", width = G_SW, height = G_SH}
		    td:init(params)
        end
    end
    socketHelper:lhljBzdl_refresh(realSwitchSubTab)
end

function acLhljBzdlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acLhljBzdlVoApi:showQuickIcon()
	if acLhljBzdlVoApi:acIsStop() == false then
		local vo=self:getAcVo()
		if vo and (vo.showIcon == nil or vo.showIcon == 1) then
			return true
		end
	end
	return false
end

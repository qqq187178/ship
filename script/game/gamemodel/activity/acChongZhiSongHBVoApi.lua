acChongZhiSongHBVoApi = {
}

function acChongZhiSongHBVoApi:getAcVo()
	return activityVoApi:getActivityVo("rechargeredbag")
end

function acChongZhiSongHBVoApi:getAcCfg()
    local vo=self:getAcVo()
	return vo.reward
end

function acChongZhiSongHBVoApi:getCfgById(id)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil and acCfg.reward and acCfg.reward[id] then
		return acCfg.reward[id]
	end
	return nil
end

function acChongZhiSongHBVoApi:isDrawed(idx)
	local vo=self:getAcVo()
	if vo ~= nil and vo.rs and vo.rs[idx] then
		return (vo.rs[idx]==1)
	end
	return false
end

function acChongZhiSongHBVoApi:canDraw(idx)
	if self:getNumByIdx(idx) >= self:getTargetNumByIdx(idx) then
		return true
	else
		return false
	end
end

function acChongZhiSongHBVoApi:canReward()
	local acCfg = self:getAcCfg()
	if acCfg ~= nil and acCfg.cost then
		local len = SizeOfTable(acCfg.cost)
		for idx=1,len do
			if(self:canDraw(idx)==true and self:isDrawed(idx)==false)then
				return true
			end
		end
	end
	return false
end

function acChongZhiSongHBVoApi:getTargetNumByIdx(idx)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg.cost[idx] ~= nil then
			return acCfg.cost[idx]
		end
	end
	return 0
end

function acChongZhiSongHBVoApi:setV(value)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if G_isToday(acVo.t) == true then
            acVo.gems = acVo.gems + value
        else
        	acVo.gems = value
        	acVo.t = base.serverTime
			acVo.c = 0
			acVo.rs={}
			acVo.refreshTs = G_getWeeTs(base.serverTime) + 86400
		end
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end

function acChongZhiSongHBVoApi:getNumByIdx()
	local acVo = self:getAcVo()
	if acVo ~= nil and G_isToday(acVo.t) == true then
		return tonumber(acVo.gems)
	end
	return 0
end

function clearAll()
	self.curMoney=0
end


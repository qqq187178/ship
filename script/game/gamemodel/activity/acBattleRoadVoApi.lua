acBattleRoadVoApi = {}

function acBattleRoadVoApi:getAcVo()
	return activityVoApi:getActivityVo("battleRoad")
end

--获取当天的攻打次数
function acBattleRoadVoApi:getDayCount()
	local vo = self:getAcVo()
	if vo then
		return vo.c == nil and 0 or vo.c
	end
	return 0
end

--获取总的攻打次数
function acBattleRoadVoApi:getTotalCount()
	local vo = self:getAcVo()
	if vo then
		return vo.v == nil and 0 or vo.v
	end
	return 0
end
-- 获取配置信息

function acBattleRoadVoApi:getCfgLen()
	local vo = self:getAcVo()
    if vo.reward ~= nil then
    	return SizeOfTable(vo.reward)
    end
    return 0
end

function acBattleRoadVoApi:getCfgByIndex(index)
    local vo = self:getAcVo()
    if vo.reward ~= nil then
    	for i,v in ipairs(vo.reward) do
    		if tonumber(i) == tonumber(index) then
    			return v.id,v.num,v.reward
            end
    	end
    end
	return nil,nil,nil
end


function acBattleRoadVoApi:getCfgById(id)
    local vo = self:getAcVo()
    if vo.reward ~= nil then
    	for k,v in pairs(vo.reward) do
    		if tonumber(v.id) == tonumber(id) then
    			return v.num,v.reward
            end
    	end
    end
	return nil,nil
end


-- 奖励是否已经领取
function acBattleRoadVoApi:hadReward(id)
	local isToday = self:isToday()
	if isToday then
        local vo = self:getAcVo()
        if vo and vo.get then
        	for k,v in pairs(vo.get) do
        		if tonumber(v) == tonumber(id) then
                   return true
        		end
        	end
       	end
	end
	return false
end

function acBattleRoadVoApi:canRewardById(id)
	local num,reward = self:getCfgById(id)
	local isToday = self:isToday()
	if isToday then
		local vo = self:getAcVo()
		if vo and tonumber(vo.c) >= tonumber(num) then
			return true
		end
	end
	return false
end

-- 是否有待领取奖励
function acBattleRoadVoApi:canReward()
	local vo = self:getAcVo()
	if vo and vo.t ~= nil and vo.reward ~= nil then
		local isToday=G_isToday(vo.t)
		if isToday == true then
			for k,v in pairs(vo.reward) do
                if self:hadReward(v.id) == false and tonumber(vo.c) >= tonumber(v.num) then
                	return true
                end
			end
		end
	end
	return false
end


function acBattleRoadVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acBattleRoadVoApi:afterGetReward(id)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if acVo.get == nil or type(acVo.get) ~= "table"  then
             acVo.get = {}
		end
		table.insert(acVo.get, id)
	end
	activityVoApi:updateShowState(acVo)
end


-- 从前一天过度到后一天时重新获取数据
function acBattleRoadVoApi:refresh()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.t = G_getWeeTs(base.serverTime)
		acVo.c = 0
		acVo.get = {}
		self.refreshTs = acVo.t + 86400
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true
	end
	
end


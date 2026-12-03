acSearchEasterEggVoApi = {}

function acSearchEasterEggVoApi:getAcVo()
	return activityVoApi:getActivityVo("searchEasterEgg")
end

function acSearchEasterEggVoApi:getAcCfg()
    local vo=self:getAcVo()
	return vo.reward
end

-- 活动排名名次最终确定的时间等领奖条件最终确定不变的时间
function acSearchEasterEggVoApi:getEndTime()
    local acVo = self:getAcVo()
    if acVo ~= nil then
    	return acVo.acEt
    end
    return 0
end

function acSearchEasterEggVoApi:getEggNumByType(eggId)
	local acVo = self:getAcVo()
    if acVo and acVo.eggs then
    	for k,v in pairs(acVo.eggs) do
    		if tonumber(k) == tonumber(eggId) then
    			return tonumber(v)
    		end
    	end
    end
    return nil
end

function acSearchEasterEggVoApi:getCfgById(id)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg[id] ~= nil then
			return acCfg[id]
		end
	end
	return nil
end

function acSearchEasterEggVoApi:checkIfCanRewardById(id)
	local cfg = self:getCfgById(id)
	if cfg.egg and type(cfg.egg) == "table" then
		for k,v in pairs(cfg.egg) do
			local eggId = tonumber(string.sub(k,-1))
			local hadNum = self:getEggNumByType(eggId)
			if hadNum == nil or  hadNum < tonumber(v) then
				return false
			end
		end
		return true--只有所有彩蛋个数都满足需要才能领取
	end
	return false
end

function acSearchEasterEggVoApi:canReward()
	local cfg = self:getAcCfg()
	if(cfg==nil)then
		return false
	end
	local len = SizeOfTable(cfg)
	for i=1,len do
		if self:checkIfCanRewardById(i) == true then
			return true
		end
	end
	return false
end


--兑换完直接返回更新后的数据，活动系统自动处理
-- function acSearchEasterEggVoApi:afterGetReward(id)
-- 	local acVo = self:getAcVo()
-- 	if acVo ~= nil and acVo.eggs == nil then
-- 		local cfg = self:getCfgById(id)
-- 		local costEgg = cfg.egg
-- 		for k,v in pairs(costEgg) do
-- 			local eggId = tonumber(string.sub(k,-1))
-- 			acVo.eggs[eggId] = acVo.eggs[eggId] - tonumber(v)
-- 		end
-- 	    activityVoApi:updateShowState(acVo)
-- 		acVo.stateChanged = true
-- 	end
-- end

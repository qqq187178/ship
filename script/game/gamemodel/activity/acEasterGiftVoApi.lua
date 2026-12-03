acEasterGiftVoApi = {}

function acEasterGiftVoApi:getAcVo()
	return activityVoApi:getActivityVo("eastergift")
end

function acEasterGiftVoApi:getAcCfg()
    local vo=self:getAcVo()
	return vo.reward
end

-- 活动排名名次最终确定的时间等领奖条件最终确定不变的时间
function acEasterGiftVoApi:getEndTime()
    local acVo = self:getAcVo()
    if acVo ~= nil then
    	return acVo.acEt
    end
    return 0
end

function acEasterGiftVoApi:getCfgById(id)
	local acCfg = self:getAcCfg()
	if acCfg ~= nil then
		if acCfg[id] ~= nil then
			return acCfg[id]
		end
	end
	return nil
end

function acEasterGiftVoApi:checkIfCanRewardById(id)
	local cfg = self:getCfgById(id)
	if cfg and cfg.rechange then
        if cfg.rechange == 0 then
           return true
        else
            local acVo = self:getAcVo()
		    if acVo  and acVo["r"..id] ~= nil and acVo["r"..id] == 1 then
		    	print(acVo["r"..id])
		    	return true
		    end
        end
	end
end

function acEasterGiftVoApi:checkIfHadRewardById(id)
	local acVo = self:getAcVo()
    if acVo ~= nil and acVo["r"..id] ~= nil and acVo["r"..id] == 2 then
    	return true
    end
	return false
end

function acEasterGiftVoApi:canReward()
	local cfg = self:getAcCfg()
	if(cfg==nil)then
		return false
	end
	local len = SizeOfTable(cfg)
	for i=1,len do
		if self:checkIfCanRewardById(i) == true and self:checkIfHadRewardById(i) == false then
			return true
		end
	end
	return false
end

-- function acEasterGiftVoApi:afterRecharge()
-- 	local acVo = self:getAcVo()
--     if acVo ~= nil then
--     	if acVo.r2 ~= 2 then
-- 	    	acVo.r2 = 1
-- 	    	activityVoApi:updateShowState(acVo)
-- 	    	acVo.stateChanged = true
-- 	    end
--     end
-- end

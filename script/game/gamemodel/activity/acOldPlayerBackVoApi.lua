acOldPlayerBackVoApi = {}

function acOldPlayerBackVoApi:getAcVo()
	return activityVoApi:getActivityVo("userreturn")
end

function acOldPlayerBackVoApi:canReward()
	local vo = self:getAcVo()
	if vo ~= nil and vo.c == 1 and vo.v == 0 then
		return true
	end
	return false
end

function acOldPlayerBackVoApi:getVersion()
	local vo = self:getAcVo()
	if vo and vo.version then
		return vo.version
	end
	return 1
end

function acOldPlayerBackVoApi:getRewardState()
	local vo = self:getAcVo()
	if vo ~= nil and vo.c ~= nil then
		return vo.c
	end
	return 0
end

function acOldPlayerBackVoApi:getRewardCfg()
	local vo = self:getAcVo()
	if vo ~= nil and vo.reward ~= nil then
		return FormatItem(vo.reward,nil,true) or {}
	end
	return nil
end


function acOldPlayerBackVoApi:getNeedLvCfg()
	local vo = self:getAcVo()
	if vo ~= nil and vo.needLv ~= nil then
		return vo.needLv
	end
	return nil
end

function acOldPlayerBackVoApi:getNeedVipLvCfg()
	local vo = self:getAcVo()
	if vo ~= nil and vo.needVipLv ~= nil then
		return vo.needVipLv
	end
	return 0
end

function acOldPlayerBackVoApi:getIntervalDayCfg()
	local vo = self:getAcVo()
	if vo ~= nil and vo.intervalDay ~= nil then
		return vo.intervalDay
	end
	return nil
end


function acOldPlayerBackVoApi:getReward(callBack)
	if self:canReward() == true then
		local function onRequestEnd(fn,data)
	      local ret,sData=base:checkServerData(data)
	      if ret==true then
	      	local vo = self:getAcVo()
			if vo ~= nil then
				vo.v = 1
				if vo.reward ~= nil then
					local award=FormatItem(vo.reward) or {}
					for k,v in pairs(award) do
						G_addPlayerAward(v.type,v.key,v.id,v.num,nil,true)
					end
					G_showRewardTip(award)
				end
				activityVoApi:updateShowState(vo)
				vo.stateChanged = true
			end
	      	if callBack ~= nil then
	      		callBack()
	      	end
	      end
		end
		socketHelper:oldPlayerBackGetReward(onRequestEnd)
	end
end
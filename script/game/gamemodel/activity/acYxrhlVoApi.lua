acYxrhlVoApi={}

function acYxrhlVoApi:getAcVo()
	return activityVoApi:getActivityVo("yxrhl")
end

function acYxrhlVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYxrhlVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acYxrhlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYxrhlVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local drawNum = 0
    for k,v in pairs(cfg.task) do
        local paramTb = {}
        local taskInfo = vo.task and vo.task["i"..v.index] or {0,0}
        local curValue = taskInfo[1]
        drawNum = drawNum + math.floor(curValue/v.para1) - taskInfo[2]
    end
	return drawNum>0
end

function acYxrhlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


acYfqhVoApi={
	
}

function acYfqhVoApi:getAcVo()
	return activityVoApi:getActivityVo("yfqh")
end

function acYfqhVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acYfqhVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acYfqhVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acYfqhVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acYfqhVoApi:canReward()
	local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()
	if vo == nil or vo.exp == nil then
		return false
	end

	local curLv = 0
	for k, v in pairs(acCfg.lvList) do
        if vo.exp >= v.exp then
            curLv = v.lv
        end
    end
	if curLv > 0 and curLv <= #vo.r then
		for i = 1, curLv, 1 do
			if (vo.r[i][1] == 0 or (vo.u == 1 and vo.r[i][2] == 0) or (vo.ch == 1 and vo.r[i][3] == 0)) then
				return true
			end
		end
	end

	for k, v in pairs(acCfg.taskList) do
        for m, n in pairs(v) do
            for x, y in pairs(n) do
                local taskPro = vo.task[k][m][x][1] -- 任务进度
                if vo.task[k][m][x][2] == 1 then
                elseif taskPro < y.value1 then
                else
                    return true
                end
            end
        end
    end

	return false
end

function acYfqhVoApi:getAndUpdateData()
	return false
end

function acYfqhVoApi:getCfg()
	require "luascript/script/config/gameconfig/yfqhCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return yfqhCfg.cfg1
	end
end

function acYfqhVoApi:showDialog()
	return false
end

function acYfqhVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 当前是活动的第几天
function acYfqhVoApi:getCurDay()
	local vo=self:getAcVo()
	local day = 1
	if vo and vo.st then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.st)) / 86400) + 1
	end
	return day
end

function acYfqhVoApi:taskCanReward()
	local vo = acYfqhVoApi:getAcVo()
    local acCfg = acYfqhVoApi:getCfg()
	if vo == nil or vo.task == nil then
		return false
	end

	for k, v in pairs(acCfg.taskList) do
        for m, n in pairs(v) do
            for x, y in pairs(n) do
                local taskPro = vo.task[k][m][x][1] -- 任务进度
                if vo.task[k][m][x][2] == 1 then
                elseif taskPro < y.value1 then
                else
                    return true
                end
            end
        end
    end

	return false
end
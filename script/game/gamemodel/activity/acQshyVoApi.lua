acQshyVoApi={
	
}

function acQshyVoApi:getAcVo()
	return activityVoApi:getActivityVo("qshy")
end

function acQshyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQshyVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.task then
		isToday=G_isToday(vo.task)
	end
	return isToday
end

function acQshyVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acQshyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acQshyVoApi:canReward()
	return self:canReward_tab2() and self:canReward_tab3()
end

function acQshyVoApi:canReward_tab2()
	local vo=self:getAcVo()
	if vo and vo.task then
		local allCfg=self:getTaskList()
		for k,v in pairs(allCfg) do
		    local cfg=v.cfg
		    local info=v.info

		    local curNum=info[1]
		    local maxNum=cfg.value1
		    local curDNum=info[2]
		    local maxDNum=cfg.limit or 88888888
		    if curDNum>=maxDNum then
		        curNum=maxNum
		    else
		        curNum=curNum-curDNum*maxNum
		    end

		    if curNum>=maxNum and curDNum<maxDNum then -- 可领取且未领取
		        return true
		    end
		end
	end
	return false
end

function acQshyVoApi:canReward_tab3()
	local vo=self:getAcVo()
	if vo and vo.cr then
	    local cfg=vo.acCfg.rewardList[vo.cr+1]
	    if cfg then
    		return vo.qsNum>=cfg.needFloor
    	else
    		return false
    	end
    end
    return false
end

-- 海域剩余敌军部队数量
function acQshyVoApi:getBoxNum()
	local vo=self:getAcVo()
	local totalNum=vo.boxNum or 0
	local drawBoxNum=0
	if vo.m then
		for k,v in pairs(vo.m) do
			for k2,v2 in pairs(v) do
				print(k, k2, v2)
				if string.sub(v2, 1, 2)=="1m" then
					drawBoxNum=drawBoxNum+1
				end
			end
		end
	end
	return totalNum-drawBoxNum
end

function acQshyVoApi:getTaskList()
	local vo=self:getAcVo()
    local cfg=vo.acCfg.taskRewardList
    local allCfg={}

    for k,v in pairs(cfg) do
    	local info=vo.task[k]
        if v.type=="gb" then
            ixs=-999999 --充值第一位
        elseif info[2]>=v.limit then
            ixs=v.index+123456789 --做完了
        else
            local curNum=info[1]-v.value1*info[2]
        	if curNum<v.value1 then
	            ixs=123456-v.index --未完成
	        elseif curNum>=v.value1 then
	            ixs=v.index+123 --可领取
	        else
	        	ixs=v.index
	        end
        end

        table.insert(allCfg, {cfg=v, info=info, ixs=ixs})
    end

    local function sortFun(a,b)
        return a.ixs<b.ixs
    end
    table.sort(allCfg, sortFun)

	return allCfg
end

function acQshyVoApi:getList()
    local vo=self:getAcVo()
    local cfg=vo.acCfg.shopList
    local allCfg={}
    for k,v in pairs(cfg) do
        local buyNum=vo.s[k] or 0
        local ixs=v.needFloor*100
        if buyNum>=v.limit then
            ixs=v.index+123456789 --买光了
        elseif vo.qsNum<v.needFloor then
            ixs=123456-v.index --未开启
        elseif vo.jzNum<v.cost then
            ixs=v.index+123 --道具不足
        else
            ixs=1-v.needFloor
        end

        table.insert(allCfg, {cfg=v, buyNum=buyNum, ixs=ixs})
    end

    local function sortFun(a,b)
        return a.ixs<b.ixs
    end
    table.sort(allCfg, sortFun)

	return allCfg
end

function acQshyVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end



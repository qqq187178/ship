acSmpmVoApi={
	name="smpm",
}

function acSmpmVoApi:getAcVo()
	return activityVoApi:getActivityVo("smpm")
end

function acSmpmVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSmpmVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acSmpmVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acSmpmVoApi:canReward()
	return false
end

function acSmpmVoApi:getAllData()
	local vo = self:getAcVo()
	local cfg=vo.acCfg.auctionList
	local allTb={}
    for k,v in pairs(vo.first) do
        table.insert(allTb, {vo.my[k], vo.buy[k], vo.first[k], cfg[k]})
    end

    local function sortFunc(a,b)
    	if a and b and a[4] and b[4] and a[4].index<b[4].index then
    		return true
    	end
        -- if a and b and a[3].nickname and a[3].uid and a[3].nickname==playerVoApi:getPlayerName() and a[3].uid==playerVoApi:getUid() then
        --     return true
        -- end
    end
    table.sort(allTb,sortFunc)
    return allTb
end

function acSmpmVoApi:getLstTime(type)
	local vo = self:getAcVo()
	local cfg = vo.acCfg
	local time = (type==1 and cfg.rareTime or cfg.auctionTIme)

	local lastTime=time-(base.serverTime-vo.st)
	if lastTime>0 then 
		return GetTimeStr(lastTime)
	else
		return "00:00:00"
	end
end

function acSmpmVoApi:getVImg()
	local imgTb={
					{"public/acsmpmBkg.jpg"},
					{"public/acsmpmBkg2.jpg"},
					{"public/acsmpmBkg.jpg"}
				}
	return imgTb
end

function acSmpmVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end



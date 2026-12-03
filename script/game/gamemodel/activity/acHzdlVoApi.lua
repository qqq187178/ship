acHzdlVoApi={
	name="hzdl",
}

function acHzdlVoApi:getAcVo()
	return activityVoApi:getActivityVo("hzdl")
end

function acHzdlVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHzdlVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHzdlVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHzdlVoApi:getVImg()
	local imgTb={
					{"public/ac_hzdl_bkg3.jpg","public/ac_hzdl_bkg.jpg"},
					{"public/ac_hzdl_bkg2.jpg","public/ac_hzdl_bkg.jpg"}
				}
	return imgTb
end

function acHzdlVoApi:canReward()
	return self:isFree()
end

function acHzdlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHzdlVoApi:getPoolTb()
	local vo=self:getAcVo()
	local cfg=vo.acCfg

	local poolTb={}
	for k,v in pairs(cfg.poolReward) do
		table.insert(poolTb, FormatItem(v,true,true))
	end
	return poolTb
end


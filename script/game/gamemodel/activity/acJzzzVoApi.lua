acJzzzVoApi={
	name="jjzz"
}

function acJzzzVoApi:getAcVo()
	return activityVoApi:getActivityVo("jzzz")
end

function acJzzzVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acJzzzVoApi:isToday(idx)
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.r and vo.r[idx] then
		isToday=G_isToday(vo.r[idx][1])
	end
	return isToday
end

function acJzzzVoApi:isFree(idx)
	if self:isToday(idx)==true then
        return false
    else
        return true
    end
end

function acJzzzVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acJzzzVoApi:getZheSp(bkgSp, posTb, numStr, isRed, scale)
	local scale=scale or 1
	local fStr=isRed and "ac_zglb_red_" or "ac_zglb_yellow"
	local sx=posTb.x
	for i=1,#numStr do
		local v=string.sub(numStr, i, i)
		local str=v
		if v=="-" then
			str="10"
		elseif v=="%" then
			str="11"
		end
		local pic=fStr..str..".png"

		print("sldjflsdfjlsdf", pic, numStr, v)
		local numSp=G_addSp(bkgSp, ccp(sx,posTb.y), pic, {anchorCcp=ccp(0,0),scale=scale})
		sx=sx+G_getW(numSp)-6
	end
	return bkgSp
end

function acJzzzVoApi:canReward()
	return false
end

function acJzzzVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end



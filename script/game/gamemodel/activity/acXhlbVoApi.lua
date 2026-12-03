acXhlbVoApi={
}

function acXhlbVoApi:getAcVo()
	return activityVoApi:getActivityVo("xhlb")
end

function acXhlbVoApi:getTimeStr()
	local str=""
	local vo=self:getAcVo()
	if vo then
		str=activityVoApi:getActivityTimeStr(vo.st, vo.acEt)
	end

	return str
end

function acXhlbVoApi:updata(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acXhlbVoApi:isToday()
	local isToday=false
	local vo=self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acXhlbVoApi:canReward()
	return false
end

function acXhlbVoApi:getVImg()
	local imgTb={
					{"public/ac_xhlb_bkg.jpg",400,55,"maskBgLeftUse.png"},
					{"public/acZyscTitleBkg.jpg",450,0,"ac_xhlb_arrow.png"}
				}
	return imgTb
end

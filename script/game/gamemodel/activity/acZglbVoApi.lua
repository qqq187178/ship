acZglbVoApi={
	
}

function acZglbVoApi:getAcVo()
	return activityVoApi:getActivityVo("zglb")
end

function acZglbVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZglbVoApi:getBtnPrice(idx)
	local moneyNum=G_getMoney_ac(idx)
	local payCfg=G_getPayCfg("platCfgStoreCfg")
    local mType=payCfg.moneyType[GetMoneyName()]
    return mType.." "..moneyNum
end

function acZglbVoApi:getZheSp(parent, num, isOther, btnW)
	local bkgW=parent:getContentSize().width
	local bkgH=parent:getContentSize().height
	local midY=bkgH-15
	G_addSp(parent, ccp(0, midY), "ac_zglb_bkg1.png", {anchorCcp=ccp(0,0)})

	local scale=1
	local spPic="ac_zglb_red_"
	if isOther then
		spPic="ac_zglb_yellow"
		scale=0.8
	end
	local sp=G_addSp(parent, ccp(0,midY), spPic.."10.png", {anchorCcp=ccp(0,0)})
	local sx=sp:getPositionX()+sp:getContentSize().width*scale
	sp:setScale(scale)

	local len = string.len(num)
	for i=1,len do
		local picStr=spPic..string.sub(num, i, i)..".png"
		local sp2=G_addSp(parent, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0)})
		sp2:setScale(scale)
		sx = sp2:getPositionX()+sp2:getContentSize().width*scale
	end

	local sp=G_addSp(parent, ccp(sx,midY), spPic.."11.png", {anchorCcp=ccp(0,0)})
	sp:setScale(scale)

	local maskSp=G_addSp(parent, ccp(0, midY), "ac_zglb_bkg2.png", {anchorCcp=ccp(0,0), childNum=2, scale=1.2})
	return maskSp
end

function acZglbVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZglbVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZglbVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZglbVoApi:canReward()
	return false
end

function acZglbVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end



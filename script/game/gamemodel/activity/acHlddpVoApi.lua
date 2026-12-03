acHlddpVoApi={
	name="hlddp",
}

function acHlddpVoApi:getAcVo()
	return activityVoApi:getActivityVo("hlddp")
end

function acHlddpVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHlddpVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHlddpVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHlddpVoApi:canReward()
	return false
end

function acHlddpVoApi:getSpByNum(num,callFun,type)
	local vo=self:getAcVo()
	local bkgPic=""
	if type==0 then
		bkgPic="achlddp_num_r_"..num..".png"
		if vo.version == 2 then
			bkgPic="achlddp_num_r_v2_"..num..".png"
		end
	elseif type==1 then
		bkgPic="achlddp_num_b_"..num..".png"
		if vo.version == 2 then
			bkgPic="achlddp_num_b_v2_"..num..".png"
		end
	elseif type==2 then
		bkgPic="achlddp_num_r_11.png"
		if vo.version == 2 then
			bkgPic="achlddp_num_r_v2_11.png"
		end
	elseif type==3 then
		bkgPic="achlddp_num_b_11.png"
		if vo.version == 2 then
			bkgPic="achlddp_num_b_v2_11.png"
		end
	elseif type==4 then
		bkgPic="achlddp_num_r_12.png"
		if vo.version == 2 then
			bkgPic="achlddp_num_r_v2_12.png"
		end
	elseif type==5 then
		bkgPic="achlddp_num_b_12.png"
		if vo.version == 2 then
			bkgPic="achlddp_num_b_v2_12.png"
		end
	end
	local numSp = LuaCCSprite:createWithSpriteFrameName(bkgPic, callFun)

	if type==2 or type==3 or type==4 or type==5 then
	    local numLb = GetTTFLabel(num, 36)
	    numLb:setAnchorPoint(ccp(0.5, 0.5))
	    numLb:setPosition(numSp:getContentSize().width*0.5+1,numSp:getContentSize().height*0.5+3)
	    numSp:addChild(numLb)
	end
    return numSp,bkgPic
end

function acHlddpVoApi:getNumLIst(excludeNum,type)
	local vo=self:getAcVo()
	local numList={1,2,3,4,5,6,7,8,9}
	--数量为0的排除
	local tb={}
	for k,v in pairs(numList) do
		if k==excludeNum and type==0 and vo.cred[v]<=1 then
		elseif vo.cred[v]>0 then
			table.insert(tb,{0,v})
		end
		if k==excludeNum and type==1 and vo.blue[v]<=1 then
		elseif vo.blue[v]>0 then
			table.insert(tb,{1,v})
		end
	end

	return tb
end

function acHlddpVoApi:getNumById(id,type)
	local vo=self:getAcVo()
	if type==0 then
		return vo.cred[id]
	else
		return vo.blue[id]
	end
end

function acHlddpVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end



acCzsxyVoApi={
	
}

function acCzsxyVoApi:getAcVo()
	return activityVoApi:getActivityVo("czsxy")
end

function acCzsxyVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acCzsxyVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCzsxyVoApi:canReward()
	local vo = self:getAcVo()
	return vo.zgFlag~=nil and vo.rFlag==nil
end


function acCzsxyVoApi:getCfg()
	return self:getAcVo().acCfg
end

function acCzsxyVoApi:getTitleVer()
	if self:getAcVo() and self:getAcVo().acCfg then 
		return self:getAcVo().acCfg.titleVer
	end
	return 1
end

function acCzsxyVoApi:showDialog(layerNum)
	-- local vo=self:getAcVo()
	-- local openDialog=acCzsxyDialog:new()
	-- local vd = openDialog:init("panelBg.png", true, CCSizeMake(500, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, "", true, layerNum);
	-- sceneGame:addChild(vd,layerNum + 1)

	local td = acCzsxyDialog:new()
    td:init(layerNum, CCSizeMake(G_SW, G_SH))
end

function acCzsxyVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acCzsxyVoApi:showQuickIcon()
	if acCzsxyVoApi:acIsStop() == false and activityVoApi:isStart(self:getAcVo())==true then
		local cfg=self:getAcVo().acCfg
		if cfg and playerVoApi:getPlayerLevel()>= cfg.levelLimit then
			return true
		end
	end
	return false
end

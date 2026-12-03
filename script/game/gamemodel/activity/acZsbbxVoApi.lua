acZsbbxVoApi={
	
}

function acZsbbxVoApi:getAcVo()
	return activityVoApi:getActivityVo("zsbbx")
end

function acZsbbxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acZsbbxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acZsbbxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acZsbbxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acZsbbxVoApi:canReward()
	local vo = acZsbbxVoApi:getAcVo()

	if vo == nil or vo.task == nil or vo.st == nil or vo.acCfg == nil or vo.getFlag == nil then
		return false
	end

	if (math.floor((base.serverTime-vo.st)/24/3600)+1 > vo.acCfg.storeDays) then
		if vo.getFlag == 0 then
			return true
		end
	else
		for k, v in pairs(vo.task) do
			if (v[1] > vo.acCfg.taskList[k].taskPara1) and v[2] ~= 1 then
				return true
			end
		end
	end
	return false
end

function acZsbbxVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end


function acZsbbxVoApi:showDialog(layerNum)
	local acTitle="activity_zsbbx_title"
	local openDialog=acZsbbxDialog:new()
	local acVo=acZsbbxVoApi:getAcVo()
	local tabTb = {getlocal('ac_zsbbx_tab1'),getlocal('ac_zsbbx_tab2')}
	if acVo.version == 2 then
		acTitle="activity_zsbbx_title_v2"
		tabTb = {getlocal('ac_zsbbx_tab1_v2'),getlocal('ac_zsbbx_tab2_v2')}
	end
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end


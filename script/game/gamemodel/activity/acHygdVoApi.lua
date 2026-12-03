acHygdVoApi={
	
}

function acHygdVoApi:getAcVo()
	return activityVoApi:getActivityVo("hygd")
end

function acHygdVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHygdVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acHygdVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acHygdVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHygdVoApi:canReward()
	local vo=self:getAcVo()
	local cfg = acHygdVoApi:getCfg()
	if vo == nil or vo.loginReward == nil then
		return false
	end
	local taskProgress = vo.chargeGem
	for i = 1, 3, 1 do
		if vo.giftBuy and vo.giftBuy[i] and vo.giftBuy[i][1] > vo.giftBuy[i][2] then
			return true
		end
	end
	for k, v in pairs(cfg.taskList) do
        for m, n in pairs(v) do
            local taskPro = vo.task[k][m][1] -- 任务进度
            if vo.task and vo.task[k] and vo.task[k][m] and vo.task[k][m][2] ~= 1 and taskPro >= n.value1 then
				return true
            end
        end
    end
	for k, v in pairs(cfg.chargeReward) do
		if taskProgress and vo.chargeReward and v.value1 <= taskProgress and vo.chargeReward[k] ~= 1 then
			return true
		end
	end
	for k, v in pairs(vo.loginReward) do
		if k <= acHygdVoApi:getCurDay() and v ~= 1 then
			return true
		end
	end
	return false
end

function acHygdVoApi:getAndUpdateData()
	return false
end

function acHygdVoApi:getCfg()
	require "luascript/script/config/gameconfig/hygdCfg"
	local vo=self:getAcVo()
	if vo and vo.acCfg then
		return vo.acCfg
	else
		return hygdCfg.cfg1
	end
end

function acHygdVoApi:showDialog(layerNum,refreshCallFunc)
	local vo=self:getAcVo()
	-- if activityVoApi:isStart(vo) == false then
	-- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage1986"),30)
	-- 	return
	-- end
	-- if playerVoApi:getPlayerLevel() < acHygdVoApi:getCfg().levelLimit then
	-- 	smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("lv_not_enough"),30)
	-- 	return
	-- end
	local acTitle=getlocal("ac_hygd_title")
	local openDialog=acHygdDialog:new(refreshCallFunc)
	local tabTb = {getlocal("ac_hygd_tab1"),getlocal("ac_hygd_tab2"),getlocal("ac_hygd_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acHygdVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and vo.activeEt and base.serverTime<vo.activeEt then
		return false
	end
	return true
end

function acHygdVoApi:setIsShowIcon(param)
	self.isShow = param
end

function acHygdVoApi:setOpentime(st,et)
	local vo=self:getAcVo()
	if vo == nil then
		return
	end
	local data = {activeSt=st,activeEt=et}
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHygdVoApi:clear()
	self.isShow = nil
end

function acHygdVoApi:getIsShowIcon()
	local vo=self:getAcVo()
	if vo == nil then
		return false
	end
	if vo and vo.activeEt and base.serverTime>vo.activeEt then
		return false
	end
	return self.isShow
end

function acHygdVoApi:getCurDay()
	local vo=self:getAcVo()
	local day = 1
	if vo and vo.activeSt then
		day = math.floor((G_getWeeTs(base.serverTime) - G_getWeeTs(vo.activeSt)) / 86400) + 1
	end
	return day
end
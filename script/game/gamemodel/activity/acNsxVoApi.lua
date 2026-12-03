acNsxVoApi={
	
}

function acNsxVoApi:getAcVo()
	return activityVoApi:getActivityVo("nsx")
end

function acNsxVoApi:updateData(data)
	local vo=self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acNsxVoApi:isToday()
	local isToday=false
	local vo = self:getAcVo()
	if vo and vo.t then
		isToday=G_isToday(vo.t)
	end
	return isToday
end

function acNsxVoApi:isFree()
	if self:isToday()==true then
        return false
    else
        return true
    end
end

function acNsxVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acNsxVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

-- 玩家在线充值后，后台将新的充值金额推给前台，前台要强制更新数据
function acNsxVoApi:addTodayMoney(money)
	local acVo = self:getAcVo()
	if acVo ~= nil then
        acVo.task[1][1] = acVo.task[1][1] + money
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end

function acNsxVoApi:getLastResultByLine(line)
	local acVo = self:getAcVo()
	--if acVo ~= nil then
		--return acVo.lastResult[line]
	--end
	return 1
end

function acNsxVoApi:getPicById(id)--根据id获取拉霸图片
	if id == 1 then
		return "acNsx_lottery_p4.png"
	elseif id == 2 then
		return "acNsx_lottery_p5.png"
	elseif id == 3 then
		return "acNsx_lottery_p6.png"
	else
		return "acNsx_lottery_initial.png"
	end
end

-- 抽取奖励完成之后刷新数据
function acNsxVoApi:afterGameOver()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		if G_isToday(acVo.t) == true then
            acVo.f = acVo.f + 1
        else
        	acVo.f = 1
        	acVo.t = base.serverTime
			--acVo.refreshTs = G_getWeeTs(base.serverTime) + 86400
		end
		activityVoApi:updateShowState(acVo)
		acVo.stateChanged = true -- 强制更新数据
	end
end

-- 是否可以免费抽取
function acNsxVoApi:checkIfFreeGame()
	return self:canReward()
end

function acNsxVoApi:canReward()
	local acVo = self:getAcVo()
	if acVo ~= nil then
		local cfgFree = self:getCfgFree()
		if G_isToday(acVo.l) == true then
            if acVo.f < cfgFree then
            	return true
            end
        else
        	if cfgFree > 0 then
        		return true
        	end
		end
	end
	return false
end

-- 获取配置的每日免费抽奖次数
function acNsxVoApi:getCfgFree()
	local acVo = self:getAcVo()
	if acVo ~= nil and acVo.acCfg~= nil then
		return acVo.acCfg.freeDrawNum
	end
	return 0
end

function acNsxVoApi:updateLastResult(result)
	local acVo = self:getAcVo()
	if acVo ~= nil then
		acVo.lastResult = result
	end
end

function acNsxVoApi:showDialog(layerNum,callFun,titleKey)
	local vo=self:getAcVo()
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end
	local acTitle="activity_nsx_title"
	if titleKey then
		acTitle = titleKey
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acNsxDialog"
	local openDialog=acNsxDialog:new(callFun)
	local tabTb = {getlocal("ac_nsx_tab1"),getlocal("ac_nsx_tab2"),getlocal("ac_nsx_tab3")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum,nil,nil,1);
	sceneGame:addChild(vd,layerNum + 1)
end
acHwsrVoApi={}

function acHwsrVoApi:getAcVo()
	return activityVoApi:getActivityVo("hwsr")
end

function acHwsrVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acHwsrVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acHwsrVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHwsrVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	return false
end

function acHwsrVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acHwsrVoApi:main(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

	require "luascript/script/game/scene/gamedialog/activityAndNote/acHwsrDialog"
	local acTitle="activity_hwsr_title_v"..vo.version
	local openDialog=acHwsrDialog:new()
	local tabTb = {getlocal("ac_hwsr_tab1"),getlocal("ac_hwsr_tab2")}
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum,nil,nil,1);
	sceneGame:addChild(vd,layerNum + 1)
end

function acHwsrVoApi:refresh(freeFlag,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.hwsr then
				self:updateData(sData.data.hwsr)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acHwsr_refresh(freeFlag,realSwitchSubTab)
end

function acHwsrVoApi:get(callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.hwsr then
				self:updateData(sData.data.hwsr)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acHwsr_get(realSwitchSubTab)
end

function acHwsrVoApi:buy(id,costItem,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			local vo = self:getAcVo()
			local cfg=self:getCfg()
			if costItem.key == "gems" and costItem.type == "u" then
				playerVoApi:setGems(playerVoApi:getGems() - costItem.num)
			end
			if costItem.type == "p" then
				bagVoApi:useItemNumId(tonumber(RemoveFirstChar(costItem.key)),costItem.num)
			end

			if sData.data.reward then
				FormatItem2(sData.data.reward,true,true)
			end

			if sData.data.hwsr then
				self:updateData(sData.data.hwsr)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acHwsr_buy(id,realSwitchSubTab)
end

function acHwsrVoApi:reward(id,num,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			local vo = self:getAcVo()
			local cfg=self:getCfg()

			if sData.data.reward then
				FormatItem2(sData.data.reward,true,true)
			end

			if sData.data.hwsr then
				self:updateData(sData.data.hwsr)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acHwsr_reward(id,num,realSwitchSubTab)
end

function acHwsrVoApi:getTaskState(idx)-- 0 未完成 1 待领取奖励 2 已领取奖励
	local vo = self:getAcVo()
	local cfg=self:getCfg()
	local taskCfg = cfg.task[idx]
	local curValue = self:getTaskProgress(taskCfg.index)
	local needValue = taskCfg.para
	local rt = 0
	if vo.taskLog and vo.taskLog[taskCfg.key] then
		rt = vo.taskLog[taskCfg.key]
	end
	if rt >= taskCfg.lim then
		return 2
	else
		if curValue >= needValue then
			return 1,math.min(math.floor(curValue/needValue),taskCfg.lim - rt)
		else
			return 0
		end
	end

	return 2
end

function acHwsrVoApi:getTaskProgress(idx)-- 0 未完成 1 待领取奖励 2 已领取奖励
	local vo = self:getAcVo()
	local cfg=self:getCfg()
	local taskCfg = cfg.task[idx]
	if vo.task then
		local value = vo.task[taskCfg.key] or 0
		local needValue = taskCfg.para
		local rt = 0
		if vo.taskLog and vo.taskLog[taskCfg.key] then
			rt = vo.taskLog[taskCfg.key]
		end
		value = value - rt * needValue
		return value
	end

	return 0
end

function acHwsrVoApi:getPropNum(propId)
	local vo = self:getAcVo()

	return vo[propId] or 0
end

function acHwsrVoApi:addActivieIcon()
	spriteController:addPlist("public/activeCommonImage4.plist")
	spriteController:addTexture("public/activeCommonImage4.png")
end

function acHwsrVoApi:removeActivieIcon()
	spriteController:removePlist("public/activeCommonImage4.plist")
	spriteController:removeTexture("public/activeCommonImage4.png")
end

function acHwsrVoApi:getAcIconSp(ver,key)
	return CCSprite:createWithSpriteFrameName("ac_hwsr_icon.png")
end
acQdzlVoApi={}

function acQdzlVoApi:getAcVo()
	return activityVoApi:getActivityVo("qdzl")
end

function acQdzlVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acQdzlVoApi:getCfg(key)
	local vo = self:getAcVo()
	if key ~= nil then
		return vo.acCfg[key]
	else
		return vo.acCfg
	end
end

function acQdzlVoApi:acIsStop()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acQdzlVoApi:canReward()
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	
	return false
end

function acQdzlVoApi:isEnd()
	local vo=self:getAcVo()
	if vo and base.serverTime<vo.et then
		return false
	end
	return true
end

function acQdzlVoApi:showDialog(layerNum)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

	local acTitle="acQdzl_title_v"..vo.version
	local openDialog=acQdzlDialog:new()
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acQdzlVoApi:get(callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.qdzl then
				self:updateData(sData.data.qdzl)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acQdzl_get(realSwitchSubTab)
end

function acQdzlVoApi:choose(cid,callBack)
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.qdzl then
				self:updateData(sData.data.qdzl)
			end
			if callBack then
				callBack(sData.data)
			end
			G_dadian2("ac_qdzl_chooseType_"..cid, 1)
		end
	end
	socketHelper:acQdzl_choose(cid,realSwitchSubTab)
end

function acQdzlVoApi:lottery(sid,isFree,callBack)
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.qdzl then
				self:updateData(sData.data.qdzl)
			end
		if sData.data.reward then
			-- 先手动格式化并展开所有奖励物品
			local expandedReward = {}
			for k, v in pairs(sData.data.reward) do
				local items = FormatItem(v)  -- 获取所有物品
				for _, item in pairs(items) do
					table.insert(expandedReward, item)  -- 全部加入
				end
			end
			-- 使用 noFormat=true 跳过 FormatItem2 内部的格式化
			FormatItem2(expandedReward, false, true, nil, nil, nil, true)
		end
			if isFree ~= true then
				playerVoApi:setGems(playerVoApi:getGems()-cfg.cost)
			end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acQdzl_lottery(sid,isFree,realSwitchSubTab)
end

function acQdzlVoApi:receive(callBack)
	local vo=self:getAcVo()
	local cfg=self:getCfg()
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			if sData.data.qdzl then
				self:updateData(sData.data.qdzl)
			end
			-- if sData.data.reward then
			-- 	FormatItem2(sData.data.reward, true, true)
			-- end
			if callBack then
				callBack(sData.data)
			end
		end
	end
	socketHelper:acQdzl_receive(realSwitchSubTab)
end

function acQdzlVoApi:showSelRTypeSD(layerNum,parent,callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQdzlSelRTypeSD"
	local td = acQdzlSelRTypeSD:new()
	local initData = {noTouch = true,layerNum = layerNum, parent=parent, titleStr = getlocal("acQdzl_lb4"), width = 566, height = 362}
	initData.operateCallBack = callBack
	td:init(initData)
end

function acQdzlVoApi:showRwdSD(layerNum,parent,callBack)
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQdzlShowRwdSD"
	local td = acQdzlShowRwdSD:new()
	local initData = {noTouch = true,layerNum = layerNum, parent=parent, titleStr = getlocal("super_weapon_challenge_reward_preview"), width = 536, height = 799}
	initData.operateCallBack = callBack
	td:init(initData)
end

function acQdzlVoApi:showReceiveDialog(layerNum,callBack,callBack1,parent)
	local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end
	if vo.rType == 0 then
		do return end
	end
	if self:getReceiveDialogFlag() == true then
		do return end
	end
	require "luascript/script/game/scene/gamedialog/activityAndNote/acQdzlReceiveDialog"
	local acTitle="acQdzl_receive_title"
	local openDialog=acQdzlReceiveDialog:new(callBack,callBack1,parent)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), tabTb, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum + 1)
end

function acQdzlVoApi:setReceiveDialogFlag(value)
	self.ReceiveDialogFlag = value
end

function acQdzlVoApi:getReceiveDialogFlag()
	return self.ReceiveDialogFlag
end
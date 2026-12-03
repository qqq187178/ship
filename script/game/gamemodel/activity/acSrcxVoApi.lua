acSrcxVoApi={
	lastSendMsgTime = nil, -- 上次发送拼单分享消息的时间
}

function acSrcxVoApi:getAcVo()
	return activityVoApi:getActivityVo("srcx")
end

function acSrcxVoApi:updateData(data)
	local vo = self:getAcVo()
	vo:updateData(data)
	activityVoApi:updateShowState(vo)
end

function acSrcxVoApi:canReward()
	local canReward = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo) == true then
		-- 有可领取的拼单奖励
		if (vo.orderListTb) and SizeOfTable(vo.orderListTb) > 0 then
			for k, v in pairs(vo.orderListTb) do
				if v[5] == 1 then
					canReward = true
					do break end
				end
			end
		end
	end
	return canReward
end

function acSrcxVoApi:clearAll()
	self.lastSendMsgTime = nil
end

-- 获取上次发送拼单分享消息的时间
function acSrcxVoApi:getSendMsgTime()
    return self.lastSendMsgTime
end

-- 重置上次发送拼单分享消息的时间
function acSrcxVoApi:setSendMsgTime()
    self.lastSendMsgTime = base.serverTime
end

function acSrcxVoApi:getCurDay()
	local vo = self:getAcVo()
    local cfg = vo.acCfg
	local result = 1

	if vo.st then
		result = math.ceil((base.serverTime - vo.st)/86400)
	end
	return result
end

function acSrcxVoApi:isEnd()
	local vo = self:getAcVo()
	if vo and base.serverTime < vo.et then
		return false
	end
	return true
end

-- 是不是到了领奖期
function acSrcxVoApi:isRewardTime()
	local isRewardTime = false
	local vo = self:getAcVo()
	if vo and activityVoApi:isStart(vo)==true then
		local cfg = vo.acCfg
		local acDays = SizeOfTable(cfg.itemList)
		local curDay = self:getCurDay()
		if curDay > acDays then
			isRewardTime = true
		end
	end
	return isRewardTime
end

-- 单独购买
function acSrcxVoApi:buy(key, num, callBack)
	if self:isRewardTime() == true then -- 领奖期
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
		do return end
	end
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			self:updateData(sData.data)

			if sData.data.reward then
				FormatItem2(sData.data.reward, true, true)
			end

			if callBack then
				callBack()
			end
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("resourceWar_lb23"), 30)
			-- 打点 个人购买
			G_dadian2("ac_srcxBuy_"..key, num)
		end
	end
	socketHelper:srcx_buy(key,num,realSwitchSubTab)
end

-- 加入拼单
function acSrcxVoApi:join(key, gid, callBack)
	if self:isRewardTime() == true then -- 领奖期
		G_showTipsDialog(getlocal("ac_zlhk_endToReward"))
		do return end
	end
	local function realSwitchSubTab(fn, data)
		local ret, sData = base:checkServerData(data)
		if ret == true and sData.data then
			self:updateData(sData.data)

			if callBack then
				callBack()
			end
			smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb10"), 30)

			eventDispatcher:dispatchEvent("acSrcx.refresh", {})
		end
	end
	socketHelper:srcx_join(key,gid,realSwitchSubTab)
end

function acSrcxVoApi:showDialog(layerNum, refreshCallFunc, titleKey)
	self:main(layerNum, refreshCallFunc, titleKey)
end

function acSrcxVoApi:main(layerNum, refreshCallFunc, titleKey)
    local vo = self:getAcVo()
    if vo == nil or vo.acCfg == nil then
        do return end
    end
    if playerVoApi:getPlayerLevel() < vo.acCfg.levelLimit then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.levelLimit}))
        do return end
    end

	require "luascript/script/game/scene/gamedialog/activityAndNote/acSrcxDialog"
    local acTitle="activity_srcx_title"
	if titleKey and titleKey ~= "" then
		acTitle = titleKey
	end
	local openDialog=acSrcxDialog:new(refreshCallFunc)
	local vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layerNum);
	sceneGame:addChild(vd,layerNum)
end

function acSrcxVoApi:openPlaceOrderSD(dayIdx,itemKey,layerNum,callBack)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("acSrcx_lb5")
	params.width = 540
	params.height = 530

	params.dataTb = {}
	params.dataTb.dayIdx = dayIdx
	params.dataTb.itemKey = itemKey
	params.dataTb.callBack = callBack

	require "luascript/script/game/scene/gamedialog/activityAndNote/acSrcxPlaceOrderSD"
	local td = acSrcxPlaceOrderSD:new()
	local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function acSrcxVoApi:openOrderListSD(layerNum,callBack)
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("acSrcx_lb12")
	params.width = 540
	params.height = 750

	params.dataTb = {}

	require "luascript/script/game/scene/gamedialog/activityAndNote/acSrcxOrderListSD"
	local td = acSrcxOrderListSD:new()
	local initData = {closeCallBack=callBack, layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end

function acSrcxVoApi:openOrderDetailSD(isSelf,cellData,playerName,playerPhoto,layerNum)
	if cellData[3] < base.serverTime then
		smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("acSrcx_lb14"), 30)
		do return end
	end
	local params = {}
	params.layerNum = layerNum+1
	params.titleStr = getlocal("acSrcx_lb16")
	params.width = 540
	params.height = 395

	params.dataTb = {}
	params.dataTb.isSelf = isSelf
	params.dataTb.cellData = cellData
	params.dataTb.playerName = playerName
	if type(playerPhoto) == "number" then
		params.dataTb.playerPhoto = {playerPhoto, "", ""}
	elseif type(playerPhoto) == "table" then
		params.dataTb.playerPhoto = playerPhoto
	end

	require "luascript/script/game/scene/gamedialog/activityAndNote/acSrcxOrderDetailSD"
	local td = acSrcxOrderDetailSD:new()
	local initData = {layerNum = params.layerNum, titleStr = params.titleStr, width = params.width, height = params.height, jpgBg=params.jpgBg, dataTb=params.dataTb}
	td:init(initData)
end
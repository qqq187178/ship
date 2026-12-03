local MAX_ROW_NUM = 3
local CELL_WIDTH = 95
local CELL_HEIGHT = 115

-- 主界面右上角快捷按钮layer
mainUiQuickBtn = {
	parent = nil, -- 父节点
    layerNum = nil,
    bgLayer = nil,
    pauseTick = nil,

    btnList = {}, -- 按钮列表
    layerWidth = G_VisibleSizeWidth,
    layerHeight = CELL_HEIGHT * MAX_ROW_NUM,
    displayFlag = 1, -- 显示状态 0=正在处理 1=显示 2=隐藏
    rowNum = 0,
}

-- 需要显示的按钮列表（按自然表顺序显示,每一排最右边的按钮为第一个）
local quickBtnCfg = {}

function mainUiQuickBtn:dispose()
	base:removeFromNeedRefresh(self)
	if self.bgLayer then
		self.bgLayer:removeFromParentAndCleanup(true)
	end
	self.bgLayer = nil
	self.parent = nil
    self.layerNum = nil
    self.pauseTick = nil
	self.initQuickBtnCfgFlag = nil

    self.btnList = {} -- 按钮列表
    self.layerWidth = G_VisibleSizeWidth
    self.layerHeight = CELL_HEIGHT * MAX_ROW_NUM
    self.displayFlag = 1 -- 显示状态 0=正在处理 1=显示 2=隐藏
    self.rowNum = 0
	quickBtnCfg = {}
end

function mainUiQuickBtn:initQuickBtnCfg()
	-- 需要显示的按钮列表（按自然表顺序显示,每一排最右边的按钮为第一个）
	quickBtnCfg = {
		-- bType: 按钮类型 1=普通按钮  2=显示倒计时的按钮
		-- checkShowFunc: 判断是否显示的
		button = {
			-- row = 1
			{
				{ bType=1, key="activity", icon="main_ui_activity.png", name="activity" }, -- 活动按钮 
				{ bType=1, key="dailyHappy", icon="ffac_enterIcon.png", name="activity_ffac_title" }, -- 每日福利
				{ bType=1, key="facebook", icon="quickIcon_facebook.png", name="buyGoldDiscounts6" }, -- facebook
				{ bType=1, key="firstRecharge", icon="ac_1.png", name="firstRechargeLabel", actionPicStart = 1, actionPicEnd = 14 }, -- 首充
			},
			-- row = 2
			{
				{ bType=1, key="dylb", icon="quickIcon_acSubscribe.png", name="ac_subscribe_title" }, -- 订阅礼包
				{ bType=1, key="platWar", icon="platWar_mainIcon.png", name="platWar_btnName" }, -- 平台战
				{ bType=1, key="ryml", icon="ac_ryml_icon2.png", name="activity_ryml_title" }, -- 荣耀密令
				{ bType=1, key="qghd", icon="ac_qghd_enterIcon.png", name="ac_qghd_title" }, -- 抢购活动
				{ bType=1, key="hby", icon="quickIcon_redBag.png", name="ac_hby_title" }, -- 抢购活动
				{ bType=1, key="kxdllj", icon="ac_kxdllj.png", name="ac_kxdllj_lb5" }, -- 可选登录领奖
				{ bType=1, key="kxdlljTD", icon="kxdlljTD_icon.png", name="ac_kxdllj_lb5" }, -- 可选登录领奖(塔防)
				{ bType=1, key="hygd", icon="ac_hygd_icon.png", name="ac_hygd_title" }, -- 老玩家回归
				{ bType=1, key="crossDrill", icon="crossDrill_icon.png", name="crossDrill_name" }, -- 跨服军演
				{ bType=1, key="OceanExpedition", icon="oe_master_btn.png", name="oceanExpedition_master_btn" }, -- 远洋出征 伟大领袖
				{ bType=1, key="Gerrecall", icon="acGerrecall_icon.png" }, -- 德国召回礼包
				{ bType=1, key="certification", icon="quickIcon_realName.png", name="setRealName_title" }, -- 实名认证
				{ bType=1, key="3kBind", icon="3k_bindPhone.png", name="bindIphone" }, -- 3k绑定手机按钮
				{ bType=1, key="movgaBind", icon="quickIcon_realName.png", name="movgaBindEmail_bnt1" }, -- 德国绑定邮箱
				{ bType=1, key="bzdl", icon="ac_bzdl_icon.png", name="activity_bzdl_title", actionPicStart = 0, actionPicEnd = 9 }, -- 宝藏打捞
				{ bType=1, key="zhffGift", icon="acRecallpay_icon.png", name="ac_zhff_title" }, -- 召回付费礼包
				{ bType=1, key="lldj", icon="acLldjIcon.png", name="lldj_title" }, -- 历练对决
				{ bType=1, key="serverSeaWarTeam", icon="serverSeaWarTeam_mainIcon1.png", name="serverSeaWarTeam_title" }, -- 海域争霸
				{ bType=1, key="kingBattle", icon="kingBattle_enterIcon.png", name="kingBattle_title" }, -- 王者之争
				{ bType=1, key="czsxy", icon="ac_czsxy_icon.png", name="activity_czsxy_title"},
			},
			-- row = 3
			{
				{ bType=1, key="newGift", icon="main_ui_7day.png", name="signBtn" }, -- 新手7天签到领奖
				{ bType=1, key="addAlliance", icon="main_ui_join_alliance.png", name="sample_build_name_15" }, -- 加入军团奖励
				{ bType=2, key="sctjgift", icon="quickIcon_acSctjgift.png", name="activity_sctjgift_title" }, -- 军需包
				{ bType=2, key="aiShop", icon="aiShopIcon.png", name="aiShop_title" }, -- 惊喜礼包
				{ bType=2, key="ydlb", icon="ac_ydlb_icon.png", name="ac_ydlb_title", actionPicStart = 0, actionPicEnd = 11 }, -- 月度礼包
				{ bType=2, key="powerLarge", icon="mainBtnShip.png", name="powerSurgeTitle2" }, -- 明日战力暴增
				{ bType=2, key="onlineGift", name="onlinePackage_title" }, -- 在线奖励
				{ bType=1, key="acBundle", icon="ac_MM2024.png", gerIcon = "ac_Beer2024.png", name="acb2024ZQ_title", gerName="acb2024ZQDE_title"}, -- 活动组
				{ bType=1, key="acBundle2", icon="ac_groupTen_ger_icon.png",  gerIcon="ac_groupTen_ger_icon.png",name="acGroupTen_title", gerName="acGroupTen_title"}, -- 活动组
				{ bType=1, key="acBundle3", icon="acGroup_2024WZ_icon.png", name="ac_2024WZ_title", gerName="ac_2024WZ_title"}, -- 活动组3
				{ bType=1, key="acBundle4", icon="acGroup_bundle4_icon.png", name="ac_bundle4_title", gerName="ac_bundle4_title"}, -- 活动组4
				{ bType=1, key="acBundle5", icon="acSJB2024Icon.png", name="activity_sjb_title", gerName="activity_sjb_title"}, -- 世界杯
				{ bType=1, key="anniversary6", icon="winter21_icon_cn.png", name="ac_21winter_title" }, -- 周年庆
				{ bType=1, key="newYear22", icon="ac_22newYear_icon.png", name="ac_newYear22_title" }, -- 2022年元旦
				{ bType=2, key="fymm", icon="main_ui_fymm.png", name="activity_fymm_title" }, -- 福运满满
				{ bType=1, key="newRebind", icon="newRebindIcon.png", name="rebindAccountTitle" }, -- 北美重新绑定账号
				{ bType=1, key="seaDrillWar", icon="ac_seaDrillWar_icon.png", name="seaDrillWar_title" }, -- 军团演习
				{ bType=1, key="jjry", icon="ac_jjry_main_icon_v2.png", name="ac_jjry_jjyx_title" }, --机甲荣耀
				{ bType=1, key="bjhh", icon="acBjhh_icon.png", name="activity_bjhh_title" }, --机甲荣耀
				{ bType=1, key="hhzf", icon="ac_hhzf_icon.png", name="activity_hhzf_title" }, --幻海争锋
			},
		}

	}
end

function mainUiQuickBtn:initParams(params)
	self.parent = params.parent
	self.layerNum = params.layerNum
	self.position = params.pos
end

function mainUiQuickBtn:computeRowNum()
	self.rowNum = 0
	for row, v in pairs(quickBtnCfg.button) do
		local rowAddFlag = nil
		for idx, vv in pairs(v) do
			local btnTag = self:rowToTag(row, idx) 
			if self:checkShowBtn(btnTag) then
				if rowAddFlag == nil then -- 这一行有按钮显示，行数增加	
					rowAddFlag = true
					self.rowNum = self.rowNum + 1
				end
			end
		end
	end
	self.layerHeight = CELL_HEIGHT * self.rowNum
end

function mainUiQuickBtn:init(params)
	if self.initQuickBtnCfgFlag == nil then
		self:initQuickBtnCfg()
		local zdyCfg = zdyhdzVoApi:getCfg()
		for k, v in pairs(zdyCfg.groupList) do
			local activityVo = activityVoApi:getActivityVo(v.bandAc[1])
			if activityVo and activityVo.version and activityVoApi:isStart(activityVo) == true and k ~= 12
				and (tonumber(activityVo.version) >= v.bandAc[2][1] and tonumber(activityVo.version) <= v.bandAc[2][2])  then
				local tempTb = {}
				tempTb.bType = 1
				tempTb.key = "zdyhdz_"..k
				tempTb.icon = v.mIcon
				tempTb.name = v.mTitle
				tempTb.levelLimit = v.levelLimit
				tempTb.showType = v.showType
				tempTb.acGroupIdx = k
				table.insert(quickBtnCfg.button[3],tempTb)
			end
		end
	end

	self.initQuickBtnCfgFlag = true

	self:initParams(params)

	self:computeRowNum()

	self.bgLayer = CCLayer:create()
	self.bgLayer:setContentSize(CCSize(self.layerWidth, self.layerHeight))
	self.bgLayer:setPosition(self.position.x - self.layerWidth, self.position.y - self.layerHeight)
	self.parent:addChild(self.bgLayer, -1)

    local function switchHandler()
    	if G_checkClickEnable()==false then
            do return end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end

    	PlayEffect(audioCfg.mouseClick)

    	self:switchBtnMoveHandler()
    end

    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        self.switchBtn = LuaCCSprite:createWithSpriteFrameName("mainUi_btnUp.png", switchHandler)
    else
        self.switchBtn = LuaCCSprite:createWithSpriteFrameName("mainBtnUp.png", switchHandler)
        self.switchBtn:setScale(0.8)
    end
    self.switchBtn:setAnchorPoint(ccp(0.5,0.5))
    self.switchBtn:setPosition(self.layerWidth - CELL_WIDTH / 2, 0 - self.switchBtn:getContentSize().height / 2)
    self.switchBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer:addChild(self.switchBtn, 10)

	self:initAllBtn()

	self:sortBtnList()

	base:addNeedRefresh(self)
end

function mainUiQuickBtn:switchBtnMoveHandler(targetFlag)

	local lastFlag = self:getDisplayFlag()
	if lastFlag == 0 then
		do return end
	end

	if targetFlag and targetFlag == lastFlag then
		do return end
	end

	self:setDisplayFlag(0)

	local function actionEndHandler()
		self.switchBtn:setRotation(180 - (lastFlag - 1) * 180)
		self:setDisplayFlag(3 - lastFlag)
	end

	local function btnMoveEnd(noCallBack)
		local move = CCMoveTo:create(0.3, ccp(self.switchBtn:getPositionX(), lastFlag == 1 and (self.layerHeight - CELL_WIDTH / 2) or (0 - self.switchBtn:getContentSize().height / 2)))
		local actionEndFunc = CCCallFunc:create(actionEndHandler)
		if noCallBack == true then
			self.switchBtn:runAction(move)
		else
    		self.switchBtn:runAction(G_getActionSequence({move, actionEndFunc}))
    	end
	end

	if lastFlag == 1 then -- 缩回
		self:refreshAllBtn(false, btnMoveEnd)
	else
		btnMoveEnd(true) -- 展开
		self:refreshAllBtn(true, actionEndHandler)
	end
end

function mainUiQuickBtn:initAllBtn()
	for row, v in pairs(quickBtnCfg.button) do
		for idx, vv in pairs(v) do
			local btnTag = self:rowToTag(row, idx)
			if self:checkShowBtn(btnTag) == true then
				self:addBtnSp(btnTag, vv)
			end
		end
	end
end

function mainUiQuickBtn:refreshLayerHeight()
	self.layerHeight = CELL_HEIGHT * self.rowNum
	self.bgLayer:setContentSize(CCSize(self.bgLayer:getContentSize().width, self.layerHeight))
	self.bgLayer:setPosition(self.position.x - self.layerWidth, self.position.y - self.layerHeight)
	self.switchBtn:setPosition(self.switchBtn:getPositionX(), self.switchBtn:getPositionY())
end

function mainUiQuickBtn:addBtnSp(btnTag, cfg)

	local function clickHandler(p1, p2, tag)
		if G_checkClickEnable()==false then
            do return end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
		self:clickBtn(tag)
	end

	-- 是否需要加载资源
	self:operateHandler(btnTag, 4)

	local pos = ccp(self.layerWidth - CELL_WIDTH / 2, self.layerHeight - CELL_WIDTH / 2)

	local btnSp = LuaCCSprite:createWithSpriteFrameName(self:getIconPicName(cfg), clickHandler)
	btnSp:setAnchorPoint(ccp(0.5, 0.5))
    btnSp:setPosition(pos)
    btnSp:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    btnSp:setTag(btnTag)
    local btnScale = (CELL_WIDTH - 10) / btnSp:getContentSize().height
    btnSp:setScale(btnScale)
    btnSp:setVisible(false)
    self.bgLayer:addChild(btnSp, 1)

    if cfg.key == "kingBattle" then
	    G_addOneEff(btnSp, getCenterPoint(btnSp), 15, "kingBattle_enterIconEff", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=1})
	end
	

	local size = CCSizeMake(CELL_WIDTH, 0)
	if cfg.key == "acBundle" then
		size = CCSizeMake(CELL_WIDTH+10, 0)
	end
	if cfg.key == "acBundle2" then
		size = CCSizeMake(CELL_WIDTH+10, 0)
	end
    local btnNameLb = GetTTFLabelWrap(self:getBtnNameStr(cfg), G_getLS(18, 16), size, kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop, "Helvetica-Bold")
    btnNameLb:setAnchorPoint(ccp(0.5, 1))
    btnNameLb:setPosition(btnSp:getContentSize().width / 2, G_isIOS() == true and 5 or 20)
    btnNameLb:setTag(32)
    btnNameLb:setScale(1 / btnScale)
    btnSp:addChild(btnNameLb)
    btnSp.nameLb = btnNameLb

    self:setBtnSpByTag(btnTag, btnSp)

    if cfg.bType == 2 then

    	local timeBg = LuaCCScale9Sprite:createWithSpriteFrameName("mainUI_quickBtn_timeBg.png",CCRect(22, 10, 2, 2), function()end)
        timeBg:setContentSize(CCSizeMake(timeBg:getContentSize().width, timeBg:getContentSize().height + 2))
        timeBg:setAnchorPoint(ccp(0.5, 0))
        timeBg:setPosition(btnSp:getContentSize().width / 2, G_isIOS() == true and 5 or 20)
        timeBg:setTag(33)
        timeBg:setScale(1 / btnScale)
        timeBg:setVisible(false)
        btnSp:addChild(timeBg)
       
        local timeLb = GetTTFLabel(GetTimeStr(base.serverTime), 20)
        timeLb:setAnchorPoint(ccp(0.5,0.5))
        timeLb:setPosition(getCenterPoint(timeBg))
        -- timeLb:setColor(G_Color_Build_Name)
        timeLb:setTag(11)
        timeBg:addChild(timeLb)

        btnSp.timeBg = timeBg
        btnSp.timeLb = timeLb

    	self:operateHandler(btnTag, 6)
    end

    if cfg.actionPicEnd then
	    -- 是否需要添加按钮动画
	    self:operateHandler(btnTag, 5)
	end
end

function mainUiQuickBtn:sortBtnList()
	self:computeRowNum()
	local startPosX = self.layerWidth
	local startPosY = self.layerHeight
	self.rowNum = 0
	for row, v in pairs(quickBtnCfg.button) do
		startPosX = self.layerWidth
		local rowAddFlag = nil
		for idx, vv in pairs(v) do
			local btnTag = self:rowToTag(row, idx) 
			if self:getBtnSpByTag(btnTag) then
				local btnSp = tolua.cast(self:getBtnSpByTag(btnTag), "LuaCCSprite")
				if btnSp and self:checkShowBtn(btnTag) == true then
					if rowAddFlag == nil then -- 这一行有按钮显示，行数增加	
						rowAddFlag = true
						self.rowNum = self.rowNum + 1
					end
					local pos = ccp(startPosX - CELL_WIDTH / 2, startPosY - (self.rowNum - 1) * CELL_HEIGHT - CELL_WIDTH / 2)
					if self:getDisplayFlag() == 1 then
						btnSp:setVisible(true)
						btnSp:setPosition(pos)
					end
					btnSp.showPos = pos
					startPosX = startPosX - CELL_WIDTH
				else
					btnSp:removeFromParentAndCleanup(true)
					self:setBtnSpByTag(btnTag, nil)
				end
			end
		end
	end
	self:refreshLayerHeight()
end

function mainUiQuickBtn:btnMoveAction(obj, pos, time, opacity, callBack)
	local move = CCMoveTo:create(time, pos)
	local fade = CCFadeTo:create(time, opacity)
	local spawn = G_getActionSpawn({move, fade})
	local function endHandler()
		if callBack then
			callBack()
		end
	end
	local endFunc = CCCallFunc:create(endHandler)
	local seq = G_getActionSequence({spawn, endFunc})
	obj:runAction(seq)
end

function mainUiQuickBtn:refreshAllBtn(flag, endCallBack, delay)
	if self.btnList then

		local function moveUp(obj, time, callBack)
			local pos = ccp(self.layerWidth - CELL_WIDTH / 2, self.layerHeight - CELL_WIDTH / 2)
			mainUiQuickBtn:btnMoveAction(obj, pos, time, 0, callBack)
		end

		local function moveDown(obj, time, callBack)
			local pos = ccp(self.layerWidth - CELL_WIDTH / 2, obj.showPos.y)
			mainUiQuickBtn:btnMoveAction(obj, pos, time, 50, callBack)
		end

		local function moveLeft(obj, time, callBack)
			local pos = ccp(obj.showPos.x, obj.showPos.y)
			mainUiQuickBtn:btnMoveAction(obj, pos, time, 255, callBack)
		end

		local function moveRight(obj, time, callBack)
			local pos = ccp(self.layerWidth - CELL_WIDTH / 2, obj.showPos.y)
			mainUiQuickBtn:btnMoveAction(obj, pos, time, 50, callBack)
		end

		local time1, time2 = 0.05, 0.03
		if newGuidMgr and newGuidMgr:isNewGuiding() == true then
			time1, time2 = 0, 0
		end

		local maxTime = -1
		for k, v in pairs(self.btnList) do
			local btnTag = v:getTag()
			local row, idx = self:tagToRow(btnTag)
			local timeUp = time1 + (row - 1) * time2
			local timeLeft = time1 + (idx - 1) * time2

			if flag == true then

				if maxTime < timeUp then
					maxTime = timeUp
				end

				v:setVisible(true)
				v:setOpacity(0)
				v.nameLb:setVisible(true)
				v.nameLb:setOpacity(0)

				local function opacityHandler()
					v.nameLb:setOpacity(255)
				end

				local function leftHandler()
					moveLeft(v, timeLeft, opacityHandler)
				end
				moveDown(v, timeUp, leftHandler)
			else
				if maxTime < (timeLeft + timeUp) then
					maxTime = timeLeft + timeUp - (time1 * 3)
				end
				if maxTime < 0 then
					maxTime = time1
				end
				local function changeVisibleFunc()
					if tolua.cast(v, "LuaCCSprite") then
						v:setVisible(opacity == 255)
					end
				end
				local function upHandler()
					moveUp(v, timeUp, changeVisibleFunc)
				end
				v.nameLb:setVisible(false)
				moveRight(v, timeLeft, upHandler)
			end

		end
		if maxTime >= 0 then
			if delay then
				maxTime = maxTime + delay
			end
			if endCallBack == nil then
				local function tmpHandler() end
				endCallBack = tmpHandler
			end
			local delayTime = CCDelayTime:create(maxTime)
			local callBackFunc = CCCallFunc:create(endCallBack)
			local seq = G_getActionSequence({delayTime, callBackFunc})
			self.bgLayer:runAction(seq)
		end
	end
end

function mainUiQuickBtn:hideAllBtn(callBack)
	self:switchBtnMoveHandler(2)
end

function mainUiQuickBtn:displayAllBtn(callBack)
	self:switchBtnMoveHandler(1)
end

function mainUiQuickBtn:setDisplayFlag(flag)
	self.displayFlag = flag
end

function mainUiQuickBtn:getDisplayFlag()
	return self.displayFlag
end

function mainUiQuickBtn:rowToTag(row, idx)
	return row * 100 + idx
end

function mainUiQuickBtn:tagToRow(tag)
	return math.floor(tag / 100), tag % 100
end

function mainUiQuickBtn:getBtnCfg(tag)
	local row, idx = self:tagToRow(tag)
	local cfg = nil
	if quickBtnCfg.button[row] then
		cfg = quickBtnCfg.button[row][idx]
	end
	return cfg
end

-- 是否可以刷新
function mainUiQuickBtn:checkCanRefresh()
	if self and self.bgLayer and tolua.cast(self.bgLayer, "CCLayer") ~= nil then
		return true
	end
	return false
end

function mainUiQuickBtn:getIconPicName(cfg)
	if cfg.key == "onlineGift" then
		return playerCfg.onlinePackage[playerVo.onlinePackage + 1].icon
	elseif cfg.key == "kxdllj" then
		if acKxdlljVoApi:getVersion() >= 2 then
			return "ac_kxdlljV"..acKxdlljVoApi:getVersion()..".png"
		else
			return cfg.icon
		end
	elseif cfg.key == "acBundle" then
		if G_isGermony() then
			return cfg.gerIcon
		else
			return cfg.icon
		end
	elseif cfg.key == "acBundle2" or cfg.key == "acBundle3" then 
		if G_isGermony() then
			return cfg.gerIcon
		else
			return cfg.icon
		end
		return cfg.gerIcon
	elseif cfg.key == "jjry" then
		local vo = activityVoApi:getActivityVo("jjry")
		local iconPic = "ac_jjry_main_icon.png"
		if vo and vo.appear and vo.appear >= 2 then
			iconPic = "ac_jjry_main_icon_v"..vo.appear..".png"
		end
		return iconPic
	else
		return cfg.icon
	end
end

function mainUiQuickBtn:getBtnNameStr(cfg)
	if cfg.key == "facebook" then
		local lbText = getlocal("facebookBtn")
        if G_curPlatName() == "9014001" or G_curPlatName() == "9014002" or G_curPlatName() == "9014005" then
            lbText = "Teman FB"
        end
        return lbText
	elseif cfg.key == "kxdllj" then
		if acKxdlljVoApi:getVersion() >= 2 then
			return getlocal("ac_kxdllj_lb5_v"..acKxdlljVoApi:getVersion())
		else
			return getlocal(cfg.name)
		end
	elseif cfg.key == "Gerrecall" then
        require "luascript/script/config/gameconfig/gerrecallCfg"
        local vo = activityVoApi:getActivityVo("gerrecall")
        vo:updateData(gerrecallCfg["cfg"..vo.cfg])
        local lbStr=""
        if tonumber(vo.u)==1 then -----1流失玩家  2活跃玩家
            lbStr="ac_movgazh2_title"
        else
            lbStr="ac_movgazh1_title"
        end
        return getlocal(lbStr)
	elseif cfg.key == "acBundle" then
		local nameStr = getlocal(cfg.name)
		if G_isGermony() == true and cfg.gerName then
			nameStr = getlocal(cfg.gerName)
		end
		return nameStr
	elseif cfg.key == "acBundle2" or cfg.key == "acBundle3" then
		local nameStr = getlocal(cfg.name)
		if G_isGermony() == true and cfg.gerName then
			nameStr = getlocal(cfg.gerName)
		end
		return nameStr
	elseif cfg.key == "czsxy" then
		local titleVer = 1
		if acCzsxyVoApi then
			titleVer = acCzsxyVoApi:getTitleVer()
		end
		local nameStr = getlocal((cfg.name).."_v"..titleVer)
		return nameStr
	else
		local btnNameKey = cfg.name
	    if base.harmonyversion == 1 and cfg.nameHarmony then
	    	btnNameKey = cfg.nameHarmony
	    end
	    return getlocal(btnNameKey)
	end
end

function mainUiQuickBtn:getBtnSpByTag(btnTag)
	if self.btnList == nil then
		do return end
	end
	return self.btnList[tostring(btnTag)]
end

function mainUiQuickBtn:setBtnSpByTag(btnTag, sp)
	if self.btnList == nil then
		do return end
	end
	self.btnList[tostring(btnTag)] = sp
end

function mainUiQuickBtn:getBtnSp(key)
	for row, v in pairs(quickBtnCfg.button) do
		for idx, vv in pairs(v) do
			if vv.key == key then
				local btnTag = self:rowToTag(row, idx)
				return self:getBtnSpByTag(btnTag)
			end
		end
	end
end

function mainUiQuickBtn:getBtnPos(key)
	local btnSp = self:getBtnSp(key)
	if btnSp then
		return ccp(btnSp:getPositionX(), btnSp:getPositionY())
	end
end

function mainUiQuickBtn:addBtnActionEffect(parentBg,scaleX,scaleY,flickerPos,picName,picNumEnd,picNumStart,frameTime,blendFlag)
    if parentBg then
        if parentBg:getChildByTag(31) == nil then
            local metalSp=CCSprite:createWithSpriteFrameName(picName..(picNumStart or 0)..".png")
            metalSp:setAnchorPoint(ccp(0.5,0.5))
            if scaleX then
                metalSp:setScaleX(scaleX)
            end
            if scaleY then
                metalSp:setScaleY(scaleY)
            end
            if flickerPos then
                metalSp:setPosition(flickerPos)
            else
                metalSp:setPosition(getCenterPoint(parentBg))
            end
            metalSp:setTag(31)
            if blendFlag ~= true then
	            G_setBlendFunc(metalSp, GL_SRC_ALPHA, GL_ONE)
	        end
            parentBg:addChild(metalSp,4)

            local targetAction = G_getImageSequenceAnimate(picName, (picNumStart or 1), (picNumEnd or 1), (frameTime or 0.1), true)
            metalSp:runAction(targetAction)
        end
    end
end

function mainUiQuickBtn:refreshBtnRedPoint(btnTag)
	local needFlag = self:checkShowTip(btnTag)
	if needFlag == true then
		self:addBtnRedPoint(btnTag)
	else
		self:removeBtnRedPoint(btnTag)
	end
end

function mainUiQuickBtn:addBtnRedPoint(btnTag)
	local btnSp = self:getBtnSpByTag(btnTag)
	if btnSp and btnSp.redSp == nil then
		local redSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
		redSp:setPosition(btnSp:getContentSize().width / 2 + 30, btnSp:getContentSize().height / 2 + 30)
		redSp:setScale(1 / btnSp:getScale())
		btnSp:addChild(redSp)
		btnSp.redSp = redSp
	end
end

function mainUiQuickBtn:removeBtnRedPoint(btnTag)
	local btnSp = self:getBtnSpByTag(btnTag)
	if btnSp and btnSp.redSp ~= nil then
		if tolua.cast(btnSp.redSp, "CCSprite") then
			btnSp.redSp:removeFromParentAndCleanup(true)
			btnSp.redSp = nil
		end
	end
end

function mainUiQuickBtn:refreshBtnTimeLabel(key, timeStr)
	local btnSp = self:getBtnSp(key)
	if btnSp and btnSp.timeBg and btnSp.timeLb then
		if G_checkIsSameString(btnSp.timeLb:getString(), timeStr) == false then
	        btnSp.timeLb:setString(timeStr)
	        btnSp.timeBg:setContentSize(CCSizeMake(btnSp.timeLb:getContentSize().width+8, btnSp.timeBg:getContentSize().height))
	        btnSp.timeLb:setPosition(getCenterPoint(btnSp.timeBg))
	        btnSp.timeBg:setVisible(true)
	    end
	end
end

function mainUiQuickBtn:tick()

	if self:checkCanRefresh() == false then
		do return end
	end

	if self.pauseTick == true then
		do return end
	end

	self.pauseTick = true

	local needSort = false

	for row, v in pairs(quickBtnCfg.button) do
		for idx, vv in pairs(v) do
			local btnTag = self:rowToTag(row, idx)
			if self:checkShowBtn(btnTag) == true then
				if self:getBtnSpByTag(btnTag) == nil then
					self:addBtnSp(btnTag, vv)
					needSort = true
				end
				self:refreshBtnRedPoint(btnTag)
				if vv.bType == 2 then -- 有倒计时的按钮，需要刷新倒计时
					self:operateHandler(btnTag, 6)
				end
			else
				if self:getBtnSpByTag(btnTag) ~= nil then
					needSort = true
				end
			end
		end
	end

	if needSort == true then
		self:sortBtnList()
	end

	self.pauseTick = nil
end

function mainUiQuickBtn:clickBtn(btnTag)
	if newGuidMgr:isNewGuiding() then --新手引导
        do return end
    end
	if self:getDisplayFlag() ~= 1 then
		do return end
	end
	local btnSp = self:getBtnSpByTag(btnTag)
	if btnSp and tolua.cast(btnSp, "LuaCCSprite") then
		local scale1 = CCScaleTo:create(0.1, btnSp:getScale() * 0.9, btnSp:getScale() * 0.9)
		local scale2 = CCScaleTo:create(0.05, btnSp:getScale(), btnSp:getScale())
		btnSp:runAction(G_getActionSequence({scale1, scale2}))
		return self:operateHandler(btnTag, 1)
	end
end

-- 是否显示按钮
function mainUiQuickBtn:checkShowBtn(btnTag)
	return self:operateHandler(btnTag, 2)
end

-- 按钮上是否有红点提示
function mainUiQuickBtn:checkShowTip(btnTag)
	return self:operateHandler(btnTag, 3)
end

-- 获取按钮的世界坐标
function mainUiQuickBtn:getBtnGlobalPos(key)
	if self:checkCanRefresh() == true then
		local pos = self:getBtnPos(key)
		if pos then
			return self.bgLayer:convertToWorldSpace(pos)
		end
	end
end

-- oType:操作类型 1=点击 2=判断是否显示 3=判断是否提示红点
-- 注意！！！！！代码逻辑超过4行的，封成方法！！！
function mainUiQuickBtn:operateHandler(btnTag, oType)
	local cfg = self:getBtnCfg(btnTag)
	if oType == 1 then
		-- print("operateHandler",btnTag,oType,cfg.key)
	end
	if cfg then
		if cfg.key == "activity" then -- 活动按钮
			if oType == 1 then
				self:showAcAndNote()
			elseif oType == 2 then
				return true
			elseif oType == 3 then
				if activityVoApi:checkActivityFlicker() then
					return true
				end
				if (activityVoApi:hadActivity() or noteVoApi:hadNote() or dailyActivityVoApi:getActivityNum()>0) and activityVoApi:getRedPointNum()>0 then
					return true
				end
			end
		elseif cfg.key == "dailyHappy" then -- 每日福利
			if oType == 1 then
				self:showDailyHappy()
			elseif oType == 2 then
				local lvLimit=acFFAcVoApi:getLvLimit()
			    if (base.mrthlb ~= 0 or base.gpsjSwitch ~= 0 or base.dybjj ~= 0 or base.tjlb ~= 0) and playerVoApi:getPlayerLevel() >= lvLimit then
			        return true
			    end
			elseif oType == 3 then
				return self:checkDailyHappyShowRedPoint()
			end
		elseif cfg.key == "dylb" then
			if oType == 1 then
				acSubscribeDialog:showDialog(self.layerNum + 1)
			elseif oType == 2 then
				local isGerIos=G_curPlatName()=="9005001" and G_Version>=21
			    local isGerAndroid=G_curPlatName()=="9005002" and G_Version>=26
			    if base.dylb==1 and (isGerIos or isGerAndroid) then
			    	return true
			    end
			elseif oType == 3 then
				return acSubscribeDialog:canDraw()
			elseif oType == 4 then
				require "luascript/script/game/scene/gamedialog/activityAndNote/acSubscribeDialog"
			    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
			    spriteController:addPlist("public/acSubscribe.plist")
			    spriteController:addTexture("public/acSubscribe.png")
			    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			end
		elseif cfg.key == "facebook" then
			if oType == 1 then
				self:showFaceBook()
			elseif oType == 2 then
				if base.ifFriendOpen==1 and G_curPlatName() ~= "9006001" and G_curPlatName() ~= "9006002" and G_loginAccountType ~= 2 then
					return true
				end
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "platWar" then
			if oType == 1 then
				platWarVoApi:showMainDialog(self.layerNum + 1)
			elseif oType == 2 then
				return platWarVoApi:checkOpen()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "ryml" then
			if oType == 1 then
				self:showRymlDialog()
			elseif oType == 2 then
				local acRymlVo = activityVoApi:getActivityVo("ryml")
			    if acRymlVo and activityVoApi:isStart(acRymlVo)==true and playerVoApi:getPlayerLevel()>=acRymlVo.acCfg.levelLimit and G_isShowZeroPay("ryml")==true then
			        return true
			    end
			elseif oType == 3 then
				return acRymlVoApi:canReward()
			end
		elseif cfg.key == "qghd" then
			if oType == 1 then
				acQghdVoApi:showMainDialog(self.layerNum + 1)
			elseif oType == 2 then
				return self:checkQghdShow()
			elseif oType == 3 then
				return acQghdVoApi:canReward()
			end
		elseif cfg.key == "hby" then
			if oType == 1 then
				acHbyVoApi:showMainDialog(self.layerNum + 1)
			elseif oType == 2 then
				return self:checkHbyShow()
			elseif oType == 3 then
				return acHbyVoApi:canReward()
			end
		elseif cfg.key == "kxdllj" then
			if oType == 1 then
				acKxdlljVoApi:showMainDialog(self.layerNum + 1)
			elseif oType == 2 then
				return self:checkKxdllj()
			elseif oType == 3 then
				return acKxdlljVoApi:canReward()
			end
		elseif cfg.key == "kxdlljTD" then
			if oType == 1 then
				kxdlljTDVoApi:showMainDialog(self.layerNum + 1)
			elseif oType == 2 then
				return self:checkKxdlljTD()
			elseif oType == 3 then
				return kxdlljTDVoApi:canReward()
			end
		elseif cfg.key == "newGift" then
			if oType == 1 then
				newGiftsVoApi:showSignMainDialog(self.layerNum + 1)
			elseif oType == 2 then
				if base.isSignSwitch==0 then
					return false
				end
				return newGiftsVoApi:hasReward() ~= -1
			elseif oType == 3 then
				return newGiftsVoApi:hasReward() == 1
			end
		elseif cfg.key == "sctjgift" then
			if oType == 1 then
				self:showSctjGiftDialog()
			elseif oType == 2 then
				return self:checkSctjgift()
			elseif oType == 3 then
				return false
			elseif oType == 6 then
				self:refreshSctjgiftTime()
			end
		elseif cfg.key == "powerLarge" then -- 明日战力暴增
			if oType == 1 then
				self:showPowerLarge()
			elseif oType == 2 then
				if base.isNd == 1 and base.nextDay == nil then
					return true
				end
			elseif oType == 3 then
				if G_getWeeTs(base.serverTime) ~= G_getWeeTs(playerVoApi:getRegdate()) then
					return true
				end
			elseif oType == 6 then
				self:refreshPowerLargeTime()
			end
		elseif cfg.key == "dailyLottery" then -- 每日幸运币抽奖
			if oType == 1 then
				self:showDailyLottery()
			elseif oType == 2 then
				if base.supplyShop == 0 then
					return true
				end
			elseif oType == 3 then
				if dailyVoApi:isFree() or dailyVoApi:getLuckyCoins() > 0 then
					return true
				end
			end
		elseif cfg.key == "onlineGift" then -- 在线奖励
			if oType == 1 then
				popDialog:createOnlinePackage(sceneGame,3)
			elseif oType == 2 then
				local time = playerVo.onlineTime
				if time and time > 0 and newGuidMgr:isNewGuiding() == false and playerVoApi:checkIfGetAllOnlinePackage() == false and base.ifOnlinePackageOpen == 1  then
				  	return true
				end
			elseif oType == 3 then
				if playerVoApi:getLastNeedOnlineTime() == 0 then
					return true
				end
			elseif oType == 6 then
				self:refreshOnlineGiftTime()
			end
		elseif cfg.key == "addAlliance" then -- 加入军团奖励
			if oType == 1 then
				self:showAddAllianceDialog()
			elseif oType == 2 then
				local isReward = base.joinReward--是否领取首次加入军团奖励
			    local buildVo = buildingVoApi:getBuildingVoByBtype(15)[1]--军团建筑
			    if base.isAllianceSwitch == 1 and buildVo and buildVo:getStatus() >= 0 and isReward == 0 and G_checkSwitchOpen("allianceRightEnter") == true then
			    	return true
			    end
			elseif oType == 3 then
				return allianceVoApi:checkIsHasAlliance()
			end
		elseif cfg.key == "firstRecharge" then -- 首充礼包
			if oType == 1 then
				self:showFirstRecharge()
			elseif oType == 2 then
				local vo = activityVoApi:getActivityVo("firstRecharge")
				if platCfg.platShowFirstRechargeBtn[G_curPlatName()] and vo and activityVoApi:isStart(vo) then
			      	if vo.over==false and vo.hasData==true and vo.initCfg==true then
			        	return true
			      	end
				end
			elseif oType == 3 then
				return false
			elseif oType == 5 then
				local btnSp = self:getBtnSp(cfg.key)
				if btnSp then
					self:addBtnActionEffect(btnSp,nil,nil,nil,"ac_",cfg.actionPicEnd, cfg.actionPicStart, 0.2, true)
				end
			end
		elseif cfg.key == "aiShop" then -- AI商店
			if oType == 1 then
				aiShopVoApi:showDialog(self.layerNum + 1)
			elseif oType == 2 then
				if aiShopVoApi and aiShopVoApi:checkIfOpen() == true then
		        	return true
				end
			elseif oType == 3 then
				return false
			elseif oType == 6 then
				self:refreshAiShopTime()
			end
		elseif cfg.key == "3kBind" then
			if oType == 1 then
				self:show3kBindDialog()
			elseif oType == 2 then
				return self:check3kBind()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "movgaBind" then
			if oType == 1 then
				self:showMovgaBindMail()
			elseif oType == 2 then
				return self:checkMovgaBind()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "certification" then
			if oType == 1 then
				popDialog:createRealName(sceneGame,self.layerNum + 1)
			elseif oType == 2 then
				return self:checkCertification()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "Gerrecall" then
			if oType == 1 then
				self:showGerrecallDialog()
			elseif oType == 2 then
				local gerrecallVo = activityVoApi:getActivityVo("gerrecall")
			    if gerrecallVo and activityVoApi:isStart(gerrecallVo)==true and gerrecallVo.levelLimit and playerVoApi:getPlayerLevel()>=gerrecallVo.levelLimit then
			        return true
			    end
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "OceanExpedition" then
			if oType == 1 then
				oceanExpeditionVoApi:showMasterHappySmallDialog(self.layerNum + 1)
			elseif oType == 2 then
				return oceanExpeditionVoApi:checkMasterLabelTime()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "zhffGift" then
			if oType == 1 then
				self:showZhffGift()
			elseif oType == 2 then
				return self:checkZhffGift()
			elseif oType == 3 then
				return false
			elseif oType == 4 then
				-- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
	            -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)            
	            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acRecallpay.plist")
	            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
	            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
			end
		elseif cfg.key == "bzdl" then
			if oType == 1 then
				self:showBzdlDialog()
			elseif oType == 2 then
			    if acBzdlVoApi then
			        return acBzdlVoApi:showQuickIcon()
			    else
			    	return false
			    end
			elseif oType == 3 then
				return acBzdlVoApi:canReward()
			elseif oType == 5 then
				local btnSp = self:getBtnSp(cfg.key)
				if btnSp then
					self:addBtnActionEffect(btnSp,0.8,0.8,nil,"ac_bzdlFlicker_",cfg.actionPicEnd, cfg.actionPicStart)
				end
			end
		elseif cfg.key == "czsxy" then
			if oType == 1 then
				self:showCzsxyDialog()
			elseif oType == 2 then
			    if acCzsxyVoApi then
			        return acCzsxyVoApi:showQuickIcon()
			    else
			    	return false
			    end
			elseif oType == 3 then
				return acCzsxyVoApi:canReward()
			end
		elseif cfg.key == "ydlb" then
			if oType == 1 then
				self:showYdlbDialog()
			elseif oType == 2 then
				return ydlbVoApi:isShowIcon()
			elseif oType == 3 then
				return false
			elseif oType == 4 then
				require "luascript/script/componet/ydlbSmallDialog"
		        require "luascript/script/game/gamemodel/ydlb/ydlbVoApi"
			elseif oType == 5 then
				local btnSp = self:getBtnSp(cfg.key)
				if btnSp then
					self:addBtnActionEffect(btnSp,0.8,0.8,nil,"ac_ydlb_icon_",cfg.actionPicEnd, cfg.actionPicStart)
				end
			elseif oType == 6 then
				self:refreshYdlbTime()
			end
		elseif cfg.key == "acBundle" or cfg.key == "acBundle3" or cfg.key == "acBundle4" or cfg.key == "acBundle5" then
			if oType == 1 then
				self:showAcBundleDialog(cfg, cfg.key)
			elseif oType == 2 then
				require "luascript/script/game/gamemodel/activity/acBundleVoApi"
				if cfg.key == "acBundle3" or cfg.key == "acBundle4" or cfg.key == "acBundle5" then
					return acBundleVoApi:isShowOther(cfg.key)
				else
					return acBundleVoApi:isShow()
				end
			elseif oType == 3 then
				require "luascript/script/game/gamemodel/activity/acBundleVoApi"
				return acBundleVoApi:canReward(cfg.key)
			elseif oType == 4 then
				require "luascript/script/game/gamemodel/activity/acBundleVoApi"
				if cfg.key == "acBundle4" then
					require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog_gjwf" -- 平常的活动组入口界面
					-- require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog_newYear"
				elseif cfg.key == "acBundle5" then
					require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog_WorldCup" -- 平常的活动组入口界面
				else
					require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog" -- 平常的活动组入口界面
				end
			end
		elseif cfg.key == "acBundle2" then
			if oType == 1 then
				self:showAcBundleDialog2(cfg)
			elseif oType == 2 then
				require "luascript/script/game/gamemodel/activity/acBundleVoApi2"
				return acBundleVoApi2:isShow()
			elseif oType == 3 then
				require "luascript/script/game/gamemodel/activity/acBundleVoApi2"
				return acBundleVoApi2:canReward()
			elseif oType == 4 then
				require "luascript/script/game/gamemodel/activity/acBundleVoApi2"
				require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog2"
			end
		elseif cfg.key == "hygd" then
			if oType == 1 then
				self:showAcHygdDialog()
			elseif oType == 2 then --是否显示
				require "luascript/script/game/gamemodel/activity/acHygdVoApi"
				return acHygdVoApi:getIsShowIcon()
			elseif oType == 3 then --提示红点
				require "luascript/script/game/gamemodel/activity/acHygdVoApi"
				return acHygdVoApi:canReward()
			elseif oType == 4 then --require

			end
		elseif cfg.key == "test" then	--1=点击 2=判断是否显示 3=判断是否提示红点
			if oType == 1 then
				self:showtestBtn()
			elseif oType == 2 then
				return true
			elseif oType == 3 then
				return true
			elseif oType == 4 then
				
			end
		elseif cfg.key == "anniversary6" then
			if oType == 1 then
				local titleStr = getlocal("activity_21winter_title")
				require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversary5Dialog"
                local td = acAnniversary5Dialog:new()
                tabTb = {}
                local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
                sceneGame:addChild(vd,4)
			elseif oType == 2 then
				return self:checkIsSixYearAc()
			end
		elseif cfg.key == "newYear22" then -- 2022年 元旦活动 
			if oType == 1 then
				acTzjwVoApi:showMainDialog(4)
			elseif oType == 2 then
				return self:checkIsNewYear22()
			end
		elseif cfg.key == "crossDrill" then -- 跨服军演
			if oType == 1 then
				crossDrillVoApi:showHelloDialog(4)
			elseif oType == 2 then
				return self:checkCrossDrillShow()
			elseif oType == 3 then
				if crossDrillVoApi:getLeftTimes() > 0 then
					return true
				end
			end
		elseif cfg.key == "fymm" then -- 福运满满
			require "luascript/script/game/gamemodel/activity/acFymmVoApi"
			require "luascript/script/game/gamemodel/activity/acFymmVo"
			if oType == 1 then -- 打开活动界面
				self:showFymmDialog()
			elseif oType == 2 then -- 是否需要展示出来
				return acFymmVoApi:checkFymmNeedShow()
			elseif oType == 3 then
				return acFymmVoApi:canReward()
			elseif oType == 6 then
				return self:refreshFymmGiftTime()
			end
		elseif cfg.key == "lldj" then -- 历练对决
			if oType == 1 then
				acLldjVoApi:openMainDialog(4)
			elseif oType == 2 then
				return acLldjVoApi:isOpen()
			elseif oType == 3 then
				-- if crossDrillVoApi:getLeftTimes() > 0 then
				-- 	return true
				-- end
			end
		elseif cfg.key == "serverSeaWarTeam" then
			if oType == 1 then
				self:showSeaWarDialog()
			elseif oType == 2 then
				return self:checkSeaWarBtn()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "kingBattle" then
			if oType == 1 then
				kingBattleVoApi:showEnterDialog(3)
			elseif oType == 2 then
				return kingBattleVoApi:isOpen()
			elseif oType == 3 then
				return kingBattleVoApi:checkMainShowRedPoint()
			end
		elseif cfg.key == "newRebind" then
			if oType == 1 then
				G_showRebindAccountSD(4, true)
			elseif oType == 2 then
				return G_checkShowRebind()
			elseif oType == 3 then
				return false
			end
		elseif cfg.key == "jjry" then
			if oType == 1 then
				require("luascript/script/game/gamemodel/activity/acJjryVoApi")
				acJjryVoApi:showJjryMainDialog(self.layerNum+1)
			elseif oType == 2 then
				require("luascript/script/game/gamemodel/activity/acJjryVoApi")
				return  acJjryVoApi:isShow()
			elseif oType == 3 then
				require("luascript/script/game/gamemodel/activity/acJjryVoApi")
				return acJjryVoApi:canReward()
			end
		elseif cfg.key == "seaDrillWar" then
			if oType == 1 then
				require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
				if seaDrillWarVoApi:switchOpen() == false then
					G_showTipsDialog(getlocal("not_open"))
					return false
				end
				seaDrillWarVoApi:showMainDialog(self.layerNum+1)
			elseif oType == 2 then
				require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
				return seaDrillWarVoApi:isOpen() and seaDrillWarVoApi:canPlay(true)
			elseif oType == 3 then
				require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
				return seaDrillWarVoApi:isOpen() and seaDrillWarVoApi:canPlay(true) and (seaDrillWarVoApi:haveTimes() or seaDrillWarVoApi:taskCanReward() or seaDrillWarVoApi:zgCanReward())
			elseif oType == 4 then
				require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
			end
		elseif cfg.key == "bjhh" then -- 保驾护航 活动
			if acBjhhVoApi then
				if oType == 1 then
					acBjhhVoApi:showMainSD(3)
				elseif oType == 2 then
					return acBjhhVoApi:isOpen()
				elseif oType == 3 then
					return acBjhhVoApi:canReward()
				end
			end
		elseif cfg.key == "hhzf" then
			if acHhzfVoApi then
				if oType == 1 then
					acHhzfVoApi:showMainDialog(3)
				elseif oType == 2 then
					return acHhzfVoApi:isOpen()
				elseif oType == 3 then
					return acHhzfVoApi:canReward()
				end
			end
		else
			local keyTb = Split(cfg.key,"_")
			if keyTb[1] and keyTb[2] and keyTb[1] == "zdyhdz" then
				if oType == 1 then
					self:showZdyhdzDialog(cfg,keyTb[2])
				elseif oType == 2 then
					return zdyhdzVoApi:isShow(keyTb[2])
				elseif oType == 3 then
					return zdyhdzVoApi:canReward(keyTb[2])
				elseif oType == 4 then
					-- require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog2"
					require "luascript/script/game/scene/gamedialog/activityAndNote/zdyhdzDialog"
				end
			end
		end
	end
	return false
end

--活动组
function mainUiQuickBtn:showZdyhdzDialog(cfg,version)
	if cfg.showType == 5 then -- 圣诞节特殊的
		require "luascript/script/game/scene/gamedialog/activityAndNote/acBundleDialog_Christmas"
		self:showAcBundleDialog(cfg)
		do return end
	end

	local td = zdyhdzDialog:new(version,self.layerNum+1)
	local titleStr = getlocal(cfg.name)
	if cfg.levelLimit and (playerVoApi:getPlayerLevel() < cfg.levelLimit) then
        G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {cfg.levelLimit}))
        do return end
    end
	local tabTb = {}
	local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,self.layerNum+1);
	sceneGame:addChild(vd,self.layerNum+1)
end

--海域争霸
function mainUiQuickBtn:showSeaWarDialog()
	serverSeaWarTeamVoApi:showMainDialog(self.layerNum+1)
end

function mainUiQuickBtn:checkSeaWarBtn()
	local state,leftTime=serverSeaWarTeamVoApi:getTimeLV()
	if state and state > 0 then
		return true
	end
	return false
end

function mainUiQuickBtn:checkSeaWarEff()
	local state=serverSeaWarTeamVoApi:getBtnEffState()
	if state and state~=self.seaWarEff then
		local btnSp = self:getBtnSp("serverSeaWarTeam")
		if btnSp then
			local effSp=tolua.cast(btnSp:getChildByTag(3366),"CCSprite")
			if effSp then
				effSp:stopAllActions()
				effSp:removeFromParentAndCleanup(true)
				effSp=nil
			end
			-- G_addOneEff(btnSp, G_getC(btnSp), 15, "newUI_boat_eff1_wave", {delay = 0.08, scale = 2, childNum=1})
		end
	end
end

--老玩家回归
function mainUiQuickBtn:showAcHygdDialog()
	acHygdVoApi:showDialog(self.layerNum+1)
end

--test
function mainUiQuickBtn:showtestBtn()
	require "luascript/script/game/gamemodel/activity/acGxzjVo"
	require "luascript/script/game/gamemodel/activity/acGxzjVoApi"
	require "luascript/script/game/scene/gamedialog/activityAndNote/acGxzjDialog"
	acGxzjVoApi:showDialog(self.layerNum+1, refreshCallFunc)
end

--活动组
function mainUiQuickBtn:showAcBundleDialog(cfg, bundleKey)
	local td = acBundleDialog:new(bundleKey, cfg.acGroupIdx)
	local titleStr = getlocal(cfg.name)
	if G_isGermony() == true and cfg.gerName then
		titleStr = getlocal(cfg.gerName)
	end
	local tabTb = {}
	local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,self.layerNum+1);
	sceneGame:addChild(vd,self.layerNum+1)
end
function mainUiQuickBtn:showAcBundleDialog2(cfg)
	local td = acBundleDialog2:new()
	local titleStr = getlocal(cfg.name)
	if G_isGermony() == true then
		titleStr = getlocal(cfg.gerName)
	end
	local tabTb = {}
	local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,self.layerNum+1);
	sceneGame:addChild(vd,self.layerNum+1)
end

-- 幸运币抽奖
function mainUiQuickBtn:showDailyLottery()
	if base.harmonyversion == 1 then
        require "luascript/script/game/scene/gamedialog/dailyDialogForHarmony"
        local dd = dailyDialogForHarmony:new()
        local tbArr={getlocal("harmony_lotteryCommon"),getlocal("harmony_lotterySenior")}
        local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("harmony_daily_scene_title"),true,self.layerNum+1)
        sceneGame:addChild(vd,self.layerNum+1)
    elseif G_getBHVersion() ==2 or G_isKakao() == true then--版号版本或韩国平台直接是奖品兑换
        require "luascript/script/game/scene/gamedialog/dailyTwoDialog"
        local dd = dailyTwoDialog:new()
        local dailyTwo = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("dailyUseIt"),true,self.layerNum+1)
        sceneGame:addChild(dailyTwo,self.layerNum+1)
    else
        require "luascript/script/game/scene/gamedialog/dailyDialog"
        local dd = dailyDialog:new()
        local tbArr={getlocal("lotteryCommon"),getlocal("lotterySenior")}
        local vd = dd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("daily_scene_title"),true,self.layerNum+1)
        sceneGame:addChild(vd,self.layerNum+1)   
    end
end

function mainUiQuickBtn:showAddAllianceDialog()
	local function showDialog()
        require "luascript/script/componet/joinAllianceSmallDialog"
        local sDialog = joinAllianceSmallDialog:new()
        sDialog:init(self.layerNum + 1)
    end
    
    local function getRecommendList()
        local reset = allianceVoApi:IfNeedResetRecommendList()
        if reset == true then
            allianceVoApi:resetRecommendList(showDialog)
        else
            showDialog()
        end
    end

    local function getListHandler(fn,data)
        if base:checkServerData(data)==true then
            getRecommendList()
            allianceVoApi:setLastListTime(base.serverTime)
            allianceVoApi:setNeedFlag(showType,0)
        end
    end
    local showType=allianceVoApi:getShowListType()
    if allianceVoApi:getNeedGetList() or allianceVoApi:getRankOrGoodNum()==0 or allianceVoApi:getNeedFlag(showType)==1 then
        if showType==0 then
            socketHelper:allianceList(getListHandler,0)
        else
            socketHelper:allianceList(getListHandler,1)
        end
    else
        getRecommendList()
    end
end

function mainUiQuickBtn:showAcAndNote()
	activityVoApi:showAcitveMainDialog(self.layerNum + 1)
end

function mainUiQuickBtn:showDailyHappy(openTab,layerNum)
	local lvLimit=acFFAcVoApi:getLvLimit()
	if playerVoApi:getPlayerLevel() < lvLimit then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("joinNeedLv",{lvLimit}),30)
        return
    end
    local acTitle=getlocal("activity_ffac_title")
    local openDialog=acFFAcDialog:new(openTab)
    local ptb={}
	local layer = self.layerNum + 1
	if layerNum then
		layer = layerNum
	end
	local vd
	require("luascript/script/game/gamemodel/activity/acActiveShopVoApi")
	local vo = acActiveShopVoApi:getAcVo()
	if vo and activityVoApi:isStart(vo) and (vo.version == 7 or vo.version == 8) then
		vd = openDialog:init("panelBg_Christmas.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, {"btnClose_common.png","btnClose_common.png"}, getlocal(acTitle), true, layer, {bgUseParam=true});
	else
		vd = openDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, nil, nil, getlocal(acTitle), true, layer);
	end 
    sceneGame:addChild(vd,layer)
end

function mainUiQuickBtn:showFaceBook()
	if(G_curPlatName()=="9013001" and G_Version<3) then
        local tmpTb={}
        tmpTb["action"]="showSocialView"
        tmpTb["parms"]={}

        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    else
      	friendVoApi:showFriendDialog()
   	end
end

function mainUiQuickBtn:showRymlDialog()
	local rymlDialog = acRymlDialog:new()
    local vd = rymlDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{getlocal("ac_ryml_tab1"),getlocal("ac_ryml_tab2"),getlocal("ac_ryml_tab3")},nil,nil,getlocal("activity_ryml_title"),true,self.layerNum + 1)
    sceneGame:addChild(vd,self.layerNum + 1)
end

function mainUiQuickBtn:checkKxdllj()
	local acKxdlljVo = activityVoApi:getActivityVo("kxdllj") -- 可选登陆领奖
    if (acKxdlljVo~=nil and activityVoApi:isStart(acKxdlljVo)) then
        if acKxdlljVo.r ~= nil and acKxdlljVo.r == 1 then
            return false
        else
            return true
        end
    end
    return false
end
function mainUiQuickBtn:checkIsNewYear22()
	local acVo = activityVoApi:getActivityVo("tzjw") --添砖加瓦
	if (acVo~=nil and activityVoApi:isStart(acVo)) then
        return true
    end
	return false
end


function mainUiQuickBtn:checkIsSixYearAc()
	--local xytzVo = activityVoApi:getActivityVo("xytz") -- 幸运骰子
    --local wxtmVo = activityVoApi:getActivityVo("wxtm") -- 五星同盟
    local zzjx2Vo = activityVoApi:getActivityVo("zzjx2") -- 指针精选2
    local sznczflVo = activityVoApi:getActivityVo("sznczfl") -- 三周年充值返利
    local pfzmVo = activityVoApi:getActivityVo("pfzm") -- 皮肤专卖
	--local activeTaskVo = activityVoApi:getActivityVo("activeTask") -- 活跃任务
	-- local bbwVo = activityVoApi:getActivityVo("bbw") -- 表白屋
	-- local wwyfVo = activityVoApi:getActivityVo("wwyf") -- 无谓远方
	--local znjyVo = activityVoApi:getActivityVo("znjy") -- 无谓远方
    if  --(xytzVo~=nil and xytzVo.acCfg and activityVoApi:isStart(xytzVo) and xytzVo.acCfg.version == 1) or
        --(wxtmVo~=nil and wxtmVo.acCfg and activityVoApi:isStart(wxtmVo) and wxtmVo.acCfg.version == 3) or
        (zzjx2Vo~=nil and zzjx2Vo.acCfg and activityVoApi:isStart(zzjx2Vo) and (zzjx2Vo.acCfg.version == 9)) or
        (pfzmVo~=nil and activityVoApi:isStart(pfzmVo) and pfzmVo.acCfg.version == 23) or
		(sznczflVo~=nil and sznczflVo.acCfg and activityVoApi:isStart(sznczflVo)) or
		--(activeTaskVo~=nil and activeTaskVo.acCfg and activityVoApi:isStart(activeTaskVo) and activeTaskVo.acCfg.version == 2) or
		-- (bbwVo~=nil and bbwVo.acCfg and (bbwVo.acCfg.showType==1 or bbwVo.acCfg.showType==nil) and activityVoApi:isStart(bbwVo)) or
		-- (wwyfVo~=nil and wwyfVo.acCfg and activityVoApi:isStart(wwyfVo))  
		(znjyVo~=nil and znjyVo.acCfg and activityVoApi:isStart(znjyVo) and (znjyVo.acCfg.version == 4))   
    then
        return true
    end
    return false
end

function mainUiQuickBtn:checkKxdlljTD()
	if base.towerDefence == 1 then
        local isEnd = kxdlljTDVoApi:isEnd()
        local bigRewardState = kxdlljTDVoApi:getBigRewardState()
        local st = kxdlljTDVoApi:getRealSt()
        if st == nil then
            return false
        elseif st == 0 or st > base.serverTime or isEnd or bigRewardState == 1 then
            return false
        else
            return true
        end
    end
    return false
end

function mainUiQuickBtn:checkSctjgift()
	local acVo=activityVoApi:getActivityVo("sctjgift")
	if activityVoApi:isStart(acVo) then
		if((acVo.gift and acVo.gift[acVo.gid].lastTime - (base.serverTime - acVo.ct)<0 and acVo.r~=1) or (acVo.gift and acVo.r==2))then -- 过期且不可领取或已领取则不显示按钮
	        acVo.show = 0
	    end
	    if acVo.show==1 then
	    	return true
	    end
	end
	return false
end

function mainUiQuickBtn:showSctjGiftDialog()
	local function closeCallback( ... )
        local fireball = CCParticleSystemQuad:create("public/fashe.plist")
        fireball:setPositionType(kCCPositionTypeFree)
        self.bgLayer:addChild(fireball,10)
        fireball:setPosition(ccp(G_VisibleSizeWidth/2,-100))
        
        local function fplay()
            fireball:removeFromParentAndCleanup(true)
            fireball = nil
        end
        local globalPos = self:getBtnPos("sctjgift")
        local move=CCMoveTo:create(0.5,ccp(globalPos.x, globalPos.y))
        local delay = CCDelayTime:create(0.8)
        local fcallFunc=CCCallFuncN:create(fplay)
        local facArr=CCArray:create()
        facArr:addObject(move)
        facArr:addObject(delay)
        facArr:addObject(fcallFunc)
        local fseq=CCSequence:create(facArr)
        fireball:runAction(fseq)
    end

    local sctjgiftDialog = acSctjgiftDialog:new()
    local acVo=activityVoApi:getActivityVo("sctjgift")
    local vd = sctjgiftDialog:init("panelBg.png", true, CCSizeMake(768, 800), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, getlocal("activity_sctjgift_title"..acVo.gift[acVo.gid].title), true, self.layerNum + 1)
    sctjgiftDialog:setCloseCallback(closeCallback)
    sceneGame:addChild(vd,3)
end

function mainUiQuickBtn:refreshSctjgiftTime()
	local acVo=activityVoApi:getActivityVo("sctjgift")
	local needTime = 0
	if acVo.gift and acVo.gift[acVo.gid] and acVo.ct then
		needTime = acVo.gift[acVo.gid].lastTime - (base.serverTime - acVo.ct)
	end
    local showTime = GetTimeStr(needTime)
	self:refreshBtnTimeLabel("sctjgift", showTime)
end

function mainUiQuickBtn:showPowerLarge()
	local award = nil
    local title = "powerSurgeTitle"
    local desc = "powerSurgeDesc"
    if G_getWeeTs(base.serverTime)~=G_getWeeTs(playerVoApi:getRegdate()) then
        award = 2
        title = "powerSurgeTitle2"
        desc = "powerSurgeDesc2"
    end
    popDialog:createPowerSurge(sceneGame,30,getlocal(title),getlocal(desc),award)-- 该方法里包含了新手引导结束后关卡按钮添加动画的代码
end

function mainUiQuickBtn:refreshPowerLargeTime()
	local needTime = G_getWeeTs(playerVoApi:getRegdate()) + 24*3600 - base.serverTime
    if needTime<=0 then
        needTime = 0
    end
    local showTime = GetTimeStr(needTime)
	self:refreshBtnTimeLabel("powerLarge", showTime)
end

function mainUiQuickBtn:refreshOnlineGiftTime()
	local needTime = playerVoApi:getLastNeedOnlineTime()
    local showTime = GetTimeStr(needTime)
	self:refreshBtnTimeLabel("onlineGift", showTime)
end

function mainUiQuickBtn:showFirstRecharge()
	local vo = activityVoApi:getActivityVo("firstRecharge")
	local globalPosTb = self:getBtnGlobalPos("firstRecharge")
	local spSmallDialog=acFirstRechargeDialog:new(self.layerNum + 1)
	local dialog=spSmallDialog:init(globalPosTb, vo)
	sceneGame:addChild(dialog, self.layerNum + 1)
end

function mainUiQuickBtn:check3kBind()
	local isOpenLv=playerVoApi:getPlayerLevel()>=playerCfg.phoneget.level
    local isOpen=base.bindphone==1
    local platFlat=G_curPlatName()=="9001001" and G_Version>=36
	if isOpen==true and isOpenLv==true and platFlat==true then
        if playerVo and tonumber(playerVo.phone)==1 then
        	return false
        else
            return true
        end
    end
    return false
end

function mainUiQuickBtn:show3kBindDialog()
	require "luascript/script/game/scene/gamedialog/kkkBindPhoneDialog"
	local td=kkkBindPhoneDialog:new()
	local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("bindIphone"),nil,3)
	sceneGame:addChild(dialog,3)
end

function mainUiQuickBtn:checkMovgaBind()
	--德国版本12以上，未领取过的绑定邮箱奖励的，显示绑定按钮
    if ((G_curPlatName()=="9005001" and G_Version>=12) or (G_curPlatName()=="9005002" and G_Version>=12 and G_Version~=26) or G_curPlatName()=="9005047") and base.bindmail and base.bindmail==1 then
        if playerVo.bmr and playerVo.bmr==1 then
        	return false
        else
            return true
        end
    end
    return false
end

function mainUiQuickBtn:showMovgaBindMail()
	local awardTb=playerCfg.emailget.backReward.reward
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMovgaBindMailDialog"
    local award = FormatItem(awardTb,nil,true)
    local sd=acMovgaBindMailDialog:new()
    sd:init(award,self)
end

function mainUiQuickBtn:checkCertification()
	if G_checkSwitchOpen("realNameSwitch") == true and base.getRNRegisterReward2 == 0 then
        if G_curPlatName() =="9001001" then
            local thetmpTb={}
            thetmpTb["action"]="getChannel"
            local thecjson=G_Json.encode(thetmpTb)
            local thechannelid = G_accessCPlusFunction(thecjson)
            if thechannelid and thechannelid~="" then
                local mainChannelID=Split(thechannelid,"_")[1]
                if mainChannelID and mainChannelID=="33" then
                	return false
                end
            end
        end
        local lvLimit = 0
        if playerCfg.rnRegister and playerCfg.rnRegister.level then
            lvLimit = tonumber(playerCfg.rnRegister.level)
        end
        if playerVoApi:getPlayerLevel() >= lvLimit then
            if (G_curPlatName()=="9002002" and G_Version>=31) or (G_curPlatName()=="9001001" and G_Version>=24) or G_curPlatName()=="0" then
            	return true
            end
        end
    end
    return false
end


function mainUiQuickBtn:showGerrecallDialog()
    local function callFun()
        local vo = activityVoApi:getActivityVo("gerrecall")
        if tonumber(vo.u)==1 then -----1流失玩家  2活跃玩家
            local function callFun(openDialog)
                self.acGerrecall2Dialog=openDialog
            end
            acGerrecall2Dialog:showDialog(self.layerNum + 1,callFun)
        elseif tonumber(vo.u)==2 then
            acGerrecallDialog:showDialog(self.layerNum + 1)
        end
    end
    
    local vo2 = activityVoApi:getActivityVo("gerrecall")
    if vo2.u==nil then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.gerrecall and acGerrecallVoApi then
                acGerrecallVoApi:updata(sData.data.gerrecall)
                callFun()
            end
        end
        socketHelper:gerrecall_refresh(realSwitchSubTab)
    else
        callFun()
    end
end

function mainUiQuickBtn:showZhffGift()
	local function getRawardCallback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            acZhffVoApi:updateData(sData.data.recallpay)
            require "luascript/script/game/scene/gamedialog/activityAndNote/acZhffDialog"
            local sd=acZhffDialog:new()
            sd:init(self)
            self.zhffDialog=sd
        end
    end
    socketHelper:active_recallpay_refresh(getRawardCallback)
end

function mainUiQuickBtn:checkZhffGift()
    --时间到了
    local acVo=activityVoApi:getActivityVo("recallpay")
    local zeroTime=G_getWeeTs(base.serverTime)
    local curHour=math.floor((base.serverTime - zeroTime)/3600)
    local curMin=math.floor(((base.serverTime - zeroTime)%3600)/60)
    --领取过了
    if acVo and acVo.np and acVo.cr and acVo.r then
        local canDraw=acVo.cr==1 and acVo.r==0
        if curHour==23 and curMin==59 and canDraw==false then
            acVo.pop=0
        end
        local isOver=(acVo.r==1 and acVo.cr==1)
        if isOver==true then
            acVo.pop=0
        end
    end
    if acVo and acVo.pop == 1 then
    	return true
    end
    return false
end

function mainUiQuickBtn:showBzdlDialog()
	local bzdlVo = activityVoApi:getActivityVo("bzdl")
    if activityVoApi:isStart(bzdlVo) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
        do return end
    end
    require "luascript/script/game/gamemodel/activity/acBzdlVoApi"
    require "luascript/script/game/gamemodel/activity/acBzdlVo"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBzdlDialog"
    acBzdlVoApi:showDialog(self.layerNum + 1)
end

function mainUiQuickBtn:showCzsxyDialog()
	local czsxyVo = activityVoApi:getActivityVo("czsxy")
    if activityVoApi:isStart(czsxyVo) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
        do return end
    end
    acCzsxyVoApi:showDialog(self.layerNum + 1)
end

function mainUiQuickBtn:showYdlbDialog()
	local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.ydlb then
            local td=ydlbSmallDialog:new()
            td:updateSdata(sData.data)
            if td:checkIsOpen() == true then
                td:init(self.layerNum + 1)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ydlb_lb3"),28)
            end
        end
    end
    socketHelper:ydlb_refresh(realSwitchSubTab)
end

function mainUiQuickBtn:refreshAiShopTime()
	local showTime = aiShopVoApi:getLastTime()
	self:refreshBtnTimeLabel("aiShop", showTime)
end

function mainUiQuickBtn:refreshYdlbTime()
	local time = ydlbVoApi:getEndTime() - base.serverTime
	time = time < 0 and 0 or time
	local showTime = GetTimeStr(time)
	self:refreshBtnTimeLabel("ydlb", showTime)
end

function mainUiQuickBtn:checkQghdShow()
	local qghdVo = activityVoApi:getActivityVo("qghd")--抢购活动
	local permitLevel = 30 
    if acQghdVoApi then
        permitLevel = acQghdVoApi:getPermitLevel()
    end
    if (qghdVo~=nil and activityVoApi:isStart(qghdVo) == true and G_isShowZeroPay("qghd")==true) and playerVoApi:getPlayerLevel() >= permitLevel then
    	return true
    end
    return false
end

function mainUiQuickBtn:checkHbyShow()
	local hbyVo = activityVoApi:getActivityVo("hby")--红包雨
	local permitLevel = 30 
    if acHbyVoApi then
        permitLevel = acHbyVoApi:getPermitLevel()
    end
    if (hbyVo~=nil and activityVoApi:isStart(hbyVo)) and playerVoApi:getPlayerLevel() >= permitLevel then
    	return true
    end
    return false
end

function mainUiQuickBtn:checkCrossDrillShow()
	return crossDrillVoApi:isOpen()
end

-- 福运满满
function mainUiQuickBtn:showFymmDialog()
	local acVo = activityVoApi:getActivityVo("fymm")
    if activityVoApi:isStart(acVo) == false then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acOver"),28)
        do return end
    end

	function initCallFunc()
		acFymmVoApi:showDialog(self.layerNum+1)
	end
	acFymmVoApi:requestInitData(initCallFunc)
end

function mainUiQuickBtn:refreshFymmGiftTime()
	local buySt, buyEt = acFymmVoApi:getBuyStAndEt()
	if buyEt > 0 then
		local endLeftTime = buyEt - base.serverTime
		local showTime = GetTimeStr(endLeftTime)
		self:refreshBtnTimeLabel("fymm", showTime)
	end
end

function mainUiQuickBtn:checkDailyHappyShowRedPoint()
	local flag = acFFAcVoApi:oneCanReward()
	if flag == true then
		return flag
	end
	flag = true
	if acGpsjVoApi:checkHasChoosed(1) == true then
		flag = false
	end
	return flag
end
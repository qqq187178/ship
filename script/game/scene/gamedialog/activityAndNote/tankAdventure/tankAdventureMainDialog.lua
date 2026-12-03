--坦克大冒险
tankAdventureMainDialog=commonDialog:new()

-- local player = G_requireLua("game/tankAdventure/players/player")


-- G_requireLua("game/gamemodel/tankAdventure/tankAdventureVoApi")

-- local backw1 = 400
-- local backw2 = 160

function tankAdventureMainDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc

    nc.last_gamestate = -1

    nc.bornenemys_addtime = 0

    nc.isHangingPlay = false --当前是否处于挂机状态

    nc.isChallengePlay = true --是否进入挑战boss关卡

    nc.isSpecialLevel = 0 --0主线关卡 1，2两个特殊副本
    nc.specialLevelIdx = 0 --特殊副本等级

    nc.attendantPlayers = {}

    nc.gameplayLayerChildNum = 3
    nc.bfLayerChildNum = 4
    nc.uiLayerChildNum = 6

    nc.commonBtnTouchNum = 5
    nc.sFubenTouchNum = 7
    nc.changePTouchNum = 11
    nc.pauseLayerTouchNum = 10

    nc.upGradeRate = 1
    -- nc.rateTb = {1,10,100,500}
    nc.rateTb = {1,10}

    nc.iState = tankAdventureVoApi:getSeasonState()

    nc.iconPosTb = {} -- 顶上几个道具图标的位置

    return nc
end

function tankAdventureMainDialog:doUserHandler()
    base.pauseSync = true

    local config = G_requireLua("game/tankAdventure/config")
    local state = config.state
    self.config = config
    self.state = state

    self.data = tankAdventureVoApi:getData(true)

    self.tankAdventure_config = tankAdventureVoApi:getCfg()

    self.checkpoint_level, self.checkpoint_wave = tankAdventureVoApi:getCheckpoint(self.isSpecialLevel)

    --设置随机数种子
    math.randomseed(string.sub(string.reverse(tostring(os.time())), 1, 7))

    self.refreshHintRp = function (event, data)
        if data.tipsTb then
            self.tipsTb = data.tipsTb
            for k, v in pairs(data.tipsTb) do
                if (v == 1) or (v == 2) or (v == 4) then
                    self.hintRp1:setVisible(true)
                elseif (v == 3) then
                    self.hintRp2:setVisible(true)
                elseif (v == 8) or (v == 9) then
                    self.hintRp3:setVisible(true)
                elseif (v == 5) or (v == 6) or (v == 7) then
                    self.hintRp4:setVisible(true)
                end
            end
        end
    end
    eventDispatcher:addEventListener("tankAdv.unlockHint", self.refreshHintRp)

    -- 跨天加监听事件
	local function overDayEventListener(event,data)
		local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                tankAdventureVoApi:updateData(sData.data)
                self:refreshOther()
            end
        end	
        socketHelper:tankAdv_refresh(socketCallback)
	end
	self.overDayEventListener = overDayEventListener
	if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end
end

function tankAdventureMainDialog:initTableView()
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end

    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    if self.titleLabel then
        self.titleLabel:setVisible(false)
    end

    spriteController:addPlist("public/tankAdventure/tankAdventure_imgs.plist")
    spriteController:addTexture("public/tankAdventure/tankAdventure_imgs.pvr.ccz")
    spriteController:addPlist("public/tankAdventure/tankAdventure_tankImg.plist")
    spriteController:addTexture("public/tankAdventure/tankAdventure_tankImg.pvr.ccz")
    spriteController:addPlist("public/tankAdventure/tankAdventure_skillAni1.plist")
    spriteController:addTexture("public/tankAdventure/tankAdventure_skillAni1.pvr.ccz")
    spriteController:addPlist("public/tankAdventure/tankAdventure_bossAni.plist")
    spriteController:addTexture("public/tankAdventure/tankAdventure_bossAni.pvr.ccz")

    G_ap("public/acLhlj/acLhljImage1")
    self:initLayer()

    -- 关闭按钮
    local function closeFunc()
        self:close()
    end

    local exit = G_addSp(self.bgLayer,ccp(0,G_SH),"ac_lhlj_return.png",{clickWait = true,callFun = closeFunc,layerNum = self.layerNum, childNum=20, touchNum=4,anchorCcp=ccp(0,1)})
end

function tankAdventureMainDialog:initLayer()
    self.uiLayer = CCLayer:create()
    self.bgLayer:addChild(self.uiLayer, self.uiLayerChildNum)

    self.moveLineEff1 = G_addOneEff(self.bgLayer, ccp(G_SW/2,G_SH-330), 10, "tankAdventure_moveEff_", {anchorCcp = ccp(0.5,0.5),delay=1/10,startIdx=1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=2,childNum=7})
    self.moveLineEff2 = G_addOneEff(self.bgLayer, ccp(G_SW/2,G_SH-360), 10, "tankAdventure_moveEff_", {anchorCcp = ccp(0.5,0.5),delay=0.2,startIdx=1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=4,childNum=7})
    
    self.checkpointLb = G_addLb(self.uiLayer, ccp(G_SW * 0.5, G_SH - 80), "---", G_getLS(35, 35), {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite, bold = true,childNum = 6})
    local checkPointLbBg = G_addSp(self.uiLayer, ccp(G_getPx(self.checkpointLb), G_getPy(self.checkpointLb)), "tankAdventure_checkpointBg.png", {anchorCcp = ccp(0.5,0.5), childNum=5})

    self.limitBg = G_addScale9Sp(self.uiLayer, ccp(G_SW, G_getPy(self.checkpointLb)-40), "tankAdventure_raidLbBg.png", CCRect(10, 10, 1, 1), CCSizeMake(319, 30), {anchorCcp = ccp(1,0.5), opacity = 255, scale = 1})
    self.levelLimitLb = G_addLb(self.limitBg, ccp(G_getW(self.limitBg)-70, G_getH(self.limitBg)/2), " ", G_getLS(18, 16), {anchorCcp = ccp(1, 0.5), fColor = G_ColorWhite, bold = false})
    local function goRaid()
        if (tankAdventureVoApi:getLevelLimit() >= self.tankAdventure_config.gjlimit) then
            G_showTipsDialog(getlocal("tankAdventure_Lb48"))
            do return end
        end
        if (playerVoApi:getGems() < self.tankAdventure_config.gjlimitcost) then
            G_showTipsDialog(getlocal("noEnoughGold"))
            do return end
        end
        if tankAdventureVoApi:getMaxLevel() == nil or tankAdventureVoApi:getMaxLevel() == 0 then
            G_showTipsDialog(getlocal("tankAdventure_LbCanNotRaid"))
            do return end
        end
        local function callBack()
            self:resumeGame()
        end
        tankAdventureVoApi:openRaidSD(1,nil,self.layerNum+1,callBack)
        self:pauseGame()
    end
    self.raidBtn = G_addSp(self.limitBg, ccp(G_getW(self.limitBg)-15,G_getH(self.limitBg)/2), "tankAdventure_raidBox.png", {anchorCcp = ccp(1,0.5), zorder = 3, scale = 1, layerNum = self.layerNum, touchNum = self.commonBtnTouchNum+1, callFun = goRaid})

    local btnX = G_SW - 63
    local btnY = G_SH - 665
    local btnRate = G_addSp(self.uiLayer, ccp(btnX, btnY), "tankAdventure_rate1.png", {anchorCcp = ccp(0.5,0.5)})

    local function changeRate()
        if self.upGradeRate < #self.rateTb then
            self.upGradeRate = self.upGradeRate + 1
        else
            self.upGradeRate = 1
        end
        local rateSp = tolua.cast(self.uiLayer:getChildByTag(10000), "CCSprite")
        if rateSp then
            G_changeSprite(rateSp, "tankAdventure_rate"..self.rateTb[self.upGradeRate]..".png")
        end
        if self.propertiesTv then
            local recordPoint = self.propertiesTv:getRecordPoint()
            self.propertiesTv:reloadData()
            self.propertiesTv:recoverToRecordPoint(recordPoint)
        end
    end
    local changeRateBtn = G_addSp(self.uiLayer, ccp(btnX, btnY), "tankAdventure_rate1.png", {anchorCcp = ccp(0.5,0.5), layerNum=self.layerNum, touchNum=self.commonBtnTouchNum+2, callFun=changeRate, childNum=2})
    G_addScale9Sp(self.uiLayer, ccp(G_SW * 0.5, btnY), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, 60), {anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum=self.commonBtnTouchNum+1 , childNum = 1})

    local rateSp = G_addSp(self.uiLayer, ccp(btnX, btnY), "tankAdventure_rate"..self.rateTb[self.upGradeRate]..".png", {anchorCcp = ccp(0.5,0.5), noTouch=true, childNum=2, tag=10000})

    G_addScale9Sp(self.bgLayer, ccp(G_SW * 0.5, G_SH-80), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp = ccp(0.5, 1), opacity = 255 , childNum = 1})

    self:initPropertiesList()

    self:startChallengeGame()

    self:refreshCheckPoint()

    self:initSkillBar()

    self:initMenu()

    self:refreshOther()

    G_addSp_noPlist(self.bgLayer, "public/tankAdventure/tankAdventure_topMask.png", ccp(G_SW/2, G_SH), {anchorCcp = ccp(0.5, 1), childNum=self.bfLayerChildNum+1})

    local function refreshListener(event,data)
		self:refreshOther()
        self:initSkillBar()
        self:refreshCheckPoint()
        self.data = tankAdventureVoApi:getData()
        self.mainPlayer:resetProperties()
        if self.propertiesTv then
            local recordPoint = self.propertiesTv:getRecordPoint()
            self.propertiesTv:reloadData()
            self.propertiesTv:recoverToRecordPoint(recordPoint)
        end
	end
	self.refreshListener=refreshListener
	eventDispatcher:addEventListener("tankAdv.refresh",refreshListener)

    --任务跳转监听
    self.taskGoToFunc = function (event, data)
        if data.taskType == "g1" then
        elseif data.taskType == "g2" then          
        elseif data.taskType == "g3" then  
        elseif data.taskType == "zl" then
        elseif data.taskType == "g9" then
            local function callBack()
            
            end
            tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
        elseif data.taskType == "g10" then
            local function callBack()
            
            end
            tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
        elseif data.taskType == "g11" then
            local function callBack()
            
            end
            tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
        end
    end
    eventDispatcher:addEventListener("tankAdventure.taskGoTo", self.taskGoToFunc)
    
    if tankAdventureVoApi:getSeasonState() ~= 1 then -- 领奖期
        self:pauseGame()
        
        local hintBg = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-300), "tankAdventure_seasonLbBg1.png", {childNum = 10,anchorCcp=ccp(0.5,0.5)})
        local hintLb = G_addWrapLb(hintBg, ccp(G_getW(hintBg)/2,G_getH(hintBg)/2),getlocal("ac_zlhk_endToReward"), G_getLS(28,18), 370,{anchorCcp = ccp(0.5,0.5), fColor = ccc3(247,169,0),lbType = "center",vAlignment=kCCVerticalTextAlignmentCenter})
    else
        -- if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 298) then
        --     otherGuideMgr:endGuideStep(298)
        -- end
    end

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, G_SH-500), 7, "tankAdventure_info_", {childNum=9, anchorCcp=ccp(0.5,0.5)})

    -- 排行榜
    local function openRankDialog()
        local function callBack()
            self:refreshOther()
        end
        tankAdventureVoApi:showRankSD(self.layerNum+1,callBack)
    end
    local iconX = G_SW-50
    local redOffsetX, redOffsetY = 0, -20
    local fSize = G_getLS(18, 16)
    local lbW = 100
    local rankIcon = G_addSp(self.bgLayer, ccp(iconX, G_SH-225), "tankAdventure_sysxBtn.png", {anchorCcp = ccp(0.5,0), childNum=11, callFun = openRankDialog, layerNum = self.layerNum, touchNum = self.pauseLayerTouchNum+1, scale=btnScale})
    G_addWrapLb(self.bgLayer, ccp(iconX,  G_getPy(rankIcon)-8), getlocal("mainRank"), fSize, lbW,{anchorCcp = ccp(0.5,0.5), childNum = 9, hAlignment = kCCTextAlignmentCenter})
    if tankAdventureVoApi:checkHasRankReward() == true then -- 排行奖励
        G_addScale9Sp(rankIcon, ccp(G_getW(rankIcon)+redOffsetX, G_getH(rankIcon)+redOffsetY), "newNumBg.png", CCRect(17, 17, 1, 1), CCSizeMake(36, 36), {scaleX = 0.5, scaleY = 0.5, tag = 2211, anchorCcp=ccp(0.5, 0.5)} )
    end
end

function tankAdventureMainDialog:pauseGame()
    if tankAdventureVoApi:getGameState() == self.state.BATTLEFIELD_PAUSE then
        do
            return
        end
    end
    self.pauseSaveState = tankAdventureVoApi:getGameState()
    tankAdventureVoApi:setGameState(self.state.BATTLEFIELD_PAUSE)
    if self.pauseBg and tolua.cast(self.pauseBg, "CCSprite") then
    else
        self.pauseBg = G_addScale9Sp(self.uiLayer, ccp(0,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH - 80), {childNum = 999, anchorCcp = ccp(0,0), opacity = 255 * 0.7, layerNum = self.layerNum, touchNum = self.pauseLayerTouchNum, callFun = function ()end})
    end
end

function tankAdventureMainDialog:resumeGame()
    tankAdventureVoApi:setGameState(self.pauseSaveState)
    if self.pauseBg and tolua.cast(self.pauseBg, "CCSprite") then
        self.pauseBg:removeFromParentAndCleanup(true)
        self.pauseBg = nil
    end
end

function tankAdventureMainDialog:showCheckPointAni()
    if self ~= nil and self.lbEffNode ~= nil then
		self.lbEffNode:removeFromParentAndCleanup(true)
		self.lbEffNode = nil
	end

	self.lbEffNode = CCNode:create()
	self.lbEffNode:setPosition(0,0)
	self.uiLayer:addChild(self.lbEffNode,5)

    if self.checkpointLb and tolua.cast(self.checkpointLb,"CCLabelTTF") then
        local moveParam = 2000
        local tempLb = G_addLb(self.lbEffNode,ccp(G_SW * 0.5 + moveParam, G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 100), self.checkpointLb:getString(), G_getLS(32, 25), {bold = true,anchorCcp = Anchor.MiddleCenter, fColor = G_ColorWhite,childNum = 99})

        local ccmoveBy1 = CCMoveBy:create(0.4,ccp(-(moveParam - 30),0))
        local ccmoveBy2 = CCMoveBy:create(0.6,ccp(-60,0))
        local ccmoveBy3 = CCMoveBy:create(0.4,ccp(-(moveParam - 30),0))
        local acArr1 = CCArray:create()
        acArr1:addObject(ccmoveBy1)
        acArr1:addObject(ccmoveBy2)
        acArr1:addObject(ccmoveBy3)
        local seq1 = CCSequence:create(acArr1)
        tempLb:runAction(seq1)
    end
end

function tankAdventureMainDialog:addFlyEff(rInfo, beginPos, flyEndPos, timeDelay)
    if rInfo and beginPos and flyEndPos  then
        local iconSp = G_addSp(self.uiLayer, beginPos, rInfo.pic, {anchorCcp = ccp(0.5,0.5), zorder = 2, scale = 0.8})
        iconSp:setVisible(false)

        local function showIcon()
            iconSp:setVisible(true)
        end

        local function removeIcon()
            if iconSp then
                iconSp:removeFromParentAndCleanup(true)
            end
        end
        iconSp:runAction(G_getActionSequence({CCDelayTime:create(timeDelay or 0), CCCallFunc:create(showIcon), G_getActionSpawn({CCMoveTo:create(0.5, flyEndPos), CCScaleTo:create(0.5, 0.35)}), CCCallFunc:create(removeIcon)}))
    end
end

function tankAdventureMainDialog:refreshOther(needAni) --货币数量 主线任务 战力
    if self:checkCanRefresh() == true then
    else
        do
            return
        end
    end
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.uiLayer:addChild(self.thisNode,5)
    self.sFubenCdLb = nil

    local itemNumBg = G_addScale9Sp(self.thisNode, ccp(G_SW/2,G_SH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 40), {anchorCcp = ccp(0.5,1), opacity = 0})
    local itemTb = {g={{r1=1,index=1},{p3=1,index=2},{p4=1,index=3}},u={{gems=1,index=4}}}
    local startPosX = G_SW - 100
    for k, v in pairs(FormatItem(itemTb,true,true)) do
        local iconPos = ccp(startPosX, G_getPy(itemNumBg) - G_getH(itemNumBg)/2)
        local itemIcon = G_addItem(self.thisNode, self.layerNum, iconPos, 35, v, {childNum = 3,isNoBg=true,anchorCcp=ccp(0.5,0.5),touchNum=self.commonBtnTouchNum})
        G_addLb(self.thisNode, ccp(startPosX + 35, G_getPy(itemIcon)), FormatNumber(tankAdventureVoApi:getItemNum(v.key)), 20, {anchorCcp = ccp(0,0.5), fColor = G_ColorWhite})
        self.iconPosTb[v.type.."_"..v.key] = iconPos
        startPosX = startPosX - 130
    end
    -- if (tankAdventureVoApi:getItemNum("r1") >= tankAdventureVoApi:getPropertyCost("atk",1,1)) and (otherGuideMgr and otherGuideMgr.isGuiding == false) then
    --     if otherGuideMgr:checkGuide(300) == false then
    --         if self.propertiesTv then
    --             self.propertiesTv:recoverToRecordPoint(ccp(0,G_SH-1596))
    --         end
    --         otherGuideMgr:showGuide(300)
    --     end
    -- end

    -- 战力
    local fcBg = G_addSp(self.thisNode, ccp(G_SW/2,G_SH-660), "tankAdventure_fcBg.png", {anchorCcp = ccp(0.5,0.5), zorder = 2, scale = 1})
    local lbFight = G_addLb(fcBg, ccp(G_getW(fcBg) * 0.5 + 10, G_getH(fcBg) * 0.5), FormatNumber(tankAdventureVoApi:getFC()), 20, {anchorCcp = Anchor.MiddleCenter})
    G_addSp(fcBg, ccp(G_getPx(lbFight)-G_getW(lbFight)/2-3, G_getPy(lbFight)), "ac_lhlj_zl.png", {anchorCcp = ccp(1,0.5), zorder = 2, scale = 1})

    if self.isHangingPlay == true then --挂机模式显示切换到闯关模式的按钮
        local pkBtn = G_addSp(self.thisNode, ccp(G_SW * 0.5, G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 30), "tankAdventure_cBtn.png", {anchorCcp = ccp(0.5,0.5), callFun = function ()

            self:changeMode()
    
        end, layerNum = self.layerNum, touchNum = self.commonBtnTouchNum})
        pkBtn:setOpacity(0)
        local hangingMark = G_addSp(self.thisNode, ccp(G_getPx(self.checkpointLb) + G_getW(self.checkpointLb)/2 + 25, G_getPy(self.checkpointLb)), "tankAdventure_hangingMark.png", {anchorCcp = ccp(0.5,0.5)})
        hangingMark:runAction(CCRepeatForever:create(CCRotateBy:create(3, -360)))
        if needAni == true then
            local btnEff = G_addOneEff(self.thisNode, ccp(G_SW * 0.5, G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 150), 9, "tankAdventure_cBtnAni_", {startIdx=0,isblend=false,scale=0,anchorCcp=ccp(0.5,0.5),delay=0.1})
            
            local scaleTo1 = CCScaleTo:create(0.2, 1.6);
            local scaleTo2 = CCScaleTo:create(0.1, 1.5);
            
            local acArr = CCArray:create()
            acArr:addObject(scaleTo1)
            acArr:addObject(scaleTo2)
            acArr:addObject(CCSpawn:createWithTwoActions(CCMoveTo:create(0.5, ccp(G_SW * 0.5, G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 31)), CCScaleTo:create(0.5, 1)))

            local seq = CCSequence:create(acArr)
            btnEff:runAction(seq)
        else
            local btnEff = G_addOneEff(self.thisNode, ccp(G_SW * 0.5, G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 31), 9, "tankAdventure_cBtnAni_", {startIdx=0,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1})
        end
    else --闯关模式显示当前波次进度条 主线显示进度条，特殊副本用文字显示进度 
        if self.isSpecialLevel ~= 0 then
            local sdBg = G_addScale9Sp(self.thisNode, ccp(G_SW/2, 70), "tankAdventure_sFuben_dBg.png", CCRect(320, 375, 1, 1), CCSizeMake(640, 430), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = (self.sFubenTouchNum-1), opacity = 255,callFun = function()end})

            G_addSp(sdBg, ccp(10, G_getH(sdBg)-25), "tankAdventure_sFuben_tBg.png", {anchorCcp = ccp(0,0.5)})
            G_addLb(sdBg, ccp(20,G_getH(sdBg)-25), getlocal("tankAdventure_sFuben_lb3",{self.tankAdventure_config.fubenkey}), 20, {anchorCcp = ccp(0,0.5), fColor = G_ColorWhite, bold = false})

            local cdLb = G_addLb(sdBg, ccp(G_getW(sdBg) - 10,G_getH(sdBg)-25), getlocal("muchHours",{math.floor((G_getWeeTs(base.serverTime + 86400) - base.serverTime) / 3600)}), 18, {anchorCcp = ccp(1,0.5), fColor = ccc3(252,203,72), bold = false})
            G_addSp(sdBg, ccp(G_getW(sdBg) - 15 - G_getW(cdLb),G_getH(sdBg)-25), "tankAdventure_skillSD_clock.png", {anchorCcp = ccp(1,0.5)})

            if self:getCurLevelCfg().waves > 1 then
                local textBg = G_addSp(self.thisNode, ccp(G_SW * 0.5, G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 25), "tankAdventure_sFuben_waveBg.png", {anchorCcp=ccp(0.5,0.5),scale=1})
                G_addLb(textBg, ccp(60,G_getH(textBg)/2), getlocal("curProgressStr",{self.checkpoint_wave,self:getCurLevelCfg().waves}), 20, {anchorCcp = ccp(0,0.5), fColor = G_ColorWhite, bold = false})
            end

            local function quitFuben()
                self:gameover()
            end
            G_addBtn(sdBg, self.layerNum, ccp(G_getW(sdBg)/2,85+40), getlocal("tankAdventure_sFuben_lb1"), "tankAdventure_btnM1.png", "tankAdventure_btnM1.png", quitFuben, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=self.sFubenTouchNum})

            local challengeLb = G_addLb(sdBg, ccp(G_getW(sdBg)/2,160+40), getlocal("tankAdventure_sFuben_lb2"), G_getLS(24, 18), {anchorCcp = ccp(0.5,0.5), fColor = ccc3(254,251,219)})
            local challengeMark = G_addSp(sdBg, ccp(G_getPx(challengeLb) + G_getW(challengeLb)/2 + 25, G_getPy(challengeLb)), "tankAdventure_sFuben_cMark.png", {anchorCcp = ccp(0.5,0.5)})
            challengeMark:runAction(CCRepeatForever:create(CCRotateBy:create(3, -360)))

            G_addWrapLb(sdBg, ccp(G_getW(sdBg)/2,210+40), getlocal("tankAdventure_sFuben"..self.isSpecialLevel.."_desc"), G_getLS(20, 18), 600, {anchorCcp = ccp(0.5,0), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentBottom, fColor = ccc3(145,145,145)})

            self.sFubenCdLb = G_addLb(sdBg, ccp(G_getW(sdBg)/2+15,280+40), "", 18, {anchorCcp = ccp(0.5,0.5), fColor = ccc3(252,203,72), bold = false})
            G_addSp(self.sFubenCdLb, ccp(-5,11), "tankAdventure_skillSD_clock.png", {anchorCcp = ccp(1,0.5)})
        else
            local proTb = {6,30.5,55.5,79.5,100}
            local barY = G_getPy(self.checkpointLb) - G_getH(self.checkpointLb) * 0.5 - 95
            local honorProgressTimer = AddProgramTimer(self.thisNode, ccp(G_SW * 0.5 - 15, barY), 24, nil,nil, nil, "tankAdventure_levelPro.png")
            honorProgressTimer:setAnchorPoint(Anchor.MiddleCenter)
            honorProgressTimer:setPercentage(proTb[self.checkpoint_wave])
            G_addSp(self.thisNode, ccp(G_SW * 0.5, barY), "tankAdventure_levelProBg.png", {anchorCcp = ccp(0.5,0.5)})
            local arrowPosXTb = {G_SW/2-140,G_SW/2-73,G_SW/2-7,G_SW/2+59,G_SW/2+135}
            local arrowSp = G_addSp(self.thisNode, ccp(arrowPosXTb[self.checkpoint_wave], barY - 45), "tankAdventure_levelMark.png", {anchorCcp = ccp(0.5,0.5)})

            local moveTime = 0.5
            local ccMoveBy1 = CCMoveBy:create(moveTime, ccp(0,20))
            local ccMoveBy2 = CCMoveBy:create(moveTime, ccp(0,-20))
            local delay = CCDelayTime:create(0.15)
            local acArr = CCArray:create()
            acArr:addObject(ccMoveBy1)
            acArr:addObject(delay)
            acArr:addObject(ccMoveBy2)
            local moveSeq = CCSequence:create(acArr)
            arrowSp:runAction(CCRepeatForever:create(moveSeq))
        end
    end

    --主线任务
    local function getLevelStr(idx)
        local checkpointStr = self.tankAdventure_config.fuben0[idx].level
        local arr = Split(checkpointStr, ",")
        checkpointStr = string.format("%s%s-%s", getlocal("tankAdventure_levelLb"..arr[1]), arr[2], arr[3])
        return checkpointStr
    end
    local taskIdx,taskPro = tankAdventureVoApi:getTaskData(2)
    -- taskIdx = math.min(taskIdx,#self.tankAdventure_config.maintask)
    local taskCfg = self.tankAdventure_config.maintask[taskIdx]
    if taskCfg then
        local taskParam1 = (taskCfg.type == "g1") and (getLevelStr(taskCfg.p1)) or taskPro
        local taskParam2 = taskCfg.p1
        local taskParam3 = (taskCfg.type == "g8") and (getlocal("tankAdventure_property_"..taskCfg.p2)) or taskCfg.p2
        local needNum = taskCfg.p1
        local curNum = (taskCfg.type == "g1") and (tankAdventureVoApi:getMaxLevel()) or taskPro
        local mainTaskBg
        local function getReward()
            if needNum > curNum then
                if taskCfg.type == "g5" or taskCfg.type == "g6" then
                    tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1)
                end
                do return end
            end
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    tankAdventureVoApi:updateData(sData.data)
                    if sData.data.reward then
                        FormatItem2(sData.data.reward,false,true,false)

                        -- 飞道具
                        local beginPos = ccp(40, G_getPy(mainTaskBg))
                        local itemTb = FormatItem(sData.data.reward)
                        local timeDelay = 0
                        for k, v in pairs(itemTb) do
                            local flyEndPos = self.iconPosTb[v.type.."_"..v.key]
                            self:addFlyEff(v, beginPos, flyEndPos, timeDelay)
                            timeDelay = timeDelay + 0.1
                        end
                    end
                    self:refreshOther()
                end
            end	
            socketHelper:tankAdv_getTaskReward(2,taskIdx,socketCallback)
        end
        local bgPic
        if needNum > curNum then
            bgPic = "tankAdventure_mainTaskBgN1.png"
        else
            bgPic = "tankAdventure_mainTaskBgN2.png"
        end
        mainTaskBg = G_addSp(self.thisNode, ccp(0, G_SH-500), bgPic, {anchorCcp = ccp(0,0.5), childNum = 9, layerNum = self.layerNum, touchNum = self.commonBtnTouchNum, opacity = 255,callFun = getReward})
        mainTaskBg:setFlipX(true)
        -- 任务奖励
        local rInfo = FormatItem(taskCfg.re)[1]
        G_addItem(mainTaskBg, self.layerNum, ccp(20, G_getH(mainTaskBg)/2), 40, rInfo, {childNum = 3,isNoBg=true,anchorCcp=ccp(0,0.5),touchNum=self.commonBtnTouchNum})
        -- 任务描述
        G_addWrapLb(mainTaskBg, ccp(70,G_getH(mainTaskBg)/2), G_getTaskName(taskCfg.type, {taskParam1,taskParam2,taskParam3}, addStr, isSimple), G_getLS(18, 16), 500, {anchorCcp = ccp(0, 0.5), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})
        -- G_addLb(mainTaskBg, ccp(G_getW(mainTaskBg)/2,25), rInfo.num, 18, {anchorCcp = ccp(0,0.5), childNum = 9})
        if needNum > curNum then
        else
            G_addOneEff(mainTaskBg, ccp(0, G_getH(mainTaskBg)/2), 9, "tankAdventure_mainTaskEff_", {delay=0.1,startIdx=0,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1,anchorCcp=ccp(0, 0.5)})
        end
    end
    local redOffsetX, redOffsetY = 0, -20
    local btnScale = 0.8
    local iconX = G_SW-50
    local fSize = G_getLS(18, 16)
    local lbW = 100
    -- 每日任务 赛季任务界面
    local function openTaskDialog()
        local function callBack()
            self:refreshOther()
        end
        tankAdventureVoApi:openTaskDialog(self.layerNum, callBack)
        -- if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 301) then
        --     otherGuideMgr:toNextStep()
        -- end
    end
    local taskEIcon = G_addSp(self.thisNode, ccp(iconX, G_SH-385), "tankAdventure_taskBtn.png", {anchorCcp = ccp(0.5,0), callFun = openTaskDialog, layerNum = self.layerNum, touchNum = self.commonBtnTouchNum, scale=btnScale})
    G_addWrapLb(self.thisNode, ccp(iconX, G_getPy(taskEIcon)-8), getlocal("task"), fSize, lbW,{anchorCcp = ccp(0.5,0.5), childNum = 9, hAlignment = kCCTextAlignmentCenter})
    if tankAdventureVoApi:taskCanReward() == true then
        G_addScale9Sp(taskEIcon, ccp(G_getW(taskEIcon)+redOffsetX, G_getH(taskEIcon)+redOffsetY), "newNumBg.png", CCRect(17, 17, 1, 1), CCSizeMake(36, 36), {scaleX = 0.5, scaleY = 0.5, tag = 2211, anchorCcp=ccp(0.5, 0.5)} )
    end

    -- 离线奖励
    if tankAdventureVoApi:isShowOffReward() == true then
        local function showOffRSD()
            local rewardTb = {{},{}}
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    tankAdventureVoApi:updateData(sData.data)
                    if sData.data.reward then
                        rewardTb[1] = sData.data.reward
                    end
                    if sData.data.re then
                        rewardTb[2] = sData.data.re
                    end
                    tankAdventureVoApi:showOffRSD(rewardTb,self.layerNum+1)
                    self:refreshOther()
                end
            end	
            socketHelper:tankAdv_getOffReward(socketCallback)
        end
        
        G_addSp(self.thisNode, ccp(60, G_SH-180), "tankAdventure_offReward.png", {anchorCcp = ccp(0.5,0), callFun = showOffRSD, layerNum = self.layerNum, touchNum = self.commonBtnTouchNum})
    end

    -- 战令
    local function openZLDialog()
        local function callBack()
            self:refreshOther()
        end
        tankAdventureVoApi:showZLSD(self.layerNum+1,callBack)
    end
    local zlIcon = G_addSp(self.thisNode, ccp(iconX, G_SH-305), "tankAdventure_SPBtn.png", {anchorCcp = ccp(0.5,0), callFun = openZLDialog, layerNum = self.layerNum, touchNum = self.commonBtnTouchNum, scale=btnScale})
    G_addWrapLb(self.thisNode, ccp(iconX, G_getPy(zlIcon)-8), getlocal("crazytank_giftlist_cz"), fSize, lbW,{anchorCcp = ccp(0.5,0.5), childNum = 9, hAlignment = kCCTextAlignmentCenter})
    if tankAdventureVoApi:checkHasZlReward() == true then -- 战令奖励
        G_addScale9Sp(zlIcon, ccp(G_getW(zlIcon)+redOffsetX, G_getH(zlIcon)+redOffsetY), "newNumBg.png", CCRect(17, 17, 1, 1), CCSizeMake(36, 36), {scaleX = 0.5, scaleY = 0.5, tag = 2211, anchorCcp=ccp(0.5, 0.5)} )
    end
end

function tankAdventureMainDialog:startGame()
    self:endGame()

    self.checkpoint_level, self.checkpoint_wave = tankAdventureVoApi:getCheckpoint(self.isSpecialLevel)
    self.gameplayLayer = CCLayer:create()
    self.gameplayLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.gameplayLayer,self.gameplayLayerChildNum)

    self.background1 = G_addSp_noPlist(self.gameplayLayer, "public/tankAdventure/background.png", ccp(0, G_SH - 80), {anchorCcp = ccp(0, 1)})
    self.background2 = G_addSp_noPlist(self.gameplayLayer, "public/tankAdventure/background.png", ccp(G_SW, G_SH - 80), {anchorCcp = ccp(0, 1)})
    self.battlefieldground1 = G_addSp_noPlist(self.gameplayLayer, "public/tankAdventure/middleground.png", ccp(0, G_SH), {anchorCcp = ccp(0, 1)})
    self.battlefieldground2 = G_addSp_noPlist(self.gameplayLayer, "public/tankAdventure/middleground.png", ccp(G_SW, G_SH), {anchorCcp = ccp(0, 1)})
    self.foreground = G_addSp_noPlist(self.gameplayLayer, "public/tankAdventure/foreground.png", ccp(0, G_SH - 535), {anchorCcp = ccp(0, 1)})

    self.bflayer = CCLayer:create()
    self.bflayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.bflayer, self.bfLayerChildNum)

    tankAdventureVoApi:setGameState(self.state.BATTLEFIELD_SEARCHING_ENEMYS)

    local MainPlayer = G_requireLua("game/tankAdventure/players/MainPlayer")
    self.mainPlayer = MainPlayer:create(1, self.bflayer)
    self.mainPlayer:initProperties()

    if self.isAutoMode ~= nil then
        self.mainPlayer:changeAutoState(self.isAutoMode)
    end
    self:resetPet()
    tankAdventureVoApi:setMainPlayer(self.mainPlayer)
    self.isAutoMode = self.mainPlayer:getAutoState() --是否自动使用技能
end

function tankAdventureMainDialog:resetPet()
    if self.attendantPlayers and next(self.attendantPlayers) then
        for pk, attendant in pairs(self.attendantPlayers) do
            if attendant and attendant.destroy and type(attendant.destroy) == "function" then
                attendant:destroy()
            end
        end
    end
    self.attendantPlayers = {}
    local AttendantPlayer = G_requireLua("game/tankAdventure/players/AttendantPlayer")

    for k, v in pairs(tankAdventureVoApi:getPetTb()) do
        local player = AttendantPlayer:create(k, v, self.mainPlayer,self.bflayer)
        player:initProperties()
        table.insert(self.attendantPlayers, player)
    end
end

function tankAdventureMainDialog:endGame()
    self.last_gamestate = self.state.BATTLEFIELD_SEARCHING_ENEMYS
    self.bornenemys_addtime = 0
    --------- 关闭面板时如果有剩余杀敌数，上传后端并清零
    local function socketCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            tankAdventureVoApi:updateData(sData.data)
            tankAdventureVoApi:clearEnemyCount()
            self:refreshOther()
        end
    end	
    if tankAdventureVoApi:getEnemyCount() > 0 then
        socketHelper:tankAdv_waveFinished(0,1,tankAdventureVoApi:getEnemyCount(),0,0,1,socketCallback)
    end
    ---------

    if self.mainPlayer then
        self.mainPlayer:destroy()
        self.mainPlayer = nil
    end

    if self.attendantPlayers and next(self.attendantPlayers) then
        for pk, attendant in pairs(self.attendantPlayers) do
            if attendant and attendant.destroy and type(attendant.destroy) == "function" then
                attendant:destroy()
            end
        end
        self.attendantPlayers = {}
    end

    local enemys = tankAdventureVoApi:getEnemies()
    if enemys and next(enemys) then
        for ek, eo in pairs(enemys) do
            if eo and eo.destroy and type(eo.destroy) == "function" then
                eo:destroy()
            end
        end
    end

    local bullets = tankAdventureVoApi:getBullets()
    if bullets and next(bullets) then
        for bk, bo in pairs(bullets) do
            if bo and bo.destroy and type(bo.destroy) == "function" then
                bo:destroy()
            end
        end
    end

    tankAdventureVoApi:setEnemies({})
    tankAdventureVoApi:setBullets({})

    if self.gameplayLayer then
        self.gameplayLayer:stopAllActions()
        self.gameplayLayer:removeFromParentAndCleanup(true)
        self.gameplayLayer = nil
    end
    if self.bflayer then
        self.bflayer:stopAllActions()
        self.bflayer:removeFromParentAndCleanup(true)
        self.bflayer = nil
    end

end

function tankAdventureMainDialog:startChallengeGame(isWarp)
    self.isHangingPlay = false
    self.isChallengePlay = true
    tankAdventureVoApi:initCheckPointLevel()
    self.checkpoint_level, self.checkpoint_wave = tankAdventureVoApi:getCheckpoint(self.isSpecialLevel)
    if isWarp == true then
        tankAdventureVoApi:setCheckPointwave(self:getCurLevelCfg().waves+1)
    end
    self:startGame()
    self:refreshCheckPoint()

    self:refreshOther()
end

function tankAdventureMainDialog:changeMode()
    if self.isSpecialLevel ~= 0 then
        do
            return
        end
    end
    if self.isHangingPlay == false then
        self:startHangingGame()
    else
        self:startChallengeGame(true)
    end
end

function tankAdventureMainDialog:startHangingGame()
    self.isHangingPlay = true
    self.isChallengePlay = false
    self:startGame()
    self:refreshCheckPoint()
    self:refreshOther()
end

function tankAdventureMainDialog:gameover()
    self.resetCD = 0
    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("fight_defeated"), 30)
    if self.isSpecialLevel ~= 0 then
        self.isSpecialLevel = 0
        if self.lastFubenState ~= nil then
            if self.lastFubenState == true then
                self.isHangingPlay = false
                self.isChallengePlay = true
            elseif self.lastFubenState == false then
                self.isHangingPlay = true
                self.isChallengePlay = false
            end
        end
        if self.isHangingPlay == false then
            self:startChallengeGame()
        else
            self:startHangingGame()
        end
    else
        --如果挂机状态下失败了，那就降低难度
        if self.isHangingPlay then
            tankAdventureVoApi:reduceCheckpointDifficult()
            self.checkpoint_level, self.checkpoint_wave = tankAdventureVoApi:getCheckpoint(self.isSpecialLevel)
            self:refreshCheckPoint()
        end
        self:startHangingGame()
    end
end

function tankAdventureMainDialog:bornEnemys()
    local screen_leftpos = self:convertTobflayerPos(0, 0)
    local checkpoint = self:getCurLevelCfg()
    local poolid, monsterid, atkratio, hpratio
    local enemy = G_requireLua("game/tankAdventure/enemies/enemy")

    --生成boss波
    if self.isChallengePlay and tankAdventureVoApi:isBossWave() and self.isSpecialLevel == 0 then
        self:showBossAni()
        monsterid, atkratio, hpratio = checkpoint.boss[1], checkpoint.boss[2], checkpoint.boss[3]
        local monster = self.tankAdventure_config.monsters[monsterid]
        local eo = enemy:create(self.bflayer, ccp(G_SW + 160, G_SH - 375), 1, monsterid)
        eo:setProperties({move = monster.move, range = monster.range, atk = math.floor(monster.atk * atkratio), hp = math.floor(monster.hp * hpratio), as = 1})
        tankAdventureVoApi:addEnemy(eo)
    else
        local tankPosYTb = {G_SH-375+80,G_SH-375,G_SH-375-80,G_SH-375+40,G_SH-375-40}
        local childNumTb = {5,7,9,6,8}
        for k = 1, checkpoint.refreshNum do
            local poolMax = #checkpoint.monsterspool
            poolid = math.random(1, poolMax)
            monsterid, atkratio, hpratio = checkpoint.monsterspool[poolid][1], checkpoint.monsterspool[poolid][2], checkpoint.monsterspool[poolid][3]
            local monster = self.tankAdventure_config.monsters[monsterid]
            local tankPosY = tankPosYTb[k] + math.random(-10,10)
            if checkpoint.refreshNum == 1 then
                tankPosY = G_SH - 375
            end
            local eo = enemy:create(self.bflayer, ccp(G_SW + math.random(30, 160), tankPosY), k, monsterid,childNumTb[k])
            eo:setProperties({move = monster.move, range = monster.range, atk = math.floor(monster.atk * atkratio), hp = math.floor(monster.hp * hpratio), as = 1})
            tankAdventureVoApi:addEnemy(eo)
        end    
    end
end

function tankAdventureMainDialog:convertTobflayerPos(x, y)
    return self.bflayer:convertToNodeSpace(ccp(x, y))
end

function tankAdventureMainDialog:fastTick(dt)
    local game_state = tankAdventureVoApi:getGameState()
    if game_state == -1 or game_state == self.state.BATTLEFIELD_PAUSE then
        do return end
    end

    if self.moveLineEff1 and self.moveLineEff2 then
		if game_state == self.state.BATTLEFIELD_SEARCHING_ENEMYS then
			self.moveLineEff1:setVisible(true)
			self.moveLineEff2:setVisible(true)
		else
			self.moveLineEff1:setVisible(false)
			self.moveLineEff2:setVisible(false)
		end
	end 
    if self.mainPlayer == nil then
        do
            return
        end
    end
    self.mainPlayer:update(dt)

    if self.attendantPlayers and next(self.attendantPlayers) then
        for pk, attendant in pairs(self.attendantPlayers) do
            if attendant and attendant.update and type(attendant.update) == "function" then
                attendant:update(dt)
            end
        end
    end
    
    if self.last_gamestate ~= self.state.BATTLEFIELD_SEARCHING_ENEMYS and game_state == self.state.BATTLEFIELD_SEARCHING_ENEMYS then
        self.bornenemys_addtime = 0
        local function toNextLevel()
            self.resetCD = 0
            --进入下一关
            if self.isChallengePlay then
                if tankAdventureVoApi:checkGotoNextCheckpointLevel(self.isSpecialLevel,self.specialLevelIdx) then
                    tankAdventureVoApi:nextCheckpointLevel(self.isSpecialLevel)
                    if self.isSpecialLevel ~= 0 then
                        self.isSpecialLevel = 0
                        if self.lastFubenState ~= nil then
                            if self.lastFubenState == true then
                                self.isHangingPlay = false
                                self.isChallengePlay = true
                            elseif self.lastFubenState == false then
                                self.isHangingPlay = true
                                self.isChallengePlay = false
                            end
                        end
                    end
                else
                    tankAdventureVoApi:nextCheckpointWave(self.isSpecialLevel)
                end    
                if tankAdventureVoApi:isBossWave() == true then
                    tankAdventureVoApi:recoverMainPlayer()
                end
            end
            self.checkpoint_level, self.checkpoint_wave = tankAdventureVoApi:getCheckpoint(self.isSpecialLevel)
            self:refreshCheckPoint()
            tankAdventureVoApi:clearEnemyCount()
            self:refreshOther()
        end
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                tankAdventureVoApi:updateData(sData.data)
                self:initSkillBar()
                toNextLevel()
                if self.propertiesTv then
                    local recordPoint = self.propertiesTv:getRecordPoint()
                    self.propertiesTv:reloadData()
                    self.propertiesTv:recoverToRecordPoint(recordPoint)
                end
                if sData.data.reward then
                    FormatItem2(sData.data.reward,false,true,false)
                end
            end
        end	
        if tankAdventureVoApi:getEnemyCount() > 0 then
            local level = self.checkpoint_level
            local isWin = 1
            if self.isSpecialLevel ~= 0 then
                level = self.specialLevelIdx
                if self.checkpoint_wave ~= self:getCurLevelCfg().waves then
                    isWin = 0
                else
                    self.sCD = -1
                end
            end
            socketHelper:tankAdv_waveFinished(self.isSpecialLevel,level,tankAdventureVoApi:getEnemyCount(),isWin,0,self.checkpoint_wave,socketCallback)
        else
            toNextLevel()
        end
    elseif game_state == self.state.BATTLEFIELD_SEARCHING_ENEMYS then
        if self.bornenemys_addtime >= -1 then
            self.bornenemys_addtime = self.bornenemys_addtime + dt
            if self.bornenemys_addtime >= self:getCurLevelCfg().refreshTime then --怪物刷一波
                self:bornEnemys()
                self.bornenemys_addtime = 0
            end
        end
    elseif self.last_gamestate ~= self.state.BATTLE_FAILED and game_state == self.state.BATTLE_FAILED then
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local needShowAni = false
                if self.isChallengePlay == true then
                    needShowAni = true
                end
                -- self.isSpecialLevel = 0
                tankAdventureVoApi:updateData(sData.data)
                self:gameover()
                tankAdventureVoApi:clearEnemyCount()
                self:refreshOther(needShowAni)
            end
        end	
        socketHelper:tankAdv_waveFinished(0,self.checkpoint_level,tankAdventureVoApi:getEnemyCount(),0,0,self.checkpoint_wave,socketCallback)
    end

    --敌人
    local enemies = tankAdventureVoApi:getEnemies()
    if enemies and next(enemies) then
        for ek, eobj in pairs(enemies) do
            if eobj and eobj.update and type(eobj.update) == "function" then
                eobj:update(dt)
            end
        end
    end

    --子弹
    local bullets = tankAdventureVoApi:getBullets()
    if bullets and next(bullets) then
        for bk, bobj in pairs(bullets) do
            if bobj and bobj.update and type(bobj.update) == "function" then
                bobj:update(dt)
            end
        end
    end

    if game_state == self.state.BATTLEFIELD_SEARCHING_ENEMYS or game_state == self.state.BATTLEFIELD_CAMERA_RESTTING then
        local background_speed = (game_state == self.state.BATTLEFIELD_CAMERA_RESTTING) and self.config.battlefield_recoverspeed or 0.5 * self.config.battlefield_movespeed
        local battlefield_speed = (game_state == self.state.BATTLEFIELD_CAMERA_RESTTING) and self.config.battlefield_recoverspeed or self.config.battlefield_movespeed
        local bx1 = G_getPx(self.background1) - background_speed * dt
        local bx2 = G_getPx(self.background2) - background_speed * dt
        if bx1 < -G_getW(self.background1) then
            bx1 = bx2 + G_getW(self.background1)
        end
        if bx2 < -G_getW(self.background2) then
            bx2 = bx1 + G_getW(self.background2)
        end
        G_setPx(self.background1, bx1)
        G_setPx(self.background2, bx2)

        local mx1 = G_getPx(self.battlefieldground1) - battlefield_speed * dt
        local mx2 = G_getPx(self.battlefieldground2) - battlefield_speed * dt
        if mx1 < -G_getW(self.battlefieldground1) then
            mx1 = mx2 + G_getW(self.battlefieldground1)
        end
        if mx2 < -G_getW(self.battlefieldground2) then
            mx2 = mx1 + G_getW(self.battlefieldground2)
        end
        G_setPx(self.battlefieldground1, mx1)
        G_setPx(self.battlefieldground2, mx2)
    end

    self.last_gamestate = game_state

    for k, v in pairs(self.skillCDTb) do
        v:setPercentage(tankAdventureVoApi:getCdPercentage(k))
    end

    if self.sCD and self.sCD > 0 then
        self.sCD = self.sCD - dt
        if self.sCD <= 0 then
            self:gameover()
        end
        if self.sFubenCdLb and tolua.cast(self.sFubenCdLb,"CCLabelTTF") then
            self.sFubenCdLb:setString(getlocal("tankAdventure_Lb5",{string.format("%.2f",self.sCD)}))
        end
    end
end

--是否有敌人进入攻击范围
function tankAdventureMainDialog:isHasEnemyCanAttack()
    local enemies = tankAdventureVoApi:getEnemies()
    if not enemies or not next(enemies) then
        return false
    end
    local epos = ccp(0, 0)
    for ek, eobj in pairs(enemies) do
        epos = eobj:getPosition()
        if epos.x >= self.config.playeratk_area[1] and epos.x <= self.config.playeratk_area[2] then --敌人进入我方可攻击区域则视为有敌人可以攻击
            return true
        end
    end
    return false
end

function tankAdventureMainDialog:initPropertiesList()
    local propertysort = {"atk", "hp", "hpr", "crt", "cdmg", "as", "dbl", "tpl"}
    local propertyIconList = {atk = "tankAdventure_pIcon_atk.png", hp = "tankAdventure_pIcon_hp.png", hpr = "tankAdventure_pIcon_hpr.png", crt = "buffIcon104.png", cdmg = "buffIcon104.png", as = "refiningAtkIcon.png", dbl = "refiningAtkIcon.png", tpl = "refiningAtkIcon.png"}
    for k, v in pairs(propertyIconList) do
        propertyIconList[k] = "tankAdventure_pIcon_"..k..".png"
    end
    local pnum = #propertysort
    local itemHeight = 105

    self.propertyItemList = {}

    self.propertiesTv = G_createTableView(CCSizeMake(G_SW, G_SH - 690 - 115), pnum, function ()
        return CCSizeMake(G_SW, itemHeight)
    end, function (cell, cellSize, idx, cellNum)

        local pIdx = idx + 1
        local pkey = propertysort[pIdx]

        local itemBg = G_addSp(cell, ccp(G_SW * 0.5, itemHeight), "tankAdventure_propertyListBg.png", {anchorCcp = Anchor.UpperCenter, callFun = function () end, layerNum = self.layerNum, touchNum = 2})
        if self.showUpEffIdx == pIdx then
            G_addOneEff(itemBg, ccp(G_getW(itemBg)/2, G_getH(itemBg)/2+7), 9, "tankAdventure_upGlow", {delay = 0.1, anchorCcp = ccp(0.5, 0.5), childNum=5, startIdx = 0,blendInfo={GL_SRC_ALPHA,GL_ONE},noTouch=true, isOne=true})
            self.showUpEffIdx = nil
        end
        local propertyIcon = G_addSp(itemBg, ccp(53, G_getH(itemBg) * 0.5), propertyIconList[pkey], {anchorCcp = Anchor.MiddleCenter})

        local name = string.format("%s %s", getlocal(string.format("tankAdventure_property_%s", pkey)), getlocal("fightLevel", {self.data.propertiesLevel[pkey]}))
        local propertyNameLb = G_addWrapLb(itemBg, ccp(135, G_getH(itemBg)-31), name, G_getLS(20, 18), 310, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(37, 57, 64), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

        local valueStr = FormatNumber(tankAdventureVoApi:getPropertyValue(pkey))
        local valurColor = ccc3(140, 86, 15)
        if pkey == "dbl" or pkey == "tpl" or pkey == "crt" or pkey == "cdmg" then
            valueStr = (tankAdventureVoApi:getPropertyValue(pkey) * 100) .. "%"
        elseif pkey == "as" then
            valueStr = tonumber(string.format("%.3f", tankAdventureVoApi:getPropertyValue(pkey)))
        end
        if pkey == "dbl" then
            if self.data.propertiesLevel.as < self.tankAdventure_config.roleproperties[6].levelUpper then
                valueStr = getlocal("tankAdventure_Lb45", {getlocal("tankAdventure_property_as")})
                valurColor = G_ColorRed
            end
        elseif pkey == "tpl" then
            if self.data.propertiesLevel.dbl < self.tankAdventure_config.roleproperties[7].levelUpper then
                valueStr = getlocal("tankAdventure_Lb45", {getlocal("tankAdventure_property_dbl")})
                valurColor = G_ColorRed
            end
        end
        local valueLb = G_addWrapLb(itemBg, ccp(G_getPx(propertyNameLb), 31), valueStr, G_getLS(20, 16), 300,{anchorCcp = Anchor.MiddleLeft, fColor = valurColor})

        local levelNum = math.min(self.rateTb[self.upGradeRate],self.tankAdventure_config.roleproperties[idx+1].levelUpper - self.data.propertiesLevel[pkey])
        local btnStr = (levelNum == 1) and getlocal("upgrade") or getlocal("tankAdventure_Lb23",{levelNum})
        if self.tankAdventure_config.roleproperties[idx+1].levelUpper <= self.data.propertiesLevel[pkey] then
            btnStr = getlocal("alliance_lvmax")
        end
        local upBtn, upMenu = G_createBotton(itemBg, ccp(G_getW(itemBg) - 75, 38), {btnStr, G_getLS(20, 18), ccc3(52,39,24)}, "ac_lhlj_btn_yellow_small.png", "ac_lhlj_btn_yellow_small.png", "ac_lhlj_btn_yellow_small.png", function (...)

            tankAdventureVoApi:upgradeProperty(pkey, pIdx,levelNum, function (...)
                self.data = tankAdventureVoApi:getData()
                self.showUpEffIdx = pIdx
                --属性升级后同步主角的各个属性值
                self.mainPlayer:resetProperties()
                self:refreshOther()
                
                local recordPoint = self.propertiesTv:getRecordPoint()
                self.propertiesTv:reloadData()
                self.propertiesTv:recoverToRecordPoint(recordPoint)
            end)

            -- if otherGuideMgr and otherGuideMgr.isGuiding and (otherGuideMgr.curStep == 300) then
            --     otherGuideMgr:toNextStep()
            -- end

        end, 1, -(self.layerNum - 1) * 20 - self.commonBtnTouchNum)

        if (self.tankAdventure_config.roleproperties[idx+1].levelUpper <= self.data.propertiesLevel[pkey]) or (tankAdventureVoApi:getItemNum("r1") < tankAdventureVoApi:getPropertyCost(pkey,pIdx,levelNum)) then
            upBtn:setEnabled(false)
        end
        if pkey == "dbl" then
            if self.data.propertiesLevel.as < self.tankAdventure_config.roleproperties[6].levelUpper then
                upBtn:setEnabled(false)
            end
        elseif pkey == "tpl" then
            if self.data.propertiesLevel.dbl < self.tankAdventure_config.roleproperties[7].levelUpper then
                upBtn:setEnabled(false)
            end
        end
        -- G_addSp(itemBg, ccp(G_getW(itemBg) - 120, G_getH(itemBg) * 0.5 + 25), "tankAdventure_item_r1.png", {anchorCcp = ccp(1,0.5),scale = 0.3})
        -- G_addLb(itemBg, ccp(G_getW(itemBg) - 120, G_getH(itemBg) * 0.5 + 25), tankAdventureVoApi:getPropertyCost(pkey,idx + 1,levelNum), 20, {anchorCcp = ccp(0,0.5), fColor = G_ColorWhite})

        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5, 0.5))
        costNode:setPosition(ccp(G_getPx(upMenu), G_getH(itemBg) * 0.5 + 25))


        local costNum = tankAdventureVoApi:getPropertyCost(pkey,pIdx,levelNum)
        
        local nodeW = 0
        local iconW = 30
        local costP = FormatItem({g={{r1=costNum}}})[1]

        local ownNum = tankAdventureVoApi:getItemNum(costP.key)

        local pIcon = G_addItem(costNode,self.layerNum,ccp(nodeW, 0),iconW,costP,{anchorCcp = ccp(0,0.5), isNoBg = true})
        nodeW = nodeW + iconW + 5
        local numLb = G_addLb(costNode, ccp(nodeW, 0), costNum, 20, {anchorCcp = ccp(0, 0.5), bold=true})
        numLb:setColor(costNum > ownNum and G_ColorRed or ccc3(37, 57, 64))
        nodeW = nodeW + G_getW(numLb)

        costNode:setContentSize(CCSizeMake(nodeW, 1))
        itemBg:addChild(costNode)

        self.propertyItemList[pkey] = {propertyNameLb, valueLb}
    end)
    self.propertiesTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.propertiesTv:setPosition(ccp(0, 115))
    self.propertiesTv:setMaxDisToBottomOrTop(80)
    self.uiLayer:addChild(self.propertiesTv)
end

function tankAdventureMainDialog:initSkillBar()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    if self ~= nil and self.skillBarNode ~= nil then
		self.skillBarNode:removeFromParentAndCleanup(true)
		self.skillBarNode = nil
	end

	self.skillBarNode = CCNode:create()
	self.skillBarNode:setPosition(0,0)
	self.uiLayer:addChild(self.skillBarNode)

    local skillIdxTb = tankAdventureVoApi:getSkillTb()
    local skillBarUnlockNum = tankAdventureVoApi:getSkillBarMaxNum()

    local skillBarPosY = G_SH - 580

    local autoMark = G_addOneEff(self.skillBarNode, ccp(53, skillBarPosY+5), 9, "tankAdventure_autoAni_", {startIdx=0,isblend=false,scale=1,anchorCcp=ccp(0.5,0.5),delay=0.1,zorder=5})

    if self.isAutoMode == false then
        autoMark:setPosition(9999,9999)
    end
    local function setAuto()
        self.mainPlayer:changeAutoState()
        self.isAutoMode = self.mainPlayer:getAutoState() --是否自动使用技能
        if self.isAutoMode == false then
            autoMark:setPosition(9999,9999)
        else
            autoMark:setPosition(ccp(53, skillBarPosY+5))
        end
    end
    local autoBtn = G_addBtn(self.skillBarNode, self.layerNum, ccp(50, skillBarPosY-5), "", "tankAdventure_autoBtn.png", "tankAdventure_autoBtn.png", setAuto, {anchorCcp=ccp(0.5,0.5),touchNum=self.commonBtnTouchNum})
    G_addWrapLb(autoBtn, ccp(G_getW(autoBtn)/2, 12), getlocal("tankAdventure_Lb24"), G_getLS(18,16), G_getW(autoBtn), {lbType = "center",anchorCcp = ccp(0.5,0.5),fColor = ccc3(237,226,189)})

    self.skillCDTb = {}
    local autoEnable = false
    for i = 1, tankAdventureVoApi:getSkillMax(), 1 do
        local function useSkill()
            if skillIdxTb[i] then
                self.mainPlayer:useSkill(i,skillIdxTb[i])
            else
                tankAdventureVoApi:skillBarUnlockState(i)
            end
        end

        local skillBtn = G_addSp(self.skillBarNode, ccp(55 + i*90, skillBarPosY), "tankAdventure_skillBtn.png", {anchorCcp = ccp(0.5,0.5),callFun = useSkill,layerNum = self.layerNum,touchNum = self.commonBtnTouchNum+1})
        --self.skillCDTb
        local cdProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("BlackAlphaBg.png"));
        cdProgress:setType(kCCProgressTimerTypeRadial);
        cdProgress:setPercentage(tankAdventureVoApi:getCdPercentage(i));
        cdProgress:setScale(70/40)
        cdProgress:setAnchorPoint(ccp(0.5,0.5))
        cdProgress:setPosition(ccp(55 + i*90, skillBarPosY))
        cdProgress:setScale(70/40)
        self.skillBarNode:addChild(cdProgress,9)
        self.skillCDTb[i] = cdProgress

        if skillIdxTb[i] then
            autoEnable = true
            G_addSp(self.skillBarNode, ccp(55 + i*90, skillBarPosY), "tankAdventure_skillIcon_"..skillIdxTb[i]..".png", {anchorCcp = ccp(0.5,0.5)})
        end
        if i > skillBarUnlockNum then
            G_addSp(self.skillBarNode, ccp(55 + i*90, skillBarPosY), "tankAdventure_lock.png", {anchorCcp = ccp(0.5,0.5)})
        end
    end
    autoBtn:setEnabled(autoEnable)
end

function tankAdventureMainDialog:initMenu()

    local menuBg = G_addSp_noPlist(self.uiLayer, "public/tankAdventure/tankAdventure_menuBg.png", ccp(G_SW/2, 0), {anchorCcp = ccp(0.5,0),layerNum = self.layerNum,touchNum = 1})
    
    G_addScale9Sp(menuBg, getCenterPoint(menuBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(menuBg), G_getH(menuBg)), {anchorCcp = ccp(0.5, 0.5), opacity = 0 , childNum = 8,layerNum = self.layerNum,touchNum = self.commonBtnTouchNum+1})

    local btnPosX = {G_SW/2-130,G_SW/2,G_SW/2+130}
    local function characterSD()
        local function callBack()
            self:initSkillBar()
        end
        if tankAdventureVoApi:getFuncIsUnlocked(1,1) == true then
            tankAdventureVoApi:playerSmallDialog(self.layerNum + 1,callBack,self.tipsTb)
        end
        self.hintRp1:setVisible(false)
        self.tipsTb = nil
    end
    local menuBtnPosY = 54
    local temp1 = G_addSp(menuBg, ccp(btnPosX[1], menuBtnPosY), "tankAdventure_mainBtn1.png", {anchorCcp = ccp(0.5,0.5),callFun = characterSD,layerNum = self.layerNum,touchNum = self.commonBtnTouchNum+2})
    G_addLb(menuBg, ccp(btnPosX[1], menuBtnPosY - 35), getlocal("tankAdventure_menuBtnLb1"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})
    self.hintRp1 = G_addScale9Sp(temp1, ccp(G_getW(temp1)-10, G_getH(temp1)-10), "newNumBg.png", CCRect(17, 17, 1, 1), CCSizeMake(36, 36), {scaleX = 0.5, scaleY = 0.5, anchorCcp=ccp(0.5, 0.5)} )

    local function setPetSD()
        local function callBack()
            self:resetPet()
        end
        tankAdventureVoApi:setPetSmallDialog(self.layerNum + 1,callBack)
        self.hintRp2:setVisible(false)
    end
    local temp2 = G_addSp(menuBg, ccp(btnPosX[2], menuBtnPosY), "tankAdventure_mainBtn2.png", {anchorCcp = ccp(0.5,0.5),callFun = setPetSD,layerNum = self.layerNum,touchNum = self.commonBtnTouchNum+2})
    G_addLb(menuBg, ccp(btnPosX[2], menuBtnPosY - 35), getlocal("tankAdventure_menuBtnLb2"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})
    self.hintRp2 = G_addScale9Sp(temp2, ccp(G_getW(temp2)-10, G_getH(temp2)-10), "newNumBg.png", CCRect(17, 17, 1, 1), CCSizeMake(36, 36), {scaleX = 0.5, scaleY = 0.5, anchorCcp=ccp(0.5, 0.5)} )

    local function chargeSD()
        local function callBack()
            
        end
        tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
        self.hintRp4:setVisible(false)
    end
    local temp4 = G_addSp(menuBg, ccp(btnPosX[3], menuBtnPosY), "tankAdventure_mainBtn4.png", {anchorCcp = ccp(0.5,0.5),callFun = chargeSD,layerNum = self.layerNum,touchNum = self.commonBtnTouchNum+2})
    G_addLb(menuBg, ccp(btnPosX[3], menuBtnPosY - 35), getlocal("tankAdventure_menuBtnLb4"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5)})
    self.hintRp4 = G_addScale9Sp(temp4, ccp(G_getW(temp4)-10, G_getH(temp4)-10), "newNumBg.png", CCRect(17, 17, 1, 1), CCSizeMake(36, 36), {scaleX = 0.5, scaleY = 0.5, anchorCcp=ccp(0.5, 0.5)} )

    self.hintRp1:setVisible(false)
    self.hintRp2:setVisible(false)
    self.hintRp4:setVisible(false)
end

function tankAdventureMainDialog:refreshCheckPoint()
    if G_checkCanRrefreshAfterRequest(self) == false then
        do return end
    end
    local checkpointStr = self:getCurLevelCfg().level
    local oldStr = self.checkpointLb:getString()
    if self.isSpecialLevel == 0 then
        local arr = Split(checkpointStr, ",")
        checkpointStr = string.format("%s %s-%s", getlocal("tankAdventure_levelLb"..arr[1]), arr[2], arr[3])
    elseif self.isSpecialLevel == 1 then
        checkpointStr = getlocal("tankAdventure_fuben1_title")
    elseif self.isSpecialLevel == 2 then
        checkpointStr = getlocal("tankAdventure_fuben2_title")
    end
    self.checkpointLb:setString(checkpointStr)

    if checkpointStr ~= oldStr and oldStr ~= "---" then
        self:showCheckPointAni()
    end
    if self.isSpecialLevel == 0 then
        self.limitBg:setOpacity(255)
        self.levelLimitLb:setString(getlocal("tankAdventure_Lb15",{(tankAdventureVoApi:getLevelLimit()),(self.tankAdventure_config.gjlimit)}))
        self.raidBtn:setPositionX(G_getW(self.limitBg)-15)
    else
        self.limitBg:setOpacity(0)
        self.levelLimitLb:setString(" ")
        self.raidBtn:setPositionX(99999)
    end
end

function tankAdventureMainDialog:getCurLevelCfg()
    if self.isSpecialLevel == 0 then
        return self.tankAdventure_config.fuben0[self.checkpoint_level]
    elseif self.isSpecialLevel == 1 then
        if self.tankAdventure_config.fuben1[self.specialLevelIdx] then
            return self.tankAdventure_config.fuben1[self.specialLevelIdx]
        else
            return self.tankAdventure_config.fuben1[1]
        end
    elseif self.isSpecialLevel == 2 then
        if self.tankAdventure_config.fuben2[self.specialLevelIdx] then
            return self.tankAdventure_config.fuben2[self.specialLevelIdx]
        else
            return self.tankAdventure_config.fuben2[1]
        end
    end
end

function tankAdventureMainDialog:resetGame() --防卡死 原因不明
    self.isSpecialLevel = 0
    if self.isHangingPlay == true then
        self:startHangingGame()
    else
        self:startChallengeGame(true)
    end
end

function tankAdventureMainDialog:tick()
    if self.mainPlayer == nil then
        do
            return
        end
    end
    --战斗阶段长期取不到敌人 长期处于索敌阶段 主角机长期处于死亡状态 调resetgame强制重启
    if tankAdventureVoApi:getGameState() == self.state.BATTLEFIELD_FIGHTING then
        if self.mainPlayer:markTarget() then
        else
            if self.resetCD == nil then
                self.resetCD = 0
            end
            self.resetCD = self.resetCD + 1
            if self.resetCD > 5 then
                self.resetCD = 0
                self:resetGame()
            end
        end
    end
    --打开面板的时候在活动期内的情况，如果出了活动期就强制关闭面板 self.iState
    if self.iState == 1 then
        local nState = tankAdventureVoApi:getSeasonState()
        if nState ~= 1 then
            self:close()
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_over"), 28)
        end
    end
end

function tankAdventureMainDialog:showBossAni()
    if self ~= nil and self.bossAniNode ~= nil then
		self.bossAniNode:removeFromParentAndCleanup(true)
		self.bossAniNode = nil
	end

    self:pauseGame()

	self.bossAniNode = CCNode:create()
	self.bossAniNode:setPosition(0,0)
	self.bgLayer:addChild(self.bossAniNode,20)

    local effBg = G_addSp(self.bossAniNode, ccp(G_SW/2,G_SH/2), "tankAdventure_bossAni_bg.png", {childNum = 0,anchorCcp = ccp(0.5,0.5),callFun = function()end,layerNum = self.layerNum,touchNum = 99,scale = G_SW/640,opacity=0})
    
    local function startAni()
        local bossPic = G_addSp(self.bossAniNode, ccp(-224,G_SH-345), "tankAdventure_bossAni_boss.png", {childNum = 3,anchorCcp = ccp(0.5,0.5),opacity=0})
        local titlePic = G_addSp(self.bossAniNode, ccp(900,G_SH-405), "tankAdventure_bossAni_titleBg.png", {childNum = 2,anchorCcp = ccp(0.5,0.5),opacity=0})
        G_addWrapLb(titlePic, ccp(G_getW(titlePic)-30,G_getH(titlePic)/2), getlocal("tankAdventure_Lb49"), G_getLS(80,30), 550,{childNum = 15,anchorCcp = ccp(1,0.5), fColor = ccc3(254,254,220), bold = true,lbType = "right",vAlignment = kCCVerticalTextAlignmentCenter})

        G_addOneEff(titlePic, getCenterPoint(titlePic), 9, "tankAdventure_bossAni_eff_", {delay=0.1,startIdx=0,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},scale=1})

        local spwanb1 = CCSpawn:createWithTwoActions(CCMoveTo:create(0.5, ccp(244,G_SH-345)),CCFadeTo:create(0.5, 255))
        local delayb1 = CCDelayTime:create(25/30)
        local spwanb2 = CCSpawn:createWithTwoActions(CCMoveTo:create(10/30, ccp(-244,G_SH-345)),CCFadeTo:create(10/30, 0))
        local acArrb = CCArray:create()
        acArrb:addObject(spwanb1)
        acArrb:addObject(delayb1)
        acArrb:addObject(spwanb2)
        bossPic:runAction(CCSequence:create(acArrb))

        local spwant1 = CCSpawn:createWithTwoActions(CCMoveTo:create(10/30, ccp(G_SW/2,G_SH-405)),CCFadeTo:create(10/30, 255))
        local delayt1 = CCDelayTime:create(30/30)
        local spwant2 = CCSpawn:createWithTwoActions(CCMoveTo:create(10/30, ccp(900,G_SH-405)),CCFadeTo:create(10/30, 0))
        local acArrt = CCArray:create()
        acArrt:addObject(spwant1)
        acArrt:addObject(delayt1)
        acArrt:addObject(spwant2)
        titlePic:runAction(CCSequence:create(acArrt))
    end
    local function endAni()
        self:resumeGame()
        if self ~= nil and self.bossAniNode ~= nil then
            self.bossAniNode:removeFromParentAndCleanup(true)
            self.bossAniNode = nil
        end
    end
    local ccfadeto1 = CCFadeTo:create(0.1, 255)
    local ccCallfunc1 = CCCallFunc:create(startAni)
    local ccDelay1 = CCDelayTime:create(40/30)
    local ccfadeto2 = CCFadeTo:create(0.4, 0)
    local ccCallfunc2 = CCCallFunc:create(endAni)

    local arr1 = CCArray:create()
    arr1:addObject(ccfadeto1)
    arr1:addObject(ccCallfunc1)
    arr1:addObject(ccDelay1)
    arr1:addObject(ccfadeto2)
    arr1:addObject(ccCallfunc2)
    local seq1 = CCSequence:create(arr1)
    effBg:runAction(seq1)
end

function tankAdventureMainDialog:dispose()
    if self.callFunc then
        self.callFunc()
    end
    self:endGame()

    self.propertyItemList = {}
    base.pauseSync = false

    spriteController:removePlist("public/tankAdventure/tankAdventure_imgs.plist")
    spriteController:removeTexture("public/tankAdventure/tankAdventure_imgs.pvr.ccz")
    spriteController:removePlist("public/tankAdventure/tankAdventure_tankImg.plist")
    spriteController:removeTexture("public/tankAdventure/tankAdventure_tankImg.pvr.ccz")
    spriteController:removePlist("public/tankAdventure/tankAdventure_skillAni1.plist")
    spriteController:removeTexture("public/tankAdventure/tankAdventure_skillAni1.pvr.ccz")
    spriteController:removePlist("public/tankAdventure/tankAdventure_bossAni.plist")
    spriteController:removeTexture("public/tankAdventure/tankAdventure_bossAni.pvr.ccz")

    G_rp("public/acLhlj/acLhljImage1")
    G_rj("public/tankAdventure/middleground.png")
    G_rj("public/tankAdventure/background.png")
    G_rj("public/tankAdventure/tankAdventure_topMask.png")

    eventDispatcher:removeEventListener("tankAdv.refresh",self.refreshListener)
    self.refreshListener = nil

    if self.taskGoToFunc then
        eventDispatcher:removeEventListener("tankAdventure.taskGoTo", self.taskGoToFunc)
        self.taskGoToFunc = nil
    end

    if self.refreshHintRp then
        eventDispatcher:removeEventListener("tankAdv.unlockHint", self.refreshHintRp)
        self.refreshHintRp = nil
    end

    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    end
end

return tankAdventureMainDialog

--公海领地资源采集面板
aDCollectSDialog=smallDialog:new()

function aDCollectSDialog:new(buildId,baseVo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=820
    self.dialogWidth=530

    self.progressTag=100
    self.upgradeTextTag=105
    self.bgSpriteTag=106 

    self.buildId = buildId--仓库唯一标识
    self.btype = nil

    self.slotState = nil--行军状态（-1 没有行军 0 前往  1 采集中  2 采集满 3 返回）
    
    self.isInit = false
    self.timeState = nil

    self.titleWithColor = nil--带颜色的矿名字
    self.autoRefreshTimeLb = nil--自动刷新时间
    --资源采集按钮
    self.collectItem = nil
    self.collectBtn = nil

    self.refreshItem = nil
    self.refreshBtn = nil

    self.collectedLb = nil --采集量
    self.titleLb = nil

    self.showEffectTips = nil

    self.baseVo = baseVo

    -- 异星武器 护航图片资源
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/alienWeapon/alienWeaponImage2.plist")
    G_ap("public/allianceDomain/allianceDomainImage2")

    G_ap("public/allianceDomain/allianceDomainMiniMap")
    return nc
end

function aDCollectSDialog:init(layerNum)
	self.layerNum=layerNum

    local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
    self.btype=buildVo.type
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local controlBuildVo = allianceDomainVoApi:getMaxLvBuildingVoByType(3)
    local controlBuildLevel = 0
    if controlBuildVo then
        controlBuildLevel = controlBuildVo.level
    end
    

    local titleStr = allianceDomainVoApi:getBuildingNameByType(self.btype,controlBuildLevel)
    self.titleLb=GetTTFLabel(titleStr,26)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(self.titleLb)
    self.titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local function showInfo()
        PlayEffect(audioCfg.mouseClick)
        local resName
        if self.btype == 4 then
            resName = getlocal("allianceDomain_Res_uranium")
        elseif self.btype == 5 then
            resName = getlocal("allianceDomain_Res_naturalGas")
        end
        local tabStr={"\n",getlocal("allianceDomain_type4_info5"),"\n",
        getlocal("allianceDomain_type4_info4",{allianceDomainVoApi:getTimeStr(allianceCity.lockCollect[1][1],allianceCity.lockCollect[1][2]),allianceDomainVoApi:getTimeStr(allianceCity.lockCollect[2][1],allianceCity.lockCollect[2][2]),allianceDomainVoApi:getTimeStr(allianceCity.mainTime[2][1],allianceCity.mainTime[2][2]),allianceDomainVoApi:getTimeStr(allianceCity.lockToCollect[2][1],allianceCity.lockToCollect[2][2])}),"\n",
        getlocal("allianceDomain_type4_info3",{allianceDomainVoApi:getTimeStr(allianceCity.pubCollectTime[1],allianceCity.pubCollectTime[2]),allianceDomainVoApi:getTimeStr(allianceCity.pubCollectTime[1],allianceCity.pubCollectTime[2]+20)}),"\n",
        getlocal("allianceDomain_type4_info2",{allianceCity.collectNum,resName}),"\n",
        getlocal("allianceDomain_type4_info1",{getlocal("alliance_build_name_"..self.btype),resName}),
        "\n"}            
        local tabColor={}--{nil,G_ColorYellowPro,nil}
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,22,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1) 
    end
    local infoItem = GetButtonItem("aD_infoBtn.png","aD_infoBtnDown.png","aD_infoBtnDown.png",showInfo,11,nil,nil)
    local infoBtn = CCMenu:createWithItem(infoItem)
    infoBtn:setPosition(ccp(50,self.dialogHeight - 46 - 50))
    infoBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(infoBtn)

    local bPic = allianceDomainVoApi:getBuildingIconByTypeAndLv(self.btype)
    local buildIcon = CCSprite:createWithSpriteFrameName(bPic)
    buildIcon:setAnchorPoint(ccp(0.5,0.5))
    buildIcon:setPosition(ccp(100,self.dialogHeight - 160))
    dialogBg:addChild(buildIcon)

    local fontSize = 20
    local posX = 200
    local posY = self.dialogHeight-46 - 40

    self.titleWithColor=GetTTFLabel(titleStr,fontSize)
    self.titleWithColor:setAnchorPoint(ccp(0,0))
    self.titleWithColor:setPosition(ccp(posX,posY))
    dialogBg:addChild(self.titleWithColor)
    local titleColor = allianceDomainVoApi:getColorByIndex(buildVo.color)
    self.titleWithColor:setColor(titleColor)
    
    posY=posY-self.titleWithColor:getContentSize().height - 20

    --产出资源
    local produce2 = allianceDomainVoApi:getResMaxProduce(self.buildId)
    produce2=GetTTFLabel(getlocal("allianceDomain_resProduce"),fontSize)
    produce2:setAnchorPoint(ccp(0,0))
    produce2:setPosition(ccp(posX,posY))
    dialogBg:addChild(produce2)
    produce2:setColor(ccc3(101,227,254))

    local produce = allianceDomainVoApi:getResMaxProduce(self.buildId)
    self.produce=GetTTFLabel(getlocal("allianceDomain_resProduce2",{FormatNumber(produce)}),fontSize)
    self.produce:setAnchorPoint(ccp(0,0))
    self.produce:setPosition(ccp(posX+produce2:getContentSize().width,posY))
    dialogBg:addChild(self.produce)
    self.produce:setColor(ccc3(75,226,125))

    posY=posY-self.produce:getContentSize().height - 20
    --采集时间
    local collectTime = allianceDomainVoApi:getCollectTime()
    local collectTimeLb=GetTTFLabel(getlocal("allianceDomain_collectTime"),fontSize)
    collectTimeLb:setAnchorPoint(ccp(0,0))
    collectTimeLb:setPosition(ccp(posX,posY))
    dialogBg:addChild(collectTimeLb)
    collectTimeLb:setColor(ccc3(101,227,254))

    local collectTime2=GetTTFLabel(getlocal("allianceDomain_collectTime2",{GetTimeStrWithMinUnit(collectTime)}),fontSize)
    collectTime2:setAnchorPoint(ccp(0,0))
    collectTime2:setPosition(ccp(posX+collectTimeLb:getContentSize().width,posY))
    dialogBg:addChild(collectTime2)
    collectTime2:setColor(ccc3(75,226,125))

    posY=posY-collectTimeLb:getContentSize().height - 20

    local timeStr = allianceDomainVoApi:getRefreshTimeEveryDay()
    local timeLb = GetTTFLabel(getlocal("allianceDomain_autoRefreshTime"),fontSize)
    timeLb:setAnchorPoint(ccp(0,0))
    timeLb:setPosition(ccp(posX,posY))
    dialogBg:addChild(timeLb)
    timeLb:setColor(ccc3(101,227,254))

    self.autoRefreshTimeLb=GetTTFLabel(GetTimeForItemStrState(timeStr - base.serverTime),fontSize)
    self.autoRefreshTimeLb:setAnchorPoint(ccp(0,0))
    self.autoRefreshTimeLb:setPosition(ccp(posX+timeLb:getContentSize().width,posY))
    dialogBg:addChild(self.autoRefreshTimeLb)
    self.autoRefreshTimeLb:setColor(ccc3(75,226,125))

    if self.baseVo then
        --资源采集按钮
        local function onClickCollect()
            PlayEffect(audioCfg.mouseClick)
            local timeState = allianceDomainVoApi:getCollectState()
            local tankSlot = allianceDomainVoApi:getCollectSlotVo(self.btype)
            local currentState = -1
            if tankSlot then--采集中
                if tankSlot.isGather == 2 and tankSlot.bs==nil then--正在采集中
                    currentState = 1
                elseif tankSlot.isGather == 3 and tankSlot.bs==nil then--采集满的时候
                    currentState = 2
                elseif tankSlot.bs~=nil then--返航的时候
                    currentState = 3
                else--部队前行中
                    currentState = 0
                end
            end

            if currentState == -1 or currentState == 3 then
                if timeState == 0 then 
                    local had =  allianceDomainVoApi:checkHadCollectSlotVo()
                    if had == true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_collectOneTip"),30)
                        do return end
                    end
                    local lastNum = allianceDomainVoApi:getTodayLastCollectNum()
                    if lastNum <= 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_collectMaxTip"),30)
                        do return end
                    end
                    require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
                    local td=tankAttackDialog:new(self.baseVo.type,self.baseVo,self.layerNum+1)
                    local tbArr={getlocal("allianceDomain_collect"),getlocal("dispatchCard"),getlocal("repair")}
                    local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,self.layerNum+1)
                    sceneGame:addChild(dialog,self.layerNum+1)

                    self:close()
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_collectNoTip"),30)
                end
            elseif tankSlot then
                local nowRes,maxRes = attackTankSoltVoApi:getLeftResAndTotalResBySlotId(tankSlot.slotId)
                if nowRes<maxRes then
                    local function backSure()
                        local function serverBack(fn,data)
                            if base:checkServerData(data)==true then
                                mainUI:clearFleetSlotTv()
                                enemyVoApi:deleteEnemy(tankSlot.targetid[1],tankSlot.targetid[2])
                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=tankSlot.targetid[1],y=tankSlot.targetid[2]}})
                                self:tick()
                            end
                        end
                        socketHelper:troopBack(tankSlot.slotId,serverBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backSure,getlocal("dialog_title_prompt"),getlocal("fleetStaying"),nil,layerNum+1)
                else
                    local function serverBack(fn,data)
                        if base:checkServerData(data)==true then
                            mainUI:clearFleetSlotTv()
                            enemyVoApi:deleteEnemy(tankSlot.targetid[1],tankSlot.targetid[2])
                            eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=tankSlot.targetid[1],y=tankSlot.targetid[2]}})
                            self:tick()
                        end
                     end
                    socketHelper:troopBack(tankSlot.slotId,serverBack)
                end
            end
        end
        self.collectItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickCollect,2,getlocal("allianceDomain_collect"),24,11)
        local lb=tolua.cast(self.collectItem:getChildByTag(11),"CCLabelTTF")
        if(lb)then
            lb:setColor(ccc3(205,253,255))
        end
        self.collectBtn=CCMenu:createWithItem(self.collectItem)
        self.collectBtn:setPosition(ccp(self.dialogWidth/2,60))
        self.collectBtn:setTouchPriority(-(layerNum-1)*20-3)
        dialogBg:addChild(self.collectBtn)

         --剩余时间
        self.timeLb = GetTTFLabelWrap("",20,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        self.timeLb:setAnchorPoint(ccp(0.5,0.5))
        self.timeLb:setPosition(ccp(self.collectBtn:getPositionX(),120))
        self.bgLayer:addChild(self.timeLb)

        AddProgramTimer(self.bgLayer,ccp(self.bgLayer:getContentSize().width/2,120),self.progressTag,self.upgradeTextTag,"","PanelBuildUpBarBg.png","PanelBuildUpBar.png",self.bgSpriteTag)
    end

    if allianceDomainVoApi:checkIsLeader() == true then--只有军团长才可以刷新矿
        local function refreshCallBack()
            self:updateRefresh()
        end
        --刷新按钮
        local function onClickRefresh()
            PlayEffect(audioCfg.mouseClick)
            require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDPlayColorSDialog"
            local playColorSDialog=aDPlayColorSDialog:new(self.buildId,buildVo.color)
            playColorSDialog:init(layerNum+1,refreshCallBack)
        end
        self.refreshItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onClickRefresh,2,getlocal("dailyTaskFlush"),24,11)
        local lb=tolua.cast(self.refreshItem:getChildByTag(11),"CCLabelTTF")
        if(lb)then
            lb:setColor(ccc3(205,253,255))
        end
        self.refreshBtn=CCMenu:createWithItem(self.refreshItem)
        if self.collectBtn then
            self.collectBtn:setPosition(ccp(self.dialogWidth/2-120,60))
            self.timeLb:setPosition(ccp(self.collectBtn:getPositionX(),120))
            self.refreshBtn:setPosition(ccp(self.dialogWidth/2 + 120,60))
        else
            self.refreshBtn:setPosition(ccp(self.dialogWidth/2,60))
        end
        self.refreshBtn:setTouchPriority(-(layerNum-1)*20-3)
        dialogBg:addChild(self.refreshBtn)
        
        self.refreshTimeLb = GetTTFLabel("",20)
        self.refreshTimeLb:setAnchorPoint(ccp(0.5,0.5))
        self.refreshTimeLb:setPosition(ccp(self.dialogWidth/2+220,120))
        dialogBg:addChild(self.refreshTimeLb)

        self.refreshGold=CCSprite:createWithSpriteFrameName("IconGold.png")
        self.refreshGold:setAnchorPoint(ccp(0.5,0.5))
        self.refreshGold:setPosition(ccp(self.dialogWidth/2+220,120))
        dialogBg:addChild(self.refreshGold)
        self.refreshGold:setVisible(false)

        self:updateRefresh()
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local acBg = CCSprite:create("public/allianceDomain/aD_smallContentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    acBg:setScaleX((self.dialogWidth-4)/acBg:getContentSize().width)
    acBg:setAnchorPoint(ccp(0.5,0))
    acBg:setPosition(ccp(self.dialogWidth/2,170))
    self.bgLayer:addChild(acBg)
    
    local collected = 0
    local maxCollect = 0
    self.collectedLb = GetTTFLabelWrap(getlocal("allianceDomain_collectRes",{FormatNumber(collected),FormatNumber(maxCollect)}),20,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    self.collectedLb:setAnchorPoint(ccp(0.5,1))
    self.collectedLb:setPosition(ccp(self.dialogWidth/2,acBg:getPositionY() + acBg:getContentSize().height - 10))
    self.bgLayer:addChild(self.collectedLb)
    self.collectedLb:setVisible(false)


    local buildIcon = CCSprite:createWithSpriteFrameName(bPic)
    buildIcon:setAnchorPoint(ccp(0.5,0.5))
    buildIcon:setScale(100/math.max(buildIcon:getContentSize().width,buildIcon:getContentSize().height))
    buildIcon:setPosition(ccp(self.dialogWidth - 100,acBg:getPositionY() + acBg:getContentSize().height/2))
    self.bgLayer:addChild(buildIcon)

    --采集人数（暂时不要了）
    -- allianceDomain_collectNum="人数：%s",
    -- local collectNum = 100
    -- self.collectNum = GetTTFLabelWrap(getlocal("allianceDomain_collectNum",{collectNum}),20,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.collectNum:setAnchorPoint(ccp(0.5,0.5))
    -- self.collectNum:setPosition(ccp(buildIcon:getPositionX(),buildIcon:getPositionY() - 70))
    -- acBg:addChild(self.collectNum)

    self.shipIcon = CCSprite:createWithSpriteFrameName("rob_fleet_image.png")
    self.shipIcon:setFlipX(true)
    self.shipIcon:setPosition(ccp(120,buildIcon:getPositionY()))
    self.bgLayer:addChild(self.shipIcon)

    --采集效果
    local effectBg=LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),function()end)
    effectBg:setContentSize(CCSizeMake(self.dialogWidth-4,220))
    effectBg:setAnchorPoint(ccp(0.5,0))
    effectBg:setPosition(ccp(self.dialogWidth/2,acBg:getPositionY()+acBg:getContentSize().height))
    self.bgLayer:addChild(effectBg,1)

    local stateTitleBg=CCSprite:createWithSpriteFrameName("aD_bgLight.png")
    stateTitleBg:setAnchorPoint(ccp(0.5,1))
    stateTitleBg:setPosition(ccp(effectBg:getContentSize().width/2,effectBg:getContentSize().height))
    effectBg:addChild(stateTitleBg)

    local effectLb = GetTTFLabel(getlocal("allianceDomain_collectEffect"),20)
    effectLb:setAnchorPoint(ccp(0.5,0.5))
    effectLb:setPosition(getCenterPoint(stateTitleBg))
    stateTitleBg:addChild(effectLb)

    self.showEffectTips = {}
    for i=1,4 do
        local tipParams = {}
        if i == 1 then
            local index = 1
            for j=1,SizeOfTable(allianceCity.doubleCollect) do
                for j2=1,SizeOfTable(allianceCity.doubleCollect[j]) do
                    local h = allianceCity.doubleCollect[j][j2][1]
                    local m = allianceCity.doubleCollect[j][j2][2]
                    tipParams[index] = allianceDomainVoApi:getTimeStr(h,m)
                    index = index + 1
                end
            end
        elseif i == 2 then
            for j=1,SizeOfTable(allianceCity.lossCollect) do
                local h = allianceCity.lossCollect[j][1]
                local m = allianceCity.lossCollect[j][2]
                tipParams[j] = allianceDomainVoApi:getTimeStr(h,m)
            end
        elseif i == 3 then
            for j=1,SizeOfTable(allianceCity.lockCollect) do
                local h = allianceCity.lockCollect[j][1]
                local m = allianceCity.lockCollect[j][2]
                tipParams[j] = allianceDomainVoApi:getTimeStr(h,m)
            end
        end
        local tipStr = getlocal("allianceDomain_collectState_tip"..i,tipParams)
        local effectLabel=GetTTFLabelWrap(tipStr,21,CCSizeMake(self.dialogWidth - 40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        effectLabel:setAnchorPoint(ccp(0,0))
        effectLabel:setColor(ccc3(211,211,211))
        self.showEffectTips[i] = {effectLabel:getContentSize().height,effectLabel}
    end
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(effectBg:getContentSize().width,effectBg:getContentSize().height-stateTitleBg:getContentSize().height-10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,5))
    effectBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    self.isInit = true
    self:tick()
end

function aDCollectSDialog:updateRefresh()
    local buildVo = allianceDomainVoApi:getBuildiingVoByBId(self.buildId)
    local titleColor = allianceDomainVoApi:getColorByIndex(buildVo.color)
    self.titleWithColor:setColor(titleColor)

    if self.refreshTimeLb == nil then
        do return end
    end

    local flag = allianceDomainVoApi:getResRefreshFlag()
    if flag == 1 then
        self.refreshTimeLb:setVisible(false)
        self.refreshGold:setVisible(false)
        self.refreshItem:setEnabled(false)
    else
        local freeNum = allianceDomainVoApi:getFreeRefreshTime()
        if freeNum > 0 then
            self.refreshGold:setVisible(false)
            self.refreshTimeLb:setString(getlocal("allianceDomain_refresh_num",{freeNum}))
            self.refreshTimeLb:setPosition(ccp(self.refreshBtn:getPositionX(),120))
        else
            local cost = allianceDomainVoApi:getRefreshCost()
            self.refreshGold:setVisible(true)
            self.refreshTimeLb:setString(tostring(cost))
            self.refreshTimeLb:setPosition(ccp(self.refreshBtn:getPositionX()+self.refreshTimeLb:getContentSize().width/2,120))
            self.refreshGold:setPosition(ccp(self.refreshBtn:getPositionX()-self.refreshGold:getContentSize().width/2,120))
        end
    end
end

function aDCollectSDialog:update()
    local buildVo = allianceDomainVoApi:getMaxLvBuildingVoByType(3)
    local bLevel = 0
    if buildVo then
        bLevel = buildVo.level
    end
    local titleStr = allianceDomainVoApi:getBuildingNameByType(self.btype,bLevel)
    self.titleLb:setString(titleStr)
    self.titleWithColor:setString(titleStr)

    local produce = allianceDomainVoApi:getResMaxProduce(self.buildId)
    self.produce:setString(getlocal("allianceDomain_resProduce",{FormatNumber(produce)}))
end

function aDCollectSDialog:tick()
    if self.isInit == false then
        do return end
    end
    local timeStr = allianceDomainVoApi:getRefreshTimeEveryDay()
    self.autoRefreshTimeLb:setString(GetTimeForItemStrState(timeStr - base.serverTime))

    local tankSlot = allianceDomainVoApi:getCollectSlotVo(self.btype)
    local currentState = -1
    if tankSlot then--采集中
        if tankSlot.isGather == 2 and tankSlot.bs==nil then--正在采集中
            currentState = 1
        elseif tankSlot.isGather == 3 and tankSlot.bs==nil then--采集满的时候
            currentState = 2
        elseif tankSlot.bs~=nil then--返航的时候
            currentState = 3
        else--部队前行中
            currentState = 0
        end

        if currentState == 1 or currentState == 2 then
            local nowRes,maxRes = attackTankSoltVoApi:getLeftResAndTotalResBySlotId(tankSlot.slotId)
            if self.collectedLb then
                self.collectedLb:setString(getlocal("scheduleChapter",{FormatNumber(nowRes),FormatNumber(maxRes)}))
            end

            local lefttime,totaletime = attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(tankSlot.slotId)
            -- self.timeLb:setString(getlocal("costTime1",{GetTimeForItemStr(lefttime)}))

            local progress= tolua.cast(self.bgLayer:getChildByTag(self.progressTag),"CCProgressTimer")
            if progress then
                progress:setPercentage((1-lefttime/totaletime)*100)
                local progressLb = tolua.cast(progress:getChildByTag(self.upgradeTextTag),"CCLabelTTF")
                if progressLb then
                    progressLb:setString(GetTimeStr(lefttime))
                end
            end
        end

    else--没有采集
        currentState = -1
    end

    --0可采集，1 不可采集，不可刷新  2 可刷新
    local timeState = allianceDomainVoApi:getCollectState()
    if timeState ~= self.timeState or self.slotState ~= currentState then
        self.timeState = timeState
        self.slotState = currentState
        if self.collectItem then
            local collectBtnLb = tolua.cast(self.collectItem:getChildByTag(11),"CCLabelTTF")
            local progress= tolua.cast(self.bgLayer:getChildByTag(self.progressTag),"CCProgressTimer")
            local progressBg = tolua.cast(self.bgLayer:getChildByTag(self.bgSpriteTag),"CCSprite")
            if currentState == -1 or currentState == 0 or currentState == 3 then
                if(collectBtnLb)then
                    collectBtnLb:setString(getlocal("allianceDomain_collect"))
                end
                self.collectItem:setEnabled(false)
                progress:setVisible(false)
                progressBg:setVisible(false)
                self.collectedLb:setVisible(false)
                self.timeLb:setVisible(true)
                self.timeLb:setString(getlocal("allianceDomain_collect_num",{allianceDomainVoApi:getTodayLastCollectNum()}))
                if currentState == -1 or currentState == 3 then
                    self.collectItem:setEnabled(true)   
                end 
            elseif currentState == 1 or currentState == 2 then
                if(collectBtnLb)then
                    collectBtnLb:setString(getlocal("allianceDomain_collect_return"))
                end
                self.collectItem:setEnabled(true)
                self.collectedLb:setVisible(true) 
                progress:setVisible(true)
                progressBg:setVisible(true)
                self.timeLb:setVisible(false)
            end
        end

        if self.refreshItem then
            if allianceDomainVoApi:checkIsLeader() == true then--只有军团长才可以刷新矿
                local flag = allianceDomainVoApi:getResRefreshFlag()
                if self.timeState == 2 and flag == 0 then
                    self.refreshItem:setEnabled(true)
                else
                    self.refreshItem:setEnabled(false)
                end
            else
                self.refreshBtn:setVisible(false)
                self.refreshItem:setEnabled(false)
            end
        end
    end
end

function aDCollectSDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.showEffectTips)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.dialogWidth,self.showEffectTips[idx+1][1] + 10)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local effectLabel = self.showEffectTips[idx+1][2]
    effectLabel:setPosition(20,10)
    cell:addChild(effectLabel)
    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end

function aDCollectSDialog:dispose()
    allianceDomainVoApi.collectSmallDialog = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/alienWeapon/alienWeaponImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeaponImage2.pvr.ccz")
    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/allianceDomain/allianceDomainMiniMap")

    self.dialogHeight=nil
    self.dialogWidth=nil
    self.progressTag=nil
    self.upgradeTextTag=nil
    self.bgSpriteTag=nil 

    self.buildId = nil--仓库唯一标识
    self.btype = nil
    self.slotState = nil
    
    self.isInit = nil
    self.timeState = nil
    
    self.titleWithColor = nil--带颜色的矿名字
    self.autoRefreshTimeLb = nil--自动刷新时间

    --资源采集按钮
    self.collectItem = nil
    self.collectBtn = nil

    self.refreshItem = nil
    self.refreshBtn = nil

    self.returnItem = nil
    self.returnBtn = nil
    
    self.collectedLb = nil --采集量
    self.titleLb = nil

    self.showEffectTips = nil
    self.baseVo = nil
    self = nil
    
end
oceanExpeditionWaitBattleDialog=commonDialog:new()

function oceanExpeditionWaitBattleDialog:new(parent)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parent = parent

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/oceanExpedition/oceanExpeditionBattleImage.plist")
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionWaitBattleDialog:resetTab()
    
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-200))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapSp = CCSprite:create("public/oceanExpedition/oceanExpeditionSeaBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mapSp:setScaleX((G_VisibleSizeWidth-45)/mapSp:getContentSize().width)
    mapSp:setScaleY((self.panelLineBg:getContentSize().height-4)/mapSp:getContentSize().height)
    mapSp:setAnchorPoint(ccp(0.5,1))
    mapSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-92)
    self.bgLayer:addChild(mapSp,1)

end

function oceanExpeditionWaitBattleDialog:initContent()
        
    if self.topLayer~=nil then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end

    self.topLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
    self.topLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.topLayer:setAnchorPoint(ccp(0.5,0.5))
    self.topLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.topLayer:setOpacity(0)
    self.bgLayer:addChild(self.topLayer,2)

    local posTb = oceanExpeditionVoApi:getFormationPos()
    local posYDiff = G_VisibleSizeHeight/2+50
    if G_VisibleSizeHeight>960 then
        posYDiff = G_VisibleSizeHeight/2+100
    end

    local formationId = oceanExpeditionVoApi:getFormationId()
    local teamIdxTb = oceanExpeditionVoApi:getTeamIdxTb()
    for k,v in pairs(posTb[formationId]) do

        local cellBg = CCSprite:createWithSpriteFrameName("oe_formation_bg_1.png")
        cellBg:setAnchorPoint(ccp(0.5,0.5))
        cellBg:setPosition(v.x,v.y+posYDiff)
        self.topLayer:addChild(cellBg)

        local indexSp = CCSprite:createWithSpriteFrameName("oe_index_"..k..".png")
        indexSp:setAnchorPoint(ccp(1,0.5))
        indexSp:setPosition(cellBg:getContentSize().width-6,cellBg:getContentSize().height/2-1)
        cellBg:addChild(indexSp)

        local fleetSp = CCSprite:createWithSpriteFrameName("oe_formation_fleet.png")
        fleetSp:setAnchorPoint(ccp(0.5,0.5))
        fleetSp:setPosition(cellBg:getPosition())
        self.topLayer:addChild(fleetSp)

        local flagPic = "oe_team_id_bg.png"
        if teamIdxTb[k]==0 then
            flagPic = "oe_job_1.png"
        end

        local flagSp = CCSprite:createWithSpriteFrameName(flagPic)
        flagSp:setAnchorPoint(ccp(0.5,0))
        flagSp:setPosition(cellBg:getContentSize().width/2,cellBg:getContentSize().height+5)
        cellBg:addChild(flagSp)

        if teamIdxTb[k] and teamIdxTb[k]>0 then
            local teamIdLb = GetTTFLabelWrap(teamIdxTb[k],G_t5,CCSizeMake(flagSp:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            teamIdLb:setAnchorPoint(ccp(0.5,0.5))
            teamIdLb:setPosition(flagSp:getContentSize().width/2,flagSp:getContentSize().height/2+2)
            flagSp:addChild(teamIdLb)
        end
    end

    local blackBgHeight = 400
    local fontDiffY = 25

    if G_VisibleSizeHeight==960 then
        blackBgHeight = 350
        fontDiffY = 15
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,0))
    blackBg:setContentSize(CCSize(G_VisibleSizeWidth-50,blackBgHeight))
    blackBg:setPosition(G_VisibleSizeWidth/2,115)
    self.topLayer:addChild(blackBg)

    local headerBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    blackBg:addChild(headerBg)

    local formationInfo = oceanExpeditionVoApi:getFormationInfo(formationId)

    local formationLb = GetTTFLabelWrap(formationInfo.name,G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    formationLb:setAnchorPoint(ccp(0.5,0.5))
    formationLb:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
    headerBg:addChild(formationLb)

    local fontWidth = blackBg:getContentSize().width-60

    local formationLikeLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_son",{formationInfo.sonName}),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    formationLikeLb:setAnchorPoint(ccp(0,1))
    formationLikeLb:setPosition(30,headerBg:getPositionY()-headerBg:getContentSize().height-fontDiffY)
    formationLikeLb:setColor(G_ColorEquipGreen)
    blackBg:addChild(formationLikeLb)

    local formationFearLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_dad",{formationInfo.dadName}),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    formationFearLb:setAnchorPoint(ccp(0,1))
    formationFearLb:setPosition(formationLikeLb:getPositionX(),formationLikeLb:getPositionY()-formationLikeLb:getContentSize().height-fontDiffY)
    formationFearLb:setColor(G_ColorRedFlower)
    blackBg:addChild(formationFearLb)

    local formationDescLb = GetTTFLabelWrap(getlocal("oceanExpedition_formation_buff"),G_t5,CCSizeMake(fontWidth,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    formationDescLb:setAnchorPoint(ccp(0,1))
    formationDescLb:setPosition(formationFearLb:getPositionX(),formationFearLb:getPositionY()-formationFearLb:getContentSize().height-fontDiffY)
    formationDescLb:setColor(G_ColorGreen)
    blackBg:addChild(formationDescLb)

    for k,v in pairs(formationInfo.buff) do
        local effectLb = GetTTFLabelWrap(v,G_t5,CCSizeMake((fontWidth-30)/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        effectLb:setAnchorPoint(ccp(0,1))
        effectLb:setPosition(formationDescLb:getPositionX()+((k-1)%2)*((fontWidth-30)/2+30),formationDescLb:getPositionY()-formationDescLb:getContentSize().height-fontDiffY-math.floor((k-1)/2)*(30+fontDiffY))
        blackBg:addChild(effectLb)
    end

    local function shceduleHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local parent = self.parent
        self:close()
        if parent then
            parent:tabClick(1)
        end
    end
    local scheduleItem = GetButtonItem6("oe_schedule_icon.png",shceduleHandler)
    scheduleItem:setAnchorPoint(ccp(0,0.5))
    scheduleItem:setPosition(50,G_VisibleSizeHeight-155)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        oceanExpeditionVoApi:openHelpDialog(self.layerNum+1,2)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-50,scheduleItem:getPositionY())

    local function teamInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if oceanExpeditionVoApi:checkMeIsMaster()==true then
            oceanExpeditionVoApi:showServerTeamsDialog(self.layerNum+1)
        elseif oceanExpeditionVoApi:checkMeIsTeamLeader()==true then
            oceanExpeditionVoApi:showServerTeamInfoDialog(self.layerNum+1,oceanExpeditionVoApi:getMyTeamId(),true)
        end
    end
    local teamInfoItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",teamInfoHandler,nil,getlocal("oceanExpedition_manage_btn_2"),25)
    teamInfoItem:setAnchorPoint(ccp(0.5,0.5))
    teamInfoItem:setPosition(G_VisibleSizeWidth/4+25,60)
    teamInfoItem:setScale(0.85)

    local function formationHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local checkFlag,param = oceanExpeditionVoApi:checkCanSetTroops()
        if checkFlag>0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_"..checkFlag,{param}),28)
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
        if oceanExpeditionVoApi:checkMeIsTeamLeader()==true then
            oceanExpeditionVoApi:showSetIndexDialog(self.layerNum+1)
        elseif oceanExpeditionVoApi:checkMeIsMaster()==true then
            oceanExpeditionVoApi:showFormationDialog(self.layerNum+1)
        end
    end
    local formationStr = getlocal("oceanExpedition_formation_change")
    if oceanExpeditionVoApi:checkMeIsTeamLeader()==true then
        formationStr = getlocal("oceanExpedition_battle_idx")
    end
    local formationItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",formationHandler,nil,formationStr,25)
    formationItem:setAnchorPoint(ccp(0.5,0.5))
    formationItem:setPosition(G_VisibleSizeWidth*3/4-25,60)
    formationItem:setScale(0.85)

    local allMenu = CCMenu:createWithItem(scheduleItem)
    allMenu:addChild(infoItem)
    allMenu:addChild(teamInfoItem)
    allMenu:addChild(formationItem)
    allMenu:setPosition(0,0)
    allMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.topLayer:addChild(allMenu)
end

--设置对话框里的tableView
function oceanExpeditionWaitBattleDialog:initTableView()
    self:initContent()

    local function refreshListener(event,data)
        if self.bgLayer~=nil and self.bgLayer:isVisible()==true then
            self:initContent()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("oe.waitBattle.refresh",refreshListener)
end

function oceanExpeditionWaitBattleDialog:dispose()
    eventDispatcher:removeEventListener("oe.waitBattle.refresh",self.refreshListener)

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/oceanExpedition/oceanExpeditionBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/oceanExpedition/oceanExpeditionBattleImage.pvr.ccz")
end


    
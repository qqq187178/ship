-- 天梯排行榜
ladderDialog = commonDialog:new()
function ladderDialog:new()
    local  nc = {}
    setmetatable(nc,self)
    self.__index=self
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/localWar/localWar.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ladder/ladderCommon.plist")
    return nc
end

--初始化对话框面板
function ladderDialog:initTableView( )
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-35))
    self.panelLineBg:setContentSize(CCSizeMake(620,G_VisibleSize.height-100))


    local seasonTitleSp = CCSprite:createWithSpriteFrameName("ladder_title_bg.png")
    seasonTitleSp:setAnchorPoint(ccp(0.5,0.5))
    seasonTitleSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-125))
    self.bgLayer:addChild(seasonTitleSp)

    local seasonTitleLb=GetTTFLabelWrap(ladderVoApi:getServerWarSeasonTitle(),22,CCSizeMake(self.bgLayer:getContentSize().width-60,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
    seasonTitleLb:setAnchorPoint(ccp(0.5,0.5))
    seasonTitleLb:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-125))
    self.bgLayer:addChild(seasonTitleLb)

    if self.closeBtn then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)    
        if(self.flameTb)then
            for k,v in pairs(self.flameTb) do
                v:removeFromParentAndCleanup(true)
            end
            self.flameTb=nil
        end
        return self:close()
    end
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
    local closeBtnItem = GetButtonItem(btnPic1,btnPic2,btnPic2,close,nil,nil,nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    -- 帮助按钮
    local function helpHandler(tag,object)
        PlayEffect(audioCfg.mouseClick)
        ladderVoApi:openLadderHelpDialog(self.layerNum+1)
    end

    local helpBtn = GetButtonItem("ladder_help_btn.png","ladder_help_btn_down.png","ladder_help_btn_down.png",helpHandler,nil,nil,0)
    helpBtn:setAnchorPoint(ccp(1,0.5))
    helpBtn:setScale(56/helpBtn:getContentSize().height)
    local helpBtnMenu=CCMenu:createWithItem(helpBtn)
    helpBtnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    helpBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width-20, self.bgLayer:getContentSize().height-125))
    self.bgLayer:addChild(helpBtnMenu,1)

    local pokerStartY = seasonTitleLb:getPositionY()-30
    local pokerH = pokerStartY-140

    self:initMainUI(pokerStartY,pokerH)
    self:initAllButton()
end

function ladderDialog:initMainUI(pokerStartY,pokerH)
    local bgH = pokerH/2-20
    local bgW = self.bgLayer:getContentSize().width/2-30
    local pokerScaleY = 0.95
    if G_isIphone5()==true or G_isIphoneX()==true then
        pokerScaleY=1.1
    end
    self.warlist=ladderVoApi:getAllServerWarList()
    local index = 0
    local capInSet = CCRect(20, 20, 10, 10)

    local diffY = 25
    if G_isIphone5()==true or G_isIphoneX()==true then
        diffY = 0
    end
    for k,v in pairs(self.warlist) do
        local temX = (bgW+10)*math.floor(index%2)+bgW/2+25
        local temY = pokerStartY-bgH/2-(bgH+10+diffY)*math.floor(index/2)-10
        index=index+1
        -- 点击大按钮，进入对应的跨服战
        local function clickPokerHandler()
            if v.flag>0 and v.flag<3 then
                if k==1 then
                    serverWarPersonalVoApi:showMainDialog(self.layerNum+1)
                elseif k==2 then
                    serverWarTeamVoApi:showMainDialog(self.layerNum+1)
                elseif k==3 then
                    worldWarVoApi:showMainDialog(self.layerNum+1)
                else
                    if playerVoApi:getPlayerLevel()<serverWarLocalCfg.limitLevel then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("local_war_level_limit",{serverWarLocalCfg.limitLevel}),30)
                        do return end
                    end
                    if(SocketHandler2==nil)then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("socket2notSupport"),true,self.layerNum+1)
                        do return end
                    end
                    local selfAlliance=allianceVoApi:getSelfAlliance()
                    if selfAlliance and selfAlliance.aid then
                        local function getInitDataCallback()
                            local function getApplyDataCallback()
                                require "luascript/script/game/gamemodel/serverWarLocal/serverWarLocalVoApi"
                                serverWarLocalVoApi:showMainDialog(self.layerNum+1)
                                if serverWarLocalVoApi:checkStatus()>=30 and serverWarLocalVoApi:getFunds()>0 then
                                    serverWarLocalVoApi:extractFunds(self.layerNum+2)
                                end
                            end
                            serverWarLocalVoApi:getApplyData(getApplyDataCallback)
                        end
                        serverWarLocalVoApi:getInitData(getInitDataCallback)
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverWarLocal_no_alliance_tip"),30)
                    end
                end
            end
        end
        local pokerBg = LuaCCSprite:createWithSpriteFrameName("ladder_cell_bg.png",clickPokerHandler)
        pokerBg:setTouchPriority(-(self.layerNum-1)*20-2)
        pokerBg:setPosition(ccp(temX,temY))
        self.bgLayer:addChild(pokerBg)
        pokerBg:setTag(index)
        pokerBg:setScaleY(pokerScaleY)
        if v.flag==2 then
            self:addFlameBorder(pokerBg,pokerScaleY)
        end

        local iconSp
        -- 中间图片，如果未开启，置灰
        if v.flag>0 and v.flag<3 then
            iconSp = CCSprite:create(v.pic)
        else
            iconSp = GraySprite:create(v.pic)
        end
        iconSp:setPosition(ccp(pokerBg:getContentSize().width/2,pokerBg:getContentSize().height/2+3))
        pokerBg:addChild(iconSp)

        local subTitleLb=GetTTFLabelWrap(v.title,20,CCSizeMake(bgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-bold")
        subTitleLb:setPosition(ccp(bgW/2,pokerBg:getContentSize().height-29))
        pokerBg:addChild(subTitleLb)
        subTitleLb:setScaleY(1/pokerScaleY)

        local descLb=GetTTFLabelWrap(v.state,20,CCSizeMake(bgW-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        descLb:setPosition(ccp(bgW/2,30))
        pokerBg:addChild(descLb)
        descLb:setColor(v.stateColor)
        descLb:setScaleY(1/pokerScaleY)
        self["descLb"..index]=descLb

        -- 点击info按钮，进入大战详情
        local function clickInfoHandler()
            ladderVoApi:openVsDialog(v.id,k,self.layerNum+1)
        end
        local infoItem = GetButtonItem("ladder_info_btn.png","ladder_info_btn_down.png","ladder_info_btn_down.png",clickInfoHandler,2)
        infoItem:setPosition(ccp(pokerBg:getContentSize().width-infoItem:getContentSize().width/2-9,pokerBg:getContentSize().height-45-infoItem:getContentSize().height/2-4))
        infoItem:setScaleY(1/pokerScaleY)

        local btnMenu = CCMenu:createWithItem(infoItem)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        btnMenu:setPosition(ccp(0,0))
        pokerBg:addChild(btnMenu)
    end
end

function ladderDialog:addFlameBorder(pokerIcon,scaleY)
    local posY=pokerIcon:getPositionY()
    local posX=pokerIcon:getPositionX()
    local picWidth=pokerIcon:getContentSize().width
    local picHeight=pokerIcon:getContentSize().height
    local borderFlame1 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
    borderFlame1:setPositionType(kCCPositionTypeGrouped)
    borderFlame1:setPosition(ccp(picWidth/2,picHeight-8))
    borderFlame1:setScaleX(0.7)
    pokerIcon:addChild(borderFlame1,1)
    local borderFlame2 = CCParticleSystemQuad:create("worldWar/fireBorder.plist")
    borderFlame2:setPositionType(kCCPositionTypeGrouped)
    borderFlame2:setPosition(ccp(picWidth/2,0))
    borderFlame2:setScaleX(0.7)
    pokerIcon:addChild(borderFlame2,1)
    local borderFlame3 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
    borderFlame3:setPositionType(kCCPositionTypeGrouped)
    borderFlame3:setPosition(ccp(0,picHeight/2-5))
    borderFlame3:setScaleY(0.85)
    pokerIcon:addChild(borderFlame3,1)
    local borderFlame4 = CCParticleSystemQuad:create("worldWar/fireBorderVertical.plist")
    borderFlame4:setPositionType(kCCPositionTypeGrouped)
    borderFlame4:setPosition(ccp(picWidth,picHeight/2-5))
    borderFlame4:setScaleY(0.85)
    pokerIcon:addChild(borderFlame4,1)
    self.flameTb={borderFlame1,borderFlame2,borderFlame3,borderFlame4}
end

function ladderDialog:initAllButton()
    local function clickBtnHandler(tag,object)
        if tag==20 then
            ladderVoApi:openHOFDialog(self.layerNum+1)
        elseif tag==21 then
            ladderVoApi:openLadderRankDialog(self.layerNum+1)
        elseif tag==22 then
            ladderVoApi:openLadderShopDialog(self.layerNum+1)
        elseif tag==23 then
            self:close() 
        end
    end
    local btnMenu = CCMenu:create()
    local hallOfFameBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",clickBtnHandler,2,getlocal("hallOfFame"),24)
    hallOfFameBtn:setScale(0.8)
    btnMenu:addChild(hallOfFameBtn)
    hallOfFameBtn:setTag(20)
    local rankBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",clickBtnHandler,2,getlocal("rank",{canSweepNum}),24,11)
    btnMenu:addChild(rankBtn)
    rankBtn:setTag(21)
    rankBtn:setScale(0.8)
    local marketBtn= GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",clickBtnHandler,2,getlocal("market"),24,11)
    btnMenu:addChild(marketBtn)
    marketBtn:setTag(22)
    marketBtn:setScale(0.8)
    local backItem = GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",clickBtnHandler,2,getlocal("coverFleetBack"),24,11)
    btnMenu:addChild(backItem)
    backItem:setTag(23)
    backItem:setScale(0.8)

    btnMenu:alignItemsHorizontallyWithPadding(25)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu)
    btnMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2,68))
end

function ladderDialog:tick()
    self.warlist=ladderVoApi:getAllServerWarList()
    local index = 0
    for k,v in pairs(self.warlist) do
        index=index+1
        if self["descLb"..index] then
            self["descLb"..index]:setString(v.state)
            self["descLb"..index]:setColor(v.stateColor)
        end
    end
end

function ladderDialog:dispose()
    if self and self.bgLayer then
          self.bgLayer:removeFromParentAndCleanup(true)
          self.bgLayer=nil
      end
    self = nil

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/localWar/localWar.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/localWar/localWar.png")

end
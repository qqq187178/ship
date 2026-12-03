dimensionalWarDialog=commonDialog:new()

function dimensionalWarDialog:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerNum=layerNum
    nc.signBtn=nil
    nc.battleBtn=nil
    nc.statusLb=nil
    nc.signupCDLb=nil
    nc.cdTime1Lb=nil
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("serverWar/serverWar2.plist")
    return nc
end

--设置对话框里的tableView
function dimensionalWarDialog:initTableView()
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height/2-30))
    self.panelLineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-30,G_VisibleSize.height-105))

    self:initUI()
    self:initBtn()
    self:tick()
end

function dimensionalWarDialog:initUI()
    local posy=self.bgLayer:getContentSize().height-100
    local strSize2 = 21
    if G_getCurChoseLanguage() =="cn" or G_getCurChoseLanguage() =="ko" or G_getCurChoseLanguage() =="ja" or G_getCurChoseLanguage() =="tw" then
        strSize2 =25
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mapSp=CCSprite:create("public/dimensionalWar/dimenWarMap.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local scalex=(G_VisibleSizeWidth-80)/mapSp:getContentSize().width
    local scaley=scalex
    mapSp:setScaleX(scalex)
    mapSp:setScaleY(scaley)
    mapSp:setPosition(ccp(G_VisibleSizeWidth/2,posy-mapSp:getContentSize().height/2*scaley))
    self.bgLayer:addChild(mapSp)

    local kuangBg=LuaCCScale9Sprite:createWithSpriteFrameName("heroHead1.png",CCRect(50, 50, 10, 10),function ()end)
    kuangBg:setAnchorPoint(ccp(0.5,0.5))
    kuangBg:setContentSize(CCSizeMake(mapSp:getContentSize().width+20,mapSp:getContentSize().height+20))
    mapSp:addChild(kuangBg)
    kuangBg:setPosition(getCenterPoint(mapSp))

    local status,statusStr,cdTime=dimensionalWarVoApi:getStatus()
    self.statusLb=GetTTFLabelWrap(statusStr,G_t4,CCSizeMake(580,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    -- self.statusLb:setColor(G_ColorYellowPro)

    local function touch(hd,fn,idx)
    end
    local tempLb=GetTTFLabel(statusStr,G_t4)
    local wwidth=tempLb:getContentSize().width+100
    if wwidth>580 then
        wwidth=580
    end
    local statusBg =LuaCCScale9Sprite:createWithSpriteFrameName("dwLabelBg.png",CCRect(47, 16, 2, 1),touch)
    statusBg:setContentSize(CCSizeMake(wwidth,38))
    statusBg:ignoreAnchorPointForPosition(false)
    statusBg:setAnchorPoint(ccp(0.5,0.5))
    statusBg:setIsSallow(false)
    statusBg:setTouchPriority(-(self.layerNum-1)*20-1)
    statusBg:setPosition(ccp(G_VisibleSizeWidth/2,posy-20))
    self.bgLayer:addChild(statusBg,1)
    statusBg:addChild(self.statusLb)
    self.statusLb:setPosition(getCenterPoint(statusBg))

    local spacey=20
    local pox=90
    local function openEvent(tag,object)                            
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        dimensionalWarVoApi:showEventDialog(self.layerNum+1)
    end
    local eventItem=GetButtonItem("dwBtn_event.png","dwBtn_event_down.png","dwBtn_event_down.png",openEvent,nil,nil,nil)
    eventItem:setAnchorPoint(ccp(0.5,0.5))
    local eventMenu=CCMenu:createWithItem(eventItem)
    eventMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    eventMenu:setPosition(ccp(pox,posy-mapSp:getContentSize().height*scaley+70+spacey))
    self.bgLayer:addChild(eventMenu,5)
    local lbSp1=CCSprite:createWithSpriteFrameName("dwLabelBg.png")
    lbSp1:setPosition(ccp(pox+5,posy-mapSp:getContentSize().height*scaley+20+spacey))
    lbSp1:setScaleX(120/lbSp1:getContentSize().width)
    lbSp1:setScaleY(35/lbSp1:getContentSize().height)
    self.bgLayer:addChild(lbSp1,5)
    local eventLb=GetTTFLabel(getlocal("alliance_event_event"),G_t4)
    eventLb:setPosition(ccp(pox,posy-mapSp:getContentSize().height*scaley+20+spacey))
    -- eventLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(eventLb,6)

    local function openInfor(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        dimensionalWarVoApi:showInforDialog(self.layerNum+1)
    end
    local inforItem=GetButtonItem("dwBtn_info.png","dwBtn_info_down.png","dwBtn_info_down.png",openInfor,nil,nil,nil)
    inforItem:setAnchorPoint(ccp(0.5,0.5))
    local inforMenu=CCMenu:createWithItem(inforItem)
    inforMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    inforMenu:setPosition(ccp(G_VisibleSizeWidth-pox,posy-mapSp:getContentSize().height*scaley+70+spacey))
    self.bgLayer:addChild(inforMenu,5)
    local lbSp2=CCSprite:createWithSpriteFrameName("dwLabelBg.png")
    lbSp2:setPosition(ccp(G_VisibleSizeWidth-pox+5,posy-mapSp:getContentSize().height*scaley+20+spacey))
    lbSp2:setScaleX(120/lbSp2:getContentSize().width)
    lbSp2:setScaleY(35/lbSp2:getContentSize().height)
    self.bgLayer:addChild(lbSp2,5)

    local inforLb=GetTTFLabelWrap(getlocal("serverWarLocal_information"),G_t4,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    inforLb:setPosition(ccp(G_VisibleSizeWidth-pox,posy-mapSp:getContentSize().height*scaley+20+spacey))
    -- inforLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(inforLb,6)
    
    local centerX = self.bgLayer:getContentSize().width/2
    local hhei=posy-mapSp:getContentSize().height*scaley-120

    posy=posy-mapSp:getContentSize().height*scaley-hhei/10*1
    self.signupCDLb=GetTTFLabel(getlocal("dimensionalWar_signup_cd"),G_t4)
    local signupCDBg =LuaCCScale9Sprite:createWithSpriteFrameName("dwLabelBg.png",CCRect(47, 16, 2, 1),touch)
    signupCDBg:setContentSize(CCSizeMake(self.signupCDLb:getContentSize().width + 70,self.signupCDLb:getContentSize().height + 10))
    signupCDBg:setAnchorPoint(ccp(0.5,0.5))
    signupCDBg:setPosition(centerX,posy)
    self.bgLayer:addChild(signupCDBg)

    self.signupCDLb:setAnchorPoint(ccp(0.5,0.5))
    self.signupCDLb:setPosition(getCenterPoint(signupCDBg))
    signupCDBg:addChild(self.signupCDLb)
    
    posy=posy-hhei/10*1
    self.cdTime1Lb=GetTTFLabel(G_getTimeStr(cdTime),G_t11)
    self.cdTime1Lb:setAnchorPoint(ccp(0.5,0.5))
    -- self.cdTime1Lb:setColor(G_ColorGreen)
    self.cdTime1Lb:setPosition(ccp(centerX,posy))
    self.bgLayer:addChild(self.cdTime1Lb,2)

    posy=posy-hhei/10*1
    local battleTimeLb=GetTTFLabel(getlocal("serverwar_battleTime"),G_t4)
    local battleTimeBg =LuaCCScale9Sprite:createWithSpriteFrameName("dwLabelBg.png",CCRect(47, 16, 2, 1),touch)
    battleTimeBg:setContentSize(CCSizeMake(battleTimeLb:getContentSize().width + 70,battleTimeLb:getContentSize().height + 10))
    battleTimeBg:setAnchorPoint(ccp(0.5,0.5))
    battleTimeBg:setPosition(centerX,posy)
    self.bgLayer:addChild(battleTimeBg)

    
    battleTimeLb:setAnchorPoint(ccp(0.5,0.5))
    battleTimeLb:setPosition(getCenterPoint(battleTimeBg))
    battleTimeBg:addChild(battleTimeLb)

    posy=posy-hhei/10*1
    local cdTime2Lb=GetTTFLabel(G_getDataTimeStr(dimensionalWarVoApi:getBattleTime()),G_t11)
    cdTime2Lb:setAnchorPoint(ccp(0.5,0.5))
    -- cdTime2Lb:setColor(G_ColorGreen)
    cdTime2Lb:setPosition(ccp(centerX,posy))
    self.bgLayer:addChild(cdTime2Lb,2)

    posy=posy-hhei/10*1
    local capInSet = CCRect(42, 26, 10, 10)
    local function cellClick(hd,fn,idx)
    end
    local serverTxtSp=CCSprite:createWithSpriteFrameName("dwDesBg.png")
    serverTxtSp:setPosition(ccp(G_VisibleSizeWidth/2,posy-(hhei/10*5)/2))
    self.bgLayer:addChild(serverTxtSp,2)

    local tabelLb = G_LabelTableView(CCSizeMake(serverTxtSp:getContentSize().width-50,serverTxtSp:getContentSize().height-20),getlocal("dimensionalWar_desc"),G_t5,kCCTextAlignmentLeft)
    tabelLb:setPosition(ccp(25,10))
    tabelLb:setAnchorPoint(ccp(0,0))
    tabelLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tabelLb:setMaxDisToBottomOrTop(150)
    serverTxtSp:addChild(tabelLb,5)
end
function dimensionalWarDialog:initBtn()
    local function openShop(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function callback()
            dimensionalWarVoApi:showShopDialog(self.layerNum+1)
        end
        dimensionalWarVoApi:getShopInfo(callback)
    end
    local shopItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",openShop,nil,getlocal("acMayDay_tab2_title"),G_t8,11)
    shopItem:setAnchorPoint(ccp(0,1))
    local shopMenu=CCMenu:createWithItem(shopItem)
    shopMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    shopMenu:setPosition(ccp(100,100))
    self.bgLayer:addChild(shopMenu,5)

    local function signupHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        dimensionalWarVoApi:showSignDialog(self.layerNum+1)
    end
    self.signBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",signupHandler,nil,getlocal("allianceWar_sign"),G_t8,12)
    self.signBtn:setAnchorPoint(ccp(1,1))
    local signMenu=CCMenu:createWithItem(self.signBtn)
    signMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    signMenu:setPosition(ccp(G_VisibleSizeWidth-100,100))
    self.bgLayer:addChild(signMenu,5)

    local function battleHandler(tag,object)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if dimensionalWarVoApi:isHadApply()==true then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dimensionalWar_not_sign_up"),30)
            do return end
        end
        dimensionalWarFightVoApi:showMap(self.layerNum+1)
    end
    self.battleBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",battleHandler,nil,getlocal("allianceWar_enter"),G_t8,13)
    self.battleBtn:setAnchorPoint(ccp(1,1))
    local battleMenu=CCMenu:createWithItem(self.battleBtn)
    battleMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    battleMenu:setPosition(ccp(G_VisibleSizeWidth-100,100))
    self.bgLayer:addChild(battleMenu,5)
    self:tick()
end

function dimensionalWarDialog:tick()
    local status,statusStr,cdTime=dimensionalWarVoApi:getStatus()
    if self.statusLb then
        self.statusLb:setString(statusStr)
    end
    if self.cdTime1Lb then
        self.cdTime1Lb:setString(G_getTimeStr(cdTime))
    end
    if self.signBtn and self.battleBtn then
        if status==0 then
            self.signBtn:setVisible(true)
            self.signBtn:setEnabled(true)
            self.battleBtn:setVisible(false)
            self.battleBtn:setEnabled(false)
            local lb=tolua.cast(self.signBtn:getChildByTag(12),"CCLabelTTF")
            if lb and dimensionalWarVoApi:isHadApply()==true then
                lb:setString(getlocal("dimensionalWar_has_signup"))
            else
                lb:setString(getlocal("allianceWar_sign"))
            end
            if self.signupCDLb then
                self.signupCDLb:setString(getlocal("allianceWar2_signup_end"))
            end
        elseif status>=10 and status<20 then
            self.signBtn:setVisible(false)
            self.signBtn:setEnabled(false)
            self.battleBtn:setVisible(true)
            self.battleBtn:setEnabled(true)
            if self.signupCDLb then
                self.signupCDLb:setString(getlocal("dimensionalWar_signup_cd"))
            end
        else
            if dimensionalWarVoApi:battleEndIsShowBtn()==true then
                self.signBtn:setVisible(false)
                self.signBtn:setEnabled(false)
                self.battleBtn:setVisible(true)
                self.battleBtn:setEnabled(true)
            else
                self.signBtn:setVisible(true)
                self.signBtn:setEnabled(false)
                self.battleBtn:setVisible(false)
                self.battleBtn:setEnabled(false)
            end
            if self.signupCDLb then
                self.signupCDLb:setString(getlocal("dimensionalWar_signup_cd"))
            end
        end
    end
end

function dimensionalWarDialog:dispose()

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("serverWar/serverWar2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("serverWar/serverWar2.pvr.ccz")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroImage.pvr.ccz")
    self.signBtn=nil
    self.battleBtn=nil
    self.statusLb=nil
    self.signupCDLb=nil
    self.cdTime1Lb=nil
    heroVoApi:clearTroops()
end
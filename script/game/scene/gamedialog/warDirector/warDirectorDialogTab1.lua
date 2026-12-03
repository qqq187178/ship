-- 战争指挥部 第1页
warDirectorDialogTab1={}

function warDirectorDialogTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    spriteController:addPlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:addTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

    spriteController:addPlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")

    spriteController:addPlist("public/miniGame/miniGameImage.plist")
    spriteController:addTexture("public/miniGame/miniGameImage.pvr.ccz")

    spriteController:addPlist("public/serverCompetition/serverCompetitionImage.plist")
    spriteController:addTexture("public/serverCompetition/serverCompetitionImage.pvr.ccz")

    spriteController:addPlist("public/oceanExpedition/oceanExpeditionImage.plist")
    spriteController:addTexture("public/oceanExpedition/oceanExpeditionImage.pvr.ccz")
    
	return nc
end

function warDirectorDialogTab1:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil

    spriteController:removePlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

    spriteController:removePlist("public/allianceDomain/allianceDomainMiniMap.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainMiniMap.pvr.ccz")

    spriteController:removePlist("public/miniGame/miniGameImage.plist")
    spriteController:removeTexture("public/miniGame/miniGameImage.pvr.ccz")

    spriteController:addPlist("public/oceanExpedition/oceanExpeditionImage.plist")
    spriteController:addTexture("public/oceanExpedition/oceanExpeditionImage.pvr.ccz")

    spriteController:removePlist("public/oceanExpedition/oceanExpeditionImage.plist")
    spriteController:removeTexture("public/oceanExpedition/oceanExpeditionImage.pvr.ccz")

    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function warDirectorDialogTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
	self.layerNum=layerNum
	self.parent=parent

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/warDirector/warDirect_buildBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth/2, G_VisibleSizeHeight-83)
    self.bgLayer:addChild(topBg)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("warDirect_indexInfo1"),
            getlocal("warDirect_indexInfo2"),
            getlocal("warDirect_indexInfo3"),
            getlocal("warDirect_indexInfo4"),
            getlocal("warDirect_indexInfo5"),
            getlocal("warDirect_indexInfo6"),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-50,G_VisibleSizeHeight-225)

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,5)

    self:initContent()

	return self.bgLayer
end

function warDirectorDialogTab1:initContent()

    if self.contentBg~=nil then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    self.contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.contentBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg,1)

    local buildIconSp = CCSprite:createWithSpriteFrameName("warDirector_build.png")
    buildIconSp:setAnchorPoint(ccp(0.5,1))
    buildIconSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-230)
    buildIconSp:setScale(G_is5x(135,95)/buildIconSp:getContentSize().height)
    self.contentBg:addChild(buildIconSp)

    local buildTopSp = CCSprite:createWithSpriteFrameName("warDirect_actionA_0.png")
    buildTopSp:setAnchorPoint(ccp(0.5,0.5))
    buildTopSp:setPosition(buildIconSp:getContentSize().width/2,buildIconSp:getContentSize().height/2+95)
    buildIconSp:addChild(buildTopSp)

    local buildLv = warDirectorVoApi:getBuildLevel()
    local buildLvStr = G_LV()..buildLv
    if warDirectorVoApi:checkBuildLevelMax()==true then
        buildLvStr = buildLvStr.." ("..getlocal("donatePointMax")..")"
    end
    local buildLvLb = GetTTFLabelWrap(buildLvStr,G_t5,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    buildLvLb:setAnchorPoint(ccp(0.5,1))
    buildLvLb:setPosition(buildIconSp:getPositionX(),buildIconSp:getPositionY()-buildIconSp:getContentSize().height*buildIconSp:getScale()-10)
    self.contentBg:addChild(buildLvLb)

    -- 属性数据 背景
    local blackBg = LuaCCScale9Sprite:createWithSpriteFrameName("seMaster_panelBg.png",CCRect(54, 54, 2, 2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(G_VisibleSizeWidth-50,230))
    blackBg:setPosition(G_VisibleSizeWidth/2,buildLvLb:getPositionY()-buildLvLb:getContentSize().height-30)
    self.contentBg:addChild(blackBg)

    local attTitleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
    attTitleBg:setAnchorPoint(ccp(0.5,1))
    attTitleBg:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height)
    blackBg:addChild(attTitleBg)

    local fleetAttLb = GetTTFLabelWrap(getlocal("allianceDomain_main_add"),G_t5,CCSizeMake(blackBg:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    fleetAttLb:setAnchorPoint(ccp(0.5,1))
    fleetAttLb:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height-5)
    blackBg:addChild(fleetAttLb)

    if buildLv>0 then
        local sysAttTb = warDirectorVoApi:getSystemAddAtt()
        local attPosY = blackBg:getContentSize().height - G_is5x(50,40)
        for k,v in pairs(sysAttTb) do
            -- print("sysAttTb",v[1],getlocal("superEquip_attUp_"..v[1]))
            local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(20,16),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            attNameLb:setAnchorPoint(ccp(0,1))
            attNameLb:setPosition(((k+1)%2)*blackBg:getContentSize().width/2,attPosY)
            attNameLb:setColor(G_subTitleColor)
            blackBg:addChild(attNameLb)

            local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(20,16))
            attValueLb:setAnchorPoint(ccp(0,0.5))
            attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY()-attNameLb:getContentSize().height/2)
            if v[2] and v[2]>0 then
                attValueLb:setColor(G_ColorEquipGreen)
            end
            blackBg:addChild(attValueLb)

            if k%2==0 then
                attPosY = attPosY - attNameLb:getContentSize().height - G_is5x(15,5)
            end
        end
    else
        local unlockPromptLb = GetTTFLabelWrap(getlocal("warDirect_unlockBuild"),G_t16,CCSizeMake(G_VisibleSizeWidth-250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        unlockPromptLb:setAnchorPoint(ccp(0.5,0.5))
        unlockPromptLb:setPosition(blackBg:getContentSize().width/2,blackBg:getContentSize().height/2)
        blackBg:addChild(unlockPromptLb)
    end

    local function upgradeHandler()
        PlayEffect(audioCfg.mouseClick)
        if warDirectorVoApi:getBuildLevel()>0 then
            local function upgradeCallBack()
                self:initContent()
                eventDispatcher:dispatchEvent("warDirector.skill.refresh")
            end
            warDirectorVoApi:showUpgradeSmallDialog(self.layerNum+1,self,upgradeCallBack)
        else
            local function unlockCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if self.bgLayer then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        self:initContent()
                    end
                end
            end
            socketHelper:warDirectorBuildUnlock(unlockCallBack)
        end
    end
    local btnStr = getlocal("skill_lock_btn2")
    if warDirectorVoApi:checkBuildLevelMax()==true then
        btnStr = getlocal("alliance_lvmax")
    elseif buildLv>0 then
        btnStr = getlocal("upgradeBuild")
    end
    local btnPic = "BtnCancleSmall.png"
    local btnPicDown = "BtnCancleSmall_Down.png"
    if warDirectorVoApi:checkBuildCanUpgrade()==true then
        btnPic = "BtnRechargeSmall.png"
        btnPicDown = "BtnRechargeSmall_Down.png"
    end
    local upgradeItem=GetButtonItem(btnPic,btnPicDown,btnPicDown,upgradeHandler,nil,btnStr,G_getLS(25,16))
    upgradeItem:setAnchorPoint(ccp(0.5,0.5))
    upgradeItem:setPosition(G_VisibleSizeWidth/2,blackBg:getPositionY()-blackBg:getContentSize().height-G_is5x(55,0))
    if warDirectorVoApi:checkBuildLevelMax()==true then
        upgradeItem:setEnabled(false)
    end
    if G_is5x(100,200)==200 then
        upgradeItem:setScale(0.8)
    end

    local btnMenu=CCMenu:createWithItem(upgradeItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    self.contentBg:addChild(btnMenu,2)

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,1))
    line:setPosition(G_VisibleSizeWidth/2,upgradeItem:getPositionY()-upgradeItem:getContentSize().height*upgradeItem:getScale()/2-G_is5x(15,2))
    self.contentBg:addChild(line,3)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth/2,line:getPositionY()-line:getContentSize().height)
    topBg:setScale(topBg:getPositionY()/topBg:getContentSize().height)
    self.contentBg:addChild(topBg,1)
    
    local function getDescStr(idx1,idx2)
        local param = {}
        if idx2==2 then
            if idx1==1 then
                param = {warDirectorVoApi:getChallengeTimes()}
            else
                local num1,num2 = warDirectorVoApi:getTaskCompleteAndMax()
                param = {num1,num2}
            end
        end
        return getlocal("warDirect_tab1BottomDesc"..idx1..idx2,param)
    end
    local layerTb = {}
    local tabItemTb = {}
    local selectTabIdx = 1
    local function clickTab(tag)
        PlayEffect(audioCfg.mouseClick)
        if warDirectorVoApi:checkSystemUnlock()==false then
            do return end
        end
        for k,v in pairs(tabItemTb) do
            if v:getTag()==tag then
                v:setEnabled(false)
                selectTabIdx=tag
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            else
                v:setEnabled(true)
                local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
            for k,v in pairs(layerTb) do
                if k==tag then
                    v:setVisible(true)
                else
                    v:setVisible(false)
                end
            end
            if tag==2 then
                local pointSp = tolua.cast(v:getChildByTag(1012),"CCSprite")
                if pointSp then
                    pointSp:removeFromParentAndCleanup(true)
                    pointSp = nil
                end
            end
        end
    end
    local picName,picNameDown = "aD_btn2.png","aD_btn2Down.png"
    for k=1,2 do
        local tabItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
        tabItem:setAnchorPoint(ccp(0,1))
        tabItem:setPosition((k-1)*G_VisibleSizeWidth/2,line:getPositionY()-line:getContentSize().height)
        tabItem:registerScriptTapHandler(clickTab)
        local tabScaleX = (G_VisibleSizeWidth/2)/tabItem:getContentSize().width
        tabItem:setScaleX(tabScaleX)
        btnMenu:addChild(tabItem)
        tabItem:setTag(k)
        tabItemTb[k] = tabItem
        if k==selectTabIdx then
            tabItem:setEnabled(false)
        end
        local lb=GetTTFLabelWrap(getlocal("warDirect_tab1BottomTab"..k),G_getLS(22,18),CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabItem))
        tabItem:addChild(lb,1)
        lb:setScaleX(1/tabScaleX)
        lb:setTag(31)
        if k~=selectTabIdx then
            lb:setColor(G_tabTitleColorUnselected)
        else
            lb:setColor(G_tabTitleColorSelected)
        end

        if k==2 and warDirectorVoApi:checkDailyTaskCanReward()==true then
            local redPointSp = CCSprite:createWithSpriteFrameName("newNumBg.png")
            redPointSp:setAnchorPoint(ccp(1,1))
            redPointSp:setPosition(tabItem:getContentSize().width-10,tabItem:getContentSize().height-10)
            redPointSp:setTag(1012)
            redPointSp:setScaleX(1/tabScaleX)
            tabItem:addChild(redPointSp)
        end

        local layerPic = "serverCompete_cell_other.png"
        if k==2 then
            layerPic = "serverCompete_cell_my.png"
        end
        local layerBg = LuaCCScale9Sprite:createWithSpriteFrameName(layerPic,CCRect(45, 45, 10, 10),function()end)
        layerBg:setAnchorPoint(ccp(0.5,1))
        layerBg:setContentSize(CCSize(G_VisibleSizeWidth-30,G_is5x(145,135)))
        layerBg:setPosition(G_VisibleSizeWidth/2,tabItem:getPositionY()-tabItem:getContentSize().height-15)
        self.contentBg:addChild(layerBg,2)
        layerTb[k] = layerBg
        if k~=1 then
            layerBg:setVisible(false)
        end
        
        local posY = layerBg:getContentSize().height-20
        for idx=1,2 do
            local descLb = GetTTFLabelWrap(getDescStr(k,idx),G_t5,CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            descLb:setAnchorPoint(ccp(0,1))
            descLb:setPosition(20,posY)
            layerBg:addChild(descLb,2)

            posY = posY - descLb:getContentSize().height - 25
        end
    end

    local function gotoHandler()
        PlayEffect(audioCfg.mouseClick)
        if warDirectorVoApi:checkSystemUnlock()==false then
            do return end
        end
        if selectTabIdx==1 then
            warDirectorVoApi:showChallengeDialog(self.layerNum+1)
        else
            warDirectorVoApi:showDailyTaskDialog(self.layerNum+1)
        end
    end
    local gotoItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",gotoHandler,nil,getlocal("allianceWar_enter"),G_getLS(25,18))
    gotoItem:setAnchorPoint(ccp(0.5,0.5))
    gotoItem:setPosition(G_VisibleSizeWidth/2,G_is5x(80,50))
    if G_is5x(100,200)==200 then
        gotoItem:setScale(0.8)
    end
    btnMenu:addChild(gotoItem)
end



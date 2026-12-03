
-- 跨服军演 对手部队信息
crossDrillOtherTroopInfoSD=smallDialog:new()
function crossDrillOtherTroopInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 630
    nc.dialogHeight = 960

    nc.selectedTabIndex = 0

    return nc
end

function crossDrillOtherTroopInfoSD:init(layerNum,parent,closeCallBack,userInfo,infoType)

    self.layerNum = layerNum
    self.parent = parent
    self.closeCallBack = closeCallBack
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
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
        self:close()
    end
    local closeBtnItem = GetButtonItem6("newUI_closeBtn.png",close)
    closeBtnItem:setPosition(self.dialogWidth-closeBtnItem:getContentSize().width/2-12,self.dialogHeight-closeBtnItem:getContentSize().height/2-10)
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleLb = GetTTFLabel(getlocal("playerRole"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local towerBg=CCSprite:create("public/crossDrill/banner/crossDrill_infoBg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    towerBg:setAnchorPoint(ccp(0.5,1))
    towerBg:setPosition(self.dialogWidth/2,self.dialogHeight-45)
    self.bgLayer:addChild(towerBg)

    local userData = crossDrillVoApi:formatOtherInfoData(userInfo,infoType)

    local params = {}
    params.posX = 60
    params.posY = self.dialogHeight-70
    params.headWidth = 100
    params.parent = self.bgLayer
    params.pic = userData.userHeadPic
    params.border = userData.headBorder
    params.add = userData.headAdd
    G_addPhotoCommon(params)

    local nameLb = GetTTFLabelWrap(crossDrillVoApi:getChallengerName(userData.userNickName,userData.userId,userData.userServerId),G_getLS(20,16),CCSizeMake(300,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0,1))
    nameLb:setPosition(params.posX+params.headWidth+30,params.posY)
    self.bgLayer:addChild(nameLb)

    local powerIcon = CCSprite:createWithSpriteFrameName("crossDrill_fightIcon.png")
    powerIcon:setAnchorPoint(ccp(0,0.5))
    powerIcon:setPosition(nameLb:getPositionX()+10,params.posY-params.headWidth/2)
    powerIcon:setScale(30/powerIcon:getContentSize().height)
    self.bgLayer:addChild(powerIcon)

    local powerLb = GetTTFLabel(FormatNumber(userData.userPower),G_t5)
    powerLb:setAnchorPoint(ccp(0,0.5))
    powerLb:setPosition(powerIcon:getPositionX()+powerIcon:getContentSize().width*powerIcon:getScale()+5,powerIcon:getPositionY())
    self.bgLayer:addChild(powerLb)

    local coinSp = crossDrillVoApi:getCoinSp()
    coinSp:setAnchorPoint(ccp(0,0))
    coinSp:setPosition(powerIcon:getPositionX()-6,params.posY-params.headWidth-12)
    coinSp:setScale(40/coinSp:getContentSize().height)
    self.bgLayer:addChild(coinSp)

    local coinGetLb = GetTTFLabel(crossDrillVoApi:getCoinOutputStr(userData.userRank, userData.coinAddRate),G_t5)
    coinGetLb:setAnchorPoint(ccp(0,0.5))
    coinGetLb:setPosition(coinSp:getPositionX()+coinSp:getContentSize().width*coinSp:getScale()+5,coinSp:getPositionY()+coinSp:getContentSize().height*coinSp:getScale()/2)
    self.bgLayer:addChild(coinGetLb)

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_bkg.png",CCRect(1,1,1,1),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 10,self.dialogHeight-245-10))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight-245))
    self.contentBg:setVisible(false)
    self.bgLayer:addChild(self.contentBg)

    local btnMenu = CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    btnMenu:setPosition(0, 0)
    self.bgLayer:addChild(btnMenu, 3)

    local function refreshTmpTroops(tag)
        local troopType = G_troopType_crossDrill_other1-1+tag
        local troop = crossDrillVoApi:getTroopInfo(troopType)
        heroVoApi:setTroopsByTb(troop.hero)
        AITroopsFleetVoApi:setAITroopsTb(troop.aitroops)
    end

    local layerTb = {}
    local tabItemTb = {}
    local function clickTabHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        refreshTmpTroops(tag)

        for k, v in pairs(tabItemTb) do
            if v:getTag() == tag then
                v:setEnabled(false)
                selectTabIdx = tag
                local tabBtnLabel = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorSelected)
            else
                v:setEnabled(true)
                local tabBtnLabel = tolua.cast(v:getChildByTag(31), "CCLabelTTF")
                tabBtnLabel:setColor(G_tabTitleColorUnselected)
            end
            
            for kk, vv in pairs(layerTb) do
                if kk == tag then
                    vv:setPosition(0,0)
                    vv:setVisible(true)
                else
                    vv:setVisible(false)
                    vv:setPosition(-9999,-9999)
                end
            end
        end
    end

    local tabNum = 3
    local posXTb = G_getIconSequencePosx(2,self.dialogWidth/tabNum-10,self.dialogWidth/2,tabNum)
    local tabPosY = self.contentBg:getPositionY()-5
    local currentShow = {1,1,1}
    local picName, picNameDown = G_getTabPicName(2)
    for tabIdx=1,tabNum do

        local tabItem = CCMenuItemImage:create(picName, picNameDown, picNameDown)
        tabItem:setAnchorPoint(ccp(0.5, 0))
        tabItem:setPosition(posXTb[tabIdx], tabPosY)
        tabItem:registerScriptTapHandler(clickTabHandler)
        btnMenu:addChild(tabItem)
        tabItem:setTag(tabIdx)
        tabItem:setScale(0.8)
        tabItemTb[tabIdx] = tabItem
        
        local lb = GetTTFLabelWrap(getlocal("world_war_sub_title2"..(tabIdx+1)), G_getLS(22, 18), CCSizeMake(tabItem:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        lb:setPosition(getCenterPoint(tabItem))
        lb:setScale(1/tabItem:getScale())
        tabItem:addChild(lb, 1)
        lb:setTag(31)

        local layerHeight = self.contentBg:getContentSize().height-10
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(self.dialogWidth-4,layerHeight))
        layer:setPosition(0,0)
        self.bgLayer:addChild(layer)
        if tabIdx==(self.selectedTabIndex + 1) then
            tabItem:setEnabled(false)
            lb:setColor(G_tabTitleColorSelected)
            layer:setPosition(0,0)
        else
            layer:setPosition(-9999,-9999)
            layer:setVisible(false)
        end
        layerTb[tabIdx] = layer

        local troopType = G_troopType_crossDrill_other1-1+tabIdx
        local troop = crossDrillVoApi:getTroopInfo(troopType)
        local function switchTab(flag)
            currentShow[tabIdx]=flag+1
        end
        G_addSelectTankLayer(troopType,layer,self.layerNum,switchTab,nil,nil,true,layerHeight-55)
        if troop and troop.troops then
            G_updateSelectTankLayer(troopType,layer,self.layerNum,1,troop.troops,troop.hero,troop.equip,troop.plane,troop.equipSkill,troop.aitroops, troop.airship, troop.mecha)
        end
    end

    refreshTmpTroops(1)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function crossDrillOtherTroopInfoSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    G_rj("public/crossDrill/banner/crossDrill_infoBg.png")
end





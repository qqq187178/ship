-- 远洋出征 伟大领袖特权小面板
oceanExpeditionMasterHappySD=smallDialog:new()
function oceanExpeditionMasterHappySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 550    
    return nc
end

function oceanExpeditionMasterHappySD:init(layerNum)

    self.layerNum=layerNum
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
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
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("oceanExpedition_master_btn"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight/2))
    blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-65))
    dialogBg:addChild(blackBg)

    local bgWidth = blackBg:getContentSize().width
    local bgHeight = blackBg:getContentSize().height

    local posX = 25
    local posY = blackBg:getContentSize().height-15

    local descLb = GetTTFLabelWrap(getlocal("oceanExpedition_master_happy_desc"),fontSize,CCSizeMake(bgWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(posX,posY)
    blackBg:addChild(descLb)

    posY = posY - descLb:getContentSize().height - 15

    local buffIdx = 1
    for k,v in pairs(oceanExpeditionCfg.winnerBuff) do
        local buffLb = GetTTFLabelWrap(getlocal("oceanExpedition_master_happy_buff"..buffIdx,{"+"..(v*100).."%%"}),fontSize,CCSizeMake(bgWidth-posX*2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        buffLb:setAnchorPoint(ccp(0,1))
        buffLb:setPosition(posX,posY)
        buffLb:setColor(ccc3(140,221,255))
        blackBg:addChild(buffLb)

        posY = posY - buffLb:getContentSize().height - 15
        buffIdx = buffIdx + 1
    end

    posY = blackBg:getPositionY()-blackBg:getContentSize().height-25

    local tabFlagTb = {}
    for k=1,3 do
        -- 聊天显示称号
        local setLb = GetTTFLabelWrap(getlocal("oceanExpedition_master_set"..k),fontSize,CCSizeMake(bgWidth-posX-20-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        setLb:setAnchorPoint(ccp(0,1))
        setLb:setPosition(posX,posY)
        dialogBg:addChild(setLb)

        local tabBtnItem = nil
        
        local function operateHandler(tag,object)
            PlayEffect(audioCfg.mouseClick,false)
            if tabBtnItem==nil then
                do return end
            end
            local switch=tabFlagTb[tag]
            tabBtnItem:setSelectedIndex(1-switch)
            oceanExpeditionVoApi:setMasterSet(tag,1-switch)
            tabFlagTb[tag] = 1-switch
            local btnLb = tolua.cast(tabBtnItem:getChildByTag(101),"CCLabelTTF")
            if btnLb then
                if tabFlagTb[tag]==1 then
                    btnLb:setString(getlocal("open_setting"))
                else
                    btnLb:setString(getlocal("close_setting"))
                end
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
        end
        local tabBtn=CCMenu:create()
        local switchSp1 = CCSprite:createWithSpriteFrameName("switch-off.png")
        local switchSp2 = CCSprite:createWithSpriteFrameName("switch-off.png")
        local menuItemSp1 = CCMenuItemSprite:create(switchSp1,switchSp2)
        local switchSp3 = CCSprite:createWithSpriteFrameName("switch-on.png")
        local switchSp4 = CCSprite:createWithSpriteFrameName("switch-on.png")
        local menuItemSp2 = CCMenuItemSprite:create(switchSp3,switchSp4)
        tabBtnItem = CCMenuItemToggle:create(menuItemSp1)
        tabBtnItem:addSubItem(menuItemSp2)
        tabBtnItem:setAnchorPoint(ccp(1,0.5))
        tabBtnItem:setPosition(self.dialogWidth-posX,setLb:getPositionY()-setLb:getContentSize().height/2)
        tabBtnItem:registerScriptTapHandler(operateHandler)
        --游戏设置数据
        tabBtnItem:setSelectedIndex(0)
        
        local switchLabel
        local openFlag = oceanExpeditionVoApi:getMasterSet(k)
        if openFlag==true then
            switchLabel=GetTTFLabel(getlocal("open_setting"),G_t8)
            tabBtnItem:setSelectedIndex(1)
            tabFlagTb[k] = 1
        else
            tabBtnItem:setSelectedIndex(0)
            switchLabel=GetTTFLabel(getlocal("close_setting"),G_t10)
            tabFlagTb[k] = 0
        end
        switchLabel:setPosition(getCenterPoint(tabBtnItem))
        switchLabel:setTag(101)
        tabBtnItem:addChild(switchLabel,2)
        tabBtnItem:setScale(0.65)

        -- table.insert(tabItemTb,tabBtnItem)

        tabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(k)
        tabBtn:setPosition(0,0)
        tabBtn:setTouchPriority(-(layerNum-1)*20-3)
        dialogBg:addChild(tabBtn)

        posY = posY - setLb:getContentSize().height - 35
    end

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function oceanExpeditionMasterHappySD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self = nil
end





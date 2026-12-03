-- 每日提示面板，可以勾选当日不再提示按钮
dailyPromptSmallDialog=smallDialog:new()
function dailyPromptSmallDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function dailyPromptSmallDialog:init(layerNum,params,closeCallBack)

    local dialogWidth,dialogHeight = 500,360
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(dialogWidth,dialogHeight))
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    -- 是否勾选
    local selectFlag = false
    local function saveStringHandler()
        if selectFlag==true then
            local zoneId=base.curZoneID
            local uid=playerVoApi:getUid()
            local key=zoneId.."@"..uid.."@dailyPrompt".."@"..params.name
            local valueStr=base.serverTime
            CCUserDefault:sharedUserDefault():setStringForKey(key,valueStr)
            CCUserDefault:sharedUserDefault():flush()
        end
    end

    local function close()
        PlayEffect(audioCfg.mouseClick)
        saveStringHandler()
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(dialogWidth-closeBtnItem:getContentSize().width,dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(params.title or getlocal("dialog_title_prompt"),titleFontSize)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(dialogWidth/2,dialogHeight-23))
    dialogBg:addChild(titleLb)

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end

    local function confirmHandler()
        PlayEffect(audioCfg.mouseClick)
        saveStringHandler()
        self:close()
        if closeCallBack then
            closeCallBack()
        end
    end

    local operateItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",confirmHandler,nil,getlocal("confirm"),23)
    operateItem:setAnchorPoint(ccp(0.5,0.5))
    operateItem:setScale(0.85)
    operateItem:setPosition(ccp(dialogWidth/2,45))

    local checkSp = CCSprite:createWithSpriteFrameName("LegionCheckBtn.png")
    checkSp:setAnchorPoint(ccp(0.5,0.5))
    checkSp:setVisible(selectFlag)
    dialogBg:addChild(checkSp,2)

    local function checkHandler()
        PlayEffect(audioCfg.mouseClick)
        if selectFlag==true then
            selectFlag = false
        else
            selectFlag = true
        end
        if checkSp then
            checkSp:setVisible(selectFlag)
        end
    end

    local checkItem = GetButtonItem("LegionCheckBtnUn.png","LegionCheckBtnUn.png","LegionCheckBtnUn.png",checkHandler,5,nil)
    checkItem:setAnchorPoint(ccp(0.5,0.5))
    checkItem:setPosition(ccp(dialogWidth/3,operateItem:getPositionY()+operateItem:getContentSize().height*0.85/2+15+checkItem:getContentSize().height/2))

    checkSp:setPosition(checkItem:getPositionX(),checkItem:getPositionY())

    local btnMenu=CCMenu:createWithItem(operateItem)
    btnMenu:addChild(checkItem)
    btnMenu:setTouchPriority(-(layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    dialogBg:addChild(btnMenu,1)

    local noPromptLb = GetTTFLabelWrap(getlocal("alienWeapon_not_prompt_day"),fontSize,CCSizeMake(dialogWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    noPromptLb:setAnchorPoint(ccp(0,0.5))
    noPromptLb:setPosition(checkItem:getPositionX()+checkItem:getContentSize().width/2+10,checkItem:getPositionY())
    dialogBg:addChild(noPromptLb,1)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setContentSize(CCSize(dialogWidth-4,dialogHeight-80-80-60))
    blackBg:setPosition(ccp(dialogWidth/2,dialogHeight-65))
    dialogBg:addChild(blackBg)

    local contentLbTv = G_LabelTableView(CCSizeMake(blackBg:getContentSize().width - 60,blackBg:getContentSize().height - 40),params.content or "",G_t6,kCCTextAlignmentLeft,nil)
    contentLbTv:setTableViewTouchPriority(-(layerNum-1)*20-5)
    contentLbTv:setMaxDisToBottomOrTop(50)
    contentLbTv:setPosition(ccp(30,20))
    blackBg:addChild(contentLbTv)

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

function dailyPromptSmallDialog:dispose()

    if self.dialogLayer then
        self.dialogLayer:removeFromParentAndCleanup(true)
        self.dialogLayer=nil
    end

    self = nil
end





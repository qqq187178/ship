
-- 大洋牛仔 下注小面板
boatRaceBetSD=smallDialog:new()
function boatRaceBetSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = G_getLS(750,850)

    return nc
end

function boatRaceBetSD:init(layerNum,parent,closeCallBack,selectId)

    self.layerNum=layerNum
    self.closeCallBack = closeCallBack
    self.selectId = selectId

    local betId,betNum = boatRaceVoApi:getMyBetBoatId()
    if betId>0 and betNum>=boatRaceCfg.main.maxBet then
        self.dialogHeight = G_getLS(500,630)
    end
    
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
        self:closeNew()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("boatRace_bet"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:refreshContent()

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

function boatRaceBetSD:refreshContent()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    self.blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.blackBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-90-50))
    self.blackBg:setAnchorPoint(ccp(0.5,1))
    self.blackBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    self.blackBg:setOpacity(0)
    self.bgLayer:addChild(self.blackBg)

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local topDescLb = GetTTFLabelWrap(getlocal("boatRace_betTopDesc",{boatRaceCfg.main.maxBet}),G_t15,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0.5,1))
    topDescLb:setPosition(bgWidth/2,bgHeight-15)
    self.blackBg:addChild(topDescLb,2)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/allianceDomain/aD_rebelBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(bgWidth/2, topDescLb:getPositionY()-topDescLb:getContentSize().height-15)
    jpgBgSp:setScale(bgWidth/jpgBgSp:getContentSize().width)
    jpgBgSp:setOpacity(158)
    self.blackBg:addChild(jpgBgSp)

    local bottomBg = CCSprite:createWithSpriteFrameName("boatRace_bottomBg.png")
    bottomBg:setAnchorPoint(ccp(0.5,1))
    bottomBg:setPosition(bgWidth/2,jpgBgSp:getPositionY()-jpgBgSp:getContentSize().height*jpgBgSp:getScale())
    bottomBg:setScale(bgWidth/bottomBg:getContentSize().width)
    self.blackBg:addChild(bottomBg,1)

    local posXTb = G_getIconSequencePosx(2,125,bgWidth/2,4)
    local posY = bottomBg:getPositionY() - bottomBg:getContentSize().height*bottomBg:getScale()
    local betId,betNum = boatRaceVoApi:getMyBetBoatId()
    local iconSpTb = {}
    local function clickIcon(p1,p2,tag)
        print("tag",tag)
        if betId>0 then
            if tag~=betId then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_betPrompt2"),28)
            end
            do return end
        end
        for k,v in pairs(iconSpTb) do
            if k~=tag then
                v:setColor(G_ColorBlack)
            else
                v:setColor(G_ColorWhite)
            end
        end
        self.selectId = tag
    end

    local betBlackBg = LuaCCScale9Sprite:createWithSpriteFrameName("boatRace_betBlackBg.png",CCRect(2, 2, 1, 1),function()end)
    betBlackBg:setContentSize(CCSizeMake(bottomBg:getContentSize().width*bottomBg:getScale(),80))
    betBlackBg:setAnchorPoint(ccp(0.5,1))
    betBlackBg:setPosition(bottomBg:getPositionX(),bottomBg:getPositionY()-bottomBg:getContentSize().height*bottomBg:getScale())
    self.blackBg:addChild(betBlackBg,1)

    for k=1,4 do

        local btnPicName1 = "boatRace_betBtn"..k..".png"
        local btnPicName2 = "boatRace_num"..k..".png"

        local iconSp = LuaCCSprite:createWithSpriteFrameName(btnPicName1,clickIcon)
        iconSp:setAnchorPoint(ccp(0.5,0))
        iconSp:setPosition(posXTb[k],posY+10)
        iconSp:setTag(k)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        self.blackBg:addChild(iconSp,2)
        table.insert(iconSpTb,iconSp)

        local iconNumSp = CCSprite:createWithSpriteFrameName(btnPicName2)
        iconNumSp:setAnchorPoint(ccp(0.5,0.5))
        iconNumSp:setPosition(iconSp:getContentSize().width/2-1,iconSp:getContentSize().height/2+14)
        iconSp:addChild(iconNumSp,1)

        if betId>0 then
            self.selectId = betId
            if betId==k then
                iconNumSp:setVisible(false)

                local betNumLb = GetTTFLabelWrap(betNum,18,CCSizeMake(50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                betNumLb:setAnchorPoint(ccp(0.5,0.5))
                betNumLb:setPosition(iconSp:getContentSize().width/2-1,iconSp:getContentSize().height/2+14)
                betNumLb:setColor(G_ColorBlack)
                iconSp:addChild(betNumLb,1)
            else
                iconSp:setColor(G_ColorBlack)
            end
        else
            if self.selectId and self.selectId==k then
            else
                iconSp:setColor(G_ColorBlack)
            end
        end

        local luckyFontLb = GetTTFLabel(getlocal("boatRace_luckyNum"),G_getLS(22,18))
        luckyFontLb:setAnchorPoint(ccp(0,1))
        luckyFontLb:setPosition(iconSp:getPositionX()-iconSp:getContentSize().width/2,posY-5)
        luckyFontLb:setColor(G_subTitleColor)
        self.blackBg:addChild(luckyFontLb,2)

        local luckyValueLb = GetTTFLabel(boatRaceVoApi:getBoatLuckyValue(k),G_getLS(22,18))
        luckyValueLb:setAnchorPoint(ccp(0,0.5))
        luckyValueLb:setPosition(luckyFontLb:getPositionX()+luckyFontLb:getContentSize().width,luckyFontLb:getPositionY()-luckyFontLb:getContentSize().height/2)
        self.blackBg:addChild(luckyValueLb,2)

        local oddsFontLb = GetTTFLabel(getlocal("boatRace_Odds"),G_getLS(22,18))
        oddsFontLb:setAnchorPoint(ccp(0,1))
        oddsFontLb:setPosition(luckyFontLb:getPositionX(),luckyFontLb:getPositionY()-luckyFontLb:getContentSize().height-10)
        oddsFontLb:setColor(G_subTitleColor)
        self.blackBg:addChild(oddsFontLb,2)

        local oddsValueLb = GetTTFLabel(boatRaceVoApi:getBoatOddsValue(k),G_getLS(22,18))
        oddsValueLb:setAnchorPoint(ccp(0,0.5))
        oddsValueLb:setPosition(oddsFontLb:getPositionX()+oddsFontLb:getContentSize().width,oddsFontLb:getPositionY()-oddsFontLb:getContentSize().height/2)
        self.blackBg:addChild(oddsValueLb,2)

        local betValueBg = LuaCCScale9Sprite:createWithSpriteFrameName("boatRace_betValueBg.png",CCRect(36, 21, 2, 2),function()end)
        betValueBg:setContentSize(CCSize(95,43))
        betValueBg:setAnchorPoint(ccp(0.5,0))
        betValueBg:setPosition(iconSp:getPositionX(),bottomBg:getPositionY()-bottomBg:getContentSize().height*bottomBg:getScale())
        self.blackBg:addChild(betValueBg,3)

        local betFontLb1 = GetTTFLabel(getlocal("boatRace_betPercent"),18)
        betFontLb1:setAnchorPoint(ccp(0.5,0))
        betFontLb1:setPosition(betValueBg:getContentSize().width/2,betValueBg:getContentSize().height/2)
        betValueBg:addChild(betFontLb1)

        local betFontLb2 = GetTTFLabel(boatRaceVoApi:getBoatBetPercent(k),18)
        betFontLb2:setAnchorPoint(ccp(0.5,1))
        betFontLb2:setPosition(betValueBg:getContentSize().width/2,betValueBg:getContentSize().height/2)
        betValueBg:addChild(betFontLb2)
    end

    -- 下注达到最大值
    if betId>0 and betNum>=boatRaceCfg.main.maxBet then
        local maxBetLb = GetTTFLabelWrap(getlocal("boatRace_maxBet"),G_t4,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        maxBetLb:setAnchorPoint(ccp(0.5,0))
        maxBetLb:setPosition(bgWidth/2,15)
        maxBetLb:setColor(G_ColorRed)
        self.blackBg:addChild(maxBetLb,2)
        do return end
    end

    posY = posY - 95 

    local numBgSp = CCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png")
    numBgSp:setAnchorPoint(ccp(0.5,1))
    numBgSp:setPosition(self.dialogWidth/2,posY)
    self.blackBg:addChild(numBgSp,1)

    posY = posY - numBgSp:getContentSize().height - 40

    local maxNum = math.min(boatRaceCfg.main.maxBet,boatRaceVoApi:getLeftJettonNum())
    maxNum = math.min(maxNum,boatRaceCfg.main.maxBet-betNum)/100
    local selectNum = 1 
    local selectNumLb = GetTTFLabel(FormatNumber(maxNum),23)
    selectNumLb:setAnchorPoint(ccp(0.5,0.5))
    selectNumLb:setPosition(getCenterPoint(numBgSp))
    numBgSp:addChild(selectNumLb)

    -- 滑动条
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        selectNum = count
        selectNumLb:setString(count*100)
    end

    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png")
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)    
    slider:setMaximumValue(maxNum)
    slider:setValue(selectNum)
    slider:setPosition(self.dialogWidth/2,posY)
    slider:setScale(0.8)
    self.blackBg:addChild(slider,3)

    local function maxHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()<maxNum then
            slider:setValue(slider:getValue()+1)
            selectNumLb:setString(selectNum*100)
        end
    end
    local maxItem=GetButtonItem("newUI_moreBtn.png","newUI_moreBtn_Down.png","newUI_moreBtn_Down.png",maxHandler)
    maxItem:setAnchorPoint(ccp(0,0.5))
    maxItem:setPosition(self.dialogWidth/2+160,posY)

    local function minHandler()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()>1 then
            slider:setValue(slider:getValue()-1)
            selectNumLb:setString(selectNum*100)
        end
    end
    local minItem=GetButtonItem("newUI_lessBtn.png","newUI_lessBtn_Down.png","newUI_lessBtn_Down.png",minHandler)
    minItem:setAnchorPoint(ccp(1,0.5))
    minItem:setPosition(self.dialogWidth/2-160,posY)

    posY = posY - 80

    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if selectNum<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boatRace_betPrompt3"),28)
            do return end
        end
        if (selectNum*100)>boatRaceVoApi:getLeftJettonNum() then
            local function confirm()
                boatRaceVoApi:showRaceTaskSmallDialog(self.layerNum+1)
                self:close()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatRace_betPrompt1"),nil,self.layerNum+1)
            do return end
        end
        local function confirm()
            local function requestCallBack(fn,data)
                local ret,sData = base:checkServerData(data)
                if ret==true then
                    self.upgradeFlag = true
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                    self:refreshContent()
                    local p1,p2,round = boatRaceVoApi:getStatus()
                    if betId==nil or betId<=0 then
                        G_dadian2("boatRace_betId_"..(round or 1).."_"..self.selectId,1)
                    end
                    G_dadian2("boatRace_betNum_"..(round or 1).."_"..self.selectId,selectNum*100)
                end
            end
            socketHelper:boatRaceBet(requestCallBack,boatRaceVoApi:getRaceId(),self.selectId,selectNum*100)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("boatRace_betPrompt",{selectNum*100,self.selectId}),nil,self.layerNum+1)
    end
    local sureItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",sureHandler,nil,getlocal("boatRace_bet"),G_getLS(25,22))
    sureItem:setAnchorPoint(ccp(0.5,1))
    sureItem:setPosition(self.dialogWidth/2,posY)
    sureItem:setScale(0.85)

    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:addChild(maxItem)
    sureMenu:addChild(minItem)
    sureMenu:setPosition(0,0)
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.blackBg:addChild(sureMenu)

    local coinSp = CCSprite:createWithSpriteFrameName("boatRaceShopIcon.png")
    coinSp:setAnchorPoint(ccp(1,0))
    coinSp:setPosition(sureItem:getPositionX()-5,posY+3)
    coinSp:setScale(45/coinSp:getContentSize().height)
    self.blackBg:addChild(coinSp,3)

    local coinNumLb = GetTTFLabel(FormatNumber(boatRaceVoApi:getLeftJettonNum()),22)
    coinNumLb:setAnchorPoint(ccp(0,0.5))
    coinNumLb:setPosition(coinSp:getPositionX()+5,coinSp:getPositionY()+45/2)
    self.blackBg:addChild(coinNumLb)
end

function boatRaceBetSD:closeNew()
    if self.closeCallBack and self.upgradeFlag==true then
        self.closeCallBack()
    end
    self:close()
end

function boatRaceBetSD:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    spriteController:removeTexture("public/allianceDomain/aD_rebelBg.jpg")
end





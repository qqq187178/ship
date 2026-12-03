-- 王者之争外围 竞猜小界面
kingBattleBetSD=newSmallDialog:new()

function kingBattleBetSD:new(gType)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bkg = "kingBattle_smallBg.png"
    nc.bkgRect = CCRect(7,70,524,10)
    nc.closeBtnPic = "kingBattle_btnClose.png"
    nc.gType = gType -- 类型 1=猜输赢 2=猜冠军

    return nc
end

function kingBattleBetSD:initContent()
    self:initTop()
    self:initSlider()
end

-- 同步其它参数 重写此方法就行
function kingBattleBetSD:initOtherParams(params)
    if params.allianceInfo then
        self.allianceInfo = params.allianceInfo
    end
    if params.cellData then
        self.cellData = params.cellData
    end
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function kingBattleBetSD:initTop()
    local topBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10), "newUI_bkg22.png", CCRect(2,2,2,2), CCSizeMake(526, 180), {opacity=50,anchorCcp=ccp(0.5,1)} )

    local posX = 100
    if self.gType == 1 then
        posX = G_getW(topBg)/2
    end
    local allianceSp,allianceIcon = allianceFlagVoApi:getFlagOnWorldScene(self.allianceInfo[5][1],self.allianceInfo[5][2],self.allianceInfo[5][3],self.allianceInfo[5][4],1)
    if allianceSp then
        local midW=G_getW(allianceSp)*0.5
        local scale=115/G_getH(allianceSp)
        allianceSp:setScale(scale)
        allianceSp:setAnchorPoint(ccp(0.5, 0.5))
        allianceSp:setPosition(posX, G_getH(topBg)/2-10)
        topBg:addChild(allianceSp, 1)

        allianceIcon:setAnchorPoint(ccp(0.5,0.5))
        allianceIcon:setPosition(allianceSp:getContentSize().width/2,allianceSp:getContentSize().height/2+15)
        allianceSp:addChild(allianceIcon,1)

        G_addSp(allianceSp, ccp(midW, G_getH(allianceSp)+12), "alliancePole.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=-1})
    end

    local platAndServerLb = G_addWrapLb(topBg, ccp(G_getPx(allianceSp), G_getH(topBg)-19), self.allianceInfo[1], G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    local nameLb = G_addWrapLb(topBg, ccp(G_getPx(allianceSp), 22), self.allianceInfo[2], G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    if self.gType == 2 then
        local cfg = kingBattleVoApi:getCfg("guessList2")
        local sx,sy = 250,G_getH(topBg)-30
        local itemWidth = 35
        for k,v in pairs(cfg) do
            local rateLb = G_addWrapLb(topBg, ccp(sx, sy), getlocal("kingBattle_betRate",{v.rate}), G_getLS(20,16), 115, {fColor=G_newGoldColor, anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
            local item = kingBattleVoApi:getBetCoinItem(self.gType)
            local coinItemSp = G_addItem(topBg, self.layerNum, ccp(G_getPx(rateLb)+G_getW(rateLb)+15,G_getPy(rateLb)), itemWidth, item, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0,0.5)})
            G_addWrapLb(topBg, ccp(G_getPx(coinItemSp)+itemWidth+10, G_getPy(coinItemSp)), FormatNumber(kingBattleVoApi:getVictorRateBetNum(self.cellData,v.rate)), 20, 75, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})

            sy = sy - 40
        end
    end
end

function kingBattleBetSD:initSlider()

    local sliderBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10-180-10), "newUI_bkg9.png", CCRect(2,2,2,2), CCSizeMake(526, 140), {anchorCcp=ccp(0.5,1)})
    local bgWidth,bgHeight = G_getW(sliderBg),G_getH(sliderBg)
    local titleBg = G_addSp(sliderBg, ccp(G_getW(sliderBg)/2, G_getH(sliderBg)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("kingBattle_selectNum"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local selectNum = 0
    local minNum,maxNum,perNum = kingBattleVoApi:getBetLimit(self.gType,true)

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if self.lbNum then
                self.lbNum:setString(FormatNumber(math.floor(self.slider:getValue())*perNum).."/"..FormatNumber(maxNum*perNum))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)
    self.slider=slider

    slider:setMaximumValue(maxNum)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, 35)
    slider:setTag(99)
    sliderBg:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= maxNum then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= 0 then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    sliderBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(35,addSp:getPositionY())
    sliderBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= minNum and valueNum <= maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(maxNum)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = G_addScale9Sp(sliderBg, ccp(bgWidth/2,slider:getPositionY()+48), "newUI_numBkg.png", CCRect(45,15,2,2), CCSizeMake(150, 35), {childNum=3, touchNum=7, anchorCcp=ccp(0.5,0.5)})

    self.lbNum=GetTTFLabel("",18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    slider:setValue(0)

    local btnItem
    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
            do return end
        end
        if kingBattleVoApi:checkIsBetStatus() == false then
            G_showTipsDialog(getlocal("kingBattle_betRecordPrompt5"))
            do return end
        end
        local function betCallBack()
            G_showTipsDialog(getlocal("kingBattle_betRecordPrompt4"))
            if self.operateCallBack then
                self.operateCallBack()
            end
            self:close()
        end
        if self.gType == 1 then
            kingBattleVoApi:requestBetDown(betCallBack,self.allianceInfo[6],self.allianceInfo[7],self.allianceInfo[8],selectNum*perNum)
        else
            kingBattleVoApi:requestBetVictor(betCallBack,self.cellData[1],self.cellData[2],self.cellData[3],selectNum*perNum)
        end
    end
    btnItem = GetButtonItem6("kingBattle_btn5.png",confirm,getlocal("kingBattle_bet"),G_getLS(22,18))
    btnItem:setAnchorPoint(ccp(0.5,1))
    btnItem:setPosition(bgWidth/2,-25)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    sliderBg:addChild(btnMenu)

    local botDescLb = G_addWrapLb(sliderBg, ccp(self.dialogWidth/2, G_getPy(btnItem)-G_getH(btnItem)-5), getlocal("kingBattle_betRecordPrompt3",{kingBattleVoApi:getCfg("failRate")*100}), G_getLS(20,16), self.dialogWidth-20, {anchorCcp=ccp(0.5, 1), childNum=1, lbType="center", lbTypeV="top", fColor=ccc3(227, 139, 105)})
end





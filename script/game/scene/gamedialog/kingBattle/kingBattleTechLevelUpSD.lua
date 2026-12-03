-- 王者之争外围 科技升级小界面
kingBattleTechLevelUpSD=newSmallDialog:new()

function kingBattleTechLevelUpSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bkg = "kingBattle_smallBg.png"
    nc.bkgRect = CCRect(7,70,524,10)
    nc.closeBtnPic = "kingBattle_btnClose.png"
    nc.operateFlag = false

    G_ap("public/warTech/warTechImages2")
    return nc
end

function kingBattleTechLevelUpSD:disposeOther() 
    if self.operateFlag == true and self.operateCallBack then
        self.operateCallBack()
    end

    G_rp("public/warTech/warTechImages2")
end

-- 同步其它参数 重写此方法就行
function kingBattleTechLevelUpSD:initOtherParams(params)
    if params.techType then
        self.techType = params.techType
    end
    if params.techKey then
        self.techKey = params.techKey
    end
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
end

function kingBattleTechLevelUpSD:initContent()

    self:initTop()

    local bottomStr = nil
    if kingBattleVoApi:getTechStatus(self.techKey) == 0 then
        if self.techType == 3 and kingBattleVoApi:checkPersonTechUnlock(self.techKey) == false then
            bottomStr = getlocal("kingBattle_techPrompt4",{kingBattleVoApi:getPersonTechUnlockNeedScore(self.techKey)})
        end
        if bottomStr ~= nil then
            bottomStr = bottomStr .. getlocal("alliance_join_condition_and")
        else
            bottomStr = ""
        end
        bottomStr = bottomStr .. getlocal("kingBattle_techPrompt1")
    else
        bottomStr = getlocal("kingBattle_techPrompt2")
    end
    self.bottomLb = G_addWrapLb(self.bgLayer, ccp(self.conW/2,45), bottomStr, G_getLS(20,16), self.dialogWidth-50, {fColor=G_weakWarningColor, anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    self.bottomLb:setVisible(false)
    
    if kingBattleVoApi:checkTechCanLevelUp(self.techKey) then
        self:initSlider()
    else
        self.bottomLb:setVisible(true)
    end
end

function kingBattleTechLevelUpSD:initTop()
    self.topBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10), "newUI_bkg22.png", CCRect(2,2,2,2), CCSizeMake(526, 260), {opacity=50,anchorCcp=ccp(0.5,1)} )
    local bgWidth, bgHeight = G_getW(self.topBg), G_getH(self.topBg)
    self.techCfg = kingBattleVoApi:getTechDetailCfg(self.techKey)
    local iconBgSp = G_addSp(self.topBg, ccp(85, bgHeight-90), "kingBattle_techBg"..self.techCfg.iconBg..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local iconSp = G_addSp(self.topBg, ccp(G_getPx(iconBgSp), G_getPy(iconBgSp)), self.techCfg.icon, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.lvLb = G_addWrapLb(self.topBg, ccp(G_getPx(iconBgSp),G_getPy(iconBgSp)-G_getH(iconBgSp)/2-10), " ", 22, 150, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    local barWidth = 445
    local barPosY = 30
    self.scheduleBar = AddProgramTimer(self.topBg,ccp(bgWidth/2, barPosY),211,222,nil,"newUI_proBkg4.png","newUI_pro4.png",233,barWidth/274,nil,nil,nil,3)
    self.scheduleLb = G_addWrapLb(self.topBg, ccp(bgWidth/2,barPosY+15), " ", G_getLS(20,16), 500, {anchorCcp=ccp(0.5,0), childNum=1, lbType="center", lbTypeV="bottom"})
    
    self.descLb = G_addWrapLb(self.topBg, ccp(170,G_getPy(iconBgSp)+10), kingBattleVoApi:getTechDesc(self.techKey), G_getLS(20,16), 350, {fColor=G_ColorEquipGreen, anchorCcp=ccp(0,0), childNum=1, lbType="left", lbTypeV="bottom"})
    self.upValueLbTb = {}
    for i=1,self.techCfg.maxLv,1 do
        local valueStr = self.techCfg.value * i
        if self.techCfg.valueType == 1 then
            valueStr = (valueStr * 100) .. "%"
        end
        local lb = G_addLb(self.topBg, ccp(G_getPx(self.descLb)+((i-1)%5)*65,G_getPy(self.descLb)-15-math.floor((i-1)/5)*30), valueStr, G_getLS(20,18), {anchorCcp=ccp(0,1), childNum=3})
        self.upValueLbTb[i] = lb
    end

    self:refreshSchedule()

    self:refreshFocusSp()
end

function kingBattleTechLevelUpSD:refreshFocusSp()
    if kingBattleVoApi:checkTechIsFocus(self.techKey) == true then
        if self.focusSp == nil then
            self.focusSp = G_addSp(self.topBg, ccp(1, G_getH(self.topBg)-1), "kingBattle_bet_flag.png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=5})
        end
    else
        if self.focusSp and G_isNull(self.focusSp) == false then
            self.focusSp:removeFromParentAndCleanup(true)
            self.focusSp = nil
        end
    end
end

function kingBattleTechLevelUpSD:refreshSchedule()
    local techStatus = kingBattleVoApi:getTechStatus(self.techKey)
    local lv,curExp = kingBattleVoApi:getTechLvAndExp(self.techKey)
    if techStatus == 3 and kingBattleVoApi:checkTechNoLimit(self.techKey) == false then
        if G_isNull(self.dialogLayer) == false then
            if self.sliderBg then
                self.sliderBg:removeFromParentAndCleanup(true)
                self.sliderBg = nil
            end

            self.dialogHeight = 400
            self.bgLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
            self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight - 65))
            self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
            self.titleLb:setPosition(ccp(self.dialogWidth / 2,self.dialogHeight - 22.5))
            self.closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
            self.topBg:setPositionY(G_getH(self.contentBg) - 10)

            if G_isNull(self.scheduleBar) == false then
                self.scheduleBar:setPercentage(100)
            end
            if G_isNull(self.scheduleLb) == false then
                self.scheduleLb:setString(getlocal("donatePointMax"))
            end
        end
        if G_isNull(self.bottomLb) == false then
            self.bottomLb:setVisible(true)
        end
    else
        local needExp = kingBattleVoApi:getTechLevelUpNeedExp(self.techKey)
        if G_isNull(self.scheduleBar) == false then
            self.scheduleBar:setPercentage(curExp/needExp*100)
        end
        if G_isNull(self.scheduleLb) == false then
            self.scheduleLb:setString(getlocal("kingBattle_techPoint",{curExp,needExp}))
        end
        if G_isNull(self.bottomLb) == false then
            self.bottomLb:setVisible(false)
        end
    end
    if G_isNull(self.lvLb) == false then
        self.lvLb:setString(G_LV()..lv)
    end
    if G_isNull(self.descLb) == false then
        self.descLb:setString(kingBattleVoApi:getTechDesc(self.techKey))
        for k,v in pairs(self.upValueLbTb) do
            if k == lv then
                v:setColor(G_ColorEquipGreen)
            else
                v:setColor(G_newColorGray)
            end
        end
    end
end

function kingBattleTechLevelUpSD:initSlider()

    self.sliderBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH-10-260-10), "newUI_bkg9.png", CCRect(2,2,2,2), CCSizeMake(526, 140), {anchorCcp=ccp(0.5,1)})
    local bgWidth,bgHeight = G_getW(self.sliderBg),G_getH(self.sliderBg)
    local titleBg = G_addSp(self.sliderBg, ccp(G_getW(self.sliderBg)/2, G_getH(self.sliderBg)), "newUI_titleBkg3.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
    G_addWrapLb(titleBg, ccp(G_getW(titleBg)/2, G_getH(titleBg)/2), getlocal("kingBattle_selectNum"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local selectNum = 0
    local minNum,maxNum,tmpNum = kingBattleVoApi:getTechDonateLimit(self.techKey,self.techType)
    self.perNum = tmpNum
    self.maxNum = maxNum

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())*self.perNum
            if self.lbNum then
                self.lbNum:setString(selectNum.."/"..kingBattleVoApi:getTechPropOwnNum(self.techType))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(minNum)
    self.slider=slider

    slider:setMaximumValue(self.maxNum)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, 35)
    slider:setTag(99)
    self.sliderBg:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.maxNum then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= minNum then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    self.sliderBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(35,addSp:getPositionY())
    self.sliderBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-6)

    slider:setValue(minNum)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= minNum and valueNum <= self.maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(self.maxNum)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(bgWidth/2,slider:getPositionY()+48)
    self.sliderBg:addChild(numBg,3)

    local propItem = kingBattleVoApi:getTechUsePropItem(self.techType)
    if propItem then
        G_addItem(numBg, self.layerNum, ccp(-15,G_getH(numBg)/2), G_getH(numBg), propItem, {layerNum=self.layerNum, touchNum=7, isNoBg=true,isShowNum=false,anchorCcp=ccp(1,0.5)})
    end

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..kingBattleVoApi:getTechPropOwnNum(self.techType),18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    local btnItem = nil
    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectNum <= 0 then
            G_showTipsDialog(getlocal("ac_siren_shoRd_lb12"))
            do return end
        end
        if self.techType == 1 then
            if allianceVoApi:isHasAlliance() == false then
                G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
                do return end
            end
            -- if kingBattleVoApi:getStatus() <= 2 then
            --     G_showTipsDialog(getlocal("kingBattle_techPrompt3"))
            --     do return end
            -- end
            -- if #kingBattleVoApi:getSignMemberList() <= 0 then
            --     G_showTipsDialog(getlocal("kingBattle_techPrompt3"))
            --     do return end
            -- end
        end
        local function upCallBack()
            self.operateFlag = true
            base:setWait()
            -- 升级特效
            local function actionEndCallBack()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                self:refreshSchedule()
                self:refreshSlider()
                base:cancleWait()
            end
            G_addOneEff(self.bgLayer, ccp(self.dialogWidth/2, 5), 10, "warTech_upLvEff_", {scaleY=(self.dialogHeight-5)/525, callBack=actionEndCallBack, childNum=10, startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, anchorCcp=ccp(0.5, 0.17)})
        end
        kingBattleVoApi:requestTechLevelUp(upCallBack,self.techType,self.techKey,selectNum)
    end
    btnItem = GetButtonItem6("newUI_btn5.png",confirm,getlocal("kingBattle_techDonate"),G_getLS(20,16))
    btnItem:setAnchorPoint(ccp(0.5,1))
    btnItem:setPosition(bgWidth/2,-25)

    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.sliderBg:addChild(btnMenu)

    if self.techType == 1 then

        btnItem:setPosition(bgWidth/4+15,-25)

        local focusItem = nil
        local function confirm()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if allianceVoApi:isHasAlliance() == false then
                G_showTipsDialog(getlocal("ac_unitepower_tab1_lb5"))
                do return end
            end
            -- if #kingBattleVoApi:getSignMemberList() <= 0 then
            --     G_showTipsDialog(getlocal("kingBattle_techPrompt3"))
            --     do return end
            -- end
            if allianceVoApi:checkIsAllianceManager() == false then
                G_showTipsDialog(getlocal("alliance_war_no_competence"))
                do return end
            end
            local function upCallBack()
                self.operateFlag = true
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                if G_isNull(focusItem) == false then
                    local lb = tolua.cast(focusItem:getChildByTag(37),"CCLabelTTF")
                    if kingBattleVoApi:checkTechIsFocus(self.techKey) == true then
                        lb:setString(getlocal("kingBattle_techFocus1"))
                    else
                        lb:setString(getlocal("kingBattle_techFocus"))
                    end
                end
                self:refreshFocusSp()
            end
            kingBattleVoApi:requestTechFocus(upCallBack,kingBattleVoApi:checkTechIsFocus(self.techKey) == true and 0 or self.techKey)
        end
        local btnStr = kingBattleVoApi:checkTechIsFocus(self.techKey) == true and getlocal("kingBattle_techFocus1") or getlocal("kingBattle_techFocus")
        focusItem = GetButtonItem6("newUI_btn4.png",confirm,btnStr,G_getLS(20,16),37)
        focusItem:setAnchorPoint(ccp(0.5,1))
        focusItem:setPosition(bgWidth/4*3-15,-25)
        btnMenu:addChild(focusItem)
    end
end

function kingBattleTechLevelUpSD:refreshSlider()
    if G_isNull(self.slider) == false then
        local minNum,maxNum,perNum = kingBattleVoApi:getTechDonateLimit(self.techKey,self.techType)
        self.perNum = perNum
        self.maxNum = maxNum
        self.slider:setMaximumValue(self.maxNum)
        self.slider:setValue(minNum)
        self.lbNum:setString(math.floor(self.slider:getValue()).."/"..kingBattleVoApi:getTechPropOwnNum(self.techType))
    end
end



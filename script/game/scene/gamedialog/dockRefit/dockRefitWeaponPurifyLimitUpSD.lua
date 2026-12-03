-- 船坞改造厂 武器炮口提升威力 选择次数小面板
dockRefitWeaponPurifyLimitUpSD=newSmallDialog:new()

function dockRefitWeaponPurifyLimitUpSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.operateFlag = false

    return nc
end

function dockRefitWeaponPurifyLimitUpSD:dispose()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("dockRefit.info.refresh",{})
    end
end

function dockRefitWeaponPurifyLimitUpSD:initOtherParams(params)
    if params.wKey then
        self.wKey = params.wKey
    end
    if params.bSkillKey then
        self.bSkillKey = params.bSkillKey
    end
end

-- 初始化内容，继承之后重写这个方法就行
function dockRefitWeaponPurifyLimitUpSD:initContent()

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local wData = dockRefitVoApi:getWeaponList(self.wKey)
    if wData == nil then
        do return end
    end
    local wCfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local bSkillCfg = dockRefitVoApi:getBulletCfg(self.bSkillKey)
    local selectNum = 1
    local selectMin = 1
    local curGunLv = wData.gunLv[self.bSkillKey] or 1
    local selectMax = #bSkillCfg.purifyMax - curGunLv

    local purifyCostPropItem = FormatItem(bSkillCfg.purifyUpProp, nil, true)[1]

    local iconBgSp = G_addItem(self.contentBg, self.layerNum, ccp(self.conW/2,self.conH-80), 100, purifyCostPropItem, {anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=false,childNum=1})
    -- G_addSp(self.contentBg, ccp(self.conW/2,self.conH-50), "dockRefit_weaponIconBg"..wCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    -- G_addSp(iconBgSp, getCenterPoint(iconBgSp), "dockRefit_weaponIcon_"..wData.key..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local numLb = G_addWrapLb(iconBgSp, ccp(G_getW(iconBgSp)/2,-5), " ", G_getLS(20,16), self.conW-50, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    local costTopDescLb = G_addWrapLb(self.contentBg, ccp(self.conW/2,self.conH-175), " ", G_getLS(20,16), self.conW-50, {anchorCcp=ccp(0.5,1), childNum=1, lbType="left", lbTypeV="top"})

    local costNum = 0 -- 预计消耗的道具数量
    local function refreshCostHandler()
        if G_isNull(costTopDescLb) == false then
            local newLimitValue = bSkillCfg.purifyMax[curGunLv + selectNum] * 100
            costNum = 0
            for k = curGunLv + 1, curGunLv + selectNum, 1 do
                costNum = costNum + bSkillCfg.purifyUpNums[k-1]
            end
            local costName = purifyCostPropItem.name
            costTopDescLb:setString(getlocal("dockRefit_purifyLimitUpDesc",{newLimitValue,costNum,costName}))
            numLb:setString(getlocal("ac_redbagback_lb3",{dockRefitVoApi:getPropNum(purifyCostPropItem.key),costNum}))
        end
    end

    local sliderPosY = 125
    local sliderBgSp = G_addScale9Sp(self.contentBg, ccp(self.conW/2,210), "newUI_bkg9.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW,120), {anchorCcp=ccp(0.5,1), childNum=1}) 

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..selectMax)
            end
            refreshCostHandler()
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(selectMin)
    self.slider=slider

    slider:setMaximumValue(selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(bgWidth/2, sliderPosY-90)
    slider:setTag(99)
    sliderBgSp:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= selectMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= selectMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(1,0.5))
    addSp:setPosition(bgWidth-35,slider:getPositionY())
    sliderBgSp:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0,0.5))
    minusSp:setPosition(35,addSp:getPositionY())
    sliderBgSp:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    slider:setValue(selectMin)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= selectMin and valueNum <= selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        local numLen = string.len(selectMax)
        smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_bkg14.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(bgWidth/2,slider:getPositionY()+50)
    sliderBgSp:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    local function confirm()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if costNum > dockRefitVoApi:getPropNum(purifyCostPropItem.key) then
            G_showTipsDialog(getlocal("prop_not_enough",{purifyCostPropItem.name}))
            do return end
        end
        local function limitCallBack()
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            self.operateFlag = true
            self:close()
        end
        dockRefitVoApi:requestWeaponPurifyLimitUp(limitCallBack,self.wKey,self.bSkillKey,curGunLv + selectNum)
    end
    local btnItem = GetButtonItem6("newUI_btn5.png",confirm,getlocal("infoStation_ts"),G_getLS(20,16))
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    btnItem:setPosition(self.conW/2,45)
    local btnMenu = CCMenu:createWithItem(btnItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(btnMenu)
end





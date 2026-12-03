acXpdhResolveDialog = smallDialog:new()

function acXpdhResolveDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acXpdhResolveDialog:init(infoCfg,doType,layerNum,callback,maxNum,isCostGem)
    self.isTouch = false
    self.isUseAmi = true

    self.infoCfg = infoCfg--分解或合成配置
    self.doType = doType--1 分解 2 合成
    self.layerNum = layerNum
    self.callback=callback
    self.maxNum=maxNum
    self.selectNum=1

    local function close()
        self:close()
    end

    local version = acXpdhVoApi:getVersion()
    local title = getlocal("activity_xpdh_sub"..self.doType)
    self.bgSize = CCSizeMake(580, 500)
    if self.doType == 1 then
        title = getlocal("activity_xpdh_subtitle_"..version.."_1")
    end
    if isCostGem == true then
        self.bgSize = CCSizeMake(580, 530)
        title = getlocal("activity_xpdh_subtitle_"..version.."_2")
    end
    self.bgLayer = G_getNewDialogBg(self.bgSize, title, 28, nil, layerNum, true, close)
    self.bgLayer:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    local posY = self.bgSize.height-170
    local iconSize = 100
    local fontSize = G_getLS(20,18)

    local lHeadBg = CCSprite:createWithSpriteFrameName("ac_ryml_img3.png")
    lHeadBg:setAnchorPoint(ccp(0.5,1))
    lHeadBg:setPosition(ccp(self.bgSize.width * 0.5,self.bgSize.height-50))
    self.bgLayer:addChild(lHeadBg)
    lHeadBg:setScaleX((self.bgSize.width-4)/lHeadBg:getContentSize().width)
    lHeadBg:setScaleY(280/lHeadBg:getContentSize().height)

    local blueBgl = CCSprite:createWithSpriteFrameName("ac_ryml_z4.png")
    blueBgl:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(blueBgl)
    blueBgl:setPosition(ccp(120, posY))

    local blueBgr = CCSprite:createWithSpriteFrameName("ac_ryml_z4.png")
    blueBgr:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(blueBgr)
    blueBgr:setPosition(ccp(self.bgSize.width-120,posY))

    local directSp = CCSprite:createWithSpriteFrameName("ac_ryml_z2.png")
    directSp:setAnchorPoint(ccp(0.5,0.5))
    directSp:setPosition(ccp(self.bgSize.width * 0.5,posY))
    self.bgLayer:addChild(directSp)

    local rewardItem = FormatItem(self.infoCfg.r)[1]

    local rewardSp,scale=G_getItemIcon(rewardItem,iconSize,false,self.layerNum)
    -- rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
    rewardSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(rewardSp)

    local rewardNameLb=GetTTFLabelWrap(rewardItem.name,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    rewardNameLb:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(rewardNameLb)

    local rewardNumLb = GetTTFLabel(tostring(self.selectNum * rewardItem.num),fontSize)
    rewardNumLb:setAnchorPoint(ccp(1, 0))
    self.bgLayer:addChild(rewardNumLb)

    local spItem = acXpdhVoApi:getSpecialPropCfg()
    local pNum=bagVoApi:getItemNumId(spItem.id)
    local spIcon = G_getItemIcon(spItem,iconSize,false,self.layerNum)
    -- spIcon:setTouchPriority(-(self.layerNum-1)*20-2)
    spIcon:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(spIcon)

    local spNameLb=GetTTFLabelWrap(spItem.name,fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    spNameLb:setAnchorPoint(ccp(0.5, 1))
    self.bgLayer:addChild(spNameLb)

    local spNumLb = GetTTFLabel(tostring(self.infoCfg.num * self.selectNum),fontSize)
    spNumLb:setAnchorPoint(ccp(1,0))
    self.bgLayer:addChild(spNumLb)

    if self.doType == 1 then
        rewardSp:setPosition(ccp(120,posY))
        spIcon:setPosition(ccp(self.bgSize.width-120,posY))
    else
        rewardSp:setPosition(ccp(self.bgSize.width-120,posY))
        spIcon:setPosition(ccp(120,posY))
    end
    rewardNameLb:setPosition(ccp(rewardSp:getPositionX(), posY - blueBgl:getContentSize().height*0.5-10))
    rewardNumLb:setPosition(ccp(rewardSp:getPositionX()+iconSize*0.5-5, posY - iconSize*0.5+10))

    spNumLb:setPosition(ccp(spIcon:getPositionX()+iconSize*0.5-5,posY - iconSize*0.5+10))
    spNameLb:setPosition(ccp(spIcon:getPositionX(), posY - blueBgl:getContentSize().height*0.5-10))
    
    posY = 120

    local slider
    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 0 and slider then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object, name, tag)
        local version = acXpdhVoApi:getVersion()
        local types = acXpdhVoApi:getTypes()
        local tipStr
        if types == 1 then
            if version > 1 then
                tipStr = getlocal("ac_xpdh_resolve_input"..self.doType.."_v"..version)
            else
                tipStr = getlocal("ac_xpdh_resolve_input"..self.doType)
            end
        else
            if version > 1 then
                tipStr = getlocal("ac_xpdh_resolve_input"..self.doType.."_"..types.."_v"..version)
            else
                tipStr = getlocal("ac_xpdh_resolve_input"..self.doType.."_"..types)
            end
        end
        smallDialog:showSetNumDialog("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(168, 86, 10, 10), true, self.layerNum + 1, string.len(self.maxNum), resetSliderValue,getlocal("tactical_input_title"),tipStr)
    end
    -- 当前选择数量的背景
    local selectNumBg = LuaCCSprite:createWithSpriteFrameName("TeamProduceTank_numBg.png", touchNumBg)
    selectNumBg:setAnchorPoint(ccp(0, 0.5))
    selectNumBg:setPosition(15, posY)
    selectNumBg:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.bgLayer:addChild(selectNumBg)

    -- 当前选择数量的label
    local selectNumLb = GetTTFLabel("", G_textSize)
    selectNumLb:setPosition(80, selectNumBg:getPositionY())
    self.bgLayer:addChild(selectNumLb)

    --如果消耗钻石，显示钻石数量
    local gemPic
    local gemNumLb
    if isCostGem == true then
        gemPic = G_addSp(self.bgLayer, ccp(G_SW/2-20,170), "IconGold.png", {anchorCcp=ccp(1,0.5)})
        gemNumLb = G_addLb(self.bgLayer, ccp(G_SW/2-20,170), "", 20, {anchorCcp=ccp(0,0.5)})
    end

    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self then
            self.selectNum=count
            selectNumLb:setString(tostring(self.selectNum))
            rewardNumLb:setString(tostring(self.selectNum * rewardItem.num))
            spNumLb:setString(tostring(self.infoCfg.num * self.selectNum))
        end
        if gemNumLb then
            gemNumLb:setString(count*self.infoCfg.cost)
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22)
    slider:setIsSallow(true)
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(1)
    slider:setMaximumValue(self.maxNum)
    slider:setValue(1)
    slider:setPosition(ccp(self.bgSize.width*0.5+70,posY))
    self.bgLayer:addChild(slider,2)

    local function touchAdd()
        PlayEffect(audioCfg.mouseClick)
        slider:setValue(slider:getValue()+1)
    end
      
    local function touchMinus()
        PlayEffect(audioCfg.mouseClick)
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1)
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconLess.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-15,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+15,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local function sureFun()
        PlayEffect(audioCfg.mouseClick)
        if self.callback then
            self.callback(self.selectNum)
        end
        self:close()
    end
    local btnItem
    if self.doType == 1 then
        btnItem=GetButtonItem("accm_btn1.png","accm_btn2.png","accm_btn1.png",sureFun,2,getlocal("decompose"),25)
    else
        btnItem=GetButtonItem("accm_btn3.png","accm_btn4.png","accm_btn3.png",sureFun,2,getlocal("alienWeapon_compose"),25)
    end
    btnItem:setAnchorPoint(ccp(0.5,0.5))
    local btnMenu=CCMenu:createWithItem(btnItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-22)
    btnMenu:setPosition(ccp(self.bgSize.width*0.5,50))
    self.bgLayer:addChild(btnMenu)
end

function acXpdhResolveDialog:dispose()
    self.infoCfg = nil--分解或合成配置
    self.doType = nil--1 分解 2 合成
    self.layerNum = nil
    self.callback=nil
    self.maxNum=nil
    self.selectNum=nil
end

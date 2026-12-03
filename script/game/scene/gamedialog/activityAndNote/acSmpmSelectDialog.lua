acSmpmSelectDialog = smallDialog:new()

function acSmpmSelectDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acSmpmSelectDialog:init(layerNum,callback,minNum)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 400)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    local vo=acSmpmVoApi:getAcVo()
    local cfg=vo.acCfg
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_smpm_lb9"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local descLb = GetTTFLabelWrap(getlocal("ac_smpm_lb20_v"..cfg.appear,{cfg.rNumLimit}), G_getLS(22,18),CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(descLb)
    descLb:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 60))

    local vo=acSmpmVoApi:getAcVo()
    local maxPN=vo.rk[1] and vo.rk[1].gems or 0
    local maxLb = GetTTFLabelWrap(getlocal("ac_smpm_lb21",{maxPN}), G_getLS(22,18),CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    maxLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(maxLb)
    maxLb:setPosition(ccp(visibleSizeWidth*0.5, 180))

    self.curBuyNum=minNum
    self.maxNum=playerVoApi:getGems()
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.eLb then
            self.curBuyNum=count
            self.eLb:setString(getlocal("ac_smpm_lb19",{"x"..count}))
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( self.maxNum );
    slider:setValue(1);
    slider:setPosition(ccp(self.bgSize.width*0.5,135))
    self.bgLayer:addChild(slider,2)

    local function touchAdd()
        slider:setValue(slider:getValue()+1);
    end
      
    local function touchMinus()
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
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
        if self.callback then
            self.callback(self.curBuyNum)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("activity_loversDay_tab2"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,10))
    self.bgLayer:addChild(btn2)

    local eLb = GetTTFLabelWrap(getlocal("ac_smpm_lb19",{"x"..minNum}), 22,CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    eLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(eLb)
    eLb:setPosition(ccp(visibleSizeWidth*0.5, 100))
    self.eLb=eLb

    if self.maxNum<1 then
        btnItem2:setEnabled(false)
    end
    
end

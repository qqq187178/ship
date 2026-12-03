-- 守卫商店数量选择弹板
acWxtmShopSelectNumDialog = smallDialog:new()

function acWxtmShopSelectNumDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acWxtmShopSelectNumDialog:init(layerNum,callback,minNum,maxNum, price1, price2)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 360)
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
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("code_gift"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    local vo=acWxtmVoApi:getAcVo()
    local prop = FormatItem(vo.acCfg.prop1)[1]
    local itemNamestr = prop.name
    self.curBuyNum=minNum
    self.maxNum=maxNum
    self.price1=price1 or 0
    self.price2=price2 or 0
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.eLb then
            self.curBuyNum=count
            self.eLb:setString(getlocal("activity_zjbjd_bottom_btn_txt",{count}))
            self.costLb:setString(self.price1 * count)
            self.costLb1:setString(self.price2 * count)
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
    slider:setValue(minNum);
    slider:setPosition(ccp(self.bgSize.width*0.5,175))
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
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("use"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(self.bgSize.width*0.5,10))
    self.bgLayer:addChild(btn2)

    local eLb = GetTTFLabelWrap(getlocal("activity_zjbjd_bottom_btn_txt",{minNum}), G_getLS(22,18),CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    eLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(eLb)
    eLb:setPosition(ccp(visibleSizeWidth*0.5, 260))
    self.eLb=eLb

    -- 价格
    local lbY = 30 + G_getH(btnItem2)
    local centerX = self.bgSize.width*0.5

    local propData = vo.acCfg["shopProp1"]
    local itemTb = FormatItem(propData)
    local item = itemTb[1]
    local goldSp = G_getItemIcon(item, 45, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    goldSp:setAnchorPoint(ccp(1, 0.5))
    goldSp:setPosition(centerX + 80, lbY)
    self.bgLayer:addChild(goldSp)
    goldSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)

    local costLb = GetTTFLabelWrap(self.price1, 22,CCSize(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    costLb:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(costLb)
    costLb:setPosition(ccp(goldSp:getPositionX() + 10, lbY))
    self.costLb=costLb

    local propData1 = vo.acCfg["shopProp2"]
    local itemTb1 = FormatItem(propData1)
    local item1= itemTb1[1]
    local goldSp1 = G_getItemIcon(item1, 45, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
    goldSp1:setAnchorPoint(ccp(1, 0.5))
    goldSp1:setPosition(centerX - 70 ,lbY)
    self.bgLayer:addChild(goldSp1)
    goldSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 5)

    local costLb1 = GetTTFLabelWrap(self.price2, 22,CCSize(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    costLb1:setAnchorPoint(ccp(0, 0.5))
    self.bgLayer:addChild(costLb1)
    costLb1:setPosition(ccp(goldSp1:getPositionX() + 10, lbY))
    self.costLb1=costLb1
    
end

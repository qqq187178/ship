acChdlExchangeDialog = smallDialog:new()

function acChdlExchangeDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acChdlExchangeDialog:init(layerNum,callback,groupIdx,boatId,boatId2)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.callback=callback

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(580, 500)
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
    local titleLb = GetTTFLabel(getlocal("dailyAnswer_tab1_btn"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))
    
    local visibleSizeHeight = self.bgLayer:getContentSize().height - 40
    local visibleSizeWidth = self.bgLayer:getContentSize().width
    
    local vo=acChdlVoApi:getAcVo()
    local leiNum=vo.exUpNum[groupIdx]
    local addNum=vo.upValue[groupIdx]
    local limitNum=vo.upLimit[groupIdx]
    local descLb = GetTTFLabelWrap(getlocal("ac_chdl_lb4",{leiNum,addNum,limitNum}), G_getLS(G_t4,20),CCSize(500,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(descLb)
    descLb:setPosition(ccp(visibleSizeWidth / 2, visibleSizeHeight - 50))

    --------------------------

    local bw=580
    local bh=500
    local vo=acChdlVoApi:getAcVo()

    local zspScale1=2
    local zSp1=LuaCCSprite:createWithSpriteFrameName(tankCfg[boatId].icon,function()end)
    zSp1:setAnchorPoint(ccp(0.5,0.5))
    zSp1:setScale(100/zSp1:getContentSize().width)
    zSp1:setPosition(bw*0.25,bh-180)
    self.bgLayer:addChild(zSp1)

    local zLb1 = GetTTFLabel("x1",28)
    zLb1:setAnchorPoint(ccp(1,0))
    zLb1:setPosition(zSp1:getContentSize().width-10,10)
    zSp1:addChild(zLb1)
    self.zLb1=zLb1

    local dSp=LuaCCSprite:createWithSpriteFrameName("acWqyf_deng.png",function()end)
    -- dSp:setScale(0.5)
    dSp:setAnchorPoint(ccp(0.5,0.5))
    dSp:setPosition(bw*0.5,zSp1:getPositionY())
    self.bgLayer:addChild(dSp)

    local pSp1 = CCSprite:createWithSpriteFrameName(tankCfg[boatId2].icon)
    pSp1:setScale(100/zSp1:getContentSize().width)
    pSp1:setAnchorPoint(ccp(0.5,0.5))
    pSp1:setPosition(bw*0.75,zSp1:getPositionY())
    self.bgLayer:addChild(pSp1)

    local bNum=vo.exchangeNumTb[groupIdx]
    local pLb1 = GetTTFLabel("x"..bNum,28)
    pLb1:setAnchorPoint(ccp(1,0))
    pLb1:setPosition(pSp1:getContentSize().width-10,10)
    pSp1:addChild(pLb1)
    self.pLb1=pLb1

    --------------

    -- local dLb = GetTTFLabel(getlocal("ac_wcguess_lb6"),G_getLS(22,20))
    -- dLb:setAnchorPoint(ccp(0.5,1))
    -- dLb:setPosition(ccp(bw*0.75, bh-40))
    -- self.bgLayer:addChild(dLb)

    -- local zspScale2=1.5
    -- local zSp2=LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
    -- zSp2:setAnchorPoint(ccp(0,0.5))
    -- zSp2:setScale(zspScale2)
    -- zSp2:setPosition(380,dLb:getPositionY()-50)
    -- self.bgLayer:addChild(zSp2)
    -- local zspW2=zSp2:getContentSize().width*zspScale2
    -- local zspX2=zSp2:getPositionX()
    -- local zspY2=zSp2:getPositionY()

    -- local zLb2 = GetTTFLabel(playerVoApi:getGems(),22)
    -- zLb2:setAnchorPoint(ccp(0,0.5))
    -- zLb2:setPosition(ccp(zspX2+zspW2, zspY2))
    -- self.bgLayer:addChild(zLb2)

    -- local pSp2 = CCSprite:createWithSpriteFrameName("Icon_BG.png")
    -- pSp2:setAnchorPoint(ccp(0,0.5))
    -- pSp2:setPosition(zSp2:getPositionX()-10,zspY2-zspW2+10)
    -- self.bgLayer:addChild(pSp2)

    -- local pNum=bagVoApi:getItemNumId(vo.itemId)
    -- local pLb2 = GetTTFLabel(pNum,22)
    -- pLb2:setAnchorPoint(ccp(0,0.5))
    -- pLb2:setPosition(ccp(pSp2:getPositionX()+pSp2:getContentSize().width-15, pSp2:getPositionY()))
    -- self.bgLayer:addChild(pLb2)

    --------------------

    self.curBuyNum=1
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        if self and self.zLb1 and self.pLb1 and self.buyLb1 and self.buyLb2 then

            local bNum=vo.exchangeNumTb[groupIdx]
            local costGoldNum,costTickNum=acChdlVoApi:getCost(boatId,count)

            self.curBuyNum=count
            self.zLb1:setString("x"..count)
            self.pLb1:setString("x"..tostring(count*bNum))

            self.buyLb1:setString( costGoldNum )
            self.buyLb2:setString( costTickNum )

            self.sureBtn:setEnabled(true)
            if costGoldNum>playerVoApi:getGems() then
                self.buyLb1:setColor(G_ColorRed)
                self.sureBtn:setEnabled(false)
            else
                self.buyLb1:setColor(G_attributeColor)
            end

            if costTickNum>vo.tickNum then
                self.buyLb2:setColor(G_ColorRed)
                self.sureBtn:setEnabled(false)
            else
                self.buyLb2:setColor(G_attributeColor)
            end
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("ProduceTankSlideBg.png");
    local spPr =CCSprite:createWithSpriteFrameName("ProduceTankSlideBar.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("ProduceTankIconSlide.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(1);
    slider:setMaximumValue( self:getMaxNum(boatId) );
    slider:setValue(1);
    slider:setPosition(ccp(bw*0.5,bh-280))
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
    minusSp:setPosition(dx-dw*0.5-5,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("ProduceTankIconMore.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+5,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local buy_zsp=LuaCCSprite:createWithSpriteFrameName("IconGold.png",function()end)
    buy_zsp:setAnchorPoint(ccp(0,0.5))
    buy_zsp:setScale(1.5)
    buy_zsp:setPosition(200,dy-50)
    self.bgLayer:addChild(buy_zsp)

    local costGoldNum,costTickNum=acChdlVoApi:getCost(boatId,1)
    local buy_plb12 = GetTTFLabel("/",22)
    buy_plb12:setAnchorPoint(ccp(0,0.5))
    buy_plb12:setPosition(ccp(buy_zsp:getPositionX()+120,buy_zsp:getPositionY()))
    self.bgLayer:addChild(buy_plb12)

    local buy_plb = GetTTFLabel(costGoldNum,22)
    buy_plb:setAnchorPoint(ccp(1,0.5))
    buy_plb:setPosition(ccp(buy_plb12:getPositionX(),buy_zsp:getPositionY()))
    self.bgLayer:addChild(buy_plb)
    self.buyLb1=buy_plb

    local buy_plb13 = GetTTFLabel(playerVoApi:getGems(),22)
    buy_plb13:setAnchorPoint(ccp(0,0.5))
    buy_plb13:setPosition(ccp(buy_plb12:getPositionX()+buy_plb12:getContentSize().width,buy_plb:getPositionY()))
    self.bgLayer:addChild(buy_plb13)

    local buy_psp = CCSprite:createWithSpriteFrameName("ac_chdl_itemIcon.png")
    buy_psp:setAnchorPoint(ccp(0,0.5))
    buy_psp:setScale(0.5)
    buy_psp:setPosition(buy_zsp:getPositionX(),buy_zsp:getPositionY()-40)
    self.bgLayer:addChild(buy_psp)

    local buy_plb22 = GetTTFLabel("/",22)
    buy_plb22:setAnchorPoint(ccp(0,0.5))
    buy_plb22:setPosition(ccp(buy_plb12:getPositionX(),buy_psp:getPositionY()))
    self.bgLayer:addChild(buy_plb22)

    local buy_plb2 = GetTTFLabel(costTickNum,22)
    buy_plb2:setAnchorPoint(ccp(1,0.5))
    buy_plb2:setPosition(ccp(buy_plb22:getPositionX(),buy_plb22:getPositionY()))
    self.bgLayer:addChild(buy_plb2)
    self.buyLb2=buy_plb2


    local buy_plb23 = GetTTFLabel(vo.tickNum,22)
    buy_plb23:setAnchorPoint(ccp(0,0.5))
    buy_plb23:setPosition(ccp(buy_plb22:getPositionX()+buy_plb22:getContentSize().width,buy_plb22:getPositionY()))
    self.bgLayer:addChild(buy_plb23)

    ----------------

    local function sureFun()
        if self.callback then
            self.callback(self.curBuyNum,costGoldNum)
        end
        self:close()
    end
    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureFun,2,getlocal("activity_loversDay_tab2"),25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.sureBtn=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-22);
    btn2:setPosition(ccp(bw*0.5,20))
    self.bgLayer:addChild(btn2)
    
    if costGoldNum>playerVoApi:getGems() then
        self.buyLb1:setColor(G_ColorRed)
        self.sureBtn:setEnabled(false)
    else
        self.buyLb1:setColor(G_attributeColor)
    end

    if costTickNum>vo.tickNum then
        self.buyLb2:setColor(G_ColorRed)
        self.sureBtn:setEnabled(false)
    else
        self.buyLb2:setColor(G_attributeColor)
    end
end

function acChdlExchangeDialog:getMaxNum(boatId)
    tankVoApi.showTanks=acChdlVoApi:getAllGroup()
    local keyTable, shipTb = tankVoApi:getAllTanksInByType(100)
    local boatMaxNum=shipTb[boatId][1]
    return math.min(boatMaxNum,1000)
end
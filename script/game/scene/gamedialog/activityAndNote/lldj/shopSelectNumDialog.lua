shopSelectNumDialog = smallDialog:new()
function shopSelectNumDialog:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 440

    G_ap("public/warAirShip/warAirShip_streng", 1, true)
    G_ap("boatImage/newUI2/newUI_tankFactory")
    return nc
end

function shopSelectNumDialog:init(layerNum, data, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack
    self.data=data
    self.maxNum = data.max - data.haveBuy --最大可选数量
    self.canBuyNum = data.canBuyNum

    self.rewardList = FormatItem(data.r,nil,true)
    self.reward = self.rewardList[1] --给的奖励

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("buy"), 23)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(self.thisW / 2, self.thisH - 25)
    titleLb:setColor(G_mainTitleColor)
    self.bgLayer:addChild(titleLb, 2)

    local function closeFun()
        self:close()
    end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",closeFun,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    closeBtnItem:setScale(1.1)
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.thisW-G_getW(closeBtnItem)-22,self.thisH-G_getH(closeBtnItem)-8))
    self.bgLayer:addChild(self.closeBtn)
    
    self:initTableView(callBack)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    self:show()
end

--设置对话框里的tableView
function shopSelectNumDialog:initTableView(callBack)
    local bkgSp=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-50), "warAirShip_sd_bkg2.png", {anchorCcp=ccp(0.5,1)})
    G_addItem(bkgSp, self.layerNum, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5+15), 100, self.reward, {anchorCcp=ccp(0.5,0.5), touchNum=5})
    local nameLb=G_addLb(bkgSp, ccp(G_getW(bkgSp)*0.5, G_getH(bkgSp)*0.5-42), getlocal(self.reward.name), G_getLS(20,16), {anchorCcp=ccp(0.5,1)})

    -- slider
    self:initSlider(self.maxNum, 1)

    local function sureFun()
        PlayEffect(audioCfg.mouseClick)
        if callBack then
            callBack(self.costNum)
        end
        self:close()
    end
    self.sureBtn=G_addBtn(self.bgLayer, self.layerNum, ccp(self.thisW*0.5,25), getlocal("confirm"), "newUI_btn1.png", "newUI_btn1.png", sureFun, {touchNum=5, anchorCcp=ccp(0.5,0)})

end

function shopSelectNumDialog:initSlider(maxNum, oneNum)
    local minNum=1
    self.costNum=1
    
    local function sliderTouch(handler,object)
        local count = math.floor(object:getValue())
        self.costNum=count
        self:refreshBtn(count)
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-22);
    slider:setIsSallow(true);
    slider:setAnchorPoint(ccp(0.5,0.5))
    slider:setMinimumValue(minNum);
    slider:setMaximumValue( maxNum );
    slider:setValue(minNum);
    slider:setPosition(self.thisW*0.5,160)
    self.bgLayer:addChild(slider,2)

    local function touchAdd()
        local num = slider:getValue()+1
        if num > self.canBuyNum then 
            num = self.canBuyNum
        end
        slider:setValue(num)
    end
      
    local function touchMinus()
        if slider:getValue()>1 then
            slider:setValue(slider:getValue()-1)
        end
    end
      
    local dx=slider:getPositionX()
    local dy=slider:getPositionY()
    local dw=slider:getContentSize().width
    local dh=slider:getContentSize().height
    
    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(dx-dw*0.5-30,dy)
    minusSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(minusSp,10)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(dx+dw*0.5+20,dy))
    addSp:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(addSp,10)
    addSp:setTouchPriority(-(self.layerNum-1)*20-23);

    local bgSp = CCSprite:createWithSpriteFrameName("newUI_lbBkg.png");
    bgSp:setAnchorPoint(ccp(0.5,0));
    bgSp:setPosition(self.thisW*0.5,dy-66);
    self.bgLayer:addChild(bgSp,10);

    local costLb = GetTTFLabel(FormatNumber(minNum).."/"..FormatNumber(maxNum), 20)
    costLb:setAnchorPoint(ccp(0.5, 0.5))
    bgSp:addChild(costLb)
    costLb:setPosition(G_getW(bgSp)*0.5, G_getH(bgSp)*0.5)
    self.costLb=costLb
end

function shopSelectNumDialog:refreshBtn(count)
    if count > self.canBuyNum then 
        if self.sureBtn then 
            self.sureBtn:setEnabled(false )
        end
    else 
        if self.sureBtn then 
            self.sureBtn:setEnabled(true)
        end
    end
    if self.costLb then 
        local str = count .. "/" .. self.maxNum
        self.costLb:setString(str)
    end
end

function shopSelectNumDialog:dispose()
    G_rp("public/warAirShip/warAirShip_streng", 1)
    G_rp("boatImage/newUI2/newUI_tankFactory")
    self.thisW = nil
    self.thisH = nil
    
end

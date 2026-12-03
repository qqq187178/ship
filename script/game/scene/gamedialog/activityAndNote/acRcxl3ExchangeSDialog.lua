acRcxl3ExchangeSDialog=smallDialog:new()
function acRcxl3ExchangeSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acRcxl3/acRcxl3")
    return nc
end

function acRcxl3ExchangeSDialog:init(layerNum,buyItem,costItemTb,costItemNumTb,ptb)
    local size = CCSizeMake(570,550)
    self.size = size
    self.isTouch=true
    self.isUseAmi=true
    self.coinIsPic=false
    self.btnLable=nil


    self.layerNum = layerNum
    self.buyItem = FormatItem(buyItem,nil,true)[1]
    self.costItem = costItemTb
    self.costItemNumTb = costItemNumTb
    self.minNum = 1
    self.maxNum = 999
    if ptb and ptb.maxNum then
      self.maxNum = ptb.maxNum
    end
    if ptb and ptb.minNum then
        self.minNum = ptb.minNum
    end
    if ptb and ptb.callback then
        self.callback = ptb.callback
    end
    if ptb and ptb.needFormat and ptb.needFormat == true then
        self.costItem = FormatItem(costItemTb,nil,true)
    end
    if ptb and ptb.buyNeedFormat and ptb.buyNeedFormat == false then
        self.buyItem = buyItem[1]
    end
    if ptb and ptb.coinPic then
        self.coinIsPic = ptb.coinPic
    end
    if ptb and ptb.btnLable then
        self.btnLable = ptb.btnLable
    end


    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.bgSize=size
    self.bgLayer:setContentSize(size)
    self:show()

    local titleLb = GetTTFLabel(getlocal("ac_rcxl3_dhTitle"), G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setColor(G_ColorWhite)
    titleLb:setPosition(ccp(self.bgSize.width / 2,self.bgSize.height - 22.5))
    self.bgLayer:addChild(titleLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-30,self.bgSize.height-23))
    self.bgLayer:addChild(self.closeBtn,2)

    self:showItem()
    
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

-- self.buyItem = buyItem
-- self.costItem = costItemTb
-- self.costItemNumTb = costItemNumTb
-- self.maxNum = 999
function acRcxl3ExchangeSDialog:showItem()

    local itemBg=LuaCCScale9Sprite:createWithSpriteFrameName("acRcxl3_cell.png",CCRect(25, 25, 5, 5),function()end)
    itemBg:setAnchorPoint(ccp(0.5,1))
    itemBg:setContentSize(CCSizeMake(self.size.width-20,240))
    itemBg:setPosition(ccp(G_getW(self.bgLayer)/2,self.size.height-50))
    self.bgLayer:addChild(itemBg,1)

    local costItemBg = G_addSp(itemBg, ccp(40,G_getH(itemBg)/2), "acRcxl3_itemBg.png", {anchorCcp=ccp(0,0.5)})
    local buyItemBg = G_addSp(itemBg, ccp(G_getW(itemBg)-40,G_getH(itemBg)/2), "acRcxl3_itemBg.png", {anchorCcp=ccp(1,0.5)})
    G_addSp(itemBg, ccp(G_getW(itemBg)/2,G_getH(itemBg)/2), "acRcxl3_arrow2.png", {anchorCcp=ccp(0.5,0.5)})

    local coinNum1,coinNum2,buyNum
    if self.costItem and #self.costItem == 1 then
        local costItem = self.costItem[1]
        local buyItem = self.buyItem
        if self.costItemNumTb and self.costItemNumTb[1] and self.coinIsPic == false then
            costItem.num = self.costItemNumTb[1]
        end

        buyNum = buyItem.num

        if self.coinIsPic == true then
            coinNum1 = self.costItemNumTb[1]
            local tempPic = G_addSp(costItemBg, ccp(G_getW(costItemBg)/2,G_getH(costItemBg)/2), self.costItem[1], {anchorCcp=ccp(0.5,0.5)})
            self.coinNumLb1 = G_addLb(tempPic, ccp(G_getW(tempPic)-2,2), "x"..coinNum1, 22, {anchorCcp=ccp(1,0)})
        else
            coinNum1 = costItem.num
            local a,b,c = G_addItem(costItemBg, self.layerNum+1, ccp(G_getW(costItemBg)/2,G_getH(costItemBg)/2), 100, costItem, {anchorCcp=ccp(0.5,0.5),isShowNum=true,isHideHasNum=true})
            self.coinNumLb1 = c
        end
        
        local d,e,f = G_addItem(buyItemBg, self.layerNum+1, ccp(G_getW(buyItemBg)/2,G_getH(buyItemBg)/2), 100, buyItem, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        self.buyNumLb = f
    elseif self.costItem and #self.costItem == 2 then
        local costItem1 = self.costItem[1]
        local costItem2 = self.costItem[2]
        local buyItem = self.buyItem
        if self.costItemNumTb and self.costItemNumTb[1] then
            costItem1.num = self.costItemNumTb[1]
        end
        if self.costItemNumTb and self.costItemNumTb[2] then
            costItem2.num = self.costItemNumTb[2]
        end
        coinNum1 = costItem1.num
        coinNum2 = costItem2.num
        buyNum = buyItem.num

        local a,b,c = G_addItem(costItemBg, self.layerNum+1, ccp(G_getW(costItemBg)/2-5,G_getH(costItemBg)/2), 80, costItem1, {anchorCcp=ccp(1,0.5),isShowNum=true,isHideHasNum=true})
        self.coinNumLb1 = c
        local d,e,f = G_addItem(buyItemBg, self.layerNum+1, ccp(G_getW(buyItemBg)/2,G_getH(buyItemBg)/2), 100, buyItem, {anchorCcp=ccp(0.5,0.5),isShowNum=true})
        self.buyNumLb = f
        local g,h,i = G_addItem(costItemBg, self.layerNum+1, ccp(G_getW(costItemBg)/2+5,G_getH(costItemBg)/2), 80, costItem2, {anchorCcp=ccp(0,0.5),isShowNum=true,isHideHasNum=true})
        self.coinNumLb2 = i
    end

    local descLb = G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer)/2,self.size.height-50-G_getH(itemBg)-25), getlocal("exchangeSmallDialog_desc1"), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5)})

    local function sliderTouch(handler,object) 
        local count = math.floor(object:getValue())  
        self.buyNum = count            
        if self.numLb then
            self.numLb:setString(count)
        end

        if self.coinNumLb1 and coinNum1 then
            self.coinNumLb1:setString("x"..(coinNum1*count))
        end
        if self.coinNumLb2 and coinNum2 then
            self.coinNumLb2:setString("x"..(coinNum2*count))
        end
        if self.buyNumLb and buyNum then
            self.buyNumLb:setString("x"..(buyNum*count))
        end
        
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setScale(1.1)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    
    slider:setMinimumValue(self.minNum)
    
    slider:setMaximumValue(self.maxNum)
    
    slider:setValue(self.minNum)
    slider:setPosition(ccp(self.size.width/2+70,descLb:getPositionY()-60))
    self.bgLayer:addChild(slider)


    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.minNum and valueNum <= self.maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        if self.maxNum then
            local numLen = string.len(self.maxNum)
            smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("youhua_buyNum"),getlocal("youhua_setPropNum"))
        end
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(1,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-4)
    numBg:setPosition(-55,slider:getContentSize().height/2)
    slider:addChild(numBg)
    
    self.numLb=GetTTFLabel(math.floor(slider:getValue()),G_t5)
    self.numLb:setAnchorPoint(ccp(0.5,0.5))
    self.numLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(self.numLb)
    
    local function touchAdd()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        slider:setValue(slider:getValue()+1);
    end
    
    local function touchMinus()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if slider:getValue()-1>0 then
            slider:setValue(slider:getValue()-1);
        end
    end

    G_addBtn(slider, self.layerNum, ccp(slider:getContentSize().width+20,slider:getContentSize().height/2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", touchAdd, {anchorCcp=ccp(0,0.5)})
    G_addBtn(slider, self.layerNum, ccp(-15,slider:getContentSize().height/2), "", "newUI_minBtn.png", "newUI_minBtn.png", touchMinus, {anchorCcp=ccp(1,0.5)})


    local function buyHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.callback then
            self.callback(self.buyNum)
        end
        self:close()
    end
    local btnStr = getlocal("buy")
    if self.btnLable ~= nil then
        btnStr = getlocal(self.btnLable)
    end
    local buyItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",buyHandler,2,btnStr,G_getLS(22,18))
    local buyMenu=CCMenu:createWithItem(buyItem)
    buyMenu:setPosition(ccp(self.size.width/2,60))
    buyMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(buyMenu,1)
  
end

function acRcxl3ExchangeSDialog:dispose()
    self = nil
    G_rp("public/acRcxl3/acRcxl3")
end
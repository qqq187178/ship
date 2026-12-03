-- 跨服军演 兑换小面板
crossDrillShopBuySD=newSmallDialog:new()

function crossDrillShopBuySD:new(item,callBack,sliderMax,costItem,sliderMin,btnStr,btnPic)
    
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.item = item
    nc.callBack = callBack
    nc.sliderMax = sliderMax
    nc.sliderMin = sliderMin
    nc.costItem = costItem
    nc.btnStr = btnStr
    nc.btnPic = btnPic

    G_ap("boatImage/newUI2/newUI_tankFactory")
    return nc
end

function crossDrillShopBuySD:disposeOther()
    G_rp("boatImage/newUI2/newUI_tankFactory")
end

-- 初始化内容，继承之后重写这个方法就行
function crossDrillShopBuySD:initContent()

    if self:checkCanRefresh() == false then
        do return end
    end

    if tolua.cast(self.contentBg, "CCSprite") == nil then
        do return end
    end

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local costNumMax = self.costItem.num
    local discountNumMax = self.sliderMax

    local itemNumLb
    local itemPic,temp,itemNumLb = G_addItem(self.contentBg, self.layerNum, ccp(20,bgHeight-30), 80, self.item, {anchorCcp=ccp(0,1),isShowNum=true})
    local itemName,itemDesc
    itemName = self.item.name
    itemDesc = getlocal(self.item.desc)

    G_addLb(self.contentBg, ccp(120,bgHeight-30), itemName, G_getLS(20,16), {anchorCcp=ccp(0,1)})
    G_addWrapLb(self.contentBg, ccp(120,bgHeight-70), itemDesc, G_getLS(20,16), bgWidth-140, {anchorCcp=ccp(0,1)})

    local scale = 0.33
    if self.costItem.pic == "IconGold.png" then
        scale = 1
    end
    local costItem = G_addSp(self.contentBg, ccp(bgWidth/2-40,90), self.costItem.pic, {anchorCcp=ccp(0,0.5),scale=scale})
    local costItemLb = G_addLb(costItem, ccp(G_getW(costItem)+5,G_getH(costItem)/2), costNumMax, 20/scale, {anchorCcp=ccp(0,0.5)})

    local costNum
    if discountNumMax then
        local function sliderTouch(handler,object)
            if self.slider then
                costNum = math.floor(self.slider:getValue())
                costItemLb:setString(math.floor(self.slider:getValue())*self.costItem.num)
                local getItemNum = self.item.num * math.floor(self.slider:getValue())
                itemNumLb:setString("x"..getItemNum)
                if self.lbNum then
                    self.lbNum:setString(math.floor(self.slider:getValue()).."/"..discountNumMax)
                end
            end
        end
        local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
        local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
        local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
        local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
        slider:setTouchPriority(-(self.layerNum+1)*20-10);
        slider:setIsSallow(true);
        if self.sliderMin <= self.sliderMax then
            slider:setMinimumValue(self.sliderMin);
        else
            slider:setMinimumValue(0);
        end
        self.slider=slider
    
        local maxNum=discountNumMax
        local sy=150
    
        local moveX = 140
        slider:setMaximumValue(maxNum)
        slider:setAnchorPoint(ccp(0.5,0.5))
        slider:setPosition(ccp(bgWidth/2+50,sy-3))
        slider:setTag(99)
        self.contentBg:addChild(slider,2)
      
        local function touchAdd()
            self.slider:setValue(self.slider:getValue()+1);
        end
    
        local function touchMinus()
            if self.slider:getValue()-1>=0 then
                self.slider:setValue(slider:getValue()-1);
            end
        end
    
        local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
        addSp:setAnchorPoint(ccp(1,0.5))
        addSp:setPosition(ccp(bgWidth-10,sy))
        self.contentBg:addChild(addSp,5)
        addSp:setTouchPriority(-(self.layerNum+1)*20-10);
    
        local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
        minusSp:setAnchorPoint(ccp(0,0.5))
        minusSp:setPosition(ccp(120,sy))
        self.contentBg:addChild(minusSp,5)
        minusSp:setTouchPriority(-(self.layerNum+1)*20-10);
    
        slider:setValue(1)

        local function resetSliderValue(valueNum)
            if valueNum and valueNum >= 0 and valueNum <= discountNumMax then
                slider:setValue(valueNum)
            end
        end

        local function touchNumBg(object,name,tag)
            local numLen = string.len(maxNum)
            smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("yh_inputNum_desc"))
        end

        local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_lbBkg.png",touchNumBg)
        numBg:setAnchorPoint(ccp(1,0.5))
        numBg:setTouchPriority(-(self.layerNum-1)*20-8)
        numBg:setPosition(-10,addSp:getContentSize().height/2)
        minusSp:addChild(numBg)

        self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..discountNumMax,18)
        self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
        self.lbNum:setAnchorPoint(ccp(0.5,0.5));
        numBg:addChild(self.lbNum,2)
    end


    local function close()
        self:close()
        if self.callBack then
            self.callBack(costNum)
        end
    end
    local btnStr = getlocal("buy")
    local btnPic = "newUI_btn1.png"
    if self.btnStr then
        btnStr = self.btnStr
    end
    if self.btnPic then
        btnPic = self.btnPic
    end
    G_addBtn(self.contentBg, self.layerNum+1, ccp(bgWidth/2,10), btnStr, btnPic, btnPic, close, {anchorCcp=ccp(0.5,0)})
end

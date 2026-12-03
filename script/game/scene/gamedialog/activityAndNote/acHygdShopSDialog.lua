acHygdShopSDialog=newSmallDialog:new()

function acHygdShopSDialog:new(item,callBack,sliderMax,costItem,sliderMin)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.item = item
    nc.callBack = callBack
    nc.sliderMax = sliderMax
    nc.sliderMin = sliderMin
    nc.costItem = costItem

    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function acHygdShopSDialog:initContent()
    local cfg = acHygdVoApi:getCfg()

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

    local itemPic
    if self.item.pool then
        itemPic = G_addSp(self.contentBg, ccp(20,bgHeight-50), "iconBg_blue.png", {anchorCcp=ccp(0,1),scale=0.8})
        itemPic = G_addSp(self.contentBg, ccp(20,bgHeight-50), self.item.pic, {anchorCcp=ccp(0,1),scale=0.8})
    else
        itemPic = G_addItem(self.contentBg, self.layerNum, ccp(20,bgHeight-50), 80, self.item, {anchorCcp=ccp(0,1),isShowNum=true})
    end
    local itemName,itemDesc
    if self.item.name then
        itemName = self.item.name
        itemDesc = getlocal(self.item.desc)
    else
        itemName = getlocal("ac_hygd_itemname_"..self.item.pool)
        itemDesc = getlocal("ac_hygd_itemdesc_"..self.item.pool)
    end

    G_addLb(self.contentBg, ccp(120,bgHeight-50), itemName, G_getLS(20,16), {anchorCcp=ccp(0,1)})
    G_addWrapLb(self.contentBg, ccp(120,bgHeight-90), itemDesc, G_getLS(20,16), bgWidth-140, {anchorCcp=ccp(0,1)})

    local scale = 0.33
    if self.costItem.pic == "IconGold.png" then
        scale = 1
    end
    local costItem = G_addSp(self.contentBg, ccp(bgWidth/2-40,90), self.costItem.pic, {anchorCcp=ccp(0,0.5),scale=scale})
    local costItemLb = G_addLb(costItem, ccp(G_getW(costItem)+5,G_getH(costItem)/2), costNumMax, 20/scale, {anchorCcp=ccp(0,0.5)})

    local discountNum,costNum
    if discountNumMax then
        costItem:setPositionX(bgWidth/2-100)
        local discountItem = G_addSp(self.contentBg, ccp(bgWidth/2+10,90), FormatItem(cfg.discountProp)[1].pic, {anchorCcp=ccp(0,0.5),scale=0.33})
        local discountItemLb = G_addLb(discountItem, ccp(G_getW(discountItem)+5,G_getH(discountItem)/2), discountNumMax, 20/0.33, {anchorCcp=ccp(0,0.5)})
        local function sliderTouch(handler,object)
            if self.slider then
                discountNum = math.floor(self.slider:getValue())
                costNum = costNumMax - discountNum
                costItemLb:setString(costNum)
                discountItemLb:setString(discountNum)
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
        slider:setPosition(ccp(bgWidth/2,sy-3))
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
        addSp:setPosition(ccp(bgWidth-40,sy))
        self.contentBg:addChild(addSp,5)
        addSp:setTouchPriority(-(self.layerNum+1)*20-10);
    
        local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
        minusSp:setAnchorPoint(ccp(0,0.5))
        minusSp:setPosition(ccp(40,sy))
        self.contentBg:addChild(minusSp,5)
        minusSp:setTouchPriority(-(self.layerNum+1)*20-10);
    
        slider:setValue(maxNum)
    else
        costNum = 0
        discountNum = 0
    end


    local function close()
        self:close()
        if self.callBack then
            self.callBack(costNum,discountNum)
        end
    end
    G_addBtn(self.contentBg, self.layerNum+1, ccp(bgWidth/2,10), getlocal("buy"), "newUI_btn1.png", "newUI_btn1.png", close, {anchorCcp=ccp(0.5,0)})
end

acUnitepowerSellDialog=newSmallDialog:new()
function acUnitepowerSellDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function newSmallDialog:initOtherParams(params)
    self.params = params.dataTb
end

-- 初始化内容，继承之后重写这个方法就行
function acUnitepowerSellDialog:initContent()
    local params = self.params
    local callBack = params.callBack
    local price=params.price
    local youhuiNum = params.youhuiNum
    local quanNum =params.quan
    local propItem = params.item
    local zheNum=params.zheNum

    local bw = self.dialogWidth
    local bh = self.dialogHeight

    G_addSp(self.contentBg, ccp(bw*0.5, bh-66), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1),childNum=0})
    local pIcon = G_addItem(self.contentBg, self.layerNum, ccp(bw*0.5, bh-165), 100, propItem, {showFdj=true,anchorCcp=ccp(0.5,0.5),touchNum=6, childNum=2})
    local pName = G_addLb(self.contentBg, ccp(bw*0.5, G_getPy(pIcon)-G_getH(pIcon)*0.5-10), propItem.name, G_getLS(20, 18), {anchorCcp=ccp(0.5,1), childNum=2, fColor=G_ColorBlue})

    local cellH=120
    local tipsBkg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_jtzg_shop_list.png",CCRect(10, 10, 2, 2),function ()end)
    tipsBkg:setContentSize(CCSizeMake(bw-20,cellH))
    tipsBkg:setAnchorPoint(ccp(0,1))
    tipsBkg:setPosition(ccp(5,G_getPy(pName)-G_getH(pName)-50))
    tipsBkg:setOpacity(180)
    self.contentBg:addChild(tipsBkg)

    local tipsLb1 = G_addWrapLb(tipsBkg, ccp(G_getW(tipsBkg)*0.5, G_getH(tipsBkg)*0.5+5), getlocal("activity_sgshop_daibiTip",{zheNum*100}), G_getLS(20, 18), 560, {anchorCcp=ccp(0.5,0), childNum=2, lbType="center", fColor=ccc3(244,135,57)})
    local tipsLb2 = G_addWrapLb(tipsBkg, ccp(G_getW(tipsBkg)*0.5, G_getH(tipsBkg)*0.5-5), getlocal("activity_sgshop_daibiTip2",{youhuiNum}), G_getLS(20, 18), 560, {anchorCcp=ccp(0.5,1), childNum=2, lbType="center"})

    local function sureHandler()
        print("click")
        PlayEffect(audioCfg.mouseClick)
        callBack()
        self:close()
    end
    local sureItem=GetButtonItem("newUI_btn4.png","newUI_btn4.png","newUI_btn4.png",sureHandler,2,getlocal("buy"),22)
    local sureMenu=CCMenu:createWithItem(sureItem);
    sureMenu:setPosition(ccp(bw*0.5,40))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-4);
    self.contentBg:addChild(sureMenu)

    local needPosY = 50
    local goldIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- goldIcon:setScale(0.8)
    goldIcon:setAnchorPoint(ccp(1,0))
    goldIcon:setPosition(ccp(sureItem:getContentSize().width*0.5-50,needPosY))
    sureItem:addChild(goldIcon,1)

    local costStr= GetTTFLabel(tonumber(price),25)
    costStr:setPosition(ccp(goldIcon:getPositionX()+goldIcon:getContentSize().width,needPosY))
    costStr:setAnchorPoint(ccp(1,0));
    sureItem:addChild(costStr,2)
    costStr:setColor(G_ColorRed)

    local rline = CCSprite:createWithSpriteFrameName("redline.jpg")
    rline:setScaleX(costStr:getContentSize().width / rline:getContentSize().width)
    rline:setAnchorPoint(ccp(1,0))
    rline:setPosition(ccp(goldIcon:getPositionX()+goldIcon:getContentSize().width,needPosY+10))
    sureItem:addChild(rline,1)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0))
    goldIcon2:setPosition(ccp(sureItem:getContentSize().width*0.5,needPosY))
    sureItem:addChild(goldIcon2,1)


    local halfStr = GetTTFLabel(tonumber(price-youhuiNum),25)
    halfStr:setPosition(ccp(goldIcon2:getPositionX()+goldIcon2:getContentSize().width,needPosY))
    halfStr:setAnchorPoint(ccp(0,0));
    sureItem:addChild(halfStr,2)
end

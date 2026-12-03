hcgcBuySp2Panel = smallDialog:new()
function hcgcBuySp2Panel:new()

    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.thisW = 540
    nc.thisH = 500

    return nc
end


function hcgcBuySp2Panel:dispose()
    self.thisW = nil
    self.thisH = nil
end

function hcgcBuySp2Panel:init(layerNum, callBack)
    
    self.layerNum = layerNum
    self.callBack=callBack

    self.bgSize=CCSizeMake(self.thisW, self.thisH)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 1, 1), function()end)
    self.bgLayer:setContentSize(CCSizeMake(self.thisW, self.thisH))
    self.bgLayer:setTouchPriority((-(self.layerNum - 1) * 20 - 2))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    local titleLb = GetTTFLabel(getlocal("hcgc_main_buy_sp2_title"), 23)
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
    
    self:initTableView()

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

function hcgcBuySp2Panel:initTableView()
    local iconBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5, self.thisH-55), "hggc_smallBkg.png", {anchorCcp=ccp(0.5,1)})
    G_addSp(iconBkg, ccp(G_getW(iconBkg)*0.5, G_getH(iconBkg)*0.5+20), "hcgc_icon_sp2.png", {anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(iconBkg, ccp(10, G_getH(iconBkg)*0.5-66), getlocal("hcgc_main_buy_sp2_desc", mergeFactoryCfg.buyResCost), 22, G_getW(iconBkg)-20, {anchorCcp=ccp(0,0.5), lbType="center"})

    self.buyNum=1
    self.costNum=mergeFactoryCfg.buyResCost[2]*self.buyNum
    local function buyFun()
        local function callFun()
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    hcgcVoApi:refreshData(sData.data.mergefactory)

                    local award={}
                    award.merge={}
                    award.merge[1]={}
                    award.merge[1]["sp2"]=self.buyNum*mergeFactoryCfg.buyResCost[1]
                    FormatItem2(award, nil, true)

                    playerVoApi:setGems(playerVoApi:getGems()-self.costNum)
                    
                    if self.callBack then
                        self.callBack()
                        self:close()
                    end
                end
            end
            socketHelper:mergefactory_buySp2(self.buyNum, self.costNum, onRequestEnd)
        end
        local bn=FormatNumber(self.buyNum*mergeFactoryCfg.buyResCost[1])
        local tipStr=getlocal("hcgc_main_buy_sp2_tips", {self.costNum, bn})
        G_checkGem(self.costNum,tipStr,self.layerNum,callFun)
    end

    local btnX=self.thisW*0.5
    local gemsp=G_addSp(self.bgLayer, ccp(btnX-5,90), "IconGold.png", {anchorCcp=ccp(1,0.5)})
    self.costLb=G_addLb(self.bgLayer, ccp(btnX-5,90), self.costNum, 20, {anchorCcp=ccp(0,0.5)})
    G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, 20), getlocal("buy"), "newUI_btn3.png","newUI_btn3.png", buyFun, {anchorCcp=ccp(0.5,0)})

    -- progress
    self.makeLb=nil
    local function sliderTouch(handler,object)
        if self.slider then
            local makeNum=math.floor(tonumber(self.slider:getValue()))
            self.buyNum=makeNum
            self.costNum=mergeFactoryCfg.buyResCost[2]*self.buyNum
            self.costLb:setString(self.costNum)
            local bn=FormatNumber(self.buyNum*mergeFactoryCfg.buyResCost[1])
            if self.makeLb then
                self.makeLb:setString(bn)
            end
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png");
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png");
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png");
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch);
    slider:setTouchPriority(-(self.layerNum-1)*20-3);
    slider:setMinimumValue(1);
    self.slider=slider

    local sx=self.thisW*0.5
    local sy=150
    slider:setValue(1)
    slider:setMaximumValue(100)
    slider:setPosition(ccp(sx,sy-3))
    slider:setTag(99)
    self.bgLayer:addChild(slider,2)
  
    local function touchAdd()
        self.slider:setValue(self.slider:getValue()+1);
    end

    local function touchMinus()
        if self.slider:getValue()-1>0 then
            self.slider:setValue(slider:getValue()-1);
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(sx+200,sy))
    self.bgLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-3);

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(sx-200,sy))
    self.bgLayer:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-3);

    local lbBkg=G_addSp(self.bgLayer, ccp(self.thisW*0.5,sy+30), "hcgc_slider_numBkg.png", {anchorCcp=ccp(0.5,0.5)})
    self.makeLb=G_addLb(lbBkg, G_getC(lbBkg), "1", 22, {anchorCcp=ccp(0.5,0.5)})
end



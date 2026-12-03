acMmmyUpgradeSD=newSmallDialog:new()

function acMmmyUpgradeSD:new(pid)
	local nc = {
    }
    setmetatable(nc, self)
    self.cjList = {{},{},{},{},{}}
    -- self.dialogHeight = 720
    -- self.dialogWidth = 540
    nc.pid = pid

	self.__index=self
	return nc
end

function acMmmyUpgradeSD:initContent()
	local vo = acMmmyVoApi:getAcVo()
    local cfg = acMmmyVoApi:getAcCfg()

    self.addTableViewForbidSp = true -- 增加屏蔽层
    
    local textBg = LuaCCScale9Sprite:createWithSpriteFrameName("acMmmy_s9Bg1.png",CCRect(10, 10, 1, 1),function ()end)
    textBg:setContentSize(CCSizeMake(self.dialogWidth-13,45))
    textBg:setOpacity(150)
    textBg:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-50))
    textBg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(textBg,1)

    local text
    if self.pid == "b1" then
        text = getlocal("acMmmy_lb14",{cfg.boxList[self.pid].upCost,getlocal("acMmmy_name_"..self.pid),1,getlocal("acMmmy_name_b"..(tonumber(RemoveFirstChar(self.pid)) + 1))})
    elseif self.pid == "b2" then
        text = getlocal("acMmmy_lb15",{cfg.boxList[self.pid].upCost,getlocal("acMmmy_name_"..self.pid),1,getlocal("acMmmy_name_b"..(tonumber(RemoveFirstChar(self.pid)) + 1)),1,getlocal("acMmmy_name_b"..(tonumber(RemoveFirstChar(self.pid)) + 2))})
    end

    G_addWrapLb(textBg, getCenterPoint(textBg), text, G_getLS(20,18), G_getW(textBg)-20, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})

    local boxBg1 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-100), "acMmmy_bg0.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(boxBg1, ccp(90,60), "acMmmy_box_"..self.pid..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.7})
    local rewardTb = FormatItem(cfg.boxList[self.pid].r)
    local itemW,itemS = 70,20
    local itemPosX,itemPosY = 332-(#rewardTb*itemW + (#rewardTb - 1)*itemS)/2,63
    for k, v in pairs(rewardTb) do
        G_addItem(boxBg1, self.layerNum, ccp(itemPosX,itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
        itemPosX = itemPosX + itemW + itemS
    end

    G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-245), "acMmmy_arrow.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    local boxBg2 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-290), "acMmmy_bg0.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addSp(boxBg2, ccp(90,60), "acMmmy_box_b"..(tonumber(RemoveFirstChar(self.pid)) + 1)..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.7})
    local rewardTb = FormatItem(cfg.boxList["b"..(tonumber(RemoveFirstChar(self.pid)) + 1)].r)
    local itemW,itemS = 70,20
    local itemPosX,itemPosY = 332-(#rewardTb*itemW + (#rewardTb - 1)*itemS)/2,63
    for k, v in pairs(rewardTb) do
        G_addItem(boxBg2, self.layerNum, ccp(itemPosX,itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
        itemPosX = itemPosX + itemW + itemS
    end

    if self.pid == "b1" then
        G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-435), "acMmmy_line.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    elseif self.pid == "b2" then
        G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-428), "acMmmy_or.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        local boxBg3 = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-455), "acMmmy_bg0.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-600), "acMmmy_line.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
        G_addSp(boxBg3, ccp(90,60), "acMmmy_box_b"..(tonumber(RemoveFirstChar(self.pid)) + 2)..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.7})
        local rewardTb = FormatItem(cfg.boxList["b"..(tonumber(RemoveFirstChar(self.pid)) + 2)].r)
        local itemW,itemS = 70,20
        local itemPosX,itemPosY = 332-(#rewardTb*itemW + (#rewardTb - 1)*itemS)/2,63
        for k, v in pairs(rewardTb) do
            G_addItem(boxBg3, self.layerNum, ccp(itemPosX,itemPosY), itemW, v, {anchorCcp=ccp(0,0.5), touchNum=5, isShowNum=true})
            itemPosX = itemPosX + itemW + itemS
        end
    end

    local selectNum = 0
    local maxNum = math.floor((vo[self.pid] or 0)/cfg.boxList[self.pid].upCost)
    local sliderPosY = 195

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..maxNum)
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("acMmmy_proBkg2.png")
    local spPr = CCSprite:createWithSpriteFrameName("acMmmy_pro2.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("acMmmy_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum+1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(1)
    self.slider=slider

    slider:setMaximumValue(maxNum)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(self.dialogWidth/2, sliderPosY-70)
    slider:setTag(99)
    slider:setScaleX(1.2)
    self.bgLayer:addChild(slider,3)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= maxNum then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= 1 then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("acMmmy_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(self.dialogWidth-80,slider:getPositionY())
    self.bgLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum+1)*20-6)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("acMmmy_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(80,addSp:getPositionY())
    self.bgLayer:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum+1)*20-6)

    slider:setValue(1)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= 1 and valueNum <= maxNum then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)

    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("acMmmy_lbBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(self.dialogWidth/2,sliderPosY-16)
    self.bgLayer:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..maxNum,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    local function sureFunc()
        if selectNum > 0 then
            local function requestCallBack()
                -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("acMmmy_lb7"),28)
                self:closeNew()
            end
            acMmmyVoApi:upgrade(self.pid,selectNum,requestCallBack)
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(165,65),getlocal("upgradeBuild",{}),"acMmmy_btn8.png","acMmmy_btn8.png",sureFunc,{fColor=nil,anchorCcp=ccp(0.5,0.5),touchNum=3})

    local function cancelFunc()
        self:closeNew()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(self.dialogWidth - 165,65),getlocal("cancel",{}),"acMmmy_btn2.png","acMmmy_btn2.png",cancelFunc,{fColor=nil,anchorCcp=ccp(0.5,0.5),touchNum=3})
end

function acMmmyUpgradeSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
	end
end

-- 情感见证 快捷赠送礼物弹板
acQgjzQuickSendSD=newSmallDialog:new()

function acQgjzQuickSendSD:new(selectCallBack,sendName,senduid,selectMax)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = selectCallBack
    nc.curSelectName = sendName
    nc.senduid = senduid
    nc.selectMax = selectMax

	return nc
end

function acQgjzQuickSendSD:disposeOther()

end

function acQgjzQuickSendSD:initContent()
    G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0, noTouch=true})

    local iconY = self.dialogHeight-135
    local iconW = 100
    local vo=acQgjzVoApi:getAcVo()
    local reward=FormatItem(vo.itemNeed)[1]

    local itemIcon = G_getItemIcon(reward, iconW, true, self.layerNum)
    itemIcon:setAnchorPoint(ccp(0.5, 0.5))
    itemIcon:setPosition(self.dialogWidth/2, iconY)
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-2);
    self.bgLayer:addChild(itemIcon, 1)
    self.lb_get = G_addLb(self.bgLayer, ccp(itemIcon:getPositionX()+iconW/2-5, itemIcon:getPositionY()-iconW/2+5), getlocal("fireLand_bloodNum", {reward.num}), G_getLS(20, 18), {anchorCcp=ccp(1, 0), childNum=2})


    -- 滑动条
    self.selectMin = 1
    local sliderX, sliderY = self.dialogWidth/2, 165
    local selectNum = 0

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.selectMax)
            end

            if self.lb_get then
                self.lb_get:setString(getlocal("fireLand_bloodNum", {reward.num*selectNum}))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-4)
    slider:setIsSallow(true)
    slider:setMinimumValue(self.selectMin)
    self.slider=slider

    slider:setMaximumValue(self.selectMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(sliderX, sliderY)
    slider:setTag(99)
    self.bgLayer:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.selectMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.selectMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(self.dialogWidth-80, sliderY)
    self.bgLayer:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-4)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(80,addSp:getPositionY())
    self.bgLayer:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-4)

    slider:setValue(self.selectMin)

    local function resetSliderValue(valueNum)
    end

    local function touchNumBg(object,name,tag)
    end

    local numBg = G_addSp(self.bgLayer,ccp(sliderX, sliderY + 50),"newUI_numBkg.png",{anchorCcp=ccp(0.5,0.5), childNum=3, noTouch=true})

    self.lbNum=G_addLb(numBg, getCenterPoint(numBg), math.floor(self.slider:getValue()).."/"..self.selectMax, 18, {anchorCcp=ccp(0.5,0.5),childNum=1})

    -- 被赠送人名字
    local nameSr = getlocal("ac_qgjz_lb20",{self.curSelectName})
    G_addLb(self.bgLayer, ccp(sliderX, sliderY+110), nameSr, G_getLS(20, 18), {anchorCcp=ccp(0.5,0.5),childNum=3,fColor=ccc3(249, 169, 98)})

    -- 确定按钮
    local function btnHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if selectNum <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_siren_shoRd_lb12"),28)
            do return end
        end

        if self.callBack then
            self.callBack(selectNum)
        end

        self:close()
    end

    local btnY = 55
    local btnConfirm = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("ac_qgjz_lb19"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3})
end
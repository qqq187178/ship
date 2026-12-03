-- 军团研发活动 提交报告
acJtyfDonateSD=newSmallDialog:new()

function acJtyfDonateSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acJtyfDonateSD:disposeOther()

end

function acJtyfDonateSD:initContent()

    local topBgSp = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-55), "newUI_bkg6.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth-16, self.dialogHeight-55-210), {anchorCcp=ccp(0.5,1), childNum=1})

    -- 提交道具
    local propItem = FormatItem(acJtyfVoApi:getCfg("sProp"), nil, true)[1]

    local iconSp = G_addItem(topBgSp, self.layerNum, ccp(55,G_getH(topBgSp)-90), 80, propItem, {anchorCcp=ccp(0.5,0.5), touchNum=5,isShowNum=false, childNum=1})

    G_addWrapLb(topBgSp, ccp(G_getPx(iconSp),G_getPy(iconSp)-50), getlocal("shipformation_get_prop_num",{acJtyfVoApi:getPropNum(propItem.key)}), G_getLS(20,16), 110, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=G_ColorEquipGreen})

    local limitMin, limitMax = 1, acJtyfVoApi:getPropNum(propItem.key)
    if limitMax < 1 then
        limitMin = limitMax
    end
    local selectNum = 0
    local sliderPosY = G_getPy(iconSp)

    local getScoreLb = G_addWrapLb(topBgSp, ccp(G_getW(topBgSp)/2,-40), getlocal("ac_jtyf_donateGet",{selectNum}), G_getLS(20,16), self.dialogWidth-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            
            if G_isNull(self.lbNum) == false then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..limitMax)
            end
            
            if G_isNull(getScoreLb) == false then
                getScoreLb:setString(getlocal("ac_jtyf_donateGet",{selectNum}))
            end
        end
    end
    local spBg = CCSprite:createWithSpriteFrameName("newUI_proBkg2.png")
    local spPr = CCSprite:createWithSpriteFrameName("newUI_pro2.png")
    local spPr1 = CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    local slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-6)
    slider:setIsSallow(true)
    slider:setMinimumValue(limitMin)
    slider:setScale(0.8)
    self.slider=slider

    slider:setMaximumValue(limitMax)
    slider:setAnchorPoint(ccp(0.5, 0.5))
    slider:setPosition(G_getW(topBgSp)-160, sliderPosY)
    slider:setTag(99)
    topBgSp:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= limitMax then
            self.slider:setValue(slider:getValue()+1)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= limitMin then
            self.slider:setValue(slider:getValue()-1)
        end
    end

    local addSp = G_addSp(topBgSp, ccp(G_getPx(slider)+130, G_getPy(slider)), "newUI_plusBtn.png", {touchNum=6, layerNum=self.layerNum, callFun=touchAdd, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local minusSp = G_addSp(topBgSp, ccp(G_getPx(slider)-130, G_getPy(slider)), "newUI_plusBtn.png", {touchNum=6, layerNum=self.layerNum, callFun=touchMinus, anchorCcp=ccp(0.5, 0.5), childNum=1})

    slider:setValue(limitMax)
    selectNum = math.floor(self.slider:getValue())

    local numBg = G_addSp(topBgSp, ccp(105, G_getPy(iconSp)), "newUI_bkg14.png", {noTouch=true,anchorCcp=ccp(0, 0.5), childNum=1, scale=1})

    self.lbNum = G_addLb(numBg, getCenterPoint(numBg), math.floor(self.slider:getValue()).."/"..limitMax, G_getLS(18, 18), {anchorCcp=ccp(0.5,0.5), childNum=1})

    local function btnHandler()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectNum < 1 then
            self:closeNew()
            do return end 
        end
        local function rCallBack()
            G_showTipsDialog(getlocal("ac_jtyf_donateTips2"))
            self:closeNew()
        end
        acJtyfVoApi:requestCommit(rCallBack,selectNum)
    end

    G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, 100), getlocal("acZqjl_task_btn1"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {useBtn6=true, touchNum=6, childNum=5, anchorCcp=ccp(0.5,0.5)})

    G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2,40), getlocal("ac_jtyf_donateTips"), G_getLS(20,16), self.dialogWidth-50, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
end
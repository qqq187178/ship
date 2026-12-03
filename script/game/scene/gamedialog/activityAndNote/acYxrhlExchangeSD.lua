acYxrhlExchangeSD=newSmallDialog:new()

function acYxrhlExchangeSD:new( callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.callBack = callBack
    nc.buyNum = 1

    G_ap("boatImage/newUI2/newUI_iconFlicker")
    G_ap("public/mecha/mechaImage_cpu")
    G_ap("public/mechaGame/mechaGameImg1")
    G_ap("public/acBsky/acBsky")

	return nc
end

function acYxrhlExchangeSD:disposeOther()
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rp("public/mecha/mechaImage_cpu")
    G_rp("public/mechaGame/mechaGameImg1")
    G_rp("public/acBsky/acBsky")
end

function acYxrhlExchangeSD:addSelectContent()
    local vo = acYxrhlVoApi:getAcVo()
    local acCfg = acYxrhlVoApi:getCfg()
    if self.contentLayer and G_isNull(self.contentLayer) == false then
        self.slider = nil
        self.lbNum = nil
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = CCLayer:create()
    self.contentLayer:setAnchorPoint(ccp(0,0))
    self.contentLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.contentLayer, 2)

    self.selectMin = 1

    -- 滑动条    
    local bgH = 130
    local bgWidth = self.dialogWidth-15
    local sliderBg = G_addScale9Sp(self.contentLayer, ccp(self.dialogWidth/2, 120), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(bgWidth, bgH), {anchorCcp=ccp(0.5, 0), chilNum=1})
    local sliderX = 320
    local selectNum = 0
    local priceLb

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if priceLb then
                local totalCost = self:getCostNum(math.floor(self.slider:getValue()))
                priceLb:setString(totalCost)
            end

            if self.lbNum then
                local canNum = math.floor(self.slider:getValue())
                self.lbNum:setString(canNum.."/"..self.selectMax)
                local useInfo=self:getExchageParm(canNum).use
                self.lb1:setString("x"..useInfo.p1)
                self.lb2:setString("x"..useInfo.p2)
                self.lb3:setString("x"..useInfo.p3)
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
    slider:setPosition(sliderX, bgH/2)
    slider:setTag(99)
    sliderBg:addChild(slider,2)
  
    local function touchAdd()
        if (self.slider:getValue()+1) <= self.selectMax then
            local canNum = math.floor(self.slider:getValue())+1
            self.slider:setValue(canNum)
            local useInfo=self:getExchageParm(canNum).use
            self.lb1:setString("x"..useInfo.p1)
            self.lb2:setString("x"..useInfo.p2)
            self.lb3:setString("x"..useInfo.p3)
        end
    end

    local function touchMinus()
        if (self.slider:getValue()-1) >= self.selectMin then
            local canNum = math.floor(self.slider:getValue())-1
            self.slider:setValue(canNum)
            local useInfo=self:getExchageParm(canNum).use
            self.lb1:setString("x"..useInfo.p1)
            self.lb2:setString("x"..useInfo.p2)
            self.lb3:setString("x"..useInfo.p3)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setAnchorPoint(ccp(0.5,0.5))
    addSp:setPosition(bgWidth-45,slider:getPositionY())
    sliderBg:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-4)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setAnchorPoint(ccp(0.5,0.5))
    minusSp:setPosition(155,addSp:getPositionY())
    sliderBg:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-4)

    slider:setValue(self.selectMin)

    local function resetSliderValue(valueNum)
        if valueNum and valueNum >= self.selectMin and valueNum <= self.dataTb.selectMax then
            slider:setValue(valueNum)
        end
    end

    local function touchNumBg(object,name,tag)
        -- local numLen = string.len(self.selectMax)
        -- smallDialog:showSetNumDialog("aD_smallBg.png", CCSizeMake(550,400),CCRect(134, 100, 2, 1),true,self.layerNum+1,numLen,resetSliderValue,getlocal("yh_inputNum_title"),getlocal("tactical_input_title"))
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",touchNumBg)
    numBg:setAnchorPoint(ccp(0.5,0.5))
    numBg:setTouchPriority(-(self.layerNum-1)*20-7)
    numBg:setPosition(80,slider:getPositionY())
    sliderBg:addChild(numBg,3)

    self.lbNum=GetTTFLabel(math.floor(self.slider:getValue()).."/"..self.selectMax,18)
    self.lbNum:setPosition(numBg:getContentSize().width/2,numBg:getContentSize().height/2)
    self.lbNum:setAnchorPoint(ccp(0.5,0.5))
    numBg:addChild(self.lbNum,2)

    -- 购买按钮
    local function exchangeHandler(tag, obj)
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

        local costGems = self:getCostNum(selectNum)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                acYxrhlVoApi:updateData(sData.data.yxrhl)
                FormatItem2(sData.data.yxrhl.reward, true, true)
                if self.callBack then
                    self.callBack()
                end

                if self.selectMax==99 then
                    playerVoApi:setGems(playerVoApi:getGems()-costGems)
                    G_dadian2("acYxrhl_rh_gold",selectNum)
                else
                    G_dadian2("acYxrhl_rh",selectNum)
                end
                self:close()
            end
        end
        local function buy()
            local tb = self:getExchageParm(selectNum)
            socketHelper:yxrhl_compose(tb.use, tb.useGem, tb.num, tb.chid, callback)
        end

        local hasNum = playerVoApi:getGems()
        if self.selectMax==99 and hasNum<costGems then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("notEnoughGem"),30)
        else
            buy()
        end
    end

    local btnY = 45
    local btnBuy = G_addBtn(self.contentLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("activity_loversDay_tab2"), "newUI_btn5.png", "newUI_btn5.png", exchangeHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3})

    if self.selectMax==99 then
        local costNum = self:getCostNum(1)
        local hasNum = playerVoApi:getGems()
        G_addSp(self.contentLayer, ccp(self.conW*0.5-10, 80), "IconGold.png", {anchorCcp=ccp(1,0.5), childNum=1})
        priceLb = G_addLb(self.contentLayer, ccp(self.conW*0.5-10, 80), costNum, 20, {anchorCcp=ccp(0, 0.5), childNum=1})
        if hasNum < costNum then
            priceLb:setColor(G_ColorRed)
        end
    end
end

function acYxrhlExchangeSD:getExchageParm(num)
    local vo = acYxrhlVoApi:getAcVo()
    local cfg = acYxrhlVoApi:getCfg()
    local costItemTb = FormatItem(cfg.comcost,true,true)
    local needNum1 = costItemTb[1].num * num - vo.p1
    local costNum1 = needNum1>0 and  needNum1*cfg.cost[1] or 0
    local needNum2 = costItemTb[2].num * num - vo.p2
    local costNum2 = needNum2>0 and  needNum2*cfg.cost[2] or 0
    local needNum3 = costItemTb[3].num * num - vo.p3
    local costNum3 = needNum3>0 and  needNum3*cfg.cost[3] or 0

    local selectId = G_getCache("ac_yxrhl_select_idx"..vo.st)
    return {
        use={
            p1=needNum1>0 and costItemTb[1].num*num-needNum1 or costItemTb[1].num*num,
            p2=needNum2>0 and costItemTb[2].num*num-needNum2 or costItemTb[2].num*num,
            p3=needNum3>0 and costItemTb[3].num*num-needNum3 or costItemTb[3].num*num
        },
        useGem = {p1=costNum1, p2=costNum2, p3=costNum3},
        num = num,
        chid = selectId
    }
end

function acYxrhlExchangeSD:getCostNum(num)
    local costTb = self:getExchageParm(num).useGem
    return costTb.p1 + costTb.p2 + costTb.p3
end

function acYxrhlExchangeSD:initContent()
    local vo = acYxrhlVoApi:getAcVo()
    local acCfg = acYxrhlVoApi:getCfg()
    self.iconY = 322

    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})
    
    local costItemTb = FormatItem(acCfg.comcost,true,true)
    local item=G_addItem(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2-136, self.iconY), 100, costItemTb[1], {anchorCcp=ccp(0.5,0.5),touchNum=2, isShowNum=true, numTag=11})
    self.lb1 = tolua.cast(item:getChildByTag(11), "CCLabelTTF")
    local item=G_addItem(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, self.iconY), 100, costItemTb[2], {anchorCcp=ccp(0.5,0.5),touchNum=2, isShowNum=true, numTag=11})
    self.lb2 = tolua.cast(item:getChildByTag(11), "CCLabelTTF")
    local item=G_addItem(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2+136, self.iconY), 100, costItemTb[3], {anchorCcp=ccp(0.5,0.5),touchNum=2, isShowNum=true, numTag=11})
    self.lb3 = tolua.cast(item:getChildByTag(11), "CCLabelTTF")

    self.selectMax = math.min(math.floor(vo.p1/costItemTb[1].num), math.floor(vo.p2/costItemTb[2].num), math.floor(vo.p3/costItemTb[3].num), 30)
    if self.selectMax==0 then
        self.selectMax=99
    end
    
    -- 选择数量的部分
    self:addSelectContent()
end
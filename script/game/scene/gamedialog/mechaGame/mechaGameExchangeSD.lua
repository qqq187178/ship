-- 机甲领地玩法 商店兑换弹板
mechaGameExchangeSD=newSmallDialog:new()

function mechaGameExchangeSD:new(shopIndex, callBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    nc.shopIndex = shopIndex
    nc.callBack = callBack
    nc.buyNum = 1
    nc.selectPoolIndex = 1

    G_ap("boatImage/newUI2/newUI_iconFlicker")
    G_ap("public/mecha/mechaImage_cpu")

	return nc
end

function mechaGameExchangeSD:disposeOther()
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rp("public/mecha/mechaImage_cpu")
end

-- 获得奖励提示 idTb -- 芯片的唯一id
function mechaGameExchangeSD:showRewardTips(rData, idTb)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        FormatItem2(rData, true, false)

        self:close()
    end
    local effBg = G_addScale9Sp(self.effLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=5, layerNum=self.layerNum, callFun=bgTouch})

    local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-25
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})

    local rNum = SizeOfTable(rData)
    local iconW=100
    local iconBeginY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
    local eachLineNum = 5
    local interVertical = 10

    if rNum > 5 then
        iconW = 80
        iconInterval = 30
        iconBeginY=bh-105

        sxIcon=G_getCenterSx(bw, iconW, 5, iconInterval)
    end

    if self.shopCfg.chooseLimit and rNum > 15 then
        local tvY = 45
        local tvH = 260
        local tvSize = CCSizeMake(bw, tvH)
        local lineNum = math.ceil(rNum)/5
        local cellH = iconW+iconInterval
        local function tvCallBack(handler,fn,index,cel)
            if fn=="numberOfCellsInTableView" then
                return lineNum
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(bw,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for i = 1, eachLineNum, 1 do
                    local rIndex = index*eachLineNum + i

                    local rInfo = FormatItem(rData[rIndex])[1]
    
                    local uniqueKey = idTb[rIndex]

                    local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                    showIcon:setAnchorPoint(ccp(0.5, 0.5))
                    local iconY = cellH/2
                    local numRemainder = i%eachLineNum
                    if numRemainder == 0 then
                        numRemainder = 5
                    end
                    local iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                    showIcon:setPosition(ccp(iconX, iconY))
                    showIcon:setTouchPriority(-(self.layerNum-1)*20-7)
            
                    if uniqueKey and uniqueKey ~= 0 then
                        local function showChipsDetail()
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
            
                            mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                        end
                        G_addScale9Sp(cell, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=8, layerNum=self.layerNum, callFun=showChipsDetail})
                        -- 装配程式的标志
                        local cardVo = mechaVoApi:getCardList(uniqueKey)
                        if cardVo and cardVo.equipedPr then
                            local proCfg = mechaVoApi:getPrCfg(cardVo.equipedPr)
                            local equipFlagSp = G_addSp(cell, ccp(iconX, iconY-iconW/2), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})
                        end
                    end
                    
                    cell:addChild(showIcon, 1)

                    -- 橙色品质的芯片需要加流光
                    local cfg = mechaVoApi:getCardCfg(rInfo.key)
                    if cfg and cfg.quality >= 4 then
                        G_addOneEff(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end
            
                    local numLb=G_addLb(cell, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded" then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
        tv:setMaxDisToBottomOrTop(100)
        tv:setPosition(0, tvY)
        rBg:addChild(tv, 2)

        G_addScale9Sp(rBg, ccp(0, 0), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(bw, bh), {anchorCcp=ccp(0, 0), childNum=1, opacity=0, touchNum=6, layerNum=self.layerNum})

        -- 防止点穿
        local touchBlockTop=G_addScale9Sp(rBg, ccp(bw/2, tvY+tvSize.height), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=bgTouch})
        local touchBlockBottom=G_addScale9Sp(rBg, ccp(bw/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=bgTouch})
    else

        for k, v in pairs(rData) do
            local rInfo = FormatItem(v)[1]
    
            local uniqueKey = idTb[k]
    
            local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
            showIcon:setAnchorPoint(ccp(0.5, 0.5))
            local iconX = sxIcon+(k-1)*(iconW+iconInterval)
            local iconY = iconBeginY
            if rNum > 5 then
                local numRemainder = k%eachLineNum
                local numQuotient = math.ceil(k/eachLineNum)
                if numRemainder == 0 then
                    numRemainder = 5
                end
                iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                iconY = iconBeginY - (numQuotient - 1) * (interVertical+iconW)
            end
            showIcon:setPosition(ccp(iconX, iconY))
            showIcon:setTouchPriority(-(self.layerNum-1)*20-6)
    
            if uniqueKey and uniqueKey ~= 0 then
                local function showChipsDetail()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
    
                    mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                end
                G_addScale9Sp(rBg, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=7, layerNum=self.layerNum, callFun=showChipsDetail})

                -- 装配程式的标志
                local cardVo = mechaVoApi:getCardList(uniqueKey)
                if cardVo and cardVo.equipedPr then
                    local proCfg = mechaVoApi:getPrCfg(cardVo.equipedPr)
                    local equipFlagSp = G_addSp(rBg, ccp(iconX, iconY-iconW/2), "mechaCR_proEquip"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5,0), childNum=3})
                end
            end
            rBg:addChild(showIcon, 1)

            -- 橙色品质的芯片需要加流光
            local cfg = mechaVoApi:getCardCfg(rInfo.key)
            if cfg and cfg.quality >= 4 then
                G_addOneEff(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
    
            local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
        end
    
    end

    G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
end

function mechaGameExchangeSD:addSelectContent()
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

    local acVo = activityVoApi:getActivityVo("xplr")
    local curUseAddLimit = 0
    local cfgLimit
    if acVo and activityVoApi:isStart(acVo) == true and self.shopIndex == 2 and acXplrVoApi then
        curUseAddLimit = acVo.al or 0
        acStart = true
        cfgLimit = acXplrVoApi:getAcCfg("addLimit")
    end

    self.shopInfo = mechaGameVoApi:getShopBuyData()
    local buyLimit = self.shopCfg.buyLimit
    local curBuyNum = self.shopInfo[self.shopIndex]
    local ownNum = mechaGameVoApi:getItemNum(self.costProp.key)
    if self.costProp.type == "u" and self.costProp.key == "gems" then
        ownNum = playerVoApi:getGems()
    end

    local leftBuyNum = buyLimit - curBuyNum
    if self.shopIndex == 2 and cfgLimit then
        local commonLeftTimes = math.max(0, leftBuyNum)
        if curUseAddLimit >= 0 then
            leftBuyNum = math.max(0, cfgLimit-curUseAddLimit+commonLeftTimes)                
        end
    end

    self.selectMin = 1
    local maxCanBuyNum = self:getMaxBuyNum()
    local maxExchangeNum = maxCanBuyNum
    if self.shopCfg.chooseLimit then
        maxExchangeNum = math.min(self.shopCfg.chooseLimit, maxCanBuyNum)
    end
    self.selectMax = math.max(1, maxExchangeNum)

    -- 滑动条    
    local bgH = 130
    local bgWidth = self.dialogWidth-15
    local sliderBg = G_addScale9Sp(self.contentLayer, ccp(self.dialogWidth/2, 120), "newUI_bkg9.png", CCRect(14,14,1,1), CCSizeMake(bgWidth, bgH), {anchorCcp=ccp(0.5, 0), chilNum=1})
    local sliderX = 320
    local selectNum = 0
    local priceLb, priceLb2, redlineSp

    local function sliderTouch(handler,object)
        if self.slider then
            selectNum = math.floor(self.slider:getValue())
            if priceLb and self.costProp then
                local totalCost = self:getTotalPrice(math.floor(self.slider:getValue()), true)
                priceLb:setString(totalCost)

                if redlineSp then
                    redlineSp:setScaleX(G_getW(priceLb)/4)
                end
            end

            if priceLb2 and self.costProp then
                local totalCost = self:getTotalPrice(math.floor(self.slider:getValue()))
                priceLb2:setString(totalCost)
            end

            if self.lbNum then
                self.lbNum:setString(math.floor(self.slider:getValue()).."/"..self.selectMax)
            end
        end
        if self.shopIndex == 4 and self.buyLb4 then
            self.getProp.num = selectNum
            self.buyLb4:setString(getlocal("fireLand_bloodNum", {selectNum}))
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

        local totalCost, useDisNum = self:getTotalPrice(selectNum)

        local function buyCallback(sData)
            if G_checkCanRrefreshAfterRequest(self) == true then
                if self.costProp.type == "u" and self.costProp.key == "gems" then
                    playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                end

                local acVo = activityVoApi:getActivityVo("xplr")
                if acVo and activityVoApi:isStart(acVo) == true and acXplrVoApi and self.shopIndex == 2 then
                    if useDisNum and useDisNum > 0 and acXplrVoApi:checkPriUnlock(2) == true then
                        acVo:refreshExchangeNum(useDisNum)
                    end
                    if selectNum > 0 then
                        local buyLimit = self.shopCfg.buyLimit
                        local commonLeftBuyNum = math.max(0, buyLimit - self.shopInfo[self.shopIndex])
                        if selectNum > commonLeftBuyNum then
                            local useLimitNum = selectNum - commonLeftBuyNum
                            acVo:refreshAddLimit(useLimitNum)
                        end
                    end
                end

                if self.callBack then
                    self.callBack()
                end

                -- 奖励提示
                if self.shopIndex == 4 then
                    local getProp = FormatItem(self.shopCfg.get)
                    FormatItem2(getProp, false, true, selectNum, nil, nil, true)
                    self:close()
                    do return end
                else
                    if sData.data.reward then
                        self:showRewardTips(sData.data.reward, sData.data.ids)
                    end
                end

                self:addSelectContent()
            end
        end
        local function buy()
            mechaGameVoApi:shopBuy(self.shopIndex, self.selectPoolIndex, selectNum, buyCallback)
        end

        if self.costProp.type == "u" and self.costProp.key == "gems" then
            G_checkGem(totalCost,getlocal("ac_jhxg_lb4",{totalCost}),self.layerNum+1,buy)
        else
            local ownNum = mechaGameVoApi:getItemNum(self.costProp.key)
            if ownNum < self.price then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.costProp.name}))
            else
                buy()
            end
        end
    end

    local btnY = 45
    local btnBuy = G_addBtn(self.contentLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("activity_loversDay_tab2"), "newUI_btn5.png", "newUI_btn5.png", exchangeHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3})
    if btnBuy then
        btnBuy:setEnabled(leftBuyNum > 0)
    end

    -- 价格展示
    local nodew = 0
    local costNode=CCNode:create()
    costNode:setAnchorPoint(ccp(0.5, 0.5))
    costNode:setPosition(ccp(self.dialogWidth/2, btnY+47))
    self.contentLayer:addChild(costNode, 1)

    local coinIcon = G_getItemIcon(self.costProp, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    coinIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    coinIcon:setAnchorPoint(ccp(nodew, 0.5))
    coinIcon:setPosition(0, 0)
    costNode:addChild(coinIcon, 1)
    nodew = nodew + 45
    
    priceLb = G_addLb(costNode, ccp(nodew, 0), self.price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    if ownNum < self.price then
        priceLb:setColor(G_ColorRed)
        -- btnBuy:setEnabled(false)
    end
    nodew = nodew + G_getW(priceLb) 
    costNode:setContentSize(CCSizeMake(nodew,1))

    -- 折扣价格
    if self.shopIndex == 3 then
        local disCountNum = self.shopCfg.discountNums
        local disCountPrice = self.shopCfg.discountCost

        local leftDisCountNum = math.max(0, disCountNum - curBuyNum)
        if leftDisCountNum > 0 then
            redlineSp = G_addSp(priceLb, ccp(0, G_getH(priceLb)/2), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=G_getW(priceLb)/4, childNum=3})

            priceLb2 = G_addLb(self.contentLayer, ccp(costNode:getPositionX()+nodew/2+30, costNode:getPositionY()), disCountPrice, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorGreenNew})

            if ownNum < disCountPrice then
                priceLb2:setColor(G_ColorRed)
            end
        end
    elseif self.shopIndex == 2 then
        local acVo = activityVoApi:getActivityVo("xplr")
        if acVo and activityVoApi:isStart(acVo) == true and acXplrVoApi then
            local priIndex = 2
            local priUnlock = acXplrVoApi:checkPriUnlock(priIndex)
            if priUnlock == true then
                local priCfg = acXplrVoApi:getAcCfg("privilegeList")[priIndex]
                local discountNums = priCfg.value[1]
                local curBuyNum_dis = acVo.pr1 or 0
                local leftDisCountNum = math.max(0, discountNums - curBuyNum_dis)
                if leftDisCountNum > 0 then
                    redlineSp = G_addSp(priceLb, ccp(0, G_getH(priceLb)/2), "redline.jpg", {anchorCcp=ccp(0,0.5), scaleX=G_getW(priceLb)/4, childNum=3})

                    local costP = FormatItem(self.shopCfg.cost)[1]
                    local needPNum = costP.num * (1 - priCfg.value[2])
                    priceLb2 = G_addLb(self.contentLayer, ccp(costNode:getPositionX()+nodew/2+30, costNode:getPositionY()), needPNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=G_ColorGreenNew})

                    if ownNum < needPNum then
                        priceLb2:setColor(G_ColorRed)
                    end
                end
            end
        end
    end
end

-- 当前选中数量的商品需要消耗资源的总量
function mechaGameExchangeSD:getTotalPrice(selectNum, isOriPrice)
    local totalCost = 0
    local useDisNum = 0 -- 按折扣价购买的次数

    if self.shopIndex == 1 or self.shopIndex == 4 then
        totalCost = selectNum*self.price
    elseif self.shopIndex == 2 then
        if isOriPrice == true then
            totalCost = selectNum*self.price
        else
            -- 当前已经购买的数量
            local curBuyNum = self.shopInfo[self.shopIndex]

            local acVo = activityVoApi:getActivityVo("xplr")
            if acVo and activityVoApi:isStart(acVo) == true and acXplrVoApi then
                local priIndex = 2
                local priUnlock = acXplrVoApi:checkPriUnlock(priIndex)
                if priUnlock == true then
                    local priCfg = acXplrVoApi:getAcCfg("privilegeList")[priIndex]
                    local disCountNum = priCfg.value[1]
                    local costP = FormatItem(self.shopCfg.cost)[1]
                    local curBuyNum_dis = acVo.pr1 or 0

                    local disCountPrice = costP.num * (1 - priCfg.value[2])
                    local leftDisCountNum = math.max(0, disCountNum - curBuyNum_dis)

                    if leftDisCountNum > 0 then
                        if selectNum > leftDisCountNum then
                            totalCost = leftDisCountNum*disCountPrice + (selectNum-leftDisCountNum)*self.price
                        else
                            totalCost = selectNum*disCountPrice
                        end

                        useDisNum = math.min(leftDisCountNum, selectNum)
                    else
                        totalCost = selectNum*self.price
                    end
                end
            end
        end
    else
        if isOriPrice == true then
            totalCost = selectNum*self.price
        else
            -- 当前已经购买的数量
            local curBuyNum = self.shopInfo[self.shopIndex]
            local disCountNum = self.shopCfg.discountNums
            local disCountPrice = self.shopCfg.discountCost

            local leftDisCountNum = math.max(0, disCountNum - curBuyNum)
            if leftDisCountNum > 0 then
                if selectNum > leftDisCountNum then
                    totalCost = leftDisCountNum*disCountPrice + (selectNum-leftDisCountNum)*self.price
                else
                    totalCost = selectNum*disCountPrice
                end
            else
                totalCost = selectNum*self.price
            end

        end        
    end

    return totalCost, useDisNum
end

-- 获取商品可以购买的最大数量
function mechaGameExchangeSD:getMaxBuyNum()

    local acVo = activityVoApi:getActivityVo("xplr")
    local curUseAddLimit = 0 -- 已经用掉的额外增加次数

    local leftDisNum = 0 -- 剩余折扣个数
    local disCountPrice_ac -- 折扣价格
    local acStart = false
    if acVo and activityVoApi:isStart(acVo) == true and self.shopIndex == 2 and acXplrVoApi then
        acStart = true

        curUseAddLimit = acVo.al or 0

        -- 剩余折扣个数的判断
        local priIndex = 2
        if acXplrVoApi:checkPriUnlock(priIndex) == true then
            local priCfg = acXplrVoApi:getAcCfg("privilegeList")[priIndex]
            local disCountNum = priCfg.value[1]
            local curBuyNum_dis = acVo.pr1 or 0

            disCountPrice_ac = self.price * (1 - priCfg.value[2])
            leftDisNum = math.max(0, disCountNum - curBuyNum_dis)
        end
    end

    local buyLimit = self.shopCfg.buyLimit
    local curBuyNum = self.shopInfo[self.shopIndex]
    local ownCoinNum = mechaGameVoApi:getItemNum(self.costProp.key) -- 拥有代币数量
    if self.costProp.type == "u" and self.costProp.key == "gems" then
        ownCoinNum = playerVoApi:getGems()
    end

    local leftBuyNum = buyLimit - curBuyNum -- 剩余可购买数量

    local maxCanBuyNum = 0
    if self.shopIndex == 2 and acStart == true then
        local cfgLimit = acXplrVoApi:getAcCfg("addLimit")
        local commonLeftTimes = math.max(0, buyLimit-curBuyNum)
        if curUseAddLimit >= 0 then
            leftBuyNum = math.max(0, cfgLimit-curUseAddLimit+commonLeftTimes)                
        end

        if leftDisNum > 0 then
            local curBuyNum = self.shopInfo[self.shopIndex]

            local num1 = math.min(leftBuyNum, math.floor(ownCoinNum/disCountPrice_ac)) -- 可以用折扣价格购买的商品最大数量
            maxCanBuyNum = maxCanBuyNum + num1

            if leftBuyNum - num1 > 0 then -- 剩余的可以用原价购买的道具数量
                local leftCoinNum = ownCoinNum - num1*disCountPrice_ac
                local num2 = math.min(leftBuyNum - num1, math.floor(leftCoinNum/self.price)) 
                maxCanBuyNum = maxCanBuyNum + num2
            end
        else
            maxCanBuyNum = math.min(leftBuyNum, math.floor(ownCoinNum/self.price))
        end        
    elseif self.shopIndex == 3 then
        local curBuyNum = self.shopInfo[self.shopIndex]
        local disCountNum = self.shopCfg.discountNums
        local disCountPrice = self.shopCfg.discountCost

        local leftDisCountNum = math.max(0, disCountNum - curBuyNum)
        if leftDisCountNum > 0 then
            local num1 = math.min(leftDisCountNum, math.floor(ownCoinNum/disCountPrice)) -- 可以用折扣价格购买的商品最大数量
            maxCanBuyNum = maxCanBuyNum + num1

            if leftBuyNum - num1 > 0 then -- 剩余的可以用原价购买的道具数量
                local leftCoinNum = ownCoinNum - num1*disCountPrice
                local num2 = math.min(leftBuyNum - num1, math.floor(leftCoinNum/self.price)) 
                maxCanBuyNum = maxCanBuyNum + num2
            end
        else
            maxCanBuyNum = math.min(leftBuyNum, math.floor(ownCoinNum/self.price))
        end
    else
        maxCanBuyNum = math.min(leftBuyNum, math.floor(ownCoinNum/self.price))
    end

    return maxCanBuyNum
end

function mechaGameExchangeSD:initContent()

    self.iconY = 305
    self.shopCfg = mechaGameVoApi:getShopPoolCfg(self.shopIndex)
    local costProp = FormatItem(self.shopCfg.cost)[1] -- 消耗的道具信息
    self.costProp = costProp
    self.price = costProp.num -- 总价需要处理一下

    -- 奖池展示
    local iconW = 80
    local iconInterval = 20

    local iconList = self.shopCfg.icon
    local len = iconList and #iconList or 0
    local iconBeginX = (self.dialogWidth - iconW*len - (iconInterval)*(len-1))/2+iconW/2

    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})
    local topDescStr = getlocal("mechaGame_lb_exchangeDesc1")
    if len > 0 then
        topDescStr = getlocal("mechaGame_lb_exchangeDesc2")
    elseif self.shopIndex == 4 then
        topDescStr = getlocal("exchangeSmallDialog_desc1")
    end
    local topDescLb = G_addWrapLb(topBg, ccp(G_getW(topBg)/2, G_getH(topBg)-20), topDescStr, G_getLS(20,16), G_getW(topBg) - 10, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})

    if len > 1 then
        -- 选中框
        local selectSp = G_addSp(self.bgLayer,ccp(iconBeginX, self.iconY),"mechaGame_frameSelect.png",{anchorCcp=ccp(0.5,0.5), childNum=6})

        local function picTouch(a, b, tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            self.selectPoolIndex = tag
            selectSp:setPositionX(iconBeginX + (tag-1)*(iconW+iconInterval))
        end

        for i = 1, #iconList, 1 do
            local iconX = iconBeginX + (i-1)*(iconW+iconInterval)

            local iconBg = G_addSp(self.bgLayer,ccp(iconX, self.iconY), "mecha_cardCellBg.png", {anchorCcp=ccp(0.5,0.5), childNum=3, layerNum=self.layerNum, touchNum=3, callFun=picTouch, tag=i, scale=0.8})
            local iconBg2 = G_addSp(self.bgLayer,ccp(iconX, self.iconY), "mecha_cpuIconBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=4, scale=0.85})

            local poolPic = "mecha_cpuIcon"..self.shopCfg.icon[i]..".png"
            self["poolIcon"..i] = G_addSp(self.bgLayer,ccp(iconX, self.iconY),poolPic,{anchorCcp=ccp(0.5,0.5), childNum=5, noTouch=true, scale=0.4})

        end
    elseif self.shopIndex == 4 then
        self.getProp = FormatItem(self.shopCfg.get)[1]
        local pIcon = G_getItemIcon(self.getProp, 100, true, self.layerNum)
        pIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        pIcon:setAnchorPoint(ccp(0.5,0.5))
        pIcon:setPosition(ccp(self.dialogWidth/2, self.iconY))
        self.bgLayer:addChild(pIcon, 1)

        -- 选中数量
        self.buyLb4 = G_addLb(pIcon, ccp(G_getW(pIcon)-5, 5), getlocal("fireLand_bloodNum", {self.buyNum}), G_getLS(20,18), {anchorCcp=ccp(1, 0), childNum=1})
    else
        local poolPic = "mechaGame_unknown.png"
        G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.iconY),poolPic,{anchorCcp=ccp(0.5,0.5), childNum=3, scale=1})
    end
    
    -- 选择数量的部分
    self:addSelectContent()
end
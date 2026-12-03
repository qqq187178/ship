-- 机甲领地玩法 商店兑换弹板
acXpyfsExchangeSD=newSmallDialog:new()

function acXpyfsExchangeSD:new(shopIndex, callBack)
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

function acXpyfsExchangeSD:disposeOther()
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rp("public/mecha/mechaImage_cpu")
    G_rp("public/mechaGame/mechaGameImg1")
    G_rp("public/acBsky/acBsky")
end

-- 获得奖励提示 idTb -- 芯片的唯一id
function acXpyfsExchangeSD:showRewardTips(rData, idTb)
    idTb = idTb or {}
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

    if rNum > 15 then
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

function acXpyfsExchangeSD:addSelectContent()
    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()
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

    local ownNum = mechaGameVoApi:getItemNum(self.costProp.key)
    self.selectMin = 1
    self.selectMax = math.min(acCfg.lowlim-vo.low, acCfg.onelim)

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

        local function buyCallback(fn, data)
            if G_checkCanRrefreshAfterRequest(self) == true then
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data then
                    if sData.data.xpyfs then
                        acXpyfsVoApi:updateData(sData.data.xpyfs)
                    end
                    if sData.data.xpyfs.reward then
                        self:showRewardTips(sData.data.xpyfs.reward, sData.data.xpyfs.ids)
                    end

                    self:addSelectContent()

                    if self.callBack then
                        self.callBack()
                    end

                    G_dadian2("ac_xpyfs_exchange", selectNum)
                end
            end
        end
        local function buy()
            local curNum,maxNum=mechaVoApi:getCardNumAndMax()
            if curNum+selectNum>maxNum then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("xp_bagFull"),30)
                return
            end
            socketHelper:acXpyfs_exchange(selectNum, buyCallback)
        end

        local ownNum = mechaGameVoApi:getItemNum(self.costProp.key)
        if ownNum < self.price then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.costProp.name}))
        else
            buy()
        end
    end

    local btnY = 45
    local btnBuy = G_addBtn(self.contentLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("activity_loversDay_tab2"), "newUI_btn5.png", "newUI_btn5.png", exchangeHandler, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=3})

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
end

-- 当前选中数量的商品需要消耗资源的总量
function acXpyfsExchangeSD:getTotalPrice(selectNum, isOriPrice)
    local totalCost = 0
    local useDisNum = 0 -- 按折扣价购买的次数

    totalCost = selectNum*self.price

    return totalCost, useDisNum
end

function acXpyfsExchangeSD:initContent()
    local vo = acXpyfsVoApi:getAcVo()
    local acCfg = acXpyfsVoApi:getCfg()
    self.iconY = 305
    local costProp = FormatItem(acCfg.lowprop)[1] -- 消耗的道具信息
    self.costProp = costProp
    self.price = acCfg.lowcost -- 总价需要处理一下

    -- 奖池展示
    local iconW = 80
    local iconInterval = 20

    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2,self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1), childNum=0})
    local topDescStr = getlocal("exchangeSmallDialog_desc1")
    local topDescLb = G_addWrapLb(topBg, ccp(G_getW(topBg)/2, G_getH(topBg)-20), topDescStr, G_getLS(20,16), G_getW(topBg) - 10, {anchorCcp=ccp(0.5, 1), childNum=2, lbType="center"})

    local poolPic = "mechaGame_unknown.png"
    G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.iconY),poolPic,{anchorCcp=ccp(0.5,0.5), childNum=3, scale=1})
    
    -- 选择数量的部分
    self:addSelectContent()
end
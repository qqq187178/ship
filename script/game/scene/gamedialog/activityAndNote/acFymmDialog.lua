-- 福运满满活动 购买礼包的界面
acFymmDialog=commonDialog:new()

function acFymmDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc
    G_ap("public/acFymm/acFymm")
    return nc
end

function acFymmDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

    self.eachGiftBgW = 175

    -- 点旁边关闭界面用的
    local function touchFunc()
        if self.callFunc then
            self.callFunc()
        end
        self:close()
    end
    local botBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, touchNum=1, callFun=touchFunc})

    -- 礼包展示
    self:initContent()

end

function acFymmDialog:initContent()
    local contentBg = G_addSp_noPlist(self.bgLayer, "public/acFymm/ac_fymm_contentBkg.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum, opacity=255})
    self.contentBg = contentBg
    self.showId = acFymmVoApi:getFirstShowGiftId()

    -- 标题
    local titleLb = G_addLb(contentBg, ccp(G_getW(contentBg)*0.5, G_getH(contentBg) - 230), getlocal("activity_fymm_title"), G_getLS(36, 28), {anchorCcp=ccp(0.5, 0.5), childNum=1, fColor=ccc3(249, 228, 156)})

    -- 结束时间
    local timeY = titleLb:getPositionY() - G_getH(titleLb)/2 - 25
    local timeIcon = G_addSp(contentBg, ccp(253, timeY), "ac_fymm_timeIcon.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    local buySt, buyEt = acFymmVoApi:getBuyStAndEt()
    local timeStr = ""
    if buyEt > 0 then
        local endLeftTime = buyEt - base.serverTime
        timeStr = GetTimeStrForFleetSlot(endLeftTime)
    end
    self.timeLb = G_addLb(contentBg, ccp(timeIcon:getPositionX()+G_getW(timeIcon)+10, timeY), timeStr, 22, {anchorCcp=ccp(0, 0.5), childNum=1})

    -- 关闭界面的描述
    G_addLb(contentBg, ccp(G_getW(contentBg)/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

    -- 礼包背景
    local giftBgH = 300
    self.giftBgSize = CCSizeMake(self.eachGiftBgW*4, giftBgH)
    local stencilSize = CCSizeMake(G_getW(contentBg)-110, giftBgH)

    local function bgTouch()
    end
    local giftBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1), bgTouch)
	giftBg:setTouchPriority(-(self.layerNum-1)*20-2)
	giftBg:setContentSize(self.giftBgSize)
	giftBg:setOpacity(0)
	self.giftBg = giftBg
    
    -- 遮罩
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(stencilSize.width, stencilSize.height))
    clipper:setAnchorPoint(ccp(0.5, 1))
    clipper:setPosition(ccp(G_getW(contentBg)/2, G_getH(contentBg)-300))
    local stencil=CCDrawNode:getAPolygon(stencilSize, 1, 1)
    clipper:setStencil(stencil) --遮罩

    giftBg:setAnchorPoint(ccp(0, 0))
	giftBg:setPosition(ccp(0,0))
    clipper:addChild(giftBg)

    self.clipper = clipper
    contentBg:addChild(clipper, 4)

    self:updateUI()
end

-- 礼包领完奖励之后一个移动的效果
function acFymmDialog:showGiftMoveEffect()
    local clipper = tolua.cast(self.clipper,"CCClippingNode")
    if clipper == nil then
        do return end
    end
    local giftBg = tolua.cast(self.giftBg,"LuaCCScale9Sprite")
    if giftBg == nil then
        do return end
    end
    local function bgMove()
        local function onMoveEnd()
            -- 刷新礼包展示的内容
            self:updateUI()
        end
        local moveTo = CCMoveTo:create(1.3, ccp(0-self.eachGiftBgW, 0))
        local callFunc=CCCallFunc:create(onMoveEnd)
        local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
        giftBg:runAction(seq)
    end

    -- 第一个消失
    if self.firstCellBg and tolua.cast(self.firstCellBg, "LuaCCSprite") then
        local scaleTo = CCScaleTo:create(0.2, 0)
        local scaleCallFunc=CCCallFuncN:create(bgMove)
        local arr = CCArray:create()
        arr:addObject(scaleTo)
        arr:addObject(scaleCallFunc)
        local seq = CCSpawn:create(arr)
        self.firstCellBg:runAction(seq)
    end
end

function acFymmDialog:tick()
    -- 刷新时间
    local isStop = acFymmVoApi:acIsStop()
    if isStop == true then
        self:close()
        do return end
    end

    if self.timeLb and tolua.cast(self.timeLb, "CCLabelTTF") then
        local buySt, buyEt = acFymmVoApi:getBuyStAndEt()
        local timeStr = ""
        if buyEt > 0 then
            local endLeftTime = buyEt - base.serverTime
            timeStr = GetTimeStrForFleetSlot(endLeftTime)
        end
        self.timeLb:setString(timeStr)
    end
end

function acFymmDialog:refreshGiftMainContent()
    if self.giftBg and tolua.cast(self.giftBg, "LuaCCScale9Sprite") then
        self.giftBg:removeFromParentAndCleanup(true)
        self.giftBg = nil
    end
    local showBgW = G_SW - 170
    local giftBg = G_addScale9Sp(self.clipper, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), self.giftBgSize, {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.giftBg = giftBg

    local showIdTb = acFymmVoApi:showGiftId()
    local beginX = self.eachGiftBgW/2
    local tbSize = SizeOfTable(showIdTb)
    local lastGid = acFymmVoApi:getAcCfg("lastGid")

    for i=1, tbSize, 1 do

        local giftId = showIdTb[i]
        local giftCfg = acFymmVoApi:getGiftCfg(giftId)
        local rewardItem = FormatItem(giftCfg.r)[1]

        -- 有没有可领取的奖励
        local hasGiftReward = acFymmVoApi:checkHasGiftReward(giftId)
        local canBuyFlag = acFymmVoApi:checkCanBuyByGiftId(giftId)

        local cellBgStr = "ac_fymm_bgBlue.png"
        local decoStr = "ac_fymm_decBlue.png"
        local effStr = "ac_fymm_bgBlueEff_"
        if self.showId == giftId then
            cellBgStr = "ac_fymm_bgYellow.png"
            decoStr = "ac_fymm_decYellow.png"
            effStr = "ac_fymm_bgYellowEff_"
        end
        local cellBg = G_addSp(giftBg, ccp(beginX, G_getH(giftBg)/2 + 10), cellBgStr, {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=3})

        -- 图标底座
        local decorationSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2, 75), decoStr, {anchorCcp=ccp(0.5, 0), childNum=1, layerNum=self.layerNum, touchNum=1})

        -- 底座上的特效
        local effSp = G_addOneEff(decorationSp, ccp(G_getW(decorationSp)/2, 20), 9, effStr, {anchorCcp=ccp(0.5, 0), childNum = 1, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0})

        -- 礼包图标、数量
        local touchIcon = G_getItemIcon(rewardItem,80,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        touchIcon:setAnchorPoint(ccp(0.5,0.5))
        touchIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        touchIcon:setPosition(ccp(G_getW(cellBg)/2, G_getH(cellBg) - 105))
        cellBg:addChild(touchIcon, 2)

        if rewardItem.type == "p" then
            G_showPropDetail2(rewardItem.key,touchIcon,nil,nil,self.layerNum,88,-326,nil,-(self.layerNum-1)*20-5)
        end

        if giftCfg.pic then
            touchIcon:setOpacity(0)
            local itemIcon = G_addSp(cellBg, ccp(touchIcon:getPositionX(),touchIcon:getPositionY()), giftCfg.pic, {anchorCcp=ccp(0.5,0.5), childNum=2, touchNum=3})
        else
            touchIcon:setOpacity(255)
        end

        local numLb = G_addLb(cellBg, ccp(G_getW(cellBg)/2, G_getH(cellBg) - 205), "x"..giftCfg.showNums, 20, {anchorCcp=ccp(0.5, 0.5)})
        -- 按钮
        local function btnBuyHandler(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            local canBuyFlag = acFymmVoApi:checkCanBuyByGiftId(giftId)
    
            local function reqCallBack()
                if G_checkCanRrefreshAfterRequest(self) == true then
                    if self.callFunc then
                        self.callFunc()
                    end

                    -- 最后一个礼包
                    if giftId == lastGid then
                        G_closeAllCommonDialog()
                    else
                        self:showGiftMoveEffect()
                    end
                end
            end
            if hasGiftReward == true then -- 领取充值奖励
                acFymmVoApi:getChargeReward(giftId, reqCallBack)
            elseif giftCfg.giftType == 2 then -- 钻石购买礼包
                if canBuyFlag == false then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dlft_lb_canNotBuyTips"),28)
                    do return end
                end
                local gemCost = giftCfg.price
                if gemCost > 0 then
                    local function okHandler()
                        acFymmVoApi:getChargeReward(giftId, reqCallBack)
                    end
                    G_checkGem(gemCost, getlocal("ac_dlft_lb_gemCostTips",{gemCost}),self.layerNum,okHandler)
                end
            elseif giftCfg.giftType == 1 then -- 直购
                if canBuyFlag == false then -- 前置礼包购买条件不满足
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dlft_lb_canNotBuyTips"),28)
                    do return end
                end

                local gIndex = string.sub(giftId,2)

                local price = giftCfg.price
                local parStr=(zgmatchCfg.fymm+price-1).."_"..gIndex
                if G_curPlatName()=="0" then
                    ------- 直购测试接口 --------
                    local function callBack()
                        G_closeAllCommonDialog()
                    end
    
                    acFymmVoApi:chargeTest(parStr, callBack)
                    ----- 直购测试接口 --------
                else
                    G_gotoPay(price,parStr,self.layerNum)
                    G_closeAllCommonDialog()
                end
            end
        end
        local btnX = G_getW(cellBg)/2
        local btnY = 10
        if hasGiftReward == true then -- 领取
            local btnStr = getlocal("daily_scene_get")
            if (giftCfg.giftType == 3) then
                btnStr = getlocal("daily_lotto_tip_2")
            end
            G_addBtn(cellBg, self.layerNum, ccp(btnX, btnY), btnStr, "ac_fymm_btnGet.png", "ac_fymm_btnGet.png", btnBuyHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4})
        elseif (giftCfg.giftType == 3) then
            local btnGet = G_addBtn(cellBg, self.layerNum, ccp(btnX, btnY), getlocal("daily_lotto_tip_2"), "ac_fymm_btnGet.png", "ac_fymm_btnGet.png", btnBuyHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4})
            btnGet:setEnabled(false)
        elseif (giftCfg.giftType == 2) then -- 钻石购买

            local btnPic = "ac_fymm_btnPurchase.png"
            local btnEnabled = true
            if giftId ~= self.showId then
                btnPic = "ac_fymm_btnLock.png"
                btnEnabled = false
            end
            

            local btnGemBuy = G_addBtn(cellBg, self.layerNum, ccp(btnX, btnY), "", btnPic, btnPic, btnBuyHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4})
            -- btnGemBuy:setEnabled(btnEnabled)

            local needGemCount = giftCfg.price -- 需要钻石的数量
            local ownGemCount = playerVoApi:getGems()
            local gemNeedNode = CCNode:create()
            gemNeedNode:setAnchorPoint(ccp(0.5, 0.5))
            btnGemBuy:addChild(gemNeedNode, 2)
            gemNeedNode:setPosition(getCenterPoint(btnGemBuy))
    
            local nodeW = 0
            local iconSize = 40
            local gemIcon = G_addSp(gemNeedNode, ccp(0, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
            gemIcon:setScale(iconSize/G_getH(gemIcon))
        
            nodeW = nodeW + iconSize
            local numLb = G_addLb(gemNeedNode, ccp(nodeW, 0), needGemCount, G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
            nodeW = nodeW + G_getW(numLb)
            gemNeedNode:setContentSize(CCSizeMake(nodeW,1))
            -- 字体颜色
            if ownGemCount >= needGemCount then
                numLb:setColor(G_ColorWhite)
            else
                numLb:setColor(G_ColorRed)
            end
    
        elseif (giftCfg.giftType == 1) then -- 直购
            local hasGotReward = acFymmVoApi:checkHasGetReward(giftId)
            -- 档位
            local price = giftCfg.price
            -- 价格
            local moneyNum,mType = G_getMoneyName(price) 
            -- vip点数
            local vipPointNum=giftCfg.vipPoint

            local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
            if hasGotReward == true then
                btnStr=getlocal("soldOut")
            end

            local btnPic = "ac_fymm_btnPurchase.png"
            if giftId ~= self.showId then
                btnPic = "ac_fymm_btnLock.png"
            end
    
            local btnBuy = G_addBtn(cellBg, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic, btnBuyHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4})
            -- btnBuy:setEnabled(canBuyFlag == true)

            local vipPointNode = CCNode:create()
            vipPointNode:setAnchorPoint(ccp(0.5, 0.5))
            btnBuy:addChild(vipPointNode, 2)
            vipPointNode:setPosition(ccp(G_getW(btnBuy)/2, -20))

            local nodeW = 0
            local iconSize = 40
            local iconY = 0
            local vipSp=G_addSp(vipPointNode, ccp(nodeW, iconY), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.5})
            vipSp:setScale(iconSize/G_getH(vipSp))
        
            nodeW = nodeW + iconSize
            local addVipLb=G_addLb(vipPointNode, ccp(nodeW, iconY), vipPointNum, 20, {anchorCcp=ccp(0,0.5)})
            nodeW = nodeW + G_getW(addVipLb)

            vipPointNode:setContentSize(CCSizeMake(nodeW,1))
        end

        -- 箭头
        if i < tbSize and i < 3 then
            G_addSp(cellBg, ccp(G_getW(cellBg)-30, G_getH(cellBg)/2), "ac_fymm_arrow.png", {anchorCcp=ccp(0,0.5), childNum=2})
        end

        if i == 1 then
            self.firstCellBg = cellBg
        end

        beginX = beginX + self.eachGiftBgW
    end
end

function acFymmDialog:updateUI()
    self.showId = acFymmVoApi:getFirstShowGiftId()

    -- 礼包主体刷新
    self:refreshGiftMainContent()
end

function acFymmDialog:hideMainUI()
end

function acFymmDialog:dispose()
    G_rp("public/acFymm/acFymm")
    G_rj("public/acFymm/ac_fymm_contentBkg.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

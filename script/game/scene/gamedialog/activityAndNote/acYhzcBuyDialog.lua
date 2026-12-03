-- 远海侦查活动 购买礼包的界面
acYhzcBuyDialog=commonDialog:new()

function acYhzcBuyDialog:new(gid, callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc
    nc.showId = gid

    G_ap("public/acFymm/acFymm")
    return nc
end

function acYhzcBuyDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setOpacity(0)
    end

    self.eachGiftBgW = 170
    self.bgInterval = 20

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

function acYhzcBuyDialog:initContent()
    local contentBg = G_addSp_noPlist(self.bgLayer, "public/acYhzc/ac_yhzc_shopBg.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum, opacity=255})
    self.contentBg = contentBg

    local giftCfg = acYhzcVoApi:getGiftCfg(self.showId)
    self.curFirstShowId = acYhzcVoApi:getFirstShowGiftId()
    -- 描述
    if self.showId - self.curFirstShowId >= 3 then
    else
        local lbX = 387
        local lbY = G_getH(contentBg) - 160
        local lbW = G_getLS(150, 210)
        local descStr = ""

        -- （1=直购，2=消耗钻石，3=免费领取
        if giftCfg.giftType == 3 then
            descStr = getlocal("ac_yhzc_lbBuyDesc1")
        else
            descStr = getlocal("ac_yhzc_lbBuyDesc2")
        end

        local descLb = G_addWrapLb(contentBg, ccp(lbX, lbY), descStr, G_getLS(20, 18), lbW, {anchorCcp=ccp(0, 1), childNum=2, lbType="left"})
        local descBg = G_addScale9Sp(contentBg, ccp(lbX-20, lbY+25), "ac_yhzc_bubble.png", CCRect(46, 69, 20, 5), CCSizeMake(lbW+40, G_getH(descLb)+40), {anchorCcp=ccp(0, 1), childNum=1})
    end

    -- 关闭界面的描述
    G_addLb(contentBg, ccp(G_getW(contentBg)/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

    self:updateUI()
end

function acYhzcBuyDialog:refreshGiftMainContent()
    if self.giftBg and tolua.cast(self.giftBg, "LuaCCScale9Sprite") then
        self.giftBg:removeFromParentAndCleanup(true)
        self.giftBg = nil
    end
    local giftBg = G_addScale9Sp(self.contentBg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(self.contentBg), G_getH(self.contentBg)), {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.giftBg = giftBg

    local btnY = 50
    local giftCfg = acYhzcVoApi:getGiftCfg(self.showId)
    -- 按钮

    -- 奖励展示
    local rList = FormatItem(giftCfg.r, nil, true)
    local rCount = #rList
    local rBeginX = (G_SW - self.eachGiftBgW*rCount - self.bgInterval*(rCount-1))/2
    local rY = btnY * 2
    for k, v in pairs(rList) do
        local rBgPic = "ac_yhzc_giftBg2.png"
        local decoStr = "ac_fymm_decBlue.png"
        local effStr = "ac_fymm_bgBlueEff_"
        if v.isflash == 1 then
            rBgPic = "ac_yhzc_giftBg1.png"
            decoStr = "ac_fymm_decYellow.png"
            effStr = "ac_fymm_bgYellowEff_"
        end
        local cellBg = G_addSp(giftBg, ccp(rBeginX, rY), rBgPic, {anchorCcp=ccp(0, 0), childNum=1, layerNum=self.layerNum, touchNum=3})
        -- 图标底座
        local decorationSp = G_addSp(cellBg, ccp(G_getW(cellBg)/2, 45), decoStr, {anchorCcp=ccp(0.5, 0), childNum=2})

        -- 底座上的特效
        local effSp = G_addOneEff(decorationSp, ccp(G_getW(decorationSp)/2, 20), 9, effStr, {anchorCcp=ccp(0.5, 0), childNum = 1, delay = 0.1, blendInfo={GL_SRC_ALPHA,GL_ONE}, startIdx=0})


        -- 道具图标、数量
        local touchIcon = G_getItemIcon(v,80,true,self.layerNum)
        -- G_getItemIcon(v,80,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        touchIcon:setAnchorPoint(ccp(0.5,0.5))
        touchIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        touchIcon:setPosition(ccp(G_getW(cellBg)/2, 137))
        cellBg:addChild(touchIcon, 1)

        if v.type == "p" then
            G_showPropDetail2(v.key, touchIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 5)
        end

        local numLb = G_addLb(cellBg, ccp(G_getW(cellBg)/2, 23), "x"..v.num, 20, {anchorCcp=ccp(0.5, 0.5)})
        rBeginX = rBeginX + (self.eachGiftBgW + self.bgInterval)
    end

    if self.showId - self.curFirstShowId >= 3 then
        do return end
    end

    local hasGiftReward = acYhzcVoApi:checkHasGiftReward(self.showId)
    local canBuyFlag = acYhzcVoApi:checkCanBuyByGiftId(self.showId)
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

        -- 积分不够的情况
        local curScore = acYhzcVoApi:getCurScore()
        if curScore < giftCfg.Points then
            G_showTipsDialog(getlocal("ac_yhzc_tipsScoreNotEnough", {giftCfg.Points}))
            do return end
        end

        local canBuyFlag = acYhzcVoApi:checkCanBuyByGiftId(self.showId)

        local function reqCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                if self.callFunc then
                    self.callFunc()
                end
                self:close()
            end
        end
        if hasGiftReward == true then -- 领取充值奖励
            acYhzcVoApi:buyR(self.showId, reqCallBack)
        elseif giftCfg.giftType == 2 then -- 钻石购买礼包
            if canBuyFlag == false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dlft_lb_canNotBuyTips"),28)
                do return end
            end
            local gemCost = giftCfg.price
            if gemCost > 0 then
                local function okHandler()
                    acYhzcVoApi:buyR(self.showId, reqCallBack, gemCost)
                end
                G_checkGem(gemCost, getlocal("ac_dlft_lb_gemCostTips",{gemCost}),self.layerNum,okHandler)
            end
        elseif giftCfg.giftType == 1 then -- 直购
            if canBuyFlag == false then -- 前置礼包购买条件不满足
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dlft_lb_canNotBuyTips"),28)
                do return end
            end

            local price = giftCfg.price
            local parStr=(zgmatchCfg.yhzc+price-1).."_"..self.showId
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                G_testPay(parStr)
                ----- 直购测试接口 --------
            else
                G_gotoPay(price,parStr,self.layerNum)
                G_closeAllCommonDialog()
            end
        end
    end
    local btnX = G_getW(giftBg)/2
    if hasGiftReward == true then -- 领取
        local btnStr = getlocal("daily_scene_get")
        if (giftCfg.giftType == 3) then
            btnStr = getlocal("daily_lotto_tip_2")
        end
        G_addBtn(giftBg, self.layerNum, ccp(btnX, btnY), btnStr, "newUI_btn10.png", "newUI_btn10.png", btnBuyHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
    elseif (giftCfg.giftType == 3) then
        local btnGet = G_addBtn(giftBg, self.layerNum, ccp(btnX, btnY), getlocal("daily_lotto_tip_2"), "newUI_btn10.png", "newUI_btn10.png", btnBuyHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        btnGet:setEnabled(canBuyFlag)
    elseif (giftCfg.giftType == 2) then -- 钻石购买

        local btnPic = "newUI_btn7.png"

        local btnGemBuy = G_addBtn(giftBg, self.layerNum, ccp(btnX, btnY), "", btnPic, btnPic, btnBuyHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        btnGemBuy:setEnabled(canBuyFlag)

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
        local hasGotReward = acYhzcVoApi:checkHasGetReward(giftId)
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

        local btnPic = "newUI_btn8.png"
        local btnBuy = G_addBtn(giftBg, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic, btnBuyHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})
        btnBuy:setEnabled(canBuyFlag == true)

        local vipPointNode = CCNode:create()
        vipPointNode:setAnchorPoint(ccp(0.5, 0.5))
        btnBuy:addChild(vipPointNode, 2)
        vipPointNode:setPosition(ccp(G_getW(btnBuy)+110, 20))

        local nodeW = 0
        local iconSize = 40
        local iconY = 0
        local vipSp=G_addSp(vipPointNode, ccp(nodeW, iconY), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.5})
        vipSp:setScale(iconSize/G_getH(vipSp))
    
        nodeW = nodeW + iconSize + 5
        local addVipLb=G_addLb(vipPointNode, ccp(nodeW, iconY), vipPointNum, 20, {anchorCcp=ccp(0,0.5)})
        nodeW = nodeW + G_getW(addVipLb)

        vipPointNode:setContentSize(CCSizeMake(nodeW,1))
    end

end

function acYhzcBuyDialog:updateUI()
    -- 礼包主体刷新
    self:refreshGiftMainContent()
end

function acYhzcBuyDialog:hideMainUI()
end

function acYhzcBuyDialog:dispose()
    G_rp("public/acFymm/acFymm")
    G_rj("public/acYhzc/ac_yhzc_shopBg.png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

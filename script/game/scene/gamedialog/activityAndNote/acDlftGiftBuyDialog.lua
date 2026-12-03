-- 点亮飞艇活动 购买礼包的界面
acDlftGiftBuyDialog=commonDialog:new()

function acDlftGiftBuyDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc
    return nc
end

function acDlftGiftBuyDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    if self.bgLayer then
        self.bgLayer:setOpacity(0)
    end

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

function acDlftGiftBuyDialog:initContent()
    local giftBg = G_addSp_noPlist(self.bgLayer, "public/acDlft/ac_dlft_purchaseBkg_v"..acDlftVoApi:getAcVo().appear..".png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum})
    self.giftBg = giftBg
    self.showId = acDlftVoApi:getFirstShowGiftId()

    -- 两条文字
    local lbY = G_getH(giftBg)-175
    if G_getCurChoseLanguage()=="cn" or G_getCurChoseLanguage()=="tw" then
        local titleLb1 = G_addLb(giftBg, ccp(40, lbY), getlocal("ac_dlft_lb_giftTitle1"), G_getLS(72, 45), {anchorCcp=ccp(0, 0.5)})
        local titleLb2 = G_addLb(giftBg, ccp(titleLb1:getPositionX() + G_getW(titleLb1) + 15, lbY), getlocal("ac_dlft_lb_giftTitle2"), G_getLS(58, 31), {anchorCcp=ccp(0, 0.5)})    
    else
        local titleLb1 = G_addLb(giftBg, ccp(40, lbY), getlocal("ac_dlft_email_title"), G_getLS(58, 31), {anchorCcp=ccp(0, 0.5)})
    end

    -- 左右两侧的切换按钮
    local function btnSwitchHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local giftCfg = acDlftVoApi:getGiftCfg(self.showId)
        if tag == 1001 then -- 左切
            self.showId = giftCfg.preGid
        elseif tag == 1002 then -- 右切
            self.showId = giftCfg.nextGid
        end
        self:updateUI()
    end
    local switchBtnY = 200
    self.btnLeft = G_addBtn(giftBg, self.layerNum, ccp(30, switchBtnY), "", "ac_dlft_btnLeft.png", "ac_dlft_btnLeft.png", btnSwitchHandler, {anchorCcp=ccp(0, 0.5), childNum=2, touchNum=4, tag=1001})
    self.btnRight = G_addBtn(giftBg, self.layerNum, ccp(G_getW(giftBg)-30, switchBtnY), "", "ac_dlft_btnRight.png", "ac_dlft_btnRight.png", btnSwitchHandler, {anchorCcp=ccp(1, 0.5), childNum=2, touchNum=4, tag=1002})

    self:updateUI()
end

function acDlftGiftBuyDialog:refreshSwitchBtn()
    local giftCfg = acDlftVoApi:getGiftCfg(self.showId)
    self.btnLeft:setEnabled(giftCfg.preGid ~= nil)
    self.btnRight:setEnabled(giftCfg.nextGid ~= nil)
end

function acDlftGiftBuyDialog:refreshGiftMainContent()
    if self.rewardShowBg and tolua.cast(self.rewardShowBg, "LuaCCScale9Sprite") then
        self.rewardShowBg:removeFromParentAndCleanup(true)
        self.rewardShowBg = nil
    end
    local showBgW = G_SW - 170
    local showBgH = 330
    local rewardShowBg = G_addScale9Sp(self.giftBg, ccp(G_getW(self.giftBg)/2, 265), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(showBgW, showBgH), {anchorCcp=ccp(0.5, 1), childNum=1, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.rewardShowBg = rewardShowBg

    local giftCfg = acDlftVoApi:getGiftCfg(self.showId)
    -- 到上限了没
    local getLimit, curBuyNum, buyLimit = acDlftVoApi:checkGetBuyLimit(self.showId)
    -- 有没有可领取的奖励
    local hasGiftReward = acDlftVoApi:checkHasGiftReward(self.showId)
    local canBuy = acDlftVoApi:checkCanBuyByGiftId(self.showId)
    -- 奖励
    local rewardIconY = showBgH - 65
    local rewardTb = FormatItem(giftCfg.r, nil, true)
    local rewardCount = SizeOfTable(rewardTb)
    local iconSize = 80
    local iconInterval = 10
    local iconBeginX = (showBgW - rewardCount*iconSize - (rewardCount-1)*iconInterval)/2
    for k, v in pairs(rewardTb) do
        local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), rewardIconY))
        rewardShowBg:addChild(itemIcon, 1)

        local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getContentSize().width-5,5)
        itemIcon:addChild(numLb)
    end 
    -- 限购次数
    local limitLb = G_addLb(rewardShowBg, ccp(showBgW/2, rewardIconY - iconSize/2 - 15), getlocal("ac_dlft_lb_giftBuyLimit", {curBuyNum, buyLimit}), G_getLS(20,18), {anchorCcp=ccp(0.5, 1)})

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

        local function reqCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                if self.callFunc then
                    self.callFunc()
                end
                self:updateUI()
            end
        end
        if hasGiftReward == true then -- 领取充值奖励
            acDlftVoApi:getChargeReward(self.showId, reqCallBack)
        elseif (giftCfg.buyType == 1 and getLimit == false) then -- 钻石购买礼包
            local gemCost = giftCfg.price
            if gemCost > 0 then
                local function okHandler()
                    acDlftVoApi:getChargeReward(self.showId, reqCallBack)
                end
                G_checkGem(gemCost, getlocal("ac_dlft_lb_gemCostTips",{gemCost}),self.layerNum,okHandler)
            end
        else -- 直购
            if canBuy == false then -- 前置礼包购买条件不满足
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dlft_lb_canNotBuyTips"),28)
                do return end
            end

            local price = giftCfg.price
            local parStr=(zgmatchCfg.dlft+price-1).."_"..self.showId
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end

                acDlftVoApi:chargeTest(self.showId, callBack)
                ----- 直购测试接口 --------
            else
                if price>6 then
                    G_gotoPay(price,parStr,self.layerNum)
                else
                    G_goZeroPay(price,parStr,self.layerNum)
                end
                G_closeAllCommonDialog()
            end
        end
    end
    local btnX = G_getW(rewardShowBg)/2
    local btnY = limitLb:getPositionY() - G_getH(limitLb) - 15
    if hasGiftReward == true then -- 领取
        G_addBtn(rewardShowBg, self.layerNum, ccp(btnX, btnY), getlocal("daily_scene_get"), "ac_dlft_btnPurchase.png", "ac_dlft_btnPurchase.png", btnBuyHandler, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
    elseif (giftCfg.buyType == 1) then -- 钻石购买
        if getLimit == false then
            local btnGemBuy = G_addBtn(rewardShowBg, self.layerNum, ccp(btnX, btnY), "", "ac_dlft_btnPurchase.png", "ac_dlft_btnPurchase.png", btnBuyHandler, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
        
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
        else
            local btnGemBuy = G_addBtn(rewardShowBg, self.layerNum, ccp(btnX, btnY), getlocal("soldOut"), "ac_dlft_btnPurchase.png", "ac_dlft_btnPurchase.png", btnBuyHandler, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
            btnGemBuy:setEnabled(false)
        end

    else -- 购买
        -- 档位
        local price = giftCfg.price
        -- 价格
        local moneyNum,mType=G_getMoneyName(price)
        -- 钻石
        local getGoldNum=G_getGold_ac(price)

        -- local mType=platCfg.platCfgStoreCfg[G_curPlatName()].moneyType[GetMoneyName()]
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        if getLimit == true then
            btnStr=getlocal("soldOut")
        end

        local btnBuy = G_addBtn(rewardShowBg, self.layerNum, ccp(btnX, btnY), btnStr, "ac_dlft_btnPurchase.png", "ac_dlft_btnPurchase.png", btnBuyHandler, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
        btnBuy:setEnabled(getLimit == false)

        -- vip点数
        local  vipPointNum=G_getVipPoint(price)

        local iconY = btnY - G_getH(btnBuy)/2
        local vipSp=G_addSp(rewardShowBg, ccp(btnX + G_getW(btnBuy)/2 + 20, iconY), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.5})
        local addVipLb=G_addLb(rewardShowBg, ccp(G_getPx(vipSp)+G_getW(vipSp)*0.5, iconY), vipPointNum, 20, {anchorCcp=ccp(0,0.5)})
        if tonumber(getGoldNum)>0 then
            local gemSp=G_addSp(rewardShowBg, ccp(G_getPx(addVipLb)+G_getW(addVipLb)+10, iconY), "IconGold.png" , {anchorCcp=ccp(0,0.5)})
            local gemLb=G_addLb(rewardShowBg, ccp(G_getPx(gemSp)+G_getW(gemSp), iconY), getGoldNum, 20, {anchorCcp=ccp(0,0.5)})
        end
    end

    -- dot
    local giftCount = acDlftVoApi:getGiftCount()
    local dotSpY = btnY - 120
    local dotSpW = 30
    local dotSpInterval = 50
    local dotBeginX = (G_getW(rewardShowBg) - giftCount * dotSpW - (giftCount-1)*dotSpInterval)/2 + (dotSpW/2)
    for i = 1, giftCount, 1 do
        local giftId = "g"..i
        local spX = dotBeginX + (i-1) * (dotSpW + dotSpInterval)
        local function dotTouch(object, name, tag)
            self.showId = "g"..tag
            self:updateUI()
        end
        local dotSp1 = G_addSp(rewardShowBg, ccp(spX, dotSpY), "ac_dlft_dot1.png" , {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=dotTouch, tag=i}) -- 没选中的状态
        local dotSp2 = G_addSp(rewardShowBg, ccp(spX, dotSpY), "ac_dlft_dot2.png" , {anchorCcp=ccp(0.5, 0.5)}) -- 当前页对应的选中状态
        dotSp1:setOpacity(giftId == self.showId and 0 or 255)
        dotSp2:setOpacity(giftId == self.showId and 255 or 0)
    end

end

function acDlftGiftBuyDialog:updateUI()
    self:refreshSwitchBtn()
    -- 礼包主体刷新
    self:refreshGiftMainContent()
end

function acDlftGiftBuyDialog:dispose()
    G_rj("public/acDlft/ac_dlft_purchaseBkg_v"..acDlftVoApi:getAcVo().appear..".png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

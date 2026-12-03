-- 2022年愚人节 购买礼包的界面
acYrjGiftBuyDialog=commonDialog:new()

function acYrjGiftBuyDialog:new(callFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    nc.callFunc = callFunc
    return nc
end

function acYrjGiftBuyDialog:initTableView()
    self.verStr = ""
    self.appear = 1
    local acVo = acYrjVoApi:getAcVo()
    if acVo and acVo.appear > 1 then
        self.appear = acVo.appear
        self.verStr = "_v"..acVo.appear
    end

    self.pIsG=G_isGermony()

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

function acYrjGiftBuyDialog:initContent()
    local giftBg = G_addSp_noPlist(self.bgLayer, "public/acYrj2022/ac_yrj_bkg3"..self.verStr..".png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5, 0.5), childNum=2, scale=1, touchNum=2, layerNum=self.layerNum})
    self.giftBg = giftBg
    self.showId = acYrjVoApi:getFirstShowGiftId()

    -- 礼包标题 
    local txtBg = G_addScale9Sp(giftBg, ccp(265, G_getH(giftBg) - 167), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(380, 70), {anchorCcp=ccp(0, 0.5), childNum=1, opacity=0})
    local titleLb = G_addLb(txtBg, ccp(G_getLS(60, 10), G_getH(txtBg)/2), getlocal("ac_yrj2022_email_title"), G_getLS(50, 32), {anchorCcp=ccp(0, 0.5), fColor=ccc3(56, 41, 21)})
    if self.appear == 1 or self.appear == 3 then
        txtBg:setRotation(-13.5)
    else
        txtBg:setPosition(ccp(360, G_getH(giftBg) - 87))
        titleLb:setColor(G_ColorWhite)
        titleLb:setPosition(ccp(0, G_getH(txtBg)/2))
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

        local allGiftCount = acYrjVoApi:getGiftCount()
        local giftCfg = acYrjVoApi:getGiftCfg(self.showId)
        if tag == 1001 then -- 左切
            self.showId = giftCfg.gift - 1 > 0 and (giftCfg.gift - 1) or 1
        elseif tag == 1002 then -- 右切
            self.showId = giftCfg.gift + 1 > allGiftCount and allGiftCount or (giftCfg.gift + 1)
        end
        self:updateUI()
    end
    local switchBtnY = 250
    self.btnLeft = G_addBtn(giftBg, self.layerNum, ccp(65, switchBtnY), "", "ac_yrj_btnLeft.png", "ac_yrj_btnLeft.png", btnSwitchHandler, {anchorCcp=ccp(0, 0.5), childNum=2, touchNum=4, tag=1001})
    self.btnRight = G_addBtn(giftBg, self.layerNum, ccp(G_getW(giftBg)-65, switchBtnY), "", "ac_yrj_btnRight.png", "ac_yrj_btnRight.png", btnSwitchHandler, {anchorCcp=ccp(1, 0.5), childNum=2, touchNum=4, tag=1002})

    self:updateUI()
end

function acYrjGiftBuyDialog:refreshSwitchBtn()
    local allGiftCount = acYrjVoApi:getGiftCount()
    local giftCfg = acYrjVoApi:getGiftCfg(self.showId)
    self.btnLeft:setEnabled(giftCfg.gift - 1 > 0)
    self.btnRight:setEnabled(giftCfg.gift + 1 <= allGiftCount)
end

function acYrjGiftBuyDialog:refreshGiftMainContent()
    if self.giftShowBg and tolua.cast(self.giftShowBg, "LuaCCScale9Sprite") then
        self.giftShowBg:removeFromParentAndCleanup(true)
        self.giftShowBg = nil
    end
    local showBgW = G_SW - 120
    local showBgH = 330
    local giftShowBg = G_addScale9Sp(self.giftBg, ccp(G_getW(self.giftBg)/2, 315), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(showBgW, showBgH), {anchorCcp=ccp(0.5, 1), childNum=1, layerNum=self.layerNum, touchNum=2, opacity=0})
    self.giftShowBg = giftShowBg

    -- 奖励底板
    local rewardBg = G_addScale9Sp(giftShowBg, ccp(G_getW(giftShowBg)/2, G_getH(giftShowBg)), "ac_yrj_itemBg"..self.verStr..".png", CCRect(7, 5, 1, 1), CCSizeMake(showBgW, 130), {anchorCcp=ccp(0.5, 1), childNum=1})

    local giftCfg = acYrjVoApi:getGiftCfg(self.showId)
    -- 到上限了没
    local getLimit, curBuyNum, buyLimit = acYrjVoApi:checkGetBuyLimit(self.showId)
    -- 有没有可领取的奖励
    local hasGiftReward = acYrjVoApi:checkHasGiftReward(self.showId)
    local canBuy = acYrjVoApi:checkCanBuyByGiftId(self.showId)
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
        giftShowBg:addChild(itemIcon, 1)

        local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getContentSize().width-5,5)
        itemIcon:addChild(numLb)
    end 
    -- 限购次数
    local limitLb = G_addLb(giftShowBg, ccp(showBgW/2, G_getH(giftShowBg)), getlocal("ac_dlft_lb_giftBuyLimit", {buyLimit-curBuyNum, buyLimit}), G_getLS(20,18), {anchorCcp=ccp(0.5, 1)})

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
            acYrjVoApi:getChargeReward(self.showId, reqCallBack)
        else -- 直购
            if getLimit == true then -- 购买次数达到上限
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dlft_lb_canNotBuyTips"),28)
                do return end
            end

            local priceCN = giftCfg.chargeSectionCN
            local priceDE = giftCfg.chargeSectionDE
            local parStr=(zgmatchCfg.foolday2022+priceCN-1).."_"..self.showId
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end

                -- acYrjVoApi:chargeTest(self.showId, callBack)
                socketHelper:jzpy_testPay(parStr,callBack)
                ----- 直购测试接口 --------
            else
                if self.pIsG == true then
                    parStr=(zgmatchCfg.foolday2022+priceDE-1).."_"..self.showId
                    G_goZeroPay(priceDE,parStr,self.layerNum)
                else
                    vipVoApi:gotoRecharge_forZeroPay(priceCN, parStr)
                end
                G_closeAllCommonDialog()
            end

        end
    end
    local btnX = G_getW(giftShowBg)/2
    local btnY = rewardBg:getPositionY() - G_getH(rewardBg) - 35
    if hasGiftReward == true then -- 领取
        G_addBtn(giftShowBg, self.layerNum, ccp(btnX, btnY), getlocal("daily_scene_get"), "ac_yrj_buyBtn.png", "ac_yrj_buyBtnDown.png", btnBuyHandler, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
    else -- 购买
        -- 档位
        local priceCN = giftCfg.chargeSectionCN
        local priceDE = giftCfg.chargeSectionDE
        -- 价格
        local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
        local moneyNum=RMBTb[priceCN].rmb
        if self.pIsG == true then
            moneyNum=G_getMoney_new(priceDE)
        end
        -- -- 钻石
        -- local getGoldNum=G_getGold_ac(price)

        local payCfg=G_getPayCfg("platCfgStoreCfg")
        local mType=payCfg.moneyType[GetMoneyName()]
        local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
        if getLimit == true then
            btnStr=getlocal("soldOut")
        end

        local btnBuy = G_addBtn(giftShowBg, self.layerNum, ccp(btnX, btnY), btnStr, "ac_yrj_buyBtn.png", "ac_yrj_buyBtnDown.png", btnBuyHandler, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4})
        btnBuy:setEnabled(getLimit == false)

        -- vip点数
        local goldNode = CCNode:create()
        goldNode:setAnchorPoint(ccp(0.5,0.5))
        goldNode:setPosition(btnX, rewardBg:getPositionY() - G_getH(rewardBg) - 20)
        giftShowBg:addChild(goldNode)

        local itemSize = 50
        local vipPointNum = self.pIsG and giftCfg.vipPointDE or giftCfg.vipPointCN

        local nodeW = 0
        if vipPointNum and tonumber(vipPointNum) > 0 then
            local vipSp=G_addSp(goldNode, ccp(nodeW, 0), "vipPoint.png" , {anchorCcp=ccp(0, 0.5), scale=0.5})
            nodeW = nodeW + itemSize + 10
            local addVipLb=G_addLb(goldNode, ccp(nodeW, 0), vipPointNum, 20, {anchorCcp=ccp(0,0.5)})
            nodeW = nodeW + G_getW(addVipLb) + 10
        end
        -- if tonumber(getGoldNum)>0 then
        --     local gemSp=G_addSp(goldNode, ccp(nodeW, 0), "IconGold.png" , {anchorCcp=ccp(0,0.5)})
        --     nodeW = nodeW + itemSize + 10
        --     local gemLb=G_addLb(goldNode, ccp(nodeW, 0), getGoldNum, 20, {anchorCcp=ccp(0,0.5)})
        -- end
        goldNode:setContentSize(CCSizeMake(nodeW,1))
    end

    -- 获得购买次数的一行描述
    local descLb = G_addWrapLb(giftShowBg, ccp(btnX, btnY - 85), getlocal("ac_yrj_lb_chargeDesc", {giftCfg.addChallenge}), G_getLS(20, 18), showBgW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", childNum = 2})
    descLb:setColor(ccc3(243,209,92))
    if self.appear == 2 then
        descLb:setColor(ccc3(244,135,57))
    end
    -- dot
    local giftCount = acYrjVoApi:getGiftCount()
    local dotSpY = btnY - 70 - 120
    local dotSpW = 30
    local dotSpInterval = 50
    local dotBeginX = (G_getW(giftShowBg) - giftCount * dotSpW - (giftCount-1)*dotSpInterval)/2 + (dotSpW/2)
    for i = 1, giftCount, 1 do
        local giftId = i
        local spX = dotBeginX + (i-1) * (dotSpW + dotSpInterval)
        local function dotTouch(object, name, tag)
            self.showId = tag
            self:updateUI()
        end
        local dotSp1 = G_addSp(giftShowBg, ccp(spX, dotSpY), "ac_yrj_dot2.png" , {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=4, callFun=dotTouch, tag=i}) -- 没选中的状态
        local dotSp2 = G_addSp(giftShowBg, ccp(spX, dotSpY), "ac_yrj_dot1.png" , {anchorCcp=ccp(0.5, 0.5)}) -- 当前页对应的选中状态
        dotSp1:setOpacity(giftId == self.showId and 0 or 255)
        dotSp2:setOpacity(giftId == self.showId and 255 or 0)
    end

end

function acYrjGiftBuyDialog:updateUI()
    self:refreshSwitchBtn()
    -- 礼包主体刷新
    self:refreshGiftMainContent()
end

function acYrjGiftBuyDialog:dispose()
    G_rj("public/acYrj2022/ac_yrj_bkg3"..self.verStr..".png")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

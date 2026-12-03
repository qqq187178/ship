-- 领地玩法 芯片商人界面
mechaGameShopDialog=commonDialog:new()

function mechaGameShopDialog:new(closeCallFunc)
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBsky/acBsky")
    G_ap("boatImage/mainUi/activity/acHby/acHbyImages")
    G_ap("public/mechaGame/mechaGameImg1")

    nc.closeCallFunc = closeCallFunc
    return nc
end


function mechaGameShopDialog:dispose()
    G_rj("public/ac_newBkg.jpg")
    G_rj("public/mechaGame/mechaGame_banner.jpg")
    G_rp("public/acBsky/acBsky")
    G_rp("boatImage/mainUi/activity/acHby/acHbyImages")
    G_rp("public/mechaGame/mechaGameImg1")

    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

-- 商店上次刷新的剩余时间
function mechaGameShopDialog:getRefreshLeftTime()
    local leftTime = self.lastTS+self.intervalCfg-base.serverTime
    return leftTime
end

function mechaGameShopDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})

    -- banner
    local bannerSp = G_addSp_noPlist(self.bgLayer,"public/mechaGame/mechaGame_banner.jpg",ccp(G_SW/2, G_SH-80),{anchorCcp=ccp(0.5, 1), childNum=1})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40, G_SH-105), 2, "mechaGame_lb_shopInfo", {paramTb = {{}, {}}, childNum=3})

    -- 一行描述
    local topDescBg = G_addSp(bannerSp, ccp(370, G_getH(bannerSp)-140), "mechaGame_bannerTxtBg.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    G_addWrapLb(topDescBg, ccp(10, G_getH(topDescBg)/2), getlocal("mechaGame_lb_bannerDesc"), G_getLS(24,20), 240, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", fColor=ccc3(255, 216, 193)})

    -- 商店刷新时间
    local lastTS, intervalCfg, buyInfo = mechaGameVoApi:getShopInfo()
    self.lastTS = lastTS
    self.buyInfo = buyInfo
    self.intervalCfg = intervalCfg

    local leftTime = self:getRefreshLeftTime()
    if leftTime > self.intervalCfg then
        self.lastTS = self.lastTS + self.intervalCfg
        leftTime = self.lastTS + self.intervalCfg-base.serverTime
        self.buyInfo = {0, 0, 0, 0}
    end
    local timeStr = G_getCountdownTimeStr(leftTime)
    self.leftTimeLb = G_addWrapLb(bannerSp, ccp(5, G_getH(bannerSp)-60), getlocal("mechaGame_lb_refreshTime", {timeStr}), G_getLS(18,16), 300, {anchorCcp=ccp(0, 1), childNum=3, lbType="left"})

    local timeBg = G_addSp_noPlist(bannerSp,"public/mechaGame/mechaGame_timeBg.jpg",ccp(0, self.leftTimeLb:getPositionY()-G_getH(self.leftTimeLb)/2),{anchorCcp=ccp(0, 0.5), childNum=2})
    timeBg:setScaleX(math.max(1, (G_getW(self.leftTimeLb)+10)/G_getW(timeBg)))
    timeBg:setScaleY(math.max(1, (G_getH(self.leftTimeLb)+6)/G_getH(timeBg)))
    -- 代币信息
    local needPInfo = {mecha={{cf1=1, index=1}, {cf2=1, index=2}}}
    self.showPInfo = FormatItem(needPInfo, nil, true)
    self:refreshPropInfo()

    -- 商品展示部分
    self:addShopContent()
end

function mechaGameShopDialog:refreshPropInfo()
	if self.costNode and G_isNull(self.costNode) == false then
		self.costNode:removeFromParentAndCleanup(true)
		self.costNode = nil
	end
	self.costNode = CCNode:create()
	self.costNode:setAnchorPoint(ccp(0.5,0.5))
	self.bgLayer:addChild(self.costNode, 2)

    local nodeW = 0

    -- 升级道具
    local iconW  = 40
    for k, v in pairs(self.showPInfo) do
        local pIcon = G_getItemIcon(v, iconW, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        pIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        pIcon:setAnchorPoint(ccp(0,0.5))
        pIcon:setPosition(ccp(nodeW, 0))
        self.costNode:addChild(pIcon, 1)
        nodeW = nodeW + iconW + 5
    
        local ownNum = mechaGameVoApi:getItemNum(v.key)
        local ownNumLb = G_addLb(self.costNode, ccp(nodeW, 0), "x"..ownNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
        nodeW = nodeW + G_getW(ownNumLb) + 25    
    end

	local gemIcon = G_addSp(self.costNode, ccp(nodeW, 0), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=1})
	nodeW = nodeW + G_getW(gemIcon) + 5

	local gemOwnNum = playerVoApi:getGems()
	local numLb = G_addLb(self.costNode, ccp(nodeW, 0), "x"..gemOwnNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5)})
	nodeW = nodeW + G_getW(numLb)

	self.costNode:setContentSize(CCSizeMake(nodeW,1))
	self.costNode:setPosition(ccp(nodeW/2+20, G_SH-110))
end

function mechaGameShopDialog:addShopContent()
    if self.contentLayer and G_isNull(self.contentLayer) == false then
        self.contentLayer:removeFromParentAndCleanup(true)
        self.contentLayer = nil
    end
    self.contentLayer = CCLayer:create()
    self.contentLayer:setAnchorPoint(ccp(0,0))
    self.contentLayer:setPosition(0, G_SH-960)
    self.bgLayer:addChild(self.contentLayer, 2)

    local bgShowTb = {
        {ccp(162, 283), "public/mechaGame/mechaGame_box1.png", ccc3(73, 74, 86), "center", "newUI_btn8.png", 0.75},
        {ccp(G_SW-162, 283), "public/mechaGame/mechaGame_box2.png", ccc3(255, 252, 225), "center", "newUI_btn8.png", 0.75},
        {ccp(G_SW/2, 0), "public/mechaGame/mechaGame_box3.png", ccc3(255, 233, 229), "left", "newUI_btn8.png", 0.75},
        {ccp(G_SW-166.5, 615), "public/mechaGame/mechaGame_prBuyBg.png", ccc3(255, 233, 229), "left", "mechaCR_btnBuy.png", 1}
    }
    local shopCfg = mechaGameVoApi:getConfig("chipsShop")
    -- 兑换弹板
    local function buyTouch(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local shopIndex = tag-2000
        local function callBack()
            local lastTS, intervalCfg, buyInfo = mechaGameVoApi:getShopInfo()
            self.buyInfo = buyInfo
            self:updateUI()
        end
        mechaGameVoApi:showExchangeSD(self.layerNum+1, shopIndex, callBack)
    end

    -- 箱子奖励预览
    local function boxTouch(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local boxIndex = tag-1000
        local poolKey = shopCfg[boxIndex].pool[1]
        local rCfg = mechaGameVoApi:getConfig(poolKey)
        -- G_showReward_new(self.layerNum+1, CCSizeMake(600, 500), nil, nil, {}, {rCfg}, getlocal("ac_jjhd_award"))
        local titleStr = getlocal("mechaGame_lb_exchangePreDesc1")
        if boxIndex == 2 then
            titleStr = getlocal("mechaGame_lb_exchangePreDesc2")
        end
        G_showReward5(self.layerNum+1, CCSizeMake(540, 500), titleStr,rCfg,getlocal("ac_jjhd_award"), 4)
    end

    local acStart = false
    local acVo = activityVoApi:getActivityVo("xplr")
    if acVo and activityVoApi:isStart(acVo) == true then
        acStart = true
    end

    for i = 1, #shopCfg, 1 do
        local cfgLimit, curUseAddLimit
        local curBuyNum = self.buyInfo[i] or 0
        local bgSp = G_addSp_noPlist(self.contentLayer,bgShowTb[i][2],bgShowTb[i][1],{anchorCcp=ccp(0.5, 0), childNum=1})
        -- 标题
        local titleLb = G_addWrapLb(bgSp, ccp(G_getW(bgSp)/2, G_getH(bgSp)-27), getlocal("mechaGame_lb_shopBoxTitle"..i), G_getLS(20,18), 260, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType=bgShowTb[i][4], fColor=bgShowTb[i][3]})
        if i == 3 then
            titleLb:setAnchorPoint(ccp(0, 0.5))
            titleLb:setPosition(ccp(65, G_getH(bgSp)-20))

            -- 一些描述
            G_addWrapLb(bgSp, ccp(335, G_getH(bgSp)-70), getlocal("mechaGame_lb_shopBoxDesc") , G_getLS(24,20), 260, {anchorCcp=ccp(0, 1), childNum=2, lbType="left", fColor=ccc3(254, 246, 206)})

            local descBg = G_addSp(bgSp, ccp(0, 25), "ac_hby_item_titleBg.png", {anchorCcp=ccp(0, 0.5), childNum=1})
            descBg:setFlipY(true)

            local lbW = G_getLS(230, 230)

            -- 剩余折扣道具的个数
            local discountNums = shopCfg[i].discountNums
            local leftDisCountNum = math.max(0, discountNums - curBuyNum)
            local priceDescLb = G_addWrapLb(bgSp, ccp(15, descBg:getPositionY()), getlocal("mechaGame_buyDesc", {leftDisCountNum, shopCfg[i].discountNums}), G_getLS(18, 16), lbW, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", fColor=ccc3(243, 209, 92)})
            
            local discountCost = shopCfg[i].discountCost
            -- 钻石图标、折扣价格
            local coinW = 40
            local gemSp = G_addSp(bgSp, ccp(priceDescLb:getPositionX()+G_getW(priceDescLb)+5, priceDescLb:getPositionY()), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=2})
            gemSp:setScale(coinW/G_getW(gemSp))

            G_addLb(bgSp, ccp(gemSp:getPositionX()+coinW+5, priceDescLb:getPositionY()), discountCost, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=ccc3(243, 209, 92)})
        elseif i == 2 then
            if acStart == true and acXplrVoApi then
                curUseAddLimit = acVo.al or 0
                cfgLimit = acXplrVoApi:getAcCfg("addLimit") 

                local priIndex = 2
                local priUnlock = acXplrVoApi:checkPriUnlock(priIndex)
                if priUnlock == true then
                    local priCfg = acXplrVoApi:getAcCfg("privilegeList")[priIndex]
                    local discountNums = priCfg.value[1]
                    local curBuyNum_dis = acVo.pr1 or 0
                    local leftDisCountNum = math.max(0, discountNums - curBuyNum_dis)

                    local descLb = G_addWrapLb(bgSp, ccp(20, G_getH(bgSp)-47), getlocal("ac_xplr_buyDesc", {math.min(curBuyNum_dis, discountNums), discountNums}), G_getLS(18, 16), 215, {anchorCcp=ccp(0, 1), childNum=2, lbType="left", fColor=ccc3(243, 209, 92)})
                    local bgY, bgH = descLb:getPositionY()+3, G_getH(descLb)+6
                    local descBg = G_addSp(bgSp, ccp(G_getW(bgSp)/2, bgY), "mechaGame_descLbBg.png", {anchorCcp=ccp(0.5, 1), childNum=1})
                    descBg:setScaleY(math.max(bgH, 30)/G_getH(descBg))

                    local costP = FormatItem(shopCfg[i].cost)[1]
                    -- 钻石图标、折扣价格
                    local needPNum = costP.num * (1 - priCfg.value[2])
                    local coinW = 40
                    local gemSp = G_addSp(bgSp, ccp(descLb:getPositionX()+G_getW(descLb), bgY-bgH/2), costP.pic, {anchorCcp=ccp(0, 0.5), childNum=2})
                    gemSp:setScale(coinW/G_getW(gemSp))
        
                    G_addLb(bgSp, ccp(gemSp:getPositionX()+coinW+5, gemSp:getPositionY()), needPNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=2, fColor=ccc3(243, 209, 92)})
                end
            end
        elseif i == 4 then
            titleLb:setVisible(false)
        end
        -- 奖励预览
        if i ~= 4 then
            local btnBox = G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-30, G_getH(bgSp)-30), nil, "mechaGame_btnPre.png", "mechaGame_btnPre.png", boxTouch, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=4, tag=1000+i, fsize=G_getLS(20,18)})
        end

        -- 剩余可购买次数
        local maxBuyNum = shopCfg[i].buyLimit
        local leftBuyNum = math.max(0, maxBuyNum-curBuyNum)

        if cfgLimit then
            -- 剩余的正常的购买次数
            local commonLeftTimes = math.max(0, maxBuyNum-curBuyNum)
            if curUseAddLimit >= 0 then
                leftBuyNum = math.max(0, cfgLimit-curUseAddLimit+commonLeftTimes)                
            end
        end
        
        -- 购买按钮
        local btnX = G_getW(bgSp)/2
        local btnY = 30
        local btnPic = bgShowTb[i][5]
        if i == 3 then
            btnX = 505
        elseif i == 4 then
            btnX = G_getW(bgSp) - 75
            btnY = 38
        end
        local btnBuy = G_addBtn(bgSp, self.layerNum, ccp(btnX, btnY), "", btnPic, btnPic, buyTouch, {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=4, scale=bgShowTb[i][6], tag=2000+i, fsize=G_getLS(20,18), ftag=111})
        -- 消耗展示
        local nodeW = 0
        local coinW = 40
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        bgSp:addChild(costNode, 2)

        local costProp = FormatItem(shopCfg[i].cost)[1] -- 消耗的道具信息
        local price = costProp.num

        if leftBuyNum <= 0 then -- 售罄的
            local lbSoldOut = G_addLb(costNode, ccp(nodeW, 0), getlocal("soldOut"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(lbSoldOut)
        else
            -- 代币图标
            local coinSp = G_addSp(costNode, ccp(nodeW, 0), costProp.pic, {anchorCcp=ccp(0, 0.5), childNum=1})
            coinSp:setScale(coinW/G_getW(coinSp))
            nodeW = nodeW + coinW

            local ownNum = mechaGameVoApi:getItemNum(costProp.key)
            if costProp.type == "u" and costProp.key == "gems" then
                ownNum = playerVoApi:getGems()
            end

            -- 价格
            local priceLb = G_addLb(costNode, ccp(nodeW, 0), price, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
            nodeW = nodeW + G_getW(priceLb)
            if ownNum < price then
                priceLb:setColor(G_ColorRed)
            end
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(btnX, btnY))

        local buyLimitLb = G_addWrapLb(bgSp, ccp(btnX, btnY+30), getlocal("mechaGame_lb_numLimit", {leftBuyNum, maxBuyNum}), G_getLS(20,18), 260, {anchorCcp=ccp(0.5, 0), childNum=2, lbType="center", fColor=bgShowTb[i][3]})
        if leftBuyNum <= 0 then
            btnBuy:setEnabled(false)
        end
        if i == 4 then
            buyLimitLb:setString(getlocal("activity_dbsc_limitPurchase", {leftBuyNum, maxBuyNum}))
            buyLimitLb:setAnchorPoint(ccp(0, 0.5))
            buyLimitLb:setPosition(55, 19)
            buyLimitLb:setHorizontalAlignment(kCCTextAlignmentLeft)

            -- 获得道具信息提示
            local getProp = FormatItem(shopCfg[i].get)[1]
            local pIcon = G_getItemIcon(getProp, 140, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
            pIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
            pIcon:setAnchorPoint(ccp(0.5,0.5))
            pIcon:setPosition(ccp(110, 50))
            bgSp:addChild(pIcon, 1)
            pIcon:setOpacity(0)
        end
    end
end

function mechaGameShopDialog:updateUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        self:refreshPropInfo()
        self:addShopContent()
    end
end

function mechaGameShopDialog:tick()
    if self.leftTimeLb and G_isNull(self.leftTimeLb) == false then
        local leftTime = self:getRefreshLeftTime()
        if leftTime > self.intervalCfg then
            leftTime = self.lastTS + self.intervalCfg-base.serverTime
            self.buyInfo = {0, 0, 0, 0}
            self:addShopContent()        
        end
        local timeStr = G_getCountdownTimeStr(leftTime)
        self.leftTimeLb:setString(getlocal("mechaGame_lb_refreshTime", {timeStr}))
    end
end
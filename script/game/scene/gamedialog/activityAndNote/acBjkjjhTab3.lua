-- 补给科技进化 商店
acBjkjjhTab3=commonDialog:new()

function acBjkjjhTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function acBjkjjhTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acBjkjjhTab3:initTableView()
    -- banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acBjkjjh/ac_bjjh_banner2.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    local lbY = 23
    -- 一行描述
    local descLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, lbY), getlocal("ac_kjjh_lb_resetDesc"), G_getLS(20,16), G_SW-20, {anchorCcp=ccp(0.5, 0.5), childNum=2,lbType="center", fColor=ccc3(227, 139, 105)})

    -- 代币数量
    self:refreshItemNode()

    -- 商品信息
    self.shopList = acBjkjjhVoApi:getAcCfg("shopList")
    local tvY = lbY*2
    local tvH = G_SH - tvY - 260

    self.tvW = G_SW

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, tvH), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition(ccp(0, tvY))
    self.tvShop:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvShop, 1)
end

function acBjkjjhTab3:refreshItemNode()
    if self.itemNode and tolua.cast(self.itemNode, "ccNode") then
        self.itemNode:removeFromParentAndCleanup(true)
        self.itemNode = true
    end
    
    local itemNode = CCNode:create()
    itemNode:setAnchorPoint(ccp(0.5,0.5))
    self.itemNode = itemNode
    self.bgLayer:addChild(itemNode, 2)

    local nodeW = 0
    -- 代币图标
    local itemCfg = acBjkjjhVoApi:getAcCfg("shopProp")
    local itemInfo = FormatItem(itemCfg)[1]

    local ownNum = acBjkjjhVoApi:getAcItemNum(itemInfo.key)
    local iconSize = 40
    local upgradeItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    upgradeItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    upgradeItemIcon:setAnchorPoint(ccp(0, 0.5))
    upgradeItemIcon:setPosition(ccp(0, 0))
    itemNode:addChild(upgradeItemIcon, 1)
    nodeW = nodeW + iconSize

    -- 消耗数量
    local ownStr = "x"..FormatNumber(ownNum)
    local ownNumLb = G_addLb(itemNode, ccp(iconSize, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    nodeW = nodeW + G_getW(ownNumLb)    

    itemNode:setContentSize(CCSizeMake(nodeW,1))
    itemNode:setPosition(ccp(G_SW/2, G_SH-235))
end

function acBjkjjhTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.shopList)/3)
    elseif fn=="tableCellSizeForIndex" then
        local cellHeight = 215
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellH = 200

        local itemBgW = 150
        local itemW = 80
        local itemInterval = 45
        local cellIndex = idx+1
        local shopNum=3
        local vo = acBjkjjhVoApi:getAcVo()
        local allShopInfo = {} --已购买数量
        if vo and vo.shop then
            allShopInfo = vo.shop
        end
        local coinKey = FormatItem(acBjkjjhVoApi:getAcCfg("shopProp"))[1].key
        local acCoinNum = acBjkjjhVoApi:getAcItemNum(coinKey) -- 代币数量

        local beginX = (self.tvW - itemBgW * shopNum - itemInterval * (shopNum - 1))/2 + itemBgW/2
        for i = 1, shopNum, 1 do
            local shopIndex = idx*3+i
            local shopCfg = self.shopList[shopIndex]
            if shopCfg then
                local buyNum = allShopInfo[shopIndex] -- 已经购买的数量
                local buyLimit = shopCfg.buyLimit

                -- 奖励道具
                local itemCfg = FormatItem(shopCfg.r)[1]
                local disCount, price = acBjkjjhVoApi:getDiscountNumAndPrice(shopIndex)
                local costInfo = {u={{gems=price,index=1}}}
                -- 需要花费的资源
                local needRes = FormatItem(costInfo)[1]
                -- 拥有资源的数量
                local ownRes = 0
                if needRes.key == "gems" then -- 钻石
                    ownRes = playerVoApi:getGems()
                end

                -- 实际需要花费的资源的数量
                local costRes = math.ceil(needRes.num * (1-disCount))

                -- 道具背景
                local itemBg = G_addSp(cell, ccp(beginX,cellH), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5, 1)})
                local bgScale = 170/G_getW(itemBg)
                itemBg:setScale(bgScale)
                -- 道具图标
                local icon, iconScale = G_getItemIcon(itemCfg, itemW, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(itemBgW/2, G_getH(itemBg) - 40))
                itemBg:addChild(icon, 1)
                if itemCfg.type == "p" then
                    G_showPropDetail2(itemCfg.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 3)
                end
        
                local numLabel = GetTTFLabel("x"..FormatNumber(itemCfg.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 5)
                icon:addChild(numLabel, 1)

                -- 已经购买的次数
                local lbY = G_getH(itemBg)-25
                local numLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2, lbY), (buyLimit-buyNum), 18/bgScale, {anchorCcp=ccp(1, 0.5), childNum=1})
                if buyNum >= buyLimit then
                    numLb:setColor(G_ColorRed)
                end
                local limitLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2, lbY), "/"..buyLimit, 18/bgScale, {anchorCcp=ccp(0, 0.5), childNum=1})

                -- 折扣值显示
                local spStr = "ac_kjjh_discountBg.png"
                local zheBg = G_addSp(itemBg, ccp(G_getW(itemBg)-20, G_getH(itemBg)), spStr, {anchorCcp=ccp(0.5, 1), childNum=1, scale=1/bgScale})

                -- 折扣值
                G_addLb(zheBg, ccp(G_getW(zheBg)/2, G_getH(zheBg)/2), getlocal("ac_kjjh_lb_minus"), G_getLS(18, 16), {anchorCcp=ccp(0.5, 0), childNum=1})
                G_addLb(zheBg, ccp(G_getW(zheBg)/2, G_getH(zheBg)/2), getlocal("ac_ghost_lb3", {shopCfg.showRate * 100}), G_getLS(18, 16), {anchorCcp=ccp(0.5, 1), childNum=1})
                if disCount <= 0 then
                    local function lockTouch()
                        if G_checkClickEnable()==false then
                            do
                                return
                            end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        -- 确认提示
                        local function onConfirm()
                            if self.parent and self.parent.tabClick then
                                self.parent:tabClick(0)
                            end
                        end
                        local tipStr = getlocal("ac_kjjh_lb_tipsJump1")
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),tipStr,nil,self.layerNum+1)
                    end
                    local lockSp = G_addSp(itemBg, ccp(zheBg:getPositionX(), G_getH(itemBg)), "ac_kjjh_itemLock.png", {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, touchNum=4, callFun=lockTouch, scale=1/bgScale})
                    -- local lockLb = G_addLb(lockSp, ccp(G_getW(lockSp)/2, G_getH(lockSp)-2), getlocal("skill_lock_btn2"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), childNum=1})
                else
                    -- 光效
                    G_addOneEff(zheBg, getCenterPoint(zheBg), 9, "ac_kjjh_discountEff", {startIdx=0,delay=0.1, childNum=2, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}})
                end

                -- 消耗资源
                local btnY = 18
                if buyNum >= buyLimit then
                    G_addLb(itemBg, ccp(itemBgW/2, btnY), getlocal("soldOut"), G_getLS(20, 18)/bgScale, {anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    local needX = itemBgW/2 - 5
                    local picStr = G_getResourceIcon(needRes.key)
                    local iconNeed = G_addSp(itemBg, ccp(needX, btnY), picStr, {anchorCcp = ccp(1, 0.5), childNum = 3})
                    iconNeed:setScale(40/G_getW(iconNeed)/bgScale)
                    local needNumLabel = G_addLb(itemBg, ccp(needX, btnY), price, G_getLS(20, 18)/bgScale, {anchorCcp=ccp(0, 0.5), childNum=3})
                    if (costRes - math.min(acCoinNum, price)) > ownRes then
                        needNumLabel:setColor(G_ColorRed)
                    end
                end

                -- 按钮
                local function buyFunc()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    
                    -- 已经买完了
                    if buyNum >= buyLimit then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hasBuy"),30)
                        do return end
                    end

                    local function callBack()
                        if self:checkCanRefresh() == true then
                            self:updateUI()
                        end
                    end
            
                    local maxBuyNum = math.min(buyLimit-buyNum, math.floor((ownRes+acCoinNum)/price))
                    self:selectBuyNum(maxBuyNum, itemCfg, price, shopIndex)
                end
                local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=2, anchorCcp=ccp(0.5, 0), childNum=1})
                buyItem:setEnabled(buyNum < buyLimit)

                beginX = beginX + (itemBgW + itemInterval)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

-- 选择购买数量
function acBjkjjhTab3:selectBuyNum(maxBuyNum, item, eachCost, giftIndex)
    local coinKey = FormatItem(acBjkjjhVoApi:getAcCfg("shopProp"))[1].key
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost
        local acCoinNum = acBjkjjhVoApi:getAcItemNum(coinKey) -- 代币数量
        if acCoinNum > 0 then
            totalCost = totalCost - math.min(acCoinNum, totalCost)
        end

        -- 购买回调
        local function buyCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 刷新钻石数量
                playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                
                -- 刷新界面
                self:updateUI()
            end
        end
        
        -- 确认购买
        local function confirmBuy()
            acBjkjjhVoApi:buyR(giftIndex, selectNum, buyCallBack, totalCost)
        end
        G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, selectNum*item.num, item.name}),self.layerNum,confirmBuy)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 450
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = "IconGold.png", num = eachCost, scale = 1}
    params.dataTb.botStr = getlocal("ac_kjjh_lb_deduct")
    params.dataTb.deductCoinNum = acBjkjjhVoApi:getAcItemNum(coinKey)
    G_showSelectNumNewSD(params)
end

function acBjkjjhTab3:updateUI()
    self:refreshItemNode()
    if self ~= nil and self.tvShop ~= nil then
        local recordPoint = self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        self.tvShop:recoverToRecordPoint(recordPoint)
    end
end

function acBjkjjhTab3:dispose()
    G_rp("public/supplyShop/supplyShopImages")
    G_rj("public/acBjkjjh/ac_bjjh_banner2.png")
    self.layerNum = nil
    self.tvShop = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

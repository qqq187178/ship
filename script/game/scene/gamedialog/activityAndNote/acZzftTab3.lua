-- 组装飞艇 商店
acZzftTab3=commonDialog:new()

function acZzftTab3:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/supplyShop/supplyShopImages")
    return nc
end

function acZzftTab3:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acZzftTab3:initTableView()
    -- banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acZzft/ac_zzft_tab3_banner.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- 代币数量
    self:refreshItemNode()

    -- 商品信息
    self.shopList = {}
    local curType = acZzftVoApi:getSelectType()
    if curType then
        self.shopList = acZzftVoApi:getShopItemCfg(nil, true)
    end
    
    local tvY = 10
    local tvH = G_SH - tvY - 360

    self.tvW = G_SW

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, tvH), nil)
    self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tvShop:setAnchorPoint(ccp(0, 0))
    self.tvShop:setPosition(ccp(0, tvY))
    self.tvShop:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tvShop, 2)

    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})
end

function acZzftTab3:refreshItemNode()
    if self.pointNumBg and tolua.cast(self.pointNumBg, "LuaCCScale9Sprite") then
        self.pointNumBg:removeFromParentAndCleanup(true)
        self.pointNumBg = true
    end

    -- 背景
    local pointNumBg = G_addScale9Sp(self.bgLayer, ccp(25, G_SH-340), "ac_zzft_pointBkg.png", CCRect(5,8,1,8), CCSizeMake(100, 24), {anchorCcp=ccp(0, 0.5), childNum=2})
    self.pointNumBg = pointNumBg

    -- 代币图标
    local itemInfo = acZzftVoApi:getShopPropInfo()
    local ownNum = acZzftVoApi:getAcItemNum(itemInfo.key)
    local iconSize = 40
    local upgradeItemIcon = G_getItemIcon(itemInfo, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    upgradeItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    upgradeItemIcon:setAnchorPoint(ccp(0.5, 0.5))
    upgradeItemIcon:setPosition(ccp(0, G_getH(pointNumBg)/2))
    pointNumBg:addChild(upgradeItemIcon, 2)

    -- 剩余数量
    local ownStr = "x"..FormatNumber(ownNum)
    local ownNumLb = G_addLb(pointNumBg, ccp(G_getW(pointNumBg)/2, upgradeItemIcon:getPositionY()), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=2})
end

function acZzftTab3:eventHandler(handler,fn,idx,cel)
    local shopNum=4 -- 每行展示道具的数量
    local cellHeight = 180
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.shopList)/shopNum)
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW,cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemBgW = 150
        local itemW = 80
        local itemInterval = 10
        local cellIndex = idx+1

        local vo = acZzftVoApi:getAcVo()
        local allShopInfo = {} --已购买数量
        if vo and vo.shop then
            allShopInfo = vo.shop
        end

        local beginX = (self.tvW - itemBgW * shopNum - itemInterval * (shopNum - 1))/2 + itemBgW/2
        for i = 1, shopNum, 1 do
            local shopIndex = idx*shopNum+i
            local shopCfg = self.shopList[shopIndex]
            if shopCfg then
                local buyNum = allShopInfo["s"..shopIndex] or 0 -- 已经购买的数量
                local buyLimit = shopCfg.buyLimit

                local coinType=shopCfg.coinType -- 需求代币类型（1=钻石，2=活动积分)

                -- 奖励道具
                local itemCfg = FormatItem(shopCfg.prop)[1]
                -- 价格
                local price = shopCfg.price
                local costInfo = {u={{gems=1,index=1}}}
                if coinType == 2 then
                    costInfo = acZzftVoApi:getAcCfg("shopProp")
                end

                -- 需要花费的资源
                local needRes = FormatItem(costInfo)[1]
                -- 拥有资源的数量
                local ownRes = 0
                if coinType == 1 then -- 钻石
                    ownRes = playerVoApi:getGems()
                elseif coinType == 2 then -- 活动代币
                    ownRes = acZzftVoApi:getAcItemNum(needRes.key)
                end

                local bgStr = "supplyShop_itemBg.png"
                if shopCfg.reset == 1 then -- 每天重置数量的商品
                    bgStr = "ac_zzft_itemBg_daily.png"
                end

                -- 道具背景
                local itemBg = G_addSp(cell, ccp(beginX, cellHeight), bgStr, {anchorCcp=ccp(0.5, 1)})
                local bgScale = 1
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
                if buyLimit > 0 then
                    local numLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2, lbY), (buyLimit-buyNum), 18/bgScale, {anchorCcp=ccp(1, 0.5), childNum=1})
                    if buyLimit > 0 and buyNum >= buyLimit then
                        numLb:setColor(G_ColorRed)
                    end
                    local limitLb = G_addLb(itemBg, ccp(G_getW(itemBg)/2, lbY), "/"..buyLimit, 18/bgScale, {anchorCcp=ccp(0, 0.5), childNum=1})
                end

                -- 消耗资源
                local btnY = 18
                if buyLimit > 0 and buyNum >= buyLimit then
                    G_addLb(itemBg, ccp(itemBgW/2, btnY), getlocal("soldOut"), G_getLS(20, 18)/bgScale, {anchorCcp=ccp(0.5, 0.5), childNum=3})
                else
                    local needX = itemBgW/2 - 5
                    -- 道具图标
                    local coinIcon = G_getItemIcon(needRes, 40, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
                    coinIcon:setAnchorPoint(ccp(1, 0.5))
                    coinIcon:setPosition(ccp(needX, btnY))
                    itemBg:addChild(coinIcon, 3)
                    -- 价格
                    local needNumLabel = G_addLb(itemBg, ccp(needX, btnY), price, G_getLS(20, 18)/bgScale, {anchorCcp=ccp(0, 0.5), childNum=3})
                    if price > ownRes then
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
                    if buyLimit > 0 and buyNum >= buyLimit then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("hasBuy"),30)
                        do return end
                    end

                    if price > ownRes then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8", {needRes.name}),30)
                        do return end
                    end

                    local function callBack()
                        if self:checkCanRefresh() == true then
                            self:updateUI()
                        end
                    end
            
                    local maxBuyNum 
                    if buyLimit > 0 then
                        maxBuyNum = math.min(buyLimit-buyNum, math.floor(ownRes/price))
                    else
                        maxBuyNum = math.floor(ownRes/price)
                    end
                    self:selectBuyNum(maxBuyNum, itemCfg, price, shopIndex, needRes)
                end
                local buyItem, buyMenu = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=3, anchorCcp=ccp(0.5, 0), childNum=1})
                if buyLimit > 0 then
                    buyItem:setEnabled(buyNum < buyLimit)
                end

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
function acZzftTab3:selectBuyNum(maxBuyNum, item, eachCost, giftIndex, costInfo)
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost

        -- 购买回调
        local function buyCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 刷新钻石数量
                if costInfo.key == "gems" then
                    playerVoApi:setGems(playerVoApi:getGems()-totalCost)
                end
                
                -- 刷新界面
                self:updateUI()
            end
        end
        
        -- 确认购买
        local function confirmBuy()
            acZzftVoApi:buyR(giftIndex, selectNum, buyCallBack, totalCost)
        end
        if costInfo.key == "gems" then
            G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, selectNum*item.num, item.name}),self.layerNum,confirmBuy)
        else
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmBuy,getlocal("dialog_title_prompt"),getlocal("armyFormation_lb_exchangeTips3",{totalCost, costInfo.name, selectNum * item.num, item.name}),nil,self.layerNum+1)
        end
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
    params.dataTb.costItem = { pic = costInfo.pic, num = eachCost, scale = 0.5}
    G_showSelectNumNewSD(params)
end

function acZzftTab3:updateUI()
    self:refreshItemNode()
    if self ~= nil and self.tvShop ~= nil then
        local recordPoint = self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        self.tvShop:recoverToRecordPoint(recordPoint)
    end
end

function acZzftTab3:dispose()
    G_rp("public/supplyShop/supplyShopImages")
    G_rj("public/acZzft/ac_zzft_tab3_banner.jpg")
    G_rj("public/ac_newBkg.jpg")
    self.layerNum = nil
    self.tvShop = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

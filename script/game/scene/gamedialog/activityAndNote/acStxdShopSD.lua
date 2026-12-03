-- 沙滩小店 商店
acStxdShopSD=newSmallDialog:new()

function acStxdShopSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    G_ap("public/supplyShop/supplyShopImages")

	return nc
end

function acStxdShopSD:initContent()
    self.allShopCfg = acStxdVoApi:getAcCfg("shopList")

    self.tabIdx = 1
    self.bgLayer:setOpacity(0)
    self.closeBtn:setPositionX(99999)

    self.shopData = acStxdVoApi:getShopByGroup(self.tabIdx)
    self.cellHeight = 195
    self.iconHeight = 80
    self.cellWidth = self.dialogWidth
    self.iconNum = 3
    self.posXTb = G_getIconSequencePosx(2,self.cellWidth/self.iconNum,self.cellWidth/2,self.iconNum)
    self.shopProp = acStxdVoApi:getShopPropInfo()
    
    local acVo = acStxdVoApi:getAcVo()
    local bgPic = "ac_stxd_shopBg.png"
    if acVo and acVo.version == 3 then
        bgPic = "ac_stxd_shopBg_v2.png"
    elseif acVo and acVo.version >= 4 then
        bgPic = "ac_stxd_shopBg_v"..acVo.version..".png"
    end
    -- 背景
    local bg = G_addScale9Sp(self.bgLayer,ccp(self.dialogWidth/2, 0),bgPic,CCRect(260,480,1,10),CCSizeMake(self.dialogWidth, self.dialogHeight),{anchorCcp=ccp(0.5, 0), childNum=1})
    -- 解锁描述
    self.lbUnlock = G_addLb(self.bgLayer, ccp(15, 425), "", G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), fColor=ccc3(249, 169, 98)})

    -- 商店页签
    self:initTab()

end

function acStxdShopSD:initTab()
    self.tabBtnTb = {}
    local btnW1=136
    local midW1=44
    local sx=84
    local tabBtn=CCMenu:create()
    for i = 1, #self.allShopCfg, 1 do
        local function clickTab()
            self:clickTab(i)
        end

        local tabBtnItem = CCMenuItemImage:create("ac_stxd_tab.png","ac_stxd_tabDown.png","ac_stxd_tabDown.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5, 0.5))
        tabBtnItem:setTag(i)
        tabBtnItem:registerScriptTapHandler(clickTab)
        tabBtnItem:setPosition(ccp(sx+(btnW1+midW1)*(i-1), 465))
        tabBtn:addChild(tabBtnItem)
        self.tabBtnTb[i]=tabBtnItem

        local lb=GetTTFLabelWrap(i, G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)

        if i == self.tabIdx then
            self.tabBtnTb[i]:setEnabled(false)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(255, 255, 255))
            end
        else
            self.tabBtnTb[i]:setEnabled(true)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(175, 168, 164))
            end
        end

        -- 商店解锁状态
        local lockSp = G_addSp(tabBtnItem, ccp(G_getW(tabBtnItem)-30, G_getH(tabBtnItem)/2), "ac_stxd_iconLock.png", {anchorCcp=ccp(0.5,0.5), tag=666, noTouch=true})
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    tabBtn:setPosition(ccp(0,0.5))
    self.bgLayer:addChild(tabBtn, 2)

    self:refreshShop()
end

function acStxdShopSD:clickTab(idx)
    self.tabIdx = idx
    for i = 1, #self.allShopCfg, 1 do
        if i == self.tabIdx then
            self.tabBtnTb[i]:setEnabled(false)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(255, 255, 255))
            end
        else
            self.tabBtnTb[i]:setEnabled(true)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(175, 168, 164))
            end
        end
    end
    self:refreshShop()
end

function acStxdShopSD:refreshShop(recoverTvPos)
    self.shopData = acStxdVoApi:getShopByGroup(self.tabIdx)

    if self.tvShop then
        local recordPoint=self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        if recoverTvPos == true then
            self.tvShop:recoverToRecordPoint(recordPoint)
        end
    else
        -- tv
        local tvY = 25
        local tvH = 385

        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tvShop = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.dialogWidth, tvH), nil)
        self.tvShop:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
        self.tvShop:setAnchorPoint(ccp(0, 0))
        self.tvShop:setPosition(ccp(0, tvY))
        self.tvShop:setMaxDisToBottomOrTop(80)
        self.bgLayer:addChild(self.tvShop, 1)
    end

    -- 刷新页签按钮上的锁
    local acVo = acStxdVoApi:getAcVo()
    if acVo and activityVoApi:isStart(acVo) == true then
        local costCoin = acVo.costCoin or 0
        for i = 1, #self.allShopCfg, 1 do
            local isUnlock = acStxdVoApi:checkShopUnlock(i)
            local lockSp = tolua.cast(self.tabBtnTb[i]:getChildByTag(666), "CCSprite")
            if lockSp and lockSp.setVisible then
                lockSp:setVisible(isUnlock == false)
            end
        end

        -- 解锁描述
        local descStr = ""
        local flag, need = acStxdVoApi:checkShopUnlock(self.tabIdx)
        if flag == false then
            descStr = getlocal("ac_stxd_coinNeed", {need - costCoin, self.shopProp.name})
        end
        self.lbUnlock:setString(descStr)
    end
end

function acStxdShopSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
		return math.ceil((#self.shopData)/self.iconNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.cellWidth, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        
        local function checkTvScroll()
            if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local ownCoinNum = acStxdVoApi:getAcItemNum(self.shopProp.key)

        for rowIdx = 1, self.iconNum, 1 do

            local cellIdx = idx * self.iconNum + rowIdx
            local cellData = self.shopData[cellIdx]
            if cellData then
                -- 道具背景
                local itemBg = G_addSp(cell, ccp(self.posXTb[rowIdx],self.cellHeight/2), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5,0.5)})
                local itemBgW = itemBg:getContentSize().width

                local itemData = FormatItem(cellData.r)[1]
                -- 道具图标
                local icon, iconScale = G_addItem(itemBg, self.layerNum, ccp(itemBgW/2, G_getH(itemBg) - 35), self.iconHeight, itemData, {anchorCcp=ccp(0.5, 1),isShowNum=true,childNum=1,showFdj=true,touchNum=3})
                local buyNum = acStxdVoApi:getShopPropBuyTimes(self.tabIdx, cellData.index)
                local leftNum = cellData.limit - buyNum
                local leftNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{leftNum,cellData.limit}), 20)
                leftNumLb:setAnchorPoint(ccp(0.5, 1))
                leftNumLb:setPosition(itemBgW/2, icon:getPositionY()-icon:getContentSize().height*iconScale-2)
                itemBg:addChild(leftNumLb, 1)

                local costNum = cellData.cost
                local cp = {}
                cp[self.shopProp.type] = {}
                cp[self.shopProp.type][self.shopProp.key] = costNum
                
                local costItem = FormatItem(cp)[1]
                -- 按钮
                local function buyFunc()
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    if(checkTvScroll() == false)then
                        do return end
                    end

                    local isUnlock, needNum = acStxdVoApi:checkShopUnlock(self.tabIdx)
                    if isUnlock == false then
                        G_showTipsDialog(getlocal("ac_stxd_shopLock", {needNum, self.shopProp.name}))
                        do return end
                    end

                    local own = acStxdVoApi:getAcItemNum(self.shopProp.key)

                    if own < costNum then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_gpsj_lb8", {self.shopProp.name}),28)
                        do return end
                    end

                    local function buyCallBack()
                        self:refreshShop(true)
                    end
            
                    local function buyHandler()
                        acStxdVoApi:exchangeItem(self.tabIdx, cellData.index, buyCallBack)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{costNum, self.shopProp.name}),nil,self.layerNum+1) 
                end
                local buyItem = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=3, anchorCcp=ccp(0.5, 0), childNum=1})

                if leftNum > 0 then
                    local priceLb = G_addLb(buyItem, ccp(buyItem:getContentSize().width/2 + 15, buyItem:getContentSize().height/2), costItem.num, 20, {anchorCcp=ccp(0.5, 0.5)})
                    local coinSp = G_addItem(buyItem, self.layerNum, ccp(buyItem:getContentSize().width/2-G_getW(priceLb)/2+15, buyItem:getContentSize().height/2), 40, costItem, {isShowTip=false,isNoBg=true,anchorCcp=ccp(1,0.5)})

                    if ownCoinNum < costNum then
                        priceLb:setColor(G_ColorRed)
                    end
                else
                    buyItem:setEnabled(false)
                    G_addLb(buyItem, ccp(buyItem:getContentSize().width/2, buyItem:getContentSize().height/2), getlocal("soldOut"), 20, {anchorCcp=ccp(0.5, 0.5)})
                end
            end
                
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded" then
    end
end

function acStxdShopSD:dispose()
    G_rp("public/supplyShop/supplyShopImages")

    self.layerNum = nil
	self.cellHeight = nil
    if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end
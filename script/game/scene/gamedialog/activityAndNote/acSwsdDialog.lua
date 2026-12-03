-- 五周年 守卫商店
acSwsdDialog = commonDialog:new()

function acSwsdDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.moneyLbs = {}

    return nc
end 

function acSwsdDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
		if ret==true and sData.data.wxtm then
			acWxtmVoApi:updateData(sData.data.wxtm)
            self:initTitle()
            self:updateUI()
        end
    end 
	socketHelper:wxtm_refresh(realSwitchSubTab)
end

function acSwsdDialog:initTitle()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    --self.closeBtn:setPosition(ccp(self.bgSize.width-60, self.bgSize.height-60))

    local vo=acWxtmVoApi:getAcVo()
    local cfg=vo.acCfg

    -- 顶上的banner
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acAnniversary5/ac_wxtm_swsdBkg.jpg", ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight - 80), {anchorCcp=ccp(0.5,1), childNum=1, layerNum=self.layerNum, touchNum=3})
    local bkgW=bkg:getContentSize().width
    local bkgH=bkg:getContentSize().height


    -- -- 活动时间
    local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
    acLabel:setAnchorPoint(ccp(0.5, 1))
    acLabel:setPosition(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 90)
    self.bgLayer:addChild(acLabel,5)
    
    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
    local timeLabel = GetTTFLabel(timeStr,22)
    timeLabel:setAnchorPoint(ccp(0.5,1))
    timeLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 110))
    self.bgLayer:addChild(timeLabel,5)
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(self.bgLayer:getContentSize().width - 30, self.bgLayer:getContentSize().height - 115), 3, "ac_wxtm_swsd_info",{touchNum=5, scale=1})

    -- 道具信息
    for i = 1, 2 do -- shopProp1（高级代币 p5997） shopProp2（普通代币 p5998）
        local propData = vo.acCfg["shopProp"..i]
        local itemTb = FormatItem(propData)
        local item = itemTb[1]
        local goldSp = G_getItemIcon(item, 45, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
        goldSp:setAnchorPoint(ccp(1, 0.5))
        goldSp:setPosition(G_getW(bkg) - 120, 80 - (i - 1)* 50)
        bkg:addChild(goldSp)
        goldSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        
        local priceLb2 = GetTTFLabel(bagVoApi:getItemNumId(item.id), G_t5)
        priceLb2:setAnchorPoint(ccp(0, 0.5))
        priceLb2:setPosition(G_getW(bkg) - 120 + 10, 80 - (i - 1)* 50)
        bkg:addChild(priceLb2)
        self.moneyLbs[i] = priceLb2

        local function toget()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acSwsdCoinGetSmallDialog"
            local sDialog = acSwsdCoinGetSmallDialog:new()
            sDialog:init(self.layerNum + 1)
        end
        G_addBtn(bkg, self.layerNum, ccp(G_getW(bkg) - 120 + 70, 80 - (i - 1)* 50), nil, "ac_wxtm_shopget.png", "ac_wxtm_shopget.png", toget, {childNum=9})
    end
    self.tvW=G_VisibleSizeWidth
    self.tvH = bkg:getPositionY() - G_getH(bkg) - 35
    self.cellWidth = G_VisibleSizeWidth - 20

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.tvW, self.tvH), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(ccp(10, 25))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)

end

function acSwsdDialog:eventHandler(handler,fn,idx,cel)
    local acVo = acWxtmVoApi:getAcVo()
    if fn == "numberOfCellsInTableView" then
        return #acVo.acCfg.rechargeShopList
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self:getCellHeight(idx))
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local cellIndex = idx + 1
        local cellData = acVo.acCfg.rechargeShopList[cellIndex]
        local height = self:getCellHeight(idx)
        local fontSize = G_getLS(20,16)

        -- 第几个分组
        local baseNameSp = G_addScale9Sp(cell, ccp(0, height), "ac_wxtm_taskTitleBg2.png", CCRect(310, 24, 1, 1), CCSizeMake(620, 48), {anchorCcp=ccp(0, 1)} )
        local titleLb = G_addWrapLb(baseNameSp, ccp(10, G_getH(baseNameSp)/2), getlocal("ac_wxtm_baseName"..cellIndex), G_getLS(22,18), self.cellWidth - 20, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left"})
        local beginPosY = height - baseNameSp:getContentSize().height - 10
        local singleHeight = 162
        local fontSize = G_getLS(20,16)

        -- 基地守卫状态的图标
        local baseState = acWxtmVoApi:getBaseState(cellIndex)
        if baseState ~= 3 then
            G_addSp(baseNameSp, ccp(G_getW(baseNameSp) - 15, G_getH(baseNameSp)/2), "ac_wxtm_battleIcon"..baseState..".png", {anchorCcp=ccp(1, 0.5), scale = 0.9})
        end
        -- 商品数据
        for i = 1, #cellData do
            local itemData = cellData[i]

            local backSprie = G_addScale9Sp(cell, ccp(0, beginPosY - 5 - (i - 1)*singleHeight), "ac_wxtm_swsd_cellbg.png", CCRect(310, 78, 1, 1), CCSizeMake(620, singleHeight - 5), {anchorCcp=ccp(0, 1)})
            -- 剩余兑换次数
            local descStr = " "
            if itemData.limit then
                local leftNum = math.max(itemData.limit - acVo.shop[cellIndex][i], 0)
                descStr = getlocal("activity_jnbsd_list_desc", {leftNum, itemData.limit})
            else
                descStr = getlocal("ac_swsd_allcanbuy")
            end
            
            G_addWrapLb(backSprie, ccp(10, G_getH(backSprie) - 5), descStr, fontSize, G_getW(backSprie) - 20, {anchorCcp=ccp(0, 1), lbType="left"})

            local bgWidth = backSprie:getContentSize().width
            local bgHeight = backSprie:getContentSize().height

            -- 道具信息
            local award = FormatItem(itemData.r)

            local function checkTvScroll()
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
    
            for j = 1, #award do
                local icon, iconScale = G_getItemIcon(award[j], 80, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0, 0.5))
                icon:setPosition(ccp(15 + (j - 1) * 95, 60))
                backSprie:addChild(icon)
                
                local numLabel = GetTTFLabel("x"..FormatNumber(award[j].num), 18 / iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(icon:getContentSize().width - 10, 0)
                icon:addChild(numLabel, 1)
            end

            -- 需要的代币数量
            local pricePosX = {backSprie:getContentSize().width-50, backSprie:getContentSize().width-140}
            local priceIdx = 0
            local price1 = nil
            local price2 = nil

            -- 原价
            G_addWrapLb(backSprie, ccp(pricePosX[2] - 30, backSprie:getContentSize().height - 50), getlocal("activity_xpzp_tab2_origin_price"), G_getLS(20,16), 120, {anchorCcp=ccp(1, 0.5), lbType="right"})
            -- 守卫成功
            G_addWrapLb(backSprie, ccp(pricePosX[2] - 30, backSprie:getContentSize().height - 80), getlocal("ac_wxtm_lb32"), G_getLS(20,16), 120, {anchorCcp=ccp(1, 0.5), lbType="right"})

            for i = 1, 2 do
                priceIdx = priceIdx + 1
                if baseState == 1 then
                    if itemData["discountPrice"..i] then
                        if i == 1 then
                            price1 = itemData["discountPrice"..i]
                        elseif i == 2 then
                            price2 = itemData["discountPrice"..i]
                        end
                    end
                else
                    if itemData["price"..i] then
                        if i == 1 then
                            price1 = itemData["price"..i]
                        elseif i == 2 then
                            price2 = itemData["price"..i]
                        end
                    end
                end

                -- 原价
                local propData = acVo.acCfg["shopProp"..i]
                local itemTb = FormatItem(propData)
                local item = itemTb[1]
                local goldSp = G_getItemIcon(item, 30, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                goldSp:setAnchorPoint(ccp(1, 0.5))
                goldSp:setPosition(pricePosX[priceIdx], backSprie:getContentSize().height - 50)
                backSprie:addChild(goldSp)
                
                local priceNum = itemData["price"..i] or 0
                local priceLb1 = GetTTFLabel(priceNum, 20)
                priceLb1:setAnchorPoint(ccp(0, 0.5))
                priceLb1:setPosition(pricePosX[priceIdx]+5, backSprie:getContentSize().height - 50)
                backSprie:addChild(priceLb1)

                -- 折扣价
                local goldSp = G_getItemIcon(item, 30, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                goldSp:setAnchorPoint(ccp(1, 0.5))
                goldSp:setPosition(pricePosX[priceIdx], backSprie:getContentSize().height - 80)
                backSprie:addChild(goldSp)
                local priceLb2 = GetTTFLabel(itemData["discountPrice"..i] or 0, 20)
                priceLb2:setAnchorPoint(ccp(0, 0.5))
                priceLb2:setPosition(pricePosX[priceIdx]+5, backSprie:getContentSize().height - 80)
                backSprie:addChild(priceLb2)

                -- 字体颜色
                if itemData["price"..i] and bagVoApi:getItemNumId(item.id) < itemData["price"..i] then
                    priceLb1:setColor(G_ColorRed)
                else
                    priceLb1:setColor(G_ColorWhite)
                end
                
                if itemData["discountPrice"..i] and bagVoApi:getItemNumId(item.id) < itemData["discountPrice"..i] then
                    priceLb2:setColor(G_ColorRed)
                else
                    priceLb2:setColor(G_ColorWhite)
                end
            end

            -- 兑换按钮
            local function getListRewardCallback(...)
                if checkTvScroll()==false then
                    do return end
                end
                PlayEffect(audioCfg.mouseClick)
                
                -- 是否有存货
                if itemData.limit then
                    if(acVo.shop[cellIndex][i] >= itemData.limit)then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("activity_czzj_tab2_prop_not_enough"), 28)
                        return
                    end
                end
                
                local isEnough = true
                for i = 1, 2 do
                    local propData = acVo.acCfg["shopProp"..i]
                    local itemTb = FormatItem(propData)
                    local item = itemTb[1]

                    local priceNum = 0
                    if itemData["price"..i] then
                        priceNum = itemData["price"..i]
                    end
                    if baseState == 1 then
                        if itemData["discountPrice"..i] then
                            priceNum = itemData["discountPrice"..i]
                        else
                            priceNum = 0
                        end
                    end
                    local goldNum = bagVoApi:getItemNumId(item.id)
                    if(goldNum < priceNum)then
                        isEnough = false
                        break
                    end
                end

                if(isEnough == false)then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("backstage30055"), 28)
                    return
                end

                local function callFun(useNum)
                    local num = useNum
                    local function rewardCallback(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            acVo:updateSpecialData(sData.data.wxtm)
        
                            -- 扣除消耗的币
                            for i = 1, 2 do
                                local propData = acVo.acCfg["shopProp"..i]
                                local itemTb = FormatItem(propData)
                                local item = itemTb[1]
            
                                if i == 1 and price1 then
                                    bagVoApi:useItemNumId(item.id, price1 * useNum)
                                elseif i == 2 and price2 then
                                    bagVoApi:useItemNumId(item.id, price2 * useNum)
                                end
                            end
                            
                            FormatItem2(sData.data.wxtm.reward, true, true)
                            self:updateUI()
                        end
                    end
                    socketHelper:wxtm_shop(cellIndex, i, num, rewardCallback)
                end
                local function sureHandler(useNum)
                    callFun(useNum)
                end
                local td = acWxtmShopSelectNumDialog:new()
                local minNum = 1
                local leftNum = self:getMaxRechargeNum(price1, price2, itemData.limit, acVo.shop[cellIndex][i])
                td:init(self.layerNum+1,sureHandler,minNum,leftNum, price1, price2)
            end
            
            local btnItem = GetButtonItem("ac_wxtm_btng.png", "ac_wxtm_btng.png", "ac_wxtm_btng.png", getListRewardCallback, nil, getlocal("code_gift"), G_getLS(22,16),102)
            btnItem:setAnchorPoint(ccp(1,0.5))
            btnItem:setPosition(backSprie:getContentSize().width-20, 30)
            local btnMenu = CCMenu:createWithItem(btnItem)
            btnMenu:setPosition(0,0)
            btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
            backSprie:addChild(btnMenu)
            if itemData.limit then
                if acVo.shop[cellIndex][i] >= itemData.limit then
                    btnItem:setEnabled(false)
                end
            end

        end

        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acSwsdDialog:getCellHeight(idx)
    local vo = acWxtmVoApi:getAcVo()
    local cellHeight = 0
    if vo.acCfg.rechargeShopList[idx + 1] then
        cellHeight = #vo.acCfg.rechargeShopList[idx + 1] * 165 + 65
    end
    return cellHeight

end

function acSwsdDialog:getMaxRechargeNum(price1, price2, limit, curRechargeNum)
    local acVo = acWxtmVoApi:getAcVo()
    local num = 0
    local itemCount1 = bagVoApi:getItemNumId(FormatItem(acVo.acCfg["shopProp1"])[1].id)
    local itemCount2 = bagVoApi:getItemNumId(FormatItem(acVo.acCfg["shopProp2"])[1].id)
    if price1 ~= nil and price2 == nil then
        num = math.floor(itemCount1/price1)
    elseif price2 ~= nil and price1 == nil then
        num = math.floor(itemCount2/price2)
    elseif price1 ~= nil and price2 ~= nil then
        num = math.min(math.floor(itemCount2/price2), math.floor(itemCount1/price1))
    end
    if limit ~= nil then
        num = math.min(limit - curRechargeNum, num)
    end
    return num
end

function acSwsdDialog:tick()

end

function acSwsdDialog:updateUI()
    local acVo = acWxtmVoApi:getAcVo()

    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    
    for i = 1, 2 do
        local propData = acVo.acCfg["shopProp"..i]
        local itemTb = FormatItem(propData)
        local item = itemTb[1]
        self.moneyLbs[i]:setString(bagVoApi:getItemNumId(item.id))
    end
end

function acSwsdDialog:hideMainUI()

end

function acSwsdDialog:dispose()
end



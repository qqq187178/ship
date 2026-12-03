-- 异种入侵 活动主界面
acYzrqDialog=commonDialog:new()

function acYzrqDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acYzrq/acYzrqImages")

    return nc
end

function acYzrqDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local acProp = acYzrqVoApi:getAcPropInfo()

    -- banner
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acYzrq/ac_yzrq_banner.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), layerNum=self.layerNum, touchNum=5})
    self.bannerSp = bannerSp
    -- 活动时间
    local fontSize = G_getLS(20, 18)
    local timeStr1 = acYzrqVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-110), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0), fColor=G_subTitleColor,childNum=12})
    local timeLabel1 = G_addLb(self.bgLayer, ccp(timeLabel1:getPositionX(), timeLabel1:getPositionY()-2), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1), childNum=12})

    -- i
    local VReward = FormatItem(acYzrqVoApi:getAcCfg("VReward"))[1]
    local EReward = FormatItem(acYzrqVoApi:getAcCfg("EReward"))[1]
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 30, timeLabel1:getPositionY()), 4, "ac_yzrq_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), paramTb={nil, {acYzrqVoApi:getAcCfg("activenum")}, {acProp.name}, {VReward.num, EReward.num, VReward.name, EReward.name}}, touchNum=6})

    local btnY = 30
    -- 前往
    local function btnHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 11 then
            if infoStationVoApi:isOpen() == false then
                G_showTipsDialog(getlocal("funcWillOpen"))
            elseif tonumber(playerVoApi:getPlayerLevel()) < infoStationCfg.openLv then
                G_showTipsDialog(getlocal("newUI_speed_lb7", {infoStationCfg.openLv}))
            else
                G_goToDialog("wq", self.layerNum, true)
            end
        elseif tag == 12 then
            local function callBack() -- 领特权奖励之后的回调
                if G_checkCanRrefreshAfterRequest(self) == true then
                    local rFlag = acYzrqVoApi:getPriRewardStatus()
                    self.redPoint_pri:setVisible(rFlag==1)
    
                    self:updateUI()
                end
            end
            acYzrqVoApi:showPriDialog(self.layerNum+1, callBack)
        end
    end
    local scaleValue = 119/156
    G_addBtn(bannerSp, self.layerNum, ccp(G_getW(bannerSp)-210, btnY), getlocal("jumpButton"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=6, scale=scaleValue, fsize=G_getLS(20, 18)/scaleValue, tag=11})
    -- 特权按钮
    local btnPri = G_addBtn(bannerSp, self.layerNum, ccp(G_getW(bannerSp)-70, btnY), getlocal("dailyTask_sub_title_4"), "ac_yzrq_btnPri.png", "ac_yzrq_btnPri.png", btnHandler, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=6, fsize=G_getLS(20, 18), tag=12})
    self.redPoint_pri = G_addSp(btnPri,ccp(G_getW(btnPri)-5, G_getH(btnPri)-5),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=6})
    local rFlag = acYzrqVoApi:getPriRewardStatus()
    self.redPoint_pri:setVisible(rFlag==1)

    self.shopCfg = acYzrqVoApi:getAcCfg("shopList")
    -- 活动道具拥有数量 
    local lbOwn = G_addLb(bannerSp, ccp(10, btnY), getlocal("propOwned"), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    local itemIcon = G_getItemIcon(acProp, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setAnchorPoint(ccp(0, 0.5))
    itemIcon:setPosition(lbOwn:getPositionX()+G_getW(lbOwn)+5, btnY)
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-6);
    bannerSp:addChild(itemIcon, 1)
    local ownNum = 0
    self.ownNumLb = G_addLb(bannerSp, ccp(itemIcon:getPositionX()+43, btnY), getlocal("fireLand_bloodNum", {ownNum}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5)})
    -- 描述
    local descLb = G_addWrapLb(bannerSp, ccp(150, G_getH(bannerSp)-135), getlocal("ac_yzrq_bannerDesc", {acProp.name}), G_getLS(20, 18), 270, {anchorCcp=ccp(0.5, 0.5), childNum=2,lbType="left", fColor=ccc3(233, 245, 254)})
    descLb:setRotationX(10)
    local function refreshFunc()
        self:initContent()
    end
    refreshFunc()
    -- acYzrqVoApi:requestInitData(refreshFunc)
end

function acYzrqDialog:initContent()
    -- 活动道具拥有数量
    local ownNum = acYzrqVoApi:getCurPNum()
    self.ownNumLb:setString(getlocal("fireLand_bloodNum", {ownNum}))

    self.shopData = self:sortShop()

    local tvY = 20
    local tvH = self.bannerSp:getPositionY()-G_getH(self.bannerSp)-10-tvY
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW, tvH),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(0,tvY))
    self.bgLayer:addChild(self.tv,3)
end

function acYzrqDialog:sortShop()
    local ret = {}
    local shopBuyInfo = acYzrqVoApi:getExchangeNum() or {}
    for k, v in pairs(self.shopCfg) do
        local sortIndex = v.index
        local maxBuyNum = v.limit
        local buyNum = shopBuyInfo["i"..v.index] or 0
        if buyNum >= maxBuyNum then
            sortIndex = v.index + 1000
        end
        table.insert(ret, {v, buyNum, sortIndex})
    end
    local function sortFunc(a,b)
        if a and b and a[3] and b[3] then
            return a[3] < b[3]
        end
    end
    table.sort(ret, sortFunc)

    return ret
end

function acYzrqDialog:eventHandler(handler,fn,idx,cel)
    local cellH=155
    if fn=="numberOfCellsInTableView" then
        return #self.shopData
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_SW, cellH)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx + 1
        local shopInfo = self.shopData[cellIdx]


        local itemCfg = shopInfo[1]

        -- 背景
        local cellBkg = G_addScale9Sp(cell, ccp(G_SW/2, cellH), "bagItemBg2.png", CCRect(285, 100, 10, 5), CCSizeMake(G_SW-15, cellH-5), {anchorCcp=ccp(0.5, 1), childNum=1, touchNum=1, layerNum=self.layerNum})

        local iconY = G_getH(cellBkg)/2
        -- 箭头
        G_addSp(cellBkg, ccp(177, iconY), "newUI_arrow2.png", {scale=0.7, anchorCcp=ccp(0.5,0.5), childNum=1})
        
        -- 消耗物品
        local acProp = acYzrqVoApi:getAcPropInfo()
        local iconW = 100
        local costIcon = G_getItemIcon(acProp, iconW, true, self.layerNum)
        costIcon:setAnchorPoint(ccp(0.5, 0.5))
        costIcon:setPosition(75, iconY)
        costIcon:setTouchPriority(-(self.layerNum-1)*20-2);
        cellBkg:addChild(costIcon, 1)
        local lb_cost = G_addLb(cellBkg, ccp(costIcon:getPositionX()+iconW/2-5, costIcon:getPositionY()-iconW/2+5), getlocal("fireLand_bloodNum", {itemCfg.num}), G_getLS(20, 18), {anchorCcp=ccp(1, 0), childNum=2})
        -- 获得物品
        local gainItem = FormatItem(itemCfg.r)[1]
        local gainIcon = G_getItemIcon(gainItem, iconW, true, self.layerNum)
        gainIcon:setAnchorPoint(ccp(0.5, 0.5))
        gainIcon:setPosition(275, iconY)
        gainIcon:setTouchPriority(-(self.layerNum-1)*20-2);
        cellBkg:addChild(gainIcon, 1)
        local lb_get = G_addLb(cellBkg, ccp(gainIcon:getPositionX()+iconW/2-5, gainIcon:getPositionY()-iconW/2+5), getlocal("fireLand_bloodNum", {gainItem.num}), G_getLS(20, 18), {anchorCcp=ccp(1, 0), childNum=2})

        if gainItem.type=="p" then
            G_showPropDetail2(gainItem.key,gainIcon,nil,nil,self.layerNum,88,-326,nil,-(self.layerNum-1)*20-3)
        end

        local btnX = 525
        local btnY = 53
        -- 兑换按钮
        local function refreshFunc()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:updateUI()
            end
        end
        local function showSelectNum()

            local ownNum = acYzrqVoApi:getCurPNum()
            if ownNum < itemCfg.num then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {acProp.name}))
                do return end
            end

            local maxCanBuyNum 
            if itemCfg.limit then
                local curExchangeNum = shopInfo[2]
                local maxExchangeNum = itemCfg.limit
                local leftN = math.max(0, maxExchangeNum - curExchangeNum)
                maxCanBuyNum = math.min(leftN, math.floor(ownNum/itemCfg.num))
            else
                maxCanBuyNum = math.min(50, math.floor(ownNum/itemCfg.num))
            end

            local function selectCallBack(selectNum)
                acYzrqVoApi:exchangeItem(refreshFunc, itemCfg.index, selectNum)
            end

            acYzrqVoApi:showExchangeSD(self.layerNum+1, selectCallBack, acProp, gainItem, itemCfg.num, itemCfg.index, maxCanBuyNum)

        end
        local btnExchange = G_addBtn(cellBkg, self.layerNum, ccp(btnX, btnY), getlocal("code_gift"), "newUI_btn5.png", "newUI_btn5.png", showSelectNum, {anchorCcp=ccp(0.5,0.5), childNum=3, touchNum=3, fsize=G_getLS(20, 18)})
        
        -- 剩余兑换数量
        if itemCfg.limit then -- 有数量上限
            local curExchangeNum = shopInfo[2]
            local maxExchangeNum = itemCfg.limit
            local leftN = math.max(0, maxExchangeNum - curExchangeNum)
            local numLb = G_addLb(cellBkg, ccp(btnX, btnY+37), getlocal("ac_redbagback_lb3", {leftN, maxExchangeNum}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
            if leftN <= 0 then
                numLb:setColor(G_ColorRed)
                btnExchange:setEnabled(false)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acYzrqDialog:updateUI()
    -- 活动道具拥有数量
    if self.ownNumLb then
        local ownNum = acYzrqVoApi:getCurPNum()
        self.ownNumLb:setString(getlocal("fireLand_bloodNum", {ownNum}))    
    end

    if self.tv then
        self.shopData = self:sortShop()

        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acYzrqDialog:dispose()
    G_rj("public/acYzrq/ac_yzrq_banner.png")
    G_rp("public/acYzrq/acYzrqImages")
    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end


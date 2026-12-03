-- 火线补给 海盗商人页签
supplyShopTabPirateMerchant=commonDialog:new()

function supplyShopTabPirateMerchant:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function supplyShopTabPirateMerchant:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    -- banner
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/supplyShop/supplyPirateShop_banner.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 1))
    topBg:setPosition(G_VisibleSizeWidth/2, G_SH-80)
    self.bgLayer:addChild(topBg,2)
    local topW = G_getW(topBg)
    local topH = G_getH(topBg)

    self.topBg = topBg

    -- 防止点穿
    local function nilFunc()
    end
    local touchBlock = G_addScale9Sp(self.bgLayer, ccp(0, topBg:getPositionY() - topH), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), childNum=1, touchNum=5, layerNum=self.layerNum, callFun=nilFunc, opacity=0})

    local tb = {paramTb = {nil,nil,nil,nil,{supplyShopVoApi:getPirateConfig("groupDays")}}, anchorCcp = ccp(1, 0.5), touchNum=6}
    local infoItem = G_addInfoBtn(topBg, self.layerNum, ccp(topW - 15, topH-105), 5, "supplyShop_pirate_info", tb)

    -- 刷新倒计时
    self.leftTimeLb = G_addLb(self.bgLayer, ccp(G_VisibleSizeWidth/2, 20), "", G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
    self.leftTimeLb:setColor(G_weakWarningColor)

    self:initTableView()

    self:refreshFun()

    return self.bgLayer
end

function supplyShopTabPirateMerchant:getCellHeight(tab)
    local height = self.cellHeight * math.ceil(self:getRowNum(tab)/self.oneRowNum) + 50
    return height
end

function supplyShopTabPirateMerchant:getCellData(tab,rowIdx)
    return self.shopPropCfg[tab][rowIdx]
end

function supplyShopTabPirateMerchant:getRowNum(tab)
    return self.tabHasPropNum[tab]
end

function supplyShopTabPirateMerchant:refreshShopData()
    self.oneRowNum = 4
    self.cellWidth = (G_SW-16) / self.oneRowNum
    self.cellHeight = 190
    self.iconHeight = 80
    self.cellPosXTb = G_getIconSequencePosx(2,self.cellWidth,G_SW/2,self.oneRowNum)
    self.shopPropCfg = G_clone(supplyShopVoApi:getPirateShopList()) -- 商品配置
    self.shopInfoLen = SizeOfTable(self.shopPropCfg)
    self.tabHasPropNum = {}
    local total = 0 -- 总货品数量
    for k, v in pairs(self.shopPropCfg) do
        self.tabHasPropNum[k] = SizeOfTable(v)
    end
end

function supplyShopTabPirateMerchant:initTableView()

    self:refreshShopData()
    -- tv
    local tvY = 40
    local tvH = self.topBg:getPositionY() - G_getH(self.topBg) - 5 - tvY

    self:refreshCoinInfo(tvY+tvH)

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
    self.bgLayer:addChild(self.tvShop, 1)

    -- 没商品的提示
    local noDataLb = G_addLb(self.bgLayer, ccp(G_SW/2, tvY + tvH/2), getlocal("serverWarLocal_noData"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.noDataLb = noDataLb
    self.noDataLb:setVisible(self.shopInfoLen <= 0)

    local touchBlock = G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, tvY), {anchorCcp=ccp(0, 1), childNum=1, touchNum=4, layerNum=self.layerNum, callFun=function()end,})
    touchBlock:setVisible(false)
end

function supplyShopTabPirateMerchant:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.shopInfoLen
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth,self:getCellHeight(idx+1))
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        if idx == 0 then
            self:refreshShopData()
        end

        local function checkTvScroll()
            if self.tvShop:getScrollEnable() == true and self.tvShop:getIsScrolled() == false then
                return true
            else
                return false
            end
        end

        local tabIdx = idx + 1
        local cellH = self:getCellHeight(tabIdx)

        local titleBkg=G_addSp(cell, ccp(G_VisibleSizeWidth/2,cellH-2), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
        local xScale = G_VisibleSizeWidth/titleBkg:getContentSize().width
        titleBkg:setScaleX(xScale)
        local lineSp = G_addSp(titleBkg, ccp(G_getW(titleBkg)*0.5, G_getH(titleBkg)*0.5), "newUI_line3.png", {anchorCcp=ccp(0.5,0.5)})
        lineSp:setScaleX(1/xScale)
        local cellData = self:getCellData(tabIdx,1)
        local titleLb = G_addLb(titleBkg, ccp(titleBkg:getContentSize().width/2, titleBkg:getContentSize().height/2), getlocal("supplyShop_pirate_tab"..cellData.tab), G_getLS(20,16), {anchorCcp=ccp(0.5, 0.5)})
        titleLb:setScaleX(1/xScale)

        local startPosY = titleBkg:getPositionY()-titleBkg:getContentSize().height-9
        for rowIdx = 1, self:getRowNum(tabIdx), 1 do
            local cellData = self:getCellData(tabIdx,rowIdx)
            if cellData then -- 某一组商品数据

                -- 道具背景
                local itemBg = G_addSp(cell, ccp(self.cellPosXTb[(rowIdx-1)%self.oneRowNum+1],startPosY - math.floor((rowIdx-1)/self.oneRowNum)*(self.cellHeight+8)), "supplyShop_itemBg.png", {anchorCcp=ccp(0.5,1)})
                local itemBgW = itemBg:getContentSize().width

                local itemData = FormatItem(cellData.r)[1]
                -- 道具图标
                local icon, iconScale = G_getItemIcon(itemData, self.iconHeight, true, self.layerNum, checkTvScroll)
                icon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                icon:setAnchorPoint(ccp(0.5, 1))
                icon:setPosition(ccp(itemBgW/2, G_getH(itemBg) - 35))
                itemBg:addChild(icon, 1)
                if itemData.type == "p" then
                    G_showPropDetail2(itemData.key,icon,nil,nil,self.layerNum+1,88,0)
                end

                local leftNum = cellData.limit - supplyShopVoApi:getPiratePropBuyNum(cellData.tab, cellData.index)
                local leftNumLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{leftNum,cellData.limit}), 20)
                leftNumLb:setAnchorPoint(ccp(0.5, 1))
                leftNumLb:setPosition(itemBgW/2, icon:getPositionY()-icon:getContentSize().height*iconScale-2)
                itemBg:addChild(leftNumLb, 1)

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

                    if supplyShopVoApi:getPirateCoinHasNum(cellData.cType) < cellData.price then
                        require "luascript/script/game/gamemodel/activity/acActiveShopVoApi"
                        acActiveShopVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), nil, supplyShopVoApi:getPirateCoinGetWay(cellData.cType), true)
                        do return end
                    end

                    local function callBack()
                        if self:checkCanRefresh() == true then
                            bagVoApi:useItemNumId(supplyShopVoApi:getPirateCoinData(cellData.cType).id,cellData.price)
                            self:updateUI()
                        end
                    end
            
                    local function buyHandler()
                        supplyShopVoApi:requestPirateShopBuy(callBack,cellData.tab,cellData.index,1,self.bgLayer) 
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyHandler,getlocal("dialog_title_prompt"),getlocal("supplyShop_lb2",{cellData.price, supplyShopVoApi:getPirateCoinData(cellData.cType).name}),nil,self.layerNum+1) 
                end
                local buyItem = G_addBtn(itemBg, self.layerNum, ccp(G_getW(itemBg)/2, 0), "", "supplyShop_btn_itemBuy.png", "supplyShop_btn_itemBuy.png", buyFunc, {touchNum=3, anchorCcp=ccp(0.5, 0), childNum=1})

                if leftNum > 0 then

                    local coinSp = supplyShopVoApi:getPirateCoinSp(cellData.cType)
                    coinSp:setAnchorPoint(ccp(1,0.5))
                    coinSp:setPosition(buyItem:getContentSize().width/2-5, buyItem:getContentSize().height/2)
                    coinSp:setScale(40/coinSp:getContentSize().height)
                    buyItem:addChild(coinSp)

                    local priceLb = G_addLb(buyItem, ccp(buyItem:getContentSize().width/2, buyItem:getContentSize().height/2), cellData.price, 20, {anchorCcp=ccp(0, 0.5)})
                    if supplyShopVoApi:getPirateCoinHasNum(cellData.cType) < cellData.price then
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
    elseif fn=="ccTouchEnded"  then
    end
end

function supplyShopTabPirateMerchant:tick()
    if self.initFlag ~= true then
        do return end
    end
    -- 下次刷新剩余时间
    local nextRT = supplyShopVoApi:getRefreshLeftTime()
    if nextRT then
        local leftTime = nextRT - base.serverTime
        if leftTime < 0 then
            self:refreshFun()
        else
            if self.leftTimeLb then
                local timeStr = getlocal("ac_gpsj_lb10", {G_getCountdownTimeStr(leftTime)})
                self.leftTimeLb:setString(timeStr)
            end
        end
    end
end

function supplyShopTabPirateMerchant:updateUI()

    self:refreshShopData()

    if self.noDataLb then
        if self.shopInfoLen > 0 then
            self.noDataLb:setVisible(false)
        else
            self.noDataLb:setVisible(true)
        end
    end

    -- tv
    if self ~= nil and self.tvShop ~= nil then
        local recordPoint = self.tvShop:getRecordPoint()
        self.tvShop:reloadData()
        self.tvShop:recoverToRecordPoint(recordPoint)
    end

    self:refreshCoinInfo()
end

function supplyShopTabPirateMerchant:refreshFun()
    local function callBackFunc()
        if self and self:checkCanRefresh() == true then
            self:updateUI()
            self.initFlag = true
        end
    end
    supplyShopVoApi:requestPirateShopInit(callBackFunc)
end

-- 刷新四种资源的库存量 r1 r2 r3 gems
function supplyShopTabPirateMerchant:refreshCoinInfo(posY)
    if self.coinContentBg == nil and posY then

        self.coinNumTb = {}

        self.coinContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        self.coinContentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,40))
        self.coinContentBg:setAnchorPoint(ccp(0,0))
        self.coinContentBg:setPosition(ccp(0,posY + 5))
        self.coinContentBg:setOpacity(150)
        self.bgLayer:addChild(self.coinContentBg,2)

        local bgWidth = self.coinContentBg:getContentSize().width
        local bgHeight = self.coinContentBg:getContentSize().height

        local coinList = supplyShopVoApi:getPirateConfig("coinList")
        local coinNum = SizeOfTable(coinList)

        local cellWidth = (G_VisibleSizeWidth - 30)/coinNum
        local posXTb = G_getIconSequencePosx(1,cellWidth,60,coinNum)
        
        for k,v in pairs(coinList) do
            local resSp = G_getItemIcon(supplyShopVoApi:getPirateCoinData(v.cType),40,true,self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
            resSp:setAnchorPoint(ccp(0,0.5))
            resSp:setPosition(posXTb[k], bgHeight/2)
            resSp:setTouchPriority(-(self.layerNum-1)*20-6)
            self.coinContentBg:addChild(resSp,2)

            local numLb = GetTTFLabelWrap(FormatNumber(supplyShopVoApi:getPirateCoinHasNum(v.cType)),20,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            numLb:setAnchorPoint(ccp(0,0.5))
            numLb:setPosition(resSp:getPositionX()+resSp:getContentSize().width*resSp:getScale()+10,resSp:getPositionY())
            numLb:setTag(v.cType)
            self.coinContentBg:addChild(numLb,2)
            self.coinNumTb[k] = numLb
        end
    else
        if self.coinNumTb then
            for k, v in pairs(self.coinNumTb) do
                v:setString(FormatNumber(supplyShopVoApi:getPirateCoinHasNum(v:getTag())))
            end
        end
    end
end

function supplyShopTabPirateMerchant:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    spriteController:removeTexture("public/supplyShop/supplyPirateShop_banner.jpg")
end
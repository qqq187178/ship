acActiveShopDialog=commonDialog:new()

-- tabIdx 从0开始
function acActiveShopDialog:new(callBack, tabIdx)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,

        callback=callBack,
    }
    setmetatable(nc,self)
    self.__index=self

    nc.tabParam = tabIdx

    G_ap("public/acCND21/acCND21")
    G_ap("public/acCND21/acCND21_3")
    G_ap("public/acCND21_2/acCND21_2")
    G_ap("public/acFhjtb/acFhjtbImages")
    
    local acCfg = acActiveShopVoApi:getCfg()
    if acCfg.tab and acCfg.tab > 2 then
        for i = 3, acCfg.tab, 1 do
            require ("luascript/script/game/scene/gamedialog/activityAndNote/acActiveShopTab"..i)
        end
    end
    return nc
end

function acActiveShopDialog:resetTab()
    self.selectedTabIndex = self.tabParam or 0
    self.tabNum = SizeOfTable(self.allTabs)
    local index=0

    local btnW1= self.tabNum == 2 and 298 or 210
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, self.tabNum, midW1)

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

end

function acActiveShopDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     elseif (self.selectedTabIndex==2) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
    --     end
    -- end
end

function acActiveShopDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.activeShop then
            acActiveShopVoApi:updateData(sData.data.activeShop) 
            self:initTitle()
        end
    end
    socketHelper:activeShop_refresh(realSwitchSubTab)
end

function acActiveShopDialog:initTitle()
    local vo = acActiveShopVoApi:getAcVo()
    local acCfg = acActiveShopVoApi:getCfg()

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    local bannerStr = "acDW22_shopBanner.png"
    if vo.acCfg.version == 7 then
        bannerStr = "acDW22_shopBanner2.png"
    elseif vo.acCfg.version == 9 then
        bannerStr = "acJSZLG_shopBanner.png"
    elseif vo.acCfg.version >= 10 then
        bannerStr = "ac_acShop_banner"..vo.acCfg.version..".png"
    end

    local banner = G_addSp(self.bgLayer, ccp(G_SW/2,G_SH-80), bannerStr, {anchorCcp=ccp(0.5,1),childNum=0})
    self.banner = banner
    local topForbidBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function () end)
    topForbidBg:setTouchPriority(-(self.layerNum-1)*20-6)
    topForbidBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,410))
    topForbidBg:setVisible(false)
    topForbidBg:setAnchorPoint(ccp(0.5,1))
    topForbidBg:setPosition(G_SW/2,G_SH)
    self.bgLayer:addChild(topForbidBg,9)

    local timeLb1,timeLb2 =G_addAcTime(self.bgLayer, vo.st, vo.acEt, ccp(G_SW/2, G_SH - 170), {anchorCcp=ccp(0.5,1), type=1, fsize=22})
    timeLb1:setColor(G_attributeColor)
    timeLb2:setColor(G_attributeColor)

    local infokey = "ac_activeShop_info"
    local acName = getlocal("ac_activeShop_title")
    if vo and vo.appear and vo.appear >= 21 then --两个活动组同时存在且活动重复 特殊处理
        acName = getlocal("ac_activeShop_title_appear_v"..vo.appear)
        -- infokey = "ac_activeShop_appear_v"..vo.appear.."_info"
    end
    
    -- 可以获得的代币
    local coinInfo = FormatItem(acCfg.shopProp, nil, true)
    local ptb = {{coinInfo[1].name, coinInfo[2].name}, {acName}}

    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 35, G_SH-190), 3, infokey, {touchNum=9, paramTb=ptb})

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self:tabClick(self.selectedTabIndex)
end

function acActiveShopDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        self:tabClickColor(idx)
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.activeShop then
    --         acActiveShopVoApi:updata(sData.data.activeShop) 
            callBack()
    --     end
    -- end
    -- socketHelper:activeShop_getRank(realSwitchSubTab)
end

function acActiveShopDialog:hideTabAll()
    for i=1,self.tabNum do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acActiveShopDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acActiveShopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acActiveShopTab1:new()
        elseif(tabType==2)then
            tab=acActiveShopTab2:new()
        elseif(tabType==3)then
            tab=acActiveShopTab3:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,self.tabNum do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    --self["acTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end

    -- 刷新代币展示
    self:refreshShowCoin()
end

function acActiveShopDialog:refreshShowCoin()
    if self.coinNode and G_isNull(self.coinNode) == false then
        self.coinNode:removeFromParentAndCleanup(true)
        self.coinNode = nil
    end
    local nodeW,nodeH = G_getW(self.banner), G_getH(self.banner)
    local coinNode = CCNode:create()
    coinNode:setAnchorPoint(ccp(0,0))
    coinNode:setPosition(ccp(0,0))
    coinNode:setContentSize(CCSizeMake(nodeW,nodeH))
    self.banner:addChild(coinNode, 2)

    local vo = acActiveShopVoApi:getAcVo()
    local acCfg = acActiveShopVoApi:getCfg()

    local coins = FormatItem(acCfg.shopProp,nil,true) 
    local showCoins = {coins[1], coins[2]}
    if self.selectedTabIndex == 2 and coins[3] and coins[4] then -- 第三个页签的代币有点特殊（可能是活动道具）
        showCoins = {coins[3], coins[4]}
    end

    local coin1Num, coin2Num = 0, 0
    if showCoins[1].type == "p" then
        coin1Num = bagVoApi:getItemNumId(showCoins[1].id)
    elseif showCoins[1].type == "xyc" and acXycVoApi then
        coin1Num = acXycVoApi:getPropNum(showCoins[1].key)
    end

    if showCoins[2].type == "p" then
        coin2Num = bagVoApi:getItemNumId(showCoins[2].id)
    elseif showCoins[2].type == "xyc" and acXycVoApi then
        coin2Num = acXycVoApi:getPropNum(showCoins[2].key)
    end

    local function getWay()
        -- local sd=acBundleSmallDialog:new()
        -- sd:init(self.layerNum+2,acCfg.getActive)
        acActiveShopVoApi:showPropGetWaysSD(self.layerNum + 1, getlocal("tactical_getWay"), "activeShop", self.selectedTabIndex == 2 and acCfg.getActive2 or acCfg.getActive)
    end

    local numbg1 = G_addSp(coinNode, ccp(G_getW(coinNode)-130,9), "cnd21_shop_numbg.png", {anchorCcp=ccp(0,0),layerNum=self.layerNum,callFun=getWay, touchNum=7})
    local numbg2 = G_addSp(coinNode, ccp(G_getW(coinNode)-130,44), "cnd21_shop_numbg.png", {anchorCcp=ccp(0,0),layerNum=self.layerNum,callFun=getWay, touchNum=7})
    numbg1:setScaleX(0.8)
    numbg2:setScaleX(0.8)
    local numberStr1, numberStr2 = coin1Num, coin2Num
    if coin1Num > 999999 then
        numberStr1 = FormatNumber(coin1Num)
    end
    if coin2Num > 999999 then
        numberStr2 = FormatNumber(coin2Num)
    end
    self.coin1NumLb = G_addLb(coinNode, ccp(G_getW(coinNode)-110,10), numberStr1, 20, {anchorCcp=ccp(0,0),childNum=9})
    self.coin2NumLb = G_addLb(coinNode, ccp(G_getW(coinNode)-110,45), numberStr2, 20, {anchorCcp=ccp(0,0),childNum=9})

    if self.selectedTabIndex == 0 or self.selectedTabIndex == 1 then
        G_addItem(self.coin1NumLb, self.layerNum, ccp(-5,10), 30, coins[1], {anchorCcp=ccp(1,0.5),childNum=9,isNoBg=true, touchNum=8})
        G_addItem(self.coin2NumLb, self.layerNum, ccp(-5,10), 30, coins[2], {anchorCcp=ccp(1,0.5),childNum=9,isNoBg=true, touchNum=8})
    else
        G_addItem(self.coin1NumLb, self.layerNum, ccp(-5,10), 30, coins[3], {anchorCcp=ccp(1,0.5),childNum=9,isNoBg=true, touchNum=8})
        G_addItem(self.coin2NumLb, self.layerNum, ccp(-5,10), 30, coins[4], {anchorCcp=ccp(1,0.5),childNum=9,isNoBg=true, touchNum=8})
    end

    G_addBtn(coinNode, self.layerNum, ccp(G_getW(coinNode)-110 + 70,10), "", "cnd21_shop_plus.png", "cnd21_shop_plus.png", getWay, {anchorCcp=ccp(0,0), touchNum=8})
    G_addBtn(coinNode, self.layerNum, ccp(G_getW(coinNode)-110 + 70,45), "", "cnd21_shop_plus.png", "cnd21_shop_plus.png", getWay, {anchorCcp=ccp(0,0), touchNum=8})
    
    self.coinNode = coinNode
end

function acActiveShopDialog:tick()
    if acActiveShopVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,self.tabNum do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acActiveShopDialog:update()
    self:refreshShowCoin()
    for i = 1, self.tabNum, 1 do
        if self["acTab"..i] and self["acTab"..i].updateUI then
            self["acTab"..i]:updateUI()
        end
    end
end

function acActiveShopDialog:refreshIconTipVisible()
end

function acActiveShopDialog:dispose()
    for i = 1, self.tabNum, 1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil

    G_rp("public/acCND21/acCND21")
    G_rp("public/acCND21_2/acCND21_2")
    G_rp("public/acCND21/acCND21_3")
    G_rp("public/acFhjtb/acFhjtbImages")
    
end

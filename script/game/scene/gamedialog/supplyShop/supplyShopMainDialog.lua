-- 火线补给 主面板
supplyShopMainDialog=commonDialog:new()

function supplyShopMainDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil

    nc.selectedTabIndex = tabIdx or 0

    spriteController:addPlist("public/supplyShop/supplyShopImages.plist")
    spriteController:addTexture("public/supplyShop/supplyShopImages.pvr.ccz")
    spriteController:addPlist("public/vipShop2Images.plist")
    spriteController:addTexture("public/vipShop2Images.pvr.ccz")
    spriteController:addPlist("public/aczglb.plist")
    spriteController:addTexture("public/aczglb.png")
    G_ap("public/acXsdh/acXsdh")

    return nc
end

function supplyShopMainDialog:initTableView()
    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end
end

function supplyShopMainDialog:resetTab()
    local index=0
    local tabHeight=0
    self.tabNum = SizeOfTable(self.allTabs)
    local posXTb = G_getIconSequencePosx(2,(G_VisibleSizeWidth - 30)/self.tabNum,G_VisibleSizeWidth/2,self.tabNum)
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-83
        tabBtnItem:setPosition(posXTb[k],tabY)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1

        local lb = tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        if lb then
            lb:setFontSize(G_getLS(20,16))
        end
    end

    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end


    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
end

function supplyShopMainDialog:getSupplyShopTabIdx()
    if supplyShopVoApi:checkShowSupplyTab() then
        return 0
    else
        return nil
    end
end

function supplyShopMainDialog:getLotterTabIdx()
    if supplyShopVoApi:checkShowSupplyTab() then
        return 1
    else
        return 0
    end
end

function supplyShopMainDialog:getVipShopTabIdx()
    return self:getLotterTabIdx() + 1
end

function supplyShopMainDialog:getPirateMerchantTabIdx()
    return self:getVipShopTabIdx() + 1
end

function supplyShopMainDialog:tabClick(idx)

    if idx == self:getLotterTabIdx() then
        if littleHelperGuide and littleHelperGuide:isNewGuiding() then
            littleHelperGuide:toNextStep()
        end
    end

    if idx ==  self:getVipShopTabIdx() and base.vipshop2 ~= 1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("building_not_open"),30)
        self:tabClickColor(self.oldSelectedTabIndex)
        do return end
    end

    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx+1)
    self:tabClickColor(idx)
end

function supplyShopMainDialog:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    -- for i = 1, self.tabNum, 1 do
        local i = type
        if self["tab"..i] == nil then
            local tab
            if i-1 == self:getSupplyShopTabIdx() then -- 火线补给
                require "luascript/script/game/scene/gamedialog/supplyShop/supplyShopMainDialogTab3"
                tab = supplyShopMainDialogTab3:new()
            elseif i-1 == self:getLotterTabIdx() then -- 幸运探宝
                require "luascript/script/game/scene/gamedialog/dailyDialogNewForHarmony"
                tab = dailyDialogNewForHarmony:new()
            elseif i-1 == self:getVipShopTabIdx() then -- vip特权商店
                require "luascript/script/game/scene/gamedialog/supplyShop/supplyShopMainDialogTab2"
                tab = supplyShopMainDialogTab2:new()
            elseif i-1 == self:getPirateMerchantTabIdx() then
                require "luascript/script/game/scene/gamedialog/supplyShop/supplyShopTabPirateMerchant"
                tab = supplyShopTabPirateMerchant:new()
            end

            self["tab"..i] = tab:new()
            self["layerTab"..i] = tab:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..i])

        end
    -- end

    self:switchTab(type)
end

function supplyShopMainDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,self.tabNum do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function supplyShopMainDialog:tick()
    -- 页签上的红点
    local flag1 = supplyShopVoApi:checkHasReward(1)
    self:setNewIconTipVisibleByIdx(flag1, 1)
    local flag2 = supplyShopVoApi:checkHasReward(2)
    self:setNewIconTipVisibleByIdx(flag2, 2)

    for i=1,self.tabNum do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function supplyShopMainDialog:dispose()
    spriteController:removePlist("public/supplyShop/supplyShopImages.plist")
    spriteController:removeTexture("public/supplyShop/supplyShopImages.pvr.ccz")
    spriteController:removePlist("public/vipShop2Images.plist")
    spriteController:removeTexture("public/vipShop2Images.pvr.ccz")
    spriteController:removePlist("public/aczglb.plist")
    spriteController:removeTexture("public/aczglb.png")
    G_rp("public/acXsdh/acXsdh")
    
    for i=1,self.tabNum do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end
    self.tab1=nil
    self.tab2=nil
    self.tab3=nil
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    self.tabNum=nil
end

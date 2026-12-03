
-- 极品融合器主面板
bestMixerNewDialog=commonDialog:new()

function bestMixerNewDialog:new(tabIdx)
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

    require "luascript/script/game/scene/gamedialog/bestMixerNew/bestMixerNewDialogTab"

    -- spriteController:addPlist("public/mergedShopImages.plist")
    -- spriteController:addTexture("public/mergedShopImages.pvr.ccz")

    -- spriteController:addPlist("public/bestMixer/bestMixerImage.plist")
    -- spriteController:addTexture("public/bestMixer/bestMixerImage.pvr.ccz")
    return nc
end

function bestMixerNewDialog:resetTab()
    local index=0
    local tabHeight=0
    local tabNum = SizeOfTable(self.allTabs)
    local posXTb = G_getIconSequencePosx(2,(G_VisibleSizeWidth-30)/tabNum,G_VisibleSizeWidth/2,tabNum)
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        tabBtnItem:setPosition(posXTb[k],G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-75)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setVisible(false)

    base:addNeedRefresh(self)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)
end

function bestMixerNewDialog:tabClick(idx)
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

function bestMixerNewDialog:getDataByType(tabType)
    if(tabType==nil)then
        tabType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if self["tab"..tabType]==nil then
        self["tab"..tabType]=bestMixerNewDialogTab:new()
        self["layerTab"..tabType]=self["tab"..tabType]:init(self.layerNum,self,{tabType=tabType})
        self.bgLayer:addChild(self["layerTab"..tabType])
        if(self.selectedTabIndex==(tabType-1))then
            self:switchTab(tabType)
        end
    else
        self:switchTab(tabType)
    end
end

function bestMixerNewDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,3 do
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

function bestMixerNewDialog:tick()
    for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function bestMixerNewDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function bestMixerNewDialog:dispose()
    base:removeFromNeedRefresh(self)
	for i=1,3 do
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

    -- spriteController:removePlist("public/mergedShopImages.plist")
    -- spriteController:removeTexture("public/mergedShopImages.pvr.ccz")

    -- spriteController:removePlist("public/bestMixer/bestMixerImage.plist")
    -- spriteController:removeTexture("public/bestMixer/bestMixerImage.pvr.ccz")

    G_displayAllCommonDialog()
end
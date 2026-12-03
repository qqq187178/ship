-- 精英战舰 舰队星级功能界面
eliteShipStarDialog=commonDialog:new()

function eliteShipStarDialog:new(tabIdx,showFleetGroup)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.tab4=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    nc.layerTab4=nil

    nc.selectedTabIndex = tabIdx or 0
    nc.showFleetGroup =  showFleetGroup

    require "luascript/script/game/scene/gamedialog/eliteShip/eliteShipStarDialogTab"

    spriteController:addPlist("public/mergedShopImages.plist")
    spriteController:addTexture("public/mergedShopImages.pvr.ccz")
    return nc
end

function eliteShipStarDialog:resetTab()

    if self.specialTabBtn then
        self.specialTabBtn:removeFromParentAndCleanup(true)
        self.specialTabBtn = nil
    end

    self:initTopPropNum()

    local function clickTab(tag)
        self.oldSelectedTabIndex=self.selectedTabIndex
        self:tabClickColor(tag)
        return self:tabClick(tag)
    end
    local tabStr = {getlocal("tanke"),getlocal("jianjiche"),getlocal("zixinghuopao"),getlocal("huojianche")}
    local posXTb = G_getIconSequencePosx(2,520/4,G_VisibleSizeWidth/2,4)
    local tabMenu = CCMenu:create()
    self.allTabs = {}
    for k,v in pairs(tabStr) do
        local tabItem = GetButtonItem9("eliteShip_tabBtn1.png","eliteShip_tabBtn2.png","eliteShip_tabIcon"..k..".png",clickTab)
        tabItem:setAnchorPoint(ccp(0.5,1))
        tabItem:setPosition(posXTb[k],self.topBgSp:getPositionY()-self.topBgSp:getContentSize().height-5)
        tabMenu:addChild(tabItem)
        tabItem:setTag(k-1)

        local tabNameLb = GetTTFLabelWrap(tabStr[k],G_getLS(22,16),CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        tabNameLb:setAnchorPoint(ccp(0.5,0.5))
        tabNameLb:setPosition(tabItem:getContentSize().width/2,20)
        tabNameLb:setTag(31)
        tabItem:addChild(tabNameLb)

        table.insert(self.allTabs,tabItem)
    end
    tabMenu:setPosition(0,0)
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(tabMenu)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("eliteShip_starInfo1"),getlocal("eliteShip_starInfo2",{eliteShipVoApi:getFleetStarMax()}),getlocal("eliteShip_starInfo3"),getlocal("eliteShip_starInfo4"),getlocal("eliteShip_starInfo5"),getlocal("eliteShip_starInfo6",{eliteShipCfg.skillNeedStar,eliteShipVoApi:getFleetStarMax()})}
        table.insert(strTb," ")
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("eliteShip_info1.png","eliteShip_info2.png","eliteShip_info2.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1,0.5))
    infoItem:setPosition(G_VisibleSizeWidth-20,G_VisibleSizeHeight-250)

    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(0,0)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(infoMenu)

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,self.topBgSp:getPositionY()-self.topBgSp:getContentSize().height-130)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.topBgSp:getPositionY()-self.topBgSp:getContentSize().height-130-25))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,self.panelLineBg:getPositionY())
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,25)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)
end

function eliteShipStarDialog:initTopPropNum()

    if self.topBgSp then
        self.topBgSp:removeFromParentAndCleanup(true)
        self.topBgSp = nil
    end

    self.topBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("mergedShop_topBg.png",CCRect(45, 30, 10, 10), function()end)
    self.topBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-30, 90))
    self.topBgSp:setAnchorPoint(ccp(0.5,1))
    self.topBgSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    self.bgLayer:addChild(self.topBgSp, 1)

    local propList = eliteShipVoApi:getStarPropList()
    local propNum = #propList
    local propWidth = (self.topBgSp:getContentSize().width-30)/propNum
    local posXTb = G_getIconSequencePosx(1,propWidth,15,propNum)
    self.propNumTb = {}
    for k,v in pairs(propList) do
        local iconSp = G_getItemIcon(v,40,true,self.layerNum+1)
        iconSp:setAnchorPoint(ccp(0,0.5))
        iconSp:setPosition(posXTb[k],self.topBgSp:getContentSize().height/2)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
        self.topBgSp:addChild(iconSp)

        local propNumLb = GetTTFLabelWrap("x"..FormatNumber(v.num),G_getLS(22,16),CCSizeMake(propWidth-iconSp:getContentSize().width*iconSp:getScale(),0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        propNumLb:setAnchorPoint(ccp(0,0.5))
        propNumLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale(),iconSp:getPositionY())
        self.topBgSp:addChild(propNumLb)
    end
end

function eliteShipStarDialog:tabClick(idx)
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

function eliteShipStarDialog:getDataByType(tabType)
    if(tabType==nil)then
        tabType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if self["tab"..tabType]==nil then
        -- 只有第一次显示的时候，传showFleetGroup，之后清空(为了实现跳转之后，标题闪烁动画)
        self["tab"..tabType] = eliteShipStarDialogTab:new(self.showFleetGroup)
        self.showFleetGroup = nil
        self["layerTab"..tabType] = self["tab"..tabType]:init(self.layerNum,self,math.pow(2,tabType-1))
        self.bgLayer:addChild(self["layerTab"..tabType])
    end
    self:switchTab(self.selectedTabIndex+1)
end

function eliteShipStarDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,4 do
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

function eliteShipStarDialog:tick()
    for i=1,4 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function eliteShipStarDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function eliteShipStarDialog:dispose()

    G_displayAllCommonDialog()

	for i=1,4 do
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

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    spriteController:removePlist("public/mergedShopImages.plist")
    spriteController:removeTexture("public/mergedShopImages.pvr.ccz")
end

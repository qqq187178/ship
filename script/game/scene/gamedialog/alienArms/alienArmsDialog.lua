
-- 异星战略 主面板
alienArmsDialog=commonDialog:new()

function alienArmsDialog:new(tabIdx)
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

    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")

    return nc
end

function alienArmsDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index==0 then
            tabBtnItem:setPosition(119,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        elseif index==1 then
            tabBtnItem:setPosition(320,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-165-130-150))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local function armsResHandler()
        PlayEffect(audioCfg.mouseClick)
        alienArmsVoApi:showResDialog(self.layerNum+1)
    end
    local armsResItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",armsResHandler,nil,getlocal("alienArms_armsRes"),27)
    armsResItem:setAnchorPoint(ccp(0.5,0.5))
    armsResItem:setScale(0.85)
    armsResItem:setPosition(G_VisibleSizeWidth/2,65)

    self.redPoint = G_addSp(self.bgLayer,ccp(G_VisibleSizeWidth/2+113,90),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),childNum=10})
    self.redPoint:setVisible(alienArmsVoApi:getLotteryCost(1,1) == 0 or alienArmsVoApi:getLotteryCost(2,1) == 0 or alienArmsVoApi:getLotteryCost(1,2) == 0 or alienArmsVoApi:getLotteryCost(2,2) == 0)

    self.refreshRP = function()
        self.redPoint:setVisible(alienArmsVoApi:getLotteryCost(1,1) == 0 or alienArmsVoApi:getLotteryCost(2,1) == 0 or alienArmsVoApi:getLotteryCost(1,2) == 0 or alienArmsVoApi:getLotteryCost(2,2) == 0)
    end
    eventDispatcher:addEventListener("alienArms.bag.refresh",self.refreshRP)

    local btnMenu=CCMenu:createWithItem(armsResItem)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(btnMenu,1)

    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    topForbidSp:setVisible(false)
    self.bgLayer:addChild(topForbidSp)

    local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(G_VisibleSizeWidth/2,150)
    bottomForbidSp:setVisible(false)
    self.bgLayer:addChild(bottomForbidSp)
end

function alienArmsDialog:tabClick(idx)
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

function alienArmsDialog:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/alienArms/alienArmsDialogTab1"
            self.tab1=alienArmsDialogTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1)
            if(self.selectedTabIndex==0)then
                self:switchTab(1)
            end
        else
            self:switchTab(1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            require "luascript/script/game/scene/gamedialog/alienArms/alienArmsDialogTab2"
            self.tab2=alienArmsDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    elseif(type==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/alienArms/alienArmsDialogTab3"
            self.tab3=alienArmsDialogTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3)
            if(self.selectedTabIndex==2)then
                self:switchTab(3)
            end
        else
            self:switchTab(3)
        end
    end
end

function alienArmsDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
            if self["tab"..i] and self["tab"..i].initTableView then
                self["tab"..i]:initTableView()
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function alienArmsDialog:createAddSp(parentSp)
    if parentSp:getChildByTag(1012)==nil then
        -- 加号
        local addSp=CCSprite:createWithSpriteFrameName("alien_stone_slot_add.png")
        if addSp == nil then
            addSp = CCSprite:createWithSpriteFrameName("BlackBg.png")
        end
        addSp:setPosition(parentSp:getContentSize().width/2,parentSp:getContentSize().height/2)
        addSp:setTag(1012)
        parentSp:addChild(addSp)
        -- 忽隐忽现
        local fade1=CCFadeTo:create(0.8,55)
        local fade2=CCFadeTo:create(0.8,255)
        local seq=CCSequence:createWithTwoActions(fade1,fade2)
        local repeatEver=CCRepeatForever:create(seq)
        addSp:runAction(repeatEver)
    end
end

function alienArmsDialog:tick()
    for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function alienArmsDialog:dispose()
    eventDispatcher:removeEventListener("alienArms.bag.refresh",self.refreshRP)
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

    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end

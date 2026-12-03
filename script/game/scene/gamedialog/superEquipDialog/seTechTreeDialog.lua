
-- 超级装备 科技树
seTechTreeDialog=commonDialog:new()

function seTechTreeDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil

    nc.layerTab1=nil
    nc.layerTab2=nil

    nc.selectedTabIndex = tabIdx or 0

    return nc
end

function seTechTreeDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index==0 then
            tabBtnItem:setPosition(170,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        elseif index==1 then
            tabBtnItem:setPosition(470,self.bgSize.height-tabBtnItem:getContentSize().height/2-87)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-165-155))

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    -- local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    -- topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- topForbidSp:setAnchorPoint(ccp(0.5, 0))
    -- topForbidSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    -- topForbidSp:setVisible(false)
    -- self.bgLayer:addChild(topForbidSp)

    -- local  bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    -- bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    -- bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    -- bottomForbidSp:setPosition(G_VisibleSizeWidth/2,150)
    -- bottomForbidSp:setVisible(false)
    -- self.bgLayer:addChild(bottomForbidSp)

    local function refreshListener(event,data)
        if self.bgLayer~=nil then
            if self.tab1 and self.tab1.initContent then
                self.tab1:initContent()
            end
            if self.tab2 and self.tab2.initTableView then
                self.tab2:initTableView()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("redEquip.tech.refresh",refreshListener)
end

function seTechTreeDialog:tabClick(idx)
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

function seTechTreeDialog:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/superEquipDialog/seTechTreeDialogTab1"
            self.tab1=seTechTreeDialogTab1:new()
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
            require "luascript/script/game/scene/gamedialog/superEquipDialog/seTechTreeDialogTab2"
            self.tab2=seTechTreeDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
    end
end

function seTechTreeDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
            if self["tab"..i] and self["tab"..i].initTableView then
                self["tab"..i]:initTableView()
            end
            if tabType==2 then
                self.panelLineBg:setVisible(true)
            else
                self.panelLineBg:setVisible(false)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function seTechTreeDialog:tick()
    for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function seTechTreeDialog:dispose()
    eventDispatcher:removeEventListener("redEquip.tech.refresh",self.refreshListener)

	for i=1,2 do
		if (self["tab"..i]~=nil and self["tab"..i].dispose) then
			self["tab"..i]:dispose()
		end
	end
    self.tab1=nil
	self.tab2=nil
    self.layerTab1=nil
	self.layerTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil
end

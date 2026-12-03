
-- 超时空补给舰主面板
tenderMainDialog=commonDialog:new()

function tenderMainDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil

    nc.layerTab1=nil
    nc.layerTab2=nil

    self.selectedTabIndex = tabIdx or 0

    spriteController:addPlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:addTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

    spriteController:addPlist("public/mergedShopImages.plist")
    spriteController:addTexture("public/mergedShopImages.pvr.ccz")

    spriteController:addPlist("public/nbSkill.plist")
    spriteController:addTexture("public/nbSkill.pvr.ccz")

    return nc
end

function tenderMainDialog:resetTab()
    local index=0
    local tabHeight=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-92)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-92)
        end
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
end

function tenderMainDialog:tabClick(idx)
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

    if idx==1 then
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
            if otherGuideMgr.curStep==82 then
                otherGuideMgr:toNextStep(83)
            end
        end
    end
end

function tenderMainDialog:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/tender/tenderMainDialogTab1"
            self.tab1=tenderMainDialogTab1:new()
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
            require "luascript/script/game/scene/gamedialog/tender/tenderMainDialogTab2"
            self.tab2=tenderMainDialogTab2:new()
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

function tenderMainDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,2 do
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

function tenderMainDialog:tick()
    for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].tick and self.selectedTabIndex+1==i then
            self["tab"..i]:tick()
        end
    end
end

function tenderMainDialog:dispose()
    base:removeFromNeedRefresh(self)
	for i=1,2 do
		if (self["tab"..i]~=nil and self["tab"..i].dispose) then
			self["tab"..i]:dispose()
		end
	end
    self.tab1=nil
	self.tab2=nil

    self.layerTab1=nil
	self.layerTab2=nil

    self = nil

    spriteController:removePlist("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    spriteController:removeTexture("boatImage/pressedPkg/accessoryNew/accessoryImage5.pvr.ccz")

    spriteController:removePlist("public/mergedShopImages.plist")
    spriteController:removeTexture("public/mergedShopImages.pvr.ccz")

    spriteController:removePlist("public/nbSkill.plist")
    spriteController:removeTexture("public/nbSkill.pvr.ccz")

    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep)then
        if otherGuideMgr.curStep==84 then
            otherGuideMgr:toNextStep(85)
        end
    end
end
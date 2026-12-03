
-- 战争指挥部 主面板
warDirectorDialog=commonDialog:new()

function warDirectorDialog:new(tabIdx)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil

    G_ap("public/allianceDomain/allianceDomainImage2")
    G_ap("public/warDirector/warDirectorImage")

    nc.selectedTabIndex = tabIdx or 0

    return nc
end

function warDirectorDialog:resetTab()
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
    local flag = warDirectorVoApi:checkHasSkillNeedRepair()
    if flag == true then
        self:setIconTipVisibleByIdx(flag,2)
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-165-130-150))
    self.panelLineBg:setVisible(false)

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    -- local function armsResHandler()
    --     PlayEffect(audioCfg.mouseClick)
    --     alienArmsVoApi:showResDialog(self.layerNum+1)
    -- end
    -- local armsResItem=GetButtonItem("BigBtnBlue.png","BigBtnBlue_Down.png","BigBtnBlue_Down.png",armsResHandler,nil,getlocal("alienArms_armsRes"),27)
    -- armsResItem:setAnchorPoint(ccp(0.5,0.5))
    -- armsResItem:setScale(0.85)
    -- armsResItem:setPosition(G_VisibleSizeWidth/2,65)

    -- local btnMenu=CCMenu:createWithItem(armsResItem)
    -- btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    -- btnMenu:setPosition(ccp(0,0))
    -- self.bgLayer:addChild(btnMenu,1)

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

    base:addNeedRefresh(self)
end

function warDirectorDialog:tabClick(idx)
    if warDirectorVoApi:checkSystemUnlock()==false then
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

function warDirectorDialog:getDataByType(type)
    if(type==nil)then
        type=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    if(type==1) then
        if self.tab1==nil then
            require "luascript/script/game/scene/gamedialog/warDirector/warDirectorDialogTab1"
            self.tab1=warDirectorDialogTab1:new()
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
            require "luascript/script/game/scene/gamedialog/warDirector/warDirectorDialogTab2"
            self.tab2=warDirectorDialogTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2)
            if(self.selectedTabIndex==1)then
                self:switchTab(2)
            end
        else
            self:switchTab(2)
        end
        self:setIconTipVisibleByIdx(false,2)
    elseif(type==3)then
        if(self.tab3==nil)then
            require "luascript/script/game/scene/gamedialog/warDirector/warDirectorDialogTab3"
            self.tab3=warDirectorDialogTab3:new()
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

function warDirectorDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    for i=1,3 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end
            if tabType==3 then
                if self["tab"..i] and self["tab"..i].refreshTv then
                    self["tab"..i]:refreshTv()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function warDirectorDialog:tick()
    for i=1,3 do
        if self["tab"..i]~=nil and self["tab"..i].tick and (self.selectedTabIndex+1)==i then
            self["tab"..i]:tick()
        end
    end
end

function warDirectorDialog:showCompleted()
    G_hideAllCommonDialog(self)
end


function warDirectorDialog:dispose()
    G_displayAllCommonDialog()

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

    G_rp("public/allianceDomain/allianceDomainImage2")
    G_rp("public/warDirector/warDirectorImage")

    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end

oceanExpeditionShopDialog=commonDialog:new()

function oceanExpeditionShopDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.tab3=nil
    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil
    
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionShopDialog:resetTab()
    local index=0
    local posTb
    if(#self.allTabs==2)then
        posTb={self.allTabs[1]:getContentSize().width/2+20,self.allTabs[1]:getContentSize().width/2+24+self.allTabs[1]:getContentSize().width}
    elseif(#self.allTabs==3)then
        posTb={119,320,521}
    end
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-88)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-165)

    local scoreSp = CCSprite:createWithSpriteFrameName("oe_point_icon.png")
    scoreSp:setAnchorPoint(ccp(1,0.5))
    scoreSp:setPosition(G_VisibleSizeWidth/2-5,G_VisibleSizeHeight-195)
    scoreSp:setScale(40/scoreSp:getContentSize().height)
    self.bgLayer:addChild(scoreSp,2)

    self.scoreLb = GetTTFLabelWrap("x"..oceanExpeditionVoApi:getMyScore(),G_t11,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    self.scoreLb:setAnchorPoint(ccp(0,0.5))
    self.scoreLb:setPosition(G_VisibleSizeWidth/2+5,scoreSp:getPositionY())
    self.bgLayer:addChild(self.scoreLb,2)
end

function oceanExpeditionShopDialog:refreshScoreLb()
    if self.scoreLb and self.bgLayer and self.bgLayer:isVisible()==true then
        self.scoreLb:setString("x"..oceanExpeditionVoApi:getMyScore())
    end
end

function oceanExpeditionShopDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:resetForbidLayer()
    self:getDataByType(idx+1)
end

function oceanExpeditionShopDialog:getDataByType(type)
    if(type==nil)then
        type=1
    end
    if(type==1)then
        if(self.tab1==nil)then
            require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionShopDialogTab1"
            self.tab1=oceanExpeditionShopDialogTab1:new()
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
            require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionShopDialogTab2"
            self.tab2=oceanExpeditionShopDialogTab2:new()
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
            require "luascript/script/game/scene/gamedialog/oceanExpedition/oceanExpeditionShopDialogTab3"
            self.tab3=oceanExpeditionShopDialogTab3:new()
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

function oceanExpeditionShopDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,3 do
        if(i==type)then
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

--设置对话框里的tableView
function oceanExpeditionShopDialog:initTableView()
    
end

--用户处理特殊需求,没有可以不写此方法
function oceanExpeditionShopDialog:doUserHandler()

end

function oceanExpeditionShopDialog:tick()

end

function oceanExpeditionShopDialog:dispose()
    for i=1,3 do
        if self["tab"..i] and self["tab"..i].dispose then
            self["tab"..i]:dispose()
            self["tab"..i] = nil
        end
        if self["layerTab"..i] then
            self["layerTab"..i] = nil
        end
    end
    self.tab1 = nil
    self.tab2 = nil
    self.tab3 = nil
    self.layerTab1 = nil
    self.layerTab2 = nil
    self.layerTab3 = nil

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    
end
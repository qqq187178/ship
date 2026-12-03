dimensionalWarInforTab1={}

function dimensionalWarInforTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.subTabs={}
    self.tab1=nil
    self.layerTab1=nil
    self.tab2=nil
    self.layerTab2=nil
    return nc
end

function dimensionalWarInforTab1:init(layerNum,parent)
    require "luascript/script/game/scene/gamedialog/dimensionalWar/dimensionalWarInforSubTab11"
    require "luascript/script/game/scene/gamedialog/dimensionalWar/dimensionalWarInforSubTab12"
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initSubTab()
    return self.bgLayer
end

function dimensionalWarInforTab1:initSubTab()
    local tabStr={getlocal("dimensionalWar_rank_title1"),getlocal("dimensionalWar_rank_title2")}
    for k,v in pairs(tabStr) do
        local subTabBtn=CCMenu:create()
        local tabPicName,tabPicNameDown = G_getTabPicName(3)
        local subTabItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
        subTabItem:setAnchorPoint(ccp(0,0))
        local function tabSubClick(idx)
            return self:switchSubTab(idx,true)
        end
        subTabItem:registerScriptTapHandler(tabSubClick)
        local lb=GetTTFLabelWrap(v,20,CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2))
        subTabItem:addChild(lb)
        self.subTabs[k]=subTabItem
        subTabBtn:addChild(subTabItem)
        subTabItem:setTag(k)
        subTabBtn:setPosition(ccp((k-1)*(subTabItem:getContentSize().width+9)+30,self.bgLayer:getContentSize().height-210))
        subTabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.bgLayer:addChild(subTabBtn)
    end

    self:switchSubTab(1,false)
end

function dimensionalWarInforTab1:switchSubTab(type,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    if type==nil then
        type=1
    end
    for k,v in pairs(self.subTabs) do
        if k==type then
            v:setEnabled(false)
        else
            v:setEnabled(true)
        end
    end

    local function rankListCallback( ... )
        self:realSwitchSubTab(type)
    end
    dimensionalWarVoApi:formatRankList(type-1,rankListCallback)
end

function dimensionalWarInforTab1:realSwitchSubTab(type)
    
    if(type==1)then
        if(self.tab1==nil)then
            self.tab1=dimensionalWarInforSubTab11:new()
            self.layerTab1=self.tab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1,1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            self.tab2=dimensionalWarInforSubTab12:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2,1)
        end
    end

    for i=1,2 do
        if self["layerTab"..i] then
            if i==type then
                self["layerTab"..i]:setPositionX(0)
                self["layerTab"..i]:setVisible(true)
            else
                self["layerTab"..i]:setPositionX(999333)
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function dimensionalWarInforTab1:refresh()

end

function dimensionalWarInforTab1:tick()
    for i=1,2 do
        if self["tab"..i]~=nil and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end
end

function dimensionalWarInforTab1:dispose()
    if(self.tab1)then
        self.tab1:dispose()
    end
    if(self.tab2)then
        self.tab2:dispose()
    end
    self.subTabs={}
    self.tab1=nil
    self.layerTab1=nil
    self.tab2=nil
    self.layerTab2=nil
end

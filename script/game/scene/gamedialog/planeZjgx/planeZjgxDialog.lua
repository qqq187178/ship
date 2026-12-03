-- 战机革新技能树界面 planeZjgxDialog
planeZjgxDialog=commonDialog:new()

function planeZjgxDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        tab1=nil,
        tab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/plane/planeZjgx/planeNewSkill")
    G_ap("public/plane/planeZjgx/planeZjgxImage")


    require "luascript/script/game/scene/gamedialog/planeZjgx/planeZjgxTab1"
    require "luascript/script/game/scene/gamedialog/planeZjgx/planeZjgxTab2"
    return nc
end

function planeZjgxDialog:getTabLbColor(state) --1 未选中 2 选中
    if state == 1 then
        return G_tabTitleColorUnselected
    elseif state == 2 then
        return G_tabTitleColorSelected
    end
end

function planeZjgxDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(2))

        else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(self:getTabLbColor(1))

        end
    end
end

function planeZjgxDialog:initTab(tabTb)
    local tabBtn=CCMenu:create()
    local tabIndex=0
    local tabBtnItem;
    if tabTb~=nil and SizeOfTable(tabTb) >= 2 then
        local titleSize = 20
        for k,v in pairs(tabTb) do
            local fontSize = 30
            local picName,picNameDown = G_getTabPicName(1)
            tabBtnItem = CCMenuItemImage:create(picName, picNameDown,picNameDown)
            tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))

            local function tabClick(idx)
                self.oldSelectedTabIndex=self.selectedTabIndex
                self:tabClickColor(idx)
                return self:tabClick(idx)
            end
            tabBtnItem:registerScriptTapHandler(tabClick)

            local lb=GetTTFLabelWrap(v,G_getLS(titleSize,18),CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
            tabBtnItem:addChild(lb,1)
            lb:setTag(31)
            if k~=1 then
                lb:setColor(self:getTabLbColor(1))
            else
                lb:setColor(self:getTabLbColor(2))
            end
      
            self.allTabs[k]=tabBtnItem
            tabBtn:addChild(tabBtnItem)
            -- tabBtn:setTouchPriority(-(layerNum-1)*20-4)
            tabBtnItem:setTag(tabIndex)
            tabIndex=tabIndex+1
       end
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    tabBtn:setPosition(0,0)
    self.bgLayer:addChild(tabBtn,5)

    self:resetTab()
end

function planeZjgxDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem=v
        local sc=1.05
        tabBtnItem:setScale(sc)
        if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,G_getH(self.bgLayer)-85-tabBtnItem:getContentSize().height/2)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,G_getH(self.bgLayer)-85-tabBtnItem:getContentSize().height/2)
        end

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function planeZjgxDialog:resetForbidLayer()

end

function planeZjgxDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- local tabTb={getlocal("plane_skilltree_tab1_title"),getlocal("plane_skilltree_tab2_title")}
    local tabTb={getlocal("plane_skilltree_tab1_title")}
    self.allTabs={}
    
    local function callbackG()
        self:initTab(tabTb)
    end
    callbackG()

    -- self:tabClick(0)
    self:getDataByIdx(1)
end

function planeZjgxDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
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
    callBack()
end

function planeZjgxDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function planeZjgxDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function planeZjgxDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["tab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=planeZjgxTab1:new()
        elseif(tabType==2)then
            tab=planeZjgxTab2:new()
        end
        self["tab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                    if self["tab"..tabType].updateUI then
                        if tabType == 1 then
                            self["tab"..tabType]:updateUI(nil, true)
                        else
                            self["tab"..tabType]:updateUI()
                        end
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

function planeZjgxDialog:tick()
    if self and self.bgLayer then
        for i=1,2 do
            if self["tab"..i]~=nil and self["tab"..i].tick then
                self["tab"..i]:tick()
            end
        end
    end
end

function planeZjgxDialog:update()
end

function planeZjgxDialog:refreshIconTipVisible()
end

function planeZjgxDialog:dispose()
    G_rp("public/plane/planeZjgx/planeNewSkill")
    G_ap("public/plane/planeZjgx/planeZjgxImage")
    if self.tab1 then
        self.tab1:dispose()
    end
    if self.tab2 then
        self.tab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.tab1=nil
    self.tab2=nil

    self.allTabs = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

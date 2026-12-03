greatRouteDialog=commonDialog:new()

function greatRouteDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.tab1=nil
    nc.tab2=nil
    nc.layerTab1=nil
    nc.layerTab2=nil

    return nc
end

--设置或修改每个Tab页签
function greatRouteDialog:resetTab()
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
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height-100))
end

function greatRouteDialog:tabClick(idx)
    self.panelLineBg:setVisible(true)
    if idx==1 then -- 点击设置部队，需要判断是否报名
        
        self.panelLineBg:setVisible(false)
        if greatRouteVoApi:checkSignUp()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("oceanExpedition_setTroop_prompt_1"),28)
            self:tabClickColor(self.oldSelectedTabIndex)
            do return end
        end
    end
    PlayEffect(audioCfg.mouseClick)

    local function tabClickHandler()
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

    -- 之前是设置部队页签，需要判断是否有变化
    if self.oldSelectedTabIndex==1 and self.tab2 then
        local isChangeFleet=self.tab2:isChangeFleet()
        if greatRouteVoApi:checkSignUp()==true and isChangeFleet==true then
            local function onConfirm()
                self.tab2:saveHandler(tabClickHandler)
            end
            local function onCancle()
                self.tab2:refresh()
                tabClickHandler()
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
        else
            self.tab2:refresh()
            tabClickHandler()
        end
    else
        tabClickHandler()
    end
end

function greatRouteDialog:getDataByType(type)
    if(type==nil)then
        type=1
    end
    if(type==1)then
        if(self.tab1==nil)then
            require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteDialogTab1"
            self.tab1=greatRouteDialogTab1:new()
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
            require "luascript/script/game/scene/gamedialog/greatRoute/greatRouteDialogTab2"
            self.tab2=greatRouteDialogTab2:new()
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

function greatRouteDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,2 do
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
function greatRouteDialog:initTableView()
    
end

--用户处理特殊需求,没有可以不写此方法
function greatRouteDialog:doUserHandler()

end

function greatRouteDialog:tick()

end

function greatRouteDialog:dispose()
    for i=1,2 do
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
    self.layerTab1 = nil
    self.layerTab2 = nil

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    self = nil    
end
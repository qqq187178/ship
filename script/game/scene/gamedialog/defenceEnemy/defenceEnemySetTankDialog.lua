-- 抵抗叛军 部队总览和设置部队的界面
defenceEnemySetTankDialog=commonDialog:new()

function defenceEnemySetTankDialog:new(refreshFunc)
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,
        layerTab4=nil,

        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self

    self.refreshFunc=refreshFunc
    self.subTabs={}
    self.tab1=nil
    self.layerTab1=nil
    self.tab2=nil
    self.layerTab2=nil
    self.tab3=nil
    self.layerTab3=nil
    self.tab4=nil
    self.layerTab4=nil
    self.curTab=1

    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemySetTankTab1"
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemySetTankTab2"
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemySetTankTab3"
    require "luascript/script/game/scene/gamedialog/defenceEnemy/defenceEnemySetTankTab4"

    return nc
end

function defenceEnemySetTankDialog:initTableView()
    self:initContent()
    self:initSubTab()
end

function defenceEnemySetTankDialog:initSubTab()
    local tabStr={getlocal("world_war_sub_title21"),getlocal("world_war_sub_title22"),getlocal("world_war_sub_title23"),getlocal("world_war_sub_title24")}
    local tabPosX = G_getIconSequencePosx(2,140,G_VisibleSizeWidth/2,SizeOfTable(tabStr))
    local function tabSubClick(idx)
        return self:switchSubTab(idx,true)
    end
    local subTabBtn=CCMenu:create()
    local tabPicName,tabPicNameDown = G_getTabPicName(3)
    for k,v in pairs(tabStr) do
        
        local subTabItem=CCMenuItemImage:create(tabPicName, tabPicNameDown,tabPicNameDown)
        subTabItem:setAnchorPoint(ccp(0.5,1))
        subTabItem:setPosition(tabPosX[k],G_VisibleSizeHeight-80)
        subTabItem:registerScriptTapHandler(tabSubClick)
        subTabBtn:addChild(subTabItem)
        subTabItem:setTag(k)
        self.subTabs[k]=subTabItem

        local lb=GetTTFLabelWrap(v,G_getLS(20,16),CCSizeMake(subTabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(subTabItem:getContentSize().width/2,subTabItem:getContentSize().height/2))
        subTabItem:addChild(lb)
    end
    subTabBtn:setPosition(0,0)
    subTabBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(subTabBtn, 2)
    
    self:switchSubTab(1,false)
end

function defenceEnemySetTankDialog:switchSubTab(type,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    if type==nil then
        type=1
    end

    if self.curTab~=type and self.curTab>1 and self["tab"..self.curTab] and self["tab"..self.curTab].isChangeFleet then
        local selectIdx=self.curTab-1
        local isCanSetFleet=platWarVoApi:getIsCanSetFleet(selectIdx,self.layerNum,false)
        local isChangeFleet,costTanks=self["tab"..self.curTab]:isChangeFleet()
        if isCanSetFleet==true and isChangeFleet==true then
            local function onConfirm()
                local function saveBack()
                    self:realSwitchSubTab(type)
                end
                self["tab"..self.curTab]:saveHandler(saveBack)
            end
            local function onCancle()
                self:realSwitchSubTab(type)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_set_changed_fleet"),nil,self.layerNum+1,nil,nil,onCancle)
        else
            self:realSwitchSubTab(type)
        end
    else
        self:realSwitchSubTab(type)
    end
end

function defenceEnemySetTankDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
end


function defenceEnemySetTankDialog:realSwitchSubTab(type)
    for k,v in pairs(self.subTabs) do
        if k==type then
            v:setEnabled(false)
            self.curTab=type
        else
            v:setEnabled(true)
        end
    end

    if(type==1)then
        if(self.tab1==nil)then
            local function saveFunc()
                if self.refreshFunc then
                    self.refreshFunc()
                end
            end
            self.tab1=defenceEnemySetTankTab1:new()
            self.layerTab1=self.tab1:init(self.layerNum,self, saveFunc)
            self.bgLayer:addChild(self.layerTab1,1)
        end
    elseif(type==2)then
        if(self.tab2==nil)then
            self.tab2=defenceEnemySetTankTab2:new()
            self.layerTab2=self.tab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2,1)
        end
    elseif(type==3)then
        if(self.tab3==nil)then
            self.tab3=defenceEnemySetTankTab3:new()
            self.layerTab3=self.tab3:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab3,1)
        end
    elseif(type==4)then
        if(self.tab4==nil)then
            self.tab4=defenceEnemySetTankTab4:new()
            self.layerTab4=self.tab4:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab4,1)
        end
    end

    for i=1,4 do
        if self["layerTab"..i] then
            if i==type then
                self["layerTab"..i]:setPositionX(0)
                self["layerTab"..i]:setVisible(true)
                if i==1 then
                    for k=1,4 do
                        if self["tab"..k] and self["tab"..k].updateData then
                            self["tab"..k]:updateData()
                        end
                    end
                end
                for k=1,4 do
                    if k==1 or k==i then
                    else
                        if self["tab"..k] and self["tab"..k].setTanksRestore then
                            self["tab"..k]:setTanksRestore()
                        end
                    end
                end
                if self["tab"..i] and self["tab"..i].refresh then
                    self["tab"..i]:refresh()
                end

                local fleetType = i + G_troopType_defenceEnemy_troop1 - 2
                if G_editLayer~=nil then
                    for k,v in pairs(G_editLayer) do
                        if k==G_troopType_defenceEnemy_troop1 or k==G_troopType_defenceEnemy_troop2 or k==G_troopType_defenceEnemy_troop3 then
                            if v.clayer~=nil then
                                if fleetType==k then
                                    v.clayer:setTouchEnabled(true)
                                else
                                    v.clayer:setTouchEnabled(false)
                                end
                            end
                        end
                    end
                end
            else
                self["layerTab"..i]:setPositionX(999333)
                self["layerTab"..i]:setVisible(false)
            end
        end
    end

    -- if self.parent then
    --  self.parent.selectSubTab3=type
    --  if self.parent.resetForbidLayer then
    --      self.parent:resetForbidLayer()
    --  end
    -- end
end

function defenceEnemySetTankDialog:tick()
    
    if self and self.bgLayer then
        for i=1, 4 do
            if self["tab"..i]~=nil and self["tab"..i].tick then
                self["tab"..i]:tick()
            end
        end
    end
end

function defenceEnemySetTankDialog:update()

end

function defenceEnemySetTankDialog:close()
    self:close2()
end

function defenceEnemySetTankDialog:dispose()

    G_editLayer = {}

    self.layerNum = nil
    if(self.tab1)then
        self.tab1:dispose()
    end
    if(self.tab2)then
        self.tab2:dispose()
    end
    if(self.tab3)then
        self.tab3:dispose()
    end
    if(self.tab4)then
        self.tab4:dispose()
    end
    self.subTabs={}
    self.tab1=nil
    self.layerTab1=nil
    self.tab2=nil
    self.layerTab2=nil
    self.tab3=nil
    self.layerTab3=nil
    self.tab4=nil
    self.layerTab4=nil
    self.curTab=1
    self.refreshFunc = nil
    -- heroVoApi:clearTroops()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
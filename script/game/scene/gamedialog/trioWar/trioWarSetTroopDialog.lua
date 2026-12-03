
-- 王者之争 3v3 设置部队界面
trioWarSetTroopDialog=commonDialog:new()

function trioWarSetTroopDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1
    nc.selectedTabIndex = 0
    
    return nc
end

function trioWarSetTroopDialog:initTableView()

    if self.allTabs == nil or #self.allTabs == 0 then
        self:switchTab(1)
    end

end

function trioWarSetTroopDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:getDataByType(idx+1,true)
    self:tabClickColor(idx)
end

function trioWarSetTroopDialog:getDataByType(tType,audioFlag)
    if audioFlag == true then
        PlayEffect(audioCfg.mouseClick)
    end
    if(tType==nil)then
        tType=self.selectedTabIndex+1
        self:tabClickColor(self.selectedTabIndex)
    end
    local curTab = self.oldSelectedTabIndex + 1
    if self.tType ~= 3 and curTab~=tType and self["tab"..curTab] and self["tab"..curTab].isChangeFleet then
        local isChangeFleet=self["tab"..curTab]:isChangeFleet()
        if isChangeFleet==true then
            if self["tab"..curTab] and self["tab"..curTab].refresh then
                self["tab"..curTab]:refresh()
            end
        end
    end
    self:switchTab(tType)
end

function trioWarSetTroopDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end

    if self["tab"..tabType] == nil then
        require "luascript/script/game/scene/gamedialog/trioWar/trioWarSetTroopDialogTab"
        self["tab"..tabType] = trioWarSetTroopDialogTab:new(tabType)
        self["layerTab"..tabType] = self["tab"..tabType]:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType])
    end

    for i = 1, #self.allTabs, 1 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
            end

            if self["tab"..i] and self["tab"..i].refresh then
                self["tab"..i]:refresh()
            end

            -- if self["tab"..i] and self["tab"..i].checkIfShowForbid then
            --     self["tab"..i]:checkIfShowForbid()
            -- end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function trioWarSetTroopDialog:tick()
    for i = 1, #self.allTabs, 1 do
        if self["tab"..i] and self["tab"..i].tick then
            self["tab"..i]:tick()
        end
    end
end

function trioWarSetTroopDialog:close(hasAnim)
    self:close2(hasAnim)
end

function trioWarSetTroopDialog:dispose()

    for i = 1, #self.allTabs, 1 do
        if (self["tab"..i]~=nil and self["tab"..i].dispose) then
            self["tab"..i]:dispose()
        end
    end

    heroVoApi:clearTroops()

    self.bgLayer = nil
    self = nil

end

acSjglDialog=commonDialog:new()

function acSjglDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    nc.btnLayerNum = 6
    G_ap("public/acSjgl/acSjglImage")

    return nc
end

function acSjglDialog:initTableView()
    self.overDayEventListener = function()
        local function realSwitchSubTab()
            self:updateUI()
        end
        acSjglVoApi:get(realSwitchSubTab)
    end
    if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end

    local vo = acSjglVoApi:getAcVo()
    local cfg = acSjglVoApi:getCfg()
    
    -- local function realSwitchSubTab()
        self:switchLayer()
    -- end
    -- acSjglVoApi:get(realSwitchSubTab)
end

function acSjglDialog:tabClick(idx,isEffect)
    if(isEffect)then
        PlayEffect(audioCfg.mouseClick)
    end

    local function realSwitchSubTab()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
        self:switchLayer(idx)
    end
    realSwitchSubTab()
end

function acSjglDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler(data)
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acSjglTab1"
                td = acSjglTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acSjglTab2"
                td = acSjglTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self,data)
            self.bgLayer:addChild(self["layerTab"..tabIdx],5)
        end
        initHandler()
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                self["layerTab"..k]:setPosition(ccp(0,0))
                self["layerTab"..k]:setVisible(true)
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

end

function acSjglDialog:tick()
    
end

function acSjglDialog:updateUI()
    if self:checkCanRefresh() == true then
        for i=1,2,1 do
            if self["acTab"..i] and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acSjglDialog:dispose()
    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    end
    self.overDayEventListener = nil

    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acSjgl/acSjglImage")

end
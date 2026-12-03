-- 战地孤岛 仓库界面
warLandBagDialog=commonDialog:new()

function warLandBagDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    return nc
end

function warLandBagDialog:initTableView()
    -- local function rCallBack()
        self:switchLayer()
    -- end
    -- acHdsgVoApi:requestGet(rCallBack)
    -- base:addNeedRefresh(self)
end


function warLandBagDialog:tabClick(idx,isEffect)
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

function warLandBagDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/warLand/warLandBagDialogTab"
                td = warLandBagDialogTab:new(1)
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/warLand/warLandBagDialogTab"
                td = warLandBagDialogTab:new(2)
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIdx])
        end
        -- if tabIdx == 1 then
        --     acHdsgVoApi:requestGet(initHandler)
        -- else
            initHandler()
        -- end
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                local function rCallBack()
                    self["layerTab"..k]:setPosition(ccp(0,0))
                    self["layerTab"..k]:setVisible(true)
                end
                rCallBack()
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

    -- self:checkShowBlack()
end

function warLandBagDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function warLandBagDialog:refreshTv()
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].refreshTv then
            self["acTab"..i]:refreshTv()
        end
    end
end

function warLandBagDialog:dispose()
    -- base:removeFromNeedRefresh(self)
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
end
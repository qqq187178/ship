-- 活动 放大器共振 主界面
acFdqgzDialog=commonDialog:new()

function acFdqgzDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acFdqgz")
    return nc
end

function acFdqgzDialog:initTableView()
    self:switchLayer()
end


function acFdqgzDialog:tabClick(idx,isEffect)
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

function acFdqgzDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzDialogTab1"
                td = acFdqgzDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzDialogTab2"
                td = acFdqgzDialogTab2:new()
            elseif tabIdx == 3 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFdqgzDialogTab3"
                td = acFdqgzDialogTab3:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIdx])
        end
        initHandler()
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                local function rCallBack()
                    self["layerTab"..k]:setPosition(ccp(0,0))
                    self["layerTab"..k]:setVisible(true)
                    if targetIdx == 1 and self["acTab"..k] and self["acTab"..k].refreshTaskSchedule then
                        self["acTab"..k]:refreshTaskSchedule()
                    end
                    if targetIdx == 2 and self["acTab"..k] and self["acTab"..k].refreshShow then
                        self["acTab"..k]:refreshShow()
                    end
                end
                if targetIdx == 2 then
                    acFdqgzVoApi:requestRank(rCallBack)
                else
                    rCallBack()
                end
            else
                self["layerTab"..k]:setPosition(ccp(999333,0))
                self["layerTab"..k]:setVisible(false)
            end
        end
    end

    -- self:checkShowBlack()
end

function acFdqgzDialog:tick()
    if self:checkCanRefresh() == true then
        if acFdqgzVoApi:canRewardTab1()==true then
            self:setIconTipVisibleByIdx(true, 1)
        else
            self:setIconTipVisibleByIdx(false, 1)
        end

        if acFdqgzVoApi:canRewardTab3()==true then
            self:setIconTipVisibleByIdx(true, 3)
        else
            self:setIconTipVisibleByIdx(false, 3)
        end
    end
    for i=1,3,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acFdqgzDialog:dispose()
    for i=1,3,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
    G_rp("public/acFdqgz")
end
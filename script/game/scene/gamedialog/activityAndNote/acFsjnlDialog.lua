-- 活动 仿生聚能炉 主界面
acFsjnlDialog=commonDialog:new()

function acFsjnlDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acFsjnl/acFsjnlImage1")
    G_ap("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
    return nc
end

function acFsjnlDialog:initTableView()
    self:switchLayer()
end


function acFsjnlDialog:tabClick(idx,isEffect)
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

function acFsjnlDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlDialogTab1"
                td = acFsjnlDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlDialogTab2"
                td = acFsjnlDialogTab2:new()
            elseif tabIdx == 3 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acFsjnlDialogTab3"
                td = acFsjnlDialogTab3:new()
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
                    print("targetIdx ==== ",targetIdx)
                    -- 任务页签，需要刷新聚能炉任务进度
                    if targetIdx == 1 and self["acTab"..k] and self["acTab"..k].refreshTaskSchedule then
                        self["acTab"..k]:refreshTaskSchedule()
                    end
                    if targetIdx == 2 and self["acTab"..k] and self["acTab"..k].refreshShow then
                        self["acTab"..k]:refreshShow()
                    end
                end
                if targetIdx == 2 then
                    acFsjnlVoApi:requestRank(rCallBack)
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

function acFsjnlDialog:tick()
    if self:checkCanRefresh() == true then
        if acFsjnlVoApi:getRechargeCanRewardNum() > 0 then
            self:setIconTipVisibleByIdx(true, 1)
        else
            self:setIconTipVisibleByIdx(false, 1)
        end
        if acFsjnlVoApi:checkTaskCanReward() == true then
            self:setIconTipVisibleByIdx(true, 2)
        else
            self:setIconTipVisibleByIdx(false, 2)
        end
    end
    for i=1,3,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acFsjnlDialog:dispose()
    for i=1,3,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acFsjnl/acFsjnlImage1")
    G_rp("public/acSuperEquipLimit_6/acSuperEquipLimit_6")
end
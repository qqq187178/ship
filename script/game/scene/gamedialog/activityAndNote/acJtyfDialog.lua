-- 活动 军团研发 主界面
acJtyfDialog=commonDialog:new()

function acJtyfDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acJtyf/acJtyfImage")
    return nc
end

function acJtyfDialog:initTableView()
    local function rCallBack()
        self:switchLayer()
    end
    acJtyfVoApi:requestRankList(rCallBack)
    base:addNeedRefresh(self)
end


function acJtyfDialog:tabClick(idx,isEffect)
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

function acJtyfDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    local isInitFlag = false
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfDialogTab1"
                td = acJtyfDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acJtyfDialogTab2"
                td = acJtyfDialogTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIdx])

            isInitFlag = true
        end
        initHandler()
    end

    for k,v in pairs(self.allTabs) do
        if self["layerTab"..k] then
            if (k - 1) == targetIdx then
                local function rCallBack()
                    self["layerTab"..k]:setPosition(ccp(0,0))
                    self["layerTab"..k]:setVisible(true)

                    if targetIdx == 1 and self["acTab"..k] and self["acTab"..k].initBtn then
                        self["acTab"..k]:initBtn()
                    end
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

function acJtyfDialog:refreshTab1Btn()
    if self.acTab1 and self.acTab1.initBtn then
        self.acTab1:initBtn()
    end
end

function acJtyfDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
    if self.allTabs and self.allTabs[2] and G_isNull(self.allTabs[2]) == false then
        if acJtyfVoApi:checkRankCanReward() == true or acJtyfVoApi:checkTaskReward() == true then
            G_addRedPointSp(self.allTabs[2], ccp(G_getW(self.allTabs[2]), G_getH(self.allTabs[2])-10))
        else
            G_removeRedPointSp(self.allTabs[2])
        end
    end
end

function acJtyfDialog:fastTick(dt)
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].fastTick then
            self["acTab"..i]:fastTick(dt)
        end
    end
end

function acJtyfDialog:dispose()
    base:removeFromNeedRefresh(self)
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acJtyf/acJtyfImage")
end
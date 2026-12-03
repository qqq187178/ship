-- 活动 火炮行军 主界面
acHpxjDialog=commonDialog:new()

function acHpxjDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acHpxj/acHpxjImage1")
    return nc
end

function acHpxjDialog:initTableView()
    -- local function rCallBack()
        self:switchLayer()
    -- end
    -- acHdsgVoApi:requestGet(rCallBack)
    base:addNeedRefresh(self)
end


function acHpxjDialog:tabClick(idx,isEffect)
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

function acHpxjDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    local isInitFlag = false
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHpxjDialogTab1"
                td = acHpxjDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHpxjDialogTab2"
                td = acHpxjDialogTab2:new()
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

function acHpxjDialog:refreshTab1Btn()
    if self.acTab1 and self.acTab1.initBtn then
        self.acTab1:initBtn()
    end
end

function acHpxjDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acHpxjDialog:fastTick(dt)
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].fastTick then
            self["acTab"..i]:fastTick(dt)
        end
    end
end

function acHpxjDialog:dispose()
    base:removeFromNeedRefresh(self)
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acHpxj/acHpxjImage1")
end
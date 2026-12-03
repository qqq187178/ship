-- 活动 海钓时光 主界面
acHdsgDialog=commonDialog:new()

function acHdsgDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew

    G_ap("public/acHdsg/acHdsgImage1")

    local acVo = acHdsgVoApi:getAcVo()
    if acVo and acVo.version > 1 then
        G_ap("public/acHdsg/acHdsgImage_v"..acVo.version)
    end
    return nc
end

function acHdsgDialog:initTableView()
    -- local function rCallBack()
        self:switchLayer()
    -- end
    -- acHdsgVoApi:requestGet(rCallBack)
    base:addNeedRefresh(self)
end


function acHdsgDialog:tabClick(idx,isEffect)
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

function acHdsgDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    local isInitFlag = false
    if self["acTab"..tabIdx] == nil then
        local function initHandler()
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgDialogTab1"
                td = acHdsgDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHdsgDialogTab2"
                td = acHdsgDialogTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self)
            self.bgLayer:addChild(self["layerTab"..tabIdx])

            isInitFlag = true
        end
        if tabIdx == 1 then
            acHdsgVoApi:requestGet(initHandler)
        else
            initHandler()
        end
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

function acHdsgDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acHdsgDialog:dispose()
    local acVo = acHdsgVoApi:getAcVo()
    if acVo and acVo.version > 1 then
        G_ap("public/acHdsg/acHdsgImage_v"..acVo.version)
    end
    base:removeFromNeedRefresh(self)
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end

    G_rp("public/acHdsg/acHdsgImage1")
end
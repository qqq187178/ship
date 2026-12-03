acZlbsDialog=commonDialog:new()

function acZlbsDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    G_ap("public/acZlbs/acZlbs")
    G_ap("public/acLzjs/acLzjsImages")
    return nc
end

function acZlbsDialog:initTableView()
    self.overDayEventListener = function ( ... )
        local vo = acZlbsVoApi:getAcVo()
        vo:overDayFunc()
        self:refresh()
    end
    eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    local vo = acZlbsVoApi:getAcVo()
    local cfg = acZlbsVoApi:getCfg()
    vo:overDayFunc()

    self:switchLayer()
end

function acZlbsDialog:tabClick(idx,isEffect)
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

function acZlbsDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler(data)
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acZlbsDialogTab1"
                td = acZlbsDialogTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acZlbsDialogTab2"
                td = acZlbsDialogTab2:new()
            end
            self["acTab"..tabIdx] = td
            self["layerTab"..tabIdx] = self["acTab"..tabIdx]:init(self.layerNum,self,data)
            self.bgLayer:addChild(self["layerTab"..tabIdx])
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

    self:checkShowBlack()
end

function acZlbsDialog:tick()
    
end

function acZlbsDialog:refresh()
    if self:checkCanRefresh() == true then
        for i=1,2,1 do
            if self["acTab"..i] and self["acTab"..i].refresh then
                self["acTab"..i]:refresh()
            end
        end
    end
end

function acZlbsDialog:checkShowBlack()
    
end

function acZlbsDialog:dispose()
    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    self.overDayEventListener = nil
    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
    G_rp("public/acZlbs/acZlbs")
    G_rp("public/acLzjs/acLzjsImages")
end
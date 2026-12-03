acHwsrDialog=commonDialog:new()

function acHwsrDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    nc.btnLayerNum = 6

    G_ap("public/acHwsr")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")

    return nc
end

function acHwsrDialog:initTableView()
    self.overDayEventListener = function()
        local function realSwitchSubTab()
            self:updateUI()
        end
        acHwsrVoApi:get(realSwitchSubTab)
    end
    if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end

    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH - 82), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 1), childNum=1})
    local vo = acHwsrVoApi:getAcVo()
    local cfg = acHwsrVoApi:getCfg()

    for k, v in pairs(cfg.task) do
        local taskState,getNum = acHwsrVoApi:getTaskState(v.index)
        if taskState == 1 then
            self:setNewIconTipVisibleByIdx(true, 2)
            break
        end
    end
    
    local function realSwitchSubTab()
        self:switchLayer()
    end
    acHwsrVoApi:get(realSwitchSubTab)
end

function acHwsrDialog:tabClick(idx,isEffect)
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

function acHwsrDialog:switchLayer(idx)
    local targetIdx = idx or self.selectedTabIndex

    local tabIdx = targetIdx + 1
    if self["acTab"..tabIdx] == nil then
        local function initHandler(data)
            local td = nil
            if tabIdx == 1 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHwsrTab1"
                td = acHwsrTab1:new()
            elseif tabIdx == 2 then
                require "luascript/script/game/scene/gamedialog/activityAndNote/acHwsrTab2"
                td = acHwsrTab2:new()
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

function acHwsrDialog:tick()
    
end

function acHwsrDialog:updateUI()
    if self:checkCanRefresh() == true then
        for i=1,2,1 do
            if self["acTab"..i] and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end

        self:setNewIconTipVisibleByIdx(false, 2)
        local vo = acHwsrVoApi:getAcVo()
        local cfg = acHwsrVoApi:getCfg()

        for k, v in pairs(cfg.task) do
            local taskState,getNum = acHwsrVoApi:getTaskState(v.index)
            if taskState == 1 then
                self:setNewIconTipVisibleByIdx(true, 2)
                break
            end
        end
    end
end

function acHwsrDialog:dispose()
    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    end
    self.overDayEventListener = nil

    for i=1,2,1 do
        if self["acTab"..i] and self["acTab"..i].dispose then
            self["acTab"..i]:dispose()
        end
    end
    G_rp("public/acHwsr")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/expeditionImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/expeditionImage.png")
end
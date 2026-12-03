acFjjnbhjhDialog = commonDialog:new()

function acFjjnbhjhDialog:new()
    local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        layerTab3 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
        rtTab3 = nil,
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acFjjnbhjhDialog:resetTab()
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        elseif index == 2 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acFjjnbhjhDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex == 1) then
            self.topforbidSp:setPosition(ccp(0, self.bgLayer:getContentSize().height - 175 + 70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175 + 70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        else--if (self.selectedTabIndex == 0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acFjjnbhjhDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local function callBack(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 10, self.bgLayer:getContentSize().height - 85 - 120), nil)
    self.tv:setPosition(ccp(30, 165))
    
    self:tabClick(0)
end

function acFjjnbhjhDialog:tabClick(idx, isEffect)
    local function callBack(...)
        if isEffect == false then
        else
            PlayEffect(audioCfg.mouseClick)
        end
        for k, v in pairs(self.allTabs) do
            if v:getTag() == idx then
                v:setEnabled(false)
                self:getDataByIdx(idx + 1)
                self.selectedTabIndex = idx
            else
                v:setEnabled(true)
            end
        end
    end
    
    if idx == 2 then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.fjjnbhjh then
                print_r(sData, "fjjnbhjh_refresh")
                acFjjnbhjhVoApi:updata(sData.data.fjjnbhjh)
                callBack()
            end
        end
        socketHelper:fjjnbhjh_refresh(realSwitchSubTab)
    else
        callBack()
    end
end

function acFjjnbhjhDialog:gotoTab2()
    self:tabClick(1)
end


function acFjjnbhjhDialog:hideTabAll()
    for i = 1, 3 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acFjjnbhjhDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acFjjnbhjhDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            tab = acFjjnbhjhTab1:new()
        elseif(tabType == 2)then
            tab = acFjjnbhjhTab2:new()
        elseif(tabType == 3)then
            local function gotoFun()
                self:gotoTab2()
            end
            tab = acFjjnbhjhTab3:new(gotoFun)
        end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 10)
    end
    for i = 1, 3 do
        if(i == tabType)then
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(0, 0))
                self["layerTab"..i]:setVisible(true)
                if self["rtTab"..tabType].updateUI then
                    self["rtTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i] ~= nil)then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acFjjnbhjhDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
end

function acFjjnbhjhDialog:tick()
    if acFjjnbhjhVoApi:isEnd() == true then
        self:close()
        do return end
    end
    if self.rtTab1 and self.rtTab1.tick then
        self.rtTab1:tick()
    end
end

function acFjjnbhjhDialog:refreshIconTipVisible()
end

function acFjjnbhjhDialog:dispose()
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end
    
    self.layerTab1 = nil
    self.layerTab2 = nil
    self.layerTab3 = nil
    
    self.rtTab1 = nil
    self.rtTab2 = nil
end

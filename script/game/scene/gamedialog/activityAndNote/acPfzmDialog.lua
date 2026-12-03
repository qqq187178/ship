acPfzmDialog = commonDialog:new()

function acPfzmDialog:new(callBack)
    local nc = {
        layerTab1 = nil,
        layerTab2 = nil,
        
        rtTab1 = nil,
        rtTab2 = nil,
        btnLayerNum=20,
        callback=callBack,
    }
    
    setmetatable(nc, self)
    self.__index = self

    G_ap("public/acpfzm", 1)
    G_ap("public/acpfzm2")

    local vo=acPfzmVoApi:getAcVo()
    if vo.appear == 40 then
        self.tabDisplayType = "Christmas2023"
    end
    
    return nc
end

-- function acPfzmDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acPfzmDialog:getTabBtnPic()
    local picName,picNameDown = G_getTabPicName(1)
    local vo=acPfzmVoApi:getAcVo()
    if vo.appear == 40 then
        picName = "tabBtnChristmas_dark.png"
        picNameDown = "tabBtnChristmas_light.png"
    end
    return picName,picNameDown
end

function acPfzmDialog:resetTab()
    local index = 0
    local vo=acPfzmVoApi:getAcVo()
    if vo.appear==40 then
        for k, v in pairs(self.allTabs) do
            local tabBtnItem = v
            if index == 0 then
                tabBtnItem:setPosition(G_SW/2-150, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 70)
            elseif index == 1 then
                tabBtnItem:setPosition(G_SW/2+150, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 70)
            end
            index = index + 1
        end
    else
        for k, v in pairs(self.allTabs) do
            local tabBtnItem = v
            if index == 0 then
                tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
            elseif index == 1 then
                tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 80)
            end
            if index == self.selectedTabIndex then
                tabBtnItem:setEnabled(false)
            end
            index = index + 1
        end
    end
    self.selectedTabIndex = 0
end

function acPfzmDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex == 1) then
            self.topforbidSp:setPosition(ccp(0, self.bgLayer:getContentSize().height - 175 + 70))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175 + 70))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
        elseif (self.selectedTabIndex == 0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        end
    end
end

function acPfzmDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local vo=acPfzmVoApi:getAcVo()
    if vo.appear == 40 then
        self.panelLineBg:setVisible(false)

        local titleBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "panelBg_Christmas.png", CCRect(320, 78, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=0})

        local closeBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 80), {anchorCcp=ccp(0.5,1), childNum=0, opacity=0, layerNum=self.layerNum, touchNum=5})
        local function close()
            PlayEffect(audioCfg.mouseClick)
            if self.closeCallFunc then
                self.closeCallFunc()
            end
            self:close()
        end
        self.closeBtnItem, self.closeBtn = G_addBtn(titleBg, self.layerNum, ccp(G_getW(titleBg)-48, G_getH(titleBg)-38), nil, "btnClose_common.png", "btnClose_common.png", close, {anchorCcp=ccp(0.5, 0.5), childNum=4, touchNum=6})

        if self.titleLabel then
            self.titleLabel:setPositionY(G_VisibleSizeHeight - 40)
            self.titleLabel:setColor(ccc3(255, 255, 255))
        end

    else
        self.panelLineBg:setVisible(false)
    end
    

    -- local function callBack(...)
    -- end
    -- local hd = LuaEventHandler:createHandler(callBack)
    -- self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 10, self.bgLayer:getContentSize().height - 85 - 120), nil)
    -- self.tv:setPosition(ccp(30, 165))
    
    self:tabClick(0)
end

function acPfzmDialog:tabClick(idx, isEffect)
    if isEffect == false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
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
    
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.pfzm then
            acPfzmVoApi:updateData(sData.data.pfzm)
            callBack()
        end
    end
    socketHelper:pfzm_refresh(realSwitchSubTab)
end

function acPfzmDialog:hideTabAll()
    for i = 1, 2 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acPfzmDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acPfzmDialog:gotoTab1()
    self:tabClick(1)
end

function acPfzmDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            local function gotoFun()
                self:gotoTab1()
            end
            tab = acPfzmTab1:new(gotoFun)
        elseif(tabType == 2)then
            tab = acPfzmTab2:new()
        end
        self["rtTab"..tabType] = tab
        self["layerTab"..tabType] = tab:init(self.layerNum, self)
        self.bgLayer:addChild(self["layerTab"..tabType], 10)
    end
    for i = 1, 2 do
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

function acPfzmDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
end

function acPfzmDialog:tick()
    if acPfzmVoApi:isEnd() == true then
        self:close()
        do return end
    end
    if self.rtTab2 and self.rtTab2.tick then
        self.rtTab2:tick()
    end
end

function acPfzmDialog:hideMainUI()

end

function acPfzmDialog:dispose()
    G_rp("public/acpfzm", 1)
    G_rp("public/acpfzm2")

    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end
    if self.callback then
        self.callback()
    end
    
    self.layerTab1 = nil
    self.layerTab2 = nil
    
    self.rtTab1 = nil
    self.rtTab2 = nil
end

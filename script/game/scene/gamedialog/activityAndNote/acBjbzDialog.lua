acBjbzDialog = commonDialog:new()

function acBjbzDialog:new()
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

-- function acBjbzDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acBjbzDialog:resetTab()
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(118, self.bgSize.height - 127)
        elseif index == 1 then
            tabBtnItem:setPosition(320, self.bgSize.height - 127)
        elseif index == 2 then
            tabBtnItem:setPosition(520, self.bgSize.height - 127)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acBjbzDialog:resetForbidLayer()
    -- if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
    --     if (self.selectedTabIndex==1) then
    --         self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-175+70))
    --         self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 175+70))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165))
    --     elseif (self.selectedTabIndex==0) then
    --         self.topforbidSp:setContentSize(CCSizeMake(0, 0))
    --         self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
    --     end
    -- end
end

function acBjbzDialog:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local function callBack(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 10, self.bgLayer:getContentSize().height - 85 - 120), nil)
    self.tv:setPosition(ccp(30, 165))
    
    self.panelLineBg:setAnchorPoint(ccp(0.5, 1))
    self.panelLineBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 200))
    -- self.panelLineBg:setContentSize(CCSizeMake(600,G_VisibleSize.height-(G_VisibleSize.height-740)))
    self.panelLineBg:setVisible(false)
    
    self:tabClick(0)
end

function acBjbzDialog:tabClick(idx, isEffect)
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
        if ret == true and sData.data.bjbz then
            print_r(sData,"bjbz_refresh")
            acBjbzVoApi:updata(sData.data.bjbz)
            callBack()
        end
    end
    socketHelper:bjbz_refresh(realSwitchSubTab)
end

function acBjbzDialog:hideTabAll()
    for i = 1, 3 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acBjbzDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acBjbzDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        local vo = acBjbzVoApi:getAcVo()
        -- if vo.appear==1 then
        local function gotoFun()
            self:tabClick(2)
        end
        if(tabType == 1)then
            tab = acBjbzTab1:new()
        elseif(tabType == 2)then
            tab = acBjbzTab2:new(gotoFun)
        elseif(tabType == 3)then
            tab = acBjbzTab3:new()
        end
        -- else
        --     if(tabType==1)then
        --         tab=acBjbzTab1_v2:new()
        --     elseif(tabType==2)then
        --         tab=acBjbzTab2_v2:new()
        --     elseif(tabType==3)then
        --         tab=acBjbzTab3_v2:new()
        --     end
        -- end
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

function acBjbzDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
    if self.rtTab3 and self.rtTab3.updateUI then
        self.rtTab3:updateUI()
    end
end

function acBjbzDialog:tick()
    if acBjbzVoApi:isEnd() == true then
        self:close()
        do return end
    end
    if acBjbzVoApi:isToday() == false then
        self:update()
        local vo = acBjbzVoApi:getAcVo()
        if vo and vo.t then
            vo.t = G_getWeeTs(base.serverTime)
        end
    end
    if self.rtTab2 and self.rtTab2.tick then
        self.rtTab2:tick()
    end
end

function acBjbzDialog:fastTick()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:fastTick()
    end
end

function acBjbzDialog:dispose()
    if self.rtTab1 then
        self.rtTab1:dispose()
    end
    if self.rtTab2 then
        self.rtTab2:dispose()
    end
    if self.rtTab3 then
        self.rtTab3:dispose()
    end
    
    self.layerTab1 = nil
    self.layerTab2 = nil
    self.layerTab3 = nil
    
    self.rtTab1 = nil
    self.rtTab2 = nil
    self.rtTab3 = nil
end

acGoodsproceDialog = commonDialog:new()

function acGoodsproceDialog:new()
    local nc = {
        layerTab1 = nil, 
        layerTab2 = nil, 

        rtTab1 = nil, 
        rtTab2 = nil, 
    }
    setmetatable(nc, self)
    self.__index = self
    self.tabDisplayType = "goodsproce"

    return nc
end

-- function acGoodsproceDialog:doUserHandler()
--     self:showActivityBg(175)
-- end

function acGoodsproceDialog:fastTick()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:fastTick()
    end
end

function acGoodsproceDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(600, G_VisibleSize.height - 85 - 15))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 15))
    self.panelLineBg:setAnchorPoint(ccp(0.5,0))
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        local tabBtnLabel = tolua.cast(tabBtnItem:getChildByTag(31), "CCLabelTTF")
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 85)
            tabBtnLabel:setPositionX(tabBtnLabel:getPositionX() - 20)
        elseif index == 1 then
            tabBtnItem:setPosition(G_VisibleSizeWidth - 20 - tabBtnItem:getContentSize().width / 2, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 85)
            tabBtnLabel:setPositionX(tabBtnLabel:getPositionX() + 20)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acGoodsproceDialog:resetForbidLayer()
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

function acGoodsproceDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    local function callBack(...)
    end
    local hd = LuaEventHandler:createHandler(callBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 10, self.bgLayer:getContentSize().height - 85 - 120), nil)
    self.tv:setPosition(ccp(30, 165))

    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg = CCSprite:create("public/acGoodsproce_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5, 1))
    bg:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 85)-- - yPosOffset / 2)
    bg:setScaleY((bg:getContentSize().height + yPosOffset) / bg:getContentSize().height)
    self.bgLayer:addChild(bg)
    self.bg = bg

    self:tabClick(0)
end

function acGoodsproceDialog:tabClick(idx, isEffect)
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
    if idx == 0 then
        local function realSwitchSubTab(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.goodsproce then
                print_r(sData, "goodsproce_getReportLog")
                acGoodsproceVoApi:updateData(sData.data.goodsproce)
                callBack()
            end
        end
        socketHelper:goodsproce_refresh(realSwitchSubTab)
        -- self.bg:setVisible(true)
        self.panelLineBg:setVisible(false)
    else
        callBack()
        -- self.bg:setVisible(false)
        self.panelLineBg:setVisible(true)
    end
end

function acGoodsproceDialog:hideTabAll()
    for i = 1, 2 do
        if self then
            if (self["layerTab"..i] ~= nil) then
                self["layerTab"..i]:setPosition(ccp(999333, 0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acGoodsproceDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType == nil then
        tabType = 1
    end
    self:switchTab(tabType)
end

function acGoodsproceDialog:switchTab(tabType)
    if tabType == nil then
        tabType = 1
    end
    if self["rtTab"..tabType] == nil then
        local tab
        if(tabType == 1)then
            tab = acGoodsproceTab1:new()
        elseif(tabType == 2)then
            local function gotoFun()
                self:gotoTab1()
            end
            tab = acGoodsproceTab2:new(gotoFun)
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

function acGoodsproceDialog:gotoTab1()
    self:tabClick(0)
end

function acGoodsproceDialog:update()
    if self.rtTab1 and self.rtTab1.updateUI then
        self.rtTab1:updateUI()
    end
    if self.rtTab2 and self.rtTab2.updateUI then
        self.rtTab2:updateUI()
    end
end

function acGoodsproceDialog:tick()
    if acGoodsproceVoApi:isEnd() == true then
        self:close()
        do return end
    end
    -- if acGoodsproceVoApi:isToday()==false then
    --     self:update()
    --     local vo=acGoodsproceVoApi:getAcVo()
    --     if vo and vo.t then
    --         vo.t=G_getWeeTs(base.serverTime)
    --     end
    -- end
end

function acGoodsproceDialog:dispose()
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

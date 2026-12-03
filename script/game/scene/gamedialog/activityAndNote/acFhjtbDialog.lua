-- 活动复活节探宝
acFhjtbDialog=commonDialog:new()

function acFhjtbDialog:new(tabIndex, closeCallback)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    nc.selectedTabIndex = tabIndex or 0

    nc.closeCallback = closeCallback
    self.__index=self

    G_ap("public/acFhjtb/acFhjtbImages")
    G_ap("public/acFhjtb/acFhjtbImages2")

    return nc
end

function acFhjtbDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
    local acVo=acFhjtbVoApi:getAcVo()
    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-40-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acFhjtbDialog:getTabBtnPic(tabNum)
    return "tabBtnBig.png","tabBtnBig_Selected.png"
end

function acFhjtbDialog:refreshRedBg()
    local show_tab2=acFhjtbVoApi:canLoginReward()
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acFhjtbDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local function refreshCallFunc()
        self:refreshRedBg()
    end
    acFhjtbVoApi:requestInitData(refreshCallFunc)
    self:tabClick(self.selectedTabIndex)
end

function acFhjtbDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function acFhjtbDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acFhjtbDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acFhjtbDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acFhjtbTab1:new()
        elseif(tabType==2)then
            tab=acFhjtbTab2:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 2 do
        if(i==tabType)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(0,0))
                self["layerTab"..i]:setVisible(true)
                if self["acTab"..tabType].updateUI then
                    self["acTab"..tabType]:updateUI()
                end
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acFhjtbDialog:tick()
    if acFhjtbVoApi:acIsStop()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acFhjtbDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acFhjtbDialog:refreshIconTipVisible()
end

function acFhjtbDialog:dispose()

    if self.closeCallback then
        self.closeCallback()
    end

    G_rp("public/acFhjtb/acFhjtbImages")
    G_rp("public/acFhjtb/acFhjtbImages2")
    
    self.layerNum = nil

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    self.itemNumLb=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
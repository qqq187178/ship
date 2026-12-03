-- 表白屋大面板
acBbwCommonDialog=commonDialog:new()

function acBbwCommonDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
        initFlag = 0,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acBbw/acBbwImages2021")

    return nc
end

function acBbwCommonDialog:dispose()
    self.layerNum = nil
    G_rp("public/acBbw/acBbwImages2021")

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end

    self.initFlag = nil

    self.layerTab1=nil
    self.layerTab2=nil
    
    self.acTab1=nil
    self.acTab2=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acBbwCommonDialog:resetTab()
    local index = 0
    for k, v in pairs(self.allTabs) do
        local tabBtnItem = v
        if index == 0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 20, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 75)
        elseif index == 1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width / 2 + 24 + tabBtnItem:getContentSize().width, self.bgSize.height - tabBtnItem:getContentSize().height / 2 - 75)
        end
        if index == self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index = index + 1
    end
    self.selectedTabIndex = 0
end

function acBbwCommonDialog:initTableView()
    local function callback()
        self.initFlag = 1
        self:initContent()
    end
    acBbwVoApi:getAcData(callback)
end

function acBbwCommonDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acBbwCommonDialog:tabClick(idx,isEffect)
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

        local function tabClickSure()
            self:update()
        end
        if idx == 1 and acBbwVoApi:checkIfNeedRefreshRankData() == true then
            acBbwVoApi:getRankData(tabClickSure)
        else
            tabClickSure()
        end
    end
    callBack()
end

function acBbwCommonDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acBbwCommonDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acBbwCommonDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acBbwTab1:new()
        elseif(tabType==2)then
            tab=acBbwTab2:new()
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

function acBbwCommonDialog:tick()
    local vo=acBbwVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        self:close()
    elseif self.initFlag == 1 and acBbwVoApi:checkIfNeedRefreshAcData() == true then
        acBbwVoApi:setRefreshTs()
        local function callback( ... )
            self:update()
        end
        acBbwVoApi:getAcData(callback)
    end

    for i=1,2 do
        if self["acTab"..i] and self["acTab"..i].tick then
            self["acTab"..i]:tick()
        end
    end
end

function acBbwCommonDialog:update()
    if self.layerTab1 then
        local taskTip = tolua.cast(self.layerTab1:getChildByTag(12),"CCLabelTTF")
        if taskTip then
            taskTip:setString(getlocal("ac_bbw_tip",{acBbwVoApi:getTaskNum(),acBbwVoApi:taskGetLimit()}))
        end
    end
    if self.acTab2 and self.acTab2.updateUI then
        self.acTab2:updateUI()
    end

    if self.acTab1 and self.acTab1.resetDm then
        self.acTab1:resetDm()
    end
end

function acBbwCommonDialog:hideMainUI()

end
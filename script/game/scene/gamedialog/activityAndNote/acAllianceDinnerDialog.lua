-- 活动 军团盛宴
acAllianceDinnerDialog=commonDialog:new()

function acAllianceDinnerDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acAllianceDinner/acADinnerImages")
    G_ap("public/acAllianceDinner/acADinnerEff1")
    G_ap("public/acAllianceDinner/acADinnerEff2")

    return nc
end

function acAllianceDinnerDialog:resetTab()
    local btnW1=210
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 3, midW1)

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-35-80)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

function acAllianceDinnerDialog:refreshRedBg()
    -- local show_tab2=acAllianceDinnerVoApi:canReward_donateTask()
    -- self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acAllianceDinnerDialog:initTableView()
    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
    end
    acAllianceDinnerVoApi:requestInitData(refreshFunc)
end

function acAllianceDinnerDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acAllianceDinnerDialog:tabClick(idx,isEffect)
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

function acAllianceDinnerDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acAllianceDinnerDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acAllianceDinnerDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acAllianceDinnerTab1:new()
        elseif(tabType==2)then
            tab=acAllianceDinnerTab2:new()
        elseif(tabType==3)then
            tab=acAllianceDinnerTab3:new()
        end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1, 3 do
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

    if tabType == 3 then -- 刷新界面
        local function refreshCallFunc()
            if(self["layerTab"..tabType]~=nil) and self["acTab"..tabType] and self["acTab"..tabType].refreshUI then
                self["acTab"..tabType]:refreshUI()
            end
        end
        acAllianceDinnerVoApi:requestInitData(refreshCallFunc)
    end
end

function acAllianceDinnerDialog:tick()
    local vo=acAllianceDinnerVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acAllianceDinnerDialog:update()
    -- if self.acTab1 then
    --     self.acTab1:updateUI()
    -- end
end

function acAllianceDinnerDialog:dispose()
    G_rp("public/acAllianceDinner/acADinnerImages")
    G_rp("public/acAllianceDinner/acADinnerEff1")
    G_rp("public/acAllianceDinner/acADinnerEff2")

    acAllianceDinnerVoApi:clearMesTb()

    self.layerNum = nil

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end
    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end
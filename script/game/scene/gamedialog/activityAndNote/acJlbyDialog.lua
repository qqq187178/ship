-- 福利折扣
acJlbyDialog=commonDialog:new()

function acJlbyDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    G_ap("public/acJlby")
    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")
    G_ap("public/shipFormation/acMiningEff1")
    G_ap("public/shipFormation/acMining")
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acJlbyDialog:resetTab()
    local vo=acJlbyVoApi:getAcVo()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)

    self.contentPosY = self.bgSize.height-80-80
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

function acJlbyDialog:initTableView()
    local function getTechDataCallback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if sData.data and sData.data.jlby then
                acJlbyVoApi:updateData(sData.data.jlby)
                acJlbyVoApi:getAcVo():setBagNum(SizeOfTable(sData.data.shipFormation and sData.data.shipFormation.ginfo or {}))
                self:initContent()
            end
        end
    end
    socketHelper:jlby_get(getTechDataCallback)
end

function acJlbyDialog:initContent()
    local sy = G_VisibleSizeHeight-150
    local fontSize = G_getLS(20, 18)
    
    local vo = acJlbyVoApi:getAcVo()
    -- 活动时间
     --活动时间
     local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
     acLabel:setAnchorPoint(ccp(0.5, 0))
     acLabel:setColor(ccc3(168, 236, 249))
     acLabel:setPosition(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 180)
     self.bgLayer:addChild(acLabel , 20)
 
     local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
     local timeLabel = GetTTFLabel(timeStr,22)
     timeLabel:setAnchorPoint(ccp(0.5,0))
     timeLabel:setColor(ccc3(254, 254, 254))
     timeLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 200))
     self.bgLayer:addChild(timeLabel, 20)
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 4, "ac_Jlby_info", {childNum=20, anchorCcp=ccp(1, 1)})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end


function acJlbyDialog:tabClick(idx,isEffect)
    local vo = acJlbyVoApi:getAcVo()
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
            local lb=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        end
    end
    callBack()
end

function acJlbyDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acJlbyDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJlbyDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acJlbyTab1:new()
        elseif(tabType==2)then
            tab=acJlbyTab2:new()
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

function acJlbyDialog:tick()
    if acJlbyVoApi:isEnd()==true then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
    self:setIconTipVisibleByIdx(acJlbyVoApi:canReward1(), 1)
    self:setIconTipVisibleByIdx(false, 2)
end

function acJlbyDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acJlbyDialog:dispose()
    self.bannerHeight = nil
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

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
    G_rp("public/acJlby")
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    G_rp("public/shipFormation/acMiningEff1")
    G_rp("public/shipFormation/acMining")
end



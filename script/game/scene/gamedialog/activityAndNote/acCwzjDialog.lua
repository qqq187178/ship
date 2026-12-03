-- 福利折扣
acCwzjDialog=commonDialog:new()

function acCwzjDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    G_ap("public/acCwzj")
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acCwzjDialog:resetTab()
    local vo=acCwzjVoApi:getAcVo()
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
        if k == 2 then
            self.red = G_addSp(tabBtnItem, ccp(tabBtnItem:getContentSize().width - 25, tabBtnItem:getContentSize().height -25), "newNumBg.png",{scale=1})
            self.red:setVisible(false)
        end
        index=index+1
    end
end

function acCwzjDialog:initTableView()
    -- local function realSwitchSubTab(fn,data)
    --     local ret,sData=base:checkServerData(data)
    --     if ret==true and sData.data.Cwzj then
    --         acCwzjVoApi:updateData(sData.data.Cwzj) 
    --         local function getTechDataCallback(fn,data)
    --             local ret,sData=base:checkServerData(data)
    --             if ret==true then
    --                 if sData.data and sData.data.alien then
    --                     alienTechVoApi:setTechData(sData.data.alien)
    --                     alienTechVoApi:getTreeCfg(true)
    --                     alienTechVoApi:setFlag(1)
                        self:initContent()
    --                 end
    --             end
    --         end
    --         socketHelper:alienGet(getTechDataCallback)
    --     end
    -- end
    -- socketHelper:Cwzj_refresh(realSwitchSubTab)
end

function acCwzjDialog:initContent()
    local sy = G_VisibleSizeHeight-150
    local fontSize = G_getLS(20, 18)
    
    local vo = acCwzjVoApi:getAcVo()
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
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 4, "ac_cwzj_info", {childNum=20, anchorCcp=ccp(1, 1)})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end


function acCwzjDialog:tabClick(idx,isEffect)
    local vo = acCwzjVoApi:getAcVo()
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

function acCwzjDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acCwzjDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acCwzjDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acCwzjTab1:new()
        elseif(tabType==2)then
            tab=acCwzjTab2:new()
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

function acCwzjDialog:tick()
    if acCwzjVoApi:isEnd()==true then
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
    if self.red and tolua.cast(self.red, "CCSprite") then
        self.red:setVisible(acCwzjVoApi:canReward())
    end
end

function acCwzjDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
    if self.acTab2 then
        self.acTab2:updateUI()
    end
end

function acCwzjDialog:dispose()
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
    G_rp("public/acCwzj")
end



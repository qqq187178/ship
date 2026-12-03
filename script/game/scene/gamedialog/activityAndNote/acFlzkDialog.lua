-- 福利折扣
acFlzkDialog=commonDialog:new()

function acFlzkDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    G_ap("public/acFlzk/acFlzk")
    G_ap("public/acFlzk/acFlzkEff")
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acFlzkDialog:resetTab()
    local vo=acFlzkVoApi:getAcVo()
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

function acFlzkDialog:initTableView()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.flzk then
            acFlzkVoApi:updateData(sData.data.flzk) 
            local function getTechDataCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData.data and sData.data.alien then
                        alienTechVoApi:setTechData(sData.data.alien)
                        alienTechVoApi:getTreeCfg(true)
                        alienTechVoApi:setFlag(1)
                        self:initContent()
                    end
                end
            end
            socketHelper:alienGet(getTechDataCallback)
        end
    end
    socketHelper:flzk_refresh(realSwitchSubTab)
end

function acFlzkDialog:initContent()
    local sy = G_VisibleSizeHeight-150
    local fontSize = G_getLS(20, 18)
    self:initBanner()
    local vo = acFlzkVoApi:getAcVo()
    local cfg = vo.acCfg
    -- 活动时间
     --活动时间
     local acLabel = GetTTFLabel(getlocal("activity_timeLabel"),22)
     acLabel:setAnchorPoint(ccp(0.5, 0))
     acLabel:setColor(ccc3(168, 236, 249))
     acLabel:setPosition(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 180)
     self.bgLayer:addChild(acLabel , 2)
 
     local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
     local timeLabel = GetTTFLabel(timeStr,22)
     timeLabel:setAnchorPoint(ccp(0.5,0))
     timeLabel:setColor(ccc3(254, 254, 254))
     timeLabel:setPosition(ccp(self.bgLayer:getContentSize().width/2, self.bgLayer:getContentSize().height - 200))
     self.bgLayer:addChild(timeLabel, 2)
    -- i
    local timestr = GetTimeStrWithMinUnit(cfg.time)
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getW(self.bgLayer) - 25, sy), 6, "ac_flzk_info", {childNum=12, anchorCcp=ccp(1, 1), paramTb={{},{},{timestr},{},{},{}}})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

-- banner
function acFlzkDialog:initBanner()
    local sy = G_VisibleSizeHeight- 150
    G_addSp(self.bgLayer, ccp(G_VisibleSizeWidth*0.5,sy), "ac_flzk_banner.png", {anchorCcp=ccp(0.5, 1), childNum=1})    
 
end

function acFlzkDialog:tabClick(idx,isEffect)
    local vo = acFlzkVoApi:getAcVo()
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

function acFlzkDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

function acFlzkDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acFlzkDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acFlzkTab1:new()
        elseif(tabType==2)then
            tab=acFlzkTab2:new()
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

function acFlzkDialog:tick()
    if acFlzkVoApi:isEnd()==true then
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
        self.red:setVisible(acFlzkVoApi:canReward())
    end
end

function acFlzkDialog:update()
    if self.acTab1 then
        self.acTab1:updateUI()
    end
end

function acFlzkDialog:dispose()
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
    G_rp("public/acFlzk/acFlzk")
    G_rp("public/acFlzk/acFlzkEff")
end



-- 军旅兑换 活动主界面
acJldhDialog=commonDialog:new()

function acJldhDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJldh/acJldhImages")

    return nc
end

function acJldhDialog:resetTab()
    local btnW1=298
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)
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

-- 刷新红点展示
function acJldhDialog:refreshRedBg()
    
end

function acJldhDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- banner
    local bkgSp = G_addSp_noPlist(self.bgLayer, "public/acJldh/ac_jldh_banner.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2,0),{anchorCcp=ccp(0.5,0), childNum=0})
    -- 活动时间
    local vo = acJldhVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    local timeLabel = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-175), getlocal("activity_timeLabel").." "..timeStr, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5),childNum=2})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, timeLabel:getPositionY()), 4, "ac_jldh_info_", {childNum=2, anchorCcp=ccp(1, 0.5), paramTb={{}, {}}})

    local function realShow()
        self:initContent()
        self:refreshRedBg()
    end

    local function requireDorm()
        dormitoryVoApi:refreshData(realShow)
    end
    acJldhVoApi:requestInit(requireDorm)
end

function acJldhDialog:initContent()

    self:tabClick(0)
end

function acJldhDialog:tabClick(idx,isEffect)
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

function acJldhDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJldhDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acJldhDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acJldhTab1:new()
        elseif(tabType==2)then
            tab=acJldhTab2:new()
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

function acJldhDialog:tick()
    if acJldhVoApi:isEnd()==true then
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

function acJldhDialog:update()
    
end

function acJldhDialog:dispose()
    G_rp("public/acJldh/acJldhImages")
    G_rj("public/ac_newBkg.jpg")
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

end


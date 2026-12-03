-- 战舰清理 活动主界面
acZjqlDialog=commonDialog:new()

function acZjqlDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acZjql/acZjqlImages")

    return nc
end

function acZjqlDialog:resetTab()
    local btnW1=300
    local midW1=2
    local sx=G_getCenterSx(G_SW, btnW1, 2, midW1)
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
function acZjqlDialog:refreshRedBg()
    local show_tab1=acZjqlVoApi:checkHasSchReward() -- 进度奖励
    local show_tab2=acZjqlVoApi:checkHasTaskR() -- 任务奖励
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
end

function acZjqlDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    
    local function realShow()
        self:initContent()
        self:refreshRedBg()
    end
    realShow()
end

function acZjqlDialog:initContent()
    self:tabClick(0)
end

function acZjqlDialog:tabClick(idx,isEffect)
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

function acZjqlDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acZjqlDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acZjqlDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acZjqlTab1:new()
        elseif(tabType==2)then
            tab=acZjqlTab2:new()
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
                    self["acTab"..tabType]:updateUI(rankInfo)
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

function acZjqlDialog:tick()
    local vo=activityVoApi:getActivityVo("zjql")
    if activityVoApi:isStart(vo) == false then
        if self then
            self:close()
            do return end
        end
    end
    if self and self.bgLayer then
        self:refreshRedBg()
        for i=1,2,1 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
    end
end

function acZjqlDialog:update()
    
end

function acZjqlDialog:dispose()
    G_rp("public/acZjql/acZjqlImages")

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
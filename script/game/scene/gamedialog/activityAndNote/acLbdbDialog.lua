acLbdbDialog=commonDialog:new()

function acLbdbDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/seaDrillWar/seaDrillWar")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/supplyShop/supplyShopImages")
    G_ap("public/aclbdb")
    G_ap("public/acCwzj")

    return nc
end

function acLbdbDialog:dispose()
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/supplyShop/supplyShopImages")
    G_rp("public/aclbdb")
    G_rp("public/acCwzj")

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

function acLbdbDialog:resetTab()
    local btnW1=200
    local midW1=2
    local sx=G_getCenterSx(G_SW, btnW1, 3, midW1)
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
function acLbdbDialog:refreshRedBg()
    local show_tab1=acLbdbVoApi:canReward_tab1() -- 
    local show_tab2=acLbdbVoApi:canReward_tab2() -- 
    local show_tab3=acLbdbVoApi:canReward_tab3() -- 
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
    self:setIconTipVisibleByIdx(show_tab3, 3)
end

function acLbdbDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    
    local function realShow(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret==true then
            if sData and sData.data and sData.data.lbdb then
                acLbdbVoApi:updateData(sData.data.lbdb)
                self:initContent()
                self:refreshRedBg()
            end
        end
    end
    socketHelper:lbdb_get(realShow)
end

function acLbdbDialog:initContent()
    self:tabClick(0)
end

function acLbdbDialog:tabClick(idx,isEffect)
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

function acLbdbDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acLbdbDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    if tabType == 3 then -- 请求排行数据
        local function realShow(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data then
                    acLbdbVoApi:updateData(sData.data)
                    self:switchTab(tabType)
                end
            end
        end
        socketHelper:lbdb_getrank(realShow)
    else
        self:switchTab(tabType)
    end
end

function acLbdbDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acLbdbTab1:new()
        elseif(tabType==2)then
            tab=acLbdbTab2:new()
        elseif(tabType==3)then
            tab=acLbdbTab3:new()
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
end

function acLbdbDialog:tick()
    local vo=acLbdbVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then
        if self then
            self:close()
            do return end
        end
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

function acLbdbDialog:update()
    
end


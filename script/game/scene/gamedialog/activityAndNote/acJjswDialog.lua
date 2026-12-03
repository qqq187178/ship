-- 机甲守卫 活动主界面
acJjswDialog=commonDialog:new()

function acJjswDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,
        layerTab3=nil,

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        btnLayerNum=100,
        btnTouchNum=4,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJjsw/acjjsw")
    return nc
end

function acJjswDialog:resetTab()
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
function acJjswDialog:refreshRedBg()
    local show_tab1=acJjswVoApi:canReward_tab1()
    local show_tab2=acJjswVoApi:canReward_tab2()
    local show_tab3=acJjswVoApi:canReward_tab3()
    self:setIconTipVisibleByIdx(show_tab1, 1)
    self:setIconTipVisibleByIdx(show_tab2, 2)
    self:setIconTipVisibleByIdx(show_tab3, 3)
end

function acJjswDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    -- 活动时间
    local sy=G_SH-180
    local timeStr1 = acJjswVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), 20, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, 20, {anchorCcp=ccp(0.5, 1),childNum=12})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 4, "ac_jjsw_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {}}})
    
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.jjsw then
            acJjswVoApi:updateData(sData.data.jjsw)
            self:tabClick(0)
            self:refreshRedBg()
        end
    end
    socketHelper:jjsw_get(realSwitchSubTab)
    
end


function acJjswDialog:tabClick(idx,isEffect)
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

function acJjswDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acJjswDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    self:switchTab(tabType)
end

function acJjswDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acJjswTab1:new()
        elseif(tabType==2)then
            tab=acJjswTab2:new()
        elseif(tabType==3)then
            tab=acJjswTab3:new()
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

function acJjswDialog:tick()
    local vo=acJjswVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then
        if self then
            self:close()
            do return end
        end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end

        self:refreshRedBg()
    end
end

function acJjswDialog:updateUI()
    local vo=acJjswVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then
        if self then
            self:close()
            do return end
        end
    end
    if self and self.bgLayer then
        for i=1,3 do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end

        self:refreshRedBg()
    end
end

function acJjswDialog:dispose()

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

    G_rp("public/acJjsw/acjjsw")
end
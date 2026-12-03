acMmpyDialog=commonDialog:new()

function acMmpyDialog:new(callBack)
    local nc={
        layerTab1=nil, 
        layerTab2=nil, 
        layerTab3=nil, 

        acTab1=nil,
        acTab2=nil,
        acTab3=nil,
        btnLayerNum=100,

    }
    setmetatable(nc,self)
    self.__index=self

    nc.callback=callBack
    G_ap("public/acMmpy/acMmpy")   
    G_ap("public/acMmpy/acMmpyEffect")
    G_ap("public/seaDrillWar/seaDrillWar")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acZhp/acZhpImages")
    G_ap("public/acSrcx/acSrcxImages")
    return nc
end

function acMmpyDialog:dispose()
    G_rp("public/acMmpy/acMmpy")     
    G_rp("public/acMmpy/acMmpyEffect")
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acZhp/acZhpImages")
    G_rp("public/acSrcx/acSrcxImages")

    if self.acTab1 then
        self.acTab1:dispose()
    end
    if self.acTab2 then
        self.acTab2:dispose()
    end
    if self.acTab3 then
        self.acTab3:dispose()
    end
    if self.callback then
        self.callback()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.acTab1=nil
    self.acTab2=nil
    self.acTab3=nil    

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acMmpyDialog:resetTab()
    self:setMask()

    if not acMmpyVoApi:isToday() then
        acMmpyVoApi:reset()
    end
    local index=0
    local xTb = {G_SW/2-210, G_SW/2, G_SW/2+210}
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        local sc=1
        local tabY = self.bgSize.height-tabBtnItem:getContentSize().height/2-80
        tabBtnItem:setScale(sc)
        tabBtnItem:setPosition(xTb[k], tabY)

        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
    self.selectedTabIndex = 0
end

function acMmpyDialog:setMask()
    if self.touchDialogBg then
        local size = SizeOfTable(self.allTabs)
        if acMmpyVoApi:isRewardTime()==true and self.selectedTabIndex ~= (size-1) then
            self.touchDialogBg:setVisible(true)
            self.touchDialogBg:setPosition(ccp(0,0))
        else
            self.touchDialogBg:setVisible(false)
            self.touchDialogBg:setPosition(ccp(9999,0))
        end
    end
end

function acMmpyDialog:refreshRedPoint()
    -- for key, value in pairs(self.allTabs) do
    --     local able = false
    --     if key == 2 then
    --         able = acMmpyVoApi:checkTaskReward()
    --     elseif key == 3 then
    --         able = acMmpyVoApi:hasRankR()
    --     end
    --     self:setNewIconTipVisibleByIdx(able,key)
    -- end
end

function acMmpyDialog:initTableView()

    self.vo =  acMmpyVoApi:getAcVo()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end

    self.panelLineBg:setOpacity(0)

    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.mmpy then
            acMmpyVoApi:updateData(sData.data.mmpy)
            self:tabClick(0)
        end
    end
    socketHelper:mmpy_get(realSwitchSubTab)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(50-1)*20-100)
    local rect=CCSizeMake(G_SW,G_VisibleSizeHeight-200)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg
    local maskLb=GetTTFLabel(getlocal("activity_over"),30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(maskLb)
    self:setMask()
end

function acMmpyDialog:tabClick(idx,isEffect)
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

function acMmpyDialog:hideTabAll()
    for i=1,3,1 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acMmpyDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    local function reqCallFunc(rankInfo)
        local data = rankInfo or {}
        self:switchTab(tabType, data)
        self:refreshRedPoint()
    end
    if tabType == 3 then
        acMmpyVoApi:requestRankData(reqCallFunc)
    else
        reqCallFunc()
    end
end

function acMmpyDialog:switchTab(tabType, rankInfo)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
            if(tabType==1)then
                tab=acMmpyTab1:new()
            elseif(tabType==2)then
                tab=acMmpyTab2:new()
            elseif(tabType==3)then
                tab=acMmpyTab3:new()            
            end
        self["acTab"..tabType]=tab
        self["layerTab"..tabType]=tab:init(self.layerNum,self)
        self.bgLayer:addChild(self["layerTab"..tabType],10)
    end
    for i=1,3,1 do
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
    self:setMask()
end

function acMmpyDialog:tick()
    local vo = acMmpyVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
    if self and self.bgLayer then
        for i=1,3,1 do
            if self["acTab"..i]~=nil and self["acTab"..i].tick then
                self["acTab"..i]:tick()
            end
        end
        self:setMask()
    end
end





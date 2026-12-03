acHhzfDialog=commonDialog:new()

function acHhzfDialog:new(isShowResult)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    nc.useResetTabNew = 1 -- 使用新的重置页签方法 resetTabNew
    nc.isShowResult = isShowResult

    G_ap("public/acHhzf_mainUI")
    G_ap("public/acHhzf_fight")
    return nc
end

function acHhzfDialog:dispose()
    G_rp("public/acHhzf_mainUI")
    G_rp("public/acHhzf_fight")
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

-- 刷新红点展示
function acHhzfDialog:refreshRedBg()
    
end

function acHhzfDialog:resetTabNew()
    self.panelLineBg:setVisible(false)
    self.selectedTabIndex = 0

    if self.closeBtn and G_isNull(self.closeBtn) == false then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    if self.specialTabBtn and G_isNull(self.specialTabBtn) == false then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-9)
    end

    local tabNum = #self.allTabs
    local posXTb = G_getIconSequencePosx(2, (G_SW-20)/tabNum, G_SW/2, tabNum)
    for k,v in pairs(self.allTabs) do
        v:setPosition(posXTb[k], G_SH-v:getContentSize().height/2-79)
        if (k-1) == self.selectedTabIndex then
            v:setEnabled(false)
        end
    end
end

function acHhzfDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    
    self:initContent()
    self:refreshRedBg()

    local function checkReturnFun()
        if acHhzfVoApi:canTurnTank()==true then
            acHhzfVoApi:showTroopsReturnSD(self.layerNum+1)
        end
    end

    local vo = acHhzfVoApi:getAcVo()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then
            acHhzfVoApi:updateSpecialData(sData.data)
            self.acTab1:setRanks(sData.data.ranks)
            if self.isShowResult then
                acHhzfVoApi:showResultSD(self.layerNum+1, sData.data.ranks, checkReturnFun)
            else
                checkReturnFun()
            end
        end
    end
    local stateNum = acHhzfVoApi:curFightState()
    if vo.rids==nil or SizeOfTable(vo.rids)==0 or (SizeOfTable(vo.rids)==1 and stateNum and stateNum>0 and stateNum<5) then
        checkReturnFun()
    else
        socketHelper:seawar_rank(realSwitchSubTab)
    end
end

function acHhzfDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acHhzfDialog:tabClick(idx,isEffect)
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

function acHhzfDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acHhzfDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acHhzfDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acHhzfTab1:new()
        elseif(tabType==2)then
            tab=acHhzfTab2:new()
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

function acHhzfDialog:tick()
    if acHhzfVoApi:isEnd()==true then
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

function acHhzfDialog:update()
    if acHhzfVoApi:isEnd()==true then
        self:close()
        do return end
    end
    for i=1,2 do
        if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
            self["acTab"..i]:updateUI()
        end
    end
end




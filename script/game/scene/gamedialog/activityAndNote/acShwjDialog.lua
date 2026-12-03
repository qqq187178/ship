-- 深海挖掘 活动主界面
acShwjDialog=commonDialog:new()

function acShwjDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
    }
    setmetatable(nc,self)
    self.__index=self

    self.btnLayerNum=110

    G_ap("public/acShwj/acShwj")
    G_ap("public/acBbw/acBbwImages2021")
    G_ap("public/acFtyx/acFtyx1")
    G_ap("public/shipFormation/acMining")
    G_ap("public/shipFormation/shipFormationImage")
    G_ap("public/shipFormation/shipFormationImage2")

    G_ap("public/shipFormation/shipFormationEff")
    G_ap("public/shipFormation/shipFormationLine")

    return nc
end

function acShwjDialog:resetTab()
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

function acShwjDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    G_addSp_noPlist(self.bgLayer, "public/acShwj/ac_shwj_bkg.jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=1})

    local cfg = acShwjVoApi:getAcCfg()
    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    -- local timeStr1 = acShwjVoApi:getTimeStr()
    -- local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    -- local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})
    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 3, "ac_shwj_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={{}, {}, {cfg.rankLimit}}})

    self:tabClick(0)
end

function acShwjDialog:tabClick(idx,isEffect)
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
    if idx==1 then
        local function ttcallFun(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                acShwjVoApi:updateData(sData.data)
                callBack()
            end
        end
        socketHelper:shwj_getrank(ttcallFun)
    else
        callBack()
    end
end

function acShwjDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acShwjDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acShwjDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acShwjTab1:new()
        elseif(tabType==2)then
            tab=acShwjTab2:new()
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

function acShwjDialog:tick()
    if acShwjVoApi:acIsStop()==true then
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
    self:setNewIconTipVisibleByIdx(acShwjVoApi:redTab1(), 1)
    self:setNewIconTipVisibleByIdx(acShwjVoApi:redTab2(), 2)
end

function acShwjDialog:update()
    if self and self.bgLayer then
        for i=1,2 do
            if self["acTab"..i]~=nil and self["acTab"..i].updateUI then
                self["acTab"..i]:updateUI()
            end
        end
    end
end

function acShwjDialog:dispose()
    G_rp("public/acShwj/acShwj")
    G_rp("public/acBbw/acBbwImages2021")
    G_rp("public/acFtyx/acFtyx1")
    G_rp("public/shipFormation/acMining")
    G_rp("public/shipFormation/shipFormationImage")
    G_rp("public/shipFormation/shipFormationImage2")
    G_rp("public/shipFormation/shipFormationEff")
    G_rp("public/shipFormation/shipFormationLine")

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


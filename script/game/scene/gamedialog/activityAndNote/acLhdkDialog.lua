-- 联合对抗
acLhdkDialog=commonDialog:new()

function acLhdkDialog:new(closeCallFunc)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    nc.closeCallFunc=closeCallFunc

    G_ap("public/acLhdk/acLhdkImages")
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLhdkTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acLhdkTab2"
    return nc
end

function acLhdkDialog:getTabBtnPic()
	local picName = "ac_lhdk_tab.png"
	local picNameDown = "ac_lhdk_tabDown.png"
	return picName,picNameDown
end

function acLhdkDialog:resetTab()
    local btnW1=210
    local midW1=2
    local sx=G_getCenterSx(self.bgSize.width, btnW1, 2, midW1)

    local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(sx + index * (btnW1 + midW1),self.bgSize.height-90)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
        tabBtnLabel:setFontSize(G_getLS(22, 18))

        index=index+1
    end
end

function acLhdkDialog:getTabLbColor(state) --1 未选中 2 选中
    if state == 1 then
        return ccc3(255,255,255)
    elseif state == 2 then
        return ccc3(32,54,100)
    end
end

function acLhdkDialog:tabClickColor(idx)
    for k,v in pairs(self.allTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(32,54,100))
         else
            v:setEnabled(true)
            local tabBtnItem = v
            local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(ccc3(255,255,255))
         end
    end
end

-- 刷新红点展示 todo
function acLhdkDialog:refreshRedBg()
    -- 第一个页签的充值奖励
    local hasR1 = false
    self:setIconTipVisibleByIdx(hasR1, 1)
    -- 第二个页签的任务奖励
	local hasTaskR1 = acLhdkVoApi:checkHasTab2R1() -- 有累计任务奖励
    local hasTaskR2 = acLhdkVoApi:checkHasTab2R2() -- 有累计任务奖励
    local rFlag = false
    if hasTaskR1 == true or hasTaskR2 == true then
        rFlag = true
    end
    self:setIconTipVisibleByIdx(rFlag, 2)
end

function acLhdkDialog:initTableView()
    -- 背景图
    local botBg = G_addSp_noPlist(self.bgLayer, "public/acQsjc/ac_qsjc_bg.jpg", ccp(G_SW/2, G_SH), {anchorCcp=ccp(0.5, 1), childNum=0})

    -- 关闭按钮
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    local function close()
        PlayEffect(audioCfg.mouseClick,self.resetVolume)    
        return self:close()
    end

    local btnClose, btnMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-25,G_SH-10), "", "ac_lhdk_closeBtn.png", "ac_lhdk_closeBtn.png", close, {anchorCcp=ccp(1, 1), childNum=1, touchNum=4})
    self.closeBtnItem = btnClose
    self.closeBtn = btnMenu

    self.titleLabel:setPosition(G_SW/2, G_SH - 30)
    self.titleLabel:setColor(ccc3(255, 255, 255))

    local function refreshFunc()
        if G_checkCanRrefreshAfterRequest(self) == false then
            do return end
        end
        self:initContent()
        self:refreshRedBg()
    end
    refreshFunc()
    -- acLhdkVoApi:requestInitData(refreshFunc)
end

function acLhdkDialog:initContent()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acLhdkDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    self:tabClickColor(idx)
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

function acLhdkDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acLhdkDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acLhdkDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acLhdkTab1:new()
        elseif(tabType==2)then
            tab=acLhdkTab2:new()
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

function acLhdkDialog:tick()
    if acLhdkVoApi:acIsStop()==true then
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

function acLhdkDialog:update()
    
end

function acLhdkDialog:dispose()
    if self.closeCallFunc then
        self.closeCallFunc()
    end
    
    G_rp("public/acLhdk/acLhdkImages")
    G_rj("public/acQsjc/ac_qsjc_bg.jpg")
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

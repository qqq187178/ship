-- 沙滩小店 活动主界面
acStxdDialog=commonDialog:new()

function acStxdDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acZhp/acZhpImages")
    G_ap("public/acStxd/acStxdImages")

    require "luascript/script/game/scene/gamedialog/activityAndNote/acStxdTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acStxdTab2"

    return nc
end

function acStxdDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         local sc=1.05
         tabBtnItem:setScale(sc)
         if index==0 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*0.5*sc+5,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         elseif index==1 then
          tabBtnItem:setPosition(tabBtnItem:getContentSize().width*1.5*sc+10,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end

         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    self.selectedTabIndex = 0
end

-- 刷新红点展示
function acStxdDialog:refreshRedBg()
    -- 第一个页签的充值奖励
    local l1, l2 = acStxdVoApi:getIncomeLog()
    local hasR1 = false
    if ((l1 and next(l1)) or (l2 and next(l2))) then
        hasR1 = true
    end
    self:setIconTipVisibleByIdx(hasR1, 1)
    -- 第二个页签的任务奖励
	local hasTaskR = acStxdVoApi:checkHasTaskR()
    self:setIconTipVisibleByIdx(hasTaskR, 2)
end

function acStxdDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
        acStxdVoApi:getRecord()
    end
    acStxdVoApi:requestInitData(refreshFunc)

    local function refreshListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshRedBg()
            if self.acTab1 and self.acTab1.refreshItemNode then
                self.acTab1:refreshItemNode()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("stxd.uiRefresh",refreshListener)
end

function acStxdDialog:initContent()
    local appearValue = acStxdVoApi:getAppear()
    -- i
    local getRate = acStxdVoApi:getAcCfg("rate")*100
    local recyclePrice = acStxdVoApi:getAcCfg("recycle")
    local sellProp = acStxdVoApi:getSellPropInfo()
    local shopProp = acStxdVoApi:getShopPropInfo()
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 38, G_SH-185), 7, "ac_stxd_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), paramTb={{sellProp.name}, {}, {}, {}, {}, {sellProp.name}, {shopProp.name}}})
    self:tabClick(0)
end

function acStxdDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    if idx == 1 and acStxdVoApi:isRewardTime(true) == true then
        do return end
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

function acStxdDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acStxdDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acStxdDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acStxdTab1:new()
        elseif(tabType==2)then
            tab=acStxdTab2:new()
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

function acStxdDialog:tick()
    if acStxdVoApi:acIsStop()==true then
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

function acStxdDialog:update()
end

function acStxdDialog:dispose()
    G_rp("public/acZhp/acZhpImages")
    G_rp("public/acStxd/acStxdImages")
    eventDispatcher:removeEventListener("stxd.uiRefresh",self.refreshListener)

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


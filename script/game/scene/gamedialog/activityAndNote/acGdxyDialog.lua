-- 孤岛巡游 活动主界面
acGdxyDialog=commonDialog:new()

function acGdxyDialog:new()
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=100,
    }
    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acGdxy/acGdxyImages")

    return nc
end

function acGdxyDialog:resetTab()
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
function acGdxyDialog:refreshRedBg()
	local hasTaskR = acGdxyVoApi:checkHasTaskR() or acGdxyVoApi:checkHasSchReward()
    self:setIconTipVisibleByIdx(hasTaskR, 1)
end

function acGdxyDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
    end
    -- acGdxyVoApi:requestInitData(refreshFunc)
    refreshFunc()

    local function refreshListener(event,data)
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshRedBg()
            if self.acTab1 and self.acTab1.refreshItemNode then
                self.acTab1:refreshItemNode()
            end
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("gdxy.uiRefresh",refreshListener)
end

function acGdxyDialog:initContent()
    -- i
    -- local getRate = acGdxyVoApi:getAcCfg("rate")*100
    -- local recyclePrice = acGdxyVoApi:getAcCfg("recycle")
    -- local sellProp = acGdxyVoApi:getSellPropInfo()
    -- local shopProp = acGdxyVoApi:getShopPropInfo()
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 38, G_SH-185), 7, "ac_stxd_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), paramTb={{sellProp.name}, {}, {}, {}, {}, {sellProp.name}, {shopProp.name}}})
    self:tabClick(0)
end

function acGdxyDialog:tabClick(idx,isEffect)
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

function acGdxyDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acGdxyDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acGdxyDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acGdxyTab1:new()
        elseif(tabType==2)then
            tab=acGdxyTab2:new()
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

function acGdxyDialog:tick()
    if acGdxyVoApi:acIsStop()==true then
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

function acGdxyDialog:update()
    
end

function acGdxyDialog:dispose()
    G_rp("public/acGdxy/acGdxyImages")
    eventDispatcher:removeEventListener("gdxy.uiRefresh",self.refreshListener)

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


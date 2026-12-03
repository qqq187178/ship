-- 杂货铺 活动主界面
acZhpDialog=commonDialog:new()

function acZhpDialog:new()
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
    require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acZhpTab2"

    return nc
end

function acZhpDialog:resetTab()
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
function acZhpDialog:refreshRedBg()
    -- 第一个页签的充值奖励
    local otherCoinNum = acZhpVoApi:checkHasOtherCoin()
    self:setIconTipVisibleByIdx(otherCoinNum > 0, 1)
    -- 第二个页签的任务奖励
	local hasTaskR = acZhpVoApi:checkHasTaskR()
    self:setIconTipVisibleByIdx(hasTaskR, 2)
end

function acZhpDialog:initTableView()
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
    end
    acZhpVoApi:requestInitData(refreshFunc)
end

function acZhpDialog:initContent()
    local fontSize = G_getLS(20, 18)
    local appearValue = acZhpVoApi:getAppear()

    -- 活动时间
    local timeStr1 = acZhpVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, G_SH-166), getlocal("activity_timeLabel")..": "..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5), childNum=12})

    -- i
    local getRate = acZhpVoApi:getAcCfg("rate")*100
    local recyclePrice = acZhpVoApi:getAcCfg("recycle")
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 40, G_SH-180), 10, "ac_zhpV"..appearValue.."_info", {childNum=12, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {}, {}, {}, {}, {}, {getRate}, {recyclePrice}}})
    self:tabClick(0)
end

function acZhpDialog:tabClick(idx,isEffect)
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

function acZhpDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acZhpDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acZhpDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acZhpTab1:new()
        elseif(tabType==2)then
            tab=acZhpTab2:new()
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

function acZhpDialog:tick()
    if acZhpVoApi:acIsStop()==true then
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

function acZhpDialog:update()
end

function acZhpDialog:dispose()
    G_rp("public/acZhp/acZhpImages")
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


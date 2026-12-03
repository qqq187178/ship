-- 补给科技进化 活动主界面
acBjkjjhDialog=commonDialog:new()

function acBjkjjhDialog:new()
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
    G_ap("public/acBjkjjh/acBjkjjhImages")
    G_ap("public/acBjkjjh/acBjkjjhEff")
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBjkjjhTab1"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBjkjjhTab2"
    require "luascript/script/game/scene/gamedialog/activityAndNote/acBjkjjhTab3"

    return nc
end

function acBjkjjhDialog:resetTab()
    local tabY = self.bgSize.height-120
    local index=0
    for k,v in pairs(self.allTabs) do
        local tabBtnItem=v
        if index==0 then
            tabBtnItem:setPosition(119,tabY)
        elseif index==1 then
            tabBtnItem:setPosition(320,tabY)
        elseif index==2 then
            tabBtnItem:setPosition(521,tabY)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end
end

-- 刷新红点展示
function acBjkjjhDialog:refreshRedBg()
    -- 第一个页签的充值奖励
    local hasChargeR = acBjkjjhVoApi:checkHasGiftR()
    self:setIconTipVisibleByIdx(hasChargeR, 1)
    -- 第二个页签的任务奖励
	local hasTaskR = acBjkjjhVoApi:checkHasTaskR()
    local hasChargeR = acBjkjjhVoApi:checkHasChargeR()
    self:setIconTipVisibleByIdx(hasTaskR or hasChargeR, 2)

end

function acBjkjjhDialog:initTableView()
    local function refreshFunc()
        self:initContent()
        self:refreshRedBg()
    end
    acBjkjjhVoApi:requestInitData(refreshFunc)
end

function acBjkjjhDialog:initContent()
    local sy=G_SH-180
    local fontSize = G_getLS(20, 18)

    -- 活动时间
    local timeStr1 = acBjkjjhVoApi:getTimeStr()
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0), fColor=G_subTitleColor,childNum=12})
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1), childNum=12})

    -- i
    local i1ParamTb = {}
    table.insert(i1ParamTb, acBjkjjhVoApi:getAcCfg("buff1")*100)
    local b2 = acBjkjjhVoApi:getBuffInfo("b2")
    local rdTb2 = FormatItem(b2.propAdd, nil, true)
    for k, v in pairs(rdTb2) do
        table.insert(i1ParamTb, v.name)
    end
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 25, sy), 6, "ac_kjjh_info", {childNum=12, anchorCcp=ccp(1, 0.5), paramTb={i1ParamTb, {}}})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self:tabClick(0)
end

function acBjkjjhDialog:tabClick(idx,isEffect)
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

function acBjkjjhDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function acBjkjjhDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end
    self:switchTab(tabType)
end

function acBjkjjhDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=acBjkjjhTab1:new()
        elseif(tabType==2)then
            tab=acBjkjjhTab2:new()
        elseif(tabType==3)then
            tab=acBjkjjhTab3:new()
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

function acBjkjjhDialog:tick()
    if acBjkjjhVoApi:acIsStop()==true then
        self:close()
        do return end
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

function acBjkjjhDialog:update()
    
end

function acBjkjjhDialog:dispose()
    G_rp("public/acBjkjjh/acBjkjjhImages")
    G_rp("public/acBjkjjh/acBjkjjhEff")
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

end


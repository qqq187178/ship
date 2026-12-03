-- 佣兵挑战 挑战界面
ybtzChallengeDialog=commonDialog:new()

function ybtzChallengeDialog:new(tabIdx)
    local nc={
        layerTab1=nil,
        layerTab2=nil,

        acTab1=nil,
        acTab2=nil,
        btnLayerNum=11,
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/ybtz/ybtzImages")
    G_ap("public/ybtz/ybtzEff")

    require "luascript/script/game/scene/gamedialog/ybtz/ybtzChallengeTab1"
    require "luascript/script/game/scene/gamedialog/ybtz/ybtzChallengeTab2"

    nc.selectedTabIndex = tabIdx or 0
    
    return nc
end

--设置或修改每个Tab页签
function ybtzChallengeDialog:resetTab()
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

-- 刷新红点展示
function ybtzChallengeDialog:refreshRedBg()

end

function ybtzChallengeDialog:initTableView()
    if self.specialTabBtn then
        self.specialTabBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-7)
    end
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    
    self:initContent()
    self:refreshRedBg()

end

function ybtzChallengeDialog:initContent()
    self:tabClick(self.selectedTabIndex)
end

function ybtzChallengeDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end

    if idx == 1 and allianceVoApi:isHasAlliance()~=true then
		smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("greatRoute_prompt1"),30)
		do return end
	end

    local function callBack()
        for k,v in pairs(self.allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self:getDataByIdx(idx+1)
                self.selectedTabIndex=idx
                self:tabClickColor(idx)
            else
                v:setEnabled(true)
            end
        end
    end
    callBack()
end

function ybtzChallengeDialog:hideTabAll()
    for i=1,2 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function ybtzChallengeDialog:getDataByIdx(tabType)
    self:hideTabAll()
    if tabType==nil then
        tabType=1
    end

    if tabType == 1 then
        self:switchTab(tabType)
    else
        local function callBack(members)
            self:switchTab(tabType)
        end
        ybtzVoApi:getMonstersInfo(callBack)
    end
end

function ybtzChallengeDialog:switchTab(tabType)
    if tabType==nil then
        tabType=1
    end
    if self["acTab"..tabType]==nil then
        local tab
        if(tabType==1)then
            tab=ybtzChallengeTab1:new()
        elseif(tabType==2)then
            tab=ybtzChallengeTab2:new()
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

function ybtzChallengeDialog:tick()
    if ybtzVoApi:isOpen()==false then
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

function ybtzChallengeDialog:update()
    
end

function ybtzChallengeDialog:dispose()
    G_rp("public/ybtz/ybtzImages")
    G_rp("public/ybtz/ybtzEff")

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
greatRouteRewardDialog=commonDialog:new()

function greatRouteRewardDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerTab1=nil

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    return nc
end

--设置或修改每个Tab页签
function greatRouteRewardDialog:resetTab()
    self:initContent()
end

function greatRouteRewardDialog:initContent()

    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-100)
    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,G_VisibleSizeHeight-120))

    for k=1,1 do
        self["layerTab"..k] = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10,10,1,1),function()end)
        self["layerTab"..k]:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        self["layerTab"..k]:setAnchorPoint(ccp(0.5,0.5))
        if k==1 then
            self["layerTab"..k]:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
            self["layerTab"..k]:setOpacity(0)
        else
            self["layerTab"..k]:setPosition(-99999,G_VisibleSizeHeight/2)
            self["layerTab"..k]:setVisible(false)
        end
        self.bgLayer:addChild(self["layerTab"..k])
    end

    self:initTab1()
end

function greatRouteRewardDialog:initTab1()

    if self.layerTab1==nil then
        do return end
    end

    local descPosY = G_VisibleSizeHeight-150
    if G_VisibleSizeHeight==960 then
        descPosY = descPosY + 10
    end

    local descLb = GetTTFLabelWrap(getlocal("greatRoute_rewardTopDesc"),G_t4,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0.5,1))
    descLb:setPosition(G_VisibleSizeWidth/2,descPosY)
    self.layerTab1:addChild(descLb)

    local serverCount = 4
    local posX = G_VisibleSizeWidth/2
    local posY = G_VisibleSizeHeight-250
    local rowHeight = 150
    if G_VisibleSizeHeight==960 then
        posY = posY + 10
        rowHeight = 120
    end
    local serverRewardCfg = greatRouteCfg.rankScore
    local rowNum = #serverRewardCfg

    for k=1,rowNum do
        local cfg = serverRewardCfg[k]
        if cfg then

            local headerBg = CCSprite:createWithSpriteFrameName("aD_line3.png")
            headerBg:setAnchorPoint(ccp(0.5,1))
            headerBg:setPosition(posX,posY)
            self.layerTab1:addChild(headerBg)

            local rankStr = ""
            if type(cfg.rank)=="table" then
                rankStr = getlocal("rankTwo",{cfg.rank[1],cfg.rank[2]})
            else
                rankStr = getlocal("rankOne",{k})
            end
            local rankLb = GetTTFLabelWrap(rankStr,G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            rankLb:setAnchorPoint(ccp(0.5,0.5))
            rankLb:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
            headerBg:addChild(rankLb)

            local pointLb = GetTTFLabelWrap(getlocal("oceanExpedition_reward_point",{cfg.score}),G_t5,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            pointLb:setAnchorPoint(ccp(0.5,1))
            pointLb:setPosition(G_VisibleSizeWidth/2,headerBg:getPositionY()-headerBg:getContentSize().height-30)
            self.layerTab1:addChild(pointLb)

            posY = posY - rowHeight - 15
        end
    end

end

function greatRouteRewardDialog:tabClick(idx)
    PlayEffect(audioCfg.mouseClick)
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
        end
    end
    self:switchTab(idx+1)
end

function greatRouteRewardDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,1 do
        if(i==type)then
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPositionX(G_VisibleSizeWidth/2)
                self["layerTab"..i]:setVisible(true)
                self["layerTab"..i]:setOpacity(0)
            end
        else
            if(self["layerTab"..i]~=nil)then
                self["layerTab"..i]:setPositionX(-99999)
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end

--设置对话框里的tableView
function greatRouteRewardDialog:initTableView()
    
end

function greatRouteRewardDialog:tick()

end

function greatRouteRewardDialog:dispose()
    for i=1,1 do
        if self["layerTab"..i] then
            self["layerTab"..i] = nil
        end
    end

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    self = nil    
end
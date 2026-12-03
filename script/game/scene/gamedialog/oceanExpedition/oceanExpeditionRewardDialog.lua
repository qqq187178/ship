oceanExpeditionRewardDialog=commonDialog:new()

function oceanExpeditionRewardDialog:new(layerNum,isGuide)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerTab1=nil
    nc.layerTab2=nil
    nc.layerTab3=nil

    G_ap("public/allianceDomain/allianceDomainMiniMap")
    return nc
end

--设置或修改每个Tab页签
function oceanExpeditionRewardDialog:resetTab()
    local index=0
    local posTb
    if(#self.allTabs==2)then
        posTb={self.allTabs[1]:getContentSize().width/2+20,self.allTabs[1]:getContentSize().width/2+24+self.allTabs[1]:getContentSize().width}
    elseif(#self.allTabs==3)then
        posTb={119,320,521}
    end
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
        tabBtnItem:setPosition(posTb[k],self.bgSize.height-tabBtnItem:getContentSize().height/2-88)
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end
        index=index+1
    end

    self:initContent()
end

function oceanExpeditionRewardDialog:initContent()

    for k=1,3 do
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
    self:initTab2()
    self:initTab3()
end

function oceanExpeditionRewardDialog:initTab1()

    if self.layerTab1==nil then
        do return end
    end

    local serverCount = oceanExpeditionVoApi:getServerNum()

    local rowNum = 2
    local posX = G_VisibleSizeWidth/2
    local posY = G_VisibleSizeHeight-400
    local rowHeight = 250
    if G_VisibleSizeHeight==960 then
        posY = posY + 50
    end
    self.serverRewardCfg = oceanExpeditionCfg.serverReward2
    if serverCount==4 then
        rowNum = 3
        posY = G_VisibleSizeHeight-300
        rowHeight=  200
        self.serverRewardCfg = oceanExpeditionCfg.serverReward4
    elseif serverCount==8 then
        rowNum = 4
        posY = G_VisibleSizeHeight-200
        rowHeight = 150
        self.serverRewardCfg = oceanExpeditionCfg.serverReward8
    end

    for k=1,rowNum do
        local cfg = self.serverRewardCfg[k]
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

            local pointLb = GetTTFLabelWrap(getlocal("oceanExpedition_reward_point",{cfg.point}),G_t5,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            pointLb:setAnchorPoint(ccp(0,1))
            pointLb:setPosition(75,headerBg:getPositionY()-headerBg:getContentSize().height-15)
            self.layerTab1:addChild(pointLb)

            posY = posY - rowHeight - 15
        end
    end

end

function oceanExpeditionRewardDialog:initTab2()

    if self.layerTab2==nil then
        do return end
    end

    local posX = G_VisibleSizeWidth/2
    local posY = G_VisibleSizeHeight-200
    local rowHeight = 200

    for k=1,3 do

        local cfg = self.serverRewardCfg[k]

        local headerBg = CCSprite:createWithSpriteFrameName("aD_line3.png")
        headerBg:setAnchorPoint(ccp(0.5,1))
        headerBg:setPosition(posX,posY)
        self.layerTab2:addChild(headerBg)

        local rankLb = GetTTFLabelWrap(getlocal("oceanExpedition_prwd_title_"..k),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        rankLb:setAnchorPoint(ccp(0.5,0.5))
        rankLb:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
        headerBg:addChild(rankLb)

        local descLb = GetTTFLabelWrap(getlocal("oceanExpedition_prwd_desc_"..k),G_getLS(22,18),CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb:setAnchorPoint(ccp(0,1))
        descLb:setPosition(75,headerBg:getPositionY()-headerBg:getContentSize().height-15)
        self.layerTab2:addChild(descLb)

        posY = posY - rowHeight - 15
    end

end

function oceanExpeditionRewardDialog:initTab3()
    if self.layerTab3==nil then
        do return end
    end

    local posX = G_VisibleSizeWidth/2
    local posY = G_VisibleSizeHeight-200

    local promptLb = GetTTFLabelWrap(getlocal("oceanExpedition_nbrwd_prompt"),G_t5,CCSizeMake(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    promptLb:setAnchorPoint(ccp(0,1))
    promptLb:setPosition(75,posY)
    self.layerTab3:addChild(promptLb)

    posY = posY - promptLb:getContentSize().height - 15

    local headerBg = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headerBg:setAnchorPoint(ccp(0.5,1))
    headerBg:setPosition(posX,posY)
    self.layerTab3:addChild(headerBg)

    local headerLb = GetTTFLabelWrap(getlocal("oceanExpedition_nbrwd_title_1"),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    headerLb:setAnchorPoint(ccp(0.5,0.5))
    headerLb:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
    headerBg:addChild(headerLb)

    posY = posY - headerBg:getContentSize().height - 30

    -- 显示道具奖励
    local awardBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9, 9, 2, 2),function ( ... ) end)
    awardBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,110))
    awardBg:setAnchorPoint(ccp(0.5,1))
    awardBg:setPosition(ccp(G_VisibleSizeWidth/2,posY))
    awardBg:setOpacity(0)
    self.layerTab3:addChild(awardBg)

    posY = posY - awardBg:getContentSize().height - 30

    local rewardTb = FormatItem(oceanExpeditionCfg.marMailReward)

    local cellWidth,cellHeight = 125,110
    local cellNum = SizeOfTable(rewardTb)
    local listTv
    -- 显示部队列表
    local function showStoneTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return cellNum
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local function checkTvScroll()
                if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                    return true
                else
                    return false
                end
            end
            local iconSp = G_getItemIcon(rewardTb[idx+1],100,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,true,100,20,true,true)
            iconSp:setPosition(cellWidth/2,cellHeight/2)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            cell:addChild(iconSp)

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end
    local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(awardBg:getContentSize().width-80,cellHeight),nil)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setAnchorPoint(ccp(0,0))
    listTv:setPosition(40,0)
    listTv:setMaxDisToBottomOrTop(80)
    awardBg:addChild(listTv)

    local headerBg1 = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headerBg1:setAnchorPoint(ccp(0.5,1))
    headerBg1:setPosition(posX,posY)
    self.layerTab3:addChild(headerBg1)

    local headerLb1 = GetTTFLabelWrap(getlocal("oceanExpedition_nbrwd_title_2"),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    headerLb1:setAnchorPoint(ccp(0.5,0.5))
    headerLb1:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
    headerBg1:addChild(headerLb1)

    posY = posY - headerBg1:getContentSize().height - 15

    for k=1,3 do
        local descLb1 = GetTTFLabelWrap(getlocal("oceanExpedition_nbrwd_desc_2_"..k),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        descLb1:setAnchorPoint(ccp(0,1))
        descLb1:setPosition(promptLb:getPositionX(),posY)
        self.layerTab3:addChild(descLb1)
        posY = posY - descLb1:getContentSize().height - 10
    end
    posY = posY - 30

    local headerBg2 = CCSprite:createWithSpriteFrameName("aD_line3.png")
    headerBg2:setAnchorPoint(ccp(0.5,1))
    headerBg2:setPosition(posX,posY)
    self.layerTab3:addChild(headerBg2)

    local headerLb2 = GetTTFLabelWrap(getlocal("oceanExpedition_nbrwd_title_3"),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    headerLb2:setAnchorPoint(ccp(0.5,0.5))
    headerLb2:setPosition(headerBg:getContentSize().width/2,headerBg:getContentSize().height/2)
    headerBg2:addChild(headerLb2)

    posY = posY - headerBg2:getContentSize().height - 15

    local allianceBuffCfg = oceanExpeditionCfg.winnerBuff
    local param1 = "+"..(allianceBuffCfg.moveSpeed*100).."%%"
    local param2 = "+"..(allianceBuffCfg.madeSpeed*100).."%%"
    local param3 = "+"..(allianceBuffCfg.buildSpeed*100).."%%"
    local param4 = "+"..(allianceBuffCfg.studySpeed*100).."%%"
    local descLb2 = GetTTFLabelWrap(getlocal("oceanExpedition_nbrwd_desc_3",{param1,param2,param3,param4}),G_t5,CCSizeMake(headerBg:getContentSize().width-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb2:setAnchorPoint(ccp(0,1))
    descLb2:setPosition(promptLb:getPositionX(),posY)
    self.layerTab3:addChild(descLb2)

end

function oceanExpeditionRewardDialog:tabClick(idx)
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

function oceanExpeditionRewardDialog:switchTab(type)
    if type==nil then
        type=1
    end
    for i=1,3 do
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
function oceanExpeditionRewardDialog:initTableView()
    
end

function oceanExpeditionRewardDialog:tick()

end

function oceanExpeditionRewardDialog:dispose()
    for i=1,3 do
        if self["layerTab"..i] then
            self["layerTab"..i] = nil
        end
    end

    self.bgLayer:removeFromParentAndCleanup(true)
    self.bgLayer = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    self = nil    
end
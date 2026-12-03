-- 公海争夺战排行榜
aDRankDialog=commonDialog:new()

function aDRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.layerTb = {}

    return nc
end

function aDRankDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-85)
        else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,G_VisibleSizeHeight-tabBtnItem:getContentSize().height/2-85)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end

    self.panelLineBg:setContentSize(CCSizeMake(self.panelLineBg:getContentSize().width,self.panelLineBg:getContentSize().height-60))
    self.panelLineBg:setAnchorPoint(ccp(0.5,1))
    self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160)
end

function aDRankDialog:tabClick(idx)
    for k,v in pairs(self.allTabs) do
        local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        if v:getTag()==idx then
            v:setEnabled(false)
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(183,247,255))
            end
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(112,148,163))
            end
        end
    end

    if self.layerTb then
        for k,v in pairs(self.layerTb) do
            if k==(idx+1) then
                v:setPositionX(0)
            else
                v:setPositionX(-9999)
            end
        end
    end
end

--设置对话框里的tableView
function aDRankDialog:initTableView()

    local fontSize = 22
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 20
    end
    local rankData = allianceDomainVoApi:getDomainWarRank()
    local headPosX = {75,235,420,540}
    local titlePosY = G_VisibleSizeHeight-90-90
    local cellWidth = G_VisibleSizeWidth
    local cellHeight = 70

    for k=1,2 do
        local headStr = {getlocal("alliance_scene_rank"),getlocal("alliance_list_scene_name"),getlocal("showAttackRank"),getlocal("serverwar_point")}
        if k==2 then
            headStr = {getlocal("alliance_scene_rank"),getlocal("RankScene_name"),getlocal("showAttackRank"),getlocal("serverwar_point")}
        end
        local tvHeight = titlePosY-80
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
        layer:setAnchorPoint(ccp(0,0))
        layer:setPosition(-9999,0)
        self.bgLayer:addChild(layer)
        self.layerTb[k] = layer

        local rankNeedPoint = allianceDomainWar.everyAllianceL
        if k==2 then
            rankNeedPoint = allianceDomainWar.rankLimit
        end
        local rankDescLb = GetTTFLabelWrap(getlocal("allianceDomain_war_rank_desc",{rankNeedPoint}),fontSize+2,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
        rankDescLb:setAnchorPoint(ccp(0.5,0.5))
        rankDescLb:setPosition(G_VisibleSizeWidth/2,50)
        layer:addChild(rankDescLb)

        if self.selectedTabIndex==(k-1) then
            layer:setPositionX(0)
        end

        local rankTb = rankData[k] or {}
        local rankNum = SizeOfTable(rankTb)

        if rankNum>0 then

            for kk,vv in pairs(headStr) do
                local headTitleLb = GetTTFLabelWrap(vv,fontSize,CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                headTitleLb:setAnchorPoint(ccp(0.5,1))
                headTitleLb:setPosition(headPosX[kk],titlePosY)
                headTitleLb:setColor(ccc3(140,221,255))
                layer:addChild(headTitleLb)
            end

            local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
            lineSp:setScaleX((G_VisibleSizeWidth-50)/lineSp:getContentSize().width)
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(ccp(G_VisibleSizeWidth/2,titlePosY-40))
            layer:addChild(lineSp)

            tvHeight = tvHeight - 80

            if allianceVoApi:isHasAlliance()==true and allianceDomainVoApi:checkSelfAllianceSignUp()==true then

                local selfData = nil
                local selfRank = nil
                for kk,vv in pairs(rankTb) do
                    if k==1 and tonumber(vv[4])==tonumber(playerVoApi:getPlayerAid()) then
                        selfRank = kk
                        selfData = vv
                    elseif k==2 and tonumber(vv[4])==tonumber(playerVoApi:getUid()) then
                        selfRank = kk
                        selfData = vv
                    end
                end

                local selfBg = CCSprite:createWithSpriteFrameName("allianceHeaderBg.png")
                selfBg:setAnchorPoint(ccp(0.5,0.5))
                selfBg:setScaleX((cellWidth-60)/selfBg:getContentSize().width)
                selfBg:setScaleY((cellHeight-10)/selfBg:getContentSize().height)
                selfBg:setPosition(ccp(G_VisibleSizeWidth/2,lineSp:getPositionY()-cellHeight/2+1))
                layer:addChild(selfBg)

                local rankStr = ""
                if selfData then
                    rankStr = selfRank
                else
                    rankStr = "20+"
                    if k==1 then
                        selfData = {playerVoApi:getPlayerAname(),(allianceVoApi:getSelfAlliance()~=nil) and allianceVoApi:getSelfAlliance().fight or 0,allianceDomainVoApi:getDomainWarAlliancePoint()}
                    else
                        selfData = {G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),playerVoApi:getPlayerPower(),allianceDomainVoApi:getDomainWarPersonPoint()}
                    end
                end

                if selfRank and selfRank>0 then
                    rankStr = selfRank
                end
                local rankLb1 = GetTTFLabelWrap(rankStr,fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                rankLb1:setAnchorPoint(ccp(0.5,0.5))
                rankLb1:setPosition(headPosX[1],lineSp:getPositionY()-cellHeight/2)
                layer:addChild(rankLb1)

                local rankSp
                if tonumber(rankStr)==1 then
                    rankSp=CCSprite:createWithSpriteFrameName("top1.png")
                elseif tonumber(rankStr)==2 then
                    rankSp=CCSprite:createWithSpriteFrameName("top2.png")
                elseif tonumber(rankStr)==3 then
                    rankSp=CCSprite:createWithSpriteFrameName("top3.png")
                end
                if rankSp then
                    rankSp:setScale(0.85)
                    rankSp:setPosition(headPosX[1],lineSp:getPositionY()-cellHeight/2)
                    layer:addChild(rankSp,3)
                    rankLb1:setVisible(false)
                end

                local aNameLb1 = GetTTFLabelWrap(selfData[1],fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                aNameLb1:setAnchorPoint(ccp(0.5,0.5))
                aNameLb1:setPosition(headPosX[2],rankLb1:getPositionY())
                layer:addChild(aNameLb1)

                local powerLb1 = GetTTFLabelWrap(FormatNumber(tonumber(selfData[2])),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                powerLb1:setAnchorPoint(ccp(0.5,0.5))
                powerLb1:setPosition(headPosX[3],rankLb1:getPositionY())
                layer:addChild(powerLb1)

                local pointLb1 = GetTTFLabelWrap(tonumber(selfData[3]),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                pointLb1:setAnchorPoint(ccp(0.5,0.5))
                pointLb1:setPosition(headPosX[4],rankLb1:getPositionY())
                layer:addChild(pointLb1)

                local lineSp1=CCSprite:createWithSpriteFrameName("aD_line.png")
                lineSp1:setScaleX((G_VisibleSizeWidth-50)/lineSp1:getContentSize().width)
                lineSp1:setAnchorPoint(ccp(0.5,0))
                lineSp1:setPosition(ccp(G_VisibleSizeWidth/2,lineSp:getPositionY()-cellHeight))
                layer:addChild(lineSp1)

                tvHeight = tvHeight - cellHeight
            end

            local rankTv
            local function callBack(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return rankNum
                elseif fn=="tableCellSizeForIndex" then
                    return CCSizeMake(G_VisibleSizeWidth,cellHeight)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()
                            
                    if rankTb[idx+1] then    

                        local cellData = rankTb[idx+1]
                        local rankStr = idx+1
                        local rankLb = GetTTFLabelWrap(rankStr,fontSize,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        rankLb:setAnchorPoint(ccp(0.5,0.5))
                        rankLb:setPosition(headPosX[1],cellHeight/2)
                        cell:addChild(rankLb)

                        local rankSp1
                        if tonumber(rankStr)==1 then
                            rankSp1=CCSprite:createWithSpriteFrameName("top1.png")
                        elseif tonumber(rankStr)==2 then
                            rankSp1=CCSprite:createWithSpriteFrameName("top2.png")
                        elseif tonumber(rankStr)==3 then
                            rankSp1=CCSprite:createWithSpriteFrameName("top3.png")
                        end
                        if rankSp1 then
                            rankSp1:setPosition(headPosX[1],cellHeight/2)
                            rankSp1:setScale(0.85)
                            cell:addChild(rankSp1,3)
                            rankLb:setVisible(false)
                        end

                        local aNameLb = GetTTFLabelWrap(cellData[1],fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        aNameLb:setAnchorPoint(ccp(0.5,0.5))
                        aNameLb:setPosition(headPosX[2],cellHeight/2)
                        cell:addChild(aNameLb)

                        local powerLb = GetTTFLabelWrap(FormatNumber(tonumber(cellData[2])),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        powerLb:setAnchorPoint(ccp(0.5,0.5))
                        powerLb:setPosition(headPosX[3],cellHeight/2)
                        cell:addChild(powerLb)

                        local pointLb = GetTTFLabelWrap(tonumber(cellData[3]),fontSize,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                        pointLb:setAnchorPoint(ccp(0.5,0.5))
                        pointLb:setPosition(headPosX[4],cellHeight/2)
                        cell:addChild(pointLb)

                        local lineSp2=CCSprite:createWithSpriteFrameName("aD_line.png")
                        lineSp2:setScaleX((cellWidth-50)/lineSp2:getContentSize().width)
                        lineSp2:setAnchorPoint(ccp(0.5,0))
                        lineSp2:setPosition(ccp(cellWidth/2,0))
                        cell:addChild(lineSp2)
                    end
                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end
            local hd= LuaEventHandler:createHandler(callBack)
            rankTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvHeight),nil)
            rankTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
            rankTv:setAnchorPoint(ccp(0,0))
            rankTv:setPosition(ccp(0,35+80))
            layer:addChild(rankTv)
            rankTv:setMaxDisToBottomOrTop(120)
        else
            local noRankLb = GetTTFLabelWrap(getlocal("activity_getRich_norank"),fontSize+3,CCSizeMake(400,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
            noRankLb:setAnchorPoint(ccp(0.5,0.5))
            noRankLb:setPosition(G_VisibleSizeWidth/2,35+80+tvHeight/2)
            layer:addChild(noRankLb)
        end
    end
end

function aDRankDialog:eventHandler(handler,fn,idx,cel)
    
end

function aDRankDialog:doUserHandler()
    
end

function aDRankDialog:tick()
    
end

function aDRankDialog:dispose()
    self.layerTb = {}
    self = nil
end





-- 国土保卫战之军团克敌
invaderDialogTab2={}

function invaderDialogTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.tv = nil   -- tableview
    nc.isMoved = false -- tableview是否在移动
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil
    nc.rankCfg = nil
    nc.minRank = nil
    return nc
end

--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function invaderDialogTab2:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-120)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self.rankCfg = invaderVoApi:getAllianceRankCfg()
    if self.rankCfg then
        self.minRank = self.rankCfg[SizeOfTable(self.rankCfg)].rank[1]
    end
    self:initTableView()
    return self.bgLayer
end

function invaderDialogTab2:initTableView()
    local sPosY = self.bgSize.height - 10
    local tipLb=GetTTFLabelWrap(getlocal("invader_rewardByEmail"),G_t15,CCSizeMake(self.bgSize.width-140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(self.bgSize.width/2,sPosY))
    self.bgLayer:addChild(tipLb)

    sPosY = sPosY - tipLb:getContentSize().height - 10

    local myScore = 0
    local myRank = self.minRank
    local selfAlliance=allianceVoApi:getSelfAlliance()
    if selfAlliance then
        local rank,data = invaderVoApi:getAllianceRankByAid(selfAlliance.aid)
        if rank and data then
            myRank = rank
            myScore = data[2]
        else
            myScore = invaderVoApi:getMyAllianceScore()
        end
    end

    if self.minRank and myRank >= self.minRank then
        myRank = (self.minRank-1).."+"
    end

    local myScoreLb=GetTTFLabelWrap(getlocal("ladderRank_alliancescore"),G_t4,CCSizeMake(self.bgSize.width/2 - 100,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    myScoreLb:setAnchorPoint(ccp(1,1))
    myScoreLb:setPosition(ccp(self.bgSize.width/2 - 90,sPosY))
    self.bgLayer:addChild(myScoreLb)

    local myScoreValueLb
    if selfAlliance then
        myScoreValueLb=GetTTFLabel(FormatNumber(myScore),G_t5)
    else
        myScoreValueLb=GetTTFLabel(getlocal("noAlliance"),G_t5)
        myScoreValueLb:setColor(G_ColorRed)
    end
    myScoreValueLb:setAnchorPoint(ccp(0,1))
    myScoreValueLb:setPosition(ccp(myScoreLb:getPositionX(),sPosY))
    self.bgLayer:addChild(myScoreValueLb)


    local myRankLb=GetTTFLabelWrap(getlocal("shanBattle_rank",{""}),G_t4,CCSizeMake(self.bgSize.width/2 - 60,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentTop)
    myRankLb:setAnchorPoint(ccp(1,1))
    myRankLb:setPosition(ccp(self.bgSize.width-50,sPosY))
    self.bgLayer:addChild(myRankLb)

    local myRankValueLb
    if selfAlliance then
        myRankValueLb=GetTTFLabel(tostring(myRank),G_t5)
    else
        myRankValueLb=GetTTFLabel(getlocal("alliance_info_content"),G_t5)
    end
    myRankValueLb:setAnchorPoint(ccp(0,1))
    myRankValueLb:setPosition(ccp(myRankLb:getPositionX(),sPosY))
    self.bgLayer:addChild(myRankValueLb)

    sPosY = sPosY - myScoreLb:getContentSize().height - 10

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-20,sPosY - 10),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(10,10))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)


    --以下代码处理上下遮挡层
   local function forbidClick()
   
   end
   local rect2 = CCRect(0, 0, 50, 50);
   local capInSet = CCRect(20, 20, 10, 10);
   self.topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
   self.topforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
   self.topforbidSp:setAnchorPoint(ccp(0,0))
   self.bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,forbidClick)
   self.bottomforbidSp:setTouchPriority(-(self.layerNum-1)*20-3)
   self.bottomforbidSp:setAnchorPoint(ccp(0,1))

   local topHeight=(G_VisibleSizeHeight - self.bgSize.height)/2 + self.bgSize.height - sPosY
   self.topforbidSp:setContentSize(CCSize(self.bgSize.width,topHeight))
   self.topforbidSp:setPosition(0,sPosY)
   self.bgLayer:addChild(self.topforbidSp)

   self.bottomforbidSp:setContentSize(CCSize(self.bgSize.width,(G_VisibleSizeHeight - self.bgSize.height)/2+10))
   self.bottomforbidSp:setPosition(0,10)
   self.bgLayer:addChild(self.bottomforbidSp)
   self.topforbidSp:setVisible(false)
   self.bottomforbidSp:setVisible(false)
   --以上代码处理上下遮挡层
end

function invaderDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rankCfg
    elseif fn=="tableCellSizeForIndex" then
        local itemCfg = self.rankCfg[idx+1]
        local itemHeight = G_getLS(140,160)
        if itemCfg and itemCfg.rank and type(itemCfg.rank) == "table" then
            if itemCfg.rank[1] < itemCfg.rank[2] then
                return CCSizeMake(self.bgSize.width-20, (itemCfg.rank[2] - itemCfg.rank[1] + 1) * itemHeight)
            end
        end
        return CCSizeMake(self.bgSize.width-20,itemHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = self.bgSize.width-20
        local itemHeight = G_getLS(140,160)
        local cellHeight = itemHeight

        local centerY = 5 + (cellHeight - 5)/2
        local itemCfg = self.rankCfg[idx+1]
        if itemCfg and itemCfg.rank then
            local sRank 
            local eRank 
            if type(itemCfg.rank) == "table" then
                sRank = itemCfg.rank[1]
                eRank = itemCfg.rank[2]
            else
                sRank = itemCfg.rank
                eRank = itemCfg.rank
            end
            if sRank < eRank then
                cellHeight = (eRank - sRank + 1) * itemHeight
            end

            if eRank == 0 then
                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
                backSprie:setContentSize(CCSizeMake(cellWidth, itemHeight - 5))
                backSprie:setAnchorPoint(ccp(0.5,1))
                backSprie:setPosition(ccp(cellWidth/2,cellHeight))
                backSprie:setIsSallow(false)
                cell:addChild(backSprie)

                local bgPic = "invader_rank_bg4.png"

                local titleBg = CCSprite:createWithSpriteFrameName(bgPic)
                titleBg:setAnchorPoint(ccp(0,1))
                titleBg:setPosition(ccp(0,backSprie:getContentSize().height))
                backSprie:addChild(titleBg)

                local leftW = 120
                local rankTitleLb=GetTTFLabelWrap(getlocal("rank_reward_str",{(sRank-1).."+",""}),G_t5,CCSizeMake(titleBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                rankTitleLb:setAnchorPoint(ccp(0,0.5))
                rankTitleLb:setPosition(ccp(10,backSprie:getContentSize().height - titleBg:getContentSize().height/2))
                backSprie:addChild(rankTitleLb)

                local rewardLb=GetTTFLabelWrap(getlocal("donateReward"),G_t4,CCSizeMake(80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                rewardLb:setAnchorPoint(ccp(0,0.5))
                rewardLb:setPosition(ccp(leftW,(backSprie:getContentSize().height-titleBg:getContentSize().height)/2))
                backSprie:addChild(rewardLb)

                local showReward = FormatItem(itemCfg.gift,nil,true) or {}
                local oneLen = 90
                local firstX = leftW + 80--leftW + (cellWidth - leftW - oneLen * SizeOfTable(showReward))/2
                local rPosX
                for i=1,SizeOfTable(showReward) do
                    local reward = showReward[i]
                    if reward then
                        local rewardSp,scale=G_getItemIcon(reward,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
                        rewardSp:setAnchorPoint(ccp(0.5,0.5))
                        rewardSp:setPosition(ccp((i-1) * oneLen + oneLen/2 + firstX,rewardLb:getPositionY()))
                        rewardSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        backSprie:addChild(rewardSp)
                    end
                end
            else
                for i=sRank,eRank do
                    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
                    backSprie:setContentSize(CCSizeMake(cellWidth, itemHeight - 5))
                    backSprie:setAnchorPoint(ccp(0.5,1))
                    backSprie:setPosition(ccp(cellWidth/2,cellHeight - (i - sRank) * itemHeight))
                    backSprie:setIsSallow(false)
                    cell:addChild(backSprie)

                    local allianceData = invaderVoApi:getAllianceRankTbByRank(i)
                    local allianceName = getlocal("email_zanwu")
                    local allianceScore = 0
                    if allianceData then
                        if allianceData[2] then
                            allianceScore = allianceData[2]
                        end
                        if allianceData[3] then
                            allianceName = allianceData[3]
                        end
                    end
                    local bgPic
                    if i < 5 then
                        bgPic = "invader_rank_bg"..i..".png"
                    else
                        bgPic = "invader_rank_bg4.png"
                    end
                    local titleBg = CCSprite:createWithSpriteFrameName(bgPic)
                    titleBg:setAnchorPoint(ccp(0,1))
                    titleBg:setPosition(ccp(0,backSprie:getContentSize().height))
                    backSprie:addChild(titleBg)

                    local leftW = 120
                    local rankTitleLb=GetTTFLabelWrap(getlocal("rank_reward_str",{i,allianceName}),G_t5,CCSizeMake(titleBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    rankTitleLb:setAnchorPoint(ccp(0,0.5))
                    rankTitleLb:setPosition(ccp(10,backSprie:getContentSize().height - titleBg:getContentSize().height/2))
                    backSprie:addChild(rankTitleLb)

                    local scoreLb
                    if allianceData then
                        scoreLb=GetTTFLabel(FormatNumber(allianceScore),G_t5)
                    else
                        scoreLb=GetTTFLabel(getlocal("noAlliance"),G_t5)
                        scoreLb:setColor(G_ColorRed)
                    end
                    scoreLb:setAnchorPoint(ccp(G_getLS(0,1),0.5))
                    scoreLb:setPosition(G_getLS(cellWidth-120,cellWidth),G_getLS(rankTitleLb:getPositionY(),backSprie:getContentSize().height - titleBg:getContentSize().height-10))
                    backSprie:addChild(scoreLb)

                    local scoreTitleLb=GetTTFLabelWrap(getlocal("invader_alliance_score"),G_subTitleSize,CCSizeMake(G_getLS(cellWidth-120-titleBg:getContentSize().width,cellWidth-titleBg:getContentSize().width),0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                    scoreTitleLb:setAnchorPoint(ccp(1,0.5))
                    scoreTitleLb:setPosition(ccp(G_getLS(cellWidth-120,cellWidth),rankTitleLb:getPositionY()))
                    backSprie:addChild(scoreTitleLb)
                    scoreTitleLb:setColor(G_subTitleColor)

                    local centerY=G_getLS((backSprie:getContentSize().height-titleBg:getContentSize().height)*0.5,backSprie:getContentSize().height-titleBg:getContentSize().height-2)
                    local firstX = G_getLS(leftW + 80,leftW + 20)
                    local rewardLb=GetTTFLabelWrap(getlocal("donateReward"),G_subTitleSize,CCSizeMake(G_getLS(80,cellWidth-leftW),0),kCCTextAlignmentLeft,G_getLS(kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentTop))
                    rewardLb:setAnchorPoint(ccp(0,G_getLS(0.5,1)))
                    rewardLb:setPosition(ccp(leftW,centerY))
                    backSprie:addChild(rewardLb)
                    rewardLb:setColor(G_subTitleColor)
                    centerY = G_getLS(centerY,(centerY-rewardLb:getContentSize().height)*0.5)

                    local showReward = FormatItem(itemCfg.gift,nil,true) or {}
                    local oneLen = 90
                    local rPosX
                    for i=1,SizeOfTable(showReward) do
                        local reward = showReward[i]
                        if reward then
                            local rewardSp,scale=G_getItemIcon(reward,80,true,self.layerNum,nil,nil,nil,nil,nil,true)
                            rewardSp:setAnchorPoint(ccp(0.5,0.5))
                            rewardSp:setPosition(ccp((i-1) * oneLen + oneLen/2 + firstX,centerY))
                            rewardSp:setTouchPriority(-(self.layerNum-1)*20-3)
                            backSprie:addChild(rewardSp)
                        end
                    end
                end
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function invaderDialogTab2:dispose()
    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.tv = nil
    self.isMoved = nil
    self.layerNum = nil
    self.bgSize = nil
    self.parent = nil
    self.rankCfg = nil
    self.minRank = nil
    self = nil
end


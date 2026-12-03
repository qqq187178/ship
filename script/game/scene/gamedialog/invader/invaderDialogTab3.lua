-- 国土保卫战之个人击杀
invaderDialogTab3={}

function invaderDialogTab3:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.tv = nil   -- tableview
    nc.isMoved = false -- tableview是否在移动
    nc.layerNum = nil -- 层级
    nc.bgSize = nil
    nc.parent = nil
    nc.rankCfg = nil

    return nc
end


--bgSrc:9宫格背景图片 size:对话框大小 边缘设置:inRect layerNum:层次 title:标题 
function invaderDialogTab3:init(layerNum,parent,size)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.bgSize = CCSizeMake(size.width,size.height-120)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)

    self:initTableView()
    return self.bgLayer
end

function invaderDialogTab3:initTableView()
    local sPosY = self.bgSize.height - 10
    local tipLb=GetTTFLabelWrap(getlocal("invader_rewardByEmail"),G_t15,CCSizeMake(self.bgSize.width-140,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    tipLb:setAnchorPoint(ccp(0.5,1))
    tipLb:setPosition(ccp(self.bgSize.width/2,sPosY))
    self.bgLayer:addChild(tipLb)

    sPosY = sPosY - tipLb:getContentSize().height - 10

    local myScore = invaderVoApi:getMyScore()
    local myScoreLb=GetTTFLabel(getlocal("serverwar_my_point"),G_t4)
    myScoreLb:setAnchorPoint(ccp(0,1))
    self.bgLayer:addChild(myScoreLb)

    local myScoreValueLb=GetTTFLabel(FormatNumber(myScore),G_t5)
    myScoreValueLb:setAnchorPoint(ccp(1,1))
    self.bgLayer:addChild(myScoreValueLb)

    local totalW = myScoreLb:getContentSize().width+myScoreValueLb:getContentSize().width
    myScoreLb:setPosition(ccp(self.bgSize.width/2 - totalW/2,sPosY))
    myScoreValueLb:setPosition(ccp(self.bgSize.width/2 + totalW/2,sPosY))
    

    sPosY = sPosY - myScoreLb:getContentSize().height - 10

    self.rankCfg = invaderVoApi:getPersonRankCfg()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgSize.width-20,sPosY - 20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(10,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)
end

function invaderDialogTab3:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return #self.rankCfg
    elseif fn=="tableCellSizeForIndex" then
        local itemCfg = self.rankCfg[idx+1]
        local itemHeight = G_getLS(140,164)
        if itemCfg and itemCfg.rank and type(itemCfg.rank) == "table" then
            return CCSizeMake(self.bgSize.width-20, (itemCfg.rank[2] - itemCfg.rank[1] + 1) * itemHeight)
        end
        return  CCSizeMake(self.bgSize.width-20,itemHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = self.bgSize.width-20
        local itemHeight = G_getLS(140,164)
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
            cellHeight = (eRank - sRank + 1) * itemHeight

            for i=sRank,eRank do
                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("ac_cpem_bkg2.png",CCRect(25, 25, 5, 5),function () end)
                backSprie:setContentSize(CCSizeMake(cellWidth, itemHeight - 5))
                backSprie:setAnchorPoint(ccp(0.5,1))
                backSprie:setPosition(ccp(cellWidth/2,cellHeight - (i - sRank) * itemHeight))
                backSprie:setIsSallow(false)
                cell:addChild(backSprie)
                
                local personData = invaderVoApi:getPersonRankTbByRank(i)
                local pic
                local pic2 = {"",""}
                local uid = 0
                local uName = getlocal("email_zanwu")
                local score = 0--个人积分
                if personData then
                    if personData[1] then
                        uid = personData[1]
                    end
                    if personData[2] then
                        score = personData[2]
                    end
                    if uid and uid == playerVoApi:getUid() then
                        uName = playerVoApi:getPlayerName()
                        pic = playerVoApi:getPic()
                        pic2 = playerVoApi:getPicOther()
                    else
                        if personData[3] then
                            uName = personData[3]
                        end
                        if personData[4] and personData[4] ~= "" then
                            pic = personData[4]
                        end
                        if personData[5] and personData[5] ~= "" then
                            pic2[2] = personData[5]
                        end
                        if personData[6] and personData[6] ~= "" then
                            pic2[1] = personData[6]
                        end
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
                local rankTitleLb=GetTTFLabelWrap(getlocal("rank_reward_str",{i,uName}),G_t5,CCSizeMake(titleBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                rankTitleLb:setAnchorPoint(ccp(0,0.5))
                rankTitleLb:setPosition(ccp(10,backSprie:getContentSize().height - titleBg:getContentSize().height/2))
                backSprie:addChild(rankTitleLb)
                

                if pic then
                    local playerPic = playerVoApi:getPlayerPhotoSpGroup(pic,pic2,"Icon_BG.png",nil,uid)
                    playerPic:setAnchorPoint(ccp(0.5,0.5))
                    playerPic:setPosition(ccp(leftW/2,(backSprie:getContentSize().height-titleBg:getContentSize().height)/2))
                    backSprie:addChild(playerPic)
                end

                local scoreTitleLb=GetTTFLabelWrap(getlocal("serverwar_reward_desc2",{""}),G_subTitleSize,CCSizeMake(cellWidth-120-titleBg:getContentSize().width,0),kCCTextAlignmentRight,kCCVerticalTextAlignmentCenter)
                scoreTitleLb:setAnchorPoint(ccp(1,0.5))
                scoreTitleLb:setPosition(ccp(cellWidth-120,rankTitleLb:getPositionY()))
                backSprie:addChild(scoreTitleLb)
                scoreTitleLb:setColor(G_subTitleColor)

                local scoreLb=GetTTFLabel(FormatNumber(score),G_t5)
                scoreLb:setAnchorPoint(ccp(0,0.5))
                scoreLb:setPosition(ccp(cellWidth-120,rankTitleLb:getPositionY()))
                backSprie:addChild(scoreLb)
                 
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
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function invaderDialogTab3:dispose()

    if self.bgLayer~=nil then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.bgSize = nil
    self.layerNum = nil
    self.isMoved = nil
    self.tv = nil
    self = nil
end


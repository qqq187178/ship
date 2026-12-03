acMidAutumnRank={}

function acMidAutumnRank:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    self.tv=nil
    self.bgLayer=nil
    
    self.layerNum=nil
    self.lowFightLabel=nil
    self.parent=nil
    self.noRankLb=nil
    self.rankList=nil
    self.cellNum=0
    self.isEnd=false
    self.blessPointLb=nil
    self.myRankLb=nil
    
    return nc
end

function acMidAutumnRank:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.rankList=acMidAutumnVoApi:getRankList()
    self.cellNum=SizeOfTable(self.rankList)
    self.isEnd=acMidAutumnVoApi:acIsStop()

    self:tick()
    self:initTitleAndBtn()
    self:initTableView()

    local function click(hd,fn,idx)
    end
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png",CCRect(50,50,1,1),click)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-465))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0,0))
    tvBg:setPosition(ccp(25,110))
    self.bgLayer:addChild(tvBg)

    self.noRankLb=GetTTFLabelWrap(getlocal("activity_fightRanknew_no_rank"),25,CCSizeMake(self.bgLayer:getContentSize().width-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noRankLb:setAnchorPoint(ccp(0.5,0.5))
    self.noRankLb:setPosition(tvBg:getContentSize().width/2,tvBg:getContentSize().height/2)
    tvBg:addChild(self.noRankLb,1)
    self.noRankLb:setColor(G_ColorGray)

    local blessPointStr=getlocal("bless_point").."："..acMidAutumnVoApi:getBlessPoint()
    local blessPointLb=GetTTFLabelWrap(blessPointStr,25,CCSize(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    blessPointLb:setAnchorPoint(ccp(0,0))
    blessPointLb:setPosition(40,40)
    self.bgLayer:addChild(blessPointLb)
    self.blessPointLb=blessPointLb

    local promptLb=GetTTFLabelWrap(getlocal("rankin_prompt",{acMidAutumnVoApi:getRankLimit()}),25,CCSize(G_VisibleSizeWidth-50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    promptLb:setAnchorPoint(ccp(0,1))
    promptLb:setPosition(30,G_VisibleSizeHeight-320)
    promptLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(promptLb)

    self:refreshMyRank()
    
    return self.bgLayer
end

function acMidAutumnRank:initTableView()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-520),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(25,120))
    self.bgLayer:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acMidAutumnRank:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.cellNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_VisibleSizeWidth-50,76)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local cellWidth=G_VisibleSizeWidth-50
        local cellHeight=76
        local rank
        local name
        local value
        local rankData=self.rankList[idx+1]
        if rankData then
            rank=idx+1
            name=rankData[2] or ""
            value=rankData[3] or 0
        end
        
        if rank and name and value then
            local height=40
            local w=(G_VisibleSizeWidth-60)/3
            local function getX(index)
                return -5+w*index+w/2
            end
            local capInSet = CCRect(40, 40, 10, 10);
            local capInSetNew=CCRect(20, 20, 10, 10)
            local widthSpace=50
            local backSprie
            local function cellClick1(hd,fn,idx)
            end
            if idx+1==1 then
                backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("rank1ItemBg.png",capInSetNew,cellClick1)
            elseif idx+1==2 then
                backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("rank2ItemBg.png",capInSetNew,cellClick1)
            elseif idx+1==3 then
                backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("rank3ItemBg.png",capInSetNew,cellClick1)
            else
                backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("RankItemBg.png",capInSet,cellClick1)
            end
            backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-58,76))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
            backSprie:setIsSallow(false)
            backSprie:setTouchPriority(-42)
            cell:addChild(backSprie,1)

            local height=backSprie:getContentSize().height/2
            local rankSp
            if tonumber(rank)==1 then
                rankSp=CCSprite:createWithSpriteFrameName("top1.png")
            elseif tonumber(rank)==2 then
                rankSp=CCSprite:createWithSpriteFrameName("top2.png")
            elseif tonumber(rank)==3 then
                rankSp=CCSprite:createWithSpriteFrameName("top3.png")
            end
            if rankSp then
                rankSp:setAnchorPoint(ccp(0.5,0.5))
                rankSp:setPosition(ccp(getX(0),height))
                cell:addChild(rankSp,3)
            else
                local rankLabel=GetTTFLabel(idx+1,25)
                rankLabel:setAnchorPoint(ccp(0.5,0.5))
                rankLabel:setPosition(getX(0),height)
                cell:addChild(rankLabel,2)
            end
          
            local playerNameLabel=GetTTFLabelWrap(name,25,CCSizeMake(175,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            playerNameLabel:setAnchorPoint(ccp(0.5,0.5))
            playerNameLabel:setPosition(getX(1),height)
            cell:addChild(playerNameLabel,2)
            
            local valueLabel=GetTTFLabel(FormatNumber(value),25)
            valueLabel:setAnchorPoint(ccp(0.5,0.5))
            valueLabel:setPosition(getX(2),height)
            cell:addChild(valueLabel,2)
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

function acMidAutumnRank:tick()
    local isEnd=acMidAutumnVoApi:acIsStop()
    if isEnd~=self.isEnd and isEnd==true then
        self.isEnd=isEnd
        local canReward=acMidAutumnVoApi:canRankReward()
        if canReward==true then
            if self.rewardBtn then
                self.rewardBtn:setEnabled(true)
            end
        end
    end
end

--用户处理特殊需求,没有可以不写此方法
function acMidAutumnRank:initTitleAndBtn()
    local rect=CCRect(0, 0, 50, 50)
    local capInSet=CCRect(60, 20, 1, 1)
    local function touch(hd,fn,idx)

    end

    local height=380
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("allianceHeaderBg.png",capInSet,touch)
    backSprie:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70,38))
    backSprie:ignoreAnchorPointForPosition(false)
    backSprie:setAnchorPoint(ccp(0.5,0.5))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
    backSprie:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-height))
    self.bgLayer:addChild(backSprie,1)

    local w=(G_VisibleSizeWidth-60)/3
    local function getX(index)
        return 20+w*index+w/2-35
    end

    local height=G_VisibleSizeHeight-230
    local lbSize=22
    local widthSpace=80
    local color=G_ColorGreen
    local rankLabel=GetTTFLabel(getlocal("alliance_scene_rank_title"),lbSize)
    rankLabel:setPosition(getX(0),backSprie:getContentSize().height/2)
    backSprie:addChild(rankLabel,1)
    rankLabel:setColor(color)
  
    local playerNameLabel=GetTTFLabel(getlocal("playerName"),lbSize)
    playerNameLabel:setPosition(getX(1),backSprie:getContentSize().height/2)
    backSprie:addChild(playerNameLabel,1)
    playerNameLabel:setColor(color)
    
    local valueLabel=GetTTFLabel(getlocal("bless_point"),lbSize)
    valueLabel:setPosition(getX(2),backSprie:getContentSize().height/2)
    backSprie:addChild(valueLabel,1)
    valueLabel:setColor(color)

    local rewardLb=GetTTFLabel(getlocal("award"),lbSize)
    rewardLb:setPosition(getX(3),backSprie:getContentSize().height/2)
    backSprie:addChild(rewardLb,1)
    rewardLb:setColor(color)

    local function rewardHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local canReward,status,rank=acMidAutumnVoApi:canRankReward()
        if canReward==true then
            local function callback()
                if self.rewardBtn then
                    self.rewardBtn:setEnabled(false)
                    tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
                end
                --前三名领取奖励发送系统公告
                if rank<=3 then
                    acMidAutumnVoApi:sendRewardNotice(rank)
                end
            end
            acMidAutumnVoApi:midAutumnRequest(6,rank,callback)
        end
    end
    self.rewardBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",rewardHandler,nil,getlocal("newGiftsReward"),25,11)
    local rewardMenu=CCMenu:createWithItem(self.rewardBtn)
    rewardMenu:setPosition(ccp(self.bgLayer:getContentSize().width/2+140,67))
    rewardMenu:setTouchPriority(-(self.layerNum-1)*20-4) 
    self.bgLayer:addChild(rewardMenu,1)

    local canReward,status=acMidAutumnVoApi:canRankReward()
    if canReward==true then
    else
        self.rewardBtn:setEnabled(false)
        if status==2 then
            tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
        end
    end
end

function acMidAutumnRank:refresh()
    if self.rewardBtn then
        local canReward,status=acMidAutumnVoApi:canRankReward()
        if canReward==true then
            self.rewardBtn:setEnabled(true)
            tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("newGiftsReward"))
        else
            self.rewardBtn:setEnabled(false)
            if status==2 then
                tolua.cast(self.rewardBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_hadReward"))
            end
        end
    end
end

function acMidAutumnRank:refreshMyRank()
    if self.myRankLb then
        self.myRankLb:removeFromParentAndCleanup(true)
        self.myRankLb=nil
    end
    if self.blessPointLb then
        local colorTab={G_ColorYellowPro,G_ColorRed}
        local myPoint=acMidAutumnVoApi:getBlessPoint()
        local rankLimit=acMidAutumnVoApi:getRankLimit()        
        if tonumber(myPoint)>=tonumber(rankLimit) then
            colorTab={G_ColorYellowPro,G_ColorYellowPro}
        end
        local myRankStr=getlocal("shanBattle_myRank",{"<raycolor>"..acMidAutumnVoApi:getSelfRank().."<raycolor>"})
        local myRankLb,lbHeight=G_getRichTextLabel(myRankStr,colorTab,25,G_VisibleSizeWidth-300,kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,0,true)
        myRankLb:setAnchorPoint(ccp(0,0))
        myRankLb:setPosition(40,self.blessPointLb:getPositionY()-30)
        self.bgLayer:addChild(myRankLb)
        self.myRankLb=myRankLb
        if G_isShowRichLabel()==false then
            myRankLb:setColor(G_ColorYellowPro)
        end
    end
end

function acMidAutumnRank:updateUI()
    if self then
        self:refresh()
        if self.tv then
            self.rankList=acMidAutumnVoApi:getRankList()
            self.cellNum=SizeOfTable(self.rankList)
            self.tv:reloadData()
        end
        if self.noRankLb then
            local rankList=acMidAutumnVoApi:getRankList()
            if rankList and SizeOfTable(rankList)>0 then
                self.noRankLb:setVisible(false)
            else
                self.noRankLb:setVisible(true)
            end
        end
        if self.blessPointLb and self.myRankLb then
            local blessPointStr=getlocal("bless_point").."："..acMidAutumnVoApi:getBlessPoint()
            self.blessPointLb:setString(blessPointStr)
            self:refreshMyRank()
        end
    end
end

function acMidAutumnRank:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.tv=nil
    self.layerNum=nil
    self.lowFightLabel=nil
    self.parent=nil
    self.noRankLb=nil
    self.rankList=nil
    self.cellNum=0
    self.blessPointLb=nil
    self.myRankLb=nil
    self=nil
end

dimensionalWarInforTab2={}

function dimensionalWarInforTab2:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function dimensionalWarInforTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function dimensionalWarInforTab2:initTableView()
    local backBgHeight=150
    local function touch1()
    end
    local capInSet = CCRect(65, 25, 1, 1);
    local backBg=LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",capInSet,touch1)
    backBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-40,backBgHeight))
    backBg:ignoreAnchorPointForPosition(false)
    backBg:setAnchorPoint(ccp(0.5,1))
    backBg:setIsSallow(true)
    backBg:setTouchPriority(-(self.layerNum-1)*20-4)
    backBg:setPosition(ccp(self.bgLayer:getContentSize().width/2,self.bgLayer:getContentSize().height-160))
    self.bgLayer:addChild(backBg,1)

    local iiSize=100
    local icon=CCSprite:createWithSpriteFrameName("RegionalWarRankIcon.png")
    icon:setPosition(30+iiSize/2,backBgHeight/2)
    icon:setScale(1.2)
    backBg:addChild(icon)

    local descLbHeight=0
    local descStr=getlocal("dimensionalWar_rank_reward_desc")
    local rewardDescLb1=GetTTFLabelWrap(descStr,G_t5,CCSizeMake(backBg:getContentSize().width-180,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    rewardDescLb1:setAnchorPoint(ccp(0,0.5))
    rewardDescLb1:setPosition(ccp(150,backBg:getContentSize().height/2))
    backBg:addChild(rewardDescLb1,1)
    descLbHeight=descLbHeight+rewardDescLb1:getContentSize().height+30
    
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-40,self.bgLayer:getContentSize().height-130-80-backBg:getContentSize().height),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(20,40))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function dimensionalWarInforTab2:eventHandler(handler,fn,idx,cel)
    local rankRewardCfg=dimensionalWarVoApi:getPRankR()
    if fn=="numberOfCellsInTableView" then
        local num=SizeOfTable(rankRewardCfg)
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(G_VisibleSizeWidth-40,200)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rCfg=rankRewardCfg[idx+1]

        local range
        local pic
        local titleStr=""
        local dayNum=0
        local rewardTb={}
        if rCfg then
            range=rCfg.range
            if rCfg.icon then
                pic=rCfg.icon
            end

            if rCfg.reward then
                rewardTb=FormatItem(rCfg.reward)
            end
        end
        if sCfg and sCfg.reward then
            rewardTb=FormatItem(sCfg.reward)
        end

        local cellWidth=G_VisibleSizeWidth-40
        local cellHeight=200
        local scaleY=0.65
        local capInSet = CCRect(20, 20, 10, 10)
        local function touch()
        end
        local headBg = LuaCCSprite:createWithSpriteFrameName("dwInfoTitleBg.png",touch)
        headBg:setAnchorPoint(ccp(0.5,1))
        headBg:setIsSallow(false)
        headBg:setTouchPriority(-(self.layerNum-1)*20-2)
        headBg:setPosition(ccp(cellWidth/2,cellHeight))
        cell:addChild(headBg,1)

        local rankIcon
        local rankScale=0.8
        if pic then
            rankIcon=CCSprite:createWithSpriteFrameName(pic)
            rankIcon:setAnchorPoint(ccp(0.5,0.5))
            rankIcon:setPosition(ccp(50,headBg:getContentSize().height/2))
            headBg:addChild(rankIcon,1)
        end

        local rankStr=""

        if range and range[1] then
            local minRank=range[1]
            if range[2] then
                local maxRank=range[2]
                if minRank==maxRank then
                    rankStr=getlocal("dimensionalWar_survive",{minRank})
                else
                    rankStr=getlocal("dimensionalWar_survive",{minRank.."-"..maxRank})
                end
            else
                rankStr=getlocal("dimensionalWar_survive",{minRank})
            end
        end
        local rankLb=GetTTFLabelWrap(rankStr,G_t4,CCSizeMake(cellWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        rankLb:setAnchorPoint(ccp(0.5,0.5))
        rankLb:setPosition(getCenterPoint(headBg))
        headBg:addChild(rankLb,1)
        -- rankLb:setColor(G_ColorYellowPro)

        local backHeight=cellHeight-headBg:getContentSize().height*scaleY
        if rewardTb and SizeOfTable(rewardTb)>0 then
            local iconSize=100
            for k,v in pairs(rewardTb) do
                local function callback11()
                    if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                        return true
                    end
                end
                local icon,scale=G_getItemIcon(v,iconSize,true,self.layerNum,callback11)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                icon:setPosition(iconSize/2+50+(iconSize+20)*(k-1),backHeight/2)
                cell:addChild(icon,1)

                local numStr="x"..FormatNumber(v.num)
                local numLb=GetTTFLabel(numStr,G_t11)
                numLb:setAnchorPoint(ccp(1,0))
                numLb:setPosition(ccp(icon:getContentSize().width-5,5))
                numLb:setScale(1/scale)
                icon:addChild(numLb,1)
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

function dimensionalWarInforTab2:tick()

end

function dimensionalWarInforTab2:dispose()
    self.bgLayer=nil
    self.layerNum=nil
end
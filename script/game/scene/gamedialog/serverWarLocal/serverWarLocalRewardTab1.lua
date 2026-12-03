serverWarLocalRewardTab1={}
function serverWarLocalRewardTab1:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	self.cellWidth=G_VisibleSizeWidth-60
	self.cellHeight=150
	return nc
end

function serverWarLocalRewardTab1:init(layerNum,parent)
	self.layerNum=layerNum
	self.parent=parent
	self.bgLayer=CCLayer:create()
	self:initLayer()
	return self.bgLayer
end

function serverWarLocalRewardTab1:initLayer()
    local descStr=getlocal("serverWarLocal_reward_desc")
    -- descStr="啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊啊"
    local descLb=GetTTFLabelWrap(descStr,25,CCSizeMake(G_VisibleSizeWidth-80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5,0.5))
    descLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-200))
    descLb:setColor(G_ColorServerLocalBlue)
    self.bgLayer:addChild(descLb)

	local function callback(...)
		return self:eventHandler(...)
	end
	local hd=LuaEventHandler:createHandler(callback)
	self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,G_VisibleSizeHeight-220-50),nil)
	self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
	self.tv:setPosition(30,40)
	self.bgLayer:addChild(self.tv)
	self.tv:setMaxDisToBottomOrTop(80)
	return self.bgLayer
end

function serverWarLocalRewardTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local rankRewardCfg=serverWarLocalCfg.AllianceReward
        local num=SizeOfTable(rankRewardCfg)
        return num
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize = CCSizeMake(self.cellWidth,self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rCfg=serverWarLocalCfg.AllianceReward[idx+1]

        local range
        local pic
        local titleStr=""
        local dayNum=0
        local rewardTb={}
        local point=0
        if rCfg then
            range=rCfg.range
            if rCfg.icon then
                pic=rCfg.icon
            end
            if rCfg.title then
                titleStr=getlocal(rCfg.title)
            end
            if rCfg.lastTime and rCfg.lastTime[1] then
                dayNum=tonumber(rCfg.lastTime[1])
            end

            if rCfg.reward then
                rewardTb=FormatItem(rCfg.reward)
            end
            if rCfg.point then
                point=tonumber(rCfg.point)
            end
        end

        local cellWidth=self.cellWidth
        local cellHeight=self.cellHeight

        local scaleY=1
        local headBg=CCSprite:createWithSpriteFrameName("swl_header_bg.png")
        headBg:setAnchorPoint(ccp(0.5,1))
        headBg:setPosition(ccp(cellWidth/2,cellHeight-12))
        headBg:setScaleY(scaleY)
        cell:addChild(headBg,1)

        local rankIcon
        if pic then
            rankIcon=CCSprite:createWithSpriteFrameName(pic)
            rankIcon:setAnchorPoint(ccp(1,0.5))
            rankIcon:setPosition(ccp(45,headBg:getContentSize().height/2))
            headBg:addChild(rankIcon,1)
            rankIcon:setScaleY(1/scaleY)
        end

        local rankVo=nil

        local playerName=""
        if rankVo then
            playerName=rankVo.name or ""
        end
        local rankStr=""
        local playerStr=getlocal("local_war_feat_rank_name",{playerName})
        if idx>=0 and idx<=1 then
            if idx==0 then
                rankStr=getlocal("serverwar_first_reward")
            elseif idx==1 then
                rankStr=getlocal("serverwar_second_reward")
            end
            if rankVo and SizeOfTable(rankVo)>0 then
                rankStr=rankStr..playerStr
            end
        else
            if range and range[1] then
                local minRank=range[1]
                if range[2] then
                    local maxRank=range[2]
                    if minRank==maxRank then
                        rankStr=getlocal("serverwar_rank_reward",{minRank})
                    else
                        rankStr=getlocal("serverwar_rank_reward",{minRank.."-"..maxRank})
                    end
                else
                    rankStr=getlocal("serverwar_rank_reward",{minRank})
                end
            end
        end
        local rankLb=GetTTFLabelWrap(rankStr,25,CCSizeMake(cellWidth-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        rankLb:setAnchorPoint(ccp(0.5,0.5))
        rankLb:setPosition(getCenterPoint(headBg))
        headBg:addChild(rankLb,1)
        rankLb:setScaleY(1/scaleY)

        local backHeight=cellHeight-headBg:getContentSize().height*scaleY
        local pointStr=getlocal("serverwar_reward_desc2",{point})
        local pointLb=GetTTFLabelWrap(pointStr,25,CCSizeMake(headBg:getContentSize().width-80,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        pointLb:setAnchorPoint(ccp(0,0.5))
        pointLb:setPosition(ccp(50,backHeight/2-10))
        cell:addChild(pointLb,1)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end


function serverWarLocalRewardTab1:tick()

end

function serverWarLocalRewardTab1:dispose()
	self.bgLayer:removeFromParentAndCleanup(true)
	self.layerNum=nil
	self.bgLayer=nil
end

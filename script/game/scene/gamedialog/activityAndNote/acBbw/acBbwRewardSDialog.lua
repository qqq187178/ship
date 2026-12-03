--奖励预览小面板
acBbwRewardSDialog=smallDialog:new()
function acBbwRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acBbwRewardSDialog:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    self.bgSize=CCSizeMake(600,700)
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer=G_getNewDialogBg(self.bgSize,getlocal("ac_bbw_rewardView_title"),G_getLS(24,20),nil,self.layerNum,true,close)
    self.dialogLayer=CCLayer:create()

    self.bgLayer:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.dialogLayer:addChild(self.bgLayer,2)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    -- self.dialogLayer:setBSwallowsTouches(true)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function ()end)
    tvBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height - 50 - 20))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.bgSize.width*0.5, 10))
    self.bgLayer:addChild(tvBg)

    local tv
    local function checkTvScroll()
        if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
            return true
        end
        return false
    end
    
    local num = acBbwVoApi:getTaskListSize() 
    local titleH = 80
    local rewardH = 100
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return num
        elseif fn=="tableCellSizeForIndex" then
            local reward = acBbwVoApi:getTaskRewardCfgByIndex(idx+1)
            if reward and SizeOfTable(reward) > 0 then
                return  CCSizeMake(self.bgSize.width,titleH+math.ceil(SizeOfTable(reward)/2)*rewardH)
            end
            return  CCSizeMake(self.bgSize.width,titleH)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local cellH = titleH
            local reward,ticketNum = acBbwVoApi:getTaskRewardCfgByIndex(idx+1)
            local rewardNum = 0
            if reward and SizeOfTable(reward) > 0 then
                rewardNum = SizeOfTable(reward)
                cellH = cellH+math.ceil(rewardNum/2)*rewardH
            end
            if ticketNum == nil then
                ticketNum = 0
            end
            -- print("~~~~~~~~~~~rewardNum: ", rewardNum)
            -- G_dayin(reward)

            local lineY
            local ticketLb = GetTTFLabelWrap(getlocal("ac_bbw_reward_ticket",{ticketNum}),G_getLS(20,18),CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            lineY = cellH - titleH + ticketLb:getContentSize().height
            ticketLb:setAnchorPoint(ccp(0.5,1))
            ticketLb:setPosition(CCPointMake(self.bgSize.width*0.5,lineY))
            cell:addChild(ticketLb)
            ticketLb:setColor(G_weakWarningColor)

            local lineSp = CCSprite:createWithSpriteFrameName("common_line_2.png")
            lineSp:setAnchorPoint(ccp(0.5,0))
            lineSp:setPosition(ccp(self.bgSize.width*0.5,lineY))
            cell:addChild(lineSp)

            local titleLb = GetTTFLabelWrap(getlocal("ac_bbw_task"..(idx+1)),G_t4,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPosition(CCPointMake(self.bgSize.width*0.5,lineY + (cellH - lineY)*0.5))
            cell:addChild(titleLb)

            local posX,posY = 60,cellH - titleH - rewardH * 0.5
            for k,v in pairs(reward) do
                if v and v.name and v.num then
                    local icon,scale=G_getItemIcon(v,80,true,layerNum,checkTvScroll)
                    if icon then
                        icon:setAnchorPoint(ccp(0.5,0.5))
                        icon:setPosition(ccp(posX,posY))
                        icon:setTouchPriority(-(layerNum-1)*20-3)
                        cell:addChild(icon)
                    end

                    local nameLable = GetTTFLabelWrap(v.name,G_getLS(20,18),CCSize(self.bgSize.width * 0.5-120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                    nameLable:setAnchorPoint(ccp(0,1))
                    nameLable:setPosition(ccp(posX+50,posY+40))
                    cell:addChild(nameLable)

                    local numLable = GetTTFLabel("x"..v.num,G_getLS(20,18))
                    numLable:setAnchorPoint(ccp(0,0))
                    numLable:setPosition(ccp(posX+50,posY-40))
                    cell:addChild(numLable)

                    if posX == 60 then
                        posX = self.bgSize.width * 0.5 + 50
                    else
                        posX = 60
                        posY = posY - rewardH
                    end
                end
            end

            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then

        end
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvBg:getContentSize().width,tvBg:getContentSize().height-10),nil)
    tv:setTableViewTouchPriority(-(layerNum-1)*20-4)
    tv:setPosition(ccp(0,5))
    tvBg:addChild(tv)
    tv:setMaxDisToBottomOrTop(80)



    --以下代码处理上下遮挡层
    local function forbidClick()
        
    end
    local topforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    topforbidSp:setTouchPriority(-(layerNum-1)*20-5)

    local bottomforbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),forbidClick)
    bottomforbidSp:setTouchPriority(-(layerNum-1)*20-5)

    local tvY=tvBg:getPositionY()
    local topHeight=self.bgSize.height-tvY-tvBg:getContentSize().height

    topforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,(G_VisibleSizeHeight-self.bgSize.height)/2+topHeight))
    topforbidSp:setAnchorPoint(ccp(0,1))
    topforbidSp:setPosition(0,G_VisibleSizeHeight)
    self.dialogLayer:addChild(topforbidSp,3)

    bottomforbidSp:setContentSize(CCSize(G_VisibleSizeWidth,(G_VisibleSizeHeight- self.bgSize.height)/2 + tvY))
    bottomforbidSp:setAnchorPoint(ccp(0,0))
    bottomforbidSp:setPosition(0,0)
    self.dialogLayer:addChild(bottomforbidSp,4)
    -- topforbidSp:setOpacity(100)
    -- bottomforbidSp:setOpacity(100)
    topforbidSp:setVisible(false)
    bottomforbidSp:setVisible(false)
    --以上代码处理上下遮挡层

    self:show() 
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(0,0,10,10),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,self.layerNum)
    return self.dialogLayer
end

function acBbwRewardSDialog:dispose()
    self = nil
end
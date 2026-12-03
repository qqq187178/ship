--指挥官勋章副本奖励掉落界面
medalFuBenRewardSDialog=smallDialog:new()

function medalFuBenRewardSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.showReward = nil
    self.cellHTb = {}
    self.singleNum = 5
    self.lineH = 120
    return nc
end

--章节索引chapterIndex 所选关 challengeIndex 副本类型  0 普通 1 活动
function medalFuBenRewardSDialog:init(chapterIndex,challengeIndex,fubenType,layerNum)
    self.showReward =  medalVoApi:getFubenCfgRewardTb(chapterIndex,fubenType)
    self.layerNum=layerNum

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,700
    self.bgSize=CCSizeMake(bgWidth,bgHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()


    local function touchDialog()
      
    end
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    self:userHandler()

    local nameLb=GetTTFLabelWrap(getlocal("medal_fuben_reward"),G_t2,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(nameLb)
    nameLb:setPosition(self.bgSize.width/2,self.bgSize.height-23)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    local tvHeight = bgHeight - 66
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight))
    tvBg:setPosition(ccp(bgWidth/2,20))
    self.bgLayer:addChild(tvBg)
    tvBg:setOpacity(120)
    
    local function tvCallBack(...)
        return self:tvEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,20))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    if challengeIndex and self.cellHTb then
        local initAddY = 0,0
        local len = SizeOfTable(self.cellHTb)
        if len > 0 then
            for i=1,len do
                if challengeIndex > i then
                    initAddY = initAddY + self.cellHTb[i]
                else
                    break
                end
            end
        end
        if initAddY > 0 then
            local recordPoint=self.tv:getRecordPoint()
            recordPoint.y = recordPoint.y + initAddY
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end

    local function touchLuaSpr()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)
    
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
    return self.dialogLayer
end

function medalFuBenRewardSDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.showReward then
            return SizeOfTable(self.showReward)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local rewardTb = self.showReward[idx+1]
        local cellH = 0
        if rewardTb and SizeOfTable(rewardTb) > 0 then
            local lines = math.ceil(SizeOfTable(rewardTb)/self.singleNum)
            cellH = self.lineH*lines+47
        end
        self.cellHTb[idx+1] = cellH
        return  CCSizeMake(self.bgLayer:getContentSize().width,cellH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local rewardTb = self.showReward[idx+1]
        if rewardTb and SizeOfTable(rewardTb) > 0 then
            local len = SizeOfTable(rewardTb)
            local lines = math.ceil(len/self.singleNum)
            local cellH = self.lineH * lines+47
            --背景
            local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
            contentBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-4,cellH))
            contentBg:setAnchorPoint(ccp(0.5,1))
            contentBg:setPosition(self.bgLayer:getContentSize().width/2,cellH)
            cell:addChild(contentBg)

            local titleBg=CCSprite:createWithSpriteFrameName("acc_yellow_light_bg.png")
            titleBg:setAnchorPoint(ccp(0.5,1))
            titleBg:setPosition(contentBg:getContentSize().width/2,contentBg:getContentSize().height)
            contentBg:addChild(titleBg)

            local indexLb = GetTTFLabel(getlocal("check_point_title",{idx+1}),G_t11)
            indexLb:setAnchorPoint(ccp(0.5,0.5))
            indexLb:setPosition(titleBg:getContentSize().width/2,titleBg:getContentSize().height/2+5)
            titleBg:addChild(indexLb)

            local startX,startY = (self.bgLayer:getContentSize().width - 110 * math.min(self.singleNum,len))/2 + 55,cellH - 47 - self.lineH/2
            local iconX,iconY = startX,startY
            for i=1,len do
                local rewardIcon = G_getItemIcon(rewardTb[i],80,true,self.layerNum,nil,nil,nil,nil,nil,true)
                rewardIcon:setPosition(ccp(iconX,iconY))
                cell:addChild(rewardIcon)
                rewardIcon:setTouchPriority(-(self.layerNum-1)*20-2)

                if i % self.singleNum == 0 then
                    iconX = startX
                    iconY = iconY - self.lineH
                else
                    iconX = iconX + 110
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

function medalFuBenRewardSDialog:dispose()
    self.showReward = nil
    self.cellHTb = nil
    self.tv=nil
    self.singleNum = nil
    self.lineH = nil
end



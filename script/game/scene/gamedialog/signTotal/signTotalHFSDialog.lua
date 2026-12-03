--累计签到合服奖励
signTotalHFSDialog=smallDialog:new()

function signTotalHFSDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.rewardTb = nil
    self.singleNum = 4
    self.lineH = 120
    return nc
end

function signTotalHFSDialog:init(layerNum)
    self.layerNum=layerNum

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,400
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

    local nameLb=GetTTFLabelWrap(getlocal("signTotal_hefuReward"),G_t2,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,2)

    self.rewardTb = FormatItem(signTotalVoApi:getHeFuRewardCfg(),nil,true)
    -- 领取奖励
    local function sureHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 领取奖励回调
        local function getRewardCallBack()
            self:close()
        end
        signTotalVoApi:getHeFuReward(getRewardCallBack)
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,getlocal("newGiftsReward"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(bgWidth/2,50))
    sureMenu:setTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(sureMenu)

    local tvHeight = bgHeight - 146
    local tvBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setContentSize(CCSizeMake(bgWidth-4,tvHeight))
    tvBg:setPosition(ccp(bgWidth/2,100))
    self.bgLayer:addChild(tvBg)
    tvBg:setOpacity(120)
    
    local function tvCallBack(...)
        return self:tvEventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(tvCallBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(bgWidth,tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
    self.tv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)


    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(bgWidth,(G_VisibleSizeHeight - bgHeight)/2 + bgHeight-46))
    topForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 4)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(bgWidth/2,bgHeight - 46)
    topForbidSp:setVisible(false)
    -- topForbidSp:setOpacity(100)
    self.bgLayer:addChild(topForbidSp)

    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(bgWidth,(G_VisibleSizeHeight - bgHeight)/2+100))
    bottomForbidSp:setTouchPriority(-(layerNum - 1) * 20 - 4)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(bgWidth/2,100)
    bottomForbidSp:setVisible(false)
    -- bottomForbidSp:setOpacity(100)
    self.bgLayer:addChild(bottomForbidSp)

    local function touchLuaSpr()
        -- if self.isTouch~=nil then
        --     PlayEffect(audioCfg.mouseClick)
        --     self:close()
        -- end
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

function signTotalHFSDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.rewardTb then
            return math.ceil(SizeOfTable(self.rewardTb)/self.singleNum)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgSize.width,self.lineH)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local spaceW = (self.bgSize.width - 80)/self.singleNum
        local iconX,iconY = 40 + spaceW*0.5, self.lineH * 0.5
        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        local reIndex
        local reward 
        for i=1,self.singleNum do
            reIndex = idx * self.singleNum + i
            if reIndex <= SizeOfTable(self.rewardTb) then
                reward = self.rewardTb[reIndex]
                if reward then
                    local rewardSp,scale=G_getItemIcon(reward,80,true,self.layerNum,checkTvScroll,nil,nil,nil,nil,true)
                    rewardSp:setAnchorPoint(ccp(0.5,0.5))
                    rewardSp:setPosition(ccp(iconX,iconY))
                    cell:addChild(rewardSp)
                    rewardSp:setTouchPriority(-(self.layerNum-1)*20-2)
                    iconX = iconX + spaceW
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

function signTotalHFSDialog:dispose()
    self.rewardTb = nil
    self.tv=nil
    self.singleNum = nil
    self.lineH = nil
end



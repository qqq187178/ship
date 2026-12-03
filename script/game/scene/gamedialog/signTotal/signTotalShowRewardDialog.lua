--累计签到奖励展示
signTotalShowRewardDialog=smallDialog:new()

function signTotalShowRewardDialog:new(bigIndex,callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.bigIndex = bigIndex
    self.rewardTb = nil
    self.clickCallBack = callBack
    self.singleNum = 4
    self.lineH = 120
    return nc
end

function signTotalShowRewardDialog:init(layerNum,descStr,btnStr)
    self.layerNum=layerNum

    local function touchHandler()
    
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHandler)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg

    local bgWidth,bgHeight=550,560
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

    local nameLb=GetTTFLabelWrap(getlocal("ac_jjhd_award"),G_t2,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(nameLb)
    nameLb:setPosition(self.bgSize.width/2,self.bgSize.height-23)
    
    local bigCfg = signTotalVoApi:getBigRewardCfgByIndex(self.bigIndex)
    self.rewardTb = FormatItem(bigCfg.r)

    local descLb = GetTTFLabelWrap(getlocal("signTotal_bigRewardTip",{bigCfg.daysNeed}),G_t5,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    descLb:setAnchorPoint(ccp(0,1))
    descLb:setPosition(ccp(20,bgHeight - 55))
    self.bgLayer:addChild(descLb)
    descLb:setColor(G_ColorYellow2)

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
    
    local btnStr = getlocal("ok")
    if signTotalVoApi:checkIfGetBigReward(self.bigIndex) == false and  signTotalVoApi:checkIfCanGetBigReward(self.bigIndex) == true then
        btnStr = getlocal("daily_scene_get")
    end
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
        if self.clickCallBack then
            self.clickCallBack(self.bigIndex)
        end
    end
    local sureItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",sureHandler,1,btnStr,G_t8)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(bgWidth/2,50))
    sureMenu:setTouchPriority(-(layerNum-1)*20-5)
    self.bgLayer:addChild(sureMenu)

    local tvHeight = bgHeight - 150
    if descLb then
        tvHeight = tvHeight - descLb:getContentSize().height - 14
    end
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

function signTotalShowRewardDialog:tvEventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.rewardTb then
            return SizeOfTable(self.rewardTb)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.bgSize.width,100)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function checkTvScroll()
            if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                return true
            end
            return false
        end
        local iconX,iconY = 40,50
        local v = self.rewardTb[idx + 1]
        if v and v.pic and v.name and v.num then 
            local icon = G_getItemIcon(v,80,true,self.layerNum + 1,checkTvScroll,nil,nil,nil,nil,nil,80)
            icon:setAnchorPoint(ccp(0,0.5))
            icon:setPosition(ccp(iconX,iconY))
            cell:addChild(icon)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)

            local nameLable = GetTTFLabel(v.name,G_t5)
            nameLable:setAnchorPoint(ccp(0,0.5))
            nameLable:setPosition(ccp(iconX+90,iconY + 20))
            cell:addChild(nameLable)

            local numStr
            if type(v.num) == "number" then
              numStr = " x "..v.num
            elseif type(v.num) == "string" then
              numStr = v.num
            end
            local numLable = GetTTFLabel(numStr,G_t5)
            numLable:setAnchorPoint(ccp(0,0.5))
            numLable:setPosition(ccp(iconX+90,iconY - 20))
            cell:addChild(numLable)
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

function signTotalShowRewardDialog:dispose()
    self.bigIndex = nil
    self.rewardTb = nil
    self.clickCallBack = nil
    self.tv=nil
    self.singleNum = nil
    self.lineH = nil
end



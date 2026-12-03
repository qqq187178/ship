-- 联合军演 每日任务小面板
unionDrillTaskSD=smallDialog:new()

function unionDrillTaskSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
    return nc
end

function unionDrillTaskSD:init(layerNum,initData)
    self.layerNum=layerNum
    self.isTouch=false
    self.isUseAmi=true

    if initData then
        self.taskData = initData.task
    end

    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),touchHander)
    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer=dialogBg
    self.bgSize=CCSizeMake(550,700)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    self:show()

    -- 背景遮罩
    local function touchLuaSpr()
        self:close()  
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1);
    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))

    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)

    local topDescLb = GetTTFLabelWrap(getlocal("unionDrill_taskDesc"),G_t15,CCSizeMake(self.bgSize.width-40,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0.5,1))
    topDescLb:setPosition(self.bgSize.width/2,self.bgSize.height-80)
    self.bgLayer:addChild(topDescLb)

    local blackBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    blackBg:setContentSize(CCSizeMake(self.bgSize.width-4,self.bgSize.height-150))
    blackBg:setAnchorPoint(ccp(0.5,1))
    blackBg:setPosition(self.bgSize.width/2,self.bgSize.height-140)
    self.bgLayer:addChild(blackBg)

    self.taskList = unionDrillCfg.fight
    self.taskNum = SizeOfTable(self.taskList)

    self.cellWidth = blackBg:getContentSize().width-10
    self.cellHeight = 160
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.cellWidth,blackBg:getContentSize().height-20),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(5,10))
    blackBg:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(50)

    local titleFontSize,titleFontColor = 26,ccc3(183,247,255)

    local titleLb=GetTTFLabel(getlocal("unionDrill_task"),G_t4)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    dialogBg:addChild(titleLb)

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end

function unionDrillTaskSD:refreshTv()
    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function unionDrillTaskSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.taskNum
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth,self.cellHeight)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellIdx = idx+1
        local cellData = self.taskList[cellIdx]

        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2),function()end)
        backSprie:setContentSize(CCSizeMake(self.cellWidth-5,self.cellHeight-8))
        backSprie:setAnchorPoint(ccp(0.5,0.5))
        backSprie:setPosition(self.cellWidth/2,self.cellHeight/2)
        backSprie:setOpacity(0)
        cell:addChild(backSprie)

        local bgWidth = backSprie:getContentSize().width
        local bgHeight = backSprie:getContentSize().height

        local diffBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
        diffBg:setAnchorPoint(ccp(0.5,1))
        diffBg:setPosition(bgWidth/2,bgHeight-5)
        backSprie:addChild(diffBg)

        local diffSp = CCSprite:createWithSpriteFrameName("unionDrill_taskDiff"..cellIdx..".png")
        diffSp:setAnchorPoint(ccp(0,0.5))
        diffSp:setPosition(0,diffBg:getContentSize().height/2)
        diffSp:setScale(0.73)
        diffBg:addChild(diffSp,1)

        local diffLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_diff")..getlocal("unionDrill_diff"..cellIdx),G_t4,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        diffLb:setAnchorPoint(ccp(0,0.5))
        diffLb:setPosition(G_getLS(140,75),diffSp:getPositionY())
        diffLb:setColor(G_tenderPropColor[cellIdx])
        diffBg:addChild(diffLb)

        local reward = cellData.scoreGet
        reward = FormatItem(reward)
        local posXTb = G_getIconSequencePosx(1,120,60,#reward)
        local posY = (bgHeight-diffBg:getContentSize().height-15)/2
        local iw = 65
        local bw = 75
        if #reward>1 then
            iw = 50
            bw = 55
            posXTb = G_getIconSequencePosx(1,60,30,#reward)
        end
        for k,v in pairs(reward) do
            local iconSp = G_getItemIcon(v,iw,true,self.layerNum+1,nil,nil,nil,nil,nil,true,bw)
            iconSp:setAnchorPoint(ccp(0,0.5))
            iconSp:setPosition(posXTb[k],posY)
            iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
            backSprie:addChild(iconSp)
        end

        local diffUnlock,unlockStr = unionDrillVoApi:checkDiffUnlock(cellIdx)
        if diffUnlock==false then
            local lockSp = CCSprite:createWithSpriteFrameName("seMaster_lock.png")
            lockSp:setAnchorPoint(ccp(1,0.5))
            lockSp:setPosition(diffBg:getContentSize().width-20,diffBg:getContentSize().height/2)
            diffBg:addChild(lockSp,1)

            local lockLb = GetTTFLabelWrap(unlockStr,G_t5,CCSizeMake(360,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            lockLb:setAnchorPoint(ccp(1,0.5))
            lockLb:setPosition(bgWidth-25,posY)
            lockLb:setColor(G_ColorRedFlower)
            backSprie:addChild(lockLb)
        else
            local taskStatus = self.taskData[cellIdx] or 0
            local btnStr = getlocal("local_war_incomplete")
            if taskStatus==1 then
                btnStr = getlocal("unionDrill_taskStatus")
            else
                if unionDrillVoApi:getUnlockFubenDiff() == nil or unionDrillVoApi:getUnlockFubenDiff() < cellIdx then
                    btnStr = getlocal("unionDrill_task_status2")
                end
            end
            local statusLb = GetTTFLabelWrap(btnStr,G_t5,CCSizeMake(100,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            statusLb:setAnchorPoint(ccp(0.5,0.5))
            statusLb:setPosition(bgWidth-50,posY)
            backSprie:addChild(statusLb)

            local descLb = GetTTFLabelWrap(getlocal("unionDrill_taskDesc1"),G_t5,CCSizeMake(275,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(1,0.5))
            descLb:setPosition(statusLb:getPositionX()-60,posY)
            backSprie:addChild(descLb)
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


function unionDrillTaskSD:dispose()

    self.bgLayer = nil
    self = nil

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end

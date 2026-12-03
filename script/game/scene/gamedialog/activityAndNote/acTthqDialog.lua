-- 四周年 天天欢庆
acTthqDialog=smallDialog:new()

function acTthqDialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 605
    nc.dialogHeight = 830
    nc.initData = data

    require "luascript/script/config/gameconfig/tthqCfg"
    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    G_addFlickerPlist()

    return nc
end

function acTthqDialog:init(layerNum,parent)

    self.layerNum=layerNum
    self.parent = parent
    self.isUseMoveAmi = true
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_panel.png",CCRect(304, 80,2,1),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("newYear_close.png","newYear_close.png","newYear_close.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5,0.5))
    closeBtnItem:setPosition(self.dialogWidth-40,self.dialogHeight-29)
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabelWrap(getlocal("ac_tthq_title"),G_getLS(28,20),CCSizeMake(300,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(self.dialogWidth/2,self.dialogHeight-29)
    titleLb:setColor(G_orangeBtnColor)
    dialogBg:addChild(titleLb)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local jpgBgSp =CCSprite:create("public/acTthq/acTthqImage_topBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    jpgBgSp:setAnchorPoint(ccp(0.5,1))
    jpgBgSp:setPosition(self.dialogWidth/2, self.dialogHeight-60)
    dialogBg:addChild(jpgBgSp)

    local promptLb = GetTTFLabelWrap(getlocal("ac_tthq_promptTimes"),G_getLS(22,18),CCSizeMake(380,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    promptLb:setAnchorPoint(ccp(0,1))
    promptLb:setPosition(160,jpgBgSp:getContentSize().height-3)
    promptLb:setColor(G_PropertyColor23)
    jpgBgSp:addChild(promptLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("ac_tthq_info1"),
            getlocal("ac_tthq_info2"),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("yellow_info_btn.png","yellow_info_btn.png","yellow_info_btn.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(self.dialogWidth-40,self.dialogHeight-85)

    local rewardItem
    local function rewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function getCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.initData = sData.data.tthq
                rewardItem:setEnabled(self:checkCanReward())
                if sData.data.tthq.reward then
                    local rewardTb = FormatItem(sData.data.tthq.reward)
                    for k,v in pairs(rewardTb) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(rewardTb, true)
                end
                self:refreshTv()

                -- 领取几次  打点
                G_dadian2("tthq_rewardTimes_"..self.initData.p,1)
            end
        end 
        socketHelper:ac_tthq_get(getCallback)
    end
    rewardItem = GetButtonItem("newYear_tthq_yellowBtn.png","newYear_tthq_yellowBtnDown.png","newYear_tthq_yellowBtnDown.png",rewardHandler,6,getlocal("ac_tthq_rewardBtn"),G_getLS(23,18),111)
    rewardItem:setAnchorPoint(ccp(0.5,0.5))
    rewardItem:setPosition(self.dialogWidth/2,41)
    rewardItem:setEnabled(self:checkCanReward())

    local itemLb = tolua.cast(rewardItem:getChildByTag(111),"CCLabelTTF")
    if itemLb then
        itemLb:setColor(G_PropertyColor29)
    end

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:addChild(rewardItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    dialogBg:addChild(btnMenu,2)

    self.tvWidth = self.dialogWidth-20
    self.tvHeight = 545
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,self.tvHeight),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(10,67)
    dialogBg:addChild(self.tv,1)
    self.tv:setMaxDisToBottomOrTop(0)

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acTthqDialog:refreshTv()
    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acTthqDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 4
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,idx==3 and 150 or 130)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function addContent(cellIdx)

            local cellHeight = cellIdx==7 and 139 or 125

            local cellBg = CCSprite:createWithSpriteFrameName(cellIdx==7 and "newYear_tthq_cellYellow.png" or "newYear_tthq_cellRed.png")
            cellBg:setAnchorPoint(ccp(0.5,0.5))
            local bgPosX = cellIdx==7 and self.tvWidth/2 or self.tvWidth/2*((cellIdx+1)%2)+self.tvWidth/4
            cellBg:setPosition(bgPosX,cellHeight/2)
            cell:addChild(cellBg,1)

            local checkBoxBg = CCSprite:createWithSpriteFrameName("newYear_tthq_checkBox.png")
            checkBoxBg:setAnchorPoint(ccp(1,1))
            checkBoxBg:setPosition(bgPosX+cellBg:getContentSize().width/2-7,cellHeight-5)
            checkBoxBg:setVisible(false)
            cell:addChild(checkBoxBg,1)
            if (self.initData.p+1)==cellIdx and self:checkCanReward() then
                checkBoxBg:setVisible(true)
            end

            if self:checkHasReward(cellIdx)==true then
                local checkFlagSp = CCSprite:createWithSpriteFrameName("acTthq_okFlag.png")
                checkFlagSp:setAnchorPoint(ccp(0.5,0.5))
                checkFlagSp:setPosition(checkBoxBg:getPositionX()-checkBoxBg:getContentSize().width/2,checkBoxBg:getPositionY()-checkBoxBg:getContentSize().height/2)
                checkFlagSp:setScale((checkBoxBg:getContentSize().height+5)/checkFlagSp:getContentSize().height)
                cell:addChild(checkFlagSp,3)

                checkBoxBg:setVisible(true)

                local blackEffectSp = LuaCCScale9Sprite:createWithSpriteFrameName("acTthq_blackBg.png", CCRect(12, 15, 2, 2), function()end)
                blackEffectSp:setContentSize(cellBg:getContentSize())
                blackEffectSp:setAnchorPoint(ccp(0.5,0.5))
                blackEffectSp:setPosition(cellBg:getPositionX(),cellBg:getPositionY())
                cell:addChild(blackEffectSp,2) 
            end

            local titleLb = GetTTFLabelWrap(cellIdx==7 and getlocal("ac_tthq_lastTimes") or getlocal("ac_tthq_everyTimes",{cellIdx}),G_getLS(22,16),CCSizeMake(cellIdx==7 and 300 or 160,0),cellIdx==7 and kCCTextAlignmentCenter or kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(cellIdx==7 and 0.5 or 0,0.5))
            titleLb:setPosition(cellIdx==7 and cellBg:getContentSize().width/2 or 15,cellBg:getContentSize().height-15)
            cellBg:addChild(titleLb,2)

            if cellIdx==7 then
                local titleBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("newYear_tthq_titleYellow.png", CCRect(42, 0, 5, 28), function()end)
                titleBgSp:setContentSize(CCSizeMake(titleLb:getContentSize().width+50,titleBgSp:getContentSize().height))
                titleBgSp:setAnchorPoint(ccp(0.5,0.5))
                titleBgSp:setPosition(titleLb:getPositionX(),titleLb:getPositionY())
                cellBg:addChild(titleBgSp,1)

                titleLb:setColor(G_PropertyColor29)
            end

            local config = self:getConfig(cellIdx)
            local reward = FormatItem(config.r,nil,true)
            local num = #reward
            local posXTb = G_getIconSequencePosx(cellIdx==7 and 2 or 1,75,cellIdx==7 and cellBg:getContentSize().width/2 or 10,num) 
            local diffX = cellIdx==7 and 0 or 30
            for k,v in pairs(reward) do
                local function clickCallBack()

                end
                local iconSp =  G_getItemIcon(v,60,true,self.layerNum+1,clickCallBack)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(posXTb[k]+diffX,cellIdx==7 and 68 or 48)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                cellBg:addChild(iconSp,1)

                if self:checkHasReward(cellIdx)==false then
                    G_addRectFlicker2(cellBg,0.8,0.8,config.flick[k],nil,ccp(iconSp:getPositionX(),iconSp:getPositionY()),2)
                end
            end
        end
        if idx==3 then
            addContent(idx*2+1)
        else
            for index=1,2 do
                addContent(idx*2+index)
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

-- dayIdx : 第几天
function acTthqDialog:getConfig(dayIdx)
    return tthqCfg["cfg"..self.initData.cfg].giftList[dayIdx]
end

-- 今天是否可以领奖
function acTthqDialog:checkCanReward()
    if self.initData.last<G_getWeeTs(base.serverTime) then
        return true
    else
        return false
    end
end

-- 是否已经领过奖励
function acTthqDialog:checkHasReward(dayIdx)
    if self.initData.p>=dayIdx then
        return true
    else
        return false
    end
end

function acTthqDialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removeTexture("public/acTthq/acTthqImage_topBg.jpg")

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")

    G_removeFlickerPlist()
end





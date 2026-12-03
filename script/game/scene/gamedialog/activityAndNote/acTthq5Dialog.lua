-- 五周年 天天欢庆
acTthq5Dialog=smallDialog:new()

function acTthq5Dialog:new(data)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 600
    nc.dialogHeight = 850
    nc.initData = data

    require "luascript/script/config/gameconfig/tthqCfg"

    spriteController:addPlist("public/acTthq/acTthqImage.plist")
    spriteController:addTexture("public/acTthq/acTthqImage.pvr.ccz")

    G_addFlickerPlist()

    spriteController:addPlist("public/newYearImages.plist")
    spriteController:addTexture("public/newYearImages.pvr.ccz")

    spriteController:addPlist("public/acAnniversary5/anniversary5Images.plist")
    spriteController:addTexture("public/acAnniversary5/anniversary5Images.png")
    -- spriteController:addPlist("public/acAnniversary5/wxtmImages.plist")
    -- spriteController:addTexture("public/acAnniversary5/wxtmImages.png")

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acAnniversary3.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acpfzm.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acPdd.plist")

    return nc
end

function acTthq5Dialog:showDialog(layerNum)
    self.layerNum = layerNum
    self.bgSize=CCSizeMake(600, 850)
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local td = acTthq5Dialog:new(sData.data.tthq)
            td:init(layerNum,parent)
        end
    end 
    socketHelper:ac_tthq_refresh(callback)
end

function acTthq5Dialog:init(layerNum,parent)

    self.layerNum=layerNum
    self.parent = parent
    self.isUseMoveAmi = true
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("acAnniversary5_big_bg.png",CCRect(303, 65, 2, 10),function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()

    local titleLb=GetTTFLabel(getlocal("ac_tthq_title"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width*0.5,self.bgSize.height-35))
    dialogBg:addChild(titleLb)

    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("acAnniversary5_exit1.png", "acAnniversary5_exit1.png", "acAnniversary5_exit1.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    exitMenu:setPosition(ccp(self.bgSize.width - 50, self.bgSize.height - 35))
    dialogBg:addChild(exitMenu)

    -- 背景图
    local jpgBgSp = G_addSp_noPlist(self.dialogLayer, "public/acAnniversary5/acAnniversary5Bkg.jpg", ccp(G_getW(self.dialogLayer)*0.5, G_getH(self.dialogLayer)*0.5 - 30), {anchorCcp=ccp(0.5,0.5),childNum=1})

    -- 5
    G_addSp(dialogBg, ccp(G_getW(dialogBg)/2, G_getH(dialogBg) - 70), "acAnniversary5_5.png", {anchorCcp=ccp(0.5, 1)})

    -- 一行描述
    local descLb = G_addWrapLb(dialogBg, ccp(G_getW(dialogBg)/2, G_getH(dialogBg) - 240), getlocal("ac_tthq_promptTimes"), G_getLS(22,18), G_getW(jpgBgSp)-30, {anchorCcp=ccp(0.5, 1), lbType="center"})
    -- i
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
    local infoItem = GetButtonItem("yellow_info_btn.png","yellow_info_btnDown.png","yellow_info_btnDown.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(1, 1))
    infoItem:setPosition(self.dialogWidth - 20,self.dialogHeight - 80)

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
    rewardItem = GetButtonItem("ac_common_btn3.png","ac_common_btn4.png","ac_common_btn4.png",rewardHandler,6,getlocal("ac_tthq_rewardBtn"),G_getLS(23,18),111)
    rewardItem:setAnchorPoint(ccp(0.5,0.5))
    rewardItem:setPosition(self.dialogWidth/2,41)
    rewardItem:setEnabled(self:checkCanReward())

    -- local itemLb = tolua.cast(rewardItem:getChildByTag(111),"CCLabelTTF")
    -- if itemLb then
    --     itemLb:setColor(G_PropertyColor29)
    -- end

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:addChild(rewardItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    dialogBg:addChild(btnMenu,2)

    self.tvWidth = self.dialogWidth-20
    self.tvHeight = 510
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
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),exitCallback)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end

function acTthq5Dialog:refreshTv()
    if self.bgLayer and self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function acTthq5Dialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 4
    elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(self.tvWidth,idx==3 and 135 or 125)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local function addContent(cellIdx)

            local cellHeight
            local bgPosX
            local cellBg
            if cellIdx==7 then
                bgPosX = self.tvWidth/2
                cellHeight = 135
                cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("acTthq_highCell.png",CCRect(180, 67, 1, 1),function()end)
                cellBg:setContentSize(CCSizeMake(self.tvWidth - 15, 135))
            else
                bgPosX = self.tvWidth/2*((cellIdx+1)%2)+self.tvWidth/4
                if (cellIdx+1)%2 == 0 then
                    bgPosX = bgPosX + 5
                else
                    bgPosX = bgPosX - 3
                end
                cellHeight = 125
                cellBg = CCSprite:createWithSpriteFrameName("ac_tthq_blue.png")
            end
            
            cellBg:setAnchorPoint(ccp(0.5,1))
            cellBg:setPosition(bgPosX, cellHeight)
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
                blackEffectSp:setAnchorPoint(ccp(0.5, 1))
                blackEffectSp:setPosition(cellBg:getPositionX(),cellBg:getPositionY())
                cell:addChild(blackEffectSp,2) 
            end

            local titleLb = GetTTFLabelWrap(cellIdx==7 and getlocal("ac_tthq_lastTimes") or getlocal("ac_tthq_everyTimes",{cellIdx}),G_getLS(22,13),CCSizeMake(cellIdx==7 and 300 or cellBg:getContentSize().width - 30,0),cellIdx==7 and kCCTextAlignmentCenter or kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            titleLb:setAnchorPoint(ccp(cellIdx==7 and 0.5 or 0,0.5))
            titleLb:setPosition(cellIdx==7 and cellBg:getContentSize().width/2 or 15,cellBg:getContentSize().height-15)
            cellBg:addChild(titleLb,2)

            if cellIdx==7 then
                titleLb:setColor(G_ColorYellow)
            end

            local config = self:getConfig(cellIdx)
            local reward = FormatItem(config.r,nil,true)
            local num = #reward
            local posXTb = G_getIconSequencePosx(cellIdx==7 and 2 or 1,75,cellIdx==7 and cellBg:getContentSize().width/2 or 10,num) 
            local diffX = cellIdx==7 and 0 or 30
            for k,v in pairs(reward) do
                local function clickCallBack()

                end
                local iconSp, iconScale =  G_getItemIcon(v,60,true,self.layerNum+1,clickCallBack)
                iconSp:setAnchorPoint(ccp(0.5,0.5))
                iconSp:setPosition(posXTb[k]+diffX,cellIdx==7 and 68 or 48)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                cellBg:addChild(iconSp,1)

                local numLabel = GetTTFLabel("x"..FormatNumber(v.num), 20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(iconSp:getContentSize().width - 5, 5)
                iconSp:addChild(numLabel, 1)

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
function acTthq5Dialog:getConfig(dayIdx)
    return tthqCfg["cfg"..self.initData.cfg].giftList[dayIdx]
end

-- 今天是否可以领奖
function acTthq5Dialog:checkCanReward()
    if self.initData.last<G_getWeeTs(base.serverTime) then
        return true
    else
        return false
    end
end

-- 是否已经领过奖励
function acTthq5Dialog:checkHasReward(dayIdx)
    if self.initData.p>=dayIdx then
        return true
    else
        return false
    end
end

function acTthq5Dialog:dispose()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removeTexture("public/acAnniversary5/acAnniversary5Bkg.jpg")

    spriteController:removePlist("public/acTthq/acTthqImage.plist")
    spriteController:removeTexture("public/acTthq/acTthqImage.pvr.ccz")

    G_removeFlickerPlist()

    spriteController:removePlist("public/newYearImages.plist")
    spriteController:removeTexture("public/newYearImages.pvr.ccz")
end





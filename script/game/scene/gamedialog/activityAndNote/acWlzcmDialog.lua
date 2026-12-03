acWlzcmDialog = commonDialog:new()

function acWlzcmDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.btnItem = nil--任务按钮
    self.contentBg = nil
    self.bottomBg = nil

    require "luascript/script/config/gameconfig/wlzcmCfg"
    local vo=acWlzcmVoApi:getAcVo()
    local cfg=wlzcmCfg["cfg"..vo.version]
    vo:updateSpecialData(cfg)
    
    spriteController:addPlist("public/acWlzcm/acWlzcmAc1.plist")
    spriteController:addTexture("public/acWlzcm/acWlzcmAc1.pvr.ccz")
    spriteController:addPlist("public/acWlzcm/acWlzcmAc2.plist")
    spriteController:addTexture("public/acWlzcm/acWlzcmAc2.pvr.ccz")
    spriteController:addPlist("public/acWlzcm/acWlzcmAc3.plist")
    spriteController:addTexture("public/acWlzcm/acWlzcmAc3.pvr.ccz")
    spriteController:addPlist("public/acWlzcm/acWlzcmAc4.plist")
    spriteController:addTexture("public/acWlzcm/acWlzcmAc4.pvr.ccz")
    spriteController:addPlist("public/acWlzcm/acWlzcmAc5.plist")
    spriteController:addTexture("public/acWlzcm/acWlzcmAc5.pvr.ccz")
    spriteController:addPlist("public/acWlzcm/acWlzcmAc6.plist")
    spriteController:addTexture("public/acWlzcm/acWlzcmAc6.pvr.ccz")
    return nc;
end

function acWlzcmDialog:initTableView()
    self.panelLineBg:setVisible(false)

    local topBgH = 120
    if G_isIphone5() == true or G_isIphoneX() == true then
        topBgH = 150
    end
    local topBg = CCSprite:createWithSpriteFrameName("acFlyskill_up_bg.png")
    topBg:setAnchorPoint(ccp(0.5,1))
    topBg:setPosition(ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight-85))
    topBg:setScaleX((G_VisibleSizeWidth-20)/topBg:getContentSize().width)
    topBg:setScaleY(topBgH/topBg:getContentSize().height)
    self.bgLayer:addChild(topBg)
    
    local acVo = acWlzcmVoApi:getAcVo()
    local timeStr = activityVoApi:getActivityTimeStr(acVo.st, acVo.acEt)
    local timeLabel = GetTTFLabel(getlocal("activity_timeLabel") ..timeStr, G_t26)
    timeLabel:setAnchorPoint(ccp(0.5, 0.5))
    timeLabel:setPosition(ccp(G_VisibleSizeWidth / 2, topBg:getPositionY() - 30))
    self.bgLayer:addChild(timeLabel)
    
    local desTv, desLabel = G_LabelTableView(CCSizeMake(G_VisibleSizeWidth-40, topBgH - 70), getlocal("ac_wlzcm_desc"), 20, kCCTextAlignmentLeft,G_ColorBlue)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(20, topBg:getPositionY() - topBgH+10))
    desTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    desTv:setMaxDisToBottomOrTop(10)
    
    local function touch(tag, object)
        PlayEffect(audioCfg.mouseClick)
        
        local tabStr = {" ", getlocal("ac_wlzcm_info3"), " ", getlocal("ac_wlzcm_info2"), " ", getlocal("ac_wlzcm_info1",{SizeOfTable(acVo.taskList)}), " "}
        local tabColor = {nil, nil, nil, nil, nil, nil, nil, nil, nil}
        local td = smallDialog:new()
        local dialog = td:init("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), nil, true, true, self.layerNum + 1, tabStr, 20, tabColor, nil, nil, true)
        sceneGame:addChild(dialog, self.layerNum + 1)
    end
    local menuItemDesc = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png", touch, nil, nil, 0)
    menuItemDesc:setAnchorPoint(ccp(0.5, 0.5))
    local menuDesc = CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    menuDesc:setPosition(ccp(G_VisibleSizeWidth - 45, timeLabel:getPositionY()))
    self.bgLayer:addChild(menuDesc)

    local function refreshCallback(fn, data)
        local ret, sData = base:checkServerData(data)
        print_r(sData, "wlzcm_refresh")
        if ret == true then
            if sData and sData.data and sData.data.wlzcm then
                local acVo = acWlzcmVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.wlzcm)
                self:showContent(topBg:getPositionY() - topBgH - 5)
            end
        end
    end
    socketHelper:wlzcm_refresh(refreshCallback)
end

function acWlzcmDialog:showContent(startY)
    local acVo = acWlzcmVoApi:getAcVo()
    local fontSize = G_getLS(20,16)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.contentBg = CCSprite:create("public/acWlzcm/ac_wlzcm_bg1.jpg")
    self.bottomBg = LuaCCScale9Sprite:create("public/acWlzcm/ac_wlzcm_bg2.jpg",CCRect(0, 0, 640, 248),CCRect(319, 240, 2, 1),function()end)
    local catSp = CCSprite:create("public/acWlzcm/ac_wlzcm_cat.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(ccp(G_VisibleSizeWidth*0.5,startY))
    self.bgLayer:addChild(self.contentBg,1)

    local catSpY = self.contentBg:getContentSize().height - 20
    local btnY = 280
    if G_isIphone5() == true or G_isIphoneX() == true then
        catSpY = catSpY - 15
        if G_isIphone5() == true then
            btnY = 140
        else
            btnY = 120
        end
    end
    catSp:setAnchorPoint(ccp(0.5,1))
    catSp:setPosition(ccp(self.contentBg:getContentSize().width*0.5,catSpY))
    self.contentBg:addChild(catSp,1)


    local catAcSp = CCSprite:createWithSpriteFrameName("ac_wlzcm_ac1.png")
    catSp:addChild(catAcSp)
    catAcSp:setAnchorPoint(ccp(0,0))
    catAcSp:setPosition(ccp(368,142))

    local catLightSp = CCSprite:createWithSpriteFrameName("ac_wlzcm_cat12.png")
    catSp:addChild(catLightSp)
    catLightSp:setAnchorPoint(ccp(0.5,0.5))
    catLightSp:setPosition(ccp(catSp:getContentSize().width*0.5,catSp:getContentSize().height*0.5))
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    catLightSp:setBlendFunc(blendFunc)
    local function catLightSpPlay( ... )
        if catLightSp then
            catLightSp:stopAllActions()
        end

        local pzArr=CCArray:create()
        for kk=1,12 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_wlzcm_cat"..kk..".png")
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.07)
        catLightSp:runAction(CCAnimate:create(animation))
    end

    local function clickLogHandler()
        local function getReportLogCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                -- print_r(sData, "getReportLog")
                if sData.data.report == nil or #sData.data.report == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wlzcm_no_history"), 30)
                    do return end
                end

                local record = {}
                if sData.data.report then
                    for k, v in pairs(sData.data.report) do
                        desc = getlocal("ac_wlzcm_history_desc", {v[2]})
                        reward = FormatItem({u={gem=v[3]}})
                        local colorTb = {nil, G_ColorYellowPro, nil}
                        table.insert(record, {award = reward, time = v[1], desc = desc, colorTb = colorTb})
                    end
                end
                local function sortFunc(a, b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time) > tonumber(b.time)
                    end
                end
                table.sort(record, sortFunc)
                local recordCount = SizeOfTable(record)
                if recordCount == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wlzcm_no_history"), 30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png", CCSizeMake(550, G_VisibleSizeHeight - 300), CCRect(130, 50, 1, 1), getlocal("ac_wlzcm_history_title"), record, false, self.layerNum + 1, confirmHandler, true, 10)
            end
        end
        socketHelper:wlzcm_getLog(getReportLogCallback)
    end
    local logSp = LuaCCSprite:createWithSpriteFrameName("acCollect_history.png", clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    logSp:setScale(0.8)
    logSp:setAnchorPoint(ccp(0.5, 0))
    logSp:setPosition(G_VisibleSizeWidth - 80, self.contentBg:getContentSize().height - 10 - logSp:getContentSize().height * 0.8)
    self.contentBg:addChild(logSp)
    
    local logLb = GetTTFLabel(getlocal("activity_bzdh_log"), G_getLS(20,16))
    logLb:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:addChild(logLb,4)
    logLb:setPosition(ccp(logSp:getPositionX(), logSp:getPositionY()))
    
    local catAcSt = 0--猫咪动画开始时间
    local function doTaskFun()
        PlayEffect(audioCfg.mouseClick)
        local taskCfg,taskIndex
        if acVo.task and acVo.task > 0 then
            if acVo.task < SizeOfTable(acVo.taskList) then
                taskIndex = acVo.task + 1
                taskCfg = acVo.taskList[taskIndex]
            end
        else
            taskIndex = 1
            taskCfg = acVo.taskList[1]
        end
        if taskIndex and taskCfg then
            if taskCfg.vip and playerVoApi:getVipLevel()<taskCfg.vip then
                GemsNotEnoughDialog(nil,getlocal("ac_wlzcm_taskLimitVip",{taskCfg.vip}),nil,self.layerNum+1)
                do return end
            end
            if taskCfg.unlockNeed and acVo.gem < taskCfg.unlockNeed then
                GemsNotEnoughDialog(nil,getlocal("ac_wlzcm_taskLimitGem",{taskCfg.unlockNeed}),nil,self.layerNum+1)
                do return end
            end
            local function onConfirm(...)
                if catAcSt > 0 then
                    do return end
                end
                if playerVoApi:getGems() >= taskCfg.cost then
                    catAcSt = base.serverTime
                    self.btnItem:setEnabled(false)

                    local pzArr=CCArray:create()
                    for i=1,2 do--播放2次序列帧
                        for kk=2,4 do
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_wlzcm_ac"..kk..".png")
                            if frame then
                                pzArr:addObject(frame)
                            end
                        end

                        for kk=3,1,-1 do
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_wlzcm_ac"..kk..".png")
                            if frame then
                                pzArr:addObject(frame)
                            end
                        end
                    end
                    local animation=CCAnimation:createWithSpriteFrames(pzArr)
                    animation:setDelayPerUnit(0.2)
                    catAcSp:runAction(CCAnimate:create(animation))

                    local acArr = CCArray:create()
                    acArr:addObject(CCDelayTime:create(0.2*(3+6)))
                    acArr:addObject(CCCallFunc:create(catLightSpPlay))
                    self.bgLayer:runAction(CCSequence:create(acArr))
                    
                    local function getRewardCallback(fn, serverdata)
                        local ret, sData = base:checkServerData(serverdata)
                        self:daDian("ac_wlzcm_"..taskIndex,1)
                        if ret == true then
                            if sData and sData.data and sData.data.wlzcm then
                                acVo:updateSpecialData(sData.data.wlzcm)
                                local gems = sData.data.r
                                playerVoApi:setGems(playerVoApi:getGems() - taskCfg.cost + gems)
                                local function showFun()
                                    catAcSt = 0
                                    if self and self.bgLayer then
                                        if catAcSp then
                                            catAcSp:stopAllActions()
                                        end
                                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("ac_wlzcm_doTaskSuccess",{taskCfg.cost,gems}), 30)
                                        self:updateUI()
                                    end
                                end

                                local ts = catAcSt + 0.2 * 6 * 2 - base.serverTime
                                if ts > 0 then
                                    local delay= CCDelayTime:create(ts)
                                    local callFunc=CCCallFunc:create(showFun)
                                    local seq=CCSequence:createWithTwoActions(delay,callFunc)
                                    self.bgLayer:runAction(seq)
                                else
                                    showFun()
                                end
                            end
                        end
                    end
                    socketHelper:wlzcm_doTask(taskIndex,taskCfg.cost,getRewardCallback)
                else
                    GemsNotEnoughDialog(nil,nil,taskCfg.cost-playerVoApi:getGems(),self.layerNum+1,taskCfg.cost)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("ac_wlzcm_taskSure", {taskCfg.cost}), nil, self.layerNum + 1)
        end
    end
    self.btnItem = GetButtonItem("ac_wlzcm_btn.png", "ac_wlzcm_btnDown.png", "ac_wlzcm_btnDown.png", doTaskFun)
    self.btnItem:setEnabled(false)
    local btnMenu = CCMenu:createWithItem(self.btnItem);
    btnMenu:setPosition(ccp(G_VisibleSizeWidth*0.5, btnY))--catSpY - catSp:getContentSize().height + 40
    btnMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.contentBg:addChild(btnMenu,2)

    local oneGemsSp = CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1, 0.5))
    self.btnItem:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(self.btnItem:getContentSize().width, self.btnItem:getContentSize().height*0.5))
    oneGemsSp:setTag(11)

    local oneCostLb = GetTTFLabelWrap("", fontSize, CCSizeMake(self.btnItem:getContentSize().width-oneGemsSp:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
    oneCostLb:setAnchorPoint(ccp(1, 0.5))
    self.btnItem:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(oneGemsSp:getPositionX(), oneGemsSp:getPositionY()))
    oneCostLb:setTag(12)

    local unlockVipLbBg = CCSprite:createWithSpriteFrameName("ac_wlzcm_lbBg.png")
    unlockVipLbBg:setAnchorPoint(ccp(0.5, 0))
    unlockVipLbBg:setPosition(ccp(G_VisibleSizeWidth*0.5,btnMenu:getPositionY() + 30))
    self.contentBg:addChild(unlockVipLbBg,3)
    unlockVipLbBg:setTag(20)

    local unlockVipLb = GetTTFLabelWrap("", fontSize, CCSizeMake(G_VisibleSizeWidth-40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    unlockVipLb:setAnchorPoint(ccp(0.5, 0))
    unlockVipLb:setPosition(ccp(G_VisibleSizeWidth*0.5,btnMenu:getPositionY() + 40))
    self.contentBg:addChild(unlockVipLb,4)
    unlockVipLb:setColor(G_ColorYellow2)
    unlockVipLb:setTag(21)

    local unlockGemLb = GetTTFLabelWrap("", fontSize, CCSizeMake(G_VisibleSizeWidth-40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    unlockGemLb:setAnchorPoint(ccp(0.5, 1))
    unlockGemLb:setPosition(ccp(G_VisibleSizeWidth*0.5,btnMenu:getPositionY() - 40))
    self.contentBg:addChild(unlockGemLb,5)
    unlockGemLb:setColor(G_ColorYellow2)
    unlockGemLb:setTag(22)
    
    --下部分
    local noticeLb = GetTTFLabelWrap(getlocal("ac_wlzcm_tip"), fontSize, CCSizeMake(self.bottomBg:getContentSize().width-20, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    noticeLb:setAnchorPoint(ccp(0, 0.5))
    self.bottomBg:addChild(noticeLb)
    noticeLb:setColor(G_ColorBlue)

    local bottomAddH = math.max(startY - self.contentBg:getContentSize().height - self.bottomBg:getContentSize().height,noticeLb:getContentSize().height + 10)
    
    noticeLb:setPosition(ccp(10,5 + bottomAddH * 0.5))

    self.bottomBg:setContentSize(CCSizeMake(self.bottomBg:getContentSize().width, self.bottomBg:getContentSize().height+bottomAddH))
    self.bottomBg:setAnchorPoint(ccp(0.5,0))
    self.bottomBg:setPosition(ccp(G_VisibleSizeWidth*0.5,0))
    self.bgLayer:addChild(self.bottomBg,2)

    local lineSp = CCSprite:createWithSpriteFrameName("acLuckyCard2018_title_line.png")
    lineSp:setAnchorPoint(ccp(0.5,0.5))
    lineSp:setScaleX(G_VisibleSizeWidth/lineSp:getContentSize().width)
    lineSp:setPosition(G_VisibleSizeWidth*0.5,self.bottomBg:getContentSize().height)
    self.bgLayer:addChild(lineSp,3)

    local len = SizeOfTable(acVo.rechargeNum)
    local spaceW = 456/len
    local index = 0
    for i=1,len do
        local lb = GetTTFLabel(acVo.rechargeNum[i], fontSize)
        lb:setAnchorPoint(ccp(0.5, 0.5))
        self.bottomBg:addChild(lb)
        lb:setPosition(ccp(91 + spaceW * i, 16+bottomAddH))
        lb:setColor(G_ColorBlue)

        if i < len then
            local line = CCSprite:createWithSpriteFrameName("ac_wlzcm_line.png")
            line:setAnchorPoint(ccp(0.5,0.5))
            line:setPosition(lb:getPositionX(),40+bottomAddH)
            self.bottomBg:addChild(line,3)
        end
        
        if acVo.gem and acVo.gem >= acVo.rechargeNum[i] then
            index = i
        end
    end
    
    AddProgramTimer(self.bottomBg, ccp(317, 40+bottomAddH), 401, 402, "", "ac_wlzcm_barBg.png", "ac_wlzcm_bar.png", 403)

    local areaArrow = CCSprite:createWithSpriteFrameName("ac_wlzcm_area.png")
    areaArrow:setAnchorPoint(ccp(0.5,0))
    areaArrow:setPosition(ccp(317,60+bottomAddH))
    self.bottomBg:addChild(areaArrow)
    areaArrow:setTag(4)
    
    local pointer = CCSprite:createWithSpriteFrameName("ac_wlzcm_pointer.png")
    pointer:setAnchorPoint(ccp(0.5,0))
    pointer:setPosition(ccp(317,55+bottomAddH))
    self.bottomBg:addChild(pointer)
    pointer:setTag(5)

    local minGetLb = GetTTFLabel("",22)
    minGetLb:setAnchorPoint(ccp(0.5,0.5))
    minGetLb:setPosition(ccp(42,150+bottomAddH))
    self.bottomBg:addChild(minGetLb)
    minGetLb:setTag(1)
    minGetLb:setColor(G_ColorBlue)

    local maxGetLb = GetTTFLabel("",24)
    maxGetLb:setAnchorPoint(ccp(0.5,0.5))
    maxGetLb:setPosition(ccp(self.bottomBg:getContentSize().width-48,150+bottomAddH))
    self.bottomBg:addChild(maxGetLb)
    maxGetLb:setTag(2)
    maxGetLb:setColor(G_ColorYellow2)

    local minGetDescLb = GetTTFLabelWrap(getlocal("ac_wlzcm_returnMin"), fontSize, CCSizeMake(135, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    minGetDescLb:setAnchorPoint(ccp(0,0.5))
    minGetDescLb:setPosition(ccp(5,82+bottomAddH))
    self.bottomBg:addChild(minGetDescLb)

    local maxGetDescLb = GetTTFLabelWrap(getlocal("ac_wlzcm_returnMax"), fontSize, CCSizeMake(135, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentCenter)
    maxGetDescLb:setAnchorPoint(ccp(1,0.5))
    maxGetDescLb:setPosition(ccp(self.bottomBg:getContentSize().width-5,82+bottomAddH))
    self.bottomBg:addChild(maxGetDescLb)

    local rechargeLb = GetTTFLabelWrap("", fontSize, CCSizeMake(268, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
    rechargeLb:setAnchorPoint(ccp(0.5,0))
    rechargeLb:setPosition(ccp(317,65+bottomAddH))
    self.bottomBg:addChild(rechargeLb)
    rechargeLb:setTag(3)

    self:updateUI()
end

function acWlzcmDialog:updateUI()
    local acVo = acWlzcmVoApi:getAcVo()
    local taskCfg
    local isOver = true
    if acVo.taskList then
        if acVo.task and acVo.task > 0 then
            if acVo.task < SizeOfTable(acVo.taskList) then
                taskCfg = acVo.taskList[acVo.task + 1]
                isOver = false
            else
                taskCfg = acVo.taskList[SizeOfTable(acVo.taskList)]
            end
        else
            taskCfg = acVo.taskList[1]
            isOver = false
        end
    end

    local index = 0
    local len = SizeOfTable(acVo.rechargeNum)
    for i=1,len do
        if acVo.gem and acVo.gem >= acVo.rechargeNum[i] then
            index = i
        end
    end
    local rotation = -90
    if index > 0 then
        local point = acVo.showPoint[index]
        if point >= 0.5 then
            rotation = (point - 0.5) * 90/0.5
        else
            rotation = point * 90/0.5 - 90
        end
    end
    -- print("~~~~~~~~rotation: ",rotation)

    local timerSprite = tolua.cast(self.bottomBg:getChildByTag(401), "CCProgressTimer")
    if acVo.gem and acVo.gem > 0 then
        if index < len then
            local per 
            if index > 0 then
                per = (acVo.gem - acVo.rechargeNum[index])/(acVo.rechargeNum[index+1] - acVo.rechargeNum[index])
            else
                per = acVo.gem/acVo.rechargeNum[1]
            end 
            timerSprite:setPercentage((index+per)/len*100)
        else
           timerSprite:setPercentage(100)
        end
    else
        timerSprite:setPercentage(0)
    end
    local minGetLb = tolua.cast(self.bottomBg:getChildByTag(1), "CCLabelTTF")
    local maxGetLb = tolua.cast(self.bottomBg:getChildByTag(2), "CCLabelTTF")
    local rechargeLb = tolua.cast(self.bottomBg:getChildByTag(3), "CCLabelTTF")
    local areaArrow = tolua.cast(self.bottomBg:getChildByTag(4), "CCSprite")
    local pointer = tolua.cast(self.bottomBg:getChildByTag(5), "CCSprite")
    rechargeLb:setString(getlocal("ac_wlzcm_recharge",{acVo.gem}))

    local oneGemsSp = tolua.cast(self.btnItem:getChildByTag(11), "CCSprite")
    local oneCostLb = tolua.cast(self.btnItem:getChildByTag(12), "CCLabelTTF")
    oneCostLb:setString(getlocal("ac_wlzcm_taskBtn",{taskCfg.cost}))
    local costLb = GetTTFLabel(getlocal("ac_wlzcm_taskBtn",{taskCfg.cost}),G_getLS(20,16))
    local totalW = costLb:getContentSize().width + oneGemsSp:getContentSize().width
    if totalW < self.btnItem:getContentSize().width then
        oneGemsSp:setPositionX(self.btnItem:getContentSize().width*0.5 + totalW*0.5)
    else
        oneGemsSp:setPositionX(self.btnItem:getContentSize().width)
    end
    oneCostLb:setPositionX(oneGemsSp:getPositionX()-oneGemsSp:getContentSize().width)
    local unlockVipLbBg = tolua.cast(self.contentBg:getChildByTag(20), "CCSprite")
    local unlockVipLb = tolua.cast(self.contentBg:getChildByTag(21), "CCLabelTTF")
    local unlockGemLb = tolua.cast(self.contentBg:getChildByTag(22), "CCLabelTTF")
    if taskCfg.vip then
        unlockVipLb:setVisible(true)
        unlockVipLb:setString(getlocal("ac_wlzcm_unlockVip",{taskCfg.vip}))
        unlockVipLbBg:setScaleX((unlockVipLb:getContentSize().width+20)/unlockVipLbBg:getContentSize().width)
        unlockVipLbBg:setScaleY((unlockVipLb:getContentSize().height+20)/unlockVipLbBg:getContentSize().height)
    else
        unlockVipLb:setVisible(false)
    end

    if taskCfg.unlockNeed then
        unlockGemLb:setVisible(true)
        unlockGemLb:setString(getlocal("ac_wlzcm_unlockGem",{taskCfg.unlockNeed}))
    else
        unlockGemLb:setVisible(false)
    end

    minGetLb:setString(taskCfg.showValue[1])
    maxGetLb:setString(taskCfg.showValue[2])
    
    rotation = math.max(math.min(62,rotation),-62)
    pointer:setRotation(rotation)
    areaArrow:setRotation(rotation)

    if isOver == true then
        self.btnItem:setEnabled(false)
    else
        self.btnItem:setEnabled(true)
    end
end

function acWlzcmDialog:dispose()
    spriteController:removePlist("public/acWlzcm/acWlzcmAc1.plist")
    spriteController:removeTexture("public/acWlzcm/acWlzcmAc1.pvr.ccz")
    spriteController:removePlist("public/acWlzcm/acWlzcmAc2.plist")
    spriteController:removeTexture("public/acWlzcm/acWlzcmAc2.pvr.ccz")
    spriteController:removePlist("public/acWlzcm/acWlzcmAc3.plist")
    spriteController:removeTexture("public/acWlzcm/acWlzcmAc3.pvr.ccz")
    spriteController:removePlist("public/acWlzcm/acWlzcmAc4.plist")
    spriteController:removeTexture("public/acWlzcm/acWlzcmAc4.pvr.ccz")
    spriteController:removePlist("public/acWlzcm/acWlzcmAc5.plist")
    spriteController:removeTexture("public/acWlzcm/acWlzcmAc5.pvr.ccz")
    spriteController:removePlist("public/acWlzcm/acWlzcmAc6.plist")
    spriteController:removeTexture("public/acWlzcm/acWlzcmAc6.pvr.ccz")

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acWlzcm/ac_wlzcm_bg1.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acWlzcm/ac_wlzcm_bg2.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/acWlzcm/ac_wlzcm_cat.png")
    self.btnItem = nil--任务按钮
    self.contentBg = nil
    self.bottomBg = nil
end

function acWlzcmDialog:daDian(type, num)
    if(num == nil)then
        num = 1
    end
    local events = {}
    local oneKey = type
    events[oneKey] = {type = 2, value = num}
    G_dadian(events)
end

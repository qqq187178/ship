
-- 巅峰竞技场 每日任务
peakArenaDailyTaskSD=smallDialog:new()
function peakArenaDailyTaskSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.dialogWidth = 530
    nc.dialogHeight = 730

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acCpem.plist")
    spriteController:addTexture("public/acCpem.png")

    spriteController:addPlist("public/achglx/achglx.plist")
    spriteController:addTexture("public/achglx/achglx.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    spriteController:addPlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:addTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")

    return nc
end

function peakArenaDailyTaskSD:init(layerNum,parent,closeCallBack)

    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),function()end)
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
        if closeCallBack then
            closeCallBack()
        end
        self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
           
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)

    local titleLb=GetTTFLabel(getlocal("peakArena_getScoreTitle"),G_t4)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)

    self:initContent()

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

function peakArenaDailyTaskSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth-4,self.dialogHeight-150))
    self.contentBg:setAnchorPoint(ccp(0.5,1))
    self.contentBg:setPosition(self.dialogWidth/2,self.dialogHeight-50)
    self.bgLayer:addChild(self.contentBg)

    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local menuBtn = CCMenu:create()
    menuBtn:setPosition(0,0)
    menuBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    self.contentBg:addChild(menuBtn)

    local tabStr = {getlocal("activity_yxclt_tab2"),getlocal("peakArena_dailyScore")}
    local tabTb = {}
    local layerTb = {}
    local selectIdx = 1

    local function tabItemRefresh(tag,flag)
        if tabTb[tag] then
            tabTb[tag]:setEnabled(flag)
            local label=tolua.cast(tabTb[tag]:getChildByTag(31),"CCLabelTTF")
            label:setColor(flag==false and G_tabTitleColorSelected or G_tabTitleColorUnselected)
        end
        if layerTb[tag] then
            layerTb[tag]:setVisible(not flag)
            layerTb[tag]:setPosition(flag==false and ccp(0,0) or ccp(-9999,-9999))
        end
    end

    local function clickTabHandler(tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if selectIdx~=tag then
            tabItemRefresh(selectIdx,true)
            selectIdx = tag
            tabItemRefresh(selectIdx,false)
        end
    end

    for tabIdx=1,2 do

        local tabItem = GetButtonItem("ac_cpem_tab2.png","ac_cpem_tab1.png","ac_cpem_tab1.png",clickTabHandler,nil,tabStr[tabIdx],G_getLS(22,18),31,nil,nil,nil,true)
        tabItem:setAnchorPoint(ccp(tabIdx%2,1))
        tabItem:setPosition(bgWidth/2+math.pow(-1,tabIdx)*10,bgHeight-10)
        menuBtn:addChild(tabItem)
        tabItem:setTag(tabIdx)
        tabTb[tabIdx] = tabItem

        local layer = CCLayer:create()
        layer:setContentSize(CCSize(bgWidth,tabItem:getPositionY()-tabItem:getContentSize().height-5))
        self.contentBg:addChild(layer)
        if tabIdx==selectIdx then
            tabItem:setEnabled(false)
            layer:setPosition(0,0)
        else
            layer:setPosition(-9999,-9999)
            layer:setVisible(false)
        end
        layerTb[tabIdx] = layer

        local listTv

        local function showInfoHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local strTb = {getlocal("peakArena_scoreInfo"..tabIdx.."1"),
                getlocal("peakArena_scoreInfo"..tabIdx.."2"),
                }
            if tabIdx==1 then
                table.insert(strTb,getlocal("peakArena_scoreInfo"..tabIdx.."3"))
            end
            tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("shuoming"),strTb,nil,23)
        end
        local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
        infoItem:setAnchorPoint(ccp(1,0.5))
        infoItem:setPosition(layer:getContentSize().width-15,layer:getContentSize().height+28)
        infoItem:setScale(0.9)

        local infoBtn = CCMenu:createWithItem(infoItem)
        infoBtn:setPosition(0,0)
        infoBtn:setTouchPriority(-(self.layerNum-1)*20-6)
        layer:addChild(infoBtn)

        local oneKeyItem = nil
        if tabIdx==1 then
            local function oneKeyHandler()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if peakArenaVoApi:checkPeakStatus1(1)==false then
                    do return end
                end
                if peakArenaVoApi:checkPeakStatus2(3)==false then
                    do return end
                end
                local function oneKeyCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_successfulOperation"),28)
                        local rewardTb = peakArenaVoApi:getRewardTb(sData.data.sg,sData.data.vg)
                        rewardTb = FormatItem(rewardTb)
                        for k,v in pairs(rewardTb) do
                            G_addPlayerAward(v.type,v.key,v.id,v.num)
                        end
                        G_showRewardTip(rewardTb, true)
                        if oneKeyItem then
                            oneKeyItem:setEnabled(false)
                        end
                        if listTv and self.bgLayer then
                            listTv:reloadData()
                        end
                    end
                end
                socketHelper:peakArenaTaskOneKeyReward(oneKeyCallBack)
            end
            oneKeyItem = GetButtonItem6("peakArena_btn.png",oneKeyHandler,getlocal("ac_ryml_lb23"),G_getLS(20,16))
            oneKeyItem:setAnchorPoint(ccp(0.5,1))
            oneKeyItem:setPosition(bgWidth/2,-45)
            oneKeyItem:setEnabled(false)
            infoBtn:addChild(oneKeyItem)

            local bottomLb = GetTTFLabelWrap(getlocal("peakArena_account",{peakArenaCfg.main.settlementTime[1],peakArenaCfg.main.settlementTime[2],0}),G_getLS(22,18),CCSizeMake(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            bottomLb:setAnchorPoint(ccp(0.5,0))
            bottomLb:setPosition(oneKeyItem:getContentSize().width/2,oneKeyItem:getContentSize().height+13)
            bottomLb:setColor(G_weakWarningColor)
            oneKeyItem:addChild(bottomLb)

        else
            local bottomLb = GetTTFLabelWrap(getlocal("peakArena_account",{peakArenaCfg.main.settlementTime[1],peakArenaCfg.main.settlementTime[2],0}),G_getLS(22,18),CCSizeMake(bgWidth-30,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            bottomLb:setAnchorPoint(ccp(0.5,0.5))
            bottomLb:setPosition(layer:getContentSize().width/2,-45)
            bottomLb:setColor(G_weakWarningColor)
            layer:addChild(bottomLb)
        end

        local cellWidth = layer:getContentSize().width 
        local cellHeight = 150
        local dataList = tabIdx==1 and peakArenaCfg.taskList or peakArenaCfg.main.scoreGet
        local cellNum = SizeOfTable(dataList)
        
        -- 显示部队列表
        local function showStoneTvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return cellNum
            elseif fn=="tableCellSizeForIndex" then
                return CCSizeMake(cellWidth,cellHeight)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("ac_hglx_img2.png",CCRect(125, 16, 5, 5),function()end)
                backSprite:setContentSize(CCSize(cellWidth-12,cellHeight-10))
                backSprite:setAnchorPoint(ccp(0.5,0.5))
                backSprite:setPosition(cellWidth/2,cellHeight/2)
                cell:addChild(backSprite)

                local cellIdx = idx+1
                local cellData = dataList[cellIdx]

                local function checkTvScroll()
                    if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end

                if tabIdx==1 then
                    local nameBg = CCSprite:createWithSpriteFrameName("ac_hglx_img3.png")
                    nameBg:setAnchorPoint(ccp(0,1))
                    nameBg:setPosition(0,backSprite:getContentSize().height)
                    backSprite:addChild(nameBg)
                    
                    local nameStr = getlocal("peakArena_taskName_"..cellData.type,{cellIdx,cellData.num})
                    local schedule = peakArenaVoApi:getTaskSchedule(cellIdx)

                    local nameLb = GetTTFLabelWrap(nameStr,G_getLS(22,16),CCSizeMake(nameBg:getContentSize().width+50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    nameLb:setAnchorPoint(ccp(0,0.5))
                    nameLb:setPosition(15,nameBg:getContentSize().height/2)
                    nameBg:addChild(nameLb)
                    
                    local posX = nameLb:getPositionX()
                    local posY = (backSprite:getContentSize().height - nameBg:getContentSize().height)/2
                    local iconHeight = 80
                    local rewardLb = GetTTFLabel(getlocal("donateReward"),G_getLS(22,18))
                    rewardLb:setAnchorPoint(ccp(0,0.5))
                    rewardLb:setPosition(posX,posY)
                    rewardLb:setColor(G_subTitleColor)
                    backSprite:addChild(rewardLb)

                    local rewardTb = peakArenaVoApi:getRewardTb(cellData.scoreGet,cellData.vGet)
                    rewardTb = FormatItem(rewardTb)
                    for k,v in pairs(rewardTb) do
                        local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,iconHeight,20,nil,nil,1)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setPosition(rewardLb:getPositionX()+rewardLb:getContentSize().width+20+(iconHeight+20)*(k-1),posY+13)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        backSprite:addChild(iconSp)

                        local numLb = GetTTFLabel("x"..FormatNumber(v.num),22)
                        numLb:setAnchorPoint(ccp(0.5,1))
                        numLb:setPosition(iconSp:getPositionX()+iconHeight/2,iconSp:getPositionY()-iconHeight/2+5)
                        backSprite:addChild(numLb)
                    end

                    local scheduleLb = GetTTFLabelWrap(schedule.."/"..cellData.num,22,CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    scheduleLb:setAnchorPoint(ccp(0.5,0.5))
                    scheduleLb:setPosition(backSprite:getContentSize().width-85,nameBg:getPositionY()-nameBg:getContentSize().height/2)
                    backSprite:addChild(scheduleLb)

                    local statusStr = getlocal("local_war_incomplete")
                    local statusColor = G_ColorWhite
                    if schedule>=cellData.num then
                        statusStr = getlocal("canReward")
                        scheduleLb:setColor(G_ColorEquipGreen)
                        statusColor = G_ColorEquipGreen
                    else
                        scheduleLb:setColor(G_ColorRedFlower)
                        statusColor = G_ColorRedFlower
                    end
                    if peakArenaVoApi:getTaskRewardTimes(cellIdx)>0 then
                        statusStr = getlocal("activity_hadReward")
                        scheduleLb:setColor(G_ColorWhite)
                        statusColor = G_ColorWhite
                    end
                    local taskStatusLb = GetTTFLabelWrap(statusStr,G_getLS(22,18),CCSizeMake(150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                    taskStatusLb:setAnchorPoint(ccp(0.5,0.5))
                    taskStatusLb:setPosition(scheduleLb:getPositionX(),(backSprite:getContentSize().height-nameBg:getContentSize().height)/2)
                    taskStatusLb:setColor(statusColor)
                    backSprite:addChild(taskStatusLb)

                    -- 可以领奖但是还没领奖
                    if schedule>=cellData.num and peakArenaVoApi:getTaskRewardTimes(cellIdx)<=0 then
                        if oneKeyItem then
                            oneKeyItem:setEnabled(true)
                        end
                    end
                else
                    local gradeSp = CCSprite:createWithSpriteFrameName(peakArenaVoApi:getGradePic(cellIdx))
                    gradeSp:setAnchorPoint(ccp(0,0.5))
                    gradeSp:setPosition(G_getLS(45,30),backSprite:getContentSize().height/2)
                    backSprite:addChild(gradeSp)

                    local posX = gradeSp:getPositionX() + gradeSp:getContentSize().width + G_getLS(50,30)
                    local posY = backSprite:getContentSize().height/2
                    local iconHeight = 100
                    local rewardLb = GetTTFLabelWrap(getlocal("donateReward"),G_getLS(22,16),CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    rewardLb:setAnchorPoint(ccp(0,0.5))
                    rewardLb:setPosition(posX,posY)
                    rewardLb:setColor(G_subTitleColor)
                    backSprite:addChild(rewardLb)

                    local rewardTb = peakArenaVoApi:getRewardTb(cellData)
                    rewardTb = FormatItem(rewardTb)
                    for k,v in pairs(rewardTb) do
                        local iconSp = G_getItemIcon(v,iconHeight,true,self.layerNum+1,checkTvScroll,nil,nil,nil,nil,nil,iconHeight,20,nil,nil,1)
                        iconSp:setAnchorPoint(ccp(0,0.5))
                        iconSp:setPosition(rewardLb:getPositionX()+rewardLb:getContentSize().width+20+(iconHeight+20)*(k-1),posY)
                        iconSp:setTouchPriority(-(self.layerNum-1)*20-3)
                        backSprite:addChild(iconSp)

                        local numLb = GetTTFLabelWrap("x"..FormatNumber(v.num),G_getLS(20,18),CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                        numLb:setAnchorPoint(ccp(0,0.5))
                        numLb:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconSp:getScale()+10,iconSp:getPositionY())
                        backSprite:addChild(numLb)
                    end
                end
                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded"  then
            end
        end
        local hd1= LuaEventHandler:createHandler(showStoneTvCallBack)
        listTv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth,layer:getContentSize().height-10),nil)
        listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
        listTv:setAnchorPoint(ccp(0,0))
        listTv:setPosition(ccp(0,5))
        listTv:setMaxDisToBottomOrTop(80)
        layer:addChild(listTv)
    end
end

function peakArenaDailyTaskSD:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    spriteController:removePlist("public/acCpem.plist")
    spriteController:removeTexture("public/acCpem.png")

    spriteController:removePlist("public/achglx/achglx.plist")
    spriteController:removeTexture("public/achglx/achglx.png")

    spriteController:removePlist("public/allianceDomain/allianceDomainImage2.plist")
    spriteController:removeTexture("public/allianceDomain/allianceDomainImage2.pvr.ccz")
end





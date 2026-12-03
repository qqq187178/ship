planeControlDialog=commonDialog:new()

function planeControlDialog:new(fromPosIndex)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.mainBg = nil
    self.strongLb = nil--总强度(刷新用)
    self.selectBorderSp = nil
    self.fromPosIndex = fromPosIndex--点击过载装置界面中哪个位置跳转过来的
    self.selectPosIndex = fromPosIndex
    self.changePartFlag = nil--所选位置已装配零件时默认展示详情/升级/强化，changePartFlag == true时显示可装配零件列表
    
    self.contentBg = nil
    --零件详情按钮组
    self.tabBtn = nil
    self.allNewTabs = nil
    self.contentCloseBtn = nil

    --二级按钮
    spriteController:addPlist("public/acCpem.plist")
    spriteController:addTexture("public/acCpem.png")

    return nc
end

--设置对话框里的tableView
function planeControlDialog:initTableView()
    self.panelLineBg:setVisible(false)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.mainBg = CCSprite:create("public/plane/planeOLlotteryBg.jpg")
    spriteController:addTexture("public/plane/planeOLlotteryBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.mainBg:setAnchorPoint(ccp(0.5,1))
    self.mainBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-84)
    self.bgLayer:addChild(self.mainBg)

    local feijiSp = CCSprite:createWithSpriteFrameName("plane_OL_feiji.png")
    feijiSp:setAnchorPoint(ccp(0.5,0.5))
    feijiSp:setPosition(ccp(self.mainBg:getContentSize().width * 0.5, self.mainBg:getPositionY() - self.mainBg:getContentSize().height * 0.5+50))
    self.bgLayer:addChild(feijiSp)

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,0))
    line:setPosition(ccp(G_VisibleSizeWidth/2,self.mainBg:getPositionY() - self.mainBg:getContentSize().height))
    self.bgLayer:addChild(line)

    local tankX = 60
    local tankY = self.mainBg:getPositionY()-50
    local yOff = 10
    local bottomPosY = 0

    local function clickFunc(object,parm,tag)
        local posIndex = tag-10
        local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(posIndex)
        if unlockFlag == -3 then -- 没用钻石解锁
            local gemNeed = planeOverLoadVoApi:getPosCfgByIndex(posIndex).gems
            local function callFun()
                local function requestCallBack()
                    -- 刷新钻数量
                    local diffGems = playerVoApi:getGems()-gemNeed
                    playerVoApi:setValue("gems",diffGems)
                    
                end
                planeOverLoadVoApi:unlockPos(posIndex,requestCallBack)
            end

            G_checkGem(gemNeed,getlocal("overloadUnlockTip",{gemNeed, posIndex}),self.layerNum,callFun)
            do return end
        end

        if unlockFlag == -2 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alliance_notOpen"),30)
            do return end
        end
        if unlockFlag == -1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_posUnlock_lv",{unLockLv}),30)
            do return end
        end
        if self.selectPosIndex~=posIndex then
            self.selectPosIndex = posIndex
            if self.selectBorderSp then
                local bgSp = tolua.cast(self.bgLayer:getChildByTag(10+self.selectPosIndex),"LuaCCSprite")
                if bgSp then
                    self.selectBorderSp:setPosition(ccp(bgSp:getPositionX(),bgSp:getPositionY()))
                    if self.selectBorderSp:isVisible() == false then
                        self.selectBorderSp:setVisible(true)
                    end
                end
            end
            self.selectedTabIndex = 0
            self.changePartFlag = nil
            self:updateShowContent()
            if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==112)then
                otherGuideMgr:toNextStep(113)
            end
        end
    end

    -- 排列按钮
    for i=1,planeOverLoadVoApi:getPosNums() do
        local bgSp = LuaCCSprite:createWithSpriteFrameName("writeBg.png",clickFunc)
        bgSp:setPosition(tankX,tankY)
        bgSp:setTouchPriority(-(self.layerNum-1)*20-5)
        bgSp:setTag(10+i)
        bgSp:setScale(0.8)
        self.bgLayer:addChild(bgSp,3)

        local numberSp = CCSprite:createWithSpriteFrameName("plane_OL_pos" .. i .. ".png")
        self.bgLayer:addChild(numberSp)
        if i % 2 == 0 then
            numberSp:setAnchorPoint(ccp(1,1))
            numberSp:setPosition(ccp(tankX-bgSp:getContentSize().width*0.8*0.5-10,tankY+bgSp:getContentSize().height*0.8*0.5))

            tankY = tankY - 80 - yOff
            tankX = 60
        else
            numberSp:setAnchorPoint(ccp(0,1))
            numberSp:setPosition(ccp(tankX+bgSp:getContentSize().width*0.8*0.5+10,tankY+bgSp:getContentSize().height*0.8*0.5))

            tankX = self.bgLayer:getContentSize().width - 60
        end
        bottomPosY = bgSp:getPositionY()
        
        local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(i)
        if unlockFlag == 0 then
            local tipSp = CCSprite:createWithSpriteFrameName("NumBg.png")
            tipSp:setAnchorPoint(ccp(1,1))
            tipSp:setPosition(ccp(bgSp:getContentSize().width,bgSp:getContentSize().height))
            bgSp:addChild(tipSp,2)
            tipSp:setTag(102)
            tipSp:setVisible(false)
            self:updatePosSp(i)
        else
            local lockPng
            if unlockFlag == -2 then
                lockPng = "plane_OL_noOpen.png"
            else
                lockPng = "new_lock_icon.png"
            end
            local lockSp = CCSprite:createWithSpriteFrameName(lockPng)
            lockSp:setAnchorPoint(ccp(0.5,0.5))
            lockSp:setPosition(bgSp:getContentSize().width/2,bgSp:getContentSize().height/2)
            bgSp:addChild(lockSp)  
            lockSp:setTag(106)
        end
    end

    -- 显示选择圈
    self.selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
    self.selectBorderSp:setAnchorPoint(ccp(0.5,0.5))
    self.selectBorderSp:setVisible(false)
    self.bgLayer:addChild(self.selectBorderSp,10)
    self.selectBorderSp:setScale(84/self.selectBorderSp:getContentSize().width)
    if self.selectPosIndex then
        local bgSp = tolua.cast(self.bgLayer:getChildByTag(10+self.selectPosIndex),"LuaCCSprite")
        if bgSp then
            self.selectBorderSp:setPosition(ccp(bgSp:getPositionX(),bgSp:getPositionY()))
            self.selectBorderSp:setVisible(true)
        end
    end

    --总强度
    self.strongLb = GetTTFLabelWrap(getlocal("tactical_total_strong",{planeOverLoadVoApi:getTotalStrong()}),G_t5,CCSizeMake(G_VisibleSizeWidth-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.strongLb:setAnchorPoint(ccp(0.5,0.5))
    self.strongLb:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight-120))
    self.bgLayer:addChild(self.strongLb)

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("plane2_part_info1"),getlocal("plane2_part_info2")}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0,0.5))
    local infoMenu = CCMenu:createWithItem(infoItem)
    infoMenu:setPosition(G_VisibleSizeWidth - 200,G_VisibleSizeHeight-120)
    infoMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(infoMenu)

    local function closeSelfDialog()
        self:close()
    end
    --仓库
    local function onBagFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeOverLoadVoApi:showDeviceDialog(self.layerNum+1,1,true)
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.2),CCCallFunc:create(closeSelfDialog)))
    end
    local bagItem = GetButtonItem("plane_OL_btn2.png","plane_OL_btn2Down.png","plane_OL_btn2Down.png",onBagFunc,nil,getlocal("help3_t1_t7"),G_getLS(25,20))
    bagItem:setPosition(ccp(self.bgLayer:getContentSize().width/2-120,bottomPosY-20))

    --抽奖
    local sp1=CCSprite:createWithSpriteFrameName("plane_OL_btn2.png")
    sp1:setFlipX(true)
    local sp2=CCSprite:createWithSpriteFrameName("plane_OL_btn2Down.png")
    sp2:setFlipX(true)
    local sp3=CCSprite:createWithSpriteFrameName("plane_OL_btn2Down.png")
    sp3:setFlipX(true)

    local function onLotteryFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        planeOverLoadVoApi:showGetDialog(self.layerNum+1)
    end
    local lotteryItem=CCMenuItemSprite:create(sp1,sp2,sp3)
    local titleLb=GetTTFLabelWrap(getlocal("plane2_lotteryBtn"),G_getLS(25,20),CCSizeMake(lotteryItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(lotteryItem:getContentSize().width/2,lotteryItem:getContentSize().height/2))
    lotteryItem:addChild(titleLb,6)

    lotteryItem:registerScriptTapHandler(onLotteryFunc)
    lotteryItem:setPosition(ccp(self.bgLayer:getContentSize().width/2+120,bottomPosY-20))

    local btnMenu = CCMenu:createWithItem(bagItem)
    btnMenu:addChild(lotteryItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu)

    self:updateShowContent()

    local function refresh(event,data)
        if data and data.type then
            --data.type 参战接口注释数字
            if data.type == 1 or data.type == 3 or data.type == 4 or data.type == 101 or data.type == 103 or data.type == 104 or data.type == 301 then
                local unlockFlag
                for i=1,planeOverLoadVoApi:getPosNums() do
                    unlockFlag = planeOverLoadVoApi:checkIfUnlockByPos(i)
                    if unlockFlag == 0 then
                        self:updatePosSp(i)
                    end
                end
            end
            self:updateShowContent()
        end
    end
    self.refreshListener=refresh
    eventDispatcher:addEventListener("plane.ol.refresh",refresh)
end

function planeControlDialog:updatePosSp(posIndex)
    if posIndex == nil then
        posIndex = self.selectPosIndex
    end
    if posIndex then
        local bgSp = tolua.cast(self.bgLayer:getChildByTag(10+posIndex),"LuaCCSprite")
        if bgSp then
            local tipSp = tolua.cast(bgSp:getChildByTag(102),"CCSprite")
            if tipSp then
                tipSp:setVisible(planeOverLoadVoApi:hasBestPartForPos(posIndex))
            end
            local partSp = tolua.cast(bgSp:getChildByTag(101),"CCSprite")
            if partSp then
                partSp:removeFromParentAndCleanup(true)
                partSp = nil
            end
            local addSp = tolua.cast(bgSp:getChildByTag(103),"CCSprite")
            if addSp then
                addSp:stopAllActions()
                addSp:removeFromParentAndCleanup(true)
                addSp = nil
            end

            local lockSp = tolua.cast(bgSp:getChildByTag(106),"CCSprite")
            if lockSp then
                local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(posIndex)
                if unlockFlag == 0 then
                    lockSp:removeFromParentAndCleanup(true)
                    lockSp = nil
                end
            end

            local partId = planeOverLoadVoApi:getPartIdByPos(posIndex)
            -- print("~~~~~~~~~~partId: ", posIndex, partId)
            if partId and partId~=0 then
                local partVo = planeOverLoadVoApi:getPartVoById(partId)
                local partSp = partVo:getIcon()
                partSp:setPosition(getCenterPoint(bgSp))
                partSp:setScale(bgSp:getContentSize().height/partSp:getContentSize().height)
                partSp:setTag(101)
                bgSp:addChild(partSp,1)
            else
                local addSp = CCSprite:createWithSpriteFrameName("plane_OL_addPart.png")
                addSp:setPosition(getCenterPoint(bgSp))
                bgSp:addChild(addSp)
                addSp:setTag(103)
                -- 忽隐忽现
                local fade1 = CCFadeTo:create(0.8,55)
                local fade2 = CCFadeTo:create(0.8,255)
                local seq = CCSequence:createWithTwoActions(fade1,fade2)
                local repeatEver = CCRepeatForever:create(seq)
                addSp:runAction(repeatEver)
            end
        end
    end
end

function planeControlDialog:updateShowContent()
    if self.selectPosIndex == nil then
        if self.tabBtn then
            self.tabBtn:setPositionX(G_VisibleSizeWidth + 100)
        end
        if self.contentCloseBtn then
            self.contentCloseBtn:setPositionX(G_VisibleSizeWidth+200)
        end
        self:showTotalAtt()
    else
        self:showContentByPos()
    end
    if self.strongLb then
        self.strongLb:setString(getlocal("tactical_total_strong",{planeOverLoadVoApi:getTotalStrong()}))
    end
end

--属性总览
function planeControlDialog:showTotalAtt()
    if self.contentBg then
        self.contentBg:removeAllChildrenWithCleanup(true)
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setAnchorPoint(ccp(0.5,0))
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth - 20,self.mainBg:getPositionY()-self.mainBg:getContentSize().height-20))
    self.contentBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 20))
    self.bgLayer:addChild(self.contentBg,10)
    self.contentBg:setOpacity(0)

    local posY = self.contentBg:getContentSize().height

    local bgSp = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(self.contentBg:getContentSize().width*0.5, posY)
    self.contentBg:addChild(bgSp)

    local titleLb = GetTTFLabel(getlocal("battlebuff_overview"), G_t5)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(bgSp:getContentSize().width * 0.5, bgSp:getContentSize().height * 0.5)
    bgSp:addChild(titleLb)

    posY = posY - bgSp:getContentSize().height - 10 - 25
    local attTb = planeOverLoadVoApi:getTotalAtt(true)
    local showAttTb = planeOverLoadVoApi:getShowAttCfg()
    if SizeOfTable(showAttTb) > 0 then  
        local buffKey,buffStrTb
        local len = SizeOfTable(showAttTb)
        local spaceX = 50
        local lbX=0
        local showW=0
        local lineH = 0
        for i=1,len do
            buffKey = G_getBuffKeyById(showAttTb[i])
            if buffKey then
                if attTb[showAttTb[i]] == nil then
                    attTb[showAttTb[i]] = 0
                end
                buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,attTb[showAttTb[i]])
                if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                    local attValueLb
                    if attTb[showAttTb[i]] > 0 then
                        attValueLb = GetTTFLabel("+"..buffStrTb[2],G_t13)
                    else
                        attValueLb = GetTTFLabel("+"..buffStrTb[2],G_t5)
                    end

                    if i % 2 == 0 then
                        lbX = self.contentBg:getContentSize().width * 0.5 + spaceX
                    else
                        lbX = spaceX
                    end

                    local attLb=GetTTFLabel(buffStrTb[1],G_t7)
                    attLb:setAnchorPoint(ccp(0,0.5))
                    self.contentBg:addChild(attLb)

                    showW = self.contentBg:getContentSize().width * 0.5 - spaceX

                    if attValueLb:getContentSize().width + attLb:getContentSize().width > showW then
                        attLb = GetTTFLabelWrap(buffStrTb[1],G_t7,CCSizeMake(showW-attValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    end

                    attLb:setPosition(ccp(lbX,posY))

                    attValueLb:setAnchorPoint(ccp(0.5,0.5))
                    attValueLb:setPosition(attLb:getPositionX()+attLb:getContentSize().width+(showW - attLb:getContentSize().width) * 0.5,posY)
                    self.contentBg:addChild(attValueLb)
                    
                    if buffStrTb[3] then 
                        local iconSp = CCSprite:createWithSpriteFrameName(buffStrTb[3])
                        iconSp:setAnchorPoint(ccp(1,0.5))
                        iconSp:setPosition(lbX-2,posY)
                        iconSp:setScale(40/iconSp:getContentSize().height)
                        self.contentBg:addChild(iconSp)
                    end
                    if i % 2 == 0 then
                        posY = posY - 50
                    end
                end
            end
        end
        if len % 2 > 0 then
            posY = posY - 25
        end
    else
        local noTip=GetTTFLabelWrap(getlocal("tactical_pos_addAtt_no"),G_t5,CCSizeMake(self.contentBg:getContentSize().width - 40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        noTip:setAnchorPoint(ccp(0.5,1))
        noTip:setPosition(self.contentBg:getContentSize().width*0.5,posY)
        self.contentBg:addChild(noTip)

        posY = posY - self.contentBg:getContentSize().height
    end
    
    posY = posY - 10

    local tvPosY = 20
    if planeOverLoadVoApi:checkIfHasPartCanPosed() == true then
        local function touchHandler()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            planeOverLoadVoApi:partPosedOneKey()
        end
        
        local deviceBtn = GetButtonItem("allianceQuitBtn.png","allianceQuitBtn_Down.png","allianceQuitBtn_Down.png", touchHandler, nil, getlocal("accessory_equipAll"),G_getLS(25,20))
        local deviceMenu = CCMenu:createWithItem(deviceBtn)
        deviceMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        deviceMenu:setPosition(self.contentBg:getContentSize().width * 0.5, 40)
        self.contentBg:addChild(deviceMenu)

        tvPosY = 90
    end
end

function planeControlDialog:getSuitTvHeight(idx,effectIndexTb)
    local cellHeight = 0
    local suitTbCfg = planeOverLoadVoApi:getSuitCfgByIndex(idx+1)
    if suitTbCfg then
        local fontSize = G_getLS(20,18)
        for i=1,SizeOfTable(suitTbCfg) do
            local effectedIndex = effectIndexTb[idx+1][i]
            if effectedIndex > 0 then
                local suitCfg = suitTbCfg[i]
                local descStr = planeOverLoadVoApi:getSuitDescByCfg(suitCfg)
                local effectLb = GetTTFLabel(descStr,fontSize)
                if effectLb:getContentSize().width > G_VisibleSizeWidth - 60 then
                    effectLb = GetTTFLabelWrap(descStr,fontSize,CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                end

                cellHeight = cellHeight + effectLb:getContentSize().height + 10

                local descLb = GetTTFLabel(getlocal("plane2_suit_title"..(idx+1),{suitCfg.needNum}),fontSize)
                if descLb:getContentSize().width > G_VisibleSizeWidth - 60 then
                    descLb = GetTTFLabelWrap(getlocal("plane2_suit_title"..(idx+1),{suitCfg.needNum}),fontSize,CCSizeMake(G_VisibleSizeWidth - 60,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                end

                cellHeight = cellHeight + descLb:getContentSize().height + 10
            end
        end
    end
    return cellHeight
end

function planeControlDialog:showContentByPos() 
    if self.contentCloseBtn == nil then
        local function close()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if self.changePartFlag ~= true then
                self.selectPosIndex = nil
                if self.selectBorderSp and self.selectBorderSp:isVisible() == true then
                    self.selectBorderSp:setVisible(false)
                end
            end
            self.selectedTabIndex = 0
            self.changePartFlag = nil
            self:updateShowContent()
        end
        local closeBtnItem = GetButtonItem("plane_OL_exit.png","plane_OL_exitDown.png","plane_OL_exitDown.png",close,nil,nil,nil)
        closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
        self.contentCloseBtn = CCMenu:createWithItem(closeBtnItem)
        self.contentCloseBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.contentCloseBtn:setPosition(ccp(G_VisibleSizeWidth-30,self.mainBg:getPositionY()-self.mainBg:getContentSize().height-32))
        self.bgLayer:addChild(self.contentCloseBtn,12)
    else
        self.contentCloseBtn:setPositionX(G_VisibleSizeWidth-30)
    end

    local partId = planeOverLoadVoApi:getPartIdByPos(self.selectPosIndex)
    if partId and partId ~= 0 and self.changePartFlag ~= true then
        if self.tabBtn == nil then
            local tabTb = {getlocal("playerInfo"),getlocal("upgradeBuild"),getlocal("upgrade")}
            self.tabBtn=CCMenu:create()
            local tabIndex=0
            self.allNewTabs = {}
            local btnSpaceW = (G_VisibleSizeWidth - 70)/SizeOfTable(tabTb)
            local function tabClick(idx)
                self:tabClick(idx)
            end
            for k,v in pairs(tabTb) do
                local tabBtnItem = CCMenuItemImage:create("ac_cpem_tab2.png", "ac_cpem_tab1.png", "ac_cpem_tab1.png")
                tabBtnItem:setAnchorPoint(CCPointMake(0.5,1))
                tabBtnItem:registerScriptTapHandler(tabClick)
                tabBtnItem:setPosition(btnSpaceW * (tabIndex+0.5),0)

                local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
                tabBtnItem:addChild(lb,1)
                lb:setTag(31)

                self.allNewTabs[k]=tabBtnItem
                self.tabBtn:addChild(tabBtnItem)
                tabBtnItem:setTag(tabIndex)
                tabIndex=tabIndex+1
            end
            self.tabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
            self.tabBtn:setPosition(0,self.mainBg:getPositionY()-self.mainBg:getContentSize().height-10)
            self.bgLayer:addChild(self.tabBtn,11)
            self.selectedTabIndex = 0
        else
            self.tabBtn:setPositionX(0)
        end
        --优化：零件强化的切页不要变为突破，统一为强化即可。
        -- local partVo = planeOverLoadVoApi:getPartVoById(partId)
        -- if partVo then
        --     local evolutionFlag,need = partVo:checkIfCanUpEvolution()
        --     local tabBtnLabel=tolua.cast(self.allNewTabs[3]:getChildByTag(31),"CCLabelTTF")
        --     if tabBtnLabel then
        --         if evolutionFlag == -4 then
        --             tabBtnLabel:setString(getlocal("upgrade"))
        --         else
        --             tabBtnLabel:setString(getlocal("breakthrough"))    
        --         end
        --     end
        -- end

        self:tabClick(self.selectedTabIndex,false)
    else--选择零件装配
        if self.tabBtn then
            self.tabBtn:setPositionX(G_VisibleSizeWidth + 100)
        end
        self:selectPart()
    end
end

function planeControlDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allNewTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_subTabTitleColorSelected)
         else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_subTabTitleColorUnselected)
         end
    end
    self:updatePart()
end

--根据当前所选按钮刷新零件信息
function planeControlDialog:updatePart()
    if self.contentBg then
        self.contentBg:removeAllChildrenWithCleanup(true)
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setAnchorPoint(ccp(0.5,0))
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth - 20,self.mainBg:getPositionY()-self.mainBg:getContentSize().height-20))
    self.contentBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 20))
    self.bgLayer:addChild(self.contentBg,10)
    self.contentBg:setOpacity(0)

    if self.selectPosIndex == nil or self.changePartFlag == true then
        do return end
    end
    local partId = planeOverLoadVoApi:getPartIdByPos(self.selectPosIndex)
    local iconX,iconY = 80,self.contentBg:getContentSize().height - 120
    local partVo = planeOverLoadVoApi:getPartVoById(partId)
    if partVo == nil then
        do return end
    end
    local partIcon = partVo:getIcon()
    if partIcon then
        partIcon:setAnchorPoint(ccp(0.5,0.5))
        partIcon:setPosition(ccp(iconX,iconY))
        self.contentBg:addChild(partIcon)
    end

    local nameX = iconX+partIcon:getContentSize().width*0.5+10
    local maxW = self.contentBg:getContentSize().width - nameX - 210
    local partName = GetTTFLabel(partVo:getName(),G_t5)
    if partName:getContentSize().width > maxW then
        partName = GetTTFLabelWrap(partVo:getName(),G_t5,CCSizeMake(maxW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    end
    partName:setAnchorPoint(ccp(0,1))
    partName:setPosition(nameX,iconY+partIcon:getContentSize().height*0.5-5)
    self.contentBg:addChild(partName)
    partName:setColor(planeOverLoadVoApi:getNameColorByIndex(partVo:getColor()))

    if partVo:isLock() == true then
        local lockLb=GetTTFLabelWrap(getlocal("plane2_part_locked"),G_t13,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        lockLb:setAnchorPoint(ccp(0,0.5))
        lockLb:setPosition(ccp(nameX + partName:getContentSize().width+4,partName:getPositionY()-partName:getContentSize().height * 0.5))
        self.contentBg:addChild(lockLb)
    end

    local strongStr = getlocal("superEquip_infoStrong",{partVo:getStrong()})
    local strongLb = GetTTFLabel(strongStr,G_t5)
    if strongLb:getContentSize().width > 200 then
        strongLb = GetTTFLabelWrap(strongStr,G_t5,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    end
    strongLb:setAnchorPoint(ccp(0,0))
    strongLb:setPosition(ccp(nameX, iconY-partIcon:getContentSize().height*0.5+5))
    self.contentBg:addChild(strongLb)
    
    local fontSize = G_getLS(20,18)
    local titleStr1,titleStr2
    local valueTypeStr,curValue,nextValue--升级/强化/突破后改变的属性
    local curAtt = partVo:getAddAttBase()--当前属性
    local nextAtt--下级或下阶属性
    local isMax = false
    if partVo:getLv() >= planeOverLoadVoApi:getPartMaxLevel() and partVo:checkIfCanUpEvolution() == -3 then
        isMax = true
    end
    local cost--升级强化消耗
    local touchHandler
    local btnIsEnabled,btnIsShow = true,true
    local btnStr,btnPosX,btnPosY
    if self.selectedTabIndex == 0 then--详情
        titleStr1 = getlocal("newhero_level_up_cur")
        titleStr2 = getlocal("plane2_sub_title2")
        touchHandler = function ( ... )
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            -- print("~~~点击更换零件")
            self.changePartFlag = true
            self:updateShowContent()
        end
        btnStr = getlocal("armorMatrix_change")
        if planeOverLoadVoApi:checkIfPartCanPosed(self.selectPosIndex) == 0 then
            btnIsShow = false
        end
        if G_VisibleSizeHeight > 960 then
            btnPosX = self.contentBg:getContentSize().width * 0.5
        else
            btnPosY = iconY
        end
    elseif self.selectedTabIndex == 1 then--升级
        titleStr1 = getlocal("newhero_level_up_cur")
        valueTypeStr = getlocal("RankScene_level")
        curValue = partVo:getLv()
        if curValue < planeOverLoadVoApi:getPartMaxLevel() then
            titleStr1 = getlocal("newhero_level_up_next")
            titleStr2 = getlocal("newhero_skill_up_need")
            nextValue = curValue + 1
            nextAtt = partVo:getAddAttBase(true)
            cost = partVo:getUpLvCost()
            btnIsEnabled = partVo:checkIfCanUpLv() == 1 and true or false
        
            local function upLvCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alien_tech_upgrade_success"),30)
                self:updatePart()
                self:updatePosSp()
            end
            touchHandler = function ( ... )
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                -- print("~~~点击升级零件")
                planeOverLoadVoApi:partUpLv(partVo:getId(),upLvCallBack)
            end
            btnStr = getlocal("upgradeBuild")
        else
            btnIsShow = false
        end
    else
        local evolutionFlag,need = partVo:checkIfCanUpEvolution()
        if evolutionFlag > -4 then--突破
            if evolutionFlag == -3 then--已突破至满级
                local maxLv=GetTTFLabel(getlocal("alliance_lvmax"),G_t13)
                maxLv:setAnchorPoint(ccp(0.5,0.5))
                maxLv:setPosition(self.contentBg:getContentSize().width*0.75,iconY)
                self.contentBg:addChild(maxLv)

                titleStr1 = getlocal("newhero_level_up_cur")
                btnIsShow = false
            else
                titleStr1 = getlocal("newhero_level_up_next")
                titleStr2 = getlocal("plane2_part_break_cost")
                valueTypeStr = getlocal("plane2_part_maxLv")
                curValue = partVo:getMaxLv()
                nextValue = partVo:getMaxLvHigeColor()
                nextAtt = partVo:getAddAttTbHigeColor()
                cost = partVo:getEvolutionCost()
                btnIsEnabled = (evolutionFlag == 1 or evolutionFlag == -2) and true or false

                local function evolutionCallBack()
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_evolution_success"),30)
                    self:updatePart()
                    self:updatePosSp()
                end

                touchHandler = function ( ... )
                    if G_checkClickEnable() == false then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if evolutionFlag == -2 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_break_error",{partVo:getName(),need}),30)
                    elseif evolutionFlag == -1 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30403"),30)
                    elseif evolutionFlag == 0 then
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30406"),30)
                    elseif evolutionFlag == 1 then
                        planeOverLoadVoApi:partEvolution(partVo:getId(),evolutionCallBack)
                    end
                end
                btnStr = getlocal("breakthrough")

                local function onTips()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local highId = partVo:getHigeCfg()
                    print("~~~~~~~~highId: ", highId)
                    if highId then
                        planeOverLoadVoApi:showPartBreakSDialog(partVo:getId(),self.layerNum+1)
                    end
                end
                local sp1=CCSprite:createWithSpriteFrameName("accessory_noticeBtn.png")
                sp1:setScale(1.2)
                local sp2=CCSprite:createWithSpriteFrameName("accessory_noticeBtn.png")
                local tipItem=CCMenuItemSprite:create(sp1,sp2,sp1)
                tipItem:registerScriptTapHandler(onTips)

                local tipMenu=CCMenu:createWithItem(tipItem)
                tipMenu:setTouchPriority(-(self.layerNum-1)*20-2)
                tipMenu:setPosition(ccp(self.contentBg:getContentSize().width - 100,iconY))
                self.contentBg:addChild(tipMenu)
                local noticeLb=GetTTFLabelWrap(getlocal("accessory_evolution_notice"),fontSize,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                noticeLb:setAnchorPoint(ccp(0.5,1))
                noticeLb:setPosition(ccp(tipMenu:getPositionX(),iconY - sp1:getContentSize().height * 0.6 - 10))
                self.contentBg:addChild(noticeLb)
            end
        else--强化
            titleStr1 = getlocal("newhero_level_up_next")
            titleStr2 = getlocal("plane2_part_upRank_cost")
            valueTypeStr = getlocal("plane2_part_rank")
            curValue = partVo:getRank()
            nextValue = partVo:getNextRank()
            nextAtt = partVo:getAddAttBase(nil,true)
            cost = partVo:getUpRankCost()
            btnIsEnabled = partVo:checkIfCanUpRank() == 1 and true or false
            local function upRankCallBack()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("accessory_upgrade_success"),30)
                self:updatePart()
                self:updatePosSp()
            end
            touchHandler = function ( ... )
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                -- print("~~~点击强化零件")
                local upRankFlag = partVo:checkIfCanUpRank()
                if upRankFlag == 1 then
                    planeOverLoadVoApi:partUpRank(partVo:getId(),upRankCallBack)
                elseif upRankFlag == 0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30406"),30)
                elseif upRankFlag == -1 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage30402"),30)
                end
            end
            btnStr = getlocal("upgrade")
        end
    end
    
    local posY = self.contentBg:getContentSize().height - 180
    if titleStr1 then
        local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        if barBg1 then
            barBg1:setAnchorPoint(ccp(0, 1))
            barBg1:setPosition(20, posY)
            self.contentBg:addChild(barBg1)

            local tLb = GetTTFLabelWrap(titleStr1,fontSize,CCSizeMake(barBg1:getContentSize().width - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            tLb:setAnchorPoint(ccp(0,0.5))
            tLb:setPosition(10,barBg1:getContentSize().height*0.5)
            barBg1:addChild(tLb)

            posY = posY - barBg1:getContentSize().height 
        end
    end
    if valueTypeStr and curValue then
        local valueTypeLb = GetTTFLabelWrap(valueTypeStr,fontSize,CCSizeMake(self.contentBg:getContentSize().width*0.5 - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        posY = posY - valueTypeLb:getContentSize().height * 0.5 - 10
        valueTypeLb:setAnchorPoint(ccp(0,0.5))
        valueTypeLb:setPosition(30,posY)
        self.contentBg:addChild(valueTypeLb)
        
        local curValueLb = GetTTFLabel(tostring(curValue),fontSize)
        curValueLb:setAnchorPoint(ccp(0,0.5))
        curValueLb:setPosition(self.contentBg:getContentSize().width*0.5,posY)
        self.contentBg:addChild(curValueLb)
        if isMax == true then
            local maxLb = GetTTFLabel(getlocal("hero_honor_level_max"),fontSize)
            maxLb:setAnchorPoint(ccp(0,0.5))
            maxLb:setPosition(curValueLb:getPositionX()+ curValueLb:getContentSize().width,posY)
            self.contentBg:addChild(maxLb)
        elseif nextValue then
            local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
            arrowSp:setAnchorPoint(ccp(0,0.5))
            self.contentBg:addChild(arrowSp)
            arrowSp:setPosition(curValueLb:getPositionX()+ curValueLb:getContentSize().width + 10,posY)

            local nextValueLb = GetTTFLabel(tostring(nextValue),fontSize)
            nextValueLb:setAnchorPoint(ccp(0,0.5))
            nextValueLb:setPosition(arrowSp:getPositionX()+ arrowSp:getContentSize().width + 10,posY)
            self.contentBg:addChild(nextValueLb)
        end
        posY = posY - valueTypeLb:getContentSize().height * 0.5 - 10
    end

    if curAtt and SizeOfTable(curAtt) > 0 then
        local buffKey,buffStrTb,nextBuffStrTb
        local attX,attY
        for k,v in pairs(curAtt) do
            buffKey = G_getBuffKeyById(k)
            if buffKey then
                buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
                if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                    
                    local attLb=GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(self.contentBg:getContentSize().width*0.5 - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    attX = 30
                    attY = posY-attLb:getContentSize().height*0.5-10
                    attLb:setAnchorPoint(ccp(0,0.5))
                    self.contentBg:addChild(attLb)
                    attLb:setPosition(ccp(attX,attY))

                    attX = self.contentBg:getContentSize().width * 0.5
                    local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
                    attValueLb:setAnchorPoint(ccp(0,0.5))
                    attValueLb:setPosition(attX,attY)
                    self.contentBg:addChild(attValueLb)

                    attX = attX+attValueLb:getContentSize().width
                    if isMax == true then
                        local maxLb = GetTTFLabel(getlocal("hero_honor_level_max"),fontSize)
                        maxLb:setAnchorPoint(ccp(0,0.5))
                        maxLb:setPosition(attX,attY)
                        self.contentBg:addChild(maxLb)
                    elseif nextAtt and nextAtt[k] then
                        nextBuffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,nextAtt[k])
                        if nextBuffStrTb and SizeOfTable(nextBuffStrTb) > 1 then
                            attX = attX + 10
                            local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
                            arrowSp:setAnchorPoint(ccp(0,0.5))
                            self.contentBg:addChild(arrowSp)
                            arrowSp:setPosition(attX,attY)
                            
                            attX = attX+arrowSp:getContentSize().width+10
                            local attNextValueLb=GetTTFLabel(nextBuffStrTb[2],fontSize)
                            attNextValueLb:setAnchorPoint(ccp(0,0.5))
                            attNextValueLb:setPosition(attX,attY)
                            self.contentBg:addChild(attNextValueLb)
                            attNextValueLb:setColor(G_ownedColor)
                        end
                    end
                    posY = posY - attLb:getContentSize().height - 20
                end
            end
        end
    end

    if titleStr2 then
        local barBg2 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
        if barBg2 then
            barBg2:setAnchorPoint(ccp(0, 1))
            barBg2:setPosition(20, posY)
            self.contentBg:addChild(barBg2)

            local tLb = GetTTFLabelWrap(titleStr2,fontSize,CCSizeMake(barBg2:getContentSize().width - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            tLb:setAnchorPoint(ccp(0,0.5))
            tLb:setPosition(10,barBg2:getContentSize().height*0.5)
            barBg2:addChild(tLb)
            posY = posY - barBg2:getContentSize().height
        end
    end

    if cost then
        local iconSize = 80
        local iconX = 30 + iconSize * 0.5
        local iconY = posY - 50
        for k,v in pairs(cost) do
            --G_dayin(v)
            local icon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
            if icon then
                icon:setAnchorPoint(ccp(0.5,0.5))
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                icon:setPosition(ccp(iconX, iconY))
                self.contentBg:addChild(icon)
            end

            local hadNum = 0
            local getList = {}
            table.insert(getList,{"overload","lottery"})--抽奖获取
            -- table.insert(getList,{"overload","overload"})--后续活动产出
            if v.type == "overload" then
                if v.key == "exp" then
                    hadNum = planeOverLoadVoApi:getPartExp()
                elseif v.key == "e1" then
                    hadNum = planeOverLoadVoApi:getE1Num()
                else
                    local olType=string.sub(v.key,1,1)
                    if olType == "c" then--零件
                        local partVo = planeOverLoadVoApi:getPartVoById(v.key)
                        if partVo then
                            hadNum = 1
                        end
                    elseif olType == "f" then--零件碎片
                        local partFragmentVo = planeOverLoadVoApi:getPartFragmentVoById(v.key)
                        if partFragmentVo then
                            hadNum = partFragmentVo:getNum()
                        end
                    elseif olType == "g" then--过载装置
                        local deviceVo = planeOverLoadVoApi:getDeviceVoById(v.key)
                        if deviceVo then
                            hadNum = deviceVo:getNum()
                        end
                    end
                end
            elseif v.type=="p" then
                local proid=(tonumber(v.key) or tonumber(RemoveFirstChar(v.key)))
                hadNum = bagVoApi:getItemNumId(proid)
            end

            local numLb = GetTTFLabel(getlocal("ac_redbagback_lb3",{FormatNumber(hadNum),FormatNumber(v.num)}),fontSize)
            numLb:setAnchorPoint(ccp(0.5,0.5))
            numLb:setPosition(iconX,iconY - 60)
            self.contentBg:addChild(numLb)
            if hadNum < v.num then
                numLb:setColor(G_notOwnedColor)
                local function gotoGetFun(gType,gIndex)
                    if gType == "overload" and gIndex == "lottery" then
                        planeOverLoadVoApi:showGetDialog(self.layerNum+1)
                    end
                end

                local function addCallBack(...)
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    smallDialog:showItemGetTypeDialog(v,hadNum,getList,self.layerNum+1,gotoGetFun)
                end
                local graySp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),addCallBack)
                graySp:setContentSize(CCSizeMake(iconSize,iconSize))
                graySp:setAnchorPoint(ccp(0.5,0.5))
                graySp:setPosition(ccp(iconX, iconY))
                self.contentBg:addChild(graySp)
                graySp:setOpacity(120)
                graySp:setTouchPriority(-(self.layerNum-1)*20-4)

                local addSp=CCSprite:createWithSpriteFrameName("plane_OL_addCost.png")
                addSp:setAnchorPoint(ccp(0.5,0.5))
                graySp:addChild(addSp)
                addSp:setPosition(getCenterPoint(graySp))

            else
                numLb:setColor(G_ownedColor)
            end

            iconX = iconX + iconSize + 20
        end

        if btnPosY == nil then
            btnPosY = iconY
        end
    end
    
    if self.selectedTabIndex == 0 then
        local placeCfg = planeOverLoadVoApi:getPosPlaceCfgByIndex(self.selectPosIndex)--配置数量
        local openNum =  partVo:getPlaceNum()--解锁数量
        local posDeviceTb = planeOverLoadVoApi:getHoleTbByPos(self.selectPosIndex)--装配信息
        local rightX,rightW
        local function closeSelfDialog()
            self:close()
        end
        local function wearHandler(tag,object)
            planeOverLoadVoApi:showDeviceDialog(self.layerNum,0,true,self.selectPosIndex,tag)
            self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.2),CCCallFunc:create(closeSelfDialog)))
        end
        for i=1,SizeOfTable(placeCfg) do
            local placeName = GetTTFLabel(getlocal("plane2_device_type"..placeCfg[i]),fontSize)
            if placeName:getContentSize().width > 400 then
                placeName = GetTTFLabelWrap(getlocal("plane2_device_type"..placeCfg[i]),fontSize,CCSizeMake(400,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            end
            placeName:setAnchorPoint(ccp(0,0.5))
            placeName:setPosition(60,posY - 20)
            self.contentBg:addChild(placeName)
            placeName:setColor(G_ColorBlue)

            rightX = placeName:getPositionX() + placeName:getContentSize().width + 10
            rightW = self.contentBg:getContentSize().width - rightX - 10

            -- print("~~~~~~~~`placeCfg: ", openNum, i, posDeviceTb[i])
            local picName,iconAlpha
            if openNum < i then--未解锁
                picName = "plane_OL_place_t"..placeCfg[i].."_lock.png"
                iconAlpha = 1

                local unlockLb = GetTTFLabelWrap(getlocal("plane2_placeUnlock",{getlocal("plane2_color_"..(i+1))}),fontSize,CCSizeMake(rightW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                unlockLb:setAnchorPoint(ccp(0,0.5))
                unlockLb:setPosition(rightX,placeName:getPositionY())
                self.contentBg:addChild(unlockLb)
                unlockLb:setColor(G_ColorRed)
            else
                picName = "plane_OL_place_t"..placeCfg[i]..".png"
                if posDeviceTb and posDeviceTb[i] and posDeviceTb[i] ~= 0 then
                    iconAlpha = 1
                    local deviceVo = planeOverLoadVoApi:getDeviceVoById(posDeviceTb[i])
                    if deviceVo then
                        local addAtt = deviceVo:getAddAtt()
                        if addAtt then
                            for k,v in pairs(addAtt) do
                                local buffKey = G_getBuffKeyById(k)
                                if buffKey then
                                    local buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,v)
                                    if buffStrTb and SizeOfTable(buffStrTb) > 1 then
                                        local attLb=GetTTFLabel(buffStrTb[1],fontSize)
                                        attLb:setAnchorPoint(ccp(0,0.5))
                                        self.contentBg:addChild(attLb)
                                        attLb:setPosition(ccp(rightX,placeName:getPositionY()))

                                        local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
                                        attValueLb:setAnchorPoint(ccp(0,0.5))
                                        self.contentBg:addChild(attValueLb)
                                        attValueLb:setPosition(ccp(rightX+attLb:getContentSize().width +20,placeName:getPositionY()))
                                    end
                                end
                            end
                        end
                    end
                else--未装配
                    iconAlpha = 0.5
                    local wearItem=GetButtonItem("plane_OL_wearBtn.png","plane_OL_wearBtnDown.png","plane_OL_wearBtnDown.png",wearHandler,i,getlocal("alien_tech_wear"),G_getLS(20,18))
                    wearItem:setAnchorPoint(ccp(0,0.5))
                    local wearMenu=CCMenu:createWithItem(wearItem)
                    wearMenu:setPosition(ccp(rightX,placeName:getPositionY()))
                    wearMenu:setTouchPriority(-(self.layerNum-1)*20-5)
                    self.contentBg:addChild(wearMenu)
                end
            end

            placeIcon = CCSprite:createWithSpriteFrameName(picName)
            placeIcon:setOpacity(255*iconAlpha)
            

            placeIcon:setAnchorPoint(ccp(0,0.5))
            placeIcon:setPosition(30,posY - 20)

            -- placeIcon:setScale(20/placeIcon:getContentSize().height)
            self.contentBg:addChild(placeIcon)
            posY = posY - 40
        end
    end
    if btnIsShow == true then
        local doBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png", touchHandler, nil, btnStr,G_t8)
        local doMenu = CCMenu:createWithItem(doBtn)
        doMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        doMenu:setPosition(btnPosX and btnPosX or self.contentBg:getContentSize().width - 100, btnPosY and btnPosY or 50)
        self.contentBg:addChild(doMenu)
        doBtn:setEnabled(btnIsEnabled)
    end
end

--装配零件
function planeControlDialog:selectPart()
    if self.contentBg then
        self.contentBg:removeAllChildrenWithCleanup(true)
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setAnchorPoint(ccp(0.5,0))
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth - 20,self.mainBg:getPositionY()-self.mainBg:getContentSize().height-20))
    self.contentBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 20))
    self.bgLayer:addChild(self.contentBg,10)
    self.contentBg:setOpacity(0)

    local barBg = CCSprite:createWithSpriteFrameName("killRace_header_bg_2.png")
    barBg:setAnchorPoint(ccp(0.5, 1))
    barBg:setPosition(self.contentBg:getContentSize().width * 0.5, self.contentBg:getContentSize().height)
    self.contentBg:addChild(barBg)

    local titleLb = GetTTFLabelWrap(getlocal("plane2_select_part"),G_t5,CCSizeMake(barBg:getContentSize().width - 20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(barBg:getContentSize().width * 0.5,barBg:getContentSize().height * 0.5)
    barBg:addChild(titleLb)

    local posFlag = planeOverLoadVoApi:checkIfPartCanPosed(self.selectPosIndex)
    if posFlag == -1 then -- 没法获取的

    elseif posFlag == 0 then
        local function touchHandler()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            planeOverLoadVoApi:showGetDialog(self.layerNum+1)
        end
        local getBtn = GetButtonItem("allianceQuitBtn.png","allianceQuitBtn_Down.png","allianceQuitBtn_Down.png", touchHandler, nil, getlocal("plane2_goto_get"),G_getLS(25,20))
        local getMenu = CCMenu:createWithItem(getBtn)
        getMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        getMenu:setPosition(self.contentBg:getContentSize().width * 0.5, self.contentBg:getContentSize().height * 0.5)
        self.contentBg:addChild(getMenu)
    else
        local tb,tbType = planeOverLoadVoApi:getPartCanPosedTb(self.selectPosIndex,true)
        if tb and SizeOfTable(tb) > 0 then
            local len = SizeOfTable(tb)
            local num = 4--1行显示图标数量
            local spaceX,spaceY = (self.contentBg:getContentSize().width - 40)/num, 150
            if tbType == 2 then
                spaceY = spaceY + 60
            end
            local iconX = 20 + spaceX * 0.5
            local showIndex
            local tv
            local function eventHandler(handler,fn,idx,cel)
                if fn=="numberOfCellsInTableView" then
                    return math.ceil(len/4)
                elseif fn=="tableCellSizeForIndex" then
                    return  CCSizeMake(self.contentBg:getContentSize().width, spaceY)
                elseif fn=="tableCellAtIndex" then
                    local cell=CCTableViewCell:new()
                    cell:autorelease()
                    
                    if tbType == 1 then--零件
                        local function clickIconBack(iconTag)
                            if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                                if G_checkClickEnable()==false then
                                    do return end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                planeOverLoadVoApi:showPartInfoSDialog(tb,iconTag,self.selectPosIndex,self.layerNum+1)
                                if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==113)then
                                    otherGuideMgr:toNextStep(114)
                                end
                            end
                        end
                        for i=1,num do
                            showIndex = idx * num + i
                            if showIndex <= len then
                                local partId = tb[showIndex]
                                local partVo = planeOverLoadVoApi:getPartVoById(partId)
                                local partIcon = partVo:getIcon(clickIconBack)
                                if partIcon then
                                    partIcon:setAnchorPoint(ccp(0.5,1))
                                    partIcon:setPosition(ccp(iconX,spaceY - 10))
                                    partIcon:setTouchPriority(-(self.layerNum-1)*20-4)
                                    cell:addChild(partIcon)
                                    partIcon:setTag(showIndex)
                                end

                                local partName = GetTTFLabelWrap(partVo:getName(),G_t5,CCSizeMake(spaceX,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                                partName:setAnchorPoint(ccp(0.5,0))
                                partName:setPosition(iconX,10)
                                cell:addChild(partName)
                                partName:setColor(planeOverLoadVoApi:getNameColorByIndex(partVo:getColor()))

                                iconX = iconX + spaceX
                            end
                        end
                    else--零件碎片
                        local function clickIconBack(iconTag)
                            local partFragmentId = tb[iconTag]
                            if partFragmentId then
                                local partFragmentVo = planeOverLoadVoApi:getPartFragmentVoById(partFragmentId)
                                if partFragmentVo then
                                    planeOverLoadVoApi:showPartFInfoSDialog2(partFragmentId,partFragmentVo:getNum(),self.layerNum+1)
                                end
                            end
                        end
                        local function composeCallBack( ... )
                            -- body
                        end
                        local function composeFunc(tag,object)
                            if tv and tv:getScrollEnable()==true and tv:getIsScrolled()==false then
                                if G_checkClickEnable()==false then
                                    do return end
                                else
                                    base.setWaitTime=G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                local partFragmentId = tb[tag]
                                if partFragmentId then
                                    local partId = planeOverLoadVoApi:getPartIdByPos(self.selectPosIndex)
                                    local partFragmentVo = planeOverLoadVoApi:getPartFragmentVoById(partFragmentId)
                                    if partId and partFragmentVo and partId == partFragmentVo:getComponentPartId() then
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_part_setRepeatTip"),30)
                                        do return end
                                    end
                                    planeOverLoadVoApi:partFragmentComposeAndPosed(partFragmentId,self.selectPosIndex,composeCallBack)
                                end
                            end
                        end
                        for i=1,num do
                            showIndex = idx * num + i
                            if showIndex <= len then
                                local partFragmentId = tb[showIndex]
                                local partFragmentVo = planeOverLoadVoApi:getPartFragmentVoById(partFragmentId)
                                local partFragmentIcon = partFragmentVo:getIcon(clickIconBack)
                                if partFragmentIcon then
                                    partFragmentIcon:setAnchorPoint(ccp(0.5,1))
                                    partFragmentIcon:setPosition(ccp(iconX,spaceY - 10))
                                    partFragmentIcon:setTouchPriority(-(self.layerNum-1)*20-4)
                                    cell:addChild(partFragmentIcon)
                                    partFragmentIcon:setTag(showIndex)
                                end

                                local partFragmentName = GetTTFLabelWrap(partFragmentVo:getName(),G_t5,CCSizeMake(spaceX,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
                                partFragmentName:setAnchorPoint(ccp(0.5,0))
                                partFragmentName:setPosition(iconX,40)
                                cell:addChild(partFragmentName)
                                partFragmentName:setColor(planeOverLoadVoApi:getNameColorByIndex(partFragmentVo:getColor()))

                                local composeItem=GetButtonItem("plane_OL_wearBtn.png","plane_OL_wearBtnDown.png","plane_OL_wearBtnDown.png",composeFunc,showIndex,getlocal("alienWeapon_compose"),G_getLS(20,18))
                                local composeMenu=CCMenu:createWithItem(composeItem)
                                composeMenu:setTouchPriority(-(self.layerNum-1)*20-4)
                                composeMenu:setPosition(iconX,20)
                                cell:addChild(composeMenu)

                                iconX = iconX + spaceX
                            end
                        end
                    end
                    
                    return cell
                elseif fn=="ccTouchBegan" then
                    return true
                elseif fn=="ccTouchMoved" then
                elseif fn=="ccTouchEnded"  then
                end
            end

            local function callBack(...)
                return eventHandler(...)
            end
            local hd= LuaEventHandler:createHandler(callBack)
            tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.contentBg:getContentSize().width, barBg:getPositionY() - barBg:getContentSize().height - 30),nil)
            self.contentBg:addChild(tv)
            tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
            tv:setMaxDisToBottomOrTop(20)
            tv:setAnchorPoint(ccp(0,0))
            tv:setPosition(ccp(0,20))
        end
    end
end

function planeControlDialog:tick()
end

function planeControlDialog:dispose()
    eventDispatcher:dispatchEvent("plane.guid.update")
    if self.refreshListener then
        eventDispatcher:removeEventListener("plane.ol.refresh",self.refreshListener)
        self.refreshListener = nil
    end

    spriteController:removePlist("public/acCpem.plist")
    spriteController:removeTexture("public/acCpem.png")
    
    spriteController:removeTexture("public/plane/planeOLlotteryBg.jpg")

    -- if self.fromPosIndex then
    --     planeOverLoadVoApi:showDeviceDialog(self.layerNum,0,true,self.selectPosIndex)
        self.fromPosIndex = nil
    -- end

    self.mainBg = nil
    self.strongLb = nil--总强度(刷新用)
    self.selectBorderSp = nil
    self.selectPosIndex = nil
    self.changePartFlag = nil--所选位置已装配零件时默认展示详情/升级/强化，changePartFlag == true时显示可装配零件列表
    
    self.contentBg = nil
    --零件详情按钮组
    self.tabBtn = nil
    self.allNewTabs = nil
    self.contentCloseBtn = nil
    self=nil
end





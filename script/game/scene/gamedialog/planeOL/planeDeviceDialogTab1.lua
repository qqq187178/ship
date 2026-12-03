planeDeviceDialogTab1={}

function planeDeviceDialogTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.parent = nil
    self.layerNum = nil

    self.selectPosIndex = nil --选中的槽位
    self.selectPlaceIndex = nil--选中的装置孔

    self.attTypeTb = nil--属性分类集合
    self.selectedTabIndex = nil--分属性选择
    self.typeTabBtn = nil--分属性按钮组

    self.infoTabBtn = nil--装置详情按钮组
    self.allSubTabs = nil
    self.selectedSubTabIndex = nil

    self.closeInfoBtn = nil--装置详情的关闭按钮
    self.deviceInfoContent = nil--装置详情背景
    

    self.showPlacedDeviceBgTb = {}--显示装置孔装配信息的面板

    self.deviceTb = nil

    return nc
end

function planeDeviceDialogTab1:init(layerNum,parent,posIndex,placeIndex)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    --首次打开定位到某槽位
    if posIndex then
        local partId = planeOverLoadVoApi:getPartIdByPos(posIndex)
        if partId and partId~=0 then
            self.selectPosIndex = posIndex
            local partVo = planeOverLoadVoApi:getPartVoById(partId)
            if placeIndex and partVo and placeIndex <= partVo:getPlaceNum() then
                self.selectPlaceIndex = placeIndex
            end
        end
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.mainBg = CCSprite:create("public/plane/planeOLDeviceBg.jpg")
    spriteController:addTexture("public/plane/planeOLDeviceBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.mainBg:setAnchorPoint(ccp(0.5,1))
    self.mainBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-84)
    self.bgLayer:addChild(self.mainBg)

    local line = CCSprite:createWithSpriteFrameName("aD_line2.png")
    line:setAnchorPoint(ccp(0.5,0.5))
    line:setPosition(ccp(G_VisibleSizeWidth/2,self.mainBg:getPositionY() - self.mainBg:getContentSize().height))
    self.bgLayer:addChild(line)


    local function onBuffFunc()
        planeOverLoadVoApi:showSuitSDialog(self.layerNum+1)
    end
    local buffItem = GetButtonItem("plane_OL_suitBtn.png","plane_OL_suitBtnDown.png","plane_OL_suitBtnDown.png",onBuffFunc)
    buffItem:setAnchorPoint(ccp(0.5,0.5))
    buffItem:setPosition(ccp(180,0))

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {getlocal("plane2_device_info1"), getlocal("plane2_device_info2"),getlocal("plane2_device_info3")}
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(ccp(self.bgLayer:getContentSize().width - 180,0))
    local btnMenu = CCMenu:createWithItem(buffItem)
    btnMenu:addChild(infoItem)
    btnMenu:setPosition(0,self.bgLayer:getContentSize().height-200)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu)


    local function close()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self.selectPlaceIndex = nil
        if self.placeSelectSp then
            self.placeSelectSp:setVisible(false)
        end
        self:hideDeviceInfoShow()
        self:resetTypeTabBtn()
        self:updateDeviceTb()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    self.closeInfoBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeInfoBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    self.closeInfoBtn:setPosition(ccp(G_VisibleSizeWidth + 999,self.mainBg:getPositionY() - self.mainBg:getContentSize().height - 35))
    self.bgLayer:addChild(self.closeInfoBtn)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.mainBg:getPositionY() - self.mainBg:getContentSize().height - 110),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,20))
    self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    self:showTopContent()

    self:resetTypeTabBtn()
    self:updateDeviceTb()

    return self.bgLayer
end

function planeDeviceDialogTab1:showTopContent()
    local tankX = 60
    local tankY = self.bgLayer:getContentSize().height-220
    local yOff = 20
    local bottomPosY = 0

    -- 显示选择圈
    local selectBorderSp = CCSprite:createWithSpriteFrameName("TeamTankSelected.png")
    selectBorderSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(selectBorderSp,6)
    selectBorderSp:setVisible(false)
    selectBorderSp:setScale(84/selectBorderSp:getContentSize().width)


    self.placeSelectSp = CCSprite:createWithSpriteFrameName("plane_OL_deviceSelect.png")
    self.placeSelectSp:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:addChild(self.placeSelectSp,10)
    self.placeSelectSp:setVisible(false)
    
    local function closeSelfDialog()
        if self.parent and self.parent.close then
            self.parent:close()
        end 
    end
    local function jumpToControl()
        planeOverLoadVoApi:showControlDialog(self.layerNum, self.selectPosIndex)
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.2),CCCallFunc:create(closeSelfDialog)))
    end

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
        local partId = planeOverLoadVoApi:getPartIdByPos(posIndex)
        if partId and partId ~= 0 then
            if self.selectPosIndex~=posIndex then
                self.selectPosIndex = posIndex
                if selectBorderSp then
                    local bgSp = tolua.cast(self.bgLayer:getChildByTag(10+self.selectPosIndex),"LuaCCSprite")
                    if bgSp then
                        selectBorderSp:setPosition(ccp(bgSp:getPositionX(),bgSp:getPositionY()))
                        if selectBorderSp:isVisible() == false then
                            selectBorderSp:setVisible(true)
                        end
                    end
                end
                self:showEquipDevice(nil,self.selectPosIndex)
                self.selectPlaceIndex = nil
                if self.placeSelectSp then
                    self.placeSelectSp:setVisible(false)
                end
                self:hideDeviceInfoShow()
                self:resetTypeTabBtn()
                self:updateDeviceTb()
            end
        else
            jumpToControl()
        end
    end
    
    -- 排列按钮
    for i=1,planeOverLoadVoApi:getPosNums() do
        local bgSp = LuaCCSprite:createWithSpriteFrameName("writeBg.png",clickFunc)
        bgSp:setPosition(tankX,tankY)
        bgSp:setTouchPriority(-(self.layerNum-1)*20-5)
        bgSp:setTag(10+i)
        self.bgLayer:addChild(bgSp,5)
        bgSp:setScale(0.8)

        bottomPosY = bgSp:getPositionY()

        local placeBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
        placeBg:setContentSize(CCSizeMake(bgSp:getContentSize().width-10,30))
        placeBg:setAnchorPoint(ccp(0.5,0))
        placeBg:setPosition(tankX,bgSp:getPositionY() - 40)
        self.bgLayer:addChild(placeBg,7)
        placeBg:setOpacity(0)
        placeBg:setTag(100+i)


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
        
        local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(i)
        if unlockFlag == 0 then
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

    if self.selectPosIndex then
        local bgSp = tolua.cast(self.bgLayer:getChildByTag(10+self.selectPosIndex),"LuaCCSprite")
        if bgSp then
            selectBorderSp:setPosition(ccp(bgSp:getPositionX(),bgSp:getPositionY()))
            selectBorderSp:setVisible(true)
        end
        --初始化显示
        self:showEquipDevice(nil,self.selectPosIndex,self.selectPlaceIndex)
    end

    --一键装配
    local function onEquipFunc()
        local partId = planeOverLoadVoApi:getPartIdByPos(self.selectPosIndex)
        -- 没有装备零件
        if partId and partId~=0 then
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_pos_no_part"),28)
            do return end
        end
        local partVo = planeOverLoadVoApi:getPartVoById(partId)
        -- 可用装置孔数为0
        if partVo:getPlaceNum()<=0 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_pos_no_place"),28)
            do return end
        end

        local deviceTb = planeOverLoadVoApi:getDeviceListByAttType()
        if deviceTb and  SizeOfTable(deviceTb) > 0 then
            local function posedCallBack()
            end
            planeOverLoadVoApi:devicePosedOneKey(self.selectPosIndex,posedCallBack)
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_noDevice_forEquiped"),28)
        end   
    end
    local equipItem = GetButtonItem("plane_OL_btn2.png","plane_OL_btn2Down.png","plane_OL_btn2Down.png",onEquipFunc,nil,getlocal("aw_stone_equip_one_key"),G_getLS(25,18))
    equipItem:setPosition(ccp(self.bgLayer:getContentSize().width/2-120,bottomPosY-20))

    --一键卸下
    local sp1=CCSprite:createWithSpriteFrameName("plane_OL_btn2.png")
    sp1:setFlipX(true)
    local sp2=CCSprite:createWithSpriteFrameName("plane_OL_btn2Down.png")
    sp2:setFlipX(true)
    local sp3=CCSprite:createWithSpriteFrameName("plane_OL_btn2Down.png")
    sp3:setFlipX(true)
    local function onTakeOffFunc()
        local partId = planeOverLoadVoApi:getPartIdByPos(self.selectPosIndex)
        if partId and partId~=0 then
            local partVo = planeOverLoadVoApi:getPartVoById(partId)
            -- 可用装置孔数为0
            if partVo:getPlaceNum()<=0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_pos_no_place"),28)
                do return end
            end
            if planeOverLoadVoApi:checkIfDevicePlaced() == true then
                local function takeOffCallBack()
                    
                end
                planeOverLoadVoApi:deviceTakeOffOneKey(self.selectPosIndex,takeOffCallBack)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_noDevice_forEquiped"),28)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_pos_no_part"),28)
        end
    end
    local takeOffItem = CCMenuItemSprite:create(sp1,sp2,sp3)
    local titleLb=GetTTFLabelWrap(getlocal("aw_stone_take_off_one_key"),G_getLS(25,18),CCSizeMake(takeOffItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setPosition(ccp(takeOffItem:getContentSize().width/2,takeOffItem:getContentSize().height/2))
    takeOffItem:addChild(titleLb,6)

    takeOffItem:registerScriptTapHandler(onTakeOffFunc)
    takeOffItem:setPosition(ccp(self.bgLayer:getContentSize().width/2+120,bottomPosY-20))

    local btnMenu = CCMenu:createWithItem(equipItem)
    btnMenu:addChild(takeOffItem)
    btnMenu:setPosition(ccp(0,0))
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(btnMenu)
end

function planeDeviceDialogTab1:updatePosSp(posIndex)
    if posIndex == nil then
        posIndex = self.selectPosIndex
    end
    if posIndex then
        local bgSp = tolua.cast(self.bgLayer:getChildByTag(10+posIndex),"LuaCCSprite")
        if bgSp then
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
            local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(posIndex)
            if unlockFlag == 0 then

                local lockSp = tolua.cast(bgSp:getChildByTag(106),"CCSprite")
                if lockSp then
                    local unlockFlag,unLockLv = planeOverLoadVoApi:checkIfUnlockByPos(posIndex)
                    if unlockFlag == 0 then
                        lockSp:removeFromParentAndCleanup(true)
                        lockSp = nil
                    end
                end

                local partId = planeOverLoadVoApi:getPartIdByPos(posIndex)
                --print("~~~~~~~~~~partId: ", posIndex, partId)
                if partId and partId~=0 then                    
                    local partVo = planeOverLoadVoApi:getPartVoById(partId)
                    if partVo then
                        local partSp = partVo:getIcon()
                        partSp:setPosition(getCenterPoint(bgSp))
                        partSp:setScale(bgSp:getContentSize().height/partSp:getContentSize().height)
                        partSp:setTag(101)
                        bgSp:addChild(partSp)
                    end
                    if self.selectPosIndex == nil then
                        self.selectPosIndex = posIndex
                    end
                    local placeBg = tolua.cast(self.bgLayer:getChildByTag(100+posIndex),"LuaCCScale9Sprite")
                    if placeBg then
                        planeOverLoadVoApi:addDeviceSmallIcon(placeBg,posIndex)
                    end            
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
end

function planeDeviceDialogTab1:showEquipDevice(refresh,posIndex,placeIndex)
    if posIndex == nil then
        do return end
    end
    local centerBg
    if self.showPlacedDeviceBgTb[posIndex]==nil then
        centerBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
        centerBg:setContentSize(CCSizeMake(400,200))
        centerBg:setAnchorPoint(ccp(0.5,0.5))
        centerBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-330))
        centerBg:setOpacity(255)
        self.bgLayer:addChild(centerBg,8)

        self.showPlacedDeviceBgTb[posIndex] = centerBg

        if refresh==nil then
            refresh = true
        end
    else
        centerBg = self.showPlacedDeviceBgTb[posIndex]
    end

    for k,v in pairs(self.showPlacedDeviceBgTb) do
        if k==self.selectPosIndex then
            v:setPositionX(G_VisibleSizeWidth/2)
            v:setVisible(true)
        else
            v:setPositionX(-9999)
            v:setVisible(false)
        end
    end

    if refresh==true then
        centerBg:removeAllChildrenWithCleanup(true)
        local partId = planeOverLoadVoApi:getPartIdByPos(posIndex)
        local placeCfg = planeOverLoadVoApi:getPosPlaceCfgByIndex(posIndex)
        if partId and partId~=0 and placeCfg then
            local partVo = planeOverLoadVoApi:getPartVoById(partId)
            -- 刷新武器上的宝石孔
            local placeBg = tolua.cast(self.bgLayer:getChildByTag(100+posIndex),"LuaCCScale9Sprite")
            if placeBg then
                planeOverLoadVoApi:addDeviceSmallIcon(placeBg,posIndex)
            end
            local holeTb = planeOverLoadVoApi:getHoleTbByPos(posIndex)
            local placeNum = SizeOfTable(placeCfg)
            local placeType
            local bgPosTb = G_getIconSequencePosx(2,125,centerBg:getContentSize().width/2,placeNum)
            local slotBgTb = {}
            local slotX,slotY
            local function clickPlaceSp2(tagIdx)
                local sIdx = tagIdx-10
                if partVo and partVo:getPlaceNum() >= sIdx then--装置孔已解锁
                    self.selectPlaceIndex = sIdx
                    if self.placeSelectSp then
                        local slotX = G_VisibleSizeWidth/2-200+bgPosTb[self.selectPlaceIndex]
                        local slotY = centerBg:getPositionY()-centerBg:getContentSize().height*0.5
                        if self.selectPlaceIndex==2 then
                            slotY = slotY + centerBg:getContentSize().height*3/4 + 30
                        else
                            slotY = slotY + centerBg:getContentSize().height/4 - 30
                        end
                        --print("~~~~~~~slotX: ", slotX,slotY)
                        self.placeSelectSp:setPosition(slotX,slotY)
                        if self.placeSelectSp:isVisible() == false then
                            self.placeSelectSp:setVisible(true)
                        end
                    end

                    if holeTb[sIdx] and holeTb[sIdx] ~= 0 then--装置孔上已装配过载装置
                        self:showDeviceInfo()
                    else
                        self:hideDeviceInfoShow()
                        self:resetTypeTabBtn()
                        self:updateDeviceTb()
                    end
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("plane2_placeUnlock_lv"),28)
                end
                if slotBgTb[sIdx] then
                    local scale1 = CCScaleTo:create(0.1,0.95,0.95)
                    local scale2 = CCScaleTo:create(0.1,1,1)
                    local seq = CCSequence:createWithTwoActions(scale1,scale2)
                    slotBgTb[sIdx]:runAction(seq)
                end
            end

            local function clickPlaceSp(object,name,tagIdx)
                clickPlaceSp2(tagIdx)
            end
            for i=1,placeNum do
                placeType = placeCfg[i]
                slotX = bgPosTb[i]
                if i==2 then
                    slotY = centerBg:getContentSize().height*3/4 + 30
                else
                    slotY = centerBg:getContentSize().height/4 - 30
                end
                if holeTb[i] and holeTb[i] ~= 0 then
                    local deviceVo = planeOverLoadVoApi:getDeviceVoById(holeTb[i])
                    local iconSp = deviceVo:getIcon(clickPlaceSp2)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
                    iconSp:setAnchorPoint(ccp(0.5,0.5))
                    iconSp:setPosition(ccp(slotX,slotY))
                    iconSp:setTag(10+i)
                    centerBg:addChild(iconSp)
                    slotBgTb[i] = iconSp
                    local addAtt = deviceVo:getAddAtt()
                    if addAtt then
                        for kt,vt in pairs(addAtt) do
                            local buffKey = G_getBuffKeyById(kt)
                            if buffKey then
                                local buffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,vt)
                                local effectLb = GetTTFLabel(buffStrTb[1],G_getLS(20,16))
                                effectLb:setAnchorPoint(ccp(1,1))
                                effectLb:setPosition(ccp(iconSp:getContentSize().width/2,-5))
                                iconSp:addChild(effectLb)

                                local attValueLb = GetTTFLabel("+"..buffStrTb[2],G_getLS(20,16))
                                attValueLb:setAnchorPoint(ccp(0,0.5))
                                attValueLb:setPosition(ccp(effectLb:getPositionX(),effectLb:getPositionY()-effectLb:getContentSize().height * 0.5))
                                iconSp:addChild(attValueLb)
                                attValueLb:setColor(G_ownedColor)
                            end
                        end
                    end
                else
                    local placePic = "plane_OL_place_t"..placeType.."_no.png"
                    local placeSp = LuaCCSprite:createWithSpriteFrameName(placePic,clickPlaceSp)
                    placeSp:setTouchPriority(-(self.layerNum-1)*20-5)
                    placeSp:setAnchorPoint(ccp(0.5,0.5))
                    placeSp:setPosition(ccp(slotX,slotY))
                    placeSp:setTag(10+i)
                    centerBg:addChild(placeSp)
                    slotBgTb[i] = placeSp

                    if partVo and partVo:getPlaceNum() < i then
                        local lockSp = CCSprite:createWithSpriteFrameName("new_lock_icon.png")
                        lockSp:setAnchorPoint(ccp(0.5,0.5))
                        lockSp:setPosition(placeSp:getContentSize().width/2,placeSp:getContentSize().height/2)
                        placeSp:addChild(lockSp)   
                    end
                end
            end
            --初始进来的时候如果指定某已装零件的槽位上的镶嵌孔，则需要传值placeIndex进行初始化
            if placeIndex then
                clickPlaceSp2(10+placeIndex)
            end
        end
    end
end

--重置类型按钮组
function planeDeviceDialogTab1:resetTypeTabBtn()
    if self.typeTabBtn then
        self.typeTabBtn:removeAllChildrenWithCleanup(true)
        self.typeTabBtn:removeFromParentAndCleanup(true)
        self.typeTabBtn = nil
    end
    local placeType
    if self.selectPlaceIndex and self.selectPosIndex then
        local placeCfg = planeOverLoadVoApi:getPosPlaceCfgByIndex(self.selectPosIndex)
        placeType = placeCfg[self.selectPlaceIndex]
        self.closeInfoBtn:setPositionX(G_VisibleSizeWidth - 20)
    else
        self.closeInfoBtn:setPositionX(G_VisibleSizeWidth + 999)
    end

    self.attTypeTb = planeOverLoadVoApi:getDeviceAttTypeTb(placeType)
    self.selectedTabIndex = 0
    local allTabs = {}
    local tabTb = {getlocal("local_war_all")}
    for i=1,SizeOfTable(self.attTypeTb) do
        table.insert(tabTb,self.attTypeTb[i])
    end
    self.typeTabBtn=CCMenu:create()
    local tabIndex=0
    local function tabClick(idx)
        for k,v in pairs(allTabs) do
            if v:getTag()==idx then
                v:setEnabled(false)
                self.selectedTabIndex=idx
                local tabBtnItem = v
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
                if tabBtnLabel then
                    tabBtnLabel:setColor(G_tabTitleColorSelected)
                end
            else
                v:setEnabled(true)
                local tabBtnItem = v
                local tabBtnLabel=tolua.cast(tabBtnItem:getChildByTag(31),"CCLabelTTF")
                if tabBtnLabel then
                    tabBtnLabel:setColor(G_tabTitleColorUnselected)
                end
            end
        end
        self:updateDeviceTb()
    end
    local tabItemSpaceX = (self.bgLayer:getContentSize().width - 20)/math.max(SizeOfTable(tabTb),11)
    for k,v in pairs(tabTb) do
        local tabBtnItem = CCMenuItemImage:create("plane_OL_classBtn.png", "plane_OL_classBtnDown.png","plane_OL_classBtnDown.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,1))
        tabBtnItem:registerScriptTapHandler(tabClick)
        tabBtnItem:setPosition(10 + tabItemSpaceX * (tabIndex+0.5),0)

        local lb
        if k == 1 then
            lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
            tabBtnItem:addChild(lb,1)
            lb:setTag(31)
        else
            local addIcon = CCSprite:createWithSpriteFrameName("plane_OL_device_"..v..".png")
            addIcon:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
            tabBtnItem:addChild(addIcon,1)
            addIcon:setTag(32)
            addIcon:setOpacity(180)
            addIcon:setScale(0.8)
        end
        if tabIndex~=self.selectedTabIndex then
            tabBtnItem:setEnabled(true)
            if lb then
                lb:setColor(G_tabTitleColorUnselected)
            end
        else
            tabBtnItem:setEnabled(false)
            if lb then
                lb:setColor(G_tabTitleColorSelected)
            end
        end
        allTabs[k]=tabBtnItem
        self.typeTabBtn:addChild(tabBtnItem)
        tabBtnItem:setTag(tabIndex)
        tabIndex=tabIndex+1
    end
    self.typeTabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
    self.typeTabBtn:setPosition(0,self.mainBg:getPositionY() - self.mainBg:getContentSize().height - 20)
    self.bgLayer:addChild(self.typeTabBtn)
end

function planeDeviceDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.deviceTb then
            return math.ceil(SizeOfTable(self.deviceTb)/6)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(G_VisibleSizeWidth,120)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellHeight = 120
        local showIndex 
        local id,num
        local function clickCallBack(tag)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                planeOverLoadVoApi:showDevicePageSDialog(self.deviceTb,tag,self.selectPosIndex,self.selectPlaceIndex,self.layerNum+1)
            end
        end
        local spaceX = G_VisibleSizeWidth/6
        for i=1,6 do
            showIndex = idx * 6 + i
            if showIndex <= SizeOfTable(self.deviceTb) then
                id = self.deviceTb[showIndex][1]
                num = self.deviceTb[showIndex][2]
                local deviceVo = planeOverLoadVoApi:getDeviceVoById(id)
                if deviceVo then
                    local dIcon = planeOverLoadVoApi:getDeviceIcon(deviceVo:getCfgId(),deviceVo:getRank(),num,clickCallBack,true,deviceVo:isLock())
                    dIcon:setAnchorPoint(ccp(0.5,1))
                    cell:addChild(dIcon)
                    dIcon:setPosition(ccp(spaceX * (i-0.5),cellHeight-10))
                    dIcon:setTag(showIndex)
                    dIcon:setTouchPriority(-(self.layerNum-1)*20-3)
                end
            else
                local iconBg = CCSprite:createWithSpriteFrameName("plane_OL_deviceBg.png")
                iconBg:setAnchorPoint(ccp(0.5,1))
                cell:addChild(iconBg)
                iconBg:setPosition(ccp(spaceX * (i-0.5),cellHeight-10))
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then
        
    elseif fn=="ccScrollEnable" then
    end
end

function planeDeviceDialogTab1:showDeviceInfo()
    if self.typeTabBtn then
        self.typeTabBtn:setPositionX(-999)
    end
    self.tv:setPositionX(-999)
    self.selectedSubTabIndex = 0
    if self.infoTabBtn == nil then
        local tabTb = {getlocal("playerInfo"),getlocal("upgrade")}
        self.infoTabBtn=CCMenu:create()
        local tabIndex=0
        self.allSubTabs = {}
        local btnSpaceW = (G_VisibleSizeWidth - 80)/SizeOfTable(tabTb)
        for k,v in pairs(tabTb) do
            local tabBtnItem = CCMenuItemImage:create("plane_OL_btn.png", "plane_OL_btnDown.png","plane_OL_btnDown.png")
            tabBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
            local function tabClick(idx)
                self:subTabClick(idx)
            end
            tabBtnItem:registerScriptTapHandler(tabClick)
            tabBtnItem:setPosition(btnSpaceW * (tabIndex+0.5),0)

            local lb=GetTTFLabelWrap(v,G_getLS(20,18),CCSizeMake((self.bgLayer:getContentSize().width-60)/SizeOfTable(tabTb),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
            tabBtnItem:addChild(lb,1)
            lb:setTag(31)
            lb:setColor(G_tabTitleColorUnselected)
            self.allSubTabs[k]=tabBtnItem
            self.infoTabBtn:addChild(tabBtnItem)
            tabBtnItem:setTag(tabIndex)
            tabIndex=tabIndex+1
        end
        self.infoTabBtn:setTouchPriority(-(self.layerNum-1)*20-4)
        self.infoTabBtn:setPosition(0,self.closeInfoBtn:getPositionY())
        self.bgLayer:addChild(self.infoTabBtn)        
    else
        self.infoTabBtn:setPositionX(0)
    end
    self.closeInfoBtn:setPositionX(G_VisibleSizeWidth - 20)
    self:subTabClick(self.selectedSubTabIndex,false)
end

function planeDeviceDialogTab1:subTabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allSubTabs) do
         if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedSubTabIndex=idx
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_subTabTitleColorSelected)
         else
            v:setEnabled(true)
            local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
            tabBtnLabel:setColor(G_subTabTitleColorUnselected)
         end
    end
    self:showDeviceInfoByTab()
end

--装置孔上装配的过载装置信息
function planeDeviceDialogTab1:showDeviceInfoByTab()
    if self.deviceInfoContent then
        self.deviceInfoContent:removeAllChildrenWithCleanup(true)
        self.deviceInfoContent:removeFromParentAndCleanup(true)
        self.deviceInfoContent = nil
    end
    if self.selectPosIndex and self.selectPlaceIndex then
        local holeTb = planeOverLoadVoApi:getHoleTbByPos(self.selectPosIndex)
        local deviceId = holeTb[self.selectPlaceIndex]
        if deviceId then
            local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
            contentBg:setAnchorPoint(ccp(0.5,0))
            contentBg:setContentSize(CCSize(G_VisibleSizeWidth - 20,self.mainBg:getPositionY() - self.mainBg:getContentSize().height - 80))
            contentBg:setPosition(ccp(G_VisibleSizeWidth*0.5, 20))
            self.bgLayer:addChild(contentBg)
            contentBg:setTouchPriority(-(self.layerNum-1)*20-10)
            contentBg:setIsSallow(true)
            contentBg:setOpacity(0)

            self.deviceInfoContent = contentBg

            local iconX,iconY = 80,contentBg:getContentSize().height - 50
            local deviceVo = planeOverLoadVoApi:getDeviceVoById(deviceId)
            if deviceVo then
                local deviceIcon = deviceVo:getIcon()
                if deviceIcon then
                    deviceIcon:setAnchorPoint(ccp(0.5,0.5))
                    deviceIcon:setPosition(ccp(iconX,iconY))
                    contentBg:addChild(deviceIcon)
                end
                local fontSize = G_getLS(20,18)
                local nameX = iconX+deviceIcon:getContentSize().width*0.5+10
                local maxW = contentBg:getContentSize().width - nameX - 210
                local deviceName = GetTTFLabel(deviceVo:getName(),fontSize)
                if deviceName:getContentSize().width > maxW then
                    deviceName = GetTTFLabelWrap(deviceVo:getName(),fontSize,CCSizeMake(maxW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                end
                deviceName:setAnchorPoint(ccp(0,1))
                deviceName:setColor(planeOverLoadVoApi:getNameColorByIndex(deviceVo:getColor()))
                deviceName:setPosition(nameX,iconY+deviceIcon:getContentSize().height*0.5-10)
                contentBg:addChild(deviceName)

                if deviceVo:isLock() == true then
                    local lockLb=GetTTFLabelWrap(getlocal("plane2_part_locked"),fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    lockLb:setAnchorPoint(ccp(0,0.5))
                    lockLb:setPosition(ccp(nameX + deviceName:getContentSize().width+4,deviceName:getPositionY()-deviceName:getContentSize().height * 0.5))
                    contentBg:addChild(lockLb)
                end
                local titleStr1,titleStr2
                local valueTypeStr,curValue,nextValue
                local curAtt = deviceVo:getAddAtt()
                local nextAtt
                local maxRank = false
                if deviceVo:checkIfCanUpRank() == 0 then
                    maxRank = true
                end
                if self.selectedSubTabIndex == 0 then--详情
                    titleStr1 = getlocal("newhero_level_up_cur")
                else--强化
                    titleStr1 = getlocal("newhero_level_up_cur")
                    valueTypeStr = getlocal("plane2_part_rank")
                    curValue = deviceVo:getRank()
                    if maxRank == false then
                        titleStr1 = getlocal("newhero_level_up_next")
                        nextValue = curValue + 1
                        nextAtt = deviceVo:getAddAtt(true)
                    end
                end
                
                local posY = contentBg:getContentSize().height - 100
                if titleStr1 then
                    local barBg1 = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
                    barBg1:setAnchorPoint(ccp(0, 1))
                    barBg1:setPosition(20, posY)
                    contentBg:addChild(barBg1)

                    local tLb = GetTTFLabelWrap(titleStr1,fontSize,CCSizeMake(barBg1:getContentSize().width - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    tLb:setAnchorPoint(ccp(0,0.5))
                    tLb:setPosition(10,barBg1:getContentSize().height*0.5)
                    barBg1:addChild(tLb)

                    posY = posY - barBg1:getContentSize().height 
                end
                if valueTypeStr and curValue then
                    local valueTypeLb = GetTTFLabelWrap(valueTypeStr,fontSize,CCSizeMake(contentBg:getContentSize().width*0.5 - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    posY = posY - valueTypeLb:getContentSize().height * 0.5 - 10
                    valueTypeLb:setAnchorPoint(ccp(0,0.5))
                    valueTypeLb:setPosition(30,posY)
                    contentBg:addChild(valueTypeLb)
                    
                    local curValueLb = GetTTFLabel(tostring(curValue),fontSize)
                    curValueLb:setAnchorPoint(ccp(0,0.5))
                    curValueLb:setPosition(contentBg:getContentSize().width*0.5,posY)
                    contentBg:addChild(curValueLb)
                    if nextValue then
                        local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
                        arrowSp:setAnchorPoint(ccp(0,0.5))
                        contentBg:addChild(arrowSp)
                        arrowSp:setPosition(curValueLb:getPositionX()+ curValueLb:getContentSize().width + 10,posY)

                        local nextValueLb = GetTTFLabel(tostring(nextValue),fontSize)
                        nextValueLb:setAnchorPoint(ccp(0,0.5))
                        nextValueLb:setPosition(arrowSp:getPositionX()+ arrowSp:getContentSize().width + 10,posY)
                        contentBg:addChild(nextValueLb)
                    else
                        local maxLb = GetTTFLabel(getlocal("hero_honor_level_max"),fontSize)
                        maxLb:setAnchorPoint(ccp(0,0.5))
                        maxLb:setPosition(curValueLb:getPositionX()+ curValueLb:getContentSize().width,posY)
                        contentBg:addChild(maxLb)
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
                                local attLb=GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(contentBg:getContentSize().width*0.5 - 30,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                                attX = 30
                                attY = posY-attLb:getContentSize().height*0.5-10
                                attLb:setAnchorPoint(ccp(0,0.5))
                                contentBg:addChild(attLb)
                                attLb:setPosition(ccp(attX,attY))

                                attX = contentBg:getContentSize().width * 0.5
                                local attValueLb=GetTTFLabel(buffStrTb[2],fontSize)
                                attValueLb:setAnchorPoint(ccp(0,0.5))
                                attValueLb:setPosition(attX,attY)
                                contentBg:addChild(attValueLb)

                                attX = attX+ attValueLb:getContentSize().width
                                if maxRank == true then
                                    local maxLb = GetTTFLabel(getlocal("hero_honor_level_max"),fontSize)
                                    maxLb:setAnchorPoint(ccp(0,0.5))
                                    maxLb:setPosition(attX,attY)
                                    contentBg:addChild(maxLb)
                                elseif nextAtt and nextAtt[k] then
                                    nextBuffStrTb = planeOverLoadVoApi:getBuffDesc2(buffKey,nextAtt[k])
                                    if nextBuffStrTb and SizeOfTable(nextBuffStrTb) > 1 then
                                        attX = attX + 10
                                        local arrowSp = CCSprite:createWithSpriteFrameName("accessorySmeltArrow.png")
                                        arrowSp:setAnchorPoint(ccp(0,0.5))
                                        contentBg:addChild(arrowSp)
                                        arrowSp:setPosition(attX,attY)

                                        attX = attX + arrowSp:getContentSize().width +10
                                        local attNextValueLb=GetTTFLabel(nextBuffStrTb[2],fontSize)
                                        attNextValueLb:setAnchorPoint(ccp(0,0.5))
                                        attNextValueLb:setPosition(attX,attY)
                                        contentBg:addChild(attNextValueLb)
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
                    barBg2:setAnchorPoint(ccp(0, 1))
                    barBg2:setPosition(20, posY)
                    contentBg:addChild(barBg2)

                    local tLb = GetTTFLabelWrap(titleStr2,fontSize,CCSizeMake(barBg2:getContentSize().width - 20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
                    tLb:setAnchorPoint(ccp(0,0.5))
                    tLb:setPosition(10,barBg2:getContentSize().height*0.5)
                    barBg2:addChild(tLb)
                    posY = posY - barBg2:getContentSize().height
                end
                
                if self.selectedSubTabIndex == 0 then
                    local strongLb = GetTTFLabel(getlocal("plane_power").." "..deviceVo:getStrong(),fontSize)
                    if strongLb:getContentSize().width > 200 then
                        strongLb = GetTTFLabelWrap(strongStr,fontSize,CCSizeMake(200,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
                    end
                    strongLb:setAnchorPoint(ccp(0,0))
                    strongLb:setPosition(ccp(nameX,iconY-deviceIcon:getContentSize().height*0.5+10))
                    contentBg:addChild(strongLb)



                    local function touchHandler( ... )
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        self:hideDeviceInfoShow()
                        self:resetTypeTabBtn()
                        self:updateDeviceTb()
                    end

                    local doBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png", touchHandler, nil, getlocal("armorMatrix_change"),fontSize)
                    local doMenu = CCMenu:createWithItem(doBtn)
                    doMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 12)
                    doMenu:setPosition(contentBg:getContentSize().width * 0.5, 40)
                    contentBg:addChild(doMenu)
                else
                    if maxRank == true then
                        local maxLb=GetTTFLabel(getlocal("alliance_lvmax"),G_t5)
                        maxLb:setAnchorPoint(ccp(0,0))
                        maxLb:setColor(G_ownedColor)
                        maxLb:setPosition(ccp(nameX,iconY-deviceIcon:getContentSize().height*0.5+10))
                        contentBg:addChild(maxLb)
                    elseif nextValue then
                        local curNum=planeOverLoadVoApi:getDeviceExpByType(deviceVo:getType())
                        local cost = deviceVo:getUpRankCostExp()
                        local expLb = GetTTFLabel(getlocal("sample_general_exp").." "..curNum.."/"..cost,fontSize)
                        expLb:setAnchorPoint(ccp(0,0))
                        expLb:setPosition(ccp(nameX,iconY-deviceIcon:getContentSize().height*0.5+10))
                        contentBg:addChild(expLb)    
                    
                        local function selectHandler( ... )
                            if G_checkClickEnable() == false then
                                do return end
                            else
                                base.setWaitTime = G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
                            planeOverLoadVoApi:showDeviceUpDialog(deviceId,self.selectPosIndex,self.selectPlaceIndex,self.layerNum+1)
                        end
                        local doBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png", selectHandler, nil, getlocal("upgrade"),fontSize)
                        local doMenu = CCMenu:createWithItem(doBtn)
                        doMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 12)
                        doMenu:setPosition(contentBg:getContentSize().width*0.5, 40)
                        contentBg:addChild(doMenu)
                    end
                end
            end
        end
    end
end

--关闭装配详情显示，展示分组列表
function planeDeviceDialogTab1:hideDeviceInfoShow()
    if self.deviceInfoContent then
        self.deviceInfoContent:removeAllChildrenWithCleanup(true)
        self.deviceInfoContent:removeFromParentAndCleanup(true)
        self.deviceInfoContent = nil
    end
    if self.typeTabBtn then
        self.typeTabBtn:setPositionX(0)
    end
    self.tv:setPositionX(0)
    if self.infoTabBtn then
        self.infoTabBtn:setPositionX(-999)
    end
    if self.closeInfoBtn then
        self.closeInfoBtn:setPositionX(G_VisibleSizeWidth + 999)
    end
end

function planeDeviceDialogTab1:updateDeviceTb()
    local placeType
    if self.selectPlaceIndex and self.selectPosIndex then
        local placeCfg = planeOverLoadVoApi:getPosPlaceCfgByIndex(self.selectPosIndex)
        placeType = placeCfg[self.selectPlaceIndex]
    end
    self.deviceTb = planeOverLoadVoApi:getDeviceListByAttType(self.selectedTabIndex == 0 and nil or self.attTypeTb[self.selectedTabIndex],placeType)
    if self.tv then
        self.tv:reloadData()
    end
end

function planeDeviceDialogTab1:update(updateType)
    if updateType == 4 or updateType == 103 or updateType == 104 or updateType == 301 then
        local unlockFlag
        for i=1,planeOverLoadVoApi:getPosNums() do
            unlockFlag = planeOverLoadVoApi:checkIfUnlockByPos(i)
            if unlockFlag == 0 then
                self:updatePosSp(i)
            end
            self:showEquipDevice(true,i)
        end
    elseif updateType == 105 then
        self:showEquipDevice(true,self.selectPosIndex)
        self:showDeviceInfoByTab()
    elseif updateType== 101 then
        self:showEquipDevice(true,self.selectPosIndex)
    end
    self:updateDeviceTb()
end

function planeDeviceDialogTab1:dispose()
    spriteController:removeTexture("public/plane/planeOLDeviceBg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self.parent = nil
    self.layerNum = nil

    self.selectPosIndex = nil --选中的槽位
    self.selectPlaceIndex = nil--选中的装置孔

    self.attTypeTb = nil--属性分类集合
    self.selectedTabIndex = nil--分属性选择
    self.typeTabBtn = nil--分属性按钮组

    self.infoTabBtn = nil--装置详情按钮组
    self.allSubTabs = nil
    self.selectedSubTabIndex = nil

    self.closeInfoBtn = nil--装置详情的关闭按钮
    self.deviceInfoContent = nil--装置详情背景
    self.showPlacedDeviceBgTb = nil--显示装置孔装配信息的面板

    self.deviceTb = nil
end



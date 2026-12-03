-- 战舰涂装 道具展示小面板
boatSkinPropInfoSD=smallDialog:new()

function boatSkinPropInfoSD:new(item)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=525
    nc.dialogHeight=735
    nc.showItem = item--展示的皮肤道具
    return nc
end

function boatSkinPropInfoSD:init(layerNum)
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
    self.dialogHeight = G_getLS(self.dialogHeight , self.dialogHeight + 100)
    self.bgSize=CCSizeMake(self.dialogWidth,self.dialogHeight)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    
    local titleLb=GetTTFLabel(getlocal(self.showItem.name),G_t4)
    titleLb:setFontSize(G_getLS(22, 16))
    titleLb:setDimensions(CCSizeMake(400,0))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(closeBtn)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg)

    self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local mainBgSp = CCSprite:create("public/boatRace/boatSkin/boatSkin_propInfo.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    mainBgSp:setAnchorPoint(ccp(0.5,1))
    mainBgSp:setPosition(self.dialogWidth*0.5,self.dialogHeight-50)
    self.bgLayer:addChild(mainBgSp)

    local attBg=LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png",CCRect(9,9,2,2),function()end)
    attBg:setContentSize(CCSizeMake(self.dialogWidth - 4,mainBgSp:getPositionY() - 253 - 100))
    attBg:setAnchorPoint(ccp(0.5,0))
    attBg:setPosition(ccp(self.dialogWidth/2,100))
    dialogBg:addChild(attBg)

    --确定
    local function sureHandler()
        PlayEffect(audioCfg.mouseClick)
        if callback then
            callback()
        end
        self:close()
    end
    local sureItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",sureHandler,2,getlocal("ok"),25)
    local sureMenu=CCMenu:createWithItem(sureItem)
    sureMenu:setPosition(ccp(self.dialogWidth*0.5,50))
    sureMenu:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(sureMenu)

    self:showContent()

    sceneGame:addChild(self.dialogLayer,layerNum)
    self.dialogLayer:setPosition(getCenterPoint(sceneGame))
    return self.dialogLayer
end

function boatSkinPropInfoSD:showContent()
    local itemId = self.showItem.key
    local itemCfg = propCfg[itemId]
    if itemCfg and itemCfg.useGetBoatSkin then
        local useGetBoatSkin = itemCfg.useGetBoatSkin
        local skinId = useGetBoatSkin.id[1]
        local skinCfg = boatSkinVoApi:getSkinCfg(skinId)
        self.plistTb = boatSkinVoApi:loadInfoSkinPlist(skinCfg.shipId)
        local skinPic = boatSkinVoApi:getFleetPicWithSkin(3,skinCfg.shipId,skinId)
        local fleetBigSp = CCSprite:createWithSpriteFrameName(skinPic)
        fleetBigSp:setAnchorPoint(ccp(0.5,0.5))
        fleetBigSp:setPosition(self.dialogWidth/2,self.dialogHeight - 170)
        fleetBigSp:setScale(0.8)
        self.bgLayer:addChild(fleetBigSp)
        local hideFlag = boatSkinVoApi:checkHideSkin(skinCfg.shipId)
        if hideFlag == nil or hideFlag~=1 then
            self.effectPlist = boatSkinVoApi:addSkinEffect(nil,3,fleetBigSp,nil,nil,skinId)
        end

        local useTimeStr
        local useTime
        if useGetBoatSkin.durationTime then--显示皮肤
            useTime = useGetBoatSkin.durationTime
            useTimeStr = getlocal("baseSkin_useDays",{useGetBoatSkin.durationTime/86400})
        else
            useTime = 0
            useTimeStr = getlocal("baseSkin_useForever")
        end

        local useTimeLb = GetTTFLabel(useTimeStr,G_t5,true)
        useTimeLb:setAnchorPoint(ccp(0.5,0))
        useTimeLb:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 300))
        self.bgLayer:addChild(useTimeLb)

        local useAtt = boatSkinVoApi:getSkinAddAtt(skinId,true)
        local nowSkinId = boatSkinVoApi:getInUseSkinOfFleet(skinCfg.shipId)
        local ownAtt = boatSkinVoApi:getSkinAddAtt(nowSkinId,true)
        
        local nameSpace = G_getLS(30, 10)
        local bgW = self.dialogWidth - 10
        local bgH = self.dialogHeight - 305
        local fontSize = G_getLS(20, 16)
        local yDiff = G_getLS(10, 5)

        local titleBgSp = G_addSp(self.bgLayer, ccp(bgW/2, bgH), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
        titleBgSp:setScaleX((bgW - 20)/titleBgSp:getContentSize().width)

        local nameUseLb=GetTTFLabelWrap(getlocal("allianceDomain_main_add"),fontSize+2,CCSizeMake(350,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameUseLb:setAnchorPoint(ccp(0.5,0.5))
        nameUseLb:setColor(G_orangeBtnColor)
        nameUseLb:setPosition(bgW/2,titleBgSp:getPositionY()-titleBgSp:getContentSize().height/2)
        self.bgLayer:addChild(nameUseLb,2)

        bgH = bgH - titleBgSp:getContentSize().height - yDiff

        --使用属性
        if useAtt then
            local showUseAtt = {}
            for k,v in pairs(useAtt) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
            local len = math.ceil(SizeOfTable(showUseAtt)/2)
            for idx=0,(len-1) do
                local showIndex
                local lineH = 0
                local perTb
                for i=1,2 do
                    showIndex = idx * 2 + i
                    if showIndex <= SizeOfTable(showUseAtt) then
                        local buffKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                        local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                        if buffStrTb then
                            local useAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                            local useAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                            if i == 1 and showIndex == SizeOfTable(showUseAtt) then
                                if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW then
                                    useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            else
                                if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW/2 then
                                    useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            end
                            useAttLb:setAnchorPoint(ccp(0,1))
                            if i == 1 then
                                lineH = useAttLb:getContentSize().height + yDiff
                                useAttLb:setPosition(ccp(nameSpace, bgH))
                                perTb = {useAttLb,useAttValueLb}
                            else
                                if lineH < useAttLb:getContentSize().height + yDiff then
                                    lineH = useAttLb:getContentSize().height + yDiff
                                    perTb[1]:setPositionY(bgH)
                                    perTb[2]:setPositionY(bgH)
                                end
                                useAttLb:setPosition(ccp(nameSpace+bgW/2, bgH))
                            end
                            self.bgLayer:addChild(useAttLb)
                            useAttLb:setColor(G_textColor2)

                            useAttValueLb:setAnchorPoint(ccp(0,1))
                            useAttValueLb:setPosition(useAttLb:getPositionX()+useAttLb:getContentSize().width,useAttLb:getPositionY())
                            self.bgLayer:addChild(useAttValueLb)
                            useAttValueLb:setColor(G_ownedColor)                        
                        end
                    end
                end
                bgH = bgH - lineH
            end
        else
            local noUseAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            noUseAttLb:setAnchorPoint(ccp(0.5,1))
            self.bgLayer:addChild(noUseAttLb)
            noUseAttLb:setColor(G_textColor2)
            noUseAttLb:setPosition(ccp(bgW/2,bgH))
            bgH = bgH - nameUseLb:getContentSize().height - yDiff
        end

        local effectFleetNameStr = boatSkinVoApi:getSkinForShipNameStr(skinId)
        print("effectFleetNameStr === ",skinCfg.shipId,effectFleetNameStr)
        if effectFleetNameStr and effectFleetNameStr ~= "" then
            local cmdLb=GetTTFLabelWrap(getlocal("baseSkin_effectForShipType",{effectFleetNameStr}),fontSize,CCSizeMake(bgW-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            cmdLb:setAnchorPoint(ccp(0.5,1))
            self.bgLayer:addChild(cmdLb)
            cmdLb:setColor(G_weakWarningColor)
            cmdLb:setPosition(ccp(bgW/2,bgH))
            bgH = bgH - cmdLb:getContentSize().height - yDiff
        end
        
        local titleBgSp = G_addSp(self.bgLayer, ccp(bgW/2, bgH), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
        titleBgSp:setScaleX((bgW - 20)/titleBgSp:getContentSize().width)

        local nameOwnLb=GetTTFLabelWrap(getlocal("platWar_nowEffect"),fontSize+2,CCSizeMake(nameUseLb:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameOwnLb:setAnchorPoint(ccp(0.5,0.5))
        nameOwnLb:setColor(G_orangeBtnColor)
        nameOwnLb:setPosition(bgW/2,titleBgSp:getPositionY()-titleBgSp:getContentSize().height/2)
        self.bgLayer:addChild(nameOwnLb,2)

        bgH = bgH - titleBgSp:getContentSize().height - yDiff

        -- 当前生效属性
        if ownAtt and SizeOfTable(ownAtt) > 0 then
            local showUseAtt = {}
            for k,v in pairs(ownAtt) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
            local len = math.ceil(SizeOfTable(showUseAtt)/2)
            for idx=0,(len-1) do
                local showIndex
                local lineH = 0
                local perTb
                for i=1,2 do
                    showIndex = idx * 2 + i
                    if showIndex <= SizeOfTable(showUseAtt) then
                        local buffKey,buffValue = showUseAtt[showIndex][1],showUseAtt[showIndex][2]
                        local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                        if buffStrTb then
                            local useAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                            local useAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                            if i == 1 and showIndex == SizeOfTable(showUseAtt) then
                                if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW then
                                    useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            else
                                if useAttLb:getContentSize().width + useAttValueLb:getContentSize().width > bgW/2 then
                                    useAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-useAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            end
                            useAttLb:setAnchorPoint(ccp(0,1))
                            if i == 1 then
                                lineH = useAttLb:getContentSize().height + yDiff
                                useAttLb:setPosition(ccp(nameSpace, bgH))
                                perTb = {useAttLb,useAttValueLb}
                            else
                                if lineH < useAttLb:getContentSize().height + yDiff then
                                    lineH = useAttLb:getContentSize().height + yDiff
                                    perTb[1]:setPositionY(bgH)
                                    perTb[2]:setPositionY(bgH)
                                end
                                useAttLb:setPosition(ccp(nameSpace+bgW/2, bgH))
                            end
                            self.bgLayer:addChild(useAttLb)
                            useAttLb:setColor(G_textColor2)

                            useAttValueLb:setAnchorPoint(ccp(0,1))
                            useAttValueLb:setPosition(useAttLb:getPositionX()+useAttLb:getContentSize().width,useAttLb:getPositionY())
                            self.bgLayer:addChild(useAttValueLb)
                            useAttValueLb:setColor(G_ownedColor)                        
                        end
                    end
                end
                bgH = bgH - lineH
            end
        else
            local noOwnAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            noOwnAttLb:setAnchorPoint(ccp(0.5,1))
            self.bgLayer:addChild(noOwnAttLb)
            noOwnAttLb:setColor(G_textColor2)
            noOwnAttLb:setPosition(ccp(bgW/2,bgH))
        end
    end
end

function boatSkinPropInfoSD:dispose()

    if self.effectPlist then
        spriteController:removePlist(self.effectPlist.plist)
        spriteController:removeTexture(self.effectPlist.png)
        self.effectPlist = nil
    end

    if self.plistTb then
        spriteController:removePlist(self.plistTb.plist)
        spriteController:removeTexture(self.plistTb.png)
        self.plistTb = nil
    end

    self.dialogWidth=nil
    self.dialogHeight=nil
    self.showItem = nil
    self.isTouch=nil
    self.layerNum=nil
    self = nil

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/boatRace/boatSkin/boatSkin_propInfo.jpg")
end

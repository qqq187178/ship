--建筑装扮小面板
skinPropInfoSDialog=smallDialog:new()

function skinPropInfoSDialog:new(item)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    nc.dialogWidth=525
    nc.dialogHeight=700
    nc.showItem = item--展示的皮肤道具
    return nc
end

function skinPropInfoSDialog:init(layerNum,callback,type)
    self.type = type or "Skin"
    self.isTouch=nil
    self.layerNum=layerNum
    local function nilFunc()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),nilFunc)
    self.dialogLayer=CCLayer:create()
    self.bgLayer=dialogBg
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
    titleLb:setColor(G_ColorWhite)
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight - 23))
    dialogBg:addChild(titleLb,1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(ccp(0,0))
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-3)
    closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width-8,self.dialogHeight-closeBtnItem:getContentSize().height-8))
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

function skinPropInfoSDialog:showContent()
    local itemId = self.showItem.key
    local itemCfg = propCfg[itemId]
    local getBase = itemCfg.useGetBaseskin
    if self.type == "Wall" then
        getBase = itemCfg.useGetBasewall
    end
    local getSkinCfg,skinCfg
    if itemCfg and getBase then
        if self.type == "Skin" then
            getSkinCfg = itemCfg.useGetBaseskin
            skinCfg = baseSkinVoApi:getSkinCfgById(getSkinCfg.id)
        elseif self.type == "Wall" then
            getSkinCfg = itemCfg.useGetBasewall
            skinCfg = baseWallVoApi:getWallCfgById(getSkinCfg.id)
        end
        --当前展示的皮肤图标（有预览功能）
        local skinIcon = CCSprite:createWithSpriteFrameName(skinCfg.pic)
        skinIcon:setAnchorPoint(ccp(0.5,0.5))
        skinIcon:setScale(1.2)
        skinIcon:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 175))
        self.bgLayer:addChild(skinIcon)

        if skinCfg.id and self.type == "Skin" then
            G_getMainBuildAddSkin(skinCfg.id,skinIcon)
            if skinCfg.id == 101 or skinCfg.id == 42 or skinCfg.id == 56 or skinCfg.id == 92 or skinCfg.id == 93 or skinCfg.id == 94 or skinCfg.id == 98 then
                skinIcon:setOpacity(0)
            end
            if skinCfg.id == 95 then
                skinIcon:setScale(0.7)
            elseif skinCfg.id == 96 or skinCfg.id == 97 or skinCfg.id == 98 or skinCfg.id == 99 or skinCfg.id == 100 then
                skinIcon:setScale(0.8)
            elseif skinCfg.id == 101 then
                skinIcon:setScale(1.1)
                skinIcon:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 212))
            end
        end

        local useTimeStr
        local useTime
        if getSkinCfg.durationTime then--显示皮肤
            useTime = getSkinCfg.durationTime
            useTimeStr = getlocal("baseSkin_useDays",{getSkinCfg.durationTime/86400})
        else
            useTime = 0
            useTimeStr = getlocal("baseSkin_useForever")
        end

        local useTimeLb = GetTTFLabel(useTimeStr,G_t5,true)
        useTimeLb:setAnchorPoint(ccp(0.5,0))
        useTimeLb:setPosition(ccp(self.dialogWidth*0.5,self.dialogHeight - 300))
        self.bgLayer:addChild(useTimeLb)

        local useAtt,useShipType,useAtt2 --= baseSkinVoApi:getUseAtt(getSkinCfg.id,useTime)
        local ownAtt,ownShipType,ownAtt2 --= baseSkinVoApi:getOwnAtt(getSkinCfg.id,useTime)
        if self.type == "Skin" then
            useAtt,useShipType =  baseSkinVoApi:getUseAtt(getSkinCfg.id,useTime)
            ownAtt,ownShipType,ownAtt2 = baseSkinVoApi:getOwnAtt(getSkinCfg.id,useTime)
        elseif self.type == "Wall" then
            useAtt,useShipType,useAtt2 = baseWallVoApi:getUseAtt(getSkinCfg.id,useTime)
            ownAtt,ownShipType,ownAtt2 = baseWallVoApi:getOwnAtt(getSkinCfg.id,useTime)
        end
        local nameSpace = G_getLS(30, 10)
        local bgW = self.dialogWidth - 10
        local bgH = self.dialogHeight - 305
        local fontSize = G_getLS(20, 16)
        local yDiff = G_getLS(10, 5)

        local titleBgSp = G_addSp(self.bgLayer, ccp(bgW/2, bgH), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
        titleBgSp:setScaleX((bgW - 20)/titleBgSp:getContentSize().width)

        local nameUseLb=GetTTFLabel(getlocal("baseSkin_att_use"),fontSize+2)
        nameUseLb:setAnchorPoint(ccp(0.5,0.5))
        nameUseLb:setColor(G_orangeBtnColor)
        nameUseLb:setPosition(bgW/2,titleBgSp:getPositionY()-titleBgSp:getContentSize().height/2)
        self.bgLayer:addChild(nameUseLb,2)

        local skinOwnStrFlag = 2
        if self.type == "Skin" then
            if useTime == 0 and baseSkinVoApi:checkOwnSkin(getSkinCfg.id) == true then -- 永久的需要显示是否已拥有
                skinOwnStrFlag = 1
            end
        end
        if self.type == "Wall" then
            if useTime == 0 and baseWallVoApi:checkOwnSkin(getSkinCfg.id) == true then -- 永久的需要显示是否已拥有
                skinOwnStrFlag = 1
            end
        end
        local skinOwnLb=GetTTFLabel(getlocal("baseSkin_had_flag"..skinOwnStrFlag),fontSize+2)
        skinOwnLb:setAnchorPoint(ccp(0,0.5))
        skinOwnLb:setColor(G_orangeBtnColor)
        skinOwnLb:setPosition(nameUseLb:getPositionX()+nameUseLb:getContentSize().width/2+5,nameUseLb:getPositionY())
        self.bgLayer:addChild(skinOwnLb,2)
        --调整位置解决法语超框问题
        local diffX = (nameUseLb:getPositionX()*2+skinOwnLb:getContentSize().width)/2-bgW/2
        nameUseLb:setPosition(ccp(nameUseLb:getPositionX()-diffX,nameUseLb:getPositionY()))
        skinOwnLb:setPosition(ccp(skinOwnLb:getPositionX()-diffX,skinOwnLb:getPositionY()))

        bgH = bgH - titleBgSp:getContentSize().height - yDiff

        --使用属性
        if useAtt or useAtt2 then
            local showUseAtt = {}
            if useAtt then
                for k,v in pairs(useAtt) do
                    table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
                end
            end
            if useAtt2 then
                for k,v in pairs(useAtt2) do
                    table.insert(showUseAtt,{k,v,0})--1标识受shipType影响
                end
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

            if useShipType then
                local shipStr = ""
                for i=1,SizeOfTable(useShipType) do
                    local nameStr
                    if(useShipType[i]==1)then
                        nameStr=getlocal("tanke")
                    elseif(useShipType[i]==2)then
                        nameStr=getlocal("jianjiche")
                    elseif(useShipType[i]==3)then
                        nameStr=getlocal("zixinghuopao")
                    else
                        nameStr=getlocal("huojianche")
                    end
                    if shipStr == "" then
                        shipStr = nameStr
                    else
                        shipStr = shipStr..","..nameStr
                    end
                end
                local shipTypeLb=GetTTFLabelWrap(getlocal("baseSkin_effectForShipType",{shipStr}),5,CCSizeMake(bgW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                shipTypeLb:setAnchorPoint(ccp(0,1))
                self.bgLayer:addChild(shipTypeLb)
                shipTypeLb:setColor(G_weakWarningColor)
                shipTypeLb:setPosition(ccp(nameSpace,bgH))
                bgH = bgH - shipTypeLb:getContentSize().height
            end
        else
            local noUseAttLb=GetTTFLabelWrap(getlocal("baseSkin_noAtt"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            noUseAttLb:setAnchorPoint(ccp(0.5,1))
            self.bgLayer:addChild(noUseAttLb)
            noUseAttLb:setColor(G_textColor2)
            noUseAttLb:setPosition(ccp(bgW/2,bgH))
            bgH = bgH - nameUseLb:getContentSize().height
        end
        if skinCfg and skinCfg.cmdCenter then
            local cmdLb=GetTTFLabelWrap(getlocal("baseSkin_changeBuildShow"),fontSize,CCSizeMake(bgW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            cmdLb:setAnchorPoint(ccp(0.5,1))
            self.bgLayer:addChild(cmdLb)
            cmdLb:setColor(G_weakWarningColor)
            cmdLb:setPosition(ccp(bgW/2,bgH))
            bgH = bgH - cmdLb:getContentSize().height - yDiff
        end
        
        local titleBgSp = G_addSp(self.bgLayer, ccp(bgW/2, bgH), "ac_common_rd_title_bkg.png", {anchorCcp=ccp(0.5,1)})
        titleBgSp:setScaleX((bgW - 20)/titleBgSp:getContentSize().width)

        local nameOwnLb=GetTTFLabelWrap(getlocal("baseSkin_att_own"),fontSize+2,CCSizeMake(nameUseLb:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        nameOwnLb:setAnchorPoint(ccp(0.5,0.5))
        nameOwnLb:setColor(G_orangeBtnColor)
        nameOwnLb:setPosition(bgW/2,titleBgSp:getPositionY()-titleBgSp:getContentSize().height/2)
        self.bgLayer:addChild(nameOwnLb,2)

        bgH = bgH - titleBgSp:getContentSize().height - yDiff

        --拥有属性
        if ownAtt or ownAtt2 then
            local showOwnAtt = {}
            if ownAtt then
                for k,v in pairs(ownAtt) do
                    table.insert(showOwnAtt,{k,v,1})--1标识受shipType影响
                end
            end
            if ownAtt2 then
                for k,v in pairs(ownAtt2) do
                    table.insert(showOwnAtt,{k,v,0})
                end
            end

            local len = math.ceil(SizeOfTable(showOwnAtt)/2)
            for idx=0,(len-1) do
                local showIndex
                local lineH = 0
                local perTb
                for i=1,2 do
                    showIndex = idx * 2 + i
                    if showIndex <= SizeOfTable(showOwnAtt) then
                        local buffKey,buffValue = showOwnAtt[showIndex][1],showOwnAtt[showIndex][2]
                        local buffStrTb = G_getBuffDesc(buffKey,buffValue)
                        if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                            local ownAttValueLb=GetTTFLabel("+"..buffStrTb[2],fontSize)
                            local ownAttLb=GetTTFLabel(buffStrTb[1],fontSize)
                            if i == 1 and showIndex == SizeOfTable(showOwnAtt) then
                                if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW then
                                    ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            else
                                if ownAttValueLb:getContentSize().width + ownAttLb:getContentSize().width > bgW/2 then
                                    ownAttLb = GetTTFLabelWrap(buffStrTb[1],fontSize,CCSizeMake(bgW/2-ownAttValueLb:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
                                end
                            end
                            ownAttLb:setAnchorPoint(ccp(0,1))
                            if i == 1 then
                                lineH = ownAttLb:getContentSize().height + yDiff
                                ownAttLb:setPosition(ccp(nameSpace, bgH))
                                perTb = {ownAttLb,ownAttValueLb}
                            else
                                if lineH < ownAttLb:getContentSize().height + yDiff then
                                    lineH = ownAttLb:getContentSize().height + yDiff
                                    perTb[1]:setPositionY(bgH)
                                    perTb[2]:setPositionY(bgH)
                                end
                                ownAttLb:setPosition(ccp(nameSpace + bgW/2, bgH))
                            end
                            self.bgLayer:addChild(ownAttLb)
                            ownAttLb:setColor(G_textColor2)

                            ownAttValueLb:setAnchorPoint(ccp(0,1))
                            ownAttValueLb:setPosition(ownAttLb:getPositionX()+ownAttLb:getContentSize().width,ownAttLb:getPositionY())
                            self.bgLayer:addChild(ownAttValueLb)
                            ownAttValueLb:setColor(G_ownedColor)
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

function skinPropInfoSDialog:dispose()
    self.dialogWidth=nil
    self.dialogHeight=nil
    self.showItem = nil
    self.isTouch=nil
    self.layerNum=nil
    self = nil
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/boatRace/boatSkin/boatSkin_propInfo.jpg")
end

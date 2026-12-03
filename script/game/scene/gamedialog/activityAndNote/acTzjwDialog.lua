--添砖加瓦主面板(202-5服)
acTzjwDialog=commonDialog:new()

function acTzjwDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.initFlag = 0
    self.openSubDialog = nil--当前打开的子面板
    self.costIconSize = 40

    spriteController:addPlist("public/acAnniversary3.plist")
    spriteController:addTexture("public/acAnniversary3.png")

    spriteController:addPlist("public/tzjw/acTzjw.plist")
    spriteController:addTexture("public/tzjw/acTzjw.png")

    spriteController:addPlist("public/tzjw/acTzjw2.plist")
    spriteController:addTexture("public/tzjw/acTzjw2.pvr.ccz")

    spriteController:addPlist("public/tzjw/acTzjw3.plist")
    spriteController:addTexture("public/tzjw/acTzjw3.png")

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/tzjw/acTzjw4.plist")
    spriteController:addTexture("public/tzjw/acTzjw4.png")
    
    spriteController:addPlist("public/tzjw/acTzjw5.plist")
    spriteController:addTexture("public/tzjw/acTzjw5.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    spriteController:addPlist("public/newYearImages.plist")
    spriteController:addTexture("public/newYearImages.pvr.ccz")

    return nc
end

function acTzjwDialog:initTableView( ... )
    local version = acTzjwVoApi:getVersion( )
    self.version = version
    if(self.bgLayer == nil)then
        return
    end
    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    self.bgLayer:setOpacity(0)
    self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(140))

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    touchDialogBg:setContentSize(G_VisibleSize)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5)
    self.bgLayer:addChild(touchDialogBg)
    
    local bigBgStr = "acAnniversary3_big_bg.png"
    local bgStr = "public/tzjw/ac_tzjw_bigBg1.jpg"
    local topSpStr = "ac_tzjw_bar_top.jpg"
    local exitBtnStr1 = "acAnniversary3_exit1.png"
    local exitBtnStr2 = "acAnniversary3_exit2.png"
    local bigBgRect = CCRect(303, 65, 2, 136)
    if version>1 then
        bigBgStr = "acAnniversary3_big_bg_v"..version..".png"
        bgStr = "public/tzjw/ac_tzjw_bigBg1_v"..version..".jpg"
        topSpStr = "ac_tzjw_bar_top_v"..version..".jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v"..version..".png"
        exitBtnStr2 = "acAnniversary3_exit2_v"..version..".png"
    end
    if version == 3 or version == 4 then
        bigBgStr = "acAnniversary3_big_bg_v3.png"
        bgStr = "public/tzjw/ac_tzjw_bigBg1_v3.jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v3.png"
        exitBtnStr2 = "acAnniversary3_exit1_v3.png"
        bigBgRect = CCRect(303, 115, 2, 1)
    end
    self.bigBg = LuaCCScale9Sprite:createWithSpriteFrameName(bigBgStr, bigBgRect, function()end)
    self.bigBg:setContentSize(CCSizeMake(610, 810))
    self.bigBg:setAnchorPoint(ccp(0.5, 1))
    self.bigBg:setPosition(ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight - self:getYPos(100)))
    self.bgLayer:addChild(self.bigBg)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp = CCSprite:create(bgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(self.bigBg:getContentSize().width*0.5,8)
    self.bigBg:addChild(bgSp)

    local topSp = LuaCCSprite:createWithSpriteFrameName(topSpStr,function()end)
    topSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
    topSp:setAnchorPoint(ccp(0.5,1))
    topSp:setPosition(G_VisibleSizeWidth * 0.5,self.bigBg:getPositionY()-64)
    self.bgLayer:addChild(topSp)
    if version == 3 or version == 4 then
        self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(125))
        self.titleLabel:setColor(ccc3(35,35,42))
        G_addWrapLb(topSp, ccp(G_getW(topSp)/2, G_getH(topSp) - 20), getlocal("activity_timeLabel").." "..acTzjwVoApi:getTimeStr(), G_getLS(20,16), G_getW(topSp) - 20, {anchorCcp=ccp(0.5,0.5), lbType="center"})
    end
    
    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem(exitBtnStr1, exitBtnStr2, exitBtnStr1, exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    exitBtn:setScale(1.3)
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    exitMenu:setPosition(ccp(G_VisibleSizeWidth - 70, G_VisibleSizeHeight - self:getYPos(135)))
    self.bgLayer:addChild(exitMenu, 1)


    -------------------------------------------------------------------
    local function showContent()
        local tabLayerW = self.bigBg:getContentSize().width
        local fontSize = G_getLS(20,18)
        local tvH = topSp:getPositionY() - topSp:getContentSize().height

        local propItem1,propItem2 = acTzjwVoApi:getPropCfg()

        self.pNumTb=acTzjwVoApi:getPropNumTb()
        local costIcon1 = CCSprite:createWithSpriteFrameName(propItem1.pic)
        costIcon1:setScale(self.costIconSize/math.max(costIcon1:getContentSize().width,costIcon1:getContentSize().height))
        costIcon1:setAnchorPoint(ccp(0,0.5))
        costIcon1:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width * 0.5 - 120 - self.costIconSize*2,tvH + 17))
        self.bgLayer:addChild(costIcon1,2)

        local costIcon2 = CCSprite:createWithSpriteFrameName(propItem2.pic)
        costIcon2:setScale(self.costIconSize/math.max(costIcon2:getContentSize().width,costIcon2:getContentSize().height))
        costIcon2:setAnchorPoint(ccp(0,0.5))
        costIcon2:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width * 0.5 - 60 - self.costIconSize,tvH + 17))
        self.bgLayer:addChild(costIcon2,2)

        local hadNumLb1 = GetTTFLabel(FormatNumber(self.pNumTb[1]),fontSize)
        hadNumLb1:setAnchorPoint(ccp(0,0.5))
        hadNumLb1:setPosition(ccp(costIcon1:getPositionX()+self.costIconSize-5,costIcon1:getPositionY()))
        self.bgLayer:addChild(hadNumLb1,2)
        hadNumLb1:setTag(10)

        local hadNumLb2 = GetTTFLabel(FormatNumber(self.pNumTb[2]),fontSize)
        hadNumLb2:setAnchorPoint(ccp(0,0.5))
        hadNumLb2:setPosition(ccp(costIcon2:getPositionX()+self.costIconSize-5,costIcon2:getPositionY()))
        self.bgLayer:addChild(hadNumLb2,2)
        hadNumLb2:setTag(11)

        if version>1 then
            local costIconBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_tzjw_barBlackBg.png",CCRect(170,34,1,1),function ( ) end)
            costIconBg:setContentSize(CCSizeMake(costIconBg:getContentSize().width+45,costIconBg:getContentSize().height))
            -- costIcon2:setScale(self.costIconSize/math.max(costIcon2:getContentSize().width,costIcon2:getContentSize().height))
            costIconBg:setAnchorPoint(ccp(1,0.5))
            costIconBg:setPosition(ccp(topSp:getPositionX() +  topSp:getContentSize().width/2,tvH + 17))
            self.bgLayer:addChild(costIconBg,1)
        end

        tvH = tvH - 10
        local tvY = self.bigBg:getPositionY() - self.bigBg:getContentSize().height + 10
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(G_VisibleSizeWidth,tvH - tvY), nil)
        self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        self.tv:setAnchorPoint(ccp(0, 0))
        self.tv:setPosition(0, tvY)
        self.tv:setMaxDisToBottomOrTop(120)
        self.bgLayer:addChild(self.tv)
    end
    local function callback()
        self.initFlag = 1
        showContent()
    end
    acTzjwVoApi:getAcData(callback)
end

function acTzjwDialog:hideMainUI()
end

function acTzjwDialog:getYPos(s4)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    return s4 + yPosOffset / 2
end

function acTzjwDialog:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 6
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(G_VisibleSizeWidth, 136)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local cellIndex = idx+1
        local function callback(hd,fn,subIndex)
            if self and self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                self.openSubDialog = acTzjwVoApi:showSubDialog(subIndex,self.layerNum+1,self)
            end
        end
        local fontColor = G_ColorWhite
        local backSprieStr = "ac_tzjw_bar_sub"..cellIndex..".png"
        if self.version == 2 then
            fontColor = G_ColorYellow
            backSprieStr = "ac_tzjw_bar_sub"..cellIndex.."_v"..self.version..".png"
        elseif self.version == 3  or self.version == 4 then
            fontColor = G_ColorYellow
            backSprieStr = "ac_tzjw_bar_sub"..cellIndex.."_v3.jpg"
        end
        local backSprie = LuaCCSprite:createWithSpriteFrameName(backSprieStr, callback)
        backSprie:setAnchorPoint(ccp(0.5, 1))
        backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5, 136))
        backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
        cell:addChild(backSprie)
        backSprie:setTag(cellIndex)
        
        local titleLbName = getlocal("ac_tzjw_sub"..cellIndex)
        if self.version>1 then
            titleLbName = getlocal("ac_tzjw_sub"..cellIndex.."_v"..self.version)
        end
        local titleLb = GetTTFLabelWrap(titleLbName, G_getLS(30,18), CCSizeMake(160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
        titleLb:setAnchorPoint(ccp(1, 0.5))
        titleLb:setPosition(backSprie:getContentSize().width - 50, 59)
        if self.version >1 then
            titleLb:setPosition(backSprie:getContentSize().width - 50, 63)
        end
        titleLb:setColor(fontColor)
        backSprie:addChild(titleLb)
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end


function acTzjwDialog:update()
    if self and self.bigBg then
        self.pNumTb=acTzjwVoApi:getPropNumTb()
        local hadNumLb1 = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
        local hadNumLb2 = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")
        if hadNumLb1 then
            hadNumLb1:setString(FormatNumber(self.pNumTb[1]))
        end
        if hadNumLb2 then
            hadNumLb2:setString(FormatNumber(self.pNumTb[2]))
        end
        -- if self.openSubDialog and self.openSubDialog.updateUI then
        --     self.openSubDialog:updateUI()
        -- end
    end
end

function acTzjwDialog:tick()
    local vo=acTzjwVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        self:close()
    elseif self.initFlag == 1 and acTzjwVoApi:checkIfNeedRefreshAcData() == true then
        acTzjwVoApi:setRefreshTs()
        local function callback( ... )
            self:update()
        end
        acTzjwVoApi:getAcData(callback)
    end
end

function acTzjwDialog:dispose()
    spriteController:removePlist("public/acAnniversary3.plist")
    spriteController:removeTexture("public/acAnniversary3.png")

    spriteController:removePlist("public/tzjw/acTzjw.plist")
    spriteController:removeTexture("public/tzjw/acTzjw.png")
    
    spriteController:removePlist("public/tzjw/acTzjw2.plist")
    spriteController:removeTexture("public/tzjw/acTzjw2.pvr.ccz")

    spriteController:removePlist("public/tzjw/acTzjw3.plist")
    spriteController:removeTexture("public/tzjw/acTzjw3.png")

    spriteController:removePlist("public/tzjw/acTzjw4.plist")
    spriteController:removeTexture("public/tzjw/acTzjw4.png")

    spriteController:removePlist("public/tzjw/acTzjw5.plist")
    spriteController:removeTexture("public/tzjw/acTzjw5.png")

    spriteController:removePlist("public/newYearImages.plist")
    spriteController:removeTexture("public/newYearImages.pvr.ccz")


    self.bigBg = nil
    self.openSubDialog = nil--当前打开的子面板
    self.pNumTb = nil
    self.initFlag = nil
    self.tv = nil
    self.costIconSize = nil
    self = nil
end

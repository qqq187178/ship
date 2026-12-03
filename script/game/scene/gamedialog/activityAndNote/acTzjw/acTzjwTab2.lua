--添砖加瓦之页签2，收集材料
acTzjwTab2 = commonDialog:new()
function acTzjwTab2:new(parentDialog)
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentDialog = parentDialog
    self.costIconSize = 40
    return nc
end

function acTzjwTab2:initTableView()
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

    local bigBgStr = "acAnniversary3_big_bg.png"
    local bgSpStr = "public/tzjw/ac_tzjw_bigBg1.jpg"
    local topSpStr = "ac_tzjw_bar_top2.jpg"
    local exitBtnStr1 = "acAnniversary3_exit1.png"
    local exitBtnStr2 = "acAnniversary3_exit2.png"
    local btnPicStr = "new_info_btn.png"
    local btnPicDownStr = "new_info_btn_down.png"
    local infoScale = 0.8
    local infoStr = "ac_tzjw_sub2_info"
    local bigBgRect = CCRect(303, 65, 2, 136)
    if version > 1 then
        bigBgStr = "acAnniversary3_big_bg_v"..version..".png"
        bgSpStr = "public/tzjw/ac_tzjw_bigBg1_v"..version..".jpg"
        topSpStr = "ac_tzjw_bar_top2_v"..version..".jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v"..version..".png"
        exitBtnStr2 = "acAnniversary3_exit2_v"..version..".png"
        btnPicStr="ai_info.png"
        btnPicDownStr="ai_info_down.png"
        infoScale = 1.5
        infoStr = "ac_tzjw_sub2_info_v"..version.."_"
    end
    if version == 3 or version == 4 then
        infoScale = 1
        bgSpStr = "public/tzjw/ac_tzjw_bigBg1_v3.jpg"
        bigBgStr = "acAnniversary3_big_bg_v3.png"
        btnPicStr = "new_info_btn.png"
        btnPicDownStr = "new_info_btn_down.png"
        topSpStr = "ac_tzjw_bar_top_v"..version..".jpg"
        exitBtnStr1 = "acAnniversary3_exit1_v3.png"
        exitBtnStr2 = "acAnniversary3_exit1_v3.png"
        bigBgRect = CCRect(303, 115, 2, 1)
        self.titleLabel:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(125))
        self.titleLabel:setColor(ccc3(35,35,42))
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.bigBg = LuaCCScale9Sprite:createWithSpriteFrameName(bigBgStr, bigBgRect, function()end)
    self.bigBg:setContentSize(CCSizeMake(610, 810))
    self.bigBg:setAnchorPoint(ccp(0.5, 1))
    self.bigBg:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - self:getYPos(100)))
    self.bgLayer:addChild(self.bigBg)

    
    local bgSp = CCSprite:create(bgSpStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,0))
    bgSp:setPosition(self.bigBg:getContentSize().width*0.5,8)
    self.bigBg:addChild(bgSp)

    local topSp = CCSprite:createWithSpriteFrameName(topSpStr)
    topSp:setAnchorPoint(ccp(0.5,1))
    topSp:setPosition(G_VisibleSizeWidth * 0.5,self.bigBg:getPositionY()-64)
    self.bgLayer:addChild(topSp)

    local fontSize = G_getLS(20,18)

    local timeTitleLb = GetTTFLabelWrap(getlocal("activity_timeLabel")..acTzjwVoApi:getTimeStr(),fontSize,CCSizeMake(topSp:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    timeTitleLb:setAnchorPoint(ccp(0.5,0.5))
    timeTitleLb:setPosition(ccp(topSp:getContentSize().width*0.5,topSp:getContentSize().height - 20))
    topSp:addChild(timeTitleLb)

    G_addInfoBtn(topSp, self.layerNum, ccp(topSp:getContentSize().width - 10,topSp:getContentSize().height - 10), 2, infoStr,{touchNum=5, scale=infoScale, anchorCcp=ccp(1,1),paramTb={{},{}},childNum=1,btnPic=btnPicStr,btnPicDown=btnPicDownStr})
    
    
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

    local propItem1,propItem2 = acTzjwVoApi:getPropCfg()

    self.pNumTb=acTzjwVoApi:getPropNumTb()
    
    local tvH = topSp:getPositionY() - topSp:getContentSize().height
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

function acTzjwTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return acTzjwVoApi:getCollectListSize()
    elseif fn == "tableCellSizeForIndex" then
        local cellHeight = 125
        if self.version>1 then
            cellHeight = 145
        end
        return CCSizeMake(G_VisibleSizeWidth, cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()

        local info=acTzjwVoApi:getCollectItemCfg(idx+1)
        if info then
            local cellH=115
            local cellBg
            local fontColor = G_ColorWhite
            local gotoItemStr1 = "common_cy_btn.png"
            local gotoItemStr2 = "common_cy_btnDown.png"
            local gap = 0
            if self.version>1 and self.version==2 then
                cellBg = CCSprite:createWithSpriteFrameName("ac_tzjw_cellBg1.png")
                fontColor = ccc3(26,55,34)
                gotoItemStr1 = "newYear_btn_yellow.png"
                gotoItemStr2 = "newYear_btnDown_yellow.png"
                cellH=140
                gap = 20
            elseif self.version==3 then
                cellBg = CCSprite:createWithSpriteFrameName("ac_tzjw_cellBg4.png")
                gotoItemStr1 = "ac_common_btn17.png"
                gotoItemStr2 = "ac_common_btn18.png"
                cellH=140
                gap = 20
            else
                cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("common_cellBkg.png", CCRect(12, 12, 96, 96), function () end)
                cellBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, cellH))
            end
            
            cellBg:setAnchorPoint(ccp(0.5, 0))
            cellBg:setPosition(G_VisibleSizeWidth*0.5,10)
            cell:addChild(cellBg)

            local fontSize = G_getLS(20,18)
            
            local img = "ac_tzjw_collect_"..info.type..".png"
            local sp = CCSprite:createWithSpriteFrameName(img)
            sp:setAnchorPoint(ccp(0.5,0.5))
            sp:setScale(0.9)
            sp:setPosition(ccp(50+gap,cellH*0.5))
            cellBg:addChild(sp)

            local descLb=GetTTFLabelWrap(getlocal("ac_tzjw_collect_"..info.type,{FormatNumber(info.value1)}),fontSize,CCSizeMake(cellBg:getContentSize().width-320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(ccp(100+gap,cellH * 0.5))
            descLb:setColor(fontColor)
            cellBg:addChild(descLb)

            local function gotoFun(tag,object)
                if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    if G_checkClickEnable() == false then
                        do
                            return
                        end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local info=acTzjwVoApi:getCollectItemCfg(tag)
                    if info then
                        G_goToDialog(info.type,4,true)
                    end
                end
            end
            local gotoItem=GetButtonItem(gotoItemStr1,gotoItemStr2,gotoItemStr2,gotoFun,idx+1,getlocal("activity_heartOfIron_goto"),G_getLS(20,14))
            gotoItem:setAnchorPoint(ccp(0.5,0.5))
            local gotoMenu=CCMenu:createWithItem(gotoItem)
            gotoMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            cellBg:addChild(gotoMenu)
            
            local getNum = acTzjwVoApi:getDailyTaskDataByType(info.type)
            local todayLb=GetTTFLabelWrap(getlocal("ac_tzjw_collect_today",{getNum,info.limit}),fontSize,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            todayLb:setAnchorPoint(ccp(0.5,0))
            cellBg:addChild(todayLb)
            todayLb:setColor(fontColor)

            local totalH = gotoItem:getContentSize().height + todayLb:getContentSize().height+10
            gotoMenu:setPosition(cellBg:getContentSize().width-100,cellH*0.5 - totalH * 0.5 + gotoItem:getContentSize().height * 0.5)
            todayLb:setPosition(ccp(gotoMenu:getPositionX(),gotoMenu:getPositionY() + gotoItem:getContentSize().height * 0.5 + 10))
        end
        return cell
    elseif fn == "ccTouchBegan" then
        self.isMoved = false
        return true
    elseif fn == "ccTouchMoved" then
        self.isMoved = true
    elseif fn == "ccTouchEnded" then
    end
end

function acTzjwTab2:getYPos(s4)
    local yPosOffset = 0
    if G_isIphone5() == true or G_isIphoneX() == true then
        yPosOffset = 1136 - 960
    end
    return s4 + yPosOffset / 2
end
function acTzjwTab2:hideMainUI()
end

function acTzjwTab2:updateUI()
    self.pNumTb=acTzjwVoApi:getPropNumTb()
    local hadNumLb1 = tolua.cast(self.bgLayer:getChildByTag(10),"CCLabelTTF")
    local hadNumLb2 = tolua.cast(self.bgLayer:getChildByTag(11),"CCLabelTTF")
    if hadNumLb1 then
        hadNumLb1:setString(FormatNumber(self.pNumTb[1]))
    end
    if hadNumLb2 then
        hadNumLb2:setString(FormatNumber(self.pNumTb[2]))
    end
    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.parentDialog then
        self.parentDialog:update()
    end
end

function acTzjwTab2:dispose()
    self.parentDialog = nil
    self.bigBg = nil
    self.pNumTb = nil
    self.tv = nil
    self.costIconSize = nil
end

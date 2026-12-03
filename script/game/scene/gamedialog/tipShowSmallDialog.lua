tipShowSmallDialog=smallDialog:new()

function tipShowSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function tipShowSmallDialog:showStrInfo(layerNum,istouch,isuseami,callBack,titleStr,textTab,textColorTab,textSize,textFormatTb)
	local sd=tipShowSmallDialog:new()
    sd:initStrInfo(layerNum,istouch,isuseami,callBack,titleStr,textTab,textColorTab,textSize,textFormatTb)
    return sd
end

function tipShowSmallDialog:initStrInfo(layerNum,istouch,isuseami,pCallBack,titleStr,textTab,textColorTab,textSize,textFormatTb)
	self.isTouch=istouch
    self.isUseAmi=isuseami
    self.layerNum=layerNum

    base:removeFromNeedRefresh(self) --停止刷新

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:setTouchEnabled(true)
    self.dialogLayer:setTouchPriority(-(layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)

     local function touchLuaSpr()
        PlayEffect(audioCfg.mouseClick)
        local function touchHandler()
            if pCallBack then
                pCallBack()
            end
            return self:close()
        end
        if self.tv then
            if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                touchHandler()
            end
        else
            touchHandler()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-1)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    -- touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    local jianGeH=30
    local bgSize=CCSizeMake(560,30+jianGeH*2)
    local defultHeight = 30+jianGeH*2
    local textLbTb={}
    local height=10
    local subH=10
    local textWidth=bgSize.width-40
    local textHeightTb={}
    for k,v in pairs(textTab) do
        local alignment,richFlag,colorTb=kCCTextAlignmentLeft,false,{}
        if textFormatTb and textFormatTb[k] then
            alignment=textFormatTb[k].alignment or kCCTextAlignmentLeft
            richFlag=textFormatTb[k].richFlag or false
            colorTb=textFormatTb[k].richColor or {}
        end
        local textlb
        -- print("richFlag----->",richFlag)
        if richFlag==true then
            textlb,textHeightTb[k]=G_getRichTextLabel(v,colorTb,(textSize or 25),textWidth,alignment,kCCVerticalTextAlignmentTop,nil,true)
        else
            textlb=GetTTFLabelWrap(v,textSize or 25,CCSize(textWidth,0),alignment,kCCVerticalTextAlignmentTop)
            textHeightTb[k]=textlb:getContentSize().height
        end
        if textColorTab and richFlag==false then
            if textColorTab[k]~= nil then
                textlb:setColor(textColorTab[k])
            else
                textlb:setColor(G_ColorWhite)
            end
        end
        textlb:setAnchorPoint(ccp(0,1))
        height=height+textHeightTb[k]+subH
        textLbTb[k]=textlb
    end
    bgSize.height=bgSize.height+height+20

    local dialogHeight=height+10
    local maxHeight=620
    if G_isIphone5()==true then
        maxHeight=720
    end
    local scrollFlag = false
    if bgSize.height>maxHeight then
        scrollFlag=true
        bgSize.height=maxHeight
        dialogHeight=maxHeight - 30 - jianGeH*2
    end

    -- rewardItem
    local function touchHandler()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),touchHandler)
    dialogBg:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer=dialogBg
    self.bgLayer:setContentSize(bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2)

    local nameLb=GetTTFLabel(titleStr,26)
    nameLb:setColor(ccc3(183,247,255))
    nameLb:setPosition(ccp(bgSize.width/2,bgSize.height-23))
    self.bgLayer:addChild(nameLb)

    local function closeHandler()
        if pCallBack then
            pCallBack()
        end
        return self:close()
    end
    local closeBtnItem=GetButtonItem6("newUI_closeBtn.png",closeHandler)
    closeBtnItem:setPosition(bgSize.width-30,bgSize.height-23)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
     
    local closeBtn=CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    closeBtn:setPosition(0,0)
    self.bgLayer:addChild(closeBtn)

    -- 内容
    local dialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(13,13,2,2),function ()end)
    dialogBg2:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-16,dialogHeight))
    dialogBg2:setAnchorPoint(ccp(0.5,0))
    dialogBg2:setPosition(self.bgLayer:getContentSize().width/2,30)
    self.bgLayer:addChild(dialogBg2)

    if scrollFlag==true then
        -- self.bgLayer:setContentSize(CCSizeMake(bgSize.width,defultHeight + dialogHeight))
        -- nameLb:setPositionY(self.bgLayer:getContentSize().height - 40)
        local cellHeight=height-20
        local isMoved=false
        local function tvCallBack(handler,fn,idx,cel)
            if fn=="numberOfCellsInTableView" then
                return 1
            elseif fn=="tableCellSizeForIndex" then
                local tmpSize=CCSizeMake(textWidth,cellHeight)
                return  tmpSize
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                local posY=cellHeight
                for k,v in pairs(textLbTb) do
                    local alignment,richFlag=kCCTextAlignmentLeft,false
                    if textFormatTb and textFormatTb[k] then
                        alignment=textFormatTb[k].alignment or kCCTextAlignmentLeft
                        richFlag=textFormatTb[k].richFlag or false
                    end
                    -- print("textHeightTb[k]---?",textHeightTb[k])
                    cell:addChild(v)
                    if alignment==kCCTextAlignmentCenter then
                        v:setPosition((dialogBg2:getContentSize().width-textWidth)/2,posY)
                    else
                        v:setPosition(0,posY)
                    end
                    posY=posY-textHeightTb[k]-subH
                end

                return cell
            elseif fn=="ccTouchBegan" then
                isMoved=false
                return true
            elseif fn=="ccTouchMoved" then
                isMoved=true
            elseif fn=="ccTouchEnded"  then

            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(textWidth,dialogHeight-20),nil)
        self.tv:setTableViewTouchPriority(-(layerNum-1)*20-3)
        self.tv:setPosition(ccp(20,10))
        dialogBg2:addChild(self.tv,2)
        self.tv:setMaxDisToBottomOrTop(120)
    else
        local startH=15
        for k,v in pairs(textLbTb) do
            dialogBg2:addChild(v)
            local alignment,richFlag=kCCTextAlignmentLeft,false
            if textFormatTb and textFormatTb[k] then
                alignment=textFormatTb[k].alignment or kCCTextAlignmentLeft
                richFlag=textFormatTb[k].richFlag or false
            end
            -- print("textHeightTb[k]---?",textHeightTb[k])
            if alignment==kCCTextAlignmentCenter then
                v:setPosition((dialogBg2:getContentSize().width-textWidth)/2,dialogBg2:getContentSize().height-startH)
            else
                v:setPosition(20,dialogBg2:getContentSize().height-startH)
            end
            startH=startH+textHeightTb[k]+subH
        end
    end

    -- local sureItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",closeHandler,nil,getlocal("confirm"),G_t8)
    -- local sureBtn=CCMenu:createWithItem(sureItem)
    -- sureBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    -- sureBtn:setPosition(ccp(bgSize.width/2,60))
    -- dialogBg:addChild(sureBtn)

    sceneGame:addChild(self.dialogLayer,layerNum)
    return self.dialogLayer

end

function tipShowSmallDialog:initStrInfo1(layerNum, istouch, isuseami, pCallBack, titleStr, textTab, textColorTab, textSize, textFormatTb, specialMark, speciaTb, pTb)
    self.isTouch = istouch
    self.isUseAmi = isuseami
    self.layerNum = layerNum
    local nameFontSize = 30
    local isCrazyTank
    if pTb and pTb.isCrazyTank then
        isCrazyTank = pTb.isCrazyTank
    end
    
    if G_getCurChoseLanguage() == "ar" and specialMark == "ydcz" then
        nameFontSize = 20
    end
    
    base:removeFromNeedRefresh(self) --停止刷新
    
    local function tmpFunc()
    end
    local rrect = CCRect(0, 50, 1, 1)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchEnabled(true)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    
    local function touchLuaSpr()
        PlayEffect(audioCfg.mouseClick)
        local function touchHandler()
            if pCallBack then
                pCallBack()
            end
            return self:close()
        end
        if self.tv then
            if self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                touchHandler()
            end
        else
            touchHandler()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(255 * 0.7)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    local everyCellH = 170
    local jianGeH = 30
    local bgSize = CCSizeMake(560, 30 + jianGeH * 2)
    local textLbTb = {}
    local height = 10
    local subH = 10
    if titleStr == nil or titleStr == "" then
        bgSize.height = bgSize.height - 30
    end
    if pTb and pTb.extDesc then
        bgSize.height = bgSize.height + (pTb.extDescH or 30)
    end
    local textWidth = bgSize.width - 60
    if isCrazyTank == true then
        bgSize.width = 401
        textWidth = bgSize.width - 80
    end
    local textHeightTb = {}
    for k, v in pairs(textTab) do
        local alignment, richFlag, colorTb, fontSize, ws, isBold, color = kCCTextAlignmentLeft, false, {}, (textSize or 25), nil, false
        if textSize == nil and isCrazyTank == true then
            fontSize = 22
        end
        if textFormatTb and textFormatTb[k] then
            alignment = textFormatTb[k].alignment or kCCTextAlignmentLeft
            richFlag = textFormatTb[k].richFlag or false
            colorTb = textFormatTb[k].richColor or {}
            if textFormatTb[k].fontSize then
                fontSize = textFormatTb[k].fontSize
            end
            ws = textFormatTb[k].ws
            isBold = textFormatTb[k].bold or false
            color = textFormatTb[k].color
        end
        local textlb
        -- print("richFlag----->",richFlag)
        if richFlag == true then
            textlb, textHeightTb[k] = G_getRichTextLabel(v, colorTb, fontSize, textWidth, alignment, kCCVerticalTextAlignmentTop)
        else
            local fontType = (isBold == true) and "Helvetica-bold" or nil
            textlb = GetTTFLabelWrap(v, fontSize, CCSize(textWidth, 0), alignment, kCCVerticalTextAlignmentTop, fontType)
            textHeightTb[k] = textlb:getContentSize().height
        end
        if textColorTab and richFlag == false then
            if textColorTab[k] ~= nil then
                textlb:setColor(textColorTab[k])
            else
                textlb:setColor(G_ColorWhite)
            end
        end
        if color then
            textlb:setColor(color)
        end
        textlb:setAnchorPoint(ccp(0, 1))
        if ws ~= nil then --行间距
            height = height + textHeightTb[k] + ws
        else
            height = height + textHeightTb[k] + subH
        end
        textLbTb[k] = textlb
    end
    local dialogHeight = height + 20
    local textTotalHeight = dialogHeight
    local maxHeight = 620
    if G_isIphone5() == true then
        maxHeight = 720
    end
    if isCrazyTank == true then
        maxHeight = 570
    end
    if dialogHeight > maxHeight then
        scrollFlag = true
        dialogHeight = maxHeight
    end
    bgSize.height = bgSize.height + dialogHeight
    -- rewardItem
    local function touchHandler()
    end
    local bgPic = ((isCrazyTank == true) and "crazytank_sdbg1.png" or "rewardPanelBg1.png")
    local bgRect = ((isCrazyTank == true) and CCRect(100, 100, 1, 1) or CCRect(30, 30, 1, 1))
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName(bgPic, bgRect, touchHandler)
    self.bgLayer = dialogBg
    -- self.bgLayer:setTouchPriority(-(layerNum-1)*20-2)
    self.bgLayer:setContentSize(bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)
    
    if specialMark == "xlpdOverShow" then
        self:showOverType(speciaTb.overType)
    elseif specialMark == "xlpd_upLvlStr" then
        self:showPdLvl()
    end
    -- 内容
    local bg2W = self.bgLayer:getContentSize().width - 40
    if isCrazyTank == true then
        bgSize.width = 401
        textWidth = bgSize.width - 80
        bg2W = self.bgLayer:getContentSize().width - 24
    end
    local dialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelBg2.png", CCRect(20, 20, 1, 1), function ()end)
    dialogBg2:setContentSize(CCSizeMake(bg2W, dialogHeight))
    dialogBg2:setAnchorPoint(ccp(0.5, 0))
    if pTb and pTb.extDesc then
        dialogBg2:setPosition(self.bgLayer:getContentSize().width / 2, 30 + (pTb.extDescH or 30))
    else
        dialogBg2:setPosition(self.bgLayer:getContentSize().width / 2, 30)
    end
    self.bgLayer:addChild(dialogBg2)
    
    if textTotalHeight > dialogHeight then
        local cellHeight = height - 10
        local isMoved = false
        local function tvCallBack(handler, fn, idx, cel)
            if fn == "numberOfCellsInTableView" then
                return 1
            elseif fn == "tableCellSizeForIndex" then
                local tmpSize = CCSizeMake(textWidth, cellHeight)
                return tmpSize
            elseif fn == "tableCellAtIndex" then
                local cell = CCTableViewCell:new()
                cell:autorelease()
                
                local posY = cellHeight
                for k, v in pairs(textLbTb) do
                    local alignment, richFlag, ws = kCCTextAlignmentLeft, false
                    if textFormatTb and textFormatTb[k] then
                        alignment = textFormatTb[k].alignment or kCCTextAlignmentLeft
                        richFlag = textFormatTb[k].richFlag or false
                        ws = textFormatTb[k].ws
                    end
                    -- print("textHeightTb[k]---?",textHeightTb[k])
                    cell:addChild(v)
                    if alignment == kCCTextAlignmentCenter then
                        v:setPosition((dialogBg2:getContentSize().width - textWidth) / 2, posY)
                    else
                        v:setPosition(0, posY)
                        if isCrazyTank == true then
                            v:setPosition(19, posY)
                        end
                    end
                    if ws ~= nil then
                        posY = posY - textHeightTb[k] - ws
                    else
                        posY = posY - textHeightTb[k] - subH
                    end
                    if pTb and pTb.showSLine then
                        G_addSp(cell, ccp((textWidth) / 2, posY+10), pTb.showSLine, {anchorCcp=ccp(0.5,0.5),childNum=4,scale=pTb.scale})
                    end
                end
                
                return cell
            elseif fn == "ccTouchBegan" then
                isMoved = false
                return true
            elseif fn == "ccTouchMoved" then
                isMoved = true
            elseif fn == "ccTouchEnded" then
                
            end
        end
        local hd = LuaEventHandler:createHandler(tvCallBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bg2W, dialogHeight - 20), nil)
        self.tv:setTableViewTouchPriority(-(layerNum - 1) * 20 - 3)
        self.tv:setPosition(ccp(10, 10))
        dialogBg2:addChild(self.tv, 2)
        self.tv:setMaxDisToBottomOrTop(120)
    else
        local startH = 20
        for k, v in pairs(textLbTb) do
            dialogBg2:addChild(v)
            local alignment, richFlag, ws = kCCTextAlignmentLeft, false
            if textFormatTb and textFormatTb[k] then
                alignment = textFormatTb[k].alignment or kCCTextAlignmentLeft
                richFlag = textFormatTb[k].richFlag or false
                ws = textFormatTb[k].ws
            end
            -- print("textHeightTb[k]---?",textHeightTb[k])
            if alignment == kCCTextAlignmentCenter then
                if SizeOfTable(textLbTb) == 1 then
                    v:setPosition((dialogBg2:getContentSize().width - textWidth) / 2, dialogBg2:getContentSize().height * 0.5 + textHeightTb[k] * 0.5)
                else
                    v:setPosition((dialogBg2:getContentSize().width - textWidth) / 2, dialogBg2:getContentSize().height - startH)
                end
            else
                v:setPosition(10, dialogBg2:getContentSize().height - startH)
                if isCrazyTank == true then
                    v:setPosition(29, dialogBg2:getContentSize().height - startH)
                end
            end
            if ws ~= nil then
                startH = startH + textHeightTb[k] + ws
            else
                startH = startH + textHeightTb[k] + subH
            end
            if pTb and pTb.showSLine then
                G_addSp(dialogBg2, ccp((dialogBg2:getContentSize().width) / 2, dialogBg2:getContentSize().height - startH+10), pTb.showSLine, {anchorCcp=ccp(0.5,0.5),childNum=4,scale=1,scale=pTb.scale})
            end
        end
    end
    local lineSp1 = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineSp1:setAnchorPoint(ccp(0.5, 1))
    lineSp1:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(lineSp1)
    local lineSp2 = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineSp2:setAnchorPoint(ccp(0.5, 0))
    lineSp2:setPosition(ccp(self.bgLayer:getContentSize().width / 2, lineSp2:getContentSize().height))
    self.bgLayer:addChild(lineSp2)
    lineSp2:setRotation(180)
    
    -- local pointSp1=CCSprite:createWithSpriteFrameName("pointThree.png")
    -- pointSp1:setPosition(ccp(5,self.bgLayer:getContentSize().height/2))
    -- self.bgLayer:addChild(pointSp1)
    -- local pointSp2=CCSprite:createWithSpriteFrameName("pointThree.png")
    -- pointSp2:setPosition(ccp(self.bgLayer:getContentSize().width-5,self.bgLayer:getContentSize().height/2))
    -- self.bgLayer:addChild(pointSp2)
    -- 标题
    if isCrazyTank == true then
        nameFontSize = 24
    end
    if titleStr and titleStr ~= "" then
        local lightSp = CCSprite:createWithSpriteFrameName("newGreenFadeLight.png")
        lightSp:setAnchorPoint(ccp(0.5, 0.5))
        lightSp:setPosition(self.bgLayer:getContentSize().width / 2, bgSize.height - 45)
        lightSp:setScaleX(3)
        self.bgLayer:addChild(lightSp)

        local tempLb = GetTTFLabel(titleStr, nameFontSize, true)
        if G_getW(tempLb) >= 320 then
            nameFontSize = 18
        end
        
        local nameLb = GetTTFLabelWrap(titleStr, nameFontSize, CCSizeMake(320, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom, "Helvetica-bold")
        nameLb:setAnchorPoint(ccp(0.5, 0.5))
        nameLb:setPosition(bgSize.width / 2, bgSize.height - 35)
        nameLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(nameLb)
        local nameLb2 = GetTTFLabel(titleStr, nameFontSize, true)
        local realNameW = nameLb2:getContentSize().width
        if realNameW > nameLb:getContentSize().width then
            realNameW = nameLb:getContentSize().width
        end
        if isCrazyTank ~= true then
            for i = 1, 2 do
                local pointSp = CCSprite:createWithSpriteFrameName("newPointRect.png")
                local anchorX = 1
                local posX = bgSize.width / 2 - (realNameW / 2 + 20)
                local pointX = -7
                if i == 2 then
                    anchorX = 0
                    posX = bgSize.width / 2 + (realNameW / 2 + 20)
                    pointX = 15
                end
                pointSp:setAnchorPoint(ccp(anchorX, 0.5))
                pointSp:setPosition(posX, nameLb:getPositionY())
                self.bgLayer:addChild(pointSp)
                local pointLineSp = CCSprite:createWithSpriteFrameName("newPointLine.png")
                pointLineSp:setAnchorPoint(ccp(0, 0.5))
                pointLineSp:setPosition(pointX, pointSp:getContentSize().height / 2)
                pointSp:addChild(pointLineSp)
                if i == 1 then
                    pointLineSp:setRotation(180)
                end
            end
        else
            lightSp:setOpacity(0)
        end
    end
    if pTb and pTb.extDesc then
        G_addLb(dialogBg, ccp((dialogBg:getContentSize().width) / 2, 20), pTb.extDesc, G_getLS(22, 17),{anchorCcp=ccp(0.5,0),childNum=4,fColor=G_ColorRed})
    end
    -- 下面的点击屏幕继续
    local clickLbPosy = -80
    local tmpLb = GetTTFLabel(getlocal("click_screen_continue"), 25)
    local clickLb = GetTTFLabelWrap(getlocal("click_screen_continue"), 25, CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    clickLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, clickLbPosy))
    self.bgLayer:addChild(clickLb)
    local arrowPosx1, arrowPosx2
    local realWidth, maxWidth = tmpLb:getContentSize().width, clickLb:getContentSize().width
    if realWidth > maxWidth then
        arrowPosx1 = self.bgLayer:getContentSize().width / 2 - maxWidth / 2
        arrowPosx2 = self.bgLayer:getContentSize().width / 2 + maxWidth / 2
    else
        arrowPosx1 = self.bgLayer:getContentSize().width / 2 - realWidth / 2
        arrowPosx2 = self.bgLayer:getContentSize().width / 2 + realWidth / 2
    end
    local smallArrowSp1 = CCSprite:createWithSpriteFrameName("smallGreenArrow.png")
    smallArrowSp1:setPosition(ccp(arrowPosx1 - 15, clickLbPosy))
    self.bgLayer:addChild(smallArrowSp1)
    local smallArrowSp2 = CCSprite:createWithSpriteFrameName("smallGreenArrow.png")
    smallArrowSp2:setPosition(ccp(arrowPosx1 - 25, clickLbPosy))
    self.bgLayer:addChild(smallArrowSp2)
    smallArrowSp2:setOpacity(100)
    local smallArrowSp3 = CCSprite:createWithSpriteFrameName("smallGreenArrow.png")
    smallArrowSp3:setPosition(ccp(arrowPosx2 + 15, clickLbPosy))
    self.bgLayer:addChild(smallArrowSp3)
    smallArrowSp3:setRotation(180)
    local smallArrowSp4 = CCSprite:createWithSpriteFrameName("smallGreenArrow.png")
    smallArrowSp4:setPosition(ccp(arrowPosx2 + 25, clickLbPosy))
    self.bgLayer:addChild(smallArrowSp4)
    smallArrowSp4:setOpacity(100)
    smallArrowSp4:setRotation(180)
    
    local space = 20
    smallArrowSp1:runAction(G_actionArrow(1, space))
    smallArrowSp2:runAction(G_actionArrow(1, space))
    smallArrowSp3:runAction(G_actionArrow(-1, space))
    smallArrowSp4:runAction(G_actionArrow(-1, space))

    if isCrazyTank == true then
        smallArrowSp1:setOpacity(0)
        smallArrowSp2:setOpacity(0)
        smallArrowSp3:setOpacity(0)
        smallArrowSp4:setOpacity(0)
        lineSp1:setOpacity(0)
        lineSp2:setOpacity(0)
    end
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    return self.dialogLayer
    
end
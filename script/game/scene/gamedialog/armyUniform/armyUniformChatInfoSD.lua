
-- 聊天界面 任务信息小面板（显示军装和形象）
armyUniformChatInfoSD = smallDialog:new()
function armyUniformChatInfoSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 530
    nc.dialogHeight = 750
    
    spriteController:addPlist("public/armyUniform/armyUniformImage.plist")
    spriteController:addTexture("public/armyUniform/armyUniformImage.pvr.ccz")
    G_ap("boatImage/worldMap/richMineAndLandForm2")
    G_ap("boatImage/worldMap/worldMapBtn")
    G_ap("public/player/playerPhotoChange2")
    G_ap("public/player/armyUniformEff")

    return nc
end

function armyUniformChatInfoSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removePlist("public/armyUniform/armyUniformImage.plist")
    spriteController:removeTexture("public/armyUniform/armyUniformImage.pvr.ccz")

    G_rp("boatImage/worldMap/richMineAndLandForm2")
    G_rp("boatImage/worldMap/worldMapBtn")
    G_rp("public/player/playerPhotoChange2")
    G_rp("public/player/armyUniformEff")

    -- spriteController:removeTexture("public/armyUniform/armyUniform_indexBg.jpg")
end

function armyUniformChatInfoSD:init(layerNum, parent, userId, params)
    
    self.layerNum = layerNum
    self.parent = parent
    self.userId = userId
    self.armyUniformVo = armyUniformVoApi:getUserArmyUniformData(self.userId)
    self.params = params

    self.showRoleTitleId = nil
    if roleTitleVoApi:checkOpen() and self.armyUniformVo then
        self.showRoleTitleId = self.armyUniformVo.roleTitleId
    end
    if self.showRoleTitleId ~= nil then
        self.dialogHeight = 820
    end
    
    -- print("userId", userId)
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(266, 60, 1, 1), function()end)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.bgLayer = dialogBg
    
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0,0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))
     
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum-1)*20-4)
    self.closeBtn:setPosition(self.dialogWidth-closeBtnItem:getContentSize().width-12,self.dialogHeight-closeBtnItem:getContentSize().height-10)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("player_message_info_title"), G_t4)
    titleLb:setColor(G_ColorWhite)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    self:initContent()
    
    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), close)
    touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    
    sceneGame:addChild(self.dialogLayer, self.layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
end

function armyUniformChatInfoSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg, 1)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height

    local startPosY = bgHeight - 20
    if self.showRoleTitleId ~= nil then
        startPosY = bgHeight - 100
        local roleTitleBg = G_addSp(self.contentBg, ccp(bgWidth/2, bgHeight), "roleTitle_bg1.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
        roleTitleVoApi:addTitleForPlayerInfo(roleTitleBg, self.showRoleTitleId)
    end

    local photoParams = {}
    photoParams.posX = 20
    photoParams.posY = startPosY
    photoParams.headWidth = 90
    photoParams.parent = self.contentBg
    
    if type(self.params.pic) == "table" then
        photoParams.pic = self.params.pic[1]
        photoParams.border = self.params.pic[2] or ""
        photoParams.add = self.params.pic[3] or ""
    else
        photoParams.pic = self.params.pic
        photoParams.border = ""
        photoParams.add = ""
    end
    unionDrillVoApi:addPhoto(photoParams)
    
    local backSprie = self.contentBg
    local contentPosX = photoParams.posX + photoParams.headWidth + 20
    if G_getCurChoseLanguage() == "ar" then
        contentPosX = photoParams.posX + photoParams.headWidth + 50
    end
    local contentPosY = photoParams.posY
    -- 显示玩家信息文字
    if self.params.content then
        for k = 1, 4 do
            local v = self.params.content[k]
            if v ~= nil then
                local message = v[1]
                local size = G_getLS(20, 16)
                local color = v[3]
                if message == nil then
                    message = ""
                end
                
                local contentLb = GetTTFLabelWrap(message, size, CCSizeMake(backSprie:getContentSize().width - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter);
                contentLb:setAnchorPoint(ccp(0, 1))
                contentLb:setPosition(ccp(contentPosX, contentPosY))
                backSprie:addChild(contentLb, 2)
                if color ~= nil then
                    contentLb:setColor(color)
                end
                
                if k == 1 then
                    --军衔图标
                    local rankSp = nil
                    local spScale = 0.7
                    if rank and rank > 0 then
                        local pic = playerVoApi:getRankIconName(rank)
                        if pic then
                            rankSp = CCSprite:createWithSpriteFrameName(pic)
                            if rankSp then
                                local contentLb1 = GetTTFLabel(message, size)
                                local lbWidth = contentLb1:getContentSize().width
                                if contentLb1:getContentSize().width > contentLb:getContentSize().width then
                                    lbWidth = contentLb:getContentSize().width
                                end
                                rankSp:setScale(spScale)
                                local rankPosX = lbWidth + rankSp:getContentSize().width / 2 * spScale + 30
                                local rankPosY = contentPosY - (rankSp:getContentSize().height < 50 and 34 or rankSp:getContentSize().height / 2) * spScale + 5
                                if G_getCurChoseLanguage() == "ar" then
                                    rankPosX = rankPosX + 35
                                    rankPosX = bgWidth - rankPosX
                                end
                                rankSp:setPosition(rankPosX, rankPosY)
                                backSprie:addChild(rankSp, 2)
                            end
                        end
                    end
                    --跨服战排名前3名称号图标
                    local wrIcon = nil
                    local iconScale = 0.7
                    local serverWarRank = self.params.serverWarRank or 0
                    local startTime = self.params.startTime or 0
                    if serverWarRank and serverWarRank > 0 and startTime and startTime > 0 and serverWarPersonalVoApi then
                        local icon, sType = serverWarPersonalVoApi:getRankIcon(serverWarRank, startTime)
                        if icon and (sType == 1 or sType == 2) then
                            local function showTip()
                                if G_checkClickEnable() == false then
                                    do
                                        return
                                    end
                                else
                                    base.setWaitTime = G_getCurDeviceMillTime()
                                end
                                PlayEffect(audioCfg.mouseClick)
                                
                                smallDialog:showServerWarRankDialog("TankInforPanel.png", CCSizeMake(550, 250), CCRect(0, 0, 400, 350), CCRect(130, 50, 1, 1), true, self.layerNum + 1, serverWarRank)
                            end
                            wrIcon = LuaCCSprite:createWithSpriteFrameName(icon, showTip)
                            if wrIcon then
                                local contentLb1 = GetTTFLabel(message, size)
                                local lbWidth = contentLb1:getContentSize().width
                                if contentLb1:getContentSize().width > contentLb:getContentSize().width then
                                    lbWidth = contentLb:getContentSize().width
                                end
                                if rankSp then
                                    lbWidth = lbWidth + rankSp:getContentSize().width * spScale
                                end
                                wrIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                                wrIcon:setScale(iconScale)
                                wrIcon:setPosition(ccp(contentPosX + lbWidth + wrIcon:getContentSize().width / 2 * iconScale + 15, contentPosY - wrIcon:getContentSize().height / 2 * iconScale + 5))
                                backSprie:addChild(wrIcon, 2)
                                
                                if sType == 2 then
                                    local graySp = GraySprite:createWithSpriteFrameName(icon)
                                    if graySp then
                                        graySp:setPosition(getCenterPoint(wrIcon))
                                        wrIcon:addChild(graySp, 1)
                                        wrIcon:setOpacity(0)
                                    end
                                end
                            end
                        end
                    end
                end
                --侦查按钮，弹出侦查敌人基地和部队的选择按钮面板
                if k == 2 and self.params.targetName and bagVoApi:isShowSearchBtn() == true and G_checkIsSameString(self.userId, playerVoApi:getUid()) == false then
                    local function showSelectSmallDialog()
                        if G_checkClickEnable() == false then
                            do return end
                        else
                            base.setWaitTime = G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)
                        bagVoApi:showSelectSearchSmallDialog(self.params.targetName, self.layerNum + 1)
                    end
                    local selectItem = GetButtonItem6("aum_chatBtn_search.png", showSelectSmallDialog, getlocal("scout_btn"), G_getLS(20, 16), 37, 85, 1)
                    selectItem:setPosition(bgWidth - 70, bgHeight - 50)
                    
                    selectMenu = CCMenu:createWithItem(selectItem)
                    selectMenu:setPosition(0, 0)
                    selectMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                    backSprie:addChild(selectMenu)
                end
            end
            contentPosY = contentPosY - 30
        end
    end
    
    local tvPosY = startPosY - 105
    local tvHeight = tvPosY - 120
    
    local sPosY = tvHeight - 50
    local yDiff = 100
    
    local equipBgPos = {
        {60, sPosY - yDiff * 1}, -- 帽子
        {60, sPosY - yDiff * 2}, -- 衣服
        {60, sPosY - yDiff * 3}, -- 鞋子
        {bgWidth - 60, sPosY - yDiff * 1}, -- 对讲机
        {bgWidth - 60, sPosY - yDiff * 2}, -- 匕首
        {bgWidth - 60, sPosY - yDiff * 3}, -- 手枪
        {bgWidth / 2, sPosY - yDiff * 3 - 45}, -- 步枪
        {60, sPosY}, -- 饰品
    }
    
    local function tvCallBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, tvHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            -- local bottomBg = CCSprite:create("public/armyUniform/armyUniform_indexBg.jpg")
            -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            -- bottomBg:setAnchorPoint(ccp(0.5, 0))
            -- bottomBg:setPosition(bgWidth / 2, -230)
            -- cell:addChild(bottomBg)

            local bottomBg

                if type(self.params.pic) == "table" and self.params.pic[5] and self.params.pic[5][1] and self.params.pic[5][2] and base.serverTime < self.params.pic[5][2] then
					-- 玩家名片
					bottomBg = playerVoApi:addCardSp(cell, self.params.pic[5][1], self.params.pic[5][2], {pos=ccp(bgWidth / 2, 0), anchorPoint=ccp(0.5, 0),childNum=0, c4OffsetY=280, c6LeftLeafOffsetX=-42})
                    -- 头像底
                    G_addSp_noPlist(self.bgLayer, "public/player/businessCard/player_card_title.png", ccp(self.dialogWidth*0.5, self.dialogHeight-50), {anchorCcp=ccp(0.5, 1), childNum=0})
				else
				bottomBg=G_addSp(cell, ccp(bgWidth / 2, 0), "worldMapInfoBkg.png", {anchorCcp=ccp(0.5,0), childNum=0})
			end
            
            local showImgID = armyUniformVoApi:getUserImageId(self.userId)
            local imageSp = CCSprite:createWithSpriteFrameName("armyUniform_image_" .. showImgID .. ".png")
            imageSp:setAnchorPoint(ccp(0.5, 0))
            imageSp:setPosition(bgWidth / 2, 0)
            imageSp:setScale((tvHeight - 20) / imageSp:getContentSize().height)
            cell:addChild(imageSp)

            if showImgID == "i16" then
                G_addOneEff(imageSp, ccp(G_getW(imageSp)/2, G_getH(imageSp)/2+100), 9, "armyUnformEff_"..showImgID.."_", {isblend=false, startIdx=0, scale=2, delay=0.1, childNum=1})
            end
            
            local bgScale = 0.67
            
            -- 徽章底框
            local medalBgSp = CCSprite:createWithSpriteFrameName("aum_posBg3.png")
            medalBgSp:setAnchorPoint(ccp(0.5, 0.5))
            medalBgSp:setPosition(equipBgPos[8][1], equipBgPos[8][2])
            medalBgSp:setScale(bgScale)
            cell:addChild(medalBgSp)

            local auId=self.armyUniformVo.medal
            if auId and tonumber(auId)~=-1 then
                -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
                -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
                
                local pic=achievementSelectVoApi:getIcon(auId)
                local medalSp = CCSprite:createWithSpriteFrameName(pic)
                medalSp:setPosition(getCenterPoint(medalBgSp))
                medalBgSp:addChild(medalSp)
                medalSp:setScale(0.8)

                achievementSelectVoApi:addEffSp(medalSp, auId)
            end
            
            for k = 1, armyUniformVoApi:getConfig("equipNums") do
                
                local bgPic = "aum_posBg" .. (k < 7 and 1 or 2) .. ".png"
                
                local equipBgSp = CCSprite:createWithSpriteFrameName(bgPic)
                equipBgSp:setAnchorPoint(ccp(0.5, 0.5))
                equipBgSp:setPosition(equipBgPos[k][1], equipBgPos[k][2])
                equipBgSp:setTag(k)
                equipBgSp:setScale(bgScale)
                cell:addChild(equipBgSp)
                
                local id = armyUniformVoApi:getUserPlanEquipId(self.userId, k)
                local vo = armyUniformVoApi:getUserArmyUniformVo(self.userId, id)
                if vo then
                    local iconSp, iconBgTmp = armyUniformVoApi:getIconSp(vo, {bg = 1, parent = self, showType = 3, noLock = 1})
                    iconSp:setPosition(getCenterPoint(equipBgSp))
                    equipBgSp:addChild(iconSp, 1)
                else
                    local iconSp = CCSprite:createWithSpriteFrameName("aum_posIcon_"..k..".png")
                    iconSp:setPosition(getCenterPoint(equipBgSp))
                    equipBgSp:addChild(iconSp, 1)
                end
            end
            
            return cell
        elseif fn == "ccTouchBegan" then
            return true
        elseif fn == "ccTouchMoved" then
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    local armyUniformTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth - 3, tvHeight), nil)
    armyUniformTv:setPosition(2, 120)
    armyUniformTv:setMaxDisToBottomOrTop(0)
    self.contentBg:addChild(armyUniformTv, 1)

    local btnNum = 0
    
    local leftStr, leftCallBack = self.params.leftStr, self.params.leftCallBack
    local rightStr, rightCallBack = self.params.rightStr, self.params.rightCallBack
    local str3, callBack3 = self.params.str3, self.params.callBack3
    local str4, callBack4 = self.params.str4, self.params.callBack4

    if leftStr and leftCallBack then
        btnNum = btnNum + 1
    end

    if rightStr and rightCallBack then
        btnNum = btnNum + 1
    end

    if str3 and callBack3 then
        btnNum = btnNum + 1
    end

    if str4 and callBack4 then
        btnNum = btnNum + 1
    end
    
    local btnPosXTb = G_getIconSequencePosx(2, bgWidth / btnNum, bgWidth/2, btnNum)
    local btnPosY = 75
    
    local operateMenu = CCMenu:create()
    operateMenu:setPosition(0, 0)
    operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(operateMenu)
    
    local initBtnNum = 1

    if leftStr and leftCallBack then
        local function leftHandler()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if pType == 1 then
                local success = leftCallBack()
                if success then
                    self:close()
                else
                    PlayEffect(audioCfg.mouseClick)
                end
            else
                if pType == 5 then
                    self:close()
                else
                    PlayEffect(audioCfg.mouseClick)
                    if pType == 2 then
                        self:realClose()
                    end
                end
                self:close()
                leftCallBack()
            end
        end
        local leftItem = GetButtonItem6("newBtn_sendEmail.png", leftHandler, leftStr, G_getLS(20, 16), 37, 85, 1)
        leftItem:setPosition(btnPosXTb[initBtnNum], btnPosY)
        operateMenu:addChild(leftItem)

        initBtnNum = initBtnNum + 1
    end
    
    if rightStr and rightCallBack then
        local function rightHandler()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if pType == 1 or pType == 5 then
                local success = rightCallBack()
                if success then
                    self:close()
                else
                    PlayEffect(audioCfg.mouseClick)
                end
            else
                PlayEffect(audioCfg.mouseClick)
                if pType == 3 or pType == 4 then
                    rightCallBack()
                else
                    self:close()
                    rightCallBack()
                end
            end
        end
        local rightItem = GetButtonItem6("newBtn_siLiao.png", rightHandler, rightStr, G_getLS(20, 16), 37, 85, 1)
        rightItem:setPosition(btnPosXTb[initBtnNum], btnPosY)
        operateMenu:addChild(rightItem)

        initBtnNum = initBtnNum + 1
    end
    
    --目前只有聊天屏蔽按钮用，pType==1
    if str3 and callBack3 then
        local function clickHandler3()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if callBack3 then
                callBack3()
            end
        end
        local shieldItem = GetButtonItem6("newBtn_black.png", clickHandler3, str3, G_getLS(20, 16), 37, 85, 1)
        shieldItem:setPosition(btnPosXTb[initBtnNum], btnPosY)
        operateMenu:addChild(shieldItem)

        initBtnNum = initBtnNum + 1
    end
    
    if str4 and callBack4 then
        local function clickHandler4()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            if callBack4 then
                callBack4()
            end
        end
        local listItem = GetButtonItem6("newBtn_addFriend.png", clickHandler4, str4, G_getLS(20, 16), 37, 85, 1)
        listItem:setPosition(btnPosXTb[initBtnNum], btnPosY)
        operateMenu:addChild(listItem)
    end
end

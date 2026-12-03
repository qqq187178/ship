-- 军装 选择形象
armyUniformSelectImageSD = smallDialog:new()

function armyUniformSelectImageSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    require "luascript/script/componet/pageDialog"

    nc.selectPageIdx = 1
    
    spriteController:addPlist("public/unionDrill/unionDrillMapImage1.plist")
    spriteController:addTexture("public/unionDrill/unionDrillMapImage1.pvr.ccz")
    return nc
end

function armyUniformSelectImageSD:dispose()
    
    self.bgLayer = nil
    self = nil
    
    spriteController:removePlist("public/unionDrill/unionDrillMapImage1.plist")
    spriteController:removeTexture("public/unionDrill/unionDrillMapImage1.pvr.ccz")
    
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function armyUniformSelectImageSD:init(layerNum, parent)
    
    self.layerNum = layerNum
    self.parent = parent
    self.isTouch = false
    self.isUseAmi = true
    
    local function touchHander()
    end
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), touchHander)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true)
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(550, 700)
    self.bgLayer:setContentSize(self.bgSize)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.bgLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self:show()
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1)
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2)
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)
    
    local titleFontSize, titleFontColor = 26, ccc3(183, 247, 255)
    
    local titleLb = GetTTFLabel(getlocal("armyUniform_selectImage"), G_t5)
    titleLb:setColor(titleFontColor)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.bgSize.width / 2, self.bgSize.height - 23))
    dialogBg:addChild(titleLb)
    
    self:initContent()

    -- 关闭按钮
    local function close()
        PlayEffect(audioCfg.mouseClick)
        return self:close()
    end
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.closeBtn:setPosition(ccp(self.bgSize.width - closeBtnItem:getContentSize().width, self.bgSize.height - closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn)
end

function armyUniformSelectImageSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSizeMake(self.bgSize.width - 4, self.bgSize.height - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(self.bgSize.width / 2, self.bgSize.height - 50)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local pointSpTb = {}
    local imageList = armyUniformVoApi:getImageList()
    local pageNum = #imageList
    local posXTb = G_getIconSequencePosx(2, 30, bgWidth / 2, pageNum)
    for k, v in pairs(imageList) do
        local pointBg = CCSprite:createWithSpriteFrameName("unionDrill_pointBg.png")
        pointBg:setPosition(posXTb[k], 135)
        self.contentBg:addChild(pointBg, 2)
        
        local pointIcon = CCSprite:createWithSpriteFrameName("unionDrill_pointIcon.png")
        pointIcon:setPosition(pointBg:getPosition())
        self.contentBg:addChild(pointIcon, 3)
        
        pointSpTb[k] = pointIcon
        if k ~= self.selectPageIdx then
            pointIcon:setVisible(false)
        end
    end
    
    local isUnlock = armyUniformVoApi:checkImageUnlock(imageList[self.selectPageIdx].iid)
    
    local imageBgSp2 = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    imageBgSp2:setContentSize(CCSizeMake(bgWidth, 110))
    imageBgSp2:setAnchorPoint(ccp(0.5, 0))
    imageBgSp2:setPosition(bgWidth / 2, 5)
    self.contentBg:addChild(imageBgSp2, 2)
    
    -- 更换
    local function selectHandler()
        PlayEffect(audioCfg.mouseClick)
        local infoData = imageList[self.selectPageIdx]
        if infoData then
            local function replaceHandler()
                local function requestCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                        eventDispatcher:dispatchEvent("armyUniform.plan.refresh", {rType = 1})
                        self:close()
                    end
                end
                socketHelper:armyUniformImageSet(requestCallBack, infoData.iid)
            end
            local function unlockHandler()
                local function requestCallBack(fn, data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true then
                        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                        if infoData.param > 0 then
                            playerVoApi:setGems(playerVoApi:getGems() - infoData.param)
                        end
                        self:initContent()
                    end
                end
                socketHelper:armyUniformImageUnlock(requestCallBack, infoData.iid)
            end
            local isUnlockTmp = armyUniformVoApi:checkImageUnlock(infoData.iid)
            if isUnlockTmp == false and infoData.param > 0 then
                local function okHandler()
                    local costGems = infoData.param
                    local needGems = costGems - playerVoApi:getGems()
                    if needGems > 0 then
                        GemsNotEnoughDialog(nil, nil, needGems, self.layerNum + 1, costGems)
                    else
                        unlockHandler()
                    end
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), okHandler, getlocal("dialog_title_prompt"), getlocal("armyUniform_buyPrompt2", {infoData.param}), nil, self.layerNum + 1)
            else
                replaceHandler()
            end
        end
    end
    local selectBtnItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", selectHandler, nil, "", G_getLS(20, 16), 31)
    selectBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    selectBtnItem:setPosition(bgWidth / 2, 45)
    selectBtnItem:setVisible(false)
    selectBtnItem:setEnabled(false)
    local selectItemLb = tolua.cast(selectBtnItem:getChildByTag(31), "CCLabelTTF")
    
    local selectBtn = CCMenu:createWithItem(selectBtnItem)
    selectBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    selectBtn:setPosition(0, 0)
    self.contentBg:addChild(selectBtn, 2)
    
    local freeIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
    freeIcon:setAnchorPoint(ccp(1, 0))
    freeIcon:setPosition(selectBtnItem:getContentSize().width / 2, selectBtnItem:getContentSize().height + 2)
    freeIcon:setVisible(false)
    selectBtnItem:addChild(freeIcon, 1)
    
    local freeCost = GetTTFLabel("", 25)
    freeCost:setAnchorPoint(ccp(0, 0.5))
    freeCost:setPosition(freeIcon:getPositionX(), freeIcon:getPositionY() + freeIcon:getContentSize().height / 2 * freeIcon:getScale())
    freeCost:setVisible(false)
    selectBtnItem:addChild(freeCost, 1)
    
    local function refreshBtnStatus()
        local infoDataTmp = imageList[self.selectPageIdx]
        local isUnlockTmp = armyUniformVoApi:checkImageUnlock(infoDataTmp.iid)

        selectBtnItem:setVisible(true)
        selectBtnItem:setEnabled(true)
        local btnStr = getlocal("armorMatrix_change")
        if isUnlockTmp == false then
            btnStr = getlocal("skill_lock_btn2")
        end
        selectItemLb:setString(btnStr)

        if isUnlockTmp == false and infoDataTmp.param > 0 then
            freeIcon:setVisible(true)
            freeCost:setString(tostring(infoDataTmp.param))
            if playerVoApi:getGems() < infoDataTmp.param then
                freeCost:setColor(G_ColorRed)
            else
                freeCost:setColor(G_ColorWhite)
            end
            freeCost:setVisible(true)
        else
            freeIcon:setVisible(false)
            freeCost:setVisible(false)
        end
    end
    
    refreshBtnStatus()
    
    local function getPageLayer(infoData)
        local layer = CCLayer:create()
        layer:setContentSize(CCSizeMake(bgWidth, bgHeight))
        
        local imageBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
        imageBgSp:setContentSize(CCSizeMake(bgWidth, bgHeight - 115))
        imageBgSp:setAnchorPoint(ccp(0.5, 1))
        imageBgSp:setPosition(bgWidth / 2, bgHeight)
        imageBgSp:setOpacity(0)
        layer:addChild(imageBgSp)
        
        local imageSp = CCSprite:createWithSpriteFrameName("armyUniform_image_" .. infoData.iid .. ".png")
        imageSp:setAnchorPoint(ccp(0.5, 0))
        imageSp:setPosition(imageBgSp:getContentSize().width / 2, 0)
        imageSp:setScale((imageBgSp:getContentSize().height - 60) / imageSp:getContentSize().height)
        imageBgSp:addChild(imageSp)
        
        return layer
    end
    
    local function callBack(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return 1
        elseif fn == "tableCellSizeForIndex" then
            return CCSizeMake(bgWidth, bgHeight)
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            local bottomBg = CCSprite:create("public/armyUniform/armyUniform_indexBg.jpg")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            bottomBg:setAnchorPoint(ccp(0.5, 0))
            bottomBg:setPosition(bgWidth / 2, -280)
            cell:addChild(bottomBg)
            
            local layerList = {}
            for k, v in pairs(imageList) do
                local layer = getPageLayer(v)
                layer:setPosition(0, 0)
                cell:addChild(layer, 1)
                layerList[k] = layer
            end
            local pageTd = pageDialog:new()
            local function onPage(topage)
                for k, v in pairs(pointSpTb) do
                    if k == topage then
                        self.selectPageIdx = topage
                        v:setVisible(true)
                        refreshBtnStatus()
                    else
                        v:setVisible(false)
                    end
                end
            end
            pageTd:create("panelItemBg.png", CCSizeMake(bgWidth, bgHeight), CCRect(20, 20, 10, 10), cell, ccp(0, 0), self.layerNum, self.selectPageIdx, layerList, false, true, onPage, ccp(40, bgHeight / 2), ccp(bgWidth - 40, bgHeight / 2), nil, nil, nil, "aum_left_btn.png")
            
            return cell
        elseif fn == "ccTouchBegan" then
            self.isMoved = false
            return true
        elseif fn == "ccTouchMoved" then
            self.isMoved = true
        elseif fn == "ccTouchEnded" then
        end
    end
    local hd = LuaEventHandler:createHandler(callBack)
    local pageTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(bgWidth, bgHeight - 5), nil)
    pageTv:setPosition(0, 5)
    pageTv:setMaxDisToBottomOrTop(0)
    self.contentBg:addChild(pageTv, 1)
end



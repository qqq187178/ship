-- 批量分解 选择品质（颜色）通用面板  返回选择的table
decomposeSelectColorSD = smallDialog:new()

function decomposeSelectColorSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.tagOffset = 518
    nc.dialogHeight = 580
    nc.dialogWidth = 550
    
    spriteController:addPlist("public/alienStone/alienStoneImage.plist")
    spriteController:addTexture("public/alienStone/alienStoneImage.pvr.ccz")
    return nc
end

function decomposeSelectColorSD:init(layerNum, parent, okCallBack, maxColor, colorNameKey, fontColorTb)

    self.layerNum = layerNum
    self.parent = parent
    self.okCallBack = okCallBack
    self.maxQuality = maxColor
    
    local strSize2 = 22
    if G_getCurChoseLanguage() == "cn" or G_getCurChoseLanguage() == "ja" or G_getCurChoseLanguage() == "tw" or G_getCurChoseLanguage() == "ko" then
        strSize2 = 25
    end

    local descFontSize = 25
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        descFontSize = 22
    end
    --先算一下有可能换行的文本框高度，然后再确定整个对话框的高度
    local descLb = GetTTFLabelWrap(getlocal("accessory_bulkSale_title"), descFontSize, CCSizeMake(self.dialogWidth - 40, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    descLb:setAnchorPoint(ccp(0.5, 0.5))
    descLb:setColor(G_ColorYellowPro)
    self.dialogHeight = self.dialogHeight + descLb:getContentSize().height - 25
    descLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 90))
    local size = CCSizeMake(self.dialogWidth, self.dialogHeight)
    local function nilFunc()
    end
    local function close()
        return self:close()
    end
    local dialogBg = G_getNewDialogBg(size, getlocal("bulksale"), 23, nilFunc, layerNum, true, close)
    self.dialogLayer = CCLayer:create()
    self.bgLayer = dialogBg
    self.bgLayer:setContentSize(size)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), nilFunc);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    
    dialogBg:addChild(descLb, 2)
    
    self.checkBoxList = {}
    self.uncheckBoxList = {}
    self.selectQualityList = {}
    local capInSet = CCRect(9, 9, 2, 2)
    local startIndex = 1
    local posY = self.dialogHeight - 105 - descLb:getContentSize().height
    local diffX = 0
    if G_getCurChoseLanguage() == "cn" or G_getCurChoseLanguage() == "tw" then
        diffX = 125
    end
    for i = startIndex, self.maxQuality do
        local function onSelect(object, fn, tag)
            local quality = tag - self.tagOffset
            self:onSelectQuality(quality)
        end
        local offset = i
        local background = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", capInSet, onSelect)
        background:setTouchPriority(-(layerNum - 1) * 20 - 2)
        background:setAnchorPoint(ccp(0.5, 1))
        background:setContentSize(CCSizeMake(self.dialogWidth - 10, 80))
        background:setPosition(ccp(self.dialogWidth / 2, posY - 80 * (offset - 1)))
        background:setTag(self.tagOffset + i)
        
        if i ~= self.maxQuality then
            local lineSp = LuaCCScale9Sprite:createWithSpriteFrameName("new_small_line.png", CCRect(9, 0, 2, 2), function()end)
            lineSp:setContentSize(CCSizeMake(background:getContentSize().width - 40, lineSp:getContentSize().height))
            lineSp:setAnchorPoint(ccp(0.5, 0.5))
            lineSp:setPosition(background:getContentSize().width / 2, 0)
            background:addChild(lineSp)
        end
        
        local checkBox = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_flag.png", nilFunc)
        checkBox:setPosition(ccp(75, 45))
        checkBox:setVisible(false)
        self.checkBoxList[i] = checkBox
        background:addChild(checkBox)
        
        local uncheckBox = LuaCCSprite:createWithSpriteFrameName("alien_stone_check_bg.png", nilFunc)
        uncheckBox:setPosition(ccp(75, 45))
        self.uncheckBoxList[i] = uncheckBox
        background:addChild(uncheckBox)
        
        local qualityLb = GetTTFLabelWrap(getlocal(colorNameKey..""..i), 23, CCSizeMake(background:getContentSize().width / 2, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        qualityLb:setAnchorPoint(ccp(0, 0.5))
        qualityLb:setPosition(ccp(135, 45))
        qualityLb:setColor(fontColorTb[i])
        background:addChild(qualityLb)
        
        dialogBg:addChild(background)
        
        -- 默认选择第一个品质
        if i == 1 then
            onSelect(nil, nil, self.tagOffset + i)
        end
    end
    
    local function onSelectAll()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:selectAll()
    end
    local scale = 1
    local selectAllItem = GetButtonItem("eliteShip_goldBtn.png", "eliteShip_goldBtnDown.png", "eliteShip_goldBtnDown.png", onSelectAll, nil, getlocal("selectAll"), G_getLS(20,16) / scale)
    selectAllItem:setScale(scale)
    local selectAllBtn = CCMenu:createWithItem(selectAllItem);
    selectAllBtn:setTouchPriority(-(layerNum - 1) * 20 - 2);
    selectAllBtn:setPosition(ccp(120, 55))
    dialogBg:addChild(selectAllBtn)
    
    local function onConfirmSell()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:sell()
    end
    local okItem = GetButtonItem("dailyTask3_btn.png", "dailyTask3_btnDown.png", "dailyTask3_btnDown.png", onConfirmSell, nil, getlocal("confirm"), G_getLS(20,16) / scale)
    okItem:setScale(scale)
    local okBtn = CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(layerNum - 1) * 20 - 2)
    okBtn:setAnchorPoint(ccp(1, 0.5))
    okBtn:setPosition(ccp(self.dialogWidth - 120, 55))
    dialogBg:addChild(okBtn)
    
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
end

function decomposeSelectColorSD:onSelectQuality(quality)
    if(self.selectQualityList[quality] == true)then
        self.selectQualityList[quality] = false
        self.checkBoxList[quality]:setVisible(false)
        self.uncheckBoxList[quality]:setVisible(true)
    else
        self.selectQualityList[quality] = true
        self.checkBoxList[quality]:setVisible(true)
        self.uncheckBoxList[quality]:setVisible(false)
    end
end

function decomposeSelectColorSD:selectAll()
    local startIndex = 1
    local hasSelectAll = true
    for i = startIndex, self.maxQuality do
        if(self.selectQualityList[i] ~= true)then
            hasSelectAll = false
            self.selectQualityList[i] = true
            self.checkBoxList[i]:setVisible(true)
            self.uncheckBoxList[i]:setVisible(false)
        end
    end
    if(hasSelectAll)then
        for i = startIndex, self.maxQuality do
            if(self.selectQualityList[i] == true)then
                self.selectQualityList[i] = false
                self.checkBoxList[i]:setVisible(false)
                self.uncheckBoxList[i]:setVisible(true)
            end
        end
    end
end

function decomposeSelectColorSD:sell()
    local sellQualityTb = {}
    for i = 1, self.maxQuality do
        if self.selectQualityList[i] == true then
            sellQualityTb[i] = 1
        else
            sellQualityTb[i] = 0
        end
    end
    self.okCallBack(sellQualityTb)
    self:close()
end

function decomposeSelectColorSD:dispose()
    spriteController:removePlist("public/alienStone/alienStoneImage.plist")
    spriteController:removeTexture("public/alienStone/alienStoneImage.pvr.ccz")
end

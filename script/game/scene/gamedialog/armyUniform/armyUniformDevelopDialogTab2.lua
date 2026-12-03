-- 军装  继承
armyUniformDevelopDialogTab2 = {}

function armyUniformDevelopDialogTab2:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.classList = {0, 0, 0, 0, 0} -- 分类默认选择
    nc.oneRowNum = 3

    nc.listViewTb = {}
    
    return nc
end

function armyUniformDevelopDialogTab2:dispose()

    if self.listViewTb then
        for k,v in pairs(self.listViewTb) do
            if v then
                v:dispose()
            end
        end
        self.listViewTb = nil
    end
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
    spriteController:removeTexture("public/allianceDomain/aD_contentBg.jpg")
end

function armyUniformDevelopDialogTab2:init(layerNum, parent, targetId)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.targetId = targetId
    self.targetVo = armyUniformVoApi:getUniformVo(self.targetId)
    self.targetCfg = armyUniformVoApi:getUniformCfg(self.targetVo.key)
    self.classList[2] = self.targetCfg.position -- 部位筛选
    
    self:initUniformListTv()
    
    self:initAttInfoContent()
    
    return self.bgLayer
end

function armyUniformDevelopDialogTab2:getNameList(idx)
    local bRet = {}
    local numTb = {3, 11, 5, 9}
    for k = 1, numTb[idx] do
        table.insert(bRet, getlocal("armyUniform_class_" .. (idx == 2 and 5 or idx) .. "_"..k))
    end
    return bRet
end

function armyUniformDevelopDialogTab2:refreshTv()
    self.selectId = nil
    self.selectSpList = {}
    self.dataList = armyUniformVoApi:getUniformByClass(self.classList, self.targetVo.id)
    self.tvNum = #self.dataList
    if self.tvNum > 0 then
        if self.noCellLb then
            self.noCellLb:setVisible(false)
        end
        self.tvNum = math.ceil(self.tvNum / self.oneRowNum)
    else
        if self.noCellLb then
            self.noCellLb:setVisible(true)
        end
    end
    if self.bgLayer and self.tv then
        self.tv:reloadData()
    end
end

function armyUniformDevelopDialogTab2:initUniformListTv()
    
    if self.listViewTb then
        for k,v in pairs(self.listViewTb) do
            if v then
                v:dispose()
            end
        end
        self.listViewTb = {}
    end
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(G_VisibleSizeWidth, G_VisibleSizeHeight - 160 - 400 - 10))
    self.contentBg:setAnchorPoint(ccp(0, 0))
    self.contentBg:setPosition(0, 0)
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local lineSp = CCSprite:createWithSpriteFrameName("aD_line2.png")
    lineSp:setAnchorPoint(ccp(0.5, 1))
    lineSp:setPosition(self.contentBg:getContentSize().width / 2, self.contentBg:getContentSize().height)
    self.contentBg:addChild(lineSp)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local topBg = CCSprite:create("public/allianceDomain/aD_contentBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    topBg:setAnchorPoint(ccp(0.5, 0))
    topBg:setPosition(G_VisibleSizeWidth / 2, 0)
    self.contentBg:addChild(topBg)
    
    local unlockList = {1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1}
    local btnNum = 4
    local classWidth = (G_VisibleSizeWidth - 20) / btnNum
    local classPosXTb = G_getIconSequencePosx(1, classWidth, 12, btnNum)
    local posY = lineSp:getPositionY() - lineSp:getContentSize().height - 45
    for k = 1, btnNum do
        local function selectHandler(selectIdx)
            self.classList[k == 2 and 5 or k] = selectIdx - 1
            self:refreshTv()

            -- 刷新上边展示的那个军装
            self:refreshTopAum(1, true)
        end
        local listParams = {showProNum = 2, pos = {classPosXTb[k], posY}, parent = self.contentBg, fontSize = G_getLS(22, 14)}
        listParams.picName = {"comboBox_blackBg.png", "comboBox_flag.png", "comboBox_flag.png"}
        local listView = G_createComboBoxBtn(nil, self:getNameList(k), selectHandler, self.layerNum, 1, unlockList, classWidth - 4, nil, 1, 1, listParams)
        table.insert(self.listViewTb, listView)
    end
    
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = 156
    self.iconWidth = (self.cellWidth - 30) / self.oneRowNum
    self.posXTb = G_getIconSequencePosx(1, self.iconWidth, 15, self.oneRowNum)
    
    self:refreshTv()
    
    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, posY - 10 - 90), nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.tv:setPosition(0, 90)
    self.tv:setMaxDisToBottomOrTop(50)
    self.contentBg:addChild(self.tv)

    self.noCellLb = GetTTFLabelWrap(getlocal("armyUniform_inheritPrompt6"),G_t4,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.noCellLb:setAnchorPoint(ccp(0.5,0.5))
    self.noCellLb:setPosition(self.contentBg:getContentSize().width/2,90+(posY - 10 - 90)/2)
    if self.tvNum > 0 then
        self.noCellLb:setVisible(false)
    else
        self.noCellLb:setVisible(true)
    end
    self.contentBg:addChild(self.noCellLb,1)
    
    local topForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    topForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    topForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    topForbidSp:setAnchorPoint(ccp(0.5, 0))
    topForbidSp:setPosition(self.contentBg:getContentSize().width / 2, posY - 10)
    topForbidSp:setVisible(false)
    self.contentBg:addChild(topForbidSp)
    
    local bottomForbidSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png", CCRect(20, 20, 10, 10), function()end)
    bottomForbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    bottomForbidSp:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    bottomForbidSp:setAnchorPoint(ccp(0.5, 1))
    bottomForbidSp:setPosition(self.contentBg:getContentSize().width / 2, 90)
    bottomForbidSp:setVisible(false)
    self.contentBg:addChild(bottomForbidSp)
    
    -- 替换
    local function operateHandler()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:inheritHandler()
    end
    -- 一键锁定最高
    self.operateItem = GetButtonItem("ac_common_btn1.png", "ac_common_btn2.png", "ac_common_btn2.png", operateHandler, nil, getlocal("armyUniform_inheritBtn"), G_getLS(20, 16))
    self.operateItem:setPosition(self.contentBg:getContentSize().width / 2, 45)
    self.operateItem:setEnabled(false)
    
    local operateMenu = CCMenu:createWithItem(self.operateItem)
    operateMenu:setPosition(0, 0)
    operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.contentBg:addChild(operateMenu)
    
end

function armyUniformDevelopDialogTab2:refreshPropInfo(propItem)
    
    if self.propInfoBg then
        self.propInfoBg:removeFromParentAndCleanup(true)
        self.propInfoBg = nil
    end

    if propItem == nil then
        do return end
    end
    
    self.propInfoBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.propInfoBg:setContentSize(CCSize(150, 90))
    self.propInfoBg:setAnchorPoint(ccp(0, 0.5))
    self.propInfoBg:setPosition(self.operateItem:getPositionX() + self.operateItem:getContentSize().width / 2, 45)
    self.propInfoBg:setOpacity(0)
    self.contentBg:addChild(self.propInfoBg)
    
    local costPropIcon = G_getItemIcon(propItem, 50, true, self.layerNum + 1, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    costPropIcon:setAnchorPoint(ccp(1, 0.5))
    costPropIcon:setPosition(self.propInfoBg:getContentSize().width / 2, self.propInfoBg:getContentSize().height / 2)
    costPropIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.propInfoBg:addChild(costPropIcon)
    
    local costNumLb = GetTTFLabel(FormatNumber(armyUniformVoApi:getPropList(propItem.key)).."/"..FormatNumber(propItem.num), 22)
    costNumLb:setAnchorPoint(ccp(0, 0.5))
    costNumLb:setPosition(costPropIcon:getPositionX() + 10, costPropIcon:getPositionY())
    if armyUniformVoApi:getPropList(propItem.key) < propItem.num then
        costNumLb:setColor(G_ColorRedFlower)
        self.operateItem:setEnabled(false)
    else
        costNumLb:setColor(G_ColorEquipGreen)
        self.operateItem:setEnabled(true)
    end
    self.propInfoBg:addChild(costNumLb)
end

function armyUniformDevelopDialogTab2:refreshTopAum(tmpIdx, needRefresh)
    local tmpVo = self.dataList[tmpIdx]
    if (tmpVo and tmpVo.id ~= self.selectId) or (needRefresh == true) then
        if self.selectSpList[self.selectId] then
            self.selectSpList[self.selectId]:setVisible(false)
        end
        self.selectId = tmpVo.id
        if self.selectSpList[self.selectId] then
            self.selectSpList[self.selectId]:setVisible(true)
        end
        if self.selectIdxTb == nil then
            self.selectIdxTb = {0, 0}
        end
        self.selectIdxTb[2] = 0
        self:refreshSelectUniformInfo()
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyUniformDevelopDialogTab2:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return self.tvNum
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function clickUniformHandler(p1, p2, tag) -- todo
            if self.bgLayer and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                PlayEffect(audioCfg.mouseClick)
                local tmpIdx = tag - 100
                self:refreshTopAum(tmpIdx)
            end
        end
        
        for k = 1, self.oneRowNum do
            local cellIdx = idx * self.oneRowNum + k
            local cellData = self.dataList[cellIdx]
            if cellData then
                local iconSp, iconBgSp = armyUniformVoApi:getIconSp(cellData, {touch = clickUniformHandler, bg = 1, layerNum = self.layerNum + 1, showType = 1})
                iconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
                iconSp:setAnchorPoint(ccp(0.5, 1))
                iconSp:setPosition(self.posXTb[k] + self.iconWidth / 2, self.cellHeight - 3)
                iconSp:setTag(100 + cellIdx)
                cell:addChild(iconSp, 1)
                
                local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("aum_inherit_select2.png", CCRect(20, 20, 2, 2), function()end)
                selectSp:setContentSize(CCSize(iconBgSp:getContentSize().width + 15, iconBgSp:getContentSize().height + 15))
                selectSp:setAnchorPoint(ccp(0.5, 0.5))
                selectSp:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height / 2)
                selectSp:setVisible(false)
                cell:addChild(selectSp, 2)
                self.selectSpList[cellData.id] = selectSp
                
                if self.selectId == nil then
                    self.selectId = cellData.id
                    selectSp:setVisible(true)
                end
                
                local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(cellData), G_getLS(20, 16), CCSizeMake(self.iconWidth, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                nameLb:setAnchorPoint(ccp(0.5, 1))
                nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - G_getLS(10, 5))
                cell:addChild(nameLb, 1)
            end
        end
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

function armyUniformDevelopDialogTab2:initAttInfoContent(flag)
    
    if self.attContentBg then
        self.attContentBg:removeFromParentAndCleanup(true)
        self.attContentBg = nil
        
        self.targetBg = nil
        self.payBg = nil
    end
    
    self.attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.attContentBg:setContentSize(CCSize(G_VisibleSizeWidth - 20, 400))
    self.attContentBg:setAnchorPoint(ccp(0, 1))
    self.attContentBg:setPosition(10, G_VisibleSizeHeight - 160)
    self.attContentBg:setOpacity(0)
    self.bgLayer:addChild(self.attContentBg)
    
    -- 选中第几个 idx=1为左侧
    self.selectIdxTb = {0, 0}
    -- 所有cell idx=1为左侧
    self.cellList = {{}, {}}
    
    self.targetBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.targetBg:setContentSize(CCSize(self.attContentBg:getContentSize().width / 2, self.attContentBg:getContentSize().height))
    self.targetBg:setAnchorPoint(ccp(0, 0))
    self.targetBg:setPosition(0, 0)
    self.targetBg:setOpacity(0)
    self.attContentBg:addChild(self.targetBg)
    
    self:initUniformInfo(self.targetBg, 1, self.targetVo)
    
    self:refreshSelectUniformInfo()
    
end

function armyUniformDevelopDialogTab2:refreshSelectUniformInfo()
    
    if self.payBg then
        self.payBg:removeFromParentAndCleanup(true)
        self.payBg = nil
    end
    
    self.payBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    self.payBg:setContentSize(CCSize(self.attContentBg:getContentSize().width / 2, self.attContentBg:getContentSize().height))
    self.payBg:setAnchorPoint(ccp(0, 0))
    self.payBg:setPosition(self.attContentBg:getContentSize().width / 2, self.targetBg:getPositionY())
    self.payBg:setOpacity(0)
    self.attContentBg:addChild(self.payBg)
    
    self.selectVo = armyUniformVoApi:getUniformVo(self.selectId)
    
    self:initUniformInfo(self.payBg, 2, self.selectVo)
end

function armyUniformDevelopDialogTab2:initUniformInfo(parent, targetIdx, uniformVo)
    
    local bgWidth = parent:getContentSize().width
    local bgHeight = parent:getContentSize().height

    if uniformVo == nil then
        
        local iconSp = GraySprite:createWithSpriteFrameName("aum_iconBg_2.png")
        iconSp:setAnchorPoint(ccp(0.5, 1))
        iconSp:setPosition(bgWidth / 2, bgHeight - 10)
        parent:addChild(iconSp)
        
        local nameLb = GetTTFLabelWrap(getlocal("armyUniform_inheritPrompt5"), G_getLS(22,18), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop,"Helvetica-Bold")
        nameLb:setAnchorPoint(ccp(0.5, 1))
        nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - 150)
        nameLb:setColor(G_subTitleColor)
        parent:addChild(nameLb)
        
        do return end
    end
    
    local yDiff = 5
    
    local iconSp = armyUniformVoApi:getIconSp(uniformVo, {bg = 1})
    iconSp:setAnchorPoint(ccp(0.5, 1))
    iconSp:setPosition(bgWidth / 2, bgHeight - 10)
    parent:addChild(iconSp)
    
    local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(uniformVo), G_getLS(18, 16), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - yDiff)
    parent:addChild(nameLb)
    
    local powerLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(uniformVo)}), G_getLS(18, 16), CCSizeMake(nameLb:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    powerLb:setAnchorPoint(ccp(0.5, 1))
    powerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - yDiff)
    parent:addChild(powerLb)
    
    local uniformCfg = armyUniformVoApi:getUniformCfg(uniformVo.key)
    
    local attBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("aum_inherit_attBg.png", CCRect(0, 50, 300, 5), function()end)
    attBgSp:setContentSize(CCSize(attBgSp:getContentSize().width, powerLb:getPositionY() - powerLb:getContentSize().height - yDiff))
    attBgSp:setAnchorPoint(ccp(0.5, 0))
    attBgSp:setPosition(parent:getContentSize().width / 2, 0)
    parent:addChild(attBgSp)
    
    -- 选择属性小标题
    local attTitleLb = GetTTFLabelWrap(getlocal("armyUniform_attSelect"..targetIdx), G_getLS(20, 15), CCSizeMake(attBgSp:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    attTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    attTitleLb:setPosition(attBgSp:getContentSize().width / 2, attBgSp:getContentSize().height - 16)
    attTitleLb:setColor(G_subTitleColor)
    attBgSp:addChild(attTitleLb)
    
    local cellWidth = bgWidth - 20
    local cellHeight = 35
    
    local function clickCellHandler(p1, p2, tag)
        local tmpAttIdx = tag - 100

        if targetIdx == 1 and tmpAttIdx == 5 then
            local activeFlag, bData = armyUniformTechVoApi:checkBuffActive("b1")
            if activeFlag == false then
                G_showTipsDialog(getlocal("auProduct_tipsAttLock"))
                do return end
            end
        end

        if self.selectIdxTb[targetIdx] ~= tmpAttIdx then
            if self.cellList[targetIdx][self.selectIdxTb[targetIdx]] then
                self.cellList[targetIdx][self.selectIdxTb[targetIdx]]:setVisible(false)
            end
            self.selectIdxTb[targetIdx] = tmpAttIdx
            if self.cellList[targetIdx][self.selectIdxTb[targetIdx]] then
                self.cellList[targetIdx][self.selectIdxTb[targetIdx]]:setVisible(true)
            end
            if targetIdx == 2 and uniformVo.randAtt[tmpAttIdx] then
                local attCfg = armyUniformVoApi:getRandAttCfg(uniformVo.randAtt[tmpAttIdx][1])
                local propItem = FormatItem(armyUniformVoApi:getConfig("replaceNeedList")[attCfg.quality].needProp) 
                self:refreshPropInfo(propItem[1])
            end
        end
    end
    
    local posY = attBgSp:getContentSize().height - 37
    
    local attNum = armyUniformVoApi:getRandAttNumWithBuff(uniformVo.key)
    for attIdx = 1, attNum do
        
        local cellBg = LuaCCScale9Sprite:createWithSpriteFrameName("aum_inherit_cellBg.png", CCRect(17, 17, 2, 2), clickCellHandler)
        cellBg:setContentSize(CCSize(cellWidth, cellHeight))
        cellBg:setAnchorPoint(ccp(0.5, 1))
        cellBg:setPosition(bgWidth / 2, posY)
        cellBg:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        cellBg:setTag(100 + attIdx)
        parent:addChild(cellBg, 2)
        
        posY = posY - cellBg:getContentSize().height - 5
        
        local randAttVo = uniformVo.randAtt[attIdx]
        if randAttVo then
            local randAttNameStr, randAttValueStr = armyUniformVoApi:getRandAttUp(randAttVo[1], randAttVo[2], true, uniformVo)
            local randAttNameLb = GetTTFLabelWrap(randAttNameStr, G_getLS(17, 14), CCSizeMake(150, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            randAttNameLb:setAnchorPoint(ccp(0, 0.5))
            randAttNameLb:setPosition(10, cellHeight / 2)
            randAttNameLb:setColor(armyUniformVoApi:getRandAttColor(randAttVo[1]))
            cellBg:addChild(randAttNameLb, 2)
            
            local randAttValueLb = GetTTFLabelWrap(randAttValueStr, G_getLS(17, 15), CCSizeMake(80, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
            randAttValueLb:setAnchorPoint(ccp(0, 0.5))
            randAttValueLb:setPosition(randAttNameLb:getPositionX() + randAttNameLb:getContentSize().width, randAttNameLb:getPositionY())
            randAttValueLb:setColor(armyUniformVoApi:getRandAttColor(randAttVo[1]))
            cellBg:addChild(randAttValueLb, 2)
            
            local markSp = armyUniformVoApi:getRandAttMarkSp(self.targetCfg.position, randAttVo[1], randAttVo[2])
            if markSp then
                markSp:setAnchorPoint(ccp(0, 0.5))
                markSp:setPosition(randAttValueLb:getPositionX() + randAttValueLb:getContentSize().width, randAttNameLb:getPositionY())
                cellBg:addChild(markSp, 2)
            end
            
            local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("aum_inherit_select.png", CCRect(17, 17, 2, 2), function()end)
            selectSp:setContentSize(CCSize(cellWidth, cellHeight))
            selectSp:setAnchorPoint(ccp(0.5, 0.5))
            selectSp:setPosition(getCenterPoint(cellBg))
            selectSp:setVisible(false)
            cellBg:addChild(selectSp, 1)
            self.cellList[targetIdx][attIdx] = selectSp
        else
            local nullAttNameLb = GetTTFLabelWrap(getlocal("armyUniform_attNull"), G_getLS(17, 15), CCSizeMake(200, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            nullAttNameLb:setAnchorPoint(ccp(0.5, 0.5))
            nullAttNameLb:setPosition(cellWidth / 2, cellHeight / 2)
            cellBg:addChild(nullAttNameLb, 2)
            
            if targetIdx == 2 then
                cellBg:setTouchPriority(1)
            else -- 左边的空属性是可选的
                local selectSp = LuaCCScale9Sprite:createWithSpriteFrameName("aum_inherit_select.png", CCRect(17, 17, 2, 2), function()end)
                selectSp:setContentSize(CCSize(cellWidth, cellHeight))
                selectSp:setAnchorPoint(ccp(0.5, 0.5))
                selectSp:setPosition(getCenterPoint(cellBg))
                selectSp:setVisible(false)
                cellBg:addChild(selectSp, 1)
                self.cellList[targetIdx][attIdx] = selectSp
            end
        end
    end
end

function armyUniformDevelopDialogTab2:inheritHandler()
    -- 目标属性
    local targetRandAtt
    -- 牺牲属性
    local selectRandAtt
    -- 是否都左右都选中属性
    for k, v in pairs(self.selectIdxTb) do
        if v <= 0 then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_inheritPrompt"..k), 28)
            do return end
        else
            if k == 1 then
                targetRandAtt = self.targetVo.randAtt[v]
            else
                selectRandAtt = self.selectVo.randAtt[v]
            end
        end
    end
    -- 属性配置
    -- local targetAttCfg = armyUniformVoApi:getRandAttCfg(targetRandAtt[1])
    local selectAttCfg = armyUniformVoApi:getRandAttCfg(selectRandAtt[1])
    -- 牺牲属性的品质不能高于目标军装的品质，比如紫色属性不能替换到蓝色装备
    if self.targetCfg.quality < selectAttCfg.quality then
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_inheritPrompt3"), 28)
        do return end
    end
    -- 如果目标军装有相同属性并且未选中，则无法替换，一件军装内不能同时有用两条一样的属性
    for k, v in pairs(self.targetVo.randAtt) do
        if k ~= self.selectIdxTb[1] then
            local tmpAttCfg = armyUniformVoApi:getRandAttCfg(v[1])
            if tmpAttCfg.shipType == selectAttCfg.shipType and tmpAttCfg.attrType == selectAttCfg.attrType then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_inheritPrompt4"), 28)
                do return end
            end
        end
    end
    
    local targetData = {self.targetVo.id, self.selectIdxTb[1]}
    local selectData = {self.selectVo.id, self.selectIdxTb[2]}
    
    local function requestCallBack(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
            self.targetVo = armyUniformVoApi:getUniformVo(self.targetId)
            self.targetCfg = armyUniformVoApi:getUniformCfg(self.targetVo.key)
            self:initAttInfoContent()
            self:refreshPropInfo()
            self.parent:setOperateFlag()
        end
    end
    socketHelper:armyUniformInherit(requestCallBack, targetData, selectData)
end

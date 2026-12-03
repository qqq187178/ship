
-- 军装 属性总览
armyUniformAttributeSD = smallDialog:new()
function armyUniformAttributeSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 550
    nc.dialogHeight = 650
    nc.attInfo = {}
    
    return nc
end

function armyUniformAttributeSD:dispose()
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    self = nil
    
end

function armyUniformAttributeSD:init(layerNum, parent)
    
    self.layerNum = layerNum
    self.parent = parent
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png", CCRect(134, 100, 2, 1), function()end)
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
    local closeBtnItem = GetButtonItem("aD_close.png", "aD_closeDown.png", "aD_closeDown.png", close, nil, nil, nil)
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.closeBtn:setPosition(ccp(self.dialogWidth - closeBtnItem:getContentSize().width, self.dialogHeight - closeBtnItem:getContentSize().height))
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("armyUniform_attDisplay"), G_t4)
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    dialogBg:addChild(titleLb)
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - 5 - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.bgLayer:addChild(self.contentBg)
    
    self:initAttInfo()
    -- G_dayin(self.attInfo)
    
    self:initTableView()
    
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

function armyUniformAttributeSD:initAttInfo()
    if self.attInfo == nil then
        self.attInfo = {}
    end
    local equipList = armyUniformVoApi:getPlanList()[armyUniformVoApi:getPlanId()]
    if equipList then
        local randAttTb = nil
        for k, v in pairs(equipList) do
            local vo = G_clone(armyUniformVoApi:getUniformVo(v))
            if vo then
                if self.attInfo.att1 == nil then
                    self.attInfo.att1 = {}
                end
                local attName, attValue = armyUniformVoApi:getFixAttUp(vo, true)
                table.insert(self.attInfo.att1, {attName, attValue})
                if vo.randAtt and type(vo.randAtt) == "table" then
                    if randAttTb == nil then
                        randAttTb = {}
                    end
                    for kk, vv in pairs(vo.randAtt) do
                        local cfg = armyUniformVoApi:getRandAttCfg(vv[1])
                        local key = cfg.attrType.."-"..cfg.shipType
                        if randAttTb[key] == nil then
                            randAttTb[key] = {}
                        end
                        if randAttTb[key][vv[1]] == nil then
                            randAttTb[key][vv[1]] = 0
                        end
                        local p1, p2, p3 = armyUniformVoApi:getRandAttUp(vv[1], vv[2], nil, vo)
                        randAttTb[key][vv[1]] = randAttTb[key][vv[1]] + p3
                    end
                end
            end
        end
        if randAttTb then
            if self.attInfo.att2 == nil then
                self.attInfo.att2 = {}
            end
            for k, v in pairs(randAttTb) do
                local shipType, attrType, totalValue, cfg = nil, nil, 0, nil
                for kk, vv in pairs(v) do
                    cfg = armyUniformVoApi:getRandAttCfg(kk)
                    shipType = cfg.shipType
                    attrType = cfg.attrType
                    totalValue = totalValue + vv
                end
                if shipType and attrType and totalValue and cfg then
                    local randAttNameStr, randAttValueStr = armyUniformVoApi:formatAttUp(shipType, attrType, totalValue, cfg)
                    table.insert(self.attInfo.att2, {randAttNameStr, randAttValueStr})
                end
            end
        end
        local suitInfo = armyUniformVoApi:getSuitEffectInfo()
        for suitId, data in pairs(suitInfo) do
            for idx, color in pairs(data) do
                local cfg = armyUniformVoApi:getSuitCfg(suitId)[idx][color]
                if cfg then
                    if self.attInfo.att3 == nil then
                        self.attInfo.att3 = {}
                    end
                    if idx == 4 and armyUniformTechVoApi:checkOpen(false) == true then -- 7件套效果
                        color = cfg.needQuality
                    end
                    local suitAttNameStr, suitAttValueStr = armyUniformVoApi:getSuitAtt(suitId, idx, color, true)
                    table.insert(self.attInfo.att3, {suitAttNameStr, suitAttValueStr})
                end
            end
        end
    end
end

-- 获取信息高度
function armyUniformAttributeSD:getInfoHeight()
    local height1 = 0 -- 固定属性高度
    local oneRowHeight = 40
    if self.attInfo.att1 then
        for k, v in pairs(self.attInfo.att1) do
            if height1 == 0 then
                height1 = 80
            end
            height1 = height1 + oneRowHeight
        end
    else
        height1 = 80 + oneRowHeight
    end
    local height2 = 0 -- 随机属性高度
    if self.attInfo.att2 then
        for k, v in pairs(self.attInfo.att2) do
            if height2 == 0 then
                height2 = 60
            end
            height2 = height2 + oneRowHeight
        end
    else
        height2 = 60 + oneRowHeight
    end
    local height3 = 0 -- 套装属性高度
    if self.attInfo.att3 then
        for k, v in pairs(self.attInfo.att3) do
            if height3 == 0 then
                height3 = 60
            end
            if k == 3 or k == 4 then
                height3 = height3 + G_getLS(100,200) -- 技能描述文字比较多
            else
                height3 = height3 + oneRowHeight
            end
        end
    else
        height3 = 60 + oneRowHeight
    end
    return height1 + height2 + height3
end

--设置对话框里的tableView
function armyUniformAttributeSD:initTableView()
    self.cellWidth = self.contentBg:getContentSize().width
    self.cellHeight = self:getInfoHeight()
    if self.cellHeight > 0 then
        local function callBack(...)
            return self:eventHandler(...)
        end
        local hd = LuaEventHandler:createHandler(callBack)
        self.tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.cellWidth, self.contentBg:getContentSize().height - 10), nil)
        self.tv:setTableViewTouchPriority((-(self.layerNum - 1) * 20 - 4))
        self.tv:setPosition(0, 5)
        self.contentBg:addChild(self.tv)
        self.tv:setMaxDisToBottomOrTop(50)
    else
        local noNumLb = GetTTFLabelWrap(getlocal("serverWarLocal_noData"), G_t4, CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        noNumLb:setAnchorPoint(ccp(0.5, 0.5))
        noNumLb:setPosition(self.cellWidth / 2, self.contentBg:getContentSize().height / 2)
        self.contentBg:addChild(noNumLb)
    end
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function armyUniformAttributeSD:eventHandler(handler, fn, idx, cel)
    if fn == "numberOfCellsInTableView" then
        return 1
    elseif fn == "tableCellSizeForIndex" then
        return CCSizeMake(self.cellWidth, self.cellHeight)
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        
        local function showAttInfo(strTb, titleStr, posY)
            
            local titleBg = CCSprite:createWithSpriteFrameName("tacLottery_bar.png")
            titleBg:setAnchorPoint(ccp(0.5, 1))
            titleBg:setPosition(self.cellWidth / 2, posY)
            cell:addChild(titleBg)
            
            local attTitleLb = GetTTFLabelWrap(titleStr, G_getLS(20, 16), CCSizeMake(titleBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
            attTitleLb:setAnchorPoint(ccp(0.5, 0.5))
            attTitleLb:setPosition(getCenterPoint(titleBg))
            titleBg:addChild(attTitleLb)
            
            posY = titleBg:getPositionY() - titleBg:getContentSize().height - 5
            
            if strTb then
                for k, v in pairs(strTb) do
                    
                    local attNameLb
                    if v[2] then
                        
                        attNameLb = GetTTFLabelWrap(v[1], G_getLS(20, 16), CCSizeMake(250, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
                        attNameLb:setAnchorPoint(ccp(1, 1))
                        attNameLb:setPosition(titleBg:getPositionX() - 5, posY)
                        cell:addChild(attNameLb)
                                                
                        local attValueLb = GetTTFLabelWrap(v[2], G_getLS(20, 16), CCSizeMake(250, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                        attValueLb:setAnchorPoint(ccp(0, 0.5))
                        attValueLb:setPosition(attNameLb:getPositionX() + 20, attNameLb:getPositionY() - attNameLb:getContentSize().height / 2)
                        cell:addChild(attValueLb)
                    else
                        attNameLb = GetTTFLabelWrap(v[1], G_getLS(20, 16), CCSizeMake(500, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                        attNameLb:setAnchorPoint(ccp(0.5, 1))
                        attNameLb:setPosition(self.cellWidth / 2, posY)
                        cell:addChild(attNameLb)
                    end
                    posY = posY - (G_getH(attNameLb)+15)
                end
            else
                local noAttLb = GetTTFLabelWrap(getlocal("tactical_pos_addAtt_no"), G_getLS(20, 16), CCSizeMake(250, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                noAttLb:setAnchorPoint(ccp(0.5, 1))
                noAttLb:setPosition(self.cellWidth / 2, posY)
                noAttLb:setColor(G_subTitleColor)
                cell:addChild(noAttLb)
                
                posY = posY - 40
            end
            
            posY = posY - 5
            
            return posY
        end
        
        local posY = showAttInfo(self.attInfo.att1, getlocal("armyUniform_fixAtt"), self.cellHeight - 15)
        posY = showAttInfo(self.attInfo.att2, getlocal("armyUniform_randAtt"), posY)
        showAttInfo(self.attInfo.att3, getlocal("armyUniform_suitAtt"), posY)
        
        return cell
    elseif fn == "ccTouchBegan" then
        return true
    elseif fn == "ccTouchMoved" then
    elseif fn == "ccTouchEnded" then
    end
end

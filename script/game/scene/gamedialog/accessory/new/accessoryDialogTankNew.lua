accessoryDialogTank = {}

function accessoryDialogTank:new(parent)
    local nc = {
        
        partIcons = {}, -- 舰船零件图片
        
    }
    setmetatable(nc, self)
    self.__index = self
    self.posTb = nil
    self.equips = {}
    self.tankID = 1
    self.bgLayer = nil
    self.parent = parent
    self.tankIcon = nil
    
    self.isShow = false
    self.needRefresh = false
    
    self.purifyCellHeight = 0
    self.techExpandTb = {0, 0, 0, 0}
    self.techCellHeightLow = nil
    self.techCellHeightHigh = nil

    G_ap("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    
    return nc
end

function accessoryDialogTank:init(layerNum, tankID)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.tankID = tankID
    
    self.equips = accessoryVoApi:getTankAccessories(self.tankID)
    
    self:initInfo() -- 平均耗费20-30毫秒
    
    self:initTank()
    
    self:addTankPart()
    
    self:initPos()
    
    self:initAccessory() -- 平均耗费60-80毫秒
    
    return self.bgLayer
end

function accessoryDialogTank:initInfo()
    
    local strSize2 = G_getLS(20,16)
    
    local infoBgHei = G_VisibleSizeHeight - 900
    local infoBgPosY = 105
    local onekeyPosY = G_VisibleSizeHeight / 2 - 150
    if G_isIphone5() == false and G_isIphoneX() == false then
        infoBgHei = G_VisibleSizeHeight - 780
        infoBgPosY = 100
        onekeyPosY = G_VisibleSizeHeight / 2 - 140
    end
    
    local infoSize = CCSizeMake(G_VisibleSizeWidth, infoBgHei)
    
    self.infoLayer = LuaCCScale9Sprite:createWithSpriteFrameName("panelLineBg.png", CCRect(30, 30, 50, 50), function()end)
    self.infoLayer:setContentSize(infoSize)
    self.infoLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.infoLayer:setAnchorPoint(ccp(0, 0))
    self.infoLayer:setPosition(ccp(0, infoBgPosY))
    self.infoLayer:setOpacity(0)
    self.bgLayer:addChild(self.infoLayer, 10)
    
    local infoBg = LuaCCScale9Sprite:createWithSpriteFrameName("ladder_rank_cell.png", CCRect(63, 63, 1, 1), function()end)
    infoBg:setTag(101)
    infoBg:setContentSize(CCSizeMake(infoSize.width, infoSize.height))
    infoBg:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    infoBg:setAnchorPoint(ccp(0, 1))
    infoBg:setPosition(ccp(0, infoSize.height))
    self.infoLayer:addChild(infoBg)
    
    local upSp = CCSprite:createWithSpriteFrameName("acc_up_btn.png")
    upSp:setPosition(ccp(self.infoLayer:getContentSize().width - upSp:getContentSize().width / 2 - 25, self.infoLayer:getContentSize().height - 28))
    upSp:setTag(102)
    self.infoLayer:addChild(upSp)
    
    local function switchOpenHandler()
        self:switchShowDetail()
    end
    local sp1 = LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png", CCRect(22, 22, 4, 4), function()end)
    local sp2 = LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png", CCRect(22, 22, 4, 4), function()end)
    local sp3 = LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png", CCRect(22, 22, 4, 4), function()end)
    sp1:setContentSize(CCSizeMake(infoSize.width, 52))
    sp1:setOpacity(0)
    sp2:setContentSize(CCSizeMake(infoSize.width, 52))
    sp2:setOpacity(0)
    sp3:setContentSize(CCSizeMake(infoSize.width, 52))
    sp3:setOpacity(0)
    local switchOpenItem = CCMenuItemSprite:create(sp1, sp2, sp3)
    switchOpenItem:registerScriptTapHandler(switchOpenHandler)
    switchOpenItem:setAnchorPoint(ccp(0.5, 0.5))
    switchOpenItem:setPosition(ccp(self.infoLayer:getContentSize().width / 2, self.infoLayer:getContentSize().height - switchOpenItem:getContentSize().height / 2))
    
    local switchOpenMenu = CCMenu:createWithItem(switchOpenItem)
    switchOpenMenu:setPosition(ccp(0, 0))
    switchOpenMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    self.infoLayer:addChild(switchOpenMenu, 1)
    
    local unitHeight = self.infoLayer:getContentSize().height / 7
    
    local titleLb = GetTTFLabel(getlocal("attribute_add"), G_t5)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.infoLayer:getContentSize().width / 2, self.infoLayer:getContentSize().height - 27))
    titleLb:setColor(ccc3(101, 227, 254))
    self.infoLayer:addChild(titleLb)
    
    local gsNum = 0
    local attAdd = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
    local attAddReactor = nil
    if reactorVoApi:isOpen() == true then -- 配件反应堆共享等级
        attAddReactor = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
    end
    if(self.equips ~= nil)then
        for k, v in pairs(self.equips) do
            if(v ~= nil)then
                gsNum = gsNum + v:getGS() + v:getGsAdd()
                local att = v:getAttWithSuccinct()
                for kk, vv in pairs(att) do
                    attAdd[kk] = attAdd[kk] + vv
                end
                if attAddReactor then
                    local attTmp = v:getAttWithSuccinct(true)
                    for kk, vv in pairs(attTmp) do
                        attAddReactor[kk] = attAddReactor[kk] + vv
                    end
                end
            end
        end
    end
    
    local fontWidth = 250
    if G_isIphone5() == true or G_isIphoneX() == true then
        fontWidth = 235
    end
    local unitHeight = (infoBgHei - 52 - 20) / 2
    local endIndex = 4
    for i = 1, endIndex do
        local icon
        if(i == 1)then
            icon = CCSprite:createWithSpriteFrameName(buffEffectCfg[100].icon)
        elseif(i == 2)then
            icon = CCSprite:createWithSpriteFrameName(buffEffectCfg[108].icon)
        elseif(i == 3)then
            icon = CCSprite:createWithSpriteFrameName(buffEffectCfg[201].icon)
        elseif(i == 4)then
            icon = CCSprite:createWithSpriteFrameName(buffEffectCfg[202].icon)
        end
        local posX, posY
        if(i % 2 == 0)then
            posX = infoSize.width / 2 + 15
            posY = infoSize.height - 52 - 5 - unitHeight * i / 2 + unitHeight / 2
        else
            posX = 25
            posY = infoSize.height - 52 - 5 - unitHeight * (i + 1) / 2 + unitHeight / 2
        end
        if G_isIphone5() == true or G_isIphoneX() == true then
            icon:setScale(60 / icon:getContentSize().width)
        else
            icon:setScale(45 / icon:getContentSize().width)
        end
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(posX, posY)
        self.infoLayer:addChild(icon)
        local lb = GetTTFLabelWrap(getlocal("accessory_attAdd_"..i, {""}), strSize2, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        -- if(accessoryCfg.attEffect[i] == 1)then
        --     lb = GetTTFLabelWrap(getlocal("accessory_attAdd_"..i, {attAdd[i] .. "%%"}), strSize2, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        -- else
        --     lb = GetTTFLabelWrap(getlocal("accessory_attAdd_"..i, {attAdd[i]}), strSize2, CCSizeMake(fontWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        -- end
        lb:setAnchorPoint(ccp(0, 1))
        lb:setColor(G_subTitleColor)
        if G_isIphone5() == true or G_isIphoneX() == true then
            lb:setPosition(posX + 70, posY + icon:getContentSize().height*icon:getScale()/2)
        else
            lb:setPosition(posX + 50, posY + icon:getContentSize().height*icon:getScale()/2)
        end
        self.infoLayer:addChild(lb)

        local attValue = attAdd[i]
        if accessoryCfg.attEffect[i] == 1 then 
            attValue = attValue .. "%"
        end
        local attValueLb = GetTTFLabel(attValue, strSize2)
        attValueLb:setAnchorPoint(ccp(0, 0))
        attValueLb:setPosition(lb:getPositionX(), posY - icon:getContentSize().height*icon:getScale()/2)
        attValueLb:setTag(200 + i)
        self.infoLayer:addChild(attValueLb)

        if attAddReactor and attAddReactor[i] then
            local attValue1 = attAddReactor[i]
            if accessoryCfg.attEffect[i] == 1 then 
                attValue1 = attValue1 .. "%%"
            end
            local attValueLb1 = GetTTFLabel(getlocal("ac_zjdz_lab5", {attValue1}), strSize2)
            attValueLb1:setAnchorPoint(ccp(0, 0.5))
            attValueLb1:setPosition(attValueLb:getPositionX() + attValueLb:getContentSize().width + 10, attValueLb:getPositionY() + attValueLb:getContentSize().height/2)
            attValueLb1:setColor(G_PropertyColor24)
            attValueLb1:setTag(300 + i)
            self.infoLayer:addChild(attValueLb1)
        end
    end
    
    local cellNum = 0
    if(base.accessoryTech == 1)then
        cellNum = 5
    elseif(accessoryVoApi:succinctIsOpen())then
        cellNum = 2
    end
    local cellSize = {}
    for cellIdx = 1, cellNum do
        if(cellIdx == 1)then
            cellSize[cellIdx] = CCSizeMake(G_VisibleSizeWidth - 60, 40)
        elseif(cellIdx == 2)then
            self:getPurifyContentHeight()
        elseif(cellIdx == 3)then
            cellSize[cellIdx] = CCSizeMake(G_VisibleSizeWidth - 60, 50)
        elseif(cellIdx == 4)then
            self:getTechContentHeight()
        elseif(cellIdx == 5)then
            local tankStr
            local tankID = self.tankID
            if(tankID == 1)then
                tankStr = getlocal("tanke")
            elseif(tankID == 2)then
                tankStr = getlocal("jianjiche")
            elseif(tankID == 3)then
                tankStr = getlocal("zixinghuopao")
            elseif(tankID == 4)then
                tankStr = getlocal("huojianche")
            end
            local lb1 = GetTTFLabelWrap(getlocal("accessory_techSkill_unlock2", {tankStr}), 25, CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            local lb2 = GetTTFLabelWrap(getlocal("accessory_techSkill_cover"), 25, CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            cellSize[cellIdx] = CCSizeMake(G_VisibleSizeWidth - 60, lb1:getContentSize().height + lb2:getContentSize().height + 10 + 10)
        end
    end
    
    local function callback(handler, fn, idx, cel)
        if fn == "numberOfCellsInTableView" then
            return cellNum
        elseif fn == "tableCellSizeForIndex" then
            if cellSize[idx + 1] then
                return cellSize[idx + 1]
            else
                if (idx + 1) == 2 then
                    return CCSizeMake(G_VisibleSizeWidth - 60, self.purifyCellHeight + 6)
                elseif (idx + 1) == 4 then
                    local cellHeight = 210
                    for k, v in pairs(self.techExpandTb) do
                        if v == 1 then
                            cellHeight = cellHeight + self.techCellHeightHigh[k]
                        else
                            cellHeight = cellHeight + self.techCellHeightLow[k]
                        end
                    end
                    return CCSizeMake(G_VisibleSizeWidth - 60, cellHeight + 6)
                else
                    return CCSizeMake(G_VisibleSizeWidth - 60, 50)
                end
            end
        elseif fn == "tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            
            local fontSize = 23
            if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
                fontSize = 20
            end
            
            if(idx == 0)then
                
                local titleBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
                titleBg:setAnchorPoint(ccp(0, 0.5))
                titleBg:setPosition(10, 20)
                cell:addChild(titleBg)
                
                local purifyTitle = GetTTFLabel(getlocal("accessory_purifyAdd", {SizeOfTable(self:getPurifyExtraAtt())}), fontSize - 2)
                purifyTitle:setAnchorPoint(ccp(0, 0.5))
                purifyTitle:setPosition(10, titleBg:getContentSize().height / 2)
                titleBg:addChild(purifyTitle)
            elseif(idx == 1)then
                local content, height = self:getPurifyContent()
                local posY = height - 3
                for k, v in pairs(content) do
                    local pointSp = v[1]
                    pointSp:setPosition(ccp(25, posY - v[2]:getContentSize().height / 2))
                    cell:addChild(pointSp)
                    local lb = v[2]
                    lb:setPosition(ccp(45, posY - v[2]:getContentSize().height / 2))
                    cell:addChild(lb)
                    posY = posY - lb:getContentSize().height - 5
                end
            elseif(idx == 2)then
                
                local titleBg = CCSprite:createWithSpriteFrameName("ladder_shop_name_bg.png")
                titleBg:setAnchorPoint(ccp(0, 0.5))
                titleBg:setPosition(10, 20)
                cell:addChild(titleBg)
                
                local totalPoint = 0
                for techID, skillData in pairs(self:getTechExtraEffect()) do
                    if(skillData[3] > 0)then
                        totalPoint = totalPoint + skillData[3]
                    end
                end
                local techTitle = GetTTFLabel(getlocal("accessory_techPoint", {totalPoint}), fontSize - 2)
                techTitle:setAnchorPoint(ccp(0, 0.5))
                techTitle:setPosition(10, titleBg:getContentSize().height / 2)
                titleBg:addChild(techTitle)
            elseif(idx == 3)then
                local content, height = self:getTechContent()
                for k, v in pairs(content) do
                    v:setPositionY(v:getPositionY() + height)
                    cell:addChild(v)
                end
            else
                
                local tankStr
                local tankID = self.tankID
                if(tankID == 1)then
                    tankStr = getlocal("tanke")
                elseif(tankID == 2)then
                    tankStr = getlocal("jianjiche")
                elseif(tankID == 3)then
                    tankStr = getlocal("zixinghuopao")
                elseif(tankID == 4)then
                    tankStr = getlocal("huojianche")
                end
                local lb2 = GetTTFLabelWrap(getlocal("accessory_techSkill_cover"), fontSize, CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
                lb2:setColor(ccc3(227, 139, 105))
                lb2:setAnchorPoint(ccp(0, 0))
                lb2:setPosition(ccp(20, 0))
                cell:addChild(lb2)
                local lb1 = GetTTFLabelWrap(getlocal("accessory_techSkill_unlock2", {tankStr}), fontSize, CCSizeMake(G_VisibleSizeWidth - 100, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentBottom)
                lb1:setColor(ccc3(140, 221, 255))
                lb1:setAnchorPoint(ccp(0, 0))
                lb1:setPosition(20, lb2:getContentSize().height + 5)
                cell:addChild(lb1)
                
                local lineSp = CCSprite:createWithSpriteFrameName("swl_line_cross.png")
                lineSp:setAnchorPoint(ccp(0.5, 0))
                lineSp:setScaleX((G_VisibleSizeWidth - 60) / lineSp:getContentSize().width)
                lineSp:setPosition(ccp((G_VisibleSizeWidth - 60) / 2, lb1:getPositionY() + lb1:getContentSize().height + 7))
                cell:addChild(lineSp)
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
    local hd = LuaEventHandler:createHandler(callback)
    self.detailTv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.bgLayer:getContentSize().width - 30, G_VisibleSizeHeight - 270 - infoSize.height), nil)
    self.detailTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.detailTv:setAnchorPoint(ccp(0.5, 0))
    self.detailTv:setPosition(ccp(15, -(G_VisibleSizeHeight - 270 - infoSize.height)))
    self.infoLayer:addChild(self.detailTv)
    self.detailTv:setMaxDisToBottomOrTop(50)
    self.detailTv:setVisible(false)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local mainBgSp = CCSprite:create("boatImage/pressedPkg/accessoryNew/accessoryMainBg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if G_isIphone5() == false and G_isIphoneX() == false then
        mainBgSp:setScaleY(0.83)
    end
    mainBgSp:setAnchorPoint(ccp(0.5, 1))
    mainBgSp:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 151))
    self.bgLayer:addChild(mainBgSp)
    
    -- 最强背景展示
    if reactorVoApi:isOpen() == true then
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        self.bestTitleBgSp = CCSprite:create("public/reactor/reactor_bestTitleBg.jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        if G_isIphone5() == false and G_isIphoneX() == false then
            self.bestTitleBgSp:setScaleY(0.83)
        end
        self.bestTitleBgSp:setAnchorPoint(ccp(0.5, 1))
        self.bestTitleBgSp:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 151)
        self.bestTitleBgSp:setVisible(false)
        self.bgLayer:addChild(self.bestTitleBgSp)

        if reactorVoApi:getBestAccFleet(true) == self.tankID then
            self.bestTitleBgSp:setVisible(true)
        end
    end
    
    self.gsLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {gsNum}), G_getLS(22, 18), CCSizeMake(160, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter, "Helvetica-Bold")
    self.gsLb:setAnchorPoint(ccp(0.5, 0.5))
    if G_isIphone5() == true or G_isIphoneX() == true then
        self.gsLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 183)
    else
        self.gsLb:setPosition(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 175)
    end
    self.bgLayer:addChild(self.gsLb, 1)
    
end

--滑出滑入属性详情
function accessoryDialogTank:switchShowDetail()
    if(self.opening)then
        do return end
    end
    self.techExpandTb = {0, 0, 0, 0}
    if(self.detailTv)then
        self.detailTv:reloadData()
    end
    if(self.open == true)then
        if(self.infoLayer)then
            self.opening = true
            self.detailTv:setVisible(false)
            local infoBgHei = G_VisibleSizeHeight - 900
            if G_isIphone5() == false and G_isIphoneX() == false then
                infoBgHei = G_VisibleSizeHeight - 780
            end
            local infoBgHei = G_VisibleSizeHeight - 900
            local infoBgPosY = 105
            if G_isIphone5() == false and G_isIphoneX() == false then
                infoBgHei = G_VisibleSizeHeight - 780
                infoBgPosY = 100
            end
            local moveTo = CCMoveTo:create(0.3, ccp(0, infoBgPosY))
            local function onMoveEnd()
                local infoBg = tolua.cast(self.infoLayer:getChildByTag(101), "CCScale9Sprite")
                infoBg:setContentSize(CCSizeMake(infoBg:getContentSize().width, infoBgHei))
                self.opening = false
                self.open = false
                eventDispatcher:dispatchEvent("accessory.dialog.tankDetail", {type = 0})
            end
            local callFunc = CCCallFunc:create(onMoveEnd)
            local acArr = CCArray:create()
            acArr:addObject(moveTo)
            acArr:addObject(callFunc)
            local seq = CCSequence:create(acArr)
            self.infoLayer:runAction(seq)
            
            local arrow = tolua.cast(self.infoLayer:getChildByTag(102), "CCSprite")
            if arrow then
                arrow:setRotation(360)
            end
        end
    else
        if(self.infoLayer)then
            self.opening = true
            eventDispatcher:dispatchEvent("accessory.dialog.tankDetail", {type = 1})
            local moveTo = CCMoveTo:create(0.3, ccp(0, G_VisibleSizeHeight - 151 - self.infoLayer:getContentSize().height))
            local function onMoveEnd()
                self.opening = false
                self.open = true
                self.detailTv:setVisible(true)
                
            end
            local callFunc = CCCallFunc:create(onMoveEnd)
            local acArr = CCArray:create()
            acArr:addObject(moveTo)
            acArr:addObject(callFunc)
            local seq = CCSequence:create(acArr)
            self.infoLayer:runAction(seq)
            
            local infoBg = tolua.cast(self.infoLayer:getChildByTag(101), "CCScale9Sprite")
            infoBg:setContentSize(CCSizeMake(infoBg:getContentSize().width, G_VisibleSizeHeight - 251))
            
            local arrow = tolua.cast(self.infoLayer:getChildByTag(102), "CCSprite")
            if arrow then
                arrow:setRotation(180)
            end
        end
    end
end

--获取精炼增加的奖励属性
function accessoryDialogTank:getPurifyExtraAtt()
    if(self.purifyAtt)then
        return self.purifyAtt
    end
    local totalBonus = {}
    for partID, aVo in pairs(self.equips) do
        local succinct = aVo:getSuccinct()
        local refineId = aVo:getConfigData("refineId")
        if(refineId and refineId > 0)then
            local bounsAtt = succinctCfg.bounsAtt[refineId]
            for i = 1, 4 do
                local flag = false
                for k, v in pairs(bounsAtt[i][1]) do
                    if(i == 2)then
                        if(succinct[1] >= v)then
                            flag = true
                        end
                    elseif(i == 1)then
                        if(succinct[2] >= v)then
                            flag = true
                        end
                    else
                        if(succinct[i] >= v)then
                            flag = true
                        end
                    end
                end
                if(flag)then
                    for k, v in pairs(bounsAtt[i][2]) do
                        if(totalBonus[k])then
                            totalBonus[k] = totalBonus[k] + v
                        else
                            totalBonus[k] = v
                        end
                    end
                end
            end
        end
    end
    self.purifyAtt = totalBonus
    return self.purifyAtt
end

--获取科技增加的技能情况
function accessoryDialogTank:getTechExtraEffect()
    if(self.techExtra)then
        return self.techExtra
    end
    self.techExtra = {}
    local tankAccessory = accessoryVoApi:getTankAccessories(self.tankID)
    if(tankAccessory)then
        local techPointTb = {}
        local techNum = accessoryVoApi:getUnlockTechNum()
        for i = 1, techNum do
            techPointTb[i] = 0
        end
        for partID, aVo in pairs(tankAccessory) do
            if(aVo.techLv and aVo.techLv > 0)then
                techPointTb[aVo.techID] = techPointTb[aVo.techID] + aVo:getTechSkillPointByIDAndLv()
            end
        end
        local length = #accessorytechCfg.lvNeed
        for techID, techPoint in pairs(techPointTb) do
            local lv
            local nextPoint
            for i = 1, length do
                local exp = accessorytechCfg.lvNeed[i]
                if(techPoint < exp)then
                    lv = i - 1
                    nextPoint = exp
                    break
                end
            end
            if(lv == nil)then
                lv = length
            end
            self.techExtra[techID] = {lv, nextPoint, techPoint}
        end
    end
    return self.techExtra
end

--获取精炼激活的各个额外属性详情的显示内容
function accessoryDialogTank:getPurifyContentHeight()
    local result = {}
    local totalHeight = 0
    local fontSize = 23
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        fontSize = 20
    end
    for k, v in pairs(self:getPurifyExtraAtt()) do
        local pointSp = CCSprite:createWithSpriteFrameName("acc_purify_point.png")
        local lb = GetTTFLabelWrap(getlocal("accessory_addAtt", {G_getPropertyStr(k), v.."%%"}), fontSize, CCSizeMake(520, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0, 0.5))
        totalHeight = totalHeight + lb:getContentSize().height + 5
        table.insert(result, {pointSp, lb})
    end
    if(#result == 0)then
        local pointSp = CCSprite:createWithSpriteFrameName("acc_purify_point.png")
        local lb = GetTTFLabelWrap(getlocal("accessory_techNoPurify"), fontSize, CCSizeMake(520, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0, 0.5))
        totalHeight = totalHeight + lb:getContentSize().height + 5
        table.insert(result, {pointSp, lb})
    end
    self.purifyCellHeight = totalHeight
end

--获取精炼激活的各个额外属性详情的显示内容
function accessoryDialogTank:getPurifyContent()
    local result = {}
    local totalHeight = 0
    local fontSize = 23
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        fontSize = 20
    end
    for k, v in pairs(self:getPurifyExtraAtt()) do
        local pointSp = CCSprite:createWithSpriteFrameName("acc_purify_point.png")
        local lb = GetTTFLabelWrap(getlocal("accessory_addAtt", {G_getPropertyStr(k), v.."%%"}), fontSize, CCSizeMake(520, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0, 0.5))
        totalHeight = totalHeight + lb:getContentSize().height + 5
        table.insert(result, {pointSp, lb})
    end
    if(#result == 0)then
        local pointSp = CCSprite:createWithSpriteFrameName("acc_purify_point.png")
        local lb = GetTTFLabelWrap(getlocal("accessory_techNoPurify"), fontSize, CCSizeMake(520, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
        lb:setAnchorPoint(ccp(0, 0.5))
        totalHeight = totalHeight + lb:getContentSize().height + 5
        table.insert(result, {pointSp, lb})
    end
    return result, totalHeight
end

function accessoryDialogTank:getTechContentHeight()
    local result = {}
    local totalHeight = -30
    local function onClickExpand(tag, fn)
        if(tag)then
            if(self.techExpandTb == nil)then
                self.techExpandTb = {}
            end
            local offset
            if(self.techExpandTb[tag] == 1)then
                self.techExpandTb[tag] = nil
                offset = 100
            else
                self.techExpandTb[tag] = 1
                offset = -100
            end
            self.detailTv:reloadData()
        end
    end
    local fontSize = 23
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        fontSize = 20
    end
    local maxLv = accessoryVoApi:getTechSkillMaxLv()
    local tankStr
    local tankID = self.tankID
    if(tankID == 1)then
        tankStr = getlocal("tanke")
    elseif(tankID == 2)then
        tankStr = getlocal("jianjiche")
    elseif(tankID == 3)then
        tankStr = getlocal("zixinghuopao")
    elseif(tankID == 4)then
        tankStr = getlocal("huojianche")
    end
    self.techCellHeightLow = {}
    self.techCellHeightHigh = {}
    for techID, skillData in pairs(self:getTechExtraEffect()) do
        local expandItem
        local expandFlag
        if(self.techExpandTb and self.techExpandTb[techID] == 1)then
            expandItem = GetButtonItem("acc_less_btn.png", "acc_less_btn.png", "acc_less_btn.png", onClickExpand, techID)
            expandFlag = true
        else
            expandItem = GetButtonItem("acc_more_btn.png", "acc_more_btn.png", "acc_more_btn.png", onClickExpand, techID)
            expandFlag = false
        end
        local expandBtn = CCMenu:createWithItem(expandItem)
        expandBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        expandBtn:setPosition(40, totalHeight)
        table.insert(result, expandBtn)
        local maxPoint = accessorytechCfg.lvNeed[maxLv] or 0
        local techName = getlocal("accessory_techName_"..techID)
        local techLb = GetTTFLabel(techName.." ("..skillData[3] .. "/"..maxPoint..")", fontSize)
        techLb:setAnchorPoint(ccp(0, 0.5))
        techLb:setPosition(80, totalHeight)
        techLb:setColor(ccc3(101, 227, 254))
        table.insert(result, techLb)
        -- totalHeight=totalHeight - 50
        
        local highHeight = 0
        local lowHeight = 0
        
        local skillID = accessorytechCfg.techSkill["t"..self.tankID][techID]
        local lv = skillData[1]
        if(lv > 0)then
            local skillName = getlocal(abilityCfg[skillID][lv].name)
            local skillNameLb
            if(lv < maxLv)then
                skillNameLb = GetTTFLabel(getlocal("allianceSkillName", {skillName, lv}) .. " ("..getlocal("command_finish_tip") .. ")", fontSize - 2)
            else
                skillNameLb = GetTTFLabel(getlocal("allianceSkillName", {skillName, lv}) .. " ("..getlocal("alliance_lvmax") .. ")", fontSize - 2)
            end
            skillNameLb:setColor(ccc3(183, 247, 255))
            skillNameLb:setAnchorPoint(ccp(0, 0.5))
            skillNameLb:setPosition(80, totalHeight)
            table.insert(result, skillNameLb)
            -- totalHeight=totalHeight - 15
            
            highHeight = highHeight + 15
            
            local param = {}
            if(abilityCfg[skillID][lv].value1)then
                param[1] = abilityCfg[skillID][lv].value1 * 100
            end
            if(abilityCfg[skillID][lv].value2)then
                param[2] = abilityCfg[skillID][lv].value2 * 100
            end
            local skillDesc = getlocal(abilityCfg[skillID][lv].desc, param)
            local skillDescLb = GetTTFLabelWrap(skillDesc, fontSize - 2, CCSizeMake(G_VisibleSizeWidth - 160, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            skillDescLb:setAnchorPoint(ccp(0, 1))
            skillDescLb:setPosition(80, totalHeight)
            table.insert(result, skillDescLb)
            -- totalHeight=totalHeight - skillDescLb:getContentSize().height - 15
            
            highHeight = highHeight + skillDescLb:getContentSize().height + 15
        end
        if(lv < maxLv)then
            local nextLv = lv + 1
            local skillName = getlocal(abilityCfg[skillID][nextLv].name)
            local skillNameLb = GetTTFLabel(getlocal("allianceSkillName", {skillName, nextLv}) .. " ("..getlocal("scheduleChapter", {skillData[3], skillData[2]}) .. ")", fontSize - 2)
            skillNameLb:setColor(ccc3(112, 148, 163))
            skillNameLb:setAnchorPoint(ccp(0, 0.5))
            skillNameLb:setPosition(80, totalHeight)
            table.insert(result, skillNameLb)
            -- totalHeight=totalHeight - 15
            
            highHeight = highHeight + 15
            
            local param = {}
            if(abilityCfg[skillID][nextLv].value1)then
                param[1] = abilityCfg[skillID][nextLv].value1 * 100
            end
            if(abilityCfg[skillID][nextLv].value2)then
                param[2] = abilityCfg[skillID][nextLv].value2 * 100
            end
            local skillDesc = getlocal(abilityCfg[skillID][nextLv].desc, param)
            local skillDescLb = GetTTFLabelWrap(skillDesc, fontSize - 2, CCSizeMake(G_VisibleSizeWidth - 160, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            skillDescLb:setColor(ccc3(112, 148, 163))
            skillDescLb:setAnchorPoint(ccp(0, 1))
            skillDescLb:setPosition(80, totalHeight)
            table.insert(result, skillDescLb)
            -- totalHeight=totalHeight - skillDescLb:getContentSize().height - 15
            
            highHeight = highHeight + skillDescLb:getContentSize().height + 15
        end
        -- totalHeight=totalHeight - 15
        
        highHeight = highHeight + 15
        
        lowHeight = lowHeight + 20
        -- else
        -- totalHeight=totalHeight - 20
        -- end
        
        self.techCellHeightLow[techID] = lowHeight
        self.techCellHeightHigh[techID] = highHeight
    end
    -- totalHeight=totalHeight + 20
end

--获取科技激活的各个技能详情的显示内容
function accessoryDialogTank:getTechContent()
    local result = {}
    local totalHeight = -30
    local function onClickExpand(tag, fn)
        if(tag)then
            if(self.techExpandTb == nil)then
                self.techExpandTb = {}
            end
            local offset
            if(self.techExpandTb[tag] == 1)then
                self.techExpandTb[tag] = 0
                offset = 100
            else
                self.techExpandTb[tag] = 1
                offset = -100
            end
            local recordPoint = self.detailTv:getRecordPoint()
            self.detailTv:reloadData()
            self.detailTv:recoverToRecordPoint(ccp(recordPoint.x, recordPoint.y + offset))
        end
    end
    local fontSize = 23
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        fontSize = 20
    end
    local maxLv = accessoryVoApi:getTechSkillMaxLv()
    local tankStr
    local tankID = self.tankID
    if(tankID == 1)then
        tankStr = getlocal("tanke")
    elseif(tankID == 2)then
        tankStr = getlocal("jianjiche")
    elseif(tankID == 3)then
        tankStr = getlocal("zixinghuopao")
    elseif(tankID == 4)then
        tankStr = getlocal("huojianche")
    end
    for techID, skillData in pairs(self:getTechExtraEffect()) do
        local expandItem
        local expandFlag
        if(self.techExpandTb and self.techExpandTb[techID] == 1)then
            expandItem = GetButtonItem("acc_less_btn.png", "acc_less_btn.png", "acc_less_btn.png", onClickExpand, techID)
            expandFlag = true
        else
            expandItem = GetButtonItem("acc_more_btn.png", "acc_more_btn.png", "acc_more_btn.png", onClickExpand, techID)
            expandFlag = false
        end
        local expandBtn = CCMenu:createWithItem(expandItem)
        expandBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        expandBtn:setPosition(40, totalHeight)
        table.insert(result, expandBtn)
        local maxPoint = accessorytechCfg.lvNeed[maxLv] or 0
        local techName = getlocal("accessory_techName_"..techID)
        local techLb = GetTTFLabel(techName.." ("..skillData[3] .. "/"..maxPoint..")", fontSize)
        techLb:setAnchorPoint(ccp(0, 0.5))
        techLb:setPosition(80, totalHeight)
        techLb:setColor(ccc3(101, 227, 254))
        table.insert(result, techLb)
        totalHeight = totalHeight - 50
        
        if(expandFlag)then
            local skillID = accessorytechCfg.techSkill["t"..self.tankID][techID]
            local lv = skillData[1]
            if(lv > 0)then
                local skillName = getlocal(abilityCfg[skillID][lv].name)
                local skillNameLb
                if(lv < maxLv)then
                    skillNameLb = GetTTFLabel(getlocal("allianceSkillName", {skillName, lv}) .. " ("..getlocal("command_finish_tip") .. ")", fontSize - 2)
                else
                    skillNameLb = GetTTFLabel(getlocal("allianceSkillName", {skillName, lv}) .. " ("..getlocal("alliance_lvmax") .. ")", fontSize - 2)
                end
                skillNameLb:setColor(ccc3(183, 247, 255))
                skillNameLb:setAnchorPoint(ccp(0, 0.5))
                skillNameLb:setPosition(80, totalHeight)
                table.insert(result, skillNameLb)
                totalHeight = totalHeight - 15
                local param = {}
                if(abilityCfg[skillID][lv].value1)then
                    param[1] = abilityCfg[skillID][lv].value1 * 100
                end
                if(abilityCfg[skillID][lv].value2)then
                    param[2] = abilityCfg[skillID][lv].value2 * 100
                end
                local skillDesc = getlocal(abilityCfg[skillID][lv].desc, param)
                local skillDescLb = GetTTFLabelWrap(skillDesc, fontSize - 2, CCSizeMake(G_VisibleSizeWidth - 160, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                skillDescLb:setAnchorPoint(ccp(0, 1))
                skillDescLb:setPosition(80, totalHeight)
                table.insert(result, skillDescLb)
                totalHeight = totalHeight - skillDescLb:getContentSize().height - 15
            end
            if(lv < maxLv)then
                local nextLv = lv + 1
                local skillName = getlocal(abilityCfg[skillID][nextLv].name)
                local skillNameLb = GetTTFLabel(getlocal("allianceSkillName", {skillName, nextLv}) .. " ("..getlocal("scheduleChapter", {skillData[3], skillData[2]}) .. ")", fontSize - 2)
                skillNameLb:setColor(ccc3(112, 148, 163))
                skillNameLb:setAnchorPoint(ccp(0, 0.5))
                skillNameLb:setPosition(80, totalHeight)
                table.insert(result, skillNameLb)
                totalHeight = totalHeight - 15
                local param = {}
                if(abilityCfg[skillID][nextLv].value1)then
                    param[1] = abilityCfg[skillID][nextLv].value1 * 100
                end
                if(abilityCfg[skillID][nextLv].value2)then
                    param[2] = abilityCfg[skillID][nextLv].value2 * 100
                end
                local skillDesc = getlocal(abilityCfg[skillID][nextLv].desc, param)
                local skillDescLb = GetTTFLabelWrap(skillDesc, fontSize - 2, CCSizeMake(G_VisibleSizeWidth - 160, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                skillDescLb:setColor(ccc3(112, 148, 163))
                skillDescLb:setAnchorPoint(ccp(0, 1))
                skillDescLb:setPosition(80, totalHeight)
                table.insert(result, skillDescLb)
                totalHeight = totalHeight - skillDescLb:getContentSize().height - 15
            end
            totalHeight = totalHeight - 15
        else
            totalHeight = totalHeight - 20
        end
    end
    totalHeight = totalHeight + 20
    return result, -totalHeight
end

function accessoryDialogTank:initTank()
    
    local function nilFunc()
    end
    local tankIcon = CCSprite:createWithSpriteFrameName("LineTank"..self.tankID..".png")
    tankIcon:setOpacity(125)
    self.bgLayer:addChild(tankIcon)
    tankIcon:setAnchorPoint(ccp(0.5, 0.5))
    tankIcon:setColor(ccc3(14, 94, 131))
    tankIcon:setScale(0.7)
    local posY = (G_VisibleSizeHeight - ((G_VisibleSizeHeight - 260) / 3 + 40)) / 2 + (G_VisibleSizeHeight - 260) / 3 + 40 + 20
    if G_isIphone5() == true or G_isIphoneX() == true then
        tankIcon:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 465))
    else
        tankIcon:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 415))
    end
    self.tankIcon = tankIcon
    
end

function accessoryDialogTank:initPos()
    self.posTb = {}
    local leftPosX, rightPosX = 82, self.bgLayer:getContentSize().width - 82
    
    local diffY1 = 10
    local diffY2 = 110
    if G_isIphone5() == true or G_isIphoneX() == true then
        diffY1 = 20
        diffY2 = 135
    end
    
    local firstPosY = self.bgLayer:getContentSize().height - 240 - diffY1
    
    self.posTb[1] = ccp(leftPosX, firstPosY)
    self.posTb[2] = ccp(rightPosX, firstPosY)
    self.posTb[3] = ccp(leftPosX, firstPosY - diffY2)
    self.posTb[4] = ccp(rightPosX, firstPosY - diffY2)
    self.posTb[5] = ccp(leftPosX, firstPosY - diffY2 * 2)
    self.posTb[6] = ccp(rightPosX, firstPosY - diffY2 * 2)
    self.posTb[7] = ccp(leftPosX, firstPosY - diffY2 * 3)
    self.posTb[8] = ccp(rightPosX, firstPosY - diffY2 * 3)

    if self.isShowEff==nil and self.tankID==1 then
        self.isShowEff=true
        local ctb={
            {taskType="jq17", parent=self.bgLayer, posTb=self.posTb[1]},
        }
        G_checkTaskGuide(ctb)
    end
end

--  返回第一个空格子坐标
function accessoryDialogTank:getFirstNullPos()
    print("xxxxxx", self.firstNullPos)
    return self.posTb[self.firstNullPos]
end

--添加舰船装备配件的部件
function accessoryDialogTank:addTankPart()
    for k = 1, 8 do
        local index = self.tankID * 100 + k
        local pos = accessoryPosCfg[index]
        if pos then
            pos = CCPointMake(pos.x, pos.y)
            local aVo = self.equips["p"..k]
            if aVo ~= nil and self.partIcons[k] == nil then
                local aIcon = CCSprite:createWithSpriteFrameName("LineTank"..self.tankID.."_"..k..".png")
                aIcon:setAnchorPoint(ccp(0.5, 0.5))
                aIcon:setPosition(pos)
                -- aIcon:setOpacity(255)
                self.tankIcon:addChild(aIcon)
                self.partIcons[k] = aIcon
                
                local fadeOut = CCFadeTo:create(0.35, 50)
                local fadeIn = CCFadeTo:create(0.35, 255)
                -- 渐显渐隐
                local fadeSeq = CCSequence:createWithTwoActions(fadeOut, fadeIn)
                -- 重复三次
                local repeatByTimes = CCRepeat:create(fadeSeq, 5)
                aIcon:runAction(repeatByTimes)
            end
        end
    end
end

function accessoryDialogTank:initAccessory()
    self.icons = {}
        self.firstNullPos=8
    for k, v in pairs(self.posTb) do
        local aVo = self.equips["p"..k]
        local aIcon
        local function onClickIcon(hd, fn, tag)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            self:showAccessoryDetail(tag)
        end
        local function onClickLock(hd, fn, tag)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            if(tag > accessoryCfg.unLockPart)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_notOpen"), 30)
            else
                local unlockLv = accessoryCfg.partUnlockLv[tag]
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("accessory_part_unlock_desc", {unlockLv}), 30)
            end
        end
        local function onClickEmptyGrid()
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            self:onClickEmptyGrid(k)
        end
        
        local iconHeight = 80

        if(aVo ~= nil)then
            aIcon = accessoryVoApi:getAccessoryIcon(aVo.type, iconHeight, iconHeight, onClickIcon)
            local rankTip = CCSprite:createWithSpriteFrameName("IconLevel.png")
            local rankLb = GetTTFLabel(aVo.rank, 30)
            rankLb:setPosition(ccp(rankTip:getContentSize().width / 2, rankTip:getContentSize().height / 2))
            rankTip:addChild(rankLb)
            rankTip:setScale(0.5)
            rankTip:setAnchorPoint(ccp(0, 1))
            rankTip:setPosition(ccp(0, 100))
            aIcon:addChild(rankTip)
            
            local lvLb = GetTTFLabel("Lv. "..aVo.lv, 20)
            lvLb:setAnchorPoint(ccp(1, 0))
            lvLb:setPosition(ccp(90, 4))
            aIcon:addChild(lvLb)
            
            local capInSet = CCRect(5, 5, 1, 1)
            local function nilFunc()
            end
            local lvLbBg = LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png", capInSet, nilFunc)
            lvLbBg:setContentSize(CCSizeMake(lvLb:getContentSize().width + 6, lvLb:getContentSize().height + 2))
            lvLbBg:setPosition(ccp(lvLb:getContentSize().width / 2, lvLb:getContentSize().height / 2))
            lvLb:addChild(lvLbBg, -1)
            
            
            if(aVo.bind == 1)then -- 已经绑定了，不能更换或分解
                local blingSp = CCSprite:createWithSpriteFrameName("accessoryBling.png")
                blingSp:setOpacity(0)
                blingSp:setPosition(aIcon:getContentSize().width / 2, aIcon:getContentSize().height - blingSp:getContentSize().height / 4 - 5)
                aIcon:addChild(blingSp)
                local fadeIn = CCFadeIn:create(0.6)
                local moveTo1 = CCMoveTo:create(0.6, ccp(aIcon:getContentSize().width / 2, aIcon:getContentSize().height / 2 - 5))
                local fadeInArr = CCArray:create()
                fadeInArr:addObject(fadeIn)
                fadeInArr:addObject(moveTo1)
                local fadeInSpawn = CCSpawn:create(fadeInArr)
                local fadeOut = CCFadeOut:create(0.6)
                local moveTo2 = CCMoveTo:create(0.6, ccp(aIcon:getContentSize().width / 2, blingSp:getContentSize().height / 4 - 5))
                local fadeOutArr = CCArray:create()
                fadeOutArr:addObject(fadeOut)
                fadeOutArr:addObject(moveTo2)
                local fadeOutSpawn = CCSpawn:create(fadeOutArr)
                local delay = CCDelayTime:create(0.8)
                local function onMoveEnd()
                    blingSp:setPosition(aIcon:getContentSize().width / 2, aIcon:getContentSize().height - blingSp:getContentSize().height / 4 - 5)
                end
                local moveEndFunc = CCCallFunc:create(onMoveEnd)
                local acArr = CCArray:create()
                acArr:addObject(fadeInSpawn)
                acArr:addObject(fadeOutSpawn)
                acArr:addObject(delay)
                acArr:addObject(moveEndFunc)
                local seq = CCSequence:create(acArr)
                local repeatForever = CCRepeatForever:create(seq)
                blingSp:runAction(repeatForever)
                if(aVo:getConfigData("quality") > 3 and base.accessoryTech == 1)then
                    local techTip = CCSprite:createWithSpriteFrameName("IconLevelBlue.png")
                    local techLb = GetTTFLabel(aVo.techLv or 0, 30)
                    techLb:setPosition(getCenterPoint(techTip))
                    techTip:addChild(techLb)
                    techTip:setScale(0.5)
                    techTip:setAnchorPoint(ccp(1, 1))
                    techTip:setPosition(ccp(100, 100))
                    aIcon:addChild(techTip)
                    local partIcon = tolua.cast(aIcon:getChildByTag(66), "CCSprite")
                    if partIcon then
                        partIcon:setVisible(false)
                    end
                end
            else
                -- 有更好的可以装配的
                local hasBetter = accessoryVoApi:getLocalBuildBubbleFlag(1, self.tankID, k)
                if hasBetter then
                    local capInSet1 = CCRect(17, 17, 1, 1)
                    local function touchClick()
                    end
                    local newsIcon = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png", capInSet1, touchClick)
                    newsIcon:setScale(0.6)
                    newsIcon:setAnchorPoint(ccp(0, 0))
                    newsIcon:setPosition(ccp(0, 0))
                    aIcon:addChild(newsIcon)
                end
            end
        else -- 没有装配件的位置
            if(accessoryVoApi:checkPartUnlock(k))then -- 已经解锁了，可以装配件
                aIcon = GetBgIcon("accessoryshadow"..self.tankID.."_"..k..".png", onClickEmptyGrid, nil, 80, 80)
                if(accessoryVoApi.unUsedAccessory ~= nil and accessoryVoApi.unUsedAccessory["t"..self.tankID] ~= nil and accessoryVoApi.unUsedAccessory["t"..self.tankID]["p"..k] ~= nil)then
                    local capInSet1 = CCRect(17, 17, 1, 1)
                    local function touchClick()
                    end
                    local newsIcon = LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png", capInSet1, touchClick)
                    newsIcon:setScale(0.5)
                    newsIcon:setPosition(ccp(70, 70))
                    aIcon:addChild(newsIcon)
                end

                -- print("fsdljfldsfjldsfj", self.firstNullPos, k, self:canClkHandler(k, false), self.firstNullPos>k)
                if self:canClkHandler(k, false) and self.firstNullPos>k then
                    self.firstNullPos=k
                end
            else -- 位置没解锁
                aIcon = GetBgIcon("accessoryshadow"..self.tankID.."_"..k..".png", onClickLock, nil, 80, 80)
                local lockIcon = CCSprite:createWithSpriteFrameName("LockIcon.png")
                lockIcon:setScale(45 / lockIcon:getContentSize().width)
                lockIcon:setPosition(ccp(40, 40))
                aIcon:addChild(lockIcon)
                if(k <= accessoryCfg.unLockPart)then
                    local unlockLb = GetTTFLabel(getlocal("fightLevel", {accessoryCfg.partUnlockLv[k]}), 20)
                    unlockLb:setAnchorPoint(ccp(0.5, 0))
                    unlockLb:setPosition(ccp(40, 2))
                    unlockLb:setColor(G_ColorYellowPro)
                    aIcon:addChild(unlockLb)
                end
            end
        end
        aIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 3)
        aIcon:setIsSallow(true)
        aIcon:setTag(k)
        aIcon:setPosition(v)
        self.bgLayer:addChild(aIcon, 1)
        self.icons[k] = aIcon
        
        if reactorVoApi:isOpen() then
            local shareStatus = reactorVoApi:checkAccShareStatus(self.tankID, k)
            -- 共享状态
            if aVo and shareStatus > 0 then
                local shareFlagSp = CCSprite:createWithSpriteFrameName("reactor_shareFlag"..shareStatus..".png")
                if k % 2 == 0 then
                    shareFlagSp:setAnchorPoint(ccp(1, 0))
                    shareFlagSp:setPosition(-5, 0)
                else
                    shareFlagSp:setAnchorPoint(ccp(0, 0))
                    shareFlagSp:setPosition(aIcon:getContentSize().width + 5, 0)
                end
                aIcon:addChild(shareFlagSp, 1)
            end
        end
        
        -- -- 添加配件icon前方的序号  ②③④⑤⑥⑦⑧
        -- local indexLb = GetTTFLabel(getlocal("accessory_icon_index_"..k),32)
        -- indexLb:setColor(G_ColorAccessoryIndex)
        -- if k%2==1 then
        --     indexLb:setPosition(ccp(v.x+50+indexLb:getContentSize().width/2+4,v.y))
        -- else
        --     indexLb:setPosition(ccp(v.x-50-indexLb:getContentSize().width/2-4,v.y))
        -- end
        -- self.bgLayer:addChild(indexLb,1)
    end
end

-- function accessoryDialogTank:refreshInfo()
--     local gsNum=0
--     local attAdd={0,0,0,0,0,0,0,0,0,0,0,0,0,0}

--     if(self.equips~=nil)then
--         for k,v in pairs(self.equips) do
--             if(v~=nil)then
--                 gsNum=gsNum+v:getGS()+v:getGsAdd()
--                 local att=v:getAttWithSuccinct()
--                 for kk,vv in pairs(att) do
--                     attAdd[kk]=attAdd[kk]+vv
--                 end
--             end
--         end
--     end

--     self.attStr={}
--     for k,v in pairs(attAdd) do
--         if v~=0 or k<5 then
--            table.insert(self.attStr,{id=k,value=v})
--         end
--     end
--     local function sortFunc(a,b)
--         return a.id<b.id
--     end
--     table.sort(self.attStr,sortFunc)

--     for k,v in pairs(self.attStr) do
--         if(accessoryCfg.attEffect[self.attStr[k].id]==1)then
--             v.value=v.value .."%"
--         end
--     end
--     self.tv:reloadData()
--     self.gsLb:setString(getlocal("accessory_gsAdd",{gsNum}))
-- end

--刷新属性信息
function accessoryDialogTank:refreshInfo()
    local gsNum = 0
    local attAdd = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
    local attAddReactor = nil
    if reactorVoApi:isOpen() == true then -- 配件反应堆共享等级
        attAddReactor = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0}
    end
    if(self.equips ~= nil)then
        for k, v in pairs(self.equips) do
            if(v ~= nil)then
                gsNum = gsNum + v:getGS() + v:getGsAdd()
                local att = v:getAttWithSuccinct()
                for kk, vv in pairs(att) do
                    attAdd[kk] = attAdd[kk] + vv
                end
                if attAddReactor then
                    local attTmp = v:getAttWithSuccinct(true)
                    for kk, vv in pairs(attTmp) do
                        attAddReactor[kk] = attAddReactor[kk] + vv
                    end
                end
            end
        end
    end
    
    local endIndex = 4
    for i = 1, endIndex do
        local lb = self.infoLayer:getChildByTag(200 + i)
        if(lb)then
            lb = tolua.cast(lb, "CCLabelTTF")
            if(accessoryCfg.attEffect[i] == 1)then
                lb:setString(attAdd[i] .. "%")
            else
                lb:setString(attAdd[i])
            end
            local reactorLb = self.infoLayer:getChildByTag(300 + i)
            if reactorLb then
                reactorLb = tolua.cast(reactorLb, "CCLabelTTF")
                if attAddReactor and attAddReactor[i] then
                    local attValue1 = attAddReactor[i]
                    if accessoryCfg.attEffect[i] == 1 then 
                        attValue1 = attValue1 .. "%%"
                    end
                    reactorLb:setString(getlocal("ac_zjdz_lab5", {attValue1}))
                    reactorLb:setPositionX(lb:getPositionX() + lb:getContentSize().width + 10)
                end
            end
        end
    end

    self.gsLb:setString(getlocal("accessory_gsAdd", {gsNum}))
    if(self.detailTv)then
        self.detailTv:reloadData()
    end
end

function accessoryDialogTank:refresh()
    self.needRefresh = false
    for k, v in pairs(self.icons) do
        if(v ~= nil)then
            self.bgLayer:removeChild(v, true)
            self.icons[k] = nil
        end
    end
    self.equips = accessoryVoApi:getTankAccessories(self.tankID)
    if self.partIcons ~= nil then
        for k, v in pairs(self.partIcons) do
            if v ~= nil and self.equips["p"..k] == nil then
                v:removeFromParentAndCleanup(true)
                -- table.remove(self.partIcons,k)
                v = nil
                self.partIcons[k] = nil
            end
        end
    end
    self.icons = nil
    self.equips = accessoryVoApi:getTankAccessories(self.tankID)
    self.purifyAtt = nil
    self.techExtra = nil
    self.techExpandTb = {0, 0, 0, 0}
    self:refreshInfo()
    self:initAccessory()
    self:addTankPart()
    self:getPurifyContentHeight()
    self:getTechContentHeight()

    if self.bestTitleBgSp then
        if reactorVoApi:getBestAccFleet(true) == self.tankID then
            self.bestTitleBgSp:setVisible(true)
        else
            self.bestTitleBgSp:setVisible(false)
        end
    end
end

function accessoryDialogTank:addRefreshEvent()
    self.isShow = false
    local function onCloseOperate(event, data)
        self.isShow = true
        if(self.needRefresh)then
            self:refresh()
        end
        eventDispatcher:removeEventListener("accessory.dialog.closeOperate", onCloseOperate)
    end
    eventDispatcher:addEventListener("accessory.dialog.closeOperate", onCloseOperate)
end

function accessoryDialogTank:showAccessoryDetail(index)
    local aVo = self.equips["p"..index]
    if(aVo ~= nil)then
        self:addRefreshEvent()
        accessoryVoApi:showOprateDialog(self.layerNum + 1, self.tankID, index)
    end
end

function accessoryDialogTank:canClkHandler(part, isShowDialog)
    local abag = accessoryVoApi:getAccessoryBag()
    if(abag ~= nil and #abag > 0)then
        local maxQuality = 0
        local maxRank = 0
        local maxLv = 0
        local maxAccessory = nil
        for k, v in pairs(abag) do
            if(v:getConfigData("tankID") == self.tankID and v:getConfigData("part") == part)then
                local quality = tonumber(v:getConfigData("quality"))
                if(quality > maxQuality)then
                    maxQuality = quality
                    maxRank = v.rank
                    maxLv = v.lv
                    maxAccessory = v
                elseif(quality == maxQuality)then
                    if(v.rank > maxRank)then
                        maxRank = v.rank
                        maxLv = v.lv
                        maxAccessory = v
                    elseif(v.rank == maxRank)then
                        if(v.lv > maxLv)then
                            maxLv = v.lv
                            maxAccessory = v
                        end
                    end
                end
            end
        end
        if(maxAccessory ~= nil)then
            local type = 0
            if accessoryVoApi:succinctIsOpen() then
                type = 2
            end
            if isShowDialog then
                accessoryVoApi:showSmallDialog(self.layerNum + 1, 1, maxAccessory, self.parent, nil, nil, type)
            end
            return false
        end
    end
    local fbag = accessoryVoApi:getFragmentBag()
    if(fbag ~= nil and #fbag > 0)then
        local maxQuality = 0
        local multiFragmentNum = 0
        local maxFragment = nil
        for k, v in pairs(fbag) do
            if(v:getConfigData("output") == "")then
                multiFragmentNum = v.num
            elseif(tonumber(v:getConfigData("quality")) > maxQuality)then
                local aCfg = accessoryCfg.aCfg[v:getConfigData("output")]
                if(aCfg.tankID == tankStr and aCfg.part == partStr and v.num + multiFragmentNum >= tonumber(v:getConfigData("composeNum")))then
                    maxQuality = tonumber(v:getConfigData("quality"))
                    maxFragment = v
                end
            end
        end
        if(maxFragment ~= nil)then
            if isShowDialog then
                self:addRefreshEvent()
                accessoryVoApi:showSmallDialog(self.layerNum + 1, 2, maxFragment, self.parent)
            end
            return false
        end
    end
    return true
end

function accessoryDialogTank:onClickEmptyGrid(part)

    if self:canClkHandler(part, true) then
        local function onConfirm()
            -- 提示去打补给线，点击确定直接跳转到补给线
            if(playerVoApi:getPlayerLevel() < accessoryCfg.accessoryUnlockLv)then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("elite_challenge_unlock_level", {accessoryCfg.accessoryUnlockLv}), 30)
                if G_getCache("hcgc_task_guid11")=="true" then
                    hcgcGuide:stopGuide()
                    G_setCache("hcgc_task_guid11", "false")
                end
            else
                self.parent:close()
                -- 这里第二个参数为true，则补给线页面不重新加载配件的plist
                accessoryVoApi:showSupplyDialog(3)

                if G_getCache("hcgc_task_guid11")=="true" then
                    hcgcGuide:toNextStep(11, 3, "hcgc_task_guid11")
                end
            end
            -- self.parent.parent:tabClick(1)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), onConfirm, getlocal("dialog_title_prompt"), getlocal("accessory_no_accessory_tipNew", {getlocal("alienArms_ship_name"..math.pow(2, (self.tankID - 1))), accessoryVoApi:getAccNameByTankAndPart(self.tankID, part)}), nil, self.layerNum + 1)

        if G_getCache("hcgc_task_guid11")=="true" then
            hcgcGuide:toNextStep(11, 3, "hcgc_task_guid11")
        end
    end
end

function accessoryDialogTank:dispose()
    G_rp("boatImage/pressedPkg/accessoryNew/accessoryImage5")
    base:removeFromNeedRefresh(self)
    self.posTb = nil
    self.equips = nil
    self.tankID = nil
    self.size = nil
    self.bgLayer = nil
    self.parent = nil
    self.partIcons = nil
    
    self.isShow = nil
    self.needRefresh = nil
    
    self.infoLayer = nil
    self.purifyAtt = nil
    self.techExtra = nil
    self.purifyCellHeight = nil
    self.techExpandTb = nil
    self.techCellHeightLow = nil
    self.techCellHeightHigh = nil
end

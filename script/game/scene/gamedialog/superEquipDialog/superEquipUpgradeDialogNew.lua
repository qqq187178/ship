
-- 超级装备升级面板（红色装备使用）
superEquipUpgradeDialogNew = commonDialog:new()

function superEquipUpgradeDialogNew:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    self.parentDialog = nil
    
    self.attUpHeight = nil
    self.attUpNoTb = nil
    
    self.skillHeight = nil
    self.skillTb = nil
    
    self.equipBgWidth = 295
    self.equipBgHeight = 530
    
    self.fontSize = nil
    
    self.equipId = nil
    self.equipCfg = nil
    self.lvToEquipCfg = nil
    return nc
end

-- 添加一条装备信息
function superEquipUpgradeDialogNew:initEquipInfoSp(equipId, parent)
    self.parentDialog = parent
    -- 文字大小
    self.fontSize = 20
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        self.fontSize = 18
    end
    
    local function nilFunc()
    end
    self.equipId = equipId
    self.equipCfg = superEquipVoApi:getEquipCfgById(equipId)
    self.equipVo = redEquipVoApi:getEquipDataById(equipId)
    -- G_dayin(self.equipVo)
    -- G_dayin(self.equipCfg)
    
    local centerX = self.bgLayer:getContentSize().width / 2
    local centerY = self.bgLayer:getContentSize().height - 100 - self.equipBgHeight / 2
    
    local txtWidth = 255
    self.equipVoLvTo = G_clone(self.equipVo)
    self.equipVoLvTo.orangeKey = self.equipCfg.lvTo
    self.lvToEquipCfg = redEquipVoApi:getRedEquipCfgByOrange(self.equipCfg.lvTo, self.equipVoLvTo)
    -- G_dayin(self.lvToEquipCfg)
    self.equipIdLvTo = equipId
    
    self.skillHeight = 0
    self.skillTb = {}
    self.attUpHeight = 0
    self.attUpNoTb = {}

    local h
    for i = 1, 2 do
        -- 技能名称
        local cfg
        if i == 1 then
            cfg = self.equipCfg
        else
            cfg = self.lvToEquipCfg
        end
        self.skillTb[i] = nil
        if cfg.skill then
            self.skillTb[i] = {}
            local str = superEquipVoApi:getEquipSkillNameById(cfg.skill[1], cfg.skill[2])
            str = str..":"
            local strLb = GetTTFLabelWrap(str, self.fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            self.skillTb[i][1] = strLb
            -- 技能描述
            str = superEquipVoApi:getEquipSkillDesById(cfg.skill[1], cfg.skill[2])
            local strDesLb = GetTTFLabelWrap(str, self.fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            self.skillTb[i][2] = strDesLb
            
            h = strLb:getContentSize().height + strDesLb:getContentSize().height + 10 -- 10是技能标题和描述之间高度
            
        else
            local skillnoLb = GetTTFLabelWrap(getlocal("superEquip_noSkill"), self.fontSize, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            self.skillTb[i] = skillnoLb
            h = skillnoLb:getContentSize().height
        end
        
        if h > self.skillHeight then
            self.skillHeight = h
        end
        
        self.attUpNoTb[i] = nil
        if SizeOfTable(cfg.attUp) > 0 then
            h = SizeOfTable(cfg.attUp) * 30
        else
            local tipLb1 = GetTTFLabelWrap(getlocal("superEquip_noAttTip1"), self.fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            local tipLb2 = GetTTFLabelWrap(getlocal("superEquip_noAttTip2"), self.fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            self.attUpNoTb[i] = {}
            self.attUpNoTb[i][1] = tipLb1
            self.attUpNoTb[i][2] = tipLb2
            h = tipLb1:getContentSize().height + tipLb2:getContentSize().height + 10
        end
        if h > self.attUpHeight then
            self.attUpHeight = h
        end
    end
    
    self.skillHeight = self.skillHeight + 10 + 50 --  10 是文字最下面间隔高度，50是“装备技能”文字总高度
    self.attUpHeight = self.attUpHeight + 10 + 50
    
    local function callBack1(handler, fn, idx, cel)
        return self:eventHandlerContent(handler, fn, idx, cel, 1)
    end
    
    local function callBack2(handler, fn, idx, cel)
        return self:eventHandlerContent(handler, fn, idx, cel, 2)
    end
    
    for k = 1, 2 do
        local showEquip, showEquipCfg, showEquipVo
        if k == 1 then
            showEquip = self.equipId
            showEquipCfg = self.equipCfg
            showEquipVo = self.equipVo
        else
            showEquip = self.equipIdLvTo
            showEquipCfg = self.lvToEquipCfg
            showEquipVo = self.equipVoLvTo
        end

        local iconBg = LuaCCScale9Sprite:createWithSpriteFrameName("superEquip_upgrade_cell.png", CCRect(45, 46, 2, 2), nilFunc)
        iconBg:setContentSize(CCSizeMake(self.equipBgWidth, self.equipBgHeight))
        iconBg:setAnchorPoint(ccp(0.5, 0.5))
        
        local fontSize = 25
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            fontSize = 20
        end
        -- 装备的icon
        local icon = superEquipVoApi:getEquipIconNoBg(showEquip, fontSize, nil, nil, nil, showEquipVo)--CCSprite:createWithSpriteFrameName(iconName)
        icon:setAnchorPoint(ccp(0.5, 0))
        icon:setPosition(ccp(iconBg:getContentSize().width / 2, iconBg:getContentSize().height - 160))
        iconBg:addChild(icon)
        
        local line1 = CCSprite:createWithSpriteFrameName("superEquip_upgrade_line.png")
        line1:setScaleX((iconBg:getContentSize().width - 20) / line1:getContentSize().width)
        line1:setAnchorPoint(ccp(0.5, 0.5))
        line1:setPosition(ccp(iconBg:getContentSize().width / 2, iconBg:getContentSize().height - 200))
        iconBg:addChild(line1)
        
        local hd
        if k == 1 then
            hd = LuaEventHandler:createHandler(callBack1)
        else
            hd = LuaEventHandler:createHandler(callBack2)
        end
        local tv = LuaCCTableView:createWithEventHandler(hd, CCSizeMake(self.equipBgWidth, self.equipBgHeight - 220), nil)
        iconBg:addChild(tv)
        tv:setPosition(ccp(0, 10))
        tv:setAnchorPoint(ccp(0, 0))
        tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
        tv:setMaxDisToBottomOrTop(120)
        
        if k == 1 then
            iconBg:setPosition(ccp(iconBg:getContentSize().width / 2 + 15, centerY))
            self.bgLayer:addChild(iconBg)
        else
            iconBg:setPosition(ccp(self.bgLayer:getContentSize().width - iconBg:getContentSize().width / 2 - 15, centerY))
            self.bgLayer:addChild(iconBg)
        end
        
    end
    
    self.mvTb = {}
    local startX = centerX - 20
    for i = 1, 3 do
        self.mvTb[i] = {}
        local sp1 = CCSprite:createWithSpriteFrameName("superEquip_upgrade_name_arrow1.png")
        sp1:setPosition(startX + (i - 1) * 20, centerY)
        self.bgLayer:addChild(sp1)
        sp1:setOpacity(50)
        self.mvTb[i] = sp1
        if i == 1 then
            sp1:setOpacity(255)
        else
            sp1:setOpacity(50)
        end
    end
    self.actionSp = 0
    local function onActionEnd()
        self.actionSp = self.actionSp + 1
        if(self.actionSp > 3)then
            self.actionSp = 1
        end
        
        local fadeOut = CCFadeTo:create(0.2, 50)
        local delay = CCDelayTime:create(0.2)
        local callFunc = CCCallFunc:create(onActionEnd)
        local fadeIn = CCFadeTo:create(0.2, 255)
        local acArr = CCArray:create()
        acArr:addObject(fadeIn)
        acArr:addObject(delay)
        acArr:addObject(callFunc)
        acArr:addObject(fadeOut)
        local seq = CCSequence:create(acArr)
        self.mvTb[self.actionSp]:runAction(seq)
    end
    onActionEnd()
    
    local costY = centerY - self.equipBgHeight / 2 - 10
    local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
    titleBg:setAnchorPoint(ccp(0.5, 1))
    titleBg:setPosition(self.bgLayer:getContentSize().width / 2, costY)
    self.bgLayer:addChild(titleBg)
    -- 升级所需材料提示文字
    local upgradeNeedLb = GetTTFLabel(getlocal("superEquip_upgrade_need"), 25)
    upgradeNeedLb:setAnchorPoint(ccp(0.5, 0.5))
    upgradeNeedLb:setPosition(getCenterPoint(titleBg))
    titleBg:addChild(upgradeNeedLb, 1)
    
    costY = costY - titleBg:getContentSize().height
    
    -- 材料背景
    local capInSet = CCRect(20, 20, 10, 10)
    local upgradeNeedBg = LuaCCScale9Sprite:createWithSpriteFrameName("attribute_bg.png", capInSet, nilFunc)
    upgradeNeedBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 40, 150))
    upgradeNeedBg:setAnchorPoint(ccp(0.5, 1))
    upgradeNeedBg:setPosition(ccp(self.bgLayer:getContentSize().width / 2, costY))
    self.bgLayer:addChild(upgradeNeedBg)
    
    local upCost = {p = self.equipCfg.upCost}
    local costReward = FormatItem(upCost)
    local index = 1
    local px
    local iconSpace = 130
    local isSuccessUpdate = true--是否材料足够升级
    local useGems = 0
    for k, v in pairs(costReward) do
        local icon = G_getItemIcon(v, 100, true, self.layerNum)
        px = upgradeNeedBg:getContentSize().width / 2 - iconSpace / 2 * (SizeOfTable(costReward) - 1) + iconSpace * (index - 1)
        icon:setPosition(ccp(px, upgradeNeedBg:getContentSize().height / 2 + 10))
        upgradeNeedBg:addChild(icon)
        icon:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        local str = bagVoApi:getItemNumId(v.id) .. "/"..v.num
        local strLb = GetTTFLabel(str, 22)
        strLb:setPosition(ccp(icon:getContentSize().width / 2, -15))
        icon:addChild(strLb)
        local havePropNum = bagVoApi:getItemNumId(v.id)
        if havePropNum < v.num then
            strLb:setColor(G_ColorRed)
            isSuccessUpdate = false
            useGems = useGems + (v.num - havePropNum) * propCfg[v.key].gemCost
        end
        index = index + 1
    end
    costY = costY - upgradeNeedBg:getContentSize().height - 20
    
    -- 升级
    local function onClickUpgrade()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.equipIdLvTo == nil then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("superEquip_maxLv"), 30)
            do return end
        end
        
        local function upgradeCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local upCostReward = FormatItem({p = self.equipCfg.upCost})
                local useGems = 0
                for k, v in pairs(upCostReward) do
                    local havePropNum = bagVoApi:getItemNumId(v.id)
                    if havePropNum < v.num then
                        useGems = useGems + (v.num - havePropNum) * propCfg[v.key].gemCost
                        bagVoApi:useItemNumId(v.id,havePropNum)
                    else
                        bagVoApi:useItemNumId(v.id,v.num)
                    end
                end
                if useGems > 0 then
                    playerVoApi:setGems(playerVoApi:getGems() - useGems)
                end
                
                local refreshColor = {1, 0, 0, 0, 0}--刷新列表
                if self.equipCfg.color < 3 then
                    refreshColor[2] = 1
                else
                    refreshColor[self.equipCfg.color] = 1
                end
                eventDispatcher:dispatchEvent("superEquip.data.refresh", refreshColor)
                self:showGetEquip(self.equipId, self.equipIdLvTo, self.layerNum + 1)
            end
        end
        
        if isSuccessUpdate == false then
            local function upgradeByGemsFunc()
                local upCostReward = FormatItem({p = self.equipCfg.upCost})
                local useGems = 0--所需要花费的钻石
                for k, v in pairs(upCostReward) do
                    local havePropNum = bagVoApi:getItemNumId(v.id)
                    if havePropNum < v.num then
                        useGems = useGems + (v.num - havePropNum) * propCfg[v.key].gemCost
                    end
                    
                end
                if playerVoApi:getGems() >= useGems then
                    socketHelper:redEquipUpgrade(upgradeCallBack,equipId,useGems)
                else
                    GemsNotEnoughDialog(nil, nil, useGems - playerVoApi:getGems(), self.layerNum + 1, useGems)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), upgradeByGemsFunc, getlocal("dialog_title_prompt"), getlocal("superEquip_upgrade_no_prop", {useGems}), nil, self.layerNum + 1)
        else
            socketHelper:redEquipUpgrade(upgradeCallBack,equipId,useGems)
        end
    end
    local upgradeItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", onClickUpgrade, 2, getlocal("upgradeBuild"), 25)
    local upgradeBtn = CCMenu:createWithItem(upgradeItem)
    upgradeBtn:setPosition(ccp(self.bgLayer:getContentSize().width / 2, costY / 2 + 10))
    upgradeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(upgradeBtn)
end

function superEquipUpgradeDialogNew:eventHandlerContent(handler, fn, idx, cel, index)
    if fn == "numberOfCellsInTableView" then
        return 2
    elseif fn == "tableCellSizeForIndex" then
        if idx == 0 then
            return CCSizeMake(self.equipBgWidth, self.attUpHeight)
        else
            return CCSizeMake(self.equipBgWidth, self.skillHeight)
        end
    elseif fn == "tableCellAtIndex" then
        local cell = CCTableViewCell:new()
        cell:autorelease()
        local showEquip, showEquipCfg, showEquipVo
        if index == 1 then
            showEquip = self.equipId
            showEquipCfg = self.equipCfg
            showEquipVo = self.equipVo
        else
            showEquip = self.equipIdLvTo
            showEquipCfg = self.lvToEquipCfg
            showEquipVo = self.equipVoLvTo
        end
        
        local posY
        if idx == 0 then
            posY = self.attUpHeight
            local attupTitleLb = GetTTFLabel(getlocal("superEquip_infoAttup"), self.fontSize + 2)
            attupTitleLb:setAnchorPoint(ccp(0.5, 0.5))
            attupTitleLb:setPosition(ccp(self.equipBgWidth / 2, self.attUpHeight - 25))
            cell:addChild(attupTitleLb)
            attupTitleLb:setColor(G_ColorYellowPro)
            
            posY = posY - 50
            -- 该等级的属性
            local effectTb = superEquipVoApi:getEquipAttUpForShow(showEquipCfg.attUp or {})
            if effectTb and SizeOfTable(effectTb) > 0 then
                posY = posY - 15
                for kk, vv in pairs(effectTb) do
                    local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..vv[1]), self.fontSize)--getlocal(k)
                    attNameLb:setAnchorPoint(ccp(0, 0.5))
                    attNameLb:setPosition(ccp(100, posY))
                    cell:addChild(attNameLb)
                    
                    local attLbAdd=GetTTFLabel(redEquipVoApi:getEffectValueStr(vv[1],vv[2]),self.fontSize)
                    attLbAdd:setAnchorPoint(ccp(0, 0.5))
                    attLbAdd:setPosition(ccp(105 + attNameLb:getContentSize().width, posY))
                    if index == 2 then
                        attLbAdd:setColor(G_ColorGreen)
                    end
                    
                    cell:addChild(attLbAdd)
                    posY = posY - 30
                end
            else
                local tipLb1 = self.attUpNoTb[index][1]
                tipLb1:setAnchorPoint(ccp(0, 1))
                tipLb1:setPosition(ccp(20, posY))
                tipLb1:setColor(G_ColorGreen)
                cell:addChild(tipLb1)
                
                posY = posY - tipLb1:getContentSize().height - 10
                local tipLb2 = self.attUpNoTb[index][2]
                tipLb2:setAnchorPoint(ccp(0, 1))
                tipLb2:setPosition(ccp(20, posY))
                cell:addChild(tipLb2)
            end
        else
            
            posY = self.skillHeight
            
            local line2 = CCSprite:createWithSpriteFrameName("superEquip_upgrade_line.png")
            line2:setScaleX((self.equipBgWidth - 20) / line2:getContentSize().width)
            line2:setAnchorPoint(ccp(0.5, 0.5))
            line2:setPosition(ccp(self.equipBgWidth / 2, posY))
            cell:addChild(line2)
            
            local skillTitleLb = GetTTFLabel(getlocal("superEquip_infoSkill"), self.fontSize + 2)
            skillTitleLb:setAnchorPoint(ccp(0.5, 0.5))
            skillTitleLb:setPosition(ccp(self.equipBgWidth / 2, posY - 25))
            cell:addChild(skillTitleLb)
            skillTitleLb:setColor(G_ColorYellowPro)
            
            posY = posY - 50
            -- 技能名称
            local strLb = self.skillTb[index][1]
            strLb:setAnchorPoint(ccp(0, 1))
            strLb:setPosition(ccp(30, posY))
            cell:addChild(strLb)
            strLb:setColor(G_ColorGreen)
            
            posY = posY - strLb:getContentSize().height - 10
            -- 技能描述
            strLb = self.skillTb[index][2]
            strLb:setAnchorPoint(ccp(0, 1))
            strLb:setPosition(ccp(30, posY))
            cell:addChild(strLb)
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

function superEquipUpgradeDialogNew:showGetEquip(equipId, lvToequipId, layerNum)

    local equipCfg = G_clone(self.equipCfg)
    local lvToEquipCfg = G_clone(self.lvToEquipCfg)

    self.parentDialog:close()
    self:close()
    
    local layer = CCLayer:create()
    layer:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    sceneGame:addChild(layer, layerNum)
    
    local equipIconPos = ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight - 250)
    
    local iconId = superEquipVoApi:getEquipIconId(lvToequipId)
    
    -- 文字大小
    local fontSize = 20
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        fontSize = 18
    end
    
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function ()end)
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    touchDialogBg:setAnchorPoint(ccp(0, 0))
    touchDialogBg:setContentSize(CCSizeMake(640, G_VisibleSizeHeight))
    touchDialogBg:setOpacity(200)
    touchDialogBg:setPosition(ccp(0, 0))
    layer:addChild(touchDialogBg)
    
    local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipUpgrade1.plist")
    particleS:setPositionType(kCCPositionTypeFree)
    particleS:setPosition(equipIconPos)
    layer:addChild(particleS, 5)
    local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipUpgrade2.plist")
    particleS:setScale(1.7)
    particleS:setPositionType(kCCPositionTypeFree)
    particleS:setPosition(equipIconPos)
    layer:addChild(particleS, 6)
    local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipUpgrade3.plist")
    particleS:setPositionType(kCCPositionTypeFree)
    particleS:setPosition(equipIconPos)
    layer:addChild(particleS, 7)
    
    local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
    titleBg:setPosition(layer:getContentSize().width / 2, layer:getContentSize().height - 80)
    layer:addChild(titleBg)
    
    local lb = GetTTFLabel(getlocal("superEquip_upgrade_success"), 32)
    lb:setPosition(getCenterPoint(titleBg))
    lb:setColor(G_ColorYellowPro)
    titleBg:addChild(lb, 8)
    
    local function callback31()
        local function nilFunc(...)
            -- body
        end
        local txtWidth = 200
        local skillHeight = 0
        local skillTb = {}
        local attUpHeight = 0
        local attUpNoTb = {}
        local h
        for i = 1, 2 do
            -- 技能名称
            local cfg
            if i == 1 then
                cfg = equipCfg
            else
                cfg = lvToEquipCfg
            end
            skillTb[i] = nil
            if cfg.skill then
                skillTb[i] = {}
                local str = superEquipVoApi:getEquipSkillNameById(cfg.skill[1], cfg.skill[2])
                str = str..":"
                local strLb = GetTTFLabelWrap(str, fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                skillTb[i][1] = strLb
                -- 技能描述
                str = superEquipVoApi:getEquipSkillDesById(cfg.skill[1], cfg.skill[2])
                local strDesLb = GetTTFLabelWrap(str, fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                skillTb[i][2] = strDesLb
                
                h = strLb:getContentSize().height + strDesLb:getContentSize().height + 10 -- 10是技能标题和描述之间高度
                
            else
                local skillnoLb = GetTTFLabelWrap(getlocal("superEquip_noSkill"), fontSize, CCSizeMake(400, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                skillTb[i] = skillnoLb
                h = skillnoLb:getContentSize().height
            end
            
            if h > skillHeight then
                skillHeight = h
            end
            
            attUpNoTb[i] = nil
            if SizeOfTable(cfg.attUp) > 0 then
                h = SizeOfTable(cfg.attUp) * 30
            else
                local tipLb1 = GetTTFLabelWrap(getlocal("superEquip_noAttTip1"), fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                local tipLb2 = GetTTFLabelWrap(getlocal("superEquip_noAttTip2"), fontSize, CCSizeMake(txtWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                attUpNoTb[i] = {}
                attUpNoTb[i][1] = tipLb1
                attUpNoTb[i][2] = tipLb2
                h = tipLb1:getContentSize().height + tipLb2:getContentSize().height + 10
            end
            if h > attUpHeight then
                attUpHeight = h
            end
        end
        
        skillHeight = skillHeight + 10 + 50 --  10 是文字最下面间隔高度，50是“装备技能”文字总高度
        attUpHeight = attUpHeight + 10 + 50
        local titleBg = LuaCCScale9Sprite:createWithSpriteFrameName("superEquip_upgrade_name_bg.png", CCRect(117, 20, 10, 10), nilFunc)
        titleBg:setContentSize(CCSizeMake(400, 70))
        
        local contentBgH = attUpHeight + titleBg:getContentSize().height + skillHeight
        local contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("superEquip_upgrade_bg.png", CCRect(174, 29, 1, 1), nilFunc)
        contentBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, contentBgH))--下部分（按钮）120 上部分（图标）400 layer:getContentSize().height - 120 - 400
        if contentBgH < layer:getContentSize().height - 550 then
            contentBg:setAnchorPoint(ccp(0.5, 1))
            contentBg:setPosition(layer:getContentSize().width / 2, layer:getContentSize().height - 430)
        else
            contentBg:setAnchorPoint(ccp(0.5, 0))
            contentBg:setPosition(layer:getContentSize().width / 2, 120)
        end
        layer:addChild(contentBg, 10)
        
        titleBg:setAnchorPoint(ccp(0.5, 1))
        titleBg:setPosition(contentBg:getContentSize().width / 2, contentBg:getContentSize().height)
        contentBg:addChild(titleBg, 9)
        
        -- 装备名称
        local nameStr = superEquipVoApi:getEquipName(iconId)
        if lvToEquipCfg and lvToEquipCfg.lv and lvToEquipCfg.lv > 0 then
            nameStr = nameStr.."+"..lvToEquipCfg.lv
        end
        local size = 25
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            size = 18
        end
        -- 装备名称
        local equipNameLb = GetTTFLabelWrap(nameStr, size, CCSizeMake(300, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentBottom)
        equipNameLb:setAnchorPoint(ccp(0.5, 0))
        equipNameLb:setPosition(ccp(titleBg:getContentSize().width / 2, 10))
        titleBg:addChild(equipNameLb)
        
        -- 装备品阶星级
        local colorNum = lvToEquipCfg.color
        if colorNum and colorNum > 0 then
            -- 变色
            if colorNum == 2 then
                equipNameLb:setColor(G_ColorEquipGreen)
            elseif colorNum == 3 then
                equipNameLb:setColor(G_ColorEquipBlue)
            elseif colorNum == 4 then
                equipNameLb:setColor(G_ColorEquipPurple)
            elseif colorNum == 5 then
                equipNameLb:setColor(G_ColorEquipOrange)
            end
            local px = titleBg:getContentSize().width
            for i = 1, colorNum do
                local starSize = 20 -- 星星大小
                local starSpace = 20
                local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
                starSp:setScale(starSize / starSp:getContentSize().width)
                px = titleBg:getContentSize().width / 2 - starSpace / 2 * (colorNum - 1) + starSpace * (i - 1)
                starSp:setPosition(ccp(px, titleBg:getContentSize().height - 20))
                titleBg:addChild(starSp)
            end
        end
        
        self.mvTb1 = {}
        local startX = contentBg:getContentSize().width / 2 - 20
        for i = 1, 3 do
            self.mvTb1[i] = {}
            local sp1 = CCSprite:createWithSpriteFrameName("superEquip_upgrade_name_arrow1.png")
            sp1:setAnchorPoint(ccp(0.5, 0.5))
            sp1:setPosition(startX + (i - 1) * 20, skillHeight)
            contentBg:addChild(sp1)
            self.mvTb1[i] = sp1
            if i == 1 then
                sp1:setOpacity(255)
            else
                sp1:setOpacity(50)
            end
        end
        self.actionSp1 = 0
        local function onActionEnd()
            self.actionSp1 = self.actionSp1 + 1
            if(self.actionSp1 > 3)then
                self.actionSp1 = 1
            end
            local fadeOut = CCFadeTo:create(0.2, 50)
            local delay = CCDelayTime:create(0.2)
            local callFunc = CCCallFunc:create(onActionEnd)
            local fadeIn = CCFadeTo:create(0.2, 255)
            local acArr = CCArray:create()
            acArr:addObject(fadeIn)
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            acArr:addObject(fadeOut)
            local seq = CCSequence:create(acArr)
            self.mvTb1[self.actionSp1]:runAction(seq)
        end
        onActionEnd()
        
        local startX = 0
        local attStartX = 0
        local posY
        for k = 1, 2 do
            startX = 50
            attStartX = startX + 50
            if k == 2 then
                startX = contentBg:getContentSize().width / 2 + 40
                attStartX = startX + 50
                equipCfg = lvToEquipCfg
            end
            posY = skillHeight + attUpHeight
            
            local attupTitleLb = GetTTFLabel(getlocal("superEquip_infoAttup"), fontSize + 2)
            attupTitleLb:setAnchorPoint(ccp(0, 0.5))
            attupTitleLb:setPosition(ccp(attStartX, posY - 25))--标题预留50
            contentBg:addChild(attupTitleLb)
            attupTitleLb:setColor(G_ColorYellowPro)
            
            posY = posY - 50--标题预留50
            -- 该等级的属性
            local effectTb = superEquipVoApi:getEquipAttUpForShow(equipCfg.attUp or {})
            if effectTb and SizeOfTable(effectTb) > 0 then
                posY = posY - 15
                for kk, vv in pairs(effectTb) do
                    local attNameLb = GetTTFLabel(getlocal("superEquip_attUp_"..vv[1]), fontSize)--getlocal(k)
                    attNameLb:setAnchorPoint(ccp(0, 0.5))
                    attNameLb:setPosition(ccp(attStartX, posY))
                    contentBg:addChild(attNameLb)
                    
                    local attLbAdd=GetTTFLabel(redEquipVoApi:getEffectValueStr(vv[1],vv[2]),fontSize)
                    attLbAdd:setAnchorPoint(ccp(0, 0.5))
                    attLbAdd:setPosition(ccp(attStartX + attNameLb:getContentSize().width, posY))
                    if k == 2 then
                        attLbAdd:setColor(G_ColorGreen)
                    end
                    
                    contentBg:addChild(attLbAdd)
                    posY = posY - 30
                end
            else
                local tipLb1 = attUpNoTb[k][1]
                tipLb1:setAnchorPoint(ccp(0, 1))
                tipLb1:setPosition(ccp(startX, posY))
                tipLb1:setColor(G_ColorGreen)
                contentBg:addChild(tipLb1)
                
                posY = posY - tipLb1:getContentSize().height - 10
                local tipLb2 = attUpNoTb[k][2]
                tipLb2:setAnchorPoint(ccp(0, 1))
                tipLb2:setPosition(ccp(startX, posY))
                contentBg:addChild(tipLb2)
            end
            
            posY = skillHeight
            local line2 = CCSprite:createWithSpriteFrameName("superEquip_upgrade_line.png")
            line2:setAnchorPoint(ccp(0.5, 0.5))
            if k == 1 then
                line2:setPosition(ccp(contentBg:getContentSize().width * 0.23, posY))
            else
                line2:setPosition(ccp(contentBg:getContentSize().width * 0.73, posY))
            end
            contentBg:addChild(line2)
            
            local skillTitleLb = GetTTFLabel(getlocal("superEquip_infoSkill"), fontSize + 2)
            skillTitleLb:setAnchorPoint(ccp(0, 0.5))
            skillTitleLb:setPosition(ccp(attStartX, posY - 25))
            contentBg:addChild(skillTitleLb)
            skillTitleLb:setColor(G_ColorYellowPro)
            
            posY = posY - 50
            
            -- 技能名称
            if equipCfg.skill then
                local strLb = skillTb[k][1]
                strLb:setAnchorPoint(ccp(0, 1))
                strLb:setPosition(ccp(startX, posY))
                contentBg:addChild(strLb)
                strLb:setColor(G_ColorGreen)
                
                posY = posY - strLb:getContentSize().height - 10
                -- 技能描述
                strLb = skillTb[k][2]
                strLb:setAnchorPoint(ccp(0, 1))
                strLb:setPosition(ccp(startX, posY))
                contentBg:addChild(strLb)
            else
                local skillnoLb = skillTb[k]
                skillnoLb:setAnchorPoint(ccp(0, 1))
                skillnoLb:setPosition(ccp(startX, posY))
                contentBg:addChild(skillnoLb)
            end
        end
        
        local function ok(...)
            if self.mvTb1 then
                for k, v in pairs(self.mvTb1) do
                    if v then
                        v:stopAllActions()
                    end
                    v = nil
                end
                self.mvTb1 = nil
            end
            self.actionSp1 = nil
            layer:removeAllChildrenWithCleanup(true)
            layer:removeFromParentAndCleanup(true)
        end
        
        local okItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", ok, nil, getlocal("fight_close"), 25)
        local okBtn = CCMenu:createWithItem(okItem)
        okBtn:setTouchPriority(-(layerNum) * 20 - 2)
        okBtn:setAnchorPoint(ccp(1, 0.5))
        okBtn:setPosition(ccp(G_VisibleSizeWidth / 2, 60))
        layer:addChild(okBtn, 11)
    end
    
    -- 装备的icon
    local mIcon = CCSprite:createWithSpriteFrameName("superEquip_icon_"..iconId..".png")
    if mIcon then
        mIcon:setScale(0)
        mIcon:setPosition(equipIconPos)
        layer:addChild(mIcon, 12)
        local ccScaleTo = CCScaleTo:create(0.6, 1.2)
        local callFunc3 = CCCallFuncN:create(callback31)
        local iconAcArr = CCArray:create()
        iconAcArr:addObject(ccScaleTo)
        iconAcArr:addObject(callFunc3)
        local seq = CCSequence:create(iconAcArr)
        mIcon:runAction(seq)
    end
end

function superEquipUpgradeDialogNew:doUserHandler()
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 93))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
end

function superEquipUpgradeDialogNew:dispose()
    if self.mvTb then
        for k, v in pairs(self.mvTb) do
            if v and v[1] and v[2] then
                v[1]:stopAllActions()
                v[2]:stopAllActions()
            end
            v = nil
        end
        self.mvTb = nil
    end
    
    self.actionSp = nil
    self.parentDialog = nil
    
    self.attUpHeight = nil
    self.attUpNoTb = nil
    
    self.skillHeight = nil
    self.skillTb = nil
    
    self.equipBgWidth = 295
    self.equipBgHeight = 530
    
    self.fontSize = nil
    
    self.equipId = nil
    self.equipCfg = nil
    self.lvToEquipCfg = nil
end

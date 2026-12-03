
-- 超级装备突破面板
superEquipBreakDialog = commonDialog:new()

function superEquipBreakDialog:new()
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
function superEquipBreakDialog:initEquipInfoSp(equipId, parent)
    self.parentDialog = parent
    local function nilFunc()
    end
    self.equipId = equipId
    self.equipCfg = superEquipVoApi:getEquipCfgById(equipId)
    
    local centerX = self.bgLayer:getContentSize().width / 2
    local centerY = self.bgLayer:getContentSize().height - 100 - self.equipBgHeight / 2
    
    -- 文字大小
    self.fontSize = 20
    if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
        self.fontSize = 18
    end
    
    local txtWidth = 255
    self.lvToEquipCfg = redEquipVoApi:getRedEquipCfgByOrange(equipId)
    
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
        
        local iconBg = LuaCCScale9Sprite:createWithSpriteFrameName("superEquip_upgrade_cell.png", CCRect(45, 46, 2, 2), nilFunc)
        iconBg:setContentSize(CCSizeMake(self.equipBgWidth, self.equipBgHeight))
        iconBg:setAnchorPoint(ccp(0.5, 0.5))
        
        local fontSize = 25
        if G_getCurChoseLanguage() ~= "cn" and G_getCurChoseLanguage() ~= "tw" then
            fontSize = 20
        end

        local isBreak = nil
        if k==2 then
            isBreak = true
        end
        local equipVo = {orangeKey=self.lvToEquipCfg.orangeKey}
        -- 装备的icon
        local icon = superEquipVoApi:getEquipIconNoBg(k==1 and self.equipId or self.lvToEquipCfg.redKey, fontSize,nil,nil,isBreak,equipVo)--CCSprite:createWithSpriteFrameName(iconName)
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
    
    local upCost = self.lvToEquipCfg.breakCost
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
        -- if self.equipCfg.lvTo == nil then
        --     smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("superEquip_maxLv"), 30)
        --     do return end
        -- end
        
        local function upgradeCallBack(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local upCostReward = FormatItem(self.lvToEquipCfg.breakCost)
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
                
                local refreshColor = {1, 0, 0, 0, 0,0}--刷新列表
                if self.equipCfg.color < 3 then
                    refreshColor[2] = 1
                else
                    refreshColor[self.equipCfg.color] = 1
                end
                eventDispatcher:dispatchEvent("superEquip.data.refresh", refreshColor)
                local reward = { se2={} }
                reward.se2[self.lvToEquipCfg.redKey] = 1
                reward = FormatItem(reward)
                self:showGetReward(reward,self.layerNum+1,6,sData.data.newRedEquipId)
                -- self:showGetEquip(self.equipId, self.equipCfg.lvTo, self.layerNum + 1)
            end
        end
        
        if isSuccessUpdate == false then
            local function upgradeByGemsFunc()
                local upCostReward = FormatItem(self.lvToEquipCfg.breakCost)
                local useGems = 0--所需要花费的钻石
                for k, v in pairs(upCostReward) do
                    local havePropNum = bagVoApi:getItemNumId(v.id)
                    if havePropNum < v.num then
                        useGems = useGems + (v.num - havePropNum) * propCfg[v.key].gemCost
                    end
                end
                if playerVoApi:getGems() >= useGems then
                    socketHelper:redEquipBreak(upgradeCallBack,self.equipId,useGems)
                else
                    GemsNotEnoughDialog(nil, nil, useGems - playerVoApi:getGems(), self.layerNum + 1, useGems)
                end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), upgradeByGemsFunc, getlocal("dialog_title_prompt"), getlocal("superEquip_upgrade_no_prop", {useGems}), nil, self.layerNum + 1)
        else
            socketHelper:redEquipBreak(upgradeCallBack,self.equipId,0)
        end
    end
    local upgradeItem = GetButtonItem("BtnOkSmall.png", "BtnOkSmall_Down.png", "BtnOkSmall_Down.png", onClickUpgrade, 2, getlocal("breakthrough"), 25)
    local upgradeBtn = CCMenu:createWithItem(upgradeItem)
    upgradeBtn:setPosition(ccp(self.bgLayer:getContentSize().width / 2, costY / 2 + 10))
    upgradeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(upgradeBtn)
end

function superEquipBreakDialog:eventHandlerContent(handler, fn, idx, cel, index)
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
        local showEquipCfg
        if index == 1 then
            showEquipCfg = self.equipCfg
        else
            showEquipCfg = self.lvToEquipCfg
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

function superEquipBreakDialog:showGetReward(item,layerNum,color,newRedEquipId)

    -- local redKey = self.lvToEquipCfg.redKey
    -- local orangeKey = self.lvToEquipCfg.orangeKey

    -- self.parentDialog:close()
    -- self:close()

    local layer = CCLayer:create()
    sceneGame:addChild(layer,layerNum)
    local function callback()
    end
    local sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName("black_bg_image.png",CCRect(5, 5, 1, 1),function ()end)
    sceneSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    sceneSp:setOpacity(0)
    sceneSp:setAnchorPoint(ccp(0,0))
    sceneSp:setPosition(ccp(0,0))
    sceneSp:setTouchPriority(-(layerNum-1)*20-1)
    layer:addChild(sceneSp)
    local function callback1()
        local particleS = CCParticleSystemQuad:create("public/superEquip/advance/superEquipAdvance1.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,10)
        local particleS = CCParticleSystemQuad:create("public/superEquip/advance/superEquipAdvance2.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,11)
    end

    local function callback4()
        local particleS = CCParticleSystemQuad:create("public/superEquip/advance/superEquipAdvance3.plist")
        particleS:setScale(2.5)
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,13)
    end

    local function callback2()
        local colorTb = { "white","green","blue","purple","yellow","red" }
        local particleS = CCParticleSystemQuad:create("public/superEquip/superEquipGet"..colorTb[color]..".plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
        layer:addChild(particleS,12)
    end
    -- 抽奖的亮晶晶特效
    local function showLotteryStarParticle(parent)
        if parent then
            -- 按钮点击加粒子特效
            -- local starParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryStarParticle.plist")
            -- starParticleS:setPosition(getCenterPoint(parent))
            -- starParticleS:setScale(1.5)
            -- parent:addChild(starParticleS,5)
        end
    end
    local callFunc1=CCCallFunc:create(callback1)
    local callFunc2=CCCallFunc:create(callback2)
    local delay=CCDelayTime:create(0.2)
    local delay2=CCDelayTime:create(0.5)
    local acArr=CCArray:create()
    local function callback3()
        local titleBg = CCSprite:createWithSpriteFrameName("attribute_title.png")
        titleBg:setPosition(layer:getContentSize().width/2,layer:getContentSize().height - 120)
        layer:addChild(titleBg)
        
        local promptStr = getlocal("superEquip_getNewEquipDesc")
        local fontSize = 32
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 25
        end
        local lb=GetTTFLabel(promptStr,G_t5)
        lb:setPosition(getCenterPoint(titleBg))
        titleBg:addChild(lb)
        local function callback31()
            local function ok( ... )
                layer:removeAllChildrenWithCleanup(true)                   
                layer:removeFromParentAndCleanup(true)
                self:close()
            end
            local okItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",ok,nil,getlocal("confirm"),25)
            local okBtn=CCMenu:createWithItem(okItem)
            okBtn:setTouchPriority(-(layerNum-1)*20-5)
            okBtn:setAnchorPoint(ccp(0.5,0.5))
            okBtn:setPosition(ccp(G_VisibleSizeWidth/2,150))
            layer:addChild(okBtn,11)
        end

        local posCfg = {{G_VisibleSizeWidth/2,G_VisibleSizeHeight-445}}
        item = item[1]
        
        if item~=nil then
            local function showItemInfo(tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                require "luascript/script/game/scene/gamedialog/superEquipDialog/superEquipInfoDialog"
                local smallDialog=superEquipInfoDialog:new()
                smallDialog:init(layerNum+1,newRedEquipId,4)
            end
            local mIcon = superEquipVoApi:getEquipIconNoBg(newRedEquipId,28,nil,showItemInfo)
            if mIcon then
                mIcon:setTouchPriority(-(layerNum-1)*20-5)
                mIcon:setScale(0)
                mIcon:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-445))
                layer:addChild(mIcon,15)
                -- 名称
                local nameLb = tolua.cast(mIcon:getChildByTag(1),"CCLabelTTF")
                if nameLb then
                    nameLb:setPosition(ccp(nameLb:getPositionX(), nameLb:getPositionY()-35))
                end
                -- 星星
                local starSp 
                for k=1,6 do
                    starSp = tolua.cast(mIcon:getChildByTag(10+k),"CCLabelTTF")
                    if starSp then
                        starSp:setPosition(ccp(starSp:getPositionX(),starSp:getPositionY()-25))
                    end
                end
                -- 动画
                local callback4=CCCallFunc:create(callback4)
                local ccScaleTo = CCScaleTo:create(0.3,1)
                local callFunc3=CCCallFuncN:create(callback31)
                local function addParticle(icon)
                    local tag = icon:getTag()
                    showLotteryStarParticle(icon)
                end
                local callFunParticle = CCCallFuncN:create(addParticle)
                local delayTime = CCDelayTime:create(0.5)
                local iconAcArr=CCArray:create()
                iconAcArr:addObject(callback4)
                iconAcArr:addObject(delayTime)
                iconAcArr:addObject(ccScaleTo)
                iconAcArr:addObject(callFunParticle)
                iconAcArr:addObject(callFunc3)
                local seq=CCSequence:create(iconAcArr)
                mIcon:runAction(seq)
            end
        end
    end
    
    local callFunc3=CCCallFunc:create(callback3)
    local delay = CCDelayTime:create(0.7)
    local opacityAc = CCFadeTo:create(0.7,150)
    acArr:addObject(callFunc1)
    acArr:addObject(delay2)
    acArr:addObject(opacityAc)
    acArr:addObject(callFunc2)
    acArr:addObject(callFunc3)
    local seq=CCSequence:create(acArr)
    sceneSp:runAction(seq)
end

function superEquipBreakDialog:doUserHandler()
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth - 20, G_VisibleSizeHeight - 93))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth / 2, 20))
end

function superEquipBreakDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function superEquipBreakDialog:dispose()

    G_displayAllCommonDialog()
    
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

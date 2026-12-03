
-- 军装信息小面板
armyUniformInfoSD = smallDialog:new()
function armyUniformInfoSD:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    nc.dialogWidth = 550
    nc.dialogHeight = G_getLS(620, 700)
    G_ap("public/armyUniform/armyUniformTechImages")
    
    return nc
end

function armyUniformInfoSD:dispose()
    G_rp("public/armyUniform/armyUniformTechImages")

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    
    if self.operateFlag == 1 then
        eventDispatcher:dispatchEvent("armyUniform.plan.refresh")
    elseif self.operateFlag == 2 then
        eventDispatcher:dispatchEvent("armyUniform.bag.refresh")
    end
    
    self = nil
    
end

function armyUniformInfoSD:init(layerNum, parent, uniformVo, paramTb)
    
    self.layerNum = layerNum
    self.parent = parent
    self.uniformVo = uniformVo
    -- showType: 1=仓库 2=穿戴 3=卸下 0=无按钮 4确定选择(博士科研活动用)
    self.showType = paramTb.showType
    self.hidePower = paramTb.hidePower -- 隐藏强度
    
    -- 有随机属性  拉长面板
    local showAttNum = armyUniformVoApi:getRandAttNumWithBuff(self.uniformVo.key)
    if self.uniformVo.randAtt then
        showAttNum = math.max(showAttNum, #self.uniformVo.randAtt)
    end
    if showAttNum > 0 then
        self.dialogHeight = self.dialogHeight + 60
        self.dialogHeight = self.dialogHeight + (35 * showAttNum)
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(268, 50, 1, 1),function()end)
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
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",close,nil,nil,nil)
    closeBtnItem:setAnchorPoint(ccp(0.5, 0.5))
    closeBtnItem:setPosition(self.dialogWidth - 30,self.dialogHeight - 23)
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self.closeBtn:setPosition(0,0)
    dialogBg:addChild(self.closeBtn)
    
    local titleLb = GetTTFLabel(getlocal("armyUniform_info"), G_t4)
    titleLb:setColor(ccc3(183, 247, 255))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 23))
    titleLb:setColor(G_ColorWhite)
    dialogBg:addChild(titleLb)

    G_addSp(dialogBg, ccp(self.dialogWidth*0.5, self.dialogHeight-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=0})
    
    self:initContent()
    
    if self.showType and self.showType > 0 then
        local operateMenu = CCMenu:create()
        operateMenu:setPosition(0, 0)
        operateMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
        self.bgLayer:addChild(operateMenu)
        
        -- 操作处理
        local function operateHandler(tag)
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function operateCallBack()
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("alliance_successfulOperation"), 28)
                if tag == 105 then
                    if self.parent then
                        self.parent:close()
                    end
                    self.operateFlag = 1
                    self:close()
                    
                elseif tag == 103 then
                    self.operateFlag = 1
                    self:close()
                end
            end
            if tag == 101 then -- 养成
                armyUniformVoApi:showDevelopDialog(self.layerNum + 1, self.uniformVo.id)
                self:close()
            elseif tag == 102 then -- 分解
                -- 锁定的不能分解
                if armyUniformVoApi:checkUniformLock(self.uniformVo) == true then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_decomposePrompt1"), 28)
                    do return end
                end
                -- 装备的不能分解
                if armyUniformVoApi:getEquipPlanList(self.uniformVo.id) then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_decomposePrompt2"), 28)
                    do return end
                end
                armyUniformVoApi:decomposeHandler(self.layerNum + 1, self.uniformVo.id, self)
                self:close()
            elseif tag == 103 then -- 卸下
                armyUniformVoApi:requestUniformEquip(operateCallBack, 2, self.uniformVo.id)
            elseif tag == 104 then -- 更换
                local params = {}
                params.partId = armyUniformVoApi:getUniformPartId(self.uniformVo)
                params.selectId = self.uniformVo.id
                params.selectOkCallBack = operateCallBack
                params.showType = 2
                armyUniformVoApi:showUniformSelectSD(self.layerNum + 1, self, params)
                self:close()
            elseif tag == 105 then -- 穿戴
                armyUniformVoApi:requestUniformEquip(operateCallBack, 1, self.uniformVo.id)
            elseif tag == 106 then -- 确定
                eventDispatcher:dispatchEvent("acBsky_select", {vo=self.uniformVo})
                self:close()
                if self.parent then
                    self.parent:close()
                end
            elseif tag == 107 then -- 泰晶聚能
                armyUniformVoApi:showUniformUpSD(self.layerNum + 1, self.parent, self.uniformVo)
                self:close()
            end
        end
        -- 改造
        local operateItem = GetButtonItem6("newUI_btn5.png", operateHandler, getlocal("armyUniform_develop"), G_getLS(20, 16))
        -- 分解
        local saleItem = GetButtonItem6("aum_info_smallBtn.png", operateHandler, getlocal("decompose"), G_getLS(19, 15), nil, nil, nil, nil, G_ColorBlack)
        -- 卸下
        local takeOffItem = GetButtonItem6("aum_info_smallBtn.png", operateHandler, getlocal("accessory_unware"), G_getLS(19, 15), nil, nil, nil, nil, G_ColorBlack)
        -- 更换
        local replaceItem = GetButtonItem6("aum_info_smallBtn.png", operateHandler, getlocal("alienArms_branchOperate2"), G_getLS(19, 15), nil, nil, nil, nil, G_ColorBlack)
        -- 穿戴
        local equipItem = GetButtonItem6("newUI_btn5.png", operateHandler, getlocal("armyUniform_equip"), G_getLS(20, 16))
        -- 确定
        local sureItem = GetButtonItem6("newUI_btn5.png", operateHandler, getlocal("confirm"), G_getLS(20, 16))
        -- 泰晶聚能
        local upItem = GetButtonItem6("newUI_btn4.png", operateHandler, getlocal("armyUniformUp_title"), G_getLS(20, 16))
        
        if self.showType == 1 then
            operateItem:setPosition(self.dialogWidth * 3 / 4 - 20, 50)
            operateMenu:addChild(operateItem)

            if armyUniformVoApi:checkUpOpen() == true then
                upItem:setPosition(self.dialogWidth / 4 + 20, 50)
                operateMenu:addChild(upItem)
            end
            
            saleItem:setPosition(self.dialogWidth - 65, self.dialogHeight-150)
            operateMenu:addChild(saleItem)
        elseif self.showType == 2 then
            equipItem:setPosition(self.dialogWidth / 2, 50)
            operateMenu:addChild(equipItem)
        elseif self.showType == 3 then
            operateItem:setPosition(self.dialogWidth * 3 / 4 - 20, 50)
            operateMenu:addChild(operateItem)
            
            replaceItem:setPosition(self.dialogWidth - 65, self.dialogHeight-130)
            operateMenu:addChild(replaceItem)
            
            takeOffItem:setPosition(self.dialogWidth - 65, self.dialogHeight-170)
            operateMenu:addChild(takeOffItem)

            if armyUniformVoApi:checkUpOpen() == true then
                upItem:setPosition(self.dialogWidth / 4 + 20, 50)
                operateMenu:addChild(upItem)
            end
        elseif self.showType == 4 then
            sureItem:setPosition(self.dialogWidth / 2, 50)
            operateMenu:addChild(sureItem)
        end
        
        operateItem:setTag(101)
        saleItem:setTag(102)
        takeOffItem:setTag(103)
        replaceItem:setTag(104)
        equipItem:setTag(105)
        sureItem:setTag(106)
        upItem:setTag(107)
    end
    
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

function armyUniformInfoSD:initContent()
    
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end
    
    self.contentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4, self.dialogHeight - (self.showType == 0 and 20 or 90) - 50))
    self.contentBg:setAnchorPoint(ccp(0.5, 1))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight - 50))
    self.contentBg:setOpacity(0)
    self.bgLayer:addChild(self.contentBg)
    
    local bgWidth = self.contentBg:getContentSize().width
    local bgHeight = self.contentBg:getContentSize().height
    
    local yDiff = 10
    
    local iconSp, iconBgSp = armyUniformVoApi:getIconSp(self.uniformVo, {bg = 1})
    iconSp:setAnchorPoint(ccp(0.5, 1))
    iconSp:setPosition(bgWidth / 2, bgHeight - 25)
    self.contentBg:addChild(iconSp)
    
    if self.showType ~= 0 then
        local lockSp = nil
        local function lockHandler()
            local function lockCallBack()
                self.uniformVo = armyUniformVoApi:getUniformVo(self.uniformVo.id)
                if self and self.bgLayer then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("armyUniform_lockPrompt" .. (self.uniformVo.isLock + 1)), 28)
                    local lockStatus = armyUniformVoApi:checkUniformLock(self.uniformVo)
                    local picName = armyUniformVoApi:getLockPic(lockStatus)
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
                    lockSp:setDisplayFrame(frame)
                    if iconBgSp then
                        local lockSmallSp = tolua.cast(iconBgSp:getChildByTag(33), "CCSprite")
                        if lockSmallSp then
                            lockSmallSp:setVisible(lockStatus)
                        end
                    end
                    if self.showType == 1 then
                        self.operateFlag = 2
                    elseif self.showType == 2 or self.showType == 3 then
                        self.operateFlag = 1
                    end
                end
            end
            armyUniformVoApi:requestUniformLock(lockCallBack, self.uniformVo)
        end
        lockSp = LuaCCSprite:createWithSpriteFrameName(armyUniformVoApi:getLockPic(armyUniformVoApi:checkUniformLock(self.uniformVo)), lockHandler)
        lockSp:setAnchorPoint(ccp(0, 0))
        lockSp:setPosition(iconSp:getPositionX() + iconBgSp:getContentSize().width / 2 + 10, iconSp:getPositionY() - iconSp:getContentSize().height / 2)
        lockSp:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
        self.contentBg:addChild(lockSp)
    end
    
    local uniformCfg = armyUniformVoApi:getUniformCfg(self.uniformVo.key)
    
    local nameLb = GetTTFLabelWrap(armyUniformVoApi:getUniformNameStr(self.uniformVo, true), G_getLS(20, 16), CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    nameLb:setAnchorPoint(ccp(0.5, 1))
    nameLb:setPosition(iconSp:getPositionX(), iconSp:getPositionY() - iconSp:getContentSize().height - yDiff)
    nameLb:setColor(G_AccessoryColorTb[uniformCfg.quality])
    self.contentBg:addChild(nameLb)
    
    local powerLb = GetTTFLabelWrap(getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(self.uniformVo)}), G_getLS(20, 16), CCSizeMake(nameLb:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
    powerLb:setAnchorPoint(ccp(0.5, 1))
    powerLb:setPosition(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - yDiff)
    if self.hidePower == true then
        powerLb:setVisible(false)
    end
    self.contentBg:addChild(powerLb)
    
    local attContentBg = LuaCCScale9Sprite:createWithSpriteFrameName("new_content_black.png", CCRect(9, 9, 2, 2), function()end)
    attContentBg:setContentSize(CCSize(bgWidth, powerLb:getPositionY() - powerLb:getContentSize().height - yDiff))
    attContentBg:setAnchorPoint(ccp(0.5, 1))
    attContentBg:setPosition(self.dialogWidth / 2, powerLb:getPositionY() - powerLb:getContentSize().height - yDiff)
    self.contentBg:addChild(attContentBg)
    
    -- 固定属性
    local fixAttTitleBg = CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
    fixAttTitleBg:setAnchorPoint(ccp(0.5, 1))
    fixAttTitleBg:setPosition(nameLb:getPositionX(), attContentBg:getContentSize().height)
    attContentBg:addChild(fixAttTitleBg,2)
    
    local fixAttTitleLb = GetTTFLabelWrap(getlocal("armyUniform_fixAtt"), G_getLS(20, 16), CCSizeMake(fixAttTitleBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    fixAttTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    fixAttTitleLb:setPosition(getCenterPoint(fixAttTitleBg))
    fixAttTitleBg:addChild(fixAttTitleLb)
    
    local fixAttNameStr, fixAttValueStr = armyUniformVoApi:getFixAttUp(self.uniformVo, true)
    local fixAttNameLb = GetTTFLabelWrap(fixAttNameStr, G_getLS(20, 16), CCSizeMake(250, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
    fixAttNameLb:setAnchorPoint(ccp(1, 1))
    fixAttNameLb:setPosition(nameLb:getPositionX() - 5, fixAttTitleBg:getPositionY() - fixAttTitleBg:getContentSize().height - yDiff)
    fixAttNameLb:setColor(G_AccessoryColorTb[uniformCfg.quality])
    attContentBg:addChild(fixAttNameLb,2)
    
    local fixAttValueLb = GetTTFLabelWrap(fixAttValueStr, G_getLS(20, 16), CCSizeMake(120, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
    fixAttValueLb:setAnchorPoint(ccp(0, 0.5))
    fixAttValueLb:setPosition(fixAttNameLb:getPositionX() + 20, fixAttNameLb:getPositionY() - fixAttNameLb:getContentSize().height / 2)
    fixAttValueLb:setColor(G_AccessoryColorTb[uniformCfg.quality])
    attContentBg:addChild(fixAttValueLb,2)

    local randPosY = fixAttNameLb:getPositionY() - fixAttNameLb:getContentSize().height - yDiff

    if armyUniformVoApi:checkUpOpen() == true then
        local curWarAttTb = armyUniformVoApi:getUpWarLvAttTb(self.uniformVo)
        for k, v in pairs(curWarAttTb) do
            local attNameLb = G_addWrapLb(attContentBg, ccp(G_getPx(fixAttNameLb), randPosY), v.name, G_getLS(20, 16), 250, {anchorCcp=ccp(1,1),lbType="right",lbTypeV="top", childNum=2, fColor=G_AccessoryColorTb[uniformCfg.quality]})
            G_addWrapLb(attContentBg, ccp(G_getPx(attNameLb)+20, G_getPy(attNameLb)-G_getH(fixAttNameLb)/2), "+"..v.valueStr, G_getLS(20, 16), 120, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=2, fColor=G_AccessoryColorTb[uniformCfg.quality]})
            
            local studySp = G_addSp(attContentBg, ccp(5, randPosY), "aum_info_blueBg.png", {anchorCcp=ccp(0, 1), childNum=4})
            G_addWrapLb(studySp, ccp(5, G_getH(studySp)/2), getlocal("armyUniformUp_flag"), G_getLS(20, 16), 70, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=1})
            
            randPosY = attNameLb:getPositionY() - attNameLb:getContentSize().height - yDiff     
        end
    end
    
    G_addScale9Sp(attContentBg, G_getP(fixAttTitleBg), "newUI_bkg6.png", CCRect(9,9,2,2), CCSizeMake(bgWidth-10, G_getPy(fixAttTitleBg)-randPosY-3), {anchorCcp=ccp(0.5, 1), chilNum=0} )
    -- 随机属性
    if armyUniformVoApi:checkHasRandomAtt(self.uniformVo) > 0 then
        local oldRandPosY=randPosY
        local randAttTitleBg = CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
        randAttTitleBg:setAnchorPoint(ccp(0.5, 1))
        randAttTitleBg:setPosition(fixAttTitleBg:getPositionX(), randPosY)
        attContentBg:addChild(randAttTitleBg,2)
        
        local randAttTitleLb = GetTTFLabelWrap(getlocal("armyUniform_randAtt"), G_getLS(20, 16), CCSizeMake(randAttTitleBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
        randAttTitleLb:setAnchorPoint(ccp(0.5, 0.5))
        randAttTitleLb:setPosition(getCenterPoint(randAttTitleBg))
        randAttTitleBg:addChild(randAttTitleLb)
        
        randPosY = randAttTitleBg:getPositionY() - randAttTitleBg:getContentSize().height - yDiff
        
        local techActiveFlag = armyUniformTechVoApi:isUnlock() -- 军装制作技术属性的激活状态
        local attNum = armyUniformVoApi:getRandAttNumWithBuff(self.uniformVo.key)
        if self.uniformVo.randAtt then
            attNum = math.max(attNum, #self.uniformVo.randAtt) -- 随机属性的总条数
            
            local function addTechFlag(pos, parent) -- 加个军装制作技术的标识
                local studySp = G_addSp(parent, pos, "aumTech_studyBg.png", {anchorCcp=ccp(0, 1), childNum=4})
                G_addWrapLb(studySp, ccp(5, G_getH(studySp)/2), getlocal("startResearch"), G_getLS(20, 16), 70, {anchorCcp=ccp(0, 0.5),lbType="left", fColor=ccc3(254, 224, 171)})
            end

            for k = 1, attNum do
                if self.uniformVo.randAtt[k] then
                    local att = self.uniformVo.randAtt[k]
                    local randAttNameStr, randAttValueStr = armyUniformVoApi:getRandAttUp(att[1], att[2], true, self.uniformVo)
                    local randAttNameLb = GetTTFLabelWrap(randAttNameStr, G_getLS(20, 16), CCSizeMake(fixAttNameLb:getContentSize().width, 0), kCCTextAlignmentRight, kCCVerticalTextAlignmentTop)
                    randAttNameLb:setAnchorPoint(ccp(1, 1))
                    randAttNameLb:setPosition(fixAttNameLb:getPositionX(), randPosY)
                    randAttNameLb:setColor(armyUniformVoApi:getRandAttColor(att[1]))
                    attContentBg:addChild(randAttNameLb,2)
                    
                    local randAttValueLb = GetTTFLabelWrap(randAttValueStr, G_getLS(20, 16), CCSizeMake(fixAttValueLb:getContentSize().width, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                    randAttValueLb:setAnchorPoint(ccp(0, 0.5))
                    randAttValueLb:setPosition(randAttNameLb:getPositionX() + 20, randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height / 2)
                    randAttValueLb:setColor(armyUniformVoApi:getRandAttColor(att[1]))
                    attContentBg:addChild(randAttValueLb,2)
                    
                    local markSp = armyUniformVoApi:getRandAttMarkSp(uniformCfg.position, att[1], att[2])
                    if markSp then
                        markSp:setAnchorPoint(ccp(0, 0.5))
                        markSp:setPosition(randAttValueLb:getPositionX() + randAttValueLb:getContentSize().width + 10, randAttValueLb:getPositionY())
                        attContentBg:addChild(markSp, 2)
                    end
                    if k == 5 then
                        addTechFlag(ccp(5, randPosY), attContentBg)
                        if techActiveFlag == false then
                            local lbW = G_getW(randAttNameLb) + G_getW(randAttValueLb) + 20
                            self:addLockDesc(attContentBg, ccp(randAttNameLb:getPositionX()-G_getW(randAttNameLb)+lbW/2, randAttNameLb:getPositionY()-G_getH(randAttNameLb)/2), lbW, G_getH(randAttNameLb)+2, 3)
                        end
                    end
                    randPosY = randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height - yDiff
                else -- 空属性
                    local emptyLb = G_addWrapLb(attContentBg, ccp(bgWidth/2, randPosY), getlocal("armyUniform_attNull"), G_getLS(20, 16), 400, {anchorCcp=ccp(0.5, 1),lbType="center", childNum=2})
                    if k == 5 then
                        addTechFlag(ccp(5, randPosY), attContentBg)
                        if techActiveFlag == false then
                            self:addLockDesc(attContentBg, ccp(bgWidth/2, emptyLb:getPositionY()-G_getH(emptyLb)/2), G_getW(emptyLb), G_getH(emptyLb)+2, 3)
                        end
                    end
                    randPosY = emptyLb:getPositionY() - emptyLb:getContentSize().height - yDiff
                end
            end
        else
            for k = 1, attNum do
                local randAttNameLb = GetTTFLabelWrap(getlocal("armyUniform_randAttUnkown"), G_getLS(20, 16), CCSizeMake(400, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentTop)
                randAttNameLb:setAnchorPoint(ccp(0.5, 1))
                randAttNameLb:setPosition(bgWidth / 2, randPosY)
                attContentBg:addChild(randAttNameLb)

                if techActiveFlag == false and k == 5 then
                    self:addLockDesc(attContentBg, ccp(bgWidth/2, randAttNameLb:getPositionY()-G_getH(randAttNameLb)/2), G_getW(randAttNameLb), G_getH(randAttNameLb)+2, 3)
                end

                randPosY = randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height - yDiff
            end
        end

        G_addScale9Sp(attContentBg, G_getP(randAttTitleBg), "newUI_bkg6.png", CCRect(9,9,2,2), CCSizeMake(bgWidth-10, oldRandPosY-randPosY-3), {anchorCcp=ccp(0.5, 1), chilNum=0} )
    end
    
    -- 套装属性
    local oldRandPosY=randPosY
    local suitAttTitleBg = CCSprite:createWithSpriteFrameName("newUI_titleBkg3.png")
    suitAttTitleBg:setAnchorPoint(ccp(0.5, 1))
    suitAttTitleBg:setPosition(nameLb:getPositionX(), randPosY)
    attContentBg:addChild(suitAttTitleBg,2)
    
    local suitAttTitleLb = GetTTFLabelWrap(getlocal("armyUniform_suitAtt"), G_getLS(20, 16), CCSizeMake(suitAttTitleBg:getContentSize().width, 0), kCCTextAlignmentCenter, kCCVerticalTextAlignmentCenter)
    suitAttTitleLb:setAnchorPoint(ccp(0.5, 0.5))
    suitAttTitleLb:setPosition(getCenterPoint(suitAttTitleBg))
    suitAttTitleBg:addChild(suitAttTitleLb)
    
    randPosY = randPosY - suitAttTitleBg:getContentSize().height - yDiff

    local suitDescList, cellH = self:getSuitEffList(uniformCfg.suitType, bgWidth)
    self:showNewSuitEff(attContentBg, 10, oldRandPosY-45, suitDescList, cellH, bgWidth) -- 套装效果重新排版
    
    -- 军装制作技术增加的7件套技能效果
    G_addScale9Sp(attContentBg, G_getP(suitAttTitleBg), "newUI_bkg6.png", CCRect(9,9,2,2), CCSizeMake(bgWidth-10, oldRandPosY-3), {anchorCcp=ccp(0.5, 1), chilNum=0} )
end

-- 军装制作技术效果没激活的遮罩
function armyUniformInfoSD:addLockDesc(parent, pos, bgW, bgH, zOrder)
    local lockBg = G_addScale9Sp(parent, pos, "aumTech_lockBg.png", CCRect(140,17,2,2), CCSizeMake(bgW, math.max(35, bgH)), {anchorCcp=ccp(0.5, 0.5), childNum=zOrder})

    local lockNode = CCNode:create()
    lockNode:setAnchorPoint(ccp(0.5, 0.5))
    lockNode:setPosition(getCenterPoint(lockBg))
    lockBg:addChild(lockNode)
    
    local nodeWidth = 0
    local iconLock = G_addSp(lockNode, ccp(0, 0), "aumTech_iconLock.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    nodeWidth = nodeWidth + G_getW(iconLock)

    local lockDescLb = G_addLb(lockNode, ccp(nodeWidth, 0), getlocal("auProduct_lb_needActive"), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=ccc3(148, 153, 153)})
    -- G_addWrapLb(lockNode, ccp(nodeWidth, 0), getlocal("auProduct_lb_needActive"), G_getLS(20, 16), bgW-nodeWidth-5, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=1})
    nodeWidth = nodeWidth + G_getW(lockDescLb)

    lockNode:setContentSize(CCSizeMake(nodeWidth, 1))
end

-- 套装效果的描述信息
function armyUniformInfoSD:getSuitEffList(suitType, bgWidth)
    local descList = {}
    local cellH = 0
    local uniformCfg = armyUniformVoApi:getUniformCfg(self.uniformVo.key)
    -- 军装制作技术技能信息
    local skillData = armyUniformTechVoApi:getSkillData("b2")
    local bCfg = skillData.cfg
    local curUnlcokNum = armyUniformTechVoApi:getUnlockTotalNum()

    local titleLbX = 80
    local lbWidth = bgWidth - titleLbX - 30

    -- 常规的几个套装效果
    local suitCfg = armyUniformVoApi:getSuitCfg(suitType)
    for k, v in pairs(suitCfg) do
        local showSuitQuality, showSuitColor, activeFlag, qualityIdx = armyUniformVoApi:checkSuitIdxActive(self.uniformVo, k)

        if k == 4 and uniformCfg.quality >= 3 then
            showSuitQuality = showSuitQuality > 0 and qualityIdx or 3
        else
            showSuitQuality = showSuitQuality > 0 and showSuitQuality or 1
        end

        local nameStr, valueStr = armyUniformVoApi:getSuitAtt(suitType, k, showSuitQuality, true)

        if k == 4 and armyUniformTechVoApi:checkSwitchOpen() == false then
            nameStr = nil
        end

        if nameStr then
            local suitDescStr = armyUniformVoApi:formatSuitStr(k, nameStr, valueStr)
            local descLb = GetTTFLabelWrap(suitDescStr, G_getLS(20, 16), CCSizeMake(lbWidth, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
            cellH = cellH + G_getH(descLb) + 10

            if k == 4 then -- 军装制作技术携带的套装效果
                if skillData.unlock == false or activeFlag == false then -- 没激活7件套效果
                    showSuitColor = ccc3(133, 133, 133)
                end
            end
    
            table.insert(descList, {suitDescStr, showSuitColor})
        end
    end
    return descList, cellH
end

-- 套装效果展示
function armyUniformInfoSD:showNewSuitEff(parent, tvY, tvH, suitList, cellHeight,cellWidth)
    local function tvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return  CCSizeMake(cellWidth,cellHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            local titleLbX = 80
            local lbW = cellWidth - titleLbX - 30

            local lbY = cellHeight
            for k, v in pairs(suitList) do

                local suitStr = v[1]
                local showSuitColor = v[2]
                
                local attDescLb = G_addWrapLb(cell, ccp(titleLbX, lbY), suitStr, G_getLS(20, 16), lbW, {anchorCcp=ccp(0, 1),lbType="left", childNum=2})
                if showSuitColor then
                    attDescLb:setColor(showSuitColor)
                end

                if k == 4 then -- 军装制作技术的一个特殊标识
                    local studySp = G_addSp(cell, ccp(5, lbY), "aumTech_studyBg.png", {anchorCcp=ccp(0, 1), childNum=1})
                    G_addWrapLb(studySp, ccp(5, G_getH(studySp)/2), getlocal("startResearch"), G_getLS(20, 16), 70, {anchorCcp=ccp(0, 0.5),lbType="left", fColor=ccc3(254, 224, 171)})

                    -- 军装制作技术效果没激活
                    if armyUniformTechVoApi:isUnlock() == false then
                        self:addLockDesc(cell, ccp(titleLbX+lbW/2, lbY-G_getH(attDescLb)/2), lbW, G_getH(attDescLb)+2, 4)
                    end
                end

                lbY = lbY - G_getH(attDescLb) - 10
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
    local hd1= LuaEventHandler:createHandler(tvCallBack)
    local tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(cellWidth, tvH),nil)
    tv:setPosition(ccp(0, tvY))
    tv:setMaxDisToBottomOrTop(80)
    tv:setTableViewTouchPriority(-(self.layerNum-1)*20-7)
    parent:addChild(tv, 3)

    -- 一个底图
    local descBg = G_addScale9Sp(parent, ccp(cellWidth/2, tvY-5), "BlackAlphaBg.png",CCRect(10,10,1,1), CCSizeMake(cellWidth-10, tvH+10), {anchorCcp=ccp(0.5, 0), chilNum=2, opacity=80})
end

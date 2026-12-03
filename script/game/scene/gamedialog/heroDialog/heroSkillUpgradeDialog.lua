-- 将领技能升级
heroSkillUpgradeDialog = smallDialog:new()

function heroSkillUpgradeDialog:new()
    local nc = {
        bgLayer = nil, --背景sprite
        dialogLayer, --对话框层
        bgSize,
        isTouch,
        isUseAmi,
        refreshData = {}, --需要刷新的数据
        message,
        isSizeAmi,
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function heroSkillUpgradeDialog:init(vo, skillId, layerNum, parent, tag)
    self.layerNum = layerNum
    self.isTouch = false
    self.isUseAmi = true
    self.heroVo = vo
    self.parent = parent
    local lv, value, isMax, skillLv = heroVoApi:getHeroSkillLvAndValue(vo.hid, skillId, vo.productOrder,nil,nil,nil,parent.isDisplay == true and self.heroVo or nil)
    
    local isOther=isMax==true or tag>vo.productOrder
    local function touchHander()
        
    end
    local ifAwaken = false
    if vo.skill[skillId] == nil then
        local awakenSkill = equipCfg[vo.hid]["e1"].awaken.skill
        skillId = awakenSkill[skillId]
        ifAwaken = true
    end
    
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(266, 60, 2, 1), touchHander)
    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(540, isOther and 380 or 550)
    if G_checkIsSameString(skillId, "s453") or G_checkIsSameString(skillId, "s953") then
        self.bgSize.height = self.bgSize.height + 65
    end
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))

    G_addSp(self.bgLayer, ccp(self.bgSize.width*0.5, self.bgSize.height-50), "newUI_bkg10.png", {anchorCcp=ccp(0.5,1), childNum=1})

    local function touchLuaSpr()
        
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    
    local function close()
        PlayEffect(audioCfg.mouseClick)
        if closeCallBack then
            closeCallBack()
        end
        
        return self:close()
    end
    local closeBtnItem = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", close, nil, nil, nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0, 0))
    
    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(layerNum - 1) * 20 - 4)
    self.closeBtn:setPosition(ccp(self.bgSize.width - closeBtnItem:getContentSize().width-12, self.bgSize.height - closeBtnItem:getContentSize().height-10))
    self.bgLayer:addChild(self.closeBtn)


    self.titleLb=GetTTFLabel(getlocal("heroSkillUpdate"),22)
    self.titleLb:setAnchorPoint(ccp(0.5,0.5))
    self.titleLb:setPosition(ccp(self.bgSize.width/2,self.bgSize.height-23))
    self.bgLayer:addChild(self.titleLb)
    
    local iconStr, addStr = heroVoApi:getSkillIconBySid(skillId)
    local icon = CCSprite:createWithSpriteFrameName(iconStr)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(ccp(25, self.bgLayer:getContentSize().height - 130))
    self.bgLayer:addChild(icon,3)
    icon:setScale(100 / icon:getContentSize().width)
    if addStr ~= nil then
        local addIcon = CCSprite:createWithSpriteFrameName(addStr)
        addIcon:setAnchorPoint(ccp(1, 0))
        addIcon:setPosition(ccp(icon:getContentSize().width - 2, 2))
        icon:addChild(addIcon)
    end
    local skillName = getlocal(heroSkillCfg[skillId].name)
    
    -- local lvStr = getlocal("buffLv", {lv})
    local buffNameHighPos = self.bgLayer:getContentSize().height - 92
    
    local lbPosX = icon:getPositionX() + 100 + 25
    local color=G_ColorWhite
    if skillLv then
        color=heroVoApi:getSkillColorByLv(skillLv)
    end
    -- G_addLb(self.bgLayer, ccp(70, buffNameHighPos-110), lv, G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), fColor=color})

    local lbStartPosY = G_getPy(icon) + G_getH(icon) * icon:getScale() / 2 + 5
    local lbTB = {
        {str = skillName, size = G_t5, pos = {lbPosX, lbStartPosY}, aPos = {0, 1}, color=color},
        {str = lv, size = G_t5, pos = {lbPosX, lbStartPosY-35}, aPos = {0, 1}, },
    }
    for k, v in pairs(lbTB) do
        local strLb = GetTTFLabelWrap(v.str, v.size, CCSizeMake(330, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
        if v.aPos then
            strLb:setAnchorPoint(ccp(v.aPos[1], v.aPos[2]))
        end
        if v.color then
            strLb:setColor(v.color)
        end
        if v.tag then
            strLb:setTag(v.tag)
        end
        strLb:setPosition(ccp(v.pos[1], v.pos[2]))
        self.bgLayer:addChild(strLb,3)
    end

    local attName1,attValue1 = heroVoApi:getSkillAttNameAndValue(skillId, vo.skill[skillId])
    local attName2,attValue2 = heroVoApi:getSkillAttNameAndValue(skillId, vo.skill[skillId] + 1)
    local lbPosY = buffNameHighPos - 180

    local function addBuffLabel(nameStr, valueStr1, valueStr2, posY)
        local str=nameStr..valueStr1..(isMax==true and "" or " -> "..valueStr2)
        G_addWrapLb(self.bgLayer, ccp(5,posY), str, G_getLS(20,16), self.bgSize.width-10,{anchorCcp=ccp(0,0.5),lbType="center", fColor=G_ColorEquipGreen,lbTypeV="top"})
    end

    local parTb={}
    if type(attName1) == "table" then
        for k, v in pairs(attName1) do
            addBuffLabel(v, attValue1[k], attValue2[k], lbPosY)
            lbPosY = lbPosY - 33
            if string.find(attValue1[k],"%%")~=nil then
                attValue1[k]=attValue1[k].."%"
            end
            table.insert(parTb, attValue1[k])
        end
    else
        addBuffLabel(attName1, attValue1, attValue2, lbPosY)
        if string.find(attValue1,"%%")~=nil then
            attValue1=attValue1.."%"
        end
        table.insert(parTb, attValue1)
    end

    local skillDesc = getlocal(heroSkillCfg[skillId].des, parTb)
    G_addWrapLb(self.bgLayer, ccp(lbPosX,lbStartPosY-70), skillDesc, G_getLS(20,16), 360,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})


    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    if isOther==true then
        if tag>vo.productOrder then
            G_addLb(self.bgLayer, ccp(dialogBg:getContentSize().width / 2, 40), getlocal("starUnlock",{tag}), G_getLS(22,18), {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorRed})
        elseif isMax==true then
            G_addLb(self.bgLayer, ccp(dialogBg:getContentSize().width / 2, 40), getlocal("alliance_lvmax"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
        end
        do return end
    end
    
    local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg9.png", CCRect(9, 9, 2, 2), function()end)
    backSprie:setContentSize(CCSizeMake(dialogBg:getContentSize().width - 4, 150))
    backSprie:setPosition(ccp(dialogBg:getContentSize().width / 2, 180))
    backSprie:setIsSallow(false)
    backSprie:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    dialogBg:addChild(backSprie,3)

    local titleBkg=G_addSp(backSprie, ccp(G_getW(backSprie)*0.5, G_getH(backSprie)), "newUI_titleBkg3.png", {anchorCcp=ccp(0.5,1), childNum=2})
    
    local titleSize = G_t9
    local titleLb = GetTTFLabel(getlocal("aiTroops_lb51"), G_getLS(20, 16))
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    titleLb:setPosition(G_getC(titleBkg))
    titleBkg:addChild(titleLb, 2)
    
    local tb, isSuccessUpdate, propsTb = heroVoApi:getSkillNeedPropIconBySid(skillId, self.heroVo.skill[skillId], self.layerNum + 1, -15)
    for i = 1, SizeOfTable(tb) do
        local icon = tb[i]
        icon:setAnchorPoint(ccp(0, 0))
        icon:setScale(80/G_getW(icon))
        icon:setPosition(40 + (icon:getContentSize().width + 20) * (i - 1), 28)
        icon:setTouchPriority(-(layerNum - 1) * 20 - 2)
        backSprie:addChild(icon, 2)
    end
    
    
    
    local function callBack()
        
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        
        if isSuccessUpdate == false then
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("noEnoughSkill"), 30)
            do
                return
            end
        end
        
        local function callback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("newGetSkillUpdateSuccess"), 30)
                for k, v in pairs(propsTb) do
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(k)), v)
                end
                
                self:close()
            end
        end
        
        socketHelper:heroUpgradeskill(self.heroVo.hid, skillId, callback)
    end
    
    local okItem = GetButtonItem("newUI_btn6.png", "newUI_btn6.png", "newUI_btn6.png", callBack, nil, getlocal("upgradeBuild"), 22)
    local okBtn = CCMenu:createWithItem(okItem)
    okBtn:setTouchPriority(-(layerNum - 1) * 20 - 2)
    --okBtn:setAnchorPoint(ccp(1,0.5))
    okBtn:setPosition(ccp(dialogBg:getContentSize().width / 2, 60))
    dialogBg:addChild(okBtn)
    
end

function heroSkillUpgradeDialog:dispose()
    self.parent:refresh()
    self.expandIdx = nil
end

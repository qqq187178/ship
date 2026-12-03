
-- 秘宝修复小界面
relicGradeUpSD=newSmallDialog:new()

function relicGradeUpSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.rewardPropItem = nil -- 最后一次修复后，转化的道具数量
    nc.operateFlag = nil

    return nc
end

function relicGradeUpSD:initOtherParams(params)
    if params and params.relicKey then
        self.relicKey = params.relicKey
    end
end

function relicGradeUpSD:disposeOther()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("relic.main.refresh",{towerFlag=true})
    end
end

function relicGradeUpSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local topBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-50), "relic_infoBkg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    local relicSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-200), relicVoApi:getRelicPic(self.relicKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    self.relicNameLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-335), relicVoApi:getRelicNameStr(self.relicKey).."+"..relicVoApi:getRelicGrade(self.relicKey), G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", isBold=true, fColor=relicVoApi:getRelicColor(self.relicKey)})

    self.gradeLvLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, G_getPy(self.relicNameLb)-G_getH(self.relicNameLb)/2-(G_isIOS()==true and 0 or -5)), G_LV()..relicVoApi:getRelicLevel(self.relicKey), G_getLS(22,20), 450, {anchorCcp=ccp(0.5, 1),childNum=1, lbType="center", lbTypeV="top",})

    self:refreshUpInfo()
end

function relicGradeUpSD:refreshInfo()
    if G_isNull(self.gradeLvLb) == false then
        self.gradeLvLb:setString(G_LV()..relicVoApi:getRelicLevel(self.relicKey))

        if G_isNull(self.relicNameLb) == false then
            self.relicNameLb:setString(relicVoApi:getRelicNameStr(self.relicKey).."+"..relicVoApi:getRelicGrade(self.relicKey))
        end

        self:refreshUpInfo()
    end
end

function relicGradeUpSD:refreshUpInfo()

    if G_isNull(self.infoLayer) == false then
        self.infoLayer:removeFromParentAndCleanup(true)
        self.infoLayer = nil
    end

    self.infoLayer = CCLayer:create()
    self.infoLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
    self.infoLayer:setPosition(0,0)
    self.bgLayer:addChild(self.infoLayer, 1)

    local rowHeight = 40
    local attBgHeight = 30 + (4 + 1) * rowHeight
    
    local attBgSp = G_addScale9Sp(self.infoLayer, ccp(self.dialogWidth/2,self.dialogHeight-375), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(self.dialogWidth-16, attBgHeight), {anchorCcp=ccp(0.5,1), childNum=1})
    
    local titleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2,G_getH(attBgSp)), "relic_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("nbSkill_upgradeEffectStr"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})

    local lvWordLb = G_addWrapLb(attBgSp, ccp(G_getLS(50,20),G_getH(attBgSp)-50), getlocal("relic_gradeLv"), G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center"})

    local curGrade = relicVoApi:getRelicGrade(self.relicKey)
    local isMaxFlag = relicVoApi:checkGradeIsMax(self.relicKey)
    local nextGrade = isMaxFlag == true and curGrade or curGrade + 1
    local curMaxLv = relicVoApi:getMaxLevelByGrade(self.relicKey, curGrade)
    local nextMaxLv = isMaxFlag == true and curMaxLv or relicVoApi:getMaxLevelByGrade(self.relicKey, nextGrade)
    local attPosX = isMaxFlag == true and 420 or 360

    local curLvLb = G_addWrapLb(attBgSp, ccp(attPosX,G_getPy(lvWordLb)), G_LV()..curGrade, G_getLS(20,16), 90, {anchorCcp=ccp(1, 0.5), childNum=2, lbType="right", lbTypeV="center"})

    if isMaxFlag == true then
        curLvLb:setColor(G_ColorEquipGreen)

        local maxBgSp = G_addSp(attBgSp, ccp(G_getPx(curLvLb)+50,G_getPy(curLvLb)), "relic_maxBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

        G_addWrapLb(maxBgSp, getCenterPoint(maxBgSp), getlocal("donatePointMax"), G_getLS(20,16), G_getW(maxBgSp), {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})
    else
        local lvArrowSp = G_addSp(attBgSp, ccp(G_getPx(curLvLb)+30,G_getPy(curLvLb)), "newUI_arrow5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

        G_addWrapLb(attBgSp, ccp(G_getPx(lvArrowSp)+30,G_getPy(curLvLb)), G_LV()..nextGrade, G_getLS(20,16), 90, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center", fColor=G_ColorEquipGreen})
    end

    local posY = G_getPy(lvWordLb) - rowHeight
    local curMaxLvAttTb = relicVoApi:getRelicOwnAtt(self.relicKey, curMaxLv)
    local nextMaxLvAttTb = isMaxFlag == true and curMaxLvAttTb or relicVoApi:getRelicOwnAtt(self.relicKey, nextMaxLv)
    for k, v in pairs(curMaxLvAttTb) do

        local nameLb = G_addWrapLb(attBgSp, ccp(G_getPx(lvWordLb),posY), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center"})

        local curValueLb = G_addWrapLb(attBgSp, ccp(G_getPx(curLvLb),G_getPy(nameLb)), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 4), G_getLS(20,16), 90, {anchorCcp=ccp(1, 0.5), childNum=2, lbType="right", lbTypeV="center"})

        if isMaxFlag == true then
            curValueLb:setColor(G_ColorEquipGreen)

            local maxBgSp = G_addSp(attBgSp, ccp(G_getPx(curValueLb)+50,G_getPy(curValueLb)), "relic_maxBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

            G_addWrapLb(maxBgSp, getCenterPoint(maxBgSp), getlocal("donatePointMax"), G_getLS(20,16), G_getW(maxBgSp), {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})
        else
            local arrowSp = G_addSp(attBgSp, ccp(G_getPx(curValueLb)+30,G_getPy(curValueLb)), "newUI_arrow5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

            local nextValueLb = G_addWrapLb(attBgSp, ccp(G_getPx(arrowSp)+30,G_getPy(arrowSp)), redEquipVoApi:getEffectValueStr(nextMaxLvAttTb[k][1], nextMaxLvAttTb[k][2], nil, nil, 4), G_getLS(20,16), 90, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center", fColor=G_ColorEquipGreen})
        end

        if k % 2 == 1 then
            G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,G_getPy(nameLb)), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(attBgSp), rowHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
        end

        posY = G_getPy(nameLb) - rowHeight
    end

    local curMaxLvAttTb2 = relicVoApi:getRelicShowAtt(self.relicKey, curMaxLv)
    local nextMaxLvAttTb2 = relicVoApi:getRelicShowAtt(self.relicKey, nextMaxLv)
    for k, v in pairs(curMaxLvAttTb2) do

        local nameStr = getlocal("relic_valueLimit",{v[1]})
        local nameLb = G_addWrapLb(attBgSp, ccp(G_getPx(lvWordLb),posY-(k-1)*rowHeight), nameStr, G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center"})

        local curValueLb = G_addWrapLb(attBgSp, ccp(G_getPx(curLvLb),G_getPy(nameLb)), redEquipVoApi:getEffectValueStr(v[3], v[2], nil, nil, 4), G_getLS(20,16), 90, {anchorCcp=ccp(1, 0.5), childNum=2, lbType="right", lbTypeV="center"})

        if isMaxFlag == true then
            curValueLb:setColor(G_ColorEquipGreen)

            local maxBgSp = G_addSp(attBgSp, ccp(G_getPx(curValueLb)+50,G_getPy(curValueLb)), "relic_maxBg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

            G_addWrapLb(maxBgSp, getCenterPoint(maxBgSp), getlocal("donatePointMax"), G_getLS(20,16), G_getW(maxBgSp), {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center"})
        else

            local arrowSp = G_addSp(attBgSp, ccp(G_getPx(curValueLb)+30,G_getPy(curValueLb)), "newUI_arrow5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})

            local nextValueLb = G_addWrapLb(attBgSp, ccp(G_getPx(arrowSp)+30,G_getPy(arrowSp)), redEquipVoApi:getEffectValueStr(nextMaxLvAttTb2[k][3], nextMaxLvAttTb2[k][2], nil, nil, 4), G_getLS(20,16), 90, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center", fColor=G_ColorEquipGreen})
        end

        if k % 2 == 1 then
            G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,G_getPy(nameLb)), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(attBgSp), rowHeight), {anchorCcp=ccp(0.5,0.5), childNum=1})
        end
    end
    
    local function btnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function rCallBack(reward)
            G_addOneEff(self.bgLayer, ccp(self.dialogWidth*0.5, self.dialogHeight-200), 10, "relic_eff_gradeUp", {delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
            if reward then
                self.rewardPropItem = FormatItem(reward,nil,true)[1]
            end
            G_showLoginLoading()
            G_showTipsDialog(getlocal("relic_prompt1"))
            self:refreshInfo()
            G_cancleLoginLoading()
            self.operateFlag = true
        end
        relicVoApi:requestGradeUp(rCallBack, self.relicKey, 1)
    end

    local btnStr = isMaxFlag == true and getlocal("activity_jinjiezhuangbei_2") or getlocal("relic_upgrade")

    -- 总属性加成
    local btnItem1, btnMenu = G_addBtn(self.infoLayer, self.layerNum, ccp(0,0), btnStr, "newUI_btn4.png","newUI_btn4.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(self.dialogWidth/2, 50)

    if isMaxFlag == true then
        btnItem1:setPositionY(85)
        btnItem1:setEnabled(false)

        if self.rewardPropItem ~= nil then
            G_addWrapLb(self.infoLayer, ccp(self.dialogWidth/2,35), getlocal("relic_gradeUpMaxTip",{self.rewardPropItem.name.."x"..self.rewardPropItem.num}), G_getLS(20,16), self.dialogWidth-50, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
        end
    else
        local relicCfg = relicVoApi:getRelicCfg(self.relicKey)
        local item = relicVoApi:getFragmentItem(self.relicKey)
        item.num = relicVoApi:getGradeUpNeedFragmentNum(self.relicKey, nextGrade)
        local itemSp = G_addItem(self.infoLayer, self.layerNum, ccp(G_getPx(btnItem1)-20,G_getPy(btnItem1)+G_getH(btnItem1)/2+15), 30, item, {anchorCcp=ccp(1,0.5),touchNum=6,childNum=1,isHideInfoPanelNum=true, isNoBg=true})

        local curHasNum = relicVoApi:getPropNum(item.key)
        local itemNumLb = G_addLb(self.infoLayer, ccp(G_getPx(itemSp),G_getPy(itemSp)), getlocal("ac_redbagback_lb3",{curHasNum, item.num}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center"})
        if curHasNum < item.num then
            itemNumLb:setColor(G_ColorRedFlower)
            btnItem1:setEnabled(false)
        end
    end
end




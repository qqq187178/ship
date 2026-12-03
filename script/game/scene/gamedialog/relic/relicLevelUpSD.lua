
-- 秘宝保养小界面
relicLevelUpSD=newSmallDialog:new()

function relicLevelUpSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function relicLevelUpSD:initOtherParams(params)
    if params and params.relicKey then
        self.relicKey = params.relicKey
    end
end

function relicLevelUpSD:disposeOther()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("relic.main.refresh",{towerFlag=true})
    end
end

function relicLevelUpSD:initContent()

    self.contentBg:removeFromParentAndCleanup(true)
    self.contentBg = nil

    local topBgSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-50), "relic_infoBkg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    local relicSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-200), relicVoApi:getRelicPic(self.relicKey), {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})

    local relicNameLb = G_addLb(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-335), relicVoApi:getRelicNameStr(self.relicKey).."+"..relicVoApi:getRelicGrade(self.relicKey), G_getLS(22,20), {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center", isBold=true, fColor=relicVoApi:getRelicColor(self.relicKey)})

    self.levelLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, G_getPy(relicNameLb)-G_getH(relicNameLb)/2-(G_isIOS()==true and 0 or -5)), G_LV()..relicVoApi:getRelicLevel(self.relicKey), G_getLS(22,20), 450, {anchorCcp=ccp(0.5, 1),childNum=1, lbType="center", lbTypeV="top",})

    self:refreshUpInfo()
end

function relicLevelUpSD:refreshInfo(showEff)
    if G_isNull(self.levelLb) == false then
        self.levelLb:setString(G_LV()..relicVoApi:getRelicLevel(self.relicKey))

        self:refreshUpInfo(showEff)
    end
end

function relicLevelUpSD:refreshUpInfo(showEff)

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
    attBgSp:setOpacity(0)
    
    local titleBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2,G_getH(attBgSp)), "relic_titleBg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})
    G_addWrapLb(titleBgSp, ccp(G_getW(titleBgSp)/2, G_getH(titleBgSp)/2), getlocal("nbSkill_upgradeEffectStr"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})

    local headerBgSp = G_addScale9Sp(attBgSp, ccp(G_getW(attBgSp)/2,G_getPy(titleBgSp)-G_getH(titleBgSp)-2), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(titleBgSp), 30), {anchorCcp=ccp(0.5,1), childNum=1})

    local posXTb = {130, 300, 440}
    for k, v in pairs(posXTb) do
        G_addWrapLb(headerBgSp, ccp(v + 3,G_getH(headerBgSp)/2), getlocal("relic_levelHeader"..k), G_getLS(20,16), 160, {anchorCcp=ccp(0.5, 0.5),childNum=1, lbType="center", lbTypeV="center"})
    end

    local curLv = relicVoApi:getRelicLevel(self.relicKey)
    local limitFlag = relicVoApi:checkRelicLevelIsLimit(self.relicKey)
    local nextLv = limitFlag == true and curLv or curLv + 1
    local curMaxLv = relicVoApi:getMaxLevelByGrade(self.relicKey)

    local posY = G_getPy(headerBgSp) - G_getH(headerBgSp) - 5
    local curLvAttTb = relicVoApi:getRelicOwnAtt(self.relicKey, curLv)
    local nextLvAttTb = relicVoApi:getRelicOwnAtt(self.relicKey, nextLv)
    local curMaxLvAttTb = relicVoApi:getRelicOwnAtt(self.relicKey, curMaxLv)
    for k, v in pairs(curLvAttTb) do

        local cellBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2,posY), "relic_levelUpCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

        local nameLb = G_addWrapLb(cellBgSp, ccp(posXTb[1],50), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), posXTb[1], {anchorCcp=ccp(1, 0.5), childNum=2, lbType="right", lbTypeV="center"})

        if showEff == true then
            G_addOneEff(cellBgSp, ccp(191,21), 10, "relic_eff_levelUp", {delay = 0.1, childNum=99, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
        end

        AddProgramTimer(cellBgSp,ccp(191,21),111,222,nil,"relic_barBg1.png","relic_bar1.png",333,1,1,nil,nil,1)
        local progress = tolua.cast(cellBgSp:getChildByTag(111), "CCProgressTimer")
        if progress then
            progress:setPercentage((v[2]/curMaxLvAttTb[k][2])*100)
        end

        local curValueLb = G_addWrapLb(cellBgSp, ccp(G_getPx(nameLb)+5,G_getPy(nameLb)), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 4), G_getLS(20,16), 120, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center"})

        local diffValue = redEquipVoApi:getEffectValueStr(v[1], (nextLvAttTb[k][2] - v[2]), nil, nil, 4)
        if limitFlag == true then
            diffValue = 0
        end
        G_addWrapLb(cellBgSp, ccp(posXTb[2],G_getPy(nameLb)), diffValue, G_getLS(20,16), 120, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})

        G_addWrapLb(cellBgSp, ccp(posXTb[3],G_getH(cellBgSp)/2), redEquipVoApi:getEffectValueStr(v[1], curMaxLvAttTb[k][2], nil, nil, 4), G_getLS(20,16), 120, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})

        posY = posY - G_getH(cellBgSp) - 5
    end

    local curLvAttTb2 = relicVoApi:getRelicShowAtt(self.relicKey, curLv)
    local nextLvAttTb2 = relicVoApi:getRelicShowAtt(self.relicKey, nextLv)
    local curMaxLvAttTb2 = relicVoApi:getRelicShowAtt(self.relicKey, curMaxLv)
    for k, v in pairs(curLvAttTb2) do

        local cellBgSp = G_addSp(attBgSp, ccp(G_getW(attBgSp)/2,posY), "relic_levelUpCellBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

        local nameLb = G_addWrapLb(cellBgSp, ccp(posXTb[1],50), v[1], G_getLS(20,16), posXTb[1], {anchorCcp=ccp(1, 0.5), childNum=2, lbType="right", lbTypeV="center"})

        if showEff == true then
            G_addOneEff(cellBgSp, ccp(191,21), 10, "relic_eff_levelUp", {delay = 0.1, childNum=99, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
        end

        AddProgramTimer(cellBgSp,ccp(191,21),111,222,nil,"relic_barBg1.png","relic_bar1.png",333,1,1,nil,nil,1)
        local progress = tolua.cast(cellBgSp:getChildByTag(111), "CCProgressTimer")
        if progress then
            progress:setPercentage((v[2]/curMaxLvAttTb2[k][2])*100)
        end

        local curValueLb = G_addWrapLb(cellBgSp, ccp(G_getPx(nameLb)+5,G_getPy(nameLb)), redEquipVoApi:getEffectValueStr(v[3], v[2], nil, nil, 4), G_getLS(20,16), 120, {anchorCcp=ccp(0, 0.5), childNum=2, lbType="left", lbTypeV="center"})

        local diffValue = redEquipVoApi:getEffectValueStr(v[3], (nextLvAttTb2[k][2] - v[2]), nil, nil, 4)
        if limitFlag == true then
            diffValue = 0
        end
        G_addWrapLb(cellBgSp, ccp(posXTb[2],G_getPy(nameLb)), diffValue, G_getLS(20,16), 120, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})

        G_addWrapLb(cellBgSp, ccp(posXTb[3],G_getH(cellBgSp)/2), redEquipVoApi:getEffectValueStr(v[3], curMaxLvAttTb2[k][2], nil, nil, 4), G_getLS(20,16), 120, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_ColorEquipGreen})

        posY = posY - G_getH(cellBgSp) - 5
    end
    
    local oneKeyFlag = false
    local function btnHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if relicVoApi:getRelicStatus(self.relicKey) == 4 then
        elseif relicVoApi:checkRelicLevelIsLimit(self.relicKey) == true then
            relicVoApi:showGradeUpSD(self.layerNum,self.parent,self.relicKey)
            self:close()
        else
            local function rCallBack(reward)
                G_showLoginLoading()
                G_showTipsDialog(getlocal("relic_prompt4"))
                self:refreshInfo(true)
                G_cancleLoginLoading()
                self.operateFlag = true
            end
            local lvNum = 1
            if oneKeyFlag == true then
                lvNum = relicVoApi:getFastLevelUpDiff(self.relicKey)
            end
            relicVoApi:requestLevelUp(rCallBack, self.relicKey, lvNum)
        end
    end

    local btnStr = limitFlag == true and getlocal("relic_gotoUpgrade") or getlocal("relic_levelUp")

    local status = relicVoApi:getRelicStatus(self.relicKey)
    if status == 4 then
        btnStr = getlocal("alliance_lvmax")
    end

    -- 总属性加成
    local btnItem1, btnMenu = G_addBtn(self.infoLayer, self.layerNum, ccp(0,0), btnStr, "newUI_btn4.png","newUI_btn4.png", btnHandler, {useBtn6=true, anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=6})
    btnItem1:setAnchorPoint(ccp(0.5,0.5))
    btnItem1:setPosition(self.dialogWidth/2, 50)

    if status == 4 then
        btnItem1:setEnabled(false)
    elseif limitFlag == true then
        G_addWrapLb(self.infoLayer, ccp(G_getPx(btnItem1),G_getPy(btnItem1)+G_getH(btnItem1)/2+15), getlocal("relic_prompt3"), G_getLS(20,16), self.dialogWidth-50, {anchorCcp=ccp(0.5, 0.5), childNum=2, lbType="center", lbTypeV="center", fColor=G_weakWarningColor})
    else
        local levelCfg = relicVoApi:getRelicLevelCfg(self.relicKey, curLv)
        local item = FormatItem(levelCfg.c, nil, true)[1]
        local itemSp = G_addItem(self.infoLayer, self.layerNum, ccp(G_getPx(btnItem1)-25,G_getPy(btnItem1)+G_getH(btnItem1)/2+15), 30, item, {anchorCcp=ccp(1,0.5),touchNum=6,childNum=1,isHideInfoPanelNum=true, isNoBg=true})

        local curHasNum = relicVoApi:getPropNum(item.key)
        local itemNumLb = G_addLb(self.infoLayer, ccp(G_getPx(itemSp),G_getPy(itemSp)), getlocal("ac_redbagback_lb3",{curHasNum, item.num}), G_getLS(20,16), {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center"})
        if curHasNum < item.num then
            itemNumLb:setColor(G_ColorRedFlower)
            btnItem1:setEnabled(false)
        end

        -- 快速保养
        local checkSp = nil
        local function clickOneKeyHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            oneKeyFlag = not oneKeyFlag
            if G_isNull(checkSp) == false then
                G_changeSprite(checkSp, oneKeyFlag == true and "newUI_select1.png" or "newUI_select2.png")
            end

            if G_isNull(itemNumLb) == false then
                if oneKeyFlag == true then
                    local lvNum, needPropNum = relicVoApi:getFastLevelUpDiff(self.relicKey)
                    itemNumLb:setString(getlocal("ac_redbagback_lb3",{relicVoApi:getPropNum(item.key), needPropNum}))
                else
                    itemNumLb:setString(getlocal("ac_redbagback_lb3",{relicVoApi:getPropNum(item.key), item.num}))
                end
            end
        end
        local pic = oneKeyFlag == true and "newUI_select1.png" or "newUI_select2.png"
        checkSp = G_addSp(self.infoLayer, ccp(400,G_getPy(btnItem1)), pic, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1, scale=0.7})
        local touchSp = G_addSp(checkSp, getCenterPoint(checkSp), pic, {layerNum=self.layerNum, touchNum=6, callFun=clickOneKeyHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
        touchSp:setVisible(false)

        G_addWrapLb(self.infoLayer, ccp(G_getPx(checkSp)+G_getW(checkSp)*0.7*0.5+5,G_getPy(checkSp)), getlocal("relic_fastLevelUp"), G_getLS(20,16), 90, {anchorCcp=ccp(0, 0.5), childNum=1, lbType="left", lbTypeV="center"})
    end
end




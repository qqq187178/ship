
-- 船坞改造厂 武器详情小界面
dockRefitWeaponInfoSD=newSmallDialog:new()

function dockRefitWeaponInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.operateFlag = false

    G_ap("public/dockRefit/dockRefitBulletEffectImage")
    return nc
end

function dockRefitWeaponInfoSD:dispose()
    eventDispatcher:removeEventListener("dockRefit.info.refresh",self.refreshListener)
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("dockRefit.main.refresh",{})
    end
    G_rp("public/dockRefit/dockRefitBulletEffectImage")
end

function dockRefitWeaponInfoSD:initOtherParams(params)
    if params.wData then
        self.wData = params.wData
    end
    if params.showType then
        self.showType = params.showType
    end
end

function dockRefitWeaponInfoSD:initContent()
    self:initWeaponInfo()
    self:initBtn()

    local function refreshListener(event,data)
        if self:checkCanRefresh() and data then
            self.operateFlag = true
            self:initWeaponInfo()
        end
    end
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("dockRefit.info.refresh",refreshListener)
end

function dockRefitWeaponInfoSD:initWeaponInfo()

    if G_isNull(self.infoLayer) == false then
        self.infoLayer:removeFromParentAndCleanup(true)
        self.infoLayer = nil
    end

    self.infoLayer = CCLayer:create()
    self.infoLayer:setContentSize(CCSizeMake(self.conW, self.conH))
    self.infoLayer:setPosition(ccp(0, 0))
    self.contentBg:addChild(self.infoLayer)

    local wKey = self.wData.key
    local cfg = dockRefitVoApi:getWeaponCfg(wKey)
    if self.showType == 2 then
        self.wData = dockRefitVoApi:getWeaponList(wKey)
    end
    -- print("武器key===",wKey)
    -- G_dayin(self.wData)
    local wLv = self.wData.lv or cfg.maxLv
    if self.showType == 1 then
        wLv = cfg.maxLv
    end

    local iconBgSp = G_addSp(self.infoLayer, ccp(25,self.conH-25), "dockRefit_weaponIconBg"..cfg.quality..".png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
    G_addSp(iconBgSp, getCenterPoint(iconBgSp), "dockRefit_weaponIcon_"..wKey..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

    local nameLb = G_addLb(self.infoLayer, ccp(G_getPx(iconBgSp)+G_getW(iconBgSp)+15,G_getPy(iconBgSp)), getlocal("dockRefit_weaponName_"..wKey), G_getLS(22,18), {anchorCcp=ccp(0,1), childNum=1})

    local powerLb = G_addLb(self.infoLayer, ccp(G_getPx(nameLb),G_getPy(iconBgSp)-G_getH(iconBgSp)/2), getlocal("warAirShip_streng_qd",{dockRefitVoApi:getWeaponPower(self.wData)}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    local lvLb = G_addLb(self.infoLayer, ccp(G_getPx(powerLb),G_getPy(iconBgSp)-G_getH(iconBgSp)), G_LV()..wLv, G_getLS(20,16), {anchorCcp=ccp(0,0), childNum=1})

    local lineSp = G_addScale9Sp(self.infoLayer, ccp(self.conW/2,G_getPy(lvLb)-20), "newUI_line5.png", CCRect(0, 0, 21, 2), CCSizeMake(self.conW-20,5), {anchorCcp=ccp(0.5,1), childNum=3, opacity=200}) 
    
    local baseAttMap = dockRefitVoApi:getWeaponBaseAtt(wKey,wLv)
    local baseAttTb = superEquipVoApi:getEquipAttUpForShow(baseAttMap)
    for k, v in pairs(baseAttTb) do
        local x,y = self.conW/2-100, G_getPy(lineSp)-15
        if #baseAttTb == 2 then
            x = k%2 == 1 and 50 or G_getLS(self.conW/2+50,self.conW/2)
        end
        local attNameLb = G_addLb(self.infoLayer, ccp(x,y), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), {anchorCcp=ccp(0,1), childNum=1})
        local attValueLb = G_addLb(self.infoLayer, ccp(G_getPx(attNameLb)+G_getW(attNameLb)+G_getLS(10,15),G_getPy(attNameLb)-G_getH(attNameLb)/2), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_ColorEquipGreen})
    end

    local wSkillInfoBg = G_addScale9Sp(self.infoLayer, ccp(self.conW/2,G_getPy(lvLb)-70), "newUI_bkg9.png", CCRect(9, 9, 2, 2), CCSizeMake(self.conW,140), {anchorCcp=ccp(0.5,1), childNum=3}) 
    local wSkillKey = dockRefitVoApi:getWeaponSkillKey(wKey)

    local function clickSkillIcon()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        dockRefitVoApi:showWeaponGroupSkillDisplaySD(self.layerNum+1,self,wKey,self.showType,self.wData)
    end

    local wSkillIconSp = G_addSp(wSkillInfoBg, ccp(25,G_getH(wSkillInfoBg)/2), dockRefitVoApi:getWeaponSkillPic(wSkillKey), {layerNum=self.layerNum, touchNum=6, callFun=clickSkillIcon, anchorCcp=ccp(0, 0.5), childNum=1})
    local wSkillLv = self.showType == 1 and dockRefitVoApi:getWeaponSkillMaxLv(self.wData) or dockRefitVoApi:getWeaponSkillActiveLv(self.wData)
    G_addWrapLb(wSkillInfoBg, ccp(G_getPx(wSkillIconSp)+G_getW(wSkillIconSp)+20,G_getPy(wSkillIconSp)), dockRefitVoApi:getWeaponSkillDesc(wSkillKey,wSkillLv), G_getLS(20,16), self.conW-(G_getPx(wSkillIconSp)+G_getW(wSkillIconSp)+35), {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})
    G_addLb(wSkillInfoBg, ccp(G_getPx(wSkillIconSp)+G_getW(wSkillIconSp)/2,3), G_LV()..wSkillLv, 20, {anchorCcp=ccp(0.5,0), childNum=1})

    local gunSkillData = self.showType == 1 and dockRefitVoApi:getGunSkillListForBook(wKey) or dockRefitVoApi:getGunSkillList(self.wData)
    if self.showType == 1 then -- 图鉴界面，需要按配置的默认炮弹，显示组合技能
        if dockRefitVoApi:checkWeaponOwned(wKey) == false then
            self.wData.gunBullet = {}
            for k, v in pairs(gunSkillData) do
                self.wData.gunBullet[v] = 1
            end
        end
    end
    local gSkillIconSp = dockRefitVoApi:getGroupSkillIcon(self.wData)
    if gSkillIconSp then
        gSkillIconSp:setPosition(80,G_getPy(wSkillInfoBg)-G_getH(wSkillInfoBg)-90)
        self.infoLayer:addChild(gSkillIconSp)
        local touchSp = G_addSp(gSkillIconSp, getCenterPoint(gSkillIconSp), dockRefitVoApi:getWeaponGroupSkillPic(dockRefitVoApi:getWeaponActiveGroupSkillKey(self.wData.key,self.wData)), {layerNum=self.layerNum, touchNum=6, callFun=clickSkillIcon, anchorCcp=ccp(0.5, 0.5), childNum=1})
        touchSp:setVisible(false)
    end

    local gunNumMax = #cfg.advancedSkill
    local posX = 80 + 50 + 20
    local posYTb = G_getIconSequencePosx(2,50,G_getPy(wSkillInfoBg)-G_getH(wSkillInfoBg)-90,gunNumMax)
    for k=1, gunNumMax, 1 do
        local bSkillKey = gunSkillData[k]
        if bSkillKey then
            local bSkillCfg = dockRefitVoApi:getBulletCfg(bSkillKey)
            local function clickBulletHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                dockRefitVoApi:showBulletChangeSD(self.layerNum+1,self,wKey,k,self.showType)
            end
            local bulletSp = G_addSp(self.infoLayer, ccp(posX,posYTb[gunNumMax-(k-1)]), "dockRefit_bullet"..bSkillCfg.bullet..".png", {layerNum=self.layerNum, touchNum=6, callFun=clickBulletHandler, anchorCcp=ccp(0, 0.5), childNum=1})

            G_addOneEff(bulletSp, ccp(G_getW(bulletSp) * 0.5-3, G_getH(bulletSp) * 0.5), 10, "dockRefit_bulletEff"..bSkillCfg.bullet.."_",{startIdx=1, delay=0.1, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scaleX=1.22, scaleY=1.35, childNum=9})

            local valueIndexNum = #bSkillCfg.purifyIndex
            local posYTb1 = G_getIconSequencePosx(2,25,G_getPy(bulletSp),valueIndexNum)
            for kk, idx in pairs(bSkillCfg.purifyIndex) do
                local value = self.showType == 1 and bSkillCfg.values[idx] or self.wData.gunBullet[bSkillKey][idx]
                local valueStr = dockRefitVoApi:getBulletValueStr(value,bSkillCfg.valuesType[idx])
                G_addWrapLb(self.infoLayer, ccp(posX+G_getW(bulletSp)+5,posYTb1[kk]), getlocal("alliance_email_content93",{valueStr}), G_getLS(20,16), 80, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})
            end
            local bar = AddProgramTimer(self.infoLayer,ccp(posX+G_getW(bulletSp)+170,G_getPy(bulletSp)),211,222,nil,"dockRefit_barBg.png","dockRefit_bar.png",233,nil,nil,nil,nil,1)
            local percentPurify = dockRefitVoApi:getBulletValuePurifyPercent(bSkillKey,self.wData,self.showType==1,true)
            bar:setPercentage(percentPurify*100)

            local percentCur = dockRefitVoApi:getBulletValuePurifyPercent(bSkillKey,self.wData,self.showType==1)
            local percentMax = dockRefitVoApi:getBulletValuePurifyMax(bSkillKey,self.wData)
            local percentStr = getlocal("ac_ghost_lb3",{percentCur*100}) .. "/" .. getlocal("ac_ghost_lb3",{percentMax*100})
            G_addWrapLb(self.infoLayer, ccp(posX+G_getW(bulletSp)+170,G_getPy(bulletSp)), percentStr, 18, 160, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

            if percentMax < 1 and self.showType == 2 then
                local function clickPurifyLimitUp()
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    if self.showType == 2 then
                        dockRefitVoApi:showWeaponPurifyLimitUpSD(self.layerNum+1,self,wKey,bSkillKey)
                    end
                end
                local limitUpSp = G_addSp(self.infoLayer, ccp(self.conW-35,G_getPy(bulletSp)), "newUI_arrow.png", {layerNum=self.layerNum, callFun=clickPurifyLimitUp, touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=1.15}) 
                limitUpSp:setRotation(-90)
            end
        else
            local bulletSp = G_addSp(self.infoLayer, ccp(posX,posYTb[gunNumMax-(k-1)]), "dockRefit_bullet0.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1})
            G_addSp(bulletSp, getCenterPoint(bulletSp), "newUI_lock.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.45})
            G_addWrapLb(self.infoLayer, ccp(posX+G_getW(bulletSp)+170,G_getPy(bulletSp)), getlocal("boatSkin_status1"), G_getLS(20,16), 120, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        end
    end
end

function dockRefitWeaponInfoSD:initBtn()

    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end

    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(self.conW, 80))
    self.btnLayer:setPosition(ccp(0, 0))
    self.contentBg:addChild(self.btnLayer)

    if self.showType == 1 then -- 图鉴
        -- 前往商店获得
        local function gotoHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            dockRefitVoApi:showShopDialog(self.layerNum)
            self:close()
        end
        G_addBtn(self.btnLayer, self.layerNum, ccp(self.conW/2, 40), getlocal("boatSkin_funcBtn1"), "newUI_btn5.png","newUI_btn5.png", gotoHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    elseif self.showType == 2 then -- 自己的

        local isEquiped = dockRefitVoApi:checkWeaponIsEquiped(self.wData.key)
        -- 装备/卸下
        local function equipHandler() 
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function equipCallBack()
                self.operateFlag = true
                self:close()
                -- G_showLoginLoading()
                -- self:initBtn()
                -- G_cancleLoginLoading()
            end
            local equipPos = nil
            if self.parent and self.parent.selectPos then
                equipPos = self.parent.selectPos
            end
            dockRefitVoApi:requestWeaponEquip(equipCallBack,equipPos,self.wData.key)
        end
        local btnStr = isEquiped == true and getlocal("accessory_unware") or getlocal("mergeShop_superequip")
        G_addBtn(self.btnLayer, self.layerNum, ccp(self.conW/4-30, 40), btnStr, "newUI_btn5.png","newUI_btn5.png", equipHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})

        -- 强化
        local function upgradeHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            dockRefitVoApi:showWeaponUpgradeSD(self.layerNum+1,self,self.wData.key)
        end
        G_addBtn(self.btnLayer, self.layerNum, ccp(self.conW/2, 40), getlocal("upgrade"), "newUI_btn5.png","newUI_btn5.png", upgradeHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})

        -- 洗练
        local function bulletPurifyHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            dockRefitVoApi:showWeaponPurifySD(self.layerNum+1,self,self.wData.key)
        end
        G_addBtn(self.btnLayer, self.layerNum, ccp(self.conW/4*3+30, 40), getlocal("dockRefit_gunBullet"), "newUI_btn5.png","newUI_btn5.png", bulletPurifyHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    end
end





-- 船坞改造厂 武器强化、进阶小界面
dockRefitWeaponUpgradeSD=newSmallDialog:new()

function dockRefitWeaponUpgradeSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.operateFlag = false

    G_ap("public/dockRefit/dockRefitUpgradeEffectImage")
    G_ap("public/dockRefit/dockRefitAdvanceEffectImage")
    return nc
end

function dockRefitWeaponUpgradeSD:dispose()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("dockRefit.info.refresh",{})
    end
    G_rp("public/dockRefit/dockRefitUpgradeEffectImage")
    G_rp("public/dockRefit/dockRefitAdvanceEffectImage")
end

function dockRefitWeaponUpgradeSD:initOtherParams(params)
    if params.wKey then
        self.wKey = params.wKey
    end
end

function dockRefitWeaponUpgradeSD:initContent()
    
    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    self.wData = dockRefitVoApi:getWeaponList(self.wKey)
    local wLv = self.wData.lv

    local iconBgSp = G_addSp(self.contentBg, ccp(25,self.conH-25), "dockRefit_weaponIconBg"..cfg.quality..".png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
    G_addSp(iconBgSp, getCenterPoint(iconBgSp), "dockRefit_weaponIcon_"..self.wKey..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
    local nameLb = G_addLb(self.contentBg, ccp(G_getPx(iconBgSp)+G_getW(iconBgSp)+15,G_getPy(iconBgSp)), getlocal("dockRefit_weaponName_"..self.wKey), G_getLS(22,18), {anchorCcp=ccp(0,1), childNum=1})
    self.powerLb = G_addLb(self.contentBg, ccp(G_getPx(nameLb),G_getPy(iconBgSp)-G_getH(iconBgSp)/2), getlocal("warAirShip_streng_qd",{FormatNumber(dockRefitVoApi:getWeaponPower(self.wData))}), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1})

    self:initLvSchedule()

    if dockRefitVoApi:checkWeaponNeedAdvance(self.wKey) == true then
        if G_isNull(self.titleLb) then
            self.titleLb:setString(getlocal("dockRefit_advance"))
        end
        self:initAdvanceContent()
    else
        if G_isNull(self.titleLb) then
            self.titleLb:setString(getlocal("dockRefit_upgrade"))
        end
        self:initLvAtt()
        self:initUpgradeBtn()
    end
end

function dockRefitWeaponUpgradeSD:initLvSchedule()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.advanceLayer) == false then
        self.advanceLayer:removeFromParentAndCleanup(true)
        self.advanceLayer = nil
    end

    if G_isNull(self.lvBarLayer) == false then
        self.lvBarLayer:removeFromParentAndCleanup(true)
        self.lvBarLayer = nil
    end

    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local height = 60
    local posY = self.conH - 25 - 100 - 10 - height
    self.lvBarLayer = CCLayer:create()
    self.lvBarLayer:setContentSize(CCSizeMake(self.conW, height))
    self.lvBarLayer:setPosition(ccp(0, posY))
    self.contentBg:addChild(self.lvBarLayer)
    
    local barWidth = 450
    local lvBar = AddProgramTimer(self.lvBarLayer,ccp(self.conW/2-12,height/2),211,222,nil,"newUI_proBkg4.png","newUI_pro4.png",233,barWidth/274,1.5,nil,nil,1)
    local maxLv = cfg.maxLv
    lvBar:setPercentage(self.wData.lv/maxLv*100)
    if cfg.advancedLv then
        local posX = G_getPx(lvBar) - barWidth/2
        for k, v in pairs(cfg.advancedLv) do
            local bgSp = G_addSp(self.lvBarLayer, ccp(posX+barWidth*(v/maxLv),height/2), "newUI_select2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5})
            G_addLb(self.lvBarLayer, ccp(G_getPx(bgSp),G_getPy(bgSp)+G_getH(bgSp)/2), G_LV()..v, 20, {anchorCcp=ccp(0.5,0), childNum=5})
            local bulletId = 0
            if self.wData.lv >= v then
                bulletId = dockRefitVoApi:getWeaponBulletId(self.wData,k)
            end
            local bulletSp = G_addSp(bgSp, getCenterPoint(bgSp), "dockRefit_bullet"..bulletId..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            bulletSp:setScale((G_getW(bgSp)-20)/G_getW(bulletSp))
        end
    end
end

function dockRefitWeaponUpgradeSD:initLvAtt()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.lvAttLayer) == false then
        self.lvAttLayer:removeFromParentAndCleanup(true)
        self.lvAttLayer = nil
    end

    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local height = 200
    local posY = self.conH - 25 - 100 - 10 - 60 - 20 - height
    self.lvAttLayer = CCLayer:create()
    self.lvAttLayer:setContentSize(CCSizeMake(self.conW, height))
    self.lvAttLayer:setPosition(ccp(0, posY))
    self.contentBg:addChild(self.lvAttLayer)

    G_addSp(self.lvAttLayer, ccp(self.conW/2,height/2), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=5, scale=0.65})

    local skillChangeFlag = false
    for k = 1, 2, 1 do
        local attBg = G_addScale9Sp(self.lvAttLayer, ccp(self.conW/4+(k-1)*self.conW/2,height/2), "newUI_bkg9.png", CCRect(9, 9, 2, 2), CCSizeMake(220,height), {anchorCcp=ccp(0.5,0.5), childNum=3})
        
        local color = k == 1 and G_ColorWhite or G_ColorEquipGreen
        local lv = k == 1 and self.wData.lv or self.wData.lv + 1
        local lvLb = G_addWrapLb(attBg, ccp(G_getW(attBg)/2,G_getH(attBg)-5), G_LV()..lv, 24, G_getW(attBg), {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=color})

        local baseAttMap = dockRefitVoApi:getWeaponBaseAtt(self.wKey,lv)
        local baseAttTb = superEquipVoApi:getEquipAttUpForShow(baseAttMap)
        local tmpY = G_getPy(lvLb)-G_getH(lvLb)-10
        for k, v in pairs(baseAttTb) do
            local x,y = G_getW(attBg)/2, tmpY
            local attNameLb = G_addLb(attBg, ccp(x,y), getlocal("superEquip_attUp_"..v[1]), G_getLS(20,16), {anchorCcp=ccp(1,1), childNum=1, fColor=color})
            local attValueLb = G_addLb(attBg, ccp(x,y-G_getH(attNameLb)/2), redEquipVoApi:getEffectValueStr(v[1], v[2], nil, nil, 6), G_getLS(20,16), {anchorCcp=ccp(0,0.5), childNum=1, fColor=color})
        
            tmpY = tmpY - G_getH(attNameLb) - 5
        end

        local skillLv = dockRefitVoApi:getWeaponSkillLv({key=self.wKey,lv=lv})
        if k == 1 then
            local nextSkillLv = dockRefitVoApi:getWeaponSkillLv({key=self.wKey,lv=lv+1})
            if skillLv ~= nextSkillLv then
                skillChangeFlag = true
            end
        end
        if skillChangeFlag == true then
            G_addWrapLb(attBg, ccp(G_getW(attBg)/2,tmpY-5), dockRefitVoApi:getWeaponSkillDesc(cfg.skill,skillLv), 15, G_getW(attBg)-5, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top", fColor=color})
        end
    end
    
end

function dockRefitWeaponUpgradeSD:initUpgradeBtn()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end
    
    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local height = self.conH - 25 - 100 - 10 - 60 - 20 - 200 - 20
    self.btnLayer = CCLayer:create()
    self.btnLayer:setContentSize(CCSizeMake(self.conW, height))
    self.btnLayer:setPosition(ccp(0, 0))
    self.contentBg:addChild(self.btnLayer)

    local expBar = AddProgramTimer(self.btnLayer,ccp(self.conW/2,height-40),211,222,nil,"newUI_proBkg3.png","newUI_pro33.png",233,nil,1.3,nil,nil,1)
    local nextLv = self.wData.lv + 1
    local needExp = dockRefitVoApi:getWeaponUpgradeNeedExp(self.wKey,nextLv)
    expBar:setPercentage(dockRefitVoApi:getWeaponCurExp(self.wKey)/needExp*100)
    local expLb = G_addLb(self.btnLayer, ccp(self.conW/2,height-10), getlocal("dockRefit_upgradeExp",{dockRefitVoApi:getWeaponCurExp(self.wKey),needExp}), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5), childNum=1})

    local tmpProp1 = {drt={{p1=1,index=1}}}
    local expCostItem = FormatItem(tmpProp1,nil,true)[1]
    local expLeftNumLb = nil
    local function expUpHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function selectNumCallBack(selectNum)
            local function buyCallBack()
                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                self:refreshExpHandler()
                if G_isNull(expLeftNumLb) == false then
                    expLeftNumLb:setString(FormatNumber(dockRefitVoApi:getPropNum(expCostItem.key)))
                end
            end
            dockRefitVoApi:requestWeaponUpgrade(buyCallBack,self.wKey,expCostItem.key,selectNum)
        end
        local params = {} -- newSmall的基础参数
        params.layerNum = self.layerNum + 1
        params.titleStr = getlocal("dockRefit_upgradeSelectTitle")
        params.width = 540
        params.height = 350
        params.jpgBg = true

        params.dataTb = {} -- newSmall的特殊处理参数
        params.dataTb.selectCallBack = selectNumCallBack
        params.dataTb.item = propItem
        params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("confirm")}
        params.dataTb.selectMax = dockRefitVoApi:getWeaponUpgradeUseExpPropNum(expCostItem.key,self.wKey)
        params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
        params.dataTb.costItem = { pic = expCostItem.pic, num = expCostItem.num, scale = 0.35}
        G_showSelectNumNewSD(params)
    end
    local expItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), getlocal("dockRefit_upgradeBtn1"), "newUI_btn5.png","newUI_btn5.png", expUpHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    expItem:setPosition(self.conW/4, 40)

    local iconH = 40
    local expItemSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(expItem)-5,G_getPy(expItem)+G_getH(expItem)/2+5), iconH, expCostItem, {anchorCcp=ccp(1,0),touchNum=3,isShowNum=false,isHideInfoPanelNum=true})
    expLeftNumLb=G_addLb(self.btnLayer, ccp(G_getPx(expItemSp)+10,G_getPy(expItemSp)+iconH/2), FormatNumber(dockRefitVoApi:getPropNum(expCostItem.key)), 20, {anchorCcp=ccp(0,0.5), childNum=1})
    
    local tmpProp = {drt={{p2=1,index=1}}}
    local propCostItem = FormatItem(tmpProp,nil,true)[1]
    local propLeftNumLb = nil
    local function propUpHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if dockRefitVoApi:getPropNum(propCostItem.key) < 1 then
            G_showTipsDialog(getlocal("prop_not_enough",{propCostItem.name}))
            do return end
        end
        local maxPropNum = dockRefitVoApi:getWeaponUpgradeUseExpPropNum(propCostItem.key,self.wKey)
        local function confirm()
            local function buyCallBack(usedPropNum,addExpNum)
                G_showTipsDialog(getlocal("dockRefit_upgradePrompt3",{usedPropNum, addExpNum}))
                self:refreshExpHandler()
                if G_isNull(propLeftNumLb) == false then
                    propLeftNumLb:setString(FormatNumber(dockRefitVoApi:getPropNum(propCostItem.key)))
                end
            end
            dockRefitVoApi:requestWeaponUpgrade(buyCallBack,self.wKey,propCostItem.key,maxPropNum)
        end
        G_showSureAndCancle2(self.layerNum+1,getlocal("dockRefit_upgradePrompt1",{maxPropNum}),confirm)
    end
    local propItem = G_addBtn(self.btnLayer, self.layerNum, ccp(0,0), getlocal("dockRefit_upgradeBtn2"), "newUI_btn4.png","newUI_btn4.png", propUpHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    propItem:setPosition(self.conW/4*3, 40)

    local propItemSp = G_addItem(self.btnLayer, self.layerNum, ccp(G_getPx(propItem)-5,G_getPy(propItem)+G_getH(propItem)/2+5), iconH, propCostItem, {anchorCcp=ccp(1,0),touchNum=3,isShowNum=false,isHideInfoPanelNum=true})
    propLeftNumLb=G_addLb(self.btnLayer, ccp(G_getPx(propItemSp)+10,G_getPy(propItemSp)+iconH/2), FormatNumber(dockRefitVoApi:getPropNum(propCostItem.key)), 20, {anchorCcp=ccp(0,0.5), childNum=1})
end

function dockRefitWeaponUpgradeSD:initAdvanceContent()

    if G_isNull(self.lvAttLayer) == false then
        self.lvAttLayer:removeFromParentAndCleanup(true)
        self.lvAttLayer = nil
    end

    if G_isNull(self.btnLayer) == false then
        self.btnLayer:removeFromParentAndCleanup(true)
        self.btnLayer = nil
    end

    if G_isNull(self.advanceLayer) == false then
        self.advanceLayer:removeFromParentAndCleanup(true)
        self.advanceLayer = nil
    end

    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local height = self.conH - 25 - 100 - 10 - 60 - 20
    self.advanceLayer = CCLayer:create()
    self.advanceLayer:setContentSize(CCSizeMake(self.conW, height))
    self.advanceLayer:setPosition(ccp(0, 0))
    self.contentBg:addChild(self.advanceLayer)

    local selectIdx = 1
    local function clickHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function setCheckFunc(idx,flag)
            local sp = tolua.cast(self.advanceLayer:getChildByTag(10+idx),"CCSprite")
            if sp then
                local checkSp = tolua.cast(sp:getChildByTag(5),"CCSprite")
                if checkSp then
                    checkSp:setVisible(flag)
                end
            end
        end
        local idx = tag - 100
        if selectIdx ~= idx then
            setCheckFunc(selectIdx,false)
            selectIdx = idx
            setCheckFunc(selectIdx,true)
        end
    end

    local posX = 50
    local posY = height - 50
    local cellHeight = 110
    local targetGrade = self.wData.grade + 1
    local advSkillTb = cfg.advancedSkill[targetGrade]
    for k, v in pairs(advSkillTb) do
        local bSkillCfg = dockRefitVoApi:getBulletCfg(v)
        local sp = G_addSp(self.advanceLayer, ccp(posX,posY), "dockRefit_bullet"..bSkillCfg.bullet..".png", {noTouch=true, anchorCcp=ccp(0, 1), childNum=1})
        local lb = G_addWrapLb(self.advanceLayer, ccp(posX+G_getW(sp)+30,posY-G_getH(sp)/2), dockRefitVoApi:getBulletDesc(v), G_getLS(20,16), 275, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="top"})
        
        local checkBgSp = G_addSp(self.advanceLayer, ccp(G_getPx(lb)+G_getW(lb)+20,G_getPy(lb)), "newUI_checkBg_1.png", {noTouch=true, anchorCcp=ccp(0, 0.5), childNum=1,tag=10+k})
        local touchSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_checkBg_1.png", {layerNum=self.layerNum, callFun=clickHandler, touchNum=6, anchorCcp=ccp(0.5, 0.5), childNum=-1,tag=100+k})
        touchSp:setVisible(false)
        local checkSp = G_addSp(checkBgSp, getCenterPoint(checkBgSp), "newUI_checkFlag_1.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=5})
        checkSp:setVisible(k==selectIdx)

        posY = posY - cellHeight
    end
    
    local advPropItem = FormatItem(cfg.advancedProp,nil,true)[1]
    local costNum = advPropItem.num * cfg.advancedValue[self.wData.grade+1]
    local function advanceHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if costNum > dockRefitVoApi:getPropNum(advPropItem.key) then
            G_showTipsDialog(getlocal("noenough_prop1"))
            do return end
        end
        local function advCallBack()
            G_showTipsDialog(getlocal("alliance_successfulOperation"))
            self:refreshExpHandler(true)
        end
        dockRefitVoApi:requestWeaponAdvance(advCallBack,self.wKey,advSkillTb[selectIdx])
    end
    local advanceItem = G_addBtn(self.advanceLayer, self.layerNum, ccp(0,0), getlocal("superEquip_btn_one_advance"), "newUI_btn4.png","newUI_btn4.png", advanceHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    advanceItem:setPosition(self.conW/2, 40)

    local advPropItemSp = G_addItem(self.advanceLayer, self.layerNum, ccp(G_getPx(advanceItem)-5,G_getPy(advanceItem)+G_getH(advanceItem)/2+5), 40, advPropItem, {anchorCcp=ccp(1,0),touchNum=3,isShowNum=false})
    local costNumLb = G_addLb(self.advanceLayer, ccp(G_getPx(advPropItemSp)+10,G_getPy(advPropItemSp)+20), getlocal("ac_redbagback_lb3",{dockRefitVoApi:getPropNum(advPropItem.key), costNum}), 20, {anchorCcp=ccp(0,0.5), childNum=1})
    if costNum > dockRefitVoApi:getPropNum(advPropItem.key) then
        costNumLb:setColor(G_ColorRedFlower)
    end
end

function dockRefitWeaponUpgradeSD:refreshExpHandler(isAdv)

    local function showUpAction()
        G_addOneEff(self.contentBg, ccp(G_getW(self.contentBg) * 0.5, G_getH(self.contentBg) * 0.5), 10, "dockRefit_upgradeEff_",{startIdx=1, delay=0.1, isOne = true, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scaleX=G_getW(self.contentBg)/265, scaleY=G_getH(self.contentBg)/310, isRemove=true, childNum=9})
    end

    local function showAdvAction()
        G_addOneEff(self.contentBg, ccp(G_getW(self.contentBg) * 0.5, G_getH(self.contentBg) * 0.5), 10, "dockRefit_advanceEff_",{startIdx=1, delay=0.1, isOne = true, isblend=true, blendInfo={GL_SRC_ALPHA,GL_ONE}, scaleX=G_getW(self.contentBg)/265, scaleY=G_getH(self.contentBg)/310, isRemove=true, childNum=9})
    end

    if dockRefitVoApi:checkWeaponNeedAdvance(self.wKey) == true then
        if G_isNull(self.titleLb) then
            self.titleLb:setString(getlocal("dockRefit_advance"))
        end
        self.wData = dockRefitVoApi:getWeaponList(self.wKey)
        self.operateFlag = true
        showUpAction()
        self:initLvSchedule()
        self:initAdvanceContent()
    else
        if G_isNull(self.titleLb) then
            self.titleLb:setString(getlocal("dockRefit_upgrade"))
        end
        if dockRefitVoApi:checkWeaponUpgradeMax(self.wKey) == true then
            self.operateFlag = true
            self:close()
            do return end
        end
        local newData = dockRefitVoApi:getWeaponList(self.wKey)
        if newData.lv ~= self.wData.lv or newData.grade ~= self.wData.grade then
            self.wData = newData
            self.operateFlag = true
            if isAdv == true then
                showAdvAction()
            else
                showUpAction()
            end
            self:initLvSchedule()
            self:initLvAtt()
            self:initUpgradeBtn()
        else
            self.wData = newData
            self:initUpgradeBtn()
        end
    end
    if G_isNull(self.powerLb) == false then
        self.powerLb:setString(getlocal("warAirShip_streng_qd",{FormatNumber(dockRefitVoApi:getWeaponPower(self.wData))}))
    end
end


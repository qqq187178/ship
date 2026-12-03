
-- 船坞改造厂 武器炮口威力（洗练）小界面
dockRefitWeaponPurifySD=newSmallDialog:new()

function dockRefitWeaponPurifySD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.operateFlag = false

    return nc
end

function dockRefitWeaponPurifySD:dispose()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("dockRefit.info.refresh",{})
    end
end

function dockRefitWeaponPurifySD:initOtherParams(params)
    if params.wKey then
        self.wKey = params.wKey
    end
end

function dockRefitWeaponPurifySD:initContent()
    
    self:initPurifyValue()

    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    local purifyItem = FormatItem(cfg.purifyProp,nil,true)[1]
    
    local expLeftNumLb = nil

    function refreshExpLeftNum()
        if G_isNull(expLeftNumLb) == false then
            local hasNum = dockRefitVoApi:getPropNum(purifyItem.key)
            local needNum = purifyItem.num
            expLeftNumLb:setString(getlocal("ac_redbagback_lb3",{FormatNumber(hasNum),needNum}))
            if needNum > hasNum then
                expLeftNumLb:setColor(G_ColorRedFlower)
            else
                expLeftNumLb:setColor(G_ColorEquipGreen)
            end
        end
    end

    local function purifyHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if dockRefitVoApi:getPropNum(purifyItem.key) < purifyItem.num then
            G_showTipsDialog(getlocal("notenoughprop"))
            do return end
        end
        local function purifyCallBack()
            refreshExpLeftNum()
            self:initPurifyValue()
        end
        dockRefitVoApi:requestWeaponPurify(purifyCallBack,self.wKey)
    end
    local purifyBtnItem = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), getlocal("aiTroops_lb8"), "newUI_btn5.png","newUI_btn5.png", purifyHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    purifyBtnItem:setPosition(self.conW/4, 40)

    local iconH = 40
    local expItemSp = G_addItem(self.contentBg, self.layerNum, ccp(G_getPx(purifyBtnItem)-5,G_getPy(purifyBtnItem)+G_getH(purifyBtnItem)/2+5), iconH, purifyItem, {anchorCcp=ccp(1,0),touchNum=3,isShowNum=false,isHideInfoPanelNum=true})
    expLeftNumLb=G_addLb(self.contentBg, ccp(G_getPx(expItemSp)+10,G_getPy(expItemSp)+iconH/2), "", 20, {anchorCcp=ccp(0,0.5), childNum=1})
    refreshExpLeftNum()
    
    local function saveHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if self.wData.purifyValue == nil then
            G_showTipsDialog(getlocal("dockRefit_purifyPrompt2"))
            do return end
        end
        local function saveCallBack()
            self.operateFlag = true
            self:initPurifyValue()
        end
        dockRefitVoApi:requestWeaponPurifySave(saveCallBack,self.wKey)
    end
    local saveBtnItem = G_addBtn(self.contentBg, self.layerNum, ccp(0,0), getlocal("collect_border_save"), "newUI_btn4.png","newUI_btn4.png", saveHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
    saveBtnItem:setPosition(self.conW/4*3, 40)    
end

function dockRefitWeaponPurifySD:initPurifyValue()

    if self:checkCanRefresh() == false then
        do return end
    end

    if G_isNull(self.valueLayer) == false then
        self.valueLayer:removeFromParentAndCleanup(true)
        self.valueLayer = nil
    end

    local height = 250
    local posY = self.conH - 40 - height
    self.valueLayer = CCLayer:create()
    self.valueLayer:setContentSize(CCSizeMake(self.conW, height))
    self.valueLayer:setPosition(ccp(0, posY))
    self.contentBg:addChild(self.valueLayer)

    local cfg = dockRefitVoApi:getWeaponCfg(self.wKey)
    self.wData = dockRefitVoApi:getWeaponList(self.wKey)
    local wLv = self.wData.lv

    G_addWrapLb(self.valueLayer, ccp(self.conW-75,height+20), getlocal("dockRefit_purifyCur"), G_getLS(20,16), 145, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    
    local cellHeight = 110
    -- 当前解锁的炮弹列表
    local bSkillKeyList = dockRefitVoApi:getGunSkillList(self.wData)
    for k, v in pairs(bSkillKeyList) do

        local cellBgSp = G_addScale9Sp(self.valueLayer, ccp(self.conW/2,height-(k-1)*cellHeight), "newUI_bkg9.png", CCRect(14, 14, 2, 2), CCSizeMake(self.conW-10,cellHeight-10), {anchorCcp=ccp(0.5,1), childNum=1})

        local bgWidth, bgHeight = G_getW(cellBgSp), G_getH(cellBgSp)

        local bSkillKey = v
        local bSkillCfg = dockRefitVoApi:getBulletCfg(bSkillKey)
        local bulletSp = G_addSp(cellBgSp, ccp(60,bgHeight-30), "dockRefit_bullet"..bSkillCfg.bullet..".png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
        local percentTotal = dockRefitVoApi:getBulletValuePurifyPercent(bSkillKey,self.wData)
        G_addWrapLb(cellBgSp, ccp(G_getPx(bulletSp)+G_getW(bulletSp)/2+30,G_getPy(bulletSp)), dockRefitVoApi:getBulletDesc(bSkillKey,percentTotal), G_getLS(18,16), 275, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", fColor=ccc3(208,185,57)})

        local valueIndexNum = #bSkillCfg.purifyIndex
        local nextValue = nil
        local posYTb1 = G_getIconSequencePosx(2,15,25,valueIndexNum)
        local posYTb2 = G_getIconSequencePosx(2,20,bgHeight/2,valueIndexNum)
        for kk, idx in pairs(bSkillCfg.purifyIndex) do
            local value = self.wData.gunBullet[bSkillKey][kk]
            local valueStr = dockRefitVoApi:getBulletValueStr(value,bSkillCfg.valuesType[idx])
            G_addWrapLb(cellBgSp, ccp(G_getPx(bulletSp),posYTb1[valueIndexNum-(kk-1)]), getlocal("ac_docksupervisor_tab1_xiaohao",{valueStr}), 18, 80, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

            if self.wData.purifyValue and self.wData.purifyValue[bSkillKey] and self.wData.purifyValue[bSkillKey][kk] then
                if kk == 1 then
                    nextValue = self.wData.purifyValue[bSkillKey][kk]
                end
                local valueNew = self.wData.purifyValue[bSkillKey][kk]
                local valueDiff = valueNew - value
                if valueDiff > 0 then
                    valueDiff = G_keepNumber(valueDiff, 6)
                end
                local valueNewStr = dockRefitVoApi:getBulletValueStr(valueDiff,bSkillCfg.valuesType[idx])
                if valueDiff > 0 then
                    valueNewStr = "+" .. valueNewStr
                end
                local lb = G_addWrapLb(cellBgSp, ccp(bgWidth-70,posYTb2[valueIndexNum-(kk-1)]), getlocal("ac_docksupervisor_tab1_xiaohao",{valueNewStr}), 20, 120, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
                if valueDiff > 0 then
                    lb:setColor(G_ColorEquipGreen)
                elseif valueDiff < 0 then
                    lb:setColor(G_ColorRedFlower)
                end
            end
        end

        local percentCur = dockRefitVoApi:getBulletValuePurifyPercent(bSkillKey,self.wData,nil,true)
        local bar = AddProgramTimer(cellBgSp,ccp(G_getPx(bulletSp)+140,25),211,222,nil,"dockRefit_barBg.png","dockRefit_bar.png",233,nil,nil,nil,nil,1)
        bar:setPercentage(percentCur*100)

        local nextWData = nextValue == nil and self.wData or {gunBullet={[bSkillKey]={nextValue}}}
        local percentNext = dockRefitVoApi:getBulletValuePurifyPercent(bSkillKey,nextWData,nil,true)
        
        local percentStr = getlocal("ac_ghost_lb3",{percentCur*100})
        if nextValue then
            if percentNext >= percentCur then
                percentStr = percentStr .. "+"
            end
            percentStr = percentStr .. getlocal("ac_ghost_lb3",{(percentNext-percentCur)*100})
        end
        G_addWrapLb(cellBgSp, ccp(G_getPx(bar),G_getPy(bar)), getlocal("ac_ghost_lb3",{percentTotal*100}), 18, 160, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
    end
end
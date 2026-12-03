
-- 灭世机甲 cpu芯片的详情小面板
mechaCpuCardSD=newSmallDialog:new()

function mechaCpuCardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.CRSwitch = mechaVoApi:checkPrSwitchOpen() -- 机甲芯片改造开关
    G_ap("public/mecha/mechaImage_cpu")
    -- 芯片改造相关特效
    G_ap("public/mecha/mechaImage_CREff")
    return nc
end

function mechaCpuCardSD:dispose()
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("mecha.cpu.refresh",{oType="bag",tabIdx=self.tabIdx})
    end
    G_rp("public/mecha/mechaImage_cpu")
    -- 芯片改造相关特效
    G_rp("public/mecha/mechaImage_CREff")
end

function mechaCpuCardSD:initOtherParams(params)
    if params.operateCallBack then
        self.operateCallBack = params.operateCallBack
    end
    if params.cardId then
        self.id = params.cardId
        self.cardVo = mechaVoApi:getCardList(self.id)
    end
    if params.planId then
        self.planId = params.planId
    end

    if params.tabIdx then
        self.tabIdx = params.tabIdx
    end

    if params.compareFlag then
        self.compareFlag = params.compareFlag
    end

    if params.cardKey then
        self.cardKey = cardKey
    elseif self.cardVo then
        self.cardKey = self.cardVo:getCid()
    end

    if self:getCardStatus() == 2 then -- 显示对比  两个小弹窗
        self.dialogWidth = 292
        self.dialogHeight = 500
        if self.CRSwitch == true then
            self.dialogHeight = 516
        end
    end

    self.titleStr = ""
end

function mechaCpuCardSD:getCardStatus()
    local status = 0 -- 0=装备 1=卸下 2=替换 3=道具展示(无vo)
    if self.id == nil and self.cardKey ~= nil then
        status = 3
    end
    if self.planId then
        local equipId = mechaVoApi:getCpuInfoByPlanId(self.planId, self.cardVo:getPos())
        if equipId then
            status = equipId == self.id and 1 or 2 -- 当前已经装配
        end
    end
    return status
end

function mechaCpuCardSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end

    if self:getCardStatus() == 2 then
        self.bgLayer:setPositionX(G_SW/2+self.dialogWidth/2)
        if self.blackTouchCloseBg then
            self.blackTouchCloseBg:removeFromParentAndCleanup(true)
            self.blackTouchCloseBg = nil
        end
    elseif self.compareFlag then
        local diffY = 40
        if self.CRSwitch == true then
            diffY = 33
        end
        self.bgLayer:setPosition(G_SW/2-self.dialogWidth/2, G_SH/2+diffY)
        if self.blackTouchCloseBg then
            self.blackTouchCloseBg:removeFromParentAndCleanup(true)
            self.blackTouchCloseBg = nil
        end
    end

    self.contentBg:setContentSize(CCSize(self.dialogWidth - 4,self.dialogHeight))
    self.contentBg:setPosition(ccp(self.dialogWidth / 2, self.dialogHeight))
    self.conW=G_getW(self.contentBg)
    self.conH=G_getH(self.contentBg)

    local posX,posY = 25, self.conH-25
    if self.compareFlag or self:getCardStatus() == 2 then
        posX = 15
        posY = self.conH-15
    end

    local cellBgSp = G_addSp(self.contentBg, ccp(posX,posY), "mecha_cardCellBg1.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})

    local iconSp = mechaVoApi:getCardSp(self.id, nil, nil, nil, nil, cid)
    iconSp:setPosition(G_getW(cellBgSp)/2,G_getH(cellBgSp)/2)
    iconSp:setScale(100/G_getH(iconSp))
    cellBgSp:addChild(iconSp)

    local cfg = mechaVoApi:getCardCfg(self.cardKey)
    self.quality = cfg.quality

    if self.cardVo and self.cardVo:getPlan() then
        local planIdBgSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp),G_getH(cellBgSp)), "mecha_card_planBg.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=1})
        G_addLb(planIdBgSp, ccp(G_getW(planIdBgSp)-2,G_getH(planIdBgSp)-2), self.cardVo:getPlan(), 18, {anchorCcp=ccp(1,1)})
    end

    local namePosX = G_getPx(cellBgSp)+G_getW(cellBgSp)+20
    local yDiff = 10
    local titleBgY = G_getPy(cellBgSp)-G_getH(cellBgSp)-10
    if self.compareFlag == true or self:getCardStatus() == 2 then
        namePosX = namePosX - 10
        yDiff = 5
        if self.CRSwitch == true then
            titleBgY = self.conH-180
        end
    end
    local nameLb = G_addWrapLb(self.contentBg, ccp(namePosX, G_getPy(cellBgSp)), mechaVoApi:getCardName(self.cardKey), G_getLS(20,16), self.conW-namePosX,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})
    local powerLb = G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb), G_getPy(nameLb)-G_getH(nameLb)-yDiff), getlocal("alliance_boss_degree",{mechaVoApi:getCpuCardPower(self.id)}), G_getLS(20,16), 150,{anchorCcp=ccp(0,1),lbType="left",lbTypeV="top",childNum=3})
    local titleBgSp = G_addScale9Sp(self.contentBg, ccp(self.conW/2,titleBgY), "mecha_cardTitleBg.png", CCRect(60, 0, 1, 29), CCSizeMake(G_getLS(150,225), 29), {anchorCcp=ccp(0.5,1), childNum=3})  
    G_addWrapLb(titleBgSp, getCenterPoint(titleBgSp), getlocal("warTale_lb30"), G_getLS(20,16), G_getW(titleBgSp)-30,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})

    local lineSp = G_addSp(self.contentBg, ccp(self.conW/2,G_getPy(titleBgSp)-G_getH(titleBgSp)-20), "mecha_cardLine.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    lineSp:setScaleX((self.dialogWidth - 50)/G_getW(lineSp))
    self.lineSp = lineSp

    self:refreshAttContent()

    if self.planId ~= nil then

        local function clickLockHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function requestCallBack(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    G_showTipsDialog(getlocal("alliance_successfulOperation"))
                    self.cardVo = mechaVoApi:getCardList(self.id)
                    if self:checkCanRefresh() == true then
                        G_changeSprite(self.lockSp, "newUI_lockBtn"..(1+self.cardVo:getLock())..".png")
                    end
                    self.operateFlag = true
                end
            end
            socketHelper:mechaCardLock(requestCallBack,self.id)
        end

        if self.compareFlag ~= true then
            local posY = G_getPy(nameLb) - G_getH(nameLb)/2
            if self:getCardStatus() == 2 then
                posY = G_getPy(cellBgSp)-G_getH(cellBgSp)+20
            end
            self.lockSp = G_addSp(self.contentBg, ccp(self.conW-45, posY), "newUI_lockBtn"..(1+self.cardVo:getLock())..".png", {callFun=clickLockHandler,anchorCcp=ccp(0.5, 0.5),childNum=1,layerNum=self.layerNum,touchNum=6})
        end
        
        self.equipedLb = nil
        if self:getCardStatus() == 1 then
            self.equipedLb = G_addWrapLb(self.contentBg, ccp(G_getPx(nameLb), G_getPy(powerLb)-G_getH(powerLb)-yDiff), getlocal("mecha_card_equip_status1"), G_getLS(22,18), 200,{fColor=ccc3(206,149,43),anchorCcp=ccp(0,1),lbType="left",lbTypeV="top"})
        end

        if self.compareFlag ~= true or self.CRSwitch == true then 
            local btnScale, nameBgScale = 1, 1
            local btnLX
            local btnRX, functionBtnY = self.conW*0.5, 50
            local needQ = mechaVoApi:getCfg("qualityLimit")
            if self.CRSwitch == true and self.quality >= needQ and self.cardVo then -- 开关开了 && 品质达到要求
                local equipPr = self.cardVo:getOtherParam("equipedPr") -- 当前装配的程式

                if self:getCardStatus()==2 or self.compareFlag == true or (self.quality < mechaVoApi:getCfg("purifyQuality")) then -- 替换 
                    btnScale = 0.7
                    btnRX = self.conW*0.5
                else
                    btnLX = self.conW*0.5 - 100
                    btnRX = self.conW*0.5 + 100
                end

                if equipPr == nil then
                    btnRX = self.conW*0.5
                end

                local function btnHandler(tag, obj)
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    
                    if tag == 1 then -- 装配程式
                        local function equipCallBack()
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                self:refreshPrContent()

                                local cb = self.operateCallBack
                                if cb then
                                    cb(self.cardVo:getPos())
                                end
                            end
                        end
                        mechaVoApi:showPrEquipSD(self.layerNum+1, self.id, equipCallBack)
                    elseif tag == 2 then -- 洗练芯片
                        local equipPr = self.cardVo:getOtherParam("equipedPr")
                        if equipPr == nil then
                            G_showTipsDialog(getlocal("mechaCR_tip_cannotRefine"))
                            do return end
                        end

                        local function refineCallBack()
                            -- 刷新芯片属性
                            self.cardVo = mechaVoApi:getCardList(self.id)

                            self:refreshAttContent()
                        end
                        mechaVoApi:showChipRefineSD(self.layerNum+1, self.id, refineCallBack)
                    end
                end
                local btnX, btnY = self.conW-45, self.conH-122
                local nameBgX = cellBgSp:getPositionX()+G_getW(cellBgSp)+11
                local nameBgY = btnY
                if self:getCardStatus() == 2 or self.compareFlag == true then
                    btnX = nil
                    nameBgX = self.conW/2-109
                    nameBgY = titleBgSp:getPositionY()+25
                end
                -- 程式装配入口
                if btnX then
                    G_addBtn(self.contentBg, self.layerNum, ccp(btnX, btnY), "", "mechaCR_btnEnter.png","mechaCR_btnEnter.png", btnHandler, {anchorCcp=ccp(0.5,0.5),touchNum=6,tag=1,scale=btnScale})
                end
                -- 洗练
                if btnLX then
                    local btnRefine, menuRefine = G_addBtn(self.contentBg, self.layerNum, ccp(btnLX, functionBtnY), getlocal("aiTroops_lb8"), "newUI_btn4.png","newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5,0.5),touchNum=6,scale=btnScale,fsize=G_getLS(20,18)/btnScale,tag=2})
                    self.menuRefine = menuRefine
                end
                -- 没装配程式的未开启提示
                -- local lbNoOpen = G_addWrapLb(self.contentBg, ccp(menuRefine:getPositionX(), menuRefine:getPositionY()+G_getH(btnRefine)/2+2), getlocal("not_open"), G_getLS(20,16), G_getW(btnRefine),{anchorCcp=ccp(0.5, 0),lbType="center",lbTypeV="bottom",fColor=G_ColorRed,tag=111})
                -- lbNoOpen:setVisible(false)

                local function showProInfo()

                    local equipPr = self.cardVo:getOtherParam("equipedPr") -- 当前装配的程式
                    if equipPr == nil then
                        do return end
                    end
                    if self.infoBg then
                        self.infoBg:removeFromParentAndCleanup(true)
                        self.infoBg = nil
                    end

                    local function closeInfo()
                        if self.infoBg then
                            self.infoBg:removeFromParentAndCleanup(true)
                            self.infoBg = nil
                        end
                    end

                    self.infoBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=3,layerNum=self.layerNum, touchNum=5, callFun=closeInfo, opacity=0})

                    local descBg = G_addSp_noPlist(self.infoBg, "public/mecha/mechaCR_infoBg.png", ccp(G_getW(self.infoBg)/2, G_getH(self.infoBg)/2+50), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=6})
                    local showInfo = mechaVoApi:getPrShowInfo(equipPr)
                    local descStr = showInfo.desc
                    G_addLabelView(descBg, self.layerNum, ccp(35, 15), CCSizeMake(G_getW(descBg)-70, G_getH(descBg)-30), descStr, {fontsize=22, lbType="left", verticalTextAlignment=kCCVerticalTextAlignmentTop, touchNum=7})
                end
                local prNameBg = G_addSp(self.contentBg, ccp(nameBgX,nameBgY), "mechaCR_titleBg"..self.quality..".png", {layerNum=self.layerNum, anchorCcp=ccp(0,0.5), childNum=1, tag=112, scale=nameBgScale, touchNum=4, callFun=showProInfo})
                local lbColor = self.quality == 3 and ccc3(255, 255, 255) or ccc3(255, 252, 218)
                local prNameLb = G_addWrapLb(prNameBg, ccp(G_getW(prNameBg)/2, 25), "", G_getLS(20,16), G_getW(prNameBg),{anchorCcp=ccp(0.5,0.5),lbType="center",tag=222,fColor = lbColor})

                local noPrBg = G_addSp(self.contentBg, ccp(nameBgX,nameBgY), "mechaCR_titleBg0.png", {anchorCcp=ccp(0,0.5), childNum=2, tag=113, scale=nameBgScale, noTouch=true})
                G_addLb(noPrBg, ccp(G_getW(noPrBg)/2, 25), getlocal("alliance_info_content"), G_getLS(20,16), {anchorCcp=ccp(0.5,0.5)})

                self:refreshPrContent() -- 已经装配程式的展示

                if self.compareFlag == true and self.equipedLb then
                    self.equipedLb:setPosition(ccp(powerLb:getPositionX(), powerLb:getPositionY()-G_getH(powerLb)-yDiff))
                elseif self:getCardStatus() == 1 and self.equipedLb then
                    self.equipedLb:setPosition(ccp(powerLb:getPositionX()+G_getW(powerLb)+5, powerLb:getPositionY()))
                end
            end
            
            local function clickHandler()
                if G_checkClickEnable()==false then
                    do return end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local function requestCallBack(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        G_showTipsDialog(getlocal("alliance_successfulOperation"))
                        local cb = self.operateCallBack
                        if cb then
                            cb(self.cardVo:getPos())
                        end
                        self:closeForTwo()
                    end
                end
                local function confirm()
                    local option = self:getCardStatus() % 2 == 0 and 1 or 2
                    socketHelper:mechaEquipCard(requestCallBack,option,self.planId,self.id,self.cardVo:getPos())
                end
                if mechaVoApi:getCpuInfoByPlanId(self.planId, self.cardVo:getPos()) ~= nil and self:getCardStatus() ~= 1 then
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),getlocal("mecha_cpu_prompt3"),nil,self.layerNum+1)
                else
                    confirm()
                end
            end
            -- 0 装配 1 卸下 2 替换
            if self.compareFlag ~= true then
                local baseFunBtn, baseFunMenu = G_addBtn(self.contentBg, self.layerNum, ccp(btnRX, functionBtnY), getlocal("mecha_card_btn_"..self:getCardStatus()), "newUI_btn5.png","newUI_btn5.png", clickHandler, {anchorCcp=ccp(0.5,0.5),touchNum=6,scale=btnScale,fsize=G_getLS(20,18)/btnScale})
                self.baseFunMenu = baseFunMenu
            end
        end
    elseif self.planId == nil then
        -- 展示已经装配的程式
        local needQ = mechaVoApi:getCfg("qualityLimit")
        if self.CRSwitch == true and self.quality >= needQ and self.cardVo then -- 开关开了 && 品质达到要求
            local nameBgX = cellBgSp:getPositionX()+G_getW(cellBgSp)+11
            local nameBgY = self.conH-122
            if self.planId ~= nil and self.compareFlag == true then
                nameBgX = self.conW/2-109
                nameBgY = titleBgSp:getPositionY()+25
            end

            local equipPr = self.cardVo:getOtherParam("equipedPr")
            if equipPr == nil then
                local prNameBg = G_addSp(self.contentBg, ccp(nameBgX,nameBgY), "mechaCR_titleBg0.png", {layerNum=self.layerNum, anchorCcp=ccp(0,0.5), childNum=1, tag=112})
                local prNameLb = G_addWrapLb(prNameBg, ccp(G_getW(prNameBg)/2, 25), getlocal("alliance_info_content"), G_getLS(20,16), G_getW(prNameBg),{anchorCcp=ccp(0.5,0.5),lbType="center",tag=222,fColor = ccc3(234, 234, 234)})
                do return end
            end

            local showInfo = mechaVoApi:getPrShowInfo(equipPr)
            local function showProInfo()
                if self.infoBg then
                    self.infoBg:removeFromParentAndCleanup(true)
                    self.infoBg = nil
                end

                local function closeInfo()
                    if self.infoBg then
                        self.infoBg:removeFromParentAndCleanup(true)
                        self.infoBg = nil
                    end
                end

                self.infoBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5,0.5), childNum=3,layerNum=self.layerNum, touchNum=5, callFun=closeInfo, opacity=0})

                local descBg = G_addSp_noPlist(self.infoBg, "public/mecha/mechaCR_infoBg.png", ccp(G_getW(self.infoBg)/2, G_getH(self.infoBg)/2+50), {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=6})
                local descStr = showInfo.desc
                G_addLabelView(descBg, self.layerNum, ccp(35, 15), CCSizeMake(G_getW(descBg)-70, G_getH(descBg)-30), descStr, {fontsize=22, lbType="left", verticalTextAlignment=kCCVerticalTextAlignmentTop, touchNum=7})
            end
            local proCfg = mechaVoApi:getPrCfg(equipPr)
            local prNameBg = G_addSp(self.contentBg, ccp(nameBgX,nameBgY), "mechaCR_titleBg"..proCfg.quality..".png", {layerNum=self.layerNum, anchorCcp=ccp(0,0.5), childNum=1, tag=112, scale=nameBgScale, touchNum=4, callFun=showProInfo})
            local lbColor = proCfg.quality == 3 and ccc3(255, 255, 255) or ccc3(255, 252, 218)
            local prNameLb = G_addWrapLb(prNameBg, ccp(G_getW(prNameBg)/2, 25), showInfo.name, G_getLS(20,16), G_getW(prNameBg),{anchorCcp=ccp(0.5,0.5),lbType="center",tag=222,fColor = lbColor})
        end
    end

    if self:getCardStatus()==2 then -- 显示
        local equipId = mechaVoApi:getCpuInfoByPlanId(self.planId, self.cardVo:getPos())
        if equipId then
            self.curEquipDialog = mechaVoApi:showCpuCardSD(self.layerNum+1,self.parent,equipId,nil,self.planId,true)
        end

        if self.blackTouchCloseBg == nil then
            local function close()
                PlayEffect(audioCfg.mouseClick)
                self:closeForTwo()
            end
            --遮罩层
            self.blackTouchCloseBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
            self.blackTouchCloseBg:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
            self.blackTouchCloseBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
            self.blackTouchCloseBg:setOpacity(180)
            self.blackTouchCloseBg:setPosition(getCenterPoint(self.dialogLayer))
            self.dialogLayer:addChild(self.blackTouchCloseBg,-1)
        end
    end
end

-- 芯片属性展示
function mechaCpuCardSD:refreshAttContent()
    if self.attContainer then
        self.attContainer:removeFromParentAndCleanup(true)
        self.attContainer = nil
    end
    self.attContainer = CCLayer:create()
    self.attContainer:setAnchorPoint(ccp(0,0))
    self.attContainer:setPosition(0, 0)
    self.contentBg:addChild(self.attContainer, 2)

    local topPosY = G_getPy(self.lineSp) - G_getH(self.lineSp)/2 - 20
    local fontWidth1 = (self.conW-30) / 2
    local fontWidth2 = fontWidth1
    local attPosX = self.conW/2+50
    local formatAttTb = nil, nil
    if self.cardVo ~= nil then
        formatAttTb = mechaVoApi:formatPlanAtt(self.cardVo:getAtt())
    else
        formatAttTb = {}
    end
    if self:getCardStatus() == 2 then
        formatAttTb = self:sortByCurEquipCardAtt(formatAttTb)
    end
    local textAlign1,textAlign2 = kCCTextAlignmentLeft,kCCTextAlignmentLeft
    if self.compareFlag or self:getCardStatus()==2 then
        attPosX = self.conW/2 + 25
        textAlign1 = kCCTextAlignmentRight
    else
        fontWidth1 = fontWidth1 - 50
        fontWidth2 = fontWidth2 - 50
    end
    for k, v in pairs(formatAttTb) do
        local randAttNameStr, randAttValueStr = v[1], v[2]
        local randAttNameLb = GetTTFLabelWrap(randAttNameStr, G_getLS(20, 16), CCSizeMake(fontWidth1, 0), textAlign1, kCCVerticalTextAlignmentTop)
        randAttNameLb:setAnchorPoint(ccp(1, 1))
        randAttNameLb:setPosition(attPosX-5, topPosY)
        randAttNameLb:setColor(v[4] or G_ColorWhite)
        self.attContainer:addChild(randAttNameLb,2)

        if self.compareFlag or self:getCardStatus()==2 then
        else
            if v[6] then
                local cfg = mechaVoApi:getCfg("chipAttrList")[v[6]]
                G_addSp(self.attContainer, ccp(G_getPx(randAttNameLb)-G_getW(randAttNameLb)-10,G_getPy(randAttNameLb)-G_getH(randAttNameLb)/2), "mecha_shipIcon"..cfg.shipType..".png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
            end
        end
        
        local randAttValueLb = GetTTFLabelWrap(randAttValueStr, G_getLS(18, 16), CCSizeMake(fontWidth2, 0), textAlign2, kCCVerticalTextAlignmentCenter)
        randAttValueLb:setAnchorPoint(ccp(0, 0.5))
        randAttValueLb:setPosition(attPosX + 5, randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height / 2)
        randAttValueLb:setColor(v[4] or G_ColorWhite)
        self.attContainer:addChild(randAttValueLb,2)

        topPosY = randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height - 20
    end
end

function mechaCpuCardSD:refreshPrContent()
    self.cardVo = mechaVoApi:getCardList(self.id)
    
    local equipPr = self.cardVo:getOtherParam("equipedPr") -- 当前装配的程式
    -- local lbNoOpen = tolua.cast(self.contentBg:getChildByTag(111),"CCLabelTTF")
    -- if G_isNull(lbNoOpen) == false then
    --     lbNoOpen:setVisible(equipPr == nil)
    -- end

    if equipPr == nil then
        if G_isNull(self.menuRefine) == false then
            self.menuRefine:setPositionX(99999)
        end
        if G_isNull(self.baseFunMenu) == false then
            self.baseFunMenu:setPositionX(self.conW*0.5)
        end
    else
        local btnLX, btnRX
        if self:getCardStatus()==2 or self.compareFlag == true or (self.quality < mechaVoApi:getCfg("purifyQuality")) then -- 替换
            btnRX = self.conW*0.5
        else
            btnLX = self.conW*0.5 - 100
            btnRX = self.conW*0.5 + 100
        end
        if G_isNull(self.menuRefine) == false and btnLX then
            self.menuRefine:setPositionX(btnLX)
        end
        if G_isNull(self.baseFunMenu) == false then
            self.baseFunMenu:setPositionX(btnRX)
        end
    end

    -- 当前装配的程式的名字
    local prNameBg = tolua.cast(self.contentBg:getChildByTag(112),"CCSprite")
    if G_isNull(prNameBg) == false then
        prNameBg:setVisible(equipPr ~= nil)
        local prNameLb = tolua.cast(prNameBg:getChildByTag(222),"CCLabelTTF")

        if equipPr ~= nil then
            local showInfo = mechaVoApi:getPrShowInfo(equipPr)
            local prName = ""
            if showInfo then
                prName = showInfo.name
            end
            if G_isNull(prNameLb) == false then
                prNameLb:setString(prName)
            end
        else
            prNameLb:setString(getlocal("alliance_info_content"))
        end
    end

    -- 没装配程式的状态
    local noPrBg = tolua.cast(self.contentBg:getChildByTag(113),"CCSprite")
    if G_isNull(noPrBg) == false then
        noPrBg:setVisible(equipPr == nil)
    end
end

function mechaCpuCardSD:sortByCurEquipCardAtt(attTb)
    local bRet = {}
    local equipId = mechaVoApi:getCpuInfoByPlanId(self.planId, self.cardVo:getPos())
    if equipId then
        local curCardVo = mechaVoApi:getCardList(equipId)
        local curAtt = curCardVo:getAtt()
        local curAttNew = mechaVoApi:formatPlanAtt(curAtt)
        local function getSameOne(v)
            for kk,vv in pairs(attTb) do
                if G_checkIsSameString(v[1], vv[1]) == true then
                    local tmp = vv
                    if v[5] > vv[5] then
                        tmp[4] = G_ColorRedFlower
                    elseif v[5] < vv[5] then
                        tmp[4] = G_ColorEquipGreen
                    elseif v[5] == vv[5] then
                        tmp[4] = ccc3(227,219,100)
                    end
                    table.remove(attTb,kk)
                    return tmp
                end
            end
        end
        for k,v in pairs(curAttNew) do
            local tmp = getSameOne(v)
            if tmp then
                bRet[k] = tmp
            end
        end
        for i=1,4,1 do
            if bRet[i] == nil and attTb[1] then
                bRet[i] = attTb[1]
                table.remove(attTb,1)
            end
        end
    else
        bRet = attTb
    end
    return bRet
end

function mechaCpuCardSD:closeForTwo()
    if self.curEquipDialog and self.curEquipDialog.closeNew then
        self.curEquipDialog:closeNew()
    end
    self:closeNew()
end


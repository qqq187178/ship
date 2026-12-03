
-- 灭世机甲 机甲升级
mechaUpgradeDialog=commonDialog:new()

function mechaUpgradeDialog:new(mechaId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mechaId = mechaId
    nc.nextLv = nil

    G_ap("public/mecha/mechaImage_upgrade")
    return nc
end

function mechaUpgradeDialog:dispose()
    G_displayAllCommonDialog()

    if self.upgradeFlag == true then
        eventDispatcher:dispatchEvent("mecha.main.refresh",{oType="upgrade"})
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    G_rj("public/mecha/mecha_upgradeBg_"..self.mechaId..".jpg")
    G_rp("public/mecha/mechaImage_upgrade")
    self = nil
end

function mechaUpgradeDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaUpgradeDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_upgradeBg_"..self.mechaId..".jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})

    local btnMenu=CCMenu:create()
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    btnMenu:setPosition(0,0)
    self.contentBg:addChild(btnMenu, 2)

    local sx = 25
    local nameBgSp = G_addSp(self.contentBg, ccp(sx, G_SH-85-G_isIPad(0, 85)), "mecha_up_nameBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})
    local nameLb = G_addWrapLb(nameBgSp, ccp(10,G_getH(nameBgSp)-5), mechaVoApi:getMechaNameStr(self.mechaId), G_getLS(26,22), 300, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    self.curLvLb = G_addLb(nameBgSp, ccp(G_getPx(nameLb),5), G_LV()..mechaVoApi:getMechaLv(self.mechaId), G_getLS(22,18), {anchorCcp=ccp(0,0)})
    self.nextLvLb = G_addLb(nameBgSp, ccp(G_getPx(self.curLvLb)+G_getW(self.curLvLb)+5,G_getPy(self.curLvLb)+G_getH(self.curLvLb)/2), "", G_getLS(22,18), {fColor=G_ColorEquipGreen,anchorCcp=ccp(0,0.5)})

    local barPosX, barPosY = sx + 144.5, G_getPy(nameBgSp) - G_getH(nameBgSp) - 25
    local proBgSp = G_addSp(self.contentBg, ccp(barPosX, barPosY), "newUI_proBkg5.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    self.proCur = AddProgramTimer(self.contentBg,ccp(barPosX, barPosY),211,222,"",nil,"newUI_pro51.png",233,nil,nil,nil,nil,3)
    self.proCur:setPercentage(0)
    self.proLbCur = tolua.cast(self.proCur:getChildByTag(222),"CCLabelTTF")
    self.proNext = AddProgramTimer(self.contentBg,ccp(barPosX, barPosY),311,322,nil,nil,"newUI_pro52.png",333,nil,nil,nil,nil,2)
    self.proNext:setPercentage(0)
    -- self.proNext:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(CCFadeTo:create(0.3, 120), CCFadeTo:create(0.3, 255))))

    self:refreshProgramerCur()

    local sy = G_getPy(nameBgSp) - G_getH(nameBgSp) - 80
    local diffY = G_isIPad(10,20)
    self.attTb = {{},{},{}}
    for i=1,3,1 do
        local titleBgSp = G_addSp(self.contentBg, ccp(sx, sy), "mecha_up_titleBg.png", {noTouch=true, anchorCcp=ccp(0,1), childNum=1})
        local titleLb = G_addWrapLb(titleBgSp, ccp(15,G_getH(titleBgSp)/2), getlocal("mecha_upgrade_attTitle"..i), G_getLS(20,16), G_getW(titleBgSp)-30, {fColor=ccc3(255,252,234),anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", isBold=true})
        
        local pointSp = G_addSp(self.contentBg, ccp(G_getPx(titleBgSp)+5, G_getPy(titleBgSp)-G_getH(titleBgSp)-diffY-10), "mecha_up_point.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})

        local wordStr = getlocal("mecha_upgrade_attWord"..i)
        local cfg = mechaVoApi:getUpgradeCfg(self.mechaId,1) -- 只为了取特殊攻击，所以随便传的等级1，别的的地方不要使用
        local attKey = nil
        if i == 3 then
            attKey = "spValue"
            wordStr = getlocal("mecha_upgrade_attackType"..cfg.spType)
        end

        local wordLb = G_addWrapLb(self.contentBg, ccp(G_getPx(pointSp)+G_getW(pointSp)+5,G_getPy(pointSp)), wordStr, G_getLS(20,16), G_getW(titleBgSp)-30, {anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center", isBold=true})

        local curValue = mechaVoApi:getMechaUpgradeAttValue(self.mechaId, mechaVoApi:getUpgradeAttKeyByIdx(i))
        local curAttLb = G_addWrapLb(self.contentBg, ccp(G_getPx(wordLb),G_getPy(wordLb)-G_getH(wordLb)/2-diffY-15), mechaVoApi:formatUpgradeAtt(curValue,attKey), 20, 65, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

        local arrowSp = G_addSp(self.contentBg, ccp(G_getPx(curAttLb)+G_getW(curAttLb)+5, G_getPy(curAttLb)), "newUI_arrow2.png", {scale=0.5,noTouch=true, anchorCcp=ccp(0,0.5), childNum=1})
        arrowSp:setVisible(false)
        
        local nextValue = mechaVoApi:getMechaUpgradeAttValue(self.mechaId, mechaVoApi:getUpgradeAttKeyByIdx(i), self.nextLv)
        local nextAttLb = G_addWrapLb(self.contentBg, ccp(G_getPx(arrowSp)+G_getW(arrowSp)*arrowSp:getScale()+5,G_getPy(arrowSp)), mechaVoApi:formatUpgradeAtt(nextValue,attKey), 20, 65, {fColor=G_ColorEquipGreen, anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})
        if self.nextLv == nil or mechaVoApi:getMechaLv(self.mechaId) == self.nextLv then
            nextAttLb:setVisible(false)
        end

        self.attTb[i][1] = arrowSp
        self.attTb[i][2] = nextAttLb
        self.attTb[i][3] = curAttLb

        sy = G_getPy(curAttLb) - G_getH(curAttLb) - diffY
    end

    self:initBottomContent()    
end

local upgradeNeedProp = FormatItem(mechaVoApi:getCfg("upgradeNeedProp"),nil,true)
local goldTrans = mechaVoApi:getCfg("goldTrans")
local propListCfg = mechaVoApi:getCfg("propList")

function mechaUpgradeDialog:computeNextLv(addExp)
    local cur = mechaVoApi:getMechaLv(self.mechaId)
    local lvUpCfg = mechaVoApi:getCfg("mechaLevel")[self.mechaId]
    local maxLv = lvUpCfg[#lvUpCfg].mLevel
    local bRet = nil
    if cur >= maxLv then
        return bRet
    end
    local startLv = cur + 1
    local curExp = mechaVoApi:getMechaCurExp(self.mechaId)
    local exp = 0
    for lv = startLv, maxLv, 1 do
        exp = exp + lvUpCfg[lv].expNeed
        if (addExp + curExp) >= exp then
            -- 经验够升到此等级
            bRet = lv
        else
            do break end
        end
    end
    if bRet then
        bRet = bRet - cur
    end
    return bRet
end

function mechaUpgradeDialog:refreshNextLvInfo(addExp)
    if mechaVoApi:getMechaLv(self.mechaId) >= mechaVoApi:getMechaMaxLv(self.mechaId) then
        if G_isNull(self.nextLvLb) == false then
            self.nextLvLb:setString("    "..getlocal("donatePointMax"))
            self.nextLvLb:setColor(G_ColorWhite)
            self.nextLvLb:setPositionX(G_getPx(self.curLvLb)+G_getW(self.curLvLb)+5)
        end
        for k,v in pairs(self.attTb) do
            if G_isNull(v[1])==false and G_isNull(v[2])==false then
                v[1]:setVisible(false)
                v[2]:setVisible(true)
                v[2]:setString("")
                v[2]:setColor(G_ColorWhite)
            end
        end
        do return end
    end
    self.nextLv = self:computeNextLv(addExp)
    local upFlag = self.nextLv ~= nil
    if G_isNull(self.nextLvLb) == false then
        self.nextLvLb:setString(upFlag == true and "+"..self.nextLv or "")
        self.nextLvLb:setPositionX(G_getPx(self.curLvLb)+G_getW(self.curLvLb)+5)
    end
    for k,v in pairs(self.attTb) do
        if G_isNull(v[1])==false and G_isNull(v[2])==false then
            v[1]:setVisible(upFlag)
            v[2]:setVisible(upFlag)
            local nextValue = mechaVoApi:getMechaUpgradeAttValue(self.mechaId, mechaVoApi:getUpgradeAttKeyByIdx(k), mechaVoApi:getMechaLv(self.mechaId)+(self.nextLv or 0))
            v[2]:setString(mechaVoApi:formatUpgradeAtt(nextValue,mechaVoApi:getUpgradeAttKeyByIdx(k)))
        end
    end
    self:refreshProgramerNext(addExp)
end

function mechaUpgradeDialog:refreshCurLvInfo()
    self.curLvLb:setString(G_LV()..mechaVoApi:getMechaLv(self.mechaId))
    for k,v in pairs(self.attTb) do
        local curValue = mechaVoApi:getMechaUpgradeAttValue(self.mechaId, mechaVoApi:getUpgradeAttKeyByIdx(k))
        if G_isNull(v[3])==false then
            v[3]:setString(mechaVoApi:formatUpgradeAtt(curValue,mechaVoApi:getUpgradeAttKeyByIdx(k)))
        end
    end
end

function mechaUpgradeDialog:refreshProgramerCur()
    if self.proCur and G_isNull(self.proCur) == false then
        if mechaVoApi:getMechaLv(self.mechaId) >= mechaVoApi:getMechaMaxLv(self.mechaId) then
            self.proCur:setPercentage(100)
            if self.proLbCur and G_isNull(self.proLbCur) == false then
                self.proLbCur:setString(getlocal("donatePointMax"))
            end
            do return end
        end
        local curExp = mechaVoApi:getMechaCurExp(self.mechaId)
        local nextNeedExp = mechaVoApi:getMechaUpgradeNeedExp(self.mechaId)
        self.proCur:setPercentage(curExp/nextNeedExp*100)
        if self.proLbCur and G_isNull(self.proLbCur) == false then
            self.proLbCur:setString(getlocal("ac_redbagback_lb3",{curExp,nextNeedExp}))
        end
    end
end

function mechaUpgradeDialog:refreshProgramerNext(addExp)
    local curExp = mechaVoApi:getMechaCurExp(self.mechaId)
    local nextNeedExp = mechaVoApi:getMechaUpgradeNeedExp(self.mechaId)
    if addExp then
        curExp = curExp + addExp
    end
    if self.proNext and G_isNull(self.proNext) == false then
        self.proNext:setPercentage(curExp/nextNeedExp*100)
    end
end

function mechaUpgradeDialog:getAddExp(idx, num)
    if idx == 5 then
        return num * goldTrans[1]
    else
        return num * propListCfg[upgradeNeedProp[idx].key].exp
    end
end

function mechaUpgradeDialog:initBottomContent()

    local bottomBgSp = G_addScale9Sp(self.contentBg, ccp(G_SW/2,0), "mecha_up_bottomBg.png", CCRect(10, 0, 2, 270), CCSizeMake(G_SW,270), {anchorCcp=ccp(0.5,0), childNum=3})

    local bgWidth = G_getW(bottomBgSp)
    local bgHeight = G_getH(bottomBgSp)
    local iconPosY = bgHeight - 65

    local slider
    local fleetNumLb
    local selectNumTb = {0,0,0,0}

    local propNum = SizeOfTable(upgradeNeedProp)
    local posXTb = G_getIconSequencePosx(2,(G_SW-100)/propNum,G_SW/2,propNum)
    local iconHeight = 80
    local selectIdx = 1
    if otherGuideMgr and otherGuideMgr.isGuiding == true then
        selectIdx = 3
    end
    local selectPropNumTb = {}

    local selectBorderSp = G_addSp(bottomBgSp, ccp(posXTb[selectIdx],iconPosY), "mecha_up_selectBorder.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10})

    local function refreshPropNum()
        if G_isNull(fleetNumLb) == false then
            -- if selectIdx == 5 then
            --     fleetNumLb:setString(FormatNumber(selectNumTb[selectIdx]*goldTrans[2]))
            -- else
                fleetNumLb:setString(selectNumTb[selectIdx])
            -- end
        end
        local propNumLb = selectPropNumTb[selectIdx]
        if propNumLb and G_isNull(propNumLb) == false then
            propNumLb:setString(getlocal("ac_redbagback_lb3",{selectNumTb[selectIdx],self:getPropMaxNum(selectIdx)}))
        end
        self:refreshNextLvInfo(self:getAddExp(selectIdx, selectNumTb[selectIdx]))
    end

    local function refreshSlider()
        if G_isNull(slider) == false then
            slider:setValue(selectNumTb[selectIdx])
            slider:setMaximumValue(self:getMaxNum(selectIdx))
        end
    end

    local function clickPropHandler(idx)
        selectNumTb = {0,0,0,0}
        refreshPropNum()
        if selectIdx == nil or selectIdx ~= idx then
            selectIdx = idx
            selectBorderSp:setPositionX(idx==5 and bgWidth-80 or posXTb[idx])
            refreshSlider()
            return false
        elseif selectIdx == idx then
            return true
        end
    end
    for k,v in pairs(upgradeNeedProp) do
        local function clickItem()
            return clickPropHandler(k)
        end
        local itemSp = G_addItem(bottomBgSp, self.layerNum, ccp(posXTb[k],iconPosY), iconHeight, v, {touchNum=4, numSize=18, callFun=clickItem,anchorCcp=ccp(0.5,0.5), isShowNum=false, isHideInfoPanelNum=true})
        local numLb = G_addLb(bottomBgSp, ccp(G_getPx(itemSp),G_getPy(itemSp)-iconHeight/2-5), getlocal("ac_redbagback_lb3",{selectNumTb[k],self:getPropMaxNum(k)}), 20, {anchorCcp=ccp(0.5,1)})
        table.insert(selectPropNumTb, numLb)
    end

    -- local lineSp = G_addSp(bottomBgSp, ccp(485, bgHeight-80), "newUI_line.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    -- lineSp:setScaleX(0.25)
    -- lineSp:setRotation(90)

    -- local function clickGoldHandler()
    --     clickPropHandler(5)
    -- end
    
    -- local goldSp = G_addSp(bottomBgSp, ccp(bgWidth-80,iconPosY), "newUI_resIcon_gold.png", {layerNum=self.layerNum, touchNum=4, callFun=clickGoldHandler, anchorCcp=ccp(0.5,0.5), childNum=2})
    -- goldSp:setScale(iconHeight/G_getH(goldSp))
    -- local goldBgSp = G_addSp(bottomBgSp, ccp(G_getPx(goldSp),G_getPy(goldSp)), "iconBg_blue.png", {scale=iconHeight/100, noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
    -- local goldNumLb = G_addLb(bottomBgSp, ccp(G_getPx(goldBgSp)+iconHeight/2,G_getPy(goldBgSp)-iconHeight/2+5), "x"..FormatNumber(playerVoApi:getGold()), 20, {childNum=3,anchorCcp=ccp(1,0)})
    -- G_addWrapLb(bottomBgSp, ccp(G_getPx(goldBgSp),G_getPy(goldBgSp)-iconHeight/2-2), getlocal("mecha_upgrade_goldToExp",{FormatNumber(goldTrans[1]),FormatNumber(goldTrans[2])}), G_getLS(18,15), G_SW-G_getPx(lineSp)-10, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    local editXBox
    local function clickNumBg()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if G_isNull(editXBox) == false then
            editXBox:setVisible(true)
        end
    end

    local numBg = LuaCCSprite:createWithSpriteFrameName("newUI_numBkg.png",clickNumBg)
    numBg:setAnchorPoint(ccp(0,0.5))
    numBg:setPosition(bgWidth-135, 100)
    numBg:setTouchPriority(-(self.layerNum-1)*20-6)
    bottomBgSp:addChild(numBg)

    fleetNumLb = GetTTFLabelWrap(selectNumTb[selectIdx],22,CCSizeMake(numBg:getContentSize().width-10,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    fleetNumLb:setAnchorPoint(ccp(0.5,0.5))
    fleetNumLb:setPosition(getCenterPoint(numBg))
    numBg:addChild(fleetNumLb)

    local function clickEditBox(fn,eB,str,type)
        local num = tonumber(eB:getText())
        if type==1 then  --检测文本内容变化
            local num1 = tonumber(str)
            if num1 then
                if num1<1 then
                    num1 = 0
                end
            else
                num1 = 0
            end
            eB:setText(num1)
        elseif type==2 then
            eB:setVisible(false)
            if num then
                if G_isNull(slider) == false then
                    slider:setValue(num)
                end
            end
        end 
    end

    local numBgTmp = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_numBkg.png",CCRect(49,17,2,2),function()end)
    numBgTmp:setContentSize(numBg:getContentSize())
    editXBox=CCEditBox:createForLua(CCSize(numBgTmp:getContentSize().width,numBgTmp:getContentSize().height),numBgTmp,nil,nil,clickEditBox)
    editXBox:setPosition(ccp(G_getPx(numBg)+G_getW(numBg)/2,G_getPy(numBg)))
    if G_isIOS()==true then
        editXBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editXBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    editXBox:setText(selectNumTb[selectIdx])
    editXBox:setVisible(false)
    bottomBgSp:addChild(editXBox,3,55001)

    local function sliderTouch(handler,object)
        if slider then
            local num = math.floor(slider:getValue())
            selectNumTb[selectIdx] = num
            refreshPropNum()
        end
    end
    local spBg =CCSprite:createWithSpriteFrameName("newUI_proBkg.png")
    local spPr =CCSprite:createWithSpriteFrameName("newUI_pro.png")
    local spPr1 =CCSprite:createWithSpriteFrameName("newUI_pro3.png")
    slider = LuaCCControlSlider:create(spBg,spPr,spPr1,sliderTouch)
    slider:setTouchPriority(-(self.layerNum-1)*20-3)
    slider:setIsSallow(true)
    slider:setMinimumValue(0)

    local sy=G_getPy(numBg)

    slider:setMinimumValue(0)
    slider:setMaximumValue(self:getMaxNum(selectIdx))
    slider:setPosition(ccp(255,sy))
    slider:setTag(99)
    bottomBgSp:addChild(slider,2)
  
    local function touchAdd()
        slider:setValue(slider:getValue()+1)
    end

    local function touchMinus()
        if slider:getValue()-1>=0 then
            slider:setValue(slider:getValue()-1)
        end
    end

    local addSp=LuaCCSprite:createWithSpriteFrameName("newUI_plusBtn.png",touchAdd)
    addSp:setPosition(ccp(slider:getPositionX()+slider:getContentSize().width/2+40,sy))
    bottomBgSp:addChild(addSp,5)
    addSp:setTouchPriority(-(self.layerNum-1)*20-4)

    local minusSp=LuaCCSprite:createWithSpriteFrameName("newUI_minBtn.png",touchMinus)
    minusSp:setPosition(ccp(slider:getPositionX()-slider:getContentSize().width/2-40,sy))
    bottomBgSp:addChild(minusSp,5)
    minusSp:setTouchPriority(-(self.layerNum-1)*20-4)

    slider:setValue(selectNumTb[selectIdx])

    local function upgradeHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if mechaVoApi:getMechaStatus(self.mechaId) == 3 then
            G_showTipsDialog(getlocal("backstage37024"))
            do return end
        end
        if mechaVoApi:getMechaLv(self.mechaId) >= mechaVoApi:getMechaMaxLv(self.mechaId) then
            G_showTipsDialog(getlocal("mecha_upgrade_prompt5"))
            do return end
        end
        local function requestCallBack(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                self.upgradeFlag = true
                G_showTipsDialog(getlocal("mecha_upgrade_prompt4"))
                local nextLv = tonumber(self.nextLvLb:getString())
                if nextLv and nextLv > 0 then -- 升级了播放特效
                    self:showUpAction()
                end
                if G_isNull(slider) == false then
                    slider:setValue(0)
                end
                self:refreshCurLvInfo()
                self:refreshProgramerCur()
                self:refreshNextLvInfo(self:getAddExp(selectIdx, selectNumTb[selectIdx]))
                refreshSlider()
            end
        end

        local function confirm()
            local res = {}
            local key = upgradeNeedProp[selectIdx].key -- selectIdx == 5 and "gold" or 
            res[key] = selectNumTb[selectIdx] -- selectIdx == 5 and selectNumTb[selectIdx]*goldTrans[2] or 
            socketHelper:mechaLvUp(requestCallBack,self.mechaId,res)
            if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 185 then
                otherGuideMgr:toNextStep()
            end
        end
        local num1,num2 = selectNumTb[selectIdx],mechaUpgradeDialog:getAddExp(selectIdx, selectNumTb[selectIdx])
        local str = getlocal("mecha_upgrade_prompt2",{num1,num2})
        -- if selectIdx == 5 then
        --     str = getlocal("mecha_upgrade_prompt3",{FormatNumber(num1*goldTrans[2]),num2})
        -- end
        if num1 > 0 then
            if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 185 then
                confirm()
                do return end
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirm,getlocal("dialog_title_prompt"),str,nil,self.layerNum+1)
        else
            G_showTipsDialog(getlocal("mecha_upgrade_prompt6"))
        end
    end
    local upgradeItem=GetButtonItem6("newUI_btn8.png",upgradeHandler,getlocal("upgrade"),G_getLS(28,24))
    upgradeItem:setAnchorPoint(ccp(0.5,0.5))
    upgradeItem:setPosition(bottomBgSp:getContentSize().width/2,35)
    upgradeItem:setScale(0.7)

    -- local function toMaxHandler()
    --     if G_checkClickEnable()==false then
    --         do return end
    --     else
    --         base.setWaitTime=G_getCurDeviceMillTime()
    --     end
    --     PlayEffect(audioCfg.mouseClick)
    --     if mechaVoApi:getMechaLv(self.mechaId) >= mechaVoApi:getMechaMaxLv(self.mechaId) then
    --         G_showTipsDialog(getlocal("mecha_upgrade_prompt5"))
    --         do return end
    --     end
    --     if slider then
    --         slider:setValue(self:getMaxNum(selectIdx))
    --     end
    -- end
    -- local toMaxItem=GetButtonItem6("newUI_btn7.png",toMaxHandler,getlocal("tender_task_do_oneKey"),G_getLS(28,24))
    -- toMaxItem:setAnchorPoint(ccp(0.5,0.5))
    -- toMaxItem:setPosition(bottomBgSp:getContentSize().width*3/4-15,G_getPy(upgradeItem))
    -- toMaxItem:setScale(0.7)

    local btnMenu=CCMenu:createWithItem(upgradeItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority((-(self.layerNum-1)*20-6))
    bottomBgSp:addChild(btnMenu)

    if otherGuideMgr and otherGuideMgr.isGuiding == true and otherGuideMgr.curStep == 184 then
        slider:setValue(self:getPropMaxNum(selectIdx))
        otherGuideMgr:toNextStep()
    end
end

function mechaUpgradeDialog:getMaxNum(idx)
    local bRet = self:getPropMaxNum(idx)
    local maxLvNeedExp = mechaVoApi:getMechaUpgradeMaxNeedExp(self.mechaId)
    local needNum = 0
    if idx == 5 then
        needNum = math.ceil(maxLvNeedExp/goldTrans[1])
    else
        local cfg = propListCfg[upgradeNeedProp[idx].key]
        needNum = math.ceil(maxLvNeedExp/cfg.exp)
    end
    return math.min(needNum, bRet)
end

function mechaUpgradeDialog:getPropMaxNum(idx)
    local bRet = 0
    if idx == 5 then
        local num = playerVoApi:getGold()
        bRet = math.floor(num/goldTrans[2])
    else
        bRet = mechaVoApi:getStorePropList(upgradeNeedProp[idx].key)
    end
    return bRet
end

function mechaUpgradeDialog:showUpAction()
    G_addOneEff(self.contentBg, ccp(G_SW, 270), 10, "mecha_upgrade_eff", {anchorCcp=ccp(1,0.05),scale=2,isOne=true,delay=0.1,childNum=20,blendInfo={GL_SRC_ALPHA,GL_ONE}})
end

function mechaUpgradeDialog:showCompleted()
    G_hideAllCommonDialog(self)
end

function mechaUpgradeDialog:initTableView()
    
end



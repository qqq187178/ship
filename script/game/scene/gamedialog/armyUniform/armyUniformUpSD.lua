
-- 军装扩展 仿生聚能小界面
armyUniformUpSD=newSmallDialog:new()

function armyUniformUpSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/armyUniform/armyUniformTechImages")
    return nc
end

function armyUniformUpSD:disposeOther()
    G_rp("public/armyUniform/armyUniformTechImages")
    if self.operateFlag == true then
        eventDispatcher:dispatchEvent("armyUniform.plan.refresh")
    end
end

function armyUniformUpSD:initOtherParams(params)
    if params and params.aumVo then
        self.uniformVo = params.aumVo
    end
end

function armyUniformUpSD:initContent()

    local bgWidth = self.conW
    local bgHeight = self.conH
    
    local yDiff = 10
    
    self.iconSp = armyUniformVoApi:getIconSp(self.uniformVo, {bg = 1})
    self.iconSp:setAnchorPoint(ccp(0.5, 1))
    self.iconSp:setPosition(bgWidth / 2, bgHeight - 25)
    self.contentBg:addChild(self.iconSp)

    local uniformCfg = armyUniformVoApi:getUniformCfg(self.uniformVo.key)
    
    local nameLb = G_addWrapLb(self.contentBg, ccp(self.iconSp:getPositionX(), self.iconSp:getPositionY() - self.iconSp:getContentSize().height - yDiff), armyUniformVoApi:getUniformNameStr(self.uniformVo, true), G_getLS(20, 16), 400, {anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1, fColor=G_AccessoryColorTb[uniformCfg.quality]})
    
    self.powerLb = G_addWrapLb(self.contentBg, ccp(nameLb:getPositionX(), nameLb:getPositionY() - nameLb:getContentSize().height - yDiff), getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(self.uniformVo)}), G_getLS(20, 16), G_getW(nameLb), {anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1})

    local function clickBaseWallHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        armyUniformVoApi:showUniformUpRewardSD(self.layerNum, self, armyUniformVoApi:getUpRewardWallId())
    end
    local wallTouchSp = G_addSp(self.contentBg, ccp(self.conW-75,self.conH-170), "aum_info_baseWallBtn.png", {layerNum=self.layerNum, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=2, callFun=clickBaseWallHandler})

    self:initUpContent()
end

function armyUniformUpSD:initUpContent(flagTb, advFlag)

    if G_isNull(self.dialogLayer) == true then
        do return end
    end

    if G_isNull(self.upNode) == false then
        self.upNode:removeFromParentAndCleanup(true)
        self.upNode = nil
    end

    self.uniformVo = armyUniformVoApi:getUniformVo(self.uniformVo.id)

    if G_isNull(self.powerLb) == false then
        self.powerLb:setString(getlocal("alliance_boss_degree", {armyUniformVoApi:getUniformPower(self.uniformVo)}))
    end

    if advFlag == true and self.iconSp ~= nil then
        self.iconSp:removeFromParentAndCleanup(true)

        self.iconSp = armyUniformVoApi:getIconSp(self.uniformVo, {bg = 1})
        self.iconSp:setAnchorPoint(ccp(0.5, 1))
        self.iconSp:setPosition(self.conW / 2, self.conH - 25)
        self.contentBg:addChild(self.iconSp)
    end

    self.upNode = CCNode:create()
    self.upNode:setPosition(0, 0)
    self.contentBg:addChild(self.upNode, 2)

    local isMax = armyUniformVoApi:checkUpMax(self.uniformVo)

    local attBg = G_addScale9Sp(self.upNode, ccp(self.conW/2, self.conH-275), "newUI_bkg9.png", CCRect(13, 13, 2, 2), CCSizeMake(524,160), {anchorCcp=ccp(0.5,1), childNum=1})

    if flagTb then
        for k, v in pairs(flagTb) do
            if v == 1 then
                G_addOneEff(attBg, ccp(G_getW(attBg)/2, G_getH(attBg)-20-40*(k-1)), 10, "aum_info_lineEff", {anchorCcp=ccp(0.5,0.5),delay = 0.1, childNum=10,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
            end
        end
    end

    local fixAttBgSp = G_addSp(attBg, ccp(G_getW(attBg)/2,G_getH(attBg)), "aum_info_attGrayBg.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=2})

    local uniformCfg = armyUniformVoApi:getUniformCfg(self.uniformVo.key)

    local fixAttNameStr, fixAttValueStr = armyUniformVoApi:getFixAttUp(self.uniformVo, true)
    local fixAttNameLb = G_addWrapLb(fixAttBgSp, ccp(110, G_getH(fixAttBgSp)/2), fixAttNameStr, G_getLS(20, 16), 200, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1, })
    local fixAttValueLb = G_addWrapLb(fixAttBgSp, ccp(G_getPx(fixAttNameLb)+G_getW(fixAttNameLb), G_getH(fixAttBgSp)/2), fixAttValueStr, G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="right",lbTypeV="center", childNum=1, })
    
    local curLvLimit = armyUniformVoApi:getUpLvLimit(self.uniformVo)
    local lvLimitLb = G_addWrapLb(attBg, ccp(G_getPx(fixAttNameLb), G_getH(attBg)-60), getlocal("armyUniformUp_lvMax"), G_getLS(20, 16), 200, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1})
    local curLvLimitLb = G_addWrapLb(attBg, ccp(G_getPx(lvLimitLb)+G_getW(lvLimitLb), G_getPy(lvLimitLb)), "+"..curLvLimit, G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="right",lbTypeV="center", childNum=1})

    local warAttBgSp = G_addScale9Sp(attBg, ccp(G_getW(attBg)/2, G_getH(attBg)-80), "newUI_bkg6.png", CCRect(13, 13, 2, 2), CCSizeMake(G_getW(attBg),40), {anchorCcp=ccp(0.5,1), childNum=1})

    G_addSp(attBg, ccp(10,G_getPy(lvLimitLb)), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
    G_addSp(attBg, ccp(10,G_getH(attBg)-100), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
    G_addSp(attBg, ccp(25,G_getH(attBg)-100), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
    G_addSp(attBg, ccp(10,G_getH(attBg)-140), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
    G_addSp(attBg, ccp(25,G_getH(attBg)-140), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
    G_addSp(attBg, ccp(40,G_getH(attBg)-140), "aum_up_bluePoint.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})

    local curWarAttTb = armyUniformVoApi:getUpWarLvAttTb(self.uniformVo)
    for k, v in pairs(curWarAttTb) do
        local attNameLb = G_addWrapLb(attBg, ccp(G_getPx(fixAttNameLb), G_getH(attBg)-100-40*(k-1)), v.name, G_getLS(20, 16), 200, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=3})
        G_addWrapLb(attBg, ccp(G_getPx(attNameLb)+G_getW(attNameLb), G_getPy(attNameLb)),"+"..v.valueStr, G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="right",lbTypeV="center", childNum=3})
    end

    -- 未满级
    if armyUniformVoApi:checkUpMax(self.uniformVo) == false then

        local newVo = G_clone(self.uniformVo)
        local upCfg = nil
        local costItem = nil
        local changeFlag = {1,0,0,0} -- 第一位固定属性必定变化
        -- 需要进阶时，不显示进度条
        if armyUniformVoApi:checkUpNeedAdvance(self.uniformVo) == true then
            newVo.upAdv = newVo.upAdv + 1
            upCfg = armyUniformVoApi:getUpCfg("ranklist")[armyUniformVoApi:getUniformPartId(newVo)][newVo.upAdv]
            costItem = FormatItem(upCfg.adv,nil,true)[1]
        else
            newVo.upLv = newVo.upLv + 1
            upCfg = armyUniformVoApi:getUpCfg("lvList")[armyUniformVoApi:getUniformPartId(newVo)][newVo.upLv + 1]
            costItem = FormatItem(upCfg.need,nil,true)[1]

            local percent = armyUniformVoApi:getUpAdvPercent(self.uniformVo)
            if percent then
                percent = percent * 100

                local barSp = AddProgramTimer(self.upNode,ccp(self.conW/2, self.conH-250),211,222,nil,"aum_info_barBg.png","aum_info_bar.png",233,nil,nil,nil,nil,3)
                barSp:setPercentage(percent)

                local lbBg = G_addSp(self.upNode, ccp(self.conW/2-215,self.conH-235), "aum_info_barLbBg.png", {noTouch=true, anchorCcp=ccp(0,0), childNum=2})
                G_addLb(lbBg, ccp(5,G_getH(lbBg)/2), percent.."%", 18, {anchorCcp=ccp(0,0.5), childNum=1, fColor=G_newGoldColor})

                local effPx = self.conW/2 - 216 + 431*percent/100
                G_addOneEff(self.upNode, ccp(effPx, G_getPy(barSp)), 10, "aum_info_barEff", {anchorCcp=ccp(0.285,0.5),delay = 0.1, childNum=10,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end

        local _, newFixValueStr = armyUniformVoApi:getFixAttUp(newVo, true)
        
        local fixArrowSp = G_addSp(fixAttBgSp, ccp(G_getPx(fixAttValueLb)+G_getW(fixAttValueLb)+10, G_getH(fixAttBgSp)/2), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, scale=0.4})
        G_addWrapLb(fixAttBgSp, ccp(G_getPx(fixArrowSp)+G_getW(fixArrowSp)*0.4+10, G_getH(fixAttBgSp)/2), newFixValueStr, G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1, fColor=G_ColorEquipGreen})

        local newLvLimit = armyUniformVoApi:getUpLvLimit(newVo)
        if newLvLimit > curLvLimit then
            local limitArrowSp = G_addSp(attBg, ccp(G_getPx(fixArrowSp), G_getPy(curLvLimitLb)), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, scale=0.4})
            G_addWrapLb(attBg, ccp(G_getPx(limitArrowSp)+G_getW(limitArrowSp)*0.4+10, G_getPy(curLvLimitLb)), "+"..newLvLimit, G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1, fColor=G_ColorEquipGreen})

            changeFlag[2] = 1
        end

        local newWarAttTb = armyUniformVoApi:getUpWarLvAttTb(newVo)
        for k, v in pairs(newWarAttTb) do
            if (curWarAttTb[k] ~= nil and v.value > curWarAttTb[k].value) or (curWarAttTb[k] == nil  and v.value > 0) then
                local attArrowSp = G_addSp(attBg, ccp(G_getPx(fixArrowSp), G_getH(attBg)-100-40*(k-1)), "newUI_arrow2.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2, scale=0.4})
                G_addWrapLb(attBg, ccp(G_getPx(attArrowSp)+G_getW(attArrowSp)*0.4+10, G_getPy(attArrowSp)), "+"..v.valueStr, G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=3, fColor=G_ColorEquipGreen})
                changeFlag[k + 2] = 1
            end
        end

        local function clickHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local oType = armyUniformVoApi:checkUpNeedAdvance(self.uniformVo) == true and 2 or 1
            local function upCallBack()
                G_showLoginLoading()
                self.operateFlag = true
                self:initUpContent(changeFlag, oType == 2)
                G_cancleLoginLoading()
            end
            armyUniformVoApi:requestUniformUp(upCallBack, self.uniformVo.id, oType)
        end
        local btnStr = armyUniformVoApi:checkUpNeedAdvance(self.uniformVo) == true and getlocal("super_weapon_lvUp") or getlocal("upgradeBuild")
        local confirmItem, confirmMenu = G_addBtn(self.upNode, self.layerNum, ccp(0,0), btnStr, "newUI_btn4.png","newUI_btn4.png", clickHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=3})
        confirmItem:setPosition(self.conW/2, 40)

        local iconH = 40
        local costItemSp = G_addItem(self.upNode, self.layerNum, ccp(G_getPx(confirmItem)-50,G_getPy(confirmItem)+G_getH(confirmItem)/2+15), iconH, costItem, {anchorCcp=ccp(1,0),touchNum=3,isShowNum=false,isHideInfoPanelNum=true, isNoBg=true})

        local costNumStr = getlocal("ac_redbagback_lb3",{FormatNumber(armyUniformVoApi:getPropList(costItem.key)), FormatNumber(costItem.num)})
        local costNumLb = G_addLb(self.upNode, ccp(G_getPx(costItemSp)+15,G_getPy(costItemSp)+iconH/2), costNumStr, 20, {anchorCcp=ccp(0,0.5), childNum=1})
        if armyUniformVoApi:getPropList(costItem.key) < costItem.num then
            costNumLb:setColor(G_ColorRed)
            confirmItem:setEnabled(false)
        end

        local function clickPropAddHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local wayList = {}
            if costItem.key == "p10" then
                table.insert(wayList, "vipShop")
                table.insert(wayList, "dailyTask")
                table.insert(wayList, "gemsShop")
            elseif costItem.key == "p11" then
                table.insert(wayList, "vipShop")
            end
            G_showPropGetWaySD(self.layerNum+1, self, costItem, wayList)
        end
        local itemAddBtnItem = GetButtonItem6("newUI_plusBtn.png",clickPropAddHandler)
        confirmMenu:addChild(itemAddBtnItem)
        itemAddBtnItem:setAnchorPoint(ccp(0,0.5))
        itemAddBtnItem:setPosition(G_getPx(costNumLb)+G_getW(costNumLb)+15, G_getPy(costNumLb))
    else
        if G_isNull(fixAttValueLb) == false then
            G_addSp(fixAttBgSp, ccp(G_getPx(fixAttValueLb)+G_getW(fixAttValueLb)+25, G_getH(fixAttBgSp)/2), "eliteShip_max.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
        end

        if G_isNull(curLvLimitLb) == false then
            G_addSp(attBg, ccp(G_getPx(curLvLimitLb)+G_getW(curLvLimitLb)+25, G_getPy(curLvLimitLb)), "eliteShip_max.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
        end

        for k, v in pairs(curWarAttTb) do
            G_addSp(attBg, ccp(G_getPx(fixAttNameLb)+200+80+25, G_getH(attBg)-100-(k-1)*40), "eliteShip_max.png", {noTouch=true, anchorCcp=ccp(0,0.5), childNum=2})
        end
    end
end




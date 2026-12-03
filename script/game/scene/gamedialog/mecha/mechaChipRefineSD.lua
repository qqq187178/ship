
-- 机甲芯片改造 芯片属性洗练弹板
mechaChipRefineSD=newSmallDialog:new()

function mechaChipRefineSD:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.cellHeight = 100
    nc.eachLineNum = 5
    nc.tvW = 540

    nc.selectPrId = nil
    nc.closeCallBack = callBack

    -- {词条key=位置}
    self.lockAttInfo = {} -- 把锁定词条的位置临时保存下来
    return nc
end

function mechaChipRefineSD:disposeOther()
    self.lockAttInfo = {}
end

function mechaChipRefineSD:initOtherParams(params)
    if params.chipId then -- 芯片id
        self.id = params.chipId
        self.cardVo = mechaVoApi:getCardList(self.id)
        self.cardKey = self.cardVo:getCid()
    end
end

-- 芯片图标、名字、装配芯片等
function mechaChipRefineSD:addChipInfo()
    local posX = self.dialogWidth/2
    local posY = self.dialogHeight - 60
    local cellBgSp = G_addSp(self.bgLayer, ccp(posX,posY), "mecha_cardCellBg1.png", {noTouch=true, anchorCcp=ccp(0.5,1), childNum=1})

    local iconSp = mechaVoApi:getCardSp(self.id)
    iconSp:setPosition(G_getW(cellBgSp)/2,G_getH(cellBgSp)/2)
    iconSp:setScale(100/G_getH(iconSp))
    cellBgSp:addChild(iconSp)

    local cfg = mechaVoApi:getCardCfg(self.cardKey)
    self.quality = cfg.quality

    if self.cardVo and self.cardVo:getPlan() then
        local planIdBgSp = G_addSp(cellBgSp, ccp(G_getW(cellBgSp),G_getH(cellBgSp)), "mecha_card_planBg.png", {noTouch=true, anchorCcp=ccp(1,1), childNum=1})
        G_addLb(planIdBgSp, ccp(G_getW(planIdBgSp)-2,G_getH(planIdBgSp)-2), self.cardVo:getPlan(), 18, {anchorCcp=ccp(1,1)})
    end

    posY = posY - G_getH(cellBgSp) - 5
    local nameLb = G_addWrapLb(self.bgLayer, ccp(posX, posY), mechaVoApi:getCardName(self.cardKey), G_getLS(20,16), self.dialogWidth-20,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top",childNum=3})
    
    local equipPr = self.cardVo:getOtherParam("equipedPr")
    if equipPr then
        posY = posY - G_getH(nameLb) - 5
        local proCfg = mechaVoApi:getPrCfg(equipPr)
        local prNameBg = G_addSp(self.bgLayer, ccp(posX,posY), "mechaCR_titleBg"..proCfg.quality..".png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=3})
        local showInfo = mechaVoApi:getPrShowInfo(equipPr)
        local lbColor = proCfg.quality == 3 and ccc3(255, 255, 255) or ccc3(255, 252, 218)
        local prNameLb = G_addWrapLb(prNameBg, ccp(G_getW(prNameBg)/2, 25), showInfo.name, G_getLS(20,16), G_getW(prNameBg),{anchorCcp=ccp(0.5,0.5),lbType="center",fColor = lbColor})
    end
end

function mechaChipRefineSD:initContent()
    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})

    local curAtt = mechaVoApi:formatPlanAtt(self.cardVo:getAtt()) -- 芯片当前生效的属性
    for k, v in pairs(curAtt) do
        local lockAttKey = v[6]
        local isLock = self:checkIsLock(lockAttKey)
        if isLock == true then
            self.lockAttInfo[lockAttKey]=k
        end
    end

    -- 芯片信息展示
    self:addChipInfo()
    
    -- 属性展示
    self:refreshAttInfo()
    -- 箭头
    local arrowSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-415), "newUI_arrow2.png", {scale=0.5,noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})
    -- 按钮
    self:refreshFuncBtn()
end

function mechaChipRefineSD:refreshFuncBtn()
    if self.btnContainer then
        self.btnContainer:removeFromParentAndCleanup(true)
        self.btnContainer = nil
    end
    self.btnContainer = CCLayer:create()
    self.btnContainer:setAnchorPoint(ccp(0,0))
    self.btnContainer:setPosition(0, 0)
    self.bgLayer:addChild(self.btnContainer, 2)

    self.cardVo = mechaVoApi:getCardList(self.id)

    local btnY = 60
    local function refreshCallBack()
        if self.closeCallBack then
            self.closeCallBack()
        end
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshChipInfo()
        end
    end
    local function btnHandler(tag, obj)
        local timeInterval = 1000
        if tag == 1 then
            timeInterval = 2000
        end
        if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=timeInterval then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 洗练
            local leftRefineTime = self.cardVo:getOtherParam("refineTime") or 0 -- 已经消耗的洗练次数次数

            -- 剩余洗练次数不足
            if leftRefineTime <= 0 then
                G_showTipsDialog(getlocal("mechaCR_tip_refineLimit"))
                do return end
            end

            local costProp = mechaVoApi:getRefineCostProp()
            local leftPNum = mechaVoApi:getStorePropList(costProp.key) -- 剩余洗练道具数量
            local needNum = self:getCostPNum()
            -- 需要消耗的道具不够
            if needNum > leftPNum then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {costProp.name}))
                do return end
            end

            local function refineEnd()
                -- 特效
                self:playRefineEff(refreshCallBack)
            end
            mechaVoApi:refineAtt(self.id, refineEnd)
        elseif tag == 2 then -- 替换
            local newAtt = self.cardVo:getOtherParam("newAtt") or {}
            if newAtt == nil or next(newAtt) == nil then
                G_showTipsDialog(getlocal("mechaCR_tip_noNewAtt"))
                do return end
            end

            mechaVoApi:changeAtt(self.id, refreshCallBack)
        end
    end
    -- 洗练
    local btnRefine, menuRefine = G_addBtn(self.btnContainer, self.layerNum, ccp(self.dialogWidth/2-115, btnY), getlocal("mechaCR_btn_refine"), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=8, tag=1})
    
    -- 洗练次数
    local leftRefineTime = self.cardVo:getOtherParam("refineTime") or 0 -- 已经消耗的洗练次数次数
    local maxRefineTime = mechaVoApi:getRefineLimit() -- 洗练次数上限
    -- 消耗道具
    local costProp = mechaVoApi:getRefineCostProp() -- 消耗道具
    local leftPNum = mechaVoApi:getStorePropList(costProp.key) -- 剩余洗练道具数量
    local needNum = self:getCostPNum() -- 需要的道具数量
    
    local nodeY = 65
    local iconSize = 40
    local costNode = CCNode:create()
    costNode:setAnchorPoint(ccp(0.5,0.5))

    local nodeW = 0
    
    -- 道具图标
    local costItemIcon = G_getItemIcon(costProp, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    costItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    costItemIcon:setAnchorPoint(ccp(0, 0.5))
    costItemIcon:setPosition(ccp(nodeW, 0))
    costNode:addChild(costItemIcon, 1)
    nodeW = nodeW + iconSize
    -- 道具拥有数量
    local ownNumLb = G_addLb(costNode, ccp(nodeW, costItemIcon:getPositionY()), getlocal("ac_redbagback_lb3", {leftPNum, needNum}), G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    nodeW = nodeW + 5 + G_getW(ownNumLb)
    costNode:setContentSize(CCSizeMake(nodeW, 1))
    costNode:setPosition(G_getW(btnRefine)/2, nodeY)
    if leftPNum < needNum then
        ownNumLb:setColor(G_ColorRed)
    end
    btnRefine:addChild(costNode, 3)

    -- 替换属性
    local btnReplace = G_addBtn(self.btnContainer, self.layerNum, ccp(self.dialogWidth/2+115, btnY), getlocal("mechaCR_btn_replace"), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=8, tag=2})
    local newAtt = self.cardVo:getOtherParam("newAtt") or {}
    if newAtt == nil or next(newAtt) == nil then
        btnReplace:setEnabled(false)
    end

    -- 剩余洗练次数
    local leftNumLb = G_addLb(btnReplace, ccp(G_getW(btnReplace)/2, nodeY), getlocal("ac_dbzb_task_limit", {math.max(0, leftRefineTime), maxRefineTime}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    if leftRefineTime <= 0 then
        leftNumLb:setColor(G_ColorRed)
    end
end

-- 洗练特效
function mechaChipRefineSD:playRefineEff(endCallFunc)
    local panelEffY = self.dialogHeight-415
    local timeDelayTb = {0, 0.1, 0.5}
    local effPosTb = {ccp(self.dialogWidth/2-134, panelEffY), ccp(self.dialogWidth/2, panelEffY), ccp(self.dialogWidth/2+134, panelEffY)} -- 属性框特效位置
    local showPicInfo = {{"mechaCR_effRefine", 11}, {"mechaCR_effArrow", 6}, {"mechaCR_effRefine", 11}}

    for i = 1, #timeDelayTb, 1 do
        local tempSp = self.bgLayer:getChildByTag(1000+i)
        if tempSp then
            tempSp:removeFromParentAndCleanup(true)
            tempSp = nil
        end

        local effSp = G_addSp(self.bgLayer, effPosTb[i], showPicInfo[i][1].."0.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=5, tag=1000+i, opacity=0})
        local timeDelay = CCDelayTime:create(timeDelayTb[i])
        local imgSeq = G_getImageSequenceAnimate(showPicInfo[i][1], 0, showPicInfo[i][2], 0.1)
        local function showSp()
            effSp:setOpacity(255)
        end
        local actionTb = {timeDelay, CCCallFunc:create(showSp), imgSeq}
        if i == #timeDelayTb and endCallFunc then
            table.insert(actionTb, CCCallFunc:create(endCallFunc))
        end
        local function removeSp()
            if effSp then
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
            end
        end
        table.insert(actionTb, CCCallFunc:create(removeSp))
        local seq = G_getActionSequence(actionTb)
        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
        effSp:runAction(seq)
    end
end

-- 获取洗练属性需要消耗的道具数量
function mechaChipRefineSD:getCostPNum()
    local needNum

    local lockAtt = self.cardVo:getOtherParam("attLock") or {}
    local needNumCfg = mechaVoApi:getCfg("lockPNums")
    -- if #lockAtt == 0 then
    --     needNum = needNumCfg[1]
    -- elseif #lockAtt == 1 then
    --     needNum = needNumCfg[2]
    -- elseif #lockAtt == 2 then
    --     needNum = needNumCfg[3]
    -- elseif #lockAtt == 3 then
    --     needNum = needNumCfg[4]
    -- end

    needNum = needNumCfg[#lockAtt+1]

    return needNum
end

-- 属性展示顺序排序
function mechaChipRefineSD:sortAtt(attTb)
    local retTb = {}
    for k, v in pairs(attTb) do  -- 锁定的属性先加进去
        local lockAttKey = v[6]
        if self.lockAttInfo[lockAttKey] then
            local attPos = self.lockAttInfo[lockAttKey]
            retTb[attPos] = v
        end
    end
    
    local leftPosTb = {} -- 剩下的能放属性的位置
    for i = 1, 4, 1 do
        if retTb[i] == nil then
            table.insert(leftPosTb, i)
        end
    end
    -- 剩下的词条塞进去
    local insertIndex = 1
    for k2, v2 in pairs(attTb) do
        local lockAttKey = v2[6]
        if self.lockAttInfo[lockAttKey] == nil then
            local attPos = leftPosTb[insertIndex]
            retTb[attPos] = v2

            insertIndex = insertIndex + 1
        end
    end
    return retTb
end

function mechaChipRefineSD:refreshAttInfo()
    if self.topContainer then
        self.topContainer:removeFromParentAndCleanup(true)
        self.topContainer = nil
    end
    self.topContainer = CCLayer:create()
    self.topContainer:setAnchorPoint(ccp(0,0))
    self.topContainer:setPosition(0, 0)
    self.bgLayer:addChild(self.topContainer, 2)

    self.cardVo = mechaVoApi:getCardList(self.id)
    
    local attBgY = self.dialogHeight-275
    local attBgH = 270
    local attBgW = 220
    local titleBgY = attBgH - 28

    local newAttValue = self.cardVo:getOtherParam("newAtt") or {}

    local lAtt = mechaVoApi:formatPlanAtt(self.cardVo:getAtt()) -- 芯片当前生效的属性
    local curAtt = self:sortAtt(lAtt)
    local rAtt = mechaVoApi:formatPlanAtt(newAttValue) -- 芯片的新洗练的属性
    local newAtt = self:sortAtt(rAtt)

    local titleTb = {getlocal("current_attribute"), getlocal("mechaCR_lb_newAtt")}
    local titleBgX = {self.dialogWidth/2-135, self.dialogWidth/2+135}
    local attLbXTb ={10, 10}

    local function checkAttUp(attInfo, curAttTb)
        local isUp = nil

        local attKey = attInfo[6]
        local attValue = attInfo[5]

        for k, v in pairs(curAttTb) do
            if attKey == v[6] then
                if attValue > v[5] then
                    isUp = true
                elseif attValue < v[5] then
                    isUp = false
                end
                do break end
            end
        end
        return isUp
    end

    for i = 1, 2, 1 do
        -- 属性背景
        local attBg = G_addScale9Sp(self.topContainer, ccp(titleBgX[i], attBgY), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(attBgW, attBgH), {anchorCcp=ccp(0.5,1), childNum=2})
        -- 属性标题
        local titleBg = G_addScale9Sp(attBg, ccp(G_getW(attBg)/2, titleBgY), "mecha_cardTitleBg.png", CCRect(60, 0, 1, 29), CCSizeMake(G_getLS(150,225), 29), {anchorCcp=ccp(0.5, 0.5), childNum=1})
        G_addWrapLb(titleBg, getCenterPoint(titleBg), titleTb[i], G_getLS(20,16), G_getW(titleBg)-30,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center"})
        -- 属性展示
        if i == 2 and (newAtt == nil or next(newAtt) == nil) then
            G_addWrapLb(attBg, getCenterPoint(attBg), getlocal("alliance_info_content"), G_getLS(20, 18), G_getW(attBg)-10, {anchorCcp=ccp(0.5, 0.5), childNum=1, lbType="center"})
        else
            local tempInfo = curAtt
            if i == 2 then
                tempInfo = newAtt
            end

            local attLbY = attBgH - 70
            for k, v in pairs(tempInfo) do
                local randAttNameStr, randAttValueStr = v[1], v[2]
                local attLbW = 135
                local randAttNameLb = GetTTFLabelWrap(randAttNameStr, G_getLS(18, 16), CCSizeMake(attLbW, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                randAttNameLb:setAnchorPoint(ccp(0, 1))
                randAttNameLb:setPosition(attLbXTb[i], attLbY)
                randAttNameLb:setColor(v[4] or G_ColorWhite)
                attBg:addChild(randAttNameLb,2)
        
                -- if v[6] then
                --     local cfg = mechaVoApi:getCfg("chipAttrList")[v[6]]
                --     G_addSp(self.attContainer, ccp(G_getPx(randAttNameLb)-G_getW(randAttNameLb)-10,G_getPy(randAttNameLb)-G_getH(randAttNameLb)/2), "mecha_shipIcon"..cfg.shipType..".png", {noTouch=true, anchorCcp=ccp(1,0.5), childNum=1})
                -- end
                
                local randAttValueLb = GetTTFLabelWrap(randAttValueStr, 16, CCSizeMake(70, 0), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter)
                randAttValueLb:setAnchorPoint(ccp(0, 0.5))
                randAttValueLb:setPosition(attLbXTb[i] + attLbW, randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height / 2)
                randAttValueLb:setColor(v[4] or G_ColorWhite)
                attBg:addChild(randAttValueLb,2)

                if i == 2 then -- 判断某条属性是不是有提升
                    local isUp = checkAttUp(v, curAtt)
                    local lbColor = G_ColorWhite
                    if isUp == true then
                        lbColor = G_ColorGreenNew
                    elseif isUp == false then
                        lbColor = G_ColorRed
                    end
                    randAttNameLb:setColor(lbColor)
                    randAttValueLb:setColor(lbColor)
                end

                if i == 1 then -- 上锁按钮
                    local lockAttKey = v[6]
                    local isLock = self:checkIsLock(lockAttKey)
                    local btnStr = "mechaCR_lock1.png"
                    if isLock == true then
                        btnStr = "mechaCR_lock2.png"
                    end

                    local function lockAtt()
                        if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=1000 then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        PlayEffect(audioCfg.mouseClick)

                        local lockAtt = self.cardVo:getOtherParam("attLock") or {} -- 已经上锁的属性条目数
                        if isLock == false and (#tempInfo - #lockAtt) <= 1 then
                            G_showTipsDialog(getlocal("mechaCR_tip_canntLock"))
                            do return end
                        end

                        if isLock == false then -- 需要锁定
                            self.lockAttInfo[lockAttKey] = k
                        else
                            self.lockAttInfo[lockAttKey] = nil
                        end

                        local function lockCallBack()
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                G_showTipsDialog(getlocal("alliance_successfulOperation"))
                                self:refreshChipInfo()
                            end
                        end

                        mechaVoApi:lockAtt(self.id, lockAttKey, lockCallBack)
                    end
                    G_addBtn(attBg, self.layerNum, ccp(-10, randAttValueLb:getPositionY()), "", btnStr, btnStr, lockAtt, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=8})

                    G_addScale9Sp(attBg, ccp(0, attLbY), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(G_getW(attBg), 30), {anchorCcp=ccp(0,1), childNum=2, layerNum=self.layerNum, touchNum=8, callFun=lockAtt, opacity=0} )
                    
                end
                attLbY = randAttNameLb:getPositionY() - randAttNameLb:getContentSize().height - 25
            end
        end
    end
end

-- 判断某条属性是不是已经锁定了
function mechaChipRefineSD:checkIsLock(attKey)
    local isLock = false
    local lockAttTb = self.cardVo:getOtherParam("attLock") or {}
    for k, v in pairs(lockAttTb) do
        if attKey == v then
            isLock = true
            do break end
        end
    end
    return isLock
end

-- 刷新信息展示
function mechaChipRefineSD:refreshChipInfo()
    self.cardVo = mechaVoApi:getCardList(self.id)

    self:refreshAttInfo()

    self:refreshFuncBtn()
end
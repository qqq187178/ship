-- 联合利剑 航母抽奖&&航母装配弹板
acLhljBoxHMSD=newSmallDialog:new()

function acLhljBoxHMSD:new(equipCallBack)
	local nc={}
	setmetatable(nc,self)
	self.__index=self
    nc.equipCallBack = equipCallBack

    G_ap("public/acLhlj/acLhljHM")
    G_ap("public/acLhlj/acLhljDrawEff")
    G_ap("public/armyUniform/armyUniformImage3")

	return nc
end

function acLhljBoxHMSD:disposeOther()
    G_rp("public/acLhlj/acLhljHM")
    G_ap("public/acLhlj/acLhljDrawEff")
    G_rp("public/armyUniform/armyUniformImage3")
    G_rj("public/acLhlj/ac_lhlj_box_hm_bg.png")
    acLhljBoxVoApi:removeShowedDialog(self)

    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    end
end

function acLhljBoxHMSD:initOtherParams(params)

end

function acLhljBoxHMSD:initContent()
    self.overDayEventListener = function()
        acLhljBoxVoApi:resetHMFreeDrawTime() -- 跨天刷新抽奖按钮
        self:refreshBtnNode()
    end
    if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end

    acLhljBoxVoApi:addShowedDialog(self)

    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    self.hmList = acLhljBoxVoApi:getOwnTroopsList(8)

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/ac_lhlj_box_hm_bg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 关闭按钮
    local closeFunc = function()
        if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==335)then
            crazyTankGuideMgr:toNextStep()
        end
        self:close()
    end
    local close = G_addSp(bg,ccp(bgW-7, bgH-30),"ac_lhlj_close.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,0), touchNum=8})
    G_addSp(close,ccp(31, G_getH(close)/2),"ac_lhlj_close1_1.png",{anchorCcp=ccp(0,0.5)})


    -- 当前拥有的航母
    local tvBgY = bgH - 170
    local tvBgW, tvBgH = 528, 498
    local tvBg = G_addScale9Sp(bg, ccp(bgW/2, tvBgY), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(528, 498), {anchorCcp = ccp(0.5, 1)})
    self.cellW = tvBgW

    local tvY = 16
    local tvH = G_getH(tvBg)-28
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(G_getW(tvBg),tvH),nil)
    self.tv:setPosition(ccp(0,tvY))
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    tvBg:addChild(self.tv,1)


    -- 抽奖按钮
    self:refreshBtnNode()

    -- 资源拥有数量展示
    self:refreshPropNode()

    self:refreshEquipNode()

    local touchBlockTop=G_addScale9Sp(self.panelBg, ccp(bgW/2, tvBgY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})
    local touchBlockBottom=G_addScale9Sp(self.panelBg, ccp(bgW/2, tvBgY-tvBgH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0.5,1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=6})

    if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==332)then
        crazyTankGuideMgr:toNextStep()
    end
end

function acLhljBoxHMSD:eventHandler(handler,fn,idx,cel)
    local cellH = 130
    local eachLineNum = 4
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(self.hmList)/eachLineNum)
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize = CCSizeMake(self.cellW, cellH)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local iconW = 120
        local iconSpace = 10
        local iconY = cellH - iconW/2
        local beginX = (self.cellW - eachLineNum*(iconW+iconSpace)+iconSpace)/2 + iconW/2

        for i = 1, eachLineNum, 1 do
            local hmIdx = idx*eachLineNum + i
            local hmID = self.hmList[hmIdx]

            local function touchIcon(a, b, tag)
                if G_checkClickEnable() == false then
                    do
                        return
                    end
                end
                PlayEffect(audioCfg.mouseClick)

                local useShipId = self.hmList[tag]
                if useShipId == nil then
                    do return end
                end
                local curEquipData = acLhljBoxVoApi:getEquipedHMData()
                if curEquipData and curEquipData[1] and G_checkIsSameString(useShipId, curEquipData[1]) then
                    do return end
                end

                local function realEquip()
                    local function equipCallBack()
                        eventDispatcher:dispatchEvent("LhljBox.message",{type = "equip.useShip"})
                        G_showTipsDialog(getlocal("alliance_successfulOperation"))
                        if self.equipCallBack then
                            self.equipCallBack()
                        end
                        self:refreshUI()
                        self:refreshEquipNode(true)
                    end

                    local errorback = function ()  --避免接口报错引导卡死
                        if crazyTankGuideMgr.isGuiding then
                            crazyTankGuideMgr:endNewGuid()
                        end
                    end
                    
                    acLhljBoxVoApi:sockRequest("equip.useShip", {tid = useShipId}, equipCallBack,nil,errorback)
                end
                acLhljBoxVoApi:showTroopInfoSD(self.layerNum+1, {tid=useShipId, confirmFunc=realEquip, btnStr=getlocal("alliance_war_battle_btn")})
            end
            local iconBg = G_addScale9Sp(cell, ccp(beginX + (i-1)*(iconW+iconSpace), iconY), "ac_lhlj_hm_empty.png", CCRect(50, 50, 2, 2), CCSizeMake(iconW, iconW), {callFun = touchIcon, tag=hmIdx, layerNum = self.layerNum, anchorCcp=ccp(0.5, 0.5), touchNum=4})
    
            if hmID then
                local picStr = acLhljBoxVoApi:getShipPic(hmID)
                local qPicStr, quality = acLhljBoxVoApi:getEquipQuaityBg(8, hmID)
                -- 图标
                local icon = acLhljBoxVoApi:getTroopsIcon(hmID, nil, true)
                icon:setAnchorPoint(ccp(0.5, 0.5))
                icon:setPosition(getCenterPoint(iconBg))
                iconBg:addChild(icon)
            end
        end

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

-- 当前上阵的航母
function acLhljBoxHMSD:refreshEquipNode(withChangeEff)
    local equipData = acLhljBoxVoApi:getEquipedHMData()
    if equipData and equipData[1] then
        local pic = acLhljBoxVoApi:getShipPic(equipData[1])
        local function unloadHM()
            local equipInfo = acLhljBoxVoApi:getEquipedHMData()
            local useShipId = equipInfo[1]
            local function realEquip()
                local function equipCallBack()
                    eventDispatcher:dispatchEvent("LhljBox.message",{type = "equip.useShip"})
                    G_showTipsDialog(getlocal("alliance_successfulOperation"))
                    if self.equipCallBack then
                        self.equipCallBack()
                    end
                    self:refreshUI()
                    self:refreshEquipNode()
                end

                acLhljBoxVoApi:sockRequest("equip.useShip", {tid=useShipId, num=0}, equipCallBack)
            end
            acLhljBoxVoApi:showTroopInfoSD(self.layerNum+1, {tid=useShipId, confirmFunc=realEquip, btnStr=getlocal("accessory_unware")})
        end
        if self.showSp == nil then
            self.showSp = G_addSp(self.panelBg,ccp(200, self.bgH - 90),pic,{anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=7, callFun=unloadHM})
        else
            G_changeSprite(self.showSp, pic)
        end

        if withChangeEff then
            local function effBack()
                if(crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep and crazyTankGuideMgr.curStep==334)then
                    crazyTankGuideMgr:toNextStep()
                end
            end
            local effSp = G_addOneEff(self.showSp, ccp(G_getW(self.showSp)/2, 150),15, "ac_lhlj_ship_qh_eff_", {callBack = effBack,isOne = true,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5), delay = 1 / 15})
            effSp:setScale(1.5)
        end
    else
        if self.showSp and G_isNull(self.showSp) == false then
            self.showSp:removeFromParentAndCleanup(true)
            self.showSp = nil
        end
    end
end

-- 消耗资源展示
function acLhljBoxHMSD:refreshPropNode()
    do return end
    if self.propNode and G_isNull(self.propNode) == false then
        self.propNode:removeAllChildrenWithCleanup(true)
        self.propNode = nil
    end

    self.propNode = CCNode:create()
    self.propNode:setAnchorPoint(ccp(0, 0.5))
    self.propNode:setPosition(ccp(0, self.bgH + 50))


    local nodeW = 0
    local iconW = 40
    local drawProp = acLhljBoxVoApi:getHMDrawProp()
    local ownPNum = acLhljBoxVoApi:getPropNum(drawProp.key) or 0
    local ownGemNum = playerVoApi:getGems()
    local function getHandler(tag, obj)
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 10 then
            G_showTipsDialog("道具获取途径") -- todo
        elseif tag == 11 then
            G_goToDialog("gb",self.layerNum+1,true)
        end
    end
    -- 抽奖道具
    local icon = G_addItem(self.propNode,self.layerNum,ccp(nodeW, 0),iconW,drawProp,{anchorCcp = ccp(0,0.5), isNoBg = true})
    nodeW = nodeW + iconW + 10
    local pNumLb = G_addLb(self.propNode, ccp(nodeW, 0), ownPNum, 18, {anchorCcp = ccp(0, 0.5)})
    nodeW = nodeW + G_getW(pNumLb) + 10
    local plus1 = G_addBtn(self.propNode, self.layerNum, ccp(nodeW, 0), "", "acPlaneGame_plus.png", "acPlaneGame_plus.png", getHandler, {anchorCcp=ccp(0, 0.5), childNum=2, touchNum=8, tag=10})
    nodeW = nodeW + G_getW(plus1) + 30
    -- 钻石
    local gem = FormatItem({u={{gems=1, extend="lhlj"}}})[1]
    local icon2, iconScale, iconBg = G_getItemIcon(gem,iconW,true,self.layerNum,nil,nil,nil,nil,true)
    iconBg:setOpacity(0)
    icon2:setTouchPriority(-(self.layerNum-1)*20-3)
    icon2:setAnchorPoint(ccp(0, 0.5))
    icon2:setPosition(nodeW, 0)
    self.propNode:addChild(icon2, 1)

    nodeW = nodeW + iconW + 10
    local gemNumLb = G_addLb(self.propNode, ccp(nodeW, 0), ownGemNum, 18, {anchorCcp = ccp(0, 0.5)})
    nodeW = nodeW + G_getW(gemNumLb) + 10
    local plus2 = G_addBtn(self.propNode, self.layerNum, ccp(nodeW, 0), "", "acPlaneGame_plus.png", "acPlaneGame_plus.png", getHandler, {anchorCcp=ccp(0, 0.5), childNum=2, touchNum=8, tag=11})
    nodeW = nodeW + G_getW(plus2)

    self.propNode:setContentSize(CCSizeMake(nodeW, 1))
    self.panelBg:addChild(self.propNode, 2)
end

function acLhljBoxHMSD:refreshBtnNode()
    if self.btnNode and G_isNull(self.btnNode) == false then
        self.btnNode:removeAllChildrenWithCleanup(true)
        self.btnNode = nil
    end

    self.btnNode = CCNode:create()
    self.btnNode:setAnchorPoint(ccp(0.5, 0))
    self.btnNode:setPosition(ccp(self.bgW/2, 5))
    self.btnNode:setContentSize(CCSizeMake(self.bgW, 210))
    self.panelBg:addChild(self.btnNode, 2)

    local btnY = 62
    local leftFreeTime = acLhljBoxVoApi:getHMFreeDrawTime()
    local xTb = {self.bgW/2 - 125, self.bgW/2 + 125}
    local drawTimeTb = {1, 10}
    local costP = acLhljBoxVoApi:getHMDrawProp()

    local maxGemTime = acLhljBoxVoApi:getDrawAcCfg("nums")
    local curUseGemNum = acLhljBoxVoApi:getHMGemDrawTime()

    -- 剩余抽奖次数提示
    local descLb = G_addWrapLb(self.btnNode,ccp(self.bgW/2,btnY + 100),getlocal("ac_lhlj_lb_HMDrawDesc", {math.max(0, maxGemTime-curUseGemNum)}),G_getLS(22,20), self.bgW-20, {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5, 0), bold=true, lbType="center"})

    local function drawHandler(tag, obj)
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        local t = drawTimeTb[tag]
        local costP, needNum, ownNum = acLhljBoxVoApi:getHMDrawConsume(t)

        local function drawCallBack(sData)
            -- 抽奖动画
            self:addDrawEff(sData, t)

            if costP and needNum > 0 and costP.type == "u" and costP.key == "gems" and needNum > 0 then
                acLhljBoxVoApi:consumeRes("gems", needNum)
                eventDispatcher:dispatchEvent("shipFormation.ChangeGem", {type = "changeProp"})
            end
        end
        local function realDraw()
            acLhljBoxVoApi:sockRequest("box.lotteryAC",{num=t},drawCallBack)
        end

        if costP then
            if costP.type == "u" and costP.key == "gems" then
                local maxDrawTime = acLhljBoxVoApi:getDrawAcCfg("nums")
                local curUseNum = acLhljBoxVoApi:getHMGemDrawTime()
                if maxDrawTime - curUseNum < t then
                    G_showTipsDialog(getlocal("ac_lhlj_tips_noEnoughDrawTime"))
                    do return end
                end

                local function closeCallFunc()
                    self:close()
                end
                G_checkGem(needNum,getlocal("championshipWar_second_tip_des",{needNum}),self.layerNum+1,realDraw,closeCallFunc)
            else
                if ownNum < needNum then
                    G_showTipsDialog(getlocal("ac_fhjtb_no_en_tip", {costP.num}))
                else
                    realDraw()
                end
            end
        else
            realDraw()
        end
    end

    for i = 1, #drawTimeTb, 1 do
        local time = drawTimeTb[i]

        local btnStr = getlocal("superEquip_getBtnLb", {time})
        local btnPic = "ac_lhlj_btn_yellow.png"
        if (i == 1 and leftFreeTime > 0) then
            btnStr = getlocal("daily_lotto_tip_2")
            btnPic = "ac_lhlj_btn_green.png"
        end

        local drawBtn = G_addBtn(self.btnNode, self.layerNum, ccp(xTb[i], btnY), btnStr, btnPic, btnPic, drawHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=7, tag=i, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
        local btnLb = tolua.cast(drawBtn:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setFontName("Helvetica-bold")
            btnLb:setColor(ccc3(51, 51, 51))
        end
        
        local costP, needNum, ownNum = acLhljBoxVoApi:getHMDrawConsume(time)
        if costP then
            local costNode = CCNode:create()
            costNode:setAnchorPoint(ccp(0.5, 0.5))
            costNode:setPosition(ccp(xTb[i], btnY+60))
            local nodeW = 0
    
            local iconW = 40
            local pIcon = G_addItem(costNode,self.layerNum,ccp(nodeW, 0),iconW,costP,{anchorCcp = ccp(0,0.5), isNoBg = true})
            nodeW = nodeW + iconW + 5
            local numLb = G_addLb(costNode, ccp(nodeW, 0), needNum, 20, {anchorCcp = ccp(0, 0.5), bold=true})
            numLb:setColor(needNum > ownNum and G_ColorRed or ccc3(51, 51, 51))
            nodeW = nodeW + G_getW(numLb)
    
            costNode:setContentSize(CCSizeMake(nodeW, 1))
            self.btnNode:addChild(costNode, 3)
        end
    end
end

function acLhljBoxHMSD:addDrawEff(sData, time)
    if self.effNode and G_isNull(self.effNode) == false then
        self.effNode:removeAllChildrenWithCleanup(true)
        self.effNode = nil
    end

    self.effNode = CCNode:create()
    self.effNode:setAnchorPoint(ccp(0.5, 0.5))
    self.effNode:setPosition(ccp(self.dialogWidth/2, self.dialogHeight/2))
    self.effNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(self.effNode, 3)

    local rTb = {}
    local showReward = {}
    if sData and sData.freward then -- 原始奖励
        for k, v in pairs(sData.freward) do
            local rData = FormatItem(v)[1]
            table.insert(rTb, rData)
            table.insert(showReward, rData)
        end
    end
    local convertTb = {}
    if sData and sData.reward then -- 转换后的奖励
        for k, v in pairs(sData.reward) do
            local rData = FormatItem(v)[1]
            if rData.type == rTb[k].type and rData.key == rTb[k].key then
                table.insert(convertTb, -1)
            else
                table.insert(convertTb, rData)
                if showReward[k] then
                    showReward[k] = rData
                end
            end
        end
    end

    local function endCallBack()
        if self.effNode and G_isNull(self.effNode) == false then
            self.effNode:removeAllChildrenWithCleanup(true)
            self.effNode = nil
        end
        G_showRewardTip(showReward,true)

        self:refreshUI()
    end

    local effBg = G_addScale9Sp(self.effNode,ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {layerNum = self.layerNum, anchorCcp = ccp(0.5,0.5), opacity = 0, touchNum=10, callFun = endCallBack})

    if time > 1 then
        G_lotteryDisplayRewardAction(effBg,self.layerNum+1,rTb, {isLhlj=true, convertFormat=convertTb, convertArrowPic="ac_lhlj_hm_convert.png", titlePic="ac_lhlj_hm_getTitle.png", confirmPic="ac_lhlj_btn_yellow.png", endCallBack=endCallBack})
    else
        effBg:setOpacity(180)
        self:showOneEff(effBg, rTb[1], convertTb)
    end
end
function acLhljBoxHMSD:showOneEff(parent, showItem, convertTb)
    local showBg = G_addSp_noPlist(parent, "public/acLhlj/ac_lhlj_drawShowBg.png", getCenterPoint(parent), {anchorCcp=ccp(0.5,0.5)})
    local shipKey = showItem.key
    local quality

    local iconSp, convertSp, convertIcon, numLb
    local nameLbY = G_getH(showBg)/2-240
    if showItem.type == "tr" then
        local shipPic = acLhljBoxVoApi:getShipInfoPic(shipKey)
        quality = acLhljBoxVoApi:getTroopsCfgById(shipKey).quality
        iconSp = G_addSp(showBg,ccp(G_getW(showBg)/2, G_getH(showBg)/2),shipPic,{noTouch = true,anchorCcp=ccp(0.5,0.5), childNum=4})
    else
        quality = 3
        iconSp = G_addItem(showBg,self.layerNum,ccp(G_getW(showBg)/2, G_getH(showBg)/2),100,showItem,{anchorCcp = ccp(0.5,0.5), childNum=4, showNum=true, islhlj=true})
    end
    iconSp:setVisible(false)

    if (convertTb[1] and convertTb[1] ~= -1) then
        local converIconY = nameLbY + 40

        local cProp = convertTb[1]
        local pNumStr = cProp.num
        convertSp = G_addSp(iconSp,ccp(15, -20),"ac_lhlj_convertBig.png",{anchorCcp=ccp(1,1), scale=1})
        -- 转化的道具以及数量
        convertIcon = G_addItem(showBg,self.layerNum,ccp(iconSp:getPositionX(), converIconY),40,cProp,{anchorCcp = ccp(1, 0.5), childNum=2, isNoBg = true})
        convertIcon:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
        numLb = G_addLb(showBg,ccp(iconSp:getPositionX()+10, converIconY),pNumStr,20,{anchorCcp=ccp(0,0.5), childNum=3})

        convertSp:setVisible(false)
        convertIcon:setVisible(false)
        numLb:setVisible(false)
    end

    local function showGlow()
        -- 恭喜获得标题
        local titleBg = G_addSp(showBg,ccp(G_getW(showBg)/2, G_getH(showBg)),"ac_lhlj_hm_getTitle.png",{noTouch = true,anchorCcp=ccp(0.5,1), childNum=5})
        local titleLb = G_addLb(titleBg, ccp(G_getW(titleBg)/2, 40), getlocal("ac_bsky_get_title"),G_getLS(50,30),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(253, 249, 227), childNum=2})
        local titleLb1 = G_addLb(titleBg, ccp(G_getW(titleBg)/2+3, 40-3), getlocal("ac_bsky_get_title"),G_getLS(50,30),{anchorCcp=ccp(0.5, 0.5),bold=true, fColor=ccc3(24, 35, 51), childNum=1})

        iconSp:setVisible(true)
        if convertSp then
            convertSp:setVisible(true)
            convertIcon:setVisible(true)
            numLb:setVisible(true)
        end

        G_addLb(showBg, ccp(G_getW(showBg)/2, nameLbY), showItem.name, 30, {anchorCcp = ccp(0.5, 0.5), childNum=5})

        G_addOneEff(showBg,ccp(G_getW(showBg)/2, G_getH(showBg)/2),4,"ac_lhljDraw_glow"..quality.."_",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0.5,0.5),childNum=3})
    end

    local function showLight()
        G_addOneEff(showBg,ccp(G_getW(showBg)/2, G_getH(showBg)/2),4,"ac_lhljDraw_light_",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5),callBack=showGlow,childNum=2})
    end

    G_addOneEff(showBg,ccp(G_getW(showBg)/2, G_getH(showBg)/2),7,"ac_lhljDraw_pre_",{delay=0.1 ,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true,anchorCcp=ccp(0.5,0.5),callBack=showLight})

end

function acLhljBoxHMSD:refreshUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        if self.tv then
            self.hmList = acLhljBoxVoApi:getOwnTroopsList(8)
            self.tv:reloadData()
        end
    
        self:refreshBtnNode()
        self:refreshPropNode()
    end
end
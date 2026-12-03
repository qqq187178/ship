
-- 机甲芯片改造 程式装配（录入）弹板
mechaPrEquipSD=newSmallDialog:new()

function mechaPrEquipSD:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.cellHeight = 100
    nc.eachLineNum = 5
    nc.tvW = 540

    nc.selectPrId = nil
    nc.closeCallBack = callBack
    return nc
end

function mechaPrEquipSD:disposeOther()

end

function mechaPrEquipSD:initOtherParams(params)
    if params.chipId then -- 芯片id
        self.id = params.chipId
        self.cardVo = mechaVoApi:getCardList(self.id)
        -- self.cardKey = self.cardVo:getCid()
    end
end

function mechaPrEquipSD:initContent()
    self.showPrList = mechaVoApi:getCanEquipProList(self.id)

    local topBg = G_addSp(self.bgLayer,ccp(self.dialogWidth/2, self.dialogHeight-50),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1),childNum=0})
    -- 程式属性展示相关
    self:addTopContent()
    -- 箭头
    local arrowSp = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight-195), "newUI_arrow2.png", {scale=0.5,noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=3})

    -- 装配按钮
    local btnY = 50
    local function equipPr()
        if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=1000 then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.selectPrId == nil then
            G_showTipsDialog("mechaCR_tip_needSelectPr")
            do return end
        end

        local oldEquipPr = self.cardVo:getOtherParam("equipedPr")
        
        local function equipCallBack()
            if self.closeCallBack then
                self.closeCallBack()
            end

            if G_checkCanRrefreshAfterRequest(self) == true then
                self:playEquipEff(oldEquipPr, self.selectPrId)
            end
        end

        mechaVoApi:equipPr(self.id, self.selectPrId, equipCallBack)
    end
    self.btnEquip = G_addBtn(self.bgLayer, self.layerNum, ccp(self.dialogWidth/2, btnY), getlocal("mechaCR_btn_equip"), "newUI_btn5.png", "newUI_btn5.png", equipPr, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=8, lbTag=111})
    self.btnLb = tolua.cast(self.btnEquip:getChildByTag(111),"CCLabelTTF")
    self:refreshEquipBtn()

    -- 程式展示
    local tvX = self.dialogWidth/2-self.tvW/2
    local tvY = btnY * 2
    local tvH = self.dialogHeight - tvY - 320
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd1= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd1,CCSizeMake(self.tvW, tvH),nil)
    self.tv:setPosition(ccp(tvX, tvY))
    self.tv:setMaxDisToBottomOrTop(80)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(self.tv,2)

    -- 防止点穿
    local touchBlockTop=G_addScale9Sp(self.bgLayer, ccp(0, tvY+tvH), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,0), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})
    local touchBlockBottom=G_addScale9Sp(self.bgLayer, ccp(0, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(self.dialogWidth, G_SH), {anchorCcp=ccp(0,1), childNum=1, layerNum=self.layerNum, opacity=0, touchNum=7})

end

-- 刷新信息展示
function mechaPrEquipSD:refreshPrInfo()
    self.cardVo = mechaVoApi:getCardList(self.id)
    self.showPrList = mechaVoApi:getCanEquipProList(self.id)

    self:addTopContent()

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

    self:refreshEquipBtn()
end

-- 刷新装配按钮的展示状态
function mechaPrEquipSD:refreshEquipBtn()
    local curEquipPr = self.cardVo:getOtherParam("equipedPr") -- 当前已经装配的程式
    local btnStr = getlocal("mechaCR_btn_equip")
    self.btnEquip:setEnabled(true)
    if self.selectPrId == nil or (curEquipPr and self.selectPrId == curEquipPr) then -- 没选新的或者选中的是当前装配的
        self.btnEquip:setEnabled(false)
        if curEquipPr and self.selectPrId == curEquipPr then -- 当前装配的
            btnStr = getlocal("mechaCR_btn_equiped")
        end
    elseif self.selectPrId and mechaVoApi:getPrLeftCount(self.selectPrId) <= 0 then -- 数量为0
        self.btnEquip:setEnabled(false)
    end
    self.btnLb:setString(btnStr)
end

function mechaPrEquipSD:addTopContent()
    if self.topContainer then
        self.topContainer:removeFromParentAndCleanup(true)
        self.topContainer = nil
    end
    self.topContainer = CCLayer:create()
    self.topContainer:setAnchorPoint(ccp(0,0))
    self.topContainer:setPosition(0, 0)
    self.bgLayer:addChild(self.topContainer, 2)
    
    local titleBgY = self.dialogHeight-75
    local strengY = titleBgY - 22
    local infoBgY = strengY - 30
    local descLbX = G_getLS(25, 10)

    local curEquipPr = self.cardVo:getOtherParam("equipedPr")
    local newPr = self.selectPrId
    -- 正在生效的属性
    local titleStrL = getlocal("alliance_info_content")
    local strengValueL = 0
    local descStrL = getlocal("skill_equip_empty2")
    local titleBgStrL = "mechaCR_titleBg0.png"
    local titleColorL = ccc3(234, 234, 234)
    if curEquipPr then
        local proCfg = mechaVoApi:getPrCfg(curEquipPr)
        local showInfo = mechaVoApi:getPrShowInfo(curEquipPr)
        titleStrL = showInfo.name
        strengValueL = proCfg.strength
        titleBgStrL = "mechaCR_titleBg"..proCfg.quality..".png"
        descStrL = showInfo.desc
        titleColorL = proCfg.quality == 3 and ccc3(255, 255, 255) or ccc3(255, 252, 218)
    end

    -- 标题
    local titleBgL = G_addSp(self.topContainer,ccp(self.dialogWidth/2 - 140, titleBgY),titleBgStrL,{anchorCcp=ccp(0.5, 0.5),childNum=0})
    G_addWrapLb(titleBgL, ccp(G_getW(titleBgL)/2, 25), titleStrL, G_getLS(20,18), 130 , {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = titleColorL})
    -- 强度
    G_addWrapLb(self.topContainer, ccp(titleBgL:getPositionX(), strengY), getlocal("warAirShip_streng_qd",{strengValueL}), G_getLS(20, 18), 220, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
    -- 描述
    local infoBgL = G_addSp_noPlist(self.topContainer, "public/mecha/mechaCR_descBg.png", ccp(titleBgL:getPositionX(), infoBgY), {anchorCcp=ccp(0.5, 1), childNum=0})
    local descLbL = G_addWrapLb(infoBgL, ccp(descLbX, G_getH(infoBgL)-15), descStrL, G_getLS(20, 18), G_getW(infoBgL)-descLbX*2, {anchorCcp=ccp(0, 1), childNum=1, lbType="left", lbTypeV="top"})
    if not curEquipPr then
        descLbL:setAnchorPoint(ccp(0.5, 0.5))
        descLbL:setPosition(getCenterPoint(infoBgL))
        descLbL:setHorizontalAlignment(kCCTextAlignmentCenter)
        descLbL:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
    end
    -- 新程式的属性
    local titleStrR = getlocal("alliance_info_content")
    local strengValueR = 0
    local descStrR = getlocal("task_tab3_fb_lab8")
    local titleBgStrR = "mechaCR_titleBg0.png"
    local titleColorR = ccc3(234, 234, 234)
    if newPr then
        local proCfg = mechaVoApi:getPrCfg(newPr)
        local showInfo = mechaVoApi:getPrShowInfo(newPr)
        titleStrR = showInfo.name
        strengValueR = proCfg.strength
        titleBgStrR = "mechaCR_titleBg"..proCfg.quality..".png"
        descStrR = showInfo.desc
        titleColorR = proCfg.quality == 3 and ccc3(255, 255, 255) or ccc3(255, 252, 218)
    end
    -- 标题
    local titleBgR = G_addSp(self.topContainer,ccp(self.dialogWidth/2 + 140, titleBgY),titleBgStrR,{anchorCcp=ccp(0.5, 0.5),childNum=0})
    G_addWrapLb(titleBgR, ccp(G_getW(titleBgL)/2, 25), titleStrR, G_getLS(20,18), 130 , {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = titleColorR})
    -- 强度
    G_addWrapLb(self.topContainer, ccp(titleBgR:getPositionX(), strengY), getlocal("warAirShip_streng_qd",{strengValueR}), G_getLS(20, 18), 220, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})
    -- 描述
    local infoBgR = G_addSp_noPlist(self.topContainer, "public/mecha/mechaCR_descBg.png", ccp(titleBgR:getPositionX(), infoBgY), {anchorCcp=ccp(0.5, 1), childNum=0})
    local descLbR = G_addWrapLb(infoBgR, ccp(descLbX, G_getH(infoBgR)-15), descStrR, G_getLS(20, 18), G_getW(infoBgR)-descLbX*2, {anchorCcp=ccp(0, 1), childNum=1, lbType="left", lbTypeV="top"})
    if not newPr then
        descLbR:setAnchorPoint(ccp(0.5, 0.5))
        descLbR:setPosition(getCenterPoint(infoBgR))
        descLbR:setHorizontalAlignment(kCCTextAlignmentCenter)
        descLbR:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
    end
end

function mechaPrEquipSD:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        local prCount = #self.showPrList
        return math.ceil(prCount/self.eachLineNum) 
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
		tmpSize = CCSizeMake(self.tvW, self.cellHeight)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local itemWidth = 90
        local midW1 = 12
		local sx=G_getCenterSx(self.tvW, itemWidth, self.eachLineNum, midW1)

		for i = 1, self.eachLineNum, 1 do
			local itemIndex = idx*self.eachLineNum+i

            if self.showPrList[itemIndex] then
                local prInfo = self.showPrList[itemIndex]
                local ownNum = prInfo.count
				local posX = sx + (i-1)*(itemWidth + midW1)
				local posY = self.cellHeight-5-itemWidth/2
                
				-- 奖励
				local function prClick()
                    PlayEffect(audioCfg.mouseClick)

                    self.selectPrId = prInfo.prId
                    self:refreshPrInfo()
				end

                local itemCfg = {mecha={}}
                itemCfg.mecha[prInfo.prId] = ownNum

                local itemFormat = FormatItem(itemCfg)[1]
				local icon,iconScale = G_getItemIcon(itemFormat,itemWidth,false,self.layerNum,prClick)
                icon:setTouchPriority(-(self.layerNum-1)*20-5)
                icon:setAnchorPoint(ccp(0.5, 0.5))
				icon:setPosition(posX, posY)
				cell:addChild(icon, 1)

				local numLabel = GetTTFLabel("x"..FormatNumber(ownNum),20/iconScale)
                numLabel:setAnchorPoint(ccp(1, 0))
                numLabel:setPosition(G_getW(icon)-5, 5)
				icon:addChild(numLabel, 1)

                if prInfo.equipFlag == true or ownNum <= 0 then
                    local maskBg = G_addScale9Sp(cell, ccp(posX, posY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(itemWidth, itemWidth), {anchorCcp=ccp(0.5, 0.5), opacity=180, childNum=3})
                    if ownNum <= 0 then
                        numLabel:setColor(G_ColorRed)
                    end
                    if prInfo.equipFlag == true then
                        G_addWrapLb(maskBg, ccp(G_getW(maskBg)/2, G_getH(maskBg)/2), getlocal("mechaCR_btn_equiped"), G_getLS(20,18), itemWidth, {anchorCcp=ccp(0.5, 0.5), lbType="center", fColor = G_ColorRed})
                    end                    
                end

                if self.selectPrId == prInfo.prId then
                    G_addSp(cell,ccp(posX, posY),"mechaCR_selectFrame.png",{anchorCcp=ccp(0.5, 0.5),childNum=2})
                end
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

-- 装配程式特效
function mechaPrEquipSD:playEquipEff(oldPr, newPr)
    local panelEffY = self.dialogHeight-415
    local timeDelayTb = {0, 0.1, 0.5}
    local arrowY = self.dialogHeight-195
    local effPosTb = {ccp(self.dialogWidth/2-134, arrowY+18), ccp(self.dialogWidth/2, arrowY), ccp(self.dialogWidth/2+134, arrowY+18)} -- 属性框特效位置
    local picL = "mechaCR_effEquip0_"
    local picR = "mechaCR_effEquip0_"
    if oldPr and oldPr ~= "" then
        local oldPrCfg = mechaVoApi:getPrCfg(oldPr)
        picL = "mechaCR_effEquip"..oldPrCfg.quality.."_"
    end
    if newPr and newPr ~= "" then
        local newPrCfg = mechaVoApi:getPrCfg(newPr)
        picR = "mechaCR_effEquip"..newPrCfg.quality.."_"
    end
    local showPicInfo = {{picL, 9}, {"mechaCR_effArrow", 6}, {picR, 9}}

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
        if i == #timeDelayTb then
            local function endCallFunc()
                self:refreshPrInfo()
            end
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

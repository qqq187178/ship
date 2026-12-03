tankAdventureSetPetSD=newSmallDialog:new()

function tankAdventureSetPetSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureSetPetSD:initContent()
    base:addNeedRefresh(self)
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    self.bgLayer:setOpacity(0)
    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end

    local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 0), "tankAdventure_sdBg.png", CCRect(240, 25, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp = ccp(0.5,0), childNum=0})
    local mw,mh = G_getW(bg), G_getH(bg)

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(mw/2+2,G_getH(bg) + 4), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(self.dialogWidth, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg), self.titleStr,G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})

    self.itemCfg = {{},{},{}}
    for k, v in pairs(tankAdventureVoApi:getCfg().equiplist) do
        self.itemCfg[1][v.id] = v
    end
    for k, v in pairs(tankAdventureVoApi:getCfg().skillslist) do
        self.itemCfg[2][v.id] = v
    end
    for k, v in pairs(tankAdventureVoApi:getCfg().petslist) do
        self.itemCfg[3][v.id] = v
    end

    self:refresh() 
end

function tankAdventureSetPetSD:refresh() 
    local recordPoint
    if self.tv then
        recordPoint=self.tv:getRecordPoint()
    end
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    if self.changeFlag ~= nil then
        local function refreshHand()
            self.changeFlag = nil
            self:refresh()
        end
        G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2, 0), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight - 260), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = 13, opacity = 0,callFun = refreshHand})
        G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2, self.dialogHeight), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 100), {anchorCcp = ccp(0.5, 1), childNum = 9, layerNum = self.layerNum, touchNum = 13, opacity = 0,callFun = refreshHand})
    end

    local banner = G_addSp_noPlist(self.thisNode, "public/tankAdventure/tankAdventure_playerBanner.png", ccp(self.dialogWidth/2, self.dialogHeight-37), {anchorCcp = ccp(0.5,1)})
    local posTb = {ccp(88,145),ccp(167,78),ccp(265,145),ccp(353,78),ccp(448,145)}
    local unlockNum = tankAdventureVoApi:getPetBarMaxNum()
    local curPetTb = tankAdventureVoApi:getPetTb()
    for i = 1, tankAdventureVoApi:getPetMax(), 1 do --考虑未解锁栏位
        if self.changeFlag == nil then
            if curPetTb[i] == nil then
                if i > unlockNum then
                    local function showUnlockTips()
                        tankAdventureVoApi:getFuncIsUnlocked(3,i)
                    end
                    G_addSp(banner, posTb[i], "tankAdventure_lock.png", {anchorCcp = ccp(0.5,0.5),scale = 1,callFun = showUnlockTips,layerNum = self.layerNum,touchNum = 9})
                else
                    G_addSp(banner, posTb[i], "tankAdventure_petAddBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1.2})
                end
            else
                local function removePet()
                    local function callBack()
                        self:refresh()
                    end
                    tankAdventureVoApi:showPetDetail(curPetTb[i],self.layerNum + 1,callBack,true)
                end
                local petSp = G_addSp(banner, posTb[i], "subTank"..curPetTb[i]..".png", {anchorCcp = ccp(0.5,0.5),childNum = 1, scale = 0.6, callFun = removePet, layerNum = self.layerNum, touchNum = 9})
                if tankAdventureVoApi:checkTankPicBarrel(1,curPetTb[i]) == true then
                    G_addSp(petSp, ccp(0,0), "subTank"..curPetTb[i].."_barrel_2.png", {anchorCcp = ccp(0,0), scale = 1})
                end
            end
        else
            if i > unlockNum then
                local function showUnlockTips()
                    tankAdventureVoApi:getFuncIsUnlocked(3,i)
                end
                G_addSp(banner, posTb[i], "tankAdventure_lock.png", {anchorCcp = ccp(0.5,0.5),scale = 1,callFun = showUnlockTips,layerNum = self.layerNum,touchNum = 9})
            else
                if curPetTb[i] == nil then
                    G_addSp(banner, posTb[i], "tankAdventure_addBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1})
                else
                    local petSp = G_addSp(banner, posTb[i], "subTank"..curPetTb[i]..".png", {anchorCcp = ccp(0.5,0.5),childNum = 1, scale = 0.6})
                    if tankAdventureVoApi:checkTankPicBarrel(1,curPetTb[i]) == true then
                        G_addSp(petSp, ccp(0,0), "subTank"..curPetTb[i].."_barrel_2.png", {anchorCcp = ccp(0,0), scale = 1})
                    end
                end
                local function setPet()
                    local function socketCallback(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            self.changeFlag = nil
                            tankAdventureVoApi:updateData(sData.data)
                            self:refresh()
                        end
                    end	
                    socketHelper:tankAdv_set(3,self.changeFlag,i,socketCallback)
                end
                G_addScale9Sp(banner, posTb[i], "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(100, 65), {anchorCcp = ccp(0.5, 0.5), childNum = 9, layerNum = self.layerNum, touchNum = 9, opacity = 0,callFun = setPet})
                local handPic = G_addSp(banner, posTb[i], "tankAdventure_hand.png", {anchorCcp = ccp(0.1,1.3),scale = 0.7, childNum = 15})
                local moveTime = 0.5
                local ccMoveBy1 = CCMoveBy:create(moveTime, ccp(0,20))
                local ccMoveBy2 = CCMoveBy:create(moveTime, ccp(0,-20))
                local delay = CCDelayTime:create(0.15)
                local acArr = CCArray:create()
                acArr:addObject(ccMoveBy1)
                acArr:addObject(delay)
                acArr:addObject(ccMoveBy2)
                local moveSeq = CCSequence:create(acArr)
                handPic:runAction(CCRepeatForever:create(moveSeq))
            end
        end
    end

    local tvBg = G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2, 185), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth-30, 425), {anchorCcp = ccp(0.5, 0), childNum = 1})

    local isMoved
    local cellH = 110
    local tvLen = math.ceil((#tankAdventureVoApi:getCfg().petslist)/5)
	local function callFun(cell,idx,cellH)
		self:tvHandler(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(self.thisNode, ccp(0, 190), self.layerNum, CCSizeMake(self.dialogWidth, 415), callFun, callFun2, cellH, tvLen, {childNum=3,touchNum=6})
    if self.tv ~= nil and recordPoint ~= nil then
        self.tv:recoverToRecordPoint(recordPoint)
    end
    G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2, self.dialogHeight), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 285), {anchorCcp = ccp(0.5, 1), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})
    G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2, 0), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, G_getPy(tvBg)), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})

    local addP1 = tankAdventureVoApi:getPetPropertyT()
    G_addLb(self.thisNode, ccp(self.dialogWidth/2, 158), getlocal("tankAdventure_propertyLb_type1_atk",{addP1.atk*100}), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5), fColor=ccc3(211, 115, 52)})

    local btnY = 70
    local function goLottery()
        local function callBack()
            
        end
        tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
        self:closeNew()
    end
    local lotteryBtn, m1, lb1 = G_addBtn(self.thisNode, self.layerNum, ccp(self.dialogWidth/2-125,btnY), getlocal("tankAdventure_btnLb4"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", goLottery, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    lb1:setColor(ccc3(51,51,51))
    local function upGrade()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local reward = tankAdventureVoApi:getUpgradeTb(3)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("equip_grow_success"), 30)
                tankAdventureVoApi:updateData(sData.data)
                self:showUpgradeAni(3,reward)
                self:refresh()
            end
        end	
        socketHelper:tankAdv_upgrade(3,nil,1,socketCallback)
    end
    local upgradeBtn, m2, lb2 = G_addBtn(self.thisNode, self.layerNum, ccp(self.dialogWidth/2+125,btnY), getlocal("tankAdventure_btnLb2"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", upGrade, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    lb2:setColor(ccc3(51,51,51))
    if tankAdventureVoApi:checkPetCanUpgradeT() == false then
        upgradeBtn:setEnabled(false)
    end
end

function tankAdventureSetPetSD:showUpgradeAni(type,reward) 
    if self ~= nil and self.rewardNode ~= nil then
		self.rewardNode:removeFromParentAndCleanup(true)
		self.rewardNode = nil
	end

	self.rewardNode = CCNode:create()
	self.rewardNode:setPosition(0,0)
	self.bgLayer:addChild(self.rewardNode,20)

    -- local reward = tankAdventureVoApi:getUpgradeTb(type)

    local function closeSelf()
        if self ~= nil and self.rewardNode ~= nil then
            self.rewardNode:removeFromParentAndCleanup(true)
            self.rewardNode = nil
        end
    end
    local rewardBg = G_addScale9Sp(self.rewardNode, ccp(self.dialogWidth/2,self.dialogHeight/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {childNum = 999, anchorCcp = ccp(0.5,0.5), opacity = 255, priority = -(self.layerNum) * 20 - 19, callFun = closeSelf})
    local totalNum = 0
    for k, v in pairs(reward) do
        if v then
            totalNum = totalNum + 1
        end
    end
    local iconW,iconS,iconSV = 80,18,25
    local rowNum = math.min(6,totalNum)
    local totalH = (iconW + iconSV) * math.ceil(totalNum/rowNum) - iconSV
    local usePosX = G_SW/2 - ((iconW + iconS) * rowNum - iconS)/2
    local startPosX = usePosX
    local usePosY = G_SH/2 + totalH/2

    local curRow = 0
    local curNum = 0
    for k, v in pairs(reward) do
        local function showDetail()
            if type == 1 then
                tankAdventureVoApi:showEquipDetail(tonumber(k),self.layerNum + 2,nil)
            elseif type == 2 then
                tankAdventureVoApi:showSkillDetail(tonumber(k),self.layerNum + 2,nil)
            elseif type == 3 then
                tankAdventureVoApi:showPetDetail(tonumber(k),self.layerNum + 2,nil)
            end
        end

        local rewardIcon,rewardCfg,rewardRare
        if type == 1 then
            rewardCfg = self.itemCfg[1][tonumber(k)]
            rewardRare = rewardCfg.ra
            rewardIcon = tankAdventureVoApi:getEquipIcon(rewardBg,tonumber(k),{noLv = true,touchFunc = showDetail,noPro = true,anchorCcp = ccp(0,1),posTb = ccp(usePosX,usePosY),layerNum = self.layerNum+1,touchNum = 12})
        elseif type == 2 then
            rewardCfg = self.itemCfg[2][tonumber(k)]
            rewardRare = rewardCfg.rare
            rewardIcon = tankAdventureVoApi:getSkillIcon(rewardBg,tonumber(k),{noLv = true,touchFunc = showDetail,noPro = true,anchorCcp = ccp(0,1),posTb = ccp(usePosX,usePosY),layerNum = self.layerNum+1,touchNum = 12})
        elseif type == 3 then
            rewardCfg = self.itemCfg[3][tonumber(k)]
            rewardRare = rewardCfg.ra
            rewardIcon = tankAdventureVoApi:getPetIcon(rewardBg,tonumber(k),{noLv = true,touchFunc = showDetail,noPro = true,anchorCcp = ccp(0,1),posTb = ccp(usePosX,usePosY),layerNum = self.layerNum+1,touchNum = 12})
        end
        rewardIcon:setScale(80/G_getW(rewardIcon))

        local curLv = 0
        if type == 1 then
            curLv = tankAdventureVoApi:getEquipLv(tonumber(k))
        elseif type == 2 then
            curLv = tankAdventureVoApi:getSkillLv(tonumber(k))
        elseif type == 3 then
            curLv = tankAdventureVoApi:getPetLv(tonumber(k))
        end
        local LArrow = G_addSp(rewardIcon, ccp(G_getW(rewardIcon)/2,-2), "tankAdventure_nUpArrowL.png", {childNum = 20,anchorCcp = ccp(0.5,1),scale = 1})
        G_addLb(LArrow, ccp(-5,G_getH(LArrow)/2), v, 20, {anchorCcp = ccp(1,0.5),childNum = 20,bold = true,fColor = G_ColorWhite})
        G_addLb(LArrow, ccp(G_getW(LArrow) + 5,G_getH(LArrow)/2), curLv, 20, {anchorCcp = ccp(0,0.5),childNum = 20,bold = true,fColor = G_ColorGreen})

        local function showGlow1()
            rewardIcon:setVisible(true)
            if (rewardRare < 100) or (rewardRare > 7) then
                do return end
            end
            local glowPic = G_addSp(rewardIcon, getCenterPoint(rewardIcon), "tankAdventure_rewardGlow1_"..rewardRare..".png", {childNum = -1,anchorCcp = ccp(0.5,0.5),scale = 0.8,opacity = 180})
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            glowPic:setBlendFunc(blendFunc)
            local spwan1 = CCSpawn:createWithTwoActions(CCRotateBy:create(0.5, -45),CCScaleTo:create(3/30, 1.1))
            local ccFadeTo1 = CCFadeTo:create(0.2, 0)
            local acArr = CCArray:create()
            acArr:addObject(spwan1)
            acArr:addObject(ccFadeTo1)
            glowPic:runAction(CCSequence:create(acArr))
        end
        local function showGlow2()
            if (rewardRare < 100) or (rewardRare > 7) then
                do return end
            end
            local glowPic = G_addSp(rewardIcon, getCenterPoint(rewardIcon), "tankAdventure_rewardGlow2_"..rewardRare..".png", {childeNum = 1,anchorCcp = ccp(0.5,0.5),scale = 1.1,opacity = 0})
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_SRC_ALPHA
            blendFunc.dst = GL_ONE
            glowPic:setBlendFunc(blendFunc)
            local ccFadeTo1 = CCFadeTo:create(20/30, 255)
            local ccFadeTo2 = CCFadeTo:create(20/30, 0)
            local acArr = CCArray:create()
            acArr:addObject(ccFadeTo1)
            acArr:addObject(ccFadeTo2)
            local seq = CCSequence:create(acArr)
            local repeatForever = CCRepeatForever:create(seq)
            glowPic:runAction(repeatForever)
        end
        local delayTime = 0
        if totalNum > 35 then
            delayTime = curRow*0.1
        else
            delayTime = curNum*0.1
        end
        rewardIcon:setVisible(false)
        local delay1 = CCDelayTime:create(delayTime)
        local ccCallFunc1 = CCCallFunc:create(showGlow1)
        local ccMoveBy1 = CCMoveBy:create(2/30, ccp(0, 10))
        local ccMoveBy2 = CCMoveBy:create(2/30, ccp(-5, -10))
        local ccMoveBy3 = CCMoveBy:create(2/30, ccp(5, 10))
        local ccMoveBy4 = CCMoveBy:create(2/30, ccp(-5, -10))
        local ccMoveBy5 = CCMoveBy:create(2/30, ccp(5, 5))
        local ccMoveBy6 = CCMoveBy:create(2/30, ccp(-5, -10))
        local ccMoveBy7 = CCMoveBy:create(2/30, ccp(5, 5))
        local delay2 = CCDelayTime:create(5/30)
        local ccCallFunc2 = CCCallFunc:create(showGlow2)
        local acArrb = CCArray:create()
        acArrb:addObject(delay1)
        acArrb:addObject(ccCallFunc1)
        if rewardRare >=100 then
            acArrb:addObject(ccMoveBy1)
            acArrb:addObject(ccMoveBy2)
            acArrb:addObject(ccMoveBy3)
            acArrb:addObject(ccMoveBy4)
            acArrb:addObject(ccMoveBy5)
            acArrb:addObject(ccMoveBy6)
            acArrb:addObject(ccMoveBy7)
        end
        acArrb:addObject(delay2)
        acArrb:addObject(ccCallFunc2)
        rewardIcon:runAction(CCSequence:create(acArrb))

        usePosX = usePosX + iconW + iconS
        if (usePosX + iconW) > G_SW then
            usePosX = startPosX
            usePosY = usePosY - (iconW + iconSV)
            curRow = curRow + 1
        end
        curNum = curNum + 1
    end
end

function tankAdventureSetPetSD:tvHandler(cell,idx,cellH)
    for i = 1, 5, 1 do
        local petCfg = tankAdventureVoApi:getCfg().petslist[idx*5+i]
        if petCfg then
            local function touchPet()
                local function callBack(param)
                    if param == true then
                        self.changeFlag = petCfg.id
                    end
                    self:refresh()
                end
                tankAdventureVoApi:showPetDetail(petCfg.id,self.layerNum + 1,callBack,true)
            end
            local petIcon = tankAdventureVoApi:getPetIcon(cell,petCfg.id,{posTb = ccp(80+102*(i-1), cellH), anchorCcp=ccp(0.5, 1), layerNum = self.layerNum, touchFunc = touchPet, touchNum = 3})
            for k, v in pairs(tankAdventureVoApi:getPetTb()) do
                if v == petCfg.id then
                    local lbEquip = G_addLb(petIcon, getCenterPoint(petIcon), getlocal("alien_tech_used_status_1"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorGreen, childNum = 9})
                    G_addSp(lbEquip, getCenterPoint(lbEquip), "newUI_label_blackBg2.png", {anchorCcp = ccp(0.5, 0.5),childNum = -1})
                    break
                end
            end
            if tankAdventureVoApi:getPetUnlocked(petCfg.id) == false then
                G_addScale9Sp(petIcon, getCenterPoint(petIcon), "BlackAlphaBg.png", CCRect(5, 5, 1, 1), CCSizeMake(85, 85), {anchorCcp = ccp(0.5, 0.5), childNum = 8, layerNum = self.layerNum, touchNum = 1, opacity = 150})
                G_addSp(petIcon, ccp(G_getW(petIcon)-10,G_getH(petIcon)-10), "tankAdventure_lock.png", {anchorCcp = ccp(1,1),childNum = 9,scale = 0.6})
            end
        end
    end
end

function tankAdventureSetPetSD:disposeOther() 
    base:removeFromNeedRefresh(self)
    eventDispatcher:dispatchEvent("tankAdv.refresh", {})
end

function tankAdventureSetPetSD:tick() 
    
end
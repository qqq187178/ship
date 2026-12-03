tankAdventurePlayerSD=newSmallDialog:new()

function tankAdventurePlayerSD:new(tabIdx)
    local nc={
        tabIdx = tabIdx,
        equipTabIdx = 1,
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function tankAdventurePlayerSD:clickTab(idx)
    local funcTb = {1,2,4}
    self.changeFlag = nil
    if tankAdventureVoApi:getFuncIsUnlocked(funcTb[idx],1) == false then
        do
            return
        end
    end
    self.tabIdx = idx
    for i = 1, 2, 1 do
        if i == self.tabIdx then
            self.tabBtnTb[i]:setEnabled(false)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(16, 38, 40))
            end
        else
            self.tabBtnTb[i]:setEnabled(true)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(151, 151, 151))
            end
        end
    end
    self:refresh()
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventurePlayerSD:initContent()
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
    
    self.tabBtnTb = {}


    local btnW1=273
    local midW1=5
    local sx=G_getCenterSx(self.dialogWidth, btnW1, 2, midW1)
    local tabBtn=CCMenu:create()
    for i = 1, 2, 1 do
        local function clickTab()
            self:clickTab(i)
            if i == 2 then
                self.hintRp2:setVisible(false)
            elseif i == 3 then
                -- self.hintRp3:setVisible(false)
            end
        end

        local tabBtnItem = CCMenuItemImage:create("tankAdventure_sdTab1.png","tankAdventure_sdTab1_down.png","tankAdventure_sdTab1_down.png")
        tabBtnItem:setAnchorPoint(CCPointMake(0.5,1))
        tabBtnItem:setTag(i)
        tabBtnItem:registerScriptTapHandler(clickTab)
        tabBtnItem:setPosition(ccp(sx+(btnW1+midW1)*(i-1),self.dialogHeight-40))
        -- tabBtnItem:setScale(178/G_getW(tabBtnItem))
        tabBtn:addChild(tabBtnItem)
        self.tabBtnTb[i]=tabBtnItem

        local lb=GetTTFLabelWrap(getlocal("tankAdventure_playerTab"..i),G_getLS(20,16),CCSizeMake(tabBtnItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabBtnItem:getContentSize().width/2,tabBtnItem:getContentSize().height/2))
        lb:setTag(31)
        tabBtnItem:addChild(lb)

        if i == self.tabIdx then
            self.tabBtnTb[i]:setEnabled(false)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(16, 38, 40))
            end
        else
            self.tabBtnTb[i]:setEnabled(true)
            local lb = tolua.cast(self.tabBtnTb[i]:getChildByTag(31), "CCLabelTTF")
            if lb and lb.setColor then
                self.tabBtnTb[i]:getChildByTag(31):setColor(ccc3(151, 151, 151))
            end
        end
        if i == 2 then
            self["hintRp"..i] = G_addSp(self.tabBtnTb[i], ccp(G_getW(self.tabBtnTb[i])-10, G_getH(self.tabBtnTb[i])-10), "newNumBg.png", {childNum = 2, anchorCcp=ccp(0.5, 0.5)})
        end
    end
    tabBtn:setTouchPriority(-(self.layerNum-1)*20-8)
    tabBtn:setPosition(ccp(0,0.5))
    self.bgLayer:addChild(tabBtn, 2)

    self.hintRp2:setVisible(false)
    -- self.hintRp3:setVisible(false)
    if self.dataTb and self.dataTb.tipsTb then
        for k, v in pairs(self.dataTb.tipsTb) do
            if v == 2 then
                self.hintRp2:setVisible(true)
            elseif v == 4 then
                -- self.hintRp3:setVisible(true)
            end
        end
    end

    self:refresh() 

    self.refreshHintRp = function (event, data)
        if data.tipsTb then
            for k, v in pairs(data.tipsTb) do
                if v == 2 then
                    self.hintRp2:setVisible(true)
                elseif v == 4 then
                    -- self.hintRp3:setVisible(true)
                end
            end
        end
    end
    eventDispatcher:addEventListener("tankAdv.unlockHint", self.refreshHintRp)
end

function tankAdventurePlayerSD:refresh(recoverTv) 
    local recordPoint
    if self.tv and recoverTv == true then
        recordPoint=self.tv:getRecordPoint()
    end
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    if self.tabIdx == 1 then
        self:showEquipSD(self.thisNode)
    elseif self.tabIdx == 2 then
        self:showSkillSD(self.thisNode)
    elseif self.tabIdx == 3 then
        self:showTXSD(self.thisNode)
    end
    if self.tv ~= nil and recordPoint ~= nil and recoverTv == true then
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function tankAdventurePlayerSD:tvHandler3(cell,idx,cellH)
    local txTb = tankAdventureVoApi:getTXTb()
    if txTb["t"..idx+1] then
        local txIdx = idx+1
        local lockState = tankAdventureVoApi:getTXIsLocked(txIdx)
        local cellBgPic = "tankAdventure_txCellBg0.png"
        local lockPic = "tankAdventure_txLock0.png"
        local txCfg = tankAdventureVoApi:getCfg().txeffect[txTb["t"..idx+1][1]]
        if lockState == true then
            cellBgPic = "tankAdventure_txCellBg1.png"
            lockPic = "tankAdventure_txLock1.png"
        end
        local function setLockState()
            if lockState == true then
                tankAdventureVoApi:setTXLockState(txIdx,"0")
            else
                tankAdventureVoApi:setTXLockState(txIdx,"1")
            end
            self:refresh()
        end
        local cellBg = G_addScale9Sp(cell, ccp(self.dialogWidth/2, cellH/2), cellBgPic, CCRect(25, 25, 1, 1), CCSizeMake(self.dialogWidth - 20, 70), {anchorCcp = ccp(0.5, 0.5), childNum = 9, layerNum = self.layerNum, touchNum = 4, opacity = 255,callFun = setLockState})
        G_addSp(cellBg, ccp(G_getW(cellBg)-20, G_getH(cellBg)/2), lockPic, {anchorCcp = ccp(1,0.5)})

        G_addSp(cellBg, ccp(5, G_getH(cellBg)/2), "tankAdventure_txQuality"..txTb["t"..idx+1][2]..".png", {anchorCcp = ccp(0,0.5)})
        G_addSp(cellBg, ccp(35,G_getH(cellBg)/2), "tankAdventure_txGroup"..txTb["t"..idx+1][3]..".png", {anchorCcp = ccp(0,0.5),scale = 0.5})

        G_addLb(cellBg, ccp(75, G_getH(cellBg)/2), getlocal("tankAdventure_TXGroup_property_"..txCfg.t,{txCfg.x[txTb["t"..idx+1][2]]*100}), G_getLS(20, 16), {anchorCcp = ccp(0,0.5),fColor = lbColor})

    end
end

function tankAdventurePlayerSD:showTXSD(parent) 
    local TXItem = FormatItem(tankAdventureVoApi:getTXItem())[1]
    local itemNum = tankAdventureVoApi:getItemNum(TXItem.key)
    local itemBg = G_addScale9Sp(parent, ccp(15, self.dialogHeight - 130), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(100,35), {anchorCcp = ccp(0, 1), childNum = 1})
    G_addItem(itemBg, self.layerNum, ccp(5, G_getH(itemBg)/2), 30, TXItem, {childNum = 3,isNoBg=true,anchorCcp=ccp(0,0.5),touchNum=8})
    G_addLb(itemBg, ccp(40, G_getH(itemBg)/2), FormatNumber(itemNum), 18, {anchorCcp = ccp(0,0.5)})

    local function showProSD()
        tankAdventureVoApi:openTXProDialog(self.layerNum+1)
    end
    G_addInfoBtn(parent, self.layerNum, ccp(self.dialogWidth - 20, self.dialogHeight - 155), 6, "", {childNum=3, anchorCcp=ccp(1, 0.5),scale=0.9,callFun=showProSD,touchNum=8})

    local tempSpce = 100
    local posTb = {ccp(20,self.dialogHeight - 200),ccp(20+tempSpce,self.dialogHeight - 200),ccp(20+tempSpce*2,self.dialogHeight - 200),ccp(20+tempSpce*3,self.dialogHeight - 200),ccp(20+tempSpce*4,self.dialogHeight - 200),}
    local gLvTb1,gLvTb2 = tankAdventureVoApi:getTXGroudLv()
    for k, v in pairs(posTb) do
        G_addSp(parent, posTb[k], "tankAdventure_txGroup"..k..".png", {anchorCcp = ccp(0,0.5),scale = 0.55})
        G_addLb(parent, ccp(posTb[k].x + 45, posTb[k].y), getlocal("fightLevel",{gLvTb1[k]}), 18, {anchorCcp = ccp(0,0.5)})
    end

    G_addScale9Sp(parent, ccp(self.dialogWidth/2, 175), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(545, self.dialogHeight - 175 - 250), {anchorCcp = ccp(0.5, 0), childNum = 1})

    local isMoved
    local cellH = 85
    local tvLen = tankAdventureVoApi:getTXNum()
	local function callFun(cell,idx,cellH)
		self:tvHandler3(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(parent, ccp(0, 168), self.layerNum, CCSizeMake(self.dialogWidth,self.dialogHeight - 175 - 250 - 6), callFun, callFun2, cellH, tvLen, {childNum=3,touchNum=0})

    G_addScale9Sp(parent, ccp(self.dialogWidth/2, self.dialogHeight), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 250), {anchorCcp = ccp(0.5, 1), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})
    G_addScale9Sp(parent, ccp(self.dialogWidth/2, 0), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 175), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})

    local function changeTX()
        if tankAdventureVoApi:getTXLockedNum() == 5 then
            do
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tankAdventure_Lb10"), 30)
                return
            end
        end
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("tankAdventure_Lb9"), 30)
                tankAdventureVoApi:updateData(sData.data)
                self:refresh()
            end
        end	
        socketHelper:tankAdv_refreshTX(tankAdventureVoApi:getTXUnLockTb(),socketCallback)
    end
    local changeBtn = G_addBtn(parent, self.layerNum, ccp(170,45), getlocal("tankAdventure_Lb11"), "tankAdventure_btnM2.png", "tankAdventure_btnM2.png", changeTX, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    local function showCombineSD()
        tankAdventureVoApi:showTXCombineSD(self.layerNum+1,callBack)
    end
    G_addBtn(parent, self.layerNum, ccp(self.dialogWidth - 170,45), getlocal("tankAdventure_Lb12"), "tankAdventure_btnM1.png", "tankAdventure_btnM1.png", showCombineSD, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    local needNum = tankAdventureVoApi:getTXCost()
    G_addItem(parent, self.layerNum, ccp(165, 90), 30, TXItem, {childNum = 3,isNoBg=true,anchorCcp=ccp(1,0.5),touchNum=1})
    G_addLb(parent, ccp(170, 90), needNum, 20, {anchorCcp = ccp(0,0.5)})
    G_addLb(parent, ccp(self.dialogWidth/2, 130), getlocal("tankAdventure_Lb7"), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5)})
    if needNum > itemNum then
        changeBtn:setEnabled(false)
    end

    if tankAdventureVoApi:getTXNum() == 0 then
        G_addWrapLb(parent, ccp(self.dialogWidth/2, self.dialogHeight/2), getlocal("tankAdventure_Lb8"), G_getLS(18, 16), self.dialogWidth-40,{anchorCcp = ccp(0.5,0.5),childNum = 10,lbType="center"})
    end
end

function tankAdventurePlayerSD:tvHandler2(cell,idx,cellH)
    for i = 1, 5, 1 do
        local skillCfg = tankAdventureVoApi:getCfg().skillslist[idx*5+i]
        if skillCfg then
            local function touchSkill()
                local function callBack(param)
                    if param == true then
                        self.changeFlag = skillCfg.id
                    end
                    self:refresh()
                end
                tankAdventureVoApi:showSkillDetail(skillCfg.id,self.layerNum + 1,callBack,true)
            end
            local skillIcon = tankAdventureVoApi:getSkillIcon(cell,skillCfg.id,{posTb = ccp(80+102*(i-1), cellH), anchorCcp=ccp(0.5, 1), layerNum = self.layerNum, touchFunc = touchSkill, showPro = true, touchNum = 3})
            for k, v in pairs(tankAdventureVoApi:getSkillTb()) do
                if v == skillCfg.id then
                    local lbEquip = G_addLb(skillIcon, getCenterPoint(skillIcon), getlocal("alien_tech_used_status_1"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorGreen, childNum = 9})
                    G_addSp(lbEquip, getCenterPoint(lbEquip), "newUI_label_blackBg2.png", {anchorCcp = ccp(0.5, 0.5),childNum = -1})
                    break
                end
            end
            if tankAdventureVoApi:getSkillUnlocked(skillCfg.id) == false then
                G_addScale9Sp(skillIcon, getCenterPoint(skillIcon), "BlackAlphaBg.png", CCRect(5, 5, 1, 1), CCSizeMake(85, 85), {anchorCcp = ccp(0.5, 0.5), childNum = 8, layerNum = self.layerNum, touchNum = 1, opacity = 150})
                G_addSp(skillIcon, ccp(G_getW(skillIcon)-10,G_getH(skillIcon)-10), "tankAdventure_lock.png", {anchorCcp = ccp(1,1),childNum = 9,scale = 0.6})
            end
        end
    end
end

function tankAdventurePlayerSD:showSkillSD(parent) 
    local banner = G_addSp_noPlist(parent, "public/tankAdventure/tankAdventure_skillBanner.png", ccp(self.dialogWidth/2, self.dialogHeight-95), {anchorCcp = ccp(0.5,1)})
    local posTb = {ccp(52,128),ccp(139,128),ccp(226,128),ccp(313,128),ccp(401,128),ccp(488,128),}
    local unlockNum = tankAdventureVoApi:getSkillBarMaxNum()
    local curSkillTb = tankAdventureVoApi:getSkillTb()
    if self.changeFlag ~= nil then
        local function refreshHand()
            self.changeFlag = nil
            self:refresh()
        end
        G_addScale9Sp(parent, ccp(self.dialogWidth/2, 0), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight - 250), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = 13, opacity = 0,callFun = refreshHand})
        G_addScale9Sp(parent, ccp(self.dialogWidth/2, self.dialogHeight), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 170), {anchorCcp = ccp(0.5, 1), childNum = 9, layerNum = self.layerNum, touchNum = 13, opacity = 0,callFun = refreshHand})
    end
    for i = 1, tankAdventureVoApi:getSkillMax(), 1 do --考虑未解锁栏位
        if self.changeFlag == nil then
            if curSkillTb[i] == nil then
                if i > unlockNum then
                    local function showUnlockTips()
                        tankAdventureVoApi:getFuncIsUnlocked(2,i)
                    end
                    G_addSp(banner, posTb[i], "tankAdventure_lock.png", {anchorCcp = ccp(0.5,0.5),scale = 1,callFun = showUnlockTips,layerNum = self.layerNum,touchNum = 9})
                else
                    G_addSp(banner, posTb[i], "tankAdventure_addBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1})
                end
            else
                local function removeSkill()
                    local function callBack()
                        self:refresh()
                    end
                    tankAdventureVoApi:showSkillDetail(curSkillTb[i],self.layerNum + 1,callBack,true)
                end
                local skillIcon = tankAdventureVoApi:getSkillIcon(banner,curSkillTb[i],{posTb = posTb[i], layerNum = self.layerNum, touchFunc = removeSkill, touchNum = 9})
                skillIcon:setOpacity(0)
            end
        else
            if i > unlockNum then
                local function showUnlockTips()
                    tankAdventureVoApi:getFuncIsUnlocked(2,i)
                end
                G_addSp(banner, posTb[i], "tankAdventure_lock.png", {anchorCcp = ccp(0.5,0.5),scale = 1,callFun = showUnlockTips,layerNum = self.layerNum,touchNum = 9})
            else
                if curSkillTb[i] == nil then
                    G_addSp(banner, posTb[i], "tankAdventure_addBg.png", {anchorCcp = ccp(0.5,0.5),scale = 1})
                else
                    local skillIcon = tankAdventureVoApi:getSkillIcon(banner,curSkillTb[i],{posTb = posTb[i]})
                    skillIcon:setOpacity(0)
                end
                local function setSkill()
                    local function socketCallback(fn, data)
                        local ret, sData = base:checkServerData(data)
                        if ret == true then
                            self.changeFlag = nil
                            tankAdventureVoApi:updateData(sData.data)
                            self:refresh()
                        end
                    end	
                    socketHelper:tankAdv_set(2,self.changeFlag,i,socketCallback)
                end
                G_addScale9Sp(banner, posTb[i], "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(80, 80), {anchorCcp = ccp(0.5, 0.5), childNum = 9, layerNum = self.layerNum, touchNum = 9, opacity = 0,callFun = setSkill})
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

    local tvBg = G_addScale9Sp(parent, ccp(self.dialogWidth/2, 190), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth-30, 372), {anchorCcp = ccp(0.5, 0), childNum = 1})

    local isMoved
    local cellH = 110
    local tvLen = math.ceil((#tankAdventureVoApi:getCfg().skillslist)/5)
	local function callFun(cell,idx,cellH)
		self:tvHandler2(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(parent, ccp(0, 200), self.layerNum, CCSizeMake(self.dialogWidth,355), callFun, callFun2, cellH, tvLen, {childNum=3,touchNum=6})

    G_addScale9Sp(parent, ccp(self.dialogWidth/2, self.dialogHeight), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 340), {anchorCcp = ccp(0.5, 1), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})
    G_addScale9Sp(parent, ccp(self.dialogWidth/2, 0), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, G_getPy(tvBg)), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})

    local addP1 = tankAdventureVoApi:getSkillPropertyT()

    G_addLb(parent, ccp(self.dialogWidth/2, 158), getlocal("tankAdventure_propertyLb_type1_atk",{addP1.atk*100}), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5), fColor=ccc3(211, 115, 52)})

    local btnY = 70
    local function goLottery()
        local function callBack()
            
        end
        tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
        self:closeNew()
    end
    local lotteryBtn, m1, lb1 = G_addBtn(parent, self.layerNum, ccp(self.dialogWidth/2 - 125, btnY), getlocal("tankAdventure_btnLb3"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", goLottery, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    lb1:setColor(ccc3(51,51,51))
    local function upGrade()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local reward = tankAdventureVoApi:getUpgradeTb(2)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("equip_grow_success"), 30)
                tankAdventureVoApi:updateData(sData.data)
                self:showUpgradeAni(2,reward)
                self:refresh()
            end
        end	
        socketHelper:tankAdv_upgrade(2,nil,1,socketCallback)
    end
    local upgradeBtn, m2, lb2 = G_addBtn(parent, self.layerNum, ccp(self.dialogWidth/2 + 125,btnY), getlocal("tankAdventure_btnLb2"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", upGrade, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    lb2:setColor(ccc3(51,51,51))
    if tankAdventureVoApi:checkSkillCanUpgradeT() == false then
        upgradeBtn:setEnabled(false)
    end
end

function tankAdventurePlayerSD:showEquipSD(parent) 
    local banner = G_addSp_noPlist(parent, "public/tankAdventure/tankAdventure_playerBanner.png", ccp(self.dialogWidth/2, self.dialogHeight-95), {anchorCcp = ccp(0.5,1)})
    G_addSp(banner, ccp(228,115), "mainTank.png", {anchorCcp = ccp(0.5,0.5),scale = 0.95})
    G_addSp(banner, ccp(228,115), "mainTank_barrel_2.png", {anchorCcp = ccp(0.5,0.5),scale = 0.95})

    for i = 1, 2, 1 do
        local function touchEquip()
            local function callBack()
                self:refresh()
            end
            if tankAdventureVoApi:getCurEquip()[i] and tankAdventureVoApi:getCurEquip()[i] ~= 0 then
                tankAdventureVoApi:showEquipDetail(tankAdventureVoApi:getCurEquip()[i],self.layerNum + 1,callBack,true)
            end
        end
        tankAdventureVoApi:getEquipIcon(banner,tankAdventureVoApi:getCurEquip()[i],{posTb = ccp(450, 265-i*88), barY = 10, layerNum = self.layerNum, touchFunc = touchEquip, touchNum = 9})
    end

    G_addScale9Sp(parent, ccp(self.dialogWidth/2, 190), "ac_lhlj_black_sc9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth-30, 372), {anchorCcp = ccp(0.5, 0), childNum = 1})

    local function clickTab()
		if self.equipTabIdx==1 and self.tab1Btn and self.tab2Btn then
			self.equipTabIdx=2
			self.tab1Btn:setEnabled(true)
			self.tab2Btn:setEnabled(false)
            local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
            local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
            if lb1 and lb1.setColor then
                lb1:setColor(ccc3(93, 108, 109))
            end
            if lb2 and lb2.setColor then
                lb2:setColor(ccc3(16, 38, 40))
            end
		elseif self.equipTabIdx==2 and self.tab1Btn and self.tab2Btn then
			self.equipTabIdx=1
			self.tab2Btn:setEnabled(true)
			self.tab1Btn:setEnabled(false)

            local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
            local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
            if lb1 and lb1.setColor then
                lb1:setColor(ccc3(16, 38, 40))
            end
            if lb2 and lb2.setColor then
                lb2:setColor(ccc3(93, 108, 109))
            end
		end
		if self.tv ~= nil then
            self.tv:reloadData()
        end
	end
	self.tab1Btn = G_addBtn(parent, self.layerNum, ccp(self.dialogWidth/2-1,self.dialogHeight-365), getlocal("tankAdventure_equipName_atk"), "tankAdventure_sdTab2.png", "tankAdventure_sdTab2_down.png", clickTab, {anchorCcp=ccp(1,0.5),touchNum=13,nPic="tankAdventure_sdTab2_down.png",isgray=false,scale=1,lbTag=111,fsize=G_getLS(22,16)/1})
	self.tab2Btn = G_addBtn(parent, self.layerNum, ccp(self.dialogWidth/2+1,self.dialogHeight-365), getlocal("tankAdventure_equipName_hp"), "tankAdventure_sdTab2.png", "tankAdventure_sdTab2_down.png", clickTab, {anchorCcp=ccp(0,0.5),touchNum=13,nPic="tankAdventure_sdTab2_down.png",isgray=false,scale=1,lbTag=111,fsize=G_getLS(22,16)/1})
	if self.equipTabIdx==1 and self.tab1Btn and self.tab2Btn then
		self.tab1Btn:setEnabled(false)
		self.tab2Btn:setEnabled(true)
        local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
        local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
        if lb1 and lb1.setColor then
            lb1:setColor(ccc3(16, 38, 40))
        end
        if lb2 and lb2.setColor then
            lb2:setColor(ccc3(93, 108, 109))
        end
	elseif self.equipTabIdx==2 and self.tab1Btn and self.tab2Btn then
		self.tab2Btn:setEnabled(false)
		self.tab1Btn:setEnabled(true)
        local lb1 = tolua.cast(self.tab1Btn:getChildByTag(111), "CCLabelTTF")
        local lb2 = tolua.cast(self.tab2Btn:getChildByTag(111), "CCLabelTTF")
        if lb1 and lb1.setColor then
            lb1:setColor(ccc3(93, 108, 109))
        end
        if lb2 and lb2.setColor then
            lb2:setColor(ccc3(16, 38, 40))
        end
	end

    local isMoved
    local cellH = 110
    self.equipCfgTb1 = {}
    self.equipCfgTb2 = {}
    for k, v in pairs(tankAdventureVoApi:getCfg().equiplist) do
        if v.sx == "atk" then
            table.insert(self.equipCfgTb1,v)
        else
            table.insert(self.equipCfgTb2,v)
        end
    end
    local function getLenFun()
        if self.equipTabIdx == 1 then
            return math.ceil((#self.equipCfgTb1)/6)
        else
            return math.ceil((#self.equipCfgTb2)/6)
        end
    end
	local function callFun(cell,idx,cellH)
		self:tvHandler1(cell,idx,cellH)
	end
	local function callFun2(isMoved)
		isMoved = isMoved
	end
	self.tv = G_addTv2(parent, ccp(0, 200), self.layerNum, CCSizeMake(self.dialogWidth,300), callFun, callFun2, cellH, tvLen, {childNum=3,touchNum=6,getLenFun=getLenFun})

    G_addScale9Sp(parent, ccp(self.dialogWidth/2, self.dialogHeight), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 320), {anchorCcp = ccp(0.5, 1), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})
    G_addScale9Sp(parent, ccp(self.dialogWidth/2, 0), "tankAdventure_itemBgS9.png", CCRect(5, 5, 1, 1), CCSizeMake(self.dialogWidth, 120), {anchorCcp = ccp(0.5, 0), childNum = 9, layerNum = self.layerNum, touchNum = 7, opacity = 0})

    local addP1 = tankAdventureVoApi:getEquipPropertyT(1)
    local btnY = 70
    local posY = 158
    for k, v in pairs(addP1) do
        G_addLb(parent, ccp(self.dialogWidth/2, posY), getlocal("tankAdventure_propertyLb_type1_"..k,{v*100}), G_getLS(18, 16), {anchorCcp = ccp(0.5,0.5), fColor=ccc3(211, 115, 52)})
        posY = posY - 25
    end

    -- local function goLottery()
    --     local function callBack()
            
    --     end
    --     tankAdventureVoApi:chargeSmallDialog(self.layerNum + 1,callBack)
    --     self:closeNew()
    -- end
    -- local lotteryBtn, m1, lb1 = G_addBtn(parent, self.layerNum, ccp(self.dialogWidth/2-125,btnY), getlocal("tankAdventure_btnLb1"), "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", goLottery, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    -- lb1:setColor(ccc3(51,51,51))
    local function upGrade()
        local function socketCallback(fn, data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local reward = tankAdventureVoApi:getUpgradeTb(1)
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("equip_grow_success"), 30)
                tankAdventureVoApi:updateData(sData.data)
                self:showUpgradeAni(1,reward)
                self:refresh()
            end
        end	
        socketHelper:tankAdv_upgrade(1,nil,1,socketCallback)
    end
    local upgradeBtn, m2, lb2 = G_addBtn(parent, self.layerNum, ccp(self.dialogWidth/2,btnY), getlocal("tankAdventure_btnLb2"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", upGrade, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
    lb2:setColor(ccc3(51,51,51))
    if tankAdventureVoApi:checkEquipCanUpgradeT() == false then
        upgradeBtn:setEnabled(false)
    end
end

function tankAdventurePlayerSD:tvHandler1(cell,idx,cellH)
    for i = 1, 6, 1 do
        local equipCfg
        if self.equipTabIdx == 1 then
            equipCfg = self.equipCfgTb1[idx*6+i]
        else
            equipCfg = self.equipCfgTb2[idx*6+i]
        end
        if equipCfg then
            local function touchEquip()
                local function callBack()
                    self:refresh(true)
                end
                tankAdventureVoApi:showEquipDetail(equipCfg.id,self.layerNum + 1,callBack,true)
            end
            local equipIcon = tankAdventureVoApi:getEquipIcon(cell,equipCfg.id,{posTb = ccp(61+90*(i-1), cellH), anchorCcp=ccp(0.5, 1), layerNum = self.layerNum, touchFunc = touchEquip, touchNum = 3})
            for k, v in pairs(tankAdventureVoApi:getCurEquip()) do
                if v == equipCfg.id then
                    local lbEquip = G_addLb(equipIcon, getCenterPoint(equipIcon), getlocal("alien_tech_used_status_1"), G_getLS(20, 18), {anchorCcp = ccp(0.5,0.5), fColor = G_ColorGreen, childNum = 9})
                    G_addSp(lbEquip, getCenterPoint(lbEquip), "newUI_label_blackBg2.png", {anchorCcp = ccp(0.5, 0.5),childNum = -1})
                    break
                end
            end
            if tankAdventureVoApi:getEquipUnlocked(equipCfg.id) == false then
                G_addScale9Sp(equipIcon, getCenterPoint(equipIcon), "BlackAlphaBg.png", CCRect(5, 5, 1, 1), CCSizeMake(85, 85), {anchorCcp = ccp(0.5, 0.5), childNum = 8, layerNum = self.layerNum, touchNum = 1, opacity = 150})
                G_addSp(equipIcon, ccp(G_getW(equipIcon)-10,G_getH(equipIcon)-10), "tankAdventure_lock.png", {anchorCcp = ccp(1,1),childNum = 9,scale = 0.6})
            end
        end
    end
end

function tankAdventurePlayerSD:showUpgradeAni(type,reward) 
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

function tankAdventurePlayerSD:disposeOther()
    G_rj("public/tankAdventure/tankAdventure_skillBanner.png")
    G_rj("public/tankAdventure/tankAdventure_playerBanner.png")
    base:removeFromNeedRefresh(self)
    eventDispatcher:dispatchEvent("tankAdv.refresh", {})
    if self.refreshHintRp then
        eventDispatcher:removeEventListener("tankAdv.unlockHint", self.refreshHintRp)
        self.refreshHintRp = nil
    end
end

function tankAdventurePlayerSD:tick() 
    
end
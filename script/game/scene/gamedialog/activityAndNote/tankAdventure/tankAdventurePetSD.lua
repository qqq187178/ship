tankAdventurePetSD=newSmallDialog:new()

function tankAdventurePetSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventurePetSD:initContent()
    base:addNeedRefresh(self)
    self.dialogWidth = self.bgLayer:getContentSize().width
    self.dialogHeight = self.bgLayer:getContentSize().height

    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    local closeFunc = function()
        self.needRefresh = nil
        self:close()
    end

    local bg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, 0), "tankAdventure_sdBg.png", CCRect(240, 25, 1, 1), CCSizeMake(self.dialogWidth, self.dialogHeight), {anchorCcp = ccp(0.5,0), childNum=0})
    local mw,mh = G_getW(bg), G_getH(bg)

    -- 标题
    local titleBg = G_addSp(bg,ccp(mw / 2,G_getH(bg) + 4),"ac_lhlj_detail_tbg.png",{anchorCcp = ccp(0.5,1), childNum=1})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),self.titleStr,G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})
    G_addSp(titleBg,ccp(mw - 25,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1), touchNum=5, childNum=1})

    -- 背景板
    local mid_black = G_addScale9Sp(bg, ccp(mw / 2,G_getH(bg) - 190), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(488, 240), { anchorCcp = ccp(0.5,1), childNum=0})

    local conbg = G_addScale9Sp(bg, ccp(mw / 2,mh - 49), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,145), {anchorCcp = ccp(0.5,1), childNum=1})

    self:refresh() 
end

function tankAdventurePetSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    local colorTb = tankAdventureVoApi:getPColorTb()

    local iconBg = tankAdventureVoApi:getPetIcon(self.thisNode,self.dataTb.id,{posTb = ccp(70, self.dialogHeight - 120),noPro = true})
    local petID = self.dataTb.id
    local curLv = tankAdventureVoApi:getPetLv(petID)
    local needNum = tankAdventureVoApi:getCfg().exp[curLv]
    local curNum = tankAdventureVoApi:getPetNum(petID)
    local petCfg
    for k, v in pairs(tankAdventureVoApi:getCfg().petslist) do
        if v.id == petID then
            petCfg = v
            break
        end
    end

    local nameBg = G_addScale9Sp(self.thisNode, ccp(G_getPx(iconBg)+G_getW(iconBg)/2, self.dialogHeight - 79), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(375,36), { anchorCcp = ccp(0,1)})
    local lb_name = G_addLb(nameBg, ccp(15, G_getH(nameBg)/2), getlocal("tankAdventure_petName_"..petID), G_getLS(20, 18), {anchorCcp = ccp(0, 0.5), fColor = ccc3(37,57,64)})
    G_addLb(nameBg, ccp(G_getPx(lb_name)+G_getW(lb_name)+5, G_getPy(lb_name)), getlocal("fightLevel",{curLv}), 20, {anchorCcp = ccp(0,0.5), fColor = ccc3(211, 115, 52)})
    local qBg = G_addSp(nameBg,ccp(G_getW(nameBg) + 8, G_getH(nameBg)),"ac_lhlj_levle_bg"..petCfg.ra..".png",{anchorCcp = ccp(1, 0.5)})
    G_addLb(qBg, ccp(G_getW(qBg)/2, G_getH(qBg)/2), getlocal("tankAdventure_quality_"..petCfg.ra), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)}) -- , fColor = colorTb[skillCfg.rare]

    AddProgramTimer(self.thisNode, ccp(328,self.dialogHeight - 145), 74751, 11, curNum.."/"..needNum, "ac_lhlj_pro1.png", "ac_lhlj_pro2.png", 11, 0.8, 0.8,nil,nil,18)
    local ccprogress = self.thisNode:getChildByTag(74751)
    ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    ccprogress:setPercentage(curNum/needNum*100)

    local valueBg = G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2,self.dialogHeight - 340), "tankAdventure_effDescBg.png", CCRect(18, 18, 1, 1), CCSizeMake(435, 45), {anchorCcp = ccp(0.5,0.5), zorder = 3, scale = 1})
    G_addLb(valueBg, ccp(10, G_getH(valueBg)/2), getlocal("tankAdventure_Lb1"), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(37,57,64)})
    local tempLb = G_addLb(valueBg, ccp(240, G_getH(valueBg)/2), getlocal("tankAdventure_property_"..petCfg.sx), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(37,57,64)})

    local valueBg2 = G_addSp(self.thisNode, ccp(self.dialogWidth/2,self.dialogHeight - 235), "tankAdventure_propertyBg.png", {anchorCcp = ccp(0.5,0.5), zorder = 3, scale = 1})
    G_addLb(valueBg2, ccp(35, G_getH(valueBg2)/2), getlocal("sample_challenge_tech_name_2"), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(145,145,145)})

    if tankAdventureVoApi:getPetUnlocked(petCfg.id) == true then
        G_addLb(valueBg, ccp(G_getPx(tempLb) + G_getW(tempLb) + 5, G_getH(valueBg)/2), getlocal("armorMatrix_suit_add_attr",{tankAdventureVoApi:getPetProperty(petID,1)[petCfg.sx]*100}), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(25, 166, 51)})
        G_addLb(valueBg2, ccp(350, G_getH(valueBg2)/2), (tankAdventureVoApi:getPetProperty(petID,2)*100).."%", G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(62,146,182)})
    else
        G_addLb(valueBg, ccp(G_getPx(tempLb) + G_getW(tempLb) + 5, G_getH(valueBg)/2), getlocal("armorMatrix_suit_add_attr",{tankAdventureVoApi:getPetPropertyPreView(petID,1)[petCfg.sx]*100}), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(25, 166, 51)})
        G_addLb(valueBg2, ccp(350, G_getH(valueBg2)/2), (tankAdventureVoApi:getPetPropertyPreView(petID,2)*100).."%", G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(62,146,182)})
    end

    local valueBg3 = G_addSp(self.thisNode, ccp(self.dialogWidth/2,self.dialogHeight - 270), "tankAdventure_propertyBg.png", {anchorCcp = ccp(0.5,0.5), zorder = 3, scale = 1})
    G_addLb(valueBg3, ccp(35, G_getH(valueBg3)/2), getlocal("tankAdventure_Lb6"), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(145,145,145)})
    G_addLb(valueBg3, ccp(350, G_getH(valueBg3)/2), petCfg.as, G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(62,146,182)})

    valueBg2:setOpacity(0)
    valueBg3:setOpacity(0)

    if self.dataTb.needBtn == true then
        local unlockNum = tankAdventureVoApi:getPetBarMaxNum()
        local setType = 1
        local changeFlag = true
        local btnLb = getlocal("mergeShop_superequip")
        local socketpetID = petID
        local curPetTb = tankAdventureVoApi:getPetTb()
        local btnY = 60
        for i = 1, unlockNum, 1 do
            if curPetTb[i] == nil then
                changeFlag = false
                setType = i
                break
            end
        end
        
        for k, v in pairs(tankAdventureVoApi:getPetTb()) do
            if v == petID then
                changeFlag = false
                btnLb = getlocal("accessory_unware")
                socketpetID = 0
                setType = k
            end
        end
        local function setPet()
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    tankAdventureVoApi:updateData(sData.data)
                    if self.dataTb.useFunc then
                        self.dataTb.useFunc()
                    end
                    self:closeNew()
                end
            end	
            if changeFlag == false then
                socketHelper:tankAdv_set(3,socketpetID,setType,socketCallback)
            elseif changeFlag == true then
                if self.dataTb.useFunc then
                    self.dataTb.useFunc(changeFlag)
                end
                self:closeNew()
            end
        end
        local equipBtn, equipMenu, btnLb1 = G_addBtn(self.thisNode, self.layerNum, ccp(160, btnY), btnLb, "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", setPet, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
        btnLb1:setColor(ccc3(51,51,51))
        local function upGrade()
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("equip_grow_success"), 30)
                    tankAdventureVoApi:updateData(sData.data)
                    self:refresh()
                    if self.dataTb.useFunc then
                        self.dataTb.useFunc()
                    end
                end
            end	
            socketHelper:tankAdv_upgrade(3,petID,nil,socketCallback)
        end
        local upgradeBtn, upMenu, btnLb2 = G_addBtn(self.thisNode, self.layerNum, ccp(self.dialogWidth - 160, btnY), getlocal("upgrade"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", upGrade, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
        btnLb2:setColor(ccc3(51,51,51))
        if tankAdventureVoApi:checkPetCanUpgrade(petID) == false then
            upgradeBtn:setEnabled(false)
        end
        if tankAdventureVoApi:getPetUnlocked(petCfg.id) == false then
            equipBtn:setEnabled(false)
        end
    end
end

function tankAdventurePetSD:disposeOther() 
    base:removeFromNeedRefresh(self)
end

function tankAdventurePetSD:tick() 
    
end
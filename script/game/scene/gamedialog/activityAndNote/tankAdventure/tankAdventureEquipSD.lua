tankAdventureEquipSD=newSmallDialog:new()

function tankAdventureEquipSD:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

-- 初始化内容，继承之后重写这个方法就行
function tankAdventureEquipSD:initContent()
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
    -- local mid_black = G_addScale9Sp(bg, ccp(mw / 2,G_getH(bg) - 190), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(488, 240), { anchorCcp = ccp(0.5,1), childNum=0})

    local conbg = G_addScale9Sp(bg, ccp(mw / 2,mh - 49), "ac_lhlj_content_sc9.png", CCRect(50, 50, 1, 1), CCSizeMake(514,145), {anchorCcp = ccp(0.5,1), childNum=1})

    self:refresh() 
end

function tankAdventureEquipSD:refresh() 
    if self ~= nil and self.thisNode ~= nil then
		self.thisNode:removeFromParentAndCleanup(true)
		self.thisNode = nil
	end

	self.thisNode = CCNode:create()
	self.thisNode:setPosition(0,0)
	self.bgLayer:addChild(self.thisNode,3)

    local colorTb = tankAdventureVoApi:getPColorTb()

    local iconBg = tankAdventureVoApi:getEquipIcon(self.thisNode,self.dataTb.id,{posTb = ccp(85, self.dialogHeight - 110),noPro = true})
    local equipID = self.dataTb.id
    local curLv = tankAdventureVoApi:getEquipLv(equipID)
    local needNum = tankAdventureVoApi:getCfg().exp[curLv]
    local curNum = tankAdventureVoApi:getEquipNum(equipID)
    local equipCfg,curEquipCfg
    for k, v in pairs(tankAdventureVoApi:getCfg().equiplist) do
        if v.id == equipID then
            equipCfg = v
            break
        end
    end
    local setType = (equipCfg.sx == "atk") and 1 or 2
    if tankAdventureVoApi:getCurEquip()[setType] then
        for k, v in pairs(tankAdventureVoApi:getCfg().equiplist) do
            if v.id == tankAdventureVoApi:getCurEquip()[setType] then
                curEquipCfg = v
                break
            end
        end
    end

    local nameBg = G_addScale9Sp(self.thisNode, ccp(G_getPx(iconBg)+G_getW(iconBg)/2, self.dialogHeight - 79), "ac_lhlj_white_sc9.png", CCRect(12, 12, 1, 1), CCSizeMake(375,36), { anchorCcp = ccp(0,1)})
    local nameKey =  "tankAdventure_equipName_"..equipCfg.sx
    local equipName = getlocal(nameKey)..getlocal("tankAdventure_quality_"..equipCfg.ra)
    local lb_name = G_addLb(nameBg, ccp(15, G_getH(nameBg)/2), equipName, G_getLS(20, 18), {anchorCcp = ccp(0, 0.5), fColor = ccc3(37,57,64)})
    G_addLb(nameBg, ccp(G_getPx(lb_name)+G_getW(lb_name)+5, G_getPy(lb_name)), getlocal("fightLevel",{curLv}), 20, {anchorCcp = ccp(0,0.5), fColor = ccc3(211, 115, 52)})
    local qBg = G_addSp(nameBg,ccp(G_getW(nameBg) + 8, G_getH(nameBg)),"ac_lhlj_levle_bg"..equipCfg.ra..".png",{anchorCcp = ccp(1, 0.5)})
    G_addLb(qBg, ccp(G_getW(qBg)/2, G_getH(qBg)/2), getlocal("tankAdventure_quality_"..equipCfg.ra), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5)}) -- , fColor = colorTb[skillCfg.rare]

    AddProgramTimer(self.thisNode, ccp(328,self.dialogHeight - 145), 74751, 11, curNum.."/"..needNum, "ac_lhlj_pro1.png", "ac_lhlj_pro2.png", 11, 0.8, 0.8,nil,nil,18)
    local ccprogress = self.thisNode:getChildByTag(74751)
    ccprogress = tolua.cast(ccprogress, "CCProgressTimer")
    ccprogress:setPercentage(curNum/needNum*100)

    local proTBg = G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2, self.dialogHeight-190), "ac_lhlj_black_sc9.png", CCRect(5,5, 1, 1), CCSizeMake(486, 210), {anchorCcp = ccp(0.5, 1), zorder = 3, scale = 1})
    -- G_addLb(valueBg, ccp(10, G_getH(valueBg)/2), getlocal("tankAdventure_Lb1"), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(37,57,64)})
    -- local tempLb = G_addLb(valueBg, ccp(240, G_getH(valueBg)/2), getlocal("tankAdventure_property_"..skillCfg.sx), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(37,57,64)})


    -- G_addLb(self.thisNode, ccp(115,self.dialogHeight - 82), equipName, G_getLS(20, 18), {anchorCcp = ccp(0,1), fColor = G_ColorWhite})
    -- G_addLb(self.thisNode, ccp(115,self.dialogHeight - 140), getlocal("fightLevel",{curLv}), 20, {anchorCcp = ccp(0,0), fColor = ccc3(197,162,108)})
    -- G_addLb(self.thisNode, ccp(510,self.dialogHeight - 82), getlocal("tankAdventure_quality_"..equipCfg.ra), G_getLS(20, 18), {anchorCcp = ccp(1,1), fColor = colorTb[equipCfg.ra]})


    for i = 1, 2, 1 do
        local valueBg = G_addScale9Sp(self.thisNode, ccp(self.dialogWidth/2,self.dialogHeight - 190 -i * 60), "tankAdventure_effDescBg.png", CCRect(18, 18, 1, 1), CCSizeMake(460, 37), {anchorCcp = ccp(0.5,0.5), zorder = 3, scale = 1})
        G_addWrapLb(valueBg, ccp(10, G_getH(valueBg)/2), getlocal("tankAdventure_Lb"..i), G_getLS(20, 18), 120, {anchorCcp = ccp(0,0.5), fColor = ccc3(37,57,64), lbType="left"})
        local tempLb = G_addLb(valueBg, ccp(180, G_getH(valueBg)/2), getlocal("tankAdventure_property_"..equipCfg.sx), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(37,57,64)})

        local showNum
        if tankAdventureVoApi:getEquipUnlocked(equipID) == true then
            showNum = math.floor(tankAdventureVoApi:getEquipProperty(equipID,i)[equipCfg.sx]*100)
        else
            showNum = math.floor(tankAdventureVoApi:getEquipPropertyPreView(equipID,i)[equipCfg.sx]*100)
        end
        local valueLb = G_addLb(valueBg, ccp(G_getPx(tempLb) + G_getW(tempLb)+5, G_getH(valueBg)/2), getlocal("armorMatrix_suit_add_attr",{showNum}), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(25, 166, 51)})
        if (i == 2) and (curEquipCfg) then
            local curNum = math.floor(tankAdventureVoApi:getEquipProperty(curEquipCfg.id,i)[curEquipCfg.sx]*100)
            if showNum > curNum then
                local arrowPic = G_addSp(valueBg, ccp(200 + G_getW(tempLb) + G_getW(valueLb), G_getH(valueBg)/2), "tankAdventure_nUpArrow.png", {anchorCcp = ccp(0,0.5)})
                G_addLb(valueBg, ccp(G_getPx(arrowPic) + G_getW(arrowPic) + 5, G_getH(valueBg)/2), getlocal("armorMatrix_suit_add_attr",{math.abs(showNum - curNum)}), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = ccc3(26, 138, 186)})
            elseif showNum < curNum then
                local arrowPic = G_addSp(valueBg, ccp(200 + G_getW(tempLb) + G_getW(valueLb), G_getH(valueBg)/2), "tankAdventure_nDownArrow.png", {anchorCcp = ccp(0,0.5)})
                G_addLb(valueBg, ccp(G_getPx(arrowPic) + G_getW(arrowPic) + 5, G_getH(valueBg)/2), getlocal("tankAdventure_Lb43",{math.abs(showNum - curNum)}), G_getLS(20, 18), {anchorCcp = ccp(0,0.5), fColor = G_ColorRed})
            end
        end
    end

    if self.dataTb.needBtn == true then
        local btnY = 70
        local btnLb = getlocal("mergeShop_superequip")
        local socketEquipId = equipID
        
        for k, v in pairs(tankAdventureVoApi:getCurEquip()) do
            if v == equipID then
                btnLb = getlocal("accessory_unware")
                socketEquipId = 0
                setType = k
            end
        end
        
        local function setEquip()
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    tankAdventureVoApi:updateData(sData.data)
                    self:closeNew()
                end
            end	
            socketHelper:tankAdv_set(1,socketEquipId,setType,socketCallback)
        end
        local equipBtn, equipMenu, btnLb1 = G_addBtn(self.thisNode, self.layerNum, ccp(160, btnY), btnLb, "ac_lhlj_btn_yellow.png", "ac_lhlj_btn_yellow.png", setEquip, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
        btnLb1:setColor(ccc3(51,51,51))

        local function upGrade()
            local function socketCallback(fn, data)
                local ret, sData = base:checkServerData(data)
                if ret == true then
                    smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), getlocal("equip_grow_success"), 30)
                    tankAdventureVoApi:updateData(sData.data)
                    self:refresh()
                end
            end	
            socketHelper:tankAdv_upgrade(1,equipID,nil,socketCallback)
        end
        local upgradeBtn, upMenu, btnLb2 = G_addBtn(self.thisNode, self.layerNum, ccp(self.dialogWidth - 160, btnY), getlocal("upgrade"), "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", upGrade, {anchorCcp=ccp(0.5,0.5),lbTag=74751,touchNum=8})
        btnLb2:setColor(ccc3(51,51,51))
        if tankAdventureVoApi:checkEquipCanUpgrade(equipID) == false then
            upgradeBtn:setEnabled(false)
        end
        if tankAdventureVoApi:getEquipUnlocked(equipID) == false then
            equipBtn:setEnabled(false)
        end
    end
end

function tankAdventureEquipSD:disposeOther() 
    base:removeFromNeedRefresh(self)
end

function tankAdventureEquipSD:tick() 
    
end
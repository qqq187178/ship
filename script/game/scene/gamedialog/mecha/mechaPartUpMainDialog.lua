
-- 灭世机甲 部位强化主界面
mechaPartUpMainDialog=commonDialog:new()

function mechaPartUpMainDialog:new(mechaId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mechaId = mechaId

    G_ap("public/mecha/mechaImage_partUp")
    G_ap("public/mecha/mechaImage_part_"..mechaId)
    G_ap("public/mecha/mechaImage_partUp_"..mechaId)

    if mechaId ~= "m2" then -- 复用几个技能图标
        G_ap("public/mecha/mechaImage_partUp_m2")
    end

    return nc
end

function mechaPartUpMainDialog:dispose()

    if self.upgradeFlag == true then
        eventDispatcher:dispatchEvent("mecha.main.refresh",{oType="upgrade"})
    end

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    G_rp("public/mecha/mechaImage_part_"..self.mechaId)
    G_rp("public/mecha/mechaImage_partUp_"..self.mechaId)
    if self.mechaId ~= "m2" then
        G_rp("public/mecha/mechaImage_partUp_m2")
    end

    self = nil

    G_rp("public/mecha/mechaImage_partUp")
    G_rj("public/mecha/mecha_partUpBg1.jpg")
    G_rj("public/armyUniform/armyUniformTech_bkg3.png")
end

function mechaPartUpMainDialog:resetTab()
    self.panelLineBg:setVisible(false)
    self:initContent()
end

function mechaPartUpMainDialog:initContent()
    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 2)

    G_addSp_noPlist(self.contentBg, "public/mecha/mecha_partUpBg1.jpg", ccp(0,G_SH-85), {anchorCcp=ccp(0,1), childNum=0})
    
    G_addInfoBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-120), 3, "mecha_partUp_info", {clickHandler=clickInfoHandler,touchNum=6,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=20})

    local btnItem, btnMenu, btnLb
    local function skillSelectHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local function refreshCallBack()
            G_showLoginLoading()
            self:initSkillList()
            if G_isNull(btnItem) == false then
                if mechaVoApi:checkPartUpSkillHas(self.mechaId) == true then
                    G_addRedPointSp(btnItem,ccp(59,53))
                else
                    G_removeRedPointSp(btnItem)
                end
            end
            G_cancleLoginLoading()
        end
        mechaVoApi:showPartUpSkillDialog(self.layerNum+1,self.mechaId,refreshCallBack)
    end
    btnItem, btnMenu, btnLb = G_addBtn(self.contentBg, self.layerNum, ccp(G_SW-50, G_SH-195), getlocal("mecha_partUp_skillBtn"), "mecha_partUp_skillBtn.png","mecha_partUp_skillBtn.png", skillSelectHandler, {fsize=G_getLS(20,16),textWidth=115, textPosType=1, useBtn6=true, anchorCcp=ccp(0.5,0.5), touchNum=6, childNum=20})
    btnLb:setPositionY(G_getPy(btnLb)+10)
    G_addSp(btnLb, getCenterPoint(btnLb), "mecha_funcBtn_bg.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=-1, scale=1.2})
    self.skillSelectBtnItem = btnItem
    self:refreshSkillBtnRedPoint()

    self:initBody()

    self:refreshPartInfo()
end

function mechaPartUpMainDialog:refreshSkillBtnRedPoint()
    if G_isNull(self.skillSelectBtnItem) == false then
        if mechaVoApi:checkPartUpSkillHas(self.mechaId) == true then
            G_addRedPointSp(self.skillSelectBtnItem,ccp(59,53))
        else
            G_removeRedPointSp(self.skillSelectBtnItem)
        end
    end
end

function mechaPartUpMainDialog:initBody()
    local mechaNode = CCNode:create()
    mechaNode:setContentSize(CCSizeMake(G_SW,G_SH))
    mechaNode:setAnchorPoint(ccp(0.5,0.5))
    mechaNode:setPosition(G_SW/2,G_SH-360)
    self.contentBg:addChild(mechaNode,1)
    local GH=1136
    local posTb = {
        m1 = {ccp(333.5,G_SH-477.5), ccp(333.5, G_SH-557.5), ccp(339.5, G_SH-514.5), ccp(320.5, G_SH-679.5), ccp(325.5, G_SH-771.5)},
        m2 = {ccp(328, G_SH-451), ccp(332.5, G_SH-560.5), ccp(331.5, G_SH-492.5), ccp(307.5, G_SH-626.5), ccp(319, G_SH-760)},
        m3 = {ccp(323,G_SH-446.5), ccp(322.5, G_SH-583), ccp(319.5, G_SH-437), ccp(310, G_SH-661.5), ccp(320, G_SH-807)},
        m4 = {ccp(297,G_SH-435), ccp(349, G_SH-473), ccp(303, G_SH-485), ccp(259, G_SH-700), ccp(287, G_SH-737)},
        m5 = {ccp(285,G_SH-GH+721.5-200), ccp(319, G_SH-GH+665-200), ccp(323, G_SH-GH+721.5-200), ccp(325.5, G_SH-GH+721-200), ccp(309.5, G_SH-GH+581-200)},
        m6 = {ccp(355.5,G_SH-GH+821-180), ccp(364, G_SH-GH+582-180), ccp(366.5, G_SH-GH+681-180), ccp(136.5, G_SH-GH+483-180), ccp(362.5, G_SH-GH+480.5-180)},
    }
    local mechaMakeCfg = mechaVoApi:getCfg("mechaMakeList")[self.mechaId]
    local yDiff = self.mechaId == "m4" and -10 or 0
    for k,v in pairs(mechaMakeCfg) do
        G_addSp(mechaNode, ccp(posTb[self.mechaId][v.mp].x,posTb[self.mechaId][v.mp].y+yDiff), "mecha_partBlue_"..self.mechaId.."_"..v.mp..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=6-k})
    end
    local shadowPosTb = { m1=ccp(315, G_SH-870), m2=ccp(333, G_SH-863), m3=ccp(315, G_SH-870), m4=ccp(343, G_SH-849), m5=ccp(343, G_SH-849), m6=ccp(343, G_SH-849)}
    local shadowSp = G_addSp(mechaNode, shadowPosTb[self.mechaId], "mecha_partUp_shadow_"..self.mechaId..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0})
    if self.mechaId == "m1" then
        shadowSp:setScale(1.05)
    end
end

function mechaPartUpMainDialog:refreshPartInfo()

    if self.partInfoLayer then
        self.partInfoLayer:removeFromParentAndCleanup(true)
        self.partInfoLayer = nil
    end

    self.partInfoLayer=CCLayer:create()
    self.partInfoLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.partInfoLayer:setAnchorPoint(ccp(0,0))
    self.partInfoLayer:setPosition(0,0)
    self.contentBg:addChild(self.partInfoLayer, 2)

    G_addWrapLb(self.partInfoLayer, ccp(G_SW/2,G_SH-110), getlocal("reactor_power",{mechaVoApi:getPartUpPowerTotal(self.mechaId)}), G_getLS(24,20), 400, {anchorCcp=ccp(0.5,0.5), childNum=11, lbType="center", lbTypeV="center"})
    
    self:initPartBtn()
    self:initSkillList()
    self:initBottomContent()
    self:refreshSkillBtnRedPoint()
end

function mechaPartUpMainDialog:initPartBtn()

    local partList = mechaVoApi:getPartUpCfg(self.mechaId)

    local function clickPartHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local mp = tag - 10
        local function refreshCallBack()
            self.upgradeFlag = true
            G_showLoginLoading()
            self:refreshPartInfo()
            G_cancleLoginLoading()
        end
        mechaVoApi:showPartUpLevelDialog(self.layerNum+1,self.mechaId,refreshCallBack,mp)
    end

    local posX, posY = 10, G_SH-215
    local colorTb = {G_ColorWhite, ccc3(125,248,255), ccc3(245,243,202)}
    for k,v in pairs(partList) do
        local percent = mechaVoApi:getPartUpPercent(self.mechaId,k)
        local status = mechaVoApi:getPartUpStatus(self.mechaId,k)
        local partIconBg = G_addSp(self.partInfoLayer, ccp(posX, posY), "mecha_partUp_partIconBg"..status..".png", {noTouch=true, anchorCcp=ccp(k > 3 and 1 or 0, 0.5), childNum=1})
        G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partUp_partIcon"..status..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=1})
        -- 加触摸
        local touchSp = G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partUp_partIconBg"..status..".png", {tag=10+k, layerNum=self.layerNum, touchNum=6, callFun=clickPartHandler, anchorCcp=ccp(0.5,0.5), childNum=-1})
        touchSp:setVisible(false)
        -- 未解锁加锁头
        if status == 0 then
            G_addSp(partIconBg, getCenterPoint(partIconBg), "mecha_partUp_lock.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=2})
        end
        -- 材料可强化，加红点
        if mechaVoApi:checkPartUpCanUpgradeOfPart(self.mechaId,k) == true then
            G_addRedPointSp(partIconBg, ccp(50,48))
        end
        local lineSp = G_addSp(partIconBg, ccp(k > 3 and 0 or G_getW(partIconBg), G_getH(partIconBg)/2), "mecha_partUp_line.png", {noTouch=true, anchorCcp=ccp(k > 3 and 1 or 0,0.5), childNum=1})

        local partNameLb = G_addWrapLb(partIconBg, ccp(k > 3 and 0-5 or G_getW(partIconBg)+5, G_getPy(lineSp)+5), getlocal("mecha_part_name_"..k), G_getLS(20,16), 120, {fColor=colorTb[status+1], anchorCcp=ccp(k > 3 and 1 or 0, 0), childNum=1, lbType=(k>3 and "right" or "left"), lbTypeV="bottom"})
        local partNameBgSp = G_addSp(partIconBg, ccp(G_getPx(partNameLb)+(k>3 and 5 or -5),G_getPy(partNameLb)-3), "item_numBg.png", {opacity=220, noTouch=true, anchorCcp=ccp(k > 3 and 1 or 0,0), childNum=0})
        partNameBgSp:setScaleX(1.2)
        partNameBgSp:setScaleY((G_getH(partNameLb)+5)/G_getH(partNameBgSp))

        if k < 4 then
            lineSp:setFlipX(true)
            partNameBgSp:setFlipX(true)
        end
            
        local barPosX = k > 3 and 0-41 or G_getW(partIconBg)+41
        local barPic = status == 0 and 1 or status
        -- 加进度
        local bar = AddProgramTimer(partIconBg,ccp(barPosX, G_getH(partIconBg)/2-8),211,222,nil,"mecha_partUp_mainBarBg.png","mecha_partUp_mainBar"..barPic..".png",233,nil,nil,nil,nil,1)
        if status > 0 then
            bar:setPercentage(percent)
        end
        if k > 3 then
            local barBg = tolua.cast(partIconBg:getChildByTag(233), "CCSprite")
            barBg:setScaleX(-1)
            bar:setScaleX(-1)
        end
        local str = percent .. "%"
        if status == 0 then
            str = getlocal("alien_tech_used_status_3") 
        end
        local barLb = G_addLb(partIconBg, ccp(k > 3 and 0 or G_getW(partIconBg), 14), str, 20, {anchorCcp=ccp(k > 3 and 1 or 0, 1), childNum=1})

        if k ~= 3 then
            posY = posY - 105
        else
            posX = G_SW - 10
        end
    end

end

function mechaPartUpMainDialog:initSkillList()

    if G_isNull(self.skillLayer) == false then
        self.skillLayer:removeFromParentAndCleanup(true)
        self.skillLayer = nil
    end

    self.skillLayer=CCLayer:create()
    self.skillLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.skillLayer:setAnchorPoint(ccp(0,0))
    self.skillLayer:setPosition(0,0)
    self.partInfoLayer:addChild(self.skillLayer, 1)

    local posY = 315
    local skillMaxNum = 5
    local posXTb = G_getIconSequencePosx(2,105,G_SW/2,skillMaxNum)

    local function clickSkillHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local idx = tag - 10
        local skillKey = mechaVoApi:getPartUpSkillList(self.mechaId, idx)
        if skillKey then
            mechaVoApi:showPartUpSkillDetailSD(self.layerNum+1,self,skillKey)
        end
    end

    for i=1,skillMaxNum,1 do
        local skillKey = mechaVoApi:getPartUpSkillList(self.mechaId, i)
        local iconSp 
        if skillKey then
            iconSp = CCSprite:createWithSpriteFrameName(mechaVoApi:getPartUpSkillIconPic(skillKey))
            local touchSp = G_addSp(iconSp, getCenterPoint(iconSp), mechaVoApi:getPartUpSkillIconPic(skillKey), {layerNum=self.layerNum, touchNum=6, callFun=clickSkillHandler, anchorCcp=ccp(0.5,0.5), childNum=1})
            touchSp:setTag(10+i)
            touchSp:setVisible(false)
        else
            iconSp = CCSprite:createWithSpriteFrameName("mecha_skill_null.png")
        end
        iconSp:setAnchorPoint(ccp(0.5,0))
        iconSp:setPosition(posXTb[i],posY+G_getLS(30,40))
        self.skillLayer:addChild(iconSp,6)

        local nameStr = getlocal("email_zanwu")
        if skillKey then
            nameStr = mechaVoApi:getPartUpSkillName(skillKey)
        end
        G_addWrapLb(self.skillLayer, ccp(posXTb[i],posY+G_getLS(15,20)), nameStr, G_getLS(20,16), 95, {anchorCcp=ccp(0.5,0.5), childNum=7, lbType="center", lbTypeV="center"})
    end
end

function mechaPartUpMainDialog:initBottomContent()
    local bottomBg = G_addSp_noPlist(self.partInfoLayer, "public/armyUniform/armyUniformTech_bkg3.png", ccp(G_SW/2, 0), {anchorCcp=ccp(0.5, 0), childNum=5})

    local bgWidth, bgHeight = G_getW(bottomBg), G_getH(bottomBg)

    G_addWrapLb(bottomBg, ccp(bgWidth/2,bgHeight-20), getlocal("mecha_partUp_activeAttr"), G_getLS(24,20), 210, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})

    local posY = bgHeight - 55
    local attData = mechaVoApi:formatMechaAttr(mechaVoApi:getPartUpAddAttr(self.mechaId))
    local advAtt = superEquipVoApi:getEquipAttUpForShow(mechaVoApi:getPartUpAdvanceAddAttr(self.mechaId))
    for k,v in pairs(advAtt) do
        table.insert(attData, v)
    end
    local cellHeight = 35
    for k,v in pairs(attData) do
        if k % 2 == 1 then
            G_addScale9Sp(bottomBg, ccp(bgWidth/2,posY), "newUI_bkg9.png", CCRect(9, 9, 1, 1), CCSizeMake(bgWidth, cellHeight), {anchorCcp=ccp(0.5,1), childNum=1})
        end

        local nameStr, valueStr = nil, nil
        if k < 4 then
            nameStr = getlocal("mecha_attrShow_str"..k,{getlocal("mecha_upgrade_attackType"..mechaVoApi:getMechaSpType(self.mechaId))})
            valueStr = v
        else
            nameStr = getlocal("superEquip_attUp_"..v[1])
            valueStr = v[2]
        end
        local nameLb = G_addWrapLb(bottomBg, ccp(35,posY-cellHeight/2), nameStr, G_getLS(20,16), 400, {anchorCcp=ccp(0,0.5), childNum=1, lbType="center", lbTypeV="center"})    
        G_addWrapLb(bottomBg, ccp(G_getPx(nameLb)+G_getW(nameLb)+20,G_getPy(nameLb)), valueStr, G_getLS(20,18), 130, {fColor=G_ColorEquipGreen,anchorCcp=ccp(0,0.5), childNum=1, lbType="left", lbTypeV="center"})    

        posY = posY - cellHeight
    end
end

function mechaPartUpMainDialog:initTableView()
    
end
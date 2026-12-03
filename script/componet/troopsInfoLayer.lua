troopsInfoLayer={}

function troopsInfoLayer:new()
    local nc={
      clayer=nil,            --背景sprite
      layerNum=nil,
      parentLayer=nil,
      posTab={},
      multTouch=false,
      isMoved=false,
      cIdx=1,--当前显示的类型 1舰队 2将领 3AI部队


      tHeight = G_VisibleSizeHeight/2+240,
      notTouch = false,

      listTb={{},{},{},{},{},{}}; --所有的船皮肤

    }
    setmetatable(nc,self)
    self.__index=self

    spriteController:addPlist("public/troopAddAnimate.plist")
    spriteController:addTexture("public/troopAddAnimate.pvr.ccz")
    G_ap("public/aiTroops/aiTroops_ship_new2", 1, true)
    return nc
end


function troopsInfoLayer:getPy()
    self.tHeight=G_SH-300
end

function troopsInfoLayer:initTabBtn(sy)
    local function tabFun(a,b,tag)
        self:changeTab(tag)
    end
    local tabBkg=G_addSp(self.layer, ccp(0,sy-10), "troops_tabBkg.png", {anchorCcp=ccp(0,0)})
    local midY=G_getH(tabBkg)*0.5
    self.tab1=G_addSp(tabBkg, ccp(10,midY), "troops_tab1.png", {tag=1, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=tabFun})
    self.tab2=G_addSp(tabBkg, ccp(170,midY), "troops_tab2.png", {tag=2, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=tabFun})
    self.tab3=G_addSp(tabBkg, ccp(330,midY), "troops_tab3.png", {tag=3, anchorCcp=ccp(0,0.5), layerNum=self.layerNum, callFun=tabFun})
    self.tab11=G_addSp(tabBkg, ccp(10,midY), "troops_tab11.png", {anchorCcp=ccp(0,0.5)})
    self.tab22=G_addSp(tabBkg, ccp(170,midY), "troops_tab22.png", {anchorCcp=ccp(0,0.5)})
    self.tab33=G_addSp(tabBkg, ccp(330,midY), "troops_tab33.png", {anchorCcp=ccp(0,0.5)})
    self.tab22:setVisible(false)
    self.tab33:setVisible(false)

    self.tabLb1=G_addLb(tabBkg, ccp(G_getPx(self.tab1)+108,midY), getlocal("newUI_troops_tab1"), self.btnFontSize, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.tabLb2=G_addLb(tabBkg, ccp(G_getPx(self.tab2)+108,midY), getlocal("newUI_troops_tab2"), self.btnFontSize, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.tabLb3=G_addLb(tabBkg, ccp(G_getPx(self.tab3)+108,midY), getlocal("newUI_troops_tab3"), self.btnFontSize, {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.tabLb2:setColor(G_ColorGray2)
    self.tabLb3:setColor(G_ColorGray2)
end

function troopsInfoLayer:changeTab(tag)
    self.tab11:setVisible(false)
    self.tab22:setVisible(false)
    self.tab33:setVisible(false)
    self.tabLb1:setColor(G_ColorGray2)
    self.tabLb2:setColor(G_ColorGray2)
    self.tabLb3:setColor(G_ColorGray2)
    if self["tab"..tag..tag] then
        self["tab"..tag..tag]:setVisible(true)
        self["tabLb"..tag]:setColor(G_ColorWhite)
    end

    self:changeHeroOrTank(tag)

end

function troopsInfoLayer:initLayer(layer,layerNum,tankSlotVo,sy)
    self.layerNum=layerNum
    self.parentLayer=layer
    self.layer=layer
    self.tankSlotVo=tankSlotVo
    self.sy=sy

    self:getPy()

    self.btnFontSize = G_getLS(22,18)

    local planeId = planeVoApi:getPlaneIdBySlotId(self.tankSlotVo.slotId)
    local equipSkillStr = redEquipVoApi:getEquipTreeSkillBySlotId(self.tankSlotVo.slotId)
    local airShipId = warAirShipTroopsVoApi:getAttackSlotAirShip(self.tankSlotVo.slotId)
    local superEquipId = superEquipVoApi:getEquipBySlotId(self.tankSlotVo.slotId) 
    local mechaId = mechaTroopsVoApi:getAttackSlotMecha(self.tankSlotVo.slotId)

    self:initTabBtn(sy)
    self:changeHeroOrTank(1)
    self:initOther(planeId, airShipId, superEquipId, equipSkillStr, mechaId)
end

function troopsInfoLayer:initOther(planeId, airShipId, superEquipId, equipSkillStr, mechaId)
    local planeBkg=G_addSp(self.layer, ccp(20,0), "troops_default.png", {anchorCcp=ccp(0,0)})
    -- 是否显示飞机
    if planeId then
        G_addSp(planeBkg, ccp(0, 0), "troops_icon4.png", {anchorCcp=ccp(0,0)})
        local showPlaneSp1,showNameLb1 = planeVoApi:getPlaneIconNoBg(planeBkg,"p"..planeId,18)
        planeBkg:addChild(showPlaneSp1,5)
        showNameLb1:setPositionY(G_getPy(showNameLb1)-20)
    end

    -- 是否显示超级武器
    local equipBkg=G_addSp(self.layer, ccp(135,0), "troops_default.png", {anchorCcp=ccp(0,0)})

    if superEquipId then
        local isMaster,equipArr = superEquipVoApi:checkIfIsMasterById(superEquipId)
        local equipCfg
        local iconAndNameId
        local equipVo = nil
        local masterData
        if isMaster == true then
            if equipArr then
                equipCfg = superEquipVoApi:getEquipCfgById(equipArr[1])
                iconAndNameId = equipArr[12] or equipArr[1]
            else
                masterData = superEquipVoApi:getSEMasterData(superEquipId)
                if masterData then
                    equipCfg = superEquipVoApi:getEquipCfgById(masterData.type)
                    iconAndNameId = masterData.id
                end
            end
        else
            equipCfg,equipVo = superEquipVoApi:getEquipCfgById(superEquipId)
            iconAndNameId = equipCfg.redKey or superEquipId
        end
        local iconStr = superEquipVoApi:getSuperEquipPicNameById(iconAndNameId)

        -- 带有超级装备的按钮1
        local equipSp1 = CCSprite:createWithSpriteFrameName("troops_icon4.png")
        local showEquipSp1 = CCSprite:createWithSpriteFrameName(iconStr)
        showEquipSp1:setScale(0.6)
        showEquipSp1:setPosition(G_getC(equipSp1))
        equipSp1:addChild(showEquipSp1)
        -- 装备名称
        local nameStr = superEquipVoApi:getEquipName(iconAndNameId,equipVo)

        local gsize = 18

        -- 显示名字
        local nameLb = GetTTFLabelWrap(nameStr,gsize,CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,0))
        nameLb:setPosition(ccp(equipSp1:getContentSize().width/2-7,-25))
        equipSp1:addChild(nameLb)
        if isMaster == true then
            local starSp,starPosX
            local starSize = 15
            local colorTab
            if equipArr then
                local _,__,posTb = superEquipVoApi:getAttAndStrongAndSkillForReport(equipArr)
                colorTab = superEquipVoApi:getMasterPosEquipColorTbByPosTb(posTb)
            else
               colorTab = masterData:getPosEquipColorTb()
            end
            local len = superEquipVoApi:getSEMasterMaxPos()
            -- 装配位
            for k=1,len do
                starSp = CCSprite:createWithSpriteFrameName("seMaster_posColor_"..(colorTab[k] or 0)..".png")
                starSp:setScale(starSize/starSp:getContentSize().width)
                starPosX = equipSp1:getContentSize().width/2-19-starSize/2*(len-1)+starSize*(k-1)
                starSp:setPosition(ccp(starPosX,equipSp1:getContentSize().height-12))
                equipSp1:addChild(starSp)
            end
        else
            -- 文字变色
            if equipCfg.color==2 then
                nameLb:setColor(G_ColorEquipGreen)
            elseif equipCfg.color==3 then
                nameLb:setColor(G_ColorEquipBlue)
            elseif equipCfg.color==4 then
                nameLb:setColor(G_ColorEquipPurple)
            elseif equipCfg.color==5 then
                nameLb:setColor(G_ColorEquipOrange)
            elseif equipCfg.color==6 then
                nameLb:setColor(G_ColorRedFlower)
            end
            -- 星星
            local starSp
            local starPosX = equipSp1:getContentSize().width/2
            local starSize = 15
            local starPosXTb = G_getIconSequencePosx(1,starSize,5+starSize/2,equipCfg.color)
            for k=1,equipCfg.color do
                starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
                starSp:setScale(starSize/starSp:getContentSize().width)
                starPosX = starPosXTb[k]--equipSp1:getContentSize().width/2-19-starSize/2*(equipCfg.color-1)+starSize*(k-1)
                starSp:setPosition(ccp(starPosX,equipSp1:getContentSize().height-12))
                equipSp1:addChild(starSp)
            end
        end
        equipSp1:setAnchorPoint(ccp(0,0))
        equipSp1:setPosition(ccp(0,0))
        equipBkg:addChild(equipSp1,1)

        -- 添加装备技能图标
        if redEquipVoApi:techTreeOpen()==true and equipSkillStr then
            local classId,skillId = redEquipVoApi:getClassAndSkillId(equipSkillStr)
            local cfg = redEquipVoApi:getTreeSkillCfg(classId,skillId)
            if cfg then
                local skillIconSp1 = CCSprite:createWithSpriteFrameName(cfg.icon)
                skillIconSp1:setAnchorPoint(ccp(0.5,0))
                skillIconSp1:setPosition(90,0)
                skillIconSp1:setScale(40/skillIconSp1:getContentSize().height)
                equipSp1:addChild(skillIconSp1,10)
            end
        end
    end

    local airBkg=G_addSp(self.layer, ccp(250,0), "troops_default.png", {anchorCcp=ccp(0,0)})
    if airShipId then
        G_addSp(airBkg, ccp(0, 0), "troops_icon4.png", {anchorCcp=ccp(0,0)})
        G_addSp(airBkg, ccp(0, 0), "airship_prop_"..airShipId..".png", {anchorCcp=ccp(0,0)})

        -- 显示名字
        local nameStr=warAirShipStrengApi:getInfoById(airShipId).airShipName
        local nameLb = GetTTFLabelWrap(nameStr,G_getLS(18,15),CCSizeMake(110,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
        nameLb:setAnchorPoint(ccp(0.5,1))
        nameLb:setPosition(ccp(airBkg:getContentSize().width/2,-5))
        airBkg:addChild(nameLb)
    end

    if G_checkSwitchOpen("mechaSwitch") then
        local mechaBkg=G_addSp(self.layer, ccp(10,106), "mecha_fight_btnBg1.png", {noTouch=true,childNum=10,anchorCcp=ccp(0,0)})
        if mechaId then
            G_changeSprite(mechaBkg, "mecha_fight_btnBg2.png")
            G_addSp(mechaBkg, ccp(0, 0), "mecha_fight_btn_"..mechaId..".png", {anchorCcp=ccp(0,0), noTouch=true, chilNum=1})
        end
    end
end


function troopsInfoLayer:changeHeroOrTank(cIdx)
    local layer=self.layer

    local tanksTb=self.tankSlotVo.troops
    local heroTb = heroVoApi:getHeroTbBySlotId(self.tankSlotVo.slotId)
    local aiTb = AITroopsFleetVoApi:getAiTbBySlotId(self.tankSlotVo.slotId)

    local tHeight = self.tHeight
    local tx=-20
    local ty=self.sy+190
    local posTb={ccp(175+tx,ty-285), ccp(352+tx,ty-372), ccp(526+tx,ty-454), ccp(122+tx,ty-469), ccp(298+tx,ty-555), ccp(472+tx,ty-636)}
    
    -- 排列按钮
    for i=0,1,1 do
        for j=0,2,1 do
            local tag=((j+1)+(i*3))
            local bgSp = tolua.cast(layer:getChildByTag(tag),"CCSprite")
            if bgSp ==nil then
                local pos=posTb[tag]
                self.posTab[tag]=pos
                local lSp=G_addSp(layer, pos, "troops_boatBkg.png", {anchorCcp=ccp(0.5,0.5)})
                G_addSp(lSp, G_getC(lSp), "troops_num"..tag..".png", {anchorCcp=ccp(0.5,0.5)})

                bgSp=G_addSp(layer, pos, "troops_boatBkg.png", {anchorCcp=ccp(0.5,0.5), tag=tag, opacity=0})
            end
             self:removeTouchSp(bgSp, tag)

            --显示舰队
            if cIdx==1 then
                -- 舰队图像
                if tanksTb~=nil and SizeOfTable(tanksTb)>0 then
                    if tanksTb[tag]~=nil and SizeOfTable(tanksTb[tag])>0 then
                        local id=tanksTb[tag][1]
                        local num=tanksTb[tag][2]
                        if id~=0 then
                            self:addTouchSp(bgSp,id,num,layerNum,layer,cIdx,tag)
                        end                
                    end
                end
            elseif cIdx==2 then --显示将领
                -- 获取将领数据
                local hid = heroTb[tag]
                local hVo=heroVoApi:getHeroByHid(hid)
                local productOrder
                if hVo then
                    productOrder = hVo.productOrder
                end
                if hVo then
                    self:addHeroTouchSp(bgSp,hVo.hid,hVo.productOrder,layerNum,layer,cIdx)
                end
            elseif cIdx==3 then --显示AI部队
                self:checkMaxAi(aiTb)
            end
        end
    end
end

function troopsInfoLayer:checkMaxAi(aiTroopsTb)
    local useNum=0

    for k,v in pairs(aiTroopsTb) do
        if v and v~=0 then
            useNum=useNum+1
        end
    end

    for i=1,6 do
        local v=aiTroopsTb[i]
        local sp=self.parentLayer:getChildByTag(i)
        if v and v~=0 then
            local avo=nil
            
            -- if self.type>1000 then
            --     local aidArr=Split(v,"-")
            --     if #aidArr>1 then
            --         avo=aiVo:new(aidArr[1], {aidArr[2], aidArr[4], aidArr[3]})
            --     end
            -- else
                avo=aiTroopsVoApi:getAiVoByAid(v)
            -- end
            self:addAiTouchSp(sp, i, avo, avo==nil)
        elseif useNum>=3 then
            self:addAiTouchSp(sp, i)
        else
            self:addAiTouchSp(sp, i, nil, true)
        end
    end
end

function troopsInfoLayer:removeTouchSp(parent, idx)
    local spA=parent:getChildByTag(2)
    if spA then
        spA:removeFromParentAndCleanup(true)
    end

    if self.listTb and self.listTb[idx] and self.listTb[idx].plist then
        spriteController:removePlist(self.listTb[idx].plist)
        spriteController:removeTexture(self.listTb[idx].png)
        self.listTb[idx]={}
    end
end

function troopsInfoLayer:addAiTouchSp(parent, pos, aiVo)
    self:removeTouchSp(parent, pos)

    if aiVo==nil then
        local addLayer=CCLayer:create();
        parent:addChild(addLayer)
        addLayer:setTag(2)

        local spDelect=CCSprite:createWithSpriteFrameName("ai_lock.png")
        spDelect:setAnchorPoint(ccp(0.5,0.5))
        spDelect:setPosition(G_getW(parent)*0.5, G_getH(parent)*0.5)
        addLayer:addChild(spDelect,5)

        return
    end

    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)

    local cx=G_getW(parent)*0.5
    local cy=G_getH(parent)*0.5

    local aSp=G_addSp(addLayer, ccp(cx,cy), aiVo.tIcon1 , {anchorCcp=ccp(0.5,0.5), scale=1})
    aSp:setFlipX(true)
    
    local cy2=cy-35
    local tzg=G_addSp(addLayer, ccp(cx,cy2), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale=1.2})
    G_addWrapLb(addLayer, ccp(cx,cy2), aiVo.name, G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center"})
    G_addLb(addLayer, ccp(cx,cy2), G_LV()..aiVo.lv, 18, {anchorCcp=ccp(0.5,1), childNum=5})

end


function troopsInfoLayer:addTouchSp(parent,id,num,layerNum,layer,cIdx,pos)
    local addLayer=CCLayer:create()
    parent:addChild(addLayer)
    addLayer:setTag(2)

    id = tonumber(id) or tonumber(RemoveFirstChar(id))
    --士兵图像
    local touchSp, plist = tankVoApi:getFleetPicSp2(id)
    local cx=G_getW(parent)*0.5
    local cy=G_getH(parent)*0.5
    touchSp:setPosition(cx,cy)
    addLayer:addChild(touchSp,3)

    if pos then
        if self.listTb[pos] and self.listTb[pos].plist then
            print("error!!!\nerror!!!\nerror!!!\nerror!!!\nerror!!!\nerror!!!\n")
        end
        self.listTb[pos]=plist
    end

    
    local cy2=cy-35
    local tzg=G_addSp(addLayer, ccp(cx,cy2), "troops_boatNameBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=4, scale=1.2})
    G_addWrapLb(addLayer, ccp(cx,cy2), getlocal(tankCfg[id].name), G_getLS(20,16), 220, {anchorCcp=ccp(0.5,0), childNum=5, lbType="center"})
    G_addLb(addLayer, ccp(cx,cy2), num, 18, {anchorCcp=ccp(0.5,1), childNum=5})


end

function troopsInfoLayer:addHeroTouchSp(parent,hid,productOrder,layerNum,layer,cIdx,isGary)
    local addLayer=CCLayer:create();
    parent:addChild(addLayer)
    addLayer:setTag(2)

    local heroBkg=heroVoApi:getHeroIcon2(hid,productOrder,addLayer)
    heroBkg:setScale(0.7)
    heroBkg:setPosition(G_getW(parent)*0.5, G_getH(parent)*0.5+3)

end

function troopsInfoLayer:dispose()
    for k,v in pairs(self.listTb) do
        if v then
            spriteController:removePlist(v.plist)
            spriteController:removeTexture(v.png)
        end
    end
    self.listTb={{},{},{},{},{},{}};
    self.posTab={}
    spriteController:removePlist("public/troopAddAnimate.plist")
    spriteController:removeTexture("public/troopAddAnimate.pvr.ccz")
    -- spriteController:removeTexture("public/newUI_troops/troops_bkg.jpg")
    G_rp("public/aiTroops/aiTroops_ship_new2")
end 

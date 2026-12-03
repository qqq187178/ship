local crazytankPlayerDetailSmallDialog = class("crazytankPlayerDetailSmallDialog", smallDialog:new())

function crazytankPlayerDetailSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankPlayerDetailSmallDialog:dispose()
    crazytankVoApi:removeShowedDialog(self)
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazytank_mainbg.jpg")
    if self.mainTankId then
    	-- G_rp(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.mainTankId)))
    end
    G_rp("public/crazytank/crazypet_imgs")
    G_rp("public/crazytank/crazypet_imgs2")
    G_rp("public/crazytank/crazypet_imgs3")
    -- G_rp("public/crazytank/crazypet_skill_icons")
    self.mainTankId = nil
end

function crazytankPlayerDetailSmallDialog:showPlayerDetailDialog(data, layerNum)
    crazytankPlayerDetailSmallDialog:create():initPlayerDetailDialog(data, layerNum)
end

function crazytankPlayerDetailSmallDialog:initPlayerDetailDialog(data, layerNum)
    -- G_ap("public/crazytank/crazypet_imgs", nil, true)
    -- G_ap("public/crazytank/crazypet_imgs2", nil, true)
    -- G_ap("public/crazytank/crazypet_imgs3")
    -- G_ap("public/crazytank/crazypet_skill_icons")
    self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.petcfg = crazytankVoApi:getPetCfg()

    local crazytank = data.crazytank
    local crazytower = data.crazytower

    local vo, crazywkVo = crazytankVoApi:formatCrazytankData(data)

    local sd_w, sd_h = 600, 610

    self.bgLayer =  G_CreateCrazytank_SmallDialog2(CCSizeMake(sd_w, sd_h), handler(self, self.close), self.layerNum, {addBlackBg = true})


    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local detailClipperNode = CCClippingNode:create()

    local detailSize = CCSizeMake(sd_w - 12, sd_h - 20)
    local stencil = CCDrawNode:getAPolygon(detailSize, 1, 1)
    stencil:setPosition(0, 0)
    detailClipperNode:setStencil(stencil)
    detailClipperNode:setAnchorPoint(ccp(0.5, 0.5))
    detailClipperNode:setContentSize(detailSize)
    self.bgLayer:addChild(detailClipperNode, 2)
    detailClipperNode:setPosition(getCenterPoint(self.bgLayer))

    -- local panelBg = G_addSp_noPlist(detailClipperNode, "public/crazytank/crazytank_mainbg.jpg", ccp(detailSize.width * 0.5, detailSize.height * 0.5), {anchorCcp = ccp(0.5, 0.5)})
    G_ap("boatImage/newUI2/newUI_tankFactoryEff", 1, true)
    local effSp=G_addOneEff(detailClipperNode, ccp(detailSize.width * 0.5, detailSize.height * 0.5), 15, "newUI_boat_eff1_wave", {delay = 0.08, scale = 1.9, childNum=1})

     --坦克显示
     self.mainTankId = vo.view or 1

    --  G_ap(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.mainTankId)))
 
     -- local mainTankSp = crazytankVoApi:createTank(self.mainTankId, false)
     -- mainTankSp:setPosition(ccp(179.5, detailSize.height - 290))
     -- mainTankSp:setAnchorPoint(Anchor.MiddleCenter)
     -- mainTankSp:setScale(0.8)
     -- detailClipperNode:addChild(mainTankSp, 2)
 
     local mainTankSp = crazytankVoApi:createTank(self.mainTankId, false)
     local mW,mH= G_getW(mainTankSp,true), G_getH(mainTankSp,true)
     mainTankSp:setPosition(ccp(mW / 2, mH / 2))
 
     local shipNode=CCNode:create()
     shipNode:setContentSize(CCSizeMake(G_getW(mainTankSp), G_getH(mainTankSp)))
     
     shipNode:setPosition(ccp(179.5, detailSize.height - 290 - 20))
     shipNode:setAnchorPoint(ccp(0.5, 0.5))
     shipNode:setScale(0.7)
     detailClipperNode:addChild(shipNode, 2)
     
     local waveEff1=G_addOneEff(shipNode, ccp(104.315 + mW /2,-86.482 + mH / 2), 15, "newUI_boat_eff2_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.08, childNum=1})
     waveEff1:setFlipX(true)
     local waveEff2=G_addOneEff(shipNode, ccp(-274.43 + mW /2,133.463 + mH / 2), 15, "newUI_boat_eff3_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.08, childNum=1, rotation=27.6})
     waveEff2:setFlipX(true)
     shipNode:addChild(mainTankSp)


    local infoBg = G_addScale9Sp2(detailClipperNode, ccp(detailSize.width * 0.5, detailSize.height), "crazytank_playerinfobg.png", CCRect(10, 10, 2, 2), CCSizeMake(565, 90), {anchorCcp = Anchor.UpperCenter, opacity = 255 * 1, zorder = 3})

    --头像，头像框展示

    local headId, headFrameId = crazytank.player.pic or headCfg.default, crazytank.player.bpic or headFrameCfg.default
    if crazytank.pic then
        headId = crazytank.pic
    end
    if crazytank.bpic then
        headFrameId = crazytank.bpic
    end
    local militaryRank = 0
    if vo.title and type(vo.title) == "table" then
        militaryRank = vo.title[2] or 0
    end
    local uid = tostring(playerVoApi:getUid()) 
    if uid == tostring(crazytank.player.uid) then --自己 修正下军衔
        militaryRank = crazytankVoApi:getMilitaryRank()
    end   
             
    local size = 85


    --查看他人头像
    -- local photoSp = crazytankVoApi:createPlayerHead(headId, headFrameId, militaryRank)
    -- photoSp:setScale(size / G_getW(photoSp))
    -- photoSp:setAnchorPoint(ccp(0.5, 0.5))
    -- photoSp:setPosition(ccp(60, G_getH(infoBg) * 0.5))
    -- infoBg:addChild(photoSp)

      --头像
      local params = {}
      params.posX = 60
      params.posY = G_getH(infoBg) * 0.5
      params.headWidth = 65
      params.parent = infoBg
      params.pic = headId
      params.border = headFrameId
      params.add = ""
      local headBg ,head = G_addPhotoCommon(params,true)

    local playerNameStr = crazytank.player.name or ""
    local playerNameLb = G_addWrapLb2(infoBg, ccp(115, G_getH(infoBg) - 15), playerNameStr, G_getLS(20, 18), 200, {anchorCcp = Anchor.MiddleLeft, bold = true})

    local crazytankLevelLb = G_addLb(infoBg, ccp(G_getPx(playerNameLb), G_getH(infoBg) - 39), getlocal("fightLevel", {vo.level}), G_getLS(18, 18), {anchorCcp = Anchor.MiddleLeft})

    local scoreSp = G_addSp3(infoBg, ccp(G_getPx(crazytankLevelLb) + G_getW(crazytankLevelLb) + 30, G_getPy(crazytankLevelLb)), "crazytank_cup.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})

    local scoreLb = G_addLb(infoBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true), G_getPy(scoreSp)), crazytank.point, G_getLS(18, 18), {anchorCcp = Anchor.MiddleLeft, fColor = statusColor})

    local powerSp = G_addSp3(infoBg, ccp(G_getPx(crazytankLevelLb), 20), "crazytank_powerIcon.png", {anchorCcp = Anchor.MiddleLeft})
    local powerLb = G_addLb(infoBg, ccp(G_getPx(powerSp) + G_getW(powerSp), G_getPy(powerSp)), vo.power or 0, G_getLS(18, 18), {anchorCcp = Anchor.MiddleLeft})

    --基础属性
    local attributesBg = G_addScale9Sp2(detailClipperNode, ccp(10, detailSize.height - 438), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(315, 128), {anchorCcp = Anchor.UpperLeft, opacity = 255 * 0.19, zorder = 3})

    --属性详情
    local attributesDetailBg = G_addScale9Sp2(detailClipperNode, ccp(G_getPx(attributesBg), G_getPy(attributesBg)), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(315, 30), {anchorCcp = Anchor.LowerLeft, callFun = function (...)

        local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
        crazytankSmallDialog:showAttributesDetailDialog(vo, self.layerNum + 1)

    end, opacity = 255 * 0.46, priority = -(self.layerNum - 1) * 20 - 3, zorder = 3})
    local lineSp = G_addSp3(attributesDetailBg, ccp(9, G_getH(attributesDetailBg) * 0.5), "crazytank_vertical.png", {anchorCcp = Anchor.MiddleCenter})

    local attributeTitleLb = G_addLb(attributesDetailBg, ccp(28, G_getH(attributesDetailBg) * 0.5), getlocal("crazytank_attributes"), G_getLS(22, 22), {anchorCcp = Anchor.MiddleLeft})

    local propertyDetailLb = G_addLb(attributesDetailBg, ccp(0, 0), getlocal("crazytank_attributesdetail"), G_getLS(16, 16), {anchorCcp = Anchor.MiddleRight, fColor = ccc3(255, 211, 93)})
    G_setP(propertyDetailLb, ccp(G_getW(attributesDetailBg) - 20, G_getH(attributesDetailBg) * 0.5))

    local underline = G_addSp3(propertyDetailLb, ccp(G_getW(propertyDetailLb) * 0.5, 0), "croodsline.png", {anchorCcp = Anchor.MiddleCenter, color = ccc3(255, 211, 93)})
    underline:setScaleX(G_getW(propertyDetailLb) / G_getW(underline))

    local attributes = {}
    if vo.attributesDetail and type(vo.attributesDetail) == "table" then
        for k, v in pairs(vo.attributesDetail) do
            if v.role == 1 then
                attributes = v
                do break end
            end
        end
    else
        attributes = crazytankVoApi:getAttributes(vo)
    end
    
    local baseAttriTb = {"spd", "hp", "atk", "def"}

    local bg_h, space_h, font_size, fColor, opacity = 28, 2, 16, ccc3(201, 201, 201), 255 * 0.18
    local sy = G_getH(attributesBg) - 5 - bg_h * 0.5
    local py = 0
    local eakey
    for m = 1, 4 do
        py = sy - (m - 1) * (bg_h + space_h)
        eakey = baseAttriTb[m]
        local attributeNameBg = G_addScale9Sp2(attributesBg, ccp(2, py), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(94, bg_h), {anchorCcp = Anchor.MiddleLeft, opacity = opacity})

        local attributeNameLb = G_addLb(attributeNameBg, ccp(G_getW(attributeNameBg) * 0.5, G_getH(attributeNameBg) * 0.5), getlocal(string.format("crazytank_property_%s", eakey), {""}), font_size, {anchorCcp = Anchor.MiddleCenter, fColor = fColor})

        local attributeValueBg = G_addScale9Sp2(attributesBg, ccp(97, py), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(217, bg_h), {anchorCcp = Anchor.MiddleLeft, opacity = opacity})

        local attributeValueLb = G_addLb(attributeValueBg, ccp(G_getW(attributeValueBg) - 25, G_getH(attributeValueBg) * 0.5), crazytankVoApi:formatAttributeValue(eakey, attributes[eakey]), font_size, {anchorCcp = Anchor.MiddleRight, fColor = G_ColorWhite})
    end

   

    --飞艇显示
    local airshipBtn = G_addScale9Sp2(detailClipperNode, ccp(detailSize.width - 91.5 - 41.5, detailSize.height - 628 + 82), "crazytank_kuang7.png", CCRect(81, 35, 1, 1), CCSizeMake(250,77), {anchorCcp = Anchor.MiddleCenter,priority = priority, clickWait = true})


    if crazytankVoApi:isFuncOpen(4, vo) then
        local airshipId = 1
        if vo.wing and vo.wing[4] then
            airshipId = vo.wing[4] or 1
        end

        -- local airshipSp = G_showAirShip(airshipId)
        -- airshipSp:setVisible(false)
        -- airshipSp:setPosition(159, detailSize.height - 97)
        -- airshipSp:setScale(0.45)
        -- detailClipperNode:addChild(airshipSp)
        -- --飞艇做翻转操作
        -- G_setSpriteFlip(airshipSp, {x = true, y = false}, false)
        -- --飞艇做漂浮动作
        -- local movBy = CCMoveBy:create(1.5, ccp(0, 5))
        -- airshipSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(movBy, movBy:reverse())))

        -- if airshipId > 1 then
        --     airshipBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_kuang10.png"))
        -- end

        G_addSp3(airshipBtn, getCenterPoint(airshipBtn), string.format("ac_kxz_eff_%d.png", airshipId), {anchorCcp = Anchor.MiddleCenter, callFun = function ( ... )

            local crazytankAirshipSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankAirshipSmallDialog")
            crazytankAirshipSmallDialog:showAirshipAtrributesDialog(self.layerNum + 1, true, vo)

        end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})
    else
        local airshipnullSp = G_addSp3(airshipBtn, getCenterPoint(airshipBtn), "crazytank_airshipnull1.png", {anchorCcp = Anchor.MiddleCenter})
        G_addSp3(airshipnullSp, getCenterPoint(airshipnullSp), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.7})
    end

    --装备详情
    local icon_w, eq_num, space_w, space_h = 78, 3, 6, 5
    local total_w = icon_w * eq_num + (eq_num - 1) * space_w
    local sx = G_getCenterSx(total_w, icon_w, eq_num, space_w)
    local sy = detailSize.height - 300 + 82
    local px, py = 0, 0
    local ep, eindex = nil, nil
    for m = 1, 4 do
        for n = 1, 3 do
            eindex = (m - 1) * 3 + n
            ep = string.format("e%d", eindex)

            px, py = detailSize.width - total_w - 10 + sx + (n - 1) * (icon_w + space_w), sy - (m - 1) * (icon_w + space_h)

            local equip = vo.used[ep]

            if vo.used[ep] and next(vo.used[ep]) then --有装备
                equipIconSp = crazytankVoApi:getEquipIcon(equip[1], equip[2], equip[3], function ( ... )

                    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                    crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1, true, vo)

                end)
                equipIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                equipIconSp:setAnchorPoint(Anchor.MiddleCenter)
                equipIconSp:setPosition(ccp(px, py))
                detailClipperNode:addChild(equipIconSp)

                local fumodata = crazytankVoApi:getFumoData(eindex, vo)
                local fumoLv, fumoJd, fumoActivedEt = (fumodata[1] or 0), (fumodata[2] or 0), (fumodata[3] or 0)
                if fumoActivedEt > base.serverTime then
                    local fumoMark = G_addSp3(equipIconSp, ccp(0, 0), "crazytank_fumomark.png", {anchorCcp = Anchor.MiddleLeft})
                    if fumoLv > 0 then
                        local fumoLvLb = G_addLb(equipIconSp, ccp(0, 0), tostring(fumoLv), 20, {anchorCcp = Anchor.MiddleLeft, bold = true, fColor = G_ColorBlue3})
                        G_setP(fumoLvLb, ccp(G_getW(fumoLvLb) * 0.5 + 2, G_getH(equipIconSp) - 14))
                        G_setP(fumoMark, ccp(G_getPx(fumoLvLb) + G_getW(fumoLvLb) - 4, G_getPy(fumoLvLb)))
                    else
                        G_setP(fumoMark, ccp(0, G_getH(equipIconSp) - 14))
                    end
                end
            else
                equipIconSp = G_addSp3(detailClipperNode, ccp(px, py), "crazytank_eq1.png", {anchorCcp = Anchor.MiddleCenter})
            end
        end
    end

    -- local otherFuncTypeTb = {12, 19, 21, 34, 104}
    local otherFuncTypeTb = {}

    for k, v in pairs(otherFuncTypeTb) do
        local flag = crazytankVoApi:isFuncOpen(v, vo)
        local funcpic = "crazytank_eq1.png"
        if v == 12 then
            if flag then
                local mountId = crazytankVoApi:getCurrentMountId(vo)
                local ra = crazytankVoApi:getCfg().mountslist[mountId].ra
                funcpic = string.format("crazytank_eq%d.png", ra)
            end
        elseif v == 19 then
            if flag then
                local pet = crazytankVoApi:getCurrentPet(vo)
                if pet and pet[1] then
                    local petId = pet[1]
                    local ra = crazytankVoApi:getPetCfg().petlist[petId].ra
                    funcpic = string.format("crazytank_eq%d.png", ra)
                    if ra == 6 then
                        funcpic = "crazytank_eq7.png"
                    end
                end
            end
        elseif v == 21 then
            if flag then
                local quality = crazytankVoApi:getTowerProvideQuality(vo)
                funcpic = "crazytank_eq" .. quality .. ".png"    
            end
        elseif v == 34 then
            if flag then
                if crazywkVo then
                    local groupId, quality = crazytankMineVoApi:getCurUnlockGroupAndQuality(crazywkVo)
                    funcpic = "crazytank_eq" .. quality .. ".png"    
                end
            end
        end

        local funcBtn = G_addSp3(detailClipperNode, ccp(371.5 - (k - 1) * (78 + 3), detailSize.height - 628 + 82), funcpic, {anchorCcp = Anchor.MiddleCenter})

        if v == 12 then
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_heronull.png", {anchorCcp = Anchor.MiddleCenter})
            else
                local mountId = crazytankVoApi:getCurrentMountId(vo)
                local pic = "crazytank_mount_icon" .. mountId .. ".png"
                G_addSp3(funcBtn, getCenterPoint(funcBtn), pic, {anchorCcp = Anchor.MiddleCenter})
            end
        elseif v == 19 then --宠物
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_pet_null.png", {anchorCcp = Anchor.MiddleCenter})
            else
                local pet = crazytankVoApi:getCurrentPet(vo)
                if pet and pet[1] and pet[1] > 0 then
                    local petId = pet[1]
                    local tankId = self.petcfg.petlist[petId].id
                    local pic = string.format("cttank_icon_t%d.png", tankId)

                    local funcClipperNode = CCClippingNode:create()
    
                    local size = CCSizeMake(G_getW(funcBtn) - 8, G_getH(funcBtn) - 8)
                    local stencil = CCDrawNode:getAPolygon(size, 1, 1)
                    stencil:setPosition(0, 0)
                    funcClipperNode:setStencil(stencil)
                    
                    funcClipperNode:setAnchorPoint(ccp(0.5, 0.5))
                    funcClipperNode:setContentSize(size)
                    funcClipperNode:setPosition(getCenterPoint(funcBtn))
                    funcBtn:addChild(funcClipperNode)
                    
                    G_addSp3(funcClipperNode, getCenterPoint(funcClipperNode), pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.55, callFun = function ( ... )

                        crazytankVoApi:showPetGrowupDialog(pet, 0, true, true, self.layerNum + 1)

                    end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})
                else
                    G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_pet_null.png", {anchorCcp = Anchor.MiddleCenter})
                end
            end
        elseif v == 21 then --改装入口
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_tower_null.png", {anchorCcp = Anchor.MiddleCenter})
            else
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_tower_provide.png", {anchorCcp = Anchor.MiddleCenter, callFun = function ( ... )
                    crazytankVoApi:openTowerProvideOverviewDialog(self.layerNum + 1, true, vo)
                end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})
            end
        elseif v == 34 then --深度挖掘活动
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_wajue_null.png", {anchorCcp = Anchor.MiddleCenter})
            else
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_wajue_provide.png", {anchorCcp = Anchor.MiddleCenter, callFun = function ( ... )
                    if crazywkVo then
                        crazytankMineVoApi:showMineAttrsDialog(self.layerNum + 1, crazywkVo)    
                    end
                end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})
            end
        end

        if not flag then
            G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, callFun = function ( ... )
                
            end, scale = 0.7})
        end
    end

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

return crazytankPlayerDetailSmallDialog

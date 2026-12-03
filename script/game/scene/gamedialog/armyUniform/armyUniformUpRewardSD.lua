
-- 军装扩展 仿生聚能领取围墙奖励小界面
armyUniformUpRewardSD=newSmallDialog:new()

function armyUniformUpRewardSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function armyUniformUpRewardSD:disposeOther()
    G_rj("public/armyUniform/aum_info_baseWallBg.png")
end

function armyUniformUpRewardSD:initOtherParams(params)
    if params and params.wallId then
        self.wallId = params.wallId
    end
end

function armyUniformUpRewardSD:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.bgLayer:setOpacity(0)

    self.closeBtnItem:setAnchorPoint(ccp(1,1))
    self.closeBtnItem:setPosition(self.dialogWidth-60, self.dialogHeight+10)

    if G_isNull(self.titleLb) == false then
        self.titleLb:removeFromParentAndCleanup(true)
        self.titleLb = nil
    end

    self.blackTouchCloseBg:setOpacity(255)

    G_addSp_noPlist(self.bgLayer, "public/armyUniform/aum_info_baseWallBg.png", ccp(0,120), {anchorCcp=ccp(0,0), childNum=0})
    
    local picName,skinCfgId
    local useSkinId = baseSkinVoApi:getUseSkinId()
    if useSkinId == 0 then
        picName = baseSkinVoApi:getDefaultSkinPic()
    else
        picName,skinCfgId = baseSkinVoApi:getSkinPicByCfgId(useSkinId)
    end
    if picName then
        local showSkinImage = G_addSp(self.bgLayer, ccp(self.dialogWidth/2,self.dialogHeight-135), picName, {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=0, scale=1})
        if skinCfgId then
            if skinCfgId == 24 or skinCfgId == 50 then
                showSkinImage:setScale(1.1)
            else
                showSkinImage:setScale(1.2)
            end
            G_getMainBuildAddSkin(skinCfgId,showSkinImage,1)
            if skinCfgId == 56 or skinCfgId == 35 or skinCfgId == 36 or skinCfgId == 37 or skinCfgId == 39 or skinCfgId == 40 or skinCfgId == 42 or skinCfgId == 45 or skinCfgId == 46 or skinCfgId == 47 or skinCfgId == 48 or skinCfgId == 50 or skinCfgId == 51 or skinCfgId == 52 or skinCfgId == 53 or skinCfgId == 54 or skinCfgId == 56 then
                showSkinImage:setOpacity(0)
            end
        end
        G_getMainBuildAddWall(armyUniformVoApi:getUpRewardWallId(),showSkinImage,{scale1=0.75})
    end
    

    local useAtt,useShipType,useAtt2
    local ownAtt,ownShipType,ownAtt2
    local cfgDay = baseWallVoApi:getWallDayCfg(self.wallId, 1)
    if cfgDay then
        useAtt,useShipType,useAtt2 =  baseWallVoApi:getUseAtt(self.wallId,cfgDay)
        ownAtt,ownShipType,ownAtt2 = baseWallVoApi:getOwnAtt(self.wallId,cfgDay)
    end

    local bgW = 450
    local yDiff = 10
    local posX = 120
    local attLbWidth = 130
    local posY = self.dialogHeight-420+120

    local useAttFontLb = G_addWrapLb(self.bgLayer, ccp(posX, posY), getlocal("baseSkin_att_use")..getlocal("armyUniform_maohao"), G_getLS(22, 18), 350, {anchorCcp=ccp(0,1),lbType="left",lbTypeV="center", childNum=1, fColor=ccc3(183,241,255)}) 

    posY = posY - G_getH(useAttFontLb) - yDiff

    --使用属性
    if useAtt or useAtt2 then
        local showUseAtt = {}
        if useAtt then
            for k,v in pairs(useAtt) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
        end
        if useAtt2 then
            for k,v in pairs(useAtt2) do
                table.insert(showUseAtt,{k,v,1})--1标识受shipType影响
            end
        end

        for k, v in pairs(showUseAtt) do
            local buffStrTb = G_getBuffDesc(v[1],v[2])
            if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                local nameLb = G_addWrapLb(self.bgLayer, ccp(posX+(k-1)%2*bgW/2, posY), buffStrTb[1], G_getLS(20, 16), attLbWidth, {anchorCcp=ccp(0,1),lbType="left",lbTypeV="top", childNum=1, })
                local valueLb = G_addWrapLb(self.bgLayer, ccp(G_getPx(nameLb)+G_getW(nameLb), G_getPy(nameLb)-G_getH(nameLb)/2), "+"..buffStrTb[2], G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1, fColor=G_ColorEquipGreen})

                if k%2 == 0 or k == #showUseAtt then
                    posY = posY - 25 - yDiff
                end
            end
        end

        if useShipType then
            local shipStr = ""
            for i=1,SizeOfTable(useShipType) do
                local nameStr
                if(useShipType[i]==1)then
                    nameStr=getlocal("tanke")
                elseif(useShipType[i]==2)then
                    nameStr=getlocal("jianjiche")
                elseif(useShipType[i]==3)then
                    nameStr=getlocal("zixinghuopao")
                else
                    nameStr=getlocal("huojianche")
                end
                if shipStr == "" then
                    shipStr = nameStr
                else
                    shipStr = shipStr..","..nameStr
                end
            end
            local shipTypeLb = G_addWrapLb(self.bgLayer, ccp(posX, posY), getlocal("baseSkin_effectForShipType",{shipStr}), G_getLS(20, 16), 300, {anchorCcp=ccp(0,1),lbType="left",lbTypeV="top", childNum=1, fColor=G_weakWarningColor})

            posY = posY - G_getH(shipTypeLb) - yDiff
        end
    else
        local noUseAttLb = G_addWrapLb(self.bgLayer, ccp(posX, posY), getlocal("baseSkin_noAtt"), G_getLS(20, 16), 350, {anchorCcp=ccp(0,1), lbType="left",lbTypeV="top", childNum=1, fColor=G_textColor2})

        posY = posY - G_getH(noUseAttLb) - yDiff
    end

    posY = self.dialogHeight - 505 + 120

    local ownAttFontLb = G_addWrapLb(self.bgLayer, ccp(posX, posY), getlocal("baseSkin_att_own")..getlocal("armyUniform_maohao"), G_getLS(22, 18), 350, {anchorCcp=ccp(0,1),lbType="left",lbTypeV="center", childNum=1, fColor=ccc3(183,241,255)}) 

    posY = posY - G_getH(ownAttFontLb) - yDiff

    --拥有属性
    if ownAtt or ownAtt2 then
        local showOwnAtt = {}
        if ownAtt then
            for k,v in pairs(ownAtt) do
                table.insert(showOwnAtt,{k,v,1})--1标识受shipType影响
            end
        end
        if ownAtt2 then
            for k,v in pairs(ownAtt2) do
                table.insert(showOwnAtt,{k,v,0})
            end
        end

        for k, v in pairs(showOwnAtt) do
            local buffStrTb = G_getBuffDesc(v[1],v[2])
            if buffStrTb and SizeOfTable(buffStrTb) > 0 then
                local nameLb = G_addWrapLb(self.bgLayer, ccp(posX+(k-1)%2*bgW/2, posY), buffStrTb[1], G_getLS(20, 16), attLbWidth, {anchorCcp=ccp(0,1),lbType="left",lbTypeV="top", childNum=1, })
                local valueLb = G_addWrapLb(self.bgLayer, ccp(G_getPx(nameLb)+G_getW(nameLb), G_getPy(nameLb)-G_getH(nameLb)/2), "+"..buffStrTb[2], G_getLS(20, 16), 80, {anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1, fColor=G_ColorEquipGreen})

                if k%2 == 0 or k == #showOwnAtt then
                    posY = posY - 25 - yDiff
                end
            end
        end
    else
        local noUseAttLb = G_addWrapLb(self.bgLayer, ccp(posX, posY), getlocal("baseSkin_noAtt"), G_getLS(20, 16), 350, {anchorCcp=ccp(0,1), lbType="left",lbTypeV="top", childNum=1, fColor=G_textColor2})

        posY = posY - G_getH(noUseAttLb) - yDiff
    end
    
    local rwdIdx = 1
    local cfg = armyUniformVoApi:getUpCfg("show")[rwdIdx]
    local tipsLb = G_addWrapLb(self.bgLayer, ccp(self.dialogWidth/2, 100), getlocal("armyUniformUp_unlockWallReward"..cfg.type,{cfg.lvopen, cfg.armylv}), G_getLS(20, 16), 450, {anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1, fColor=ccc3(249,169,98)})

    local confirmItem
    local function clickHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if armyUniformVoApi:checkUpCanRewardWall(rwdIdx) ~= 1 then
            do return end
        end
        local function rwdCallBack(reward)
            if reward then
                FormatItem2(reward,true,true)
                if G_isNull(confirmItem) == false then
                    confirmItem:setEnabled(false)
                end
            end
        end
        armyUniformVoApi:requestUniformUp(rwdCallBack, 1, 3)
    end
    local flag = armyUniformVoApi:checkUpCanRewardWall(rwdIdx)
    local btnStr = getlocal("local_war_incomplete")
    if flag == 1 then
        btnStr = getlocal("daily_scene_get")
    elseif flag == 2 then
        btnStr = getlocal("activity_hadReward")
    end
    confirmItem = G_addBtn(self.bgLayer, self.layerNum, ccp(0,0), btnStr, "newUI_btn5.png","newUI_btn5.png", clickHandler, {fsize=G_getLS(20,16),textWidth=140, textPosType=2, useBtn6=true, anchorCcp=ccp(0.5,1), touchNum=6, childNum=3})
    confirmItem:setPosition(self.dialogWidth/2,63)
    confirmItem:setEnabled(flag == 1)
end



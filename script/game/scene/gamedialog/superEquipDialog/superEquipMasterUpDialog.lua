
-- 装备大师 进化界面
superEquipMasterUpDialog=commonDialog:new()

function superEquipMasterUpDialog:new(parent,masterId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.parentDialog = parent -- 装备大师详情界面的对象
    nc.masterId = masterId -- 装备大师的唯一id
    nc.selectIdx = 1 -- 默认选择的进化方向
    nc.oldSelectIdx = 1 -- 旧的选择
    nc.oldTechMaxNum = nil -- 旧的可学习最大科技数
    nc.operateFlag = nil

    G_ap("public/superEquip/seMasterUpImage")
    G_ap("public/superEquip/seMasterUpEffImage")
    return nc
end

function superEquipMasterUpDialog:dispose()
    -- eventDispatcher:removeEventListener("blueCave.main.refresh",self.refreshListener)
    -- base:removeFromNeedRefresh(self)

    if self and self.operateFlag == true then
        eventDispatcher:dispatchEvent("seMaster.main.refresh")
    end

    G_displayAllCommonDialog()

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
    self = nil

    -- base.pauseSync = false

    G_rp("public/superEquip/seMasterUpImage")
    G_rp("public/superEquip/seMasterUpEffImage")
    G_rj("public/superEquip/seMaster_bg"..G_is5x(2,3)..".jpg")
end

function superEquipMasterUpDialog:resetTab()

    self.panelLineBg:setVisible(false)
    self.closeBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    self:initContent()

    -- base.pauseSync = true
end

function superEquipMasterUpDialog:initContent()

    if self.contentBg then
        self.contentBg:removeFromParentAndCleanup(true)
        self.contentBg = nil
    end

    self.contentBg=CCLayer:create()
    self.contentBg:setContentSize(CCSizeMake(G_SW,G_SH))
    self.contentBg:setAnchorPoint(ccp(0,0))
    self.contentBg:setPosition(0,0)
    self.bgLayer:addChild(self.contentBg, 1)

    G_addSp_noPlist(self.contentBg, "public/superEquip/seMaster_bg"..G_is5x(2,3)..".jpg", ccp(0,G_SH-80), {anchorCcp=ccp(0,1), childNum=0})

    local propBg = G_addScale9Sp(self.contentBg, ccp(G_SW/2,G_SH-80), "BlackBg.png", CCRect(2, 2, 1, 1), CCSizeMake(G_SW,80), {anchorCcp=ccp(0.5,1), childNum=1, opacity=120, tag=300})

    local needPropCfg = superEquipVoApi:getMasterUpCfg("needprop")
    local needPropTb = FormatItem(needPropCfg, nil, true)
    local rowNum = 3
    local posXTb = G_getIconSequencePosx(1, 180, 25, rowNum)
    for k, v in pairs(needPropTb) do
        local bg = G_addSp(propBg, ccp(posXTb[(k-1)%rowNum+1], G_getH(propBg) - 5 - math.floor((k-1)/3) * 42), "seMasterUp_itemBg.png", {noTouch=true,anchorCcp=ccp(0,1),childNum=1, tag=10+k})
        G_addItem(bg, self.layerNum, ccp(15,G_getH(bg)/2), 35, v, {anchorCcp=ccp(0.5,0.5), touchNum=7, isShowNum=false, isNoBg=true,childNum=1})
        G_addWrapLb(bg, ccp(G_getW(bg)-5, G_getH(bg)/2), FormatNumber(bagVoApi:getItemNumId(v.id)), 20, 90,{anchorCcp=ccp(1,0.5),lbType="center",lbTypeV="center", childNum=1, tag=20+k})
    end

    local paramTb = {}
    G_addInfoBtn(propBg, self.layerNum, ccp(G_getW(propBg)-55, G_getH(propBg)/2), 4, "seMasterUp_info",{touchNum=7,anchorCcp=ccp(0.5,0.5), paramTb=paramTb, childNum=3})
    
    self:initUpDirect()

    self:initBottomContent()
end

function superEquipMasterUpDialog:initUpDirect()
    
    if G_isNull(self.upLayer) == false then
        self.upLayer:removeFromParentAndCleanup(true)
        self.upLayer = nil
    end

    self.upLayer = CCLayer:create()
    self.upLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    self.upLayer:setPosition(0, 0)
    self.contentBg:addChild(self.upLayer, 2)

    if G_is5x(1,2) == 2 then
        local layerScale = 0.85
        self.upLayer:setScale(layerScale)
        self.upLayer:setPosition(0,50)
    end


    local cx, cy = 318, G_SH - 492
    local anchorPosTb = {ccp(1,0.5), ccp(0,0.5), ccp(1,0), ccp(0,1), ccp(1,1), ccp(0,0)}
    local directPosTb = {ccp(161,G_SH-487),ccp(479,G_SH-497),ccp(160,G_SH-303),ccp(477,G_SH-686),ccp(160,G_SH-686),ccp(478,G_SH-306),}
    local pointPosTb = {
        {ccp(238,G_SH-490),ccp(208,G_SH-490),ccp(175,G_SH-490),ccp(144,G_SH-490),ccp(111,G_SH-490),},
        {ccp(392,G_SH-490),ccp(421,G_SH-490),ccp(454,G_SH-490),ccp(486,G_SH-490),ccp(519,G_SH-490),},
        {ccp(281,G_SH-429),ccp(267,G_SH-404),ccp(251,G_SH-375),ccp(235,G_SH-347),ccp(219,G_SH-319),},
        {ccp(353,G_SH-555),ccp(367,G_SH-580),ccp(384,G_SH-609),ccp(400,G_SH-636),ccp(416,G_SH-664),},
        {ccp(279,G_SH-555),ccp(265,G_SH-580),ccp(249,G_SH-609),ccp(232,G_SH-636),ccp(216,G_SH-664),},
        {ccp(356,G_SH-429),ccp(371,G_SH-404),ccp(387,G_SH-375),ccp(403,G_SH-347),ccp(419,G_SH-319),},
    }
    local iconPosTb = {ccp(49,G_SH-491),ccp(589,G_SH-492),ccp(183,G_SH-260),ccp(455,G_SH-723),ccp(183,G_SH-725),ccp(456,G_SH-260),}
    self.lineRotateTb = {180, 0, 240, 60, 120, 300}
    self.directEffPos = {ccp(-5,-3),ccp(5,3),ccp(80,-55),ccp(-80,55),ccp(80,55),ccp(-80,-55)}
    local bg = G_addSp(self.upLayer, ccp(cx, cy), "seMasterUp_directBg.png", {noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=10})
    local upList = superEquipVoApi:getMasterUpCfg("lvup")

    local function clickIconHandler(p1,p2,tag)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        print(tag)
        local upIdx = tag - 50
        if upIdx ~= self.selectIdx then
            self.oldSelectIdx = self.selectIdx
            self.selectIdx = upIdx
            self:clickDirectHandler()
        end
    end

    for k, v in pairs(upList) do

        local pic = self.selectIdx == k and 1 or 0
        local sp = G_addSp(self.upLayer, directPosTb[k], "seMasterUp_direct"..pic.."_"..k..".png", {noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=1, tag=10+k})
        local directEffSp = G_addOneEff(sp, ccp(G_getW(sp)/2+self.directEffPos[k].x,G_getH(sp)/2+self.directEffPos[k].y), 10, "seMasterUp_directEff_1_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=2, tag=99})
        directEffSp:setVisible(self.selectIdx == k)
        directEffSp:setRotation(self.lineRotateTb[k])

        local lvMaxNum = #v
        local pointNum = math.floor(lvMaxNum / superEquipVoApi:getMasterUpCfg("light"))
        for i = 1, pointNum, 1 do
            local pointSp = G_addSp(self.upLayer, pointPosTb[k][i], "seMasterUp_point_"..k..".png", {noTouch=true,anchorCcp=ccp(0.5,0.5),childNum=15, tag=100+k*10+i})
            pointSp:setVisible(false)
        end

        local lineSp = G_addSp(self.upLayer, ccp(cx,cy), "seMasterUp_line_"..k..".png", {noTouch=true,anchorCcp=ccp(0,0.5),childNum=14, tag=20+k})
        lineSp:setRotation(self.lineRotateTb[k])
        lineSp:setScaleX(0.1)

        local iconSp = G_addSp(self.upLayer, iconPosTb[k], "seMasterUp_techIcon"..pic.."_"..k..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5),childNum=20, tag=30+k})
        local touchSp = G_addSp(self.upLayer, iconPosTb[k], "seMasterUp_techIcon0_"..k..".png", {layerNum=self.layerNum, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=20, tag=50+k, callFun=clickIconHandler})
        touchSp:setVisible(false)
        local iconEffSp = G_addOneEff(iconSp, getCenterPoint(iconSp), 10, "seMasterUp_iconEff_1_"..k.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, tag=502})
        iconEffSp:setVisible(self.selectIdx == k)

        local fontSize, fontWidth, yDiff = G_getLS(20,16), G_is5x(100,125), G_is5x(35, 45)
        if k == 3 or k == 6 then
            local nameLb = G_addWrapLb(self.upLayer, ccp(G_getPx(iconSp), G_getPy(iconSp)+G_getH(iconSp)/2-yDiff), getlocal("seMasterUp_direct"..k), fontSize, fontWidth,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom", childNum=51})
            local schduleLb = G_addWrapLb(self.upLayer, ccp(G_getPx(nameLb), G_getPy(nameLb)+G_getH(nameLb)+G_is5x(3,0)), "", fontSize, fontWidth,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom", childNum=51, tag=40+k})
        else
            local schduleLb = G_addWrapLb(self.upLayer, ccp(G_getPx(iconSp), G_getPy(iconSp)-G_getH(iconSp)/2+yDiff), " ", fontSize, fontWidth,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=51, tag=40+k})
            local nameLb = G_addWrapLb(self.upLayer, ccp(G_getPx(schduleLb), G_getPy(schduleLb)-G_getH(schduleLb)-
            G_is5x(3,0)), getlocal("seMasterUp_direct"..k), fontSize, fontWidth,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=51})
        end
    end
    
    local function clickTechHandler()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        superEquipVoApi:showMasterUpTechSD(self.layerNum+1,self,self.masterId)
    end
    local centerIconSp = G_addSp(self.upLayer, ccp(cx,cy), "seMasterUp_centerIcon.png", {layerNum=self.layerNum, callFun=clickTechHandler, touchNum=6, anchorCcp=ccp(0.5,0.5), childNum=30, tag=5})
    G_addOneEff(centerIconSp, getCenterPoint(centerIconSp), 10, "seMasterUp_centerEff_2_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=2, tag=6})

    local nameLb = G_addWrapLb(self.upLayer, ccp(G_getPx(centerIconSp), G_getPy(centerIconSp)+5), getlocal("seMasterUp_tech"), G_getLS(24,20), 110,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom", childNum=30})
    local percentLb = GetBMLabel("0pz0","public/superEquip/fnt/seMasterUp_percent.fnt",20)
    percentLb:setAnchorPoint(ccp(0.5,1))
    percentLb:setPosition(G_getPx(centerIconSp),G_getPy(centerIconSp)-5)
    percentLb:setTag(7)
    self.upLayer:addChild(percentLb, 30)

    self:refreshDirect()
end

function superEquipMasterUpDialog:refreshTechPercent()

    if G_isNull(self.upLayer) == true then
        do return end
    end
    
    local percentLb = tolua.cast(self.upLayer:getChildByTag(7), "CCLabelBMFont")
    if percentLb then
        local cur, max = superEquipVoApi:getMasterUpTechSchedule(self.masterId)
        if self.oldTechMaxNum == nil then
            self.oldTechMaxNum = max
        elseif self.oldTechMaxNum ~= max then -- 变化了，播放特效
            self:showTechAction()
            self.oldTechMaxNum = max
        end
        percentLb:setString(cur.."pz"..max)
    end
end

function superEquipMasterUpDialog:refreshDirect()
    
    if G_isNull(self.upLayer) == true then
        do return end
    end

    local lineScaleTb = {0.3, 0.4, 0.53, 0.65, 1}
    local upList = superEquipVoApi:getMasterUpCfg("lvup")
    for upIdx, v in pairs(upList) do

        -- 刷新光点数量
        local pointNum = superEquipVoApi:getMasterUpPointNum(upIdx, self.masterId)
        for i = 1, pointNum, 1 do
            local tag = 100 + upIdx * 10 + i
            local pointSp = tolua.cast(self.upLayer:getChildByTag(tag), "CCSprite")
            if pointSp then
                pointSp:setVisible(true)
            end
        end

        local lineSp = tolua.cast(self.upLayer:getChildByTag(20 + upIdx), "CCSprite")
        if lineSp then
            lineSp:setScaleX(lineScaleTb[pointNum] or 0.1)
        end

        local schduleLb = tolua.cast(self.upLayer:getChildByTag(40 + upIdx), "CCLabelTTF")
        if schduleLb then
            schduleLb:setString(getlocal("ac_redbagback_lb3",{superEquipVoApi:getMasterUpLv(upIdx, self.masterId),superEquipVoApi:getMasterUpMaxLv(upIdx)}))
        end
    end

    self:refreshTechPercent()
end

function superEquipMasterUpDialog:clickDirectHandler()

    local oldSp = tolua.cast(self.upLayer:getChildByTag(10 + self.oldSelectIdx), "CCSprite")
    if oldSp then
        G_changeSprite(oldSp, "seMasterUp_direct0_"..self.oldSelectIdx..".png")

        local effSp = tolua.cast(oldSp:getChildByTag(99), "CCSprite")
        if effSp then
            effSp:setVisible(false)
        end
    end

    local oldIconSp = tolua.cast(self.upLayer:getChildByTag(30 + self.oldSelectIdx), "CCSprite")
    if oldIconSp then
        G_changeSprite(oldIconSp, "seMasterUp_techIcon0_"..self.oldSelectIdx..".png")

        local effSp = tolua.cast(oldIconSp:getChildByTag(502), "CCSprite")
        if effSp then
            effSp:setVisible(false)
        end
    end

    local newSp = tolua.cast(self.upLayer:getChildByTag(10 + self.selectIdx), "CCSprite")
    if newSp then
        G_changeSprite(newSp, "seMasterUp_direct1_"..self.selectIdx..".png")

        local effSp = tolua.cast(newSp:getChildByTag(99), "CCSprite")
        if effSp then
            effSp:setVisible(true)
        end
    end

    local newIconSp = tolua.cast(self.upLayer:getChildByTag(30 + self.selectIdx), "CCSprite")
    if newIconSp then
        G_changeSprite(newIconSp, "seMasterUp_techIcon1_"..self.selectIdx..".png")

        local effSp = tolua.cast(newIconSp:getChildByTag(502), "CCSprite")
        if effSp then
            effSp:setVisible(true)
        end
    end

    self:initBottomContent()
end

function superEquipMasterUpDialog:initBottomContent()

    if G_isNull(self.bottomLayer) == true then

        self.bottomLayer = CCLayer:create()
        self.bottomLayer:setContentSize(CCSizeMake(G_SW, G_SH))
        self.bottomLayer:setPosition(0, 0)
        self.contentBg:addChild(self.bottomLayer, 1)

        local bottomBg = G_addSp(self.bottomLayer, ccp(G_SW/2, 0), "seMasterUp_bottomBg.png", {noTouch=true,anchorCcp=ccp(0.5,0),childNum=1})

        local iconSp = G_addSp(self.bottomLayer, ccp(100,185), "seMasterUp_techIcon1_"..self.selectIdx..".png", {noTouch=true, anchorCcp=ccp(0.5,0.5),childNum=10, tag=11})

        local fontSize, fontWidth, yDiff = G_getLS(20, 16), 130, 42
        local scheduleStr = getlocal("ac_redbagback_lb3",{superEquipVoApi:getMasterUpLv(self.selectIdx, self.masterId),superEquipVoApi:getMasterUpMaxLv(self.selectIdx)})
        local schduleLb = G_addWrapLb(self.bottomLayer, ccp(G_getPx(iconSp), G_getPy(iconSp)-G_getH(iconSp)/2+yDiff), scheduleStr, fontSize, fontWidth,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=10, tag=12})

        local nameLb = G_addWrapLb(self.bottomLayer, ccp(G_getPx(schduleLb), G_getPy(schduleLb)-G_getH(schduleLb)-
        1), getlocal("seMasterUp_direct"..self.selectIdx), fontSize, fontWidth,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=10, tag=13})

        local attBgSp = G_addSp(self.bottomLayer, ccp(G_getW(bottomBg)-215,185), "seMasterUp_attBg1.png", {noTouch=true, anchorCcp=ccp(0.5,0.5), childNum=10, tag=14})
    else
       
        local iconSp = tolua.cast(self.bottomLayer:getChildByTag(11), "CCSprite")
        if iconSp then
            G_changeSprite(iconSp, "seMasterUp_techIcon1_"..self.selectIdx..".png")
        end

        local schduleLb = tolua.cast(self.bottomLayer:getChildByTag(12), "CCLabelTTF")
        if schduleLb then
            schduleLb:setString(getlocal("ac_redbagback_lb3",{superEquipVoApi:getMasterUpLv(self.selectIdx, self.masterId),superEquipVoApi:getMasterUpMaxLv(self.selectIdx)}))
        end
        
        local nameLb = tolua.cast(self.bottomLayer:getChildByTag(13), "CCLabelTTF")
        if nameLb then
            nameLb:setString(getlocal("seMasterUp_direct"..self.selectIdx))
        end
    end

    local status = superEquipVoApi:getMasterUpStatus(self.selectIdx, self.masterId)
    local attBgSp = tolua.cast(self.bottomLayer:getChildByTag(14), "CCSprite")
    if attBgSp then
        
        G_changeSprite(attBgSp, "seMasterUp_attBg"..status..".png")
        attBgSp:removeAllChildrenWithCleanup(true)

        local function addAttLb(posX, key, value)
            G_addWrapLb(attBgSp, ccp(posX, G_getH(attBgSp)/2+3), getlocal("property_"..key), G_getLS(20,16), 100,{anchorCcp=ccp(0.5,0),lbType="center",lbTypeV="bottom", childNum=1})

            local valueStr = value > 0 and (value*100).."%" or 0
            G_addWrapLb(attBgSp, ccp(posX, G_getH(attBgSp)/2-3), "+"..valueStr, G_getLS(20,16), 100,{anchorCcp=ccp(0.5,1),lbType="center",lbTypeV="top", childNum=1, fColor=G_ColorEquipGreen})
        end

        local curLv = superEquipVoApi:getMasterUpLv(self.selectIdx, self.masterId)
        if status == 1 then -- 未满级
            local nextCfg = superEquipVoApi:getMasterUpCfg("lvup")[self.selectIdx][curLv + 1]
            addAttLb(339, nextCfg.type, nextCfg.num)

            if curLv < 1 then
                addAttLb(117, nextCfg.type, 0)
            else
                local curCfg = superEquipVoApi:getMasterUpCfg("lvup")[self.selectIdx][curLv]
                addAttLb(117, curCfg.type, curCfg.num)
            end
        elseif status == 2 then -- 满级
            local curCfg = superEquipVoApi:getMasterUpCfg("lvup")[self.selectIdx][curLv]
            addAttLb(196, curCfg.type, curCfg.num)
        end
    end

    local btnLayer = tolua.cast(self.bottomLayer:getChildByTag(15), "CCLayer")
    if btnLayer ~= nil then
        btnLayer:removeFromParentAndCleanup(true)
        btnLayer = nil
    end

    btnLayer = CCLayer:create()
    btnLayer:setContentSize(CCSizeMake(G_SW, 100))
    btnLayer:setPosition(0, 0)
    btnLayer:setTag(15)
    self.bottomLayer:addChild(btnLayer, 1)

    if status == 1 then
        
        local function clickHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local function rCallBack()
                self.operateFlag = true
                self:refreshDirect()
                self:showUpAction()
                self:initBottomContent()
                self:refreshPropNumLb()
            end
            superEquipVoApi:requestMasterUp(rCallBack,self.masterId,self.selectIdx)
        end
        local btnItem, btnMenu = G_addBtn(btnLayer, self.layerNum, ccp(0,0), getlocal("seMasterUp_btn"), "newUI_btn6.png","newUI_btn6.png", clickHandler, {anchorCcp=ccp(0.5,0.5), touchNum=6, useBtn6=true})
        btnItem:setPosition(G_getW(btnLayer)/2, 35)

        local nextLv = superEquipVoApi:getMasterUpLv(self.selectIdx, self.masterId) + 1
        local nextCfg = superEquipVoApi:getMasterUpCfg("lvup")[self.selectIdx][nextLv]
        local costPropTb = FormatItem(nextCfg.r, nil, true)
        local posXTb = G_getIconSequencePosx(2,125,G_getW(btnLayer)/2-17.5,#costPropTb)
        local iconWidth = 35
        for k, v in pairs(costPropTb) do
            local costIconSp = G_addItem(btnLayer, self.layerNum, ccp(posXTb[k],G_getH(btnLayer)-20), iconWidth, v, {anchorCcp=ccp(0.5,0.5), touchNum=7, isShowNum=false, isNoBg=true,childNum=1})
            local costNumLb = G_addWrapLb(btnLayer, ccp(G_getPx(costIconSp)+iconWidth/2+5, G_getPy(costIconSp)), v.num, 20, 80,{anchorCcp=ccp(0,0.5),lbType="left",lbTypeV="center", childNum=1})
            
            if bagVoApi:getItemNumId(v.id) < v.num then
                costNumLb:setColor(G_ColorRedFlower)
                btnItem:setEnabled(false)
            end
        end
    else
        G_addWrapLb(btnLayer, ccp(G_getW(btnLayer)/2, G_getH(btnLayer)/2), getlocal("seMasterUp_directLvMax"), G_t15, 500,{anchorCcp=ccp(0.5,0.5),lbType="center",lbTypeV="center", childNum=1})
    end
end

-- 进化方向升级特效
function superEquipMasterUpDialog:showUpAction()
    if G_isNull(self.upLayer) == true then
        do return end
    end

    local sp = tolua.cast(self.upLayer:getChildByTag(10 + self.selectIdx), "CCSprite")
    if sp then
        local directEffSp = G_addOneEff(sp, ccp(G_getW(sp)/2+self.directEffPos[self.selectIdx].x,G_getH(sp)/2+self.directEffPos[self.selectIdx].y), 10, "seMasterUp_directEff_2_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=2, isOne=true})
        directEffSp:setRotation(self.lineRotateTb[self.selectIdx])
    end

    local iconSp = tolua.cast(self.upLayer:getChildByTag(30 + self.selectIdx), "CCSprite")
    if iconSp then
        G_addOneEff(iconSp, ccp(G_getW(iconSp)/2,G_getH(iconSp)/2), 10, "seMasterUp_iconEff_2_"..self.selectIdx.."_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=1, isOne=true})
    end
end

-- 进化科技解锁新科技特效
function superEquipMasterUpDialog:showTechAction()
    if G_isNull(self.upLayer) == true then
        do return end
    end

    local centerIconSp = tolua.cast(self.upLayer:getChildByTag(5), "CCSprite")
    if centerIconSp then
        G_addOneEff(self.upLayer, ccp(G_getPx(centerIconSp),G_getPy(centerIconSp)), 8, "seMasterUp_centerEff_3_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=50, scale=2, isOne=true})
        G_addOneEff(self.upLayer, ccp(G_getPx(centerIconSp),G_getPy(centerIconSp)), 10, "seMasterUp_centerEff_1_", {blendInfo={GL_SRC_ALPHA,GL_ONE}, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=50, scale=2, isOne=true})
    end
end

-- 刷新剩余道具数量
function superEquipMasterUpDialog:refreshPropNumLb()
    if G_isNull(self.contentBg) == true then
        do return end
    end

    local propBg = tolua.cast(self.contentBg:getChildByTag(300), "CCSprite")
    if propBg then
        local needPropCfg = superEquipVoApi:getMasterUpCfg("needprop")
        local needPropTb = FormatItem(needPropCfg, nil, true)
        for k, v in pairs(needPropTb) do
            local bg = tolua.cast(propBg:getChildByTag(10 + k), "CCSprite")
            if bg then
                local numLb = tolua.cast(bg:getChildByTag(20 + k), "CCLabelTTF")
                if numLb then
                    numLb:setString(FormatNumber(bagVoApi:getItemNumId(v.id)))
                end
            end
        end
    end
end

function superEquipMasterUpDialog:initTableView()
end

function superEquipMasterUpDialog:tick()
    if self:checkCanRefresh() == false then
        do return end
    end
end

function superEquipMasterUpDialog:showCompleted()
    G_hideAllCommonDialog(self)
end
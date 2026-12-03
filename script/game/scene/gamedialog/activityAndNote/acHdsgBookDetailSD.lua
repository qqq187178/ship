
-- 活动 海钓时光 垂钓图鉴详情
acHdsgBookDetailSD=newSmallDialog:new()

function acHdsgBookDetailSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.showType = 1 -- 1:图鉴 2：关卡获得

    G_ap("public/acHdsg/acHdsgBookDetailImage")
    G_ap("public/acHdsg/acHdsgFishPhotoImage1")
    return nc
end

function acHdsgBookDetailSD:initOtherParams(params)
    if params and params.fishKey then
        self.fishKey = params.fishKey
    end

    if params and params.showType then
        self.showType = params.showType
    end

    if params and params.rwCb then
        self.rwCb = params.rwCb
    end
end

function acHdsgBookDetailSD:disposeOther()
    G_rp("public/acHdsg/acHdsgBookDetailImage")
    G_rp("public/acHdsg/acHdsgFishPhotoImage1")
end

function acHdsgBookDetailSD:initContent()

    if G_isNull(self.closeBtn) == false then
        self.closeBtn:removeFromParentAndCleanup(true)
        self.closeBtn = nil
    end
    
    self:showPhotoLayer()
end

function acHdsgBookDetailSD:showPhotoLayer()

    if G_isNull(self.photoLayer) == true then
        self.photoLayer = CCLayer:create()
        self.photoLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        self.photoLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.photoLayer)

        local bgSp = G_addSp(self.photoLayer, ccp(self.dialogWidth/2-3,self.dialogHeight-42), "acHdsg_detailBg2.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

        local function clickHandler()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showPhotoLayer()
            self:showDescLayer()
        end
        local btnItem = G_addInfoBtn(bgSp, self.layerNum, ccp(0, 0), 1, nil, {touchNum=6,anchorCcp=ccp(0.5,0.5), childNum=10, clickHandler=clickHandler})
        btnItem:setAnchorPoint(ccp(0.5, 0.5))
        btnItem:setPosition(G_getW(bgSp)-35, G_getH(bgSp)-38)

        local fishPic = acHdsgVoApi:getFishPhotoStr(self.fishKey)
        local photoSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2,160), fishPic, {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})

        local nameBgSp = G_addSp(bgSp, ccp(G_getW(bgSp)/2,G_getH(bgSp)-63), "acHdsg_detailNameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

        G_addWrapLb(nameBgSp, getCenterPoint(nameBgSp), acHdsgVoApi:getFishNameStr(self.fishKey), G_getLS(22,18), G_getW(bgSp)-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

        local cfg = acHdsgVoApi:getFishCfg(self.fishKey)
        -- 星级
        if cfg.s then
            local starPosXTb = G_getIconSequencePosx(2,40,G_getW(bgSp)/2,cfg.s)
            for i = 1, cfg.s, 1 do
                G_addSp(bgSp, ccp(starPosXTb[i], 32), "acHdsg_star.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            end
        end

        local bottomBgSp = G_addScale9Sp(self.photoLayer, ccp(self.dialogWidth/2,G_getPy(bgSp)-G_getH(bgSp)-2), "acHdsg_detailDescBg.png", CCRect(29, 29, 2, 2), CCSizeMake(G_getW(bgSp), 120), {anchorCcp=ccp(0.5,1), childNum=1})

        local posXTb = G_getIconSequencePosx(2,110,G_getW(bottomBgSp)/2,2)

        local function clickItemHander()
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            G_addSmallTips(bottomBgSp, ccp(posXTb[1]+20, G_getH(bottomBgSp)-45+20), getlocal("ac_hdsg_bookItemDeepDesc"), self.layerNum+1)
        end

        local iconSp1 = G_addSp(bottomBgSp, ccp(posXTb[1], G_getH(bottomBgSp)-45), "acHdsg_gearIcon_1.png", {layerNum=self.layerNum, touchNum=6, callFun=clickItemHander, anchorCcp=ccp(0.5, 0.5), childNum=1, scale=0.8})

        local numBgSp1 = G_addSp(bottomBgSp, ccp(G_getPx(iconSp1),G_getPy(iconSp1)-G_getH(iconSp1)*iconSp1:getScale()/2+5), "acHdsg_detailNameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
        numBgSp1:setScaleX(0.5)
        numBgSp1:setScaleY(0.95)

        local numLb1 = G_addWrapLb(numBgSp1, getCenterPoint(numBgSp1), cfg.m, 20, 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        numLb1:setScaleX(1/0.5)
        numLb1:setScaleY(1/0.95)

        local item2 = FormatItem(cfg.r1, nil, true)[1]
        local iconSp2 = G_addItem(bottomBgSp, self.layerNum, ccp(posXTb[2], G_getPy(iconSp1)), 80, item2, {isNoBg=true,isShowNum=false,anchorCcp=ccp(0.5,0.5),childNum=1, touchNum=6})

        local numBgSp2 = G_addSp(bottomBgSp, ccp(G_getPx(iconSp2),G_getPy(iconSp2)-G_getH(iconSp2)*iconSp2:getScale()/2+5), "acHdsg_detailNameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})
        numBgSp2:setScaleX(0.5)
        numBgSp2:setScaleY(0.95)

        local numLb2 = G_addWrapLb(numBgSp2, getCenterPoint(numBgSp2), item2.num, 20, 100, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center"})
        numLb2:setScaleX(1/0.5)
        numLb2:setScaleY(1/0.95)

        -- 图鉴显示首次奖励
        if self.showType == 1 then

            local rwdItem = FormatItem(cfg.r, nil, true)[1]
            local rwdIconSp = G_addItem(bgSp, self.layerNum, ccp(37,G_getH(bgSp)-38), 40, rwdItem, {anchorCcp=ccp(0.5,0.5),touchNum=3,isNoBg=true,isShowNum=false})

            G_addLb(bgSp, ccp(G_getPx(rwdIconSp)+20, G_getPy(rwdIconSp)), "x"..rwdItem.num, 20, {anchorCcp=ccp(0,0.5), childNum=1,fColor=G_ColorBlack})

            local status = acHdsgVoApi:getBookFishStatus(self.fishKey)
            if status == 1 then

                local redSp = G_addRedPointSp(bgSp, ccp(G_getPx(rwdIconSp)+12,G_getPy(rwdIconSp)+12))
                redSp:setScale(0.65)

                local function clickRwdHandler()
                    if not G_checkClickEnable() then
                        do return end
                    else
                        base.setWaitTime = G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function rCallBack()
                        if G_isNull(self.photoLayer) == false then
                            self.photoLayer:removeFromParentAndCleanup(true)
                            self.photoLayer = nil
                            self:showPhotoLayer()
                        end
                        if self.rwCb then
                            self.rwCb()
                        end
                    end
                    acHdsgVoApi:requestBookReward(rCallBack)
                end
                local touchSp = G_addScale9Sp(bgSp, ccp(G_getPx(rwdIconSp),G_getPy(rwdIconSp)), "BlackBg.png", CCRect(4, 4, 2, 2), CCSizeMake(40, 40), {anchorCcp=ccp(0.5,0.5), childNum=1, callFun=clickRwdHandler, layerNum=self.layerNum, touchNum=6})
                touchSp:setVisible(false)
            elseif status == 2 then
                G_addSp(rwdIconSp, ccp(G_getW(rwdIconSp)/2, -5), "newUI_check1_2.png", {noTouch=true, anchorCcp=ccp(0.5, 0), childNum=1, scale=0.7/rwdIconSp:getScale()})
            end
        end
    else
        self.photoLayer:setVisible(not self.photoLayer:isVisible())
    end
end

function acHdsgBookDetailSD:showDescLayer()

    if G_isNull(self.descLayer) == true then
        self.descLayer = CCLayer:create()
        self.descLayer:setContentSize(CCSizeMake(self.dialogWidth, self.dialogHeight))
        self.descLayer:setPosition(0, 0)
        self.bgLayer:addChild(self.descLayer)

        local function btnHandler(tag)
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            self:showDescLayer()
            self:showPhotoLayer()
        end

        G_addBtn(self.descLayer, self.layerNum, ccp(self.dialogWidth-70, self.dialogHeight-70), nil, "newUI_btn23.png", "newUI_btn23.png", btnHandler, {useBtn6=true, touchNum=6, childNum=1, anchorCcp=ccp(0.5,0.5)})

        local nameBgSp = G_addSp(self.descLayer, ccp(self.dialogWidth/2,self.dialogHeight-47), "acHdsg_detailNameBg.png", {noTouch=true, anchorCcp=ccp(0.5, 1), childNum=1})

        local nameStr, descStr = acHdsgVoApi:getFishNameStr(self.fishKey)
        G_addWrapLb(nameBgSp, getCenterPoint(nameBgSp), nameStr, G_getLS(22,18), G_getW(nameBgSp)-20, {anchorCcp=ccp(0.5,0.5), childNum=1, lbType="center", lbTypeV="center", isBold=true})

        local cfg = acHdsgVoApi:getFishCfg(self.fishKey)
        -- 星级
        if cfg.s then
            local starPosXTb = G_getIconSequencePosx(2,40,self.dialogWidth/2,cfg.s)
            for i = 1, cfg.s, 1 do
                G_addSp(self.descLayer, ccp(starPosXTb[i], G_getPy(nameBgSp)-G_getH(nameBgSp)-25), "acHdsg_star.png", {noTouch=true, anchorCcp=ccp(0.5, 0.5), childNum=1})
            end
        end

        local bottomBgSp = G_addScale9Sp(self.descLayer, ccp(self.dialogWidth/2,G_getPy(nameBgSp)-G_getH(nameBgSp)-50), "acHdsg_detailDescBg.png", CCRect(29, 29, 2, 2), CCSizeMake(325, 390), {anchorCcp=ccp(0.5,1), childNum=1})

        G_addWrapLb(bottomBgSp, ccp(15, G_getH(bottomBgSp)-20), descStr, G_getLS(20,16), 290, {anchorCcp=ccp(0,1), childNum=1, lbType="left", lbTypeV="top"})
    else
        self.descLayer:setVisible(not self.descLayer:isVisible())
    end
end

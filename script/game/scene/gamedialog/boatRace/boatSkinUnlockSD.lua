
-- 战舰涂装 解锁涂装
boatSkinUnlockSD=newSmallDialog:new()

function boatSkinUnlockSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.bkg = "BlackBg.png"
    nc.bkgRect = CCRectMake(2,2,2,2)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    nc.oneRowNum = 3

    return nc
end

function boatSkinUnlockSD:initOtherParams(params)
    if params.skinTb then
        self.skinTb = params.skinTb
    end
end

function boatSkinUnlockSD:initContent()
    -- 隐藏父类元素
    self.blackAlphaOpacity = 100
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end
    if self.titleLb then
        self.titleLb:setVisible(false)
    end

    -- 点击空白处关闭的遮罩
    local closeFunc = function()
        self:close()
    end
    local mask = G_addScale9Sp(self.bgLayer, ccp(0,0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {childNum = 0,touchNum = 4,callFun = closeFunc,opacity = 200,layerNum = self.layerNum, anchorCcp = ccp(0,0)})

    self:refreshContentInner()
end

function boatSkinUnlockSD:refreshContentInner()
    local skinTb = self.skinTb
    if not skinTb then
        return
    end

    -- 使用新背景图
    self.blackBg = G_addSp_noPlist(self.bgLayer, "public/boatRace/boatSkin/new_boatSkin_get_bg.png", ccp(G_SW / 2, self.dialogHeight - 252), {anchorCcp=ccp(0.5,1)})

    local bgWidth = self.blackBg:getContentSize().width
    local bgHeight = self.blackBg:getContentSize().height

    local titleLb=GetTTFLabel(getlocal("boatSkin_unlockTitle"),G_getLS(40,30))
    titleLb:setColor(ccc3(255,255,204))
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgWidth/2,bgHeight-106))
    self.blackBg:addChild(titleLb)

    local poxY = bgHeight - 205
    local posXTb = G_getIconSequencePosx(2, 180, bgWidth/2, self.oneRowNum)
    for k,v in pairs(skinTb) do
        local skinCfg = boatSkinVoApi:getSkinCfg(v)
        local skinIconSp = LuaCCSprite:createWithSpriteFrameName(boatSkinVoApi:getFleetPicWithSkin(4,skinCfg.shipId,v,true),function()end)
        skinIconSp:setAnchorPoint(ccp(0.5,1))
        skinIconSp:setPosition(posXTb[((k-1)%self.oneRowNum)+1],poxY)
        skinIconSp:setTouchPriority(-(self.layerNum-1)*20-3)
        skinIconSp:setTag(k)
        skinIconSp:setScale(100/skinIconSp:getContentSize().height)
        self.blackBg:addChild(skinIconSp)

        local skinNameLb = GetTTFLabelWrap(boatSkinVoApi:getSkinName(v),G_getLS(22,18),CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        skinNameLb:setAnchorPoint(ccp(0.5,1))
        skinNameLb:setPosition(skinIconSp:getPositionX(),skinIconSp:getPositionY()-skinIconSp:getContentSize().height*skinIconSp:getScale()-5)
        self.blackBg:addChild(skinNameLb)
        if k%self.oneRowNum==0 then
            poxY = poxY - 165
        end
    end

    -- 底部提示文字
    local tipLb = GetTTFLabelWrap(getlocal("ac_kxdllj_lb1"),G_t5,CCSizeMake(bgWidth-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    tipLb:setAnchorPoint(ccp(0.5,0))
    tipLb:setPosition(bgWidth/2,-48)
    self.blackBg:addChild(tipLb,1)
end

function boatSkinUnlockSD:disposeOther()
    G_rj("public/boatRace/boatSkin/new_boatSkin_get_bg.png")
end

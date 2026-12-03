
-- 战舰涂装 涂装成就小面板
boatSkinBookSD=newSmallDialog:new()

function boatSkinBookSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function boatSkinBookSD:initOtherParams(params)
end

function boatSkinBookSD:initContent()
    self:refreshContentInner()
end

function boatSkinBookSD:refreshContentInner()

    if self.blackBg then
        self.blackBg:removeFromParentAndCleanup(true)
        self.blackBg = nil
    end

    local archieveLv,hasNum,needNum = boatSkinVoApi:getAchievementLv()

    -- 顶部描述文字
    local topDescLb = GetTTFLabelWrap(getlocal("boatSkin_needSkinPrompt1"),G_t15,CCSizeMake(self.conW-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    topDescLb:setAnchorPoint(ccp(0.5,1))
    topDescLb:setPosition(self.conW/2, self.conH - 10)
    self.contentBg:addChild(topDescLb,1)

    -- 进度条父节点 new_boatSkin_pro_f
    local proBgF = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 123), "new_boatSkin_pro_f.png", {
        anchorCcp = ccp(0.5, 1),
        childNum = 1
    })
    local proBgFW = proBgF:getContentSize().width
    local proBgFH = proBgF:getContentSize().height

    -- 进度条背景
    local proBg = CCSprite:createWithSpriteFrameName("new_boatSkin_pro_bg.png")
    proBg:setAnchorPoint(ccp(0.5, 0.5))
    proBg:setPosition(proBgFW/2, proBgFH/2)
    proBgF:addChild(proBg, 1)

    -- 进度条
    local proBar = CCSprite:createWithSpriteFrameName("new_boatSkin_pro.png")
    local timerSprite = CCProgressTimer:create(proBar)
    timerSprite:setType(kCCProgressTimerTypeBar)
    timerSprite:setMidpoint(ccp(0, 0.5))
    timerSprite:setBarChangeRate(ccp(1, 0))
    timerSprite:setAnchorPoint(ccp(0.5, 0.5))
    timerSprite:setPosition(proBgFW/2, proBgFH/2)
    timerSprite:setPercentage((hasNum/needNum)*100)
    proBgF:addChild(timerSprite, 2)

    -- 进度数字
    local scheduleLb = GetTTFLabel(hasNum.."/"..needNum,G_t5)
    scheduleLb:setAnchorPoint(ccp(0.5, 0.5))
    scheduleLb:setPosition(proBgFW/2, proBgFH/2)
    proBgF:addChild(scheduleLb, 3)

    -- 属性列表底图
    local attContentBg = G_addSp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight - 185), "new_boatSkin_book_content.png", {
        anchorCcp = ccp(0.5, 1),
        childNum = 1
    })
    local attBgW = attContentBg:getContentSize().width
    local attBgH = attContentBg:getContentSize().height

    -- 属性加成标题
    local attInfoLb = GetTTFLabelWrap(getlocal("allianceDomain_main_add"),G_t5,CCSizeMake(attBgW-50,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    attInfoLb:setAnchorPoint(ccp(0.5,1))
    attInfoLb:setPosition(attBgW/2, attBgH)
    attContentBg:addChild(attInfoLb,1)

    local posY = attBgH - 55

    local achieveAttTb = boatSkinVoApi:getAchievementAtt(archieveLv)
    local nextLvAtt = nil
    if archieveLv<boatSkinVoApi:getAchieveMaxLv() then
        nextLvAtt = boatSkinVoApi:getAchievementAtt(archieveLv+1)
    end
    for k,v in pairs(achieveAttTb) do
        -- 每两行属性添加一个长条背景
        if k%4==2 then
            local bg = G_addSp(attContentBg,ccp(attBgW/2,posY),"new_boatSkin_book_attr_f.png",{childNum = 0, anchorCcp=ccp(0.5,0.5)})
        end

        local attNameLb = GetTTFLabelWrap(getlocal("superEquip_attUp_"..v[1]),G_getLS(22,16),CCSizeMake(G_getLS(attBgW/4-50,150),0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
        attNameLb:setAnchorPoint(ccp(0,0.5))
        attNameLb:setPosition(((k+1)%2)*attBgW/2 + 10,posY)
        attNameLb:setColor(G_subTitleColor)
        attContentBg:addChild(attNameLb,1)

        local attValueLb = GetTTFLabel(redEquipVoApi:getEffectValueStr(v[1],v[2]),G_getLS(22,16))
        attValueLb:setAnchorPoint(ccp(0,0.5))
        attValueLb:setPosition(attNameLb:getPositionX()+attNameLb:getContentSize().width+5,attNameLb:getPositionY())
        attContentBg:addChild(attValueLb,1)

        if nextLvAtt and nextLvAtt[k] then
            local skinAddAttLb = GetTTFLabel("("..redEquipVoApi:getEffectValueStr(nextLvAtt[k][1],nextLvAtt[k][2],true)..")",G_getLS(20,16))
            skinAddAttLb:setAnchorPoint(ccp(0,0.5))
            skinAddAttLb:setPosition(attValueLb:getPositionX()+attValueLb:getContentSize().width+15,attValueLb:getPositionY())
            skinAddAttLb:setColor(G_ColorEquipGreen)
            attContentBg:addChild(skinAddAttLb,1)
        end

        if k%2==0 then
            posY = posY - 46--attNameLb:getContentSize().height - 25
        end
    end

    local function funcHandler()
        self:close()
        G_closeAllCommonDialog()
        boatRaceVoApi:showShopDialog(3)
    end
    local gotoItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",funcHandler,nil,getlocal("boatSkin_funcBtn1"),G_getLS(25,22))
    gotoItem:setAnchorPoint(ccp(0.5,0))
    gotoItem:setPosition(self.dialogWidth/2,46)
    local btnMenu = CCMenu:createWithItem(gotoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnMenu,2)
end

function boatSkinBookSD:closeNew()
    if self.closeCallBack and self.upgradeFlag==true then
        self.closeCallBack()
    end
    self:close()
end

function boatSkinBookSD:disposeOther()
end

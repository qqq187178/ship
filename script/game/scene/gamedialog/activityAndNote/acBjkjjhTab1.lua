-- 补给科技进化 直购界面
acBjkjjhTab1=commonDialog:new()

function acBjkjjhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    -- G_ap("boatImage/newUI2/newUI_iconFlicker")

    return nc
end

function acBjkjjhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()

    return self.bgLayer
end

function acBjkjjhTab1:initTableView()
    -- banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/acBjkjjh/ac_bjjh_banner1.png", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})

    -- buff1
    local bgY = G_SH - 215
    local bgH = 180
    local appearRate = acBjkjjhVoApi:getAcCfg("buff1")*100
    local buff1Bg = G_addSp(self.bgLayer, ccp(G_SW/2 - 145, bgY), "ac_kjjh_buffBgL.png" , {anchorCcp=ccp(0.5, 1), childNum=2})
    local buff1Icon = G_addSp(buff1Bg, ccp(G_getW(buff1Bg)/2, G_getH(buff1Bg)-100), "ac_kjjh_bIcon_b1.png" , {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local buff1Desc = G_addWrapLb(buff1Bg, ccp(G_getW(buff1Bg)/2, 10), getlocal("ac_kjjh_lb_b1Desc", {appearRate}), G_getLS(18,16), G_getW(buff1Bg)-20, {anchorCcp=ccp(0.5, 0),lbType="center", childNum=2})

    -- buff2
    local buff2Bg = G_addSp(self.bgLayer, ccp(G_SW/2 + 145, bgY), "ac_kjjh_buffBgR.png" , {anchorCcp=ccp(0.5, 1), childNum=2})
    local buff2Icon = G_addSp(buff2Bg, ccp(G_getW(buff2Bg)/2, G_getH(buff2Bg)-100), "ac_kjjh_bIcon_b2.png" , {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local buff2Desc = G_addWrapLb(buff2Bg, ccp(G_getW(buff2Bg)/2, 10), getlocal("ac_kjjh_lb_b2Desc"), G_getLS(18,16), G_getW(buff2Bg)-20, {anchorCcp=ccp(0.5, 0),lbType="center", childNum=2})

    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0), childNum=1})

    self:addBottomInfo()
end

function acBjkjjhTab1:addBottomInfo()
    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local botBgY = G_is5x(185, 10)
    local bottomBg = G_addSp_noPlist(self.bgLayer, "public/acBjkjjh/ac_bjjh_giftBg.png", ccp(G_SW/2, botBgY), {anchorCcp=ccp(0.5, 0), childNum=2})
    local bgH = G_getH(bottomBg)
    self.bottomBg = bottomBg

    -- 礼包图标
    G_addSp(bottomBg, ccp(G_getW(bottomBg)-8, G_getH(bottomBg)+15), "ac_kjjh_giftIcon.png", {anchorCcp=ccp(1, 1), childNum=2})

    local btnY = 45
    local btnX = G_SW/2
    local hasGiftR = acBjkjjhVoApi:checkHasGiftR()
    local giftCfg = acBjkjjhVoApi:getAcCfg("bagList")[1]

    local iconBeginX = 25
    -- 描述
    local unlockDescLb = G_addWrapLb(bottomBg, ccp(iconBeginX, G_getH(bottomBg)-35), getlocal("ac_kjjh_lb_unlockDesc"), G_getLS(20,18), G_getW(bottomBg)-iconBeginX-150, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=1})
    -- 直购奖励
    local rTb = FormatItem(giftCfg.r, nil, true)
    local iconY = unlockDescLb:getPositionY() - G_getH(unlockDescLb) - 40

    local iconSize = 70
    local iconInterval = 5
    for k, v in pairs(rTb) do
        local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(ccp(iconBeginX + (k-1)*(iconSize + iconInterval), iconY))
        bottomBg:addChild(itemIcon, 1)

        if v.type == "p" then
            G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
        end

        local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getContentSize().width-5,5)
        itemIcon:addChild(numLb)
    end
    -- buff展示
    local buyData = acBjkjjhVoApi:getGiftData()
    local iconY1 = 45
    local bgStr = "ac_kjjh_firstLcok.png"
    local fColor = ccc3(190,190,190)
    if buyData and buyData[1] > 0 then
        bgStr = "ac_kjjh_firstUnlcok.png"
        fColor = G_ColorWhite
    end

    local buffBg = G_addSp(bottomBg, ccp(12, bgH-155), bgStr, {anchorCcp=ccp(0, 1)})
    -- if buyData and buyData[1] > 0 then
    --     -- 光效
    --     local effSp = G_addOneEff(buffBg, ccp(-8, iconY1), 9, "ac_kjjh_extraEff", {startIdx=0,delay=0.1, childNum=2, anchorCcp=ccp(0, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}})
    --     effSp:setScaleX(415/G_getW(effSp))
    -- end

    local unlockTitleLb = G_addWrapLb(buffBg, ccp(15, G_getH(buffBg)-30), getlocal("ac_kjjh_lb_firstChargeTitle"), G_getLS(22,20), 350, {anchorCcp=ccp(0, 0.5),lbType="left", childNum=1, fColor=fColor})
    -- local disCountValue = acBjkjjhVoApi:getBuffInfo("b1").value * 100
    local disCountValue = 0
    local b2 = acBjkjjhVoApi:getBuffInfo("b2")
    local addItemNum = b2.value
    local unlockDescLb1 = G_addWrapLb(buffBg, ccp(12, G_getH(buffBg)-55), getlocal("ac_kjjh_lb_firstChargeDesc_1"), G_getLS(18,16), 390, {anchorCcp=ccp(0, 1),lbType="left", childNum=1})
    local unlockDescLb2 = G_addWrapLb(buffBg, ccp(12, unlockDescLb1:getPositionY() - G_getH(unlockDescLb1) - 3), getlocal("ac_kjjh_lb_firstChargeDesc_2", {addItemNum}), G_getLS(18,16), 560, {anchorCcp=ccp(0, 1),lbType="left", childNum=1})
    local rdTb2 = FormatItem(b2.propAdd, nil, true)
    local flickerCfg = acBjkjjhVoApi:getAcCfg("iconFlicker")
    for k, v in pairs(rdTb2) do
        local itemIcon, iconScale = G_getItemIcon(v, iconSize, true, self.layerNum)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        itemIcon:setAnchorPoint(ccp(0, 0.5))
        itemIcon:setPosition(ccp(15 + (k-1)*(iconSize + iconInterval), iconY1))
        buffBg:addChild(itemIcon, 1)

        if v.type == "p" then
            G_showPropDetail2(v.key, itemIcon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
        end

        local numLb=GetTTFLabel("x"..FormatNumber(v.num),20/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getContentSize().width-5,5)
        itemIcon:addChild(numLb)

        -- if flickerCfg and flickerCfg[k] then
        --     G_addOneEff(itemIcon, getCenterPoint(itemIcon), 9, flickerCfg[k], {startIdx=0,delay=0.1, childNum=2, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- end
    end

    -- 按钮
    local price = giftCfg.sectionCN
    local vipPointNum=giftCfg.vipPointCN
    if G_isZhCN() == false then
        price = giftCfg.sectionDE
        vipPointNum=giftCfg.vipPointDE
    end

    local function btnBuyHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasGiftReward = acBjkjjhVoApi:checkHasGiftR()


        local function reqCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                -- 刷新按钮状态以及buff展示状态
                self:addBottomInfo()
            end
        end
        if hasGiftReward == true then -- 领取充值奖励
            acBjkjjhVoApi:getChargeR(reqCallBack, giftCfg.bagID)
        else
            local parStr=(zgmatchCfg.kjjh+price-1).."_"..giftCfg.bagID
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end

                acBjkjjhVoApi:chargeTest(parStr, callBack)
                ----- 直购测试接口 --------
            else
                G_gotoPay(price,parStr,self.layerNum)
                G_closeAllCommonDialog()
            end
        end
    end

    -- 价格
    local moneyNum,mType = G_getMoneyName(price) 

    local btnStr=getlocal("ac_dybjj_lb1",{moneyNum,mType})
    local btnPic = "newUI_btn8.png"
    if hasGiftR == true then
        btnStr=getlocal("daily_scene_get")
        btnPic = "newUI_btn10.png"
    end

    -- 购买按钮
    local btnBuy, buyMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(btnX, btnY), btnStr, btnPic, btnPic, btnBuyHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4})

    -- vip点数
    local vipPointNode = CCNode:create()
    vipPointNode:setAnchorPoint(ccp(0.5, 0.5))
    btnBuy:addChild(vipPointNode, 2)
    vipPointNode:setPosition(ccp(G_getW(btnBuy) + 70, G_getH(btnBuy)/2))

    local nodeW = 0
    local iconSize = 40
    local iconY = 0
    local vipSp=G_addSp(vipPointNode, ccp(nodeW, iconY), "vipPoint.png" , {anchorCcp=ccp(0,0.5), scale=0.5})
    vipSp:setScale(iconSize/G_getH(vipSp))

    nodeW = nodeW + iconSize
    local addVipLb=G_addLb(vipPointNode, ccp(nodeW, iconY), vipPointNum, 20, {anchorCcp=ccp(0,0.5)})
    nodeW = nodeW + G_getW(addVipLb)

    vipPointNode:setContentSize(CCSizeMake(nodeW,1))
end

function acBjkjjhTab1:dispose()
    -- G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rj("public/acBjkjjh/ac_bjjh_banner1.png")
    G_rj("public/ac_newBkg.jpg")
    self.layerNum = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end


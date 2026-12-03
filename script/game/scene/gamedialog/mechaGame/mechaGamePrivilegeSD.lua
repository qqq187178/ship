-- 机甲领地玩法 特权展示界面
mechaGamePrivilegeSD=newSmallDialog:new()

function mechaGamePrivilegeSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acMjcs/acMjcs", 1)

	return nc
end

function mechaGamePrivilegeSD:disposeOther()
    G_rp("public/acMjcs/acMjcs", 1)
    G_rj("public/mechaGame/mechaGame_bg.png")
end

function mechaGamePrivilegeSD:initContent()
    if self.titleLabel then
        self.titleLabel:setVisible(false)
    end

    if self.closeBtn then
        self.closeBtn:setVisible(false)
    end
    if self.closeBtnItem then
        self.closeBtnItem:setEnabled(false)
    end

    self.bgLayer:setOpacity(0)

    local function bgTouch()
        self:close()
    end
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(self.dialogWidth/2, self.dialogHeight/2), "BlackAlphaBg.png", CCRect(10,10,1,1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=100, touchNum=3, layerNum=self.layerNum, callFun=bgTouch})

    -- 背景
    local bgSp = G_addSp_noPlist(self.bgLayer, "public/mechaGame/mechaGame_bg.png", ccp(self.dialogWidth/2, self.dialogHeight/2+60), {anchorCcp=ccp(0.5, 0.5), childNum=2})
    G_addLb(bgSp, ccp(G_getW(bgSp)/2, 30), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})

    -- 标题
    local fColor = ccc3(250, 230, 141)
    G_addLb(bgSp, ccp(335, 430), getlocal("mechaGame_lb_priTitle"), G_getLS(40, 28), {anchorCcp=ccp(0, 0), fColor=fColor})

    -- buff展示
    local buffBg1 = G_addSp(bgSp, ccp(330, 315), "mechaGame_txtBg1.png", {anchorCcp=ccp(0,0), childNum=3})
    G_addLb(buffBg1, getCenterPoint(buffBg1), getlocal("mechaGame_lb_priDesc"), G_getLS(20,14), {anchorCcp=ccp(0.5,0.5), fColor=fColor})

    local buffBg2 = G_addSp(bgSp, ccp(375, 245), "mechaGame_txtBg1.png", {anchorCcp=ccp(0,0), childNum=3})
    local buffLb2 = G_addLb(buffBg2, ccp(23, G_getH(buffBg2)/2), getlocal("mechaGame_lb_getRate"), G_getLS(20,14), {anchorCcp=ccp(0,0.5), fColor=fColor})
    
    -- 收益率
    local rateValue = mechaGameVoApi:getConfig("privRate") or 1
    local num = rateValue * 100
    local spPic = "vipDaily_number_"
    local sx = buffLb2:getPositionX()+G_getW(buffLb2)+5
    local len = string.len(num)
    local valueSpY = 25
    local scaleValue = G_getLS(0.7, 0.5)

    for i=1,len do
        local picStr=spPic..string.sub(num, i, i)..".png"
        local sp2=G_addSp(buffBg2, ccp(sx,valueSpY), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
        sx = sp2:getPositionX()+sp2:getContentSize().width*scaleValue
    end
    G_addSp(buffBg2, ccp(sx,valueSpY), spPic.."10.png", {anchorCcp=ccp(0, 0.5), scale=G_getLS(0.5, 0.35)})

    -- 前往按钮
    local function goHandler(tag, obj)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 大洋补给舰跳转
        self:close()
        G_closeAllCommonDialog()
        mainUiQuickBtn:showDailyHappy("dybjj")
    end

    local btnJump = G_addBtn(bgSp, self.layerNum, ccp(G_getW(bgSp)-125, 100), getlocal("jumpButton"), "newUI_btn7.png", "newUI_btn7.png", goHandler, {anchorCcp=ccp(0.5,0.5), ftag=111, scale=0.8, childNum=1, touchNum=4})
    local btnLb = tolua.cast(btnJump:getChildByTag(111),"CCLabelTTF")
    btnLb:setScale(1/0.8)
    local isBought = false -- 大洋补给舰购买状态
    if isBought == true then -- todo
        btnLb:setString(getlocal("into_effect"))
    end
    -- 持续时间描述
    local lastDay = math.floor(mechaGameVoApi:getConfig("privTimes")/86400)
    G_addWrapLb(bgSp, ccp(G_getW(bgSp)-125, 135), getlocal("mechaGame_lb_priLast", {lastDay}), G_getLS(20,16), 225, {anchorCcp=ccp(0.5, 0), childNum=2, lbType="center",fColor=ccc3(14, 14, 23)})

    -- 特权奖励道具
    local rCfg = mechaGameVoApi:getConfig("privR")

    local rd = FormatItem(rCfg, nil, true)
    local itemW1 = 70
    local midW1 = 10
    local sx = 5
    local iconY = 70
    for k,v in pairs(rd) do
        local icon,iconScale = G_getItemIcon(v,itemW1,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-3)
        icon:setAnchorPoint(ccp(0, 0))
        icon:setPosition(ccp(sx+(k-1)*(itemW1+midW1),iconY))
        bgSp:addChild(icon)

        local numLb=GetTTFLabel("x"..FormatNumber(v.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getPositionX()+itemW1-5, iconY+5)
        bgSp:addChild(numLb)

        if v.type == "p" then
            G_showPropDetail2(v.key, icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
        end
    end
end
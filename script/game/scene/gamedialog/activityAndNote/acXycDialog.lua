-- 许愿池抽奖界面
acXycDialog=commonDialog:new()

function acXycDialog:new(callback, noRequire)
    local nc={
    }

    nc.callback=callback

    setmetatable(nc,self)
    self.__index=self
    nc.noRequire = noRequire

    G_ap("public/acXyc/acXycImages")
    return nc
end

function acXycDialog:dispose()
    G_rp("public/acXyc/acXycImages")
    G_rj("public/acXyc/ac_xyc_mainBg.jpg")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

-- 抽奖 结果展示
function acXycDialog:showRewardPanel(retData, drawTime)
    local drawInfo = retData.reward
    -- 奖励
    local rewards = {}
    for k, v in pairs(drawInfo) do
        if next(v) then
            local temp = FormatItem(v)
            for kk, vv in pairs(temp) do
                table.insert(rewards, vv)
            end
        end
    end
    -- local drawNum = drawTime

    -- FormatItem2(rewards, true, false)

    if self.drawBkg then
        self.drawBkg:removeFromParentAndCleanup(true)
        self.drawBkg = nil
    end
    self.drawBkg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5, G_SH*0.5), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, touchNum=10, callFun=function()
            if self.drawBkg then
                self.drawBkg:removeFromParentAndCleanup(true)
                self.drawBkg = nil
            end
        end})
    local iw = 80
    local iconInterval = 20
    local tempRNum = math.min(5, #rewards)

    local rTitleBg = G_addSp(self.drawBkg, ccp(G_SW*0.5, G_SH-215), "ac_xyc_titleBg.png", {anchorCcp=ccp(0.5, 1), childNum=0})
    local rTilteLb = G_addLb(rTitleBg, ccp(G_getW(rTitleBg)*0.5, G_getH(rTitleBg)-113), getlocal("ac_xyc_lb_rTitle"), G_getLS(30,20), {anchorCcp=ccp(0.5, 0.5), fColor=ccc3(243, 209, 92)})
    local beginX = (#rewards == 1) and G_SW*0.5 or ((G_SW - (iw+iconInterval)*tempRNum + iconInterval)/2 + iw/2)

    for i = 1, #rewards, 1 do
        local iconX = beginX + (i-1)%tempRNum * (iconInterval+iw)
        local iconY = i > 5 and G_SH-530 or G_SH-430
        if (#rewards) <= 1 then
            iconY = G_SH-455
        end
        G_addItem(self.drawBkg, self.layerNum, ccp(iconX, iconY), iw, rewards[i], {anchorCcp=ccp(0.5,0.5),touchNum=11,isShowNum=true,childNum=11})
    end
end

-- 抽奖动画
function acXycDialog:showDrawEff(retData, effEndCallBack, drawTime)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 4)

    local sy = G_is5x(0, 200)
    local beginSockPos = ccp(G_SW/2, G_SH-900+sy)
    local beginCarPos = ccp(820, G_SH-475+sy)
    local endCarPos = ccp(-250, G_SH-610+sy)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        if effEndCallBack then
            effEndCallBack()
        end
    end

    -- 袜子动画
    local function showSockFunc()
        -- 袜子动画
        if self.sockSp then
            
            self.sockSp:runAction(G_getActionSequence({CCDelayTime:create(0.2), CCMoveTo:create(0.2, ccp(beginSockPos.x, beginSockPos.y+10)), CCMoveTo:create(0.2, beginSockPos)}))
            self.sockSp:runAction(G_getActionSequence({CCDelayTime:create(0.2), CCRotateTo:create(0.1, -0.6), CCRotateTo:create(0.2, 6), CCRotateTo:create(0.1, 0)}))
        end

        -- 礼物动画
        local giftSp = G_addSp(self.effLayer, ccp(358, G_SH-630+sy), "ac_xyc_giftGlow_0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        giftSp:setOpacity(0)
        G_setBlendFunc(giftSp, GL_SRC_ALPHA, GL_ONE)
        local seq = G_getImageSequenceAnimate("ac_xyc_giftGlow_",0,9,0.1)
        local function showGift()
            giftSp:setOpacity(255)
        end
        local function removeGiftSp()
            if giftSp then
                giftSp:removeFromParentAndCleanup(true)
                giftSp = nil
            end
            bgTouch()
        end
        giftSp:runAction(G_getActionSequence({CCDelayTime:create(1), CCCallFunc:create(showGift), seq, CCCallFunc:create(removeGiftSp)}))
    end

    if drawTime > 1 then
        -- 鹿车
        local carSp = G_addSp(self.bgLayer, beginCarPos, "ac_xyc_car.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
        local function removeCar()
            if carSp then
                carSp:removeFromParentAndCleanup(true)
                carSp = nil
            end
        end
        carSp:runAction(G_getActionSequence({CCDelayTime:create(0.1), CCMoveTo:create(0.7, endCarPos), CCCallFunc:create(removeCar)}))
        -- 线条动画
        G_addOneEff(self.effLayer, ccp(G_SW/2, G_SH-568+sy), 12, "ac_xyc_lineEff_", {delay = 0.1, scale=1, childNum=1, startIdx = 0,blendInfo={GL_SRC_ALPHA, GL_ONE},isOne=true, callBack=showSockFunc})
    else
        showSockFunc()
    end


    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=0, touchNum=8, layerNum=self.layerNum, callFun=bgTouch})

end

function acXycDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self.botBtnY = 95
    self.topIsExtend = false -- 顶部奖励是否展开
    local drawProp = acXycVoApi:getCostProp()
    self.costProp = drawProp
    -- 背景
    local sy = G_is5x(0, 200)
    G_addSp_noPlist(self.bgLayer, "public/acXyc/ac_xyc_mainBg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- 袜子
    self.sockSp = G_addSp(self.bgLayer, ccp(G_SW/2, G_SH-900+sy), "ac_xyc_sock.png", {anchorCcp=ccp(0.5, 0.15), childNum=1})
    -- 时间、i
    local sy=G_SH-105
    local fontSize = G_getLS(20, 18)

    local timeStr1 = ""
    local vo=acXycVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
    G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel").."\n"..timeStr1, fontSize, {anchorCcp=ccp(0.5, 0.5),childNum=1})
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 31, sy), 5, "ac_xyc_info", {childNum=1, anchorCcp=ccp(0.5, 0.5), paramTb={{}, {}, {}}})

    -- 抽奖记录
    local function showLog()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acXycVoApi:showDrawLog(self.layerNum+1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(50, G_SH-332), "", "ac_xyc_btnLog.png", "ac_xyc_btnLog.png", showLog, {anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2})

    local function reqCallBack()
        self:initContent()
    end

    if self.noRequire == true then
        reqCallBack()
    else
        acXycVoApi:requestInitData(reqCallBack)
    end
end

function acXycDialog:initContent()
    self.roomId = acXycVoApi:getCurRoomId()
    
    -- 抽奖道具数量
    local iconY = G_SH-320
    local numOwnBg = G_addSp(self.bgLayer, ccp(G_SW-35, iconY), "item_numBg.png", {anchorCcp=ccp(1, 0.5), childNum=2})
    local icon = G_getItemIcon(self.costProp, 50, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    icon:setAnchorPoint(ccp(0.5, 0.5))
    icon:setPosition(ccp(-5, G_getH(numOwnBg)/2))
    icon:setTouchPriority(-(self.layerNum-1)*20-6)
    numOwnBg:addChild(icon, 1)

    local ownPNum = acXycVoApi:getCostPropOwnNum()
    local ownNumLb = G_addLb(numOwnBg, ccp(icon:getPositionX()+35, icon:getPositionY()), FormatNumber(ownPNum), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
    self.ownNumLb = ownNumLb
    -- 获取途径的加号
    local function buyItemFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 道具获取途径
        self:showGetSD()
    end
    local buyBtn = G_addBtn(numOwnBg, self.layerNum, ccp(G_getW(numOwnBg)-10, G_getH(numOwnBg)/2), "", "newUI_plus1.png", "newUI_plus1.png", buyItemFunc, {anchorCcp=ccp(0, 0.5), scale=0.7, touchNum=4})

    -- 抽奖按钮
    self:refreshBtn()

    if self.roomId then
        -- 奖励道具剩余数量展示
        self:refreshTopReward()
    end
end

function acXycDialog:refreshBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local drawTimes = acXycVoApi:getDrawTime()
    local btnY = self.botBtnY
    local function drawFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasR = false
        local lnTb = acXycVoApi:getRewardLeftData() -- 剩余奖励数量

        for k, v in pairs(lnTb) do
            if v > 0 then
                hasR = true
                do break end
            end
        end
        if hasR == false then
            G_showTipsDialog(getlocal("ac_xyc_tips_hasGot"))
            do return end
        end

        local num = drawTimes[tag]
        local costItem = acXycVoApi:getDrawCost(num)
        local function drawCallBack(retData)
            local function effEndFunc()
                -- 抽奖结果展示
                self:showRewardPanel(retData, num)
    
                self:refreshUI()
            end
            self:showDrawEff(retData, effEndFunc, num)
        end
        
        local function errorFunc()
            self:refreshUI()
        end

        acXycVoApi:draw(num, drawCallBack, errorFunc)
    end
    for i = 1, 2, 1 do
        local time = drawTimes[i]
        local btnX = i == 1 and (G_SW/2 - 150) or (G_SW/2 + 150)
        local btnPic = "ac_xyc_btnDraw.png"
        local ownNum = acXycVoApi:getCostPropOwnNum()
        local iconSize = 50

        local btnDraw = G_addBtn(self.btnNode, self.layerNum, ccp(btnX, btnY), getlocal("ac_xyc_lb_draw", {time}), btnPic, btnPic, drawFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=i, lbTag=111})
        local btnLb = tolua.cast(btnDraw:getChildByTag(111),"CCLabelTTF")
        if btnLb then
            btnLb:setPositionY(29)
        end

        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        btnDraw:addChild(costNode, 3)

        local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), time})
        -- 代币图标
        local drawItemIcon = G_getItemIcon(self.costProp, iconSize, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, true, nil, 1)
        drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        drawItemIcon:setAnchorPoint(ccp(0, 0.5))
        drawItemIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(drawItemIcon, 1)
        nodeW = nodeW + iconSize + 13
        -- 代币拥有数量
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), ownStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
        if ownNum < time then
            ownNumLb:setColor(G_ColorRed)
            btnDraw:setEnabled(false)
        end
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(G_getW(btnDraw)/2, 80))
    end
end

-- 弹出获取途径的弹板
function acXycDialog:showGetSD()
    local vo=acXycVoApi:getAcVo()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
    local td = acFhjtbGetDiceSD:new()
    local wayTb = acXycVoApi:getAcCfg("getActive")
    local function closeCallBack()
        self:refreshUI()
    end
    local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="xyc", wayTb=wayTb, noTouch=true}}
    if vo and vo.version == 1 then
        params.bkg="panelBgSD_Christmas.png"
		params.bottomDeco="Christmas2023"
		params.closeBtnPic = "btnClose_SD.png"
    end
    td:init(params)
end

function acXycDialog:refreshTopReward()
    if self.topShowNode and G_isNull(self.topShowNode) == false then
        self.topShowNode:removeFromParentAndCleanup(true)
        self.topShowNode = nil
    end
    local showNode = CCNode:create()
    showNode:setAnchorPoint(ccp(0.5, 1))
    showNode:setPosition(ccp(G_SW/2, G_SH-130))
    showNode:setContentSize(CCSizeMake(G_SW, 1))
    self.bgLayer:addChild(showNode, 3)
    self.topShowNode = showNode

    local bgSize = CCSizeMake(624, 154)
    if self.topIsExtend == true then
        bgSize = CCSizeMake(624, 430)
    end
    local topBgSp = G_addScale9Sp(self.topShowNode, ccp(G_SW/2, 1), "ac_xyc_topRewrdBg.png",CCRect(312,60,2,2), bgSize, {anchorCcp=ccp(0.5, 1), childNum=1,layerNum=self.layerNum, touchNum=5})

    local bgW, bgH = bgSize.width, bgSize.height

    local titleY = bgH - 22
    local function btnTouch(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 退出当前房间，切换到选房间界面
            acXycVoApi:showRoomDialog(self.layerNum+1)
            self:close()
        elseif tag == 2 then -- 出售弹板
            acXycVoApi:showRewardSaleSD(self.layerNum+1)
        end
    end
    -- 退出房间
    G_addBtn(topBgSp, self.layerNum, ccp(35, titleY), "", "ac_xyc_back.png", "ac_xyc_back.png", btnTouch, {anchorCcp=ccp(0.5, 0.5), touchNum=6, tag=1})
    -- 标题
    G_addLb(topBgSp, ccp(bgW/2, titleY), getlocal("ac_xyc_lb_roomTitle", {self.roomId}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
    -- 出售入口按钮
    local saleBtnY = bgH - 83
    G_addBtn(topBgSp, self.layerNum, ccp(bgW-56, bgH - 83), "", "ac_xyc_iconSale.png", "ac_xyc_iconSale.png", btnTouch, {anchorCcp=ccp(0.5, 0.5), touchNum=6, tag=2})
    -- 奖励展示
    local iconPos = {ccp(39, saleBtnY), ccp(96, saleBtnY), ccp(153, saleBtnY), ccp(210, saleBtnY), ccp(267, saleBtnY), ccp(324, saleBtnY), ccp(381, saleBtnY), ccp(438, saleBtnY), ccp(495, saleBtnY)} -- 九个图标的位置
    if self.topIsExtend == true then
        local sx = 40
        local sy = 50
        iconPos = {ccp(215+sx, bgH-100+sy), ccp(340+sx, bgH-100+sy), ccp(151+sx, bgH-222+sy), ccp(280+sx, bgH-222+sy), ccp(405+sx, bgH-222+sy), ccp(90+sx, bgH-342+sy), ccp(217+sx, bgH-342+sy), ccp(345+sx, bgH-342+sy), ccp(474+sx, bgH-342+sy)}
    end
    local rTb = FormatItem(acXycVoApi:getAcCfg("pool"), nil, true)
    local lnTb = acXycVoApi:getRewardLeftData() -- 剩余奖励数量

    for k, v in pairs(rTb) do
        local ln = lnTb[k] or 0

        if self.topIsExtend == true then
            local iw = 80
            local itemIcon = G_addItem(topBgSp, self.layerNum, iconPos[k], iw, v, {anchorCcp=ccp(0.5, 1),touchNum=6,isShowNum=false})
            local lbLeft = G_addLb(topBgSp, ccp(itemIcon:getPositionX(), itemIcon:getPositionY()-iw-5), ln, G_getLS(20, 18), {anchorCcp=ccp(0.5, 1), childNum=1})
            lbLeft:setColor(ln<=0 and G_ColorRed or G_ColorWhite)
        else
            -- 剩余奖励数量
            local rq = acXycVoApi:getAcPropCfg(v.key).quality -- 缩略图品质
            local iconMin = G_addSp(topBgSp, iconPos[k], "ac_xyc_q"..rq..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1, isGray=(ln<=0)})
            local lbLeft = G_addLb(iconMin, ccp(G_getW(iconMin)/2, -12), ln, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=1})
            lbLeft:setColor(ln<=0 and G_ColorRed or G_ColorWhite)
        end
    end

    -- 展开||合拢按钮
    local function touchFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if self.topIsExtend == true then
            self.topIsExtend = false
        else
            self.topIsExtend = true
        end

        self:refreshTopReward()
    end
    local arrowSp = G_addSp(topBgSp, ccp(bgW/2, self.topIsExtend == true and -2 or -12), "ac_xyc_btnDown.png", {anchorCcp=ccp(0.5, 0), childNum=1, touchNum=6, layerNum=self.layerNum, callFun=touchFunc})
    arrowSp:setFlipY(self.topIsExtend == true)
end

function acXycDialog:refreshUI()
    local acVo = acXycVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true and G_checkCanRrefreshAfterRequest(self) == true then
        if self.ownNumLb and G_isNull(self.ownNumLb) == false then
            local ownPNum = acXycVoApi:getCostPropOwnNum()
            self.ownNumLb:setString(FormatNumber(ownPNum))
        end
        self:refreshTopReward()
        self:refreshBtn()
    end
end

function acXycDialog:tick()
    local vo = acXycVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end
-- vip抽奖 主界面
vipDrawDialog=commonDialog:new()

function vipDrawDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    nc.drawNum = 1

    nc.pointerAngle=0 -- 箭头初始角度

    G_ap("public/acXzzz/acXzzzImages")


    return nc
end

function vipDrawDialog:dispose()
    G_rp("public/acXzzz/acXzzzImages")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function vipDrawDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setPositionX(9999)

    self.jumpFlag = false -- 跳过动画
    local rCfg = vipVoApi:getSVIPCfg("p1")
    local rInfo = FormatItem(rCfg, nil, true)
    self.rInfo = rInfo
    self.rNum = #rInfo

    local function refreshFunc()
        self:initContent()
    end
    refreshFunc()
end

function vipDrawDialog:initContent()
    local function closeFunc()
        self:close()
    end
    G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH/2), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), opacity=255, touchNum=1, layerNum=self.layerNum, callFun=closeFunc})

    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer, "boatImage/newUI/newVip_drawBg.png", ccp(G_SW/2, G_SH/2), {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=2, layerNum=self.layerNum})
    self.bkg = bkg
    -- 标题
    G_addLb(bkg, ccp(G_getW(bkg)/2, G_getH(bkg)-45), getlocal("svip_lb_draw"), G_getLS(36,26), {anchorCcp=ccp(0.5,0.5), childNum=3})

    -- 圆点glow
    G_addOneEff(self.bgLayer, ccp(G_SW/2, G_SH/2+118), 9, "vipDaily_drawGlow_", {childNum=2, anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE}})

    -- 奖励转盘
    self:addTurntable()

    -- 抽奖按钮
    self:addDrawBtn()

    -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = vipVoApi:getJumpFlag()
        local setValue
        if temp == nil or temp == "" or tonumber(temp) == 0 then
            setValue = 1
            showSp1:setVisible(false)
            showSp2:setVisible(true)
        else
            setValue = 0
            showSp1:setVisible(true)
            showSp2:setVisible(false)
        end
        vipVoApi:setJumpFlag(setValue)
    end
    local touchBg = G_addScale9Sp(bkg, ccp(G_getW(bkg)/2, G_is5x(-120, -20)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 100), {anchorCcp=ccp(0.5, 0.5), opacity=255, touchNum=2, layerNum=self.layerNum, callFun=jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(18, 18), {anchorCcp=ccp(0,0.5), childNum=3, fColor=ccc3(249, 169, 96)})
    local jumpFlag = vipVoApi:getJumpFlag()
    showSp2:setVisible(tonumber(jumpFlag) == 1)
end

-- 抽奖按钮
function vipDrawDialog:addDrawBtn()
    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local bottomBg = G_addScale9Sp(self.bkg, ccp(G_SW/2, G_is5x(-45, 50)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 100), {anchorCcp=ccp(0.5, 0.5), opacity=0, childNum=3})
    self.bottomBg = bottomBg

    local ownNum = playerVoApi:getVPDrawCanUse()
    local ownNum_redGem = vipVoApi:getVipPropCount("p1")
    -- vip点和红钻拥有数量
    local topPropNode = CCNode:create()
    local nodeW, nodeH, iconW = G_SW, 50, 45
    topPropNode:setPosition(0, 900)
    topPropNode:setContentSize(CCSizeMake(nodeW, nodeH))
    self.bottomBg:addChild(topPropNode, 1)

    local spY = nodeH/2
    local vpSp = G_addSp(topPropNode, ccp(20, spY), "vipPoint.png",{anchorCcp=ccp(0, 0.5)})
    vpSp:setScale(iconW/G_getW(vpSp))
    local lb_vp = G_addLb(topPropNode, ccp(G_getPx(vpSp) + iconW + 5, spY), ownNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
    local redGemSp = G_addSp(topPropNode, ccp(G_getPx(lb_vp) + G_getW(lb_vp) + 70, spY), "other_pIcon_svip_p1.png",{anchorCcp=ccp(0, 0.5)})
    redGemSp:setScale(iconW/G_getW(redGemSp))
    G_addLb(topPropNode, ccp(G_getPx(redGemSp) + iconW + 5, spY), ownNum_redGem, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})

    local costNumTb = {vipVoApi:getSVIPCfg("cost"), vipVoApi:getSVIPCfg("tCost")}

    -- 抽奖按钮
    local function btnHandler(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local vipNum = playerVoApi:getVPDrawCanUse()
        local drawTime = tag == 1 and 1 or 10
        local needNum = costNumTb[tag]

        if vipNum < needNum then -- 道具数量不够
            G_showTipsDialog(getlocal("svip_lb_vpNotEnough"))
            do return end
        end

        local function drawFunc()
            local function reqCallBack(sData)
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:playDrawEff(sData)
                end
            end
            vipVoApi:draw(drawTime, reqCallBack)
        end
        drawFunc()
    end

    local btnY = G_getH(self.bottomBg)/2

    local timesTb = {1, 10}
    -- 单次抽奖按钮
    local btnOnce, onceMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 - 120, btnY), getlocal("ac_bsmz_btn1", {timesTb[1]}), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=1, ftag=11})

    -- 多次抽奖按钮
    local btnMult, mulMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 + 120, btnY), getlocal("ac_bsmz_btn1", {timesTb[2]}), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, tag=2, ftag=11})

    -- 消耗展示
    local iconSize = 40
    for i = 1, 2, 1 do
        local needNum = costNumTb[i]
        local nodeY = 100
        local nodeX
        if i == 1 then
            nodeX = onceMenu:getPositionX()
        elseif i == 2 then
            nodeX = mulMenu:getPositionX()
        end
        local nodeW = 0
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))

        self.bottomBg:addChild(costNode, 3)

        -- 代币图标
        local sp = G_addSp(costNode, ccp(nodeW, 0), "vipPoint.png",{anchorCcp=ccp(0, 0.5)})
        sp:setScale(iconSize/G_getW(sp))
        nodeW = nodeW + iconSize
        -- 代币拥有数量
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), needNum, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(nodeX, nodeY))
        if ownNum < needNum then
            ownNumLb:setColor(G_ColorRed)
        end
    end
end

-- 每个区域对应的角度范围
function vipDrawDialog:getAreaInfo()
    local areaTb = {}
    local per = 360/self.rNum
    for i = 1, self.rNum, 1 do
        local temp = i*per - 135
        if temp < 0 then
            temp = 360+(i*per - 135)
        end

        areaTb["pos_"..i] = {idx=i, angle = temp}
    end
    return areaTb
end

-- 转盘展示部分
function vipDrawDialog:addTurntable()
    if self.drawLayer then
        self.drawLayer:removeFromParentAndCleanup(true)
        self.drawLayer = nil
    end
    self.drawLayer = CCLayer:create()
    self.drawLayer:setAnchorPoint(ccp(0, 0))
    self.drawLayer:setPosition(0, 0)
    self.bkg:addChild(self.drawLayer, 2)

    local drawBg = G_addScale9Sp(self.drawLayer, ccp(G_getW(self.bkg)/2, 456), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(470, 470), {anchorCcp=ccp(0.5, 0.5), opacity=0})
    local centrePos = ccp(G_getW(drawBg)/2, G_getH(drawBg)/2)

    local iconSize = 70
    local per = 360/self.rNum

    for i = 1, self.rNum, 1 do

        local angle1 = (i - 1) * per
        local angle2 = i * per
        local angleShow = angle1 + (angle2-angle1)/2

        local startPos = ccp(G_getW(drawBg)-80, G_getH(drawBg)/2)
        local radius = G_getW(drawBg)/2-startPos.x
        local x, y = G_moveXY2(startPos.x, startPos.y, -1*angleShow, radius)

        local iconX = x - (G_getW(drawBg)/2-80)

        G_addSp(drawBg, ccp(iconX, y), "vipDaily_itemBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=11, tag=idx})

        -- 道具展示
        local rInfo = self.rInfo[i]
        local icon, iconScale = G_addItem(drawBg,self.layerNum,ccp(iconX, y),iconSize,rInfo,{anchorCcp=ccp(0.5,0.5),touchNum=3,childNum=12,showFdj=true,isNoBg=true,isShowNum=true})

        -- todo
        -- G_addLb(icon, ccp(G_getW(icon)-5, -25), "pos"..i, G_getLS(20,18), {anchorCcp=ccp(1, 1), scale=1/iconScale})
    end
    -- 指针
    local centrePos = ccp(G_getW(drawBg)/2, G_getH(drawBg)/2)
    -- 指针底
    local pointerBg = G_addSp(drawBg, centrePos, "ac_xzzz_pointerBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=10, opacity=0})
    self.pointerBg = pointerBg

    -- local pointerBg1 = G_addSp(drawBg, centrePos, "ac_xzzz_pointerBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=9})
    -- self.pointerBg1 = pointerBg1

    -- 指针
    local pointerSp = G_addSp(drawBg, centrePos, "vipDaily_arrow.png", {anchorCcp=ccp(0.5, 0.4), childNum=13})
    pointerSp:setRotation(self.pointerAngle)
    self.pointerSp = pointerSp

    -- 停留的区域
    self.staySp = G_addSp(self.pointerBg, ccp(G_getW(self.pointerBg)/2, G_getH(self.pointerBg)/2), "vipDaily_light.png", {anchorCcp=ccp(0, 0), childNum=1})
    self.staySp:setVisible(false)
end

function vipDrawDialog:playDrawEff(retSData)
    -- 抽奖指针停留的角度
    local angleInfo = {}
    local areaTb = self:getAreaInfo()
    local pointerCount = 0
    local angleTb = {} -- 每一次要转的角度
    local rInfo = {}

    if retSData and retSData.clientR then
        for k, v in pairs(retSData.clientR) do
            local areaIndex = v[1]
            if areaTb["pos_"..areaIndex] then
                local aInfo = areaTb["pos_"..areaIndex]
                local stayAngle = aInfo.angle -- 箭头应该停留的角度

                table.insert(angleTb, stayAngle)
            end

            if v[2] then
                table.insert(rInfo, FormatItem(v[2])[1])
            end
        end
    end

    local function resetPointerPos()
        local endAngle = angleTb[#angleTb]

        if self.pointerSp then
            self.pointerSp:setRotation(endAngle)
            self.pointerAngle = endAngle
        end

        if self.staySp then
            -- self.staySp:setRotation(angleTb[i])
            self.staySp:setVisible(false)
        end
    end

    local function showRTips()
        resetPointerPos()
        if next(rInfo) then
            FormatItem2(rInfo, false, true, nil, nil, nil, true)
        end
    end

    local jumpFlag = vipVoApi:getJumpFlag()
    if tonumber(jumpFlag) == 1 then
        showRTips()
        self:addDrawBtn()
        do return end
    end

    local lightSp, glow1, glow2, maskBg
    local function rotateEnd()

        if self.pointerSp then
            self.pointerSp:stopAllActions()
        end

        showRTips()

        if lightSp then
            lightSp:stopAllActions()
            lightSp:removeFromParentAndCleanup(true)
            lightSp = nil
        end

        -- if glow1 then
        --     glow1:stopAllActions()
        --     glow1:removeFromParentAndCleanup(true)
        --     glow1 = nil
        -- end

        -- if glow2 then
        --     glow2:stopAllActions()
        --     glow2:removeFromParentAndCleanup(true)
        --     glow2 = nil
        -- end

        if maskBg then
            maskBg:removeFromParentAndCleanup(true)
            maskBg = nil
        end
        -- 刷新道具信息
        self:addDrawBtn()
    end

    if self.pointerBg then
        local centerPos = ccp(G_getW(self.bkg)/2, 457)
        if self.bkg:getChildByTag(111) then -- 光效
            lightSp = self.bkg:getChildByTag(111)
        else
            lightSp = G_addOneEff(self.bkg, centerPos, 9, "vipDaily_drawGlow3_", {childNum=-1, anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=2, tag=111})
        end

        -- if self.bkg:getChildByTag(112) then -- glow1
        --     glow1 = self.bkg:getChildByTag(112)
        -- else
        --     glow1 = G_addSp(self.bkg, centerPos, "vipDaily_drawCircle_1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, tag=112})
        --     glow1:runAction(G_getActionSequence({CCRotateBy:create(3, 720)}))
        -- end

        -- if self.bkg:getChildByTag(113) then -- glow2
        --     glow2 = self.bkg:getChildByTag(113)
        -- else
        --     glow2 = G_addSp(self.bkg, centerPos, "vipDaily_drawCircle_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, tag=113})
        --     glow2:runAction(G_getActionSequence({CCRotateBy:create(3, -720)}))
        -- end
        
        local function touchMask()
            rotateEnd(true)
        end
        if self.pointerBg:getChildByTag(114) then
            maskBg = self.pointerBg:getChildByTag(114)
        else
            maskBg = G_addScale9Sp(self.pointerBg, ccp(G_SW/2, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 960), {anchorCcp=ccp(0.5, 0.5), opacity=0, layerNum=self.layerNum, touchNum=5, callFun=touchMask, tag=114})
        end
    end
    local i = 1
    local turnNum = #angleTb
    local function turnFunc()
        if i <= turnNum then

            local actionTb = {}
            local endAngle = angleTb[i]
            local r = self.pointerAngle
            local temp = endAngle - r
            local addValue = 0
            if temp <= 0 then
                addValue = math.max(360, math.ceil((r-endAngle)/360)*360) 
            end
            endAngle = angleTb[i] + addValue
    
            local function showStaySp()
                self.staySp:setRotation(angleTb[i])
                self.staySp:setVisible(true)
            end
            local function hideStaySp()
                self.staySp:setRotation(0)
                self.staySp:setVisible(false)
    
                self.pointerSp:setRotation(endAngle)
                self.pointerAngle = angleTb[i]

                i = i + 1
                turnFunc(i)
            end
        
            -- table.insert(actionTb, CCRotateBy:create(0.3, 360))
            table.insert(actionTb, CCRotateBy:create(1, endAngle-r+(360*2)))
            table.insert(actionTb, CCCallFunc:create(showStaySp))
            table.insert(actionTb, CCDelayTime:create(0.5))
            table.insert(actionTb, CCCallFunc:create(hideStaySp))

            local seq = G_getActionSequence(actionTb)
            self.pointerSp:runAction(seq)
        else
            -- G_addOneEff(self.bkg, ccp(G_getW(self.bkg)/2, 457), 9, "vipDaily_drawGlow2_", {childNum=2, anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,scale=2.0,isblend=false,isOne=true,isRemove=true})
            rotateEnd()
        end
    end
    turnFunc(i)

end

function vipDrawDialog:tick()
end
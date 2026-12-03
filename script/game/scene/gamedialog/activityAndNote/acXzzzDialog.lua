-- 旋转指针 活动主界面
acXzzzDialog=commonDialog:new()

function acXzzzDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    nc.drawNum = 1

    nc.pointerAngle={20, 40, 60} -- 几个指针初始的角度
    nc.pointerTb = {} -- 指针tb

    G_ap("public/acBsky/acBsky")
    G_ap("public/acXzzz/acXzzzImages")
    G_ap("public/acXzzz/acXzzzEff")
    G_ap("public/acXzzz/acXzzzBatchImg")


    return nc
end

function acXzzzDialog:dispose()
    G_rp("public/acBsky/acBsky")
    G_rp("public/acXzzz/acXzzzImages")
    G_rp("public/acXzzz/acXzzzEff")
    G_rp("public/acXzzz/acXzzzBatchImg")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acXzzzDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local function refreshFunc()
        self:initContent()
    end
    acXzzzVoApi:refrshData(refreshFunc)
end

function acXzzzDialog:initContent()
    -- 背景
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acXzzz/ac_xzzz_bkg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})

    local function showImgSD()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local showImage = acXzzzVoApi:getAcCfg("showImage") or "i5"
        acXzzzVoApi:showImageSD(self.layerNum+1, showImage)
    end
    local img = "ac_xzzz_roleImg.png"
    local appear = acXzzzVoApi:getAcVo().appear
    if appear > 1 then
        img = "ac_xzzz_roleImg_v"..appear..".png"
    end
    G_addSp(bkg, ccp(0, G_getH(bkg)+10), img, {anchorCcp=ccp(0, 1), childNum=1, callFun=showImgSD, touchNum=3, layerNum=self.layerNum})

    self.drawProp = acXzzzVoApi:getDrawPropInfo()

    -- 活动时间
    local timeLbY = G_SH-100
    local timeStr = acXzzzVoApi:getTimeStr()
    G_addLb(self.bgLayer, ccp(G_SW/2, timeLbY), timeStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})

    -- i
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, timeLbY), 6, "ac_xzzz_info",{touchNum=6, childNum=3, paramTb={{}, {acXzzzVoApi:getAcCfg("buyLimit")}, {}, {}, {}, {acXzzzVoApi:getAcCfg("gem")}}})

    -- 道具购买部分
    self:addTopContent()

    -- 抽奖奖励展示区域
    self:addDrawCost()

    self:addTurntable()
end

function acXzzzDialog:addTopContent()
    if self.topBg then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end
    self.topBg = CCLayer:create()
    self.topBg:setAnchorPoint(ccp(0,0))
    self.topBg:setPosition(0, G_SH-260)
    self.bgLayer:addChild(self.topBg, 2)
    
    local rightW = 100
    local drawItemBg = G_addScale9Sp(self.topBg, ccp(G_SW/2, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 180), {anchorCcp=ccp(0.5, 0), opacity=0})

    -- 一行描述
    G_addWrapLb(drawItemBg, ccp(260, 80), getlocal("ac_xzzz_lb_topDesc"), G_getLS(20, 18), 245, {anchorCcp=ccp(0, 0.5),lbType="left",fColor=ccc3(101,227,255)})

    -- -- 抽奖道具图标片
    -- local iconSize = 70
    -- local itemIcon, scale=G_getItemIcon(self.drawProp,iconSize,true,self.layerNum)
    -- itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    -- itemIcon:setAnchorPoint(ccp(0.5, 1))
    -- itemIcon:setPosition(ccp(70, 90))
    -- drawItemBg:addChild(itemIcon,1)

    -- local numLb = G_addLb(itemIcon, ccp(G_getW(itemIcon)-5, 5), getlocal("fireLand_bloodNum", {self.drawProp.num}), G_getLS(20,18), {anchorCcp=ccp(1,0), childNum=2})
    -- numLb:setScale(1/scale)

    -- -- 购买上限描述
    -- local buyLimit = acXzzzVoApi:getAcCfg("buyLimit")
    -- local curBuyNum = acXzzzVoApi:getCurBuyNum()
    -- local buyDescLb = G_addWrapLb(drawItemBg, ccp(itemIcon:getPositionX()+iconSize/2+10, itemIcon:getPositionY()-5), getlocal("ac_xzzz_lb_getDesc", {math.max(0, buyLimit - curBuyNum)}), G_getLS(20, 18), 390, {anchorCcp=ccp(0, 1),lbType="left",fColor=G_ColorGreen})
    
    -- 价格
    self.propPrice = acXzzzVoApi:getAcCfg("gem") -- 道具单价

    -- 团结礼包跳转
    if base.tjlb == 0 then -- 团结礼包开关没开
        do return end
    end
    local function jumpFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        G_closeAllCommonDialog()
        mainUiQuickBtn:showDailyHappy("tjlb")
    end
    local btn_tjlb = G_addBtn(drawItemBg, self.layerNum, ccp(G_getW(drawItemBg)-75, 80), "", "ac_xzzz_iconTjlb.png", "ac_xzzz_iconTjlb.png", jumpFunc, {anchorCcp=ccp(0.5, 0.5)})
    local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb)/2, G_getH(btn_tjlb)/2+15), 9, "ac_xzzz_tjlbEff", {anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1})
    G_addLb(btn_tjlb, ccp(G_getW(btn_tjlb)/2, -15), getlocal("activity_tjlb_title"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 1),childNum=3})

    require"luascript/script/game/gamemodel/activity/acTjlbVoApi"
    local hasR = acTjlbVoApi:checkHasReward()
    self.tjlbRedSp = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb)-10, G_getH(btn_tjlb)-10), "newNumBg.png",{scale=1, anchorCcp=ccp(0.5, 0.5)})
    self.tjlbRedSp:setVisible(hasR)
end

-- 批量购买弹板
function acXzzzDialog:showBatchPurchaseSD(maxBuyNum, item, eachCost, costItem, iconScale, confirmCallFun)
    local function selectCallBack(selectNum)
        local totalCost = selectNum*eachCost
        confirmCallFun(selectNum, totalCost)
    end

    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 450
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = selectCallBack
    params.dataTb.item = item
    params.dataTb.btn = { pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxBuyNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = { pic = "IconGold.png", num = eachCost, scale = iconScale}
    G_showSelectNumNewSD(params)
end

-- 各个区域奖励对应的扇形份数
function acXzzzDialog:getAreaInfo()
    local areaTb = {}
    local areaCfg = acXzzzVoApi:getAcCfg("getLimit")
    local areaInfo = acXzzzVoApi:getAreaDrawNumInfo()
    local perCfg = acXzzzVoApi:getAcCfg("rRate")
    local finishAreaCount = 0 -- 已经抽完的奖励所占据轮盘上的扇形总份数
    local unfinishArea1 = {} -- 大奖的
    local unfinishArea2 = {} -- 普通奖励的
    for k, v in pairs(areaCfg) do
        if areaInfo[k] >= v then -- 抽完的
            finishAreaCount = finishAreaCount + perCfg[k]
        else
            if acXzzzVoApi:getSuperRFlagByPos(k) == 1 then
                table.insert(unfinishArea1, {idx=k, count=perCfg[k]})
            else
                table.insert(unfinishArea2, {idx=k, count=perCfg[k]})
            end
        end
    end

    if finishAreaCount <= 0 then -- 没有抽完的奖励区域
        for k, v in pairs(perCfg) do
            local isSuper = acXzzzVoApi:getSuperRFlagByPos(k) == 1
            areaTb["pos_"..k] = {idx=k, count=perCfg[k], isSuper=isSuper}
        end
    else
        local leftShapeCount = finishAreaCount
        if leftShapeCount > 0 then
            if #unfinishArea2 <= 0 or #unfinishArea1 <= 0 then -- 剩下的全是大奖 || 剩下的全是普通奖励
                local totalCount = acXzzzVoApi:getTotalShapeCount()
                local aver
                if #unfinishArea2 <= 0 then -- 剩下的全是大奖
                    aver = math.floor(totalCount/(#unfinishArea1))
                    local leftCount = totalCount%(#unfinishArea1)
                    for k, v in pairs(unfinishArea1) do
                        if leftCount > 0 then
                            areaTb["pos_"..(v.idx)] = {idx=v.idx, count=aver+1, isSuper=true}
                            leftCount = leftCount - 1
                        else
                            areaTb["pos_"..(v.idx)] = {idx=v.idx, count=aver, isSuper=true}
                        end
                    end
                elseif #unfinishArea1 <= 0 then -- 剩下的全是普通奖励
                    aver = math.floor(totalCount/(#unfinishArea2))
                    local leftCount = totalCount%(#unfinishArea2)
                    for k, v in pairs(unfinishArea2) do
                        if leftCount > 0 then
                            areaTb["pos_"..(v.idx)] = {idx=v.idx, count=aver+1}
                            leftCount = leftCount - 1
                        else
                            areaTb["pos_"..(v.idx)] = {idx=v.idx, count=aver}
                        end
                    end
                end
            else
                -- 除去大奖剩下的扇形总分数
                local total = acXzzzVoApi:getTotalShapeCount()
                -- 每个大奖扇形加一份
                for k, v in pairs(unfinishArea1) do
                    if leftShapeCount > 0 then
                        areaTb["pos_"..(v.idx)] = {idx=v.idx, count=v.count+1, isSuper=true}
                        leftShapeCount = leftShapeCount - 1
                    else
                        areaTb["pos_"..(v.idx)] = {idx=v.idx, count=v.count, isSuper=true}
                    end

                    total = total - areaTb["pos_"..(v.idx)].count
                end

                -- 每个普通奖励占据的份数变成平均值，多余的份数依序增加
                local commonAreaNum = #unfinishArea2
                local aver = math.floor(total/commonAreaNum)
                local leftNum = total%commonAreaNum

                for k, v in pairs(unfinishArea2) do
                    if leftNum > 0 then
                        areaTb["pos_"..(v.idx)] = {idx=v.idx, count=aver+1}
                        leftNum = leftNum - 1
                    else
                        areaTb["pos_"..(v.idx)] = {idx=v.idx, count=aver}
                    end
                end
            end
        end
    end

    -- 每个区域对应的角度范围
    local beginAngle = 0
    local endAngle = 360
    for k, v in pairs(perCfg) do
        if areaTb["pos_"..k] then
            areaTb["pos_"..k].beginAngle = beginAngle
            beginAngle = beginAngle + areaTb["pos_"..k].count * 3
            areaTb["pos_"..k].endAngle = beginAngle
        end
    end

    return areaTb
end

-- 转盘展示部分
function acXzzzDialog:addTurntable()
    if self.drawLayer then
        self.imgBatchNode= nil
        self.drawLayer:removeFromParentAndCleanup(true)
        self.drawLayer = nil
    end
    self.drawLayer = CCLayer:create()
    self.drawLayer:setAnchorPoint(ccp(0,0))
    self.drawLayer:setPosition(0, G_SH-855)
    self.bgLayer:addChild(self.drawLayer, 2)

    local drawBg = G_addSp(self.drawLayer, ccp(G_SW/2, 0), "ac_xzzz_circleOutside.png", {anchorCcp=ccp(0.5, 0), childNum=1, opacity=0})
    local centrePos = ccp(G_getW(drawBg)/2, G_getH(drawBg)/2)

    -- 扇形图片和线的资源
    self.imgBatchNode = CCSpriteBatchNode:create("public/acXzzz/acXzzzBatchImg.pvr.ccz")
    drawBg:addChild(self.imgBatchNode, 4)

    -- 外圈
    local showCircle = G_addSp(drawBg, centrePos, "ac_xzzz_circleOutside.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    self.showCircle = showCircle
    -- 中圈
    local showCircle1 = G_addSp(drawBg, centrePos, "ac_xzzz_circleMiddle.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    self.showCircle1 = showCircle1
    -- 所有奖励都抽完了
    if acXzzzVoApi:checkAllGot() == true then
        local maskBg = G_addSp(drawBg, centrePos, "ac_xzzz_overBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=10})
        G_addLb(maskBg, getCenterPoint(maskBg), getlocal("ac_xzzz_lb_acFinish"), G_getLS(20, 18), {anchorCcp = ccp(0.5, 0.5),childNum=3})
        do return end
    end

    -- 指针底
    local pointerBg = G_addSp(drawBg, centrePos, "ac_xzzz_pointerBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=10, opacity=0})
    self.pointerBg = pointerBg

    local pointerBg1 = G_addSp(drawBg, centrePos, "ac_xzzz_pointerBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=9})
    self.pointerBg1 = pointerBg1

    -- 刷新指针
    self:refreshPointer()

    -- 每个奖励区域所占的比例
    local iconSize = 70
    local areaTb = self:getAreaInfo()
    local limitNumTb = acXzzzVoApi:getAcCfg("getLimit")
    local areaTotalNum = #limitNumTb
    local rPool = FormatItem(acXzzzVoApi:getAcCfg("pool"), nil, true)

    local areaDrawNum = acXzzzVoApi:getAreaDrawNumInfo() -- 对应区域抽中的奖励次数
    
    -- 扇形摆放的初始角度
    local angle = 0

    for i = 1, areaTotalNum, 1 do
        if areaTb["pos_"..i] then
            local aInfo = areaTb["pos_"..i]
            local angle1 = aInfo.beginAngle
            local angle2 = aInfo.endAngle
            local angleShow = angle1 + (angle2-angle1)/2
            local rIdx = aInfo.idx
            local isSuperR = aInfo.isSuper

            local sectorNum = (angle2-angle1)/3
            -- 拼扇形
            for i = 1, sectorNum, 1 do
                local bgStr = "ac_xzzz_sector2.png"
                if isSuperR == true then
                    bgStr = "ac_xzzz_sector1.png"
                end
                local sectorSp = G_addSp(self.imgBatchNode, centrePos, bgStr, {anchorCcp=ccp(1, 0), chilNum=1})
                sectorSp:setRotation(angle)

                if i == sectorNum then
                    local lineSp = G_addSp(self.imgBatchNode, centrePos, "ac_xzzz_splitLine.png", {anchorCcp=ccp(1, 0.5), childNum=2})
                    lineSp:setRotation(angle+3)
                end

                angle = angle+3 -- 每个扇形是3度
            end


            local startPos = ccp(G_getW(drawBg)-40, G_getH(drawBg)/2)
            local radius = G_getW(drawBg)/2-startPos.x
            local x, y = G_moveXY2(startPos.x, startPos.y, -1*angleShow, radius)
            local iconX = x - (G_getW(drawBg)/2-40)
            if isSuperR ~= true then
                startPos = ccp(G_getW(drawBg)-140, G_getH(drawBg)/2)
                radius = G_getW(drawBg)/2-startPos.x
                x, y = G_moveXY2(startPos.x, startPos.y, -1*angleShow, radius)
                iconX = x - (G_getW(drawBg)/2-140)
            end

            -- 道具展示
            local rInfo = rPool[rIdx]
            -- 大奖
            if rInfo.type == "xzzz" and (rInfo.key == "r1" or rInfo.key == "r2" or rInfo.key == "r3") then
                G_addSp(drawBg, ccp(iconX, y), "ac_xzzz_iconBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=11, tag=idx})

                local idx = tonumber(string.sub(rInfo.key, 2, 2))
                local chooseR = acXzzzVoApi:getChooseRewardByPos(idx)
                local curDrawNum = acXzzzVoApi:getLotteryNum() -- 当前抽奖的次数

                local function showChoose(a, b, tag) -- 选择奖励的弹板
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local function selectCallBack()
                        if G_checkCanRrefreshAfterRequest(self) == true then
                            -- 刷新转盘
                            self:addTurntable()
                        end
                    end

                    acXzzzVoApi:showSelectRSD(self.layerNum+1, tag, selectCallBack)
                end

                if chooseR then
                    local icon, iconScale = G_getItemIcon(chooseR, iconSize, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
                    icon:setAnchorPoint(ccp(0.5,0.5))
                    icon:setPosition(ccp(iconX, y))
                    icon:setTouchPriority(-(self.layerNum-1)*20-3)
                    drawBg:addChild(icon, 12)
    
                    if rInfo.type=="p" then
                        G_showPropDetail2(chooseR.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                    end
    
                    G_addLb(icon, ccp(G_getW(icon)-5, 5), "x"..chooseR.num, G_getLS(20,18), {anchorCcp=ccp(1, 0), scale=1/iconScale})

                    -- 库存展示
                    local leftShowY = y-iconSize/2
                    G_addSp(drawBg, ccp(iconX, leftShowY), "ac_xzzz_leftIcon.png", {anchorCcp=ccp(1, 0.5), childNum=8})
                    G_addLb(drawBg, ccp(iconX+5, leftShowY), " "..(math.max(0, limitNumTb[i]-areaDrawNum[i])), G_getLS(18,16), {anchorCcp=ccp(0, 0.5), childNum=8, fColor=G_ColorGreenNew})

                    if curDrawNum > 0 then -- 抽过奖励的话就不能更改了
                    else
                        G_addSp(drawBg, ccp(iconX, y), "ac_xzzz_btnAdd.png", {layerNum=self.layerNum, touchNum=6, callFun=showChoose, anchorCcp=ccp(0.5, 0.5), tag=idx, childNum=7, opacity = 0})
                    end
                else -- 没选奖励呢
                    G_addSp(drawBg, ccp(iconX, y), "ac_xzzz_btnAdd.png", {layerNum=self.layerNum, touchNum=6, callFun=showChoose, anchorCcp=ccp(0.5, 0.5), tag=idx, childNum=12})
                end
            else
                if isSuperR == true then
                    G_addSp(drawBg, ccp(iconX, y), "ac_xzzz_iconBg.png", {anchorCcp=ccp(0.5, 0.5), tag=idx, childNum=11})
                end

                local icon, iconScale = G_getItemIcon(rInfo, iconSize, true, self.layerNum,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,1)
		        icon:setAnchorPoint(ccp(0.5,0.5))
		        icon:setPosition(ccp(iconX, y))
		        icon:setTouchPriority(-(self.layerNum-1)*20-3)
                local zorder = 7
                if isSuperR == true then
                    zorder = 12
                end
		        drawBg:addChild(icon, zorder)

                if rInfo.type=="p" then
                    G_showPropDetail2(rInfo.key,icon, nil, nil, self.layerNum, nil, -326, nil, -(self.layerNum - 1) * 20 - 4)
                end

                G_addLb(icon, ccp(G_getW(icon)-5, 5), "x"..rInfo.num, G_getLS(20,18), {anchorCcp=ccp(1, 0), scale=1/iconScale})

                -- 库存展示
                local leftShowY = y-iconSize/2-5
                G_addSp(drawBg, ccp(iconX, leftShowY), "ac_xzzz_leftIcon.png", {anchorCcp=ccp(1, 0.5), childNum=8})
                G_addLb(drawBg, ccp(iconX+5, leftShowY), " "..(math.max(0, limitNumTb[i]-areaDrawNum[i])), G_getLS(18,16), {anchorCcp=ccp(0, 0.5), childNum=8, fColor=G_ColorGreenNew})
            end
        end
    end
end

function acXzzzDialog:refreshPointer()
    local maxDrawNum = acXzzzVoApi:getAcCfg("drawNums")
    -- 指针
    for i = 1, maxDrawNum, 1 do
        if self.drawNum >= i then
            local pointerSp = G_addSp(self.pointerBg, ccp(G_getW(self.pointerBg)/2, G_getH(self.pointerBg)/2), "ac_xzzz_pointer.png", {anchorCcp=ccp(0.9, 0.5), childNum=1})
            if self.pointerAngle[i] then
                pointerSp:setRotation(self.pointerAngle[i])
            end
            self.pointerTb[i] = pointerSp
        else
            if self.pointerTb[i] then
                self.pointerTb[i]:removeFromParentAndCleanup(true)
                self.pointerTb[i] = nil
            end
        end
    end
end

-- 抽奖按钮
function acXzzzDialog:addDrawCost()
    if self.botBg then
        self.botBg:removeFromParentAndCleanup(true)
        self.botBg = nil
    end
    self.botBg = CCLayer:create()
    self.botBg:setAnchorPoint(ccp(0,0))
    self.botBg:setPosition(0, G_SH-960)
    self.bgLayer:addChild(self.botBg, 2)
    
    local bottomFrame = G_addScale9Sp(self.botBg, ccp(10, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 145), {anchorCcp=ccp(0, 0), opacity=0})
    local ownPNum = acXzzzVoApi:getPropNum()
    -- 抽奖按钮
    local drawBtnY = 0
    local function drawFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local ownPNum = acXzzzVoApi:getPropNum()
        -- 道具不够
        if ownPNum < self.drawNum then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.drawProp.name}))
            do return end
        end

        -- 没选大奖
        local chooseAll = acXzzzVoApi:checkAllChoose()
        if chooseAll == false then
            G_showTipsDialog(getlocal("lldj_superGift_tip"))
            do return end
        end

        -- 当前剩余的没抽中的奖励数量
        local leftRewardNum = acXzzzVoApi:getLeftRNum()
        if leftRewardNum < self.drawNum then
            G_showTipsDialog(getlocal("ac_xzzz_lb_morePointer"))
            do return end
        end

        -- 抽奖
        local oldAreaInfo = self:getAreaInfo()

        local function drawCallBack(retData)
            local newAreaInfo = self:getAreaInfo()
            if #oldAreaInfo ~= #newAreaInfo then -- 刷新转盘
                self:addTurntable()
            end

            -- 播放抽奖动画（指针和转盘）
            self:playDrawEff(retData)

        end

        local function drawFunc()
            acXzzzVoApi:draw(self.drawNum, drawCallBack)
        end

        local drawNum = acXzzzVoApi:getLotteryNum()
        if drawNum <= 0 then
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),drawFunc,getlocal("dialog_title_prompt"),getlocal("ac_xzzz_lb_selConfirm"),nil,self.layerNum+1)
        else
            drawFunc()
        end
    end
    local drawBtn, drawMenu = G_addBtn(bottomFrame, self.layerNum, ccp(G_getW(bottomFrame)/2, drawBtnY), getlocal("ac_xzzz_lb_btnDraw"), "newUI_btn8.png", "newUI_btn8.png", drawFunc, {anchorCcp=ccp(0.5, 0), scale=0.8, lbTag=111, childNum=1})
    local btnLb = tolua.cast(drawBtn:getChildByTag(111),"CCLabelTTF")
    btnLb:setScale(1/0.8)

    -- 消耗道具数量
    local iconY = drawBtnY + G_getH(drawBtn)/2*0.8
    local numOwnBg = G_addSp(bottomFrame, ccp(15, iconY), "newUI_bkg14.png", {anchorCcp=ccp(0, 0.5), childNum=1})
    local icon = G_getItemIcon(self.drawProp, 40, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(ccp(0, G_getH(numOwnBg)/2))
    icon:setTouchPriority(-(self.layerNum-1)*20-6)
    numOwnBg:addChild(icon, 1)

    -- local costNum = G_addLb(numOwnBg, ccp(G_getW(numOwnBg)*0.5, icon:getPositionY()), getlocal("ac_redbagback_lb3", {ownPNum, self.drawNum}), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
    local costNum = G_addLb(numOwnBg, ccp(G_getW(numOwnBg)*0.5, icon:getPositionY()), ownPNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
    if ownPNum < self.drawNum then
        costNum:setColor(G_ColorRed)
    end

    -- 加号
    local function addCostBtn(parent, btnPos)
        local function buyItemFunc(tag, obj)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local ownGemNum = playerVoApi:getGems()

            -- 批量购买弹板
            local buyLimit = acXzzzVoApi:getAcCfg("buyLimit")
            local leftBuyNum = buyLimit - acXzzzVoApi:getCurBuyNum()
            local maxBuyNum = math.min(leftBuyNum, math.floor(ownGemNum/self.propPrice))

            if leftBuyNum <= 0 then
                G_showTipsDialog(getlocal("ac_xzzz_lb_getLimit", {self.drawProp.name}))
                do return end
            end

            -- 钻石不够买一个的
            if self.propPrice > ownGemNum then
                G_showTipsDialog(getlocal("ac_xzzz_lb_gemNotEnough", {self.propPrice}))
                do return end
            end

            local function exchangeItem(num)
                local totalCost = self.propPrice*num
                local function reqCallFunc()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self:addTopContent() -- 刷新顶部购买信息
                        self:addDrawCost()
                    end
                
                end
                -- 确认购买
                local function confirmBuy()
                    acXzzzVoApi:buyProp(num, reqCallFunc)
                end
                -- 确认提示
                G_checkGem(totalCost,getlocal("acYcy_buyGiftPrompt",{totalCost, self.drawProp.num*num, self.drawProp.name}),self.layerNum,confirmBuy)
            end
            
            self:showBatchPurchaseSD(maxBuyNum, self.drawProp, self.propPrice, nil, 1, exchangeItem)
        end
        local buyBtn = G_addBtn(parent, self.layerNum, btnPos, "", "newUI_plusBtn.png", "newUI_plusBtn.png", buyItemFunc, {anchorCcp=ccp(0.5, 0.5), scale=1})
    end
    addCostBtn(numOwnBg, ccp(G_getW(numOwnBg)+5, G_getH(numOwnBg)/2))

    -- 选择指针数量
    local selNumY = iconY + 45
    local numBg = G_addSp(bottomFrame, ccp(G_SW/2, selNumY), "ac_xzzz_numBg.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local selNumLb = G_addLb(numBg, getCenterPoint(numBg), self.drawNum, 20, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    local lbSel = G_addLb(bottomFrame, ccp(numBg:getPositionX()-85, selNumY), getlocal("ac_xzzz_lb_pointerNum"), G_getLS(20,18), {anchorCcp=ccp(1,0.5)})

    local function changePNum(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local curDrawNum = self.drawNum

        if tag == 1 then -- 减少指针
            local newNum = curDrawNum - 1
            if newNum < 1 then
            else
                self.drawNum = newNum
            end

        elseif tag == 2 then -- 增加指针
            local newNum = curDrawNum + 1
            if newNum > acXzzzVoApi:getAcCfg("drawNums") then
            else
                self.drawNum = newNum
            end
        end
        selNumLb:setString(self.drawNum)

        local ownPNum = acXzzzVoApi:getPropNum()
        -- costNum:setString(getlocal("ac_redbagback_lb3", {ownPNum, self.drawNum}))

        costNum:setString(ownPNum)
        if ownPNum < self.drawNum then
            costNum:setColor(G_ColorRed)
        else
            costNum:setColor(G_ColorWhite)
        end

        self:addTurntable()
    end
    local btnMin = G_addBtn(bottomFrame, self.layerNum, ccp(numBg:getPositionX()-40, selNumY), "", "newUI_minBtn.png", "newUI_minBtn.png", changePNum, {anchorCcp=ccp(1, 0.5), tag=1})
    local btnPlus = G_addBtn(bottomFrame, self.layerNum, ccp(numBg:getPositionX()+40, selNumY), "", "newUI_plusBtn.png", "newUI_plusBtn.png", changePNum, {anchorCcp=ccp(0, 0.5), tag=2})

end

function acXzzzDialog:playDrawEff(retSData)
    -- 抽奖指针停留的角度
    local angleInfo = {}
    local areaTb = self:getAreaInfo()
    local pointerCount = 0
    local turnAngleTb = {}

    local getSuperTb = {}

    if retSData and retSData.ids then
        -- if areaTb["pos_"..i] then
        --     local aInfo = areaTb["pos_"..i]

        -- end
        local idList = {} -- 某个区域上一共抽中了几次奖励
        for k, v in pairs(retSData.ids) do
            if idList["p"..v] == nil then
                idList["p"..v] = 1
            else
                idList["p"..v] = idList["p"..v] + 1
            end

            if acXzzzVoApi:getSuperRFlagByPos(v) == 1 then
                -- 获得的是什么大奖
                local spR = acXzzzVoApi:getShowReward(v)
                table.insert(getSuperTb, spR)
            end
        end

        for k, v in pairs(idList) do
            local pointerNum = v
            local areaIndex = tonumber(string.sub(k, 2))
            if areaTb["pos_"..areaIndex] then
                local aInfo = areaTb["pos_"..areaIndex]
                local angle1 = aInfo.beginAngle
                local angle2 = aInfo.endAngle
                local eachPer = (angle2 - angle1)/(pointerNum+1)
                for i = 1, pointerNum, 1 do
                    table.insert(turnAngleTb, angle1+i*eachPer)
                    pointerCount = pointerCount + 1
                end
            end
        end
    end
    -- 指针旋转的动画
    for i = 1, pointerCount, 1 do
        if self.pointerTb[i] and turnAngleTb[i] then

            local beginRotation = self.pointerAngle[i] -- 初始角度
            local firstRotation = 360
            local secondRotation = 360+turnAngleTb[i]
            if beginRotation < 180 then
                firstRotation = 180
                secondRotation = 540+turnAngleTb[i]
            end

            --指针旋转的速度
            local rotateSpeed = 3/(math.abs(firstRotation-beginRotation)+secondRotation)

            self.pointerTb[i]:runAction(G_getActionSequence({CCRotateTo:create(rotateSpeed*math.abs(firstRotation-beginRotation), firstRotation), CCRotateBy:create(rotateSpeed*secondRotation, secondRotation)}))
            self.pointerAngle[i] = turnAngleTb[i]
        end
    end

    if self.showCircle then
        self.showCircle:runAction(G_getActionSequence({CCRotateBy:create(3, -720)}))
    end

    local lightSp, glow1, glow2, maskBg
    local function rotateEnd(jumpEff)

        if retSData.reward then
            FormatItem2(retSData.reward, false, true)
        end

        if lightSp then
            lightSp:stopAllActions()
            lightSp:removeFromParentAndCleanup(true)
            lightSp = nil
        end

        if glow1 then
            glow1:stopAllActions()
            glow1:removeFromParentAndCleanup(true)
            glow1 = nil
        end

        if glow2 then
            glow2:stopAllActions()
            glow2:removeFromParentAndCleanup(true)
            glow2 = nil
        end

        if maskBg then
            maskBg:removeFromParentAndCleanup(true)
            maskBg = nil
        end

        if SizeOfTable(getSuperTb) > 0 then
            self:showRewardTips(getSuperTb)
        end

        -- local fadeSp
        local function refreshTurnable()

            -- if fadeSp then
            --     fadeSp:removeFromParentAndCleanup(true)
            --     fadeSp = nil
            -- end

            if self.pointerBg1 then
                self.pointerBg1:stopAllActions()
            end
            -- 刷新数据
            acXzzzVoApi:updateData(retSData)
            -- 刷新道具信息
            self:addDrawCost()
            -- 刷新转盘信息
            self:addTurntable()
            
        end
        refreshTurnable()
        -- if jumpEff == true or SizeOfTable(getSuperTb) <= 0 then
        --     refreshTurnable()
        -- else
        --     fadeSp = G_addSp(self.pointerBg, getCenterPoint(self.pointerBg), "ac_xzzz_glow2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, opacity=0, tag=115})
        --     fadeSp:runAction(G_getActionSequence({CCFadeTo:create(1/6, 255), CCFadeTo:create(1/3, 0), CCFadeTo:create(1/6, 255), CCFadeTo:create(1/3, 0), CCFadeTo:create(1/6, 255), CCFadeTo:create(1/3, 0), CCFadeTo:create(1/6, 255), CCFadeTo:create(1/3, 0), CCCallFunc:create(refreshTurnable)}))
        -- end
    end

    if self.showCircle1 then
        self.showCircle1:runAction(G_getActionSequence({CCRotateBy:create(3, -720), CCCallFunc:create(rotateEnd)}))
    end

    if self.pointerBg1 then
        self.pointerBg1:runAction(G_getActionSequence({CCRotateBy:create(3, -720)}))
    end

    if self.pointerBg then
        if self.pointerBg:getChildByTag(111) then -- 光效
            lightSp = self.pointerBg:getChildByTag(111)
        else
            lightSp = G_addOneEff(self.pointerBg, getCenterPoint(self.pointerBg), 9, "ac_xzzz_roundEff", {childNum=4, anchorCcp=ccp(0.5, 0.5),delay=0.1,startIdx=0,blendInfo={GL_SRC_ALPHA, GL_ONE},scale=1, tag=111})
        end
        
        if self.pointerBg:getChildByTag(112) then -- glow1
            glow1 = self.pointerBg:getChildByTag(112)
        else
            glow1 = G_addSp(self.pointerBg, getCenterPoint(self.pointerBg), "ac_xzzz_glow1.png", {anchorCcp=ccp(0.5, 0.5), childNum=2, tag=112})
            glow1:runAction(G_getActionSequence({CCRotateBy:create(3, 720)}))
            glow1:runAction(G_getActionSequence({CCDelayTime:create(2.5), CCFadeOut:create(0.5)}))
        end

        if self.pointerBg:getChildByTag(113) then -- glow2
            glow2 = self.pointerBg:getChildByTag(113)
        else
            glow2 = G_addSp(self.pointerBg, getCenterPoint(self.pointerBg), "ac_xzzz_glow2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, tag=113, opacity=0})
            glow2:runAction(G_getActionSequence({CCFadeTo:create(0.5, 255*0.5), CCFadeTo:create(0.5, 0), CCFadeTo:create(0.5, 0.5*255), CCFadeTo:create(0.5, 0), CCFadeTo:create(0.5, 0.5*255), CCFadeTo:create(0.5, 0)}))
        end
        
        if self.pointerBg:getChildByTag(114) then
            maskBg = self.pointerBg:getChildByTag(114)
        else
            local function touchMask()
                rotateEnd(true)
            end
            maskBg = G_addScale9Sp(self.pointerBg, ccp(G_SW/2, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 960), {anchorCcp=ccp(0.5, 0.5), opacity=0, layerNum=self.layerNum, touchNum=5, callFun=touchMask, tag=114})
        end
    end
end

-- 获得奖励提示
function acXzzzDialog:showRewardTips(rData)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)

    -- local lbTb = {}

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        -- FormatItem2(rData, true, false)
    end
    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=5, layerNum=self.layerNum, callFun=bgTouch})

    local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-25
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    local titleLabel = G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})


    local rNum = SizeOfTable(rData)
    local iconW=100
    local iconBeginY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
    local eachLineNum = 5
    local interVertical = 10

    for k, v in pairs(rData) do
        local showIcon, iconScale = G_getItemIcon(v, iconW, true, self.layerNum)
        showIcon:setAnchorPoint(ccp(0.5, 0.5))
        local iconX = sxIcon+(k-1)*(iconW+iconInterval)
        local iconY = iconBeginY
        if rNum > 5 then
            local numRemainder = k%eachLineNum
            local numQuotient = math.ceil(k/eachLineNum)
            if numRemainder == 0 then
                numRemainder = 5
            end
            iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
            iconY = iconBeginY - (numQuotient - 1) * (interVertical+iconW)
        end
        showIcon:setPosition(ccp(iconX, iconY))
        showIcon:setTouchPriority(-(self.layerNum-1)*20-6)
        rBg:addChild(showIcon, 1)

        local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..v.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
        -- numLb:setVisible(false)
        -- table.insert(lbTb, numLb)
    end
    local tipsLb = G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
    -- tipsLb:setVisible(false)
    -- table.insert(lbTb, numLb)

    rBg:setScale(0)
    rBg:runAction(G_getActionSequence({CCScaleTo:create(0.3, 1)}))
end

function acXzzzDialog:tick()
    local vo = acXzzzVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end

function acXzzzDialog:updateUI(stayPos, oilFlyBeginPos, needMove)
    local acVo = acXzzzVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then

    end
end
-- 芯片录入
acXplrDialog=commonDialog:new()

function acXplrDialog:new()
    local nc={
    }

    setmetatable(nc,self)
    nc.verStr = ""
    self.__index=self
    G_ap("public/acBsky/acBsky")
    G_ap("public/acXplr/acXplrImages")
    G_ap("public/acXplr/acXplrEffV1")
    G_ap("boatImage/newUI2/newUI_iconFlicker")
    G_ap("public/acLzjs/acLzjsImages")


    return nc
end


function acXplrDialog:dispose()
    G_rj("public/acXplr/ac_xplr_banner"..self.verStr..".jpg")
    G_rj("public/acXplr/ac_xplr_mainBg"..self.verStr..".jpg")
    G_rj("public/ac_newBkg.jpg")
    G_rp("public/acBsky/acBsky")
    G_rp("public/acXplr/acXplrImages")
    G_rp("public/acXplr/acXplrEffV1")
    G_rp("boatImage/newUI2/newUI_iconFlicker")
    G_rp("public/acLzjs/acLzjsImages")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

end

function acXplrDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.appear = 1

    local function refreshFunc()
        self:initContent()
    end
    -- refreshFunc()
    acXplrVoApi:requestInitData(refreshFunc)
end

function acXplrDialog:initContent()
    local vo = acXplrVoApi:getAcVo()
    if vo and vo.appear then
        self.appear = vo.appear
        self.acCfg = vo.acCfg
    end

    if self.appear > 1 then
        self.verStr = "_v"..self.appear
    end
    
    self.costProp = acXplrVoApi:getCostProp()

    -- banner
    local bannerSp = G_addSp_noPlist(self.bgLayer, "public/acXplr/ac_xplr_banner"..self.verStr..".jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=1})
    self.bannerSp = bannerSp
    -- 时间、i
    local timeBg = G_addSp(bannerSp, ccp(G_getW(bannerSp)/2, G_getH(bannerSp)), "ac_xplr_timeBg.png", {noTouch=true,anchorCcp=ccp(0.5, 1)})

    local timeStr = activityVoApi:getActivityTimeStr(vo.st,vo.et)
    local timeLabel = G_addLb(timeBg, getCenterPoint(timeBg), getlocal("activity_timeLabel")..": "..timeStr,20,{anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addInfoBtn(timeBg, self.layerNum, ccp(G_getW(timeBg) - 35, timeLabel:getPositionY()), 3, "ac_xplr_info",{touchNum=4, childNum=2, paramTb={{}, {}}, scale=0.8})

    -- 累计充值数量
    local bannerDescBg = G_addSp(bannerSp, ccp(G_getW(bannerSp)/2, G_getH(bannerSp)-50), "ac_xplr_bannerLbBg.png", {noTouch=true,anchorCcp=ccp(0.5, 1)})
    local rechargeNum = acXplrVoApi:getTotalChargeNum()
    self.rechargeNum = rechargeNum
    local descStr = getlocal("acXwlk_chargeNum", {rechargeNum})
    local bannerDescLb = G_addLb(bannerDescBg, getCenterPoint(bannerDescBg), descStr,G_getLS(18, 16),{anchorCcp=ccp(0.5,0.5), childNum=2})
    G_addSp(bannerDescBg, ccp(bannerDescLb:getPositionX()+G_getW(bannerDescLb)/2+3, bannerDescLb:getPositionY()), "IconGold.png", {anchorCcp=ccp(0, 0.5), childNum=2})
    -- 描述
    local acDescLb = G_addWrapLb(bannerSp, ccp(G_SW/2, -25), getlocal("ac_xplr_lbDesc", {acXplrVoApi:getAcCfg("addLimit")}), G_getLS(18, 16), 470, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
    acDescLb:setColor(ccc3(227, 191, 108))

    -- 充值进度和宝箱进度条
    self:refreshTopInfo()

    -- banner下面的三个按钮
    local btnX = 42
    local btnShowInfo = {
        {"adj_icon_order.png", ccp(btnX, -15)}, -- 芯片商店跳转
        {"adj_icon_rewardPreview.png", ccp(btnX, -93)}, -- 奖励预览
        {"adj_icon_record.png", ccp(G_SW-btnX, -15)}, -- 抽奖记录
    }
    local function btnTouch(tag, object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        
        if tag == 1 then
            if mechaGameVoApi:checkOpen(true) == true then
                local function showDialog()
                    mechaGameVoApi:showShopDialog(self.layerNum+1)
                end
                mechaGameVoApi:requestInit(showDialog, 1)
            end
        elseif tag == 2 then
            local rCfg = self.acCfg["chippool"]
            local ptb = {}
            ptb.okBtnStr = getlocal("confirm")
            ptb.okFunc = function () end
            G_showReward5(self.layerNum+1, CCSizeMake(540, 532),nil,rCfg,getlocal("ac_jjhd_award"), 4, ptb)
        elseif tag == 3 then
            local function reqCallback(log)
                local function showSD()
                    local report = {}
                    if #log > 0 then
                        for k, v in pairs(log) do
                            local temp = {v[4], v[1], v[2], v[3]}
    
                            table.insert(report, temp)
                        end
                    end
                    local titleStr = nil
                    G_showRewardLog(self.layerNum+1, report, -1, titleStr)
                end
                mechaVoApi:requestInitData(showSD,true)
            end
            acXplrVoApi:getLog(reqCallback)
        end
    end
    for i = 1, #btnShowInfo, 1 do
        local btnPic = btnShowInfo[i][1]
        local btnPos = btnShowInfo[i][2]
        G_addBtn(bannerSp, self.layerNum, btnPos, nil, btnPic, btnPic, btnTouch, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=4, tag=i})
    end

    -- 内容背景
    self.contentBg = G_addSp_noPlist(self.bgLayer, "public/acXplr/ac_xplr_mainBg"..self.verStr..".jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})

    -- 抽奖按钮
    self:refreshBtnContent()

    -- 线
    G_addSp(self.contentBg, ccp(293, G_getH(self.contentBg)-538), "ac_xplr_line.png", {anchorCcp=ccp(1, 1), childNum=1})
    -- 选择展示部分
    self:refeshChooseNode()
    
    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2, 0),{anchorCcp=ccp(0.5,0), childNum=0})
end

function acXplrDialog:refeshChooseNode()
    if self.chooseNode and tolua.cast(self.chooseNode, "CCNode") then
        self.chooseNode:removeFromParentAndCleanup(true)
        self.chooseNode = nil
    end

    local chooseNode = CCNode:create()
    chooseNode:setAnchorPoint(ccp(0.5, 0.5))
    chooseNode:setPosition(ccp(169, G_getH(self.contentBg)-605))
    self.contentBg:addChild(chooseNode, 2)
    self.chooseNode = chooseNode

    local function showSelect()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local isUnlock, gotRFlag = acXplrVoApi:checkPriUnlock(4)
    
        if isUnlock == true then -- 特权解锁了
            local function selCallBack()
                self:refeshChooseNode()
            end
            acXplrVoApi:showSelectRSD(self.layerNum+1, selCallBack)
        elseif gotRFlag == 1 then
            G_showTipsDialog(getlocal("ac_mrthlb_lb6"))
        else -- 选择界面
            G_showTipsDialog(getlocal("ac_xplr_canNotSel"))
        end
    end
    local iconTouch = G_addSp(self.chooseNode, ccp(0, 0), "ac_xplr_question.png", {anchorCcp=ccp(0.5, 0.5), childNum=1, layerNum=self.layerNum, touchNum=4, callFun=showSelect, opacity=255})
    
    local vo = acXplrVoApi:getAcVo()
    local needScale
    if vo and vo.chooseIdx then
        iconTouch:setOpacity(0)

        local iconStr = mechaVoApi:getCpuPic(vo.chooseIdx)
        local itemIcon = G_addSp(iconTouch, getCenterPoint(iconTouch), iconStr, {anchorCcp=ccp(0.5, 0.5), childNum=1, noTouch=true})
        itemIcon:setScale(100/G_getW(itemIcon))
    end

    if acXplrVoApi:checkPriUnlock(4) == true and (vo.chooseIdx == nil or vo.chooseIdx == 0) then
        local glowSp = G_addSp(iconTouch, ccp(G_getW(iconTouch)/2, G_getH(iconTouch)/2), "ac_xplr_questionGlow.png", {anchorCcp=ccp(0.5, 0.5), childNum=-1, noTouch=true, opacity=255*0.3})
        glowSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeTo:create(1, 255), CCFadeTo:create(1, 255*0.3)})))
    end
end

-- 抽奖按钮
function acXplrDialog:refreshBtnContent()
    if self.bottomBg and tolua.cast(self.bottomBg, "LuaCCScale9Sprite") then
        self.bottomBg:removeFromParentAndCleanup(true)
        self.bottomBg = nil
    end

    local bottomBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 340), {anchorCcp=ccp(0.5, 0), opacity=0, childNum=3})
    self.bottomBg = bottomBg

    local vo = acXplrVoApi:getAcVo()
    local drawProp = acXplrVoApi:getCostProp()
    local gemCostTb = {acXplrVoApi:getAcCfg("price"), acXplrVoApi:getAcCfg("mulPrice")}
    local drawTimesTb = {1, acXplrVoApi:getAcCfg("mul")}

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

        local drawItemOwnNum = acXplrVoApi:getCostPropOwnNum(drawProp.key)
        local drawTimes = drawTimesTb[tag]
        local gemCost = gemCostTb[tag]

        local function drawFunc(gemNum)
            local function reqCallBack(retData)
                if G_checkCanRrefreshAfterRequest(self) == true then
                    self:showDrawEff(tag, retData)

                    self:refreshBtnContent()
                end
            end
            acXplrVoApi:draw(drawTimes, reqCallBack, gemNum)
        end

        if drawItemOwnNum >= drawTimes then -- 道具数量足够
            drawFunc()
        else
            local function okHandler()
                drawFunc(gemCost)
            end
            G_checkGem(gemCost, getlocal("ac_xplr_gemCostTips",{gemCost, drawTimes}),self.layerNum+1,okHandler)
        end
    end

    local btnY = G_is5x(25, 25)
    local ownNum_prop = acXplrVoApi:getCostPropOwnNum(drawProp.key)
    local ownGems = playerVoApi:getGems()

    -- 单次抽奖按钮
    local btnOnce, onceMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 - 135, btnY), getlocal("ac_xplr_btnStr", {drawTimesTb[1]}), "newUI_btn4.png", "newUI_btn4.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=1, ftag=11})

    -- 多次抽奖按钮
    local btnMult, mulMenu = G_addBtn(self.bottomBg, self.layerNum, ccp(G_SW/2 + 135, btnY), getlocal("ac_xplr_btnStr", {drawTimesTb[2]}), "newUI_btn5.png", "newUI_btn5.png", btnHandler, {anchorCcp=ccp(0.5, 0), childNum=2, touchNum=4, tag=2, ftag=11})

    -- 消耗展示
    local iconSize = 40
    local nodeY = 98

    for i = 1, 2, 1 do
        local drawTimes = drawTimesTb[i]
        local nodeW = 0
        local nodeX = i == 1 and onceMenu:getPositionX() or mulMenu:getPositionX()
        local costNode = CCNode:create()
        costNode:setAnchorPoint(ccp(0.5,0.5))
        self.bottomBg:addChild(costNode, 3)

        local costPInfo = {}
        local ownPInfo = {}
        if ownNum_prop >= drawTimes then
            costPInfo[drawProp.type] = {}
            costPInfo[drawProp.type][drawProp.key] = drawTimes

            ownPInfo[drawProp.type] = {}
            ownPInfo[drawProp.type][drawProp.key] = ownNum_prop
        else
            costPInfo["u"] = {gems=gemCostTb[i]}
            ownPInfo["u"] = {gems=ownGems}
        end

        local cFormat = FormatItem(costPInfo)[1]
        local oFormat = FormatItem(ownPInfo)[1]
        local nodeStr = getlocal("ac_qgjz_lb15", {FormatNumber(oFormat.num) , cFormat.num})
        -- local nodeStr = "x"..cFormat.num
        -- 代币图标
        local drawItemIcon = G_getItemIcon(cFormat, iconSize, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
        drawItemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
        drawItemIcon:setAnchorPoint(ccp(0, 0.5))
        drawItemIcon:setPosition(ccp(nodeW, 0))
        costNode:addChild(drawItemIcon, 1)
        nodeW = nodeW + iconSize
        -- 代币拥有数量
        local ownNumLb = G_addLb(costNode, ccp(nodeW, 0), nodeStr, G_getLS(20, 18), {anchorCcp=ccp(0, 0.5), childNum=1})
        nodeW = nodeW + G_getW(ownNumLb)
        costNode:setContentSize(CCSizeMake(nodeW,1))
        costNode:setPosition(ccp(nodeX, nodeY))
        if oFormat.num < cFormat.num then
            ownNumLb:setColor(G_ColorRed)
        end
    end

    -- 抽奖进度条
    local curDrawNum = acXplrVoApi:getTotalDrawNum() -- 当前抽奖次数
    local schCfg = acXplrVoApi:getDrawSchCfg()
    local rLen = #schCfg
    local maxNeedNum = schCfg[rLen].needNum -- 领取所有奖励需要的最大的进度值
    local descStr = ""
    local hasR, canRewardBoxIndex, getBoxIdx = acXplrVoApi:getDrawRFlag()
    local barPer
    if canRewardBoxIndex < rLen then -- 还有能获得的奖励
        local nextIdx = canRewardBoxIndex+1
        local needDrawNum = schCfg[nextIdx].needNum
        descStr = getlocal("ac_xplr_botDesc", {needDrawNum, curDrawNum})

        barPer = curDrawNum/needDrawNum*100
    else
        barPer = 100
    end
    local lbBotDesc = G_addWrapLb(self.bottomBg, ccp(65, 190), descStr, G_getLS(18, 16), 370, {anchorCcp=ccp(0, 0),lbType="left",childNum=3})
    local lbBg = G_addScale9Sp(self.bottomBg, ccp(lbBotDesc:getPositionX()-5, lbBotDesc:getPositionY()-3), "ac_xplr_boxBarLbBg.png", CCRect(9, 13, 2, 2), CCSizeMake(271, G_getLS(26, G_getH(lbBotDesc)+6)), {anchorCcp=ccp(0, 0), childNum=2})

    local barX_bot,barY_bot = 260, lbBg:getPositionY()-10
    local barName1 = "ac_xplr_boxBarBg.png"
    local barName2 = "ac_xplr_boxBar.png"
    AddProgramTimer(self.bottomBg,ccp(barX_bot, barY_bot),11,12,nil,barName1,barName2,13,1,1)
    local proBar = tolua.cast(self.bottomBg:getChildByTag(11),"CCProgressTimer")
    proBar:setPercentage(barPer)

    -- 进度宝箱
    local function boxTouch()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local hasR, canRewardBoxIndex, getBoxIdx = acXplrVoApi:getDrawRFlag()
        if hasR == true then -- 领奖
            local nextIdx = getBoxIdx + 1
            local function reqCallBack()
                self:refreshBtnContent()
            end
            acXplrVoApi:getDrawReward(reqCallBack, nextIdx)
        else -- 展示奖励详情
            local params = {
                layerNum = self.layerNum + 1,
            }
            acXplrVoApi:showRewardDialog(params)
        end
    end
    local btnBox = G_addBtn(self.bottomBg, self.layerNum, ccp(533, barY_bot+20), nil, "ac_xplr_box.png", "ac_xplr_box.png", boxTouch, {anchorCcp=ccp(0.5, 0.5), childNum=3, touchNum=4})
    local hasR, canRewardBoxIndex, getBoxIdx = acXplrVoApi:getDrawRFlag()
    if hasR == true then
        G_addSp(btnBox, ccp(G_getW(btnBox)-23, G_getH(btnBox)-45), "newNumBg.png",{scale=1})
    end
    if getBoxIdx < rLen then
        local nextIdx = getBoxIdx+1
        local nextBoxCfg = acXplrVoApi:getDrawSchCfg(nextIdx)
        local iconBg = G_addSp(btnBox, ccp(G_getW(btnBox)/2, G_getH(btnBox)-35), "ac_xplr_priBubble1.png",{scale=1, anchorCcp=ccp(0.5, 0)})
        local iconStr = FormatItem(nextBoxCfg.r, nil, true)[1].pic
        if nextBoxCfg.privilege > 0 then
            iconStr = "commonPropIcon_xplr_pr"..nextBoxCfg.privilege..".png"
        end
        local showIcon = G_addSp(iconBg, ccp(G_getW(iconBg)/2, G_getH(iconBg)/2+5), iconStr,{scale=0.5, anchorCcp=ccp(0.5, 0.5), childNum=2})

        -- 一个转的圆圈
        G_addOneEff(iconBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 9, "ac_xplr_effCircle", {anchorCcp=ccp(0.5,0.5), scale=1, isblend=false, startIdx=0, childNum=1})
    end
end

-- 展示抽奖动画
function acXplrDialog:showDrawEff(drawType, sData)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)
    local sy = 0

    local function effEnd()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        -- 奖励提示
        if sData.data.xplr.reward then
            -- FormatItem2(sData.data.reward, true, false)

            self:showRewardTips(sData.data.xplr.reward, sData.data.xplr.chip)
        end
    end
    local touchSp = G_addScale9Sp(self.effLayer, ccp(G_SW/2, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-285), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=effEnd})

    local glowPos = ccp(G_SW/2, G_SH-568+sy)
    local boomPos = ccp(G_SW/2, G_SH-555+sy)
    
    local effPic = drawType == 1 and "ac_xplr_effOne" or "ac_xplr_effTen"
    local function showBoom()
        G_addOneEff(self.effLayer, boomPos, 9, "ac_xplr_effBoom", {anchorCcp=ccp(0.5,0.5), scale=1, isblend=false, isOne=true, isRemove=true, startIdx=0, callBack=effEnd, childNum=2})
    end

    local playTb={0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9,0,1,2,3,4,5,6,7,8,9}
    local effSp = G_addOneEff(self.effLayer, glowPos, 30, effPic, {playTb=playTb, anchorCcp=ccp(0.5,0.5), scale=1, isblend=false, isOne=true})
    effSp:runAction(G_getActionSequence({CCFadeIn:create(0.5), CCDelayTime:create(1.5), CCFadeOut:create(0.5), CCCallFunc:create(showBoom)}))
end

-- 获得奖励提示 idTb -- 芯片的唯一id
function acXplrDialog:showRewardTips(rData, idTb)
    if self.effLayer and G_isNull(self.effLayer) == false then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end
    self.effLayer = CCLayer:create()
    self.effLayer:setAnchorPoint(ccp(0,0))
    self.effLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effLayer, 10)

    local function bgTouch()
        if self.effLayer and G_isNull(self.effLayer) == false then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        FormatItem2(rData, true, false)
    end
    local effBg = G_addScale9Sp(self.effLayer, ccp(G_SW/2, G_SH/2), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0.5), childNum=1, opacity=165, touchNum=5, layerNum=self.layerNum, callFun=bgTouch})

    local rBg = G_addSp(effBg, ccp(G_getW(effBg)/2, G_getH(effBg)/2), "ac_bsky_bkg.png", {anchorCcp=ccp(0.5, 0.5), childNum=3})
    local bw=G_getW(rBg)
    local bh=G_getH(rBg)

    local sx=G_SW*0.5
    local sy=bh-25
    G_addOneEff(rBg, ccp(sx,sy), 15, "ac_bsky_titleEff", {delay = 0.08, childNum=1, scale=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
    G_addLb(rBg, ccp(sx,sy), getlocal("ac_bsky_get_title"), G_getLS(32,25), {anchorCcp=ccp(0.5,0.5), isBold=true, childNum=10, fColor=ccc3(255, 252, 223)})

    local rNum = SizeOfTable(rData)
    local iconW=100
    local iconBeginY=bh-150
    local iconInterval=10
    local sxIcon=G_getCenterSx(bw, iconW, rNum, iconInterval)
    local eachLineNum = 5
    local interVertical = 10

    if rNum > 5 then
        iconW = 80
        iconInterval = 30
        iconBeginY=bh-105

        sxIcon=G_getCenterSx(bw, iconW, 5, iconInterval)
    end

    if rNum > 15 then
        local tvY = 45
        local tvH = 260
        local tvSize = CCSizeMake(bw, tvH)
        local lineNum = math.ceil(rNum)/5
        local cellH = iconW+iconInterval
        local function tvCallBack(handler,fn,index,cel)
            if fn=="numberOfCellsInTableView" then
                return lineNum
            elseif fn=="tableCellSizeForIndex" then
                return  CCSizeMake(bw,cellH)
            elseif fn=="tableCellAtIndex" then
                local cell=CCTableViewCell:new()
                cell:autorelease()

                for i = 1, eachLineNum, 1 do
                    local rIndex = index*eachLineNum + i

                    local rInfo = FormatItem(rData[rIndex])[1]
    
                    local uniqueKey = idTb[rIndex]

                    local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
                    showIcon:setAnchorPoint(ccp(0.5, 0.5))
                    local iconY = cellH/2
                    local numRemainder = i%eachLineNum
                    if numRemainder == 0 then
                        numRemainder = 5
                    end
                    local iconX = sxIcon+(numRemainder-1)*(iconW+iconInterval)
                    showIcon:setPosition(ccp(iconX, iconY))
                    showIcon:setTouchPriority(-(self.layerNum-1)*20-7)
            
                    if uniqueKey and uniqueKey ~= 0 then
                        local function showChipsDetail()
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            PlayEffect(audioCfg.mouseClick)
            
                            mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                        end
                        G_addScale9Sp(cell, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=8, layerNum=self.layerNum, callFun=showChipsDetail})
                    end
                    
                    cell:addChild(showIcon, 1)

                    -- 橙色品质的芯片需要加流光
                    local cfg = mechaVoApi:getCardCfg(rInfo.key)
                    if cfg and cfg.quality >= 4 then
                        G_addOneEff(cell, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end
            
                    local numLb=G_addLb(cell, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
                end

                return cell
            elseif fn=="ccTouchBegan" then
                return true
            elseif fn=="ccTouchMoved" then
            elseif fn=="ccTouchEnded" then
            end
        end
        local hd=LuaEventHandler:createHandler(tvCallBack)
        local tv=LuaCCTableView:createWithEventHandler(hd,tvSize,nil)
        tv:setTableViewTouchPriority(-(self.layerNum-1)*20-9)
        tv:setMaxDisToBottomOrTop(100)
        tv:setPosition(0, tvY)
        rBg:addChild(tv, 2)

        G_addScale9Sp(rBg, ccp(0, 0), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(bw, bh), {anchorCcp=ccp(0, 0), childNum=1, opacity=0, touchNum=6, layerNum=self.layerNum})

        -- 防止点穿
        local touchBlockTop=G_addScale9Sp(rBg, ccp(bw/2, tvY+tvSize.height), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 0), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=bgTouch})
        local touchBlockBottom=G_addScale9Sp(rBg, ccp(bw/2, tvY), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(bw, G_SH), {anchorCcp=ccp(0.5, 1), childNum=2, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=bgTouch})
    else

        for k, v in pairs(rData) do
            local rInfo = FormatItem(v)[1]
    
            local uniqueKey = idTb[k]
    
            local showIcon, iconScale = G_getItemIcon(rInfo, iconW, true, self.layerNum)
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
    
            if uniqueKey and uniqueKey ~= 0 then
                local function showChipsDetail()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
    
                    mechaVoApi:showCpuCardSD(self.layerNum+1, self, uniqueKey)
                end
                G_addScale9Sp(rBg, ccp(iconX, iconY), "BlackBg.png",CCRect(2,2,2,2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=2, opacity=0, touchNum=7, layerNum=self.layerNum, callFun=showChipsDetail})
            end
            
            rBg:addChild(showIcon, 1)

            -- 橙色品质的芯片需要加流光
            local cfg = mechaVoApi:getCardCfg(rInfo.key)
            if cfg and cfg.quality >= 4 then
                G_addOneEff(rBg, ccp(showIcon:getPositionX(), showIcon:getPositionY()), 15, "iconFNew_orange", {delay = 0.1, childNum=3, scale=iconW/100, blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
    
            local numLb=G_addLb(rBg, ccp(showIcon:getPositionX()+iconW/2-5, showIcon:getPositionY()-iconW/2+5), "x"..rInfo.num, 20, {anchorCcp=ccp(1, 0), childNum=2})
        end
    
    end

    G_addLb(rBg, ccp(bw/2, -20), getlocal("ac_kxdllj_lb1"), G_getLS(24, 20), {anchorCcp=ccp(0.5, 1)})
end

function acXplrDialog:refreshUI()
    if G_checkCanRrefreshAfterRequest(self) == true then
        local vo = acXplrVoApi:getAcVo()
        local ownPNum = acXplrVoApi:getCostPropOwnNum()

        -- 消耗道具拥有数量
        if G_isNull(self.ownLb) == false then
            self.ownLb:setString("x"..ownPNum)
            if ownPNum <= 0 then
                self.ownLb:setColor(G_ColorRed)
            end
        end

        if (vo.et and vo.et - base.serverTime < 86400) then -- 领奖期
            self.btnPut:setEnabled(false)
        end
    end
end

-- banner上的宝箱进度条和充值进度
function acXplrDialog:refreshTopInfo()
    if self.topLayer then
        self.topLayer:removeFromParentAndCleanup(true)
        self.topLayer = nil
    end
    self.topLayer = CCLayer:create()
    self.topLayer:setAnchorPoint(ccp(0,0))
    self.topLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.topLayer, 2)

    local topBg = G_addScale9Sp(self.topLayer, ccp(G_SW/2, self.bannerSp:getPositionY()), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_getH(self.bannerSp)), {anchorCcp=ccp(0.5, 1), opacity=0})

    -- 宝箱进度条
    local percent = self:getPercentageValue()
        
    local barX,barY = G_SW/2, 29
    local barName1 = "ac_xplr_bannerBarBg.png"
    local barName2 = "ac_xplr_bannerBar.png"
    AddProgramTimer(topBg,ccp(barX,barY),11,12,nil,barName1,barName2,13,1,1)
    local proBar = tolua.cast(topBg:getChildByTag(11),"CCProgressTimer")
    proBar:setPercentage(percent)

    -- 宝箱节点
    self:addScheduleBox(proBar)
end

-- 当前进度百分比
function acXplrDialog:getPercentageValue()
    local boxList = self.acCfg["rankList"]
    local len = SizeOfTable(boxList)
    local maxPoint = boxList[len].pointNeed

	local curPoint= math.min(self.rechargeNum, maxPoint)
	local function gerNexNum(i1)
		if i1<1 then
			return 0
		end
		return boxList[i1].pointNeed
	end

	local function getPer()
		local pW=100/len
		local per=0
		for i=1,len,1 do
			local preNum=gerNexNum(i-1)
			local curNum=gerNexNum(i)
			
			if curPoint>=curNum then
				per=per+pW
			else
				per=per+(curPoint-preNum)/(curNum-preNum)*pW
				return per
			end
		end
		return per
	end
	local percent = getPer()
	return percent
end

-- 进度宝箱
function acXplrDialog:addScheduleBox(parent)
    local boxList = self.acCfg["rankList"]
    local len = SizeOfTable(boxList)
    local maxPoint = boxList[len].pointNeed
    local awardTbSize = len

    local perW = G_getW(parent)/awardTbSize
    local function boxTouch(object, name, tag)
        local boxIndex = tag - 1000
        local rFlag = acXplrVoApi:getBoxRFlag(boxIndex)
        local boxCfg = boxList[boxIndex]

        if rFlag == 0 or rFlag == 2 then
            -- 奖励预览
            local rCfg = boxCfg.r
            local ptb = {}
            ptb.showProNum = true
            ptb.okBtnStr = getlocal("confirm")
            ptb.okFunc = function () end
            G_showReward5(self.layerNum+1, CCSizeMake(540, 300),getlocal("ac_xplr_boxNeedGem", {boxCfg.pointNeed}),rCfg,getlocal("ac_fhjtb_lb_scheduleRewardTitle"), 4, ptb)
            do return end
        end
        
        -- 领奖
        local function getCallBack()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshTopInfo()
                self:refreshBtnContent()
            end
        end
        acXplrVoApi:getRechargeReward(getCallBack, boxIndex)
    end
    local boxY = G_getH(parent)/2
    for i = 1, awardTbSize, 1 do
        local needSchedule = boxList[i].pointNeed -- 目标进度
        local boxX = i * perW
        local rFlag = acXplrVoApi:getBoxRFlag(i)


        local boxPic = "ac_xplr_bannerBox.png" -- 不能领取的
        local arrowPic = (rFlag == 0) and "ac_xplr_arrow0.png" or "ac_xplr_arrow1.png"
        if rFlag == 2 then -- 领过的
            boxPic = "ac_xplr_bannerBox2.png"
        end
        -- 小箭头
        local arrowSp = G_addSp(parent, ccp(boxX, boxY+8), arrowPic, {anchorCcp=ccp(1, 0), childNum=3, noTouch=true})
        -- 宝箱
        local boxSp = G_addSp(parent, ccp(boxX-15, boxY+53), boxPic, {anchorCcp=ccp(0.5, 0.5), childNum=4, tag=1000+i, layerNum=self.layerNum, callFun=boxTouch, touchNum=2})
        -- boxSp:setScale(70/G_getW(boxSp))
        -- 光效
        local boxEffSp = G_addOneEff(parent, ccp(boxSp:getPositionX()+10, boxSp:getPositionY()), 9, "ac_lzjs_iconEff_v1_",{startIdx=0, delay=0.1, anchorCcp=ccp(0.5, 0.5), childNum=4, tag=2000+i, scale=0.9})
        G_setBlendFunc(boxEffSp, GL_SRC_ALPHA, GL_ONE)
        boxEffSp:setVisible(rFlag == 1)

        local numBg = G_addSp(parent, ccp(boxSp:getPositionX()+10, boxY+22), "ac_xplr_boxLbBg.png", {anchorCcp=ccp(0.5, 0), childNum=5})
        local scoreNumLb = G_addWrapLb(numBg, ccp(G_getW(numBg)-5, G_getH(numBg)/2), needSchedule, G_getLS(18, 16), G_SW-10, {anchorCcp=ccp(1, 0.5),lbType="right",childNum=2})
    end
end

function acXplrDialog:updateUI()
    local acVo = acXplrVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then

    end
end

function acXplrDialog:tick()
    local vo = acXplrVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end


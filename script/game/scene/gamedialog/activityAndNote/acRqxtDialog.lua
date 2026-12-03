-- 入侵系统
acRqxtDialog=commonDialog:new()

function acRqxtDialog:new(callback, noRequire)
    local nc={
    }

    nc.callback=callback

    setmetatable(nc,self)
    self.__index=self
    nc.noRequire = noRequire

    G_ap("public/acRqxt/acRqxtImages")
    G_ap("public/acQdjm/acQdjm")

    nc.gridPosCfg = {
        {105, 756}, {187, 756}, {269, 756}, {351, 756}, {433, 756},
        {105, 674}, {187, 674}, {269, 674}, {351, 674}, {433, 674},
        {105, 592}, {187, 592}, {269, 592}, {351, 592}, {433, 592},
        {105, 510}, {187, 510}, {269, 510}, {351, 510}, {433, 510},
        {105, 432}, {187, 432}, {269, 432}, {351, 432}, {433, 432},
    }
    return nc
end

function acRqxtDialog:dispose()
    acRqxtVoApi:setEnterFlag(1)
    G_rp("public/acRqxt/acRqxtImages")
    G_rp("public/acQdjm/acQdjm")
    G_rj("public/acRqxt/ac_rqxt_mainBg.jpg")

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acRqxtDialog:initTableView()
    self.panelLineBg:setVisible(false)

    local drawProp = acRqxtVoApi:getDrawProp()
    self.costProp = drawProp
    -- 背景
    local sy = G_is5x(0, 200)
    G_addSp_noPlist(self.bgLayer, "public/acRqxt/ac_rqxt_mainBg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    -- 进度奖励
    local function showTaskR()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function refresh()
            self:refreshTopBoxRed()
        end
        acRqxtVoApi:showSchTaskSD(self.layerNum + 1, refresh)
    end
    local boxSp = G_addSp(self.bgLayer, ccp(45, G_SH-155), "ac_rqxt_box.png", {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=showTaskR, childNum=5})
    self.boxRed= G_addSp(boxSp,ccp(G_getW(boxSp) - 10,G_getH(boxSp) - 10),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
    self:refreshTopBoxRed()
    -- 时间、i
    local sy=G_SH-109
    local fontSize = G_getLS(20, 18)

    local timeStr1 = ""
    local vo=acRqxtVoApi:getAcVo()
	if vo then
		timeStr1=activityVoApi:getActivityTimeStr(vo.st, vo.et)
	end
    local timeLabel1 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), getlocal("activity_timeLabel"), fontSize, {anchorCcp=ccp(0.5, 0),childNum=12,fColor=G_subTitleColor})
    local timeLabel2 = G_addLb(self.bgLayer, ccp(G_SW/2, sy), timeStr1, fontSize, {anchorCcp=ccp(0.5, 1),childNum=12})

    local rateCfg = acRqxtVoApi:getAcCfg("rate")
    local add1, add2 = (rateCfg[2][2][2] - rateCfg[1][2][2])/rateCfg[2][1][1]*100, (rateCfg[2][2][3] - rateCfg[1][2][3])/rateCfg[2][1][1]*100
    G_addInfoBtn(self.bgLayer, self.layerNum+1, ccp(G_SW - 31, sy), 10, "ac_rqxt_info", {childNum=5, anchorCcp=ccp(0.5, 0.5), labelCanScroll=true, paramTb={{}, {}, {acRqxtVoApi:getAcCfg("bLimit")}, nil, nil, nil, {add1, add2}}})

    local btnY = 215
    local function btnFunc(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 抽奖记录
            local function callback(log)
                acRqxtVoApi:showLogSD(log, self.layerNum+1)
            end
            acRqxtVoApi:requestLog(callback)
        elseif tag == 2 then -- 奖励预览
            acRqxtVoApi:showRewardSD(self.layerNum+1)
        end
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(40, btnY), "", "adj_icon_record.png", "adj_icon_record.png", btnFunc, {tag=1, anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2})
    G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-40, btnY), "", "adj_icon_rewardPreview.png", "adj_icon_rewardPreview.png", btnFunc, {tag=2, anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2})


    -- 跳过动画
    local jumpNodeY = 65
    local nodeW = 0
    local jumpNode = CCNode:create()
    jumpNode:setAnchorPoint(ccp(0.5, 0.5))

    local jumpBg = G_addSp(jumpNode, ccp(0, 0), "newUI_check_1.png", {anchorCcp=ccp(0,0.5), childNum=2})
    local flagStr = acRqxtVoApi:getJumpEffFlag()
    if flagStr == "1" then
        self.selectFlag = "1"
    else
        self.selectFlag = "0"
    end
    local function selectFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local curStatus = self.selectFlag == "0" and "1" or "0"
        if self.jumpSp and tolua.cast(self.jumpSp, "LuaCCSprite") then
            self.jumpSp:setVisible(curStatus == "1")
        end
        jumpBg:setOpacity(curStatus == "1" and 0 or 255)
        self.selectFlag = curStatus

        acRqxtVoApi:setJumpEffFlag(curStatus)
    end
    self.jumpSp = G_addSp(jumpBg, getCenterPoint(jumpBg), "newUI_check_2.png", {anchorCcp=ccp(0.5,0.5), childNum=1, touchNum=2, layerNum=self.layerNum, callFun=selectFunc})
    self.jumpSp:setVisible(self.selectFlag == "1")
    jumpBg:setOpacity(self.selectFlag == "1" and 0 or 255)
    nodeW = nodeW + G_getW(jumpBg) + 10
    -- 文字
    local descLb = G_addLb(jumpNode, ccp(nodeW, 0), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(24, 20), {anchorCcp=ccp(0,0.5), fColor=ccc3(204, 204, 204), childNum=1})
    nodeW = nodeW + G_getW(descLb)
    local descTxtBg = G_addSp(descLb, getCenterPoint(descLb), "ac_rqxt_jumpDescBg.png", {anchorCcp=ccp(0.5,0.5), childNum=-1, touchNum=2})

    jumpNode:setContentSize(CCSizeMake(nodeW,1))
    jumpNode:setPosition(ccp(G_SW/2, jumpNodeY))
    self.bgLayer:addChild(jumpNode, 4)

    local function reqCallBack()
        self:initContent()
    end

    if self.noRequire == true then
        reqCallBack()
    else
        acRqxtVoApi:requestInitData(reqCallBack)
    end

    -- 切换抽奖次数
    self.drawMultList = {1, vo.acCfg.dNum}
    self.curDrawMultIdx = 1
    local multBtnPosY = 112
    local multBtnPosX = G_SW - 145
    local function multTouch()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        self:switchDrawMult()
    end
    local multBtn = G_addSp(self.bgLayer, ccp(multBtnPosX, multBtnPosY), "ac_qdjm_btn_type1.png", {
        anchorCcp = ccp(0.5, 0.5),
        childNum = 5,
        layerNum = self.layerNum,
        touchNum = 7,
        callFun = multTouch
    })
    self.drawMultBtn = multBtn
    self.drawMultLb = G_addLb(multBtn, getCenterPoint(multBtn), getlocal("fireLand_bloodNum", {1}), G_getLS(24, 20), {
        anchorCcp = ccp(0.5, 0.5),
        childNum = 1
    })
    self:updateDrawMultBtnState()

    -- 下一轮
    local function enterNext()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- 有没领的奖励
        if acRqxtVoApi:hasLineR() or acRqxtVoApi:hasBoxR() then
            G_showTipsDialog(getlocal("ac_rqxt_tips_reward"))
            do return end
        end

        -- 防火墙奖励没领
        local vo=acRqxtVoApi:getAcVo()
        if vo.r ~= 1 then
            G_showTipsDialog(getlocal("ac_rqxt_tips_refresh"))
            do return end
        end

        local rNum = acRqxtVoApi:getRefreshTime() -- 当日刷新次数
        local rLimit = acRqxtVoApi:getAcCfg("rLimit")
        local refreshCost = acRqxtVoApi:getAcCfg("rGem")
        local function realRefresh()
            local isFull = acRqxtVoApi:checkGetAllLineReward()
            local function cb()
                self:refreshUI(nil, nil, nil, nil, nil, nil, true)
                if isFull == false then
                    playerVoApi:setGems(playerVoApi:getGems() - refreshCost)
                end
            end
            acRqxtVoApi:refreshGrid(cb)
        end

        if acRqxtVoApi:checkGetAllLineReward() then -- 连满了直接进下一轮
            realRefresh()
        elseif rNum >= acRqxtVoApi:getAcCfg("rLimit") then
            G_showTipsDialog(getlocal("ac_rqxt_tips_refreshLimit"))
        else
            -- G_checkGem(refreshCost,,self.layerNum,realRefresh,nil,nil,"acRqxt_refreshPrompt"..G_getWeeTs(base.serverTime), {sdH=600})
            -- smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 427), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), realRefresh, getlocal("dialog_title_prompt"),  , nil, self.layerNum + 1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,"acRqxt_prompt"..G_getWeeTs(base.serverTime))

            local function gotoChargeFun()
                G_goToDialog("gb",self.layerNum+2,true)
            end
            if playerVoApi:getGems()<refreshCost then
                smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoChargeFun, getlocal("dialog_title_prompt"), getlocal("ac_xrqd_lab24",{refreshCost}), nil, self.layerNum + 1)
            else
                local rateCfg = acRqxtVoApi:getAcCfg("rate")
                local rateMax = rateCfg[10][2][3]
                local lines = acRqxtVoApi:getLineNum()

                local rate = 0
                if lines > 0 then
                    local wightCfg = rateCfg[lines][2]

                    local sum = 0
                    -- 1. 计算权重总和
                    for k, v in pairs(wightCfg) do
                        sum = sum + v
                    end
                    rate = wightCfg[3]/sum*100
                end
                
                smallDialog:initSureAndCancle("PanelHeaderPopup.png", "rqxt", CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), realRefresh, getlocal("dialog_title_prompt"), getlocal("ac_rqxt_tips_next", {refreshCost, math.max(0, rLimit-rNum), rLimit, rate, rateMax}) , nil, self.layerNum + 1,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,nil,"acRqxt_prompt"..G_getWeeTs(base.serverTime))
            end
        end
    end
    local btn, menu, lb = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, multBtnPosY), "", "ac_rqxt_next.png", "ac_rqxt_next.png", enterNext, {tag=1, anchorCcp=ccp(0.5, 0.5), touchNum=4, childNum=2, fsize=G_getLS(18, 16)})
    if lb then
        G_addWrapLb(btn, ccp(G_getW(btn)/2, 0), getlocal("ac_rqxt_lb_next"), G_getLS(18,16), G_getW(btn)+30, {anchorCcp=ccp(0.5, 1), lbType="center", lbTypeV="top", childNum=1,fColor=ccc3(236, 229, 199)})
    end
end

function acRqxtDialog:initContent()
    -- 抽奖道具数量
    local function getWay()
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        self:buyItem()
    end

    local pbg = G_addSp(self.bgLayer, ccp(G_SW-120, G_SH-165), "common_numbg.png", {anchorCcp = ccp(0.5, 0.5), childNum=5})
    self.buyBtn = G_addBtn(pbg, self.layerNum, ccp(G_getW(pbg), G_getH(pbg) / 2), "", "newUI_plus1.png", "newUI_plus1.png", getWay, {anchorCcp = ccp(1, 0.5),touchNum = 8,scale = 0.5})
    G_addItem(pbg, self.layerNum + 1, ccp(-3, G_getH(pbg) / 2), 50, self.costProp, {isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0, 0.5)})
    self.proNum = G_addLb(pbg, ccp(G_getW(pbg) / 2 + 5, G_getH(pbg) / 2), "", 20, {anchorCcp = ccp(0.5, 0.5)})

    self:refreshUI(nil, nil, true, nil, nil, nil, true)
end

function acRqxtDialog:updateDrawMultBtnState()
    if not self.drawMultBtn then
        return
    end
    local isVisible = true
    self.drawMultBtn:setVisible(isVisible)
    if self.drawMultLb then
        self.drawMultLb:setVisible(isVisible)
    end
    if not isVisible then
        self.curDrawMultIdx = 1
        return
    end
    local idx = self:getCurrentDrawMultIdx()
    local frameName = idx == 1 and "ac_qdjm_btn_type1.png" or "ac_qdjm_btn_type3.png"
    G_changeSprite(self.drawMultBtn, frameName)
    if self.drawMultLb then
        local multValue = self.drawMultList and self.drawMultList[idx] or 1
        self.drawMultLb:setString(getlocal("fireLand_bloodNum", {multValue or 1}))
        local centerPos = ccp(G_getW(self.drawMultBtn) / 2+3, G_getH(self.drawMultBtn) / 2)
        self.drawMultLb:setPosition(centerPos)
    end
    self:refreshBtn()
end

function acRqxtDialog:switchDrawMult()
    if not self.drawMultList or #self.drawMultList <= 1 then
        self.curDrawMultIdx = 1
        self:updateDrawMultBtnState()
        return
    end
    local curIdx = self:getCurrentDrawMultIdx() + 1
    if curIdx > #self.drawMultList then
        curIdx = 1
    end
    self.curDrawMultIdx = curIdx
    self:updateDrawMultBtnState()
end

function acRqxtDialog:getCurrentDrawMultIdx()
    local cfg = self.drawMultList or {}
    if not self.curDrawMultIdx or self.curDrawMultIdx < 1 then
        self.curDrawMultIdx = 1
    end
    if #cfg > 0 and self.curDrawMultIdx > #cfg then
        self.curDrawMultIdx = #cfg
    end
    return self.curDrawMultIdx
end

function acRqxtDialog:onDraw()
    if G_checkClickEnable() == false then
        return
    end
    base.setWaitTime = G_getCurDeviceMillTime()

    -- 有没领的奖励
    if acRqxtVoApi:checkAllDrawn() == true then
        G_showTipsDialog(getlocal("ac_rqxt_tips_noNumber"))
        do return end
    end
    local ln = acRqxtVoApi:getLeftNumCount() -- 剩余数字数量

    local drawIdx = self:getCurrentDrawMultIdx()
    local multValue = self.drawMultList[drawIdx] or 1
    multValue = math.min(ln, multValue)

    local pNum = acRqxtVoApi:getDrawPropNum()
    if multValue > pNum then
        G_showTipsDialog(getlocal("ac_qmngy_no_en_tip", {self.costProp.name}))
        do return end
    end
    local jumpFlag = tonumber(acRqxtVoApi:getJumpEffFlag()) or 0
    local autoValue = jumpFlag == 1 and 1 or nil

    local vo=acRqxtVoApi:getAcVo()
    local oldNums = vo.dnums or {}
    local oldCoor = vo.coor or {{}, {}}
    local hasBoxR_old = acRqxtVoApi:hasBoxR()
    local lv_old = vo.v

    local function callback(nNum)
        if G_checkCanRrefreshAfterRequest(self) == true then
                    
            local temp = tonumber(acRqxtVoApi:getJumpEffFlag()) or 0
            local skipFlag = temp == nil or temp == "" or tonumber(temp) == 0
            if temp == 1 then
                -- 跳过动画，直接显示奖励和刷新界面
                self:refreshUI()
            else
                local newVo = acRqxtVoApi:getAcVo()
                local newNums = newVo.dnums
                local newCoor = newVo.coor
                local lv_new = newVo.v
                -- 新激活的行列
                local activeLines = {{}, {}}
                for k, v in pairs(newCoor) do
                    for kk, vv in pairs(v) do
                        if vv == 1 and (oldCoor[k][kk] == 0 or oldCoor[k][kk] == nil) then
                            activeLines[k]["l"..kk] = 1
                        end
                    end
                end
                -- 大宝箱是否激活
                local hasBoxR_new = acRqxtVoApi:hasBoxR()
                local showFlag = false
                if hasBoxR_new == true and hasBoxR_old == false then
                    showFlag = true
                end

                -- 防火墙等级变化
                local lvChange = lv_new ~= lv_old

                local function closeCallBack()
                    self:refreshUI(oldNums, newNums, nil, activeLines, showFlag, lvChange)
                end
                self:showDrawResult(nNum, closeCallBack)                        
            end
        end
    end
    -- 调用后端接口抽奖
    acRqxtVoApi:lottery(multValue, callback)
end

function acRqxtDialog:showDrawResult(nTb, callFunction)
    if self ~= nil and self.resultNode ~= nil then
        self.resultNode:stopAllActions()
		self.resultNode:removeFromParentAndCleanup(true)
		self.resultNode = nil
	end
    local newLayerNum = self.layerNum + 2

	self.resultNode = CCNode:create()
	self.resultNode:setPosition(0,0)
	sceneGame:addChild(self.resultNode,newLayerNum)

    local function close()
        if self ~= nil and self.resultNode ~= nil then
            self.resultNode:stopAllActions()
            self.resultNode:removeFromParentAndCleanup(true)
            self.resultNode = nil
        end
        if callFunction then
            callFunction()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.resultNode:addChild(touchDialogBg,1)

    local function touchFunc()
        
    end
    local infoBg = G_addSp(self.resultNode, ccp(G_SW/2, G_SH/2), "ac_rqxt_bg3.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, callFun=touchFunc,layerNum=newLayerNum, touchNum=3})
    G_addWrapLb(infoBg, ccp(G_getW(infoBg)/2, G_getH(infoBg)-43), getlocal("ac_rqxt_lb_success"), G_getLS(30, 24), G_getW(infoBg)-5, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1, fColor=ccc3(201, 255, 255)})

    G_addWrapLb(infoBg,ccp(G_getW(infoBg)/2, -45),getlocal("ac_kxdllj_lb1"),G_getLS(24, 20),G_SW-20, {anchorCcp=ccp(0.5,0.5), lbType="center", childNum=1})

    local vo=acRqxtVoApi:getAcVo()
    local count = #nTb
    local numW = 83
    local numBeginx = (G_getW(infoBg) - (numW*count) - 5 * (count - 1))/2
    for k, v in pairs(nTb) do
        local number = v
        local needLight = vo.map["n"..number] == 1
        local posX = numBeginx + (k-1)*numW + 39
            
        local bgStr = needLight == true and "ac_rqxt_statue11.png" or "ac_rqxt_statue10.png"
        local bgSp = G_addSp(infoBg, ccp(posX, 90), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=2})

        -- 数字
        local nNode = CCNode:create()
        nNode:setAnchorPoint(ccp(0.5, 0.5))
        nNode:setPosition(ccp(G_getW(bgSp)/2, G_getH(bgSp)/2))
        local nodeW = 0
        local nStr = tostring(number)
        local len = string.len(nStr)
        for k=1,len do
            local scaleValue = 1
            local spPic = needLight == true and "ac_rqxt_num2_" or "ac_rqxt_num1_"
            local picStr=spPic..string.sub(nStr, k, k)..".png"
            local sp2=G_addSp(nNode, ccp(nodeW, 1), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
            nodeW = nodeW+G_getW(sp2)
        end
        nNode:setContentSize(CCSizeMake(nodeW, 1))
        bgSp:addChild(nNode)
    end

    -- 确定按钮

end

function acRqxtDialog:buyItem(defaultBuyNum)
    if not self.costProp then
        return
    end
    local onePrice = acRqxtVoApi:getAcCfg("gem")
    if onePrice <= 0 then
        return
    end
    local vo=acRqxtVoApi:getAcVo()
    local gemNum = playerVoApi:getGems()
    local buyLimit = acRqxtVoApi:getAcCfg("bLimit")
    local boughtNum = acRqxtVoApi:buyPropNum()
    local canNum = math.floor(gemNum / onePrice)
    local maxNum = math.min(canNum, buyLimit-boughtNum)
    maxNum = math.min(maxNum, acRqxtVoApi:getAcCfg("bNum"))

    local function gotoPayHandler()
        G_goToDialog("gb", self.layerNum + 1, true)
    end

    if canNum <= 0 then
        smallDialog:showSureAndCancle("PanelHeaderPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), gotoPayHandler, getlocal("dialog_title_prompt"), getlocal("alliance_createAllianceNoGem"), nil, self.layerNum + 1, nil, nil, nil, getlocal("confirm"), getlocal("cancel"))
        return
    elseif maxNum <= 0 then
        G_showTipsDialog(getlocal("backstage14004"))
        return
    end

    local function confirmFunc(selectNum)
        local buyNum = tonumber(selectNum) or 0
        if buyNum <= 0 then
            return
        end
        local function callback()
            if G_checkCanRrefreshAfterRequest(self) == true then
                playerVoApi:setGems(playerVoApi:getGems() - buyNum * onePrice)
                self:refreshUI()
            end
        end
        acRqxtVoApi:buyProp(callback,buyNum)
    end

    local params = {}
    params.layerNum = self.layerNum + 1
    params.titleStr = getlocal("buy")
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {}
    params.dataTb.selectCallBack = confirmFunc
    local showItem = G_clone(self.costProp)
    showItem.num = 1
    params.dataTb.item = showItem
    params.dataTb.btn = {pic = "newUI_btn5.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    local targetBuyNum = tonumber(defaultBuyNum or 0) or 0
    if params.dataTb.selectMax > 0 then
        targetBuyNum = math.min(targetBuyNum, params.dataTb.selectMax)
        targetBuyNum = math.max(targetBuyNum, params.dataTb.selectMin)
    else
        targetBuyNum = params.dataTb.selectMin
    end
    params.dataTb.defaultNum = targetBuyNum
    params.dataTb.costItem = {pic = "IconGold.png", num = onePrice, scale = 1}
    params.dataTb.botStr = getlocal("ac_dlft_lb_giftBuyLimit", {buyLimit-boughtNum, buyLimit})
    G_showSelectNumNewSD(params)
end

function acRqxtDialog:refreshBtn()
	if self.btnNode and G_isNull(self.btnNode) == false then
		self.btnNode:removeFromParentAndCleanup(true)
		self.btnNode = nil
	end
	self.btnNode = CCNode:create()
	self.btnNode:setAnchorPoint(ccp(0.5,0.5))
    self.btnNode:setPosition(ccp(G_SW/2, G_SH/2))
    self.btnNode:setContentSize(CCSizeMake(G_SW, G_SH))
	self.bgLayer:addChild(self.btnNode, 4)

    local vo = acRqxtVoApi:getAcVo()
    local drawIdx = self:getCurrentDrawMultIdx()
    local ln = acRqxtVoApi:getLeftNumCount()
    local time = self.drawMultList[drawIdx] or 1
    time = math.min(time, ln)
    local dNum = vo.acCfg.dNum -- 单抽最大次数
    local btnY = 120

    local function drawFunc(tag, obj)
        self:onDraw()
    end

    local btnY = 117
    local ownNum = acRqxtVoApi:getDrawPropNum()
    local iconSize = 50

    local btnDraw = G_addBtn(self.btnNode, self.layerNum, ccp(G_SW/2, btnY), getlocal("ac_rqxt_lb_draw", {time}), "ac_qdjm_cj_btn.png", "ac_qdjm_cj_btn.png", drawFunc, {anchorCcp=ccp(0.5, 0.5), touchNum=3, tag=i, lbTag=111})
    local btnLb = tolua.cast(btnDraw:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setPositionY(39)
        btnLb:setColor(ccc3(0, 0, 0))
    end

    -- 代币
    local nodeW = 0
    local costNode = CCNode:create()
    costNode:setAnchorPoint(ccp(0.5,0.5))
    btnDraw:addChild(costNode, 3)

    local ownStr = getlocal("ac_redbagback_lb3", {FormatNumber(ownNum), time})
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
    costNode:setPosition(ccp(G_getW(btnDraw)/2, 90))
end

-- 防火墙奖励
function acRqxtDialog:refreshTopReward(showBoxActiveEff, lvChange, addInitEff, isEnterAc)
    if self.topShowNode and G_isNull(self.topShowNode) == false then
        self.topShowNode:removeFromParentAndCleanup(true)
        self.topShowNode = nil
    end
    local showNode = CCNode:create()
    showNode:setAnchorPoint(ccp(0.5, 1))
    showNode:setPosition(ccp(G_SW/2, G_SH))
    showNode:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(showNode, 2)
    self.topShowNode = showNode

    local vo=acRqxtVoApi:getAcVo()
    -- 等级
    local bgStr = "ac_rqxt_bg0.png"
    local rLv = vo.v > 0 and vo.v or 1
    if rLv > 1 then
        bgStr = "ac_rqxt_bg1.png"
    end
    local lbStr = getlocal("ac_rqxt_lv"..rLv)

    local lvBg = G_addSp(showNode, ccp(G_SW/2, G_SH-165), bgStr, {anchorCcp=ccp(0.5, 0.5), childNum=1})
    G_addWrapLb(lvBg, ccp(G_getW(lvBg)/2, G_getH(lvBg)/2), lbStr, G_getLS(34,26), G_SW-200, {anchorCcp=ccp(0.5,0.5), childNum=2, lbType="center"})
    G_addWrapLb(lvBg, ccp(G_getW(lvBg)/2+2, G_getH(lvBg)/2-2), lbStr, G_getLS(34,26), G_SW-200, {anchorCcp=ccp(0.5,0.5), fColor=ccc3(104, 73, 56),childNum=1, lbType="center"})
    self.lvBg = lvBg
    if self.selectFlag ~= "1" and lvChange == true then
        G_addOneEff(lvBg, getCenterPoint(lvBg), 9, "ac_rqxt_eff_lvChange", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    if (acRqxtVoApi:getEnterFlag() ~= 1 and isEnterAc == true) or (self.selectFlag ~= "1" and isEnterAc ~= true and addInitEff == true) then
        G_addOneEff(lvBg, getCenterPoint(lvBg), 19, "ac_rqxt_eff_wallEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end

    -- 防火墙奖励
    local rTb, cTb = acRqxtVoApi:getUnlockInfo()
    local totalNum = 0
    for k, v in pairs(rTb) do
        totalNum = totalNum + (v == 1 and 1 or 0)
    end
    for k, v in pairs(cTb) do
        totalNum = totalNum + (v == 1 and 1 or 0)
    end
    local boxStr = "ac_rqxt_box0.png"
    local boxSp
    local lNum = acRqxtVoApi:getAcCfg("lNum")


    local function boxTouch()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local acVo=acRqxtVoApi:getAcVo()
        
        if totalNum >= lNum then
            -- 已领取
            if acVo.r == 1 then

            else
                local function cb(initFlag)
                    self:refreshUI(nil, nil, nil, nil, nil, nil, initFlag)
                end
                acRqxtVoApi:takeTopReward(cb)
            end
        else
            self:showInfo()
        end
    end

    local boxY = G_SH-260
    boxSp = G_addSp(showNode, ccp(144, boxY), boxStr, {anchorCcp=ccp(0.5, 0.5), layerNum=self.layerNum, touchNum=3, callFun=boxTouch, childNum=2})
    for i = 1, lNum, 1 do
        local bg = G_addSp(showNode, ccp(108+(i-1)*40, G_SH-293), totalNum >= i and "ac_rqxt_pro1.png" or "ac_rqxt_pro2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    end
    if (self.selectFlag ~= "1" and showBoxActiveEff == true) then
        G_addOneEff(boxSp, getCenterPoint(boxSp), 9, "ac_rqxt_eff_boxUnlock", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end
    
    local rTb = FormatItem(acRqxtVoApi:getAcCfg("wallList")[rLv].r, nil, true)
    local iw = 70
    for k, v in pairs(rTb) do
        local rewardSp = G_addItem(showNode, self.layerNum, ccp(275+(k-1)*80, boxY), iw, v, {anchorCcp=ccp(0.5, 0.5),touchNum=4, childNum=2,showFdj=true})
        G_addLb(showNode, ccp(G_getPx(rewardSp)+iw/2-5, G_getPy(rewardSp)-iw/2+5), "x"..v.num, 20, {anchorCcp=ccp(1, 0), childNum=3})
    end

    if vo.r == 1 then -- 已领取
        local maskSp = G_addScale9Sp(boxSp, getCenterPoint(boxSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(boxSp), G_getH(boxSp)), {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, touchNum=4})
        G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_check1_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    elseif totalNum < lNum then -- 进度没够未解锁
        local maskSp = G_addScale9Sp(boxSp, getCenterPoint(boxSp), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_getW(boxSp), G_getH(boxSp)), {anchorCcp=ccp(0.5, 0.5), childNum=3, layerNum=self.layerNum, touchNum=1})
        G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_lock2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
    else
        -- 箱子后面的光效
        local pzFrameName="ac_rqxt_eff_box0.png"
        local flickerSp = CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=0,9 do
            local nameStr="ac_rqxt_eff_box"..kk..".png"
            local frame1 = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame1)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)
        flickerSp:setAnchorPoint(ccp(0.5, 0.5))
        flickerSp:setPosition(ccp(142, G_SH-255))
        flickerSp:setScale(1)
        showNode:addChild(flickerSp, 1)
        local repeatForever=CCRepeatForever:create(animate)
        flickerSp:runAction(repeatForever)

    end
end


function acRqxtDialog:showInfo()
    if self ~= nil and self.infoNode ~= nil then
        self.infoNode:stopAllActions()
		self.infoNode:removeFromParentAndCleanup(true)
		self.infoNode = nil
	end
    local newLayerNum = self.layerNum + 2

	self.infoNode = CCNode:create()
	self.infoNode:setPosition(0,0)
	sceneGame:addChild(self.infoNode,newLayerNum)

    local function close()
        if self ~= nil and self.infoNode ~= nil then
            self.infoNode:stopAllActions()
            self.infoNode:removeFromParentAndCleanup(true)
            self.infoNode = nil
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(newLayerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(0)
    touchDialogBg:setPosition(ccp(0,0))
    touchDialogBg:setAnchorPoint(ccp(0,0))
    self.infoNode:addChild(touchDialogBg,1)

    local function touchFunc()
        
    end
    local infoBg = G_addSp(self.infoNode, ccp(105, G_SH-95), "ac_rqxt_txtBg.png", {anchorCcp=ccp(0, 1), childNum=3, callFun=touchFunc,layerNum=newLayerNum, touchNum=3})
    G_addWrapLb(infoBg, ccp(G_getW(infoBg)/2, G_getH(infoBg)/2), getlocal("ac_rqxt_lb_topDesc", {acRqxtVoApi:getAcCfg("lNum")}), G_getLS(18,16), G_getW(infoBg)-15, {anchorCcp=ccp(0.5,0.5), lbType="center", lbTypeV="center", childNum=1})
end

-- 格子
function acRqxtDialog:refreshGridContent(needEffGridTb, isEnterAc, newActiveLines, addInitEff)
    if self.gridNode and G_isNull(self.gridNode) == false then
        self.gridNode:removeFromParentAndCleanup(true)
        self.gridNode = nil
    end
    local node = CCNode:create()
    node:setAnchorPoint(ccp(0.5, 1))
    node:setPosition(ccp(G_SW/2, G_SH))
    node:setContentSize(CCSizeMake(G_SW, G_SH))
    self.bgLayer:addChild(node, 3)
    self.gridNode = node
    local vo = acRqxtVoApi:getAcVo()
    local boxInfo = vo.box
    local numInfo = vo.nums
    local cr_row, cr_col = {}, {}
    local coor_row, coor_col = {}, {}
    if vo.cr then
        cr_row, cr_col = vo.cr[1] or {}, vo.cr[2] or {}
    end
    if vo.coor then
        coor_row, coor_col = vo.coor[1] or {}, vo.coor[2] or {}
    end
    local rTb, cTb = acRqxtVoApi:getUnlockInfo()
    local rLv = vo.v > 0 and vo.v or 1

    local boxNum = vo.acCfg.boxNum   
    local r, c = boxNum[1], boxNum[2]
    local index = 0
    for i = 1, r, 1 do
        for ii = 1, c, 1 do
            local bIdx = (i-1)*c + ii
            local pCfg = self.gridPosCfg[bIdx]
            local numPos = ccp(pCfg[1], G_SH-(1136-pCfg[2]))
            local function showNum()
                local nBgStr = boxInfo[bIdx] == 0 and "ac_rqxt_statue1.png" or "ac_rqxt_statue0.png"
                
                local bgSp = G_addSp(node, numPos, nBgStr, {anchorCcp=ccp(0.5, 0.5), childNum=2})

                -- 数字
                local nNode = CCNode:create()
                nNode:setAnchorPoint(ccp(0.5, 0.5))
                nNode:setPosition(ccp(G_getW(bgSp)/2, G_getH(bgSp)/2))
                local nodeW = 0
                local nStr = tostring(numInfo[bIdx])
                local len = string.len(nStr)
                for k=1,len do
                    local scaleValue = 1
                    local spPic = boxInfo[bIdx] == 0 and "ac_rqxt_num2_" or "ac_rqxt_num0_"
                    local picStr=spPic..string.sub(nStr, k, k)..".png"
                    local sp2=G_addSp(nNode, ccp(nodeW, 1), picStr, {anchorCcp=ccp(0, 0.5), scale=scaleValue})
                    nodeW = nodeW+G_getW(sp2)
                end
                nNode:setContentSize(CCSizeMake(nodeW, 1))
                bgSp:addChild(nNode)
            end
            if (acRqxtVoApi:getEnterFlag() ~= 1 and isEnterAc == true) or (self.selectFlag ~= "1" and isEnterAc ~= true and addInitEff == true) then
                if boxInfo[bIdx] == 0 then
                    local tempSp = G_addSp(node, numPos, "ac_rqxt_statue0.png", {anchorCcp=ccp(0.5, 0.5), childNum=1})
                    G_addSp(tempSp, getCenterPoint(tempSp), "ac_rqxt_num0_0.png", {anchorCcp=ccp(0.5, 0.5), scale=1})
                    
                    local beginPos = ccp(G_SW/2, G_getPy(self.lvBg))
                    
                    local rot = G_getAngleByPos(numPos, beginPos)
                    local diffX = beginPos.x - numPos.x
                    local diffY = beginPos.y - numPos.y
                    local distance = math.sqrt((diffX*diffX)+(diffY*diffY))
                    -- 射线
                    local function func2()
                        -- 数字激活
                        local effSp = G_addSp(node, numPos, "ac_rqxt_eff_numAcive0.png", {anchorCcp=ccp(0.5, 0.5), scale=scaleValue,childNum=3})
                        G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
                        local seq1 = G_getImageSequenceAnimate("ac_rqxt_eff_numAcive",0,1,0.1)
                        local seq2 = G_getImageSequenceAnimate("ac_rqxt_eff_numAcive",2,9,0.1)
                        local function removeSp()
                            effSp:removeFromParentAndCleanup(true)
                            effSp = nil
                        end
                        effSp:runAction(G_getActionSequence({CCDelayTime:create(0),seq1, CCCallFunc:create(showNum), seq2,CCCallFunc:create(removeSp)}))
                        if tempSp then
                            tempSp:removeFromParentAndCleanup(true)
                            tempSp = nil
                        end
                    end
                    local sp = G_addSp(node, beginPos, "ac_rqxt_eff_line0.png", {anchorCcp=ccp(0.5, 550/580),childNum=5})
                    sp:setVisible(false)
                    G_setBlendFunc(sp, GL_SRC_ALPHA, GL_ONE)
                    sp:setScaleY(distance/G_getH(sp))
                    sp:setRotation(90-rot)

                    local seq1_line = G_getImageSequenceAnimate("ac_rqxt_eff_line",0,2,0.1)
                    local function showLine()
                        sp:setVisible(true)
                    end
                    local seq2_line = G_getImageSequenceAnimate("ac_rqxt_eff_line",3,5,0.1)
                    local function removeLine()
                        if sp then
                            sp:removeFromParentAndCleanup(true)
                            sp = nil
                        end
                    end
                    sp:runAction(G_getActionSequence({CCDelayTime:create(0.1*(index)), CCCallFunc:create(showLine),seq1_line, CCCallFunc:create(func2), seq2_line, CCCallFunc:create(removeLine)}))

                    index = index + 1
                else
                    showNum()
                end
            elseif self.selectFlag ~= "1" and needEffGridTb and needEffGridTb["p"..bIdx] == 1 then
                showNum()
                local effSp = G_addSp(node, numPos, "ac_rqxt_eff_numAcive0.png", {anchorCcp=ccp(0.5, 0.5), scale=scaleValue,childNum=3})
                G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
                local seq = G_getImageSequenceAnimate("ac_rqxt_eff_numAcive",0,9,0.1)
                local function removeSp()
                    effSp:removeFromParentAndCleanup(true)
                    effSp = nil
                end
                effSp:runAction(G_getActionSequence({CCDelayTime:create(0),seq,CCCallFunc:create(removeSp)}))
            else
                showNum()
            end
        end
    end

    -- 两排奖励
    local rReward, cReward = vo.acCfg.lineList[rLv][1], vo.acCfg.lineList[rLv][2]
    local iconW = 70
    
    local iconX = 540
    local hasRowReward = false
    local function rTouch()
        local function reqCallBack(initFlag)
            self:refreshUI(nil, nil, nil, nil, nil, nil, initFlag)
        end
        acRqxtVoApi:takeLineReward(reqCallBack)
    end

    local delay1 = 0
    for i = 1, r, 1 do -- 行
        local rd = FormatItem(rReward[i][1], nil, true)[1]
        local rewardSp = G_addItem(node, self.layerNum, ccp(iconX, G_SH - (1136 - self.gridPosCfg[(i-1)*c+1][2])), iconW, rd, {anchorCcp=ccp(0.5, 0.5),touchNum=4,showFdj=true})
        G_addLb(node, ccp(G_getPx(rewardSp)+iconW/2-5, G_getPy(rewardSp)-iconW/2+5), "x"..rd.num, 20, {anchorCcp=ccp(1, 0), childNum=3})

        hasRowReward = coor_row[i] == 1 and (cr_row[i] == nil or cr_row[i] == 0)


        if hasRowReward == true then
            G_addScale9Sp(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), opacity=0, childNum=10, layerNum=self.layerNum, touchNum=10, callFun=rTouch})
        elseif cr_row[i] == 1 then
            local maskSp = G_addScale9Sp(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=10, opacity=180})
            G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_check1_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        end

        -- 行激活
        if self.selectFlag ~= "1" and newActiveLines and newActiveLines[1] and newActiveLines[1]["l"..i] == 1 then
            -- G_addOneEff(node, ccp(270, G_getPy(rewardSp)), 9, "ac_rqxt_eff_lineActive", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

            local effSp = G_addSp(node, ccp(270, G_getPy(rewardSp)), "ac_rqxt_eff_lineActive0.png", {anchorCcp=ccp(0.5, 0.5), scale=1,childNum=4})
            G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
            local seq1 = G_getImageSequenceAnimate("ac_rqxt_eff_lineActive",0,3,0.1)
            local seq2 = G_getImageSequenceAnimate("ac_rqxt_eff_lineActive",4,9,0.1)
            local function showItemEff()
                G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_rewardEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
            local function removeSp1()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
            end
            effSp:runAction(G_getActionSequence({CCDelayTime:create(delay1),seq1,CCCallFunc:create(showItemEff),seq2,CCCallFunc:create(removeSp1)}))


            local effSp2 = G_addSp(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), "ac_rqxt_eff_itemEff0.png", {anchorCcp=ccp(0.5, 0.5), scale=1,childNum=4})
            G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
            local seq = G_getImageSequenceAnimate("ac_rqxt_eff_itemEff",0,9,0.1)
            local function removeSp()
                effSp2:removeFromParentAndCleanup(true)
                effSp2 = nil

                G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_rewardEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
            effSp2:runAction(G_getActionSequence({CCDelayTime:create(delay1),seq,CCCallFunc:create(removeSp)}))
            -- G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_itemEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

            delay1 = delay1 + 0.3
        else
            if hasRowReward then
                G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_rewardEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end

    local iconY = G_SH-(1136-331)
    local hasColReward = false
    local delay2 = 0
    for i = 1, c, 1 do -- 列
        local rd = FormatItem(cReward[i][1], nil, true)[1]
        local rewardSp = G_addItem(node, self.layerNum, ccp(self.gridPosCfg[i][1], iconY), iconW, rd, {anchorCcp=ccp(0.5, 0.5),touchNum=4,showFdj=true,childNum=2})
        G_addLb(node, ccp(G_getPx(rewardSp)+iconW/2-5, G_getPy(rewardSp)-iconW/2+5), "x"..rd.num, 20, {anchorCcp=ccp(1, 0), childNum=3})

        hasColReward = coor_col[i] == 1 and (cr_col[i] == nil or cr_col[i] == 0)
        if hasColReward == true then
            G_addScale9Sp(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=10, layerNum=self.layerNum, opacity=0, touchNum=10, callFun=rTouch})
        elseif cr_col[i] == 1 then
            local maskSp = G_addScale9Sp(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(iconW, iconW), {anchorCcp=ccp(0.5, 0.5), childNum=10, opacity=180})
            G_addSp(maskSp, ccp(G_getW(maskSp)/2, G_getH(maskSp)/2), "newUI_check1_2.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        end

        -- 列激活
        if self.selectFlag ~= "1" and newActiveLines and newActiveLines[2] and newActiveLines[2]["l"..i] == 1 then
            -- local activeSp = G_addOneEff(node, ccp(G_getPx(rewardSp), iconY + 260), 9, "ac_rqxt_eff_lineActive", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            -- activeSp:setRotation(90)
            -- G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_itemEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})

            local effSp = G_addSp(node, ccp(G_getPx(rewardSp), iconY + 260), "ac_rqxt_eff_lineActive0.png", {anchorCcp=ccp(0.5, 0.5), scale=1,childNum=4})
            effSp:setRotation(90)
            G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
            local seq1 = G_getImageSequenceAnimate("ac_rqxt_eff_lineActive",0,3,0.1)
            local seq2 = G_getImageSequenceAnimate("ac_rqxt_eff_lineActive",4,9,0.1)
            local function removeSp1()
                effSp:removeFromParentAndCleanup(true)
                effSp = nil
            end
            local function showItemEff()
                G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_rewardEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
            effSp:runAction(G_getActionSequence({CCDelayTime:create(delay2),seq1,CCCallFunc:create(showItemEff),seq2,CCCallFunc:create(removeSp1)}))

            local effSp2 = G_addSp(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), "ac_rqxt_eff_itemEff0.png", {anchorCcp=ccp(0.5, 0.5), scale=1,childNum=4})
            G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)
            local seq = G_getImageSequenceAnimate("ac_rqxt_eff_itemEff",0,9,0.1)
            local function removeSp()
                effSp2:removeFromParentAndCleanup(true)
                effSp2 = nil
            end
            effSp2:runAction(G_getActionSequence({CCDelayTime:create(delay2),seq,CCCallFunc:create(removeSp)}))

            delay2 = delay2 + 0.3
        else
            if hasColReward then
                G_addOneEff(node, ccp(G_getPx(rewardSp), G_getPy(rewardSp)), 9, "ac_rqxt_eff_rewardEff", {childNum=4,startIdx=0,scale=1,delay=0.1,isblend=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            end
        end
    end

    -- 剩余数字
    local lNum = acRqxtVoApi:getLeftNumCount()
    local lb1 = G_addLb(node, ccp(G_SW/2, G_SH-900), getlocal("ac_rqxt_leftNumber", {lNum}), G_getLS(20, 16), {anchorCcp=ccp(0.5, 0.5),childNum=4, fColor=ccc3(227, 139, 105)})

    local function showDetail()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        acRqxtVoApi:showNumberDetailSD(self.layerNum+1)
    end
    G_addSp(lb1, ccp(G_getW(lb1)+2, G_getH(lb1)/2), "ac_rqxt_mirror.png", {anchorCcp=ccp(0, 0.5), touchNum=4, layerNum=self.layerNum, callFun=showDetail})
end

-- 进度宝箱
function acRqxtDialog:refreshTopBoxRed()
    local hasR = acRqxtVoApi:hasTaskR()
    self.boxRed:setVisible(hasR)
end

function acRqxtDialog:refreshUI(oldNums, newNums, isEnterAc, newActiveLines, showBoxActiveEff, lvChange, addInitEff)
    local acVo = acRqxtVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true and G_checkCanRrefreshAfterRequest(self) == true then
        if not self.proNum or G_isNull(self.proNum) or not self.costProp then
        else
            local owned = acRqxtVoApi:getDrawPropNum(self.costProp.key)
            
            self.proNum:setString(owned)
        end

        self:refreshBtn()
        self:refreshTopReward(showBoxActiveEff, lvChange, addInitEff, isEnterAc)
        self:refreshTopBoxRed()

        local needEffGridTb = {} -- 抽奖时需要展示特效的格子位置
        if newNums and oldNums then -- and (#newNums > #oldNums)
            for i = #oldNums + 1, #newNums, 1 do
                local num = acVo.dnums[i]
                local posIdx = acVo.posMap["n"..num]
                if posIdx then
                    needEffGridTb["p"..posIdx] = 1
                end
            end
        end
        self:refreshGridContent(needEffGridTb, isEnterAc, newActiveLines, addInitEff)
    end
end

function acRqxtDialog:tick()
    local vo = acRqxtVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end
end
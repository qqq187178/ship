acQdjmTab1 = commonDialog:new()
-- require "luascript/script/componet/debugNodeTool"
function acQdjmTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    G_ap("public/acXzzz/acXzzzEff") -- 珍宝箱
    G_ap("public/acMmmy/acMmmy1") -- 进度奖励
    G_ap("public/acQdjm/acQdjmEffect") -- 门禁卡
    return nc
end

function acQdjmTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent

    self:initTableView()

    -- if true then
    --     self.debugTool = debugNodeTool:new()
    --     self.debugTool:bind(self.bgLayer, self.layerNum, {btnPos = ccp(G_SW-80,G_SH-300)})
    -- end
    return self.bgLayer
end

function acQdjmTab1:initTableView()
    local tab = {}
    if tab then
        local a = 1
    end

    self.vo = acQdjmVoApi:getAcVo()
    self.drawMax = 5 -- 前端写死
    self.doorLeftPos = ccp(186, G_SH - 532)
    self.doorRightPos = ccp(451, G_SH - 532)
    self.doorLeftOpenPos = ccp(-134, G_SH - 532)
    self.doorRightOpenPos = ccp(773, G_SH - 532)
    self.lockPos = ccp(320, G_SH - 568)
    self.lightLeftPos = ccp(185, G_SH - 563)
    self.lightRightPos = ccp(453, G_SH - 563)
    self.isDoorOpen = false
    self.isDoorAnimating = false

    self.leftDoor = G_addSp(self.bgLayer, self.doorLeftPos, "ac_qdjm_left_door.png", {
        childNum = 0,
        anchorCcp = ccp(0.5, 0.5)
    })
    self.rightDoor = G_addSp(self.bgLayer, self.doorRightPos, "ac_qdjm_right_door.png", {
        childNum = 0,
        anchorCcp = ccp(0.5, 0.5)
    })
    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acQdjm/ac_qdjm_bg.png", ccp(G_SW / 2, G_SH - 79), {
        anchorCcp = ccp(0.5, 1)
    })
    self:initDoorEffects()

    local drawProp = acQdjmVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp, nil, true)[1]

    -- -- 初始化底部区域（抽奖按钮、刷新按钮）
    self:initBottomNode()
    self:refreshCrackDialog()
end

function acQdjmTab1:tick()
end

function acQdjmTab1:updateUI(skipCrackRefresh)
    self.vo = acQdjmVoApi:getAcVo()
    self:refreshProNum()
    self:refreshProgBar()
    self:updateDrawMultBtnState()
    if not skipCrackRefresh then
        self:refreshCrackDialog()
    end
end

-- 点击跳过动画
function acQdjmTab1:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    self.isJumpAni = true

    self:setMaskLayer(false)
    self:updateUI()
end

function acQdjmTab1:setMaskLayer(able)
    if able then
    else
        self.isJumpAni = false
    end
end

-- ==================== 底部区域：抽奖按钮、刷新按钮 ====================
function acQdjmTab1:initBottomNode()
    self.bottomNodeLayer = CCLayer:create()
    self.bottomNodeLayer:setAnchorPoint(ccp(0, 0))
    self.bottomNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.bottomNodeLayer, 3)

    local cfg = self.vo and self.vo.acCfg or acQdjmVoApi:getAcCfg()
    local vo = self.vo

    -- 团结礼包
    if base.tjlb ~= 0 then
        local function jumpFunc()
            if G_checkClickEnable() == false then
                do
                    return
                end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            G_closeAllCommonDialog()
            mainUiQuickBtn:showDailyHappy("tjlb")
        end
        local btn_tjlb, btn_tjlbMenu = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(30, G_SH - 264), "",
            "tjlb_enterIcon.png", "tjlb_enterIcon.png", jumpFunc, {
                anchorCcp = ccp(0, 1),
                childNum = 1
            })
        local enterSp = G_addOneEff(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, G_getH(btn_tjlb) / 2 + 15), 9,
            "ac_xzzz_tjlbEff", {
                anchorCcp = ccp(0.5, 0.5),
                delay = 0.1,
                startIdx = 0,
                blendInfo = {GL_SRC_ALPHA, GL_ONE},
                scale = 1
            })
        local lbBg = G_addSp(btn_tjlb, ccp(G_getW(btn_tjlb) / 2, 27), "common_tjlb_lbBg.png", {
            anchorCcp = ccp(0.5, 1),
            childNum = 2,
            noTouch = true
        })
        G_addLb(lbBg, getCenterPoint(lbBg), getlocal("activity_tjlb_title"), G_getLS(18, 16), {
            anchorCcp = ccp(0.5, 0.5),
            childNum = 3,
            fColor11 = ccc3(255, 227, 122)
        })
    end

    local function showProgSD()
        local function closeCF()
            self:refreshProgBar()
        end
        acQdjmVoApi:showProgSD(self.layerNum + 1, closeCF)
    end
    local progBoxSp = G_addSp(self.bottomNodeLayer, ccp(G_SW - 30, G_SH - 260), "ac_qdjm_jdjl.png", {
        anchorCcp = ccp(1, 1),
        childNum = 1,
        callFun = showProgSD,
        layerNum = self.layerNum,
        touchNum = 3
    })
    AddProgramTimer(progBoxSp, ccp(35, 10), 11, 22, "", "ac_qdjm_jdjl_proBg.png", "ac_qdjm_jdjl_pro.png", 33, 1, 1, nil,
        20, 3)
    self.progProgress = tolua.cast(progBoxSp:getChildByTag(11), "CCProgressTimer")
    local lbBg = G_addSp(progBoxSp, ccp(38, 7), "common_tjlb_lbBg.png", {
        anchorCcp = ccp(0.5, 1),
        childNum = 2,
        noTouch = true
    })
    self.progValueLb = G_addLb(lbBg, getCenterPoint(lbBg), "", 20, {
        anchorCcp = ccp(0.5, 0.5)
    })
    self:refreshProgBar()

    -- 抽奖按钮区域
    local drawBtnCenterY = G_isIPad(103, 103) -- 对齐底部操作区域
    self.drawMultList = acQdjmVoApi:getAcCfg("drawMult") or {}
    if type(self.drawMultList) ~= "table" or #self.drawMultList == 0 then
        self.drawMultList = {1}
    end
    self.curDrawMultIdx = math.min(self.curDrawMultIdx or 1, #self.drawMultList)

    local function getWay()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        if self.parent and self.parent.tabClick then
            self.parent:tabClick(1)
        end
    end

    local resPanelTopY = drawBtnCenterY + 92
    local pbg = G_addSp(self.bottomNodeLayer, ccp(G_SW / 2 + 7, resPanelTopY - 10), "common_numbg.png", {
        anchorCcp = ccp(0.5, 0)
    })
    self.buyBtn = G_addBtn(pbg, self.layerNum, ccp(G_getW(pbg), G_getH(pbg) / 2), "", "newUI_plus1.png",
        "newUI_plus1.png", getWay, {
            anchorCcp = ccp(1, 0.5),
            touchNum = 8,
            scale = 0.5
        })
    local picon = G_addItem(pbg, self.layerNum + 1, ccp(0, G_getH(pbg) / 2), 50, self.costData, {
        isNoBg = true,
        isShowNum = false,
        callFun = nil,
        anchorCcp = ccp(0, 0.5)
    })
    local proNum = G_addLb(pbg, ccp(G_getW(pbg) / 2 + 5, G_getH(pbg) / 2), "", 20, {
        anchorCcp = ccp(0.5, 0.5)
    })
    self.proNum = proNum
    self:refreshProNum()

    local function drawFunc(tag)
        self:onDraw()
    end

    local drawBtn, drawMen, drawLb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(G_SW / 2, drawBtnCenterY),
        getlocal("ac_qdjm_draw_btn"), "ac_qdjm_cj_btn.png", "ac_qdjm_cj_btn.png", drawFunc, {
            anchorCcp = ccp(0.5, 0),
            touchNum = 8,
            scale = 1
        })
    drawLb:setPositionY(drawLb:getPositionY() - 5)
    drawLb:setColor(ccc3(0, 0, 0))

    -- 抽奖记录
    local btnY = drawBtnCenterY + 170
    local function recordFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        acQdjmVoApi:showLogSD(self.layerNum + 1, self)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(G_SW - 22, btnY), "", "adj_icon_record.png",
        "adj_icon_record.png", recordFunc, {
            anchorCcp = ccp(1, 0),
            touchNum = 7,
            childNum = 2
        })
    G_addWrapLb(recordBtn, ccp(G_getW(recordBtn) / 2, 6), getlocal("ac_lpbx_record_title"), G_getLS(16, 14), 130, {
        anchorCcp = ccp(0.5, 1),
        childNum = 1,
        lbType = "center",
        lbTypeV = "top"
    })

    -- 奖励预览
    local function tqFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        acQdjmVoApi:showRewardDialog(self.layerNum)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(35, btnY), "", "common_btn_reward.png",
        "common_btn_reward.png", tqFunc, {
            anchorCcp = ccp(0, 0),
            touchNum = 7,
            childNum = 2
        })
    G_addWrapLb(tqBtn, ccp(G_getW(tqBtn) / 2, 6), getlocal("ac_ryml_tab1"), G_getLS(16, 14), 130, {
        anchorCcp = ccp(0.5, 1),
        childNum = 1,
        lbType = "center",
        lbTypeV = "top"
    })

    -- 跳过动画选项
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acQdjmVoApi:getJumpFlag()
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
        acQdjmVoApi:setJumpFlag(setValue)
    end
    local touchBg = G_addScale9Sp(self.bottomNodeLayer, ccp(G_SW * 0.5, drawBtnCenterY), "BlackAlphaBg.png",
        CCRect(9, 9, 2, 2), CCSizeMake(200, 40), {
            anchorCcp = ccp(0.5, 1),
            opacity = 0,
            touchNum = 2,
            layerNum = self.layerNum,
            callFun = jumpTouch
        })
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg) / 2 - 40, G_getH(touchBg) / 2), "newUI_select2.png", {
        anchorCcp = ccp(0.5, 0.5),
        childNum = 3,
        scale = 0.8
    })
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {
        anchorCcp = ccp(0.5, 0.5),
        childNum = 4,
        scale = 0.8
    })
    G_addLb(touchBg, ccp(G_getPx(showSp1) + G_getW(showSp1) / 2 + 10, G_getPy(showSp1)),
        getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(20, 18), {
            anchorCcp = ccp(0, 0.5),
            childNum = 3
        })

    local temp = acQdjmVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end

    -- 抽奖倍数切换按钮
    local multBtnPosY = drawBtnCenterY + 45
    local multBtnPosX = G_SW - 130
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
    local multBtn = G_addSp(self.bottomNodeLayer, ccp(multBtnPosX, multBtnPosY), "ac_qdjm_btn_type1.png", {
        anchorCcp = ccp(0.5, 0.5),
        childNum = 5,
        layerNum = self.layerNum,
        touchNum = 7,
        callFun = multTouch
    })
    self.drawMultBtn = multBtn
    self.drawMultLb = G_addLb(multBtn, getCenterPoint(multBtn), "", G_getLS(24, 20), {
        anchorCcp = ccp(0.5, 0.5),
        childNum = 1
    })
    self:updateDrawMultBtnState()
end

-- 刷新按钮状态
function acQdjmTab1:refreshBtnState()

end

function acQdjmTab1:refreshProgBar()
    if not self.progProgress or tolua.isnull(self.progProgress) or not self.progValueLb then
        return
    end
    local cfg = self.vo and self.vo.acCfg or acQdjmVoApi:getAcCfg()
    if not cfg or not cfg.progList or #cfg.progList == 0 then
        return
    end
    local vo = self.vo or acQdjmVoApi:getAcVo()
    if not vo then
        return
    end
    local totalLimit = cfg.progList[#cfg.progList].n or 0
    local totalValue = math.min(vo.prog or 0, totalLimit)
    local realValue = vo.prog or 0
    local curValue = totalValue
    local segMax = math.max(1, totalLimit)
    local showMax = totalLimit
    for k, v in ipairs(cfg.progList) do
        if not vo.prd or vo.prd["i" .. k] ~= 1 then
            local prev = cfg.progList[k - 1] and (cfg.progList[k - 1].n or 0) or 0
            if totalValue < v.n then
                curValue = totalValue - prev
                segMax = (v.n or 0) - prev
            else
                curValue = (v.n or 0) - prev
                segMax = (v.n or 0) - prev
            end
            showMax = v.n or showMax
            break
        end
    end
    showMax = math.max(1, showMax)
    local labelCur = math.max(0, realValue)
    local progressPercent = math.min(100, 100 * labelCur / showMax)
    self.progProgress:setPercentage(progressPercent)
    self.progValueLb:setString(labelCur .. "/" .. showMax)
end

function acQdjmTab1:initDoorEffects()
    if self.effectLayer then
        return
    end
    self.effectLayer = CCLayer:create()
    self.bgLayer:addChild(self.effectLayer, 2)
    local effDelay = 0.1
    self.lightLeft = G_addOneEff(self.effectLayer, self.lightLeftPos, 10, "ac_qdjm_eff_gt_", {
        delay = effDelay,
        childNum = 1,
        isblend = false
    })
    self.lightRight = G_addOneEff(self.effectLayer, self.lightRightPos, 10, "ac_qdjm_eff_gt_", {
        delay = effDelay,
        childNum = 1,
        isblend = false,
        scaleX = -1
    })
    self.lockEff = G_addOneEff(self.effectLayer, self.lockPos, 10, "ac_qdjm_eff_lock_", {
        delay = effDelay,
        childNum = 2,
        isblend = false
    })
end

function acQdjmTab1:applyCrackState(isOpen)
    self.isDoorOpen = isOpen and true or false
    self.isDoorAnimating = false
    if self.leftDoor then
        self.leftDoor:setPosition(isOpen and self.doorLeftOpenPos or self.doorLeftPos)
    end
    if self.rightDoor then
        self.rightDoor:setPosition(isOpen and self.doorRightOpenPos or self.doorRightPos)
    end
    if self.bkg then
        self.bkg:setVisible(true)
        self.bkg:setOpacity(isOpen and 0 or 255)
    end
    if self.bottomNodeLayer then
        self.bottomNodeLayer:setVisible(not isOpen)
    end
    if self.crackLayer and G_isNull(self.crackLayer) == false then
        self.crackLayer:setVisible(isOpen)
    end
    local targetOpacity = isOpen and 0 or 255
    if self.lockEff then
        self.lockEff:setOpacity(targetOpacity)
    end
    if self.lightLeft then
        self.lightLeft:setOpacity(targetOpacity)
    end
    if self.lightRight then
        self.lightRight:setOpacity(targetOpacity)
    end
end

function acQdjmTab1:fadeLockLight(duration, delayTime, fadeIn)
    local function runFade(sp)
        if not sp then
            return
        end
        if fadeIn then
            sp:setOpacity(0)
        end
        local fadeAct = fadeIn and CCFadeIn:create(duration) or CCFadeOut:create(duration)
        if delayTime and delayTime > 0 then
            sp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(delayTime), fadeAct))
        else
            sp:runAction(fadeAct)
        end
    end
    runFade(self.lockEff)
    runFade(self.lightLeft)
    runFade(self.lightRight)
end

function acQdjmTab1:playCrackOpenAnim()
    if self.isDoorAnimating then
        return
    end
    if self.isDoorOpen then
        self:showCrackDialog()
        return
    end
    self.isDoorAnimating = true

    if self.leftDoor then
        self.leftDoor:stopAllActions()
        self.leftDoor:setPosition(self.doorLeftPos)
    end
    if self.rightDoor then
        self.rightDoor:stopAllActions()
        self.rightDoor:setPosition(self.doorRightPos)
    end
    if self.bkg then
        self.bkg:stopAllActions()
        self.bkg:setVisible(true)
        self.bkg:setOpacity(255)
    end
    if self.bottomNodeLayer then
        self.bottomNodeLayer:stopAllActions()
        self.bottomNodeLayer:setVisible(true)
    end
    if self.lockEff then
        self.lockEff:setOpacity(255)
    end
    if self.lightLeft then
        self.lightLeft:setOpacity(255)
    end
    if self.lightRight then
        self.lightRight:setOpacity(255)
    end

    self:fadeLockLight(0.5, 0, false)

    local function showCrack()
        self:showCrackDialog()
        if self.crackDialog and self.crackDialog.refreshView then
            self.crackDialog:refreshView()
        end
    end
    if self.bgLayer then
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5), CCCallFunc:create(showCrack)))
        local finishCall = CCCallFunc:create(function()
            self.isDoorOpen = true
            self.isDoorAnimating = false
        end)
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.5), finishCall))
    end

    local openLeft = CCEaseSineOut:create(CCMoveTo:create(1.0, self.doorLeftOpenPos))
    local openRight = CCEaseSineOut:create(CCMoveTo:create(1.0, self.doorRightOpenPos))
    if self.leftDoor then
        self.leftDoor:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5), openLeft))
    end
    if self.rightDoor then
        self.rightDoor:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.5), openRight))
    end
    if self.bottomNodeLayer then
        self.bottomNodeLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.75), CCHide:create()))
    end
    if self.bkg then
        self.bkg:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.0), CCFadeOut:create(0.5)))
    end
end

function acQdjmTab1:playCrackCloseAnim(callBack, reward)
    if self.isDoorAnimating then
        return
    end
    if not self.isDoorOpen then
        if callBack then
            callBack()
        end
        return
    end
    self.isDoorAnimating = true

    if reward then
        FormatItem2(reward, true, true)
    end

    if self.bkg then
        self.bkg:stopAllActions()
        self.bkg:setVisible(true)
        self.bkg:setOpacity(0)
        self.bkg:runAction(CCFadeIn:create(0.5))
    end
    if self.leftDoor then
        self.leftDoor:stopAllActions()
        self.leftDoor:runAction(CCEaseSineIn:create(CCMoveTo:create(1.0, self.doorLeftPos)))
    end
    if self.rightDoor then
        self.rightDoor:stopAllActions()
        self.rightDoor:runAction(CCEaseSineIn:create(CCMoveTo:create(1.0, self.doorRightPos)))
    end
    if self.bottomNodeLayer then
        self.bottomNodeLayer:stopAllActions()
        self.bottomNodeLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.75), CCShow:create()))
    end
    -- 反向节奏：锁/光条在 1.0-1.5s 渐显
    self:fadeLockLight(0.5, 1.0, true)

    if self.bgLayer then
        local finishCall = CCCallFunc:create(function()
            self.isDoorOpen = false
            self.isDoorAnimating = false
            if callBack then
                callBack()
            end
        end)
        self.bgLayer:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(1.5), finishCall))
    end
end

function acQdjmTab1:refreshCrackDialog()
    if self.isDoorAnimating then
        return
    end
    -- 检查是否有活跃的抽奖轮次
    local hasActiveRound = self:hasActiveCrackRound()

    if hasActiveRound then
        self:showCrackDialog()
        if self.crackDialog and self.crackDialog.refreshView then
            self.crackDialog:refreshView()
        end
        if not self.isDoorOpen then
            self:applyCrackState(true)
        end
    else
        if self.isDoorOpen then
            return
        end
        self:removeCrackDialog()
    end
end

-- 检查是否有活跃的抽奖轮次（lresult存在且btnlist有效）
function acQdjmTab1:hasActiveCrackRound()
    if not self.vo or not self.vo.lresult then
        return false
    end
    -- lresult为空表时表示没有活跃轮次
    if next(self.vo.lresult) == nil then
        return false
    end
    local btnlist = self.vo.lresult.btnlist
    if type(btnlist) ~= "table" or #btnlist == 0 then
        return false
    end
    return true
end

function acQdjmTab1:showCrackDialog()
    if self.crackLayer and G_isNull(self.crackLayer) == false then
        self.crackLayer:setVisible(true)
        return
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acQdjmCrackDialog"
    local crackDialog = acQdjmCrackDialog:new()
    local crackLayer = crackDialog:init(self.layerNum + 1, self)
    self.bgLayer:addChild(crackLayer, -1)
    self.crackDialog = crackDialog
    self.crackLayer = crackLayer
end

function acQdjmTab1:removeCrackDialog()
    if self.crackDialog and self.crackDialog.dispose then
        self.crackDialog:dispose()
    elseif self.crackLayer and G_isNull(self.crackLayer) == false then
        self.crackLayer:removeFromParentAndCleanup(true)
    end
    self.crackLayer = nil
    self.crackDialog = nil
end

function acQdjmTab1:onCrackFinished(reward)
    local function finish()
        self:removeCrackDialog()
        -- 更新其他UI元素（服务器已清空lresult，refreshCrackDialog不会重新显示）
        self:updateUI()
    end
    self:playCrackCloseAnim(finish, reward)
end

function acQdjmTab1:isDrawMultEnabled()
    if not self.drawMultList or #self.drawMultList <= 1 then
        return false
    end
    local limit = acQdjmVoApi:getAcCfg("multLimit") or 0
    if limit <= 0 then
        return true
    end
    local vo = self.vo or acQdjmVoApi:getAcVo()
    local progValue = vo and vo.prog or 0
    return progValue >= limit
end

function acQdjmTab1:getCurrentDrawMultIdx()
    local cfg = self.drawMultList or {}
    if not self.curDrawMultIdx or self.curDrawMultIdx < 1 then
        self.curDrawMultIdx = 1
    end
    if #cfg > 0 and self.curDrawMultIdx > #cfg then
        self.curDrawMultIdx = #cfg
    end
    return self.curDrawMultIdx
end

function acQdjmTab1:getDrawMultIndexByValue(multValue)
    if not multValue or not self.drawMultList then
        return nil
    end
    for idx, value in ipairs(self.drawMultList) do
        if tonumber(value) == tonumber(multValue) then
            return idx
        end
    end
    return nil
end

function acQdjmTab1:switchDrawMult()
    if not self:isDrawMultEnabled() then
        return
    end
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

function acQdjmTab1:updateDrawMultBtnState()
    if not self.drawMultBtn then
        return
    end
    local isVisible = self:isDrawMultEnabled()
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
        self.drawMultLb:setString("X" .. (multValue or 1))
        local centerPos = ccp(G_getW(self.drawMultBtn) / 2 + 3, G_getH(self.drawMultBtn) / 2)
        self.drawMultLb:setPosition(centerPos)
    end
    self:refreshProNum()
end

function acQdjmTab1:refreshProNum()
    if not self.proNum or tolua.isnull(self.proNum) or not self.costData then
        return
    end
    local owned = acQdjmVoApi:getProNum(self.costData.key)
    local multValue = 1
    if self.drawMultBtn and self.drawMultBtn:isVisible() and self:isDrawMultEnabled() then
        multValue = (self.drawMultList and self.drawMultList[self:getCurrentDrawMultIdx()]) or 1
    end
    local consume = (self.costData.num or 1) * (multValue or 1)
    self.proNum:setString(owned .. "/" .. consume)
end

function acQdjmTab1:onDraw()
    if G_checkClickEnable() == false then
        return
    end
    base.setWaitTime = G_getCurDeviceMillTime()

    local drawIdx = 1
    local multValue = 1
    if self.drawMultBtn and self.drawMultBtn:isVisible() and self:isDrawMultEnabled() then
        drawIdx = self:getCurrentDrawMultIdx()
        multValue = (self.drawMultList and self.drawMultList[drawIdx]) or 1
    end
    if self.costData then
        local owned = acQdjmVoApi:getProNum(self.costData.key)
        local consume = (self.costData.num or 1) * (multValue or 1)
        if owned < consume then
            G_showTipsDialog(getlocal("noenough_prop1"))
            return
        end
    end
    -- 后端接口参数: type 对应配置 drawMult 的索引
    local drawType = drawIdx

    local jumpFlag = tonumber(acQdjmVoApi:getJumpFlag()) or 0
    local autoValue = jumpFlag == 1 and 1 or nil

    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            if sData.data then
                if G_checkCanRrefreshAfterRequest(self, {
                    layerType = "CCLayer"
                }) == true then
                    acQdjmVoApi:updateData(sData.data.qdjm)
                    -- 检查是否跳过动画
                    local qData = sData.data.qdjm or {}
                    if qData.reward then
                        FormatItem2(qData.reward, true, true)
                    end
                    local temp = acQdjmVoApi:getJumpFlag()
                    local skipFlag = temp == nil or temp == "" or tonumber(temp) == 0
                    if skipFlag then
                        self:updateUI(true)
                        self:playCrackOpenAnim()
                    else
                        -- 跳过动画，直接显示奖励和刷新界面
                        self:updateUI()
                    end
                end
            end
        else
            self:setMaskLayer(false)
        end
    end
    -- 调用后端接口抽奖
    socketHelper:qdjm_lottery(drawType, autoValue, callback)
end

-- 销毁
function acQdjmTab1:dispose()
    G_rj("public/acQdjm/ac_qdjm_bg.png")
    G_rp("public/acXzzz/acXzzzEff") -- 珍宝箱
    G_rp("public/acMmmy/acMmmy1")
    G_rp("public/acQdjm/acQdjmEffect")
    self:removeCrackDialog()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

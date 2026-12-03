acBzldTab1=commonDialog:new()

function acBzldTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_ap("public/acFsjnl/acFsjnlImage1")  
    G_ap("public/acMmpy/acMmpy")    --道具数量的小底图
    G_ap("public/seaDrillWar/seaDrillWar")
    return nc
end 

function acBzldTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.qbNodeList = {}
    self.btnArr = {}
    self.isJumpAni = false  --是否跳过动画
    self.recordReward = {}
    self.cReward = {}
    self:initTableView()
    return self.bgLayer
end

function acBzldTab1:initTableView()

    --道具
    self.vo = acBzldVoApi:getAcVo()
    self.oldLvl = self.vo.lvl or 1
    local drawProp = acBzldVoApi:getAcCfg("drawProp")
    self.costData = FormatItem(drawProp,nil,true)[1]
    self.drawMax = acBzldVoApi:getAcCfg("drawMax")

    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acBzld/ac_bzld_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})
    self.sm_eff = G_addSp(self.bkg,ccp(G_SW/2,G_getH(self.bkg) - 487),"ac_bzld_eff_sm.png", {childNum = 2,anchorCcp=ccp(0.5,0.5)})
    G_setBlendFunc(self.sm_eff, GL_SRC_ALPHA, GL_ONE)

    -- 启动旋转动画（参考 satelliteDialog:circleAction）

    -- self.oldGkNum = self.vo.c

    -- self:initMidNode()
    self:initBottomNode()

     --屏蔽层
    local function maskfunc()
        self:clickMaskFunc()
    end
    local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),maskfunc)
    maskLayer:setTouchPriority(-(self.layerNum)*20-5)
    maskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    maskLayer:setVisible(false)
    maskLayer:setOpacity(0)
    maskLayer:setPosition(ccp(9999,0))
    maskLayer:setAnchorPoint(ccp(0,0))
    self.bgLayer:addChild(maskLayer,99)
    self.maskLayer = maskLayer
end

function acBzldTab1:tick()
end

function acBzldTab1:updateUI(effect)
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.vo = acBzldVoApi:getAcVo()

    self:refreshProNum()

    self:refreshBtnState()
end

--点击跳过
function acBzldTab1:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    self.vo = acBzldVoApi:getAcVo()
    self.isJumpAni = true
    self:setMaskLayer(false)

    -- 停止旋转动画
    if self.sm_eff then
        self.sm_eff:stopAllActions()
        self.sm_eff:setRotation(0)
    end

    -- 移除所有红点
    if self.redDotList then
        for _, dot in pairs(self.redDotList) do
            if dot.sp and G_isNull(dot.sp) == false then
                dot.sp:stopAllActions()
                dot.sp:removeFromParentAndCleanup(true)
            end
        end
        self.redDotList = nil
    end

    self:updateUI(false)
    self:showReward()
end

function acBzldTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0,0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999,0))
    end
end

function acBzldTab1:refreshProNum()
    self.proNum:setString(acBzldVoApi:getProNum(self.costData.key))

    local npm = acBzldVoApi:getNextLevelProp()
    self.lddj_lb:setString(getlocal("ac_bzld_ld_lv",{self.vo.lvl or 1}))
    if npm then
        self.lddj_tips:setString(getlocal("ac_bzld_ld_tips",{npm}))
    else
        self.lddj_tips:setVisible(false)
    end
end

function acBzldTab1:refreshBtnState()
    local pnum = acBzldVoApi:getProNum(self.costData.key)
    for k, v in pairs(self.btnArr) do
        local able = k == 1 and (pnum >= 1) or (pnum >= self.drawMax)
        -- v.btn:setEnabled(able)
        v.lb:setColor(able and G_ColorWhite or G_ColorRed)
    end
end

function acBzldTab1:initBottomNode()
    if self.bottomNodeLayer and  G_isNull(self.bottomNodeLayer) == false then
        self.bottomNodeLayer:removeFromParentAndCleanup(true)
        self.bottomNodeLayer = nil
    end

    if self.openBtn and  G_isNull(self.openBtn) == false then
        self.openBtn:removeFromParentAndCleanup(true)
        self.openBtn = nil
    end
   
    self.bottomNodeLayer = CCLayer:create()
    self.bottomNodeLayer:setAnchorPoint(ccp(0,0))
    self.bottomNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.bottomNodeLayer,1)

    local lddj_f = G_addSp(self.bottomNodeLayer, ccp(G_SW / 2, G_SH - 224), "ac_bzld_lddj_f.png", {anchorCcp = ccp(0.5,1)})
    self.lddj_lb = G_addWrapLb(lddj_f, getCenterPoint(lddj_f), getlocal("ac_bzld_ld_lv",{1}), G_getLS(20,18), 300, {lbType = "center", anchorCcp = ccp(0.5,0.5)})
    self.lddj_tips = G_addWrapLb(lddj_f,ccp(G_getCx(lddj_f), -22), getlocal("ac_bzld_ld_tips",{999}), G_getLS(20,18), 300, {lbType = "center", anchorCcp = ccp(0.5,0.5)})

    local function getWay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acBzldVoApi:showBuyPropSD(self.layerNum,function()
            self:refreshProNum()
            self:refreshBtnState()
        end)
    end
    local pbg = G_addSp(self.bottomNodeLayer,ccp(G_SW - 20,G_SH - 233),"ac_mmpy_numbg.png",{layerNum = self.layerNum,scale = 1,anchorCcp = ccp(1,1)})
    self.buyBtn = G_addBtn(pbg, self.layerNum, ccp(G_getW(pbg),G_getH(pbg) / 2), "", "newUI_plusBtn.png", "newUI_plusBtn.png", getWay, {anchorCcp=ccp(1,0.5), touchNum=8})
    local picon= G_addItem(pbg,self.layerNum +1,ccp(0,G_getH(pbg) / 2),50,self.costData,{isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
    -- picon:setOpacity(0)
    local proNum = G_addLb(pbg,getCenterPoint(pbg),"100",20,{anchorCcp = ccp(0.5,0.5)})
    self.proNum = proNum

    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
       
        local pnum = acBzldVoApi:getProNum(self.costData.key)
        local snum = self.costData.num * tonumber(tag)
        if pnum < snum then
            acBzldVoApi:showBuyPropSD(self.layerNum,function()
                self:refreshProNum()
                self:refreshBtnState()
            end)
            do return end
        end

        local idx = tag == 1 and 1 or self.drawMax
        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acBzldVoApi:updateData(sData.data.bzld)
                        local temp = acBzldVoApi:getJumpFlag()
                        if temp == nil or temp == "" or tonumber(temp) == 0 then
                             if sData.data.bzld.reward then
                                -- 根据抽奖次数（单抽 / 多抽）启动对应数量的红点
                                self:startRotateAnimation(idx)
                                self.recordReward = G_clone(sData.data.bzld.reward)
                            end
                        else
                            if sData.data.bzld.reward then
                                FormatItem2(sData.data.bzld.reward, true, true)
                                self:updateUI()
                                -- 检测等级是否升级，如果升级则弹出升级奖励弹窗
                                self:checkLevelUpAndShowReward()
                            end
                        end
                    end
                end
            else
                self:setMaskLayer(false)
            end
        end
        socketHelper:bzld_lottery(idx,callback)
    end
  
    local by = G_isIPad(50,140)
    local btnScale = 1
    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or self.drawMax
        local x = isOne and G_SW / 2 - 35 - 105 or G_SW / 2 + 35 + 105
        local bstr = isOne and "newUI_btn4.png" or "newUI_btn5.png"
        local oneBtn,bnu,blb = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(x,by), getlocal("ac_bzld_logTitle",{num}), bstr, bstr, drawFunc, {fsize=G_getLS(20, 18),tag = num,anchorCcp=ccp(0.5,0)})
       
        local node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 18), {
            anchorCcp = ccp(0.5, 0.5),
        })

        local rd = G_addItem(node_gem, self.layerNum +1,ccp(0,G_getH(node_gem) / 2),50,self.costData,{isNoBg = true,isShowNum = false,callFun = nil,anchorCcp = ccp(0,0.5)})
        -- rd:setOpacity(0)
        local ctLb = G_addLb(node_gem, ccp(G_getW(rd,true) + 5,G_getH(node_gem) / 2), self.costData.num * num ,G_getLS(20,20),{anchorCcp=ccp(0,0.5)})

        local mW = G_getW(ctLb, true) + G_getW(rd,true) + 5
        node_gem:setContentSize(CCSizeMake(mW, 1))
        node_gem:setPositionX(G_getW(oneBtn) * 0.5)
        node_gem:setAnchorPoint(ccp(0.5, 0.5))
        -- blb:setPositionY(blb:getPositionY() + 20)
        self.btnArr[i] = {btn= oneBtn,lb = ctLb}
    end

    --抽奖记录
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end

        local function callback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret == true then
                if sData.data then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        require "luascript/script/game/scene/gamedialog/activityAndNote/bzld/acBzldLogSD"
                        local td=acBzldLogSD:new()
                        local params = {cellTitle = "ac_bzld_logTitle",layerNum=self.layerNum + 1, parent=self, titleStr=getlocal("ac_lpbx_record_title"), width=530, height=650, logList=sData.data.log}
                        td:init(params)
                    end
                end
            end
        end
        socketHelper:bzld_getlog(callback)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(8, G_SH - 318),"","ac_common_img2.png","ac_common_img2.png",recordFunc,{anchorCcp=ccp(0,1), touchNum=7,childNum = 2})

    --奖励预览
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acBzldVoApi:showRewardDialog(self.layerNum)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(8, G_SH - 239),"","seaDrillWar_reward1.png","seaDrillWar_reward1.png",tqFunc,{anchorCcp=ccp(0,1), touchNum=7,childNum = 2})


     -- 跳过动画
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acBzldVoApi:getJumpFlag()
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
        acBzldVoApi:setJumpFlag(setValue)
    end
    local oy = G_isIPad(20,45)
    local touchBg = G_addScale9Sp(self.bgLayer, ccp(G_SW*0.5,by - oy ), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 50), {anchorCcp=ccp(0.5, 0.5), opacity=0, touchNum=2, layerNum=self.layerNum, callFun=jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg)/2-40, G_getH(touchBg)/2), "newUI_select2.png", {anchorCcp=ccp(0.5, 0.5), childNum=3, scale=0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp=ccp(0.5, 0.5), childNum=4, scale=0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1)+G_getW(showSp1)/2+10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(18, 18), {anchorCcp=ccp(0,0.5), childNum=3})

    local temp = acBzldVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end
end

function acBzldTab1:showReward()
     if self.recordReward then
        FormatItem2(self.recordReward, true, true)
        self.recordReward = {}
    end

    -- 检测等级是否升级，如果升级则弹出升级奖励弹窗
    self:checkLevelUpAndShowReward()
end

-- 检测雷达等级是否升级，如果升级则显示升级奖励弹窗
function acBzldTab1:checkLevelUpAndShowReward()
    self.vo = acBzldVoApi:getAcVo()
    local newLvl = self.vo.lvl or 1

    -- -- 如果等级发生变化（升级）
    if newLvl > self.oldLvl then
        -- 弹出升级奖励弹窗
        acBzldVoApi:showUpRewardDialog(self.layerNum, newLvl)
        -- 更新 oldLvl 为新等级
        self.oldLvl = newLvl
    end
end

function acBzldTab1:dispose()
    G_rp("public/seaDrillWar/seaDrillWar")
    G_rp("public/acFsjnl/acFsjnlImage1")
    G_rp("public/acMmpy/acMmpy")    --道具数量的小底图
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

function acBzldTab1:buyItem()
    local buyLimit = acBzldVoApi:getAcCfg("buyLimit")
    local onePrice = acBzldVoApi:getAcCfg("buyCost")
    local maxNum
    local proNum = playerVoApi:getGems()
    local canNum = math.floor(proNum / onePrice)

    local function gotoPayHandler()
        G_goToDialog("gb", self.layerNum + 1, true)
    end
    
    if canNum == 0 then 
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),gotoPayHandler,getlocal("dialog_title_prompt"),getlocal("alliance_createAllianceNoGem"),nil,self.layerNum+1,nil,nil,nil,getlocal("confirm"),getlocal("cancel"))
        return 
    end

    if buyLimit then
        maxNum = buyLimit - acBzldVoApi:getBNum() 
    else
        maxNum = canNum
    end
    maxNum = maxNum > canNum and canNum or maxNum
    if maxNum <= 0 then
        G_showTipsDialog(getlocal("noenough_prop1"))
        return 
    end
    local function confirmFunc(selectNum)
        local function callback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.bzld then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acBzldVoApi:updateData(sData.data.bzld)
                    FormatItem2(sData.data.reward, true, true)
                    playerVoApi:setGems(playerVoApi:getGems() - selectNum * onePrice)
                    self:refreshProNum()
                    self:refreshBtnState()
                end
            end
        end
        socketHelper:mmpy_buy(selectNum,callback)
    end
    local params = {} -- newSmall的基础参数
    params.layerNum = self.layerNum + 1
    params.titleStr = " "
    params.width = 540
    params.height = 500
    params.jpgBg = true

    params.dataTb = {} -- newSmall的特殊处理参数
    params.dataTb.selectCallBack = confirmFunc
    params.dataTb.item = self.costData
    params.dataTb.btn = { pic = "newGrayBtn.png", str = getlocal("buy")}
    params.dataTb.selectMax = maxNum
    params.dataTb.selectMin = params.dataTb.selectMax > 0 and 1 or params.dataTb.selectMax
    params.dataTb.costItem = FormatItem({u={{gem=onePrice,index=1}}})
    G_showSelectNumNewSD(params)
end

-- 启动旋转动画（参考 satelliteDialog:circleAction）
-- drawNum: 本次抽奖次数（1：单抽；self.drawMax：多抽，例如 5 连抽）
function acBzldTab1:startRotateAnimation(drawNum)
    if not self.sm_eff then
        return
    end

    -- 启用屏蔽层，允许点击跳过动画
    self:setMaskLayer(true)

    -- 每圈 2 秒，总共两圈
    local oneRoundTime = 2
    self.sm_eff:stopAllActions()

    -- ⭐ 重置扫光角度到初始位置，确保每次动画都从固定角度开始
    -- 这样 delay 计算才能准确对应扫光划过红点的时机
    self.sm_eff:setRotation(0)

    -- 定义扫光中心（和 sm_eff 位置对齐），用于极坐标定位
    local sweepCenter = ccp(G_SW/2, G_getPy(self.bkg) - 487)

    -- 清理上一次的红点
    if self.redDotList then
        for _, dot in pairs(self.redDotList) do
            if dot.sp and G_isNull(dot.sp) == false then
                dot.sp:stopAllActions()
                dot.sp:removeFromParentAndCleanup(true)
            end
        end
    end
    self.redDotList = {}

    local radius = G_getW(self.sm_eff) / 2
    local minRadius = radius * 0.3
    local maxRadius = radius * 0.6

    -- 为了让多个随机点在圆环内分布更均匀，并减少重叠，记录已生成点用于间距检查
    local existPoints = {}
    local minDist = radius * 0.18  -- 最小间距，可按观感调整

    local num = drawNum or 1
    if num < 1 then num = 1 end

    -- 角速度（参考 satelliteDialog）
    local angleSpeed = 360 / oneRoundTime

    -- 在整圆内随机出 num 个点，并为每个点创建一个红点与对应的延时
    for i = 1, num do
        local angle, rad, randomRadius, offsetX, offsetY

        -- 多次尝试，尽量避免与已有点过近
        for try = 1, 20 do
            angle = math.random(0, 359) -- 整圆 0~359 度
            rad = angle * math.pi / 180

            -- 使用平方半径插值，使得在圆环内分布更接近均匀
            local t = math.random()
            local r2 = minRadius * minRadius + t * (maxRadius * maxRadius - minRadius * minRadius)
            randomRadius = math.sqrt(r2)

            offsetX = math.cos(rad) * randomRadius
            offsetY = math.sin(rad) * randomRadius

            local px = offsetX
            local py = offsetY
            local ok = true
            for _, p in ipairs(existPoints) do
                local dx = px - p.x
                local dy = py - p.y
                if (dx * dx + dy * dy) < (minDist * minDist) then
                    ok = false
                    break
                end
            end
            if ok then
                table.insert(existPoints, {x = px, y = py})
                break
            end
        end

        -- 直接用扫光中心 + 极坐标偏移得到红点在 bkg 上的位置（不再通过 sm_eff 坐标转换）
        local redDotPosInBkg = ccp(sweepCenter.x + offsetX, sweepCenter.y + offsetY)

        local redDot = CCSprite:createWithSpriteFrameName("ac_bzld_eff_red.png")
        redDot:setAnchorPoint(ccp(0.5, 0.5))
        redDot:setPosition(redDotPosInBkg)
        redDot:setOpacity(0)

        -- 红点挂到 bkg，层级在 sm_eff 之下
        -- local z = self.sm_eff:getZOrder() - 1
        self.bkg:addChild(redDot, 1)

        -- ⭐ 参考 satelliteDialog 的象限判断逻辑计算 delay
        -- satelliteDialog 中的坐标系：
        --   realOffsetX: 右为正，左为负
        --   realOffsetY: 下为正，上为负（已反转，if offsetY > 0 then realOffsetY = realOffsetY * -1）
        -- acBzldTab1 中的坐标系（数学坐标系）：
        --   offsetX: 右为正，左为负
        --   offsetY: 上为正，下为负
        -- 所以需要将 offsetY 反转后再进行象限判断
        local realOffsetX = offsetX
        local realOffsetY = -offsetY  -- Y 轴反转：数学坐标系 → 屏幕坐标系

        local angle2 = angle
        local moveAngle = nil

        -- 根据象限判断扫光需要旋转的角度（参考 satelliteDialog:589-596）
        -- 扫光从 0° 开始（指向右侧），顺时针旋转
        if realOffsetX >= 0 and realOffsetY > 0 then      -- 屏幕坐标系：右下
            moveAngle = 90 - angle2
        elseif realOffsetX < 0 and realOffsetY > 0 then   -- 屏幕坐标系：左下
            moveAngle = 90 * 3 + angle2
        elseif realOffsetX >= 0 and realOffsetY <= 0 then -- 屏幕坐标系：右上
            moveAngle = 90 + angle2
        elseif realOffsetX < 0 and realOffsetY <= 0 then  -- 屏幕坐标系：左上
            moveAngle = 90 * 3 - angle2
        end

        -- 确保 moveAngle 在 0-360 范围内
        if moveAngle then
            moveAngle = moveAngle % 360
        else
            moveAngle = 0
        end

        local passTime = moveAngle / angleSpeed

        -- 每个红点各自控制“被扫到时”开始渐隐渐显循环
        local arr = CCArray:create()
        arr:addObject(CCDelayTime:create(passTime))
        arr:addObject(CCCallFunc:create(function()
            if redDot and G_isNull(redDot) == false then
                redDot:stopAllActions()
                local fadeIn = CCFadeTo:create(0.4, 255)
                local fadeOut = CCFadeTo:create(0.4, 80)
                local seq = CCSequence:createWithTwoActions(fadeIn, fadeOut)
                redDot:runAction(CCRepeatForever:create(seq))
            end
        end))
        redDot:runAction(CCSequence:create(arr))

        table.insert(self.redDotList, {sp = redDot})
    end

    -- 第一圈：纯旋转
    local rotateRound1 = CCRotateBy:create(oneRoundTime, 360)
    -- 第二圈：纯空转
    local rotateRound2 = CCRotateBy:create(oneRoundTime, 360)

    -- 两圈结束后的回调：移除红点、飘奖励并刷新界面
    local finishCall = CCCallFunc:create(function()
        self:finishRotateAnimation()
    end)

    local seq = G_getActionSequence({rotateRound1, rotateRound2, finishCall})
    self.sm_eff:runAction(seq)
end

-- 两圈旋转结束后：飘奖励并刷新界面
function acBzldTab1:finishRotateAnimation()
    -- 第二圈结束后，先移除所有红点
    if self.redDotList then
        for _, dot in pairs(self.redDotList) do
            if dot.sp and G_isNull(dot.sp) == false then
                dot.sp:stopAllActions()
                dot.sp:removeFromParentAndCleanup(true)
            end
        end
    end
    self.redDotList = nil

    -- 关闭屏蔽层
    self:setMaskLayer(false)

    if self.recordReward then
        FormatItem2(self.recordReward, true, true)
    end
    self:updateUI()

    if self.sm_eff then
        self.sm_eff:setRotation(0)
    end

    -- 检测等级是否升级，如果升级则弹出升级奖励弹窗
    self:checkLevelUpAndShowReward()
end

-- 停止旋转动画
function acBzldTab1:stopRotateAnimation()
    if self.sm_eff then
        self.sm_eff:stopAllActions()
    end
end


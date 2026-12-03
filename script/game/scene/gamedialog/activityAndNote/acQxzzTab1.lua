acQxzzTab1 = commonDialog:new()

function acQxzzTab1:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    return nc
end

function acQxzzTab1:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    self.weaponSlots = {}    -- 3个枪械展示位
    self.partNumLabels = {}  -- 零件数量标签
    self.isJumpAni = false   -- 是否跳过动画
    self.recordReward = {}   -- 记录奖励

    self:initTableView()
    return self.bgLayer
end

function acQxzzTab1:initTableView()
    self.vo = acQxzzVoApi:getAcVo()
    self.drawMax = 5 -- 前端写死
  
    self.bkg = G_addSp_noPlist(self.bgLayer, "public/acQxzz/ac_qxzz_bg.jpg", ccp(G_SW / 2,G_SH-79), {anchorCcp=ccp(0.5,1)})


    -- -- 初始化中部区域（3个枪械展示位 + 机械臂）
    self:initMidNode()

    -- -- 初始化底部区域（抽奖按钮、刷新按钮）
    self:initBottomNode()

    -- 初始化特效区域（机械臂）
    self:initEffectNode()

    -- 屏蔽层（用于抽奖动画期间）
    local function maskfunc()
        self:clickMaskFunc()
    end
    local maskLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), maskfunc)
    maskLayer:setTouchPriority(-(self.layerNum) * 20 - 5)
    maskLayer:setContentSize(CCSizeMake(G_SW, G_SH))
    maskLayer:setVisible(false)
    maskLayer:setOpacity(0)
    maskLayer:setPosition(ccp(9999, 0))
    maskLayer:setAnchorPoint(ccp(0, 0))
    self.bgLayer:addChild(maskLayer, 99)
    self.maskLayer = maskLayer
end

function acQxzzTab1:tick()
end

function acQxzzTab1:updateUI()
    self.vo = acQxzzVoApi:getAcVo()
    self:refreshWeaponSlots()
    self:refreshBtnState()
    self:refreshPropDisplay()
end

-- 点击跳过动画
function acQxzzTab1:clickMaskFunc()
    if self.isJumpAni then
        return
    end
    self.isJumpAni = true
    -- 停止特效层上的所有延迟动作，防止动画继续播放
    if self.effectNodeLayer then
        self.effectNodeLayer:stopAllActions()
    end
    -- 清除临时特效（使用tag标记的特效精灵）
    self:clearTempEffects()
    self:setMaskLayer(false)
    self:resetArmState()  -- 恢复机械臂到初始状态
    -- 恢复武器槽可见状态
    self:resetWeaponSlotVisible()
    self:updateUI()
    -- 显示抽奖奖励或组装奖励
    self:showReward()
    self:showAssembleReward()
end

-- 清除临时特效（不包括机械臂）
function acQxzzTab1:clearTempEffects()
    if self.effectNodeLayer then
        local children = self.effectNodeLayer:getChildren()
        if children then
            local toRemove = {}
            for i = 0, children:count() - 1 do
                local child = children:objectAtIndex(i)
                -- 不是机械臂的都清除
                if child ~= self.leftJxb and child ~= self.rightJxb then
                    table.insert(toRemove, child)
                end
            end
            for _, child in ipairs(toRemove) do
                child:stopAllActions()
                child:removeFromParentAndCleanup(true)
            end
        end
    end
end

function acQxzzTab1:setMaskLayer(able)
    self.maskLayer:setVisible(able)
    if able then
        self.maskLayer:setPosition(ccp(0, 0))
    else
        self.isJumpAni = false
        self.maskLayer:setPosition(ccp(9999, 0))
    end
end

-- ==================== 中部区域：3个枪械展示位 + 机械臂 ====================
function acQxzzTab1:initMidNode()
    self.midNodeLayer = CCLayer:create()
    self.midNodeLayer:setAnchorPoint(ccp(0, 0))
    self.midNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.midNodeLayer, 1)

    self.weaponBg = G_addSp_noPlist(self.midNodeLayer, "public/acQxzz/ac_qxzz_banner.png", ccp(G_SW / 2,G_SH-95), {anchorCcp=ccp(0.5,1)})

    local pbg = G_addScale9Sp(self.weaponBg, ccp(G_SW/2,G_getH(self.weaponBg) - 108), "ac_qxzz_pro_sc9.png", CCRect(9,9,2,2), CCSizeMake(596, 32), {anchorCcp=ccp(0.5,1),tag=101})

    -- 创建5个道具数量展示
    self:initPropDisplay(pbg)

    -- local lddj_f = G_addSp(self.midNodeLayer, ccp(G_SW / 2, G_SH - 205), "ac_qxzz_banner_t.png", {anchorCcp = ccp(0.5,1)})
    -- local lddj_lb = G_addWrapLb(lddj_f, getCenterPoint(lddj_f), getlocal("ac_qxzz_tips"), G_getLS(20,18), 383, {fColor = ccc3(102,204,255),lbType = "center", anchorCcp = ccp(0.5,0.5)})

    -- 刷新按钮
    local refreshCost = acQxzzVoApi:getRefreshCost()
    local function refreshFunc()
        if G_checkClickEnable() == false then
            return
        end
        base.setWaitTime = G_getCurDeviceMillTime()
        if acQxzzVoApi:isRewardTime(true) then
            do return end
        end

        -- 检查钻石是否足够
        if playerVoApi:getGems() < refreshCost then
            G_showTipsDialog(getlocal("notEnoughGem"))
            return
        end

        local function sureFun()
            self:onRefreshWeapons()
        end

        local params = {}
        params.content = getlocal("ac_qxzz_sureTip", {refreshCost})
        params.name = "ac_qxzz_refresh"
        if G_checkNeedPrompt(params.name) == true then
            G_showDailyPromptSmallDialog(self.layerNum + 1, params, sureFun)
        else
            sureFun()
        end
    end
    local refreshBtn = G_addBtn(self.midNodeLayer, self.layerNum, ccp(G_SW- 11,G_SH - 223), "", "ac_qxzz_btn_refresh.png", "ac_qxzz_btn_refresh.png", refreshFunc, {anchorCcp = ccp(1,1)})

    --回收零件
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acQxzzVoApi:showRecycleDialog(self.layerNum,function ()
            self:updateUI()
        end)
    end
    local hsBtn = G_addBtn(self.weaponBg,self.layerNum, ccp(G_SW - 9, -21),"","ac_qxzz_btn_ljhs.png","ac_qxzz_btn_ljhs.png",tqFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})
    local bf = G_addSp(hsBtn,ccp(G_getCx(hsBtn),-13),"ac_qxzz_btn_f.png",{anchorCcp=ccp(0.5,0)})
    G_addWrapLb(bf, getCenterPoint(bf), getlocal("ac_qxzz_btn_ljhs"), G_getLS(18,18), 100, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="center"})
    hsBtn:setVisible(acQxzzVoApi:isShowHS())

    -- -- 添加4个机械臂（抽奖特效展示）
    -- local jxbY = G_SH - 380
    -- local jxbPositions = {
    --     ccp(80, jxbY),
    --     ccp(230, jxbY),
    --     ccp(410, jxbY),
    --     ccp(560, jxbY),
    -- }
    -- for i = 1, 4 do
    --     G_addSp(self.midNodeLayer, jxbPositions[i], "ac_qxzz_jxb" .. i .. ".png", {anchorCcp = ccp(0.5, 0.5)})
    -- end

    -- 3个枪械展示位
    local slotPositions = {
        ccp(51,102),
        ccp(235,102),
        ccp(418,102),
    }

    local showWeapons = acQxzzVoApi:getShowWeapons()
    for i = 1, 3 do
        self:createWeaponSlot(i, slotPositions[i], showWeapons[i])
    end
end

-- 初始化道具数量展示
function acQxzzTab1:initPropDisplay(pbg)
    self.propLbs = {}
    local propList = acQxzzVoApi:getPropList()
    local propCount = #propList
    if propCount == 0 then return end

    local pbgW = pbg:getContentSize().width
    local pbgH = pbg:getContentSize().height
    local iconW = 40  -- 道具图标宽度
    local gapIconNum = 5  -- 图标和数字间距
    local padding = 20  -- 左右留白
    local itemW = (pbgW - padding * 2) / propCount  -- 每个道具占用的固定宽度
    local posY = pbgH / 2
    local offX = {0,8,15,15,19}
    for i, rd in ipairs(propList) do
        -- 每个道具区域的起始X (锚点0)
        local itemStartX = padding + (i - 1) * itemW 
        itemStartX = itemStartX + offX[i]
        -- 图标锚点(0, 0.5)，放在区域起始位置
        local iconX = itemStartX

        -- 道具底图
        local propBg = G_addSp(pbg, ccp(iconX, posY), "ac_qxzz_pro_f.png", {anchorCcp = ccp(0, 0.5)})
        local propBgW = propBg:getContentSize().width

        -- 道具图标
        local icon = G_addItem(propBg, self.layerNum, ccp(propBgW / 2, propBg:getContentSize().height / 2), iconW, rd, {
            anchorCcp = ccp(0.5, 0.5),
            isNoBg = true,
            isShowTip = false
        })

        -- 道具数量Label (在图标右侧)
        local curNum = acQxzzVoApi:getPartNum(rd.key)
        local numLb = G_addLb(pbg, ccp(iconX + propBgW + gapIconNum, posY), tostring(curNum), G_getLS(18, 16), {
            anchorCcp = ccp(0, 0.5),
            fColor = G_ColorWhite
        })

        -- 保存引用
        self.propLbs[i] = {
            icon = icon,
            numLb = numLb,
            key = rd.key
        }
    end
end

-- 刷新道具数量展示
function acQxzzTab1:refreshPropDisplay()
    if not self.propLbs then return end

    for i, propData in ipairs(self.propLbs) do
        if propData.numLb and tolua.isnull(propData.numLb) == false then
            local curNum = acQxzzVoApi:getPartNum(propData.key)
            propData.numLb:setString(tostring(curNum))
        end
    end
end

-- 创建单个枪械展示位
-- weaponId 格式: "w8" (后端返回的武器ID)
function acQxzzTab1:createWeaponSlot(slotIndex, pos, weaponId)
    if not weaponId then return end

    local weaponCfg = acQxzzVoApi:getWeaponCfg(weaponId)
    if not weaponCfg then return end

    local mw,mh = 172,230 

    -- 展示位容器
    local slotNode = CCNode:create()
    slotNode:setPosition(pos)
    slotNode:setAnchorPoint(ccp(0,0))
    slotNode:setContentSize(CCSizeMake(mw, mh))
    self.weaponBg:addChild(slotNode, 10)

    -- 武器背景
    local weaponBg = G_addSp(slotNode, ccp(0, 0), "ac_qxzz_weapon_bg.png", {anchorCcp = ccp(0, 0)})

    -- 品质框 (q=1-5 对应 B A S SS SSS)
    local quality = weaponCfg.q or 1
    local qualityFrame = G_addSp(slotNode, ccp(mw - 10, mh - 25), "ac_qxzz_weapon_quality" .. quality .. ".png", {anchorCcp = ccp(1, 1)})

    -- 武器图标 (使用weaponId作为图片名)
    local wid = "w1"
    local weaponIcon = G_addSp(slotNode, ccp(mw / 2,  mh - 25 - 55), "ac_qxzz_" .. weaponId .. ".png", {anchorCcp = ccp(0.5,0.5), scale = 1})

    -- 武器名称 (暂时使用weaponId)
    local nameLb = G_addLb(slotNode, ccp(mw / 2, mh - 22), getlocal("ac_qxzz_name_" .. weaponId), G_getLS(20, 18), {fColor = ccc3(0,51,153),anchorCcp = ccp(0.5, 0.5)})

    -- 所需零件显示
    -- 配置格式: p={qxzz={{p2=3,index=1},{p4=3,index=2},{p5=3,index=3}}}
    local posY = {7,34,61}
    local pArr = {}
    -- local parts = acQxzzVoApi:parseWeaponParts(weaponId)
    local p={qxzz={{p1=5,index=1},{p2=5,index=2},{p3=5,index=3}}}
    local parts = FormatItem(p,nil,true)
    for j, partReq in ipairs(parts) do
        local bg = G_addSp(slotNode, ccp(mw / 2, posY[j]), "ac_qxzz_pjsl_f.png", {anchorCcp = ccp(0.5, 0)})
        local icon = G_addSp(bg, ccp(15,G_getCy(bg)), partReq.pic, {scale = 0.4,anchorCcp = ccp(0, 0.5)})
        -- 所需数量
        local curNum = acQxzzVoApi:getPartNum(partReq.key)
        local color = curNum >= partReq.num and G_ColorWhite or G_ColorRed
        local reqLb = G_addLb(bg, ccp(80, G_getCy(bg)), curNum .. "/" .. partReq.num, G_getLS(16, 16), {anchorCcp = ccp(0, 0.5)})
        reqLb:setColor(color)
        pArr[j] = {bg = bg,icon = icon, reqLb = reqLb}
    end

    -- 积分显示 (从配置的 s 字段获取)
    local score = weaponCfg.s or 0
    local scoreLb = G_addLb(slotNode, ccp(mw / 2, 97), getlocal("ac_qxzz_score",{score}), G_getLS(16, 16), {anchorCcp = ccp(0.5, 0.5), fColor = ccc3(0,51,153)})

    -- 组装按钮 (添加到 weaponBg 上，保持位置不变)
    local canAssemble = acQxzzVoApi:canAssembleWeapon(weaponId)
    local btnPic = canAssemble and "newUI_btn6.png" or "newUI_btn6.png"
    local function assembleFunc()
        self:onAssembleWeapon(slotIndex)
    end
    -- 按钮位置 = slotNode位置 + 原按钮在slotNode中的位置
    local btnPosX = pos.x + mw / 2
    local btnPosY = pos.y + (-8)
    local assembleBtn = G_addBtn(self.weaponBg, self.layerNum, ccp(btnPosX, btnPosY), getlocal("ac_qxzz_assemble"), btnPic, btnPic, assembleFunc, {scale = 0.9,anchorCcp = ccp(0.5, 1), fsize111 = G_getLS(16, 14)})
    assembleBtn:setEnabled(canAssemble)
    -- 保存引用
    self.weaponSlots[slotIndex] = {
        node = slotNode,
        weaponId = weaponId,
        assembleBtn = assembleBtn,
        scoreLb = scoreLb,
        pArr = pArr,
        nameLb = nameLb,
        qualityFrame = qualityFrame,
        icon = weaponIcon,
    }
end

-- 刷新枪械展示位
function acQxzzTab1:refreshWeaponSlots(index)
    -- 移除旧的展示位
    -- if index then
    --     self:refreshOneWeapon(index)
    -- else
        for i, slot in pairs(self.weaponSlots) do
            self:refreshOneWeapon(i)
        end
    -- end
end

function acQxzzTab1:refreshOneWeapon(slotIndex)
    local posY = {
        [2] = {22,49},
        [3] = {7,34,61}
    }
    local showWeapons = acQxzzVoApi:getShowWeapons()
    local weaponId = showWeapons[slotIndex]
    local weaponValue = self.weaponSlots[slotIndex]
    if weaponValue and G_isNull(weaponValue.node) == false then
        -- local weaponId = weaponValue.weaponId
        local weaponCfg = acQxzzVoApi:getWeaponCfg(weaponId)
        weaponValue.nameLb:setString(getlocal("ac_qxzz_name_" .. weaponId))
        weaponValue.scoreLb:setString(getlocal("ac_qxzz_score", {weaponCfg.s}))
        local parts = acQxzzVoApi:parseWeaponParts(weaponId)
        local size = SizeOfTable(parts)
        local yarr = posY[size] 
        for j, partReq in ipairs(parts) do
            if weaponValue.pArr[j] then
                weaponValue.pArr[j].bg:setVisible(true)
                weaponValue.pArr[j].bg:setPositionY(yarr[j])
                local curNum = acQxzzVoApi:getPartNum(partReq.key)
                local color = curNum >= partReq.num and G_ColorWhite or G_ColorRed
                weaponValue.pArr[j].reqLb:setString(curNum .. "/" .. partReq.num)
                weaponValue.pArr[j].reqLb:setColor(color)
                G_changeSprite(weaponValue.pArr[j].icon, partReq.pic)
            end
        end
        if size < SizeOfTable(weaponValue.pArr) then
            for i = size + 1, SizeOfTable(weaponValue.pArr) do
                weaponValue.pArr[i].bg:setVisible(false)
            end
        end
        weaponValue.assembleBtn:setEnabled(acQxzzVoApi:canAssembleWeapon(weaponId))
        weaponValue.weaponId = weaponId
        G_changeSprite(weaponValue.qualityFrame, "ac_qxzz_weapon_quality" .. weaponCfg.q .. ".png")
        G_changeSprite(weaponValue.icon, "ac_qxzz_" .. weaponId .. ".png")
    end
end

-- 组装枪械
function acQxzzTab1:onAssembleWeapon(slotIndex)
    if G_checkClickEnable() == false then
        return
    end
    base.setWaitTime = G_getCurDeviceMillTime()
    if acQxzzVoApi:isRewardTime(true) then
        do return end
    end

    local weaponId = self.weaponSlots[slotIndex].weaponId

    if not acQxzzVoApi:canAssembleWeapon(weaponId) then
        G_showTipsDialog(getlocal("backstage30055"))
        return
    end

   local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret == true then
            if sData.data then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acQxzzVoApi:updateData(sData.data.qxzz)
                    if sData.data.reward then
                        -- 记录奖励，动画结束后显示
                        self.assembleReward = sData.data.reward
                        self.assembleSlotIndex = slotIndex
                        -- 播放组装动画
                        self:playAssembleAnimation(slotIndex)
                    end
                end
            end
        else
            self:setMaskLayer(false)
        end
    end
    socketHelper:qxzz_assemble(callback,slotIndex)
end

-- 播放组装动画
function acQxzzTab1:playAssembleAnimation(slotIndex)
    self.isJumpAni = false
    self:setMaskLayer(true)

    -- 位置配置 (相对于 effectNodeLayer)
    local glowPositions = {
        ccp(137, G_SH - 365),
        ccp(320, G_SH - 365),
        ccp(502, G_SH - 365),
    }
    local glowPos = glowPositions[slotIndex]
    local weaponSlot = self.weaponSlots[slotIndex]

    -- ========== 向上glow动画 ==========
    -- 播放1秒，1/3处(0.33秒)隐藏武器UI
    local function playUpGlow()
        if self.isJumpAni then return end

        G_addOneEff(self.effectNodeLayer, glowPos, 10, "ac_qxzz_up_gl_", {
            anchorCcp = ccp(0.5, 0.5),
            delay = 0.1,
            childNum = 5,
            startIdx = 1,
            isOne = true,
            blendInfo = {GL_SRC_ALPHA, GL_ONE}
        })

        -- 上扫光播放到1/3处(0.33秒)隐藏武器UI
        E_dealyFun(self.effectNodeLayer, 0.33, function()
            if self.isJumpAni then return end
            if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
                weaponSlot.node:setVisible(false)
            end
        end)
    end

    -- ========== 向下glow动画 ==========
    -- 播放1秒，1/3处(0.33秒)显示武器UI（已刷新为新数据）
    local function playDownGlow()
        if self.isJumpAni then return end

        G_addOneEff(self.effectNodeLayer, glowPos, 10, "ac_qxzz_down_gl_", {
            anchorCcp = ccp(0.5, 0.5),
            delay = 0.1,
            childNum = 5,
            startIdx = 1,
            isOne = true,
            blendInfo = {GL_SRC_ALPHA, GL_ONE}
        })

        -- 下扫光播放到1/3处(0.33秒)显示武器UI
        E_dealyFun(self.effectNodeLayer, 0.33, function()
            if self.isJumpAni then return end
            -- 刷新该槽位的武器数据（用新数据更新UI）
            self:refreshWeaponSlots(slotIndex)
            -- 获取刷新后的weaponSlot引用
            local newWeaponSlot = self.weaponSlots[slotIndex]
            if newWeaponSlot and newWeaponSlot.node and tolua.isnull(newWeaponSlot.node) == false then
                newWeaponSlot.node:setVisible(true)
            end
        end)
    end

    -- ========== 动画结束回调 ==========
    local function onAnimationEnd()
        if self.isJumpAni then return end
        self:setMaskLayer(false)
        -- 确保武器UI可见
        local newWeaponSlot = self.weaponSlots[slotIndex]
        if newWeaponSlot and newWeaponSlot.node and tolua.isnull(newWeaponSlot.node) == false then
            newWeaponSlot.node:setVisible(true)
        end
        self:showAssembleReward()
        self:updateUI()
    end

    -- 时间轴：
    -- 0秒: 播放向上glow
    -- 0.33秒: 隐藏武器UI (上扫光1/3处)
    -- 1秒: 向上glow播放完，播放向下glow
    -- 1.33秒: 显示新武器UI (下扫光1/3处)
    -- 2秒: 动画结束
    playUpGlow()
    -- 1秒后：播放向下glow
    E_dealyFun(self.effectNodeLayer, 1.0, playDownGlow)
    -- 2秒后：动画结束
    E_dealyFun(self.effectNodeLayer, 2.0, onAnimationEnd)
end

-- 显示组装奖励
function acQxzzTab1:showAssembleReward()
    if self.assembleReward then
        FormatItem2(self.assembleReward, true, true)
        self.assembleReward = nil
        self.assembleSlotIndex = nil
    end
end

-- ==================== 底部区域：抽奖按钮、刷新按钮 ====================
function acQxzzTab1:initBottomNode()
    self.bottomNodeLayer = CCLayer:create()
    self.bottomNodeLayer:setAnchorPoint(ccp(0, 0))
    self.bottomNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.bottomNodeLayer, 3)

    -- 底部背景
    local bottomBg = G_addSp(self.bottomNodeLayer, ccp(G_SW / 2, 0), "ac_qxzz_bottom.png", {anchorCcp = ccp(0.5, 0)})

    -- 抽奖按钮区域
    local by = G_isIPad(33,258) 
    self.drawBtnArr = {}

    local function drawFunc(tag)
        self:onDraw(tag)
    end

    for i = 1,2 do
        local isOne = i == 1
        local num = isOne and 1 or self.drawMax
        local x = isOne and G_SW / 2 - 52 - 78 or G_SW / 2 + 52 + 78
        local bstr = isOne and "newUI_btn5.png" or "newUI_btn4.png"
        local oneBtn,oneMenu,OneTitle = G_addBtn(self.bottomNodeLayer, self.layerNum, ccp(x,50), getlocal("warAirShip_getBtn_lb_1",{num}), bstr, bstr, drawFunc, {tag = num,anchorCcp=ccp(0.5,0)})
        oneBtn:setSelectedImage(nil)
        oneBtn:setDisabledImage(nil)
        local se_node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 15), {
            anchorCcp = ccp(0.5, 0.5),
            tag = num,
        })
        local sp_sel = G_addSp(se_node_gem, ccp(0, 0), "IconGold.png", {
            layerNum = self.layerNum,
            anchorCcp = ccp(0, 0.5),
            scale = 1,
        })
        local lb_gem = G_addLb(se_node_gem, ccp(G_getPx(sp_sel) + G_getW(sp_sel, true), 0), "", G_getLS(20, 20), {
            fColor = ccc3(168, 168, 168),
            anchorCcp = ccp(0, 0.5)
        })
        self.drawBtnArr[i] = {btn = oneBtn, 
            sp_sel = sp_sel, 
            node = se_node_gem,
            costLb = lb_gem,
            num = num,
            bTitle = OneTitle,
        }
        se_node_gem:setContentSize(CCSizeMake(G_getW(sp_sel, true) + G_getW(lb_gem), 1))
        se_node_gem:setPositionX(G_getW(oneBtn) * 0.5)
    end
        --抽奖记录
    local btnY = 203
    local function recordFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        acQxzzVoApi:showLogSD(self.layerNum+1,self)
    end
    local recordBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(G_SW - 22, btnY),"","adj_icon_record.png","adj_icon_record.png",recordFunc,{anchorCcp=ccp(1,0), touchNum=7,childNum = 2})
    G_addWrapLb(recordBtn, ccp(G_getW(recordBtn)/2,6), getlocal("ac_lpbx_record_title"), G_getLS(16,14), 130, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})

    --奖励预览
    local function tqFunc()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() 
        end
        acQxzzVoApi:showRewardDialog(self.layerNum)
    end
    local tqBtn = G_addBtn(self.bottomNodeLayer,self.layerNum, ccp(22, btnY),"","common_btn_reward.png","common_btn_reward.png",tqFunc,{anchorCcp=ccp(0,0), touchNum=7,childNum = 2})
    G_addWrapLb(tqBtn, ccp(G_getW(tqBtn)/2,6), getlocal("ac_ryml_tab1"), G_getLS(16,14), 130, {anchorCcp=ccp(0.5,1), childNum=1, lbType="center", lbTypeV="top"})


    -- 跳过动画选项
    local showSp1, showSp2
    local function jumpTouch()
        local temp = acQxzzVoApi:getJumpFlag()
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
        acQxzzVoApi:setJumpFlag(setValue)
    end
    local touchBg = G_addScale9Sp(self.bottomNodeLayer, ccp(G_SW * 0.5,by), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(200, 40), {anchorCcp = ccp(0.5, 0.5), opacity = 0, touchNum = 2, layerNum = self.layerNum, callFun = jumpTouch})
    showSp1 = G_addSp(touchBg, ccp(G_getW(touchBg) / 2 - 40, G_getH(touchBg) / 2), "newUI_select2.png", {anchorCcp = ccp(0.5, 0.5), childNum = 3, scale = 0.8})
    showSp2 = G_addSp(touchBg, ccp(G_getPx(showSp1), G_getPy(showSp1)), "newUI_select1.png", {anchorCcp = ccp(0.5, 0.5), childNum = 4, scale = 0.8})
    G_addLb(touchBg, ccp(G_getPx(showSp1) + G_getW(showSp1) / 2 + 10, G_getPy(showSp1)), getlocal("ac_fhjtb_lb_jumpEff"), G_getLS(20, 18), {anchorCcp = ccp(0, 0.5), childNum = 3})

    local temp = acQxzzVoApi:getJumpFlag()
    if temp == nil or temp == "" or tonumber(temp) == 0 then
        showSp1:setVisible(true)
        showSp2:setVisible(false)
    else
        showSp1:setVisible(false)
        showSp2:setVisible(true)
    end
end


function acQxzzTab1:initEffectNode()
    self.effectNodeLayer = CCLayer:create()
    self.effectNodeLayer:setAnchorPoint(ccp(0, 0))
    self.effectNodeLayer:setPosition(0, 0)
    self.bgLayer:addChild(self.effectNodeLayer, 3)
    --机械臂左/机械臂左持续位置：161，673
    self.leftJxb = G_addSp(self.effectNodeLayer, ccp(161,G_SH - 673 ), "ac_qxzz_jxb_l_1.png", {anchorCcp = ccp(0.5, 0.5)})
    --机械臂右/机械臂右持续位置：477，673
    self.rightJxb = G_addSp(self.effectNodeLayer, ccp(477,G_SH - 673 ), "ac_qxzz_jxb_r_1.png", {anchorCcp = ccp(0.5, 0.5)})
end

-- 播放抽奖动画
function acQxzzTab1:playDrawAnimation(callback)
    self.isJumpAni = false
    self:setMaskLayer(true)

    -- 动画总时长配置
    local frameTime = 0.1  -- 每帧0.1秒

    -- ========== 左机械臂动画 ==========
    -- 0-0.4秒：正序播放 l_1 -> l_4
    -- 0.4-1.2秒：循环播放持续帧 ll_1 -> ll_2 (4次循环)
    -- 1.2-1.6秒：倒序播放 l_4 -> l_1
    local function playLeftArm()
        if self.isJumpAni then return end
        self.leftJxb:stopAllActions()

        local acArr = CCArray:create()
        -- 正序 l_1 -> l_4 (0.4秒)
        for i = 1, 4 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_qxzz_jxb_l_"..i..".png")
            if frame then acArr:addObject(frame) end
        end
        local anim1 = CCAnimation:createWithSpriteFrames(acArr)
        anim1:setDelayPerUnit(frameTime)

        -- 持续帧 ll_1 -> ll_2 (0.2秒一个循环，共4次 = 0.8秒)
        local acArr2 = CCArray:create()
        for loop = 1, 4 do
            for i = 1, 2 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_qxzz_jxb_ll_"..i..".png")
                if frame then acArr2:addObject(frame) end
            end
        end
        local anim2 = CCAnimation:createWithSpriteFrames(acArr2)
        anim2:setDelayPerUnit(frameTime)

        -- 倒序 l_4 -> l_1 (0.4秒)
        local acArr3 = CCArray:create()
        for i = 4, 1, -1 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_qxzz_jxb_l_"..i..".png")
            if frame then acArr3:addObject(frame) end
        end
        local anim3 = CCAnimation:createWithSpriteFrames(acArr3)
        anim3:setDelayPerUnit(frameTime)

        local seq = G_getActionSequence({
            CCAnimate:create(anim1),
            CCAnimate:create(anim2),
            CCAnimate:create(anim3)
        })
        self.leftJxb:runAction(seq)
    end

    -- ========== 右机械臂动画 ==========
    -- 0-0.2秒：保持第一张图片 r_1（使用延迟）
    -- 0.2-0.6秒：正序播放 r_1 -> r_4
    -- 0.6-1.4秒：循环播放持续帧 rr_1 -> rr_2 (4次循环)
    -- 1.4-1.8秒：倒序播放 r_4 -> r_1
    local function playRightArm()
        if self.isJumpAni then return end
        self.rightJxb:stopAllActions()

        -- 延迟0.2秒后开始播放动画
        local delayAction = CCDelayTime:create(0.2)

        -- 正序 r_1 -> r_4 (0.4秒)
        local acArr = CCArray:create()
        for i = 1, 4 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_qxzz_jxb_r_"..i..".png")
            if frame then acArr:addObject(frame) end
        end
        local anim1 = CCAnimation:createWithSpriteFrames(acArr)
        anim1:setDelayPerUnit(frameTime)

        -- 持续帧 rr_1 -> rr_2 (0.2秒一个循环，共4次 = 0.8秒)
        local acArr2 = CCArray:create()
        for loop = 1, 4 do
            for i = 1, 2 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_qxzz_jxb_rr_"..i..".png")
                if frame then acArr2:addObject(frame) end
            end
        end
        local anim2 = CCAnimation:createWithSpriteFrames(acArr2)
        anim2:setDelayPerUnit(frameTime)

        -- 倒序 r_4 -> r_1 (0.4秒)
        local acArr3 = CCArray:create()
        for i = 4, 1, -1 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_qxzz_jxb_r_"..i..".png")
            if frame then acArr3:addObject(frame) end
        end
        local anim3 = CCAnimation:createWithSpriteFrames(acArr3)
        anim3:setDelayPerUnit(frameTime)

        local seq = G_getActionSequence({
            delayAction,
            CCAnimate:create(anim1),
            CCAnimate:create(anim2),
            CCAnimate:create(anim3)
        })
        self.rightJxb:runAction(seq)
    end

    -- ========== Glow光效动画 ==========
    -- 在左机械臂动画结束0.1秒后开始播放 (1.7秒)
    local function playGlowEff()
        if self.isJumpAni then return end
        G_addOneEff(self.effectNodeLayer, ccp(320, G_SH - 740), 10, "ac_qxzz_jxb_gl_", {
            anchorCcp = ccp(0.5, 0.5),
            delay = frameTime,
            childNum = 5,
            startIdx = 1,
            isOne = true,
            blendInfo = {GL_SRC_ALPHA, GL_ONE}
        })
    end

    -- ========== 道具动画 ==========
    -- 从 ac_qxzz_eff_p1-p5 随机选3个不同的
    -- 第一个在左机械臂动画结束后0.2秒开始 (1.8秒)
    -- 每个间隔0.3秒
    local function playItemEff(delayTime)
        if self.isJumpAni then return end

        -- 随机选3个不同的道具
        local allItems = {1, 2, 3, 4, 5}
        local selectedItems = {}
        for i = 1, 3 do
            local idx = math.random(1, #allItems)
            table.insert(selectedItems, allItems[idx])
            table.remove(allItems, idx)
        end

        for i, itemIdx in ipairs(selectedItems) do
            local itemDelay = (i - 1) * 0.3
            E_dealyFun(self.effectNodeLayer, delayTime + itemDelay, function()
                if self.isJumpAni then return end

                local itemSp = CCSprite:createWithSpriteFrameName("ac_qxzz_eff_p"..itemIdx..".png")
                itemSp:setAnchorPoint(ccp(0.5, 0.5))
                itemSp:setPosition(ccp(320, G_SH - 730))
                itemSp:setScale(0.5)  -- 初始缩放0.5
                itemSp:setOpacity(0)
                self.effectNodeLayer:addChild(itemSp, 6)

                -- 动画：0-0.1秒 缩放0.5->1 透明度0->1
                --       0.1-0.3秒 保持
                --       0.3-0.4秒 透明度1->0
                local scaleIn = CCScaleTo:create(0.1, 0.75)
                local fadeIn = CCFadeTo:create(0.1, 255)
                local spawn1 = CCSpawn:createWithTwoActions(scaleIn, fadeIn)
                local delay1 = CCDelayTime:create(0.2)
                local fadeOut = CCFadeTo:create(0.1, 0)
                local function removeItem()
                    if itemSp and tolua.isnull(itemSp) == false then
                        itemSp:removeFromParentAndCleanup(true)
                    end
                end
                local removeFunc = CCCallFunc:create(removeItem)

                local seq = G_getActionSequence({spawn1, delay1, fadeOut, removeFunc})
                itemSp:runAction(seq)
            end)
        end
    end

    -- ========== 动画结束回调 ==========
    local function onAnimationEnd()
        if self.isJumpAni then return end
        self:setMaskLayer(false)
        self:resetArmState()
        self:showReward()
        self:updateUI()
        if callback then
            callback()
        end
    end

    -- 开始播放动画
    playLeftArm()
    playRightArm()

    -- 机械臂左正序动画0.4秒结束，0.1秒后播放光效 = 0.5秒
    E_dealyFun(self.effectNodeLayer, 0.5, playGlowEff)

    -- 机械臂左正序动画0.4秒结束，0.2秒后播放第一个道具 = 0.6秒
    playItemEff(0.6)

    -- 右机械臂动画1.8秒结束，留点余量2秒后结束整个动画
    E_dealyFun(self.effectNodeLayer, 2.0, onAnimationEnd)
end

-- 恢复机械臂到初始状态
function acQxzzTab1:resetArmState()
    if self.leftJxb and tolua.isnull(self.leftJxb) == false then
        self.leftJxb:stopAllActions()
        G_changeSprite(self.leftJxb, "ac_qxzz_jxb_l_1.png")
    end
    if self.rightJxb and tolua.isnull(self.rightJxb) == false then
        self.rightJxb:stopAllActions()
        G_changeSprite(self.rightJxb, "ac_qxzz_jxb_r_1.png")
    end
end

-- 恢复武器槽可见状态
function acQxzzTab1:resetWeaponSlotVisible()
    if self.weaponSlots then
        for i, weaponSlot in pairs(self.weaponSlots) do
            if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
                weaponSlot.node:setVisible(true)
            end
        end
    end
end


-- 刷新按钮状态
function acQxzzTab1:refreshBtnState()
    if not self.drawBtnArr then return end
    -- 刷新单次抽奖按钮
    local freeNum = acQxzzVoApi:getFreeDraw()
    local able = freeNum > 0
    local gem = playerVoApi:getGems()
    for i, value in pairs(self.drawBtnArr) do
        value.btn:setEnabled(false)
        local costNum = i == 1 and acQxzzVoApi:getDrawCost(true) or acQxzzVoApi:getDrawCost(false)
        if i == 1 and able then
            value.node:setVisible(false)
            value.bTitle:setString(getlocal("daily_lotto_tip_2"))
        else
            value.node:setVisible(true)
            value.bTitle:setString(getlocal("warAirShip_getBtn_lb_1",{value.num}))
        end
        if i == 1 then
            G_changeBtnNormalImage(value.btn, able and "newUI_btn6.png" or "newUI_btn5.png")
        end
        value.btn:setEnabled(gem >= costNum)
        local color = gem >= costNum and ccc3(0,255,0) or G_ColorRed
        value.costLb:setColor(color)
        value.costLb:setString(getlocal("ac_redbagback_lb3", {FormatNumber(gem),costNum}))
        value.node:setContentSize(CCSizeMake(G_getW(value.sp_sel, true) + G_getW(value.costLb), 1))
        value.node:setPositionX(G_getW(value.btn) * 0.5)
    end
end

-- 刷新所有枪械展示位
function acQxzzTab1:onRefreshWeapons()


    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret == true then
            if sData.data then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acQxzzVoApi:updateData(sData.data.qxzz)
                    -- 播放刷新动画
                    self:playRefreshAnimation()
                end
            end
        end
    end
    socketHelper:qxzz_refwp(callback)
end

-- 播放刷新武器列表动画
function acQxzzTab1:playRefreshAnimation()
    self.isJumpAni = false
    self:setMaskLayer(true)

    -- 先隐藏所有武器槽
    for i, weaponSlot in pairs(self.weaponSlots) do
        if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
            weaponSlot.node:setVisible(false)
        end
    end

    -- 刷新武器数据（但保持隐藏状态）
    self:refreshWeaponSlots()

    -- 再次隐藏（因为refreshWeaponSlots会重新创建）
    for i, weaponSlot in pairs(self.weaponSlots) do
        if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
            weaponSlot.node:setVisible(false)
        end
    end

    -- 向左glow位置：320, 365
    local glowPos = ccp(320, G_SH - 365)

    -- 播放向左glow动画（1秒）
    G_addOneEff(self.effectNodeLayer, glowPos, 10, "ac_qxzz_left_gl_", {
        anchorCcp = ccp(0.5, 0.5),
        delay = 0.1,
        childNum = 5,
        startIdx = 1,
        isOne = true,
        blendInfo = {GL_SRC_ALPHA, GL_ONE}
    })

    -- 武器UI从左向右依次显示
    -- 武器1: 0.2秒后显示
    E_dealyFun(self.effectNodeLayer, 0.2, function()
        if self.isJumpAni then return end
        local weaponSlot = self.weaponSlots[1]
        if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
            weaponSlot.node:setVisible(true)
        end
    end)

    -- 武器2: 0.3秒后显示
    E_dealyFun(self.effectNodeLayer, 0.3, function()
        if self.isJumpAni then return end
        local weaponSlot = self.weaponSlots[2]
        if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
            weaponSlot.node:setVisible(true)
        end
    end)

    -- 武器3: 0.5秒后显示
    E_dealyFun(self.effectNodeLayer, 0.5, function()
        if self.isJumpAni then return end
        local weaponSlot = self.weaponSlots[3]
        if weaponSlot and weaponSlot.node and tolua.isnull(weaponSlot.node) == false then
            weaponSlot.node:setVisible(true)
        end
    end)

    -- 动画结束回调（1秒后）
    E_dealyFun(self.effectNodeLayer, 1.0, function()
        if self.isJumpAni then return end
        self:setMaskLayer(false)
        -- 确保所有武器UI可见
        self:resetWeaponSlotVisible()
    end)
end

-- 执行抽奖
-- drawNum: 1=单次, 5=五连 (前端参数)
function acQxzzTab1:onDraw(drawNum)
    if G_checkClickEnable() == false then
        return
    end
    base.setWaitTime = G_getCurDeviceMillTime()
    if acQxzzVoApi:isRewardTime(true) then
        do return end
    end

    -- 后端接口参数: type "1"=单次, "2"=五连
    local drawType = drawNum == 1 and 1 or 2
    local isFree = acQxzzVoApi:getFreeDraw() > 0

    local function callback(fn,data)
        local ret,sData = base:checkServerData(data)
        if ret == true then
            if sData.data then
                if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                    acQxzzVoApi:updateData(sData.data.qxzz)

                    if not isFree then
                        playerVoApi:setGems(playerVoApi:getGems() - acQxzzVoApi:getDrawCost(drawType == 1))
                    end
                    -- 记录奖励数据，动画结束后显示
                    if sData.data.reward then
                        local expandedReward = {}
                        for k, v in pairs(sData.data.reward) do
                            local items = FormatItem(v)
                            for _, item in pairs(items) do
                                table.insert(expandedReward, item)
                            end
                        end
                        self.recordReward = expandedReward
                    end

                    -- 检查是否跳过动画
                    local temp = acQxzzVoApi:getJumpFlag()
                    if temp == nil or temp == "" or tonumber(temp) == 0 then
                        -- 不跳过动画，播放抽奖动画
                        self:playDrawAnimation()
                    else
                        -- 跳过动画，直接显示奖励和刷新界面
                        self:showReward()
                        self:updateUI()
                    end
                end
            end
        else
            self:setMaskLayer(false)
        end
    end
    -- 调用后端接口抽奖
    socketHelper:qxzz_lottery(callback, drawType)
end

-- 显示抽奖奖励
function acQxzzTab1:showDrawReward(rewards)
    -- 优先显示已格式化的奖励
    if rewards and type(rewards) == "table" and #rewards > 0 then
        FormatItem2(rewards, true, true, nil, nil, nil, true)
    end
end

-- 显示奖励
function acQxzzTab1:showReward()
    if self.recordReward  then
        self:showDrawReward(self.recordReward)
        self.recordReward = nil
    end
end

-- 销毁
function acQxzzTab1:dispose()
    G_rj("public/acQxzz/ac_qxzz_bg.jpg")
    G_rj("public/acQxzz/ac_qxzz_banner.png")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end
end

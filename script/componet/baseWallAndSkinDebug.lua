baseWallAndSkinDebug = {}

require "luascript/script/config/gameconfig/baseWallPosCfg"

local function getState(dialog)
    if dialog.debugWall == nil then
        dialog.debugWall = {
            show = false,
            visible = true,
            step = 3,
            scaleStep = 0.1,
            base = nil,
        }
    end
    return dialog.debugWall
end

local function getSkinState(dialog)
    if dialog.debugBaseSkin == nil then
        dialog.debugBaseSkin = {
            show = false,
            visible = true,
            step = 1,
            scaleStep = 0.1,
            base = nil,
        }
    end
    return dialog.debugBaseSkin
end

local function getMoveState(dialog)
    if dialog.debugMoveSkin == nil then
        dialog.debugMoveSkin = {
            show = false,
            visible = true,
            step = 1,
            scaleStep = 0.01,
            base = nil,
        }
    end
    return dialog.debugMoveSkin
end

local function getBaseSkinCfgId(skinId)
    skinId = tonumber(skinId) or 0
    if skinId > 0 then
        local _, skinCfgId = baseSkinVoApi:getSkinPicByCfgId(skinId)
        return tonumber(skinCfgId) or skinId
    end
    return 0
end

local function getBaseSkinPreviewPosition(dialog)
    local x = G_VisibleSizeWidth / 2
    local y = -460
    if dialog and dialog.parent and dialog.parent.mainBgSp then
        y = dialog.parent.mainBgSp:getPositionY() - 460
    end
    return x, y
end

local function printAndCopyConfig(configText, configPath)
    print(configText)
    local canCopy = type(G_copyToClipboard) == "function"
    if canCopy then
        G_copyToClipboard(configText)
    else
        print("-- G_copyToClipboard 不可用，请从控制台手动复制以上配置")
    end

    if smallDialog and smallDialog.showTipsDialog then
        local tipStr
        if canCopy then
            tipStr = "配置已复制，请直接粘贴发送给程序\n" .. configPath
        else
            tipStr = "当前模拟器复制接口不可用，请查看控制台"
        end
        smallDialog:showTipsDialog(
            "PanelPopup.png",
            CCSizeMake(500, 400),
            CCRect(0, 0, 400, 350),
            CCRect(168, 86, 10, 10),
            tipStr,
            28
        )
    end
end

function baseWallAndSkinDebug:init(dialog)
    if dialog == nil or dialog.parent == nil then
        return
    end
    local state = getState(dialog)
    if state.debugInited == true then
        return
    end
    state.debugInited = true
    self:initWallDebugUI(dialog)
end

function baseWallAndSkinDebug:initWallDebugUI(dialog)
    local state = getState(dialog)
    if state.toggleBtn then
        return
    end
    local helper = self
    local function toggle()
        if state.show then
            helper:hideWallDebugPanel(dialog)
        else
            helper:showWallDebugPanel(dialog)
        end
    end
    state.toggleBtn, state.toggleMenu = G_addBtn(
        dialog.bgLayer,
        dialog.layerNum + 2,
        ccp(G_SW - 65, G_SH - 165),
        "调试",
        "newUI_btn4.png",
        "newUI_btn4.png",
        toggle,
        {anchorCcp=ccp(1,1), scale=0.7, childNum=30}
    )
end

function baseWallAndSkinDebug:showWallDebugPanel(dialog)
    local state = getState(dialog)
    if state.show then
        return
    end
    state.show = true
    state.base = nil

    -- 触摸层级：高于下层UI，低于调试按钮
    local blockPriority = -(dialog.layerNum - 1) * 20 - 8
    -- 与基地皮肤调试面板一致，优先于下方列表中的 -20/-21 道具按钮。
    local panelBtnPriority = -(dialog.layerNum - 1) * 20 - 22
    state.touchLayer = CCLayer:create()
    state.touchLayer:setTouchEnabled(true)
    state.touchLayer:registerScriptTouchHandler(function()
        return true
    end, false, blockPriority, true)
    state.touchLayer:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.touchLayer, 99)

    state.mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10,10,1,1), function() end)
    state.mask:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    state.mask:setOpacity(120)
    state.mask:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    state.mask:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.mask, 100)

    local panelW, panelH = 600, 580
    state.panel = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10,10,1,1), function() end)
    state.panel:setContentSize(CCSizeMake(panelW, panelH))
    state.panel:setOpacity(200)
    state.panel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight * 0.24))
    state.panel:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.panel, 101)

    local title = GetTTFLabel("围墙调试", 24, true)
    title:setPosition(ccp(panelW / 2, panelH - 30))
    title:setColor(G_ColorYellowPro)
    state.panel:addChild(title)

    local lineStartY, lineGap = panelH - 65, 28
    local function mkLb(text, idx)
        local lb = GetTTFLabel(text, 20)
        lb:setPosition(ccp(panelW / 2, lineStartY - (idx - 1) * lineGap))
        lb:setColor(G_ColorWhite)
        state.panel:addChild(lb)
        return lb
    end
    state.lb1 = mkLb("围墙ID:", 1)
    state.lb2 = mkLb("Scale1:", 2)
    state.lb3 = mkLb("Scale2:", 3)
    state.lb4 = mkLb("Pos1:", 4)
    state.lb5 = mkLb("Pos2:", 5)
    state.lb6 = mkLb("基地皮肤ID:", 6)
    state.lb7 = mkLb("基地皮肤缩放:", 7)
    state.lb8 = mkLb("显示状态: 显示", 8)

    state.panelMenu = CCMenu:create()
    state.panelMenu:setPosition(ccp(0, 0))
    state.panelMenu:setTouchPriority(panelBtnPriority)
    state.panelMenu:setTouchEnabled(true)
    state.panel:addChild(state.panelMenu)

    local helper = self
    local function mkBtn(text, cb, pos)
        local function onClick()
            if G_checkClickEnable() == false then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            if cb then
                cb()
            end
        end
        local btnItem = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", onClick, nil, text, 20)
        btnItem:setScale(0.7)
        btnItem:setPosition(pos)
        state.panelMenu:addChild(btnItem)
    end

    local centerX = panelW / 2
    local btnTopY = 265
    local btnGapX, btnGapY = 110, 60
    mkBtn("上", function() helper:wallDebugMove(dialog, 0, state.step) end, ccp(centerX, btnTopY))
    mkBtn("左", function() helper:wallDebugMove(dialog, -state.step, 0) end, ccp(centerX - btnGapX, btnTopY - btnGapY))
    mkBtn("右", function() helper:wallDebugMove(dialog, state.step, 0) end, ccp(centerX + btnGapX, btnTopY - btnGapY))
    mkBtn("下", function() helper:wallDebugMove(dialog, 0, -state.step) end, ccp(centerX, btnTopY - btnGapY * 2))
    mkBtn("放大", function() helper:wallDebugScale(dialog, state.scaleStep) end, ccp(centerX - 120, 90))
    mkBtn("缩小", function() helper:wallDebugScale(dialog, -state.scaleStep) end, ccp(centerX + 120, 90))
    mkBtn("隐藏/显示", function() helper:wallDebugToggle(dialog) end, ccp(centerX - 120, 35))
    mkBtn("打印", function() helper:wallDebugPrint(dialog) end, ccp(centerX + 120, 35))

    self:ensureWallDebugNodes(dialog)
    self:updateWallDebugInfo(dialog)
    if state.panel then
        local function delayUpdate()
            helper:updateWallDebugInfo(dialog)
        end
        state.panel:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(0.05), CCCallFunc:create(delayUpdate)))
    end
end

function baseWallAndSkinDebug:hideWallDebugPanel(dialog)
    local state = getState(dialog)
    if not state.show then
        return
    end
    state.show = false
    state.base = nil
    if state.panel then
        state.panel:removeFromParentAndCleanup(true)
        state.panel = nil
    end
    state.panelMenu = nil
    if state.touchLayer then
        state.touchLayer:removeFromParentAndCleanup(true)
        state.touchLayer = nil
    end
    if state.mask then
        state.mask:removeFromParentAndCleanup(true)
        state.mask = nil
    end
    state.extraEff = nil
    state.wallParent = nil
    state.frontEff = nil
    state.afterEff = nil
end

function baseWallAndSkinDebug:ensureWallDebugNodes(dialog)
    local state = getState(dialog)
    state.wallParent = tolua.cast(dialog.bgLayer:getChildByTag(11), "CCSprite")
    state.frontEff = nil
    state.afterEff = nil
    state.extraEff = {}
    if state.wallParent then
        state.frontEff = tolua.cast(state.wallParent:getChildByTag(1111), "CCNode")
        state.afterEff = tolua.cast(state.wallParent:getChildByTag(2222), "CCNode")
        for i = 1, 4 do
            local effNode = tolua.cast(state.wallParent:getChildByTag(3333 + i), "CCNode")
            if effNode then
                table.insert(state.extraEff, effNode)
            end
        end
    end
    local wallId = dialog.selectedWall or dialog.useWallId or 0
    local _, wallCfgId = baseWallVoApi:getWallPicByCfgId(wallId)
    state.wallCfgId = wallCfgId or 0
    state.skinId = baseSkinVoApi:getUseSkinId() or 0
    state.skinCfgId = getBaseSkinCfgId(state.skinId)
end

function baseWallAndSkinDebug:getWallDebugInfo(dialog)
    self:ensureWallDebugNodes(dialog)
    local state = getState(dialog)
    if not state.wallParent then
        return nil
    end
    local ref1 = state.frontEff or state.afterEff or (state.extraEff and state.extraEff[1])
    local ref2 = state.afterEff or state.frontEff or (state.extraEff and state.extraEff[2]) or ref1
    if not ref1 then
        return nil
    end
    local basePos = G_getW(state.wallParent) / 2
    local x1, y1 = ref1:getPosition()
    local x2, y2
    if ref2 then
        x2, y2 = ref2:getPosition()
    else
        x2, y2 = x1, y1
    end
    return {
        wallId = dialog.selectedWall or dialog.useWallId or 0,
        wallCfgId = state.wallCfgId or 0,
        skinId = state.skinId or 0,
        skinCfgId = state.skinCfgId or 0,
        skinScale = state.wallParent:getScale() or 1,
        scale1 = (state.frontEff and state.frontEff:getScale()) or (ref1 and ref1:getScale()) or 1,
        scale2 = (state.afterEff and state.afterEff:getScale()) or (ref2 and ref2:getScale()) or 1,
        x1 = x1 - basePos,
        y1 = y1 - basePos,
        x2 = x2 - basePos,
        y2 = y2 - basePos,
    }
end

function baseWallAndSkinDebug:updateWallDebugInfo(dialog)
    local state = getState(dialog)
    if not state.show then
        return
    end
    local info = self:getWallDebugInfo(dialog)
    if not info then
        return
    end
    if (not state.base)
        or state.base.wallId ~= info.wallId
        or state.base.wallCfgId ~= info.wallCfgId
        or state.base.skinCfgId ~= info.skinCfgId then
        state.base = {
            wallId = info.wallId,
            wallCfgId = info.wallCfgId,
            skinId = info.skinId,
            skinCfgId = info.skinCfgId,
            scale1 = info.scale1,
            scale2 = info.scale2,
            x1 = info.x1,
            y1 = info.y1,
            x2 = info.x2,
            y2 = info.y2,
        }
    end
    local base = state.base or info
    local dScale1 = info.scale1 - base.scale1
    local dScale2 = info.scale2 - base.scale2
    local dX1 = info.x1 - base.x1
    local dY1 = info.y1 - base.y1
    local dX2 = info.x2 - base.x2
    local dY2 = info.y2 - base.y2
    if state.lb1 then state.lb1:setString(string.format("围墙ID: %s (cfg:%s)", info.wallId, info.wallCfgId)) end
    if state.lb2 then state.lb2:setString(string.format("Scale1: %.2f (%s%.2f)", info.scale1, dScale1 >= 0 and "+" or "", dScale1)) end
    if state.lb3 then state.lb3:setString(string.format("Scale2: %.2f (%s%.2f)", info.scale2, dScale2 >= 0 and "+" or "", dScale2)) end
    if state.lb4 then state.lb4:setString(string.format("Pos1: x=%.0f (%s%.0f), y=%.0f (%s%.0f)", info.x1, dX1 >= 0 and "+" or "", dX1, info.y1, dY1 >= 0 and "+" or "", dY1)) end
    if state.lb5 then state.lb5:setString(string.format("Pos2: x=%.0f (%s%.0f), y=%.0f (%s%.0f)", info.x2, dX2 >= 0 and "+" or "", dX2, info.y2, dY2 >= 0 and "+" or "", dY2)) end
    if state.lb6 then state.lb6:setString(string.format("基地皮肤ID: %s (cfg:%s)", info.skinId, info.skinCfgId)) end
    if state.lb7 then state.lb7:setString(string.format("基地皮肤缩放: %.2f", info.skinScale)) end
    if state.lb8 then state.lb8:setString(string.format("显示状态: %s", state.visible and "显示" or "隐藏")) end
end

function baseWallAndSkinDebug:wallDebugMove(dialog, dx, dy)
    self:ensureWallDebugNodes(dialog)
    local state = getState(dialog)
    if state.frontEff then
        local x, y = state.frontEff:getPosition()
        state.frontEff:setPosition(ccp(x + dx, y + dy))
    end
    if state.afterEff then
        local x, y = state.afterEff:getPosition()
        state.afterEff:setPosition(ccp(x + dx, y + dy))
    end
    if state.wallParent then
        for i = 1, 4 do
            local effNode = tolua.cast(state.wallParent:getChildByTag(3333 + i), "CCNode")
            if effNode then
                local x, y = effNode:getPosition()
                effNode:setPosition(ccp(x + dx, y + dy))
            end
        end
    end
    self:updateWallDebugInfo(dialog)
end

function baseWallAndSkinDebug:wallDebugScale(dialog, delta)
    self:ensureWallDebugNodes(dialog)
    local state = getState(dialog)
    local ratio = nil
    if state.frontEff then
        local cur = state.frontEff:getScale() or 1
        local newScale = math.max(0.1, cur + delta)
        ratio = (cur > 0) and (newScale / cur) or nil
        state.frontEff:setScale(newScale)
    end
    if state.afterEff then
        local cur = state.afterEff:getScale() or 1
        local newScale = math.max(0.1, cur + delta)
        if not ratio and cur > 0 then
            ratio = newScale / cur
        end
        state.afterEff:setScale(newScale)
    end
    if (not ratio) and state.extraEff and state.extraEff[1] then
        local cur = state.extraEff[1]:getScale() or 1
        local newScale = math.max(0.1, cur + delta)
        ratio = (cur > 0) and (newScale / cur) or nil
    end
    if ratio and state.extraEff then
        for _, effNode in ipairs(state.extraEff) do
            if effNode then
                local cur = effNode:getScale() or 1
                effNode:setScale(math.max(0.1, cur * ratio))
            end
        end
    end
    self:updateWallDebugInfo(dialog)
end

function baseWallAndSkinDebug:wallDebugToggle(dialog)
    local state = getState(dialog)
    self:ensureWallDebugNodes(dialog)
    state.visible = not state.visible
    if state.frontEff then
        state.frontEff:setVisible(state.visible)
    end
    if state.afterEff then
        state.afterEff:setVisible(state.visible)
    end
    if state.wallParent then
        for i = 1, 4 do
            local effNode = tolua.cast(state.wallParent:getChildByTag(3333 + i), "CCNode")
            if effNode then
                effNode:setVisible(state.visible)
            end
        end
    end
    self:updateWallDebugInfo(dialog)
end

function baseWallAndSkinDebug:wallDebugPrint(dialog)
    self:ensureWallDebugNodes(dialog)
    local info = self:getWallDebugInfo(dialog)
    if not info then
        return
    end
    if info.wallCfgId == 0 then
        return
    end
    local comboBySkin = baseWallPosCfg
        and baseWallPosCfg.skinCombo
        and baseWallPosCfg.skinCombo[info.skinCfgId]
    local configText
    local configPath
    local configTip
    if comboBySkin then
        configPath = string.format("baseWallPosCfg.skinCombo[%d]", info.skinCfgId)
        configTip = string.format("\n-- 请将下一行添加或替换到 baseWallPosCfg.skinCombo[%d] 表内", info.skinCfgId)
        configText = string.format(
            "[%d] = {scale1=%.2f, scale2=%.2f, x1=%.0f, y1=%.0f, x2=%.0f, y2=%.0f},",
            info.wallCfgId,
            info.scale1, info.scale2, info.x1, info.y1, info.x2, info.y2
        )
    else
        configPath = string.format("baseWallPosCfg.skinCombo[%d]", info.skinCfgId)
        configTip = "\n-- 当前皮肤分组不存在，请复制以下内容到 baseWallPosCfg.skinCombo 表内"
        -- 暂时不在打印内容中自动补基地皮肤分组，后续需要时可恢复下面这段逻辑。
        -- configText = string.format(
        --     "[%d] = {\n"
        --     .. "    [%d] = {scale1=%.2f, scale2=%.2f, x1=%.0f, y1=%.0f, x2=%.0f, y2=%.0f},\n"
        --     .. "},",
        --     info.skinCfgId, info.wallCfgId,
        --     info.scale1, info.scale2, info.x1, info.y1, info.x2, info.y2
        -- )
        configText = string.format(
            "[%d] = {scale1=%.2f, scale2=%.2f, x1=%.0f, y1=%.0f, x2=%.0f, y2=%.0f},",
            info.wallCfgId,
            info.scale1, info.scale2, info.x1, info.y1, info.x2, info.y2
        )
    end
    print(configTip)
    printAndCopyConfig(configText, configPath)
end

function baseWallAndSkinDebug:onWallEffectsUpdated(dialog, showSkinImage, frontEff, afterEff, wallCfgId, skinId, skinCfgId)
    local state = getState(dialog)
    local wallId = dialog.selectedWall or dialog.useWallId or 0
    if state.wallId ~= wallId
        or state.wallCfgId ~= (wallCfgId or 0)
        or state.skinCfgId ~= (skinCfgId or 0) then
        -- 选中新的围墙/基地皮肤后，重置调试基线，避免沿用上一次调试后的偏移
        state.base = nil
    end
    state.wallId = wallId
    state.wallParent = showSkinImage
    state.frontEff = frontEff
    state.afterEff = afterEff
    state.wallCfgId = wallCfgId or 0
    state.skinId = skinId or 0
    state.skinCfgId = skinCfgId or 0
    if state.show then
        self:updateWallDebugInfo(dialog)
    end
end

function baseWallAndSkinDebug:onTick(dialog)
    local state = getState(dialog)
    if state.show then
        self:updateWallDebugInfo(dialog)
    end
end

function baseWallAndSkinDebug:dispose(dialog)
    local state = dialog and dialog.debugWall
    if not state then
        return
    end
    self:hideWallDebugPanel(dialog)
    if state.toggleMenu then
        state.toggleMenu:removeFromParentAndCleanup(true)
        state.toggleMenu = nil
    end
    state.toggleBtn = nil
    dialog.debugWall = nil
end

function baseWallAndSkinDebug:initBaseSkin(dialog)
    if dialog == nil or dialog.parent == nil then
        return
    end
    local state = getSkinState(dialog)
    if state.debugInited == true then
        return
    end
    state.debugInited = true
    self:initBaseSkinDebugUI(dialog)
end

function baseWallAndSkinDebug:initBaseSkinDebugUI(dialog)
    local state = getSkinState(dialog)
    if state.toggleBtn then
        return
    end
    local helper = self
    local function toggle()
        if state.show then
            helper:hideBaseSkinDebugPanel(dialog)
        else
            helper:showBaseSkinDebugPanel(dialog)
        end
    end
    state.toggleBtn, state.toggleMenu = G_addBtn(
        dialog.bgLayer,
        dialog.layerNum + 2,
        ccp(G_SW - 65, G_SH - 165),
        "调试",
        "newUI_btn4.png",
        "newUI_btn4.png",
        toggle,
        {anchorCcp=ccp(1,1), scale=0.7, childNum=30}
    )
end

function baseWallAndSkinDebug:showBaseSkinDebugPanel(dialog)
    local state = getSkinState(dialog)
    if state.show then
        return
    end
    state.show = true

    local blockPriority = -(dialog.layerNum - 1) * 20 - 8
    -- 道具图标及其加号按钮会使用 -20/-21，调试按钮需更优先，避免点击穿透。
    local panelBtnPriority = -(dialog.layerNum - 1) * 20 - 22
    state.touchLayer = CCLayer:create()
    state.touchLayer:setTouchEnabled(true)
    state.touchLayer:registerScriptTouchHandler(function()
        return true
    end, false, blockPriority, true)
    state.touchLayer:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.touchLayer, 99)

    state.mask = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10,10,1,1), function() end)
    state.mask:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    state.mask:setOpacity(120)
    state.mask:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight / 2))
    state.mask:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.mask, 100)

    local panelW, panelH = 600, 560
    state.panel = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10,10,1,1), function() end)
    state.panel:setContentSize(CCSizeMake(panelW, panelH))
    state.panel:setOpacity(200)
    state.panel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight * 0.25))
    state.panel:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.panel, 101)

    local title = GetTTFLabel("基地皮肤调试", 24, true)
    title:setPosition(ccp(panelW / 2, panelH - 30))
    title:setColor(G_ColorYellowPro)
    state.panel:addChild(title)

    local lineStartY, lineGap = panelH - 70, 32
    local function mkLb(text, idx)
        local lb = GetTTFLabel(text, 20)
        lb:setPosition(ccp(panelW / 2, lineStartY - (idx - 1) * lineGap))
        lb:setColor(G_ColorWhite)
        state.panel:addChild(lb)
        return lb
    end
    state.skinLb1 = mkLb("基地皮肤ID:", 1)
    state.skinLb2 = mkLb("调试目标: showSkinImage", 2)
    state.skinLb3 = mkLb("Scale:", 3)
    state.skinLb4 = mkLb("Offset:", 4)
    state.skinLb5 = mkLb("显示状态: 显示", 5)

    state.panelMenu = CCMenu:create()
    state.panelMenu:setPosition(ccp(0, 0))
    state.panelMenu:setTouchPriority(panelBtnPriority)
    state.panelMenu:setTouchEnabled(true)
    state.panel:addChild(state.panelMenu)

    local helper = self
    local function mkBtn(text, cb, pos)
        local function onClick()
            if G_checkClickEnable() == false then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            if cb then
                cb()
            end
        end
        local btnItem = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", onClick, nil, text, 20)
        btnItem:setScale(0.7)
        btnItem:setPosition(pos)
        state.panelMenu:addChild(btnItem)
    end

    local centerX = panelW / 2
    local btnTopY = 265
    local btnGapX, btnGapY = 110, 60
    mkBtn("上", function() helper:baseSkinDebugMove(dialog, 0, state.step) end, ccp(centerX, btnTopY))
    mkBtn("左", function() helper:baseSkinDebugMove(dialog, -state.step, 0) end, ccp(centerX - btnGapX, btnTopY - btnGapY))
    mkBtn("右", function() helper:baseSkinDebugMove(dialog, state.step, 0) end, ccp(centerX + btnGapX, btnTopY - btnGapY))
    mkBtn("下", function() helper:baseSkinDebugMove(dialog, 0, -state.step) end, ccp(centerX, btnTopY - btnGapY * 2))
    mkBtn("放大", function() helper:baseSkinDebugScale(dialog, state.scaleStep) end, ccp(centerX - 120, 90))
    mkBtn("缩小", function() helper:baseSkinDebugScale(dialog, -state.scaleStep) end, ccp(centerX + 120, 90))
    mkBtn("重置", function() helper:baseSkinDebugReset(dialog) end, ccp(centerX - 170, 35))
    mkBtn("隐藏/显示", function() helper:baseSkinDebugToggle(dialog) end, ccp(centerX, 35))
    mkBtn("打印", function() helper:baseSkinDebugPrint(dialog) end, ccp(centerX + 170, 35))

    self:ensureBaseSkinDebugNode(dialog)
    self:updateBaseSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:hideBaseSkinDebugPanel(dialog)
    local state = getSkinState(dialog)
    if not state.show then
        return
    end
    state.show = false
    -- 隐藏仅用于调试预览；关闭面板或切换页签时恢复，避免状态泄漏到正常界面。
    if state.visible == false and state.target then
        state.target:setVisible(true)
    end
    state.visible = true
    if state.panel then
        state.panel:removeFromParentAndCleanup(true)
        state.panel = nil
    end
    state.panelMenu = nil
    if state.touchLayer then
        state.touchLayer:removeFromParentAndCleanup(true)
        state.touchLayer = nil
    end
    if state.mask then
        state.mask:removeFromParentAndCleanup(true)
        state.mask = nil
    end
    state.target = nil
end

function baseWallAndSkinDebug:ensureBaseSkinDebugNode(dialog)
    local state = getSkinState(dialog)
    state.target = dialog.bgLayer and tolua.cast(dialog.bgLayer:getChildByTag(11), "CCNode") or nil
    state.skinId = dialog.selectedSkin or dialog.useSkinId or 0
    state.skinCfgId = getBaseSkinCfgId(state.skinId)
end

function baseWallAndSkinDebug:getBaseSkinDebugInfo(dialog)
    self:ensureBaseSkinDebugNode(dialog)
    local state = getSkinState(dialog)
    if not state.target then
        return nil
    end
    local baseX, baseY = getBaseSkinPreviewPosition(dialog)
    local x, y = state.target:getPosition()
    return {
        skinId = state.skinId or 0,
        skinCfgId = state.skinCfgId or 0,
        scale = state.target:getScale() or 1,
        x = x - baseX,
        y = y - baseY,
    }
end

function baseWallAndSkinDebug:updateBaseSkinDebugInfo(dialog)
    local state = getSkinState(dialog)
    if not state.show then
        return
    end
    local info = self:getBaseSkinDebugInfo(dialog)
    if not info then
        return
    end
    if (not state.base) or state.base.skinCfgId ~= info.skinCfgId then
        state.base = {
            skinId = info.skinId,
            skinCfgId = info.skinCfgId,
            scale = info.scale,
            x = info.x,
            y = info.y,
        }
    end
    local base = state.base or info
    local dScale = info.scale - base.scale
    local dX = info.x - base.x
    local dY = info.y - base.y
    if state.skinLb1 then state.skinLb1:setString(string.format("基地皮肤ID: %s (cfg:%s)", info.skinId, info.skinCfgId)) end
    if state.skinLb2 then state.skinLb2:setString("调试目标: showSkinImage (tag:11)") end
    if state.skinLb3 then state.skinLb3:setString(string.format("Scale: %.2f (%s%.2f)", info.scale, dScale >= 0 and "+" or "", dScale)) end
    if state.skinLb4 then state.skinLb4:setString(string.format("Offset: x=%.0f (%s%.0f), y=%.0f (%s%.0f)", info.x, dX >= 0 and "+" or "", dX, info.y, dY >= 0 and "+" or "", dY)) end
    if state.skinLb5 then state.skinLb5:setString(string.format("显示状态: %s", state.visible and "显示" or "隐藏")) end
end

function baseWallAndSkinDebug:baseSkinDebugMove(dialog, dx, dy)
    self:ensureBaseSkinDebugNode(dialog)
    local state = getSkinState(dialog)
    if state.target then
        local x, y = state.target:getPosition()
        state.target:setPosition(ccp(x + dx, y + dy))
    end
    self:updateBaseSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:baseSkinDebugScale(dialog, delta)
    self:ensureBaseSkinDebugNode(dialog)
    local state = getSkinState(dialog)
    if state.target then
        local cur = state.target:getScale() or 1
        state.target:setScale(math.max(0.1, cur + delta))
    end
    self:updateBaseSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:baseSkinDebugReset(dialog)
    self:ensureBaseSkinDebugNode(dialog)
    local state = getSkinState(dialog)
    if state.target and state.base then
        local baseX, baseY = getBaseSkinPreviewPosition(dialog)
        state.target:setScale(math.max(0.1, state.base.scale or 1))
        state.target:setPosition(ccp(baseX + (state.base.x or 0), baseY + (state.base.y or 0)))
        state.visible = true
        state.target:setVisible(true)
    end
    self:updateBaseSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:baseSkinDebugToggle(dialog)
    self:ensureBaseSkinDebugNode(dialog)
    local state = getSkinState(dialog)
    state.visible = not state.visible
    if state.target then
        state.target:setVisible(state.visible)
    end
    self:updateBaseSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:baseSkinDebugPrint(dialog)
    local info = self:getBaseSkinDebugInfo(dialog)
    if not info then
        return
    end
    local configTip = "\n-- 请复制下一行到 baseWallPosCfg.baseSkinPreview 表内"
    local configText = string.format(
        "[%d] = {scale=%.2f, x=%.0f, y=%.0f},",
        info.skinCfgId, info.scale, info.x, info.y)
    print(configTip)
    printAndCopyConfig(configText, "baseWallPosCfg.baseSkinPreview")
end

function baseWallAndSkinDebug:onBaseSkinUpdated(dialog, showSkinImage, skinId, skinCfgId)
    local state = getSkinState(dialog)
    local changed = state.skinId ~= (skinId or 0)
        or state.skinCfgId ~= (skinCfgId or 0)
    if changed then
        state.base = nil
        local wasHiddenByDebug = state.visible == false
        state.visible = true
        if wasHiddenByDebug and showSkinImage then
            showSkinImage:setVisible(true)
        end
    end
    state.target = showSkinImage
    state.skinId = skinId or 0
    state.skinCfgId = skinCfgId or 0
    if showSkinImage then
        local baseX, baseY = getBaseSkinPreviewPosition(dialog)
        local x, y = showSkinImage:getPosition()
        state.base = {
            skinId = state.skinId,
            skinCfgId = state.skinCfgId,
            scale = showSkinImage:getScale() or 1,
            x = x - baseX,
            y = y - baseY,
        }
    end
    if state.show then
        self:updateBaseSkinDebugInfo(dialog)
    end
end

function baseWallAndSkinDebug:disposeBaseSkin(dialog)
    local state = dialog and dialog.debugBaseSkin
    if not state then
        return
    end
    self:hideBaseSkinDebugPanel(dialog)
    if state.toggleMenu then
        state.toggleMenu:removeFromParentAndCleanup(true)
        state.toggleMenu = nil
    end
    state.toggleBtn = nil
    dialog.debugBaseSkin = nil
end

function baseWallAndSkinDebug:initMoveSkin(dialog)
    if dialog == nil or dialog.parent == nil then
        return
    end
    local state = getMoveState(dialog)
    if state.debugInited == true then
        return
    end
    state.debugInited = true
    self:initMoveSkinDebugUI(dialog)
end

function baseWallAndSkinDebug:initMoveSkinDebugUI(dialog)
    local state = getMoveState(dialog)
    if state.toggleBtn then
        return
    end
    local helper = self
    local function toggle()
        if state.show then
            helper:hideMoveSkinDebugPanel(dialog)
        else
            helper:showMoveSkinDebugPanel(dialog)
        end
    end
    state.toggleBtn, state.toggleMenu = G_addBtn(
        dialog.bgLayer,
        dialog.layerNum + 2,
        ccp(G_SW - 65, G_SH - 165),
        "调试",
        "newUI_btn4.png",
        "newUI_btn4.png",
        toggle,
        {anchorCcp=ccp(1,1), scale=0.7, childNum=30}
    )
end

function baseWallAndSkinDebug:showMoveSkinDebugPanel(dialog)
    local state = getMoveState(dialog)
    if state.show then
        return
    end
    state.show = true
    state.base = nil

    local blockPriority = -(dialog.layerNum - 1) * 20 - 8
    -- 与基地皮肤调试面板一致，优先于下方列表中的 -20/-21 道具按钮。
    local panelBtnPriority = -(dialog.layerNum - 1) * 20 - 22

    local panelW, panelH = 600, 580
    state.panel = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10,10,1,1), function() end)
    state.panel:setContentSize(CCSizeMake(panelW, panelH))
    state.panel:setOpacity(200)
    state.panel:setPosition(ccp(G_VisibleSizeWidth / 2, G_VisibleSizeHeight * 0.24))
    state.panel:setTouchPriority(blockPriority)
    dialog.parent.bgLayer:addChild(state.panel, 101)

    local title = GetTTFLabel("传送轨道基地调试", 24, true)
    title:setPosition(ccp(panelW / 2, panelH - 30))
    title:setColor(G_ColorYellowPro)
    state.panel:addChild(title)

    local lineStartY, lineGap = panelH - 70, 30
    local function mkLb(text, idx)
        local lb = GetTTFLabel(text, 20)
        lb:setPosition(ccp(panelW / 2, lineStartY - (idx - 1) * lineGap))
        lb:setColor(G_ColorWhite)
        state.panel:addChild(lb)
        return lb
    end
    state.moveLb1 = mkLb("基地皮肤ID:", 1)
    state.moveLb2 = mkLb("传送轨道ID:", 2)
    state.moveLb3 = mkLb("调试目标:", 3)
    state.moveLb4 = mkLb("Scale:", 4)
    state.moveLb5 = mkLb("Pos:", 5)
    state.moveLb6 = mkLb("Offset:", 6)
    state.moveLb7 = mkLb("显示状态: 显示", 7)

    state.panelMenu = CCMenu:create()
    state.panelMenu:setPosition(ccp(0, 0))
    state.panelMenu:setTouchPriority(panelBtnPriority)
    state.panelMenu:setTouchEnabled(true)
    state.panel:addChild(state.panelMenu)

    local helper = self
    local function mkBtn(text, cb, pos)
        local function onClick()
            if G_checkClickEnable() == false then
                return
            end
            PlayEffect(audioCfg.mouseClick)
            if cb then
                cb()
            end
        end
        local btnItem = GetButtonItem("newUI_btn4.png", "newUI_btn4.png", "newUI_btn4.png", onClick, nil, text, 20)
        btnItem:setScale(0.7)
        btnItem:setPosition(pos)
        state.panelMenu:addChild(btnItem)
    end

    local centerX = panelW / 2
    local btnTopY = 265
    local btnGapX, btnGapY = 110, 60
    mkBtn("上", function() helper:moveSkinDebugMove(dialog, 0, state.step) end, ccp(centerX, btnTopY))
    mkBtn("左", function() helper:moveSkinDebugMove(dialog, -state.step, 0) end, ccp(centerX - btnGapX, btnTopY - btnGapY))
    mkBtn("右", function() helper:moveSkinDebugMove(dialog, state.step, 0) end, ccp(centerX + btnGapX, btnTopY - btnGapY))
    mkBtn("下", function() helper:moveSkinDebugMove(dialog, 0, -state.step) end, ccp(centerX, btnTopY - btnGapY * 2))
    mkBtn("放大", function() helper:moveSkinDebugScale(dialog, state.scaleStep) end, ccp(centerX - 120, 90))
    mkBtn("缩小", function() helper:moveSkinDebugScale(dialog, -state.scaleStep) end, ccp(centerX + 120, 90))
    mkBtn("重置", function() helper:moveSkinDebugReset(dialog) end, ccp(centerX - 170, 35))
    mkBtn("隐藏/显示", function() helper:moveSkinDebugToggle(dialog) end, ccp(centerX, 35))
    mkBtn("打印", function() helper:moveSkinDebugPrint(dialog) end, ccp(centerX + 170, 35))

    self:ensureMoveSkinDebugNodes(dialog)
    self:updateMoveSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:hideMoveSkinDebugPanel(dialog)
    local state = getMoveState(dialog)
    if not state.show then
        return
    end
    state.show = false
    if state.panel then
        state.panel:removeFromParentAndCleanup(true)
        state.panel = nil
    end
    state.panelMenu = nil
    if state.touchLayer then
        state.touchLayer:removeFromParentAndCleanup(true)
        state.touchLayer = nil
    end
    if state.mask then
        state.mask:removeFromParentAndCleanup(true)
        state.mask = nil
    end
    state.skinParent = nil
    state.buildSp = nil
    state.target = nil
end

-- 三个页签各自维护调试状态，但面板都挂在主界面层。
-- 切换页签时只关闭已打开的面板，不销毁调试入口和当前调试结果。
function baseWallAndSkinDebug:hideDialogDebugPanel(dialog)
    if dialog == nil then
        return
    end
    if dialog.debugWall and dialog.debugWall.show == true then
        self:hideWallDebugPanel(dialog)
    end
    if dialog.debugBaseSkin and dialog.debugBaseSkin.show == true then
        self:hideBaseSkinDebugPanel(dialog)
    end
    if dialog.debugMoveSkin and dialog.debugMoveSkin.show == true then
        self:hideMoveSkinDebugPanel(dialog)
    end
end

function baseWallAndSkinDebug:ensureMoveSkinDebugNodes(dialog)
    local state = getMoveState(dialog)
    state.skinParent = dialog.bgLayer and tolua.cast(dialog.bgLayer:getChildByTag(11), "CCSprite")
    state.buildSp = state.skinParent and tolua.cast(state.skinParent:getChildByTag(1), "CCNode") or nil
    state.target = state.buildSp or state.skinParent
    state.targetType = state.buildSp and "buildSp" or "showSkinImage"

    local skinId = baseSkinVoApi:getUseSkinId() or 0
    local skinCfgId = 0
    if skinId and skinId > 0 then
        local _, cfgId = baseSkinVoApi:getSkinPicByCfgId(skinId)
        skinCfgId = cfgId or skinId
    end
    local moveId = dialog.selectedWall or dialog.useWallId or 0
    local _, moveCfgId = baseMoveVoApi:getMovePicByCfgId(moveId)
    state.skinId = skinId
    state.skinCfgId = skinCfgId
    state.moveId = moveId
    state.moveCfgId = moveCfgId or 0
end

function baseWallAndSkinDebug:getMoveSkinDebugInfo(dialog)
    self:ensureMoveSkinDebugNodes(dialog)
    local state = getMoveState(dialog)
    if not state.target then
        return nil
    end
    local x, y = state.target:getPosition()
    return {
        skinId = state.skinId or 0,
        skinCfgId = state.skinCfgId or 0,
        moveId = state.moveId or 0,
        moveCfgId = state.moveCfgId or 0,
        targetType = state.targetType or "unknown",
        scale = state.target:getScale() or 1,
        x = x,
        y = y,
    }
end

function baseWallAndSkinDebug:updateMoveSkinDebugInfo(dialog)
    local state = getMoveState(dialog)
    if not state.show then
        return
    end
    local info = self:getMoveSkinDebugInfo(dialog)
    if not info then
        return
    end
    if (not state.base)
        or state.base.skinCfgId ~= info.skinCfgId
        or state.base.moveCfgId ~= info.moveCfgId
        or state.base.targetType ~= info.targetType then
        state.base = {
            skinCfgId = info.skinCfgId,
            moveCfgId = info.moveCfgId,
            targetType = info.targetType,
            scale = info.scale,
            x = info.x,
            y = info.y,
        }
    end
    local base = state.base or info
    local dScale = info.scale - base.scale
    local dX = info.x - base.x
    local dY = info.y - base.y
    if state.moveLb1 then state.moveLb1:setString(string.format("基地皮肤ID: %s (cfg:%s)", info.skinId, info.skinCfgId)) end
    if state.moveLb2 then state.moveLb2:setString(string.format("传送轨道ID: %s (cfg:%s)", info.moveId, info.moveCfgId)) end
    if state.moveLb3 then state.moveLb3:setString(string.format("调试目标: %s", info.targetType)) end
    if state.moveLb4 then state.moveLb4:setString(string.format("Scale: %.2f (%s%.2f)", info.scale, dScale >= 0 and "+" or "", dScale)) end
    if state.moveLb5 then state.moveLb5:setString(string.format("Pos: x=%.3f, y=%.3f", info.x, info.y)) end
    if state.moveLb6 then state.moveLb6:setString(string.format("Offset: x=%s%.3f, y=%s%.3f", dX >= 0 and "+" or "", dX, dY >= 0 and "+" or "", dY)) end
    if state.moveLb7 then state.moveLb7:setString(string.format("显示状态: %s", state.visible and "显示" or "隐藏")) end
end

function baseWallAndSkinDebug:moveSkinDebugMove(dialog, dx, dy)
    self:ensureMoveSkinDebugNodes(dialog)
    local state = getMoveState(dialog)
    if state.target then
        local x, y = state.target:getPosition()
        state.target:setPosition(ccp(x + dx, y + dy))
    end
    self:updateMoveSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:moveSkinDebugScale(dialog, delta)
    self:ensureMoveSkinDebugNodes(dialog)
    local state = getMoveState(dialog)
    if state.target then
        local cur = state.target:getScale() or 1
        state.target:setScale(math.max(0.1, cur + delta))
    end
    self:updateMoveSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:moveSkinDebugReset(dialog)
    self:ensureMoveSkinDebugNodes(dialog)
    local state = getMoveState(dialog)
    if state.target and state.base then
        state.target:setScale(math.max(0.1, state.base.scale or 1))
        state.target:setPosition(ccp(state.base.x, state.base.y))
    end
    self:updateMoveSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:moveSkinDebugToggle(dialog)
    local state = getMoveState(dialog)
    self:ensureMoveSkinDebugNodes(dialog)
    state.visible = not state.visible
    if state.target then
        state.target:setVisible(state.visible)
    end
    self:updateMoveSkinDebugInfo(dialog)
end

function baseWallAndSkinDebug:moveSkinDebugPrint(dialog)
    local info = self:getMoveSkinDebugInfo(dialog)
    if not info then
        return
    end
    local state = getMoveState(dialog)
    local base = state.base or info
    local dX = info.x - base.x
    local dY = info.y - base.y
    local moveSkinCfg = baseWallPosCfg and baseWallPosCfg.baseMoveSkinPreview
    local skinMoveCfg = moveSkinCfg and moveSkinCfg[info.skinCfgId] or nil
    local cfg = skinMoveCfg and skinMoveCfg[info.moveCfgId] or nil
    if type(cfg) ~= "table" and skinMoveCfg and type(skinMoveCfg.default) == "table" then
        cfg = skinMoveCfg.default
    end
    if type(cfg) ~= "table" and skinMoveCfg
        and (type(skinMoveCfg.scale) == "number"
            or type(skinMoveCfg.x) == "number"
            or type(skinMoveCfg.y) == "number") then
        cfg = skinMoveCfg
    end
    local finalX = (cfg and type(cfg.x) == "number" and cfg.x or 0) + dX
    local finalY = (cfg and type(cfg.y) == "number" and cfg.y or 0) + dY
    local function formatNumber(value)
        local str = string.format("%.3f", value)
        str = string.gsub(str, "0+$", "")
        str = string.gsub(str, "%.$", "")
        return str == "-0" and "0" or str
    end
    local configPath
    local configTip
    local comboText = string.format(
        "[%d] = {scale=%.2f, x=%s, y=%s},",
        info.moveCfgId, info.scale, formatNumber(finalX), formatNumber(finalY)
    )
    local configText
    if skinMoveCfg then
        configPath = string.format("baseWallPosCfg.baseMoveSkinPreview[%d]", info.skinCfgId)
        configTip = string.format("\n-- 请将下一行添加或替换到 baseWallPosCfg.baseMoveSkinPreview[%d] 表内", info.skinCfgId)
        configText = comboText
    else
        configPath = "baseWallPosCfg.baseMoveSkinPreview"
        configTip = "\n-- 当前基地皮肤分组不存在，请将以下内容添加到 baseWallPosCfg.baseMoveSkinPreview 表内"
        configText = string.format("[%d] = {\n    %s\n},", info.skinCfgId, comboText)
    end
    print(configTip)
    printAndCopyConfig(configText, configPath)
end

function baseWallAndSkinDebug:onMoveSkinEffectsUpdated(dialog, showSkinImage, buildSp, moveCfgId, skinCfgId)
    local state = getMoveState(dialog)
    local moveId = dialog.selectedWall or dialog.useWallId or 0
    local target = buildSp or showSkinImage
    local targetType = buildSp and "buildSp" or "showSkinImage"
    if state.moveId ~= moveId or state.moveCfgId ~= (moveCfgId or 0) or state.skinCfgId ~= (skinCfgId or 0) or state.targetType ~= targetType or state.target ~= target then
        state.base = nil
    end
    state.moveId = moveId
    state.skinParent = showSkinImage
    state.buildSp = buildSp
    state.target = target
    state.targetType = targetType
    state.moveCfgId = moveCfgId or 0
    state.skinCfgId = skinCfgId or 0
    if state.show then
        self:updateMoveSkinDebugInfo(dialog)
    end
end

function baseWallAndSkinDebug:onMoveSkinTick(dialog)
    local state = getMoveState(dialog)
    if state.show then
        self:updateMoveSkinDebugInfo(dialog)
    end
end

function baseWallAndSkinDebug:disposeMoveSkin(dialog)
    local state = dialog and dialog.debugMoveSkin
    if not state then
        return
    end
    self:hideMoveSkinDebugPanel(dialog)
    if state.toggleMenu then
        state.toggleMenu:removeFromParentAndCleanup(true)
        state.toggleMenu = nil
    end
    state.toggleBtn = nil
    dialog.debugMoveSkin = nil
end

function baseWallAndSkinDebug:patchBaseSkinDialog()
    if baseSkinDialog == nil then
        return
    end
    if baseSkinDialog.__baseSkinDebugPatched == true then
        return
    end
    baseSkinDialog.__baseSkinDebugPatched = true
    local helper = self

    local oldInit = baseSkinDialog.init
    if oldInit then
        function baseSkinDialog:init(layerNum, parent)
            local ret = oldInit(self, layerNum, parent)
            helper:initBaseSkin(self)
            return ret
        end
    end

    local oldUpdateShowSkin = baseSkinDialog.updateShowSkin
    if oldUpdateShowSkin then
        function baseSkinDialog:updateShowSkin(resetShow)
            local ret = oldUpdateShowSkin(self, resetShow)
            local showSkinImage = self.bgLayer and tolua.cast(self.bgLayer:getChildByTag(11), "CCNode")
            local skinId = self.selectedSkin or self.useSkinId or 0
            local skinCfgId = getBaseSkinCfgId(skinId)
            helper:onBaseSkinUpdated(self, showSkinImage, skinId, skinCfgId)
            return ret
        end
    end

    local oldDispose = baseSkinDialog.dispose
    if oldDispose then
        function baseSkinDialog:dispose()
            helper:disposeBaseSkin(self)
            return oldDispose(self)
        end
    end
end

function baseWallAndSkinDebug:patchBaseWallDialog()
    if baseWallDialog == nil then
        return
    end
    if baseWallDialog.__wallDebugPatched == true then
        return
    end
    local helper = self

    local oldInit = baseWallDialog.init
    if oldInit then
        function baseWallDialog:init(layerNum, parent)
            local ret = oldInit(self, layerNum, parent)
            helper:init(self)
            return ret
        end
    end

    local oldUpdateShowWall = baseWallDialog.updateShowWall
    if oldUpdateShowWall then
        function baseWallDialog:updateShowWall(resetShow, resetSkin)
            local ret = oldUpdateShowWall(self, resetShow, resetSkin)
            local showSkinImage = self.bgLayer and tolua.cast(self.bgLayer:getChildByTag(11), "CCSprite")
            if showSkinImage then
                local frontEff = tolua.cast(showSkinImage:getChildByTag(1111), "CCNode")
                local afterEff = tolua.cast(showSkinImage:getChildByTag(2222), "CCNode")
                local _, wallCfgId = baseWallVoApi:getWallPicByCfgId(self.selectedWall or self.useWallId or 0)
                local skinId = baseSkinVoApi:getUseSkinId() or 0
                local skinCfgId = getBaseSkinCfgId(skinId)
                helper:onWallEffectsUpdated(self, showSkinImage, frontEff, afterEff, wallCfgId or 0, skinId, skinCfgId)
            else
                helper:onWallEffectsUpdated(self, nil, nil, nil, 0, 0, 0)
            end
            return ret
        end
    end

    local oldTick = baseWallDialog.tick
    if oldTick then
        function baseWallDialog:tick()
            local ret = oldTick(self)
            helper:onTick(self)
            return ret
        end
    end

    local oldDispose = baseWallDialog.dispose
    if oldDispose then
        function baseWallDialog:dispose()
            helper:dispose(self)
            return oldDispose(self)
        end
    end
    -- 所有调试包装安装完成后再置标记，避免重复包装。
    baseWallDialog.__wallDebugPatched = true
end

function baseWallAndSkinDebug:patchBaseMoveSkinTab()
    if baseMoveSkinTab == nil then
        return
    end
    if baseMoveSkinTab.__moveSkinDebugPatched == true then
        return
    end
    baseMoveSkinTab.__moveSkinDebugPatched = true
    local helper = self

    local oldInit = baseMoveSkinTab.init
    if oldInit then
        function baseMoveSkinTab:init(layerNum, parent)
            local ret = oldInit(self, layerNum, parent)
            helper:initMoveSkin(self)
            return ret
        end
    end

    local oldUpdateShowWall = baseMoveSkinTab.updateShowWall
    if oldUpdateShowWall then
        function baseMoveSkinTab:updateShowWall(resetShow, resetSkin)
            local ret = oldUpdateShowWall(self, resetShow, resetSkin)
            local showSkinImage = self.bgLayer and tolua.cast(self.bgLayer:getChildByTag(11), "CCSprite")
            local buildSp = showSkinImage and tolua.cast(showSkinImage:getChildByTag(1), "CCNode") or nil
            local skinCfgId = 0
            local useSkinId = baseSkinVoApi:getUseSkinId() or 0
            if useSkinId > 0 then
                local _, cfgId = baseSkinVoApi:getSkinPicByCfgId(useSkinId)
                skinCfgId = cfgId or useSkinId
            end
            local _, moveCfgId = baseMoveVoApi:getMovePicByCfgId(self.selectedWall or self.useWallId or 0)
            helper:onMoveSkinEffectsUpdated(self, showSkinImage, buildSp, moveCfgId or 0, skinCfgId)
            return ret
        end
    end

    local oldTick = baseMoveSkinTab.tick
    if oldTick then
        function baseMoveSkinTab:tick()
            local ret = oldTick(self)
            helper:onMoveSkinTick(self)
            return ret
        end
    end

    local oldDispose = baseMoveSkinTab.dispose
    if oldDispose then
        function baseMoveSkinTab:dispose()
            helper:disposeMoveSkin(self)
            return oldDispose(self)
        end
    end
end

function baseWallAndSkinDebug:patchLoadedDialogs()
    self:patchBaseSkinDialog()
    self:patchBaseWallDialog()
    self:patchBaseMoveSkinTab()
end

return baseWallAndSkinDebug

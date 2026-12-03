local baseSkinAndWallPreviewCfg = {}

require "luascript/script/config/gameconfig/baseWallPosCfg"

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

local function isCompleteWallPreviewCfg(cfg)
    return cfg
        and type(cfg.scale1) == "number"
        and cfg.scale1 >= 0.1
        and type(cfg.scale2) == "number"
        and cfg.scale2 >= 0.1
        and type(cfg.x1) == "number"
        and type(cfg.y1) == "number"
        and type(cfg.x2) == "number"
        and type(cfg.y2) == "number"
end

-- 与 baseSkinDialog:updateShowSkin 的原始缩放规则保持一致。
local function getBaseSkinDialogScale(skinCfgId)
    skinCfgId = tonumber(skinCfgId) or 0
    if skinCfgId == 24 or skinCfgId == 49 or skinCfgId == 50 then
        return 1.25
    elseif skinCfgId == 95 then
        return 0.8
    elseif skinCfgId == 96 or skinCfgId == 97 or skinCfgId == 98 then
        return 1.1
    end
    return 1.5
end

-- 与 baseSkinDialog:updateShowSkin 的原始位置规则保持一致，返回相对标准预览点的偏移。
local function getBaseSkinDialogPositionOffset(skinCfgId)
    skinCfgId = tonumber(skinCfgId) or 0
    if skinCfgId == 77 then
        return -20, 20
    elseif skinCfgId == 85 then
        return -20, -60
    elseif skinCfgId == 89 then
        return -36, 0
    elseif skinCfgId == 90 then
        return -20, 0
    elseif skinCfgId == 95 then
        return -20, 60
    elseif skinCfgId == 99 then
        return 0, -40
    end
    return 0, 0
end

function baseSkinAndWallPreviewCfg:getBaseSkinPreviewFinalScale(skinCfgId)
    local cfgId = tonumber(skinCfgId) or 0
    local skinCfg = baseWallPosCfg and baseWallPosCfg.baseSkinPreview
    local cfg = skinCfg and skinCfg[cfgId] or nil
    if cfg and type(cfg.scale) == "number" then
        return math.max(0.1, cfg.scale)
    end
    return getBaseSkinDialogScale(cfgId)
end

function baseSkinAndWallPreviewCfg:getBaseSkinPreviewFinalPosition(dialog, skinCfgId, fallbackX, fallbackY)
    local cfgId = tonumber(skinCfgId) or 0
    local baseX, baseY = getBaseSkinPreviewPosition(dialog)
    local offsetX, offsetY = getBaseSkinDialogPositionOffset(cfgId)
    local finalX = type(fallbackX) == "number" and fallbackX or (baseX + offsetX)
    local finalY = type(fallbackY) == "number" and fallbackY or (baseY + offsetY)
    local skinCfg = baseWallPosCfg and baseWallPosCfg.baseSkinPreview
    local cfg = skinCfg and skinCfg[cfgId] or nil
    if cfg and type(cfg.x) == "number" then
        finalX = baseX + cfg.x
    end
    if cfg and type(cfg.y) == "number" then
        finalY = baseY + cfg.y
    end
    return finalX, finalY
end

function baseSkinAndWallPreviewCfg:applyBaseSkinPreviewCfg(dialog, showSkinImage, skinCfgId)
    if not showSkinImage then
        return
    end
    showSkinImage:setScale(self:getBaseSkinPreviewFinalScale(skinCfgId))
    local x, y = showSkinImage:getPosition()
    local finalX, finalY = self:getBaseSkinPreviewFinalPosition(dialog, skinCfgId, x, y)
    showSkinImage:setPosition(ccp(finalX, finalY))
end

-- 将围墙页签缩放后的基地视觉参考点，换算到基地皮肤页签最终参考点的位置。
local function getBaseWallSkinReferencePoints(showSkinImage, skinCfgId)
    local size = showSkinImage:getContentSize()
    local width = size and size.width or 0
    local height = size and size.height or 0
    local wallRefX, wallRefY = width * 0.5, height * 0.5
    local baseRefX, baseRefY = wallRefX, wallRefY
    local buildSp = tolua.cast(showSkinImage:getChildByTag(1), "CCNode")
    if buildSp then
        wallRefX, wallRefY = buildSp:getPosition()
        baseRefX, baseRefY = wallRefX, wallRefY
        local cfgId = tonumber(skinCfgId) or 0
        if cfgId == 97 or cfgId == 98 or cfgId == 99 then
            -- 围墙页签为这三个动态基地传入了独立 skinPosY；基地皮肤页签使用默认 0.6H。
            baseRefX = width * 0.5
            baseRefY = height * 0.6
        end
    end
    return baseRefX, baseRefY, wallRefX, wallRefY, width, height
end

function baseSkinAndWallPreviewCfg:applyBaseWallSkinPreviewCfg(dialog, showSkinImage, skinCfgId)
    if not showSkinImage then
        return
    end
    local ratio = baseWallPosCfg and baseWallPosCfg.baseWallPreviewSkinScaleRatio
    if type(ratio) ~= "number" or ratio <= 0 then
        ratio = 0.8
    end
    local baseScale = self:getBaseSkinPreviewFinalScale(skinCfgId)
    local wallScale = math.max(0.1, baseScale * ratio)
    showSkinImage:setScale(wallScale)

    local baseX, baseY = self:getBaseSkinPreviewFinalPosition(dialog, skinCfgId)
    local baseRefX, baseRefY, wallRefX, wallRefY, width, height =
        getBaseWallSkinReferencePoints(showSkinImage, skinCfgId)
    local anchor = showSkinImage:getAnchorPoint()
    local anchorX = anchor and anchor.x or 0.5
    local anchorY = anchor and anchor.y or 0
    local anchorInPointsX = width * anchorX
    local anchorInPointsY = height * anchorY
    local finalX = baseX
        + (baseRefX - anchorInPointsX) * baseScale
        - (wallRefX - anchorInPointsX) * wallScale
    local finalY = baseY
        + (baseRefY - anchorInPointsY) * baseScale
        - (wallRefY - anchorInPointsY) * wallScale
    showSkinImage:setPosition(ccp(finalX, finalY))
end

function baseSkinAndWallPreviewCfg:getMoveSkinPreviewCfg(skinCfgId, moveCfgId)
    local moveSkinCfg = baseWallPosCfg and baseWallPosCfg.baseMoveSkinPreview
    local skinMoveCfg = moveSkinCfg and moveSkinCfg[tonumber(skinCfgId) or 0] or nil
    if not skinMoveCfg then
        return nil
    end
    -- 新配置按“基地皮肤 + 传送轨道”组合读取；没有组合项时使用该皮肤的 default 配置。
    local comboCfg = skinMoveCfg[tonumber(moveCfgId) or 0]
    if type(comboCfg) == "table" then
        return comboCfg
    end
    if type(skinMoveCfg.default) == "table" then
        return skinMoveCfg.default
    end
    -- 继续兼容旧版皮肤级 {scale, x, y} 写法。
    if type(skinMoveCfg.scale) == "number"
        or type(skinMoveCfg.x) == "number"
        or type(skinMoveCfg.y) == "number" then
        return skinMoveCfg
    end
    return nil
end

function baseSkinAndWallPreviewCfg:applyMoveSkinPreviewCfg(dialog, showSkinImage, buildSp, skinCfgId, moveCfgId)
    if not dialog or not showSkinImage then
        return
    end

    local cfgId = tonumber(skinCfgId) or 0
    local moveId = tonumber(moveCfgId) or 0
    local target = buildSp or showSkinImage
    local state = dialog.__baseMoveSkinPreviewState
    local cfg = self:getMoveSkinPreviewCfg(cfgId, moveId)

    if not cfg then
        -- 从未应用过轨道预览配置时严格保持原逻辑，不读写节点位置。
        if not state then
            return
        end
        -- 从有配置的皮肤切到无配置皮肤时，只撤销上一条配置产生的偏移。
        if state.target == target then
            target:setPosition(ccp(state.baseX, state.baseY))
            target:setScale(math.max(0.1, state.baseScale or 1))
        elseif state.target == showSkinImage then
            showSkinImage:setPosition(ccp(state.baseX, state.baseY))
            showSkinImage:setScale(math.max(0.1, state.baseScale or 1))
        end
        dialog.__baseMoveSkinPreviewState = nil
        return
    end

    local sameTarget = state
        and state.target == target
        and state.skinCfgId == cfgId

    if not sameTarget then
        -- 外层节点会在不同基地皮肤之间复用，切换目标前先恢复它的原始位置。
        if state
            and state.target == showSkinImage
            and state.baseX ~= nil
            and state.baseY ~= nil then
            showSkinImage:setPosition(ccp(state.baseX, state.baseY))
            showSkinImage:setScale(math.max(0.1, state.baseScale or 1))
        end
        local x, y = target:getPosition()
        state = {
            target = target,
            skinCfgId = cfgId,
            baseX = x,
            baseY = y,
            baseScale = target:getScale() or 1,
        }
        dialog.__baseMoveSkinPreviewState = state
    end

    local offsetX = type(cfg.x) == "number" and cfg.x or 0
    local offsetY = type(cfg.y) == "number" and cfg.y or 0
    state.baseScale = state.baseScale or target:getScale() or 1
    local finalScale = type(cfg.scale) == "number" and math.max(0.1, cfg.scale) or state.baseScale
    target:setScale(finalScale)
    target:setPosition(ccp(state.baseX + offsetX, state.baseY + offsetY))
    state.moveCfgId = moveId
    state.scale = finalScale
    state.offsetX = offsetX
    state.offsetY = offsetY
end

function baseSkinAndWallPreviewCfg:getWallPreviewCfg(skinCfgId, wallCfgId)
    local wallCfg = baseWallPosCfg and baseWallPosCfg.skinCombo
    local skinWallCfg = wallCfg and wallCfg[tonumber(skinCfgId) or 0]
    return skinWallCfg and skinWallCfg[tonumber(wallCfgId) or 0] or nil
end

function baseSkinAndWallPreviewCfg:applyWallPreviewCfg(showSkinImage, frontEff, afterEff, wallCfgId, skinCfgId)
    local cfg = self:getWallPreviewCfg(skinCfgId, wallCfgId)
    if not cfg or not showSkinImage then
        return
    end

    local extraEff = {}
    for i = 1, 4 do
        local effNode = tolua.cast(showSkinImage:getChildByTag(3333 + i), "CCNode")
        if effNode then
            table.insert(extraEff, effNode)
        end
    end

    local basePos = G_getW(showSkinImage) / 2
    local refNode = nil
    local refScale = nil
    local refX, refY = nil, nil
    local targetScale = nil
    local targetX, targetY = nil, nil

    local hasFrontCfg = type(cfg.scale1) == "number"
        or type(cfg.x1) == "number"
        or type(cfg.y1) == "number"
    local hasAfterCfg = type(cfg.scale2) == "number"
        or type(cfg.x2) == "number"
        or type(cfg.y2) == "number"

    if frontEff and (hasFrontCfg or not hasAfterCfg) then
        refNode = frontEff
        refScale = frontEff:getScale() or 1
        refX, refY = frontEff:getPosition()
        targetScale = type(cfg.scale1) == "number" and math.max(0.1, cfg.scale1) or refScale
        targetX = type(cfg.x1) == "number" and (basePos + cfg.x1) or refX
        targetY = type(cfg.y1) == "number" and (basePos + cfg.y1) or refY
    elseif afterEff then
        refNode = afterEff
        refScale = afterEff:getScale() or 1
        refX, refY = afterEff:getPosition()
        targetScale = type(cfg.scale2) == "number" and math.max(0.1, cfg.scale2) or refScale
        targetX = type(cfg.x2) == "number" and (basePos + cfg.x2) or refX
        targetY = type(cfg.y2) == "number" and (basePos + cfg.y2) or refY
    elseif extraEff[1] then
        refNode = extraEff[1]
        refScale = refNode:getScale() or 1
        refX, refY = refNode:getPosition()
        local cfgScale = type(cfg.scale1) == "number" and cfg.scale1 or cfg.scale2
        local cfgX = type(cfg.x1) == "number" and cfg.x1 or cfg.x2
        local cfgY = type(cfg.y1) == "number" and cfg.y1 or cfg.y2
        targetScale = type(cfgScale) == "number" and math.max(0.1, cfgScale) or refScale
        targetX = type(cfgX) == "number" and (basePos + cfgX) or refX
        targetY = type(cfgY) == "number" and (basePos + cfgY) or refY
    end

    local ratio = nil
    local dx, dy = 0, 0
    if refNode then
        ratio = (refScale and refScale > 0) and (targetScale / refScale) or nil
        dx = targetX - refX
        dy = targetY - refY
    end

    if frontEff then
        local x, y = frontEff:getPosition()
        if type(cfg.scale1) == "number" then
            frontEff:setScale(math.max(0.1, cfg.scale1))
        end
        frontEff:setPosition(ccp(
            type(cfg.x1) == "number" and (basePos + cfg.x1) or x,
            type(cfg.y1) == "number" and (basePos + cfg.y1) or y
        ))
    end
    if afterEff then
        local x, y = afterEff:getPosition()
        if type(cfg.scale2) == "number" then
            afterEff:setScale(math.max(0.1, cfg.scale2))
        end
        afterEff:setPosition(ccp(
            type(cfg.x2) == "number" and (basePos + cfg.x2) or x,
            type(cfg.y2) == "number" and (basePos + cfg.y2) or y
        ))
    end

    -- 普通完整配置已由创建链处理；特殊围墙及缺字段配置需要按旧基线联动附加节点。
    local shouldAdjustExtra = wallCfgId == 4
        or wallCfgId == 7
        or wallCfgId == 10
        or not isCompleteWallPreviewCfg(cfg)
    if shouldAdjustExtra and refNode and #extraEff > 0 then
        for _, effNode in ipairs(extraEff) do
            local x, y = effNode:getPosition()
            if ratio then
                local cur = effNode:getScale() or 1
                effNode:setScale(math.max(0.1, cur * ratio))
            end
            effNode:setPosition(ccp(x + dx, y + dy))
        end
    end
end

function baseSkinAndWallPreviewCfg:patchBaseSkinDialog()
    if baseSkinDialog == nil or baseSkinDialog.__baseSkinPreviewCfgPatched == true then
        return
    end

    local helper = self
    local oldUpdateShowSkin = baseSkinDialog.updateShowSkin
    if oldUpdateShowSkin then
        function baseSkinDialog:updateShowSkin(resetShow)
            local ret = oldUpdateShowSkin(self, resetShow)
            local showSkinImage = self.bgLayer and tolua.cast(self.bgLayer:getChildByTag(11), "CCNode")
            local skinId = self.selectedSkin or self.useSkinId or 0
            local skinCfgId = getBaseSkinCfgId(skinId)
            helper:applyBaseSkinPreviewCfg(self, showSkinImage, skinCfgId)
            return ret
        end
        baseSkinDialog.__baseSkinPreviewCfgPatched = true
    end
end

function baseSkinAndWallPreviewCfg:patchBaseWallDialog()
    if baseWallDialog == nil or baseWallDialog.__wallPreviewCfgPatched == true then
        return
    end

    local helper = self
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
                helper:applyBaseWallSkinPreviewCfg(self, showSkinImage, skinCfgId)
                helper:applyWallPreviewCfg(showSkinImage, frontEff, afterEff, wallCfgId or 0, skinCfgId)
            end
            return ret
        end
        -- getter 只有在正式配置补丁安装完成后，才会把 wall4/wall10 留给后置换算。
        baseWallDialog.__wallPreviewCfgPatched = true
    end
end

function baseSkinAndWallPreviewCfg:patchBaseMoveSkinTab()
    if baseMoveSkinTab == nil or baseMoveSkinTab.__baseMoveSkinPreviewCfgPatched == true then
        return
    end

    local helper = self
    local oldUpdateShowWall = baseMoveSkinTab.updateShowWall
    if oldUpdateShowWall then
        function baseMoveSkinTab:updateShowWall(resetShow, resetSkin)
            local ret = oldUpdateShowWall(self, resetShow, resetSkin)
            local showSkinImage = self.bgLayer and tolua.cast(self.bgLayer:getChildByTag(11), "CCSprite")
            if showSkinImage then
                local buildSp = tolua.cast(showSkinImage:getChildByTag(1), "CCNode")
                -- 首次创建页签时 updateShowWall 会在基地皮肤节点生成前调用一次。
                -- 此时不能把偏移提前加到复用的外层节点，否则首轮轨道动画会缓存错误坐标。
                if buildSp or resetSkin == true or self.__baseMoveSkinPreviewState then
                    local skinId = baseSkinVoApi:getUseSkinId() or 0
                    local skinCfgId = getBaseSkinCfgId(skinId)
                    local _, moveCfgId = baseMoveVoApi:getMovePicByCfgId(self.selectedWall or self.useWallId or 0)
                    helper:applyMoveSkinPreviewCfg(self, showSkinImage, buildSp, skinCfgId, moveCfgId or 0)
                end
            end
            return ret
        end
        baseMoveSkinTab.__baseMoveSkinPreviewCfgPatched = true
    end
end

function baseSkinAndWallPreviewCfg:patchLoadedDialogs()
    self:patchBaseSkinDialog()
    self:patchBaseWallDialog()
    self:patchBaseMoveSkinTab()
end

return baseSkinAndWallPreviewCfg

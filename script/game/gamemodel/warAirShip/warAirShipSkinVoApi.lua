-- 战争飞艇皮肤特效
warAirShipSkinVoApi={}

-- 飞艇id和动画对不上，id要做个转换
function G_turnAirShipId(oldId)
	if oldId=="a1" then
		return 1
    elseif oldId=="a2" then
        return 6
    elseif oldId=="a3" then
        return 2
    elseif oldId=="a4" then
        return 3
    elseif oldId=="a5" then
        return 4
    elseif oldId=="a6" then
        return 5
    elseif oldId=="a7" then
        return 7
    elseif oldId=="a8" then
        return 8
    else
        return tonumber(RemoveFirstChar(oldId))
	end
    return oldId
end

---飞艇的相关图 （非UI） 目前只针对 朝向上面的飞艇plist（无运输艇！）
function G_addingOrRemovingAirShipImage(isAdd, shipId, isAll)--isAdd : 如果为 false 或 nil  表示 remove
    local shipIdx=G_turnAirShipId(shipId)
    if isAdd then
        if shipIdx then
            spriteController:addPlist("public/warAirShip/airShip/arpl_ship"..shipIdx.."_2.plist")
            spriteController:addTexture("public/warAirShip/airShip/arpl_ship"..shipIdx.."_2.png")
            if shipIdx == 6 or shipIdx == 7 then
                spriteController:addPlist("public/warAirShip/airShip/arpl_shipPropellerImage"..shipIdx.."_2.plist")
                spriteController:addTexture("public/warAirShip/airShip/arpl_shipPropellerImage"..shipIdx.."_2.png")
            end
        elseif isAll then
            for idx = 1, 7 do
                spriteController:addPlist("public/warAirShip/airShip/arpl_ship"..idx.."_2.plist")
                spriteController:addTexture("public/warAirShip/airShip/arpl_ship"..idx.."_2.png")
                if idx == 6 or idx == 7 then
                    spriteController:addPlist("public/warAirShip/airShip/arpl_shipPropellerImage"..idx.."_2.plist")
                    spriteController:addTexture("public/warAirShip/airShip/arpl_shipPropellerImage"..idx.."_2.png")
                end
            end
        end
        spriteController:addPlist("public/warAirShip/airShip/arpl_shipUniversalImage2.plist")
        spriteController:addTexture("public/warAirShip/airShip/arpl_shipUniversalImage2.png")
    else--remove
        if shipIdx then
            spriteController:removePlist("public/warAirShip/airShip/arpl_ship"..shipIdx.."_2.plist")
            spriteController:removeTexture("public/warAirShip/airShip/arpl_ship"..shipIdx.."_2.png")
            if shipIdx == 6 or shipIdx == 7 then
                spriteController:removePlist("public/warAirShip/airShip/arpl_shipPropellerImage"..shipIdx.."_2.plist")
                spriteController:removeTexture("public/warAirShip/airShip/arpl_shipPropellerImage"..shipIdx.."_2.png")
            end
        elseif isAll then
            for idx = 1, 7 do
                spriteController:removePlist("public/warAirShip/airShip/arpl_ship"..idx.."_2.plist")
                spriteController:removeTexture("public/warAirShip/airShip/arpl_ship"..idx.."_2.png")
                if idx == 6 or idx == 7 then
                    spriteController:removePlist("public/warAirShip/airShip/arpl_shipPropellerImage"..idx.."_2.plist")
                    spriteController:removeTexture("public/warAirShip/airShip/arpl_shipPropellerImage"..idx.."_2.png")
                end
            end
        end
        spriteController:removePlist("public/warAirShip/airShip/arpl_shipUniversalImage2.plist")
        spriteController:removeTexture("public/warAirShip/airShip/arpl_shipUniversalImage2.png")
    end
end

--对精灵做翻转操作
--sprite：需要翻转的精灵，flip：翻转的参数，isChild：是否是子节点
function G_setSpriteFlip(sprite, flip, isChild)
    --对节点进行翻转操作
    if flip.x == true then
        sprite:setFlipX(not sprite:isFlipX())
    end
    if flip.y == true then
        sprite:setFlipY(not sprite:isFlipY())
    end
    if flip.x == true or flip.y == true then
        local ro = sprite:getRotation()
        if ro ~= 0 then
            sprite:setRotation(-ro)
        end
    end
    if isChild == true then --如果是子节点，需要调整相对父节点的坐标
        local parent = tolua.cast(sprite:getParent(), "CCSprite")
        if parent then
            if flip.x == true then
                sprite:setPositionX(parent:getContentSize().width - sprite:getPositionX())
            end
            if flip.y == true then
                sprite:setPositionY(parent:getContentSize().height - sprite:getPositionY())
            end
        end
    end
    --取出子节点递归进行翻转操作
    local childArray = sprite:getChildren()
    if childArray and tolua.cast(childArray, "CCArray") then
        local childCount = childArray:count()
        for k = 0, childCount - 1 do
            local obj = tolua.cast(childArray:objectAtIndex(k), "CCSprite")
            if obj then
                G_setSpriteFlip(obj, flip, true)
            end
        end
    end
end

-- 飞艇皮肤处理
function G_addAirShipSkin(skinId, isReverse, isNoAni, isAddClick, callBack, isUseInBattle, addShadow)
    if skinId == nil then
        do return end
    end
    local imgNum = {s3=2,s4=2}
    if imgNum["s"..skinId] and imgNum["s"..skinId] > 0 then
        local  maxNum = imgNum["s"..skinId] 
        for i = 1, maxNum, 1 do
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShipSkin/airShip_skin"..skinId.."_"..i..".plist")
        end
    else
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShipSkin/airShip_skin"..skinId..".plist")
    end

    local skinSp, shadowSp
    local pIdx = isReverse and 2 or 1

    local skinPicStr = "airship_skin"..skinId.."_"..pIdx..".png"
    if isAddClick then
        local function clickCallBack(hd, fn, index)
            if callBack then callBack(hd, fn, index) end
        end
        skinSp = LuaCCSprite:createWithSpriteFrameName(skinPicStr, clickCallBack)
    else
        skinSp = CCSprite:createWithSpriteFrameName(skinPicStr)
    end

    local skinIdx = tonumber(skinId)
    if isNoAni then
        if skinIdx == 3 then
            if pIdx == 1 then
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_1_fd_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_1_flag_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_1_fu_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
            else
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_2_fu_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_2_fu2_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_2_fud_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
                G_addSp(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), "airship_skin3_2_fd_1.png", {anchorCcp=ccp(0.5,0.5), childNum=1, scale=1})
            end
        end
        return skinSp
    end

    if addShadow then
        local shadowStr = "shipShadow_"..pIdx..".png"
        shadowSp = G_addSp(skinSp, ccp(296, -84), shadowStr, {anchorCcp=ccp(0.5,0.5), childNum=1, scale=2})
    end

    -- 动画处理
    if skinIdx == 1 then
        skinSp:setOpacity(0)
        G_addOneEff(skinSp, getCenterPoint(skinSp), 9, "airship_skin1_"..pIdx.."_",{delay=0.2,startIdx=0, isblend=false, childNum=1, anchorCcp=ccp(0.5,0.5)})
    elseif skinIdx == 2 then
        -- 烟雾
        local smokeSp = G_addOneEff(skinSp, getCenterPoint(skinSp), 19, "airship_skin2_smoke"..pIdx.."_",{delay=0.2,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=2, scale=2, anchorCcp=ccp(0.5,0.5)})
        for i = 1, 2, 1 do
            local timeDelay = CCDelayTime:create(3+i-1)

            local function showRepeat()
                local repeatSp = G_addSp(skinSp, getCenterPoint(skinSp), "airship_skin2_"..pIdx.."_repeat_0.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=2, anchorCcp=ccp(0.5,0.5)})
                local seq = G_getImageSequenceAnimate("airship_skin2_"..pIdx.."_repeat_", 0, 9, 0.2)
                repeatSp:runAction(CCRepeatForever:create(G_getActionSequence({seq})))
            end
            skinSp:runAction(G_getActionSequence({timeDelay, CCCallFunc:create(showRepeat)}))
        end
        -- 动画1，2， 3
        for i = 1, 3, 1 do
            local effSpStr = "airship_skin2_"..pIdx.."_eff"..i.."_"
            G_addOneEff(skinSp, getCenterPoint(skinSp), 7, effSpStr,{delay=2/8,startIdx=0, isblend=false, childNum=1, anchorCcp=ccp(0.5,0.5)})
        end
    elseif skinIdx == 3 then
        if pIdx == 1 then
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_a1_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_fd_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=-1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 19, "airship_skin3_1_fg_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_flag_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_fu_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_tr_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_trd_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=-1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_1_wd_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
        else
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_fu_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_fu2_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_fud_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=-1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_fd_",{isblend=false,delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_heil_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 19, "airship_skin3_2_fg_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_flag_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin3_2_tl_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
        end
    elseif skinIdx == 4 then
        if pIdx == 1 then
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_1_heli_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_1_heli2_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_1_glow_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
        else
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_2_heli1_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_2_heli2_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_2_heli3_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_2_heli4_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_2_heli5_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin4_2_glow_",{delay=0.1,startIdx=0, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
        end
    elseif skinIdx == 5 then
        if pIdx == 1 then
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin5_1_qz_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin5_1_twg_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
        else
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin5_2_qz1_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin5_2_qz2_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
            G_addOneEff(skinSp, ccp(G_getW(skinSp)/2,G_getH(skinSp)/2), 9, "airship_skin5_2_twg_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, scale=1, anchorCcp=ccp(0.5,0.5)})
        end
    elseif skinIdx == 6 then
        G_addOneEff(skinSp, getCenterPoint(skinSp), 9, "airship_skin6_"..pIdx.."_glow1_",{delay=0.1, startIdx=0, childNum=3, blendInfo={GL_SRC_ALPHA,GL_ONE}, anchorCcp=ccp(0.5,0.5)})
        local fadeSp = G_addSp(skinSp, getCenterPoint(skinSp), "airship_skin6_"..pIdx.."_glow3.png", {anchorCcp=ccp(0.5,0.5), childNum=3, anchorCcp=ccp(0.5,0.5)})
        fadeSp:setOpacity(0)
        fadeSp:runAction(CCRepeatForever:create(G_getActionSequence({CCFadeIn:create(1), CCFadeOut:create(1)})))
        
        if pIdx == 2 then
            G_addOneEff(skinSp, getCenterPoint(skinSp), 9, "airship_skin6_2_glow2_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE}, childNum=1, anchorCcp=ccp(0.5,0.5)})
        end
        
        for i = 1, 2, 1 do
            G_addSp(skinSp, getCenterPoint(skinSp), "airship_skin6_"..pIdx.."_sp"..i..".png", {anchorCcp=ccp(0.5,0.5), childNum=2, anchorCcp=ccp(0.5,0.5)})
        end
    elseif skinIdx == 7 then
        G_addOneEff(skinSp, getCenterPoint(skinSp), 9, "airship_skin7_"..pIdx.."_glow1_",{delay=0.1, startIdx=0, childNum=-1, anchorCcp=ccp(0.5,0.5), isblend=false})
        G_addOneEff(skinSp, getCenterPoint(skinSp), 9, "airship_skin7_"..pIdx.."_glow2_",{delay=0.1, startIdx=0, childNum=-1, anchorCcp=ccp(0.5,0.5), isblend=false})
    end
    return skinSp, shadowSp
end

----飞艇动画 isNoAni: 只返回 飞艇单图 、 isReverse : true 飞艇朝向上面，false（nil) 为默认朝向下面（正面）
----isUseInBattle:(类型table) 战斗内使用, addShadow:添加阴影
function G_showAirShip(asId, isReverse, isNoAni, isAddClick, callBack, isUseInBattle, addShadow, ptb)
    local paramTb = ptb or {}
    local airShipId = G_turnAirShipId(asId)
    if airShipId then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShip/arpl_ship"..airShipId..".plist")
        if airShipId == 1 or airShipId == 6 or airShipId == 7 then
            CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/warAirShip/airShip/arpl_shipPropellerImage"..airShipId..".plist")
        end
    end
    local pIdx = isReverse and 2 or 1
    local skinId
    if paramTb.skinId then
        skinId = paramTb.skinId
    else
        if paramTb.useParam then -- 只用参数传过来的飞艇id
        else
            skinId = warAirShipVoApi:getSkinIdByAid(asId)
        end
    end

    if skinId then -- 飞艇皮肤处理
        local skinSp, shadowSp = G_addAirShipSkin(skinId, isReverse, isNoAni, isAddClick, callBack, isUseInBattle, addShadow)
        return skinSp, shadowSp
    end
    -- print("airShipId------>>>>",airShipId, pIdx)
    local airShipSp, defutAddPic, shadowSp
    
    if isAddClick then
        local function clickCallBack(hd, fn, index)
            if callBack then callBack(hd, fn, index) end
        end
        airShipSp = LuaCCSprite:createWithSpriteFrameName("arpl_ship"..airShipId.."_"..pIdx..".png", clickCallBack)
    else
        airShipSp = CCSprite:createWithSpriteFrameName("arpl_ship"..airShipId.."_"..pIdx..".png")
    end
    
    if airShipId == 1 or airShipId == 6 or airShipId == 7 then
        defutAddPic = CCSprite:createWithSpriteFrameName("arpl_ship"..airShipId.."_"..pIdx.."_propeller1.png")
    else
        defutAddPic = CCSprite:createWithSpriteFrameName("arpl_shipUniversalRopeller"..pIdx.."_1.png")
    end
    if airShipId>=9 then
    else
        defutAddPic:setPosition(getCenterPoint(airShipSp, 10))
        defutAddPic:setTag(11)
        airShipSp:addChild(defutAddPic, 5)
        defutAddPic:setVisible(airShipId ~= 8)
    end
    
    if isNoAni then
        return airShipSp
    end
    
    if airShipId > 1 then
        if addShadow then
            local shadowStr = "shipShadow_"..pIdx..".png"
            if airShipId == 6 then
                shadowStr = "shipShadowG1_"..pIdx..".png"
            elseif airShipId == 7 then
                shadowStr = "shipShadowG2_"..pIdx..".png"
            end
            
            shadowSp = CCSprite:createWithSpriteFrameName(shadowStr)
            shadowSp:setPosition(296, -84)
            shadowSp:setScale(2)
            airShipSp:addChild(shadowSp)
        end
        
        local airShipSp2 = CCSprite:createWithSpriteFrameName("arpl_ship"..airShipId.."_"..pIdx..".png")
        airShipSp2:setPosition(getCenterPoint(airShipSp))
        airShipSp:addChild(airShipSp2, 3)
    end
    
    local shipWidth, shiHeight = airShipSp:getContentSize().width, airShipSp:getContentSize().height
    
    if not isReverse then--正向
        local propellerNum = 7
        if airShipId == 1 then
            propellerNum = 6
        elseif airShipId == 6 then
            propellerNum = 8
        end
        
        local pzArr = CCArray:create()
        if airShipId == 1 or airShipId == 6 or airShipId == 7 then
            for kk = 1, propellerNum do
                local nameStr = "arpl_ship"..airShipId.."_"..pIdx.."_propeller"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
        else
            for kk = 1, propellerNum do
                local nameStr = "arpl_shipUniversalRopeller"..pIdx.."_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
        end

        if airShipId>=9 then
        else
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.08)
            local animate = CCAnimate:create(animation)
            local repeatAnimt = CCRepeatForever:create(animate)
            defutAddPic:runAction(repeatAnimt)
        end
        
        if airShipId < 5 then
            if airShipId == 1 then
                local sideLgithBlueSp = CCSprite:createWithSpriteFrameName("arpl_ship1_1_sideLightBlue.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                sideLgithBlueSp:setBlendFunc(blendFunc)
                
                sideLgithBlueSp:setPosition(shipWidth * 0.5 - 10, 210)
                airShipSp:addChild(sideLgithBlueSp, 5)
                
                local FadeIn = CCFadeIn:create(1.2)
                local FadeOut = CCFadeOut:create(1.2)
                local fseq = CCSequence:createWithTwoActions(FadeIn, FadeOut)
                local repeatFseq = CCRepeatForever:create(fseq)
                sideLgithBlueSp:runAction(repeatFseq)
                
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_ship1_1_flickerBlue1.png")
                flickerSp1:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local flArr1 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship1_1_flickerBlue"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    flArr1:addObject(frame)
                end
                local animation = CCAnimation:createWithSpriteFrames(flArr1)
                animation:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(animation)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(231, 175))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 5)
                
                local flickerSp2 = CCSprite:createWithSpriteFrameName("arpl_ship1_1_flickerBlue1.png")
                flickerSp2:setScale(1.2)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp2:setBlendFunc(blendFunc)
                
                local flArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship1_1_flickerBlue"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    flArr2:addObject(frame)
                end
                local animation2 = CCAnimation:createWithSpriteFrames(flArr2)
                animation2:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(animation2)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp2:setPosition(ccp(257, 119))
                flickerSp2:runAction(repeatForever)
                airShipSp:addChild(flickerSp2, 5)
                
                --117 231 arpl_ship1_1_spinWipes1 15
                local spinWipesSp = CCSprite:createWithSpriteFrameName("arpl_ship1_1_spinWipes1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                spinWipesSp:setBlendFunc(blendFunc)
                
                local spinArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship1_1_spinWipes"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    spinArr:addObject(frame)
                end
                local animation2 = CCAnimation:createWithSpriteFrames(spinArr)
                animation2:setDelayPerUnit(0.07)
                local animate = CCAnimate:create(animation2)
                local repeatForever = CCRepeatForever:create(animate)
                spinWipesSp:setPosition(ccp(117, 238))
                spinWipesSp:runAction(repeatForever)
                airShipSp:addChild(spinWipesSp, 5)
                
                --305 255
                local stripWipesSp = CCSprite:createWithSpriteFrameName("arpl_ship1_1_stripWipes1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                stripWipesSp:setBlendFunc(blendFunc)
                
                local stripArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship1_1_stripWipes"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    stripArr:addObject(frame)
                end
                local animation2 = CCAnimation:createWithSpriteFrames(stripArr)
                animation2:setDelayPerUnit(0.07)
                local animate = CCAnimate:create(animation2)
                local repeatForever = CCRepeatForever:create(animate)
                stripWipesSp:setPosition(ccp(281, 244))
                stripWipesSp:runAction(repeatForever)
                airShipSp:addChild(stripWipesSp, 5)
            elseif airShipId == 2 then
                
                local flickerSp = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp:setPosition(ccp(127, 82))
                flickerSp:runAction(repeatForever)
                airShipSp:addChild(flickerSp, 5)
                
                local lightOrgSp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_lightOrg.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                lightOrgSp:setBlendFunc(blendFunc)
                
                lightOrgSp:setPosition(113, 92)
                airShipSp:addChild(lightOrgSp, 5)
                
                local orgLightSp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_orgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLightSp:setBlendFunc(blendFunc)
                
                local orgLgithFadeOut = CCFadeTo:create(0.4, 255 * 0.4)
                local orgLgithFadeIn = CCFadeTo:create(0.6, 255)
                local orgLightArr = CCArray:create()
                orgLightArr:addObject(orgLgithFadeOut)
                orgLightArr:addObject(orgLgithFadeIn)
                local orgLightSeq = CCSequence:create(orgLightArr)
                local orgLightRepeat = CCRepeatForever:create(orgLightSeq)
                orgLightSp:runAction(orgLightRepeat)
                orgLightSp:setPosition(182, 111)
                airShipSp:addChild(orgLightSp, 5)
                
                local org1Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_org1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                org1Sp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        org1Sp:setVisible(false)
                        local bDet1 = CCDelayTime:create(isUseInBattle.inT)
                        local function org1VisibleTrueCall()
                            org1Sp:setVisible(true)
                            
                            local org1FadeOut = CCFadeTo:create(1, 255 * 0.2)
                            local org1FadeIn = CCFadeTo:create(1, 255)
                            local org1Det = CCDelayTime:create(1.32 * G_battleSpeed)
                            local org1Arr = CCArray:create()
                            org1Arr:addObject(org1FadeOut)
                            org1Arr:addObject(org1FadeIn)
                            org1Arr:addObject(org1Det)
                            local org1Seq = CCSequence:create(org1Arr)
                            local org1Repeat = CCRepeatForever:create(org1Seq)
                            org1Sp:runAction(org1Repeat)
                        end
                        local org1VisCall = CCCallFunc:create(org1VisibleTrueCall)
                        local bArr = CCArray:create()
                        bArr:addObject(bDet1)
                        bArr:addObject(org1VisCall)
                        local bSeq = CCSequence:create(bArr)
                        org1Sp:runAction(bSeq)
                    end
                else
                    local org1FadeOut = CCFadeTo:create(1, 255 * 0.2)
                    local org1FadeIn = CCFadeTo:create(1, 255)
                    local org1Det = CCDelayTime:create(1.32)
                    local org1Arr = CCArray:create()
                    org1Arr:addObject(org1FadeOut)
                    org1Arr:addObject(org1FadeIn)
                    org1Arr:addObject(org1Det)
                    local org1Seq = CCSequence:create(org1Arr)
                    local org1Repeat = CCRepeatForever:create(org1Seq)
                    
                    org1Sp:runAction(org1Repeat)
                end
                org1Sp:setPosition(244, 126)
                airShipSp:addChild(org1Sp, 5)
                
                local org2Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_org2.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                org2Sp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        org2Sp:setVisible(false)
                        local bDet1 = CCDelayTime:create(isUseInBattle.inT)
                        local function org2VisibleTrueCall()
                            org2Sp:setVisible(true)
                            
                            local org2Det1 = CCDelayTime:create(0.66 * G_battleSpeed)
                            local org2FadeOut = CCFadeTo:create(1, 255 * 0.2)
                            local org2FadeIn = CCFadeTo:create(1, 255)
                            local org2Det2 = CCDelayTime:create(0.66 * G_battleSpeed)
                            local org2Arr = CCArray:create()
                            org2Arr:addObject(org2Det1)
                            org2Arr:addObject(org2FadeOut)
                            org2Arr:addObject(org2FadeIn)
                            org2Arr:addObject(org2Det2)
                            local org2Seq = CCSequence:create(org2Arr)
                            local org2Repeat = CCRepeatForever:create(org2Seq)
                            org2Sp:runAction(org2Repeat)
                        end
                        local org2VisCall = CCCallFunc:create(org2VisibleTrueCall)
                        local bArr = CCArray:create()
                        bArr:addObject(bDet1)
                        bArr:addObject(org2VisCall)
                        local bSeq = CCSequence:create(bArr)
                        org2Sp:runAction(bSeq)
                    end
                else
                    local org2Det1 = CCDelayTime:create(0.66)
                    local org2FadeOut = CCFadeTo:create(1, 255 * 0.2)
                    local org2FadeIn = CCFadeTo:create(1, 255)
                    local org2Det2 = CCDelayTime:create(0.66)
                    local org2Arr = CCArray:create()
                    org2Arr:addObject(org2Det1)
                    org2Arr:addObject(org2FadeOut)
                    org2Arr:addObject(org2FadeIn)
                    org2Arr:addObject(org2Det2)
                    local org2Seq = CCSequence:create(org2Arr)
                    local org2Repeat = CCRepeatForever:create(org2Seq)
                    
                    org2Sp:runAction(org2Repeat)
                end
                org2Sp:setPosition(263, 135)
                airShipSp:addChild(org2Sp, 5)
                
                local org3Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_org3.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                org3Sp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        org3Sp:setVisible(false)
                        local bDet1 = CCDelayTime:create(isUseInBattle.inT)
                        local function org3VisibleTrueCall()
                            org3Sp:setVisible(true)
                            
                            local org3Det = CCDelayTime:create(1.32 * G_battleSpeed)
                            local org3FadeOut = CCFadeTo:create(1, 255 * 0.2)
                            local org3FadeIn = CCFadeTo:create(1, 255)
                            local org3Arr = CCArray:create()
                            org3Arr:addObject(org3Det)
                            org3Arr:addObject(org3FadeOut)
                            org3Arr:addObject(org3FadeIn)
                            
                            local org3Seq = CCSequence:create(org3Arr)
                            local org3Repeat = CCRepeatForever:create(org3Seq)
                            org3Sp:runAction(org3Repeat)
                        end
                        local org3VisCall = CCCallFunc:create(org3VisibleTrueCall)
                        local bArr = CCArray:create()
                        bArr:addObject(bDet1)
                        bArr:addObject(org3VisCall)
                        local bSeq = CCSequence:create(bArr)
                        org3Sp:runAction(bSeq)
                    end
                else
                    local org3Det = CCDelayTime:create(1.32)
                    local org3FadeOut = CCFadeTo:create(1, 255 * 0.2)
                    local org3FadeIn = CCFadeTo:create(1, 255)
                    local org3Arr = CCArray:create()
                    org3Arr:addObject(org3Det)
                    org3Arr:addObject(org3FadeOut)
                    org3Arr:addObject(org3FadeIn)
                    
                    local org3Seq = CCSequence:create(org3Arr)
                    local org3Repeat = CCRepeatForever:create(org3Seq)
                    
                    org3Sp:runAction(org3Repeat)
                end
                org3Sp:setPosition(280, 145)
                airShipSp:addChild(org3Sp, 5)
                
                local blueLight1Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_bluelight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLight1Sp:setBlendFunc(blendFunc)
                
                local blFadeOut = CCFadeTo:create(1, 255 * 0.4)
                local blFadeIn = CCFadeTo:create(1, 255)
                local blArr = CCArray:create()
                blArr:addObject(blFadeOut)
                blArr:addObject(blFadeIn)
                local blSeq = CCSequence:create(blArr)
                local blRepeat = CCRepeatForever:create(blSeq)
                blueLight1Sp:runAction(blRepeat)
                blueLight1Sp:setPosition(309, 167)
                airShipSp:addChild(blueLight1Sp, 5)
                
                local blueLight2Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_bluelight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLight2Sp:setBlendFunc(blendFunc)
                
                local bl2FadeOut = CCFadeTo:create(1, 255 * 0.4)
                local bl2FadeIn = CCFadeTo:create(1, 255)
                local bl2Arr = CCArray:create()
                bl2Arr:addObject(bl2FadeOut)
                bl2Arr:addObject(bl2FadeIn)
                local bl2Seq = CCSequence:create(bl2Arr)
                local bl2Repeat = CCRepeatForever:create(bl2Seq)
                blueLight2Sp:runAction(bl2Repeat)
                blueLight2Sp:setPosition(274, 150)
                airShipSp:addChild(blueLight2Sp, 5)
                
                local blueLight3Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_bluelight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLight3Sp:setBlendFunc(blendFunc)
                
                local bl3FadeOut = CCFadeTo:create(1, 255 * 0.4)
                local bl3FadeIn = CCFadeTo:create(1, 255)
                local bl3Arr = CCArray:create()
                bl3Arr:addObject(bl3FadeOut)
                bl3Arr:addObject(bl3FadeIn)
                local bl3Seq = CCSequence:create(bl3Arr)
                local bl3Repeat = CCRepeatForever:create(bl3Seq)
                blueLight3Sp:setFlipX(true)
                blueLight3Sp:setRotation(25)
                blueLight3Sp:runAction(bl3Repeat)
                blueLight3Sp:setPosition(120, 165)
                airShipSp:addChild(blueLight3Sp, 1)
                
                --19
                local blueWipesSp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_blue_1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueWipesSp:setBlendFunc(blendFunc)
                
                local bwArr = CCArray:create()
                for kk = 1, 19 do
                    local nameStr = "arpl_ship2_1_blue_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    bwArr:addObject(frame)
                end
                local bwAnim = CCAnimation:createWithSpriteFrames(bwArr)
                bwAnim:setDelayPerUnit(0.07)
                local animate = CCAnimate:create(bwAnim)
                local repeatForever = CCRepeatForever:create(animate)
                blueWipesSp:setPosition(ccp(227, 175))
                blueWipesSp:runAction(repeatForever)
                airShipSp:addChild(blueWipesSp, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(290, 185))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 1)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                local tfArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipFire"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tfArr:addObject(frame)
                end
                local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                tfAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tfAnim)
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl() shipTailFlameSp:setVisible(true) end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local repeatForever = CCRepeatForever:create(animate)
                        battleArr:addObject(repeatForever)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(290, 185))
                airShipSp:addChild(shipTailFlameSp, 1)
            elseif airShipId == 3 then
                
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp1:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(147, 139))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 5)
                
                local flickerSp2 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp2:setBlendFunc(blendFunc)
                
                local filickerArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr2:addObject(frame)
                end
                local flickerAnim2 = CCAnimation:createWithSpriteFrames(filickerArr2)
                flickerAnim2:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp2:setPosition(ccp(243, 92))
                flickerSp2:runAction(repeatForever)
                airShipSp:addChild(flickerSp2, 5)
                
                --arpl_ship3_1_orgLight1.png
                local orgLight1 = CCSprite:createWithSpriteFrameName("arpl_ship3_1_orgLight1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLight1:setBlendFunc(blendFunc)
                
                local olFadeOut = CCFadeTo:create(0.5, 255 * 0.25)
                local olFadeIn = CCFadeTo:create(0.5, 255)
                local olArr = CCArray:create()
                olArr:addObject(olFadeOut)
                olArr:addObject(olFadeIn)
                local olSeq = CCSequence:create(olArr)
                local olRepeat = CCRepeatForever:create(olSeq)
                orgLight1:runAction(olRepeat)
                orgLight1:setPosition(267, 201)
                airShipSp:addChild(orgLight1, 5)
                
                local orgLight2 = CCSprite:createWithSpriteFrameName("arpl_ship3_1_orgLight2.png")
                orgLight2:setOpacity(255 * 0.25)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLight2:setBlendFunc(blendFunc)
                
                local ol2FadeOut = CCFadeTo:create(0.5, 255)
                local ol2FadeIn = CCFadeTo:create(0.5, 255 * 0.25)
                local ol2Arr = CCArray:create()
                ol2Arr:addObject(ol2FadeOut)
                ol2Arr:addObject(ol2FadeIn)
                local ol2Seq = CCSequence:create(ol2Arr)
                local ol2Repeat = CCRepeatForever:create(ol2Seq)
                orgLight2:runAction(ol2Repeat)
                orgLight2:setPosition(260, 131)
                airShipSp:addChild(orgLight2, 5)
                
                local jetSp = CCSprite:createWithSpriteFrameName("arpl_ship3_1_jetLight1.png")
                jetSp:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                jetSp:setBlendFunc(blendFunc)
                
                local jetArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship3_1_jetLight"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    jetArr:addObject(frame)
                end
                local jetAnimtion = CCAnimation:createWithSpriteFrames(jetArr)
                jetAnimtion:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(jetAnimtion)
                local repeatForever = CCRepeatForever:create(animate)
                jetSp:setPosition(ccp(149.5, 108.5))
                jetSp:runAction(repeatForever)
                airShipSp:addChild(jetSp, 5)
                --
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setScale(0.75)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(276, 194))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 1)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setScale(0.75)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr:addObject(frame)
                            end
                            local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                            tfAnim:setDelayPerUnit(0.05)
                            local animate = CCAnimate:create(tfAnim)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr:addObject(frame)
                    end
                    local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                    tfAnim:setDelayPerUnit(0.05)
                    local animate = CCAnimate:create(tfAnim)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(276, 194))
                airShipSp:addChild(shipTailFlameSp, 1)
                ----
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp2:setPosition(ccp(325, 176))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 1)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.05)
                            local animate2 = CCAnimate:create(tfAnim2)
                            local repeatForever = CCRepeatForever:create(animate2)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.05)
                    local animate2 = CCAnimate:create(tfAnim2)
                    local repeatForever = CCRepeatForever:create(animate2)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                shipTailFlameSp2:setPosition(ccp(325, 176))
                airShipSp:addChild(shipTailFlameSp2, 1)
            elseif airShipId == 4 then
                
                local triangleSp = CCSprite:createWithSpriteFrameName("arpl_ship4_1_triangleOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                triangleSp:setBlendFunc(blendFunc)
                
                triangleSp:setPosition(174.5, 91.5)
                airShipSp:addChild(triangleSp, 5)
                
                local circleSp = CCSprite:createWithSpriteFrameName("arpl_ship4_1_circleOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                circleSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        circleSp:setVisible(false)
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local blink = CCBlink:create(1, 3)
                        local function cSpShowHandl() circleSp:setVisible(true) end
                        local cSpCall = CCCallFunc:create(cSpShowHandl)
                        local cArr = CCArray:create()
                        cArr:addObject(det)
                        cArr:addObject(blink)
                        cArr:addObject(cSpCall)
                        local cSeq = CCSequence:create(cArr)
                        circleSp:runAction(cSeq)
                    end
                end
                
                circleSp:setPosition(310, 145)
                airShipSp:addChild(circleSp, 5)
                
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp1:setScale(0.8)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(151, 132))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 5)
                
                local flickerSp2 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp2:setScale(1.5)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp2:setBlendFunc(blendFunc)
                
                local filickerArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr2:addObject(frame)
                end
                local flickerAnim2 = CCAnimation:createWithSpriteFrames(filickerArr2)
                flickerAnim2:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(flickerAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp2:setPosition(ccp(121, 103))
                flickerSp2:runAction(repeatForever)
                airShipSp:addChild(flickerSp2, 5)
                
                local flickerSp3 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp3:setScale(0.85)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp3:setBlendFunc(blendFunc)
                
                local filickerArr3 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr3:addObject(frame)
                end
                local flickerAnim3 = CCAnimation:createWithSpriteFrames(filickerArr3)
                flickerAnim3:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(flickerAnim3)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp3:setPosition(ccp(121, 85))
                flickerSp3:runAction(repeatForever)
                airShipSp:addChild(flickerSp3, 5)
                
                local verticalBar = CCSprite:createWithSpriteFrameName("arpl_ship4_1_verticalBarOrgLight.png")
                verticalBar:setOpacity(255 * 0.25)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                verticalBar:setBlendFunc(blendFunc)
                
                local vbFadeOut = CCFadeTo:create(1, 255 * 0.5)
                local vbFadeIn = CCFadeTo:create(1, 255)
                local vbArr = CCArray:create()
                vbArr:addObject(vbFadeOut)
                vbArr:addObject(vbFadeIn)
                local vbSeq = CCSequence:create(vbArr)
                local vbRepeat = CCRepeatForever:create(vbSeq)
                verticalBar:runAction(vbRepeat)
                verticalBar:setPosition(268.5, 196.5)
                airShipSp:addChild(verticalBar, 5)
                
                local squareOrgLightSp = CCSprite:createWithSpriteFrameName("arpl_ship4_1_squareOrgLight.png")
                squareOrgLightSp:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                squareOrgLightSp:setBlendFunc(blendFunc)
                
                local solFadeOut = CCFadeTo:create(0.75, 255)
                local solFadeIn = CCFadeTo:create(0.75, 0)
                local solArr = CCArray:create()
                solArr:addObject(solFadeOut)
                solArr:addObject(solFadeIn)
                local solSeq = CCSequence:create(solArr)
                local solRepeat = CCRepeatForever:create(solSeq)
                squareOrgLightSp:runAction(solRepeat)
                squareOrgLightSp:setPosition(272.5, 155)
                airShipSp:addChild(squareOrgLightSp, 5)
                
                local squareOrgLightSp2 = CCSprite:createWithSpriteFrameName("arpl_ship4_1_squareOrgLight.png")
                squareOrgLightSp2:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                squareOrgLightSp2:setBlendFunc(blendFunc)
                
                local function runFadeHandl()
                    local sol2FadeOut = CCFadeTo:create(0.75, 255)
                    local sol2FadeIn = CCFadeTo:create(0.75, 0)
                    local sol2Arr = CCArray:create()
                    sol2Arr:addObject(sol2FadeOut)
                    sol2Arr:addObject(sol2FadeIn)
                    local sol2Seq = CCSequence:create(sol2Arr)
                    local sol2Repeat = CCRepeatForever:create(sol2Seq)
                    squareOrgLightSp2:runAction(sol2Repeat)
                end
                local fadeCall = CCCallFunc:create(runFadeHandl)
                local solDet = CCDelayTime:create(0.45)
                local solbeginArr = CCArray:create()
                solbeginArr:addObject(solDet)
                solbeginArr:addObject(fadeCall)
                local solbeginSeq = CCSequence:create(solbeginArr)
                squareOrgLightSp2:runAction(solbeginSeq)
                
                squareOrgLightSp2:setPosition(264.5, 151)
                airShipSp:addChild(squareOrgLightSp2, 5)
                
                local squareOrgLightSp3 = CCSprite:createWithSpriteFrameName("arpl_ship4_1_squareOrgLight.png")
                squareOrgLightSp3:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                squareOrgLightSp3:setBlendFunc(blendFunc)
                
                local function runFadeHandl3()
                    local sol3FadeOut = CCFadeTo:create(0.75, 255)
                    local sol3FadeIn = CCFadeTo:create(0.75, 0)
                    local sol3Arr = CCArray:create()
                    sol3Arr:addObject(sol3FadeOut)
                    sol3Arr:addObject(sol3FadeIn)
                    local sol3Seq = CCSequence:create(sol3Arr)
                    local sol3Repeat = CCRepeatForever:create(sol3Seq)
                    squareOrgLightSp3:runAction(sol3Repeat)
                end
                local fadeCall3 = CCCallFunc:create(runFadeHandl3)
                local solDet3 = CCDelayTime:create(0.9)
                local solbeginArr3 = CCArray:create()
                solbeginArr3:addObject(solDet3)
                solbeginArr3:addObject(fadeCall3)
                local solbeginSeq3 = CCSequence:create(solbeginArr3)
                squareOrgLightSp3:runAction(solbeginSeq3)
                
                squareOrgLightSp3:setPosition(256.5, 147.5)
                airShipSp:addChild(squareOrgLightSp3, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setScale(0.75)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(322, 204))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 1)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setScale(0.75)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr:addObject(frame)
                            end
                            local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                            tfAnim:setDelayPerUnit(0.05)
                            local animate = CCAnimate:create(tfAnim)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr:addObject(frame)
                    end
                    local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                    tfAnim:setDelayPerUnit(0.05)
                    local animate = CCAnimate:create(tfAnim)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(322, 204))
                airShipSp:addChild(shipTailFlameSp, 1)
                ----
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp2:setPosition(ccp(328, 172))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 1)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailSmokeSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.05)
                            local animate = CCAnimate:create(tfAnim2)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.05)
                    local animate = CCAnimate:create(tfAnim2)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                shipTailFlameSp2:setPosition(ccp(328, 172))
                airShipSp:addChild(shipTailFlameSp2, 1)
            end
        else
            if airShipId == 5 then
                
                local yellowBeamSp = CCSprite:createWithSpriteFrameName("arpl_ship5_1_yellowBeam.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                yellowBeamSp:setBlendFunc(blendFunc)
                
                local ybFadeOut = CCFadeTo:create(1, 255 * 0.5)
                local ybFadeIn = CCFadeTo:create(1, 255)
                local ybArr = CCArray:create()
                ybArr:addObject(ybFadeOut)
                ybArr:addObject(ybFadeIn)
                local ybSeq = CCSequence:create(ybArr)
                local ybRepeat = CCRepeatForever:create(ybSeq)
                yellowBeamSp:runAction(ybRepeat)
                yellowBeamSp:setPosition(293.5, 146.5)
                airShipSp:addChild(yellowBeamSp, 5)
                
                local yellowLightSp = CCSprite:createWithSpriteFrameName("arpl_ship5_1_yellowLight.png")
                yellowLightSp:setOpacity(255 * 0.5)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                yellowLightSp:setBlendFunc(blendFunc)
                
                local ylFadeOut = CCFadeTo:create(1, 255)
                local ylFadeIn = CCFadeTo:create(1, 255 * 0.5)
                local ylArr = CCArray:create()
                ylArr:addObject(ylFadeOut)
                ylArr:addObject(ylFadeIn)
                local ylSeq = CCSequence:create(ylArr)
                local ylRepeat = CCRepeatForever:create(ylSeq)
                yellowLightSp:runAction(ylRepeat)
                yellowLightSp:setPosition(227.5, 182)
                airShipSp:addChild(yellowLightSp, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setScale(0.75)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(271.5, 199))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 1)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setScale(0.75)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr:addObject(frame)
                            end
                            local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                            tfAnim:setDelayPerUnit(0.03)
                            local animate = CCAnimate:create(tfAnim)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr:addObject(frame)
                    end
                    local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                    tfAnim:setDelayPerUnit(0.03)
                    local animate = CCAnimate:create(tfAnim)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(271.5, 199))
                airShipSp:addChild(shipTailFlameSp, 1)
                ----
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp2:setPosition(ccp(311, 182))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 1)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailSmokeSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.03)
                            local animate = CCAnimate:create(tfAnim2)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.03)
                    local animate = CCAnimate:create(tfAnim2)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                shipTailFlameSp2:setPosition(ccp(311, 182))
                airShipSp:addChild(shipTailFlameSp2, 1)
            elseif airShipId == 6 then
                
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp1:setScale(0.95)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(204, 97))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 5)
                
                local yellowSpikeSp = CCSprite:createWithSpriteFrameName("arpl_ship6_1_yellowSpike.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                yellowSpikeSp:setBlendFunc(blendFunc)
                
                local ysFadeOut = CCFadeTo:create(1, 255 * 0.2)
                local ysFadeIn = CCFadeTo:create(1, 255)
                local ysArr = CCArray:create()
                ysArr:addObject(ysFadeOut)
                ysArr:addObject(ysFadeIn)
                local ysSeq = CCSequence:create(ysArr)
                local ysRepeat = CCRepeatForever:create(ysSeq)
                yellowSpikeSp:runAction(ysRepeat)
                yellowSpikeSp:setPosition(59, 161.5)
                airShipSp:addChild(yellowSpikeSp, 5)
                
                local redLightSp = CCSprite:createWithSpriteFrameName("arpl_ship6_1_redLight1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                redLightSp:setBlendFunc(blendFunc)
                
                local rlFadeOut = CCFadeTo:create(0.125, 255 * 0.5)
                local rlFadeIn = CCFadeTo:create(0.125, 255)
                local rlFadeOut2 = CCFadeTo:create(0.125, 255 * 0.5)
                local rlFadeIn2 = CCFadeTo:create(0.125, 255)
                local rlFadeOut3 = CCFadeTo:create(0.75, 255 * 0.1)
                local rlFadeIn3 = CCFadeTo:create(0.75, 255)
                local rlArr = CCArray:create()
                rlArr:addObject(rlFadeOut)
                rlArr:addObject(rlFadeIn)
                rlArr:addObject(rlFadeOut2)
                rlArr:addObject(rlFadeIn2)
                rlArr:addObject(rlFadeOut3)
                rlArr:addObject(rlFadeIn3)
                local rlSeq = CCSequence:create(rlArr)
                local rlRepeat = CCRepeatForever:create(rlSeq)
                redLightSp:runAction(rlRepeat)
                redLightSp:setPosition(465, 428)
                airShipSp:addChild(redLightSp, 5)
                
                local redLightSp2 = CCSprite:createWithSpriteFrameName("arpl_ship6_1_redLight2.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                redLightSp2:setBlendFunc(blendFunc)
                
                local rlDet = CCDelayTime:create(1)
                local function detRun()
                    local rl2FadeOut = CCFadeTo:create(0.125, 255 * 0.5)
                    local rl2FadeIn = CCFadeTo:create(0.125, 255)
                    local rl2FadeOut2 = CCFadeTo:create(0.125, 255 * 0.5)
                    local rl2FadeIn2 = CCFadeTo:create(0.125, 255)
                    local rl2FadeOut3 = CCFadeTo:create(0.75, 255 * 0.1)
                    local rl2FadeIn3 = CCFadeTo:create(0.75, 255)
                    local rl2Arr = CCArray:create()
                    rl2Arr:addObject(rl2FadeOut)
                    rl2Arr:addObject(rl2FadeIn)
                    rl2Arr:addObject(rl2FadeOut2)
                    rl2Arr:addObject(rl2FadeIn2)
                    rl2Arr:addObject(rl2FadeOut3)
                    rl2Arr:addObject(rl2FadeIn3)
                    local rl2Seq = CCSequence:create(rl2Arr)
                    local rl2Repeat = CCRepeatForever:create(rl2Seq)
                    redLightSp2:runAction(rl2Repeat)
                end
                local rlCCFun = CCCallFunc:create(detRun)
                local rl22Arr = CCArray:create()
                rl22Arr:addObject(rlDet)
                rl22Arr:addObject(rlCCFun)
                local rl22Seq = CCSequence:create(rl22Arr)
                redLightSp2:runAction(rl22Seq)
                
                redLightSp2:setPosition(486.5, 445)
                airShipSp:addChild(redLightSp2, 5)
                
                local orgLightSp = CCSprite:createWithSpriteFrameName("arpl_ship6_1_orgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLightSp:setBlendFunc(blendFunc)
                
                local olFadeOut = CCFadeTo:create(1, 255 * 0.2)
                local olFadeIn = CCFadeTo:create(1, 255)
                local olArr = CCArray:create()
                olArr:addObject(olFadeOut)
                olArr:addObject(olFadeIn)
                local olSeq = CCSequence:create(olArr)
                local olRepeat = CCRepeatForever:create(olSeq)
                orgLightSp:runAction(olRepeat)
                orgLightSp:setPosition(211, 145)
                airShipSp:addChild(orgLightSp, 5)
                
                local orgBeamSp = CCSprite:createWithSpriteFrameName("arpl_ship6_1_orgBeam.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgBeamSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        orgBeamSp:setVisible(false)
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local blink = CCBlink:create(1, 3)
                        local function obSpShowHandl()
                            orgBeamSp:setVisible(true)
                            local obFadeOut = CCFadeTo:create(1, 255 * 0.5)
                            local obFadeIn = CCFadeTo:create(1, 255)
                            local obArr = CCArray:create()
                            obArr:addObject(obFadeOut)
                            obArr:addObject(obFadeIn)
                            local obSeq = CCSequence:create(obArr)
                            local obRepeat = CCRepeatForever:create(obSeq)
                            orgBeamSp:runAction(obRepeat)
                        end
                        local obSpCall = CCCallFunc:create(obSpShowHandl)
                        local obArr = CCArray:create()
                        obArr:addObject(det)
                        obArr:addObject(blink)
                        obArr:addObject(obSpCall)
                        local obSeq = CCSequence:create(obArr)
                        orgBeamSp:runAction(obSeq)
                    end
                else
                    local obFadeOut = CCFadeTo:create(1, 255 * 0.5)
                    local obFadeIn = CCFadeTo:create(1, 255)
                    local obArr = CCArray:create()
                    obArr:addObject(obFadeOut)
                    obArr:addObject(obFadeIn)
                    local obSeq = CCSequence:create(obArr)
                    local obRepeat = CCRepeatForever:create(obSeq)
                    orgBeamSp:runAction(obRepeat)
                end
                orgBeamSp:setPosition(271, 137)
                airShipSp:addChild(orgBeamSp, 5)
                --
                local orgBeamSp2 = CCSprite:createWithSpriteFrameName("arpl_ship6_1_orgBeam.png")
                orgBeamSp2:setRotation(18)
                orgBeamSp2:setFlipX(true)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgBeamSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        orgBeamSp2:setVisible(false)
                        local det2 = CCDelayTime:create(isUseInBattle.inT)
                        local blink2 = CCBlink:create(1, 3)
                        local function obSpShowHandl()
                            local ob2FadeOut = CCFadeTo:create(1, 255 * 0.5)
                            local ob2FadeIn = CCFadeTo:create(1, 255)
                            local ob2Arr = CCArray:create()
                            ob2Arr:addObject(ob2FadeOut)
                            ob2Arr:addObject(ob2FadeIn)
                            local ob2Seq = CCSequence:create(ob2Arr)
                            local ob2Repeat = CCRepeatForever:create(ob2Seq)
                            orgBeamSp2:runAction(ob2Repeat)
                        end
                        local obSpCall2 = CCCallFunc:create(obSpShowHandl)
                        local obArr2 = CCArray:create()
                        obArr2:addObject(det2)
                        obArr2:addObject(blink2)
                        obArr2:addObject(obSpCall2)
                        local obSeq2 = CCSequence:create(obArr2)
                        orgBeamSp2:runAction(obSeq2)
                    end
                else
                    local ob2FadeOut = CCFadeTo:create(1, 255 * 0.5)
                    local ob2FadeIn = CCFadeTo:create(1, 255)
                    local ob2Arr = CCArray:create()
                    ob2Arr:addObject(ob2FadeOut)
                    ob2Arr:addObject(ob2FadeIn)
                    local ob2Seq = CCSequence:create(ob2Arr)
                    local ob2Repeat = CCRepeatForever:create(ob2Seq)
                    orgBeamSp2:runAction(ob2Repeat)
                end
                
                orgBeamSp2:setPosition(195, 164.5)
                airShipSp:addChild(orgBeamSp2, 1)
                
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp2:setPosition(ccp(310, 194))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 1)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp2:setScale(0.9)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.03)
                            local animate = CCAnimate:create(tfAnim2)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.03)
                    local animate = CCAnimate:create(tfAnim2)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                shipTailFlameSp2:setPosition(ccp(310, 194))
                airShipSp:addChild(shipTailFlameSp2, 1)
            elseif airShipId == 7 then
                
                local spkesYellowSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_spikesYellowLight.png")
                spkesYellowSp:setOpacity(255 * 0.4)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                spkesYellowSp:setBlendFunc(blendFunc)
                
                local syFadeOut = CCFadeTo:create(1, 255)
                local syFadeIn = CCFadeTo:create(1, 255 * 0.4)
                local syArr = CCArray:create()
                syArr:addObject(syFadeOut)
                syArr:addObject(syFadeIn)
                local sySeq = CCSequence:create(syArr)
                local syRepeat = CCRepeatForever:create(sySeq)
                spkesYellowSp:runAction(syRepeat)
                spkesYellowSp:setPosition(173, 147.1)
                airShipSp:addChild(spkesYellowSp, 5)
                
                local spkesYellowSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_spikesYellowLight.png")
                spkesYellowSp2:setScale(0.95)
                spkesYellowSp2:setOpacity(255 * 0.4)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                spkesYellowSp2:setBlendFunc(blendFunc)
                
                local sy2FadeOut = CCFadeTo:create(1, 255)
                local sy2FadeIn = CCFadeTo:create(1, 255 * 0.4)
                local sy2Arr = CCArray:create()
                sy2Arr:addObject(sy2FadeOut)
                sy2Arr:addObject(sy2FadeIn)
                local sy2Seq = CCSequence:create(sy2Arr)
                local sy2Repeat = CCRepeatForever:create(sy2Seq)
                spkesYellowSp2:runAction(sy2Repeat)
                spkesYellowSp2:setPosition(29, 218.6)
                airShipSp:addChild(spkesYellowSp2, 5)
                
                local tailLightSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_tailLightyellow.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                tailLightSp:setBlendFunc(blendFunc)
                
                local tlFadeOut = CCFadeTo:create(1, 255 * 0.3)
                local tlFadeIn = CCFadeTo:create(1, 255)
                local tlArr = CCArray:create()
                tlArr:addObject(tlFadeOut)
                tlArr:addObject(tlFadeIn)
                local tlSeq = CCSequence:create(tlArr)
                local tlRepeat = CCRepeatForever:create(tlSeq)
                tailLightSp:runAction(tlRepeat)
                tailLightSp:setPosition(487.5, 416.5)
                airShipSp:addChild(tailLightSp, 5)
                --arpl_ship7_1_blueLight
                local blueLightSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_blueLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLightSp:setBlendFunc(blendFunc)
                
                local blFadeOut = CCFadeTo:create(1, 255 * 0.3)
                local blFadeIn = CCFadeTo:create(1, 255)
                local blArr = CCArray:create()
                blArr:addObject(blFadeOut)
                blArr:addObject(blFadeIn)
                local blSeq = CCSequence:create(blArr)
                local blRepeat = CCRepeatForever:create(blSeq)
                blueLightSp:runAction(blRepeat)
                blueLightSp:setPosition(326, 139)
                airShipSp:addChild(blueLightSp, 5)
                
                local smokeSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_smoke1.png")
                local skArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship7_1_smoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    skArr:addObject(frame)
                end
                local skAnim = CCAnimation:createWithSpriteFrames(skArr)
                skAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(skAnim)
                local repeatForever = CCRepeatForever:create(animate)
                smokeSp:setPosition(ccp(282, 440))
                smokeSp:runAction(repeatForever)
                airShipSp:addChild(smokeSp, 5)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        smokeSp:setOpacity(130)
                        
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local fadeIn = CCFadeTo:create(isUseInBattle.dlT1, 255)
                        local sArr = CCArray:create()
                        sArr:addObject(det)
                        sArr:addObject(fadeIn)
                        local sSeq = CCSequence:create(sArr)
                        smokeSp:runAction(sSeq)
                    end
                end
                
                local smokeSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_smoke1.png")
                smokeSp2:setScale(0.6)
                local skArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship7_1_smoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    skArr2:addObject(frame)
                end
                local skAnim2 = CCAnimation:createWithSpriteFrames(skArr2)
                skAnim2:setDelayPerUnit(0.03)
                local animate2 = CCAnimate:create(skAnim2)
                local repeatForever2 = CCRepeatForever:create(animate2)
                smokeSp2:setPosition(ccp(385, 410))
                smokeSp2:runAction(repeatForever2)
                airShipSp:addChild(smokeSp2, 5)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        smokeSp2:setOpacity(130)
                        
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local fadeIn = CCFadeTo:create(isUseInBattle.dlT1, 255)
                        local sArr = CCArray:create()
                        sArr:addObject(det)
                        sArr:addObject(fadeIn)
                        local sSeq = CCSequence:create(sArr)
                        smokeSp2:runAction(sSeq)
                    end
                end
                ---
                local bridgeOrgSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_bridgeOrgLight1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                bridgeOrgSp:setBlendFunc(blendFunc)
                
                local boFadeOut = CCFadeTo:create(1, 255 * 0.2)
                local boFadeIn = CCFadeTo:create(1, 255)
                local boArr = CCArray:create()
                boArr:addObject(boFadeOut)
                boArr:addObject(boFadeIn)
                local boSeq = CCSequence:create(boArr)
                local boRepeat = CCRepeatForever:create(boSeq)
                bridgeOrgSp:runAction(boRepeat)
                bridgeOrgSp:setPosition(214, 261)
                airShipSp:addChild(bridgeOrgSp, 5)
                
                local bridgeOrgSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_bridgeOrgLight2.png")
                bridgeOrgSp2:setOpacity(255 * 0.4)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                bridgeOrgSp2:setBlendFunc(blendFunc)
                
                local bo2FadeOut = CCFadeTo:create(1, 255)
                local bo2FadeIn = CCFadeTo:create(1, 255 * 0.4)
                local bo2Arr = CCArray:create()
                bo2Arr:addObject(bo2FadeOut)
                bo2Arr:addObject(bo2FadeIn)
                local bo2Seq = CCSequence:create(bo2Arr)
                local bo2Repeat = CCRepeatForever:create(bo2Seq)
                bridgeOrgSp2:runAction(bo2Repeat)
                bridgeOrgSp2:setPosition(220.5, 256)
                airShipSp:addChild(bridgeOrgSp2, 5)
                --------1111111111
                local topOrgLightSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_ConesTopOrgLight.png")
                topOrgLightSp:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                topOrgLightSp:setBlendFunc(blendFunc)
                
                local tolFadeOut = CCFadeTo:create(1, 255)
                local tolFadeIn = CCFadeTo:create(1, 0)
                local tolDet = CCDelayTime:create(0.4)
                local tolArr = CCArray:create()
                tolArr:addObject(tolFadeOut)
                tolArr:addObject(tolFadeIn)
                tolArr:addObject(tolDet)
                local tolSeq = CCSequence:create(tolArr)
                local tolRepeat = CCRepeatForever:create(tolSeq)
                topOrgLightSp:runAction(tolRepeat)
                topOrgLightSp:setPosition(295.2, 140)
                airShipSp:addChild(topOrgLightSp, 5)
                
                local orgLightSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_coonesOrgLight.png")
                orgLightSp2:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLightSp2:setBlendFunc(blendFunc)
                
                local function runFadeHandl()
                    local tol2FadeOut = CCFadeTo:create(1, 255)
                    local tol2FadeIn = CCFadeTo:create(1, 0)
                    local tolDet2 = CCDelayTime:create(0.4)
                    local tol2Arr = CCArray:create()
                    tol2Arr:addObject(tol2FadeOut)
                    tol2Arr:addObject(tol2FadeIn)
                    tol2Arr:addObject(tolDet2)
                    local tol2Seq = CCSequence:create(tol2Arr)
                    local tol2Repeat = CCRepeatForever:create(tol2Seq)
                    orgLightSp2:runAction(tol2Repeat)
                end
                local fadeCall = CCCallFunc:create(runFadeHandl)
                local tol2Det = CCDelayTime:create(0.67)
                local tol2beginArr = CCArray:create()
                tol2beginArr:addObject(tol2Det)
                tol2beginArr:addObject(fadeCall)
                local tol2beginSeq = CCSequence:create(tol2beginArr)
                orgLightSp2:runAction(tol2beginSeq)
                
                orgLightSp2:setPosition(293, 129)
                airShipSp:addChild(orgLightSp2, 5)
                
                local orgLightSp3 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_coonesOrgLight.png")
                orgLightSp3:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLightSp3:setBlendFunc(blendFunc)
                
                local function runFadeHandl3()
                    local tol3FadeOut = CCFadeTo:create(1, 255)
                    local tol3FadeIn = CCFadeTo:create(1, 0)
                    local tolDet3 = CCDelayTime:create(0.4)
                    local tol3Arr = CCArray:create()
                    tol3Arr:addObject(tol3FadeOut)
                    tol3Arr:addObject(tol3FadeIn)
                    tol3Arr:addObject(tolDet3)
                    local tol3Seq = CCSequence:create(tol3Arr)
                    local tol3Repeat = CCRepeatForever:create(tol3Seq)
                    orgLightSp3:runAction(tol3Repeat)
                end
                local fadeCall3 = CCCallFunc:create(runFadeHandl3)
                local tol3Det3 = CCDelayTime:create(1.34)
                local tol3beginArr3 = CCArray:create()
                tol3beginArr3:addObject(tol3Det3)
                tol3beginArr3:addObject(fadeCall3)
                local tol3beginSeq3 = CCSequence:create(tol3beginArr3)
                orgLightSp3:runAction(tol3beginSeq3)
                
                orgLightSp3:setPosition(295.2, 111)
                airShipSp:addChild(orgLightSp3, 5)
                --------222222222
                local topOrgLightSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_ConesTopOrgLight.png")
                topOrgLightSp2:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                topOrgLightSp2:setBlendFunc(blendFunc)
                
                local tol2FadeOut = CCFadeTo:create(1, 255)
                local tol2FadeIn = CCFadeTo:create(1, 0)
                local tol2Det = CCDelayTime:create(0.4)
                local tol2Arr = CCArray:create()
                tol2Arr:addObject(tol2FadeOut)
                tol2Arr:addObject(tol2FadeIn)
                tol2Arr:addObject(tol2Det)
                local tol2Seq = CCSequence:create(tol2Arr)
                local tol2Repeat = CCRepeatForever:create(tol2Seq)
                topOrgLightSp2:runAction(tol2Repeat)
                topOrgLightSp2:setPosition(150.2, 213)
                airShipSp:addChild(topOrgLightSp2, 5)
                
                local orgLightSp22 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_coonesOrgLight.png")
                orgLightSp22:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLightSp22:setBlendFunc(blendFunc)
                
                local function runFadeHandl2()
                    local tol22FadeOut = CCFadeTo:create(1, 255)
                    local tol22FadeIn = CCFadeTo:create(1, 0)
                    local tolDet22 = CCDelayTime:create(0.4)
                    local tol22Arr = CCArray:create()
                    tol22Arr:addObject(tol22FadeOut)
                    tol22Arr:addObject(tol22FadeIn)
                    tol22Arr:addObject(tolDet22)
                    local tol22Seq = CCSequence:create(tol22Arr)
                    local tol22Repeat = CCRepeatForever:create(tol22Seq)
                    orgLightSp22:runAction(tol22Repeat)
                end
                local fadeCall = CCCallFunc:create(runFadeHandl2)
                local tol22Det = CCDelayTime:create(0.67)
                local tol22beginArr = CCArray:create()
                tol22beginArr:addObject(tol22Det)
                tol22beginArr:addObject(fadeCall)
                local tol22beginSeq = CCSequence:create(tol22beginArr)
                orgLightSp22:runAction(tol22beginSeq)
                
                orgLightSp22:setPosition(148, 201.7)
                airShipSp:addChild(orgLightSp22, 5)
                
                local orgLightSp33 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_coonesOrgLight.png")
                orgLightSp33:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLightSp33:setBlendFunc(blendFunc)
                
                local function runFadeHandl3()
                    local tol33FadeOut = CCFadeTo:create(1, 255)
                    local tol33FadeIn = CCFadeTo:create(1, 0)
                    local tolDet33 = CCDelayTime:create(0.4)
                    local tol33Arr = CCArray:create()
                    tol33Arr:addObject(tol33FadeOut)
                    tol33Arr:addObject(tol33FadeIn)
                    tol33Arr:addObject(tolDet33)
                    local tol33Seq = CCSequence:create(tol33Arr)
                    local tol33Repeat = CCRepeatForever:create(tol33Seq)
                    orgLightSp33:runAction(tol33Repeat)
                end
                local fadeCall3 = CCCallFunc:create(runFadeHandl3)
                local tol33Det3 = CCDelayTime:create(1.34)
                local tol33beginArr3 = CCArray:create()
                tol33beginArr3:addObject(tol33Det3)
                tol33beginArr3:addObject(fadeCall3)
                local tol33beginSeq3 = CCSequence:create(tol33beginArr3)
                orgLightSp33:runAction(tol33beginSeq3)
                
                orgLightSp33:setPosition(150.2, 184)
                airShipSp:addChild(orgLightSp33, 5)
            elseif airShipId == 8 then
                -- 前面的光
                local lightHead = CCSprite:createWithSpriteFrameName("arpl_ship8_light3_1.png")
                local lightSpArr = CCArray:create()
                for kk = 1, 10 do
                    local nameStr = "arpl_ship8_light3_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    lightSpArr:addObject(frame)
                end
                local skAnim = CCAnimation:createWithSpriteFrames(lightSpArr)
                skAnim:setDelayPerUnit(0.1)
                local animate = CCAnimate:create(skAnim)

                local acArr=CCArray:create()
                local delayTime = CCDelayTime:create(1)
                acArr:addObject(animate)
                acArr:addObject(delayTime)
                local seq=CCSequence:create(acArr)

                local repeatForever = CCRepeatForever:create(seq)
                lightHead:setPosition(ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2))
                lightHead:runAction(repeatForever)
                airShipSp:addChild(lightHead, 5)

                G_setBlendFunc(lightHead, GL_SRC_ALPHA, GL_ONE)

                -- 中间的光
                local lightMid = G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship8_light1_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})

                -- 三个尾气
                local smokePos = {
                    ccp(535, G_getH(airShipSp)-88),
                    ccp(435, G_getH(airShipSp)-260),
                    ccp(450, G_getH(airShipSp)-268)
                }
                local smokeScale = {1, 0.4, 0.4}
                local effSpeed = 0.1
                for i = 1, 3, 1 do
                    local smokeSp = G_addOneEff(airShipSp,smokePos[i],10,"arpl_ship8_smoke_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false, childNum=6,anchorCcp=ccp(0.5,0.5),scale=smokeScale[i]})
                    G_setBlendFunc(smokeSp, GL_SRC_ALPHA, GL_ONE)
                    smokeSp:setRotation(180)

                end
            elseif airShipId == 9 then
                local shipH = G_getH(airShipSp)
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship9_1_fire",{delay=0.1,startIdx=1,isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(179, shipH-179),10,"arpl_ship9_1_yan",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                local playTb = {5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4}
                G_addOneEff(airShipSp,ccp(245, shipH-145),20,"arpl_ship9_1_yan",{playTb=playTb, delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                local playTb = {9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8}
                G_addOneEff(airShipSp,ccp(309, shipH-113),20,"arpl_ship9_1_yan",{playTb=playTb, delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})

            elseif airShipId == 10 then
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship10_1_fire",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship10_1_glow",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),20,"arpl_ship10_1_light",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
            elseif airShipId == 11 then
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship11_1_glow",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_1_a",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_1_b",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_1_c",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_1_flag",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
            elseif airShipId == 12 then
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship12_1_glow",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship12_1_firea",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship12_1_fireb",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship12_1_lxj",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
            end
        end
    else
        local propellerNum = airShipId == 7 and airShipId or 8
        
        local pzArr = CCArray:create()
        if airShipId == 6 or airShipId == 7 then
            for kk = 1, propellerNum do
                local nameStr = "arpl_ship"..airShipId.."_"..pIdx.."_propeller"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
        else
            for kk = 1, propellerNum do
                local nameStr = "arpl_shipUniversalRopeller"..pIdx.."_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
            end
        end
        

        if airShipId>=9 then
        else
            local animation = CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.08)
            local animate = CCAnimate:create(animation)
            local repeatAnimt = CCRepeatForever:create(animate)
            defutAddPic:runAction(repeatAnimt)
        end
        
        ----无运输艇动画，如果需要自行添加
        if airShipId < 5 then
            if airShipId == 2 then
                local blueLight1Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_bluelight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLight1Sp:setBlendFunc(blendFunc)
                
                local blFadeOut = CCFadeTo:create(1, 255 * 0.4)
                local blFadeIn = CCFadeTo:create(1, 255)
                local blArr = CCArray:create()
                blArr:addObject(blFadeOut)
                blArr:addObject(blFadeIn)
                local blSeq = CCSequence:create(blArr)
                local blRepeat = CCRepeatForever:create(blSeq)
                blueLight1Sp:runAction(blRepeat)
                blueLight1Sp:setPosition(460.5, 239)
                airShipSp:addChild(blueLight1Sp, 4)
                
                local blueLight2Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_bluelight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLight2Sp:setBlendFunc(blendFunc)
                
                local bl2FadeOut = CCFadeTo:create(1, 255 * 0.4)
                local bl2FadeIn = CCFadeTo:create(1, 255)
                local bl2Arr = CCArray:create()
                bl2Arr:addObject(bl2FadeOut)
                bl2Arr:addObject(bl2FadeIn)
                local bl2Seq = CCSequence:create(bl2Arr)
                local bl2Repeat = CCRepeatForever:create(bl2Seq)
                blueLight2Sp:runAction(bl2Repeat)
                blueLight2Sp:setPosition(423, 221)
                airShipSp:addChild(blueLight2Sp, 4)
                
                ---
                local org1Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_2_org1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                org1Sp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        org1Sp:setVisible(false)
                        local bDet1 = CCDelayTime:create(isUseInBattle.inT)
                        local function org1VisibleTrueCall()
                            org1Sp:setVisible(true)
                            
                            local org1FadeOut = CCFadeTo:create(1, 255 * 0.2)
                            local org1FadeIn = CCFadeTo:create(1, 255)
                            local org1Det = CCDelayTime:create(1.32 * G_battleSpeed)
                            local org1Arr = CCArray:create()
                            org1Arr:addObject(org1FadeOut)
                            org1Arr:addObject(org1FadeIn)
                            org1Arr:addObject(org1Det)
                            local org1Seq = CCSequence:create(org1Arr)
                            local org1Repeat = CCRepeatForever:create(org1Seq)
                            org1Sp:runAction(org1Repeat)
                        end
                        local org1VisCall = CCCallFunc:create(org1VisibleTrueCall)
                        local bArr = CCArray:create()
                        bArr:addObject(bDet1)
                        bArr:addObject(org1VisCall)
                        -- bArr:addObject(org1Repeat)
                        local bSeq = CCSequence:create(bArr)
                        org1Sp:runAction(bSeq)
                    end
                else
                    local org1FadeOut = CCFadeTo:create(1, 255 * 0.2)
                    local org1FadeIn = CCFadeTo:create(1, 255)
                    local org1Det = CCDelayTime:create(1.32)
                    local org1Arr = CCArray:create()
                    org1Arr:addObject(org1FadeOut)
                    org1Arr:addObject(org1FadeIn)
                    org1Arr:addObject(org1Det)
                    local org1Seq = CCSequence:create(org1Arr)
                    local org1Repeat = CCRepeatForever:create(org1Seq)
                    
                    org1Sp:runAction(org1Repeat)
                end
                org1Sp:setPosition(366, 187)
                airShipSp:addChild(org1Sp, 5)
                
                local org2Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_2_org2.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                org2Sp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        org2Sp:setVisible(false)
                        local bDet1 = CCDelayTime:create(isUseInBattle.inT)
                        local function org2VisibleTrueCall()
                            org2Sp:setVisible(true)
                            
                            local org2Det1 = CCDelayTime:create(0.66 * G_battleSpeed)
                            local org2FadeOut = CCFadeTo:create(1, 255 * 0.2)
                            local org2FadeIn = CCFadeTo:create(1, 255)
                            local org2Det2 = CCDelayTime:create(0.66 * G_battleSpeed)
                            local org2Arr = CCArray:create()
                            org2Arr:addObject(org2Det1)
                            org2Arr:addObject(org2FadeOut)
                            org2Arr:addObject(org2FadeIn)
                            org2Arr:addObject(org2Det2)
                            local org2Seq = CCSequence:create(org2Arr)
                            local org2Repeat = CCRepeatForever:create(org2Seq)
                            org2Sp:runAction(org2Repeat)
                        end
                        local org2VisCall = CCCallFunc:create(org2VisibleTrueCall)
                        local bArr = CCArray:create()
                        bArr:addObject(bDet1)
                        bArr:addObject(org2VisCall)
                        local bSeq = CCSequence:create(bArr)
                        org2Sp:runAction(bSeq)
                    end
                else
                    local org2Det1 = CCDelayTime:create(0.66)
                    local org2FadeOut = CCFadeTo:create(1, 255 * 0.2)
                    local org2FadeIn = CCFadeTo:create(1, 255)
                    local org2Det2 = CCDelayTime:create(0.66)
                    local org2Arr = CCArray:create()
                    org2Arr:addObject(org2Det1)
                    org2Arr:addObject(org2FadeOut)
                    org2Arr:addObject(org2FadeIn)
                    org2Arr:addObject(org2Det2)
                    local org2Seq = CCSequence:create(org2Arr)
                    local org2Repeat = CCRepeatForever:create(org2Seq)
                    
                    org2Sp:runAction(org2Repeat)
                end
                org2Sp:setPosition(387, 195)
                airShipSp:addChild(org2Sp, 5)
                
                local org3Sp = CCSprite:createWithSpriteFrameName("arpl_ship2_2_org3.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                org3Sp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        org3Sp:setVisible(false)
                        local bDet1 = CCDelayTime:create(isUseInBattle.inT)
                        local function org3VisibleTrueCall()
                            org3Sp:setVisible(true)
                            
                            local org3Det = CCDelayTime:create(1.32)
                            local org3FadeOut = CCFadeTo:create(1, 255 * 0.2)
                            local org3FadeIn = CCFadeTo:create(1, 255)
                            local org3Arr = CCArray:create()
                            org3Arr:addObject(org3Det)
                            org3Arr:addObject(org3FadeOut)
                            org3Arr:addObject(org3FadeIn)
                            
                            local org3Seq = CCSequence:create(org3Arr)
                            local org3Repeat = CCRepeatForever:create(org3Seq)
                            org3Sp:runAction(org3Repeat)
                        end
                        local org3VisCall = CCCallFunc:create(org3VisibleTrueCall)
                        local bArr = CCArray:create()
                        bArr:addObject(bDet1)
                        bArr:addObject(org3VisCall)
                        local bSeq = CCSequence:create(bArr)
                        org3Sp:runAction(bSeq)
                    end
                else
                    local org3Det = CCDelayTime:create(1.32)
                    local org3FadeOut = CCFadeTo:create(1, 255 * 0.2)
                    local org3FadeIn = CCFadeTo:create(1, 255)
                    local org3Arr = CCArray:create()
                    org3Arr:addObject(org3Det)
                    org3Arr:addObject(org3FadeOut)
                    org3Arr:addObject(org3FadeIn)
                    
                    local org3Seq = CCSequence:create(org3Arr)
                    local org3Repeat = CCRepeatForever:create(org3Seq)
                    
                    org3Sp:runAction(org3Repeat)
                end
                org3Sp:setPosition(406, 205)
                airShipSp:addChild(org3Sp, 5)
                
                local tailOrgSp = CCSprite:createWithSpriteFrameName("arpl_shipTailOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                tailOrgSp:setBlendFunc(blendFunc)
                
                local tailOrgFadeOut = CCFadeTo:create(0.5, 255 * 0.5)
                local tailOrgFadeIn = CCFadeTo:create(1.5, 255)
                local tailOrgArr = CCArray:create()
                tailOrgArr:addObject(tailOrgFadeOut)
                tailOrgArr:addObject(tailOrgFadeIn)
                
                local tailOrgSeq = CCSequence:create(tailOrgArr)
                local tailOrgRepeat = CCRepeatForever:create(tailOrgSeq)
                tailOrgSp:runAction(tailOrgRepeat)
                tailOrgSp:setPosition(109, 192)
                airShipSp:addChild(tailOrgSp, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setFlipX(true)
                shipTailSmokeSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(299, 181))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 5)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setFlipX(true)
                shipTailFlameSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                local tfArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipFire"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tfArr:addObject(frame)
                end
                local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                tfAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tfAnim)
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl() shipTailFlameSp:setVisible(true) end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local repeatForever = CCRepeatForever:create(animate)
                        battleArr:addObject(repeatForever)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(299, 181))
                airShipSp:addChild(shipTailFlameSp, 5)
                
                local flickerSp = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp:setFlipX(true)
                flickerSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp:setPosition(ccp(462, 243))
                flickerSp:runAction(repeatForever)
                airShipSp:addChild(flickerSp, 2)
                
                local lightOrgSp = CCSprite:createWithSpriteFrameName("arpl_ship2_1_lightOrg.png")
                lightOrgSp:setFlipX(true)
                lightOrgSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                lightOrgSp:setBlendFunc(blendFunc)
                
                lightOrgSp:setPosition(470, 263)
                airShipSp:addChild(lightOrgSp, 2)
            elseif airShipId == 3 then
                
                local tailOrgSp = CCSprite:createWithSpriteFrameName("arpl_shipTailOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                tailOrgSp:setBlendFunc(blendFunc)
                
                local tailOrgFadeOut = CCFadeTo:create(0.5, 255 * 0.5)
                local tailOrgFadeIn = CCFadeTo:create(1.5, 255)
                local tailOrgArr = CCArray:create()
                tailOrgArr:addObject(tailOrgFadeOut)
                tailOrgArr:addObject(tailOrgFadeIn)
                
                local tailOrgSeq = CCSequence:create(tailOrgArr)
                local tailOrgRepeat = CCRepeatForever:create(tailOrgSeq)
                tailOrgSp:runAction(tailOrgRepeat)
                tailOrgSp:setPosition(109, 192)
                airShipSp:addChild(tailOrgSp, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setFlipX(true)
                shipTailSmokeSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(259, 175))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 5)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setFlipX(true)
                shipTailFlameSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr:addObject(frame)
                            end
                            local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                            tfAnim:setDelayPerUnit(0.05)
                            local animate = CCAnimate:create(tfAnim)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr:addObject(frame)
                    end
                    local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                    tfAnim:setDelayPerUnit(0.05)
                    local animate = CCAnimate:create(tfAnim)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                
                shipTailFlameSp:setPosition(ccp(259, 175))
                airShipSp:addChild(shipTailFlameSp, 5)
                
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setFlipX(true)
                shipTailSmokeSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.05)
                local animate2 = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate2)
                shipTailSmokeSp2:setPosition(ccp(295, 156))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 5)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp2:setFlipX(true)
                shipTailFlameSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.05)
                            local animate2 = CCAnimate:create(tfAnim2)
                            local repeatForever = CCRepeatForever:create(animate2)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.05)
                    local animate2 = CCAnimate:create(tfAnim2)
                    local repeatForever = CCRepeatForever:create(animate2)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                
                shipTailFlameSp2:setPosition(ccp(295, 156))
                airShipSp:addChild(shipTailFlameSp2, 5)
                
                local orgLight1 = CCSprite:createWithSpriteFrameName("arpl_ship3_2_orgLight1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLight1:setBlendFunc(blendFunc)
                
                local olFadeOut = CCFadeTo:create(0.5, 255 * 0.5)
                local olFadeIn = CCFadeTo:create(0.5, 255)
                local olArr = CCArray:create()
                olArr:addObject(olFadeOut)
                olArr:addObject(olFadeIn)
                local olSeq = CCSequence:create(olArr)
                local olRepeat = CCRepeatForever:create(olSeq)
                orgLight1:runAction(olRepeat)
                orgLight1:setPosition(432, 280)
                airShipSp:addChild(orgLight1, 4)
                
                local orgLight2 = CCSprite:createWithSpriteFrameName("arpl_ship3_2_orgLight2.png")
                orgLight2:setOpacity(255 * 0.5)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgLight2:setBlendFunc(blendFunc)
                
                local ol2FadeOut = CCFadeTo:create(0.5, 255)
                local ol2FadeIn = CCFadeTo:create(0.5, 255 * 0.5)
                local ol2Arr = CCArray:create()
                ol2Arr:addObject(ol2FadeOut)
                ol2Arr:addObject(ol2FadeIn)
                local ol2Seq = CCSequence:create(ol2Arr)
                local ol2Repeat = CCRepeatForever:create(ol2Seq)
                orgLight2:runAction(ol2Repeat)
                orgLight2:setPosition(429, 204)
                airShipSp:addChild(orgLight2, 4)
                
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp1:setScale(0.9)
                flickerSp1:setFlipX(true)
                flickerSp1:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(441, 187))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 1)
            elseif airShipId == 4 then
                
                local tailOrgSp = CCSprite:createWithSpriteFrameName("arpl_shipTailOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                tailOrgSp:setBlendFunc(blendFunc)
                
                local tailOrgFadeOut = CCFadeTo:create(0.5, 255 * 0.5)
                local tailOrgFadeIn = CCFadeTo:create(1.5, 255)
                local tailOrgArr = CCArray:create()
                tailOrgArr:addObject(tailOrgFadeOut)
                tailOrgArr:addObject(tailOrgFadeIn)
                
                local tailOrgSeq = CCSequence:create(tailOrgArr)
                local tailOrgRepeat = CCRepeatForever:create(tailOrgSeq)
                tailOrgSp:runAction(tailOrgRepeat)
                tailOrgSp:setPosition(109.5, 191.5)
                airShipSp:addChild(tailOrgSp, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setFlipX(true)
                shipTailSmokeSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(258, 140))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 5)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setFlipX(true)
                shipTailFlameSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr:addObject(frame)
                            end
                            local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                            tfAnim:setDelayPerUnit(0.05)
                            local animate = CCAnimate:create(tfAnim)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr:addObject(frame)
                    end
                    local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                    tfAnim:setDelayPerUnit(0.05)
                    local animate = CCAnimate:create(tfAnim)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                
                shipTailFlameSp:setPosition(ccp(258, 140))
                airShipSp:addChild(shipTailFlameSp, 5)
                
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setFlipX(true)
                shipTailSmokeSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.05)
                local animate2 = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate2)
                shipTailSmokeSp2:setPosition(ccp(265, 172))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 5)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp2:setFlipX(true)
                shipTailFlameSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.05)
                            local animate = CCAnimate:create(tfAnim2)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.05)
                    local animate = CCAnimate:create(tfAnim2)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                
                shipTailFlameSp2:setPosition(ccp(265, 172))
                airShipSp:addChild(shipTailFlameSp2, 5)
                
                ----
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp1:setScale(0.9)
                flickerSp1:setFlipX(true)
                flickerSp1:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(475, 253))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 1)
                
                local flickerSp2 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp2:setScale(0.75)
                flickerSp2:setFlipX(true)
                flickerSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp2:setBlendFunc(blendFunc)
                
                local filickerArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr2:addObject(frame)
                end
                local flickerAnim2 = CCAnimation:createWithSpriteFrames(filickerArr2)
                flickerAnim2:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim2)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp2:setPosition(ccp(475, 239))
                flickerSp2:runAction(repeatForever)
                airShipSp:addChild(flickerSp2, 1)
                
                local circleSp = CCSprite:createWithSpriteFrameName("arpl_ship4_2_circleOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                circleSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        circleSp:setVisible(false)
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local blink = CCBlink:create(1, 3)
                        local function cSpShowHandl() circleSp:setVisible(true) end
                        local cSpCall = CCCallFunc:create(cSpShowHandl)
                        local cArr = CCArray:create()
                        cArr:addObject(det)
                        cArr:addObject(blink)
                        cArr:addObject(cSpCall)
                        local cSeq = CCSequence:create(cArr)
                        circleSp:runAction(cSeq)
                    end
                end
                
                circleSp:setPosition(309, 136.5)
                airShipSp:addChild(circleSp, 5)
                
                local verticalBar = CCSprite:createWithSpriteFrameName("arpl_ship4_2_verticalBarOrgLight.png")
                verticalBar:setOpacity(255 * 0.25)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                verticalBar:setBlendFunc(blendFunc)
                
                local vbFadeOut = CCFadeTo:create(1, 255 * 0.5)
                local vbFadeIn = CCFadeTo:create(1, 255)
                local vbArr = CCArray:create()
                vbArr:addObject(vbFadeOut)
                vbArr:addObject(vbFadeIn)
                local vbSeq = CCSequence:create(vbArr)
                local vbRepeat = CCRepeatForever:create(vbSeq)
                verticalBar:runAction(vbRepeat)
                verticalBar:setPosition(428.5, 274.5)
                airShipSp:addChild(verticalBar, 4)
                
                local triangleSp = CCSprite:createWithSpriteFrameName("arpl_ship4_2_irregularOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                triangleSp:setBlendFunc(blendFunc)
                
                triangleSp:setPosition(436, 217)
                airShipSp:addChild(triangleSp, 5)
                
                ---------
                local squareOrgLightSp = CCSprite:createWithSpriteFrameName("arpl_ship4_1_squareOrgLight.png")
                squareOrgLightSp:setScaleY(0.2)
                squareOrgLightSp:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                squareOrgLightSp:setBlendFunc(blendFunc)
                
                local solFadeOut = CCFadeTo:create(0.75, 255)
                local solFadeIn = CCFadeTo:create(0.75, 0)
                local solArr = CCArray:create()
                solArr:addObject(solFadeOut)
                solArr:addObject(solFadeIn)
                local solSeq = CCSequence:create(solArr)
                local solRepeat = CCRepeatForever:create(solSeq)
                squareOrgLightSp:runAction(solRepeat)
                squareOrgLightSp:setPosition(339, 194)
                airShipSp:addChild(squareOrgLightSp, 5)
                
                local squareOrgLightSp2 = CCSprite:createWithSpriteFrameName("arpl_ship4_1_squareOrgLight.png")
                squareOrgLightSp2:setScaleY(0.6)
                squareOrgLightSp2:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                squareOrgLightSp2:setBlendFunc(blendFunc)
                
                local function runFadeHandl()
                    local sol2FadeOut = CCFadeTo:create(0.75, 255)
                    local sol2FadeIn = CCFadeTo:create(0.75, 0)
                    local sol2Arr = CCArray:create()
                    sol2Arr:addObject(sol2FadeOut)
                    sol2Arr:addObject(sol2FadeIn)
                    local sol2Seq = CCSequence:create(sol2Arr)
                    local sol2Repeat = CCRepeatForever:create(sol2Seq)
                    squareOrgLightSp2:runAction(sol2Repeat)
                end
                local fadeCall = CCCallFunc:create(runFadeHandl)
                local solDet = CCDelayTime:create(0.45)
                local solbeginArr = CCArray:create()
                solbeginArr:addObject(solDet)
                solbeginArr:addObject(fadeCall)
                local solbeginSeq = CCSequence:create(solbeginArr)
                squareOrgLightSp2:runAction(solbeginSeq)
                
                squareOrgLightSp2:setPosition(347, 192)
                airShipSp:addChild(squareOrgLightSp2, 5)
                
                local squareOrgLightSp3 = CCSprite:createWithSpriteFrameName("arpl_ship4_1_squareOrgLight.png")
                squareOrgLightSp3:setOpacity(0)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                squareOrgLightSp3:setBlendFunc(blendFunc)
                
                local function runFadeHandl3()
                    local sol3FadeOut = CCFadeTo:create(0.75, 255)
                    local sol3FadeIn = CCFadeTo:create(0.75, 0)
                    local sol3Arr = CCArray:create()
                    sol3Arr:addObject(sol3FadeOut)
                    sol3Arr:addObject(sol3FadeIn)
                    local sol3Seq = CCSequence:create(sol3Arr)
                    local sol3Repeat = CCRepeatForever:create(sol3Seq)
                    squareOrgLightSp3:runAction(sol3Repeat)
                end
                local fadeCall3 = CCCallFunc:create(runFadeHandl3)
                local solDet3 = CCDelayTime:create(0.9)
                local solbeginArr3 = CCArray:create()
                solbeginArr3:addObject(solDet3)
                solbeginArr3:addObject(fadeCall3)
                local solbeginSeq3 = CCSequence:create(solbeginArr3)
                squareOrgLightSp3:runAction(solbeginSeq3)
                
                squareOrgLightSp3:setPosition(355, 191)
                airShipSp:addChild(squareOrgLightSp3, 5)
            end
        else
            if airShipId == 5 then
                
                local tailOrgSp = CCSprite:createWithSpriteFrameName("arpl_shipTailOrgLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                tailOrgSp:setBlendFunc(blendFunc)
                
                local tailOrgFadeOut = CCFadeTo:create(0.5, 255 * 0.5)
                local tailOrgFadeIn = CCFadeTo:create(1.5, 255)
                local tailOrgArr = CCArray:create()
                tailOrgArr:addObject(tailOrgFadeOut)
                tailOrgArr:addObject(tailOrgFadeIn)
                
                local tailOrgSeq = CCSequence:create(tailOrgArr)
                local tailOrgRepeat = CCRepeatForever:create(tailOrgSeq)
                tailOrgSp:runAction(tailOrgRepeat)
                tailOrgSp:setPosition(109, 192)
                airShipSp:addChild(tailOrgSp, 5)
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setFlipX(true)
                shipTailSmokeSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(330, 185.5))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 5)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setFlipX(true)
                shipTailFlameSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr:addObject(frame)
                            end
                            local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                            tfAnim:setDelayPerUnit(0.03)
                            local animate = CCAnimate:create(tfAnim)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr:addObject(frame)
                    end
                    local tfAnim = CCAnimation:createWithSpriteFrames(tfArr)
                    tfAnim:setDelayPerUnit(0.03)
                    local animate = CCAnimate:create(tfAnim)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(330, 185.5))
                airShipSp:addChild(shipTailFlameSp, 5)
                
                local shipTailSmokeSp2 = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp2:setFlipX(true)
                shipTailSmokeSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp2:setBlendFunc(blendFunc)
                
                local tmArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr2:addObject(frame)
                end
                local tmAnim2 = CCAnimation:createWithSpriteFrames(tmArr2)
                tmAnim2:setDelayPerUnit(0.03)
                local animate2 = CCAnimate:create(tmAnim2)
                local repeatForever = CCRepeatForever:create(animate2)
                shipTailSmokeSp2:setPosition(ccp(281.5, 210.5))
                shipTailSmokeSp2:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp2, 1)
                
                local shipTailFlameSp2 = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp2:setFlipX(true)
                shipTailFlameSp2:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp2:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp2:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp2:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.03)
                            local animate = CCAnimate:create(tfAnim2)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp2:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp2:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.03)
                    local animate = CCAnimate:create(tfAnim2)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp2:runAction(repeatForever)
                end
                shipTailFlameSp2:setPosition(ccp(281.5, 210.5))
                airShipSp:addChild(shipTailFlameSp2, 1)
                
                local yellowBeamSp = CCSprite:createWithSpriteFrameName("arpl_ship5_2_yellowBeam.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                yellowBeamSp:setBlendFunc(blendFunc)
                
                local ybFadeOut = CCFadeTo:create(1, 255 * 0.5)
                local ybFadeIn = CCFadeTo:create(1, 255)
                local ybArr = CCArray:create()
                ybArr:addObject(ybFadeOut)
                ybArr:addObject(ybFadeIn)
                local ybSeq = CCSequence:create(ybArr)
                local ybRepeat = CCRepeatForever:create(ybSeq)
                yellowBeamSp:runAction(ybRepeat)
                yellowBeamSp:setPosition(426, 216)
                airShipSp:addChild(yellowBeamSp, 5)
                
                local yellowLightSp = CCSprite:createWithSpriteFrameName("arpl_ship5_2_yellowLight.png")
                yellowLightSp:setOpacity(255 * 0.5)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                yellowLightSp:setBlendFunc(blendFunc)
                
                local ylFadeOut = CCFadeTo:create(1, 255)
                local ylFadeIn = CCFadeTo:create(1, 255 * 0.5)
                local ylArr = CCArray:create()
                ylArr:addObject(ylFadeOut)
                ylArr:addObject(ylFadeIn)
                local ylSeq = CCSequence:create(ylArr)
                local ylRepeat = CCRepeatForever:create(ylSeq)
                yellowLightSp:runAction(ylRepeat)
                yellowLightSp:setPosition(433, 303.5)
                airShipSp:addChild(yellowLightSp, 5)
            elseif airShipId == 6 then
                
                local shipTailSmokeSp = CCSprite:createWithSpriteFrameName("arpl_shipSmoke1.png")
                shipTailSmokeSp:setFlipX(true)
                shipTailSmokeSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailSmokeSp:setBlendFunc(blendFunc)
                
                local tmArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipSmoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    tmArr:addObject(frame)
                end
                local tmAnim = CCAnimation:createWithSpriteFrames(tmArr)
                tmAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(tmAnim)
                local repeatForever = CCRepeatForever:create(animate)
                shipTailSmokeSp:setPosition(ccp(305, 191))
                shipTailSmokeSp:runAction(repeatForever)
                airShipSp:addChild(shipTailSmokeSp, 5)
                
                local shipTailFlameSp = CCSprite:createWithSpriteFrameName("arpl_shipFire1.png")
                shipTailFlameSp:setFlipX(true)
                shipTailFlameSp:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                shipTailFlameSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        local function fireVisibleFalseHandl() shipTailFlameSp:setVisible(false) end
                        local flameVisCall = CCCallFunc:create(fireVisibleFalseHandl)
                        local function fireVisibleTrueHandl()
                            shipTailFlameSp:setVisible(true)
                            
                            local tfArr2 = CCArray:create()
                            for kk = 1, 15 do
                                local nameStr = "arpl_shipFire"..kk..".png"
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                                tfArr2:addObject(frame)
                            end
                            local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                            tfAnim2:setDelayPerUnit(0.03)
                            local animate = CCAnimate:create(tfAnim2)
                            
                            local repeatForever = CCRepeatForever:create(animate)
                            shipTailFlameSp:runAction(repeatForever)
                        end
                        local flameVisCall2 = CCCallFunc:create(fireVisibleTrueHandl)
                        local det1 = CCDelayTime:create(isUseInBattle.inT + isUseInBattle.dlT1 + isUseInBattle.dlT2)
                        local battleArr = CCArray:create()
                        battleArr:addObject(flameVisCall)
                        battleArr:addObject(det1)
                        battleArr:addObject(flameVisCall2)
                        local battleSeq = CCSequence:create(battleArr)
                        shipTailFlameSp:runAction(battleSeq)
                    end
                else
                    local tfArr2 = CCArray:create()
                    for kk = 1, 15 do
                        local nameStr = "arpl_shipFire"..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        tfArr2:addObject(frame)
                    end
                    local tfAnim2 = CCAnimation:createWithSpriteFrames(tfArr2)
                    tfAnim2:setDelayPerUnit(0.03)
                    local animate = CCAnimate:create(tfAnim2)
                    
                    local repeatForever = CCRepeatForever:create(animate)
                    shipTailFlameSp:runAction(repeatForever)
                end
                shipTailFlameSp:setPosition(ccp(305, 191))
                airShipSp:addChild(shipTailFlameSp, 5)
                
                local flickerSp1 = CCSprite:createWithSpriteFrameName("arpl_shipLightFlicker1.png")
                flickerSp1:setScale(0.9)
                flickerSp1:setFlipX(true)
                flickerSp1:setRotation(-50)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                flickerSp1:setBlendFunc(blendFunc)
                
                local filickerArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_shipLightFlicker"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    filickerArr:addObject(frame)
                end
                local flickerAnim = CCAnimation:createWithSpriteFrames(filickerArr)
                flickerAnim:setDelayPerUnit(0.05)
                local animate = CCAnimate:create(flickerAnim)
                local repeatForever = CCRepeatForever:create(animate)
                flickerSp1:setPosition(ccp(404.5, 197.5))
                flickerSp1:runAction(repeatForever)
                airShipSp:addChild(flickerSp1, 1)
                
                local orgBeamSp = CCSprite:createWithSpriteFrameName("arpl_ship6_2_orgBeam.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                orgBeamSp:setBlendFunc(blendFunc)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        orgBeamSp:setVisible(false)
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local blink = CCBlink:create(1, 3)
                        local function obSpShowHandl()
                            orgBeamSp:setVisible(true)
                            local obFadeOut = CCFadeTo:create(1, 255 * 0.5)
                            local obFadeIn = CCFadeTo:create(1, 255)
                            local obArr = CCArray:create()
                            obArr:addObject(obFadeOut)
                            obArr:addObject(obFadeIn)
                            local obSeq = CCSequence:create(obArr)
                            local obRepeat = CCRepeatForever:create(obSeq)
                            orgBeamSp:runAction(obRepeat)
                        end
                        local obSpCall = CCCallFunc:create(obSpShowHandl)
                        local obArr = CCArray:create()
                        obArr:addObject(det)
                        obArr:addObject(blink)
                        obArr:addObject(obSpCall)
                        local cSeq = CCSequence:create(obArr)
                        orgBeamSp:runAction(cSeq)
                    end
                else
                    local obFadeOut = CCFadeTo:create(1, 255 * 0.5)
                    local obFadeIn = CCFadeTo:create(1, 255)
                    local obArr = CCArray:create()
                    obArr:addObject(obFadeOut)
                    obArr:addObject(obFadeIn)
                    local obSeq = CCSequence:create(obArr)
                    local obRepeat = CCRepeatForever:create(obSeq)
                    orgBeamSp:runAction(obRepeat)
                end
                orgBeamSp:setPosition(400, 202.5)
                airShipSp:addChild(orgBeamSp, 5)
                
                local yellowSpikeSp = CCSprite:createWithSpriteFrameName("arpl_ship6_2_yellowSpike.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                yellowSpikeSp:setBlendFunc(blendFunc)
                
                local ysFadeOut = CCFadeTo:create(1, 255 * 0.2)
                local ysFadeIn = CCFadeTo:create(1, 255)
                local ysArr = CCArray:create()
                ysArr:addObject(ysFadeOut)
                ysArr:addObject(ysFadeIn)
                local ysSeq = CCSequence:create(ysArr)
                local ysRepeat = CCRepeatForever:create(ysSeq)
                yellowSpikeSp:runAction(ysRepeat)
                yellowSpikeSp:setPosition(561, 412)
                airShipSp:addChild(yellowSpikeSp, 5)
                
                local redLightSp = CCSprite:createWithSpriteFrameName("arpl_ship6_2_redLight1.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                redLightSp:setBlendFunc(blendFunc)
                
                local rlFadeOut = CCFadeTo:create(0.125, 255 * 0.5)
                local rlFadeIn = CCFadeTo:create(0.125, 255)
                local rlFadeOut2 = CCFadeTo:create(0.125, 255 * 0.5)
                local rlFadeIn2 = CCFadeTo:create(0.125, 255)
                local rlFadeOut3 = CCFadeTo:create(0.75, 255 * 0.1)
                local rlFadeIn3 = CCFadeTo:create(0.75, 255)
                local rlArr = CCArray:create()
                rlArr:addObject(rlFadeOut)
                rlArr:addObject(rlFadeIn)
                rlArr:addObject(rlFadeOut2)
                rlArr:addObject(rlFadeIn2)
                rlArr:addObject(rlFadeOut3)
                rlArr:addObject(rlFadeIn3)
                local rlSeq = CCSequence:create(rlArr)
                local rlRepeat = CCRepeatForever:create(rlSeq)
                redLightSp:runAction(rlRepeat)
                redLightSp:setPosition(126, 266)
                airShipSp:addChild(redLightSp, 5)
                
                local redLightSp2 = CCSprite:createWithSpriteFrameName("arpl_ship6_2_redLight2.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                redLightSp2:setBlendFunc(blendFunc)
                
                local rlDet = CCDelayTime:create(1)
                local function detRun()
                    local rl2FadeOut = CCFadeTo:create(0.125, 255 * 0.5)
                    local rl2FadeIn = CCFadeTo:create(0.125, 255)
                    local rl2FadeOut2 = CCFadeTo:create(0.125, 255 * 0.5)
                    local rl2FadeIn2 = CCFadeTo:create(0.125, 255)
                    local rl2FadeOut3 = CCFadeTo:create(0.75, 255 * 0.1)
                    local rl2FadeIn3 = CCFadeTo:create(0.75, 255)
                    local rl2Arr = CCArray:create()
                    rl2Arr:addObject(rl2FadeOut)
                    rl2Arr:addObject(rl2FadeIn)
                    rl2Arr:addObject(rl2FadeOut2)
                    rl2Arr:addObject(rl2FadeIn2)
                    rl2Arr:addObject(rl2FadeOut3)
                    rl2Arr:addObject(rl2FadeIn3)
                    local rl2Seq = CCSequence:create(rl2Arr)
                    local rl2Repeat = CCRepeatForever:create(rl2Seq)
                    redLightSp2:runAction(rl2Repeat)
                end
                local rlCCFun = CCCallFunc:create(detRun)
                local rl22Arr = CCArray:create()
                rl22Arr:addObject(rlDet)
                rl22Arr:addObject(rlCCFun)
                local rl22Seq = CCSequence:create(rl22Arr)
                redLightSp2:runAction(rl22Seq)
                
                redLightSp2:setPosition(148, 269)
                airShipSp:addChild(redLightSp2, 5)
            elseif airShipId == 7 then
                
                local tailLightSp = CCSprite:createWithSpriteFrameName("arpl_ship7_2_tailLightYellow.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                tailLightSp:setBlendFunc(blendFunc)
                
                local tlFadeOut = CCFadeTo:create(1, 255 * 0.3)
                local tlFadeIn = CCFadeTo:create(1, 255)
                local tlArr = CCArray:create()
                tlArr:addObject(tlFadeOut)
                tlArr:addObject(tlFadeIn)
                local tlSeq = CCSequence:create(tlArr)
                local tlRepeat = CCRepeatForever:create(tlSeq)
                tailLightSp:runAction(tlRepeat)
                tailLightSp:setPosition(114, 237)
                airShipSp:addChild(tailLightSp, 5)
                
                local spkesYellowSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_spikesYellowLight.png")
                spkesYellowSp:setFlipX(true)
                spkesYellowSp:setRotation(-50)
                spkesYellowSp:setOpacity(255 * 0.4)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                spkesYellowSp:setBlendFunc(blendFunc)
                
                local syFadeOut = CCFadeTo:create(1, 255)
                local syFadeIn = CCFadeTo:create(1, 255 * 0.4)
                local syArr = CCArray:create()
                syArr:addObject(syFadeOut)
                syArr:addObject(syFadeIn)
                local sySeq = CCSequence:create(syArr)
                local syRepeat = CCRepeatForever:create(sySeq)
                spkesYellowSp:runAction(syRepeat)
                spkesYellowSp:setPosition(427.5, 423.5)
                airShipSp:addChild(spkesYellowSp, 5)
                
                local spkesYellowSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_spikesYellowLight.png")
                spkesYellowSp2:setFlipX(true)
                spkesYellowSp2:setRotation(-50)
                spkesYellowSp2:setScale(0.95)
                spkesYellowSp2:setOpacity(255 * 0.4)
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                spkesYellowSp2:setBlendFunc(blendFunc)
                
                local sy2FadeOut = CCFadeTo:create(1, 255)
                local sy2FadeIn = CCFadeTo:create(1, 255 * 0.4)
                local sy2Arr = CCArray:create()
                sy2Arr:addObject(sy2FadeOut)
                sy2Arr:addObject(sy2FadeIn)
                local sy2Seq = CCSequence:create(sy2Arr)
                local sy2Repeat = CCRepeatForever:create(sy2Seq)
                spkesYellowSp2:runAction(sy2Repeat)
                spkesYellowSp2:setPosition(572.5, 351.5)
                airShipSp:addChild(spkesYellowSp2, 5)
                
                local blueLightSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_blueLight.png")
                local blendFunc = ccBlendFunc:new()--混合模式为 ONE ONE
                blendFunc.src = GL_ONE
                blendFunc.dst = GL_ONE
                blueLightSp:setBlendFunc(blendFunc)
                
                local blFadeOut = CCFadeTo:create(1, 255 * 0.3)
                local blFadeIn = CCFadeTo:create(1, 255)
                local blArr = CCArray:create()
                blArr:addObject(blFadeOut)
                blArr:addObject(blFadeIn)
                local blSeq = CCSequence:create(blArr)
                local blRepeat = CCRepeatForever:create(blSeq)
                blueLightSp:runAction(blRepeat)
                blueLightSp:setPosition(441, 205.5)
                airShipSp:addChild(blueLightSp, 5)
                
                local smokeSp = CCSprite:createWithSpriteFrameName("arpl_ship7_1_smoke1.png")
                smokeSp:setFlipX(true)
                local skArr = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship7_1_smoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    skArr:addObject(frame)
                end
                local skAnim = CCAnimation:createWithSpriteFrames(skArr)
                skAnim:setDelayPerUnit(0.03)
                local animate = CCAnimate:create(skAnim)
                local repeatForever = CCRepeatForever:create(animate)
                smokeSp:setPosition(ccp(319, 482))
                smokeSp:runAction(repeatForever)
                airShipSp:addChild(smokeSp, 5)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        smokeSp:setOpacity(130)
                        
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local fadeIn = CCFadeTo:create(isUseInBattle.dlT1, 255)
                        local sArr = CCArray:create()
                        sArr:addObject(det)
                        sArr:addObject(fadeIn)
                        local sSeq = CCSequence:create(sArr)
                        smokeSp:runAction(sSeq)
                    end
                end
                
                local smokeSp2 = CCSprite:createWithSpriteFrameName("arpl_ship7_1_smoke1.png")
                smokeSp2:setFlipX(true)
                smokeSp2:setScale(0.6)
                local skArr2 = CCArray:create()
                for kk = 1, 15 do
                    local nameStr = "arpl_ship7_1_smoke"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    skArr2:addObject(frame)
                end
                local skAnim2 = CCAnimation:createWithSpriteFrames(skArr2)
                skAnim2:setDelayPerUnit(0.03)
                local animate2 = CCAnimate:create(skAnim2)
                local repeatForever2 = CCRepeatForever:create(animate2)
                smokeSp2:setPosition(ccp(216, 343))
                smokeSp2:runAction(repeatForever2)
                airShipSp:addChild(smokeSp2, 5)
                
                if isUseInBattle then
                    if isUseInBattle.start then
                        smokeSp2:setOpacity(130)
                        
                        local det = CCDelayTime:create(isUseInBattle.inT)
                        local fadeIn = CCFadeTo:create(isUseInBattle.dlT1, 255)
                        local sArr = CCArray:create()
                        sArr:addObject(det)
                        sArr:addObject(fadeIn)
                        local sSeq = CCSequence:create(sArr)
                        smokeSp2:runAction(sSeq)
                    end
                end
            elseif airShipId == 8 then
                -- 中间的光
                local lightMid = G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship8_light2_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})

                -- 五个尾气
                local smokePos = {
                    ccp(90, G_getH(airShipSp)-325),
                    ccp(165, G_getH(airShipSp)-440),
                    ccp(198, G_getH(airShipSp)-455),
                    ccp(292, G_getH(airShipSp)-353),
                    ccp(306, G_getH(airShipSp)-360)
                }
                local smokeScale = {1, 0.5, 0.5, 0.4, 0.4}
                local effSpeed = 0.1
                for i = 1, 5, 1 do
                    local smokeSp = G_addOneEff(airShipSp,smokePos[i],10,"arpl_ship8_smoke_",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false, childNum=6,anchorCcp=ccp(0.5,0.5),scale=smokeScale[i]})
                    G_setBlendFunc(smokeSp, GL_SRC_ALPHA, GL_ONE)
                end
            elseif airShipId == 9 then
                local shipH = G_getH(airShipSp)
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship9_2_fire",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})

                local effSp1 = G_addOneEff(airShipSp,ccp(418, shipH-52),10,"arpl_ship9_1_yan",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                effSp1:setFlipX(true)
                local playTb = {5,6,7,8,9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4}
                local effSp2 = G_addOneEff(airShipSp,ccp(352, shipH-84),20,"arpl_ship9_1_yan",{playTb=playTb, delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                effSp2:setFlipX(true)
                local playTb = {9,10,1,2,3,4,5,6,7,8,9,10,1,2,3,4,5,6,7,8}
                local effSp3 = G_addOneEff(airShipSp,ccp(287, shipH-117),20,"arpl_ship9_1_yan",{playTb=playTb, delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                effSp3:setFlipX(true)
            elseif airShipId == 10 then
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship10_2_fire",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship10_2_glow",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),20,"arpl_ship10_2_light",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
            elseif airShipId == 11 then
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship11_2_glow",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_2_a",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_2_b",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_2_c",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship11_2_flag",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
            elseif airShipId == 12 then
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship12_2_glow",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),10,"arpl_ship12_2_fire",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=5,anchorCcp=ccp(0.5,0.5)})
                G_addOneEff(airShipSp,ccp(G_getW(airShipSp)/2, G_getH(airShipSp)/2),7,"arpl_ship12_2_lxj",{delay=0.1,startIdx=1, blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=false,childNum=1,anchorCcp=ccp(0.5,0.5)})
            end
        end
    end
    
    return airShipSp, shadowSp
end






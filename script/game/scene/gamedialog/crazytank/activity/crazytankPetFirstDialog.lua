--[[
	宠物首充活动
]]

local crazytankPetFirstDialog = class("crazytankPetFirstDialog", smallDialog:new())

function crazytankPetFirstDialog:dispose()
    if self.buildingMagnifier and tolua.cast(self.buildingMagnifier, "CCNode") then
        G_removeMagnifier(self.buildingMagnifier)
        self.buildingMagnifier = nil
    end

    eventDispatcher:removeEventListener("crazytank.petgf.push",self.pushListener)
    base:removeFromNeedRefresh(self)
    G_rp("public/crazytank/acCrazytankPetFirst", 1)
    G_rp("public/crazytank/acCrazytankFirst_smoke", 1)
    G_rp("public/crazytank/acCrazytankFirst_fire", 1, true)
    G_rp("public/acydcz_images", 1)

    CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/acCrazytankPetFirst_bg.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/acCrazytankPetFirst_role.png")

    crazytankVoApi:removeShowedDialog(self)
end

function crazytankPetFirstDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)
    G_ap("public/crazytank/acCrazytankPetFirst", 1, true)
    G_ap("public/crazytank/acCrazytankFirst_smoke", 1)
    G_ap("public/crazytank/acCrazytankFirst_fire", 1, true)
    G_ap("public/acydcz_images", 1)

    self:refreshTv()

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum
    self.dialogLayer=CCLayer:create()
    self:show()
    local function touchLuaSpr()
        --PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    self.bgLayer = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.bgLayer:setOpacity(210)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,1)
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);
    sceneGame:addChild(self.dialogLayer,self.layerNum)
   
    local bg = G_addSp_noPlist(self.bgLayer, "public/crazytank/acCrazytankPetFirst_bg.png", ccp(G_VisibleSizeWidth * 0.5, G_VisibleSizeHeight * 0.5), 
                    { layerNum = self.layerNum, touchNum = 2 , anchorCcp = ccp(0.5, 0.5)})
    self.bg = bg

    local roleNode = CCNode:create()
    bg:addChild(roleNode)

    local petId, petName
    local petgf = FormatItem(crazytankVoApi:getActivityCfg().petgf[1].r)
    for k, v in pairs(petgf) do
        if v.type == "pe" then
            petId = tonumber(RemoveFirstChar(v.key))
            petName = v.name
        end
    end
    if petId then
        local petName = getlocal("sample_ship_name_i2")
        local nameLb
        if G_isZhCNorZhTW() then
            nameLb = G_addWrapLb2(bg, ccp(40, G_getH(bg) - 180), petName, G_getLS(35, 25), 300, {hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, anchorCcp = ccp(0, 0), fColor = G_ColorYellowPro, bold = true, zorder = 2})
            G_addWrapLb2(bg, ccp(G_getPx(nameLb) + 3, G_getPy(nameLb) - 2), petName, G_getLS(35, 25), 300, {hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, anchorCcp = ccp(0, 0), bold = true, fColor = G_ColorBlack})
        else
            nameLb = LabelTTFWrapWithOutline:create(petName, G_getLS(35, 22), true, G_ColorWhite, G_ColorBlack, CCSizeMake(300, 0), {h = kCCTextAlignmentLeft, v = kCCVerticalTextAlignmentBottom})
            nameLb:setAnchorPoint(ccp(0, 0))
            nameLb:setPosition(ccp(((G_getCurChoseLanguage() == "ar") and -40 or 40), G_getH(bg) - 180))
            bg:addChild(nameLb, 2)
        end
        
        

        -- --宠物属性
        -- local attLb = G_addWrapLb2(bg, ccp(10, G_getPy(nameLb) - 40), getlocal("crazytank_pet_shuxing"), G_getLS(22, 20), 260, {hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, anchorCcp = ccp(0, 0), bold = true, fColor = ccc3(163,163,162) })
        -- local pet = {}
        --       pet[1] = petId
        --       pet[2] = 1
        -- local attributes = crazytankVoApi:getPetAttributes(pet)
        -- local sortkey = crazytankVoApi.attributesKeySort

        -- local attStrTb = {}
        -- for k, v in pairs(sortkey) do
        --     if attributes[v] then
        --         local attStr = getlocal(string.format("crazytank_property_%s", v), {""}) .. crazytankVoApi:formatAttributeValue(v, attributes[v])
        --         table.insert(attStrTb, attStr)
        --     end
        -- end

        -- local attTvWidth = G_getW(bg) * 0.5
        -- local attTvCellSize = CCSizeMake(attTvWidth, 30 )
        -- local attTvSize = CCSizeMake(attTvWidth,  130)
        -- local atttv = G_createTableView(attTvSize,  4 , attTvCellSize, function(cell, cSize, idx, cellCount)
        --     local index = idx + 1
        --     local attStr = attStrTb[index]
        --     G_addWrapLb2(cell, ccp(40, cSize.height * 0.5), attStr, G_getLS(22, 18), cSize.width - 40, {hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, anchorCcp = ccp(0, 0.5), bold = true })
        -- end)
        -- atttv:setPosition(0, G_getPy(attLb) - attTvSize.height - 10 )
        -- atttv:setMaxDisToBottomOrTop(0)
        -- atttv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
        -- bg:addChild(atttv, 1)    

        --宠物技能
        local skillLb = G_addWrapLb2(bg, ccp(((G_getCurChoseLanguage() == "ar") and -120 or 10), G_getPy(nameLb) - 40 ), getlocal("crazytank_pet_skill"), G_getLS(22, 20), 260, {hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, anchorCcp = ccp(0, 0), bold = true, fColor = ccc3(163,163,162) })
        
        local skills = crazytankVoApi:getPetCfg().petlist[petId].skills
        local petskills = crazytankVoApi:getPetCfg().petskills

        local skillPy = G_getPy(skillLb) - 10
        local skillPx = 15
        if skills and next(skills) then
            for index, skillId in ipairs(skills) do
                local info = petskills[skillId]
                local bgPic = "crazytank_eq" .. info.ra .. ".png"
                local iconBg = G_addSp3(bg, ccp(skillPx, skillPy) ,bgPic , {anchorCcp = ccp(0, 1), callFun = function ( ... )

                    local crazytankPetSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankPetSmallDialog")
                    crazytankPetSmallDialog:showPetSkillDetailDialog(skillId, 1, self.layerNum + 1)
                    
                end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})
                iconBg:setScale(0.6)

                local skillPic = "crazypet_skill_icon" .. info.id .. ".png"
                local skillIcon = G_addSp3(iconBg, getCenterPoint(iconBg) ,skillPic , {anchorCcp = ccp(0.5, 0.5)})

                local desPx = G_getPx(iconBg) + G_getW(iconBg, true) + ((G_getCurChoseLanguage() == "ar") and -120 or 5) 
                local desPy = skillPy - 10
                local descWidth = G_getW(bg) * 0.5
                local desStr = getlocal("acCrazytankFirst_skill_des" .. tostring(index))

                if G_isZhCNorZhTW() then
                    local descLb, height = G_getRichTextLabel(desStr, {G_ColorYellowPro,G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro}, 20, descWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                    descLb:setAnchorPoint(ccp(0, 1))
                    descLb:setPosition(desPx, desPy )
                    bg:addChild(descLb, 10)
                    local descLb, height = G_getRichTextLabel(desStr, {G_ColorYellowPro,G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro, G_ColorYellowPro}, 20, descWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                    descLb:setAnchorPoint(ccp(0, 1))
                    descLb:setPosition(desPx + 0.5, desPy - 0.5 )
                    bg:addChild(descLb, 10)

                    local descLb2, height = G_getRichTextLabel(desStr, {G_ColorBlack ,G_ColorBlack ,G_ColorBlack ,G_ColorBlack ,G_ColorBlack ,G_ColorBlack , G_ColorBlack , G_ColorBlack, G_ColorBlack, G_ColorBlack, G_ColorBlack, G_ColorBlack, G_ColorBlack}, 20, descWidth, kCCTextAlignmentLeft, kCCVerticalTextAlignmentTop)
                    descLb2:setAnchorPoint(ccp(0, 1))
                    descLb2:setPosition(desPx+1.5, desPy - 1.5)
                    bg:addChild(descLb2, 9)
                else
                    local descLb = LabelTTFWrapWithOutline:create(desStr, G_getLS(20, 18), false, G_ColorWhite, G_ColorBlack, CCSizeMake(descWidth, 0), {h = kCCTextAlignmentLeft, v = kCCVerticalTextAlignmentTop})
                    descLb:setAnchorPoint(ccp(0, 1))
                    descLb:setPosition(ccp(desPx, desPy))
                    bg:addChild(descLb)
                end
                skillPy = skillPy - G_getH(iconBg, true) - 10
            end
        end
    end

    G_addWrapLb2(bg, ccp(G_getW(bg) * 0.5, -50 ), getlocal("crazytank_first_close"), G_getLS(26, 22), G_getW(bg), 
            { lbType = "center" , anchorCcp = ccp(0.5, 1)})


    self.selectedTabIndex = 1 --默认选第一个

    --显示奖励
    local tvWidth = G_getW(bg)
    local cellSize = CCSizeMake(tvWidth, 260 )
    local tvSize = CCSizeMake(tvWidth, cellSize.height )
    self.tv = G_createTableView(tvSize,  1, cellSize, handler(self, self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, -20)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 6)
    bg:addChild(self.tv, 1)    

    do 
        local endRolePos = ccp(G_getW(bg) * 0.5 + 80 , G_getH(bg) * 0.5 - 100 + 220  )
        local beginRolePos = ccp(endRolePos.x + 340, endRolePos.y + 400)
        roleNode:setPosition(beginRolePos)       
        local roleSp = G_addSp_noPlist(roleNode, "public/crazytank/acCrazytankPetFirst_role.png", 
                                ccp(0, 0), {anchorCcp = ccp(0.5, 0.5)})
        roleSp:setScale(0.8)
        roleSp:setOpacity(0)        
        local moveArr = CCArray:create()
        moveArr:addObject(CCMoveTo:create(0.85, ccp(endRolePos.x - 10, endRolePos.y - 10)))
        moveArr:addObject(CCMoveTo:create(0.15, endRolePos))
        roleNode:runAction(CCSequence:create(moveArr))
        roleSp:runAction(CCFadeIn:create(0.5))

        local smokeBg = G_addSp3(roleSp, ccp(G_getW(roleSp) - 100 , G_getH(roleSp) * 0.5 - 140 ), "acCrazytankFirst_smoke1.png", 
                            { rotate = 140, anchorCcp = ccp(0.5, 0.5)})
   
        local pzArr = CCArray:create()
        for kk = 1, 11 do
            local nameStr = "acCrazytankFirst_smoke"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation = CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.11)
        local smokeArr = CCArray:create()
        smokeArr:addObject(CCAnimate:create(animation))
        smokeArr:addObject(CCCallFunc:create(function()
            smokeBg:removeFromParentAndCleanup(true)
        end))        
        smokeBg:runAction(CCSequence:create(smokeArr))

    end

    --查看详情
    -- local btn = G_createBotton(bg, ccp(490, G_getH(bg) * 0.5 + 30), nil, "acCrazytankPetFirst_seebg.png", "acCrazytankPetFirst_seebg.png", "acCrazytankPetFirst_seebg.png", function (...)

    --     end, 1, -(self.layerNum - 1) * 20 - 6, 5, nil, ccp(0.5, 0.5))
    -- self.buildingMagnifier = G_createMagnifier(btn, getCenterPoint(btn), {})
    -- self.buildingMagnifier:setScale(0.5)
    -- G_addLb(btn, ccp(G_getW(btn) * 0.5, 0), getlocal("super_weapon_detail_info"), 20, 
    --                         { fColor = G_ColorYellowPro, bold = true, anchorCcp = ccp(0.5, 1)})
    

    --两个个按钮
    self.itemSpace = 3 --按钮间隔
    local btnCellSize = CCSizeMake( G_getW(bg), 120 )
    local btnTvSize = CCSizeMake(G_getW(bg), btnCellSize.height )
    self.btntv = G_createTableView(btnTvSize,  1, btnCellSize, handler(self, self.tabTableCellAtIndex), true)
    self.btntv:setAnchorPoint(ccp(0, 0))
    self.btntv:setPosition(0, G_getPy(self.tv) + tvSize.height - 30 )
    self.btntv:setMaxDisToBottomOrTop(0)
    self.btntv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 7)
    bg:addChild(self.btntv, 1)    



    self.pushListener= function(event,data)
        eventDispatcher:dispatchEvent("crazytank.pet.refresh")
        eventDispatcher:dispatchEvent("crazytank.pet.refresh", {action = "exp.refresh"})
        eventDispatcher:dispatchEvent("crazytank.pet.refresh", {action = "lotterycost.refresh"})

        self.rechargeId = nil
        self:refreshTv()
    end
    eventDispatcher:addEventListener("crazytank.petgf.push",self.pushListener) 
    base:addNeedRefresh(self)
end

--两个页签按钮
function crazytankPetFirstDialog:tabTableCellAtIndex(cell, cSize, idx, cellCount)
    local cellW, cellH = cSize.width, cSize.height
    local btnNum = SizeOfTable(self.giftList)

    local isize = 304
    local firstPosX = G_getCenterSx(cSize.width, isize, btnNum, self.itemSpace)


    for index = 1, btnNum do
        local info = self.giftList[index]
        local pic1 = nil
        if self.selectedTabIndex == index then
            pic1 = "acCrazytankPetFirst_tab" .. index ..  ".png"
        else
            pic1 = "acCrazytankPetFirst_tab" .. index ..  "_down.png"
        end
        
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * self.itemSpace - isize / 2
        
        local btn = G_createBotton(cell, ccp(px, cSize.height * 0.5), nil, pic1, pic1, pic1, function (...)
            if self.btntv and self.btntv:getIsScrolled() then
                return --滑动不让点
            end

            if self.selectedTabIndex == index then --点同一个按钮
                return 
            end
            self.selectedTabIndex = index

            self:refreshTv()
        end, 1, -(self.layerNum - 1) * 20 - 6, 5, nil, ccp(0.5, 0.5))

        --文字
        local btnStr = getlocal("crazytank_pet_firstgift_tab" .. index )
        G_addWrapLb2(btn, ccp(((G_getCurChoseLanguage() == "ar") and -100 or 15), G_getH(btn) * 0.5 - 10), btnStr, G_getLS(30, 25), G_getW(btn), 
                        { fColor = G_ColorBlack, anchorCcp = ccp(0,0.5)})

        if info.isBuy then
            local buySp = G_addSp3(btn, ccp(G_getW(btn)* 0.5, G_getH(btn) * 0.5 - 5 ), "crazytank_circle_flagbg.png",
                            {anchorCcp = ccp(0.5, 0.5)})
            G_addLb(buySp, ccp(G_getW(buySp) * 0.5, G_getH(buySp) * 0.5), getlocal("hasBuy"), 20, 
                            { rotate = -23, bold = true, anchorCcp = ccp(0.5, 0.5)})
    
        end
    end
       
end

--奖励内容
function crazytankPetFirstDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local info = self.giftList[self.selectedTabIndex]
    self.rechargeId = nil

    local py = 60

    local chargeId = info.pid
    local payNum = info.rmb
    local cost = info.gems
    local depid = info.depid
    local isMoney = G_isMoneyPurchase(depid)
    if isMoney then
        if G_isGermony() then
            payNum = G_getSevengaMoneyByRechargeId(depid)
            payStr = G_getRechargeMoney(payNum)
            chargeId = depid
        else
            payStr = G_getRechargeMoney(payNum, chargeId)
        end
    else 
        payStr = getlocal("warTale_lb7", {cost})
    end
    self.btnStr = payStr

    if info.isBuy then
        payStr = getlocal("hasBuy")
    end

    --购买的按钮
    local btn = G_createBotton(cell, ccp(cSize.width * 0.5, py), {payStr, G_getLS(30, 25), G_ColorBlack}, "acCrazytankPetFirst_buybtn.png", "acCrazytankPetFirst_buybtn.png", "acCrazytankPetFirst_buybtn.png", function (...)
         
        if self.selectedTabIndex == 1 then
            --达到上限
            local num = crazytankVoApi:getPetLeftGrid()
            if num <= 0 then
                local tipStr = getlocal("crazytank_pet_slotfull")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                        tipStr, 28)
                return
            end
        end         

        if isMoney then
            --去充值
            G_rechargeHandler(chargeId, payNum, nil, self.layerNum + 1)
            --需要来个冷却倒计时
            self:setPurchaseCooling(chargeId)            
        else 
            --金币不足弹充值金币
            local gems = playerVoApi:getGems()
            if cost > gems then
                GemsNotEnoughDialog(nil, nil, cost - gems, self.layerNum + 1, cost)
            else
                local descTb = {getlocal("jxcard_res_operateTip3", {cost}), {nil, G_ColorYellowPro2, nil}}
                G_showSecondConfirm(self.layerNum + 1, true, true, getlocal("dialog_title_prompt"), descTb, false, function ()
                    crazytankVoApi:sockRequest("active.buy", {id = chargeId}, function()
                        playerVoApi:setGems(playerVoApi:getGems() - cost)

                        crazytankVoApi:sockRequest("get", {}, function ()
                            local tipStr = getlocal("vip_tequanlibao_goumai_success")
                            --飘字
                            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                                    tipStr, 28)

                            eventDispatcher:dispatchEvent("crazytank.pet.refresh")
                            eventDispatcher:dispatchEvent("crazytank.pet.refresh", {action = "exp.refresh"})
                            eventDispatcher:dispatchEvent("crazytank.pet.refresh", {action = "lotterycost.refresh"})
                            self:refreshTv()
                        end)
                    end)    
                end)
            end
        end 
    end, 1, -(self.layerNum - 1) * 20 - 4, 5)

    
    self.btnBuy = btn

    if info.isBuy then
        btn:setEnabled(false)
    end


    py = py + 50
    local height = cSize.height - py
    --奖励背景框
    local rewardBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, py) , "acCrazytankPetFirst_downbg.png", CCRect(8, 8, 1, 1),
                    CCSizeMake(600, height), {anchorCcp = ccp(0.5, 0)})

    local width = G_getW(rewardBg)
    local iconNum = SizeOfTable(info.rewardList)
    local itemSpace = 10
    local isize = 78
    local firstPosX = G_getCenterSx(width, isize, iconNum, itemSpace)

    local py = G_getH(rewardBg) * 0.5
    for index, value in ipairs(info.rewardList) do
        local px = firstPosX + (2 * index - 1) * isize / 2 + (index - 1) * itemSpace - isize / 2
        local icon,iconScale
        icon,iconScale=G_getItemIcon(value, isize ,true,self.layerNum,function() 
            return true--G_showNewPropInfo(self.layerNum + 1, true, true, nil, value, nil, nil, nil, nil, true)
        end)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(px, py)

        local numLb=GetTTFLabel("x"..FormatNumber(value.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition( G_getW(icon) - 6, 6)
        rewardBg:addChild(icon, 1)

        icon:addChild(numLb,4)
        numLb:setScale(1/iconScale)

        local numBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function ()end)
        numBg:setAnchorPoint(ccp(1,0))
        numBg:setContentSize(CCSizeMake(numLb:getContentSize().width*numLb:getScale()+5,numLb:getContentSize().height*numLb:getScale()-3))
        numBg:setPosition(ccp(icon:getContentSize().width-5,5))
        numBg:setOpacity(150)
        icon:addChild(numBg,3)

        -- --加个背景上来
        -- local iconBg = G_addSp3(rewardBg, ccp(px, py ), "crazytank_eq1.png", {anchorCcp = ccp(0.5, 0.5)})
        -- if value.eType == "m" then
        -- 	local hero = crazytankVoApi:getMountCfgById( tonumber(RemoveFirstChar(value.key)) )
        -- 	G_addSp3(iconBg, getCenterPoint(iconBg), "crazytank_hq" .. hero.ra .. ".png", {anchorCcp = ccp(0.5, 0.5)})
        -- end
    end    


    G_addLb(cell, ccp(cSize.width * 0.5, 130), getlocal("crazytank_pet_firstgift_des" .. self.selectedTabIndex ), 
    			22, { fColor = G_ColorYellowPro, bold = true, anchorCcp = ccp(0.5, 0.5)})

end

function crazytankPetFirstDialog:setPurchaseCooling(rechargeId)
    G_saveMoneyPurchaseCT("crazytankPetFirst", rechargeId)
    self.rechargeId = rechargeId
    self:checkPurchaseCooling(rechargeId)
end

function crazytankPetFirstDialog:checkPurchaseCooling(rechargeId)
    if(not self.btnBuy) then
        return
    end
    local rid = tostring(rechargeId)
    local btnLb =  tolua.cast(self.btnBuy:getChildByTag(101), "CCLabelTTF")
    if btnLb then
        local purchaseCT = G_getMoneyPurchaseCT("crazytankPetFirst", rid)
        if base.serverTime < purchaseCT then
            btnLb:setString(GetTimeStr(purchaseCT - base.serverTime))
            self.btnBuy:setEnabled(false)
            --冷却中
        else
            btnLb:setString(self.btnStr)
            self.btnBuy:setEnabled(true)
            --结束
            self.rechargeId = nil
        end
    end
end

function crazytankPetFirstDialog:tick()
    if self and self.rechargeId then
        self:checkPurchaseCooling(self.rechargeId)
    end
end

function crazytankPetFirstDialog:refreshTv()
    self.giftList = crazytankVoApi:getPetFirstGiftData()

    if self.btntv then --刷新页面
        self.btntv:reloadData()
    end
    if self.tv then --刷新页面
        self.tv:reloadData()
    end
end


return crazytankPetFirstDialog
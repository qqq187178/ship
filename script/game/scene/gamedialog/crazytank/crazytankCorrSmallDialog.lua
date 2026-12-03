--[[
属性关联
]]

local crazytankCorrSmallDialog = class("crazytankCorrSmallDialog", smallDialog:new())

function crazytankCorrSmallDialog:dispose()
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

    crazytankVoApi:removeShowedDialog(self)

    self = nil
end

function crazytankCorrSmallDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    self.showIndex = 1 --默认

    self.taskList, self.boxList, self.tankList = crazytankVoApi:getCorrData()

    self.isTouch = false
    self.isUseAmi = nil
    self.layerNum = layerNum

    self.cfg = crazytankVoApi:getCfg()

    local closeDialog = function()
        self:close()
    end

    local size = CCSizeMake(546, 760)
    local titleStr = getlocal("crazytank_corr_title")
    local titleCfg = { titleStr }
    self.bgLayer = G_CreateCrazytank_SmallDialog1(size, titleCfg, closeDialog , self.layerNum,{addBlackBg = true})
    self.dialogLayer = CCLayer:create()
    self.bgSize = size
    self:show()

    -- local function touchLuaSpr()

    -- end
    -- local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr)
    -- touchDialogBg:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    -- touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight))
    -- touchDialogBg:setOpacity(180)
    -- touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    -- self.dialogLayer:addChild(touchDialogBg, 1)

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer, self.layerNum)


    G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5 , G_getH(self.bgLayer)) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(0.5,0), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 7})
    G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5 , 0) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(0.5,1), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 7})
    G_addScale9Sp2(self.bgLayer, ccp(0, G_getH(self.bgLayer) * 0.5) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(1,0.5), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 7})
    G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer), G_getH(self.bgLayer) * 0.5) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(0,0.5), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 7})


    local py = G_getH(self.bgLayer) - 57
    --banner
    local bannerBg = G_addSp_noPlist(self.bgLayer, "public/crazytank/crazytank_corr_banner.jpg", ccp(G_getW(self.bgLayer) * 0.5, py),
    {anchorCcp = ccp(0.5, 1)})

    self.bannerBg = bannerBg
    self.propNode = CCNode:create()
    bannerBg:addChild(self.propNode)
    self.propNode:setPosition(G_getW(bannerBg) * 0.5, G_getH(bannerBg))

    self.militaryNode = CCNode:create()
    bannerBg:addChild(self.militaryNode)
    self.militaryNode:setPosition(G_getW(bannerBg) * 0.5, G_getH(bannerBg))

    self:refreshAtt()
    self:refreshMilitary()

    G_addScale9Sp2(bannerBg, ccp(G_getW(bannerBg) * 0.5, G_getH(bannerBg) * 0.5 ), "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake(G_VisibleSizeWidth, 600),
    {anchorCcp = ccp(0.5, 0), opacity = 0, layerNum = self.layerNum, touchNum = 6})
    G_addScale9Sp2(self.bgLayer, ccp(G_getW(self.bgLayer) * 0.5, 0), "comBlackMask.png", CCRect(3, 3, 1, 1), CCSizeMake(G_VisibleSizeWidth, 600),
    {anchorCcp = ccp(0.5, 1), opacity = 0, layerNum = self.layerNum, touchNum = 6})

    if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 174 then
        if self.getBtn then
            crazyTankGuideMgr:setGuideStepField(175, nil, false) --说句话
            crazyTankGuideMgr:setGuideStepField(176, self.getBtn, false) --点攻击按钮
            crazyTankGuideMgr:toNextStep()
        else
            crazyTankGuideMgr:endNewGuid()
        end
    end  
end

--刷新军衔
function crazytankCorrSmallDialog:refreshMilitary()
    self.militaryNode:removeAllChildrenWithCleanup(true)
    local milData = crazytankVoApi:getMilitaryData()

    local py = -55
    local px = 80
    --当前军衔
    local jxStr = getlocal("crazytank_jx_name" .. milData.currentLv)
    local curLvStr = getlocal("crazytank_jx_current", {jxStr})
    G_addWrapLb2(self.militaryNode, ccp(-155 + px, py), curLvStr, G_getLS(22, 18), 360, {anchorCcp = ccp(0, 0.5), fColor = ccc3(220, 220, 220)})

    py = py - 35
    --进度条
    local proStr = milData.currentPoint .. "/" .. milData.needPoint
    local proTag = 1001
    local bgTag = 100001
    AddProgramTimer(self.militaryNode, ccp(px, py),
    proTag, 25, proStr, "crazytank_newPro1Bg.png", "crazytank_newPro1.png", bgTag, 1, 1, nil, nil, 20)
    local prog = self.militaryNode:getChildByTag(proTag)
    prog = tolua.cast(prog, "CCProgressTimer")
    local percent = math.floor(milData.currentPoint / milData.needPoint * 100)
    if percent > 100 then percent = 100 end
    prog:setPercentage(percent)
    local proLb = tolua.cast(prog:getChildByTag(25), "CCLabelTTF")
    proLb:setColor(ccc3(220, 220, 220))

    py = py - 35

    --属性加成
    local addStr = " "
    G_addWrapLb2(self.militaryNode, ccp(-175 + px, py), addStr, G_getLS(22, 18), 360, {anchorCcp = ccp(0, 0.5), fColor = ccc3(220, 220, 220)})

    --图标
    local icon = "crazytank_rank_icon" .. milData.currentLv .. ".png"
    G_addSp3(self.militaryNode, ccp(-160, -67), icon, {anchorCcp = ccp(0.5, 0.5)})

end

function crazytankCorrSmallDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
    local index = idx + 1
    local info = self.taskList[index]

    local cellBg = G_addSp3(cell, ccp(cSize.width * 0.5, cSize.height * 0.5), "crazytank_corr_cellbg.png", {anchorCcp = ccp(0.5, 0.5)})

    --任务名
    -- local proStr = tostring(info.current) .. "/" .. tostring(info.conditionnum)
    -- if info.condition == "pl" then
    --     local curc = info.current
    --     local maxc = #self.cfg.levelPve
    --     if info.current >= maxc then
    --         curc = maxc
    --     end
    --     local arr1 = Split(self.cfg.levelPve[curc].level, ",")
    --     local arr2 = Split(self.cfg.levelPve[info.conditionnum].level, ",")
    --     proStr = string.format("(%s-%s)/(%s-%s)", arr1[1], arr1[2], arr2[1], arr2[2])
    -- elseif info.condition == "wl" then
    --     local advanceLv, subLv = crazytankVoApi:getAirshipAdvanceInfoByLevel(info.current)
    --     local needAdvanceLv, needSubLv = crazytankVoApi:getAirshipAdvanceInfoByLevel(info.conditionnum)
    --     proStr = string.format("(%s)/(%s)", getlocal("crazytank_advancelv", {advanceLv, subLv}), getlocal("crazytank_advancelv", {needAdvanceLv, needSubLv}))
    -- end

    local proStr = tostring(info.conditionnum)
    if info.condition == "pl" then
        local curc = info.current
        local maxc = #self.cfg.levelPve
        if info.current >= maxc then
            curc = maxc
        end
        local arr1 = Split(self.cfg.levelPve[curc].level, ",")
        local arr2 = Split(self.cfg.levelPve[info.conditionnum].level, ",")
        proStr = string.format("(%s-%s)", arr2[1], arr2[2])
    elseif info.condition == "wl" then
        local advanceLv, subLv = crazytankVoApi:getAirshipAdvanceInfoByLevel(info.current)
        local needAdvanceLv, needSubLv = crazytankVoApi:getAirshipAdvanceInfoByLevel(info.conditionnum)
        proStr = string.format("(%s)", getlocal("crazytank_advancelv", {needAdvanceLv, needSubLv}))
    end


    local taskStr = getlocal("crazytank_corr_" .. info.condition, {proStr})
    G_addWrapLb2(cellBg, ccp(15, G_getH(cellBg) - 17), taskStr, G_getLS(22, 18), G_getW(cellBg) - 20, {anchorCcp = ccp(0, 0.5), fColor = ccc3(220, 220, 220)})

    --进度条

    local proTag = index + 1
    local bgTag = index * 1000 + 1
    AddProgramTimer(cellBg, ccp(G_getW(cellBg) * 0.5 - 80, G_getH(cellBg) * 0.5),
    proTag, 25, " ", "crazytank_newPro1Bg.png", "crazytank_newPro1.png", bgTag, 1, 1, nil, nil, 20)
    local prog = cellBg:getChildByTag(proTag)
    prog = tolua.cast(prog, "CCProgressTimer")
    local percent = math.floor(info.current / info.conditionnum * 100)
    if percent > 100 then percent = 100 end
    prog:setPercentage(percent)
    local proLb = tolua.cast(prog:getChildByTag(25), "CCLabelTTF")
    proLb:setColor(ccc3(220, 220, 220))

    --奖励描述
    local lby = 8
    local color = {ccc3(220, 220, 220), G_ColorYellow, ccc3(220, 220, 220)}
    if self.showIndex == 1 then
        local rewardStr1 = getlocal("crazytank_corr_box_" .. info.buff1)
        if info.buff1 == "obg" or info.buff1 == "pd" then
            rewardStr1 = rewardStr1 .. ("<rayimg>+" .. (info.buff1Value * 100) .. "%<rayimg>")
        else
            rewardStr1 = rewardStr1 .. ("<rayimg>+" .. info.buff1Value .. "<rayimg>")
        end

        local lb1, rh1 = G_addRichLabel(cellBg, ccp(15, 30), rewardStr1, {color = color, fw = 320, ft = G_getLS(20, 16)})
        lb1:setPositionY(lby + rh1)
    else
        local rewardStr2 = getlocal("crazytank_corr_tank_" .. info.buff2)
        if info.buff2 == "attack" or info.buff2 == "maxhp" or info.buff2 == "dmg_reduce" or info.buff2 == "dmg" then
            rewardStr2 = rewardStr2 .. ("<rayimg>+" .. (info.buff2Value * 100) .. "%<rayimg>")
        else
            rewardStr2 = rewardStr2 .. ("<rayimg>+" .. info.buff2Value .. "<rayimg>")
        end

        local lb2, rh2 = G_addRichLabel(cellBg, ccp(15, 30), rewardStr2, {color = color, fw = 320, ft = G_getLS(20, 16)})
        lb2:setPositionY(lby + rh2)
    end

    local btnPosY = G_getH(cellBg) * 0.5 - 30
    --领取按钮
    if info.status == 0 then --可领取
        local onClickFunc = function()
            if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 176 then
                crazyTankGuideMgr:endNewGuid()
            end  

            local beforeRank = crazytankVoApi:getMilitaryRank()
            crazytankVoApi:sockRequest("active.book", {id = info.key}, function()
                local tipStr = getlocal("receivereward_received_success")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                tipStr, 28)

                self:refreshTv(true)

                local afterRank = crazytankVoApi:getMilitaryRank()

                if beforeRank ~= afterRank then
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "userinfo", isMilitaryRankChanged = true})
                end
            end)
        end
        --按钮
        local str = getlocal("daily_scene_get")
        local getBtn = G_createBotton(cellBg, ccp(G_getW(cellBg) - 80, btnPosY), {str, G_getLS(23, 20), G_ColorBlack},
            "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png",
        onClickFunc, 0.8, -(self.layerNum - 1) * 20 - 4, 5)

        if info.key == 1 then
            self.getBtn = getBtn
        end

        if self.showIndex == 2 then
            getBtn:setPositionX(1000000000)
        end
    elseif info.status == 1 then --未完成
        local onClickFunc = function()
        end
        --按钮
        local str = getlocal("local_war_incomplete")
        local btn = G_createBotton(cellBg, ccp(G_getW(cellBg) - 80, btnPosY), {str, G_getLS(23, 20), G_ColorBlack },
            "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png",
        onClickFunc, 0.8, -(self.layerNum - 1) * 20 - 4, 5)
        btn:setEnabled(false)

        if self.showIndex == 2 then
            btn:setPositionX(1000000000)
        end

    elseif info.status == 2 then --全领了
        G_addLb(cellBg, ccp(G_getW(cellBg) - 80, btnPosY), getlocal("activity_hadReward"),
        G_getLS(25, 20), {fColor = ccc3(133, 173, 163), anchorCcp = ccp(0.5, 0.5)})
    end

    --积分
    local pointStr = getlocal("serverwar_reward_desc2", {info.point})
    G_addLb(cellBg, ccp(G_getW(cellBg) - 80, btnPosY + 35), pointStr,
    G_getLS(20, 16), {fColor = nil, anchorCcp = ccp(0.5, 0.5)})
end

function crazytankCorrSmallDialog:refreshTv( resumePos )
    self.taskList, self.boxList, self.tankList = crazytankVoApi:getCorrData()
    self.getBtn = nil

    local recordPoint = nil
    if resumePos and self.tv then
        recordPoint = self.tv:getRecordPoint()
    end
    
    self:refreshAtt()
    self:refreshMilitary()

    if recordPoint then
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

--属性显示
function crazytankCorrSmallDialog:refreshAtt()
    self.propNode:removeAllChildrenWithCleanup(true)

    --背景
    local addBg = G_addSp3(self.propNode, ccp(0, -150), "crazytank_corr_addupbg.png", {anchorCcp = ccp(0.5, 1)})

    -- if G_checkGoMainBase(false) then
        G_createBotton(addBg, ccp(G_getW(addBg)- 20, G_getH(addBg) - 20), nil, "crazytank_newBtn8.png", "crazytank_newBtn8.png", "crazytank_newBtn8.png", function()
            if self.showIndex == 1 then
                self.showIndex = 2
            else
                self.showIndex = 1
            end
            local recordPoint = nil
            if self.tv then
                recordPoint = self.tv:getRecordPoint()
            end
            self:refreshAtt()
            if recordPoint then
                self.tv:recoverToRecordPoint(recordPoint)
            end

        end, 1, -(self.layerNum - 1) * 20 - 10, 5)
    -- end

    --标题
    local list = nil
    local titleStr = nil
    local desKey = nil
    if self.showIndex == 1 then
        titleStr = getlocal("crazytank_corr_box_buff_title")
        list = self.boxList
        desKey = "crazytank_corr_box_"
    else
        titleStr = getlocal("crazytank_corr_tabk_buff_title")
        list = self.tankList
        desKey = "crazytank_corr_tank_"
    end

    G_addWrapLb2(addBg, ccp(G_getW(addBg) * 0.5, G_getH(addBg)  - 20), titleStr,
        G_getLS(23, 19), G_getW(addBg) - 40 , {lbType = "center", anchorCcp = ccp(0.5, 0.5), fColor = nil})


    --属性列表
    local height = G_getH(addBg) - 40
    local tvSize = CCSizeMake(G_getW(addBg), height)
    local cellSize = CCSizeMake(tvSize.width, G_isAsia() and 25 or 35)

    local rowNum = SizeOfTable(list)
    self.atttv = G_createTableView(tvSize, rowNum,
    cellSize, function(cell, cSize, idx, cellCount) self:desTableCellAtIndex(cell, cSize, idx, cellCount, list, desKey) end)
    self.atttv:setAnchorPoint(ccp(0, 0))
    self.atttv:setPosition(0, 0)
    self.atttv:setMaxDisToBottomOrTop(0)
    self.atttv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 10)
    addBg:addChild(self.atttv)

    local height = G_getH(self.bannerBg) - math.abs(G_getPy(addBg)) - G_getH(addBg) - 10
    local tvSize = CCSizeMake(G_getW(addBg), height)
    local cellSize = CCSizeMake(tvSize.width, 117)

    self.tv = G_createTableView(tvSize, SizeOfTable(self.taskList), cellSize, handler(self, self.tableCellAtIndex))
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, -height -5  )
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    addBg:addChild(self.tv)
end

function crazytankCorrSmallDialog:desTableCellAtIndex(cell, cSize, idx, cellCount, list, desKey)
    
    local pos1 = ccp(30,  cSize.height * 0.5 ) 
    local pos2 = ccp(cSize.width - 30,  cSize.height * 0.5 )

    local realIndex = idx + 1
    local info = list[realIndex]
    if info then
        local valueStr = nil
        if info.key == "attack" or info.key == "maxhp" or info.key == "dmg_reduce" or info.key == "dmg" or info.key == "obg" or info.key == "pd" then
            valueStr = "+" .. (info.num * 100) .. "%"
        else
            valueStr = "+" .. info.num
        end

        local valueLb = G_addLb(cell, pos2, valueStr,
        G_getLS(18, 17), {fColor = G_ColorWhite, anchorCcp = ccp(1, 0.5)})

        local desStr = getlocal(desKey .. info.key)
        local desWidth = G_getPx(valueLb) - G_getW(valueLb) - pos1.x - 5
        G_addWrapLb2(cell, pos1, desStr, G_getLS(18, 17), desWidth, {anchorCcp = ccp(0, 0.5), fColor = ccc3(220, 220, 220)})
    end
end


return crazytankCorrSmallDialog

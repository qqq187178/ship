
-- 联合利剑 竞技场进攻列表弹板
acLhljBoxArenaAttackListSD=newSmallDialog:new()

function acLhljBoxArenaAttackListSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acLhlj/PVP/acLhljPVP")

	return nc
end

function acLhljBoxArenaAttackListSD:disposeOther()
    G_rp("public/acLhlj/PVP/acLhljPVP")

    G_rj("public/acLhlj/PVP/ac_lhlj_pvpSelectBg.png")

    acLhljBoxVoApi:disconnectKuafuSocket()
    acLhljBoxVoApi:removeShowedDialog(self)

    if self.hasAttack then
        eventDispatcher:dispatchEvent("lhljArena.rank.refresh", {})
    end
end

function acLhljBoxArenaAttackListSD:initOtherParams(params)
end

function acLhljBoxArenaAttackListSD:initContent()
    acLhljBoxVoApi:addShowedDialog(self)
    
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.titleBg then
        self.titleBg:setVisible(false)
    end

    -- 底图
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/PVP/ac_lhlj_pvpSelectBg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(bgW/2+2,G_getH(bg) + 10), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(570, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("alliance_challenge_fight"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
   
    self.cfg = acLhljBoxVoApi:getCfg()
    local pvpreward = FormatItem(self.cfg.dfpvpreward, nil, true)
    local pvpCostProp = FormatItem(self.cfg.dfpvpcost)[1]
    local pkPropId, pkPropCostNum = pvpCostProp.key, pvpCostProp.num
    local refreshCostProp = FormatItem(self.cfg.dfRefreshcost)[1]
    local refreshCostPropId, refreshCostPropNum = refreshCostProp.key, refreshCostProp.num
    --竞技券
    local pkPropBg = G_addScale9Sp(self.panelBg, ccp(110, bgH - 67), "ac_lhlj_box_up_pro1.png", CCRect(32, 12, 2, 2), CCSizeMake(150, 30), {anchorCcp = Anchor.MiddleCenter})

    -- local function addFunc()
    --     if G_checkClickEnable() == false then
    --         do
    --             return
    --         end
    --     end
    --     PlayEffect(audioCfg.mouseClick)

    --     -- acLhljBoxVoApi:openShopDialog(self.layerNum + 1) -- 商店 todo
    -- end
    -- local addBtn = G_addBtn(pkPropBg, self.layerNum, ccp(G_getW(pkPropBg) - 17, G_getH(pkPropBg) * 0.5), "", "ac_lhlj_prop_add2.png", "ac_lhlj_prop_add2.png", addFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=5})
    
    local pkPropSp = G_addSp(pkPropBg, ccp(10, G_getH(pkPropBg) * 0.5), pvpCostProp.pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.6})

    self.pkPropNumLb = G_addLb(pkPropBg, ccp(G_getW(pkPropBg)*0.5, G_getH(pkPropBg) * 0.5), "", 20, {anchorCcp = Anchor.MiddleCenter})

    -- 挑战列表
    local tvY = 170
    local tvWidth, tvHeight, cellHeight = bgW, bgH-tvY-100, 125
    self.attackList = acLhljBoxVoApi:getArenaAttackList()
    self.attackNum = #self.attackList

    self.playerEmptyLb = G_addWrapLb(self.panelBg, ccp(bgW * 0.5, tvY + tvHeight * 0.5), getlocal("crazytank_attackplayernull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = ccc3(144,149,151), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    self.playerEmptyLb:setVisible(self.attackNum <= 0)

    self.attackListRefreshTb = {}
    local uid = tostring(playerVoApi:getUid()) 
    self.attackListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), self.attackNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local player = self.attackList[idx + 1]
        local nameStr = player[3]
        local scoreNum = player[7]
        local pNum = player[12] -- 战力
        local rankNum = player[13]

        if tonumber(player[2]) < 1000 then --AI玩家
            rankNum = 100
            nameStr, scoreNum, pNum = acLhljBoxVoApi:getPvpAIPlayerInfo(player[2])
        end
        local zoneIdStr = ""

        if player[1] then
            zoneIdStr = getlocal("serverWarLocal_server", {player[1]})
        end

        local itemBg = G_addScale9Sp(cell, ccp(tvWidth * 0.5, cellHeight), "ac_lhljPVP_listBg.png", CCRect(8, 8, 2, 2), CCSizeMake(tvWidth - 34, cellHeight - 7), {anchorCcp = Anchor.UpperCenter})
        -- 头像、名字、区服、排名
        local photoW = 95
        local headPic, headFramePic = player[4] or headCfg.default, player[5] or headFrameCfg.default
        local params = {}
        params.posX = 80 + photoW/2
        params.posY = G_getH(itemBg) * 0.5
        params.headWidth = photoW
        params.parent = itemBg
        params.pic = headPic
        params.border = headFramePic
        params.add = ""
        params.layerNum = self.layerNum
        local photoSp = G_addPhotoCommon(params, true, 1, function (...)
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end

            acLhljBoxVoApi:showPlayerDetail({uid = player[2], name = nameStr, pic = scoreNum, bpic = player[8], zoneIdStr=zoneIdStr}, self.layerNum + 1)
        end)

        local rankBg = G_addSp(itemBg, ccp(43, G_getH(itemBg) * 0.5), "ac_lhljPVP_rNumBg.png", {anchorCcp = Anchor.MiddleCenter})
        local rankStr = getlocal("dimensionalWar_out_of_rank")
        if rankNum and rankNum > 0 then
            rankStr = rankNum
        end
        local rankLb = G_addLb(rankBg, getCenterPoint(rankBg), rankStr, 20, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37,57,64)})

        local nameLbX = G_getPx(photoSp) + photoW/2 + 8

        local nameWidth, nameFontSize = 150, G_getLS(20, 18)
        local playerNameLb = G_addWrapLb(itemBg, ccp(nameLbX, G_getH(itemBg) - 38), nameStr, nameFontSize, nameWidth, {anchorCcp = Anchor.LowerLeft, kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, fColor = ccc3(37,57,64), bold=true})
        -- local zoneLb = G_addWrapLb(itemBg, ccp(nameLbX, G_getPy(playerNameLb)-2), zoneIdStr, nameFontSize, nameWidth, {anchorCcp = Anchor.UpperLeft, kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop, fColor=ccc3(59,72,77)})
        -- 战力
        if pNum and pNum > 0 then
            local powrIcon = G_addSp(itemBg, ccp(nameLbX, G_getPy(playerNameLb)-2), "ac_lhljPVP_power.png", {anchorCcp=ccp(0, 1)})
            G_addLb(powrIcon, ccp(G_getW(powrIcon)+5, G_getH(powrIcon)/2), pNum, nameFontSize-2,{anchorCcp = ccp(0,0.5), fColor=ccc3(51, 51, 51)})    
        end

        -- 玩家等级
        local l_bg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_info_f.png", {anchorCcp=ccp(1,0)})
        local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2), (player[8] or 0), 16,{anchorCcp = ccp(1,0.5)})
        
        -- 竞技积分
        local scoreSp = G_addSp(itemBg, ccp(nameLbX, 30), acLhljBoxVoApi:getPvpScorePic(), {anchorCcp = Anchor.MiddleLeft, scale=0.8})
        local scoreLb = G_addLb(itemBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true)+7, G_getPy(scoreSp)), scoreNum, 20, {anchorCcp = Anchor.MiddleLeft,fColor=ccc3(51, 51, 51)})

        local protectEndTime = player[11] or 0
        local btnX = G_getW(itemBg) - 90
        if protectEndTime > 0 and protectEndTime > base.serverTime then
            local protectLb = G_addLb(itemBg, ccp(0, 0), getlocal("city_info_protected_state"), G_getLS(18, 16), {anchorCcp = Anchor.MiddleCenter, fColor = ccc3(51, 51, 51)})
            local protectTimeLb = G_addLb(itemBg, ccp(0, 0), GetTimeStr(protectEndTime - base.serverTime), G_getLS(18, 16), {anchorCcp = Anchor.MiddleCenter, fColor = ccc3(200, 57, 74)})

            G_setP(protectLb, ccp(btnX, G_getH(itemBg) * 0.5 + G_getH(protectLb) * 0.5 + 5))
            G_setP(protectTimeLb, ccp(btnX, G_getH(itemBg) * 0.5 - G_getH(protectTimeLb) * 0.5 - 5))

            self.attackListRefreshTb[idx + 1] = {protectTimeLb = protectTimeLb}
        else
            --挑战
            local challengeBtn, challengeMenu = G_createBotton(itemBg, ccp(btnX, 40), {}, "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", function (...)

                local pnum = acLhljBoxVoApi:getPropNum(pkPropId)
                if pnum < pkPropCostNum then
                    G_showTipsDialog(getlocal("crazytank_material_notenough", {pvpCostProp.name}))
                    do return end
                end

                acLhljBoxVoApi:sockRequest("karena.battle", {bid = idx + 1}, function (data)

                    -- acLhljBoxVoApi:consumeRes(pkPropId, 1)
                
                    self:refreshArenaAttackListView(true)
                    self.hasAttack = true

                    data.btype = 4
                    local battleScene = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleScene")
                    battleScene:getInstance():init(data, self.layerNum + 1)

                    -- -- 战斗表现
                    -- data.btype = 2
                    -- local battleScene = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleScene")
                    -- battleScene:getInstance():init(data, self.layerNum + 1)
                end)

            end, 0.8, -(self.layerNum - 1) * 20 - 3, nil, nil, ccp(0.5, 0.5))

            if not self.chabtn then
                self.chabtn = challengeBtn
            end

            local pkPropSp = G_addSp(itemBg, ccp(0, 0), pvpCostProp.pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
            local pkTextLb = G_addLb(itemBg, ccp(0, 0), getlocal("challenge"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleLeft, bold=true, fColor = ccc3(37,57,64)})
            local sw = G_getW(pkPropSp, true) + G_getW(pkTextLb) + 10
            G_setP(pkPropSp, ccp(G_getPx(challengeMenu) - 49, G_getPy(challengeMenu)))
            G_setP(pkTextLb, ccp(G_getPx(pkPropSp) + G_getW(pkPropSp, true)/2 + 22, G_getPy(pkPropSp)))

            local rnum = #pvpreward
            local iconY = 90
            if rnum == 1 then
                local v = pvpreward[1]
                local rewardSp = G_addSp(itemBg, ccp(0, 0), v.pic, {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
                local rewardLb = G_addLb(itemBg, ccp(0, 0), v.num, 20, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(37,57,64)})
                local realWidth = G_getW(rewardSp, true) + G_getW(rewardLb)
                G_setP(rewardSp, ccp(G_getPx(challengeMenu) - realWidth * 0.5, iconY))
                G_setP(rewardLb, ccp(G_getPx(rewardSp) + G_getW(rewardSp, true), G_getPy(rewardSp)))
            else
                local iconBeginX = G_getW(itemBg)-60
                for k, v in pairs(pvpreward) do
                    local rewardSp = G_addSp(itemBg, ccp(iconBeginX - (k-1)*90, iconY), v.pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
                    local rewardLb = G_addLb(itemBg, ccp(G_getPx(rewardSp) + G_getW(rewardSp, true)/2, G_getPy(rewardSp)), v.num, 20, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(37,57,64)})
                end    
            end
        end
    end)
    self.attackListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.attackListTv:setPosition(ccp((bgW - tvWidth) * 0.5, tvY))
    self.attackListTv:setMaxDisToBottomOrTop(80)
    self.panelBg:addChild(self.attackListTv, 2)

    --刷新
    local btnY = 85
    self.refreshBtn, self.refreshMenu = G_createBotton(self.panelBg, ccp(bgW * 0.5, btnY), {getlocal("dailyTaskFlush"), G_getLS(22, 18),ccc3(0,0,0)}, "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", "ac_lhlj_btn_blue.png", function (...)

        local savedata = acLhljBoxVoApi:getSaveData()
        if savedata.refreshArena_et ~= nil and type(savedata.refreshArena_et) == "number" then
            savedata.refreshArena_et = savedata.refreshArena_et
        end
        local refresh_et = savedata.refreshArena_et or 0
        if refresh_et > base.serverTime then
            do return end
        end

        local ownNum = acLhljBoxVoApi:getResourceNum(refreshCostPropId)
        if refreshCostPropNum > ownNum then
            G_showTipsDialog(getlocal("crazytank_material_notenough", {refreshCostProp.name}))
            do return end
        end

        acLhljBoxVoApi:sockRequest("karena.getlist", {refresh = true}, function (...)

            savedata.refreshArena_et = base.serverTime + self.cfg.newRefreshCD
            acLhljBoxVoApi:setSaveData(savedata)
            self.refreshArena_et = savedata.refreshArena_et

            acLhljBoxVoApi:consumeRes(refreshCostPropId, refreshCostPropNum)

            self:refreshArenaAttackListView(true)

        end)

    end, 1, -(self.layerNum - 1) * 20 - 5, nil, nil, ccp(0.5, 0.5))

    --刷新消耗
    self.refreshCostSp = G_addSp(self.panelBg, ccp(0, 0), "IconGold.png", {anchorCcp = Anchor.MiddleLeft})
    self.refreshCostLb = G_addLb(self.panelBg, ccp(0, 0), refreshCostPropNum, 20, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(37, 57, 64), bold=true})

    self.refreshLeftTimeBg = G_addScale9Sp(self.panelBg, ccp(bgW * 0.5, 29), "ac_lhljPVP_timeBg.png", CCRect(27, 7, 2, 2), CCSizeMake(213, 36), {anchorCcp = Anchor.MiddleCenter})
    self.refreshLeftTimeLb = G_addLb(self.refreshLeftTimeBg, getCenterPoint(self.refreshLeftTimeBg), "", 20, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37, 57, 64)})

    --被挑战日志
    local function refreshCallFunc()
        self:refreshArenaAttackListView()
    end
    local beAttackedLogBtn = G_addSp(self.panelBg, ccp(50, btnY), "ac_lhljPVP_log.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
        acLhljBoxVoApi:showArenaLogSD(self.layerNum+1, refreshCallFunc)
    end, touchNum = 4, layerNum = self.layerNum})

    G_addWrapLb(self.panelBg, ccp(G_getPx(beAttackedLogBtn)+G_getW(beAttackedLogBtn)/2 + 2, btnY), getlocal("crazytank_log"), G_getLS(18, 16), 80, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter, fColor=ccc3(37, 57, 64)})

    self:refreshArenaAttackListView()

    -- self.arenaAttackListDialogRefreshListener = function (event, data)
    --     if data.reward and data.reward.type == "lhlj" and (data.reward.key == pkPropId) then
    --         local pnum = acLhljBoxVoApi:getPropNum(data.reward.key)
    --         if self.pkPropNumLb and tolua.cast(self.pkPropNumLb, "CCLabelTTF") then
    --             self.pkPropNumLb:setString(pnum)
    --         end
    --     end
    -- end
    -- eventDispatcher:addEventListener("lhljBox.shopbuy", self.arenaAttackListDialogRefreshListener)

end

function acLhljBoxArenaAttackListSD:refreshArenaAttackListView(isRefreshTv)
    local refreshCostProp = FormatItem(self.cfg.dfRefreshcost)[1]
    local costId, costNum = refreshCostProp.key, refreshCostProp.num

    local ownNum = acLhljBoxVoApi:getResourceNum(costId)
    self.refreshCostLb:setString(costNum)
    local sw = G_getW(self.refreshCostSp, true) + G_getW(self.refreshCostLb)
    G_setP(self.refreshCostSp, ccp(G_getPx(self.refreshMenu) - sw * 0.5, G_getPy(self.refreshMenu) + 50))
    G_setP(self.refreshCostLb, ccp(G_getPx(self.refreshCostSp) + G_getW(self.refreshCostSp, true), G_getPy(self.refreshCostSp)))
    if ownNum < costNum then
        self.refreshCostLb:setColor(G_ColorRed)
    else
        self.refreshCostLb:setColor(ccc3(37, 57, 64))
    end

    local savedata = acLhljBoxVoApi:getSaveData()
    if savedata.refreshArena_et ~= nil and type(savedata.refreshArena_et) == "number" then
        savedata.refreshArena_et = savedata.refreshArena_et
    end
    local refresh_et = savedata.refreshArena_et or 0
    if refresh_et > base.serverTime then
        self.refreshLeftTimeBg:setVisible(true)
        self.refreshLeftTimeLb:setString(GetTimeStrForFleetSlot(refresh_et - base.serverTime))
        self.refreshBtn:setEnabled(false)
    else
        self.refreshLeftTimeBg:setVisible(false)
        self.refreshBtn:setEnabled(true)
    end
    self.refreshArena_et = refresh_et

    local pkPropId = FormatItem(self.cfg.dfpvpcost)[1].key

    local pnum = acLhljBoxVoApi:getPropNum(pkPropId)
    self.pkPropNumLb:setString(pnum)

    self.attackList = acLhljBoxVoApi:getArenaAttackList()
    self.attackNum = #self.attackList

    if self.attackNum > 0 then
        self.playerEmptyLb:setVisible(false)
    else
        self.playerEmptyLb:setVisible(true)
    end

    if isRefreshTv then
        self.attackListRefreshTb = {}

        if not G_isTableviewNull(self.attackListTv) then
            self.attackListTv:reloadData()
        end
    end
end

function acLhljBoxArenaAttackListSD:tick()
    if self.refreshArena_et and self.refreshArena_et > base.serverTime then
        self.refreshLeftTimeBg:setVisible(true)
        self.refreshLeftTimeLb:setString(GetTimeStrForFleetSlot(self.refreshArena_et - base.serverTime))
        self.refreshBtn:setEnabled(false)
    else
        self.refreshLeftTimeBg:setVisible(false)
        self.refreshBtn:setEnabled(true)
    end
    if self.attackList and next(self.attackList) and self.attackListRefreshTb and next(self.attackListRefreshTb) then
        local flag = false
        for k, v in pairs(self.attackList) do
            if self.attackListRefreshTb[k] and self.attackListRefreshTb[k].protectTimeLb then
                local protectEndTime = v[11] or 0
                if protectEndTime > 0 and protectEndTime >= base.serverTime then
                    local protectTimeLb = tolua.cast(self.attackListRefreshTb[k].protectTimeLb, "CCLabelTTF")
                    if protectTimeLb then
                        protectTimeLb:setString(GetTimeStr(protectEndTime - base.serverTime))
                    end
                else
                    flag = true
                end
            end
        end
        if flag then
            self:refreshArenaAttackListView(true)
        end
    end
end
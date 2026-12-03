
-- 联合利剑 竞技场挑战记录弹板
acLhljBoxArenaLogSD=newSmallDialog:new()

function acLhljBoxArenaLogSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

	return nc
end

function acLhljBoxArenaLogSD:disposeOther()
    if self.callback then
        self.callback()
    end
    G_rj("public/acLhlj/PVP/ac_lhlj_pvpSelectBg.png")
end

function acLhljBoxArenaLogSD:initOtherParams(params)
    if params.rankType then
        self.rankType = params.rankType
    end
    if params.callBack then
        self.callback = params.callBack
    end
end

function acLhljBoxArenaLogSD:initContent()
    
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
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("crazytank_log"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
   
    -- 奖励展示部分
    self.cfg = acLhljBoxVoApi:getCfg()

    local pvpCostProp = FormatItem(self.cfg.dfpvpcost)[1]
    local pkPropId, pkPropCostNum = pvpCostProp.key, pvpCostProp.num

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
    local pnum = acLhljBoxVoApi:getPropNum(pkPropId)
    self.pkPropNumLb:setString(pnum)
    -- i
    -- local infoBtn = G_addInfoBtn(self.panelBg, self.layerNum, ccp(bgW-35, pkPropBg:getPositionY()), 2, "crazytank_arenalog_rule",{childNum=3,touchNum=5, scale=0.8, anchorCcp=ccp(0.5,0.5),paramTb={{},{}}})
    -- 记录
    local tvY = 25
    local tvWidth, tvHeight, cellHeight = bgW, bgH - tvY - 100, 125
    self.beAttackedList = acLhljBoxVoApi:getArenaBeAttackedLog()
    self.attackNum = #self.beAttackedList

    self.beAttackedEmptyLb = G_addWrapLb(self.panelBg, ccp(bgW * 0.5, tvY + tvHeight * 0.5), getlocal("crazytank_beattacknull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = ccc3(144,149,151), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    self.beAttackedEmptyLb:setVisible(self.attackNum <= 0)

    local uid = tostring(playerVoApi:getUid()) 
    self.beAttackedListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), self.attackNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local player = self.beAttackedList[idx + 1]

        local isRevengeSuccess = player[12] --复仇成功的标识
        local zoneIdStr = ""
        if player[1] then
            zoneIdStr = getlocal("serverWarLocal_server", {player[1]})
        end

        local itemBg = G_addScale9Sp(cell, ccp(tvWidth * 0.5, cellHeight), "ac_lhljPVP_listBg.png", CCRect(8, 8, 2, 2), CCSizeMake(tvWidth - 35, cellHeight - 3), {anchorCcp = Anchor.UpperCenter})

        -- 头像、名字、区服、等级、排名
        local photoW = 95
        local headPic, headFramePic = player[4] or headCfg.default, player[5] or headFrameCfg.default
        local rankNum = player[13]

        local params = {}
        params.posX = 75 + photoW/2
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

            acLhljBoxVoApi:showPlayerDetail({uid = player[2], name = player[3], pic = player[4], bpic = player[5], zoneIdStr=zoneIdStr}, self.layerNum + 1)
        end)

        local rankBg = G_addSp(itemBg, ccp(39, G_getH(itemBg) * 0.5), "ac_lhljPVP_rNumBg.png", {anchorCcp = Anchor.MiddleCenter})
        local rankStr = getlocal("dimensionalWar_out_of_rank")
        if rankNum and rankNum > 0 then
            rankStr = rankNum
        end
        local rankLb = G_addLb(rankBg, getCenterPoint(rankBg), rankStr, 20, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37,57,64)})

        local nameLbX = G_getPx(photoSp) + photoW/2 + 5

        local nameStr = player[3]
        local nameWidth, nameFontSize = 150, G_getLS(20, 18)
        local playerNameLb = G_addWrapLb(itemBg, ccp(nameLbX, G_getH(itemBg) - 38), player[3], nameFontSize, nameWidth, {anchorCcp = Anchor.LowerLeft, kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, fColor=ccc3(62, 146, 182)})
        -- local zoneLb = G_addWrapLb(itemBg, ccp(nameLbX, G_getPy(playerNameLb)-2), zoneIdStr, nameFontSize, nameWidth, {anchorCcp = Anchor.UpperLeft, kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop, fColor=ccc3(59,72,77)})
        -- 战力
        local powrIcon = G_addSp(itemBg, ccp(nameLbX, G_getPy(playerNameLb)-2), "ac_lhljPVP_power.png", {anchorCcp=ccp(0, 1)})
        local pNum = player[12] or 0
        G_addLb(powrIcon, ccp(G_getW(powrIcon)+5, G_getH(powrIcon)/2), pNum, nameFontSize-2,{anchorCcp = ccp(0,0.5), fColor=ccc3(51, 51, 51)})
        
        -- 玩家等级
        local l_bg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_info_f.png", {anchorCcp=ccp(1,0)})
        local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2), (player[8] or 0), 16,{anchorCcp = ccp(1,0.5)})
        
        -- 战斗结果标识
        local isWin, score, battleTs = false, player[7] or 0, player[11] or 0
        if (player[10] == 1) then
            isWin = false
        else
            isWin = true
        end
        local statusStr, statusColor = "", G_ColorRed
        if isWin then
            statusStr = getlocal("fight_content_result_win")
            statusColor = ccc3(52, 167, 73)
        else
            statusStr = getlocal("fight_content_result_defeat")
            statusColor = ccc3(200, 57, 74)
        end

        local pkstatusLb = G_addLb(itemBg, ccp(G_getLS(370, 350), G_getH(itemBg)-30), statusStr, 20, {anchorCcp = Anchor.MiddleLeft, fColor = statusColor})

        local scoreSp = G_addSp(itemBg, ccp(G_getPx(pkstatusLb) + G_getW(pkstatusLb) + 20, G_getPy(pkstatusLb)), acLhljBoxVoApi:getPvpScorePic(), {anchorCcp = Anchor.MiddleLeft})
        local scoreLb = G_addLb(itemBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true) + 7, G_getPy(scoreSp)), score, 20, {anchorCcp = Anchor.MiddleLeft, fColor = statusColor})

        if not isWin and isRevengeSuccess ~= 1 then
            --复仇
            local btnX = G_getW(itemBg) - 90
            local revengeBtn, revengeMenu = G_createBotton(itemBg, ccp(btnX, 37), {}, "ac_lhlj_btn_red.png", "ac_lhlj_btn_red.png", "ac_lhlj_btn_red.png", function (...)

                local pnum = acLhljBoxVoApi:getPropNum(pkPropId)
                if pnum < pkPropCostNum then
                    G_showTipsDialog(getlocal("crazytank_material_notenough", {pvpCostProp.name}))
                    do return end
                end

                acLhljBoxVoApi:sockRequest("karena.battle", {bid = idx + 1, taruid = player[2]}, function (data)

                    -- acLhljBoxVoApi:consumeRes(pkPropId, 1)

                    self:refreshBeAttackedLogView()

                    -- 战斗表现
                    data.btype = 4
                    local battleScene = G_requireLua("game/scene/gamedialog/acLhljBox/battle/lhljBoxBattleScene")
                    battleScene:getInstance():init(data, self.layerNum + 1)

                end)

            end, 0.8, -(self.layerNum - 1) * 20 - 3, nil, nil, ccp(0.5, 0.5))

            local pkPropSp = G_addSp(itemBg, ccp(0, 0), pvpCostProp.pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
            local pkTextLb = G_addLb(itemBg, ccp(0, 0), getlocal("crazytank_revenge"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleLeft, bold=true, fColor = ccc3(37,57,64)})
            local sw = G_getW(pkPropSp, true) + G_getW(pkTextLb) + 10
            G_setP(pkPropSp, ccp(G_getPx(revengeMenu) - 49, G_getPy(revengeMenu)))
            G_setP(pkTextLb, ccp(G_getPx(pkPropSp) + G_getW(pkPropSp, true)/2 + 22, G_getPy(pkPropSp)))
        end

        --发生挑战的时间
        local beAttackedTimeLb = G_addLb(itemBg, ccp(nameLbX, 25), getlocal("crazytank_beattacked_time", {GetTimeStr(base.serverTime - battleTs)}), 16, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(200, 57, 74)})

    end)
    self.beAttackedListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.beAttackedListTv:setPosition(ccp((bgW - tvWidth) * 0.5, tvY))
    self.beAttackedListTv:setMaxDisToBottomOrTop(80)
    self.panelBg:addChild(self.beAttackedListTv, 2)

end

function acLhljBoxArenaLogSD:refreshBeAttackedLogView()
    local pvpCostProp = FormatItem(self.cfg.dfpvpcost)[1]
    local pkPropId, pkPropCostNum = pvpCostProp.key, pvpCostProp.num

    local pnum = acLhljBoxVoApi:getPropNum(pkPropId)
    self.pkPropNumLb:setString(pnum)

    self.beAttackedList = acLhljBoxVoApi:getArenaBeAttackedLog()
    self.attackNum = #self.beAttackedList

    self.beAttackedEmptyLb:setVisible(self.attackNum <= 0)

    if not G_isTableviewNull(self.beAttackedListTv) then
        self.beAttackedListTv:reloadData()
    end
end
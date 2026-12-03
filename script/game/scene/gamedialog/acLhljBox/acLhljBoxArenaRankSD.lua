
-- 联合利剑 竞技场排行榜弹板
acLhljBoxArenaRankSD=newSmallDialog:new()

function acLhljBoxArenaRankSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self

    G_ap("public/acLhlj/PVP/acLhljPVP")

	return nc
end

function acLhljBoxArenaRankSD:disposeOther()
    G_rp("public/acLhlj/PVP/acLhljPVP")

    G_rj("public/acLhlj/PVP/ac_lhlj_pvpRankBg.png")

    acLhljBoxVoApi:disconnectKuafuSocket()
    acLhljBoxVoApi:removeShowedDialog(self)

    if self.overDayEventListener then
        eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
        self.overDayEventListener = nil
    end

    if self.arenaRankListener then
        eventDispatcher:removeEventListener("lhljArena.rank.refresh", self.arenaRankListener)
        self.arenaRankListener = nil
    end

end

function acLhljBoxArenaRankSD:initOtherParams(params)

end

function acLhljBoxArenaRankSD:initContent()

    self.overDayEventListener = function()
        
    end
    if eventDispatcher:hasEventHandler("overADay", self.overDayEventListener) == false then
        eventDispatcher:addEventListener("overADay", self.overDayEventListener)
    end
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
    local bg = G_addSp_noPlist(self.bgLayer, "public/acLhlj/PVP/ac_lhlj_pvpRankBg.png", ccp(G_SW /2,G_SH/2), {anchorCcp=ccp(0.5,0.5)})
    local bgW, bgH = G_getW(bg), G_getH(bg)
    self.bgW = bgW
    self.bgH = bgH
    self.panelBg = bg

    -- 标题、关闭按钮
    local titleBg = G_addScale9Sp(bg, ccp(bgW/2+2,G_getH(bg) + 22), "ac_lhlj_detail_tbg.png", CCRect(110, 20, 2, 2), CCSizeMake(570, 40), {anchorCcp=ccp(0.5, 1)})
    local tlb = G_addWrapLb(titleBg,getCenterPoint(titleBg),getlocal("mainUI_btn_name_jsyx"),G_getLS(22,20),G_getW(titleBg), {fColor = ccc3(37,57,64),anchorCcp=ccp(0.5,0.5), lbType="center"})

    local closeFunc = function()
        self:close()
    end

    G_addSp(titleBg,ccp(G_getW(titleBg) - 14,G_getH(titleBg) - 4),"ac_lhlj_close1.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,1)})
    self.rankList = acLhljBoxVoApi:getArenaRankList()

    -- 排行展示
    self:getTopThreeTroops()
    local rankTitleBg = G_addScale9Sp(bg, ccp(bgW/2, bgH-530), "ac_lhljPVP_rankTitle.png", CCRect(40, 18, 1, 1), CCSizeMake(524, 37), {anchorCcp = ccp(0.5, 1)})
    local titlePosX = {43, 218, 443}
    local titleY = 19
    local titleStr = {getlocal("alliance_scene_rank"), getlocal("heroTrial_help_title1"), getlocal("serverwar_point")}
    for k, v in pairs(titleStr) do
        G_addLb(rankTitleBg, ccp(titlePosX[k], titleY), v, 18, {anchorCcp = ccp(0.5, 0.5), fColor=ccc3(144, 149, 151)})
    end

    local tvY = 207
    local cellHeight = 71
    local tvWidth = self.bgW
    local tvHeight = rankTitleBg:getPositionY()-G_getH(rankTitleBg)-3-tvY
    self.cellNum = math.max(0, #self.rankList-3)

    self.rankEmptyLb = G_addWrapLb(bg, ccp(self.bgW/2, tvY+tvHeight*0.5), getlocal("crazytank_ranknull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGray2, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    self.rankEmptyLb:setVisible(self.cellNum <= 0)

    local nameFontSize, nameWidth = G_getLS(20, 18), 180
    local uid = tostring(playerVoApi:getUid()) 
    self.rankTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), function (...) return self.cellNum end, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)
        local rankIdx = idx + 1 + 3
        local player = self.rankList[rankIdx]

        local itemBg = G_addScale9Sp(cell,  ccp(tvWidth * 0.5, cellHeight), "ac_lhlj_black_sc9.png", CCRect(5, 5, 2, 2), CCSizeMake(tvWidth-50, cellHeight-7), {anchorCcp = Anchor.UpperCenter})
        local rankBg = G_addSp(itemBg, ccp(43, G_getH(itemBg) * 0.5), "ac_lhljPVP_rNumBg.png", {anchorCcp = Anchor.MiddleCenter})
        local rankLb = G_addLb(rankBg, getCenterPoint(rankBg), rankIdx, 20, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37,57,64)})

        
        -- 服务器
        local zoneIdStr = ""
        if player[1] then
            zoneIdStr = getlocal("serverWarLocal_server", {player[1]})
        end
        
        -- local zoneNameLb = G_addWrapLb(itemBg, ccp(nameLbX, playerNameLb:getPositionY() - G_getH(playerNameLb) - 4), zoneIdStr, G_getLS(18, 16), nameWidth, {anchorCcp = Anchor.UpperLeft, fColor=ccc3(37, 57, 64), hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})
        
        local headPic, headFramePic = player[4] or headCfg.default, player[5] or headFrameCfg.default
        -- 头像
        local params = {}
        params.posX = 130
        params.posY = G_getH(itemBg) * 0.5
        params.headWidth = 60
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

            acLhljBoxVoApi:showPlayerDetail({uid = player[2], name = player[3], pic = player[4], bpic = player[5], zoneIdStr = zoneIdStr}, self.layerNum + 1)

        end)

        -- 玩家等级
        local l_bg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_info_f.png", {anchorCcp=ccp(1,0)})
        local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2), (player[8] or 0), 16,{anchorCcp = ccp(1,0.5)})
        
        -- 名字
        local nameLbX = 180
        local nameStr = player[3]
        local nfsize = nameFontSize            
        local tempNameLb = GetTTFLabel(nameStr, nameFontSize)
        if G_getW(tempNameLb) > nameWidth then
            nfsize = nfsize - 2
        end
        local playerNameLb = G_addWrapLb(itemBg, ccp(nameLbX, G_getH(itemBg)-12), nameStr, nfsize, nameWidth, {anchorCcp = Anchor.UpperLeft, fColor=ccc3(37, 57, 64), bold = true, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})
        -- 战力
        local powrIcon = G_addSp(itemBg, ccp(nameLbX, G_getPy(playerNameLb)-G_getH(playerNameLb)-2), "ac_lhljPVP_power.png", {anchorCcp=ccp(0, 1)})
        local pNum = player[11] or 0
        G_addLb(powrIcon, ccp(G_getW(powrIcon)+5, G_getH(powrIcon)/2), pNum, nameFontSize-2,{anchorCcp = ccp(0,0.5), fColor=ccc3(51, 51, 51)})
        
        -- 积分
        local scoreSp = G_addSp(itemBg, ccp(G_getW(itemBg) - 130, G_getH(itemBg) * 0.5), acLhljBoxVoApi:getPvpScorePic(), {anchorCcp = Anchor.MiddleCenter})
        local scoreLb = G_addLb(itemBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true) * 0.5 + 7, G_getPy(scoreSp)), player[7], 20, {anchorCcp = Anchor.MiddleLeft,fColor=ccc3(37, 57, 64), bold=true})
    end)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 5)
    self.rankTv:setPosition(ccp(0, tvY))
    self.rankTv:setMaxDisToBottomOrTop(80)
    bg:addChild(self.rankTv, 2)

    -- 自己的排行信息
    self.myRankBg = G_addSp(bg,ccp(bgW/2, 155),"ac_lhljPVP_myRank.png",{anchorCcp=ccp(0.5,0.5), childNum=1, noTouch=true})
    self:addSelfRank()

    -- 挑战按钮
    local btnY = 70
    local function challengeFunc()
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        -- 领奖期
        if acLhljBoxVoApi:checkIsRewardTime(true) == true then
            do return end
        end

        -- 挑战列表弹板
        acLhljBoxVoApi:showPvpBattleListSD(self.layerNum+1)
        self:close()
    end
    local btnStr = getlocal("alliance_challenge_fight")
    local btnPic = "ac_lhlj_btn_blue.png"
    local btnChallenge = G_addBtn(self.panelBg, self.layerNum, ccp(self.bgW/2, btnY), btnStr, btnPic, btnPic, challengeFunc, {anchorCcp=ccp(0.5, 0.5), childNum=2, touchNum=4, scale=0.9, fsize=G_getLS(20, 18)/0.9, lbTag=111})
    local btnLb = tolua.cast(btnChallenge:getChildByTag(111),"CCLabelTTF")
    if btnLb then
        btnLb:setColor(ccc3(51, 51, 51))
    end

    -- 排行奖励按钮
    self:initRewardPanel()

    -- 排行数据刷新监听
    self.arenaRankListener = function (event, data)
        local myrank, weekrank, dayrank = acLhljBoxVoApi:getMyRankInfo()
        if myrank <= 50 then
            acLhljBoxVoApi:sockRequest("karena.get", {page = 1}, function (...)

                self:refreshArenaRankView()

            end)
        else
            self:refreshArenaRankView()    
        end

    end
    eventDispatcher:addEventListener("lhljArena.rank.refresh", self.arenaRankListener)  
end

function acLhljBoxArenaRankSD:initRewardPanel()
    if self.rankrewardPanel then
        self.rankrewardPanel:removeFromParentAndCleanup(true)
        self.rankrewardPanel = nil
    end
    self.rankrewardPanel = G_addNode(self.panelBg, ccp(self.bgW * 0.5, self.bgH - 490), {anchorCcp = Anchor.MiddleCenter, size = CCSizeMake(self.bgW, 40)})

    local myrank, weekrank, dayrank = acLhljBoxVoApi:getMyRankInfo()

    local function refreshUI() -- 刷新红点
        self:initRewardPanel()
    end

    local function bgTouch(a, b, tag)
        if G_checkClickEnable() == false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        if (tag == 2 and weekrank > 0) or (tag == 1 and dayrank > 0) then
            acLhljBoxVoApi:showRankRewardGetSD(tag, self.layerNum+1, refreshUI)
        else
            acLhljBoxVoApi:showRankRewardSD(tag, self.layerNum+1)
        end
    end
    -- 周奖励
    local weekrBg = G_addSp(self.rankrewardPanel, ccp(self.bgW * 0.5 - 25, G_getH(self.rankrewardPanel) * 0.5), "ac_lhljPVP_timeBg.png", {anchorCcp = Anchor.MiddleRight, callFun=bgTouch, layerNum=self.layerNum, touchNum=5, tag=2})
    local weekrankRewardLb = G_addWrapLb(weekrBg, ccp(G_getW(weekrBg)/2, G_getH(weekrBg) * 0.5), getlocal("ac_lhlj_arena_totalRank"), G_getLS(18, 16), 140, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor=ccc3(37, 57, 64), bold=true})
    G_addSp(weekrBg,ccp(G_getW(weekrBg)-13, G_getH(weekrBg)/2), weekrank > 0 and "ac_lhljPVP_box.png" or "ac_lhljPVP_arrow.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})

    -- 日奖励
    local dailyrBg = G_addSp(self.rankrewardPanel, ccp(self.bgW * 0.5 + 25, G_getH(self.rankrewardPanel) * 0.5), "ac_lhljPVP_timeBg.png", {anchorCcp = Anchor.MiddleLeft, callFun=bgTouch, layerNum=self.layerNum, touchNum=5, tag=1})
    local dailyrankRewardLb = G_addWrapLb(dailyrBg, ccp(G_getW(dailyrBg)/2, G_getH(dailyrBg) * 0.5), getlocal("ac_lhlj_arena_dayRank"), G_getLS(18, 16), 140, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor=ccc3(37, 57, 64), bold=true})
    G_addSp(dailyrBg,ccp(G_getW(dailyrBg)-13, G_getH(dailyrBg)/2),dayrank > 0 and "ac_lhljPVP_box.png" or "ac_lhljPVP_arrow.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})

end


function acLhljBoxArenaRankSD:addSelfRank()
    local rankBgW, rankBgH = G_getW(self.myRankBg), G_getH(self.myRankBg)
    local vo = acLhljBoxVoApi:getVo()
    local nameFontSize, nameWidth = G_getLS(20, 18), 180
    local myrank, weekrank, dayrank = acLhljBoxVoApi:getMyRankInfo()
    local rankStr = getlocal("dimensionalWar_out_of_rank")
    if myrank > 0 then
        rankStr = myrank
    end
    -- 排名
    local rankDescLb = G_addLb(self.myRankBg, ccp(11, rankBgH-10), getlocal("shanBattle_myRank", {""}), 18, {anchorCcp = Anchor.UpperLeft, bold=true,fColor=ccc3(144, 149, 151)})
    local myrankLb = G_addLb(self.myRankBg, ccp(25, rankDescLb:getPositionY()-G_getH(rankDescLb)-3), rankStr, 20, {anchorCcp = Anchor.UpperLeft, bold=true,fColor=ccc3(37, 57, 64)})

    -- 头像
    local pic2 = playerVoApi:getPicOther() or {} -- 自己的头像框、挂件信息
    local params = {}
    params.posX = 130
    params.posY = G_getH(self.myRankBg) * 0.5
    params.headWidth = 60
    params.parent = self.myRankBg
    params.pic = playerVoApi:getPic()
    params.border = pic2[1] or ""
    params.add = pic2[2] or ""
    local headBg ,photoSp = G_addPhotoCommon(params,true,1)

    -- 玩家等级
    local l_bg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_info_f.png", {anchorCcp=ccp(1,0)})
    local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2), vo.level, 16,{anchorCcp = ccp(1,0.5)})
    
    -- 名字
    local nameLbX = 180
    local nameStr = playerVoApi:getPlayerName()
    local nfsize = nameFontSize            
    local tempNameLb = GetTTFLabel(nameStr, nameFontSize)
    if G_getW(tempNameLb) > nameWidth then
        nfsize = nfsize - 2
    end
    local playerNameLb = G_addWrapLb(self.myRankBg, ccp(nameLbX, G_getH(self.myRankBg)-12), nameStr, nfsize, nameWidth, {anchorCcp = Anchor.UpperLeft, fColor=ccc3(37, 57, 64), bold = true, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentTop})
    -- 战力
    local powrIcon = G_addSp(self.myRankBg, ccp(nameLbX, G_getPy(playerNameLb)-G_getH(playerNameLb)-2), "ac_lhljPVP_power.png", {anchorCcp=ccp(0, 1)})
    local pNum = acLhljBoxVoApi:getPower()
    G_addLb(powrIcon, ccp(G_getW(powrIcon)+5, G_getH(powrIcon)/2), pNum, nameFontSize-2,{anchorCcp = ccp(0,0.5), fColor=ccc3(51, 51, 51)})
        
    -- 积分
    local scoreSp = G_addSp(self.myRankBg, ccp(rankBgW - 130, rankBgH * 0.5), acLhljBoxVoApi:getPvpScorePic(), {anchorCcp = Anchor.MiddleCenter})
    local scoreLb = G_addLb(self.myRankBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true) * 0.5 + 7, G_getPy(scoreSp)), acLhljBoxVoApi:getMyPoint(), 20, {anchorCcp = Anchor.MiddleLeft,fColor=ccc3(37, 57, 64), bold=true})

    self.myrankLb = myrankLb
    self.myscoreLb = scoreLb
end

function acLhljBoxArenaRankSD:refreshTopThree()
    if self.topNode and G_isNull(self.topNode) == false then
        self.topNode:removeAllChildrenWithCleanup(true)
        self.topNode = nil
    end

    local nodeH = 450
    self.topNode = CCNode:create()
    self.topNode:setAnchorPoint(ccp(0, 0))
    self.topNode:setPosition(ccp(0, self.bgH - nodeH))
    self.topNode:setContentSize(CCSizeMake(self.bgW, nodeH))
    self.panelBg:addChild(self.topNode, 2)

    local bgXTb = {self.bgW/2, self.bgW/2-178, self.bgW/2+178}
    local nameY = {134, 113, 103}

    for i = 1, 3, 1 do
        local rankBg = G_addSp(self.topNode, ccp(bgXTb[i], 0), "ac_lhljPVP_rank"..i..".png", {anchorCcp = Anchor.LowerCenter})
        local troopsPos = {
            {ccp(73, G_getH(rankBg)-169),ccp(32, G_getH(rankBg)-157), ccp(50, G_getH(rankBg)-113), ccp(130, G_getH(rankBg)-164), ccp(155, G_getH(rankBg)-129), ccp(102, G_getH(rankBg)-94), ccp(112, G_getH(rankBg)-117)},
            {ccp(73, G_getH(rankBg)-162),ccp(32, G_getH(rankBg)-150), ccp(50, G_getH(rankBg)-106), ccp(130, G_getH(rankBg)-157), ccp(145, G_getH(rankBg)-122), ccp(102, G_getH(rankBg)-87), ccp(112, G_getH(rankBg)-110)},
            {ccp(73, G_getH(rankBg)-157),ccp(32, G_getH(rankBg)-145), ccp(50, G_getH(rankBg)-101), ccp(130, G_getH(rankBg)-162), ccp(146, G_getH(rankBg)-117), ccp(102, G_getH(rankBg)-82), ccp(112, G_getH(rankBg)-109)}
        }
        local nameLbX = G_getW(rankBg)/2
        local nameWidth = G_getW(rankBg)
        if self.rankList[i] then
            local player = self.rankList[i]
            local headPic, headFramePic = player[4] or headCfg.default, player[5] or headFrameCfg.default

            -- 部队数据
            local troopsInfo
            for k, v in pairs(self.topThreeTroopsInfo) do
                if G_checkIsSameNumber(v.uid, player[2]) == true then
                    troopsInfo = v.lhljBox.lhljBox.used
                    do break end
                end
            end
            if troopsInfo and next(troopsInfo) then
                for ii = 1, 6, 1 do
                    if troopsInfo and troopsInfo["s"..ii] and troopsInfo["s"..ii][1] then
                        local shipPic = acLhljBoxVoApi:getShipPic(troopsInfo["s"..ii][1])
                        G_addSp(rankBg, ccp(troopsPos[i][ii].x, troopsPos[i][ii].y), shipPic, {anchorCcp = Anchor.MiddleCenter, scale=0.4})
                    end
                end
                if troopsInfo["ac"] and troopsInfo["ac"][1] then
                    local shipPic = acLhljBoxVoApi:getShipPic(troopsInfo["ac"][1])
                    G_addSp(rankBg, ccp(troopsPos[i][7].x, troopsPos[i][7].y), shipPic, {anchorCcp = Anchor.MiddleCenter, scale=0.5})
                end
            end

            -- 服务器
            local zoneIdStr = ""
            if player[1] then
                zoneIdStr = getlocal("serverWarLocal_server", {player[1]})
            end
            -- local zoneNameLb = G_addWrapLb(rankBg, ccp(nameLbX, playerNameLb:getPositionY() - 35), zoneIdStr, G_getLS(18, 16), nameWidth, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37, 57, 64), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop})

            -- 头像
            local params = {}
            params.posX = G_getW(rankBg)/2
            params.posY = nameY[i] + 55
            params.headWidth = 60
            params.parent = rankBg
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

                acLhljBoxVoApi:showPlayerDetail({uid = player[2], name = player[3], pic = player[4], bpic = player[5], zoneIdStr = zoneIdStr}, self.layerNum + 1)

            end)

            -- 玩家等级
            local l_bg = G_addSp(photoSp, ccp(G_getW(photoSp),0), "ac_lhlj_info_f.png", {anchorCcp=ccp(1,0)})
            local lv_lb = G_addLb(l_bg, ccp(G_getW(l_bg) -  5, G_getH(l_bg) / 2), (player[8] or 0), 16,{anchorCcp = ccp(1,0.5)})

            -- 名字
            local nameStr = player[3]
            local nameFontSize = G_getLS(20, 18)   
            local nfsize = nameFontSize      
            local tempNameLb = GetTTFLabel(nameStr, nameFontSize)
            if G_getW(tempNameLb) > nameWidth then
                nfsize = nfsize - 2
            end
            local playerNameLb = G_addWrapLb(rankBg, ccp(nameLbX, nameY[i]), nameStr, nfsize, nameWidth, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37, 57, 64), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

            -- 战力
            local powrIcon = G_addSp(rankBg, ccp(nameLbX-30, G_getPy(playerNameLb)-35), "ac_lhljPVP_power.png", {anchorCcp=ccp(0, 0.5)})
            local pNum = player[11] or 0
            G_addLb(powrIcon, ccp(G_getW(powrIcon)+5, G_getH(powrIcon)/2), pNum, G_getLS(18, 16),{anchorCcp = ccp(0,0.5), fColor=ccc3(51, 51, 51)})
            
            -- 积分
            local scoreSp = G_addSp(rankBg, ccp(nameLbX - 35, nameY[i] - 75), acLhljBoxVoApi:getPvpScorePic(), {anchorCcp = Anchor.MiddleCenter})
            local scoreLb = G_addLb(rankBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true) * 0.5 + 7, G_getPy(scoreSp)), player[7], 20, {anchorCcp = Anchor.MiddleLeft, fColor=ccc3(37, 57, 64), bold=true})
        else
            G_addWrapLb(rankBg, ccp(nameLbX, nameY[i]), getlocal("ladderRank_noRank"), G_getLS(18, 16), nameWidth, {anchorCcp = Anchor.MiddleCenter, fColor=ccc3(37, 57, 64), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
        end
    end

end

-- 刷新前三的部队数据
function acLhljBoxArenaRankSD:getTopThreeTroops()
    local uids = {}
    local function loadUI(data)
        if data then
            self.topThreeTroopsInfo = data.user or {}
        end

        self:refreshTopThree()
    end
    if #self.rankList > 0 then
        for i = 1, 3, 1 do
            if self.rankList[i] then
                table.insert(uids, self.rankList[i][2])
            end
        end
    end

    if SizeOfTable(uids) > 0 then
        acLhljBoxVoApi:connectKuafuSocket(function (...)
            acLhljBoxVoApi:kuafuSockRequest(uids, loadUI)
        end)
    else
        loadUI()
    end
end

function acLhljBoxArenaRankSD:refreshArenaRankView(isFixRecordpoint)
    self.rankList = acLhljBoxVoApi:getArenaRankList()
    self.cellNum = math.max(0, #self.rankList-3)

    self:getTopThreeTroops()

    self.rankEmptyLb:setVisible(self.cellNum <= 0)

    if not G_isTableviewNull(self.rankTv) then
        local recordPoint = self.rankTv:getRecordPoint()
        self.rankTv:reloadData()
        if isFixRecordpoint then
            self.rankTv:recoverToRecordPoint(recordPoint)
        end
    end

    local myrank, weekrank, dayrank = acLhljBoxVoApi:getMyRankInfo()
    local rankStr = getlocal("dimensionalWar_out_of_rank")
    if myrank > 0 then
        rankStr = myrank
    end
    if self.myrankLb and tolua.cast(self.myrankLb, "CCLabelTTF") then
        self.myrankLb:setString(rankStr)
    end
    if self.myscoreLb and tolua.cast(self.myscoreLb, "CCLabelTTF") then
        self.myscoreLb:setString(acLhljBoxVoApi:getMyPoint())
    end
end
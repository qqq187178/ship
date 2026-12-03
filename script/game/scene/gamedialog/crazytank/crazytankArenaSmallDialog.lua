--竞技场相关
local crazytankArenaSmallDialog = class("crazytankArenaSmallDialog", smallDialog:new())

function crazytankArenaSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankArenaSmallDialog:showArenaRankDialog(arenaType, layerNum)
    crazytankArenaSmallDialog:create():initArenaRankDialog(arenaType, layerNum)
end

function crazytankArenaSmallDialog:initArenaRankDialog(arenaType, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "arena_rank"
    self.arenaType = arenaType

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 870
    local tvWidth, tvHeight, cellHeight = 530, 365, 95

    local namefont, smallfont = G_getLS(22, 20), G_getLS(18, 16)
    local titleStr = self.arenaType == 1 and getlocal("crazytank_pvpcustom") or getlocal("crazytank_pvpadvance")

    self.bgSize = CCSizeMake(sd_w, sd_h)
    local titleCfg = {titleStr, nil, G_getLS(30, 25) }

    self.bgLayer, self.titleLb =G_CreateCrazytank_SmallDialog1(CCSizeMake(sd_w, sd_h), titleCfg, function()

        crazytankVoApi:disconnectKuafuSocket()
        self:close()

    end , self.layerNum, {addBlackBg = true,tvForbidCfg = { {sd_h - 290, sd_h - 290 - tvHeight }, 5}})
    
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)


    -- local infoBtn = G_addMenuInfo2(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

    --     local strTb, formatTb = {}, {}
    --     if self.arenaType == 1 then
    --         for k = 1, 4 do
    --             table.insert(strTb, getlocal(string.format("crazytank_arena_rule%d", k)))
    --         end    
    --     elseif self.arenaType == 2 then
    --         for k = 1, 5 do
    --             table.insert(strTb, getlocal(string.format("crazytank_karena_rule%d", k)))
    --         end
    --     end
        
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    -- end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 5})
    local tb = {paramTb = {}, anchorCcp = ccp(0.5, 0.5),childNum = 5,touchNum = 5}
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_getPx(self.titleLb) + G_getW(self.titleLb) + 23, G_getPy(self.titleLb)), 4, "crazytank_arena_rule",tb)

    local bannerSp = G_addSp_noPlist(self.bgLayer, string.format("public/crazytank/crazytank_arena_banner%d.png", self.arenaType), ccp(sd_w * 0.5, sd_h - 57), {anchorCcp = ccp(0.5, 1)})

    self.rankList = crazytankVoApi:getArenaRankList()
    self.rankNum = #self.rankList
    self.cellNum = self.rankNum
    self.pageId = math.floor(self.rankNum / 10)
    if self.rankNum > 0 and self.rankNum < 50 then
        self.cellNum = self.cellNum + 1
    end

    self.rankEmptyLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 274 - tvHeight * 0.5), getlocal("crazytank_ranknull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGray2, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    if self.rankNum > 0 then
        self.rankEmptyLb:setVisible(false)
    else
        self.rankEmptyLb:setVisible(true)
    end

    local nameFontSize, nameWidth = G_getLS(20, 18), 180
    local uid = tostring(playerVoApi:getUid()) 
    --首页排行列表
    self.rankTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), function (...) return self.cellNum end, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)
        local itemBg = nil

        local rankIdx = idx + 1
        if (self.rankNum ~= self.cellNum and rankIdx <= (self.cellNum - 1)) or (self.rankNum >= self.cellNum) then
            local player = self.rankList[rankIdx]

            local zoneIdStr = ""
            if self.arenaType == 2 then
                zoneIdStr = getlocal("crazytank_server", {player[1]})
            end

            if rankIdx <= 3 then
                itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), string.format("crazytank_rankcell_bg%d.png", rankIdx), {anchorCcp = Anchor.UpperCenter})
                G_addSp3(itemBg, ccp(50, G_getH(itemBg) * 0.5), string.format("acHczb_rank%d.png", rankIdx), {anchorCcp = Anchor.MiddleCenter})
            else
                itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_rankcell_bg4.png", {anchorCcp = Anchor.UpperCenter})
                local rankBg = G_addSp3(itemBg, ccp(50, G_getH(itemBg) * 0.5), "crazytank_new_rankbg.png", {anchorCcp = Anchor.MiddleCenter})
                local rankLb = G_addLb(rankBg, getCenterPoint(rankBg), (idx + 1), 20, {anchorCcp = Anchor.MiddleCenter})
            end

            -- local headPic, headFramePic = player[7] or headCfg.default, player[8] or headFrameCfg.default
            local militaryRank = 0
            if player[5] and type(player[5]) == "table" then
                militaryRank = player[5][2] or 0
            end

            if uid == tostring(player[2]) then --自己 修正下军衔
                militaryRank = crazytankVoApi:getMilitaryRank()
            end

            --头像
            local params = {}
            params.posX = 150
            params.posY = G_getH(itemBg) / 2
            params.headWidth = 65
            params.parent = itemBg
            params.pic = player[4]
            params.border = player[5]
            params.add = player[6]
            local headBg ,head = G_addPhotoCommon(params,true)

            --查看别人信息
            local arrowSp = G_addSp3(headBg, ccp(G_getH(headBg)/2,G_getH(headBg)/2), "unionDrill_picBg.png", {anchorCcp = Anchor.MiddleCenter,callFun = function () 
                
                if G_checkClickEnable() == false then
                    do return end
                else
                    base.setWaitTime = G_getCurDeviceMillTime()
                end

                crazytankVoApi:showPlayerDetail(2, {uid = player[2], name = player[3], pic = player[4], bpic = player[5]}, self.layerNum + 1)
            
            end,priority = -(self.layerNum - 1) * 20 - 4})
            arrowSp:setOpacity(0)


            -- local photoSp = crazytankVoApi:createPlayerHead(headPic, headFramePic, militaryRank, function (...)
            --     --PlayEffect(audioCfg.mouseClick)
            --     if G_checkClickEnable() == false then
            --         do return end
            --     else
            --         base.setWaitTime = G_getCurDeviceMillTime()
            --     end

            --     crazytankVoApi:showPlayerDetail(self.arenaType, {uid = player[1], name = player[4], pic = player[7], bpic = player[8]}, self.layerNum + 1)

            -- end)
            -- photoSpBg:setScale(65 / G_getW(photoSpBg))
            -- photoSpBg:setAnchorPoint(ccp(0.5, 0.5))
            -- photoSpBg:setPosition(ccp(150, G_getH(itemBg) * 0.5))
            -- photoSp:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
            -- itemBg:addChild(photoSp)

            local nameStr = player[3]
            local nfsize = nameFontSize            
            local tempNameLb = GetTTFLabel(nameStr, nameFontSize)
            if G_getW(tempNameLb) > nameWidth then
                nfsize = nfsize - 2
            end
            local playerNameLb = G_addWrapLb2(itemBg, ccp(218, G_getH(itemBg)/2), string.format("%s %s", nameStr, zoneIdStr), nfsize, nameWidth, {anchorCcp = Anchor.MiddleLeft, bold = true})

            local allianceNameBg = G_addSp3(itemBg, ccp(9999, 9999), "crazytank_juntuanbg.png", {anchorCcp = Anchor.MiddleLeft})

            local allianceNameStr = ""
            if player[10] and player[10] ~= "" then
                allianceNameStr = player[10]
            else
                allianceNameStr = getlocal("noAlliance")
            end
            local allianceNameLb = G_addWrapLb2(allianceNameBg, ccp(42, G_getH(allianceNameBg) - 17), allianceNameStr, G_getLS(18, 16), 90, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

            local scoreSp = G_addSp3(itemBg, ccp(G_getW(itemBg) - 105, G_getH(itemBg) * 0.5), "crazytank_cup.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})

            local scoreLb = G_addLb(itemBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true) * 0.5, G_getPy(scoreSp)), player[7], 20, {anchorCcp = Anchor.MiddleLeft})
        elseif self.cellNum > self.rankNum and rankIdx == (self.rankNum + 1) and self.arenaType == 1 then
            -- itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_rankcell_bg4.png", {anchorCcp = Anchor.UpperCenter})
            -- local magnifierSp = G_addSp3(itemBg, ccp(0, 0), "crazytank_magnifier.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
            -- local moreRankLb = G_addLb(itemBg, ccp(0, 0), getlocal("crazytank_morerank"), 20, {anchorCcp = Anchor.MiddleLeft, fColor = ccc3(255, 211, 93)})

            -- local underline = G_addSp3(moreRankLb, ccp(G_getW(moreRankLb) * 0.5, 0), "croodsline.png", {anchorCcp = Anchor.MiddleCenter, color = ccc3(255, 211, 93)})
            -- underline:setScaleX(G_getW(moreRankLb) / G_getW(underline))

            -- local sw = G_getW(magnifierSp, true) + G_getW(moreRankLb)
            -- G_setP(magnifierSp, ccp(tvWidth * 0.5 - sw * 0.5, G_getH(itemBg) * 0.5))
            -- G_setP(moreRankLb, ccp(G_getPx(magnifierSp) + G_getW(magnifierSp, true), G_getPy(magnifierSp)))

            -- G_addScale9Sp2(itemBg, ccp(tvWidth * 0.5, G_getPy(magnifierSp)), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(sw, 40), {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

            --     crazytankVoApi:sockRequest("arena.get", {page = self.pageId + 1}, function (...)

            --         self:refreshArenaRankView(true)

            --     end)

            -- end, priority = -(self.layerNum - 1) * 20 - 2, opacity = 0})
        end
    end)
    self.rankTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.rankTv:setPosition(ccp((sd_w - tvWidth) * 0.5, sd_h - 290 - tvHeight))
    self.rankTv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.rankTv, 2)

    local myrank, weekrank, dayrank = crazytankVoApi:getMyRankInfo(self.arenaType)

    local myrankBg = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, sd_h - 654), "crazytank_rankcell_bg5.png", {anchorCcp = Anchor.UpperCenter})
    local rankIdxBg = G_addSp3(myrankBg, ccp(52, G_getH(myrankBg) * 0.5), "crazytank_rankidxbg.png", {anchorCcp = Anchor.MiddleCenter})
    local myrankLb = G_addLb(rankIdxBg, getCenterPoint(rankIdxBg), myrank, 20, {anchorCcp = Anchor.MiddleCenter})

    --首页自己信息
    local pic2 = playerVoApi:getPicOther() or {} -- 自己的头像框、挂件信息
    local params = {}
    params.posX = 150
    params.posY = G_getH(myrankBg) / 2
    params.headWidth = 65
    params.parent = myrankBg
    params.pic = playerVoApi:getPic()
    params.border = pic2[1] or ""
    params.add = pic2[2] or ""
    local headBg ,head = G_addPhotoCommon(params,true)

     --查看别人信息
     local arrowSp = G_addSp3(headBg, ccp(G_getH(headBg)/2,G_getH(headBg)/2), "unionDrill_picBg.png", {anchorCcp = Anchor.MiddleCenter,callFun = function () 
            
        if G_checkClickEnable() == false then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end

        crazytankVoApi:showPlayerDetail(2, {uid = playerVoApi:getUid(), name = playerVoApi:getPlayerName(), pic = playerVoApi:getPic(), bpic =  pic2[1] or ""}, self.layerNum + 1)
    
    end,priority = -(self.layerNum - 1) * 20 - 5})
    arrowSp:setOpacity(0)

    local zoneIdStr = ""
    if self.arenaType == 2 then
        zoneIdStr = getlocal("crazytank_server", {base.curZoneID})
    end
    local nameStr = playerVoApi:getPlayerName()
    local nfsize = nameFontSize            
    local tempNameLb = GetTTFLabel(nameStr, nameFontSize)
    if G_getW(tempNameLb) > nameWidth then
        nfsize = nfsize - 2
    end
    local playerNameLb = G_addWrapLb2(myrankBg, ccp(218, G_getH(myrankBg)/2), string.format("%s %s", nameStr, zoneIdStr), nfsize, nameWidth, {anchorCcp = Anchor.MiddleLeft, bold = true})

    local allianceNameBg = G_addSp3(myrankBg, ccp(9999, 9999), "crazytank_juntuanbg.png", {anchorCcp = Anchor.MiddleLeft})

    local allianceNameStr = getlocal("noAlliance")
    if allianceVoApi:isHasAlliance() then
        allianceNameStr = allianceVoApi:getSelfAlliance().name
    end
    local allianceNameLb = G_addWrapLb2(allianceNameBg, ccp(42, G_getH(allianceNameBg) - 17), allianceNameStr, G_getLS(18, 16), 90, {anchorCcp = Anchor.MiddleLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentCenter})

    local scoreSp = G_addSp3(myrankBg, ccp(G_getW(myrankBg) - 105, G_getH(myrankBg) * 0.5), "crazytank_cup.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.35})

    local scoreLb = G_addLb(myrankBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true) * 0.5, G_getPy(scoreSp)), crazytankVoApi:getMyPoint(self.arenaType), 20, {anchorCcp = Anchor.MiddleLeft})

    self.myrankLb = myrankLb
    self.myscoreLb = scoreLb

    --挑战
    local goChallengeBtn, goChallengeMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 67), {getlocal("alliance_challenge_fight"), G_getLS(22, 20), G_ColorBlack}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
        if crazyTankGuideMgr.isGuiding then
            if crazyTankGuideMgr.curStep == 229 then
                crazyTankGuideMgr:endNewGuid()
            end
        end         

        local cmd = self.arenaType == 1 and "arena.getlist" or "karena.getlist"

        crazytankVoApi:sockRequest(cmd, {}, function (...)
            crazytankArenaSmallDialog:showArenaAttackListDialog(self.arenaType, self.layerNum + 1)
        end)

    end, 0.75, -(self.layerNum - 1) * 20 - 5, nil, nil, ccp(0.5, 0.5))

    local function initRewardPanel()
        if self.rankrewardPanel then
            self.rankrewardPanel:removeFromParentAndCleanup(true)
            self.rankrewardPanel = nil
        end
        self.rankrewardPanel = G_addNode(self.bgLayer, ccp(sd_w * 0.5, sd_h - 263), {anchorCcp = Anchor.MiddleCenter, size = CCSizeMake(sd_w, 40)})

        local myrank, weekrank, dayrank = crazytankVoApi:getMyRankInfo(self.arenaType)

        if weekrank > 0 then
            local weekrBg = G_addSp3(self.rankrewardPanel, ccp(sd_w * 0.5 - 150, G_getH(self.rankrewardPanel) * 0.5), "crazytank_arenarrbg.png", {anchorCcp = Anchor.MiddleCenter})
            local boxSp = G_addSp3(weekrBg, ccp(5, G_getH(weekrBg) * 0.5), "crazytank_weekbox.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.55})
            local weekrankRewardLb = G_addWrapLb2(weekrBg, ccp(G_getW(weekrBg) * 0.5, G_getH(weekrBg) * 0.5), getlocal("crazytank_weekreward"), G_getLS(18, 16), 70, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
            local weekRewardGetBtn, weekRewardGetMenu = G_createBotton(weekrBg, ccp(G_getW(weekrBg) - 22, G_getH(weekrBg) * 0.5), {getlocal("daily_scene_get"), G_getLS(16, 16), G_ColorBlack}, "crazytank_btn1.png", "crazytank_btn1_down.png", "crazytank_btn1.png", function (...)

                local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
                crazytankArenaSmallDialog:showArenaRankRewardConfirmDialog(self.arenaType, 2, function (...)

                    initRewardPanel()

                end, self.layerNum + 1)

            end, 1, -(self.layerNum - 1) * 20 - 5, nil, nil, ccp(0.5, 0.5))
        else
            -- local weekrBg = G_addSp3(self.rankrewardPanel, ccp(sd_w * 0.5 - 150, G_getH(self.rankrewardPanel) * 0.5), "crazytank_arenarrbg.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

            --     crazytankArenaSmallDialog:showArenaRankRewardDialog(self.arenaType, 2, self.layerNum + 1)

            -- end, priority = -(self.layerNum - 1) * 20 - 4, clickWait = true})

            -- local bgSp = G_addSp3(weekrBg, ccp(0, G_getH(weekrBg) * 0.5), "crazytank_arenaricon.png", {anchorCcp = Anchor.MiddleCenter})
            -- local weekLb = G_addLb(bgSp, getCenterPoint(bgSp), getlocal("crazytank_week"), 16, {anchorCcp = Anchor.MiddleCenter})
            -- local weekrankRewardLb = G_addWrapLb2(weekrBg, ccp(G_getW(weekrBg) * 0.5, G_getH(weekrBg) * 0.5), getlocal("crazytank_rankreward"), G_getLS(18, 16), 140, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
            -- local arrowSp = G_addSp3(weekrBg, ccp(G_getW(weekrBg) - 10, G_getH(weekrBg) * 0.5), "acDbsc_arrow.png", {anchorCcp = Anchor.MiddleCenter, rotate = -90})
            -- if G_isLongLanguage() then
            --     weekrankRewardLb:setAnchorPoint(ccp(0, 0.5))
            --     weekrankRewardLb:setHorizontalAlignment(kCCTextAlignmentLeft)
            --     weekrankRewardLb:setPositionX(28)
            -- end
        end

        if dayrank > 0 then
            local dailyrBg = G_addSp3(self.rankrewardPanel, ccp(sd_w * 0.5 + 150, G_getH(self.rankrewardPanel) * 0.5), "crazytank_arenarrbg.png", {anchorCcp = Anchor.MiddleCenter})
            local boxSp = G_addSp3(dailyrBg, ccp(5, G_getH(dailyrBg) * 0.5), "crazytank_dailybox.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.55})
            local dailyrankRewardLb = G_addWrapLb2(dailyrBg, ccp(G_getW(dailyrBg) * 0.5, G_getH(dailyrBg) * 0.5), getlocal("crazytank_dailyreward"), G_getLS(18, 16), 100, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
            local dailyRewardGetBtn, dailyRewardGetMenu = G_createBotton(dailyrBg, ccp(G_getW(dailyrBg) - 22, G_getH(dailyrBg) * 0.5), {getlocal("daily_scene_get"), G_getLS(16, 16), G_ColorBlack}, "crazytank_btn1.png", "crazytank_btn1_down.png", "crazytank_btn1.png", function (...)

                local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
                crazytankArenaSmallDialog:showArenaRankRewardConfirmDialog(self.arenaType, 1, function (...)

                    initRewardPanel()

                end, self.layerNum + 1)

            end, 1, -(self.layerNum - 1) * 20 - 6, nil, nil, ccp(0.5, 0.5))
        else
            local dailyrBg = G_addSp3(self.rankrewardPanel, ccp(sd_w * 0.5 + 150, G_getH(self.rankrewardPanel) * 0.5), "crazytank_arenarrbg.png", {anchorCcp = Anchor.MiddleCenter, clickWait = true, callFun = function (...)

                crazytankArenaSmallDialog:showArenaRankRewardDialog(self.arenaType, 1, self.layerNum + 1)

            end, priority = -(self.layerNum - 1) * 20 - 6, clickWait = true})

            local bgSp = G_addSp3(dailyrBg, ccp(0, G_getH(dailyrBg) * 0.5), "crazytank_arenaricon.png", {anchorCcp = Anchor.MiddleCenter})
            local dailyLb = G_addLb(bgSp, getCenterPoint(bgSp), getlocal("crazytank_daily"), 16, {anchorCcp = Anchor.MiddleCenter})
            local dailyrankRewardLb = G_addWrapLb2(dailyrBg, ccp(G_getW(dailyrBg) * 0.5, G_getH(dailyrBg) * 0.5), getlocal("crazytank_rankreward"), G_getLS(18, 16), 140, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
            local arrowSp = G_addSp3(dailyrBg, ccp(G_getW(dailyrBg) - 10, G_getH(dailyrBg) * 0.5), "acDbsc_arrow.png", {anchorCcp = Anchor.MiddleCenter, rotate = -90})
            if G_isLongLanguage() then
                dailyrankRewardLb:setAnchorPoint(ccp(0, 0.5))
                dailyrankRewardLb:setHorizontalAlignment(kCCTextAlignmentLeft)
                dailyrankRewardLb:setPositionX(28)
            end
        end
        -- if crazytankVoApi:checkFuncOpen(25) then
        --     self:initBattlePass2Entry()
        -- end
    end

    initRewardPanel()

    self.arenaRankListener = function (event, data)
        local myrank, weekrank, dayrank = crazytankVoApi:getMyRankInfo(data.arenaType)
        if myrank <= 50 then
            local cmd = data.arenaType == 1 and "arena.get" or "karena.get"
            crazytankVoApi:sockRequest(cmd, {page = 1}, function (...)

                self:refreshArenaRankView()

            end)
        else
            self:refreshArenaRankView()    
        end

        -- self:initBattlePass2Entry()
    end
    eventDispatcher:addEventListener("arena.rank.refresh", self.arenaRankListener)

    self.bp2RedPointListener = function (event, data)
        self:initBattlePass2Entry()
    end
    eventDispatcher:addEventListener("arena.bp2.refresh", self.bp2RedPointListener)

    sceneGame:addChild(self.dialogLayer, self.layerNum)


    if crazyTankGuideMgr.isGuiding then
        if crazyTankGuideMgr.curStep == 177 then
            crazyTankGuideMgr:setGuideStepField(179, nil)
            crazyTankGuideMgr:setGuideStepField(180, goChallengeBtn)
            crazyTankGuideMgr:toNextStep(179)
        elseif crazyTankGuideMgr.curStep == 228 then
            crazyTankGuideMgr:setGuideStepField(229, goChallengeBtn)
            crazyTankGuideMgr:showGuide(229)
        end
    end    
end

function crazytankArenaSmallDialog:initBattlePass2Entry()
    local bpCfg = crazytankVoApi:getActivityCfg()
    local bpState = crazytankVoApi:checkBattlePassState(2)
    local function openDialog()
        if not crazytankVoApi:checkFuncOpen(25) then
            do return end
        end
        if bpState == false then
            do
                return
            end
        end
        -- self:close()
        crazytankVoApi:openBattlePassSD(2, self.layerNum + 1)
    end
    local entry = G_addSp3(self.bgLayer, ccp(G_getW(self.bgLayer) - 65, G_getH(self.bgLayer) - 110), "ctBattlePass_enterIcon2.png", {callFun = openDialog, anchorCcp = ccp(0.5, 0.5), scale = 0.8, clickWait = true, childNum = 2, layerNum = self.layerNum, touchNum = 3})
    G_addOneEff(entry, ccp(G_getW(entry) / 2, G_getH(entry) / 2 + 7), 9, "crazytank_bpAni2_", {startIdx = 0, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, scale = 1 / 0.8})
    local entryLb = G_addLb(self.bgLayer, ccp(G_getW(self.bgLayer) - 65, G_getH(self.bgLayer) - 153), getlocal("crazytank_battlePass2_title"), G_getLS(20, 16), {anchorCcp = ccp(0.5,0.5), fColor = nil, bold = nil})

    if bpState == true then
        entry:setPosition(ccp(G_getW(self.bgLayer) - 65, G_getH(self.bgLayer) - 110))
        entryLb:setPosition(ccp(G_getW(self.bgLayer) - 65, G_getH(self.bgLayer) - 153))
    else
        entry:setPosition(ccp(9999, 9999))
        entryLb:setPosition(ccp(9999, 9999))
    end
    if self.arenaType ~= 1 then
        entry:setPosition(ccp(9999, 9999))
        entryLb:setPosition(ccp(9999, 9999))
    end
    local isShow = crazytankVoApi:checkBattlePass2RedPoint()
    local rpicon = self.redpoint
    if entry and tolua.cast(entry, "CCSprite") then
        if isShow == true then
            if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
                rpicon = G_addSp3(entry, ccp(G_getW(entry)-8, G_getH(entry)-5), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                self.redpoint = rpicon
            end
        elseif rpicon and tolua.cast(rpicon, "CCSprite") then
            rpicon:removeFromParentAndCleanup(true)
            rpicon = nil
            self.redpoint = nil
        end
    end
end

function crazytankArenaSmallDialog:refreshArenaRankView(isFixRecordpoint)
    self.rankList = crazytankVoApi:getArenaRankList()
    self.rankNum = #self.rankList
    self.cellNum = self.rankNum
    self.pageId = math.floor(self.rankNum / 10)
    if self.rankNum > 0 and self.rankNum < 50 then
        self.cellNum = self.cellNum + 1
    end

    if self.rankNum > 0 then
        self.rankEmptyLb:setVisible(false)
    else
        self.rankEmptyLb:setVisible(true)
    end

    if not G_isTableviewNull(self.rankTv) then
        local recordPoint = self.rankTv:getRecordPoint()
        self.rankTv:reloadData()
        if isFixRecordpoint then
            self.rankTv:recoverToRecordPoint(recordPoint)
        end
    end

    local myrank, weekrank, dayrank = crazytankVoApi:getMyRankInfo(self.arenaType)

    if self.myrankLb and tolua.cast(self.myrankLb, "CCLabelTTF") then
        self.myrankLb:setString(myrank)
    end
    if self.myscoreLb and tolua.cast(self.myscoreLb, "CCLabelTTF") then
        self.myscoreLb:setString(crazytankVoApi:getMyPoint(self.arenaType))
    end
end

--匹配玩家列表 arenaType：1 竞技场，2 巅峰竞技场
function crazytankArenaSmallDialog:showArenaAttackListDialog(arenaType, layerNum)
    crazytankArenaSmallDialog:create():initArenaAttackListDialog(arenaType, layerNum)
end

function crazytankArenaSmallDialog:initArenaAttackListDialog(arenaType, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "arena_attacklist"
    self.arenaType = arenaType

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 868
    local tvWidth, tvHeight, cellHeight = 530, 605, 110

    local namefont, smallfont = G_getLS(20, 18), G_getLS(18, 16)

    self.bgSize = CCSizeMake(sd_w, sd_h)

    self.bgLayer, self.titleLb =G_CreateCrazytank_SmallDialog1(self.bgSize, {getlocal("crazytank_arena"), nil,G_getLS(30, 25)}, function()

        if self.hasAttack then
            eventDispatcher:dispatchEvent("arena.rank.refresh", {arenaType = self.arenaType})
        end

        self:close()

    end , self.layerNum, {addBlackBg = true,tvForbidCfg = { {sd_h - 105, sd_h - 105 - tvHeight }, 5}})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    base:addNeedRefresh(self)

    self.cfg = crazytankVoApi:getCfg()
    local pvpreward, pkPropId, pkPropCostNum, refreshCostPropId, refreshCostPropNum
    if self.arenaType == 1 then
        -- pvpreward = crazytankVoApi:FormatItem(self.cfg.pvpreward.re, nil, true)
        -- pkPropId, pkPropCostNum = self.cfg.pvpcost[1], self.cfg.pvpcost[2]
        -- refreshCostPropId, refreshCostPropNum = self.cfg.Refreshcost[1], self.cfg.Refreshcost[2]
    elseif self.arenaType == 2 then
        pvpreward = crazytankVoApi:FormatItem(self.cfg.dfpvpreward, nil, true)
        local pkData = crazytankVoApi:FormatItem(self.cfg.dfpvpcost, nil, true)
        local reData = crazytankVoApi:FormatItem(self.cfg.dfRefreshcost, nil, true)
        pkPropId, pkPropCostNum =pkData[1].key, pkData[1].num
        refreshCostPropId, refreshCostPropNum = reData[1].key, reData[1].num
    end

    --竞技券
    local pkPropBg = G_addScale9Sp2(self.bgLayer, ccp(18, sd_h - 79), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(155, 38), {anchorCcp = Anchor.MiddleLeft, callFun = function (...)

    end, priority = -(self.layerNum - 1) * 20 - 5})

    -- if self.arenaType == 1 then
    --     local addBtn = G_createBotton(pkPropBg, ccp(G_getW(pkPropBg) - 17, G_getH(pkPropBg) * 0.5), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)

    --         crazytankVoApi:openShopDialog(self.layerNum + 1)

    --     end, 1, -(self.layerNum - 1) * 20 - 5, 3, nil, ccp(0.5, 0.5))    
    -- end
    
    local pkPropSp = G_addSp3(pkPropBg, ccp(25, G_getH(pkPropBg) * 0.5), crazytankVoApi:getPropPic(pkPropId), {anchorCcp = Anchor.MiddleCenter, scale = 0.6})

    self.pkPropNumLb = G_addLb(pkPropBg, ccp(82, G_getH(pkPropBg) * 0.5), "", 20, {anchorCcp = Anchor.MiddleCenter})

    self.attackList = crazytankVoApi:getArenaAttackList()
    self.attackNum = #self.attackList

    self.playerEmptyLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 120 - tvHeight * 0.5), getlocal("crazytank_attackplayernull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGray2, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    if self.attackNum > 0 then
        self.playerEmptyLb:setVisible(false)
    else
        self.playerEmptyLb:setVisible(true)
    end

    local txth = 5
    if not G_isIOS() then
        txth = 3
    end

    self.attackListRefreshTb = {}
    local uid = tostring(playerVoApi:getUid()) 

    --挑战里的列表
    self.attackListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), self.attackNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local zoneIdStr = ""
        local player = self.attackList[idx + 1]
        if tonumber(player[2]) < 1000 then --AI玩家
            -- player = crazytankVoApi:getPvpAIPlayerInfo(player[2])
        else
           
        end
        if self.arenaType == 2 then
            zoneIdStr = getlocal("crazytank_server", {player[1]})
        end
        local itemBg = G_addScale9Sp2(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_newUIBg22.png", CCRect(8, 8, 2, 2), CCSizeMake(tvWidth - 20, cellHeight - 3), {anchorCcp = Anchor.UpperCenter})

        -- local headPic, headFramePic = player[7] or headCfg.default, player[8] or headFrameCfg.default
        local militaryRank = 0
        if player[5] and type(player[5]) == "table" and next(player[5])then
            militaryRank = player[5][2] or 0
        end

        if uid == tostring(player[2]) then --自己 修正下军衔
            militaryRank = crazytankVoApi:getMilitaryRank()
        end

        --头像
        local params = {}
        params.posX = 38
        params.posY = G_getH(itemBg) / 2
        params.headWidth = 65
        params.parent = itemBg
        params.pic = player[4]
        params.border = player[5]
        params.add = player[6]

        local nameStr = player[3]   --昵称
        local score = player[7]    --积分


        if tonumber(player[2]) < 1000 then --AI玩家
            local temp = self.attackList[idx + 1]
            params.pic = temp[4]
            params.border = temp[5]
            params.add = temp[6]
            nameStr, score= crazytankVoApi:getPvpAIPlayerInfo(player[2])
        end

        local headBg ,head = G_addPhotoCommon(params,true)

        --查看别人信息
        local arrowSp = G_addSp3(headBg, ccp(G_getH(headBg)/2,G_getH(headBg)/2), "unionDrill_picBg.png", {anchorCcp = Anchor.MiddleCenter,callFun = function () 
            
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end

            crazytankVoApi:showPlayerDetail(2, {uid = player[2], name = player[3], pic = player[4], bpic = player[5]}, self.layerNum + 1)
        
        end,priority = -(self.layerNum - 1) * 20 - 4})
        arrowSp:setOpacity(0)

        
        local nameWidth, nameFontSize = 220, namefont
        local tempPlayerNameLb = GetTTFLabel(nameStr, namefont)
        if G_getW(tempPlayerNameLb) > 220 then
            nameFontSize = nameFontSize - 2
        end
        local playerNameLb = G_addWrapLb2(itemBg, ccp(155, G_getH(itemBg) * 0.5 + 8), string.format("%s %s", nameStr, zoneIdStr), nameFontSize, nameWidth, {anchorCcp = Anchor.LowerLeft, kAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom})
        tempPlayerNameLb = GetTTFLabel(nameStr, nameFontSize)
        if G_getW(playerNameLb) < G_getW(tempPlayerNameLb) then
            G_setP(playerNameLb, ccp(G_getPx(playerNameLb), G_getPy(playerNameLb) - 8))
        end

        local playerLvLb = G_addLb(itemBg, ccp(G_getPx(playerNameLb), 0), getlocal("fightLevel", {(player[8] or 0)}), namefont, {anchorCcp = Anchor.MiddleLeft})
        G_setP(playerLvLb, ccp(G_getPx(playerNameLb), G_getH(itemBg) * 0.5 - 8 - G_getH(playerLvLb) * 0.5))

        local scoreSp = G_addSp3(itemBg, ccp(0, 0), "crazytank_cup.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
        G_setP(scoreSp, ccp(G_getPx(playerLvLb) + 90, G_getPy(playerLvLb)))

        local scoreLb = G_addLb(itemBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true), G_getPy(scoreSp)),score, 20, {anchorCcp = Anchor.MiddleLeft})

        local protectEndTime = player[11] or 0
        if protectEndTime > 0 and protectEndTime > base.serverTime then
            local protectLb = G_addLb(itemBg, ccp(0, 0), getlocal("city_info_protected_state"), G_getLS(18, 16), {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorYellowPro2})
            local protectTimeLb = G_addLb(itemBg, ccp(0, 0), GetTimeStr(protectEndTime - base.serverTime), G_getLS(18, 16), {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGreen})

            G_setP(protectLb, ccp(tvWidth - 80, G_getH(itemBg) * 0.5 + G_getH(protectLb) * 0.5 + 5))
            G_setP(protectTimeLb, ccp(tvWidth - 80, G_getH(itemBg) * 0.5 - G_getH(protectTimeLb) * 0.5 - 5))

            self.attackListRefreshTb[idx + 1] = {protectTimeLb = protectTimeLb}
        else
            --挑战
            local challengeBtn, challengeMenu = G_createBotton(itemBg, ccp(tvWidth - 90, 30), {}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

                if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 276 then
                    crazyTankGuideMgr:endNewGuid()
                end
                
                local pnum = crazytankVoApi:getPropNum(pkPropId)
                if pnum < pkPropCostNum then
                    G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal(string.format("commonPropName_crazytank_%s", pkPropId))}))
                    do return end
                end

                local cmd = self.arenaType == 1 and "arena.battle" or "karena.battle"

                crazytankVoApi:sockRequest(cmd, {bid = idx + 1}, function (data)

                    if pkPropId ~= "p30" then --后台扣除了，所以p30不用前端扣除了
                        crazytankVoApi:consumeProp(pkPropId, 1)
                    end
                
                    self:refreshArenaAttackListView(true)

                    data.btype = 2

                    local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
                    battleScene:getInstance():init(data, self.layerNum + 1)

                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

                    self.hasAttack = true

                end,nil,function() 
                    self:refreshArenaAttackListView(true)
                end)

            end, 0.68, -(self.layerNum - 1) * 20 - 2, nil, nil, ccp(0.5, 0.5))

            if not self.chabtn then
                self.chabtn = challengeBtn
            end

            local pkPropSp = G_addSp3(itemBg, ccp(0, 0), crazytankVoApi:getPropPic(pkPropId), {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
            local pkTextLb = G_addLb(itemBg, ccp(0, 0), getlocal("challenge"), G_getLS(20, 18), {anchorCcp = Anchor.MiddleLeft, fColor = ccc3(0,0,0)})
            local sw = G_getW(pkPropSp, true) + G_getW(pkTextLb)
            G_setP(pkPropSp, ccp(G_getPx(challengeMenu) - sw * 0.5, G_getPy(challengeMenu)))
            G_setP(pkTextLb, ccp(G_getPx(pkPropSp) + G_getW(pkPropSp, true), G_getPy(pkPropSp)))

            local rnum = #pvpreward
            if rnum == 1 then
                local v = pvpreward[1]
                local rewardSp = G_addSp3(itemBg, ccp(0, 0), v.pic, {anchorCcp = Anchor.MiddleLeft, scale = 0.35})
                local rewardLb = G_addLb(itemBg, ccp(0, 0), v.num, 20, {anchorCcp = Anchor.MiddleLeft})
                local realWidth = G_getW(rewardSp, true) + G_getW(rewardLb)
                G_setP(rewardSp, ccp(G_getPx(challengeMenu) - realWidth * 0.5, 65))
                G_setP(rewardLb, ccp(G_getPx(rewardSp) + G_getW(rewardSp, true), G_getPy(rewardSp)))
            else
                for k, v in pairs(pvpreward) do
                    local rewardSp = G_addSp3(itemBg, ccp(tvWidth - 110, 65 + (k - 1) * 25), v.pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.35})
                    local rewardLb = G_addLb(itemBg, ccp(tvWidth - 85, G_getPy(rewardSp)), v.num, 20, {anchorCcp = Anchor.MiddleLeft})
                end    
            end
        end
    end)
    self.attackListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.attackListTv:setPosition(ccp((sd_w - tvWidth) * 0.5, sd_h - 105 - tvHeight))
    self.attackListTv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.attackListTv, 2)

    --刷新
    self.refreshBtn, self.refreshMenu = G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 92), {getlocal("dailyTaskFlush"), G_getLS(22, 18),ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        local savedata = crazytankVoApi:getSaveData()
        if savedata.refreshArena_et ~= nil and type(savedata.refreshArena_et) == "number" then
            savedata.refreshArena_et = {savedata.refreshArena_et, 0}
        elseif savedata.refreshArena_et == nil then
            savedata.refreshArena_et = {0, 0}
        end
        local refresh_et = savedata.refreshArena_et[self.arenaType] or 0
        if refresh_et > base.serverTime then
            do return end
        end

        local ownNum = crazytankVoApi:getResourceNum(refreshCostPropId)
        if refreshCostPropNum > ownNum then
            local str = ""
            if refreshCostPropId == "gems" then
                str = getlocal("gem")
            else
                str = getlocal(string.format("commonPropName_crazytank_%s", refreshCostPropId))
            end
            G_showTipsDialog(getlocal("crazytank_material_notenough", {str}))
            do return end
        end

        local cmd = self.arenaType == 1 and "arena.getlist" or "karena.getlist"

        crazytankVoApi:sockRequest(cmd, {refresh = true}, function (...)
            playerVoApi:setGems(playerVoApi:getGems()-refreshCostPropNum)

            savedata.refreshArena_et[self.arenaType] = base.serverTime + self.cfg.newRefreshCD
            crazytankVoApi:setSaveData(savedata)
            self.refreshArena_et = savedata.refreshArena_et[self.arenaType]

            crazytankVoApi:consumeRes(refreshCostPropId, refreshCostPropNum)

            self:refreshArenaAttackListView(true)

            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

        end)

    end, 0.95, -(self.layerNum - 1) * 20 - 5, nil, nil, ccp(0.5, 0.5))

    --刷新消耗
    local costPic = refreshCostPropId == "gems" and "IconGold.png" or crazytankVoApi:getPropPic(refreshCostPropId)
    self.refreshCostSp = G_addSp3(self.bgLayer, ccp(0, 0), costPic, {anchorCcp = Anchor.MiddleLeft, scale = 1})
    self.refreshCostLb = G_addLb(self.bgLayer, ccp(0, 0), costNum, G_getLS(20, 18), {anchorCcp = Anchor.MiddleLeft})

    self.refreshLeftTimeBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, 35), "acHczb_wzfadebg.png", CCRect(27, 7, 2, 2), CCSizeMake(130, 30), {anchorCcp = Anchor.MiddleCenter, opacity = 255 * 0.55})
    self.refreshLeftTimeLb = G_addLb(self.refreshLeftTimeBg, getCenterPoint(self.refreshLeftTimeBg), "", 20, {anchorCcp = Anchor.MiddleCenter})

    --被挑战日志
    local beAttackedLogBtn = G_addSp3(self.bgLayer, ccp(85, 98), "ui8_record.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

        crazytankArenaSmallDialog:showArenaBeAttackLogDialog(self.arenaType, self.layerNum + 1)

    end, priority = -(self.layerNum - 1) * 20 - 5, clickWait = true})

    G_addWrapLb2(self.bgLayer, ccp(G_getPx(beAttackedLogBtn), G_getPy(beAttackedLogBtn) - 40), getlocal("crazytank_log"), G_getLS(18, 16), 80, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    self:refreshArenaAttackListView()

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    self.arenaAttackListDialogRefreshListener = function (event, data)
        if data.reward and data.reward.type == "crazytank" and (data.reward.key == "p4" or data.reward.key == "p30") then
            local pnum = crazytankVoApi:getPropNum(data.reward.key)
            if self.arenaType == 1 then
                -- local pmax = crazytankVoApi:getpkpropMax()
                -- if self.pkPropNumLb and tolua.cast(self.pkPropNumLb, "CCLabelTTF") then
                --     self.pkPropNumLb:setString(string.format("%d/%d", pnum, pmax))
                -- end
            else
                if self.pkPropNumLb and tolua.cast(self.pkPropNumLb, "CCLabelTTF") then
                    self.pkPropNumLb:setString(pnum .. "/" .. crazytankVoApi:getpkpropMax())
                end
            end
        end
    end
    eventDispatcher:addEventListener("crazytank.shopbuy", self.arenaAttackListDialogRefreshListener)

    if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 180 then
        crazyTankGuideMgr:setGuideStepField(276, self.chabtn )  --去挑战
        crazyTankGuideMgr:toNextStep()
    end
end

function crazytankArenaSmallDialog:refreshArenaAttackListView(isRefreshTv)
    -- self.cfg.Refreshcost = {"r1",300}
    -- self.cfg.dfRefreshcost = {"b1",20}
    local costId, costNum --= self.cfg.Refreshcost[1], self.cfg.Refreshcost[2]
    if self.arenaType == 2 then
        -- costId, costNum = self.cfg.dfRefreshcost[1], self.cfg.dfRefreshcost[2]
        local reData = crazytankVoApi:FormatItem(self.cfg.dfRefreshcost, nil, true)
        costId, costNum =reData[1].key, reData[1].num
    end
    local ownNum = crazytankVoApi:getResourceNum(costId)
    self.refreshCostLb:setString(costNum)
    local sw = G_getW(self.refreshCostSp, true) + G_getW(self.refreshCostLb)
    G_setP(self.refreshCostSp, ccp(G_getPx(self.refreshMenu) - sw * 0.5, G_getPy(self.refreshMenu) + 45))
    G_setP(self.refreshCostLb, ccp(G_getPx(self.refreshCostSp) + G_getW(self.refreshCostSp, true), G_getPy(self.refreshCostSp)))
    if ownNum < costNum then
        self.refreshCostLb:setColor(G_ColorRed)
    else
        self.refreshCostLb:setColor(G_ColorWhite)
    end

    local savedata = crazytankVoApi:getSaveData()
    if savedata.refreshArena_et ~= nil and type(savedata.refreshArena_et) == "number" then
        savedata.refreshArena_et = {savedata.refreshArena_et, 0}
    elseif savedata.refreshArena_et == nil then
        savedata.refreshArena_et = {0, 0}
    end
    local refresh_et = savedata.refreshArena_et[self.arenaType] or 0
    if refresh_et > base.serverTime then
        self.refreshLeftTimeBg:setVisible(true)
        self.refreshLeftTimeLb:setString(GetTimeStrForFleetSlot(refresh_et - base.serverTime))
        self.refreshBtn:setEnabled(false)
    else
        self.refreshLeftTimeBg:setVisible(false)
        self.refreshBtn:setEnabled(true)
    end
    self.refreshArena_et = refresh_et

    -- local pkPropId = self.arenaType == 1 and self.cfg.pvpcost[1] or self.cfg.dfpvpcost[1]
    local pkData = crazytankVoApi:FormatItem(self.cfg.dfpvpcost, nil, true)
    pkPropId, pkPropCostNum =pkData[1].key, pkData[1].num
  


    local pnum = crazytankVoApi:getPropNum(pkPropId)
    if self.arenaType == 1 then
        -- local pmax = crazytankVoApi:getpkpropMax()
        -- self.pkPropNumLb:setString(string.format("%d/%d", pnum, pmax))
    else
        self.pkPropNumLb:setString(pnum .. "/" .. crazytankVoApi:getpkpropMax())
    end

    self.attackList = crazytankVoApi:getArenaAttackList()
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

function crazytankArenaSmallDialog:showArenaBeAttackLogDialog(arenaType, layerNum)
    crazytankArenaSmallDialog:create():initArenaBeAttackLogDialog(arenaType, layerNum)
end

function crazytankArenaSmallDialog:initArenaBeAttackLogDialog(arenaType, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "arena_beattackedlog"
    self.arenaType = arenaType

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 868
    local namefont, smallfont = G_getLS(22, 20), G_getLS(18, 16)

    self.bgSize = CCSizeMake(sd_w, sd_h)

    -- self.bgLayer, self.titleBg, self.titleLb = G_getNewDialogBg(self.bgSize, getlocal("crazytank_log"), G_getLS(30, 25), nil, self.layerNum, true, function (...)

    --     self:close()

    -- end)
    self.bgLayer, self.titleLb =G_CreateCrazytank_SmallDialog1(self.bgSize, {getlocal("crazytank_arena"), nil,G_getLS(30, 25)}, function()
        self:close()

    end , self.layerNum,{addBlackBg = true})
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    local titleLb2 = GetTTFLabel(getlocal("crazytank_log"), G_getLS(30, 25))
    local titleW = G_getW(titleLb2)
    if titleW > G_getW(self.titleLb) then
        titleW = G_getW(self.titleLb)
    end

    -- local infoBtn = G_addMenuInfo2(self.titleLb, self.layerNum, ccp(G_getPx(self.titleLb) + titleW * 0.5 + 23, G_getPy(self.titleLb)), {}, nil, 0.8, G_getLS(22, 22), function ()

    --     local strTb, formatTb = {}, {}
    --     for k = 1, 2 do
    --         table.insert(strTb, getlocal(string.format("crazytank_arenalog_rule%d", k)))
    --     end
    --     require "luascript/script/game/scene/gamedialog/tipShowSmallDialog"
    --     tipShowSmallDialog:showStrInfo(self.layerNum + 1, true, true, nil, getlocal("activity_baseLeveling_ruleTitle"), strTb, nil, nil, formatTb,nil,nil,{isCrazyTank=true})

    -- end, true, nil, {pic = "menuinfoicon.png", downPic = "menuinfoicon.png", priority = -(self.layerNum - 1) * 20 - 5})

    local tb = {paramTb = {}, anchorCcp = ccp(0.5, 0.5),childNum = 5,touchNum = 5}
    G_addInfoBtn(self.titleLb, self.layerNum, ccp(G_getPx(self.titleLb) + titleW * 0.5 + 23, G_getPy(self.titleLb)), 2, "crazytank_arenalog_rule",tb)

    base:addNeedRefresh(self)

    self.cfg = crazytankVoApi:getCfg()

    local pkPropId, pkPropCostNum
    if self.arenaType == 1 then
        -- pkPropId, pkPropCostNum = self.cfg.pvpcost[1], self.cfg.pvpcost[2]
    elseif self.arenaType == 2 then
        -- pkPropId, pkPropCostNum = self.cfg.dfpvpcost[1], self.cfg.dfpvpcost[2]
        local pkData = crazytankVoApi:FormatItem(self.cfg.dfpvpcost, nil, true)
        pkPropId, pkPropCostNum =pkData[1].key, pkData[1].num
    end

    --竞技券
    local pkPropBg = G_addScale9Sp2(self.bgLayer, ccp(18, sd_h - 79), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(155, 38), {anchorCcp = Anchor.MiddleLeft, callFun = function (...)

    end, priority = -(self.layerNum - 1) * 20 - 4})

    -- if self.arenaType == 1 then
    --     local addBtn = G_createBotton(pkPropBg, ccp(G_getW(pkPropBg) - 17, G_getH(pkPropBg) * 0.5), {}, "crazytank_addbtn.png", "crazytank_addbtn_down.png", "crazytank_addbtn.png", function (...)

    --     end, 1, -(self.layerNum - 1) * 20 - 5, 3, nil, ccp(0.5, 0.5))    
    -- end

    local pkPropSp = G_addSp3(pkPropBg, ccp(25, G_getH(pkPropBg) * 0.5), crazytankVoApi:getPropPic(pkPropId), {anchorCcp = Anchor.MiddleCenter, scale = 0.6})

    self.pkPropNumLb = G_addLb(pkPropBg, ccp(82, G_getH(pkPropBg) * 0.5), "", 20, {anchorCcp = Anchor.MiddleCenter})

    local pnum = crazytankVoApi:getPropNum(pkPropId)
    if self.arenaType == 1 then
        -- local pmax = crazytankVoApi:getpkpropMax()
        -- self.pkPropNumLb:setString(string.format("%d/%d", pnum, pmax))
    else
        self.pkPropNumLb:setString(pnum .. "/" .. crazytankVoApi:getpkpropMax())
    end

    local tvWidth, tvHeight, cellHeight = 530, sd_h - 120 - 15, 110
    self.beAttackedList = crazytankVoApi:getArenaBeAttackedLog()
    self.attackNum = #self.beAttackedList

    self.beAttackedEmptyLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 120 - tvHeight * 0.5), getlocal("crazytank_beattacknull"), G_getLS(22, 20), 500, {anchorCcp = Anchor.MiddleCenter, fColor = G_ColorGray2, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    if self.attackNum > 0 then
        self.beAttackedEmptyLb:setVisible(false)
    else
        self.beAttackedEmptyLb:setVisible(true)
    end

    local uid = tostring(playerVoApi:getUid()) 

    --日志里的列表
    self.beAttackedListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), self.attackNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local player = self.beAttackedList[idx + 1]

        local isRevengeSuccess, zoneIdStr = 0, "" --复仇成功的标识
        if self.arenaType == 1 then
            -- isRevengeSuccess = player[10]
        else
            isRevengeSuccess = player[12]
            zoneIdStr = getlocal("crazytank_server", {player[1]})
        end

        local itemBg = G_addScale9Sp2(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_newUIBg22.png", CCRect(8, 8, 2, 2), CCSizeMake(tvWidth - 20, cellHeight - 3), {anchorCcp = Anchor.UpperCenter})

        -- local headPic, headFramePic = player[4] or headCfg.default, player[5] or headFrameCfg.default
        local militaryRank = 0
        if player[9] and type(player[9]) == "table" then
            militaryRank = player[9][2] or 0
        end
        if uid == tostring(player[2]) then --自己 修正下军衔
            militaryRank = crazytankVoApi:getMilitaryRank()
        end

        --头像
        local params = {}
        params.posX = 40
        params.posY = G_getH(itemBg) / 2
        params.headWidth = 65
        params.parent = itemBg
        params.pic = player[4]
        params.border = player[5]
        params.add = player[6]
        local headBg ,head = G_addPhotoCommon(params,true)

        --查看别人信息
        local arrowSp = G_addSp3(headBg, ccp(G_getH(headBg)/2,G_getH(headBg)/2), "unionDrill_picBg.png", {anchorCcp = Anchor.MiddleCenter,callFun = function () 
            
            if G_checkClickEnable() == false then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end

            crazytankVoApi:showPlayerDetail(2, {uid = player[2], name = player[3], pic = player[4], bpic = player[5]}, self.layerNum + 1)
        
        end,priority = -(self.layerNum - 1) * 20 - 4})
        arrowSp:setOpacity(0)

        local playerNameLb = G_addWrapLb2(itemBg, ccp(115, G_getH(itemBg) - 15), string.format("%s %s", player[3], zoneIdStr), namefont, 160, {anchorCcp = Anchor.UpperLeft})

        local playerLvLb = G_addLb(itemBg, ccp(G_getPx(playerNameLb), G_getPy(playerNameLb) - G_getH(playerNameLb) - 5), getlocal("fightLevel", {(player[8] or 0)}), namefont, {anchorCcp = Anchor.UpperLeft})

        local isWin, score, battleTs = false, player[7] or 0, player[11] or 0
        if (player[10] == 1) then
            isWin = false
        else
            isWin = true
        end
        local statusStr, statusColor = "", G_ColorRed
        if isWin then
            statusStr = getlocal("fight_content_result_win")
            statusColor = G_ColorGreen
        else
            statusStr = getlocal("fight_content_result_defeat")
            statusColor = G_ColorRed
        end

        local pkstatusLb = G_addLb(itemBg, ccp(250, G_getH(itemBg) * 0.5), statusStr, 20, {anchorCcp = Anchor.MiddleLeft, fColor = statusColor})

        local scoreSp = G_addSp3(itemBg, ccp(G_getPx(pkstatusLb) + G_getW(pkstatusLb) + 5, G_getPy(pkstatusLb)), "crazytank_cup.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.35})

        local scoreLb = G_addLb(itemBg, ccp(G_getPx(scoreSp) + G_getW(scoreSp, true), G_getPy(scoreSp)), score, 20, {anchorCcp = Anchor.MiddleLeft, fColor = statusColor})

        if not isWin and isRevengeSuccess ~= 1 then
            --复仇
            local revengeBtn, revengeMenu = G_createBotton(itemBg, ccp(tvWidth - 85, G_getH(itemBg) * 0.5 + 5), {}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

                local pnum = crazytankVoApi:getPropNum(pkPropId)
                if pnum < pkPropCostNum then
                    G_showTipsDialog(getlocal("crazytank_material_notenough", {getlocal(string.format("commonPropName_crazytank_%s", pkPropId))}))
                    do return end
                end

                local cmd = self.arenaType == 1 and "arena.battle" or "karena.battle"

                crazytankVoApi:sockRequest(cmd, {bid = idx + 1, taruid = player[2]}, function (data)

                    crazytankVoApi:consumeProp(pkPropId, 1)

                    self:refreshBeAttackedLogView()

                    data.btype = 2

                    local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
                    battleScene:getInstance():init(data, self.layerNum + 1)

                end,nil,function() 
                    self:refreshArenaAttackListView(true)
                end)

            end, 0.6, -(self.layerNum - 1) * 20 - 2, nil, nil, ccp(0.5, 0.5))

            local pkPropSp = G_addSp3(itemBg, ccp(0, 0), crazytankVoApi:getPropPic(pkPropId), {anchorCcp = Anchor.MiddleLeft, scale = 0.3})
            local pkTextLb = G_addLb(itemBg, ccp(0, 0), getlocal("crazytank_revenge"), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft, fColor = G_ColorBlack})
            local sw = G_getW(pkPropSp, true) + G_getW(pkTextLb)
            G_setP(pkPropSp, ccp(G_getPx(revengeMenu) - sw * 0.5, G_getPy(revengeMenu)))
            G_setP(pkTextLb, ccp(G_getPx(pkPropSp) + G_getW(pkPropSp, true), G_getPy(pkPropSp)))
        end

        --发生挑战的时间
        local beAttackedTimeLb = G_addLb(itemBg, ccp(tvWidth - 90, G_getH(itemBg) * 0.5 - 35), getlocal("crazytank_beattacked_time", {GetTimeStr(base.serverTime - battleTs)}), 16, {anchorCcp = Anchor.MiddleCenter})

    end)
    self.beAttackedListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.beAttackedListTv:setPosition(ccp((sd_w - tvWidth) * 0.5, sd_h - 105 - tvHeight))
    self.beAttackedListTv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.beAttackedListTv, 2)

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

--竞技场排行奖励
--rankType 1：日排行，2：周排行
function crazytankArenaSmallDialog:showArenaRankRewardDialog(arenaType, rankType, layerNum)
    crazytankArenaSmallDialog:initArenaRankRewardDialog(arenaType, rankType, layerNum)
end

function crazytankArenaSmallDialog:initArenaRankRewardDialog(arenaType, rankType, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "arena_rankreward"
    self.arenaType = arenaType
    self.rankType = rankType

    base:addNeedRefresh(self)

    local sd_w, sd_h = 485, 640

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local titleStr = getlocal("super_weapon_challenge_reward_preview")
    local titleCfg = {titleStr  }
    self.bgLayer = G_CreateCrazytank_SmallDialog3(CCSizeMake(sd_w, sd_h), titleCfg, handler(self, self.close), self.layerNum ,{addBlackBg = true})
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self.cfg = crazytankVoApi:getCfg()

    if self.rankType == 1 then
        self.rankrewardEt = crazytankVoApi:getArenaDailyrewardAvailableTime()
    else
        self.rankrewardEt = crazytankVoApi:getArenaWeekrewardAvailableTime()
    end
    local rankrewardCountdownBg = CCNode:create()
    self.bgLayer:addChild(rankrewardCountdownBg)
    rankrewardCountdownBg:setPosition(sd_w * 0.5, sd_h - 70)

    local countdownSp = G_addSp3(rankrewardCountdownBg, ccp(0, 0), "crazytank_fumotime.png", { scale = 1.2, anchorCcp = Anchor.MiddleLeft})
    local rankrewardCountdownLb = G_addLb(rankrewardCountdownBg, ccp(0, 0), GetTimeStrForFleetSlot(self.rankrewardEt - base.serverTime), 22, {anchorCcp = Anchor.MiddleLeft})
    local sw = G_getW(countdownSp) + G_getW(rankrewardCountdownLb)
    G_setP(countdownSp, ccp(G_getW(rankrewardCountdownBg) * 0.5 - sw * 0.5, G_getH(rankrewardCountdownBg) * 0.5))
    G_setP(rankrewardCountdownLb, ccp(G_getPx(countdownSp) + G_getW(countdownSp) + 5, G_getPy(countdownSp) - 2))
    self.rankrewardCountdownLb = rankrewardCountdownLb

    local tvbg = G_addScale9Sp2(self.bgLayer, ccp( G_getW(self.bgLayer) * 0.5, sd_h - 100 ), "crazytank_newUIBg5.png", CCRect(40, 40, 2, 2),
                         CCSizeMake(sd_w - 10, sd_h - 120), {anchorCcp = ccp(0.5, 1)})
    local rankTitleLb = G_addWrapLb2(tvbg, ccp(70, G_getH(tvbg) - 25 ) , getlocal("rank"), G_getLS(22, 18), 70, { fColor = ccc3(139,139,139), anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    local rewardTitleLb = G_addWrapLb2(tvbg, ccp(320, G_getH(tvbg) - 25 ), getlocal("award"), G_getLS(22, 18), 450, {fColor = ccc3(139,139,139), anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    local rankRewardCfg = {}
    if rankType == 1 then
        rankRewardCfg = self.arenaType == 1 and self.cfg.sp1 or self.cfg.dfsp1
    else
        rankRewardCfg = self.arenaType == 1 and self.cfg.sp2 or self.cfg.dfsp1
    end

    local cellNum = #rankRewardCfg

    local tvWidth, tvHeight, cellHeight = 550, 460, 81

    self.rewardListTv = G_createTableView(CCSizeMake(tvWidth, tvHeight), cellNum, function ()
        return CCSizeMake(tvWidth, cellHeight)
    end, function (cell, cellSize, idx, cellNum)

        local rcfg = rankRewardCfg[idx + 1]

        local itemBg = G_addSp3(cell, ccp(tvWidth * 0.5, cellHeight), "crazytank_newrankrcellbg.png", {anchorCcp = Anchor.UpperCenter})

        local rangestr, fontSize = "", G_getLS(24, 24)
        if not rcfg.rank[2] then
            rangestr = rcfg.rank[1]
        else
            rangestr = string.format("%d-%d", rcfg.rank[1], rcfg.rank[2])
            fontSize = G_getLS(18, 18)
        end

        local numBg = G_addSp3(itemBg, ccp(60, G_getH(itemBg) * 0.5 ), "crazytank_newranknumbg.png", {anchorCcp = ccp(0.5, 0.5)})


        local rankRangeLb = G_addLb(numBg, ccp(G_getW(numBg) * 0.5, G_getH(numBg) * 0.5), rangestr, fontSize, {anchorCcp = Anchor.MiddleCenter})

        local rewardList = crazytankVoApi:FormatItem(rcfg.re)
        local sx = G_getCenterSx(466, 65, #rewardList, 10)

        for k, v in pairs(rewardList) do
            local icon = G_getItemIcon2(v, 65, true, self.layerNum + 1, nil, {priority = -(self.layerNum - 1) * 20 - 2})
            icon:setAnchorPoint(ccp(0.5, 0.5))
            icon:setPosition(ccp(82 + sx + (k - 1) * 75, G_getH(itemBg) * 0.5))
            itemBg:addChild(icon)
        end

    end)
    self.rewardListTv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 3)
    self.rewardListTv:setPosition(ccp((sd_w - tvWidth) * 0.5, 30))
    self.rewardListTv:setMaxDisToBottomOrTop(80)
    self.bgLayer:addChild(self.rewardListTv, 2)

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankArenaSmallDialog:refreshBeAttackedLogView()
    -- local pkPropId = self.arenaType == 1 and self.cfg.pvpcost[1] or self.cfg.dfpvpcost[1]
    local pkData = crazytankVoApi:FormatItem(self.cfg.dfpvpcost, nil, true)
    pkPropId, pkPropCostNum =pkData[1].key, pkData[1].num

    local pnum = crazytankVoApi:getPropNum(pkPropId)
    if self.arenaType == 1 then
        local pmax = crazytankVoApi:getpkpropMax()
        self.pkPropNumLb:setString(string.format("%d/%d", pnum, pmax))
    else
        self.pkPropNumLb:setString(pnum .. "/" .. crazytankVoApi:getpkpropMax())
    end

    self.beAttackedList = crazytankVoApi:getArenaBeAttackedLog()
    self.attackNum = #self.beAttackedList

    if self.attackNum > 0 then
        self.beAttackedEmptyLb:setVisible(false)
    else
        self.beAttackedEmptyLb:setVisible(true)
    end

    if not G_isTableviewNull(self.beAttackedListTv) then
        self.beAttackedListTv:reloadData()
    end
end

function crazytankArenaSmallDialog:tick()
    if self.sd_type == "arena_attacklist" then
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
    elseif self.sd_type == "arena_beattackedlog" then

    elseif self.sd_type == "arena_rankreward" then
        if self.rankrewardEt > base.serverTime then
            self.rankrewardCountdownLb:setString(GetTimeStrForFleetSlot(self.rankrewardEt - base.serverTime))
        else
            if self.rankType == 1 then
                self.rankrewardEt = crazytankVoApi:getArenaDailyrewardAvailableTime()
            else
                self.rankrewardEt = crazytankVoApi:getArenaWeekrewardAvailableTime()
            end
        end
    end
end

--竞技场排行奖励领取确认
function crazytankArenaSmallDialog:showArenaRankRewardConfirmDialog(arenaType, rankType, callback, layerNum)
    crazytankArenaSmallDialog:create():initArenaRankRewardConfirmDialog(arenaType, rankType, callback, layerNum)
end

function crazytankArenaSmallDialog:initArenaRankRewardConfirmDialog(arenaType, rankType, callback, layerNum)
    self.layerNum = layerNum
    self.isUseAmi = true
    self.sd_type = "arena_rankreward_confirm"
    self.arenaType = arenaType
    self.rankType = rankType
    self.callback = callback
     
    G_ap("public/crazytank/crazytank_mount", 1, true)

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    self.bgLayer = G_addSp_noPlist(self.dialogLayer, "public/crazytank/crazytank_rankconfirm_panel.png", getCenterPoint(self.dialogLayer), {anchorCcp = ccp(0.5, 0.5), childNum = 2})

    local sd_w, sd_h = G_getW(self.bgLayer), G_getH(self.bgLayer)

    local titleWidth, titleFontSize = 230, G_getLS(35, 22)
    local titleLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 82), getlocal("crazytank_rankreward_confirm"), titleFontSize, titleWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, bold = true, zorder = 2})
    G_addWrapLb2(self.bgLayer, ccp(G_getPx(titleLb) + 3, G_getPy(titleLb) - 2), getlocal("crazytank_rankreward_confirm"), titleFontSize, titleWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, bold = true, fColor = G_ColorBlack})

    self.cfg = crazytankVoApi:getCfg()

    local _, weekrank, dayrank = crazytankVoApi:getMyRankInfo(self.arenaType)
    local rank, rankRewardCfg = 0, {}
    if self.rankType == 1 then
        rank = dayrank
        rankRewardCfg = self.arenaType == 1 and self.cfg.sp1 or self.cfg.dfsp1
    elseif self.rankType == 2 then
        rank = weekrank
        rankRewardCfg = self.arenaType == 1 and self.cfg.sp2 or self.cfg.dfsp2
    end

    local reward = {}
    for k, v in pairs(rankRewardCfg) do
        if not v.rank[2] then
            if v.rank[1] == rank then
                reward = v.re
                do break end
            end
        else
            if rank >= v.rank[1] and rank <= v.rank[2] then
                reward = v.re
                do break end
            end
        end
    end
    local rankNoticeLb = G_addWrapLb2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 140), getlocal(string.format("crazytank_rankreward_notice%d", self.rankType), {rank}), G_getLS(22, 18), sd_w - 60, {anchorCcp = ccp(0.5, 1), hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentTop, fColor = G_ColorYellowPro2})

    local rewardList = crazytankVoApi:FormatItem(reward)
    local rnum = #rewardList
    local rIconWidth, rIconSpace = 75, 10
    local sx = G_getCenterSx(sd_w, rIconWidth, rnum, rIconSpace)
    local sy = 215

    for k, v in pairs(rewardList) do
        local icon = G_getItemIcon2(v, rIconWidth, true, self.layerNum + 1, nil, {priority = -(self.layerNum - 1) * 20 - 2})
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(sx + (k - 1) * (rIconWidth + rIconSpace), sy))
        self.bgLayer:addChild(icon)
    end

    G_createBotton(self.bgLayer, ccp(sd_w * 0.5, 85), {getlocal("daily_scene_get"), G_getLS(24, 22), G_ColorBlack}, "crazytank_mount_get2.png", "crazytank_mount_get_down2.png", "crazytank_mount_get2.png", function (...)

        local cmd = self.arenaType == 1 and "arena.rankreward" or "karena.rankreward"

        crazytankVoApi:sockRequest(cmd, {method = self.rankType}, function (data)
            if data.reward then
                local rewardList = crazytankVoApi:FormatItem(data.reward)
                G_takeReward(rewardList, nil, true)
            end

            crazytankVoApi:setMyRankInfo(self.arenaType, self.rankType, 0)
            
            if self.callback and type(self.callback) == "function" then
                self.callback()
            end

            eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

        end)

        self:close()

        G_rp("public/crazytank/crazytank_mount", 1)
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazytank_rankconfirm_panel.png")

    end, 1, -(self.layerNum - 1) * 20 - 3, 0, nil, ccp(0.5, 0.5))

    G_addScale9Sp2(self.dialogLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, callFun = function (...)

    end, opacity = 255 * 0.7, priority = -(self.layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.dialogLayer, self.layerNum)
end

function crazytankArenaSmallDialog:dispose()
    if self.sd_type == "arena_attacklist" or self.sd_type == "arena_rankreward" then
        base:removeFromNeedRefresh(self)
    end
    if self.sd_type == "arena_attacklist" then
        eventDispatcher:removeEventListener("crazytank.shopbuy", self.arenaAttackListDialogRefreshListener)
        self.arenaAttackListDialogRefreshListener = nil

        self.attackListRefreshTb = {}
    elseif self.sd_type == "arena_rank" then
        eventDispatcher:removeEventListener("arena.rank.refresh", self.arenaRankListener)
        self.arenaRankListener = nil

        CCTextureCache:sharedTextureCache():removeTextureForKey(string.format("public/crazytank/crazytank_arena_banner%d.png", self.arenaType))
        self.arenaType = nil

        eventDispatcher:removeEventListener("arena.bp2.refresh", self.bp2RedPointListener)
        self.bp2RedPointListener = nil
    end
    
    self.sd_type = nil
    self.rankTv = nil
    self.arenaType = nil

    crazytankVoApi:removeShowedDialog(self)

    self.callback = nil
end

return crazytankArenaSmallDialog

--关卡页面
local crazytankCheckpointSmallDialog = class("crazytankCheckpointSmallDialog", smallDialog:new())

function crazytankCheckpointSmallDialog:ctor()
    crazytankVoApi:addShowedDialog(self)
end

function crazytankCheckpointSmallDialog:showCheckpointDetailDialog(layerNum)
    crazytankCheckpointSmallDialog:create():initCheckpointDetailDialog(layerNum)
end

function crazytankCheckpointSmallDialog:initCheckpointDetailDialog(layerNum)
    G_ap("public/crazytank/acCrazytankFirst_fire", 1, true)
    self.layerNum = layerNum
    self.isUseAmi = true

    self.dialogLayer = CCLayer:create()
    self.dialogLayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true)

    local sd_w, sd_h = 546, 755
    self.bgSize = CCSizeMake(sd_w, sd_h)

    local closeDialog = function()
        self:close()
        if self.monsterId and tonumber(self.monsterId) > 0 then
            -- G_rp(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.monsterId)))
        end
        G_rp("public/crazytank/acCrazytankFirst_fire", 1, true)

        if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding then
            -- if crazyTankGuideMgr.curStep == 279 then
            --     eventDispatcher:dispatchEvent("crazytank.checkpoint.guide.task")
            -- end
        end
    end

    local checkpointTitle = getlocal("crazytank_checkpointTitle", {0, 0})
    self.bgLayer, self.titleLb, self.closeBtn, self.closeMenu, self.titleLbShadow = G_CreateCrazytank_SmallDialog1(self.bgSize, {checkpointTitle}, closeDialog, self.layerNum,{addBlackBg = true} )
    self.bgLayer:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer, 2)

    self:createCheckpointDetailView()

    sceneGame:addChild(self.dialogLayer, self.layerNum)

    self.refreshListener = function (...)
        self:createCheckpointDetailView()
    end
    eventDispatcher:addEventListener("crazytank_checkpointrefresh", self.refreshListener)

    self.closeListener = function (...)
        if self.monsterId and tonumber(self.monsterId) > 0 then
            -- G_rp(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.monsterId)))    
        end
        
        G_rp("public/crazytank/acCrazytankFirst_fire", 1, true)
        self:close()
    end
    eventDispatcher:addEventListener("crazytank_closeSelf", self.closeListener)


    self.guideListener = function (event, data)
        if self.needGuideClose and self.closeBtn then
            -- crazyTankGuideMgr:setGuideStepField(279, self.closeBtn)
            -- crazyTankGuideMgr:showGuide(279)
        end
    end
    eventDispatcher:addEventListener("crazytank.checkpoint.close.guide", self.guideListener)  

    self:addForbidSp()
end

function crazytankCheckpointSmallDialog:createCheckpointDetailView()
    if self.viewLayer and tolua.cast(self.viewLayer, "CCNode") then
        self.viewLayer:removeFromParentAndCleanup(true)
        self.viewLayer = nil
    end

    self.viewLayer = CCNode:create()
    self.viewLayer:setContentSize(CCSizeMake(G_getW(self.bgLayer), G_getH(self.bgLayer)))
    self.bgLayer:addChild(self.viewLayer)

    local sd_w, sd_h = self.bgSize.width, self.bgSize.height

    local chapterRewardIconSize, checkpointRewardIconSize = 70, 80

    self.vo = crazytankVoApi:getVo()

    local cfg = crazytankVoApi:getCfg()

    local isCheckpointMax, isChapterMax = false, false
    local checkpointMax, chatperMax = #cfg.levelPve, #cfg.levelPvechapter

    local checkpointId, rewarded_chapterId = (self.vo.adventure[1] or 1), (self.vo.adventure[2] or 0)
    if checkpointId > checkpointMax then
        checkpointId = checkpointMax
        isCheckpointMax = true
    end
    if rewarded_chapterId >= chatperMax then
        rewarded_chapterId = chatperMax - 1
        isChapterMax = true
    end
    local checkpointCfg = cfg.levelPve[checkpointId]
    local chapter = Split(checkpointCfg.level, ",")
    local chapterId, subchapterId = tonumber(chapter[1]), tonumber(chapter[2])
    local rewardchapterCfg = cfg.levelPvechapter[rewarded_chapterId + 1]
    local rewardchapter = Split(cfg.levelPve[rewardchapterCfg.level].level, ",")
    local rewardchapterId, rewardsubchapterId = tonumber(rewardchapter[1]), tonumber(rewardchapter[2])

    local checkpointTitle = getlocal("crazytank_checkpointTitle", {chapterId, subchapterId})
    self.titleLb:setString(checkpointTitle)
    self.titleLbShadow:setString(checkpointTitle)

    self.monsterId = checkpointCfg.view[1]
    -- TODO 暂时写死
    -- G_ap(string.format("public/crazytank/CTB_Tk%d_Area2_Imgs", tonumber(self.monsterId)))

    G_addScale9Sp2(self.viewLayer, ccp( G_getW(self.viewLayer) * 0.5 , G_getH(self.viewLayer)) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(0.5,0), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 2})
    G_addScale9Sp2(self.viewLayer, ccp(G_getW(self.viewLayer) * 0.5 , 0) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(0.5,1), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 2})
    G_addScale9Sp2(self.viewLayer, ccp(0, G_getH(self.viewLayer) * 0.5) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(1,0.5), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 2})
    G_addScale9Sp2(self.viewLayer, ccp(G_getW(self.viewLayer), G_getH(self.viewLayer) * 0.5) , "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = ccp(0,0.5), callFun = closeDialog, opacity = 0, priority = -(self.layerNum - 1) * 20 - 2})


    G_addSp3(self.viewLayer, ccp( sd_w * 0.5 , 15), "crazytank_newUIBg7.png", { scale = 1, zorder = 0, anchorCcp = ccp(0.5, 0)})
    G_addSp3(self.viewLayer, ccp( sd_w * 0.5 , 15), "crazytank_newUIBg7.png", { scale = 1, zorder = 0, anchorCcp = ccp(0.5, 0)})

    --章节奖励显示
    local chapterRewardPanelBg = G_addScale9Sp2(self.viewLayer, ccp(sd_w * 0.5, sd_h - 55), "crazytank_newUIRewardBg1.png", CCRect(200, 55, 2, 2), CCSizeMake(515, 120), {anchorCcp = ccp(0.5, 1)})
    local chapterRewardTitleBg = G_addSp3(chapterRewardPanelBg, ccp(10, G_getH(chapterRewardPanelBg) - 3), "crazytank_newUIcor2.png", {anchorCcp = ccp(0, 1)})
    local chapterRewardTitleLb = G_addLb(chapterRewardTitleBg, ccp(15, G_getH(chapterRewardTitleBg) * 0.5), getlocal("crazytank_chapterreward"), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft})

    local chapterRewardList = crazytankVoApi:FormatItem(rewardchapterCfg.re)
    for k, v in pairs(chapterRewardList) do
        local icon = G_getItemIcon2(v, chapterRewardIconSize, true, self.layerNum + 1)
        icon:setAnchorPoint(ccp(0, 0.5))
        icon:setPosition(ccp(22 + (k - 1) * (chapterRewardIconSize + 10), (G_getH(chapterRewardPanelBg) - G_getH(chapterRewardTitleBg)) * 0.5 - 4))
        chapterRewardPanelBg:addChild(icon)
    end

    local chatperRewardTip = ""
    if isChapterMax then
        chatperRewardTip = getlocal("crazytank_chaperallrewarded")
    else
        chatperRewardTip = getlocal("crazytank_chapterrewardcon", {rewardchapterId, rewardsubchapterId})
    end
    G_addWrapLb2(chapterRewardPanelBg, ccp(G_getW(chapterRewardPanelBg) - 10, G_getPy(chapterRewardTitleBg) - G_getH(chapterRewardTitleBg) * 0.5 - 0), chatperRewardTip, G_getLS(18, 16), 230, {anchorCcp = Anchor.MiddleRight, fColor = G_ColorYellowPro, lbType = "right"})

    if (not isChapterMax) and (chapterId > rewardchapterId) then
        local rewardBtn, rewardMenu = G_createBotton(chapterRewardPanelBg, ccp(G_getW(chapterRewardPanelBg) - 55, (G_getH(chapterRewardPanelBg) - G_getH(chapterRewardTitleBg)) * 0.5 - 8), {getlocal("daily_scene_get"), G_getLS(22, 18),ccc3(0,0,0)}, "crazytank_newBtn5.png", "crazytank_newBtn5.png", "crazytank_newBtn5.png", function (...)

            crazytankVoApi:sockRequest("battle.advreward", {}, function (data)

                if data.reward then
                    G_takeReward(crazytankVoApi:FormatItem(data.reward), data, true)
                end

                self:createCheckpointDetailView()

                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})

            end)

        end, 1, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(1, 0.5))
    end

    -- local kuangBg = G_addScale9Sp2(self.bgLayer, ccp(sd_w * 0.5, sd_h - 208), "crazytank_kuang9.png", CCRect(7, 7, 2, 2), CCSizeMake(525, 466), {anchorCcp = ccp(0.5, 1)})

    local chapterTankPanelBg = G_addSp_noPlist(self.viewLayer, "public/crazytank/ac_kxz_checkPointNew.png", ccp(sd_w * 0.5, sd_h - 182), {anchorCcp = ccp(0.5, 1)})

    --推荐战力
    local powerBg = G_addSp3(chapterTankPanelBg, ccp(0, G_getH(chapterTankPanelBg) - 30), "crazytank_powerbg.png", {anchorCcp = Anchor.MiddleLeft})
    local recommendPowerLb = G_addLb(powerBg, ccp(30, G_getH(powerBg) * 0.5), getlocal("crazytank_recommondpower", {FormatNumber(checkpointCfg.zl)}), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft})

    local chapterTankSp = crazytankVoApi:createTank(self.monsterId, true)
    chapterTankSp:setPosition(G_getW(chapterTankPanelBg)/2,G_getH(chapterTankPanelBg)/2 + 40)
    chapterTankSp:setAnchorPoint(Anchor.MiddleCenter)
    chapterTankSp:setScale(0.8)
    chapterTankPanelBg:addChild(chapterTankSp)

    -- local checkpointRewardPanelBg = G_addSp3(self.bgLayer, ccp(sd_w * 0.5, 240), "crazytank_titlebg3.png", {anchorCcp = Anchor.MiddleCenter})
    -- local titleLb = G_addWrapLb2(checkpointRewardPanelBg, ccp(G_getW(checkpointRewardPanelBg) * 0.5, G_getH(checkpointRewardPanelBg) - 20), getlocal("crazytank_checkpointwinreward"), G_getLS(22, 18), 150, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter, fColor = G_ColorYellowPro})

    local TRewardPanelBg = G_addScale9Sp2(self.viewLayer, ccp(sd_w * 0.5, 260), "crazytank_newUIRewardBg1.png", CCRect(200, 55, 2, 2), CCSizeMake(515, 140), {anchorCcp = ccp(0.5, 1)})
    local TTitleBg = G_addSp3(TRewardPanelBg, ccp(10, G_getH(TRewardPanelBg) - 3), "crazytank_newUIcor2.png", {anchorCcp = ccp(0, 1)})
    local titleLb = G_addLb(TTitleBg, ccp(15, G_getH(TTitleBg) * 0.5), getlocal("crazytank_checkpointwinreward"), G_getLS(18, 16), {anchorCcp = Anchor.MiddleLeft})
    --关卡奖励6
    local checkpointRewardList = crazytankVoApi:FormatItem(checkpointCfg.re)
    local rnum = #checkpointRewardList
    local rx = G_getCenterSx(sd_w, checkpointRewardIconSize, rnum, 10)
    for k, v in pairs(checkpointRewardList) do
        local icon = G_getItemIcon2(v, checkpointRewardIconSize, true, self.layerNum + 1)
        icon:setAnchorPoint(ccp(0.5, 0.5))
        icon:setPosition(ccp(rx + (k - 1) * (checkpointRewardIconSize + 10), 170))
        self.viewLayer:addChild(icon)
    end

    local attackBtn, attackMenu = G_createBotton(self.viewLayer, ccp(sd_w * 0.5, 65), {getlocal("tankAtk"), G_getLS(28, 20),ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)

        -- local data = '{"ret":0,"cmd":"crazytank.battle.adventure","msg":"Success","zoneid":1,"ts":1763054899,"rnum":62,"data":{"report":{"r":1,"d":[["z21-11-1-3610-a1@6400","z11-21-1036-5364"],["z21-11-1-3609-a1@5365","z11-21-1036-4329"],["z21-11-1-3608-a1@4330-c","z21-11-1-3607-a1@4331","z11-21-1036-3295"],["z21-11-1-3606-a1@3296","z11-21-1036-2260"],["g21@1@2261@","z21-11-1-3605-a1@2262","z11-21-1036-1226"],["z21-11-1-3604-a1@1227","z11-21-1036-191"],["z21-11-1-3603-a1@192","z11-21-1036-0"]]},"reward":{"p":{"p20":1}}},"uid":1000640}'

        -- local data = '{"ret":0,"cmd":"crazytank.battle.adventure","msg":"Success","zoneid":1,"ts":1763054899,"rnum":62,"data":{"report":{"r":1,"d":[["z21-11-1-3610-a1@6400","z11-21-1036-5364"],["z21-11-1-3609-a1@5365","z11-21-1036-4329"],["z21-11-1-3608-a1@4330-c","z21-11-1-3607-a1@4331","z11-21-1036-3295"],["z21-11-1-3606-a1@3296","z11-21-1036-2260"],["g21@1@2261@","z21-11-1-3605-a1@2262","z11-21-1036-1226"],["z21-11-1-3604-a1@1227","z11-21-1036-191"],["z21-11-1-3603-a1@192","z11-21-1036-0"]]},"reward":{"p":{"p20":1}}},"uid":1000640}'

        -- local data = '{"data":{"report":{"d":[["z21-11-1-3610-a1@12800-f","f11"],["z21-11-1-3609-a1@12800","z11-21-1031-11769"],["z21-11-1-3608-a1@11770","z11-21-1031-10739"],["z21-11-1-3607-a1@10740","z11-21-1031-9709-b","z21-11-1-3606-a1@9710"],["g21@1@9711@","z21-11-1-3605-a1@9712","z11-21-1031-8681"],["z21-11-1-3604-a1@8682","z11-21-1031-7651-b","z21-11-1-3603-a1@7652"],["z21-11-1-3602-a1@7653","z11-21-1031-6622"],["z21-11-1-3601-a1@6623","z11-21-1031-5592"],["z21-11-e1-3600-a1@5593","z11-21-1031-4562"],["z21-11-d0","z11-21-1031-3531"],["z21-11-e1-3599-a1@3532","z11-21-1031-2501"],["z21-11-1-3598-a1@2502","z11-21-1031-1471"],["z21-11-e1-3597-a1@1472","z11-21-1031-441"],["21-11-d0","z11-21-1031-0"]],"r":1,"p":[[["1",3611]],[["1",12800]]]},"reward":{"p":{"p20":1}}},"rnum":35,"uid":1000640,"zoneid":1,"ts":1763072263,"msg":"Success","ret":0,"cmd":"crazytank.battle.adventure"}'

        -- local data = '{"ts":1735413341,"rnum":25,"ret":0,"cmd":"crazytank.battle.adventure","uid":9001453,"msg":"Success","zoneid":9,"data":{"report":{"r":-1,"p":[{"t":[[19,192880],[19,192880]],"h":4,"ap":7},{"t":[[19,195696],[19,195696]],"h":0,"ap":0}],"d":[["z11-21-5290-187590.6-a1900@195696","z11-22-e2-195694-a1@187591.6"],["z12-21-5743-181848.6-a2063@195696-f-c","z12-22-5390-176458.6-a1936@195696","f11"],["z21-11-4584-171874.6-a1647@195696-b","z21-12-e2-195694-a1@171875.6-f","z22-11-1-195693-a1@171876.6-c","z22-12-2-195691-a1@171877.6"],["f21","z11-21-e1-195690-a1@171878.6"],["g11@12848@184726.6@21@3588@195696@","z21-11-e11594-173132.6-a4164@195696-f","f11"],["z21-11-5340-167792.6-a1918@195696-b","z11-21-e1-195695-a1@167793.6-f","z11-21-e1-195694-a1@167794.6"],["f21","z11-21-1-195693-a1@167795.6-f"],["f21","z11-21-2-195691-a1@167796.6-f"],["f21","z11-21-e2-195689-a1@167797.6-f"],["f21","z11-21-2-195687-a1@167798.6-b","z21-11-5189-162609.6-a1864@195696"],["z21-11-4836-157773.6-a1737@195696","z11-21-2-195694-a1@157774.6-b","z21-11-d0-157774.6"],["z21-11-5340-152434.6-a1918@195696","z11-21-d0-195696"],["z21-11-e9154-143280.6-a3288@195696-b","z11-21-2-195694-a1@143281.6","z11-21-2-195692-a1@143282.6-c","z11-21-e2-195690-a1@143283.6-f"],["f21","z11-21-d0-195690-f"],["f21","z11-21-2-195688-a1@143284.6"],["z21-11-e10679-132605.6-a3835@195696-c","z21-11-d0-132605.6","z11-21-e2-195694-a1@132606.6-b","z21-11-e11493-121113.6-a4128@195696"],["z21-11-e11086-110027.6-a3982@195696-b","z11-21-d0-195696-f","z11-21-e1-195695-a1@110028.6"],["f21","z11-21-2-195693-a1@110029.6-f"],["f21","z11-21-e2-195691-a1@110030.6-b","z21-11-e9967-100063.6-a3580@195696-f"],["z21-11-5138-94925.6-a1846@195696","f11"],["z21-11-5595-89330.6-a2010@195696-b","z11-21-2-195694-a1@89331.6-f","z11-21-1-195693-a1@89332.6"],["f21","z11-21-e2-195691-a1@89333.6-f"],["f21","z11-21-e2-195689-a1@89334.6-f"],["f21","z11-21-d0-195689-b","z21-11-e10053-79281.6-a3611@195696-b","z11-21-2-195694-a1@79282.6-b","z21-11-5236-74046.6-a1881@195696-b","z11-21-2-195694-a1@74047.6"],["z21-11-e9742-64305.6-a3499@195696-b","z11-21-2-195694-a1@64306.6","z11-21-d0-195694-b","z21-11-5390-58916.6-a1936@195696"],["z21-11-e9017-49899.6-a3239@195696","z11-21-2-195694-a1@49900.6"],["z21-11-e10882-39018.6-a3908@195696-b","z11-21-d0-195696-f","z11-21-e1-195695-a1@39019.6"],["f21","z11-21-d0-195695-b","z21-11-d0-39019.6-b","z11-21-e1-195694-a1@39020.6-f"],["f21","z11-21-e1-195693-a1@39021.6-f"],["f21","z11-21-e1-195692-a1@39022.6"],["z21-11-5082-33940.6-a1826@195696-f","f11"],["z21-11-e9224-24716.6-a3313@195696-b","z11-21-e2-195694-a1@24717.6-f","z11-21-1-195693-a1@24718.6"],["f21","z11-21-d0-195693-b","z21-11-4979-19739.6-a1789@195696"],["z21-11-e8913-10826.6-a3201@195696-b","z11-21-d0-195696","z11-21-1-195695-a1@10827.6"],["z21-11-5390-5437.6-a1936@195696-b","z11-21-e2-195694-a1@5438.6","z11-21-e2-195692-a1@5439.6-f"],["f21","z11-21-e1-195691-a1@5440.6-b","z21-11-e11918-0-a4280@195696"]]}}}'

        -- local data = '{"ts":1735413341,"rnum":25,"ret":0,"cmd":"crazytank.battle.adventure","uid":9001453,"msg":"Success","zoneid":9,"data":{"report":{"r":-1,"p":[{"t":[[19,192880],[19,192880]],"h":4,"ap":7},{"t":[[19,195696],[19,195696]],"h":0,"ap":0}],"d":[["z11-21-5290-187590.6-a1900@195696","z11-22-e2-195694-a1@187591.6"],["z12-21-5743-181848.6-a2063@195696-f-c","z12-22-5390-176458.6-a1936@195696","f11"],["z21-11-4584-171874.6-a1647@195696-b","z21-12-e2-195694-a1@171875.6-f","z22-11-1-195693-a1@171876.6-c","z22-12-2-195691-a1@171877.6"],["f21","z11-21-e1-195690-a1@171878.6"],["g11@12848@184726.6@21@3588@195696@","z21-11-e11594-173132.6-a4164@195696-f","f11"],["z21-11-5340-167792.6-a1918@195696-b","z11-21-e1-195695-a1@167793.6-f","z11-21-e1-195694-a1@167794.6"],["f21","z11-21-1-195693-a1@167795.6-f"],["f21","z11-21-2-195691-a1@167796.6-f"],["f21","z11-21-e2-195689-a1@167797.6-f"],["f21","z11-21-2-195687-a1@167798.6-b","z21-11-5189-162609.6-a1864@195696"],["z21-11-4836-157773.6-a1737@195696","z11-21-2-195694-a1@157774.6-b","z21-11-d0-157774.6"],["z21-11-5340-152434.6-a1918@195696","z11-21-d0-195696"],["z21-11-e9154-143280.6-a3288@195696-b","z11-21-2-195694-a1@143281.6","z11-21-2-195692-a1@143282.6-c","z11-21-e2-195690-a1@143283.6-f"],["f21","z11-21-d0-195690-f"],["f21","z11-21-2-195688-a1@143284.6"],["z21-11-e10679-132605.6-a3835@195696-c","z21-11-d0-132605.6","z11-21-e2-195694-a1@132606.6-b","z21-11-e11493-121113.6-a4128@195696"],["z21-11-e11086-110027.6-a3982@195696-b","z11-21-d0-195696-f","z11-21-e1-195695-a1@110028.6"],["f21","z11-21-2-195693-a1@110029.6-f"],["f21","z11-21-e2-195691-a1@110030.6-b","z21-11-e9967-100063.6-a3580@195696-f"],["z21-11-5138-94925.6-a1846@195696","f11"],["z21-11-5595-89330.6-a2010@195696-b","z11-21-2-195694-a1@89331.6-f","z11-21-1-195693-a1@89332.6"],["f21","z11-21-e2-195691-a1@89333.6-f"],["f21","z11-21-e2-195689-a1@89334.6-f"],["f21","z11-21-d0-195689-b","z21-11-e10053-79281.6-a3611@195696-b","z11-21-2-195694-a1@79282.6-b","z21-11-5236-74046.6-a1881@195696-b","z11-21-2-195694-a1@74047.6"],["z21-11-e9742-64305.6-a3499@195696-b","z11-21-2-195694-a1@64306.6","z11-21-d0-195694-b","z21-11-5390-58916.6-a1936@195696"],["z21-11-e9017-49899.6-a3239@195696","z11-21-2-195694-a1@49900.6"],["z21-11-e10882-39018.6-a3908@195696-b","z11-21-d0-195696-f","z11-21-e1-195695-a1@39019.6"],["f21","z11-21-d0-195695-b","z21-11-d0-39019.6-b","z11-21-e1-195694-a1@39020.6-f"],["f21","z11-21-e1-195693-a1@39021.6-f"],["f21","z11-21-e1-195692-a1@39022.6"],["z21-11-5082-33940.6-a1826@195696-f","f11"],["z21-11-e9224-24716.6-a3313@195696-b","z11-21-e2-195694-a1@24717.6-f","z11-21-1-195693-a1@24718.6"],["f21","z11-21-d0-195693-b","z21-11-4979-19739.6-a1789@195696"],["z21-11-e8913-10826.6-a3201@195696-b","z11-21-d0-195696","z11-21-1-195695-a1@10827.6"],["z21-11-5390-5437.6-a1936@195696-b","z11-21-e2-195694-a1@5438.6","z11-21-e2-195692-a1@5439.6-f"],["f21","z11-21-e1-195691-a1@5440.6-b","z21-11-e11918-0-a4280@195696"]]}}}'

        -- local data = '{"ts":1735413341,"rnum":25,"ret":0,"cmd":"crazytank.battle.adventure","uid":9001453,"msg":"Success","zoneid":9,"data":{"report":{"r":-1,"p":[{"t":[[6,192880],[8,192880]],"h":4,"ap":7},{"t":[[19,195696],[23,195696]],"h":0,"ap":0}],"d":[["z11-21-5290-187590.6-a1900@195696","z11-22-e2-195694-a1@187591.6"],["z12-21-5743-181848.6-a2063@195696-f-c","z12-22-5390-176458.6-a1936@195696","f11"],["z21-11-4584-171874.6-a1647@195696-b","z21-12-e2-195694-a1@171875.6-f","z22-11-1-195693-a1@171876.6-c","z22-12-2-195691-a1@171877.6"],["f21","z11-21-e1-195690-a1@171878.6"],["g11@12848@184726.6@21@3588@195696@","z21-11-e11594-173132.6-a4164@195696-f","f11"],["z21-11-5340-167792.6-a1918@195696-b","z11-21-e1-195695-a1@167793.6-f","z11-21-e1-195694-a1@167794.6"],["f21","z11-21-1-195693-a1@167795.6-f"],["f21","z11-21-2-195691-a1@167796.6-f"],["f21","z11-21-e2-195689-a1@167797.6-f"],["f21","z11-21-2-195687-a1@167798.6-b","z21-11-5189-162609.6-a1864@195696"],["z21-11-4836-157773.6-a1737@195696","z11-21-2-195694-a1@157774.6-b","z21-11-d0-157774.6"],["z21-11-5340-152434.6-a1918@195696","z11-21-d0-195696"],["z21-11-e9154-143280.6-a3288@195696-b","z11-21-2-195694-a1@143281.6","z11-21-2-195692-a1@143282.6-c","z11-21-e2-195690-a1@143283.6-f"],["f21","z11-21-d0-195690-f"],["f21","z11-21-2-195688-a1@143284.6"],["z21-11-e10679-132605.6-a3835@195696-c","z21-11-d0-132605.6","z11-21-e2-195694-a1@132606.6-b","z21-11-e11493-121113.6-a4128@195696"],["z21-11-e11086-110027.6-a3982@195696-b","z11-21-d0-195696-f","z11-21-e1-195695-a1@110028.6"],["f21","z11-21-2-195693-a1@110029.6-f"],["f21","z11-21-e2-195691-a1@110030.6-b","z21-11-e9967-100063.6-a3580@195696-f"],["z21-11-5138-94925.6-a1846@195696","f11"],["z21-11-5595-89330.6-a2010@195696-b","z11-21-2-195694-a1@89331.6-f","z11-21-1-195693-a1@89332.6"],["f21","z11-21-e2-195691-a1@89333.6-f"],["f21","z11-21-e2-195689-a1@89334.6-f"],["f21","z11-21-d0-195689-b","z21-11-e10053-79281.6-a3611@195696-b","z11-21-2-195694-a1@79282.6-b","z21-11-5236-74046.6-a1881@195696-b","z11-21-2-195694-a1@74047.6"],["z21-11-e9742-64305.6-a3499@195696-b","z11-21-2-195694-a1@64306.6","z11-21-d0-195694-b","z21-11-5390-58916.6-a1936@195696"],["z21-11-e9017-49899.6-a3239@195696","z11-21-2-195694-a1@49900.6"],["z21-11-e10882-39018.6-a3908@195696-b","z11-21-d0-195696-f","z11-21-e1-195695-a1@39019.6"],["f21","z11-21-d0-195695-b","z21-11-d0-39019.6-b","z11-21-e1-195694-a1@39020.6-f"],["f21","z11-21-e1-195693-a1@39021.6-f"],["f21","z11-21-e1-195692-a1@39022.6"],["z21-11-5082-33940.6-a1826@195696-f","f11"],["z21-11-e9224-24716.6-a3313@195696-b","z11-21-e2-195694-a1@24717.6-f","z11-21-1-195693-a1@24718.6"],["f21","z11-21-d0-195693-b","z21-11-4979-19739.6-a1789@195696"],["z21-11-e8913-10826.6-a3201@195696-b","z11-21-d0-195696","z11-21-1-195695-a1@10827.6"],["z21-11-5390-5437.6-a1936@195696-b","z11-21-e2-195694-a1@5438.6","z11-21-e2-195692-a1@5439.6-f"],["f21","z11-21-e1-195691-a1@5440.6-b","z21-11-e11918-0-a4280@195696"]]}}}'

        -- local data = '{"uid":4000432,"cmd":"crazytank.battle.adventure","msg":"Success","ret":0,"ts":1689412903,"zoneid":4,"rnum":25,"data":{"report":{"d":[["z12-21-d0-195696","z21-11-7334-156555","z11-21-2-195694-a2@156557-l2"],["z12-21-1-195693","z21-11-4107-152450","z11-21-1-195692-a1@152451"],["z12-21-d0-195692","z21-11-4501-147950","z11-21-2-195690-a2@147952","#l21"],["z12-21-1-195689-b","z21-12-e11772-152910-a4802@195696-f-c","z21-12-7594-145316-a3098@195696","z21-11-7670-140282","z11-21-2-195694-a2@140284"],["g12@2133@147449@21@3681@195696@","f12","z21-11-6190-134094","z11-21-1-195695-a1@134095-l2"],["z12-21-d0-195695-b","z21-12-e8354-139095-a3408@195696-f","z21-11-4146-129949","z11-21-1-195695-a1@129950"],["f12","z21-11-3396-126554","z11-21-1-195694-a1@126555-l2"],["z12-21-d0-195694","z21-11-3396-123159","z11-21-1-195693-a1@123160"],["z12-21-1-195692-b","z21-12-e8515-130580-a3473@195696","z21-11-4225-118935","z11-21-1-195695-a1@118936","#l21"],["z12-21-2-195693","z21-11-6863-112073","z11-21-2-195691-a2@112075"],["z12-21-d0-195691","z21-11-5921-106154","z11-21-2-195689-a2@106156-l2"],["z12-21-1-195688","z21-11-3593-102563","z11-21-1-195687-a1@102564-l2"],["z12-21-d0-195687","z21-11-3554-99010","z11-21-1-195686-a1@99011"],["z12-21-d0-195686","z21-11-3554-95457","z11-21-2-195684-a2@95459","#l21"],["z12-21-2-195682-b","z21-12-6363-124217-a2596@195696-f","z21-11-6728-88731","z11-21-1-195695-a1@88732-l2"],["f12","z21-11-4541-84191","z11-21-2-195693-a2@84193"],["z12-21-d0-195693","z21-11-3830-80363","z11-21-2-195691-a2@80365","#l21"],["z12-21-2-195689","z21-11-6719-73646","z11-21-1-195688-a1@73647"],["z12-21-d0-195688-b","z21-12-7594-116623-a3098@195696","z21-11-6788-66859","z11-21-2-195694-a2@66861-l2"],["z12-21-d0-195694","z21-11-3702-63159","z11-21-1-195693-a1@63160-l2"],["z12-21-2-195691","z21-11-3501-59659","z11-21-1-195690-a1@59660"],["z12-21-d0-195690","z21-11-4225-55435","z11-21-1-195689-a1@55436","#l21"],["z12-21-1-195688","z21-11-6239-49197","z11-21-2-195686-a2@49199"],["z12-21-d0-195686","z21-11-6651-42548","z11-21-1-195685-a1@42549"],["z12-21-1-195684","z21-11-7131-35418","z11-21-1-195683-a1@35419-l2"],["z12-21-d0-195683","z21-11-3943-31476","z11-21-2-195681-a2@31478-l2"],["z12-21-2-195679-b","z21-12-4184-112439-a1707@195696-c","z21-12-4508-107931-a1839@195696-f","z21-11-3420-28058","z11-21-1-195695-a1@28059"],["f12","z21-11-3782-24277","z11-21-1-195694-a1@24278","#l21"],["z12-21-d0-195694","z21-11-5965-18313","z11-21-2-195692-a2@18315"],["z12-21-2-195690","z21-11-6993-11322","z11-21-1-195689-a1@11323-l2"],["z12-21-d0-195689-b","z21-12-3534-104397-a1442@195696-f","z21-11-3823-7500","z11-21-1-195695-a1@7501"],["f12","z21-11-4144-3357","z11-21-1-195694-a1@3358","#l21"],["z12-21-2-195692","z21-11-5828-0"],["z12-21-2-195690","z21-12-7252-97145-a2958@195696"],["z12-21-1-195695","z21-12-e11637-85508-a4747@195696"],["z12-21-d0-195696","z21-12-7662-77846-a3125@195696"],["z12-21-d0-195696-b","z21-12-e15581-62265-a6355@195696-f","z21-12-7599-54666-a3100@195696"],["f12","z21-12-6693-47973-a2730@195696-f"],["f12","z21-12-e14478-33495-a5905@195696-c","z21-12-6553-26942-a2673@195696"],["z12-21-1-195695-b","z21-12-6762-20180-a2758@195696-f","z21-12-e13926-6254-a5680@195696"],["f12","z21-12-e12134-0-a4949@195696"]],"p":[{"ap":3,"h":24,"t":[[33,163889,2],[35,164682,1]]},{"ap":0,"h":0,"t":[[1,195696,1]]}],"r":-1}}}'

        -- local data = '{"rnum":30,"data":{"report":{"r":-1,"p":[{"t":[[6,3722,1],[8,76833,2]],"ap":1,"h":1},{"t":[[19,50777,1],[23,100983,2]],"ap":0,"h":0}],"d":[["z12-21-12182-38595","z21-11-38300-0-a10686@49281","z22-12-12919-63914-m1292@99691-b","z12-22-6762-92929"],["z12-21-13119-36162-b","z21-12-30953-32961-a651@33717-m3096@33066","z21-12-31355-1606-a659@31240-f-m3136@30581","z22-12-15096-0-m1510@91419"]]}},"zoneid":4,"uid":4000409,"msg":"Success","cmd":"crazytank.battle.adventure","ts":1691082554,"ret":0}'

        -- local data = '{"zoneid":4,"cmd":"crazytank.battle.adventure","msg":"Success","data":{"report":{"d":[["z12-21-10709-46936","z21-11-e95220-0-a29043@57645","z22-12-17241-52278"],["z12-21-9436-48209","z21-12-31465-20813","z22-12-16507-4306"],["z12-21-9330-38879","z21-12-39882-0"]],"p":[{"h":1,"ap":1,"t":[[1,3722,1],[19,69519,2]]},{"h":0,"ap":0,"t":[[1,57645,1],[5,116721,2]]}],"r":-1}},"uid":4000409,"ts":1691178235,"rnum":23,"ret":0}'

        -- G_ap("public/crazytank/crazytank_boss")
        -- G_ap("public/crazytank/CTB_Tk99_Area2_Imgs")
        -- local data = '{"ts":1692083612,"cmd":"crazytank.battle.boss","data":{"crazytank":{"view":21,"info":{"bnum":22167,"bkattr":[{"atk":9000,"def":619,"hp":20000,"obg":0.5},{"add":200,"maxhp":0.303,"first":60,"attack":0.204}],"tlr":[6,3,5,4,8,7]},"r2":0,"boxup":0,"title":[605,7],"challenge":[13,1,1691862234],"wing":[0,48,{},2,[2]],"pic":"h2","level":120,"r1":66760991,"bpic":"f1","haveowned":["c7","d31","d4","f19","a7","j7","d10","j1","e4","i7","a4","h4","k7","i4","h10","i1","h1","g7","l10","b4","k16","d1","h7","g10","a10","d16","b7","e10","d7","f1","c4","k10","b10","g19","l1","l19","l7","k4","e7","e1","f10","b16","f13","k19","a1","g13","f4","d34","f7","l25","a16","c1","h34","e13","b1","g4","g1","j4","a22","j10","c13","c10","k1","h22","g22","l4","d28","h19","j19","h25","j16","d22","i10","k22","i13","b31","h13","k13","l13","b13","g16","j25","b19","a19","g28","a13","e19","l28","c16","h16","g11","e14","c14","a5","a35","l8","g20","c2","b5","j11","g14","d32","i11","b11","c23","j17","f14","j29","h14","a23","a29","b17","h2","f20","i29","c32","g26","f2","e32","f5","a14","e2","c26","k26","b8","i14","g32","j5","g34","k11","e17","j31","b25","e11","i23","g29","f12","k5","k3","f11","k17","l2","j35","c31","f8","f32","f23","c25","e3","b32","k2","c11","b35","h28","i3","e12","e23","k23","b2","h17","f26","i2","k28","g23","e20","c35","f35","g5","e31","l17","d17","e26","h23","l14","a8","d23","h35","a12","l32","d14","j9","k14","l20","c29","b20","i12","k35","i17","e6","a17","d35","a28","l35","h8","d2","a32","l23","f29","i35","k20","h3","d21","j32","j8","k9","j12","i6","l18","k32","l21","b29","b14","i31","g35","h26","a6","h5","i5","a11","l11","h11","d20","c40","e40","b40","d11","a2","k29","a26","h29","e35","j26","f3","j14","k12","b26","b9","h12","c17","d9","h32","k8","l5","i20","l26","g9","d26","a20","g3","c18","f17","e29","a9","i9","i32","h20","l9","l29","g17","j3","c15","b23","k6","j20","l12","c8","g12","j2","d8","d3","c20","e9","d6","e8","h18","i36","a33","a34","a15","e21","c12","c6","d29","l6","a21","e5","b6","e18","k18","i26","f15","d24","h9","d12","g15","d18","i8","g24","c34","j21","k30","l3","e24","c3","b3","b12","b28","i24","j6","j23","c9","g18","f34","d30","d25","h24","e25","f6","c5","d5","i15","a3","g31","f21","g6","a24","d15","b24","e34","e33","i18","k21","k36","h6","g2","a18","l15","i21","k15","b18","c21","g8","b21","a31","g21","k24","f18","h15","f9","f28","j34","b27","c28","i34","i25","g25","b15","g33","k33","c24","e15","j30","f24","d36","g36","j18","e36","l24","j24","c36","l34","j28","b33","c33","h31","j15","i28","f25","b36","l27","k27","f36","h27","b34","e30","l33","i30","h33","e27","h21","k25","j36","l31"],"ulimit":{},"boxnum":27822,"used":{"e11":["k27",119,9,[425,12920,2803,999,[["crb",0.0413],["dg",0.0876]]]],"e1":["a6",112,7,[10000,12535,10000,890,[["hpb",1.5],["ca",1.5]]]],"e2":["b29",112,6,[10000,12370,10000,873,[["mu",1],["bs",1.5]]]],"e4":["d21",110,8,[10000,12157,10000,900,[["crb",1.5],["ca",1.5]]]],"e3":["c29",109,6,[10000,11680,10000,876,[["abs",1.5],["ca",1.5]]]],"e10":["j12",112,7,[10000,12778,10000,916,[["adg",1.5],["bs",1.5]]]],"e6":["f12",112,7,[10000,12413,10000,890,[["mu",2],["cr",1.5]]]],"e12":["l21",111,8,[10000,12761,10000,900,[["ata",1.5],["ca",1.5]]]],"e7":["g26",110,6,[10000,12142,10000,861,[["avt",1.5],["ca",1.5]]]],"e8":["h26",112,6,[10000,11657,10000,890,[["adg",1.5],["cr",1.5]]]],"e9":["i3",111,7,[10000,11818,10000,871,[["cra",1.5],["da",1.5]]]],"e5":["e6",110,7,[10000,12428,10000,913,[["avt",1.5],["da",1.5]]]]},"boxup_et":0,"mount":{"g":[-18,6,6],"gc":40,"u":2,"rf":[0,8,1691166180],"m":[[1,10,{"da":0.039,"cr":0.048}],[18,27,{"da":0.047,"bs":0.077,"vt":0.036}]],"e":[[1,1691859949],[2,1691859949]]},"active":{"task":{"lb":0,"r2":{},"r1":{},"t2":{"xh":60,"bx":1000,"dl":2},"t1":{"bx":4,"dl":1},"m":1692028800,"li2":0,"z":33,"li1":0,"c1":0,"b":1,"ts":20230814,"pts":20230911,"li3":0,"j":0,"c":0,"zl":1692028800,"dl":1692028800,"c2":0},"shop":{"ts":1691867442,"b":{"i9":10}},"bz":{"lr":3,"lc":18,"ly":[13,2,3,15,7,6,20,16,4,10,8,9,14,19,17,18,24,12]},"bk":{"gz":25,"lv":30,"bl":30,"zl":30,"zq":2,"pl":7},"war":{"zs":1691856000,"pv":0,"pli":{},"st":{"d3":13,"d4":34,"d5":256,"d2":13,"d1":13},"pts":20230828,"exp":0,"z":5,"ts":1690560000,"sts":20230814,"pvp":1,"jd":5},"boss":[1239699,1692028800,6,2],"ac":{"s":5,"c":1554,"n":3}},"adventure":[257,2],"pkprop":[[0,0,0,0,0,0,0],1692028800],"boxlv":30,"fc":11703057,"exp":230990,"open_at":1692082833,"pet":{"bo":{"p2":1,"p1":1,"p0":0,"p10":1,"p13":1,"p15":0,"p18":1,"p7":1,"p4":1,"p9":1,"p3":1,"p16":1,"p5":1,"p6":1},"ref":1816313236,"exp":1670,"li":[[24,9,0,2,1],[4,1,0,2,0],[3,1,0,1,0],{},[1,1,0,1,0],{},{},{},{},{},{},{},{},[23,1,0,2,1],[21,9,0,1,1],{}],"ps":0,"war":[22,21,0,1,1],"h":1,"c":410},"props":{"p2":2750,"p1":177,"p6":15284,"p10":31871,"p12":4580,"p13":20,"p4":10,"p8":5,"p7":6,"p11":1330,"p9":234,"p3":5,"p16":4,"p5":10,"p14":78},"lastlottery":{},"task":[106,105]},"num":0,"reward":{},"damge":1239699,"report":{"d":[["z11-21-128929-99871071-b","z21-11-e11891-250120","z21-11-e11524-238596-c","z21-11-e12872-225724-c","z21-11-e12627-213097-c","z21-11-e10543-202554"],["z11-21-144514-99726557-b","z21-11-e13117-189437","z21-11-e12137-177300"],["z11-21-136013-99590544-b","z21-11-e13485-163815","z21-11-e13240-150575"],["z11-21-140263-99450281-b","z21-11-e13240-137335","z21-11-e12504-124831"],["z11-21-145930-99304351","z21-11-23251-101580"],["z11-21-153014-99151337-b","z21-11-27260-74320","z21-11-e13975-60345"],["z11-21-120428-99030909","z21-11-e13975-46370"],["z11-21-124678-98906231","z21-11-e11033-35337"],["z11-21-145930-98760301-b","z21-11-e12259-23078","z21-11-e11524-11554-c","z21-11-e12014-0"]],"p":[{"h":18,"t":[[21,262011,1]],"ap":2},{"h":0,"t":[[99,100000000,1]],"ap":0}],"r":1}},"zoneid":4,"rnum":18,"uid":4000544,"msg":"Success","ret":0}'

        -- local d = G_Json.decode(data)
        -- local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
        -- battleScene:getInstance():init(d.data, self.layerNum + 2)

        -- do return end

        if crazyTankGuideMgr.isGuiding then --关闭引导
            if crazyTankGuideMgr.curStep == 234  then
                crazyTankGuideMgr:endNewGuid()
            end

            if crazyTankGuideMgr.curStep == 170 then
                crazyTankGuideMgr:endNewGuid()
                self.needGuideClose = true
            end
        end
      
        if isCheckpointMax then
            G_showTipsDialog(getlocal("crazytank_checkpointall"))
            do return end
        end

        crazytankVoApi:sockRequest("battle.adventure", {}, function (data)
            data.btype = 1

            local battleScene = G_requireLua("game/scene/crazytank/CrazytankBattleScene")
            battleScene:getInstance():init(data, self.layerNum + 2)

        end)

    end, 1.05, -(self.layerNum - 1) * 20 - 4, nil, nil, ccp(0.5, 0.5))

    if isCheckpointMax then --全通关
        if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding then
            if crazyTankGuideMgr.curStep == 168 or crazyTankGuideMgr.curStep == 233 then
                crazyTankGuideMgr:endNewGuid()
            end
        end
    else
        if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding then
            if crazyTankGuideMgr.curStep == 168 then
                crazyTankGuideMgr:setGuideStepField(169, nil, false) --说句话
                crazyTankGuideMgr:setGuideStepField(170, attackBtn, false) --点攻击按钮
                crazyTankGuideMgr:toNextStep()
            elseif crazyTankGuideMgr.curStep == 233 then
                crazyTankGuideMgr:setGuideStepField(234, attackBtn) --点攻击按钮
                crazyTankGuideMgr:showGuide(234)
            end
        end
    end
end

function crazytankCheckpointSmallDialog:addForbidSp()
    G_addScale9Sp2(self.bgLayer, ccp(self.bgSize.width * 0.5, self.bgSize.height), "BlackBg.png", CCRect(2, 2, 2, 2), self.bgSize, {layerNum = self.layerNum, anchorCcp = ccp(0.5, 0), opacity = 0, callFun = function()
        self:close()
    end})
    G_addScale9Sp2(self.bgLayer, ccp(self.bgSize.width * 0.5, 0), "BlackBg.png", CCRect(2, 2, 2, 2), self.bgSize, {layerNum = self.layerNum, anchorCcp = ccp(0.5, 1), opacity = 0, callFun = function()
        self:close()
    end})
end

function crazytankCheckpointSmallDialog:dispose()
    if self.refreshListener then
        eventDispatcher:removeEventListener("crazytank_checkpointrefresh", self.refreshListener)
        self.refreshListener = nil
    end
    if self.closeListener then
        eventDispatcher:removeEventListener("crazytank_closeSelf", self.closeListener)
        self.closeListener = nil
    end
    if self.guideListener then
        eventDispatcher:removeEventListener("crazytank.checkpoint.close.guide", self.guideListener)
    end
    self.guideListener = nil

    crazytankVoApi:removeShowedDialog(self)
end

return crazytankCheckpointSmallDialog

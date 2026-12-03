-- local crazytankDialog = class("crazytankDialog", commonDialog:new())
local baseLayer = G_requireLua("componet/baseLayer")
local crazytankDialog = class("crazytankDialog", baseLayer)

function crazytankDialog:ctor(layerNum)
    crazytankDialog.super.ctor(self)

    self.layerNum = layerNum
    self.allEquipTb = {}

    self.oldOpenTypeTb = {}

    self.haveMainTankReward = crazytankVoApi:haveTaskReward()
    self.mainTankTime = G_getCurDeviceMillTime()

    self.oldBoxNum = crazytankVoApi:getResourceNum("p1")
    self.openBoxTime = G_getCurDeviceMillTime()
    self.showRedPoint = false
    self.wk_responsed = false

    --开箱子临时
	G_ap("boatImage/pressedPkg/newBattleImage", 1)   --战斗死亡动画
	G_ap("boatImage/pressedPkg/newBattleImage2", 1)   --战斗死亡动画
	G_ap("boatImage/pressedPkg/newBattleImage3", 1)   --战斗死亡动画
	
	G_ap("public/crazytank/guildImages",1)
	-- G_ap("public/crazytank/crazytank_mount_icon_de",1)	

	G_ap("boatImage/pressedPkg/newBoat/boat74Image",1)
	G_ap("boatImage/pressedPkg/newBoat/boat75Image",1)
	G_ap("boatImage/pressedPkg/newBoat/boat78Image",1)
	G_ap("boatImage/pressedPkg/newBoat/boat79Image",1)
	G_ap("boatImage/pressedPkg/newBoat/boat80Image",1)
	G_ap("boatImage/pressedPkg/newBoat/boat81Image",1)
	G_ap("boatImage/pressedPkg/newBoat/boat82Image",1)

	G_ap("public/crazytank/crazytank_newUI")
	-- G_ap("public/crazytank/youhuaUI") 
    G_ap("public/crazytank/crazytank_loadingUI") 
	G_ap("public/crazytank/crazytank_equipimgs")
	G_ap("public/crazytank/crazytank_equipimgs2")
	G_ap("public/crazytank/crazytank_equipimgs3")

	G_ap("public/crazytank/acOpenBox")          --新增图片  
	G_ap("public/crazytank/acOpenBoxEffect")    --新增图片  
	G_ap("public/crazytank/acOpenBoxEffect1")   --新增图片  
    G_ap("public/crazytank/acOpenBoxImage")     --新增图片  
end

function crazytankDialog:onEnter()
    self:initTableView()
end

function crazytankDialog:onExit()
    self:dispose()
end

function crazytankDialog:insetOldTypeOneTime(fid,openType)
    --数据只初始化一次，然后在点击其相应接口时，再判断是否需要拉取最新数据
    if self.oldOpenTypeTb[fid] == nil then
        self.oldOpenTypeTb[fid] = openType
    end
end
function crazytankDialog:checkAndChangeFuncOpenType(fid)

    local newType = crazytankVoApi:isFuncOpen(fid)

    if self.oldOpenTypeTb[fid] ~= newType then 
        self.oldOpenTypeTb[fid] = newType
        return true
    end
    return false
end

function crazytankDialog:initTableView()
   

    -- G_ap("public/crazytank/crazywk_study")
    G_ap("public/crazytank/crazytank_imgs", nil, true)
    G_ap("public/crazytank/crazytank_imgs2", nil, true)
    -- if G_isApplyVersion() then
    --     G_ap("public/crazytank/hxtextures/crazytank_newUIimgs1", 1, true)
    --     G_ap("public/crazytank/hxtextures/crazytank_imgs3", 1, true)
    -- else
        G_ap("public/crazytank/crazytank_newUIimgs1", nil, true)
        G_ap("public/crazytank/crazytank_imgs3", nil, true)
    -- end
    -- G_ap("public/crazytank/crazytank_tankicons")
    -- G_ap("public/crazytank/crazy_head", 1)
    if G_isGermony() == true then
        G_ap("public/crazytank/crazypet_qualityImgs_DE")
    else
        G_ap("public/crazytank/crazypet_qualityImgs")
    end

    crazytankVoApi.isInCrazytankGame = true

    self.vo = crazytankVoApi:getVo()
    self.cfg = crazytankVoApi:getCfg()
    self.petcfg = crazytankVoApi:getPetCfg()

    self.funcOpenFlagTb = {}

    self.useindex = nil
    if crazytankVoApi:isHasLastLotteryEquip() then
        local eId = self.vo.lastlottery[1]
        self.useindex = crazytankVoApi:getEquipIndexById(eId)
    end

    local savedata = crazytankVoApi:getSaveData()

    self.equipHandleType = savedata.ew or 1
    if not crazytankVoApi:isFuncOpen(1) then
        self.equipHandleType = 1
    end
    self.boxup_flag = false
    if self.vo.boxup_et > base.serverTime then
        self.boxup_flag = true
    end

    self.bgLayer = CCLayer:create()
    self:addChild(self.bgLayer)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    local function tmpFunc()
        
    end
    local rect=CCSizeMake(640,G_VisibleSize.height)
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_openBox_sc9_floor.png",CCRect(10, 10, 1, 1),tmpFunc)
    dialogBg:setContentSize(CCSizeMake(G_SW,G_SH))
    -- dialogBg:ignoreAnchorPointForPosition(false)
    dialogBg:setAnchorPoint(CCPointMake(0.5,0.5))
    dialogBg:setPosition(CCPointMake(G_SW / 2,G_SH / 2))
    self.bgLayer:addChild(dialogBg)

    --水波
    G_ap("boatImage/newUI2/newUI_tankFactoryEff", 1, true)
    local effSp=G_addOneEff(self.bgLayer, ccp(G_SW*0.5, G_SH-364), 15, "newUI_boat_eff1_wave", {delay = 0.08, scale = 2, childNum=1})

    local getBtnReward = function ()
        crazytankScene:dispose()
    end
    local getBtn,getBtnMenu,getBtnLb= G_addBtn(self.bgLayer,self.layerNum + 1,ccp(0,G_SH -95),"","ac_openBox_return.png","ac_openBox_return.png",getBtnReward,{anchorCcp = ccp(0,0.5)})

   

    local str = getlocal("activity_timeLabel") .. " :  ",G_getLS(20,16)
    local timeStr=activityVoApi:getActivityTimeStr(self.vo.st,self.vo.et - 86400)
    local time = str .. timeStr
    local timeLabel=GetTTFLabel(time,G_getLS(20,16))
    timeLabel:setAnchorPoint(ccp(0.5,0.5))

    local maskTime = G_addScale9Sp2(self.bgLayer, ccp(90, G_SH -95), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_getW(timeLabel) + 20, 35), {anchorCcp = ccp(0,0.5), opacity = 255, priority = -(self.layerNum - 1)*20-5, callFun = function ()
        
    end})
    timeLabel:setPosition(ccp(G_getW(maskTime) / 2, G_getH(maskTime) / 2))
    maskTime:addChild(timeLabel)

    self.iphone4_addHeight = G_iphoneType_4 and 20 or 0
    self.iphone4_funcBottom_addHeight = G_iphoneType_4 and 28 or 0

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local pic1 = "public/crazytank/ac_openBox_main_banner.png"
    -- local pic1 = "public/crazytank/crazytank_mainbg.jpg"
    local pic2 = "public/crazytank/crazytank_bottom.png"
    local pic3 = "public/crazytank/crazytank_bottom2.png"
    -- if G_isApplyVersion() then
    --     pic1 = "public/crazytank/hxtextures/crazytank_mainbg.jpg"
    --     pic2 = "public/crazytank/hxtextures/crazytank_bottom.png"
    --     pic3 = "public/crazytank/hxtextures/crazytank_bottom2.png"
    -- end
    local mainBg = G_addSp_noPlist(self.bgLayer, pic1, ccp(G_SW * 0.5, G_SH + self.iphone4_addHeight), {anchorCcp = ccp(0.5, 1)})
    mainBg:setVisible(false)
    pic2 = G_iphoneType_4 == true and "public/crazytank/crazytank_bottom_iphone4.png" or "public/crazytank/crazytank_bottom.png"
    local bottomBg = G_addSp_noPlist(self.bgLayer, pic2, ccp(G_SW * 0.5, G_getPy(mainBg) - 604 + 20), {anchorCcp = ccp(0.5, 1)})
    if G_iphoneType_4 then
        G_setP(bottomBg, ccp(G_SW * 0.5, G_getH(bottomBg)))
    else
        local bottomBg2 = G_addSp_noPlist(self.bgLayer, pic3, ccp(G_SW * 0.5, G_getPy(bottomBg) - G_getH(bottomBg)), {anchorCcp = ccp(0.5, 1)})    
    end

    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

 
    self:initBattleRoleInfoView()
    self:initTopView()
    self:initEquipGridView()
    self:initBaseAttributesView()
    self:initTreasureBoxView()
    self:initButtonListView()

    self:refreshFuncOpen()

    self.taskIsHide = false
    
    function hideTaskView()
        if self.v_taskpanel == nil then
            do return end
        end
        if self.taskIsHide == false then
            self.v_taskpanel:setPosition(ccp(9999,9999))
            self.taskIsHide = true
            self.taskArrow:setScaleY(-1)
        else
            local taskPanelPosY = G_iphoneType_4 and 340 or (G_SH - 748 + 82 - 5)
            self.v_taskpanel:setPosition(ccp(G_SW/2, taskPanelPosY))
            self.taskIsHide = false
            self.taskArrow:setScaleY(1)
        end
    end
    local taskArrowPosY = G_iphoneType_4 and 375 or (G_SH - 748 + 82 + 45)
    self.taskArrow = G_addSp3(self.bgLayer, ccp(G_SW/2, taskArrowPosY), "crazytank_upArrow.png", {anchorCcp = ccp(0.5,0.5), clickWait=true,callFun = hideTaskView, zorder = 2, priority = -(self.layerNum - 1) * 20 - 5})
    G_addScale9Sp2(self.taskArrow, ccp(G_getW(self.taskArrow)/2, G_getH(self.taskArrow)/2), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_getH(self.taskArrow)), {anchorCcp = ccp(0.5,0.5), opacity = 0, priority = -(self.layerNum - 1)*20-6, callFun = hideTaskView})
    self:initTaskView()

    self.overDayEventListener = function ( ... )
        -- local function syncHandler()
            crazytankVoApi:dailyRewardOverDay()
            eventDispatcher:dispatchEvent("ctdr_overDay")
        -- end
        -- G_SyncData(syncHandler)
    end
    eventDispatcher:addEventListener("overADay", self.overDayEventListener)

    self.refreshListener = function (event, data)
        if data.action == "resources" or data.action == "userinfo" then
            if data.isneedsync == true then
                -- G_SyncData(function ()
                    self:refreshTopView(data.isMilitaryRankChanged)
                -- end)
            else
                self:refreshTopView(data.isMilitaryRankChanged)
            end
        elseif data.action == "btnList_refresh" then
            self:initButtonListView()
        elseif data.action == "treasurebox_refresh" then
            self:refreshTreasureBoxView()
            if data.isneedsync == true then
                crazytankVoApi:sockRequest("get", {}, function (...)
                    if self:isClosed() then
                        do return end
                    end
                    self:refreshTreasureBoxView()
                end)
            end
        elseif data.action == "autolottery" then
            self.auto = crazytankVoApi:getTreasureBoxAutoLotterySettings()
            if not self:checkCanAutoLottery() then
                do return end
            end
            crazytankVoApi:setAutoLotteryStatus(true)
            self:doTreasureBoxLottery()
            self:playChilunAutoAnim()
        elseif data.action == "task_refresh" or data.action == "task.changed" then
            -- if self:checkAndChangeFuncOpenType(19) then 
            --     local function callback()
            --         if self:isClosed() then
            --             do return end
            --         end
            --         self:refreshOtherFunctions() 
            --     end
            --     crazytankVoApi:sockRequest("pet.entry", {},callback)
            -- end
            self:initTaskView()
            self:refreshTreasureBoxView()
            self:refreshTopView()
        elseif data.action == "airship.refresh" or data.action == "tank.refresh" then
            self:refreshBaseAttributesView()
            self:initBattleRoleInfoView()
        elseif data.action == "treasurebox.equip" then
            self:initTreasureBoxView()
        elseif data.action == "otherfunc.refresh" then
            self:refreshOtherFunctions()
        elseif data.action == "attributes" then
            self:refreshBaseAttributesView()
        elseif data.action == "airship.guide" then --飞艇引导
            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 190 then
                crazyTankGuideMgr:setGuideStepField(191, self.airshipBtn)
                crazyTankGuideMgr:toNextStep()
            end
        elseif data.action == "acTflb" then
            self:refreshAcTflbFunction(true)
        end
    end
    eventDispatcher:addEventListener("crazytank.dialog.refresh", self.refreshListener)

    self.guideLis = function(event, data)
        if data and data.step then
            if data.step == 168 or data.step == 171 or data.step == 174 or data.step == 177 or 
                data.step == 182 or data.step == 187 or data.step == 194 or data.step == 199 
                or data.step == 206 or data.step == 209 or data.step == 255 or data.step == 270 
                 or data.step == 273 or data.step == 252 or data.step == 283 or data.step == 289 or data.step == 292 then

                --关了自动开宝箱
                if crazytankVoApi:isAutoLottery() then
                    crazytankVoApi:setAutoLotteryStatus(false)
                    G_showTipsDialog(getlocal("crazytank_autostoptip"))
                    self:removeChilunAutoAnim()
                end

                --关了所有弹窗
                -- activityAndNoteDialog:closeAllDialog()
                crazytankVoApi:closeAllShowedDialog()
                
                --如果有装备页面，关了
                self:closeLotteryEquipCompareDetailView()

                -- if crazyTankGuideMgr.curStep == 199 or crazyTankGuideMgr.curStep == 270 then
                --     self:closeFubenFuncList()
                -- end
            end
            if data.step == 259 or data.step == 260 then
                eventDispatcher:dispatchEvent("crazytank.guide.pet", {step = data.step})
            end
        end
    end
    eventDispatcher:addEventListener("crazytank.guide.step", self.guideLis)

    self.guideClickTaskLis = function(event, data)
    --     --屏蔽引导 将领
    --     if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 279 then
    --         if self.taskIsHide then
    --             crazyTankGuideMgr:endNewGuid()
    --         else
    --             if self.v_taskpanel then
    --                 crazyTankGuideMgr:setGuideStepField(280, self.v_taskpanel)
    --                 crazyTankGuideMgr:toNextStep()
    --             else
    --                 crazyTankGuideMgr:endNewGuid()
    --             end
    --         end
    --     end
    end
    eventDispatcher:addEventListener("crazytank.checkpoint.guide.task", self.guideClickTaskLis)

    self.chatMsgUpdateListener = function (...)
        self.isChatMsgUpdate = true
    end
    eventDispatcher:addEventListener("chatmsg.update", self.chatMsgUpdateListener)

    self.equipRefreshListener = function (event, data)
        if data.action == "fumo" or data.action == "cancelfumo" then
            self:refreshBaseAttributesView()
            self:refreshEquipGridView(data.eid)
        end
    end
    eventDispatcher:addEventListener("equip.refresh", self.equipRefreshListener)

    self.userPayListener= function(event,data)
        local zgpid = crazytankVoApi:getActivityCfg().boxfreeb1[1].pid
        local zgdepid = crazytankVoApi:getActivityCfg().boxfreeb1[1].depid
        local activeVo = crazytankVoApi:getActiveVo()
        --开箱子得军费活动
        local paymentId = 0
        if data.payment and data.payment.itemId then
            paymentId = tonumber(data.payment.itemId)
        end

        -- if data.reward then
        --     FormatItem2(data.reward, true, true)
        -- end

        if paymentId == zgpid or paymentId == zgdepid then
            local curBoxNum = activeVo.JFData.c
            local needBoxNum = crazytankVoApi:getActivityCfg().boxopennum[activeVo.JFData.s] or crazytankVoApi:getActivityCfg().boxopennum[#crazytankVoApi:getActivityCfg().boxopennum]
            local canGetNum = crazytankVoApi:getActivityCfg().boxfreeb1[1].min + math.floor((crazytankVoApi:getActivityCfg().boxfreeb1[1].max - crazytankVoApi:getActivityCfg().boxfreeb1[1].min)*curBoxNum/needBoxNum)
            local reward = {u={{}}}
            reward.u[1][crazytankVoApi:getActivityCfg().boxfreeb1[1].item] = canGetNum

            FormatItem2(reward,false,true)
            if data.userinfo and data.userinfo.b1 then
            else
                for k, v in pairs(FormatItem(reward)) do
                    if v.type == "u" and v.key == "b1" then
                        -- playerVoApi:setB1(crazytankVoApi:getB1() + v.num)
                    end
                end
            end
        end

        crazytankVoApi:sockRequest("get", {}, function ()
            if self:isClosed() then
                do return end
            end
            local paymentId = 0
            if data.payment and data.payment.itemId then
                paymentId = tonumber(data.payment.itemId)
            end

            local newgfEventKeyTb = {"shell_gift_bag", "engine_gift_bag", "radar_gift_bag"}
            local isnewgf = false
            for k, v in pairs(self.cfg.newgf) do
                if tonumber(paymentId) == v.pid or tonumber(paymentId) == v.depid then
                    isnewgf = true
                    crazytankVoApi:sendPaymentTrackEvent(newgfEventKeyTb[k])    
                    do break end
                end
            end

            if isnewgf then
                local tipStr = getlocal("vip_tequanlibao_goumai_success")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                            tipStr, 28)

                self:initTreasureBoxView()
                self:refreshTreasureBoxView()
                self:refreshTopView()

                crazytankVoApi:sendChatAnnouncement(1, {giftId = 1})

                do return end
            end

            --终身卡
            if self.cfg.func2.pid == paymentId or (G_isGermony() and self.cfg.func2.depid == paymentId) then
                local tipStr = getlocal("vip_tequanlibao_goumai_success")
                --飘字
                smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                    tipStr, 28)
                self:refreshTopView()
                self:refreshBaseAttributesView()

                eventDispatcher:dispatchEvent("crazytank.lifelongcard", {})

                crazytankVoApi:sendPaymentTrackEvent("lifetime_card")

                crazytankVoApi:sendChatAnnouncement(1, {giftId = 2})
                do return end
            end

            --成长礼包
            if paymentId == self.cfg.rolefd[1] or paymentId == self.cfg.boxfd[1] then
                eventDispatcher:dispatchEvent("crazytank.growup.push")
                if paymentId == self.cfg.rolefd[1] then
                    crazytankVoApi:sendPaymentTrackEvent("growth_pack")
                    crazytankVoApi:sendChatAnnouncement(1, {giftId = 3})
                elseif paymentId == self.cfg.boxfd[1] then
                    crazytankVoApi:sendPaymentTrackEvent("box_upgrade_pack")
                    crazytankVoApi:sendChatAnnouncement(1, {giftId = 4})
                end
                return
            end

            local ismountgf, mountgfid = false, 0 --将领礼包
            for k, v in pairs(self.cfg.mountgf) do
                if paymentId == v.pid then
                    ismountgf = true
                    mountgfid = k
                    do break end
                end
            end  
            if ismountgf then
                eventDispatcher:dispatchEvent("crazytank.mountfirst.push")

                local mountgf = self.cfg.mountgf[mountgfid]
                if mountgf and mountgf.r then
                    local rewardList = crazytankVoApi:FormatItem(mountgf.r)
                    for k, v in pairs(rewardList) do
                        if v.type == "cm" and v.eType == "m" then
                            crazytankVoApi:sendChatAnnouncement(3, {mountId = v.id})
                            do break end
                        end
                    end
                end
                return 
            end        

            --月卡
            if paymentId == self.cfg.func.pid or (self.cfg.func.depid and paymentId == self.cfg.func.depid) then
                eventDispatcher:dispatchEvent("crazytank.monthcard.push")
                crazytankVoApi:sendPaymentTrackEvent("monthly_card")
                return 
            end

            local activeCfg = crazytankVoApi:getActivityCfg()
            local activeVo = crazytankVoApi:getActiveVo()
            --关卡战令回购
            for k, v in pairs(activeCfg.aclv) do
                if paymentId == v.pid or (G_isGermony() and paymentId == v.depid) then
                    local rewardNum = 0
                    for kk, vv in pairs(crazytankVoApi:getActivityCfg().aclvlist[k]) do
                        if vv.num <= (activeVo.bp1LvLog["d"..k] or 0) then
                            rewardNum = kk
                        else
                            break
                        end
                    end
                    local tempTb = {}
                    for i = 1,rewardNum, 1 do
                        table.insert(tempTb,G_clone(crazytankVoApi:getActivityCfg().aclvlist[k][i].gems))
                    end
                    FormatItem2(G_mergeAllRewards(tempTb),false,true)
                    if data.userinfo and data.userinfo.b1 then
                    else
                        for k, v in pairs(FormatItem(G_mergeAllRewards(tempTb))) do
                            if v.type == "u" and v.key == "b1" then
                                -- playerVoApi:setB1(crazytankVoApi:getB1() + v.num)
                            end
                        end
                    end
                    
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "treasurebox_refresh"})
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                    eventDispatcher:dispatchEvent("crazytank.payment", {payment = {name = "battlepass", pid = paymentId}})

                    crazytankVoApi:sendPaymentTrackEvent("conquest_deluxe_pass")
                    return 
                end
            end

            --pvp战令购买
            if activeCfg.acpvp1[1].pid == paymentId or (G_isGermony() and activeCfg.acpvp1[1].depid == paymentId) then
                eventDispatcher:dispatchEvent("crazytank.payment", {payment = {name = "battlepass", pid = paymentId}})
                return
            end

            --任务战令购买
            if activeCfg.rwzl[1].pid == paymentId or (G_isGermony() and activeCfg.rwzl[1].depid == paymentId) then
                eventDispatcher:dispatchEvent("crazytank.payment", {payment = {name = "battlepass", pid = paymentId}})

                crazytankVoApi:sendPaymentTrackEvent("train_deluxe_pass")
                return
            end

            local zgpid = crazytankVoApi:getActivityCfg().boxfreeb1[1].pid
            local zgdepid = crazytankVoApi:getActivityCfg().boxfreeb1[1].depid
            local activeVo = crazytankVoApi:getActiveVo()
            --开箱子得军费活动
            if paymentId == zgpid or paymentId == zgdepid then
                eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                eventDispatcher:dispatchEvent("crazytank.JFActive.refresh")

                crazytankVoApi:sendChatAnnouncement(1, {giftId = 5})
                return 
            end

            --宠物礼包
            local ispetgf, petgfid = false, 0 --将领礼包
            for k, v in pairs(crazytankVoApi:getActivityCfg().petgf) do
                if G_isZhCNorZhTW() then
                    if paymentId == v.pid then
                        ispetgf = true
                        petgfid = k
                        do break end
                    end
                else
                    if paymentId == v.depid then
                        ispetgf = true
                        petgfid = k
                        do break end
                    end
                end
            end  
            if ispetgf then
                eventDispatcher:dispatchEvent("crazytank.petgf.push")
                
                if petgfid and petgfid > 0 then
                    local petgf = crazytankVoApi:getActivityCfg().petgf[petgfid]
                    if petgf and petgf.r then
                        local rewardList = crazytankVoApi:FormatItem(petgf.r)
                        for k, v in pairs(rewardList) do
                            if v.type == "pe" then
                                crazytankVoApi:sendChatAnnouncement(2, {petId = v.id})
                                do break end
                            end
                        end
                    end
                end
                return 
            end

            --挖矿礼包
            local wkgiftid = nil
            for k, v in pairs(crazytankVoApi:getActivityCfg().wkgf) do
                if tonumber(paymentId) == v.pid or tonumber(paymentId) == v.depid then
                    wkgiftid = k
                    do break end
                end
            end
            if wkgiftid then
                crazytankMineVoApi:get(function ()
                    eventDispatcher:dispatchEvent("crazytank.minegf.push")
                    local gift = crazytankVoApi:getActivityCfg().wkgf[wkgiftid].r
                    local rewardList = crazytankVoApi:FormatItem(gift)
                    G_showRewardTip(rewardList, true)
                end)
                return 
            end

            local dbEventKeyTb = {"fund_purchase_0.99", "fund_purchase_5.99", "fund_purchase_15.99", "fund_purchase_32.99", "fund_purchase_46.99", "fund_purchase_92.99"}
            local dbCfg = crazytankVoApi:getActivityCfg().db
            for k, v in pairs(dbCfg) do
                if (v.pid == tonumber(paymentId)) or (v.depid == tonumber(paymentId)) then
                    eventDispatcher:dispatchEvent("crazytank.dialog.refresh", {action = "resources"})
                    eventDispatcher:dispatchEvent("crazytank.jf.recharge", {})
                    self:refreshTreasureBoxView()

                    crazytankVoApi:sendPaymentTrackEvent(dbEventKeyTb[k])
                end
            end

            local cflbZgpid = crazytankVoApi:getCurTriggerGiftZgPid()
            if cflbZgpid and paymentId == cflbZgpid then
                crazytankVoApi:getTriggerGiftRewardByZgPid(paymentId)
            end
            crazytankVoApi:getNewPlGift2RewardByZgPid(paymentId)
            
            self:refreshAcTflbFunction()
        end)
    end
    eventDispatcher:addEventListener("user.pay.push",self.userPayListener)

    self.curpower = crazytankVoApi:getPower()

    self.requestArr = {"karena.get", "war.entry"}

    local function doRequest()
        if self:isClosed() then
            do return end
        end
        local cmd = self.requestArr[1]
        if cmd then
            local args, isOpen = {}, false
            if cmd == "arena.get" then
                isOpen = crazytankVoApi:isFuncOpen(3)
                args = {page = 1}
            elseif cmd == "tower.get" then
                isOpen = crazytankVoApi:isFuncOpen(20)
            elseif cmd == "wk.entry" then
                isOpen = crazytankVoApi:isFuncOpen(34)
            elseif cmd == "karena.get" then
                isOpen = crazytankVoApi:isAdvanceArenaOpen()
            elseif cmd == "war.entry" then
                local f24 = crazytankVoApi:isFuncOpen(24)
                local f25 = crazytankVoApi:isFuncOpen(25)
                local f26 = crazytankVoApi:isFuncOpen(26)
                if f24 or f25 or f26 then
                    isOpen = true
                end
                args = {ops=G_getWeeTs(base.startTs)}
            elseif cmd == "mail.list" then
                isOpen = true
            elseif cmd == "rank.ranklist" then
                isOpen = true
            end
            
            table.remove(self.requestArr, 1)

            if isOpen then
                if cmd == "mail.list" then 
                    socketHelper:emailList(5,0,0,function(fn, data) 
                        local ret, sData = base:checkServerData(data) 
                        doRequest() end,1)
                elseif cmd == "wk.entry" then
                    crazytankMineVoApi:get(function ( ... )
                        if self:isClosed() then
                            do return end
                        end
                        self:refreshOtherFunctions()
                        doRequest()
                        self.wk_responsed = true
                    end)
                else
                    crazytankVoApi:sockRequest(cmd, args, function ( ... )
                        if self:isClosed() then
                            do return end
                        end
                        if cmd == "tower.get" then
                            self:refreshBaseAttributesView()
                            self:refreshOtherFunctions()
                        end
                        doRequest()
                    end, false)
                end
            else
                doRequest()
            end
        end
    end

    doRequest()
    
    self:refreshRedpoints()

    -- --引导延迟下
    local tmpNode = CCNode:create()
    self.bgLayer:addChild(tmpNode)
    local arr=CCArray:create()
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function()
        crazytankVoApi:checkFuncGuide()
        local vo = crazytankVoApi:getVo()
        if vo and vo.info and vo.info.f and self.taskId and self.taskId == 1 and crazyTankGuideMgr and not crazyTankGuideMgr:checkGuide(240) then --点箱子
            crazyTankGuideMgr:setGuideStepField(240)
            crazyTankGuideMgr:setGuideStepField(241, self:getTreasureBoxGuideSp())
            crazyTankGuideMgr:showGuide(240)
        end

        -- if not noteVoApi.init then
        --     socketHelper:getNoteList(function (fn, data)
        --         local ret, sData = base:checkServerData(data)
        --         if ret == true then
        --             if sData.data.notices ~= nil then
        --                 noteVoApi:formatData(sData.data.notices)
        --                 self:refreshNoteRed()
        --             end
        --         end
        --     end)
        -- else
        --     self:refreshNoteRed()
        -- end
        
        --原本就注释了
        -- crazyTankGuideMgr:setGuideStepField(252, self.boxlvBg)
        -- crazyTankGuideMgr:showGuide(252)

    end))
    tmpNode:runAction(CCSequence:create(arr))


    -- --聊天信息
    -- if G_isOnlyCrazyTank() then
    --     self.chatBg = G_addScale9Sp2(self.bgLayer, ccp(0, 0), "ctdialog_chatbg1.png", CCRect(40, 40, 1, 1),CCSizeMake(640, 68), {anchorCcp = Anchor.LowerLeft, callFun = function (...)
    --         if newGuidMgr:isNewGuiding() == true then
    --             do return end
    --         end
            
    --         crazytankChatDialog = require "luascript/script/game/scene/gamedialog/crazytank/crazytankChatDialog"
    --         local td = crazytankChatDialog:create(self.layerNum + 1)
    --         local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, "", true, self.layerNum + 1)
    --         sceneGame:addChild(dialog, self.layerNum + 1)
    
    --     end, priority = -(self.layerNum - 1) * 20 - 3, clickWait = true, zorder = 15})
    -- else
    --     self.chatBg = G_addSp3(self.bgLayer, ccp(0, 0), "ctdialog_chatbg.png", {anchorCcp = Anchor.LowerLeft, callFun = function (...)
    --         if newGuidMgr:isNewGuiding() == true then
    --             do return end
    --         end
    
    --         crazytankChatDialog = require "luascript/script/game/scene/gamedialog/crazytank/crazytankChatDialog"
    --         local td = crazytankChatDialog:create(self.layerNum + 1)
    --         local dialog = td:init("panelBg.png", true, CCSizeMake(600, 900), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), {}, nil, nil, "", true, self.layerNum + 1)
    --         sceneGame:addChild(dialog, self.layerNum + 1)
    
    --     end, priority = -(self.layerNum - 1) * 20 - 3, clickWait = true, zorder = 15})
    
    --     --左下角切换场景按钮
    --     local goBtn, goMenu = G_createBotton(self.bgLayer, ccp(0, 0), nil, "mainUiCrazyTank.png", "mainUiCrazyTank_Down.png", "mainUiCrazyTank.png", function (...)
    
    --         if crazyTankGuideMgr.isGuiding then
    --             if crazyTankGuideMgr.curStep >= 168 and crazyTankGuideMgr.curStep <= 278 then --这些引导出了这个页面要关闭
    --                 crazyTankGuideMgr:endNewGuid()
    --             end
    --         end 
    
    --         if not G_checkGoMainBase() then
    --             do return end
    --         end
    
    --         self:closeTreasureBoxOpenAnin(true)
    
    --         sceneController:changeSceneByIndex(SCENE_MAINBASE, nil, nil, true)
    
    --         crazytankScene:beforeHideHandler()
    
    --     end, 1, -(self.layerNum - 1) * 20 - 5, 15, nil, ccp(0, 0))
    -- end
    
    -- self:setLastChat()

    self.hasInit = true


    local vo = crazytankVoApi:getVo()
    if vo.level == 1 then
        crazytankVoApi:sendLevelUpgradeTrackEvent(1)
    end
    if vo.boxlv == 1 then
        crazytankVoApi:sendBoxLevelUpgradeTrackEvent(1)
    end
end

function crazytankDialog:refreshNoteRed()
    if self.playerHeadSp then
        local tag = 9121
        local noteRedSp = self.playerHeadSp:getChildByTag(tag)
        if noteRedSp then tolua.cast(noteRedSp, "CCNode"):removeFromParentAndCleanup(true) end

        if noteVoApi:haveCrazytank() then
            G_addSp3(self.playerHeadSp, ccp(G_getW(self.playerHeadSp) - 10 , G_getH(self.playerHeadSp) - 10), "crazytank_redtip.png", 
                { tag = tag, anchorCcp = ccp(0.5, 0.5)})
        end
    end
end

function crazytankDialog:initTopView()
    local infoBg = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, G_SH), "crazytank_topinfoBg.png", {anchorCcp = ccp(0.5, 1), zorder = 5})

    self.topInfoBg = infoBg

    -- --头像，头像框展示
    -- local pic2 = playerVoApi:getPicOther() or {} -- 自己的头像框、挂件信息
    -- local selfInfo = {playerVoApi:getUid(), playerVoApi:getPlayerName(), playerVoApi:getPic(), pic2[1] or "", pic2[2] or ""}
    -- -- 头像
    -- local params = {posX=G_getW(infoBg)/2, posY=G_getH(infoBg)/2, headWidth=40, parent=infoBg, pic=selfInfo[3], border=selfInfo[4], add=selfInfo[5]}
    -- local photoSpBg,photoSp = G_addPhotoCommon(params, true)
    -- photoSpBg:setVisible(false)
    -- local size = 60
    -- -- local photoSp = crazytankVoApi:createPlayerHead(crazytankVoApi:getHead(), crazytankVoApi:getHfid(), crazytankVoApi:getMilitaryRank(), function()
    -- --     -- --PlayEffect(audioCfg.mouseClick)
    -- --     crazytankVoApi:openSetDialog(self.layerNum + 1)
    -- -- end)
    -- photoSp:setScale(size / G_getH(photoSp))
    -- photoSp:setAnchorPoint(ccp(0.5, 0.5))
    -- photoSp:setPosition(ccp(45, G_getH(infoBg) * 0.5))
    -- -- photoSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    -- -- infoBg:addChild(photoSp)

    --首页自己信息
    local pic2 = playerVoApi:getPicOther() or {} -- 自己的头像框、挂件信息
    local params = {}
    params.posX = 45
    params.posY = G_getH(infoBg) / 2
    params.headWidth = 65
    params.parent = infoBg
    params.pic = playerVoApi:getPic()
    params.border = pic2[1] or ""
    params.add = pic2[2] or ""
    local headBg ,head = G_addPhotoCommon(params,true)

    self.playerHeadSp = photoSp
    --屏蔽引导 修改昵称
    -- if not crazyTankGuideMgr:checkGuide(273) then
    --     crazyTankGuideMgr:setGuideStepField(273, photoSp)
    -- end

    local function goShopHandler()
        if not self:checkFuncOpen(10) then
            do return end
        end

        crazytankVoApi:openShopDialog(self.layerNum + 1)
    end

    local function goJfPurchaseHandler()
        if not G_isZhCNorZhTW() and not G_isGermony() then
            do return end
        end

        -- if not self:checkFuncOpen(9) then
        --     do return end
        -- end

        if G_checkClickEnable()==false then
            do return end
        end
        vipVoApi:showRechargeDialog(self.layerNum+1)

        -- crazytankVoApi:openFirstDialog(self.layerNum + 1)
    end

    local r1_viewbg = G_addSp3(infoBg, ccp(377, G_getH(infoBg) - 22), "crazytank_powerBg.png", {anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

        goShopHandler()
        
    end, clickWait = true, priority = -(self.layerNum - 1) * 20 - 4})

    local r2_viewbg = G_addSp3(infoBg, ccp(542, G_getH(infoBg) - 22), "crazytank_powerBg.png", {anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

        goJfPurchaseHandler()
        
    end, clickWait = true, priority = -(self.layerNum - 1) * 20 - 4})

    local r1_sprite = G_addSp3(r1_viewbg, ccp(12, G_getH(r1_viewbg) * 0.5), "commonPropIcon_crazytank_p2.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.4})
    --活动道具
    local r1_numlb = LabelTTFWithOutline:create(self.vo.r1, 18, false, G_ColorWhite, G_ColorBlack)
    r1_numlb:setAnchorPoint(ccp(0.5, 0.5))
    r1_numlb:setPosition(getCenterPoint(r1_viewbg))
    r1_viewbg:addChild(r1_numlb)

    local r1_addBtn, r1_addMenu = G_createBotton(r1_viewbg, ccp(G_getW(r1_viewbg) - 15.5, G_getH(r1_viewbg) * 0.5), nil, "crazytank_uiaddresBtn.png", "crazytank_uiaddresBtn_Down.png", "crazytank_uiaddresBtn.png", function (...) end, 1, -(self.layerNum - 1) * 20 - 4)

    G_addSp3(r1_addBtn, getCenterPoint(r1_addBtn), "crazytank_uiaddresBtn.png", { opacity = 0, anchorCcp = ccp(0.5, 0.5), scale = 1.5, layerNum = self.layerNum, touchNum = 5, clickWait = true, callFun = function()
        
        goShopHandler()

    end })
    G_addScale9Sp2(r1_addBtn, ccp(G_getW(r1_addBtn), G_getH(r1_addBtn)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(158, 52), {anchorCcp = ccp(1,1), opacity = 0, priority = -(self.layerNum - 1)*20-5, callFun = function ()
        
        goShopHandler()

    end})

    local r2_sprite = G_addSp3(r2_viewbg, ccp(12, G_getH(r2_viewbg) * 0.5), "IconGold.png", {anchorCcp = Anchor.MiddleCenter, scale = 1})
    -- local r2_numlb = LabelTTFWithOutline:create(crazytankVoApi:getB1(), 18, false, G_ColorWhite, G_ColorBlack)
    --钻石数量
    local r2_numlb = LabelTTFWithOutline:create(playerVoApi:getGems(), 18, false, G_ColorWhite, G_ColorBlack)
    
    r2_numlb:setAnchorPoint(ccp(0.5, 0.5))
    r2_numlb:setPosition(getCenterPoint(r2_viewbg))
    r2_viewbg:addChild(r2_numlb)

    if (G_isZhCNorZhTW() or G_isGermony()) then
        local r2_addBtn, r2_addMenu = G_createBotton(r2_viewbg, ccp(G_getW(r2_viewbg) - 15.5, G_getH(r2_viewbg) * 0.5), nil, "crazytank_uiaddresBtn.png", "crazytank_uiaddresBtn_Down.png", "crazytank_uiaddresBtn.png", function (...) end, 1, -(self.layerNum - 1) * 20 - 4)

        
        G_addSp3(r2_addBtn, getCenterPoint(r2_addBtn), "crazytank_uiaddresBtn.png", { opacity = 0, anchorCcp = ccp(0.5, 0.5), scale = 1.5, layerNum = self.layerNum, touchNum = 5, clickWait = true, callFun = function()
            
            goJfPurchaseHandler()

        end })

        G_addScale9Sp2(r2_addBtn, ccp(G_getW(r2_addBtn), G_getH(r2_addBtn)), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(158, 52), {anchorCcp = ccp(1,1), opacity = 0, priority = -(self.layerNum - 1)*20-5, callFun = function ()
            
            goJfPurchaseHandler()
            
        end})

    end

    local crazytankLevelLb = LabelTTFWithOutline:create(getlocal("fightLevel", {self.vo.level}), 18, false, G_ColorWhite, G_ColorBlack)
    crazytankLevelLb:setAnchorPoint(ccp(0, 0))
    crazytankLevelLb:setPosition(ccp(90, 0))
    infoBg:addChild(crazytankLevelLb)

    local expprogressBg = G_addSp3(infoBg, ccp(302, 10), "crazytank_expbarbg.png", {anchorCcp = Anchor.MiddleCenter, opacity = 0})

    local exprogressTimer = AddProgramTimer(expprogressBg, ccp(0, 0), 24, 25, "", nil, "crazytank_expbar.png", 26, nil, nil, nil, nil, 18)
    exprogressTimer:setAnchorPoint(Anchor.MiddleCenter)
    exprogressTimer:setPosition(getCenterPoint(expprogressBg))
    local exprogressLb = LabelTTFWithOutline:create("", 18, false, G_ColorWhite, G_ColorBlack)
    exprogressLb:setAnchorPoint(ccp(0.5, 0.5))
    exprogressLb:setPosition(getCenterPoint(exprogressTimer))
    exprogressTimer:addChild(exprogressLb)

    local powerSp = G_addSp3(infoBg, ccp(113, G_getH(infoBg) - 22), "crazytank_powerIcon.png", {anchorCcp = ccp(0.5, 0.5)})
    local powerLb = G_addBMLb(infoBg, ccp(G_getPx(powerSp) + G_getW(powerSp) * 0.5 + 5, G_getPy(powerSp) + 5), crazytankVoApi:getPower(), G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0, 0.5), scale = 0.5})

    self.crazytankLevelLb = crazytankLevelLb
    self.r1_numlb, self.r2_numlb = r1_numlb, r2_numlb
    self.exprogressTimer = exprogressTimer
    self.exprogressLb = exprogressLb
    self.powerLb = powerLb

    self:refreshTopView()
end

function crazytankDialog:initEquipGridView()

    self.equipGridLayer = CCLayer:create()
    self.equipGridLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(self.equipGridLayer)

    local icon_w, icon_h, eq_num, space_w, space_h = 78, 76, 3, 8, 8
    local total_w = icon_w * eq_num + (eq_num - 1) * space_w
    local sx = G_getCenterSx(total_w, icon_w, eq_num, space_w)
    local sy = G_SH - 175 - 76 * 0.5 + self.iphone4_addHeight
    local px, py = 0, 0
    local ep, eindex = nil, nil
    for m = 1, 4 do
        for n = 1, 3 do
            eindex = (m - 1) * 3 + n
            ep = string.format("e%d", eindex)

            px, py = G_SW - total_w - 18 + sx + (n - 1) * (icon_w + space_w), sy - (m - 1) * (icon_h + space_h)

            local equip = self.vo.used[ep]

            local saveIndex = px * 1000 + py
            self.allEquipTb[saveIndex] = self.allEquipTb[saveIndex] or {}
            self.allEquipTb[saveIndex].m = m
            self.allEquipTb[saveIndex].n = n
            
            if self.vo.used[ep] and next(self.vo.used[ep]) then --有装备
                equipIconSp = crazytankVoApi:getEquipIcon(equip[1], equip[2], equip[3], function (...)
                    -- --PlayEffect(audioCrazypetCfg.petClick)
                    local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
                    crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1)

                end)
                equipIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
                equipIconSp:setAnchorPoint(Anchor.MiddleCenter)
                equipIconSp:setPosition(ccp(px, py))
                self.equipGridLayer:addChild(equipIconSp)

                local fumodata = crazytankVoApi:getFumoData(eindex)
                local fumoLv, fumoJd, fumoActivedEt = (fumodata[1] or 0), (fumodata[2] or 0), (fumodata[3] or 0)
                if fumoActivedEt > base.serverTime then
                    local fumoMark = G_addSp3(equipIconSp, ccp(0, 0), "crazytank_fumomark.png", {anchorCcp = Anchor.MiddleLeft})
                    if fumoLv > 0 then
                        local fumoLvLb = G_addLb(equipIconSp, ccp(0, 0), tostring(fumoLv), 20, {anchorCcp = Anchor.MiddleLeft, bold = true, fColor = G_ColorBlue3})
                        G_setP(fumoLvLb, ccp(G_getW(fumoLvLb) * 0.5 + 2, G_getH(equipIconSp) - 14))
                        G_setP(fumoMark, ccp(G_getPx(fumoLvLb) + G_getW(fumoLvLb) - 4, G_getPy(fumoLvLb)))
                    else
                        G_setP(fumoMark, ccp(0, G_getH(equipIconSp) - 14))
                    end
                end

                -- local saveIndex = px * 1000 + py
                -- self.allEquipTb[saveIndex] = self.allEquipTb[saveIndex] or {}
                -- self.allEquipTb[saveIndex].m = m
                -- self.allEquipTb[saveIndex].n = n
                self.allEquipTb[saveIndex].icon = equipIconSp
            else
                equipIconSp = G_addSp3(self.equipGridLayer, ccp(px, py), "crazytank_eqk.png", {anchorCcp = Anchor.MiddleCenter})
            end
            equipIconSp:setTag(eindex)
        end
    end
end

function crazytankDialog:initBaseAttributesView()
    local attributesBg = G_addScale9Sp2(self.bgLayer, ccp(30, G_SH - 345 - 80 + self.iphone4_addHeight), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(336, 157), {anchorCcp = Anchor.UpperLeft, opacity = 255 * 0.15, zorder = 3})

    --属性详情
    local attributesDetailBg = G_addScale9Sp2(attributesBg, ccp(2, G_getH(attributesBg) - 2), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(332, 35), {anchorCcp = ccp(0, 1), clickWait=true, callFun = function (...)
        local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
        crazytankSmallDialog:showAttributesDetailDialog(self.vo, self.layerNum + 1)

    end, opacity = 255 * 0.30, priority = -(self.layerNum - 1) * 20 - 3, zorder = 3})
    local lineSp = G_addSp3(attributesDetailBg, ccp(9, G_getH(attributesDetailBg) * 0.5), "crazytank_vertical.png", {anchorCcp = Anchor.MiddleCenter})

    local attributeTitleLb = LabelTTFWithOutline:create(getlocal("crazytank_attributes"), G_getLS(22, 22), false, G_ColorWhite, G_ColorBlack)
    attributeTitleLb:setAnchorPoint(ccp(0, 0.5))
    attributeTitleLb:setPosition(ccp(28, G_getH(attributesDetailBg) * 0.5))
    attributesDetailBg:addChild(attributeTitleLb)

    local propertyDetailLb = LabelTTFWithOutline:create(getlocal("crazytank_attributesdetail"), G_getLS(16, 16), false, ccc3(255, 211, 93), G_ColorBlack)
    propertyDetailLb:setAnchorPoint(ccp(1, 0.5))
    propertyDetailLb:setPosition(ccp(G_getW(attributesDetailBg) - 25, G_getH(attributesDetailBg) * 0.5))
    attributesDetailBg:addChild(propertyDetailLb)

    local underline = G_addSp3(propertyDetailLb, ccp(G_getW(propertyDetailLb) * 0.5, 0), "croodsline.png", {anchorCcp = Anchor.MiddleCenter, color = ccc3(255, 211, 93)})
    underline:setScaleX(G_getW(propertyDetailLb) / G_getW(underline))

    local attributes = crazytankVoApi:getAttributes()
    local baseAttriTb = {"spd", "hp", "atk", "def"}
    self.baseAttributesLbTb = {}

    local bg_h, space_h, font_size, fColor, opacity = 28, 2, 16, ccc3(201, 201, 201), 255 * 0.10
    local sy = G_getH(attributesBg) - G_getH(attributesDetailBg) - bg_h * 0.5 - 2
    local py = 0
    local eakey
    for m = 1, 4 do
        py = sy - (m - 1) * (bg_h + space_h)
        eakey = baseAttriTb[m]
        local infoBg = G_addScale9Sp2(attributesBg, ccp(2, py), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(332, bg_h), {anchorCcp = Anchor.MiddleLeft, opacity = opacity})

        local attributeNameLb = LabelTTFWithOutline:create(getlocal(string.format("crazytank_property_%s", eakey), {""}), font_size, false, G_ColorWhite, G_ColorBlack)
        attributeNameLb:setAnchorPoint(ccp(0, 0.5))
        attributeNameLb:setPosition(ccp(28, G_getH(infoBg) * 0.5))
        infoBg:addChild(attributeNameLb)

        local attributeValueLb = LabelTTFWithOutline:create(crazytankVoApi:formatAttributeValue(eakey, attributes[eakey]), font_size, false, G_ColorWhite, G_ColorBlack)
        attributeValueLb:setAnchorPoint(ccp(1, 0.5))
        attributeValueLb:setPosition(G_getW(infoBg) - 25, G_getH(infoBg) * 0.5)
        infoBg:addChild(attributeValueLb)

        self.baseAttributesLbTb[eakey] = attributeValueLb
    end
end


function crazytankDialog:initTreasureBoxView()
    self.vo = crazytankVoApi:getVo()

    if self.treasureBoxSp and tolua.cast(self.treasureBoxSp, "CCSprite") then
        self.treasureBoxSp:removeFromParentAndCleanup(true)
        self.treasureBoxSp = nil
        self.treasureBoxLotteryEquipSp = nil
    end

    local addHeight, boxScale, boxPosY = 0, 1, 196
    if G_iphoneType_X then
        addHeight = 120
        boxPosY = boxPosY + addHeight
    elseif G_iphoneType_4 then
        boxScale = 0.85
        boxPosY = 130
    end

    if crazytankVoApi:isHasLastLotteryEquip() then
        self.treasureBoxSp = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, boxPosY), "crazytank_boxopened.png", {anchorCcp = ccp(0.5, 73 / 400), scale = boxScale})

        self:showTreasureBoxLotteryEquip()

        --引导用的
        G_addSp3(self.treasureBoxSp, ccp( G_getW(self.treasureBoxSp) * 0.5, G_getH(self.treasureBoxSp) * 0.5 ),
                 "guildExternal.png", {opacity = 0, anchorCcp = ccp(0.5, 0.5), tag = 100})

    else
        self.treasureBoxSp = G_addSp3(self.bgLayer, ccp(G_SW * 0.5, boxPosY), "crazytank_box.png", {anchorCcp = ccp(0.5, 73 / 400), clickWait=true,noWait=self.boxOpenNoWait,callFun = function ()
            self.boxOpenNoWait = false
            --没有这些引导步骤
            if crazyTankGuideMgr.isGuiding then
                if crazyTankGuideMgr.curStep == 216 or crazyTankGuideMgr.curStep == 217 or crazyTankGuideMgr.curStep == 239 then
                    crazyTankGuideMgr:endNewGuid()
                end

                if crazyTankGuideMgr.curStep == 248 or crazyTankGuideMgr.curStep == 245 or crazyTankGuideMgr.curStep == 243 or crazyTankGuideMgr.curStep == 241 or  crazyTankGuideMgr.curStep == 218 or crazyTankGuideMgr.curStep == 219
                    or crazyTankGuideMgr.curStep == 222 or crazyTankGuideMgr.curStep == 223  then
                    crazyTankGuideMgr:hidingGuild()
                end
            end

            local isAuto = crazytankVoApi:isAutoLottery()
            if isAuto then
                crazytankVoApi:setAutoLotteryStatus(false)
                G_showTipsDialog(getlocal("crazytank_autostoptip"))
                self:removeChilunAutoAnim()
            end

            if crazytankVoApi:isHasLastLotteryEquip() then
                do return end
            end

            local isOpening = crazytankVoApi:isTreasureBoxOpening()
            if isOpening == true then
                do return end
            end

            local num = crazytankVoApi:getResourceNum("p1")
            if num <= 0 then
                G_showTipsDialog(getlocal("crazytank_boxnull"))
                do return end
            end

            self:doTreasureBoxLottery()

        end, scale = boxScale})
        --引导用的
        G_addSp3(self.treasureBoxSp, ccp( G_getW(self.treasureBoxSp) * 0.5, G_getH(self.treasureBoxSp) * 0.5 - 40),
                 "guildExternal.png", { opacity = 0,anchorCcp = ccp(0.5, 0.5), tag = 100})

    end
    self.treasureBoxSp:setTouchPriority(-(self.layerNum - 1) * 20 - 3)

    local boxnumBgPosY, numBgHeight, numScale = G_SH - 1000, 50, 0.65
    if G_iphoneType_4 then
        boxnumBgPosY, numBgHeight, numScale = 105, 40, 0.58
    end

    --委托开箱按钮
    if not self.autoBtn then
        self.autoBtn = G_addSp3(self.bgLayer, ccp(187.5, boxnumBgPosY), "crazytank_chilunBg.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

            if not self:checkFuncOpen(18) then
                do return end
            end

            local isAuto = crazytankVoApi:isAutoLottery()
            if isAuto then
                crazytankVoApi:setAutoLotteryStatus(false)
                G_showTipsDialog(getlocal("crazytank_autostoptip"))
                self:removeChilunAutoAnim()
            end

            if crazytankVoApi:isHasLastLotteryEquip() then
                G_showTipsDialog(getlocal("crazytank_notautotip"))
                do return end
            end

            local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
            crazytankSmallDialog:showTreasureBoxAutoLotterySettingsDialog(self.layerNum + 1)

        end, priority = -(self.layerNum - 1) * 20 - 5})

        self.gearwheelSp1 = G_addSp3(self.autoBtn, ccp(16, 16), "crazytank_chilun2.png", {anchorCcp = Anchor.MiddleCenter})
        self.gearwheelSp2 = G_addSp3(self.autoBtn, ccp(32, 30), "crazytank_chilun1.png", {anchorCcp = Anchor.MiddleCenter})
    end

    if not self.treasureBoxNumLb then
        local boxnumBg = G_addScale9Sp2(self.bgLayer, ccp(G_SW * 0.5, boxnumBgPosY), "crazytank_boxnumBg.png", CCRect(5, 5, 2, 2), CCSizeMake(198, numBgHeight), {anchorCcp = Anchor.MiddleCenter})
        self.treasureBoxNumLb = G_addBMLb(boxnumBg, getCenterPoint(boxnumBg), 0, G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0.5, 0.5), scale = numScale})
    end
    self.treasureBoxNumLb:setString(crazytankVoApi:getResourceNum("p1"))

    if not self.treasureBoxLevelLb then
        local boxlvBg = G_addSp3(self.bgLayer, ccp(450.5, boxnumBgPosY), "crazytank_boxlvbg.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

            if not self:checkFuncOpen(31) then
                do return end
            end

            local showCloseGuide = false

            local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
            crazytankSmallDialog:showTreasureBoxDetailDialog(self.layerNum + 8, function()

            end)

        end, priority = -(self.layerNum - 1) * 20 - 4})

        self.treasureBoxLevelLb = LabelTTFWithOutline:create("", 18, false, G_ColorWhite, G_ColorBlack)
        self.treasureBoxLevelLb:setAnchorPoint(ccp(0.5, 0.5))
        self.treasureBoxLevelLb:setPosition(getCenterPoint(boxlvBg))
        boxlvBg:addChild(self.treasureBoxLevelLb)

        self.boxlvBg = boxlvBg

        if not crazyTankGuideMgr:checkGuide(252) then
            crazyTankGuideMgr:setGuideStepField(252, boxlvBg)
        end
    end
    self.treasureBoxLevelLb:setString(getlocal("fightLevel", {self.vo.boxlv}))

    -- if not self.treasureBoxTipSp then
        -- self.treasureBoxTipSp = G_addSp3(self.bgLayer, ccp(G_SW - 202, 72 + 60 + addHeight), "crazytank_info.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        --     G_showTipsDialog(getlocal("crazytank_pkproptip", {crazytankVoApi:getCfg().kbt[2]}))

        -- end, priority = -(self.layerNum - 1) * 20 - 5})
    -- end

    self:refreshTreasureBoxView()
end

function crazytankDialog:refreshTreasureBoxView()
    self.vo = crazytankVoApi:getVo()

    if self.treasureBoxLevelLb and tolua.cast(self.treasureBoxLevelLb, "CCLabelTTF") then
        self.treasureBoxLevelLb:setString(getlocal("fightLevel", {self.vo.boxlv}))
    end
    if self.treasureBoxNumLb and tolua.cast(self.treasureBoxNumLb, "CCLabelBMFont") then
        self.treasureBoxNumLb:setString(crazytankVoApi:getResourceNum("p1"))
    end
    -- local n = crazytankVoApi:getCfg().kbt[2]
    -- local pkprop = crazytankVoApi:getDailyPkpropInfo()
    -- if pkprop[1][1] >= n then
    --     self.treasureBoxTipSp:setVisible(true)
    --     G_setPx(self.treasureBoxTipSp, G_SW - 202)
    -- else
    --     self.treasureBoxTipSp:setVisible(false)
    --     G_setPx(self.treasureBoxTipSp, 99999)
    -- end
end
--有需要的 再往里面加
function crazytankDialog:removeAnyPointSpBeforeParentRemove( )
    if self.redpointTb then
        if self.redpointTb["eqpNwAwd"] then
            if tolua.cast(self.redpointTb["eqpNwAwd"],"CCSprite") then
                self.redpointTb["eqpNwAwd"]:removeFromParentAndCleanup(true)
            end
            self.redpointTb["eqpNwAwd"] = nil
            self.equipTipIcon = nil
        end

        if self.redpointTb["gftAwdRedTp"] then
            if tolua.cast(self.redpointTb["gftAwdRedTp"],"CCSprite") then
                self.redpointTb["gftAwdRedTp"]:removeFromParentAndCleanup(true)
            end
            self.redpointTb["gftAwdRedTp"] = nil
            self.giftListBtn = nil
        end

        if self.redpointTb["airShipRedTip"] then
            if tolua.cast(self.redpointTb["airShipRedTip"],"CCSprite") then
                self.redpointTb["airShipRedTip"]:removeFromParentAndCleanup(true)
            end
            self.redpointTb["airShipRedTip"] = nil
            self.airshipBtn2 = nil
        end

        if self.redpointTb["FuncArea"] then
            if tolua.cast(self.redpointTb["FuncArea"],"CCSprite") then
                self.redpointTb["FuncArea"]:removeFromParentAndCleanup(true)
            end
            self.redpointTb["FuncArea"] = nil
            self.funcAreaAwardEntry = nil
        end
    end
end

function crazytankDialog:initButtonListView()
    self:removeAnyPointSpBeforeParentRemove()

    if self.funcLayer and tolua.cast(self.funcLayer, "CCLayer") then
        self.funcLayer:removeFromParentAndCleanup(true)
        self.funcLayer = nil
        if self.redpointTb then
            for k, v in pairs(self.redpointTb) do
                v = nil
            end
            self.redpointTb = nil
        end
        
    end

    local addHeight = 0
    if G_getIphoneType() == G_iphoneX then
        addHeight = 120
    end

    local priority, fontSize, fontWidth, smallFoneSize = -(self.layerNum - 1) * 20 - 5, G_getLS(20, 16), 80, G_getLS(16, 16)

    local funcBtnPosX1, funcBtnPosY1 = 58, G_iphoneType_4 and 115 or 130
    local funcBtnPosX2, funcBtnPosY2 = 590, G_iphoneType_4 and 115 or 130
    local funcBtnOffsetY = G_iphoneType_4 and 75 or 95
    local funcBtnScale = G_iphoneType_4 and 0.8 or 1
    local funcBtnLbOffsetY = G_iphoneType_4 and 35 or 40
    
    local funcLayer = CCLayer:create()
    funcLayer:setAnchorPoint(ccp(0, 0))
    funcLayer:setPosition(ccp(0, 0))
    self.bgLayer:addChild(funcLayer, 6)
    self.funcLayer = funcLayer

    --关卡入口 无请求
    local checkpointBtn = G_addSp3(funcLayer, ccp(funcBtnPosX1, funcBtnPosY1 + 1 * funcBtnOffsetY + addHeight), "crazytank_checkpoint1.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        if not self:checkFuncOpen(5) then
            do return end
        end

        local crazytankCheckpointSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankCheckpointSmallDialog")
        crazytankCheckpointSmallDialog:showCheckpointDetailDialog(self.layerNum + 1)

    end, priority = priority, clickWait = true, scale = funcBtnScale})

    G_addWrapLb2(funcLayer, ccp(G_getPx(checkpointBtn), G_getPy(checkpointBtn) - funcBtnLbOffsetY), getlocal("crazytank_checkpoint"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    if not crazyTankGuideMgr:checkGuide(168) then
        crazyTankGuideMgr:setGuideStepField(168, checkpointBtn)
    end

    --基金入口
    local jjBtn = G_addSp3(funcLayer, ccp(funcBtnPosX1, funcBtnPosY1  + addHeight), "ac_openBox_jj1.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        if not self:checkFuncOpen(7) then
            do return end
        end

        crazytankVoApi:openGiftListDialog(self.layerNum + 1)

    end, priority = priority, clickWait = true, scale = funcBtnScale})

    G_addWrapLb2(funcLayer, ccp(G_getPx(jjBtn), G_getPy(jjBtn) - funcBtnLbOffsetY), getlocal("ac_openBox_btn_jj"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    self.jjBtn = jjBtn
    --屏蔽引导 挑战
    -- if not crazyTankGuideMgr:checkGuide(171) then
    --     crazyTankGuideMgr:setGuideStepField(171, challengeBtn)
    -- end

    -- --军衔
    -- local militaryRankBtn = G_addSp3(funcLayer, ccp(funcBtnPosX1, funcBtnPosY1 + addHeight), "crazytank_rank1.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --     if not self:checkFuncOpen(13) then
    --         do return end
    --     end

    --     crazytankVoApi:sockRequest("arena.get", {page = 1}, function (...)
    --         if self:isClosed() then
    --             do return end
    --         end

    --         --打开属性关联
    --         local crazytankCorrSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankCorrSmallDialog")
    --         crazytankCorrSmallDialog:create(self.layerNum + 1)

    --     end)
    -- end, priority = priority, clickWait = true, scale = funcBtnScale})

    -- G_addWrapLb2(funcLayer, ccp(G_getPx(militaryRankBtn), G_getPy(militaryRankBtn) - funcBtnLbOffsetY), getlocal("crazytank_rank"), fontSize, fontWidth + 20, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    
    --屏蔽引导 军衔
    -- if not crazyTankGuideMgr:checkGuide(174) then
    --     crazyTankGuideMgr:setGuideStepField(174, militaryRankBtn)
    -- end
    
    --竞技场入口 有请求
    local arenaBtn = G_addSp3(funcLayer, ccp(funcBtnPosX2, funcBtnPosY2 + 2 * funcBtnOffsetY + addHeight), "ac_openBox_jjc1.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        -- self:showArenaFuncList()
        --屏蔽普通竞技场 点击直接进入巅峰竞技场
        -- if not crazytankVoApi:isAdvanceArenaOpen(true) then
        --     do return end
        -- end

        if not self:checkFuncOpen(15) then
            do return end
        end

        -- self:closeArenaFuncList()

        crazytankVoApi:sockRequest("karena.get", {}, function (...)
            if self:isClosed() then
                do return end
            end

            local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
            crazytankArenaSmallDialog:showArenaRankDialog(2, self.layerNum + 1)

        end)

        -- self:closeArenaFuncList()

        -- crazytankVoApi:sockRequest("arena.get", {page = 1}, function (...)
        --     if self:isClosed() then
        --         do return end
        --     end

        --     local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
        --     crazytankArenaSmallDialog:showArenaRankDialog(1, self.layerNum + 1)

        -- end)

    end, priority = priority, clickWait = true, scale = funcBtnScale})

    G_addWrapLb2(funcLayer, ccp(G_getPx(arenaBtn), G_getPy(arenaBtn) - funcBtnLbOffsetY), getlocal("crazytank_arena"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    if not crazyTankGuideMgr:checkGuide(177) then
        crazyTankGuideMgr:setGuideStepField(177, arenaBtn)
    end
    
    -- --探索 寻宝 改排行榜 入口
    local searchGiftBtn = G_addSp3(self.bgLayer, ccp(funcBtnPosX2, funcBtnPosY2 + funcBtnOffsetY + addHeight), "crazytank_arena1.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        -- if not self:checkFuncOpen(16) then
        --     do return end
        -- end

        crazytankVoApi:openRankDialog(self.layerNum + 1)

    end, priority = priority, clickWait = true, scale = funcBtnScale})

    G_addWrapLb2(funcLayer, ccp(G_getPx(searchGiftBtn), G_getPy(searchGiftBtn) - funcBtnLbOffsetY), getlocal("seaDrillWar_tab3"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    --屏蔽引导 寻宝
    -- if not crazyTankGuideMgr:checkGuide(182) then
    --     crazyTankGuideMgr:setGuideStepField(182, searchGiftBtn)
    -- end

    --藏宝阁 珍宝箱
    local fubenBtn = G_addSp3(funcLayer, ccp(funcBtnPosX2, funcBtnPosY2 + addHeight), "ac_openBox_cbg.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        -- if G_checkClickEnable()==false then
        --     do return end
        -- else
        --     base.setWaitTime=G_getCurDeviceMillTime()
        -- end
        --PlayEffect(audioCfg.mouseClick)

        G_closeAllCommonDialog()
        mainUiQuickBtn:showDailyHappy("tjlb",self.layerNum + 1)
    end, priority = priority, clickWait = true, scale = funcBtnScale})

    G_addWrapLb2(funcLayer, ccp(G_getPx(fubenBtn), G_getPy(fubenBtn) - funcBtnLbOffsetY), getlocal("ac_openBox_btn_cbg"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    --屏蔽引导 演武
    -- if not crazyTankGuideMgr:checkGuide(199) then
    --     crazyTankGuideMgr:setGuideStepField(199, fubenBtn)
    -- end

    --  --屏蔽引导 战役
    -- if not crazyTankGuideMgr:checkGuide(270) then
    --     crazyTankGuideMgr:setGuideStepField(270, fubenBtn)
    -- end

    -- --军团
    -- local allianceBtn = G_addSp3(funcLayer, ccp(funcBtnPosX2, funcBtnPosY2 + 3 * funcBtnOffsetY + addHeight), "crazytank_alliance1.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --     if base.xdalliance ~= 1 then
    --         G_showTipsDialog(getlocal("backstage180"))
    --         do return end
    --     end
    --     if not self:checkFuncOpen(33) then
    --         do return end
    --     end

    --     crazytankVoApi:showCrazyTankAllianceDialog(self.layerNum + 1)
        
    -- end, priority = priority, clickWait = true, scale = funcBtnScale})

    -- G_addWrapLb2(funcLayer, ccp(G_getPx(allianceBtn), G_getPy(allianceBtn) - funcBtnLbOffsetY), getlocal("alliance_list_scene_name"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})
    
    --屏蔽引导  军团
    -- if not crazyTankGuideMgr:checkGuide(283) then
    --     -- crazyTankGuideMgr:setGuideStepField(283, allianceBtn)
    -- end

    local funcTopBtnList = {}

    --新人礼包
    -- local _, firstGiftAllBuy = crazytankVoApi:getFirstGiftData()
    -- if not firstGiftAllBuy and crazytankVoApi:isFuncOpen(8) then --全领完了
    --     --新人礼包
    --     local newPlayerGiftBtn = G_addSp3(funcLayer, ccp(0, 0), "crazytank_newgift.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --         if not self:checkFuncOpen(8) then
    --             do return end
    --         end

    --         crazytankVoApi:openNewJoinDialog(self.layerNum + 1)

    --     end, priority = priority, clickWait = true})
        
    --     local newPlayerGiftLb = LabelTTFWrapWithOutline:create(crazytankVoApi:getNewGiftStrUseToDialog(), smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    --     newPlayerGiftLb:setAnchorPoint(ccp(0.5, 0.5))
    --     funcLayer:addChild(newPlayerGiftLb)


    --     table.insert(funcTopBtnList, {btn = newPlayerGiftBtn, lb = newPlayerGiftLb, sortId = 1})
    --     self.newPlayerGiftBtn = newPlayerGiftBtn
    -- end

    -- --任务战令
    -- self.bp3Entry = nil
    -- local temp1,temp2 = crazytankVoApi:checkBattlePassState(3)
    -- if temp1 == true and crazytankVoApi:isFuncOpen(26) then
    --     local taskBpBtn = G_addSp3(funcLayer, ccp(0, 0), "ctBattlePass_enterIcon3.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --         if temp1 == false then
    --             do
    --                 return
    --             end
    --         end
    --         if not self:checkFuncOpen(26) then
    --             do return end
    --         end
    --         crazytankVoApi:openBattlePassSD(3, self.layerNum + 1)
    --     end, priority = priority, clickWait = true})

    --     local taskBpLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_battlePass3_title"), smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    --     taskBpLb:setAnchorPoint(ccp(0.5, 0.5))
    --     funcLayer:addChild(taskBpLb)

    --     table.insert(funcTopBtnList, {btn = taskBpBtn, lb = taskBpLb, sortId = 3})
    --     self.bp3Entry = taskBpBtn
    -- end
    
    --任务入口  有请求 ccp(45, 194 + 90 + addHeight)
    local taskBtn = G_addSp3(funcLayer, ccp(funcBtnPosX1, funcBtnPosY1 + 2 * funcBtnOffsetY + addHeight), "crazytank_taskEntry2.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        if not self:checkFuncOpen(22) then
            do return end
        end

        if crazytankVoApi:acIsStop() then
            G_showTipsDialog(getlocal("ac_openBox_timeTips"))
            do return end
        end

        local function closeCallBack()
            
        end
        crazytankVoApi:showTaskSD(self.layerNum+1,closeCallBack)

    end, priority = priority-2, clickWait = true, scale = funcBtnScale, zorder = 2})

    local taskLb = G_addWrapLb2(funcLayer, ccp(G_getPx(taskBtn), G_getPy(taskBtn) - funcBtnLbOffsetY), getlocal("task"), fontSize, fontWidth, {anchorCcp = Anchor.MiddleCenter, hAlignment = kCCTextAlignmentCenter, vAlignment = kCCVerticalTextAlignmentCenter})

    
    if not crazyTankGuideMgr:checkGuide(206) then
        crazyTankGuideMgr:setGuideStepField(206, taskBtn)
    end

    -- --礼包列表
    -- local giftListBtn = G_addSp3(funcLayer, ccp(0, 0), "crazytank_gift_list.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --     if not self:checkFuncOpen(7) then
    --         do return end
    --     end

    --     crazytankVoApi:openGiftListDialog(self.layerNum + 1)

    -- end, priority = priority, clickWait = true})

    -- local giftListBtnLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_gift_list"), smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    -- giftListBtnLb:setAnchorPoint(ccp(0.5, 0.5))
    -- funcLayer:addChild(giftListBtnLb)

    -- table.insert(funcTopBtnList, {btn = giftListBtn, lb = giftListBtnLb, sortId = 2})

    -- --战令
    -- self.bp1Entry = nil
    -- local temp1,temp2 = crazytankVoApi:checkBattlePassState(1)
    -- if temp1 == true then
    --     local function openDialog()
    --         if not self:checkFuncOpen(24) then
    --             do return end
    --         end
    --         if temp1 == false then
    --             do
    --                 return
    --             end
    --         end
    --         crazytankVoApi:openBattlePassSD(1,self.layerNum+1)
    --     end
    --     local entryBtn = G_addSp3(funcLayer, ccp(0, 0), "ctBattlePass_enterIcon1.png", {callFun = openDialog,anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2,clickWait=true,layerNum = self.layerNum,touchNum = 3})
    --     local entryLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_battlePass1_title"), smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    --     entryLb:setAnchorPoint(ccp(0.5, 0.5))
    --     funcLayer:addChild(entryLb)

    --     table.insert(funcTopBtnList, {btn = entryBtn, lb = entryLb, sortId = 4})
    --     self.bp1Entry = entryBtn
    -- end

    -- --通用冲榜
    -- self.tycbEntry = {}
    -- local activityList = activityVoApi:getMultiVersionsActivityListByActiveKey("tycb")
    -- if activityList and next(activityList) then
    --     for k, v in pairs(activityList) do
    --         local ver = Split(v, "_")[2]
    --         if acTycbVoApi and acTycbVoApi:acIsShow(ver) == true and acTycbVoApi:getShowType(ver) == 2 then
    --             local vo = acTycbVoApi:getAcVo(ver)
    --             if vo == nil or vo.acCfg == nil then
    --                 do
    --                     return
    --                 end
    --             end

    --             local ctvo = crazytankVoApi:getVo()
    --             local function openDialog()
    --                 if ctvo.level < vo.acCfg.ol then
    --                     G_showTipsDialog(getlocal("activity_newyearseve_lvllack", {vo.acCfg.ol}))
    --                     do return end
    --                 end
    --                 acTycbVoApi:main(self.layerNum+1, ver)
    --             end
                
    --             local entryBtn = G_addSp3(funcLayer, ccp(0, 0), "crazytank_tycbIcon.png", {callFun = openDialog,anchorCcp = ccp(0.5,0.5),scale = 1,childNum = 2,clickWait=true,layerNum = self.layerNum,touchNum = 3})
    --             local entryLb = LabelTTFWrapWithOutline:create("", smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    --             entryLb:setAnchorPoint(ccp(0.5, 0.5))
    --             funcLayer:addChild(entryLb)
        
    --             -- acTycbVoApi:socketTycbCall("getrank",v,function ()
    --                 if entryLb and tolua.cast(entryLb,"CCLabelTTF") then
    --                     entryLb:setString(activityVoApi:getActivityNameByVer("tycb", ver))
    --                 end
    --             -- end)
    --             table.insert(funcTopBtnList, {btn = entryBtn, lb = entryLb, sortId = 6})
    --             self.tycbEntry[ver] = entryBtn
    --         end
    --     end
    -- end
    
    --飞艇养成入口
    local airshipId = crazytankVoApi:getEquipAirshipId()
    local airshipBtn = G_addScale9Sp2(funcLayer, ccp(G_SW - 18 - 163 * 0.5 - 43, G_SH - 516 - 76 * 0.5 + self.iphone4_funcBottom_addHeight), "crazytank_kuang7.png", CCRect(81, 35, 1, 1), CCSizeMake(250,77), {anchorCcp = Anchor.MiddleCenter,callFun = function (...)
        if not self:checkFuncOpen(4) then
            do return end
        end

        local crazytankAirshipSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankAirshipSmallDialog")
        crazytankAirshipSmallDialog:showAirshipAtrributesDialog(self.layerNum + 1)

    end, priority = priority, clickWait = true})

    -- local airshipBtn = G_addSp3(funcLayer, ccp(G_SW - 18 - 163 * 0.5, G_SH - 516 - 76 * 0.5 + self.iphone4_funcBottom_addHeight), "crazytank_kuang7.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --     if not self:checkFuncOpen(4) then
    --         do return end
    --     end

    --     local crazytankAirshipSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankAirshipSmallDialog")
    --     crazytankAirshipSmallDialog:showAirshipAtrributesDialog(self.layerNum + 1)

    -- end, priority = priority, clickWait = true})
    self.airshipBtn = airshipBtn
    self.airshipBtn2 = airshipBtn
    if not crazyTankGuideMgr:checkGuide(187) then
        crazyTankGuideMgr:setGuideStepField(187, airshipBtn)
    end

    -- --开箱子直购军费活动
    -- self.activeJFEntry = nil
    -- if crazytankVoApi:isJFActiveOpen() == true then
    --     self.jfActiveEntryPos = ccp(510, funcBtnPosY2 + funcBtnOffsetY + addHeight)
    --     local jfBtn = G_addSp3(funcLayer, self.jfActiveEntryPos, "crazytank_jfEntry.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --         if crazytankVoApi:isJFActiveOpen() == false then
    --             do
    --                 return
    --             end
    --         end
    --         if not self:checkFuncOpen(28) then
    --             do return end
    --         end
    --         crazytankVoApi:enterJFActiveSD(self.layerNum + 1)
    --     end, priority = priority, clickWait = true})
    --     self.activeJFEntry = jfBtn
    -- end

    -- --功能开启奖励
    -- self.funcAreaAwardEntry = nil
    -- -- if crazytankVoApi:isFuncAreaOpen( ) then
    --     crazytankVoApi:FormtFuncopenTbToUseBeFuncAreaAward()

    --     self.funcAreaAwardEntryPos = ccp(0, funcBtnPosY1 + 3 * funcBtnOffsetY + addHeight + 60)
    --     local faaBtn =G_addSp3(funcLayer, self.funcAreaAwardEntryPos, "crazytank_FuncAreaEntry.png", {anchorCcp = ccp(0,0.5), clickWait=true, callFun = function (...)
    --         if crazytankVoApi:isFuncAreaOpen( ) then
    --             crazytankVoApi:openFuncAreaDialog(self.layerNum + 1)
    --         end
    --     end, priority = priority - 10, clickWait = true})
    --     G_addLb(faaBtn,ccp(55,22),getlocal("crazytank_FuncAreaAwardTitle"),18,{anchorCcp=ccp(0,0.5),fColor=G_ColorYellow})
    --     self.funcAreaAwardEntry = faaBtn
    -- -- end

    -- --触发礼包
    -- self.activeTriggerGiftEntry = nil
    -- self.triggerGiftActiveEntryPos = ccp(510,funcBtnPosY2 + funcBtnOffsetY + addHeight + 150)
    -- local tGiftBtn = G_addSp3(funcLayer, self.triggerGiftActiveEntryPos,"crazytank_cflbEntry.png",{anchorCcp=ccp(0.5,0.5),clickWait = true, callFun = function ( ... )
    --     self:refreshAcTflbFunction()
    -- end,priority = priority})
    -- self.activeTriggerGiftEntry = tGiftBtn
    -- if not crazytankVoApi:getTriggerGiftData( ) then
    --     self.activeTriggerGiftEntry:setVisible(false)
    --     self.activeTriggerGiftEntry:setPositionX(9999999)
    -- end

    -- --7日签到
    -- self.DREntry = nil
    -- if crazytankVoApi:showDailyRewardEntry() == true then
    --     local DRBtn = G_addSp3(funcLayer, ccp(0, 0), "crazytank_drEntry.png", {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
    --         if not self:checkFuncOpen(32) then
    --             do return end
    --         end
    --         crazytankVoApi:enterDailyRewardSD(3, self.layerNum + 5)
    --     end, priority = priority, clickWait = true})

    --     local DRLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_weeksign_title"), smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
    --     DRLb:setAnchorPoint(ccp(0.5, 0.5))
    --     funcLayer:addChild(DRLb)

    --     table.insert(funcTopBtnList, {btn = DRBtn, lb = DRLb, sortId = 7})
    --     self.DREntry = DRBtn
    -- end

    -- local airshipPic = "crazytank_airshipnull.png"
    -- if airshipId and airshipId > 0 then
    --     airshipPic = string.format("crazytank_airship%d.png", airshipId)
    -- end
    -- local airshipSp = G_addSp3(airshipBtn, getCenterPoint(airshipBtn), airshipPic, {anchorCcp = Anchor.MiddleCenter})
    local airshipSp  = crazytankVoApi:createAirShipEffect(airshipId,true)
    airshipSp:setPosition(getCenterPoint(airshipBtn))
    airshipBtn:addChild(airshipSp)
    self.selectedAirshipSp = airshipSp

    --合成争霸
    if acHczbVoApi then
        local hczbVo = activityVoApi:getActivityVo("hczb")
        if hczbVo and activityVoApi:isStart(hczbVo) and acHczbVoApi:getCfg().df and acHczbVoApi:getCfg().df == 2 then
            local btn = G_addSp3(funcLayer, ccp(0, 0), "crazytank_hczb_icon.png", {anchorCcp = Anchor.MiddleCenter, callFun = function (...)
                acHczbVoApi:main(self.layerNum + 1)
            end, priority = priority, clickWait = true})

            local lb = LabelTTFWrapWithOutline:create(getlocal("activity_hczb_title"), smallFoneSize, false, G_ColorWhite, G_ColorBlack, CCSizeMake(fontWidth, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
            lb:setAnchorPoint(ccp(0.5, 0.5))
            funcLayer:addChild(lb)

            table.insert(funcTopBtnList, {btn = btn, lb = lb, sortId = 5})
        end   
    end
    
    self.checkpointBtn   = checkpointBtn
    self.challengeBtn    = challengeBtn
    self.militaryRankBtn = militaryRankBtn
    self.arenaBtn        = arenaBtn
    self.searchGiftBtn   = searchGiftBtn
    self.taskBtn         = taskBtn
    self.giftListBtn     = giftListBtn
    self.allianceBtn     = allianceBtn
    self.fubenBtn        = fubenBtn

    self.funcLayer = funcLayer
    self.otherFuncBtnTb = {}

    self:refreshOtherFunctions()

    local funcTopBtnPosX, funcTopBtnPosY, funcTopBtnOffsetX = G_SW - 55, G_SH - 115 + self.iphone4_addHeight, G_getLS(65, 85)

    table.sort(funcTopBtnList, function (a, b)
        if a.sortId < b.sortId then 
            return true
        end
        return false
    end)

    for k, v in pairs(funcTopBtnList) do
        local btn, btnLb = tolua.cast(v.btn, "CCSprite"), tolua.cast(v.lb, "CCLabelBMFont")
        G_setP(btn, ccp(funcTopBtnPosX - (k - 1) * funcTopBtnOffsetX, funcTopBtnPosY))
        G_setP(btnLb, ccp(G_getPx(btn), G_getPy(btn) - 36))
    end

    self.funcOpenFlagTb = {}
    self:refreshFuncOpen()
end

function crazytankDialog:removeOtherFunctionsRedTipTbValue(key)
    if key then 
        --野指针干掉！
        if self.redpointTb then
            if key == 19 and self.redpointTb["petPic"] then
                self.redpointTb["petPic"] = nil
            elseif key == 12 and self.redpointTb["hrMny"] then
                self.redpointTb["hrMny"] = nil
            elseif key == 99 and self.redpointTb["mailTip"] then
                self.redpointTb["mailTip"] = nil
            end
        end
    end
end

--其他系统 otherFuncTypeTb 中存储的系统的类型，与配置中funcopen 中 type相匹配，type>=100为暂时没有确定的系统，确定后得改成对应系统的type
function crazytankDialog:refreshOtherFunctions()
    local firstFuncBtnPosX, firstFuncBtnPosY = G_SW - 18 - 8 - 163 - 78 * 0.5, G_SH - 516 - 76 * 0.5 + self.iphone4_funcBottom_addHeight
    self.otherFuncTypeTb = {12, 19, 21, 34, 99}
    self.otherFuncTypeTb = {}       --邮件 等功能
    self.vo = crazytankVoApi:getVo()
    for k, v in pairs(self.otherFuncTypeTb) do
        local funcBtn = nil
        if self.otherFuncBtnTb["f"..v] then
            funcBtn = tolua.cast(self.otherFuncBtnTb["f"..v], "CCSprite")
            if funcBtn then
                funcBtn:removeFromParentAndCleanup(true)
            end
            self.otherFuncBtnTb["f"..v] = nil

            self:removeOtherFunctionsRedTipTbValue(v)
        end

        local flag = crazytankVoApi:isFuncOpen(v)
        self:insetOldTypeOneTime(v,flag)
        local funcpic = "crazytank_eqk.png"
        if v == 12 then
            if flag then
                local mountId = crazytankVoApi:getCurrentMountId()
                local ra = self.cfg.mountslist[mountId].ra
                funcpic = string.format("crazytank_hq%d.png", ra)
            end
        elseif v == 19 then
            if flag then
                local pet = crazytankVoApi:getCurrentPet()
                if pet and pet[1] then
                    local petId = pet[1]
                    local ra = crazytankVoApi:getPetCfg().petlist[petId].ra
                    funcpic = string.format("crazytank_eq%d.png", ra)
                    if ra == 6 then
                        funcpic = "crazytank_eq7.png"
                    end
                end
            end
        elseif v == 21 then
            if flag then
                local quality = crazytankVoApi:getTowerProvideQuality()
                funcpic = "crazytank_eq" .. quality .. ".png"
            end
        elseif v == 34 then
            if flag then
                local groupId, quality = crazytankMineVoApi:getCurUnlockGroupAndQuality()
                funcpic = "crazytank_eq" .. quality .. ".png"
            end
        end

        funcBtn = G_addSp3(self.funcLayer, ccp(firstFuncBtnPosX - (k - 1) * (78 + 8), firstFuncBtnPosY), funcpic, {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
            if not self:checkFuncOpen(v) then
                do return end
            end

            if v == 12 then
                crazytankVoApi:openMountDialog(self.layerNum + 1)
            elseif v == 19 then
                crazytankVoApi:openPetMainDialog(self.layerNum + 2)
            elseif v == 21 then
                -- crazytankVoApi:openTowerProvideOverviewDialog(self.layerNum + 1)
                crazytankVoApi:sockRequest("tower.get", {}, function ()
                    crazytankVoApi:openTowerProvideMainDialog(self.layerNum + 1)
                end)
                return
            elseif v == 34 then
                crazytankMineVoApi:main(self.layerNum + 2)
                return
            elseif v == 99 then
                G_updateEmailList(5, function ( ... )
                    
                    crazytankVoApi:showMailListDialog(self.layerNum + 1)

                end, true)
            end

        end, priority = -(self.layerNum - 1) * 20 - 5, clickWait = true})

        if v == 12 then --将领
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_heronull.png", {anchorCcp = Anchor.MiddleCenter})
            else
                local mountId = crazytankVoApi:getCurrentMountId()
                local pic = "crazytank_mount_icon" .. mountId .. ".png"
                G_addSp3(funcBtn, getCenterPoint(funcBtn), pic, {anchorCcp = Anchor.MiddleCenter})
            end
            --屏蔽引导 --将领
            -- if not crazyTankGuideMgr:checkGuide(209) then
            --     -- crazyTankGuideMgr:setGuideStepField(209, funcBtn)
            -- end
        elseif v == 19 then --宠物
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_pet_null.png", {anchorCcp = Anchor.MiddleCenter})
            else
                local pet = crazytankVoApi:getCurrentPet()
                if pet and pet[1] and pet[1] > 0 then
                    local petId = pet[1]
                    local tankId = self.petcfg.petlist[petId].id
                    local pic = string.format("cttank_icon_t%d.png", tankId)
                    local funcClipperNode = CCClippingNode:create()
    
                    local size = CCSizeMake(G_getW(funcBtn) - 8, G_getH(funcBtn) - 8)
                    local stencil = CCDrawNode:getAPolygon(size, 1, 1)
                    stencil:setPosition(0, 0)
                    funcClipperNode:setStencil(stencil)
                    
                    funcClipperNode:setAnchorPoint(ccp(0.5, 0.5))
                    funcClipperNode:setContentSize(size)
                    funcClipperNode:setPosition(getCenterPoint(funcBtn))
                    funcBtn:addChild(funcClipperNode)
                    
                    G_addSp3(funcClipperNode, getCenterPoint(funcClipperNode), pic, {anchorCcp = Anchor.MiddleCenter, scale = 0.55})
                else
                    G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_pet_null.png", {anchorCcp = Anchor.MiddleCenter})
                end
            end
            --屏蔽引导  拥兵
            -- if not crazyTankGuideMgr:checkGuide(255) then
            --     -- crazyTankGuideMgr:setGuideStepField(255, funcBtn)
            -- end
        elseif v == 21 then --改装入口
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_tower_null.png", {anchorCcp = Anchor.MiddleCenter})
            else
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_tower_provide.png", {anchorCcp = Anchor.MiddleCenter})
            end
            --屏蔽引导 改装
            -- if not crazyTankGuideMgr:checkGuide(194) then
            --     -- crazyTankGuideMgr:setGuideStepField(194, funcBtn)
            -- end
        elseif v == 34 then --深度挖掘活动
            if not flag then
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_wajue_null.png", {anchorCcp = Anchor.MiddleCenter})
            else
                G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_wajue_provide.png", {anchorCcp = Anchor.MiddleCenter})
            end
            --屏蔽引导 挖掘
            -- if not crazyTankGuideMgr:checkGuide(292) then
            --     -- crazyTankGuideMgr:setGuideStepField(292, funcBtn)
            -- end
        elseif v == 99 then --邮件
            G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_mail_entry.png", {anchorCcp = Anchor.MiddleCenter})
            flag = true
        end

        if not flag then
            G_addSp3(funcBtn, getCenterPoint(funcBtn), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.7})
        end

        self.otherFuncBtnTb["f"..v] = funcBtn
    end

    self:tick()
end

function crazytankDialog:initTaskView()
    if self.v_taskpanel and tolua.cast(self.v_taskpanel, "CCSprite") then
        self.v_taskpanel:removeFromParentAndCleanup(true)
        self.v_taskpanel = nil
    end

    local taskId, finishedNum = self.vo.task[1] or 1, self.vo.task[2] or 0
    if crazytankVoApi:isMainTaskFinished() then
        if self.taskArrow then
            self.taskArrow:setPosition(ccp(9999,9999))
        end
        do return end
    end

    local taskPanelPosY, taskPanelScale = G_SH - 748 + 82 - 5, 1
    if G_iphoneType_4 then
        taskPanelPosY, taskPanelScale = 340, 0.75
    end

    self.v_taskpanel = G_addSp3(self.bgLayer, ccp(G_SW/2, taskPanelPosY), "crazytank_newTaskbg.png", {anchorCcp = ccp(0.5,0.5), clickWait=true, callFun = function (...)

        --新功能解锁引导
        if crazyTankGuideMgr.isGuiding then
            if crazyTankGuideMgr.curStep == 238 or crazyTankGuideMgr.curStep == 280 then
                crazyTankGuideMgr:endNewGuid()
            end
        end        

        local haveReward, curTaskCfg = crazytankVoApi:haveTaskReward()
        if not haveReward then

            if next(curTaskCfg) then
                local guideId = nil
                local guideBtn = nil
                --引导点宝箱
                if (curTaskCfg.type == "bx" or curTaskCfg.type == "lv" or curTaskCfg.type == "ep") then 
                    guideId = 216
                    if curTaskCfg.type == "lv" then
                        guideId = 217
                    end
                    guideBtn = self:getTreasureBoxGuideSp()
                elseif (curTaskCfg.type == "ce" or (curTaskCfg.type == "f1" and curTaskCfg.p2 == "r1"))  then
                    --引导出售
                    guideId = 219 
                    if curTaskCfg.type == "ce" then
                        guideId = 218
                    end
                    guideBtn = self:getTreasureBoxGuideSp()
                elseif (curTaskCfg.type == "fe" or (curTaskCfg.type == "f1" and (curTaskCfg.p2 == "p2" or curTaskCfg.p2 == "p3" or curTaskCfg.p2 == "p4") )) then
                     --引导点分解
                    -- guideId = 223
                    -- if curTaskCfg.type == "fe" then
                    --     guideId = 222
                    -- end
                    -- guideBtn = self:getTreasureBoxGuideSp()
                elseif (curTaskCfg.type == "p1" or curTaskCfg.type == "p2") then 
                    --引导去竞技场
                    guideId = 226
                    if curTaskCfg.type == "p1" then
                        guideId = 227
                    end
                    guideBtn = self.arenaBtn
                elseif curTaskCfg.type == "f2" then 
                    --引导去涂装
                    guideId = 230
                    if next(self.allEquipTb) then
                        local key = next(self.allEquipTb)
                        guideBtn = self.allEquipTb[key].icon
                    end
                elseif curTaskCfg.type == "cg" then
                    --引导去关卡
                    guideId = 233
                    guideBtn = self.checkpointBtn
                elseif (curTaskCfg.type == "lb" or curTaskCfg.type == "bl") then
                    --引导宝箱升级
                    guideId = 235
                    if curTaskCfg.type == "bl" then
                        guideId = 236
                    end
                    guideBtn = self.boxlvBg
                end

                if guideId and (guideId == 216 or guideId == 217 or guideId == 219 or guideId == 218 or guideId == 223 or guideId == 222) then
                    if crazytankVoApi:isHasLastLotteryEquip() then
                        guideId = nil
                        guideBtn = nil
                    end
                end 

                if guideBtn and guideId then
                    crazyTankGuideMgr:setGuideStepField(guideId, guideBtn)
                    crazyTankGuideMgr:showGuide(guideId)
                    return 
                end
            end

            crazytankVoApi:jumpToFunction(self.layerNum + 1)
            do return end
        end

        self.mainTankTime = G_getCurDeviceMillTime()
        crazytankVoApi:sockRequest("task.reward", {}, function (data)

            G_dadian2("crazytankTask" .. tostring(taskId), 1)

            if self:isClosed() then
                do return end
            end

            if data.reward then
                local rewardList = FormatItem(data.reward)
                G_showRewardTip(rewardList)
            end

            if crazyTankGuideMgr.isGuiding and crazyTankGuideMgr.curStep == 250 then
                if self.taskIsHide then
                    crazyTankGuideMgr:endNewGuid()
                else
                    crazyTankGuideMgr:setGuideStepField(251, self.v_taskpanel)
                    crazyTankGuideMgr:toNextStep()
                end
            end
 
            self:initButtonListView()    

            if not crazyTankGuideMgr:checkGuide(289) then
                local guideEquipSp = self:getGuideEquip()
                if guideEquipSp then
                    crazyTankGuideMgr:setGuideStepField(289, guideEquipSp)
                end
            end

            crazytankVoApi:checkFuncGuide() 
            crazytankVoApi:onLyFirstRedPointType()
        end)

    end, zorder = 2, priority = -(self.layerNum - 1) * 20 - 5, opacity = 0.7 * 255, scale = taskPanelScale})

    -- G_setBlendFunc(self.v_taskpanel, GL_SRC_ALPHA, GL_ONE)

    self.vo = crazytankVoApi:getVo()
    local posAddX = 240
    local taskId, finishedNum = self.vo.task[1] or 1, self.vo.task[2] or 0
    local taskCfg = crazytankVoApi:getTaskCfg(taskId)
    self.taskId = taskId
    local arr = {index=1,rank={1,1},r={p={{p7226=50,index=1},{p7197=10,index=2},{p7196=50,index=3}},mecha={{e4=50,index=4}}}}

    local reward = FormatItem(taskCfg.re)[1]
    -- local reward = FormatItem(arr.r)[1]
    local icon = CCSprite:createWithSpriteFrameName(reward.pic)
    icon:setAnchorPoint(ccp(0.5, 0.5))
    icon:setScale(60 / G_getW(icon))
    self.v_taskpanel:addChild(icon, 2)

    --任务名称
    local taskFontSize = G_getLS(18, 16)
    local nameLbColor = finishedNum >= taskCfg.p1 and ccc3(14,249,124) or ccc3(255, 210, 0)
    local taskStr = crazytankVoApi:getTaskDescById(taskId).." "..string.format("(%d/%d)", finishedNum, taskCfg.p1)
    local taskNameLb = LabelTTFWrapWithOutline:create(taskStr, taskFontSize, false, nameLbColor, G_ColorBlack, CCSizeMake(300, 0), {h = kCCTextAlignmentLeft, v = kCCVerticalTextAlignmentCenter})
    taskNameLb:setAnchorPoint(ccp(0, 0.5))
    taskNameLb:setPosition(ccp(G_getW(self.v_taskpanel)/2-30, G_getH(self.v_taskpanel) * 0.5 + 2))
    self.v_taskpanel:addChild(taskNameLb)

    local tempNameLb = GetTTFLabel(taskStr, taskFontSize)
    local nameWidth = G_getW(tempNameLb)
    if nameWidth > G_getW(taskNameLb) then
        nameWidth = G_getW(taskNameLb)
    end

    local realW = nameWidth + G_getW(icon, true) + 30
    G_setP(icon, ccp(95, G_getH(self.v_taskpanel) * 0.5))
    G_setP(taskNameLb, ccp(G_getPx(icon) + G_getW(icon, true) * 0.5 + 15, G_getPy(taskNameLb)))

    -- if finishedNum >= taskCfg.p1 then
    --     local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
    --     lightSp:setScale(0.38)
    --     lightSp:setPosition(ccp(G_getPx(icon), G_getPy(icon)))
    --     self.v_taskpanel:addChild(lightSp)

    --     local time = 0.1
    --     local acArr = CCArray:create()
    --     acArr:addObject(CCRotateTo:create(time, 30))
    --     acArr:addObject(CCRotateTo:create(time, -30))
    --     acArr:addObject(CCRotateTo:create(time, 20))
    --     acArr:addObject(CCRotateTo:create(time, -20))
    --     acArr:addObject(CCRotateTo:create(time, 0))
    --     acArr:addObject(CCDelayTime:create(1))
    --     icon:runAction(CCRepeatForever:create(CCSequence:create(acArr)))
    -- end
    --任务进度
    -- local taskProgressLb = G_addLb(self.v_taskpanel, ccp(65+posAddX, G_getH(self.v_taskpanel) * 0.5 - 2), , G_getLS(18, 16), {anchorCcp = Anchor.UpperLeft, fColor = ccc3(255, 210, 0)})

    self:refreshFuncOpen()

end

function crazytankDialog:initBattleRoleInfoView()
    self:refreshSelectedTank()
    self:refreshSelectedAirship()
end

function crazytankDialog:refreshSelectedTank()
    if self.mainTankSp then
        self.mainTankSp:removeFromParentAndCleanup(true)
        self.mainTankSp = nil
    end

    if self.shipNode then
        self.shipNode:removeFromParentAndCleanup(true)
        self.shipNode = nil
    end  

    self.mainTankId = crazytankVoApi:getMainTankId()

    local mainTankSp = crazytankVoApi:createTank(self.mainTankId, false)
    local mW,mH= G_getW(mainTankSp,true), G_getH(mainTankSp,true)
    mainTankSp:setPosition(ccp(mW / 2, mH / 2))

    local shipNode=CCNode:create()
    shipNode:setContentSize(CCSizeMake(G_getW(mainTankSp), G_getH(mainTankSp)))
    
    shipNode:setPosition(ccp(179.5, G_SH - 290 - 50 + G_getH(mainTankSp) * 0.5))
    shipNode:setAnchorPoint(ccp(0.5, 0.5))
    shipNode:setScale(0.7)
    self.bgLayer:addChild(shipNode, 2)
    
    local waveEff1=G_addOneEff(shipNode, ccp(104.315 + mW /2,-86.482 + mH / 2), 15, "newUI_boat_eff2_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.08, childNum=1})
    waveEff1:setFlipX(true)
    local waveEff2=G_addOneEff(shipNode, ccp(-274.43 + mW /2,133.463 + mH / 2), 15, "newUI_boat_eff3_wave", {anchorCcp=ccp(0.5,0.5), delay = 0.08, childNum=1, rotation=27.6})
    waveEff2:setFlipX(true)
    shipNode:addChild(mainTankSp)

    self.mainTankSp = mainTankSp
    self.shipNode = shipNode
end

function crazytankDialog:refreshSelectedAirship()
    if self.airshipSp then
        self.airshipSp:removeFromParentAndCleanup(true)
        self.airshipSp = nil
    end
    if crazytankVoApi:isFuncOpen(4) then
        self.airshipId = crazytankVoApi:getEquipAirshipId()

        -- local airshipSp = G_showAirShip(self.airshipId)
        -- if self.airshipId == 1 then
        --     airshipSp:setScale(0.55)
        --     airshipSp:setPosition(159, G_SH - 95)
        -- else
        --     airshipSp:setScale(0.65)
        --     airshipSp:setPosition(159, G_SH - 50)
        -- end
        -- self.bgLayer:addChild(airshipSp)
        -- --飞艇做翻转操作
        -- G_setSpriteFlip(airshipSp, {x = true, y = false}, false)
        -- --飞艇做漂浮动作
        -- local movBy = CCMoveBy:create(1.5, ccp(0, 5))
        -- airshipSp:runAction(CCRepeatForever:create(CCSequence:createWithTwoActions(movBy, movBy:reverse())))

        -- self.airshipSp = airshipSp

        -- if self.airshipBtn then
        --     if self.airshipId == 1 then
        --         self.airshipBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_kuang7.png"))    
        --     else
        --         self.airshipBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_kuang10.png"))
        --     end
        -- end

        if self.selectedAirshipSp then
            tolua.cast(self.selectedAirshipSp:getChildByTag(9527), "CCSprite"):setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("ac_kxz_eff_%d.png", self.airshipId)))
        end

        -- if self.selectedAirshipSp and self.selectedAirshipSp:getChildByTag(9527) then
        --     tolua.cast(self.selectedAirshipSp:getChildByTag(9527), "CCSprite"):removeFromParentAndCleanup(true)
        --     -- self.airshipLockSp = nil
        -- end
    else
        if self.selectedAirshipSp then
            tolua.cast(self.selectedAirshipSp:getChildByTag(9527), "CCSprite"):setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("crazytank_airshipnull1.png", self.airshipId)))

            -- self.selectedAirshipSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_airshipnull.png"))
            -- if not self.airshipLockSp then
            --     self.airshipLockSp = G_addSp3(self.selectedAirshipSp, getCenterPoint(self.selectedAirshipSp), "crazytank_fubenlock.png", {anchorCcp = Anchor.MiddleCenter, scale = 0.7})
            --     self.airshipLockSp:setTag(9527)
            -- end
        end
    end
end

function crazytankDialog:refreshTopView(isMilitaryRankRefresh)
    if self:isClosed() then
        do return end
    end
    self.vo = crazytankVoApi:getVo()

    if self.vo.level >= self.cfg.maxlv then
        self.exprogressLb:setString(getlocal("donatePointMax"))
        self.exprogressTimer:setPercentage(100)
    else
        local curExp, needExp = self.vo.p7, self.cfg.exp[self.vo.level + 1]
        self.exprogressLb:setString(string.format("%d/%d", curExp, needExp))
        self.exprogressTimer:setPercentage((curExp / needExp) * 100)
    end

    self.crazytankLevelLb:setString(getlocal("fightLevel", {self.vo.level}))
    self.r1_numlb:setString(self.vo["p2"])
    self.r2_numlb:setString(FormatNumber(playerVoApi:getGems()))
    self.powerLb:setString(crazytankVoApi:getPower())

    if isMilitaryRankRefresh then
        if self.playerHeadSp and tolua.cast(self.playerHeadSp, "CCSprite") then
            self.playerHeadSp:removeFromParentAndCleanup(true)
            self.playerHeadSp = nil
        end

        local size = 60
        local photoSp = crazytankVoApi:createPlayerHead(crazytankVoApi:getHead(), crazytankVoApi:getHfid(), crazytankVoApi:getMilitaryRank(), function()
            crazytankVoApi:openSetDialog(self.layerNum + 1)
        end)
        photoSp:setScale(size / G_getH(photoSp))
        photoSp:setAnchorPoint(ccp(0.5, 0.5))
        photoSp:setPosition(ccp(45, G_getH(self.topInfoBg) * 0.5))
        photoSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        self.topInfoBg:addChild(photoSp)

        self.playerHeadSp = photoSp
        self:refreshNoteRed()

        --屏蔽引导 修改昵称
        -- if not crazyTankGuideMgr:checkGuide(273) then
        --     crazyTankGuideMgr:setGuideStepField(273, photoSp)
        -- end

    end
end
function crazytankDialog:refreshAcTflbFunction(isPush)--触发礼包
    local cfIdx,cfData,cfAwardData = crazytankVoApi:getTriggerGiftData(isPush)

    if cfIdx then
        if self.activeTriggerGiftEntry then
            self.activeTriggerGiftEntry:setVisible(cfIdx and true or false)
            self.activeTriggerGiftEntry:setPositionX(cfIdx and self.triggerGiftActiveEntryPos.x or 9999999)
        end

        local function closeCallBack()
            if self.activeTriggerGiftEntry then
                local gidx,_,_ = crazytankVoApi:getTriggerGiftData( )
                self.activeTriggerGiftEntry:setVisible(gidx and true or false)
                self.activeTriggerGiftEntry:setPositionX(gidx and self.triggerGiftActiveEntryPos.x or 9999999)
            end
        end
        crazytankVoApi:enterTriggerGift(self.layerNum + 10,{cfIdx,cfData,cfAwardData}, closeCallBack)
    else
        -- G_showTipsDialog(getlocal("crazytank_TriggerGiftNotTip"))
        if self.activeTriggerGiftEntry then
            self.activeTriggerGiftEntry:setVisible(false)
            self.activeTriggerGiftEntry:setPositionX(9999999)
        end
    end
end

function crazytankDialog:refreshEquipGridView(ep)
    local eidx = tonumber(RemoveFirstChar(ep))

    local equipIconSp = tolua.cast(self.equipGridLayer:getChildByTag(eidx), "CCSprite")

    local px, py = G_getPx(equipIconSp), G_getPy(equipIconSp)

    equipIconSp:removeFromParentAndCleanup(true)
    equipIconSp = nil
    local equip = self.vo.used[ep]

    if self.vo.used[ep] and next(self.vo.used[ep]) then --有装备
        equipIconSp = crazytankVoApi:getEquipIcon(equip[1], equip[2], equip[3], function (...)
            -- --PlayEffect(audioCrazypetCfg.petClick)
            local crazytankSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankSmallDialog")
            crazytankSmallDialog:showEquipAttributesDetailDialog(equip, self.layerNum + 1)

        end)
        equipIconSp:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
        equipIconSp:setAnchorPoint(Anchor.MiddleCenter)
        equipIconSp:setPosition(ccp(px, py))
        self.equipGridLayer:addChild(equipIconSp)

        local fumodata = crazytankVoApi:getFumoData(eidx)
        local fumoLv, fumoJd, fumoActivedEt = (fumodata[1] or 0), (fumodata[2] or 0), (fumodata[3] or 0)
        if fumoActivedEt > base.serverTime then
            local fumoMark = G_addSp3(equipIconSp, ccp(0, 0), "crazytank_fumomark.png", {anchorCcp = Anchor.MiddleLeft})
            if fumoLv > 0 then
                local fumoLvLb = G_addLb(equipIconSp, ccp(0, 0), tostring(fumoLv), 20, {anchorCcp = Anchor.MiddleLeft, bold = true, fColor = G_ColorBlue3})
                G_setP(fumoLvLb, ccp(G_getW(fumoLvLb) * 0.5 + 2, G_getH(equipIconSp) - 14))
                G_setP(fumoMark, ccp(G_getPx(fumoLvLb) + G_getW(fumoLvLb) - 4, G_getPy(fumoLvLb)))
            else
                G_setP(fumoMark, ccp(0, G_getH(equipIconSp) - 14))
            end
        end

        local saveIndex = px * 1000 + py
        self.allEquipTb[saveIndex] = self.allEquipTb[saveIndex] or {}
        self.allEquipTb[saveIndex].icon = equipIconSp

        -- 如果有红点提示 干掉野指针！ 让tick自行从新创建
        if self.allEquipTb[saveIndex].m == 1 and self.allEquipTb[saveIndex].n == 1 then
            -- self.redpointTb["eqpNwAwd"] = nil
            self.equipTipIcon = nil
        end
    else
        equipIconSp = G_addSp3(self.equipGridLayer, ccp(px, py), "crazytank_eq1.png", {anchorCcp = Anchor.MiddleCenter})
    end
    equipIconSp:setTag(eidx)
end

function crazytankDialog:refreshBaseAttributesView()
    if not self.baseAttributesLbTb or not next(self.baseAttributesLbTb) then
        do return end
    end
    local attributes = crazytankVoApi:getAttributes()
    for k, v in pairs(self.baseAttributesLbTb) do
        local attributeLb = tolua.cast(v, "CCLabelTTF")
        if attributeLb then
            attributeLb:setString(crazytankVoApi:formatAttributeValue(k, attributes[k]))
        end
    end
end

function crazytankDialog:showLotteryEquipCompareDetailView(layerNum)
    layerNum = layerNum + 5
    if self.equipDetailLayer then 
        do return end
    end
    self.equipDetailLayer = CCLayer:create()
    self.equipDetailLayer:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.equipDetailLayer:setBSwallowsTouches(true)

    local newequip = self.vo.lastlottery

    self.useindex = crazytankVoApi:getEquipIndexById(newequip[1])

    local curequip = self.vo.used[self.useindex]

    local d_h = {225, 389}
    local v_w, v_h = 602, 45
    if curequip and next(curequip) then
        v_h = v_h + d_h[1] + 22 + d_h[2] + 11
    else
        v_h = v_h + d_h[2] + 11
    end
    local v_panel,v_panelTitle = G_getNewDialogBg(CCSizeMake(v_w, v_h), "", G_getLS(30, 25))
    v_panel:setAnchorPoint(ccp(0.5, 0.5))
    v_panel:setPosition(ccp(G_SW * 0.5, G_SH * 0.5))
    self.equipDetailLayer:addChild(v_panel, 2)
    v_panel:setOpacity(0)
    v_panelTitle:setOpacity(0)
    G_addScale9Sp2(self.equipDetailLayer, ccp(G_SW * 0.5, G_SH * 0.5), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW,G_SH), {anchorCcp = Anchor.MiddleCenter, opacity = 250, zorder = 0, priority = -(layerNum - 1) * 20 - 2})
    local mBg = G_addScale9Sp2(v_panel, ccp(v_w * 0.5, v_h * 0.5), "crazytank_newUIBg12.png", CCRect(40, 120, 2, 2), CCSizeMake(v_w, v_h), {anchorCcp = ccp(0.5, 0.5),childNum = 0})
    
    local function refreshEquipCompareView()
        if self.compare_panel and tolua.cast(self.compare_panel, "CCNode") then
            self.compare_panel:removeFromParentAndCleanup(true)
            self.compare_panel = nil
        end
        self.compare_panel = CCNode:create()
        self.compare_panel:setContentSize(CCSizeMake(v_w, v_h))
        mBg:addChild(self.compare_panel,1)

        local en = 0
        for k = 1, 2 do
            local e = nil
            if k == 1 then
                e = self.vo.used[self.useindex]
            else
                e = self.vo.lastlottery
            end
            if e and next(e) then
                en = en + 1

                local allup, up = nil, nil
                local bgFixYTb = {9,60}
                local infoBg = G_addScale9Sp2(self.compare_panel, ccp(v_w * 0.5, v_h - 45 - (en - 1) * ((d_h[k - 1] or 0) + 18)), "crazytank_newUIBg13.png", CCRect(10, 18, 2, 2), CCSizeMake(582, d_h[k]), {anchorCcp = Anchor.UpperCenter,childNum = 3})
                G_addSp3(infoBg, ccp(0, 0), "crazytank_newUIBg15.png", {anchorCcp = ccp(0,0), scale = 1, childNum = -1, opacity = 255 * 0.5})
                if k == 2 then
                    local titleBg = G_addSp3(infoBg, ccp(0, G_getH(infoBg) - 7), "crazytank_equipSelNewEquip.png", {anchorCcp = ccp(0,0.5)})
                    local titleLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_newequip"), G_getLS(20, 16), false, G_ColorWhite, G_ColorBlack, CCSizeMake(200, 0), {h = kCCTextAlignmentLeft, v = kCCVerticalTextAlignmentCenter})
                    titleLb:setAnchorPoint(ccp(0, 0.5))
                    titleLb:setPosition(ccp(10, G_getH(titleBg)/2+3))
                    titleBg:addChild(titleLb)

                    allup, up = crazytankVoApi:equipCompare(e, self.vo.used[self.useindex])
                else
                    local titleBg = G_addSp3(infoBg, ccp(G_getW(infoBg) * 0.5, G_getH(infoBg) + 23), "crazytank_equipSelNewTitleBg.png", {anchorCcp = Anchor.MiddleCenter,opacity = 0})
                    local titleLb = LabelTTFWrapWithOutline:create(getlocal("crazytank_curequip"), G_getLS(26, 22), false, G_ColorWhite, G_ColorBlack, CCSizeMake(500, 0), {h = kCCTextAlignmentCenter, v = kCCVerticalTextAlignmentCenter})
                    titleLb:setAnchorPoint(ccp(0.5, 0.5))
                    titleLb:setPosition(ccp(G_getW(titleBg) * 0.5, G_getH(titleBg)/2))
                    titleBg:addChild(titleLb)
                end

                local textBg = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_newUIBg14.png", CCRect(5, 6, 2, 2), function (...) end)
                textBg:setContentSize(CCSizeMake(451, 203))
                textBg:setAnchorPoint(ccp(0.5, 1))
                textBg:setPosition(ccp(G_getW(infoBg) * 0.5 + 50, G_getH(infoBg) - bgFixYTb[k]))
                infoBg:addChild(textBg,2)
                G_addSp3(textBg, ccp(G_getW(textBg)-5, G_getH(textBg)-5), "crazytank_newDot1.png", {anchorCcp = ccp(1,1), scale = 1})

                local eAttributesPanel = self:createEquipAttributesDetailView(e, up)
                eAttributesPanel:setAnchorPoint(ccp(0.5, 1))
                eAttributesPanel:setPosition(ccp(G_getW(infoBg) * 0.5 - 5 + G_getLS(0,0), G_getH(infoBg) - 20 - bgFixYTb[k]))
                infoBg:addChild(eAttributesPanel,3)
            end
        end

        if self.glowSp then 
            self.glowSp:removeFromParentAndCleanup(true)
            self.glowSp = nil
        end
    end

    refreshEquipCompareView()

    local btnPosy, fontSize, priority = 80, G_getLS(30, 24), -(layerNum - 1) * 20 - 3
    local switchstr = {getlocal("crazytank_btn_cs"), getlocal("ac_wawaji_tab2")}
    local switchpic = {"crazytank_saleicon.png", "crazytank_resolveicon.png"}

    local equipBtn, equipMenu = nil, nil
    if not self.vo.used[self.useindex] then
        --装配r
        equipBtn, equipMenu = G_createBotton(mBg, ccp(v_w * 0.5, btnPosy), {getlocal("mergeShop_superequip"), fontSize, ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
            self:useEquipHandle(function()

                if crazyTankGuideMgr.isGuiding then
                    local guideId = nil
                    local guideBtn = nil
                    if crazyTankGuideMgr.curStep == 242 then --您已经获得第一件，点击装备按钮
                        guideId = 243
                        guideBtn = self:getTreasureBoxGuideSp()
                    elseif crazyTankGuideMgr.curStep == 244 then  --开启了一件高品质装备，品质越高提供战力越高，赶快装备上
                        guideId = 245
                        guideBtn = self:getTreasureBoxGuideSp()
                    elseif crazyTankGuideMgr.curStep == 249 then --"又获得了一件新装备，尽早集齐所有部位装备，可以大幅提高战力。",
                        guideId = 250
                        guideBtn = self.v_taskpanel

                        if self.taskIsHide then
                            guideId = nil
                            guideBtn = nil
                            crazyTankGuideMgr:endNewGuid()
                        end
                    end
                    if guideId and guideBtn then
                        crazyTankGuideMgr:setGuideStepField(guideId, guideBtn )
                        crazyTankGuideMgr:toNextStep()
                    end
                end

                if crazytankVoApi:isAutoLottery() then
                    self:doTreasureBoxLottery()
                end
            end)

        end, 1, priority, 3, nil, ccp(0.5, 0.5))

        if crazyTankGuideMgr.isGuiding then
            local guideId = nil
            if crazyTankGuideMgr.curStep == 241 then --点装备
                guideId = 242
            elseif crazyTankGuideMgr.curStep == 243 then--点装备
                guideId = 244
            elseif crazyTankGuideMgr.curStep == 248 then--点装备
                guideId = 249
            end

            if guideId then
                crazyTankGuideMgr:displayGuild()
                crazyTankGuideMgr:setGuideStepField(guideId, equipBtn)
                crazyTankGuideMgr:toNextStep()
            end

            --这几个关闭引导
            if crazyTankGuideMgr.curStep == 219 or crazyTankGuideMgr.curStep == 218 or crazyTankGuideMgr.curStep == 223 or crazyTankGuideMgr.curStep == 222 then
                crazyTankGuideMgr:endNewGuid()
            end
        end
    else
        --装配
        equipBtn, equipMenu = G_createBotton(mBg, ccp(v_w * 0.5 + 120, btnPosy), {getlocal("mergeShop_superequip"), fontSize, ccc3(0,0,0)}, "crazytank_newBtn2.png", "crazytank_newBtn2.png", "crazytank_newBtn2.png", function (...)
            self:useEquipHandle(function()

                refreshEquipCompareView()
            end)

        end, 1, priority, 3, nil, ccp(0.5, 0.5))

        --出售或分解
        local equipHandleBtn, equipHandleMenu, equipHandleLb, equipHandleIcon
        equipHandleBtn, equipHandleMenu = G_createBotton(mBg, ccp(v_w * 0.5 - 120, btnPosy), {switchstr[self.equipHandleType], fontSize, ccc3(0,0,0)}, "crazytank_newBtn1.png", "crazytank_newBtn1.png", "crazytank_newBtn1.png", function (...)
            if crazyTankGuideMgr.isGuiding then
                if crazyTankGuideMgr.curStep == 246 then
                    crazyTankGuideMgr:setGuideStepField(247)
                    crazyTankGuideMgr:setGuideStepField(248, self:getTreasureBoxGuideSp())
                    crazyTankGuideMgr:toNextStep()
                end
            end

            local allup, up = crazytankVoApi:equipCompare(self.vo.lastlottery, self.vo.used[self.useindex])
            if allup then
                local function onConfirm()
                    self:saleEquipHandle(self.equipHandleType, function (...)
                        if crazytankVoApi:isAutoLottery() then
                            self:doTreasureBoxLottery()
                        end
                    end)
                end
                -- 确认提示
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("crazytank_saleequipconfirm"),nil,layerNum+2)
            
                -- G_dailyConfirm("crazytank.equip.sale", getlocal("crazytank_saleequipconfirm"), function ()

                   

                -- end, layerNum + 1,nil,"crazyTank")
            else
                self:saleEquipHandle(self.equipHandleType, function (...)
                    if crazytankVoApi:isAutoLottery() then
                        self:doTreasureBoxLottery()
                    end
                end)
            end
        end, 1, priority, 3, nil, ccp(0.5, 0.5),nil,nil,nil,nil,nil,{noWait = true})

        equipHandleLb = tolua.cast(equipHandleBtn:getChildByTag(101), "CCLabelTTF")

        --屏蔽
        if false and crazytankVoApi:isFuncOpen(1) then
            equipHandleIcon = G_addSp3(mBg, ccp(65, btnPosy + 82), switchpic[self.equipHandleType], {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

                if self.equipHandleType == 1 then
                    self.equipHandleType = 2
                else
                    self.equipHandleType = 1
                end

                local arr = CCArray:create()
                arr:addObject(CCTintTo:create(0.15, 80, 80, 80))
                arr:addObject(CCTintTo:create(0.15, 255, 255, 255))
                arr:addObject(CCCallFunc:create(function (...)

                    equipHandleIcon:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(switchpic[self.equipHandleType]))
                    equipHandleLb:setString(switchstr[self.equipHandleType])

                end))
                equipHandleIcon:runAction(CCSequence:create(arr))

                if crazyTankGuideMgr.isGuiding then
                    if crazyTankGuideMgr.curStep == 220 or crazyTankGuideMgr.curStep == 224  then
                        crazyTankGuideMgr:endNewGuid()
                    end
                end

            end, priority = priority, zorder = 3, scale = 1.15})
        end

        local guideId = nil
        local guideBtn = nil
        if self.equipHandleType == 1 then --出售
            if crazyTankGuideMgr.isGuiding then
                if crazyTankGuideMgr.curStep == 218 or crazyTankGuideMgr.curStep == 219 then --去点出售
                    crazyTankGuideMgr:endNewGuid()
                elseif  crazyTankGuideMgr.curStep == 222 or crazyTankGuideMgr.curStep == 223 then --点切换
                    guideId = 224
                    guideBtn = equipHandleIcon
                elseif crazyTankGuideMgr.curStep == 245 then --点出售
                    guideId = 246
                    guideBtn = equipHandleBtn
                end
            end
        else --分解
            if crazyTankGuideMgr.isGuiding then
                if crazyTankGuideMgr.curStep == 218 or crazyTankGuideMgr.curStep == 219 then --点切换
                    guideId = 220
                    guideBtn = equipHandleIcon
                elseif crazyTankGuideMgr.curStep == 222 or crazyTankGuideMgr.curStep == 223 then  --点分解
                    crazyTankGuideMgr:endNewGuid()
                end
            end         
        end

        if guideId and guideBtn then
            crazyTankGuideMgr:displayGuild()
            crazyTankGuideMgr:setGuideStepField(guideId, guideBtn)
            crazyTankGuideMgr:showGuide(guideId)
        end
    end

    local closePx, closePy = v_w - 26, v_h - 20
    local closeBtn = G_createBotton(mBg, ccp(closePx, closePy), {}, "crazytank_closeBtn2.png", "crazytank_closeBtn2_Down.png", "crazytank_closeBtn2_Down.png", function (...)

        self:closeLotteryEquipCompareDetailView()

    end, 1, -(layerNum - 1) * 20 - 6, 3, nil, ccp(0.5, 0.5))

    local closeSp = G_addSp3(mBg, ccp(closePx, closePy), "crazytank_closeBtn2.png", {anchorCcp = ccp(0.5, 0.5), callFun = function ( ... )

        self:closeLotteryEquipCompareDetailView()
        
    end, priority = -(layerNum - 1) * 20 - 5, clickWait = true, scale = 2, opacity = 0})

    sceneGame:addChild(self.equipDetailLayer, layerNum + 1)

end

function crazytankDialog:createEquipAttributesDetailView(equip, up)
    local eId, eLevel, eQuality, eAttributes = equip[1], equip[2], equip[3], equip[4]

    local fontSize = G_getLS(18, 16)

    local panel_w, panel_h = G_getLS(500, 500), 135

    local attributes_panel = LuaCCScale9Sprite:createWithSpriteFrameName("crazytank_equipSelNewBg2.png", CCRect(10, 10, 2, 2), function (...) end)
    attributes_panel:setContentSize(CCSizeMake(panel_w, panel_h))
    attributes_panel:setOpacity(0)

    local equipIconSp = crazytankVoApi:getEquipIcon(eId, eLevel, eQuality)
    equipIconSp:setPosition(ccp(G_getW(equipIconSp) * 0.5 - 20, panel_h - G_getH(equipIconSp) * 0.5 + 20))
    attributes_panel:addChild(equipIconSp)

    local nameStr, color = crazytankVoApi:getEquipNameAndColor(eId, eQuality)
    local nameLb = LabelTTFWithOutline:create(nameStr, G_getLS(26, 22), true, color, G_ColorBlack)
    nameLb:setAnchorPoint(ccp(0, 0.5))
    nameLb:setPosition(ccp(114 + G_getLS(0, 0), G_getPy(equipIconSp) + G_getH(equipIconSp) * 0.5 - G_getH(nameLb) * 0.5 - 10 - 20))
    attributes_panel:addChild(nameLb)

    local eak = {"spd", "hp", "atk", "def"}

    local eapy = G_getPy(nameLb) - G_getH(nameLb) * 0.5 - 10
    if G_isIOS() ~= true then
        eapy = eapy + 18
        G_setP(nameLb, ccp(114 + G_getLS(0, 0), G_getPy(equipIconSp) + G_getH(equipIconSp) * 0.5 - G_getH(nameLb) * 0.5 - 10 - 2))
    end

    for k = 1, 4 do
        local attributeLb = LabelTTFWithOutline:create(getlocal(string.format("crazytank_property_%s", eak[k]), {""}), fontSize, false, ccc3(255,255,255), G_ColorBlack)
        attributeLb:setAnchorPoint(ccp(0, 0.5))
        attributeLb:setPosition(ccp(G_getPx(nameLb), eapy - G_getH(attributeLb) * 0.5))
        attributes_panel:addChild(attributeLb)

        local valueLb = LabelTTFWithOutline:create(crazytankVoApi:formatAttributeValue(eak[k], eAttributes[k]), fontSize, false, ccc3(255,255,255), G_ColorBlack)
        valueLb:setAnchorPoint(ccp(1, 0.5))
        valueLb:setPosition(ccp(238 + 30 + G_getLS(0, 20), G_getPy(attributeLb)))
        attributes_panel:addChild(valueLb)

        eapy = eapy - G_getH(attributeLb) - 5

        if up and next(up) then
            local diffpic = nil
            if up[k] == 1 then
                diffpic = "crazytank_proup.png"
            elseif up[k] == -1 then
                diffpic = "crazytank_prodown.png"
            end

            if diffpic then
                G_addSp3(attributes_panel, ccp(253 + 30 + G_getLS(0, 20), G_getPy(attributeLb)), diffpic, {anchorCcp = Anchor.MiddleCenter})
            end
        end
    end

    eapy = G_getPy(nameLb) - G_getH(nameLb) * 0.5 - 10

    local attributesIndex = crazytankVoApi.attributesIndex
    --有特殊属性
    if eAttributes[5] and next(eAttributes[5]) then
        if #eAttributes[5] > 1 then
            table.sort(eAttributes[5], function (a, b)
                if attributesIndex[a[1]] < attributesIndex[b[1]] then
                    return true
                end
                return false
            end)
        end
        for k, v in pairs(eAttributes[5]) do
            local attributeLb = LabelTTFWithOutline:create(getlocal(string.format("crazytank_property_%s", v[1]), {""}), fontSize, false, ccc3(213,202,141), G_ColorBlack)
            attributeLb:setAnchorPoint(ccp(0, 0.5))
            attributeLb:setPosition(ccp(285 + 30 + G_getLS(0, 15), eapy - G_getH(attributeLb) * 0.5))
            attributes_panel:addChild(attributeLb)

            local valueLb = LabelTTFWithOutline:create(crazytankVoApi:formatAttributeValue(v[1], v[2]), fontSize, false, G_ColorWhite, G_ColorBlack)
            valueLb:setAnchorPoint(ccp(1, 0.5))
            valueLb:setPosition(ccp(456 + 30 + G_getLS(0, 35), G_getPy(attributeLb)))
            attributes_panel:addChild(valueLb)

            eapy = eapy - G_getH(attributeLb) - 5

            local descLb = LabelTTFWrapWithOutline:create(crazytankVoApi:getAttributeSimpleDesc(v[1]), fontSize, false, ccc3(162,162,162), G_ColorBlack, CCSizeMake(210, 0), {h = kCCTextAlignmentLeft, v = kCCVerticalTextAlignmentCenter})
            descLb:setAnchorPoint(ccp(0, 0.5))
            descLb:setPosition(ccp(G_getPx(attributeLb), eapy - G_getH(descLb) * 0.5))
            attributes_panel:addChild(descLb)

            eapy = eapy - G_getH(descLb) - 5
        end
    end

    return attributes_panel
end

function crazytankDialog:closeLotteryEquipCompareDetailView()
    if self.equipDetailLayer and tolua.cast(self.equipDetailLayer, "CCLayer") then
        self.equipDetailLayer:removeFromParentAndCleanup(true)
        self.equipDetailLayer = nil
    end
end

function crazytankDialog:useEquipHandle(callback)
    crazytankVoApi:sockRequest("equip.use", {}, function (...)
        if self:isClosed() then
            do return end
        end

        self.vo = crazytankVoApi:getVo()

        if not crazytankVoApi:isHasLastLotteryEquip() then
            self:closeLotteryEquipCompareDetailView()
        end
        if self.useindex then
            self:refreshEquipGridView(self.useindex)
        end
        self:refreshBaseAttributesView()
        self:initTreasureBoxView()

        if callback and type(callback) == "function" then
            callback()
        end

    end)
end

--出售或分解装备
function crazytankDialog:saleEquipHandle(ew, callback)
    crazytankVoApi:sockRequest("equip.sale", {ew = ew}, function (data)
        if self:isClosed() then
            do return end
        end

        self.vo = crazytankVoApi:getVo()
        self.boxOpenNoWait = true
        self:closeLotteryEquipCompareDetailView()
        self:initTreasureBoxView()

        if data.reward then
            self:playTreasureBoxLotteryRewardsAnim(data.reward)
            local arr = CCArray:create()
            arr:addObject(CCDelayTime:create(0.9))
            arr:addObject(CCCallFunc:create(function (...)
                self:refreshTopView()
            end))
            self.bgLayer:runAction(CCSequence:create(arr))
        else
            self:refreshTopView()
        end

        if callback and type(callback) == "function" then
            local arr = CCArray:create()
            arr:addObject(CCDelayTime:create(0.5))
            arr:addObject(CCCallFunc:create(function (...)
                callback()
            end))
            self.bgLayer:runAction(CCSequence:create(arr))
        end
    end)
end

function crazytankDialog:doTreasureBoxLottery()
    if self:isClosed() then
        do return end
    end
    local num, eq, ew = 1, nil, 1
    local auto = nil
    if crazytankVoApi:isAutoLottery() then
        if not self.auto then
            self.auto = crazytankVoApi:getTreasureBoxAutoLotterySettings()
        end
        auto = self.auto
        num = auto.bn --一次性开启宝箱的数量
        eq = auto.eq --委托装备品质
        ew = auto.ew --被替换装备处理方式
    end
    self.vo = crazytankVoApi:getVo()
    
    if crazytankVoApi:getResourceNum("p1") < num then
        G_showTipsDialog(getlocal("crazytank_boxnull"))

        crazytankVoApi:setAutoLotteryStatus(false)

        self:removeChilunAutoAnim()
        do return end
    end

    self.openBoxTime = G_getCurDeviceMillTime()
    crazytankVoApi:sockRequest("box.lottery", {num = num, eq = eq}, function (data)
        if self:isClosed() then
            do return end
        end

        if data.reward and next(data.reward) then
            local rewardList = FormatItem(data.reward)
            G_showRewardTip(rewardList)
        end

        self.vo = crazytankVoApi:getVo()

        local lotteryQuality = self.vo.lastlottery and self.vo.lastlottery[1] and crazytankVoApi:getEquipQuality(self.vo.lastlottery[1]) or nil
        eventDispatcher:dispatchEvent("crazytank.JFActive.refresh")
        self:initTreasureBoxOpenAnim()

        self:playTreasureBoxOpenAnim(lotteryQuality ,function (...)
            if self:isClosed() then
                do return end
            end
            self:refreshTreasureBoxView()
            self:closeTreasureBoxOpenAnin()

            local eId = self.vo.lastlottery[1]
            self.useindex = crazytankVoApi:getEquipIndexById(eId)

            if crazytankVoApi:isAutoLottery() then
                local able,state = crazytankVoApi:isAutoFinished(self.vo.lastlottery)
                if able then
                    if state and state == 999 then  --挑战券满了停止的自动开箱
                        G_showTipsDialog(getlocal("crazytank_pkpropfull"))
                        crazytankVoApi:setAutoLotteryStatus(false)
                        self:removeChilunAutoAnim()
                    end
                    if crazytankVoApi:getShowedDialogCount() <= 0 and (not self:isClosed()) then
                        self:showLotteryEquipCompareDetailView(self.layerNum + 1)
                    else
                        -- crazytankVoApi:setAutoLotteryStatus(false)
                        G_showTipsDialog(getlocal("crazytank_autostoptip"))
                    end
                else
                    if not self:isClosed() then
                        self:saleEquipHandle(ew, function (...)
                            if crazytankVoApi:isAutoLottery() then
                                self:doTreasureBoxLottery()
                            end

                        end)
                    end
                end
                do return end
            end
            
            self:showLotteryEquipCompareDetailView(self.layerNum + 1)
        end)
    end)
end

function crazytankDialog:showTreasureBoxLotteryEquip()
    self.treasureBoxSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_boxopened.png"))

    if self.boxOpenGlow and self.boxOpenGlow[2] then
        local boxOpenGlowSp = tolua.cast(self.boxOpenGlow[2], "CCSprite")
        boxOpenGlowSp:setVisible(false)
    end

    -- self.vo = crazytankVoApi:getVo()
    local lotteryQuality = self.vo.lastlottery and self.vo.lastlottery[1] and crazytankVoApi:getEquipQuality(self.vo.lastlottery[1]) or nil
    if lotteryQuality then 
        -- lotteryQuality = self.useIdx
        boxOpenOrderShineSp = G_addSp3(self.treasureBoxSp,ccp(240,400 - 181),"ctBoxOrderBgPic_"..lotteryQuality..".png",{anchorCcp=ccp(0.5,0.5)})
        -- G_setBlendFunc(boxOpenOrderShineSp, GL_SRC_ALPHA, GL_ONE)
    else
        print " ======= e r r o r : :  lotteryQuality is nil ======= "
    end

    local glowSp = G_addSp3(self.treasureBoxSp, ccp(G_getW(self.treasureBoxSp) * 0.5, 126), "ctbox_openglow2.png", {anchorCcp = ccp(0.5, 144 / 477)})
    G_setBlendFunc(glowSp, GL_SRC_ALPHA, GL_ONE)
    self.glowSp = glowSp
    glowSp:setTag(1111)
    local eId = self.vo.lastlottery[1]
    local eindex = crazytankVoApi:getEquipIndexById(eId)
    local epic = crazytankVoApi:getEquipPic(eId)
    local factor = G_iphoneType_4 and 0.85 or 1

    self.treasureBoxLotteryEquipSp = G_addSp3(self.treasureBoxSp, ccp(G_getW(self.treasureBoxSp) * 0.5, 205), epic, {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        self:showLotteryEquipCompareDetailView(self.layerNum + 1)
    end, priority = -(self.layerNum - 1) * 20 - 5, scale = 0.3 * factor})

    self.treasureBoxLotteryEquipSp:runAction(CCScaleTo:create(0.1, 0.7 * factor))
end

function crazytankDialog:initTreasureBoxOpenAnim()
    local addHeight, boxScale = 0, 1
    if G_iphoneType_X then
        addHeight = 120
    elseif G_iphoneType_4 then
        addHeight, boxScale = -60, 0.85
    end

    if not self.treasureBoxOpenAnimLayer then
        self.treasureBoxOpenAnimLayer = G_addNode(self.bgLayer, getCenterPoint(self.bgLayer), {anchorCcp = Anchor.MiddleCenter, size = CCSizeMake(G_SW, G_SH), zorder = 2})
    end
    self.treasureBoxOpenAnimLayer:setVisible(false)
    self.treasureBoxOpenAnimLayer:setPosition(ccp(99999, 0))

    if not self.robotArmSp1 then
        self.robotArmSp1 = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(0, 0), "ctbox_jixiebi.png", {anchorCcp = Anchor.MiddleCenter, flipX = true, noTouch = true})
    end

    if not self.robotArmSp2 then
        self.robotArmSp2 = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(0, 0), "ctbox_jixiebi.png", {anchorCcp = Anchor.MiddleCenter, noTouch = true})
    end

    if not self.robotArmLightningSpTb then
        self.robotArmLightningSpTb = {}
    end

    if not self.robotArmLightningSpTb[1] then
        self.robotArmLightningSpTb[1] = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(145, 203 + addHeight), "ctbox_jixiebi_sd1.png", {anchorCcp = Anchor.MiddleCenter, visible = false, noTouch = true})
    end

    if not self.robotArmLightningSpTb[2] then
        self.robotArmLightningSpTb[2] = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(495, 203 + addHeight), "ctbox_jixiebi_sd1.png", {anchorCcp = Anchor.MiddleCenter, visible = false, flipX = true, noTouch = true})
    end

    if not self.robotArmSmokeSpTb then
        self.robotArmSmokeSpTb = {}
    end

    if not self.robotArmSmokeSpTb[1] then
        self.robotArmSmokeSpTb[1] = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(440, 226 + addHeight), "ctbox_yanwu1.png", {anchorCcp = Anchor.MiddleCenter, visible = false, noTouch = true})
    end

    if not self.robotArmSmokeSpTb[2] then
        self.robotArmSmokeSpTb[2] = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(200, 226 + addHeight), "ctbox_yanwu1.png", {anchorCcp = Anchor.MiddleCenter, visible = false, flipX = true, noTouch = true})
    end

    if not self.treasureBoxGlowSpTb then
        self.treasureBoxGlowSpTb = {}
    end

    for k = 1, 9 do
        if not self.treasureBoxGlowSpTb[k] then
            local treasureBoxGlowSp = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(G_getPx(self.treasureBoxSp), G_getPy(self.treasureBoxSp) + 62 * boxScale), string.format("ctbox_glow_q%d.png", k), {anchorCcp = Anchor.MiddleCenter, visible = false, opacity = 0, noTouch = true, scale = boxScale})
            G_setBlendFunc(treasureBoxGlowSp, GL_SRC_ALPHA, GL_ONE)

            self.treasureBoxGlowSpTb[k] = treasureBoxGlowSp
        end
        local treasureBoxGlowSp = tolua.cast(self.treasureBoxGlowSpTb[k], "CCSprite")
        treasureBoxGlowSp:setVisible(false)
        treasureBoxGlowSp:setOpacity(0)
    end

    if not self.boxOpenGlow then
        self.boxOpenGlow = {}
    end

    for k = 1, 2 do
        if not self.boxOpenGlow[k] then
            local boxOpenGlowSp = G_addSp3(self.treasureBoxOpenAnimLayer, ccp(0, 0), string.format("ctbox_openglow%d.png", k), {anchorCcp = Anchor.MiddleCenter, visible = false, noTouch = true, scale = boxScale})
            G_setBlendFunc(boxOpenGlowSp, GL_SRC_ALPHA, GL_ONE)

            self.boxOpenGlow[k] = boxOpenGlowSp
        end
        local boxOpenGlowSp = tolua.cast(self.boxOpenGlow[k], "CCSprite")
        boxOpenGlowSp:setVisible(false)
        if G_iphoneType_4 then
            G_setP(boxOpenGlowSp, ccp(320, 255))
        else
            G_setP(boxOpenGlowSp, ccp(320, 346 + addHeight))        
        end
    end

    G_setP(self.robotArmSp1, ccp(-80, 316 + addHeight))
    G_setP(self.robotArmSp2, ccp(717, 316 + addHeight))

    G_setP(self.robotArmLightningSpTb[1], ccp(145, 243 + addHeight))
    G_setP(self.robotArmLightningSpTb[2], ccp(495, 243 + addHeight))

    G_setP(self.robotArmSmokeSpTb[1], ccp(440, 266 + addHeight))
    G_setP(self.robotArmSmokeSpTb[2], ccp(200, 266 + addHeight))
end

function crazytankDialog:playTreasureBoxOpenAnim(lotteryQuality, callback)
    -- --PlayEffect(audioCrazypetCfg.crazyOpeningBox)
    crazytankVoApi:setTreasureBoxOpeningStatus(true)
    local useAnimQltTt = lotteryQuality == 1 and 0 or 15
    local addHeight = 0
    if G_iphoneType_X then
        addHeight = 120
    elseif G_iphoneType_4 then
        addHeight = -60
    end

    local ft = 1 / 38

    self.treasureBoxOpenAnimLayer:setVisible(true)
    self.treasureBoxOpenAnimLayer:setPosition(ccp(G_SW * 0.5, G_SH * 0.5))

    self.robotArmSp1:stopAllActions()
    self.robotArmSp2:stopAllActions()
    self.robotArmSp1:runAction(CCEaseSineInOut:create(CCMoveTo:create(6 * ft, ccp(78, 316 + addHeight))))
    self.robotArmSp2:runAction(CCEaseSineInOut:create(CCMoveTo:create(6 * ft, ccp(563, 316 + addHeight))))

    for k = 1, 2 do
        local robotArmLightningSp = tolua.cast(self.robotArmLightningSpTb[k], "CCSprite")
        local arr = CCArray:create()
        arr:addObject(CCDelayTime:create(10 * ft))
        arr:addObject(CCCallFunc:create(function (...)
            robotArmLightningSp:setVisible(true)
            robotArmLightningSp:setOpacity(255)
        end))

        local frameArr = CCArray:create()
        for i = 1, 10 do
            frameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("ctbox_jixiebi_sd%d.png", i)))
        end
        local sdAnim = CCAnimation:createWithSpriteFrames(frameArr)
        sdAnim:setDelayPerUnit(0.15)
        arr:addObject(CCAnimate:create(sdAnim))
        arr:addObject(CCAnimate:create(sdAnim))
        -- arr:addObject(CCAnimate:create(sdAnim))

        robotArmLightningSp:runAction(CCSequence:create(arr))
        robotArmLightningSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(30 * ft), CCFadeTo:create(15 * ft, 0)))
    end

    for k = 1, 2 do
        local robotArmSmokeSp = tolua.cast(self.robotArmSmokeSpTb[k], "CCSprite")
        local arr = CCArray:create()
        arr:addObject(CCDelayTime:create(15 * ft))
        arr:addObject(CCCallFunc:create(function (...)
            robotArmSmokeSp:setVisible(true)
            robotArmSmokeSp:setOpacity(255)
        end))

        local frameArr = CCArray:create()
        for i = 1, 10 do
            frameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("ctbox_yanwu%d.png", i)))
        end
        local ywAnim = CCAnimation:createWithSpriteFrames(frameArr)
        ywAnim:setDelayPerUnit(0.1)
        arr:addObject(CCAnimate:create(ywAnim))
        arr:addObject(CCAnimate:create(ywAnim))
        -- arr:addObject(CCAnimate:create(ywAnim))
        -- arr:addObject(CCAnimate:create(ywAnim))

        robotArmSmokeSp:runAction(CCSequence:create(arr))
        robotArmSmokeSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(30 * ft), CCFadeTo:create(15 * ft, 0)))
    end

    self.treasureBoxSp:stopAllActions()

    self.treasureBoxSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(15 * ft), CCCallFunc:create(function (...)
        local moveAnimArr = CCArray:create()
        moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((22 - 15) * ft, ccp(0, 10))))
        moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((29 - 22) * ft, ccp(0, -10))))
        if lotteryQuality ~= 1 then 
            moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((35 - 29) * ft, ccp(0, 10))))
            moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((41 - 35) * ft, ccp(0, -10))))
        end
        -- moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((45 - 41) * ft, ccp(0, 10))))
        -- moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((49 - 45) * ft, ccp(0, -10))))
        -- for k = 1, 4 do
        --     moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((53 - 49) * ft, ccp(0, 10))))
        --     moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((57 - 53) * ft, ccp(0, -10))))
        -- end
        -- for k = 1, 8 do
        --     moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((84 - 81) * ft, ccp(0, 10))))
        --     moveAnimArr:addObject(CCEaseSineInOut:create(CCMoveBy:create((87 - 84) * ft, ccp(0, -10))))
        -- end
        self.treasureBoxSp:runAction(CCSequence:create(moveAnimArr))

        local rotateAnimArr = CCArray:create()
        rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((19 - 15) * ft, 1.5)))
        rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((25 - 19) * ft, -1.5)))
        rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((29 - 25) * ft, 0)))
        if lotteryQuality ~= 1 then 
            rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((32 - 29) * ft, 2)))
            rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((38 - 32) * ft, -2)))
            rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((41 - 38) * ft, 0)))
        end
        -- rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((43 - 41) * ft, 1.5)))
        -- rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((47 - 43) * ft, -1.5)))
        -- rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((49 - 47) * ft, 0)))
        -- for k = 1, 3 do
        --     rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((51 - 49) * ft, 1)))
        --     rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((55 - 51) * ft, -1)))
        --     rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((57 - 55) * ft, 0)))
        -- end
        -- for k = 1, 8 do
        --     rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((82 - 81) * ft, 0.5)))
        --     rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((86 - 82) * ft, -0.5)))
        --     rotateAnimArr:addObject(CCEaseSineInOut:create(CCRotateTo:create((87 - 86) * ft, 0)))
        -- end
        self.treasureBoxSp:runAction(CCEaseSineInOut:create(CCSequence:create(rotateAnimArr)))
    end)))

    self.treasureBoxSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(( 30+ useAnimQltTt ) * ft), CCCallFunc:create(function (...)
        -- --PlayEffect(audioCrazypetCfg.crazyOpenBox)
        self.treasureBoxSp:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_boxopened.png"))

    end)))

    self.treasureBoxSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(( 32 + useAnimQltTt ) * ft), CCCallFunc:create(function (...)

        self:showTreasureBoxLotteryEquip()

    end)))

    --aniShowTb 动画表现表
    local aniShowTb = {1,lotteryQuality}

    local glowdelay = {15, 28, 41, 54, 67, 80, 93, 106, 119}
    for k = 1, 6 do
        local glowIdx = k
        if k == 2 and aniShowTb[k] ~= 1 then
            glowIdx = lotteryQuality
        elseif k >= 2 then
            do break end
        end
        local glowSp = tolua.cast(self.treasureBoxGlowSpTb[glowIdx], "CCSprite")
        glowSp:setVisible(true)

        local arr = CCArray:create()
        arr:addObject(CCDelayTime:create(glowdelay[k] * ft))
        arr:addObject(CCEaseSineInOut:create(CCFadeTo:create(5 * ft, 255)))
        arr:addObject(CCEaseSineInOut:create(CCFadeTo:create(3 * ft, 0.5 * 255)))
        arr:addObject(CCEaseSineInOut:create(CCFadeTo:create(4 * ft, 255)))
        arr:addObject(CCCallFunc:create(function (...)
                glowSp:setVisible(false)
                glowSp:setOpacity(0)
        end))
        glowSp:runAction(CCSequence:create(arr))
    end

    for k = 1, 2 do
        local boxOpenGlowSp = tolua.cast(self.boxOpenGlow[k], "CCSprite")
        local arr = CCArray:create()
        local det = 30 + useAnimQltTt--lotteryQuality == 1 and 30 or 40
        arr:addObject(CCDelayTime:create(det * ft))
        arr:addObject(CCCallFunc:create(function (...)
            boxOpenGlowSp:setVisible(true)
            boxOpenGlowSp:setOpacity(255)
        end))
        if k == 1 then
            arr:addObject(CCEaseSineInOut:create(CCFadeTo:create(10 * ft, 0)))
            arr:addObject(CCCallFunc:create(function (...)
                boxOpenGlowSp:setVisible(false)
                boxOpenGlowSp:setOpacity(0)
            end))
        end
        boxOpenGlowSp:runAction(CCSequence:create(arr))
    end

    local function playLiziAnim(pos, isFlip)
        local liziSp = G_addSp3(self.treasureBoxOpenAnimLayer, pos, "ctbox_openbox_lz1.png", {anchorCcp = Anchor.MiddleCenter, flipX = isFlip})
        G_setBlendFunc(liziSp, GL_SRC_ALPHA, GL_ONE)
        local frameArr = CCArray:create()
        for i = 1, 10 do
            frameArr:addObject(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(string.format("ctbox_openbox_lz%d.png", i)))
        end
        local anim = CCAnimation:createWithSpriteFrames(frameArr)
        anim:setDelayPerUnit(0.1)
        liziSp:runAction(CCSequence:createWithTwoActions(CCAnimate:create(anim), CCCallFunc:create(function (...)
            liziSp:removeFromParentAndCleanup(true)
            liziSp = nil
        end)))
    end

    local liziPosY = 256 + addHeight
    local liziAnimCfg = {{19, 190}, {25, 445}, {32, 250}, {38, 400}, {43, 190}, {47, 445}, {51, 250}, {55, 400}, {59, 190}, {63, 445}, {67, 250}, {71, 400}, {75, 190}, {79, 445}, {82, 250}, {86, 400}, {88, 190}, {92, 445}, {94, 250}, {98, 400}, {100, 190}, {104, 445}, {106, 250}, {110, 400}, {112, 190}, {116, 445}, {118, 250}, {122, 400}, {124, 190}, {128, 445}}

    local arr = CCArray:create()

    for k = 1, 10 do
        local v = liziAnimCfg[k]
        if k == 1 then
            arr:addObject(CCDelayTime:create(v[1] * ft))
        else
            arr:addObject(CCDelayTime:create((v[1] - liziAnimCfg[k - 1][1]) * ft))
        end

        if k % 2 == 0 then
            arr:addObject(CCCallFunc:create(function (...)
                playLiziAnim(ccp(v[2], liziPosY), true)
            end))

        else
            arr:addObject(CCCallFunc:create(function (...)
                playLiziAnim(ccp(v[2], liziPosY), false)
            end))
        end
    end
    arr:addObject(CCDelayTime:create((70 - 63) * ft))
    arr:addObject(CCCallFunc:create(function (...)
        playLiziAnim(ccp(240, 261 + addHeight), false)
        playLiziAnim(ccp(405, 261 + addHeight), false)
    end))
    -- for k, v in pairs(liziAnimCfg) do
    --     if k == 1 then
    --         arr:addObject(CCDelayTime:create(v[1] * ft))
    --     else
    --         arr:addObject(CCDelayTime:create((v[1] - liziAnimCfg[k - 1][1]) * ft))
    --     end

    --     if k % 2 == 0 then
    --         arr:addObject(CCCallFunc:create(function (...)
    --             playLiziAnim(ccp(v[2], liziPosY), true)
    --         end))

    --     else
    --         arr:addObject(CCCallFunc:create(function (...)
    --             playLiziAnim(ccp(v[2], liziPosY), false)
    --         end))
    --     end
    -- end
    -- arr:addObject(CCDelayTime:create((131 - 128) * ft))
    -- arr:addObject(CCCallFunc:create(function (...)
    --     playLiziAnim(ccp(240, 261), false)
    --     playLiziAnim(ccp(405, 261), false)
    -- end))

    self.treasureBoxSp:runAction(CCSequence:create(arr))
    self.treasureBoxSp:runAction(CCSequence:createWithTwoActions(CCDelayTime:create(( 45 + useAnimQltTt ) * ft), CCCallFunc:create(function (...)
        crazytankVoApi:setTreasureBoxOpeningStatus(false)
        if callback and type(callback) == "function" then
            callback()
        end
    end)))
end

function crazytankDialog:closeTreasureBoxOpenAnin(isRealRmove)
    if isRealRmove then
        if self.treasureBoxOpenAnimLayer and tolua.cast(self.treasureBoxOpenAnimLayer, "CCNode") then
            self.treasureBoxOpenAnimLayer:stopAllActions()
            self.treasureBoxOpenAnimLayer:removeFromParentAndCleanup(true)
            self.treasureBoxOpenAnimLayer = nil

            self.robotArmLightningSpTb = {}
            self.robotArmSmokeSpTb = {}
            self.treasureBoxGlowSpTb = {}
            self.boxOpenGlow = {}
            self.robotArmSp1 = nil
            self.robotArmSp2 = nil

            self.treasureBoxSp:stopAllActions()
        end
    else
        if self.treasureBoxOpenAnimLayer and tolua.cast(self.treasureBoxOpenAnimLayer, "CCNode") then
            self.treasureBoxOpenAnimLayer:setVisible(false)
            self.treasureBoxOpenAnimLayer:setPosition(ccp(99999, 0))
        end    
    end
    crazytankVoApi:setTreasureBoxOpeningStatus(false)
end

function crazytankDialog:tick()
    self.vo = crazytankVoApi:getVo()
    local up = false
    if self.vo.boxup_et and self.vo.boxup_et > 0 and self.vo.boxup_et > base.serverTime then
        up = true
    end
    if self.boxup_flag == true and up == false then
        -- crazytankVoApi:sockRequest("get", {}, function (...)
        --     if self:isClosed() then
        --         do return end
        --     end

        --     self:refreshTreasureBoxView()

        -- end)
    end
    self.boxup_flag = up

    if self.isChatMsgUpdate then
        self:setLastChat()
        self.isChatMsgUpdate = false
    end

    if self.curpower == nil or self.curpower == 0 then
        self.curpower = crazytankVoApi:getPower()
    end

    local power = crazytankVoApi:getPower()
    if self.curpower ~= power then
        if self.powerLb and tolua.cast(self.powerLb, "CCLabelBMFont") then
            self.powerLb:setString(crazytankVoApi:getPower())
        end

        G_showNumberChangeCT(self.curpower, power)

        self.curpower = power
    end

    self:refreshRedpoints()

    if self.vo.level < 30 then
        if base.allShowedCommonDialog==0 and crazytankVoApi:getShowedDialogCount() == 0 then --时间过了要有引导
            
            if not crazyTankGuideMgr.isGuiding and not self.equipDetailLayer and not self.taskIsHide then --引导点领奖
                if base.setWaitTime and base.setWaitTime > self.mainTankTime then
                    self.mainTankTime = base.setWaitTime 
                end

                local haveReward = crazytankVoApi:haveTaskReward() 
                if not self.haveMainTankReward and haveReward then
                    self.mainTankTime = G_getCurDeviceMillTime()
                elseif self.haveMainTankReward and haveReward then
                    local time = G_getCurDeviceMillTime() - self.mainTankTime
                    if time > 10000 and self.v_taskpanel then
                        crazyTankGuideMgr:setGuideStepField(238, self.v_taskpanel)
                        crazyTankGuideMgr:showGuide(238)
                        self.mainTankTime = G_getCurDeviceMillTime()
                    end
                end
                self.haveMainTankReward = haveReward
            end

            if not crazyTankGuideMgr.isGuiding and not crazytankVoApi:isHasLastLotteryEquip() then
                if base.setWaitTime and base.setWaitTime > self.openBoxTime then
                    self.openBoxTime = base.setWaitTime
                end

                local num = crazytankVoApi:getResourceNum("p1")
                if self.oldBoxNum <= 0 and num > 0 then
                    self.openBoxTime = G_getCurDeviceMillTime()
                elseif self.oldBoxNum > 0 and num > 0 then
                    local time = G_getCurDeviceMillTime() - self.openBoxTime
                    -- print("time ", time)
                    if time > 10000 then
                        crazyTankGuideMgr:setGuideStepField(239, self:getTreasureBoxGuideSp())
                        crazyTankGuideMgr:showGuide(239)
                        self.openBoxTime = G_getCurDeviceMillTime()
                    end
                end
                self.oldBoxNum = num

                
            end      
        else
            if crazyTankGuideMgr and crazyTankGuideMgr.isGuiding then
                if crazyTankGuideMgr.curStep == 238 or crazyTankGuideMgr.curStep == 239 then
                    crazyTankGuideMgr:endNewGuid()
                end 
            end       
        end
    end

    if crazytankVoApi:isFuncOpen(34) and self.wk_responsed == true then
        local num = crazytankVoApi:getPropNum("p34")
        local max = crazytankMineVoApi:getPickaxeMax()
        if num < max then
            local timeStr, timeNum = crazytankMineVoApi:getGTLeftTime()
            if timeNum <= 0 and not self.isGeting then
                self.isGeting = true
                crazytankMineVoApi:get(function()
                    self.isGeting = nil
                    eventDispatcher:dispatchEvent("mini.res.refresh")
                end)
            end
        end
    end

    if crazyTankGuideMgr.isGuiding then

        if crazyTankGuideMgr.curStep == 168 or crazyTankGuideMgr.curStep == 171 or
            crazyTankGuideMgr.curStep == 174 or crazyTankGuideMgr.curStep == 177 or 
            crazyTankGuideMgr.curStep == 182 or crazyTankGuideMgr.curStep == 187 or 
            crazyTankGuideMgr.curStep == 194 or crazyTankGuideMgr.curStep == 199 or 
            crazyTankGuideMgr.curStep == 206 or crazyTankGuideMgr.curStep == 209 or 
            crazyTankGuideMgr.curStep == 255 or crazyTankGuideMgr.curStep == 270 or 
            crazyTankGuideMgr.curStep == 273 or crazyTankGuideMgr.curStep == 252 or 
            crazyTankGuideMgr.curStep == 283 or crazyTankGuideMgr.curStep == 289 or
            crazyTankGuideMgr.curStep == 292 then

                if self.equipDetailLayer then
                    --如果有装备页面，关了
                    self:closeLotteryEquipCompareDetailView()
                end
        end
    end
end

function crazytankDialog:setLastChat()
    local chatVo = chatVoApi:getLast(5000)
    if chatVo and chatVo.subType then
        local typeStr, color, icon = chatVoApi:getTypeStr(chatVo.subType)
        --最后聊天不用修改
        local isGM = GM_UidCfg[chatVo.sender] and true or false
        if isGM then
            GM_Name[tonumber(chatVo.sender)] = chatVo.senderName
        end
        local sizeSp, sx = 45, G_isOnlyCrazyTank() and 10 or 138
        if icon and self.chatBg then
            if self.lastChatTypeSp and tolua.cast(self.lastChatTypeSp, "CCSprite") then
                self.lastChatTypeSp:removeFromParentAndCleanup(true)
                self.lastChatTypeSp = nil
            end
            self.lastChatTypeSp = CCSprite:createWithSpriteFrameName(icon)
            local typeScale = sizeSp / self.lastChatTypeSp:getContentSize().width
            self.lastChatTypeSp:setAnchorPoint(ccp(0.5, 0.5))
            self.lastChatTypeSp:setPosition(ccp(sx + sizeSp * 0.5, G_getH(self.chatBg) * 0.5))
            self.chatBg:addChild(self.lastChatTypeSp, 2)
            self.lastChatTypeSp:setScale(typeScale)
        end

        local nameStr = chatVoApi:getNameStr(chatVo.type, chatVo.subType, chatVo.senderName, chatVo.reciverName, chatVo.sender)
        local chatfontsize = G_getLS(22, 18)
        if nameStr ~= nil and nameStr ~= "" and chatVo.contentType ~= 3 then
            nameStr = nameStr..":"
            if self.lastChatNameLb then
                self.lastChatNameLb:setString(nameStr)
                if color then
                    self.lastChatNameLb:setColor(color)
                end
            else
                self.lastChatNameLb = GetTTFLabel(nameStr, chatfontsize)
                self.lastChatNameLb:setAnchorPoint(ccp(0, 0.5))
                self.lastChatNameLb:setPosition(ccp(sx + sizeSp + 5, G_getH(self.chatBg) * 0.5))
                self.chatBg:addChild(self.lastChatNameLb, 2)
                if color then
                    self.lastChatNameLb:setColor(color)
                end
            end
            if isGM then
                self.lastChatNameLb:setColor(GM_Color)
            end
        end

        local message = chatVo.content
        if(base.ifChatTransOpen == 1 and chatVo.showTranslate == true and chatVo.translateContent and chatVo.translateContent[G_getCurChoseLanguage()])then
            message = chatVo.translateContent[G_getCurChoseLanguage()]
        end
        if chatVo.params and chatVo.params.emojiId then --动态表情
            message = getlocal("chatEmoji_msgReceiveTips")
        end
        if message == nil then
            message = ""
        end
        local msgFont = nil
        --处理ios表情在安卓不显示问题
        if G_isIOS() == false then
            if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
                local tmpTb = {}
                tmpTb["action"] = "EmojiConv"
                tmpTb["parms"] = {}
                tmpTb["parms"]["str"] = tostring(message)
                local cjson = G_Json.encode(tmpTb)
                message = G_accessCPlusFunction(cjson)
                msgFont = G_EmojiFontSrc
            end
        end

        local xPos = sx + sizeSp + 20
        if self.lastChatNameLb then
            if chatVo.contentType == 3 then
                self.lastChatNameLb:setString("")
            else
                xPos = xPos + G_getW(self.lastChatNameLb)
            end
        end
        local message = string.gsub(message, "<rayimg>", "")
        if self.lastChatMsgLb then
            self.lastChatMsgLb:setString(message)
            if msgFont then
                self.lastChatMsgLb:setFontName(msgFont)
            end
        else
            self.lastChatMsgLb = GetTTFLabelWrap(message, chatfontsize, CCSizeMake(self.chatBg:getContentSize().width - xPos - 105, 35), kCCTextAlignmentLeft, kCCVerticalTextAlignmentCenter, msgFont)
            self.lastChatMsgLb:setAnchorPoint(ccp(0, 0.5))
            self.lastChatMsgLb:setPosition(ccp(xPos, G_getH(self.chatBg) * 0.5))
            self.chatBg:addChild(self.lastChatMsgLb, 2)
        end

        self.lastChatMsgLb:setDimensions(CCSize(self.chatBg:getContentSize().width - xPos - 105, 40))
        if chatVo.contentType and chatVo.contentType == 2 then --战报
            self.lastChatMsgLb:setColor(G_ColorYellow)
        else
            self.lastChatMsgLb:setColor(color)
        end
        if isGM then
            self.lastChatMsgLb:setColor(GM_Color)
        end
        self.lastChatMsgLb:setPosition(ccp(xPos, G_getH(self.chatBg) * 0.5))
    else
        if self.lastChatTypeSp and tolua.cast(self.lastChatTypeSp, "CCSprite") then
            self.lastChatTypeSp:removeFromParentAndCleanup(true)
            self.lastChatTypeSp = nil
        end
        local sizeSp, sx = 45, G_isOnlyCrazyTank() and 10 or 138
        self.lastChatTypeSp = CCSprite:createWithSpriteFrameName("cin_chatBtnWorld2.png")
        local typeScale = sizeSp / self.lastChatTypeSp:getContentSize().width
        self.lastChatTypeSp:setAnchorPoint(ccp(0.5, 0.5))
        self.lastChatTypeSp:setPosition(ccp(sx + sizeSp * 0.5, G_getH(self.chatBg) * 0.5))
        self.chatBg:addChild(self.lastChatTypeSp, 2)
        self.lastChatTypeSp:setScale(typeScale)
    end
end

function crazytankDialog:refreshFuncOpen()
    local unlockArr = {4,5,7,15,22}  --4飞艇 5关卡 7基金(礼包列表) 15 巅峰进机场 22任务  
    for k, v in pairs(self.cfg.funcopen) do
        local flag = crazytankVoApi:isFuncOpen(k)
        if self.funcOpenFlagTb[k] ~= flag then
            if G_table_contains(unlockArr, k) then
                if k == 15 then --竞技场
                    if flag == true then
                        self.arenaBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_openBox_jjc1.png"))
                    else
                        self.arenaBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_openBox_jjc2.png"))
                    end
                elseif k == 4 then --飞艇
                    self:refreshSelectedAirship()
                elseif k == 5 then --关卡
                    if flag == true then
                        self.checkpointBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_checkpoint1.png"))
                    else
                        self.checkpointBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_checkpoint2.png"))
                    end
                elseif k == 7 then --基金（原礼包列表）
                    if flag == true then
                        self.jjBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_openBox_jj1.png"))
                    else
                        self.jjBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_openBox_jj2.png"))
                    end
                elseif k == 6 then --挑战
                    if flag == true then
                        self.challengeBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_challenge1.png"))
                    else
                        self.challengeBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_challenge2.png"))
                    end
                elseif k == 12 then --将领
                    self:refreshOtherFunctions()
                elseif k == 13 then --军衔
                    if flag == true then
                        self.militaryRankBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_rank1.png"))
                    else
                        self.militaryRankBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_rank2.png"))
                    end
                elseif k == 16 then --寻宝
                    if flag == true then
                        self.searchGiftBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_search1.png"))
                    else
                        self.searchGiftBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_search2.png"))
                    end
                elseif k == 20 then --演武
                    if flag == true then
                        self.fubenBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_fuben1.png"))
                    else
                        self.fubenBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_fuben2.png"))
                    end
                elseif k == 22 then --任务self.taskBtn
                    if flag == true then
                        self.taskBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_taskEntry1.png"))
                    else
                        self.taskBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_taskEntry2.png"))
                    end
                elseif k == 28 then
                    if self.activeJFEntry and tolua.cast(self.activeJFEntry, "CCSprite") then
                        if flag == true then
                            self.activeJFEntry:setPosition(self.jfActiveEntryPos)
                        else
                            self.activeJFEntry:setPosition(ccp(9999,9999))
                        end    
                    end
                elseif k == 33 then --军团
                    if flag == true then
                        self.allianceBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_alliance1.png"))
                    else
                        self.allianceBtn:setDisplayFrame(CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("crazytank_alliance2.png"))
                    end
                end
                self.funcOpenFlagTb[k] = flag
            end
        end
    end
end

function crazytankDialog:checkFuncOpen(fid)
    local flag, unlockTaskId = crazytankVoApi:isFuncOpen(fid)
    if not flag then
        if unlockTaskId then
            -- local desc = crazytankVoApi:getTaskDescById(unlockTaskId)
            local task = crazytankVoApi:getCurTask()
            local id = crazytankVoApi:getTaskCfg(task[1]).id
            G_showTipsDialog(getlocal("crazytank_funcopen_tip", {unlockTaskId - id + 1}))
        else
            G_showTipsDialog(getlocal("ac_kxz_unlock_tips"))
        end
    end

    return flag
end

function crazytankDialog:checkCanAutoLottery()
    self.vo = crazytankVoApi:getVo()

    local bn = self.auto.bn or 1

    if crazytankVoApi:getResourceNum("p1") < bn then
        G_showTipsDialog(getlocal("crazytank_boxnull"))
        return false
    end

    if self.vo.lastlottery and next(self.vo.lastlottery) then
        G_showTipsDialog(getlocal("crazytank_notautotip"))
        return false
    end

    if self.auto.tz == 1 then
        local p1num, p1max = crazytankVoApi:getResourceNum("p4"), crazytankVoApi:getpkpropMax()
        if p1num >= p1max then --委托挑战券数量已达上限
            G_showTipsDialog(getlocal("crazytank_pkpropfull"))
            return false
        end
    end

    return true
end

function crazytankDialog:playTreasureBoxLotteryRewardsAnim(rewards)
    -- --PlayEffect(audioCrazypetCfg.outingBox)
    -- --PlayEffect(audioCrazypetCfg.expUpFlying)--expArrived
    math.randomseed(string.sub(string.reverse(tostring(os.time())), 1, 7))

    local rewardList = FormatItem(rewards)
    for k, v in pairs(rewardList) do
        self:randomRewardJump(v.num, v.type, v.key)
    end
end

--金币动画
function crazytankDialog:randomRewardJump(rnum, rtype, rkey)
    local inum, imax = 1, 5
    local narr = {} --拆分奖励数量
    if rnum >= imax then
        inum = imax
        local n = math.floor(rnum / inum)
        local m = math.floor(rnum % inum)
        for i = 1, inum do
            narr[i] = n
            if i <= m then
                narr[i] = narr[i] + 1
            end
        end
    else
        inum = rnum
        for i = 1, inum do
            narr[i] = 1
        end
    end

    --随机弹跳位置
    -- local mid = 25
    -- local rposList = {0, mid * 0.5, mid * 1, mid * 1.5, mid * 2, mid * 2.5, -mid * 0.5, -mid * 1, -mid * 1.5, -mid * 2, -mid * 2.5}
    local rposList = {0, 8, 15, 25, 40, 50, 65, 35, 40, 45, 50, 55, 60, -8, -15, -25, -40, -50, -65, -35, -40, -45, -50, -55, -60}
    local ridx, pv, jnum = 0, 0, 0
    local playProAni = false
    for k, v in pairs(narr) do
        ridx = math.ceil(math.random() * #rposList)
        ridx = math.max(ridx, 1)
        pv = table.remove(rposList, ridx)

        if rtype == "crazytank" and rkey == "p7" then
            self:doEXPAnim(v, rtype, rkey, pv, rnum)
            playProAni = true
        elseif rtype == "crazytank" and rkey == "p2" then
            self:doCoinAnim(v, rtype, rkey, pv, rnum)
        else
            self:doRewardRandomJumpAnim(v, rtype, rkey, pv)
        end
    end
    local arr = CCArray:create()
    arr:addObject(CCDelayTime:create(0.7))
    if playProAni == true then
        arr:addObject(CCCallFunc:create(function (...)
            local proAni = G_addOneEff(self.bgLayer, ccp(G_SW/2-18, G_SH-51), 7, "crazytank_EXPProGlow_", {startIdx = 0, delay = 0.1, isOne = true, isblend = true, blendInfo = {GL_SRC_ALPHA, GL_ONE}, childNum = 15, scale = 1})
        end))
    end
    arr:addObject(CCDelayTime:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        if rtype == "crazytank" and (rkey == "p2" or rkey == "p7") then
            self:playNumAni(rkey, rnum)
        end
    end))
    self.bgLayer:runAction(CCSequence:create(arr))
end

function crazytankDialog:playNumAni(rkey, rnum)
    local numPos
    if rkey == "p7" then
        numPos = ccp(G_SW * 0.5,G_SH - 50)
    else
        numPos = ccp(G_SW * 0.5 + 40,G_SH - 20)
    end
    local powerLb = G_addBMLb(self.bgLayer, numPos, "+"..rnum, G_CrazytankPowerFontSrc, 22, {anchorCcp = ccp(0, 0.5), scale = 0.5*0.3, zorder = 9})
    powerLb:setOpacity(0)
    local arr = CCArray:create()
    if rkey == "r1" then
        arr:addObject(CCDelayTime:create(0.1))
    end
    arr:addObject(CCSpawn:createWithTwoActions(CCSpawn:createWithTwoActions(CCScaleTo:create(7/30, 0.5),CCFadeTo:create(7/30, 250)),CCMoveBy:create(7/30, ccp(0,20))))
    arr:addObject(CCMoveBy:create(14/30, ccp(0,-20)))
    arr:addObject(CCDelayTime:create(10/30))
    arr:addObject(CCCallFunc:create(function (...)
        powerLb:stopAllActions()
        powerLb:removeFromParentAndCleanup(true)
        powerLb = nil
    end))
    powerLb:runAction(CCSequence:create(arr))
    
end

function crazytankDialog:doCoinAnim(rnum, rtype, rkey, rposx)
    rposx = (rkey == "p7") and (rposx + math.random(5, 25)) or rposx
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (rkey == "p7") and (25 + ry[math.random(1, #ry)]) or (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_SW * 0.5, G_getPy(self.treasureBoxSp) + 30
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100
    local endPos = ccp(G_SW * 0.5 + 30,G_SH - 25)

    local rpic = "commonPropIcon_crazytank_p2.png"
    local ricon = G_addSp3(self.bgLayer, destPos3, rpic, {anchorCcp = Anchor.MiddleCenter, scale = 0.35, zorder = 6, opacity = 255})
    -- local riconDot = G_addSp3(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPDot.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, zorder = 6, opacity = 255,childNum = -1})
    local riconLine = G_addSp3(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPLine.png", {anchorCcp = ccp(0.5,0.9), scale = 1, zorder = 6, opacity = 0,childNum = -1})
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    riconLine:setBlendFunc(blendFunc)
    -- riconDot:setBlendFunc(blendFunc)

    local lineRotate = -math.deg(math.asin((destPos3.x-endPos.x)/math.sqrt((destPos3.x-endPos.x)*(destPos3.x-endPos.x)+(destPos3.y-endPos.y)*(destPos3.y-endPos.y))))
    riconLine:setRotation(lineRotate)
    riconLine:setScaleY(0)
    local arr = CCArray:create()
    local ccDelay = CCDelayTime:create(math.random() * 0.4 + 0.1)
    arr:addObject(ccDelay)
    arr:addObject(CCCallFunc:create(function (...)
        riconLine:setOpacity(150)
    end))
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(15/30, endPos)))

    arr:addObject(CCFadeOut:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        local px, py = G_getPx(ricon), G_getPy(ricon)
        ricon:stopAllActions()
        ricon:removeFromParentAndCleanup(true)
        ricon = nil
    end))
    ricon:runAction(CCSequence:create(arr))

    local arr1 = CCArray:create()
    arr1:addObject(ccDelay)
    arr1:addObject(CCScaleTo:create(5/30, 1, 0.75))
    arr1:addObject(CCDelayTime:create(5/30))
    arr1:addObject(CCScaleTo:create(5/30, 1, 0))
    riconLine:runAction(CCSequence:create(arr1))

end

function crazytankDialog:doEXPAnim(rnum, rtype, rkey, rposx)
    rposx = (rkey == "p7") and (rposx + math.random(5, 25)) or rposx
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (rkey == "p7") and (25 + ry[math.random(1, #ry)]) or (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_SW * 0.5, G_getPy(self.treasureBoxSp) + 30
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100
    local endPos = ccp(G_SW * 0.5,G_SH - 50)

    local rpic = string.format("commonPropIcon_crazytank_%s.png", rkey)
    local ricon = G_addSp3(self.bgLayer, destPos3, rpic, {anchorCcp = Anchor.MiddleCenter, scale = (rkey == "p7") and 1 or 1, zorder = 6, opacity = 255})
    -- local riconDot = G_addSp3(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPDot.png", {anchorCcp = Anchor.MiddleCenter, scale = 1, zorder = 6, opacity = 255,childNum = -1})
    local riconLine = G_addSp3(ricon, ccp(G_getW(ricon)/2,G_getH(ricon)/2), "crazytank_EXPLine.png", {anchorCcp = ccp(0.5,0.9), scale = 1, zorder = 6, opacity = 0,childNum = -1})
    local arr = CCArray:create()
    local blendFunc=ccBlendFunc:new()
    blendFunc.src=GL_SRC_ALPHA
    blendFunc.dst=GL_ONE
    riconLine:setBlendFunc(blendFunc)
    -- riconDot:setBlendFunc(blendFunc)

    local lineRotate = -math.deg(math.asin((destPos3.x-endPos.x)/math.sqrt((destPos3.x-endPos.x)*(destPos3.x-endPos.x)+(destPos3.y-endPos.y)*(destPos3.y-endPos.y))))
    riconLine:setRotation(lineRotate)
    riconLine:setScaleY(0)
    local arr = CCArray:create()
    local ccDelay = CCDelayTime:create(math.random() * 0.4)
    arr:addObject(ccDelay)
    arr:addObject(CCCallFunc:create(function (...)
        riconLine:setOpacity(150)
    end))
    arr:addObject(CCEaseSineInOut:create(CCMoveTo:create(15/30, endPos)))

    arr:addObject(CCFadeOut:create(0.1))
    arr:addObject(CCCallFunc:create(function (...)
        local px, py = G_getPx(ricon), G_getPy(ricon)
        ricon:stopAllActions()
        ricon:removeFromParentAndCleanup(true)
        ricon = nil
    end))
    ricon:runAction(CCSequence:create(arr))

    local arr1 = CCArray:create()
    arr1:addObject(ccDelay)
    arr1:addObject(CCScaleTo:create(5/30, 1, 0.75))
    arr1:addObject(CCDelayTime:create(5/30))
    arr1:addObject(CCScaleTo:create(5/30, 1, 0))
    riconLine:runAction(CCSequence:create(arr1))
end

function crazytankDialog:doRewardRandomJumpAnim(rnum, rtype, rkey, rposx)
    rposx = (rkey == "p7") and (rposx + math.random(5, 25)) or rposx
    local ry = {5, 10, 15, 20, 25, 30, 35, 40}
    local rposy = (rkey == "p7") and (25 + ry[math.random(1, #ry)]) or (15 + ry[math.random(1, #ry)])
    local startPosX, startPosY = G_SW * 0.5, G_getPy(self.treasureBoxSp) + 73
    local rx1 = 25 + math.random(10, 25)
    local rx2 = math.random(5, 25)
    local destPos1 = ccp(startPosX + rposx, startPosY + rposy)
    local destPos2 = ccp(destPos1.x + ((rposx < 0) and - rx1 or rx1), destPos1.y)
    local destPos3 = ccp(destPos2.x + ((rposx < 0) and - rx2 or rx2), destPos2.y)
    local jumpHeight = math.random() * 120 + 100

    local rpic = string.format("commonPropIcon_crazytank_%s.png", rkey)
    local ricon = G_addSp3(self.bgLayer, ccp(startPosX, startPosY), rpic, {anchorCcp = Anchor.MiddleCenter, scale = 0.5, zorder = 6, opacity = 0})
    local arr = CCArray:create()

    local bezier1 = ccBezierConfig()
    bezier1.controlPoint_1 = ccp(startPosX + (destPos1.x - startPosX) * 0.5, startPosY + jumpHeight)
    bezier1.controlPoint_2 = bezier1.controlPoint_1
    bezier1.endPosition = destPos1

    local bezier2 = ccBezierConfig()
    bezier2.controlPoint_1 = ccp(destPos1.x + (destPos2.x - destPos1.x) * 0.5, destPos1.y + jumpHeight * 0.35)
    bezier2.controlPoint_2 = bezier2.controlPoint_1
    bezier2.endPosition = destPos2

    local bezier3 = ccBezierConfig()
    bezier3.controlPoint_1 = ccp(destPos2.x + (destPos3.x - destPos2.x) * 0.5, destPos2.y + jumpHeight * 0.15)
    bezier3.controlPoint_2 = bezier3.controlPoint_1
    bezier3.endPosition = destPos3

    arr:addObject(CCDelayTime:create(math.random() * 0.4))
    arr:addObject(CCCallFunc:create(function (...)
        ricon:setOpacity(255)
    end))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.4, bezier1)))
    arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.3, bezier2)))
    if math.random(1, 2) == 2 then
        arr:addObject(CCEaseSineInOut:create(CCBezierTo:create(0.2, bezier3)))
    end
    -- arr:addObject(CCCallFunc:create(function(...) --PlayEffect(audioCrazypetCfg.expArrived) end))
    local fdar = {0.15, 0.2, 0.25, 0.3}

    arr:addObject(CCFadeOut:create(fdar[math.random(1, #fdar)]))
    arr:addObject(CCCallFunc:create(function (...)
        local px, py = G_getPx(ricon), G_getPy(ricon)
        ricon:stopAllActions()
        ricon:removeFromParentAndCleanup(true)
        ricon = nil

        -- local numLb = G_addBMLb(self.bgLayer, ccp(px, py), string.format("+%d", rnum), G_GoldFontSrc, 25, {anchorCcp = ccp(0.5, 0.5), scale = 0.5, zorder = 6})
        -- local arr = CCArray:create()
        -- arr:addObject(CCMoveBy:create(0.35, ccp(0, 60)))
        -- arr:addObject(CCFadeOut:create(0.15))
        -- arr:addObject(CCCallFunc:create(function (...)
        --     numLb:removeFromParentAndCleanup(true)
        --     numLb = nil
        -- end))
        -- numLb:runAction(CCSequence:create(arr))
    end))

    ricon:runAction(CCSequence:create(arr))
end

--刷新各个功能红点提示
function crazytankDialog:refreshRedpoints()
    if not self.redpointTb then
        self.redpointTb = {}
    end

    --关卡
    local chatperMax = #self.cfg.levelPvechapter
    local checkpointId, rewarded_chapterId = (self.vo.adventure[1] or 1), (self.vo.adventure[2] or 0)
    if rewarded_chapterId < chatperMax and self.cfg.levelPve[checkpointId] then
        local rpicon = self.redpointTb['checkpoint']
        local chapterId = tonumber(Split(self.cfg.levelPve[checkpointId].level, ",")[1])
        local rewardchapterCfg = self.cfg.levelPvechapter[rewarded_chapterId + 1]
        local rewardchapterId = tonumber(Split(self.cfg.levelPve[rewardchapterCfg.level].level, ",")[1])
        if chapterId > rewardchapterId then
            if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
                rpicon = G_addSp3(self.checkpointBtn, ccp(G_getW(self.checkpointBtn), G_getH(self.checkpointBtn)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                self.redpointTb['checkpoint'] = rpicon
            end
        elseif rpicon and tolua.cast(rpicon, "CCSprite") then
            rpicon:removeFromParentAndCleanup(true)
            rpicon = nil
            self.redpointTb['checkpoint'] = nil
        end
    end

    -- --副本挑战
    -- local fbid, saon = crazytankVoApi:getChallengeData()
    -- local maxfb = #self.cfg.bossPve
    -- local saoid = (fbid > maxfb) and maxfb or (fbid - 1)
    -- if saoid > 0 then
    --     local rpicon = self.redpointTb['challenge']
    --     if saon == 0 then --有可免费扫荡的副本
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.challengeBtn, ccp(G_getW(self.challengeBtn), G_getH(self.challengeBtn)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['challenge'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['challenge'] = nil
    --     end
    -- end

    -- --军衔手册
    -- if crazytankVoApi:isFuncOpen(13) then
    --     local a, b, c, canReward = crazytankVoApi:getCorrData()
    --     local mrrpicon = self.redpointTb['militaryrank']
    --     if canReward then
    --         if (not mrrpicon) or (not tolua.cast(mrrpicon, "CCSprite")) then
    --             mrrpicon = G_addSp3(self.militaryRankBtn, ccp(G_getW(self.militaryRankBtn), G_getH(self.militaryRankBtn)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['militaryrank'] = mrrpicon
    --         end
    --     elseif mrrpicon and tolua.cast(mrrpicon, "CCSprite") then
    --         mrrpicon:removeFromParentAndCleanup(true)
    --         mrrpicon = nil
    --         self.redpointTb['militaryrank'] = nil
    --     end
    -- end
    

    --竞技场
    local arenarpicon = self.redpointTb['arena']
    -- local customArenaRank, customArenaWeekRank, customArenaDayrank = crazytankVoApi:getMyRankInfo(1)
    local advanceArenaRank, advanceArenaWeekRank, advanceArenaDayrank = crazytankVoApi:getMyRankInfo(2)
    local isAdvanceArenaOpen = crazytankVoApi:isAdvanceArenaOpen()
    if (isAdvanceArenaOpen and advanceArenaDayrank > 0) then
        if (not arenarpicon) or (not tolua.cast(arenarpicon, "CCSprite")) then
            arenarpicon = G_addSp3(self.arenaBtn, ccp(G_getW(self.arenaBtn), G_getH(self.arenaBtn)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
            self.redpointTb['arena'] = arenarpicon
        end
    elseif arenarpicon and tolua.cast(arenarpicon, "CCSprite") then
        arenarpicon:removeFromParentAndCleanup(true)
        arenarpicon = nil
        self.redpointTb['arena'] = nil
    end

    -- --关卡战令
    -- local isShow = crazytankVoApi:checkBattlePass1RedPoint()
    -- local rpicon = self.redpointTb['bp1']
    -- if self.bp1Entry and tolua.cast(self.bp1Entry, "CCSprite") then
    --     if isShow == true then
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.bp1Entry, ccp(G_getW(self.bp1Entry)-8, G_getH(self.bp1Entry)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['bp1'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['bp1'] = nil
    --     end
    -- end

    --任务self.taskBtn
    local isShow = crazytankVoApi:checkTaskRedPoint()
    local rpicon = self.redpointTb['task']
    if self.taskBtn and tolua.cast(self.taskBtn, "CCSprite") then
        if isShow == true then
            if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
                rpicon = G_addSp3(self.taskBtn, ccp(G_getW(self.taskBtn), G_getH(self.taskBtn)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                self.redpointTb['task'] = rpicon
            end
        elseif rpicon and tolua.cast(rpicon, "CCSprite") then
            rpicon:removeFromParentAndCleanup(true)
            rpicon = nil
            self.redpointTb['task'] = nil
        end
    end
    -- --任务战令
    -- local isShow = crazytankVoApi:checkBattlePass3RedPoint()
    -- local rpicon = self.redpointTb['bp3']
    -- if self.bp3Entry and tolua.cast(self.bp3Entry, "CCSprite") then
    --     if isShow == true then
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.bp3Entry, ccp(G_getW(self.bp3Entry)-8, G_getH(self.bp3Entry)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['bp3'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['bp3'] = nil
    --     end
    -- end
    -- --7日签到
    -- local isShow = crazytankVoApi:dailyRewardCanReward()
    -- local rpicon = self.redpointTb['dr']
    -- if self.DREntry and tolua.cast(self.DREntry, "CCSprite") then
    --     if isShow == true then
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.DREntry, ccp(G_getW(self.DREntry)-8, G_getH(self.DREntry)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['dr'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['dr'] = nil
    --     end
    -- end
    -- --新人礼包 每天第一次点进去之前显示红点
    -- local isShow = crazytankVoApi:checkNewPlayerGiftRedPoint()
    -- local rpicon = self.redpointTb['newPlayerGiftBtn']
    -- if self.newPlayerGiftBtn and tolua.cast(self.newPlayerGiftBtn, "CCSprite") then
    --     if isShow == true then
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.newPlayerGiftBtn, ccp(G_getW(self.newPlayerGiftBtn)-8, G_getH(self.newPlayerGiftBtn)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['newPlayerGiftBtn'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['newPlayerGiftBtn'] = nil
    --     end
    -- end
    -- --开箱子得军费活动
    -- local isShow = crazytankVoApi:checkJFActiveRedPoint()
    -- local rpicon = self.redpointTb['JFA']
    -- if self.activeJFEntry and tolua.cast(self.activeJFEntry, "CCSprite") then
    --     if isShow == true then
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.activeJFEntry, ccp(G_getW(self.activeJFEntry)-8, G_getH(self.activeJFEntry)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['JFA'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['JFA'] = nil
    --     end
    -- end
    -- --军团
    -- local rpicon = self.redpointTb['alliance']
    -- if crazytankVoApi:isAllianceFuncOpen() and self.allianceBtn and tolua.cast(self.allianceBtn, "CCSprite") then
    --     local isShow = crazytankVoApi:allianceCanReward()
    --     if isShow == true then
    --         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --             rpicon = G_addSp3(self.allianceBtn, ccp(G_getW(self.allianceBtn), G_getH(self.allianceBtn)), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --             self.redpointTb['alliance'] = rpicon
    --         end
    --     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --         rpicon:removeFromParentAndCleanup(true)
    --         rpicon = nil
    --         self.redpointTb['alliance'] = nil
    --     end
    -- end
    -- --通用冲榜
    -- local activityList = activityVoApi:getMultiVersionsActivityListByActiveKey("tycb")
    -- if activityList and next(activityList) then
    --      for k, v in pairs(activityList) do
    --         local ver = Split(v, "_")[2]
    --         if acTycbVoApi and ver then
    --             local vo = acTycbVoApi:getAcVo(ver)
    --             if activityVoApi:isStart(vo) and vo.acCfg then
    --                 local isShow = acTycbVoApi:freeBoxCanReward(ver)
    --                 local rpicon = self.redpointTb['tycb_'..ver]
    --                 if self.tycbEntry and self.tycbEntry[ver] and tolua.cast(self.tycbEntry[ver], "CCSprite") then
    --                     if isShow == true then
    --                         if (not rpicon) or (not tolua.cast(rpicon, "CCSprite")) then
    --                             rpicon = G_addSp3(self.tycbEntry[ver], ccp(G_getW(self.tycbEntry[ver])-8, G_getH(self.tycbEntry[ver])-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --                             self.redpointTb['tycb_'..ver] = rpicon
    --                         end
    --                     elseif rpicon and tolua.cast(rpicon, "CCSprite") then
    --                         rpicon:removeFromParentAndCleanup(true)
    --                         rpicon = nil
    --                         self.redpointTb['tycb_'..ver] = nil
    --                     end
    --                 end
    --             end
    --         end
    --     end
    -- end

    -- if crazytankVoApi:isFuncOpen(19) then
    --     --宠物图鉴
    --     local isHasPetPic = crazytankVoApi:getPetPicRedPointTipType()
    --     local funcBtn = self.otherFuncBtnTb and self.otherFuncBtnTb["f19"] and tolua.cast(self.otherFuncBtnTb["f19"], "CCSprite") or nil
    --     if funcBtn then
    --         local petPicRed = self.redpointTb["petPic"]
    --         if isHasPetPic then
    --             if petPicRed and tolua.cast(petPicRed, "CCSprite") then
    --                 petPicRed:setVisible(true)
    --             else
    --                 petPicRed = G_addSp3(funcBtn,ccp(63,60), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --                 self.redpointTb["petPic"] = petPicRed
    --             end
    --         else
    --             if petPicRed and tolua.cast(petPicRed, "CCSprite") then
    --                 petPicRed:setVisible(false)
    --             end
    --         end
    --         crazytankVoApi:setPetPicRedPointTipSpType(isHasPetPic)
    --     end
    -- end

    -- if crazytankVoApi:isFuncOpen(35) then
    --     local funcAreaAwardEntry = self.funcAreaAwardEntry
    --     if funcAreaAwardEntry and tolua.cast(funcAreaAwardEntry,"CCSprite") then
    --         local isFuncAreaRedTip = crazytankVoApi:isFuncAreaAwardRedTip( )
    --         local FuncAreaRed = self.redpointTb["FuncArea"]
    --         if isFuncAreaRedTip then
    --             if FuncAreaRed and tolua.cast(FuncAreaRed,"CCSprite") then
    --                 FuncAreaRed:setVisible(true)
    --             else
    --                 FuncAreaRed = G_addSp3(funcAreaAwardEntry,ccp(135,35), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --                     self.redpointTb["FuncArea"] = FuncAreaRed
    --             end
    --         else
    --             if FuncAreaRed and tolua.cast(FuncAreaRed,"CCSprite") then
    --                 FuncAreaRed:setVisible(false)
    --             end
    --         end
    --     elseif self.redpointTb["FuncArea"] then
    --         self.redpointTb["FuncArea"] = nil
    --     end
    -- end

    -- --邮件红点
    -- local isMailTip = crazytankVoApi:isMailRedPoint( )
    -- local emailFuncBtn = self.otherFuncBtnTb and self.otherFuncBtnTb["f99"] and tolua.cast(self.otherFuncBtnTb["f99"], "CCSprite") or nil
    -- if emailFuncBtn then
    --     local mailTipSp = self.redpointTb["mailTip"]
    --     if mailTipSp and tolua.cast(mailTipSp, "CCSprite") then
    --         mailTipSp:setVisible(isMailTip)
    --     elseif isMailTip then
    --         mailTipSp = G_addSp3(emailFuncBtn,ccp(G_getW(emailFuncBtn)-8, G_getH(emailFuncBtn)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --         self.redpointTb["mailTip"] = mailTipSp
    --     end
    -- end


    -- if crazytankVoApi:isFuncOpen(12) then
    --     --将领收益redtip
    --     local isHeroMoneyFull = crazytankVoApi:getHeroMoneyFullRedPointTipType()
    --     local isHeroShowGetMountFreeUse = crazytankVoApi:isShowGetMountFreeTip( )
    --     local heroBtn = self.otherFuncBtnTb and self.otherFuncBtnTb["f12"] and tolua.cast(self.otherFuncBtnTb["f12"], "CCSprite") or nil
    --     if heroBtn then
    --         local heroMnyRed = self.redpointTb["hrMny"]
    --         if isHeroMoneyFull or isHeroShowGetMountFreeUse then
    --             if heroMnyRed and tolua.cast(heroMnyRed, "CCSprite") then
    --                 heroMnyRed:setVisible(true)
    --             else
                    
    --                 heroMnyRed = G_addSp3(heroBtn,ccp(63,60), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
    --                 self.redpointTb["hrMny"] = heroMnyRed
    --             end
    --         else
    --             if heroMnyRed and tolua.cast(heroMnyRed, "CCSprite") then
    --                 heroMnyRed:setVisible(false)
    --             end
    --         end
    --         crazytankVoApi:setHeroMnyFullTipType(isHeroMoneyFull)
    --     end
    -- end


    --装备领奖励
    local isNewEquipAwardTip = crazytankVoApi:isTankUnlockTbCheckOne()
    crazytankVoApi:setEquipUnlockTipType(isNewEquipAwardTip)
    if self.redpointTb["eqpNwAwd"] and tolua.cast(self.redpointTb["eqpNwAwd"],"CCSprite") then
        self.redpointTb["eqpNwAwd"]:setVisible(isNewEquipAwardTip)        
    else
        self.redpointTb["eqpNwAwd"] = nil

        if isNewEquipAwardTip then

            if not self.equipTipIcon or not tolua.cast(self.equipTipIcon,"CCSprite") then

                self.equipTipIcon = nil

                for k,v in pairs(self.allEquipTb) do
                    if v.m == 1 and v.n ==1 then
                        if v.icon and tolua.cast(v.icon,"CCSprite") then
                            self.equipTipIcon = v.icon
                            do break end
                        end
                    end
                end
                if self.equipTipIcon and tolua.cast(self.equipTipIcon,"CCSprite") then
                    local eqpNwAwd = G_addSp3(self.equipTipIcon,ccp(63,60), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                    self.redpointTb["eqpNwAwd"] = eqpNwAwd
                end
            end
        end
    end

    --礼包列表
    if crazytankVoApi:isFuncOpen(7) then
        local isGiftTip = crazytankVoApi:isGiftListGetAward(true)
        -- print('isGiftTip--->>>',isGiftTip)
        if self.jjBtn and tolua.cast(self.jjBtn,"CCSprite") then
            if self.redpointTb["gftAwdRedTp"] and tolua.cast(self.redpointTb["gftAwdRedTp"],"CCSprite") then
                self.redpointTb["gftAwdRedTp"]:setVisible(isGiftTip)
            else
                self.redpointTb["gftAwdRedTp"] = nil

                if isGiftTip then
                    local gftAwdRedTp = G_addSp3(self.jjBtn, ccp(G_getW(self.jjBtn)-8, G_getH(self.jjBtn)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                        self.redpointTb["gftAwdRedTp"] = gftAwdRedTp
                end
            end    
        end
    end

    --self.autoBtn 自动开箱 只有一次显示
    local isOlyFrstShoRdPtAtoBoxSetig = crazytankVoApi:getOnLyFirstRedPointType()
    if isOlyFrstShoRdPtAtoBoxSetig and self.autoBtn then
        if self.redpointTb["atoBoxFirstRdPoit"] and tolua.cast(self.redpointTb["atoBoxFirstRdPoit"],"CCSprite") then
            self.redpointTb["atoBoxFirstRdPoit"]:setVisible(true)
        else
            local gftAwdRedTp = G_addSp3(self.autoBtn, ccp(G_getW(self.autoBtn)-8, G_getH(self.autoBtn)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
            self.redpointTb["atoBoxFirstRdPoit"] = gftAwdRedTp
        end
    else
        if self.autoBtn and self.redpointTb["atoBoxFirstRdPoit"] and tolua.cast(self.redpointTb["atoBoxFirstRdPoit"],"CCSprite") then
            self.redpointTb["atoBoxFirstRdPoit"]:removeFromParentAndCleanup(true)
        end
        self.redpointTb["atoBoxFirstRdPoit"] = nil
    end

    --飞艇红点提示
    if crazytankVoApi:isFuncOpen(4) then
        local isAirShipRedPointTip = crazytankVoApi:isAirShipRedPointTip()
        if self.airshipBtn2 and tolua.cast(self.airshipBtn2,"CCSprite") then
            if self.redpointTb["airShipRedTip"] and tolua.cast(self.redpointTb["airShipRedTip"],"CCSprite") then
                self.redpointTb["airShipRedTip"]:setVisible(isAirShipRedPointTip)
            elseif isAirShipRedPointTip then
                local airShipRedPoint = G_addSp3(self.airshipBtn2, ccp(G_getW(self.airshipBtn2)-8, G_getH(self.airshipBtn2)-8), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5)})
                self.redpointTb["airShipRedTip"] = airShipRedPoint
                airShipRedPoint:setTag(5555)
            end
        else
            if self.airshipBtn2 and self.redpointTb["airShipRedTip"] and tolua.cast(self.redpointTb["airShipRedTip"],"CCSprite") then
                self.redpointTb["airShipRedTip"]:removeFromParentAndCleanup(true)
            end
            self.redpointTb["airShipRedTip"] = nil
        end
    end

    -- --挖掘系统红点数据
    -- if crazytankVoApi:isFuncOpen(34) then
    --     local p34max = crazytankMineVoApi:getPickaxeMax()
    --     local p34num = crazytankVoApi:getPropNum("p34")
    --     local btn = self.otherFuncBtnTb and self.otherFuncBtnTb["f34"] and tolua.cast(self.otherFuncBtnTb["f34"], "CCSprite") or nil
    --     if btn then
    --         local flag = false
    --         if p34num >= p34max then
    --             flag = true
    --         else
    --             flag = crazytankMineVoApi:isHasSkillCanStudyOrUpgrade()
    --         end
    --         local redPointSp = self.redpointTb["f34"]
    --         if flag then
    --             if redPointSp and tolua.cast(redPointSp, "CCSprite") then
    --                 redPointSp:setVisible(true)
    --             else
    --                 redPointSp = G_addSp3(btn, ccp(63, 60), "crazytank_redtip.png", {anchorCcp = ccp(0.5, 0.5), noTouch = true})
    --                 self.redpointTb["f34"] = redPointSp
    --             end
    --         else
    --             if redPointSp and tolua.cast(redPointSp, "CCSprite") then
    --                 redPointSp:setVisible(false)
    --             end
    --         end
    --     end
    -- end
end

function crazytankDialog:showArenaFuncList()
    local layerNum = self.layerNum + 1

    self.arenaFuncLayer = CCLayer:create()
    self.arenaFuncLayer:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.arenaFuncLayer:setBSwallowsTouches(true)

    local priority, fontWidth, fontSize = -(layerNum - 1) * 20 - 4, 100, G_getLS(18, 16)

    local funcListBg = G_addScale9Sp2(self.arenaFuncLayer, ccp(640, 310), "crazytank_group_bg2.png", CCRect(18, 18, 2, 2), CCSizeMake(150, 132), {anchorCcp = Anchor.MiddleLeft, priority = -(layerNum - 1) * 20 - 3, zorder = 3})

    local funcListPosY = G_getH(funcListBg)

    --竞技场入口
    local isCustomArenaOpen = crazytankVoApi:isFuncOpen(3)
    local customArenaFuncBg = G_addSp3(funcListBg, ccp(0, 0), "crazytank_arena_itembg.png", {anchorCcp = Anchor.MiddleCenter, isgray = not isCustomArenaOpen})

    G_setP(customArenaFuncBg, ccp(G_getW(funcListBg) * 0.5, funcListPosY - G_getH(customArenaFuncBg) * 0.5))

    G_addScale9Sp2(customArenaFuncBg, getCenterPoint(customArenaFuncBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(customArenaFuncBg), G_getH(customArenaFuncBg)), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        if not self:checkFuncOpen(3) then
            do return end
        end

        self:closeArenaFuncList()

        crazytankVoApi:sockRequest("arena.get", {page = 1}, function (...)
            if self:isClosed() then
                do return end
            end

            local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
            crazytankArenaSmallDialog:showArenaRankDialog(1, self.layerNum + 1)

        end)

    end, opacity = 0, priority = priority})

    local customArenaIconSp = G_addSp3(customArenaFuncBg, ccp(G_getW(customArenaFuncBg) - 28, G_getH(customArenaFuncBg) * 0.5), "crazytank_arena_icon.png", {anchorCcp = Anchor.MiddleCenter, isgray = not isCustomArenaOpen})

    G_addWrapLb2(customArenaFuncBg, ccp(8, 32), getlocal("crazytank_pvpcustom"), fontSize, fontWidth, {anchorCcp = Anchor.LowerLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, fColor = isCustomArenaOpen and G_ColorWhite or G_ColorGray})

    if isCustomArenaOpen then
        local customArenaCostPropId = "p1"
        local customArenaCostPropNum = crazytankVoApi:getPropNum(customArenaCostPropId)
        local customArenaCostPropNumBg = G_addScale9Sp2(customArenaFuncBg, ccp(8, 16), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(85, 20), {anchorCcp = Anchor.MiddleLeft})
        local customArenaCostPropIconSp = G_addSp3(customArenaCostPropNumBg, ccp(0, 0), "commonPropIcon_crazytank_p4.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.25})
        local customArenaCostPropNumLb = G_addLb(customArenaCostPropNumBg, ccp(0, 0), customArenaCostPropNum, 16, {anchorCcp = Anchor.MiddleLeft})
        G_setP(customArenaCostPropIconSp, ccp(3, G_getH(customArenaCostPropNumBg) * 0.5))
        G_setP(customArenaCostPropNumLb, ccp(G_getPx(customArenaCostPropIconSp) + G_getW(customArenaCostPropIconSp, true) + 5, G_getPy(customArenaCostPropIconSp)))
    end

    funcListPosY = funcListPosY - G_getH(customArenaFuncBg) + 6

    --巅峰竞技场入口
    local isAdvanceArenaOpen = crazytankVoApi:isFuncOpen(15)
    local advanceArenaFuncBg = G_addSp3(funcListBg, ccp(0, 0), "crazytank_advancearena_itembg.png", {anchorCcp = Anchor.MiddleCenter, isgray = not isAdvanceArenaOpen})

    G_setP(advanceArenaFuncBg, ccp(G_getW(funcListBg) * 0.5, funcListPosY - G_getH(advanceArenaFuncBg) * 0.5))

    G_addScale9Sp2(advanceArenaFuncBg, getCenterPoint(advanceArenaFuncBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(advanceArenaFuncBg), G_getH(advanceArenaFuncBg)), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        if not crazytankVoApi:isAdvanceArenaOpen(true) then
            do return end
        end

        self:closeArenaFuncList()

        crazytankVoApi:sockRequest("karena.get", {}, function (...)
            if self:isClosed() then
                do return end
            end

            local crazytankArenaSmallDialog = G_requireLua("game/scene/gamedialog/crazytank/crazytankArenaSmallDialog")
            crazytankArenaSmallDialog:showArenaRankDialog(2, self.layerNum + 1)

        end)

    end, opacity = 0, priority = priority})

    local advanceArenaIconSp = G_addSp3(advanceArenaFuncBg, ccp(G_getW(advanceArenaFuncBg) - 28, G_getH(advanceArenaFuncBg) * 0.5), "crazytank_advancearena_icon.png", {anchorCcp = Anchor.MiddleCenter, isgray = not isAdvanceArenaOpen})

    G_addWrapLb2(advanceArenaFuncBg, ccp(8, 32), getlocal("crazytank_pvpadvance"), fontSize, fontWidth, {anchorCcp = Anchor.LowerLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, fColor = isAdvanceArenaOpen and G_ColorWhite or G_ColorGray})

    if isAdvanceArenaOpen then
        local advanceArenaCostPropId = "p30"
        local advanceArenaCostPropNum = crazytankVoApi:getPropNum(advanceArenaCostPropId)
        local advanceArenaCostPropNumBg = G_addScale9Sp2(advanceArenaFuncBg, ccp(8, 16), "crazytank_kuang5.png", CCRect(4, 4, 2, 2), CCSizeMake(85, 20), {anchorCcp = Anchor.MiddleLeft})
        local advanceArenaCostPropIconSp = G_addSp3(advanceArenaCostPropNumBg, ccp(0, 0), "crazytank_p30.png", {anchorCcp = Anchor.MiddleLeft, scale = 0.25})
        local advanceArenaCostPropNumLb = G_addLb(advanceArenaCostPropNumBg, ccp(0, 0), advanceArenaCostPropNum, 16, {anchorCcp = Anchor.MiddleLeft})
        G_setP(advanceArenaCostPropIconSp, ccp(3, G_getH(advanceArenaCostPropNumBg) * 0.5))
        G_setP(advanceArenaCostPropNumLb, ccp(G_getPx(advanceArenaCostPropIconSp) + G_getW(advanceArenaCostPropIconSp, true) + 5, G_getPy(advanceArenaCostPropIconSp)))
    end
    
    local arrowBg = G_addSp3(funcListBg, ccp(0, 0), "crazytank_group_bg3.png", {anchorCcp = Anchor.MiddleCenter, flipX = true})

    local arrowSp = G_addSp3(arrowBg, ccp(G_getW(arrowBg) - 8, G_getH(arrowBg) * 0.5), "crazytank_arrow.png", {anchorCcp = Anchor.MiddleCenter, flipX = true})

    G_setP(arrowBg, ccp(-G_getW(arrowBg) * 0.5 + 2, G_getH(funcListBg) * 0.5))

    G_addScale9Sp2(self.arenaFuncLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
        self:closeArenaFuncList()

    end, opacity = 255 * 0.6, priority = -(layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.arenaFuncLayer, layerNum)


    local arr = CCArray:create()
    arr:addObject(CCMoveBy:create(0.2, ccp(-150, 0)))
    arr:addObject(CCCallFunc:create(function()
        if crazyTankGuideMgr.isGuiding then
            if crazyTankGuideMgr.curStep == 177 then
                crazyTankGuideMgr:setGuideStepField(178, customArenaFuncBg)
                crazyTankGuideMgr:toNextStep()
            elseif crazyTankGuideMgr.curStep == 226 or crazyTankGuideMgr.curStep == 227 then
                crazyTankGuideMgr:setGuideStepField(228, customArenaFuncBg) 
                crazyTankGuideMgr:showGuide(228)  
            end
        end
    end))
    funcListBg:runAction(CCSequence:create(arr))
end

function crazytankDialog:closeArenaFuncList()
    if self.arenaFuncLayer and tolua.cast(self.arenaFuncLayer, "CCLayer") then
        self.arenaFuncLayer:removeFromParentAndCleanup(true)
        self.arenaFuncLayer = nil
    end
end

function crazytankDialog:showFubenFuncList()
    local layerNum = self.layerNum + 1

    self.fubenFuncLayer = CCLayer:create()
    self.fubenFuncLayer:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.fubenFuncLayer:setBSwallowsTouches(true)

    local priority, fontWidth, fontSize = -(layerNum - 1) * 20 - 4, 100, G_getLS(18, 16)

    local funcListBg = G_addScale9Sp2(self.fubenFuncLayer, ccp(640, 310), "crazytank_group_bg2.png", CCRect(18, 18, 2, 2), CCSizeMake(150, 132), {anchorCcp = Anchor.MiddleLeft, priority = -(layerNum - 1) * 20 - 3, zorder = 3})

    local funcListPosY = G_getH(funcListBg)

    --演武入口            
    local isTowerOpen = crazytankVoApi:isFuncOpen(20)
    local towerFuncBg = G_addSp3(funcListBg, ccp(0, 0), "crazytank_tower_itembg.png", {anchorCcp = Anchor.MiddleCenter, isgray = not isTowerOpen, flipX = true})

    G_setP(towerFuncBg, ccp(G_getW(funcListBg) * 0.5, funcListPosY - G_getH(towerFuncBg) * 0.5))

    G_addScale9Sp2(towerFuncBg, getCenterPoint(towerFuncBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(towerFuncBg), G_getH(towerFuncBg)), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)
       
        if not self:checkFuncOpen(20) then
            do return end
        end

        self:closeFubenFuncList()

        crazytankVoApi:openTowerDialog(self.layerNum + 1)

    end, opacity = 0, priority = priority})

    local towerIconSp = G_addSp3(towerFuncBg, ccp(G_getW(towerFuncBg) - 28, G_getH(towerFuncBg) * 0.5), "crazytank_practise_icon.png", {anchorCcp = Anchor.MiddleCenter, isgray = not isTowerOpen})

    G_addWrapLb2(towerFuncBg, ccp(8, 32), getlocal("crazytank_practise"), fontSize, fontWidth, {anchorCcp = Anchor.LowerLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, fColor = isTowerOpen and G_ColorWhite or G_ColorGray})


    funcListPosY = funcListPosY - G_getH(towerFuncBg) + 6

    --战役入口
    local allianceBossOpen = crazytankVoApi:isFuncOpen(27)
    local allianceBossOpenFuncBg = G_addSp3(funcListBg, ccp(0, 0), "crazytank_armyboss_itembg.png", {anchorCcp = Anchor.MiddleCenter, isgray = not allianceBossOpen, flipX = true})

    G_setP(allianceBossOpenFuncBg, ccp(G_getW(funcListBg) * 0.5, funcListPosY - G_getH(allianceBossOpenFuncBg) * 0.5))

    G_addScale9Sp2(allianceBossOpenFuncBg, getCenterPoint(allianceBossOpenFuncBg), "BlackBg.png", CCRect(2, 2, 2, 2), CCSizeMake(G_getW(allianceBossOpenFuncBg), G_getH(allianceBossOpenFuncBg)), {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        if not self:checkFuncOpen(27) then
            do return end
        end

        self:closeFubenFuncList()

        crazytankVoApi:enterChallengeBossSD(self.layerNum + 1)

    end, opacity = 0, priority = priority})

    local allianceBossIconSp = G_addSp3(allianceBossOpenFuncBg, ccp(G_getW(allianceBossOpenFuncBg) - 28, G_getH(allianceBossOpenFuncBg) * 0.5), "crazytank_armyboss_icon.png", {anchorCcp = Anchor.MiddleCenter, isgray = not allianceBossOpen})

    G_addWrapLb2(allianceBossOpenFuncBg, ccp(8, 32), getlocal("crazytank_allyboss"), fontSize, fontWidth, {anchorCcp = Anchor.LowerLeft, hAlignment = kCCTextAlignmentLeft, vAlignment = kCCVerticalTextAlignmentBottom, fColor = allianceBossOpen and G_ColorWhite or G_ColorGray})

    
    local arrowBg = G_addSp3(funcListBg, ccp(0, 0), "crazytank_group_bg3.png", {anchorCcp = Anchor.MiddleCenter, flipX = true})

    local arrowSp = G_addSp3(arrowBg, ccp(G_getW(arrowBg) - 8, G_getH(arrowBg) * 0.5), "crazytank_arrow.png", {anchorCcp = Anchor.MiddleCenter, flipX = true})

    G_setP(arrowBg, ccp(-G_getW(arrowBg) * 0.5 + 2, G_getH(funcListBg) * 0.5))

    G_addScale9Sp2(self.fubenFuncLayer, Screen.center, "BlackBg.png", CCRect(2, 2, 2, 2), Screen.size, {anchorCcp = Anchor.MiddleCenter, clickWait=true, callFun = function (...)

        self:closeFubenFuncList()

    end, opacity = 255 * 0.6, priority = -(layerNum - 1) * 20 - 1})

    sceneGame:addChild(self.fubenFuncLayer, layerNum)


    local arr = CCArray:create()
    arr:addObject(CCMoveBy:create(0.2, ccp(-150, 0)))
    arr:addObject(CCCallFunc:create(function()
        
        if crazyTankGuideMgr.isGuiding and  crazyTankGuideMgr.curStep == 199 then
            crazyTankGuideMgr:setGuideStepField(281, towerFuncBg)
            crazyTankGuideMgr:toNextStep()
        end
        if crazyTankGuideMgr.isGuiding and  crazyTankGuideMgr.curStep == 270 then
            crazyTankGuideMgr:setGuideStepField(282, allianceBossOpenFuncBg)
            crazyTankGuideMgr:toNextStep()
        end
    end))
    funcListBg:runAction(CCSequence:create(arr))
end

function crazytankDialog:closeFubenFuncList()
    if self.fubenFuncLayer and tolua.cast(self.fubenFuncLayer, "CCLayer") then
        self.fubenFuncLayer:removeFromParentAndCleanup(true)
        self.fubenFuncLayer = nil
    end
end

--autoDelayTime:自动开宝箱延时时间
function crazytankDialog:refresh(autoDelayTime)
    if self.hasInit then    
        self:refreshTopView()
        self:initTaskView()
        self:refreshTreasureBoxView()
        self:refreshBaseAttributesView()
        self:initButtonListView()
        self:refreshOtherFunctions()
        
        --自动开箱恢复动画
        if autoDelayTime and crazytankVoApi:isAutoLottery() and self.treasureBoxSp then
            self.treasureBoxSp:stopAllActions()
            self:initTreasureBoxView()
            local arr=CCArray:create()
            arr:addObject(CCDelayTime:create(autoDelayTime))
            arr:addObject(CCCallFunc:create(function()
                self:doTreasureBoxLottery()
            end))
            self.treasureBoxSp:runAction(CCSequence:create(arr))
        end
    end
end

function crazytankDialog:dispose()
    if not self.bgLayer then
        do return end
    end
    self.bgLayer:stopAllActions()
    self:closeLotteryEquipCompareDetailView()
    self:closeTreasureBoxOpenAnin(true)
    crazytankVoApi:closeAllShowedDialog()


    G_rp("boatImage/pressedPkg/newBattleImage", 1)   --战斗死亡动画
	G_rp("boatImage/pressedPkg/newBattleImage2", 1)   --战斗死亡动画
	G_rp("boatImage/pressedPkg/newBattleImage3", 1)   --战斗死亡动画
	
	G_rp("public/crazytank/guildImages",1)
	-- G_rp("public/crazytank/crazytank_mount_icon_de",1)	

	G_rp("boatImage/pressedPkg/newBoat/boat74Image",1)
	G_rp("boatImage/pressedPkg/newBoat/boat75Image",1)
	G_rp("boatImage/pressedPkg/newBoat/boat78Image",1)
	G_rp("boatImage/pressedPkg/newBoat/boat79Image",1)
	G_rp("boatImage/pressedPkg/newBoat/boat80Image",1)
	G_rp("boatImage/pressedPkg/newBoat/boat81Image",1)
	G_rp("boatImage/pressedPkg/newBoat/boat82Image",1)

	G_rp("public/crazytank/crazytank_newUI")
	-- G_rp("public/crazytank/youhuaUI") 
    G_rp("public/crazytank/crazytank_loadingUI") 
	G_rp("public/crazytank/crazytank_equipimgs")
	G_rp("public/crazytank/crazytank_equipimgs2")
	G_rp("public/crazytank/crazytank_equipimgs3")

	G_rp("public/crazytank/acOpenBox")          --新增图片  
	G_rp("public/crazytank/acOpenBoxEffect")    --新增图片  
	G_rp("public/crazytank/acOpenBoxEffect1")   --新增图片  
    G_rp("public/crazytank/acOpenBoxImage")     --新增图片  



    -- G_rp("public/crazytank/crazywk_study")
    G_rp("public/crazytank/crazytank_imgs")
    G_rp("public/crazytank/crazytank_imgs2")
    -- if G_isApplyVersion() then
    --     G_rp("public/crazytank/hxtextures/crazytank_newUIimgs1", 1)
    --     G_rp("public/crazytank/hxtextures/crazytank_imgs3", 1)
    -- else
        G_rp("public/crazytank/crazytank_newUIimgs1")
        G_rp("public/crazytank/crazytank_imgs3")    
    -- end
    
    -- G_rp("public/crazytank/crazytank_tankicons")
    -- G_rp("public/crazytank/crazy_head", 1)
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/ac_openBox_main_banner.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazytank_bottom.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/crazytank/crazytank_bottom2.png")

    if G_isGermony() == true then
        G_rp("public/crazytank/crazypet_qualityImgs_DE")
    else
        G_rp("public/crazytank/crazypet_qualityImgs")
    end

    eventDispatcher:removeEventListener("crazytank.dialog.refresh", self.refreshListener)
    self.refreshListener = nil

    eventDispatcher:removeEventListener("chatmsg.update", self.chatMsgUpdateListener)
    self.chatMsgUpdateListener = nil

    eventDispatcher:removeEventListener("equip.refresh", self.equipRefreshListener)
    self.equipRefreshListener = nil

    eventDispatcher:removeEventListener("crazytank.guide.step", self.guideLis)
    self.guideLis = nil

    eventDispatcher:removeEventListener("crazytank.checkpoint.guide.task", self.guideClickTaskLis)
    self.guideClickTaskLis = nil

    if self.userPayListener then
        eventDispatcher:removeEventListener("user.pay.push", self.userPayListener)
    end
    self.userPayListener = nil

    eventDispatcher:removeEventListener("overADay", self.overDayEventListener)
    self.overDayEventListener = nil

    self.robotArmSp1 = nil
    self.robotArmSp2 = nil
    self.robotArmLightningSpTb = nil
    self.robotArmSmokeSpTb = nil
    self.boxOpenGlow = nil
    self.isChatMsgUpdate = false
    self.redpointTb = {}
    self.requestArr = {}

    self.baseAttributesLbTb = nil
    self.vo                 = nil
    self.useindex           = nil
    self.oldOpenTypeTb      = nil
    self.v_taskpanel        = nil

    crazytankVoApi.isInCrazytankGame = false

    crazytankVoApi:setTreasureBoxOpeningStatus(false)
    
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

    self.bgLayer = nil

    self.hasInit = false

    self.autoBtn = nil

    self.wk_responsed = nil
    
end

function crazytankDialog:getTreasureBoxGuideSp()
    return tolua.cast(self.treasureBoxSp:getChildByTag(100), "CCSprite")
end

function crazytankDialog:playChilunAutoAnim()
    self.gearwheelSp1:runAction(CCRepeatForever:create(CCRotateBy:create(3, -360)))
    self.gearwheelSp2:runAction(CCRepeatForever:create(CCRotateBy:create(3, 360)))
end

function crazytankDialog:removeChilunAutoAnim()
    self.gearwheelSp1:stopAllActions()
    self.gearwheelSp2:stopAllActions()
end

function crazytankDialog:playTreasureBoxStaticAnim()
    
end

function crazytankDialog:removeTreasureBoxStaticAnim()
    
end

function crazytankDialog:isClosed()
    if self.bgLayer == nil or tolua.cast(self.bgLayer, "CCLayer") == nil then
        return true
    end
    return false
end

function crazytankDialog:getGuideEquip()
    for m = 1, 4 do
        for n = 1, 3 do
            local eindex = (m - 1) * 3 + n
            local ep = string.format("e%d", eindex)
            if self.vo.used[ep] and next(self.vo.used[ep]) then --有装备
                local epSp = self.equipGridLayer:getChildByTag(eindex)
                if epSp then
                    return tolua.cast(epSp, "CCSprite")
                end
            end
        end
    end
end



return crazytankDialog
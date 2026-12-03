--[[
    历练对决主界面
]]

acLldjMainDialog = commonDialog:new()

function acLldjMainDialog:new()
    local nc = {
    }
    setmetatable(nc, self)
    self.__index = self
    
    return nc
end

function acLldjMainDialog:dispose()
    if self.refreshPageLis then
        eventDispatcher:removeEventListener("lldj.main.refresh", self.refreshPageLis)
        self.refreshPageLis = nil
    end
    if self.overDayLis then
        eventDispatcher:removeEventListener("changeThemeDay", self.overDayLis)
        self.overDayLis = nil
    end
    
    -- G_rp("public/lldj/lldj")
    -- G_rp("public/lldj/lldj2")
    G_rp("public/lldj/lldj3")
    G_rp("public/lldj/lldj4")
    G_rp("public/lldj/lldj5")
    G_rp("public/lldj/lldjEff")
    G_rp("public/lldj/lldjEff2")

    -- G_rp("public/lldj/lldj_fire")

    -- G_rp("public/lldj/lldj_theme_guang")
    -- G_rp("public/lldj/lldj_theme_baodian")

    G_rp("public/lldj/lldj_smoke")
    -- G_rp("public/lldj/lldj_war")
    -- G_rp("public/lldj/lldj_war")  
end

function acLldjMainDialog:initTableView()
    self.panelLineBg:setVisible(false)

    self.timeLimitFlag = acLldjVoApi:getVo():isRankOpen()
    self.overDayGet = os.date("%d", base.serverTime) --因为跨天消息不发送了，太傻比了不知道因为啥
    
    -- G_ap("public/lldj/lldj")
    -- G_ap("public/lldj/lldj2")
    G_ap("public/lldj/lldj3")
    G_ap("public/lldj/lldj4")
    G_ap("public/lldj/lldj5")
    G_ap("public/lldj/lldjEff")
    G_ap("public/lldj/lldjEff2")

    -- G_ap("public/lldj/lldj_fire")

    -- G_ap("public/lldj/lldj_theme_guang")
    -- G_ap("public/lldj/lldj_theme_baodian")

    G_ap("public/lldj/lldj_smoke", 1, true)
    -- G_ap("public/lldj/lldj_war")
    -- G_ap("public/lldj/lldj_war")

    --刷新页面
    self.refreshPageLis = handler(self, self.initMain)
    eventDispatcher:addEventListener("lldj.main.refresh", self.refreshPageLis)
    self.overDayLis = function(event, data )
        acLldjVoApi:getInfo(function()
            if event and "kuatian" == event then 
                if not acLldjVoApi:getVo():isLastTime() then 
                    self:matching(function()
                        eventDispatcher:dispatchEvent("lldj.JjcChallenge.refresh", nil) --匹配页面
                    end)
                end
            else
                eventDispatcher:dispatchEvent("lldj.JjcChallenge.refresh", nil) --匹配页面
            end
            -- self.refreshPageLis()
            --刷新界面
            eventDispatcher:dispatchEvent("lldj.task.refresh", nil) --任务页面
            eventDispatcher:dispatchEvent("lldj.shop.refresh", nil) --兑换商店页面
            eventDispatcher:dispatchEvent("lldj.super.refresh", nil) --特惠礼包
        end)
    end
    eventDispatcher:addEventListener("changeThemeDay", self.overDayLis)

    -- 特效
    -- G_addOneEff(self.bgLayer, ccp(0, 150), 10, "lldj_eff_main_a", {delay = 0.1, anchorCcp=ccp(0,0), scale = 2, childNum=1})

    self:initMain()
end

function acLldjMainDialog:initMain()
    if self.panel and not tolua.isnull(self.panel) then
        self.panel:removeFromParentAndCleanup(true)
    end
    self.panel = CCNode:create()
    self.panel:setAnchorPoint(ccp(0.5, 0))
    self.panel:setContentSize(CCSizeMake(G_SW,G_SH))
    self.panel:setPosition( self.bgSize.width * 0.5, 0 )
    self.bgLayer:addChild(self.panel)
    
    local themeInfo = acLldjVoApi:getCurrentTheme()
    local selectThemeIdx = themeInfo.selectThemeIdx
    local themePic = themeInfo.pic

    local posY = G_SH - 80

    posY = posY - 15
    --倒计时
    local timeBg = G_addScale9Sp(self.panel, ccp( G_SW * 0.5, posY ), "BlackAlphaBg.png", CCRect(9, 6, 2, 2), CCSizeMake(300, 30), {anchorCcp=ccp(0.5, 1)} )
    self.leftTime = G_addLb(timeBg, ccp( G_getW(timeBg) * 0.5, G_getH(timeBg) * 0.5), "", G_getLS(20, 16), {anchorCcp = ccp(0.5, 0.5)})
    self:refreshTime()

    --背景图
    G_addSp_noPlist(self.panel, "public/lldj/lldj_jjc_bg.jpg",ccp(0, posY),{anchorCcp = ccp(0, 1), childNum=0})
    local bkgSp=G_addSp_noPlist(self.panel, "public/lldj/lldj_main_bg.jpg",ccp(0, posY),{anchorCcp = ccp(0, 1), childNum=0})

    --选择主题
    local function openSelect()
        if selectThemeIdx == -1 then 
            acLldjVoApi:openSelectDialog(self.layerNum + 1, themeInfo.lun)
        end
    end

    --提示
    local function showRuleInfo()
        local boatLv=math.ceil(acLldjVoApi:getCfg().troopLevel)
        local boatLvStr=getlocal("alienArms_shipColor"..boatLv)
        G_showInfoTips(self.layerNum, 8, "lldj_main_i_", {{}, {}, {}, {boatLvStr}})
    end
    local tipBtn=G_addBtn(self.panel, self.layerNum, ccp(G_SW  - 15, posY-15), "", "new_info_btn.png", "new_info_btn.png", showRuleInfo, {anchorCcp=ccp(1,0.5)})

    local lbW=100
    --商城
    local function openShop()
        -- local preViewList = acLldjVoApi:getVo():getMainPreReward(1)
        -- G_dayin(preViewList)
        -- acLldjVoApi:openShowSelectReward(self.layerNum+1, preViewList)
        acLldjVoApi:openMainShop( self.layerNum + 1)
    end
    local shopBtn, shopMenu = G_createBotton(self.panel,ccp( G_SW - 50,posY - 80),nil,"acLldj_main_btn_shop.png","acLldj_main_btn_shop.png","acLldj_main_btn_shop.png",openShop, 
            0.9, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 1))
    -- 兑换商店文字
    local shopLb = G_addWrapLb(shopBtn, ccp( G_getW(shopBtn, true) * 0.5, 0), getlocal("activity_hljb_tabTwoTitle"),
                    G_getLS(18, 15), lbW, {lbType = "center",  anchorCcp = ccp(0.5, 1)} )
    shopLb:setScale(1/0.9)
    --排行榜
    local function openRank()
        if not acLldjVoApi:getVo():isRankOpen() then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_chal_time_limit"), 28)
            return
        end
        acLldjVoApi:openJjcRankDialog( self.layerNum + 1)
    end
    local rankBtn, rankMenu = G_createBotton(self.panel,ccp( G_SW - 50,G_getPy(shopMenu) - G_getH(shopBtn) - 50),nil,"acLldj_main_btn_rank.png","acLldj_main_btn_rank.png","acLldj_main_btn_rank.png",openRank, 
            1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 1))
    local scaleBtn = G_getW(shopBtn, true) / G_getW(rankBtn)
    rankBtn:setScale(scaleBtn)
    -- 排行榜文字
    local rankLb = G_addWrapLb(rankBtn, ccp( G_getW(rankBtn) * 0.5, 0), getlocal("mainRank"),
                        G_getLS(18, 15), lbW, {lbType = "center",  anchorCcp = ccp(0.5, 1)} )
    rankLb:setScale(1/scaleBtn)

    --特惠礼包
    local function openSuperGift()
        if selectThemeIdx == -1 then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_main_themeTips"), 28)
            openSelect() --打开选择主题界面
            return --飘字 
        end

        if acLldjVoApi:getVo():superIsClose() then --任务结束
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_super_end"), 28)
            return 
        end

        if not acLldjVoApi:getVo():isRankOpen() then --结算
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_chal_time_limit"), 28)
            return
        end              
        acLldjVoApi:openSuperGiftDialog(self.layerNum + 1)
    end
    local superBtn, superMenu = G_createBotton(self.panel,ccp(50,posY - 80), nil,"acLldj_main_btn_gift.png","acLldj_main_btn_gift.png","acLldj_main_btn_gift.png",openSuperGift, 1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 1))
    local scaleBtn = G_getW(shopBtn, true) / G_getW(superBtn)
    superBtn:setScale(scaleBtn)
    if acLldjVoApi:getVo():superIsClose() then 
        local graySp = GraySprite:createWithSpriteFrameName("acLldj_main_btn_gift.png")
        graySp:setPosition(getCenterPoint(superBtn))
        superBtn:addChild(graySp)
    end

    -- 特惠礼包
    local superLb = G_addWrapLb(superBtn, ccp( G_getW(superBtn) * 0.5, 0), getlocal("lldj_task_quick"),
                        G_getLS(18, 15), lbW, {lbType = "center",  anchorCcp = ccp(0.5, 1)} )
    superLb:setScale(1/scaleBtn)

    --奖励预览
    local function openJlyl()
        -- local preViewList = acLldjVoApi:getVo():getMainPreReward(selectThemeIdx)
        acLldjVoApi:openMainRewardPreview(self.layerNum + 1)
    end
    local jlylBtn = G_createBotton(self.panel,ccp(50,G_getPy(rankMenu) -10 ), nil,"acLldj_main_btn_reward.png","acLldj_main_btn_reward.png","acLldj_main_btn_reward.png",openJlyl, 1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 1))
    local scaleBtn = G_getW(shopBtn, true) / G_getW(jlylBtn)
    jlylBtn:setScale(scaleBtn)
    -- 奖励预览文字
    local jlylLb = G_addWrapLb(jlylBtn, ccp( G_getW(jlylBtn) * 0.5, 0), getlocal("activity_dlbz_ver4_see"),
                        G_getLS(18, 15), lbW, {lbType = "center",  anchorCcp = ccp(0.5, 1)} )
    jlylLb:setScale(1/scaleBtn)

    local themeIconPos = ccp( G_SW * 0.5, G_SH - 240 - 150)

    if selectThemeIdx ~= -1 then --选择主题了
        local themeSp = nil
        local themeLb = nil

        themeSp = G_addSp(self.panel,themeIconPos, themePic, {anchorCcp=ccp(0.5, 0.5), childNum=6})
        local ret = acLldjVoApi:getVo():getThemeById(selectThemeIdx)
        local themeKey = ret.nameKey
        themeLb = G_addLb(themeSp, ccp( G_getW(themeSp) * 0.5, 22), getlocal(themeKey), G_getLS(20, 16),
                    {boldFlag = true, anchorCcp = ccp(0.5, 0), childNum=4})
        
        -- 主题特效
        local cpos=ccp(G_getW(bkgSp)*0.5, posY-G_getH(bkgSp)*0.5-10)
        local ssSp=G_addSp(self.panel,cpos, "lldj_eff_main_c1.png", {anchorCcp=ccp(0.5, 0.5), childNum=19})
        

        local function dcallFun1()
            G_addOneEff(self.panel, cpos, 10, "lldj_eff_main_b", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=20, blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true})
        end
        E_dealyFun(bkgSp, 0.5, dcallFun1)

        local function dcallFun2()
            ssSp:removeFromParentAndCleanup(true)
            ssSp=nil
            G_addOneEff(self.panel, cpos, 4, "lldj_eff_main_c", {delay = 0.1, anchorCcp=ccp(0.5, 0.5), childNum=19, isblend=false, isOne=true})
        end
        E_dealyFun(bkgSp, 1.1, dcallFun2)

        -- if G_checkIsSameNumber(ret.themeKey, 3) or G_checkIsSameNumber(ret.themeKey, 4) then
        --     acLldjVoApi:addThemeSpEff(themeSp, getCenterPoint(themeSp), ret.themeKey)
        -- end
        
    else 
        -- -- 选择主题
        -- G_createBotton(self.panel,themeIconPos,nil,"lldj_icon_bg.png","lldj_icon_bg.png","lldj_icon_bg.png",openSelect, 
        --         1, -(self.layerNum - 1) * 20 - 5, 10, nil, ccp(0.5, 1))


        themeSp = G_addSp(self.panel,themeIconPos, acLldjVoApi:getVo():getThemeById(1).pic, {anchorCcp=ccp(0.5, 0.5), childNum=6, layerNum=self.layerNum, touchNum=5, callFun=openSelect})
        self.themeSp = themeSp

        --切换下图标
        self.currentPicIndex = 1
        local changePicCall= CCCallFunc:create(function() 
            if self.currentPicIndex == 1 then 
                self.currentPicIndex = 2
            else 
                self.currentPicIndex = 1
            end
            local ret = acLldjVoApi:getVo():getThemeById(self.currentPicIndex)
            local pic = ret.pic

            if self.themeSp and not tolua.isnull(self.themeSp) then 
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(pic)
                if frame then 
                    self.themeSp:setDisplayFrame(frame)
                end
            end
            if self.themeLb and not tolua.isnull(self.themeLb) then 
                local showStr = getlocal(ret.nameKey)
                self.themeLb:setString(showStr)
            end
        end)
        local changeArr = CCArray:create()
        local changeDelay=CCDelayTime:create(3)
        changeArr:addObject(changeDelay)
        changeArr:addObject(changePicCall)
        local action = CCRepeatForever:create(CCSequence:create(changeArr))
        self.themeSp:runAction(action)


        --主题的文字
        local nameKey = acLldjVoApi:getVo():getThemeById(self.currentPicIndex).nameKey
        local showStr = getlocal(nameKey )
        self.themeLb = G_addLb(self.themeSp, ccp( G_getW(self.themeSp) * 0.5, 22), showStr, G_getLS(20, 16),
            {boldFlag = true, anchorCcp = ccp(0.5, 0)})
    end

    --描述文本
    local desBg = G_addSp(self.panel, ccp(0, G_SH-573), "acLldj_main_descBkg.png",{anchorCcp=ccp(0, 1)})
    local mx=G_getW(desBg)*0.5
    local my=G_getH(desBg)
    local desTitle = G_addLb(desBg, ccp(mx,my-8),getlocal("lldj_main_zh") , G_getLS(25, 21),{ bold = true, fColor = ccc3(254,223,70), anchorCcp = ccp(0.5, 1)})
    
    local desLb1 = G_addWrapLb(desBg, ccp(20, my-90), getlocal("lldj_main_des1"), G_getLS(22, 18), 600, {bold = true, lbType = "center", anchorCcp = ccp(0, 0.5)} )
    
    local desBg2 = G_addScale9Sp(desBg, ccp(G_getW(desBg) * 0.5,  G_getH(desBg) + 5), "newUI_bkg6.png",
                CCRect(20, 5, 2, 4), CCSizeMake(424, 60) ,{anchorCcp=ccp(0.5, 0)} )

    if themeInfo.selectThemeIdx > 0 and themeInfo.sysIdTb and next(themeInfo.sysIdTb) then 
        local sysIdTb = themeInfo.sysIdTb
        --生效的系统


        --系统名字
        local sysName = getlocal("lldj_jjc_chall_sys") .. ": "
        if sysIdTb and next(sysIdTb) then
            local totalNum = #sysIdTb
            for kk, sysId in ipairs(sysIdTb) do
                sysName = sysName .. getlocal("lldj_theme_name_" .. sysId )
                if kk ~= totalNum then 
                    sysName = sysName .. ","
                end
            end
        end
        local desY = G_getH(desBg2) - 6
        local sysLb = G_addLb(desBg2, ccp( G_getW(desBg2) * 0.5, desY), sysName, G_getLS(20, 16), { anchorCcp = ccp(0.5, 1)})
        self.sysLb = sysLb
        desY = desY - G_getH(sysLb) - 2
        --生效倒计时
        self.sysLeftTime =  G_addLb(desBg2, ccp( G_getW(desBg2) * 0.5, desY), " ", G_getLS(20, 16), {anchorCcp = ccp(0.5, 1)})
    end

    if acLldjVoApi:getVo():isTaskEnd() then 
        if self.sysLb then 
            self.sysLb:removeFromParentAndCleanup(true)
        end
        self.sysLb = nil
        if self.sysLeftTime then 
            self.sysLeftTime:removeFromParentAndCleanup(true)
        end
        self.sysLeftTime = nil

        --结束提示
        G_addLb(desBg2, ccp( G_getW(desBg2) * 0.5, G_getH(desBg2) * 0.5),
             getlocal("lldj_gameEndTip"), G_getLS(20, 16),
            { fColor = G_ColorRed, anchorCcp = ccp(0.5, 0.5)})
    end

    if selectThemeIdx == -1 then --加个描述
        local desStr = getlocal("lldj_selectThemeTip", {themeInfo.lun})
        G_addLb(desBg2, ccp( G_getW(desBg2) * 0.5, G_getH(desBg2) * 0.5),
             desStr, G_getLS(20, 16),
            { fColor = G_ColorYellow, anchorCcp = ccp(0.5, 0.5)})
    end

    --战
    local fightY = G_getPy(desBg) - G_getH(desBg) - 50
    local fightPic = "acLldj_battleBg.png"
    -- if not G_isChina() then 
    --     fightPic = "lldj_fight_bg.png"
    -- end

    local scale = 1
    if G_getIphoneType() == G_iphone4 then 
        scale = 0.8
        fightY = fightY + 50
    end
    self.selectThemeIdx = selectThemeIdx
    self.openSelect = openSelect
    local fightBtn = G_addSp(self.panel, ccp(G_SW * 0.5, fightY), fightPic,{ scale = scale, childNum = 1, anchorCcp=ccp(0.5, 1),layerNum =self.layerNum, callFun = function()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        self:onClickZhan()


    end})
    -- if G_isChina() then 
        --烟雾
        local smokeSp = G_addSp(fightBtn, ccp(G_getW(fightBtn) * 0.5, G_getH(fightBtn) * 0.5 + 28), "lldj_smoke_0.png",
                        {anchorCcp = ccp(0.5, 0.5)})    
        --战斗的字
        local fightWordSp = G_addSp(fightBtn, ccp( G_getW(fightBtn) * 0.5, G_getH(fightBtn) * 0.5 + 10 ), "acLLdj_main_vs.png",
                        {anchorCcp = ccp(0.5, 0.5)})
    
        --火苗动画 每秒10帧增加模式
        local pzArr=CCArray:create()
        for kk=0, 14, 1 do
            local nameStr="lldj_smoke_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.07)
        local animate=CCAnimate:create(animation)  
        smokeSp:runAction(CCRepeatForever:create(animate)) 
        --动画
        -- local fightSp = G_addSp(fightWordSp, ccp(G_getW(fightWordSp) * 0.5 + 5 , G_getH(fightWordSp) * 0.5 + 30 ), "lldj_war_0.png",
        --                 {anchorCcp = ccp(0.5, 0.5)})
        -- --火苗动画 每秒10帧增加模式
        -- local pzArr=CCArray:create()
        -- for kk=0, 14, 1 do
        --     local nameStr="lldj_war_"..kk..".png"
        --     local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        --     pzArr:addObject(frame)
        -- end
        -- local animation=CCAnimation:createWithSpriteFrames(pzArr)
        -- animation:setDelayPerUnit(0.07)
        -- local animate=CCAnimate:create(animation)  
        -- fightSp:runAction(CCRepeatForever:create(animate))  
    -- else 
    --     --战斗的字
        -- G_addLb(fightBtn, ccp( G_getW(fightBtn) * 0.5, G_getH(fightBtn) * 0.45),
        --      getlocal("lldj_fight"), 40, { anchorCcp = ccp(0.5, 0.5)})
    -- end

    if themeInfo.lun > 0 then 
        --轮的后面加个背景
        local lunSp = G_addSp(fightBtn, ccp( G_getW(fightBtn) * 0.5, -10), 
                "acLldj_newTxtBg.png",{ anchorCcp=ccp(0.5, 0.5)})
        local desStr = getlocal("lldj_zhuti_name_1", {themeInfo.lun})
        G_addLb(lunSp, getCenterPoint(lunSp),
             desStr, G_getLS(24, 20),
            { fColor = G_ColorYellow,  anchorCcp = ccp(0.5, 0.5)})
    end

    --任务
    local function openTask()
        if not G_checkClickEnable() then
            do return end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)  

        
        if acLldjVoApi:getVo():isTaskEnd() then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_djjstip"), 28)
            return 
        end
        
        if selectThemeIdx == -1 then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_main_themeTips"), 28)
            openSelect() --打开选择主题界面
            return --飘字 
        end
        local data = {}
            data.clickZhanCall = handler(self, self.onClickZhan)
        acLldjVoApi:openTaskDialog( self.layerNum + 1, data)
    end
    local taskBtn = G_addBtn(self.panel, self.layerNum, ccp(G_SW * 0.25, 10), getlocal("task"), "newUI_btn4.png", "newUI_btn4.png", openTask, {anchorCcp=ccp(0.5,0)})
    --红点
    if acLldjVoApi:getVo():getHaveRed() then 
        G_addSp(taskBtn, ccp(G_getW(taskBtn)-5, G_getH(taskBtn)-5), "IconTip.png", {anchorCcp=ccp(0.5,0.5), scale=1.2})
    end
    if selectThemeIdx == -1 then
        taskBtn:setEnabled(false)
    end
    --竞技场战报
    local function openJjc()
        if acLldjVoApi:getVo():isTaskEnd() then --任务结束
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_djjstip"), 28)
            return 
        end        
        if selectThemeIdx == -1 then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_main_themeTips"), 28)
            openSelect() --打开选择主题界面
            return --飘字 
        end
        acLldjVoApi:openReportListDialog( self.layerNum + 1)
    end

    local jjcBtn = G_addBtn(self.panel, self.layerNum, ccp(G_SW * 0.75, 10), getlocal("allianceWar_battleReport"), "newUI_btn4.png", "newUI_btn4.png", openJjc, {anchorCcp=ccp(0.5,0)})
    if selectThemeIdx == -1 then
        jjcBtn:setEnabled(false)
    end

end

--点击战的图标
function acLldjMainDialog:onClickZhan()
    if acLldjVoApi:getVo():isTaskEnd() then --任务结束
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            getlocal("lldj_djjstip"), 28) --lldj_djjstip
        return 
    end  
    if not acLldjVoApi:getVo():isRankOpen() then 
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            getlocal("lldj_chal_time_limit"), 28)
        return
    end                
    if self.selectThemeIdx == -1 then 
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            getlocal("lldj_main_themeTips"), 28)
        self.openSelect() --打开选择主题界面
        return --飘字 
    end

    --自己的部队信息 --打开挑战界面 如果没设置部队，先布阵
    local tinfo = acLldjVoApi:getTinfo()
    if tinfo and next(tinfo) then --已经设置部队了请求匹配
        --如有匹配信息直接打开
        local match = acLldjVoApi:getVo():getMatch()
        if next(match) then 
            acLldjVoApi:openJjcChallengeDialog( self.layerNum + 1)
        else 
            acLldjVoApi:matching(function()
                acLldjVoApi:openJjcChallengeDialog( self.layerNum + 1)
            end)
        end
        return 1      
    else --没有设置部队 打开布阵界面
        if not acLldjVoApi:getVo():isRankOpen() then 
            smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
                getlocal("lldj_chal_time_limit"), 28)
            return
        end        
        acLldjVoApi:openSetTroopsDialog(self.layerNum + 1, 1)
    end
end

function acLldjMainDialog:refreshTime()
    if self.leftTime and not tolua.isnull(self.leftTime) then
        local timeStr = acLldjVoApi:getLeftTime()
        self.leftTime:setString(timeStr)
    end 

    --系统剩余生效时间
    local sysTimeStr, isEnd = acLldjVoApi:getSysLeftTime()
    if self.sysLeftTime and not tolua.isnull(self.sysLeftTime) then
        self.sysLeftTime:setString(sysTimeStr)
    end
    local newOverDayGet = os.date("%d", base.serverTime)
    -- print("newOverDayGet ==== >" .. newOverDayGet )
    -- print("self.overDayGet ==== >" .. self.overDayGet )
    -- print("base.serverTime ==== >" .. base.serverTime )
    -- print("sysTimeStr ==== >" .. sysTimeStr )
    if self.overDayGet ~= newOverDayGet then --需要去请求数据
        self.overDayGet = newOverDayGet
        --延迟2秒
        local callFuncS = CCCallFunc:create(function()
            self.overDayLis("kuatian")
        end)
        local delayAction = CCDelayTime:create(2)
        local seq = CCSequence:createWithTwoActions(delayAction, callFuncS)
        self.panelLineBg:runAction(seq)        
    end

    if self.timeLimitFlag and not acLldjVoApi:getVo():isRankOpen() then 
        --进来时候没到限制时间，然后界面中进入到限制时间，关闭相关页面
        smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
            getlocal("lldj_chal_time_limit"), 28)
        self.timeLimitFlag = acLldjVoApi:getVo():isRankOpen()
        eventDispatcher:dispatchEvent("lldj.page.close")
    end 
end

function acLldjMainDialog:tick() 
    self:refreshTime()

end

--匹配 
function acLldjMainDialog:matching( callback ) 
    local tinfo = acLldjVoApi:getTinfo()
    if tinfo and next(tinfo) then --已经设置部队了请求匹配
        acLldjVoApi:matching(function()
            if callback and type(callback) == "function" then 
                callback()
            end
        end)       
    end
end

return acLldjMainDialog
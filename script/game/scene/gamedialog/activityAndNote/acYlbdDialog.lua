-- 银龙部队
acYlbdDialog=commonDialog:new()

function acYlbdDialog:new(callback)
    local nc={
    }

    nc.callback=callback

    -- 刷新小怪相关
    nc.needRefreshOtherBoss = false -- 是不是需要刷新别人的小怪
    nc.shareList = {} -- 被分享的小怪列表
    nc.nearTS = 99999999999999 -- 小怪逃跑需要用到的最近的时间点，判断刷新用

    nc.botBgY = G_SH-(G_SH-380)

    setmetatable(nc,self)
    self.__index=self
    G_ap("public/acYlbd/acYlbdImages")
    G_ap("public/acYlbd/acYlbdEff")

    require "luascript/script/game/scene/gamedialog/Boss/BossBattleSceneNew"

    return nc
end


function acYlbdDialog:dispose()
    if self.resetListener then
        eventDispatcher:removeEventListener("acYlbd.callBoss",self.resetListener)
        self.resetListener = nil
    end
    if self.refreshInvite then
        eventDispatcher:removeEventListener("acYlbd.bossInvite",self.refreshInvite)
        self.refreshInvite = nil
    end
    if self.refreshUIListener then
        eventDispatcher:removeEventListener("acYlbd.attackBoss",self.refreshUIListener)
        self.refreshUIListener = nil
    end
    if self.refreshUIListener2 then
        eventDispatcher:removeEventListener("acYlbd.monsterDie",self.refreshUIListener2)
        self.refreshUIListener = nil
    end

    G_rj("public/acYlbd/ac_ylbd_mainBg1_v"..self.appear..".jpg")
    G_rj("public/acYlbd/ac_ylbd_mainBg2_v"..self.appear..".jpg")
    G_rj("public/ac_newBkg.jpg")
    G_rp("public/acYlbd/acYlbdImages")
    G_rp("public/acYlbd/acYlbdEff")
    -- if self.callback then
    --     self.callback()
    -- end
    -- base.pauseSync = false

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

-- -- 重置进攻次数，刷新状态
-- function acYlbdDialog:resetAttNum()
--     local vo = acYlbdVoApi:getAcVo()
--     if vo and activityVoApi:isStart(vo) == true then
--         vo:reSetAttackNum()
--     end
-- end

function acYlbdDialog:initTableView()
    -- base.pauseSync = true

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.appear = 1
    self:initContent()

    local function onCallBoss()
        local selfAlliance=allianceVoApi:getSelfAlliance()
        if(selfAlliance==nil)then
            do return end
        end

        local function refreshFunc()
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:refreshSearchSch()
                self:refreshRankContent()
            end
        end
        acYlbdVoApi:requestInitData(refreshFunc)
    end
    self.resetListener = onCallBoss
    eventDispatcher:addEventListener("acYlbd.callBoss",self.resetListener)

    -- 收到新的小怪邀请
    local function refreshFunc(event,data)
        if G_checkCanRrefreshAfterRequest(self) == true then
            -- 刷新分享红点状态
            self:refreshRed_share(true)
        end
    end
    self.refreshInvite = refreshFunc
    eventDispatcher:addEventListener("acYlbd.bossInvite",self.refreshInvite)

    -- 首次设置部队后攻打boss界面刷新
    local function refreshUIFunc(event,data)
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshUI()
            self:refreshRankContent()
        end
    end
    self.refreshUIListener = refreshUIFunc
    eventDispatcher:addEventListener("acYlbd.attackBoss",self.refreshUIListener)

    -- 自己的怪被别人打死了
    local function refreshUIFunc2(event,data)
        if G_checkCanRrefreshAfterRequest(self) == true then
            self:refreshUI()
            self:refreshRankContent()
        end
    end
    self.refreshUIListener2 = refreshUIFunc2
    eventDispatcher:addEventListener("acYlbd.monsterDie",self.refreshUIListener2)
end

function acYlbdDialog:refreshRed_share(isShow)
    local showFlag = false
    if isShow ~= nil then
        showFlag = isShow
    else
        showFlag = acYlbdVoApi:checkHasNewMonster()
    end
    if self.redPoint_share then
        self.redPoint_share:setVisible(showFlag)
    end
end

function acYlbdDialog:initContent()
    local vo = acYlbdVoApi:getAcVo()
    if vo and vo.appear then
        self.appear = vo.appear
        self.acCfg = vo.acCfg
    end
    -- self.appear = 2
    self.costProp = acYlbdVoApi:getCostProp() -- 召唤小boss的道具

    -- 大背景
    self.bannerSp1 = G_addSp_noPlist(self.bgLayer, "public/acYlbd/ac_ylbd_mainBg1_v"..self.appear..".jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    self.bannerSp2 = G_addSp_noPlist(self.bgLayer, "public/acYlbd/ac_ylbd_mainBg2_v"..self.appear..".jpg", ccp(G_SW*0.5, G_SH-80), {anchorCcp=ccp(0.5, 1), childNum=0})
    
    -- 时间、i
    local timeBg = G_addScale9Sp(self.bgLayer, ccp(G_SW/2, G_SH-80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, 60), {anchorCcp=ccp(0.5,1), childNum=5, opacity=180})
    local time1 = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80), " ",20,{anchorCcp=ccp(0.5,1), childNum=6})
    time1:setColor(G_ColorYellowPro)
    local timeLabel = G_addLb(self.bgLayer,ccp(time1:getPositionX(), time1:getPositionY()-G_getH(time1)-5),"",20,{anchorCcp=ccp(0.5,1), childNum=6})

    self.acTimeLb1 = time1
    self.acTimeLb2 = timeLabel
    local timeStr1 = getlocal("activity_timeLabel")
    local timeStr2 = activityVoApi:getActivityTimeStr(vo.st,vo.et-86400)
    if vo and acYlbdVoApi:isRewardTime() == true then
        timeStr1 = getlocal("kingBattle_status3")
        timeStr2 = activityVoApi:getActivityTimeStr(vo.et-86400+1, vo.et)
    end
    self.acTimeLb1:setString(timeStr1)
    self.acTimeLb2:setString(timeStr2)
    
    -- G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW - 35, timeLabel:getPositionY()), 8, "ac_ylbd_info",{touchNum=4, childNum=6, paramTb={{}, {}, {1}, {}}})

    local function showInfoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local strTb = {
            getlocal("ac_ylbd_info1"),
            getlocal("ac_ylbd_info2"),
            getlocal("ac_ylbd_info3", {1}),
            getlocal("ac_ylbd_info4"),
            getlocal("ac_ylbd_info5"),
            getlocal("ac_ylbd_info6"),
            getlocal("ac_ylbd_info7"),
            getlocal("ac_ylbd_info8"),
        }
        tipShowSmallDialog:showStrInfo(self.layerNum+1,true,true,nil,getlocal("ladder_help_subtitle_1_2"),strTb,nil,23)
    end
    local infoItem = GetButtonItem("new_info_btn.png","new_info_btn_down.png","new_info_btn_down.png",showInfoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(ccp(G_SW - 35, timeLabel:getPositionY()))

    local btnMenu = CCMenu:createWithItem(infoItem)
    btnMenu:setPosition(0,0)
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
    self.bgLayer:addChild(btnMenu,6)

    -- 描述
    -- local bannerDescLb = G_addWrapLb(self.bgLayer, ccp(G_SW/2, timeLabel:getPositionY()-G_getH(timeLabel)-5), getlocal("acYylm_bannerDesc"..self.appear), G_getLS(20, 16), G_SW-10, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
    -- bannerDescLb:setColor(G_ColorYellowPro)

    -- 成就、搜索部队、分享列表
    self:addBotBtns()

    -- 搜查到的召唤boss展示
    self:refreshSelfBoss()

    -- 自己的boss消失倒计时
    self.selfTimeLb = G_addWrapLb(self.bgLayer, ccp(88, self.botBgY-230), "", G_getLS(20, 16), 300, {anchorCcp=ccp(0.5, 0),lbType="center",childNum=4})
    -- local vo = acYlbdVoApi:getAcVo()
    -- local selfBoss = vo.selfBoss
    -- if selfBoss[3] and selfBoss[3] > base.serverTime and selfBoss[6] and selfBoss[6] > 0 then
    --     local timeStr = GetTimeStrForFleetSlot(selfBoss[3] - base.serverTime)
    --     self.selfTimeLb:setString(timeStr)
    -- end

    -- 已经接受的分享的boss列表
    self:pullOtherBoss()
    -- self.bgLayer:runAction(G_getActionSequence({CCDelayTime:create(2), CCCallFunc:create(refreshBoss)}))
    -- 火星底
    G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(G_SW/2, 0),{anchorCcp=ccp(0.5,0), childNum=0})

    -- 一个展示动画
    self:addMainEff()

    -- 贡献排行展示
    self:refreshRankContent()

    -- boss搜集进度展示
    self:refreshSearchSch()

    -- 侧边的一些按钮
    local btnX = G_SW-34
    local btnBeginY = G_SH - 149
    local function btnTouch(tag, obj)
        if G_checkClickEnable()==false then
		    do
		        return
		    end
	    else
            base.setWaitTime=G_getCurDeviceMillTime()
	    end
    	PlayEffect(audioCfg.mouseClick)

        -- 领奖期
        if tag == 3 and acYlbdVoApi:isRewardTime(true) == true then
            do return end
        end

        if tag == 2 then -- 排行榜
            acYlbdVoApi:showRankDialog(self.layerNum+1, closeCallFunc)
        elseif tag == 3 then -- 设置部队
            acYlbdVoApi:showSetTroops(self.layerNum+1)
        elseif tag == 4 then -- 奖励预览
            acYlbdVoApi:showRewardDialog(self.layerNum+1)
        elseif tag == 1 then -- 攻打记录
            acYlbdVoApi:showAttackLog(self.layerNum+1)
        elseif tag == 5 then -- 贡献点展示
            acYlbdVoApi:showPointSD(self.layerNum+1)
        end
    end
    local bossBtnPicStr = "ac_ylbd_btnBoss.png"
    if self.appear > 1 then
        bossBtnPicStr = "ac_ylbd_btnBoss_v"..(self.appear)..".png"
    end
    local btnShowInfo = {"ac_ylbd_btnLog.png", "ac_ylbd_btnRank.png", "ac_ylbd_btnSet.png", "ac_ylbd_btnReward.png", bossBtnPicStr}
    for i = 1, #btnShowInfo, 1 do -- 1、排行榜 2、部队设置 3、奖励预览 4攻打记录
        local btn = G_addBtn(self.bgLayer, self.layerNum, ccp(btnX, btnBeginY), "", btnShowInfo[i], btnShowInfo[i], btnTouch, {anchorCcp=ccp(0.5, 1),childNum=5, tag=i})
        btnBeginY = btnBeginY - 75
    end
end

-- 贡献排行展示部分
function acYlbdDialog:refreshRankContent()
    if self.nodeRank ~= nil then
		self.nodeRank:removeFromParentAndCleanup(true)
		self.nodeRank = nil
	end
    self.nodeRank = CCNode:create()
	self.nodeRank:setPosition(0,0)
	self.bgLayer:addChild(self.nodeRank, 5)

    local vo = acYlbdVoApi:getAcVo()
    local callBossInfo, escapeTS = acYlbdVoApi:getCallBossInfo()
    local bossExist = false
    if callBossInfo and escapeTS and escapeTS > base.serverTime then
        bossExist = true
    end
    local function showRank()
        if bossExist == true then
            acYlbdVoApi:showBossHurtSD(self.layerNum+1)
        end
    end
    local rankBg = G_addSp(self.nodeRank,ccp(0, G_SH-145),"ac_ylbd_rankBg.png",{anchorCcp=ccp(0, 1),layerNum=self.layerNum,callFun=showRank,touchNum=3,childNum=1})

    local titleStr
    local rankList = {}
    local isCallBoss = false
    local titleY = G_getH(rankBg)-22

    if bossExist == true then -- 召唤boss的伤害排行
        isCallBoss = true
        titleStr = getlocal("ac_cpem_tab3")
        rankList = vo.bossrank or {}

        -- 放大镜
        G_addSp(rankBg,ccp(168, titleY),"ac_ylbd_mirror.png",{anchorCcp=ccp(0,0.5),layerNum=self.layerNum, noTouch=true, childNum=1})
    else
        titleStr = getlocal("ac_ylbd_lb_rankTitle")
        rankList = vo.gRank or {}
    end
    -- 排行标题
    local titleLb = G_addWrapLb(rankBg, ccp(G_getW(rankBg)/2, titleY), titleStr, G_getLS(20, 16), G_getW(rankBg)-10, {anchorCcp=ccp(0.5, 0.5),lbType="center",childNum=2})
    
    local headW = 50
    local headX = 10 + headW/2
    local headBeginY = titleLb:getPositionY() - G_getH(titleLb) - 10 - headW/2
    local lbX = headX + headW/2 + 5
    if rankList and #rankList > 0 then
        local len = math.min(#rankList, 3)
        for i = 1, len, 1 do
            local rankData = rankList[i]
            -- 头像
            local params = {}
            params.posX = headX
            params.posY = headBeginY
            params.headWidth = headW
            params.parent = rankBg

            local picData = Split(tostring(rankData[5]), "-")
            params.pic = picData[1] or 1
            params.border = picData[2] or ""
            params.add = picData[3] or ""
            G_addPhotoCommon(params, true)

            -- 名字
            G_addLb(rankBg, ccp(lbX, headBeginY+2), rankData[4], G_getLS(18,16), {anchorCcp=ccp(0, 0), childNum=2})
            -- 贡献值 || 伤害值
            local scoreStr = getlocal("ac_ylbd_lb_contribute", {FormatNumber(rankData[2])})
            if isCallBoss == true then
                scoreStr = FormatNumber(rankData[2])
            end
            G_addLb(rankBg, ccp(lbX, headBeginY), scoreStr, G_getLS(18,16), {anchorCcp=ccp(0, 1), childNum=2, fColor=G_ColorGreenNew})

            headBeginY = headBeginY - (headW+10)
        end
    end
end

-- 自己搜查的小boss
function acYlbdDialog:refreshSelfBoss()
    if self.bossNode and G_isNull(self.bossNode) == false then
        self.bossNode:removeFromParentAndCleanup(true)
        self.bossNode = nil
    end
    local bossNode = CCNode:create()
    bossNode:setPosition(0,0)
    self.bgLayer:addChild(bossNode, 3)
    self.bossNode = bossNode

    local bossBg = G_addSp_noPlist(self.bossNode, "public/acYlbd/ac_ylbd_botBg.png", ccp(G_SW*0.5, self.botBgY), {anchorCcp=ccp(0.5, 1), childNum=0})

    local vo = acYlbdVoApi:getAcVo()
    local selfBoss = vo.selfBoss

    local bossSpY = 200
    -- 我的搜查
    local selfIconX, selfIconY = 88, G_getH(bossBg) - 106

    if selfBoss and next(selfBoss) and selfBoss[3] > base.serverTime and selfBoss[6] > 0 then
        local function showShare()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 领奖期
            if acYlbdVoApi:isRewardTime(true) == true then
                do return end
            end

            -- 分享列表界面
            acYlbdVoApi:showShareSD(self.layerNum+1)
        end
        -- boss形象
        local function goFunc()
            -- 领奖期
            if acYlbdVoApi:isRewardTime(true) == true then
                do return end
            end

            if mainUI:changeToWorld()==true then
                worldScene:focus(selfBoss[4][1], selfBoss[4][2])
            end
            self:close()
            G_closeAllCommonDialog()
        end
        local bossPicStr = "ac_ylbd_myBoss"..selfBoss[1]..".png"
        if self.appear > 1 then
            bossPicStr = "ac_ylbd_myBoss"..selfBoss[1].."_v"..(self.appear)..".png"
        end
        local bossIcon = G_addSp(bossBg,ccp(selfIconX, selfIconY),bossPicStr,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum, touchNum=3, callFun=goFunc,childNum=1})

        -- 分享按钮
        local btnShare = G_addBtn(bossBg, self.layerNum, ccp(145, G_getH(bossBg)-168), "", "ac_ylbd_btnShare.png", "ac_ylbd_btnShare.png", showShare, {anchorCcp=ccp(1, 0), childNum=3, touchNum=4, tag=3})

        -- 坐标
        -- G_addLb(bossIcon, getCenterPoint(bossIcon), getlocal("search_base_report_desc_4", selfBoss[4]), G_getLS(18, 16), {anchorCcp=ccp(0.5, 0.5), childNum=3})

        -- 等级
        local bLv = vo.bLv or 1
        G_addLb(bossBg, ccp(selfIconX, G_getH(bossBg)-30), G_LV()..bLv, G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=4})

        -- 血量
        local per = selfBoss[6]*100
        AddProgramTimer(bossIcon,ccp(G_getW(bossIcon)/2, -32),112,12,"","ac_ylbd_bar1Bg.png","ac_ylbd_bar1.png",131,1,1,nil,18)
        local bloodBar = bossIcon:getChildByTag(112)
        bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
        bloodBar:setPercentage(per)

        local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
        progressLb:setString(getlocal("ac_ghost_lb3", {per}))
        progressLb:setPositionY(G_getH(bloodBar)/2)

    else
        local bossTitle = G_addLb(bossBg, ccp(selfIconX, G_getH(bossBg)-198), getlocal("ac_ylbd_lb_mySearch"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})
        local function showTips()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 领奖期
            if acYlbdVoApi:isRewardTime(true) == true then
                do return end
            end

            G_showTipsDialog(getlocal("ac_ylbd_tips_noMonster"))
        end
        G_addSp(bossBg,ccp(selfIconX, selfIconY),"ac_ylbd_btnAdd.png",{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=showTips,childNum=1})
    end
end

-- 拉别人分享的数据
function acYlbdDialog:pullOtherBoss()
    local function requireCallFunc(sData)
        self.shareList = acYlbdVoApi:filterInviteList()

        self:refreshOtherBoss()

        self:refreshRed_share()
    end
    acYlbdVoApi:otherBossList(requireCallFunc)
end

-- 别人分享的boss列表
function acYlbdDialog:refreshOtherBoss()
    if self.otherBossNode and G_isNull(self.otherBossNode) == false then
        self.otherBossNode:removeFromParentAndCleanup(true)
        self.otherBossNode = nil
    end
    local otherBossNode = CCNode:create()
    otherBossNode:setPosition(0,0)
    self.bgLayer:addChild(otherBossNode, 4)
    self.otherBossNode = otherBossNode

    local bossBg = G_addSp_noPlist(self.otherBossNode, "public/acYlbd/ac_ylbd_botBg.png", ccp(G_SW*0.5, self.botBgY), {anchorCcp=ccp(0.5, 1), childNum=0})
    bossBg:setOpacity(0)

    -- 协助搜查
    local helpTitle = G_addLb(bossBg, ccp(390, G_getH(bossBg)-40), getlocal("ac_ylbd_lb_helpSearch"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5), childNum=3})

    local iconBeginX, iconY = 230, G_getH(bossBg)-115

    -- 空的状态
    for i = 1, 4, 1 do
        local iconX = iconBeginX + (i-1)*112

        local function showTips()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 领奖期
            if acYlbdVoApi:isRewardTime(true) == true then
                do return end
            end

            G_showTipsDialog(getlocal("ac_ylbd_tips_noOtherMonster"))
        end
        G_addSp(bossBg,ccp(iconX, iconY),"ac_ylbd_otherBossBg.png",{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=showTips,childNum=1})
    end

    -- 领奖期
    if acYlbdVoApi:isRewardTime(false) == true then
        do return end
    end

    local function requireCallFunc()
        self.shareList = acYlbdVoApi:filterInviteList()
        local sharedNum = 0
        for i = 1, 4, 1 do
            local iconX = iconBeginX + (i-1)*112
            local bInfo = self.shareList[i]
            if bInfo and type(bInfo) == "table" and bInfo[5] >= base.serverTime and bInfo[10] > 0 then
                -- 图标
                local function jumpFunc()
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)

                    local mid = bInfo[7][1]
                    local function callBack() -- boss数据有效的话就跳转
                        -- 坐标跳转
                        if mainUI:changeToWorld()==true then
                            worldScene:focus(bInfo[6][1], bInfo[6][2])
                        end
                        G_closeAllCommonDialog()
                    end
                    local function refreshFunc() -- 刷新列表
                        if G_checkCanRrefreshAfterRequest(self) == true then
                            self:refreshOtherBoss()
                        end
                    end
                    acYlbdVoApi:getMonsterInfo(mid, callBack, refreshFunc)
                end
                local oBossPicStr = "ac_ylbd_otherBoss"..bInfo[4]..".png"
                if self.appear > 1 then
                    oBossPicStr = "ac_ylbd_otherBoss"..bInfo[4].."_v"..(self.appear)..".png"
                end
                local mapBossIcon = G_addSp(bossBg,ccp(iconX, iconY),oBossPicStr,{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=4,callFun=jumpFunc,childNum=1})
                -- 等级
                G_addLb(mapBossIcon, ccp(G_getW(mapBossIcon)/2, G_getH(mapBossIcon)+2), G_LV()..bInfo[3], G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=3})
                -- 坐标
                -- G_addLb(mapBossIcon, ccp(G_getW(mapBossIcon)/2, 2), getlocal("search_base_report_desc_4", {bInfo[6][1], bInfo[6][2]}), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0), childNum=3})
                -- 血量
                local per = bInfo[10]*100
                AddProgramTimer(mapBossIcon,ccp(G_getW(mapBossIcon)/2, -8),112,12,"","ac_ylbd_bar1Bg.png","ac_ylbd_bar1.png",131,1,1,nil,18)
                local bloodBar = mapBossIcon:getChildByTag(112)
                bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
                bloodBar:setPercentage(per)
        
                local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
                progressLb:setString(getlocal("ac_ghost_lb3", {per}))
                progressLb:setPositionY(G_getH(bloodBar)/2)
    
                -- 逃跑时间
                local escapeTS = bInfo[5]
                self["otherTimeLb"..i] = G_addWrapLb(mapBossIcon, ccp(G_getW(mapBossIcon)/2, -20), "", G_getLS(20, 16), 300, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2,fColor=G_ColorRed})
                if escapeTS > base.serverTime then
                    local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
                    self["otherTimeLb"..i]:setString(timeStr)
                end
                self.nearTS = math.min(bInfo[5], self.nearTS)
                sharedNum = sharedNum + 1
            else
                -- local function showTips()
                --     if G_checkClickEnable()==false then
                --         do
                --             return
                --         end
                --     else
                --         base.setWaitTime=G_getCurDeviceMillTime()
                --     end
                --     PlayEffect(audioCfg.mouseClick)
        
                --     G_showTipsDialog(getlocal("ac_ylbd_tips_noOtherMonster"))
                -- end
                -- G_addSp(bossBg,ccp(iconX, iconY),"ac_ylbd_otherBossBg.png",{anchorCcp=ccp(0.5,0.5),layerNum=self.layerNum,touchNum=3,callFun=showTips,childNum=1})
            end
        end
        if sharedNum <= 0 then
            self.nearTS = 99999999999999
        end
    end
    requireCallFunc()

end

function acYlbdDialog:refreshSearchSch()
    if self.schNode and G_isNull(self.schNode) == false then
        self.schNode:removeFromParentAndCleanup(true)
        self.schNode = nil
    end
    local allFinish = acYlbdVoApi:bossAllFinish()
    if allFinish == true then
        do return end
    end

    self.schNode = CCNode:create()
    self.schNode:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.schNode, 2)

    self.bannerSp1:setVisible(true)
    self.bannerSp2:setVisible(false)

    local bList = acYlbdVoApi:getBossCfg()

    -- 进度已经满了
    local curSch, needSch = acYlbdVoApi:getCurSearchSch()
    local bInfo, escapeTS = acYlbdVoApi:getCallBossInfo() -- 当前是否存在没打完的boss
    local callBossLv = 1
    if bInfo then
        if bInfo[3] > 0 then
            callBossLv = bInfo[1]
        else
            callBossLv = bInfo[1]+1
        end
    end

    if bInfo and escapeTS and escapeTS > base.serverTime then -- 有没打完的boss
        -- 龙头特效
        G_addOneEff(self.schNode, ccp(G_SW/2, G_SH-360), 9, "acYlbd_eff_boss", {startIdx = 0,delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- 左侧火
        G_addOneEff(self.schNode, ccp(150, G_SH-455), 9, "acYlbd_eff_fireLeft", {startIdx = 0,delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})
        -- 右侧火
        G_addOneEff(self.schNode, ccp(525, G_SH-455), 9, "acYlbd_eff_fireRight", {startIdx = 0,delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        self.bannerSp1:setVisible(false)
        self.bannerSp2:setVisible(true)
        local bIdx = bInfo[1]
        local bCfg = acYlbdVoApi:getBossCfg(bIdx)
        local nameLbY = G_SH-(G_SH-530)
        -- 名字
        local bossName = getlocal("ac_ylbd_lb_bossName1", {bIdx})
        if bIdx >= #bList then
            bossName = getlocal("ac_ylbd_lb_bossName1", {getlocal("infoStation_mInfo_max")})
        end
        local nameLb = G_addLb(self.schNode, ccp(G_SW/2, nameLbY), bossName, 20, {anchorCcp=ccp(0.5, 0), childNum=3})
        -- 血条
        local maxBlood = bCfg.life
        local leftBlood = bInfo[3] -- 当前剩余血量

        local per = math.max(0, leftBlood/maxBlood)*100
        if bIdx == #bList then
            per = 100
        end
        AddProgramTimer(self.schNode,ccp(nameLb:getPositionX(), nameLbY - 30),112,12,"","ac_ylbd_bloodBarBg.png","ac_ylbd_bloodBar.png",131,1,1,nil,18)
        local bloodBar = self.schNode:getChildByTag(112)
        bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
        bloodBar:setPercentage(per)

        local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
        progressLb:setString(getlocal("ac_ghost_lb3", {string.format("%.2f", per)}))
        progressLb:setPositionY(G_getH(bloodBar)/2+3)
        if bIdx == #bList then
            progressLb:setString(getlocal("ac_jzzz_lb21"))
        end

        -- 逃跑时间
        self.leftTimeLb = G_addWrapLb(self.schNode, ccp(G_SW/2, nameLbY-45), "", G_getLS(20, 16), 300, {anchorCcp=ccp(0.5, 1),lbType="center",childNum=2})
        if escapeTS and bInfo[1] < #bList then
            local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
            local lbStr = getlocal("ac_ylbd_lb_escape1",{timeStr})
            if bInfo and bInfo[3] <= 0 then
                lbStr = getlocal("ac_ylbd_lb_escape2",{timeStr})
            end
            self.leftTimeLb:setString(lbStr)
        end

        -- 进攻次数、加号、进攻按钮
        local function btnFunc(tag, obj)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 领奖期
            if acYlbdVoApi:isRewardTime(true) == true then
                do return end
            end

            if tag == 11 then -- 购买进攻次数
                local gemCost = acYlbdVoApi:getBuyAtkCost()
                local function reqCallback()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        self:refreshSearchSch() -- 刷新召唤boss部分
                    end
                end
                local function onConfirm()
                    acYlbdVoApi:buyAttack(reqCallback, gemCost)
                end
                local tipStr = getlocal("omegaTeam_lb6", {gemCost, acYlbdVoApi:getAcCfg("buyAttackNums")})
                G_checkGem(gemCost,tipStr,self.layerNum+1,onConfirm)
            elseif tag == 12 then -- 进攻boss
                local vo = acYlbdVoApi:getAcVo()
                local troopsInfo = vo.atkTroop -- 预设部队阵容
                if not troopsInfo then
                    -- 设置部队
                    acYlbdVoApi:showSetTroops(self.layerNum+1)
                else
                    local leftNum = acYlbdVoApi:getBossAttackTime()
                    if leftNum <= 0 then
                        G_showTipsDialog(getlocal("backstage65016"))
                        do return end
                    end

                    local function refrshUI()
                        if G_checkCanRrefreshAfterRequest(self) == true then
                            self:refreshSearchSch()
                            self:refreshRankContent()

                            if self.redPoint_achi then
                                local hasAchiR = acYlbdVoApi:checkHasAchiR()
                                self.redPoint_achi:setVisible(hasAchiR)
                            end
                        end
                    end

                    local function showBattle(sData)
                        local function closeResult()
                            if sData.reward then
                                FormatItem2(sData.reward, true,true)
                            end
                            refrshUI()
                        end

                        -- 战报
                        local battleData={}
                        battleData.data={}
                        battleData.data.report=sData.report
                        battleData.data.report.t[1]={{},{"a99999",1},{},{},{},{}}
                        battleData.battleType = G_FIGHT_TYPE_YLBD
                        battleData.isReport = true 
                        battleData.dmg = sData.ylbd.damage
                        battleData.bLv = vo.bInfo[1]
                        -- battleScene:initData(battleData, nil, closeResult)

                        BossBattleSceneNew:initData(battleData, nil, closeResult)
                    end

                    acYlbdVoApi:attackCallBoss(showBattle, refrshUI)
                end
            end
        end

        -- 进攻按钮
        local btnAtk = G_addBtn(self.schNode, self.layerNum, ccp(G_SW/2, nameLbY-110), getlocal("ac_ylbd_btn_atkBoss"), "ac_ylbd_btnAttack.png", "ac_ylbd_btnAttack.png", btnFunc, {anchorCcp=ccp(0.5, 0.5), scale=1, touchNum=4, tag=12})
        G_addOneEff(btnAtk, ccp(G_getW(btnAtk)/2, G_getH(btnAtk)/2+3), 9, "acYlbd_eff_btnAtk", {startIdx = 0,delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

        -- 进攻次数
        local leftNum = acYlbdVoApi:getBossAttackTime()
        local lbAttackNum = G_addLb(self.schNode, ccp(G_getLS(450, 440), nameLbY - 133), getlocal("ac_ylbd_lb_leftAtk", {leftNum}), G_getLS(20, 16), {anchorCcp=ccp(0, 0.5), childNum=3})
        -- 加号（购买进攻次数）
        G_addBtn(self.schNode, self.layerNum, ccp(lbAttackNum:getPositionX()+G_getW(lbAttackNum), lbAttackNum:getPositionY()), "", "newUI_plusBtn.png", "newUI_plusBtn.png", btnFunc, {anchorCcp=ccp(0, 0.5), scale=1, touchNum=4, tag=11})
    else
        -- 阳光
        G_addOneEff(self.schNode, ccp(0, G_SH+76), 9, "acYlbd_eff_sunshine", {startIdx = 0,delay = 0.1, childNum=1, scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE},anchorCcp=ccp(0, 1)})

        if curSch >= needSch then -- 召唤进度足够
            local selfAlliance = allianceVoApi:getSelfAlliance()
            local aRole
            if selfAlliance ~= nil then
                aRole = tonumber(selfAlliance.role)
            end
            
            local function callBoss()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)

                if acYlbdVoApi:isRewardTime(true) == true then
                    do return end
                end

                if not (aRole == 1 or aRole == 2) then
                    G_showTipsDialog(getlocal("ac_ylbd_tips_noPri"))
                    do return end
                end

                local function reqCallBack()
                    if G_checkCanRrefreshAfterRequest(self) == true then
                        local vo = acYlbdVoApi:getAcVo() -- 清空之前的排行数据
                        vo:clearCurRank()

                        -- 军团boss召唤推送
                        local selfAlliance = allianceVoApi:getSelfAlliance()
                        if selfAlliance and selfAlliance.aid then --军团全员同步军团通关数
                            local aid = selfAlliance.aid
                            chatVoApi:sendUpdateMessage(170, {callBoss = 1, callUid=playerVoApi:getUid()}, aid+1)
                        end

                        local function refreshFunc()
                            if G_checkCanRrefreshAfterRequest(self) == true then
                                self:refreshSearchSch()
                                self:refreshRankContent()
                            end
                        end
                        acYlbdVoApi:requestInitData(refreshFunc)
                    end
                end

                acYlbdVoApi:callBoss(reqCallBack)
            end
            local bLv = callBossLv
            if callBossLv and callBossLv >= #bList then
                bLv = getlocal("infoStation_mInfo_max")
            end
            local callPicStr = "ac_ylbd_btnCallBoss.png"
            if self.appear > 1 then
                callPicStr = "ac_ylbd_btnCallBoss_v"..(self.appear)..".png"
            end
            local btnCall = G_addBtn(self.schNode, self.layerNum, ccp(G_SW/2, G_SH-(G_SH-495)), getlocal("ac_ylbd_btn_callBoss", {bLv}), callPicStr,callPicStr, callBoss, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(20, 18),childNum=2, tag=1, lbTag=11})
            G_addOneEff(btnCall, ccp(G_getW(btnCall)/2, G_getH(btnCall)/2-8), 9, "acYlbd_eff_callBoss", {startIdx = 0,delay = 0.1, childNum=1, blendInfo={GL_SRC_ALPHA,GL_ONE}})

            local btnLb = tolua.cast(btnCall:getChildByTag(11),"CCLabelTTF")
            if btnLb then
                btnLb:setAnchorPoint(ccp(0.5, 0))
                btnLb:setPositionY(0)
            end
        else -- 召唤进度条
            local descY = G_SH-(G_SH-425)
            local lastBid, nextId = acYlbdVoApi:getLastBid()
            local bCfg = acYlbdVoApi:getBossCfg(nextId)
            local needP = bCfg.pointNeed -- 召唤这个需要的搜集进度
            local leftSch = needP - (needSch-curSch) -- 目前的召唤进度
            
            local bLv = callBossLv
            if callBossLv and callBossLv >= #bList then
                bLv = getlocal("infoStation_mInfo_max")
            end

            local schDesc = G_addWrapLb(self.schNode, ccp(G_SW/2, descY), getlocal("ac_ylbd_lb_barDesc", {bLv}), G_getLS(20, 16), 300, {anchorCcp=ccp(0.5, 0),lbType="center",childNum=2})
            -- 搜集进度条
            local per = math.max(0, leftSch/needP)*100
            AddProgramTimer(self.schNode,ccp(schDesc:getPositionX(), descY - 23),111,12,"","ac_ylbd_bloodBarBg.png","ac_ylbd_callBar.png",131,1,1,nil,18)
            local searchBar = self.schNode:getChildByTag(111)
            searchBar=tolua.cast(searchBar,"CCProgressTimer")
            searchBar:setPercentage(per)

            local progressLb=tolua.cast(searchBar:getChildByTag(12),"CCLabelTTF")
            progressLb:setString(getlocal("ac_redbagback_lb3", {leftSch, needP}))
            progressLb:setPositionY(G_getH(searchBar)/2+3)
        end
    end
end

function acYlbdDialog:addMainEff()
    local effNode = CCNode:create()
    effNode:setPosition(0,0)
    self.bgLayer:addChild(effNode, 5)

end

function acYlbdDialog:addBotBtns()
    local btnY = 100
    local vo = acYlbdVoApi:getAcVo()
    local iconSize = 40
    local selfAlliance = allianceVoApi:getSelfAlliance()
    local aid = 0
    if selfAlliance then
        aid = selfAlliance.aid
    end
    
    local function btnCallFunc(tag, obj)
        if G_checkClickEnable()==false then
		    do
		        return
		    end
	    else
            base.setWaitTime=G_getCurDeviceMillTime()
	    end
    	PlayEffect(audioCfg.mouseClick)

        -- 领奖期
        if tag ~= 1 then
            if acYlbdVoApi:isRewardTime(true) == true then
                do return end
            end
        end

        if tag == 1 then -- 成就任务界面
            local function callBack() -- 刷新成就红点
                if self.redPoint_achi then
                    local hasAchiR = acYlbdVoApi:checkHasAchiR()
                    self.redPoint_achi:setVisible(hasAchiR)
                end
            end
            acYlbdVoApi:showAchSD(self.layerNum+1, callBack)
        elseif tag == 2 then -- 召唤boss
            -- 道具不足
            local ownPNum = acYlbdVoApi:getCostPropOwnNum()
            if ownPNum <= 0 then
                G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.costProp.name}))
                do return end
            end

            local vo = acYlbdVoApi:getAcVo()
            local selfBoss = vo.selfBoss
            if selfBoss and selfBoss[3] > base.serverTime and selfBoss[6] > 0 then
                G_showTipsDialog(getlocal("ac_ylbd_tips_leftBoss"))
                do return end
            end

            -- 召唤地图boss
            local function reqCallFunc()

                local vo = acYlbdVoApi:getAcVo()
                local x, y = vo.selfBoss[4][1], vo.selfBoss[4][2]
                local mid = vo.selfBoss[5][1]
                -- -- 在该坐标添加假数据worldBaseVo（数据）
                -- worldBaseVoApi:add(1010101, 0, "", G_landType_acYlbd, 0, x, y)
                -- -- 在该坐标添加假的精灵（显示）
                -- worldScene:addCurShowBaseForRefreshMap(x, y)
                -- -- 只有数据层和显示层在该坐标都有数据，mineChange才能刷新该点的数据和显示
                -- eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=x, y=y}})

                worldBaseVoApi:addMapObj(x, y, G_landType_acYlbd, mid)

                if G_checkCanRrefreshAfterRequest(self) == true then
                    -- 拆信封特效
                    local function effEnd()
                        self:refreshUI()
                    end                    
                    self:addLetterEff(effEnd)
                end
            end
            acYlbdVoApi:searchBoss(reqCallFunc)
        elseif tag == 3 then -- 被分享的boss列表
            local function closeSDFunc()
                self:refreshRed_share()
            end
            acYlbdVoApi:otherBossList(nil, true, self.layerNum+1, closeSDFunc)
        end
    end
    -- 成就
    local btnAchi = G_addBtn(self.bgLayer, self.layerNum, ccp(88, btnY), "", "ac_ylbd_btnAch.png", "ac_ylbd_btnAch.png", btnCallFunc, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(20, 18),childNum=2, tag=1})
    -- 成就奖励红点
    self.redPoint_achi = G_addSp(btnAchi,ccp(G_getW(btnAchi)-15, G_getH(btnAchi)-15),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})
    local hasAchiR = acYlbdVoApi:checkHasAchiR()
    self.redPoint_achi:setVisible(hasAchiR)
    -- 搜索部队
    local btnSearch, menuSearch = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW/2, btnY), getlocal("alliance_list_scene_search"), "newUI_btn8.png", "newUI_btn8.png", btnCallFunc, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(22, 20),childNum=2, tag=2})
    -- 分享列表
    local btnShareList = G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW-88, btnY), "", "ac_ylbd_btnList.png", "ac_ylbd_btnList.png", btnCallFunc, {anchorCcp=ccp(0.5,0.5),fsize=G_getLS(20, 18),childNum=2, tag=3})
    -- 新小怪提示红点
    self.redPoint_share = G_addSp(btnShareList,ccp(G_getW(btnShareList)-15, G_getH(btnShareList)-15),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=1})
    self:refreshRed_share()

    local itemIcon = G_getItemIcon(self.costProp, iconSize,true,self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    itemIcon:setTouchPriority(-(self.layerNum-1)*20-3)
    itemIcon:setAnchorPoint(ccp(1, 0.5))
    itemIcon:setPosition(ccp(menuSearch:getPositionX(), btnY+55))
    self.bgLayer:addChild(itemIcon, 3)

    local ownPNum = acYlbdVoApi:getCostPropOwnNum()
    local ownLb = G_addLb(self.bgLayer, ccp(itemIcon:getPositionX(), itemIcon:getPositionY()), getlocal("ac_redbagback_lb3", {ownPNum, 1}), 20, {anchorCcp=ccp(0, 0.5), childNum=3})
    if ownPNum <= 0 then
        ownLb:setColor(G_ColorRed)
    end
    self.ownLb = ownLb

    -- 获取途径
    local function showGetWay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- if acYlbdVoApi:isRewardTime(true) == true then
        --     do return end
        -- end

        require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
        local wayTb = acYlbdVoApi:getAcCfg("getActive")
        local td = acFhjtbGetDiceSD:new()
        local function closeCallBack()
            
        end
        local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="ylbd", wayTb=wayTb, noTouch=true}}
        td:init(params)
    end
    local btnWay, wayMenu = G_addBtn(self.bgLayer, self.layerNum, ccp(ownLb:getPositionX()+G_getW(ownLb)+10, ownLb:getPositionY()), nil, "newUI_plusBtn.png", "newUI_plusBtn.png", showGetWay, {anchorCcp=ccp(0,0.5),childNum=2})
    self.wayMenu = wayMenu
end

-- 拆信封的效果
function acYlbdDialog:addLetterEff(effEnd)
    if self.effLayer then
        self.effLayer:removeFromParentAndCleanup(true)
        self.effLayer = nil
    end

    local function layerTouch()
        if self.effLayer then
            self.effLayer:removeFromParentAndCleanup(true)
            self.effLayer = nil
        end
        if effEnd then
            effEnd()
        end
    end
    self.effLayer = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH-80), {anchorCcp=ccp(0,0), childNum=4, layerNum=self.layerNum, opacity=0, touchNum=4, callFun=layerTouch})

    local letterSp0 = G_addSp(self.effLayer,ccp(G_SW/2, G_getH(self.effLayer)/2-120),"ac_ylbd_letter0.png",{anchorCcp=ccp(0.5, 0), noTouch=true, childNum=1})
    local letterSp1 = G_addSp(self.effLayer,ccp(G_SW/2, G_getH(self.effLayer)/2-120),"ac_ylbd_letter1.png",{anchorCcp=ccp(0.5, 0), noTouch=true, childNum=2})
    -- local letterSp2 = G_addSp(self.effLayer,ccp(G_SW/2, G_getH(self.effLayer)/2-120),"acYlbd_eff_fly23.png",{anchorCcp=ccp(0.5, 0), noTouch=true, childNum=3})
    local letterSp3 = G_addSp(self.effLayer,ccp(G_SW/2, G_getH(self.effLayer)/2-120),"ac_ylbd_letter2.png",{anchorCcp=ccp(0.5, 0), noTouch=true, childNum=4})
    local paintSp = G_addSp(letterSp0, ccp(G_getW(letterSp0)/2, G_getH(letterSp0)/2),"acYlbd_eff_paint16.png",{anchorCcp=ccp(0.5, 0.5), noTouch=true, childNum=1})
    letterSp0:setOpacity(0)
    letterSp0:setScale(0)

    letterSp1:setOpacity(0)
    -- letterSp2:setOpacity(0)
    letterSp3:setOpacity(0)
    paintSp:setOpacity(0)

    local showSpawn = G_getActionSpawn({CCScaleTo:create(0.3, 1), CCFadeIn:create(0.3)})
    local function openLetter()
        letterSp0:setOpacity(0)
        letterSp1:setOpacity(255)
        -- letterSp2:setOpacity(255)
        letterSp3:setOpacity(255)

        -- 信纸飞出
        local flySp = G_addOneEff(self.effLayer, ccp(letterSp0:getPositionX(), letterSp0:getPositionY()), 35, "acYlbd_eff_fly", {childNum=3, startIdx = 23,delay = 0.1, isOne=true, isRemove=true, isblend=false, anchorCcp=ccp(0.5, 0), callBack=layerTouch})
    end
    local function showPaintEff() -- 火漆特效
        paintSp:setOpacity(0)
        G_addOneEff(letterSp0, ccp(G_getW(letterSp0)/2, G_getH(letterSp0)/2), 25, "acYlbd_eff_paint", {childNum=2, startIdx = 16,delay = 0.1, childNum=1, isOne=true, isRemove=true, isblend=false, callBack=openLetter})
    end
    local function showPaint() -- 火漆出现
        local paintSpawn = G_getActionSpawn({CCScaleTo:create(0.3, 1.35), CCFadeIn:create(0.3)})
        paintSp:runAction(G_getActionSequence({paintSpawn, CCScaleTo:create(0.1, 0.9), CCScaleTo:create(0.3, 1), CCDelayTime:create(0.6), CCCallFunc:create(showPaintEff)}))
    end

    -- 火漆出现
    letterSp0:runAction(G_getActionSequence({showSpawn, CCCallFunc:create(showPaint)}))
end

function acYlbdDialog:refreshUI()
    local acVo = acYlbdVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true and G_checkCanRrefreshAfterRequest(self) == true then
        local vo = acYlbdVoApi:getAcVo()
        local ownPNum = acYlbdVoApi:getCostPropOwnNum()

        -- 消耗道具拥有数量
        if G_isNull(self.ownLb) == false then
            self.ownLb:setString(getlocal("ac_redbagback_lb3", {ownPNum, 1}))
            if ownPNum <= 0 then
                self.ownLb:setColor(G_ColorRed)
            end

            if G_isNull(self.wayMenu) == false then
                self.wayMenu:setPositionX(self.ownLb:getPositionX()+G_getW(self.ownLb)+10)
            end
        end

        self:refreshSelfBoss()

        -- 刷新boss状态
        self:refreshSearchSch()
    end
end

function acYlbdDialog:tick()
    local vo = acYlbdVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end

    -- 刷新时间展示
    if acYlbdVoApi:isRewardTime() == true then
        local timeStr1 = getlocal("kingBattle_status3")
        local timeStr2 = activityVoApi:getActivityTimeStr(vo.et-86400+1, vo.et)
        if G_isNull(self.acTimeLb1) == false then
            self.acTimeLb1:setString(timeStr1)
        end
        if G_isNull(self.acTimeLb2) == false then
            self.acTimeLb2:setString(timeStr2)
        end
    end
    -- 刷新boss逃跑时间
    local callBossInfo, escapeTS = acYlbdVoApi:getCallBossInfo()
    local bList = acYlbdVoApi:getBossCfg()
    if G_isNull(self.leftTimeLb)==false and callBossInfo and escapeTS then
        if callBossInfo[1] < #bList then
            local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
            local lbStr = getlocal("ac_ylbd_lb_escape1",{timeStr})
            if callBossInfo and callBossInfo[3] <= 0 then
                lbStr = getlocal("ac_ylbd_lb_escape2",{timeStr})
            end
            self.leftTimeLb:setString(lbStr)
        else
            self.leftTimeLb:setString("")
        end

        if escapeTS <= base.serverTime then
            self:refreshSearchSch()
        end
    end

    for k, bInfo in pairs(self.shareList) do
        if bInfo and bInfo[5] > base.serverTime and bInfo[10] > 0 then
            -- 逃跑时间
            local escapeTS = bInfo[5]
            local timeStr = ""
            if escapeTS >= base.serverTime and G_isNull(self["otherTimeLb"..k])==false then
                local timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
                self["otherTimeLb"..k]:setString(timeStr)
            end
        end
    end

    if SizeOfTable(self.shareList) > 0 then
        local leftRefreshTime = self.nearTS - base.serverTime
        if leftRefreshTime <= 0 then
            self:refreshOtherBoss()
        end
    end

    -- 逃跑时间
    local timeStr = ""
    if vo.selfBoss and vo.selfBoss[3] then
        local escapeTS = vo.selfBoss[3]
        if escapeTS > base.serverTime and vo.selfBoss[6] > 0 then
            timeStr = GetTimeStrForFleetSlot(escapeTS - base.serverTime)
        else
            self:refreshSelfBoss()
        end
    end
    if self and self.selfTimeLb and G_isNull(self.selfTimeLb) == false then
        self.selfTimeLb:setString(timeStr)
    end
end
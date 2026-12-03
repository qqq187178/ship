-- 集结进攻 活动主界面
acJjjgDialog=commonDialog:new()

function acJjjgDialog:new()
    local nc={
    }
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acJjjg/acJjjgEff")

    G_ap("public/acJjjg/acJjjgImages")
    G_ap("boatImage/newUI2/newUI_build")
    G_ap("public/warTale/warTale_levelImages")


    -- G_ap("public/achglx/bossFight",1)
    -- G_ap("public/achglx/bossFight2",1)
    -- G_ap("public/achglx/bossFight3",1)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight3.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/bossFight4.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")

    nc.attackNum = acJjjgVoApi:getLastAttackNum()

    nc.listTb = {{},{},{},{},{},{}}
    nc.lastRefreshTime = 0 -- 上次刷新伤害数据的时间
    nc.refeshInterval = 20 -- 刷新时间间隔
    nc.refreshTicker = 0 -- 刷新的计时器
    nc.showRData = {} -- 当前已经获得的奖励
    nc.showIconTb = {} -- 已经展示的奖励图标

    local vo=acJjjgVoApi:getAcVo()
    if vo and vo.appear >= 2 then
        G_ap("public/acJjjg/acJjjgEffV"..vo.appear)
    end

    return nc
end

function acJjjgDialog:dispose()
    G_rp("public/acJjjg/acJjjgEffV2")
    G_rp("public/acJjjg/acJjjgEff")
    G_rp("public/acJjjg/acJjjgImages")
    G_rp("boatImage/newUI2/newUI_build")
    G_rp("public/warTale/warTale_levelImages")

    -- G_rp("public/achglx/bossFight",1)
    -- G_rp("public/achglx/bossFight2",1)
    -- G_rp("public/achglx/bossFight3",1)

    G_rj("public/acJjjg/ac_jjjg_mainBg.jpg")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")

    local vo=acJjjgVoApi:getAcVo()
    if vo and vo.appear >= 2 then
        G_rp("public/acJjjg/acJjjgEffV"..vo.appear)
    end

    if self.listTb then
		for k,v in pairs(self.listTb) do
            for i = 1, 2, 1 do
                if v[i] and v[i].plist then
                    spriteController:removePlist(v[i].plist)
                    spriteController:removeTexture(v[i].png)
                end
            end

	    end
	    self.listTb = nil
	end

    self.layerNum = nil

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil
end

function acJjjgDialog:initTableView()    
    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end

    local isEnd = acJjjgVoApi:checkAttackEnd()
    if isEnd == true then
        local maskBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH-80), {childNum=20, anchorCcp=ccp(0, 0), opacity=180, layerNum=self.layerNum, touchNum=12, callFun=function()end})
        local lbOver = G_addWrapLb(maskBg, getCenterPoint(maskBg), getlocal("activity_over"), G_getLS(30, 24), G_SW , {anchorCcp=ccp(0.5, 0.5), lbType="center", childNum=1, fColor=G_ColorRed})
        -- 排行榜按钮
        local function showRank()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
    
            acJjjgVoApi:showRankDialog(self.layerNum+1)
        end
        local rankBtn = G_addBtn(maskBg, self.layerNum, ccp(lbOver:getPositionX(), lbOver:getPositionY()-G_getH(lbOver)/2-300), getlocal("mainRank"), "newUI_btn5.png", "newUI_btn5.png", showRank, {anchorCcp=ccp(0.5, 1), childNum=2, touchNum=13})
    end

    -- 进攻消耗道具
    self.costProp = acJjjgVoApi:getAttackCostPropInfo()

    self.lastShowDataIdx = nil

    self.lastAttackTime = acJjjgVoApi:getLastAttackTime() -- 最新造成伤害的时间

    local function refreshFunc()
        self:initContent()
    end
    refreshFunc()
end

function acJjjgDialog:initContent()
    -- 背景
    local vo=acJjjgVoApi:getAcVo()
    local bkg = G_addSp_noPlist(self.bgLayer, "public/acJjjg/ac_jjjg_mainBg.jpg", ccp(G_SW/2, G_SH-80), {anchorCcp=ccp(0.5,1), childNum=0})
    if vo and vo.appear == 3 then
        bkg:setPositionY(G_SH-70)
    end
    -- 活动时间
    local timeLbY = G_SH-100
    local timeStr = acJjjgVoApi:getTimeStr()
    G_addLb(self.bgLayer, ccp(G_SW/2, timeLbY), timeStr, G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=3})

    -- i
    local istr = "ac_jjjg_info"
    -- local appear = acJjjgVoApi:getAcVo().appear
    -- if appear > 1 then
    --     istr = "ac_jjjg_v" .. appear .. "_info"
    -- end
    local activeProp=FormatItem(acJjjgVoApi:getAcCfg("activeProp"))[1]
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, timeLbY), 9, istr,{touchNum=6, childNum=3, paramTb={{activeProp.name}, {activeProp.name}, {}, {}, {acJjjgVoApi:getAcCfg("gem")}}})

    -- 左下角怪物头像上的红点
    self.redSp = G_addSp(self.bgLayer,ccp(100, 130),"newNumBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true,childNum=6})

    -- 怪物血量信息、左下角的怪物头像
    self:refreshTopContent()

    -- 积分、排名、幸运宝箱等信息
    self:addTopBtn()

    -- boss以及战舰展示
    self:addBossContent()

    -- 云彩的动画
	self:showCloudMove()

    -- 奖励获取记录缩略展示
    local function pullCallFunc()
        self:addRewardLogMini()
    end
    self:initRShow(pullCallFunc)
    -- 抽奖奖励展示区域
    self:addAttackCost()

    -- 伤害值展示
    local attackBg = G_addScale9Sp(self.bgLayer, ccp(0, G_SH-650), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(150, 195), {anchorCcp=ccp(0, 0), opacity=0, childNum=4})
    self.attackBg = attackBg
    self:refreshAttackShow()
end

function acJjjgDialog:showCloudMove()
    local effSpeed = 1/30
    local cloudPosCfg = {ccp(180, 100), ccp(G_SW-200, G_SH/2-150), ccp(300, G_SH-300)}
    local scaleCfg = {0.6, 0.5, 0.7}
    for i = 1, #cloudPosCfg, 1 do
        -- 第一部分
        local cloudSp1 = CCSprite:createWithSpriteFrameName("warTale_level_cloud.png")
        cloudSp1:setOpacity(255)
        cloudSp1:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp1:setPosition(ccp(cloudPosCfg[i].x-50, cloudPosCfg[i].y))
        cloudSp1:setScale(scaleCfg[i] or 1)
        self.bgLayer:addChild(cloudSp1, 3)

        local acArr1 = CCArray:create()
        local fadeOut1 = CCFadeOut:create(effSpeed*75)
        local move1 = CCMoveBy:create(effSpeed*75, CCPointMake(-50, 0))
        local spawn1 = G_getActionSpawn({fadeOut1, move1})
        local delay1 = CCDelayTime:create((1500-75)*effSpeed)
        acArr1:addObject(spawn1)
        acArr1:addObject(delay1)
        local function moveEndFunc1()
            if cloudSp1 and tolua.cast(cloudSp1, "LuaCCSprite") then
                cloudSp1:setPosition(cloudPosCfg[i])
                cloudSp1:setOpacity(255)
            end
        end
        local moveEnd1 = CCCallFuncN:create(moveEndFunc1)
        acArr1:addObject(moveEnd1)
        local seq1=CCSequence:create(acArr1)
        cloudSp1:runAction(CCRepeatForever:create(seq1))

        -- 第二部分
        local cloudSp2 = CCSprite:createWithSpriteFrameName("warTale_level_cloud.png")
        cloudSp2:setOpacity(0)
        cloudSp2:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp2:setPosition(cloudPosCfg[i])
        cloudSp2:setScale(scaleCfg[i] or 1)
        self.bgLayer:addChild(cloudSp2, 3)

        local acArr2 = CCArray:create()
        for j = 1, 9, 1 do
            local fadeIn = CCFadeTo:create(75*effSpeed,255)
            local fadeOut = CCFadeTo:create(75*effSpeed,0)

            local function moveEndFunc()
                if cloudSp2 and tolua.cast(cloudSp2, "LuaCCSprite") then
                    cloudSp2:setPosition(cloudPosCfg[i])
                end
            end

            -- 渐显渐隐
            local fadeSeq = CCSequence:createWithTwoActions(fadeIn, fadeOut)
            local moveTo = CCMoveTo:create(150*effSpeed,CCPointMake(cloudPosCfg[i].x - 100, cloudPosCfg[i].y))
            local moveAndFade = CCSpawn:createWithTwoActions(moveTo,fadeSeq)
            local moveEndCall = CCCallFuncN:create(moveEndFunc)
            acArr2:addObject(moveAndFade)
            acArr2:addObject(moveEndCall)
        end

        local fadeIn2 = CCFadeIn:create(effSpeed*75)
        local move2 = CCMoveTo:create(effSpeed*75, CCPointMake(cloudPosCfg[i].x - 50, cloudPosCfg[i].y))
        local spawn2 = G_getActionSpawn({fadeIn2, move2})
        acArr2:addObject(spawn2)
        local delay2 = CCDelayTime:create(75*effSpeed)
        acArr2:addObject(delay2)
        local seq2=CCSequence:create(acArr2)
        cloudSp2:runAction(CCRepeatForever:create(seq2))

        -- 第三部分
        local cloudSp3 = CCSprite:createWithSpriteFrameName("warTale_level_cloud.png")
        cloudSp3:setOpacity(0)
        cloudSp3:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp3:setPosition(cloudPosCfg[i])
        cloudSp3:setScale(scaleCfg[i] or 1)
        self.bgLayer:addChild(cloudSp3, 3)

        local acArr3 = CCArray:create()
        local fadeIn3 = CCFadeIn:create(effSpeed*75)
        local move3 = CCMoveBy:create(effSpeed*75, CCPointMake(-50, 0))
        local spawn3 = G_getActionSpawn({fadeIn3, move3})
        local delay3 = CCDelayTime:create((1500-75)*effSpeed)
        acArr3:addObject(delay3)
        acArr3:addObject(spawn3)
        local function moveEndFunc3()
            if cloudSp3 and tolua.cast(cloudSp3, "LuaCCSprite") then
                cloudSp3:setPosition(cloudPosCfg[i])
                cloudSp3:setOpacity(0)
            end
        end
        local moveEnd3 = CCCallFuncN:create(moveEndFunc3)
        acArr3:addObject(moveEnd3)

        local seq3=CCSequence:create(acArr3)
        cloudSp3:runAction(CCRepeatForever:create(seq3))
    end
end

-- 刷新滚动伤害信息
function acJjjgDialog:refreshAttackShow()
    -- self.attackLayer = CCLayer:create()
    -- self.attackLayer:setAnchorPoint(ccp(0,0))
    -- self.attackLayer:setPosition(0, G_SH-650)
    -- self.bgLayer:addChild(self.attackLayer, 4)
    local ad = acJjjgVoApi:getAttackData()
    local len = #ad
    local lx = 10
    local lBeginY = 0
    local lbTb = {}
    local moveSpeed = 40 -- 单位时间内多少像素

    for i = len, 1, -1 do -- 最新的数据是第一条伤害，从最旧的一条伤害开始读 || 从上次读取的标志位开始读
        local attackLb = G_addLb(self.attackBg, ccp(lx, lBeginY), getlocal("ac_jjjg_attackDesc", {ad[i][1], ad[i][2]}) , G_getLS(20,18), {anchorCcp=ccp(0, 0), childNum=2})
        attackLb:setVisible(false)
        attackLb:setOpacity(0)
        table.insert(lbTb, attackLb)

        acJjjgVoApi:delAttackData(i)
    end

    local function showEnd()
        -- self:clearAttackData()
    end

    local showTime = 0
    for k, v in pairs(lbTb) do
        local moveDistance = G_getH(self.attackBg)-v:getPositionY()
        local moveTime = moveDistance/moveSpeed

        local arr = CCArray:create()
		arr:addObject(CCMoveTo:create(moveTime, ccp(v:getPositionX(), G_getH(self.attackBg))))
		arr:addObject(CCFadeOut:create(moveTime))
		local spwanAnim = CCSpawn:create(arr)
        local function showLb()
            if v and tolua.cast(v, "CCLabelTTF") then
                v:setVisible(true)
                v:setOpacity(255)
            end
        end

        local function removeLb()
            if v and tolua.cast(v, "CCLabelTTF") then
                v:removeAllChildrenWithCleanup(true)
                v = nil
            end
        end

        local actionTb = {CCDelayTime:create(showTime), CCCallFuncN:create(showLb), spwanAnim, CCCallFuncN:create(removeLb)}
        if k == #lbTb then
            table.insert(actionTb, CCCallFuncN:create(showEnd))           
        end
		v:runAction(G_getActionSequence(actionTb))

        showTime = showTime + (G_getH(v)+100)/moveDistance
    end
end

-- 拉取后端的伤害数据
function acJjjgDialog:pullAttackData()
    self.lastRefreshTime = base.serverTime
    self.refreshTicker = 0
    local function getCallBack(dmginfo)
        if G_checkCanRrefreshAfterRequest(self) == true then
            if self.attackBg then
                self.attackBg:removeAllChildrenWithCleanup(true)
            end
            local len = #dmginfo
            for i = len, 1, -1 do
                local v = dmginfo[i]
                if v[5] > self.lastAttackTime then
                    acJjjgVoApi:addAttackData({v[3], v[4], v[2]})
    
                    acJjjgVoApi:setLastAttackTime(v[5])
                    self.lastAttackTime = v[5]
                end
            end
            self:refreshAttackShow()
        end
    end
    acJjjgVoApi:getDmgInfo(getCallBack)
end

-- function acJjjgDialog:clearAttackData()
--     self.attackData = {}
-- end

function acJjjgDialog:refreshTopContent()
    if self.topBg then
        self.topBg:removeFromParentAndCleanup(true)
        self.topBg = nil
    end
    self.topBg = CCLayer:create()
    self.topBg:setAnchorPoint(ccp(0,0))
    self.topBg:setPosition(0, 0)
    self.bgLayer:addChild(self.topBg, 5)

    local topContainer = G_addScale9Sp(self.topBg, ccp(G_SW/2, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0.5, 0), opacity=0})

    -- 当前的怪物信息
    local curBossInfo = acJjjgVoApi:getCurMonsterInfo()

    -- 怪物头像
    local bossType = curBossInfo and curBossInfo[1] or 1
    local headPic = "ac_jjjg_iconBoss"..bossType.."1.png"
    local headIcon = G_addSp(topContainer, ccp(220, G_SH-200), headPic, {scale=1, anchorCcp=ccp(0.5, 0), childNum=3})
    self.headIcon = headIcon
    -- 等级、名字
    local bossLv = curBossInfo and curBossInfo[2] or 1
    local lvLb = G_addLb(topContainer, ccp(headIcon:getPositionX()+G_getW(headIcon)/2+5, headIcon:getPositionY()+G_getH(headIcon)/2), G_LV()..bossLv.." "..getlocal("ac_jjjg_bossName"..bossType), G_getLS(20,18), {anchorCcp=ccp(0, 0), childNum=2})

    -- 血量进度条
    local barX, barY = G_SW-265, G_SH-185
    local mCfg = acJjjgVoApi:getMonsterCfgByType(bossType)
    local maxBlood = mCfg.mhp -- 总血量
    local curBlood = curBossInfo and curBossInfo[3] or maxBlood -- 当前血量
    local per = math.max(0, curBlood/maxBlood)*100
    AddProgramTimer(topContainer,ccp(barX, barY),111,12,"","ac_jjjg_bloodBarBg.png","ac_jjjg_bloodBar.png",131,1,1,nil,18)
    local bloodBar = topContainer:getChildByTag(111)
    bloodBar=tolua.cast(bloodBar,"CCProgressTimer")
    bloodBar:setPercentage(per)

    local progressLb=tolua.cast(bloodBar:getChildByTag(12),"CCLabelTTF")
    progressLb:setString(getlocal("ac_redbagback_lb3", {curBlood, maxBlood}))
    progressLb:setPositionY(G_getH(bloodBar)/2+3)

    self.bloodBar = bloodBar
    self.bloodBarLb = progressLb
    -- 剩余血量百分比展示
    local leftBloodPer = string.format("%.2f",per)
    self.bloodBarPerLb = G_addLb(topContainer, ccp(barX+G_getW(bloodBar)/2+10, barY), getlocal("ac_ghost_lb3",{leftBloodPer}), G_getLS(20,18), {anchorCcp=ccp(0, 0.5), childNum=3})

    -- 左下角怪物图标
    local mInfo = acJjjgVoApi:getCurMonsterInfo()
    local monsterIconY = 30
    local function showMInfoSD() -- 怪物信息
        local function closeCallBack() -- 相关刷新
            -- 刷新按钮上的红点
            if self.redSp and tolua.cast(self.redSp, "CCSprite") then
                local hasTaskR = acJjjgVoApi:checkHasTaskR()
                self.redSp:setVisible(hasTaskR==true)
            end        
        end
        acJjjgVoApi:showAttackReward(self.layerNum+1, mInfo[1] or 1, closeCallBack, mInfo[2] or 1)
    end
    local iconFrame = G_addSp(topContainer, ccp(0, monsterIconY), "ac_jjjg_bossHeadBg.png", {anchorCcp=ccp(0, 0), childNum=2, touchNum=6, layerNum=self.layerNum, callFun=showMInfoSD})
    local bIcon = G_addSp(iconFrame, getCenterPoint(iconFrame), "ac_jjjg_iconB"..(mInfo[1] or 1)..".png", {anchorCcp=ccp(0.5, 0.5), childNum=1})

    if self.redSp and tolua.cast(self.redSp, "CCSprite") then
        -- 判断有没有任务奖励
        local hasTaskR = acJjjgVoApi:checkHasTaskR()
        self.redSp:setVisible(hasTaskR==true)
    end
end

function acJjjgDialog:addTopBtn()
    self.topBtnLayer = CCLayer:create()
    self.topBtnLayer:setAnchorPoint(ccp(0,0))
    self.topBtnLayer:setPosition(0, G_SH-440)
    self.bgLayer:addChild(self.topBtnLayer, 4)

    local topBtnContainer = G_addScale9Sp(self.topBtnLayer, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(240, 240), {anchorCcp=ccp(0, 0), opacity=0})

    local btnPicData = {
        "ac_jjjg_boxIcon.png", -- 幸运宝箱
        "ac_jjjg_btnRank.png", -- 今日排名
        "ac_jjjg_scoreIcon.png", -- 个人总积分
    }

    local function btnTouch(tag, obj)
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if tag == 1 then -- 幸运宝箱预览界面
            acJjjgVoApi:showBoxRewardSD(self.layerNum+1)
        elseif tag == 2 then -- 排行榜界面
            acJjjgVoApi:showRankDialog(self.layerNum+1)
        elseif tag == 3 then
            acJjjgVoApi:showAttackReward(self.layerNum+1, 3)
        end
    end

    local btnBeginY = 0
    local btnX = 30
    local lbX = 50
    local lbX1 = 65
    local lbY = 50
    local lbSize = G_getLS(18,16)
    local bgPic = "ac_jjjg_scoreBg.png"
    local appear = acJjjgVoApi:getAcVo().appear
    if appear == 3 then
        bgPic = "ac_jjjg_scoreBg_v3.png"
    end
    for i = 1, 3, 1 do
        -- 按钮底图
        local btnBg = G_addSp(topBtnContainer, ccp(0, btnBeginY), bgPic,{scale=1, anchorCcp=ccp(0, 0)})
        -- 按钮图标
        local touchIcon = G_addBtn(btnBg, self.layerNum, ccp(btnX, G_getH(btnBg)/2), "", btnPicData[i], btnPicData[i], btnTouch, {anchorCcp=ccp(0.5, 0.5), tag=i, childNum=3})
        if i == 1 then
            self.boxEffSp = G_addOneEff(touchIcon, ccp(G_getW(touchIcon)/2, G_getH(touchIcon)/2+10), 9, "ac_jjjg_Eff_box_", {startIdx=0, scale=1.4, delay = 0.1, childNum=3, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}})
            local descLb1 = G_addLb(btnBg, ccp(lbX, lbY), getlocal("ac_jjjg_timeLeft"), lbSize, {anchorCcp=ccp(0, 0), childNum=2})

            -- 宝箱进度条
            local curNum = acJjjgVoApi:getBoxPer()
            local needNum = acJjjgVoApi:getAcCfg("boxList")[1].need1
            local per = math.min(1, curNum/needNum)*100

            local barX, barY = lbX1+40, 17
            AddProgramTimer(btnBg,ccp(barX, barY),111,12,"","ac_jjjg_boxBarBg.png","ac_jjjg_boxBar.png",131,1,1,nil,lbSize-1)
            local boxBar = btnBg:getChildByTag(111)
            boxBar=tolua.cast(boxBar,"CCProgressTimer")
            boxBar:setPercentage(per)
            self.boxBar = boxBar

            local boxBarBg = btnBg:getChildByTag(131)
            self.boxBarBg = boxBarBg
        
            local progressLb=tolua.cast(boxBar:getChildByTag(12),"CCLabelTTF")
            progressLb:setString(getlocal("ac_redbagback_lb3", {math.min(needNum, curNum), needNum}))

            -- 开启倒计时
            local leftTime = acJjjgVoApi:getBoxAppearLeftTime()
            local timeStr = GetTimeStrForFleetSlot(leftTime)
            self.leftTimeLb = G_addLb(btnBg, ccp(lbX1, G_getH(btnBg)-10), timeStr, lbSize-1, {anchorCcp=ccp(0, 1), childNum=2})

            if curNum >= needNum then
                self.boxBar:setPositionY(99999)
                self.boxBarBg:setPositionY(99999)
                if self.boxEffSp and tolua.cast(self.boxEffSp, "CCSprite") then
                    self.boxEffSp:setVisible(true)
                end
            else
                if leftTime > 0 then
                    self.boxBar:setPositionY(barY)
                    self.boxBarBg:setPositionY(barY)
                else
                    self.boxBar:setPositionY(99999)
                    self.boxBarBg:setPositionY(99999)
                end
                if self.boxEffSp and tolua.cast(self.boxEffSp, "CCSprite") then
                    self.boxEffSp:setVisible(false)
                end
            end
        elseif i == 2 then
            -- 今日排名
            local todayRankNum = acJjjgVoApi:getSelfRank()
            local rankStr = getlocal("dimensionalWar_out_of_rank")
            if todayRankNum ~= -1 then
                rankStr = todayRankNum
            end
            G_addLb(btnBg, ccp(lbX, lbY), getlocal("ac_jjjg_todayRank"), lbSize, {anchorCcp=ccp(0, 0), childNum=2})

            -- 排名值
            self.todayRankLb = G_addLb(btnBg, ccp(lbX1, G_getH(btnBg)/2), rankStr, lbSize, {anchorCcp=ccp(0, 0.5), childNum=2})

            self.numberBg1 = btnBg
        elseif i == 3 then
            -- 今日伤害
            local descLb1 = G_addLb(btnBg, ccp(lbX, lbY), getlocal("ac_jjjg_totalScore"), lbSize, {anchorCcp=ccp(0, 0), childNum=2})
            local totalScore = acJjjgVoApi:getTodayDmg() -- 累计伤害值
            self.totalScoreLb = G_addLb(btnBg, ccp(lbX1, G_getH(btnBg)/2), FormatNumber(totalScore), lbSize, {anchorCcp=ccp(0, 0.5), childNum=2})

            self.numberBg2 = btnBg
        end

        btnBeginY = btnBeginY + 80
    end
end

-- 刷新排名展示以及积分展示
function acJjjgDialog:refreshTopBtnInfo()

    if self.numberBg1 then -- 今日排名
        local function showEnd()        
            if self.todayRankLb and tolua.cast(self.todayRankLb, "CCLabelTTF") then
                local todayRankNum = acJjjgVoApi:getSelfRank()
                local rankStr = getlocal("dimensionalWar_out_of_rank")
                if todayRankNum ~= -1 then
                    rankStr = todayRankNum
                end
                local itemCostNum = acJjjgVoApi:getTotalDmgNum()
                self.todayRankLb:setString(rankStr)
            end        
        end
        G_addOneEff(self.numberBg1, ccp(28, G_getH(self.numberBg1)/2), 6, "ac_jjjg_Eff_score_", {startIdx=0, delay = 0.1, childNum=3, anchorCcp=ccp(0, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=showEnd})
    end

    if self.numberBg2 then -- 今日伤害
        local function showEnd2()
            if self.totalScoreLb and tolua.cast(self.totalScoreLb, "CCLabelTTF") then
                local totalScore = acJjjgVoApi:getTodayDmg() -- 累计伤害值
                self.totalScoreLb:setString(FormatNumber(totalScore))
            end 
        end
        G_addOneEff(self.numberBg2, ccp(28, G_getH(self.numberBg2)/2), 6, "ac_jjjg_Eff_score_", {startIdx=0, delay = 0.1, childNum=3, anchorCcp=ccp(0, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=showEnd2})
    end

    if self.boxBar and tolua.cast(self.boxBar,"CCProgressTimer") then
        local curNum = acJjjgVoApi:getBoxPer()
        local needNum = acJjjgVoApi:getAcCfg("boxList")[1].need1
        local per = math.min(1, curNum/needNum)*100

        self.boxBar:setPercentage(per)

        local progressLb=tolua.cast(self.boxBar:getChildByTag(12),"CCLabelTTF")
        progressLb:setString(getlocal("ac_redbagback_lb3", {math.min(needNum, curNum), needNum}))
    end
end

-- boss形象
function acJjjgDialog:addBossSp()
    if self.battleBg and self.battleBg:getChildByTag(111) then
        local sp = self.battleBg:getChildByTag(111)
        sp:removeFromParentAndCleanup(true)
        sp = nil
    end
    local bossSpBg = G_addScale9Sp(self.battleBg, ccp(G_SW-120, G_SH - 300 - 80), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(150, 150), {anchorCcp=ccp(0.5, 0.5), childNum = 1} )
    bossSpBg:setOpacity(0)
    bossSpBg:setTag(111)
    local vo=acJjjgVoApi:getAcVo()
    local bossPic

    local curBossInfo = acJjjgVoApi:getCurMonsterInfo()
    local bossType = curBossInfo and curBossInfo[1] or 1
    local bossSp
    if bossType == 1 then -- 章鱼
        if vo and vo.appear == 3 then
            bossSp = G_addSp(bossSpBg, ccp(G_getW(bossSpBg)/2, G_getH(bossSpBg)/2), "ac_jjjg_boss3_v3.png", {anchorCcp=ccp(0.5, 0.5), childNum=2})
        else
            require ("luascript/script/game/gamemodel/activity/acHglxVoApi")
            bossSp = acHglxVoApi:getBossEff(bossSpBg, ccp(G_getW(bossSpBg)/2+100, G_getH(bossSpBg)/2))
            bossSp:setScale(0.8)
        end
    elseif bossType == 2 then -- 海妖
        bossPic = "ac_hglx_small_boss1.png"
        if vo and vo.appear == 3 then
            bossPic = "ac_jjjg_boss2_v3.png"
        end
        bossSp = CCSprite:createWithSpriteFrameName(bossPic)
        bossSp:setAnchorPoint(ccp(0.5, 0.5))
        if vo and vo.appear == 3 then
        else
            bossSp:setRotation(-15)
        end
        bossSp:setScale(1)
        bossSp:setPosition(ccp(G_getW(bossSpBg)/2, G_getH(bossSpBg)/2))
        bossSpBg:addChild(bossSp, 2)
    elseif bossType == 3 then -- 哥斯拉
        bossPic = "ac_hglx_big_boss1.png"
        if vo and vo.appear == 3 then
            bossPic = "ac_jjjg_boss1_v3.png"
        end
        bossSp = CCSprite:createWithSpriteFrameName(bossPic)
        bossSp:setAnchorPoint(ccp(0.5, 0.5))
        -- bossSp:setRotationY(180)
        bossSp:setScale(1)
        bossSp:setPosition(ccp(G_getW(bossSpBg)/2, G_getH(bossSpBg)/2))
        bossSpBg:addChild(bossSp, 2)
    end

    local function addWater(sx, sy, scale)
        local frame
        local animArr = CCArray:create()
        for i = 1, 3 do
            for kk = 1, 7 do
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("ac_hglx_sb"..kk..".png")
                if frame then
                    animArr:addObject(frame)
                end
            end
        end
        local dotSp = CCSprite:createWithSpriteFrameName("ac_hglx_sb1.png")
        dotSp:setPosition(ccp(sx, sy))
        dotSp:setScale(scale)
        dotSp:setAnchorPoint(ccp(0.5, 0.5))
        local animation = CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.12)
        local animate = CCAnimate:create(animation)
        dotSp:runAction(CCRepeatForever:create(animate))
        bossSp:addChild(dotSp, -1)
        
    end

    local addy = G_getH(bossSp)
    local waterPos = {
        {},
        {
            {52, addy - 211, 0.6},
            {135, addy - 258, 0.6},
            {370, addy - 322, 0.6},
            {420, addy - 235, 0.6},
            {520, addy - 181, 0.6},
            {363, addy - 106, 0.6},
        },
        {
            {352, addy - 283, 1},
            {428, addy - 199, 1},
            {259, addy - 409, 1},
            {97, addy - 326, 1},
        }
    }
    if vo and vo.appear == 3 then
        waterPos[1]={
            {27, addy - 210, 0.6},
            {135, addy - 215, 1},
            {130, addy - 165, 0.5},
            {470, addy - 247, 0.5},
        }
        waterPos[2]={
            {85, addy - 283, 0.6},
            {200, addy - 345, 0.6},
            {368, addy - 420, 0.6},
            {580, addy - 305, 0.6},
            {605, addy - 215, 0.6},
            {470, addy - 90, 0.6},
            {238, addy - 125, 0.6},
        }
        waterPos[3]={
            {535, addy - 335, 1},
            {580, addy - 260, 1},
            {405, addy - 475, 1},
            {215, addy - 395, 1},
        }
    end
    local posCfg
    if bossType == -1 then
        posCfg = waterPos[1]
    elseif bossType == 3 or bossType == 2 then
        posCfg = waterPos[bossType]
    end
    if posCfg then
        for k, v in pairs(posCfg) do
            addWater(v[1], v[2], v[3])
        end
    end
    self.bossSp = bossSp

    self.curShowType = bossType
end

-- 海怪以及战舰群展示部分
function acJjjgDialog:addBossContent()
    -- 当前的怪物信息
    local curBossInfo = acJjjgVoApi:getCurMonsterInfo()
    local bossType = curBossInfo and curBossInfo[1] or 1

    local battleBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), opacity=0, childNum=2})
    self.battleBg = battleBg

    -- 怪兽图片
    self:addBossSp()

    -- 船
    local shipSpBg = G_addScale9Sp(battleBg, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(150, 150), {anchorCcp=ccp(0.5, 0.5), childNum = 1} )
    local showShipInfo = {
        {ccp(160, 360), 1.4, 10165}, -- 中间的大船
        {ccp(120, 470), 0.4, 10004}, 
        {ccp(220, 455), 0.4, 10001}, 
        {ccp(310, 465), 0.4, 10021}, 
        {ccp(375, 390), 0.5, 10013}, 
        {ccp(340, 305), 0.5, 10015}, 
        {ccp(280, 230), 0.4, 10043},
        {ccp(185, 260), 0.4, 10043}
    }

    local tankRippleScale = {[1] = 1, [2] = 1, [4] = 1, [8] = 1.5}
    for k, v in pairs(showShipInfo) do
        local touchSp, resInfo
        local tankId = v[3]
        local tankFrameName,showSkinFlag=boatSkinVoApi:getFleetPicWithSkin(1, "a"..tankId, nil, true)
        if showSkinFlag==true then
            resInfo = boatSkinVoApi:loadInfoSkinPlist("a"..tankId)
        else
            local fleetId = tonumber(tankId)
            local fid = GetTankOrderByTankId(fleetId)
            local plist = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.plist"
            local png = "boatImage/pressedPkg/newBoat/boat"..fid.."Image.png"
            spriteController:addPlist(plist)
            spriteController:addTexture(png)
            resInfo = {plist=plist,png=png}
        end
        self.listTb[k] = resInfo
    
        local touchSp = G_addSp(shipSpBg, v[1], tankFrameName, {anchorCcp=ccp(0.5, 0.5), childNum=3})
        touchSp:setScale(v[2])
        touchSp:setFlipX(true)

        local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
        particleS:setPositionType(kCCPositionTypeGrouped)
        particleS:setPosition(v[1])
        shipSpBg:addChild(particleS, 2)
        particleS:setScale(tankRippleScale[tonumber(tankCfg[tankId].type)]*(v[2]+0.2))
        particleS:setRotation(135)
    end
end

-- 奖励缩略展示部分
function acJjjgDialog:addRewardLogMini()
    self.bossRewardBg = CCLayer:create()
    self.bossRewardBg:setAnchorPoint(ccp(0,0))
    self.bossRewardBg:setPosition(0, 0)
    self.bgLayer:addChild(self.bossRewardBg, 4)
    
    local rewardContainer = G_addScale9Sp(self.bossRewardBg, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0, 0), opacity=0})
    self.rewardContainer = rewardContainer
    -- 获取的奖励展示
    local function showRLogSD() -- 奖励获得记录
        acJjjgVoApi:showRewardLogSD(self.layerNum+1)
    end
    local rBg = G_addSp(rewardContainer, ccp(25, 30), "ac_jjjg_iconBotBg.png", {anchorCcp=ccp(0, 0), childNum=1, touchNum=5, layerNum=self.layerNum, callFun=showRLogSD})

    local noRLb = G_addLb(rBg, getCenterPoint(rBg), getlocal("platWar_noRecord"), G_getLS(20,18), {anchorCcp=ccp(0.5, 0.5)})
    noRLb:setVisible(false)
    self.noRLb = noRLb

    local showRInfo = self:getShowRData()
    local len = SizeOfTable(showRInfo)

    -- 刷新奖励信息
    if len > 0 then
        noRLb:setVisible(false)
        -- 奖励展示
        local maxRSize = 4
        local iconSize = 55
        local beginX = 363-35+10
        if (len < maxRSize) then
            beginX = beginX - (maxRSize-len)*(iconSize+5)
        end
        local iconY = 63
        for i = 1, maxRSize, 1 do
            if showRInfo[i] and i <= maxRSize then
                local rIcon, scale = G_getItemIcon(showRInfo[i], iconSize, false)
                rIcon:setAnchorPoint(ccp(1, 0.5))
                rIcon:setPosition(ccp(beginX, iconY))
                rIcon:setTouchPriority(-(self.layerNum-1)*20-4)
                self.rewardContainer:addChild(rIcon, 2)

                local rNumLb = G_addLb(rIcon, ccp(G_getW(rIcon)-5, 5), "x"..FormatNumber(showRInfo[i].num), G_getLS(20,18), {anchorCcp=ccp(1, 0)})
                rNumLb:setScale(1/scale)

                beginX = beginX - (iconSize+5)

                table.insert(self.showIconTb, 1, rIcon)
            end
        end
    else
        noRLb:setVisible(true)
    end
end

-- 初始化左下角展示的奖励数据
function acJjjgDialog:initRShow(callBack)
    local maxRSize = 4
    local function reqCallBack(report)
        if G_checkCanRrefreshAfterRequest(self) == true then
            local len = SizeOfTable(report)
            if len > 0 then
                -- 最新获得的四个奖励
                for i = 1, len, 1 do
                    local rInfo = report[i][3] 
                    for k, v in pairs(rInfo) do
                        if SizeOfTable(self.showRData) < maxRSize then
                            table.insert(self.showRData, FormatItem(v)[1])
                        end
                    end
                    if SizeOfTable(self.showRData) >= maxRSize then
                        do break end
                    end
                end
            end

            if callBack then
                callBack()
            end
        end
    end

    acJjjgVoApi:getRewardLog(reqCallBack)
end

function acJjjgDialog:getShowRData()
    return self.showRData
end

function acJjjgDialog:addShowRData(rInfo)
    table.insert(self.showRData, 1, rInfo)
end

function acJjjgDialog:delShowRData(idx)
    table.remove(self.showRData, idx)
end

-- 进攻按钮
function acJjjgDialog:addAttackCost()
    if self.botBg then
        self.botBg:removeFromParentAndCleanup(true)
        self.botBg = nil
    end
    self.botBg = CCLayer:create()
    self.botBg:setAnchorPoint(ccp(0,0))
    self.botBg:setPosition(390, 0)
    self.bgLayer:addChild(self.botBg, 5)
    
    local bottomFrame = G_addScale9Sp(self.botBg, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(250, 300), {anchorCcp=ccp(0, 0), opacity=0})
    local ownPNum = acJjjgVoApi:getPropNum()
    -- 进攻按钮
    local attackBtnY = 165
    local attackBtn, attackMenu
    local function drawFunc()
        if math.abs(G_getCurDeviceMillTime()-base.setWaitTime)<=1000 then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        -- attackBtn:runAction(CCRepeatForever:create(G_getActionSequence({CCScaleTo:create(1/30*2, 0.8), CCScaleTo:create(1/30*4, 1)})))
        -- 

        local ownPNum = acJjjgVoApi:getPropNum()
        -- 道具不够
        if ownPNum < self.attackNum then
            G_showTipsDialog(getlocal("ac_gpsj_lb8", {self.costProp.name}))
            do return end
        end

        -- 进攻
        local function attackCallBack(retData, getR)
            -- 播放进攻动画
            if G_checkCanRrefreshAfterRequest(self) == true then
                self:playAttackEff(retData, getR)
            end
        end

        local function attack()
            acJjjgVoApi:attack(self.attackNum, attackCallBack)
        end
        attackBtn:runAction(G_getActionSequence({CCScaleTo:create(1/30*2, 0.8), CCScaleTo:create(1/30*4, 1), CCCallFunc:create(attack)}))
    end
    local appear = acJjjgVoApi:getAcVo().appear
    local btnStr = "ac_jjjg_btnAttack.png"
    if appear > 1 then
        btnStr = "ac_jjjg_btnAttack_v" .. appear .. ".png"
    end
    attackBtn, attackMenu = G_addBtn(bottomFrame, self.layerNum, ccp(120, attackBtnY), getlocal("city_info_attack"), btnStr, btnStr, drawFunc, {anchorCcp=ccp(0.5, 0.5), lbTag=111, childNum=1})
    local btnLb = tolua.cast(attackBtn:getChildByTag(111),"CCLabelTTF")
    btnLb:setAnchorPoint(ccp(0.5, 0))
    btnLb:setPositionY(G_getH(attackBtn)/2)

    if appear == 3 then
        G_addSp(attackBtn, ccp(G_getW(attackBtn)/2, 35), "ac_jjjg_btnAttack_dec.png", {anchorCcp=ccp(0.5, 0.5), childNum=4})
    end

    -- 进攻按钮上的动画
    local btnEffStr = "ac_jjjg_Eff_btn_"
    if appear == 3 then
        btnEffStr = "ac_jjjg_btnEff_v"..appear.."_"
    end
    G_addOneEff(attackBtn, getCenterPoint(attackBtn), 7, btnEffStr, {startIdx=0, delay = 0.2, childNum=3, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}})
    -- 消耗道具数量
    local costBg = G_addSp(attackBtn, ccp(75, G_getH(attackBtn)/2-15), "ac_jjjg_costBg.png", {anchorCcp=ccp(0, 1), childNum=1})
    local costSp = G_getItemIcon(self.costProp, 40, false, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    costSp:setAnchorPoint(ccp(0, 0.5))
    costSp:setPosition(ccp(-20, G_getH(costBg)/2))
    costBg:addChild(costSp, 1)

    local costNumLb = G_addLb(costBg, ccp(costSp:getPositionX()+50, costSp:getPositionY()), self.attackNum, G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
    if ownPNum < self.attackNum then
        costNumLb:setColor(G_ColorRed)
    end

    -- 道具拥有数量
    local iconY = attackBtnY - G_getH(attackBtn)/2 - 2
    local numOwnBg = G_addSp(bottomFrame, ccp(60, iconY), "ac_jjjg_line.png", {anchorCcp=ccp(0, 1), childNum=1})
    local icon = G_getItemIcon(self.costProp, 50, true, self.layerNum, nil, nil, nil, nil, nil, nil, nil, nil, nil, nil, 1)
    icon:setAnchorPoint(ccp(0, 0.5))
    icon:setPosition(ccp(-5, G_getH(numOwnBg)/2))
    icon:setTouchPriority(-(self.layerNum-1)*20-6)
    numOwnBg:addChild(icon, 1)

    local ownNum = G_addLb(numOwnBg, ccp(icon:getPositionX()+60, icon:getPositionY()), FormatNumber(ownPNum), G_getLS(20,18), {anchorCcp=ccp(0,0.5), childNum=2})
    local maxAttNum = acJjjgVoApi:getMaxAttNum()

    -- 获取途径的加号
    local function addGetBtn(parent, btnPos)
        local function buyItemFunc(tag, obj)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            -- 道具获取途径
            self:showGetSD()
        end
        local buyBtn = G_addBtn(parent, self.layerNum, btnPos, "", "newUI_plusBtn.png", "newUI_plusBtn.png", buyItemFunc, {anchorCcp=ccp(0.5, 0.5), scale=1, touchNum=4})
    end
    addGetBtn(numOwnBg, ccp(G_getW(numOwnBg)-10, G_getH(numOwnBg)/2))

    -- 切换进攻次数的按钮
    local btnX1, btnY1 = G_getW(bottomFrame)-35, 115
    local switchLb
    local function switchFunc()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local tempNum = 1
        if self.attackNum == 1 then
            tempNum = maxAttNum
        elseif self.attackNum == maxAttNum then
            tempNum = 1
        end

        switchLb:setString(getlocal("fireLand_bloodNum", {self.attackNum}))

        self.attackNum = tempNum

        local ownPNum = acJjjgVoApi:getPropNum()
        if ownPNum < self.attackNum then
            costNumLb:setColor(G_ColorRed)
        else
            costNumLb:setColor(G_ColorWhite)
        end
    
        costNumLb:setString(self.attackNum)

        local vo = acJjjgVoApi:getAcVo()
        local numKey = "ac_jjjg_attackNum"..(vo and vo.st or 0)
        G_commonStringSave2(numKey, tostring(self.attackNum))
    end
    local btnSwitchNum = G_addBtn(bottomFrame, self.layerNum, ccp(btnX1, btnY1), "", "ac_jjjg_btnSwitch.png", "ac_jjjg_btnSwitch.png", switchFunc, {anchorCcp=ccp(0.5, 0.5), scale=1, childNum=2, touchNum=5})
    local targetNum = 1
    if self.attackNum == 1 then
        targetNum = maxAttNum
    elseif self.attackNum == maxAttNum then
        targetNum = 1
    end

    switchLb = G_addLb(btnSwitchNum, ccp(G_getW(btnSwitchNum)*0.5, G_getH(btnSwitchNum)/2-30), getlocal("fireLand_bloodNum", {targetNum}), G_getLS(20,18), {anchorCcp=ccp(0.5,0.5), childNum=2})
end

-- 弹出获取途径的弹板
function acJjjgDialog:showGetSD()
    require "luascript/script/game/scene/gamedialog/activityAndNote/acFhjtbGetDiceSD"
    local td = acFhjtbGetDiceSD:new()
    local wayTb = acJjjgVoApi:getAcCfg("from")
    local function closeCallBack()
        self:addAttackCost()
    end
    local params = {closeCallBack = closeCallBack,layerNum = self.layerNum+1, titleStr = getlocal("tactical_getWay"), width = 540, height = 730, dataTb={acType="jjjg", wayTb=wayTb, noTouch=true}}
    local vo=acJjjgVoApi:getAcVo()
    if vo and vo.appear == 3 then
        params.bkg="panelBgSD_Christmas.png"
		params.bottomDeco="Christmas2023"
		params.closeBtnPic = "btnClose_SD.png"
    end
    td:init(params)
end

-- 道具移动的动画
function acJjjgDialog:addIconMoveEff(getR) -- 先获得的奖励在最左边，最后获得的奖励在最右边
    local showRData = acJjjgDialog:getShowRData() -- 第一条数据是最新获得的奖励
    -- self.showIconTb 当前已经展示的图标
    local oldLen = #self.showIconTb -- 原有长度
    local newLen = oldLen + (#getR) -- table新长度

    local iconSize = 55
    local maxShowNum = 4
    local beginX = 363-35+10 -- 右侧第一个图标的位置

    local iconY = 63
    -- 需要展示的图标
    local startPos = ccp(G_SW-150, G_SH-80 - 300) -- 开始移动的位置（怪身上）
    local newIconTb = {}
    local delay = 0
    if self.noRLb and tolua.cast(self.noRLb, "CCLabelTTF") then
        self.noRLb:setVisible(newLen <= 0)
    end
    for k, v in pairs(getR) do
        local rIcon, scale = G_getItemIcon(v, iconSize, false)
        rIcon:setAnchorPoint(ccp(1, 0.5))
        rIcon:setPosition(ccp(startPos.x, startPos.y))
        rIcon:setTouchPriority(-(self.layerNum-1)*20-4)
        self.rewardContainer:addChild(rIcon, 1)

        local rNumLb = G_addLb(rIcon, ccp(G_getW(rIcon)-5, 5), "x"..FormatNumber(v.num), G_getLS(18,18), {anchorCcp=ccp(1, 0)})
        rNumLb:setScale(1/scale)

        rIcon:setVisible(false)

        local function moveEnd()
            table.insert(self.showIconTb, 1, rIcon)

            local len = #self.showIconTb
            local delay2 = 0
            for i = len, 1, -1 do
                local tarPos = ccp(beginX-((i-1)*(iconSize+5)), iconY)
                local function removeFunc()
                end
                self.showIconTb[i]:runAction(G_getActionSequence({CCDelayTime:create(0), CCMoveTo:create(0.1, tarPos), CCCallFuncN:create(removeFunc)}))
            end
        end
        local function show()
            rIcon:setVisible(true)
        end
        rIcon:runAction(G_getActionSequence({CCDelayTime:create(delay), CCCallFuncN:create(show), CCMoveTo:create(0.1, ccp(beginX+(iconSize+5), iconY)), CCCallFuncN:create(moveEnd)}))

        -- local acArr1 = CCArray:create()
        -- local showDelay = CCDelayTime:create(delay+(k-1)*0.5)
        -- acArr1:addObject(showDelay)
        -- acArr1:addObject(CCCallFuncN:create(show))
        -- -- 曲线运动
        -- local endPos1 = ccp(beginX+(iconSize+5), iconY)
        -- local bezier1=ccBezierConfig()
        -- bezier1.endPosition=endPos1
        -- bezier1.controlPoint_1=ccp(startPos.x+70,startPos.y-120)
        -- bezier1.controlPoint_2=ccp(startPos.x+70,startPos.y-120)
        -- local bezierForward1=CCBezierTo:create(0.5, bezier1)
        -- acArr1:addObject(bezierForward1)

        -- acArr1:addObject(CCCallFuncN:create(moveEnd))
        -- local seq = CCSequence:create(acArr1)
        -- rIcon:runAction(CCRepeatForever:create(seq))

        delay = delay + 0.1
    end
end

-- 进攻动画
function acJjjgDialog:playAttackEff(retSData, getR)
    local oldMInfo = acJjjgVoApi:getCurMonsterInfo()
    local newMInfo = retSData and retSData.m or {}
    -- 伤害信息
    local attackInfo = retSData.attackinfo
    local lifesub = 0 -- 累计造成的伤害
    local isdead = false -- 目前的怪物是否已经死亡
    local attackNum = #attackInfo

    -- 旧的血量百分比
    local bTypeOld = oldMInfo and oldMInfo[1] or 1
    local bCfgOld = acJjjgVoApi:getMonsterCfgByType(bTypeOld)
    local maxBloodOld = bCfgOld.mhp -- 总血量
    local curBloodOld = oldMInfo and oldMInfo[3] or maxBloodOld -- 当前血量
    local perOld = math.max(0, curBloodOld/maxBloodOld)*100


    for k, v in pairs(attackInfo) do
        if v[2] then
            lifesub = lifesub + v[2]
        end
    end

    if self.curShowType and newMInfo and newMInfo[1] then
        if self.curShowType ~= newMInfo[1] then
            isdead = true
        end
    end

    if G_checkCanRrefreshAfterRequest(self) == true then
        local aimPos
        -- 进攻动画
        if self.effBg then
            self.effBg:removeFromParentAndCleanup(true)
            self.effBg = nil
        end
        local function stopEff()

            if self.effBg then
                self.effBg:stopAllActions()
                self.effBg:removeFromParentAndCleanup(true)
                self.effBg = nil
            end

            -- if self.bloodBar then
            --     self.bloodBar:stopAllActions()
            -- end

            if isdead == true then -- todo
                -- self:addBossSp()
                -- 怪物死亡动画
                if self.bossSp then
                    local function effEnd()
                        self.headIcon:setOpacity(0)
                        -- 怪物头像上的动画
                        local headPic = "ac_jjjg_iconBoss"..(oldMInfo[1]).."2.png"
                        local grayIcon = G_addSp(self.headIcon, getCenterPoint(self.headIcon), headPic, {scale=1, anchorCcp=ccp(0.5, 0.5), childNum=3})

                        G_addSp(grayIcon, getCenterPoint(grayIcon), "ac_jjjg_dieBg.png", {scale=1, anchorCcp=ccp(0.5, 0.5), childNum=1})
                        local function showDieEffEnd()
                            if grayIcon then
                                grayIcon:removeAllChildrenWithCleanup(true)
                                grayIcon = nil
                            end
                            self:addBossSp()
                        end
                        G_addOneEff(grayIcon, getCenterPoint(grayIcon), 3, "ac_jjjg_Eff_die", {startIdx=0, scale=1, delay = 0.1, childNum=10, anchorCcp=ccp(0.5, 0.5), blendInfo={GL_SRC_ALPHA,GL_ONE}, isOne=true, callBack=showDieEffEnd})
                    end
                    effEnd()
                    -- self.bossSp:runAction(G_getActionSequence({CCFadeTo:create(1,255*0.3), CCMoveTo:create(1, ccp(self.bossSp:getPositionX(), self.bossSp:getPositionY()+20)), CCCallFunc:create(effEnd)}))
                else
                    self:addBossSp()
                end
            else
                -- self:refreshTopContent()
            end

            -- 清除掉多余的奖励图标
            local len = #self.showIconTb
            local maxIconNum = 4
            for i = len, 1, -1 do
                if i > maxIconNum and self.showIconTb[i] then
                    self.showIconTb[i]:removeFromParentAndCleanup(true)
                    self.showIconTb[i]=nil
                    table.remove(self.showIconTb, i)
                else
                end
            end
        end

        local function refreshInfo()
            acJjjgVoApi:updateData(retSData)

            self:addAttackCost()
            self:refreshTopBtnInfo()

            self:addIconMoveEff(getR)
        end

        local function subLifeEff()
            if retSData and retSData.reward and G_isLongLanguage() == false then
                FormatItem2(retSData.reward, false, true)
            end

            -- 刷新血量进度条
            local bType = newMInfo and newMInfo[1] or 1
            local bCfg = acJjjgVoApi:getMonsterCfgByType(bType)
            local maxBlood = bCfg.mhp -- 总血量
            local curBlood = newMInfo and newMInfo[3] or maxBlood -- 当前血量
            local per = math.max(0, curBlood/maxBlood)*100

            if per >= perOld then -- 出现了新怪
                local progressFromTo = CCProgressFromTo:create(0.5, self.bloodBar:getPercentage(), 0)
                local progressFromTo2 = CCProgressFromTo:create(0.5, 100, per)
                local progressCallFunc = CCCallFunc:create(function()
                    self.bloodBarLb:setString(getlocal("ac_redbagback_lb3", {curBlood, maxBlood}))
    
                    local leftBloodPer = string.format("%.2f",per)
                    self.bloodBarPerLb:setString(getlocal("ac_ghost_lb3",{leftBloodPer}))
    
                    self:refreshTopContent()
                end)
                self.bloodBar:runAction(G_getActionSequence({progressFromTo, progressFromTo2, progressCallFunc}))
            else
                local progressFromTo = CCProgressFromTo:create(0.5, self.bloodBar:getPercentage(), per)
                local progressCallFunc = CCCallFunc:create(function()
                    self.bloodBarLb:setString(getlocal("ac_redbagback_lb3", {curBlood, maxBlood}))
    
                    local leftBloodPer = string.format("%.2f",per)
                    self.bloodBarPerLb:setString(getlocal("ac_ghost_lb3",{leftBloodPer}))
    
                    self:refreshTopContent()
                end)
                self.bloodBar:runAction(CCSequence:createWithTwoActions(progressFromTo, progressCallFunc))    
            end

            -- 刷新滚动伤害信息
            self.lastRefreshTime = base.serverTime
            self.refreshTicker = 0
            acJjjgVoApi:setLastAttackTime(base.serverTime)
            self.lastAttackTime = base.serverTime
            if self.attackBg then
                self.attackBg:removeAllChildrenWithCleanup(true)
            end
            -- 增加伤害数据
            acJjjgVoApi:addAttackData({playerVoApi:getPlayerName(), lifesub, playerVoApi:getUid()})
            -- for k, v in pairs(attackInfo) do
            --     acJjjgVoApi:addAttackData({playerVoApi:getPlayerName(), v[2], playerVoApi:getUid()})
            -- end
            self:refreshAttackShow()

            if lifesub > 0 then
                local subLifeLb = GetBMLabel(-lifesub, G_FontSrcDouble, 30)
                subLifeLb:setAnchorPoint(ccp(0.5, 0.5))

                local function addSubLife(pos, sp, bj)
                    stopEff()

                    sp:setPosition(pos)
                    sp:setScale(0.7)
                    self.bgLayer:addChild(sp, 6)
                    
                    local function subMvEnd()
                        sp:removeFromParentAndCleanup(true)
                        sp = nil
                    end
                    local staPoint = pos
                    local subMvTo = CCMoveTo:create(0.2, ccp(staPoint.x, staPoint.y + 50))
                    local delayTime = CCDelayTime:create(0.1)
                    local subMvTo2 = CCMoveTo:create(0.4, ccp(staPoint.x, staPoint.y + 180))
                    local subfunc = CCCallFuncN:create(subMvEnd)
                    local fadeOut = CCFadeTo:create(0.4, 0)
                    local fadeArr = CCArray:create()
                    fadeArr:addObject(subMvTo2)
                    fadeArr:addObject(fadeOut)
                    local spawn = CCSpawn:create(fadeArr)
                    local acArr = CCArray:create()
                    acArr:addObject(subMvTo)
                    if bj == true then
                        --acArr:addObject(bjfunc)
                        local wzScaleTo = CCScaleTo:create(0.2, 2)
                        local wzScaleBack = CCScaleTo:create(0.2, 1.3)
                        acArr:addObject(wzScaleTo)
                        acArr:addObject(wzScaleBack)
                    end
                    acArr:addObject(delayTime)
                    acArr:addObject(spawn)
                    acArr:addObject(subfunc)
                    local subseq = CCSequence:create(acArr)
                    sp:runAction(subseq)
                end
                if aimPos then
                    addSubLife(ccp(G_SW-120, G_SH - 380), subLifeLb, false)
                else
                    stopEff()
                end
            else
                stopEff()
            end            
        end
        self.effBg = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png",CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH-80), {childNum=3, anchorCcp=ccp(0, 0), opacity=0, layerNum=self.layerNum, touchNum=10, callFun=function()end})
        
        aimPos = ccp(G_SW-120, G_SH-80 - 300)
        local appear = acJjjgVoApi:getAcVo().appear
        if false then  --已废弃
            if attackNum == 1 then
                local bulletStartPos = ccp(100, 280)
                local rotation = self:getShellRotation(bulletStartPos, aimPos)
        
                local long = ((math.abs(aimPos.y - bulletStartPos.y)) ^ 2 + (math.abs(aimPos.x - bulletStartPos.x)) ^ 2) ^ (1 / 2)    
                local beShellSp
                local function removeCallFun(...)
                    beShellSp:stopAllActions()
                    beShellSp:removeFromParentAndCleanup(true)
                    beShellSp = nil
    
                    -- 刷新相关信息
                    refreshInfo()
                    subLifeEff()
                    -- 爆炸动画
                    G_addOneEff(self.bgLayer, aimPos, 9, "ac_jjjg_Eff_attack", {startIdx=0, scale=1, delay = 0.1, childNum=5, anchorCcp=ccp(0.5, 0.5), isblend=false, isOne=true})
                end
        
                beShellSp = G_addOneEff(self.bgLayer, bulletStartPos, 5, "ac_jjjg_Eff_fire1_", {startIdx=1, scale=1, delay = 0.1, childNum=4, anchorCcp=ccp(0, 0.5), isblend=false, isOne=true, callBack=removeCallFun, scaleX=long/650, rotation=rotation})
            else
                -- 另外的几条弹道 1、8、2、3、7
    
                local firePosTb = {
                    {ccp(100, 280),"ac_jjjg_Eff_fire1_", 650, nil, ccp(G_SW-120, G_SH-80 - 300)},
                    {ccp(185, 260),"ac_jjjg_Eff_fire2_", 830, nil, ccp(G_SW-160, G_SH-80 - 260)},
                    {ccp(120, 470),"ac_jjjg_Eff_fire2_", 830, true, ccp(G_SW-110, G_SH-80 - 240)},
                    {ccp(220, 455),"ac_jjjg_Eff_fire2_", 830, true, ccp(G_SW-100, G_SH-80 - 320)},
                    {ccp(280, 230),"ac_jjjg_Eff_fire2_", 830, nil, ccp(G_SW-180, G_SH-80 - 200)}
                }
                local timeDelay = 0
                for i = 1, 5, 1 do
                    local aimPos_mul = firePosTb[i][5]
                    local beShellSp = CCSprite:createWithSpriteFrameName(firePosTb[i][2].."0.png")
                    beShellSp:setAnchorPoint(ccp(0, 0.5))
                    beShellSp:setPosition(firePosTb[i][1])
                    local rotation = self:getShellRotation(firePosTb[i][1], aimPos_mul)
                    beShellSp:setRotation(rotation)
                    self.bgLayer:addChild(beShellSp, 4)
                    beShellSp:setVisible(false)
    
                    local long = ((math.abs(aimPos_mul.y - firePosTb[i][1].y)) ^ 2 + (math.abs(aimPos_mul.x - firePosTb[i][1].x)) ^ 2) ^ (1 / 2)    
                    beShellSp:setScaleX(long/firePosTb[i][3])
    
                    if firePosTb[i][4] == true then
                        beShellSp:setFlipY(true)
                    end
    
                    local daodanArr = CCArray:create()
                    for kk = 0, 5 do
                        local nameStr = firePosTb[i][2]..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        daodanArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(daodanArr)
                    animation:setDelayPerUnit(0.1)
                    local animate = CCAnimate:create(animation)
    
                    local function showFireSp()
                        beShellSp:setVisible(true)
                    end
    
                    local function removeCallFun(...)
                        beShellSp:stopAllActions()
                        beShellSp:removeFromParentAndCleanup(true)
                        beShellSp = nil
                        -- 爆炸动画
                        local function attackFunc()
    
                        end
                        G_addOneEff(self.bgLayer, aimPos_mul, 9, "ac_jjjg_Eff_attack", {startIdx=0, scale=1, delay = 0.1, childNum=5, anchorCcp=ccp(0.5, 0.5), isblend=false, isOne=true, callBack=attackFunc})
                    end
            
                    local removeFun = CCCallFunc:create(removeCallFun)
                    local arr = CCArray:create()
                    arr:addObject(CCDelayTime:create(timeDelay))
                    arr:addObject(CCCallFunc:create(showFireSp))
                    arr:addObject(animate)
                    arr:addObject(removeFun)
                    if i == 1 then
                        arr:addObject(CCCallFunc:create(refreshInfo))
                        arr:addObject(CCCallFunc:create(subLifeEff))
                    end
                    local seq = CCSequence:create(arr)
                    beShellSp:runAction(seq)
    
                    timeDelay = timeDelay + 0.2
                end
            end
        elseif appear == 1 or appear == 2 or appear == 3  then
            local aniNumBoom = 9
            local aniNumShell1 = 9
            local aniNumShell2 = 8
            if appear == 3 then
                aniNumBoom = 7
                aniNumShell1 = 6
                aniNumShell2 = 6
            end
            if appear == 1 then
                aniNumBoom = 9
                aniNumShell1 = 9
                aniNumShell2 = 9
            end
            if attackNum == 1 then
                local bulletStartPos = ccp(100, 280)
                local rotation = self:getShellRotation(bulletStartPos, aimPos)
                
                local long = ((math.abs(aimPos.y - bulletStartPos.y)) ^ 2 + (math.abs(aimPos.x - bulletStartPos.x)) ^ 2) ^ (1 / 2)    
                local scaleX = long / 650
                local anchorCcp=ccp(0, 0.5)
                if appear == 1 then --新版
                    scaleX=1
                    rotation= -52
                    aimPos = ccp(460, G_SH-330)
                    bulletStartPos = ccp(285,G_SH - 560)
                    anchorCcp=ccp(0.5, 0.5)
                end
                local beShellSp
                local function removeCallFun(...)
                    beShellSp:stopAllActions()
                    beShellSp:removeFromParentAndCleanup(true)
                    beShellSp = nil
    
                    -- 刷新相关信息
                    refreshInfo()
                    subLifeEff()
                    -- 爆炸动画
                    G_addOneEff(self.bgLayer, aimPos, aniNumBoom, "ac_jjjg_Eff_attack_v"..appear, {startIdx=0, scale=1, delay = 0.1, childNum=5, anchorCcp=ccp(0.5, 0.5), isblend=false, isOne=true})
                end
    
                beShellSp = G_addOneEff(self.bgLayer, bulletStartPos, aniNumShell1, "ac_jjjg_Eff_fire1_v"..appear.."_", {startIdx=0, scale=1, delay = 0.1, childNum=4, anchorCcp=anchorCcp, isblend=false, isOne=true, callBack=removeCallFun, scaleX=scaleX, rotation=rotation})
            else
                -- 另外的几条弹道 1、8、2、3、7
    
                local firePosTb = {
                    {ccp(100, 280),"ac_jjjg_Eff_fire1_v"..appear.."_", 650, nil, ccp(G_SW-120, G_SH-80 - 300),aniNumShell1},
                    {ccp(185, 260),"ac_jjjg_Eff_fire2_v"..appear.."_", 830, nil, ccp(G_SW-160, G_SH-80 - 260),aniNumShell2},
                    {ccp(120, 470),"ac_jjjg_Eff_fire2_v"..appear.."_", 830, true, ccp(G_SW-110, G_SH-80 - 240),aniNumShell2},
                    {ccp(220, 455),"ac_jjjg_Eff_fire2_v"..appear.."_", 830, true, ccp(G_SW-100, G_SH-80 - 320),aniNumShell2},
                    {ccp(280, 230),"ac_jjjg_Eff_fire2_v"..appear.."_", 830, nil, ccp(G_SW-180, G_SH-80 - 200),aniNumShell2}
                }
                local timeDelay = 0
                for i = 1, 5, 1 do
                    local aimPos_mul = firePosTb[i][5]
                    local beShellSp = CCSprite:createWithSpriteFrameName(firePosTb[i][2].."0.png")
                    beShellSp:setAnchorPoint(ccp(0, 0.5))
                    beShellSp:setPosition(firePosTb[i][1])
                    local rotation = self:getShellRotation(firePosTb[i][1], aimPos_mul)
                    beShellSp:setRotation(rotation)
                    self.bgLayer:addChild(beShellSp, 4)
                    beShellSp:setVisible(false)
    
                    local long = ((math.abs(aimPos_mul.y - firePosTb[i][1].y)) ^ 2 + (math.abs(aimPos_mul.x - firePosTb[i][1].x)) ^ 2) ^ (1 / 2)    
                    beShellSp:setScaleX(long/firePosTb[i][3])
    
                    if firePosTb[i][4] == true then
                        beShellSp:setFlipY(true)
                    end
    
                    local daodanArr = CCArray:create()
                    for kk = 0, firePosTb[i][6] do
                        local nameStr = firePosTb[i][2]..kk..".png"
                        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        daodanArr:addObject(frame)
                    end
                    local animation = CCAnimation:createWithSpriteFrames(daodanArr)
                    animation:setDelayPerUnit(0.1)
                    local animate = CCAnimate:create(animation)
    
                    local function showFireSp()
                        beShellSp:setVisible(true)
                    end
    
                    local function removeCallFun(...)
                        beShellSp:stopAllActions()
                        beShellSp:removeFromParentAndCleanup(true)
                        beShellSp = nil
                        -- 爆炸动画
                        local function attackFunc()
    
                        end
                        G_addOneEff(self.bgLayer, aimPos_mul, aniNumBoom, "ac_jjjg_Eff_attack_v"..appear, {startIdx=0, scale=1, delay = 0.1, childNum=5, anchorCcp=ccp(0.5, 0.5), isblend=false, isOne=true, callBack=attackFunc})
                    end
            
                    local removeFun = CCCallFunc:create(removeCallFun)
                    local arr = CCArray:create()
                    arr:addObject(CCDelayTime:create(timeDelay))
                    arr:addObject(CCCallFunc:create(showFireSp))
                    arr:addObject(animate)
                    arr:addObject(removeFun)
                    if i == 1 then
                        arr:addObject(CCCallFunc:create(refreshInfo))
                        arr:addObject(CCCallFunc:create(subLifeEff))
                    end
                    local seq = CCSequence:create(arr)
                    beShellSp:runAction(seq)
    
                    timeDelay = timeDelay + 0.2
                end
            end
        end
    end
end

function acJjjgDialog:getShellRotation(startPos, endPos)
    local rotation
    local radians = math.atan(math.abs(endPos.y - startPos.y)/(math.abs(endPos.x - startPos.x)))

    local angle = radians * (180 / 3.1415)
    rotation = 0-angle

    return rotation
end

function acJjjgDialog:tick()
    local vo = acJjjgVoApi:getAcVo()
    if vo == nil or activityVoApi:isStart(vo) == false then
        self:close()
        do return end
    end

    if self.leftTimeLb and tolua.cast(self.leftTimeLb, "CCLabelTTF") then
        local leftTime = acJjjgVoApi:getBoxAppearLeftTime()
        local timeStr = GetTimeStrForFleetSlot(leftTime)
        self.leftTimeLb:setString(timeStr)

        local curNum = acJjjgVoApi:getBoxPer()
        local needNum = acJjjgVoApi:getAcCfg("boxList")[1].need1

        if self.boxBar and self.boxBarBg then
            if curNum >= needNum then
                self.boxBar:setPositionY(99999)
                self.boxBarBg:setPositionY(99999)

                self.leftTimeLb:setAnchorPoint(ccp(0, 0.5))
                self.leftTimeLb:setPositionY(28)

                if self.boxEffSp and tolua.cast(self.boxEffSp, "CCSprite") then
                    self.boxEffSp:setVisible(true)
                end
            else
                local barY = 17
                if leftTime > 0 then
                    self.boxBar:setPositionY(barY)
                    self.boxBarBg:setPositionY(barY)

                    self.leftTimeLb:setAnchorPoint(ccp(0, 1))
                    self.leftTimeLb:setPositionY(48)
                else
                    self.boxBar:setPositionY(99999)
                    self.boxBarBg:setPositionY(99999)

                    self.leftTimeLb:setAnchorPoint(ccp(0, 0.5))
                    self.leftTimeLb:setPositionY(28)
                end
                if self.boxEffSp and tolua.cast(self.boxEffSp, "CCSprite") then
                    self.boxEffSp:setVisible(false)
                end
            end
        end
    end

    -- 定时拉取伤害数据
    if self.lastRefreshTime == 0 then
        self:pullAttackData()
    elseif self.refreshTicker >= self.refeshInterval then
        self:pullAttackData()
    end
    self.refreshTicker = self.refreshTicker + 1

end

function acJjjgDialog:updateUI(stayPos, oilFlyBeginPos, needMove)
    local acVo = acJjjgVoApi:getAcVo()
    if acVo ~= nil and activityVoApi:isStart(acVo) == true then

    end
end
-- 五星同盟攻击海怪的界面
acWxtmBossAttackDialog=commonDialog:new()

function acWxtmBossAttackDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum = nil -- 层级
    self.bgSize = nil
    self.refreshNum=0

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")

    return nc
end

function acWxtmBossAttackDialog:showDialog(layerNum, selectBase, refreshFun)
    local vo=acWxtmVoApi:getAcVo()
    self.layerNum = layerNum
    self.chapterId = selectBase
    self.refreshFun = refreshFun
    local function callFun()
        self.isToday=acWxtmVoApi:isToday()

        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/achglx.plist")
        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        local openDialog=acWxtmBossAttackDialog:new()
        local tabTb = {}
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(600,930),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_wxtm_title"),true,layerNum);
        sceneGame:addChild(vd,layerNum)
    end
    callFun()
end

function acWxtmBossAttackDialog:initTableView()
    local vo=acWxtmVoApi:getAcVo()
    self.bgSize=CCSizeMake(600,930)

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg, 1)

    --G_addSp_noPlist(self.bgLayer, "public/acAnniversary5/ac_wxtm_bottomContentBg.jpg", ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight*0.5 - 90), {anchorCcp=ccp(0.5, 0.5), childNum=2})

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(303, 65, 2, 10),function()end)
    bkg:setContentSize(self.bgSize)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg, 3)
    self.bkg=bkg

    G_addSp(bkg, ccp(self.bgSize.width*0.5, 20), "ac_wxtm_smalld_bottom_long.png", {anchorCcp=ccp(0.5, 0), childNum = 0})



    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")

    local titleLb=GetTTFLabel(getlocal("activity_wxtm_title"),G_t9)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.bgSize.width*0.5,self.bgSize.height-25))
    bkg:addChild(titleLb)

    local function exitCallback()
        PlayEffect(audioCfg.mouseClick)
        self:close()
    end
    local exitBtn = GetButtonItem("newUI_closeBtn.png", "newUI_closeBtn.png", "newUI_closeBtn.png", exitCallback, 6, "", 22, 7)
    exitBtn:setAnchorPoint(ccp(0.5, 0.5))
    local exitMenu = CCMenu:createWithItem(exitBtn)
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 6)
    exitMenu:setPosition(ccp(self.bgSize.width - 40, self.bgSize.height - 25))
    bkg:addChild(exitMenu)

    local bossSpStr = "public/achglx/achglx_bossImg4.jpg"
    if self.chapterId == 1 or self.chapterId == 4 or self.chapterId == 6 then -- 章鱼
        bossSpStr = "public/achglx/achglx_bossImg3.jpg"
    elseif self.chapterId == 2 then -- 海妖
        bossSpStr = "public/achglx/achglx_bossImg4.jpg"
    elseif self.chapterId == 3 or self.chapterId == 5 then -- 哥斯拉
        bossSpStr = "public/achglx/achglx_bossImg2.jpg"
    end
    local bossSp=G_addSp_noPlist(bkg, bossSpStr, ccp(self.bgSize.width*0.5, self.bgSize.height- 50), {anchorCcp=ccp(0.5,1)})
    local bossW=bossSp:getContentSize().width
    local bossH=bossSp:getContentSize().height

    -- 刷新
    local function refreshHandler()
        self:refreshData()
    end
    -- 刷新按钮
    self.btnRefresh = G_addBtn(bossSp, self.layerNum, ccp(bossW - 5, bossH - 10), "", "ac_wxtm_btnRefresh.png", "ac_wxtm_btnRefresh_down.png", refreshHandler, {touchNum=26, anchorCcp=ccp(1, 1)})
    
    -- 设置部队按钮
    local function fightHandler(tag)
        local td = acWxtmSetTankDialog:new()
        local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("serverWarLocal_outbound"),true,self.layerNum+2)
        sceneGame:addChild(vd,self.layerNum)
    end
    local btnItem = G_addBtn(bossSp, self.layerNum, ccp(bossW - 20, 10), getlocal("ac_hglx_lb3"), "ac_wxtm_btnb.png", "ac_wxtm_btnb.png", fightHandler, {touchNum=5, anchorCcp=ccp(1, 0)})

    -- 血量
    local bloodStr2=vo.binfo[self.chapterId][1]
	local bloodLb = GetTTFLabelWrap(getlocal("purifying_attribute2",{bloodStr2}),20,CCSizeMake(self.bgSize.width - 60,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
	bloodLb:setAnchorPoint(ccp(0.5,0))
    bloodLb:setPosition(self.bgSize.width /2,bossH-25)
    self.bloodLb = bloodLb
    bossSp:addChild(bloodLb)

    local per = string.format("%.4f", vo.binfo[self.chapterId][1]/vo.binfo[self.chapterId][3]) * 100
    -- G_addPro(bossSp, ccp(30, bossH-50), "ac_hglx_pro.png", "ac_hglx_proBkg.png", per, 1, {proStr=})

    AddProgramTimer(bossSp, ccp(bossW/2 - 10, bossH-40),11,12,"","ac_hglx_proBkg.png","ac_hglx_pro.png",13,0.9,1,nil,18,2)
    local timerSpriteLv = bossSp:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    self.timerSpriteLv = timerSpriteLv
    local lbPer = tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    lbPer:setString(getlocal("ac_ghost_lb3",{per}))
    self.lbPer = lbPer

    self:initBottomUi(bossSp, bossW, vo)

    -- 战斗
    local function goFight(tag)
        local needItemNum = 1
        if tag == 2 then
            needItemNum = 5
        end
        local function callFun()
            self:refreshFun()
            self:close()
        end
        local function fightFun()
            acWxtmVoApi:goFight(needItemNum, self.chapterId, callFun)
            self:close()
        end

        local selfAlliance=allianceVoApi:getSelfAlliance()
		local selfAid
		if(selfAlliance~=nil)then
			selfAid=selfAlliance.aid
		else
			selfAid = 0
        end
        local inTimeState = acWxtmVoApi:checkInTime()
        if selfAid == 0 then -- 没加军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30)
            do return end
        elseif vo.p < needItemNum then -- 相关道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_lb3"),30)
            do return end
        elseif inTimeState == 1 then -- 没到攻击时间
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_lb19"),30)
            do return end
        elseif inTimeState == 2 then -- boss跑了
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_lb36"),30)
            do return end
        else
            if tag == 2 then
                local function okHandler()
                    fightFun()
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("ac_wxtm_lb34",{5}),nil,self.layerNum+1)
            else
                fightFun()
            end
        end
    end

    -- 道具
    local prop = FormatItem(vo.acCfg.prop1)[1]
    -- 守卫证数量
    local itemNum = vo.p

    -- 攻击
    local attackBtn = G_addBtn(bkg, self.layerNum, ccp(self.bgSize.width*0.25, 20), getlocal("tankAtk"), "ac_wxtm_btny.png", "ac_wxtm_btnydown.png", goFight, {tag=1, touchNum=26, anchorCcp=ccp(0.5,0)})
    self.attackBtn = attackBtn
    local itemNumLb = G_addLb(bkg, ccp(self.bgSize.width*0.25, attackBtn:getPositionY() + G_getH(attackBtn) + 40), itemNum.."/"..(1), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
    self.itemNumLb = itemNumLb
    -- 守卫证图标
    G_addSp(bkg, ccp(itemNumLb:getPositionX(), itemNumLb:getPositionY() + 5), prop.pic, {anchorCcp=ccp(1, 0.5), scale = 0.5})
        
    -- 强力攻击按钮
    local attackBtn1 = G_addBtn(bkg, self.layerNum, ccp(self.bgSize.width*0.75, 20), getlocal("ac_wxtm_lb23"), "ac_wxtm_btnb.png", "ac_wxtm_btnbdown.png", goFight, {tag=2, touchNum=26, anchorCcp=ccp(0.5,0)})
    self.attackBtn1 = attackBtn1
    local itemNumLb1 = G_addLb(bkg, ccp(self.bgSize.width*0.75, attackBtn1:getPositionY() + G_getH(attackBtn1) + 40), itemNum.."/"..(5), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
    self.itemNumLb1 = itemNumLb1
    -- 守卫证图标
    G_addSp(bkg, ccp(itemNumLb1:getPositionX(), itemNumLb1:getPositionY() + 5), prop.pic, {anchorCcp=ccp(1, 0.5), scale = 0.5})
    
    local curBossBloodValue = vo.binfo[self.chapterId][1]
    local maxBossBloodValue = vo.binfo[self.chapterId][3]
    local baseCurBloodValue = vo.binfo[self.chapterId][2]
    if curBossBloodValue <=0 or baseCurBloodValue <= 0 or acWxtmVoApi:getAcDays() ~= self.chapterId then -- boss是否可以被攻击
        self.attackBtn:setEnabled(false)
        self.attackBtn1:setEnabled(false)
    end

    return self.bgLayer
end


function acWxtmBossAttackDialog:updateUI()
    local vo = acWxtmVoApi:getAcVo()
    -- 道具
    self.itemNumLb:setString(vo.p.."/"..(1))
    self.itemNumLb1:setString(vo.p.."/"..(5))
    -- 进度条
    local curBossBloodValue = vo.binfo[self.chapterId][1]
    local maxBossBloodValue = vo.binfo[self.chapterId][3]
    local baseCurBloodValue = vo.binfo[self.chapterId][2]
    local per = string.format("%.4f", curBossBloodValue/maxBossBloodValue) * 100
    self.timerSpriteLv:setPercentage(per)
    -- 血量值
    self.bloodLb:setString(getlocal("purifying_attribute2",{vo.binfo[self.chapterId][1]}))
    -- 按钮
    if curBossBloodValue <=0 or baseCurBloodValue <= 0 or acWxtmVoApi:getAcDays() ~= self.chapterId then -- boss是否可以被攻击
        self.attackBtn:setEnabled(false)
        self.attackBtn1:setEnabled(false)
    end
    self.lbPer:setString(getlocal("ac_ghost_lb3",{per}))
end

function acWxtmBossAttackDialog:tick()
    local vo=acWxtmVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    else
        if self.isToday~=acWxtmVoApi:isToday() then
            self.isToday=acWxtmVoApi:isToday()
            self:refreshData()
        end
        self.refreshNum=self.refreshNum+1
        if self.refreshNum > 5 then
            self.btnRefresh:setEnabled(true)
        else
            self.btnRefresh:setEnabled(false)
        end
    end
end

function acWxtmBossAttackDialog:refreshData()
    local function realSwitchSubTab(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.wxtm then
            self.refreshNum = 0
            acWxtmVoApi:updateData(sData.data.wxtm)
            self:updateUI()
        end
    end
    socketHelper:wxtm_refresh(realSwitchSubTab)
end

function acWxtmBossAttackDialog:initBottomUi(cell, bossW, vo)    
    -- 标题
    local awardTitleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_rewardtitle_bg.png",CCRect(32,13,1,2),function()end)
    awardTitleBg:setContentSize(CCSizeMake(G_getLS(270,350),30))
    awardTitleBg:setAnchorPoint(ccp(0.5, 1))
    awardTitleBg:setPosition(self.bgSize.width*0.5, -10)
    cell:addChild(awardTitleBg)

    local awardTitleLb = GetTTFLabelWrap(getlocal("ac_jjhd_award"),G_getLS(20,16),CCSizeMake(awardTitleBg:getContentSize().width-60,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardTitleLb:setAnchorPoint(ccp(0.5,0.5))
    awardTitleLb:setPosition(awardTitleBg:getContentSize().width/ 2,awardTitleBg:getContentSize().height/2)
    awardTitleBg:addChild(awardTitleLb)

    -- 首次进攻奖励
    local lbBgLeft = G_addScale9Sp(cell, ccp(bossW/2, awardTitleBg:getPositionY() - 30), "ac_wxtm_baseNameBg.png", CCRect(15, 13, 2, 2), CCSizeMake(400, 30), {anchorCcp=ccp(0.5, 1)} )
    lbBgLeft:setOpacity(0)
    G_addWrapLb(lbBgLeft, ccp(G_getW(lbBgLeft)/2, G_getH(lbBgLeft)/2), getlocal("ac_wxtm_lb5"), G_getLS(18,16), G_getW(lbBgLeft) - 20, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_subTitleColor})
    -- 奖励内容
    local rewardTb = vo.acCfg.dailyFirstReward
    local rd=FormatItem(rewardTb, true, true)
    local itemW1=70
    local midW1=2
    local len1=#rd
    local sx=G_getCenterSx(bossW, itemW1, len1, midW1)
    for i=1,len1 do
        local itemIcon = G_getItemIcon(rd[i],itemW1,true,self.layerNum+1)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-28)
        itemIcon:setAnchorPoint(ccp(0.5,1))
        itemIcon:setPosition(sx+(i-1)*(itemW1+midW1),lbBgLeft:getPositionY() - G_getH(lbBgLeft))
        cell:addChild(itemIcon)

        local numLb=GetTTFLabel("x"..rd[i].num,G_getLS(20, 18))
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getPositionX() + 30,itemIcon:getPositionY() - 65)
        cell:addChild(numLb)
    end

    -- 进攻随机奖励
    local lbBgRight = G_addScale9Sp(cell, ccp(bossW/2, awardTitleBg:getPositionY() - 125), "ac_wxtm_baseNameBg.png", CCRect(15, 13, 2, 2), CCSizeMake(400, 30), {anchorCcp=ccp(0.5, 1)} )
    lbBgRight:setOpacity(0)
    G_addWrapLb(lbBgRight, ccp(G_getW(lbBgRight)/2, G_getH(lbBgRight)/2), getlocal("ac_wxtm_lb6"), G_getLS(18,16), G_getW(lbBgRight) - 20, {anchorCcp=ccp(0.5,0.5), lbType="center", fColor=G_subTitleColor })
    -- 奖励内容  
    local rewardTb = vo.acCfg.pool
    local rd=FormatItem(rewardTb, true, true)
    local itemW1=60
    local midW1=2
    local len1=#rd
    local sx=G_getCenterSx(bossW, itemW1, len1, midW1)
    for i=1,len1 do
        local itemIcon = G_getItemIcon(rd[i],itemW1,true,self.layerNum+1)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-28)
        itemIcon:setAnchorPoint(ccp(0.5,1))
        itemIcon:setPosition(sx+(i-1)*(itemW1+midW1),lbBgRight:getPositionY() - G_getH(lbBgRight))
        cell:addChild(itemIcon)

        local numLb=GetTTFLabel("x"..rd[i].num,G_getLS(20, 18))
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getPositionX() + (itemW1/2 - 5),itemIcon:getPositionY() - (itemW1 - 5))
        cell:addChild(numLb)
    end
end

function acWxtmBossAttackDialog:hideMainUI()

end

function acWxtmBossAttackDialog:dispose()
    if self.bgLayer then
        spriteController:removePlist("public/fireLand/fireLandImage.plist")
        spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer = nil
    end

    self.bgSize = nil
    self.layerNum = nil
    self = nil
    
end


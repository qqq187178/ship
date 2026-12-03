-- 五星同盟维修基地的界面
acWxtmBaseRepairDialog=commonDialog:new()

function acWxtmBaseRepairDialog:new(selectBase)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.layerNum = nil -- 层级
    self.bgSize = nil
    self.refreshNum = 0
    self.chapterId = selectBase

    spriteController:addPlist("public/fireLand/fireLandImage.plist")
    spriteController:addTexture("public/fireLand/fireLandImage.pvr.ccz")

    return nc
end

function acWxtmBaseRepairDialog:showDialog(layerNum, selectBase, refreshFun)
    local vo=acWxtmVoApi:getAcVo()
    self.layerNum = layerNum
    self.refreshFun = refreshFun
    self.skinIdTb = {14,26,24,20,25,38}
    local function callFun()
        self.isToday=acWxtmVoApi:isToday()

        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/achglx/achglx.plist")
        -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

        local openDialog=acWxtmBaseRepairDialog:new(selectBase)
        local tabTb = {}
        local vd = openDialog:init("panelBg.png",true,CCSizeMake(600,930),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_wxtm_title"),true,layerNum);
        sceneGame:addChild(vd,layerNum)
    end
    callFun()
end

function acWxtmBaseRepairDialog:initTableView()
    local vo=acWxtmVoApi:getAcVo()
    self.bgSize=CCSizeMake(540,670)

    local blackBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),function()end)
    blackBkg:setTouchPriority(-(self.layerNum-1)*20-2)
    blackBkg:setAnchorPoint(ccp(0,0))
    blackBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    blackBkg:setOpacity(220)
    blackBkg:setPosition(ccp(0,0))
    self.bgLayer:addChild(blackBkg, 1)

   -- G_addSp_noPlist(self.bgLayer, "public/acAnniversary5/ac_wxtm_bottomContentBg.jpg", ccp(G_VisibleSizeWidth*0.5, G_VisibleSizeHeight*0.5 - 35), {anchorCcp=ccp(0.5, 0.5), childNum=2})

    local bkg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png",CCRect(303, 65, 2, 10),function()end)
    bkg:setContentSize(self.bgSize)
    bkg:setAnchorPoint(ccp(0.5,0.5))
    bkg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight*0.5))
    self.bgLayer:addChild(bkg, 3)
    self.bkg=bkg

    G_addSp(bkg, ccp(self.bgSize.width*0.5, 20), "ac_wxtm_smalld_bottom.png", {anchorCcp=ccp(0.5, 0), childNum = 0})

    if self.panelLineBg then
        self.panelLineBg:setOpacity(0)
    end
    self.bgLayer:setOpacity(0)
    self.closeBtn:setOpacity(0)
    self.titleLabel:setString("")


    local titleLb=GetTTFLabel(getlocal("ac_wxtm_baseName"..self.chapterId),G_t9)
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
    exitMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
    exitMenu:setPosition(ccp(self.bgSize.width - 30, self.bgSize.height - 25))
    bkg:addChild(exitMenu)

    local baseBkg=G_addSp_noPlist(bkg, "public/acAnniversary5/ac_wxtm_repairBg.jpg", ccp(self.bgSize.width*0.5, self.bgSize.height-50), {anchorCcp=ccp(0.5,1)})
    local baseW=baseBkg:getContentSize().width
    local baseH=baseBkg:getContentSize().height
    self.baseBkg = baseBkg

    -- 刷新
    local function refreshFun()
        self:refreshData()
    end
    self.btnRefresh = G_addBtn(baseBkg, self.layerNum, ccp(baseW - 5, baseH - 10), "", "ac_wxtm_btnRefresh.png", "ac_wxtm_btnRefresh_down.png", refreshFun, {touchNum=26, anchorCcp=ccp(1, 1)})

    -- 基地icon
    local skinCfg = baseSkinVoApi:getSkinCfgById(self.skinIdTb[self.chapterId])
    local baseIcon = G_addSp(baseBkg, ccp(G_getW(baseBkg)*0.5, G_getH(baseBkg)*0.46), skinCfg.pic, {anchorCcp=ccp(0.5, 0.5), scale=1.7})
    if skinCfg.id then
        G_getMainBuildAddSkin(skinCfg.id,baseIcon)
    end

    local curBaseBloodValue = vo.binfo[self.chapterId][2]
    local maxBaseBloodValue = vo.binfo[self.chapterId][4]
    local per = string.format("%.4f", curBaseBloodValue/maxBaseBloodValue) * 100
    AddProgramTimer(baseBkg, ccp(G_getW(baseBkg)/2,baseH - 40),11,12,"","eliteShip_barBg.jpg","eliteShip_bar.jpg",13,1,1,nil,18,2)
    local timerSpriteLv = baseBkg:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    self.timerSpriteLv = timerSpriteLv
    local lbPer = tolua.cast(timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    lbPer:setString(getlocal("ac_ghost_lb3",{per}))
    self.lbPer = lbPer

    -- 血量
	local bloodLb = GetTTFLabelWrap(getlocal("purifying_attribute2",{curBaseBloodValue}),18,CCSizeMake(self.bgSize.width - 60,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
	bloodLb:setAnchorPoint(ccp(0.5,0.5))
	bloodLb:setPosition(baseW/2,timerSpriteLv:getPositionY() + 25)
    baseBkg:addChild(bloodLb)
    self.bloodLb = bloodLb

    -- 损失血量的一行描述
    local intervalTime = vo.acCfg.bossList[1][self.chapterId].intervalTime
    local reduceHp = vo.acCfg.bossList[1][self.chapterId].reduceHp * (vo.acCfg.serverUp[vo.sinfo] or 1)
    G_addWrapLb(baseBkg, ccp(baseW/2, 5), getlocal("ac_wxtm_lb26", {intervalTime, reduceHp}), G_getLS(18,16), baseW - 20, {anchorCcp=ccp(0.5, 0), lbType="center", fColor=ccc3(187, 187, 187)})

    self:initBottomUi(baseBkg, baseW, vo)

    -- 维修
    local function goRepair(tag)
        local needNum = 1
        if tag == 2 then
            needNum = 5
        end
        local selfAlliance=allianceVoApi:getSelfAlliance()
		local selfAid
		if(selfAlliance~=nil)then
			selfAid=selfAlliance.aid
		else
			selfAid = 0
        end
        if selfAid == 0 then -- 没加军团
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_unitepower_tab1_lb5"),30)
            do return end
        elseif vo.p < needNum then -- 相关道具不足
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_wxtm_lb3"),30)
            do return end
        else
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.wxtm then
                    acWxtmVoApi:updateData(sData.data.wxtm)
                    FormatItem2(sData.data.wxtm.reward,true,true)
                    local effSp = tolua.cast(self.baseBkg:getChildByTag(3),"CCSprite")
                    if effSp then
                        effSp:stopAllActions()
                        effSp:removeFromParentAndCleanup(true)
                        effSp = nil
                        self:showRepairEffect()
                    else
                        self:showRepairEffect()
                    end
                    self:updateUI()
                    self:refreshFun()
                end
            end
            local function confirmHandler()
                if tag == 2 then
                    local function okHandler()
                        socketHelper:wxtm_repairBase(5, self.chapterId, realSwitchSubTab)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),okHandler,getlocal("dialog_title_prompt"),getlocal("ac_wxtm_lb33",{5}),nil,self.layerNum+1)
                else
                    socketHelper:wxtm_repairBase(1, self.chapterId, realSwitchSubTab)
                end
            end

            -- 不是当天的维修加个确认弹板
            if self.chapterId < acWxtmVoApi:getAcDays() then
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),confirmHandler,getlocal("dialog_title_prompt"),getlocal("ac_wxtm_lb38"),nil,self.layerNum+1)
            else
                confirmHandler()
            end
        end

    end
    -- 道具
    local prop = FormatItem(vo.acCfg.prop1)[1]
    -- 守卫证数量
    local itemNum = vo.p

    -- 维修
    local repairBtn = G_addBtn(bkg, self.layerNum, ccp(self.bgSize.width*0.25, 20), getlocal("ac_wxtm_lb7"), "ac_wxtm_btny.png", "ac_wxtm_btnydown.png", goRepair, {tag=1, touchNum=26, anchorCcp=ccp(0.5,0)})
    self.repairBtn = repairBtn
    local itemNumLb = G_addLb(bkg, ccp(self.bgSize.width*0.25, repairBtn:getPositionY() + G_getH(repairBtn) + 40), vo.p.."/"..(1), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
    self.itemNumLb = itemNumLb
    -- 守卫证图标
    G_addSp(bkg, ccp(itemNumLb:getPositionX(), itemNumLb:getPositionY()), prop.pic, {anchorCcp=ccp(1, 0.5), scale = 0.5})
        
    -- 强力维修按钮
    local repairBtn1 = G_addBtn(bkg, self.layerNum, ccp(self.bgSize.width*0.75, 20), getlocal("ac_wxtm_lb24"), "ac_wxtm_btnb.png", "ac_wxtm_btnbdown.png", goRepair, {tag=2, touchNum=26, anchorCcp=ccp(0.5,0)})
    self.repairBtn1 = repairBtn1
    local itemNumLb1 = G_addLb(bkg, ccp(self.bgSize.width*0.75, repairBtn1:getPositionY() + G_getH(repairBtn1) + 40), vo.p.."/"..(5), G_getLS(20,18), {anchorCcp=ccp(0, 0.5)})
    self.itemNumLb1 = itemNumLb1

    -- 守卫证图标
    G_addSp(bkg, ccp(itemNumLb1:getPositionX(), itemNumLb1:getPositionY()), prop.pic, {anchorCcp=ccp(1, 0.5), scale = 0.5})
        

    return self.bgLayer
end

function acWxtmBaseRepairDialog:tick()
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
        if self.refreshNum > 5 and self.btnRefresh then
            self.btnRefresh:setEnabled(true)
        elseif self.btnRefresh then
            self.btnRefresh:setEnabled(false)
        end
    end
end

function acWxtmBaseRepairDialog:refreshData()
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

function acWxtmBaseRepairDialog:initBottomUi(cell, baseW, vo)    
    -- 标题
    local awardTitleBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_wxtm_rewardtitle_bg.png",CCRect(32,13,1,2),function()end)
    awardTitleBg:setContentSize(CCSizeMake(G_getLS(270,350),30))
    awardTitleBg:setAnchorPoint(ccp(0.5, 1))
    awardTitleBg:setPosition(self.bgSize.width*0.5, -10)
    cell:addChild(awardTitleBg)

    local awardTitleLb = GetTTFLabelWrap(getlocal("ac_jjhd_award"),G_getLS(20,16),CCSizeMake(awardTitleBg:getContentSize().width - 40,0),kCCVerticalTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardTitleLb:setAnchorPoint(ccp(0.5,0.5))
    awardTitleLb:setPosition(awardTitleBg:getContentSize().width / 2,awardTitleBg:getContentSize().height/2)
    awardTitleBg:addChild(awardTitleLb)

    -- 一行描述
    local desclb = G_addWrapLb(cell, ccp(self.bgSize.width*0.5, awardTitleBg:getPositionY() - G_getH(awardTitleBg) - 5), getlocal("ac_wxtm_lb8"), G_getLS(18,16), baseW - 20, {anchorCcp=ccp(0.5, 1), lbType="center", fColor=G_subTitleColor})
    -- 奖励内容
    local rewardTb = vo.acCfg.pool
    local rd=FormatItem(rewardTb, true, true)
    local itemW1=55
    local midW1=2
    local len1=#rd
    local sx=G_getCenterSx(baseW, itemW1, len1, midW1)
    for i=1,len1 do
        local itemIcon = G_getItemIcon(rd[i],itemW1,true,self.layerNum+1)
        itemIcon:setTouchPriority(-(self.layerNum-1)*20-28)
        itemIcon:setAnchorPoint(ccp(0.5,1))
        itemIcon:setPosition(sx+(i-1)*(itemW1+midW1),desclb:getPositionY() - G_getH(desclb) - 10)
        cell:addChild(itemIcon)

        local numLb=GetTTFLabel("x"..rd[i].num,G_getLS(18, 16))
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(itemIcon:getPositionX() + (itemW1/2 - 5),itemIcon:getPositionY() - (itemW1 - 5))
        cell:addChild(numLb)
    end

end

function acWxtmBaseRepairDialog:hideMainUI()

end

-- 修复的序列帧动画
function acWxtmBaseRepairDialog:showRepairEffect()
    local effSp=CCSprite:createWithSpriteFrameName("jianzhu_xiufu6.png")
    local blendFunc = ccBlendFunc:new()
    blendFunc.src = GL_ONE
    blendFunc.dst = GL_ONE
    effSp:setBlendFunc(blendFunc)

    local pzArr=CCArray:create()
    for kk=6,18 do
        local nameStr="jianzhu_xiufu"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
    end
    
    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.085)
    local animate=CCAnimate:create(animation)
    effSp:setAnchorPoint(ccp(0.5, 0.5))
    effSp:setPosition(ccp(G_getW(self.baseBkg) * 0.52, G_getH(self.baseBkg)* 0.6))
    self.baseBkg:addChild(effSp,5)
    effSp:setScale(2.0)
    effSp:setTag(3)
    effSp:runAction(animate)
end

function acWxtmBaseRepairDialog:updateUI()
    local vo = acWxtmVoApi:getAcVo()
    -- 道具
    self.itemNumLb:setString(vo.p.."/"..(1))
    self.itemNumLb1:setString(vo.p.."/"..(5))
    -- 进度条
    local curBaseBloodValue = vo.binfo[self.chapterId][2]
    local maxBaseBloodValue = vo.binfo[self.chapterId][4]
    local per = string.format("%.4f", curBaseBloodValue/maxBaseBloodValue) * 100
    self.timerSpriteLv:setPercentage(per)
    -- 血量值
    self.bloodLb:setString(getlocal("purifying_attribute2",{vo.binfo[self.chapterId][2]}))
    self.lbPer:setString(getlocal("ac_ghost_lb3",{per}))
end

function acWxtmBaseRepairDialog:dispose()

    spriteController:removePlist("public/fireLand/fireLandImage.plist")
    spriteController:removeTexture("public/fireLand/fireLandImage.pvr.ccz")
    self.bgSize = nil
    self.layerNum = nil
    self.itemNumLb = nil
    self.itemNumLb1 = nil
    self.timerSpriteLv = nil
    self.bloodLb = nil
    self.repairBtn = nil
    self.repairBtn1 = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end

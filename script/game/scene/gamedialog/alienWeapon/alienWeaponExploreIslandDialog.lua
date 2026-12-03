alienWeaponExploreIslandDialog=commonDialog:new() -- 异星武器 神秘探索界面

function alienWeaponExploreIslandDialog:new(selectSeaId)
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    
    nc.exploreNumLb = nil -- 剩余的探索次数
    nc.rewardBoxBg = nil -- 完全探索之后领取奖励
    nc.islandBgSp = nil -- 海岛背景容器
    nc.forbidLayer = nil -- 正在探索的时候，防止点击，遮罩住
    nc.radarBgSp = nil -- 探索动画雷达精灵
    nc.exploreFunc = nil -- 探索请求的方法
    spriteController:addPlist("public/alienWeapon/alienWeaponImage2.plist")
    spriteController:addTexture("public/alienWeapon/alienWeaponImage2.pvr.ccz")
    -- 区域战海岛资源
    spriteController:addPlist("public/localWar/localWarCityIcon.plist")
    spriteController:addTexture("public/localWar/localWarCityIcon.png")

    nc.selectSeaId = selectSeaId -- 当前选择的海域id
    return nc
end

function alienWeaponExploreIslandDialog:resetTab()
    -- 隐藏掉背景线圈
    self.panelLineBg:setVisible(false)
    -- 初始化海图
    self:initMap()
    -- 分布式引导
    -- 引导下一步
    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==21)then
        otherGuideMgr:toNextStep(22)
    end
end

function alienWeaponExploreIslandDialog:initMap()

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgSp=CCSprite:create("public/alienWeapon/alienWeapon_trade_bg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-81))
    self.bgLayer:addChild(bgSp,1)

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end
    -- 剩余探索次数
    self.exploreNumLb = GetTTFLabel(getlocal("alienWeapon_explore_num",{alienWeaponExploreVoApi:getLeftExploreNum()}),G_t11)
    self.exploreNumLb:setAnchorPoint(ccp(0,0.5))
    self.exploreNumLb:setPosition(ccp(15,G_VisibleSizeHeight-130))
    self.bgLayer:addChild(self.exploreNumLb,1)

    -- 领取奖励提示
    local rewardLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_reward_prompt"),G_t11,CCSizeMake(200,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardLb:setAnchorPoint(ccp(0,0.5))
    rewardLb:setPosition(ccp(15,60))
    self.bgLayer:addChild(rewardLb,1)

    -- 说明按钮
    local function infoHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local td=smallDialog:new()
        local tabStr = {" ",getlocal("alienWeapon_explore_info_6"),getlocal("alienWeapon_explore_info_5",{alienWeaponSecretSeaCfg.freeNum}),getlocal("alienWeapon_explore_info_4"),getlocal("alienWeapon_explore_info_3"),getlocal("alienWeapon_explore_info_2"),getlocal("alienWeapon_explore_info_1")," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,23)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler)
    infoItem:setAnchorPoint(ccp(0.5,0.5))
    infoItem:setPosition(ccp(G_VisibleSizeWidth-infoItem:getContentSize().width/2,self.exploreNumLb:getPositionY()))
    local allMenu = CCMenu:createWithItem(infoItem)

    print("alienWeaponExploreVoApi:getUnlockSea()",self.selectSeaId,alienWeaponExploreVoApi:getUnlockSea())
    if base.awExploreRaid==1 then
        -- 扫荡
        local function raidHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function raidRequestHandler(useGems,showBuySuccess)
                -- 正在探索，屏蔽点击
                self:forbidTouch(true)
                local function raidCallBack(fn,data)
                    local ret,sData = base:checkServerData(data)
                    if ret==true then
                        if sData.data.alienweapon and sData.data.alienweapon.sinfo then
                            alienWeaponExploreVoApi:initData(sData.data.alienweapon.sinfo)
                        end
                        if sData.data.reward then
                            local reward = FormatItem(sData.data.reward)
                            for k,v in pairs(reward) do
                                G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                            end
                            G_showRewardTip(reward)
                        end
                        -- 扣除钻石
                        if useGems and useGems>0 then
                            playerVoApi:setGems(playerVoApi:getGems()-useGems)
                        end
                        -- 刷新岛屿状态
                        self:refreshIsland()
                        if showBuySuccess==true then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("vip_tequanlibao_goumai_success"),28)
                        end
                    end
                    -- 正在探索，屏蔽点击
                    self:forbidTouch(false)
                end
                socketHelper:alienWeaponExploreRaid(raidCallBack,useGems)
            end
            -- 当剩余次数是否大于需要花费的探索次数
            if alienWeaponExploreVoApi:getLeftExploreNum()>=alienWeaponExploreVoApi:getLeftLandNum() then
                raidRequestHandler()
            else -- 如果次数不足，则需要购买
                local hasBuyNum = alienWeaponExploreVoApi:getBuyNum()
                local canBuyNum = alienWeaponSecretSeaCfg.num[playerVoApi:getVipLevel()+1]
                if (canBuyNum-hasBuyNum)>0 then -- 可以购买
                    local useGems = alienWeaponSecretSeaCfg.exploreNumCost[alienWeaponExploreVoApi:getBuyNum()+1]
                    local showBuySuccess = false
                    local function onConfirm()
                        -- 判断钻石是否足够
                        local needGem = useGems - playerVoApi:getGems()
                        if needGem>0 then
                            GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,useGems)
                        else
                            raidRequestHandler(useGems,showBuySuccess)
                        end
                    end
                    if (alienWeaponExploreVoApi:getLeftExploreNum()+alienWeaponSecretSeaCfg.buyNum)>alienWeaponExploreVoApi:getLeftLandNum() then
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_num_prompt",{useGems,alienWeaponSecretSeaCfg.buyNum,hasBuyNum,canBuyNum}),nil,self.layerNum+1)
                    else
                        showBuySuccess = true
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_raid_buy_prompt",{useGems,alienWeaponSecretSeaCfg.buyNum,hasBuyNum,canBuyNum}),nil,self.layerNum+1)
                    end
                else -- 无法购买，无法扫荡
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_explore_raid_not_enough"),28)
                end
            end
        end
        local fontSize = 25
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            fontSize = 22
            if G_isIOS()==false then
                fontSize = fontSize - 2
            end
        end
        self.raidItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",raidHandler,nil,getlocal("alienWeapon_explore_raid"),G_t8)
        self.raidItem:setAnchorPoint(ccp(0.5,0.5))
        self.raidItem:setPosition(ccp(G_VisibleSizeWidth-110,150))
        allMenu:addChild(self.raidItem)

        
        if alienWeaponExploreVoApi:checkCakRaid(self.selectSeaId)==true then
        else
            local cfgNum = alienWeaponSecretSeaCfg.unlockAttackNum[self.selectSeaId] or 0
            local needNum = alienWeaponExploreVoApi:getNeedExploreNum(self.selectSeaId,1) or 0
            self.conditionLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_raid_condition",{(cfgNum-needNum),cfgNum}),G_t5,CCSizeMake(self.raidItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentBottom)
            self.conditionLb:setAnchorPoint(ccp(0.5,0))
            self.conditionLb:setPosition(self.raidItem:getPositionX(),self.raidItem:getPositionY()+self.raidItem:getContentSize().height/2+10)
            self.bgLayer:addChild(self.conditionLb,2)

            self.raidItem:setEnabled(false)
        end
    end

    allMenu:setPosition(ccp(0,0))
    allMenu:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgLayer:addChild(allMenu,1)

    -- 刷新重置海域按钮
    self:refreshExitSea()

    -- 刷新宝箱状态
    self:refreshRewardState()

    -- 刷新岛屿状态
    self:refreshIsland()

    local function refreshListener(event,data)
        self:refreshIsland()
    end
    -- 监听刷新事件
    self.refreshListener=refreshListener
    eventDispatcher:addEventListener("alienWeapon.island.refresh",refreshListener)
end

function alienWeaponExploreIslandDialog:forbidTouch(isShow)
    -- 是否屏蔽点击
    if isShow==true then
        if self.forbidLayer==nil then
            local function skipActionHandler()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                if self.exploreFunc~=nil then
                    self.exploreFunc()
                end
            end
            self.forbidLayer = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),skipActionHandler)
            self.forbidLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
            self.forbidLayer:setAnchorPoint(ccp(0.5,0.5))
            self.forbidLayer:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
            self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-20)
            self.forbidLayer:setOpacity(0)
            self.bgLayer:addChild(self.forbidLayer,10)
        end
    else
        if self.forbidLayer~=nil then
            self.forbidLayer:removeFromParentAndCleanup(true)
            self.forbidLayer = nil
        end
    end
end

-- 重置海域数据返回之后统一处理
function alienWeaponExploreIslandDialog:closeHandler()
    alienWeaponExploreVoApi:showAlienWeaponExploreDialog()
    self:close()
end

-- 刷新重置海域按钮
-- isReward:是否领取完奖励了
function alienWeaponExploreIslandDialog:refreshExitSea(isReward)
    -- 退出海域
    local function exitHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        if isReward==true then
            self:closeHandler()
            do return end
        end
        -- 如果可领取章节奖励
        if alienWeaponExploreVoApi:checkChapterReward()==true then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_need_get_reward"),nil,self.layerNum+1)
        else
            local function onConfirm()
                local function exitCallBack()
                    self:closeHandler()
                end
                alienWeaponExploreVoApi:exploreResetSea(exitCallBack)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_reset_sea",{getlocal("alienWeapon_explore_sea_name_"..alienWeaponExploreVoApi:getSelectSea())}),nil,self.layerNum+1)
        end
    end
    local btnStr = getlocal("alienWeapon_explore_exit_sea")
    if isReward==true then
        btnStr = getlocal("exit")
    end
    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
        if G_isIOS()==false then
            fontSize = fontSize - 2
        end
    end
    local exitItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",exitHandler,nil,btnStr,G_t8)
    exitItem:setAnchorPoint(ccp(0.5,0.5))
    exitItem:setPosition(ccp(G_VisibleSizeWidth-110,60))
    local exitMenu = CCMenu:createWithItem(exitItem)
    exitMenu:setTouchPriority(-(self.layerNum-1)*20-1)
    exitMenu:setPosition(ccp(0,0))
    self.bgLayer:addChild(exitMenu,1)
end

-- 刷新章节宝箱的状态
function alienWeaponExploreIslandDialog:refreshRewardState(showAction)
    
    if self.rewardBoxBg~=nil and self.rewardBoxBg.removeFromParentAndCleanup then
        self.rewardBoxBg:removeFromParentAndCleanup(true)
        self.rewardBoxBg = nil 
    end

    -- 领取章节奖励
    local function rewardHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 是否完全探索
        if alienWeaponExploreVoApi:checkChapterReward()==false then
            smallDialog:showAlienWeaponExploreChapterRewardDialog("PanelHeaderPopup.png",CCSizeMake(550,480),CCRect(168, 86, 10, 10),true,self.layerNum+1)
            do return end
        end
        local function rewardCallBack(reward)
            if reward==nil then
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_refresh_rob_list_error"),nil,self.layerNum+1)
                do return end
            end
            if reward and SizeOfTable(reward)>0 then
                G_showRewardTip(reward)
            end
            -- 显示不可点击的宝箱
            self:refreshRewardState(2)
            -- 按钮改为退出
            self:refreshExitSea(true)
            -- 移除掉领奖提示
            local bgSp = tolua.cast(self.bgLayer:getChildByTag(201),"CCSprite")
            if bgSp~=nil and bgSp.removeFromParentAndCleanup then
                bgSp:removeFromParentAndCleanup(true)
                bgSp = nil
            end
        end
        alienWeaponExploreVoApi:exploreChapterReward(rewardCallBack)
    end
    -- 宝箱
    local rewardBoxSp = LuaCCSprite:createWithSpriteFrameName("mainBtnBag.png",rewardHandler)
    if showAction==2 then
        rewardBoxSp = GraySprite:createWithSpriteFrameName("mainBtnBag.png")
    else
        rewardBoxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    end

    -- 背景
    self.rewardBoxBg = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    self.rewardBoxBg:setContentSize(rewardBoxSp:getContentSize())
    self.rewardBoxBg:setAnchorPoint(ccp(0.5,0.5))
    self.rewardBoxBg:setPosition(ccp(15+200+5+self.rewardBoxBg:getContentSize().width/2,60))
    self.rewardBoxBg:setOpacity(0)
    self.bgLayer:addChild(self.rewardBoxBg,1)

    rewardBoxSp:setAnchorPoint(ccp(0.5,0.5))
    rewardBoxSp:setPosition(getCenterPoint(self.rewardBoxBg))
    self.rewardBoxBg:addChild(rewardBoxSp,1)

    -- 可领取显示动画
    if showAction==1 then

        local time = 0.14
        local rotate1=CCRotateTo:create(time, 30)
        local rotate2=CCRotateTo:create(time, -30)
        local rotate3=CCRotateTo:create(time, 20)
        local rotate4=CCRotateTo:create(time, -20)
        local rotate5=CCRotateTo:create(time, 0)

        local delay=CCDelayTime:create(1)
        local acArr=CCArray:create()
        acArr:addObject(rotate1)
        acArr:addObject(rotate2)
        acArr:addObject(rotate3)
        acArr:addObject(rotate4)
        acArr:addObject(rotate5)
        acArr:addObject(delay)
        local seq=CCSequence:create(acArr)
        local repeatForever=CCRepeatForever:create(seq)
        rewardBoxSp:runAction(repeatForever)

--[[
        -- 按钮点击加粒子特效
        local boxEffectParticle = CCParticleSystemQuad:create("public/lotterystarparticle.plist")
        boxEffectParticle:setPositionType(kCCPositionTypeFree)
        boxEffectParticle:setPosition(getCenterPoint(self.rewardBoxBg))
        boxEffectParticle:setAutoRemoveOnFinish(true) -- 自动移除
        self.rewardBoxBg:addChild(boxEffectParticle,1)
--]]
    end

end

-- 显示领取奖励提示
function alienWeaponExploreIslandDialog:showRewardPrompt()
    
    if alienWeaponExploreVoApi:checkChapterReward()==false then
        do return end
    end

    local bgSp = tolua.cast(self.bgLayer:getChildByTag(201),"CCSprite")
    if bgSp~=nil and bgSp.removeFromParentAndCleanup then
        bgSp:removeFromParentAndCleanup(true)
        bgSp = nil
    end

    -- 背景尺寸
    local bgSize = CCSizeMake(G_VisibleSizeWidth-100,140)
    bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("rewardPanelMask.png",CCRect(115, 15, 1, 1),function()end)
    bgSp:setContentSize(bgSize)
    bgSp:setAnchorPoint(ccp(0.5,0.5))
    bgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    bgSp:setTag(201)
    self.bgLayer:addChild(bgSp,10)

    local lineTop = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineTop:setScaleX(bgSize.width/lineTop:getContentSize().width)
    lineTop:setPosition(bgSize.width/2, bgSize.height)
    bgSp:addChild(lineTop,1)

    local lineButtom = CCSprite:createWithSpriteFrameName("rewardPanelLine.png")
    lineButtom:setScaleX(bgSize.width/lineButtom:getContentSize().width)
    lineButtom:setPosition(bgSize.width/2,0)
    bgSp:addChild(lineButtom,1)

    local promptLb = GetTTFLabelWrap(getlocal("alienWeapon_explore_get_reward_prompt"),G_t11,CCSizeMake(G_VisibleSizeWidth-250,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    promptLb:setAnchorPoint(ccp(0.5,0.5))
    promptLb:setPosition(getCenterPoint(bgSp))
    bgSp:addChild(promptLb,1)

    -- 刷新宝箱状态
    self:refreshRewardState(1)
end

function alienWeaponExploreIslandDialog:refreshRaidBtn()
    if self.raidItem and self.selectSeaId then
        local raidFlag = alienWeaponExploreVoApi:checkCakRaid(self.selectSeaId)
        if alienWeaponExploreVoApi:checkChapterReward()==true then
            raidFlag = false
        end
        if alienWeaponExploreVoApi:getLeftLandNum()<=0 and alienWeaponExploreVoApi:checkBossState()==false then
            raidFlag = false
        end
        self.raidItem:setEnabled(raidFlag)

        if self.conditionLb then
            local cfgNum = alienWeaponSecretSeaCfg.unlockAttackNum[self.selectSeaId] or 0
            local needNum = alienWeaponExploreVoApi:getNeedExploreNum(self.selectSeaId+1,1) or 0
            self.conditionLb:setString(getlocal("alienWeapon_explore_raid_condition",{(cfgNum-needNum),cfgNum}))
        end
    end
end

-- 刷新海岛动态
function alienWeaponExploreIslandDialog:refreshIsland()
    
    -- 刷新快速扫荡按钮
    self:refreshRaidBtn()

    if self.islandBgSp~=nil then
        self.islandBgSp:removeFromParentAndCleanup(true)
        self.islandBgSp = nil
    end
    -- 所有海岛容器
    self.islandBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),function()end)
    self.islandBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.islandBgSp:setAnchorPoint(ccp(0.5,1))
    self.islandBgSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-81))
    self.islandBgSp:setOpacity(0)
    self.bgLayer:addChild(self.islandBgSp,1)

    -- 是否显示领奖提示
    self:showRewardPrompt()

    -- 所有海岛状态
    local islandTb = alienWeaponExploreVoApi:getIslandList()

    -- 多分辨率适配
    local offPosY = 100
    if G_VisibleSizeHeight>960 then
        offPosY = 176
    end
    local function clickIslandHandler(object,name,tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==22)then
            otherGuideMgr:toNextStep() -- 结束引导
        end
        local islandSp = tolua.cast(self.islandBgSp:getChildByTag(tag),"CCSprite")
        if islandSp and islandSp.runAction then
            islandSp:stopAllActions()
            --闪烁
            local acArr=CCArray:create()
            local fadeOut=CCTintTo:create(0.15,80,80,80)
            local fadeIn=CCTintTo:create(0.15,255,255,255)
            acArr:addObject(fadeOut)
            acArr:addObject(fadeIn)
            acArr:addObject(fadeOut)
            acArr:addObject(fadeIn)
            local seq=CCSequence:create(acArr)
            islandSp:runAction(seq)
        end

        -- 海岛id
        local islandId = tag%100
        -- 海岛状态 0为探索 1探索完毕 2boss未消灭
        local islandState = islandTb[islandId]
        -- 检查海岛状态，如果有boss，则提示攻击
        local function checkBossHandler()
            local function attackBossHandler()
                alienWeaponTradeVoApi:showSetTroopDialog(5,self.layerNum+1)     
            end
            -- 探索发现boss
            local labx=getlocal("allianceWar_enter")..getlocal("help4_t3")
            if G_isLongLanguage()==true then
                labx=getlocal("help4_t3")
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),attackBossHandler,getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_has_boss"),nil,self.layerNum+1,nil,nil,nil,labx)
        end

        -- 岛屿未探索过
        if islandState==0 then
        elseif islandState==2 and alienWeaponExploreVoApi:checkBossState()==false then
            -- 有boss，提示攻打
            checkBossHandler()
            do return end
        else -- 岛屿探索过，没异常
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("alienWeapon_explore_state_1"),30)
            do return end
        end

        -- 探索处理逻辑
        local function exploreHandler(useGems)
            -- 正在探索，屏蔽点击
            self:forbidTouch(true)

            -- 探索动画之后，发送探索请求
            local function afterActionHandler()
                self.exploreFunc = nil
                -- 移除掉雷达
                if self.radarBgSp~=nil then
                    if self.radarBgSp.getChildByTag then
                        local pointSp = tolua.cast(self.radarBgSp:getChildByTag(101),"CCSprite")
                        if pointSp then
                            if pointSp.stopAllActions then
                                pointSp:stopAllActions()
                            end
                            if pointSp.removeFromParentAndCleanup then
                                pointSp:removeFromParentAndCleanup(true)
                            end
                            pointSp = nil
                        end
                    end
                    if self.radarBgSp.stopAllActions then
                        self.radarBgSp:stopAllActions()
                    end
                    if self.radarBgSp.removeFromParentAndCleanup then
                        self.radarBgSp:removeFromParentAndCleanup(true)
                    end
                    self.radarBgSp = nil
                end
                -- 探索回调
                local function exploreCallBack(addExp, otherReward)
                    if useGems and useGems>0 then
                        playerVoApi:setGems(playerVoApi:getGems()-useGems)
                    end
                    -- 刷新岛屿状态
                    self:refreshIsland()
                    -- 新的岛屿状态
                    local newIslandTb = alienWeaponExploreVoApi:getIslandList()
                    -- 探索完成，未发现异常
                    if newIslandTb[islandId]==1 then
                        local isShowExp = alienWeaponExploreVoApi:getExploreShowExp()
                        if isShowExp==true then
                            if otherReward then
                                FormatItem2(otherReward, nil, true)
                            end
                            smallDialog:showAlienWeaponExploreAddExpDialog("PanelHeaderPopup.png",CCSizeMake(500,540),CCRect(168, 86, 10, 10),true,self.layerNum+1,getlocal("alienWeapon_explore_report"),getlocal("alienWeapon_explore_no_boss"),addExp)
                        else
                            -- 获取格式数据
                            local name,pic,desc,iconbg = alienWeaponVoApi:getWeaponOrFragmentItem("exp")
                            -- 组装
                            local item = { type="aw",key="exp",id="exp",name=name,pic=pic,desc=desc,iconbg=iconbg,num=addExp }
                            local reward = {item}
                            if otherReward then
                                local rTb = FormatItem(otherReward)
                                for k, v in pairs(rTb) do
                                    table.insert(reward, v)
                                end
                            end
                            G_showRewardTip(reward,true)
                        end
                    elseif newIslandTb[islandId]==2 then 
                        checkBossHandler()
                    end
                end
                alienWeaponExploreVoApi:exploreIsland(exploreCallBack,islandId,useGems)
                self:forbidTouch(false)
            end
            -- 海岛显示探索动画
            if islandSp then
                self.radarBgSp = CCSprite:createWithSpriteFrameName("explore_radar_bg.png")
                self.radarBgSp:setAnchorPoint(ccp(0.5,0.5))
                self.radarBgSp:setPosition(getCenterPoint(islandSp))
                self.radarBgSp:setOpacity(0)
                islandSp:addChild(self.radarBgSp,1)

                local pointSp = CCSprite:createWithSpriteFrameName("explore_radar_point.png")
                pointSp:setAnchorPoint(ccp(0.5,0.5))
                pointSp:setPosition(getCenterPoint(self.radarBgSp))
                pointSp:setOpacity(0)
                pointSp:setTag(101)
                self.radarBgSp:addChild(pointSp,1)

                local opacityBg1 = CCFadeIn:create(0.2)
                local scaleBg1 = CCScaleTo:create(0.8,1.2)
                local scaleBg2 = CCScaleTo:create(0.8,1)
                local opacityBg2 = CCFadeOut:create(0.2)
                local exploreCallFunc = CCCallFunc:create(afterActionHandler)
                self.exploreFunc = afterActionHandler
                local acArrBg = CCArray:create()
                acArrBg:addObject(opacityBg1)
                acArrBg:addObject(scaleBg1)
                acArrBg:addObject(scaleBg2)
                acArrBg:addObject(opacityBg2)
                acArrBg:addObject(exploreCallFunc)
                local seqBg = CCSequence:create(acArrBg)
                self.radarBgSp:runAction(seqBg)

                local opacitySp1 = CCFadeIn:create(0.2)
                local rotateSp = CCRotateTo:create(1.6,-720)
                local opacitySp2 = CCFadeOut:create(0.2)
                local acArrSp = CCArray:create()
                acArrSp:addObject(opacitySp1)
                acArrSp:addObject(rotateSp)
                acArrSp:addObject(opacitySp2)
                local seqSp = CCSequence:create(acArrSp)
                pointSp:runAction(seqSp)
            else
                -- 如果没找到海岛精灵，直接发送探索请求
                afterActionHandler()
            end
        end

        local function onConfirm()
            if alienWeaponExploreVoApi:getLeftExploreNum()<1 then
                if alienWeaponExploreVoApi:getBuyNum()>=alienWeaponSecretSeaCfg.num[playerVoApi:getVipLevel()+1] then
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_no_buy_num"),nil,self.layerNum+1)
                    do return end
                end
                local useGems = alienWeaponSecretSeaCfg.exploreNumCost[alienWeaponExploreVoApi:getBuyNum()+1]
                local function onConfirm()
                    -- 判断钻石是否足够
                    local needGem = useGems - playerVoApi:getGems()
                    if needGem>0 then
                        GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,useGems)
                    else
                        exploreHandler(useGems)
                    end
                end
                local hasBuyNum = alienWeaponExploreVoApi:getBuyNum()*alienWeaponSecretSeaCfg.buyNum
                local canBuyNum = alienWeaponSecretSeaCfg.num[playerVoApi:getVipLevel()+1]*alienWeaponSecretSeaCfg.buyNum
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_num_prompt",{useGems,alienWeaponSecretSeaCfg.buyNum,hasBuyNum,canBuyNum}),nil,self.layerNum+1)
            else
                exploreHandler()
            end
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("alienWeapon_explore_island_prompt",{alienWeaponExploreVoApi:getLeftExploreNum()}),nil,self.layerNum+1)
    end

    -- 海岛坐标
    local islandPos = alienWeaponSecretSeaCfg.exploreCfg.islandPos
    for k,v in pairs(islandTb) do
        local pos = ccp(islandPos[k].x,islandPos[k].y+offPosY)
        local islandSp = LuaCCSprite:createWithSpriteFrameName("localWar_homeUp.png",clickIslandHandler)
        islandSp:setAnchorPoint(ccp(0.5,0.5))
        islandSp:setPosition(pos)
        islandSp:setTag(100+k)
        islandSp:setTouchPriority(-(self.layerNum-1)*20-3)
        islandSp:setScale(180/islandSp:getContentSize().width)
        self.islandBgSp:addChild(islandSp,1)

        if tonumber(v)==0 then
            -- 条
            local shipWaveParticle = CCParticleSystemQuad:create("public/alienWeapon/unexplorelight.plist")
            shipWaveParticle:setPositionType(kCCPositionTypeGrouped)
            shipWaveParticle:setPosition(pos)
            shipWaveParticle:setAutoRemoveOnFinish(true)
            self.islandBgSp:addChild(shipWaveParticle,1)

            -- 蓝点
            local shipColorParticle = CCParticleSystemQuad:create("public/alienWeapon/unexplorelight2.plist")
            shipColorParticle:setPositionType(kCCPositionTypeGrouped)
            shipColorParticle:setPosition(pos)
            shipColorParticle:setAutoRemoveOnFinish(true)
            self.islandBgSp:addChild(shipColorParticle,1)
        elseif tonumber(v)==2 and alienWeaponExploreVoApi:checkBossState()==false then

            -- 条
            local shipWaveParticle = CCParticleSystemQuad:create("public/alienWeapon/unexplorelight.plist")
            shipWaveParticle:setPositionType(kCCPositionTypeGrouped)
            shipWaveParticle:setPosition(pos)
            shipWaveParticle:setAutoRemoveOnFinish(true)
            self.islandBgSp:addChild(shipWaveParticle,1)

            -- 船上品阶粒子
            local shipColorParticle = CCParticleSystemQuad:create("public/alienWeapon/explorebosslight.plist")
            shipColorParticle:setPositionType(kCCPositionTypeGrouped)
            shipColorParticle:setPosition(pos)
            shipColorParticle:setAutoRemoveOnFinish(true)
            self.islandBgSp:addChild(shipColorParticle,1)
        else
            -- 置灰
            local graySp = GraySprite:createWithSpriteFrameName("localWar_homeUp.png")
            graySp:setAnchorPoint(ccp(0.5,0.5))
            graySp:setPosition(getCenterPoint(islandSp))
            islandSp:addChild(graySp,1)
        end
    end

end

function alienWeaponExploreIslandDialog:tick()

    if self.exploreNumLb and self.exploreNumLb.setString then
        self.exploreNumLb:setString(getlocal("alienWeapon_explore_num",{alienWeaponExploreVoApi:getLeftExploreNum()}))
    end

end

function alienWeaponExploreIslandDialog:dispose()

    -- 移除事件
    eventDispatcher:removeEventListener("alienWeapon.island.refresh",self.refreshListener)

    self.exploreNumLb = nil
    self.rewardBoxBg = nil
    self.islandBgSp = nil
    self.forbidLayer = nil
    self.radarBgSp = nil
    self.exploreFunc = nil
    self.selectSeaId = nil
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/alienWeapon/alienWeapon_trade_bg.jpg")
    
    spriteController:removePlist("public/alienWeapon/alienWeaponImage2.plist")
    spriteController:removeTexture("public/alienWeapon/alienWeaponImage2.pvr.ccz")

    spriteController:removePlist("public/localWar/localWarCityIcon.plist")
    spriteController:removeTexture("public/localWar/localWarCityIcon.png")
end

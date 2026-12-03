storyDialog=commonDialog:new()

function storyDialog:new()

	local nc=commonDialog:new()
	setmetatable(nc,self)
	self.__index=self

    nc.energyNum=0
    nc.layerTab1 = nil -- 普通关卡的layer
    nc.layerTab2 = nil -- 精英关卡的layer
    nc.checkPointTab = nil -- 普通关卡的tab
    nc.elitePointTab = nil -- 精英关卡的tab
    nc.heroEquipExploreTab = nil --将领装备探索的tab
    nc.headSprie = nil

    -- 新增
    nc.touchEnable = true
    nc.iconTab = {}
    nc.techNum = nil

    nc.bottomSprite = nil -- 精英关卡重置次数的背景精灵
    nc.eliteBattleCount = 0 -- 精英关卡的可攻击次数
	return nc
end

--设置或修改每个Tab页签
function storyDialog:resetTab()
	local index=0
    for k,v in pairs(self.allTabs) do
        local  tabBtnItem=v
		if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-90)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-90)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-90)
        end
        if index==self.selectedTabIndex then
            tabBtnItem:setEnabled(false)
        end 
        index=index+1
    end
    self:switchTab(self.selectedTabIndex)

    local techFlag=checkPointVoApi:getTechFlag()
    -- 不是第一次刷新则直接显示数据
    if techFlag==-1 then
    else
        -- 刷新关卡buff数据
        self:updateHeadTech()
    end
end

function storyDialog:switchTab(idx)
    -- self.energyNum = playerVoApi:getEnergy()
    local subLayerSize = CCSizeMake(610,G_VisibleSizeHeight-193)
    local linePosY = -90 -- 调整线圈背景的高度
    local tabPosX = 15
    local tabPosY = 106
    local equipOpenLv=base.heroEquipOpenLv or 30
    if elitePointVoApi:getElitePointSwitch()==true or (base.he==1 and playerVoApi:getPlayerLevel()>=equipOpenLv) then
        subLayerSize = CCSizeMake(600,G_VisibleSizeHeight-275)
        linePosY = -167
        tabPosX = 20
        tabPosY = 118
    end
    
    if (idx == 2) or (idx == 1 and elitePointVoApi:getElitePointSwitch()~=true) then
        -- 调整线圈背景的size
        self.panelLineBg:setContentSize(subLayerSize)
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-160)
    else
        -- 调整线圈背景的size
        self.panelLineBg:setContentSize(subLayerSize)
        self.panelLineBg:setAnchorPoint(ccp(0.5,1))
        self.panelLineBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight+linePosY)
    end
    

    -- 普通关卡
    if self.checkPointTab==nil then
        require "luascript/script/game/scene/gamedialog/storyDialog/checkPointTab"
        self.checkPointTab = checkPointTab:new()
        self.layerTab1 = self.checkPointTab:init(self.layerNum,self,subLayerSize)
        self.layerTab1:setAnchorPoint(ccp(0,0))
        self.layerTab1:setPosition(ccp(tabPosX,tabPosY))
        self.bgLayer:addChild(self.layerTab1,1)  
    end

    if elitePointVoApi:getElitePointSwitch()==true then
        -- 精英关卡
        if self.elitePointTab==nil then
            require "luascript/script/game/scene/gamedialog/storyDialog/elitePointTab"
            self.elitePointTab = elitePointTab:new()
            self.layerTab2 = self.elitePointTab:init(self.layerNum,self,subLayerSize)
            self.layerTab2:setAnchorPoint(ccp(0,0))
            self.layerTab2:setPosition(ccp(tabPosX,tabPosY))
            self.bgLayer:addChild(self.layerTab2,1)
        end
    end

    if base.he==1 then
        -- 装备探索
        if self.heroEquipExploreTab==nil then
            local function createExploreTab()
                if self.bgLayer==nil then
                    do return end
                end
                require "luascript/script/game/scene/gamedialog/storyDialog/heroEquipExploreTab"
                self.heroEquipExploreTab = heroEquipExploreTab:new()
                self.layerTab3 = self.heroEquipExploreTab:init(self.layerNum,self,subLayerSize)
                self.layerTab3:setAnchorPoint(ccp(0,0))
                self.bgLayer:addChild(self.layerTab3,1)
                if (self.selectedTabIndex == 2) or (self.selectedTabIndex == 1 and elitePointVoApi:getElitePointSwitch()~=true) then
                    self.layerTab3:setVisible(true)
                    self.layerTab3:setPosition(ccp(tabPosX,tabPosY))
                else
                    self.layerTab3:setVisible(false)
                    self.layerTab3:setPosition(ccp(10000,0))
                end
            end
            if heroEquipChallengeVoApi:getIfNeedSendECRequest()==true then
                local function callbackHandler5(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true then
                        if sData and sData.data and sData.data.hchallenge then
                            heroEquipChallengeVoApi:formatData(sData.data.hchallenge)
                        end
                        createExploreTab()
                    end
                end
                local minpid,maxpid=heroEquipChallengeVoApi:getMinAndMaxPid(1)
                local maxPointNum=heroEquipChallengeVoApi:getMaxPointNum()
                socketHelper:getEquipExploreList(minpid,maxPointNum,callbackHandler5)
            else
                createExploreTab()
            end

        end
    end


    -- 设置默认显示的tab
    if idx==0 then
        self.layerTab1:setVisible(true)
        self.layerTab1:setPosition(ccp(tabPosX,tabPosY))
        
        if self.layerTab2 then
            self.layerTab2:setVisible(false)
            self.layerTab2:setPosition(ccp(10000,0))
        end
        if self.layerTab3 then
            self.layerTab3:setVisible(false)
            self.layerTab3:setPosition(ccp(10000,0))
        end
    elseif idx==1 then
        self.layerTab1:setVisible(false)
        self.layerTab1:setPosition(ccp(10000,0))
        
        if self.layerTab2 then
            self.layerTab2:setVisible(true)
            self.layerTab2:setPosition(ccp(tabPosX,tabPosY))
            if self.layerTab3 then
                self.layerTab3:setVisible(false)
                self.layerTab3:setPosition(ccp(10000,0))
            end
        else
           if self.layerTab3 then
                self.layerTab3:setVisible(true)
                self.layerTab3:setPosition(ccp(tabPosX,tabPosY))
            end
        end
    elseif idx==2 then
        self.layerTab1:setVisible(false)
        self.layerTab1:setPosition(ccp(10000,0))
        
        if self.layerTab2 then
            self.layerTab2:setVisible(false)
            self.layerTab2:setPosition(ccp(10000,0))
        end
        
        if self.layerTab3 then
            self.layerTab3:setVisible(true)
            self.layerTab3:setPosition(ccp(tabPosX,tabPosY))
        end
    end
end

--点击tab页签 idx:索引
function storyDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding()==true then
        if idx==1 then
            do
                return
            end
        end
    end
    PlayEffect(audioCfg.mouseClick)
	self:tabClickColor(idx)
    self:switchTab(idx)
    if idx==0 then
        self:showHeadTech(true)
        self:showEliteBottomInfo(false)
        self:showHeroEquipBottomInfo(false)
    elseif idx == 1 then
        if self.elitePointTab then
            self:showHeadTech(false)
            self:showEliteBottomInfo(true)
            self:showHeroEquipBottomInfo(false)
        else
            self:showHeadTech(false)
            self:showEliteBottomInfo(false)
            self:showHeroEquipBottomInfo(true)
        end
    elseif idx == 2 then
        self:showHeadTech(false)
        self:showEliteBottomInfo(false)
        self:showHeroEquipBottomInfo(true)
    end
end

-- 更新关卡科技数据
function storyDialog:updateHeadTech()
    local techFlag=checkPointVoApi:getTechFlag()
    if techFlag==-1 then
        local function challengeRewardlistCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                local showFlag = true
                if self.selectedTabIndex~=0 then
                    showFlag = false
                end
                self:showHeadTech(showFlag)
                checkPointVoApi:setTechFlag(1)
            end
        end
        socketHelper:challengeRewardlist(challengeRewardlistCallback)
    else
        local showFlag = true
        if self.selectedTabIndex~=0 then
            showFlag = false
        end
        self:showHeadTech(showFlag)
    end
end

-- 显示关卡科技
function storyDialog:showHeadTech(showFlag)
    if self and self.bgLayer then
        if self.headSprie==nil then
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
            self.headSprie = CCSprite:create("boatImage/story/chapter/story_tech_header.png")
            CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
            self.headSprie:setAnchorPoint(ccp(0.5,0))
            self.bgLayer:addChild(self.headSprie,1)
            if showFlag~=nil then
                self.headSprie:setVisible(showFlag)
                if showFlag==true then
                    self.headSprie:setPosition(ccp(G_VisibleSizeWidth/2,7))
                else
                    self.headSprie:setPosition(ccp(10000,10))
                end
            end

            local challengeTechCfg=checkPointVoApi:getChallengeTechCfg()
            if challengeTechCfg then
                for k,v in pairs(challengeTechCfg) do
                    local index=tonumber(v.cid)
                    if index then
                        local function showTechInfo(object,name,tag)
                            if G_checkClickEnable()==false then
                                do
                                    return
                                end
                            else
                                base.setWaitTime=G_getCurDeviceMillTime()
                            end
                            if self.touchEnable==false then
                                do return end
                            end
                            PlayEffect(audioCfg.mouseClick)
                            smallDialog:showTechInfoDialog("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,4,k)
                        end
                        local size=72
                        local icon=LuaCCSprite:createWithSpriteFrameName(v.icon,showTechInfo)
                        local scale=size/icon:getContentSize().width
                        -- icon:setPosition(ccp(73+size/2+(index-1)*(size+7),self.headSprie:getContentSize().height/2-3))
                        icon:setPosition(ccp(71+size/2+(index-1)*(size),self.headSprie:getContentSize().height/2-3))
                        icon:setScale(scale)
                        icon:setTouchPriority(-(self.layerNum-1)*20-6)
                        self.headSprie:addChild(icon,1)
                        self.iconTab[index]=icon
                        -- table.insert(self.iconTab,icon)


                        local unlock=checkPointVoApi:getTechIsEffect(index)
                        local function tmpFunc()
                        end
                        local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
                        maskSp:setOpacity(255)
                        local spSize=CCSizeMake(icon:getContentSize().width,icon:getContentSize().height)
                        maskSp:setContentSize(spSize)
                        maskSp:setPosition(getCenterPoint(icon))
                        maskSp:setTag(11)
                        icon:addChild(maskSp,2)
                        if unlock==true then
                            maskSp:setVisible(false)
                        else
                            maskSp:setVisible(true)
                        end
                    end
                end
            end
        else
            if showFlag~=nil then
                self.headSprie:setVisible(showFlag)
                if showFlag==true then
                    self.headSprie:setPosition(ccp(G_VisibleSizeWidth/2,7))
                else
                    self.headSprie:setPosition(ccp(10000,10))
                end
            end
        end
        if self.iconTab and SizeOfTable(self.iconTab)>0 then
            for k,v in pairs(self.iconTab) do
                if v then
                    local icon=tolua.cast(v,"LuaCCSprite")
                    if icon then
                        local maskSp=tolua.cast(icon:getChildByTag(11),"LuaCCScale9Sprite")
                        if maskSp then
                            local unlock=checkPointVoApi:getTechIsEffect(k) 
                            if unlock==true then
                                maskSp:setVisible(false)
                            else
                                maskSp:setVisible(true)
                            end
                        end
                    end
                end
            end
        end

        if showFlag == true then
            local passReward = checkPointVoApi:getAllPassedReward()
            if passReward then
                local getReward = FormatItem(passReward.show)
                for k,v in pairs(getReward) do
                    G_addPlayerAward(v.type,v.key,v.id,v.num)
                end
                if passReward.accessory then
                    accessoryVoApi:onRefreshData(passReward.accessory)
                end
                if passReward.armor then
                    for k,v in pairs(passReward.armor) do
                        armorMatrixVoApi:addArmorInfoById(k,v)
                    end
                end 
                local function getRewardFun()
                    G_showRewardTip(getReward)
                end
                checkPointVoApi:setAllPassedReward(nil)
                smallDialog:showAllChapterPassReward("optimize_panel.png",CCRect(157, 123, 2, 2),getlocal("story_chapterReward"),getlocal("story_chapterReward_getAllTip"),getReward,{{str=getlocal("daily_scene_get"),callback=getRewardFun}},self.layerNum+1)
            end
        end
    end
end

function storyDialog:getCheckPointTab()
    if self.checkPointTab then
        return self.checkPointTab
    else
        return nil
    end
end

function storyDialog:getElitePointTab()
    if self.elitePointTab then
        return self.elitePointTab
    else
        return nil
    end
end

function storyDialog:getHeroEquipExploreTab()
    if self.heroEquipExploreTab then
        return self.heroEquipExploreTab
    else
        return nil
    end
end

function storyDialog:tick()
    
    -- 如果剩余能量变化了，则刷新数据
    if self.energyNum~=playerVoApi:getEnergy() then
        self.energyNum = playerVoApi:getEnergy()
        if self.checkPointTab then
            self.checkPointTab:refresh()
        end
        if self.elitePointTab then
            self.elitePointTab:refresh()
        end
        if self.heroEquipExploreTab then
            self.heroEquipExploreTab:refresh()
        end
    end

    if self.checkPointTab then
        -- 刷新地图界面的tick
        if self.checkPointTab.storyMapDialog then
            if self.checkPointTab.storyMapDialog.bgLayer then
                if self.checkPointTab.storyMapDialog.bgLayer:isVisible()==true then
                    self.checkPointTab.storyMapDialog:tick()
                end
            end
        end
    end
    if self.elitePointTab then
        if self.elitePointTab.eliteMapDialog then
            if self.elitePointTab.eliteMapDialog.bgLayer then
                if self.elitePointTab.eliteMapDialog.bgLayer:isVisible()==true then
                    self.elitePointTab.eliteMapDialog:tick()
                end
            end
        end
        -- 每秒判断精英关卡的攻击次数是否变化
        self:checkEliteBattleCount()
        -- 每秒判断精英关卡的用户数据是否重置（跨天重置）
        self:checkEliteBattleCountForToday()
    end
end

function storyDialog:resetForbidLayer()
	
end

function storyDialog:setDisplayOld(bool)
    if self.bgLayer then
        if bool~=nil then
            self.bgLayer:setVisible(bool)
            if self.checkPointTab then
                self.checkPointTab:setDisplay(bool)
            end
            if self.elitePointTab then
                self.elitePointTab:setDisplay(bool)
            end
            if self.heroEquipExploreTab then
                self.heroEquipExploreTab:setDisplay(bool)
            end
        end
    end
end

function storyDialog:setDisplay(bool)
    if self.bgLayer then
        if bool ~= nil then
            if bool == true then
                if self.hideTime then
                    if self.hideTime <= 0 then
                        self.bgLayer:setVisible(true)
                    end
                    self.hideTime = self.hideTime - 1
                else
                    self.bgLayer:setVisible(true)
                end
            else
                self.bgLayer:setVisible(false)
                if self.hideTime then
                    self.hideTime = self.hideTime + 1
                end
            end
            
            if self.checkPointTab then
                self.checkPointTab:setDisplay(bool)
            end
            if self.elitePointTab then
                self.elitePointTab:setDisplay(bool)
            end
            if self.heroEquipExploreTab then
                self.heroEquipExploreTab:setDisplay(bool)
            end
        end
    end
end

-- 只显示章节面板，不显示小关卡界面
function storyDialog:setShow()
    if self.bgLayer then
        self.bgLayer:setVisible(true)
    end
end

-- 只隐藏章节面板，不隐藏小关卡界面
function storyDialog:setHide()
    if self.bgLayer then
        self.bgLayer:setVisible(false)
    end
end

function storyDialog:dispose()

    if self.checkPointTab then
        self.checkPointTab:dispose()
    end
    if self.elitePointTab then
        self.elitePointTab:dispose()
    end
    if self.heroEquipExploreTab then
        self.heroEquipExploreTab:dispose()
    end
    self.heroEquipExploreTab = nil
    storyScene:removeDialog()
    
    self.layerTab1 = nil
    self.layerTab2 = nil
    -- 关卡页签
    self.checkPointTab = nil
    self.elitePointTab = nil -- 精英关卡页签
    -- 关卡科技table
    -- self.storyTechTab = nil
    -- 科技的背景精灵
    self.headSprie = nil

    self.touchEnable = true
    self.iconTab = nil
    self.techNum = nil
	self.energyNum = 0

    self.bottomSprite = nil -- 精英关卡重置次数的背景精灵
    self.eliteBattleCount = 0 -- 精英关卡的可攻击次数
	--self=nil
end

--显示面板,加效果 重写此方法，则moveTo完成后再加载数据
function storyDialog:show()
    -- self.bgLayer:setScaleY(100/self.bgLayer:getContentSize().height)
    local moveTo=CCMoveTo:create(0.3,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        local techFlag=checkPointVoApi:getTechFlag()
        -- 第一次需要申请数据
        if techFlag==-1 then
            -- 刷新关卡buff数据
            self:updateHeadTech()
        end
        if self and self.isCloseing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setHide()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setHide()
                elseif sceneController.curIndex==2 then
                    worldScene:setHide()
                end
                mainUI:setHide()
                self:getDataByType() --只有Email使用这个方法
            end
        end
        base:cancleWait()
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    -- local scaleTo = CCScaleTo:create(0.15,1,1)
    -- local seq = CCSequence:createWithTwoActions(scaleTo,callFunc)
    self.bgLayer:runAction(seq)

    if littleHelperGuide and littleHelperGuide.isGuiding==true then
        littleHelperGuide:toNextStep()
    end
end


function storyDialog:showEliteBottomInfo(showFlag)
    if showFlag==true and self.bottomSprite==nil then
        local function nilFunc( ... )
            -- body
        end
        self.bottomSprite = LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20,20,10,10),nilFunc)
        if self.bottomSprite~=nil then
            self.bottomSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth,100))
            self.bottomSprite:setAnchorPoint(ccp(0.5,0))
            self.bottomSprite:setPosition(ccp(G_VisibleSizeWidth/2,7))
            self.bottomSprite:setOpacity(0)
            self.bgLayer:addChild(self.bottomSprite,1)

            local posX = 50
            if G_getCurChoseLanguage()~="cn" then
                posX = 15
            end
            local lbSize=G_getLS(25,20)
            local OffY=G_getLS(0,-5)
            -- 剩余的攻打次数
            local canBattleLb = GetTTFLabel(getlocal("elite_battle_count",{elitePointVoApi:getEliteBattleNum()}),lbSize)
            canBattleLb:setAnchorPoint(ccp(0,1))
            canBattleLb:setPosition(ccp(posX,self.bottomSprite:getContentSize().height-15+OffY))
            canBattleLb:setTag(101)
            self.bottomSprite:addChild(canBattleLb,1)
            local hasResetNum = elitePointVoApi:getEliteResetNum()
            local canResetNum = elitePointCfg.commonCfg.resetNum[playerVoApi:getVipLevel()+1]
            -- 剩余的购买次数

            local canBuyLb = GetTTFLabelWrap(getlocal("elite_buy_count",{canResetNum-hasResetNum}),lbSize,CCSizeMake(350,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
            canBuyLb:setAnchorPoint(ccp(0,0))
            canBuyLb:setPosition(ccp(posX,15-OffY))
            canBuyLb:setTag(102)
            self.bottomSprite:addChild(canBuyLb,1)

            local function buyEliteBattleFunc()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                local resetGem = elitePointVoApi:getNeedGemForBuy()
                local needGem = resetGem - playerVoApi:getGems()
                if needGem>0 then
                    GemsNotEnoughDialog(nil,nil,needGem,self.layerNum+1,resetGem)
                else
                    local function buyEliteFunc()
                        local function buyEliteBattleCallBack(fn,data)
                            local ret,sData = base:checkServerData(data)
                            if ret==true then
                                if sData.data and sData.data.schallenge and sData.data.schallenge.pernum then
                                    elitePointVoApi:setEliteBattleNum(sData.data.schallenge.pernum)
                                end
                                if sData.data and sData.data.schallenge and sData.data.schallenge.resetnum then
                                    elitePointVoApi:setEliteResetNum(sData.data.schallenge.resetnum)
                                end
                                if sData.data and sData.data.schallenge and sData.data.schallenge.reset_at then
                                    elitePointVoApi:setEliteResetTime(sData.data.schallenge.reset_at)
                                end
                                playerVoApi:setGems(playerVoApi:getGems()-resetGem)
                                self:refreshEliteState()
                            end
                        end
                        -- 第二参数action为1时购买，不传则是同步数据
                        socketHelper:schallengeBuyElite(playerVoApi:getUid(),1,buyEliteBattleCallBack)
                    end
                    if resetGem>0 then
                        local perNum = 0
                        if elitePointCfg and elitePointCfg.commonCfg then
                            perNum = elitePointCfg.commonCfg.pernum
                        end
                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyEliteFunc,getlocal("dialog_title_prompt"),getlocal("elite_buy_count_remind",{resetGem,perNum}),nil,self.layerNum+1)
                    end
                end
            end
            -- 购买按钮
            local buyBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",buyEliteBattleFunc,nil,getlocal("buy"),25)
            buyBtnItem:setTag(1)
            buyBtnItem:setAnchorPoint(ccp(1,0.5))
            buyBtnItem:setPosition(ccp(self.bottomSprite:getContentSize().width-35,self.bottomSprite:getContentSize().height/2))
            local buyBtn=CCMenu:createWithItem(buyBtnItem)
            buyBtn:setPosition(ccp(0,0))
            buyBtn:setTouchPriority(-(self.layerNum-1)*20-10)
            buyBtn:setTag(103)
            self.bottomSprite:addChild(buyBtn,1)

            -- 信息按钮
            local function showInfoFunc()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                local td=smallDialog:new()
                local str1 = getlocal("elite_point_info_1")
                local str2 = getlocal("elite_point_info_2")
                local str3 = getlocal("elite_point_info_3")
                local str4 = getlocal("elite_point_info_4")

                local tabStr = {" ",str4," ",str3," ",str2," ",str1," "}
                local tabColor ={}
                local fontSize = G_t5
                if G_getCurChoseLanguage()=="fr" then
                    fontSize = 25
                end
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,fontSize,tabColor)
                sceneGame:addChild(dialog,self.layerNum+1)
                PlayEffect(audioCfg.mouseClick)
            end
            -- 提示按钮
            local btnY=self.bottomSprite:getContentSize().height/2
            if G_getCurChoseLanguage()=="ru" then
                btnY=btnY+15
            end
            local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfoFunc,11,nil,nil)
            local infoMenu = CCMenu:createWithItem(infoItem)
            infoMenu:setPosition(ccp(self.bottomSprite:getContentSize().width-buyBtnItem:getContentSize().width-infoItem:getContentSize().width-10,btnY))
            infoMenu:setTouchPriority(-(self.layerNum-1)*20-10)
            self.bottomSprite:addChild(infoMenu,1)

            -- 检查一下状态
            self:refreshEliteState()
        end
    elseif showFlag~=nil and self.bottomSprite~=nil then
        self.bottomSprite:setVisible(showFlag)
        if showFlag==true then
            self.bottomSprite:setPosition(ccp(G_VisibleSizeWidth/2,7))
        else
            self.bottomSprite:setPosition(ccp(10000,7))
        end
    end
end

function storyDialog:showHeroEquipBottomInfo(showFlag)
    if showFlag==true and self.heroEquipBSp==nil then
        local function nilFunc( ... )
            -- body
        end
        self.heroEquipBSp = LuaCCScale9Sprite:createWithSpriteFrameName("TaskHeaderBg.png",CCRect(20,20,10,10),nilFunc)
        if self.heroEquipBSp~=nil then
            self.heroEquipBSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,100))
            self.heroEquipBSp:setAnchorPoint(ccp(0.5,0))
            self.heroEquipBSp:setPosition(ccp(G_VisibleSizeWidth/2,7))
            self.heroEquipBSp:setOpacity(0)
            self.bgLayer:addChild(self.heroEquipBSp,1)
            
            local descLb = GetTTFLabelWrap(getlocal("equip_explore_tipDes"),G_t5,CCSizeMake(self.heroEquipBSp:getContentSize().width - 100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            descLb:setAnchorPoint(ccp(0,0.5))
            descLb:setPosition(ccp(20,self.heroEquipBSp:getContentSize().height/2))
            self.heroEquipBSp:addChild(descLb,1)

            -- 信息按钮
            local function showInfoFunc()
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                local td=smallDialog:new()
                local str1 = getlocal("equip_explore_tip_1")
                local str2 = getlocal("equip_explore_tip_2")
                local str3 = getlocal("equip_explore_tip_3")
                local str4 = getlocal("equip_explore_tip_4")
                local str5 = getlocal("equip_explore_tip_5")
                local str6 = getlocal("equip_explore_tip_6")

                local tabStr = {" ",str6," ",str5," ",str4," ",str3," ",str2," ",str1," "}
                local tabColor ={}
                local fontSize = G_t5
                if G_getCurChoseLanguage()=="fr" then
                    fontSize = 25
                end
                local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,fontSize,tabColor)
                sceneGame:addChild(dialog,self.layerNum+1)
                PlayEffect(audioCfg.mouseClick)
            end
            local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfoFunc,11,nil,nil)
            local infoMenu = CCMenu:createWithItem(infoItem)
            infoMenu:setPosition(ccp(self.heroEquipBSp:getContentSize().width-50,self.heroEquipBSp:getContentSize().height/2))
            infoMenu:setTouchPriority(-(self.layerNum-1)*20-10)
            self.heroEquipBSp:addChild(infoMenu,1)
        end
    elseif showFlag~=nil and self.heroEquipBSp~=nil then
        self.heroEquipBSp:setVisible(showFlag)
        if showFlag==true then
            self.heroEquipBSp:setPosition(ccp(G_VisibleSizeWidth/2,7))
        else
            self.heroEquipBSp:setPosition(ccp(10000,7))
        end
    end
end

function storyDialog:checkEliteBattleCount( ... )
    if self.eliteBattleCount~=elitePointVoApi:getEliteBattleNum() then
        self.eliteBattleCount = elitePointVoApi:getEliteBattleNum()
        self:refreshEliteState()
    end
end

function storyDialog:refreshEliteState()
    if self.bottomSprite~=nil then
        -- 可攻击次数
        local canBattleLb = tolua.cast(self.bottomSprite:getChildByTag(101),"CCLabelTTF")
        if canBattleLb~=nil then
            local battleCount = elitePointVoApi:getEliteBattleNum()
            canBattleLb:setString(getlocal("elite_battle_count",{battleCount}))
            print(getlocal("elite_battle_count",{battleCount}))
        end
        
        -- 已经购买的次数
        local hasResetNum = elitePointVoApi:getEliteResetNum()
        -- 可购买的次数
        local canResetNum = elitePointCfg.commonCfg.resetNum[playerVoApi:getVipLevel()+1]
        -- 剩余购买次数
        local buyCount = canResetNum-hasResetNum
        -- 可购买次数
        local canBuyLb = tolua.cast(self.bottomSprite:getChildByTag(102),"CCLabelTTF")
        if canBuyLb~=nil then
            print(getlocal("elite_buy_count",{buyCount}))
            canBuyLb:setString(getlocal("elite_buy_count",{buyCount}))
        end

        -- 购买按钮状态
        local buyBtn = tolua.cast(self.bottomSprite:getChildByTag(103),"CCMenu")
        if buyBtn~=nil then
            local buyItem = tolua.cast(buyBtn:getChildByTag(1),"CCMenuItemSprite")
            local enable = (buyCount>0)
            if buyItem:isEnabled()~=enable then
                buyItem:setEnabled(enable)
            end
        end
    end
end

function storyDialog:checkEliteBattleCountForToday()
    -- 只有在精英关卡的界面才会刷新
    if self.selectedTabIndex==1 then
        -- 最近一次的重置时间
        local resetTime = elitePointVoApi:getEliteResetTime()
        -- 如果不是当天了，需要重置
        if G_isToday(resetTime)==false then
            -- 默认的攻击次数
            local battleCount = elitePointCfg.commonCfg.pernum

            local acVo = activityVoApi:getActivityVo("armorStreng")
            if acVo and acVo.addNum then
                battleCount=battleCount+acVo.addNum
            end

            -- 已经购买次数重置为0
            local resetNum = 0
            elitePointVoApi:setEliteBattleNum(battleCount)
            elitePointVoApi:setEliteResetNum(resetNum)
            elitePointVoApi:setEliteResetTime(base.serverTime)
            self:refreshEliteState()
        end
    end
end

--进入关卡下一章
function storyDialog:toNextCheckPoint()
    if self.checkPointTab then
        if self.checkPointTab.storyMapDialog then
            self.checkPointTab.storyMapDialog:closeDialog()
        end
        self.checkPointTab:clearMapDialog()
        self.checkPointTab:playUnlockAction()
    end
end



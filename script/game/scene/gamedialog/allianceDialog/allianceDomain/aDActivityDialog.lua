-- 公海争夺战入口
aDActivityDialog=commonDialog:new()

function aDActivityDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.rewardTv = nil
    nc.rewardData = {}
    nc.rewardNum = 0
    nc.myAllianceRank = -1
    nc.mySelfRank = -1
    nc.dateLb = nil

    G_ap("public/allianceDomain/allianceDomainImage2")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/allianceDomain/allianceDomainActive.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/purpleFlicker.plist")

    G_ap("public/allianceDomain/allianceDomainMiniMap")

    return nc
end

function aDActivityDialog:resetTab()

    self.myAllianceRank = allianceDomainVoApi:getDomainWarMyAllianceRank()
    self.mySelfRank = allianceDomainVoApi:getDomainWarMySelfRank()

    self.panelLineBg:setVisible(false)

    local infoBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,5,5),function()end)
    infoBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,120))
    infoBg:ignoreAnchorPointForPosition(false)
    infoBg:setAnchorPoint(ccp(0.5,1))
    infoBg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-90)
    infoBg:setOpacity(0)
    infoBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(infoBg)

    local fontSize = 22
    local warStatus,warLeftTime = allianceDomainVoApi:getDomainWarStatus()
    self.dateLb = GetTTFLabelWrap(getlocal("allianceDomain_war_status_"..warStatus)..": "..GetTimeStrForFleetSlot(warLeftTime),fontSize+2,CCSizeMake(infoBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop,"Helvetica-Bold")
    self.dateLb:setAnchorPoint(ccp(0,1))
    self.dateLb:setPosition(10,infoBg:getContentSize().height-15)
    if warStatus==2 then
        self.dateLb:setColor(ccc3(249,78,65))
    else
        self.dateLb:setColor(ccc3(243,209,92))
    end
    infoBg:addChild(self.dateLb)

    local infoLb = GetTTFLabelWrap(getlocal("allianceDomain_war_desc",{allianceDomainWar.leveliLimit}),fontSize,CCSizeMake(infoBg:getContentSize().width,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    infoLb:setAnchorPoint(ccp(0,1))
    infoLb:setPosition(10,self.dateLb:getPositionY()-self.dateLb:getContentSize().height-10)
    infoBg:addChild(infoLb)

    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ad_activity_cell_bg.png",CCRect(55,15,5,5),function()end)
    bgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,150))
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(G_VisibleSizeWidth/2,infoBg:getPositionY()-infoBg:getContentSize().height-1)
    bgSp:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(bgSp)

    local bgHeaderSp = CCSprite:createWithSpriteFrameName("ad_activity_boss_header.png")
    bgHeaderSp:setAnchorPoint(ccp(0.5,1))
    bgHeaderSp:setPosition(bgSp:getContentSize().width/2,bgSp:getContentSize().height+5)
    bgSp:addChild(bgHeaderSp)

    local bossReward = FormatItem(allianceDomainWar.bossReward,nil,true)
    local bossRewardNum = SizeOfTable(bossReward)
    local rewardPosTb = G_getIconSequencePosx(2,100,bgSp:getContentSize().width/2,bossRewardNum)
    for k,v in pairs(bossReward) do
        local iconSp = G_getItemIcon(v,80,true,self.layerNum+1)
        iconSp:setPosition(rewardPosTb[k],bgSp:getContentSize().height/2-15)
        iconSp:setTouchPriority(-(self.layerNum-1)*20-5)
        G_addRectFlicker2(bgSp,1,1,2,"p",ccp(iconSp:getPositionX(),iconSp:getPositionY()),1)
        bgSp:addChild(iconSp,2)

        if v.id==4754 or v.id==4756 then
            iconSp:setScale(55/iconSp:getContentSize().width)
            local iconBg = CCSprite:createWithSpriteFrameName("equipBg_purple.png")
            iconBg:setScale(80/iconBg:getContentSize().height)
            iconBg:setPosition(iconSp:getPositionX(),iconSp:getPositionY())
            bgSp:addChild(iconBg,1)
        end
    end

    local rewardTitleLb = GetTTFLabelWrap(getlocal("allianceDomain_war_reward_3"),G_getLS(23,16),CCSizeMake(185,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardTitleLb:setAnchorPoint(ccp(0.5,0.5))
    rewardTitleLb:setPosition(bgHeaderSp:getContentSize().width/2,bgHeaderSp:getContentSize().height/2+4)
    rewardTitleLb:setColor(ccc3(101,227,254))
    bgHeaderSp:addChild(rewardTitleLb)

    local topBorderSp = CCSprite:createWithSpriteFrameName("aD_line2.png")
    topBorderSp:setAnchorPoint(ccp(0.5,1))
    topBorderSp:setPosition(G_VisibleSizeWidth/2,bgSp:getPositionY()-bgSp:getContentSize().height-10)
    self.bgLayer:addChild(topBorderSp,2)

    local tabBtnBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(5,5,5,5),function()end)
    tabBtnBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,45))
    tabBtnBg:ignoreAnchorPointForPosition(false)
    tabBtnBg:setAnchorPoint(ccp(0.5,1))
    tabBtnBg:setPosition(G_VisibleSizeWidth/2,topBorderSp:getPositionY()-topBorderSp:getContentSize().height-1)
    tabBtnBg:setOpacity(0)
    tabBtnBg:setTouchPriority(-(self.layerNum-1)*20-3)
    self.bgLayer:addChild(tabBtnBg)

    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
        v = nil
    end
    self.allTabs = {}

    local function tabClick(idx)
        self:tabClick(idx)
    end
    local tabMenu = CCMenu:create()
    local tabStr = {getlocal("allianceDomain_war_reward_1"),getlocal("allianceDomain_war_reward_2")}
    for k,v in pairs(tabStr) do
        local tabItem = CCMenuItemImage:create("newBigTabBtn.jpg","newBigTabBtn_donw.jpg","newBigTabBtn_donw.jpg")
        tabItem:registerScriptTapHandler(tabClick)
        if k==1 then
            tabItem:setAnchorPoint(ccp(1,1))
            tabItem:setPosition(G_VisibleSizeWidth/2-1,topBorderSp:getPositionY()-topBorderSp:getContentSize().height-1)
        else
            tabItem:setAnchorPoint(ccp(0,1))
            tabItem:setPosition(G_VisibleSizeWidth/2+1,topBorderSp:getPositionY()-topBorderSp:getContentSize().height-1)
        end
        tabMenu:addChild(tabItem)
        tabItem:setTag(k)
        self.allTabs[k] = tabItem

        local lb=GetTTFLabelWrap(v,23,CCSizeMake(tabItem:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        lb:setPosition(CCPointMake(tabItem:getContentSize().width/2,tabItem:getContentSize().height/2))
        tabItem:addChild(lb,1)
        lb:setTag(31)
        if k~=1 then
            lb:setColor(G_tabTitleColorUnselected)
        else
            lb:setColor(G_tabTitleColorSelected)
        end
    end
    tabMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tabMenu:setPosition(0,0)
    self.bgLayer:addChild(tabMenu)
    self:tabClick(1)
end

function aDActivityDialog:tabClick(idx)
    self.oldSelectedTabIndex=self.selectedTabIndex
    for k,v in pairs(self.allTabs) do
        local tabBtnLabel=tolua.cast(v:getChildByTag(31),"CCLabelTTF")
        if v:getTag()==idx then
            v:setEnabled(false)
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(183,247,255))
            end
            self.selectedTabIndex=idx
        else
            v:setEnabled(true)
            if tabBtnLabel then
                tabBtnLabel:setColor(ccc3(112,148,163))
            end
        end
    end
    self:refreshTv()
end

function aDActivityDialog:refreshTv()
    self.rewardNum = 0
    if self.selectedTabIndex==1 then
        self.rewardData = allianceDomainWar.allianceRankReward
    else
        self.rewardData = allianceDomainWar.personRankReward
    end
    self.rewardNum = SizeOfTable(self.rewardData)
    if self.rewardTv then
        self.rewardTv:reloadData()
    end
    if allianceDomainVoApi:checkStatusCanGetReward()==true then
        self:showRewardGet()
    end
end

-- 显示未领取奖励
function aDActivityDialog:showRewardGet()
    -- 是否有奖可领
    local isCanReward = 0 -- 1=军团奖励 2=个人奖励
    local rewardIdx = -1 -- 名次
    if self.selectedTabIndex==1 then
        if allianceDomainVoApi:checkDomainWarAllianceReward()==true then
            isCanReward = 1
            rewardIdx = allianceDomainVoApi:getDomainWarMyAllianceRank()
        end
    else
        if allianceDomainVoApi:checkDomainWarPersonReward()==true then
            isCanReward = 2
            rewardIdx = allianceDomainVoApi:getDomainWarMySelfRank()
        end
    end
    for k=1,2 do
        if self["rewardBg"..k] then
            self["rewardBg"..k]:setPositionX(-9999)
            self["rewardBg"..k]:setVisible(false)
        end
    end
    if isCanReward>0 then
        local rewardData
        for k,v in pairs(self.rewardData) do
            if v[1]==rewardIdx then
                rewardData = v[2]
                do break end
            else
                if type(v[1])=="table" then
                    if v[1][2]==-1 then
                        rewardData = v[2]
                        do break end
                    else
                        if rewardIdx>=v[1][1] and rewardIdx<=v[1][2] then
                            rewardData = v[2]
                            do break end
                        end
                    end
                end
            end
        end
        if rewardData then
            rewardData = FormatItem(rewardData,nil,true)
            if self["rewardBg"..isCanReward]==nil then

                local rewardBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(1, 1, 1, 1),function()end)
                rewardBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-530))
                rewardBg:setAnchorPoint(ccp(0.5,0))
                rewardBg:setPosition(ccp(G_VisibleSizeWidth/2,92))
                rewardBg:setTouchPriority(-(self.layerNum-1)*20-5)
                rewardBg:setOpacity(180)
                self.bgLayer:addChild(rewardBg,3)

                local rewardNum = SizeOfTable(rewardData)
                local rewardPosTb = G_getIconSequencePosx(2,110,rewardBg:getContentSize().width/2,rewardNum)
                for k,v in pairs(rewardData) do
                    local iconSp = G_getItemIcon(v,80,true,self.layerNum+1,nil,nil,nil,nil,nil,true,80,20,true)
                    iconSp:setPosition(rewardPosTb[k],rewardBg:getContentSize().height/2)
                    iconSp:setTouchPriority(-(self.layerNum-1)*20-6)
                    rewardBg:addChild(iconSp)
                end

                local rewardTitleLb = GetTTFLabelWrap(getlocal("allianceDomain_war_reward_title",{getlocal("allianceDomain_war_reward_"..isCanReward),(rewardIdx<0) and "20+" or rewardIdx}),23,CCSizeMake(rewardBg:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                rewardTitleLb:setAnchorPoint(ccp(0.5,0.5))
                rewardTitleLb:setPosition(rewardBg:getContentSize().width/2,rewardBg:getContentSize().height*3/4)
                rewardBg:addChild(rewardTitleLb)

                local function getRewardHandler()
                    if allianceDomainVoApi:checkStatusCanGetReward()==true then
                        local ismaster = nil
                        -- 第一名的军团长可以领取boss奖励
                        if rewardIdx==1 and allianceDomainVoApi:checkIfCanPublieTask()==true then
                            ismaster = 1
                        end
                        local function getRewardCallBack(showMasterReward)
                            if self["rewardBg"..isCanReward] then
                                self["rewardBg"..isCanReward]:removeFromParentAndCleanup(true)
                                self["rewardBg"..isCanReward] = nil
                            end
                            if self.selectedTabIndex==1 then
                                allianceDomainVoApi:setMyAllianceReward(false)
                            else
                                allianceDomainVoApi:setMySelfReward(false)
                            end
                            local addRewardTb = {}
                            -- 海神奖励
                            if showMasterReward==1 then
                                local bossReward = FormatItem(allianceDomainWar.bossReward,nil,true)
                                for k,v in pairs(bossReward) do
                                    table.insert(addRewardTb,v)
                                end
                            end
                            for k,v in pairs(rewardData) do
                                table.insert(addRewardTb,v)
                            end
                            for k,v in pairs(addRewardTb) do
                                G_addPlayerAward(v.type,v.key,v.id,v.num)
                            end
                            G_showRewardTip(addRewardTb)
                        end
                        if self.selectedTabIndex==1 then
                            if allianceDomainVoApi:checkDomainWarAllianceReward()==false then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8301"),28)
                                do return end
                            end
                            
                            allianceDomainVoApi:requestGetAllianceReward(getRewardCallBack,rewardIdx,ismaster)
                        else
                            if allianceDomainVoApi:checkDomainWarPersonReward()==false then
                                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("backstage8301"),28)
                                do return end
                            end
                            allianceDomainVoApi:requestGetPersonReward(getRewardCallBack,rewardIdx)
                        end
                    else
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_no_reward_time"),28)
                    end
                end
                local getItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",getRewardHandler,nil,getlocal("ac_anniversary2_btn_get"),23)
                getItem:setAnchorPoint(ccp(0.5,0.5))
                getItem:setScale(0.85)
                getItem:setPosition(ccp(rewardBg:getContentSize().width/2,rewardBg:getContentSize().height/4))

                local btnMenu=CCMenu:createWithItem(getItem)
                btnMenu:setTouchPriority(-(self.layerNum-1)*20-6)
                btnMenu:setPosition(ccp(0,0))
                rewardBg:addChild(btnMenu,1)

                self["rewardBg"..isCanReward] = rewardBg
            else
                self["rewardBg"..isCanReward]:setPositionX(G_VisibleSizeWidth/2)
                self["rewardBg"..isCanReward]:setVisible(true)
            end
        end
    end
end

--设置对话框里的tableView
function aDActivityDialog:initTableView()

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tvHeight = G_VisibleSizeHeight-545
    self.rewardTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,tvHeight),nil)
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.rewardTv:setAnchorPoint(ccp(0,0))
    self.rewardTv:setPosition(ccp(0,100))
    self.bgLayer:addChild(self.rewardTv,2)
    self.rewardTv:setMaxDisToBottomOrTop(120)

    local tvBg = LuaCCScale9Sprite:createWithSpriteFrameName("adCommonBg.png",CCRect(318, 2, 2, 1),function()end)
    tvBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,tvHeight+15))
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(G_VisibleSizeWidth/2,92))
    self.bgLayer:addChild(tvBg)

    local btnBg = LuaCCSprite:createWithSpriteFrameName("ladder_bottom_bg.png",function()end)
    btnBg:setAnchorPoint(ccp(0.5,0))
    btnBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    btnBg:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(btnBg)

    local function reportHandler( ... )
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDDomainWarHelpDialog"
        local td=aDDomainWarHelpDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,nil,nil,getlocal("allianceDomain_shop_info_1"),true,self.layerNum+1)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local reportItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",reportHandler,nil,getlocal("allianceDomain_shop_info_1"),23)
    reportItem:setScale(0.85)
    reportItem:setAnchorPoint(ccp(0.5,0.5))
    reportItem:setPosition(ccp(btnBg:getContentSize().width/4-25,btnBg:getContentSize().height/2))
    
    local signUpItem = nil
    if allianceDomainVoApi:checkIsDomainWarStart()==true then
        local function signUpHandler( ... )
            PlayEffect(audioCfg.mouseClick)
            allianceDomainVoApi:showSignUpListSmallDialog(self.layerNum+1,self)
        end
        signUpItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",signUpHandler,nil,getlocal("allianceDomain_war_sign_alliance"),23)
        signUpItem:setAnchorPoint(ccp(0.5,0.5))
        signUpItem:setScale(0.85)
        signUpItem:setPosition(ccp(btnBg:getContentSize().width/2,btnBg:getContentSize().height/2))
    else
        local function signUpHandler( ... )
            PlayEffect(audioCfg.mouseClick)
            if allianceVoApi:isHasAlliance()==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_sign_no_alliance"),28)
                do return end
            end
            -- 准备期才可报名
            if allianceDomainVoApi:getDomainWarStatus()~=0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_signup_status"),28)
                do return end
            end
            -- 需要海域主基地正常
            if allianceDomainVoApi:getAreaStatus()~=1 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_need_build"),28)
                do return end
            end
            -- 需要海域主基地到达十级
            if allianceDomainVoApi:checkCanJoinDomainWar()==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_need_level",{allianceDomainWar.leveliLimit}),28)
                do return end
            end
            -- 需要军团长报名
            if allianceDomainVoApi:checkIsLeader()==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_allot_prompt"),28)
                do return end
            end
            -- 已经报名过了
            if allianceDomainVoApi:checkSelfAllianceSignUp()==true then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_war_signup_prompt"),28)
                do return end
            end
            local function signUpCallBack()
                PlayEffect(audioCfg.mouseClick)
                if signUpItem then
                    signUpItem:setEnabled(false)
                    local btnLb = tolua.cast(signUpItem:getChildByTag(11),"CCLabelTTF")
                    if btnLb then
                        btnLb:setString(getlocal("dimensionalWar_has_signup"))
                    end
                end
                -- 报名成功
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("serverwarteam_signup_success"),28)
            end
            allianceDomainVoApi:domainWarSignUp(signUpCallBack)
        end
        local btnEnable = true
        local signUpStr = getlocal("dimensionalWar_help_title2")
        if allianceDomainVoApi:checkSelfAllianceSignUp()==true then
            signUpStr = getlocal("dimensionalWar_has_signup")
            btnEnable = false
        end
        if allianceDomainVoApi:getDomainWarStatus()==4 then
            signUpStr = getlocal("activity_heartOfIron_over")
            btnEnable = false
        end
        signUpItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",signUpHandler,nil,signUpStr,23,11)
        signUpItem:setAnchorPoint(ccp(0.5,0.5))
        signUpItem:setScale(0.85)
        signUpItem:setEnabled(btnEnable)
        signUpItem:setPosition(ccp(btnBg:getContentSize().width/2,btnBg:getContentSize().height/2))
    end

    local function rankHandler( ... )
        PlayEffect(audioCfg.mouseClick)
        allianceDomainVoApi:showAllianceDomainRankDialog(self.layerNum+1)
    end
    local rankItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",rankHandler,nil,getlocal("mainRank"),23)
    rankItem:setAnchorPoint(ccp(0.5,0.5))
    rankItem:setScale(0.85)
    rankItem:setPosition(ccp(btnBg:getContentSize().width*3/4+25,btnBg:getContentSize().height/2))

    local btnMenu=CCMenu:createWithItem(reportItem)
    btnMenu:addChild(rankItem)
    if signUpItem then
        btnMenu:addChild(signUpItem)
    end
    btnMenu:setTouchPriority(-(self.layerNum-1)*20-5)
    btnMenu:setPosition(ccp(0,0))
    btnBg:addChild(btnMenu,1)

    base:addNeedRefresh(self)
end

function aDActivityDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.rewardNum
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth,140)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local cellWidth = G_VisibleSizeWidth
        local cellHeight = 140
        local headPosX = {75,210,355,515}
        local fontSize = 22
        if self.rewardData[idx+1] then

            local reward = self.rewardData[idx+1]

            local backBgSp = LuaCCScale9Sprite:createWithSpriteFrameName("ad_activity_cell_bg.png",CCRect(55,15,5,5),function()end)
            backBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,cellHeight-5))
            backBgSp:setAnchorPoint(ccp(0.5,0.5))
            backBgSp:setPosition(cellWidth/2,cellHeight/2)
            cell:addChild(backBgSp)

            if idx<3 then
                local headerSp=CCSprite:createWithSpriteFrameName("ad_activity_header_"..(idx+1)..".png")
                headerSp:setAnchorPoint(ccp(0,1))
                headerSp:setPosition(0,backBgSp:getContentSize().height)
                backBgSp:addChild(headerSp,1)
            end

            local rankStr = ""
            if reward[1] and type(reward[1])=="table" then
                rankStr = reward[1][1].."~"
                if reward[1][2]<reward[1][1] then
                    rankStr = rankStr..getlocal("infinity")
                else
                    rankStr = rankStr..reward[1][2]
                end
            else
                rankStr = reward[1]
            end
            local rankLb =  GetTTFLabelWrap(getlocal("rankOne",{rankStr}),fontSize,CCSizeMake(cellWidth/2,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
            rankLb:setAnchorPoint(ccp(0,0.5))
            rankLb:setPosition(25,backBgSp:getContentSize().height-17)
            backBgSp:addChild(rankLb,2)

            local rewardTb = FormatItem(reward[2],nil,true)
            local rewardNum = SizeOfTable(rewardTb)
            for k,v in pairs(rewardTb) do
                local function checkTv()
                    if self.rewardTv and self.rewardTv:getIsScrolled()==false then
                        return true
                    else
                        return false
                    end
                end
                local iconSp = G_getItemIcon(v,80,true,self.layerNum+1,checkTv,nil,nil,nil,nil,true,nil,20,true)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(30+(k-1)*110,cellHeight/2-20)
                iconSp:setTouchPriority(-(self.layerNum-1)*20-2)
                backBgSp:addChild(iconSp)
            end
        end
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then
    elseif fn=="ccTouchEnded"  then
    end
end

function aDActivityDialog:doUserHandler()
    
end

function aDActivityDialog:tick()
    if self.dateLb then
        local warStatus,warLeftTime = allianceDomainVoApi:getDomainWarStatus()
        self.dateLb:setString(getlocal("allianceDomain_war_status_"..warStatus)..": "..GetTimeStrForFleetSlot(warLeftTime))
        if warStatus==2 then
            self.dateLb:setColor(ccc3(249,78,65))
        else
            self.dateLb:setColor(ccc3(243,209,92))
        end
    end
    if allianceDomainVoApi:checkStatusCanGetReward()==false then
        for k=1,2 do
            if self["rewardBg"..k] then
                self["rewardBg"..k]:removeFromParentAndCleanup(true)
                self["rewardBg"..k] = nil
            end
        end
    end
end

function aDActivityDialog:dispose()
    base:removeFromNeedRefresh(self)
    self.rewardTv = nil
    self.rewardData = nil
    self.rewardNum = nil
    self.dateLb = nil
    self = nil

    G_rp("public/allianceDomain/allianceDomainMiniMap")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/allianceDomain/allianceDomainActive.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/allianceDomain/allianceDomainActive.pvr.ccz")

    G_rp("public/allianceDomain/allianceDomainImage2")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/purpleFlicker.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/purpleFlicker.png")
end





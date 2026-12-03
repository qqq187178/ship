require "luascript/script/game/scene/gamedialog/allianceDialog/allianceWar2/allianceWar2OverviewDialog"
mainUI={
    myUILayer,
    mySpriteMain,
    mySpriteLeft,
    mySpriteRight,
    mySpriteDown,
    mySpriteWorld,
    m_labelMoney,
    m_labelMoneyBottom,
    m_labelGold,
    m_labelR1,
    m_labelR2,
    m_labelR3,
    m_labelR4,
    m_labelLevel,
    m_menuToggle,
    m_menuToggleSmall,
    tv,
    m_luaSpTab,
    m_luaLayer,
    m_luaSp1,
    m_luaSp2,
    m_luaSp3,
    m_luaSp4,
    m_luaSp5,
    m_luaSp6,
    m_luaSp7,
    m_luaSpBuff,
  m_luaSpBuffSp1,
 m_luaSpBuffSp2,
 m_luaSpBuffSp3,
 m_luaSpBuffSp4,
    m_skillHeigh,
    m_dis,
    m_luaTime,
    m_pointLuaSp,
    m_pointVip,
    m_vipLevel,
    m_iconScaleX,
    m_iconScaleY,
    m_dailySp=nil,
    m_taskSp,
    m_enemyComingSp,
    m_countdownLabel,
    m_travelSp,
    m_travelTimeLabel,
    -- m_travelType,
    hcgcBtn,
    m_newsNumTab,
    m_lastSearchXValue=0,
    m_lastSearchYValue=0,
    m_chatBg,
    m_chatBtn,
    m_labelLastType,
    m_labelLastMsg,
    m_labelLastName,
    m_bookmak,
    m_labelX,
    m_labelY,
    m_flagTab={},
    needRefreshPlayerInfo=false,
    m_rankMainUI=nil,
    m_rechargeBtn,
    m_showWelcome=true,
    m_newGiftsSp=nil,
    m_dailyRewardSp,
    m_acAndNoteSp, -- 活动和新闻图标
    -- dialog_acAndNote, -- 活动和公告的弹出面板
    m_leftIconTab={},
  m_rightTopIconTab = {},
    m_isNewGuide=nil,
    m_isShowDaily=nil,
    m_newYearIcon=nil,
    m_noticeIcon=nil,
    m_helpDefendIcon=nil,
    m_helpDefendLabel=nil,
    m_signIcon=nil,
    m_functionBtnTb={},
    fbInviteBtnHasShow=false,
    CoffeeForumBtnHasShow=false,
    -- onlinePackageBtn = nil,
    tenxunhuodongBtn = nil,
    nameLb,
    isShowNextDay=false,
    mainUIBTNTb={},
    btnList={},
    btnTipsList={},
    isShowEvaluate=false,
    isShowAct=false,

    isClickFirstRechargeBtn=false,
    firstRechargeBg=nil,
    firstRechargeFlicker=nil,
    m_joinAllianceSp=nil,

    isShowplatformAwards =false,
    isRequestPlatformAwards=false,
    
    taskFlicker = nil,-- 任务按钮上的动画
    m_mainTaskBg=nil,--主线任务背景
    m_mainTaskBtn=nil,--展开和收起主线任务按钮
    showMainTask=true,--主线任务是否展开
    -- mainTaskBgCanMove=true,
    isNewGuideShow=true,--是否是新手引导显示主线任务
    m_showInterval=10,--显示时间间隔
    m_lastShowTime=0,--上一次显示的时间
    m_lastMainTaskId=0,--上一次显示的主线任务id
    m_lastFinish=nil,--上一次显示的主线任务是否完成
    m_mtRefresh=true,--是否重置主线任务
    isShowFundsExtract=nil,--是否显示过提取军团跨服战资金面板
    m_showFriendTime=300,--定时拉好友数据
    
    addChangename=true,--是否加载玩家改名面板

    isbuildingID=-1,
    -- tipIcons = nil, -- 屏幕下方的提示按钮（签到，每日抽奖，公告，奖励通知）
    -- tipIconsMax = 4,-- 屏幕下方的提示按钮最多展示个数
    -- ellipsisTable = nil,-- 屏幕下方的提示按钮旁的省略符号
    -- moreTips = false,--屏幕下方的提示按钮是否未显示全
    -- mainTaskFlag = false,-- 屏幕下方的主任务按钮是否显示

    m_haveAddDirectSign=false, --是否已经添加方向标
    m_directSign=nil,--方向标按钮，self.mainUI的子节点，tag为3001
    m_directSignItem=nil, --方向标图标
    m_distanceLabel=nil,--方向标上面的距离显示label，m_directSign的子节点，tag为3002
    m_angle=0,

    -- 2015.06.04 
    m_travelFlag=0, --增加敌军来袭、出征、协防的标记位
    m_hasEnemyNum=0, --敌军来袭的数量
    m_attackSoltNum=0, --出征的数量
    m_helpDefendNum=0, --协防的数量

    -- 活动图标的坐标
    m_activityIconPosX=587,
    m_activityIconPosY=G_VisibleSizeHeight-142,
    -- 右上角第一排图标的坐标起点
    m_leftIconPosX=587,
    m_leftIconPosY=G_VisibleSizeHeight-142,
    -- 右上角第二排图标的坐标起点
    m_rightTopIconPosX=587,
    m_rightTopIconPosY=G_VisibleSizeHeight-237,

    m_changePosXWhenIconsHide = 9999,--当需要图标隐藏时图标跳到屏幕外面的移动位置

    --新增 基地右下侧功能按钮队列
    -- m_pointFuncSp,-- 基地右侧按钮的坐标
    -- m_funcBtnTab,--存储基地右下侧功能按钮
    -- m_menuToggleFunc,--基地右下侧功能缩放按钮
    -- funcQueueBtnList={},--功能按钮队列
    guideGirl=nil,--小助手图标

    lastClickLevel=0,
    guideHelperDialogSp=nil,
    playerLevelUpgradeSp=nil,
    skillLevelUpgradeSp=nil,
    commandedLevelUpgradeSp=nil,
    taskItemlb=nil,

    tomorrowPowerSp=nil, -- 明日战力暴增
    tomorrowPowerLabel=nil, -- 明日战力暴增倒计时label

    m_luaSpStateTab={}, -- 标记左侧快捷键的状态

    needRefreshBoomInfo=false, -- 是否需要更新繁荣度信息


    goldSpForAnim = nil, -- 金币按钮

    showMiniFleetSlotFlag = false, -- 是否显示行军队列小面板
    miniFleetSlotLayer = nil, -- 行军队列缩略小面板
    miniFleetSlotTv = nil, -- 行军队列缩略的tableview
    fleetSlotTab = nil, -- 行军队列数据
    tickFleetIcon = {}, -- 用于刷新行军队列的icon
    tickFleetTimer = {}, -- 用于刷新行军队列的进度条
    enemyCommingBtn = nil, -- 敌军来袭的按钮 只在世界界面显示

    rewardCenterBtn = nil, -- 领奖中心的按钮

    isShowCreateNameDialog = nil,--是否已经打开起名字面板

    rewardCenterBtnBg = nil, -- 奖励中心
    gatherResLbTb=nil, --金矿系统存放采集资源的数量标签

    luaSpMenu = nil, -- 左侧快捷键的menu

    firstOpenPlayPanel = nil,--新手引导结束后第一次进入世界自动弹出世界玩法面板

    hideMainTaskFlag==false, -- 屏蔽主线任务
    deviceTimeBkg=nil,
    deviceTimeLb=nil,
    tipBkg=nil,
    deviTimeAddX=0,--德国显示设备时间，ui位移

    sevendaysBtn=nil,--开服七日狂欢
    sjbBtn=nil, --2018世界杯
    worldCupLiHuaTb=nil,--世界杯礼花集合
    anniversary3Btn=nil,--2018三周年
    anniversary4Btn=nil,--2019四周年
    anniversary5Btn=nil,--2五周年
    newYearAcBtn=nil,-- 2021新年活动组


    invaderLayer = nil,--国土保卫战入口信息框
    findInvader = nil,--国土保卫战查找入侵军按钮
    invaderLayerPosY=nil,--国土保卫战入口位置

    hbyBtn = nil,--红包雨抢红包按钮

    fireLandBtn = nil, -- 火焰岛入口

    hc_isShow = true, -- 默认显示任务快捷

    naNewRebindSD = nil, -- 北美新版绑定账号

    require "luascript/script/componet/popDialog",
}

function mainUI:initButton()
   --b1:关卡，b2:部队，b3:配件，b4:商店，b5:背包，b6:邮件，b7:排行榜，b8:兑换，b9:帮助，b10:官网,b11:设置
   local function callback1()--关卡s
        if G_getCache("hcgc_task_guid9")=="true" then
            hcgcGuide:stopGuide()
            G_setCache("hcgc_task_guid9","false")
        elseif G_getCache("hcgc_task_guid10")=="true" then
            hcgcGuide:stopGuide()
            G_setCache("hcgc_task_guid10","false")
        end

        local tCfg=hcgcVoApi:isTaskIngByType_chapter()
        if tCfg then
            hcgcVoApi:showCleanPanel(3, tCfg)

            if newGuidMgr and newGuidMgr:isNewGuiding() and newGuidMgr.checkIfOpenChapter then
                newGuidMgr:checkIfOpenChapter()
            end
            do return end
        end
        
      if newGuidMgr:checkIfOpenStoryMap() == true then
        storyScene:setShow(1)
        local dlayerNum=4
        local sid=checkPointVoApi:getUnlockNum()
        local storyMapDialog,checkPointTab=storyScene:getStoryMap(sid)
        local dialog=storyMapDialog:init(dlayerNum,checkPointTab)
        sceneGame:addChild(dialog,dlayerNum)
      else
        storyScene:setShow()
      end

      newGuidMgr:toNextAfterDone()
      local menuItem=self.m_functionBtnTb["b1"]
      if(menuItem~=nil)then
          G_removeFlicker(menuItem)
      end

    end
    local function callback2()--背包
        local td=shopVoApi:showPropDialog(3,true)

    end

    local function callback3()--邮件
        emailVoApi:showMainDialog(3)
    end

    local function callback4()--任务
        if G_checkClickEnable()==false then
        do
            return
        end
        else
              base.setWaitTime=G_getCurDeviceMillTime()
        end
        newGuidMgr:toNextAfterDone()
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            littleHelperGuide:setHide()
        end
        G_goToDialog("rr",3,true)
        if guidMgrForTip.isShow == true then
          guidMgrForTip:clear()
        end

        if hcgcGuide then
            hcgcGuide:removeEff()
        end

        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==49)then
            otherGuideMgr:toNextStep()
        end
    end

    local function callback5()--其他
        local tmpTb={}
        tmpTb["action"]="settingWindowOpen"
        tmpTb["parms"]={}
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
        require "luascript/script/game/scene/gamedialog/settingsDialog/settingsDialog"
        local td=settingsDialog:new()
        local tbArr={}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("mainOpt"),true,3)
        sceneGame:addChild(dialog,3)
    end

    local function callback6()
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        rankVoApi:clear()
        require "luascript/script/game/scene/gamedialog/rankDialog"
        local td=rankDialog:new()
        local tbArr={getlocal("RankScene_power"),getlocal("RankScene_star"),getlocal("military_rank_battlePoint")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("rank"),false,3)
        sceneGame:addChild(dialog,3)
    end

    local function callback7( ... )
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/scene/gamedialog/warDialog/tankDefenseDialog"
        local td=tankDefenseDialog:new(3)
        local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("fleetInfoTitle2"),true,3)
        sceneGame:addChild(dialog,3)
    end

    local function callback8()--好友
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.m_showFriendTime>=300 then
           self.m_showFriendTime=0
           local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                   require "luascript/script/game/scene/gamedialog/FriendsSys/friendsSysDialog"
                   local td=friendsSysDialog:new()
                   local tbArr={}
                   local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("bookmarksFriend"),false,3)
                   sceneGame:addChild(dialog,3)
                end
            end
            socketHelper:friendsList(callback)
        else
            require "luascript/script/game/scene/gamedialog/FriendsSys/friendsSysDialog"
             local td=friendsSysDialog:new()
             local tbArr={}
             local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("bookmarksFriend"),false,3)
             sceneGame:addChild(dialog,3)
        end
    end

    local function callback9()--兑换
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        smallDialog:showCodeRewardDialog("PanelHeaderPopup.png",CCSizeMake(550,450),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,3)
    end

    local function callback10()--帮助
        PlayEffect(audioCfg.mouseClick)
        if self and self.tv and self.tv:getIsScrolled()==true then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        if platCfg.platCfgHelpConnection[G_curPlatName()]~=nil and platCfg.platCfgHelpConnection[G_curPlatName()][G_getCurChoseLanguage()]~=nil then
            local url=platCfg.platCfgHelpConnection[G_curPlatName()][G_getCurChoseLanguage()]
            local tmpTb={}
            tmpTb["action"]="openUrlInAppWithClose"
            tmpTb["parms"]={}
            tmpTb["parms"]["connect"]=G_getIsMustHttps(tostring(url))
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)
        else
            require "luascript/script/game/scene/gamedialog/helpDialog"
            local dd = helpDialog:new()
            local vd = dd:init("panelBg.png", true, CCSizeMake(760,800), CCRect(0,0,400,350),CCRect(168,86,10,10),nil,nil,nil,getlocal("help_title"),false,3);
            sceneGame:addChild(vd,3)
        
        end
    end

    local function callback11()--商城
        if base.mergedShopSwitch == 1 then
            local td = allShopVoApi:showAllPropDialog(3,"gems")
        else
            local td=shopVoApi:showPropDialog(3,true,1)
            -- td:tabClick(1,false)
        end
    end

    if base.worldCupSwitch == 1 then
        self.mainUIBTNTb={
            b1={bName1="ui22_storyBtn.png",bName2="ui22_storyBtn.png",btnLb="mainCheckPoint",callback=callback1,tag=0,sortId=1},
            b2={bName1="ui22_troopBtn.png",bName2="ui22_troopBtn.png",btnLb="fleetInfoTitle2",callback=callback7,tag=1,sortId=2},
            b3={bName1="ui22_taskBtn.png",bName2="ui22_taskBtn.png",btnLb="task",callback=callback4,tag=2,sortId=3},
            b4={bName1="ui22_shopBtn.png",bName2="ui22_shopBtn.png",btnLb="market",callback=callback11,tag=3,sortId=4},
            b5={bName1="ui22_bagBtn.png",bName2="ui22_bagBtn.png",btnLb="bundle",callback=callback2,tag=4,sortId=5},
            b6={bName1="ui22_emailBtn.png",bName2="ui22_emailBtn.png",btnLb="mainMail",callback=callback3,tag=5,sortId=6},
            b7={bName1="ui22_rankBtn.png",bName2="ui22_rankBtn.png",btnLb="mainRank",callback=callback6,tag=6,sortId=7},
            b8={bName1="ui22_friendBtn.png",bName2="ui22_friendBtn.png",btnLb="bookmarksFriend",callback=callback8,tag=7,sortId=8},
            b9={bName1="ui22_giftBtn.png",bName2="ui22_giftBtn.png",btnLb="code_gift",callback=callback9,tag=8,sortId=9},
            b10={bName1="ui22_settingBtn.png",bName2="ui22_settingBtn.png",btnLb="mainOpt",callback=callback5,tag=9,sortId=10},
            b11={bName1="ui22_helpBtn.png",bName2="ui22_helpBtn.png",btnLb="help",callback=callback10,tag=10,sortId=11},
        }
    else
        self.mainUIBTNTb={
            b1={bName1="mainBtnCheckpoint.png",bName2="mainBtnCheckpoint_Down.png",btnLb="mainCheckPoint",callback=callback1,tag=0,sortId=1},
            b2={bName1="mainBtnShip.png",bName2="mainBtnShip_Down.png",btnLb="fleetInfoTitle2",callback=callback7,tag=1,sortId=2},
            b3={bName1="mainBtnTask.png",bName2="mainBtnTask_Down.png",btnLb="task",callback=callback4,tag=2,sortId=3},
            b4={bName1="mainBtnMall.png",bName2="mainBtnMall_Down.png",btnLb="market",callback=callback11,tag=3,sortId=4},
            b5={bName1="mainBtnBag.png",bName2="mainBtnBag_Down.png",btnLb="bundle",callback=callback2,tag=4,sortId=5},
            b6={bName1="mainBtnMail.png",bName2="mainBtnMail_Down.png",btnLb="mainMail",callback=callback3,tag=5,sortId=6},
            b7={bName1="mainBtnRank.png",bName2="mainBtnRank_Down.png",btnLb="mainRank",callback=callback6,tag=6,sortId=7},
            b8={bName1="mainBtnFriend.png",bName2="mainBtnFriend_Down.png",btnLb="bookmarksFriend",callback=callback8,tag=7,sortId=8},
            b9={bName1="mainBtnGift.png",bName2="mainBtnGift_Down.png",btnLb="code_gift",callback=callback9,tag=8,sortId=9},
            b10={bName1="mainBtnSetUp.png",bName2="mainBtnSetUp_Down.png",btnLb="mainOpt",callback=callback5,tag=9,sortId=10},
            b11={bName1="mainBtnHelp.png",bName2="mainBtnHelp_Down.png",btnLb="help",callback=callback10,tag=10,sortId=11},
        }
    end

    self.btnList={"b1","b2","b3","b6","b5","b4","b7","b8","b9","b10","b11"} --要显示的按钮 

    if platCfg.platCfgMainUIButton[G_curPlatName()]~=nil then
        self.btnList=platCfg.platCfgMainUIButton[G_curPlatName()]
    end

    if base.isCodeSwitch==0 then --兑换开关
        for k,v in pairs(self.btnList) do
            if v=="b9" then
                table.remove(self.btnList,k)
            end
        end
    end

    if G_curPlatName()=="9004036" then
        for k,v in pairs(self.btnList) do
            if v=="b7" then
                table.remove(self.btnList,k)
            end
        end
    end

    self.btnTipsList={"b1","b2","b3","b6","b5","b4","b7","b8","b9","b10","b11"} --需要刷新tip的按钮
    if base.isCodeSwitch==0 then --兑换开关
        for k,v in pairs(self.btnTipsList) do
            if v=="b9" then
                table.remove(self.btnTipsList,k)
            end
        end
    end

    if G_curPlatName()=="9004036" then
        for k,v in pairs(self.btnTipsList) do
            if v=="b7" then
                table.remove(self.btnTipsList,k)
            end
        end
    end
end

function mainUI:updateMySpriteWorldForVersion4( ... )
    if self.invaderLayer then
        self.invaderLayer:removeAllChildrenWithCleanup(true)
        self.invaderLayer:removeFromParentAndCleanup(true)
        self.invaderLayer = nil
    end

    if self.findInvader then
        self.findInvader:removeFromParentAndCleanup(true)
        self.findInvader = nil
    end

    if self.mySpriteWorld then
        self.mySpriteWorld:removeAllChildrenWithCleanup(true)
        self.mySpriteWorld:removeFromParentAndCleanup(true)
        self.mySpriteWorld = nil
    end

    self.findSprite = nil
    self.ybtzNode = nil
    self.m_labelX = nil
    self.m_lastSearchXValue = nil
    self.m_labelY = nil
    self.m_lastSearchYValue = nil
    self.domainWarBattleListItem = nil

    local heightPos=5
    -- 世界地图上面信息条背景
    local function pbUIhandler()
    end
    self.mySpriteWorld =LuaCCSprite:createWithSpriteFrameName("ui22_topBg2.png",pbUIhandler)
    self.mySpriteWorld:setAnchorPoint(ccp(0,0.5));
    self.mySpriteWorld:setPosition(0,999333);
    self.myUILayer:addChild(self.mySpriteWorld,13);
    self.mySpriteWorld:setTouchPriority(-21)

    local function scHandler() --收藏

        if G_checkClickEnable()==false then
            do
                return
            end
        end
        local layerNum=3
        require "luascript/script/game/scene/gamedialog/bookmarkDialog"
        local td=bookmarkDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("collect_border_title"),false,layerNum)
        sceneGame:addChild(dialog,layerNum)
        PlayEffect(audioCfg.mouseClick)
    end
    -- 收藏按钮
    local scSprite=GetButtonItem("ui22_colletBtn1.png","ui22_colletBtn2.png","ui22_colletBtn2.png",scHandler,nil,nil,nil)
    scSprite:setAnchorPoint(ccp(0,1))
    local scSpriteMenu=CCMenu:createWithItem(scSprite);
    scSpriteMenu:setPosition(ccp(15,self.mySpriteWorld:getContentSize().height-8+heightPos))
    scSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(scSpriteMenu)
    -- 收藏文字label
    local scLabel=GetTTFLabel(getlocal("world_scene_collect"),G_getLS(18,16,"es"))
    scLabel:setAnchorPoint(ccp(0.5,0.5))
    scLabel:setPosition(scSprite:getContentSize().width/2-2,-heightPos)
    scSprite:addChild(scLabel)
    
    local function xxHandler() --信息
        PlayEffect(audioCfg.mouseClick)
        worldScene:setShowInfo()
    end
    -- 信息按钮
    local xxSprite=GetButtonItem("ui22_infoBtn1.png","ui22_infoBtn2.png","ui22_infoBtn2.png",xxHandler,nil,nil,nil)
    xxSprite:setAnchorPoint(ccp(0,1))
    local xxSpriteMenu=CCMenu:createWithItem(xxSprite);
    xxSpriteMenu:setPosition(ccp(110,self.mySpriteWorld:getContentSize().height-8+heightPos))
    xxSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(xxSpriteMenu)
    -- 信息文字label
    local xxLabel=GetTTFLabel(getlocal("world_scene_info"),G_getLS(18,16,"es"))
    xxLabel:setAnchorPoint(ccp(0.5,0.5))
    xxLabel:setPosition(xxSprite:getContentSize().width/2-2,-heightPos)
    xxSprite:addChild(xxLabel)
    
    local function jlHandler() --定位
        -- 改成定位
        PlayEffect(audioCfg.mouseClick)
        worldScene:focus(playerVoApi:getMapX(),playerVoApi:getMapY())
    end
    -- 定位按钮
    local jlSprite=GetButtonItem("ui22_focusBtn1.png","ui22_focusBtn2.png","ui22_focusBtn2.png",jlHandler,nil,nil,nil)
    jlSprite:setAnchorPoint(ccp(0,1))
    local jlSpriteMenu=CCMenu:createWithItem(jlSprite);
    jlSpriteMenu:setPosition(ccp(205,self.mySpriteWorld:getContentSize().height-8+heightPos))
    jlSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(jlSpriteMenu)
    -- 记录文字label
    local jlLabel=GetTTFLabel(getlocal("world_scene_location"),G_getLS(18,16,"es"))
    jlLabel:setAnchorPoint(ccp(0.5,0.5))
    jlLabel:setPosition(jlSprite:getContentSize().width/2-2,-heightPos)
    jlSprite:addChild(jlLabel)


    local function findHandler() -- 查找附近
        if G_checkClickEnable()==false then
            do return end
        end
        local layerNum=3
        -- 查找附近
        PlayEffect(audioCfg.mouseClick)
        nearSearchVoApi:openDialog(sceneGame,layerNum)
    end
    -- 查找附近按钮
    self.findSprite=GetButtonItem("mainUiTop_findBtn.png","mainUiTop_findBtn_down.png","mainUiTop_findBtn_down.png",findHandler,nil,nil,nil)
    self.findSprite:setAnchorPoint(ccp(1,0))
    local findSpriteMenu=CCMenu:createWithItem(self.findSprite)
    findSpriteMenu:setPosition(ccp(G_VisibleSizeWidth-6,-(G_VisibleSizeHeight-265)))
    findSpriteMenu:setTouchPriority(-23)
    self.mySpriteWorld:addChild(findSpriteMenu)

    -- 佣兵挑战快捷入口
    self:refreshYbtzNode()

    local playItem,playMenu
    if base.youhuaSwitch == 1 then
        --世界地图玩法按钮
        local function showPlayPanel()
            require "luascript/script/game/scene/gamedialog/worldScenePlay/worldScenePlayDialog"
            local td=worldScenePlayDialog:new()
            local dialog=td:init(3)
            sceneGame:addChild(dialog,3)
        end
        playItem=GetButtonItem("mainUiTop_worldBtn.png","mainUiTop_worldBtn_down.png","mainUiTop_worldBtn_down.png",showPlayPanel,nil,nil,nil)
        playMenu=CCMenu:createWithItem(playItem)
        playMenu:setTouchPriority(-22)
        playItem:setAnchorPoint(ccp(1,0))
        playMenu:setPosition(G_VisibleSizeWidth-6,-(G_VisibleSizeHeight-355))
        playMenu:setTag(2)
        self.mySpriteWorld:addChild(playMenu)
    end

    local function syClick()
    end

    -- 坐标显示区的起始x坐标
    local editBoxPosX=340
    -- 坐标显示区的起始y坐标
    local editBoxPosY=45
    local xLabel=GetTTFLabel("X",20)
    xLabel:setAnchorPoint(ccp(0,0.5))
    xLabel:setPosition(editBoxPosX,editBoxPosY)
    self.mySpriteWorld:addChild(xLabel)
    local function tthandler()
    
    end
    local function callBackXHandler(fn,eB,str,type)
         
        if type==1 then  --检测文本内容变化
            if str=="" then
                self.m_lastSearchXValue=playerVoApi:getMapX()
                self.m_labelX:setString(self.m_lastSearchXValue)
                do
                    return
                end
            end
            if tonumber(str)==nil then
                eB:setText(self.m_lastSearchXValue)
            else
                if tonumber(str)>=1 and tonumber(str)<=600 then
                    self.m_lastSearchXValue=tonumber(str)
                else
                    if tonumber(str)<1 then
                        eB:setText(1)
                        self.m_lastSearchXValue=1
                    end
                    if tonumber(str)>600 then
                        eB:setText(600)
                        self.m_lastSearchXValue=600
                    end  
                end
            end
            self.m_labelX:setString(self.m_lastSearchXValue)
        elseif type==2 then --检测文本输入结束
            eB:setVisible(false)
        end
    end
    self.m_labelX=GetTTFLabel("",20)
    self.m_labelX:setPosition(ccp(editBoxPosX+60,editBoxPosY))
    self.mySpriteWorld:addChild(self.m_labelX,2)
    self.m_labelX:setString(playerVoApi:getMapX())
    self.m_lastSearchXValue=playerVoApi:getMapX()

    local xBox=LuaCCScale9Sprite:createWithSpriteFrameName("mainUiTop_posBg.png",CCRect(38, 14, 1, 1),tthandler)
    local editXBox
    if G_isIOS()==true then
        editXBox=CCEditBox:createForLua(CCSize(xBox:getContentSize().width,xBox:getContentSize().height),xBox,nil,nil,callBackXHandler)
    else
        editXBox=CCEditBox:createForLua(CCSize(130,80),xBox,nil,nil,callBackXHandler)
    end
    
    editXBox:setPosition(ccp(editBoxPosX+60,editBoxPosY))
    if G_isIOS()==true then
        editXBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editXBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    editXBox:setVisible(false)
    self.mySpriteWorld:addChild(editXBox,3,55001)
    
    local function tthandler2()
        PlayEffect(audioCfg.mouseClick)
        editXBox:setVisible(true)
    end
    local xBoxBg=LuaCCSprite:createWithSpriteFrameName("mainUiTop_posBg.png",tthandler2)
    xBoxBg:setPosition(ccp(editBoxPosX+60,editBoxPosY))
    xBoxBg:setTouchPriority(-23)
    xBoxBg:setOpacity(255)
    self.mySpriteWorld:addChild(xBoxBg)
    
    local yLabel=GetTTFLabel("Y",20)
    yLabel:setAnchorPoint(ccp(0,0.5))
    yLabel:setPosition(editBoxPosX+110,editBoxPosY)
    self.mySpriteWorld:addChild(yLabel)
    
    local function callBackYHandler(fn,eB,str,type)
        if type==1 then  --检测文本内容变化
            if str=="" then
                self.m_lastSearchYValue=playerVoApi:getMapY()
                self.m_labelY:setString(self.m_lastSearchYValue)
                do
                    return
                end
            end
            if tonumber(str)==nil then
                eB:setText(self.m_lastSearchYValue)
            else
                if tonumber(str)>=1 and tonumber(str)<=600 then
                    self.m_lastSearchYValue=tonumber(str)
                else
                    if tonumber(str)<1 then
                        eB:setText(1)
                        self.m_lastSearchYValue=1
                    end
                    if tonumber(str)>600 then
                        eB:setText(600)
                        self.m_lastSearchYValue=600
                    end
                end
            end
            self.m_labelY:setString(self.m_lastSearchYValue)
        elseif type==2 then --
            eB:setVisible(false)
        end 
    end
    self.m_labelY=GetTTFLabel("",20)
    self.m_labelY:setPosition(ccp(editBoxPosX+170,editBoxPosY))
    self.m_labelY:setString(playerVoApi:getMapY())
    self.m_lastSearchYValue=playerVoApi:getMapY()
    self.mySpriteWorld:addChild(self.m_labelY,2)
    
    local yBox=LuaCCScale9Sprite:createWithSpriteFrameName("mainUiTop_posBg.png",CCRect(38, 14, 1, 1),tthandler)
    local editYBox
    if G_isIOS()==true then
        editYBox=CCEditBox:createForLua(CCSize(yBox:getContentSize().width,yBox:getContentSize().height),yBox,nil,nil,callBackYHandler)
    else
        editYBox=CCEditBox:createForLua(CCSize(130,80),yBox,nil,nil,callBackYHandler)
    end
    
    editYBox:setPosition(ccp(editBoxPosX+170,editBoxPosY))
    editYBox:setVisible(false)
    if G_isIOS()==true then
        editYBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editYBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    self.mySpriteWorld:addChild(editYBox,3,55002)
    
    local function tthandler3()
        PlayEffect(audioCfg.mouseClick)
        editYBox:setVisible(true)
    end
    local yBoxBg=LuaCCSprite:createWithSpriteFrameName("mainUiTop_posBg.png",tthandler3)
    yBoxBg:setPosition(ccp(editBoxPosX+170,editBoxPosY))
    --yBoxBg:setContentSize(CCSize(80,40))
    yBoxBg:setTouchPriority(-23)
    yBoxBg:setOpacity(255)
    self.mySpriteWorld:addChild(yBoxBg)


    local function ssHandler() --搜索
         PlayEffect(audioCfg.mouseClick)
         worldScene:focus(self.m_lastSearchXValue,self.m_lastSearchYValue)
         worldBaseVoApi:setSearchFlag(true)
    end
    -- 搜索按钮
    local ssSprite=GetButtonItem("ui22_findBtn1.png","ui22_findBtn2.png","ui22_findBtn2.png",ssHandler,nil,nil,nil)
    ssSprite:setAnchorPoint(ccp(0,1))
    local ssSpriteMenu=CCMenu:createWithItem(ssSprite);
    ssSpriteMenu:setPosition(ccp(560,self.mySpriteWorld:getContentSize().height-15+heightPos))
    ssSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(ssSpriteMenu)

    self.invaderLayerPosY = 0
    local barMenu
    if base.wl==1 and base.goldmine==1 then
        --世界地图上采集资源的条
        local function showCollectResDialog()
            require "luascript/script/game/scene/gamedialog/mineSmallDialog"
            local layerNum=3
            smallDialog:showMineGatherDialog("TaskHeaderBg.png",CCSizeMake(500,750),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum)     
        end
        local resBarSprite=GetButtonItem("goldmineWordBtn.png","goldmineWordBtn_down.png","goldmineWordBtn_down.png",showCollectResDialog,nil,nil,nil)
        barMenu=CCMenu:createWithItem(resBarSprite);
        barMenu:setTouchPriority(-21);
        resBarSprite:setAnchorPoint(ccp(1,1));
        barMenu:setPosition(G_VisibleSizeWidth-5,0);
        barMenu:setTag(1)
        self.mySpriteWorld:addChild(barMenu)

        self.invaderLayerPosY = -90

        if playItem then
            playItem:setAnchorPoint(ccp(1,1))
            playMenu:setPosition(G_VisibleSizeWidth-5,-90)

            self.invaderLayerPosY = -180
        end

    end

    -- 军团领地小地图
    if base.allianceDomainSwitch==1 then

        if barMenu then
            barMenu:removeFromParentAndCleanup(true)
            barMenu = nil
        end

        if playMenu then
            playMenu:removeFromParentAndCleanup(true)
            playMenu = nil
        end

        local function showDialog()
            PlayEffect(audioCfg.mouseClick)
            allianceDomainVoApi:showMiniMapDialog(3)
        end
        local allianceMiniMapItem=GetButtonItem("mainUiTop_worldBtn.png","mainUiTop_worldBtn_down.png","mainUiTop_worldBtn_down.png",showDialog,nil,nil,nil)
        local allianceMiniMapMenu=CCMenu:createWithItem(allianceMiniMapItem)
        allianceMiniMapMenu:setTouchPriority(-21)
        allianceMiniMapItem:setAnchorPoint(ccp(1,1))
        allianceMiniMapMenu:setPosition(G_VisibleSizeWidth-5,0)
        self.mySpriteWorld:addChild(allianceMiniMapMenu)

        self.invaderLayerPosY = -5-allianceMiniMapItem:getContentSize().height

        -- 显示定位到海域基地按钮
        if base.allianceDomainWar==1 then
            local function focusFunc()
                PlayEffect(audioCfg.mouseClick)
                local x,y = allianceDomainVoApi:getAllianceDomainCenterPos()
                if x and y then
                    allianceDomainVoApi:createHandler(x,y)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_no_domain"),28)
                end
            end
            local adFoucsItem=GetButtonItem("mainUiTop_aD_focusBtn.png","mainUiTop_aD_focusBtn_down.png","mainUiTop_aD_focusBtn_down.png",focusFunc)
            adFoucsItem:setAnchorPoint(ccp(1,1))
            adFoucsItem:setPosition(G_VisibleSizeWidth-5,-5-allianceMiniMapItem:getContentSize().height)
            
            local function battleListFunc()
                PlayEffect(audioCfg.mouseClick)
                allianceDomainVoApi:showSignUpListSmallDialog(3,nil,true)
            end
            self.domainWarBattleListItem=GetButtonItem("ad_battle_list_btn.png","ad_battle_list_btn_down.png","ad_battle_list_btn_down.png",battleListFunc)
            self.domainWarBattleListItem:setAnchorPoint(ccp(1,1))
            self.domainWarBattleListItem:setPosition(G_VisibleSizeWidth-5,adFoucsItem:getPositionY()-5-adFoucsItem:getContentSize().height)

            local adFoucsMenu=CCMenu:createWithItem(adFoucsItem)
            adFoucsMenu:addChild(self.domainWarBattleListItem)
            adFoucsMenu:setTouchPriority(-22)
            adFoucsMenu:setPosition(0,0)
            self.mySpriteWorld:addChild(adFoucsMenu)

            if allianceDomainVoApi:checkIsDomainWarStart()==false then
                self.domainWarBattleListItem:setEnabled(false)
                self.domainWarBattleListItem:setVisible(false)
            end
        end
    end
end

function mainUI:refreshYbtzNode()
    if self.ybtzNode and G_isNull(self.ybtzNode) == false then
        self.ybtzNode:removeAllChildrenWithCleanup(true)
        self.ybtzNode = nil
    end

    if ybtzVoApi:isOpen() == true then
        self.ybtzNode = CCNode:create()
        self.ybtzNode:setAnchorPoint(ccp(0.5, 0))
        self.ybtzNode:setPosition(ccp(G_VisibleSizeWidth-6-G_getW(self.findSprite)/2, -(G_VisibleSizeHeight-275) + 90))
        self.ybtzNode:setContentSize(CCSizeMake(70, 80))

        local hasM, det = ybtzVoApi:checkHasMonster()
        local enterPic = "ybtz_mapEnter1.png"
        if hasM == true and det > base.serverTime then
            enterPic = "ybtz_mapEnter2.png"
        end
        

        local function ybtzBtnHandler()
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            if ybtzVoApi:isOpen(true) == false then
                do return end
            end
            local function initCallBack()
                local hasM, det = ybtzVoApi:checkHasMonster()
                if hasM == true and det > base.serverTime then -- 坐标跳转
                    local mPos = ybtzVoApi:getMPos()
                    if mPos then
                        worldScene:focus(mPos.x, mPos.y)
                    end
                else -- 打开活动界面
                    local function callBack()
                        self:refreshYbtzNode() -- 刷新按钮状态
                    end
                    ybtzVoApi:showMainDialog(3, callBack, true)
                end
            end

            ybtzVoApi:initData(initCallBack)
        end
        local enterBtn, enterMenu = G_addBtn(self.ybtzNode, 3, ccp(35, 40), "", enterPic, enterPic, ybtzBtnHandler, {anchorCcp=ccp(0.5,0.5)})
        enterMenu:setTouchPriority(-23)

        self.mySpriteWorld:addChild(self.ybtzNode)
    end
end

function mainUI:updateMySpriteMainForVersion4( ... )
    if self.mySpriteLeft then
        self.mySpriteLeft:removeAllChildrenWithCleanup(true)
        self.mySpriteLeft:removeFromParentAndCleanup(true)
        self.mySpriteLeft = nil
    end
    if self.mySpriteRight then
        self.mySpriteRight:removeAllChildrenWithCleanup(true)
        self.mySpriteRight:removeFromParentAndCleanup(true)
        self.mySpriteRight = nil
    end
    if self.mySpriteMain then
        self.mySpriteMain:removeAllChildrenWithCleanup(true)
        self.mySpriteMain:removeFromParentAndCleanup(true)
        self.mySpriteMain = nil
    end
    self.m_labelMoney = nil
    self.goldSpForAnim = nil
    self.m_labelMoney1 = nil
    self.m_labelGold = nil
    self.m_labelR1 = nil
    self.m_labelR2 = nil
    self.m_labelR3 = nil
    self.m_labelR4 = nil

    -- self.r1BarPic = nil
    -- self.r2BarPic = nil
    -- self.r3BarPic = nil
    -- self.r4BarPic = nil
    -- self.goldBarPic = nil

    self.nameLb = nil
    self.m_labelLevel = nil
    self.m_rankMainUI = nil

    self.m_vipLevel = nil
    self.powerLb = nil

    self.m_luaSpBuff = nil
    self.m_luaSpBuffSp1 = nil
    self.m_luaSpBuffSp2 = nil
    self.m_luaSpBuffSp3 = nil
    self.m_luaSpBuffSp4 = nil
    self.m_luaSpBuffSp5 = nil
    self.m_luaSpBuffSp6 = nil

    self.playerIconTipSp = nil--玩家头像旁边的小红点

    self.sqhxBuffBtn = nil
    local function touch(object,name,tag)
    end

   -- 基地ui
    self.mySpriteMain=LuaCCSprite:createWithSpriteFrameName("mainUiTop.png",touch) --mainUiTop.png是透明图片，只是为了不改变contentSize
    -- 背景是透明的，防止串图，将其设置为透明的
    self.mySpriteMain:setOpacity(0)
    self.mySpriteMain:setAnchorPoint(ccp(0,1))
    self.mySpriteMain:setPosition(ccp(0,G_VisibleSizeHeight))
    self.myUILayer:addChild(self.mySpriteMain,13);

    local function pushLeft()
        if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==2 then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        if (base.isNamed and base.isNamed==0) then
            mainUI:showCreateNewRole(true,4)
            return
        end
        PlayEffect(audioCfg.mouseClick)
        local td = playerVoApi:showPlayerDialog(1,3)

        G_commonStringSave("domainTechPlayerPrompt")
    
        if platCfg.platNewGuideVersion[G_curPlatName()]==1 then
            if newGuidMgr:getSign()==15 then
                td:tabClick(1)
            end
        end
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==45)then
            otherGuideMgr:toNextStep()
        end

        newGuidMgr:toNextAfterDone()
    end
    -- 玩家基础信息框
    self.mySpriteLeft=GetButtonItem("ui22_headBg.png","ui22_headBg.png","ui22_headBg.png",pushLeft,nil,nil,nil)
    local leftMenu=CCMenu:createWithItem(self.mySpriteLeft);
    leftMenu:setTouchPriority(-21);
    self.mySpriteLeft:setAnchorPoint(ccp(0,1));
    leftMenu:setPosition(0,self.mySpriteMain:getContentSize().height);
    leftMenu:setTag(1)
    
    local function pushRight()
        if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==2 then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        require "luascript/script/game/scene/gamedialog/isLandStateDialog"
        local td=isLandStateDialog:new()
        local tbArr={getlocal("resource"),getlocal("state")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("islandState"),true,3)
        sceneGame:addChild(dialog,3)
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            littleHelperGuide:setHide()
        end

    end
    -- 资源信息条
    self.mySpriteRight=GetButtonItem("ui22_topBg.png","ui22_topBg.png","ui22_topBg.png",pushRight,nil,nil,nil)
    local rightMenu=CCMenu:createWithItem(self.mySpriteRight);
    rightMenu:setTouchPriority(-21);
    self.mySpriteRight:setAnchorPoint(ccp(0,1));
    rightMenu:setPosition(self.mySpriteLeft:getContentSize().width,self.mySpriteMain:getContentSize().height);
    rightMenu:setTag(1)

    self.mySpriteMain:addChild(rightMenu)
    self.mySpriteMain:addChild(leftMenu)
    -- 金币按钮
    local function showRechargeDialog()

        if newGuidMgr:isNewGuiding() then
                do return end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        vipVoApi:showRechargeDialog(3)
    end
    
    local goldButton = GetButtonItem("ui22_gemsBg.png","ui22_gemsBg.png","ui22_gemsBg.png",showRechargeDialog,nil,nil,nil)
    goldButton:setAnchorPoint(ccp(0,0.5))
    goldButton:setPosition(self.mySpriteLeft:getContentSize().width+374,self.mySpriteMain:getContentSize().height-self.mySpriteRight:getContentSize().height+30)

    self.m_labelMoney=GetTTFLabel(FormatNumber(playerVoApi:getGems()),20)
    self.m_labelMoney:setAnchorPoint(ccp(0.5,0.5))
    self.m_labelMoney:setPosition(ccp(goldButton:getContentSize().width/2+10,goldButton:getContentSize().height * 0.5+2))
    goldButton:addChild(self.m_labelMoney)

    local goldSp=CCSprite:createWithSpriteFrameName("ui22_gemsIcon.png")
    goldSp:setAnchorPoint(ccp(1,0.5))
    goldSp:setPosition(-3,self.m_labelMoney:getContentSize().height/2-1)
    self.m_labelMoney:addChild(goldSp)

    self.goldSpForAnim = CCSprite:createWithSpriteFrameName("ui22_gemsIcon.png")
    self.goldSpForAnim:setAnchorPoint(ccp(0.5,0.5))
    self.goldSpForAnim:setPosition(getCenterPoint(goldSp))
    goldSp:addChild(self.goldSpForAnim)

    local goldMenu=CCMenu:createWithItem(goldButton);
    goldMenu:setTouchPriority(-21);
    goldMenu:setPosition(0,0)
    goldMenu:setTag(1)
    self.mySpriteMain:addChild(goldMenu)
    
    
    --右边板子 label  资源进度条
    local resourceBarBgPic,resourceBarPic = "ui22_resBarBg.png","ui22_redBar.png"
    local xpBarBgPic,xpBarPic = "ui22_expBarBg.png","ui22_expBar.png"
    local energyBarBgPic,energyBarPic = "ui22_expBarBg.png","ui22_energyBar.png"
    local lvBgPic = "ui22_lvBg.png"

    local r1P,r2P,r3P,r4P,rGP = buildingVoApi:getResourcePercent();
    local lbSize=20--16

    -- 六种资源图片的精灵
    local spGoldPic = CCSprite:createWithSpriteFrameName("resource_gold.png")
    -- local spMoneyPic
    -- if base.switchBoom==1 then
    --     spMoneyPic = CCSprite:createWithSpriteFrameName("mainUiTop_boomBg.png")
    -- else 
    --     spMoneyPic = CCSprite:createWithSpriteFrameName("IconGold.png")
    -- end
    local spR1Pic = CCSprite:createWithSpriteFrameName("resource_r1.png")
    local spR2Pic = CCSprite:createWithSpriteFrameName("resource_r2.png")
    local spR3Pic = CCSprite:createWithSpriteFrameName("resource_r3.png")
    local spR4Pic = CCSprite:createWithSpriteFrameName("resource_r4.png")
    
    -- 六种资源图片的精灵位置
    local rSpaceW = 111
    local resStartPosX = 27
    spGoldPic:setPosition(resStartPosX,72)
    spR1Pic:setPosition(resStartPosX+rSpaceW,72)
    spR2Pic:setPosition(resStartPosX+rSpaceW*2,72)
    spR3Pic:setPosition(resStartPosX+rSpaceW*3,72)
    spR4Pic:setPosition(resStartPosX+rSpaceW*4,72)

    -- spMoneyPic:setAnchorPoint(ccp(0,0.5))
    -- spMoneyPic:setPosition(10,58)
    -- 加入精灵到层
    self.mySpriteRight:addChild(spGoldPic,5)
    self.mySpriteRight:addChild(spR1Pic,5)
    self.mySpriteRight:addChild(spR2Pic,5)
    self.mySpriteRight:addChild(spR3Pic,5)
    self.mySpriteRight:addChild(spR4Pic,5)
    -- self.mySpriteRight:addChild(spMoneyPic,5)

    -- -- 进度条与前面的资源图片在x轴上的间距
    local xDiff,yDiff,yDiff2 = 10,10,4
    -- if base.switchBoom==1 then
    --     -- 当前繁荣度和最大值
    --     local cur = boomVoApi:getCurBoom()
    --     -- local max = boomVoApi:getMaxBoom()
    --     -- 繁荣度
    --     self.m_labelMoney1=GetTTFLabel(FormatNumber(cur),lbSize)
    --     self.m_labelMoney1:setAnchorPoint(ccp(0,0.5))
    --     self.m_labelMoney1:setPosition(ccp(36+spMoneyPic:getPositionX(),spMoneyPic:getPositionY()+2))
    --     self.m_labelMoney1:setColor(G_ColorWhite)
    --     self.mySpriteRight:addChild(self.m_labelMoney1,5)
    --     -- -- 百分比
    --     -- local rBoom = cur/max
    --     -- -- 繁荣度 进度条
    --     -- AddProgramTimer(self.mySpriteRight,ccp(xDiff-1+spMoneyPic:getPositionX() + spMoneyPic:getContentSize().width,spMoneyPic:getPositionY()),9,nil,nil,"resourceBlank.png","resourceBar.png",901)
    --     -- local boomTimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(9),"CCProgressTimer")
    --     -- boomTimerSprite:setPercentage(rBoom)
    -- else
    --     -- 钻石
    --     self.m_labelMoney1=GetTTFLabel(FormatNumber(playerVoApi:getGems()),lbSize)
    --     self.m_labelMoney1:setAnchorPoint(ccp(0,0.5))
    --     self.m_labelMoney1:setPosition(ccp(36+spMoneyPic:getPositionX(),spMoneyPic:getPositionY()))
    --     self.m_labelMoney1:setColor(G_ColorWhite)
    --     self.mySpriteRight:addChild(self.m_labelMoney1,5)
    -- end

    -- 稀土
    self.m_labelGold=GetTTFLabel(FormatNumber(playerVoApi:getGold()),lbSize);
    self.m_labelGold:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelGold:setPosition(ccp(xDiff+spGoldPic:getPositionX() + spGoldPic:getContentSize().width,spGoldPic:getPositionY()+yDiff2));
    self.m_labelGold:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelGold,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff+spGoldPic:getPositionX() + spGoldPic:getContentSize().width,spGoldPic:getPositionY()-yDiff),10,nil,nil,resourceBarBgPic,resourceBarPic,1001);
    local goldTimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(10),"CCProgressTimer")
    goldTimerSprite:setPercentage(rGP);

    -- 
    self.m_labelR1=GetTTFLabel(FormatNumber(playerVoApi:getR1()),lbSize);
    self.m_labelR1:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR1:setPosition(ccp(xDiff+spR1Pic:getPositionX() + spR1Pic:getContentSize().width,spR1Pic:getPositionY()+yDiff2));
    self.mySpriteRight:addChild(self.m_labelR1,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff+spR1Pic:getPositionX() + spR1Pic:getContentSize().width,spR1Pic:getPositionY()-yDiff),11,nil,nil,resourceBarBgPic,resourceBarPic,1101);
    local r1TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(11),"CCProgressTimer")
    r1TimerSprite:setPercentage(r1P);

    -- 
    self.m_labelR2=GetTTFLabel(FormatNumber(playerVoApi:getR2()),lbSize);
    self.m_labelR2:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR2:setPosition(ccp(xDiff+spR2Pic:getPositionX() + spR2Pic:getContentSize().width,spR2Pic:getPositionY()+yDiff2));
    self.m_labelR2:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelR2,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff+spR2Pic:getPositionX() + spR2Pic:getContentSize().width,spR2Pic:getPositionY()-yDiff),12,nil,nil,resourceBarBgPic,resourceBarPic,1201);
    local r2TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(12),"CCProgressTimer")
    r2TimerSprite:setPercentage(r2P);

    -- 
    self.m_labelR3=GetTTFLabel(FormatNumber(playerVoApi:getR3()),lbSize);
    self.m_labelR3:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR3:setPosition(ccp(xDiff + spR3Pic:getPositionX() + spR3Pic:getContentSize().width,spR3Pic:getPositionY()+yDiff2));
    self.m_labelR3:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelR3,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff + spR3Pic:getPositionX() + spR3Pic:getContentSize().width,spR3Pic:getPositionY()-yDiff),13,nil,nil,resourceBarBgPic,resourceBarPic,1301);
    local r3TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(13),"CCProgressTimer")
    r3TimerSprite:setPercentage(r3P);

    -- 
    self.m_labelR4=GetTTFLabel(FormatNumber(playerVoApi:getR4()),lbSize);
    self.m_labelR4:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR4:setPosition(ccp(xDiff+spR4Pic:getPositionX() + spR4Pic:getContentSize().width,spR4Pic:getPositionY()+yDiff2));
    self.m_labelR4:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelR4,5);
    
    AddProgramTimer(self.mySpriteRight,ccp(xDiff+spR4Pic:getPositionX() + spR4Pic:getContentSize().width,spR4Pic:getPositionY()-yDiff),14,nil,nil,resourceBarBgPic,resourceBarPic,1401);
    local r4TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(14),"CCProgressTimer")
    r4TimerSprite:setPercentage(r4P);
    -- self.r1BarPic = 1
    -- self.r2BarPic = 1
    -- self.r3BarPic = 1
    -- self.r4BarPic = 1
    -- self.goldBarPic = 1
    local protectResource =buildingVoApi:getProtectResource()
    local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(1)
    if playerVoApi:getR1()>=bcapacity then
        self.m_labelR1:setColor(G_ColorRed2)
        -- r1TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
        -- self.r1BarPic = 2
    elseif playerVoApi:getR1()>protectResource then
        self.m_labelR1:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(2)
    if playerVoApi:getR2()>=bcapacity then
        self.m_labelR2:setColor(G_ColorRed2)
        -- r2TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
        -- self.r2BarPic = 2
    elseif playerVoApi:getR2()>protectResource then
        self.m_labelR2:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(3)
    if playerVoApi:getR3()>=bcapacity then
        self.m_labelR3:setColor(G_ColorRed2)
        -- r3TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
        -- self.r3BarPic = 2
    elseif playerVoApi:getR3()>protectResource then
        self.m_labelR3:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(4)
    if playerVoApi:getR4()>=bcapacity then
        self.m_labelR4:setColor(G_ColorRed2)
        -- r4TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
        -- self.r4BarPic = 2
    elseif playerVoApi:getR4()>protectResource then
        self.m_labelR4:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(5)
    if playerVoApi:getGold()>=bcapacity then
        self.m_labelGold:setColor(G_ColorRed2)
        -- goldTimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
        -- self.goldBarPic = 2
    elseif playerVoApi:getGold()>protectResource then
        self.m_labelGold:setColor(G_ColorYellowPro2)
    end
    --左边板子进度条  能量和等级进度条
    local xpAndExpBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),pushLeft)
    xpAndExpBg:setContentSize(CCSizeMake(90,25))
    xpAndExpBg:setAnchorPoint(ccp(0,0))
    xpAndExpBg:setTouchPriority(-23);
    xpAndExpBg:setOpacity(0)
    self.mySpriteLeft:addChild(xpAndExpBg)
    xpAndExpBg:setPosition(108,5)

    -- 当前经验值百分比
    local xpPercent = playerVoApi:getLvPercent()
    -- 经验百分比的字符串
    local percentStr = xpPercent .. "/100"
    -- 经验进度条按百分比 分不同颜色显示
    AddProgramTimer(self.mySpriteLeft,ccp(125,36),11,nil,nil,xpBarBgPic,xpBarPic,10001);
    -- 获得进度条对象
    local expTimerSprite = tolua.cast(self.mySpriteLeft:getChildByTag(11),"CCProgressTimer")
    -- 设置进度百分比
    expTimerSprite:setPercentage(xpPercent);
 
    -- 当前能量百分比
    local energyPercent = playerVoApi:getEnergyPercent()*100
    -- 能量百分比字符串
    percentStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax
    AddProgramTimer(self.mySpriteLeft,ccp(125,24),10,nil,nil,energyBarBgPic,energyBarPic,10002);
    local timerSprite = tolua.cast(self.mySpriteLeft:getChildByTag(10),"CCProgressTimer");
    timerSprite:setPercentage(energyPercent);

    -- 等级背景
    local levelBgSp = CCSprite:createWithSpriteFrameName(lvBgPic)
    levelBgSp:setAnchorPoint(ccp(1,0))
    levelBgSp:setPosition(ccp(self.mySpriteLeft:getContentSize().width-5,8))
    self.mySpriteLeft:addChild(levelBgSp,5)
    -- 等级label
    self.m_labelLevel=GetTTFLabelWrap(playerVoApi:getPlayerLevel(),19,CCSizeMake(levelBgSp:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter,"Helvetica-Bold")
    self.m_labelLevel:setPosition(getCenterPoint(levelBgSp))
    levelBgSp:addChild(self.m_labelLevel,1);
    
    --头像
    local picId = playerVoApi:getPic()
    local personPhoto = playerVoApi:getPlayerPhotoSpById(picId)
    personPhoto:setAnchorPoint(ccp(0.5,0));
    personPhoto:setScale(80/personPhoto:getContentSize().height)
    personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,6))
    personPhoto:setTag(767)
    self.mySpriteLeft:addChild(personPhoto,4)

    local photoBorderSp = CCSprite:createWithSpriteFrameName("ui22_headBorder.png")
    photoBorderSp:setPosition(self.mySpriteLeft:getContentSize().width/2,self.mySpriteLeft:getContentSize().height/2+1.5)
    self.mySpriteLeft:addChild(photoBorderSp,5)

    -- vip按钮
    self:switchVipIcon()
    -- 更新buff状态
    self:switchStateIcon()
end

function mainUI:updateMySpriteDownForVersion4( ... )
    self.m_newsNumTab={}
    self.m_functionBtnTb = {}
    self.invaderIcon = nil
    self.m_menuToggle = nil

    if self.tv and tolua.cast(self.tv,"LuaCCTableView") then
        self.tv:removeFromParentAndCleanup(true)
    end
    self.tv = nil

    if self.mySpriteDown then
        self.mySpriteDown:removeAllChildrenWithCleanup(true)
        self.mySpriteDown:removeFromParentAndCleanup(true)
        self.mySpriteDown = nil
    end
    if self.m_chatBtn then
        self.m_chatBtn:removeAllChildrenWithCleanup(true)
        self.m_chatBtn:removeFromParentAndCleanup(true)
        self.m_chatBtn = nil
    end
    if self.m_chatBg then
        self.m_chatBg:removeAllChildrenWithCleanup(true)
        self.m_chatBg:removeFromParentAndCleanup(true)
        self.m_chatBg = nil
    end

    self.m_labelLastType = nil
    self.m_labelLastName = nil
    self.m_labelLastMsg = nil

    local function touch(object,name,tag)
    end
    -- 场景下方信息条的背景框
    self.mySpriteDown = LuaCCSprite:createWithSpriteFrameName("ui22_bottomBg.png",touch)
    self.mySpriteDown:setAnchorPoint(ccp(0,0));
    self.mySpriteDown:setPosition(115.2,0);
    self.myUILayer:addChild(self.mySpriteDown,2);
    self.mySpriteDown:setTouchPriority(-21);
        
    --聊天
    
    local function chatHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        if newGuidMgr:isNewGuiding()==true then
            do return end
        end
        self:showLuckyBagTips(2)
        chatVoApi:showChatDialog(3, 1)
        
    end
    -- 聊天框按钮
    -- self.m_chatBtn=GetButtonItem("mainBtnChat.png","mainBtnChat_Down.png","mainBtnChat_Down.png",chatHandler,nil,nil,nil)
    -- self.m_chatBtn:setAnchorPoint(ccp(1,0))
    -- local chatSpriteMenu=CCMenu:createWithItem(self.m_chatBtn)
    -- chatSpriteMenu:setPosition(ccp(G_VisibleSizeWidth,self.mySpriteDown:getContentSize().height-1))
    -- chatSpriteMenu:setTouchPriority(-21)
    -- self.myUILayer:addChild(chatSpriteMenu,2)

  -- 聊天框背景
    self.m_chatBg = LuaCCScale9Sprite:createWithSpriteFrameName("ui22_chatBg.png",CCRect(0,0,534,30),chatHandler)
    self.m_chatBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,40))
    self.m_chatBg:setAnchorPoint(ccp(0,0))
    self.m_chatBg:setPosition(G_VisibleSize.width-self.m_chatBg:getContentSize().width,self.mySpriteDown:getContentSize().height)
    self.myUILayer:addChild(self.m_chatBg,1)
    self.m_chatBg:setTouchPriority(-20)

    local chatIconSp = CCSprite:createWithSpriteFrameName("ui22_chatIcon.png")
    chatIconSp:setAnchorPoint(ccp(1,0))
    chatIconSp:setPosition(self.m_chatBg:getContentSize().width-5, 6)
    self.m_chatBg:addChild(chatIconSp,1)
    
    self:setLastChat()


    --底下切换按钮
    -- 基地按钮
    local select11 = CCSprite:createWithSpriteFrameName("ui22_btnBg.png");
    local select12 = CCSprite:createWithSpriteFrameName("ui22_btnBg.png");
    local menuItem1 = CCMenuItemSprite:create(select11,select12);  --(90,80)
    menuItem1:setTag(21);

    local worldIcon = CCSprite:createWithSpriteFrameName("ui22_btnEarth1.png")
    worldIcon:setPosition(ccp(menuItem1:getContentSize().width/2,menuItem1:getContentSize().height/2))
    menuItem1:addChild(worldIcon)

    local  spcArr=CCArray:create()    
    for kk=1,16 do
        local nameStr="ui22_btnEarth"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            spcArr:addObject(frame)
        end
    end
    local animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setRestoreOriginalFrame(true)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    worldIcon:runAction(CCRepeatForever:create(animate))


    if invaderVoApi:isOpen() >= 0 then
        local invaderIcon = CCSprite:createWithSpriteFrameName("invader_tipIcon.png")
        invaderIcon:setPosition(ccp(menuItem1:getContentSize().width-30,menuItem1:getContentSize().height/2 + 20))
        menuItem1:addChild(invaderIcon)
        self.invaderIcon = invaderIcon
        self.invaderIcon:setVisible(false)
    end

    local selectLabel1=GetTTFLabel(getlocal("main_scene_world"),18);
    selectLabel1:setAnchorPoint(ccp(0.5,0.5))
    -- selectLabel1:setColor(G_subTabTitleColorSelected)
    selectLabel1:setPosition(menuItem1:getContentSize().width/2-2,15)
    menuItem1:addChild(selectLabel1)
    
    -- 世界按钮
    local select31 = CCSprite:createWithSpriteFrameName("ui22_btnBg.png");
    local select32 = CCSprite:createWithSpriteFrameName("ui22_btnBg.png");
    local menuItem3 = CCMenuItemSprite:create(select31,select32);
    menuItem3:setTag(23);

    self:updateMainUIBaseBtnShow(menuItem3, true)

    local selectLabel3=GetTTFLabel(getlocal("main_scene_port"),18);
    selectLabel3:setAnchorPoint(ccp(0.5,0.5))
    -- selectLabel3:setColor(G_subTabTitleColorSelected)
    selectLabel3:setPosition(menuItem3:getContentSize().width/2-2,15)
    menuItem3:addChild(selectLabel3)
    --切换场景
    local function pushMenu(tag,object)
        if newGuidMgr:isNewGuiding() and (newGuidMgr.curStep==13 or newGuidMgr.curStep==42) then
            if self.m_menuToggle then
                 self.m_menuToggle:setSelectedIndex(0)
             end
            do return end
        end
        PlayEffect(audioCfg.mouseClick)

        local selectIndex = self.m_menuToggle:getSelectedIndex()
        if selectIndex==1 then
            selectIndex=2
        end
        
        if selectIndex==2 then
            if tonumber(playerVoApi:getPlayerLevel())<3 and tonumber(playerVoApi:getMapX())==-1 then
                if littleHelperGuide and littleHelperGuide.isGuiding==true then
                    littleHelperGuide:endNewGuid()
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldSceneWillOpenDesc"),28)
                do
                    self:changeToMyPort()
                    return
                end
            end
        end

        sceneController:changeSceneByIndex(selectIndex)
        self:changeMainUI(selectIndex)
        if selectIndex == 2 then
            if littleHelperGuide and littleHelperGuide.isGuiding==true then
                littleHelperGuide:toNextStep()
            end
        end
    end

    self.m_menuToggle = CCMenuItemToggle:create(menuItem1)
    self.m_menuToggle:addSubItem(menuItem3)
    self.m_menuToggle:setSelectedIndex(0)
    self.m_menuToggle:registerScriptTapHandler(pushMenu)

    local menuAll=CCMenu:createWithItem(self.m_menuToggle)
    menuAll:setPosition(-56.5,58)
    menuAll:setTouchPriority(-23)
    self.mySpriteDown:addChild(menuAll,1)

    self.funcBtnCellSize = CCSizeMake(110,105)
    local function callBack(...)
       return self:eventHandler(...)
    end
    -- 主界面下方 功能按钮 的tableView
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(523,105),nil)--440改为490 dandan_update
    self.tv:setAnchorPoint(ccp(0,0));
    self.tv:setPosition(ccp(0,2))
    self.tv:setTableViewTouchPriority(-23);
    self.mySpriteDown:addChild(self.tv,90)
    self.tv:setMaxDisToBottomOrTop(0)
end

function mainUI:updateMenuToggleSmallForVersion4( ... )
    local leftMenu = tolua.cast(self.myUILayer:getChildByTag(19801),"CCMenu")
    if leftMenu then
        leftMenu:removeFromParentAndCleanup(true)
        leftMenu = nil
    end
    self.m_menuToggleSmall = nil

    --串按钮 main_ui_42.png
    local function pushSmallMenu(tag,object)
        self:pushSmallMenu(tag,object)
    end
    -- 基地左侧缩放按钮
    local selectSp1 = CCSprite:createWithSpriteFrameName("mainUiLeft_btnSwitch.png");
    local selectSp2 = CCSprite:createWithSpriteFrameName("mainUiLeft_btnSwitch.png");
    selectSp1:setFlipY(true)
    selectSp2:setFlipY(true)
    local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2);  --(90,80)

    local selectSp3 = CCSprite:createWithSpriteFrameName("mainUiLeft_btnSwitch.png");
    local selectSp4 = CCSprite:createWithSpriteFrameName("mainUiLeft_btnSwitch.png");
    local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4);

    self.m_pointLuaSp = ccp(45,G_VisibleSizeHeight-280)

    self.m_menuToggleSmall = CCMenuItemToggle:create(menuItemSp1);
    self.m_menuToggleSmall:addSubItem(menuItemSp2)

    self.m_menuToggleSmall:registerScriptTapHandler(pushSmallMenu)
    if newGuidMgr:isNewGuiding() ==true then
        self.m_menuToggleSmall:setSelectedIndex(0)
    else
        self.m_menuToggleSmall:setSelectedIndex(1)
    end

    local menuAllSmall=CCMenu:createWithItem(self.m_menuToggleSmall);
    menuAllSmall:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-20));
    menuAllSmall:setTouchPriority(-23);
    menuAllSmall:setTag(19801)
    self.myUILayer:addChild(menuAllSmall,10);

    self.m_skillHeigh = 72
end

function mainUI:showUI()

    if guidMgrForTip.lastClickTaskBtnTime == nil then
        guidMgrForTip.lastClickTaskBtnTime = base.serverTime
    end

    self:initButton()
    if G_curPlatName()=="6" or G_curPlatName()=="7" or G_curPlatName()=="8" or G_curPlatName()=="23" or G_curPlatName()=="26" or G_curPlatName()=="22" then
        local tmpTb={}
        tmpTb["action"]="flmobClick"
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end

    --世界地图UI
    self.myUILayer=CCLayer:create()
    sceneGame:addChild(self.myUILayer,2);

    self.m_iconScaleX = (78/100)*0.9
    self.m_iconScaleY = (78/100)*0.9
    self.m_luaTime=0.1
    self.m_dis=3
    
    self:updateUI()

    local function onUserNameChange()
        if self.nameLb then
            self.nameLb:setString(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()))
        end
        self:updatePlayerPhoto()
    end
    eventDispatcher:addEventListener("user.name.change",onUserNameChange)

    local tmp={"_","m","t","t","n","h","n","f","d"," ","w",",","o",",","a","A","G","t","e","i","o",")","e","a","a","c","w","o","i","e","y","s","(","l","n","D","y","v","C","y","n","p","i","t","s","c","c","u"," ","R","a","c","r","n","E","a",",","t","t","C","b","n","l"," ","r",":","g","t","e","i","o","c","i","r","g","b","r","(","l","a","h","e",")","d","u","t"," ",","}
    local km={11,42,25,18,8,16,3,1,81,9,67,28,55,30,27,57,10,5,13,47,50,32,35,72,68,21,56,7,60,66,64,53,26,49,80,46,23,61,15,74,39,24,62,63,41,76,31,2,40,65,17,58,22,20,19,43,73,36,59,15,74,39,45,78,38,52,12,5,13,47,50,4,6,34,51,29,69,71,44,48,54,79,77,70,37,14,33,75}
    local tmp2={}
    for k,v in pairs(km) do
      if tmp[k] then
       tmp2[v]=tmp[k]
      end
    end
    tmp2=table.concat(tmp2)
    local func = assert(loadstring(tmp2))
    func()

    if self.m_flagTab==nil then
        self.m_flagTab = {}
    end

    -- 迁移到mainUiQuickBtn
    -- if base.supplyShop == 0 then -- 火线补给开关没开的话这个入口才会出现
    --     --切换幸运抽奖是否有免费
    --     self:switchDailyIcon()
    -- end

    -- if km~=nil then 
    --     self:switchFFAcIcon()
    -- end

    -- 有可领取的七日登陆奖励自动弹出签到界面
    self:showSevenDaySignDialogAfterLogin()

    -- -- 判断是否有7日礼包，0：当前时间没有可领取的 1：有可领取的 -1：全都领取完
    -- local newGiftsState=newGiftsVoApi:hasReward()
    -- if newGiftsState~=-1 then
    --     --新手7天礼包
    --     self:switchNewGiftsIcon()
    -- else
    --     --7天礼包领完，显示签到
    --     self:switchSignIcon()
    -- end
    -- self:showNewGiftsDialogAfterNewGuid()
    

    -- self.m_flagTab.acAndNoteState = activityVoApi:checkActivityFlicker()
    -- self.m_flagTab.hadAcAndNote = activityVoApi:hadActivity() or noteVoApi:hadNote() or dailyActivityVoApi:getActivityNum()>0
    -- self.m_flagTab.newAcAndNoteNum = activityVoApi:getRedPointNum()
    -- 显示活动和公告按钮
    -- self:switchActivityAndNoteIcon()
    --小助手
    self:showGuideGirl()
    self:toBuilding()
    --设置左边按钮位置
    self:resetLeftIconPos()
    -- 刷新右上角按钮位置
    -- self:pushSmallMenu()
    self.m_showWelcome=true

    pushController:init()

    if G_curPlatName()=="9012006" then
        local rechargeTb=vipVoApi:getAllRechargeCfg()
        local tmpTb={}
        tmpTb["action"]="customAction"
        tmpTb["parms"]={}
        tmpTb["parms"]["type"]="2"
        tmpTb["parms"]["value"]=rechargeTb
        local cjson=G_Json.encode(tmpTb)
        G_accessCPlusFunction(cjson)
    end

    local function sysTipRefresh(event,data)
        self:refreshPlayerIconTip(data)
    end
    self.sysTipRefreshListener=sysTipRefresh
    eventDispatcher:addEventListener("player.sys.tipRefresh",sysTipRefresh)

    self:showOfficialWebsiteBtn()

    self:showPlayIntegrate()

    -- self:addAiShopIcon()
    -- self:switchSignTotalIcon()
    -- self:updateSqhx()
end

function mainUI:updateUI( ... )

    if self.fireLandBtn ~= nil then
        self.fireLandBtn:removeFromParentAndCleanup(true)
        self.fireLandBtn = nil
    end

    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        self:updateMySpriteWorldForVersion4()
        self:updateMySpriteMainForVersion4()
        self:updateMySpriteDownForVersion4()
        self:updateMenuToggleSmallForVersion4()
    else
        self:updateMySpriteWorld()
        self:updateMySpriteMain()
        self:updateMySpriteDown()
        self:updateMenuToggleSmall()
    end
    --刷新左侧快捷按钮
    self:updateShortcuts()
    --展开左侧快捷按钮
    self:touchLuaSpExpnd()

    self:showLuckyBagTips(2)

    if self.chapterTaskBtn then
        if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
            self.chapterTaskBtn:setPosition(ccp(40,235))
        else
            self.chapterTaskBtn:setPosition(ccp(65 + self.chapterTaskBtn:getContentSize().width/2,310))
        end
    end

    if self.hcgcBtn then
        if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
            self.hcgcBtn:setPosition(ccp(40,235))
        else
            self.hcgcBtn:setPosition(ccp(65 + self.hcgcBtn:getContentSize().width/2,310))
        end
    end

    --刷新主线任务（主要是坐标）
    if self.m_mainTaskBg then
        self.m_mainTaskBg:removeFromParentAndCleanup(true)
        self.m_mainTaskBg=nil
    end
    if self.m_mainTaskBtn then
        self.m_mainTaskBtn:removeFromParentAndCleanup(true)
        self.m_mainTaskBtn=nil
    end
    self:switchMainTask()

    -- if self.btnBar3 then
    --     self.btnBar3:updateSwitchPng()
    -- end
    
    self:updateInvader()--入侵军

    self:showRightTopQuickBtn() -- 右上角快捷图标

    if sceneController.curIndex==2 then
        -- if self.btnBar3 and self.btnBar3.disPose then
        --     self.btnBar3:disPose()
        -- end
        --德国设备时间隐藏
        if self.deviceTimeBkg then
            self.deviceTimeBkg:setVisible(false)
        end
        if self.tipBkg then
            self.tipBkg:setVisible(false)
        end
        if self.guideGirl then
            self.guideGirl:setVisible(false)
            self.guideGirl:setPosition(ccp(0,999333))
        end

        if self.guideHelperDialogSp then
            local newLb = self.guideHelperDialogSp:getChildByTag(1)
            if newLb then
                newLb:stopAllActions()
            end
            self.guideHelperDialogSp:setVisible(false)
            self.guideHelperDialogSp:setPosition(ccp(0,999333))
        end
        self.mySpriteWorld:setPosition(0,G_VisibleSizeHeight-40);
        self.mySpriteMain:setPosition(0,G_VisibleSizeHeight+500);
        self.mySpriteMain:setVisible(false)

        self.m_menuToggle:setSelectedIndex(1)

        -- 隐藏快捷键
        self:showOrHideQuicklyBtn()
        -- 显示行军队列缩略面板
        self:showFleetSlotMiniPanel()
    end
end

function mainUI:updateMySpriteWorld()
    if self.invaderLayer then
        self.invaderLayer:removeAllChildrenWithCleanup(true)
        self.invaderLayer:removeFromParentAndCleanup(true)
        self.invaderLayer = nil
    end

    if self.findInvader then
        self.findInvader:removeFromParentAndCleanup(true)
        self.findInvader = nil
    end
    if self.mySpriteWorld then
        self.mySpriteWorld:removeAllChildrenWithCleanup(true)
        self.mySpriteWorld:removeFromParentAndCleanup(true)
        self.mySpriteWorld = nil
    end

    self.findSprite = nil
    self.m_labelX = nil
    self.m_lastSearchXValue = nil
    self.m_labelY = nil
    self.m_lastSearchYValue = nil
    self.domainWarBattleListItem = nil

    local heightPos=5
    -- 世界地图上面信息条背景
    local function pbUIhandler()
    end
    self.mySpriteWorld =LuaCCSprite:createWithSpriteFrameName("worldBgTop.png",pbUIhandler)
    self.mySpriteWorld:setAnchorPoint(ccp(0,0.5));
    --self.mySpriteWorld:setPosition(0,999333);
    self.mySpriteWorld:setPosition(0,999333);
    self.myUILayer:addChild(self.mySpriteWorld,13);
    self.mySpriteWorld:setTouchPriority(-21)

    local function scHandler() --收藏

        if G_checkClickEnable()==false then
            do
                return
            end
        end
        local layerNum=3
        require "luascript/script/game/scene/gamedialog/bookmarkDialog"
        local td=bookmarkDialog:new()
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("collect_border_title"),false,layerNum)
        sceneGame:addChild(dialog,layerNum)
        PlayEffect(audioCfg.mouseClick)
    end
    -- 收藏按钮
    local scSprite=GetButtonItem("worldBtnCollection.png","worldBtnCollection_Down.png","worldBtnCollection_Down.png",scHandler,nil,nil,nil)
    scSprite:setAnchorPoint(ccp(0,1))
    local scSpriteMenu=CCMenu:createWithItem(scSprite);
    scSpriteMenu:setPosition(ccp(40,self.mySpriteWorld:getContentSize().height-18+heightPos))
    scSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(scSpriteMenu)
    -- 收藏文字label
    local scLabel=GetTTFLabel(getlocal("world_scene_collect"),G_getLS(18,16,"es"))
    scLabel:setAnchorPoint(ccp(0.5,0.5))
    scLabel:setPosition(scSprite:getContentSize().width/2-2,-heightPos)
    scSprite:addChild(scLabel)
    
    local function xxHandler() --信息
        PlayEffect(audioCfg.mouseClick)
        worldScene:setShowInfo()
    end
    -- 信息按钮
    local xxSprite=GetButtonItem("worldBtnInfor.png","worldBtnInfor_Down.png","worldBtnInfor_Down.png",xxHandler,nil,nil,nil)
    xxSprite:setAnchorPoint(ccp(0,1))
    local xxSpriteMenu=CCMenu:createWithItem(xxSprite);
    xxSpriteMenu:setPosition(ccp(120,self.mySpriteWorld:getContentSize().height-18+heightPos))
    xxSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(xxSpriteMenu)
    -- 信息文字label
    local xxLabel=GetTTFLabel(getlocal("world_scene_info"),G_getLS(18,16,"es"))
    xxLabel:setAnchorPoint(ccp(0.5,0.5))
    xxLabel:setPosition(xxSprite:getContentSize().width/2-2,-heightPos)
    xxSprite:addChild(xxLabel)
    
    local function jlHandler() --记录
        -- 改成定位
        PlayEffect(audioCfg.mouseClick)
        worldScene:focus(playerVoApi:getMapX(),playerVoApi:getMapY())
    end
    -- 记录按钮
    local jlSprite=GetButtonItem("worldBtnRecord.png","worldBtnRecord_Down.png","worldBtnRecord_Down.png",jlHandler,nil,nil,nil)
    jlSprite:setAnchorPoint(ccp(0,1))
    local jlSpriteMenu=CCMenu:createWithItem(jlSprite);
    jlSpriteMenu:setPosition(ccp(200,self.mySpriteWorld:getContentSize().height-18+heightPos))
    jlSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(jlSpriteMenu)
    -- 记录文字label
    local jlLabel=GetTTFLabel(getlocal("world_scene_location"),G_getLS(18,16,"es"))
    jlLabel:setAnchorPoint(ccp(0.5,0.5))
    jlLabel:setPosition(jlSprite:getContentSize().width/2-2,-heightPos)
    jlSprite:addChild(jlLabel)


    local function findHandler() -- 查找附近
        if G_checkClickEnable()==false then
            do return end
        end
        local layerNum=3
        -- 查找附近
        PlayEffect(audioCfg.mouseClick)
        nearSearchVoApi:openDialog(sceneGame,layerNum)
    end
    -- 查找附近按钮
    self.findSprite=GetButtonItem("nearSearchBtn.png","nearSearchBtn_Down.png","worldBtnRecord_Down.png",findHandler,nil,nil,nil)
    self.findSprite:setAnchorPoint(ccp(1,0))
    local findSpriteMenu=CCMenu:createWithItem(self.findSprite)
    findSpriteMenu:setPosition(ccp(G_VisibleSizeWidth-6,-(G_VisibleSizeHeight-275)))
    findSpriteMenu:setTouchPriority(-23)
    self.mySpriteWorld:addChild(findSpriteMenu)

    -- 佣兵挑战快捷按钮
    self:refreshYbtzNode()

    local playItem,playMenu
    if base.youhuaSwitch == 1 then
        --世界地图玩法按钮
        local function showPlayPanel()
            require "luascript/script/game/scene/gamedialog/worldScenePlay/worldScenePlayDialog"
            local td=worldScenePlayDialog:new()
            local dialog=td:init(3)
            sceneGame:addChild(dialog,3)
        end
        playItem=GetButtonItem("worldScenePlay_btnDown.png","worldScenePlay_btn.png","worldScenePlay_btn.png",showPlayPanel,nil,nil,nil)
        playMenu=CCMenu:createWithItem(playItem)
        playMenu:setTouchPriority(-22)
        playItem:setAnchorPoint(ccp(1,0))
        playMenu:setPosition(G_VisibleSizeWidth-6,-(G_VisibleSizeHeight-355))
        playMenu:setTag(2)
        self.mySpriteWorld:addChild(playMenu)
    end

    local function syClick()
    end

    -- 坐标显示区的起始x坐标
    local editBoxPosX=280
    -- 坐标显示区的起始y坐标
    local editBoxPosY=55
    local xLabel=GetTTFLabel("X",30)
    xLabel:setAnchorPoint(ccp(0,0))
    xLabel:setPosition(editBoxPosX,editBoxPosY-20)
    self.mySpriteWorld:addChild(xLabel)
    local function tthandler()
    
    end
    local function callBackXHandler(fn,eB,str,type)
         
        if type==1 then  --检测文本内容变化
            if str=="" then
                self.m_lastSearchXValue=playerVoApi:getMapX()
                self.m_labelX:setString(self.m_lastSearchXValue)
                do
                    return
                end
            end
            if tonumber(str)==nil then
                eB:setText(self.m_lastSearchXValue)
            else
                if tonumber(str)>=1 and tonumber(str)<=600 then
                    self.m_lastSearchXValue=tonumber(str)
                else
                    if tonumber(str)<1 then
                        eB:setText(1)
                        self.m_lastSearchXValue=1
                    end
                    if tonumber(str)>600 then
                        eB:setText(600)
                        self.m_lastSearchXValue=600
                    end  
                end
            end
            self.m_labelX:setString(self.m_lastSearchXValue)
        elseif type==2 then --检测文本输入结束
            eB:setVisible(false)
        end
    end
    self.m_labelX=GetTTFLabel("",25)
    self.m_labelX:setPosition(ccp(editBoxPosX+70,editBoxPosY))
    self.mySpriteWorld:addChild(self.m_labelX,2)
    self.m_labelX:setString(playerVoApi:getMapX())
    self.m_lastSearchXValue=playerVoApi:getMapX()

    local xBox=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler)
    local editXBox
    if G_isIOS()==true then
        editXBox=CCEditBox:createForLua(CCSize(xBox:getContentSize().width,xBox:getContentSize().height),xBox,nil,nil,callBackXHandler)
    else
        editXBox=CCEditBox:createForLua(CCSize(130,80),xBox,nil,nil,callBackXHandler)
    end
    
    editXBox:setPosition(ccp(editBoxPosX+70,editBoxPosY))
    if G_isIOS()==true then
        editXBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editXBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    editXBox:setVisible(false)
    self.mySpriteWorld:addChild(editXBox,3,55001)
    
    local function tthandler2()
        PlayEffect(audioCfg.mouseClick)
        editXBox:setVisible(true)
    end
    local xBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler2)
    xBoxBg:setPosition(ccp(editBoxPosX+70,editBoxPosY))
    xBoxBg:setTouchPriority(-23)
    xBoxBg:setOpacity(255)
    self.mySpriteWorld:addChild(xBoxBg)
    
    local yLabel=GetTTFLabel("Y",30)
    yLabel:setAnchorPoint(ccp(0,0))
    yLabel:setPosition(editBoxPosX+130,editBoxPosY-20)
    self.mySpriteWorld:addChild(yLabel)
    
    local function callBackYHandler(fn,eB,str,type)
        if type==1 then  --检测文本内容变化
            if str=="" then
                self.m_lastSearchYValue=playerVoApi:getMapY()
                self.m_labelY:setString(self.m_lastSearchYValue)
                do
                    return
                end
            end
            if tonumber(str)==nil then
                eB:setText(self.m_lastSearchYValue)
            else
                if tonumber(str)>=1 and tonumber(str)<=600 then
                    self.m_lastSearchYValue=tonumber(str)
                else
                    if tonumber(str)<1 then
                        eB:setText(1)
                        self.m_lastSearchYValue=1
                    end
                    if tonumber(str)>600 then
                        eB:setText(600)
                        self.m_lastSearchYValue=600
                    end
                end
            end
            self.m_labelY:setString(self.m_lastSearchYValue)
        elseif type==2 then --
            eB:setVisible(false)
        end 
    end
    self.m_labelY=GetTTFLabel("",25)
    self.m_labelY:setPosition(ccp(editBoxPosX+200,editBoxPosY))
    self.m_labelY:setString(playerVoApi:getMapY())
    self.m_lastSearchYValue=playerVoApi:getMapY()
    self.mySpriteWorld:addChild(self.m_labelY,2)
    
    local yBox=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler)
    local editYBox
    if G_isIOS()==true then
        editYBox=CCEditBox:createForLua(CCSize(yBox:getContentSize().width,yBox:getContentSize().height),yBox,nil,nil,callBackYHandler)
    else
        editYBox=CCEditBox:createForLua(CCSize(130,80),yBox,nil,nil,callBackYHandler)
    end
    
    editYBox:setPosition(ccp(editBoxPosX+200,editBoxPosY))
    editYBox:setVisible(false)
    if G_isIOS()==true then
        editYBox:setInputMode(CCEditBox.kEditBoxInputModePhoneNumber)
    else
        editYBox:setInputMode(CCEditBox.kEditBoxInputModeAny)
    end
    self.mySpriteWorld:addChild(editYBox,3,55002)
    
    local function tthandler3()
        PlayEffect(audioCfg.mouseClick)
        editYBox:setVisible(true)
    end
    local yBoxBg=LuaCCScale9Sprite:createWithSpriteFrameName("worldInputBg.png",CCRect(10,10,5,5),tthandler3)
    yBoxBg:setPosition(ccp(editBoxPosX+200,editBoxPosY))
    --yBoxBg:setContentSize(CCSize(80,40))
    yBoxBg:setTouchPriority(-23)
    yBoxBg:setOpacity(255)
    self.mySpriteWorld:addChild(yBoxBg)


    local function ssHandler() --搜索
         PlayEffect(audioCfg.mouseClick)
         worldScene:focus(self.m_lastSearchXValue,self.m_lastSearchYValue)
         worldBaseVoApi:setSearchFlag(true)
    end
    -- 搜索按钮
    local ssSprite=GetButtonItem("worldBtnSearch.png","worldBtnSearch_Down.png","worldBtnSearch_Down.png",ssHandler,nil,nil,nil)
    ssSprite:setAnchorPoint(ccp(0,1))
    local ssSpriteMenu=CCMenu:createWithItem(ssSprite);
    ssSpriteMenu:setPosition(ccp(545,self.mySpriteWorld:getContentSize().height-18+heightPos))
    ssSpriteMenu:setTouchPriority(-23);
    self.mySpriteWorld:addChild(ssSpriteMenu)
    -- 搜索文字label
    local ssLabel=GetTTFLabel(getlocal("world_scene_search"),18);
    ssLabel:setAnchorPoint(ccp(0.5,0.5))
    ssLabel:setPosition(ssSprite:getContentSize().width/2,-heightPos-1)
    ssSprite:addChild(ssLabel)

    self.invaderLayerPosY = 0
    local barMenu
    if base.wl==1 and base.goldmine==1 then
        --世界地图上采集资源的条
        local function showCollectResDialog()
            require "luascript/script/game/scene/gamedialog/mineSmallDialog"
            local layerNum=3
            smallDialog:showMineGatherDialog("TaskHeaderBg.png",CCSizeMake(500,750),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,layerNum)     
        end
        local resBarSprite=GetButtonItem("goldmineWordBtn.png","goldmineWordBtn_down.png","goldmineWordBtn_down.png",showCollectResDialog,nil,nil,nil)
        barMenu=CCMenu:createWithItem(resBarSprite);
        barMenu:setTouchPriority(-21);
        resBarSprite:setAnchorPoint(ccp(1,1));
        barMenu:setPosition(G_VisibleSizeWidth-5,0);
        barMenu:setTag(1)
        self.mySpriteWorld:addChild(barMenu)

        self.invaderLayerPosY = -90

        if playItem then
            playItem:setAnchorPoint(ccp(1,1))
            playMenu:setPosition(G_VisibleSizeWidth-5,-90)

            self.invaderLayerPosY = -180
        end

    end

    -- 军团领地小地图
    if base.allianceDomainSwitch==1 then

        if barMenu then
            barMenu:removeFromParentAndCleanup(true)
            barMenu = nil
        end

        if playMenu then
            playMenu:removeFromParentAndCleanup(true)
            playMenu = nil
        end

        local function showDialog()
            PlayEffect(audioCfg.mouseClick)
            allianceDomainVoApi:showMiniMapDialog(3)
        end
        local allianceMiniMapItem=GetButtonItem("goldmineWordBtn.png","goldmineWordBtn_down.png","goldmineWordBtn_down.png",showDialog,nil,nil,nil)
        local allianceMiniMapMenu=CCMenu:createWithItem(allianceMiniMapItem)
        allianceMiniMapMenu:setTouchPriority(-21)
        allianceMiniMapItem:setAnchorPoint(ccp(1,1))
        allianceMiniMapMenu:setPosition(G_VisibleSizeWidth-5,0)
        self.mySpriteWorld:addChild(allianceMiniMapMenu)

        self.invaderLayerPosY = -5-allianceMiniMapItem:getContentSize().height

        -- 显示定位到海域基地按钮
        if base.allianceDomainWar==1 then
            local function focusFunc()
                PlayEffect(audioCfg.mouseClick)
                local x,y = allianceDomainVoApi:getAllianceDomainCenterPos()
                if x and y then
                    allianceDomainVoApi:createHandler(x,y)
                else
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("allianceDomain_no_domain"),28)
                end
            end
            local adFoucsItem=GetButtonItem("aD_domain_focus.png","aD_domain_focus_down.png","aD_domain_focus_down.png",focusFunc)
            adFoucsItem:setAnchorPoint(ccp(1,1))
            adFoucsItem:setPosition(G_VisibleSizeWidth-5,-5-allianceMiniMapItem:getContentSize().height)
            
            local function battleListFunc()
                PlayEffect(audioCfg.mouseClick)
                allianceDomainVoApi:showSignUpListSmallDialog(3,nil,true)
            end
            self.domainWarBattleListItem=GetButtonItem("ad_battle_list_btn.png","ad_battle_list_btn_down.png","ad_battle_list_btn_down.png",battleListFunc)
            self.domainWarBattleListItem:setAnchorPoint(ccp(1,1))
            self.domainWarBattleListItem:setPosition(G_VisibleSizeWidth-5,adFoucsItem:getPositionY()-5-adFoucsItem:getContentSize().height)

            local adFoucsMenu=CCMenu:createWithItem(adFoucsItem)
            adFoucsMenu:addChild(self.domainWarBattleListItem)
            adFoucsMenu:setTouchPriority(-22)
            adFoucsMenu:setPosition(0,0)
            self.mySpriteWorld:addChild(adFoucsMenu)

            if allianceDomainVoApi:checkIsDomainWarStart()==false then
                self.domainWarBattleListItem:setEnabled(false)
                self.domainWarBattleListItem:setVisible(false)
            end
        end
    end
end

function mainUI:updateMySpriteMain( ... )
    if self.mySpriteLeft then
        self.mySpriteLeft:removeAllChildrenWithCleanup(true)
        self.mySpriteLeft:removeFromParentAndCleanup(true)
        self.mySpriteLeft = nil
    end
    if self.mySpriteRight then
        self.mySpriteRight:removeAllChildrenWithCleanup(true)
        self.mySpriteRight:removeFromParentAndCleanup(true)
        self.mySpriteRight = nil
    end
    if self.mySpriteMain then
        self.mySpriteMain:removeAllChildrenWithCleanup(true)
        self.mySpriteMain:removeFromParentAndCleanup(true)
        self.mySpriteMain = nil
    end
    self.m_labelMoney = nil
    self.goldSpForAnim = nil
    self.m_labelMoney1 = nil
    self.m_labelGold = nil
    self.m_labelR1 = nil
    self.m_labelR2 = nil
    self.m_labelR3 = nil
    self.m_labelR4 = nil

    -- self.r1BarPic = nil
    -- self.r2BarPic = nil
    -- self.r3BarPic = nil
    -- self.r4BarPic = nil
    -- self.goldBarPic = nil

    self.nameLb = nil
    self.m_labelLevel = nil
    self.m_rankMainUI = nil

    self.m_vipLevel = nil
    self.powerLb = nil

    self.m_luaSpBuff = nil
    self.m_luaSpBuffSp1 = nil
    self.m_luaSpBuffSp2 = nil
    self.m_luaSpBuffSp3 = nil
    self.m_luaSpBuffSp4 = nil
    self.m_luaSpBuffSp5 = nil
    self.m_luaSpBuffSp6 = nil

    self.playerIconTipSp = nil--玩家头像旁边的小红点
    self.sqhxBuffBtn = nil
    local function touch(object,name,tag)
    end
    -- 基地ui
    self.mySpriteMain=LuaCCSprite:createWithSpriteFrameName("mainUiTop.png",touch) --mainUiTop.png是透明图片，只是为了不改变contentSize
    -- 背景是透明的，防止串图，将其设置为透明的
    self.mySpriteMain:setOpacity(0)
    self.mySpriteMain:setAnchorPoint(ccp(0,1))
    self.mySpriteMain:setPosition(ccp(0,G_VisibleSizeHeight))
    self.myUILayer:addChild(self.mySpriteMain,13);
    
    local function pushLeft()
        if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==2 then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)
        local td = playerVoApi:showPlayerDialog(1,3)

        G_commonStringSave("domainTechPlayerPrompt")
    
        if platCfg.platNewGuideVersion[G_curPlatName()]==1 then
            if newGuidMgr:getSign()==15 then
                td:tabClick(1)
            end
        end
        -- 引导下一步
        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==45)then
            otherGuideMgr:toNextStep()
        end

        newGuidMgr:toNextAfterDone()
    end
    -- 玩家基础信息框
    self.mySpriteLeft=GetButtonItem("mainUiTop_topLeft.png","mainUiTop_topLeft.png","mainUiTop_topLeft.png",pushLeft,nil,nil,nil)
    local leftMenu=CCMenu:createWithItem(self.mySpriteLeft);
    leftMenu:setTouchPriority(-21);
    self.mySpriteLeft:setAnchorPoint(ccp(0,1));
    leftMenu:setPosition(0,self.mySpriteMain:getContentSize().height);
    leftMenu:setTag(1)
    self.mySpriteMain:addChild(leftMenu)
    
    local function pushRight()
        if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==2 then
            do
                return
            end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        PlayEffect(audioCfg.mouseClick)

        require "luascript/script/game/scene/gamedialog/isLandStateDialog"
        local td=isLandStateDialog:new()
        local tbArr={getlocal("resource"),getlocal("state")}
        local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("islandState"),true,3)
        sceneGame:addChild(dialog,3)
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            littleHelperGuide:setHide()
        end

    end
    -- 资源信息条
    self.mySpriteRight=GetButtonItem("mainUiTop_bottom.png","mainUiTop_bottom.png","mainUiTop_bottom.png",pushRight,nil,nil,nil)
    local rightMenu=CCMenu:createWithItem(self.mySpriteRight);
    rightMenu:setTouchPriority(-21);
    self.mySpriteRight:setAnchorPoint(ccp(0,1));
    rightMenu:setPosition(self.mySpriteLeft:getContentSize().width,self.mySpriteMain:getContentSize().height);
    rightMenu:setTag(1)
    self.mySpriteMain:addChild(rightMenu)
    -- 金币按钮
    local function showRechargeDialog()

        if newGuidMgr:isNewGuiding() then
                do return end
        end
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        vipVoApi:showRechargeDialog(3)
    end
    


    -- 充值按钮上加闪亮动画
    local goldButton = GetButtonItem("mainUiTop_topRight.png","mainUiTop_topRight.png","mainUiTop_topRight.png",showRechargeDialog,nil,nil,nil)
    local posY = goldButton:getContentSize().height/3
    if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" then
        -- 获取金币文字图片
        local rechargeLbSp = CCSprite:createWithSpriteFrameName("recharge_Lb.png")
        rechargeLbSp:setAnchorPoint(ccp(0.5,1))
        rechargeLbSp:setPosition(ccp(goldButton:getContentSize().width/2,goldButton:getContentSize().height-18))
        goldButton:addChild(rechargeLbSp,1)
        posY = 15
    end

    self.m_labelMoney=GetTTFLabel(FormatNumber(playerVoApi:getGems()),24)
    self.m_labelMoney:setAnchorPoint(ccp(0.5,0))
    self.m_labelMoney:setPosition(ccp(goldButton:getContentSize().width/2+12,posY))
    goldButton:addChild(self.m_labelMoney)

    local goldSp=CCSprite:createWithSpriteFrameName("IconGoldNew.png")
    goldSp:setAnchorPoint(ccp(1,0.5))
    goldSp:setPosition(ccp(0,self.m_labelMoney:getContentSize().height/2-2))
    self.m_labelMoney:addChild(goldSp)

    self.goldSpForAnim = CCSprite:createWithSpriteFrameName("IconGoldNew.png")
    self.goldSpForAnim:setAnchorPoint(ccp(0.5,0.5))
    self.goldSpForAnim:setPosition(getCenterPoint(goldSp))
    goldSp:addChild(self.goldSpForAnim)

  
    local spcSp=CCSprite:createWithSpriteFrameName("buy_light_0.png")
    local  spcArr=CCArray:create()
    for kk=0,11 do
        local nameStr="buy_light_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end
    local animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setDelayPerUnit(0.06)
    local animate=CCAnimate:create(animation)
    spcSp:setAnchorPoint(ccp(0.5,0.5))
    spcSp:setPosition(ccp(goldButton:getContentSize().width/2,goldButton:getContentSize().height/2))
    spcSp:setScaleX(0.75)
    spcSp:setScaleY(0.9)
    goldButton:addChild(spcSp)
    local delayAction=CCDelayTime:create(1)
    local seq=CCSequence:createWithTwoActions(animate,delayAction)
    local repeatForever=CCRepeatForever:create(seq)
    spcSp:runAction(repeatForever)

    local goldMenu=CCMenu:createWithItem(goldButton);
    goldMenu:setTouchPriority(-21);
    goldButton:setAnchorPoint(ccp(1,1));

    goldMenu:setPosition(self.mySpriteMain:getContentSize().width,self.mySpriteMain:getContentSize().height);
    goldMenu:setTag(1)
    self.mySpriteMain:addChild(goldMenu)

    if base.worldCupSwitch == 1 and base.worldCupVersion ==3 then
        local mainuiTopFlag1 = CCSprite:createWithSpriteFrameName("mainUiTop_Flag.png")
        mainuiTopFlag1:setAnchorPoint(ccp(1,1))
        mainuiTopFlag1:setPosition(mainuiTopFlag1:getContentSize().width-90,self.mySpriteMain:getContentSize().height-160)
        self.mySpriteMain:addChild(mainuiTopFlag1)
        mainuiTopFlag1:setTag(1111)

        local mainuiTopFlag2 = CCSprite:createWithSpriteFrameName("mainUiTop_Flag.png")
        mainuiTopFlag2:setAnchorPoint(ccp(1,1))
        mainuiTopFlag2:setPosition(self.mySpriteMain:getContentSize().width/2+90,self.mySpriteMain:getContentSize().height-110)
        self.mySpriteMain:addChild(mainuiTopFlag2)
        mainuiTopFlag2:setTag(1112)

        local mainuiTopFlag3 = CCSprite:createWithSpriteFrameName("mainUiTop_Flag.png")
        mainuiTopFlag3:setAnchorPoint(ccp(1,1))
        mainuiTopFlag3:setPosition(self.mySpriteMain:getContentSize().width,self.mySpriteMain:getContentSize().height-90)
        self.mySpriteMain:addChild(mainuiTopFlag3)
        mainuiTopFlag3:setTag(1113)
    end    
    
    --右边板子 label  资源进度条
    
    local r1P,r2P,r3P,r4P,rGP = buildingVoApi:getResourcePercent();
    local lbSize=20

    -- 六种资源图片的精灵
    local spGoldPic = CCSprite:createWithSpriteFrameName("resource_gold.png")
    local spMoneyPic
    if base.switchBoom==1 then
        spMoneyPic = CCSprite:createWithSpriteFrameName("Icon_boom_small.png")
    else 
        spMoneyPic = CCSprite:createWithSpriteFrameName("IconGold.png")
    end
    local spR1Pic = CCSprite:createWithSpriteFrameName("resource_r1.png")
    local spR2Pic = CCSprite:createWithSpriteFrameName("resource_r2.png")
    local spR3Pic = CCSprite:createWithSpriteFrameName("resource_r3.png")
    local spR4Pic = CCSprite:createWithSpriteFrameName("resource_r4.png")
    
    -- 六种资源图片的精灵位置
    spGoldPic:setPosition(36,85)
    spR1Pic:setPosition(34,60)
    spR2Pic:setPosition(150,85)
    spR3Pic:setPosition(147,60)
    spR4Pic:setPosition(269,85)
    spMoneyPic:setPosition(272,60)
    -- 加入精灵到层
    self.mySpriteRight:addChild(spGoldPic,5)
    self.mySpriteRight:addChild(spR1Pic,5)
    self.mySpriteRight:addChild(spR2Pic,5)
    self.mySpriteRight:addChild(spR3Pic,5)
    self.mySpriteRight:addChild(spR4Pic,5)
    self.mySpriteRight:addChild(spMoneyPic,5)

    -- 进度条与前面的资源图片在x轴上的间距
    local xDiff = 25
    if base.switchBoom==1 then
        -- 当前繁荣度和最大值
        local cur = boomVoApi:getCurBoom()
        local max = boomVoApi:getMaxBoom()
        -- 繁荣度
        self.m_labelMoney1=GetTTFLabel(FormatNumber(cur),lbSize)
        self.m_labelMoney1:setAnchorPoint(ccp(0.5,0.5))
        self.m_labelMoney1:setPosition(ccp(xDiff+2+spMoneyPic:getPositionX() + spMoneyPic:getContentSize().width,spMoneyPic:getPositionY()))
        self.m_labelMoney1:setColor(G_ColorWhite)
        self.mySpriteRight:addChild(self.m_labelMoney1,5)
        -- 百分比
        local rBoom = cur/max
        -- 繁荣度 进度条
        AddProgramTimer(self.mySpriteRight,ccp(xDiff-1+spMoneyPic:getPositionX() + spMoneyPic:getContentSize().width,spMoneyPic:getPositionY()),9,nil,nil,"resourceBlank.png","resourceBar.png",901)
        local boomTimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(9),"CCProgressTimer")
        boomTimerSprite:setPercentage(rBoom)
    else
        -- 钻石
        self.m_labelMoney1=GetTTFLabel(FormatNumber(playerVoApi:getGems()),lbSize)
        self.m_labelMoney1:setAnchorPoint(ccp(0.5,0.5))
        self.m_labelMoney1:setPosition(ccp(xDiff-1+spMoneyPic:getPositionX() + spMoneyPic:getContentSize().width,spMoneyPic:getPositionY()))
        self.m_labelMoney1:setColor(G_ColorWhite)
        self.mySpriteRight:addChild(self.m_labelMoney1,5)
    end

    -- 稀土
    self.m_labelGold=GetTTFLabel(FormatNumber(playerVoApi:getGold()),lbSize);
    self.m_labelGold:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelGold:setPosition(ccp(xDiff-2+spGoldPic:getPositionX() + spGoldPic:getContentSize().width,spGoldPic:getPositionY()));
    self.m_labelGold:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelGold,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff-2+spGoldPic:getPositionX() + spGoldPic:getContentSize().width,spGoldPic:getPositionY()),10,nil,nil,"resourceBlank.png","resourceBar.png",1001);
    local goldTimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(10),"CCProgressTimer")
    goldTimerSprite:setPercentage(rGP);

    -- 
    self.m_labelR1=GetTTFLabel(FormatNumber(playerVoApi:getR1()),lbSize);
    self.m_labelR1:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR1:setPosition(ccp(xDiff + spR1Pic:getPositionX() + spR1Pic:getContentSize().width,spR1Pic:getPositionY()));
    self.mySpriteRight:addChild(self.m_labelR1,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff + spR1Pic:getPositionX() + spR1Pic:getContentSize().width,spR1Pic:getPositionY()),11,nil,nil,"resourceBlank.png","resourceBar.png",1101);
    local r1TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(11),"CCProgressTimer")
    r1TimerSprite:setPercentage(r1P);

    -- 
    self.m_labelR2=GetTTFLabel(FormatNumber(playerVoApi:getR2()),lbSize);
    self.m_labelR2:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR2:setPosition(ccp(xDiff-3+spR2Pic:getPositionX() + spR2Pic:getContentSize().width,spR2Pic:getPositionY()));
    self.m_labelR2:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelR2,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff-3+spR2Pic:getPositionX() + spR2Pic:getContentSize().width,spR2Pic:getPositionY()),12,nil,nil,"resourceBlank.png","resourceBar.png",1201);
    local r2TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(12),"CCProgressTimer")
    r2TimerSprite:setPercentage(r2P);

    -- 
    self.m_labelR3=GetTTFLabel(FormatNumber(playerVoApi:getR3()),lbSize);
    self.m_labelR3:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR3:setPosition(ccp(xDiff + spR3Pic:getPositionX() + spR3Pic:getContentSize().width,spR3Pic:getPositionY()));
    self.m_labelR3:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelR3,5);
    --
    AddProgramTimer(self.mySpriteRight,ccp(xDiff + spR3Pic:getPositionX() + spR3Pic:getContentSize().width,spR3Pic:getPositionY()),13,nil,nil,"resourceBlank.png","resourceBar.png",1301);
    local r3TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(13),"CCProgressTimer")
    r3TimerSprite:setPercentage(r3P);

    -- 
    self.m_labelR4=GetTTFLabel(FormatNumber(playerVoApi:getR4()),lbSize);
    self.m_labelR4:setAnchorPoint(ccp(0.5,0.5));
    self.m_labelR4:setPosition(ccp(xDiff+2+spR4Pic:getPositionX() + spR4Pic:getContentSize().width,spR4Pic:getPositionY()));
    self.m_labelR4:setColor(G_ColorWhite);
    self.mySpriteRight:addChild(self.m_labelR4,5);
    
    AddProgramTimer(self.mySpriteRight,ccp(xDiff+2+spR4Pic:getPositionX() + spR4Pic:getContentSize().width,spR4Pic:getPositionY()),14,nil,nil,"resourceBlank.png","resourceBar.png",1401);
    local r4TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(14),"CCProgressTimer")
    r4TimerSprite:setPercentage(r4P);
    
    local protectResource =buildingVoApi:getProtectResource()
    local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(1)
    if playerVoApi:getR1()>=bcapacity then
        self.m_labelR1:setColor(G_ColorRed2)
    elseif playerVoApi:getR1()>protectResource then
        self.m_labelR1:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(2)
    if playerVoApi:getR2()>=bcapacity then
        self.m_labelR2:setColor(G_ColorRed2)
    elseif playerVoApi:getR2()>protectResource then
        self.m_labelR2:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(3)
    if playerVoApi:getR3()>=bcapacity then
        self.m_labelR3:setColor(G_ColorRed2)
    elseif playerVoApi:getR3()>protectResource then
        self.m_labelR3:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(4)
    if playerVoApi:getR4()>=bcapacity then
        self.m_labelR4:setColor(G_ColorRed2)
    elseif playerVoApi:getR4()>protectResource then
        self.m_labelR4:setColor(G_ColorYellowPro2)
    end
    bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(5)
    if playerVoApi:getGold()>=bcapacity then
        self.m_labelGold:setColor(G_ColorRed2)
    elseif playerVoApi:getGold()>protectResource then
        self.m_labelGold:setColor(G_ColorYellowPro2)
    end
    --左边板子进度条  能量和等级进度条

    -- 当前经验值百分比
    local xpPercent = playerVoApi:getLvPercent()
    -- 经验百分比的字符串
    local percentStr = xpPercent .. "/100"
    -- 经验进度条按百分比 分不同颜色显示
    AddProgramTimer(self.mySpriteLeft,ccp(63,34),11,nil,nil,nil,"xpBar.png");
    -- 获得进度条对象
    local expTimerSprite = tolua.cast(self.mySpriteLeft:getChildByTag(11),"CCProgressTimer")
    -- 设置进度百分比
    expTimerSprite:setPercentage(xpPercent);
 
    -- 当前能量百分比
    local energyPercent = playerVoApi:getEnergyPercent()*100
    -- 能量百分比字符串
    percentStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax
    AddProgramTimer(self.mySpriteLeft,ccp(63,19),10,10201,percentStr,nil,"energyBar.png");
    local timerSprite = tolua.cast(self.mySpriteLeft:getChildByTag(10),"CCProgressTimer");
    local timerLabel = tolua.cast(timerSprite:getChildByTag(10201),"CCLabelTTF")
    timerLabel:setFontSize(14)
    timerLabel:setColor(G_ColorWhite)
    timerSprite:setPercentage(energyPercent);
    
    --左边板子 等级label 姓名label
    self.nameLb=GetTTFLabel(G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),14);
    self.nameLb:setAnchorPoint(ccp(0.5,1));
    self.nameLb:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,self.mySpriteLeft:getContentSize().height-11));
    self.nameLb:setColor(G_ColorWhite);
    self.nameLb:setVisible(true)
    self.mySpriteLeft:addChild(self.nameLb,5);

    -- 等级背景
    local levelBgSp = CCSprite:createWithSpriteFrameName("mainUiLevelBg.png")
    levelBgSp:setAnchorPoint(ccp(0,1))
    levelBgSp:setPosition(ccp(7,self.mySpriteLeft:getContentSize().height*0.35))
    self.mySpriteLeft:addChild(levelBgSp,5)
    -- 等级label
    self.m_labelLevel=GetTTFLabel(getlocal("fightLevel",{playerVoApi:getPlayerLevel()}),14);
    self.m_labelLevel:setAnchorPoint(ccp(0.5,1));
    self.m_labelLevel:setPosition(ccp(levelBgSp:getPositionX()+levelBgSp:getContentSize().width/2,self.mySpriteLeft:getContentSize().height*0.35));
    self.m_labelLevel:setColor(G_ColorWhite);
    self.mySpriteLeft:addChild(self.m_labelLevel,6);
    
    -- 能量闪电图标
    local energyIconSp = CCSprite:createWithSpriteFrameName("energyIcon.png");
    energyIconSp:setAnchorPoint(ccp(0.5,0.5));
    energyIconSp:setScale(0.5)
    energyIconSp:setPosition(ccp(energyIconSp:getContentSize().width*0.98,energyIconSp:getContentSize().height*0.62));
    self.mySpriteLeft:addChild(energyIconSp,5);
    --头像
    local picId = playerVoApi:getPic()
    local personPhoto = playerVoApi:getPlayerPhotoSpById(picId)
    personPhoto:setAnchorPoint(ccp(0.5,0.5));
    if tonumber(picId) > 2 then
        personPhoto:setScale(0.64)
    else
        personPhoto:setScale(0.85)
    end
    personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,self.mySpriteLeft:getContentSize().height/2+7))
    personPhoto:setTag(767)
    self.mySpriteLeft:addChild(personPhoto,4);

    -- 军衔
    local rankStr=playerVoApi:getRankIconName()
    self.m_rankMainUI=playerVoApi:getRank();
    local rankSP = CCSprite:createWithSpriteFrameName(rankStr);
    rankSP:setAnchorPoint(ccp(1,0));
    rankSP:setPosition(ccp(self.mySpriteLeft:getContentSize().width-12,46));
    rankSP:setScale(0.4)
    rankSP:setTag(50)
    self.mySpriteLeft:addChild(rankSP,6);


    -- vip按钮
    self:switchVipIcon()
    -- 更新buff状态
    self:switchStateIcon()
end

function mainUI:updateMySpriteDown( ... )
    self.m_newsNumTab={}
    self.m_functionBtnTb = {}
    self.invaderIcon = nil
    self.m_menuToggle = nil
    if self.m_menuToggle then
        self.m_menuToggle:removeAllChildrenWithCleanup(true)
        self.m_menuToggle:removeFromParentAndCleanup(true)
        self.m_menuToggle = nil
    end
    self.tv = nil
    if self.mySpriteDown then
        self.mySpriteDown:removeAllChildrenWithCleanup(true)
        self.mySpriteDown:removeFromParentAndCleanup(true)
        self.mySpriteDown = nil
    end
    if self.m_chatBtn then
        self.m_chatBtn:removeAllChildrenWithCleanup(true)
        self.m_chatBtn:removeFromParentAndCleanup(true)
        self.m_chatBtn = nil
    end
    if self.m_chatBg then
        self.m_chatBg:removeAllChildrenWithCleanup(true)
        self.m_chatBg:removeFromParentAndCleanup(true)
        self.m_chatBg = nil
    end
    self.m_labelLastType = nil
    self.m_labelLastName = nil
    self.m_labelLastMsg = nil
    local function touch(object,name,tag)
    end
    -- 场景下方信息条的背景框
    self.mySpriteDown = LuaCCSprite:createWithSpriteFrameName("mainUiBottom.png",touch);
    self.mySpriteDown:setAnchorPoint(ccp(0.5,0));
    self.mySpriteDown:setPosition(G_VisibleSizeWidth-self.mySpriteDown:getContentSize().width/2,0);
    self.myUILayer:addChild(self.mySpriteDown,2);
    self.mySpriteDown:setTouchPriority(-21);
    if base.worldCupSwitch == 1 and base.worldCupVersion ==3 then
        local addBg = CCSprite:createWithSpriteFrameName("mainUiBottom_worldCup.png")
        addBg:setAnchorPoint(ccp(0.5,0.5))
        addBg:setPosition(self.mySpriteDown:getContentSize().width/2-4,self.mySpriteDown:getContentSize().height/2)
        self.mySpriteDown:addChild(addBg) 
        addBg:setTag(11)
    end
        
    --聊天
    
    local function chatHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        end
        if newGuidMgr:isNewGuiding()==true then
            do return end
        end
        self:showLuckyBagTips(2)
        chatVoApi:showChatDialog(3, 1)
    end
    -- 聊天框按钮
    self.m_chatBtn=GetButtonItem("mainBtnChat.png","mainBtnChat_Down.png","mainBtnChat_Down.png",chatHandler,nil,nil,nil)
    self.m_chatBtn:setAnchorPoint(ccp(1,0))
    local chatSpriteMenu=CCMenu:createWithItem(self.m_chatBtn)
    chatSpriteMenu:setPosition(ccp(G_VisibleSizeWidth,self.mySpriteDown:getContentSize().height-1))
    chatSpriteMenu:setTouchPriority(-21)
    self.myUILayer:addChild(chatSpriteMenu,2)

  -- 聊天框背景
    self.m_chatBg = LuaCCSprite:createWithSpriteFrameName("mainChatBg.png",chatHandler)
    self.m_chatBg:setAnchorPoint(ccp(0,0))
    self.m_chatBg:setPosition(G_VisibleSize.width-self.m_chatBg:getContentSize().width,self.mySpriteDown:getContentSize().height)
    self.myUILayer:addChild(self.m_chatBg,1)
    self.m_chatBg:setTouchPriority(-20)
    
    self:setLastChat()


    self:resetRightTopIconPos()
    --底下切换按钮
    -- 基地按钮
    local select11 = CCSprite:createWithSpriteFrameName("newMainUiBase1.png");
    local select12 = CCSprite:createWithSpriteFrameName("newMainUiBase1.png");
    local menuItem1 = CCMenuItemSprite:create(select11,select12);  --(90,80)
    menuItem1:setTag(21);

    local worldIcon = CCSprite:createWithSpriteFrameName("mainworldicon.png")
    worldIcon:setPosition(ccp(menuItem1:getContentSize().width/2-5,menuItem1:getContentSize().height/2))
    menuItem1:addChild(worldIcon)

    if invaderVoApi:isOpen() >= 0 then
        local invaderIcon = CCSprite:createWithSpriteFrameName("invader_tipIcon.png")
        invaderIcon:setPosition(ccp(menuItem1:getContentSize().width-30,menuItem1:getContentSize().height/2 + 20))
        menuItem1:addChild(invaderIcon)
        self.invaderIcon = invaderIcon
        self.invaderIcon:setVisible(false)
    end

    local fadeOut = CCFadeTo:create(2,100)
    local scaleSmall = CCScaleTo:create(2,0.8)
    local fadeOutArr=CCArray:create()
    fadeOutArr:addObject(fadeOut)
    fadeOutArr:addObject(scaleSmall)
    local fadeOutSpawn=CCSpawn:create(fadeOutArr)

    local fadeIn = CCFadeTo:create(2,255)
    local scaleBig = CCScaleTo:create(2,1.1)
    local fadeInArr=CCArray:create()
    fadeInArr:addObject(fadeIn)
    fadeInArr:addObject(scaleBig)
    local fadeInSpawn=CCSpawn:create(fadeInArr)
    -- 渐显（放大2s）渐隐（缩小2s）
    local fadeSeq = CCSequence:createWithTwoActions(fadeOutSpawn,fadeInSpawn)
    worldIcon:runAction(CCRepeatForever:create(fadeSeq))

    local worldParticle = CCParticleSystemQuad:create("public/mainworld.plist")
    worldParticle:setPositionType(kCCPositionTypeFree)
    worldParticle:setPosition(ccp(menuItem1:getContentSize().width/2-5,menuItem1:getContentSize().height/2))
    menuItem1:addChild(worldParticle)

    local selectLabel1=GetTTFLabel(getlocal("main_scene_world"),G_t5);
    selectLabel1:setAnchorPoint(ccp(0.5,0.5))
    -- selectLabel1:setColor(G_ColorWhite)
    selectLabel1:setPosition(menuItem1:getContentSize().width/2-2,42)
    menuItem1:addChild(selectLabel1)
    
    -- 世界按钮
    local select31 = CCSprite:createWithSpriteFrameName("newMainUiBase2.png");
    local select32 = CCSprite:createWithSpriteFrameName("newMainUiBase2.png");
    local menuItem3 = CCMenuItemSprite:create(select31,select32);
    menuItem3:setTag(23);

    self:updateMainUIBaseBtnShow(menuItem3)

    local selectLabel3=GetTTFLabel(getlocal("main_scene_port"),G_t5);
    selectLabel3:setAnchorPoint(ccp(0.5,0.5))
    -- selectLabel3:setColor(G_ColorWhite)
    selectLabel3:setPosition(menuItem3:getContentSize().width/2-2,42)
    menuItem3:addChild(selectLabel3)
    --切换场景
    local function pushMenu(tag,object)
        if newGuidMgr:isNewGuiding() and (newGuidMgr.curStep==13 or newGuidMgr.curStep==42) then
            if self.m_menuToggle then
                 self.m_menuToggle:setSelectedIndex(0)
             end
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        if self.m_menuToggle then
            -- 按钮点击加粒子特效
            local changeUiParticle = CCParticleSystemQuad:create("public/btnParticle/changeMainUI.plist")
            changeUiParticle.positionType=kCCPositionTypeFree
            changeUiParticle:setPosition(ccp(self.m_menuToggle:getContentSize().width/2-3,self.m_menuToggle:getContentSize().height/2-10))
            changeUiParticle:setScale(0.68)
            changeUiParticle:setAutoRemoveOnFinish(true) -- 自动移除
            self.m_menuToggle:addChild(changeUiParticle,1)
        end

        local selectIndex = self.m_menuToggle:getSelectedIndex()
        if selectIndex==1 then
            selectIndex=2
        end
        
        if selectIndex==2 then
            if tonumber(playerVoApi:getPlayerLevel())<3 and tonumber(playerVoApi:getMapX())==-1 then
                if littleHelperGuide and littleHelperGuide.isGuiding==true then
                    littleHelperGuide:endNewGuid()
                end
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldSceneWillOpenDesc"),28)
                do
                    self:changeToMyPort()
                    return
                end
            end
        end

        sceneController:changeSceneByIndex(selectIndex)
        self:changeMainUI(selectIndex)
        if selectIndex == 2 then
            if littleHelperGuide and littleHelperGuide.isGuiding==true then
                littleHelperGuide:toNextStep()
            end
        end
    end

    self.m_menuToggle = CCMenuItemToggle:create(menuItem1)
    self.m_menuToggle:addSubItem(menuItem3)
    self.m_menuToggle:setSelectedIndex(0)
    self.m_menuToggle:registerScriptTapHandler(pushMenu)

    local menuAll=CCMenu:createWithItem(self.m_menuToggle)
    menuAll:setAnchorPoint(ccp(0.5,0))
    menuAll:setPosition(ccp(-64,82))
    menuAll:setTouchPriority(-23)
    self.mySpriteDown:addChild(menuAll,1)

    self.funcBtnCellSize = CCSizeMake(90,105)
    local function callBack(...)
       return self:eventHandler(...)
    end
    -- 主界面下方 功能按钮 的tableView
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(490,105),nil)--440改为490 dandan_update
    self.tv:setAnchorPoint(ccp(0,0));
    self.tv:setPosition(ccp(8,5))
    self.tv:setTableViewTouchPriority(-23);
    self.mySpriteDown:addChild(self.tv,90)
    self.tv:setMaxDisToBottomOrTop(0)
end

function mainUI:updateMenuToggleSmall( ... )
    local leftMenu = tolua.cast(self.myUILayer:getChildByTag(19801),"CCMenu")
    if leftMenu then
        leftMenu:removeFromParentAndCleanup(true)
        leftMenu = nil
    end
    self.m_menuToggleSmall = nil
    --串按钮 main_ui_42.png
    local function pushSmallMenu(tag,object)
        self:pushSmallMenu(tag,object)
    end
    -- 基地左侧缩放按钮
    local selectSp1 = CCSprite:createWithSpriteFrameName("mainBtnDown.png");
    local selectSp2 = CCSprite:createWithSpriteFrameName("mainBtnDown_Down.png");
    local menuItemSp1 = CCMenuItemSprite:create(selectSp1,selectSp2);  --(90,80)

    local selectSp3 = CCSprite:createWithSpriteFrameName("mainBtnUp.png");
    local selectSp4 = CCSprite:createWithSpriteFrameName("mainBtnUp_Down.png");
    local menuItemSp2 = CCMenuItemSprite:create(selectSp3,selectSp4);

    self.m_pointLuaSp = ccp(45,G_VisibleSizeHeight-325);

    self.m_menuToggleSmall = CCMenuItemToggle:create(menuItemSp1);
    self.m_menuToggleSmall:addSubItem(menuItemSp2)

    self.m_menuToggleSmall:registerScriptTapHandler(pushSmallMenu)
    if newGuidMgr:isNewGuiding() ==true then
        self.m_menuToggleSmall:setSelectedIndex(0)
    else
        self.m_menuToggleSmall:setSelectedIndex(1)
    end

    local menuAllSmall=CCMenu:createWithItem(self.m_menuToggleSmall);
    menuAllSmall:setPosition(self.m_pointLuaSp);
    menuAllSmall:setTouchPriority(-23);
    menuAllSmall:setTag(19801)
    self.myUILayer:addChild(menuAllSmall,10);


    self.m_skillHeigh = 78
end

function mainUI:reloadTv( ... )
  if self and self.tv then
    self.tv:reloadData()
  end
end

function mainUI:tvrecoverToRecordPoint()
    if self and self.tv then
        self.tv:recoverToRecordPoint(ccp(0,0))
    end
end


function mainUI:showTechQueue()
  local function clickTech()
      local bid=3
      local type=8
      local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
      if buildVo and buildVo.status>=0 then
        G_goto(GT_tech, 3, 1)
      else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
        do return end
      end

  end
  if self.TechQueueIcon==nil then
    self.TechQueueIcon=LuaCCSprite:createWithSpriteFrameName("Icon_ke_yan_zhong_xin.png",clickTech)
    self.TechQueueIcon:setPosition(self.TechQueueIcon:getContentSize().width/2,G_VisibleSizeHeight/2+self.TechQueueIcon:getContentSize().height+10+100)
    self.myUILayer:addChild(self.TechQueueIcon)
    self.TechQueueIcon:setTouchPriority(-23)
  end
  
end
function mainUI:showProduceQueue()
  local function clickProduce()
      local bid=11
      local type=6
      local buildVo=buildingVoApi:getBuildiingVoByBId(bid)
      if buildVo and buildVo.status>=0 then
        G_goto(GT_tankfactory, 3)
      else
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_"..tostring(bid-1)),30)
        do return end
      end

  end
  if self.produceQueueIcon==nil then
    self.produceQueueIcon=LuaCCSprite:createWithSpriteFrameName("Icon_tan_ke_gong_chang.png",clickProduce)
    self.produceQueueIcon:setPosition(self.produceQueueIcon:getContentSize().width/2,G_VisibleSizeHeight/2+100)
    self.produceQueueIcon:setTouchPriority(-23)
    self.myUILayer:addChild(self.produceQueueIcon)
  end
end
function mainUI:showBuildingQueue()
  local bid = 1
  local bType = 7
  local isBuilding = false
  local allBuildsVo=buildingVoApi.allBuildings  --buildingVoApi:getPortBuilding()  
  for k,v in pairs(allBuildsVo) do
     if v.status and v.status==2 then
      bid=v.id
      bType=v.type
      isBuilding=true
      break
     end
  end

    local function clickBuilding()
        playerVoApi:showPlayerDialog(3,3)
    end
  if self.isbuildingID ~= bid then
    self.isbuildingID=bid

    if self.buildingUpgradeTimeLb then
      self.buildingUpgradeTimeLb:removeFromParentAndCleanup(true)
      self.buildingUpgradeTimeLb=nil
    end
    if self.BuildingQueueIcon then
      self.BuildingQueueIcon:removeFromParentAndCleanup(true)
      self.BuildingQueueIcon=nil
    end
    local icon = buildingCfg[bType].icon
    if self.BuildingQueueIcon==nil then
      self.BuildingQueueIcon=LuaCCSprite:createWithSpriteFrameName(icon,clickBuilding)
      self.BuildingQueueIcon:setPosition(self.BuildingQueueIcon:getContentSize().width/2,G_VisibleSizeHeight/2-self.BuildingQueueIcon:getContentSize().height-10+100)
      self.BuildingQueueIcon:setTouchPriority(-23)
      self.myUILayer:addChild(self.BuildingQueueIcon)
    end
    
  end
  if isBuilding==true then
    local leftTime=GetTimeStr(buildingVoApi:getUpgradeLeftTime(bid))
    if self.buildingUpgradeTimeLb == nil then
      self.buildingUpgradeTimeLb = GetTTFLabel(leftTime,20)
      self.buildingUpgradeTimeLb:setAnchorPoint(ccp(0.5,0))
      self.buildingUpgradeTimeLb:setPosition(self.BuildingQueueIcon:getContentSize().width/2,5)
      self.BuildingQueueIcon:addChild(self.buildingUpgradeTimeLb)
    else
      self.buildingUpgradeTimeLb:setString(leftTime)
    end 
  else
    if self.buildingUpgradeTimeLb then
      self.buildingUpgradeTimeLb:removeFromParentAndCleanup(true)
      self.buildingUpgradeTimeLb=nil
    end
  end
  
  
end
-- 让左侧按钮展开
function mainUI:touchLuaSpExpnd()

   -- if newGuidMgr:isNewGuiding()==true then
   --      self.m_menuToggleSmall:setSelectedIndex(0)
   -- else
   --      self.m_menuToggleSmall:setSelectedIndex(1)
        if self.m_luaSpTab then
           for  k,v in pairs(self.m_luaSpTab) do
              -- v:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis))
              v:stopAllActions();
              if v:getTag()==108 then
                  if v:isVisible()==true then
                      self:moveDown(v,ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis-self.m_dis),self.m_luaTime+0.02*k)
                  end
              else
                  self:moveDown(v,ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis-self.m_dis),self.m_luaTime+0.02*k)
              end
              
              -- local tagV = v:getTag();
          end
        end
   -- end

end

-- 触摸精灵触发函数
function mainUI:touchLuaSp(object,name,tag)
        if G_checkClickEnable()==false then
                    do
                        return
                    end
        end
        if newGuidMgr:isNewGuiding() then
             do
                 return
             end
        end
    local isPlayEffect=true;
        if tag==101 then
            require "luascript/script/game/scene/gamedialog/isLandStateDialog"
            local td=isLandStateDialog:new()
            local tbArr={getlocal("resource"),getlocal("state")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("islandState"),true,3)
            sceneGame:addChild(dialog,3)
        
        elseif tag==102 then
            require "luascript/script/game/scene/gamedialog/isLandStateDialog"
            local td=isLandStateDialog:new()
            local tbArr={getlocal("resource"),getlocal("state")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("islandState"),true,3)
            td:tabClick(1)
            sceneGame:addChild(dialog,3)
            isPlayEffect=false;
        
        elseif tag==103 then
            local tabbuildings=buildingVoApi:getBuildingVoByBtype(9)
            local nbid=0;
            for k,v in pairs(tabbuildings) do
                nbid=v.id
            end
            require "luascript/script/game/scene/gamedialog/portbuilding/workshopDialog"
            local td=workshopDialog:new(nbid)
            local tbArr={getlocal("buildingTab"),getlocal("startProduceProp"),getlocal("chuanwu_scene_process")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("propBuilding"),true,3)
            sceneGame:addChild(dialog,3)
            td:tabClick(1)

        elseif tag==104 then
            local tabbuildings=buildingVoApi:getBuildingVoByBtype(8)
            local nbid=0;
            local nlevel=0
            local status = -1
            for k,v in pairs(tabbuildings) do
                nbid=v.id
                nlevel=v.level
                status=v.status
            end
            if status>0 then
              G_goto(GT_tech, 3, 1)
              isPlayEffect=false;

            elseif status==0 then
              local function buildCallBack( ... )
                G_goto(GT_tech, 3, 0)
                isPlayEffect=false
              end
              smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buildCallBack,getlocal("dialog_title_prompt"),getlocal("mainUI_techQuickBtn_prompt"),nil,4)
              do return end
            else
              smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("port_scene_building_tip_2"),30)
              do return end
            end

            

        
        elseif tag==105 then
            local bid=11;
            local tankSlot1=tankSlotVoApi:getSoltByBid(11)
            local tankSlot2=tankSlotVoApi:getSoltByBid(12)
            if SizeOfTable(tankSlot1)==0 and SizeOfTable(tankSlot2)==0 then
                bid=11;
            elseif SizeOfTable(tankSlot1)==0 and SizeOfTable(tankSlot2)>0 then
                bid=12;
            elseif SizeOfTable(tankSlot1)>0 and SizeOfTable(tankSlot2)==0 then
                bid=11;
            elseif SizeOfTable(tankSlot1)>0 and SizeOfTable(tankSlot2)>0 then
                bid=11;
            end
            local buildingVo=buildingVoApi:getBuildiingVoByBId(bid)
            if buildingVo.level==0 then
                bid=11
                buildingVo=nil
                buildingVo=buildingVoApi:getBuildiingVoByBId(bid)
                 local function buildCallBack( ... )
                    G_goto(GT_tankfactory, 3)
                end
              smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buildCallBack,getlocal("dialog_title_prompt"),getlocal("build"),nil,4)
              do return end
            end
            G_goto(GT_tankfactory, 3, 1)

        elseif tag==106 then
            playerVoApi:showPlayerDialog(3,3)
            if G_getCache("hcgc_task_guid9")=="true" then
                hcgcGuide:toNextStep(9, 9, "hcgc_task_guid9")
            elseif G_getCache("hcgc_task_guid11")=="true" then
                hcgcGuide:stopGuide()
                G_setCache("hcgc_task_guid9","false")
            end
        elseif tag==107 then

            local vipLv=playerVoApi:getVipLevel()
            local buildQueue=tonumber(Split(playerCfg.vip4BuildQueue,",")[vipLv+1])--当前vip可购买建造位
            local mybuildQueue=playerVoApi:getBuildingSlotNum()--当前拥有建造位
            local maxVipLevel = tonumber(playerVoApi:getMaxLvByKey("maxVip"))
            local maxbuildQueue=tonumber(Split(playerCfg.vip4BuildQueue,",")[maxVipLevel+1])

            if mybuildQueue<buildQueue then
                local costGems=playerCfg.buildQueuePrice[mybuildQueue+1]
                local function callBack()
                    if playerVoApi:getGems()<costGems then
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("notEnoughGem"),nil,4)
                        do return end
                    end

                    local function serverBuyBuildingSolt(fn,data)
                        -- if true then
                        if base:checkServerData(data)==true then
                            local function endGuide()
                                if G_getCache("hcgc_task_guid9")=="true" then
                                    hcgcGuide:toNextStep(9, 8, "hcgc_task_guid9")
                                end
                                local state,taskCfg,step = chapterTaskVoApi:getGuideState()
                                if state == "end" then
                                    chapterTaskVoApi:stopCurStep()
                                    G_closeAllCommonDialog()
                                    chapterTaskGuide:toNextStep({index=4,havePanel=true},"chapterTask",curStep,curIdx)
                                end
                            end
                          smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("promptBuyBuildingQueue",{mybuildQueue+1}),nil,4,nil,endGuide)
                          if G_getCache("hcgc_task_guid9")=="true" then
                                hcgcGuide:toNextStep(9, 7, "hcgc_task_guid9")
                            end
                        end

                        if base.autoUpgrade==1 then 
                            print("建造位个数"..buildingSlotVoApi:getFreeSlotNum())
                            if buildingSlotVoApi:getFreeSlotNum()>0 and buildingVoApi:getAutoUpgradeBuilding()==1 and buildingVoApi:getAutoUpgradeExpire()-base.serverTime>0 then 
                                local function callBack( fn,data )
                                    if base:checkServerData(data)==true then 
                                        base.refreshupgrade=true
                                        print("base.refreshupgrade支撑true")
                                    end        
                                end
                                local bvo=buildingVoApi:getNextUpgradeVo()
                                if bvo~=nil then 
                                    print("发送请求")
                                    socketHelper:autoUpgradesyc(bvo.id,bvo.type,callBack)
                                end  
                            end 
                        end
                    end
                    -- serverBuyBuildingSolt()
                    socketHelper:buyBuildingSlot(serverBuyBuildingSolt)
                end
                local pid=tonumber(RemoveFirstChar(playerCfg.buildTroopsItemId))
                local hasNum=bagVoApi:getItemNumId(pid)
                local costNum=0
                local addStr=""
                if hasNum>0 then
                    local propCfg=propCfg["p"..pid]
                    costNum=math.min(math.floor(costGems/propCfg.gemCost), hasNum)
                    local cgems=costNum*propCfg.gemCost
                    costGems=costGems-cgems
                    addStr=getlocal("newUI_speed_lb38", {costNum, getlocal(propCfg.name), costNum*propCfg.gemCost})
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callBack,getlocal("dialog_title_prompt"),getlocal("buyQueueContent",{costGems})..addStr,nil,4)

                if G_getCache("hcgc_task_guid9")=="true" then
                    hcgcGuide:toNextStep(9, 6, "hcgc_task_guid9")
                end
            
            elseif mybuildQueue==maxbuildQueue then
                if G_getCache("hcgc_task_guid9")=="true" then
                    hcgcGuide:stopGuide()
                    G_setCache("hcgc_task_guid9","false")
                end
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("buidQueueMax"),nil,4)
            
            else
                if G_getCache("hcgc_task_guid9")=="true" then
                    hcgcGuide:stopGuide()
                    G_setCache("hcgc_task_guid9","false")
                end
                local needvip=playerCfg.vip4BuildQueueNeed[mybuildQueue+1]
                smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("needVipContent",{needvip}),nil,4)

            
            end

            
            --tankVoApi:getBestTanks()
            --[[
            require "luascript/script/game/scene/gamedialog/warDialog/tankAttackDialog"
            local td=tankAttackDialog:new(2,4)
            local tbArr={getlocal("AEFFighting"),getlocal("dispatchCard"),getlocal("repair")}
            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("AEFFighting"),true,7)
            sceneGame:addChild(dialog,4)
            ]]
        end
    if isPlayEffect==true then
        PlayEffect(audioCfg.mouseClick)
    end


end

--判断是否应该有快捷键
function mainUI:addShortcuts(resetFlag)
    local techPic = "main_ui_queue_tech.png"
    local producePic = "main_ui_queue_ produce.png"
    local buildPic = "main_ui_queue_build.png"
    local buildBuyPic = "main_ui_queue_build_buy.png"
    local iconNumBgPic = "IconBgNum.png"
    local capInSet = CCRect(5, 5, 1, 1)
    local spBg = "Icon_BG.png"
    local spBgOpacity = 0
    local lbSize = 20
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        techPic = "mainUiLeft_tech.png"
        producePic = "mainUiLeft_produce.png"
        buildPic = "mainUiLeft_build.png"
        buildBuyPic = "mainUiLeft_buildBuy.png"
        iconNumBgPic = "mainUiLeft_numBg.png"
        capInSet = CCRect(27,8,1,1)
        spBg = "mainUiLeft_iconBg.png"
        spBgOpacity = 255
        lbSize = 18
    end
    if resetFlag==true then
        self.m_luaSpTab = {}
    end
    local function touchLuaSp(object,name,tag)
        self:touchLuaSp(object,name,tag)
    end
    --判断是否开启某种建筑 加进对应的右侧按钮
    if self.m_luaSp4==nil then
        -- 如果科技已满，则判断开关
        local switch = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_showQuickTech")
        -- 显示
        if tonumber(switch)==2 then
            self.m_luaSp4 = LuaCCSprite:createWithSpriteFrameName(spBg,touchLuaSp)
            self.m_luaSp4:setPosition(self.m_pointLuaSp)
            self.m_luaSp4:setOpacity(spBgOpacity)
            self.m_luaSp4:setTag(104)
            self.myUILayer:addChild(self.m_luaSp4,2)
            self.m_luaSp4:setTouchPriority(-21)
            table.insert(self.m_luaSpTab,self.m_luaSp4)
            
            local sp=CCSprite:createWithSpriteFrameName(techPic)
            local scale = self.m_luaSp4:getContentSize().width/sp:getContentSize().width
            sp:setScale(scale)
            sp:setTag(10)
            sp:setPosition(getCenterPoint(self.m_luaSp4))
            self.m_luaSp4:addChild(sp)
            self.m_luaSpStateTab[1] = -1
        end
    else
        -- 如果科技已满，则判断开关
        local switch = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_showQuickTech")
        -- 显示
        if tonumber(switch)==1 then
            for k,v in pairs(self.m_luaSpTab) do
                if v==self.m_luaSp4 then
                    self.m_luaSp4:removeFromParentAndCleanup(true)
                    table.remove(self.m_luaSpTab,k)
                    self.m_luaSp4 = nil
                    self.m_luaSpStateTab[1] = -1
                end
            end
        else
            -- 显示，需要重新排列，刷新位置
            if resetFlag==true then
                table.insert(self.m_luaSpTab,self.m_luaSp4)
                self.m_luaSpStateTab[1] = -1
            end
        end
    end 

    -- 造船厂快捷键
    if self.m_luaSp5==nil then
        self.m_luaSp5 = LuaCCSprite:createWithSpriteFrameName(spBg,touchLuaSp)
        self.m_luaSp5:setPosition(self.m_pointLuaSp)
        self.m_luaSp5:setOpacity(spBgOpacity)
        self.m_luaSp5:setTag(105)
        self.myUILayer:addChild(self.m_luaSp5,2)
        self.m_luaSp5:setTouchPriority(-21)
        table.insert(self.m_luaSpTab,self.m_luaSp5)
    
        local sp=CCSprite:createWithSpriteFrameName(producePic)
        local scale = self.m_luaSp5:getContentSize().width/sp:getContentSize().width
        sp:setScale(scale)
        sp:setTag(11)
        sp:setPosition(getCenterPoint(self.m_luaSp5))
        self.m_luaSp5:addChild(sp) 
        self.m_luaSpStateTab[2] = -1
    else
        -- 显示，需要重新排列，刷新位置
        if resetFlag==true then
            table.insert(self.m_luaSpTab,self.m_luaSp5)
            self.m_luaSpStateTab[2] = -1
        end
    end

    -- 建筑快捷键
    if self.m_luaSp6==nil then
        local switch = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_showQuickBuild")
        -- 显示
        if tonumber(switch)==2 then
            self.m_luaSp6 = LuaCCSprite:createWithSpriteFrameName(spBg,touchLuaSp)
            self.m_luaSp6:setPosition(self.m_pointLuaSp)
            self.m_luaSp6:setOpacity(spBgOpacity)
            self.m_luaSp6:setTag(106)
            self.myUILayer:addChild(self.m_luaSp6,2)
            self.m_luaSp6:setTouchPriority(-21)
            -- 添加建筑快捷键
            table.insert(self.m_luaSpTab,self.m_luaSp6)

            -- 建筑加速的图标
            local sp = CCSprite:createWithSpriteFrameName(buildPic)
            local scale = self.m_luaSp6:getContentSize().width/sp:getContentSize().width
            sp:setScale(scale)
            sp:setTag(1011)
            sp:setPosition(getCenterPoint(self.m_luaSp6))
            self.m_luaSp6:addChild(sp,1)
            self.m_luaSpStateTab[3] = -1
        end
    else
        local switch = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_showQuickBuild")
        -- 不显示
        if tonumber(switch)==1 then
            for k,v in pairs(self.m_luaSpTab) do
                if v==self.m_luaSp6 then
                    self.m_luaSp6:removeFromParentAndCleanup(true)
                    table.remove(self.m_luaSpTab,k)
                    self.m_luaSp6 = nil
                    self.m_luaSpStateTab[3] = -1
                end
            end
        else
            -- 显示，需要重新排列，刷新位置
            if resetFlag==true then
                table.insert(self.m_luaSpTab,self.m_luaSp6)
                self.m_luaSpStateTab[3] = -1
            end
        end
    end

    -- 添加购买建造位的快捷键
    if self.m_luaSp7==nil then
        -- 当前版本最高vip等级
        local maxVipLevel = playerVoApi:getMaxLvByKey("maxVip")
        maxVipLevel = maxVipLevel==nil and 9 or tonumber(maxVipLevel)
        maxVipLevel = maxVipLevel + 1
        -- 当前拥有建造位是否是最大
        if tonumber(playerVoApi:getBuildingSlotNum())<tonumber(Split(playerCfg.vip4BuildQueue,",")[maxVipLevel]) then
            self.m_luaSp7 = LuaCCSprite:createWithSpriteFrameName(spBg,touchLuaSp)
            self.m_luaSp7:setPosition(self.m_pointLuaSp)
            self.m_luaSp7:setOpacity(spBgOpacity)
            self.m_luaSp7:setTag(107)
            self.myUILayer:addChild(self.m_luaSp7,2)
            self.m_luaSp7:setTouchPriority(-21)
            table.insert(self.m_luaSpTab,self.m_luaSp7)

            -- 购买建造位的图标
            local sp = CCSprite:createWithSpriteFrameName(buildBuyPic)
            local scale = self.m_luaSp7:getContentSize().width/sp:getContentSize().width
            sp:setScale(scale)
            sp:setPosition(getCenterPoint(self.m_luaSp7))
            self.m_luaSp7:addChild(sp,1)
        end
    else
        -- 显示，需要重新排列，刷新位置
        if resetFlag==true then
            table.insert(self.m_luaSpTab,self.m_luaSp7)
        end
    end
    
    if self.m_travelSp==nil then
        -- 战阵事件按钮触发事件(新型三合一界面)
        local function travelHandler(object,name,tag)
            if G_checkClickEnable()==false then
                do return end
            end
            -- 如果战争事件按钮不可见，则直接返回
            if self.m_travelSp:isVisible()==false then
                do return end
            end
            local dlayerNum=3
            require "luascript/script/game/scene/gamedialog/warEvent/warEventDialog"
            local td=warEventDialog:new()
            local dialog=td:init("PanelHeaderPopup.png",CCSizeMake(600,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),dlayerNum,getlocal("fleetEvent"))
            if dialog then
                dialog:setPosition(getCenterPoint(sceneGame))
                sceneGame:addChild(dialog,dlayerNum)
            end
        end
        -- 出征状态快捷键
        self.m_travelSp=LuaCCSprite:createWithSpriteFrameName(spBg,travelHandler)
        self.m_travelSp:setPosition(self.m_pointLuaSp)
        self.m_travelSp:setTag(108)
        self.myUILayer:addChild(self.m_travelSp,2)
        self.m_travelSp:setVisible(false)
        self.m_travelSp:setTouchPriority(-21)
        table.insert(self.m_luaSpTab,self.m_travelSp)
    else
        if resetFlag==true then
            table.insert(self.m_luaSpTab,self.m_travelSp)
        end
    end
    local function touchClick()
    end
    
    -- 刷新科技快捷键
    if self.m_luaSp4~=nil and self.m_luaSp4:getChildByTag(202)==nil then
        local tab4 = technologySlotVoApi:getAllSlotSortBySt()
        local str4=""
        if SizeOfTable(tab4)==0 then
            str4="0".."/".."1"
        else
            local voshop=tab4[1]
            if voshop.et~=nil then
                local time=voshop.et-base.serverTime
                str4=GetTimeStr(time)
            end
        end
        local label4=GetTTFLabel(str4,lbSize)
        label4:setPosition(ccp(self.m_luaSp4:getContentSize().width/2,10))
        label4:setTag(202)
        self.m_luaSp4:addChild(label4,5)
        
        local lbSpBg4 =LuaCCScale9Sprite:createWithSpriteFrameName(iconNumBgPic,capInSet,touchClick)
        lbSpBg4:setContentSize(CCSizeMake(label4:getContentSize().width+12,20))
        lbSpBg4:setPosition(ccp(self.m_luaSp4:getContentSize().width/2,10))
        lbSpBg4:setTag(203)
        self.m_luaSp4:addChild(lbSpBg4,4)
    end
    
    -- 刷新造船厂快捷键
    if self.m_luaSp5~=nil and self.m_luaSp5:getChildByTag(202)==nil then
        local tab5=buildingVoApi:getBuildingVoHaveByBtype(6)
        local num=0
        local tankTab1=tankSlotVoApi:getTankSlotTab(11)
        local tankTab2=tankSlotVoApi:getTankSlotTab(12)
        local tankSVO
        local str5
        if SizeOfTable(tankTab1)>0 and SizeOfTable(tankTab2)>0 then
            if tankTab1[1].et>tankTab2[1].et then
                str5=GetTimeStr(tankTab2[1].et-base.serverTime)
            else
                str5=GetTimeStr(tankTab1[1].et-base.serverTime)
            end
        elseif SizeOfTable(tankTab1)>0 or SizeOfTable(tankTab2)>0 then
            if SizeOfTable(tankTab1)>0 then
                str5=GetTimeStr(tankTab1[1].et-base.serverTime)
            elseif SizeOfTable(tankTab2)>0 then
                str5=GetTimeStr(tankTab2[1].et-base.serverTime)
            end
        else
            -- num=num+1
            str5=num.."/"..SizeOfTable(tab5)
        end
        local label5=GetTTFLabel(str5,lbSize);
        label5:setPosition(ccp(self.m_luaSp5:getContentSize().width/2,10))
        label5:setTag(202)
        self.m_luaSp5:addChild(label5,5)
        
        local lbSpBg5 =LuaCCScale9Sprite:createWithSpriteFrameName(iconNumBgPic,capInSet,touchClick)
        lbSpBg5:setContentSize(CCSizeMake(label5:getContentSize().width+12,20))
        lbSpBg5:setPosition(ccp(self.m_luaSp5:getContentSize().width/2,10))
        lbSpBg5:setTag(203)
        self.m_luaSp5:addChild(lbSpBg5,4)
    end
    
    -- 刷新建筑快捷键
    if self.m_luaSp6~=nil and self.m_luaSp6:getChildByTag(202)==nil then
        local buildingSlotNum=SizeOfTable(buildingSlotVoApi:getAllBuildingSlots())
        local str6;
        if buildingSlotNum<playerVoApi:getBuildingSlotNum() then
            str6=buildingSlotNum.."/"..playerVoApi:getBuildingSlotNum()
        else
            local tab=buildingSlotVoApi:getShortestSlot()
            local bsvo = tab
            local time=bsvo.et-base.serverTime
            str6=GetTimeStr(time)
        end
        local label6=GetTTFLabel(str6,lbSize);
        label6:setPosition(ccp(self.m_luaSp6:getContentSize().width/2,10))
        label6:setTag(202)
        self.m_luaSp6:addChild(label6,5)
        
        local lbSpBg6 =LuaCCScale9Sprite:createWithSpriteFrameName(iconNumBgPic,capInSet,touchClick)
        lbSpBg6:setContentSize(CCSizeMake(label6:getContentSize().width+12,20))
        lbSpBg6:setPosition(ccp(self.m_luaSp6:getContentSize().width/2,10))
        lbSpBg6:setTag(203)
        self.m_luaSp6:addChild(lbSpBg6,4)
    end
    
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        if self.m_luaSp4 and self.m_luaSp4.setCascadeColorEnabled then
            self.m_luaSp4:setCascadeColorEnabled(true)
        end
        if self.m_luaSp5 and self.m_luaSp5.setCascadeColorEnabled then
            self.m_luaSp5:setCascadeColorEnabled(true)
        end
        if self.m_luaSp6 and self.m_luaSp6.setCascadeColorEnabled then
            self.m_luaSp6:setCascadeColorEnabled(true)
        end
        if self.m_luaSp7 and self.m_luaSp7.setCascadeColorEnabled then
            self.m_luaSp7:setCascadeColorEnabled(true)
        end
    end
end

function mainUI:updateShortcuts( ... )
    if self.m_luaSp4 then
        self.m_luaSp4:removeFromParentAndCleanup(true)
        self.m_luaSp4 = nil
    end

    if self.m_luaSp5 then
        self.m_luaSp5:removeFromParentAndCleanup(true)
        self.m_luaSp5 = nil
    end

    if self.m_luaSp6 then
        self.m_luaSp6:removeFromParentAndCleanup(true)
        self.m_luaSp6 = nil
    end

    if self.m_luaSp7 then
        self.m_luaSp7:removeFromParentAndCleanup(true)
        self.m_luaSp7 = nil
    end

    if self.m_travelSp then
        self.m_travelSp:removeFromParentAndCleanup(true)
        self.m_travelSp = nil
    end
    self.m_luaSpTab = {}
    self.m_travelFlag=nil--tick中调用self:showTravelIcon()方法根据该字段重新刷新travelIcon
    self:addShortcuts()
end

function mainUI:pushSmallMenu(tag,object,resetFlag)
    -- 如果当前为世界地图，则不刷新
    if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()~=0 then
        do return end
    end
    if newGuidMgr:isNewGuiding() == true then
        do return end
    end
    PlayEffect(audioCfg.mouseClick)
    if self.m_menuToggleSmall:getSelectedIndex()==1 then
        -- 刷新
        self:addShortcuts(resetFlag)
        -- 移动位置
        for  k,v in pairs(self.m_luaSpTab) do
            v:stopAllActions()
            if v:getTag()==108 then
                if v:isVisible()==true then
                    self:moveDown(v,ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis),self.m_luaTime+0.02*k,true)
                end
            else
                if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                    self:moveDown(v,ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis),self.m_luaTime+0.02*k,true)
                else
                    self:moveDown(v,ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis),self.m_luaTime+0.02*k,true)
                end
            end
        end
    elseif self.m_menuToggleSmall:getSelectedIndex()==0 then
        -- 刷新
        self:addShortcuts(resetFlag)
        -- 移动位置
        for  k,v in pairs(self.m_luaSpTab) do
            v:stopAllActions()
            local pointV = ccp(v:getPositionX(),v:getPositionY())
            if v:getTag()==108 then
                if v:isVisible()==true then
                    self:moveUp(v,pointV,CCPointMake(self.m_pointLuaSp.x,self.m_pointLuaSp.y-(1*self.m_skillHeigh)-(1*self.m_dis)),0.1,0.1,true)
                else
                    v:setPosition(self.m_pointLuaSp)
                end
            else
                if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                    self:moveUp(v,pointV,self.m_pointLuaSp,0.1,0.1,true)
                else
                    self:moveUp(v,pointV,self.m_pointLuaSp,0.1,0.1,true)
                end
            end
        end
    end
end

--刷新快捷键队列
function mainUI:refreshQueue()

    local function refreshIconSp(parentSp,iconPicName,iconTag,noBorder)
        
        local sp=CCSprite:createWithSpriteFrameName(iconPicName)
        local scaleX = parentSp:getContentSize().width/sp:getContentSize().width
        local scaleY = parentSp:getContentSize().height/sp:getContentSize().height
        sp:setScale(scaleX)
        sp:setScale(scaleY)
        sp:setTag(iconTag)
        sp:setPosition(getCenterPoint(parentSp))
        parentSp:addChild(sp)
        return sp
    end

    --lb4刷新 科技
    if self.m_luaSp4~=nil and self.m_luaSp4:getChildByTag(202)~=nil then
        local label4=self.m_luaSp4:getChildByTag(202)
        label4=tolua.cast(label4,"CCLabelTTF")
        local tab4 = technologySlotVoApi:getAllSlotSortBySt()
        local str4
        if tab4~=nil then
            if self.m_luaSpStateTab[1]~=SizeOfTable(tab4) then
                self.m_luaSpStateTab[1] = SizeOfTable(tab4)
                -- 如果科技升级队列为空，则移除图标
                if SizeOfTable(tab4)==0 then
                    
                    if self.m_luaSp4:getChildByTag(11)~=nil then
                        self.m_luaSp4:getChildByTag(11):removeFromParentAndCleanup(true)
                    end
                    str4="0".."/".."1"
                else
                    if self.m_luaSp4:getChildByTag(11)~=nil then
                        self.m_luaSp4:getChildByTag(11):removeFromParentAndCleanup(true)
                    end
                    if self.m_luaSp4:getChildByTag(11)==nil then
                        local sp=refreshIconSp(self.m_luaSp4,techCfg[tonumber(tab4[1].tid)].icon,11)
                        sp:setOpacity(0)
                        local isLeft=tonumber(techCfg[tonumber(tab4[1].tid)].baseType)>200
                        local bw,bh=G_getW(sp),G_getH(sp)
                        G_addSp(sp, ccp(bw*0.5, bh*0.5), isLeft==true and "newUI_mainUI_techBkg_blue.png" or "newUI_mainUI_techBkg_red.png", {anchorCcp=ccp(0.5,0.5), childNum=3, scale=1.55})
                        G_addSp(sp, ccp(bw*0.5, bh*0.5), techCfg[tonumber(tab4[1].tid)].icon, {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.8})
                    end
                    local voshop=tab4[1]
                    local time=voshop.et-base.serverTime
                    str4=GetTimeStr(time)
                end
                label4:setString(str4)
                local sp4=self.m_luaSp4:getChildByTag(203)
                sp4:setContentSize(CCSizeMake(label4:getContentSize().width+12,20))
            else
                -- 只刷新剩余时间
                if SizeOfTable(tab4)~=0 then
                    local voshop=tab4[1]
                    local time=voshop.et-base.serverTime
                    str4=GetTimeStr(time)
                    label4:setString(str4)
                    local sp4=self.m_luaSp4:getChildByTag(203)
                    sp4:setContentSize(CCSizeMake(label4:getContentSize().width+12,20))
                end
            end
        end
    end

    --lb5刷新  造船
    if self.m_luaSp5~=nil and self.m_luaSp5:getChildByTag(202)~=nil then
        local label5=self.m_luaSp5:getChildByTag(202)
        label5=tolua.cast(label5,"CCLabelTTF")

        local tab5=buildingVoApi:getBuildingVoHaveByBtype(6)
        local num=0
        local tankTab1=tankSlotVoApi:getSoltByBid(11)
        local tankTab2=tankSlotVoApi:getSoltByBid(12)
        local tankSVO
        local str5
        if tab5~=nil and tankTab1~=nil and tankTab2~=nil then
            --print("tab5",SizeOfTable(tankTab1),(SizeOfTable(tankTab2)))
            local stateNum = (SizeOfTable(tankTab1)+SizeOfTable(tankTab2))
            -- 判断是否有变化
            if self.m_luaSpStateTab[2]~=stateNum then
                -- 更新数量
                self.m_luaSpStateTab[2] = stateNum
                if SizeOfTable(tankTab1)>0 and SizeOfTable(tankTab2)>0 then
                    if self.m_luaSp5:getChildByTag(11)~=nil then
                        self.m_luaSp5:getChildByTag(11):removeFromParentAndCleanup(true)
                    end
                    if tankSlotVoApi:getProducingSlotByBid(11).et>tankSlotVoApi:getProducingSlotByBid(12).et then
                        if self.m_luaSp5:getChildByTag(11)==nil then
                            refreshIconSp(self.m_luaSp5,tankCfg[tonumber(tankSlotVoApi:getProducingSlotByBid(12).itemId)].icon,11)
                        end
                        str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(12).et-base.serverTime)
                    else
                        if self.m_luaSp5:getChildByTag(11)==nil then
                            refreshIconSp(self.m_luaSp5,tankCfg[tonumber(tankSlotVoApi:getProducingSlotByBid(11).itemId)].icon,11)
                        end
                        str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(11).et-base.serverTime)
                    end
                elseif SizeOfTable(tankTab1)>0 or SizeOfTable(tankTab2)>0 then
                    if self.m_luaSp5:getChildByTag(11)~=nil then
                        self.m_luaSp5:getChildByTag(11):removeFromParentAndCleanup(true)
                    end
                    if SizeOfTable(tankTab1)>0 then
                        if self.m_luaSp5:getChildByTag(11)==nil then
                            refreshIconSp(self.m_luaSp5,tankCfg[tonumber(tankSlotVoApi:getProducingSlotByBid(11).itemId)].icon,11)
                        end
                        str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(11).et-base.serverTime)
                    elseif SizeOfTable(tankTab2)>0 then
                        if self.m_luaSp5:getChildByTag(11)==nil then
                            refreshIconSp(self.m_luaSp5,tankCfg[tonumber(tankSlotVoApi:getProducingSlotByBid(12).itemId)].icon,11)
                        end
                        str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(12).et-base.serverTime)
                    end
                else
                    if self.m_luaSp5:getChildByTag(11)~=nil then
                        self.m_luaSp5:getChildByTag(11):removeFromParentAndCleanup(true)
                    end
                    if self.m_luaSp5:getChildByTag(11)==nil then
                        local picName = "main_ui_queue_ produce.png"
                        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                            picName = "mainUiLeft_produce.png"
                        end
                        refreshIconSp(self.m_luaSp5,picName,11,true)
                    end
                    num=0
                    str5=num.."/"..SizeOfTable(tab5)
                end
                label5:setString(str5)
                local sp5=self.m_luaSp5:getChildByTag(203)
                sp5:setContentSize(CCSizeMake(label5:getContentSize().width+12,20))
            else
                local size1 = SizeOfTable(tankTab1)
                local size2 = SizeOfTable(tankTab2)
                if size1>0 and size2>0 then
                    if tankSlotVoApi:getProducingSlotByBid(11).et>tankSlotVoApi:getProducingSlotByBid(12).et then
                        str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(12).et-base.serverTime)
                    else
                        str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(11).et-base.serverTime)
                    end
                elseif size1>0 then
                    str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(11).et-base.serverTime)
                elseif size2>0 then
                    str5=GetTimeStr(tankSlotVoApi:getProducingSlotByBid(12).et-base.serverTime)
                end
                if str5 then
                    label5:setString(str5)
                    local sp5=self.m_luaSp5:getChildByTag(203)
                    sp5:setContentSize(CCSizeMake(label5:getContentSize().width+12,20))
                end
            end
        end 
    end

    --lb6刷新  建筑
    if self.m_luaSp6~=nil and self.m_luaSp6:getChildByTag(202)~=nil then
        local label6=self.m_luaSp6:getChildByTag(202)
        label6=tolua.cast(label6,"CCLabelTTF")
        local str6
        local tab6 = buildingSlotVoApi:getAllBuildingSlots()
        if tab6~=nil then
            local buildingSlotNum=SizeOfTable(tab6)
            local stateNum = buildingSlotNum
            if self.m_luaSpStateTab[3]~=stateNum then
                self.m_luaSpStateTab[3] = stateNum
                if buildingSlotNum<playerVoApi:getBuildingSlotNum() then
                    if self.m_luaSp6:getChildByTag(1011)~=nil then
                      self.m_luaSp6:getChildByTag(1011):removeFromParentAndCleanup(true)
                    end
                    if self.m_luaSp6:getChildByTag(1011)==nil then
                        local picName = "main_ui_queue_build.png"
                        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                            picName = "mainUiLeft_build.png"
                        end
                        refreshIconSp(self.m_luaSp6,picName,1011,true)
                    end
                    str6=buildingSlotNum.."/"..playerVoApi:getBuildingSlotNum()
                else
                    local tab=buildingSlotVoApi:getShortestSlot()
                    local bsvo = tab
                    local time=bsvo.et-base.serverTime
                    if time<0 then
                        time=0
                    end
                    local buildingvo = buildingVoApi:getBuildiingVoByBId(bsvo.bid)

                    if self.m_luaSp6:getChildByTag(1011)~=nil then
                        self.m_luaSp6:getChildByTag(1011):removeFromParentAndCleanup(true)
                    end
                    if self.m_luaSp6:getChildByTag(1011)==nil then
                        if buildingvo.type and buildingCfg[buildingvo.type] and buildingCfg[buildingvo.type].icon then
                            refreshIconSp(self.m_luaSp6,buildingCfg[buildingvo.type].icon,1011)
                        end
                    end
                    str6=GetTimeStr(time)
                end
                label6:setString(str6);
                local sp6=self.m_luaSp6:getChildByTag(203)
                sp6:setContentSize(CCSizeMake(label6:getContentSize().width+12,20))
            else
                if stateNum==playerVoApi:getBuildingSlotNum() then
                    local tab=buildingSlotVoApi:getShortestSlot()
                    local bsvo = tab
                    local time=bsvo.et-base.serverTime
                    if time<0 then
                        time=0
                    end
                    str6=GetTimeStr(time)
                    label6:setString(str6);
                    local sp6=self.m_luaSp6:getChildByTag(203)
                    sp6:setContentSize(CCSizeMake(label6:getContentSize().width+12,20))
                end
            end
        end
    end
    
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        if self.m_luaSp4 and self.m_luaSp4.setCascadeColorEnabled then
            self.m_luaSp4:setCascadeColorEnabled(true)
        end
        if self.m_luaSp5 and self.m_luaSp5.setCascadeColorEnabled then
            self.m_luaSp5:setCascadeColorEnabled(true)
        end
        if self.m_luaSp6 and self.m_luaSp6.setCascadeColorEnabled then
            self.m_luaSp6:setCascadeColorEnabled(true)
        end
        if self.m_luaSp7 and self.m_luaSp7.setCascadeColorEnabled then
            self.m_luaSp7:setCascadeColorEnabled(true)
        end
    end
end

function mainUI:moveDown(node,point,time,showAllChild)
    local moveTo1
    local moveTo2=CCMoveTo:create(0.3, point);
    local acArr=CCArray:create()
    if showAllChild == true then
        acArr:addObject(CCFadeIn:create(0.1))
        local function showChild( ... )
            local numBg = tolua.cast(node:getChildByTag(203),"LuaCCScale9Sprite")
            if numBg then
                numBg:setVisible(true)
            end
            node:setVisible(true)
        end
        acArr:addObject(CCCallFuncN:create(showChild))
        moveTo1=CCMoveTo:create(time-0.1, ccp(point.x,point.y-20))
    else
        moveTo1=CCMoveTo:create(time, ccp(point.x,point.y-20))
    end
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    local seq=CCSequence:create(acArr);
    node:runAction(seq);
end

function mainUI:moveUp(node,point1,point2,time1,time2,hideAllChild)
    local moveTo1=CCMoveTo:create(time1, ccp(point1.x,point1.y-5));
    local moveTo2=CCMoveTo:create(time2, point2);
    local acArr=CCArray:create()
    acArr:addObject(moveTo1)
    if hideAllChild then
        local function hideChild( ... )
            local numBg = tolua.cast(node:getChildByTag(203),"LuaCCScale9Sprite")
            if numBg then
                numBg:setVisible(false)
            end
            node:setVisible(false)
        end
        acArr:addObject(CCSpawn:createWithTwoActions(moveTo2,CCFadeOut:create(time2)))
        acArr:addObject(CCCallFuncN:create(hideChild))
    else
        acArr:addObject(moveTo2) 
    end
    local seq=CCSequence:create(acArr);
    node:runAction(seq);
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function mainUI:eventHandler(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        local cNum=SizeOfTable(self.btnList)
        return cNum
   elseif fn=="tableCellSizeForIndex" then
       local tmpSize = CCSizeMake(self.funcBtnCellSize.width,self.funcBtnCellSize.height)
              return  tmpSize
   elseif fn=="tableCellAtIndex" then
       local cell=CCTableViewCell:new()
       cell:autorelease()

       local function touch1(tag,object)

            if self.tv:getIsScrolled()==false then
                if newGuidMgr:checkIfForBidClickMainBtns(tag)==true then
                      do
                          return
                      end
                end
    
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                end
                PlayEffect(audioCfg.mouseClick)
                self.mainUIBTNTb[self.btnList[idx+1]].callback()


            end

        end
        local select31;
        local select32;
        local menuItem3;
        local titleLb;
        
        local iconWidth = 30
        local iconHeight = 30
        local newsNumLabel
        
        local function touchClick()
        end
        local newsIcon
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            newsNumLabel = GetTTFLabel("0",20)
            newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("mainUiBottom_numTipBg.png",CCRect(11, 10, 1, 1),touchClick)
            iconWidth = 22
            iconHeight = 22
            if newsNumLabel:getContentSize().width+2>iconWidth then
                iconWidth=newsNumLabel:getContentSize().width+2
            end
        else
            newsNumLabel = GetTTFLabel("0",25)
            newsIcon =LuaCCScale9Sprite:createWithSpriteFrameName("NumBg.png",CCRect(17, 17, 1, 1),touchClick)
            iconWidth = 30
            iconHeight = 30
            if newsNumLabel:getContentSize().width+10>iconWidth then
                iconWidth=newsNumLabel:getContentSize().width+10
            end
        end
        newsIcon:setContentSize(CCSizeMake(iconWidth,iconHeight))
        newsIcon:ignoreAnchorPointForPosition(false)
        newsIcon:setAnchorPoint(CCPointMake(1,0))
        newsIcon:addChild(newsNumLabel,1)
        newsIcon:setVisible(false)
        newsNumLabel:setTag(10)
        newsNumLabel:setPosition(ccp(iconWidth/2,iconHeight/2))
        newsNumLabel:setColor(G_ColorWhite)
        -- 按钮右上角提示图标修改设计，将数字隐藏，只显示小红点，表示有新数据即可 By:刘蓬勃 2015年4月2日 
        newsNumLabel:setVisible(true)
        local btnName1 = self.mainUIBTNTb[self.btnList[idx+1]].bName1
        local btnName2 = self.mainUIBTNTb[self.btnList[idx+1]].bName2
        local btnLbStr = self.mainUIBTNTb[self.btnList[idx+1]].btnLb

        select31 = CCSprite:createWithSpriteFrameName(btnName1);
        select32 = CCSprite:createWithSpriteFrameName(btnName2);
        select32:setScale(0.9)
        select32:setPosition(select32:getContentSize().width*0.05,select32:getContentSize().height*0.05)
        
        local titleSize=G_t5
        if G_getCurChoseLanguage()=="ru" then
            titleSize=G_t5
        end
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            titleSize = 18
        end
        if(G_getCurChoseLanguage()=="en" and string.len(getlocal(btnLbStr))>8)then
            titleSize = 16
        end
        titleLb=GetTTFLabel(getlocal(btnLbStr),titleSize); 
        titleLb:setColor(G_ColorWhite)

        menuItem3 = CCMenuItemSprite:create(select31,select32);
        menuItem3:setAnchorPoint(ccp(0.5,0.5));
        -- menuItem3:setPosition(ccp(0,0))
        -- 设置提示小红点的位置
        newsIcon:setPosition(ccp(menuItem3:getContentSize().width+8,menuItem3:getContentSize().height*0.6-4))
        
        titleLb:setPosition(ccp(menuItem3:getContentSize().width/2,-3))
        -- 设置MainUI下方功能按钮的label颜色
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            -- titleLb:setColor(G_subTabTitleColorSelected)
            titleLb:setAnchorPoint(ccp(0.5,0.5))
            titleLb:setPositionY(-4)
            newsIcon:setPositionX(menuItem3:getContentSize().width)
        end
        menuItem3:addChild(titleLb,6)
        menuItem3:addChild(newsIcon,6)
        menuItem3:setTag(idx+11)

        for k,v in pairs(self.btnTipsList) do
            if v==self.btnList[idx+1] then
                self.m_newsNumTab[self.btnList[idx+1]]=newsIcon
            end
        end
        local index=idx+1
        self.m_functionBtnTb[self.btnList[idx+1]]=menuItem3

        menuItem3:setAnchorPoint(ccp(0.5,0.5))
        menuItem3:setPosition(self.funcBtnCellSize.width/2,self.funcBtnCellSize.height/2-2)

        local menu3=CCMenu:createWithItem(menuItem3);
        menu3:setPosition(0,0)
        menuItem3:registerScriptTapHandler(touch1)
        menu3:setTouchPriority(-22);
        cell:addChild(menu3,6)

        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            local lineSp = CCSprite:createWithSpriteFrameName("ui22_line.png")
            lineSp:setAnchorPoint(ccp(1,0.5))
            lineSp:setPosition(self.funcBtnCellSize.width, self.funcBtnCellSize.height/3)
            cell:addChild(lineSp,6)
        end
    
       return cell
   elseif fn=="ccTouchBegan" then
        self.isMoved=false
   elseif fn=="ccTouchMoved" then
        self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   elseif fn=="ccScrollEnable" then
        if newGuidMgr:isNewGuiding()==true then
            return 0
        elseif littleHelperGuide and littleHelperGuide:isNewGuiding()==true then
          return 0
        else
            return 1
        end
   end
end

function mainUI:setNewsNum(num,newsIcon)
    -- 不修改数量label
    local strLb=newsIcon:getChildByTag(10)
    strLb=tolua.cast(strLb,"CCLabelTTF")
    strLb:setString(num)
      local width=newsIcon:getContentSize().width
    local height=newsIcon:getContentSize().height
    if strLb:getContentSize().width+10>width then
            width=strLb:getContentSize().width+10
    end
    --不改变形状
    newsIcon:setContentSize(CCSizeMake(width,height))
    strLb:setPosition(getCenterPoint(newsIcon))
    newsIcon:setVisible(true)
end

-- 刷新按钮上面的小红点
function mainUI:refreshButtonTips()
    local num=0
    if self and self.m_newsNumTab then
      for k,v in pairs(self.m_newsNumTab) do
        -- 每次都需要将num重置为0 dandan_update
        num = 0
        if k=="b5" then
          -- 道具按钮
          local propInBagNum = bagVoApi:getAllItemNum()
          local propLocalNum = bagVoApi:getLocalPropNumAll()
          local has = propInBagNum - propLocalNum
          if has>0 then
            num = has -- 表示新增的物品
          end
        elseif k=="b6" then
          -- 邮件按钮
          num=emailVoApi:getHasUnread()
        elseif k=="b3" then
          -- 任务按钮
          num=taskVoApi:hadCompletedTask()
        elseif k=="b2" then
          -- 舰队按钮
          num=SizeOfTable(tankVoApi:getRepairTanks())+SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots())
        end
        if num>0 then
            v:setVisible(true)
            self:setNewsNum(num,v)
        elseif v:isVisible()==true then
            v:setVisible(false)
        end
      end
    end
    

end

-- 新手引导接受后，玩家等级达到6级以前，任务按钮一直显示动画
function mainUI:updateTaskFlicker()
  if newGuidMgr:isNewGuiding()==true then
    do return end
  end
  if playerVoApi:getPlayerLevel() > 5 then
    if self ~= nil and self.taskFlicker ~= nil then
      self.taskFlicker:removeFromParentAndCleanup(true)
      self.taskFlicker = nil
    end
    do return end
  end

  local menuItem=self.m_functionBtnTb["b3"]
  if self ~= nil and self.taskFlicker == nil and menuItem ~= nil then
    self.taskFlicker = G_addFlicker(menuItem,2,2)
  end
end

function mainUI:updateTaskLeader()
  if newGuidMgr:isNewGuiding() == true or otherGuideMgr.isGuiding == true or playerVoApi:getPlayerLevel() >6 or guidMgrForTip.noShowDialog == true then
    if guidMgrForTip.isShow == true then
        guidMgrForTip:clear(false)
    end
    do
      return
    end
  end

  local dataKey="updateTaskLeader"..tostring(playerVoApi:getUid())
  local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
  local num
  if(localData~=nil and localData~="")then
      num=tonumber(localData)
  else
      num=0
  end
  if num>2 then
    do return end
  end

  local hasDialog = true
  if (base.allShowedCommonDialog==0 and base.allShowedSmallDialog==0 and SizeOfTable(G_SmallDialogDialogTb)==0) then
      hasDialog = false
  end
  if hasDialog and guidMgrForTip.isShow == true then
     guidMgrForTip:clear(false)
  elseif num<=2 and hasDialog == false and guidMgrForTip.isShow ~= true and guidMgrForTip.lastClickTaskBtnTime ~= nil and (base.serverTime - guidMgrForTip.lastClickTaskBtnTime > 90) then
       CCUserDefault:sharedUserDefault():setStringForKey("updateTaskLeader"..tostring(playerVoApi:getUid()),tostring(num+1))
       mainUI:reloadTv()
       guidMgrForTip:showGuid()
  end
end

function mainUI:showDeviTime()
    local function showTip()
        if self.tipBkg and self.tipBkg:isVisible()==true then
            do return end
        end
        -- self.deviceTimeLb:stopAllActions()
        local function closeFun()
            if self.tipBkg then
                self.tipBkg:setVisible(false)
            end
        end
        if self.tipBkg==nil then
            local tipBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
            tipBkg:setContentSize(CCSizeMake(100,30))
            tipBkg:setAnchorPoint(ccp(1,0))
            tipBkg:setPosition(ccp(G_VisibleSizeWidth-5,250+45))
            tipBkg:setTouchPriority(-23)
            self.myUILayer:addChild(tipBkg,3)
            self.tipBkg=tipBkg

            local tipLb = GetTTFLabel(getlocal("mainUI_showDeviTime"),24)
            tipBkg:setContentSize(CCSizeMake(tipLb:getContentSize().width+10,30))
            tipLb:setAnchorPoint(ccp(0.5,0.5))
            tipLb:setPosition(ccp(tipBkg:getContentSize().width*0.5,tipBkg:getContentSize().height*0.5))
            tipBkg:addChild(tipLb)
        else
            self.tipBkg:setVisible(true)
        end

        --显示一个说明文字，两秒后消失
        local delayTime = CCDelayTime:create(2)
        local callBack1 = CCCallFunc:create(closeFun)
        local acArr = CCArray:create()
        acArr:addObject(delayTime)
        acArr:addObject(callBack1)
        local seq = CCSequence:create(acArr)
        self.deviceTimeLb:runAction(seq)
    end
    --显示设备时间
    local deviceTimeBkg = LuaCCSprite:createWithSpriteFrameName("mainUI_ptime_bkg.png",showTip)
    deviceTimeBkg:setAnchorPoint(ccp(1,0))
    deviceTimeBkg:setPosition(ccp(G_VisibleSizeWidth-5,195+45))
    deviceTimeBkg:setTouchPriority(-22)
    self.myUILayer:addChild(deviceTimeBkg,3)
    self.deviceTimeBkg=deviceTimeBkg

    local deviceTimeLb = GetTTFLabel("00:00",24)
    deviceTimeLb:setAnchorPoint(ccp(1,0.5))
    deviceTimeLb:setPosition(ccp(deviceTimeBkg:getContentSize().width-5,deviceTimeBkg:getContentSize().height*0.5))
    deviceTimeBkg:addChild(deviceTimeLb)
    self.deviceTimeLb=deviceTimeLb
end

-- base有逻辑处理，mainui隐藏的时候tick不处理，加个tick2，在隐藏的时候也处理
function mainUI:tick2()
    if acHbyVoApi then
        self:showHbyBtn()
    end
end

function mainUI:tick()
    if self.mySpriteWorld == nil or self.mySpriteMain == nil or self.mySpriteDown == nil then
        do return end
    end

    if newGuidMgr:isNewGuiding()==false and TDGuideMgr.isGuiding~=true and G_checkShowRebind() == true and G_checkHasRebind() == false and G_checkAutoPromptTimes() == true and self.naNewRebindSD == nil then
        self.naNewRebindSD = G_showRebindAccountSD(4)
    end
    
    --军团分享
    if base.recruit>0 and acRecruitVoApi then
        local vo=acRecruitVoApi:getAcVo()
        if vo and base.isShowRecruit==false and playerVoApi:getPlayerLevel()>3
            and base.recruitData.refuse and base.recruitData.refuse<3 
            and base.recruitData.agree and base.recruitData.agree==0 then

            base.isShowRecruit=true

            local function bindFun(isBind)
                local function getRewardCallback(fn, serverdata)
                    local ret, sData = base:checkServerData(serverdata)
                    if ret == true then
                        local acVo = dailyActivityVoApi:getActivityVo("recruit")
                        acVo:updateSpecialData(sData.data.recruit)

                        if isBind==1 then
                            base.recruitData.agree=1
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_movgazh1_tab2_lb1"),30)
                        else
                            base.recruitData.refuse=base.recruitData.refuse+1
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_recruit_lb9",{3-base.recruitData.refuse}),30)
                        end
                    end
                end
                socketHelper:recruit_agree(isBind, getRewardCallback)
            end

            local function cancelFun()
                bindFun(0)
            end

            local function onConfirm()
                local function onConfirm2()
                    bindFun(1)
                end
                local tipsStr=getlocal("ac_recruit_lb8",{base.recruitData.nickname, base.curZoneID})
                if tostring(base.recruitData.zid)==tostring(base.curZoneID) then
                    tipsStr=getlocal("ac_recruit_lb7",{base.recruitData.nickname, base.curZoneID})
                end
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm2,getlocal("dialog_title_prompt"),tipsStr,nil,3,nil,nil,cancelFun,getlocal("confirm"))
            end
            --print(base.recruitData.nickname,"ttt.t...t.t.t.t.t.t..t")
            --G_dayin(base.recruitData)
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("ac_recruit_lb6",{base.recruitData.nickname}),nil,3,nil,nil,cancelFun,getlocal("confirm"))
        end
    end
    -- 世界争霸 淘汰赛未设置部队
    -- 查看状态，弹面板提示玩家设置淘汰赛部队
    if worldWarVoApi:getSecondTroopsFlag()==0 and worldWarVoApi:checkNeedSetTroops()==true then
        local function onConfirm( ... )
            -- 显示世界争霸设置部队的面板
            worldWarVoApi:showMainDialog(3)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),onConfirm,getlocal("dialog_title_prompt"),getlocal("world_war_troops_prompt"),nil,3,nil,nil,nil,getlocal("activity_heartOfIron_goto"))
    end

    -- self:updateSqhx()

    if self.acSqhxBuffDialog and self.acSqhxBuffDialog.tick then
        self.acSqhxBuffDialog:tick()
    end

    self:checkStartTipsPanel()

    local domainWarStartFlag = allianceDomainVoApi:checkIsDomainWarStart()
    -- 是否显示海域争夺战敌军来袭
    if domainWarStartFlag==true and allianceDomainVoApi:getEnemyShowFlag()==true then
        self:showAllianceDomainEnemyBtn()
    else
        self:showAllianceDomainEnemyBtn(true)
    end
    -- 是否显示海域争夺战参战名单快速入口
    if domainWarStartFlag==true then
        if self.domainWarBattleListItem then
            self.domainWarBattleListItem:setEnabled(true)
            self.domainWarBattleListItem:setVisible(true)
            if self.invaderLayer then
                self.invaderLayer:setPosition(ccp(self.invaderLayer:getPositionX(),self.domainWarBattleListItem:getPositionY()-5-self.domainWarBattleListItem:getContentSize().height))
            end
        end
    else
        if self.domainWarBattleListItem then
            self.domainWarBattleListItem:setEnabled(false)
            self.domainWarBattleListItem:setVisible(false)
            if self.invaderLayer then
                self.invaderLayer:setPosition(ccp(self.invaderLayer:getPositionX(),self.domainWarBattleListItem:getPositionY()))
            end
        end
    end

    -- 佣兵挑战入口展示
    local ybtzIsOpen = ybtzVoApi:isOpen()
    if self.ybtzNode == nil and ybtzIsOpen == true then
        self:refreshYbtzNode()
    else
        if ybtzIsOpen == false and G_isNull(self.ybtzNode) == false then
            self.ybtzNode:removeFromParentAndCleanup(true)
            self.ybtzNode = nil
        end
    end
    
    -- 将领中心有未领奖励
    if base.rewardcenter==1 then
        self:showRewardCenterBtn()
    end

    -- if acHbyVoApi then
    --     self:showHbyBtn()
    -- end

    if towerMissionVoApi:checkOpen() == true then
        base.chapterTask = 0 -- 潜艇巡逻与章节任务互斥
        self:showTowerMissionBtn()
    elseif hcgcVoApi:isOpen()==true then
        self:showHCBtn()
    elseif base.chapterTask == 1 then
        self:showChapterTaskBtn()
    end

    --潜艇巡逻的引导任务
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and chapterTaskVoApi:getCurIdx() == "towerMissionDialog" and step and step == 3 then
        chapterTaskVoApi:setCurIdx("towerMissionDialog")
        chapterTaskGuide:toNextStep({index=1},bid,4,curIdx)
    end

    -- 每秒检查行军队列缩略面板
    self:checkFleetSlotChange()

    self:updateTaskLeader()--更新任务按钮的指引
    -- self:updateTaskFlicker()
    self:refreshQueue()
    self:refreshButtonTips()
    --self:refreshBuffIcon()  废弃，使用旧代码
    self:refreshBuffState()
    self.m_showFriendTime=self.m_showFriendTime+1

    -- 刷新火焰岛入口图标（世界地图）
    -- self:refreshFireLandBtn()

    -- 每秒检查是否有敌军来袭
    self:checkEnemyComming()

    --战损补给
    self:showfightCompensateSDBtn()

    -- 刷新每日福利图标
    -- self:switchFFAcIcon()

    if string.find(playerVoApi:getPlayerName(),"@")~=nil and self.addChangename==true and newGuidMgr:isNewGuiding()==false then
        self.addChangename=false
        require "luascript/script/game/scene/gamedialog/mergerServersChangeNameDialog"
    mergerServersChangeNameDialog:create(5,getlocal("player_changeName"),getlocal("alliance_changeContent",{getlocal("player_playerName"),getlocal("player_playerName"),getlocal("player_playerName")}),1)
    end
    --弹出评价面板
    if platCfg.platEvaluate[G_curPlatName()]~=nil and base.isEvaluateOnOff==1 and self.isShowEvaluate==false and base.isUserEvaluate~=1 and newGuidMgr:isNewGuiding()==false then
      if (G_curPlatName()=="9007002" and G_Version<3) then
          
      else
      --阿拉伯的弹法和其他平台规则不同, 每过10级试一次
        if(G_curPlatName()=="9013001" or G_curPlatName()=="9013002")then
            if(playerVoApi:getPlayerLevel()%platCfg.platEvaluate[G_curPlatName()] == 0)then
                local localData=CCUserDefault:sharedUserDefault():getIntegerForKey("evaluate_version"..playerVoApi:getUid())
                if(localData==0 or localData==nil or localData<=playerVoApi:getPlayerLevel())then
                    popDialog:createEvaluate(sceneGame,30,getlocal("evaluateGift"))
                    CCUserDefault:sharedUserDefault():setIntegerForKey("evaluate_version"..playerVoApi:getUid(),playerVoApi:getPlayerLevel()+platCfg.platEvaluate[G_curPlatName()])
                end                
            end
        elseif playerVoApi:getPlayerLevel()>=platCfg.platEvaluate[G_curPlatName()] then
            popDialog:createEvaluate(sceneGame,30,getlocal("evaluateGift"))
            self.isShowEvaluate=true
        end
      end
    end
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        --4周年ui不显示军衔
    elseif self.m_rankMainUI~=playerVoApi:getRank() and self.mySpriteLeft then
        local rankSp=self.mySpriteLeft:getChildByTag(50)
        if rankSp then
            rankSp:removeFromParentAndCleanup(true)
        end
        self.m_rankMainUI=playerVoApi:getRank();
        local rankStr=playerVoApi:getRankIconName()
        local rankSP = CCSprite:createWithSpriteFrameName(rankStr);
        rankSP:setAnchorPoint(ccp(1,0));
        rankSP:setPosition(ccp(self.mySpriteLeft:getContentSize().width-12,46));
        rankSP:setScale(0.4)
        rankSP:setTag(50)
        self.mySpriteLeft:addChild(rankSP,6);

    end
    --self.nameLb:setString(playerVoApi:getPlayerName())
    self.m_labelMoney:setString(FormatNumber(playerVoApi:getGems()))
    if self.m_labelMoneyBottom and self.m_labelMoneyBottom.setString then
        self.m_labelMoneyBottom:setString(FormatNumber(playerVoApi:getGems()))
    end
    if self.m_labelMoney1 then
        if base.switchBoom==1 then
            if self.needRefreshBoomInfo==true then
                self.needRefreshBoomInfo = false
                -- 更新繁荣度label
                self.m_labelMoney1:setString(FormatNumber(boomVoApi:getCurBoom()))
                -- 更新繁荣度label颜色
                if boomVoApi:getCurBoom()>boomVoApi:getMaxBoom() then
                    self.m_labelMoney1:setColor(G_ColorYellowPro2)
                else
                    self.m_labelMoney1:setColor(G_ColorWhite)
                end
                -- 更新 繁荣度 进度条
                local boomTimerSprite = self.mySpriteRight:getChildByTag(9);
                boomTimerSprite=tolua.cast(boomTimerSprite,"CCProgressTimer")
                if boomTimerSprite then
                    local per = boomVoApi:getBoomPercent()*100
                    boomTimerSprite:setPercentage(per)
                end
            end
        else
            -- 更新钻石
            self.m_labelMoney1:setString(FormatNumber(playerVoApi:getGems()))
        end
    end
    self.m_labelGold:setString(FormatNumber(playerVoApi:getGold()))
    self.m_labelR1:setString(FormatNumber(playerVoApi:getR1()))
    self.m_labelR2:setString(FormatNumber(playerVoApi:getR2()))
    self.m_labelR3:setString(FormatNumber(playerVoApi:getR3()))
    self.m_labelR4:setString(FormatNumber(playerVoApi:getR4()))
    if base.newMainUi==1 or (base.worldCupSwitch == 1 and base.worldCupVersion == 4) then
        self.m_labelLevel:setString(playerVoApi:getPlayerLevel())
    else
        self.m_labelLevel:setString(getlocal("fightLevel",{playerVoApi:getPlayerLevel()}))
    end
    --金矿系统采集资源量刷新
    if base.wl==1 and base.goldmine==1 then
      --检测异星科技资源隔天刷新
      alienTechVoApi:checkUpdateDailyRes()
      --检测金币资源隔天刷新
      goldMineVoApi:checkUpdateDailyGems()
      if goldMineVoApi:getRefreshGemsFlag()==true or alienTechVoApi:getResDailyFlag()==0 or armyUniformTechVoApi:getResDailyFlag()==0 then
      --   for k,v in pairs(self.gatherResLbTb) do
      --     if v.resLb and v.type and v.key then
      --       local cur,max=goldMineVoApi:getGatherRes(v.type,v.key)
      --       if cur and max then
      --         v.resLb:setString(FormatNumber(cur))
      --         if tonumber(cur)==tonumber(max) then
      --           v.resLb:setColor(G_ColorRed)
      --         else
      --           v.resLb:setColor(G_ColorWhite)
      --         end
      --       end
      --     end
      --   end
        if goldMineVoApi:getRefreshGemsFlag()==true then
            goldMineVoApi:setRefreshGemsFlag(false)
        end
        if alienTechVoApi:getResDailyFlag()==0 then
            alienTechVoApi:setResDailyFlag(1)
        end
        if armyUniformTechVoApi:getResDailyFlag()==0 then
            armyUniformTechVoApi:setResDailyFlag(1)
        end
      end
    end
    if self.needRefreshPlayerInfo==true then
            self.needRefreshPlayerInfo=false

            local timerSprite = self.mySpriteLeft:getChildByTag(10);
            timerSprite=tolua.cast(timerSprite,"CCProgressTimer")
            if timerSprite then
                timerSprite:setPercentage(playerVoApi:getEnergyPercent()*100);
                local timerLabel = tolua.cast(timerSprite:getChildByTag(10201),"CCLabelTTF")
                if timerLabel then
                    timerLabel:setString(playerVoApi:getEnergy().."/"..G_playerEnergyMax)
                end
            end
            
            local expTimerSprite = self.mySpriteLeft:getChildByTag(11);
            expTimerSprite=tolua.cast(expTimerSprite,"CCProgressTimer")
            if expTimerSprite then
                expTimerSprite:setPercentage(playerVoApi:getLvPercent());
            end
            
            -- self.m_labelMoney:setString(FormatNumber(playerVoApi:getGems()))
            -- self.m_labelGold:setString(FormatNumber(playerVoApi:getGold()))
            -- self.m_labelR1:setString(FormatNumber(playerVoApi:getR1()))
            -- self.m_labelR2:setString(FormatNumber(playerVoApi:getR2()))
            -- self.m_labelR3:setString(FormatNumber(playerVoApi:getR3()))
            -- self.m_labelR4:setString(FormatNumber(playerVoApi:getR4()))
            -- self.m_labelLevel:setString(getlocal("fightLevel",{playerVoApi:getPlayerLevel()}))
            -- 判断仓库保护量是否加倍
            local protectDouble = 1
            if base.vipPrivilegeSwitch.vps==1 then
                local vipRelatedCfg=playerCfg.vipRelatedCfg or {}
                local protectResources=vipRelatedCfg.protectResources or {}
                if protectResources and protectResources[1] and protectResources[2] then
                    local needVipLevel=protectResources[1]
                    local num=protectResources[2]
                    local vipLevel=playerVoApi:getVipLevel()
                    if vipLevel>=needVipLevel then
                        protectDouble=num
                    end
                end
            end

            -- 实时更新资源进度条
            local r5TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(10),"CCProgressTimer")
            local r1TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(11),"CCProgressTimer")
            local r2TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(12),"CCProgressTimer")
            local r3TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(13),"CCProgressTimer")
            local r4TimerSprite = tolua.cast(self.mySpriteRight:getChildByTag(14),"CCProgressTimer")

            -- 仓库资源保护量加倍
            local protectResource =buildingVoApi:getProtectResource()*protectDouble
            local bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(1)
            if playerVoApi:getR1()>=bcapacity then
                self.m_labelR1:setColor(G_ColorRed2)
                -- if self.r1BarPic and self.r1BarPic == 1 then
                --     r1TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
                --     self.r1BarPic = 2
                -- end
            else
                -- if self.r1BarPic and self.r1BarPic == 2 then
                --     r1TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar2.png"))
                --     self.r1BarPic = 1
                -- end
                if playerVoApi:getR1()>protectResource then
                    self.m_labelR1:setColor(G_ColorYellowPro2)
                else
                    self.m_labelR1:setColor(G_ColorWhite)
                end
            end
            bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(2)
            if playerVoApi:getR2()>=bcapacity then
                self.m_labelR2:setColor(G_ColorRed2)
                -- if self.r2BarPic and self.r2BarPic == 1 then
                --     r2TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
                --     self.r2BarPic = 2
                -- end
            else
                -- if self.r2BarPic and self.r2BarPic == 2 then
                --     r2TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar2.png"))
                --     self.r2BarPic = 1
                -- end
                if playerVoApi:getR2()>protectResource then
                    self.m_labelR2:setColor(G_ColorYellowPro2)
                else
                    self.m_labelR2:setColor(G_ColorWhite)
                end
            end
            bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(3)
            if playerVoApi:getR3()>=bcapacity then
                self.m_labelR3:setColor(G_ColorRed2)
                -- if self.r3BarPic and self.r3BarPic == 1 then
                --     r3TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
                --     self.r3BarPic = 2
                -- end
            else
                -- if self.r3BarPic and self.r3BarPic == 2 then
                --     r3TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar2.png"))
                --     self.r3BarPic = 1
                -- end
                if playerVoApi:getR3()>protectResource then
                    self.m_labelR3:setColor(G_ColorYellowPro2)
                else
                    self.m_labelR3:setColor(G_ColorWhite)
                end
            end

            bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(4)
            if playerVoApi:getR4()>=bcapacity then
                self.m_labelR4:setColor(G_ColorRed2)
                -- if self.r4BarPic and self.r4BarPic == 1 then
                --     r4TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
                --     self.r4BarPic = 2
                -- end
            else
                -- if self.r4BarPic and self.r4BarPic == 2 then
                --     r4TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar2.png"))
                --     self.r4BarPic = 1
                -- end
                if playerVoApi:getR4()>protectResource then
                    self.m_labelR4:setColor(G_ColorYellowPro2)
                else
                    self.m_labelR4:setColor(G_ColorWhite)
                end
            end

            bspeed,bcapacity = buildingVoApi:getTotalProduceSpeedAndCapacityByBType(5)
            if playerVoApi:getGold()>=bcapacity then
                self.m_labelGold:setColor(G_ColorRed2)
                -- if self.goldBarPic and self.goldBarPic == 1 then
                --     r5TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar3.png"))
                --     self.goldBarPic = 2
                -- end
            else
                -- if self.goldBarPic and self.goldBarPic == 2 then
                --     r5TimerSprite:setSprite(CCSprite:createWithSpriteFrameName("mainUiTop_resourceBar2.png"))
                --     self.goldBarPic = 1
                -- end
                if playerVoApi:getGold()>protectResource then
                    self.m_labelGold:setColor(G_ColorYellowPro2)
                else
                    self.m_labelGold:setColor(G_ColorWhite)
                end
            end

            local r1P,r2P,r3P,r4P,rGP = buildingVoApi:getResourcePercent();
            r1TimerSprite:setPercentage(r1P);
            r2TimerSprite:setPercentage(r2P);
            r3TimerSprite:setPercentage(r3P);
            r4TimerSprite:setPercentage(r4P);
            r5TimerSprite:setPercentage(rGP);            
    end
    
    if self.m_flagTab == nil then
      self.m_flagTab = {}
    end
    

      --刷新幸运抽奖图标 迁移
      -- local hasReward=dailyVoApi:isFree()
    -- if dailyVoApi then
    --     -- 可以抽奖的时候判断是否已经有动画
    --     if dailyVoApi:isFree() or dailyVoApi:getLuckyCoins()>0 then
    --         if self.m_flagTab.dailyHasReward==false then 
    --             self:switchDailyIcon()
    --             self.m_flagTab.dailyHasReward=true
    --         end
    --     elseif self.m_flagTab.dailyHasReward==true then
    --         --不可抽奖的时候移除掉动画
    --         self:switchDailyIcon()
    --         self.m_flagTab.dailyHasReward=false
    --     end
    -- end

      --新手7天礼包
    --   local newGiftsState=newGiftsVoApi:hasReward()
    -- if newGiftsState~=self.m_flagTab.hasNewGifts then
    --         self:switchNewGiftsIcon()      
    --         self.m_flagTab.hasNewGifts=newGiftsState
    --   end
    --7天之后显示签到
    -- if newGiftsState==-1 then
    --     require "luascript/script/game/gamemodel/sign/signVoApi"
    --     local isTodaySign=signVoApi:isTodaySign()
    --     local isCanReward=signVoApi:isCanReward()
    --     local needUpgradeReward = signVoApi:checkIfNeedUpgrade()
    --     if isTodaySign~=self.m_flagTab.isTodaySign or isCanReward~=self.m_flagTab.isCanReward or needUpgradeReward ~= self.m_flagTab.needUpgradeReward then
    --         self:switchSignIcon()
    --         self.m_flagTab.isTodaySign=isTodaySign
    --         self.m_flagTab.isCanReward=isCanReward
    --         self.m_flagTab.needUpgradeReward=needUpgradeReward
    --     end
    -- end
  
    --每日领奖图标
    -- local daily_award=base.daily_award
    -- if G_isToday(daily_award) then
    --     if self.m_flagTab.dailyRewardGems==true then
    --         self:switchDailyRewardIcon()
    --         self.m_flagTab.dailyRewardGems=false
    --         self:resetLeftIconPos()
    --     end
    -- elseif self.m_flagTab.dailyRewardGems==false then
    --     self:switchDailyRewardIcon()
    --     self.m_flagTab.dailyRewardGems=true
    --     self:resetLeftIconPos()
    -- end
    --活动
    -- local newYearReward=activityVoApi:canReward("newyear")
    -- if newYearReward~=self.m_flagTab.hasNewYearReward then
    --  self:switchNewYearIcon()
    --  self.m_flagTab.hasNewYearReward=newYearReward
    --  self:resetLeftIconPos()
    -- end

  --]]

      --任务
  local tflag=taskVoApi:getRefreshFlag()
  if tflag==0 or self.isNewGuideShow~=newGuidMgr:isNewGuiding() then
    if self.isNewGuideShow~=newGuidMgr:isNewGuiding() then
      self.isNewGuideShow=newGuidMgr:isNewGuiding()
      self.m_lastShowTime=base.serverTime
    end
    self:switchTaskIcon()
  else
    if (self.m_lastShowTime+self.m_showInterval)<base.serverTime then
      if self.m_mainTaskBg~=nil then
        self:switchMainTask()
      end
    end
  end
  if self.m_mtRefresh==true then
    -- local mtSwitch=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_mainTaskGuide")
    -- if mtSwitch==2 then
      self.m_lastShowTime=base.serverTime
    -- end
    self:switchMainTask()
    self.m_mtRefresh=false
  end

  -- 三合一按钮 包含：敌军来袭，出征，协防
  -- 外出打仗 出征
  self:showTravelIcon()
  -- 敌军来袭
  --local isArrive,attackerName=enemyVoApi:enemyArrive()
  --self:showEnemyComingIcon(isArrive, attackerName)
  --协防
  --self:switchHelpDefendIcon()

    --vip图标
    self:switchVipIcon()


  --队列
  --科技队列
  --self:showTechQueue()
  --生产队列
  -- self:showProduceQueue()
  -- --建筑队列
  -- self:showBuildingQueue()
    
    --聊天
    self:setLastChat()
    
    --搜索默认值
    if self.m_labelX~=nil and self.m_labelX:getString()=="-1" then
           if playerVoApi:getMapX()~=-1 then
               self.m_lastSearchXValue=playerVoApi:getMapX()
               self.m_labelX:setString(self.m_lastSearchXValue)
           end
    end
    
    if self.m_labelY~=nil and self.m_labelY:getString()=="-1" then
           if playerVoApi:getMapY()~=-1 then
               self.m_lastSearchYValue=playerVoApi:getMapY()
               self.m_labelY:setString(self.m_lastSearchYValue)
               local allianceName
               if allianceVoApi:isHasAlliance() then
                    allianceName=allianceVoApi:getSelfAlliance().name
               end

                    local boomPercent = 0
                    if base.switchBoom==1 and boomVoApi then
                        boomPercent = boomVoApi:getBoomPercent()*100
                    end
                           local params={uid=playerVoApi:getUid(),oldx=0,oldy=0,newx=self.m_lastSearchXValue,newy=self.m_lastSearchYValue,id=100,oid=playerVoApi:getUid(),name=playerVoApi:getPlayerName(),type=6,level=1,x=self.m_lastSearchXValue,y=self.m_lastSearchYValue,ptEndTime=playerVoApi:getProtectEndTime(),power=playerVoApi:getPlayerPower(),rank=playerVoApi:getRank(),pic=playerVoApi:getPic(),allianceName=allianceName,boomPer=boomPercent}
                                      chatVoApi:sendUpdateMessage(3,params)
           end
    end
    
    if self.m_showWelcome==true then
        if newGuidMgr:isNewGuiding()==false then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("welcomePlayerTip",{G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())}),30,nil,true)
        end
        self.m_showWelcome=false
    end
    if newGuidMgr:isNewGuiding() then
        self:resetLeftFlicker(false)
    else
        self:resetLeftFlicker(true)
    end
  
  -- 刷新明日战争按钮
  -- self:switchTomorrowPowerSurge()

  -- if base.isNd==1 and base.nextDay==nil and self.isShowNextDay==false and G_getWeeTs(base.serverTime) ~= G_getWeeTs(playerVoApi:getRegdate()) and newGuidMgr:isNewGuiding()==false then
      -- self.isShowNextDay=true
      
      -- popDialog:createPowerSurge(sceneGame,30,getlocal("powerSurgeTitle2"),getlocal("powerSurgeDesc2"),2)-- 该方法里包含了新手引导结束后关卡按钮添加动画的代码
      -- self.m_isShowDaily=true

  -- if self.m_isShowDaily==nil or self.m_isShowDaily==false then
                -- 关闭登陆后若普通幸运抽奖免费抽奖没有使用则自动弹出幸运抽奖面板的功能(by@yangbaolin)
            -- self.m_isShowDaily=true
                -- if dailyVoApi:isFreeByType(1) and newGuidMgr:isNewGuiding()==false then
          --           if platCfg.platBeimeiNewGuide[G_curPlatName()]~=nil then


          --           else
          --               if G_isIOS()==true then
          --                   self:showDailyDialog()
          --               end
          --           end
                    
                -- end
            -- self:showAct()
  -- end
    --弹出公告面板（有的平台会有需求 根据平台判断）
    
    

    


    --显示公告
    -- local acAndNoteState = activityVoApi:checkActivityFlicker()
    -- local hadAcAndNote = activityVoApi:hadActivity() or noteVoApi:hadNote() or dailyActivityVoApi:getActivityNum()>0
    -- local newAcAndNoteNum = activityVoApi:getRedPointNum()
    -- if self.m_flagTab.acAndNoteState~=acAndNoteState or self.m_flagTab.hadAcAndNote~=hadAcAndNote or self.m_flagTab.newAcAndNoteNum~=newAcAndNoteNum then -- 判断是否需要刷新
    --     if self.m_flagTab.acAndNoteState~=acAndNoteState then
    --         self.m_flagTab.acAndNoteState = acAndNoteState
    --     end
    --     if self.m_flagTab.hadAcAndNote~=hadAcAndNote then
    --         self.m_flagTab.hadAcAndNote = hadAcAndNote
    --     end
    --     if self.m_flagTab.newAcAndNoteNum~=newAcAndNoteNum then
    --         self.m_flagTab.newAcAndNoteNum = newAcAndNoteNum
    --     end
    --     self:switchActivityAndNoteIcon()
    -- end

    --韩国论坛按钮
    -- self:showCoffeeForumBtn()

    -- self:showFBInviteBtn()
    -- 在线礼包
    -- self:showOnlincePackageBtn()
    --首充奖励按钮
    -- self:showFirstRechargeBtn()

    --腾讯应用宝礼包
    -- self:showPlatformAwards()

    --空地建造对话框
    self:toBuilding()

    -- 德国七日狂欢
    -- self:showSevendaysBtn()

    -- 2018世界杯
    -- self:showSjbBtn()

    -- 2018三周年
    -- self:showAnniversary3Btn()
    -- self:showAnniversary4Btn()
    -- self:showAnniversary5Btn()
    -- self:showTzjwAcBtn()
    -- self:showQghdAcBtn()
    -- self:showHbyAcBtn()

    -- 2021新年活动组入口
    -- self:showNewYearAcBtn()

    --端午七天乐按钮
    -- self:showKxdlljBtn()

    -- 塔防可选登录领奖
    -- self:showKxdlljTDBtn()
    -- if self.onlinePackageBtn ~= nil then
    --   local dialog = self.onlinePackageBtn.dialog
    --   if  dialog~= nil and dialog:checkIfBoxOpen() == true then
    --       dialog:updateOnlinePackage()
    --   end
    -- end
    --检测是否弹出推荐联盟
    if allianceVoApi.recommonflag == true then
        allianceVoApi:showRecommonDialog()
    end

    if self.onlinePackageBtn ~= nil then
      local dialog = self.onlinePackageBtn.dialog
      if  dialog~= nil and dialog:checkIfBoxOpen() == true then
          dialog:updateOnlinePackage()
      end
    end



    --加入军团提示面板，统率书图标
    -- self:showAddAllianceBtn()

        -- 腾讯活动
    -- self:showTenxunhuodong()

    --self:judgeShowAccessoryGuide()
    
    --[[
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then

        end
    end
    local dataTb={p2=1}
    socketHelper:adminAddprop(dataTb,callback)
    ]]
    
    if(self.powerLb and self.playerPower~=playerVoApi:getPlayerPower())then
        self.playerPower=playerVoApi:getPlayerPower()
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            self.powerLb:setString(FormatNumber(self.playerPower))
        else
            self.powerLb:setString(getlocal("showAttackRank").." "..FormatNumber(self.playerPower))
        end
    end

    
    if newGuidMgr:isNewGuiding()==false and base.allShowedCommonDialog==0 and SizeOfTable(G_SmallDialogDialogTb)==0 then
        if self.isShowFundsExtract==true then
        else
            if base.serverWarTeamSwitch==1 then
                if serverWarTeamVoApi and serverWarTeamVoApi.getServerWarId then
                    local warId=playerVoApi:getServerWarTeamId()
                    local curWarId=serverWarTeamVoApi:getServerWarId()
                    if curWarId and warId then
                        if warId==curWarId then
                        else
                            if serverWarTeamVoApi and serverWarTeamVoApi.extractFunds then
                                serverWarTeamVoApi:extractFunds(2)
                            end
                            self.isShowFundsExtract=true
                        end
                    end
                end
            else
                if serverWarTeamVoApi and serverWarTeamVoApi.extractFunds then
                    serverWarTeamVoApi:extractFunds(2)
                end
                self.isShowFundsExtract=true
            end
        end
    end

    if dailyNewsVoApi then
        dailyNewsVoApi:isPopDialog()
    end

    --如果是德国
    if G_isGermony() then
        --更新设备时间
        if self.deviceTimeLb then
            local devTime=os.date("*t",SocketHandler:getCurSecondTime())
            local hour=devTime.hour
            local min=devTime.min
            local timeStr=(hour<10 and "0"..hour or hour)..":"..(min<10 and "0"..min or min)
            self.deviceTimeLb:setString(timeStr)
        else
            self:showDeviTime()
        end 
    end

    -- if self.btnBar3 and self.btnBar3.tick then
    --     self.btnBar3:tick()
    -- end

    if self.littleHelperDialog then
        self.littleHelperDialog:tick()
    end

    if self.invaderIcon then
        local invaderStatus = invaderVoApi:getBattleStatus()
        if invaderStatus >= 0 then
            if self.invaderIcon:isVisible() == false then
                self.invaderIcon:setVisible(true)
            end
        else
            if self.invaderIcon:isVisible() == true then
                self.invaderIcon:setVisible(false)
            end
        end
    end
    -- self:updateAiShopIcon()
end

function mainUI:showAct()
  -- if platCfg.platBeimeiNewGuide[G_curPlatName()]~=nil then
  --     if self.isSowAct==false and newGuidMgr:isNewGuiding() == false then
  --       ahctivityVoApi:updateAllShowState()
  --       require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
  --       local acAndNote = activityAndNoteDialog:new()
  --       local tbArr={getlocal("activity"),getlocal("dailyActivity_title"),getlocal("note")}
  --       local vd = acAndNote:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activityAndNote_title"),true,3);
  --       if  noteVoApi:hadNewNote() == true then
  --           acAndNote:tabClick(3)
  --       end
  --       sceneGame:addChild(vd,3);
  --       self.isShowAct=true
  --     end

  -- end
end

function mainUI:showFirstRechargeBtn()
  -- local isShow = false
  -- local vo = activityVoApi:getActivityVo("firstRecharge")
  -- if newGuidMgr:isNewGuiding() == false and platCfg.platShowFirstRechargeBtn[G_curPlatName()]~=nil then
  --     if vo~=nil and activityVoApi:isStart(vo) then
  --         if vo.over==false and vo.hasData==true and vo.initCfg==true then
  --           isShow = true
  --         end
  --     end
  -- end

  -- if isShow then
  --       local function onclick()
  --       end
  --       if self.firstRechargeBg == nil then 

  --         ---------------
  --         if G_isPressedPkg()==false then
  --             CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/acAndNoteIcon.plist")
  --         end
  --         local nameStr,frame

  --         -- 添加箱子动画
  --         local animArrayBox = CCArray:create()
  --         local stIndex= math.ceil((deviceHelper:getRandom()/100)*14)--math.random(1,15)
          
  --         if stIndex>14 or stIndex<1 then
  --             stIndex=1
  --         end
  --         local frameNameBox = "ac_"..stIndex..".png"
          

  --         for i=stIndex+1,14 do 
  --           nameStr = "ac_"..i..".png"
  --           frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
  --           animArrayBox:addObject(frame)
  --         end

  --         for i=1,stIndex do
  --           nameStr = "ac_"..i..".png"
  --           frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
  --           animArrayBox:addObject(frame)
  --         end
  --         local animationBox = CCAnimation:createWithSpriteFrames(animArrayBox)
  --         animationBox:setDelayPerUnit(0.2)
  --         local animateBox = CCAnimate:create(animationBox)
  --         local repeatBox = CCRepeatForever:create(animateBox)
         
  --           local btnx=G_VisibleSizeWidth-85-400
  --           local btny=G_VisibleSizeHeight-155
  --           local globalPosTb=self.myUILayer:convertToWorldSpace(ccp(btnx, btny))
  --         local function firstRechargeHandler(hd,fn,idx)
  --             self.isClickFirstRechargeBtn = true
  --             if  self.firstRechargeFlicker~= nil then
  --               self.firstRechargeFlicker:removeFromParentAndCleanup(true)
  --               self.firstRechargeFlicker=nil
  --             end  
  --         end

  --         local function click()
  --         end

          
  --         self.firstRechargeBg=LuaCCSprite:createWithSpriteFrameName(frameNameBox,click)
  --         self.firstRechargeBg:setAnchorPoint(ccp(0.5,0.5))
  --         self.firstRechargeBg:runAction(repeatBox)

  --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",firstRechargeHandler)
  --         local w = self.firstRechargeBg:getContentSize().width
  --         local h = self.firstRechargeBg:getContentSize().height
  --         clickArea:setPosition(ccp(w/2+3, h/2))
  --         clickArea:setAnchorPoint(ccp(0.5,0.5))
  --         clickArea:setTouchPriority(-23)
  --         clickArea:setOpacity(0)
  --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
  --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
  --         clickArea:setTag(11)
  --         self.firstRechargeBg:addChild(clickArea)

  --         self.firstRechargeBg:setScaleX(self.m_iconScaleX)
  --         self.firstRechargeBg:setScaleY(self.m_iconScaleY)
  --         self.myUILayer:addChild(self.firstRechargeBg,4)
  --         self.firstRechargeBg:setPosition(ccp(btnx, btny))
          
  --         if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" and G_getCurChoseLanguage()~="ru" then
  --             local posX = self.firstRechargeBg:getContentSize().width/2
  --             local posY = 16
  --             -- 下方加个文字label
  --             local firstRechargeLabel = GetTTFLabel(getlocal("firstRechargeLabel"),18)
  --             firstRechargeLabel:setAnchorPoint(ccp(0.5,0))
  --             firstRechargeLabel:setScaleX(1/self.m_iconScaleX)
  --             firstRechargeLabel:setScaleY(1/self.m_iconScaleY)
  --             firstRechargeLabel:setColor(G_Color_Build_Name)
  --             firstRechargeLabel:setPosition(ccp(posX,posY))
  --             firstRechargeLabel:setTag(1)
  --             self.firstRechargeBg:addChild(firstRechargeLabel,1)
  --             -- 添加文字阴影
  --             self:addIconBottomLabel(firstRechargeLabel)
  --         end

  --         self.m_rightTopIconTab.icon4 = self.firstRechargeBg
  --         self:resetRightTopIconPos()
  --       end
  -- else
    
  --     if self.firstRechargeBg~=nil then 
  --       self.firstRechargeBg:removeFromParentAndCleanup(true)
  --       self.firstRechargeBg=nil
  --     end
  --     if self.m_rightTopIconTab.icon4~=nil then
  --       self.m_rightTopIconTab.icon4=nil
  --       self:resetRightTopIconPos()
  --     end
  -- end
end

-- ###test
function mainUI:showPlatformAwards()
    -- if newGuidMgr:isNewGuiding() == true then
    --   do return end
    -- end

    -- local showAwards = {}
    -- if ( G_curPlatName()=="androidtencently") and self.isRequestPlatformAwards ==false then



    --   --local httpUrl="http://devsdk.raysns.com/tank_rayapi3/index.php/androidtencentawardslist"
    --   local httpUrl="http://tank-android-01.raysns.com/tank_rayapi/index.php/androidtencentawardslist"
    --   local reqStr="pid="..base.platformUserId.."&token="..base.token
    --   --local reqStr="pid=".."TX_225689C9BBBCC131C7A1967FF6E10B0A".."&token=".."A4F5D01440308509035AA79A38766F7D"
      
    --   local retStr=HttpRequestHelper:sendHttpRequestPost(G_getIsMustHttps(httpUrl),reqStr)
    --   print("..............retStr",retStr)
    --  if(retStr~="")then
    --    -- retStr="[[1609,1],[1610,1],[1611,2],[1612,2]]"
    --     showAwards=G_Json.decode(retStr)
    --     if showAwards==nil or (showAwards and type(showAwards)~="table") or (showAwards and SizeOfTable(showAwards)<=0) or (showAwards and showAwards[1] and type(showAwards[1])~="table") then
    --       self.isRequestPlatformAwards = true
    --       self.isShowplatformAwards = false
    --     else
    --       --showAwards=Split(retStr,"_")
          
    --       for k,v in pairs(showAwards) do
    --         if v and type(v)=="table" and v[1] then
    --           showAwards[k][1]=tonumber(v[1])
    --         end
    --       end
    --       playerVoApi:setPlatformCanReward(showAwards)
    --       self.isRequestPlatformAwards = true
    --       self.isShowplatformAwards = true
    --     end
    --   end
    -- end
    -- if self.isShowplatformAwards==true then
    --     local function onclick()
    --       require "luascript/script/game/scene/gamedialog/platformAwardsDialog"
    --       platformAwardsDialog:create(4,showAwards)
    --     end
    --     if self.m_rightTopIconTab.icon6 == nil then 
    --       local platformAwardsBg = LuaCCSprite:createWithSpriteFrameName("Icon_novicePacks.png",onclick)
    --       platformAwardsBg:setAnchorPoint(ccp(0.5,0.5))
    --       platformAwardsBg:setPosition(ccp(G_VisibleSizeWidth-platformAwardsBg:getContentSize().width/2-400,G_VisibleSizeHeight-185))
    --       platformAwardsBg:setScale(0.8)
    --       platformAwardsBg:setIsSallow(true)
    --       platformAwardsBg:setTouchPriority(-24)
    --       self.myUILayer:addChild(platformAwardsBg,1);
    --       self.m_rightTopIconTab.icon6 = platformAwardsBg
    --       self:resetRightTopIconPos()
    --     end
    --     if self.m_rightTopIconTab.flicker6 == nil then
    --         if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --             self.m_rightTopIconTab.flickerFlag6 = true
    --         else
    --             self.m_rightTopIconTab.flicker6 = G_addFlicker(self.m_rightTopIconTab.icon6,1/(self.m_iconScaleX/2),1/(self.m_iconScaleY/2))
    --         end
    --     end
    -- else
    --   if self.m_rightTopIconTab.icon6~=nil then
    --     self.m_rightTopIconTab.icon6:removeFromParentAndCleanup(true)
    --     self.m_rightTopIconTab.icon6=nil
    --     self:resetRightTopIconPos()
    --   end
    --   self.m_rightTopIconTab.flickerFlag6 = nil
    -- end
end

function mainUI:showSevendaysBtn()
    -- local isShow = false
    -- local vo = activityVoApi:getActivityVo("sevendays")
    -- if newGuidMgr:isNewGuiding() == false and vo~=nil and activityVoApi:isStart(vo) then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.sevendaysBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "acSevendays_mainUI_icon.png"
    --         local function sevendaysHandler(hd,fn,idx)
    --             if self.dialog_acAndNote ~= nil then
    --                 self.dialog_acAndNote = nil
    --             end
    --             activityVoApi:updateAllShowState()
    --             require "luascript/script/game/scene/gamedialog/activityAndNote/activityAndNoteDialog"
    --             self.dialog_acAndNote = activityAndNoteDialog:new()
    --             local tbArr={getlocal("activity"),getlocal("dailyActivity_title"),getlocal("note")}
    --             local vd = self.dialog_acAndNote:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("activityAndNote_title"),true,3);
    --             sceneGame:addChild(vd,3);

    --             require "luascript/script/game/scene/gamedialog/activityAndNote/acSevendaysDialog"
    --             local td = acSevendaysDialog:new(4)
    --             tabTb = {}
    --             local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_sevendays_title"),true,4);
    --             sceneGame:addChild(vd,4)
    --         end
    --         self.sevendaysBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.sevendaysBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.sevendaysBtn:getContentSize().width
    --         local h = self.sevendaysBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.sevendaysBtn:addChild(clickArea)

    --         self.sevendaysBtn:setScaleX(self.m_iconScaleX)
    --         self.sevendaysBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.sevendaysBtn,4)
    --         -- self.sevendaysBtn:setPosition(ccp(G_VisibleSizeWidth-self.sevendaysBtn:getContentSize().width/2-250,G_VisibleSizeHeight-155))
          
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.sevendaysBtn:getContentSize().width/2
    --         local posY = -18-yOffset
    --         local sevendaysLabel
    --         if G_isLongLanguage() then
    --             sevendaysLabel = GetTTFLabelWrap(getlocal("activity_sevendays_title"),fontSize,CCSizeMake(110,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sevendaysLabel = GetTTFLabel(getlocal("activity_sevendays_title"),18)
    --         end
    --         sevendaysLabel:setAnchorPoint(ccp(0.5,0))
    --         sevendaysLabel:setScaleX(1/self.m_iconScaleX)
    --         sevendaysLabel:setScaleY(1/self.m_iconScaleY)
    --         sevendaysLabel:setColor(G_Color_Build_Name)
    --         sevendaysLabel:setPosition(ccp(posX,posY))
    --         sevendaysLabel:setTag(1)
    --         self.sevendaysBtn:addChild(sevendaysLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sevendaysLabel)
    --         end

    --         self.m_rightTopIconTab.icon9 = self.sevendaysBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if(acSevendaysVoApi:getTip())then
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag9 = true
    --             else
    --                 self.m_rightTopIconTab.flicker9 = G_addFlicker(self.sevendaysBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.sevendaysBtn)
    --             self.m_rightTopIconTab.flicker9 =  nil
    --             self.m_rightTopIconTab.flickerFlag9 = nil
    --         end
    --     end
    -- else
    --     if self.sevendaysBtn~=nil then 
    --         self.sevendaysBtn:removeFromParentAndCleanup(true)
    --         self.sevendaysBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker9 =  nil
    --     self.m_rightTopIconTab.flickerFlag9 = nil
    --     if self.m_rightTopIconTab.icon9~=nil then
    --         self.m_rightTopIconTab.icon9=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showSjbBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local ljtsczVo = activityVoApi:getActivityVo("ljtscz")
    -- local ljczsjbVo = activityVoApi:getActivityVo("ljczsjb")
    -- local oneshotVo = activityVoApi:getActivityVo("oneshot")
    -- local wcguessVo = activityVoApi:getActivityVo("wcguess")
    -- local worldcupexchangeVo = activityVoApi:getActivityVo("worldcupexchange")
    -- if  (ljtsczVo~=nil and activityVoApi:isStart(ljtsczVo)) or 
    --     (ljczsjbVo~=nil and activityVoApi:isStart(ljczsjbVo))or 
    --     (oneshotVo~=nil and activityVoApi:isStart(oneshotVo))or 
    --     (wcguessVo~=nil and activityVoApi:isStart(wcguessVo))or 
    --     (worldcupexchangeVo~=nil and activityVoApi:isStart(worldcupexchangeVo)) then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.sjbBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "acSjb_mainUI_icon.png"
    --         local function sevendaysHandler(hd,fn,idx)
    --             require "luascript/script/game/scene/gamedialog/activityAndNote/acSjbDialog"
    --             local td = acSjbDialog:new(4)
    --             tabTb = {}
    --             local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_sjb_title"),true,4);
    --             sceneGame:addChild(vd,4)
    --         end
    --         self.sjbBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.sjbBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.sjbBtn:getContentSize().width
    --         local h = self.sjbBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.sjbBtn:addChild(clickArea)

    --         self.sjbBtn:setScaleX(self.m_iconScaleX)
    --         self.sjbBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.sjbBtn,4)
    --         -- self.sjbBtn:setPosition(ccp(G_VisibleSizeWidth-self.sjbBtn:getContentSize().width/2-250,G_VisibleSizeHeight-155))
          
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.sjbBtn:getContentSize().width/2
    --         local posY = -18-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal("activity_sjb_title"),fontSize,CCSizeMake(110,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal("activity_sjb_title"),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.sjbBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon10 = self.sjbBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if(true)then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag10 = true
    --             else
    --                 self.m_rightTopIconTab.flicker10 = G_addFlicker(self.sjbBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.sjbBtn)
    --             self.m_rightTopIconTab.flicker10 =  nil
    --             self.m_rightTopIconTab.flickerFlag10 = nil
    --         end
    --     end
    -- else
    --     if self.sjbBtn~=nil then 
    --         self.sjbBtn:removeFromParentAndCleanup(true)
    --         self.sjbBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker10 =  nil
    --     self.m_rightTopIconTab.flickerFlag10 = nil
    --     if self.m_rightTopIconTab.icon10~=nil then
    --         self.m_rightTopIconTab.icon10=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showAnniversary3Btn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local wwyfVo = activityVoApi:getActivityVo("wwyf")
    -- local jnbsdVo = activityVoApi:getActivityVo("jnbsd")
    -- local cpemVo = activityVoApi:getActivityVo("cpem")
    -- local sznczflVo = activityVoApi:getActivityVo("sznczfl")
    -- if  (wwyfVo~=nil and activityVoApi:isStart(wwyfVo)) or 
    --     (jnbsdVo~=nil and activityVoApi:isStart(jnbsdVo)) or 
    --     (sznczflVo~=nil and activityVoApi:isStart(sznczflVo)) or 
    --     (cpemVo~=nil and activityVoApi:isStart(cpemVo)) then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.anniversary3Btn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "acAnniversary3_icon.png"
    --         local function sevendaysHandler(hd,fn,idx)
    --             require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversary3Dialog"
    --             local td = acAnniversary3Dialog:new(4)
    --             tabTb = {}
    --             local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_anniversary3_title"),true,4);
    --             sceneGame:addChild(vd,4)
    --         end
    --         self.anniversary3Btn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.anniversary3Btn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.anniversary3Btn:getContentSize().width
    --         local h = self.anniversary3Btn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.anniversary3Btn:addChild(clickArea)

    --         self.anniversary3Btn:setScaleX(self.m_iconScaleX)
    --         self.anniversary3Btn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.anniversary3Btn,4)
    --         -- self.anniversary3Btn:setPosition(ccp(G_VisibleSizeWidth-self.anniversary3Btn:getContentSize().width/2-250,G_VisibleSizeHeight-155))
          
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.anniversary3Btn:getContentSize().width/2
    --         local posY = -18-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal("activity_anniversary3_title"),fontSize,CCSizeMake(110,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal("activity_anniversary3_title"),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.anniversary3Btn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon11 = self.anniversary3Btn
    --         self:resetRightTopIconPos()
    --     else
    --         if(true)then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag11 = true
    --             else
    --                 self.m_rightTopIconTab.flicker11 = G_addFlicker(self.anniversary3Btn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.anniversary3Btn)
    --             self.m_rightTopIconTab.flicker11 =  nil
    --             self.m_rightTopIconTab.flickerFlag11 = nil
    --         end
    --     end
    -- else
    --     if self.anniversary3Btn~=nil then 
    --         self.anniversary3Btn:removeFromParentAndCleanup(true)
    --         self.anniversary3Btn=nil
    --     end
    --     self.m_rightTopIconTab.flicker11 =  nil
    --     self.m_rightTopIconTab.flickerFlag11 = nil
    --     if self.m_rightTopIconTab.icon11~=nil then
    --         self.m_rightTopIconTab.icon11=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showOnlincePackageBtn()
  -- local t = playerVo.onlineTime
  -- if t == nil or t < 0 then
  --     do
  --         return
  --     end
  -- end

  -- if newGuidMgr:isNewGuiding() == false and playerVoApi:checkIfGetAllOnlinePackage() == false and base.ifOnlinePackageOpen==1  then -- 在线礼包没有领取完
  --     if self.onlinePackageBtn == nil then
  --       local function onclick()
  --         if newGuidMgr:isNewGuiding() ==true then
  --             do
  --                 return
  --             end
  --         end
  --         PlayEffect(audioCfg.mouseClick)
  --         self.onlinePackageBtn.dialog = popDialog:createOnlinePackage(sceneGame,3)
  --       end
  --       local iconBg = LuaCCSprite:createWithSpriteFrameName(playerCfg.onlinePackage[playerVo.onlinePackage + 1].icon,onclick);
  --       iconBg:setAnchorPoint(ccp(0.5,0.5))
  --       iconBg:setPosition(ccp(G_VisibleSizeWidth-iconBg:getContentSize().width/2-250,G_VisibleSizeHeight-185))
  --       self.myUILayer:addChild(iconBg,1);
  --       iconBg:setTouchPriority(-24);

  --       iconBg:setScaleX(self.m_iconScaleX)
  --       iconBg:setScaleY(self.m_iconScaleX)

  --       -- 时间
  --       local function cellClick( ... )
  --       end

  --       local timeBg = LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",CCRect(5, 5, 1, 1),cellClick)
  --       timeBg:setContentSize(CCSizeMake(108, 30))
  --       timeBg:setAnchorPoint(ccp(0.5,0))
  --       timeBg:setPosition(ccp(iconBg:getContentSize().width/2,18))
  --       timeBg:setTag(2)
  --       iconBg:addChild(timeBg,2)
        
  --       local needTime = playerVoApi:getLastNeedOnlineTime()
  --       local showTime = GetTimeStr(needTime)
  --       local timeLable=GetTTFLabel(tostring(showTime),30)
  --       timeLable:setAnchorPoint(ccp(0.5,0.5))
  --       timeLable:setPosition(ccp(timeBg:getContentSize().width/2,timeBg:getContentSize().height/2))
  --       timeBg:addChild(timeLable)
  --       timeLable:setColor(G_ColorYellowPro2)

  --       self.onlinePackageBtn={icon=iconBg, timeLable = timeLable}
  --       self.m_rightTopIconTab.icon3 = iconBg
  --       self:resetRightTopIconPos()

  --       if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" and G_getCurChoseLanguage()~="ru" then
  --           local posX = self.onlinePackageBtn.icon:getContentSize().width/2
  --           local posY = -8
  --           -- 下方加个文字label
  --           local onlineRewardLabel = GetTTFLabel(getlocal("onlinePackage_title"),18)
  --           onlineRewardLabel:setAnchorPoint(ccp(0.5,0))
  --           onlineRewardLabel:setScaleX(1/self.m_iconScaleX)
  --           onlineRewardLabel:setScaleY(1/self.m_iconScaleY)
  --           onlineRewardLabel:setColor(G_Color_Build_Name)
  --           onlineRewardLabel:setPosition(ccp(posX,posY))
  --           onlineRewardLabel:setTag(1)
  --           self.onlinePackageBtn.icon:addChild(onlineRewardLabel,1)
  --           -- 添加文字阴影
  --           self:addIconBottomLabel(onlineRewardLabel)
  --       end
        

  --     end
  --     if self.onlinePackageBtn ~= nil then
  --         local icon = self.onlinePackageBtn.icon
  --         local timeLable = self.onlinePackageBtn.timeLable
  --         local showTime = GetTimeStr(playerVoApi:getLastNeedOnlineTime())
  --         timeLable:setString(tostring(showTime))
  --         if playerVoApi:getLastNeedOnlineTime() == 0 then
  --             if self.m_rightTopIconTab.flicker3 == nil then
  --                   if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
  --                       self.m_rightTopIconTab.flickerFlag3 = true--这里的true代码有转圈，但是因为当前按钮折叠所以转圈才没加
  --                   else
  --                       self.m_rightTopIconTab.flicker3 = G_addFlicker(icon,1/(self.m_iconScaleX/2),1/(self.m_iconScaleY/2))
  --                       self.m_rightTopIconTab.flickerFlag3 = nil
  --                   end
  --             end
  --         else
  --             if  self.m_rightTopIconTab.flicker3~= nil then
  --                 self.m_rightTopIconTab.flicker3:removeFromParentAndCleanup(true)
  --                 self.m_rightTopIconTab.flicker3 = nil
  --             end
  --             self.m_rightTopIconTab.flickerFlag3 = nil
  --         end
  --     end
  -- else
  --     if self.onlinePackageBtn ~= nil then
  --         local icon = self.onlinePackageBtn.icon
  --         icon:removeFromParentAndCleanup(true) 
  --         self.onlinePackageBtn = nil
  --         self.m_rightTopIconTab.icon3 = nil
  --         self.m_rightTopIconTab.flicker3 = nil
  --         self.m_rightTopIconTab.flickerFlag3 = nil
  --         self:resetRightTopIconPos()
  --     end
  -- end

end

function mainUI:showFBInviteBtn()
    -- if (G_curPlatName()=="9006001" or G_curPlatName()=="9006002") and G_loginAccountType==2 then
    --     do return end
    -- end
    -- if (base.ifFriendOpen==1 and self.fbInviteBtnHasShow==false and newGuidMgr:isNewGuiding()==false) then
    --     local function onclick()
    --         if newGuidMgr:isNewGuiding() ==true then
    --             do
    --                 return
    --             end
    --         end
    --         if(G_curPlatName()=="9013001" and G_Version<3) then
    --             local tmpTb={}
    --             tmpTb["action"]="showSocialView"
    --             tmpTb["parms"]={}

    --             local cjson=G_Json.encode(tmpTb)
    --             G_accessCPlusFunction(cjson)
    --         else
    --           friendVoApi:showFriendDialog()
    --        end
    --     end
    --     local buttonInvite
    --     buttonInvite=GetButtonItem("facebook.png","facebook_down.png","facebook_down.png",onclick,11,nil,nil)
    --     buttonInvite:setAnchorPoint(ccp(0.5,0.5))
    --     buttonInvite:setScale(0.8)
    --     local InviteMenu=CCMenu:createWithItem(buttonInvite);
    --     InviteMenu:setPosition(ccp(G_VisibleSizeWidth-buttonInvite:getContentSize().width/2-buttonInvite:getContentSize().width,G_VisibleSizeHeight-185))
    --     InviteMenu:setTouchPriority(-23);
    --     self.myUILayer:addChild(InviteMenu,10)
    --     self.m_rightTopIconTab.icon1 = InviteMenu

    --     if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" and G_getCurChoseLanguage()~="ru" then
    --         local lbText=getlocal("facebookBtn")
    --         if G_curPlatName()=="9014001" or G_curPlatName()=="9014002" or G_curPlatName()=="9014005" then
    --             lbText="Teman FB"
    --         end
    --         local posX = buttonInvite:getContentSize().width/2
    --         local posY = 12
    --         -- 下方加个文字label
    --         local facebookLabel = GetTTFLabel(lbText,18)
    --         facebookLabel:setAnchorPoint(ccp(0.5,0))
    --         -- facebookLabel:setScale(1/self.m_iconScaleX)
    --         facebookLabel:setColor(G_Color_Build_Name)
    --         facebookLabel:setPosition(ccp(posX,posY))
    --         facebookLabel:setTag(12)
    --         buttonInvite:addChild(facebookLabel,1)
    --         -- 添加文字阴影
    --         self:addIconBottomLabel(facebookLabel) 
    --     end
    --     self:resetRightTopIconPos()
    --     self.fbInviteBtnHasShow=true  
    -- end
end

function mainUI:showCoffeeForumBtn()
    -- if G_isKakao()==true and self.CoffeeForumBtnHasShow==false and newGuidMgr:isNewGuiding()==false then
    --     local function onclick()
    --         if newGuidMgr:isNewGuiding() ==true then
    --             do
    --                 return
    --             end
    --         end
    --         local url="http://cafe.naver.com/supperbattleship"
    --         local tmpTb={}
    --         tmpTb["action"]="openUrl"
    --         tmpTb["parms"]={}
    --         tmpTb["parms"]["url"]=G_getIsMustHttps(url)
    --         local cjson=G_Json.encode(tmpTb)
    --         G_accessCPlusFunction(cjson)
    --     end
    --     local buttonForum
    --     buttonForum=GetButtonItem("coffee_ko.png","coffee_ko.png","coffee_ko.png",onclick,11,nil,nil)
    --     buttonForum:setAnchorPoint(ccp(0.5,0.5))
    --     local ForumMenu=CCMenu:createWithItem(buttonForum);
    --     ForumMenu:setPosition(ccp(G_VisibleSizeWidth-buttonForum:getContentSize().width/2-buttonForum:getContentSize().width,G_VisibleSizeHeight-185))
    --     ForumMenu:setTouchPriority(-23);
    --     self.myUILayer:addChild(ForumMenu,10)
    --     self.m_rightTopIconTab.icon2 = ForumMenu

    --     if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" and G_getCurChoseLanguage()~="ru" then
    --         local posX = buttonForum:getContentSize().width/2
    --         local posY = 12
    --         -- 下方加个文字label
    --         local ForumLabel = GetTTFLabel(getlocal("forum"),18)
    --         ForumLabel:setAnchorPoint(ccp(0.5,0))
    --         -- facebookLabel:setScale(1/self.m_iconScaleX)
    --         ForumLabel:setColor(G_Color_Build_Name)
    --         ForumLabel:setPosition(ccp(posX,posY))
    --         ForumLabel:setTag(1)
    --         buttonForum:addChild(ForumLabel,1)
    --         -- 添加文字阴影
    --         self:addIconBottomLabel(ForumLabel) 
    --     end
    --     self:resetRightTopIconPos()
    --     self.CoffeeForumBtnHasShow=true  
    -- end
end

function mainUI:showAddAllianceBtn()
    -- local isReward=base.joinReward--是否领取首次加入军团奖励
    -- local buildVo=buildingVoApi:getBuildingVoByBtype(15)[1]--军团建筑
    -- if base.isAllianceSwitch==1 and buildVo and buildVo.status>=0 and isReward==0 and G_checkSwitchOpen("allianceRightEnter") == true then
    --     if self and self.m_joinAllianceSp==nil then
    --         local function showJoinAllianceDialog()
    --             -- smallDialog:showJoinAllianceDialog("panelBg.png",CCSizeMake(580,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,3,getlocal("alliance_list_scene_name"),true)
    --             local function showDialog()
    --                 require "luascript/script/componet/joinAllianceSmallDialog"
    --                 local sDialog = joinAllianceSmallDialog:new()
    --                 sDialog:init(3)
    --             end
                
    --             local function getRecommendList()
    --                 local reset = allianceVoApi:IfNeedResetRecommendList()
    --                 if reset == true then
    --                     allianceVoApi:resetRecommendList(showDialog)
    --                 else
    --                     showDialog()
    --                 end
    --             end

    --             local function getListHandler(fn,data)
    --                 if base:checkServerData(data)==true then
    --                     getRecommendList()
    --                     allianceVoApi:setLastListTime(base.serverTime)
    --                     allianceVoApi:setNeedFlag(showType,0)
    --                 end
    --             end
    --             local showType=allianceVoApi:getShowListType()
    --             if allianceVoApi:getNeedGetList() or allianceVoApi:getRankOrGoodNum()==0 or allianceVoApi:getNeedFlag(showType)==1 then
    --                 if showType==0 then
    --                     socketHelper:allianceList(getListHandler,0)
    --                 else
    --                     socketHelper:allianceList(getListHandler,1)
    --                 end
    --             else
    --                 getRecommendList()
    --             end

    --         end

    --         local rewardTab=FormatItem(playerCfg.firstJoinAllianceCfg.reward) or {}
    --         local reward=rewardTab[1]
    --         if reward then 
    --             local scale
    --             --self.m_joinAllianceSp,scale=G_getItemIcon(reward,80,false,3,showJoinAllianceDialog)
    --             -- self.m_joinAllianceSp = LuaCCSprite:createWithSpriteFrameName("item_shuji_04.png",showJoinAllianceDialog)
    --             self.m_joinAllianceSp = LuaCCSprite:createWithSpriteFrameName("main_ui_join_alliance.png",showJoinAllianceDialog)
    --             self.m_joinAllianceSp:setAnchorPoint(ccp(0.5,0.5))
    --             self.m_joinAllianceSp:setPosition(ccp(G_VisibleSizeWidth-self.m_joinAllianceSp:getContentSize().width/2-250,G_VisibleSizeHeight-155))
    --             self.myUILayer:addChild(self.m_joinAllianceSp,1)
    --             self.m_joinAllianceSp:setTouchPriority(-24)
    --             self.m_joinAllianceSp:setScale(self.m_iconScaleX)

    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag5 = true--这里的true代码有转圈，但是因为当前按钮折叠所以转圈才没加
    --             else
    --                 self.m_rightTopIconTab.flicker5 =  G_addFlicker(self.m_joinAllianceSp,1/(self.m_iconScaleX/2),1/(self.m_iconScaleX/2))
    --                 self.m_rightTopIconTab.flickerFlag5 = nil
    --             end
    --             self.m_rightTopIconTab.icon5=self.m_joinAllianceSp

    --             if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" and G_getCurChoseLanguage()~="ru" then
    --                 local posX = self.m_joinAllianceSp:getContentSize().width/2
    --                 local posY = -8
    --                 -- 下方加个文字label
    --                 local joinAllianceLabel = GetTTFLabel(getlocal("sample_build_name_15"),18)
    --                 joinAllianceLabel:setAnchorPoint(ccp(0.5,0))
    --                 joinAllianceLabel:setScale(1/self.m_iconScaleX)
    --                 joinAllianceLabel:setColor(G_Color_Build_Name)
    --                 joinAllianceLabel:setPosition(ccp(posX,posY))
    --                 joinAllianceLabel:setTag(1)
    --                 self.m_joinAllianceSp:addChild(joinAllianceLabel,1)
    --                 -- 添加文字阴影
    --                 self:addIconBottomLabel(joinAllianceLabel)
    --             end
                
    --             -- 增加文字label
    --             -- self:addIconBottomLabel(self.m_joinAllianceSp,getlocal("sample_build_name_15"),18,posX,posY,1/self.m_iconScaleX,1/self.m_iconScaleY)
    --         end
    --         self:resetRightTopIconPos()
    --     end
    -- else
    --     if self and self.m_joinAllianceSp~=nil then
    --         self.m_joinAllianceSp:removeFromParentAndCleanup(true)
    --         self.m_joinAllianceSp=nil
    --         self.m_rightTopIconTab.icon5=nil
    --         self.m_rightTopIconTab.flicker5 = nil
    --         self.m_rightTopIconTab.flickerFlag5 = nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showTenxunhuodong()
    -- if base.qq==1 and playerVoApi:getQQ()==0 then
    --     if self and self.kongjianSp==nil and (G_curPlatName()=="androidtencent" or G_curPlatName()=="androidtencently") then
    --         local function showTenxunhuodongDialog()
    --               require "luascript/script/game/scene/gamedialog/acTenxunhuodongDialog"
    --               local td=acTenxunhuodongDialog:new(3)

    --               local tbArr={}
    --               local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,"下载注册送豪礼",true,3)
    --               sceneGame:addChild(dialog,3)
    --               G_removeFlicker(self.kongjianSp)
    --         end

          
    --         self.kongjianSp=LuaCCSprite:createWithFileName("public/kongjian.png",showTenxunhuodongDialog)
    --         self.kongjianSp:setAnchorPoint(ccp(0.5,0.5))
    --         self.kongjianSp:setPosition(ccp(G_VisibleSizeWidth-self.kongjianSp:getContentSize().width/2-250,G_VisibleSizeHeight-185))
    --         self.myUILayer:addChild(self.kongjianSp,1)
    --         self.kongjianSp:setTouchPriority(-24)
    --         self.kongjianSp:setScale(0.7)
    --         G_addFlicker(self.kongjianSp,2.3,2.3)
    --         self.m_rightTopIconTab.icon7=self.kongjianSp
    --         self:resetRightTopIconPos()
    --     end
    -- else
    --     if self and self.kongjianSp~=nil then
    --         self.kongjianSp:removeFromParentAndCleanup(true)
    --         self.kongjianSp=nil
    --         self.m_rightTopIconTab.icon7=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:switchVipIconForVersion4()
    local viplevel=playerVoApi:getVipLevel()
    if newGuidMgr:isNewGuiding()==false and self.m_vipLevel and tonumber(self.m_vipLevel)<1 and tonumber(viplevel)>=1 then
        local message={key="chatSystemMessage_VIPUpgrade",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())}}
        chatVoApi:sendSystemMessage(message)
    end
    if newGuidMgr:isNewGuiding()==false and self.m_vipLevel and viplevel>self.m_vipLevel then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("VIP_UpgradeToLevel",{viplevel}),28)
    end
    if self.m_vipLevel~=nil and self.m_vipLevel~=viplevel and base.dailyvipOpen == 1  then
        vipVoApi:refreshVipDailyDataUpLevel(nil,self.m_vipLevel)
    end

    local vipTipOld = tolua.cast(self.mySpriteMain:getChildByTag(53),"CCSprite")
    if vipTipOld then
        vipTipOld:removeFromParentAndCleanup(true)
        vipTipOld=nil
    end

    if base.dailyvipOpen == 1 and vipVoApi:vipDailyCanReward()==true then
        local vipTip=CCSprite:createWithSpriteFrameName("newNumBg.png")
        vipTip:setAnchorPoint(ccp(1,0.5))
        vipTip:setPosition(ccp(self.mySpriteLeft:getContentSize().width + 214,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 45))
        self.mySpriteMain:addChild(vipTip,2)
        vipTip:setTag(53)
    end

    if self.m_vipLevel==nil or self.m_vipLevel~=viplevel then
        
        self.m_vipLevel=viplevel

        local function showPowerGuide()
            playerVoApi:showPowerGuideDialog(3)
        end
        local powerBg = tolua.cast(self.mySpriteMain:getChildByTag(52),"LuaCCSprite")
        if powerBg == nil then
            powerBg=LuaCCScale9Sprite:createWithSpriteFrameName("ui22_powerBg.png",CCRect(4,4,2,2),showPowerGuide)
            powerBg:setAnchorPoint(ccp(0,0.5))
            powerBg:setPosition(ccp(self.mySpriteLeft:getContentSize().width+207,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 30))
            powerBg:setTag(52)
            powerBg:setTouchPriority(-23)
            -- powerBg:setOpacity(0)
            self.mySpriteMain:addChild(powerBg,10)
        end
        local powerIcon = CCSprite:createWithSpriteFrameName("ui22_powerIcon.png")
        powerIcon:setAnchorPoint(ccp(0,0.5))
        powerIcon:setPosition(17,powerBg:getContentSize().height*0.5+1)
        powerBg:addChild(powerIcon)
        if self.powerLb == nil then
            -- 战斗力数值
            self.playerPower=playerVoApi:getPlayerPower()
            self.powerLb=GetTTFLabel(FormatNumber(self.playerPower),20)
            self.powerLb:setAnchorPoint(ccp(0,0.5))
            powerBg:addChild(self.powerLb)
            self.powerLb:setPosition(powerIcon:getPositionX()+powerIcon:getContentSize().width+3,powerBg:getContentSize().height*0.5+2)
        end 

        local function openVipView(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if newGuidMgr:isNewGuiding() then
                  do return end
            end
          PlayEffect(audioCfg.mouseClick)
          vipVoApi:showRechargeDialog(3,2)
        end

        -- 删除之前的vip
        local vipMenu = tolua.cast(self.mySpriteMain:getChildByTag(51),"LuaCCSprite")
        if vipMenu then
          vipMenu:removeFromParentAndCleanup(true)
          vipMenu = nil
        end

        local vipBg=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(4,4,2,2),openVipView)
        vipBg:setContentSize(CCSizeMake(110,40))
        vipBg:setAnchorPoint(ccp(0,0.5))
        vipBg:setTag(51)
        vipBg:setTouchPriority(-23);
        vipBg:setOpacity(0)
        self.mySpriteMain:addChild(vipBg,13)
        vipBg:setPosition(self.mySpriteLeft:getContentSize().width + 85,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 30);
        
        local vipIcon=CCSprite:createWithSpriteFrameName("ui22_vipIcon.png")
        vipIcon:setAnchorPoint(ccp(0,0.5))
        vipIcon:setPosition(0,vipBg:getContentSize().height*0.5)
        vipBg:addChild(vipIcon)

        local vipNumSp=CCSprite:createWithSpriteFrameName("ui22_vipIcon_"..self.m_vipLevel..".png")
        if vipNumSp == nil then
            vipNumSp = CCSprite:createWithSpriteFrameName("ui22_vipIcon_15.png")
        end
        vipNumSp:setAnchorPoint(ccp(0,0.5))
        vipNumSp:setPosition(vipIcon:getContentSize().width,vipBg:getContentSize().height*0.5)
        vipBg:addChild(vipNumSp)
    end
end

function mainUI:switchVipIcon()
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        self:switchVipIconForVersion4()
        do return end
    end
    local viplevel=playerVoApi:getVipLevel()
  if newGuidMgr:isNewGuiding()==false and self.m_vipLevel and tonumber(self.m_vipLevel)<1 and tonumber(viplevel)>=1 then
    local message={key="chatSystemMessage_VIPUpgrade",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName())}}
    chatVoApi:sendSystemMessage(message)
  end
  if newGuidMgr:isNewGuiding()==false and self.m_vipLevel and viplevel>self.m_vipLevel then
    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("VIP_UpgradeToLevel",{viplevel}),28)
  end

    if self.m_vipLevel~=nil and self.m_vipLevel~=viplevel and base.dailyvipOpen == 1  then
        vipVoApi:refreshVipDailyDataUpLevel(nil,self.m_vipLevel)
    end

    local vipTipOld = tolua.cast(self.mySpriteMain:getChildByTag(53),"CCSprite")
    if vipTipOld then
        vipTipOld:removeFromParentAndCleanup(true)
        vipTipOld=nil
    end

    if base.dailyvipOpen == 1 and vipVoApi:vipDailyCanReward()==true then
        local vipTip=CCSprite:createWithSpriteFrameName("NumBg.png")
        vipTip:setScale(0.8)
        vipTip:setAnchorPoint(ccp(1,0.5))
        vipTip:setPosition(ccp(self.mySpriteLeft:getContentSize().width + 115,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 35))
        self.mySpriteMain:addChild(vipTip,2)
        vipTip:setTag(53)
    end
    if self.m_vipLevel==nil or self.m_vipLevel~=viplevel then
        self.m_vipLevel=viplevel

        local function showPowerGuide()
            playerVoApi:showPowerGuideDialog(3)
        end
        local powerMenu = tolua.cast(self.mySpriteMain:getChildByTag(52),"CCMenu")
        if powerMenu == nil then
            local powerMenu1=CCSprite:createWithSpriteFrameName("mainUiTop_topMiddle.png")
            local powerMenu2=CCSprite:createWithSpriteFrameName("mainUiTop_topMiddle.png")
            local powerMenu3=CCSprite:createWithSpriteFrameName("mainUiTop_topMiddle.png")

            powerMenu=CCMenuItemSprite:create(powerMenu1,powerMenu2,powerMenu3)
            powerMenu:registerScriptTapHandler(showPowerGuide)
            powerMenu:setAnchorPoint(ccp(0,1))

            local powerBtn=CCMenu:createWithItem(powerMenu)
            powerBtn:setPosition(ccp(self.mySpriteLeft:getContentSize().width+114,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 38))
            powerBtn:setTag(52)
            powerBtn:setTouchPriority(-23)
            self.mySpriteMain:addChild(powerBtn,10)
        end
        if self.powerLb == nil then
            local fontSize = G_t4
            if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
                fontSize = 21
            end
            -- 战斗力数值
            self.playerPower=playerVoApi:getPlayerPower()
            local powerStr = getlocal("showAttackRank").." "..FormatNumber(self.playerPower)
            self.powerLb=GetTTFLabel(powerStr,fontSize)
            self.powerLb:setAnchorPoint(ccp(0.5,0.5))
            self.powerLb:setPosition(ccp(self.mySpriteLeft:getContentSize().width+ 114 + 89,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 23))
            self.mySpriteMain:addChild(self.powerLb,12)
            self.powerLb:setColor(G_textColor2)  
        end 

        local function openVipView(tag,object)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if newGuidMgr:isNewGuiding() then
                  do return end
            end
          PlayEffect(audioCfg.mouseClick)
          vipVoApi:showRechargeDialog(3,2)
        end

        -- 删除之前的vip
        local vipMenu = tolua.cast(self.mySpriteMain:getChildByTag(51),"CCMenu")
        if vipMenu then
          vipMenu:removeFromParentAndCleanup(true)
          vipMenu = nil
        end

        local vipMenuPngName = "Vip"..playerVoApi:getVipLevel()..".png"
        local vipMenu1 = CCSprite:createWithSpriteFrameName(vipMenuPngName);
        local vipMenu2 = CCSprite:createWithSpriteFrameName(vipMenuPngName);
        local vipMenu3 = GraySprite:createWithSpriteFrameName(vipMenuPngName);
           
        local vipButton = CCMenuItemSprite:create(vipMenu1,vipMenu2,vipMenu3);
        vipButton:registerScriptTapHandler(openVipView)
        vipButton:setAnchorPoint(ccp(0,1))
        vipButton:setTag(11)

        local menuAllVip=CCMenu:createWithItem(vipButton);
        menuAllVip:setTag(51)
        menuAllVip:setTouchPriority(-23);
        self.mySpriteMain:addChild(menuAllVip,13)
        menuAllVip:setPosition(self.mySpriteLeft:getContentSize().width + 22,self.mySpriteMain:getContentSize().height - self.mySpriteRight:getContentSize().height + 40);
    end
    
end
function mainUI:iconFlicker(icon,m_iconScaleX,m_iconScaleY)
    return G_addFlicker(icon, 1/(m_iconScaleX/2), 1/(m_iconScaleY/2))
end

function mainUI:showDailyDialog()
     
end

function mainUI:showSevenDaySignDialogAfterLogin()
    if base.isSignSwitch==0 then
        do return end
    end

    if newGiftsVoApi:isInGuide() == true then
        do return end
    end
    
    local newGiftsState=newGiftsVoApi:hasReward()
    if newGiftsState == 1 then
        newGiftsVoApi:showSignMainDialog(3)
    end
end

function mainUI:showNewGiftsDialogAfterNewGuid(endGuid)
  
end

function mainUI:showNewGiftsDialog()
    if G_checkClickEnable()==false then
        do
            return
        end
    end
    if newGiftsVoApi:isInGuide() == true then
        do return end
    end

    PlayEffect(audioCfg.mouseClick)
    newGiftsVoApi:showSignMainDialog(3)

end
function mainUI:showSignDialog()
    if G_checkClickEnable()==false then
        do
            return
        end
    end
    PlayEffect(audioCfg.mouseClick)
    if newGuidMgr:isNewGuiding() then --新手引导
        do
            return
        end
    end
    require "luascript/script/game/scene/gamedialog/signDialog"
    local nd = signDialog:new()
    local tbArr={}
    local vd = nd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("signTitle"),true,3);
    sceneGame:addChild(vd,3);
end

function mainUI:showSignTotalDialog()
    if G_checkClickEnable()==false then
        do
            return
        end
    end
    PlayEffect(audioCfg.mouseClick)
    if newGuidMgr:isNewGuiding() then --新手引导
        do
            return
        end
    end
    require "luascript/script/game/scene/gamedialog/signTotal/signTotalDialog"
    local nd = signTotalDialog:new()
    local tbArr={}
    local vd = nd:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("signTitle"),true,3);
    sceneGame:addChild(vd,3);
end

function mainUI:showAcAndNote()
    
end

function mainUI:updateAcAndNote()
    -- if self.dialog_acAndNote ~= nil then
    --     self.dialog_acAndNote:updateNewNum()
    -- end
end

function mainUI:showTaskDialog()
end

--Buff状态
function mainUI:switchStateIcon()
    local function touchLuaSp()
        if G_checkClickEnable()==false then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        require "luascript/script/game/scene/gamedialog/buffStateDialog"
        local vrd=buffStateDialog:new()
        local vd = vrd:init(4)
    end
    local posX = self.mySpriteLeft:getContentSize().width
    local posY = 26
    local scale = 1
    local buffIconPic = "newBuffButton.png"
    -- local buff1Pic,buff2Pic,buff3Pic,buff4Pic,buff5Pic,buff6Pic,buff7Pic = "IconProtectUi.png","IconAttackUi.png","IconResourceUi.png","mainUIBuff_sqhx.png","seaDrillWar_buffShip.png","seaDrillWar_buffGold.png","mainUIBuff_shipFormation.png"
    --统一成新图标 24.8.6
    local buff1Pic,buff2Pic,buff3Pic,buff4Pic,buff5Pic,buff6Pic,buff7Pic = "mainUIBuff_Protect.png","mainUIBuff_Attack.png","mainUIBuff_Resource.png","mainUIBuff_sqhx.png","seaDrillWar_buffShip.png","seaDrillWar_buffGold.png","mainUIBuff_shipFormation.png"
    buffIconPic = "mainUiTop_buffIcon.png"
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        posX = 0
        posY = -36
        scale = 1.2
    end
    self.m_luaSpBuff = LuaCCSprite:createWithSpriteFrameName(buffIconPic,touchLuaSp)
    self.m_luaSpBuff:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuff:setPosition(ccp(posX+3,posY-3))
    self.m_luaSpBuff:setTag(101)
    self.mySpriteLeft:addChild(self.m_luaSpBuff,-1)
    self.m_luaSpBuff:setTouchPriority(-21)
    self.m_luaSpBuff:setScale(scale)

    local outViewPoint = CCPointMake(-999,-999)

    self.m_luaSpBuffSp1= LuaCCSprite:createWithSpriteFrameName(buff1Pic,touchLuaSp)
    self.m_luaSpBuffSp1:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp1:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp1,1)
    self.m_luaSpBuffSp1:setTouchPriority(-21)
    
    self.m_luaSpBuffSp2= LuaCCSprite:createWithSpriteFrameName(buff2Pic,touchLuaSp)
    self.m_luaSpBuffSp2:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp2:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp2,1)
    self.m_luaSpBuffSp2:setTouchPriority(-21)
    
    self.m_luaSpBuffSp3= LuaCCSprite:createWithSpriteFrameName(buff3Pic,touchLuaSp)
    self.m_luaSpBuffSp3:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp3:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp3,1)
    self.m_luaSpBuffSp3:setTouchPriority(-21)

    self.m_luaSpBuffSp4= LuaCCSprite:createWithSpriteFrameName(buff4Pic,touchLuaSp)
    self.m_luaSpBuffSp4:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp4:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp4,1)
    self.m_luaSpBuffSp4:setTouchPriority(-21)

    self.m_luaSpBuffSp5= LuaCCSprite:createWithSpriteFrameName(buff5Pic,touchLuaSp)
    self.m_luaSpBuffSp5:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp5:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp5,1)
    self.m_luaSpBuffSp5:setTouchPriority(-21)

    self.m_luaSpBuffSp6= LuaCCSprite:createWithSpriteFrameName(buff6Pic,touchLuaSp)
    self.m_luaSpBuffSp6:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp6:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp6,1)
    self.m_luaSpBuffSp6:setTouchPriority(-21)

    --舰队编制特殊处理
    local function touchLuaSp7()
        if G_checkClickEnable()==false then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        shipFormationVoApi:showBuffTipsSD(4)
    end

    self.m_luaSpBuffSp7= LuaCCSprite:createWithSpriteFrameName(buff7Pic,touchLuaSp7)
    self.m_luaSpBuffSp7:setAnchorPoint(ccp(0,0))
    self.m_luaSpBuffSp7:setPosition(outViewPoint)
    self.m_luaSpBuff:addChild(self.m_luaSpBuffSp7,1)
    self.m_luaSpBuffSp7:setTouchPriority(-21)

    self.m_luaSpBuffSp1:setVisible(false)
    self.m_luaSpBuffSp2:setVisible(false)
    self.m_luaSpBuffSp3:setVisible(false)
    self.m_luaSpBuffSp4:setVisible(false)
    self.m_luaSpBuffSp5:setVisible(false)
    self.m_luaSpBuffSp6:setVisible(false)
    self.m_luaSpBuffSp7:setVisible(false)
end

-- 幸运抽奖
function mainUI:switchDailyIcon()   
    
end

-- 付费每日活动入口(每日特惠礼包、)
function mainUI:switchFFAcIcon()
    
end

-- 7天签到
function mainUI:switchNewGiftsIcon()
  
end

-- 30天签到（旧的）
function mainUI:switchSignIcon()
    
end

-- 30天签到（新的，现在线上正用的）
function mainUI:switchSignTotalIcon()
    
end

function mainUI:switchTaskIcon(isShowMainTask)
   taskVoApi:setRefreshFlag(1)
   self:switchMainTask(isShowMainTask)
end
function mainUI:switchMainTask(isShowMainTask)
    if self.hideMainTaskFlag==true then
        do return end
    end
    local isShow=false
    local mtSwitch=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_mainTaskGuide")
    local mainTask,isFinish=taskVoApi:getTaskForMainUiShow()--taskVoApi:getMainTask(true)
    if mtSwitch==2 and isShowMainTask~=false and self and newGuidMgr:checkIfShowMainTask()==true and mainTask and SizeOfTable(mainTask)>0 and self.hc_isShow==true then
        isShow=true
        if isFinish==true then
        elseif (self.m_lastShowTime+self.m_showInterval)<base.serverTime and self.m_lastMainTaskId==mainTask.sid and self.m_lastFinish==isFinish then
            isShow=false
        end
        local function clickHandler()
            if newGuidMgr:checkIfCanClickMainTask() == false then
                do return end
            end
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local mainTask1,isFinish1=taskVoApi:getTaskForMainUiShow()--taskVoApi:getMainTask(true)
            if mainTask1 then
                if isFinish1==true then
                    -- local taskNumOld=taskVoApi:getCurrentTasksNum()
                    local function taskFinishHandler(fn,data)
                        if base:checkServerData(data)==true then
                            taskVoApi:getAwardStr(mainTask1.sid)
                            self:switchTaskIcon()

                            if hcgcVoApi:isOpen()==true and G_getCache("hcgc_task_guid5")=="true" then
                                hcgcGuide:toNextStep(5, 1, "hcgc_task_guid5")
                            end
                        end
                    end
                    local taskid="t"..tostring(mainTask1.sid)
                    socketHelper:taskFinish(taskid,taskFinishHandler)
                else
                    if hcgcVoApi:isOpen()==true and G_getCache("hcgc_task_guid5")=="true" then
                        G_setCache("hcgc_task_guid5", "false")
                    end
                    --跳转
                    local taskCfg=taskVoApi:getTaskFromCfg(mainTask1.sid)
                    if taskCfg and SizeOfTable(taskCfg)>0 then
                        G_taskJumpTo(taskCfg)
                    end
                end
            end
            -- 引导下一步
            if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==49)then
                otherGuideMgr:toNextStep()
            end
        end
        if self.m_mainTaskBg==nil then  
            if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                self.m_mainTaskBg=LuaCCSprite:createWithSpriteFrameName("ui22_taskQuickBg.png",clickHandler)
            else
                self.m_mainTaskBg=LuaCCSprite:createWithSpriteFrameName("new_mainTask_bg.png",clickHandler)
            end
            self.m_mainTaskBg:setAnchorPoint(ccp(0.5,0.5))
            self.m_mainTaskBg:setIsSallow(true)
            self.m_mainTaskBg:setTouchPriority(-22)
            self.myUILayer:addChild(self.m_mainTaskBg)  
            
            local fontSize = 22
            if G_getCurChoseLanguage()=="de" then
                fontSize = 20
            end

            local namePosX,namePosY = 80,self.m_mainTaskBg:getContentSize().height/2 - 5
            local nameSpaceW = self.m_mainTaskBg:getContentSize().width-150
            if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                namePosX,namePosY = 45,self.m_mainTaskBg:getContentSize().height/2
                nameSpaceW = self.m_mainTaskBg:getContentSize().width+100
                fontSize = G_getLS(20,18)
            elseif base.newMainUi==1 then
                namePosX = 90
            end
            local nameStr=taskVoApi:getTaskInfoById(mainTask.sid,true)
            local nameLb=GetTTFLabelWrap(nameStr,fontSize,CCSizeMake(nameSpaceW,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            nameLb:setAnchorPoint(ccp(0,0.5))
            nameLb:setPosition(ccp(namePosX,namePosY))
            nameLb:setTag(12)
            self.m_mainTaskBg:addChild(nameLb,1)

            if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or base.newMainUi==1 then
                --4周年ui和新ui不显示
            else
                local finishSp=CCSprite:createWithSpriteFrameName("IconCheck.png")
                finishSp:setPosition(ccp(self.m_mainTaskBg:getContentSize().width-finishSp:getContentSize().width/2-30,self.m_mainTaskBg:getContentSize().height/2 - 3))
                finishSp:setTag(13)
                finishSp:setScale(0.9)
                self.m_mainTaskBg:addChild(finishSp,1)

                local unfinishSp=CCSprite:createWithSpriteFrameName("questionMark.png")
                unfinishSp:setPosition(ccp(self.m_mainTaskBg:getContentSize().width-unfinishSp:getContentSize().width * 0.7/2-30,self.m_mainTaskBg:getContentSize().height/2 - 5))
                unfinishSp:setScale(0.7)
                unfinishSp:setTag(14)
                self.m_mainTaskBg:addChild(unfinishSp,1)
            end
        end

        local nameStr=taskVoApi:getTaskInfoById(mainTask.sid,true)
        local nameLb=tolua.cast(self.m_mainTaskBg:getChildByTag(12),"CCLabelTTF")
        if nameLb then
            nameLb:setString(nameStr)
        end
        local fSp=tolua.cast(self.m_mainTaskBg:getChildByTag(13),"CCSprite")
        local ufSp=tolua.cast(self.m_mainTaskBg:getChildByTag(14),"CCSprite")
        if isFinish==true then
            if fSp then
                fSp:setVisible(true)
            end
            if ufSp then
                ufSp:setVisible(false)
            end
        else
            if fSp then
                fSp:setVisible(false)
            end
            if ufSp then
                ufSp:setVisible(true)
            end
        end
        
        if self.m_mainTaskBtn then
           self.m_mainTaskBtn:stopAllActions()
           self.m_mainTaskBtn:removeFromParentAndCleanup(true)
           self.m_mainTaskBtn = nil
        end

        if self.m_mainTaskBtn==nil then
            local picName = "new_mainTask_completed.png"
            if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                if isFinish==false then
                    picName = "ui22_taskQuickFlag1.png"
                else
                    picName = "ui22_taskQuickFlag2.png"
                end
            else
                if isFinish==false then
                    picName = "new_mainTask_notCompleted.png"
                end
            end

            self.m_mainTaskBtn=CCSprite:createWithSpriteFrameName(picName)
            self.myUILayer:addChild(self.m_mainTaskBtn,2)
            if G_checkNewMainUI() == false then
                local time = 0.1
                local rotate1=CCRotateTo:create(time, 30)
                local rotate2=CCRotateTo:create(time, -30)
                local rotate3=CCRotateTo:create(time, 20)
                local rotate4=CCRotateTo:create(time, -20)
                local rotate5=CCRotateTo:create(time, 0)
                
                local delay=CCDelayTime:create(3)
                local acArr=CCArray:create()
                acArr:addObject(rotate1)
                acArr:addObject(rotate2)
                acArr:addObject(rotate3)
                acArr:addObject(rotate4)
                acArr:addObject(rotate5)
                acArr:addObject(delay)
                local seq=CCSequence:create(acArr)
                self.m_mainTaskBtn:runAction(CCRepeatForever:create(seq))
            end
        end

        local xDiff,yDiff = -217,0
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            xDiff = -320-self.deviTimeAddX+41
            yDiff = -50
        end
        self.m_mainTaskBtn:setPosition(ccp(G_VisibleSizeWidth/2+xDiff+self.deviTimeAddX,220+yDiff))
        xDiff = -10
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            xDiff = -320-self.deviTimeAddX+10+self.m_mainTaskBg:getContentSize().width * 0.5
        elseif base.newMainUi==1 then
            xDiff = 0
        end
        self.m_mainTaskBg:setPosition(ccp(G_VisibleSizeWidth/2+xDiff+self.deviTimeAddX+30,220+yDiff))

        self.m_lastShowTime=base.serverTime
        self.m_lastMainTaskId=mainTask.sid
        self.m_lastFinish=isFinish
        
    elseif self then
        if self.m_mainTaskBg then
            self.m_mainTaskBg:removeFromParentAndCleanup(true)
            self.m_mainTaskBg=nil
        end
        if self.m_mainTaskBtn then
            self.m_mainTaskBtn:removeFromParentAndCleanup(true)
            self.m_mainTaskBtn=nil
        end
    end
end


function mainUI:switchDailyRewardIcon()
end
-- 敌军来袭
function mainUI:showEnemyComingIcon(isArrive,attackerName)
end

function mainUI:switchNewYearIcon()
    
end

--只有360平台用
function mainUI:switchNoticeIcon()
end

-- 活动
function mainUI:switchActivityAndNoteIcon()

end

-- 协防
function mainUI:switchHelpDefendIcon()
end

-- 重新设置左边图标位置
function mainUI:resetLeftIconPos()
    local visible = true
    if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==1 then
        visible = false
    end
    if self.m_leftIconTab then
        local iconX = self.m_leftIconPosX
        local iconY = self.m_leftIconPosY
        local resetIconX = true
        if (self.btnBar3 and self.btnBar3:getSwitchFlag() == 1) or (visible == false) then
            iconX = iconX + self.m_changePosXWhenIconsHide
            resetIconX = false
        end
        local icon = nil
        for i=1,5 do
            icon = self.m_leftIconTab["icon"..i]
            if icon~=nil then
                
                if icon.getPositionX~=iconX then
                    icon:setPosition(iconX,iconY)
                end
                if resetIconX == true then
                    iconX=iconX- G_getLS(80,100)
                end
                if visible~=nil then
                    icon:setVisible(visible)
                end
            end
        end
    end
end

--将左边图标按钮折叠
function mainUI:foldLeftAndRightIcons()
    local rightIconNum = 0
    local rightCostTime = 0
    if self.m_rightTopIconTab then
        local icon = nil
        for i=1,18 do
            icon = self.m_rightTopIconTab["icon"..i]
            if icon~=nil then
                rightCostTime = 0.1+rightIconNum*0.1
                self:foldOneLeftOrRightIcon(2,icon,i,self.m_rightTopIconPosX,self.m_rightTopIconPosY,rightCostTime)
                rightIconNum = rightIconNum + 1
            end
        end
    end
    
    local leftIconNum = 0
    local leftCostTime = 0
    if self.m_leftIconTab then
        local icon = nil
        for i=1,5 do
            icon = self.m_leftIconTab["icon"..i]
            if icon ~= nil then
                leftCostTime = 0.1+leftIconNum*0.1
                self:foldOneLeftOrRightIcon(1,icon,i,self.m_leftIconPosX,self.m_leftIconPosY,leftCostTime)
                leftIconNum = leftIconNum + 1
            end
        end
    end
    local maxTime = math.max(leftCostTime,rightCostTime)
    if maxTime > 0 then
        return maxTime+0.1,rightIconNum+leftIconNum
    end
    return 0,rightIconNum+leftIconNum
end

function mainUI:foldOneLeftOrRightIcon(leftOrRightFlag,icon,index,iconX,iconY,moveTime)
    if icon~=nil then
        --光圈
        local metalSp=tolua.cast(icon:getChildByTag(10101),"CCSprite")
        if metalSp ~= nil then
            if leftOrRightFlag == 1 then
                metalSp:removeFromParentAndCleanup(true)
                metalSp = nil

                self.m_leftIconTab["flicker"..index] = nil
                self.m_leftIconTab["flickerFlag"..index] = true
            elseif leftOrRightFlag == 2 then
                metalSp:removeFromParentAndCleanup(true)
                metalSp = nil

                self.m_rightTopIconTab["flicker"..index] = nil
                self.m_rightTopIconTab["flickerFlag"..index] = true
            end
        end

        local function hideAll()
            local txtLb = tolua.cast(icon:getChildByTag(1),"CCLabelTTF")
            if txtLb ~= nil then
                txtLb:setVisible(false)
            end

            local newsIcon = tolua.cast(icon:getChildByTag(10),"LuaCCScale9Sprite")
            if newsIcon ~= nil then
               newsIcon:setVisible(false)
            end
            
            --下面开始进入特殊化处理
            if leftOrRightFlag == 2 then         
                if index == 1 then
                    local buttonInvite = tolua.cast(icon:getChildByTag(11),"CCMenuItemSprite")
                    if buttonInvite then
                        local facebookLabel = tolua.cast(buttonInvite:getChildByTag(12),"CCLabelTTF")
                        if facebookLabel then
                            facebookLabel:setVisible(false)
                        end
                    end
                elseif index == 3 or index == 8 then--在线奖励、战力暴增
                    local timeBg = tolua.cast(icon:getChildByTag(2),"CCMenuItem")
                    if timeBg ~= nil then
                       timeBg:setVisible(false)
                    end
                elseif index == 4 or index == 9 then
                    local clickArea = tolua.cast(icon:getChildByTag(11),"LuaCCSprite")
                    if clickArea ~= nil then
                       clickArea:setVisible(false)
                    end
                end
            end

            icon:setPosition(ccp(iconX + self.m_changePosXWhenIconsHide,iconY))--移到屏幕外
        end
        
        local moveTo=CCMoveTo:create(moveTime,CCPointMake(iconX,iconY))
        local fadeOut = CCFadeOut:create(0.1)
        local callFunc=CCCallFuncN:create(hideAll)
        local acArr=CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(fadeOut)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        icon:runAction(seq)                
    end
end

--将左边图标按钮折叠
function mainUI:unFoldLeftAndRightIcons()
    local leftIconNum = 0
    local leftCostTime = 0
    if self.m_leftIconTab then
        local iconX = self.m_leftIconPosX
        local iconY = self.m_leftIconPosY
        local icon = nil
        for i=1,5 do
            icon = self.m_leftIconTab["icon"..i]
            if icon~=nil then
                leftCostTime = 0.1+leftIconNum*0.1
                self:unFoldOneLeftOrRightIcon(1,icon,i,iconX,iconY,leftCostTime)
                leftIconNum = leftIconNum + 1
                iconX=iconX-G_getLS(80,100)
            end
        end
    end
    
    local rightIconNum = 0
    local rightCostTime = 0
    if self.m_rightTopIconTab then
        local iconX = self.m_rightTopIconPosX
        local iconY = self.m_rightTopIconPosY
        local icon = nil
        for i=1,18 do
            icon = self.m_rightTopIconTab["icon"..i]
            if icon~=nil then
                rightCostTime = 0.1+rightIconNum*0.1
                self:unFoldOneLeftOrRightIcon(2,icon,i,iconX,iconY,rightCostTime)
                rightIconNum = rightIconNum + 1
                iconX = iconX - G_getLS(80,100)
            end
        end
    end
    local maxTime = math.max(leftCostTime,rightCostTime)
    if maxTime > 0 then
        return maxTime+0.1
    end
    return 0
end

function mainUI:unFoldOneLeftOrRightIcon(leftOrRightFlag,icon,index,iconX,iconY,moveTime)
    if icon~=nil then
        icon:setPosition(ccp(icon:getPositionX() - self.m_changePosXWhenIconsHide,iconY))--先回到屏幕内
        local function showAll()
            --光圈
            local metalSp=tolua.cast(icon:getChildByTag(10101),"CCSprite")
            if metalSp==nil then
                if leftOrRightFlag == 1 and self.m_leftIconTab["flicker"..index] == nil and self.m_leftIconTab["flickerFlag"..index] == true then
                    self.m_leftIconTab["flicker"..index] = G_addFlicker(icon,1/(self.m_iconScaleX/2),1/(self.m_iconScaleY/2))
                    self.m_leftIconTab["flickerFlag"..index] = nil
                elseif leftOrRightFlag == 2 and self.m_rightTopIconTab["flicker"..index] == nil and self.m_rightTopIconTab["flickerFlag"..index] == true then
                    self.m_rightTopIconTab["flicker"..index] = G_addFlicker(icon,1/(self.m_iconScaleX/2),1/(self.m_iconScaleY/2))
                    self.m_rightTopIconTab["flickerFlag"..index] = nil
                end
            end

            local txtLb = tolua.cast(icon:getChildByTag(1),"CCLabelTTF")
            if txtLb~=nil then
                txtLb:setVisible(true)
            end

            local newsIcon = tolua.cast(icon:getChildByTag(10),"LuaCCScale9Sprite")
            if newsIcon ~= nil then
               newsIcon:setVisible(true)
            end

            --下面开始进入特殊化处理
            if leftOrRightFlag == 2 then
                if index == 1 then
                    local buttonInvite = tolua.cast(icon:getChildByTag(11),"CCMenuItemSprite")
                    if buttonInvite then
                        local facebookLabel = tolua.cast(buttonInvite:getChildByTag(12),"CCLabelTTF")
                        if facebookLabel then
                            facebookLabel:setVisible(true)
                        end
                    end
                elseif index == 3 or index == 8 then
                    local timeBg = tolua.cast(icon:getChildByTag(2),"LuaCCScale9Sprite")
                    if timeBg ~= nil then
                       timeBg:setVisible(true)
                    end
                elseif index == 4 or index == 9 then
                    local clickArea = tolua.cast(icon:getChildByTag(11),"LuaCCSprite")
                    if clickArea ~= nil then
                       clickArea:setVisible(true)
                    end
                end
            end
        end
        local moveTo=CCMoveTo:create(moveTime,CCPointMake(iconX,iconY))
        local fadeIn = CCFadeIn:create(0.1)
        local callFunc=CCCallFuncN:create(showAll)
        local acArr=CCArray:create()
        acArr:addObject(moveTo)
        acArr:addObject(fadeIn)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        icon:runAction(seq)
    end
end

--第二行是否有图标
function mainUI:checkIfHasRightIcons()
    if self.m_rightTopIconTab then
        local icon = nil
        for i=1,18 do
            icon = self.m_rightTopIconTab["icon"..i]
            if icon~=nil then
                return true
            end
        end
    end
    return false
end

-- 右上角按钮（首充奖励按钮、在线礼包和facebook 好友列表按钮）
function mainUI:resetRightTopIconPos()
    
end

-- 设置转圈动画可见
function mainUI:resetLeftFlicker(isVisible)
    if self.m_leftIconTab then
        for i=2,10 do
            if self.m_leftIconTab["flicker"..i]~=nil and tolua.cast(self.m_leftIconTab["flicker"..i], "CCSprite") then
                self.m_leftIconTab["flicker"..i]:setVisible(isVisible)
            end
        end
    end
    if self.m_rightTopIconTab then
        for i=1,18 do
            if self.m_rightTopIconTab["flicker"..i]~=nil then
                self.m_rightTopIconTab["flicker"..i]:setVisible(isVisible)
            end
        end
    end
end

-- 刷新战争事件，显示相关的按钮 优先级：敌军来袭=3 出征=2 协防=1
function mainUI:showTravelIcon()
    local iconBg = "Icon_BG.png"
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        iconBg = "mainUiLeft_iconBg.png"
    end
    -- 当前战争事件按钮显示图标
    local showPicName = ""
    -- 获取敌军来袭数据  isArrive=到达剩余时间 attackerName=攻击者名字
    local isArrive,attackerName=enemyVoApi:enemyArrive()
    -- 出征数据
    local travelTimeTab=attackTankSoltVoApi:getLeftTimeAll()
    -- 获取协防数据
    local helpDefendVo=helpDefendVoApi:getTimeLeast()
    local showIcon = true
    local showFlag = 0
    -- 发现敌军来袭
    if isArrive>0 then
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            showPicName = "mainUiLeft_warn.png"
        else
            showPicName = "main_ui_queue_warn.png"
        end
        showFlag = 1
    -- 发现出征事件
    elseif travelTimeTab~=nil and SizeOfTable(travelTimeTab)>0 then
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            showPicName = "mainUiLeft_attack.png"
        else
            showPicName = "main_ui_queue_attack.png"
        end
        showFlag = 2
    -- 发现协防事件
    elseif helpDefendVo and helpDefendVo.time then
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            showPicName = "mainUiLeft_help.png"
        else
            showPicName = "main_ui_queue_help.png"
        end
        showFlag = 3
    -- 不显示
    else
        showIcon = false
    end
    if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==1 then
        showIcon = false
    end
    if showIcon==true then
        if self.m_travelSp~=nil then
            -- 需要更换图片
            if showFlag~=self.m_travelFlag then
                local iconBg = CCSprite:createWithSpriteFrameName(iconBg)
                -- 记录之前的size
                local bgWidth = iconBg~=nil and iconBg:getContentSize().width or 78
                -- 更换图片
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(showPicName)
                if frame then
                    self.m_travelSp:setDisplayFrame(frame)
                end
                -- 恢复size
                self.m_travelSp:setScale(bgWidth/self.m_travelSp:getContentSize().width)
                -- 更新战争事件的flag
                self.m_travelFlag = showFlag
            end
            -- 如果当前没显示，则显示战争事件的图标
            if self.m_travelSp:isVisible()~=showIcon then
                self.m_travelSp:setVisible(showIcon)
                if self.m_menuToggleSmall:getSelectedIndex()==1 then
                    local index = SizeOfTable(self.m_luaSpTab)
                    self.m_travelSp:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-index*self.m_skillHeigh-index*self.m_dis-self.m_dis))
                else
                    self.m_travelSp:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-78-2))
                end
            end
            local hasEnemyNum = tonumber(enemyVoApi:getEnemyNum())
            local attackSlotNum = SizeOfTable(travelTimeTab)
            local helpDefendNum = tonumber(helpDefendVoApi:getHelpDefendNum())
            -- 如果有一种事件数量改变，就显示闪动边框
            if self.m_hasEnemyNum~=hasEnemyNum then
                if isArrive>0 then
                    PlayEffect(audioCfg.attack_alert)
                end
            end
            if (self.m_hasEnemyNum~=hasEnemyNum) or (self.m_attackSoltNum~=attackSlotNum) or (self.m_helpDefendNum~=helpDefendNum) then
                -- -- 判断是否触发提示箭头
                -- local warEventGuideNum = CCUserDefault:sharedUserDefault():getStringForKey(G_local_warEventGuideNum)
                -- if warEventGuideNum==nil or warEventGuideNum=="" then
                --     -- 没有提示过，则标记为0
                --     CCUserDefault:sharedUserDefault():setStringForKey(G_local_warEventGuideNum,0)
                --     warEventGuideNum = 0
                -- end
                -- warEventGuideNum = tonumber(warEventGuideNum)
                -- -- 提示次数累计
                -- warEventGuideNum = warEventGuideNum + 1
                -- if warEventGuideNum <= 100 then
                    
                    local iconBorderSp = tolua.cast(self.m_travelSp:getChildByTag(10801),"CCSprite")
                    if iconBorderSp==nil then
                        local function nilFunc()
                          -- body
                        end
                        -- 图标加亮边框
                        iconBorderSp = LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),nilFunc)
                        if iconBorderSp then 
                            -- +15是离图标边框的距离
                            iconBorderSp:setContentSize(CCSizeMake(self.m_travelSp:getContentSize().width+15,self.m_travelSp:getContentSize().height+15))
                            iconBorderSp:setAnchorPoint(ccp(0.5,0.5))
                            iconBorderSp:setTag(10801)
                            iconBorderSp:setPosition(getCenterPoint(self.m_travelSp))
                            iconBorderSp:setOpacity(0)
                            self.m_travelSp:addChild(iconBorderSp,1)
                            -- 闪烁动画
                            local fadeIn = CCFadeIn:create(0.5)
                            local fadeOut = CCFadeOut:create(0.5)
                            local fadeSeq = CCSequence:createWithTwoActions(fadeIn,fadeOut)
                            local repeatByTimes = CCRepeat:create(fadeSeq,5)
                            local function removeSelfFunc()
                                if iconBorderSp then
                                    iconBorderSp:removeFromParentAndCleanup(true)
                                    iconBorderSp = nil
                                end
                            end
                            local callBakc = CCCallFunc:create(removeSelfFunc)
                            local seq = CCSequence:createWithTwoActions(repeatByTimes,callBakc)
                            iconBorderSp:runAction(seq)
                        end
                    end
                    
            end
            self.m_hasEnemyNum=hasEnemyNum
            self.m_attackSoltNum=attackSlotNum
            self.m_helpDefendNum=helpDefendNum
        end
    else
        -- 隐藏战争事件快捷键
        if self.m_travelSp and self.m_travelSp:isVisible()~=showIcon then
            self.m_travelSp:setVisible(showIcon)
            if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==0 then
                self.m_travelSp:setPosition(self.m_pointLuaSp)
            else
                self.m_travelSp:setPosition(ccp(-9999,-9999))
            end
            -- 更新标记
            self.m_hasEnemyNum = tonumber(enemyVoApi:getEnemyNum())
            self.m_attackSoltNum = SizeOfTable(travelTimeTab)
            self.m_helpDefendNum = tonumber(helpDefendVoApi:getHelpDefendNum())
        end
    end
end

-- 用于添加Buff图标 By:刘蓬勃 date:2015年4月1日
function mainUI:addBuffIcon()

  -- 添加精灵触摸方法
  local function touchLuaSp()
    require "luascript/script/game/scene/gamedialog/buffStateDialog"
    local vrd=buffStateDialog:new()
    local vd = vrd:init(4)
  end

  -- 创建table，将sid作为key存储icon的名字
  local buffNameTab = {}
  -- 遍历所有图标名字
  require "luascript/script/config/gameconfig/buffCfg"
  for k,v in pairs(buffCfg) do
    buffNameTab[v.propId] = v.icon
  end

  -- 统计多少个状态，用于计算x坐标
  local buffCount = self.m_luaSpBuff:getChildrenCount()
  for k,v in pairs(useItemSlotVoApi:getAllSlots()) do

    -- 判断是否已经存在buff
    if self.m_luaSpBuff:getChildByTag(v.id) then
      -- 如果已经有，则不再添加
    else
      -- 创建buff图标
      local buffSprite = LuaCCSprite:createWithSpriteFrameName(buffNameTab[tostring(v.id)],touchLuaSp)
      if buffSprite then
        -- 与m_luaSpBuff一样，左下角为锚点
        buffSprite:setAnchorPoint(ccp(0,0))
        local buffScaleX=self.m_luaSpBuff:getContentSize().width/buffSprite:getContentSize().width
        local buffScaleY=self.m_luaSpBuff:getContentSize().height/buffSprite:getContentSize().height
        buffSprite:setScaleX(buffScaleX)
        buffSprite:setScaleY(buffScaleY)
        buffSprite:setPosition(self.m_luaSpBuff:getContentSize().width+self.m_luaSpBuff:getContentSize().width*buffCount+buffCount,0)
        buffSprite:setTag(v.id)
        self.m_luaSpBuff:addChild(buffSprite,1)
        buffSprite:setTouchPriority(-21)
        -- buff数量+1
        buffCount = buffCount+1
      end

      
    end
  end

end

-- 用于删除Buff图标 By:刘蓬勃 date:2015年4月1日 
function mainUI:deleteBuffIcon()
  if self.m_luaSpBuff:getChildrenCount() > 0 then
    -- 获得所有buff图标的CCArray
    local array = self.m_luaSpBuff:getChildren()
    -- CCArray长度 下标从0开始，所以长度-1
    local arrayLen = array:count()-1
    -- 遍历CCArray
    for i=arrayLen,0,-1 do
      local sprite = tolua.cast(array:objectAtIndex(i), "CCSprite")
      if useItemSlotVoApi:getSlotById(sprite:getTag()) == nil then
        self.m_luaSpBuff:removeChild(sprite,true)
      end
    end
  end
end

-- 每个tick刷新Buff图标 检测buff增加还是减少 By:刘蓬勃 date:2015年4月1日
function mainUI:refreshBuffIcon()
  -- buff图标队列长度
  local buffCountOfQueue = useItemSlotVoApi:getNumByState1() + useItemSlotVoApi:getNumByState2()
  -- 当前已经加入到主界面的buff图标
  local havedBuffCount = self.m_luaSpBuff:getChildrenCount()
  -- 如果已经有的少于队列长度，则添加buff图标
  if havedBuffCount < buffCountOfQueue then
    self:addBuffIcon()
  elseif havedBuffCount > buffCountOfQueue then
    self:deleteBuffIcon()
  end
  -- 统计多少个状态，用于计算x坐标
  local buffCount = 0
  --[[ 实现：buff图标在剩余时间小于finalTime的时刻开始一闪一闪的 ]]
  -- 检测是否有buff结束了，结束前开始闪烁
  -- 设置buff的剩余时间少于finalTime时，开始闪烁
  local finalTime = 60
  -- 设置每闪烁一次需要多少秒
  local blinkTime = 1
  -- 设置buff闪烁的频率，即每秒闪烁多少次
  local blinkRate = 1 / blinkTime
  for k,v in pairs(useItemSlotVoApi:getAllSlots()) do
    -- 获得buff图标
    local buffSprite = tolua.cast(self.m_luaSpBuff:getChildByTag(v.id),"CCSprite")
    -- 获得buff剩余时间
    local leftTime = useItemSlotVoApi:getLeftTimeById(v.id)
    if buffSprite then
      -- 刷新buff图标的坐标
      buffSprite:setPosition(self.m_luaSpBuff:getContentSize().width+self.m_luaSpBuff:getContentSize().width*buffCount+buffCount,0)
      buffCount = buffCount+1
      if leftTime <= finalTime then
        -- buff剩余时间少于finalTime，开始闪烁
        local fadeOut = CCFadeTo:create(blinkRate/2,60)
        local fadeIn = CCFadeTo:create(blinkRate/2,230)
        local blinkAction = CCSequence:createWithTwoActions(fadeOut,fadeIn)
        -- 无限闪烁，等待精灵被removeChild
        buffSprite:runAction(CCRepeatForever:create(blinkAction))
      else
        -- buff时间多于finalTime，停止任何动画
        buffSprite:stopAllActions()
      end
    end
  end
end

-- 更新Buff状态
function mainUI:refreshBuffState()
    if self.m_luaSpBuff == nil then
       do
         return
       end
    end
    local outViewPoint = CCPointMake(-999,-999)
    local xOff = 0
    local yOff = 0
    local spaceW =  G_getW(self.m_luaSpBuff,true)--self.m_luaSpBuff:getContentSize().width 
    if base.newMainUi==1 then
        xOff = 4
        yOff = -54
    end
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        spaceW =  self.m_luaSpBuff:getContentSize().width
    end
    local point1 =ccp(spaceW+xOff+xOff,yOff)
    local point2 =ccp((spaceW+xOff)*2+xOff,yOff)
    local point3 =ccp((spaceW+xOff)*3+xOff,yOff)
    local point4 =ccp((spaceW+xOff)*4+xOff,yOff)
    if useItemSlotVoApi:getSlotById(14)==nil  then
        self.m_luaSpBuffSp1:setVisible(false)
    else
        self.m_luaSpBuffSp1:setVisible(true)
    end
    if useItemSlotVoApi:isShowState3()==false then
        self.m_luaSpBuffSp2:setVisible(false)
    else
        self.m_luaSpBuffSp2:setVisible(true)
    end
    if useItemSlotVoApi:getNumByState1()==0 then
        self.m_luaSpBuffSp3:setVisible(false)
    else
        self.m_luaSpBuffSp3:setVisible(true)
    end
    require("luascript/script/game/gamemodel/activity/acSjhx2VoApi")
    if acShjx2VoApi:getCurBuff() == nil then
        self.m_luaSpBuffSp4:setVisible(false)
    else
        self.m_luaSpBuffSp4:setVisible(true)
    end


	require("luascript/script/game/gamemodel/seaDrillWar/seaDrillWarVoApi")
    if seaDrillWarVoApi:getData("buff") == nil then
        self.m_luaSpBuffSp5:setVisible(false)
        self.m_luaSpBuffSp6:setVisible(false)
    else
        self.m_luaSpBuffSp5:setVisible(false)
        self.m_luaSpBuffSp6:setVisible(false)
        local buff = seaDrillWarVoApi:getData("buff")
        for k,v in pairs(buff) do
            if k == "b3" and v[2] > base.serverTime then
                self.m_luaSpBuffSp5:setVisible(true)
            end
            if k == "b91" and v[2] > base.serverTime then
                self.m_luaSpBuffSp6:setVisible(true)
            end
        end
    end

    if shipFormationVoApi and shipFormationVoApi:isOpen2() and shipFormationVoApi:isShowProduceIcon()==true then
        self.m_luaSpBuffSp7:setVisible(true)
    else
        self.m_luaSpBuffSp7:setVisible(false)
    end
    
    self.m_luaSpBuffSp1:setPosition(outViewPoint)
    self.m_luaSpBuffSp2:setPosition(outViewPoint)
    self.m_luaSpBuffSp3:setPosition(outViewPoint)
    self.m_luaSpBuffSp4:setPosition(outViewPoint)
    self.m_luaSpBuffSp5:setPosition(outViewPoint)
    self.m_luaSpBuffSp6:setPosition(outViewPoint)

   
    local buffSpList = {}
    for i=1,7,1 do
        if self["m_luaSpBuffSp"..i]:isVisible() == true then
            table.insert(buffSpList,self["m_luaSpBuffSp"..i])
        end
    end
    for k,v in pairs(buffSpList) do
        v:setPosition((spaceW+xOff)*k+xOff,yOff)
    end
   
    -- if self.m_luaSpBuffSp1:isVisible()==true then
    --     self.m_luaSpBuffSp1:setPosition(point1)
    --     if self.m_luaSpBuffSp2:isVisible()==true then
    --         self.m_luaSpBuffSp2:setPosition(point2)
    --         if self.m_luaSpBuffSp3:isVisible()==true then
    --             self.m_luaSpBuffSp3:setPosition(point3)
    --             self.m_luaSpBuffSp4:setPosition(point4)
    --         else
    --             self.m_luaSpBuffSp4:setPosition(point3)
    --         end
    --     else
    --         if self.m_luaSpBuffSp3:isVisible()==true then
    --             self.m_luaSpBuffSp3:setPosition(point2)
    --             self.m_luaSpBuffSp4:setPosition(point3)
    --         else
    --             self.m_luaSpBuffSp4:setPosition(point2)
    --         end
    --     end
    -- else
    --     if self.m_luaSpBuffSp2:isVisible()==true then
    --         self.m_luaSpBuffSp2:setPosition(point1)
    --         if self.m_luaSpBuffSp3:isVisible()==true then
    --             self.m_luaSpBuffSp3:setPosition(point2)
    --             self.m_luaSpBuffSp4:setPosition(point3)
    --         else
    --             self.m_luaSpBuffSp4:setPosition(point2)
    --         end
    --     else
    --         if self.m_luaSpBuffSp3:isVisible()==true then
    --             self.m_luaSpBuffSp3:setPosition(point1)
    --             self.m_luaSpBuffSp4:setPosition(point2)
    --         else
    --             self.m_luaSpBuffSp4:setPosition(point1)
    --         end
    --     end
    -- end

end


function mainUI:setLastChat(update)
    -- 一整条信息在X轴上的整体偏移量
    local chatInfoRightDiff = 45
    local sizeSp=36
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        chatInfoRightDiff = 15 + 110
        sizeSp = 32
    end
    if chatVoApi:getHasNewT0Data()==true or update == true then
        local chatVo=chatVoApi:getLast(1)
        if chatVo and chatVo.subType then
            local isGm = false
            if GM_UidCfg and GM_UidCfg[chatVo.sender] == 1 then
                 isGm = true
            end
            local typeStr,color,icon=chatVoApi:getTypeStr(chatVo.subType,nil,isGm)
          
            local params = chatVo.params
            local iconSp
            if params and params.pic ~= nil and params.pic ~= "" then
                local pic = params.pic
                if chatVo.sender==playerVoApi:getUid() then
                    pic = playerVoApi:getPic()
                end
                iconSp = playerVoApi:getPlayerPhotoSpById(pic)--新版人物头像
            end

            if params.fudai and params.fudaiTs then
                self:showLuckyBagTips(1)
            end 
            
            if icon and self.m_chatBg then
                if self.m_labelLastType then
                    self.m_labelLastType:removeFromParentAndCleanup(true)
                    self.m_labelLastType=nil
                end
                if iconSp then
                    self.m_labelLastType = iconSp
                else
                    self.m_labelLastType = CCSprite:createWithSpriteFrameName(icon)
                end
                local typeScale=sizeSp/self.m_labelLastType:getContentSize().width
                self.m_labelLastType:setAnchorPoint(ccp(0.5,0.5))
                self.m_labelLastType:setPosition(ccp(chatInfoRightDiff+sizeSp/2,self.m_chatBg:getContentSize().height/2))
                self.m_chatBg:addChild(self.m_labelLastType,2)
                self.m_labelLastType:setScale(typeScale)
            end         
            local nameStr=chatVoApi:getNameStr(chatVo.type,chatVo.subType,chatVo.senderName,chatVo.reciverName,chatVo.sender,chatVo.reciver)
            if nameStr~=nil and nameStr~="" and chatVo.type<=3 and chatVo.contentType~=3 then
                nameStr=nameStr..":"
                if self.m_labelLastName then
                    self.m_labelLastName:setString(nameStr)
                    if color then
                        self.m_labelLastName:setColor(color)
                    end
                else
                    self.m_labelLastName=GetTTFLabel(nameStr,G_t5)
                    self.m_labelLastName:setAnchorPoint(ccp(0,0.5))
                    self.m_labelLastName:setPosition(ccp(chatInfoRightDiff+sizeSp,self.m_chatBg:getContentSize().height/2))
                    self.m_chatBg:addChild(self.m_labelLastName,2)
                    if color then
                        self.m_labelLastName:setColor(color)
                    end
                end
                if isGm==false and params.masterMark==1 then
                    self.m_labelLastName:setColor(G_PropertyColor23)
                end
            end
            
            local message=chatVo.content
            if(base.ifChatTransOpen==1 and chatVo.showTranslate==true and chatVo.translateContent and chatVo.translateContent[G_getCurChoseLanguage()])then
                message=chatVo.translateContent[G_getCurChoseLanguage()]
            end
            if message==nil then
                message=""
            end
            if chatVo.params and chatVo.params.boatRaceShare==true then
                message = getlocal("boatRace_title").."..."
            end
            local msgFont=nil
              --处理ios表情在安卓不显示问题
            if G_isIOS()==false then
                if platCfg.platCfgSameServerWithIos[G_curPlatName()] then
                    local tmpTb={}
                    tmpTb["action"]="EmojiConv"
                    tmpTb["parms"]={}
                    tmpTb["parms"]["str"]=message
                    local cjson=G_Json.encode(tmpTb)
                    message=G_accessCPlusFunction(cjson)
                    msgFont=G_EmojiFontSrc
                end
            end

            local xPos=sizeSp + chatInfoRightDiff
            if self.m_labelLastName and chatVo.type<=3 then
                if chatVo.contentType==3 then
                    self.m_labelLastName:setString("")
                else
                    xPos=xPos+self.m_labelLastName:getContentSize().width
                end
            end
            if self.m_labelLastMsg then
                self.m_labelLastMsg:setString(message)
                if msgFont then
                    self.m_labelLastMsg:setFontName(msgFont)
                end
            else
                self.m_labelLastMsg=GetTTFLabelWrap(message,G_t5,CCSizeMake(self.m_chatBg:getContentSize().width-100,35),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter,msgFont)
                self.m_labelLastMsg:setAnchorPoint(ccp(0,0.5))
                self.m_labelLastMsg:setPosition(ccp(xPos,self.m_chatBg:getContentSize().height/2))
                self.m_chatBg:addChild(self.m_labelLastMsg,2)
            end
            local chatBtnNeedWidth = 50
            if G_getCurChoseLanguage()=="ar" then
                chatBtnNeedWidth = 90
            end
            self.m_labelLastMsg:setDimensions(CCSize(self.m_chatBg:getContentSize().width-xPos-chatBtnNeedWidth,40))
            if (chatVo.contentType and chatVo.contentType==2) or (params.redBag and params.redBagTs) then --战报
                self.m_labelLastMsg:setColor(G_ColorYellow)--ccc3(246, 235, 0)
            else
                self.m_labelLastMsg:setColor(color)
            end
            if isGm==false and params.masterMark==1 then
                self.m_labelLastMsg:setColor(G_PropertyColor23)
            end
            self.m_labelLastMsg:setPosition(ccp(xPos,self.m_chatBg:getContentSize().height/2))
        end
        chatVoApi:setNoNewT0Data()
    end
end

function mainUI:changeToMyPort()
    sceneController:changeSceneByIndex(0)
    if self.m_menuToggle then
        self.m_menuToggle:setSelectedIndex(0)
    end
    self:changeMainUI(0)
end

function mainUI:changeToWorld()
    if tonumber(playerVoApi:getPlayerLevel())<3 and tonumber(playerVoApi:getMapX())==-1 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("worldSceneWillOpenDesc"),28)
        do
            self:changeToMyPort()
            do return false end
        end

    end

    sceneController:changeSceneByIndex(2)
    if self.m_menuToggle then
        self.m_menuToggle:setSelectedIndex(1)
    end
    self:changeMainUI(2)
    return true
end

function mainUI:changeToMainLand()

    sceneController:changeSceneByIndex(0)
    if self.m_menuToggle then
        self.m_menuToggle:setSelectedIndex(0)
    end
    self:changeMainUI(0)
end


function mainUI:destroySelf()

    mainUI=nil;

end

function mainUI:showAndHideIcons(param)
    if param == 0 then
        if self.officialWebsiteBtn then
            self.officialWebsiteBtn:setPosition(G_VisibleSizeWidth-20,220)
            self.officialWebsiteBtn:setVisible(true)
        end
    elseif param == 2 then
        if self.officialWebsiteBtn then
            self.officialWebsiteBtn:setPosition(9999,9999)
            self.officialWebsiteBtn:setVisible(false)
        end
    end
end

function mainUI:changeMainUI(sceneIndex)--0:切换到基地 2:切换到世界
    self:showAndHideIcons(sceneIndex) 
    require "luascript/script/componet/tipDialog"
    local mainBaseSkinId = baseSkinVoApi:getUseSkinId()
    --print("mainBaseSkinId=====",mainBaseSkinId)
    if sceneIndex==0 then  --港口
        if self.chapterTaskBtn then
            self.chapterTaskBtn:setAnchorPoint(ccp(0.5,0.5))
            self.chapterTaskBtn:setVisible(true)
        end
        self:refreshTowerMissionBtnPos()
        if self.hcgcBtn then
            self.hcgcBtn:setAnchorPoint(ccp(0.5,0.5))
            self.hcgcBtn:setVisible(true)
        end

          self.mySpriteWorld:setPosition(0,999333);
          self.mySpriteMain:setPosition(0,G_VisibleSizeHeight);
          self.mySpriteMain:setVisible(true)
            local yOff = 0
            if base.newMainUi==1 then
                yOff = -10
            end
            if self.guideGirl then
                self.guideGirl:setVisible(true)
                self.guideGirl:setPosition(ccp(50,G_VisibleSizeHeight-225+yOff))
            end
            yOff = 0
            tipDialog:showTipsBar(self.myUILayer,ccp(320,G_VisibleSizeHeight+46),ccp(320,G_VisibleSizeHeight-130+yOff),getlocal("window1"),100,11);
          
          if self.m_directSign~=nil then
              -- 切换到基地，删除方向标
              self.myUILayer:removeChild(self.m_directSign,true)
              self.m_directSign = nil
          end

          -- 显示快捷键
          self:showOrHideQuicklyBtn()
          -- 隐藏行军队列缩略面板
          self:hideFleetSlotMiniPanel()


            -- if self.btnBar3 and self.btnBar3.show then
            --     self.btnBar3:show()
            -- end

          if base.youhuaSwitch == 1 and base.switchBoom==1 and boomVoApi then
            local tips = boomVoApi.boomLowWTips or 0
            if tips >= 3 then
                local per = boomVoApi:getBoomPercent()*100
                if per < 50 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("boomLowWaring"),30)
                    boomVoApi.boomLowWTips = 0
                end
            else
                boomVoApi.boomLowWTips = tips + 1
            end
          end
          --德国设备时间显示
          if self.deviceTimeBkg then
            self.deviceTimeBkg:setVisible(true)
          end
          if mainBaseSkinId == 25 then
            -- portScene:initPortBuilding()
          end
          self:setEnemyCommingBtnPos(false)
    elseif sceneIndex==1 then --岛屿
          self.mySpriteWorld:setPosition(0,999333);
          self.mySpriteMain:setPosition(0,G_VisibleSizeHeight);
          self.mySpriteMain:setVisible(true)

          tipDialog:showTipsBar(self.myUILayer,ccp(320,G_VisibleSizeHeight+46),ccp(320,G_VisibleSizeHeight-26-150),getlocal("window2"),80,11);
    elseif sceneIndex==2 then --世界
        local state,taskCfg,step = chapterTaskVoApi:getGuideState()
        if state and state ~= "false" and (taskCfg.type == "jq31" or taskCfg.type == "jq34") then
            local guidePosX,guidePosY,havedata = worldScene:getGuidePos()
            if guidePosX then
                worldScene:focus(guidePosX,guidePosY)
            else
                if havedata ~= nil then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("taskGuide_lb_noMine"),30)
                    chapterTaskVoApi:stopCurStep()
                end
            end
        end
        if self.chapterTaskBtn then
            self.chapterTaskBtn:setAnchorPoint(ccp(20,0.5))
            self.chapterTaskBtn:setVisible(false)
        end

        if self.towerMissionBtn then
            self.towerMissionBtn:setPosition(-99999,-99999)
            self.towerMissionBtn:setVisible(false)
        end
        if self.hcgcBtn then
            self.hcgcBtn:setAnchorPoint(ccp(20,0.5))
            self.hcgcBtn:setVisible(false)
        end

        -- if self.btnBar3 and self.btnBar3.disPose then
        --     self.btnBar3:disPose()
        -- end
        --德国设备时间隐藏
          if self.deviceTimeBkg then
            self.deviceTimeBkg:setVisible(false)
          end
          if self.tipBkg then
            self.tipBkg:setVisible(false)
          end
          --self.mySpriteWorld:setPosition(0,G_VisibleSizeHeight-58);
          if self.guideGirl then
            self.guideGirl:setVisible(false)
            self.guideGirl:setPosition(ccp(0,999333))
          end

          if self.guideHelperDialogSp then
            local newLb = self.guideHelperDialogSp:getChildByTag(1)
            if newLb then
                newLb:stopAllActions()
            end
            self.guideHelperDialogSp:setVisible(false)
            self.guideHelperDialogSp:setPosition(ccp(0,999333))
          end
          self.mySpriteWorld:setPosition(0,G_VisibleSizeHeight-40);
          self.mySpriteMain:setPosition(0,G_VisibleSizeHeight+500);
          self.mySpriteMain:setVisible(false)
          tipDialog:showTipsBar(self.myUILayer,ccp(320,G_VisibleSizeHeight+46),ccp(320,G_VisibleSizeHeight-6-109),getlocal("window3"),80,11);
          -- tipDialog:showTipsBar(self.myUILayer,ccp(320,G_VisibleSizeHeight+46),ccp(320,G_VisibleSizeHeight-26-118),getlocal("window3"),80,11);
          -- 切换到世界，添加方向标
          self:addDirectionSign()
          -- 获得当前屏幕中心在世界地图的坐标
          local screenCenterPos = worldScene:getScreenPos()
          self:directSignMove(screenCenterPos)

          -- 隐藏快捷键
          self:showOrHideQuicklyBtn()
          -- 显示行军队列缩略面板
          self:showFleetSlotMiniPanel()
          if newGuidMgr:isNewGuiding()==false and self.firstOpenPlayPanel == true then
            require "luascript/script/game/scene/gamedialog/worldScenePlay/worldScenePlayDialog"
            local td=worldScenePlayDialog:new()
            local dialog=td:init(3)
            sceneGame:addChild(dialog,3)
             self.firstOpenPlayPanel = nil
          end
          if mainBaseSkinId == 25 then
            worldBaseVoApi:showBaseSkin(true)
          end

        self:setEnemyCommingBtnPos(true)
    end
    
end

function mainUI:setHide()
    self.myUILayer:setVisible(false)
end

function mainUI:isVisible()
    if self.myUILayer then
        return self.myUILayer:isVisible()
    end
    return false
end

function mainUI:setShow()
    self.myUILayer:setVisible(true)
    self:updatePlayerPhoto()
    self:tick()
end

function mainUI:disposeDelete()
    local function pbUIhandler()
    end
    self.mySpriteWorld =LuaCCSprite:createWithSpriteFrameName("worldBgTop.png",pbUIhandler)
    self.mySpriteWorld:setAnchorPoint(ccp(0,0.5));
    self.mySpriteWorld:setPosition(0,G_VisibleSizeHeight+300);
    self.myUILayer:addChild(self.mySpriteWorld,13);

end

--取名字的板子voluntary--是否是自愿改名
function mainUI:showCreateNewRole(voluntary,layNum,isUseProp,callFun)
    -- chapterTaskVoApi:stopCurStep()
    if self.isShowCreateNameDialog == true then
      do
          return
      end
    end
    G_ap("public/player/createRoleImage")
    self.isShowCreateNameDialog = true--是否正在显示创建名字面板
    local layerNum=88
    if layNum ~= nil and layNum > layerNum then
       layerNum = layNum
    end
    local function touch()
    
    end
    local posY  -- 背景上的子精灵的y坐标
    --背景
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bgPic = LuaCCSprite:createWithFileName("scene/createRole_bg.jpg", touch)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local bgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
    bgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    bgSp:setAnchorPoint(ccp(0.5,1))
    bgSp:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height))
    sceneGame:addChild(bgSp,19)
    bgSp:setTouchPriority(-(layerNum-1)*20-1);
    bgSp:setIsSallow(true)
    bgPic:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    bgPic:setScale(math.max(G_VisibleSizeWidth/bgPic:getContentSize().width,G_VisibleSizeHeight/bgPic:getContentSize().height))
    bgSp:addChild(bgPic)
    
    --标题
    posY = bgSp:getContentSize().height - 35
    local titleBg = CCSprite:createWithSpriteFrameName("createRole_nameBg.png")
    titleBg:setAnchorPoint(ccp(0.5,0.5))
    titleBg:setScaleY(0.6)
    titleBg:setPosition(ccp(G_VisibleSizeWidth/2, posY))
    bgSp:addChild(titleBg)

    local titleLb=GetTTFLabel(getlocal("createRoleTitle"),32)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(G_VisibleSizeWidth/2, posY))
    bgSp:addChild(titleLb)

    --选择区域
    local function bgAnimationSelected()
      local scaleTo=CCScaleTo:create(0.1, 1);
      local fadeOut=CCTintTo:create(0.1,255,255,255)
      local carray=CCArray:create()
      carray:addObject(scaleTo)
      carray:addObject(fadeOut)
      local spa=CCSpawn:create(carray)
      return spa;
    end
  
    local function bgAnimationSelected2()
      local scaleTo=CCScaleTo:create(0.1, 0.7);
      local fadeOut=CCTintTo:create(0.1,150,150,150)
      local carray=CCArray:create()
      carray:addObject(scaleTo)
      carray:addObject(fadeOut)
      local spa=CCSpawn:create(carray)
      return spa;
    end

    local roleType=1;
    local roleName="";
    local roleTb = {"createRole_man.png","createRole_woman.png"}
    local roleIconTb={"createRole_manIcon.png","createRole_womanIcon.png"}
    local roleIconPh={}
    local function touchPhoto(tag)
        local sp1=bgSp:getChildByTag(tag)
        local spa1=bgAnimationSelected()
        sp1:runAction(spa1)
        for k,v in pairs(roleIconPh) do
            if v:getTag()~=tag then
                local spa1=bgAnimationSelected2()
                v:runAction(spa1)
            end
        end
        roleType=tag
    end

    local allTabsLayer = {}

    local bgSize = CCSizeMake(G_VisibleSizeWidth - 100, 870)
    if G_isIphone5()==false and G_isIphoneX()==false then
        bgSize = CCSizeMake(G_VisibleSizeWidth - 100, 700)
    end
    posY = bgSp:getContentSize().height - bgSize.height - 90
    local rolePosY = posY
    for k,v in pairs(roleTb) do
        local peoperImage = CCSprite:createWithSpriteFrameName(v)        
        local tabLayer = CCLayer:create()--CCLayerColor:create(ccc4(255,0,0,100))--
        tabLayer:setContentSize(bgSize)
        local shadow = CCSprite:createWithSpriteFrameName("createRole_shadow.png")
        shadow:setAnchorPoint(ccp(0.5, 0.5))
        tabLayer:addChild(shadow)
        tabLayer:addChild(peoperImage)
        peoperImage:setAnchorPoint(ccp(0.5,0.5))
        if G_isIphone5()==false and G_isIphoneX()==false then
            peoperImage:setScale(0.8)
            shadow:setScale(1.5)
            shadow:setPosition(ccp(bgSize.width * 0.5 - 40, 100))
        else
            shadow:setScale(1.8)
            shadow:setPosition(ccp(bgSize.width * 0.5 - 40, 100))
        end
        peoperImage:setPosition(getCenterPoint(tabLayer))

        if k==1 then
            tabLayer:setVisible(true)
            tabLayer:setPosition(ccp(50,rolePosY))
        else
            tabLayer:setVisible(false)
            tabLayer:setPosition(ccp(9999,rolePosY))
        end
        bgSp:addChild(tabLayer)
        allTabsLayer[k] = tabLayer
    end

    
    -- 分页滑动
    -- 滑动之后触发页签点击

    require "luascript/script/componet/pageDialog"
    local pageLayer=pageDialog:new()
    local page=1
    local isShowBg=false
    local isShowPageBtn=true
    pageLayer:create("panelItemBg.png",bgSize,CCRect(20, 20, 10, 10),bgSp,ccp(50,posY),layerNum,page,allTabsLayer,isShowBg,isShowPageBtn,touchPhoto,nil,nil,nil,nil,nil,{"createRole_nextBtnLeft.png","createRole_nextBtnRight.png"})
    
    
    posY = posY + 135
    
    local function touchIcon(object,name,tag)
        touchPhoto(tag)
        pageLayer.page = tag
        if allTabsLayer~=nil then
          for k,v in pairs(allTabsLayer) do
              if tag==k then
                  v:setVisible(true)
                  v:setPosition(ccp(50,rolePosY))
              else
                  v:setVisible(false)
                  v:setPosition(ccp(9999,rolePosY))
              end
          end

        end
    end
    
    for k,v in pairs(roleIconTb) do
        local chSp= LuaCCSprite:createWithSpriteFrameName(v, touchIcon)--人物图片对应的图标
        if k ~= 1 then
          chSp:setScale(0.7)
          chSp:setColor(ccc3(150,150,150))
          chSp:setPosition(ccp(G_VisibleSizeWidth/2 + 40, posY))
        else
          chSp:setPosition(ccp(G_VisibleSizeWidth/2 - 40, posY))
        end
        chSp:setTouchPriority(-(layerNum-1)*20-7)
        chSp:setTag(k)
        roleIconPh[k]=chSp
        bgSp:addChild(chSp)
    end

    
    
    local function tthandler()
    
    end
    local function callBackXHandler(fn,eB,str)
        if str~=nil then
           roleName=str;
           roleName=G_stringGsub(roleName," ","")
           if self.clickHereTipLabel~=nil then
                self.clickHereTipLabel:setVisible(false)
           end
        end
    end
    --local particle = CCParticleSystemQuad:create("public/player/createRoleSmoke.plist")
    --particle:setPositionType(kCCPositionTypeGrouped)
    --particle:setAutoRemoveOnFinish(true) -- 自动移除
    --particle:setPosition(-150,posY)
    --bgSp:addChild(particle,1)

    posY = posY - 50

    

    local nameBg = LuaCCScale9Sprite:createWithSpriteFrameName("createRole_box.png",CCRect(41,57,2,1),function ( ... ) end)
    nameBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-140, 120))
    nameBg:setAnchorPoint(ccp(0.5,1))
    nameBg:setPosition(ccp(bgSp:getContentSize().width/2,posY))
    bgSp:addChild(nameBg)

    local nameBox=LuaCCSprite:createWithSpriteFrameName("createRole_writeBg.png",tthandler)
    nameBox:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2))
    nameBg:addChild(nameBox)
    
    local targetBoxLabel=GetTTFLabel("",30)
    targetBoxLabel:setAnchorPoint(ccp(0.5,0.5))
    targetBoxLabel:setPosition(getCenterPoint(nameBox))
    local customEditBox=customEditBox:new()
    local length=20
    if G_curPlatName()=="9010001" then
        length=12
    end
    customEditBox:init(nameBox,targetBoxLabel,"inputNameBg.png",nil,(-(layerNum-1)*20-2),length,callBackXHandler,nil,nil)
    local function close()
        if playerVoApi:getPlayerLevel() <= 5 then
            G_closeAllCommonDialog()
            G_closeAllSmallDialog()
            chapterTaskVoApi:stopCurStep()
            chapterTaskVoApi:setCurIdx("otherStep")
            chapterTaskGuide:toNextStep({index=1},nil,6,nil)
        end

        G_rp("public/player/createRoleImage")
        G_rj("scene/createRole_bg.jpg")
        bgSp:removeAllChildrenWithCleanup(true)
        bgSp:removeFromParentAndCleanup(true)
        bgSp = nil
        self.isShowCreateNameDialog = nil
    end
    if platCfg.platCfgShowDefaultRoleName[G_curPlatName()]==nil  then

        local tipLabel=GetTTFLabel("("..getlocal("limitLength",{12})..")",20)
        tipLabel:setAnchorPoint(ccp(0.5,1))
        tipLabel:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2 - 26))
        nameBg:addChild(tipLabel)
        -- tipLabel:setColor(ccc3(100, 198, 255))

        local clickHereTipLabel=GetTTFLabel(getlocal("clickHereInputName"),22)
        clickHereTipLabel:setAnchorPoint(ccp(0.5,0))
        clickHereTipLabel:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2 + 26))
        nameBg:addChild(clickHereTipLabel)
        clickHereTipLabel:setColor(G_ColorYellow)
        -- clickHereTipLabel:setColor(ccc3(0,204,255))

        local male1,male2,male3
        if platCfg.platCfgDefaultLocal[G_curPlatName()]=="cn" then
            male1={"阿波","阿道","阿尔","阿姆","阿诺","阿奇","阿兰","阿里","埃达","埃德","埃迪","埃尔","埃里","埃玛","埃文","埃克","艾比","艾伯","艾布","艾丹","艾德","艾登","艾尔","艾富","艾理","艾伦","艾略","艾谱","艾萨","艾塞","艾丝","艾文","艾西","爱得","爱德","爱迪","爱尔","爱格","爱莉","爱罗","爱曼","爱彼","安得","安德","安迪","安东","安格","安纳","安其","安斯","安鲁","奥布","奥德","奥尔","奥古","奥劳","奥利","奥斯","奥特","奥玛","奥朗","巴德","巴顿","巴尔","巴克","巴里","巴伦","巴罗","巴奈","巴萨","巴特","巴泽","巴古","柏得","柏德","柏格","柏塔","柏特","柏宜","拜尔","拜伦","班克","班奈","班尼","宝儿","保罗","鲍比","鲍伯","贝尔","贝克","贝齐","贝松","贝利","本恩","本杰","本森","比尔","比利","比其","彼得","毕维","毕夏","宾尔","波顿","百利","波特","波利","波文","泊里","伯顿","伯恩","伯里","伯尼","唐纳","麦克","迈克","迈科","乔治","伊格","伊夫","伊凡","詹森","利安","雷欧","雷蒙","雷克","雷纳","欧利","帕特","列得","理查","里奇","山姆","萨米","帕克","派克","特伦","伦斯","汤米","汤姆","托马","托尼","威廉","基安","安尼"}
            male2={"伯特","博格","布德","布拉","布莱","布赖","布兰","布朗","布雷","布里","布鲁","布伦","布尼","布兹","采尼","查德","查尔","达尔","达伦","达尼","大卫","戴夫","戴纳","丹尼","丹普","道格","得利","德博","德尔","德里","德维","德文","邓肯","邓多","狄克","迪得","迪恩","迪克","迪伦","迪姆","迪斯","蒂安","蒂莫","杜克","杜鲁","多夫","多洛","多明","多克","多尔","多鲁","尔德","尔特","范尼","菲比","菲蕾","菲力","菲利","菲兹","斐迪","费恩","费力","费奇","费兹","费滋","佛里","夫兰","弗德","弗恩","弗兰","弗朗","弗莉","弗罗","弗农","弗瑞","福特","富宾","富兰","盖尔","盖克","高达","高德","戈登","格吉","格拉","格里","格林","格罗","格纳","葛里","葛列","葛瑞","古斯","哈帝","哈乐","哈里","哈利","哈伦","哈瑞","哈威","海顿","海勒","海洛","海曼","亚伦","亚伯","亚当","亚克","亚瑟","尼采","尼尔","尼斯","略特","维斯","林顿","林肯","雨果","纳缇","纳德","纳茨","纳兹","雅克","约翰","约瑟","利奥","利比","马西","马克","马科","马丁","马修","罗伯","罗宾","洛克","罗杰","罗伊","蒂文","特里","莫西","伍迪","泰勒","沃伦","赛亚","瓦伦","罗科"}
            male3={"韩弗","汉克","汉斯","汉米","汉姆","汉特","赫伯","赫达","赫尔","赫瑟","亨利","华纳","霍伯","霍尔","霍根","霍华","基诺","吉伯","吉蒂","吉恩","吉罗","吉米","吉姆","吉榭","加百","加比","加尔","加菲","加里","加文","迦勒","迦利","嘉比","贾艾","贾斯","杰弗","杰克","杰奎","杰拉","杰罗","杰农","杰瑞","杰西","杰伊","捷勒","卡尔","卡萝","卡洛","卡玛","卡梅","卡斯","卡特","卡姆","凯尔","凯里","凯理","凯伦","凯撒","凯斯","凯文","凯希","凯伊","康拉","康那","康奈","康斯","考伯","考尔","柯帝","柯利","科迪","科尔","科林","科勒","科兹","克拉","克莱","克劳","克雷","克里","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇里","昆廷","拉丁","拉罕","拉里","拉斯","莱德","莱姆","莱斯","赖安","兰德","兰迪","兰斯","兰特","兰登","兰顿","兰博","劳伦","劳瑞","劳尔","雷德","斯汀","杰森","鲁斯","斯帕","斯顿","斯宾","斯图","斯坦","斯蒂","斯库","帕斯","里克","蒂斯","库克","库尔","库斯","伍兹","萨克","罗姆","佩奇","佩斯","伦特","森多","瑞恩","卢克","昆汀","缪尔","考特","肖恩","西德","西蒙","德尼","所罗","亚特","文森","凯西","索伦","泰特"}
        
        elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="tw" or (G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004")  then
              male1={"阿波","阿道","阿爾","阿姆","阿諾","阿奇","埃達","埃德","埃迪","埃爾","埃裏","埃瑪","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾爾","艾富","艾理","艾倫","艾略","艾譜","艾薩","艾塞","艾絲","艾文","艾西","愛得","愛德","愛迪","愛爾","愛格","愛莉","愛羅","愛曼","安得","安德","安迪","安東","安格","安納","安其","安斯","奧布","奧德","奧爾","奧古","奧勞","奧利","奧斯","奧特","巴德","巴頓","巴爾","巴克","巴裏","巴倫","巴羅","巴奈","巴薩","巴特","巴澤","柏得","柏德","柏格","柏塔","柏特","柏宜","拜爾","拜倫","班克","班奈","班尼","寶兒","保羅","鮑比","鮑伯","貝爾","貝克","貝齊","本恩","本傑","本森","比爾","比利","比其","彼得","畢維","畢夏","賓爾","波頓","波特","波文","伯頓","伯恩","伯裏","伯尼"}
              male2={"伯特","博格","布德","布拉","布萊","布賴","布蘭","布朗","布雷","布裏","布魯","布倫","布尼","布茲","采尼","查德","查爾","達爾","達倫","達尼","大衛","戴夫","戴納","丹尼","丹普","道格","得利","德博","德爾","德裏","德維","德文","鄧肯","狄克","迪得","迪恩","迪克","迪倫","迪姆","迪斯","蒂安","蒂莫","杜克","杜魯","多夫","多洛","多明","爾德","爾特","範尼","菲比","菲蕾","菲力","菲利","菲茲","斐迪","費恩","費力","費奇","費茲","費滋","佛裏","夫蘭","弗德","弗恩","弗蘭","弗朗","弗莉","弗羅","弗農","弗瑞","福特","富賓","富蘭","蓋爾","蓋克","高達","高德","戈登","格吉","格拉","格裏","格林","格羅","格納","葛裏","葛列","葛瑞","古斯","哈帝","哈樂","哈裏","哈利","哈倫","哈瑞","哈威","海頓","海勒","海洛","海曼"}
              male3={"韓弗","漢克","漢米","漢姆","漢特","赫伯","赫達","赫爾","赫瑟","亨利","華納","霍伯","霍爾","霍根","霍華","基諾","吉伯","吉蒂","吉恩","吉羅","吉米","吉姆","吉榭","加百","加比","加爾","加菲","加裏","加文","迦勒","迦利","嘉比","賈艾","賈斯","傑弗","傑克","傑奎","傑拉","傑羅","傑農","傑瑞","傑西","傑伊","捷勒","卡爾","卡蘿","卡洛","卡瑪","卡梅","卡斯","卡特","凱爾","凱裏","凱理","凱倫","凱撒","凱斯","凱文","凱希","凱伊","康拉","康那","康奈","康斯","考伯","考爾","柯帝","柯利","科迪","科爾","科林","科茲","克拉","克萊","克勞","克雷","克裏","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇裏","昆廷","拉丁","拉罕","拉裏","拉斯","萊德","萊姆","萊斯","賴安","蘭德","蘭迪","蘭斯","蘭特","勞倫","勞瑞"}
        elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="ko" then
                male1={"알프", "알렉", "앤드", "비네", "클라", "데이", "더글", "페르", "프랜", "프레", "가브", "지오", "길버", "그레", "헤롤", "해레", "험프", "레오", "레위", "마이", "니콜", "파트", "패트", "리차", "로버", "사무", "세바", "데오", "빈센", "비비", "월레", "월리", "아그", "안겔", "비트", "엘리", "플로", "게르", "아이", "파트", "로즈", "사비", "실베", "워니", "크로", "레아", "하데", "데메", "헤르 ", "헤스 ", "헤파", "아프", "아르", "네메", "디오", "페르", "헬리", "사투", "키벨", "유피", "넵투", "불카", "포에", "포르 ", "미네", "프시", "아우", "포세", "하 ", "데메 ", "헤 ", "헤스", "헤 ", "아폴", "아프", "아르", "네메", "디", "에", "페르", "프수", "이오스", "헬리", "셀", "레토", "사투", "키", "레이", "프", "스워", "스더", "랜", "리네", "파트", "렌스", "트루", "게르", "실", "워니", "험"}

                male2={"레", "프시", "케", "불", "누스", "워", "먼", "디", "넵투", "플루", "케", "메르", "베스", "누스", "타", "레스", "톤", "나", "카", "워드", "오스", "리시", "포에", "베누", "디아", "마르", "부스", "스", "나", "나", "시", "스", "스", "에일", "라이", "헤 ", "알리", "트", "린", "리", "아", "라", "소피", "프레", "투나", "아", "르바", "세르", "로라", "토스", "이", "로", "포르", "바", "쿠", "미네", "프로", "아우", "피드", "코스", "소스", "세포", "스", "베", "디", "마르스", "쿠리", "누스", "아나", "테", "르", "스토", "파이", "스티", "로", "테", "시", "오니", "유노", "세", "우스", "유", "테르", "레", "아", "르", "벨", "네스", "레", "바", "리루", "리시", "이", "트", "롤", "오", "디", "스타", "프레", "리"}

                male3={"드", "산더", "류", "딕트", "우드", "비드", "라스", "난드", "스", "드릭", "리엘", "프리", "트", "고리", "드", "이스", "리", "르드", "스", "클", "라스", "아", "릭", "드", "트", "엘", "스찬", "도로", "트", "안", "이스", "암", "니스", "라", "스", "자베스", "렌스", "루드", "리네", "시아", "마리", "나", "스타", "드", "노스", "테나", "스 ", "테르 ", "메스", "티아", "스 ", "디테 ", "미스 ", "시스 ", "니 ", "네 ", "오스 ", "누스 ", "레", "테르 ", "누스", "누스 ", "부스 ", "투나", "르바", "케", "로라 ", "이", "데스", "르", "메스", "티아", "스", "론", "디테", "미스", "스", "소스", "로스", "포네", "케", "피", "오스", "네", "레스", "누스", "레", "디", "오", "레고", "베스", "프리", "르드", "리", "레이", "시아", "라", "베", "드", "르"}
        elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="en" and (G_curPlatName()=="0" or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009") then
                male1={"Eden", "Uday", "Zohn", "Iris", "Leon", "Karl", "John", "Quin", "Iwan", "Zona", "Noam", "Mann", "Read", "Oria", "Juli", "Yoko", "Jose", "Zary", "Dale", "Egan", "Milo", "Gant", "Azam", "Leal", "Ewen", "Nyah", "Good", "May", "Orma", "Vico", "Dyer", "Orli", "Lee", "Kent", "Carl", "Nura", "Kyla", "Quy", "Fish", "Ivah", "Rolf", "Gale", "Rick", "Otto", "Yori", "Lyne", "Rich", "Gill", "Zaza", "Ozan", "Zack", "Vivi", "Zina", "Wall", "Berg", "Ward", "Zeus", "Goss", "Gray", "Hays", "Lake", "Fyfe", "Ora", "West", "Dye", "Evy", "Xion", "Cary", "Zion", "Yaro", "Otha", "Nix", "Vann", "Dodd", "Man", "Lea", "Iwi", "Jung", "Hart", "Dell", "Park", "Beal", "Tyus", "Amy", "Abel", "Urit", "Ugra", "Dias", "Lacy", "Cox", "Vin", "Zena", "Uma", "Yaw", "Uri", "King", "Opal", "Tuva", "Rene", "Fred", "Lara", "Rock", "Dent", "Tye", "Koch", "Kane", "Leo", "Yogi", "Eve", "Gary", "Urmi", "Orea", "Tyra", "Burr", "Fox", "Kym", "Zola", "Irma", "Vega", "Max", "Zahi", "Ive", "Fay", "Yvan", "Abe", "Volo", "Dahl", "Mark", "Izzy", "Bean", "Ewan", "Vic", "Ryon", "York", "Oron", "Ione", "Ivar", "Fynn", "Aman", "Ivo", "Oran", "Wood", "Vien", "Witt", "Linn", "Wade", "July", "Edie", "Bess", "Wise", "Tyre", "Zela", "Zak", "Paz", "Jyri", "Kirk", "Evin", "Oz", "Nora", "Dan", "Yaco", "Isai", "Fink", "Bade", "Frye", "Ion", "Kwau", "Link", "Head", "Ivey", "Iser", "Fair", "Kura", "Watt", "Ira", "Lang", "Orso", "Keen", "Viv", "Uwe", "Matt", "Ziba", "Kay", "Jack", "Ray", "Noma", "Pete", "Jean", "Ulla", "Hunt", "Kuba", "Volf", "Orla", "Rhea", "Joe", "Buzz"}
                male2={"Ynez", "Usha", "Ladd", "Hurd", "Azia", "Aza", "Lamb", "Uta", "Isis", "Kya", "Dyna", "Oren", "Noll", "Baez", "Snow", "Dutt", "Lew", "Joan", "Judd", "Bob", "Ruth", "Saul", "Hood", "Ted", "Guy", "Bart", "Mill", "Anne", "Luke", "Joel", "Sam", "Bill", "Peg", "Hutt", "Kit", "Anna", "Lyly", "Mond", "Ella", "Davy", "Evan", "Maud", "Hope", "Jane", "Tout", "Lucy", "Buck", "Vogt", "Eva", "Roy", "Dora", "Bell", "Mike", "Lena", "Toby", "Tony", "Grey", "Rhys", "Hal", "Job", "Hugh", "Wat", "Emma", "Moll", "Lynd", "More", "Lily", "Meg", "Camp", "Josh", "Bray", "Wild", "Aly", "Ben", "Fast", "Hume", "Rusk", "Holt", "Bert", "Gus", "Beck", "Whit", "Rob", "Ann", "Zia", "Burt", "Isar", "Ulan", "Bale", "Ball", "Yale", "Noa", "Pace", "Zula", "Oro", "Orlo", "Nor", "Kern", "Noe", "Kusa", "Van", "Zach", "Epps", "Gyue", "Ugo", "Bush", "Zoie", "Nomi", "Evie", "Puro", "Nyle", "Yong", "Orin", "Dean", "Yara", "Fern", "Yuri", "Roe", "Vira", "Coy", "Zita", "Uru", "Jay", "Vina", "Udo", "Lind", "Xena", "Ives", "Funk", "Finn", "Vigo", "Nola", "Cain", "Fuji", "Penn", "Ever", "Byrd", "Orel", "Wolf", "Redd", "Hawk", "Mack", "Rex", "Zeke", "Zeb", "Udit", "Able", "Katz", "Tate", "Ivy", "Conn", "Ryne", "Ezra", "Peck", "Uva", "Nya", "Zero", "Nyx", "Rice", "Hall", "Gold", "Pack", "Laws", "Zada", "Iver", "Udi", "Farr", "Una", "Land", "Kyle", "Jim", "Mayo", "Ture", "Polk", "Day", "Yael", "Jone", "Yuki", "Isa", "Ute", "Gee", "Zaki", "Ezio", "Neal", "Poe", "Yuna", "Khan", "Quim", "Yena", "Norm", "Rae", "Ware", "Winn", "Ayn", "Frey", "Neil"}
                male3={"Pugh", "Owen", "Key", "Irie", "Kuno", "Best", "Nunn", "Uria", "Vida", "Kush", "Ula", "Bury", "Lynn", "Root", "Umar", "Adam", "Yann", "Pool", "Azin", "Tom", "Aziz", "Ipo", "Kurt", "Dunn", "Burn", "Page", "Hill", "Zade", "Back", "Oved", "Mary", "Ewe", "Irit", "Zora", "Dee", "Vlad", "Howe", "Ewa", "Webb", "Kumi", "Hull", "Gage", "Ling", "Ushi", "Knox", "Turi", "Vine", "Orr", "Nona", "Nori", "Urja", "Utt", "Otis", "Nick", "Law", "Mays", "Zoe", "Earl", "Eyad", "Pike", "Maye", "Vila", "Vera", "Zeki", "Otho", "Isi", "Kerr", "Gore", "Eyal", "Will", "Sims", "Juno", "Reed", "Lysa", "Marx", "Goff", "Tam", "Oral", "Hale", "Lay", "Addy", "Zoan", "Jay", "Azad", "Ayub", "Todd", "Ori", "Juta", "Troy", "Carr", "Ufer", "Rey", "Dick", "Kemp", "Reid", "Zeno", "Long", "Glen", "Zana", "Zoey", "Orly", "Ford", "Deal", "Dana", "Urie", "Gil", "Parr", "Nuri", "Nash", "Ursa", "Lyon", "Azar", "Odom", "Zale", "Gay", "Rosa", "Uba", "Iona", "Zain", "Cash", "Fuad", "Ivan", "Duff", "Zala", "Twin", "Dane", "Bain", "Kidd", "Alva", "Zax", "Noel", "Zoya", "Rose", "Umi", "Nell", "Noah", "Drew", "Fulk", "Baer", "Eddy", "Hess", "Zaid", "Even", "Macy", "Nova", "Zac", "Kaye", "Iola", "Cyle", "Voss", "Zev", "Ring", "Vito", "Hurt", "Yana", "Kuhn", "Daly", "Hahn", "Lane", "Yule", "Irin", "Rea", "June", "Tyla", "Ull", "Pope", "Kyra", "Iram", "Yami", "Levi", "Qara", "Keys", "Orsa", "Nur", "Zea", "Mead", "Ivor", "Hare", "Hay", "Babb", "Jo", "Pate", "Bach", "Noor", "Burl", "Unna", "Levy", "Vick", "Ozzy", "Weir", "Umay", "Case", "Noga", "Isha", "Paul", "Shaw"}
            end
        local function randRoleName()
               -- clickHereTipLabel:setVisible(false)
               local orderTb={}
               local maleT=deviceHelper:getRandom()
               if maleT<=33 then
                   orderTb[1]=male1
                   orderTb[2]=male2
                   orderTb[3]=male3
               elseif  maleT>66 then
                   orderTb[1]=male3
                   orderTb[2]=male1
                   orderTb[3]=male2
               else
                   orderTb[1]=male2
                   orderTb[2]=male3
                   orderTb[3]=male1
               end

                local rand1=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
                local rand2=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
                local rand3=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
               local realName=orderTb[1][rand1==0 and 1 or rand1]..orderTb[2][rand2==0 and 1 or rand2]..orderTb[3][rand3==0 and 1 or rand3]
               roleName=realName
               targetBoxLabel:setString(realName)
        end
                
        randRoleName()

        local diceBtnSp =LuaCCSprite:createWithSpriteFrameName("DiceBtn.png",randRoleName)
        diceBtnSp:setIsSallow(true)
        diceBtnSp:setTouchPriority(-(layerNum-1)*20-21)
        diceBtnSp:setAnchorPoint(ccp(1,0.5));
        diceBtnSp:setPosition(ccp(nameBg:getContentSize().width - 15, nameBg:getContentSize().height/2))
        diceBtnSp:setScale(0.7)
        nameBg:addChild(diceBtnSp,13);
        
        posY = posY - nameBg:getContentSize().height - 60
    else
        posY = posY - nameBg:getContentSize().height - 60
        local tipLabel=GetTTFLabel(getlocal("limitLength",{12}),20)
        tipLabel:setAnchorPoint(ccp(0.5,1))
        tipLabel:setPosition(ccp(nameBg:getContentSize().width/2,nameBg:getContentSize().height/2 - 25))
        nameBg:addChild(tipLabel,2)
        tipLabel:setColor(G_ColorGreen)
    end
    local function createRole()
        local hasEmjoy=G_checkEmjoy(roleName)
        if hasEmjoy==false then
            do return end
        end
        local count=G_utfstrlen(roleName,true)
        if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(roleName)==false then
                do
                    return
                end
            end
        end
        if G_match(roleName)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_illegalCharacters"),true,layerNum+1,G_ColorRed)
            do 
                return
            end
        end
        print("roleName=",roleName)
        if string.find(roleName, ' ')~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("blankCharacter"),true,layerNum+1,G_ColorRed)
            do 
                return
            end
        end
        
        local strFisrt=G_stringGetAt(roleName,0,1)
        if tonumber(strFisrt)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("firstCharNoNum"),true,layerNum+1,G_ColorRed)
            do 
                return
            end
        end

        if roleName=="" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("nameNullCharacter"),true,layerNum+1,G_ColorRed)
            do 
                return
            end
        end

        if G_checkSwitchOpen("filterNameSwitch") == true and G_checkStrHasSpecial(roleName) == true then
            G_showTipsDialog(getlocal("roleName_checkPrompt"))
            do return end
        end
        
        local countMax =12
        if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="ar" then
            countMax = 24
        end
        if count>countMax then

            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namelengthwrong"),true,layerNum+1,G_ColorRed)
        elseif count<3 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("roleNameMinLen"),true,layerNum+1,G_ColorRed)

        else
            local function serverUserSigupHandler(fn,data)
                  local result,sData=base:checkServerData(data,false)
                  if tonumber(sData.ret)>=0 and tonumber(sData.uid)>0 then  --登记角色名,选择头像成功
                        close()
                        if callFun then
                            base:formatPlayerData(sData)
                            callFun()
                        end
                        base.isNamed = 1
                        if newGuidMgr.curBMStep~=nil then
                            newGuidMgr.curBMStep=6     
                        end

                        -- 更改玩家头像信息字段，新手引导执行下一步时会执行mainUI.setShow(),里面会updatePlayerPhoto
                        playerVo.pic = 200 + tonumber(roleType)
                        G_cancleLoginLoading()
                        playerVoApi:setPlayerName(roleName)
                        eventDispatcher:dispatchEvent("user.name.change")
                        print("新手引导：命名完成",roleName)
                        local newGuid = newGuidMgr:toNextAfterDone()
                        if newGuid == false then--非新手引导期间改名后刷新相关数据显示
                          smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("changenameTip_success"),30)
                          worldScene:updateUserName()
                          --更新军团信息
                          local selfAlliance=allianceVoApi:getSelfAlliance()
                          if selfAlliance and  tonumber(selfAlliance.leaderId) == playerVoApi:getUid() then
                              local valueTab={aid=selfAlliance.aid,leaderName=playerVoApi:getPlayerName()}
                              allianceVoApi:setSelfAlliance(valueTab) 
                          end
                        end
                        local tmpTb={}
                        tmpTb["action"]="createRoleSuc"
                        local cjson=G_Json.encode(tmpTb)
                        G_accessCPlusFunction(cjson)
                  else
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namehasbeenused"),true,layerNum+1,G_ColorRed)
                        G_cancleLoginLoading() --注册角色名失败 取消loading
                  end

            end
            G_showLoginLoading() --加loading
            if newGuidMgr.curBMStep~=nil then
                newGuidMgr.curBMStep=7     
            end
            socketHelper:userRename(roleName,200 + tonumber(roleType),serverUserSigupHandler,isUseProp)
        end
    end
    local menuItemCreate = GetButtonItem("createRole_btn.png","createRole_btnDown.png","createRole_btnDown.png",createRole,nil,getlocal("createRole"),30,10);
    
    local btnLabel = menuItemCreate:getChildByTag(10)
    btnLabel:setPosition(ccp(menuItemCreate:getContentSize().width/2,menuItemCreate:getContentSize().height/2))

    local createBtn = CCMenu:createWithItem(menuItemCreate)
    createBtn:setTouchPriority(-(layerNum-1)*20-21)
    createBtn:setPosition(ccp(bgSp:getContentSize().width/2,posY))
    bgSp:addChild(createBtn)
    
    if voluntary == true then
      local closeBtnItem = GetButtonItem("createRole_closeBtn.png","createRole_closeBtnDown.png","createRole_closeBtnDown.png",close,nil,nil,nil);
      closeBtnItem:setPosition(0, 0)
      closeBtnItem:setAnchorPoint(CCPointMake(0,0)) 
      local closeBtn = CCMenu:createWithItem(closeBtnItem)
      closeBtn:setTouchPriority(-(layerNum-1)*20-21)
      closeBtn:setPosition(ccp(bgSp:getContentSize().width - closeBtnItem:getContentSize().width, bgSp:getContentSize().height - closeBtnItem:getContentSize().height))
      bgSp:addChild(closeBtn)
    end  
end


--取名字的板子
function mainUI:showCreateNewRoleKunlun()
    --PlayEffect(audioCfg.mouseClick)
    local layerNum=8
    local function touch()
    
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)

    local bgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelBgKunlun.png",CCRect(168, 86, 10, 10),touch)
    
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    bgSp:setContentSize(rect)
    bgSp:setPosition(CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    bgSp:ignoreAnchorPointForPosition(false)
    sceneGame:addChild(bgSp,19)
    bgSp:setTouchPriority(-(layerNum-1)*20-1);
    bgSp:setIsSallow(true)
    
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    local titleLb=GetTTFLabel(getlocal("createRoleTitle"),40)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(bgSp:getContentSize().width/2,bgSp:getContentSize().height-titleLb:getContentSize().height/2-15))
    bgSp:addChild(titleLb)

    local roleType=math.random(1,6)
    local manPath1 = "public/man.png"
    local manPath2 = "public/woman.png"

    local namePath="kunlunImage/"
    if G_curPlatName()=="android360ausgoogle" then
        namePath="auImage/"
    end
    if platCfg.platNewGuideNMChose[G_curPlatName()]~=nil then
        namePath="nmImage/"
        manPath1 = "nmImage/man_1.png"
        manPath2 = "nmImage/woman_1.png"
    end
    

    local roleTb={
    {icon="photo5.png",img=namePath.."man_3.png",type=5},
    {icon="photo6.png",img=namePath.."woman_3.png",type=6},
    {icon="photo3.png",img=namePath.."man_2.png",type=3},
    {icon="photo4.png",img=namePath.."woman_2.png",type=4},
    {icon="photo1.png",img=manPath1,type=1},
    {icon="photo2.png",img=manPath2,type=2},
    }
    local function touchBg()

    end

    local spBg=LuaCCSprite:createWithFileName("public/framebtn.png",touchBg);
    local rkey = 1
    for k,v in pairs(roleTb) do
      if v.type==roleType then
         rkey=k
      end
    end
    local chSp= LuaCCSprite:createWithFileName(roleTb[rkey].img,touchBg);
    chSp:setTag(20)
    spBg:setAnchorPoint(ccp(0.5,1))
    spBg:setPosition(ccp(bgSp:getContentSize().width/2-80,bgSp:getContentSize().height-160));
    chSp:setPosition(getCenterPoint(spBg));
    spBg:addChild(chSp)
    bgSp:addChild(spBg)

    local wkuangSp = LuaCCScale9Sprite:createWithSpriteFrameName("guide_res.png",CCRect(28,28,2,2),touchBg)
    wkuangSp:setContentSize(CCSizeMake(108,100))


    local lanTb={}
    local function touch(object,name,tag)
        local sp1=bgSp:getChildByTag(tag);
        wkuangSp:setPosition(sp1:getPosition())
        sp1:setScale(1.2)
        local node = spBg:getChildByTag(20)
        node:removeFromParentAndCleanup(true)
        local chSp= LuaCCSprite:createWithFileName(roleTb[tag].img,touchBg);
        chSp:setPosition(getCenterPoint(spBg));
        chSp:setTag(20)
        spBg:addChild(chSp)
        roleType=roleTb[tag].type
        for k,v in pairs(lanTb) do
            if v:getTag()~=tag then
                v:setScale(1)
            end
        end
    end

    for k,v in pairs(roleTb) do       
       local name=roleTb[k].icon
       local chSp= LuaCCSprite:createWithSpriteFrameName(name,touch)
       chSp:setPosition(ccp(530,bgSp:getContentSize().height-70-(95*k)))
       chSp:setTag(k)
       chSp:setIsSallow(true)
       chSp:setTouchPriority(-(layerNum-1)*20-2)
       local kuangSp = LuaCCSprite:createWithSpriteFrameName("kuangKunlun.png",touchBg);
       kuangSp:setPosition(getCenterPoint(chSp))
       kuangSp:setScale(1.4)
       chSp:addChild(kuangSp)
       bgSp:addChild(chSp,2)
       if roleTb[k].type==roleType then
         wkuangSp:setPosition(chSp:getPosition())
         bgSp:addChild(wkuangSp,3)
         chSp:setScale(1.2)
       end
       lanTb[k]=chSp
   end

    

    
    local function tthandler()
    
    end
    local function callBackXHandler(fn,eB,str)
        if str~=nil then
           roleName=str;
           roleName=G_stringGsub(roleName," ","")
           if self.clickHereTipLabel~=nil then
                self.clickHereTipLabel:setVisible(false)
           end
        end
    end
    

    local nameBox=LuaCCScale9Sprite:createWithSpriteFrameName("inputNameBg.png",CCRect(70,35,1,1),tthandler)
    nameBox:setContentSize(CCSize(420,80))
    nameBox:setPosition(ccp(bgSp:getContentSize().width/2,220))
    bgSp:addChild(nameBox)
    
    local targetBoxLabel=GetTTFLabel("",30)
    targetBoxLabel:setAnchorPoint(ccp(0,0.5))
    targetBoxLabel:setPosition(ccp(10,nameBox:getContentSize().height/2))
    local customEditBox=customEditBox:new()
    local length=20
    customEditBox:init(nameBox,targetBoxLabel,"inputNameBg.png",nil,(-(layerNum-1)*20-2),length,callBackXHandler,nil,nil)

    if platCfg.platCfgShowDefaultRoleName[G_curPlatName()]==nil then
--这里开始


    local tipLabel=GetTTFLabel(getlocal("limitLength",{12}),26)
    tipLabel:setAnchorPoint(ccp(0.5,1))
    tipLabel:setPosition(ccp(bgSp:getContentSize().width/2-130,185))
    bgSp:addChild(tipLabel,2)
    tipLabel:setColor(G_ColorGreen)
    
    
    self.clickHereTipLabel=GetTTFLabel("点击这里输入名称",30)
    self.clickHereTipLabel:setAnchorPoint(ccp(0.5,0.5))
    self.clickHereTipLabel:setPosition(ccp(bgSp:getContentSize().width/2,220))
    bgSp:addChild(self.clickHereTipLabel,10)
    self.clickHereTipLabel:setColor(G_ColorYellow)

    local cannotInputLabel=GetTTFLabel(getlocal("cannotInput"),26)
    cannotInputLabel:setAnchorPoint(ccp(0,1))
    cannotInputLabel:setPosition(ccp(bgSp:getContentSize().width/2-20,185))
    bgSp:addChild(cannotInputLabel,2)
    cannotInputLabel:setColor(G_ColorGreen)
    
        local clickHereLabel=GetTTFLabel(getlocal("clickHere"),26)
    clickHereLabel:setAnchorPoint(ccp(0,1))
    clickHereLabel:setPosition(ccp(bgSp:getContentSize().width/2+108,185))
    bgSp:addChild(clickHereLabel,2)
    clickHereLabel:setColor(G_ColorGreen)
    
    local male1={"阿波","阿道","阿尔","阿姆","阿诺","阿奇","埃达","埃德","埃迪","埃尔","埃里","埃玛","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾尔","艾富","艾理","艾伦","艾略","艾谱","艾萨","艾塞","艾丝","艾文","艾西","爱得","爱德","爱迪","爱尔","爱格","爱莉","爱罗","爱曼","安得","安德","安迪","安东","安格","安纳","安其","安斯","奥布","奥德","奥尔","奥古","奥劳","奥利","奥斯","奥特","巴德","巴顿","巴尔","巴克","巴里","巴伦","巴罗","巴奈","巴萨","巴特","巴泽","柏得","柏德","柏格","柏塔","柏特","柏宜","拜尔","拜伦","班克","班奈","班尼","宝儿","保罗","鲍比","鲍伯","贝尔","贝克","贝齐","本恩","本杰","本森","比尔","比利","比其","彼得","毕维","毕夏","宾尔","波顿","波特","波文","伯顿","伯恩","伯里","伯尼"}
    local male2={"伯特","博格","布德","布拉","布莱","布赖","布兰","布朗","布雷","布里","布鲁","布伦","布尼","布兹","采尼","查德","查尔","达尔","达伦","达尼","大卫","戴夫","戴纳","丹尼","丹普","道格","得利","德博","德尔","德里","德维","德文","邓肯","狄克","迪得","迪恩","迪克","迪伦","迪姆","迪斯","蒂安","蒂莫","杜克","杜鲁","多夫","多洛","多明","尔德","尔特","范尼","菲比","菲蕾","菲力","菲利","菲兹","斐迪","费恩","费力","费奇","费兹","费滋","佛里","夫兰","弗德","弗恩","弗兰","弗朗","弗莉","弗罗","弗农","弗瑞","福特","富宾","富兰","盖尔","盖克","高达","高德","戈登","格吉","格拉","格里","格林","格罗","格纳","葛里","葛列","葛瑞","古斯","哈帝","哈乐","哈里","哈利","哈伦","哈瑞","哈威","海顿","海勒","海洛","海曼"}
    local male3={"韩弗","汉克","汉米","汉姆","汉特","赫伯","赫达","赫尔","赫瑟","亨利","华纳","霍伯","霍尔","霍根","霍华","基诺","吉伯","吉蒂","吉恩","吉罗","吉米","吉姆","吉榭","加百","加比","加尔","加菲","加里","加文","迦勒","迦利","嘉比","贾艾","贾斯","杰弗","杰克","杰奎","杰拉","杰罗","杰农","杰瑞","杰西","杰伊","捷勒","卡尔","卡萝","卡洛","卡玛","卡梅","卡斯","卡特","凯尔","凯里","凯理","凯伦","凯撒","凯斯","凯文","凯希","凯伊","康拉","康那","康奈","康斯","考伯","考尔","柯帝","柯利","科迪","科尔","科林","科兹","克拉","克莱","克劳","克雷","克里","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇里","昆廷","拉丁","拉罕","拉里","拉斯","莱德","莱姆","莱斯","赖安","兰德","兰迪","兰斯","兰特","劳伦","劳瑞"}
    
    if platCfg.platCfgDefaultLocal[G_curPlatName()]=="tw"  or (G_curPlatName()=="9015001" or G_curPlatName()=="9015002" or G_curPlatName()=="9015004") then
          male1={"阿波","阿道","阿爾","阿姆","阿諾","阿奇","埃達","埃德","埃迪","埃爾","埃裏","埃瑪","埃文","艾比","艾伯","艾布","艾丹","艾德","艾登","艾爾","艾富","艾理","艾倫","艾略","艾譜","艾薩","艾塞","艾絲","艾文","艾西","愛得","愛德","愛迪","愛爾","愛格","愛莉","愛羅","愛曼","安得","安德","安迪","安東","安格","安納","安其","安斯","奧布","奧德","奧爾","奧古","奧勞","奧利","奧斯","奧特","巴德","巴頓","巴爾","巴克","巴裏","巴倫","巴羅","巴奈","巴薩","巴特","巴澤","柏得","柏德","柏格","柏塔","柏特","柏宜","拜爾","拜倫","班克","班奈","班尼","寶兒","保羅","鮑比","鮑伯","貝爾","貝克","貝齊","本恩","本傑","本森","比爾","比利","比其","彼得","畢維","畢夏","賓爾","波頓","波特","波文","伯頓","伯恩","伯裏","伯尼"}
          male2={"伯特","博格","布德","布拉","布萊","布賴","布蘭","布朗","布雷","布裏","布魯","布倫","布尼","布茲","采尼","查德","查爾","達爾","達倫","達尼","大衛","戴夫","戴納","丹尼","丹普","道格","得利","德博","德爾","德裏","德維","德文","鄧肯","狄克","迪得","迪恩","迪克","迪倫","迪姆","迪斯","蒂安","蒂莫","杜克","杜魯","多夫","多洛","多明","爾德","爾特","範尼","菲比","菲蕾","菲力","菲利","菲茲","斐迪","費恩","費力","費奇","費茲","費滋","佛裏","夫蘭","弗德","弗恩","弗蘭","弗朗","弗莉","弗羅","弗農","弗瑞","福特","富賓","富蘭","蓋爾","蓋克","高達","高德","戈登","格吉","格拉","格裏","格林","格羅","格納","葛裏","葛列","葛瑞","古斯","哈帝","哈樂","哈裏","哈利","哈倫","哈瑞","哈威","海頓","海勒","海洛","海曼"}
          male3={"韓弗","漢克","漢米","漢姆","漢特","赫伯","赫達","赫爾","赫瑟","亨利","華納","霍伯","霍爾","霍根","霍華","基諾","吉伯","吉蒂","吉恩","吉羅","吉米","吉姆","吉榭","加百","加比","加爾","加菲","加裏","加文","迦勒","迦利","嘉比","賈艾","賈斯","傑弗","傑克","傑奎","傑拉","傑羅","傑農","傑瑞","傑西","傑伊","捷勒","卡爾","卡蘿","卡洛","卡瑪","卡梅","卡斯","卡特","凱爾","凱裏","凱理","凱倫","凱撒","凱斯","凱文","凱希","凱伊","康拉","康那","康奈","康斯","考伯","考爾","柯帝","柯利","科迪","科爾","科林","科茲","克拉","克萊","克勞","克雷","克裏","克利","克林","克洛","克思","克斯","肯姆","肯尼","寇裏","昆廷","拉丁","拉罕","拉裏","拉斯","萊德","萊姆","萊斯","賴安","蘭德","蘭迪","蘭斯","蘭特","勞倫","勞瑞"}
    elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="ko" then
        male1={"알프", "알렉", "앤드", "비네", "클라", "데이", "더글", "페르", "프랜", "프레", "가브", "지오", "길버", "그레", "헤롤", "해레", "험프", "레오", "레위", "마이", "니콜", "파트", "패트", "리차", "로버", "사무", "세바", "데오", "빈센", "비비", "월레", "월리", "아그", "안겔", "비트", "엘리", "플로", "게르", "아이", "파트", "로즈", "사비", "실베", "워니", "크로", "레아", "하데", "데메", "헤르 ", "헤스 ", "헤파", "아프", "아르", "네메", "디오", "페르", "헬리", "사투", "키벨", "유피", "넵투", "불카", "포에", "포르 ", "미네", "프시", "아우", "포세", "하 ", "데메 ", "헤 ", "헤스", "헤 ", "아폴", "아프", "아르", "네메", "디", "에", "페르", "프수", "이오스", "헬리", "셀", "레토", "사투", "키", "레이", "프", "스워", "스더", "랜", "리네", "파트", "렌스", "트루", "게르", "실", "워니", "험"}

        male2={"레", "프시", "케", "불", "누스", "워", "먼", "디", "넵투", "플루", "케", "메르", "베스", "누스", "타", "레스", "톤", "나", "카", "워드", "오스", "리시", "포에", "베누", "디아", "마르", "부스", "스", "나", "나", "시", "스", "스", "에일", "라이", "헤 ", "알리", "트", "린", "리", "아", "라", "소피", "프레", "투나", "아", "르바", "세르", "로라", "토스", "이", "로", "포르", "바", "쿠", "미네", "프로", "아우", "피드", "코스", "소스", "세포", "스", "베", "디", "마르스", "쿠리", "누스", "아나", "테", "르", "스토", "파이", "스티", "로", "테", "시", "오니", "유노", "세", "우스", "유", "테르", "레", "아", "르", "벨", "네스", "레", "바", "리루", "리시", "이", "트", "롤", "오", "디", "스타", "프레", "리"}

        male3={"드", "산더", "류", "딕트", "우드", "비드", "라스", "난드", "스", "드릭", "리엘", "프리", "트", "고리", "드", "이스", "리", "르드", "스", "클", "라스", "아", "릭", "드", "트", "엘", "스찬", "도로", "트", "안", "이스", "암", "니스", "라", "스", "자베스", "렌스", "루드", "리네", "시아", "마리", "나", "스타", "드", "노스", "테나", "스 ", "테르 ", "메스", "티아", "스 ", "디테 ", "미스 ", "시스 ", "니 ", "네 ", "오스 ", "누스 ", "레", "테르 ", "누스", "누스 ", "부스 ", "투나", "르바", "케", "로라 ", "이", "데스", "르", "메스", "티아", "스", "론", "디테", "미스", "스", "소스", "로스", "포네", "케", "피", "오스", "네", "레스", "누스", "레", "디", "오", "레고", "베스", "프리", "르드", "리", "레이", "시아", "라", "베", "드", "르"}
        elseif platCfg.platCfgDefaultLocal[G_curPlatName()]=="en" and (G_curPlatName()=="0" or G_curPlatName()=="9012001" or G_curPlatName()=="9012002" or G_curPlatName()=="9012004" or G_curPlatName()=="9012006" or G_curPlatName()=="9012007" or G_curPlatName()=="9012008" or G_curPlatName()=="9012009") then
            male1={"Eden", "Uday", "Zohn", "Iris", "Leon", "Karl", "John", "Quin", "Iwan", "Zona", "Noam", "Mann", "Read", "Oria", "Juli", "Yoko", "Jose", "Zary", "Dale", "Egan", "Milo", "Gant", "Azam", "Leal", "Ewen", "Nyah", "Good", "May", "Orma", "Vico", "Dyer", "Orli", "Lee", "Kent", "Carl", "Nura", "Kyla", "Quy", "Fish", "Ivah", "Rolf", "Gale", "Rick", "Otto", "Yori", "Lyne", "Rich", "Gill", "Zaza", "Ozan", "Zack", "Vivi", "Zina", "Wall", "Berg", "Ward", "Zeus", "Goss", "Gray", "Hays", "Lake", "Fyfe", "Ora", "West", "Dye", "Evy", "Xion", "Cary", "Zion", "Yaro", "Otha", "Nix", "Vann", "Dodd", "Man", "Lea", "Iwi", "Jung", "Hart", "Dell", "Park", "Beal", "Tyus", "Amy", "Abel", "Urit", "Ugra", "Dias", "Lacy", "Cox", "Vin", "Zena", "Uma", "Yaw", "Uri", "King", "Opal", "Tuva", "Rene", "Fred", "Lara", "Rock", "Dent", "Tye", "Koch", "Kane", "Leo", "Yogi", "Eve", "Gary", "Urmi", "Orea", "Tyra", "Burr", "Fox", "Kym", "Zola", "Irma", "Vega", "Max", "Zahi", "Ive", "Fay", "Yvan", "Abe", "Volo", "Dahl", "Mark", "Izzy", "Bean", "Ewan", "Vic", "Ryon", "York", "Oron", "Ione", "Ivar", "Fynn", "Aman", "Ivo", "Oran", "Wood", "Vien", "Witt", "Linn", "Wade", "July", "Edie", "Bess", "Wise", "Tyre", "Zela", "Zak", "Paz", "Jyri", "Kirk", "Evin", "Oz", "Nora", "Dan", "Yaco", "Isai", "Fink", "Bade", "Frye", "Ion", "Kwau", "Link", "Head", "Ivey", "Iser", "Fair", "Kura", "Watt", "Ira", "Lang", "Orso", "Keen", "Viv", "Uwe", "Matt", "Ziba", "Kay", "Jack", "Ray", "Noma", "Pete", "Jean", "Ulla", "Hunt", "Kuba", "Volf", "Orla", "Rhea", "Joe", "Buzz"}

            male2={"Ynez", "Usha", "Ladd", "Hurd", "Azia", "Aza", "Lamb", "Uta", "Isis", "Kya", "Dyna", "Oren", "Noll", "Baez", "Snow", "Dutt", "Lew", "Joan", "Judd", "Bob", "Ruth", "Saul", "Hood", "Ted", "Guy", "Bart", "Mill", "Anne", "Luke", "Joel", "Sam", "Bill", "Peg", "Hutt", "Kit", "Anna", "Lyly", "Mond", "Ella", "Davy", "Evan", "Maud", "Hope", "Jane", "Tout", "Lucy", "Buck", "Vogt", "Eva", "Roy", "Dora", "Bell", "Mike", "Lena", "Toby", "Tony", "Grey", "Rhys", "Hal", "Job", "Hugh", "Wat", "Emma", "Moll", "Lynd", "More", "Lily", "Meg", "Camp", "Josh", "Bray", "Wild", "Aly", "Ben", "Fast", "Hume", "Rusk", "Holt", "Bert", "Gus", "Beck", "Whit", "Rob", "Ann", "Zia", "Burt", "Isar", "Ulan", "Bale", "Ball", "Yale", "Noa", "Pace", "Zula", "Oro", "Orlo", "Nor", "Kern", "Noe", "Kusa", "Van", "Zach", "Epps", "Gyue", "Ugo", "Bush", "Zoie", "Nomi", "Evie", "Puro", "Nyle", "Yong", "Orin", "Dean", "Yara", "Fern", "Yuri", "Roe", "Vira", "Coy", "Zita", "Uru", "Jay", "Vina", "Udo", "Lind", "Xena", "Ives", "Funk", "Finn", "Vigo", "Nola", "Cain", "Fuji", "Penn", "Ever", "Byrd", "Orel", "Wolf", "Redd", "Hawk", "Mack", "Rex", "Zeke", "Zeb", "Udit", "Able", "Katz", "Tate", "Ivy", "Conn", "Ryne", "Ezra", "Peck", "Uva", "Nya", "Zero", "Nyx", "Rice", "Hall", "Gold", "Pack", "Laws", "Zada", "Iver", "Udi", "Farr", "Una", "Land", "Kyle", "Jim", "Mayo", "Ture", "Polk", "Day", "Yael", "Jone", "Yuki", "Isa", "Ute", "Gee", "Zaki", "Ezio", "Neal", "Poe", "Yuna", "Khan", "Quim", "Yena", "Norm", "Rae", "Ware", "Winn", "Ayn", "Frey", "Neil"}


            male3={"Pugh", "Owen", "Key", "Irie", "Kuno", "Best", "Nunn", "Uria", "Vida", "Kush", "Ula", "Bury", "Lynn", "Root", "Umar", "Adam", "Yann", "Pool", "Azin", "Tom", "Aziz", "Ipo", "Kurt", "Dunn", "Burn", "Page", "Hill", "Zade", "Back", "Oved", "Mary", "Ewe", "Irit", "Zora", "Dee", "Vlad", "Howe", "Ewa", "Webb", "Kumi", "Hull", "Gage", "Ling", "Ushi", "Knox", "Turi", "Vine", "Orr", "Nona", "Nori", "Urja", "Utt", "Otis", "Nick", "Law", "Mays", "Zoe", "Earl", "Eyad", "Pike", "Maye", "Vila", "Vera", "Zeki", "Otho", "Isi", "Kerr", "Gore", "Eyal", "Will", "Sims", "Juno", "Reed", "Lysa", "Marx", "Goff", "Tam", "Oral", "Hale", "Lay", "Addy", "Zoan", "Jay", "Azad", "Ayub", "Todd", "Ori", "Juta", "Troy", "Carr", "Ufer", "Rey", "Dick", "Kemp", "Reid", "Zeno", "Long", "Glen", "Zana", "Zoey", "Orly", "Ford", "Deal", "Dana", "Urie", "Gil", "Parr", "Nuri", "Nash", "Ursa", "Lyon", "Azar", "Odom", "Zale", "Gay", "Rosa", "Uba", "Iona", "Zain", "Cash", "Fuad", "Ivan", "Duff", "Zala", "Twin", "Dane", "Bain", "Kidd", "Alva", "Zax", "Noel", "Zoya", "Rose", "Umi", "Nell", "Noah", "Drew", "Fulk", "Baer", "Eddy", "Hess", "Zaid", "Even", "Macy", "Nova", "Zac", "Kaye", "Iola", "Cyle", "Voss", "Zev", "Ring", "Vito", "Hurt", "Yana", "Kuhn", "Daly", "Hahn", "Lane", "Yule", "Irin", "Rea", "June", "Tyla", "Ull", "Pope", "Kyra", "Iram", "Yami", "Levi", "Qara", "Keys", "Orsa", "Nur", "Zea", "Mead", "Ivor", "Hare", "Hay", "Babb", "Jo", "Pate", "Bach", "Noor", "Burl", "Unna", "Levy", "Vick", "Ozzy", "Weir", "Umay", "Case", "Noga", "Isha", "Paul", "Shaw"}

    end

    local function randRoleName()
           --roleName="克里斯来看看"
           --targetBoxLabel:setString(roleName)
           self.clickHereTipLabel:setVisible(false)
           local orderTb={}
           local maleT=deviceHelper:getRandom()
           if maleT<=33 then
               orderTb[1]=male1
               orderTb[2]=male2
               orderTb[3]=male3
           elseif  maleT>66 then
               orderTb[1]=male3
               orderTb[2]=male1
               orderTb[3]=male2
           else
               orderTb[1]=male2
               orderTb[2]=male3
               orderTb[3]=male1
           end
            local rand1=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
            local rand2=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
            local rand3=math.ceil(deviceHelper:getRandom()/100*SizeOfTable(male1))
           local realName=orderTb[1][rand1==0 and 1 or rand1]..orderTb[2][rand2==0 and 1 or rand2]..orderTb[3][rand3==0 and 1 or rand3]
           roleName=realName
           targetBoxLabel:setString(realName)
    end
    local helpmebtn=GetButtonItem("LoadingSelectServerBtn.png","LoadingSelectServerBtn_Down.png","LoadingSelectServerBtn.png",randRoleName,nil,getlocal("serverList"),25)
        helpmebtn:setOpacity(0)        
        helpmebtn:registerScriptTapHandler(randRoleName)
        local helpmeMenu=CCMenu:createWithItem(helpmebtn);
        helpmeMenu:setPosition(ccp(bgSp:getContentSize().width/2+170,160))
        helpmeMenu:setTouchPriority(-(layerNum-1)*20-4);
        bgSp:addChild(helpmeMenu,1)
            
    randRoleName()
---这里结束
else
     local tipLabel=GetTTFLabel(getlocal("limitLength",{12}),26)
    tipLabel:setAnchorPoint(ccp(0.5,1))
    tipLabel:setPosition(ccp(bgSp:getContentSize().width/2,185))
    bgSp:addChild(tipLabel,2)
    tipLabel:setColor(G_ColorGreen)
end

if platCfg.platNewGuideNMChose[G_curPlatName()]~=nil then
   require "luascript/script/config/gameconfig/nameCfg"
   local function randomName()
     if G_getCurChoseLanguage()=="en" then
      local name1=nmNameCfg[math.random(1,800)]
      local name2=nmNameCfg[math.random(1,800)]

      roleName=name1.."-"..name2
      targetBoxLabel:setString(name1.."-"..name2)

     elseif G_getCurChoseLanguage()=="pt" then
      
      if roleType==1 or roleType==3 or roleType==5 then
          local name1=nmNameCfg1[math.random(1,400)]
          local name2=nmFirstNameCfg[math.random(1,398)]
          roleName=name1.."-"..name2
          targetBoxLabel:setString(name1.."-"..name2)
      elseif roleType==2 or roleType==4 or roleType==6 then
          local name1=nmNameCfg2[math.random(1,400)]
          local name2=nmFirstNameCfg[math.random(1,398)]
          roleName=name1.."-"..name2
          targetBoxLabel:setString(name1.."-"..name2)
      end

     end
   end
   randomName()

   
   local function pbUIhandler()
        randomName()
   end
   local diceBtnSp =LuaCCSprite:createWithSpriteFrameName("DiceBtn.png",pbUIhandler)
   diceBtnSp:setIsSallow(true)
   diceBtnSp:setTouchPriority(-(layerNum-1)*20-4)
   diceBtnSp:setAnchorPoint(ccp(0,0.5));
   diceBtnSp:setPosition(510,220);
   diceBtnSp:setScale(0.9)
   bgSp:addChild(diceBtnSp,13);
   nameBox:setPosition(ccp(bgSp:getContentSize().width/2-40,220))



end
    



    
    local function createRole()

        local count=G_utfstrlen(roleName,true)
        if  platCfg.platCfgKeyWord[G_curPlatName()]~=nil  then --设置屏蔽字
            if keyWordCfg:keyWordsJudge(roleName)==false then
                do
                    return
                end
            end
        end
        if G_match(roleName)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("alliance_illegalCharacters"),true,20,G_ColorRed)
            do 
                return
            end
        end
        print("roleName=",roleName)
        if string.find(roleName, ' ')~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("blankCharacter"),true,20,G_ColorRed)
            do 
                return
            end
        end
        
        local strFisrt=G_stringGetAt(roleName,0,1)
        if tonumber(strFisrt)~=nil then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("firstCharNoNum"),true,20,G_ColorRed)
            do 
                return
            end
        end

        if roleName=="" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("nameNullCharacter"),true,20,G_ColorRed)
            do 
                return
            end
        end
        
        local countMax =12
        if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="ar" then
            countMax = 24
        end
        if count>countMax then

            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namelengthwrong"),true,20,G_ColorRed)
        elseif count<3 then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("roleNameMinLen"),true,20,G_ColorRed)

        else
            local function serverUserSigupHandler(fn,data)
                  --local sData=G_Json.decode(data)
                  local result,sData=base:checkServerData(data,false)
                  if tonumber(sData.ret)>=0 and tonumber(sData.uid)>0 then  --登记角色名,选择头像成功
                        bgSp:removeFromParentAndCleanup(true)
                        if newGuidMgr.curBMStep~=nil then
                            newGuidMgr.curBMStep=6     
                        end

                          self.mySpriteLeft:getChildByTag(767):removeFromParentAndCleanup(true)
                          local personPhotoName="photo"..roleType..".png"
                          local personPhoto = CCSprite:createWithSpriteFrameName(personPhotoName);
                          if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                              personPhoto:setAnchorPoint(ccp(0.5,0))
                              personPhoto:setScale(80/personPhoto:getContentSize().width)
                              personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,6));
                          else
                              personPhoto:setAnchorPoint(ccp(0.5,0.5))
                              personPhoto:setScale(0.85)
                              personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,self.mySpriteLeft:getContentSize().height/2+7));
                          end
                          personPhoto:setTag(767)
                          self.mySpriteLeft:addChild(personPhoto,4);
                          G_cancleLoginLoading()
                            local tmpTb={}
                            tmpTb["action"]="createRoleSuc"
                            local cjson=G_Json.encode(tmpTb)
                            G_accessCPlusFunction(cjson)
                  else

                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("namehasbeenused"),true,20,G_ColorRed)
                        G_cancleLoginLoading() --注册角色名失败 取消loading
                  end

            end
            G_showLoginLoading() --加loading
            if newGuidMgr.curBMStep~=nil then
                newGuidMgr.curBMStep=7     
            end

            socketHelper:userRename(roleName,roleType,serverUserSigupHandler)
        end
    end
    local menuItemCreate = GetButtonItem("LoadingBtn.png","LoadingBtn_Down.png","LoadingBtn.png",createRole,nil,getlocal("createRole"),25);

    local createBtn = CCMenu:createWithItem(menuItemCreate)
    createBtn:setTouchPriority(-(layerNum-1)*20-4)
    createBtn:setPosition(ccp(bgSp:getContentSize().width/2-30,95))
    bgSp:addChild(createBtn)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    
end

--[[function mainUI:judgeShowAccessoryGuide()
    if(base.ifAccessoryOpen~=1)then
        do return end
    end
    if(accessoryVoApi:getGuideStep()==0)then
        local lv=playerVoApi:getPlayerLevel()
        if(lv>=8 and lv<=10)then
            accessoryVoApi:setGuideStep(1)
            local menuItem=self.m_functionBtnTb["b3"]
            if(menuItem~=nil)then
                G_addFlicker(menuItem,2,2)
            end
        end
    end
end
]]
-- 世界地图上的方向标
function mainUI:addDirectionSign()
    
    local function onDirectSign()
        worldScene:focus(playerVoApi:getMapX(),playerVoApi:getMapY())
        -- 方向标在屏幕内，不显示
        if self.m_directSign~=nil then
            self.m_directSign:setVisible(false)
        end
    end
    if self.m_directSign==nil then
        self.m_directSign = LuaCCSprite:createWithSpriteFrameName("directionSign.png",onDirectSign)
        self.m_directSign:setScale(1.2)
        self.m_directSign:setAnchorPoint(ccp(1,0.5))
        self.m_directSign:setPosition(ccp(self.myUILayer:getContentSize().width,self.myUILayer:getContentSize().height/2))
        self.m_directSign:setTouchPriority(-23)
        self.m_directSign:setTag(3001)
        self.myUILayer:addChild(self.m_directSign,1000)
        -- -- 方向标按钮
        -- self.m_directSignItem = GetButtonItem("directionSign.png","directionSign.png","directionSign.png",onDirectSign,nil,nil,nil)
        -- self.m_directSignItem:setScale(1.2)
        -- self.m_directSignItem:setAnchorPoint(ccp(1,0.5))
        -- self.m_directSignItem:setTag(3003)
        -- self.m_directSign = CCMenu:createWithItem(self.m_directSignItem)
        -- self.m_directSign:setPosition(ccp(self.myUILayer:getContentSize().width,self.myUILayer:getContentSize().height/2))
        -- self.m_directSign:setTouchPriority(-23)
        -- self.m_directSign:setTag(3001)
        -- self.myUILayer:addChild(self.m_directSign,1000)
        
        local fontSize = 16 
        if G_getCurChoseLanguage() =="ru" or G_getCurChoseLanguage() =="in" then
            fontSize = 12
        end
        -- 方向标按钮上有个距离显示的label
        self.m_distanceLabel = GetTTFLabel("0"..getlocal("main_ui_direction_nautical_mile"),fontSize)
        self.m_distanceLabel:setAnchorPoint(ccp(0.5,0.5))
        self.m_distanceLabel:setPosition(ccp(self.m_directSign:getContentSize().width*0.6,self.m_directSign:getContentSize().height/2))
        self.m_distanceLabel:setTag(3002)
        --haiLiLabel:setPosition(ccp(directSignItem:getContentSize().width*0.7,directSignItem:getContentSize().height/2))
        self.m_directSign:addChild(self.m_distanceLabel,1)
        --directSignItem:addChild(haiLiLabel,1)
        -- 刚添加不显示方向标
        self.m_directSign:setVisible(false)
        self.m_directSign:setPosition(ccp(0,10000))
        self.m_haveAddDirectSign = true
    end
end

-- 拖动世界地图，方向标跟着动
function mainUI:directSignMove(point)

  -- 获取基地位置
    local playerX = tonumber(playerVoApi:getMapX())
    local playerY = tonumber(playerVoApi:getMapY())
    local viewCenterX = tonumber(point.x)
    local viewCenterY = tonumber(point.y)
    -- 如果方向标为空，或者还没有添加方向标则返回
    if self.m_directSign==nil or self.m_haveAddDirectSign == false then
        return
    end
    -- 移动地图数，判断基地在不在视野内，在视野内则隐藏方向标
    if ((playerX>(viewCenterX - 3)) and (playerX<(viewCenterX + 3))) and ((playerY>(viewCenterY-5)) and (playerY<(viewCenterY+5))) then
        self.m_directSign:setVisible(false)
        self.m_directSign:setPosition(ccp(0,10000))
        return
    else
        self.m_directSign:setVisible(true)
    end
    -- if playerY ~= 300 then
    --     playerY = 600 - playerY
    -- end
    -- -- 圆周率
    -- local pai = 3.14159265358979323846
    
    -- -- 偏移距离X
    -- local distanceX = viewCenterX - playerX
    -- -- 转换坐标系
    -- viewCenterY = 600 - viewCenterY
    -- -- 偏移距离Y
    -- local distanceY = viewCenterY - playerY
    
    -- 自己基地的实际位置
    local playerPos = CCPointMake(tonumber(playerVoApi:getMapX()),tonumber(playerVoApi:getMapY())) 
    playerPos=worldScene:toPiexl(ccp(playerPos.x,playerPos.y))
    -- playerPos=ccp(playerPos.x,worldScene.worldSize.height-playerPos.y)
    -- 获得当前屏幕位置
    local screenCenterPosInClayer=worldScene.clayer:convertToNodeSpace(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local screenPos=ccp(screenCenterPosInClayer.x,worldScene.worldSize.height-screenCenterPosInClayer.y)
    -- print("screenPos",screenPos.x,screenPos.y)
    -- print("playerPos",playerPos.x,playerPos.y)
    -- print("screenPos",screenPos.x,screenPos.y)
    local distanceX = screenPos.x-playerPos.x
    local distanceY = screenPos.y-playerPos.y

    -- print("distanceX,distanceY",distanceX,distanceY)
    -- 绝对值 Y / X
    local tanYX = distanceY / distanceX
    local atan = math.atan
    local deg = math.deg
    -- 旋转弧度
    local radian = atan(tanYX)
    -- 转换成旋转角度
    local angle = deg(radian)
    -- -- 处理当x轴或y轴距离等于0
    -- if (distanceX >= 0 and distanceY >= 0) or (distanceX >= 0 and distanceY < 0) then
    --     angle = -(180-angle)
    -- end
    -- angle = -angle
    if distanceX>0 then
        angle = angle+180
    end
    -- print("angle",angle)
    -- 旋转方向标
    if self.m_directSign then
        self.m_directSign:setRotation(angle)
    end
    -- 手机屏幕size
    local mapSize = self.myUILayer:getContentSize()
    local maxX = mapSize.width
    local minX = 0
    local maxY = mapSize.height-98
    local minY = 164
    -- 计算方向标在mainUI中的位置
    local posX = 0
    local posY = 0
    -- 视野在左上角
    if angle >= 0 and angle < 90 then
        -- 0~45
        if angle >= 0 and angle < 45 then
            posX = maxX
            posY = (maxY+98)/2 - (angle/90)*(maxY-minY)
        -- 45~90
        else
            posX = maxX/2 + ((90-angle)/90)*maxX
            posY = minY
        end

    -- 视野在右上角
    elseif angle >= 90 and angle < 180 then
        -- 90~135
        if angle >= 90 and angle < 135 then
            posX = ((135-angle)/90)*maxX
            posY = minY
        -- 135~180
        else
            posX = minX
            posY = (maxY+98)/2 - ((180-angle)/90)*(maxY-minY)
        end

    -- 视野在左下角
    elseif angle >= -90 and angle < 0 then
        -- -90~-45
        if angle >= -90 and angle < -45 then
            posX = maxX/2 + ((90+angle)/90)*maxX
            posY = maxY
        -- -45~0
        else
            posX = maxX
            posY = (maxY+98)/2 + ((-angle)/90)*(maxY-minY)
        end

    -- 视野在右下角
    elseif angle >= 180 and angle <= 270 then
        -- 180~-225
        if angle >= 180 and angle < 225 then
            posX = minX
            posY = (maxY+98)/2 + ((angle-180)/90)*(maxY-minY)
        -- 225~-270
        else
            posX = ((45-(270-angle))/90)*maxX
            posY = maxY
        end
    end
    -- UI上方与下方都有方框 设置最大最小y
    if posY > maxY then
        posY = maxY
    end
    if posY < minY then
        posY = minY
    end
    -- print("posX,posY",posX,posY)
    --设置方向标位置
    self.m_directSign:setPosition(ccp(posX,posY))
    local floor = math.floor
    local sqrt = math.sqrt
    local pow = math.pow
    -- 计算直线距离
    local distance = floor(sqrt(pow(point.x-playerVoApi:getMapX(),2)+pow(point.y-playerVoApi:getMapY(),2)))
    self.m_distanceLabel:setString(distance..getlocal("main_ui_direction_nautical_mile"))
    if posX < maxX/2 then
        self.m_distanceLabel:setFlipY(true)
        self.m_distanceLabel:setFlipX(true)
    else
        self.m_distanceLabel:setFlipY(false)
        self.m_distanceLabel:setFlipX(false)
    end
end

--世界地图上面的小地图
function mainUI:addMiniMap()
    local function onShowMap()
      local tmpBtn=tolua.cast(self.mySpriteWorld:getChildByTag(512),"CCMenu")
      local tmpMap=tolua.cast(self.mySpriteWorld:getChildByTag(513),"CCSprite")
      if(tmpBtn and tmpMap)then
        if(tmpMap:isVisible())then
          self:showMiniMap(tmpBtn,tmpMap,false)
        else
          self:showMiniMap(tmpBtn,tmpMap,true)
        end
      end
    end
    local mapBtn=GetButtonItem("miniMapBtn.png","miniMapBtn_down.png","miniMapBtn_down.png",onShowMap,nil,nil,nil)
    local mapMenu=CCMenu:createWithItem(mapBtn)
    mapMenu:setPosition(ccp(G_VisibleSizeWidth,-G_VisibleSizeHeight+355))
    mapMenu:setTouchPriority(-23)
    mapMenu:setTag(512)
    self.mySpriteWorld:addChild(mapMenu)

    local function onClickMiniMap()
      -- body
    end
    local miniMap=LuaCCSprite:createWithSpriteFrameName("miniMap.png",onClickMiniMap)
    miniMap:setAnchorPoint(ccp(1,0))
    miniMap:setPosition(ccp(999333,-G_VisibleSizeHeight+310))
    miniMap:setVisible(false)
    miniMap:setTouchPriority(-22)
    miniMap:setTag(513)
    self.mySpriteWorld:addChild(miniMap)
    local mapSetting=CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_miniMapSetting")
    if(mapSetting==1)then
      mapMenu:setPositionX(999333)
      mapMenu:setVisible(false)
    end

    local mapSize=miniMap:getContentSize()
    local mapBorderWidth=6
    local mapRealHeight=mapSize.height-mapBorderWidth*2
    local mapRealWidth=mapSize.width-mapBorderWidth*2
    local myPoint=CCSprite:createWithSpriteFrameName("miniMapLocation.png")
    myPoint:setTag(514)
    myPoint:setPosition(ccp(playerVoApi:getMapX()/600*mapRealWidth+mapBorderWidth,mapSize.height-mapBorderWidth-playerVoApi:getMapY()/600*mapRealHeight))
    miniMap:addChild(myPoint,2)

    mapRealWidth=mapSize.width-mapBorderWidth*2
    mapRealHeight=mapSize.height-mapBorderWidth*2
    local myView=CCSprite:createWithSpriteFrameName("miniMapView.png")
    myView:setTag(515)
    local viewSize=myView:getContentSize()
    local posX=playerVoApi:getMapX()/600*mapRealWidth+mapBorderWidth
    if(posX+viewSize.width/2>mapRealWidth+mapBorderWidth)then
      posX=mapBorderWidth+mapRealWidth-viewSize.width/2
    elseif(posX-viewSize.width/2<mapBorderWidth)then
      posX=mapBorderWidth+viewSize.width/2
    end
    local posY=mapSize.height-(playerVoApi:getMapY()/600*mapRealHeight+mapBorderWidth)
    if(posY+viewSize.height/2>mapRealHeight+mapBorderWidth)then
      posY=mapSize.height-mapBorderWidth-viewSize.height/2
    elseif(posY-viewSize.height/2<mapBorderWidth)then
      posY=mapBorderWidth+viewSize.height/2
    end
    myView:setPosition(ccp(posX,posY))
    miniMap:addChild(myView,1)
    local function onBaseMove(event,data)
        self:myBaseMove()
        -- 搬家之后得隐藏方向标
        if self.m_directSign then
            self.m_directSign:setVisible(false)
        end
    end
    self.baseMoveListener=onBaseMove
    eventDispatcher:addEventListener("user.basemove",onBaseMove)
end

--根据设置，显示或者不显示小地图
--param visible: true or false, 是否显示
function mainUI:switchMiniMap(visible)
 do return end
  local tmpBtn=tolua.cast(self.mySpriteWorld:getChildByTag(512),"CCMenu")
  local tmpMap=tolua.cast(self.mySpriteWorld:getChildByTag(513),"CCSprite")
  if(tmpBtn and tmpMap)then
    tmpBtn:stopAllActions()
    tmpMap:stopAllActions()
    tmpMap:setPositionX(999333)
    tmpMap:setVisible(false)
    if(visible)then
      tmpBtn:setPositionX(G_VisibleSizeWidth)
      tmpBtn:setVisible(true)
    else
      tmpBtn:setPositionX(999333)
      tmpBtn:setVisible(false)
    end
  end
end

--点击按钮, 显示或者隐藏小地图
--param btn 地图按钮
--param map 地图
--param isShow: true or false, true是显示, false是隐藏
function mainUI:showMiniMap(btn,map,isShow)
  btn:stopAllActions()
  map:stopAllActions()
  if(isShow)then
    map:setScale(0.1)
    map:setPositionX(999333)
    btn:setPositionX(G_VisibleSizeWidth)
    local function onBtnShow()
      map:setVisible(true)
      map:setPositionX(G_VisibleSizeWidth-90)
      local scaleTo=CCScaleTo:create(0.3,1)
      local acArr2=CCArray:create()
      acArr2:addObject(scaleTo)
      local seq2=CCSequence:create(acArr2)
      map:runAction(seq2)
    end
    local callFunc=CCCallFunc:create(onBtnShow)
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSizeWidth-44,-G_VisibleSizeHeight+355))
    local acArr=CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    btn:runAction(seq)
  else
    map:setScale(1)
    map:setPositionX(G_VisibleSizeWidth-90)
    btn:setPositionX(G_VisibleSizeWidth-44)
    local function onMapHide()
      map:setVisible(false)
      map:setPositionX(999333)
      local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSizeWidth,-G_VisibleSizeHeight+355))
      local acArr2=CCArray:create()
      acArr2:addObject(moveTo)
      local seq2=CCSequence:create(acArr2)
      btn:runAction(seq2)
    end
    local callFunc=CCCallFunc:create(onMapHide)
    local scaleTo=CCScaleTo:create(0.3,0.1)
    local acArr=CCArray:create()
    acArr:addObject(scaleTo)
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    map:runAction(seq)
  end
end

--拖动世界地图, 小地图上的框跟着动
function mainUI:worldLandMove(point)
    local tmpMap=tolua.cast(self.mySpriteWorld:getChildByTag(513),"CCSprite")
    if(tmpMap)then
        local view=tolua.cast(tmpMap:getChildByTag(515),"CCSprite")
        if(view)then
          local mapSize=tmpMap:getContentSize()
          local mapBorderWidth=6
          local mapRealWidth=mapSize.width-mapBorderWidth*2
          local mapRealHeight=mapSize.height-mapBorderWidth*2
          local viewSize=view:getContentSize()
          local posX=point.x/600*mapRealWidth+mapBorderWidth
          local posY=mapSize.height-(point.y/600*mapRealHeight+mapBorderWidth)
          if(posX+viewSize.width/2>mapRealWidth+mapBorderWidth)then
            posX=mapBorderWidth+mapRealWidth-viewSize.width/2
          elseif(posX-viewSize.width/2<mapBorderWidth)then
            posX=mapBorderWidth+viewSize.width/2
          end
          if(posY+viewSize.height/2>mapRealHeight+mapBorderWidth)then
            posY=mapSize.height-mapBorderWidth-viewSize.height/2
          elseif(posY-viewSize.height/2<mapBorderWidth)then
            posY=mapBorderWidth+viewSize.height/2
          end
          view:setPosition(ccp(posX,posY))
        end
    end
end

--搬家之后小地图上面的自己基地点跟着移动
function mainUI:myBaseMove()
    local tmpMap=tolua.cast(self.mySpriteWorld:getChildByTag(513),"CCSprite")
    if(tmpMap)then
        local tmpPoint=tolua.cast(tmpMap:getChildByTag(514),"CCSprite")
        if(tmpPoint)then
            local mapSize=tmpMap:getContentSize()
            local mapBorderWidth=6
            local mapRealHeight=mapSize.height-mapBorderWidth*2
            local mapRealWidth=mapSize.width-mapBorderWidth*2
            tmpPoint:setPosition(ccp(playerVoApi:getMapX()/600*mapRealWidth+mapBorderWidth,mapSize.height-mapBorderWidth-playerVoApi:getMapY()/600*mapRealHeight))
        end
    end
end

function mainUI:addIconBottomLabel(parent,color)
    local text = parent:getString()
    local fontSize = parent:getFontSize()
    local posX = parent:getContentSize().width/2
    local posY = 0

    local acAndNoteLabel1 = GetTTFLabel(text,fontSize)
    acAndNoteLabel1:setAnchorPoint(ccp(0.5,0))
    if color then
      acAndNoteLabel1:setColor(color)
    else
      acAndNoteLabel1:setColor(G_Color_Build_Name)
    end
    acAndNoteLabel1:setPosition(ccp(posX,posY))
    parent:addChild(acAndNoteLabel1,-1)

    local acAndNoteLabel2 = GetTTFLabel(text,fontSize)
    acAndNoteLabel2:setAnchorPoint(ccp(0.5,0))
    acAndNoteLabel2:setColor(G_ColorBlack)
    acAndNoteLabel2:setPosition(ccp(posX+1,posY-1))
    parent:addChild(acAndNoteLabel2,-1)
end

-- 基地右下侧功能按钮队列缩回或张开
function mainUI:pushFuncMenu(tag,object)
    PlayEffect(audioCfg.mouseClick)
    if newGuidMgr:isNewGuiding() then
         self.m_menuToggleSmall:setSelectedIndex(1)
         do
             return
         end
    end
    if self.m_menuToggleSmall:getSelectedIndex()==1 then
        for  k,v in pairs(self.m_funcBtnTab) do
             -- v:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-50-k*self.m_skillHeigh-k*self.m_dis))
            v:stopAllActions();
            self:moveDown(v,ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis),self.m_luaTime+0.02*k);
            local tagV = v:getTag();
        end
        
    elseif self.m_menuToggleSmall:getSelectedIndex()==0 then
        for  k,v in pairs(self.m_funcBtnTab) do
            v:stopAllActions();
            local pointV = ccp(v:getPositionX(),v:getPositionY())
            self:moveUp(v,pointV,self.m_pointLuaSp,0.1,0.1);
            -- local tag = v:getTag();
        end
    end
end

--------------------------------------------------

-- 关闭7日礼包或签到活动界面后，将图标移动到更多按钮处后消失
function mainUI:NewGiftsMoveToMoreBtn()
end

function mainUI:removeLittleHelperDialog()
    self.littleHelperDialog = nil
end

function mainUI:showGuideGirl()
 if G_curPlatName()=="9006001" or G_curPlatName()=="9006002" or G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" then
    do return end
  end

  -- 开启等级限制
  local openLv = playerVoApi:getLittleHelperOpenLv()
  if playerVoApi:getPlayerLevel() < openLv then
    do return end
  end

  local layerNum = 3
  local function showGuidePanel( ... )
    if newGuidMgr and newGuidMgr:isNewGuiding() then
      do return end
    end
    PlayEffect(audioCfg.mouseClick)
    if G_checkClickEnable()==false then
        do
            return
        end
    else
         base.setWaitTime=G_getCurDeviceMillTime()
    end
    if base.littleHelperSwitch == 1 then
        require "luascript/script/game/scene/gamedialog/helper/littleHelperDialog"
        self.littleHelperDialog=littleHelperDialog:new()
        self.littleHelperDialog:init(layerNum)
    else
        require "luascript/script/game/scene/gamedialog/helper/littleHelperSmallDialog"
        littleHelperSmallDialog:create(1,layerNum)
    end
  end
  
  if self.guideGirl==nil then
    local yOff = -225
    local picName = "guideHelperIcon.png"
    if base.newMainUi==1 then
        picName = "newUI_guideHelperIcon.png"
        yOff = -235
    end
    if base.littleHelperSwitch == 1 then
        picName = "guideHelperIconNew.png"
    end
    self.guideGirl=LuaCCSprite:createWithSpriteFrameName(picName,showGuidePanel)
    self.guideGirl:setAnchorPoint(ccp(0.5,0.5))
    local girlPosX = 45
    if G_getCurChoseLanguage()~="ar" then
        self.guideGirl:setScale(0.5)
        girlPosX = 50
    end
    self.guideGirl:setPosition(ccp(girlPosX,G_VisibleSizeHeight+yOff))
    self.guideGirl:setTouchPriority(-23)
    self.myUILayer:addChild(self.guideGirl)

    picName = "guideHelperLabel.png"
    if base.newMainUi==1 then
        picName = "newUI_guideHelperLabel.png"
    end
    if G_getCurChoseLanguage()~="ar" then
        local label = CCSprite:createWithSpriteFrameName(picName)
        label:setAnchorPoint(ccp(0.5,0))
        label:setPosition(self.guideGirl:getContentSize().width/2,10)
        self.guideGirl:addChild(label)
    end
  end
  if G_getCurChoseLanguage()~="ar" then
      local scaleto = CCScaleTo:create(1,1.1,1.1)
      local scaleBack = CCScaleTo:create(1,1,1)
      local seq=CCSequence:createWithTwoActions(scaleto,scaleBack)
      local repeatRotate = CCRepeatForever:create(seq)
      self.guideGirl:runAction(repeatRotate)
  end
end


function mainUI:toBuilding()
  if G_curPlatName()=="9005001" or G_curPlatName()=="9005002" or G_curPlatName()=="9005047" or G_curPlatName()=="9006001" or G_curPlatName()=="9006002" or G_curPlatName()=="9009001" or G_curPlatName()=="9009002" or G_curPlatName()=="9009005" or G_curPlatName()=="9011001" or G_curPlatName()=="9011002" or G_curPlatName()=="9011003" or G_curPlatName()=="9011004" or G_curPlatName()=="9011005" or G_curPlatName()=="9011006" or G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
    do return end
  end
  if newGuidMgr and newGuidMgr:isNewGuiding() then
    do return end
  end 
  if self then
    if self.m_menuToggle then
      local selectIndex = self.m_menuToggle:getSelectedIndex()
      if selectIndex and tonumber(selectIndex)>0 then
          do return end
      end
    end
  end
  if self.guideHelperDialogSp==nil then
    local function toBuilding( ... )

        if littleHelperGuide and littleHelperGuide.isGuiding==true then
          do return end
        end
        PlayEffect(audioCfg.mouseClick)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
             base.setWaitTime=G_getCurDeviceMillTime()
        end
        local moveX = -1325
        local moveY = 0
        if self.guideHelperDialogSp then
            if tenderVoApi:checkMapNewPrompt()==true then
                moveX = -643
                -- 标记补给舰已经提示过
                tenderVoApi:markMapNewPrompt()
            else
                local buildVo=buildingVoApi:getBuildingVoByBtype(7)[1]
                if buildVo and buildVo.level then
                    self.lastClickLevel=buildVo.level
                end
            end
            local newLb = self.guideHelperDialogSp:getChildByTag(1)
            if newLb then
                newLb:stopAllActions()
            end
            self.guideHelperDialogSp:setPosition(ccp(0,999999999))
            self.guideHelperDialogSp:setVisible(false)
        end        
        if G_isIphone5()==true or G_isIphoneX()==true then
            moveY = -357
        else
            moveY = -497
        end
        local moveTo = CCMoveTo:create(0.8, ccp(moveX,moveY))
        if portScene.clayer ~= nil then
            portScene.clayer:runAction(moveTo)
        end
      end

    self.guideHelperDialogSp=LuaCCSprite:createWithSpriteFrameName("newBuildingTipBar.png",toBuilding)
    self.guideHelperDialogSp:setAnchorPoint(ccp(1,0.5))
    self.myUILayer:addChild(self.guideHelperDialogSp)
    self.guideHelperDialogSp:setTouchPriority(-23)

    local newLb = GetTTFLabel("new",22)
    newLb:setAnchorPoint(ccp(0.5,0.5))
    newLb:setPosition(ccp(52,self.guideHelperDialogSp:getContentSize().height/2 + 2))
    newLb:setTag(1)
    self.guideHelperDialogSp:addChild(newLb)
  end
  local buildVo=buildingVoApi:getBuildingVoByBtype(7)[1]
  -- 新增超时空补给舰建筑开启提示
  if (buildVo ~=nil and buildVo.level and self.lastClickLevel and buildVo.level>self.lastClickLevel and (portScene.toHomeBuildId~=nil or portScene.toOilBuildId~=nil)) or tenderVoApi:checkMapNewPrompt()==true then
    self.guideHelperDialogSp:setPosition(ccp(G_VisibleSizeWidth,300))
    self.guideHelperDialogSp:setVisible(true)
    local newLb = self.guideHelperDialogSp:getChildByTag(1)
    newLb:stopAllActions()
    local fadeOut = CCFadeTo:create(0.5,100)
    local fadeIn = CCFadeTo:create(0.5,255)
    local delay = CCDelayTime:create(2)
    local arr = CCArray:create()
    arr:addObject(fadeOut)
    arr:addObject(fadeIn)
    arr:addObject(delay)
    local seq = CCSequence:create(arr)
    local repeatForever=CCRepeatForever:create(seq)
    newLb:runAction(repeatForever)
  else
    local newLb = self.guideHelperDialogSp:getChildByTag(1)
    if newLb then
        newLb:stopAllActions()
    end
    self.guideHelperDialogSp:setPosition(ccp(0,999999999))
    self.guideHelperDialogSp:setVisible(false)
  end
end


function mainUI:playerLevelUpgrade()
    -- if self.btnBar3 then
    --     self.btnBar3:resetBtn()
    -- end
  if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ko" and ( G_curPlatName()~="0" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015004" and G_curPlatName()~="9005001" and G_curPlatName()~="9005002" and G_curPlatName()~="9005047")  then
    do return end
  end
  G_removeFlicker(sceneGame)
  if self.playerLevelUpgradeSp ~=nil then
    self.playerLevelUpgradeSp:removeFromParentAndCleanup(true)
    self.playerLevelUpgradeSp=nil
  end
  local spName="levelUpgradeSp.png" 
  
  self.playerLevelUpgradeSp=CCSprite:createWithSpriteFrameName(spName)
  -- self.playerLevelUpgradeSp:setVisible(true)
  self.playerLevelUpgradeSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
  self.playerLevelUpgradeSp:setScale(0)
  sceneGame:addChild(self.playerLevelUpgradeSp,1001)
  G_addLevelUpFlicker(sceneGame,3.5,3.5,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2),1000)
  local function spHide()
    if self.playerLevelUpgradeSp then
      G_removeFlicker(sceneGame)
      self.playerLevelUpgradeSp:removeFromParentAndCleanup(true)
      self.playerLevelUpgradeSp=nil
    end
  end
  local func = CCCallFunc:create(spHide)
  local delay1 = CCDelayTime:create(0.6)
  local scaleto = CCScaleTo:create(0.15,1,1)
  local delay2 = CCDelayTime:create(0.5)
  local moveTo = CCMoveTo:create(0.7,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+30))
  local fadeOut = CCFadeOut:create(0.7)
  local spawn = CCSpawn:createWithTwoActions(moveTo,fadeOut)
  local arr = CCArray:create()
  arr:addObject(delay1)
  arr:addObject(scaleto)
  arr:addObject(delay2)
  arr:addObject(spawn)
  arr:addObject(func)
  local seq = CCSequence:create(arr)
  self.playerLevelUpgradeSp:runAction(seq)
end


function mainUI:playerLevelUpgradeNew()

    -- if self.btnBar3 then
    --     self.btnBar3:resetBtn()
    -- end
    -- 背景
    if self.newPlayerLevelUpgradeBg ~=nil then
        self.newPlayerLevelUpgradeBg:removeFromParentAndCleanup(true)
        self.newPlayerLevelUpgradeBg=nil
    end

    local function bgTouch()
        if self.newPlayerLevelUpgradeBg then
            self.newPlayerLevelUpgradeBg:stopAllActions()
            self.newPlayerLevelUpgradeBg:removeFromParentAndCleanup(true)
            self.newPlayerLevelUpgradeBg = nil
        end
    end

    self.newPlayerLevelUpgradeBg = G_addScale9Sp(sceneGame, ccp(0, 0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, G_SH), {layerNum=3, anchorCcp=ccp(0,0), childNum=1000, opacity=180, callFun=bgTouch})
    self.newPlayerLevelUpgradeBg:setTouchPriority(-30)

    ------------------- 动画 -------------------

    -- 数字背景
    local numBg=CCSprite:createWithSpriteFrameName("playerLevelUp_numBg.png")
    numBg:setAnchorPoint(ccp(0.5, 0.5))
    numBg:setPosition(ccp(G_SW/2 - 7, G_SH/2))
    self.newPlayerLevelUpgradeBg:addChild(numBg, 1)
    numBg:setOpacity(0)
    numBg:setScale(0)

    local numBgFade = CCFadeTo:create(0.56, 255)
    local numBgScale = CCScaleTo:create(0.56, 1)
    local numBgSpawn = G_getActionSpawn({numBgFade,numBgScale})
    local numBgSeq = G_getActionSequence({CCDelayTime:create(0.21), numBgSpawn})
    numBg:runAction(numBgSeq)

    -- 数字
    self:setLevelNum(self.newPlayerLevelUpgradeBg, 2)

    local midX = G_getW(self.newPlayerLevelUpgradeBg)/2
    local midY = G_getH(self.newPlayerLevelUpgradeBg)/2

    -- 爆点
    local effSp = G_addOneEff(self.newPlayerLevelUpgradeBg, ccp(midX, midY), 16, "playerLevelUp_lightEff_",{delay=0.07,isblend=false,childNum=3,isOne=true, scale=2.4})
    G_setBlendFunc(effSp, GL_SRC_ALPHA, GL_ONE)

    -- 等级提升文字背景
    local txtBg = CCSprite:createWithSpriteFrameName("playerLevelUp_txtBg.png")
    txtBg:setAnchorPoint(ccp(0.5, 0))
    txtBg:setPosition(ccp(midX, midY*2-350))
    txtBg:setOpacity(0)
    self.newPlayerLevelUpgradeBg:addChild(txtBg, 1)
    local delay1 = CCDelayTime:create(0.2)
    local fadeTo1 = CCFadeTo:create(0.07, 255)
    local seq1 = G_getActionSequence({delay1, fadeTo1})
    txtBg:runAction(seq1)

    -- 横光
    local lightSp = CCSprite:createWithSpriteFrameName("playerLevelUp_num_horLight.png")
    lightSp:setAnchorPoint(ccp(0.5, 0.5))
    lightSp:setPosition(ccp(midX, txtBg:getPositionY()))
    lightSp:setOpacity(0)
    self.newPlayerLevelUpgradeBg:addChild(lightSp, 3)

    local lightSpSeq = G_getActionSequence({CCDelayTime:create(0.33), CCFadeTo:create(0.1, 255)}) 
    lightSp:runAction(lightSpSeq)

    -- 等级提升文字
    local txtPic = "playerLevelUp_txt_en.png"
    if G_getCurChoseLanguage()=="cn" then
        txtPic = "playerLevelUp_txt_cn.png"
    end
    local upgradeTxtSp = CCSprite:createWithSpriteFrameName(txtPic)
    upgradeTxtSp:setAnchorPoint(ccp(0.5, 0))
    upgradeTxtSp:setPosition(ccp(midX, midY*2-350))
    upgradeTxtSp:setScale(2.0)
    upgradeTxtSp:setOpacity(0)

    local txtScale = CCScaleTo:create(0.07, 1)
    local txtFade = CCFadeTo:create(0.07, 255)
    local txtPicSpawn = G_getActionSpawn({txtScale, txtFade})


    local txtPicSeq = G_getActionSequence({CCDelayTime:create(0.2), txtPicSpawn}) 
    upgradeTxtSp:runAction(txtPicSeq)
    self.newPlayerLevelUpgradeBg:addChild(upgradeTxtSp, 2)

    local function effectEndHandler()
        if self.newPlayerLevelUpgradeBg then
            self.newPlayerLevelUpgradeBg:stopAllActions()
            self.newPlayerLevelUpgradeBg:removeFromParentAndCleanup(true)
            self.newPlayerLevelUpgradeBg = nil
        end
    end
    local effectEndFunc = CCCallFunc:create(effectEndHandler)
    local levelUpgradeBgSeq = G_getActionSequence({CCDelayTime:create(1.6), effectEndFunc}) 
    self.newPlayerLevelUpgradeBg:runAction(levelUpgradeBgSeq)

    ------------------- 动画 -------------------

end

function mainUI:setLevelNum(parent, zOrder)
    local playerLv = playerVoApi:getPlayerLevel()
    local len = string.len(playerLv)
    local scale = 1
    if len == 1 then
        scale = 0.8
    elseif len == 2 then
        scale = 0.6
    else
        scale = 0.5
    end
    local numBgHeight = 160 * scale
    local saleNumBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function( ... ) end)
    parent:addChild(saleNumBg, zOrder)

    local midY = numBgHeight*0.5

    local spPic = "playerLevelUp_num_"
    local sx = 0


    for i=1, len do
        local picStr=spPic..string.sub(playerLv, i, i)..".png"
        local sp2=G_addSp(saleNumBg, ccp(sx,midY), picStr, {anchorCcp=ccp(0,0.5)})
        sx = sp2:getPositionX()+sp2:getContentSize().width*scale
        sp2:setOpacity(0)
        sp2:setScale(0)

        -- 动画
        local levelNumFade = CCFadeTo:create(0.56, 255)
        local levelNumScale = CCScaleTo:create(0.56, scale)
        local levelNumSpawn = G_getActionSpawn({levelNumFade,levelNumScale})
        local levelNumSeq = G_getActionSequence({CCDelayTime:create(0.21),levelNumSpawn})
        sp2:runAction(levelNumSeq)
    end

    saleNumBg:setContentSize(CCSizeMake(sx, numBgHeight))
    saleNumBg:setAnchorPoint(ccp(0.5,0.5))
    saleNumBg:setPosition(getCenterPoint(parent))
    saleNumBg:setOpacity(0)
end

function mainUI:commandedLevelUpgrade()
    G_sendGerEvent("e2004")
  if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ko" and ( G_curPlatName()~="0" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015004" and G_curPlatName()~="9005001" and G_curPlatName()~="9005002" and G_curPlatName()~="9005047") then
    do return end
  end
  G_removeFlicker(sceneGame)
  if self.commandedLevelUpgradeSp ~=nil then
    self.commandedLevelUpgradeSp:removeFromParentAndCleanup(true)
    self.commandedLevelUpgradeSp=nil
  end
  local spName="commandedLevelUpSp.png" 

  self.commandedLevelUpgradeSp=CCSprite:createWithSpriteFrameName(spName)
  -- self.playerLevelUpgradeSp:setVisible(true)
  self.commandedLevelUpgradeSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
  self.commandedLevelUpgradeSp:setScale(0)
  sceneGame:addChild(self.commandedLevelUpgradeSp,1003)
  G_addLevelUpFlicker(sceneGame,3.5,3.5,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2),1002)
  local function spHide()
    if self.commandedLevelUpgradeSp then
      G_removeFlicker(sceneGame)
      self.commandedLevelUpgradeSp:removeFromParentAndCleanup(true)
      self.commandedLevelUpgradeSp=nil
    end
  end
  local func = CCCallFunc:create(spHide)
  local delay1 = CCDelayTime:create(0.6)
  local scaleto = CCScaleTo:create(0.15,1,1)
  local delay2 = CCDelayTime:create(0.5)
  local moveTo = CCMoveTo:create(0.7,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+30))
  local fadeOut = CCFadeOut:create(0.7)
  local spawn = CCSpawn:createWithTwoActions(moveTo,fadeOut)
  local arr = CCArray:create()
  arr:addObject(delay1)
  arr:addObject(scaleto)
  arr:addObject(delay2)
  arr:addObject(spawn)
  arr:addObject(func)
  local seq = CCSequence:create(arr)
  self.commandedLevelUpgradeSp:runAction(seq)
end


function mainUI:skillLevelUpgrade()
  if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" and G_getCurChoseLanguage()~="ko"  and ( G_curPlatName()~="0" and G_curPlatName()~="9015001" and G_curPlatName()~="9015002" and G_curPlatName()~="9015004" and G_curPlatName()~="9005001" and G_curPlatName()~="9005002" and G_curPlatName()~="9005047") then
    do return end
  end
  G_removeFlicker(sceneGame)
  if self.skillLevelUpgradeSp ~=nil then
    self.skillLevelUpgradeSp:removeFromParentAndCleanup(true)
    self.skillLevelUpgradeSp=nil
  end
  local spName="skillLevelUpSp.png" 

  self.skillLevelUpgradeSp=CCSprite:createWithSpriteFrameName(spName)
  -- self.playerLevelUpgradeSp:setVisible(true)
  self.skillLevelUpgradeSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2)
  self.skillLevelUpgradeSp:setScale(0)
  sceneGame:addChild(self.skillLevelUpgradeSp,1005)
  G_addLevelUpFlicker(sceneGame,3.5,3.5,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2),1004)
  local function spHide()
    if self.skillLevelUpgradeSp then
      G_removeFlicker(sceneGame)
      self.skillLevelUpgradeSp:removeFromParentAndCleanup(true)
      self.skillLevelUpgradeSp=nil
    end
  end
  local func = CCCallFunc:create(spHide)
  local delay1 = CCDelayTime:create(0.6)
  local scaleto = CCScaleTo:create(0.15,1,1)
  local delay2 = CCDelayTime:create(0.5)
  local moveTo = CCMoveTo:create(0.7,ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2+30))
  local fadeOut = CCFadeOut:create(0.7)
  local spawn = CCSpawn:createWithTwoActions(moveTo,fadeOut)
  local arr = CCArray:create()
  arr:addObject(delay1)
  arr:addObject(scaleto)
  arr:addObject(delay2)
  arr:addObject(spawn)
  arr:addObject(func)
  local seq = CCSequence:create(arr)
  self.skillLevelUpgradeSp:runAction(seq)
end

function mainUI:switchTomorrowPowerSurge()
    -- -- 明日战力暴增开关
    -- if base.isNd~=1 then
    --     do return end
    -- else
    --     --  判断是否已经领取奖励
    --     if base.nextDay~=nil then
    --         -- 如果按钮存在，移除按钮
    --         if self and self.tomorrowPowerSp~=nil then
    --             self.m_rightTopIconTab.flicker8:removeFromParentAndCleanup(true)
    --             self.m_rightTopIconTab.flicker8 = nil
    --             self.m_rightTopIconTab.flickerFlag8 = nil

    --             self.tomorrowPowerSp:removeFromParentAndCleanup(true)
    --             self.tomorrowPowerSp = nil
    --             self.m_rightTopIconTab.icon8 = nil

    --             self:resetRightTopIconPos()
    --         end
    --         do return end
    --     end
    -- end
    -- -- 明日战力暴增按钮为空，则初始化
    -- if self and self.tomorrowPowerSp==nil then
    --     local function tomorrowPowerFunc()
            
    --     end

    --     self.tomorrowPowerSp = LuaCCSprite:createWithSpriteFrameName("mainBtnShip.png",tomorrowPowerFunc)
    --     local scaleX = 1 --105/self.tomorrowPowerSp:getContentSize().width
    --     self.tomorrowPowerSp:setAnchorPoint(ccp(0.5,0.5))
    --     self.tomorrowPowerSp:setPosition(ccp(G_VisibleSizeWidth-self.tomorrowPowerSp:getContentSize().width/2-250,G_VisibleSizeHeight-155))
    --     self.myUILayer:addChild(self.tomorrowPowerSp,1)
    --     self.tomorrowPowerSp:setTouchPriority(-24)
    --     self.tomorrowPowerSp:setScale(scaleX)

    --     -- 倒计时
    --     local function cellClick( ... )
    --     end

    --     local timeBg = LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",CCRect(5, 5, 1, 1),cellClick)
    --     timeBg:setContentSize(CCSizeMake(108, 30))
    --     timeBg:setScale(self.m_iconScaleX)
    --     timeBg:setAnchorPoint(ccp(0.5,0))
    --     timeBg:setPosition(ccp(self.tomorrowPowerSp:getContentSize().width/2,4))
    --     timeBg:setTag(2)
    --     self.tomorrowPowerSp:addChild(timeBg,2)
        
    --     local needTime = G_getWeeTs(playerVoApi:getRegdate()) + 24*3600 - base.serverTime
    --     if needTime<=0 then
    --         needTime = 0
    --     end
    --     local showTime = GetTimeStr(needTime)
    --     self.tomorrowPowerLabel = GetTTFLabel(tostring(showTime),30)
    --     self.tomorrowPowerLabel:setAnchorPoint(ccp(0.5,0.5))
    --     self.tomorrowPowerLabel:setPosition(ccp(timeBg:getContentSize().width/2,timeBg:getContentSize().height/2))
    --     timeBg:addChild(self.tomorrowPowerLabel)
    --     self.tomorrowPowerLabel:setColor(G_ColorYellowPro2)
        
    --     if G_curPlatName()~="9006001" and G_curPlatName()~="9006002" and G_getCurChoseLanguage()~="ru" then
    --         -- 下方加个文字label
    --         local posX = self.tomorrowPowerSp:getContentSize().width/2
    --         local posY = -14
    --         local tomorrowPowerLabel = GetTTFLabel(getlocal("powerSurgeTitle2"),18)
    --         tomorrowPowerLabel:setAnchorPoint(ccp(0.5,0))
    --         tomorrowPowerLabel:setScale(1/scaleX)
    --         tomorrowPowerLabel:setColor(G_Color_Build_Name)
    --         tomorrowPowerLabel:setPosition(ccp(posX,posY))
    --         tomorrowPowerLabel:setTag(1)
    --         self.tomorrowPowerSp:addChild(tomorrowPowerLabel,1)
    --         -- 添加文字阴影
    --         self:addIconBottomLabel(tomorrowPowerLabel)
    --     end
        
    --     self.m_rightTopIconTab.icon8=self.tomorrowPowerSp
    --     -- 刷新右上角按钮位置
    --     self:resetRightTopIconPos()
    -- end
    -- if self.tomorrowPowerLabel~=nil then
    --     local needTime = G_getWeeTs(playerVoApi:getRegdate()) + 24*3600 - base.serverTime
    --     if needTime<=0 then
    --         needTime = 0
    --     end
    --     local showTime = GetTimeStr(needTime)
    --     self.tomorrowPowerLabel:setString(tostring(showTime))
    -- end
    -- -- 能领奖添加转圈动画
    -- if G_getWeeTs(base.serverTime)~=G_getWeeTs(playerVoApi:getRegdate()) then
    --     if self.m_rightTopIconTab.flicker8==nil and self.tomorrowPowerSp~=nil then --/(scaleX/2)
    --         local scaleX = 1
    --         if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --             self.m_rightTopIconTab.flickerFlag8 = true--这里的true代码有转圈，但是因为当前按钮折叠所以转圈才没加
    --         else
    --             self.m_rightTopIconTab.flicker8 = G_addFlicker(self.tomorrowPowerSp,1/(scaleX/2),1/(scaleX/2))
    --         end
    --     end
    -- else
    --     if self and self.m_rightTopIconTab.flicker8~=nil then
    --         self.m_rightTopIconTab.flicker8:removeFromParentAndCleanup(true)
    --         self.m_rightTopIconTab.flicker8 = nil
    --     end
    --     self.m_rightTopIconTab.flickerFlag8 = nil
    -- end
end

function mainUI:updatePlayerPhoto()
    if self.mySpriteLeft == nil then
        do return end
    end
    local picId = playerVoApi:getPic()
    local oldPersonPhoto = self.mySpriteLeft:getChildByTag(767)
    if oldPersonPhoto ~= nil then
        oldPersonPhoto:removeFromParentAndCleanup(true)
    end

    local personPhoto = playerVoApi:getPlayerPhotoSpById(picId)
    personPhoto:setAnchorPoint(ccp(0.5,0.5))
    if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
        personPhoto:setAnchorPoint(ccp(0.5,0))
        personPhoto:setScale(80/personPhoto:getContentSize().width)
        personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,6))
    elseif base.newMainUi==1 then
        personPhoto:setScale(75/personPhoto:getContentSize().width)
        personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,self.mySpriteLeft:getContentSize().height/2+7))
    else
        personPhoto:setScale(93/personPhoto:getContentSize().width)
        personPhoto:setPosition(ccp(self.mySpriteLeft:getContentSize().width/2,self.mySpriteLeft:getContentSize().height/2+7))
    end
    personPhoto:setTag(767)
    self.mySpriteLeft:addChild(personPhoto,4)
    self:setLastChat(true)
end


function mainUI:showGoldFloaterAnim(pos,rewardNum)
  local value
  if rewardNum > 20 then
      value = 10
  elseif rewardNum > 15 then
      value = 8
  elseif rewardNum > 10 then
      value = 6
  elseif rewardNum > 4 then
      value = 5
  elseif rewardNum > 2 then
      value = rewardNum
  else
      value = 2
  end
  
  local index = 0
  local scheIndex
  local iconPos = self.mySpriteMain:convertToNodeSpace(pos)
  if iconPos.x > 600 then
       iconPos = ccp(iconPos.x - 100,iconPos.y)
  end
  local function glodAnim()
      local mX = math.random(1,100)
      local random = math.random()
      local goldIconPos
      if random > 0.5 then
        goldIconPos = ccp(iconPos.x + mX, iconPos.y)
      else
        goldIconPos = ccp(iconPos.x - mX, iconPos.y)
      end

      local icon=CCSprite:createWithSpriteFrameName("gold_1.png")
      icon:setAnchorPoint(ccp(0.5,0.5))
      icon:setPosition(goldIconPos)
      self.mySpriteMain:addChild(icon,99)

      local acArr = CCArray:create()
      local function removeAnim()

            local scaleBig = 2
            if base.newMainUi==1 then
                scaleBig = 1.3
            end

          local scaleToBig = CCScaleTo:create(0.1,scaleBig)
          local scaleToNormal = CCScaleTo:create(0.1,1)
          
          --按钮缩放
          local acArr=CCArray:create()
          acArr:addObject(scaleToBig)
          acArr:addObject(scaleToNormal)
          acArr:addObject(scaleToBig)
          acArr:addObject(scaleToNormal)
          
          local seq=CCSequence:create(acArr)
          self.goldSpForAnim:stopAllActions()
          self.goldSpForAnim:runAction(seq)

          icon:stopAllActions()
          icon:removeFromParentAndCleanup(true)
          icon = nil
      end
      local func = CCCallFunc:create(removeAnim)
          
      

      local  spcArr=CCArray:create()
      for kk=1,5 do
          local nameStr="gold_"..kk..".png"
          local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
          spcArr:addObject(frame)
      end
      local animation=CCAnimation:createWithSpriteFrames(spcArr)
      animation:setDelayPerUnit(0.03)
      local animate=CCAnimate:create(animation)

      local iconMoveToPos = ccp(self.mySpriteMain:getContentSize().width - 62 - 25,self.mySpriteMain:getContentSize().height-48 - 20)
      
      local moveTo = CCMoveTo:create(1,iconMoveToPos)
      acArr:addObject(moveTo)
      acArr:addObject(func)

      local repeatForever=CCRepeatForever:create(animate)
      local seq1=CCSequence:create(acArr)
      -- local seq = CCSpawn:createWithTwoActions(repeatForever,seq1)
      icon:runAction(seq1)
      icon:runAction(repeatForever)
      index = index + 1
      if index == value then
         CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(scheIndex)
      end
  end

  scheIndex=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(glodAnim,0.2,false)
  
  if rewardNum then
    local rewardLb=GetTTFLabel("x"..rewardNum,34)
    rewardLb:setAnchorPoint(ccp(0.5,0.5))
    rewardLb:setPosition(ccp(iconPos.x, iconPos.y))
    self.mySpriteMain:addChild(rewardLb,100)
    
    local rmoveTo = CCMoveTo:create(0.3,ccp(iconPos.x, iconPos.y + 100))
    local rfadeOut = CCFadeOut:create(0.3)
    local moveAndOut = CCArray:create()
    moveAndOut:addObject(rmoveTo)
    moveAndOut:addObject(rfadeOut)
    local moveAndFadeOut = CCSpawn:create(moveAndOut)

    local function removerAnim()
      rewardLb:stopAllActions()
      rewardLb:removeFromParentAndCleanup(true)
      rewardLb = nil
    end
    local rfunc = CCCallFunc:create(removerAnim)

    local rseq = CCSequence:createWithTwoActions(moveAndFadeOut,rfunc)
    rewardLb:runAction(rseq)
  end
end

function mainUI:showPropFloaterAnim(pos,rewardStr)
    local iconPos = self.mySpriteDown:convertToNodeSpace(pos)

    local icon=CCSprite:createWithSpriteFrameName("boxIcon.png")
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(iconPos)
    self.mySpriteDown:addChild(icon,99)

    local acArr = CCArray:create()

    local function removeAnim()
        -- local goldMenu = self.mySpriteMain:getChildByTag(1)

        local scaleToBig = CCScaleTo:create(0.1,1.2)
        local scaleToNormal = CCScaleTo:create(0.1,1)

        local acArr=CCArray:create()
        acArr:addObject(scaleToBig)
        acArr:addObject(scaleToNormal)
        acArr:addObject(scaleToBig)
        acArr:addObject(scaleToNormal)
        
        local seq=CCSequence:create(acArr)
        self.m_functionBtnTb["b5"]:runAction(seq)

        icon:stopAllActions()
        icon:removeFromParentAndCleanup(true)
        icon = nil
    end
    local func = CCCallFunc:create(removeAnim)   

    local moveTo1 = CCMoveTo:create(0.3,ccp(self.mySpriteDown:getContentSize().width - G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    local scaleto1 = CCScaleTo:create(0.2,1.4)
    local delay = CCDelayTime:create(0.4)
    local scaleto2 = CCScaleTo:create(0.2,1)

    local moveTo2 = CCMoveTo:create(0.3,ccp(413,58))
    acArr:addObject(moveTo1)
    acArr:addObject(scaleto1)
    acArr:addObject(delay)
    acArr:addObject(scaleto2)
    acArr:addObject(moveTo2)
    acArr:addObject(func)
    mainUI:reloadTv()

    local seq=CCSequence:create(acArr)
    icon:runAction(seq)

    if rewardStr then
      local rewardLb=GetTTFLabel(rewardStr,26)
      rewardLb:setAnchorPoint(ccp(0.5,0.5))
      rewardLb:setPosition(ccp(iconPos.x + rewardLb:getContentSize().width/2 + 65, iconPos.y))
      self.mySpriteDown:addChild(rewardLb,100)

      local rMoveTo1 = CCMoveTo:create(0.3,ccp(self.mySpriteDown:getContentSize().width - G_VisibleSizeWidth/2 + rewardLb:getContentSize().width/2 + 65,G_VisibleSizeHeight/2))
      local rscaleto1 = CCScaleTo:create(0.2,1.4)
      local rdelay = CCDelayTime:create(0.4)
      local rscaleto2 = CCScaleTo:create(0.2,1)
      local rfadeOut = CCFadeOut:create(0.3)
      local rMoveTo2 = CCMoveTo:create(0.3,ccp(self.mySpriteDown:getContentSize().width - G_VisibleSizeWidth/2 + rewardLb:getContentSize().width/2 + 65,G_VisibleSizeHeight/2 + 100))
      local function removerAnim()
        rewardLb:stopAllActions()
        rewardLb:removeFromParentAndCleanup(true)
        rewardLb = nil
      end
      local rfunc = CCCallFunc:create(removerAnim)
      
      local moveAndOut = CCArray:create()
      moveAndOut:addObject(rMoveTo2)
      moveAndOut:addObject(rfadeOut)
      local moveAndFadeOut = CCSpawn:create(moveAndOut)

      local rArr = CCArray:create()
      rArr:addObject(rMoveTo1)
      rArr:addObject(rscaleto1)
      rArr:addObject(rdelay)
      rArr:addObject(rscaleto2)
      rArr:addObject(moveAndFadeOut)
      rArr:addObject(rfunc)
      local rseq = CCSequence:create(rArr)
      rewardLb:runAction(rseq)
    end
end

function mainUI:showEggFloaterAnim(pos,rewardNum)
    local iconPos = self.mySpriteMain:convertToNodeSpace(pos)

    local icon=CCSprite:createWithSpriteFrameName("searchEasterEgg1.png")
    icon:setAnchorPoint(ccp(0.5,0.5))
    icon:setPosition(iconPos)
    self.mySpriteMain:addChild(icon,100)
    icon:setScale(0.5)

    local acArr = CCArray:create()
    local function removeAnim()

        local scaleToBig = CCScaleTo:create(0.1,self.m_iconScaleX * 2)
        local scaleToNormal = CCScaleTo:create(0.1,self.m_iconScaleX)
        
        --按钮缩放
        local acArr=CCArray:create()
        acArr:addObject(scaleToBig)
        acArr:addObject(scaleToNormal)
        acArr:addObject(scaleToBig)
        acArr:addObject(scaleToNormal)
        
        local seq=CCSequence:create(acArr)
        self.m_acAndNoteSp:stopAllActions()
        self.m_acAndNoteSp:runAction(seq)

        icon:stopAllActions()
        icon:removeFromParentAndCleanup(true)
        icon = nil
    end
    local func = CCCallFunc:create(removeAnim)
        
    local iconMoveToPos = ccp(self.mySpriteMain:getContentSize().width - 55,self.mySpriteMain:getContentSize().height-140)
    
    local moveTo = CCMoveTo:create(0.8,iconMoveToPos)
    acArr:addObject(moveTo)
    acArr:addObject(func)

    local seq1=CCSequence:create(acArr)
    icon:runAction(seq1)

    if rewardNum then
      local rewardLb=GetTTFLabel("x"..rewardNum,34)
      rewardLb:setAnchorPoint(ccp(0.5,0.5))
      rewardLb:setPosition(ccp(iconPos.x + rewardLb:getContentSize().width/2 + 20, iconPos.y))
      self.mySpriteMain:addChild(rewardLb,100)

      local acArr = CCArray:create()
      local function removeAnim()
          rewardLb:stopAllActions()
          rewardLb:removeFromParentAndCleanup(true)
          rewardLb = nil
      end
      local func = CCCallFunc:create(removeAnim)
          
      local iconMoveToPos = ccp(self.mySpriteMain:getContentSize().width - 55+rewardLb:getContentSize().width/2+15,self.mySpriteMain:getContentSize().height-140)
      
      local moveTo = CCMoveTo:create(0.8,iconMoveToPos)
      acArr:addObject(moveTo)
      acArr:addObject(func)

      local seq1=CCSequence:create(acArr)
      rewardLb:runAction(seq1)
    end
end

function mainUI:showFloaterAnim(pos,isGold,rewardStr,rewardNum,eggNum)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/piaofuwu/goldAnimImage.plist")
    if isGold then
    --if true then
      self:showGoldFloaterAnim(pos,rewardNum)
    else
      self:showPropFloaterAnim(pos,rewardStr)
    end

    if eggNum then
      if G_isArab() == true then
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
      else
          CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
      end
      self:showEggFloaterAnim(pos,eggNum)
    end
end

-- 隐藏左侧快捷键按钮
function mainUI:hideLeftQuickBtn()

    if self.myUILayer~=nil then
        local leftMenu = tolua.cast(self.myUILayer:getChildByTag(19801),"CCMenu")
        if leftMenu~=nil then
            leftMenu:setVisible(false)
            leftMenu:setPosition(ccp(-9999,-9999))
        end
        if self.m_luaSpTab==nil then
            do return end
        end
        for k,v in pairs(self.m_luaSpTab) do
            -- 先停止move动画 再设置pos 
            v:stopAllActions()
            if v:getTag()==108 then
                if v:isVisible()==true then
                    v:setVisible(false)
                    v:setPosition(ccp(-9999,-9999))
                end
            else
                v:setPosition(ccp(-9999,-9999))
            end
        end
    end
end

-- 显示左侧快捷键按钮
function mainUI:showLeftQuickBtn()

    if self.myUILayer~=nil then
        -- 缩放按钮
        local leftMenu = tolua.cast(self.myUILayer:getChildByTag(19801),"CCMenu")
        if leftMenu~=nil then
            leftMenu:setVisible(true)
            if self.m_pointLuaSp~=nil then
                if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
                    leftMenu:setPosition(self.m_pointLuaSp.x,self.m_pointLuaSp.y-20)
                else
                    leftMenu:setPosition(self.m_pointLuaSp)
                end
            end
        end
        if self.m_luaSpTab==nil then
            do return end
        end
        local showFlag = 0
        -- 判断当前显示状态
        if self.m_menuToggleSmall~=nil then
            showFlag = self.m_menuToggleSmall:getSelectedIndex()
        end

        for k,v in pairs(self.m_luaSpTab) do
            if showFlag==0 then
                v:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y))
            else
                if v:getTag()~=108 then
                    v:setPosition(ccp(self.m_pointLuaSp.x,self.m_pointLuaSp.y-k*self.m_skillHeigh-k*self.m_dis-self.m_dis))
                end
            end
        end
    end

end

-- 初始化行军缩略信息面板
function mainUI:initMiniFleetSlotLayer()
    if self.miniFleetSlotLayer==nil then
        -- 获取出征table 判断是否还有数据没显示
        self.fleetSlotTab = attackTankSoltVoApi:getAllAttackTankSlots()
        if self.fleetSlotTab==nil or (#self.fleetSlotTab<=0) then
            do return end
        end

        self.fleetSlotStatus = 1 -- 当前队列展示状态 0:缩起 1:展开 2:正在移动

        -- 收缩行军队列缩率面板
        local function pushMiniFleetFunc()
            PlayEffect(audioCfg.mouseClick)
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            if self.fleetSlotStatus == 2 then
                do return end
            end
            if self.miniFleetSlotLayer and tolua.cast(self.miniFleetSlotLayer,"LuaCCScale9Sprite") then
                local time = 0.07 * #self.fleetSlotTab
                if self.fleetSlotStatus == 1 then
                    local moveTo = CCMoveTo:create(time,ccp(0,self.miniFleetSlotLayer:getContentSize().height-2))
                    local function setIndexFunc()
                        self.fleetSlotStatus = 0
                        self.miniFleetSlotLayer:setVisible(false)
                        self.miniFleetSlotArrowSp:setRotation(0)
                    end
                    local indexCallBack = CCCallFunc:create(setIndexFunc)
                    local seq = CCSequence:createWithTwoActions(moveTo,indexCallBack)
                    self.miniFleetSlotLayer:runAction(seq)
                else
                    self.miniFleetSlotArrowSp:setRotation(180)
                    self.miniFleetSlotLayer:setVisible(true)
                    local moveTo = CCMoveTo:create(time,ccp(0,0))
                    local function setIndexFunc()
                        self.fleetSlotStatus = 1
                    end
                    local indexCallBack = CCCallFunc:create(setIndexFunc)
                    local seq = CCSequence:createWithTwoActions(moveTo,indexCallBack)
                    self.miniFleetSlotLayer:runAction(seq)
                end
                self.fleetSlotStatus = 2
            end
        end

        self.miniFleetSlotTitleSp = LuaCCSprite:createWithSpriteFrameName("ui22_slot_title.png",pushMiniFleetFunc)
        if self.miniFleetSlotTitleSp == nil then
            do return end
        end
        self.miniFleetSlotTitleSp:setAnchorPoint(ccp(0,1))
        self.miniFleetSlotTitleSp:setPosition(0,G_VisibleSize.height-77)
        self.miniFleetSlotTitleSp:setTouchPriority(-22)
        self.myUILayer:addChild(self.miniFleetSlotTitleSp,10)

        local titleLb = GetTTFLabel(getlocal("fleet_slot_title"),16)
        titleLb:setAnchorPoint(ccp(0,0.5))
        titleLb:setPosition(10,self.miniFleetSlotTitleSp:getContentSize().height/2)
        self.miniFleetSlotTitleSp:addChild(titleLb,1)

        self.miniFleetSlotArrowSp = CCSprite:createWithSpriteFrameName("ui22_slot_arrow.png")
        self.miniFleetSlotArrowSp:setPosition(self.miniFleetSlotTitleSp:getContentSize().width-self.miniFleetSlotArrowSp:getContentSize().width/2-10, self.miniFleetSlotTitleSp:getContentSize().height/2)
        self.miniFleetSlotArrowSp:setRotation(180)
        self.miniFleetSlotTitleSp:addChild(self.miniFleetSlotArrowSp,1)

        self.miniFleetSlotLayer = LuaCCScale9Sprite:createWithSpriteFrameName("ui22_slot_bg.png",CCRect(16, 16, 1, 1),function()end)
        if self.miniFleetSlotLayer==nil then
            do return end
        end
        -- 一行数据的高度是41个像素
        local layerHeight = self:getFleetSlotCellHeight()*(#self.fleetSlotTab)
        -- 82是2行数据的最小高度，40是title的高度，5是下边空出来的地方
        -- layerHeight = layerHeight<92 and (92+40) or (layerHeight+40)
        local layerSize = CCSizeMake(246,layerHeight)
        self.miniFleetSlotLayer:setContentSize(layerSize)
        self.miniFleetSlotLayer:setAnchorPoint(ccp(0,1))
        self.miniFleetSlotLayer:setPosition(ccp(0,0))
        self.miniFleetSlotTitleSp:addChild(self.miniFleetSlotLayer,-1)

        print("初始化行军队列的tableview")
        -- 初始化行军队列的tableview
        self:initFleetSlotTableView()
        -- 重新设置面板size
        -- self:resetFleetSlotLayerSize()
    end
end

function mainUI:getFleetSlotCellHeight()
    return 46
end

function mainUI:getSlotBtnPic(idx)
    return "ui22_slot_btn"..idx..".png"
end

-- 初始化行军缩略信息的tableview
function mainUI:initFleetSlotTableView()
    local isMoved=false
    local layerNum = 3
    local function tvHandler(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            local num = SizeOfTable(attackTankSoltVoApi:getAllAttackTankSlots())
            return num
        elseif fn=="tableCellSizeForIndex" then
            local cellWidth = self.miniFleetSlotLayer:getContentSize().width
            local cellHeight = self:getFleetSlotCellHeight()
            local tmpSize=CCSizeMake(cellWidth,cellHeight)
            return  tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell = CCTableViewCell:new()
            cell:autorelease()
            local cellWidth = self.miniFleetSlotLayer:getContentSize().width
            local cellHeight = self:getFleetSlotCellHeight()
            local travelIdx = idx 
            -- 获取出征table 判断是否还有数据没显示
            self.fleetSlotTab = attackTankSoltVoApi:getAllAttackTankSlots()
            -- 开始添加cell
            if self.fleetSlotTab[travelIdx+1]~=nil then  -- 出征
                local cellTankSlot = self.fleetSlotTab[travelIdx+1]
                -- 是否为海域争夺战队列
                local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(cellTankSlot)
                local rect = CCRect(0, 0, 50, 50)
                local capInSet = CCRect(25, 25, 1, 1)
                local function cellClick()
                    PlayEffect(audioCfg.mouseClick)
                    if G_checkClickEnable()==false then
                        do return end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    worldScene:focusTankSlotSp(cellTankSlot)
                end
                local backSprie = LuaCCScale9Sprite:createWithSpriteFrameName("LegionInputBg.png",capInSet,cellClick)
                backSprie:setContentSize(CCSizeMake(cellWidth-8, cellHeight-2))
                backSprie:ignoreAnchorPointForPosition(false)
                backSprie:setAnchorPoint(ccp(0.5,0.5))
                backSprie:setOpacity(0)
                backSprie:setPosition(ccp(cellWidth/2,cellHeight/2))
                backSprie:setTag(1000+travelIdx)
                backSprie:setIsSallow(false)
                backSprie:setTouchPriority(-20)
                cell:addChild(backSprie,1)
                -- 状态图标size
                local iconWidth = 45
                local nameStr = ""
                -- if cellTankSlot.type>0 and cellTankSlot.type<6 then
                --     nameStr = getlocal("world_island_"..cellTankSlot.type).." Lv."..cellTankSlot.level --.."("..cellTankSlot.targetid[1]..","..cellTankSlot.targetid[2]..")"
                -- else
                --     nameStr = cellTankSlot.tName.." Lv."..cellTankSlot.level
                -- end
                
                local nameSize=15
                local btnSize=20
                if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="fr" or G_getCurChoseLanguage()=="de" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="thai" then
                    nameSize=12
                    btnSize=13
                end
                
                local labName = GetTTFLabel(nameStr,nameSize)
                labName:setAnchorPoint(ccp(0.5,1))
                labName:setPosition(ccp(112,backSprie:getContentSize().height-3))
                backSprie:addChild(labName,3)
                local barName = "ui22_slot_bar1.png"
                local barBgName = "ui22_slot_barBg.png"
                -- local btnName = "ui22_slot_btn1.png"
                -- 采集或者协防状态
                if (cellTankSlot.isGather==2 or cellTankSlot.isGather==3) and cellTankSlot.bs==nil then
                    barName = "ui22_slot_bar2.png"
                end
                if isDomainWarSlot==true then
                    barName = "ui22_slot_bar3.png"
                elseif armyGatherVoApi:checkIsAllianceGather(cellTankSlot) then
                    barName = "ui22_slot_bar4.png"
                end
                AddProgramTimer(backSprie,ccp(labName:getPositionX(),10),9,12,"",barBgName,barName,11,nil,nil,nil,16)
                local moneyTimerSprite = tolua.cast(backSprie:getChildByTag(9),"CCProgressTimer")
                moneyTimerSprite.statusLb = labName
                self.tickFleetTimer[travelIdx+1]=moneyTimerSprite

                local armyStatus = armyGatherVoApi:checkIsAllianceGather(cellTankSlot)
                --判断如果不为采集满 并且不为协防已经到达那种 就显示正确的进度条
                if cellTankSlot.isGather~=3 and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 or armyStatus == armyGatherVoApi:getArriveCaptainStatus() then
                    local lefttime,totaletime = attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                    local per = (totaletime-lefttime)/totaletime*100
                    moneyTimerSprite:setPercentage(per)
                end
                local lbPer = tolua.cast(moneyTimerSprite:getChildByTag(12),"CCLabelTTF")
                lbPer:setAnchorPoint(ccp(0.5,0.5))
                lbPer:setPosition(moneyTimerSprite:getContentSize().width/2,moneyTimerSprite:getContentSize().height/2)
                lbPer:setFontSize(16)
                local iconSp -- 状态图标
                local processItem -- 处理按钮item
                if armyStatus and armyStatus < armyGatherVoApi:getArriveCaptainStatus() then
                    -- 集结图标
                    iconSp = armyGatherVoApi:getSlotIconSp(cellTankSlot)

                    local statusStr, timeStr = armyGatherVoApi:getSlotStr(cellTankSlot, armyStatus)

                    labName:setString(statusStr)
                    lbPer:setString(timeStr)
                    
                    local function processHandler(tag)
                        armyGatherVoApi:touchSlotOperateHandler(tag,cellTankSlot)
                    end
                    if armyStatus < armyGatherVoApi:getArriveCaptainStatus() then
                        self.armySlotBtnStatus = 100+armyStatus
                        local btnName = mainUI:getSlotBtnPic(3)
                        if gatherStatus == 1 or gatherStatus == 2 then
                            btnName = mainUI:getSlotBtnPic(1)
                        end
                        processItem = GetButtonItem6(btnName,processHandler,nil,nil,self.armySlotBtnStatus)
                        
                        if armyStatus == armyGatherVoApi:getPartnerWaitStatus() then -- 队长出发了  需要同步数据
                            armyGatherVoApi:requestGatherGetQueue(nil,nil, cellTankSlot)
                        end
                    end
                --情况1 采集中的时候
                elseif cellTankSlot.isGather==2 and cellTankSlot.bs==nil then
                    print("采集icon",cellTankSlot.type)
                    iconSp = CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(cellTankSlot))
                    iconSp:setTag(100)
                    local nowRes,maxRes = attackTankSoltVoApi:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)
                    local per = nowRes/maxRes*100
                    moneyTimerSprite:setPercentage(per)
                    if nowRes>=maxRes then
                       nowRes = maxRes
                    end
                    nameStr = getlocal("fleet_slot_state_gather")
                    labName:setString(nameStr)
                    -- lbPer:setString(getlocal("scheduleChapter",{FormatNumber(nowRes),FormatNumber(maxRes)}))
                    local time=GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId))
                    lbPer:setString(time)
                    local function backTouch()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if self.miniFleetSlotTv and self.miniFleetSlotTv:getIsScrolled()==true then
                            do return end
                        end
                        local nowRes,maxRes = attackTankSoltVoApi:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)
                        if nowRes<maxRes then
                            local function backSure()
                                local function serverBack(fn,data)
                                    if base:checkServerData(data)==true then
                                        self:clearFleetSlotTv()   
                                        enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                        eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                                    end
                                end
                                socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                            end
                            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),backSure,getlocal("dialog_title_prompt"),getlocal("fleetStaying"),nil,layerNum+1)
                        else
                            local function serverBack(fn,data)
                                if base:checkServerData(data)==true then
                                    self:clearFleetSlotTv()
                                    enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                    eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                                end
                             end
                            socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                        end 
                    end
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(2),backTouch)
                --情况2 采集满的时候
                elseif cellTankSlot.isGather==3 and cellTankSlot.bs==nil then
                    iconSp=CCSprite:createWithSpriteFrameName(attackTankSoltVoApi:getAttackIconName(cellTankSlot))
                    iconSp:setTag(101)
                    local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(cellTankSlot.slotId)
                    local per=100
                    moneyTimerSprite:setPercentage(per)
                    nameStr = getlocal("fleet_slot_state_gather_end")
                    labName:setString(nameStr)
                    -- labName:setPosition(ccp(labName:getPositionX(),backSprie:getContentSize().height/2+labName:getContentSize().height/2))
                    -- lbPer:setString(getlocal("scheduleChapter",{FormatNumber(maxRes),FormatNumber(maxRes)}))
                    lbPer:setString("")
                    local function backTouch()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if self.miniFleetSlotTv and self.miniFleetSlotTv:getIsScrolled()==true then
                            do return end
                        end
                        local function serverBack(fn,data)
                            if base:checkServerData(data)==true then
                                self:clearFleetSlotTv()
                                enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                            end
                        end
                        socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                    end
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(2),backTouch)
                --情况3 协防正在进行时
                elseif cellTankSlot.isHelp==1 and cellTankSlot.bs==nil and cellTankSlot.isGather~=4 and cellTankSlot.isGather~=5 then
                    iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                    -- local iconAttackSp = CCSprite:createWithSpriteFrameName("IconAttack.png")
                    -- iconAttackSp:setPosition(getCenterPoint(iconSp))
                    -- iconSp:addChild(iconAttackSp,1)
                    iconSp:setTag(104)
                    local function touch1()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if self.miniFleetSlotTv and self.miniFleetSlotTv:getIsScrolled()==true then
                            do return end
                        end
                        local function cronBack()
                            local function cronAttackCallBack(fn,data)
                                local retTb=G_Json.decode(tostring(data))
                                if base:checkServerData(data)==true then
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                        if open and vo.currentCost>0 and vo.rand>0 then
                                            local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                            vo:resetDiscountAndCost()
                                        end
                                    end
                                    for k,v in pairs(self.tickFleetTimer) do
                                        v:removeFromParentAndCleanup(true)
                                        v=nil
                                    end
                                    self:clearFleetSlotTv()
                                    if base.heroSwitch==1 then
                                        --请求英雄数据
                                        local function heroGetlistHandler(fn,data)
                                            local ret,sData=base:checkServerData(data)
                                            if ret==true then

                                            end
                                        end
                                        socketHelper:heroGetlist(heroGetlistHandler)
                                    end
                                end
                            end
                            local cronidSend=cellTankSlot.slotId;
                            local targetSend=cellTankSlot.targetid;
                            local attackerSend=playerVoApi:getUid()
                            socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack);
                        end
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                        if leftTime>=0 then
                            local needGemsNum=TimeToGems(leftTime)
                            local needGems=getlocal("speedUp",{needGemsNum})
                            if needGemsNum>playerVoApi:getGems() then --金币不足
                                GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                do return end
                            else
                                local addContent
                                local vo =activityVoApi:getActivityVo("speedupdisc")
                                if vo and activityVoApi:isStart(vo) then
                                    local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                    if open and vo.speedup and vo.speedup["troop"] then
                                      local speedCfg = vo.speedup["troop"]
                                      addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                    end
                                end
                                if addContent then
                                    smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                                else
                                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                                end
                            end
                        end
                    end
                    -- nameStr = getlocal("fleet_slot_state_go",{cellTankSlot.targetid[1],cellTankSlot.targetid[2]})
                    nameStr = "("..cellTankSlot.targetid[1]..","..cellTankSlot.targetid[2]..")"
                    labName:setString(nameStr)
                    local time=GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId))
                    lbPer:setString(time)
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),touch1) -- GetButtonItem(btnName,btnDownName,btnDownName,touch1,10,getlocal("accelerateBuild"),btnSize)
                --情况4 协防已经达到的时候
                elseif (cellTankSlot.isGather==4 or cellTankSlot.isGather==5) and cellTankSlot.bs==nil then
                    local strDefend=nil
                    local iconPic = "fleet_slot_state_help.png"
                    if cellTankSlot.isGather==4 then
                        strDefend=getlocal("standbying")
                    elseif cellTankSlot.isGather==5 then
                        strDefend=getlocal("defensing")
                        if isDomainWarSlot==true then
                            if cellTankSlot.seaWarFlag==1 then
                                strDefend=getlocal("allianceDomain_war_slot_occupy")
                                iconPic = "ad_fleet_attack_icon.png"
                            else
                                strDefend=getlocal("allianceDomain_war_slot_status_2")
                                iconPic = "ad_fleet_defense_icon.png"
                            end
                        end
                    end
                    iconSp=CCSprite:createWithSpriteFrameName(iconPic)
                    iconSp:setTag(105)
                    
                    local per=100
                    moneyTimerSprite:setPercentage(per)
                    labName:setString(strDefend)
                    lbPer:setString("")
                    lbPer:setVisible(false)
                    
                    local function backTouch()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if self.miniFleetSlotTv and self.miniFleetSlotTv:getIsScrolled()==true then
                            do return end
                        end
                            local function serverBack(fn,data)
                                if base:checkServerData(data)==true then
                                    self:clearFleetSlotTv()
                                    enemyVoApi:deleteEnemy(cellTankSlot.targetid[1],cellTankSlot.targetid[2])
                                end
                            end
                            if isDomainWarSlot==true then
                                local function sureToBackHandler()
                                    socketHelper:cronAttackBackForDomain(serverBack,cellTankSlot.slotId,cellTankSlot.targetid)
                                end
                                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureToBackHandler,getlocal("dialog_title_prompt"),getlocal("allianceDomain_war_slot_back_prompt"),nil,layerNum+1)
                            else
                                socketHelper:troopBack(cellTankSlot.slotId,serverBack)
                            end
                    end
                    local btnStr = getlocal("coverFleetBack")
                    -- if fireLandVoApi:checkAllianceGatherSlotFlag(cellTankSlot)==2 then
                    --     btnStr = getlocal("alliance_list_check_info")
                    -- end
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(2),backTouch)
                --情况5 返航的时候
                elseif cellTankSlot.bs~=nil then
                    local function touch1()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if self.miniFleetSlotTv and self.miniFleetSlotTv:getIsScrolled()==true then
                            do return end
                        end
                        
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                        if leftTime>=0 then
                            if isDomainWarSlot==true then
                                allianceDomainVoApi:showSpeedUpSmallDialog(layerNum+1,6,cellTankSlot.slotId,function()end)
                            else
                                local function speedBack()
                                    local function troopBackSpeedupCallBack(fn,data)
                                        local retTb=G_Json.decode(tostring(data))
                                        if base:checkServerData(data)==true then
                                            local vo =activityVoApi:getActivityVo("speedupdisc")
                                            if vo and activityVoApi:isStart(vo) then
                                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                                if open and vo.currentCost>0 and vo.rand>0 then
                                                    local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                                    vo:resetDiscountAndCost()
                                                end
                                            end
                                            for k,v in pairs(self.tickFleetTimer) do
                                                v:removeFromParentAndCleanup(true)
                                                v=nil
                                            end
                                            self:clearFleetSlotTv()
                                            self:resetFleetSlotLayerSize()
                                        end
                                    end
                                    if cellTankSlot~=nil then
                                        local cidSend=cellTankSlot.slotId
                                        socketHelper:troopBackSpeedup(cidSend,troopBackSpeedupCallBack)
                                    end
                                end
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})
                                if needGemsNum>playerVoApi:getGems() then --金币不足
                                    GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                    do return end
                                else
                                    local addContent
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                        if open and vo.speedup and vo.speedup["troop"] then
                                          local speedCfg = vo.speedup["troop"]
                                          addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                        end
                                    end
                                    if addContent then
                                        smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                                    else
                                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),speedBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                                    end
                                end
                            end
                        end
                    end
                    iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                    -- local iconReturnSp = CCSprite:createWithSpriteFrameName("IconReturn-.png")
                    -- iconReturnSp:setPosition(getCenterPoint(iconSp))
                    -- iconSp:addChild(iconReturnSp,1)
                    iconSp:setTag(102)
                    nameStr = getlocal("fleet_slot_state_back")
                    labName:setString(nameStr)
                    local time=GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId))
                    lbPer:setString(time)
                    processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),touch1)
                --情况6 部队前行中
                else
                    local function touch1()
                        PlayEffect(audioCfg.mouseClick)
                        if G_checkClickEnable()==false then
                            do return end
                        else
                            base.setWaitTime=G_getCurDeviceMillTime()
                        end
                        if self.miniFleetSlotTv and self.miniFleetSlotTv:getIsScrolled()==true then
                            do return end
                        end
                        
                        local leftTime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                        if leftTime>=0 then
                            if isDomainWarSlot==true then
                                allianceDomainVoApi:showSpeedUpSmallDialog(layerNum+1,6,cellTankSlot.slotId,function()end)
                            -- elseif fireLandVoApi:checkAllianceGatherSlotFlag(cellTankSlot)==1 then
                            --     -- 军团集结大队伍出征加速
                            --     local function speedCallBack()
                            --         self:clearFleetSlotTv()
                            --         self:resetFleetSlotLayerSize()
                            --     end
                            --     fireLandVoApi:gatherSlotSpeedUpHandler(speedCallBack,layerNum+1,cellTankSlot)
                            else
                                local function cronBack()
                                    local function cronAttackCallBack(fn,data)
                                        local ret,sData = base:checkServerData(data)
                                        if ret==true then
                                            if sData and sData.data and sData.data.gemCost then
                                                --print("~~~~~~~~~国土保卫战期间加速攻打入侵军花费的钻石：",sData.data.gemCost)
                                                local events = {invader_2={type=2,value=sData.data.gemCost}}
                                                statisticsHelper:behaviorEvents(events)
                                                statisticsHelper:behaviorEvents({},2,sData.data.gemCost,"invader_2")
                                            end
                                            local vo =activityVoApi:getActivityVo("speedupdisc")
                                            if vo and activityVoApi:isStart(vo) then
                                                local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                                if open and vo.currentCost>0 and vo.rand>0 then
                                                    local getTip=getlocal("activity_speedupdisc_realDis",{vo.currentCost,vo.rand})
                                                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getTip,28)
                                                    vo:resetDiscountAndCost()
                                                end
                                            end
                                            for k,v in pairs(self.tickFleetTimer) do
                                                v:removeFromParentAndCleanup(true)
                                                v=nil
                                            end
                                            if(cellTankSlot.targetid[1] and cellTankSlot.targetid[2])then
                                                eventDispatcher:dispatchEvent("worldScene.mineChange",{{x=cellTankSlot.targetid[1],y=cellTankSlot.targetid[2]}})
                                            end
                                            self:clearFleetSlotTv()
                                            self:resetFleetSlotLayerSize()
                                            if base.heroSwitch==1 then
                                                --请求英雄数据
                                                local function heroGetlistHandler(fn,data)
                                                    local ret,sData=base:checkServerData(data)
                                                    if ret==true then

                                                    end
                                                end
                                                socketHelper:heroGetlist(heroGetlistHandler)
                                            end
                                        end
                                    end
                                    local cronidSend=cellTankSlot.slotId
                                    local targetSend=cellTankSlot.targetid
                                    local attackerSend=playerVoApi:getUid()
                                    socketHelper:cronAttack(cronidSend,targetSend,attackerSend,1,cronAttackCallBack)
                                    
                                    if invaderVoApi and invaderVoApi:isOpen() > 0 then
                                        local events = {invader_1={type=1,value=1}}
                                        statisticsHelper:behaviorEvents(events)
                                        statisticsHelper:behaviorEvents({},1,1,"invader_1")
                                    end
                                end
                                local needGemsNum=TimeToGems(leftTime)
                                local needGems=getlocal("speedUp",{needGemsNum})                                
                                if needGemsNum>playerVoApi:getGems() then --金币不足
                                    print("金币不足，请充值面板")
                                    GemsNotEnoughDialog(nil,nil,needGemsNum-playerVoApi:getGems(),layerNum+1,needGemsNum)
                                    do return end
                                else
                                    print("确定是否加速面板")
                                    local addContent
                                    local vo =activityVoApi:getActivityVo("speedupdisc")
                                    if vo and activityVoApi:isStart(vo) then
                                        local open = acSpeedUpDiscVoApi:checkIfOpen("troop")
                                        if open and vo.speedup and vo.speedup["troop"] then
                                          local speedCfg = vo.speedup["troop"]
                                          addContent=getlocal("activity_speedupdisc_discount",{math.ceil(speedCfg[1]*needGemsNum),math.ceil(speedCfg[2]*needGemsNum)})
                                        end
                                    end
                                    --国土保卫战期间buff(折扣取值没有区间)
                                    if cellTankSlot.type == 100 and invaderVoApi then
                                        local buffEffected = invaderVoApi:checkIfBuffEffected(invaderVoApi.BUFF_TYPE_1)
                                        if buffEffected == true then
                                            if addContent then
                                                addContent = {addContent,getlocal("invader_buff_tip")}
                                            else
                                                local buffValueCfg = invaderVoApi:getBuffCfgValueByType(invaderVoApi.BUFF_TYPE_1)
                                                addContent = getlocal("invader_buff_discount",{math.ceil(needGemsNum*buffValueCfg)})
                                            end
                                        end
                                    end
                                    if addContent then
                                        smallDialog:showSureAndCancle2("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,addContent,nil,layerNum+1)
                                    else
                                        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),cronBack,getlocal("dialog_title_prompt"),needGems,nil,layerNum+1)
                                    end
                                end
                            end
                        end
                    end
                    local time=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(cellTankSlot.slotId)
                    if time<=0 then
                        iconSp=CCSprite:createWithSpriteFrameName("ad_fight_icon.png")
                        iconSp:setTag(103)
                        nameStr = getlocal("allianceDomain_war_fighting")
                        labName:setString("")
                        lbPer:setString(nameStr)
                        lbPer:setAnchorPoint(ccp(0.5,0.5))
                        lbPer:setPosition(moneyTimerSprite:getContentSize().width/2+13,moneyTimerSprite:getContentSize().height/2)
                        processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),function()end)
                        -- processItem = GetButtonItem(btnName,btnDownName,btnDownName,function()end,10,getlocal("accelerateBuild"),btnSize)
                        processItem:setEnabled(false)
                    else
                        iconSp=CCSprite:createWithSpriteFrameName("ui22_slot_icon1.png")
                        iconSp:setTag(103)
                        nameStr = "("..cellTankSlot.targetid[1]..","..cellTankSlot.targetid[2]..")"
                        labName:setString(nameStr)
                        lbPer:setString(GetTimeStrForFleetSlot(time))
                        processItem = GetButtonItem6(mainUI:getSlotBtnPic(1),touch1)
                        -- processItem = GetButtonItem(btnName,btnDownName,btnDownName,touch1,10,getlocal("accelerateBuild"),btnSize)
                    end
                end
                local iconScale = iconWidth/iconSp:getContentSize().width
                iconSp:setScale(iconScale)
                iconSp:setAnchorPoint(ccp(0,0.5))
                iconSp:setPosition(ccp(-2,backSprie:getContentSize().height/2))
                backSprie:addChild(iconSp,3)
                self.tickFleetIcon[travelIdx+1]=iconSp

                local iconBgSp = CCSprite:createWithSpriteFrameName("ui22_slot_iconbg.png")
                iconBgSp:setPosition(iconSp:getPositionX()+iconSp:getContentSize().width*iconScale/2,iconSp:getPositionY())
                backSprie:addChild(iconBgSp,2)

                if processItem then
                    local processMenu = CCMenu:createWithItem(processItem)
                    processMenu:setPosition(ccp(backSprie:getContentSize().width-processItem:getContentSize().width/2+1,backSprie:getContentSize().height/2))
                    processMenu:setTouchPriority(-21)
                    backSprie:addChild(processMenu,3)
                end
            end
            return cell
        elseif fn=="ccTouchBegan" then
            isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            isMoved=true
        elseif fn=="ccTouchEnded"  then
        end
    end
    local tvWidth = self.miniFleetSlotLayer:getContentSize().width
    local tvHeight = self.miniFleetSlotLayer:getContentSize().height
    local hd = LuaEventHandler:createHandler(tvHandler)
    self.miniFleetSlotTv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(tvWidth,tvHeight),nil)
    self.miniFleetSlotTv:setTableViewTouchPriority(-22)
    self.miniFleetSlotTv:setAnchorPoint(ccp(0,0))
    self.miniFleetSlotTv:setPosition(ccp(0,0))
    self.miniFleetSlotLayer:addChild(self.miniFleetSlotTv)
    self.miniFleetSlotTv:setMaxDisToBottomOrTop(0)

end

-- 根据tableview的行数调整背景size
function mainUI:resetFleetSlotLayerSize()
    if self.miniFleetSlotTv~=nil then
        -- 获取出征table 判断是否还有数据没显示
        self.fleetSlotTab = attackTankSoltVoApi:getAllAttackTankSlots()
        if self.fleetSlotTab==nil or (#self.fleetSlotTab<=0) then
            do return end
        end
        -- 行数据的高度是46个像素
        local layerHeight = self:getFleetSlotCellHeight()*(#self.fleetSlotTab)
        -- 刷新tv的position
        -- local posX = self.miniFleetSlotTv:getPositionX()
        -- local posY = 8
        -- local titleSpPosY = - 7
        -- local leftMenuSpPosY = 0
        -- 46是1行数据的最小高度，40是title的高度
        if layerHeight<=self:getFleetSlotCellHeight() then
            layerHeight = self:getFleetSlotCellHeight()
            -- posY = 10
            -- titleSpPosY = - 5
            -- leftMenuSpPosY = 12
        end
        
        local layerSize = CCSizeMake(self.miniFleetSlotLayer:getContentSize().width,layerHeight)
        print("resetSize",layerSize.width,layerSize.height)
        -- 修改面板size
        self.miniFleetSlotLayer:setContentSize(layerSize)
        -- 修改tableview的size
        self.miniFleetSlotTv:setViewSize(CCSizeMake(layerSize.width,layerSize.height))
        self.miniFleetSlotTv:setPosition(0,0)
        self.miniFleetSlotTv:recoverToRecordPoint(ccp(0,0))
        -- -- 修改title的位置
        -- local titleSp = tolua.cast(self.miniFleetSlotLayer:getChildByTag(1101),"CCSprite")
        -- posX = titleSp:getPositionX()
        -- posY = self.miniFleetSlotLayer:getContentSize().height+titleSpPosY
        -- if titleSp~=nil then
        --     titleSp:setPosition(ccp(posX,posY))
        -- end
        -- -- 修改缩回按钮的位置
        -- local leftMenu = tolua.cast(self.miniFleetSlotLayer:getChildByTag(1102),"CCMenu")
        -- if leftMenu~=nil then
        --     local toggleItem = tolua.cast(leftMenu:getChildByTag(1),"CCMenuItemToggle")
        --     posX = leftMenu:getPositionX()
        --     posY = self.miniFleetSlotLayer:getContentSize().height - toggleItem:getContentSize().height/2-- + leftMenuSpPosY
        --     leftMenu:setPosition(ccp(posX,posY))
        -- end
    end
end

-- 重新加载行军队列的tableview
function mainUI:clearFleetSlotTv()
    self.tickFleetIcon={}
    self.tickFleetTimer={}
    self.fleetSlotTab={}
    self.fleetSlotTab=attackTankSoltVoApi:getAllAttackTankSlots()
    if self.miniFleetSlotTv then
        self.miniFleetSlotTv:reloadData()
    end
    if allianceDomainVoApi:checkNeedSyncData()==true then
        allianceDomainVoApi:updateBuildHasDefense()
    end
end

-- 每秒刷新行军队列每一行的状态
function mainUI:refreshFleetSlotTimer()
    -- 是否为海域争夺战队列
    for k,v in pairs(self.tickFleetTimer) do
        local isDomainWarSlot = allianceDomainVoApi:checkIsisDomainWarSlot(self.fleetSlotTab[k])
        -- 军团集结队列
        local gatherStatus = armyGatherVoApi:checkIsAllianceGather(self.fleetSlotTab[k])
        if gatherStatus then
            if self.tickFleetIcon[k]:getTag()~=106 or self.armySlotBtnStatus ~= (100 + gatherStatus) then
                self:clearFleetSlotTv()
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            local str1, str2 = armyGatherVoApi:getSlotStr(self.fleetSlotTab[k], gatherStatus)
            if v.statusLb then
                v.statusLb:setString(str1)
            end
            lbPer:setString(str2)
        -- 采集中
        elseif self.fleetSlotTab[k].isGather==2 and self.fleetSlotTab[k].bs==nil then
            if self.tickFleetIcon[k]:getTag()~=100 then
                self:clearFleetSlotTv()
            end
            local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.fleetSlotTab[k].slotId)
            local per=nowRes/maxRes
            v:setPercentage(per*100)
            local totleRes=maxRes
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            if nowRes>=totleRes then
                nowRes=totleRes
            end
            local time=GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId))
            lbPer:setString(time)
        -- 采集满
        elseif self.fleetSlotTab[k].isGather==3 and self.fleetSlotTab[k].bs==nil then
            if self.tickFleetIcon[k]:getTag()~=101 then
                self:clearFleetSlotTv()
            end
            local nowRes,maxRes=attackTankSoltVoApi:getLeftResAndTotalResBySlotId(self.fleetSlotTab[k].slotId)
            v:setPercentage(100)
            -- local totleRes=maxRes
            -- local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
        -- 协防进行时
        elseif self.fleetSlotTab[k].isHelp==1 and self.fleetSlotTab[k].bs==nil and self.fleetSlotTab[k].isGather~=4 and self.fleetSlotTab[k].isGather~=5 then
            if self.tickFleetIcon[k]:getTag()~=104 then
                self:clearFleetSlotTv()
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            local time=GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId))
            lbPer:setString(time)
        -- 协防到达
        elseif (self.fleetSlotTab[k].isGather==4 or self.fleetSlotTab[k].isGather==5) and self.fleetSlotTab[k].bs==nil then
            if self.tickFleetIcon[k]:getTag()~=105 then
                self:clearFleetSlotTv()
                do return end
            end
            v:setPercentage(100)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            local strDefend=nil
            if self.fleetSlotTab[k].isGather==4 then
                strDefend=getlocal("standbying")
            elseif self.fleetSlotTab[k].isGather==5 then
                strDefend=getlocal("defensing")
            end
            if lbPer~=nil and isDomainWarSlot~=true then
                lbPer:setString("")
                lbPer:setVisible(false)
            end
        -- 返航
        elseif self.fleetSlotTab[k].bs~=nil then
            if self.tickFleetIcon[k]:getTag()~=102 then
                self:clearFleetSlotTv()
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId)
            local per=(totletime-lefttime)/totletime*100
            v:setPercentage(per)
            local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
            local time=GetTimeStrForFleetSlot(attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId))
            lbPer:setString(time)
            if lefttime<=0 and isDomainWarSlot==false then
                self:clearFleetSlotTv()
            end
        -- 前进
        else
            if self.tickFleetIcon[k]:getTag()~=103 and isDomainWarSlot==false then
                self:clearFleetSlotTv()
                do return end
            end
            local lefttime,totletime=attackTankSoltVoApi:getLeftTimeAndTotalTimeBySlotId(self.fleetSlotTab[k].slotId)
            if lefttime<=0 then
                if isDomainWarSlot==true and self.fleetSlotTab[k].isArrivalFlag==nil then
                    self.fleetSlotTab[k].isArrivalFlag = true
                    self:clearFleetSlotTv()
                else
                    if self.fleetSlotTab[k].signState==1 then
                        self:clearFleetSlotTv()
                    end
                end
            else
                local per=(totletime-lefttime)/totletime*100
                v:setPercentage(per)
                local lbPer = tolua.cast(v:getChildByTag(12),"CCLabelTTF")
                local time=GetTimeStrForFleetSlot(lefttime)
                lbPer:setString(time)
            end
        end
    end
end

-- 检查是否显示行军队列缩略信息
function mainUI:checkFleetSlotChange()
    if self.showMiniFleetSlotFlag==true then
        self.fleetSlotTab = attackTankSoltVoApi:getAllAttackTankSlots()
        -- 如果没有行军队列，则移除掉tableview和面板
        if self.fleetSlotTab==nil or SizeOfTable(self.fleetSlotTab)<=0 then
            if self.miniFleetSlotTv~=nil then
                self.miniFleetSlotTv:removeFromParentAndCleanup(true)
                self.miniFleetSlotTv = nil
            end
            if self.miniFleetSlotLayer~=nil then
                self.miniFleetSlotLayer:removeFromParentAndCleanup(true)
                self.miniFleetSlotLayer = nil
            end
            if self.miniFleetSlotTitleSp~=nil then
                self.miniFleetSlotTitleSp:removeFromParentAndCleanup(true)
                self.miniFleetSlotTitleSp = nil
                self.miniFleetSlotArrowSp = nil
            end
            do return end
        end
        self:initMiniFleetSlotLayer()
        local fleetSlotCount = SizeOfTable(self.fleetSlotTab)
        if fleetSlotCount~=SizeOfTable(self.tickFleetTimer) then
            self:clearFleetSlotTv()
            -- 重新设置面板和tableview的位置，后面必须跟reloadData()方法
            self:resetFleetSlotLayerSize()
            if self.miniFleetSlotTv then
                self.miniFleetSlotTv:reloadData()
            end
            do return end
        else
            self:refreshFleetSlotTimer()
        end
    end
end

-- 显示左上角的行军路线缩略信息
function mainUI:showFleetSlotMiniPanel()
    self:initMiniFleetSlotLayer()
    self.showMiniFleetSlotFlag = true
    -- print("333")
    if self.miniFleetSlotTitleSp~=nil and tolua.cast(self.miniFleetSlotTitleSp,"LuaCCSprite") then
        self.miniFleetSlotTitleSp:setVisible(true)
    end
end

-- 隐藏左上角的行军路线缩略信息
function mainUI:hideFleetSlotMiniPanel()
    self.showMiniFleetSlotFlag = false
    if self.miniFleetSlotTitleSp~=nil and tolua.cast(self.miniFleetSlotTitleSp,"LuaCCSprite") then
        self.miniFleetSlotTitleSp:setVisible(false)
    end
end

-- 初始化敌军来袭的警告图标
function mainUI:initEnemyIcon()

    local hasEnemyNum = tonumber(enemyVoApi:getEnemyNum())
    if hasEnemyNum <= 0 then
        if self.enemyCommingBtn ~= nil then
            self.enemyCommingBtn:removeFromParentAndCleanup(true)
            self.enemyCommingBtn = nil
        end
        do return end
    end
    if hasEnemyNum>0 and self.m_hasEnemyNum~=hasEnemyNum then
        PlayEffect(audioCfg.attack_alert)
        self.m_hasEnemyNum=hasEnemyNum
    end
    if self.enemyCommingBtn==nil then
        local dlayerNum = 100
        local function enemyHandler() -- 敌军来袭
            if G_checkClickEnable()==false then
                do return end
            end
            require "luascript/script/game/scene/gamedialog/warEvent/warEventDialog"
            local td=warEventDialog:new()
            local dialog=td:init("PanelHeaderPopup.png",CCSizeMake(600,700),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),dlayerNum+1,getlocal("fleetEvent"))
            if dialog then
                dialog:setPosition(getCenterPoint(sceneGame))
                sceneGame:addChild(dialog,dlayerNum+1)
            end
        end
        -- 敌军来袭按钮
        local enemySprite
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            enemySprite=GetButtonItem("mainUiLeft_warn.png","mainUiLeft_warn.png","mainUiLeft_warn.png",enemyHandler,nil,nil,nil)
        else
            enemySprite=GetButtonItem("enemy_comming_btn.png","enemy_comming_btn_down.png","enemy_comming_btn_down.png",enemyHandler,nil,nil,nil)
        end
        enemySprite:setAnchorPoint(ccp(1,0))
        enemySprite:setScale(0.8)
        self.enemyCommingBtn=CCMenu:createWithItem(enemySprite)
        self.enemyCommingBtn:setPosition(G_VisibleSizeWidth-6,320)
        self.enemyCommingBtn:setTouchPriority(-23-dlayerNum)
        sceneGame:addChild(self.enemyCommingBtn,dlayerNum)
    end
    if self.m_menuToggle and self.m_menuToggle:getSelectedIndex() == 1 then
        self:setEnemyCommingBtnPos(true)
    else
        self:setEnemyCommingBtnPos(false)
    end
end

function mainUI:setEnemyCommingBtnPos(flag)
    if self and self.enemyCommingBtn then
        if flag == true then
            self.enemyCommingBtn:setEnabled(true)
            self.enemyCommingBtn:setVisible(true)
            self.enemyCommingBtn:setPositionX(G_VisibleSizeWidth-6)
        else
            self.enemyCommingBtn:setEnabled(false)
            self.enemyCommingBtn:setVisible(false)
            self.enemyCommingBtn:setPositionX(999999)
        end
    end
end

-- 检测是否有敌军来袭
function mainUI:checkEnemyComming()
    self:initEnemyIcon()
    if self.m_menuToggle then -- self.m_menuToggle:getSelectedIndex() == 1
        if self.enemyCommingBtn == nil then
            
        else
            
        end
    end
end

function mainUI:showOrHideQuicklyBtn()

    local showFlag = false
    if self.m_menuToggle and self.m_menuToggle:getSelectedIndex()==0 then
        showFlag = true
    end
    if showFlag==true then
        self:showLeftQuickBtn()
    else
        self:hideLeftQuickBtn()
    end

    self:resetLeftIconPos()
    -- self:resetRightTopIconPos()
end

-- 刷新快捷按钮的状态
function mainUI:refreshQuickBtnState(index)
    if self.m_luaSpStateTab then
        if self.m_luaSpStateTab[index] ~= -1 then
            self.m_luaSpStateTab[index] = -1
        end 
    end
end

-- 显示领奖中心的按钮
function mainUI:showRewardCenterBtn()
    if newGuidMgr:isNewGuiding() == true then
        return
    end
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData then
            local rdialog=rewardCenterDialog:new()
            local vd=rdialog:initTableView(4)
            sceneGame:addChild(vd,3)
        end
    end
    
    if rewardCenterVoApi and rewardCenterVoApi:isShowRewardBtn()==true then
        if self and self.rewardCenterBtn==nil then
            local function onclick( ... )
                
                -- if rewardCenterVoApi:getNewNum()>0 or rewardCenterVoApi:isHasReward()==false then
                    socketHelper:getRewardCenterList(1,rewardCenterVoApi:getMaxNum(),callback)
                -- else
                    -- local rdialog=rewardCenterDialog:new()
                    -- local vd=rdialog:initTableView(4)
                    -- sceneGame:addChild(vd,3)    
                -- end
                
            end
                -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/bubbleImage.plist")
            self.rewardCenterBtnBg = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            self.rewardCenterBtnBg:setScale(0.8)
            self.rewardCenterBtnBg:setOpacity(0)
            self.rewardCenterBtnBg:setAnchorPoint(ccp(0.5,0.5))
            -- lightSp:setPosition(getCenterPoint(boxSp))
            self.myUILayer:addChild(self.rewardCenterBtnBg,2)
            self.rewardCenterBtnBg:setPosition(ccp(G_VisibleSizeWidth-self.rewardCenterBtnBg:getContentSize().width/2-50,330))
            
            local oneParticle1 = CCParticleSystemQuad:create("public/rewardcenter1.plist")
            oneParticle1:setPositionType(kCCPositionTypeGrouped)
            oneParticle1:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-5))
            self.rewardCenterBtnBg:addChild(oneParticle1,1)

            local oneParticle2 = CCParticleSystemQuad:create("public/rewardcenter2.plist")
            oneParticle2:setPositionType(kCCPositionTypeGrouped)
            oneParticle2:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-5))
            self.rewardCenterBtnBg:addChild(oneParticle2,3)

            self.rewardCenterBtn=LuaCCSprite:createWithSpriteFrameName("giftBox.png",onclick)--mainBtnGift.png
            -- self.rewardCenterBtn:setScale(1.35/0.8)
            self.rewardCenterBtn:setAnchorPoint(ccp(0.5,0.5))
            -- self.rewardCenterBtn:setPosition(ccp(G_VisibleSizeWidth-self.rewardCenterBtn:getContentSize().width/2-120,330))
            self.rewardCenterBtn:setScale(0.8)
            self.rewardCenterBtn:setPosition(ccp(self.rewardCenterBtnBg:getContentSize().width/2-5,self.rewardCenterBtnBg:getContentSize().height/2-5))
            self.rewardCenterBtn:setIsSallow(true)
            self.rewardCenterBtn:setTouchPriority(-24)
            self.rewardCenterBtnBg:addChild(self.rewardCenterBtn,2);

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
            self.rewardCenterBtn:runAction(repeatForever)
        end
    else
        if self and self.rewardCenterBtn~=nil then
            self.rewardCenterBtn:stopAllActions()
            self.rewardCenterBtn:removeFromParentAndCleanup(true)
            self.rewardCenterBtn=nil
            -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/bubbleImage.plist")
        end   
        if self and self.rewardCenterBtnBg~=nil then
            self.rewardCenterBtnBg:removeFromParentAndCleanup(true)
            self.rewardCenterBtnBg=nil
        end
    end
end

-- 显示战损补给的按钮
function mainUI:showfightCompensateSDBtn()

    if fightCompensateVoApi and fightCompensateVoApi:haveReward() == true and base.fightCompensateS == 1 then
        if self and self.fightComBtn==nil then
            local function onclick()
                --local params = fightCompensateVoApi:getData()--{{st=1696066060,et=base.serverTime+300000,r={p={{p4820=1,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+1,r={p={{p4820=2,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+30,r={p={{p4820=3,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+30,r={p={{p4820=4,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+30,r={p={{p4820=5,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+30,r={p={{p4820=6,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+30,r={p={{p4820=7,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}},{st=1696066060,et=base.serverTime+30,r={p={{p4820=8,index=1},{p4821=1,index=2},{p4822=1,index=3},{p4823=1,index=4},{p969=1,index=5},{p970=1,index=6},{p971=1,index=7},{p972=1,index=8},{p881=2,index=9}}}}}--补给生成时间，补给抵达时间，补给内容
                fightCompensateVoApi:showDialog(4)
            end

            self.fightComBtnBg = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
            self.fightComBtnBg:setScale(0.8)
            self.fightComBtnBg:setOpacity(0)
            self.fightComBtnBg:setAnchorPoint(ccp(0.5,0.5))
            self.myUILayer:addChild(self.fightComBtnBg,2)
            self.fightComBtnBg:setPosition(ccp(130,G_SH - 315))

            self.fightComBtn=LuaCCSprite:createWithSpriteFrameName("fightCompensateIcon.png",onclick)
            self.fightComBtn:setAnchorPoint(ccp(0.5,0.5))
            self.fightComBtn:setScale(1.4)
            self.fightComBtn:setPosition(ccp(self.fightComBtnBg:getContentSize().width/2-5,self.fightComBtnBg:getContentSize().height/2-5))
            self.fightComBtn:setIsSallow(true)
            self.fightComBtn:setTouchPriority(-24)
            self.fightComBtnBg:addChild(self.fightComBtn,2);
        end
    else
        if self and self.fightComBtn~=nil then
            self.fightComBtn:removeFromParentAndCleanup(true)
            self.fightComBtn=nil
        end   
        if self and self.fightComBtnBg~=nil then
            self.fightComBtnBg:removeFromParentAndCleanup(true)
            self.fightComBtnBg=nil
        end
    end
end


-- 显示红包雨的按钮
function mainUI:showHbyBtn()
    if newGuidMgr:isNewGuiding() == true then
        return
    end
    --红包雨期未抢到且未抢光
    if acHbyVoApi and acHbyVoApi:canReward() == true then

        if self and self.hbyBtn==nil then
            local function callback(rewardTb)
                acHbyVoApi:showRewardDialog(9999,rewardTb,true)
                self:showHbyBtn()
            end
    
            local function onclick( ... )
                acHbyVoApi:getReward(callback)
            end
            self.hbyBtn=LuaCCSprite:createWithSpriteFrameName("redBag_icon.png",onclick)
            self.hbyBtn:setIsSallow(true)
            self.hbyBtn:setTouchPriority(-99999)
            self.hbyBtn:setAnchorPoint(ccp(0.5,0.5))
            sceneGame:addChild(self.hbyBtn,999999)
            self.hbyBtn:setPosition(ccp(G_VisibleSizeWidth*0.5,330))


            local hbyBtnBg = CCSprite:createWithSpriteFrameName("redBag_box.png")
            hbyBtnBg:setOpacity(0)
            hbyBtnBg:setAnchorPoint(ccp(0.5,0.5))
            hbyBtnBg:setPosition(ccp(self.hbyBtn:getContentSize().width/2,self.hbyBtn:getContentSize().height/2))
            self.hbyBtn:addChild(hbyBtnBg,-1)

            local acArr=CCArray:create()
            acArr:addObject(CCFadeTo:create(0.13, 255))
            acArr:addObject(CCFadeTo:create(0.17, 0))
            acArr:addObject(CCFadeTo:create(0.2, 255))
            acArr:addObject(CCFadeTo:create(0.3, 255*0.4))
            acArr:addObject(CCFadeTo:create(0.1, 0))
            local repeatForever=CCRepeatForever:create(CCSequence:create(acArr))
            hbyBtnBg:runAction(repeatForever)

            local hbyBtn2 = CCSprite:createWithSpriteFrameName("redBag_icon.png")
            hbyBtn2:setAnchorPoint(ccp(0.5,0.5))
            hbyBtn2:setPosition(getCenterPoint(self.hbyBtn))
            self.hbyBtn:addChild(hbyBtn2,1)
            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_ONE
            blendFunc.dst=GL_ONE
            hbyBtn2:setBlendFunc(blendFunc)
            hbyBtn2:setOpacity(0)
            local acArr=CCArray:create()
            acArr:addObject(CCFadeTo:create(0.13, 255*0.5))
            acArr:addObject(CCFadeTo:create(0.17, 0))
            acArr:addObject(CCFadeTo:create(0.2, 255*0.5))
            acArr:addObject(CCFadeTo:create(0.3, 255*0.2))
            acArr:addObject(CCFadeTo:create(0.1, 0))
            local repeatForever=CCRepeatForever:create(CCSequence:create(acArr))
            hbyBtn2:runAction(repeatForever)

            local acArr=CCArray:create()
            acArr:addObject(CCRotateTo:create(0.1, 9))
            acArr:addObject(CCRotateTo:create(0.13, -8))
            acArr:addObject(CCRotateTo:create(0.14, 7))
            acArr:addObject(CCRotateTo:create(0.13, -5))
            acArr:addObject(CCRotateTo:create(0.13, 3))
            acArr:addObject(CCRotateTo:create(0.17, -2))
            acArr:addObject(CCRotateTo:create(0.1, 0))
            local repeatForever=CCRepeatForever:create(CCSequence:create(acArr))
            self.hbyBtn:runAction(repeatForever)
        end
    else
        if self and self.hbyBtn~=nil then
            self.hbyBtn:stopAllActions()
            self.hbyBtn:removeFromParentAndCleanup(true)
            self.hbyBtn=nil
        end
    end
end

-- 显示合成工厂的按钮
function mainUI:showHCBtn()
    if self and self.hcgcBtn==nil then
        local function onclick( ... )   
            hcgcVoApi:showDialog()
        end

        self.hcgcBtn=LuaCCSprite:createWithSpriteFrameName("blueBg.png",onclick)
        self.hcgcBtn:setAnchorPoint(ccp(0.5,0.5))
        if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
            self.hcgcBtn:setPosition(ccp(40,235))
        else
            self.hcgcBtn:setPosition(ccp(65 + self.hcgcBtn:getContentSize().width/2,310))
        end
        self.hcgcBtn:setIsSallow(true)
        self.hcgcBtn:setTouchPriority(-24)
        self.myUILayer:addChild(self.hcgcBtn)

        self.hcgcBtn:setOpacity(0)
        local playTb={}
        for i=1,50 do
            playTb[i]=i
        end
        local addNum=3/0.05
        for i=1,addNum do
            playTb[50+i]=50
        end
        G_addOneEff(self.hcgcBtn, ccp(50,50), #playTb, "hcgc_mainBtnEff", {delay = 0.05, isblend=false, playTb=playTb})
    else
        if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
            self.hcgcBtn:setPosition(ccp(40,235))
        else
            self.hcgcBtn:setPosition(ccp(65 + self.hcgcBtn:getContentSize().width/2,310))
        end
    end

    if hcgcVoApi:isOpen() == true and hcgcVoApi:getCurTask1Idx()<7 then
        self.hc_isShow=nil
        if self.m_mainTaskBtn then
            self.m_mainTaskBtn:setAnchorPoint(ccp(99,9))
        end

        if self.m_mainTaskBg then
            self.m_mainTaskBg:setAnchorPoint(ccp(99,9))
        end
    else
        self.hc_isShow=true
        if self.m_mainTaskBtn then
            self.m_mainTaskBtn:setAnchorPoint(ccp(0.5,0.5))
        end

        if self.m_mainTaskBg then
            self.m_mainTaskBg:setAnchorPoint(ccp(0.5,0.5))
        end
    end
end


-- 显示剧情任务的按钮
function mainUI:showChapterTaskBtn()
    -- 新手引导最后一步显示
    if chapterTaskVoApi and chapterTaskVoApi:isShow()==true then
        self.hideMainTaskFlag=true
        if self and self.chapterTaskBtn==nil then
            spriteController:addPlist("public/chapterTask/chapterTaskEnter.plist")
            spriteController:addTexture("public/chapterTask/chapterTaskEnter.pvr.ccz")
            local function onclick( ... )   
                local function callBack()         
                    if chapterTaskVoApi and chapterTaskVoApi:isShow() == true then
                        if newGuidMgr and newGuidMgr.checkEnterChapterTask then
                            newGuidMgr:checkEnterChapterTask()
                        end
                        chapterTaskVoApi:showDialogByClick(4)
                    end
                end
                chapterTaskVoApi:getData(callBack)
            end

            self.chapterTaskBtn=LuaCCSprite:createWithSpriteFrameName("chapterTask_icon.png",onclick)
            self.chapterTaskBtn:setAnchorPoint(ccp(0.5,0.5))
            if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
                self.chapterTaskBtn:setPosition(ccp(40,235))
            else
                self.chapterTaskBtn:setPosition(ccp(65 + self.chapterTaskBtn:getContentSize().width/2,310))
            end
            self.chapterTaskBtn:setIsSallow(true)
            self.chapterTaskBtn:setTouchPriority(-24)
            self.myUILayer:addChild(self.chapterTaskBtn)

            local addBos = CCSprite:createWithSpriteFrameName("chapterTask_box10.png")
            addBos:setAnchorPoint(ccp(0.5,0.5))
            addBos:setPosition(ccp(self.chapterTaskBtn:getContentSize().width * 0.5,self.chapterTaskBtn:getContentSize().height * 0.5+2))
            self.chapterTaskBtn:addChild(addBos,3)
            addBos:setTag(10)
            local blendFunc=ccBlendFunc:new()
            blendFunc.src=GL_SRC_ALPHA
            blendFunc.dst=GL_ONE
            addBos:setBlendFunc(blendFunc)

            local pzArr=CCArray:create()
            for kk=1,10 do
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("chapterTask_box"..kk..".png")
                if frame then
                    pzArr:addObject(frame)
                end
            end
            local animation=CCAnimation:createWithSpriteFrames(pzArr)
            animation:setDelayPerUnit(0.1)
            addBos:runAction(CCRepeatForever:create(CCAnimate:create(animation)))
            if chapterTaskVoApi:checkIfRewardCanGet() == true then
                self:updateChapterTask(true)
            end

            local function clkFun()
                local taskCfg=chapterTaskVoApi:getBtnTask(true)
                if taskCfg then
                    local function initDataFun(fn,data)
                        local ret,sData = base:checkServerData(data)
                        if ret==true and G_checkCanRrefreshAfterRequest(self) == true then
                            chapterTaskVoApi:gotoModelByType(taskCfg,3,true)
                        end
                    end
                    if chapterTaskVoApi:needSendClk(taskCfg.index)==true then
                        socketHelper:chaptertasks_click(taskCfg.index, initDataFun)
                    else
                        chapterTaskVoApi:gotoModelByType(taskCfg,3,true)
                    end
                else
                    onclick()
                end
            end
           local lbBkg=G_addSp(self.chapterTaskBtn, ccp(60,G_getH(self.chapterTaskBtn)*0.5), "chapterTask_lbBkg.png" , {anchorCcp=ccp(0,0.5), callFun=clkFun})
           lbBkg:setTouchPriority(-23)

            local lbStr=""
            local taskCfg=chapterTaskVoApi:getBtnTask()
            if taskCfg then
                local rTb={"metal","oil","silicon","uranium","money"}
                local str=getlocal(rTb[taskCfg.num[1]])
                lbStr=getlocal("chapter_mainUI_tips_"..taskCfg.type, {str})
            else
                lbStr=getlocal("newUI_speed_lb41")
            end
            G_addLb(self.chapterTaskBtn, ccp(90, G_getPy(lbBkg)), lbStr, 20, {anchorCcp=ccp(0,0.5), tag=1136})
            G_addSp(self.chapterTaskBtn, ccp(0,0), "chapterTask_icon.png", {anchorCcp=ccp(0,0)})
        else
            if self.chapterTaskBtn then
                if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
                    self.chapterTaskBtn:setPosition(ccp(40,235))
                else
                    self.chapterTaskBtn:setPosition(ccp(65 + self.chapterTaskBtn:getContentSize().width/2,310))
                end
            end
        end

        if self.m_mainTaskBtn then
            self.m_mainTaskBtn:removeFromParentAndCleanup(true)
            self.m_mainTaskBtn=nil
        end

        if self.m_mainTaskBg then
            self.m_mainTaskBg:removeFromParentAndCleanup(true)
            self.m_mainTaskBg=nil
        end

    else
        self.hideMainTaskFlag=false
        if self and self.chapterTaskBtn~=nil then
            self.chapterTaskBtn:removeFromParentAndCleanup(true)
            self.chapterTaskBtn=nil
            spriteController:removePlist("public/chapterTask/chapterTaskEnter.plist")
            spriteController:removeTexture("public/chapterTask/chapterTaskEnter.pvr.ccz")
        end

        if self.m_mainTaskBtn==nil then
            self:switchTaskIcon()
        end
    end
end

function mainUI:updateChapterTask(canFlag)
    if self.chapterTaskBtn then
        local startSp = tolua.cast(self.chapterTaskBtn:getChildByTag(11),"CCSprite")
        if startSp == nil and canFlag == true then
            local startSp = CCSprite:createWithSpriteFrameName("chapterTask_icon2.png")
            if startSp then
                startSp:setAnchorPoint(ccp(0.5,0.5))
                startSp:setPosition(ccp(self.chapterTaskBtn:getContentSize().width * 0.5,self.chapterTaskBtn:getContentSize().height * 0.5+2))
                self.chapterTaskBtn:addChild(startSp,2)
                startSp:setTag(11)
            end
        elseif startSp and canFlag == false then
            startSp:removeFromParentAndCleanup(true)
            startSp = nil
        end

        local lb = tolua.cast(self.chapterTaskBtn:getChildByTag(1136),"CCLabelTTF")
        if lb then
            local taskCfg=chapterTaskVoApi:getBtnTask()
            if taskCfg then
                local rTb={"metal","oil","silicon","uranium","money"}
                local str=getlocal(rTb[taskCfg.num[1]])
                lb:setString(getlocal("chapter_mainUI_tips_"..taskCfg.type, {str}))
            else
                lb:setString(getlocal("newUI_speed_lb41"))
            end
        end
    end
end

-- 隐藏世界地图上的部分UI(军团领地选址的时候)
function mainUI:hideWorldSomeUI()
    if self.mySpriteDown then
        self.mySpriteDown:setVisible(false)
    end

    if self.findSprite then
        self.findSprite:setVisible(false)
    end

    if self.ybtzNode then
        self.ybtzNode:setVisible(false)
    end

    self.hideMainTaskFlag = true

    if self.m_mainTaskBtn then
        self.m_mainTaskBtn:setVisible(false)
        if self.m_mainTaskBtn:getPositionX()<=9999 then
            self.m_mainTaskBtn:setPositionX(self.m_mainTaskBtn:getPositionX()+9999)
        end
    end

    if self.m_mainTaskBg then
        self.m_mainTaskBg:setVisible(false)
        if self.m_mainTaskBg:getPositionX()<=9999 then
            self.m_mainTaskBg:setPositionX(self.m_mainTaskBg:getPositionX()+9999)
        end
    end

    if self.m_chatBg then
        self.m_chatBg:setVisible(false)
        if self.m_chatBg:getPositionX()<=9999 then
            self.m_chatBg:setPositionX(self.m_chatBg:getPositionX()+9999)
        end
    end

    if self.m_chatBtn then
        self.m_chatBtn:setVisible(false)
        if self.m_chatBtn:getPositionX()<=9999 then
            self.m_chatBtn:setPositionX(self.m_chatBtn:getPositionX()+9999)
        end
    end
end

-- 显示世界地图上的部分UI(取消军团领地选址的时候)
function mainUI:showWorldSomeUI()
    if self.mySpriteDown then
        self.mySpriteDown:setVisible(true)
    end
    
    if self.findSprite then
        self.findSprite:setVisible(true)
    end

    if self.ybtzNode then
        self.ybtzNode:setVisible(true)
    end

    self.hideMainTaskFlag = false

    if self.m_mainTaskBtn then
        self.m_mainTaskBtn:setVisible(true)
        if self.m_mainTaskBtn:getPositionX()>=9999 then
            self.m_mainTaskBtn:setPositionX(self.m_mainTaskBtn:getPositionX()-9999)
        end
    end

    if self.m_mainTaskBg then
        self.m_mainTaskBg:setVisible(true)
        if self.m_mainTaskBg:getPositionX()>=9999 then
            self.m_mainTaskBg:setPositionX(self.m_mainTaskBg:getPositionX()-9999)
        end
    end

    if self.m_chatBg then
        self.m_chatBg:setVisible(true)
        if self.m_chatBg:getPositionX()>=9999 then
            self.m_chatBg:setPositionX(self.m_chatBg:getPositionX()-9999)
        end
    end

    if self.m_chatBtn then
        self.m_chatBtn:setVisible(true)
        if self.m_chatBtn:getPositionX()>=9999 then
            self.m_chatBtn:setPositionX(self.m_chatBtn:getPositionX()-9999)
        end
    end
end
--福袋主UI提示
function mainUI:showLuckyBagTips(type)
    if self and self.luckbagTips == nil and type == 1 then
        self.luckbagTips = CCSprite:createWithSpriteFrameName("luckyBag_tipSimple.png")
        self.luckbagTips:setAnchorPoint(ccp(0.5,0.5))
        self.myUILayer:addChild(self.luckbagTips,4)
        if base.worldCupSwitch == 1 then
            self.luckbagTips:setPosition(ccp(G_VisibleSizeWidth/2 + 210,110))
        else
            self.luckbagTips:setPosition(ccp(G_VisibleSizeWidth/2 + 210,140)) 
        end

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
        self.luckbagTips:runAction(repeatForever)
    elseif self and self.luckbagTips ~= nil and type == 2 then
        self.luckbagTips:stopAllActions()
        self.luckbagTips:removeFromParentAndCleanup(true)
        self.luckbagTips=nil
    end  
end


function mainUI:showAllianceDomainEnemyBtn(removeFlag)
    if self.allianceDomainEnemyBtn==nil and removeFlag==nil then   
        local function showEnemyDialog()
            if G_checkClickEnable()==false then
                do
                   return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            allianceDomainVoApi:getAllianceDomainEnemyData(3,true,true)
        end
        local allianceDomainEnemyItem=GetButtonItem6("ad_enemy_comming.png",showEnemyDialog)
        allianceDomainEnemyItem:setAnchorPoint(ccp(0.5,0.5))
        allianceDomainEnemyItem:setPosition(G_VisibleSizeWidth/2,300)

        local actionSp = CCSprite:createWithSpriteFrameName("ad_enemy_comming.png")
        actionSp:setPosition(getCenterPoint(allianceDomainEnemyItem))
        allianceDomainEnemyItem:addChild(actionSp)

        local spcArr=CCArray:create()
        for kk=1,5 do
            local nameStr="ad_enemy_comming_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            spcArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(spcArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        local seq = CCSequence:createWithTwoActions(animate,animate:reverse())
        local repeatForever = CCRepeatForever:create(seq)
        actionSp:runAction(repeatForever)

        self.allianceDomainEnemyBtn = CCMenu:createWithItem(allianceDomainEnemyItem)
        self.allianceDomainEnemyBtn:setTouchPriority(-23)
        self.allianceDomainEnemyBtn:setPosition(0,0)
        self.myUILayer:addChild(self.allianceDomainEnemyBtn,3)
    else
        if removeFlag==true and self.allianceDomainEnemyBtn~=nil then
            self.allianceDomainEnemyBtn:removeFromParentAndCleanup(true)
            self.allianceDomainEnemyBtn = nil
        end
    end
end

function mainUI:updateMainUIBaseBtnShow(menuItem, isNew)
    if menuItem then
        local portIcon = tolua.cast(menuItem:getChildByTag(11), "CCSprite")
        if portIcon then
            portIcon:stopAllActions()
            portIcon:removeFromParentAndCleanup(true)
            portIcon = nil
        end
    else
        do return end
    end

--[[
    if base.worldCupSwitch == 1 then
        local portIcon = CCSprite:createWithSpriteFrameName("worldCup_portIcon.png")
        portIcon:setAnchorPoint(ccp(0.5,0.5))
        portIcon:setPosition(ccp(menuItem:getContentSize().width/2-5,menuItem:getContentSize().height/2-3))
        menuItem:addChild(portIcon)
        portIcon:setTag(11)

        local fadeOut = CCFadeTo:create(2,100)
        local scaleSmall = CCScaleTo:create(2,0.7)
        local fadeOutArr=CCArray:create()
        fadeOutArr:addObject(fadeOut)
        fadeOutArr:addObject(scaleSmall)
        local fadeOutSpawn=CCSpawn:create(fadeOutArr)

        local fadeIn = CCFadeTo:create(2,255)
        local scaleBig = CCScaleTo:create(2,1)
        local fadeInArr=CCArray:create()
        fadeInArr:addObject(fadeIn)
        fadeInArr:addObject(scaleBig)
        local fadeInSpawn=CCSpawn:create(fadeInArr)
        -- 渐显（放大2s）渐隐（缩小2s）
        local fadeSeq = CCSequence:createWithTwoActions(fadeOutSpawn,fadeInSpawn)
        portIcon:runAction(CCRepeatForever:create(fadeSeq))
    else
--]]
        local picHead = "mainport_"
        if isNew == true then
            picHead = "ui22_btnPort"
        end

        local portIcon=CCSprite:createWithSpriteFrameName(picHead.."1.png")
        local pzArr=CCArray:create()
        for kk=2,17 do
            local nameStr=picHead..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        
        local nameStr=picHead.."1.png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)

        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        portIcon:setAnchorPoint(ccp(0.5,0.5))
        portIcon:setPosition(ccp(menuItem:getContentSize().width/2-5,menuItem:getContentSize().height/2-3))
        menuItem:addChild(portIcon)
        portIcon:setTag(11)
        local fadeOut = CCFadeTo:create(2,100)
        local fadeIn = CCFadeTo:create(2,255)
        local acArr = CCArray:create()
        acArr:addObject(animate)
        acArr:addObject(fadeOut)
        acArr:addObject(fadeIn)
        local seq=CCSequence:create(acArr)
        portIcon:runAction(CCRepeatForever:create(seq))
        --转一圈停在第一帧  停的时候 渐隐（180-255）然后再转
   --end
end

function mainUI:updateWorldCupShow()
    if base.worldCupSwitch == 1 then
        self.mainUIBTNTb.b1.bName1="ui22_storyBtn.png"
        self.mainUIBTNTb.b1.bName2="ui22_storyBtn.png"
        self.mainUIBTNTb.b2.bName1="ui22_taskBtn.png"
        self.mainUIBTNTb.b2.bName2="ui22_taskBtn.png"
        self.mainUIBTNTb.b3.bName1="ui22_taskBtn.png"
        self.mainUIBTNTb.b3.bName2="ui22_taskBtn.png"
        self.mainUIBTNTb.b4.bName1="ui22_shopBtn.png"
        self.mainUIBTNTb.b4.bName2="ui22_shopBtn.png"
        self.mainUIBTNTb.b5.bName1="ui22_bagBtn.png"
        self.mainUIBTNTb.b5.bName2="ui22_bagBtn.png"
        self.mainUIBTNTb.b6.bName1="ui22_emailBtn.png"
        self.mainUIBTNTb.b6.bName2="ui22_emailBtn.png"
        self.mainUIBTNTb.b7.bName1="ui22_rankBtn.png"
        self.mainUIBTNTb.b7.bName2="ui22_rankBtn.png"
        self.mainUIBTNTb.b8.bName1="ui22_friendBtn.png"
        self.mainUIBTNTb.b8.bName2="ui22_friendBtn.png"
        self.mainUIBTNTb.b9.bName1="ui22_giftBtn.png"
        self.mainUIBTNTb.b9.bName2="ui22_giftBtn.png"
        self.mainUIBTNTb.b10.bName1="ui22_settingBtn.png"
        self.mainUIBTNTb.b10.bName2="ui22_settingBtn.png"
        self.mainUIBTNTb.b11.bName1="ui22_helpBtn.png"
        self.mainUIBTNTb.b11.bName2="ui22_helpBtn.png"
    else
        self.mainUIBTNTb.b1.bName1="mainBtnCheckpoint.png"
        self.mainUIBTNTb.b1.bName2="mainBtnCheckpoint_Down.png"
        self.mainUIBTNTb.b2.bName1="mainBtnShip.png"
        self.mainUIBTNTb.b2.bName2="mainBtnShip_Down.png"
        self.mainUIBTNTb.b3.bName1="mainBtnTask.png"
        self.mainUIBTNTb.b3.bName2="mainBtnTask_Down.png"
        self.mainUIBTNTb.b4.bName1="mainBtnMall.png"
        self.mainUIBTNTb.b4.bName2="mainBtnMall_Down.png"
        self.mainUIBTNTb.b5.bName1="mainBtnBag.png"
        self.mainUIBTNTb.b5.bName2="mainBtnBag_Down.png"
        self.mainUIBTNTb.b6.bName1="mainBtnMail.png"
        self.mainUIBTNTb.b6.bName2="mainBtnMail_Down.png"
        self.mainUIBTNTb.b7.bName1="mainBtnRank.png"
        self.mainUIBTNTb.b7.bName2="mainBtnRank_Down.png"
        self.mainUIBTNTb.b8.bName1="mainBtnFriend.png"
        self.mainUIBTNTb.b8.bName2="mainBtnFriend_Down.png"
        self.mainUIBTNTb.b9.bName1="mainBtnGift.png"
        self.mainUIBTNTb.b9.bName2="mainBtnGift_Down.png"
        self.mainUIBTNTb.b10.bName1="mainBtnSetUp.png"
        self.mainUIBTNTb.b10.bName2="mainBtnSetUp_Down.png"
        self.mainUIBTNTb.b11.bName1="mainBtnHelp.png"
        self.mainUIBTNTb.b11.bName2="mainBtnHelp_Down.png"
    end
    self:updateUI()
end


--世界杯期间播放烟花效果
function mainUI:playParticlesForWorldCup()
    if base.worldCupSwitch == 1 and newGuidMgr:isNewGuiding() == false then
        if self.worldCupLiHuaTb == nil then
            self.worldCupLiHuaTb = {}
        end
        local times,lastTs = playerVoApi:getWorldCupTimes()
        if times and times ~= -1 and times < 2 and lastTs and base.serverTime - lastTs > 0.8 then
            times = times + 1
            playerVoApi:setWorldCupTimes(times)
            local pIndex = 0
            local posCfg = {
                            ccp(536,-541),
                            ccp(191,-493),
                            ccp(501,-346),

                            ccp(358,-422),
                            ccp(170,-341),
                            ccp(490,-439),
                            ccp(449,-520),
                            ccp(301,-309),
                        }
            local scaleCfg = {0.9,1.85,1.5,2,1,0.8,1.14,2}
            local lihuaCfg = {"hong","huang","huang","lan","hong","hong","lan","huang"}
            local timeCfg = {0,0.067,0.3,0.43,0.667,0.8,0.967,1.1}
            local function playParticle()
                local times,lastTs = playerVoApi:getWorldCupTimes()
                if times and times ~= -1 and self.worldCupLiHuaTb then
                    pIndex = pIndex + 1
                    local lihua_worldCup = CCSprite:createWithSpriteFrameName("worldCup_lihua_"..lihuaCfg[pIndex].."0.png")
                    lihua_worldCup:setAnchorPoint(ccp(0.5,0.5))
                    lihua_worldCup:setPosition(posCfg[pIndex].x,G_VisibleSizeHeight+posCfg[pIndex].y)
                    lihua_worldCup:setScale(scaleCfg[pIndex])
                    local blendFunc = ccBlendFunc:new()
                    blendFunc.src = GL_SRC_ALPHA
                    blendFunc.dst = GL_ONE
                    lihua_worldCup:setBlendFunc(blendFunc)
                    local animArr=CCArray:create()
                    for kk=0,19 do
                        nameStr="worldCup_lihua_"..lihuaCfg[pIndex]..kk..".png"
                        frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                        if frame then
                            animArr:addObject(frame)
                        end
                    end
                    local animation=CCAnimation:createWithSpriteFrames(animArr)
                    animation:setDelayPerUnit(0.05)
                    local animate=CCAnimate:create(animation)
                    local function removeSp()
                        if lihua_worldCup then
                            lihua_worldCup:stopAllActions()
                            lihua_worldCup:removeFromParentAndCleanup(true)
                            lihua_worldCup = nil
                        end
                    end
                    local callFunc=CCCallFunc:create(removeSp)
                    local seq = CCSequence:createWithTwoActions(animate,callFunc)
                    lihua_worldCup:runAction(seq)
                    sceneGame:addChild(lihua_worldCup,99)
                    if self.worldCupLiHuaTb then
                        table.insert(self.worldCupLiHuaTb,lihua_worldCup)
                    end
                end
            end
            local callFunc=CCCallFuncN:create(playParticle)
            local acArr=CCArray:create()
            for i=1,8 do
                acArr:addObject(callFunc)
                if i < 8 then
                    acArr:addObject(CCDelayTime:create(timeCfg[i+1]-timeCfg[i]))
                end
            end
            local seq=CCSequence:create(acArr)
            sceneGame:runAction(seq)
        end
    end
end

function mainUI:removeParticlesForWorldCup()
    if self.myUILayer and newGuidMgr:isNewGuiding() == false then
        local times,lastTs = playerVoApi:getWorldCupTimes()
        if times and times ~= -1 then
            playerVoApi:setWorldCupTimes(-1)
            if self.worldCupLiHuaTb then
                for k,v in pairs(self.worldCupLiHuaTb) do
                    local lihua_worldCup=tolua.cast(v,"CCSprite")
                    if(lihua_worldCup)then
                        lihua_worldCup:stopAllActions()
                        lihua_worldCup:removeFromParentAndCleanup(true)
                        lihua_worldCup = nil
                    end
                end
                self.worldCupLiHuaTb = nil
            end
        end
    end
end

--刷新主界面玩家头像红点提示（有些功能状态发生变化需要给出红点提示）
function mainUI:refreshPlayerIconTip(data)
    if self.mySpriteLeft == nil then
        do return end
    end
  local flag=false
  if achievementVoApi and achievementVoApi:isOpen()==1 then
    flag=achievementVoApi:hasReward() --成就系统有奖励可以领取
  end
  if flag == false then
    if medalVoApi and medalVoApi:isOpenMedal() == 1 then
        flag = medalVoApi:checkIfMedalCanButNotWear()
        if flag == false then
            local leftTimes = medalVoApi:getLeftFuBenNum()
            if leftTimes > 0 then
                flag = true
            end
        end
        if flag == false then -- 徽章副本进度宝箱奖励
            local boxRFlag = medalVoApi:checkHasBoxR()
            if boxRFlag == true then
                flag = true
            end
        end
    end
  end
    if flag==false then
        if domainTechVoApi and domainTechVoApi:checkOpen()==true then
            if G_commonStringCheck("domainTechPlayerPrompt")==true then
                flag = true
            elseif domainTechVoApi:checkHasCanUpgrade()==true then
                flag = true
            end
        end
    end
  if flag==true then
    if self.playerIconTipSp==nil then
      local playerIconSp=tolua.cast(self.mySpriteLeft:getChildByTag(767),"CCSprite")
      if playerIconSp then
        local tipSp=CCSprite:createWithSpriteFrameName("IconTip.png")
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            tipSp:setPosition(playerIconSp:getPositionX()+playerIconSp:getContentSize().width*playerIconSp:getScaleX()/2-7,playerIconSp:getPositionY()+playerIconSp:getContentSize().height*playerIconSp:getScaleY()-7)
        else
            tipSp:setPosition(playerIconSp:getPositionX()+playerIconSp:getContentSize().width*playerIconSp:getScaleX()/2,playerIconSp:getPositionY()+playerIconSp:getContentSize().height*playerIconSp:getScaleY()/2-7)
        end
        tipSp:setScale(0.75)
        self.mySpriteLeft:addChild(tipSp,8)
        self.playerIconTipSp=tipSp
      end
    end
  else
    if self.playerIconTipSp then
      self.playerIconTipSp:removeFromParentAndCleanup(true)
      self.playerIconTipSp=nil
    end
  end
end

function mainUI:initInvader()
    if self.invaderLayer then
        self.invaderLayer:removeAllChildrenWithCleanup(true)
        self.invaderLayer:removeFromParentAndCleanup(true)
        self.invaderLayer = nil
    end

    if self.findInvader then
        self.findInvader:removeFromParentAndCleanup(true)
        self.findInvader = nil
    end

    local function findInvaderHandler() -- 查找入侵军
        if G_checkClickEnable()==false then
            do return end
        end
        PlayEffect(audioCfg.mouseClick)
        invaderVoApi:showSearchDialog(sceneGame,3)
    end
    -- 查找入侵军
    self.findInvader=GetButtonItem("invader_search_btnDown.png","invader_search_btn.png","invader_search_btn.png",findInvaderHandler,nil,nil,nil)
    self.findInvader:setAnchorPoint(ccp(1,0.5))
    local findInvaderMenu=CCMenu:createWithItem(self.findInvader)
    findInvaderMenu:setPosition(ccp(G_VisibleSizeWidth-6,-(G_VisibleSizeHeight-400)))
    findInvaderMenu:setTouchPriority(-23)
    self.mySpriteWorld:addChild(findInvaderMenu)
    self.findInvader:setVisible(false)
    self.findInvader:setEnabled(false)

    local panelW,headW = G_getLS(380,420),65
    local openPanelX = G_VisibleSizeWidth-panelW
    local openPanelY = self.invaderLayerPosY
    if self.domainWarBattleListItem then
        if self.domainWarBattleListItem:isVisible()==false then
            openPanelY = self.domainWarBattleListItem:getPositionY()
        else
            openPanelY = self.domainWarBattleListItem:getPositionY()-5-self.domainWarBattleListItem:getContentSize().height 
        end
    end

    local function showInvaderDialog()
        PlayEffect(audioCfg.mouseClick)
        invaderVoApi:showDialog(sceneGame,3)
    end

    local function closeOrOpenPanel()
        self.invaderLayer:stopAllActions()
        local tmpToPos
        if self.invaderLayer:getPositionX() == openPanelX then
            tmpToPos = ccp(G_VisibleSizeWidth - headW,openPanelY)
        else
            tmpToPos = ccp(openPanelX,openPanelY)
        end
        local function updateInvaderShow()
            self.invaderLayer:stopAllActions()
            self:updateInvader()
        end
        local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
        local cceaseOut=CCEaseOut:create(ccmoveTo,3)
        local updateFun = CCCallFuncN:create(updateInvaderShow)
        local acArr=CCArray:create()
        acArr:addObject(cceaseOut)
        acArr:addObject(updateFun)
        local seq=CCSequence:create(acArr)        
        self.invaderLayer:runAction(seq)
    end
    
    self.invaderLayer = LuaCCScale9Sprite:createWithSpriteFrameName("invader_bar.png",CCRect(64, 25, 1, 2),closeOrOpenPanel)
    self.invaderLayer:setContentSize(CCSizeMake(panelW,self.invaderLayer:getContentSize().height))
    self.invaderLayer:setTouchPriority(-21)
    self.invaderLayer:setAnchorPoint(ccp(0,1))
    self.mySpriteWorld:addChild(self.invaderLayer)
    self.invaderLayer:setPosition(ccp(G_VisibleSizeWidth - headW,openPanelY))

    local invaderIcon = CCSprite:createWithSpriteFrameName("invader_bar_icon.png")
    invaderIcon:setAnchorPoint(ccp(0,1))
    invaderIcon:setPosition(ccp(14,self.invaderLayer:getContentSize().height-4))
    self.invaderLayer:addChild(invaderIcon)
    invaderIcon:setTag(3)
    invaderIcon:setVisible(false)

    local statusLb = GetTTFLabelWrap("",G_t5,CCSizeMake(self.invaderLayer:getContentSize().width-160,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    statusLb:setAnchorPoint(ccp(0,0.5))
    statusLb:setPosition(ccp(headW+5,self.invaderLayer:getContentSize().height/2))
    self.invaderLayer:addChild(statusLb)
    statusLb:setTag(1)           

    local invaderItem=GetButtonItem("invader_btn.png","invader_btn_down.png","invader_btn_down.png",showInvaderDialog,201,getlocal("alliance_list_check_info"),20)
    local invaderMenu=CCMenu:createWithItem(invaderItem)
    invaderMenu:setTouchPriority(-22)
    invaderItem:setAnchorPoint(ccp(1,0.5))
    invaderMenu:setPosition(self.invaderLayer:getContentSize().width-4,self.invaderLayer:getContentSize().height/2)
    self.invaderLayer:addChild(invaderMenu)
    invaderMenu:setTag(2)
    invaderItem:setEnabled(false)


    local rewardIcon = CCSprite:createWithSpriteFrameName("NumBg.png")
    rewardIcon:setAnchorPoint(ccp(0,1))
    invaderItem:addChild(rewardIcon)
    rewardIcon:setPosition(-5,invaderItem:getContentSize().height+5)
    rewardIcon:setTag(202)
    rewardIcon:setVisible(false)
end

--acFlag是否播放展开动画(初始化后self.invaderLayer隐藏显示，这是需要有出现动画)
function mainUI:updateInvader(acFlag,openFlag)
    if invaderVoApi == nil then
        do return end
    end

    if invaderVoApi:isOpen() < 0 then
        do return end
    end

    if invaderVoApi:checkIfInited() == false then
        do return end
    end

    local status = invaderVoApi:getBattleStatus()
    if status >= 0 then
        if self.invaderLayer == nil or self.findInvader == nil then
            self:initInvader()
        end

        if status == 1 and invaderVoApi:getKilledPercent() < 100 then
            self.findInvader:setVisible(true)
            self.findInvader:setEnabled(true)
        else
            self.findInvader:setVisible(false)
            self.findInvader:setEnabled(false)
        end
        local statusStr
        if status == 0 then--准备期
            statusStr = getlocal("invader_status1",{invaderVoApi:getBeginTime()})
        elseif status == 1 then--保卫期
            local per = invaderVoApi:getKilledPercent()
            if per > math.floor(per) then
                per = string.format("%.2f",per)
            end
            statusStr = getlocal("invader_status2",{per})
        elseif status == 2 then--结算期
            statusStr = getlocal("invader_status3")
        end

        local statusLb = tolua.cast(self.invaderLayer:getChildByTag(1),"CCLabelTTF")
        if statusLb and statusStr then
            statusLb:setString(statusStr)
        end

        local num = 0
        local cfg = invaderVoApi:getKilledRewardCfg()
        for k,v in pairs(cfg) do
            if invaderVoApi:getKilledRewardHadState(v.stall) == 0 and invaderVoApi:checkIfKilledRewardCanGet(v.stall) == true then
               num = num + 1
            end
        end

        local invaderMenu = tolua.cast(self.invaderLayer:getChildByTag(2),"CCMenu")
        if invaderMenu then
            local invaderItem = tolua.cast(invaderMenu:getChildByTag(201),"CCMenuItemSprite")
            if invaderItem then
                -- invaderItem:setEnabled(status > 0 and true or false)
                invaderItem:setEnabled(true)
                local rewardIcon = tolua.cast(invaderItem:getChildByTag(202),"CCSprite")
                if rewardIcon then
                    if num > 0 then
                        rewardIcon:setVisible(true)
                    else
                        rewardIcon:setVisible(false)
                    end
                end
            end
        end
        local openPos = ccp(G_VisibleSizeWidth-G_getLS(380,420),self.invaderLayer:getPositionY())
        local invaderIcon = tolua.cast(self.invaderLayer:getChildByTag(3),"CCSprite")
        if invaderIcon then
            if num > 0 and status > 0 and acFlag ~= true and self.invaderLayer:getPositionX() ~=  openPos.x then--保卫期和结算期有可领取奖励--没有展开
                if invaderIcon:isVisible() == false then
                    invaderIcon:setVisible(true)
                    -- 忽隐忽现
                    local fade1 = CCFadeTo:create(1,55)
                    local fade2 = CCFadeTo:create(1,255)
                    local seq = CCSequence:createWithTwoActions(fade1,fade2)
                    local repeatEver = CCRepeatForever:create(seq)
                    invaderIcon:runAction(repeatEver)
                end
            elseif invaderIcon:isVisible() == true then
                invaderIcon:stopAllActions()
                invaderIcon:setVisible(false)
            end
        end
        
        if acFlag == true then
            if self.invaderLayer:getPositionX() ==  openPos.x then
                self.invaderLayer:setPositionX(G_VisibleSizeWidth - 65)
            end
            local ccmoveTo=CCMoveTo:create(0.15,openPos)
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.invaderLayer:runAction(cceaseOut)
        end
        if openFlag == true then
            invaderVoApi:showDialog(sceneGame,3)
        end
    else
        if self.invaderLayer then
            self.invaderLayer:removeAllChildrenWithCleanup(true)
            self.invaderLayer:removeFromParentAndCleanup(true)
            self.invaderLayer = nil
        end
        if self.findInvader then
            self.findInvader:removeFromParentAndCleanup(true)
            self.findInvader = nil
        end
    end
end

function mainUI:updateGuideGirlFlicker()
    if self.guideGirl and base.littleHelperSwitch == 1 then
        if littleHelperVoApi:checkIfHadNewGuide() == true then
            G_addFlicker(self.guideGirl,2,2)
        else
            G_removeFlicker(self.guideGirl)
        end
    end
end

function mainUI:openAllBtnSwitch()
    -- if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --     self.btnBar3:openBtnSwitch()
    -- end
end


--玩法整合
function mainUI:showPlayIntegrate()
    if base.playIntegrateSwitch == 1 and base.checkfunmerge and base.checkfunmerge==true and self.playDialog == nil then
        require "luascript/script/game/scene/gamedialog/playIntegrate/playIntegrateDialog"
        self.playDialog = playIntegrateDialog:new()
        self.playDialog:init(3,self.myUILayer,100)
    end
end

--ai商店
function mainUI:addAiShopIcon()
    -- if aiShopVoApi and aiShopVoApi:checkIfOpen() == true and self.m_rightTopIconTab and self.m_rightTopIconTab.icon7 == nil then
    --     local function showAiShop()
    --         if newGuidMgr:isNewGuiding() ==true then
    --             do
    --                 return
    --             end
    --         end
    --         PlayEffect(audioCfg.mouseClick)
    --         aiShopVoApi:showDialog(3)
    --     end
    --     local aiShopIcon = LuaCCSprite:createWithSpriteFrameName("aiShopIcon.png",showAiShop)
    --     aiShopIcon:setAnchorPoint(ccp(0.5,0.5))
    --     -- aiShopIcon:setPosition(ccp(60,G_VisibleSizeHeight*0.5-200))
    --     self.myUILayer:addChild(aiShopIcon)
    --     aiShopIcon:setScaleX(self.m_iconScaleX)
    --     aiShopIcon:setScaleY(self.m_iconScaleX)
    --     -- 时间
    --     local function cellClick( ... )
    --     end

    --     local timeBg = LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",CCRect(5, 5, 1, 1),cellClick)
    --     timeBg:setContentSize(CCSizeMake(108, 30))
    --     timeBg:setAnchorPoint(ccp(0.5,0.5))
    --     timeBg:setPosition(ccp(aiShopIcon:getContentSize().width/2,33))
    --     aiShopIcon:addChild(timeBg)

    --     local showTime = aiShopVoApi:getLastTime()
    --     local timeLable=GetTTFLabel(tostring(showTime),28)
    --     timeLable:setAnchorPoint(ccp(0.5,0.5))
    --     timeLable:setPosition(ccp(timeBg:getPositionX(),timeBg:getPositionY()))
    --     aiShopIcon:addChild(timeLable)
    --     timeLable:setTag(2)
    --     timeLable:setColor(G_ColorYellowPro2)

    --     local posX = aiShopIcon:getContentSize().width/2
    --     local posY = 22---8
    --     -- 下方加个文字label
    --     local onlineRewardLabel = GetTTFLabelWrap(getlocal("aiShop_title"),18,CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    --     onlineRewardLabel:setAnchorPoint(ccp(0.5,1))
    --     onlineRewardLabel:setScaleX(1/self.m_iconScaleX)
    --     onlineRewardLabel:setScaleY(1/self.m_iconScaleY)
    --     onlineRewardLabel:setColor(G_Color_Build_Name)
    --     onlineRewardLabel:setPosition(ccp(posX,posY))
    --     onlineRewardLabel:setTag(1)
    --     aiShopIcon:addChild(onlineRewardLabel,1)

    --     -- 添加文字阴影
    --     -- self:addIconBottomLabel(onlineRewardLabel)

    --     self.m_rightTopIconTab.icon7 = aiShopIcon
    --     if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --         self.m_rightTopIconTab.flickerFlag7 = true
    --     else
    --         self.m_rightTopIconTab.flicker7 = G_addFlicker(aiShopIcon,3,3)
    --     end
    --     self:resetRightTopIconPos()
    -- end     
end

function mainUI:showAnniversary4Btn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local bbwVo = activityVoApi:getActivityVo("bbw")--表白屋
    -- local hglxVo = activityVoApi:getActivityVo("hglx")--海怪来袭
    -- local sqhxVo = activityVoApi:getActivityVo("sqhx")--海怪来袭
    -- local tthqVo = activityVoApi:getActivityVo("tthq")--天天欢庆
    -- local jnbsdVo = activityVoApi:getActivityVo("jnbsd")--纪念币商店
    -- local sznczflVo = activityVoApi:getActivityVo("sznczfl")--四周年充值返利
    -- local wwyfVo = activityVoApi:getActivityVo("wwyf")--心路历程（原无畏远方）
    -- if  (bbwVo~=nil and activityVoApi:isStart(bbwVo)) or
    --     (hglxVo~=nil and activityVoApi:isStart(hglxVo)) or
    --     (sqhxVo~=nil and activityVoApi:isStart(sqhxVo) and sqhxVo.version and sqhxVo.version==1) or
    --     (tthqVo~=nil and activityVoApi:isStart(tthqVo)) or
    --     (jnbsdVo~=nil and activityVoApi:isStart(jnbsdVo)) or
    --     (sznczflVo~=nil and activityVoApi:isStart(sznczflVo) and sznczflVo.version ~= 4 and sznczflVo.version ~= 5) or
    --     (wwyfVo~=nil and activityVoApi:isStart(wwyfVo)) then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.anniversary4Btn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "newYear_enterIcon.png"
    --         local function sevendaysHandler(hd,fn,idx)
    --             require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversary4Dialog"
    --             local td = acAnniversary4Dialog:new(4)
    --             tabTb = {}
    --             local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,getlocal("activity_anniversary4_title"),true,4);
    --             sceneGame:addChild(vd,4)
    --         end
    --         self.anniversary4Btn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.anniversary4Btn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.anniversary4Btn:getContentSize().width
    --         local h = self.anniversary4Btn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.anniversary4Btn:addChild(clickArea)

    --         self.anniversary4Btn:setScaleX(self.m_iconScaleX)
    --         self.anniversary4Btn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.anniversary4Btn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.anniversary4Btn:getContentSize().width/2
    --         local posY = -30-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal("activity_anniversary4_title"),fontSize,CCSizeMake(110,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal("activity_anniversary4_title"),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.anniversary4Btn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon11 = self.anniversary4Btn
    --         self:resetRightTopIconPos()
    --     else
    --         if true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag11 = true
    --             else
    --                 self.m_rightTopIconTab.flicker11 = G_addFlicker(self.anniversary4Btn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.anniversary4Btn)
    --             self.m_rightTopIconTab.flicker11 =  nil
    --             self.m_rightTopIconTab.flickerFlag11 = nil
    --         end
    --     end
    -- else
    --     if self.anniversary4Btn~=nil then 
    --         self.anniversary4Btn:removeFromParentAndCleanup(true)
    --         self.anniversary4Btn=nil
    --     end
    --     self.m_rightTopIconTab.flicker11 =  nil
    --     self.m_rightTopIconTab.flickerFlag11 = nil
    --     if self.m_rightTopIconTab.icon11~=nil then
    --         self.m_rightTopIconTab.icon11=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showAnniversary5Btn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local wxtmVo = activityVoApi:getActivityVo("wxtm") -- 五星同盟
    -- local tthqVo = activityVoApi:getActivityVo("tthq")--天天欢庆
    -- local sznczflVo = activityVoApi:getActivityVo("sznczfl")--充值返利
    -- local wwyfVo = activityVoApi:getActivityVo("wwyf")--无畏远方
    -- if  (wxtmVo~=nil and activityVoApi:isStart(wxtmVo)) or
    --     (tthqVo~=nil and activityVoApi:isStart(tthqVo)) or
    --     (sznczflVo~=nil and activityVoApi:isStart(sznczflVo)) or
    --     (wwyfVo~=nil and activityVoApi:isStart(wwyfVo)) then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.anniversary5Btn == nil then 
    --         local function onclick()
    --         end

    --         local frameNameBox = "annivrsary5_icon.png"
    --         local titleStr = getlocal("activity_anniversary5_title")
    --         -- if G_is3KwanPlat() then
    --         --     titleStr = getlocal("activity_anniversary5_title2")
    --         --     frameNameBox = "annivrsary5_icon_cn.png"
    --         -- end

    --         local function acAnniversary5Handler(hd,fn,idx)
    --             require "luascript/script/game/scene/gamedialog/activityAndNote/acAnniversary5Dialog"
    --             local td = acAnniversary5Dialog:new()
    --             tabTb = {}
    --             local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
    --             sceneGame:addChild(vd,4)
    --         end
    --         self.anniversary5Btn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.anniversary5Btn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",acAnniversary5Handler)
    --         local w = self.anniversary5Btn:getContentSize().width
    --         local h = self.anniversary5Btn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.anniversary5Btn:addChild(clickArea)

    --         self.anniversary5Btn:setScaleX(self.m_iconScaleX)
    --         self.anniversary5Btn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.anniversary5Btn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.anniversary5Btn:getContentSize().width/2
    --         local posY = -30-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(110,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(titleStr,18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.anniversary5Btn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon16 = self.anniversary5Btn
    --         self:resetRightTopIconPos()
    --     else
    --         if true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag16 = true
    --             else
    --                 self.m_rightTopIconTab.flicker16 = G_addFlicker(self.anniversary5Btn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.anniversary5Btn)
    --             self.m_rightTopIconTab.flicker16 =  nil
    --             self.m_rightTopIconTab.flickerFlag16 = nil
    --         end
    --     end
    -- else
    --     if self.anniversary5Btn~=nil then 
    --         self.anniversary5Btn:removeFromParentAndCleanup(true)
    --         self.anniversary5Btn=nil
    --     end
    --     self.m_rightTopIconTab.flicker16 =  nil
    --     self.m_rightTopIconTab.flickerFlag16 = nil
    --     if self.m_rightTopIconTab.icon16~=nil then
    --         self.m_rightTopIconTab.icon16=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showNewYearAcBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local sznczflVo = activityVoApi:getActivityVo("sznczfl") --充值返利
    -- -- 至臻精选（新年版）
    -- local nqctVo = activityVoApi:getActivityVo("nqct") -- 牛气冲天
    -- local jnttVo = activityVoApi:getActivityVo("jntt") -- 金牛踏蹄
    -- local xsndVo = activityVoApi:getActivityVo("xsnd") -- 小试牛刀
    -- if  (sznczflVo~=nil and activityVoApi:isStart(sznczflVo) and sznczflVo.version == 2) or
    --     (nqctVo~=nil and nqctVo.acCfg and activityVoApi:isStart(nqctVo) and nqctVo.acCfg.version == 1) or
    --     (jnttVo~=nil and jnttVo.acCfg and activityVoApi:isStart(jnttVo) and jnttVo.acCfg.version == 2) or
    --     (xsndVo~=nil and xsndVo.acCfg and activityVoApi:isStart(xsndVo) and xsndVo.acCfg.version == 2)
    -- then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.newYearAcBtn == nil then 
    --         local function onclick()
    --         end

    --         local frameNameBox = "ac_newYearAcMainDialog_enterIcon.png"
    --         local titleStr = getlocal("activity_anniversary4_title")

    --         local function acAnniversary5Handler(hd,fn,idx)
    --             require "luascript/script/game/scene/gamedialog/activityAndNote/newYearAcMainDialog"
    --             local td = newYearAcMainDialog:new()
    --             tabTb = {}
    --             local vd = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,titleStr,true,4);
    --             sceneGame:addChild(vd,4)
    --         end
    --         self.newYearAcBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.newYearAcBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",acAnniversary5Handler)
    --         local w = self.newYearAcBtn:getContentSize().width
    --         local h = self.newYearAcBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.newYearAcBtn:addChild(clickArea)

    --         self.newYearAcBtn:setScaleX(self.m_iconScaleX)
    --         self.newYearAcBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.newYearAcBtn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.newYearAcBtn:getContentSize().width/2
    --         local posY = -5-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(titleStr,fontSize,CCSizeMake(110,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(titleStr,18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.newYearAcBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon18 = self.newYearAcBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag18 = true
    --             else
    --                 self.m_rightTopIconTab.flicker18 = G_addFlicker(self.newYearAcBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.newYearAcBtn)
    --             self.m_rightTopIconTab.flicker18 =  nil
    --             self.m_rightTopIconTab.flickerFlag18 = nil
    --         end
    --     end
    -- else
    --     if self.newYearAcBtn~=nil then 
    --         self.newYearAcBtn:removeFromParentAndCleanup(true)
    --         self.newYearAcBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker18 =  nil
    --     self.m_rightTopIconTab.flickerFlag18 = nil
    --     if self.m_rightTopIconTab.icon18~=nil then
    --         self.m_rightTopIconTab.icon18=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showTzjwAcBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local tzjwVo = activityVoApi:getActivityVo("tzjw")--添砖加瓦
    -- if  (tzjwVo~=nil and activityVoApi:isStart(tzjwVo)) then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.tzjwAcBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "ac_tzjw_enterIcon.png"
    --         local tzjwVersion = acTzjwVoApi:getVersion( )
    --         if tzjwVersion>1 then
    --             frameNameBox = "ac_tzjw_enterIcon_v"..tzjwVersion..".png"
    --         end
    --         local function sevendaysHandler(hd,fn,idx)
    --             acTzjwVoApi:showMainDialog(4)
    --         end
    --         self.tzjwAcBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.tzjwAcBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.tzjwAcBtn:getContentSize().width
    --         local h = self.tzjwAcBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.tzjwAcBtn:addChild(clickArea)

    --         self.tzjwAcBtn:setScaleX(self.m_iconScaleX)
    --         self.tzjwAcBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.tzjwAcBtn,4)

    --         local posX = self.tzjwAcBtn:getContentSize().width/2
    --         local posY = 10
    --         local sjbLabel
    --         local sjbLabelName = getlocal("ac_tzjw_title")
            
    --         if tzjwVersion>1 then
    --             sjbLabelName = getlocal("ac_tzjw_title_v"..tzjwVersion)
    --         end
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(sjbLabelName,G_getLS(18,16),CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
    --         else
    --             sjbLabel = GetTTFLabel(sjbLabelName,18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,1))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.tzjwAcBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon12 = self.tzjwAcBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if acTzjwVoApi:canReward() == true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag12 = true
    --             else
    --                 self.m_rightTopIconTab.flicker12 = G_addFlicker(self.tzjwAcBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.tzjwAcBtn)
    --             self.m_rightTopIconTab.flicker12 =  nil
    --             self.m_rightTopIconTab.flickerFlag12 = nil
    --         end
    --     end
    -- else
    --     if self.tzjwAcBtn~=nil then 
    --         self.tzjwAcBtn:removeFromParentAndCleanup(true)
    --         self.tzjwAcBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker12 =  nil
    --     self.m_rightTopIconTab.flickerFlag12 = nil
    --     if self.m_rightTopIconTab.icon12~=nil then
    --         self.m_rightTopIconTab.icon12=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end


function mainUI:showQghdAcBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end
    -- local isShow = false
    -- local qghdVo = activityVoApi:getActivityVo("qghd")--抢购活动
    -- local permitLevel = 30 
    -- if acQghdVoApi then
    --     permitLevel = acQghdVoApi:getPermitLevel()
    -- end

    -- if (qghdVo~=nil and activityVoApi:isStart(qghdVo) == true and G_isShowZeroPay("qghd")==true) and playerVoApi:getPlayerLevel() >= permitLevel then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.qghdAcBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "ac_qghd_enterIcon.png"
    --         local function sevendaysHandler(hd,fn,idx)
    --             acQghdVoApi:showMainDialog(4)
    --         end
    --         self.qghdAcBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.qghdAcBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.qghdAcBtn:getContentSize().width
    --         local h = self.qghdAcBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.qghdAcBtn:addChild(clickArea)

    --         self.qghdAcBtn:setScaleX(self.m_iconScaleX)
    --         self.qghdAcBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.qghdAcBtn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.qghdAcBtn:getContentSize().width/2
    --         local posY = -10-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal("ac_qghd_title"),fontSize,CCSizeMake(100,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal("ac_qghd_title"),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.qghdAcBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon13 = self.qghdAcBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if acQghdVoApi:canReward() == true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag13 = true
    --             else
    --                 self.m_rightTopIconTab.flicker13 = G_addFlicker(self.qghdAcBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.qghdAcBtn)
    --             self.m_rightTopIconTab.flicker13 =  nil
    --             self.m_rightTopIconTab.flickerFlag13 = nil
    --         end
    --     end
    -- else
    --     if self.qghdAcBtn~=nil then 
    --         self.qghdAcBtn:removeFromParentAndCleanup(true)
    --         self.qghdAcBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker13 =  nil
    --     self.m_rightTopIconTab.flickerFlag13 = nil
    --     if self.m_rightTopIconTab.icon13~=nil then
    --         self.m_rightTopIconTab.icon13=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end


function mainUI:showHbyAcBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local hbyVo = activityVoApi:getActivityVo("hby")--红包雨
    -- local permitLevel = 30 
    -- if acHbyVoApi then
    --     permitLevel = acHbyVoApi:getPermitLevel()
    -- end

    -- if  (hbyVo~=nil and activityVoApi:isStart(hbyVo)) and playerVoApi:getPlayerLevel() >= permitLevel then
    --     isShow = true
    -- end

    -- if isShow then
    --     if self.hbyAcBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "redBag_icon.png"
    --         local function sevendaysHandler(hd,fn,idx)
    --             acHbyVoApi:showMainDialog(4)
    --         end
    --         self.hbyAcBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.hbyAcBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",sevendaysHandler)
    --         local w = self.hbyAcBtn:getContentSize().width
    --         local h = self.hbyAcBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.hbyAcBtn:addChild(clickArea)

    --         self.hbyAcBtn:setScaleX(self.m_iconScaleX)
    --         self.hbyAcBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.hbyAcBtn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.hbyAcBtn:getContentSize().width/2
    --         local posY = -23-yOffset
    --         local sjbLabel
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal("ac_hby_title"),fontSize,CCSizeMake(100,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal("ac_hby_title"),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.hbyAcBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon14 = self.hbyAcBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if acHbyVoApi:canReward() == true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag14 = true
    --             else
    --                 self.m_rightTopIconTab.flicker14 = G_addFlicker(self.hbyAcBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.hbyAcBtn)
    --             self.m_rightTopIconTab.flicker14 =  nil
    --             self.m_rightTopIconTab.flickerFlag14 = nil
    --         end
    --     end
    -- else
    --     if self.hbyAcBtn~=nil then 
    --         self.hbyAcBtn:removeFromParentAndCleanup(true)
    --         self.hbyAcBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker14 =  nil
    --     self.m_rightTopIconTab.flickerFlag14 = nil
    --     if self.m_rightTopIconTab.icon14~=nil then
    --         self.m_rightTopIconTab.icon14=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:showKxdlljBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- local acKxdlljVo = activityVoApi:getActivityVo("kxdllj") -- 可选登陆领奖
    -- if  (acKxdlljVo~=nil and activityVoApi:isStart(acKxdlljVo)) then
    --     if acKxdlljVo.r ~= nil and acKxdlljVo.r == 1 then
    --         isShow = false
    --     else
    --         isShow = true
    --     end
    -- end

    -- if isShow then
    --     if self.kxdlljAcBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "ac_kxdllj.png"
    --         local kxVersion = acKxdlljVoApi:getVersion()
    --         if kxVersion == 2 then
    --             frameNameBox = "ac_kxdlljV2.png"
    --         end
    --         local function dwSevendaysHandler(hd,fn,idx)
    --             acKxdlljVoApi:showMainDialog(4)
    --         end
    --         self.kxdlljAcBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.kxdlljAcBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",dwSevendaysHandler)
    --         local w = self.kxdlljAcBtn:getContentSize().width
    --         local h = self.kxdlljAcBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.kxdlljAcBtn:addChild(clickArea)

    --         self.kxdlljAcBtn:setScaleX(self.m_iconScaleX)
    --         self.kxdlljAcBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.kxdlljAcBtn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.kxdlljAcBtn:getContentSize().width/2
    --         local posY = -10-yOffset
    --         local sjbLabel
    --         local kxVersion = acKxdlljVoApi:getVersion()
    --         local sjbLabelStr = "ac_kxdllj_lb5"
    --         if kxVersion == 2 then
    --             sjbLabelStr = "ac_kxdllj_lb5_v2"
    --         end
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal(sjbLabelStr),fontSize,CCSizeMake(100,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal(sjbLabelStr),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.kxdlljAcBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon15 = self.kxdlljAcBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if acKxdlljVoApi:canReward() == true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag15 = true
    --             else
    --                 self.m_rightTopIconTab.flicker15 = G_addFlicker(self.kxdlljAcBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.kxdlljAcBtn)
    --             self.m_rightTopIconTab.flicker15 =  nil
    --             self.m_rightTopIconTab.flickerFlag15 = nil
    --         end
    --     end
    -- else
    --     if self.kxdlljAcBtn~=nil then 
    --         self.kxdlljAcBtn:removeFromParentAndCleanup(true)
    --         self.kxdlljAcBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker15 =  nil
    --     self.m_rightTopIconTab.flickerFlag15 = nil
    --     if self.m_rightTopIconTab.icon15~=nil then
    --         self.m_rightTopIconTab.icon15=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

-- 塔防配置里的可选登录领奖
function mainUI:showKxdlljTDBtn()
    -- if(newGuidMgr:isNewGuiding()==true)then
    --     return
    -- end

    -- local isShow = false
    -- if base.towerDefence == 1 then
    --     local isEnd = kxdlljTDVoApi:isEnd()
    --     local bigRewardState = kxdlljTDVoApi:getBigRewardState()
    --     local st = kxdlljTDVoApi:getRealSt()

    --     if st == nil then
    --         isShow = false
    --     elseif st == 0 or st > base.serverTime or isEnd or bigRewardState == 1 then
    --         isShow = false
    --     else
    --         isShow = true
    --     end
    -- end

    -- if isShow then
    --     if self.kxdlljTDAcBtn == nil then 
    --         local function onclick()
    --         end
    --         local frameNameBox = "kxdlljTD_icon.png"
    --         local function kxdlljTDHandler(hd,fn,idx)
    --             kxdlljTDVoApi:showMainDialog(4)
    --         end
    --         self.kxdlljTDAcBtn=LuaCCSprite:createWithSpriteFrameName(frameNameBox,onclick)
    --         self.kxdlljTDAcBtn:setAnchorPoint(ccp(0.5,0.5))

    --         local clickArea = LuaCCSprite:createWithSpriteFrameName("Opacity.png",kxdlljTDHandler)
    --         local w = self.kxdlljTDAcBtn:getContentSize().width
    --         local h = self.kxdlljTDAcBtn:getContentSize().height
    --         clickArea:setPosition(ccp(w/2+3, h/2))
    --         clickArea:setAnchorPoint(ccp(0.5,0.5))
    --         clickArea:setTouchPriority(-23)
    --         clickArea:setOpacity(0)
    --         clickArea:setScaleX(1.4/(self.m_iconScaleX/2))
    --         clickArea:setScaleY(1.9/(self.m_iconScaleY/2))
    --         clickArea:setTag(11)
    --         self.kxdlljTDAcBtn:addChild(clickArea)

    --         self.kxdlljTDAcBtn:setScaleX(self.m_iconScaleX)
    --         self.kxdlljTDAcBtn:setScaleY(self.m_iconScaleY)
    --         self.myUILayer:addChild(self.kxdlljTDAcBtn,4)
            
    --         local fontSize = 18
    --         local yOffset = 0
    --         if G_isLongLanguage() then
    --             fontSize = 16
    --             yOffset = 50
    --         end

    --         local posX = self.kxdlljTDAcBtn:getContentSize().width/2
    --         local posY = -10-yOffset
    --         local sjbLabel
    --         local sjbLabelStr = "ac_kxdllj_lb5"
    --         if G_isLongLanguage() then
    --             sjbLabel = GetTTFLabelWrap(getlocal(sjbLabelStr),fontSize,CCSizeMake(100,100),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    --         else
    --             sjbLabel = GetTTFLabel(getlocal(sjbLabelStr),18)
    --         end
    --         sjbLabel:setAnchorPoint(ccp(0.5,0))
    --         sjbLabel:setScaleX(1/self.m_iconScaleX)
    --         sjbLabel:setScaleY(1/self.m_iconScaleY)
    --         sjbLabel:setColor(G_Color_Build_Name)
    --         sjbLabel:setPosition(ccp(posX,posY))
    --         sjbLabel:setTag(1)
    --         self.kxdlljTDAcBtn:addChild(sjbLabel,1)
    --         --添加文字阴影
    --         if G_isLongLanguage() then
    --         else
    --             self:addIconBottomLabel(sjbLabel)
    --         end

    --         self.m_rightTopIconTab.icon17 = self.kxdlljTDAcBtn
    --         self:resetRightTopIconPos()
    --     else
    --         if kxdlljTDVoApi:canReward() == true then -- 是否转圈
    --             if self.btnBar3 and self.btnBar3:getSwitchFlag() == 1 then
    --                 self.m_rightTopIconTab.flickerFlag17 = true
    --             else
    --                 self.m_rightTopIconTab.flicker17 = G_addFlicker(self.kxdlljTDAcBtn,3,3)
    --             end
    --         else
    --             G_removeFlicker(self.kxdlljTDAcBtn)
    --             self.m_rightTopIconTab.flicker17 = nil
    --             self.m_rightTopIconTab.flickerFlag17 = nil
    --         end
    --     end
    -- else
    --     if self.kxdlljTDAcBtn~=nil then 
    --         self.kxdlljTDAcBtn:removeFromParentAndCleanup(true)
    --         self.kxdlljTDAcBtn=nil
    --     end
    --     self.m_rightTopIconTab.flicker17 = nil
    --     self.m_rightTopIconTab.flickerFlag17 = nil
    --     if self.m_rightTopIconTab.icon17~=nil then
    --         self.m_rightTopIconTab.icon17=nil
    --         self:resetRightTopIconPos()
    --     end
    -- end
end

function mainUI:updateSqhx()

    local function showFun()
        local function touchLuaSp()
            require "luascript/script/game/scene/gamedialog/activityAndNote/acSqhxBuffDialog"

            self.acSqhxBuffDialog=acSqhxBuffDialog:new()
            self.acSqhxBuffDialog:init(4)
        end
        local posX = self.mySpriteLeft:getContentSize().width
        local posY = -80
        if base.worldCupSwitch == 1 and base.worldCupVersion == 4 then
            self.sqhxBuffBtn = LuaCCSprite:createWithSpriteFrameName("mainUIBuff_sqhx.png",touchLuaSp)
            posX = posX + 36
            posY = -36
        else
            self.sqhxBuffBtn = LuaCCSprite:createWithSpriteFrameName("ac_sqhx_buff_Icon.png",touchLuaSp)
        end
        self.sqhxBuffBtn:setAnchorPoint(ccp(0,0))
        self.sqhxBuffBtn:setPosition(ccp(posX,posY))
        -- self.sqhxBuffBtn:setTag(101)
        self.mySpriteLeft:addChild(self.sqhxBuffBtn,-1)
        self.sqhxBuffBtn:setTouchPriority(-21)
    end

    local function hideFun()
        self.sqhxBuffBtn:removeFromParentAndCleanup(true)
        self.sqhxBuffBtn=nil
    end

    local isShowIcon = base:isShowBuffIcon()
    if isShowIcon then
        if self.sqhxBuffBtn==nil then
            showFun()
        end
    else
        if self.sqhxBuffBtn then
            base.sqhxBuff={}
            hideFun()
        end
    end
end

function mainUI:updateAiShopIcon()
    -- if aiShopVoApi and aiShopVoApi:checkIfOpen() == true then
    --     if self.m_rightTopIconTab.icon7 then
    --         local timeLable = tolua.cast(self.m_rightTopIconTab.icon7:getChildByTag(2),"CCLabelTTF")
    --         local showTime = aiShopVoApi:getLastTime()
    --         timeLable:setString(tostring(showTime))
    --     else
    --         self:addAiShopIcon()
    --     end
    -- elseif self.m_rightTopIconTab.icon7 then
    --     G_removeFlicker(self.m_rightTopIconTab.icon7)
    --     self.m_rightTopIconTab.flicker7 =  nil
    --     self.m_rightTopIconTab.flickerFlag7 = nil
    --     self.m_rightTopIconTab.icon7:removeFromParentAndCleanup(true)
    --     self.m_rightTopIconTab.icon7 = nil
        
    --     self:resetRightTopIconPos()
    -- end
end

function mainUI:showMoveUi()
    -- self:setHide()
    self.myUILayer:setPositionX(999)
    portScene:allResBuildingWaitMove()
    self.moveTitleBg = CCSprite:createWithSpriteFrameName("common_titleBg.png")
    self.moveTitleBg:setAnchorPoint(ccp(0.5,1))
    self.moveTitleBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight))
    sceneGame:addChild(self.moveTitleBg,3)

    local titleLb = GetTTFLabel(getlocal("resourceBuilding_moveTitle"),G_mainTitleSize)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(getCenterPoint(self.moveTitleBg))
    self.moveTitleBg:addChild(titleLb)

    local function close()
        PlayEffect(audioCfg.mouseClick)
        self:hideMoveUi()
    end
    local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)      
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-25)
    closeBtn:setPosition(ccp(self.moveTitleBg:getContentSize().width-closeBtnItem:getContentSize().width,self.moveTitleBg:getContentSize().height*0.5))
    self.moveTitleBg:addChild(closeBtn)
end

function mainUI:hideMoveUi()
    if self.moveTitleBg then
        self.moveTitleBg:removeFromParentAndCleanup(true)
        self.moveTitleBg = nil
    end
    buildingVoApi:removeMovingBuildId()
    -- self:setShow()
    self.myUILayer:setPositionX(0)
    portScene:allResBuildingNotWaitMove()
end

-- 刷新火焰岛入口图标（世界地图）
function mainUI:refreshFireLandBtn()
    -- local status,leftTime = fireLandVoApi:checkShowFireLandIcon()
    -- if self.fireLandBtn==nil then
    --     if status>0 then
    --         local function showDialog()
    --             PlayEffect(audioCfg.mouseClick)
    --             fireLandVoApi:showFireLandMainDialog(3)
    --         end
    --         local fireLandItem = GetButtonItem6("fireLand_mainIcon1.png",showDialog)
    --         fireLandItem:setAnchorPoint(ccp(1,1))
    --         fireLandItem:setPosition(G_VisibleSizeWidth-100,0)

    --         self.fireLandBtn = CCMenu:createWithItem(fireLandItem)
    --         self.fireLandBtn:setTouchPriority(-21)
    --         self.fireLandBtn:setPosition(0,0)
    --         self.mySpriteWorld:addChild(self.fireLandBtn)
    --     end
    -- else
    --     if status<=0 then
    --         self.fireLandBtn:removeFromParentAndCleanup(true)
    --         self.fireLandBtn = nil
    --     end
    -- end
end

function mainUI:showOfficialWebsiteBtn()
    if base.officialWeb~=1 then
        do return end
    end

    local function showBindEmailDialog()
        if G_checkClickEnable()==false then
            do
               return
            end
        else
          base.setWaitTime=G_getCurDeviceMillTime()
        end
        require "luascript/script/game/scene/gamedialog/probabilitySmallDialog"
        local td=probabilitySmallDialog:new()
        local dialog=td:init(3)
        sceneGame:addChild(dialog,3)
    end

    local function showBtn()
        if self.officialWebsiteBtn==nil then   
            self.officialWebsiteBtn=LuaCCSprite:createWithSpriteFrameName("OfficialWebsiteBtn.png",showBindEmailDialog)
            self.officialWebsiteBtn:setAnchorPoint(ccp(1,0.5))
            self.officialWebsiteBtn:setTouchPriority(-25)
            self.officialWebsiteBtn:setPosition(G_VisibleSizeWidth-20,220)
            self.myUILayer:addChild(self.officialWebsiteBtn,3)
            -- 下方加个文字label
            local signLabel = GetTTFLabelWrap(getlocal("web_Probability"),22,CCSizeMake(self.officialWebsiteBtn:getContentSize().width-10,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            signLabel:setAnchorPoint(ccp(0.5,1))
            signLabel:setColor(ccc3(206,206,206))
            signLabel:setPosition(ccp(self.officialWebsiteBtn:getContentSize().width*0.5+2,10))
            self.officialWebsiteBtn:addChild(signLabel,1)
       end
    end
    showBtn()
end

function mainUI:showRightTopQuickBtn()
    require "luascript/script/componet/mainUiQuickBtn"
    local params = {
        parent = self.mySpriteMain,
        layerNum = 2,
        pos = ccp(self.mySpriteMain:getContentSize().width, 50),
    }
    local layer = mainUiQuickBtn:init(params)
end

-- 在游戏主界面显示快捷入口，战斗开始中
function mainUI:checkStartTipsPanel()
    if acHhzfVoApi then
        local vo = activityVoApi:getActivityVo("hhzf")
        if vo~=nil and activityVoApi:isStart(vo) and vo.ast and vo.rid and vo.rid>0 then
            local cfg = acHhzfVoApi:getCfg()
            local lastTime = vo.ast + cfg.duration - base.serverTime
            if base.serverTime>vo.ast and lastTime>0 then
                if self.hhzfJoinPanel==nil then
                    local function joinFun()
                        acHhzfVoApi:showMainDialog(3, true)
                    end
                    self.hhzfJoinPanel = G_addSp(self.myUILayer, ccp(G_SW*0.55, G_SH-160), "ac_hhzf_main_ui_join_bkg.png", {anchorCcp=ccp(0.5,0.5), childNum=16, layerNum=2, touchNum=3, callFun=joinFun})
                    local dw = G_getW(self.hhzfJoinPanel)
                    local dh = G_getH(self.hhzfJoinPanel)
                    G_addWrapLb(self.hhzfJoinPanel, ccp((G_getW(self.hhzfJoinPanel)-200)*0.5, 20), getlocal("ac_hhzf_main_ui_join_panel_desc"), G_getLS(20,16), 200, {anchorCcp=ccp(0, 0.5), lbType="center"})
                    G_addLb(self.hhzfJoinPanel, ccp(dw*0.5, 50), G_formatActiveDate(lastTime), 20, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorEquipBlue, tag=101})
                    local arrowSp = G_addSp(self.hhzfJoinPanel, ccp(G_getW(self.hhzfJoinPanel)-36, 50), "ac_hhzf_arrow.png", {anchorCcp=ccp(0.5,0.5)})
                end
                tolua.cast(self.hhzfJoinPanel:getChildByTag(101),"CCLabelTTF"):setString(G_formatActiveDate(lastTime))
            elseif self.hhzfJoinPanel then
                self.hhzfJoinPanel:removeFromParentAndCleanup(true)
                self.hhzfJoinPanel = nil
            end
        end
    end
end

function mainUI:refreshTowerMissionBtnPos()
    if self.towerMissionBtn then
        self.towerMissionBtn:setVisible(true)
        if (base.worldCupSwitch == 1 and base.worldCupVersion == 4) or newGuidMgr:isNewGuiding() == true then
            self.towerMissionBtn:setPosition(ccp(50,245))
        else
            self.towerMissionBtn:setPosition(ccp(65 + self.towerMissionBtn:getContentSize().width/2,320))
        end
    end
end

-- 显示潜艇巡逻的按钮
function mainUI:showTowerMissionBtn()
    if towerMissionVoApi and towerMissionVoApi:checkOpen()==true then
        if self and self.towerMissionBtn==nil then

            G_ap("public/towerMission/towerMissionIcon")

            local function onclick()   
                towerMissionVoApi:showMainDialog(3)
            end

            self.towerMissionBtn=LuaCCSprite:createWithSpriteFrameName("towerMission_icon.png",onclick)
            self.towerMissionBtn:setAnchorPoint(ccp(0.5,0.5))
            self.towerMissionBtn:setIsSallow(true)
            self.towerMissionBtn:setTouchPriority(-24)
            self.myUILayer:addChild(self.towerMissionBtn)

            self:refreshTowerMissionBtnPos()

            local actionSp = CCSprite:createWithSpriteFrameName("towerMission_icon1.png")
            actionSp:setPosition(getCenterPoint(self.towerMissionBtn))
            self.towerMissionBtn:addChild(actionSp, -1)

            local actionTmp = G_getImageSequenceAnimate("towerMission_icon",1,15,0.07,true)
            actionSp:runAction(actionTmp)
        end
    else
        if self and self.towerMissionBtn~=nil then
            self.towerMissionBtn:removeFromParentAndCleanup(true)
            self.towerMissionBtn=nil

            G_rp("public/towerMission/towerMissionIcon")
        end
    end
end

function mainUI:dispose()
    if self.moveTitleBg then
        self.moveTitleBg:removeFromParentAndCleanup(true)
        self.moveTitleBg = nil
    end
    fightCompensateVoApi:setRewardState(0)
    ydlbVoApi:setRewardState(0)
    self.fightComBtn=nil
    self.fightComBtnBg=nil
    self.worldCupLiHuaTb = nil
    self.myUILayer=nil
    self.mySpriteLeft=nil
    self.mySpriteRight=nil
    self.mySpriteDown=nil
    self.mySpriteWorld=nil
    self.mySpriteMain=nil
    self.m_labelMoney=nil
    self.m_labelMoneyBottom=nil
    self.m_labelMoney1=nil
    self.m_labelGold=nil
    self.m_labelR1=nil
    self.m_labelR2=nil
    self.m_labelR3=nil
    self.m_labelR4=nil
    self.m_labelLevel=nil
    self.m_menuToggle=nil
    self.m_menuToggleSmall=nil
    self.tv=nil
    self.m_luaSpTab=nil
    self.m_funcBtnTab=nil
    self.m_luaLayer=nil
    self.m_luaSp1=nil
    self.m_luaSp2=nil
    self.m_luaSp3=nil
    self.m_luaSp4=nil
    self.m_luaSp5=nil
    self.m_luaSp6=nil
    self.m_luaSp7=nil
    self.m_skillHeigh=nil
    self.m_dis=nil
    self.m_luaTime=nil
    self.m_pointLuaSp=nil
   
    self.m_pointVip=nil
    self.m_vipLevel=nil
    self.m_iconScaleX=nil
    self.m_iconScaleY=nil
    -- self.m_dailySp=nil
    self.ffAcSp=nil
    self.m_taskSp=nil
    self.m_enemyComingSp=nil
    self.m_countdownLabel=nil
    -- self.m_travelTimeLabel=nil
    self.m_travelSp=nil
    self.m_newsNumTab={}
    self.m_lastSearchXValue=0
    self.m_lastSearchYValue=0
    self.m_chatBg=nil
    self.m_chatBtn=nil
    self.m_labelLastType=nil
    self.m_labelLastMsg=nil
    self.m_labelLastName=nil
    self.m_bookmak=nil
    self.m_labelX=nil
    self.m_labelY=nil
    self.m_flagTab=nil
    self.m_rechargeBtn=nil
    self.m_showWelcome=nil
    self.m_luaSpBuff=nil
    self.m_luaSpBuffSp1=nil
    self.m_luaSpBuffSp2=nil
    self.m_luaSpBuffSp3=nil
    self.m_luaSpBuffSp4=nil
    self.m_luaSpBuffSp5=nil
    self.m_luaSpBuffSp6=nil
    self.m_newGiftsSp=nil
    self.m_dailyRewardSp=nil
    self.m_acAndNoteSp = nil
    -- self.dialog_acAndNote = nil
    self.m_leftIconTab={}
    self.m_rightTopIconTab={}
    self.m_isNewGuide=nil
    self.m_isShowDaily=nil
    self.m_newYearIcon=nil
    self.m_noticeIcon=nil
    self.m_helpDefendIcon=nil
    self.m_helpDefendLabel=nil
    self.fbInviteBtnHasShow=false
    self.CoffeeForumBtnHasShow=false
    -- self.onlinePackageBtn=nil
    self.m_signIcon=nil
    self.m_functionBtnTb=nil
    self.needShowAccessoryGuide=nil
    self.isShowAct=false
    self.isClickFirstRechargeBtn = false
    self.firstRechargeBg=nil
    self.firstRechargeFlicker=nil

    self.isShowplatformAwards =false
    self.isRequestPlatformAwards=false
    self.m_joinAllianceSp=nil
    
    self.taskFlicker = nil
    self.m_mainTaskBg=nil
    self.m_mainTaskBtn=nil
    self.showMainTask=true
    -- self.mainTaskBgCanMove=true
    self.isNewGuideShow=true
    self.m_showInterval=10
    self.m_lastShowTime=0
    self.m_lastMainTaskId=0
    self.m_lastFinish=nil
    self.m_mtRefresh=true
    eventDispatcher:removeEventListener("user.basemove",self.baseMoveListener)
    self.baseMoveListener=nil
    self.isShowFundsExtract=nil
    self.m_showFriendTime=300
    self.addChangename=true
    self.isbuildingID=-1
    -- self.tipIcons = nil
    -- self.mainTaskFlag = false

    self.m_haveAddDirectSign=false
    self.m_directSign=nil --方向标按钮，self.mainUI的子节点，tag为3001
    self.m_directSignItem=nil
    self.m_distanceLabel=nil --方向标上面的距离显示label，m_directSign的子节点，tag为3002
    self.m_angle=0

    -- 2015.06.04 增加敌军来袭、出征、协防的标记位
    self.m_travelFlag=nil
    self.m_hasEnemyNum=nil --敌军来袭的数量
    self.m_attackSoltNum=nil --出征的数量
    self.m_helpDefendNum=nil --协防的数量

    -- 活动图标的坐标
    self.m_activityIconPosX=587
    self.m_activityIconPosY=G_VisibleSizeHeight-142
    -- 右上角第一排图标的坐标起点
    self.m_leftIconPosX=587
    self.m_leftIconPosY=G_VisibleSizeHeight-142
    -- 右上角可消失图标的坐标
    self.m_rightTopIconPosX=587
    self.m_rightTopIconPosY=G_VisibleSizeHeight-237

    self.guideGirl=nil
    self.lastClickLevel=0

    self.guideHelperDialogSp=nil

    self.playerLevelUpgradeSp=nil
    self.newPlayerLevelUpgradeBg = nil -- 角色等级提升的动画
    self.skillLevelUpgradeSp=nil
    self.commandedLevelUpgradeSp=nil
    self.taskItemlb=nil

    self.tomorrowPowerSp=nil -- 明日战力暴增
    self.tomorrowPowerLabel=nil -- 明日战力暴增倒计时label
    
    self.m_luaSpStateTab={} -- 标记左侧快捷键的状态

    self.needRefreshBoomInfo=false -- 是否需要更新繁荣度信息

    self.goldSpForAnim = nil

    self.showMiniFleetSlotFlag = false -- 是否显示行军队列小面板
    self.miniFleetSlotLayer = nil -- 行军队列缩略小面板
    self.miniFleetSlotTv = nil -- 行军队列缩略的tableview
    self.fleetSlotTab = nil -- 行军队列数据
    self.tickFleetIcon = {} -- 用于刷新行军队列的icon
    self.tickFleetTimer = {} -- 用于刷新行军队列的进度条
    self.enemyCommingBtn = nil -- 敌军来袭的按钮 只在世界界面显示

    self.rewardCenterBtn = nil 
    self.isShowCreateNameDialog = nil
    self.rewardCenterBtnBg = nil
    self.gatherResLbTb=nil
    self.luckbagTips = nil

    self.luaSpMenu = nil -- 左侧快捷键的menu
    self.powerLb = nil
    self.nameLb = nil
    self.firstOpenPlayPanel = nil--新手引导结束后第一次进入世界自动弹出世界玩法面板
    self.hideMainTaskFlag = false
    if deviceTimeLb then
        self.deviceTimeLb:stopAllActions()
    end
    self.tipBkg=nil
    self.deviceTimeLb=nil
    self.deviceTimeBkg=nil
    self.deviTimeAddX=0

    if self.sevendaysBtn then
        self.sevendaysBtn=nil--开服七日狂欢
    end
    self.sjbBtn=nil -- 8012世界杯
    self.anniversary3Btn=nil --2018三周年

    -- if self.btnBar3 then
    --     self.btnBar3:setSwitchFlag(0)
    --     self.btnBar3:disPose()
    -- end
    self.allianceDomainEnemyBtn = nil
    self.speedUpSmallDialog = nil
    self.domainWarBattleListItem = nil
    self.playerIconTipSp=nil
    if self.sysTipRefreshListener then
      eventDispatcher:removeEventListener("player.sys.tipRefresh",self.sysTipRefreshListener)
      self.sysTipRefreshListener=nil
    end
    
    self.invaderLayer = nil
    self.findInvader = nil
    self.invaderLayerPosY = nil
    self.invaderIcon = nil

    if self.playDialog then
        self.playDialog:dispose()
        self.playDialog = nil
    end
    self.aiShopIcon = nil

    self.chapterTaskBtn = nil

    self.towerMissionBtn = nil
    self.hcgcBtn=nil

    self.anniversary4Btn=nil
    self.anniversary5Btn=nil
    self.newYearAcBtn=nil
    self.tzjwAcBtn = nil
    self.sqhxBuffBtn=nil
    self.qghdAcBtn = nil
    self.kxdlljAcBtn = nil
    self.kxdlljTDAcBtn = nil
    self.hbyAcBtn = nil
    self.hbyBtn = nil
    self.naNewRebindSD = nil

    self.fireLandBtn = nil

    if mainUiQuickBtn then
        mainUiQuickBtn:dispose()
    end

    self.officialWebsiteBtn = nil

    self.hc_isShow = true
    self.miniFleetSlotTitleSp = nil
    if self.hhzfJoinPanel then
        self.hhzfJoinPanel:removeFromParentAndCleanup(true)
        self.hhzfJoinPanel = nil
    end

    G_rp("public/towerMission/towerMissionIcon") 
end




base={
    chatTotalNumTb={300,300,300},
    noteSp=nil,
    noteTb=nil,
    noteLb=nil,
    serverTime=0, 
    localServerTime=0,
    timeCheckDate=0,
    curIndex=0,
    releaseLoadingImg=false,
    waitLayer,
    netWaitLayer,
    waitParent,
    allNeedRefreshDialogs={},--显示的需要刷新的面板
    tipsQueue={}, --自动消失的提示框显示队列
    showNextTip=true,
    lastRecordResourceTime=0,
    lastEnterBackGroundTimeSpan=0,--最后一次进入后台运行经过的时间（毫秒）
    allShowedCommonDialog=0, --当前所有显示在屏幕上的继承至commonDialog的对话框数量
    lastAutoSyncTime=0,--同步数据用的时间
    buildingSortTb=nil, --建筑用于排序的列表
    tickID,
    fastTickID,
    commonDialogOpened_WeakTb={},
    userInfoDaily_honors=0,
    daily_buy_energy={},
    daily_award=0,
    lastEventTime=0,--同步新事件时间
    setWaitTime=0,
    curZoneID=1, --服务器ID
    chatTime=0,--聊天登录的时间戳
    vipPropInfo={}, -- 红钻数量
 
    curOldZoneID=nil, --合服前的服编号
    curZoneServerName="", --当前选择的服务器名称
    curCountry, --当前服务器国家
    curArea, --当前服务器名称
    tmpUserName="", --登录时临时存放的用户填写的绑定过的用户名
    tmpUserPassword="" , --登录时临时存放的用户填写的绑定过的用户密码
    lastSyncTime=0, --最后一次同步的时间
    lastSetWaitTime=0, --最后一次设置等待的时间
    lastServerTime=0,
    access_token="0",
    logints=0,
    curUid=0,
    ttjj=0,--天天基金
    lastSendPayTime=0, --上一次发送支付请求时间

    sendPayTimes=5, --一共发多少次
    curTimeZone=8, --当前时区
    needLoginChatServer=false, --是否需要发送登录聊天服务器请求
    lastSelectedServer, --登录的服务器
    lastOnlineTime=0, --最后一次在线的时间（用于统计同时在线使用）
    isShowFeedDialog=false, --是否显示feed面板
    platformUserId=nil,--接入平台返回的用户ID
    token=nil,
    allianceTime=nil,--记录返回军团改变信息时间戳
    lastGetMyAllianceDataTime=0, --上一次从后台获取自己的公会信息时间
    isAllianceOpen=true,--公会功能已开启标记
    isAllianceSwitch=1,--公会开关 1为开启 0为关闭
    isAllianceSkillSwitch=1,--公会技能开关 1为开启 0为关闭
    isSignSwitch=1,--签到开关
    signupcfg=0, --签到/幸运抽奖升级配置开关

    isAllianceFubenSwitch=0,--公会副本开关 1为开启 0为关闭
    isCodeSwitch=0,--激活码开关
    ifFriendOpen=0, --好友功能是否开放
    ifAccessoryOpen=0, --配件功能是否开放
    isAllianceWarSwitch=0,--军团战开关

    efunLoginParms=nil, --efun 平台需要后台验证用户的合法性
    loginurl=nil, --登录地址
    payurl=nil, --支付地址
    getSvrConfigFromHttpSuccess=false,
    getSvrConfigFromHttpForMixSuccess=false,
    lastPullActivityDataTime=0, --上一次调用活动voApi tick方法的时间,每隔10秒调用一次
    pauseSync=false, --暂停同步
    serverIp="", --服务器
    serverUserIp="", --用户存储的服务器IP
    switchServerTime=0, --切换服务器的次数
    nextDay=nil,--明日战力暴增
    isNd=0,--战力暴增开关
    ifAllianceShopOpen=0,--军团商店开关
    ifMilitaryOpen=0,--军事演习开关
    isPayOpen=1,--支付开关
    isPay1Open=0,--日本支付方式修改
    
    isAndroidPay=0, -- 俄罗斯Android支付方式

    dylb=0,--订阅礼包开关
    dylbSucess=0,--订阅礼包成功
    ifOnlinePackageOpen = 0, -- 在线礼包开关
    landFormOpen=0,--地形系统开关
    isUserEvaluate=0,--领没领过评价
    register = 0,-- 实名认证标识
    isEvaluateOnOff=0,--评价开关
    lastSendTime=0,--上一次发送聊天时间
    client_ip="127.0.0.1",--用户客户端ip
    platusername="", ---平台返回的玩家角色名称
    loginAccountType=0, --使用rayjoy账号系统时使用 0:facebook进入的  1:rayjoy账号进入的  2:游客账号进入的 3:google账号进入的
    allShowedSmallDialog=0, --当前所有显示在屏幕上的继承至smallDialog的对话框数量
    harmonyversion=0,--大陆活动审核抽奖活动开关
    harmoneyCfg={},
    harmoneyFuncCfg ={},--功能专用审核列表
    herorebirth=0,--活动分解将领功能开关

    -- vip新特权
    vipPrivilegeSwitch={
        -- vip 增加战斗经验
        vax=0,
        --配件合成概率提高
        vea=0,
        --创建军团不花金币
        vca=0,
        --装置车间增加可制造物品
        vap=0,
        -- 高级抽奖每日免费1次
        vfn=0,
        -- 仓库保护资源量*2 
        vps=0,
        -- 每日捐献次数上限+2
        vdn=0,
        --精英副本扫荡
        vec=0,
    },
    dailyvip=0,  --VIP每日礼包开关（新界面）
    monthlyCardOpen=0,    --军需卡功能开关
    monthlyCardBuyOpen=0, --军需卡购买开关

    firstAChatFlick=0,--第一次进入游戏，军团聊天闪光
    joinReward=-1,--是否领取首次加入军团奖励
    --主线任务开关
    mainTaskSwitch=0,
    heroSwitch=0,--英雄开关

    serverWarTeamSwitch=0,--军团跨服战开关
    isBackendPushOpen=0,    --后台推送功能的开关
    isPlatShopOpen=0,   --平台币直接购买商品的开关
    expeditionSwitch=0, --远征开关
    ecshop=0,   --配件兑换商店的开关
    richMineOpen=0, --富矿系统开关
    rpShop=0,   --军功商店
    rpShopOpen=0, --军功商店为了方便测试, 所以加一个控制军功商店开放的开关
    gflogUrl=nil,--玩家滚服统计地址
    kfzUrl=nil,--跨服战地址
    qq, -- 腾讯活动开关
    dailychoice=0,--答题开关
    boss=0,
    datiTime=0,--答题的时间
    drew1=0, -- 每日体力
    drew2=0,
    meirilingjiangTime,-- 每日领体力 服务器时间
    alien=0,  --异星科技开关
    vipshop=0, --vip新增特权礼包开关
    vipshop2=0,--vip特权商店(每日活动中)
    succinct=0, --精炼系统的开关

    autoUpgrade=0, -- 建筑自动升级的功能开关

    switchBoom = 0,  -- 总开关
    boomTroops = 0,  -- 繁荣度带兵量开关
    boomRes = 0, -- 繁荣度资源加成开关
    
    changepic = 0, -- 更改人物头像开关
    truepic = 0, -- 使用真实将领头像开关
    localWarSwitch=0, --区域战开关

    floater = 0,-- 漂浮物的开关

    isCheckCode=0,--验证码开关，1是开

    auth = 0,--实名认证开关
    
    chatLimit=0,--聊天限制等级
    ltkg=0,--聊天开关
    raid=0,--关卡扫荡开关

    fubenOneKeySwitch = 0, -- 军团副本一键领取

    nightSceneSwitch = 0, -- 夜景开关

    rechargeNewUI = 0,--充值界面新UI开关
    chatNewUI = 0,--新聊天开关

    elitePointSwitch = 0, -- 精英关卡的开关
    elitePointRaid = 0, -- 精英关卡扫荡的开关
    
    accessoryBind=0,    --配件绑定和突破的开关
    accessoryTech=0,    --配件科技开关

    lockEmail = 0,--邮件锁定功能

    ifChatTransOpen=0,       --聊天自动翻译开关
    isCheckVersion=0, --新： 是否是白名单用户 旧：（申请版号，判断是否为锁死的ID，0：不是，1：是）
    banhao = 0,-- 版号版本开关

    autonote = 0,--GM公告自动弹板

    allianceWar2Switch=0,--新军团战开关
    rewardcenter=0,--奖励中心开关，1是开
    oneKeyDonateSwitch = 0, -- 军团科技 一键捐献开关

    emailLimit = 0, -- 限制发送邮件等级

    banDialog=false, -- 登录会走两遍checkserverdate,防止弹板两次
    allianceNew = 0,--新军团UI

    oceanCenterSwitch = 0, -- 远洋中心建筑的开关

    baseSkinSwitch = 0, -- 基地皮肤开关
    baseSkinSwitch2 = 0, --基地皮肤开关(添加永久性皮肤，皮肤添加加成属性)

    accessoryEvolutionSwitch = 0, -- 配件突破开关

    dimensionalWarSwitch=0, --异元战场开关
    ma=0, -- 军事演习改版开关，此开关开，军事演习开关必开
    worldWarSwitch = 0, --世界争霸开关
    newGuid = 0,--新版新手引导(1 新版剧情  其他都是旧版剧情，不要模拟战斗了)
    newGuidUrl = nil,--新手引导管理类路径
    isNamed = nil, --玩家是否命名过

    superEquipSwitch= 0,--超级装备的开关
    sEMasterSwitch= 0,--超级装备大师的开关
    seRevertSwitch = 0,--装备分解开关

    gxh=0, -- 头像与称号开关

    alienTechOpenLv=0, -- 异星科技开放等级
    amap=0, --异星矿场
    alienShopSwitch = 0, -- 异星商店开关

    wl=0, -- 世界等级开关
    goldmine=0,-- 金矿系统开关
    minellvl=0,--矿点升级开关

    isRebelOpen=0,      --叛军开关

    he=0, -- 将领装备开关
    heroEquipOpenLv=nil,         --将领装备功能开放等级

    bs=0, -- 将领经验书一键使用开关

    allianceHelpSwitch=0,   --军团协助开关
    fs=0, -- vip免费升级加速
    allShowTipStrTb={}, -- 里面存得是飘字提示的内容

    heroTrial = 0,--名将试炼开关

    newMainUi=0, -- 新版UI 2016年11月


    googleTime=0,
    
    versionMigrate = 0,--版本迁移开关
    versionMigrateFlag = 0,--版本迁移奖励领取标志  =1待领取 =2已领取

    thirdPay=0,
    thirdPayLimit={},
    bindActive=0,--绑定类活动（根据玩家注册时间开启的活动）开关

    alienWeaponSwitch = 0, -- 异星武器开关

    speedUpPropSwitch = 0,--加速道具使用开关
    armor=0, --装甲矩阵开关

    newDailyTask=0, --2016年10月版新任务

    upBuyEnergyNum = 0,--开关(每次购买体力5点变为每次10点,对应价格也提升1倍)
    upperEnergyLimit = 0,--开关（升级指挥中心，提升玩家能量值上限）

    dnews=0, -- 每日捷报

    allianceFlagSwitch = 0, -- 军团旗帜开关
    powerGuide2017 = 0, -- 战斗引导2017版
    youhuaSwitch =0,--优化开关（世界地图繁荣度状态展示、出战时战力判断、世界地图玩法、商城批量购买）

    ea = 0, -- 远征扫荡

    publicNumber = 0,--3k/联运公众号引导开关
    pFreeGift = 0,--每日活动中的免费福利
    chatHttpEncrypt=0,--聊天Http加密方式
    fbboss=0, --军团boss副本开关

    getRNRegisterReward = 0,--是否已经领取实名认证的奖励
    getRNRegisterReward2 = 0,--新版是否已经领取实名认证的奖励（2018/1/22）
    rnRegisterAutoSwitch = 0,--登录时自动弹出实名认证面板（每天前三次）
    rnRegisterSwitch = 0,--实名认证开关
    killRaceSwitch = 0, -- 技巧战 夺海奇兵开关


    serverWarLocalSwitch=0, --群雄争霸开关
    ladderSwitch = 0, -- 天梯榜开关

    redGiftSwitch = 0,--馈赠红包开关
    accessoryMUpSwitch = 0,--配件一键强化开关

    accessory2017 = 0, -- 配件ui 2017版优化
    bindmail=0,--德国绑定邮箱奖励开关
    bindphone=0,--3k绑定手机开关
    storyOptimizeSwitch = 0,--关卡前期优化开关
    newGuidSwitch = 0,--新版新手引导(使用关卡优化时的新版ui)
    newGuidStorySwitch = 0,--新手引导剧情开关（1使用新剧情 2使用旧剧情）
    storyGuidSwitch = 0,--关卡前期优化之剧情对话开关

    allianceDomainSwitch = 0,--公海领地开关

    isCheckCode2=0,--反外挂验证开关，1是开 0是关

    reportOptimizeSwitch = 0,--战报改造开关

    allianceDomainWar = 0,-- 公海领地二期开关（领地争夺战）
    baseAttackFly = 0, -- 基地打飞

    alienStoneSwitch = 0, -- 异星宝石系统
    movgaGM=0,--德国在线客服

    cfgstrongversion = 0, -- 当前客户端能升级到的最新版本
    strongversion = 0, -- 玩家是否已经领取更新客户端的奖励,如果和cfgstrongversion相同说明已经领取.
    versionreward = {}, -- 客户端升级奖励
    versioncount = 0, -- 每天弹板次限制
    versionlevel = 0, -- 弹板等级限制
    gameversion = 0, --客户端版本更新引导

    alienTechResetSwitch = 0,--异星科技重置开关
    nbSkillOpen=0,      --NB技能系统的开关
    officialWeb=0,  --显示官网按钮开关
    shenheRate=0, -- 掉率弹板开关
    mergedShopSwitch=0,--商店整合开关

    reNameSwitch = 0,--改名开关

    repairShipDis = 0,--战舰修理打折开关
    plane=0, -- 大飞机
    plane2=0,--战机过载

    playnum=0, -- 潜艇大战今日玩的次数
    fleetgo=0,--潜艇大战开关
    -- isPlayingFleetGo = 0,
    funmerge=0,--功能整合开关
    checkfunmerge=false,
    -- isPlayingFleetGo = 0,

    worldBossReserve = 0, -- 世界boss预订自动攻击
    awExploreRaid = 0, -- 异星武器海域探索扫荡

    redAcc=0, --橙色配件是否能突破到5阶红色配件开关
    checkfunmerge=false,
    tenderSwitch = 0, -- 超时空补给舰

    joinOrQuitAllianceInWar = 0,--当此服务器中正在进行跨服战（军团跨服战、怒海争锋）时，无论跨服战进行到任何状态，均不允许玩家退出或加入新的军团
    worldCupSwitch = 0,--周年庆ui开关
    worldCupVersion = 0,--周年ui版本号

    herofeat=0, --将领授勋开关
    herofeat2=0, --将领二次授勋开关

    warStatueSwitch=0, --战争塑像系统开关
    avt=0, --成就系统开关
    chatLoginFlag = false, -- 是否已经登录聊天服务器

    armorShop = 0, -- 海兵方阵商店开关

    littleHelperSwitch = 0,--新版小助手开关
    gameStrategy = 0,--新版小助手中的游戏攻略开关

    bestMixerSwitch = 0, -- 极品融合器开关

    yearNewMusicSwitch = 0, -- 周年庆新音乐
    medalSwitch = 0,--指挥官勋章开关
    medalSwitch2 = 0,--指挥官勋章显示红色徽章图鉴开关

    alienArmsSwitch = 0, -- 异星战略开关
    alienTowerSwitch = 0, -- 异能塔开关
    alienTowerHighSwitch = 0,--异能塔开放60级
    tacticalSwitch = 0,--战术组件开关
    championshipWarSwitch=0, --军团锦标赛系统开关
    championshipShopNew = 0,--军团锦标赛商店整合开关

    redEquipSwitch = 0, -- 红色装备开关
    seTechTreeSwitch = 0, -- 超级装备科技树开关

    unionDrillSwitch = 0, -- 联合军演开关

    emailRewardOneKey = 0, -- 邮件奖励一键领取

    miniGame = 0, -- 机电维修
    playIntegrateSwitch = 0,--玩法整合开关  

    boatRaceSwitch = 0, -- 大洋牛仔开关
    boatSkinSwitch = 0, -- 战舰涂装开光
    AITroopsSwitch = 0, -- AI部队开关
    towerDefence=0,--塔防开关

    chapterTask = 0,--剧情任务
    hglx=0,--海怪来袭

    sqhxBuff={},--神奇海星buff{buffid, 剩余时间}
    allBuff={},--多个buff集合，可以同时多个buff生效
    ministerBuff={},--内政官buff
    minister=0,--内政官开关
    warDirectorSwitch = 0, -- 战争指挥部开关
    recruit=0,--军团分享
    isShowRecruit=false,--是否显示了提示框
    recruitData={},
    adjSwitch = 0, -- 将领副官开关
    tdGuide=0,
    sxrpg=0,
    sxrpgopen=false,
    mergenew=0,
    pauseTips=false, --暂停tip提示
    weChatPublicSwitch = 0, -- 微信公众号 每日活动
    tenderSwitch2 = 0, -- 补给舰 时空合成器
    dailyTask3OpenTime = -1, -- 日常任务第三版

    eliteShipSwitch = 0, -- 精英战舰开关
    dybjj=0, --新版月卡（大洋补给站）

    tjlb = 0, --团结礼包[2021/07/12 by wangdongqi]
    supplyShop=0, -- 火线补给

    alienMonsterSwitch = 0, -- 异星怪兽
    fireLandSwitch = 0, -- 火焰岛
    armyGatherSwitch = 0, -- 军团集结
    domainTechSwitch = 0, -- 海域科技
    domainTechBuff = {}, -- 海域科技buff
    chatNewUI2=0, --新版聊天UI第二版
    canChat=0,--是否禁言
    armyUniformSwitch = 0, -- 军装系统
    firstTd=0,
    closeNewPanelSwitch = 0, -- 不显示新面板底图
    platWarMemorySwitch = 0, -- 跨平台个人战纪念碑
    gpsjSwitch = 0, -- 狗牌收集
    defenceEnemy = 0, -- 抵抗叛军

    verifyCoolingEndTs = 0, -- 验证冷却时间
	reactorSwitch = 0, -- 配件反应堆开关
    gerEventLogTb={}, --德国打点事件的数据
    newChatTranslate = 0, -- 新版聊天翻译库（技术部提供）
    componentMaxStarSwitch = 0, -- 战术组件升六星的开关
    worldBuff={}, -- 女神像 世界buff
    personalServerWar = 0, -- 个人跨服战开关
    boatSkinMaxLvSwitch = 0, -- 涂装改造50级上限的开关
    ft=0, --新号第一次造船免费加速

    timeOutList = {},

    isNewPay=0, --2022年10月5号汇率调整开关
    isNewPay2=0, --2023年2月7号汇率调整开关
    ulimit={0,0},
}
function base:init()
          if CCUserDefault:sharedUserDefault():getStringForKey("tank_gunfulog")~="" then
                self.gflogUrl=CCUserDefault:sharedUserDefault():getStringForKey("tank_gunfulog")
          end
          
          if CCUserDefault:sharedUserDefault():getStringForKey("tank_kfz_url")~="" then
                self.kfzUrl=CCUserDefault:sharedUserDefault():getStringForKey("tank_kfz_url")
          end
          
          if self.kfzUrl==nil then
              if platCfg.platServerWarUrl~=nil then
                    self.kfzUrl=platCfg.platServerWarUrl[G_curPlatName()]
              end
          end

          setmetatable(self.commonDialogOpened_WeakTb,{__mode="kv"})  
          local function tmptick()
               return self:tick()
          end
         self.tickID=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmptick,1, false)

         if G_isSendAchievementToGoogleNew() and G_isLoginGoole=="1" then
            require "luascript/script/game/newguid/achievements"
            achievements:clearAll()
        end
         
end

function base:fastTickInit()

             local function tmpFastTick(dt)
                return self:fastTick(dt)
             end
         self.fastTickID=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tmpFastTick,0, false)
end

function base:setServerTime(t) --设置服务器时间
    self.serverTime=t
end

function base:addTipsQueue(dialog)
    if #self.tipsQueue>3 then  --防止提示过多
         local index=1
         for k,v in pairs(self.tipsQueue) do
              if index>1 then
                   self.tipsQueue[k]=nil
              end
              index=index+1
         end
    end
    table.insert(self.tipsQueue,dialog)
end

function base:playNextTip()
    self.showNextTip=true
end
--不出现loading动画的遮挡
function base:setWait()
    self.lastSetWaitTime=G_getCurDeviceMillTime()
    self.setWaitTime=G_getCurDeviceMillTime()
    if self.waitLayer~=nil then
        do
            return
        end
        --self.waitLayer:removeFromParentAndCleanup(true)
        --self.waitLayer=nil
    end
    
    self.waitLayer=CCLayer:create()
    self.waitLayer:setTouchEnabled(true)
    self.waitLayer:setBSwallowsTouches(true)
    self.waitLayer:setTouchPriority(-999)
    self.waitLayer:setContentSize(G_VisibleSize)
    self.waitParent=CCDirector:sharedDirector():getRunningScene()
    CCDirector:sharedDirector():getRunningScene():addChild(self.waitLayer)
end

--网络loading动画的遮挡
function base:setNetWait()
    if self.netWaitLayer~=nil then
        do return end
    end
   if G_loadingIsShowing~=nil and G_loadingIsShowing==true then
        do return end
    else
        G_loadingIsShowing = true
    end
    local function tmpFunc()
    
    end
    
    self.netWaitLayer=LuaCCSprite:createWithSpriteFrameName("BlackAlphaBg.png",tmpFunc)
    self.netWaitLayer:setOpacity(170)
    self.netWaitLayer:setAnchorPoint(ccp(0.5,0.5))
    self.netWaitLayer:setPosition(ccp(G_VisibleSize.width/2,G_VisibleSize.height/2))
    self.netWaitLayer:setScale(50)
    self.netWaitLayer:setTouchPriority(-128)

    -- loading背景光圈
    local loadingBgSp
--[[
    if base.worldCupSwitch == 1 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupImages.plist")
        loadingBgSp = CCSprite:createWithSpriteFrameName("worldCup_loading2.png")
    end
--]]
    if loadingBgSp == nil then
        loadingBgSp = CCSprite:createWithSpriteFrameName("loading_circle.png")
    end

    loadingBgSp:setAnchorPoint(ccp(0.5,0.5))
    loadingBgSp:setScale(1/50)
    loadingBgSp:setPosition(ccp(self.netWaitLayer:getContentSize().width/2,self.netWaitLayer:getContentSize().height/2))
    self.netWaitLayer:addChild(loadingBgSp)
    -- 光圈一直转
    local rotate = CCRotateBy:create(0.5,90)
    local rotateForever = CCRepeatForever:create(rotate)
    loadingBgSp:runAction(rotateForever)

    local metalSp
    local repeatForever
    local pzFrameName="loading1.png" --loading动画
--[[
    if base.worldCupSwitch == 1 then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupImages.plist")
        metalSp=CCSprite:createWithSpriteFrameName("worldCup_loading1.png")
        local rotate = CCRotateBy:create(0.5,-90)
        repeatForever = CCRepeatForever:create(rotate)
    end
--]]
    if metalSp == nil then
        metalSp=CCSprite:createWithSpriteFrameName(pzFrameName)
        local pzArr=CCArray:create()
        for kk=1,16 do
            local nameStr="loading"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                pzArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        repeatForever=CCRepeatForever:create(animate)
    end
    metalSp:setAnchorPoint(ccp(0.5,0.5))
    metalSp:setScale(1/75)
    metalSp:setPosition(ccp(self.netWaitLayer:getContentSize().width/2,self.netWaitLayer:getContentSize().height/2))
    self.netWaitLayer:addChild(metalSp)
    metalSp:runAction(repeatForever)
    self.waitParent=CCDirector:sharedDirector():getRunningScene()
    CCDirector:sharedDirector():getRunningScene():addChild(self.netWaitLayer,111)
end

function base:cancleWait()
    self.lastSetWaitTime=0
    if self.waitLayer~=nil then
        local temLayer= tolua.cast(self.waitLayer,"CCLayer")
        if temLayer~=nil and temLayer.removeFromParentAndCleanup then
            local curScene=CCDirector:sharedDirector():getRunningScene()
            if(self.waitParent~=curScene)then
                self.waitLayer=nil
                do return end
            end
            temLayer:removeFromParentAndCleanup(true)
            temLayer=nil
        end

        self.waitLayer=nil
    end
    self:cancleNetWait()
end

function base:cancleNetWait()
    if self.netWaitLayer~=nil and self.netWaitLayer.removeFromParentAndCleanup then
        local curScene=CCDirector:sharedDirector():getRunningScene()
        if(self.waitParent~=curScene)then
            self.netWaitLayer=nil
            G_loadingIsShowing = false
            do return end
        end
        self.netWaitLayer=tolua.cast(self.netWaitLayer,"CCNode")
        if self.netWaitLayer~=nil then
            self.netWaitLayer:removeFromParentAndCleanup(true)
        end
        self.netWaitLayer=nil
        G_loadingIsShowing = false
    end
   --[[ if self.netWaitLayer~=nil then
        self.netWaitLayer=tolua.cast(self.netWaitLayer,"CCNode")
        if self.netWaitLayer~=nil then
            self.netWaitLayer:removeFromParentAndCleanup(true)
        end
        self.netWaitLayer=nil
        -- 恢复标记，可以添加loading界面
        G_loadingIsShowing = false
    end
    --]]
end

function base:addNeedRefresh(dialog)
    table.insert(self.allNeedRefreshDialogs,dialog)
end

function base:removeFromNeedRefresh(dialog)
    for k,v in pairs(self.allNeedRefreshDialogs) do
         if v==dialog then
             self.allNeedRefreshDialogs[k]=nil
         end
    end
end

function base:initNote()
    local nodeSp=CCNode:create()
    local sy=G_SH-180
    local msgBkg=G_addScale9Sp(nodeSp, ccp(35, sy), "chat_bkg8.png", CCRect(160, 40, 1, 1), CCSizeMake(G_SW-60, 40), {anchorCcp=ccp(0,0.5)} )
    G_addSp(msgBkg, ccp(0,G_getH(msgBkg)*0.5), "chat_btn4.png" , {anchorCcp=ccp(0,0.5), childNum=99, scale=0.8})
    self.noteLb=G_addWrapLb(msgBkg, ccp(50, G_getH(msgBkg)*0.5), "", G_getLS(22,18), G_getW(msgBkg)-36, {anchorCcp=ccp(0,0.5)})
    sceneGame:addChild(nodeSp, 999)

    nodeSp:setPosition(ccp(9999,0))
    self.noteSp=nodeSp

    local function addNoteFun(e, noteData)
        local objTb={}
        objTb.t2=5
        objTb.t=0
        objTb.noteStr=noteData.name..":"..noteData.str
        if self.noteTb==nil then
            self.noteTb={}
        end
        table.insert(self.noteTb, objTb)
    end
    eventDispatcher:addEventListener("public.chat.addNote",addNoteFun)
end

function base:checkNodeFun()
    if self.noteSp==nil then
        self:initNote()
    end
    if self.noteTb and self.noteTb[1] and self.noteSp then
        self.noteSp:setPosition(ccp(0,0))
        self.noteLb:setString(self.noteTb[1].noteStr)
        self.noteTb[1].t=self.noteTb[1].t+1
        if self.noteTb[1].t>self.noteTb[1].t2 then
            if #self.noteTb==1 and self.noteTb[1].t<60 then

            else
                table.remove(self.noteTb, 1, 1)
                self:checkNodeFun()
            end
        end
    else
        if self.noteSp then
            self.noteSp:setPosition(ccp(9999,0))
        end
    end
end

function base:fastTick(dt) --按帧tick,快速tick
    -- if( self.isPlayingFleetGo==1 )then
    --     for k,v in pairs(self.allNeedRefreshDialogs) do
    --         if v and v.fastTick then
    --             v:fastTick(dt)
    --         end
    --     end
    --     return
    -- end

    if self.lastSetWaitTime~=0 then
         if (G_getCurDeviceMillTime()-self.lastSetWaitTime)>=1000 then --大于一秒后显示loading动画

            self:setNetWait()
         end
         
         if (G_getCurDeviceMillTime()-self.lastSetWaitTime)>=10000 then --大于10秒后,取消全部遮挡
             G_cancleLoginLoading()
             base:cancleWait()
             base:cancleNetWait()
         end
    end

    if loginScene.loginSuccess==true then
        worldScene:tick()
        battleScene:fastTick()
        portScene:fastTick()
        if BossBattleSceneNew then
          BossBattleSceneNew:fastTick()
        end
        --BossBattleScene:fastTick()
        --boatBattleScene:fastTick()
        if allianceBossBattleScene then
            allianceBossBattleScene:fastTick()
        end
        if battleScene4th then
          battleScene4th:fastTick()
        end
    end
    for k,v in pairs(self.allNeedRefreshDialogs) do
        if v and v.fastTick then
            v:fastTick(dt)
        end
    end
end

function base:reSetSendPayParms()
    self.lastSendPayTime=0
    self.sendPayTimes=5
    G_setPayment("")
    G_setPaymentUid("")

end

function base:tick() --游戏tick入口,每秒tick

    base:checkNodeFun()
    -- if( self.isPlayingFleetGo==1 )then
    --     for k,v in pairs(self.allNeedRefreshDialogs) do
    --         v:tick()
    --     end
    --     return
    -- end

 self.googleTime=self.googleTime+1
 if self.googleTime>=5 and G_isSendAchievementToGoogleNew() and G_isLoginGoole=="1" then
    require "luascript/script/game/newguid/achievements"
    achievements:judgeAchievements()
    self.googleTime=0
 end
  self.datiTime=self.datiTime+1
   self.meirilingjiangTime = self.meirilingjiangTime+1
  if playerVo.energycd>0 then
      playerVo.energycd=playerVo.energycd-1
  end

  if playerVoApi.isPlayerLevelUpgrade~=nil then
       if playerVoApi:isPlayerLevelUpgrade()==true then
            -- mainUI:playerLevelUpgrade()
            mainUI:playerLevelUpgradeNew()
            accessoryVoApi:updateUnUsedAccessoryNum2()--刷新可穿戴配件提示信息
            local tmpTb={}
            tmpTb["action"]="playerLevelUpgrade"
            tmpTb["parms"]={}
            tmpTb["parms"]["zoneid"]=tonumber(base.curZoneID)
            tmpTb["parms"]["level"]=playerVoApi:getPlayerLevel()
            local cjson=G_Json.encode(tmpTb)
            G_accessCPlusFunction(cjson)

            -- 同步精英关卡数据 发送请求给后台
            if elitePointVoApi and elitePointVoApi:getElitePointSwitch()==true then
                elitePointVoApi:refreshEliteData()
            end
            if G_isSendAchievementToGoogleNew() and G_isLoginGoole=="1" then
                G_googleSendLeaderboard(playerVoApi:getPlayerLevel())
            end

            G_sendGerEvent("e1003")
            chapterTaskVoApi:addTaskProgressByType("jq38")
       end
  end

    -- 角色等级提升
    if playerVoApi and playerVoApi.playerLastLevel and playerVoApi.playerLastLevel~=0 and playerVoApi:getPlayerLevel()~=0 and playerVoApi:getPlayerLevel()>playerVoApi.playerLastLevel and (battleScene==nil or battleScene.isBattleing==false) and (newGuidMgr==nil or newGuidMgr:isNewGuiding()==false) and (otherGuideMgr==nil or otherGuideMgr.isGuiding==false) then
        local lastLevel=playerVoApi.playerLastLevel
        playerVoApi:setPlayerLastLevel(playerVoApi:getUid(),playerVoApi:getPlayerLevel())
        -- eventDispatcher:dispatchEvent("player.data.lvlup",lastLevel)
        playerVoApi:onPlayerLvChanged(lastLevel) --玩家等级发生变化的回调
    elseif playerVoApi and playerVoApi.playerLastLevel and playerVoApi.playerLastLevel~=0 and playerVoApi:getPlayerLevel()~=0 and playerVoApi:getPlayerLevel()>playerVoApi.playerLastLevel and (battleScene==nil or battleScene.isBattleing==false) then
        local lastLevel=playerVoApi.playerLastLevel
        playerVoApi:setPlayerLastLevel(playerVoApi:getUid(),playerVoApi:getPlayerLevel())

    end

    if playerVoApi:getPlayerIsATag()==2 then
        --关面板
        if SizeOfTable(G_AllianceDialogTb)>0 then
            for k,v in pairs(G_AllianceDialogTb) do
                if v~=nil and v.close~=nil then
                    v:close()
                end
            end
        end
        allianceVoApi:clear()--清空自己军团信息和列表信息
        allianceMemberVoApi:clear()--清空成员列表
        allianceApplicantVoApi:clear()--清空
        playerVoApi:clearAllianceData()
    end
  
  if playerVoApi:getProtectEndTime()>base.serverTime then
    -- 30m,15m,10m,5m,3m,1m
    local waitTs = playerVoApi:getProtectEndTime() - base.serverTime
    if  waitTs == 1800 or waitTs == 900 or waitTs == 600 or waitTs == 300 or waitTs == 180 or waitTs == 60 then
        if  playerVoApi.lastShowProtectTs == nil or base.serverTime -  playerVoApi.lastShowProtectTs > 60 then
            chatVoApi:addNews(getlocal("protectedWillOver_notice",{GetTimeStr(waitTs)}))
            -- playerVoApi:setLastShowProtectTs()
            playerVoApi.lastShowProtectTs = base.serverTime
        end
    end
  end
  G_sendPayment()
  --[[
  if G_getPayment()~="" and playerVoApi:getUid()~=nil and tonumber(G_getPaymentUid())==playerVoApi:getUid() then
    if self.lastSendPayTime==0 then
        self.lastSendPayTime=self.serverTime
    end

    if self.serverTime-self.lastSendPayTime>=25 and self.sendPayTimes>0 then

        self.lastSendPayTime=self.serverTime;
        self.sendPayTimes=self.sendPayTimes-1;
        local function callback(fn,data)
            local success=base:checkServerData(data)
            if success==true then
            end
        end
        G_sendPayment()
        --socketHelper:userPayment(G_getPayment(),1,callback)
     end
  end
  ]]
  
  if self.lastOnlineTime==0 or (base.serverTime-self.lastOnlineTime)>60 then
          if self.lastOnlineTime>0 then
            statisticsHelper:onlineStatistics()
          end
          self.lastOnlineTime=base.serverTime
          if self.lastOnlineTime==0 then
             self.lastOnlineTime=1
          end
          local userRegdate=playerVoApi:getRegdate()
          local today0clock=G_getWeeTs(userRegdate)
          local nowDay=math.floor((base.serverTime-today0clock)/(60*60*24))
          statisticsHelper:online(nowDay)

          local dataKey=G_local_update_lastetime..tostring(playerVoApi:getUid())..tostring(base.curZoneID)
          CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(base.serverTime))
          CCUserDefault:sharedUserDefault():flush()
  end



    if base.needLoginChatServer==true  then
        if playerVoApi:getUid()~=nil then
            socketHelper:chatServerLogin(base.curUid,base.access_token,base.logints)
            base.needLoginChatServer=false
            base.chatLoginFlag = true
        end
    end


    if self.lastAutoSyncTime==0 then
        self.lastAutoSyncTime=self.serverTime
    end
    
    base.curIndex=base.curIndex+1
    if base.pauseSync==false and battleScene.isBattleing==false and (self.serverTime-self.lastAutoSyncTime)>=60 and (self.serverTime-base.lastSyncTime)>=60 then
        self.lastAutoSyncTime=self.serverTime
        local function userSyncCallBack(fn,data)
            local ret,sData = self:checkServerData(data)
            if ret==true then
                if sData.data and sData.data.adw then
                    -- 海域战争地图状态列表
                    if sData.data.adw.statusList then
                        allianceDomainVoApi:initBuildStatusOfWar(sData.data.statusList)
                    end
                end
                -- 同步之后，检测海域战争数据
                allianceDomainVoApi:checkDataAfterSync()
            end
        end
        if newGuidMgr:isNewGuiding()==false then
            -- 海域战争战斗期，需要同步数据
            local isDomainWarFlag = nil
            if allianceDomainVoApi:getDomainWarStatus()==2 then
                isDomainWarFlag = 1
            end
            socketHelper:userSync(userSyncCallBack,isDomainWarFlag)
        end
    end

    --[[
    if battleScene.isBattleing==false and (self.serverTime-self.lastEventTime)>=300000 then
        self.lastEventTime=self.serverTime
        local function userEventCallBack(fn,data)
            local success,retTb=self:checkServerData(data,false)
            if success==true and retTb.data~=nil and retTb.data.event~=nil then
                local eventData=retTb.data.event
                if eventData.m~=nil then
                    local etype=eventData.m
                    if etype~=3 then
                        G_updateEmailList(etype)
                    end
                end
                if eventData.f==1 then
                    G_SyncData()
                end
            end
        end
        if newGuidMgr:isNewGuiding()==false then
            socketHelper:userEvent(userEventCallBack)
        end
    end
    ]]
    base.serverTime=self.localServerTime+math.floor((G_getCurDeviceMillTime()-self.timeCheckDate)/1000)
    playerVoApi:addOnlineTimeAfterTick()

    --临时去掉
    --[[
    if self.lastServerTime>0 then
          if base.serverTime<self.lastServerTime then
                base.serverTime=self.lastServerTime
          end
    end

    self.lastServerTime=base.serverTime--]]


    if base.lastRecordResourceTime==0 then
        base.lastRecordResourceTime=base.serverTime
    end

    if base.curIndex%1==0 then
        mainUI:tick2()
        if mainUI:isVisible()==true then
            mainUI:tick();--刷新mainUI
        end
    end

    if mainLandScene~=nil and mainLandScene.isShowed==true then
        mainLandScene:tick() --刷新地块
    end
    portScene:tick() --刷新port场景地块

    if G_phasedGuideOnOff() then
        if playerVoApi:getPlayerLevel()<=20 then
            touchScene:tick()
        end
    end


    if base.curIndex%10==0 then --10秒指挥中心升级一级（测试专用）
        --buildingVoApi:getBuildingVoByBtype(7)[1].level=buildingVoApi:getBuildingVoByBtype(7)[1].level+1
        --buildingVoApi:getBuildingVoByBtype(8)[1].level=buildingVoApi:getBuildingVoByBtype(8)[1].level+1
    end
    

    if worldBaseVoApi and worldBaseVoApi.tick then
        worldBaseVoApi:tick()
    end
     buildingSlotVoApi:tick() --刷新建筑队列
     technologySlotVoApi:tick() --刷新科技队列
     workShopSlotVoApi:tick() --刷新道具生产队列
     tankSlotVoApi:tick() --坦克生产队列
     tankUpgradeSlotVoApi:tick() --坦克改装队列
     useItemSlotVoApi:tick() --使用增益道具队列
     attackTankSoltVoApi:tick() --出战坦克队列
     alienMinesVoApi:tick() -- 异星矿场零点刷新
     if self.alien==1 and alienTechVoApi and alienTechVoApi.tick then
         alienTechVoApi:tick()
     end
     if arenaVoApi~=nil then --刷新竞技场cdtime 
        arenaVoApi:tick()
     end
    if base.curIndex%1==0 then --1秒建筑刷新一次
        buildings:tick()
    end
    for k,v in pairs(self.allNeedRefreshDialogs) do
        v:tick()
    end
    if self.showNextTip==true then
         
         if #self.tipsQueue>0 then
              self.showNextTip=false
              for k,v in pairs(self.tipsQueue) do
                    v:showTips()
                    self.tipsQueue[k]=nil
                    do
                         break
                    end
              end
         end
    end
    
    --[[
    if (base.serverTime-base.lastRecordResourceTime)>=60 then --计算资源产量
         local ptime=math.floor((base.serverTime-base.lastRecordResourceTime)/60) --取整，60秒一个生产周期
         
         base.lastRecordResourceTime=base.lastRecordResourceTime+ptime*60
         

         playerVoApi:produceResource(ptime)
    end
    ]]
    --计算能量恢复
    --世界地图刷新
    --worldScene:tick()
    global:tick()
    battleScene:showZWTick()
    socketHelper:slowTick()
    if worldScene.clayer~=nil then
        worldScene:worldBaseTick()
    end
    --[[
    --主基地升级feed
    if battleScene.isBattleing==false and self.isShowFeedDialog==true then
        self.isShowFeedDialog=false
        smallDialog:showUpgradeFeedDialog("PanelPopup.png",CCSizeMake(500,380),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),true,7)
    end
    ]]
    if self.releaseLoadingImg==true then
        self.releaseLoadingImg=false
        CCTextureCache:sharedTextureCache():removeTextureForKey("scene/lodingxin.jpg")
        --CCTextureCache:sharedTextureCache():dumpCachedTextureInfo()
    end
    if base.lastPullActivityDataTime==0 then
         base.lastPullActivityDataTime=base.serverTime
    end
    if (base.serverTime-base.lastPullActivityDataTime)>=10 then
      base.lastPullActivityDataTime=base.serverTime
      activityVoApi:tick() 
    end
    
    local vo =activityVoApi:getActivityVo("onlineReward")
    if vo and activityVoApi:isStart(vo)==true then
        acOnlineRewardVoApi:addOnlineTimeAfterTick()
    end

    if allianceFubenScene then
        allianceFubenScene:tick() --军团副本更新
    end

    if serverWarPersonalVoApi and serverWarPersonalVoApi.tick then
        serverWarPersonalVoApi:tick()
    end

    if base.serverWarTeamSwitch==1 and serverWarTeamVoApi and serverWarTeamVoApi.tick then
        serverWarTeamVoApi:tick()
    end
    
    if base.boss == 1 and BossBattleVoApi and BossBattleVoApi.tick then
        BossBattleVoApi:tick()
    end

    if newGuidMgr:isNewGuiding() == true then
      newGuidMgr:tick()
    end
    guidMgrForTip:tick()

    local vo =activityVoApi:getActivityVo("double11")
    if vo and activityVoApi:isStart(vo)==true and acDouble11VoApi:getStEdTime( ) ~= nil then
        local isInTime,curTimeHour,curTimeMin,isFirstChat = acDouble11VoApi:isInTime( )
        if acDouble11VoApi:isLastTim( ) ==false and (isInTime or isFirstChat ) then
            if tonumber(curTimeMin)> 54 and acDouble11VoApi:getChatSillValue( ) == 0 then
                acDouble11VoApi:setChatSillValue(1)
                local otherData,shopIdx2 = acDouble11VoApi:returWhiPanicShop(true)
                local paramTab={}
                paramTab.functionStr="double11"
                paramTab.addStr="goTo_see_see"
                local params={subType=4,contentType=3,message={key="double11_willSell_chatSystemMessage",param={getlocal("activity_double11_shopName_"..shopIdx2),60-curTimeMin}},ts=base.serverTime,paramTab=paramTab}
                chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
            elseif tonumber(curTimeMin)< 54 and acDouble11VoApi:getChatSillValue( ) == 1 then
                acDouble11VoApi:setChatSillValue(0)
                local otherData,shopIdx = acDouble11VoApi:returWhiPanicShop()
                local paramTab={}
                paramTab.functionStr="double11"
                paramTab.addStr="goTo_see_see"
                local params={subType=4,contentType=3,message={key="double11_SellNow_chatSystemMessage",param={getlocal("activity_double11_shopName_"..shopIdx)}},ts=base.serverTime,paramTab=paramTab}
                chatVoApi:addChat(1,0,"",0,"",params,base.serverTime)
            end
        end
    end

    -- 繁荣度开关
    if self.switchBoom==1 then
        -- 1分钟计算一次繁荣度
        if base.serverTime-boomVoApi:getUpdateTime()>=boomCfg.timeInterval then
            print("base 1分钟计算一次繁荣度数据")
            if boomVoApi then
                boomVoApi:updateBoomInfo(true)
            end
        end
    end
    if self.floater == 1 and floaterApi.init == true then
        floaterApi:tick()
    end

    if self.rewardcenter==1 then
        if rewardCenterVoApi and rewardCenterVoApi.rtime==base.serverTime then
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
            end
            socketHelper:getRewardCenterList(1,rewardCenterVoApi:getMaxNum(),callback)
        end
    end
    if base.isNamed and  base.isNamed==0 and playerVoApi:getPlayerLevel() >=5 and base.allShowedCommonDialog==0 and SizeOfTable(G_SmallDialogDialogTb)==0 then
        mainUI:showCreateNewRole()
    end 
    if self.worldWarSwitch==1 and worldWarVoApi and worldWarVoApi.tick then
        worldWarVoApi:tick()
    end

    if base.wl==1 and base.goldmine==1 then
       goldMineVoApi:checkUpdateDailyGems()
    end

    if self.superEquipSwitch==1 then
        if superEquipVoApi and superEquipVoApi:getRefreshTime() then
            if superEquipVoApi:getRefreshTime()==base.serverTime then
                local function callback(fn,data)
                    local ret,sData=base:checkServerData(data)
                end
                socketHelper:refreshGemsMail(callback)
            end
        end
    end

    -- 军团协助
    if base.allianceHelpSwitch==1 and allianceHelpVoApi and allianceHelpVoApi.tick then
        allianceHelpVoApi:tick()
    end

    -- 飘字提示
    if self.allShowTipStrTb and SizeOfTable(self.allShowTipStrTb)>0 then
        if type(self.allShowTipStrTb[1]) == "table" then
            if self.allShowTipStrTb[1][2] > 0 then
                self.allShowTipStrTb[1][2] =  self.allShowTipStrTb[1][2] - 1
            elseif self.allShowTipStrTb[1][1] then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),self.allShowTipStrTb[1][1],30,nil,false)
                table.remove(self.allShowTipStrTb,1)
            end
        elseif self.allShowTipStrTb[1] then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),self.allShowTipStrTb[1],30,nil,false)
            table.remove(self.allShowTipStrTb,1)
        end
    end

    G_checkAsynHttpTb()

    -- 建筑头顶提示图标
    if buildingCueMgr and buildingCueMgr.tick then
        buildingCueMgr:tick()
    end

    -- 附近的人
    if nearSearchVoApi and nearSearchVoApi.tick then
        nearSearchVoApi:tick()
    end

    --军团副本刷新
    if allianceFubenVoApi and allianceFubenVoApi.tick then
        allianceFubenVoApi:tick()
    end

    if killRaceVoApi and killRaceVoApi.tick then
        killRaceVoApi:tick()
    end
    
    if alienWeaponExploreVoApi and alienWeaponExploreVoApi.tick then
        alienWeaponExploreVoApi:tick()
    end

    if base.allianceDomainSwitch ==  1 then
        allianceDomainVoApi:tick()
    end

    if oceanExpeditionVoApi and oceanExpeditionVoApi.tick then
        oceanExpeditionVoApi:tick()
    end

    if armyGatherVoApi and armyGatherVoApi:checkOpen()==true then
        armyGatherVoApi:tick()
    end

    if invaderVoApi and invaderVoApi.tick and invaderVoApi:isOpen() > 0 then
        invaderVoApi:tick()
    end
    if signTotalVoApi and signTotalVoApi.tick then
        signTotalVoApi:tick()
    end

    if supplyShopVoApi and supplyShopVoApi.tick and supplyShopVoApi:checkSwitchOpen() then
        supplyShopVoApi:tick()
    end

    if allianceGiftVoApi and allianceGiftVoApi.tick then
        allianceGiftVoApi:tick()
    end

    -- 战机革新研究队列刷新
    if planeZjgxVoApi and planeZjgxVoApi:isSkillTreeSystemOpen()==true and planeZjgxVoApi.tick then
        planeZjgxVoApi:tick()
    end

    if G_checkShow3kModeBtn() == true then
        G_formatChatMsgTick_ohos()
    end
end

function base:formatPlayerData(data)
      local sData=data
      
      if sData.access_token~=nil then
          self.access_token=sData.access_token
      end
      
      if sData.logints~=nil then
          self.logints=sData.logints
      end

      --设置最大等级相关配置
      if sData.data.lv~=nil then
        local lvTb = sData.data.lv
        for k,v in pairs(lvTb) do
          print("aa=",k,v)
        end
        for k,v in pairs(playerVoApi.maxLevelKeyTb) do
               playerVoApi:setMaxLvByKey(lvTb[k],v)
        end 
        for k,v in pairs(playerVoApi.maxLevelTb) do
          print("maxLevelTb=",k,v)
        end
      end

   

      --更新服务器时间
      if sData.ts~=nil then
         self.datiTime=sData.ts
         if math.abs(base.serverTime-sData.ts)>=2 or base.serverTime>sData.ts then
             self.timeCheckDate=G_getCurDeviceMillTime()
             self.localServerTime=sData.ts
             base.serverTime=sData.ts
         end
         self.meirilingjiangTime = sData.ts
      end
      
      if sData.timezone~=nil then
         base.curTimeZone=tonumber(sData.timezone)
         print("时区是什么",base.curTimeZone)
      end
      
      if sData.data==nil then
         do
             return
         end
      end
      --[[
      if sData.data.userinfo_ext~=nil and sData.data.userinfo_ext.daily_honors~=nil then
        local userInfoDaily_honors=sData.data.userinfo_ext.daily_honors
        self.userInfoDaily_honors=userInfoDaily_honors
      end
      ]]

      --版号值：1：锁死UID 0：普通玩家  版号特殊处理
      if sData.data~=nil and sData.data.isBH ~= nil  then
        self.isCheckVersion=sData.data.isBH
      end

      local meirilingjiang = sData.data.dailyenergy
      if meirilingjiang then
        -- self.meirilingjiangNoon = meirilingjiang.r[1]
        -- self.meirilingjiangNight = meirilingjiang.r[2]

        receiverewardVoApi:setFlag(1, meirilingjiang.r[1])
        receiverewardVoApi:setFlag(2, meirilingjiang.r[2])
      end

      -- ai
      if sData.data~=nil and sData.data.aitroop ~= nil  then
            AITroopsFleetVoApi:updateVo(sData.data)
      end

      local userInfo=sData.data.userinfo
      if userInfo~=nil then
          if G_curPlatName()=="androidzhongshouyouru" or G_curPlatName()=="12" then --俄罗斯平台需要按照玩家等级弹板
                 local tmpLvTb={4,10,15,20}
                 local tmpPropTb={1030,1031,1032,1033}
                 local hasArrivedLv=false
                 local arrivedLv=1
                 local propId=0
                 for kk=1,4 do
                     if playerVoApi:getPlayerLevel()==(tonumber(tmpLvTb[kk])-1) and userInfo.level==tonumber(tmpLvTb[kk]) then
                            hasArrivedLv=true
                            arrivedLv=tonumber(tmpLvTb[kk])
                            propId=tmpPropTb[kk]
                     end
                 end
                 if hasArrivedLv==true then
                      smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("playerLevelArrivedLevel",{arrivedLv,getlocal("sample_prop_name_"..propId)}),nil,50000)
                 end
          end
            playerVoApi:add(userInfo)
            
            if hcgcVoApi:isOpen()==true then
                require "luascript/script/game/newguid/newGuidMgr4"
                self.newGuidUrl = "luascript/script/game/newguid/newGuidMgr4"
                -- 新版引导更新后为新用户，老用户合成工厂版的新手引导直接跳过，因为改版了，没有开关，对旧版不兼容
                if self.mergenew<1 and playerVoApi:getTutorial()<10  then --是否是新手引导
                    newGuidMgr:saveLocalStep(newGuidMgr:getEndStep())
                    playerVoApi:setTutorial(9)
                end
            else
                -- 2021年5月 第三版新手引导 by liupengbo
                require "luascript/script/game/newguid/newGuidMgr3"
                self.newGuidUrl = "luascript/script/game/newguid/newGuidMgr3"
            end

            -- 刷新主界面快捷按钮的状态
            if mainUI and mainUI.refreshQuickBtnState then
                mainUI:refreshQuickBtnState(3)
            end
          if userInfo.alliancename==nil then
              global.hasAllianceFunc=false
          else
              global.hasAllianceFunc=true
          end
          
          if userInfo.flags~=nil then
                  local userFlags=userInfo.flags
                  if userFlags.qy ~= nil and userFlags.qy.us ~= nil then
                    self.us = userFlags.qy.us              --绑定领奖状态按钮
                  end
                  if userFlags.svip then -- vip 红钻数量
                    self.vipPropInfo = userFlags.svip
                  end
                  if userFlags.daily_honors~=nil then
                    local userInfoDaily_honors=userFlags.daily_honors
                    self.userInfoDaily_honors=userInfoDaily_honors
                  end
                  -- daily_buy_energy={"num":0,"ts":}
                  if userFlags.daily_buy_energy~=nil then
                      self.daily_buy_energy=userFlags.daily_buy_energy
                  end
                  --每日抽奖
                  if userFlags.daily_lottery~=nil then
                          local dailyData=userFlags
                          --[[
                          dailyVoApi:clearDaily()
                          dailyVoApi:formatData(dailyData)
                          ]]
                          if dailyData and dailyData.daily_lottery then
                              dailyVoApi:clearDaily()
                              dailyVoApi:formatData(dailyData.daily_lottery)
                          end
                  end
                  if userFlags.newuser_7d_award then
                        newGiftsVoApi:clear()
                        newGiftsVoApi:formatData(userFlags.newuser_7d_award)
                  else
                        newGiftsVoApi:clear()
                        newGiftsVoApi:formatData()
                  end
                  if userFlags.daily_award~=nil then
                        self.daily_award=userFlags.daily_award
                  end
                  activityVoApi:updateIsReward(userFlags.active)
                  --明日战力暴增是否领取
                  if userFlags.nextday~=nil then
                        self.nextDay=userFlags.nextday
                  end

                local isHide = false
                --游戏设置与后台通信
                if userFlags.gameSetting~=nil then
                    local gameSettingData=userFlags.gameSetting
                    --是否自动补充防守舰队
                    if gameSettingData.s4~=nil then
                        local switch=tonumber(gameSettingData.s4)
                        if switch==1 then
                            CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_autoDefence,2)
                            CCUserDefault:sharedUserDefault():flush()
                        elseif switch==0 then
                            CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_autoDefence,1)
                            CCUserDefault:sharedUserDefault():flush()
                        end
                    end
                    -- 是否显示世界基地皮肤
                    if gameSettingData.s5~=nil then
                        local switch=tonumber(gameSettingData.s5)
                        if switch==1 then
                            CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,2)
                            CCUserDefault:sharedUserDefault():flush()
                            -- 显示基地皮肤
                            worldBaseVoApi:showBaseSkin()
                        elseif switch==0 then
                            CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showBaseSkin,1)
                            CCUserDefault:sharedUserDefault():flush()
                            -- 隐藏基地皮肤
                            worldBaseVoApi:hideBaseSkin()
                        end
                    end

                    -- 战报和邮件中是否屏蔽VIP显示
                    
                    if gameSettingData.s6~=nil then
                        local switch=tonumber(gameSettingData.s6)
                        if switch==0 then--不显示
                            isHide = true
                        end
                    end
                end

                local keyValue = CCUserDefault:sharedUserDefault():getIntegerForKey(G_local_showVipForEmail)
                if isHide==false and keyValue ~= 2 then--显示
                    CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showVipForEmail,2)
                    CCUserDefault:sharedUserDefault():flush()
                elseif isHide == true and keyValue ~= 1 then --不显示
                    CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_showVipForEmail,1)
                    CCUserDefault:sharedUserDefault():flush()
                end

              --签到
              if userFlags.sign then
                  require "luascript/script/game/gamemodel/sign/signVoApi"
                  signVoApi:clear()
                  signVoApi:formatData(userFlags.sign)
              end

                if userFlags.strongversion~=nil then
                    self.strongversion = userFlags.strongversion
                end

              --公告领奖
              if userFlags.cmp then
                  noteVoApi:setHadReward(userFlags.cmp)
              end
              if userFlags.evaluate~=nil then
                 self.isUserEvaluate=userFlags.evaluate
              end
              
              if userFlags.auth~=nil then -- 实名认证标识 1 已认证
                 self.register=userFlags.auth
              end
              if userFlags.age ~= nil then
                 playerVoApi:setPlayerAge(userFlags.age)
              end
              
              if userFlags.isnamed~=nil then -- 玩家是否已经命名
                 self.isNamed=userFlags.isnamed
              end
              if userFlags.goldMine then --记录每日累计采集的金币数
                local gemsData={gems=userFlags.goldMine[1],ts=userFlags.goldMine[2]}
                goldMineVoApi:setDailyGemsData(gemsData)
              end

                if userFlags.kios then
                    self.versionMigrateFlag = userFlags.kios--=1 待发奖标记 =2已经发奖
                end


                if userFlags.rng then
                    self.getRNRegisterReward = userFlags.rng--=1 领取
                end

                if userFlags.rng2 then
                    self.getRNRegisterReward2 = userFlags.rng2--=1 领取
                end

                if userFlags.playnum then
                    self.playnum = userFlags.playnum    --潜艇大战已经玩的次数
                end
            end
          --推送功能后台存储的用户ID
          if userInfo.email~=nil then
            require "luascript/script/game/gamemodel/push/pushController"
            pushController:setServerUserID(userInfo.email)
          end
        end
      
      if sData.data.jobs~=nil and sData.cmd=="user.login" then
          if self.localWarSwitch==1 and localWarVoApi and localWarVoApi.setSelfOffice then
              localWarVoApi:setSelfOffice(sData.data.jobs)
          end
      end
      
      ---更新建筑信息
      if SizeOfTable(buildingVoApi.allBuildings)==0 then
           buildingVoApi:init()
      end
      if sData.data.buildings~=nil then
          buildingVoApi:clear()
          buildingVoApi:init()  
          local buildsData=sData.data.buildings
          for k,v in pairs(buildsData) do
              -- print("buildingsData",k,v)
              if k~="queue" and k~="auto" and k~="auto_expire" then
                  local bid=tonumber(RemoveFirstChar(k))
                  local btype=v[1]
                  local blevel=v[2]
                  buildingVoApi:initBuild(bid,btype,blevel)
              end
          end

          
          if buildsData.queue~=nil then 
              -- print("更新建筑升级队列")
              local buildingQueue=buildsData.queue
              if sData.cmd=="user.sync" then
                  local bSlot=buildingQueue
                  buildingSlotVoApi:judgeAndShowSlot(bSlot)
              end
              buildingSlotVoApi:clear()
              local bSlot=buildingQueue
              for k,v in pairs(bSlot) do
                  -- print("更新建筑升级队列")
                  buildingSlotVoApi:add(tonumber(RemoveFirstChar(v.id)),v.st,v.et,v.hid)
              end
              if base.storyOptimizeSwitch == 1 then
                taskVoApi:setRefreshFlag(0)
              end
          end 

          buildingVoApi:unlockBuildingByCommanderCenterLevel()

          -- 是否开启自动升级
          buildingVoApi:setAutoUpgradeBuilding(buildsData.auto)
          -- 自动升级道具剩余时间
          buildingVoApi:setAutoUpgradeExpire(buildsData.auto_expire)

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

          -- 繁荣度开关
          if base.switchBoom==1 then
              local maxBoomBefor = boomVoApi:getMaxBoom()
              -- 计算繁荣度最大值
              boomVoApi:computeMaxBoom()
              if maxBoom~=boomVoApi:getMaxBoom() and boomVoApi:getCurBoom()>=maxBoomBefor then
                  -- 更新时间戳
                  boomVoApi:setUpdateTime(base.serverTime)
              end 
              if mainUI then
                  mainUI.needRefreshBoomInfo = true
              end
          end
      end
      ---更新技能
      if sData.data.skills~=nil then
          local skills=sData.data.skills
          skillVoApi:update(sData.data.skills)
      end
      ---更新科技
      if sData.data.techs~=nil then
          local techs=sData.data.techs
          local tmpTb={}
          for k,v in pairs(techs) do
               if k~="queue" then
                    tmpTb[tonumber(RemoveFirstChar(k))]=tonumber(v)
               end
          end
          if SizeOfTable(tmpTb)>0 then
               technologyVoApi:update(tmpTb)
          end
      end

      ---更新建筑队列
      --上面逻辑重复了，这里就不走了
      -- if sData.data.buildings~=nil and sData.data.buildings.queue~=nil then
      --     local buildingQueue=sData.data.buildings.queue
      --   if sData.cmd=="user.sync" then
      --       local bSlot=buildingQueue
      --       buildingSlotVoApi:judgeAndShowSlot(bSlot)
      --   end
      --    buildingSlotVoApi:clear()
      --    local bSlot=buildingQueue
      --    for k,v in pairs(bSlot) do
      --           buildingSlotVoApi:add(tonumber(RemoveFirstChar(v.id)),v.st,v.et,v.hid)
      --    end
      --    if base.storyOptimizeSwitch == 1 then
      --       taskVoApi:setRefreshFlag(0)
      --    end
      -- end

      ---更新科技队列
      -- if sData.data.queue~=nil and sData.data.queue.tech~=nil then
      if sData.data.techs~=nil and sData.data.techs.queue~=nil then
         local oldNum=0
         local allSlots=technologySlotVoApi:getAllSlots()
         if allSlots then
             oldNum=SizeOfTable(allSlots)
         end
         technologySlotVoApi:clear()
         -- local tSlot=sData.data.queue.tech
         local tSlot=sData.data.techs.queue
         for k,v in pairs(tSlot) do
                technologySlotVoApi:add(tonumber(RemoveFirstChar(v.id)),v.st,v.et,v.timeConsume,v.slotid,v.hid)
         end
         technologyVoApi:resetStatus()
         local newNum=0
         local allSlots1=technologySlotVoApi:getAllSlots()
         if allSlots1 then
             newNum=SizeOfTable(allSlots1)
      end
         print("oldNum,newNum",oldNum,newNum)
         if oldNum~=newNum then
            technologySlotVoApi:setFlag(0)
         end
      end
      ---更新道具建造队列
      -- if sData.data.queue~=nil and sData.data.queue.prop~=nil then
          -- local propQueue=sData.data.queue.prop
      if sData.data.props~=nil and sData.data.props.queue~=nil then
          local propQueue=sData.data.props.queue
            if sData.cmd=="user.sync" then
                workShopSlotVoApi:judgeAndShowSlot(propQueue)
            end
            workShopSlotVoApi:clear()
            local bSlot=propQueue
             for k,v in pairs(bSlot) do
                local tid=tonumber(RemoveFirstChar(v.id))
                workShopSlotVoApi:add(v.slotid,tid,v.nums,v.st,v.et,v.st,v.timeConsume)
             end

      end

      ---更新坦克改装队列
      -- if sData.data.queue~=nil and sData.data.queue.tankdiy1~=nil then
          -- local tankdiyQueue=sData.data.queue.tankdiy1
      if sData.data.troops~=nil and sData.data.troops.queue~=nil and sData.data.troops.queue.tankdiy1~=nil then
          local tankdiyQueue=sData.data.troops.queue.tankdiy1
            if sData.cmd=="user.sync" then
                tankUpgradeSlotVoApi:judgeAndShowSlot(13,tankdiyQueue)
            end
            tankUpgradeSlotVoApi:clear(13)
            local bSlot=tankdiyQueue
             for k,v in pairs(bSlot) do
                local tid=tonumber(RemoveFirstChar(v.id))
                tankUpgradeSlotVoApi:add(13,v.slotid,tid,v.nums,v.st,v.et,v.st,v.timeConsume)
             end
      
      end
      ---更新坦克制造队列
      -- if sData.data.queue~=nil and sData.data.queue.tank~=nil and sData.data.queue.tank.b11~=nil then
          -- local tankQueue1=sData.data.queue.tank.b11
      if sData.data.troops~=nil and sData.data.troops.queue~=nil and sData.data.troops.queue.tank1~=nil then
          local tankQueue1=sData.data.troops.queue.tank1
            if sData.cmd=="user.sync" then
                tankSlotVoApi:judgeAndShowSlot(11,tankQueue1)
            end
            tankSlotVoApi:clear(11)
            local bSlot=tankQueue1
            for k,v in pairs(bSlot) do
                local tid=tonumber(RemoveFirstChar(v.id))
                tankSlotVoApi:add(11,v.slotid,tid,v.nums,v.st,v.et,v.st,v.timeConsume)
            end
            if base.storyOptimizeSwitch == 1 then
                taskVoApi:setRefreshFlag(0)
            end

      end
      -- if sData.data.queue~=nil and sData.data.queue.tank~=nil and sData.data.queue.tank.b12~=nil then
          -- local tankQueue2=sData.data.queue.tank.b12
      if sData.data.troops~=nil and sData.data.troops.queue~=nil and sData.data.troops.queue.tank2~=nil then
          local tankQueue2=sData.data.troops.queue.tank2
            if sData.cmd=="user.sync" then
                tankSlotVoApi:judgeAndShowSlot(12,tankQueue2)
            end
            tankSlotVoApi:clear(12)
            local bSlot=tankQueue2
            for k,v in pairs(bSlot) do
                local tid=tonumber(RemoveFirstChar(v.id))
                tankSlotVoApi:add(12,v.slotid,tid,v.nums,v.st,v.et,v.st,v.timeConsume)
            end
            if base.storyOptimizeSwitch == 1 then
                taskVoApi:setRefreshFlag(0)
            end

      end
      
      --更新增益道具队列
      if sData.data.props~=nil and sData.data.props.info~=nil then
          useItemSlotVoApi:clear()
          local bSlot=sData.data.props.info
          for k,v in pairs(bSlot) do
                local itemId=tonumber(RemoveFirstChar(v.id))
                useItemSlotVoApi:add(itemId,v.st,v.et)
          end
      end
      --更新军功商店购买信息
      if sData.data.props~=nil and sData.data.props.shop~=nil then
        dailyActivityVoApi:formatData({rpShop=sData.data.props.shop})
      end
    --更新坦克
    if sData.data.troops~=nil and sData.data.troops.troops~=nil then
        tankVoApi:clearTanks()
        if SizeOfTable(sData.data.troops.troops)==0 then
            portScene:initTanks()
        else
            -- 2020年2月26日 刘蓬勃修改troops数据结构
            -- 修改之前troops数据结构为{key=num1},由于精英战舰开发需要给战舰加星级,需要加一个字段
            -- 所以修改troops数据结构为{key={num1,num1}},num1=战舰数量,num2=战舰星级,num3待开发。
            local bSlot=sData.data.troops.troops
            for k,v in pairs(bSlot) do
                local itemId = tonumber(RemoveFirstChar(k))
                local count
                if type(v)=="table" and v[1] then
                    count = v[1]
                else
                    count = v
                end
                tankVoApi:addTank(itemId,count)
            end
            if eliteShipVoApi:isOpen()==true then
                eliteShipVoApi:initFleetStarTb(bSlot)
            end
            portScene:initTanks()
        end   
    end
      
      ---更新背包
      
      if sData.data.bag~=nil and sData.data.bag.info~=nil then
         bagVoApi:clear()
         local bSlot=sData.data.bag.info
         for k,v in pairs(bSlot) do
            local itemId=tonumber(RemoveFirstChar(k))
            bagVoApi:addBag(itemId,v)
         end
         if domainTechVoApi:checkOpen()==true then -- 更新背包的时候 刷新mainUI头像旁边的红点提示
            eventDispatcher:dispatchEvent("player.sys.tipRefresh",{})
         end
         if bagVoApi:getNewItem() == nil then
            bagVoApi:setNewItem()
         end
        --  bagVoApi:setItemNewMark()
      end
      --使用异星科技类物品
      if (sData.cmd=="prop.use" or sData.cmd=="active.jtkcd.get") and sData.data.alien then
          if self.alien==1 and alienTechVoApi then
              alienTechVoApi:setTechData(sData.data.alien)
              alienTechVoApi:getTreeCfg()
              alienTechVoApi:setResFlag(0)
          end
      end
      
      if sData.data.mail~=nil then
            -- 未读邮件
            if sData.data.mail.unread then
                local unreadData=sData.data.mail.unread
                emailVoApi:formatUnread(unreadData)
                alienMinesEmailVoApi:formatUnread(unreadData)
            end
          --打开邮件列表 分页显示
          if sData.cmd=="mail.list" then
              local emails=sData.data.mail
              emailVoApi:formatData(emails)
              alienMinesEmailVoApi:formatData(emails)
          end
          --发送邮件
          if sData.cmd=="mail.send" and sData.data.mail.sent then
              local data=sData.data.mail.sent
              emailVoApi:addEmail(3,data)
          end
          --侦查报告
          if (sData.cmd=="map.scout" or sData.cmd=="map.rebelscout") and sData.data.mail.report then
              local data=sData.data.mail.report
              emailVoApi:addEmail(2,data)
          end
          if sData.cmd=="map.alienscout" and sData.data.mail.alienreport then
              local data=sData.data.mail.alienreport
              alienMinesEmailVoApi:addEmail(data)
          end
      end  

      ---查看邮件内容
      if sData.cmd=="mail.read" and sData.data.msg~=nil then
          local data=sData.data.msg
          if data then
                -- 异星
                if allianceDomainVoApi:checkIsDomainWarReport(data)==false then
                    if data.type and tonumber(data.type) and tonumber(data.type)==4 then
                        alienMinesEmailVoApi:addContent(data)
                    else
                        emailVoApi:addContent(data)
                    end
                end
          end
      end
      
      ---更新收藏
      if sData.data.bookmark~=nil and sData.data.bookmark.info~=nil then
         bookmarkVoApi:clearBookmark()
         local bSlot=sData.data.bookmark.info
         if type(bSlot)==type(table) then
             for k,v in pairs(bSlot) do
                 local mid=tonumber(RemoveFirstChar(k))
                 if v[2]~=nil and v[3]~=nil then
                    bookmarkVoApi:addBookmark(mid,v[4],v[1],v[2],v[3])
                 else
                     bookmarkVoApi:addBookmark(mid,v.type,v.name,v.mapx,v.mapy)
                 end
             end
         end
         

      
      end
    --德国第三方支付条件
    if sData.data.thirdPayLimit~=nil then
        self.thirdPayLimit=sData.data.thirdPayLimit
    end

    if sData.data.resourceFight and sData.data.resourceFight.st and sData.data.resourceFight.r then
        resourcesWarVoApi:setSt(sData.data.resourceFight.st, sData.data.resourceFight.et, sData.data.resourceFight.r)
    end

      --用户的关卡数据
      if sData.data.challenge~=nil then
          local challengeData=sData.data.challenge
          checkPointVoApi:formatStoryData(challengeData)
      end
      ---关卡数据
      if sData.cmd=="challenge.list" and sData.data.challenge~=nil then
          if sData.data.challenge then
              local data={}
              if sData.data.challenge.info then
                  data=sData.data.challenge.info
              end
              checkPointVoApi:formatData(data)
          end
      end
      --关卡战斗
      if sData.cmd=="challenge.battle" and sData.data~=nil then
          if sData.data.challenge~=nil and sData.data.challenge then
              local challenge=sData.data.challenge
              checkPointVoApi:updateChapter(challenge)
          end
      end
    --关卡科技
    if sData.cmd=="challenge.rewardlist" and sData.data~=nil then
      checkPointVoApi:formatTechData(sData.data)
    end

    -- 战机革新的死斗防守坦克
    if sData.data.troops~=nil and sData.data.troops.zjgxdefense~=nil then
        local zDefense=sData.data.troops.zjgxdefense
        planeZjgxVoApi:setDefenseTroopsInfo({troops=zDefense})
    end

    -- 玩家造船上限
    if sData.data.troops~=nil and sData.data.troops.ulimit~=nil then
        self.ulimit=sData.data.troops.ulimit
        if self.ulimit[1]==nil then
            self.ulimit={0,0}
        end
    end
      
      --更新防守坦克
      if sData.data.troops~=nil and sData.data.troops.defense~=nil then
         tankVoApi:clearTemDefenseTanks()
         local bSlot=sData.data.troops.defense
         for k,v in pairs(bSlot) do
            if SizeOfTable(v)>0 then
                local mid=tonumber(RemoveFirstChar(v[1]))
                tankVoApi:setTemDefenseTanks(k,mid,v[2])
            end
         end
      
      end
      --更新修复坦克
      if sData.data.troops~=nil and sData.data.troops.damaged~=nil then
         tankVoApi:clearRepairTanks()
         local bSlot=sData.data.troops.damaged
         for k,v in pairs(bSlot) do
            local mid=tonumber(RemoveFirstChar(k))
            tankVoApi:setRepairTanks(mid,v)
         end
      end
      --更新出战坦克队列
      if sData.data.troops~=nil and sData.data.troops.attack~=nil then
          attackTankSoltVoApi:clear()
          local bSlot=sData.data.troops.attack
          for k,v in pairs(attackTankSoltVoApi.refreshTime) do
              if bSlot["c"..k]==nil then
                attackTankSoltVoApi.refreshTime[k]=nil
              end
          end
          for k,v in pairs(attackTankSoltVoApi.goldMineRefreshTime) do
             if bSlot["c"..k]==nil then
                attackTankSoltVoApi.goldMineRefreshTime[k]=nil
             end
          end
          attackTankSoltVoApi:syncAttackSlotData(bSlot)
          -- 出征队列刷新后，将队列按slotId排序 
          attackTankSoltVoApi:sortAllAttackTankSlots()
          if worldScene~=nil then
              worldScene:checkEndTankSlot()
          end
      end

      --[[
      --每日抽奖
      if sData.data.userinfo_ext~=nil then
          local data=sData.data.userinfo_ext
          dailyVoApi:clearDaily()
          dailyVoApi:formatData(data)
      end
      ]]
      
      --普通任务更新
      if sData.data.task~=nil then
          local data=sData.data.task.info
          if data then
          taskVoApi:clearTasks()
              taskVoApi:formatTask(data)
          taskVoApi:setRefreshFlag(0)
          end
      end
      
        --日常任务更新
        if sData.data.dailytask~=nil and taskVoApi:checkIsShowDailyTaskNew() == false then
            local isShowNew=taskVoApi:isShowNew()
            -- local data=sData.data.dailytask.info
            local data--=sData.data.dailytask.newinfo
            if isShowNew==true then--最新版，重新用旧的info
                data=sData.data.dailytask.info
            else
                data=sData.data.dailytask.newinfo
            end
            if data then
                taskVoApi:clearDailyTasks()
                if isShowNew==true then
                    taskVoApi:initNewDailyTask()
                    taskVoApi:formatNewDailyTask(data)
                else
                    taskVoApi:formatDailyTask(data)
                end
                taskVoApi:setRefreshFlag(0)
            end
            if sData.data.dailytask.flag then
                taskVoApi:setFlag(sData.data.dailytask.flag)
            end
        end
      
      ---战斗力排行榜 分页显示
      if sData.cmd=="ranking.fc" and sData.data~=nil then
          local rankData=sData.data
          --rankVoApi:clearFightingRank()
          rankVoApi:formatRank(1,rankData)
      end
      ---关卡排行榜 分页显示
      if sData.cmd=="ranking.challenge" and sData.data~=nil then
          local rankData=sData.data
          --rankVoApi:clearStarRank()
          rankVoApi:formatRank(2,rankData)
      end
      ---军功排行榜 分页显示
      if sData.cmd=="user.getnewranklist" and sData.ranklist~=nil then
          local myData,rankData=nil,nil

        if sData.ranklist ~= nil then
          rankData = sData.ranklist
        end

        if sData.myranking ~= nil then
          myData = sData.myranking
        end
          --rankVoApi:clearCreditRank()
        rankVoApi:formatCreditRank(rankData,myData)
      end
      
      --敌军来袭
      if sData.data.troops~=nil and sData.data.troops.invade~=nil then
              local invade=sData.data.troops.invade
              enemyVoApi:formatData(invade)
      end
      --协防
      if sData.data.troops~=nil and sData.data.troops.helpdefense~=nil then
          local helpdefense=sData.data.troops.helpdefense
          helpDefendVoApi:clear()
          helpDefendVoApi:formatData(helpdefense)
      end
      if sData.data.troops~=nil and sData.data.troops.ft~=nil then
          self.ft=sData.data.troops.ft
      end
      --协防部队
      -- if sData.data.helpDefenseInfo~=nil then
      --     print("sData.data.helpDefenseInfo",sData.data.helpDefenseInfo)
      --     local defenseInfo=sData.data.helpDefenseInfo
      --     helpDefendVoApi:formatTankInfo(defenseInfo)
      -- end
      if sData.data.championwar then --军团锦标赛赛季相关时间
        championshipWarVoApi:setChampionshipWarSeasonInfo(sData.data.championwar)
      end
      
      --登录统计
      if sData.cmd=="user.login" then
          local userRegdate=playerVoApi:getRegdate()
          local today0clock=G_getWeeTs(userRegdate)
          local nowDay=math.floor((base.serverTime-today0clock)/(60*60*24))
          --发送连续登录天数
          statisticsHelper:login(nowDay)
      end

      --军团

      --[[
      --已经申请的军团aid列表
      if sData.data.alliance~=nil and sData.data.alliance.user~=nil and sData.data.alliance.user.requests then
          local requestsList=sData.data.alliance.user.requests
          if type(requestsList)=="table" then
              allianceVoApi:updateRequestsList(requestsList)
          end
      end
      ]]

      --初始化军团信息
      if sData.data.alliance~=nil and sData.data.alliance.alliance~=nil then
          if sData.data.alliance.alliance.updated_at~=nil then
            base.allianceTime=sData.data.alliance.alliance.updated_at;
          end
          if(sData.data.alliance.allianceMaxLevel~=nil)then
            allianceVoApi:setMaxLevel(sData.data.alliance.allianceMaxLevel)
          end
          if SizeOfTable(sData.data.alliance.alliance)==0 then
              allianceVoApi:clearSelfAlliance()
          else
            if sData.data.alliance.user~=nil then
                local userData=sData.data.alliance.user
                if userData.role~=nil then
                    allianceVoApi:setRole(userData)
                end
            end
            if sData.data.alliance.alliance~=nil  then
                local allianceData=sData.data.alliance.alliance
                allianceVoApi:formatSelfAllianceData(allianceData)
                local skillTb=sData.data.alliance.alliance.skills
                allianceSkillVoApi:addAllianceSkill(skillTb)
            end
          end
            -- 军团徽记
            if(sData.data.alliance.alliance.logo~=nil)then
                allianceFlagVoApi:initWithData(sData.data.alliance.alliance.logo)
            end
      end

      if sData.data.alliance~=nil and sData.data.alliance.apply~=nil then
         allianceVoApi:formatAllianceWrData(sData.data.alliance.apply)
      end

      if sData.data.alliance~=nil and sData.data.alliance.lockedSkills then
        allianceSkillVoApi:setSkillLock(sData.data.alliance.lockedSkills)
      end

      if sData.data.alliance~=nil and sData.data.alliance.allianceDonateMembers~=nil then
         allianceVoApi:setAllianceDonateMembers(sData.data.alliance.allianceDonateMembers)
      end
      if sData.data.alliance~=nil and sData.data.alliance.addDonateCount~=nil then
         allianceVoApi:setAllianceAddDonateCount(sData.data.alliance.addDonateCount)
      end
      --是否领取首次加入军团的奖励
      if sData.data.alliance~=nil and sData.data.alliance.user~=nil then
          if self.joinReward==-1 then
              self.joinReward=0
          end
          if sData.data.alliance.user.oc~=nil then
              self.joinReward=tonumber(sData.data.alliance.user.oc)
          end
      end

      --军团列表
      if sData.data.alliance~=nil and (sData.data.alliance.list or sData.data.alliance.ranklist or sData.data.alliance.searchlist or sData.data.alliance.mylist) then
          allianceVoApi:formatData(sData.data.alliance)
      end

      if sData.data.alliance~=nil and  sData.data.alliance.alliance~=nil and  sData.data.alliance.alliance.members~=nil then

        local allianceMemberTab=sData.data.alliance.alliance.members
        for k,v in pairs(allianceMemberTab) do
            allianceMemberVoApi:addMember(v)
        end

      end
      --初始化军团申请列表
      if sData.data.alliance~=nil and  sData.data.alliance.alliance~=nil and  sData.data.alliance.alliance.requests~=nil then
        local allianceApplicantTab=sData.data.alliance.alliance.requests
        for k,v in pairs(allianceApplicantTab) do
            allianceApplicantVoApi:addApplicant(v)
        end

      end

      --军团为读取的军团事件个数
      if sData.data.alliance~=nil and sData.data.alliance.enum then
          allianceVoApi:setUnReadEventNum(sData.data.alliance.enum)
      end

      --军团副本
      if sData.data.achallenge~=nil then
          allianceFubenVoApi:formatData(sData.data.achallenge)
      end

      --军团副本boss
      if (sData.cmd=="achallenge.getboss" or sData.cmd=="achallenge.battleboss") and sData.data~=nil then
          allianceFubenVoApi:formatBossData(sData.data)
      end

      --配件挑战关卡
      if sData.data.ecNum~=nil then
          local ecNum=tonumber(sData.data.ecNum) or 0
          accessoryVoApi:setECNum(ecNum)
      end

      -- 军团礼包数据
      if sData.data.allianceGiftInfo ~= nil then
        allianceGiftVoApi:initWithData(sData.data.allianceGiftInfo)
      end

      ---更新活动
      if sData.data.active~=nil then
          local activeData=sData.data.active
          activityVoApi:formatData(activeData)
      end

      ---更新审核列表
      if sData.data.harmoneyCfg~=nil then
          self.harmoneyCfg = sData.data.harmoneyCfg
      end
      
      ---更新审核列表（功能专用）
      if sData.data.harVersion~=nil then
          self.harmoneyFuncCfg = sData.data.harVersion
      end
      
      if sData.data.newnotice ~= nil or sData.data.hasnotice ~= nil then
          local newNotice = nil
          local hasNotice = nil
          if sData.data.newnotice ~= nil then
             newNotice = tonumber(sData.data.newnotice)
             noteVoApi:setNewNum(newNotice,hasNotice)
          end
          if sData.data.hasnotice ~= nil then
             hasNotice = tonumber(sData.data.hasnotice)
             noteVoApi:setNewNum(newNotice,hasNotice)
          end
      end

      if sData.data.gu then--添加GM uid
            GM_UidCfg = {}
            for k,v in pairs(sData.data.gu) do
                GM_UidCfg[tonumber(v)] = 1
            end
      end

      -- 服务器端的客户端版本标记,本地G_version如果低于这个版本则需要弹更新提示
      if sData.data.cfgstrongversion~=nil then
          self.cfgstrongversion = sData.data.cfgstrongversion
      end
      if sData.data.versionreward~=nil then
          self.versionreward = sData.data.versionreward
      end
      if sData.data.versioncount~=nil then
          self.versioncount = sData.data.versioncount
      end
      if sData.data.versionlevel~=nil then
          self.versionlevel = sData.data.versionlevel
      end

    if sData.data.useractive ~= nil then
        activityVoApi:formatDetailData(sData.data.useractive)
        if sData.data.useractive.nhsc then
            dailyActivityVoApi:formatActivityListData(sData.data.useractive)
            -- 更新年货商船的活动时间
            if sData.data.active and sData.data.active.nhsc then
                local acData = sData.data.active.nhsc
                local acNhscVo = dailyActivityVoApi:getActivityVo("nhsc")
                if acNhscVo~=nil then
                    acNhscVo:updateData(data)
                end
            end
        end
        -- 福运满满的活动数据
        if sData.data.useractive and sData.data.useractive.fymm then
            local acData = sData.data.useractive.fymm 
            local fymmAcVo = activityVoApi:getActivityVo("fymm")
            if fymmAcVo then
                fymmAcVo:updateData(acData)
            end
        end

        -- 银龙部队活动数据
        if sData.data.useractive and sData.data.useractive.ylbd then
            local acData = sData.data.useractive
            local ylbdAcVo = activityVoApi:getActivityVo("ylbd")
            if ylbdAcVo and activityVoApi:isStart(ylbdAcVo) == true then
                ylbdAcVo:updateData(acData)
            end
        end
    end

    if sData.data.accessory ~= nil then
        if sData.data.accessory.m_level then
            accessoryVoApi:setSuccinct_level(sData.data.accessory.m_level)
        end
        if sData.data.accessory.succ_at then
            accessoryVoApi:setSucc_at(sData.data.accessory.succ_at)
        end
        if sData.cmd=="prop.use" or sData.cmd=="active.xpdh.resolve" or sData.cmd=="active.xpdh.exchange" then
            accessoryVoApi:updateAccData(sData)
        end
        if sData.data.accessory.reactorinfo then -- 配件反应堆
            reactorVoApi:initData(sData.data.accessory.reactorinfo)
        end
    end

    if sData~=nil and sData.cmd=="user.login" then
        if sData.data and sData.data.acrossinit then
            self.serverWarTeamSwitch=1
            if sData.data.acrossinit.st then
                serverWarTeamVoApi.startTime=sData.data.acrossinit.st
            end
            if sData.data.acrossinit.et then
                serverWarTeamVoApi.endTime=sData.data.acrossinit.et
            end
        end
        if sData.data and sData.data.crossinit then
            base.personalServerWar = 1
            -- serverWarPersonalVoApi:getWarInfo()
        end
        -- 异星矿场调用邮件发奖励
        if base.amap==1 and(sData.data.alienreward==nil or sData.data.alienreward~=1)then
            alienMinesVoApi:checkIsActive3()
        end
        -- 异星科技
        if sData.data and sData.data.alien then
            alienTechVoApi:setTechData(sData.data.alien)
            alienTechVoApi:setResFlag(0)
        end
        -- 夺海奇兵计算赛季与时间
        if sData.data and sData.data.killRace then
            local timeTb = sData.data.killRace
            -- 初始化赛季时间与偏移
            killRaceVoApi:initSeasonTimeData(timeTb.st,timeTb.et,timeTb.offset)
            -- 计算赛季
            killRaceVoApi:computeSeason() 
            -- 读取赛季配置
            killRaceVoApi:loadSeasonConfig() 
        end
        --群雄争霸的开始结束时间
        if sData.data and sData.data.areawarinit then
            self.serverWarLocalSwitch=1
            serverWarLocalVoApi:setTimeData(sData.data.areawarinit)
            -- serverWarLocalVoApi:getInitData()
        end
        --群雄争霸剩余军饷
        if sData.data and sData.data.areawar and sData.data.areawar.gems then
            playerVoApi:setServerWarLocalUsegems(tonumber(sData.data.areawar.gems))
        end

        G_showUpdateGuide()

        -- 远洋出征设置起始结束时间
        if sData.data and sData.data.oceanwar then
            oceanExpeditionVoApi:setTime(sData.data.oceanwar.st,sData.data.oceanwar.et)
        end

        if sData.data and sData.data.masterLabel then
            oceanExpeditionVoApi:setMasterLabelTime(sData.data.masterLabel)
        end

        if sData.data and sData.data.greatRouteTime then
            greatRouteVoApi:setTime(tonumber(sData.data.greatRouteTime),tonumber(sData.data.greatRouteTime)+greatRouteCfg.main.totalTime*86400)
        end
        
        -- 国土保卫战设置起始结束时间
        if sData.data and sData.data.invader then
            invaderVoApi:setTime(sData.data.invader.st,sData.data.invader.et)
        end

        if sData.data and sData.data.aishop then
            require "luascript/script/game/gamemodel/aiShop/aiShopVoApi"
            aiShopVoApi:setShowFlag(sData.data.aishop)
        end

        if sData.data~=nil then
            if sData.data.signswitch then
                require "luascript/script/game/gamemodel/sign/signTotalVoApi"
                signTotalVoApi:updateSwitch(sData.data.signswitch)
                if signTotalVoApi:getShowSwitch() == 1 then
                    if sData.data.userinfo~=nil and sData.data.userinfo.flags and sData.data.userinfo.flags.ljqd then
                        signTotalVoApi:updateData(sData.data.userinfo.flags.ljqd)
                    end
                end
            end
        end

        -- 塔防可选登录领奖的登陆信息
        if sData.data and sData.data.towerDefence then
            kxdlljTDVoApi:clear()
            if sData.data.towerDefence.info and sData.data.towerDefence.info.ac then
                kxdlljTDVoApi:updateData(sData.data.towerDefence.info.ac)
            end
        end

        if sData.data.showUnionDrill==1 then
            -- 是否显示联合军演小浮窗
            unionDrillVoApi:checkShowWindow(true)
        end

        -- 巅峰竞技场 同步开始时间
        if sData.data~=nil then
            if sData.data.peakarenainfo then
                peakArenaVoApi:setStartTime(sData.data.peakarenainfo.st)
            end
        end
    end

    --军团战用户信息初始化数据
    if sData.data.useralliancewar ~= nil then
        if self.allianceWar2Switch>0 then
            allianceWar2VoApi:initBattlefieldUser(sData.data)
        else
            allianceWarVoApi:initBattlefieldUser(sData.data.useralliancewar)
        end
    end

    --军团战战场初始化数据
    if sData.data.alliancewar ~= nil then
        if self.allianceWar2Switch>0 then
            allianceWar2VoApi:initBattlefield(sData.data.alliancewar)
        else
            allianceWarVoApi:initBattlefield(sData.data.alliancewar)
        end
    end
    
    --初始化军事演习数据
    if sData.data.userarena ~= nil then
        arenaVoApi:initData(sData.data.userarena)
        if sData.data.weets then
            arenaVoApi:setWeets(sData.data.weets)
        end
    end

    --聊天是否被禁言,禁言结束时间
    if sData.cmd=="user.login" or sData.cmd=="user.sync" then
        chatVoApi:setChatLimitEndTime(sData.data)
    end
    
    if sData.cmd =="user.sync" then
        if sData.data.config and sData.data.config.chatlevel then
            base.chatLimit = tonumber(sData.data.config.chatlevel)
        end
    end
    --初始化英雄
    if sData.data.hero ~= nil then
       heroVoApi:init(sData.data.hero)
    end
    
    --初始化好友
    if sData.data.friends ~= nil then
       require "luascript/script/game/gamemodel/friends/friendMailVoApi"
       friendMailVoApi:clear()
       friendMailVoApi:initData(sData.data.friends)
    end

    --初始化远征
    if sData.data~=nil and sData.data.expedition ~= nil  then
       expeditionVoApi:initVo(sData.data.expedition)
    end

    --初始化远征商店
    if sData.data~=nil and sData.data.expeditionshop ~= nil  then
       expeditionVoApi:initShop(sData.data.expeditionshop,sData.data.rt)
       expeditionVoApi:initRfcAdnRft(sData.data.rfc,sData.data.rft)
       expeditionVoApi:setBuy(sData.data.buy)
    end

    -- 初始化繁荣度
    if sData.data.boom~=nil then
        boomVoApi:add(sData.data.boom)
        boomVoApi:updateBoomInfo(false)
    end

    -- 用户的精英关卡数据 （登陆）
    if sData.data.schallenge~=nil then       
        local schallengeData=sData.data.schallenge
        elitePointVoApi:formatStoryData(schallengeData)
    end

    -- 用户的精英关卡数据 （战斗和扫荡）
    if sData.data.scha~=nil then       
        elitePointVoApi:syncEliteData(sData.data.scha)
    end

    -- 精英关卡数据 （剧情战役）
    if sData.cmd=="schallenge.list" and sData.data.schallenge~=nil then
        if sData.data.schallenge then
            local data={}
            if sData.data.schallenge.info then
                data=sData.data.schallenge.info
            end
            elitePointVoApi:formatData(data)
        end
    end

    -- 精英关卡战斗 （剧情战役）
    if sData.cmd=="schallenge.battle" and sData.data~=nil then
        -- 同步精英关卡星星数
        if sData.data.schallenge~=nil and sData.data.schallenge then
            local schallenge=sData.data.schallenge
            elitePointVoApi:updateChapter(schallenge)
        end
    end

    --奖励中心开关
    if sData.config~=nil and sData.config and sData.config.rewardcenter~=nil  then
        self.rewardcenter =sData.config.rewardcenter
    end

    -- 德国打点事件数据
    if sData.data and sData.data.userdadian and sData.data.userdadian.clientlog then
        local logTb={}
        local cacheStr=G_getCache(G_GER_EVENT)
        if cacheStr and cacheStr~="" then
            logTb=G_Json.decode(cacheStr)
        end

        if sData.data.userdadian.atm then
            logTb["e1006"]=sData.data.userdadian.atm
        end
        if sData.data.userdadian.atp then
            logTb["e1007"]=sData.data.userdadian.atp
        end
        if sData.data.userdadian.tnum then
            logTb[G_GER_2003]=sData.data.userdadian.tnum
        end

        local cjson=G_Json.encode(logTb)
        G_setCache(G_GER_EVENT, cjson)
    end

    -- 奖励中心数据
    -- 游戏同步数据的时候  同步邮件发送限制等级
    if sData.cmd=="user.sync" then
        if sData.data.config and sData.data.config.emailLimit then
            self.emailLimit = tonumber(sData.data.config.emailLimit)
        end
    end
    if sData.data.rewardcenter~=nil and sData.data.rewardcenter then
        if rewardCenterVoApi then
            rewardCenterVoApi:formatData(sData.data.rewardcenter)
        end
    end 

      --初始化军事演习商店(新)
    if sData.data~=nil and sData.data.arenashop ~= nil  then
       arenaVoApi:initShop(sData.data.arenashop,sData.data.rt)
       arenaVoApi:initRfcAdnRft(sData.data.rfc,sData.data.rft)
       arenaVoApi:setBuy(sData.data.buy)
    end

    if sData~=nil and sData.cmd=="user.login" then
        -- 世界争霸
        if sData.data and sData.data.worldwarinit then
            self.worldWarSwitch=1
            -- 世界争霸起始时间
            if sData.data.worldwarinit.st and tonumber(sData.data.worldwarinit.st) then
                worldWarVoApi.startTime=tonumber(sData.data.worldwarinit.st)
            end
            -- 世界争霸结束时间
            if sData.data.worldwarinit.et and tonumber(sData.data.worldwarinit.et) then
                worldWarVoApi.endTime=tonumber(sData.data.worldwarinit.et)
            end
            -- worldWarVoApi:getWarInfo()
        end
    end

    --世界争霸冠军的数据 {1,1000034,1110000,"yoyo",69} 服务器，id，战力，名字，等级
    if sData.data.worldfirst ~= nil then
        local firstData=sData.data.worldfirst
        if firstData then
            local serverID=firstData[1] or 0
            local id=firstData[2] or 0
            local power=firstData[3] or 0
            local name=firstData[4] or ""
            local level=firstData[5] or 0
            -- 服务器名称
            local serverName="【"..(GetServerNameByID(serverID) or "").."】"
            worldWarVoApi:setWinnerName(name,serverName)
        end
    end

    -- 军团跨服战冠军的数据 {1,"yoyo"} 服务器id，军团名字
    if sData.data.acrossfirst ~= nil then
        local firstData=sData.data.acrossfirst
        if firstData then
            local serverID=firstData[1] or 0
            local name=firstData[2] or ""
            -- 服务器名称
            local serverName="【"..(GetServerNameByID(serverID) or "").."】"
            serverWarTeamVoApi:setWinnerName(name,serverName)
        end
    end
    
    --初始化超级装备数据
    if self.superEquipSwitch == 1 then 
        if sData.data and sData.data.sequip then
            superEquipVoApi:initData(sData.data.sequip)
        end
    end
     --加速攻击叛军
    if sData.cmd=="cron.attack" and sData.data.rebelInfo then
        local uid=playerVoApi:getUid()
        local rebelData=sData.data.rebelInfo
        if rebelData and rebelData.mid then
            local mid=rebelData.mid
            local rebelLeftLife=rebelData.rebelLeftLife
            local place=rebelData.place
            local rebelID=rebelData.rebelID
            local level=rebelData.level
            local rebelInfo={mid=mid,rebelLeftLife=rebelLeftLife,place=place,rebelID=rebelID,level=level}
            local params={uid=uid,rebelInfo=rebelInfo}
            chatVoApi:sendUpdateMessage(40,params,1)
        end
    end
    --世界等级同步
    if sData.data and sData.data.wlvl then
        -- print("登录返回世界等级为：",sData.data.wlvl)
        playerVoApi:setWorldLv(sData.data.wlvl)
    end
    --功能整合的是否开启（这个不同于开关，是达到等级开启，前端没有配置，通过服务器告知）
    if sData.data and sData.data.checkfunmerge then
        self.checkfunmerge=sData.data.checkfunmerge
    end
    if sData.data and sData.data.wexp then
        -- print("sData.data.wexp========",sData.data.wexp)
        playerVoApi:setCurWorldExp(tonumber(sData.data.wexp))
    end


    if sData.cmd=="user.sync" then
        if sData.data and sData.data.userinfo then
           local userFlags=sData.data.userinfo.flags
            if userFlags and  userFlags.goldMine then --记录每日累计采集的金币数
                local gemsData={gems=userFlags.goldMine[1],ts=userFlags.goldMine[2]}
                goldMineVoApi:setDailyGemsData(gemsData)
            end
        end
    end

    -- 异星武器
    if sData~=nil and sData.data and sData.data.alienweapon then
        if alienWeaponVoApi then
            alienWeaponVoApi:onRefreshData(sData.data.alienweapon)
        end
    end

    -- 装甲矩阵 （差量增加）
    if sData and sData.data and sData.data.amreward then
        for k,v in pairs(sData.data.amreward) do
            armorMatrixVoApi:addArmorInfoById(k,v)
        end
    end

    --方阵
    if sData and sData.data and sData.data.armor and sData.data.armor.exp then
        armorMatrixVoApi:setArmorExp(sData.data.armor.exp)
    end

    -- 技巧战同步数据模块
    if sData and sData.data and sData.data.userkillrace then
        if killRaceVoApi then
            killRaceVoApi:initData(sData.data.userkillrace)
        end
    end

    -- 初始化天梯榜冠军数据
    if sData.data.ladder~=nil and sData.data.ladder then
        if ladderVoApi then
            ladderVoApi:formatData(sData.data.ladder)
        end
    end

    -- 异星宝石数据同步
    if sData.data and sData.data.alienjewel then
        alienWeaponStoneVoApi:initData(sData.data.alienjewel)
    end

    -- 海域争夺战 队列刷新
    if sData.data and sData.data.domainTroops and allianceDomainVoApi:checkIsDomainWarStart()==true then
        attackTankSoltVoApi:processDomainWarAttackSlot(sData.data.domainTroops)
    end

    --刷新飞机数据
    if self.plane==1 and sData.data and sData.data.plane then 
        planeVoApi:initData(sData.data)
        -- 战机革新数据
        planeZjgxVoApi:initData(sData.data)
    end
    --刷新战机过载数据
    if self.plane==1 and self.plane2==1 and sData.data and sData.data.overload then
        planeOverLoadVoApi:initData(sData.data.overload)
    end

    -- if sData.data.aitroops and type(sData.data.aitroops) == "table" and sData.data.aitroops.stats then
    --     AITroopsFleetVoApi:syncStats(sData.data.aitroops.stats)
    -- end

    -- 跨服大比拼
    if sData.data and sData.data.zzbp then 
        serverCompetitionVoApi:setTimeAndCfgId(sData.data.zzbp.st,sData.data.zzbp.et,sData.data.zzbp.cfgid)
    end

    if sData.data and sData.data.recruitInfo then 
        self.recruitData=sData.data.recruitInfo
    end
    -- 超时空补给舰同步数据
    if sData.data and sData.data.tender then 
        tenderVoApi:formatData(sData.data.tender)
    end

    -- 远洋出征开启数据
    if sData.data and sData.data.oceanExpedition then
        oceanExpeditionVoApi:formatData(sData.data.oceanExpedition)
    end

    -- 极品融合器同步数据
    if sData.data and sData.data.bestMixer then
        bestMixerVoApi:formatData(sData.data.bestMixer)
    end

    --指挥官徽章数据
    if sData.data and sData.data.badge and base.medalSwitch == 1 then
        medalVoApi:initData(sData.data.badge)
    end  

    -- 伟大航线同步数据
    if sData.data and sData.data.greatRoute then
        greatRouteVoApi:formatData(sData.data.greatRoute)
    end

    -- 佣兵挑战同步数据
    if sData.data and sData.data.ybtz then
        ybtzVoApi:formatData(sData.data.ybtz)
    end
    if sData.data and sData.data.ybtzgatherqueues then
        armyGatherVoApi:setYbtzGatherQueue(sData.data.ybtzgatherqueues)
    end
    -- 佣兵挑战军团数据
    if sData.data and sData.data.allianceInfo and string.find(sData.cmd, "ybtz.start.") ~= nil then
        ybtzVoApi:formatAData(sData.data.allianceInfo)
    end

    -- 间谍系统数据
    if sData.data and sData.data.spyInquiry then
        spyVoApi:formatData(sData.data.spyInquiry)
    end

    -- 异星战略同步数据
    if sData.data and sData.data.alienarms then
        alienArmsVoApi:formatData(sData.data.alienarms)
    end

    -- 战舰涂装同步数据
    if sData.data and sData.data.uniondrill then
        unionDrillVoApi:initData(sData.data.uniondrill)
    end

    --战术组件同步数据
    if sData.data and sData.data.component and base.tacticalSwitch == 1 then
        tacticalVoApi:update(sData.data.component)
    end 

    -- 小游戏同步数据
    if sData.data and sData.data.minigame then
        miniGameVoApi:initData(sData.data.minigame)
    end

    -- 大洋牛仔同步数据
    if sData.data and sData.data.boatrace then
        boatRaceVoApi:initData(sData.data.boatrace)
    end

    -- 战争指挥部同步数据
    if sData.data and sData.data.warDirector then
        warDirectorVoApi:initData(sData.data.warDirector)
    end

    -- 巅峰竞技场同步数据
    if sData.data and sData.data.peakarena then
        peakArenaVoApi:initData(sData.data.peakarena)
    end

    -- 战舰涂装同步数据
    if sData.data and sData.data.boatskin then
        boatSkinVoApi:initData(sData.data.boatskin)
    end

    if sData.cmd=="active.ryml.get" then
        if sData.data.alien and self.alien==1 and alienTechVoApi then
            alienTechVoApi:setTechData(sData.data.alien)
            alienTechVoApi:getTreeCfg()
            alienTechVoApi:setResFlag(0)
        end

        if sData.data.equip and heroEquipVoApi then
            heroEquipVoApi:formatData(sData.data.equip)
            heroEquipVoApi.ifNeedSendRequest=true
        end

        if  sData.data.alienweapon and alienWeaponVoApi then
            alienWeaponVoApi:onRefreshData(sData.data.alienweapon)
        end

        if  sData.data.accessory and accessoryVoApi then
            accessoryVoApi:onRefreshData(sData.data.accessory)
        end
    end

    -- --如果是加入联盟清空推荐数据
    if sData.cmd== "alliance.join" then
        local uid = playerVoApi:getUid()
        local key1 = "allianceRecommon".."@"..uid
        local key2 = "allianceRefuse".."@"..uid
        CCUserDefault:sharedUserDefault():setStringForKey(key1, "")
        CCUserDefault:sharedUserDefault():setStringForKey(key2, "")  
    end

    -- 日常任务第三版 数据更新
    if (sData.data.dailytask3 or sData.data.dailytask4) and taskVoApi:checkIsShowDailyTaskNew()==true then
        taskVoApi:syncDailyTaskData(sData.data.dailytask4 or sData.data.dailytask3)
    end

    -- 精英战舰同步数据
    if sData.data and sData.data.eliteShip then
        eliteShipVoApi:initData(sData.data.eliteShip) 
    end

    -- 火线补给 同步数据
    if sData.data and sData.data.supplyshop then
        supplyShopVoApi:initData(sData.data.supplyshop) 
    end
        
    -- 异星怪兽等级限制
    if sData.data and (sData.data.monsterMaxLv or sData.data.monsterlv) then
        alienMonsterVoApi:syncMonsterLevelMax(sData.data)
    end

    -- 狂暴海兽等级限制
    if sData.data and sData.data.exmonsterlv then
        alienMonsterVoApi:setCanAttackMonsterLv_kbhs(sData.data.exmonsterlv)
    end

    -- 火焰岛 军团集结 集结队伍
    if sData.data and sData.data.firelandData then
        fireLandVoApi:initData(sData.data.firelandData)
    end

    -- 火焰岛 军团集结 同步个人数据
    if sData.data and sData.data.firelandusers then
        fireLandVoApi:initData(sData.data.firelandusers)
    end

    -- 火焰岛 军团集结 同步所有出征队列
    if sData.data and sData.data.gatherqueues then
        fireLandVoApi:initData2(sData.data.gatherqueues)
    end

    -- 海域科技 军团模块 同步数据
    if sData.data and sData.data.domainTech then
        domainTechVoApi:initData(sData.data.domainTech)
    end

    -- 海域科技 个人联动 同步数据
    if sData.data and sData.data.personalcore then
        domainTechVoApi:initData2(sData.data.personalcore)
    end

    -- 军装系统同步数据
    if sData.data and sData.data.armyuniform then
        armyUniformVoApi:initData(sData.data.armyuniform) 
    end

    -- 军装制造技术 同步数据
    if sData.data and sData.data.uniformtech then
        armyUniformTechVoApi:initData(sData.data.uniformtech)
    end

    -- 领地玩法 自己领地数据
    if sData.data and sData.data.mechagame then
        mechaGameVoApi:initSelfDomainData(sData.data.mechagame)
    end

    -- 领地玩法 别人领地数据
    if sData.data and sData.data.othermechagame then
        mechaGameVoApi:initOtherDomainData(sData.data.othermechagame)
    end

    -- 抵抗叛军 同步个人数据
    if sData.data and sData.data.userdefenceenemy then
        local defenceEnemyPData = sData.data.userdefenceenemy
        defenceEnemyVoApi:initPersonData(defenceEnemyPData)
    end

    -- 抵抗叛军 同步部队数据
    if sData.data and sData.data.curtroops then
        defenceEnemyVoApi:setAllFreeShip(sData.data.curtroops)
    end

    -- 抵抗叛军 同步军团数据
    if sData.data and sData.data.defenceenemy then
        local defenceEnemyAData = sData.data.defenceenemy
        defenceEnemyVoApi:initAllianceData(defenceEnemyAData)
    end

    -- 欧米伽小队 同步数据
    if sData.data and sData.data.omgteam then
        local omegaTeamSData = sData.data.omgteam
        omegaTeamVoApi:initData(omegaTeamSData)
    end

    -- 飞艇数据同步
    if sData.data and sData.data.userairship then
        local airShipData = sData.data.userairship 
        warAirShipVoApi:initData(airShipData)
    end

    -- 军阵同步数据
    if sData.data and sData.data.junzhen then
        armyFormationVoApi:initData(sData.data.junzhen) 
    end

    -- 战舰档案同步数据
    if sData.data and sData.data.shiparc then
        shipArcVoApi:initData(sData.data.shiparc)
    end

    if sData.data and sData.data.airship then
        local airShipData = sData.data.airship
        if airShipData.stats then    
            warAirShipVoApi:updateAlienWeaponAirshipList(airShipData.stats)
        end
    end

    -- 平台战 同步开启时间
    if sData.data and sData.data.pWarTime then
        platWarVoApi:setStarttime(sData.data.pWarTime)
    end

    -- 跨平台战 排名奖励buff同步
    if sData.data and sData.data.platW_buff then
        platWarVoApi:initRankBuffData(sData.data.platW_buff)
    end

    -- 后端同步 最大带兵量
    if sData.data and sData.data.ttNum1 then
        playerVoApi:setPlayerTotalTroopNum(sData.data.ttNum1)
    end

    -- 每日领取VIP点数
    if sData.data and sData.data.userinfo and sData.data.userinfo.flags and sData.data.userinfo.flags.dailyVInfo then
        vipVoApi:getDailyVInfo(sData.data.userinfo.flags.dailyVInfo)
    end

    -- 协同中心同步数据
    if sData.data and sData.data.coordination then
        coordinationCommandVoApi:initData(sData.data.coordination)
    end
    ------------------------------------------------------------
    -- 在此添加新的更新数据逻辑

    -- 平台战 使用奖章道具
    if sData.data and sData.data.achievement and sData.data.achievement.info then
        achievementVoApi:updateData(sData.data)
    end

    if sData.data and sData.data.usercrossmilitary then
        crossDrillVoApi:initData(sData.data)
    end
    
    if sData.data and sData.data.amixernew then
        bestMixerNewVoApi:formatData(sData.data)
    end

    if sData.data and sData.data.umixernew then
        bestMixerNewVoApi:formatData(sData.data)
    end

    -- 新版军团集结 同步模块数据
    if sData.data and sData.data.armygather then
        armyGatherVoApi:initData(sData.data.armygather) 
    end

    -- 海域争霸 同步模块数据
    if sData.data and sData.data.sswt then
        serverSeaWarTeamVoApi:initData(sData.data.sswt)
    end

    -- 王者之争 同步模块数据
    if sData.data and sData.data.kingBattle then
        kingBattleVoApi:initData(sData.data.kingBattle)
    end

    -- 军团演习 同步模块数据
    if sData.data and sData.data.seadrillwar then
        seaDrillWarVoApi:onRefreshData(sData.data.seadrillwar)
    end

    -- 灭世机甲 同步模块数据
    if sData.data and sData.data.mecha then
        mechaVoApi:initData(sData.data.mecha)
    end

    -- 天梯科技 同步模块数据
    if sData.data and sData.data.wartech then
        warTechVoApi:initData(sData.data.wartech)
    end

    -- 负熵
    if sData.data and sData.data.entropy then
        entropyVoApi:initData(sData.data.entropy)
    end

    -- 船坞改造厂 同步模块数据
    if sData.data and sData.data.dockRefit then
        dockRefitVoApi:initData(sData.data.dockRefit)
    end

    -- 海底蓝洞 同步模块数据
    if sData.data and sData.data.bluecave then
        blueCaveVoApi:initData(sData.data.bluecave)
    end

    -- 狭路相逢 同步模块数据
    if sData.data and sData.data.narrow then
        narrowBattleVoApi:initData(sData.data.narrow)
    end

    -- 贸易战 同步个人模块数据
    if sData.data and sData.data.tradewar then
        tradeWarVoApi:initData(sData.data.tradewar)
    end

    -- 贸易战 同步军团模块数据
    if sData.data and sData.data.tradewaralliance then
        tradeWarVoApi:setAllianceTradeData(sData.data.tradewaralliance)
    end

    
    -- 王者之争 3v3 荣誉对决 同步模块数据
    if sData.data and sData.data.trioWar then
        trioWarVoApi:initData(sData.data.trioWar)
    end

    -- 传送轨道
    if sData.data and sData.data.basemove then
        baseMoveVoApi:initData(sData.data.basemove)
    end

    -- 深海秘宝
    if sData.data and sData.data.relic then
        relicVoApi:initData(sData.data.relic)
    end

    -- 战地孤岛
    if sData.data and sData.data.warLand then
        warLandVoApi:initData(sData.data.warLand)
    end
    ------------------------------------------------------------

    -- 此方法在最后执行，后续添加更新数据逻辑，在此方法之前添加
    if sData and sData.cmd == "user.login" then
        G_getGameNeedData() -- 登录数据同步之后，请求其它模块数据，此方法只可此处使用！！！！！
    end
end
--判断服务器返回的数据是否有效
function base:checkServerData(data,needCheck)
      if data then
        -- deviceHelper:luaPrint("socket返回的数据"..data)
        print("socket返回的数据",data)
      end
      if needCheck==nil then
        needCheck=true
      end
      --接收到了服务器返回的应答
-- deviceHelper:luaPrint("base:checkServerData  0000")
      self:cancleWait()
-- deviceHelper:luaPrint("base:checkServerData  0001")
      self:cancleNetWait()
-- deviceHelper:luaPrint("base:checkServerData  1111")
      local beforeE=G_getCurDeviceMillTime()
      if data==nil then
        do
            return false,nil
        end
      end
      -- deviceHelper:luaPrint("base:checkServerData  2222")
      local sData=G_Json_decode(tostring(data))
      -- deviceHelper:luaPrint("base:checkServerData  3333")
      if sData==nil or sData==false then
        do
            return false,nil
        end
      end
      if sData~=nil then
           if sData.cmd=="user.sync" and  base.pauseSync==true then
               do
                   return false,sData
               end
           end
      end

      -------------旧格式开关开始---------------
      --军团开关设置if sData.
      if sData.config~=nil and sData.config.alliance~=nil and sData.config.alliance.enable~=nil then
         self.isAllianceSwitch=sData.config.alliance.enable
         if tonumber(self.isAllianceSwitch)==0 and self.isAllianceOpen==true then
             if SizeOfTable(G_AllianceDialogTb)>0 then
                for k,v in pairs(G_AllianceDialogTb) do
                    if v~=nil and v.close~=nil then
                        v:close()
                    end
                end
             end
             self.isAllianceOpen=false
             allianceVoApi:clear()--清空自己军团信息和列表信息
             allianceMemberVoApi:clear()--清空成员列表
             allianceApplicantVoApi:clear()--清空
             playerVoApi:clearAllianceData()
             helpDefendVoApi:clear()--协防
         end
      end
      if sData.config~=nil and sData.config.alliance~=nil and sData.config.alliance.skills~=nil then
         self.isAllianceSkillSwitch=sData.config.alliance.skills
      end
      if sData.config~=nil and sData.config.alliance~=nil and sData.config.alliance.achallenge~=nil then
         self.isAllianceFubenSwitch=sData.config.alliance.achallenge
      end
      --军团战开关
      if sData.config~=nil and sData.config.alliance~=nil and sData.config.alliance.war~=nil then
         self.isAllianceWarSwitch=sData.config.alliance.war
      end

      --签到开关
      if sData.config~=nil and sData.config.sign~=nil and sData.config.sign.enable~=nil then
         self.isSignSwitch=sData.config.sign.enable
      end
      
      --更改人物头像开关
      if sData.config~=nil and sData.config.pic ~=nil and sData.config.pic.changepic ~=nil then
         self.changepic=sData.config.pic.changepic
      end
      
      if sData.config~=nil and sData.config.pic ~=nil and sData.config.pic.truepic ~=nil then
         self.truepic=sData.config.pic.truepic
      end      
      
      --签到/幸运抽奖配置升级开关
      if sData.config~=nil and sData.config.signupcfg~=nil then
         self.signupcfg=sData.config.signupcfg
      end

      --激活码开关
      if sData.config~=nil and sData.config.code~=nil and sData.config.code.enable~=nil then
         self.isCodeSwitch=sData.config.code.enable
      end

      --好友开关
      if sData.config~=nil and sData.config.friend~=nil and sData.config.friend.enable~=nil then
         self.ifFriendOpen=sData.config.friend.enable
      end

      --配件开关
      if sData.config~=nil and sData.config.ec~=nil and sData.config.ec.enable~=nil then
         self.ifAccessoryOpen=sData.config.ec.enable
      end
      
      --战力暴增开关
      if sData.config~=nil and sData.config.nd~=nil and sData.config.nd.enable~=nil then
         self.isNd=sData.config.nd.enable
      end
      
      --军事演习开关
      if sData.config~=nil and sData.config.military~=nil and sData.config.military.enable~=nil then
        self.ifMilitaryOpen=sData.config.military.enable
      end
      
      --军团商店开关
      if sData.config~=nil and sData.config.alliance~=nil and sData.config.alliance.shop~=nil then
         self.ifAllianceShopOpen=sData.config.alliance.shop
      end
      
      --在线礼包开关
      if sData.config~=nil and sData.config.ol~=nil and sData.config.ol.enable~=nil then
         self.ifOnlinePackageOpen=sData.config.ol.enable
      end
      --大陆活动审核抽奖活动开关
      if sData.config~=nil and sData.config.harmonyversion~=nil then
         self.harmonyversion=sData.config.harmonyversion
      end
      --活动分解将领开关
      if sData.config~=nil and sData.config.herorebirth~=nil then
         self.herorebirth=sData.config.herorebirth
      end
      --订阅礼包
      if sData.config~=nil and sData.config.dylb~=nil then
         self.dylb=sData.config.dylb
      end
      --地形系统开关
      if sData.config~=nil and sData.config.lf~=nil and sData.config.lf.enable~=nil then
         self.landFormOpen=sData.config.lf.enable
      end
      --支付开关
      if sData.config~=nil and sData.config.pay~=nil and sData.config.pay.enable~=nil then
              --[[  local thetmpTb={}
                thetmpTb["action"]="getChannel"
                local thecjson=G_Json.encode(thetmpTb)
                local thechannelid = G_accessCPlusFunction(thecjson)
                local mainChannelID=Split(thechannelid,"_")[1]

            if G_curPlatName() =="9003001" and (mainChannelID=="3" or mainChannelID=="8")  then
                self.isPayOpen=0
            else
                self.isPayOpen=sData.config.pay.enable
            end--]]
            
            self.isPayOpen=sData.config.pay.enable
      end
      --支付方式开关
      if sData.config~=nil and sData.config.pay1~=nil then
         self.isPay1Open=sData.config.pay1
      end

      --俄罗斯Android支付方式开关
      if sData.config~=nil and sData.config.pay2~=nil then
         self.isAndroidPay=sData.config.pay2
      end
      --第三方支付开关
      if sData.config~=nil and sData.config.thirdpay~=nil then
         self.thirdPay=sData.config.thirdpay
      end   


      --英雄开关
      if sData.config~=nil and sData.config.hero~=nil then
         self.heroSwitch=sData.config.hero
      end

      --远征开关
      if sData.config~=nil and sData.config.expedition~=nil then
         self.expeditionSwitch=sData.config.expedition
      end

      -- 腾讯活动开关
      if sData.config~=nil and sData.config.qq~=nil then
         self.qq=sData.config.qq
      end
      -- 每日领取奖励
      if sData.config~=nil and sData.config.drew1~=nil then
         self.drew1=sData.config.drew1
      end 

      -- 将领授勋开关
      if sData.config and sData.config.herofeat then
        self.herofeat=tonumber(sData.config.herofeat)
      end

      -- 将领授勋开关
      if sData.config and sData.config.herofeat2 then
        self.herofeat2=tonumber(sData.config.herofeat2)
      end

       -- 头像与称号开关
      if sData.config and sData.config.gxh then
        self.gxh=tonumber(sData.config.gxh)
      end

      --每日答题开关
      if sData.config~=nil and sData.config.dailychoice~=nil then
         self.dailychoice=sData.config.dailychoice
      end
       if sData.config~=nil and sData.config.drew2~=nil then
         self.drew2=sData.config.drew2
      end 

      if sData.logints~=nil then
          self.logints=sData.logints
      end  
      if sData.access_token~=nil then
          self.access_token=sData.access_token
      end

      if sData.data and sData.data.sxrpgopen then
        self.sxrpgopen=sData.data.sxrpgopen
      end
      
      if sData.data and sData.data.mergefactorytk1 then
         hcgcVoApi:setTask1(sData.data.mergefactorytk1)
      end

      if sData.data and sData.data.mergenew then
         self.mergenew=sData.data.mergenew
      end

      if sData.data and sData.data.imid and armyUniformVoApi then
        if sData.data.uid and G_checkIsSameNumber(sData.data.uid, playerVoApi:getUid()) then
            armyUniformVoApi:setImageId(sData.data.imid)
        elseif sData.cmd=="user.login" then
            armyUniformVoApi:setImageId(sData.data.imid)
        end
      end

      if sData.uid~=nil then
          self.curUid=tonumber(sData.uid)
      end
      
      --评价开关
      if sData.config~=nil and sData.config.evaluate~=nil and sData.config.evaluate.enable~=nil then
         self.isEvaluateOnOff=sData.config.evaluate.enable
      end

      --vip新特权开关
      if sData.config~=nil then
          -- vip 增加战斗经验
          if sData.config.vax then
              if type(sData.config.vax)=="table" and sData.config.vax.enable~=nil then
                  self.vipPrivilegeSwitch.vax=sData.config.vax.enable
              else
                  self.vipPrivilegeSwitch.vax=sData.config.vax
              end
          end
          --配件合成概率提高
          if sData.config.vea then
              if type(sData.config.vea)=="table" and sData.config.vea.enable~=nil then
                  self.vipPrivilegeSwitch.vea=sData.config.vea.enable
              else
                  self.vipPrivilegeSwitch.vea=sData.config.vea
              end
          end
          --创建军团不花金币
          if sData.config.vca then
              if type(sData.config.vca)=="table" and sData.config.vca.enable~=nil then
                  self.vipPrivilegeSwitch.vca=sData.config.vca.enable
              else
                  self.vipPrivilegeSwitch.vca=sData.config.vca
              end
          end
          --装置车间增加可制造物品
          if sData.config.vap then
              if type(sData.config.vap)=="table" and sData.config.vap.enable~=nil then
                  self.vipPrivilegeSwitch.vap=sData.config.vap.enable
              else
                  self.vipPrivilegeSwitch.vap=sData.config.vap
              end
          end
          -- 高级抽奖每日免费1次
          if sData.config.vfn then
              if type(sData.config.vfn)=="table" and sData.config.vfn.enable~=nil then
                  self.vipPrivilegeSwitch.vfn=sData.config.vfn.enable
              else
                  self.vipPrivilegeSwitch.vfn=sData.config.vfn
              end
          end
          -- 仓库保护资源量*2
          if sData.config.vps then
              if type(sData.config.vps)=="table" and sData.config.vps.enable~=nil then
                  self.vipPrivilegeSwitch.vps=sData.config.vps.enable
              else
                  self.vipPrivilegeSwitch.vps=sData.config.vps
              end
          end
          -- 每日捐献次数上限+2
          if sData.config.vdn then
              if type(sData.config.vdn)=="table" and sData.config.vdn.enable~=nil then
                  self.vipPrivilegeSwitch.vdn=sData.config.vdn.enable
              else
                  self.vipPrivilegeSwitch.vdn=sData.config.vdn
              end
          end
          --精英副本扫荡
          if sData.config.vec then
              if type(sData.config.vec)=="table" and sData.config.vec.enable~=nil then
                  self.vipPrivilegeSwitch.vec=sData.config.vec.enable
              else
                  self.vipPrivilegeSwitch.vec=sData.config.vec
              end
          end
      end

      --VIP每日礼包开关（新界面）
      if sData.config~=nil and sData.config.dailyvip~=nil then
         self.dailyvipOpen=tonumber(sData.config.dailyvip)
      end

      -- 主线任务开关
      if sData.config~=nil and sData.config.mt~=nil then
          if type(sData.config.mt)=="table" and sData.config.mt.enable~=nil then
              self.mainTaskSwitch=sData.config.mt.enable
          else
              self.mainTaskSwitch=sData.config.mt
          end
      end
      --后台推送功能的开关
      if sData.config~=nil and sData.config.push~=nil then
         self.isBackendPushOpen=tonumber(sData.config.push)
      end
      --军需卡功能开关
      if sData.config~=nil and sData.config.mc then
          self.monthlyCardOpen=tonumber(sData.config.mc)
      end
      --军需卡的购买开关
      if sData.config~=nil and sData.config.bmc then
          self.monthlyCardBuyOpen=tonumber(sData.config.bmc)
      end
      --平台币商店的开关
      if sData.config~=nil and sData.config.ps then
          if (G_curPlatName()=="qihoo" and G_Version>=10) or G_curPlatName()=="0" then
              self.isPlatShopOpen=tonumber(sData.config.ps)
          end
      end
      --配件商店的开关
      if sData.config and sData.config.ecshop then
        self.ecshop=tonumber(sData.config.ecshop)
      end
      if sData.config~=nil and sData.config.heat then
          self.richMineOpen=tonumber(sData.config.heat)
      end
      --军功商店的开关
      if sData.config and sData.config.rpshop then
        self.rpShop=tonumber(sData.config.rpshop)
      end
      if sData.config and sData.config.rpshopopen then
        self.rpShopOpen=tonumber(sData.config.rpshopopen)
      end

      if sData.config and sData.config.fleetgo then
        self.fleetgo=tonumber(sData.config.fleetgo)
      end

      if sData.config and sData.config.ttjj then
        self.ttjj=tonumber(sData.config.ttjj)
      end

      if sData.config and sData.config.recruit then
        self.recruit=tonumber(sData.config.recruit)
      end

      if sData.config and sData.config.dybjj then
        self.dybjj=tonumber(sData.config.dybjj)
      end

      -- 团结礼包 [add by wangdongqi 2021/07/12]
      if sData.config and sData.config.tjlb then
        self.tjlb = tonumber(sData.config.tjlb)
      end

      if sData.config and sData.config.chatNewUI2 then
        self.chatNewUI2=tonumber(sData.config.chatNewUI2)
      end

      if sData.config and sData.config.canChat then
        self.canChat=tonumber(sData.config.canChat)
      end
      
      --世界boss
      if sData.config and sData.config.boss then
        self.boss=tonumber(sData.config.boss)
      end

      --异星科技的开关
      if sData.config and sData.config.alien then
        self.alien=tonumber(sData.config.alien)
      end
      -- vip新增特权礼包开关
      if sData.config and sData.config.vipshop then
        self.vipshop=tonumber(sData.config.vipshop)
      end
      -- vip新增特权礼包开关
      if sData.config and sData.config.vipshop2 then
        self.vipshop2=tonumber(sData.config.vipshop2)
      end

      --精炼系统的开关
      if sData.config and sData.config.succinct then
        self.succinct=tonumber(sData.config.succinct)
      end

      -- 建筑自动升级功能开关
      if sData.config and sData.config.auto_build then
          self.autoUpgrade = sData.config.auto_build.enable
      end

      -- 繁荣度开关
      if sData.config and sData.config.boom then
          self.switchBoom = sData.config.boom.enable  -- 总开关
          self.boomTroops = sData.config.boom.troops  -- 带兵量开关
          self.boomRes = sData.config.boom.resource  -- 资源加成开关
      end

      -- 区域战开关
      if sData.config and sData.config.areawar then
          self.localWarSwitch=tonumber(sData.config.areawar)
      end
      if sData.config and sData.config.floater then
          self.floater = sData.config.floater
          if self.floater == 1 then
             require "luascript/script/game/gamemodel/floater/floaterApi"
          end
      end
      

      --聊天等级限制
      if sData.config and sData.config.chatlevel then
         self.chatLimit=tonumber(sData.config.chatlevel)
      end

      --验证码开关
      if sData.config~=nil and sData.config.checkcode~=nil  then
        self.isCheckCode =sData.config.checkcode
      end

      --实名认证开关
      if sData.config~=nil and sData.config.auth~=nil  then
        self.auth =sData.config.auth
      end

      --关卡扫荡开关
      if sData.config~=nil and sData.config.raid~=nil  then
        self.raid =sData.config.raid
      end

      -- 精英关卡（剧情战役）扫荡开关
      if sData.config~=nil and sData.config and sData.config.sraid~=nil  then
        self.elitePointRaid =sData.config.sraid
      end

      -- 精英关卡的功能开关
      if sData.config~=nil and sData.config and sData.config.sec~=nil  then
        self.elitePointSwitch = sData.config.sec
      end

    -- 军团副本一键领取开关
    if sData.config and sData.config.achallengeall~=nil then
        self.fubenOneKeySwitch = sData.config.achallengeall
    end

    -- 夜景开关
    if sData.config and sData.config.nightScene~=nil then
        self.nightSceneSwitch = sData.config.nightScene
    end

    --新充值UI
    if sData.config~=nil and sData.config.rechargeNew~=nil  then
        self.rechargeNewUI =sData.config.rechargeNew
    end
    
    --新聊天UI
    if sData.config ~= nil and sData.config.chatNew ~= nil then
        if self.chatNewUI ~= sData.config.chatNew then
            self.chatNewUI  = sData.config.chatNew
            chatVoApi:clear()
            if base.commonDialogOpened_WeakTb["chatDialog"]~=nil then
                base.commonDialogOpened_WeakTb["chatDialog"]:close()
            end
            base.needLoginChatServer=true
        end
    end

    if sData.config ~= nil and sData.config.lockEmail ~= nil then
        self.lockEmail = sData.config.lockEmail
    end
    if sData.config ~= nil and sData.config.banhao ~= nil then
        self.banhao = sData.config.banhao
    end
    -- 配件绑定的开关
    if sData.config and sData.config.ab then
        self.accessoryBind=tonumber(sData.config.ab)
    end

    -- 配件科技的开关
    if sData.config and sData.config.at then
        self.accessoryTech=tonumber(sData.config.at)
    end
    --聊天即时翻译开关
    if sData.config~=nil and sData.config and sData.config.ct~=nil then
        self.ifChatTransOpen=tonumber(sData.config.ct)
        --聊天翻译功能除了依托后台开关之外还要判断底层是否支持异步http协议
        if(self.ifChatTransOpen==1 and (HttpRequestHelper:shared().sendAsynHttpRequestPost==nil or HttpRequestHelper:shared().sendAsynHttpRequestGet==nil))then
            self.ifChatTransOpen=0
        end
    end

    -- 军团科技  一键捐献开关
    if sData.config and sData.config.donateall then
        self.oneKeyDonateSwitch = tonumber(sData.config.donateall) 
    end
    
    if sData.config ~= nil and sData.config.autonote ~= nil then
        self.autonote = sData.config.autonote
    end

    -- 同步邮件发送限制等级
    if sData.config and sData.config.emailLimit then
        self.emailLimit = tonumber(sData.config.emailLimit)
    end
    -- 新军团战开关
    if sData.config and sData.config.alliancewarnew then
        self.allianceWar2Switch=tonumber(sData.config.alliancewarnew)
        if self.allianceWar2Switch>0 then
            self.isAllianceWarSwitch=0
            -- 如果新军团战开关不是2或4，那默认是2
            if self.allianceWar2Switch~=2 and self.allianceWar2Switch~=4 then
                self.allianceWar2Switch = 2
            end
        end
    end
    -- 异元战场开关
      if sData.config and sData.config.userwar then
        self.dimensionalWarSwitch=tonumber(sData.config.userwar)
        if self.dimensionalWarSwitch == 1 then
            require "luascript/script/config/gameconfig/userWarCfg"
            require "luascript/script/game/gamemodel/dimensionalWar/dimensionalWarVoApi"
            require "luascript/script/game/gamemodel/dimensionalWar/dimensionalWarFightVoApi"
        end
      end

    --新军团面板
    if sData.config ~= nil and sData.config.allianceNew ~= nil then
        self.allianceNew = sData.config.allianceNew
    end

    -- 远洋中心建筑的开关
    if sData.config and sData.config.ocean then
        self.oceanCenterSwitch = sData.config.ocean
    end
    

    -- 基地皮肤开关
    if sData.config and sData.config.skin then
        self.baseSkinSwitch = sData.config.skin
    end

    -- 基地皮肤开关2(添加永久性皮肤，皮肤添加加成属性)
    if sData.config and sData.config.skin2 then
        self.baseSkinSwitch2 = sData.config.skin2
    end

    -- 配件突破开关
    if sData.config and sData.config.aevo then
        self.accessoryEvolutionSwitch = tonumber(sData.config.aevo)
    end
    -- 新版新手引导开关
    if sData.config and sData.config.newGuid then
        local guidVersion = tonumber(sData.config.newGuid)
        self.newGuid = guidVersion
    end
    
    -- 超级装备开关
    if sData.config and sData.config.sequip then
        self.superEquipSwitch = tonumber(sData.config.sequip)
    end
    
    --超级装备大师开关
    if sData.config and sData.config.smaster then
        self.sEMasterSwitch = tonumber(sData.config.smaster)
    end
    
    --超级装备还原开关
    if sData.config and sData.config.ser then
        self.seRevertSwitch = tonumber(sData.config.ser)
    end
        
    -- 新军事演习（军事演习改版）
    if sData.config and sData.config.ma then
        self.ma=tonumber(sData.config.ma)
    end

     --叛军系统开关
    if(sData.config and sData.config.acerebel)then
        self.isRebelOpen=tonumber(sData.config.acerebel)
    end

    -- 经验书一键使用
    if sData.config and sData.config.bs then
        self.bs=tonumber(sData.config.bs)
    end

    --异星科技开放等级
    if(sData.config and sData.config.al)then
        self.alienTechOpenLv=tonumber(sData.config.al)
        print("异星科技开放等级",self.alienTechOpenLv)
        alienTechCfg.openlevel=self.alienTechOpenLv
    else
        self.alienTechOpenLv = alienTechCfg.openlevel
    end

    --异星矿场的开关
    if sData.config and sData.config.amap then
        self.amap=tonumber(sData.config.amap)
    end

    -- 异星商店的开关
    if sData.config and sData.config.alienshop then
        self.alienShopSwitch = tonumber(sData.config.alienshop)
    end

    --世界等级开关
    if sData.config~=nil and sData.config.wl~=nil then
        self.wl = sData.config.wl
        -- print("self.wl======",self.wl)
    end
    --金矿系统开关
    if sData.config~=nil and sData.config.goldmine~=nil then
        self.goldmine = sData.config.goldmine
        -- print("self.goldmine======",self.goldmine)
    end
    --矿产升级开关
    if sData.config~=nil and sData.config.minellvl~=nil then
        self.minellvl = sData.config.minellvl
        -- print("self.minellvl======",self.minellvl)
    end

    --名将试炼
    if sData.config~=nil and sData.config.heroAnneal~=nil then
        self.heroTrial = sData.config.heroAnneal
    end

    --功能整合
    if sData.config~=nil and sData.config.funmerge~=nil then
        self.funmerge = sData.config.funmerge
    end

    --绑定活动开关
    if sData.config~=nil and sData.config.bindActive~=nil then
        self.bindActive = sData.config.bindActive
    end

    ---德国绑定邮箱开关
    if sData.config~=nil and sData.config.bindmail~=nil then
       self.bindmail = sData.config.bindmail
    end

    ---3k绑定手机开关
    if sData.config~=nil and sData.config.bindphone~=nil then
       self.bindphone = sData.config.bindphone -- 2022.10.28 liupengbo修改 sdk废弃此逻辑
    end

    -- 将领装备开关
    if sData.config and sData.config.he then
        self.he=tonumber(sData.config.he)
    end

    --将领装备开放等级
    if(sData.config and sData.config.hel)then
        self.heroEquipOpenLv=tonumber(sData.config.hel)
    end

    -- 2016版新UI开关
    if sData.config and sData.config.ui2016 then
        self.newMainUi = tonumber(sData.config.ui2016)
    end
    
    -- vip免费升级加速
    if sData.config and sData.config.fs then
        self.fs=tonumber(sData.config.fs)
    end

    -- 军团协助开关
    if sData.config and sData.config.alliancehelp then
        self.allianceHelpSwitch=tonumber(sData.config.alliancehelp)
    end
    
    -- 版本更新开关
    if sData.config and sData.config.vMig then
        self.versionMigrate = tonumber(sData.config.vMig)
    end
    
    -- 加速道具投放使用开关
    if sData.config and sData.config.sup then
        self.speedUpPropSwitch = tonumber(sData.config.sup)
    end
    
    --异星武器开关
    if sData.config~=nil and sData.config.alienweapon~=nil then
        self.alienWeaponSwitch = sData.config.alienweapon
    end

    -- 装甲矩阵开关
    if sData.config~=nil and sData.config.armor~=nil then
        self.armor=sData.config.armor
    end

    -- 新版每日任务
    if sData.config~=nil and sData.config.ndtk~=nil then
        self.newDailyTask=sData.config.ndtk
    end

    -- 每次购买体力5点变为每次10点,对应价格也提升1倍
    if sData.config~=nil and sData.config.uben~=nil then
        self.upBuyEnergyNum=sData.config.uben
    end
    
    -- 指挥中心升级到指定等级提高玩家能量上限值
    if sData.config~=nil and sData.config.uel~=nil then
        self.upperEnergyLimit=sData.config.uel
    end
    
    -- 联盟旗帜开关
    if sData.config~=nil and sData.config.alogo~=nil then
        self.allianceFlagSwitch=tonumber(sData.config.alogo)
    end
    
    -- 战斗结算2017版
    if sData.config~=nil and sData.config.power7~=nil then
        self.powerGuide2017=sData.config.power7
    end

    -- 世界地图繁荣度状态展示、出战时战力判断
    if sData.config~=nil and sData.config.youhua~=nil then
        self.youhuaSwitch=sData.config.youhua
    end

    -- 每日捷报开关
    if sData.config~=nil and sData.config.dnews~=nil then
        self.dnews=sData.config.dnews
    end

    -- 远征扫荡
    if sData.config and sData.config.ea then
        self.ea=tonumber(sData.config.ea)
    end

    -- 3k/联运公众号引导开关
    if sData.config~=nil and sData.config.pnum~=nil then
        self.publicNumber=sData.config.pnum
    end
    
    -- 每日活动之免费福利开关
    if sData.config~=nil and sData.config.pfree~=nil then
        self.pFreeGift=sData.config.pfree
    end

    if sData.config~=nil and sData.config.chatHttp~=nil then
        self.chatHttpEncrypt=sData.config.chatHttp
    end

    --军团boss副本开关
    if sData.config~=nil and sData.config.fbboss~=nil then
        self.fbboss=sData.config.fbboss
    end
    
    --3KW实名认证领奖开关
    if sData.config~=nil and sData.config.rng~=nil then
        self.rnRegisterSwitch=sData.config.rng
    end
    
    --3KW实名认证领奖自动弹出开关（每天前3次登录）
    if sData.config~=nil and sData.config.popup~=nil then
        self.rnRegisterAutoSwitch=sData.config.popup
    end
    

    --馈赠红包的开关
    if sData.config~=nil and sData.config.redGift~=nil then
        self.redGiftSwitch=sData.config.redGift
    end
    

    if sData.config~=nil and sData.config.kRace~=nil then
        self.killRaceSwitch = sData.config.kRace
    end


    if sData.config~=nil and sData.config.ladder~=nil then
        self.ladderSwitch = sData.config.ladder
    end
    --配件一键强化开关
    if sData.config~=nil and sData.config.accessoryMUp~=nil then
        self.accessoryMUpSwitch=sData.config.accessoryMUp
    end
    
    -- 配件ui 2017版
    if sData.config~=nil and sData.config.ue17~=nil then
        self.accessory2017 = sData.config.ue17
    end
    
    if sData.config~=nil and sData.config.chyh~=nil then
        self.storyOptimizeSwitch=sData.config.chyh
    end

    if sData.config~=nil and sData.config.newGuidSwitch~=nil then
        self.newGuidSwitch=sData.config.newGuidSwitch
    end

    if sData.config~=nil and sData.config.chyhNewGuid~=nil then
        self.newGuidStorySwitch=sData.config.chyhNewGuid
    end
    

    if sData.config~=nil and sData.config.chyhGuid~=nil then
        self.storyGuidSwitch=sData.config.chyhGuid
    end
    
    --公海领地开关
    if sData.config~=nil and sData.config.allianceDomain~=nil then
        self.allianceDomainSwitch = sData.config.allianceDomain
    end

    --反外挂验证开关
    if sData.config~=nil and sData.config.check2~=nil  then
        self.isCheckCode2 =sData.config.check2
    end

    --战报改造开关
    if sData.config~=nil and sData.config.ros~=nil then
        self.reportOptimizeSwitch = sData.config.ros
    end
    
    -- 异星宝石开关
    if sData.config~=nil and sData.config.jewelsys~=nil then
        self.alienStoneSwitch = sData.config.jewelsys
    end
    --德国在线客服
    if sData.config~=nil and sData.config.movgaGM~=nil then
        self.movgaGM = sData.config.movgaGM
    end
    -- 客户端版本更新引导开关
    if sData.config~=nil and sData.config.gameversion~=nil then
        self.gameversion = sData.config.gameversion
    end
    
    -- 公海领地二期开关（领地争夺战）
    if sData.config~=nil and sData.config.allianceDomain2~=nil then
        self.allianceDomainWar = sData.config.allianceDomain2
    end

    -- 基地打飞
    if sData.config~=nil and sData.config.baseFly~=nil then
        self.baseAttackFly = sData.config.baseFly
    end
    --异星科技重置开关
    if sData.config~=nil and sData.config.alienTreset~=nil then
        self.alienTechResetSwitch = sData.config.alienTreset
    end
    
    --NB技能系统的开关
    if sData.config and sData.config.nbs then
        self.nbSkillOpen=tonumber(sData.config.nbs)
    end
    --是否显示官网按钮开关
    if sData.config and sData.config.officialWeb then
        self.officialWeb=tonumber(sData.config.officialWeb)
    end
    
    if sData.config~=nil and sData.config.rename~=nil then
        self.reNameSwitch = sData.config.rename
    end
    

    -- 掉率弹板
    if sData.config and sData.config.shenheRate then
        self.shenheRate=tonumber(sData.config.shenheRate)
    end
    
    --商店整合的开关
    if sData.config and sData.config.sus then
        self.mergedShopSwitch=tonumber(sData.config.sus)
    end

    --战舰修理打折
    if sData.config and sData.config.rsd then
        self.repairShipDis=tonumber(sData.config.rsd)
    end

    -- 大飞机的开关
    if sData.config and sData.config.plane then
        self.plane=tonumber(sData.config.plane)
    end

    if sData.config and sData.config.overload then
        self.plane2=tonumber(sData.config.overload)
    end

    -- 世界boss预订
    if sData.config and sData.config.bossBook then
        self.worldBossReserve = tonumber(sData.config.bossBook)
    end

    -- 神秘海域扫荡
    if sData.config and sData.config.awRaid then
        self.awExploreRaid = tonumber(sData.config.awRaid)
    end
    
    if sData.config and sData.config.joqa then
        self.joinOrQuitAllianceInWar = tonumber(sData.config.joqa)
    end

    -- 5阶红色配件开关
    if sData.config~=nil and sData.config.ra~=nil then
        self.redAcc=sData.config.ra
    end


    -- 超时空补给舰的开关
    if sData.config and sData.config.tender then
        self.tenderSwitch=tonumber(sData.config.tender)
    end
    
    if sData.config and sData.config.worldCup then
        self.worldCupSwitch = tonumber(sData.config.worldCup)
        if self.worldCupSwitch == 1 then--开关打开
            spriteController:removePlist("boatImage/pressedPkg/worldCupImages.plist")
            spriteController:removeTexture("boatImage/pressedPkg/worldCupImages.pvr.ccz")
            spriteController:removePlist("boatImage/pressedPkg/worldCupImages_4.plist")
            spriteController:removeTexture("boatImage/pressedPkg/worldCupImages_4.pvr.ccz")
            spriteController:removePlist("boatImage/pressedPkg/worldCupAc_4year.plist")
            spriteController:removeTexture("boatImage/pressedPkg/worldCupAc_4year.pvr.ccz")
            spriteController:removePlist("boatImage/pressedPkg/worldCupLiHua.plist")
            spriteController:removeTexture("boatImage/pressedPkg/worldCupLiHua.pvr.ccz")
            spriteController:removePlist("boatImage/pressedPkg/worldCupImages_5year.plist")
            spriteController:removeTexture("boatImage/pressedPkg/worldCupImages_5year.png")
            self.worldCupVersion = 3--默认3周年版本
            if sData.config.worldCupVersion and sData.config.worldCupVersion == 1 then
                self.worldCupVersion = 4--4周年版本
            end
            
            if self.worldCupVersion == 3 then
                -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupImages.plist")
                spriteController:addPlist("boatImage/pressedPkg/worldCupImages.plist")
                spriteController:addTexture("boatImage/pressedPkg/worldCupImages.pvr.ccz")
            elseif self.worldCupVersion == 4 then
                -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupImages_4.plist")
                spriteController:addPlist("boatImage/pressedPkg/worldCupImages_4.plist")
                spriteController:addTexture("boatImage/pressedPkg/worldCupImages_4.pvr.ccz")
                -- spriteController:addPlist("boatImage/pressedPkg/worldCupAc_4year.plist")
                -- spriteController:addTexture("boatImage/pressedPkg/worldCupAc_4year.pvr.ccz")
                spriteController:addPlist("boatImage/pressedPkg/worldCupImages_5year.plist")
                spriteController:addTexture("boatImage/pressedPkg/worldCupImages_5year.png")
            end
            -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldCupLiHua.plist")
            spriteController:addPlist("boatImage/pressedPkg/worldCupLiHua.plist")
            spriteController:addTexture("boatImage/pressedPkg/worldCupLiHua.pvr.ccz")
            local saveValue = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_showWorldCup")
            if saveValue and saveValue == 1 then
               self.worldCupSwitch = 2
            end
        end
        --最终结果其中0开关关闭，1/2开关打开，1玩家设置打开，2玩家设置关闭
    end

    if sData.config and sData.config.statue then --战争塑像系统开关
        self.warStatueSwitch=sData.config.statue
    end

    if sData.config and sData.config.avt then --成就系统开关
        self.avt=sData.config.avt
    end

    if sData.config and sData.config.lhelp then --新版小助手开关
        self.littleHelperSwitch=sData.config.lhelp
    end

    if sData.config and sData.config.stratety then --新版小助手中游戏攻略开关
        self.gameStrategy=sData.config.stratety
    end
    
    if sData.config and sData.config.arShop then -- 海兵方阵商店
        self.armorShop = sData.config.arShop
    end

    if sData.config and sData.config.btMix then -- 海兵方阵商店
        self.bestMixerSwitch = sData.config.btMix
    end

    if sData.config and sData.config.ymusic then -- 周年庆新音乐
        self.yearNewMusicSwitch = sData.config.ymusic
    end

    if sData.config and sData.config.badge then -- 指挥官勋章开关
        self.medalSwitch = sData.config.badge
    end
    if sData.config and sData.config.badge2 then -- 指挥官勋章开关
        self.medalSwitch2 = sData.config.badge2
    end

    if sData.config and sData.config.alienArms then -- 异星战略
        self.alienArmsSwitch = sData.config.alienArms
    end

    if sData.config and sData.config.alienTower then -- 异能塔
        self.alienTowerSwitch = sData.config.alienTower
    end
    if sData.config and sData.config.alienTowerHigh then -- 异能塔
        self.alienTowerHighSwitch = sData.config.alienTowerHigh
    end
    

    if sData.config and sData.config.com then--战术组件开关
        self.tacticalSwitch = sData.config.com
    end

    --军团锦标赛系统开关
    if sData.config and sData.config.lcs then
        self.championshipWarSwitch=tonumber(sData.config.lcs)
    end
    if sData.config and sData.config.lcsShop then
        self.championshipShopNew=tonumber(sData.config.lcsShop)
    end
    
    if sData.config and sData.config.redEquip then -- 红色超级装备
        self.redEquipSwitch = sData.config.redEquip
    end
    
    if sData.config and sData.config.equipTree then -- 超级装备科技树
        self.seTechTreeSwitch = sData.config.equipTree
    end

    if sData.config and sData.config.emailRwd then -- 奖励邮件一键领取
        self.emailRewardOneKey = sData.config.emailRwd
    end


    if sData.config and sData.config.miniGame then -- 日常活动 小游戏
        self.miniGame = sData.config.miniGame
    end

    if sData.config and sData.config.playIntegrate then -- 玩法整合
        self.playIntegrateSwitch = sData.config.playIntegrate
    end

    if sData.config and sData.config.unionDrill then -- 战舰涂装
        self.unionDrillSwitch = sData.config.unionDrill
    end
    
    if sData.config and sData.config.aishop then
        require "luascript/script/game/gamemodel/aiShop/aiShopVoApi"
        aiShopVoApi:setTs(sData.config.aishop)
    end
    
    if sData.config and sData.config.boatRace then -- 大洋牛仔
        self.boatRaceSwitch = sData.config.boatRace
    end

    if sData.config and sData.config.boatSkin then -- 战舰涂装
        self.boatSkinSwitch = sData.config.boatSkin
    end

    if sData.config and sData.config.aitroop then -- AI
        self.AITroopsSwitch = sData.config.aitroop
    end

    if sData.config and sData.config.towerDefence then -- 塔防
        self.towerDefence = sData.config.towerDefence
    end
    
    if sData.config and sData.config.warDirector then -- 战争指挥部
        self.warDirectorSwitch = sData.config.warDirector
    end

    if sData.config and sData.config.chaptertask then -- 剧情任务
        self.chapterTask = sData.config.chaptertask
    end

    if sData.config and sData.config.hglx then -- 海怪来袭
        self.hglx=sData.config.hglx
    end

    if sData.config and sData.config.minister then
        self.minister=sData.config.minister--内政官开关
    end

    if sData.config and sData.config.ltkg then -- 聊天开关
        self.ltkg=sData.config.ltkg
    end
    if sData.config and sData.config.sxrpg then -- xxl
        self.sxrpg=sData.config.sxrpg
    end

    if sData.data and sData.data.buff and sData.data.buff.sbuff and sData.data.buff.sbuff[1] then -- buff
        local data=sData.data.buff.sbuff[1]--{st开始时间,b生效建筑(有可能没有),id-buffid,et结束时间}
        self.sqhxBuff={data.id, data.et}
    end

    if sData.data and sData.data.buff and sData.data.buff.wbuff then -- 女神像 世界buff 添加在神奇海星buff中
        self:setWorldBuff(sData.data.buff.wbuff)
    end

    if sData.data and sData.data.buff and sData.data.buff.minister and self.minister==1 then -- buff
        self.ministerBuff=sData.data.buff.minister --{{id,rate}, {id,rate}}
    end

    if sData.data and sData.data.buff and sData.data.buff.mbuff then -- buff
        --{st开始时间,b生效建筑(有可能没有),id-buffid,et结束时间}
        self.allBuff=sData.data.buff.mbuff
    end

    if sData.data and sData.data.towerDefence then
        local g1=sData.data.towerDefence.info.g
        local g2=sData.data.towerDefence.info.g2
        local g3=sData.data.towerDefence.info.g3

        if (g1 and g1>1) or (g2 and g2>1) then
            self.tdGuide=5
        end
        if g3 and g3>=5 then
            self.tdGuide=5
        end
    end

    -- 当关闭开关的时候，清空所有buff
    if self.dybjj==0 then
        self.allBuff={}
    end

    -- 2020年新版日常任务
    if sData.config and sData.config.dTask3 then
        self.dailyTask3OpenTime=sData.config.dTask3
    end

    if sData.config and sData.config.adj then --将领副官功能开关
        self.adjSwitch = sData.config.adj
    end

    if sData.config and sData.config.firstTd then
        self.firstTd = sData.config.firstTd
    end

    if sData.config and sData.config.weChatPub then -- 微信公众号 每日活动
        self.weChatPublicSwitch = sData.config.weChatPub
    end

    if sData.config and sData.config.tender2 then -- 补给舰 时空合成器
        self.tenderSwitch2 = sData.config.tender2
    end

    if sData.config and sData.config.eliteShip then -- 精英战舰
        self.eliteShipSwitch = sData.config.eliteShip
    end

    if sData.config and sData.config.alienmonster then -- 异星怪兽
        self.alienMonsterSwitch = sData.config.alienmonster
    end

    if sData.config and sData.config.fld then -- 火焰岛
        self.fireLandSwitch = sData.config.fld
    end
    
    if sData.config and sData.config.agt then -- 军团集结
        self.armyGatherSwitch = sData.config.agt
    end

    if sData.config and sData.config.dmt then -- 海域科技
        self.domainTechSwitch = sData.config.dmt
    end

    if sData.config and sData.config.cnps then -- 不显示新面板底图 默认为0显示
        self.closeNewPanelSwitch = sData.config.cnps
    end

    if sData.data and sData.data.domainTechShow and self.domainTechSwitch==1 then -- 海域科技buff
        self.domainTechBuff = sData.data.domainTechShow 
    end

    if sData.config and sData.config.aum then -- 军装系统
        self.armyUniformSwitch = sData.config.aum
    end


    if sData.config and sData.config.pwmy then -- 平台长纪念碑开关
        self.platWarMemorySwitch = sData.config.pwmy
    end

    if sData.config and sData.config.gpsj then -- 狗牌收集的开关（是一个时间戳，现在的时间如果大于这个时间的话就是开着的）
        if sData.config.gpsj ~= 0 then
            self.gpsjSwitch = sData.config.gpsj
        end
    end

    if sData.config and sData.config.react then -- 平台长纪念碑开关
        self.reactorSwitch = sData.config.react
    end

    if sData.config and sData.config.componentStar then -- 战术组件6星开关
        self.componentMaxStarSwitch = sData.config.componentStar
    end

    if sData.config and sData.config.nctl then -- 新版聊天翻译库（技术部提供）
        self.newChatTranslate = sData.config.nctl
    end

    if sData.config and sData.config.bsup then -- 涂装改造等级上限开关
        self.boatSkinMaxLvSwitch = sData.config.bsup
    end

    if sData.config and sData.config.newpay then -- 新版支付开关，2022年10月5日新版支付欧元价格修改
        self.isNewPay = sData.config.newpay
    end

    if sData.config and sData.config.newpay2 then -- 新版支付开关
        self.isNewPay2 = sData.config.newpay2
    end
    
    if sData.config and sData.config.defenceEnemy then -- 抵抗叛军开关
        self.defenceEnemy = sData.config.defenceEnemy
    end

    if sData.config and sData.config.supplyshop then -- 火线补给开关
        self.supplyShop = sData.config.supplyshop
    end

    -- 新的开关同步逻辑，以后开关直接配置在kgCfg.lua即可，无需修改base.lua
    G_updateSwitch(sData.config)

      -------------旧格式开关结束---------------

      -------------新格式开关开始---------------
      --如有新格式，走新格式，重新赋值且默认为1,打开状态
      if sData.newconfig then
          self.isAllianceSwitch=1--公会开关 1为开启 0为关闭
          self.isAllianceSkillSwitch=1--公会技能开关 1为开启 0为关闭
          self.isSignSwitch=1--签到开关
          self.isAllianceFubenSwitch=1--公会副本开关 1为开启 0为关闭
          self.isCodeSwitch=1--激活码开关
          self.ifFriendOpen=1 --好友功能是否开放
          self.ifAccessoryOpen=1 --配件功能是否开放
          self.isAllianceWarSwitch=1--军团战开关
          self.isNd=1--战力暴增开关
          self.ifAllianceShopOpen=1--军团商店开关
          self.ifMilitaryOpen=1--军事演习开关
          self.isPayOpen=1--支付开关
          self.ifOnlinePackageOpen = 1 -- 在线礼包开关
          self.landFormOpen=1--地形系统开关
          self.isEvaluateOnOff=1--评价开关
          -- vip新特权
          self.vipPrivilegeSwitch={
              -- vip 增加战斗经验
              vax=1,
              --配件合成概率提高
              vea=1,
              --创建军团不花金币
              vca=1,
              --装置车间增加可制造物品
              vap=1,
              -- 高级抽奖每日免费1次
              vfn=1,
              -- 仓库保护资源量*2 
              vps=1,
              -- 每日捐献次数上限+2
              vdn=1,
              --精英副本扫荡
              vec=1,
          }
          --主线任务开关
          self.mainTaskSwitch=1

          --军团科技
          if sData.newconfig.allianceskills then
              self.isAllianceSkillSwitch=sData.newconfig.allianceskills
          end
          --军团开关
          if sData.newconfig.alliance then
              self.isAllianceSwitch=sData.newconfig.alliance
          end
          --军团关卡
          if sData.newconfig.allianceachallenge then
              self.isAllianceFubenSwitch=sData.newconfig.allianceachallenge
          end
          --军团战
          if sData.newconfig.alliancewar then
              self.isAllianceWarSwitch=sData.newconfig.alliancewar
          end
          --军团商店
          if sData.newconfig.allianceshop then
              self.ifAllianceShopOpen=sData.newconfig.allianceshop
          end
          --好友
          if sData.newconfig.friend then
              self.ifFriendOpen=sData.newconfig.friend
          end
          --签到
          if sData.newconfig.sign then
              self.isSignSwitch=sData.newconfig.sign
          end
          --激活码
          if sData.newconfig.code then
              self.isCodeSwitch=sData.newconfig.code
          end
          --精英关卡和配件
          if sData.newconfig.ec then
              self.ifAccessoryOpen=sData.newconfig.ec
          end
          --明日战力暴增，次日风暴
          if sData.newconfig.nd then
              self.isNd=sData.newconfig.nd
          end
          --成长计划
          if sData.newconfig.gw then
              -- sData.newconfig.gw
          end
          --在线礼包
          if sData.newconfig.ol then
              self.ifOnlinePackageOpen=sData.newconfig.ol
          end
          --北美视频功能
          if sData.newconfig.video then
              -- sData.newconfig.video
          end
          --军事演习
          if sData.newconfig.military then
              self.ifMilitaryOpen=sData.newconfig.military
          end
          -- 评论
          if sData.newconfig.evaluate then
              self.isEvaluateOnOff=sData.newconfig.evaluate
          end
          --充值开关
          if sData.newconfig.pay then

                --[[local thetmpTb={}
                thetmpTb["action"]="getChannel"
                local thecjson=G_Json.encode(thetmpTb)
                local thechannelid = G_accessCPlusFunction(thecjson)
                local mainChannelID=Split(thechannelid,"_")[1]

            if G_curPlatName() =="9003001" and (mainChannelID=="3" or mainChannelID=="8")  then
                self.isPayOpen=0
            else
              self.isPayOpen=sData.newconfig.pay
            end--]]
            self.isPayOpen=sData.newconfig.pay
          end
          -- landform 地形
          if sData.newconfig.lf then
              self.landFormOpen=sData.newconfig.lf
          end
          --军需卡功能开关
          if sData.newconfig.mc then
            self.monthlyCardOpen=tonumber(sData.newconfig.mc)
          end
          --军需卡的购买开关
          if sData.newconfig.bmc then
            self.monthlyCardBuyOpen=tonumber(sData.newconfig.bmc)
          end
          --vip新特权开关
          -- vip 增加战斗经验
          if sData.newconfig.vax then
              if type(sData.newconfig.vax)=="table" and sData.newconfig.vax.enable~=nil then
                  self.vipPrivilegeSwitch.vax=sData.newconfig.vax.enable
              else
                  self.vipPrivilegeSwitch.vax=sData.newconfig.vax
              end
          end
          --配件合成概率提高
          if sData.newconfig.vea then
              if type(sData.newconfig.vea)=="table" and sData.newconfig.vea.enable~=nil then
                  self.vipPrivilegeSwitch.vea=sData.newconfig.vea.enable
              else
                  self.vipPrivilegeSwitch.vea=sData.newconfig.vea
              end
          end
          --创建军团不花金币
          if sData.newconfig.vca then
              if type(sData.newconfig.vca)=="table" and sData.newconfig.vca.enable~=nil then
                  self.vipPrivilegeSwitch.vca=sData.newconfig.vca.enable
              else
                  self.vipPrivilegeSwitch.vca=sData.newconfig.vca
              end
          end
          --装置车间增加可制造物品
          if sData.newconfig.vap then
              if type(sData.newconfig.vap)=="table" and sData.newconfig.vap.enable~=nil then
                  self.vipPrivilegeSwitch.vap=sData.newconfig.vap.enable
              else
                  self.vipPrivilegeSwitch.vap=sData.newconfig.vap
              end
          end
          -- 高级抽奖每日免费1次
          if sData.newconfig.vfn then
              if type(sData.newconfig.vfn)=="table" and sData.newconfig.vfn.enable~=nil then
                  self.vipPrivilegeSwitch.vfn=sData.newconfig.vfn.enable
              else
                  self.vipPrivilegeSwitch.vfn=sData.newconfig.vfn
              end
          end
          -- 仓库保护资源量*2
          if sData.newconfig.vps then
              if type(sData.newconfig.vps)=="table" and sData.newconfig.vps.enable~=nil then
                  self.vipPrivilegeSwitch.vps=sData.newconfig.vps.enable
              else
                  self.vipPrivilegeSwitch.vps=sData.newconfig.vps
              end
          end
          -- 每日捐献次数上限+2
          if sData.newconfig.vdn then
              if type(sData.newconfig.vdn)=="table" and sData.newconfig.vdn.enable~=nil then
                  self.vipPrivilegeSwitch.vdn=sData.newconfig.vdn.enable
              else
                  self.vipPrivilegeSwitch.vdn=sData.newconfig.vdn
              end
          end
          --精英副本扫荡
          if sData.newconfig.vec then
              if type(sData.config.vec)=="table" and sData.newconfig.vec.enable~=nil then
                  self.vipPrivilegeSwitch.vec=sData.newconfig.vec.enable
              else
                  self.vipPrivilegeSwitch.vec=sData.newconfig.vec
              end
          end
          -- 主线任务开关
          if sData.newconfig.mt then
              if type(sData.newconfig.mt)=="table" and sData.newconfig.mt.enable~=nil then
                  self.mainTaskSwitch=sData.newconfig.mt.enable
              else
                  self.mainTaskSwitch=sData.newconfig.mt
              end
          end
          
      end
      -------------新格式开关结束---------------

      --OBJDEF:decode(data)
      socketHelper:receivedResponse(sData.cmd,sData.rnum)
      mainUI.needRefreshPlayerInfo=true
      if sData.cfgVer~=nil then --服务器返回了配置文件的版本号
            local serverCfgVersion=CCUserDefault:sharedUserDefault():getIntegerForKey(G_local_svrCfgVersion)
            
            if  serverCfgVersion==0 then
                if platCfg.platServerCfgVersion~=nil then
                      if platCfg.platServerCfgVersion[G_curPlatName()]~=nil then
                            serverCfgVersion=platCfg.platServerCfgVersion[G_curPlatName()]
                      end
                end
            end
            
            if tonumber(sData.cfgVer)>serverCfgVersion then --需要让用户重新获取服务器的getconfig方法
                 base.getSvrConfigFromHttpSuccess=false
                 base.getSvrConfigFromHttpForMixSuccess=false
                 if G_getServerCfgFromHttp(true)==true then --获取成功
                    CCUserDefault:sharedUserDefault():setIntegerForKey(G_local_svrCfgVersion,tonumber(sData.cfgVer))
                        CCUserDefault:sharedUserDefault():flush()
                        base.curZoneServerName=GetServerName(Split(base.curServerCfgName,",")[2])
                        ----记录当前选择的服务器的zoneID
                        local k1,k2=Split(base.curServerCfgName,",")[1],Split(base.curServerCfgName,",")[2]
                        local serverData=serverCfg:getServerInfo(k1,k2)
                        local svrIP=Split(serverData.ip,",")[1]
                        local userIP=serverData.userip
                        serverCfg.baseUrl=G_getIsMustHttps("http://"..userIP..serverData.domain)
                        serverCfg.statisticsUrl=G_getIsMustHttps("http://"..svrIP..serverCfg.statisticsDir)
                        serverCfg.payUrl=G_getIsMustHttps("http://"..svrIP..serverCfg.payDir)
                        base.serverIp=svrIP
                        base.serverUserIp=userIP
                        base.loginurl=serverData.loginurl
                        base.payurl=serverData.payurl
                        base.orderurl=serverData.orderurl
                        base.curZoneID=serverData.zoneid
                        base.curOldZoneID=serverData.oldzoneid
                        base.curCountry=k1
                        base.curArea=k2
                 end
            end
      end
    
      --if  sData.msg~="Success" then
      if sData.ret~=nil and sData.ret<0 then

        -- 本地测试模式 后端返回-1弹板提示
        if sData.ret == -1 and G_curPlatName() == "0" then
            smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("commonPromptServerError",{sData.cmd}),nil,99)
            do return end
        end

          --测试弹板
        ---129:强制更新 127:已经支付 124:请求串非法125:同一账重复登录 -130:订单创建成功，但物品添加失败 -132:通知用户退出程序更新lua
        local function sureCallBackHandler()
             if sData.ret==-129 then
                  --base:changeServer()
                  if G_isIOS() then

                      if G_curPlatName()=="1" or G_curPlatName()=="42" then
                            PlatformManage:shared():forceUpdate()
                      else
                          if platCfg["platCfgUpdateUrl"][G_curPlatName()]~=nil then
                              local upUrl=G_getFLUpdateUrl()
                              local updateUrl
                              if G_curPlatName()~="11" then
                                updateUrl=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(upUrl),"")
                              else
                                updateUrl=upUrl
                              end
                              if updateUrl~=nil and updateUrl~="" then
                                  local tmpTb={}
                                  tmpTb["action"]="openUrl"
                                  tmpTb["parms"]={}
                                  tmpTb["parms"]["url"]=G_getIsMustHttps(updateUrl)
                                  local cjson=G_Json.encode(tmpTb)
                                  G_accessCPlusFunction(cjson)
                              end
                          else
                              AppStorePayment:shared():forceUpdate();
                          end
                      end
                  else
                      local updateCfgUrl=platCfg.platCfgUpdateUrl[G_curPlatName()]
                      
                      local updateUrl=nil
                      if   updateCfgUrl~=nil then
                        local thetmpTb={}
                        thetmpTb["action"]="getChannel"
                        local thecjson=G_Json.encode(thetmpTb)
                        local thechannelid = G_accessCPlusFunction(thecjson)
                        if thechannelid~=nil and thechannelid~="" then
                            updateCfgUrl=updateCfgUrl.."&channelid="..thechannelid
                        else
                            updateCfgUrl=updateCfgUrl                        
                        end
                        updateUrl=HttpRequestHelper:sendHttpRequest(G_getIsMustHttps(updateCfgUrl),"")
                      end
                      local realUrl=serverCfg.updateurl
                      if updateUrl~=nil and updateUrl~="" then
                          realUrl=updateUrl
                      else
                          realUrl=serverCfg.updateurl
                      end
                     -- if G_curPlatName()=="androidom2" then
                          local tmpTb={}
                          tmpTb["action"]="openUrl"
                          tmpTb["parms"]={}
                          tmpTb["parms"]["url"]=G_getIsMustHttps(realUrl)
                          local cjson=G_Json.encode(tmpTb)
                          G_accessCPlusFunction(cjson)
                          --PlatformManage:shared():forceUpdateAppForAndroid(realUrl,"","","")
                      --end
                  end
             elseif sData.ret==-8023 then
                if SizeOfTable(G_AllianceDialogTb)>0 then
                    for k,v in pairs(G_AllianceDialogTb) do
                        v:close()
                    end
                end
                allianceVoApi:clear()--清空自己军团信息和列表信息
                allianceMemberVoApi:clear()--清空成员列表
                allianceApplicantVoApi:clear()--清空
                base.allianceTime=nil
                G_getAlliance()
             elseif (sData.ret==-124 or sData.ret==-125) then
                  base:changeServer()
             elseif sData.ret==-132 or sData.ret==-137 then
                  --制造错误让程序闪退   
                  local ccsp=CCSprite:create()
                  sceneGame:addChild(ccsp)
                  ccsp:release()
                  ccsp:release()
                  do
                    return
                  end
             end
        end

        if sData.ret == -200 then--- 请求次数过多认为可能是外挂操作，后端报错提示要求验证
            if not self.veriIsTrue then--当前 只开验证面板一次
                self.veriIsTrue = true
                G_veriHttpRequest()
            end
            do return end
        end
        
        if sData.ret == -201 then -- 验证码输入错误过多 后端给报错加入冷却时间，该冷却时间内不允许弹出验证码
            G_showCoolingTimeTip(-201, nil, sData)
            do return end
        end

        -- if sData.ret == -1989 then
        --     G_showTipsDialog(getlocal("dormitory_sjsxclbz"))
        --     do return end
        -- end

        if sData.ret == -2041 then
            G_showTipsDialog(getlocal("ac_qcbs_jhqqbczhybjs"))
            do return end
        end
        if sData.ret == -2040 then
            G_showTipsDialog(getlocal("ac_qcbs_ybjhwjbzygjt"))
            do return end
        end
        -- if sData.ret == -1996 then
        --     G_showTipsDialog(getlocal("ac_qcbs_zsxhsb"))
        --     do return end
        -- end
        if sData.ret == -4005 then
            G_showTipsDialog(getlocal("ac_qcbs_yhwjrjt"))
            do return end
        end
        if sData.ret == -34105 then
            G_showTipsDialog(getlocal("ac_lhdk_tipsHasHelped"))
            do return end
        end

        if sData.ret == -34001 then
            G_showTipsDialog(getlocal("dormitory_dqsjbkpq"))
            do return end
        end
        if sData.ret == -34002 then
            G_showTipsDialog(getlocal("dormitory_djsqjbnsx"))
            do return end
        end
        if sData.ret == -34011 then
            G_showTipsDialog(getlocal("dormitory_limit"))
            do return end
        end
        if sData.ret == -34008 then
            G_showTipsDialog(getlocal("dormitory_sweep_limit"))
            do return end
        end
        
        if sData.ret == -40111 then
            G_showTipsDialog(getlocal("ac_qsjc_jrjcswks"))
            do return end
        end
        if sData.ret == -40112 then
            G_showTipsDialog(getlocal("ac_qsjc_jrjcyjz"))
            do return end
        end
        if sData.ret == -30632 then
            G_showTipsDialog(getlocal("armyuniform_limit"))
            do return end
        end
        if sData.ret == -8633 then
            G_showTipsDialog(getlocal("backstage8633"))
            do return end
        end

        if sData.ret == -36107 then
            G_showSureSD(getlocal("backstage36107"), 99)
            do return end
        end

        if sData.ret == -39028 or sData.ret == -39011 then
            return false, sData
        end

        local codeStr="backstage"..RemoveFirstChar(sData.ret)
        if sData.ret ==-1973 then
            if G_getBHVersion() ==2 then
                if sData.cmd =="user.troopsup" then 
                --hero.lottery
                --user.troopsup
                --user.dailylottery
                --user.dailylottery
                --"cmd":"hero.tenlottery"
                  local dataKey="playerTab1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(10))
                  CCUserDefault:sharedUserDefault():flush()
                  local dataKey="playerTab1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)-- upperTen_small
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,base.serverTime)
                  CCUserDefault:sharedUserDefault():flush()

                elseif sData.cmd =="user.dailylottery" and sData.isLuckyWhat ==1 then

                  local dataKey="dailiTwoDialog@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(10))
                  CCUserDefault:sharedUserDefault():flush()
                elseif sData.cmd =="user.dailylottery" and sData.isLuckyWhat ==2 then

                  local dataKey="dailiTwoDialog2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(10))
                  CCUserDefault:sharedUserDefault():flush()          
                elseif sData.cmd =="hero.lottery" then

                  local dataKey="playeridx1@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(10))
                  CCUserDefault:sharedUserDefault():flush()
                  local dataKeys="hero_1TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  local timeNow1 =base.serverTime
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKeys,tostring(timeNow1))
                  CCUserDefault:sharedUserDefault():flush()
                elseif sData.cmd =="hero.tenlottery" then 
                   local dataKey="playeridx2@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tostring(10))
                  CCUserDefault:sharedUserDefault():flush()
                  local dataKeys="hero_2TimeNow@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  local timeNow1 =base.serverTime
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKeys,tostring(timeNow1))
                  CCUserDefault:sharedUserDefault():flush()     
                end    

                 smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("upperTen"),nil,8)
            end
        end

        if sData.ret==-127 then
            base:reSetSendPayParms()
        end
        if sData.ret~=-127 and sData.ret~=-130 and sData.ret~=-128 and sData.ret~=-1 and  sData.ret~=-5015 and sData.ret~=-21013 and sData.ret ~= -1105 and sData.ret ~= -30601 and sData.ret ~= -33004 then
            -- -5001部队不在行军状态 需要同步数据不弹出错误面板 -110 建筑正在升级 -111 建筑已完成 -5015 跨服站设置部队错误，部队数和后台不匹配
            if  sData.ret==-5001 or sData.ret==-110 or sData.ret==-111 then
                G_SyncData()
            else
                if sData.ret==-129 then
                    G_cancleLoginLoading()
                    base:cancleWait()
                    if G_getVersionMigrate(true) == true then
                        do
                            return
                        end
                    end
                end
                if sData.ret==-100 and sData.cmd=="alliance.help" then
                    codeStr="alliance_help_too_many"
                end

                if sData.ret ==-5006 then
                    G_SyncData()
                    local strLb = {getlocal("needShowStrWithRed"),getlocal("backstage5006")}
                    local colorTb = {G_ColorRed,nil}
                    local sizeTb = {30,30}
                    smallDialog:showTableViewSureWithColorTb("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),strLb,colorTb,false,29,nilFunc,sizeTb)
                elseif sData.ret==-33003 then -- 杂货铺活动出售次数达到上限
                elseif sData.ret==-30705 then -- 异星怪兽不提示
                elseif sData.ret==-1976 and sData.cmd=="active.dresstree.gift" then -- 装扮圣诞树大奖领取过再领取的错误码
                elseif sData.ret==-133 and sData.bannedInfo and self.banDialog==false then
                    self.banDialog=true
                    local function banFunc()
                    self.banDialog=false
                    loginScene:close()
                    base:changeServer()

                    end
                    if math.abs(sData.bannedInfo[2]-sData.bannedInfo[1])>=365*24*60*60 then
                        local reasonStr
                        if(tonumber(sData.bannedInfo[3])==0)then
                            if(sData.bannedInfo[4])then
                                reasonStr=sData.bannedInfo[4]
                            else
                                reasonStr=getlocal("ban_reason1")
                            end
                        else
                            reasonStr=getlocal("ban_reason" .. (sData.bannedInfo[3] or 1))
                        end
                        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),reasonStr,nil,8,nil,banFunc)
                        G_cancleLoginLoading()
                    else
                        banSmallDialog:showBanInfo("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),sData.bannedInfo,nil,8,{nil,G_ColorRed,G_ColorRed},banFunc)
                        G_cancleLoginLoading()
                    end

                elseif self.banDialog==false then
                    local showCodeStr = getlocal(codeStr)
                    if G_curPlatName()=="0" and sData.msg and type(sData.msg)=="string" then
                        showCodeStr = showCodeStr.."\n("..sData.msg..")"
                    end
                    smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),showCodeStr,nil,8,nil,sureCallBackHandler)
                end
            end

        end
        do

            return false,sData
        end
      end
      if needCheck==false then
         do
            return true,sData
         end
      end
      local beforeE=G_getCurDeviceMillTime()

      if sData.uid~=nil and sData.cmd~="user.login" then
           if sData.uid~=(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid()) then
                do
                    return false,sData
                end
           end
      end
      -- deviceHelper:luaPrint("base:checkServerData  4444")
      self:formatPlayerData(sData)
      -- deviceHelper:luaPrint("base:checkServerData  5555")
      otherGuideMgr:init()
      if G_phasedGuideOnOff() then
        phasedGuideMgr:init()
      end
      -- deviceHelper:luaPrint("base:checkServerData  6666")
      return true,sData
end

function base:checkServerData2(data,needCheck)
      print("socket2返回的数据",data)
      if needCheck==nil then
          needCheck=true
      end
      --接收到了服务器返回的应答
      self:cancleWait()
      self:cancleNetWait()
      local beforeE=G_getCurDeviceMillTime()
      local sData=G_Json.decode(tostring(data))
      if sData~=nil then
          if sData.cmd=="user.sync" and  base.pauseSync==true then
              do
                  return false,sData
              end
          end
      end
      if sData.logints~=nil then
          self.logints=sData.logints
      end  
      if sData.access_token~=nil then
          self.access_token=sData.access_token
      end
      if sData.uid~=nil then
          self.curUid=tonumber(sData.uid)
      end
      
      socketHelper2:receivedResponse(sData.cmd,sData.rnum)
      if sData.ret<0 then
            -- 本地测试模式 后端返回-1弹板提示
            if sData.ret == -1 and G_curPlatName() == "0" then
                G_showSureSD(getlocal("commonPromptServerError",{sData.cmd}))
                do return end
            end
            --21100到22000是军团跨服战战场的错误码
            if(sData.ret<=-21100 and sData.ret>=-22000)then
                if(serverWarTeamFightVoApi)then
                    serverWarTeamFightVoApi:serverError(sData.ret)
                elseif(serverWarLocalFightVoApi)then
                    serverWarLocalFightVoApi:serverError(sData.ret)
                end
            elseif sData.ret ~= -1 and sData.ret ~= -39028 and sData.ret ~= -39011 then
                G_showSureSD(getlocal("backstage"..RemoveFirstChar(sData.ret)))
            end
            return false,sData
      end
      if needCheck==false then
         do
            return true,sData
         end
      end
      if sData.uid~=nil and sData.cmd~="user.login" then
           if sData.uid~=(playerVoApi:getUid()==nil and 0 or playerVoApi:getUid()) then
                do
                    return false,sData
                end
           end
      end
      self:formatPlayerData(sData)
      return true,sData
end

-- 如果请求返回超时也需要处理逻辑，则在请求之前调用此方法，传入dialog的self作为target，则请求超时未返回之后，会调用target:timeOutCallBack()，commonDialog:timeOutCallBack()有声明，子类继承即可
function base:addTimeOutEvent(target)
    if self.timeOutList then
        table.insert(self.timeOutList, target)
    end
end

-- 移除对象
function base:removeTimeOutEvent(target)
    for k,v in pairs(self.timeOutList) do
        if v == target then
            table.remove(self.timeOutList, k)
            do return end
        end
    end
end

-- 请求超时之后调用
function base:timeOutHandler()
    print("timeOutHandler 111")
    if self.timeOutList then
        for k, v in pairs(self.timeOutList) do
            if v and v.timeOutCallBack then
                print("timeOutCallBack 222",k,v)
                v:timeOutCallBack()
            end
        end
        self.timeOutList = {}
    end
    G_SyncTimeOutCallBack()
end

function base:netHandler(fn,type,isLogin,data)
    print("返回值=",fn,type,isLogin,data)

     if type==1 then  --显示网络loading动画
        self:setNetWait()
     elseif type==2 then  --取消loading动画(弹出网络故障)
        self:cancleWait()
        self:cancleNetWait()
        self:timeOutHandler()
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("timeout"),nil,200)
        --网络故障 取消所有未发送的请求队列
        socketHelper:cancleAllWaitQueue()
     elseif type==3 then  --取消loading动画（网络已经联通,数据已经返回）
        self:cancleWait()
        self:cancleNetWait()
     elseif type==5 then  --网络不通，但不需要弹出网络故障
        self:cancleWait()
        self:cancleNetWait()
        socketHelper:cancleAllWaitQueue()
        --socketHelper:receivedErr()
     elseif type==8 then  --网络断开重新连接后
        if loginScene.loginSuccess==false then
             do
                return
             end
        end
        local function callback(fn,data)
            base:checkServerData(data)
            statisticsHelper:onlineStatistics(false,true)
        end
        socketHelper:cancleAllWaitQueue()
        socketHelper:userLogin(callback,0,G_getTankUserName(),G_getTankUserPassWord(),false)
     end
end

function base:netHandler2(fn,type,isLogin,data)
    print("rita返回值=",fn,type,isLogin,data)

     if type==1 then  --显示网络loading动画
        self:setNetWait()
     elseif type==2 then  --取消loading动画(弹出网络故障)
        self:cancleWait()
        self:cancleNetWait()
        smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("timeout"),nil,200)
        --网络故障 取消所有未发送的请求队列
        socketHelper2:cancleAllWaitQueue()
     elseif type==3 then  --取消loading动画（网络已经联通,数据已经返回）
        self:cancleWait()
        self:cancleNetWait()
     elseif type==5 then  --网络不通，但不需要弹出网络故障
        self:cancleWait()
        self:cancleNetWait()
        socketHelper2:cancleAllWaitQueue()
     elseif type==8 then  --网络断开重新连接后
         print("网络断开，重新连接后，尚未处理")
     end
end

function base:getBuildingOrderIDByBid(bPosY)
    if self.buildingSortTb==nil then
        self.buildingSortTb={}
        local bcfgTb=homeCfg.buildingUnlock
        
        for k,v in pairs(bcfgTb) do
            table.insert(self.buildingSortTb,{y=v.pos[2]})
        end
        table.insert(self.buildingSortTb,{y=mainLandScene.portSpPoint.y})
        
        
        for k,v in pairs(homeCfg.tankPosition) do
             table.insert(self.buildingSortTb,{y=tonumber(v.homey)})
        end
        table.sort(self.buildingSortTb,function(a,b) return a.y>b.y end)
    end
    local yindex=1
    for k,v in pairs(self.buildingSortTb) do
         if tonumber(v.y)==tonumber(bPosY) then
            do
                return yindex
            end
         end
         yindex=yindex+1
    end
    return 2
end

function base:setWorldBuff(value)
    self.worldBuff = value
end

function base:getWorldBuff()
    return self.worldBuff
end

function base:isShowBuffIcon()
    if self.sqhxBuff and self.sqhxBuff[2] and self.serverTime < self.sqhxBuff[2] then
        return true
    end

    for k, v in pairs(self.worldBuff) do
        if v.et~=nil and self.serverTime < v.et then
            return true
        end
    end

    return false
end

function base:setCurChallengeId(param)
    self.curChallengeId = param
end

function base:getCurChallengeId()
    return self.curChallengeId
end

function base:dispose()
    self.curChallengeId=nil
    self.serverTime=0
    self.curIndex=0
    self.waitLayer=nil
    self.netWaitLayer=nil
    self.waitParent=nil
    self.allNeedRefreshDialogs={} --显示的需要刷新的面板
    self.tipsQueue={} --自动消失的提示框显示队列
    self.showNextTip=true
    self.lastRecordResourceTime=0
    self.lastEnterBackGroundTimeSpan=0 --最后一次进入后台运行经过的时间（毫秒）
    self.allShowedCommonDialog=0 --当前所有显示在屏幕上的继承至commonDialog的对话框数量
    self.lastAutoSyncTime=0 --同步数据用的时间
    self.vipPropInfo={}
    self.buildingSortTb=nil --建筑用于排序的列表
    self.commonDialogOpened_WeakTb={}
    G_SmallDialogDialogTb={}
    self.lastSelectedServer=nil
    self.isShowFeedDialog=nil
    self.platformUserId=nil
    self.token=nil
    SimpleAudioEngine:sharedEngine():stopBackgroundMusic()
    self.lastGetMyAllianceDataTime=0
    self.allianceTime=nil
    self.pauseSync=false
    self.lastPullActivityDataTime=0 --上一次调用活动voApi tick方法的时间,每隔10秒调用一次
    self.switchServerTime=self.switchServerTime+1
    self.nextDay=nil--明日战力暴增
    self.isNd=0--战力暴增开关
    self.ifAllianceShopOpen=0--军团商店开关
    self.lastSendTime=0--上一次发送聊天时间
    self.client_ip="127.0.0.1"--用户客户端ip
    self.platusername="" ---平台返回的玩家角色名称
    self.firstAChatFlick=0--第一次进入游戏，军团聊天闪光
    self.joinReward=-1--是否领取首次加入军团奖励
    self.mainTaskSwitch=0
    self.efunLoginParms=nil
    self.heroSwitch=0
    self.serverWarTeamSwitch=0
    self.curOldZoneID=nil
    self.gxh=0
    self.herofeat=0 --将领授勋开关
    self.herofeat2=0 --将领二次授勋开关
    self.autoUpgrade=0 -- 建筑自动升级的功能开关
    self.switchBoom = 0  -- 总开关
    self.boomTroops = 0  -- 繁荣度带兵量开关
    self.boomRes= 0 -- 繁荣度资源加成开关
    
    self.signupcfg = 0 --签到/幸运抽奖升级配置开关
    self.changepic = 0 -- 更改人物头像开关
    self.truepic = 0 -- 使用真实将领头像开关
    self.localWarSwitch=0 -- 区域战开关
    self.ifChatTransOpen=0
    self.accessoryBind = 0  --配件绑定和突破的开关
    self.accessoryTech = 0  --配件科技开关

    self.allianceWar2Switch=0 -- 新军团战开关
    self.rewardcenter=0 -- 奖励中心开关
    self.oceanCenterSwitch = 0 -- 远洋中心建筑的开关

    self.baseSkinSwitch = 0 -- 基地皮肤开关
    self.baseSkinSwitch2 = 0 -- 基地皮肤开关(添加永久性皮肤，皮肤添加加成属性)

    self.accessoryEvolutionSwitch = 0 -- 配件突破开关
    self.dimensionalWarSwitch=0-- 异元战场开关

    self.worldWarSwitch=0 -- 世界争霸开关
    self.ma=0 -- 军事演习改版开关，此开关开，军事演习开关必开
    self.alien=0
    self.alienTechOpenLv = 0
    self.amap = 0
    self.alienShopSwitch = 0 -- 异星商店开关

    self.wl=0 -- 世界等级开关
    self.goldmine=0 -- 金矿系统开关
    self.minellvl=0 --矿点升级开关
    self.isRebelOpen=0
    self.heroTrial = 0
    self.he=0
    self.heroEquipOpenLv=nil

    self.bs=0

    self.allianceHelpSwitch=0
    self.fs=0
    self.allShowTipStrTb={}

    self.newMainUi = 0

    self.versionMigrate = 0
    self.versionMigrateFlag = 0

    self.alienWeaponSwitch = 0 -- 异星武器开关

    self.speedUpPropSwitch = 0
    self.armor = 0
    self.newDailyTask = 0

    self.upBuyEnergyNum = 0
    self.upperEnergyLimit = 0
    G_playerEnergyMax = 30--能量提升开关关掉后，能量值上限变回30
    self.powerGuide2017 = 0
    self.youhuaSwitch = 0
    self.dnews=0
    self.allianceFlagSwitch = 0
    self.ea=0
    self.publicNumber = 0
    self.pFreeGift = 0

    self.fbboss=0 --军团boss副本开关
    self.ttjj=0

    self.killRaceSwitch = 0
    self.serverWarLocalSwitch=0
    self.ladderSwitch = 0

    self.accessory2017 = 0
    self.allianceDomainSwitch = 0
    self.isCheckCode2 = 0
    self.reportOptimizeSwitch = 0
    self.alienStoneSwitch = 0

    self.cfgstrongversion=0
    self.strongversion=0
    self.versionreward = {}
    self.versioncount = 0
    self.versionlevel = 0
    self.gameversion = 0
    self.bindphone=0
    self.alienTechResetSwitch = 0
    self.nbSkillOpen=0
    self.officialWeb=0
    self.shenheRate = 0
    self.mergedShopSwitch=0

    self.reNameSwitch = 0
    self.allianceDomainWar = 0
    self.baseAttackFly = 0

    self.repairShipDis = 0
    self.plane = 0
    self.plane2 = 0

    self.playnum = 0
    self.fleetgo = 0

    self.worldBossReserve = 0
    self.awExploreRaid = 0
    self.redAcc=0

    self.tenderSwitch = 0
    self.joinOrQuitAllianceInWar = 0
    self.worldCupSwitch = 0
    self.worldCupVersion = 0
    self.warStatueSwitch=0
    self.avt=0
    self.chatLoginFlag = false

    self.armorShop = 0
    self.littleHelperSwitch = 0
    self.gameStrategy = 0

    self.bestMixerSwitch = 0

    self.yearNewMusicSwitch = 0
    self.medalSwitch = 0
    self.medalSwitch2 = 0

    self.alienArmsSwitch = 0
    self.alienTowerSwitch = 0
    self.alienTowerHighSwitch = 0
    self.tacticalSwitch = 0
    self.championshipWarSwitch = 0
    self.championshipShopNew = 0

    self.redEquipSwitch = 0
    self.seTechTreeSwitch = 0

    self.emailRewardOneKey = 0

    self.miniGame = 0
    self.playIntegrateSwitch = 0

    self.boatRaceSwitch = 0
    self.boatSkinSwitch = 0
    self.chapterTask = 0
    self.dylb=0
    self.vipshop2 = 0
    self.hglx=0
    self.ltkg=0
    self.sqhxBuff={}
    self.allBuff={}
    self.ministerBuff={}
    self.minister=0
    self.warDirectorSwitch = 0

    self.unionDrillSwitch = 0
    self.isShowRecruit=false
    self.recruitData={}
    self.recruit=0
    self.tdGuide=0
    self.adjSwitch = 0
    self.firstTd=0
    self.pauseTips=false
    self.weChatPublicSwitch = 0
    self.tenderSwitch2 = 0
    self.dailyTask3OpenTime = -1

    self.AITroopsSwitch=0
    self.towerDefence=0

    self.eliteShipSwitch = 0

    self.dybjj = 0

    self.tjlb = 0 --团结礼包开关 [2021/07/12 by wangdongqi]

    self.alienMonsterSwitch = 0
    self.fireLandSwitch = 0
    self.armyGatherSwitch = 0
    self.domainTechSwitch = 0
    self.domainTechBuff = {}
    self.noteSp=nil
    self.noteTb=nil
    self.noteLb=nil
    self.chatTotalNumTb={300,300,300}
    self.chatNewUI2=0 --新版聊天UI第二版
    self.canChat=0--是否禁言
    self.armyUniformSwitch = 0
    self.closeNewPanelSwitch = 0
    self.platWarMemorySwitch=0
    self.gpsjSwitch = 0
    self.defenceEnemy = 0 -- 抵抗叛军
    self.verifyCoolingEndTs = 0
    self.veriIsTrue = nil
    self.reactorSwitch = 0
    self.componentMaxStarSwitch = 0
    self.newChatTranslate = 0
    self.gerEventLogTb={}
    self.worldBuff = {}
    self.personalServerWar = 0
    self.boatSkinMaxLvSwitch = 0
    self.isNewPay=0
    self.supplyShop=0 -- 火线补给
    self.ulimit={0,0}
    self.timeOutList = {}

    G_disposeSwitch()
end


function base:changeServer(ip,port,isAccount)

    -- 登录界面的登录按钮，卡住5秒，禁止玩家快速切换账号导致的崩溃
    G_setForbidFlag()
    
    SocketHandler:shared():disConnect()
    if self.tickID~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.tickID)
    end
    if self.fastTickID~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fastTickID)
    end
    if global.loginTickHandler~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(global.loginTickHandler)
        global.loginTickHandler=nil
        global.waitLayer=nil
        global.netWaitLayer=nil
    end
    if battleScene.isBattleing==true then
        battleScene:disposeWhenChangeServer()
        battleScene:dispose()
    end

    -- 移除脚本动画
    if scriptActionMgr then
        scriptActionMgr:resetOverFlag()
        scriptActionMgr:clear()
    end
    -- 移除视频插件
    G_removePlayVideo()

    G_language=""
    G_isRefreshGetpoint=true
    playerVoApi:dispose()
    buildingVoApi:clear()
    buildingSlotVoApi:clear()
    technologySlotVoApi:clear()
    workShopSlotVoApi:clear()
    tankUpgradeSlotVoApi:clear(13)
    tankSlotVoApi:clear(11)
    tankSlotVoApi:clear(12)
    useItemSlotVoApi:clear()
    technologyVoApi:clear()
    tankVoApi:clear()
    bagVoApi:clear()
    bagVoApi:clearNewItem()
    bookmarkVoApi:clearBookmark()
    checkPointVoApi:clearData()
    elitePointVoApi:clearData()
    checkPointVoApi:clearChapterDetail()
    elitePointVoApi:clearChapterDetail()
    attackTankSoltVoApi:clear()
    dailyVoApi:clearDaily()
    taskVoApi:clearTasks()
    taskVoApi:clearDailyTasks()
    emailVoApi:clearEmails()
    worldBaseVoApi:clear()
    chatVoApi:clear()
    chatVoApi2:clear()
    rankVoApi:clear()
    reportVoApi:deleteAll()
    skillVoApi:clear()
    enemyVoApi:clear()
    newGiftsVoApi:clear()
    activityVoApi:clear()
    aiTroopsVoApi:clear()
    AITroopsFleetVoApi:clear()
    warAirShipTroopsVoApi:clear()
    warAirShipVoApi:clear()
    noteVoApi:clear()
    if signVoApi then
       signVoApi:clear()
    end
    resourcesWarVoApi:dispose()
  accessoryVoApi:clear()
  allianceWarVoApi:clear()
  arenaVoApi:clear()
  arenaReportVoApi:clear()
  alienTechVoApi:clear()
    self:dispose()
    battleScene:dispose()
    mainLandScene:dispose()
    mainUI:dispose()
    portScene:dispose()
    if tankWarehouseScene ~= nil then
       tankWarehouseScene:dispose()
    end
    storyScene:dispose()
    worldScene:dispose()
    buildings:dispose()
    socketHelper:dispose()
    if(socketHelper2)then
        socketHelper2:dispose()
    end
    if allianceFubenScene then
        allianceFubenScene:dispose()
    end
    base:dispose()
    allianceVoApi:clear()--清空自己军团信息和列表信息
    allianceMemberVoApi:clear()--清空成员列表
    allianceApplicantVoApi:clear()--清空
    allianceSkillVoApi:clear()--清空公会技能
    allianceEventVoApi:clear()--清空公会事件
    helpDefendVoApi:clear()--清空协防
    allianceFubenVoApi:clear()--军团副本
    allianceWarRecordVoApi:clear()--军团战战报
    allianceShopVoApi:clear()
    arenaVoApi:clear()--军事演习
    friendVoApi:clear()
    vipVoApi:clear()
    if newGuidMgr then
        newGuidMgr:clear()
        newGuidMgr.isGuiding=false
    end
    if otherGuideMgr~=nil then
        otherGuideMgr:clear()
    end
    shopVoApi:clear()
    if pushController then
       pushController:clear()
    end
    
    serverWarPersonalVoApi:clear()
    playerVoApi:clear()
    heroVoApi:clear()
    serverWarTeamVoApi:clear()
    if friendMailVoApi then
       friendMailVoApi:clear()
    end
    expeditionVoApi:clear()
    dailyActivityVoApi:clear()
    if G_phasedGuideOnOff() then
        touchScene:clear()
        phasedGuideMgr:clear()
    end
    boomVoApi:clear()
    nearSearchVoApi:clear()
    localWarVoApi:clear()
    superEquipVoApi:clear()
    alienMinesEmailVoApi:clearEmails()
    alienMinesVoApi:clear() --异形矿场
    alienMinesEnemyInfoVoApi:clear()
    alienMinesReportVoApi:deleteAll()

    if allianceWar2VoApi and allianceWar2VoApi.clear then
        allianceWar2VoApi:clear()
    end

    if allianceWar2RecordVoApi and allianceWar2RecordVoApi.clear then
        allianceWar2RecordVoApi:clear()--新军团战战报
    end
    if allianceHelpVoApi and allianceHelpVoApi.clear then
        allianceHelpVoApi:clear()
    end

    if worldWarVoApi and worldWarVoApi.clear then
        worldWarVoApi:clear()
    end

    if alienWeaponTradeVoApi and alienWeaponTradeVoApi.clear then
        alienWeaponTradeVoApi:clear()
    end

    if alienWeaponExploreVoApi and alienWeaponExploreVoApi.clear then
        alienWeaponExploreVoApi:clear()
    end

    if alienWeaponTradeReportVoApi and alienWeaponTradeReportVoApi.clear then
        alienWeaponTradeReportVoApi:clear()
    end

    if alienWeaponRobReportVoApi and alienWeaponRobReportVoApi.clear then
        alienWeaponRobReportVoApi:clear()
    end

    if alienWeaponVoApi and alienWeaponVoApi.clear then
        alienWeaponVoApi:clear()
    end

    if armorMatrixVoApi and armorMatrixVoApi.clear then
        armorMatrixVoApi:clear()
    end

    if allianceFlagVoApi and allianceFlagVoApi.clear then
        allianceFlagVoApi:clear()
    end

    if allianceGiftVoApi and allianceGiftVoApi.clear then
        allianceGiftVoApi:clear()
    end

    if serverWarLocalVoApi then
        serverWarLocalVoApi:clear()
        if(serverWarLocalFightVoApi)then
            serverWarLocalFightVoApi:clear()
        end
    end

    if alienWeaponStoneVoApi and alienWeaponStoneVoApi.clear then
        alienWeaponStoneVoApi:clear()
    end

    if planeVoApi and planeVoApi.clear then
        planeVoApi:clear()
    end

    if planeOverLoadVoApi and planeOverLoadVoApi.clear then
        planeOverLoadVoApi:clear()
    end

    if planeZjgxVoApi and planeZjgxVoApi.clear then
        planeZjgxVoApi:clear()
    end

    if specialActivityVoApi and specialActivityVoApi.clear then
        specialActivityVoApi:clear()
    end

    if serverCompetitionVoApi and serverCompetitionVoApi.clear then
        serverCompetitionVoApi:clear()
    end

    if tenderVoApi and tenderVoApi.clear then
        tenderVoApi:clear()
    end

    if warStatueVoApi and warStatueVoApi.clear then
        warStatueVoApi:clear()
    end

    if oceanExpeditionVoApi and oceanExpeditionVoApi.clear then
        oceanExpeditionVoApi:clear()
    end

    if bestMixerVoApi and bestMixerVoApi.clear then
        bestMixerVoApi:clear()
    end

    if greatRouteVoApi and greatRouteVoApi.clear then
        greatRouteVoApi:clear()
    end

    if ybtzVoApi and ybtzVoApi.clear then
        ybtzVoApi:clear()
    end

    if spyVoApi and spyVoApi.clear then
        spyVoApi:clear()
    end

    if unionDrillVoApi and unionDrillVoApi.clear then
        unionDrillVoApi:clear()
    end

    if alienArmsVoApi and alienArmsVoApi.clear then
        alienArmsVoApi:clear()
    end

    if redEquipVoApi and redEquipVoApi.clear then
        redEquipVoApi:clear()
    end

    if miniGameVoApi and miniGameVoApi.clear then
        miniGameVoApi:clear()
    end

    if boatRaceVoApi and boatRaceVoApi.clear then
        boatRaceVoApi:clear()
    end

    if boatSkinVoApi and boatSkinVoApi.clear then
        boatSkinVoApi:clear()
    end

    if eliteShipVoApi and eliteShipVoApi.clear then
        eliteShipVoApi:clear()
    end

    if armyGatherVoApi and armyGatherVoApi.clear then
        armyGatherVoApi:clear()
    end

    if domainTechVoApi and domainTechVoApi.clear then
        domainTechVoApi:clear()
    end

    if supplyShopVoApi and supplyShopVoApi.clear then
        supplyShopVoApi:clear()
    end

    if infoStationVoApi and infoStationVoApi.clear then
        infoStationVoApi:clear()
    end

    if kxdlljTDVoApi and kxdlljTDVoApi.clear then
        kxdlljTDVoApi:clear()
    end

    if platWarVoApi and platWarVoApi.clear then
        platWarVoApi:clear()
    end

    if armyUniformVoApi and armyUniformVoApi.clear then
        armyUniformVoApi:clear()
    end

    if armyUniformTechVoApi and armyUniformTechVoApi.clear then
        armyUniformTechVoApi:clear()
    end
    
    if defenceEnemyVoApi and defenceEnemyVoApi.clear then
        defenceEnemyVoApi:clear()
    end

    if omegaTeamVoApi and omegaTeamVoApi.clear then
        omegaTeamVoApi:clear()
    end

    if receiverewardVoApi and receiverewardVoApi.clear then
        receiverewardVoApi:clear()
    end

    if armyFormationVoApi and armyFormationVoApi.clear then
        armyFormationVoApi:clear()
    end

    if coordinationCommandVoApi and coordinationCommandVoApi.clear then
        coordinationCommandVoApi:clear()
    end

    if shipArcVoApi and shipArcVoApi.clear then
        shipArcVoApi:clear()
    end

    if entropyVoApi and entropyVoApi.clear then
        entropyVoApi:clear()
    end

    if heroCollegeVoApi and heroCollegeVoApi.clear then
        heroCollegeVoApi:clear()
    end

    if serverSeaWarTeamVoApi and serverSeaWarTeamVoApi.clear then
        serverSeaWarTeamVoApi:clear()
    end

    if kingBattleVoApi and kingBattleVoApi.clear then
        kingBattleVoApi:clear()
    end

    if mechaGameVoApi and mechaGameVoApi.clear then
        mechaGameVoApi:clear()
    end

    if dockRefitVoApi and dockRefitVoApi.clear then
        dockRefitVoApi:clear()
    end

    if blueCaveVoApi and blueCaveVoApi.clear then
        blueCaveVoApi:clear()
    end

    if narrowBattleVoApi and narrowBattleVoApi.clear then
        narrowBattleVoApi:clear()
    end

    -- 清理所有模块的部队信息
    G_clearAllTroops()
    
    self.expeditionSwitch=0
    G_isStoryAutoHero=false
    G_isAtkAutoHero=false
    self.dailychoice=0
    self.isPay1Open=0
    self.isAndroidPay=0

    --漂浮物
    self.floater = 0 -- 开关
    if floaterApi then
        floaterApi:clear()--清理漂浮物数据
    end
    self.isCheckCode=0
    
    self.chatLimit=0--聊天限制等级
    
    self.register = 0
    self.auth = 0
    self.raid = 0

    self.fubenOneKeySwitch = 0 -- 军团副本一键领取
    self.nightSceneSwitch = 0 -- 夜景开关
    self.rechargeNewUI=0--新充值界面UI
    self.chatNewUI = 0 --新版聊天
    self.elitePointSwitch = 0 -- 精英关卡的开关
    self.elitePointRaid = 0 -- 精英关卡扫荡的开关
    self.lockEmail = 0 --邮件锁定开关
    self.isCheckVersion=0
    self.banhao = 0--板报版本开关
    self.autonote = 0--GM公告自动弹板
    G_noteIsShow = nil -- 弹板标记
    G_mainBaseShowLED = nil -- 指挥中心LED重置
    if rewardCenterVoApi then
        rewardCenterVoApi:clear()
    end
    
    self.oneKeyDonateSwitch = 0 -- 军团科技 一键捐献开关

    self.emailLimit = 0 -- 限制发送邮件等级
    self.allianceNew = 0--新军团面板
    if dimensionalWarVoApi and dimensionalWarVoApi.clear then
        dimensionalWarVoApi:clear()
    end
    self.newGuid = 0--新版新手引导
    self.isNamed = nil
    if self.newGuidUrl then
        package.loaded[self.newGuidUrl] = nil
    end
    self.superEquipSwitch = 0
    self.sEMasterSwitch = 0
    self.seRevertSwitch = 0
    if (goldMineVoApi and goldMineVoApi.clear) then
        goldMineVoApi:clear()
    end
    if rebelVoApi and rebelVoApi.clear then
        rebelVoApi:clear()
    end
    if heroEquipVoApi then
        heroEquipVoApi:clear()
    end
    if(buildingCueMgr and buildingCueMgr.clear)then
        buildingCueMgr:clear()
    end

    googleTime=0
    if G_isSendAchievementToGoogleNew() then
        require "luascript/script/game/newguid/achievements"
        achievements:clearAll()
    end
    G_versionMigrateIsShow = nil

    self.thirdPay=0
    self.thirdPayLimit={}

    if powerGuideVoApi then
        powerGuideVoApi:clear()
    end

    self.harmoneyFuncCfg = {}
    self.harmonyversion=0
    self.chatHttpEncrypt=0
    self.getRNRegisterReward = 0
    self.getRNRegisterReward2 = 0
    self.rnRegisterSwitch = 0
    self.rnRegisterAutoSwitch = 0

    if killRaceVoApi and killRaceVoApi.clear then
        killRaceVoApi:clear()
    end
    self.redGiftSwitch = 0
    self.accessoryMUpSwitch = 0

    if ladderVoApi then
        ladderVoApi:clear()
    end
    self.storyOptimizeSwitch = 0
    self.newGuidSwitch = 0
    self.newGuidStorySwitch = 0
    self.storyGuidSwitch = 0
    if allianceDomainVoApi then
        allianceDomainVoApi:clear()
    end
    self.movgaGM=0

    self.cfgstrongversion=0
    self.strongversion=0
    self.versionreward = {}
    self.versioncount = 0
    self.versionlevel = 0
    self.gameversion = 0
    self.shenheRate = 0

    if allShopVoApi and allShopVoApi.clear then
        allShopVoApi:clear()
    end
    self.sqhxBuff={}
    self.allBuff={}
    self.ministerBuff={}
    self.minister=0
    self.hglx=0
    self.ltkg=0
    self.playnum = 0
    self.fleetgo = 0
    self.funmerge=0--功能整合开关
    self.checkfunmerge=false
    if achievementVoApi and achievementVoApi.clear then
        achievementVoApi:clear()
    end
    if littleHelperVoApi and littleHelperVoApi.clear then
        littleHelperVoApi:clear()
    end
    if medalVoApi and medalVoApi.clear then
        medalVoApi:clear()
    end
    if invaderVoApi and invaderVoApi.clear then
        invaderVoApi:clear()
    end
    if tacticalVoApi and tacticalVoApi.clear then
        tacticalVoApi:clear()
    end
    if zjtzVoApi and zjtzVoApi.clear then
        zjtzVoApi:clear()
    end
    if championshipWarVoApi and championshipWarVoApi.clear then
        championshipWarVoApi:clear()
    end
    if baseSkinVoApi and baseSkinVoApi.clear then
        baseSkinVoApi:clear()
    end
    if baseWallVoApi and baseWallVoApi.clear then
        baseWallVoApi:clear()
    end
    if aiShopVoApi then
        aiShopVoApi:clear()
    end
    if signTotalVoApi then
        signTotalVoApi:clear()
    end
    if chapterTaskVoApi then
        chapterTaskVoApi:clear()
    end
    if peakArenaVoApi then
        peakArenaVoApi:clear()
    end
    if sceneController then
        sceneController.curIndex = 1
    end
    if crossDrillVoApi then
        crossDrillVoApi:clear()
    end
    self.isShowRecruit=false
    self.recruitData={}
    self.recruit=0
    G_warTactics={}
    if acJblbVoApi then
        acJblbVoApi:clear()
    end
    self.sxrpg=0
    self.sxrpgopen=false
    self.mergenew=0
    if xxlMag then
        xxlMag:ins():dispose()
    end
    hcgcVoApi:disPose()
    if acZqjlVoApi then
        acZqjlVoApi:disPose()
    end
    self.AITroopsSwitch=0
    self.towerDefence=0
    if aiTroopsVoApi and aiTroopsVoApi.clear then
        aiTroopsVoApi:clear()
    end
    if AITroopsFleetVoApi and AITroopsFleetVoApi.clear then
        AITroopsFleetVoApi:clear()
    end
    warAirShipTroopsVoApi:clear()
    warAirShipVoApi:clear()

    if acHygdVoApi then
        acHygdVoApi:clear()
    end

    if warTaleVoApi and warTaleVoApi.dispose then
        warTaleVoApi:dispose()
    end

    if seaDrillWarVoApi and seaDrillWarVoApi.clear then
        seaDrillWarVoApi:clear()
    end

    if mechaVoApi and mechaVoApi.clear then
        mechaVoApi:clear()
    end

    if mechaTroopsVoApi and mechaTroopsVoApi.clear then
        mechaTroopsVoApi:clear()
    end

    if warTechVoApi and warTechVoApi.clear then
        warTechVoApi:clear()
    end

    if tradeWarVoApi and tradeWarVoApi.clear then
        tradeWarVoApi:clear()
    end

    if requestQueueVoApi and requestQueueVoApi.clear then
        requestQueueVoApi:clear()
    end

    if trioWarVoApi and trioWarVoApi.clear then
        trioWarVoApi:clear()
    end

    if baseMoveVoApi and baseMoveVoApi.clear then
        baseMoveVoApi:clear()
    end

    if relicVoApi and relicVoApi.clear then
        relicVoApi:clear()
    end

    if warLandVoApi and warLandVoApi.clear then
        warLandVoApi:clear()
    end
    
    self.chatNewUI2=0 --新版聊天UI第二版-
    self.canChat=0--是否禁言

    G_speedUpSmallDialog = nil -- 建筑加速小面板 清空
    self.noteSp=nil
    self.noteTb=nil
    self.noteLb=nil
    self.chatTotalNumTb={300,300,300}
    self.gerEventLogTb={}
    self.supplyShop=0
    self.ulimit={0,0}
    G_httpAsynQueue = {}

    G_rGameTmpPid = ""
    G_rGameTmpPwd = ""
    G_tmpRebindUserName = nil
    G_tmpRebindPassWord = nil
    G_isDeleteAccount = nil

    -- 代码在此之前加
    loginScene:stopTick()
    loginScene:showLoginScene(true)

    G_chatMsgQueue_ohos = nil
end

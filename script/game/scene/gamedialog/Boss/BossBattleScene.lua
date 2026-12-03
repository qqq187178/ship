BossBattleScene={
  container,
  l_container,
  r_container,
  l_grossLayer,    --草地1层
  l_traceLayer,    --痕迹2层
  l_shellLayer,    --子弹效果4层
  l_bombLayer,    --爆炸效果5层
  r_grossLayer,    --草地1层
  r_traceLayer,    --痕迹2层
  r_shellLayer,    --子弹效果5层
  r_bombLayer,    --爆炸效果5层
  r_tankLayer,    --右边坦克3层
  l_tankLayer,    --左边坦克3层
  topLayer, --UI下一层，静止层
  allT1={},
  allT2={},
  tickIndex=1,
  leftPlayerSp,
  rightPlayerSp,
  VSp, --字母V
  SSp, --字母S
  scheIndex,
  battleData,
  hhLb, --显示回合文本框
  hhSp, --回合原件
  playerData, --战斗玩家信息
  hhNum=1, --回合数
  lFireIndex=1, --左边开炮的坦克索引
  rFireIndex=1, --右边开炮的坦克索引
  nextFire=0, --下一次开火的是哪边的坦克  1:左边 2:右边
  fireIndex, --开火索引（用于检索后台返回的数据）
  fireIndexTotal, --开火索引总数
  startFire=false,
  fireTimer, --战斗开火计时器
  isBattleEnd=false,
  battleReward,
  battleAcReward,
  battlePaused=false,
  isBattleing=false,
  zwTickIndex=0,
  zwTreeTb={4,2,3,1},
  isAttacker,
  isReport,	--是否是战报回放
  isFuben, --是否是军团副本
  isWin,  --是否胜利(攻击者)
  leftMovDis=ccp(-687,-342),
  rightMovDis=ccp(690,342),
  
  --地图震动相关
  l_isShakeing=false,
  r_isShakeing=false,
  l_ShakeStTime=0, --左边震动开始时间
  r_ShakeStTime=0, --右边震动开始时间
  fastTickIndex=0,
  --
  
  endBtnItem=nil,--跳过按钮
  endBtnItemMenu=nil,
  
  resultStar=1,
  serverWarType=nil,
  serverWarTeam=nil,
  heroSpTb={},
  heroData=nil,
  isShowHero=false,
  firstValue1=1000,
  firstValue2=1000,
  
  is10074Skill=false, --10074 坦克技能专用
  is10094Skill=false, --10074 坦克技能专用
  spcSkill=nil, --特殊技能，为了异性科技加的
  require "luascript/script/game/scene/tank/tank",
}

function BossBattleScene:initHeroSp()
    
    for k,v in pairs(self.allT1) do
      if self.heroData~=nil and self.heroData[1]~=nil and self.heroData[1][k]~=nil and self.heroData[1][k]~="" then
         local heroVo=Split(self.heroData[1][k],"-")
         local heroSp=heroVoApi:getHeroIcon(heroVo[1],heroVo[3])
         table.insert(self.heroSpTb,heroSp)
         heroSp:setScale(0.3)
         heroSp:setAnchorPoint(ccp(0.5,0))
         if k==1 or k==2 or k==3 then
            heroSp:setPosition(ccp(v.sprite:getContentSize().width/2-50,v.sprite:getContentSize().height-5))
         else
            heroSp:setPosition(ccp(v.sprite:getContentSize().width/2-20,v.sprite:getContentSize().height-5))
         end
         v.sprite:addChild(heroSp)
         heroSp:setVisible(false)
      end
    end

    for k,v in pairs(self.allT2) do
      if self.heroData~=nil and self.heroData[2]~=nil and self.heroData[2][k]~=nil and self.heroData[2][k]~="" then
         local heroVo=Split(self.heroData[2][k],"-")
         local heroSp=heroVoApi:getHeroIcon(heroVo[1],heroVo[3])
         table.insert(self.heroSpTb,heroSp)
         heroSp:setScale(0.3)
         heroSp:setAnchorPoint(ccp(0.5,0))
         heroSp:setPosition(ccp(v.sprite:getContentSize().width/2,v.sprite:getContentSize().height))
         v.sprite:addChild(heroSp)
         heroSp:setVisible(false)
         
      end
    end


    local function showInfo()
      if self.isShowHero==false then
         for k,v in pairs(self.heroSpTb) do
           v:setVisible(true)
         end
         self.isShowHero=true
      else
         for k,v in pairs(self.heroSpTb) do
           v:setVisible(false)
         end
         self.isShowHero=false
      end

    end
    local infoItem = GetButtonItem("heroBtn1.png","heroBtn2.png","heroBtn1.png",showInfo,11,nil,nil)
    infoItem:setAnchorPoint(ccp(0,0))
    local infoBtn = CCMenu:createWithItem(infoItem);
    infoBtn:setAnchorPoint(ccp(0,0))
    infoBtn:setPosition(ccp(20,20))
    infoBtn:setTouchPriority(-281);
    self.container:addChild(infoBtn,3);

    local fSp1=CCSprite:createWithSpriteFrameName("positiveHead.png")
    fSp1:setPosition(ccp(120,20))
    self.leftPlayerSp:addChild(fSp1)
    fSp1:setScale(0.7)

    local fSp2=CCSprite:createWithSpriteFrameName("positiveHead.png")
    fSp2:setPosition(ccp(self.rightPlayerSp:getContentSize().width-120,20))
    self.rightPlayerSp:addChild(fSp2)
    fSp2:setScale(0.7)


    local leftPlayerLb1=GetTTFLabel(self.firstValue2,25)
    leftPlayerLb1:setAnchorPoint(ccp(0,0.5))
    leftPlayerLb1:setPosition(ccp(fSp1:getContentSize().width+3,fSp1:getContentSize().height/2))
    fSp1:addChild(leftPlayerLb1)

    local leftPlayerLb2=GetTTFLabel(self.firstValue1,25)
    leftPlayerLb2:setAnchorPoint(ccp(1,0.5))
    leftPlayerLb2:setPosition(ccp(-3,fSp2:getContentSize().height/2))
    fSp2:addChild(leftPlayerLb2)

end

function BossBattleScene:init()
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ship/tankRestraint.plist")
    
    local function tick()
         self:tick()
    end
    local size=G_VisibleSize
    self.scheIndex=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(tick,0,false)
    self.container=CCLayer:create()
    self.leftPlayerSp=CCSprite:createWithSpriteFrameName("VS_leftInfo.png")
    self.rightPlayerSp=CCSprite:createWithSpriteFrameName("VS_leftInfo.png")
    self.rightPlayerSp:setFlipX(true)



    self.leftPlayerSp:setAnchorPoint(ccp(0,0))
    self.rightPlayerSp:setAnchorPoint(ccp(0,0))
    
    self.leftPlayerSp:setPosition(ccp(0,size.height-self.leftPlayerSp:getContentSize().height))
    self.rightPlayerSp:setPosition(ccp(size.width-self.rightPlayerSp:getContentSize().width,size.height-self.rightPlayerSp:getContentSize().height))
    --战斗双方信息显示
       local leftPName,rightPName
       if tonumber(self.playerData[2][1])==nil or tonumber(self.playerData[2][1])>6 then
           leftPName=self.playerData[2][1]
           if tonumber(leftPName)~=nil then
              leftPName=arenaVoApi:getNpcNameById(tonumber(leftPName))
           end
       else
           leftPName=getlocal("world_island_"..self.playerData[2][1])
       end
       if tonumber(self.playerData[1][1])==nil or tonumber(self.playerData[1][1])>6 then
           rightPName=self.playerData[1][1]
           if tonumber(rightPName)~=nil then
              rightPName=arenaVoApi:getNpcNameById(tonumber(rightPName))
           end
       else
           rightPName=getlocal("world_island_"..self.playerData[1][1])
       end
       local nameHeight = 75
       if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
            nameHeight = 65
        end

        if self.playerUid1~=nil and self.playerUid1==0 then
           rightPName=getlocal(rightPName)
        end
        if self.playerUid2~=nil and self.playerUid2==0 then
           leftPName=getlocal(leftPName)
        end

       local leftPlayerLb=GetTTFLabel(leftPName,25)
       leftPlayerLb:setAnchorPoint(ccp(0,1))
       leftPlayerLb:setPosition(ccp(25,nameHeight))
       self.leftPlayerSp:addChild(leftPlayerLb)
       local rightPlayerLb=GetTTFLabel(rightPName,25)
       rightPlayerLb:setAnchorPoint(ccp(1,1))
       rightPlayerLb:setPosition(self.rightPlayerSp:getContentSize().width-25,nameHeight)
       self.rightPlayerSp:addChild(rightPlayerLb)
       
       local leftPlayerLvLb=GetTTFLabel(G_LV()..self.playerData[2][2],20)
       leftPlayerLvLb:setAnchorPoint(ccp(0,1))
       leftPlayerLvLb:setPosition(ccp(25,28))
       self.leftPlayerSp:addChild(leftPlayerLvLb)
       local rightPlayerLvLb=GetTTFLabel(G_LV()..self.playerData[1][2],20)
       rightPlayerLvLb:setAnchorPoint(ccp(1,1))
       rightPlayerLvLb:setPosition(self.rightPlayerSp:getContentSize().width-25,28)
       self.rightPlayerSp:addChild(rightPlayerLvLb)
    --
    self.container:addChild(self.leftPlayerSp,10)
    self.container:addChild(self.rightPlayerSp,10)
    self.container:setTouchEnabled(true)
    self.container:setBSwallowsTouches(true) --屏蔽底层响应
    self.container:setTouchPriority(-81)
    self.container:setContentSize(G_VisibleSize)
    
    self.r_container=CCLayer:create()
    self.l_container=CCLayer:create()
    self.r_traceLayer=CCLayer:create() 
    self.l_traceLayer=CCLayer:create() 
    self.r_tankLayer=CCLayer:create()
    self.l_tankLayer=CCLayer:create()
    self.r_shellLayer=CCLayer:create()
    self.l_shellLayer=CCLayer:create()
    self.r_bombLayer=CCLayer:create()
    self.l_bombLayer=CCLayer:create()
    self.topLayer=CCLayer:create()
    
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.r_grossLayer=CCSprite:create(self.bgName2);
    self.r_grossLayer:setContentSize(CCSizeMake(1475,1207))
    self.r_grossLayer:setScale(1.44)
    self.r_grossLayer:setAnchorPoint(ccp(0,0))
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    self.r_grossLayer:setAnchorPoint(ccp(0,0))
    self.r_grossLayer:setPosition(ccp(size.width-self.r_grossLayer:getContentSize().width,size.height-self.r_grossLayer:getContentSize().height));
    

    self.r_container:addChild(self.r_grossLayer,1) --右边草地层,1需要移动效果
    self.r_container:addChild(self.r_traceLayer,2) --右边痕迹层,2
    self.r_container:addChild(self.r_tankLayer,3) --右边坦克层,3
    self.r_container:addChild(self.r_shellLayer,4) --右边子弹层
    self.r_container:addChild(self.r_bombLayer,5) --右边爆炸效果层
    
    self.container:addChild(self.r_container,1)
    
    
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(size.width,size.height*0.8))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,0)
    local stencil=CCDrawNode:getAPolygon(size,0.25,0.7)
    clipper:setStencil(stencil) --遮罩
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    --self.l_grossLayer = CCSprite:create("scene/r1.jpg");
    


    
     self.l_grossLayer = CCSprite:create(self.bgName1);
     self.l_grossLayer:setContentSize(CCSizeMake(1459,1158))
     self.l_grossLayer:setScale(1.425)
     self.l_grossLayer:setAnchorPoint(ccp(0,0))



    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.l_grossLayer:setAnchorPoint(ccp(0,0));
    self.l_grossLayer:setPosition(ccp(0,0));
    
    self.l_container:addChild(self.l_grossLayer,1) --左边草地层,1需要移动效果
    self.l_container:addChild(self.l_traceLayer,2) --左边痕迹层,2
    self.l_container:addChild(self.l_tankLayer,3) --左边添加坦克层
    self.l_container:addChild(self.l_shellLayer,4) --左边子弹层
    self.l_container:addChild(self.l_bombLayer,5) --左边爆炸效果层
    self.topLayer:setAnchorPoint(ccp(0,0))
    self.container:addChild(self.topLayer,9)
    clipper:addChild(self.l_container); --被遮罩
    self.container:addChild(clipper,1)
    sceneGame:addChild(self.container,5)
    
    local ang=math.atan2((size.height*0.25-size.height*0.7),(size.width-0))*180/3.1415;
    local fj=CCSprite:createWithSpriteFrameName("VSBarbedWire-.png")
    self.container:addChild(fj,15)
    fj:setAnchorPoint(ccp(0.5,0.5))
    fj:setPosition(ccp(size.width/2,size.height/2-25))
    fj:setScaleY(1)
    fj:setRotation(-ang)
    --隐藏面板
    storyScene:setHide(false)
    if storyScene.checkPointDialog[1]~=nil then
        storyScene.checkPointDialog[1]:setHide()
    end
    if allianceFubenScene then
        allianceFubenScene:setHide()
    end

    for k,v in pairs(base.commonDialogOpened_WeakTb) do
          v:setDisplay(false) --隐藏所有commonDialog面板
    end
    for k,v in pairs(G_SmallDialogDialogTb) do
        if v and v.setDisplay then
            v:setDisplay(false) --隐藏所有smallDialog面板
        end
    end
    
    --


    self:moveMap()  --地图移动
    
    self:vsMoveAction() --VS 动画
    
    local function showEndBtn()

		--[[
        local endBtn=LuaCCSprite:createWithSpriteFrameName("closeBtn.png",endFunc)
        endBtn:setTouchPriority(-103)
        endBtn:setIsSallow(true)
        endBtn:setAnchorPoint(ccp(0,0))
        self.container:addChild(endBtn,15)
        endBtn:setPosition(ccp(size.width-100,20))
		]]


        if self.isBattleEnd==false then
            self.endBtnItemMenu:setPosition(ccp(size.width-self.endBtnItem:getContentSize().width,20))
        end
    end
        
        local function endFunc()
            PlayEffect(audioCfg.mouseClick)
            if self.isBattleEnd==false then
                if self.fireTimer~=nil then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
                end
                self.isBattleEnd=true
                self:showResuil()
            end
        end

        self.endBtnItem = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",endFunc,nil,getlocal("skipPlay"),30)
		    self.endBtnItem:setPosition(0,0)
		    self.endBtnItem:setAnchorPoint(CCPointMake(0,0))
		    self.endBtnItemMenu = CCMenu:createWithItem(self.endBtnItem)

        if newGuidMgr.curStep==3 or newGuidMgr.curBMStep==3 then
            self.endBtnItemMenu:setTouchPriority(-322)
        else
            self.endBtnItemMenu:setTouchPriority(-203)
        end
        

		    self.endBtnItemMenu:setPosition(ccp(size.width-self.endBtnItem:getContentSize().width+10000,20))
        self.container:addChild(self.endBtnItemMenu,15)


        local ccdelay=CCDelayTime:create(self.isReport==true and 0 or 3)
        local  ffunc=CCCallFuncN:create(showEndBtn)
        local  fseq=CCSequence:createWithTwoActions(ccdelay,ffunc)
        self.container:runAction(fseq)
end

--初始化后台返回的战斗数据
function BossBattleScene:initData(data)
    -- 保存初始化数据，用于重播战斗
    self.initialData = data
    self.isBattleing=true
    
    if data.isInAllianceWar then
        self.bgName1="scene/cityR1_mi.jpg"
        self.bgName2="scene/cityR2_mi.jpg"
    else
        self.bgName1="scene/r1_mi.jpg"
        self.bgName2="scene/r2_mi.jpg"
    end
    --[[
    ]]
    --local retTb={}
    --local t1={[1]={1,10},[2]={1,10},[3]={1,10},[4]={1,20},[5]={1,20},[6]={1,20}}
    --local t2={[1]={1,10},[2]={1,20},[3]={1,10},[4]={1,20},[5]={1,10},[6]={1,20}}
    --数据顺序  p {右边}，{左边}   d:{{第一炮扣血量-剩余坦克数量,第二炮扣血量-剩余坦克数量,....},{第一炮扣血量-剩余坦克数量,第二炮扣血量-剩余坦克数量,....}} 双方有多少个坦克开过炮就有多少条数据记录,如果此次攻击被攻击坦克数量没有减少可以不返回”剩余坦克数量,“（即 --剩余坦克数量）
     --[[
     retTb={p={{"帝国舰队",3,0},{"坦克英雄",16,1}},t={t1,t2},d={{"23-5-1"},{"21-6"},{"0"},{"23-0"},{"23-1"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-5"},{"23-0"},{"23-5"},{"23-0"},{"23-0"},{"23-5"},{"23-5"},{"23-5"},{"25-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"},{"23-5"}},r={"1002-3","1104-5"}}
     ]]
     --retTb={p={{"帝国舰队",3,0},{"坦克英雄",16,1}},t={t1,t2},d={{"23-5-1","23-5-1","23-5-1"},{"21-6","21-6","21-6"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"},{"23-5-1","23-5-1","23-5-1"}},r={"1002-3","1104-5"}}
    
    --击杀炮头
    if data.destoryPaotou then
      self.destoryPaotou=data.destoryPaotou
    end
    if self.destoryPaotou ==nil then
      self.destoryPaotou={}
    end
    if data.data.worldboss.boss then
      self.bossDamage=data.data.worldboss.boss[5]-(data.data.worldboss.boss[2]-data.data.worldboss.boss[3])
    end
    if self.bossDamage==nil then
      self.bossDamage=0
    end
    --retTb=data
    --是否是军团副本
    self.isFuben=data.isFuben
    if self.isFuben==nil then
        self.isFuben=false
    end
    --是否是战报回放
    self.isReport=data.isReport
	if self.isReport==nil then
		self.isReport=false
	end
    self.isAttacker=data.isAttacker
	if self.isAttacker==nil then
		self.isAttacker=true
	end
    self.serverWarTeam=data.serverWarTeam
    self.serverWarType=data.serverWarType
    -- self.isWin=data.data.report.w
    --self.battleData=data.data.report.d
    self.battleData=(data.data.report.d.ab==nil and data.data.report.d or data.data.report.d.d)
    self.spcSkill=data.data.report.d.ab
    
    --[[
    local spcSkill=data.data.report.d.ab
    rhskill={}
    lhskill={}
    if spcSkill~=nil then
         for kk,vv in pairs(spcSkill[1]) do
                  if vv.h~=nil then

                  end
         end
    
    end
    ]]


    table.insert(self.battleData,{"999999-0","999999-0","999999-0","999999-0","999999-0","999999-0"})


    local t1={[2]={"a99999",1}}
    local t2={[1]={"a10001",10},[2]={"a10006",10},[3]={"a10016",10},[4]={"a10026",20},[5]={"a10036",20},[6]={"a10005",20}}
    local retb={p={{"帝国舰队",3,0},{"坦克英雄",16,1}},t={t1,t2},d={{"23-1-1"},{"23-1-1","23-1-1","23-1-1"},{"23-1-1"},{"23-1-1","23-1-1"},{"23-1-1","23-1-1","23-1-1","23-1-1","23-1-1","23-1-1"},{"23-1-1","23-1-1","23-1-1"},{"0","0","0","0","0","0"},{"23-1-1"},{"23-1-1","23-1-1","23-1-1"},{"23-1-1"},{"23-1-1","23-1-1"},{"23-1-1","23-1-1","23-1-1","23-1-1","23-1-1","23-1-1"},{"23-1-1","23-1-1","23-1-1"},{"100-0-1","100-0-1","100-0-1","100-0-1","100-0-1","100-0-1"}},r={"1002-3","1104-5"}}

    
    -- table.insert(retb,{"@"})
    -- table.insert(retb,{"20-1","32-4","3-2"})
    -- for k,v in pairs(self.battleData) do
    --     table.insert(retb,v)
    -- end
    
    -- self.battleData=retb.d

    
            -- print("战斗数据",self.battleData)
            -- for k,v in pairs(self.battleData) do
            --     print("新战斗",k,v)
            --     for kk,vv in pairs(v) do
            --         print("新战斗====",kk,vv)
            --     end
            -- end
    
    self.playerData=data.data.report.p
    self.battleReward=data.data.report.r
    self.heroData=data.data.report.h
    self.addResPathTb={}

    -- self.battleData=retb.d
    -- self.playerData=retb.p
    -- self.battleReward=retb.r
    -- data.data.report.t=retb.t
    data.data.report.p[1]={getlocal("BossBattle_title"),BossBattleVoApi:getBossLv(),0,0}
    data.data.report.t[1]=t1

    if platCfg.platCfgNewWayAddTankImage then
      for k,v in pairs(data.data.report.t[1]) do
        if v[1] then
           local tid = tonumber(RemoveFirstChar(v[1]))
           self:addRes(tid)
        end
      end
      for k,v in pairs(data.data.report.t[2]) do
        if v[1] then
           local tid = tonumber(RemoveFirstChar(v[1]))
           self:addRes(tid)
        end
      end
    end


    -- if self.playerData[1][4]~=nil then
    --   self.firstValue1=self.playerData[1][4]
    -- end
    -- if self.playerData[2][4]~=nil then
    --   self.firstValue2=self.playerData[2][4]
    -- end
    -- if self.playerData[1][5]~=nil then
    --   self.playerUid1=self.playerData[1][5]
    -- end
    -- if self.playerData[2][5]~=nil then
    --   self.playerUid2=self.playerData[2][5]
    -- end
	  if data.data.report.acaward then
   		 self.battleAcReward=data.data.report.acaward
	  end
    self.resultStar=data.data.report.star
    self:startBattle(data.data.report.t[1],data.data.report.t[2])



end

function BossBattleScene:addRes(tid)
  local tid= GetTankOrderByTankId(tid)
  local str = "boatImage/boat/boat"..tid.."Image.plist"
  local str2 = "boatImage/boat/boat"..tid.."Image.pvr.ccz"

  local tb = {str,str2}
  table.insert( self.addResPathTb, tb )
  CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile(str)

end

function BossBattleScene:removeRes()
  if self.addResPathTb and SizeOfTable(self.addResPathTb)>0 then
    for k,v in pairs(self.addResPathTb) do
      CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile(v[1])
      CCTextureCache:sharedTextureCache():removeTextureForKey(v[2])
    end
  end
end

--派坦克出战 t1:右上角  t2:左下角   格式:{[1]={1,13},[3]={2,190},[4]={3,56}}  {[位置索引]={船类型编号1-20,船数量}}
function BossBattleScene:startBattle(t1,t2)
    self:init()
    for k=1,6 do
        if t1[k]~=nil and #t1[k]>0 then
            if t1[k][2]>0 then
                local tankSp=tank:new(t1[k][1],-1,k,1,false,self)
                self.allT1[k]=tankSp
            else
                local tankSp=tank:new("a99999",-1,k,1,true,self)
                self.allT1[k]=tankSp
            end
        else
                local tankSp=tank:new("a99999",-1,k,1,true,self)
                self.allT1[k]=tankSp

        end
        if t2[k]~=nil and  #t2[k]>0 then
            if t2[k][2]>0 then
                local tankSp=tank:new(t2[k][1],t2[k][2],k,2,false,self,nil,self.initialData)
                self.allT2[k]=tankSp
            else
                local tankSp=tank:new("a10001",1,k,2,true,self)
                self.allT2[k]=tankSp
            end
        else
                local tankSp=tank:new("a10001",1,k,2,true,self)
                self.allT2[k]=tankSp
            
        end
        
    end

    if base.heroSwitch==1 then
        self:initHeroSp()
    end
    

end
function BossBattleScene:moveMap()
    local size=G_VisibleSize
    local function reSetLeft()
        self.l_grossLayer:stopAllActions()
        self.l_grossLayer:setPosition(ccp(0,0))
        local  leftFunc=CCCallFuncN:create(reSetLeft);
        --local  leftMoveTo=CCMoveTo:create(7, ccp(-686,-319))
        local  leftMoveTo=CCMoveTo:create(7, ccp(self.leftMovDis.x,self.leftMovDis.y))
        local leftseq=CCSequence:createWithTwoActions(leftMoveTo,leftFunc)
        self.l_grossLayer:runAction(leftseq) 
    end
    local  leftFunc=CCCallFuncN:create(reSetLeft);
    --local  leftMoveTo=CCMoveTo:create(7, ccp(-686,-319))
    local  leftMoveTo=CCMoveTo:create(7, ccp(self.leftMovDis.x,self.leftMovDis.y))
    local leftseq=CCSequence:createWithTwoActions(leftMoveTo,leftFunc)
    self.l_grossLayer:runAction(leftseq) 

    local function reSetRight()
        self.r_grossLayer:stopAllActions()
        self.r_grossLayer:setPosition(ccp(size.width-self.r_grossLayer:getContentSize().width,size.height-self.r_grossLayer:getContentSize().height))
            local  rightFunc=CCCallFuncN:create(reSetRight)
        local rightMoveTo=CCMoveTo:create(6, ccp(size.width-self.r_grossLayer:getContentSize().width+self.rightMovDis.x,size.height-self.r_grossLayer:getContentSize().height+self.rightMovDis.y))
        local rightseq = CCSequence:createWithTwoActions(rightMoveTo,rightFunc)
        self.r_grossLayer:runAction(rightseq)
    end
    local  rightFunc=CCCallFuncN:create(reSetRight);
    local rightMoveTo=CCMoveTo:create(6, ccp(size.width-self.r_grossLayer:getContentSize().width+self.rightMovDis.x,size.height-self.r_grossLayer:getContentSize().height+self.rightMovDis.y))
    local rightseq = CCSequence:createWithTwoActions(rightMoveTo,rightFunc)
    self.r_grossLayer:runAction(rightseq)
    
    --痕迹层移动
        local function reSetLeftTrace()
            self.l_traceLayer:stopAllActions()
            local curPosX,curPosY=self.l_traceLayer:getPosition()
            local  leftTraceMoveTo=CCMoveTo:create(7, ccp(curPosX+self.leftMovDis.x,curPosY+self.leftMovDis.y))
            local  leftTraceFunc=CCCallFuncN:create(reSetLeftTrace)
            local leftTraceSeq=CCSequence:createWithTwoActions(leftTraceMoveTo,leftTraceFunc)
            self.l_traceLayer:runAction(leftTraceSeq)
        end
        local curPosX,curPosY=self.l_traceLayer:getPosition()
        local  leftTraceMoveTo=CCMoveTo:create(7, ccp(curPosX+self.leftMovDis.x,curPosY+self.leftMovDis.y))
        local  leftTraceFunc=CCCallFuncN:create(reSetLeftTrace)
        local leftTraceSeq=CCSequence:createWithTwoActions(leftTraceMoveTo,leftTraceFunc)
        self.l_traceLayer:runAction(leftTraceSeq)
        
        local function reSetRightTrace()
            self.r_traceLayer:stopAllActions()
            local curPosX,curPosY=self.r_traceLayer:getPosition()
            local  rightTraceMoveTo=CCMoveTo:create(6, ccp(curPosX+self.rightMovDis.x,curPosY+self.rightMovDis.y))
            local  rightTraceFunc=CCCallFuncN:create(reSetRightTrace)
            local rightTraceSeq=CCSequence:createWithTwoActions(rightTraceMoveTo,rightTraceFunc)
            self.r_traceLayer:runAction(rightTraceSeq)
        end
        local curPosX,curPosY=self.r_traceLayer:getPosition()
        local  rightTraceMoveTo=CCMoveTo:create(6, ccp(curPosX+self.rightMovDis.x,curPosY+self.rightMovDis.y))
        local  rightTraceFunc=CCCallFuncN:create(reSetRightTrace)
        local rightTraceSeq=CCSequence:createWithTwoActions(rightTraceMoveTo,rightTraceFunc)
        self.r_traceLayer:runAction(rightTraceSeq)
    --
        --爆炸效果层移动
        local function reSetLeftTrace()
            self.l_bombLayer:stopAllActions()
            local curPosX,curPosY=self.l_bombLayer:getPosition()
            local  leftTraceMoveTo=CCMoveTo:create(7, ccp(curPosX+self.leftMovDis.x,curPosY+self.leftMovDis.y))
            local  leftTraceFunc=CCCallFuncN:create(reSetLeftTrace)
            local leftTraceSeq=CCSequence:createWithTwoActions(leftTraceMoveTo,leftTraceFunc)
            self.l_bombLayer:runAction(leftTraceSeq)
        end
        local curPosX,curPosY=self.l_bombLayer:getPosition()
        local  leftTraceMoveTo=CCMoveTo:create(7, ccp(curPosX+self.leftMovDis.x,curPosY+self.leftMovDis.y))
        local  leftTraceFunc=CCCallFuncN:create(reSetLeftTrace)
        local leftTraceSeq=CCSequence:createWithTwoActions(leftTraceMoveTo,leftTraceFunc)
        self.l_bombLayer:runAction(leftTraceSeq)
        
        local function reSetRightTrace()
            self.r_bombLayer:stopAllActions()
            local curPosX,curPosY=self.r_bombLayer:getPosition()
            local  rightTraceMoveTo=CCMoveTo:create(6, ccp(curPosX+self.rightMovDis.x,curPosY+self.rightMovDis.y))
            local  rightTraceFunc=CCCallFuncN:create(reSetRightTrace)
            local rightTraceSeq=CCSequence:createWithTwoActions(rightTraceMoveTo,rightTraceFunc)
            self.r_bombLayer:runAction(rightTraceSeq)
        end
        local curPosX,curPosY=self.r_bombLayer:getPosition()
        local  rightTraceMoveTo=CCMoveTo:create(6, ccp(curPosX+self.rightMovDis.x,curPosY+self.rightMovDis.y))
        local  rightTraceFunc=CCCallFuncN:create(reSetRightTrace)
        local rightTraceSeq=CCSequence:createWithTwoActions(rightTraceMoveTo,rightTraceFunc)
        self.r_bombLayer:runAction(rightTraceSeq)
    --
end

function BossBattleScene:vsMoveAction()

    --VS动画
    local size=G_VisibleSize
    self.VSp=CCSprite:createWithSpriteFrameName("v.png")
    self.SSp=CCSprite:createWithSpriteFrameName("s.png")
    self.VSp:setAnchorPoint(ccp(0.5,0.5))
    self.SSp:setAnchorPoint(ccp(0.5,0.5))
    self.VSp:setPosition(ccp(-self.VSp:getContentSize().width/2,size.height/2))
    self.SSp:setPosition(ccp(size.width+self.VSp:getContentSize().width/2,size.height/2))
    local VaimPos=ccp(size.width/2-self.VSp:getContentSize().width/2+15,size.height/2)
    local SaimPos=ccp(size.width/2+self.SSp:getContentSize().width/2-15,size.height/2)
    local function reSetV()
        self.VSp:stopAllActions()
        local delay=CCDelayTime:create(0.5)
        local scaleTo=CCScaleTo:create(0.3,0.5)
        local mvTo=CCMoveTo:create(0.3,ccp(size.width/2-25,size.height-40))
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(scaleTo)
        local spawn=CCSpawn:create(carray)
        local upVSeq=CCSequence:createWithTwoActions(delay,spawn)
        self.VSp:runAction(upVSeq)
        --vs碰撞动画
           local pzFrameName="vs1.png" --碰撞动画
           local vsPzSp=CCSprite:createWithSpriteFrameName(pzFrameName)
           local pzArr=CCArray:create()
            for kk=1,10 do
                local nameStr="vs"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
           end
           local animation=CCAnimation:createWithSpriteFrames(pzArr)
           animation:setDelayPerUnit(0.05)
           local animate=CCAnimate:create(animation)
           vsPzSp:setAnchorPoint(ccp(0.5,0.5))
           vsPzSp:setPosition(ccp(size.width/2,size.height/2))
           self.container:addChild(vsPzSp,20)
           vsPzSp:setScale(5)
           local function removePzSp()
                vsPzSp:removeFromParentAndCleanup(true)
           end
           local  animEnd=CCCallFuncN:create(removePzSp)
           local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
           vsPzSp:runAction(pzSeq)
    end
    local  VFunc=CCCallFuncN:create(reSetV);
    local VMoveTo=CCMoveTo:create(0.3,VaimPos)
    local Vseq = CCSequence:createWithTwoActions(VMoveTo,VFunc)
    self.VSp:runAction(Vseq)
    
    local function reSetS()
        self.SSp:stopAllActions()
        local delay=CCDelayTime:create(0.5)
        local scaleTo=CCScaleTo:create(0.3,0.5)
        local mvTo=CCMoveTo:create(0.3,ccp(size.width/2+25,size.height-40))
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(scaleTo)
        local spawn=CCSpawn:create(carray)
        local function moveEndHandler()
            self:vsActiononTop()
        end
        local  moveEndFunc=CCCallFuncN:create(moveEndHandler);
        --local upSSeq=CCSequence:createWithTwoActions(delay,spawn)
        local acArray=CCArray:create()
        acArray:addObject(delay)
        acArray:addObject(spawn)
        acArray:addObject(moveEndFunc)
        local upSSeq=CCSequence:create(acArray)
        self.SSp:runAction(upSSeq)
    end
    local  SFunc=CCCallFuncN:create(reSetS);
    local SMoveTo=CCMoveTo:create(0.3,SaimPos)
    local Sseq = CCSequence:createWithTwoActions(SMoveTo,SFunc)
    self.SSp:runAction(Sseq)
    self.container:addChild(self.VSp,15)
    self.container:addChild(self.SSp,15)
    PlayEffect(audioCfg.battle_VS)
end

function BossBattleScene:vsActiononTop()
            local size=G_VisibleSize
           local pzFrameName="VSTop1.png" --动画
           local vsPzSp=CCSprite:createWithSpriteFrameName(pzFrameName)
           local pzArr=CCArray:create()
            for kk=1,6 do
                local nameStr="VSTop"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
           end
           local animation=CCAnimation:createWithSpriteFrames(pzArr)
           animation:setDelayPerUnit(0.05)
           local animate=CCAnimate:create(animation)
           vsPzSp:setAnchorPoint(ccp(0.5,0.5))
           vsPzSp:setPosition(ccp(size.width/2,size.height-45))
           self.container:addChild(vsPzSp,20)
           vsPzSp:setScale(3)
           local function removePzSp()
                vsPzSp:removeFromParentAndCleanup(true)
                self.startFire=true
           end
           local  animEnd=CCCallFuncN:create(removePzSp)
           local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
           vsPzSp:runAction(pzSeq)
           self:showHH()
end

function BossBattleScene:showHH() --显示回合
    local size=G_VisibleSize
    self.hhSp=CCSprite:createWithSpriteFrameName("VS_RoundBg.png")
    self.hhSp:setAnchorPoint(ccp(0.5,0.5))
    self.hhSp:setPosition(ccp(size.width/2,size.height-91))
    self.container:addChild(self.hhSp,20)
    --self.playerData=
    self.hhLb=GetTTFLabel(getlocal("battle_Count",{self.hhNum}),22)
    self.hhLb:setAnchorPoint(ccp(0.5,0.5))
    self.hhLb:setPosition(ccp(self.hhSp:getContentSize().width/2,self.hhSp:getContentSize().height/2))
    self.hhSp:addChild(self.hhLb,1)
           local pzFrameName="VSacross1.png" --回合动画
           local vsPzSp=CCSprite:createWithSpriteFrameName(pzFrameName)
           local pzArr=CCArray:create()
            for kk=1,6 do
                local nameStr="VSacross"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                pzArr:addObject(frame)
           end
           local animation=CCAnimation:createWithSpriteFrames(pzArr)
           animation:setDelayPerUnit(0.05)
           local animate=CCAnimate:create(animation)
           vsPzSp:setAnchorPoint(ccp(0.5,0.5))
           vsPzSp:setPosition(ccp(self.hhSp:getContentSize().width/2,self.hhSp:getContentSize().height/2))
           self.hhSp:addChild(vsPzSp,3)
           vsPzSp:setScale(4)
           local function removePzSp()
                vsPzSp:removeFromParentAndCleanup(true)
           end
           local  animEnd=CCCallFuncN:create(removePzSp)
           local  pzSeq=CCSequence:createWithTwoActions(animate,animEnd)
           vsPzSp:runAction(pzSeq) 
end

function BossBattleScene:fireTick(kzhzParm)
    
    --==========以下是空中轰炸==========
    local kzhz=nil
    if kzhzParm~=nil and kzhzParm==true then
        kzhz=true
    end
    local cdData=self.battleData[self.fireIndex]
    if cdData~=nil then
         if cdData[1]=="@" then --空中轰炸
            kzhz=true
            self.fireIndex=self.fireIndex+1
         end
    end
    --==========以上是空中轰炸==========

    local  battleEnd=false
    if self.nextFire==0 then
         if self.playerData[1][3]==1 then --左边先手
         	self.nextFire=1
         else --右边先手
             self.nextFire=2
         end
         self.lFireIndex=1
         self.rFireIndex=1
    end
    local fireTank=nil  --当前开火的坦克
    if kzhz==nil then
            if self.nextFire==1 then
                   for k=self.lFireIndex,6 do
                       if self.allT1[k]~=nil and self.allT1[k].isSpace==false then
                            fireTank=self.allT1[k]
                            self.lFireIndex=k+1
                            do
                                break
                            end
                       end
                   end
                   self.nextFire=2
                   if fireTank==nil then --左方 本轮没有要开火的坦克了
                           self.lFireIndex=7 
                           for k=self.rFireIndex,6 do  --右方开火
                               if self.allT2[k]~=nil and self.allT2[k].isSpace==false then
                                    fireTank=self.allT2[k]
                                    self.rFireIndex=k+1
                                    do
                                        break
                                    end
                               end
                           end
                           if fireTank==nil then  --双方 本轮都没有要开火的坦克了
                               if  self:isBattleFinished() then
                                    battleEnd=true  --结束战斗
                               else
                                    self.nextFire=0  --重新开始一轮交火
                                    self:fireTick()  --立即开始一轮交火
                                    self.hhNum=self.hhNum+1
                                    self.hhLb:setString(getlocal("battle_Count",{self.hhNum}))
                                    do
                                        return
                                    end
                               end
                           end
                           self.nextFire=1 
                   end
            elseif self.nextFire==2 then
                   for k=self.rFireIndex,6 do
                       if self.allT2[k]~=nil and self.allT2[k].isSpace==false then
                            fireTank=self.allT2[k]
                            self.rFireIndex=k+1
                            do
                                break
                            end
                       end
                   end 
                   
                   --self.nextFire=1
                    if fireTank==nil then --右方 本轮没有要开火的坦克了
                           self.rFireIndex=7
                           for k=self.lFireIndex,6 do  --左方开火
                               if self.allT1[k]~=nil and self.allT1[k].isSpace==false then
                                    fireTank=self.allT1[k]
                                    self.lFireIndex=k+1
                                    do
                                        break
                                    end
                               end
                           end
                           if fireTank==nil then  --双方 本轮都没有要开火的坦克了
                               if  self:isBattleFinished() then
                                    battleEnd=true  --结束战斗
                               else
                                    self.nextFire=0  --重新开始一轮交火
                                    self:fireTick()  --立即开始一轮交火
                                    self.hhNum=self.hhNum+1
                                    self.hhLb:setString(getlocal("battle_Count",{self.hhNum}))
                                    do
                                        return
                                    end
                               end
                           end
                           self.nextFire=2 
                   end
            end
    else--空中轰炸
            if self.nextFire==1 then
                   for k=self.lFireIndex,6 do
                       if self.allT1[k]~=nil and self.allT1[k].isSpace==false then
                            fireTank=self.allT1[k]
                            do
                                break
                            end
                       end
                   end
                   if fireTank==nil then --左方 本轮没有要开火的坦克了
                           for k=self.rFireIndex,6 do  --右方开火
                               if self.allT2[k]~=nil and self.allT2[k].isSpace==false then
                                    fireTank=self.allT2[k]
                                    do
                                        break
                                    end
                               end
                           end
                           if fireTank==nil then  --双方 本轮都没有要开火的坦克了
                               if  self:isBattleFinished() then
                                    battleEnd=true  --结束战斗
                               else
                                     self.nextFire=0  --重新开始一轮交火
                                    self:fireTick(true)  --立即开始一轮交火
                                    self.hhNum=self.hhNum+1
                                    self.hhLb:setString(getlocal("battle_Count",{self.hhNum}))
                                    do
                                        return
                                    end
                               end
                           end
                   end
            elseif self.nextFire==2 then
                   for k=self.rFireIndex,6 do
                       if self.allT2[k]~=nil and self.allT2[k].isSpace==false then
                            fireTank=self.allT2[k]
                            do
                                break
                            end
                       end
                   end 
                    if fireTank==nil then --右方 本轮没有要开火的坦克了
                           for k=self.lFireIndex,6 do  --左方开火
                               if self.allT1[k]~=nil and self.allT1[k].isSpace==false then
                                    fireTank=self.allT1[k]
                                    do
                                        break
                                    end
                               end
                           end
                           if fireTank==nil then  --双方 本轮都没有要开火的坦克了
                               if  self:isBattleFinished() then
                                    battleEnd=true  --结束战斗
                               else
                                    self.nextFire=0  --重新开始一轮交火
                                    self:fireTick(true)  --立即开始一轮交火
                                    self.hhNum=self.hhNum+1
                                    self.hhLb:setString(getlocal("battle_Count",{self.hhNum}))
                                    do
                                        return
                                    end
                               end
                           end
                   end
            end
    end
   
    local btdata=self.battleData[self.fireIndex] --此次开火的数据
    self.fireIndex=self.fireIndex+1
    
    if tnextDData~=nil then
         if tnextDData[1]=="$" then --本轮攻击要双击
            self.is10074Skill=true
            self.is10094Skill=true
         end
    end
    local isAttackSelf=false
    if btdata==nil then
        do
            return
        end
    end
            if fireTank~=nil then
                 local beAttackedTanks,attackPos=self:getBeAttackedTanks(fireTank,kzhz,btdata)
                 local len=SizeOfTable(beAttackedTanks)
                 if len>0 then
                    if kzhz==nil then

                                local realAttackData=nil
                                isAttackSelf,realAttackData=self:checkIsAttackSelf(btdata[1])
                                if isAttackSelf==true then

                                    fireTank:attackedSelf(realAttackData)
                                else
                                                if fireTank.area==1 then
                                                  fireTank:setFire(0.02,6)
                                                else
                                                  fireTank:setFire(0.02,(tankCfg[fireTank.tankId].type=="8" and 6 or len))
                                                end
                                                
                                                if self.is10074Skill==false then
                                                   fireTank:removeBeAtked10074()
                                                else
                                                   self.is10074Skill=false
                                                end
                                                if self.is10094Skill==false then
                                                   fireTank:removeBeAtked10094()
                                                else
                                                   self.is10094Skill=false
                                                end
                                                if tankCfg[fireTank.tankId].type~="8" then
                                                        for mm=1,len do
                                                            --以下返回3个字段，攻击者的技能效果、被攻击者的技能效果、排除掉技能效果后的战斗数据（同旧的的数据格式一致，减少代码修改量）
                                                            local attackerData,beAttackerData,retData=self:checkAnimEffectByData(btdata[mm])
                                                            if attackerData~=nil then
                                                                for eindex=1,#attackerData do
                                                                  print("mimimi=",attackerData[eindex])
                                                                  if attackerData[eindex]=="G" then
                                                                     fireTank.isG=true
                                                                     beAttackedTanks[mm]:animationCtrlByType(attackerData[eindex],attackPos[mm])
                                                                  else
                                                                     fireTank:animationCtrlByType(attackerData[eindex])
                                                                  end
                                                                  
                                                                end
                                                            end
                                                            -- if fireTank.area==1 then
                                                            --   beAttackedTanks[mm]:beAttacked(1+mm*0.4,fireTank.tid,0,"0-0",nil,beAttackerData,fireTank.isG,attackPos[mm])

                                                            -- else
                                                              beAttackedTanks[mm]:beAttacked(1+mm*0.4,fireTank.tid,23,retData==nil and btdata[mm] or retData,nil,beAttackerData,fireTank.isG,attackPos[mm])

                                                            --end


                                                        end
                                                else
                                                        local hasIDs={}
                                                        for mm=1,len do
                                                          if fireTank.area==1 then
                                                            hasIDs[beAttackedTanks[mm].pos]=1
                                                          else
                                                            hasIDs[attackPos[mm]]=1
                                                          end
                                                        end
                                                        local dataID=1    
                                                        if tankCfg[fireTank.tankId].type=="8" then  --火箭炮特殊处理
                                                          local firetsk = 1
                                                          for tsk=1,6 do
                                                            if fireTank.tid==10083 or battleScene:hasSpcSkil(fireTank.area,"i","a"..fireTank.tankId) then --沙暴火箭炮

                                                                            if btdata[tsk]==nil then
                                                                                    do
                                                                                         break
                                                                                    end
                                                                            end

                                                                            local attackerData,beAttackerData,retData=self:checkAnimEffectByData(btdata[tsk])
                                                                                    if attackerData~=nil then
                                                                                        for eindex=1,#attackerData do
                                                                                            fireTank:animationCtrlByType(attackerData[eindex])
                                                                                        end
                                                                                    end


                                                                              if hasIDs[6]==nil then
                                                                                firetsk=5
                                                                              end
                                                                             if self:getBossTankNum()[tsk]~=nil then
                                                                                self.allT1[2]:beAttacked(1+tsk*0.1,fireTank.tid,23,retData==nil and btdata[tsk] or retData,nil,beAttackerData,nil,tsk)
                                                                                dataID=dataID+1
                                                                               if dataID>6 then
                                                                                    dataID=1
                                                                               end
                                                                             else
                                                                                for sbhj=firetsk,6 do

                                                                                   if self:getBossTankNum()[sbhj]~=nil then
                                                                                       
                                                                                       self.allT1[2]:beAttacked(1+tsk*0.1,fireTank.tid,23,retData==nil and btdata[tsk] or retData,nil,beAttackerData,nil,sbhj)
                                                                                       -- if retLeftNum==0 then --第dataID个被摧毁了
                                                                                       --    beAttackedTanks[dataID]=nil
                                                                                       -- end
                                                                                       print("firetsk......",sbhj)
                                                                                       firetsk=sbhj+1
                                                                                       if firetsk> 6 then
                                                                                        firetsk=1
                                                                                       end
                                                                                       do
                                                                                          break
                                                                                       end
                                                                                  -- else
                                                                                       -- dataID=dataID+1
                                                                                       --  if dataID>6 then
                                                                                       --     dataID=1
                                                                                       --  end
                                                                                   end

                                                                               end
                                                                             end

                                                                else

                                                                    if hasIDs[tsk]~=nil then
                                                                            local attackerData,beAttackerData,retData=self:checkAnimEffectByData(btdata[dataID])
                                                                            if attackerData~=nil then
                                                                                for eindex=1,#attackerData do
                                                                                    fireTank:animationCtrlByType(attackerData[eindex])
                                                                                end
                                                                            end

                                                                            self.allT1[2]:beAttacked(1+tsk*0.1,fireTank.tid,23,retData==nil and btdata[dataID] or retData,nil,beAttackerData,nil,tsk)

                                                                             dataID=dataID+1
                                                                    else
                                                                          -- local dataTbs
                                                                          -- if fireTank.area==1 then
                                                                          --     dataTbs=self.allT2
                                                                          -- else
                                                                          --     dataTbs=self:getBossTankNum()
                                                                          -- end
                                                                          -- print("........tsk2",tsk)
                                                                          -- dataTbs[tsk]:beAttacked(1+tsk*0.1,fireTank.tid,23,"23-1",nil,nil,nil,tsk)
                                                                          self.allT1[2]:beAttacked(1+tsk*0.1,fireTank.tid,0,"0-1",nil,nil,nil,tsk)
                                                                    end
                                                                end
                                                            end
                                                        end
                                                end
                                   end
                    else  --空中轰炸
                                for mm=1,len do
                                    beAttackedTanks[mm]:beAttacked(beAttackedTanks[mm].pos>3 and 0.2 or 0.5,1,23,btdata[mm],true)
                                end
                    end
                 end
            end

    if self.fireIndex>self.fireIndexTotal then
        battleEnd=true
    end
    
    if battleEnd==true then
        local function battleResult()
            if self.isBattleEnd==false then
                self.isBattleEnd=true
                if self.fireTimer~=nil then
                    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
                end
                self:showResuil()
            end
        end
        
        local delayTime=CCDelayTime:create(5) --延时两秒再弹出结束面板
        local  delayfunc=CCCallFuncN:create(battleResult)
        local  seq=CCSequence:createWithTwoActions(delayTime,delayfunc)
        self.container:runAction(seq)
    end
    local nextDData=self.battleData[self.fireIndex]
    if nextDData~=nil then
         if nextDData[2]=="K" then
            --播放动画
            local function playerAnim()
              fireTank:animationCtrlByType("K")
            end
            local callFunc=CCCallFunc:create(playerAnim)
            local delay=CCDelayTime:create(2)
            local acArr=CCArray:create()
            acArr:addObject(delay)
            acArr:addObject(callFunc)
            local seq=CCSequence:create(acArr)
            sceneGame:runAction(seq)

         end

         if nextDData[1]=="$" then --本轮攻击要双击
            self.fireIndex=self.fireIndex+1
             if self.nextFire==1 then
                 --self.nextFire=1
                 self.lFireIndex=self.lFireIndex-1
             else
                 --self.nextFire=2
                 self.rFireIndex=self.rFireIndex-1
             end
         end
    end
    if isAttackSelf==true and fireTank~=nil and fireTank.isSpace~=true then
           if self.nextFire==1 then
                 --self.nextFire=1
                 self.lFireIndex=self.lFireIndex-1
             else
                 --self.nextFire=2
                 self.rFireIndex=self.rFireIndex-1
             end
             self:fireTick()   
    end
end

function BossBattleScene:tick()

    if self.isBattleEnd==true then
        do
            return
        end
    end
    if newGuidMgr.curStep==3 or newGuidMgr.curBMStep==3 then
        self.endBtnItemMenu:setTouchPriority(-322)
		self.endBtnItemMenu:setPosition(ccp(G_VisibleSize.width-self.endBtnItem:getContentSize().width,20))

    else
        if self.endBtnItemMenu~=nil then
            self.endBtnItemMenu:setTouchPriority(-203)
        end
    end

    if self.startFire==true then
        --这里正式启动战斗
             if self.battlePaused==true then

                do
                    return
                end
             end


        local function fireTickHandler()
                self:fireTick()
        end
        self.fireIndex=1
        self.fireIndexTotal=#self.battleData
        self:fireTick()
        self.fireTimer=CCDirector:sharedDirector():getScheduler():scheduleScriptFunc(fireTickHandler,3,false)
        self.startFire=false
    end
    self.tickIndex=self.tickIndex+1
    for k,v in pairs(self.allT1) do
        v:tick()
    end
    for k,v in pairs(self.allT2) do
        v:tick()
    end
end

function BossBattleScene:showZWTick()
    if self.isBattleing==false then
         do
             return
         end
    end
    --if self.zwTickIndex%3==0 then
        --self:addZW(self.zwTickIndex)

    --end
    self.zwTickIndex=self.zwTickIndex+1
end


function BossBattleScene:getBossTankNum()
  local tankTb = {}
  local paotou = BossBattleVoApi:getBossPaotou()
  for k,v in pairs(paotou) do
    if v and v==1 then
      tankTb[k]=self.allT1[2]
    end
  end
  return tankTb
end

--获取被开火坦克攻击的坦克
function BossBattleScene:getBeAttackedTanks(fireTank,isSelectAll,battleData)
    local aimTanks
    local retTb={}
    local attackPos = {}
    if fireTank.area==1 then
        aimTanks=self.allT2
    else
      aimTanks=self:getBossTankNum()
      --aimTanks={self.allT1[2],self.allT1[2],self.allT1[2],self.allT1[2],self.allT1[2],self.allT1[2]}
    end
    
    if isSelectAll~=nil then
        
        for k=1,6 do
             if aimTanks[k]~=nil and aimTanks[k].isSpace==false then
                 table.insert(retTb,aimTanks[k])
             end
        end
        do
            return retTb
        end
    end
    
    

    local attackType=fireTank.attackType[fireTank.tankId] --攻击类型 1:单体 2:横排 3:纵排 6:全体
    local fireTankPos=fireTank.pos --开火的坦克在阵型中的位置
    
    if attackType==1 then
        local tmpPos= (fireTankPos>3 and (fireTankPos-3) or fireTankPos)
        local orderTb={}
        if tmpPos==1 then
            orderTb={1,4,2,5,3,6}
        elseif tmpPos==2 then
            orderTb={2,5,3,6,1,4}
        elseif tmpPos==3 then
            orderTb={3,6,2,5,1,4}
        end
        for k,v in pairs(orderTb) do
             if aimTanks[v]~=nil and aimTanks[v].isSpace==false then
                 --retTb[v]=aimTanks[v]
                 table.insert(retTb,aimTanks[v])
                 table.insert(attackPos,v)
                 do
                    break  -- 只能取出一个数据
                 end
             end
        end
    elseif attackType==2 then
        local tmpPos= (fireTankPos>3 and (fireTankPos-3) or fireTankPos)
         local orderTb={}
        if tmpPos==1 then
            orderTb={{1,4},{2,5},{3,6}}
        elseif tmpPos==2 then
            orderTb={{2,5},{3,6},{1,4}}
        elseif tmpPos==3 then
            orderTb={{3,6},{2,5},{1,4}}
        end
        for k,v in pairs(orderTb) do
             if (aimTanks[v[1]]~=nil and aimTanks[v[1]].isSpace==false) or  (aimTanks[v[2]]~=nil and aimTanks[v[2]].isSpace==false) then
                 if aimTanks[v[1]]~=nil and aimTanks[v[1]].isSpace==false then
                    table.insert(retTb,aimTanks[v[1]])
                    table.insert(attackPos,v[1])
                 end
                 if aimTanks[v[2]]~=nil and aimTanks[v[2]].isSpace==false then
                    table.insert(retTb,aimTanks[v[2]])
                    table.insert(attackPos,v[2])
                 end
                 do
                    break  -- 只能取出一组数据
                 end
             end
        end
    elseif attackType==3 then
        local tempTb={{1,4},{2,5},{3,6}}
        for k,v in pairs(tempTb) do
            if  aimTanks[v[1]]~=nil and aimTanks[v[1]].isSpace==false then
                table.insert(retTb,aimTanks[v[1]])
                table.insert(attackPos,v[1])
            elseif aimTanks[v[2]]~=nil and aimTanks[v[2]].isSpace==false then
                table.insert(retTb,aimTanks[v[2]])
                table.insert(attackPos,v[2])
            end
        end
    elseif attackType==6 then
        for k=1,6 do
             if aimTanks[k]~=nil and aimTanks[k].isSpace==false then
                 table.insert(retTb,aimTanks[k])
                 table.insert(attackPos,k)
             end
        end
    elseif attackType == 7 then
        local tempTb = {{4, 1}, {5, 2}, {6, 3}}
        for k, v in pairs(tempTb) do
            if aimTanks[v[1]] ~= nil and aimTanks[v[1]].isSpace == false and aimTanks[v[1]].willDie == false then
                table.insert(retTb, aimTanks[v[1]])
            elseif aimTanks[v[2]] ~= nil and aimTanks[v[2]].isSpace == false and aimTanks[v[2]].willDie == false then
                table.insert(retTb, aimTanks[v[2]])
            end
        end
    else -- 特殊的不能确定攻击攻击位置的攻击方式（后端给传） 8 对敌方最高血量和最低血量的单位各攻击一次
        if battleData and SizeOfTable(battleData) > 0  then
            local tempTb = {}
            for k, v in pairs(battleData) do
                local strArr = Split(v, "-")
                if strArr and strArr[7] then
                    local attackPos = tonumber(strArr[7])
                    if attackPos > 0 then
                        table.insert(tempTb, attackPos)
                    end

                end
            end

            for k, v in pairs(tempTb) do
                if aimTanks[v] ~= nil and aimTanks[v].isSpace == false and aimTanks[v].willDie == false then
                    table.insert(retTb, aimTanks[v])
                end
            end
        end
    end
    return retTb,attackPos
end

--添加摧毁的坦克 area:区域  pos:坦克在原地图层x,y坐标 sp:废墟图片
function BossBattleScene:addDestoryTank(area,pos,sp)
    local parentLayer
    local tankLayer
    if area==2 then  --左边
        parentLayer=self.l_traceLayer
        tankLayer=self.l_tankLayer
    else --右边
        parentLayer=self.r_traceLayer
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    sp:setPosition(parentLayerPos)
    parentLayer:addChild(sp)
    for k=1,6 do
        self:addBomb(sp)
    end
end

--添加命中效果
function BossBattleScene:addMzEffect(area,pos,sp)
    local parentLayer
    local tankLayer
    if area==2 then  --左边
        parentLayer=self.l_bombLayer
        tankLayer=self.l_tankLayer
    else --右边
        parentLayer=self.r_bombLayer
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    sp:setPosition(parentLayerPos)
    parentLayer:addChild(sp)
end
--添加弹壳效果
function BossBattleScene:addShellEffect(area,pos,sp)
    local parentLayer
    local tankLayer
    if area==2 then  --左边
        parentLayer=self.l_bombLayer
        tankLayer=self.l_tankLayer
    else --右边
        parentLayer=self.r_bombLayer
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    sp:setPosition(parentLayerPos)
    parentLayer:addChild(sp)
end

--添加开炮地面效果
function BossBattleScene:addDustEffect(area,pos,sp)
    local parentLayer
    local tankLayer
    if area==2 then  --左边
        parentLayer=self.l_traceLayer
        tankLayer=self.l_tankLayer
    else --右边
        parentLayer=self.r_traceLayer
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    sp:setPosition(parentLayerPos)
    parentLayer:addChild(sp)
end

--添加一个坑
function BossBattleScene:addDig(area,pos,sp)
    local parentLayer
    local tankLayer
    if area==2 then  --左边
        parentLayer=self.l_traceLayer
        tankLayer=self.l_tankLayer
    else --右边
        parentLayer=self.r_traceLayer
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    sp:setPosition(parentLayerPos)
    parentLayer:addChild(sp)
end
--添加爆炸冒烟动画
function BossBattleScene:addDie(area,pos,sp)
    local parentLayer
    local tankLayer
    if area==2 then  --左边
        parentLayer=self.l_bombLayer
        tankLayer=self.l_tankLayer
    else --右边
        parentLayer=self.r_bombLayer
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    local parentLayerPos=parentLayer:convertToNodeSpace(worldPos)
    sp:setPosition(parentLayerPos)
    parentLayer:addChild(sp)
end

function BossBattleScene:addSubLife(area,pos,sp,bj)
    
    local tankLayer
    if area==2 then  --左边
       
        tankLayer=self.l_tankLayer
    else --右边
 
        tankLayer=self.r_tankLayer
    end
    local worldPos=tankLayer:convertToWorldSpace(pos)
    sp:setPosition(worldPos)
    self.topLayer:addChild(sp)
    sp:setScale(0.7)

                local function subMvEnd()
                    sp:removeFromParentAndCleanup(true)
                    sp=nil
                end
                --[[
                local function bjHandler()
                    sp:setScale(1.4)
                end
                ]]
                local staPoint=worldPos
                local subMvTo=CCMoveTo:create(0.2,ccp(staPoint.x,staPoint.y+50))
                local delayTime=CCDelayTime:create(0.3)
                local subMvTo2=CCMoveTo:create(0.4,ccp(staPoint.x,staPoint.y+180))
                local  subfunc=CCCallFuncN:create(subMvEnd);
                --local  bjfunc=CCCallFuncN:create(bjHandler);
                local fadeOut=CCFadeTo:create(0.4,0)
                local fadeArr=CCArray:create()
                fadeArr:addObject(subMvTo2)
                fadeArr:addObject(fadeOut)
                local spawn=CCSpawn:create(fadeArr)
                local acArr=CCArray:create()
                acArr:addObject(subMvTo)
                if bj==true then
                    --acArr:addObject(bjfunc)
                    local wzScaleTo=CCScaleTo:create(0.2,2)
                    local wzScaleBack=CCScaleTo:create(0.2,1.3)
                    acArr:addObject(wzScaleTo)
                    acArr:addObject(wzScaleBack)
                end
                acArr:addObject(delayTime)
                acArr:addObject(spawn)
                acArr:addObject(subfunc)
                local  subseq=CCSequence:create(acArr)
                sp:runAction(subseq)
  
end
function BossBattleScene:addRestraintAni(area,pos,relativeNum)
    
    local tankLayer
    local sp = nil
    if area==2 then
        tankLayer=self.l_tankLayer
        sp=CCSprite:createWithSpriteFrameName("atkAnimation_1.png")
    else --右边
        sp=CCSprite:createWithSpriteFrameName("defAnimation_1.png")
        tankLayer=self.r_tankLayer
    end
    sp:setScale(1.5)

    local metalSp=CCSprite:createWithSpriteFrameName("CircleEffect_1.png")
    local pzArr=CCArray:create()
    if area==2 then
        for kk=1,13 do
        local nameStr="atkAnimation_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
        end
    else
        for kk=1,17 do
        local nameStr="defAnimation_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        pzArr:addObject(frame)
        end
    end

    local animation=CCAnimation:createWithSpriteFrames(pzArr)
    animation:setDelayPerUnit(0.08)
    local animate=CCAnimate:create(animation)
    local worldPos=tankLayer:convertToWorldSpace(pos)
    sp:setPosition(worldPos)
    self.topLayer:addChild(sp)
    --[[
    local numStr=""
    local numLb=GetTTFLabel(numStr,30)
    if relativeNum>0 then
       numStr="+"..relativeNum.."%"
       numLb:setColor(G_ColorGreen)
    else
       numStr=relativeNum.."%"
       numLb:setColor(G_ColorRed)
    end
    numLb:setString(numStr)
    numLb:setPosition(worldPos)
    self.topLayer:addChild(numLb)
    local  function callFunLb()
        numLb:removeFromParentAndCleanup(true)
        numLb=nil
    end 
    local moveto = CCMoveTo:create(0.5,ccp(worldPos.x+80,worldPos.y))
    local  lbfunc=CCCallFuncN:create(callFunLb);
    local delay=CCDelayTime:create(0.5)
    local aniArr1=CCArray:create()
    aniArr1:addObject(moveto)
    aniArr1:addObject(delay)
    aniArr1:addObject(lbfunc)
    local seq1=CCSequence:create(aniArr1)
    numLb:runAction(seq1)
    ]]

    local  function callFun()
        sp:removeFromParentAndCleanup(true)
        sp=nil
    end 
    local  subfunc=CCCallFunc:create(callFun);
    local aniArr=CCArray:create()
    aniArr:addObject(animate)
    aniArr:addObject(subfunc)
    local seq=CCSequence:create(aniArr)
    sp:runAction(seq)

  
end
--坦克爆炸动画
function BossBattleScene:addBomb(sp)
           local mzFrameName="hit4_1.png" --命中动画
           local mzSp=CCSprite:createWithSpriteFrameName(mzFrameName)
           local rnd1=math.random()
           local rnd2=math.random()
               
            mzSp:setPosition(ccp(sp:getContentSize().width/2+50-math.floor(100*rnd1),sp:getContentSize().height/2+40-math.floor(80*rnd2)))
            sp:addChild(mzSp,20)
            mzSp:setVisible(false)
           local function playBomb()
                mzSp:setVisible(true) 
               mzSp:stopAllActions()
               local  mzArr=CCArray:create()
                for kk=1,14 do
                    local nameStr="hit4_"..kk..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    mzArr:addObject(frame)
               end
               local animation=CCAnimation:createWithSpriteFrames(mzArr)
               animation:setDelayPerUnit(0.06)
               local animate=CCAnimate:create(animation)
               

               local function mzEnd()
                   mzSp:stopAllActions()
                   mzSp:removeFromParentAndCleanup(true)
                   mzSp=nil
               end
               local  mzfunc=CCCallFuncN:create(mzEnd);
               
               local acArr=CCArray:create()

               acArr:addObject(animate)
               acArr:addObject(mzfunc)
               local  seq=CCSequence:create(acArr)
               mzSp:runAction(seq)
           end
           local  delay=CCDelayTime:create(math.floor(1000*math.random())/1000)
           local  defunc=CCCallFuncN:create(playBomb)
           local  seq=CCSequence:createWithTwoActions(delay,defunc)
           mzSp:runAction(seq)
end

function BossBattleScene:showResuil()
  	local function callback(tag,object)
        for k,v in pairs(base.commonDialogOpened_WeakTb) do
            v:setDisplay(true) --显示原有的所有commonDialog面板
        end
        for k,v in pairs(G_SmallDialogDialogTb) do
            if v and v.setDisplay then
                v:setDisplay(true) --显示原有的所有smallDialog面板
            end
        end
        if self.serverWarType then
            if self.serverWarType==1 and serverWarPersonalTeamScene and serverWarPersonalTeamScene.layerNum then
                serverWarPersonalTeamScene:setVisible(true)
            elseif self.serverWarType==2 and serverWarPersonalKnockOutScene and serverWarPersonalKnockOutScene.layerNum then
                serverWarPersonalKnockOutScene:setVisible(true)
            end
        end
        if self.serverWarTeam==1 then
            if serverWarTeamOutScene and serverWarTeamOutScene.layerNum then
                serverWarTeamOutScene:setVisible(true)
            end
        end
  		  self:close()
  	end
  	if self.isReport==true then
  		  callback()
  		  do return end
  	end

  	local isVictory
  	local award
    if self.isFuben==true then 
        if self.isWin and self.isWin==1 then
            isVictory=true
        else
            isVictory=false
        end
        if self.battleReward and type(self.battleReward)=="table" and SizeOfTable(self.battleReward) then
            award=FormatItem(self.battleReward)
        end
        smallDialog:showBattleResultDialog("PanelHeaderPopup.png",CCSizeMake(600,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),isVictory,callback,true,7,award,self.resultStar,self.isFuben)
    else
      	if self.isAttacker==true then
        		if self.battleReward==-1 then
        		    isVictory=false
        		else
          			isVictory=true
      	        if self.battleReward and type(self.battleReward)=="table" and SizeOfTable(self.battleReward) then
      	            award=FormatItem(self.battleReward)
      	        end
                if self.battleAcReward and type(self.battleAcReward)=="table" and SizeOfTable(self.battleAcReward) then
                  for k,v in pairs(self.battleAcReward) do
                    if acAutumnCarnivalVoApi then
                        local cfg = acAutumnCarnivalVoApi:getGiftCfgForShow()
                        local acCfg = cfg[k]
                        print(SizeOfTable(award))
                        table.insert(award,{name=getlocal(acCfg.name),num=v,pic=acCfg.icon,desc=acCfg.des,id=nil,type=nil,index=SizeOfTable(award)+1,key=nil,eType=nil,equipId=nil})
                    end
                  end
                end
        		end
      	else
        		if self.battleReward~=-1 then
        		    isVictory=false
        		else
        		    isVictory=true
        		end
      	end
      	--smallDialog:showBattleResultDialog("PanelHeaderPopup.png",CCSizeMake(600,600),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),isVictory,callback,true,7,award,self.resultStar)
        -- if self.bossDamage==0 then
        --   do return end
        -- end
        local isKill = false
        require "luascript/script/config/gameconfig/bossCfg"
        if self.destoryPaotou then
          for k,v in pairs(self.destoryPaotou) do
            if v and bossCfg.paotou[v] and bossCfg.paotou[v]==6 then
              isKill=true
            end
          end
        end
        if isKill==true then
          smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("BossBattle_result_kill",{getlocal("BossBattle_name"),self.bossDamage,getlocal("BossBattle_name")}),nil,7,nil,callback)
        elseif SizeOfTable(self.destoryPaotou)>0 then
          smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("BossBattle_result_destory",{getlocal("BossBattle_name"),self.bossDamage,SizeOfTable(self.destoryPaotou)}),nil,7,nil,callback)
        else
          smallDialog:showSure("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("dialog_title_prompt"),getlocal("BossBattle_result_damage",{getlocal("BossBattle_name"),self.bossDamage}),nil,7,nil,callback)
        end
    end
end

function BossBattleScene:stopAction()
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.scheIndex) --停止计时器
    if self.fireTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
    end
    self.l_grossLayer:stopAllActions()
    self.r_grossLayer:stopAllActions()
    self.l_traceLayer:stopAllActions()
    self.r_traceLayer:stopAllActions()
    
    for k,v in pairs(self.allT1) do
        v.container:setVisible(false)
    end
    for k,v in pairs(self.allT2) do
        v.container:setVisible(false)
    end
end

function BossBattleScene:isBattleFinished()
    for k,v in pairs(self.allT1) do
        if v.isSpace==false then
             do
                return false
             end
        end
    end
    for k,v in pairs(self.allT2) do
        if v.isSpace==false then
             do
                return false
             end
        end
    end
    return true
end

--添加绿地
function BossBattleScene:addLD(idx)
      --左边
         local ldSp=CCSprite:createWithSpriteFrameName("d_1.png")
         ldSp:setAnchorPoint(ccp(0.5,0.5))
         winPos=ccp(600,G_VisibleSize.height*0.7)
         
         self.l_traceLayer:addChild(ldSp)
         
         local layerPos=self.l_traceLayer:convertToNodeSpace(winPos)
         ldSp:setPosition(layerPos)
      --右边
         
end
function BossBattleScene:addZW(idx)
        
       if idx%5==0 then 
                   local treeIndex=0
                   for i=1,4 do
                       treeIndex=math.ceil((deviceHelper:getRandom()/100)*4)

                       if treeIndex==0 then
                            treeIndex=1
                       end
                       local zwSp=CCSprite:createWithSpriteFrameName("zawu_"..self.zwTreeTb[treeIndex]..".png")
                       zwSp:setAnchorPoint(ccp(0.5,0))
                       local winPos
                       local randNum
                       if i==1 then --左上边
                            randNum=math.ceil((deviceHelper:getRandom()/100)*60)
                            winPos=ccp(310-randNum,G_VisibleSize.height*0.7-120)
                            randNum=120-randNum
                       elseif i==2 then --左下边
                            randNum=math.ceil((deviceHelper:getRandom()/100)*50)
                            winPos=ccp(640+80+randNum,G_VisibleSize.height*0.25-110)
                       
                       elseif i==3 then --右上边
                            randNum=math.ceil((deviceHelper:getRandom()/100)*50)
                            winPos=ccp(-60-randNum,G_VisibleSize.height*0.7+20)
                            randNum=100-randNum
                       else --右下边
                            randNum=math.ceil((deviceHelper:getRandom()/100)*50)
                            winPos=ccp(640-200+randNum,G_VisibleSize.height*0.25+20)
                       end
                       local layerPos
                       randNum=randNum+20
                       if i==1 then
                            layerPos=self.l_traceLayer:convertToNodeSpace(winPos)
                            self.l_traceLayer:addChild(zwSp,randNum)
                       elseif i==2 then
                            layerPos=self.l_bombLayer:convertToNodeSpace(winPos)
                            self.l_bombLayer:addChild(zwSp,randNum)
                       elseif i==3 then
                            layerPos=self.r_traceLayer:convertToNodeSpace(winPos)
                            self.r_traceLayer:addChild(zwSp,randNum)
                       else
                            layerPos=self.r_bombLayer:convertToNodeSpace(winPos)
                            self.r_bombLayer:addChild(zwSp,randNum)
                       end
                       zwSp:setPosition(layerPos)
                       
                       local function removeZWHandler()
                            zwSp:removeFromParentAndCleanup(true)
                            zwSp=nil
                       end
                       local ccdelay=CCDelayTime:create(5)
                       local  ffunc=CCCallFuncN:create(removeZWHandler)
                       local  fseq=CCSequence:createWithTwoActions(ccdelay,ffunc)
                       zwSp:runAction(fseq)
                   end
       end
        
       if idx%4==0 then  --添加破旧房屋
             for i=1,1 do
                   local zIndex=math.ceil((deviceHelper:getRandom()/100)*7)
                   if zIndex==0 then
                        zIndex=1
                   end
                   local zwSp=CCSprite:createWithSpriteFrameName("zawu_"..zIndex..".png")
                   zwSp:setAnchorPoint(ccp(0.5,0))
                   local winPos
                   local randNum
                   if i==1 then --左上边
                        randNum=math.ceil((deviceHelper:getRandom()/100)*60)
                        winPos=ccp(310-randNum,G_VisibleSize.height*0.7-30)
                        
                   elseif i==2 then --左下边
                        randNum=math.ceil((deviceHelper:getRandom()/100)*50)
                        winPos=ccp(640+80+randNum,G_VisibleSize.height*0.25-110)
                   
                   elseif i==3 then --右上边
                        randNum=math.ceil((deviceHelper:getRandom()/100)*50)
                        winPos=ccp(-60-randNum,G_VisibleSize.height*0.7+20)
                        randNum=100-randNum
                   else --右下边
                        randNum=math.ceil((deviceHelper:getRandom()/100)*50)
                        winPos=ccp(640-300+randNum,G_VisibleSize.height*0.25+50)
                   end
                   local layerPos
                   randNum=randNum+20
                   if i==1 then
                        layerPos=self.l_traceLayer:convertToNodeSpace(winPos)
                        self.l_traceLayer:addChild(zwSp,18)
                   elseif i==2 then
                        layerPos=self.l_bombLayer:convertToNodeSpace(winPos)
                        self.l_bombLayer:addChild(zwSp,18)
                   elseif i==3 then
                        layerPos=self.r_traceLayer:convertToNodeSpace(winPos)
                        self.r_traceLayer:addChild(zwSp,randNum)
                   else
                        layerPos=self.r_bombLayer:convertToNodeSpace(winPos)
                        self.r_bombLayer:addChild(zwSp,randNum)
                   end
                   zwSp:setPosition(layerPos)
                   
                   local function removeZWHandler()
                        zwSp:removeFromParentAndCleanup(true)
                        zwSp=nil
                   end
                   local ccdelay=CCDelayTime:create(5)
                   local  ffunc=CCCallFuncN:create(removeZWHandler)
                   local  fseq=CCSequence:createWithTwoActions(ccdelay,ffunc)
                   zwSp:runAction(fseq)
       end

       end
end
function BossBattleScene:close()
    if self.isFuben==true then
        require "luascript/script/game/scene/scene/allianceFubenScene"
        allianceFubenScene:setShowWhenEndBattle()
        -- if G_WeakTb.allianceDialog then
        --     G_WeakTb.allianceDialog:setDisplay(true)
        -- end
    else
        storyScene:setShowWhenEndBattle()
        if storyScene.checkPointDialog[1]~=nil then
            storyScene.checkPointDialog[1]:setShow()
        end
    end
    CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.scheIndex) --停止计时器
    if self.fireTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
    end
    self.container:removeFromParentAndCleanup(true)
    self:dispose()
end

function BossBattleScene:fastTick()
    self.fastTickIndex=self.fastTickIndex+1
    if self.fastTickIndex%2==0 then
         do
            return
         end
    end
    local curTime=G_getCurDeviceMillTime()
    if self.r_ShakeStTime~=0 and (curTime-self.r_ShakeStTime)<=1000 then
         self.r_isShakeing=true
         local rndx =5-(deviceHelper:getRandom()/100)*10
         local rndy =5-(deviceHelper:getRandom()/100)*10
         self.r_container:setPosition(ccp(rndx,rndy))
    else
         if self.r_isShakeing==true then
             self.r_container:setPosition(ccp(0,0))
             self.r_isShakeing=false
         end
    end
    if self.l_ShakeStTime~=0 and (curTime-self.l_ShakeStTime)<=1000 then
         self.l_isShakeing=true
         local rndx =5-(deviceHelper:getRandom()/100)*10
         local rndy =5-(deviceHelper:getRandom()/100)*10
         self.l_container:setPosition(ccp(rndx,rndy))
    else
         if self.l_isShakeing==true then
             self.l_container:setPosition(ccp(0,0))
             self.l_isShakeing=false
         end
    end
end

function BossBattleScene:mapShake(area)
    if area==1 then
         self.r_ShakeStTime=G_getCurDeviceMillTime()
    else
         self.l_ShakeStTime=G_getCurDeviceMillTime()
    end
end


function BossBattleScene:showStarAni(parent,m_starnum)
    --[[
    local parent=CCSprite:createWithSpriteFrameName("SuccessHeader.png");
    parent:setPosition(320,480)
    sceneGame:addChild(parent,99)
    ]]
    
    local starheight=parent:getContentSize().height/2+30;

    local star1 = CCSprite:createWithSpriteFrameName("gameoverstar_black.png");
    star1:ignoreAnchorPointForPosition(false);
    star1:setAnchorPoint(ccp(0.5,0.5));
    star1:setPosition(ccp(parent:getContentSize().width/2-100 ,starheight));
    star1:setScale(0.8);
    parent:addChild(star1);
    
    local star2 = CCSprite:createWithSpriteFrameName("gameoverstar_black.png");
    star2:ignoreAnchorPointForPosition(false);
    star2:setAnchorPoint(ccp(0.5,0.5));
    star2:setPosition(ccp(parent:getContentSize().width/2,starheight));
    parent:addChild(star2);
    
    local star3 = CCSprite:createWithSpriteFrameName("gameoverstar_black.png");
    star3:ignoreAnchorPointForPosition(false);
    star3:setAnchorPoint(ccp(0.5,0.5));
    star3:setPosition(ccp(parent:getContentSize().width/2+100,starheight));
    star3:setScale(0.8);
    parent:addChild(star3);
    
    local star1_1 = CCSprite:createWithSpriteFrameName("gameoverstar_gray.png");
    star1_1:ignoreAnchorPointForPosition(false);
    star1_1:setAnchorPoint(ccp(0.5,0.5));
    star1_1:setPosition(ccp(parent:getContentSize().width/2-100,starheight));
    star1_1:setScale(0.8);
    star1_1:setVisible(false);
    parent:addChild(star1_1);
    
    local star2_1 = CCSprite:createWithSpriteFrameName("gameoverstar_gray.png");
    star2_1:ignoreAnchorPointForPosition(false);
    star2_1:setAnchorPoint(ccp(0.5,0.5));
    star2_1:setPosition(ccp(parent:getContentSize().width/2,starheight));
    star2_1:setVisible(false);
    star2_1:setTag(-10000);
    parent:addChild(star2_1);
    
    local star3_1 = CCSprite:createWithSpriteFrameName("gameoverstar_gray.png");
    star3_1:ignoreAnchorPointForPosition(false);
    star3_1:setAnchorPoint(ccp(0.5,0.5));
    star3_1:setPosition(ccp(parent:getContentSize().width/2+100,starheight));
    star3_1:setScale(0.8);
    star3_1:setTag(-11000);
    star3_1:setVisible(false);
    parent:addChild(star3_1);
    

    local function playMusic()
        PlayEffect(audioCfg.battle_star)
    end
    
    local  spcArr=CCArray:create()
                   
    for kk=1,10 do
        local nameStr="star_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end

    local animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setRestoreOriginalFrame(true);
    animation:setDelayPerUnit(0.6/10)
    local animate=CCAnimate:create(animation)
    local starTime = 0.1;
    

    local scaleTo = CCScaleTo:create(0, 0.8);
    local scaleBy = CCScaleBy:create(starTime, 0.8*0.8);
    local fadeTo = CCFadeTo:create(starTime, 255);
    
    local carray=CCArray:create()
    carray:addObject(animate)
    carray:addObject(scaleTo)
    local spa=CCSpawn:create(carray)
    
    local carray1=CCArray:create()
    carray1:addObject(scaleBy)
    carray1:addObject(fadeTo)
    local spa2=CCSpawn:create(carray1)
    local block1 = CCScaleTo:create(0, 0.8);
    local block2 = CCFadeTo:create(0, 255);
    star1_1:setVisible(true);
    star1_1:setScale(3*0.8);
    star1_1:setOpacity(125);
    
    
    local function createBlockActionStarTwo()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(3);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime, 0.8);
        local fadeTo = CCFadeTo:create(starTime, 125);

        local carray=CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa=CCSpawn:create(carray)
        
        local carray1=CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2=CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 1);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr=CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic=CCCallFunc:create(playMusic)
       local carray3=CCArray:create()
       carray3:addObject(spa)
       carray3:addObject(callFuncmusic)
       local spa3=CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq=CCSequence:create(acArr)
        star2_1:runAction(seq);
    
    end
    
    local function createBlock3InBlock3()
        local starTime = 0.1;
        star3_1 : setVisible(true);
        star3_1 : setScale(3*0.8);
        star3_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime, 0.8*0.8);
        local fadeTo = CCFadeTo:create(starTime, 125);
        
        local carray=CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa=CCSpawn:create(carray)
        
        local carray1=CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2=CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 0.8);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr=CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic=CCCallFunc:create(playMusic)
       local carray3=CCArray:create()
       carray3:addObject(spa)
       carray3:addObject(callFuncmusic)
       local spa3=CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local seq=CCSequence:create(acArr)
        star3_1:runAction(seq);
    
    end
    
    local function createBlockActionStarThree()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(3);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, 1);
        local scaleBy = CCScaleTo:create(starTime, 0.8);
        local fadeTo = CCFadeTo:create(starTime, 125);
        
        local carray=CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa=CCSpawn:create(carray)
        
        local carray1=CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2=CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, 1);
        local block2 = CCFadeTo:create(0, 255);
        
        local acArr=CCArray:create()
        acArr:addObject(spa2)
        acArr:addObject(block2)
        local callFuncmusic=CCCallFunc:create(playMusic)
       local carray3=CCArray:create()
       carray3:addObject(spa)
       carray3:addObject(callFuncmusic)
       local spa3=CCSpawn:create(carray3)
        acArr:addObject(spa3)
        acArr:addObject(block1)
        local callFunc=CCCallFunc:create(createBlock3InBlock3)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        star2_1:runAction(seq);
    
    end



    if m_starnum==1 then

       local acArr=CCArray:create()
       acArr:addObject(spa2)
       acArr:addObject(block2)
       

       local callFuncmusic=CCCallFunc:create(playMusic)
       local carray3=CCArray:create()
       carray3:addObject(spa)
       carray3:addObject(callFuncmusic)
       local spa3=CCSpawn:create(carray3)

       acArr:addObject(spa3)
       acArr:addObject(block1)
       local seq=CCSequence:create(acArr)
       star1_1:runAction(seq);

    elseif m_starnum==2 then
    
       local acArr=CCArray:create()
       acArr:addObject(spa2)
       acArr:addObject(block2)
       local callFuncmusic=CCCallFunc:create(playMusic)
       local carray3=CCArray:create()
       carray3:addObject(spa)
       carray3:addObject(callFuncmusic)
       local spa3=CCSpawn:create(carray3)
       acArr:addObject(spa3)
       acArr:addObject(block1)
       local callFunc=CCCallFunc:create(createBlockActionStarTwo)
       acArr:addObject(callFunc)
       local seq=CCSequence:create(acArr)
       star1_1:runAction(seq);
       
    elseif m_starnum==3 then
       local acArr=CCArray:create()
       acArr:addObject(spa2)
       acArr:addObject(block2)
       local callFuncmusic=CCCallFunc:create(playMusic)
       local carray3=CCArray:create()
       carray3:addObject(spa)
       carray3:addObject(callFuncmusic)
       local spa3=CCSpawn:create(carray3)
       acArr:addObject(spa3)
       acArr:addObject(block1)
       local callFunc=CCCallFunc:create(createBlockActionStarThree)
       acArr:addObject(callFunc)
       local seq=CCSequence:create(acArr)
       star1_1:runAction(seq);
    
    end

end

function BossBattleScene:checkIsAttackSelf(btdata)
    local isAttackSelf=false
    local effectTB=Split(btdata,"-")
    local firstData=effectTB[1]
    if firstData~=nil then
          if string.sub(firstData,1,1)=="D" then
                isAttackSelf=true
                effectTB[1]=string.sub(firstData,2)
                return isAttackSelf,effectTB[1].."-"..effectTB[2]
          end
    end
    
    return isAttackSelf,nil
end


function BossBattleScene:checkAnimEffectByData(btdata) --根据后台返回的数据得出双方具体的技能动画效果
    local effectTB=Split(btdata,"-")

    if #effectTB>=3 then --只有包含第3位的才可能有技能效果
           local effectData=effectTB[3]
           local attackerData={}
           local beattackerData={}
           local isAttackers=true
           local bjzd=0
           for i=1,string.len(effectData),1 do
                  local oneChar=string.sub(effectData,i,i)

                        if tonumber(oneChar)~=nil then
                             isAttackers=false
                             bjzd=tonumber(oneChar)
                        end

                  if tonumber(oneChar)==nil then
                         if isAttackers==true then
                              table.insert(attackerData,oneChar)
                         else
                               table.insert(beattackerData,oneChar)
                         end
                  end
           end
           return attackerData,beattackerData,effectTB[1].."-"..effectTB[2].."-"..bjzd
    end
    local atkData=effectTB[1]
    if #effectTB>=2 then
        atkData=effectTB[1].."-"..effectTB[2]
    end
    return nil,nil,atkData
end


function BossBattleScene:disposeWhenChangeServer()
    if self.fireTimer~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.fireTimer)
        self.fireTimer=nil
    end
    
    if self.scheIndex~=nil then
        CCDirector:sharedDirector():getScheduler():unscheduleScriptEntry(self.scheIndex)
        self.scheIndex=nil
    end
end

function battleScene:hasSpcSkil(director,stype,tid) --方向1或2、技能类型、坦克id
     if self.spcSkill~=nil then
             local allSkillTB=self.spcSkill[director]
             if allSkillTB[stype]~=nil then
                  for kk,vv in pairs(allSkillTB[stype]) do
                       if  vv==tid then
                          do
                              return true
                          end
                       end
                  end
             end
     end
     return false
end

function BossBattleScene:dispose()
    for k,v in pairs(self.allT1) do
        v:dispose()
        v=nil
    end
    for k,v in pairs(self.allT2) do
        v:dispose()
        v=nil
    end
    self.container=nil
      self.l_container=nil
      self.r_container=nil
      self.l_grossLayer=nil  --草地1层
      self.l_traceLayer=nil    --痕迹2层
      self.l_shellLayer=nil    --飞弹4层
      self.r_grossLayer=nil    --草地1层
      self.r_traceLayer=nil    --痕迹2层
      self.r_shellLayer=nil    --飞弹4层
     self.r_tankLayer=nil    --右边坦克3层
     self.l_tankLayer=nil    --左边坦克3层
     self.r_bombLayer=nil --右边爆炸效果5层
     self.l_bombLayer=nil --左边爆炸效果5层
     self.endBtnItemMenu=nil
     self.allT1=nil
     self.allT1={}
     self.allT2=nil
     self.allT2={}
     self.tickIndex=1
     self.leftPlayerSp=nil
     self.rightPlayerSp=nil
     self.VSp=nil
     self.SSp=nil
     self.battleData=nil
      self.scheIndex=nil
    self.hhNum=1
    self.startFire=false
    self.lFireIndex=1
    self.rFireIndex=1
    self.nextFire=0
    self.isBattleEnd=false
    self.battleReward=nil
    self.battleAcReward=nil
    self.isBattleing=false
	self.isAttacker=nil
    self.isReport=false
    self.isFuben=false
    self.isWin=nil  --是否胜利(攻击者)
    self.l_ShakeStTime=0 --左边震动开始时间
    self.r_ShakeStTime=0 --右边震动开始时间
    self.l_isShakeing=false
    self.r_isShakeing=false
    self.fastTickIndex=0
    self.serverWarType=nil
    self.serverWarTeam=nil
    self.heroData=nil
    self.heroSpTb={}
    self.isShowHero=false
    G_releaseHeroImage()
    self.firstValue1=1000
    self.firstValue2=1000
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ship/tankRestraint.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("ship/tankRestraint.pvr.ccz")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/cityR1_mi.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/cityR2_mi.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/r1_mi.jpg")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/r2_mi.jpg")
    if platCfg.platCfgNewWayAddTankImage then
      self:removeRes()
    end
end



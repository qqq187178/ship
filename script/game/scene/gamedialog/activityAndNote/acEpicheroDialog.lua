
acEpicheroDialog=commonDialog:new()

function acEpicheroDialog:new()
	local nc={}
    nc.oneTrainBtn=nil
    nc.tenTrainBtn=nil
    nc.oneCostNode=nil
    nc.isTodayFlag=true
    nc.pointLbTb={}
    nc.trainItemTb={}
    nc.particleSp=nil
    nc.heroIcon=nil
    nc.fireLeft=nil
    nc.fireRight=nil
    nc.fireUp=nil
    nc.infoBgSp=nil
    nc.tankIdTb={10054,10064,10074,10083}
    nc.shipDieSp={}
    nc.progressHpTb={}
    nc.shuiboTb={}

    nc.wCfg={150,430,150,430}
    nc.hCfg={-320,-320,-500,-500}
    nc.addHeight=20
    if G_isIphone5() == true or G_isIphoneX() == true then
        nc.addHeight=-60
    end

    -- local addSy=0
    if base.herorebirth==1 then
        nc.addHeight=nc.addHeight-20
    end

	setmetatable(nc, self)
	self.__index=self
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBoat/boatBuffSkill.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/acEpichero.plist")
    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBattleImage3.plist")
    --旧版战斗图片
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/new_image_battle.plist")
	return nc
end	

function acEpicheroDialog:init2(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acEpicheroDialog:doUserHandler()
  self:showActivityBg(100)
end

function acEpicheroDialog:initTableView()
    self:initShenHe()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    spriteController:addPlist("public/acTopBkg.plist")
    spriteController:addTexture("public/acTopBkg.png")
    self.isTodayFlag=acEpicheroVoApi:isToday()
    self:initLayer()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
end

function acEpicheroDialog:resetTab()
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight-100))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, self.bgLayer:getContentSize().height/2-36))
end	

function acEpicheroDialog:initLayer()
    local addSy=0
    if base.herorebirth==1 then
        addSy=80
    end
    local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(30,30,1,1), function()end)
    backSprite:setAnchorPoint(ccp(0.5,1))
    backSprite:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,150))
    backSprite:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-80-addSy))
    self.bgLayer:addChild(backSprite)

    local function touch(tag,object)
    	PlayEffect(audioCfg.mouseClick)
    	local tabColor={}
        local freeNum=acEpicheroVoApi:getFreeNum()
    	
    	tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}
    	local td=smallDialog:new()
    	local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,tabColor,nil,nil,true)
    	sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    menuItemDesc:setScale(0.8)
  	local menuDesc=CCMenu:createWithItem(menuItemDesc)
  	menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
  	menuDesc:setPosition(ccp(G_VisibleSizeWidth-50, backSprite:getContentSize().height-10))
  	backSprite:addChild(menuDesc)

  	local acLabel=GetTTFLabel(getlocal("activity_timeLabel"),25)
  	acLabel:setAnchorPoint(ccp(0.5,1))
  	acLabel:setPosition(ccp((G_VisibleSizeWidth - 20)*0.5, backSprite:getContentSize().height-10))
  	backSprite:addChild(acLabel)
 	acLabel:setColor(G_ColorGreen)
   
    local acVo=acEpicheroVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,25)
    messageLabel:setAnchorPoint(ccp(0.5,1))
    messageLabel:setPosition(ccp((G_VisibleSizeWidth-20)*0.5, backSprite:getContentSize().height-10-acLabel:getContentSize().height))
    backSprite:addChild(messageLabel)

    local mustgetHero=acEpicheroVoApi:mustGetHero()
    local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
    local heroNameStr=heroVoApi:getHeroName(hid)
 	local desTv,desLabel=G_LabelTableView(CCSizeMake(backSprite:getContentSize().width-20,65),getlocal("activity_epichero_desc",{heroNameStr}),25,kCCTextAlignmentLeft)
 	backSprite:addChild(desTv)
    desTv:setPosition(ccp(10,10))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)

    self:initHeroInfo()
    self:initTrainBtns()
    self:refresh()
end

-- 添加英雄显示信息
function acEpicheroDialog:initHeroInfo()
    local addSy=0
    if base.herorebirth==1 then
        addSy=50
    end
    local function bgClick()
    end
    local infoBgSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),bgClick)
    infoBgSp:setContentSize(CCSizeMake(G_VisibleSizeWidth-30,G_VisibleSizeHeight-260))
    infoBgSp:setAnchorPoint(ccp(0.5,0))
    infoBgSp:setOpacity(0)
    infoBgSp:setPosition(ccp(G_VisibleSizeWidth/2,20))
    self.bgLayer:addChild(infoBgSp,3)
    self.infoBgSp=infoBgSp
    local infoBgH=infoBgSp:getContentSize().height
    self.infoBgH = infoBgH

    local function touchHeroIcon(...)
        PlayEffect(audioCfg.mouseClick)        
        require "luascript/script/game/scene/gamedialog/activityAndNote/acHuoxianmingjiangHeroInfoDialog"

        local mustgetHero=acEpicheroVoApi:mustGetHero()
        local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)

        local td=acHuoxianmingjiangHeroInfoDialog:new(hid,heroProductOrder)
        local dialog=td:init("PanelHeaderPopup.png",self.layerNum+1,CCRect(168, 86, 10, 10),CCSizeMake(600,800),getlocal("report_hero_message"))
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local mustgetHero=acEpicheroVoApi:mustGetHero()
    local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
    local heroIcon=heroVoApi:getHeroIcon(hid,heroProductOrder,true,touchHeroIcon)
    heroIcon:setTouchPriority(-(self.layerNum-1)*20-2)
    heroIcon:setAnchorPoint(ccp(0,1))
    heroIcon:setPosition(50,infoBgH-20-addSy)
    heroIcon:setScale(0.8)
    infoBgSp:addChild(heroIcon,10)
    self.heroIcon=heroIcon
    local heroDesTvSize=CCSizeMake(280,90)
    local desBgSize=CCSizeMake(300,180-addSy*0.6)
    local desBackSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(30,30,1,1),bgClick)
    -- local desBackSprite=LuaCCScale9Sprite:createWithSpriteFrameName("equipBg_gray3.png",CCRect(50,50,1,1),bgClick)
    desBackSprite:setContentSize(desBgSize)
    desBackSprite:setAnchorPoint(ccp(0,1))
    desBackSprite:setPosition(ccp(heroIcon:getPositionX()+heroIcon:getContentSize().width+10,heroIcon:getPositionY()))
    infoBgSp:addChild(desBackSprite)
    local heroNameLabel=GetTTFLabel(heroVoApi:getHeroName(hid),28)
    heroNameLabel:setAnchorPoint(ccp(0,1))
    heroNameLabel:setColor(heroVoApi:getHeroColor(heroProductOrder))
    heroNameLabel:setPosition(ccp(10,desBgSize.height-10))
    desBackSprite:addChild(heroNameLabel)

    local size = G_getLS(22,18)

    local desStr=acEpicheroVoApi:getHeroDescStr(hid)
    local heroDesTv,heroIntroduction=G_LabelTableView(heroDesTvSize,desStr,22,kCCTextAlignmentLeft)
    desBackSprite:addChild(heroDesTv)
    heroDesTv:setPosition(ccp(10,5))
    heroDesTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    heroDesTv:setMaxDisToBottomOrTop(100)
    local function rewardRecordsHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end
    local recordBtn=GetButtonItem("epichero_worldBtnadd.png","epichero_worldBtnadd.png","epichero_worldBtnadd.png",rewardRecordsHandler,11,nil,nil)
    recordBtn:setScale(0.7)
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(0,1))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(G_VisibleSizeWidth-recordBtn:getContentSize().width*recordBtn:getScaleX()-15,infoBgH-55-addSy))
    infoBgSp:addChild(recordMenu)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),22,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2,-5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)

    local pointData=acEpicheroVoApi:getPointData()
    local maxPoint=acEpicheroVoApi:getMaxPoint()
    

    local bg=LuaCCScale9Sprite:createWithSpriteFrameName("epichero_bkg2.png",CCRect(146, 83, 1, 1),bgClick)
    bg:setContentSize(CCSizeMake(590,370))
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-460+self.addHeight))
    self.bgLayer:addChild(bg,2)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local bg2=CCSprite:create("public/epichero_bkg1.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    
    bg2:setAnchorPoint(ccp(0.5,1))
    bg2:setPosition(ccp(G_VisibleSizeWidth*0.5,bg:getPositionY()-2))
    self.bgLayer:addChild(bg2)

    for i=1,4 do
        local function itemTouchHandler()
            local reward=acEpicheroVoApi:getClientReward()
            reward=FormatItem(reward[i])
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardItemDialog("TankInforPanel.png",CCSizeMake(550,450),CCRect(130, 50, 1, 1),getlocal("activity_epichero_rewardPrompt1"),reward,false,self.layerNum+1)
        end
        local pic = tankCfg[self.tankIdTb[i]].iconBig
        local shipSp=LuaCCSprite:createWithSpriteFrameName(pic,itemTouchHandler)
        
        self.shipDieSp[i] = CCNode:create()
        infoBgSp:addChild(self.shipDieSp[i],6)
        self.shipDieSp[i]:setPosition(ccp(self.wCfg[i],infoBgH+self.hCfg[i]+self.addHeight))
        self.shipDieSp[i]:setVisible(false)

        local waveCfg = {
              {ccp(71-65,35-41),1.5,255,0},
              {ccp(47-65,35-45),0.8,200,0},
              {ccp(69-65,35-61),0.5,255,-16},
              {ccp(102-65,35-33),0.7,255,0},
              {ccp(25-65,35-13),1.1,200,0},
              {ccp(107-65,35-58),1.1,200,0},
          }

          local diePic = "newBoatDie.png"
          if tankCfg[self.tankIdTb[i]].type == 2 or tankCfg[self.tankIdTb[i]].type == 4 then
              diePic = "newBoatDie2.png"
          end
          local dieSp = CCSprite:createWithSpriteFrameName(diePic)
          self.shipDieSp[i]:addChild(dieSp,7)

          --水波
          for k,v in pairs(waveCfg) do
            local mzArr=CCArray:create()
            local wave1 = CCSprite:createWithSpriteFrameName("newBoatDie_wave_1.png")
            for kk=1,10 do
                local nameStr="newBoatDie_wave_"..kk..".png"
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                mzArr:addObject(frame)
            end
            local animation=CCAnimation:createWithSpriteFrames(mzArr)
            animation:setDelayPerUnit(0.08)
            local animate=CCAnimate:create(animation)
            wave1:runAction(CCRepeatForever:create(animate))
            wave1:setPosition(v[1])
            wave1:setScale(v[2])
            wave1:setOpacity(v[3])
            wave1:setRotation(v[4])
            self.shipDieSp[i]:addChild(wave1)
        end

        local mzArr=CCArray:create()
        local mzSp=CCSprite:createWithSpriteFrameName("newDie_1.png")--命中动画
        for kk=1,14 do
          local nameStr="newDie_"..kk..".png"
          local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
          mzArr:addObject(frame)
        end

        local animation=CCAnimation:createWithSpriteFrames(mzArr)
        animation:setDelayPerUnit(0.08)
        local animate=CCAnimate:create(animation)

        local repeatForever=CCRepeatForever:create(animate)
        mzSp:runAction(repeatForever)

        mzSp:setPosition(5,51)
        self.shipDieSp[i]:addChild(mzSp,8)

        local moveTo1 = CCMoveTo:create(1,ccp(self.wCfg[i],infoBgH+self.hCfg[i]+self.addHeight+5))
        local moveTo2 = CCMoveTo:create(1,ccp(self.wCfg[i],infoBgH+self.hCfg[i]+self.addHeight))
        local seq = CCSequence:createWithTwoActions(moveTo1,moveTo2)
        self.shipDieSp[i]:runAction(CCRepeatForever:create(seq))


        if shipSp then
            shipSp:setPosition(self.wCfg[i],infoBgH+self.hCfg[i]+self.addHeight)
            shipSp:setTouchPriority(-(self.layerNum-1)*20-1)
            shipSp:setScale(0.5)
            shipSp:setFlipX(true)
            infoBgSp:addChild(shipSp,5)
            self.trainItemTb[i]=shipSp

            local point=0
            if pointData and pointData[i] then
                point=pointData[i]
            end
            local sy = shipSp:getContentSize().height-10
            local progressBg=CCSprite:createWithSpriteFrameName("rebel_barBg.png")
            progressBg:setScaleX(368/progressBg:getContentSize().width)
            progressBg:setScaleY(3)
            progressBg:setOpacity(200)
            progressBg:setPosition(shipSp:getContentSize().width*0.5,sy)
            shipSp:addChild(progressBg)
            local progressHp=CCSprite:createWithSpriteFrameName("rebel_bar.png")
            progressHp:setTag(101)
            progressHp:setAnchorPoint(ccp(0,0.5))
            progressHp:setScaleX((maxPoint-point)/maxPoint*360/progressHp:getContentSize().width)
            progressHp:setScaleY(3)
            progressHp:setPosition(shipSp:getContentSize().width*0.5-180,sy)
            shipSp:addChild(progressHp)
            self.progressHpTb[i]=progressHp

            local lbHp=GetTTFLabel((maxPoint-point).."/"..maxPoint,30)
            lbHp:setTag(103)
            lbHp:setPosition(shipSp:getContentSize().width*0.5,sy)
            shipSp:addChild(lbHp)
            self.pointLbTb[i]=lbHp
        end
        
    end

end

function acEpicheroDialog:initTrainBtns()
    local strSize=25
    if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage() =="in" then
        strSize=22
    end
    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 判断是不是免费
        local freeFlag=acEpicheroVoApi:isFree()
        self:trainHandler(1,freeFlag)
    end
    local oneTrainBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",onceTrainHandler,nil,self.btnLab1,strSize,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth/2-150,25))
    self.bgLayer:addChild(oneTrainMenu)
    self.oneTrainBtn=oneTrainBtn

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCost=acEpicheroVoApi:getOneCost()
    local oneCostLb=GetTTFLabel(tostring(oneCost),22)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width/2,oneTrainBtn:getContentSize().height))

    local function tenTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:trainHandler(2,false)
    end
    local tenTrainBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",tenTrainHandler,nil,self.btnLab2,strSize,11)
    tenTrainBtn:setAnchorPoint(ccp(0.5,0))
    local tenTrainMenu=CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth/2+150,25))
    self.bgLayer:addChild(tenTrainMenu)
    self.tenTrainBtn=tenTrainBtn

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCost=acEpicheroVoApi:getTenCost()
    local tenCostLb=GetTTFLabel(tostring(tenCost),22)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))

end

function acEpicheroDialog:trainHandler(trainType,isFree)
    local isAll = acEpicheroVoApi:isAllTrainCompleted()
    if trainType==1 and isAll then
        local function callback(fn,data)
            local oldHeroList=heroVoApi:getHeroList()
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then 
                local content={}
                local msgContent={}
                local completeFlag=false
                local allCompleteFlag=false
                local pointType
                local heroExistStr=""
                if sData.data.report then
                    self:addForbidLayer(nil)
                    local attData={}
                    for k,v in pairs(sData.data.report) do
                        local trainCompleteFlag=false
                        local awardTb=FormatItem(v[2]) or {}
                        local reward=awardTb[1]
                        table.insert(content,{award=reward,point=0,index=k})
                        local existStr=""
                        local showStr=""
                        local color=G_ColorWhite
                        if reward.type=="h" then
                            local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
                            if heroIsExist==true then
                                if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(reward.key)==true then
                                    existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                                    if addNum and addNum>0 then
                                        local pid=heroCfg.getSkillItem
                                        local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                        bagVoApi:addBag(id,addNum)
                                    end
                                else
                                    if newProductOrder then
                                        existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                                    else
                                        existStr=","..getlocal("alreadyHasDesc",{addNum})
                                    end
                                end
                                heroExistStr=getlocal("congratulationsGet",{reward.name})..existStr
                            elseif heroIsExist==false then
                                local vo=heroVo:new()
                                vo.hid=reward.key
                                vo.level=1
                                vo.points=0
                                vo.productOrder=reward.num
                                vo.skill={}
                                table.insert(oldHeroList,vo)
                                -- heroVoApi:getNewHeroChat(reward.key)
                                if vo.productOrder and vo.productOrder>=2 then
                                    local star=heroVoApi:getHeroStars(vo.productOrder)
                                    local name=heroVoApi:getHeroName(vo.hid)
                                    local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_epichero_title"),star,name}}
                                    chatVoApi:sendSystemMessage(message)
                                end
                            end
                            showStr=getlocal("congratulationsGet",{reward.name})..existStr
                            color=G_ColorYellowPro
                            local flag=acEpicheroVoApi:isMultiplier() --是否翻倍
                            local mustgetHero=acEpicheroVoApi:mustGetHero()
                            local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
                            if flag==true and hid==reward.key then
                                acEpicheroVoApi:multiplierDone()
                                trainCompleteFlag=true
                            end
                        else
                            showStr=getlocal("congratulationsGet",{reward.name .. "*" .. reward.num})
                        end
                        table.insert(msgContent,{showStr,color})
                        G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
                    end
                    
                    local function showRewards()
                        if trainType==1 then
                            local freeFlag=acEpicheroVoApi:isFree()
                            local cost=0
                            if freeFlag==false then
                                cost=acEpicheroVoApi:getOneCost()
                            end
                            local function callback()
                               self:trainHandler(1,freeFlag)
                            end
                            local dialogH=500
                            local addDesc=""
                            local rewardPromptStr=""
                            if allCompleteFlag==true then
                                local mustgetHero=acEpicheroVoApi:mustGetHero()
                                local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
                                addDesc=getlocal("activity_epichero_trainAllComplete",{heroProductOrder,heroVoApi:getHeroName(hid)})
                                dialogH=dialogH+60
                            elseif completeFlag==true then
                                rewardPromptStr=getlocal("activity_epichero_rewardPrompt1")
                                dialogH=dialogH+60
                            end
                            if heroExistStr and heroExistStr~="" then
                                dialogH=dialogH+80
                            end
                            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                            acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,dialogH),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),rewardPromptStr,heroExistStr,content,false,self.layerNum+1,addDesc,getlocal("confirm"),nil,self.againBuyStr,callback,cost)
                        end
                        self:removeForbidLayer()
                    end
                    showRewards()
                    acEpicheroVoApi:updateData(sData.data.epichero)
                    self:refresh()

                end

            end
        end

        socketHelper:epichero(2,nil,nil,callback)
        do return end
    end

    local cost
    if tonumber(trainType)==1 then
        cost=acEpicheroVoApi:getOneCost()
    elseif tonumber(trainType)==2 then
        cost=acEpicheroVoApi:getTenCost()
    end
    if cost==nil then
        do return end
    end
    if playerVoApi:getGems()<cost and isFree==false then
        GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
        return
    end
    local function callback(fn,data)
        local oldHeroList=heroVoApi:getHeroList()
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data then 

            self:addForbidLayer(nil)

            if (isFree==false and trainType==1) or trainType==2 then
                playerVoApi:setValue("gems",playerVoApi:getGems()-cost)
            end
            local content={}
            local msgContent={}
            local completeFlag=false
            local allCompleteFlag=false
            local pointType
            local heroExistStr=""

            -- sData.data.epichero={}
            --   sData.data.epichero.hReward={{p={p965=1}}}
              local bottomStr=""
              if base.harmonyversion==1 and sData.data.epichero and sData.data.epichero.hReward then
                  local rd=FormatItem(sData.data.epichero.hReward[1])[1]
                  G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                  bottomStr=getlocal("sh_activity_equipSearch_buy_award",{rd.name,rd.num})
              end
            if sData.data.report then
                local attData={}
                for k,v in pairs(sData.data.report) do
                    if v[1]==2 then
                        local item=v[2] --奖励内容
                        local pointType = item[1]--攻击位置--培养的类型
                        local point=item[2] --本次该类型的积分
                        local isBaoji=item[3]==1--是否暴击
                        local allDone=acEpicheroVoApi:isAllTrainCompleted()
                        --在加积分前先判断是不是已经完成所有项
                        if allDone==true then
                            acEpicheroVoApi:clearAc()
                        end
                        --加对应的积分
                        acEpicheroVoApi:setTrainPoint(pointType,point)
                        --加完积分后再次判断有没有完成所有的积分项
                        completeFlag=acEpicheroVoApi:isTrainCompleted(pointType)
                        allCompleteFlag=acEpicheroVoApi:isAllTrainCompleted()
                        if trainType==2 then
                            if completeFlag==true then
                                --单个击杀
                            end
                            if allCompleteFlag==true then
                                --全部完成
                                acEpicheroVoApi:clearAc()
                            end
                        end

                        print(isBaoji)
                        if trainType==1 then
                            self:playAttEffect(pointType, point, isBaoji, completeFlag==1)
                        else
                            
                            if attData[pointType]==nil then
                                self:playAttEffect(pointType, point, isBaoji, completeFlag==1, true, 0)
                                attData[pointType]=0
                            else
                                attData[pointType]=attData[pointType]+1
                                self:playAttEffect(pointType, point, isBaoji, completeFlag==1, true, 0.1*attData[pointType])
                            end
                            
                        end
                        
                        
                    else
                        local trainCompleteFlag=false
                        local awardTb=FormatItem(v[2]) or {}
                        local reward=awardTb[1]
                        table.insert(content,{award=reward,point=0,index=k})
                        local existStr=""
                        local showStr=""
                        local color=G_ColorWhite
                        if reward.type=="h" then
                            local type,heroIsExist,addNum,newProductOrder=heroVoApi:getNewHeroData(reward,oldHeroList)
                            if heroIsExist==true then
                                if heroVoApi:heroHonorIsOpen()==true and  heroVoApi:getIsHonored(reward.key)==true then
                                    existStr=","..getlocal("hero_honor_recruit_honored_hero",{addNum})
                                    if addNum and addNum>0 then
                                        local pid=heroCfg.getSkillItem
                                        local id=(tonumber(pid) or tonumber(RemoveFirstChar(pid)))
                                        bagVoApi:addBag(id,addNum)
                                    end
                                else
                                    if newProductOrder then
                                        existStr=","..getlocal("hero_breakthrough_desc",{newProductOrder})
                                    else
                                        existStr=","..getlocal("alreadyHasDesc",{addNum})
                                    end
                                end
                                heroExistStr=getlocal("congratulationsGet",{reward.name})..existStr
                            elseif heroIsExist==false then
                                local vo=heroVo:new()
                                vo.hid=reward.key
                                vo.level=1
                                vo.points=0
                                vo.productOrder=reward.num
                                vo.skill={}
                                table.insert(oldHeroList,vo)
                                -- heroVoApi:getNewHeroChat(reward.key)
                                if vo.productOrder and vo.productOrder>=2 then
                                    local star=heroVoApi:getHeroStars(vo.productOrder)
                                    local name=heroVoApi:getHeroName(vo.hid)
                                    local message={key="activity_mjpy_notice",param={G_getShowNameForGm(playerVoApi:getUid(),playerVoApi:getPlayerName()),getlocal("activity_epichero_title"),star,name}}
                                    chatVoApi:sendSystemMessage(message)
                                end
                            end
                            showStr=getlocal("congratulationsGet",{reward.name})..existStr
                            color=G_ColorYellowPro
                            local flag=acEpicheroVoApi:isMultiplier() --是否翻倍
                            local mustgetHero=acEpicheroVoApi:mustGetHero()
                            local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
                            if flag==true and hid==reward.key then
                                acEpicheroVoApi:multiplierDone()
                                trainCompleteFlag=true
                            end
                        else
                            local addStr=""
                            if v[1]==3 then
                                color=G_ColorRed
                                addStr = getlocal("activity_epichero_rewardPrompt1")
                            end
                            showStr=getlocal("congratulationsGet",{addStr..reward.name .. "*" .. reward.num})
                        end
                        table.insert(msgContent,{showStr,color})
                        G_addPlayerAward(reward.type,reward.key,reward.id,reward.num,nil,true)
                    end
                end
                
                local function showRewards()
                    if trainType==1 then
                        local freeFlag=acEpicheroVoApi:isFree()
                        local cost=0
                        if freeFlag==false then
                            cost=acEpicheroVoApi:getOneCost()
                        end
                        local function callback()
                           self:trainHandler(1,freeFlag)
                        end
                        local dialogH=500
                        local addDesc=""
                        local rewardPromptStr=""
                        if allCompleteFlag==true then
                            local mustgetHero=acEpicheroVoApi:mustGetHero()
                            local hid,heroProductOrder=acEpicheroVoApi:getHidandheroProductOrder(mustgetHero)
                            addDesc=getlocal("activity_epichero_trainAllComplete",{heroProductOrder,heroVoApi:getHeroName(hid)})
                            dialogH=dialogH+60
                        elseif completeFlag==true then
                            rewardPromptStr=getlocal("activity_epichero_rewardPrompt1")
                            dialogH=dialogH+60
                        end
                        if heroExistStr and heroExistStr~="" then
                            dialogH=dialogH+80
                        end
                        require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                        acMingjiangpeiyangSmallDialog:showGetRewardItemsDialog("TankInforPanel.png",CCSizeMake(550,dialogH),CCRect(130, 50, 1, 1),rewardPromptStr,bottomStr,heroExistStr,content,false,self.layerNum+1,addDesc,getlocal("confirm"),nil,self.againBuyStr,callback,cost)
                    elseif trainType==2 then
                        if content and SizeOfTable(content)>0 then
                            local function confirmHandler()
                            end
                            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                            acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),"",content,nil,true,self.layerNum+1,confirmHandler,true,true,nil,nil,nil,msgContent,nil,nil,nil,nil,nil,nil,nil,bottomStr)
                        end  
                    end
                    self:removeForbidLayer()
                end
                local function cabFun( ... )
                    showRewards()
                    self:refresh()
                end
                local delay = CCDelayTime:create(2)
                local func = CCCallFunc:create(cabFun)
                local aArr=CCArray:create()
                aArr:addObject(delay)
                aArr:addObject(func)
                local  cfseq=CCSequence:create(aArr)
                self.bgLayer:runAction(cfseq)
            end

            acEpicheroVoApi:updateData(sData.data.epichero)
        end
    end
    local num=1
    if trainType==2 then
        num=10
    end
    socketHelper:epichero(1,isFree,num,callback)
end

function acEpicheroDialog:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data==nil or sData.data.epichero==nil then
                return
            end
            local function showNoRecord()
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
            end
            if sData.data.epichero.rlog==nil then
                showNoRecord()
                do return end
            end

            local record={}
            if sData.data.epichero.rlog then
                for k,v in pairs(sData.data.epichero.rlog) do
                    -- local v=s[1]
                    reward=v[1][1]
                    reward=FormatItem(reward)
                    local rtype=v[3]
                    local colorTb={nil,G_ColorYellowPro,nil}
                    local desc=getlocal("activity_epichero_award_history_lab1")
                    if rtype==1 then
                        desc=getlocal("activity_epichero_award_history_lab1")
                    elseif rtype==2 then
                        desc=getlocal("activity_epichero_rewardPrompt1")
                    elseif rtype==3 then
                        desc=getlocal("activity_epichero_rewardPrompt2")
                    end
                    if v[1] and SizeOfTable(v[1])>2 then
                        desc=getlocal("activity_epichero_btn2")
                        reward={}
                        for m,n in pairs(v[1]) do
                            table.insert(reward,FormatItem(n)[1])
                        end
                    end
                    table.insert(record,{award=reward,time=v[2],desc=desc,colorTb=colorTb})
                end
            end
            local function sortFunc(a,b)
                if a and b and a.time and b.time then
                    return tonumber(a.time)>tonumber(b.time)
                end
            end
            table.sort(record,sortFunc)
            local recordCount=SizeOfTable(record)
            if recordCount==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end
            local function confirmHandler()
            end
            require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
            acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,20)
        end
    end
    socketHelper:epichero(3,nil,nil,callback)
end

function acEpicheroDialog:playAttEffect10(idx,attNum,isBaoji,isDie,time)
    local posx=self.wCfg[idx]
    local posy=self.infoBgH+self.hCfg[idx]+self.addHeight
    local midPos=ccp(posx+100,posy+100)

    local m_shellSp=CCSprite:createWithSpriteFrameName("paodan.png")
    m_shellSp:setAnchorPoint(ccp(0.5,0.5))
    m_shellSp:setPosition(ccp(posx+200,posy+200))
    m_shellSp:setRotation(120)
    self.infoBgSp:addChild(m_shellSp)
    m_shellSp:setVisible(false)

    shellMVto=CCMoveTo:create(0.1,midPos)
    shellMV=CCMoveTo:create(0.1,ccp(posx,posy))
    local function moveEnd()
        m_shellSp:removeFromParentAndCleanup(true)
        m_shellSp=nil

        if isDie==true then --被摧毁 
             PlayEffect(audioCfg.battle_death)
        else  
             effectPath=audioCfg.tankHit
             PlayEffect(effectPath)       
        end
        self:playDieAnim(idx, isDie)

        local subLifeLb
        if isBaoji==true then
           subLifeLb=GetBMLabel(-attNum,G_FontSrcDouble,35)
        else
           subLifeLb=GetBMLabel(-attNum,G_FontSrc,30)
        end
        self.infoBgSp:addChild(subLifeLb,8)
        subLifeLb:setAnchorPoint(ccp(0.5,0.5))
        subLifeLb:setPosition(ccp(posx,posy))
        subLifeLb:setScale(0.8)

        local function over1()
            subLifeLb:removeFromParentAndCleanup(true)
            subLifeLb=nil
        end
        
        local  ffunc=CCCallFuncN:create(over1)
        local moveto1 = CCMoveTo:create(0.5,ccp(posx,posy+100))
        local moveArr = CCArray:create()
        moveArr:addObject(moveto1)
        moveArr:addObject(ffunc)
        local moveSeq = CCSequence:create(moveArr)
        subLifeLb:runAction(moveSeq)
    end
    local function showShell()
        m_shellSp:setVisible(true)
    end
    local delay = CCDelayTime:create(math.random(1,3)*0.1+time)
    local sArr = CCArray:create()
    local  sfun=CCCallFuncN:create(showShell)
    local  ffunc=CCCallFuncN:create(moveEnd)
    sArr:addObject(delay)
    sArr:addObject(sfun)
    sArr:addObject(shellMVto)
    sArr:addObject(shellMV)
    sArr:addObject(ffunc)
    local fseq = CCSequence:create(sArr)
    m_shellSp:runAction(fseq)

    if self.shuiboTb[idx]==nil then
        self:refresh()
    end
end

function acEpicheroDialog:playAttEffect(idx,attNum,isBaoji,isDie,isTen,time)
    local function callFun()
        local posx=self.wCfg[idx]
        local posy=self.infoBgH+self.hCfg[idx]+self.addHeight
        local midPos=ccp(posx+100,posy+100)

        local m_shellSp=CCSprite:createWithSpriteFrameName("paodan.png")
        m_shellSp:setAnchorPoint(ccp(0.5,0.5))
        m_shellSp:setPosition(ccp(posx+200,posy+200))
        m_shellSp:setRotation(120)
        self.infoBgSp:addChild(m_shellSp)
        m_shellSp:setVisible(false)

        shellMVto=CCMoveTo:create(0.1,midPos)
        shellMV=CCMoveTo:create(0.1,ccp(posx,posy))
        local function moveEnd()
            m_shellSp:removeFromParentAndCleanup(true)
            m_shellSp=nil

            if isDie==true then --被摧毁 
                 PlayEffect(audioCfg.battle_death)
            else  
                 effectPath=audioCfg.tankHit
                 PlayEffect(effectPath)       
            end
            self:playDieAnim(idx, isDie)

            local subLifeLb
            if isBaoji==true then
               subLifeLb=GetBMLabel(-attNum,G_FontSrcDouble,35)
            else
               subLifeLb=GetBMLabel(-attNum,G_FontSrc,30)
            end
            self.infoBgSp:addChild(subLifeLb,8)
            subLifeLb:setAnchorPoint(ccp(0.5,0.5))
            subLifeLb:setPosition(ccp(posx,posy))
            subLifeLb:setScale(0.8)

            local function over1()
                subLifeLb:removeFromParentAndCleanup(true)
                subLifeLb=nil
            end
            
            local  ffunc=CCCallFuncN:create(over1)
            local moveto1 = CCMoveTo:create(0.5,ccp(posx,posy+100))
            local moveArr = CCArray:create()
            moveArr:addObject(moveto1)
            moveArr:addObject(ffunc)
            local moveSeq = CCSequence:create(moveArr)
            subLifeLb:runAction(moveSeq)

           
            self.trainItemTb[idx]:setColor(G_ColorRed)
            local function colorBack( ... )
               self.trainItemTb[idx]:setColor(G_ColorWhite)
            end
            local delay = CCDelayTime:create(0.3)
            local func = CCCallFunc:create(colorBack)
            local aArr=CCArray:create()
            aArr:addObject(delay)
            aArr:addObject(func)
            local  cfseq=CCSequence:create(aArr)
            self.trainItemTb[idx]:runAction(cfseq)
            
            local p = 10
            local moveto1 = CCMoveTo:create(0.06,ccp(posx-p,posy))
            local moveto2 = CCMoveTo:create(0.1,ccp(posx+p,posy))
            local moveback = CCMoveTo:create(0.06,ccp(posx,posy))
            local moveArr = CCArray:create()
            moveArr:addObject(moveto1)
            moveArr:addObject(moveto2)
            moveArr:addObject(moveback)
            local moveSeq = CCSequence:create(moveArr)
            self.trainItemTb[idx]:runAction(moveSeq)
        end
        local function showShell()
            m_shellSp:setVisible(true)
        end
        local delay = CCDelayTime:create(math.random(1,3)*0.1)
        local sArr = CCArray:create()
        local  sfun=CCCallFuncN:create(showShell)
        local  ffunc=CCCallFuncN:create(moveEnd)
        sArr:addObject(delay)
        sArr:addObject(sfun)
        sArr:addObject(shellMVto)
        sArr:addObject(shellMV)
        sArr:addObject(ffunc)
        local fseq = CCSequence:create(sArr)
        m_shellSp:runAction(fseq)
    end
    if isTen==true then
        self:playAttEffect10(idx,attNum,isBaoji,isDie,time)
    else
        self:miaoZhun(idx,callFun)
    end
end

function acEpicheroDialog:miaoZhun(idx,callFun)
    local posx=self.trainItemTb[idx]:getContentSize().width*0.5
    local posy=self.trainItemTb[idx]:getContentSize().height-120

    local cha = 60
     local time = 0.6
     local  eSp1 = CCSprite:createWithSpriteFrameName("buffG_efect.png")
     eSp1:setPosition(ccp(posx+cha,posy+cha))
     eSp1:setAnchorPoint(ccp(0.5,0.5))
     self.trainItemTb[idx]:addChild(eSp1,10)
     eSp1:setTag(107)
     -- eSp1:setScale(2)
     local  eSp2 = CCSprite:createWithSpriteFrameName("buffG_efect.png")
     eSp2:setPosition(ccp(posx-cha,posy-cha))
     eSp2:setAnchorPoint(ccp(0.5,0.5))
     self.trainItemTb[idx]:addChild(eSp2,10)
     -- eSp2:setScale(2)
     eSp2:setTag(108)
     local moveTo1=CCMoveTo:create(time,ccp(posx,posy))
     local moveTo2=CCMoveTo:create(time,ccp(posx,posy))
     
     local function callBack1()
        --eSp1:removeFromParentAndCleanup(true)
     end
     local callFunc1=CCCallFunc:create(callBack1)
     local acArr1=CCArray:create()
     local delay1=CCDelayTime:create(time)
     acArr1:addObject(moveTo1)
     acArr1:addObject(delay1)
     acArr1:addObject(callFunc1)
     local seq1=CCSequence:create(acArr1)
     local function callBack2()
        if eSp1 and eSp2 then
          print("esp1.....eSp2")
          eSp1:removeFromParentAndCleanup(true)
          esp1=nil
          eSp2:removeFromParentAndCleanup(true)
          eSp2=nil
        end
        if callFun then
            callFun()
        end
     end
     local callFunc2=CCCallFunc:create(callBack2)
     local acArr2=CCArray:create()
     local delay2=CCDelayTime:create(time)
     acArr2:addObject(moveTo2)
     acArr2:addObject(delay2)
     acArr2:addObject(callFunc2)
     
     local seq2=CCSequence:create(acArr2)

     eSp1:runAction(seq1)
     eSp2:runAction(seq2)
end

function acEpicheroDialog:playDieAnim(idx, isDie) --播放被攻击动画
    local dieSp=CCSprite:createWithSpriteFrameName("newHitShip8_1.png")
    local animArr=CCArray:create()
 
   for kk=1,20 do
      local nameStr="newHitShip8_"..kk..".png"
      local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
      animArr:addObject(frame)
   end

   local function spCallBack()
      dieSp:stopAllActions()
      dieSp:removeFromParentAndCleanup(true)
   end
   local funcHandler=CCCallFunc:create(spCallBack)
   
   local animation=CCAnimation:createWithSpriteFrames(animArr)
   animation:setDelayPerUnit(0.08)
   local animate=CCAnimate:create(animation)
   -- local delay=CCDelayTime:create((0.3))
   local arr = CCArray:create()
   -- arr:addObject(delay)
   arr:addObject(animate)
   arr:addObject(funcHandler)
   local seq = CCSequence:create(arr)
   dieSp:runAction(seq)
   dieSp:setAnchorPoint(ccp(0.5,0))
   self.infoBgSp:addChild(dieSp,7)

   local posx=self.wCfg[idx]
   local posy=self.infoBgH+self.hCfg[idx]+self.addHeight
   dieSp:setPosition(ccp(posx,posy-120))
end

function acEpicheroDialog:eventHandler(handler,fn,idx,cel)

end

function acEpicheroDialog:refresh()
    local pointData=acEpicheroVoApi:getPointData()
    local maxPoint=acEpicheroVoApi:getMaxPoint()
    for i=1,4 do
        local point=pointData[i] or 0
        if self.pointLbTb and self.pointLbTb[i] then
            self.pointLbTb[i]:setString((maxPoint-point).."/"..maxPoint)
            self.progressHpTb[i]:setScaleX((maxPoint-point)/maxPoint*360/self.progressHpTb[i]:getContentSize().width)
            if maxPoint-point<1 then
                if self.shuiboTb[i] then
                    self.shuiboTb[i]:removeFromParentAndCleanup(true)
                    self.shuiboTb[i] = nil
                end

                self.trainItemTb[i]:setVisible(false)
                self.shipDieSp[i]:setVisible(true)
            else
                if self.shuiboTb[i]==nil then
                    local particleS = CCParticleSystemQuad:create("boatImage/Ripple.plist")
                    particleS:setPositionType(kCCPositionTypeGrouped)
                    particleS:setPosition(self.trainItemTb[i]:getPositionX(),self.trainItemTb[i]:getPositionY())
                    particleS:setScale(1.5)
                    self.infoBgSp:addChild(particleS)
                    self.shuiboTb[i] = particleS
                end

                self.trainItemTb[i]:setVisible(true)
                self.shipDieSp[i]:setVisible(false)
            end
        end
    end
    
    local count=0
    for i=1,4 do
        local pro=acEpicheroVoApi:isTrainCompleted(i)
        if(pro==1)then
            count = count+1
        end
    end
     --领取奖励
    if count==4 then
        self:playFire()
        if self.oneTrainBtn then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("superEquipLimit_tab1_drawBtn"))
            local flickerPos=ccp(self.oneTrainBtn:getContentSize().width/2,self.oneTrainBtn:getContentSize().height/2)
            G_addRectFlicker(self.oneTrainBtn,2.2,1,flickerPos)
        end
        self.tenTrainBtn:setEnabled(false)
        if self.oneCostNode then
            self.oneCostNode:setVisible(false)
        end
    else
        self:removeFire()
        G_removeFlicker(self.oneTrainBtn)
        self.tenTrainBtn:setEnabled(true)

        local freeFlag=acEpicheroVoApi:isFree()
        if freeFlag==false then
            if self.oneTrainBtn and self.tenTrainBtn then
                tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                if self.oneCostNode then
                    self.oneCostNode:setVisible(true)
                end
                self.tenTrainBtn:setEnabled(true)
            end
        else
            if self.oneTrainBtn and self.tenTrainBtn then
                tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                if self.oneCostNode then
                    self.oneCostNode:setVisible(false)
                end
                self.tenTrainBtn:setEnabled(false)
            end
        end
    end

    
end

function acEpicheroDialog:addForbidLayer(touchCallBack)
    local function touch()
       if touchCallBack then
            touchCallBack()
       end
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    end
end

function acEpicheroDialog:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:removeFromParentAndCleanup(true)
        self.forbidLayer=nil
    end
end

function acEpicheroDialog:playFire()
    if self.heroIcon==nil then
        do return end
    end
    if self.fireLeft==nil then
        local leftAni=CCParticleSystemQuad:create("public/acmjpy_sidefire.plist")
        leftAni.positionType=kCCPositionTypeFree
        leftAni:setPosition(ccp(0,self.heroIcon:getContentSize().height*self.heroIcon:getScale()/2+20))
        leftAni:setScale(0.6)
        leftAni:setTag(10001)
        self.heroIcon:addChild(leftAni)
        self.fireLeft=leftAni
    end
    if self.fireRight==nil then
        local rightAni=CCParticleSystemQuad:create("public/acmjpy_sidefire.plist")
        rightAni.positionType=kCCPositionTypeFree
        rightAni:setPosition(ccp(self.heroIcon:getContentSize().width,self.heroIcon:getContentSize().height*self.heroIcon:getScale()/2+20))
        rightAni:setScale(0.6)
        rightAni:setTag(10002)
        self.heroIcon:addChild(rightAni)
        self.fireRight=rightAni
    end
    if self.fireUp==nil then
        local upAni=CCParticleSystemQuad:create("public/acmjpy_upfire.plist")
        upAni.positionType=kCCPositionTypeFree
        upAni:setPosition(ccp(self.heroIcon:getContentSize().width/2,self.heroIcon:getContentSize().height))
        upAni:setScale(0.8)
        upAni:setTag(10003)
        self.heroIcon:addChild(upAni)
        self.fireUp=upAni
    end
end

function acEpicheroDialog:removeFire()
    if self.heroIcon then
        if self.fireLeft then
            self.fireLeft:removeFromParentAndCleanup(true)
            self.fireLeft=nil
        end
        if self.fireRight then
            self.fireRight:removeFromParentAndCleanup(true)
            self.fireRight=nil
        end
        if self.fireUp then
            self.fireUp:removeFromParentAndCleanup(true)
            self.fireUp=nil
        end
    end
end

function acEpicheroDialog:initShenHe()
    local freeNum=acEpicheroVoApi:getFreeNum()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acEpicheroVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_activity_equipSearch_ten_btn")
        self.shenheLb=getlocal("sh_active_epichero_shenHeDesc",{reward.name})
        self.againBuyStr=getlocal("sh_activity_epichero_award_lab1")

        local addSy=0
        if base.herorebirth==1 then
            addSy=12
        end
        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,125+addSy))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,6)
        self.tabStr={"\n",getlocal("sh_activity_epichero_rule5"),"\n",getlocal("sh_activity_epichero_rule4",{freeNum,freeNum}),"\n",getlocal("sh_activity_epichero_rule3",{reward.name}),"\n",getlocal("sh_activity_epichero_rule2"),"\n",getlocal("sh_activity_epichero_rule1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("activity_epichero_btn1")
        self.btnLab2=getlocal("activity_epichero_btn2")
        self.shenheLb=""
        self.againBuyStr=getlocal("activity_epichero_award_lab1")
        self.tabStr={"\n",getlocal("activity_epichero_rule4",{freeNum,freeNum}),"\n",getlocal("activity_epichero_rule3",{acEpicheroVoApi:getPointTimes()}),"\n",getlocal("activity_epichero_rule2"),"\n",getlocal("activity_epichero_rule1",{acEpicheroVoApi:getMaxPoint()}),"\n"}
    end
end

function acEpicheroDialog:removeAnimation()
    if self.particleSp then
        self.particleSp:removeFromParentAndCleanup(true)
        self.particleSp=nil
    end
end

function acEpicheroDialog:dispose()
    self.oneTrainBtn=nil
    self.tenTrainBtn=nil
    self.oneCostNode=nil
    self.isTodayFlag=true
    self.pointLbTb={}
    self.trainItemTb={}
    self.particleSp=nil
    self.heroIcon=nil
    self.fireLeft=nil
    self.fireRight=nil
    self.fireUp=nil
    self.forbidLayer=nil
    self:removeAnimation()
    spriteController:removePlist("public/acEpichero.plist")
    spriteController:removePlist("boatImage/pressedPkg/newBoat/boatBuffSkill.plist")

    --新版战斗图片
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/newBattleImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/newBattleImage3.png")
    --新版战斗图片
    -- spriteController:removeTexture("boatImage/pressedPkg/new_image_battle.plist")
end

function acEpicheroDialog:tick()
    local vo=acEpicheroVoApi:getAcVo()
    if activityVoApi:isStart(vo)==false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
    local todayFlag=acEpicheroVoApi:isToday()
    if todayFlag~=self.isTodayFlag and todayFlag==false then
        self.isTodayFlag=todayFlag
        acEpicheroVoApi:resetFreeNum()
        
        self:refresh()
    else
        self.isTodayFlag=todayFlag
    end
end

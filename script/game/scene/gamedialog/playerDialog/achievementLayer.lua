--成就系统的显示内容
achievementLayer={}

function achievementLayer:new()
    local nc={
        bgLayer = nil,
        effectClipper = nil,--动画层
        upBackSprie = nil,

        share=nil, --玩家分享的成就数据
        layerNum = nil,

        avtLv=0, --当前成就等级
        lastAvtLv=0, --旧的成就等级
        avtLevelLb=nil,

        avtRank=0,--当前成就排名
        avtRankLb=nil,

        avtLike=0,--当天点赞
        avtLikeLb=nil,

        --点赞动画
        likeIcon = nil,
        likeLb = nil,

        mainArrowCfg = nil,
        mainArrowTb = nil,--模块展示左右箭头
        

        tvBg = nil,
        cellHeight=330,
        pos = nil,
        size = nil,
        cellSize = nil,

        sortIdx = nil,
        personAvtCfg = nil,
        serverAvtCfg = nil,
        cellNum = nil,
        moduleAvtTb=nil, --存储各个成就模块的成就完成进度的数据

        refreshListener = nil,

        --动画
        tankBodySp = nil,--船
        gaoguangSp = nil,--高光
        blueLightSp = nil,--蓝色自然光
        whiteLightSp = nil,--白色自然光
        qianPaoGuanSp = nil,--前炮火
        houPaoGuanSp = nil,--后炮火
        gaoLiangSp = nil,--高亮
        qianFireSp = nil,--前开炮动画
        houFireSp = nil,--后开炮动画
        waterSp = nil,--海水
        lightSpRight = nil,--右边的闪电
        lightSpLeft = nil,--左边的闪电
        zidanTb = nil,--动画中子弹集合
        planeTb = nil,--动画中飞机集合


        touchArr={},
        multTouch=false,
        firstOldPos,
        secondOldPos,
        isMoving=false,
        touchEnable=true,
        isMoved=false,
        lastTouchDownPoint=ccp(0,0),
        autoMoveAddPos, 
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function achievementLayer:doUserHandler()
    self.personAvtCfg,self.serverAvtCfg=achievementVoApi:getSortAvtTb(true,true)
	self:updateSortId()
	
    self.moduleAvtTb={}
    for k,v in pairs(self.sortIdx) do
        self:updateModuleAvtProgress(v)
    end
	local avtNum=SizeOfTable(self.personAvtCfg)
	self.cellNum=SizeOfTable(self.sortIdx)
end

function achievementLayer:updateSortId()
    self.sortIdx={}

    for k,v in pairs(self.personAvtCfg) do
        table.insert(self.sortIdx, k)
    end
    -- G_dayin(self.sortIdx)
    local function sortFunc(a,b)
        local asortId,bsortId=tonumber(RemoveFirstChar(self.personAvtCfg[a][1])),tonumber(RemoveFirstChar(self.personAvtCfg[b][1]))
        local unlockFlag1=achievementVoApi:getAvtModuleUnlockFlag(a,self.share) == 1 and true or false
        local unlockFlag2=achievementVoApi:getAvtModuleUnlockFlag(b,self.share) == 1 and true or false
        if unlockFlag1 == true and unlockFlag2 == false then
            return true
        elseif unlockFlag1 == false and unlockFlag2 == true then
            return false
        end
        return asortId<bsortId
    end
    table.sort(self.sortIdx,sortFunc)
    -- G_dayin(self.sortIdx)
end

--更新模块成就进度
function achievementLayer:updateModuleAvtProgress(moduleId)
    local total,cur=0,0
    local flag=0
    for k,v in pairs(self.personAvtCfg[moduleId]) do
        local avtId=v
        local avtcfg = achievementVoApi:getPersonAvtCfgById(avtId)
        for idx,num in pairs(avtcfg.needNum) do
            total=total+1
            flag=achievementVoApi:getAvtState(1,avtId,idx,nil,self.share)
            if flag==2 then --已获得该成就奖励
                cur=cur+1
            end
        end
    end
    for k,v in pairs(self.serverAvtCfg[moduleId]) do
        local avtId=v
        local avtcfg = achievementVoApi:getServerAvtCfgById(avtId)
        for idx,subcfg in pairs(avtcfg.num) do
            for subIdx,num in pairs(subcfg) do
                total=total+1
                flag=achievementVoApi:getAvtState(2,avtId,idx,subIdx,nil,self.share)
                if flag==2 then --已获得该成就奖励
                    cur=cur+1
                end
            end     
        end
    end
    self.moduleAvtTb[moduleId]={cur,total}
end

function achievementLayer:initLayer(layerNum,share,effectLayer)
    self.share=share
    self.layerNum=layerNum
    self:doUserHandler() --初始化一些数据

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")

    G_ap("public/allianceDomain/allianceDomainMiniMap")
    
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("scene/loadingImage/loadingImage.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("scene/loadingImage/loadingImage2.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtAcImages.plist")
    G_ap("public/allianceDomain/allianceDomainImage2")--个人/全服背景条
    local mainEffectSp=CCSprite:create("public/avt_mainbg.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.bgLayer=CCLayer:create()

	local bgWidth,bgHeight=630,140
    if G_isIphone5()==true or G_isIphoneX()==true then
        bgHeight = 160
    end
    self.upBackSprie=LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1),function () end)
    self.upBackSprie:setContentSize(CCSizeMake(bgWidth,bgHeight))
    self.upBackSprie:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(self.upBackSprie,3)
    local iconWidth=80
    if self.share then --分享的数据处理
        self.upBackSprie:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-65)
        local playerIconSp=playerVoApi:getPlayerPhotoSpGroup(self.share.pic,self.share.pic2,"playerPhoto_defaultBox.png",nil,self.share.uid,nil)
        playerIconSp:setAnchorPoint(ccp(0,0.5))
        playerIconSp:setPosition(15,bgHeight/2)
        self.upBackSprie:addChild(playerIconSp)
        playerIconSp:setScale(iconWidth/playerIconSp:getContentSize().width)


        local rightPosX = playerIconSp:getPositionX()+iconWidth+20

        --玩家名字
        local nameLb=GetTTFLabel(self.share.name,G_t4)
        nameLb:setAnchorPoint(ccp(0,1))
        nameLb:setPosition(rightPosX,playerIconSp:getPositionY()+60)
        self.upBackSprie:addChild(nameLb)
        --玩家等级
        local levelLb=GetTTFLabel(getlocal("fightLevel",{self.share.level}),G_t5)
        levelLb:setAnchorPoint(ccp(0,1))
        levelLb:setPosition(rightPosX,playerIconSp:getPositionY()+30)
        self.upBackSprie:addChild(levelLb)

        --玩家战斗力
        local powerLb=GetTTFLabel(getlocal("world_war_power",{FormatNumber(self.share.power)}),G_t5)
        powerLb:setAnchorPoint(ccp(0,0))
        powerLb:setPosition(rightPosX,playerIconSp:getPositionY()-30)
        self.upBackSprie:addChild(powerLb)
        
        local zy=-50
        local idLikeed = (self.share.liked and self.share.liked == 1) and true or false
        if self.share.personAvts then
            if self.share.personAvts.level then
                self.avtLv=self.share.personAvts.level
                self.lastAvtLv=self.avtLv
                --玩家成就等级
                local avtLb=GetTTFLabel(getlocal("achievement_level",{self.avtLv}),G_t5)
                avtLb:setAnchorPoint(ccp(0,0))
                avtLb:setPosition(rightPosX,playerIconSp:getPositionY()-60)
                self.upBackSprie:addChild(avtLb)
            end
        end
        if self.share.showlike then
            self.avtLike=self.share.showlike
            --玩家成就点赞数
            local avtLikeLb=GetTTFLabel(tostring(self.avtLike),G_t5)
            avtLikeLb:setAnchorPoint(ccp(0.5,0))
            avtLikeLb:setPosition(bgWidth-50,zy-55)
            avtLikeLb:setTag(11)
            self.upBackSprie:addChild(avtLikeLb)
        end

        local function updateShowLike(liked,showlike)
            if self and self.share then
                self.share.liked = liked
                self.share.showlike = showlike
                self.avtLike=showlike
                --玩家成就点赞数
                local avtLikeLb=tolua.cast(self.upBackSprie:getChildByTag(11),"CCLabelTTF")
                avtLikeLb:setString(tostring(self.avtLike))
            end
        end
        
        local likeBtn,likeMenu--点赞按钮
        local unLikeBtn,unLikeMenu--取消点赞按钮
        --点赞
        local function likeHandler()
            local function callback()
                likeBtn:setEnabled(false)
                likeMenu:setVisible(false)

                unLikeBtn:setEnabled(true)
                unLikeMenu:setVisible(true)
                self:playLikeAction(true)--播放点赞动画
                achievementVoApi:updateShareData(self.share,self.share.uid,updateShowLike)
            end
            achievementVoApi:doLike(self.share.uid,false,callback)
        end
        local priority=-(self.layerNum-1)*20-6        
        likeBtn = GetButtonItem6("avt_like2.png",likeHandler)
        likeMenu = CCMenu:createWithItem(likeBtn)
        likeMenu:setTouchPriority(priority)
        likeMenu:setPosition(ccp(bgWidth-50,zy))
        self.upBackSprie:addChild(likeMenu)

        --取消点赞
        local function unLikeHandler()
            local function callback()
                likeBtn:setEnabled(true)
                likeMenu:setVisible(true)

                unLikeBtn:setEnabled(false)
                unLikeMenu:setVisible(false)
                self:playLikeAction(false)--播放点赞动画
                achievementVoApi:updateShareData(self.share,self.share.uid,updateShowLike)
            end
            achievementVoApi:doLike(self.share.uid,true,callback)
        end
        unLikeBtn = GetButtonItem6("avt_like1.png",unLikeHandler)
        unLikeMenu = CCMenu:createWithItem(unLikeBtn)
        unLikeMenu:setTouchPriority(priority)
        unLikeMenu:setPosition(ccp(bgWidth-50,zy))
        self.upBackSprie:addChild(unLikeMenu)

        if idLikeed == true then
            likeBtn:setEnabled(false)
            likeMenu:setVisible(false)

            unLikeBtn:setEnabled(true)
            unLikeMenu:setVisible(true)
        else
            likeBtn:setEnabled(true)
            likeMenu:setVisible(true)

            unLikeBtn:setEnabled(false)
            unLikeMenu:setVisible(false)
        end

        self.likeIcon = CCSprite:createWithSpriteFrameName("avt_like1.png")
        self.upBackSprie:addChild(self.likeIcon,3)
        self.likeIcon:setPosition(ccp(bgWidth-50,zy))

        self.likeLb = GetTTFLabel("+1",G_t6)
        self.likeLb:setAnchorPoint(ccp(0,0.5))
        self.likeLb:setPosition(ccp(55,self.likeIcon:getContentSize().height/2))
        self.likeIcon:addChild(self.likeLb,3)

        self.likeIcon:setOpacity(0)
        self.likeLb:setOpacity(0)

        --动态展示
        local function showEffect()
            --打开勋章墙面板
            achievementVoApi:showAchievementWallSmallDialog(self.share,self.layerNum+1)
        end
        G_createBotton(self.upBackSprie,ccp(bgWidth-110,zy),nil,"avt_btnWall.png","avt_btnWall.png","avt_btnWall_down.png",showEffect,1,priority)

        if base.armyUniformSwitch==1 then
            local pic=achievementVoApi:getCJIcon()
            local iconSp=G_addSp(self.upBackSprie, ccp(bgWidth-20, bgHeight*0.5), pic, {anchorCcp=ccp(1,0.5)})
            achievementVoApi:addEffSp(iconSp)
        end
    else
        self.upBackSprie:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-85)
        local avtIconSp=CCSprite:createWithSpriteFrameName("avt_lvBg.png")
        avtIconSp:setAnchorPoint(ccp(0.5,0.5))
        avtIconSp:setPosition(65,bgHeight-avtIconSp:getContentSize().height/2)
        self.upBackSprie:addChild(avtIconSp)

        self.avtLv=achievementVoApi:getAchievementLv()
        self.lastAvtLv=self.avtLv

        self.avtRank=achievementVoApi:getAchievementRank()

        self.avtLike=achievementVoApi:getAchievementLike()

        --成就等级
        local avtLevelLb=GetTTFLabel(self.avtLv,G_t9)
        avtLevelLb:setAnchorPoint(ccp(0.5,0.5))
        avtLevelLb:setPosition(avtIconSp:getPositionX(),avtIconSp:getPositionY()+30)
        self.upBackSprie:addChild(avtLevelLb)
        self.avtLevelLb=avtLevelLb

        local avtLevelLb=GetTTFLabelWrap(getlocal("achievement_level2"),G_getLS(G_t5,16),CCSizeMake(120,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
        avtLevelLb:setAnchorPoint(ccp(0.5,0.5))
        avtLevelLb:setPosition(avtIconSp:getPositionX(),avtIconSp:getPositionY()-23)
        self.upBackSprie:addChild(avtLevelLb)

        local rightPosX = 150

        --成就排行
        local avtRankLb=GetTTFLabel(getlocal("achievement_rank",{self.avtRank > 0 and self.avtRank or getlocal("activity_fbReward_rankLow10")}),G_t5)
        avtRankLb:setAnchorPoint(ccp(0,1))
        avtRankLb:setPosition(rightPosX,bgHeight/2 + 60)
        self.upBackSprie:addChild(avtRankLb)
        self.avtRankLb=avtRankLb

        --成就点赞
        local avtLikeLb=GetTTFLabel(getlocal("achievement_like",{self.avtLike}),G_t5)
        avtLikeLb:setAnchorPoint(ccp(0,0.5))
        avtLikeLb:setPosition(rightPosX,bgHeight/2)
        self.upBackSprie:addChild(avtLikeLb)
        self.avtLikeLb=avtLikeLb

        self:createUnlockEffectLb()

        if base.armyUniformSwitch==1 then
            local function callback()
                if self.cjSp then
                    self.cjEffSp=achievementVoApi:resetEffSp(self.cjSp, self.cjEffSp)
                    self:refreshCjTips()
                end
            end
            local function clkIconFun()
                achievementVoApi:showCJDialog(self.layerNum+1, callback)
            end
            local pic=achievementVoApi:getCJIcon()
            local cjSp=G_addSp(self.upBackSprie, ccp(bgWidth-75, bgHeight*0.5), pic, {layerNum=self.layerNum, callFun=clkIconFun, anchorCcp=ccp(0.5,0.5)})
            self.cjSp=cjSp
            self.cjEffSp=achievementVoApi:addEffSp(cjSp)

            local info=achievementVoApi:getCJData()
            local tb,curCfg=achievementVoApi:getCJTb()
            local curMid=curCfg.mid
            local nextMid="m"..tostring(tonumber(string.sub(curMid, 2))+1)
            local nextCfg=achievementVoApi:getAchievementCfg().medalList[nextMid]
            local maxNum=nextCfg and nextCfg.score or -1
            local curNum=info.s
            local canLv=curNum>=maxNum
            if maxNum==-1 then
                canLv=false
            end
            self.cjTipSp=G_addSp(cjSp, ccp(G_getW(cjSp), G_getH(cjSp)), "IconTip.png", {anchorCcp=ccp(1,1), opacity=0})
            if canLv==true then
                self.cjTipSp:setOpacity(255)
            end
        end

        --勋章墙
        local function showMedalWall()
            --打开勋章墙面板
            achievementVoApi:showAchievementWallDialog(self.layerNum+1)
        end
        local priority=-(self.layerNum-1)*20-6
        G_createBotton(self.upBackSprie,ccp(120,bgHeight-20),nil,"avt_btnWall.png","avt_btnWall.png","avt_btnWall_down.png",showMedalWall,1,priority)
        

        --个人榜
        local function showRankHandler()
            --打开个人排行榜
            achievementVoApi:showAchievementRankDialog(self.layerNum+1)
        end
        G_createBotton(self.upBackSprie,ccp(bgWidth-100,-35),nil,"avt_btnRank.png","avt_btnRank_down.png","avt_btnRank_down.png",showRankHandler,0.8,priority)

        --分享
        local function shareHandler()
            achievementVoApi:shareAchievement(self.layerNum+1)
        end
        G_createBotton(self.upBackSprie,ccp(bgWidth-35,-35),nil,"rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",shareHandler,0.8,priority)

    end

    -- local escale=1
    -- if self.share then --是分享页面的话适配需求
    --     escale=0.98
    -- end
    mainEffectSp:setAnchorPoint(ccp(0.5,1))
    -- mainEffectSp:setScale(escale)
    mainEffectSp:setPosition(G_VisibleSizeWidth/2,self.upBackSprie:getPositionY() - bgHeight - 10)
    self.bgLayer:addChild(mainEffectSp)
    
    self.effectClipper=CCClippingNode:create()
    self.effectClipper:setContentSize(CCSizeMake(mainEffectSp:getContentSize().width,mainEffectSp:getContentSize().height))
    self.effectClipper:setAnchorPoint(ccp(0.5,1))
    -- self.effectClipper:setScale(escale)
    self.effectClipper:setPosition(mainEffectSp:getPosition())
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(mainEffectSp:getContentSize().width,mainEffectSp:getContentSize().height),1,1)
    self.effectClipper:setStencil(stencil)
    self.bgLayer:addChild(self.effectClipper,1)

    local barSp=CCSprite:createWithSpriteFrameName("aD_line2.png")
    barSp:setAnchorPoint(ccp(0.5,0))
    barSp:setPosition(mainEffectSp:getPositionX(),mainEffectSp:getPositionY()-mainEffectSp:getContentSize().height-5)
    self.bgLayer:addChild(barSp,5)

    self:playMainLayerEffect()
    

    self.cellHeight=330
    self.pos = ccp(0,mainEffectSp:getPositionY()-mainEffectSp:getContentSize().height-self.cellHeight-10)
    self.size = CCSizeMake(210*self.cellNum,self.cellHeight)
    self.cellSize = CCSizeMake(210,self.cellHeight)

    self:showModels()

    if self.cellNum > 3 then
        local function rightHandler()
            self:rightAvtModelHandler()
        end
        local function leftHandler()
            self:leftAvtModelHandler()
        end
        self.mainArrowTb={}
        local arrowPosY=self.pos.y+self.cellHeight/2
        self.mainArrowCfg={
            {startPos=ccp(40,arrowPosY),targetPos=ccp(20,arrowPosY),callback=leftHandler,angle=180},
            {startPos=ccp(G_VisibleSizeWidth-40,arrowPosY),targetPos=ccp(G_VisibleSizeWidth-20,arrowPosY),callback=rightHandler,angle=0}
        }
        for i=1,2 do
            local cfg=self.mainArrowCfg[i]
            local arrowBtn=GetButtonItem6("avt_arrow1.png",cfg.callback)
            arrowBtn:setRotation(cfg.angle)
            local arrowMenu=CCMenu:createWithItem(arrowBtn)
            arrowMenu:setAnchorPoint(ccp(0.5,0.5))
            arrowMenu:setPosition(cfg.startPos)
            self.bgLayer:addChild(arrowMenu,3)
            arrowMenu:setTouchPriority(-(self.layerNum-1)*20-6)

            local arrowTouchSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),cfg.callback)
            arrowTouchSp:setTouchPriority(-(self.layerNum-1)*20-6)
            arrowTouchSp:setAnchorPoint(ccp(0.5,0.5))
            arrowTouchSp:setContentSize(CCSizeMake(60,70))
            arrowTouchSp:setPosition(cfg.targetPos)
            arrowTouchSp:setOpacity(0)
            self.bgLayer:addChild(arrowTouchSp,4)

            local moveTo=CCMoveTo:create(0.5,cfg.targetPos)
            local fadeIn=CCFadeIn:create(0.5)
            local carray=CCArray:create()
            carray:addObject(moveTo)
            carray:addObject(fadeIn)
            local spawn=CCSpawn:create(carray)

            local moveTo2=CCMoveTo:create(0.5,cfg.startPos)
            local fadeOut=CCFadeOut:create(0.5)
            local carray2=CCArray:create()
            carray2:addObject(moveTo2)
            carray2:addObject(fadeOut)
            local spawn2=CCSpawn:create(carray2)

            local seq=CCSequence:createWithTwoActions(spawn2,spawn)
            arrowMenu:runAction(CCRepeatForever:create(seq))

            self.mainArrowTb[i]={arrowTouchSp,arrowMenu}
        end
        self:updateMainArrow(ccp(self.tvBg:getPosition()))
    end

    if self.share == nil then
        local function refreshAvts(event,data)
            self:refresh()
        end
        self.refreshListener=refreshAvts
        eventDispatcher:addEventListener("main.avt.refresh",self.refreshListener)
    end

    return self.bgLayer
end


function achievementLayer:refreshCjTips()
    if self.cjTipSp then
        local info=achievementVoApi:getCJData()
        local curNum=info.s
        local nextCfg=achievementVoApi:getNextCJCfg()
        local maxNum=nextCfg and nextCfg.score or -1
        local canLv=curNum>=maxNum
        if maxNum==-1 then
            canLv=false
        end
        if canLv==true then
            self.cjTipSp:setOpacity(255)
        else
            self.cjTipSp:setOpacity(0)
        end
    end
end

function achievementLayer:showModels()
    local oldPos
    if self.tvBg then
        oldPos = ccp(self.tvBg:getPosition())
        self.tvBg:removeAllChildrenWithCleanup(true)
        self.tvBg:removeFromParentAndCleanup(true)
        self.tvBg = nil
    end

    self.tvBg = CCLayer:create()--CCLayerColor:create(ccc4(0,255,0,100))--
    self.tvBg:setContentSize(self.size)
    self.tvBg:setAnchorPoint(ccp(0,0))
    if oldPos then
        self.tvBg:setPosition(oldPos)
    else
        self.tvBg:setPosition(self.pos)
    end
    self.bgLayer:addChild(self.tvBg,2)
    self.tvBg:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
    
    self.tvBg:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-2,false)
    self.tvBg:setTouchPriority(-(self.layerNum-1)*20-2)

    for i=1,self.cellNum do
        local iconWidth=210
        local avtIdx=i
        local avttype=self.sortIdx[avtIdx]
        if avttype then
            local unlockFlag,openLv=achievementVoApi:getAvtModuleUnlockFlag(avttype,self.share)
            local avtSp
            local function touchHandler()
                if self.share then
                    do return end
                end
                if self.isMoved==true or self.touchEnable==false then
                    do
                        return
                    end
                end
                local function realTouch()
                    if unlockFlag~=1 then
                        if unlockFlag==0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("backstage9000"),28)
                        elseif unlockFlag==2 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("equip_explore_unlock",{openLv}),28)
                        elseif unlockFlag==3 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0,0,400,350),CCRect(168,86,10,10),getlocal("achievement_unlock_effectstr2",{openLv}),28)
                        end
                        do return end
                    end
                    self:showDialog2(avtIdx)
                end
                G_touchedItem(avtSp,realTouch,0.8)
            end
            avtSp=achievementVoApi:getAvtModuleShowIcon(avttype,touchHandler,self.share)
            avtSp:setPosition(iconWidth/2+(i-1)*iconWidth,self.cellHeight/2)
            avtSp:setTouchPriority(-(self.layerNum-1)*20-4)
            avtSp:setIsSallow(false)
            self.tvBg:addChild(avtSp)

            local avtNameLb=GetTTFLabelWrap(getlocal("achievement_"..avttype.."_name"),G_t4,CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop,"Helvetica-bold")
            avtNameLb:setAnchorPoint(ccp(0.5,1))
            avtNameLb:setPosition(avtSp:getPositionX(),self.cellHeight)
            self.tvBg:addChild(avtNameLb)

            local stateStr
            if unlockFlag==0 then
                stateStr=getlocal("achievement_willOpen")
            elseif unlockFlag==2 then
                stateStr=getlocal("alliance_unlock_str2",{openLv})
            elseif unlockFlag==3 then
                stateStr=getlocal("achievement_unlock_effectstr2",{openLv})
            end
            if stateStr then
                local stateLb=GetTTFLabelWrap(stateStr,G_t12,CCSizeMake(iconWidth,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                stateLb:setAnchorPoint(ccp(0.5,0.5))
                stateLb:setPosition(avtSp:getContentSize().width/2,avtSp:getContentSize().height/2)
                avtSp:addChild(stateLb,3)
            end

            --判断该成就模块是否有奖励激活
            local function hasReward()
                local flag=false
                for k,v in pairs(self.personAvtCfg[avttype]) do
                    flag=achievementVoApi:isActivateByAvtId(1,v)
                    if flag==true then
                        do return flag end
                    end
                end
                for k,v in pairs(self.serverAvtCfg[avttype]) do
                    flag=achievementVoApi:isActivateByAvtId(2,v)
                    if flag==true then
                        do return flag end
                    end
                end
                return flag
            end
            if unlockFlag==1 and self.share==nil then --该模块成就已经解锁并且有可以领取的奖励时显示礼包图标，分享的不用显示礼包
                local flag=hasReward()
                if flag==true then
                    local scale=0.4
                    local rewardSp=CCSprite:createWithSpriteFrameName("giftBox.png")
                    rewardSp:setScale(scale)
                    rewardSp:setPosition(avtSp:getContentSize().width-rewardSp:getContentSize().width*scale/2+10,avtSp:getContentSize().height-rewardSp:getContentSize().height*scale/2+10)
                    avtSp:addChild(rewardSp,3)

                    G_addShake(rewardSp) --礼包晃动
                end
            end

            if self.moduleAvtTb[avttype] and self.share==nil then
                local cur,total=self.moduleAvtTb[avttype][1],self.moduleAvtTb[avttype][2]
                local str,color="",G_ColorWhite
                if total>0 and cur>=total then --成就全部达成
                    str,color=getlocal("achievemeng_all_finished"),G_ColorGreen
                else
                    str=getlocal("schedule_count",{cur,total})
                end
                local avtProgressLb=GetTTFLabel(str,G_t5)
                avtProgressLb:setPosition(avtSp:getPositionX(),avtProgressLb:getContentSize().height/2+10)
                avtProgressLb:setColor(color)
                self.tvBg:addChild(avtProgressLb)
            end
        end
    end
end

function achievementLayer:touchEvent(fn,x,y,touch)
    -- print("~~~~~~~~~~touchEvent: ",fn,x,y,touch)
    if fn=="began" then
        if self.touchArr == nil then
            return 0
        end
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 or newGuidMgr:isNewGuiding()==true then
            return 0
        end
        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            local temTouch= tolua.cast(v,"CCTouch")
            if self and temTouch then
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(temTouch:getLocationInView())
                end
            end
            touchIndex=touchIndex+1
        end
        if touchIndex==1 then
            self.secondOldPos=nil
            self.lastTouchDownPoint=self.firstOldPos
        end
        if SizeOfTable(self.touchArr)>1 then
            self.multTouch=true
        else
            self.multTouch=false
        end
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸
            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<3 then
                self.isMoved=false
                do return end
            end
            self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
            local tmpPos=ccpAdd(ccp(self.tvBg:getPosition()),moveDisPos)
            self.tvBg:setPosition(tmpPos)
            self:checkBound()
            self.firstOldPos=curPos
            self.isMoving=true
        end
    elseif fn=="ended" then
        if self.touchEnable==false then
            do
                return
            end
        end
        self.isMoved=false
        if self.touchArr[touch]~=nil then
            self.touchArr[touch]=nil
            local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                    self.firstOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                else
                    self.secondOldPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                end
                touchIndex=touchIndex+1
            end
            if touchIndex==1 then
                self.secondOldPos=nil
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
        end
        if self.isMoving==true then
            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.tvBg:getPosition()),self.autoMoveAddPos)
            tmpToPos=self:checkBound(tmpToPos)

            local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.tvBg:runAction(cceaseOut)
            self:updateMainArrow(tmpToPos)
        end
    else
        self.touchArr=nil
        self.touchArr={}
    end
end


function achievementLayer:checkBound(pos)
    local tmpPos
    if pos==nil then
        tmpPos= ccp(self.tvBg:getPosition())
    else
        tmpPos=pos
    end
    if tmpPos.x>0 then
        tmpPos.x=0
    elseif tmpPos.x<(G_VisibleSizeWidth - self.size.width) then
        tmpPos.x=G_VisibleSizeWidth - self.size.width
    end
    tmpPos.y=self.pos.y
    if pos==nil then
        self.tvBg:setPosition(tmpPos)
    else
        return tmpPos
    end
end

function achievementLayer:updateMainArrow(tmpToPos)
    -- print("~~~~~~```is here ?? ", tmpToPos.x)
    if self.mainArrowTb and type(self.mainArrowTb) == "table" then
        for i=1,2 do
            local arrowTouchSp = self.mainArrowTb[i][1]
            local arrowMenu = self.mainArrowTb[i][2]
            local cfg = self.mainArrowCfg[i]
            if (i == 1 and tmpToPos.x == 0) or (i == 2 and tmpToPos.x == G_VisibleSizeWidth - self.size.width) then
                if arrowMenu:isVisible() == true then 
                    if i == 1 then
                        arrowTouchSp:setPosition(ccp(-100,cfg.targetPos.y))
                    else
                        arrowTouchSp:setPosition(ccp(G_VisibleSizeWidth+100,cfg.targetPos.y))
                    end
                    arrowMenu:stopAllActions()
                    arrowMenu:setVisible(false)
                end
            elseif arrowMenu:isVisible() == false then
                arrowTouchSp:setPosition(cfg.targetPos)
                arrowMenu:setVisible(true)
                arrowMenu:setPosition(cfg.startPos)
                local moveTo=CCMoveTo:create(0.5,cfg.targetPos)
                local fadeIn=CCFadeIn:create(0.5)
                local carray=CCArray:create()
                carray:addObject(moveTo)
                carray:addObject(fadeIn)
                local spawn=CCSpawn:create(carray)

                local moveTo2=CCMoveTo:create(0.5,cfg.startPos)
                local fadeOut=CCFadeOut:create(0.5)
                local carray2=CCArray:create()
                carray2:addObject(moveTo2)
                carray2:addObject(fadeOut)
                local spawn2=CCSpawn:create(carray2)

                local seq=CCSequence:createWithTwoActions(spawn2,spawn)
                arrowMenu:runAction(CCRepeatForever:create(seq))
            end
        end
    end
end

function achievementLayer:leftAvtModelHandler()
    if self.tvBg then
        local tmpPos=ccp(self.tvBg:getPosition())
        tmpPos.x = tmpPos.x + 210
        local tmpToPos = self:checkBound(tmpPos)
        local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
        local cceaseOut=CCEaseOut:create(ccmoveTo,3)
        self.tvBg:runAction(cceaseOut)
        self:updateMainArrow(tmpToPos)
    end
end

function achievementLayer:rightAvtModelHandler()
    if self.tvBg then
        local tmpPos=ccp(self.tvBg:getPosition())
        tmpPos.x = tmpPos.x - 210
        local tmpToPos = self:checkBound(tmpPos)
        local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
        local cceaseOut=CCEaseOut:create(ccmoveTo,3)
        self.tvBg:runAction(cceaseOut)
        self:updateMainArrow(tmpToPos)
    end
end

function achievementLayer:createUnlockEffectLb()
    if self.unlockLb and tolua.cast(self.unlockLb,"CCLabelTTF") then
        self.unlockLb:removeFromParentAndCleanup(true)
        self.unlockLb=nil
    end
    if self.upBackSprie==nil then
        do return end
    end
    local unlockLv=achievementVoApi:getNextEffectUnlockLv()
    local unlockStr=""
    if unlockLv then
        unlockStr=getlocal("achievement_unlock_effectstr",{unlockLv})
    else --全部解锁
        unlockStr=getlocal("achievement_unlock_effectstr3")
    end
    local unlockLb,lbHeight=GetTTFLabelWrap(unlockStr,G_getLS(G_t15,16),CCSizeMake(320,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    unlockLb:setAnchorPoint(ccp(0,0))
    unlockLb:setPosition(150,self.upBackSprie:getContentSize().height/2 - 60)
    self.upBackSprie:addChild(unlockLb)
    self.unlockLb=unlockLb
end

--不同成就等级播放的效果是不一样的
function achievementLayer:playMainLayerEffect() 
    if self.effectClipper == nil then
        do return end
    end
    local clipperHeight = self.effectClipper:getContentSize().height
    local totalTime = 5.33--一个动画循环时间 
    local addX,addY = -64.5,-236.5  
    if self.tankBodySp==nil then
        local originalPos,targetPos=ccp(410,clipperHeight-172),ccp(410,clipperHeight-175)
        local originalRo,targetRo=0,-2
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        self.gaoguangSp = CCSprite:create("scene/loadingImage/loading_shipGaoGuang.png")
        self.tankBodySp=CCSprite:create("scene/loadingImage/loadingShip.png")
        self.blueLightSp = CCSprite:create("public/avt_nature_1.png")
        self.whiteLightSp = CCSprite:create("public/avt_nature_2.png")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        self.tankBodySp:setAnchorPoint(ccp(0.5,0.5))
        self.tankBodySp:setPosition(originalPos)
        self.tankBodySp:setRotation(originalRo)
        self.tankBodySp:setScaleX(0.78)
        self.tankBodySp:setScaleY(0.66)
        self.effectClipper:addChild(self.tankBodySp,5)

        self.gaoguangSp:setPosition(ccp(353 + addX, 696 + addY))
        self.tankBodySp:addChild(self.gaoguangSp,3)
        self.gaoguangSp:setOpacity(0)


        local moveTo1=CCMoveTo:create(2,targetPos)--1.3
        local moveTo2=CCMoveTo:create(2,originalPos)

        local actRo1 = CCRotateTo:create(2,targetRo)
        local actRo2 = CCRotateTo:create(2,originalRo)

        local moveAndRoArr1=CCArray:create()
        moveAndRoArr1:addObject(moveTo1)
        moveAndRoArr1:addObject(actRo1)

        local moveAndRoArr2=CCArray:create()
        moveAndRoArr2:addObject(moveTo2)
        moveAndRoArr2:addObject(actRo2)

        local acArr=CCArray:create()
        acArr:addObject(CCSpawn:create(moveAndRoArr1))
        acArr:addObject(CCSpawn:create(moveAndRoArr2))
        local seq=CCSequence:create(acArr)
        self.tankBodySp:runAction(CCRepeatForever:create(seq))

        --海水
        self.waterSp = CCSprite:createWithSpriteFrameName("avt_water_1.png")
        self.waterSp:setAnchorPoint(ccp(1,0.5))
        self.waterSp:setPosition(ccp(self.effectClipper:getContentSize().width+30,clipperHeight - 335))
        self.effectClipper:addChild(self.waterSp,7)

        local waterAnimArr=CCArray:create()
        for i=1,10 do
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_water_"..i..".png")
            if frame then
                waterAnimArr:addObject(frame)
            end
        end

        local waterAnimation=CCAnimation:createWithSpriteFrames(waterAnimArr)
        waterAnimation:setDelayPerUnit(0.12)
        self.waterSp:runAction(CCRepeatForever:create(CCAnimate:create(waterAnimation)))

        --闪电（右边）
        self.lightSpRight = CCSprite:createWithSpriteFrameName("avt_shandian_1.png")
        self.lightSpRight:setAnchorPoint(ccp(1,1))
        self.lightSpRight:setPosition(ccp(self.effectClipper:getContentSize().width,clipperHeight - 10))
        self.effectClipper:addChild(self.lightSpRight,1)
        
        --闪电（左边）
        self.lightSpLeft = CCSprite:createWithSpriteFrameName("avt_shandian_2.png")
        self.lightSpLeft:setAnchorPoint(ccp(0,1))
        self.lightSpLeft:setPosition(ccp(0,clipperHeight - 10))
        self.effectClipper:addChild(self.lightSpLeft,2)


        self.blueLightSp:setAnchorPoint(ccp(0,0))
        self.blueLightSp:setPosition(ccp(0, 0))
        self.effectClipper:addChild(self.blueLightSp,8)
        self.blueLightSp:setVisible(false)


        
        self.whiteLightSp:setAnchorPoint(ccp(0,0))
        self.whiteLightSp:setPosition(ccp(0, 0))
        self.effectClipper:addChild(self.whiteLightSp,9)
        self.whiteLightSp:setVisible(false)

        local function showBlueLight()
            if self and self.blueLightSp then
                self.blueLightSp:setOpacity(0)
                self.blueLightSp:setVisible(true)
                local fade1 = CCFadeTo:create(0.02,255)
                local fade2 = CCFadeTo:create(0.06,40)
                local fade3 = CCFadeTo:create(0.07,0)
                local acArr = CCArray:create()
                acArr:addObject(fade1)
                acArr:addObject(fade2)
                acArr:addObject(fade1)
                acArr:addObject(fade3)
                self.blueLightSp:runAction(CCSequence:create(acArr))
            end
        end

        local function HideBlueLight()
            if self and self.blueLightSp then
                self.blueLightSp:stopAllActions()
                self.blueLightSp:setVisible(false)
            end
        end


        local function showWhiteLight()
            if self and self.whiteLightSp then
                self.whiteLightSp:setOpacity(0)
                self.whiteLightSp:setVisible(true)
                local fade1 = CCFadeTo:create(0.02,173)
                local fade2 = CCFadeTo:create(0.06,255)
                local fade3 = CCFadeTo:create(0.07,137)
                local fade4 = CCFadeTo:create(0.07,0)
                local acArr = CCArray:create()
                acArr:addObject(fade1)
                acArr:addObject(fade2)
                acArr:addObject(fade3)
                acArr:addObject(fade4)
                self.whiteLightSp:runAction(CCSequence:create(acArr))
            end
        end

        local function HideWhiteLight()
            if self and self.whiteLightSp then
                self.whiteLightSp:stopAllActions()
                self.whiteLightSp:setVisible(false)
            end
        end

        local fadeInRight = CCFadeTo:create(0.02,255)
        local fadeOutRight = CCFadeTo:create(0.02,0)

        local fadeRightArr=CCArray:create()
        fadeRightArr:addObject(fadeInRight)
        fadeRightArr:addObject(CCCallFunc:create(showBlueLight))
        local spawnRightAc=CCSpawn:create(fadeRightArr)

        local lightAcArrRight = CCArray:create()
        lightAcArrRight:addObject(CCDelayTime:create(0.45))
        lightAcArrRight:addObject(spawnRightAc)--0.47s出现
        lightAcArrRight:addObject(CCDelayTime:create(0.2))
        lightAcArrRight:addObject(fadeOutRight)
        lightAcArrRight:addObject(CCCallFunc:create(HideBlueLight))

        lightAcArrRight:addObject(CCDelayTime:create(2.42))
        lightAcArrRight:addObject(spawnRightAc)--3.13s
        lightAcArrRight:addObject(CCDelayTime:create(0.2))
        lightAcArrRight:addObject(fadeOutRight)
        lightAcArrRight:addObject(CCCallFunc:create(HideBlueLight))
        lightAcArrRight:addObject(CCDelayTime:create(totalTime-3.35))
        self.lightSpRight:runAction(CCRepeatForever:create(CCSequence:create(lightAcArrRight)))

        local fadeInLeft = CCFadeTo:create(0.02,255)
        local fadeOutLeft = CCFadeTo:create(0.02,0)

        local fadeLeftArr=CCArray:create()
        fadeLeftArr:addObject(fadeInLeft)
        fadeLeftArr:addObject(CCCallFunc:create(showWhiteLight))
        local spawnLeftAc=CCSpawn:create(fadeLeftArr)

        local lightAcArrLeft = CCArray:create()
        lightAcArrLeft:addObject(CCDelayTime:create(1.05))
        lightAcArrLeft:addObject(spawnLeftAc)--1.47s出现
        lightAcArrLeft:addObject(CCDelayTime:create(0.13))
        lightAcArrLeft:addObject(fadeOutLeft)--0.02
        lightAcArrLeft:addObject(CCCallFunc:create(HideWhiteLight))

        lightAcArrLeft:addObject(CCDelayTime:create(2.49))
        lightAcArrLeft:addObject(spawnLeftAc)--4.13s 出现
        lightAcArrLeft:addObject(CCDelayTime:create(0.13))
        lightAcArrLeft:addObject(fadeOutLeft)--0.02
        lightAcArrLeft:addObject(CCCallFunc:create(HideWhiteLight))
        lightAcArrLeft:addObject(CCDelayTime:create(totalTime-3.88))
        self.lightSpLeft:runAction(CCRepeatForever:create(CCSequence:create(lightAcArrLeft)))

        local particleS = CCParticleSystemQuad:create("boatImage/avtRain.plist")
        particleS:setPositionType(kCCPositionTypeFree)
        particleS:setAnchorPoint(ccp(0.5,1))
        particleS:setPosition(ccp(G_VisibleSize.width/2-80,clipperHeight+40))
        self.effectClipper:addChild(particleS,10)
    end

    local stage=achievementVoApi:getAchievementCfg().stage
    --女将领
    if self.mainHeroSp==nil and self.avtLv>=stage[1] then
    -- if self.mainHeroSp==nil then
        local heroSp=CCSprite:createWithSpriteFrameName("avt_woman.png")
        heroSp:setAnchorPoint(ccp(0.5,0.5))
        heroSp:setPosition(94,clipperHeight - 269.5)
        self.effectClipper:addChild(heroSp,11)
        self.mainHeroSp=heroSp
        if self.lastAvtLv<stage[1] then --说明此次是触发新效果的时机，需要给出一闪一闪的着重表现的效果
            heroSp:setOpacity(0)
            local fadeIn=CCFadeIn:create(2)
            heroSp:runAction(fadeIn)
        end
    end
    --开炮动画
    if self.gaoLiangSp == nil and self.avtLv >= stage[2] then
    -- if self.gaoLiangSp == nil then
        --播放震屏动画
        local function playSceneAc()
        end

        local fireUnitDelay,paoGuanUnitDelay = 0.067,0.067

        self.gaoLiangSp = CCSprite:createWithSpriteFrameName("loading_shipGaoLiang.png")
        self.gaoLiangSp:setPosition(ccp(427+addX, 415+addY))
        self.tankBodySp:addChild(self.gaoLiangSp,4)
        self.gaoLiangSp:setOpacity(0)
        G_setBlendFunc(self.gaoLiangSp, GL_SRC_ALPHA, GL_ONE)

        self.qianPaoGuanSp = CCSprite:createWithSpriteFrameName("loading_qianPaoGuan_1.png")
        self.qianPaoGuanSp:setPosition(ccp(382+addX, 574+addY))
        self.tankBodySp:addChild(self.qianPaoGuanSp,1)

        self.houPaoGuanSp = CCSprite:createWithSpriteFrameName("loading_houPaoGuan_1.png")
        self.houPaoGuanSp:setPosition(ccp(519+addX, 554+addY))
        self.tankBodySp:addChild(self.houPaoGuanSp,2)
        
        

        local function qianPaoGuanAcPlay()
            if self and self.qianPaoGuanSp then
                local animArr=CCArray:create()
                for i=1,3 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_qianPaoGuan_"..i..".png")
                    if frame then
                      animArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(paoGuanUnitDelay)
                self.qianPaoGuanSp:runAction(CCAnimate:create(animation))
            end
        end

        local function houPaoGuanAcPlay()
            if self and self.houPaoGuanSp then
                local animArr=CCArray:create()
                for i=1,3 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_houPaoGuan_"..i..".png")
                    if frame then
                        animArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(paoGuanUnitDelay)
                self.houPaoGuanSp:runAction(CCAnimate:create(animation))
            end
        end

        local function playQianFireAc()
            if self.qianFireSp then
                self.qianFireSp:stopAllActions()
                self.qianFireSp:removeFromParentAndCleanup(true)
                self.qianFireSp = nil
            end
            self.qianFireSp = CCSprite:createWithSpriteFrameName("loading_fire_1.png")
            if self and self.qianFireSp and self.tankBodySp then
                self.qianFireSp:setPosition(ccp(478+addX, 697+addY))
                self.tankBodySp:addChild(self.qianFireSp,5)
                local qianFireAnimArr=CCArray:create()
                for i=1,21 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_fire_"..i..".png")
                    if frame then
                        qianFireAnimArr:addObject(frame)
                    end
                end
                local qianFireAnimation=CCAnimation:createWithSpriteFrames(qianFireAnimArr)
                qianFireAnimation:setDelayPerUnit(fireUnitDelay)
                self.qianFireSp:runAction(CCAnimate:create(qianFireAnimation))
            end
            if self and self.gaoLiangSp then
                self.gaoLiangSp:setOpacity(255)
                playSceneAc()
            end

            if self and self.gaoguangSp then
                self.gaoguangSp:setOpacity(0)
                self.gaoguangSp:stopAllActions()
                local acArr = CCArray:create()
                acArr:addObject(CCFadeTo:create(0.06,255))
                acArr:addObject(CCFadeTo:create(0.17,0))
                acArr:addObject(CCDelayTime:create(0.1))
                acArr:addObject(CCFadeTo:create(0.03,127))
                acArr:addObject(CCFadeTo:create(0.14,0))
                self.gaoguangSp:runAction(CCSequence:create(acArr))
            end
        end

        local function playHouFireAc()
            if self.houFireSp then
              self.houFireSp:stopAllActions()
              self.houFireSp:removeFromParentAndCleanup(true)
              self.houFireSp = nil
            end
            self.houFireSp = CCSprite:createWithSpriteFrameName("loading_fire_1.png")
            if self and self.houFireSp and self.tankBodySp then
                self.houFireSp:setPosition(ccp(606+addX, 678+addY))
                self.tankBodySp:addChild(self.houFireSp,4)

                local houFireAnimArr=CCArray:create()
                for i=1,21 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("loading_fire_"..i..".png")
                    if frame then
                        houFireAnimArr:addObject(frame)
                    end
                end
                local houFireAnimation=CCAnimation:createWithSpriteFrames(houFireAnimArr)
                houFireAnimation:setDelayPerUnit(fireUnitDelay)
                self.houFireSp:runAction(CCAnimate:create(houFireAnimation))
                
                playSceneAc()
            end
            if self.gaoLiangSp then
                self.gaoLiangSp:runAction(CCFadeOut:create(0.53))
            end
        end

        local function removeFire()
            if self then
                if self.qianFireSp then
                    self.qianFireSp:stopAllActions()
                    self.qianFireSp:removeFromParentAndCleanup(true)
                    self.qianFireSp = nil
                end
                if self.houFireSp then
                    self.houFireSp:stopAllActions()
                    self.houFireSp:removeFromParentAndCleanup(true)
                    self.houFireSp = nil
                end
                if self.qianPaoGuanSp then
                    self.qianPaoGuanSp:stopAllActions()
                end
                if self.houPaoGuanSp then
                    self.houPaoGuanSp:stopAllActions()
                end
                -- if self.gaoLiangSp then
                --     self.gaoLiangSp:stopAllActions()
                --     self.gaoLiangSp:setOpacity(0)
                -- end
                if self and self.gaoguangSp then
                    self.gaoguangSp:stopAllActions()
                end
            end
        end
        
        local fireAndAcArr = CCArray:create()
        fireAndAcArr:addObject(CCCallFunc:create(playQianFireAc))
        fireAndAcArr:addObject(CCCallFunc:create(houPaoGuanAcPlay))

        local shipAcArr2 = CCArray:create()
        shipAcArr2:addObject(CCDelayTime:create(0.07))
        shipAcArr2:addObject(CCCallFunc:create(qianPaoGuanAcPlay))
        shipAcArr2:addObject(CCDelayTime:create(0.2))
        shipAcArr2:addObject(CCSpawn:create(fireAndAcArr))--0.27 第一个炮管开炮的同时第二个炮管播放动画准备开炮
        shipAcArr2:addObject(CCDelayTime:create(0.2))
        shipAcArr2:addObject(CCCallFunc:create(playHouFireAc))--0.47
        shipAcArr2:addObject(CCDelayTime:create(2))
        shipAcArr2:addObject(CCCallFunc:create(removeFire))

        --第二轮
        shipAcArr2:addObject(CCDelayTime:create(0.26))
        shipAcArr2:addObject(CCCallFunc:create(qianPaoGuanAcPlay))
        shipAcArr2:addObject(CCDelayTime:create(0.2))
        shipAcArr2:addObject(CCSpawn:create(fireAndAcArr))--2.93 第一个炮管开炮的同时第二个炮管播放动画准备开炮
        shipAcArr2:addObject(CCDelayTime:create(0.2))
        shipAcArr2:addObject(CCCallFunc:create(playHouFireAc))--3.13
        shipAcArr2:addObject(CCDelayTime:create(2))
        shipAcArr2:addObject(CCCallFunc:create(removeFire))
        shipAcArr2:addObject(CCDelayTime:create(totalTime-5.13))
        self.tankBodySp:runAction(CCRepeatForever:create(CCSequence:create(shipAcArr2)))
    end
    --飞机+子弹
    if self.zidanTb==nil and self.avtLv>=stage[3] then
    -- if self.zidanTb == nil then
        local zidanCfg = {
            -- 延迟时间,初始旋转,初始缩放x,初始缩放y,初始位置x,初始位置y,结束时间,结束缩放x,结束缩放y,结束位置x,结束位置y
            {0,    -59, 0.32, 0.019, 202.7, clipperHeight-143.9, 0.33*2, 0.32, 0.35, -15.6, clipperHeight-13.5},
            {0.07, -44, 0.32, 0,     344.5, clipperHeight-163.5, 0.47+0.4, 0.32, 0.35, 106.6, clipperHeight+90.5},
            {0.33, -51, 0.32, 0,     355.5, clipperHeight-194.5, 0.73+0.4, 0.32, 0.35, 55.4,  clipperHeight+38.5},
            {0.6,  -26, 0.32, 0,     484.5, clipperHeight-194.5, 1+0.4,    0.32, 0.35, 319.4, clipperHeight+148.5},
            {0.8,  -16, 0.32, 0,     369.5, clipperHeight-204.5, 1.2+0.4,  0.32, 0.35, 268.4, clipperHeight+135.5},
            {1,    -54, 0.32, 0,     292.5, clipperHeight-167.5, 1.4+0.4,  0.32, 0.35, 8.4,   clipperHeight+34.5}
        }
        self.zidanTb = {}
        for i=1,SizeOfTable(zidanCfg) do
            local zidanSp = CCSprite:createWithSpriteFrameName("avt_zidan.png")
            self.effectClipper:addChild(zidanSp,3)
            zidanSp:setRotation(zidanCfg[i][2])
            local function resetScaleAndPos()
                zidanSp:setOpacity(0)
                zidanSp:setScaleX(zidanCfg[i][3])
                zidanSp:setScaleY(zidanCfg[i][4])
                zidanSp:setPosition(ccp(zidanCfg[i][5],zidanCfg[i][6]))
            end
            resetScaleAndPos()
            local time = zidanCfg[i][7] - zidanCfg[i][1]
            local moreTime = zidanCfg[i][7] - totalTime--当前动画播放时间暂用下轮时间
            local spawnArr = CCArray:create()
            spawnArr:addObject(CCScaleTo:create(time,zidanCfg[i][8],zidanCfg[i][9]))
            spawnArr:addObject(CCMoveTo:create(time,ccp(zidanCfg[i][10],zidanCfg[i][11])))
            spawnArr:addObject(CCFadeTo:create(0.01,255))
            local spawnAc = CCSpawn:create(spawnArr)
            local zidanArr = CCArray:create()
            zidanArr:addObject(CCDelayTime:create(zidanCfg[i][1]))
            zidanArr:addObject(CCEaseIn:create(spawnAc,3))
            local resetFun = CCCallFunc:create(resetScaleAndPos)
            zidanArr:addObject(resetFun)
            if moreTime > 0 then
                if moreTime < zidanCfg[i][1] then--若超过时间小于每轮开始时间就等待，否则就直接循环播放
                    zidanArr:addObject(CCDelayTime:create(zidanCfg[i][1]-moreTime))
                end
            end

            zidanSp:runAction(CCRepeatForever:create(CCSequence:create(zidanArr)))
            table.insert(self.zidanTb,zidanSp)
        end

        local planeCfg = {
            -- 延迟时间,初始旋转,初始缩放x,初始缩放y,初始位置x,初始位置y,结束时间,结束缩放x,结束缩放y,结束位置x,结束位置y
            {0,    13,  0.67,  0.67, 85.5,  clipperHeight-61.3, 0.47, 0.8,  0.8,  14,    clipperHeight+19.8, 0, 1},
            {0,    -13, 0.2,   0.2,  418.8+60, clipperHeight-148,  1.53, 0.34, 0.34, 498.3+60, clipperHeight+16,   0, 2},
            {0,    4,   0.26,  0.26, 256.1, clipperHeight-181.9,1.67, 0.5,  0.5,  172.6, clipperHeight+11.1, 1, 3},
            {1,    14,  -0.4,  0.4,  409.5+60, clipperHeight-175,  3.07, -0.8, 0.8,  707+60,   clipperHeight+33,   1, 1},
            {3.8,  12,  0.37,  0.37, 236.5, clipperHeight-236,  5.93, 0.9,  0.9,  -2,    clipperHeight+38,   1, 1},
            {1.2,  10,  -0.095,0.095,321.8, clipperHeight-193.5,4.13, -0.3, 0.3,  190.8, clipperHeight+21.5, 1, 2},
            {2.53, -37, -0.16, 0.16, 376.8, clipperHeight-206.5,5.27, -0.35,0.35, 3.6,   clipperHeight+25.3, 1, 2},
            {4.4,  -14, 0.16,  0.16, 394.8+60, clipperHeight-189.5,6.87, 0.43, 0.43, 500.8+60, clipperHeight+14.3, 1, 2},
            {2.27, 27,  -0.2,  0.2,  436.5+60, clipperHeight-147.5,5.07, -0.5, 0.5,  598.5+60, clipperHeight+6.5,  1, 3},
            {4.6,  5,   0.22,  0.22, 272.5, clipperHeight-217.5,7.33, 0.6,  0.6,  157.5, clipperHeight +70.5,1, 3}
        }
        self.planeTb = {}
        for i=1,SizeOfTable(planeCfg) do
            local planeSp = CCSprite:createWithSpriteFrameName("loading_feiji_"..planeCfg[i][13]..".png")
            self.effectClipper:addChild(planeSp,4)
            planeSp:setRotation(planeCfg[i][2])
            planeSp:setTag(100+i)
            local function resetScaleAndPos()
                if planeSp then
                    planeSp:setOpacity(0)
                    planeSp:setScaleX(planeCfg[i][3])
                    planeSp:setScaleY(planeCfg[i][4])
                    planeSp:setPosition(ccp(planeCfg[i][5],planeCfg[i][6]))
                end
            end

            local function removePlane()
                if planeSp then
                    local tagIndex = planeSp:getTag()
                    planeSp:stopAllActions()
                    planeSp:removeFromParentAndCleanup(true)
                    planeSp = nil
                    self.planeTb[tagIndex - 100] = nil
                end
            end
            resetScaleAndPos()
            local time = planeCfg[i][7] - planeCfg[i][1]
            local moreTime = planeCfg[i][7] - totalTime
            local spawnArr = CCArray:create()
            spawnArr:addObject(CCScaleTo:create(time,planeCfg[i][8],planeCfg[i][9]))
            spawnArr:addObject(CCMoveTo:create(time,ccp(planeCfg[i][10],planeCfg[i][11])))
            spawnArr:addObject(CCFadeTo:create(0.01,255))
            local spawnAc = CCSpawn:create(spawnArr)
            local planeArr = CCArray:create()
            planeArr:addObject(CCDelayTime:create(planeCfg[i][1]))
            if planeCfg[i][12] == 0 then
                planeArr:addObject(spawnAc)
            else
                planeArr:addObject(CCEaseIn:create(spawnAc,3))
            end
            if i > 3 then
                local resetFun = CCCallFunc:create(resetScaleAndPos)
                planeArr:addObject(resetFun)
                if moreTime > 0 then
                    if moreTime < planeCfg[i][1] then--若超过时间小于每轮开始时间就等待，否则就直接循环播放
                        planeArr:addObject(CCDelayTime:create(planeCfg[i][1]-moreTime))
                    end
                end
                planeSp:runAction(CCRepeatForever:create(CCSequence:create(planeArr)))
            else
                local removeFun = CCCallFunc:create(removePlane)
                planeArr:addObject(removeFun)
                planeSp:runAction(CCSequence:create(planeArr))
            end
            table.insert(self.planeTb,planeSp)
        end
    end
    --男将领
    if self.viceHeroSp==nil and self.avtLv>=stage[4] then
    -- if self.viceHeroSp == nil then
        local heroSp=CCSprite:createWithSpriteFrameName("avt_man.png")
        heroSp:setAnchorPoint(ccp(0.5,0.5))
        heroSp:setPosition(210,clipperHeight - 269.5)--（248.5,
        self.effectClipper:addChild(heroSp,12)
        self.viceHeroSp=heroSp

        local saoGuangSp = CCSprite:createWithSpriteFrameName("avt_light_1.png")
        saoGuangSp:setAnchorPoint(ccp(0.5,0.5))
        saoGuangSp:setPosition(ccp(266,clipperHeight - 277))
        self.effectClipper:addChild(saoGuangSp,13)
        saoGuangSp:setOpacity(0)
        local blendFunc = ccBlendFunc:new()
        blendFunc.src = GL_SRC_ALPHA
        blendFunc.dst = GL_ONE
        saoGuangSp:setBlendFunc(blendFunc)

        local starSp=CCSprite:createWithSpriteFrameName("avt_star.png")
        starSp:setAnchorPoint(ccp(0.5,0.5))
        starSp:setPosition(ccp(266,clipperHeight - 245))
        starSp:setOpacity(0)
        starSp:setRotation(0)
        self.effectClipper:addChild(starSp,14)
        local function flickGuang()
            local fadeIn=CCFadeIn:create(0.01)
            local fadeOut = CCFadeOut:create(0.01) 
            local function showStar()
                starSp:setScale(2)
                starSp:setOpacity(255)
                starSp:setRotation(0)
            end           
            local function flick()
                local animArr=CCArray:create()
                for i=1,6 do
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_light_"..i..".png")
                    if frame then
                      animArr:addObject(frame)
                    end
                end
                local animation=CCAnimation:createWithSpriteFrames(animArr)
                animation:setDelayPerUnit(0.06)
                local animate=CCAnimate:create(animation)
                saoGuangSp:runAction(animate)
            
                local time,rag=0.4,70
                -- local scaleTo1=CCScaleTo:create(time,2)
                -- local fade1=CCFadeIn:create(time)
                -- local rotate1=CCRotateBy:create(time,rag)
                -- local spawnArr1=CCArray:create()
                -- spawnArr1:addObject(scaleTo1)
                -- spawnArr1:addObject(fade1)
                -- spawnArr1:addObject(rotate1)

                local spawnArr2=CCArray:create()
                local scaleTo2=CCScaleTo:create(time,0)
                local fade2=CCFadeOut:create(time)
                local rotate2=CCRotateBy:create(time,rag)
                spawnArr2:addObject(scaleTo2)
                -- spawnArr2:addObject(fade2)
                spawnArr2:addObject(rotate2)

                -- local spawn1=CCSpawn:create(spawnArr1)
                local spawn2=CCSpawn:create(spawnArr2)
                local showStarFun = CCCallFunc:create(showStar)
                local acArr=CCArray:create()
                acArr:addObject(CCDelayTime:create(0.3))
                -- acArr:addObject(spawn1)
                acArr:addObject(showStarFun)
                acArr:addObject(spawn2)
                local seq=CCSequence:create(acArr)
                starSp:runAction(seq)
            end

            local function resetShow()
                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_light_1.png")
                if frame then
                    saoGuangSp:setDisplayFrame(frame)
                end
            end
            
            local acArr=CCArray:create()
            acArr:addObject(CCDelayTime:create(2))
            acArr:addObject(fadeIn)
            acArr:addObject(CCCallFunc:create(flick))
            acArr:addObject(CCDelayTime:create(0.52))
            acArr:addObject(fadeOut)
            acArr:addObject(CCDelayTime:create(0.12))
            acArr:addObject(CCCallFunc:create(resetShow))

            local seq=CCSequence:create(acArr)
            saoGuangSp:runAction(CCRepeatForever:create(seq))
        end

        if self.lastAvtLv<stage[4] then --说明此次是触发新效果的时机，需要给出一闪一闪的着重表现的效果
            heroSp:setOpacity(0)
            local fadeIn=CCFadeIn:create(2)
            local flickFunc=CCCallFunc:create(flickGuang)
            heroSp:runAction(CCSequence:createWithTwoActions(fadeIn,flickFunc))
        else
            flickGuang()
        end
    end
    self.lastAvtLv=self.avtLv
end

--播放点赞动画 flag 1 (+1)
function achievementLayer:playLikeAction(flag)
    if self and self.likeIcon and self.likeLb then
        local posx,posy = self.likeIcon:getPosition()
        self.likeIcon:setOpacity(255)
        self.likeLb:setOpacity(255)
        if flag == true then
            self.likeLb:setString("+1")
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_like1.png")
            self.likeIcon:setDisplayFrame(frame)
        else
            self.likeLb:setString("-1")
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("avt_like2.png")
            self.likeIcon:setDisplayFrame(frame)
        end

        local function resetPosAndOpacity()
            self.likeIcon:stopAllActions()
            self.likeIcon:setOpacity(0)
            self.likeLb:setOpacity(0)
            self.likeIcon:setPosition(ccp(posx,posy))
        end

        local moveTo=CCMoveTo:create(0.5,ccp(posx,posy+100))
        local fadeIn=CCFadeTo:create(0.5,0)
        local resetFun = CCCallFunc:create(resetPosAndOpacity)
        local carray=CCArray:create()
        carray:addObject(moveTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)
        local seq=CCSequence:createWithTwoActions(spawn,resetFun)
        self.likeIcon:runAction(seq)
    end
end

function achievementLayer:refresh()
    if self and self.share == nil then
        self:refreshCjTips()
        local curLv=achievementVoApi:getAchievementLv()
        local curRank=achievementVoApi:getAchievementRank()
        local curLike=achievementVoApi:getAchievementLike()
        if self.avtLv and curLv~=self.avtLv then --等级发生变化时刷新等级相关
            self.avtLv=curLv

            self:createUnlockEffectLb()

            if self.avtLevelLb and tolua.cast(self.avtLevelLb,"CCLabelTTF") then
                self.avtLevelLb:setString(tostring(self.avtLv))
            end
        end
        if self.lastAvtLv ~= self.avtLv then
            self:playMainLayerEffect()
        end
        
        if self.avtRank and curRank ~= self.avtRank then
            self.avtRank=curRank
            if self.avtRankLb and tolua.cast(self.avtRankLb,"CCLabelTTF") then
                self.avtRankLb:setString(getlocal("achievement_rank",{self.avtRank > 0 and self.avtRank or getlocal("activity_fbReward_rankLow10")}))
            end
        end

        if self.avtLike and curLike ~= self.avtLike then
            self.avtLike=curLike
            if self.avtLikeLb and tolua.cast(self.avtLikeLb,"CCLabelTTF") then
                self.avtLikeLb:setString(getlocal("achievement_like",{self.avtLike}))
            end
        end
        if self.sortIdx then
            self:updateSortId()
            for k,v in pairs(self.sortIdx) do
                self:updateModuleAvtProgress(v)
            end
            self:showModels()
        end

        if self.dialog2 then
            self.dialog2:resetRefreshFlagTb()
            self.dialog2:refresh(self.sortIdx)
        end
    end
end
function achievementLayer:showDialog2(startAvtIdx)
    require "luascript/script/game/scene/gamedialog/playerDialog/playerAchievement2Dialog"
    self.dialog2=playerAchievement2Dialog:new(startAvtIdx,self.sortIdx,self.personAvtCfg,self.serverAvtCfg,self)
    local layer=self.dialog2:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("achievement_name"),true,self.layerNum+1)
    sceneGame:addChild(layer,self.layerNum+1)
end

function achievementLayer:clearDialog2()
    self.dialog2 = nil
end

function achievementLayer:dispose()
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/avt_nature_1.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/avt_nature_2.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loading_shipGaoGuang.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loadingShip.png")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/avt_mainbg.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/avtImages.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/avtImages.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/avtImages2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/avtImages2.pvr.ccz")
    G_rp("public/allianceDomain/allianceDomainMiniMap")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("scene/loadingImage/loadingImage.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loadingImage.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("scene/loadingImage/loadingImage2.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("scene/loadingImage/loadingImage2.png")
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/avtAcImages.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/avtAcImages.pvr.ccz")
    G_rp("public/allianceDomain/allianceDomainImage2")


    if self.cjTipSp then
        self.cjTipSp:removeFromParentAndCleanup(true)
        self.cjTipSp=nil
    end


    if self.cjEffSp then
        self.cjEffSp:stopAllActions()
        self.cjEffSp:removeFromParentAndCleanup(true)
        self.cjEffSp = nil
    end
    if self.cjSp then
        self.cjSp:removeFromParentAndCleanup(true)
        self.cjSp=nil
    end


    if self.dialog2 then
        self.dialog2:dispose()
        self.dialog2 = nil
    end
    self.touchArr = nil
    self.multTouch = nil
    self.firstOldPos = nil
    self.secondOldPos = nil
    self.isMoving = nil
    self.touchEnable = nil
    self.isMoved = nil
    self.lastTouchDownPoint = nil
    self.autoMoveAddPos = nil

    self.mainArrowCfg = nil
    if self.mainArrowTb then
        for k,v in pairs(self.mainArrowTb) do
            if v and v[2] then
                v[2]:stopAllActions()
                v = nil
            end
        end
        self.mainArrowTb = nil--模块展示左右箭头
    end

    --动画
    if self.tankBodySp then
        self.tankBodySp:stopAllActions()
        self.tankBodySp = nil--船
    end
    if self.gaoguangSp then
        self.gaoguangSp:stopAllActions()
        self.gaoguangSp = nil--高光
    end
    if self.blueLightSp then
        self.blueLightSp:stopAllActions()
        self.blueLightSp = nil--蓝色自然光
    end
    if self.whiteLightSp then
        self.whiteLightSp:stopAllActions()
        self.whiteLightSp = nil--白色自然光
    end
    if self.qianPaoGuanSp then
        self.qianPaoGuanSp:stopAllActions()
        self.qianPaoGuanSp = nil--前炮火
    end
    if self.houPaoGuanSp then
        self.houPaoGuanSp:stopAllActions()
        self.houPaoGuanSp = nil--后炮火
    end
    if self.gaoLiangSp then
        self.gaoLiangSp:stopAllActions()
        self.gaoLiangSp = nil--高亮
    end
    if self.qianFireSp then
        self.qianFireSp:stopAllActions()
        self.qianFireSp = nil--前开炮动画
    end
    if self.houFireSp then
        self.houFireSp:stopAllActions()
        self.houFireSp = nil--后开炮动画
    end
    if self.waterSp then
        self.waterSp:stopAllActions()
        self.waterSp = nil--海水
    end
    if self.lightSpRight then
        self.lightSpRight:stopAllActions()
        self.lightSpRight = nil--右边的闪电
    end
    if self.lightSpLeft then
        self.lightSpLeft:stopAllActions()
        self.lightSpLeft = nil--左边的闪电
    end
    if self.zidanTb then
        for k,v in pairs(self.zidanTb) do
            if v then
                v:stopAllActions()
                v = nil
            end
        end
        self.zidanTb = nil--动画中子弹集合
    end
    if self.planeTb then
        for k,v in pairs(self.planeTb) do
            if v then
                v:stopAllActions()
                v = nil
            end
        end
        self.planeTb = nil--动画中飞机集合
    end


    self.effectClipper = nil--动画层
    self.upBackSprie = nil

    self.share=nil --玩家分享的成就数据
    self.layerNum = nil

    self.avtLv=0 --当前成就等级
    self.lastAvtLv=0 --旧的成就等级
    self.avtLevelLb=nil

    self.avtRank=0--当前成就排名
    self.avtRankLb=nil

    self.avtLike=0--当天点赞
    self.avtLikeLb=nil

    --点赞动画
    self.likeIcon = nil
    self.likeLb = nil

    self.tvBg = nil
    self.cellHeight=nil
    self.pos = nil
    self.size = nil
    self.cellSize = nil

    self.sortIdx = nil
    self.personAvtCfg = nil
    self.serverAvtCfg = nil
    self.cellNum = nil
    self.moduleAvtTb=nil --存储各个成就模块的成就完成进度的数据

    self.refreshListener = nil
    
    if self.refreshListener then
        eventDispatcher:removeEventListener("main.avt.refresh",self.refreshListener)
        self.refreshListener=nil
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    package.loaded["luascript/script/game/scene/gamedialog/playerDialog/achievementLayer"]=nil
end

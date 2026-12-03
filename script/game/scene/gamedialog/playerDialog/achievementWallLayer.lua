--成就系统的勋章墙显示内容
achievementWallLayer={}

function achievementWallLayer:new()
    local nc={
        share=nil, --玩家分享的成就数据
        avtLv=0, --当前成就等级
        lastAvtLv=0, --旧的成就等级
        avtRank=0,--当前成就排行
        lastAvtRank=0,--旧的成就排行
        avtLike=0,--当前成就点赞数
        lastAvtLike=0,--旧的成就点赞数
    }
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function achievementWallLayer:doUserHandler()
	self.personAvtCfg={}
	local cfg=achievementVoApi:getAchievementCfg()
	for k,v in pairs(cfg.person) do
        for kk,vv in pairs(v.needNum) do
            if vv then
                table.insert(self.personAvtCfg,{k,kk})
            end
        end
	end
    local function sortFunc(a,b)
        local asortId,bsortId=tonumber(RemoveFirstChar(a[1])),tonumber(RemoveFirstChar(b[1]))
        if asortId==bsortId then
            return a[2] < b[2]
        else
            return asortId<bsortId
        end
        return false
    end
    table.sort(self.personAvtCfg,sortFunc)
	self.avtNum=SizeOfTable(self.personAvtCfg)
end

function achievementWallLayer:initLayer(layerNum,share, isShowIcon)
    self.share=share
    self.layerNum=layerNum
    self:doUserHandler() --初始化一些数据

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages.plist")
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/avtImages2.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/youhuaUI4.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    self.bgLayer=CCLayer:create()

    local posY = G_VisibleSizeHeight-(sy or 50)
    if self.share == nil then
        posY = G_VisibleSizeHeight-90
        local bgWidth,bgHeight=616,150
        local upBackSprie=LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1),function () end)
        upBackSprie:setContentSize(CCSizeMake(bgWidth,bgHeight))
        upBackSprie:setAnchorPoint(ccp(0.5,1))
        upBackSprie:setPosition(G_VisibleSizeWidth/2,posY)
        self.bgLayer:addChild(upBackSprie)

        posY = posY - bgHeight - 10
        
        local iconWidth=100

        local playerIconSp=playerVoApi:getPlayerPhotoSpGroup(playerVoApi:getPic(),playerVoApi:getPicOther(),"playerPhoto_defaultBox.png",nil,playerVoApi:getUid(),nil)
        playerIconSp:setAnchorPoint(ccp(0,0.5))
        playerIconSp:setPosition(15,bgHeight/2)
        upBackSprie:addChild(playerIconSp)
        playerIconSp:setScale(iconWidth/playerIconSp:getContentSize().width)


        self.avtLv=achievementVoApi:getAchievementLv()
        self.lastAvtLv=self.avtLv

        self.avtRank=achievementVoApi:getAchievementRank()
        self.lastAvtRank=self.avtRank

        self.avtLike=achievementVoApi:getAchievementLike()
        self.lastAvtLike=self.avtLike

        local rightPosX = playerIconSp:getPositionX()+iconWidth+20
        --玩家等级
        local levelLb=GetTTFLabel(getlocal("fightLevel",{playerVoApi:getPlayerLevel()}),G_t5)
        levelLb:setAnchorPoint(ccp(0,1))
        levelLb:setPosition(rightPosX,playerIconSp:getPositionY()+60)
        upBackSprie:addChild(levelLb)

        --成就等级
        self.avtLevelLb=GetTTFLabel(getlocal("achievement_level",{self.avtLv}),G_t5)
        self.avtLevelLb:setAnchorPoint(ccp(0,1))
        self.avtLevelLb:setPosition(rightPosX,playerIconSp:getPositionY()+30)
        upBackSprie:addChild(self.avtLevelLb)

        --成就排行
        self.avtRankLb=GetTTFLabel(getlocal("achievement_rank",{self.avtRank}),G_t5)
        self.avtRankLb:setAnchorPoint(ccp(0,0))
        self.avtRankLb:setPosition(rightPosX,playerIconSp:getPositionY()-30)
        upBackSprie:addChild(self.avtRankLb)

        --成就点赞数
        self.avtLikeLb=GetTTFLabel(getlocal("achievement_like",{self.avtLike}),G_t13)
        self.avtLikeLb:setAnchorPoint(ccp(0,0))
        self.avtLikeLb:setPosition(rightPosX,playerIconSp:getPositionY()-60)
        upBackSprie:addChild(self.avtLikeLb)

        --分享
        local function shareHandler()
            achievementVoApi:shareAchievement(self.layerNum+1)
        end
        local priority=-(self.layerNum-1)*20-6
        G_createBotton(upBackSprie,ccp(bgWidth-40,bgHeight/2),nil,"rebel_shareBtn.png","rebel_shareBtn_down.png","rebel_shareBtn_down.png",shareHandler,1,priority)

        if base.armyUniformSwitch==1 then
            local pic=achievementVoApi:getCJIcon()
            local iconSp=G_addSp(upBackSprie, ccp(bgWidth-90, bgHeight*0.5), pic, {anchorCcp=ccp(1,0.5)})
            achievementVoApi:addEffSp(iconSp)
        end
    elseif isShowIcon==true and base.armyUniformSwitch==1 then
        posY = G_VisibleSizeHeight-90
        local bgWidth,bgHeight=616,220

        G_addSp_noPlist(self.bgLayer, "public/avt_bkg2.jpg", ccp(G_VisibleSizeWidth/2,posY+20), {anchorCcp=ccp(0.5,1), scale=1.2})

        local upBackSprie=LuaCCScale9Sprite:createWithSpriteFrameName("avt_infoBg.png",CCRect(79, 43, 1, 1),function () end)
        upBackSprie:setContentSize(CCSizeMake(bgWidth,bgHeight))
        upBackSprie:setAnchorPoint(ccp(0.5,1))
        upBackSprie:setPosition(G_VisibleSizeWidth/2,posY)
        self.bgLayer:addChild(upBackSprie)
        upBackSprie:setOpacity(0)

        posY = posY - bgHeight - 10
        
        local sx=bgWidth*0.4
        local sy=bgHeight-35
        G_addLb(upBackSprie, ccp(sx, sy+5), getlocal("achievement_lb2"), G_getLS(22,16), {anchorCcp=ccp(0,1), fColor=G_ColorEquipBlue})

        local function getStr(k, v)
            local key=getlocal("superEquip_attUp_"..k)
            if k=="dmg" or k=="accuracy" or k=="crit" then
                return getlocal("achievement_lb3",{key, v*100}).."%"
            else
                return getlocal("achievement_lb3",{key, v})
            end
        end
        local medId="m1"
        local cfg=achievementVoApi:getAchievementCfg().medalList[medId]
        if cfg then
            for k,v in pairs(cfg.attr) do
                sy=sy-32
                G_addLb(upBackSprie, ccp(sx, sy), getStr(k,v), G_getLS(20,16), {anchorCcp=ccp(0,1)})
            end
        end

        local pic=achievementVoApi:getCJIcon()
        local iconSp=G_addSp(upBackSprie, ccp(30, bgHeight*0.5), pic, {scale=1.2, anchorCcp=ccp(0,0.5)})
        achievementVoApi:addEffSp(iconSp)
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)


    self.tvWidth=G_VisibleSizeWidth-40
    self.cellHeight=280
	local function callBack(...)
       return self:eventHandler(...)
    end
    local hd=LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvWidth,posY-35),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(20,20)
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(80)
    local function refreshAvts(event,data)
        self:refresh()
    end
    self.refreshListener=refreshAvts
    eventDispatcher:addEventListener("main.avt.refresh",self.refreshListener)

    return self.bgLayer
end

function achievementWallLayer:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        if self.avtNum then
            return math.ceil(self.avtNum/3)
        end
        return 0
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=CCSizeMake(self.tvWidth,self.cellHeight)
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local spaceX,iconWidth=16,190
        local firstPosX=(self.tvWidth-2*spaceX-3*iconWidth)/2
        for i=1,3 do
        	local avtIdAndIndex=self.personAvtCfg[3*idx+i]
        	if avtIdAndIndex==nil then
        		do break end
        	end
            local avtId = avtIdAndIndex[1]
            local avtIndex = avtIdAndIndex[2]
            -- print("~~~~~~~~~~~avtId: ", avtId, avtIndex)
            if avtId == nil or avtIndex == nil then
                do break end
            end
            local avtCfg = achievementVoApi:getPersonAvtCfgById(avtId)
            if avtCfg == nil then
                do break end
            end
            local avttype = avtCfg.type
            local unlockFlag,openLv=achievementVoApi:getAvtModuleUnlockFlag(avttype,self.share)
        	local _state=achievementVoApi:getAvtState(1,avtId,avtIndex,nil,self.share)
            local avtSp=achievementVoApi:getAvtIcon(1,avtId,avtIndex,nil,nil,nil,_state,self.share)
            avtSp:setAnchorPoint(ccp(0.5,0.5))
            avtSp:setPosition(firstPosX+(2*i-1)/2*iconWidth+(i-1)*spaceX,self.cellHeight/2)
        	cell:addChild(avtSp)

            local stateStr,color=getlocal("superEquip_noHad"),G_ColorWhite
            if unlockFlag==1 then
                if _state==2 then
                    local _getTime=achievementVoApi:getActivateTimeById(1,avtId,avtIndex,nil,self.share)
                    stateStr,color=getlocal("achievement_getTime",{G_getDateStr(_getTime,true,true)}),G_ColorGray2
                elseif _state==1 then
                    stateStr,color=getlocal("achievement_isActivate"),G_ColorRed
                end
            elseif unlockFlag == 0 then
                stateStr=getlocal("not_open")
            else
                stateStr=getlocal("backstage12013")
            end
            local stateLb=GetTTFLabelWrap(stateStr,18,CCSizeMake(avtSp:getContentSize().width-5,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
            stateLb:setPosition(avtSp:getContentSize().width/2,25)
            stateLb:setColor(color)
            avtSp:addChild(stateLb)
        end
        return cell
    elseif fn=="ccTouchBegan" then
           self.isMoved=false
           return true
    elseif fn=="ccTouchMoved" then
           self.isMoved=true
    elseif fn=="ccTouchEnded"  then  
    elseif fn=="ccScrollEnable" then
    end
end

--不同成就等级播放的效果是不一样的
function achievementWallLayer:playMainLayerEffect()
    local escale=1
    if self.share then --是分享页面的话适配需求
        escale=0.98
    end
    local mainEffectSp=CCSprite:create("public/avt_mainbg.jpg")
    mainEffectSp:setAnchorPoint(ccp(0.5,1))
    mainEffectSp:setScale(escale)
    mainEffectSp:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-215)
    self.bgLayer:addChild(mainEffectSp)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local barSp=CCSprite:createWithSpriteFrameName("resourceBar.png")
    barSp:setAnchorPoint(ccp(0.5,1))
    barSp:setPosition(mainEffectSp:getPositionX(),mainEffectSp:getPositionY()+5)
    self.bgLayer:addChild(barSp,5)

    local effectClipper=CCClippingNode:create()
    effectClipper:setContentSize(CCSizeMake(mainEffectSp:getContentSize().width,mainEffectSp:getContentSize().height))
    effectClipper:setAnchorPoint(ccp(0.5,1))
    effectClipper:setScale(escale)
    effectClipper:setPosition(mainEffectSp:getPosition())
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(mainEffectSp:getContentSize().width,mainEffectSp:getContentSize().height),1,1)
    effectClipper:setStencil(stencil)
    self.bgLayer:addChild(effectClipper,1)
    self.effectClipper=effectClipper

    if self.tankBodySp==nil then
        local tankBodySp=CCSprite:createWithSpriteFrameName("avttank.png")
        tankBodySp:setPosition(233.5,180.5)
        self.effectClipper:addChild(tankBodySp,3)
        self.tankBodySp=tankBodySp

        local originalPos,targetPos=ccp(379,275.5),ccp(351,255.5)
        local paotouSp=CCSprite:createWithSpriteFrameName("avttankpao.png")
        paotouSp:setPosition(originalPos)
        self.effectClipper:addChild(paotouSp,2)

        local acArr=CCArray:create()
        local moveTo1=CCMoveTo:create(0.2,targetPos) --炮管移动到发射点位置
        local moveTo2=CCMoveTo:create(0.5,originalPos) --炮管恢复到原来的位置
        local function shoot()
            local firePos=ccp(targetPos.x+paotouSp:getContentSize().width/2,targetPos.y+paotouSp:getContentSize().height/2)
            G_playParticle(self.effectClipper,firePos,"scene/loadingEffect/fire.plist",nil,true,0.8,nil,2,38)
        end
        local shootFunc=CCCallFunc:create(shoot)
        acArr:addObject(moveTo1)
        acArr:addObject(shootFunc)
        acArr:addObject(moveTo2)
        acArr:addObject(CCDelayTime:create(math.random(3,6)))
        local seq=CCSequence:create(acArr)
        paotouSp:runAction(CCRepeatForever:create(seq))
        local posType=kCCPositionTypeRelative
        --火焰效果
        local firePosY=-40
        local fireCfg={ccp(600,firePosY),ccp(580,firePosY),ccp(540,firePosY),ccp(500,firePosY),ccp(460,firePosY),ccp(60,firePosY)}
        for k,v in pairs(fireCfg) do
            G_playParticle(self.effectClipper,v,"scene/loadingEffect/burn.plist",posType,true,1,ccp(0.5,0),5)
            G_playParticle(self.effectClipper,v,"scene/loadingEffect/flake.plist",posType,true,1,ccp(0.5,0),5)
            G_playParticle(self.effectClipper,v,"scene/loadingEffect/smog.plist",posType,true,1,ccp(0.5,0),5)
        end
        local extraFlakeCfg={ccp(500,190),ccp(640,140),ccp(460,220)}
        local extraSmogCfg={ccp(650,190)}
        for k,v in pairs(extraFlakeCfg) do
            G_playParticle(self.effectClipper,v,"scene/loadingEffect/flake.plist",posType,true,1,ccp(0.5,0),5)
        end
        for k,v in pairs(extraSmogCfg) do
            G_playParticle(self.effectClipper,v,"scene/loadingEffect/smog.plist",posType,true,1,ccp(0.5,0),5)
        end

        local logoSpName=nil
        if platCfg.platCfgGameLogoSingleFile~=nil and platCfg.platCfgGameLogoSingleFile[G_curPlatName()]~=nil then
            logoSpName=platCfg.platCfgGameLogoSingleFile[G_curPlatName()][G_getCurChoseLanguage()]
        else
            logoSpName=platCfg.platCfgGameLogo[G_curPlatName()][G_getCurChoseLanguage()]
        end
        -- local newLoadingDisabledCfg=platCfg.platCfgNewLoadingDisabled[G_curPlatName()] --不能使用新的loading效果的配置
        -- if platCfg.platCfgNewLogoEffect[logoSpName] and newLoadingDisabledCfg==nil then
        --     logoSpName="Logo_zh.png"
        -- end
        if logoSpName then
            local logoWidth=250
            local logoSp
            if platCfg.platCfgGameLogoSingleFile~=nil and platCfg.platCfgGameLogoSingleFile[G_curPlatName()]~=nil then
                logoSp=CCSprite:create("scene/logoImage/"..logoSpName)
            else
                logoSp=CCSprite:createWithSpriteFrameName(logoSpName~=nil and logoSpName or "Logo.png")
            end
            logoSp:setScale(logoWidth/logoSp:getContentSize().width)
            logoSp:setPosition(logoWidth/2,60)
            self.effectClipper:addChild(logoSp,4)
        end
    end

    local stage=achievementVoApi:getAchievementCfg().stage
    --播放士兵从山坡上移动的效果
    if self.soldierSp==nil and self.avtLv>=stage[1] then
        local originalPos,targetPos=ccp(-22.5,267),ccp(234,190)
        local soldierSp=CCSprite:createWithSpriteFrameName("avtsoldier_1.png")
        soldierSp:setFlipX(true)
        soldierSp:setVisible(false)
        soldierSp:setPosition(originalPos)
        self.effectClipper:addChild(soldierSp)
        self.soldierSp=soldierSp

        local pzArr=CCArray:create()
        for kk=1,6 do
            local nameStr="avtsoldier_"..kk..".png"
            local frame=CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            pzArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(pzArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        local repeatForever=CCRepeatForever:create(animate)
        soldierSp:runAction(repeatForever)

        local acArr=CCArray:create()
        local function moveBegin()
            self.soldierSp:setVisible(true)
        end
        local mt=8
        local moveTo=CCMoveTo:create(mt,targetPos)
        local function moveEnd()
            self.soldierSp:setPosition(originalPos)
            self.soldierSp:setVisible(false)
        end
        acArr:addObject(CCCallFunc:create(moveBegin))
        acArr:addObject(moveTo)
        acArr:addObject(CCCallFunc:create(moveEnd))
        acArr:addObject(CCDelayTime:create(math.random(1,3)))
        local seq=CCSequence:create(acArr)
        soldierSp:runAction(CCRepeatForever:create(seq))

        if self.lastAvtLv<stage[1] then --说明此次是触发新效果的时机，需要给出一闪一闪的着重表现的效果
            local blinkArr=CCArray:create()
            for i=1,3 do
                local fadeOut=CCFadeOut:create(0.5)
                local fadeIn=CCFadeIn:create(0.5)
                blinkArr:addObject(fadeOut)
                blinkArr:addObject(fadeIn)
                blinkArr:addObject(CCDelayTime:create(0.1))
            end
            local blinkSeq=CCSequence:create(blinkArr)
            soldierSp:runAction(blinkSeq)
        end
    end
    --播放战机划过天空的效果
    if self.flyPlaneSp==nil and self.avtLv>=stage[2] then
        local originalPos,targetPos,originalScale,targetScale=ccp(-112.5,293),ccp(752.5,418),0.3,1
        local flyPlaneSp=CCSprite:createWithSpriteFrameName("avtplanes.png")
        flyPlaneSp:setPosition(originalPos)
        flyPlaneSp:setVisible(false)
        flyPlaneSp:setScale(originalScale)
        self.effectClipper:addChild(flyPlaneSp)
        self.flyPlaneSp=flyPlaneSp

        local acArr=CCArray:create()
        local function moveBegin()
            self.flyPlaneSp:setVisible(true)
            self.flyPlaneSp:setScale(originalScale)
        end
        local mt=1.5
        local moveTo=CCMoveTo:create(mt,targetPos)
        local function moveEnd()
            self.flyPlaneSp:setPosition(originalPos)
            self.flyPlaneSp:setVisible(false)
        end
        acArr:addObject(CCCallFunc:create(moveBegin))
        local scaleTo=CCScaleTo:create(mt,targetScale)
        local spawnArr=CCArray:create()
        spawnArr:addObject(moveTo)
        spawnArr:addObject(scaleTo)
        local spawn=CCSpawn:create(spawnArr)
        acArr:addObject(spawn)
        acArr:addObject(CCCallFunc:create(moveEnd))
        acArr:addObject(CCDelayTime:create(math.random(1,3)))
        local seq=CCSequence:create(acArr)
        flyPlaneSp:runAction(CCRepeatForever:create(seq))

        if self.lastAvtLv<stage[2] then --说明此次是触发新效果的时机，需要给出一闪一闪的着重表现的效果
            local blinkArr=CCArray:create()
            for i=1,3 do
                local fadeOut=CCFadeOut:create(0.2)
                local fadeIn=CCFadeIn:create(0.2)
                blinkArr:addObject(fadeOut)
                blinkArr:addObject(fadeIn)
                blinkArr:addObject(CCDelayTime:create(0.1))
            end
            local blinkSeq=CCSequence:create(blinkArr)
            flyPlaneSp:runAction(blinkSeq)
        end
    end
    --播放副将的效果
    local function flickStar(target,pos,scale,dt,intervalt)
        local blingSp=CCSprite:createWithSpriteFrameName("emblemBling.png")
        blingSp:setPosition(pos)
        blingSp:setScale(0)
        blingSp:setOpacity(0)
        target:addChild(blingSp,10)

        local time,rag=0.8,360
        local scaleTo1=CCScaleTo:create(time,scale)
        local fade1=CCFadeIn:create(time)
        local rotate1=CCRotateBy:create(time,rag)
        local spawnArr1=CCArray:create()
        spawnArr1:addObject(scaleTo1)
        spawnArr1:addObject(fade1)
        spawnArr1:addObject(rotate1)
        local spawnArr2=CCArray:create()
        local scaleTo2=CCScaleTo:create(time,0)
        local fade2=CCFadeOut:create(time)
        local rotate2=CCRotateBy:create(time,rag)
        spawnArr2:addObject(scaleTo2)
        spawnArr2:addObject(fade2)
        spawnArr2:addObject(rotate2)
        local spawn1=CCSpawn:create(spawnArr1)
        local spawn2=CCSpawn:create(spawnArr2)
        local acArr=CCArray:create()
        if dt and dt>0 then
            acArr:addObject(CCDelayTime:create(dt))
        end
        acArr:addObject(spawn1)
        acArr:addObject(spawn2)
        if intervalt and intervalt>0 then
            acArr:addObject(CCDelayTime:create(intervalt))
        end
        local seq=CCSequence:create(acArr)
        blingSp:runAction(CCRepeatForever:create(seq))
    end
    if self.viceHeroSp==nil and self.avtLv>=stage[3] then
        local heroSp=CCSprite:createWithSpriteFrameName("avthero1.png")
        heroSp:setPosition(523,128)
        self.effectClipper:addChild(heroSp,6)
        self.viceHeroSp=heroSp

        local function flick()
            flickStar(self.effectClipper,ccp(613.5,239.5),0.6,0,5) --指尖闪光
            flickStar(self.effectClipper,ccp(506.5,113.5),0.5,1,3) --勋章闪光
        end
        if self.lastAvtLv<stage[3] then --说明此次是触发新效果的时机，需要给出一闪一闪的着重表现的效果
            heroSp:setOpacity(0)
            local fadeIn=CCFadeIn:create(2)
            local flickFunc=CCCallFunc:create(flick)
            heroSp:runAction(CCSequence:createWithTwoActions(fadeIn,flickFunc))
        else
            flick()
        end
    end
    --播放主将的效果
    if self.mainHeroSp==nil and self.avtLv>=stage[4] then
        local heroSp=CCSprite:createWithSpriteFrameName("avthero2.png")
        heroSp:setPosition(386,126.5)
        self.effectClipper:addChild(heroSp,7)
        self.mainHeroSp=heroSp
        local function flick()
            flickStar(self.effectClipper,ccp(465.5,112.5),0.4,0.5,3) --勋章闪光
            flickStar(self.effectClipper,ccp(423.5,127.5),0.5,1.5,2) --勋章闪光
        end
        if self.lastAvtLv<stage[4] then --说明此次是触发新效果的时机，需要给出一闪一闪的着重表现的效果
            heroSp:setOpacity(0)
            local fadeIn=CCFadeIn:create(2)
            local flickFunc=CCCallFunc:create(flick)
            heroSp:runAction(CCSequence:createWithTwoActions(fadeIn,flickFunc))
        else
            flick()
        end
    end
    self.lastAvtLv=self.avtLv
end

function achievementWallLayer:refresh()
    local curLv=achievementVoApi:getAchievementLv()
    if curLv~=self.avtLv then --等级发生变化时刷新等级相关
        self.lastAvtLv = self.avtLv
        self.avtLv=curLv

        if self.avtLevelLb and tolua.cast(self.avtLevelLb,"CCLabelTTF") then
            self.avtLevelLb:setString(getlocal("achievement_level",{self.avtLv}))
        end
    end

    local curRank=achievementVoApi:getAchievementRank()
    if curRank~=self.avtRank then --排行发生变化时刷新排行相关
        self.lastAvtRank = self.avtRank
        self.avtRank=curRank

        if self.avtRankLb and tolua.cast(self.avtRankLb,"CCLabelTTF") then
            self.avtRankLb:setString(getlocal("achievement_rank",{self.avtRank}))
        end
    end

    local curLike=achievementVoApi:getAchievementLike()
    if curLike~=self.avtLike then --点赞数发生变化时刷新点赞数相关
        self.lastAvtLike = self.avtLike
        self.avtLike=curLike

        if self.avtLikeLb and tolua.cast(self.avtLikeLb,"CCLabelTTF") then
            self.avtLikeLb:setString(getlocal("achievement_like",{self.avtLike}))
        end
    end

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end

end

function achievementWallLayer:dispose()
	self.share=nil
    self.avtLv=nil
    self.lastAvtLv=nil
    self.avtRank=nil--当前成就排行
    self.lastAvtRank=nil--旧的成就排行
    self.avtLike=nil--当前成就点赞数
    self.lastAvtLike=nil--旧的成就点赞数
    self.effectClipper=nil
    self.tankBodySp=nil
    self.soldierSp=nil
    self.flyPlaneSp=nil
    self.mainHeroSp=nil
    self.heroSp=nil
    self.sortIdx=nil
    self.personAvtCfg=nil
    self.serverAvtCfg=nil
    self.avtLayer=nil
    self.tv=nil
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

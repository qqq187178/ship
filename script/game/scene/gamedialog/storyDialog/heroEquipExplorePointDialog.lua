heroEquipExplorePointDialog = {}

function heroEquipExplorePointDialog:new(chapterId,parentDialog)
    local  nc = {}
    setmetatable(nc,self)
    self.__index=self
    self.chapterId=chapterId      --当前章节
    self.parentDialog=parentDialog
    self.bottomBgSp = nil
    self.guangSp = nil
    self.ifGetReward=false--是否领取过奖励
    self.dataChangedListener = nil
    self.energyChangedListener = nil

    self.checkPointTab = {}

    self.cloudNum = 0 -- 地图上漂浮云的数量
    self.cloudNumMax = 5 -- 地图上云的最大数量
    self.refreshCloudFlag = false -- 是否开始刷新云
    self.starSpBatchNode = nil -- 星星、锁头、方向标、云彩等图片优化

    self.flicker = nil
    self.startSize = nil
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/hero_icon_ar.plist")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/hero/heroIcons1.plist")--英雄头像
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/elite_story_image.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    return nc
end

function heroEquipExplorePointDialog:init(layerNum)
    self.layerNum=layerNum

    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    -- self.bgLayer:setIsSallow(true)
    self.bgLayer:setTouchEnabled(true)
    self.bgLayer:setBSwallowsTouches(true)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-10)

    self.clayer=CCLayer:create()
    self.clayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.sceneSp=CCSprite:create(G_StoryCheckPointBg)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.sceneSp:setAnchorPoint(ccp(0,0))
    local scaleSize = G_VisibleSizeHeight / self.sceneSp:getContentSize().height
    self.sceneSp:setScale(scaleSize)
    self.sceneSp:setPosition(ccp(0,0))
    self.clayer:addChild(self.sceneSp,0)
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local worldSpBatchNode = nil
    -- 静态图片叠加
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldMap.plist")
    worldSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/worldMap.png")
    self.clayer:addChild(worldSpBatchNode,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/story_star_batch_image.plist")
    self.starSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/story_star_batch_image.png")
    self.clayer:addChild(self.starSpBatchNode,3)
    local sceneSp=CCSprite:createWithSpriteFrameName("worldMap_1.png")
    -- 海面小图片真实大小
    local spRealSize = self.sceneSp:getContentSize()
    -- 海面小图片可视大小
    local spSize = CCSizeMake(152,110)
    local max1 = math.ceil(G_VisibleSizeWidth/spSize.width)
    local max2 = math.ceil(G_VisibleSizeHeight/spSize.height)
    for k=1,max1*max2 do
        local rand = math.random(1,14) 
        -- 随机第一帧
        local tmpSp = CCSprite:createWithSpriteFrameName("worldMap_"..rand..".png")
        tmpSp:setOpacity(100)
        tmpSp:setAnchorPoint(ccp(0,0))
        local x = (k%max1-1)*spSize.width
        local y = math.floor(k/(max1 + 1))*spSize.height
        tmpSp:setPosition(ccp(x,y))
        worldSpBatchNode:addChild(tmpSp)
        -- 图片名
        local nameStr
        -- 每一帧
        local frame
        -- 添加海水动画
        local seaArr=CCArray:create()
        -- 随机动画第一帧
        for i=rand,14 do
            nameStr="worldMap_"..i..".png"
            frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            seaArr:addObject(frame)
        end
        if rand > 1 then
            for i=1,rand-1 do
                nameStr="worldMap_"..i..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                seaArr:addObject(frame)
            end
        end
        local animation=CCAnimation:createWithSpriteFrames(seaArr)
        animation:setDelayPerUnit(0.1)
        local animate=CCAnimate:create(animation)
        local actionRepeat=CCRepeatForever:create(animate)
        tmpSp:runAction(actionRepeat)
    end
    
    self.clayer:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.clayer,3)

    -- 添加黑色迷雾效果
    local blackFogSp = CCSprite:createWithSpriteFrameName("story_scene_black1.png")
    blackFogSp:setOpacity(200)
    blackFogSp:setScaleX(G_VisibleSizeWidth/blackFogSp:getContentSize().width)
    blackFogSp:setScaleY(G_VisibleSizeHeight/blackFogSp:getContentSize().height)
    blackFogSp:setAnchorPoint(ccp(0.5,0.5))
    blackFogSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayer:addChild(blackFogSp,6)

    -- 上部标题条
    local bgSp1 = CCSprite:createWithSpriteFrameName("elite_image_up.png")
    bgSp1:setAnchorPoint(ccp(0.5,1))
    bgSp1:setPosition(ccp(self.bgLayer:getContentSize().width+bgSp1:getContentSize().width/2,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSp1,8)
    local xMove = self.bgLayer:getContentSize().width/2+bgSp1:getContentSize().width/2+15
    local delayTime = CCDelayTime:create(0.2)
    local moveTo1 = CCMoveBy:create(0.15,CCPointMake(-xMove/2,0))
    local moveTo2 = CCMoveBy:create(0.1,CCPointMake(-xMove/4,0))
    local moveTo3 = CCMoveBy:create(0.05,CCPointMake(-xMove/4,0))
    local acArr = CCArray:create()
    acArr:addObject(delayTime)
    acArr:addObject(moveTo1)
    acArr:addObject(moveTo2)
    acArr:addObject(moveTo3)
    local seq=CCSequence:create(acArr)
    bgSp1:runAction(seq)
    -- 右侧帅气框
    local bgSpRight = CCSprite:createWithSpriteFrameName("elite_image_right.png")
    bgSpRight:setAnchorPoint(ccp(1,1))
    bgSpRight:setPosition(ccp(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSpRight,8)
    -- 章节标题
    local chapterName = heroEquipChallengeVoApi:getLocalChaperName(self.chapterId)
    local nameSize=30
    local hAlignment,vAlignment = nil,nil
    if G_getCurChoseLanguage()=="ru" or G_getCurChoseLanguage()=="ar" or G_getCurChoseLanguage()=="en" or G_getCurChoseLanguage()=="de" then
        nameSize=25
    end
    local nameLbl = GetTTFLabelWrap(chapterName,nameSize,CCSizeMake(bgSp1:getContentSize().width-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    nameLbl:setAnchorPoint(ccp(0,0.5))
    nameLbl:setPosition(ccp(30,bgSp1:getContentSize().height/2+3))
    bgSp1:addChild(nameLbl,1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- 底部背景框
    self.bottomBgSp = CCSprite:create("boatImage/story/chapter/story_ui_bottom.png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.bottomBgSp:setPosition(ccp(self.bgLayer:getContentSize().width/2,10))
    self.bottomBgSp:setAnchorPoint(ccp(0.5,0))
    self.bgLayer:addChild(self.bottomBgSp,9)

    local curStarNum = heroEquipChallengeVoApi:getCurStarNum(self.chapterId)
    local maxStarNum = heroEquipChallengeVoApi:getMaxStarNum(self.chapterId)
    local getRewardFlag = heroEquipChallengeVoApi:getRewardFlag(self.chapterId)
    local function clickBoxHandler()
       if self.ifGetReward==true then
            return
       end
       local curStarNum = heroEquipChallengeVoApi:getCurStarNum(self.chapterId)
       if curStarNum<maxStarNum then
            -- smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("get_prop_error1"),28)
            local awardTab=FormatItem(hChallengeCfg.chapterReward[self.chapterId].content.reward,true)
            smallDialog:showRewardDialog("TankInforPanel.png",CCSizeMake(500,600),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),true,self.layerNum+1,{getlocal("heroequipExploreGet",{maxStarNum})},G_t5,awardTab) 
            return
       end
       if heroEquipChallengeVoApi:getRewardFlag(self.chapterId)==1 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_hadReward"),G_t5)
            return
       end
       local function getRewardHandler(n,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.reward then
                    local award=FormatItem(sData.data.reward) or {}
                    for k,v in pairs(award) do
                        G_addPlayerAward(v.type,v.key,v.id,v.num)
                    end
                    G_showRewardTip(award,true)
                    heroEquipChallengeVoApi:setRewardFlag(self.chapterId)
                    if self.ifGetReward==false then
                        if self and self.boxIcon then
                            self.boxIcon:setVisible(false)
                        end
                        if self and self.openBoxIcon then
                            self.openBoxIcon:setVisible(true)
                        end
                        if self and self.guangSp then
                            self.guangSp:stopAllActions()
                            self.guangSp:removeFromParentAndCleanup(true)
                            self.guangSp=nil
                        end
                    end
                    self.ifGetReward=true
                end
            end
       end
       socketHelper:equipGetReward(self.chapterId,getRewardHandler)
    end
    local boxIcon
    if getRewardFlag==1 then
        boxIcon = LuaCCSprite:createWithSpriteFrameName("SeniorBoxOpen.png",clickBoxHandler)
    else
        boxIcon = LuaCCSprite:createWithSpriteFrameName("SeniorBox.png",clickBoxHandler)
    end
    boxIcon:setTouchPriority(-(self.layerNum-1)*20-13)
    boxIcon:setAnchorPoint(ccp(0.5,0.5))
    boxIcon:setPosition(ccp(80,self.bottomBgSp:getContentSize().height/2))
    self.bottomBgSp:addChild(boxIcon,2)
    boxIcon:setScale(0.7)
    boxIcon:setTag(31)
    self.boxIcon=boxIcon

    if curStarNum>=maxStarNum and getRewardFlag==0 then
        self.guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        self.bottomBgSp:addChild(self.guangSp)
        self.guangSp:setPosition(ccp(80,self.bottomBgSp:getContentSize().height/2))
        local rotateBy = CCRotateBy:create(4,360)
        local reverseBy = rotateBy:reverse()
        self.guangSp:runAction(CCRepeatForever:create(reverseBy))
    end

    local starIcon = CCSprite:createWithSpriteFrameName("StarIcon.png")
    starIcon:setAnchorPoint(ccp(0,0))
    starIcon:setPosition(ccp(boxIcon:getPositionX() + boxIcon:getContentSize().width/2 * 0.7 + 10,14))
    self.bottomBgSp:addChild(starIcon)

    local openBoxIcon = CCSprite:createWithSpriteFrameName("SeniorBoxOpen.png")
    openBoxIcon:setAnchorPoint(ccp(0,0))
    openBoxIcon:setPosition(ccp(20,5))
    self.bottomBgSp:addChild(openBoxIcon)
    openBoxIcon:setScale(0.7)
    openBoxIcon:setTag(32)
    openBoxIcon:setVisible(false)
    self.openBoxIcon=openBoxIcon
    
    self.starNumLb = GetTTFLabelWrap(curStarNum.."/"..maxStarNum,G_t11,CCSize(100, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.starNumLb:setAnchorPoint(ccp(0,0))
    self.starNumLb:setPosition(ccp(starIcon:getPositionX() + 40,14+5))
    self.bottomBgSp:addChild(self.starNumLb)

    local energyIcon = CCSprite:createWithSpriteFrameName("energyIcon.png")
    energyIcon:setAnchorPoint(ccp(0,0))
    energyIcon:setScale(1.1)
    energyIcon:setPosition(ccp(450,14))
    self.bottomBgSp:addChild(energyIcon)

    local curEnergy = playerVoApi:getEnergy()
    -- local maxEnergy = checkPointVoApi:getMaxEnergy()
    self.energyNumLb = GetTTFLabelWrap(curEnergy.."/"..G_playerEnergyMax,G_t11,CCSize(100, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
    self.energyNumLb:setAnchorPoint(ccp(0,0))
    self.energyNumLb:setPosition(ccp(energyIcon:getPositionX()+energyIcon:getContentSize().width+5,14+5))
    self.bottomBgSp:addChild(self.energyNumLb)

    
    -- 初始化小关卡
    self:initCheckPoint()
    --添加云朵
    for num=1,self.cloudNumMax do
        self:addCloud()
    end
    -- 开始刷新云
    self.refreshCloudFlag = true
    -- 隐藏章节layer
    self:hideParentLayer()

    local function close()
        PlayEffect(audioCfg.mouseClick)   
        self:showParentLayer() 
        self:dispose()
    end
    local closeBtnItem = GetButtonItem("closeBtn.png","closeBtn_Down.png","closeBtn_Down.png",close,nil,nil,nil);
    closeBtnItem:setPosition(0, 0)
    closeBtnItem:setAnchorPoint(CCPointMake(0,0))

    self.closeBtn = CCMenu:createWithItem(closeBtnItem)
    self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-14)
    self.closeBtn:setPosition(ccp(G_VisibleSizeWidth-closeBtnItem:getContentSize().width,G_VisibleSizeHeight-closeBtnItem:getContentSize().height))
    self.bgLayer:addChild(self.closeBtn,10)

    local function dataChanged(event,data)
        self:refreshData()
    end
    self.dataChangedListener = dataChanged
    eventDispatcher:addEventListener("equipExplore.dataChange",dataChanged)

    local function energyMaxChanged(event,data)
        self:refreshEnergyLb()
    end
    self.energyChangedListener = energyMaxChanged
    eventDispatcher:addEventListener("playerEnergyMax.changed",energyMaxChanged)
    return self.bgLayer
end


function heroEquipExplorePointDialog:addCloud(minPosX)
    if minPosX==nil then
        minPosX = 0
    end
    local rand = math.random
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- 随机云的图片
    local cloudSp = CCSprite:createWithSpriteFrameName("story_story_cloud_"..rand(1,5)..".png")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local scale = rand(200,250)*0.01
    -- 随机云的大小
    cloudSp:setScale(scale)
    -- 随机云的初始位置
    local posX = rand(minPosX+cloudSp:getContentSize().width*scale/2,G_VisibleSizeWidth*2)
    local posY = rand(cloudSp:getContentSize().height,G_VisibleSizeHeight-cloudSp:getContentSize().height)
    local startPos = CCPointMake(posX,posY)
    -- 云移动到左侧屏幕外
    local endPos = CCPointMake(-cloudSp:getContentSize().width*scale/2,posY)
    cloudSp:setOpacity(170)
    cloudSp:setPosition(ccp(posX,posY))
    self.starSpBatchNode:addChild(cloudSp,20)
    -- 云固定速度
    local speed = 10
    -- moveTo距离
    local distance = math.sqrt((startPos.x-endPos.x)*(startPos.x-endPos.x))
    -- 计算时间
    local needTime = distance/speed

    local moveTo = CCMoveTo:create(needTime,endPos)
    -- 移动出屏幕释放自己
    local function resetPosFunc()
        if cloudSp then
            cloudSp:removeFromParentAndCleanup(true)
            cloudSp = nil
        end
        -- 云数量-1
        self.cloudNum = self.cloudNum - 1
    end
    local callBack = CCCallFunc:create(resetPosFunc)
    local seq = CCSequence:createWithTwoActions(moveTo,callBack)
    cloudSp:runAction(seq)
    -- 云的数量+1
    self.cloudNum = self.cloudNum + 1
end


function heroEquipExplorePointDialog:openSmallExploerDialog(index)
    require "luascript/script/game/scene/gamedialog/heroDialog/heroEquipSmallDialog"

    local starnum = heroEquipChallengeVoApi:getPointCurStarNum(self.chapterId,index)
    local maxStarNum = heroEquipChallengeVoApi:getPointMaxStarNum()
    local newStarnum = heroEquipChallengeVoApi:getPointCurStarNum(self.chapterId,index)
    local function callBack3()--进攻或扫荡后刷新界面
        newStarnum = heroEquipChallengeVoApi:getPointCurStarNum(self.chapterId,index)
        if starnum ~= newStarnum then
            if self and self.checkPointTab[index].shipIcon then
                self:endBattle(self.checkPointTab[index].shipIcon,starnum,newStarnum,index)
            end
        end
        self:refreshData() 
    end
    local sid=heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(self.chapterId,index)
    local canGetReward = hChallengeCfg.list[sid].clientReward.rand
    smallDialog:showExplorePointDialog(canGetReward,self.chapterId,index,starnum,maxStarNum,self.layerNum+1,callBack3)
end


-- 初始化章节里面的小关卡节点
function heroEquipExplorePointDialog:initCheckPoint()
    local cStar=CCSprite:createWithSpriteFrameName("story_starIconEmpty.png")
    self.startSize = cStar:getContentSize()
    --小关卡总数
    local pointNum = heroEquipChallengeVoApi:getChapterNum()
    -- 添加小关卡
    for i=1,pointNum do
        -- 小关卡配置(显示同关卡每一章的前五关一致)
        local checkPointCfg = checkPointVoApi:getCfgBySid(tostring(i+10000 + (self.chapterId - 1) * checkPointVoApi:getChapterNum()))
        local starnum = heroEquipChallengeVoApi:getPointCurStarNum(self.chapterId,i)
        local maxStarNum = heroEquipChallengeVoApi:getPointMaxStarNum()

        self.checkPointTab[i]={}
        if checkPointCfg and checkPointCfg.style then
            local function attackHandler(object,fn,tag )
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                local isUnlock = heroEquipChallengeVoApi:checkPointIsUnlock(self.chapterId,i)
                if isUnlock == true then
                    self:openSmallExploerDialog(tag-100)
                end
            end
            -- 获得小关卡图标位置的配置对象
            local pointPosCfg = checkPointVoApi:getCfgBySid(tostring(i+100000))
            --小关卡坐标
            local shipPosX = 0
            local shipPosY = 0
            local shipScale = 0.6
            if pointPosCfg then
                shipPosX = pointPosCfg.x
                shipPosY = pointPosCfg.y
            end
            local shipName = checkPointCfg.style
            if pointPosCfg.style~=nil and pointPosCfg.style~="" then
                shipName = pointPosCfg.style
                shipScale = 1
            end
            -- 小关卡图标
            local shipIcon=LuaCCSprite:createWithSpriteFrameName(shipName,attackHandler)
            shipIcon:setPosition(ccp(shipPosX,shipPosY))
            shipIcon:setTouchPriority(-(self.layerNum-1)*20-12)
            shipIcon:setScale(shipScale)
            shipIcon:setIsSallow(false)
            shipIcon:setTag(i+100)
            -- 如果是船，则添加两艘
            if shipName==checkPointCfg.style then
                local width = shipIcon:getContentSize().width
                local height = shipIcon:getContentSize().height
                local shipIconLeft = CCSprite:createWithSpriteFrameName(shipName)
                shipIconLeft:setPosition(ccp(width/2-width*0.15,height/2+height*0.25))
                shipIconLeft:setScale(0.8)
                shipIcon:addChild(shipIconLeft,1)
                local shipIconRight = CCSprite:createWithSpriteFrameName(shipName)
                shipIconRight:setPosition(ccp(width/2+width*0.2,height/2-height*0.2))
                shipIconRight:setScale(0.8)
                shipIcon:addChild(shipIconRight,1)
            end
            self.clayer:addChild(shipIcon,2)
            self.checkPointTab[i].shipIcon = shipIcon

            -- 方向标的坐标
            local directPosX = 0
            local directPosY = 0
            -- 方向标的旋转角度
            local rotation = 0
            -- 方向标是否沿x翻转
            local flipX = 0
            -- 方向标是否沿y翻转
            local flipY = 0
            -- 方向标
            local directIcon = CCSprite:createWithSpriteFrameName("story_CheckPointArow.png")
            -- 最后一个小关卡没有方向标
            if pointPosCfg.arow and i<pointNum then
                directPosX = pointPosCfg.arow.x
                directPosY = pointPosCfg.arow.y
                rotation = pointPosCfg.arow.rotation
                flipX = pointPosCfg.arow.flipX
                flipY = pointPosCfg.arow.flipY
                self.starSpBatchNode:addChild(directIcon,2)
                self.checkPointTab[i].directIcon = directIcon
            end
            directIcon:setPosition(ccp(directPosX,directPosY))
            -- 沿x翻转方向标
            if flipX==1 then
                directIcon:setFlipX(true)
            end
            -- 沿y翻转方向标
            if flipY==1 then
                directIcon:setFlipY(true)
            end
            directIcon:setRotation(rotation)
            
            -- 添加焦点动画
            local unlockSid=heroEquipChallengeVoApi:getUnlockChapterPoint()
            local sid=heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(self.chapterId,i)
            if unlockSid==sid then
                local xPos1,yPos1=shipIcon:getPosition()
                self.flicker=self:addFlicker(self.clayer,ccp(xPos1,yPos1))
            end
            local isUnlock = heroEquipChallengeVoApi:checkPointIsUnlock(self.chapterId,i)
            if isUnlock == false then
                local lockSp=CCSprite:createWithSpriteFrameName("story_LockIcon.png")
                lockSp:setPosition(ccp(shipPosX,shipPosY+10))
                lockSp:setScaleX(0.7)
                lockSp:setScaleY(0.7)
                self.starSpBatchNode:addChild(lockSp,3)
                self.checkPointTab[i].lockSp=lockSp
            end

            self.checkPointTab[i].starTab={}
            local yOffPos = 0
            -- 舰队和海盗的标题位置不同
            if shipName==checkPointCfg.style then
                yOffPos = 15
            else
                yOffPos = 31
            end

            for j=1,maxStarNum do
                if j<=starnum then
                    cStar = CCSprite:createWithSpriteFrameName("story_gameoverstar_black.png")
                    cStar:setScale(self.startSize.width/cStar:getContentSize().width)

                    local starSp = CCSprite:createWithSpriteFrameName("story_gameoverstar_gray.png")
                    starSp:setPosition(ccp(cStar:getContentSize().width/2,cStar:getContentSize().height/2))
                    cStar:addChild(starSp)
                else
                    cStar=CCSprite:createWithSpriteFrameName("story_starIconEmpty.png")
                end

                cStar:setPosition(ccp(shipPosX+self.startSize.width*(j-2),shipPosY-shipIcon:getContentSize().height*shipScale/2+yOffPos))
                self.starSpBatchNode:addChild(cStar,2)
                table.insert(self.checkPointTab[i].starTab,j,cStar)
            end

            -- 添加小关卡标号
            local titleStr = getlocal("check_point_title",{tostring(i)})
            local titleLb = GetTTFLabel(titleStr,20)
            titleLb:setColor(G_ColorYellowPro)    
            self.clayer:addChild(titleLb,3)
            self.checkPointTab[i].titleLb = titleLb
            -- 小关卡标题加背景框
            local titleBgSp = CCSprite:createWithSpriteFrameName("story_building_name.png")
            local titleScaleY = (titleLb:getContentSize().height+5) / titleBgSp:getContentSize().height
            titleBgSp:setScaleY(titleScaleY)
            local titleScaleX = (titleLb:getContentSize().width+10) / titleBgSp:getContentSize().width
            titleBgSp:setScaleX(titleScaleX)
            self.starSpBatchNode:addChild(titleBgSp,2)
            self.checkPointTab[i].titleBgSp = titleBgSp

            local yOffPos = 0
            local labelYoff = 0
            -- 舰队和海盗的标题位置不同
            if shipName==checkPointCfg.style then
                titleLb:setAnchorPoint(ccp(0.5,1))
                titleBgSp:setAnchorPoint(ccp(0.5,1))
                yOffPos = 5
                labelYoff = ((titleBgSp:getContentSize().height*titleScaleY)-titleLb:getContentSize().height)/2
            else
                titleLb:setAnchorPoint(ccp(0.5,0.5))
                titleBgSp:setAnchorPoint(ccp(0.5,0.5))
            end
            titleLb:setPosition(ccp(shipPosX,shipPosY-shipIcon:getContentSize().height*shipScale/2-yOffPos-labelYoff))
            titleBgSp:setPosition(ccp(shipPosX,shipPosY-shipIcon:getContentSize().height*shipScale/2-yOffPos))
        end
    end
end

function heroEquipExplorePointDialog:refreshData()
    if self and self.starNumLb then
        local curStarNum = heroEquipChallengeVoApi:getCurStarNum(self.chapterId)
        local maxStarNum = heroEquipChallengeVoApi:getMaxStarNum(self.chapterId)
        self.starNumLb:setString(curStarNum.."/"..maxStarNum)
    end

    self:refreshEnergyLb()

    --刷新小关卡信息
    --小关卡总数
    local pointNum = heroEquipChallengeVoApi:getChapterNum()

    if self.flicker then
        self.flicker:removeFromParentAndCleanup(true)
        self.flicker = nil
    end
    -- 添加小关卡
    for i=1,pointNum do
        -- 当前章节未通过，刷新焦点动画
        local unlockSid=heroEquipChallengeVoApi:getUnlockChapterPoint()
        local sid=heroEquipChallengeVoApi:getPointIdByChapterIdAndIndex(self.chapterId,i)

        local isUnlock = heroEquipChallengeVoApi:checkPointIsUnlock(self.chapterId,i)
        local starnum = heroEquipChallengeVoApi:getPointCurStarNum(self.chapterId,i)
        local maxStarNum = heroEquipChallengeVoApi:getPointMaxStarNum()
        
        local shipIcon = self.checkPointTab[i].shipIcon
        
        local xPos1,yPos1 = CCPointMake(-999,-999),CCPointMake(-999,-999)
        if shipIcon then
            xPos1,yPos1 = shipIcon:getPosition()
        end

        if unlockSid==sid then                
            self.flicker = self:addFlicker(self.clayer,ccp(xPos1,yPos1))
        end

        if self.checkPointTab[i].lockSp and isUnlock == true then
            self.checkPointTab[i].lockSp:setVisible(false)
        end
    end

    local curStarNum = heroEquipChallengeVoApi:getCurStarNum(self.chapterId)
    local maxStarNum = heroEquipChallengeVoApi:getMaxStarNum(self.chapterId)
    local getRewardFlag = heroEquipChallengeVoApi:getRewardFlag(self.chapterId)

    if curStarNum>=maxStarNum and getRewardFlag==0 and self.guangSp == nil then
        self.guangSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        self.bottomBgSp:addChild(self.guangSp)
        self.guangSp:setPosition(ccp(80,self.bottomBgSp:getContentSize().height/2))
        local rotateBy = CCRotateBy:create(4,360)
        local reverseBy = rotateBy:reverse()
        self.guangSp:runAction(CCRepeatForever:create(reverseBy))
    end
end

function heroEquipExplorePointDialog:refreshEnergyLb()
    if self and self.energyNumLb then
        local curEnergy = playerVoApi:getEnergy()
        self.energyNumLb:setString(curEnergy.."/"..G_playerEnergyMax)
    end
end

function heroEquipExplorePointDialog:endBattle(parent,oldStarNum,newStarNum,pointId)
    if newStarNum>0 then
        for k=1,5 do
                local bombSp = CCSprite:createWithSpriteFrameName("story_bomb_1.png")
                bombSp:setOpacity(0)
                bombSp:setAnchorPoint(ccp(0.5,0.5))
                local posX = parent:getContentSize().width/2+(k-3)*20*(k%2)-3
                local posY = 30*(k%2)+20
                bombSp:setPosition(ccp(posX,posY))
                parent:addChild(bombSp,4)
                local pzArr = CCArray:create()
                for k=1,16 do
                    local nameStr="story_bomb_"..k..".png"
                    local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                    pzArr:addObject(frame)
                end
                local animation=CCAnimation:createWithSpriteFrames(pzArr)
                animation:setDelayPerUnit(0.05)
                local animate=CCAnimate:create(animation)
                local function removeSelfFunc()
                    -- 最后一个爆炸释放的是偶，播放星星动画
                    if k==5 then
                        -- self:showStarAni(self.starSpBatchNode,oldStarNum,newStarNum,pointId)
                        if self.checkPointTab[pointId] then
                            local starSp = self.checkPointTab[pointId].starTab[2]
                            if starSp then
                                self:showStarAni(self.starSpBatchNode,newStarNum,starSp:getPositionX(),starSp:getPositionY(),3)
                            end
                        end
                    end
                    if bombSp then
                        bombSp:removeFromParentAndCleanup(true)
                        bombSp = nil
                    end
                end
                local delayTime = CCDelayTime:create(0.15*(k-1))
                local fadeIn = CCFadeIn:create(0.1)
                local fadeOut = CCFadeOut:create(0.1)
                local callBack = CCCallFunc:create(removeSelfFunc)
                local function PlayEffectFunc()
                    -- 播放爆炸音效
                    PlayEffect(audioCfg.story_bomb)
                end
                local effectCallBack = CCCallFunc:create(PlayEffectFunc)
                local acArr = CCArray:create()
                acArr:addObject(delayTime)
                acArr:addObject(fadeIn)
                acArr:addObject(effectCallBack)
                acArr:addObject(animate)
                acArr:addObject(fadeOut)
                acArr:addObject(callBack)
                local seq = CCSequence:create(acArr)
                local repeatForever = CCRepeatForever:create(seq)
                
                bombSp:runAction(repeatForever)
        end
    end
    
end

function heroEquipExplorePointDialog:showStarAni(parent,m_starnum,posX,posY,zOrder)
    if zOrder==nil then
        zOrder = 0
    end

    local star1 = CCSprite:createWithSpriteFrameName("story_gameoverstar_black.png");

    local blackScale = self.startSize.width/star1:getContentSize().width

    star1:ignoreAnchorPointForPosition(false);
    star1:setAnchorPoint(ccp(0.5,0.5));
    star1:setPosition(ccp(posX-self.startSize.width,posY));
    star1:setScale(blackScale);
    parent:addChild(star1,zOrder);
    
    local star2 = CCSprite:createWithSpriteFrameName("story_gameoverstar_black.png");
    star2:ignoreAnchorPointForPosition(false);
    star2:setAnchorPoint(ccp(0.5,0.5));
    star2:setScale(blackScale);
    star2:setPosition(ccp(posX,posY));
    parent:addChild(star2,zOrder);
    
    local star3 = CCSprite:createWithSpriteFrameName("story_gameoverstar_black.png");
    star3:ignoreAnchorPointForPosition(false);
    star3:setAnchorPoint(ccp(0.5,0.5));
    star3:setPosition(ccp(posX+self.startSize.width,posY));
    star3:setScale(blackScale);
    parent:addChild(star3,zOrder);
    
    local star1_1 = CCSprite:createWithSpriteFrameName("story_gameoverstar_gray.png");

    local grayScale = self.startSize.width/star1_1:getContentSize().width

    star1_1:ignoreAnchorPointForPosition(false);
    star1_1:setAnchorPoint(ccp(0.5,0.5));
    star1_1:setPosition(ccp(posX-self.startSize.width,posY));
    star1_1:setScale(grayScale);
    star1_1:setVisible(false);
    parent:addChild(star1_1,zOrder);
    
    local star2_1 = CCSprite:createWithSpriteFrameName("story_gameoverstar_gray.png");
    star2_1:ignoreAnchorPointForPosition(false);
    star2_1:setAnchorPoint(ccp(0.5,0.5));
    star2_1:setPosition(ccp(posX,posY));
    star2_1:setScale(grayScale);
    star2_1:setVisible(false);
    star2_1:setTag(-10000);
    parent:addChild(star2_1,zOrder);
    
    local star3_1 = CCSprite:createWithSpriteFrameName("story_gameoverstar_gray.png");
    star3_1:ignoreAnchorPointForPosition(false);
    star3_1:setAnchorPoint(ccp(0.5,0.5));
    star3_1:setPosition(ccp(posX+self.startSize.width,posY));
    star3_1:setScale(grayScale);
    star3_1:setTag(-11000);
    star3_1:setVisible(false);
    parent:addChild(star3_1,zOrder);
    

    local function playMusic()
        --PlayEffect(audioCfg.battle_star)
    end
    
    local  spcArr=CCArray:create()
                   
    for kk=1,10 do
        local nameStr="story_star_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        spcArr:addObject(frame)
    end

    local animation=CCAnimation:createWithSpriteFrames(spcArr)
    animation:setRestoreOriginalFrame(true);
    animation:setDelayPerUnit(0.6/10)
    local animate=CCAnimate:create(animation)
    local starTime = 0.1;
    

    local scaleTo = CCScaleTo:create(0, grayScale);
    local scaleBy = CCScaleBy:create(starTime, grayScale*grayScale);
    local fadeTo = CCFadeTo:create(starTime, 255);
    
    local carray=CCArray:create()
    carray:addObject(animate)
    carray:addObject(scaleTo)
    local spa=CCSpawn:create(carray)
    
    local carray1=CCArray:create()
    carray1:addObject(scaleBy)
    carray1:addObject(fadeTo)
    local spa2=CCSpawn:create(carray1)
    local block1 = CCScaleTo:create(0, grayScale);
    local block2 = CCFadeTo:create(0, 255);
    star1_1:setVisible(true);
    star1_1:setScale(2);
    star1_1:setOpacity(125);
    
    
    local function createBlockActionStarTwo()
        local starTime = 0.1;
        star2_1 : setVisible(true);
        star2_1 : setScale(2);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, grayScale);
        local scaleBy = CCScaleTo:create(starTime, grayScale*grayScale);
        local fadeTo = CCFadeTo:create(starTime, 125);

        local carray=CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa=CCSpawn:create(carray)
        
        local carray1=CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2=CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, grayScale);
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
        star3_1 : setScale(2);
        star3_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, grayScale);
        local scaleBy = CCScaleTo:create(starTime, grayScale*grayScale);
        local fadeTo = CCFadeTo:create(starTime, 125);
        
        local carray=CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa=CCSpawn:create(carray)
        
        local carray1=CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2=CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, grayScale);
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
        star2_1 : setScale(2);
        star2_1 : setOpacity(125);
        local scaleto = CCScaleTo:create(0, grayScale);
        local scaleBy = CCScaleTo:create(starTime, grayScale*grayScale);
        local fadeTo = CCFadeTo:create(starTime, 125);
        
        local carray=CCArray:create()
        carray:addObject(animate)
        carray:addObject(scaleTo)
        local spa=CCSpawn:create(carray)
        
        local carray1=CCArray:create()
        carray1:addObject(scaleBy)
        carray1:addObject(fadeTo)
        local spa2=CCSpawn:create(carray1)
        local block1 = CCScaleTo:create(0, grayScale);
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

function heroEquipExplorePointDialog:dispose( ... )
    -- 清理父节点的数据
    if self.parentDialog~=nil then
        self.parentDialog:clearMapDialog()
    end
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    if G_curPlatName()=="9013001" or G_curPlatName()=="9013002" then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("ar/hero_icon_ar.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("ar/hero_icon_ar.png")
    end
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/hero/heroIcons1.plist")--英雄头像
    CCTextureCache:sharedTextureCache():removeTextureForKey("public/hero/heroIcons1.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/elite_story_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/elite_story_image.pvr.ccz")
    
    base.allNeedRefreshDialogs[8089] = nil

    eventDispatcher:removeEventListener("equipExplore.dataChange",self.dataChangedListener)
    self.dataChangedListener = nil

    eventDispatcher:removeEventListener("playerEnergyMax.changed",self.energyChangedListener)
    self.energyChangedListener = nil

    
    if self and self.guangSp then
        self.guangSp:stopAllActions()
        self.guangSp:removeFromParentAndCleanup(true)
        self.guangSp=nil
    end

    self.chapterId=nil      --当前章节
    self.parentDialog=nil
    self.ifGetReward=nil--是否领取过奖励
    self.bottomBgSp = nil

    self.checkPointTab = nil

    self.cloudNum = nil -- 地图上漂浮云的数量
    self.cloudNumMax = nil -- 地图上云的最大数量
    self.refreshCloudFlag = nil -- 是否开始刷新云
    self.starSpBatchNode = nil -- 星星、锁头、方向标、云彩等图片优化

    self.flicker = nil
    self.startSize = nil

    self = nil
end

function heroEquipExplorePointDialog:setDisplay(bool)
    if self.bgLayer then
        if bool==true then
            self.bgLayer:setVisible(true)
        else
            self.bgLayer:setVisible(false)
        end
    end
end

function heroEquipExplorePointDialog:hideParentLayer()
    if self.parentDialog~=nil then
        self.parentDialog:setHide()
    end
end

function heroEquipExplorePointDialog:showParentLayer()
    if self.parentDialog~=nil then
        self.parentDialog:setShow()
    end
end

function heroEquipExplorePointDialog:tick()
    if self.refreshCloudFlag==true and self.cloudNum<self.cloudNumMax then
        self:addCloud(G_VisibleSizeWidth)
    end
end


-- 添加焦点动画，显示在小关卡上面
function heroEquipExplorePointDialog:addFlicker(parentBg,pos)
    if parentBg then
        local targetSp = CCSprite:createWithSpriteFrameName("target_1.png")
        targetSp:setAnchorPoint(ccp(0.5,0.5))
        --targetSp:setPosition(getCenterPoint(parentBg))
        -- targetSp:setPosition(pos)
        targetSp:setPosition(ccp(pos.x+10,pos.y+5))
        parentBg:addChild(targetSp,5)
        local scaleTo1=CCScaleTo:create(0.5,1)
        local scaleTo2=CCScaleTo:create(0.5,0.8)
        local seq=CCSequence:createWithTwoActions(scaleTo1,scaleTo2)
        local repeatForever=CCRepeatForever:create(seq)
        targetSp:runAction(repeatForever)
        return targetSp
    end
    return nil
end

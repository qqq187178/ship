
-- 关卡一章节的详情dialog
storyMapDialog={}

function storyMapDialog:new(sid)
	local nc={

    lastTouchDownPoint=ccp(0,0),
    
    mapMoveDisPos=ccp(0,0),

    startDeaccleary=false,

}
	setmetatable(nc,self)
	self.__index=self


    self.sid = sid --章节ID
	self.parent = nil --父窗口，不是layer
	self.bgLayer = nil --主layer
	self.layerNum = nil --主layer的层次
    self.clayer = nil
    self.touchArr = {}
    self.multTouch = false
    self.firstOldPos = nil
    self.secondOldPos = nil
    self.startPos = ccp(0,0)
    self.isMoving = false
    self.autoMoveAddPos=nil
    self.touchEnable = true
    self.isMoved = false
    self.lastTouchDownPoint = ccp(0,0)
    self.checkPointTab = {}
    self.isShow = false
    self.rewardBg = nil
    self.iconTab = {}
    self.layerWidth = nil
    self.boundingBoxHeight = nil
    self.flicker = nil
    self.energyLbl = nil
    self.starNumLbl = nil

    self.mapDirection = 0 -- 地图滑动方向，0为横向，否则为竖向
    self.cloudNum = 0 -- 地图上漂浮云的数量
    self.cloudNumMax = 15 -- 地图上云的最大数量
    self.refreshCloudFlag = false -- 是否开始刷新云
    self.unLockNum = 0 -- 记录通过的关卡数
    self.playStarNum = 0 -- 记录播放几个星星
    self.playBombAction = false -- 是否播放爆炸动画
    self.bombSpPoint = nil -- 爆炸动画的播放坐标

    self.starSpBatchNode = nil -- 星星、锁头、方向标、云彩等图片优化

    self.energyChangedListener = nil


    -- self.attackCheck 

    -- 当前进行到第几个小关卡
    -- self.nowSmallPoint = 1
	-- require "luascript/script/config/gameconfig/storyCfg"
    return nc
end

-- 拼接地图
function storyMapDialog:init(layerNum,parent,isShowEff)
    self.chapterIdx = checkPointVoApi:getUnlockChapterSid()-10000
	self.layerNum=layerNum
	self.parent=parent
    self.isShowEff=isShowEff
	self.bgLayer=CCLayer:create()
	self.clayer=CCLayer:create()
	-- self.bgLayer:setContentSize(size)
	-- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)

    -- x
    self.layerWidth=0
    self.boundingBoxWidth=0
    -- y
	self.layerHeight=0
    self.boundingBoxHeight=0

	CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.sceneSp=CCSprite:create(G_StoryCheckPointBg)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    self.sceneSp:setAnchorPoint(ccp(0,0))
    -- local scaleSize = G_VisibleSizeWidth / self.sceneSp:getContentSize().width
    local scaleSize = 5
    self.sceneSp:setScale(scaleSize)
    self.sceneSp:setPosition(ccp(0,0))
	self.clayer:addChild(self.sceneSp,0)

    -- local cpNum=checkPointVoApi:getCheckPointNum()
    -- local checkPointCfg = checkPointVoApi:getCfgBySid(cpNum)
    -- local mapNumCfg=checkPointCfg.mapNum
    -- local mapNum=math.ceil(mapNumCfg)
    -- if mapNum and mapNum>=2 then
    --     for i=2,mapNum do
    --         CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    --         CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    --         self["sceneSp"..i]=CCSprite:create(G_StoryCheckPointBg)
    --         CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    --         CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    --         self["sceneSp"..i]:setAnchorPoint(ccp(0,0))
    --         self["sceneSp"..i]:setScale(scaleSize)

    --         if self.mapDirection==0 then
    --             -- x
    --             self["sceneSp"..i]:setPosition(ccp(G_VisibleSizeWidth*(i-1),0))
    --         else
    --             -- y
    --             self["sceneSp"..i]:setPosition(ccp(0,G_VisibleSizeWidth*(i-1)))
    --         end
    --         self.clayer:addChild(self["sceneSp"..i],1)
    --         local per=mapNumCfg-math.floor(mapNumCfg)
    --         if i==mapNum and per>0 then
    --             if self.mapDirection==0 then
    --                 -- x
    --                 self.layerWidth=self.layerWidth+G_VisibleSizeWidth*per
    --                 self.boundingBoxWidth=self.boundingBoxWidth+G_VisibleSizeWidth*per
    --             else
    --                 -- y
    --                 self.layerHeight=self.layerHeight+G_VisibleSizeWidth*per
    --                 self.boundingBoxHeight=self.boundingBoxHeight+G_VisibleSizeWidth*per
    --             end
    --         else
    --             if self.mapDirection==0 then
    --                 -- x
    --                 self.layerWidth=self.layerWidth+G_VisibleSizeWidth
    --                 self.boundingBoxWidth=self.boundingBoxWidth+G_VisibleSizeWidth
    --             else
    --                 -- y
    --                 self.layerHeight=self.layerHeight+G_VisibleSizeWidth
    --                 self.boundingBoxHeight=self.boundingBoxHeight+G_VisibleSizeWidth
    --             end
    --         end
    --     end
    -- end

    if self.mapDirection==0 then
        -- x
        self.layerWidth=self.layerWidth+self.sceneSp:getContentSize().width*scaleSize --G_VisibleSizeWidth
        self.boundingBoxWidth=self.boundingBoxWidth+self.sceneSp:getContentSize().width*scaleSize --G_VisibleSizeWidth
    else
        -- y
        self.layerHeight=self.layerHeight+G_VisibleSizeWidth
        self.boundingBoxHeight=self.boundingBoxHeight+G_VisibleSizeWidth
    end
    
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local worldSpBatchNode = nil
    if G_isPressedPkg()==false then
        -- 静态图片叠加
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/worldMap.plist")
        worldSpBatchNode = CCSpriteBatchNode:create("boatImage/worldMap/worldMap.pvr.ccz")
        self.clayer:addChild(worldSpBatchNode,1)
    else
        -- 静态图片叠加
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldMap.plist")
        worldSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/worldMap.png")
        self.clayer:addChild(worldSpBatchNode,1)
    end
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
    for k=1,17*11 do
        local rand = math.random(1,14) 
        -- 随机第一帧
        local tmpSp = CCSprite:createWithSpriteFrameName("worldMap_"..rand..".png")
        tmpSp:setOpacity(100)
        tmpSp:setAnchorPoint(ccp(0,0))
        local x = (k%17-1)*spSize.width
        local y = math.floor(k/18)*spSize.height
        tmpSp:setPosition(ccp(x,y))
        worldSpBatchNode:addChild(tmpSp)
        -- self.seaSpBuff[k]=tmpSp
        -- self.seaSpCount = self.seaSpCount + 1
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
    
    
    
    if self.mapDirection==0 then
        self.clayer:setContentSize(CCSizeMake(self.layerWidth,G_VisibleSizeHeight))         
    else
        self.clayer:setContentSize(CCSizeMake(G_VisibleSizeWidth,self.layerHeight))            
    end
    
    self.clayer:setPosition(self.startPos)
	self.bgLayer:addChild(self.clayer,3)
    
    self.clayer:setTouchEnabled(true)
    --self.sceneSp:setScale(self.minScale)
	--self.sceneSp2:setScale(self.minScale)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end

    --self.clayer:registerScriptTouchHandler(tmpHandler,false,-1,false)
	self.clayer:registerScriptTouchHandler(tmpHandler,false,-52,true)
	self.clayer:setTouchPriority(-(self.layerNum-1)*20-1)

    -- 底部背景框
    local bottomSpriteBg = CCSprite:create("boatImage/story/chapter/storyNew_ui_bottom.png")
    bottomSpriteBg:setAnchorPoint(ccp(0.5,0))
    -- bottomSpriteBg:setScaleY(1.2)
    bottomSpriteBg:setPosition(ccp(G_VisibleSizeWidth/2,0))
    self.bgLayer:addChild(bottomSpriteBg,8)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/elite_story_image.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- 上部标题条
    local bgSp1 = CCSprite:createWithSpriteFrameName("eliteNew_image_up.png")
    bgSp1:setAnchorPoint(ccp(0.5,1))
    bgSp1:setPosition(ccp(self.bgLayer:getContentSize().width+bgSp1:getContentSize().width/2,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSp1,8)
    local xMove = self.bgLayer:getContentSize().width/2+bgSp1:getContentSize().width/2-50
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
    local bgSpRight = CCSprite:createWithSpriteFrameName("eliteNew_image_right.png")
    bgSpRight:setAnchorPoint(ccp(1,1))
    bgSpRight:setPosition(ccp(self.bgLayer:getContentSize().width,self.bgLayer:getContentSize().height))
    self.bgLayer:addChild(bgSpRight,9)
    -- 章节标题
    local chapterName = checkPointVoApi:getCfgBySid(self.sid).description
    local nameSize=G_getLS(30,20)
    local hAlignment,vAlignment = nil,nil
    local nameLbl = GetTTFLabelWrap(getlocal(chapterName),nameSize,CCSizeMake(275,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    nameLbl:setAnchorPoint(ccp(0.5,0.5))
    nameLbl:setPosition(ccp(187, 49))
    bgSp1:addChild(nameLbl,1)
    nameLbl:setColor(G_mainTitleColor)

    -- 添加黑色迷雾效果
    local blackFogSp = CCSprite:createWithSpriteFrameName("story_scene_black1.png")
    blackFogSp:setOpacity(200)
    blackFogSp:setScaleX(G_VisibleSizeWidth/blackFogSp:getContentSize().width)
    blackFogSp:setScaleY(G_VisibleSizeHeight/blackFogSp:getContentSize().height)
    blackFogSp:setAnchorPoint(ccp(0.5,0.5))
    blackFogSp:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight/2))
    self.bgLayer:addChild(blackFogSp,6)

    -- 添加关闭按钮
    local btnPic1, btnPic2 = G_getCloseBtnPicName("closeBtn.png","closeBtn_Down.png")
    local function closeFunc()
        PlayEffect(audioCfg.mouseClick)
        self:closeDialog()
        
    end
    local closeBtnItem = GetButtonItem(btnPic1,btnPic2,btnPic2,closeFunc,nil,nil,nil);
    closeBtnItem:setPosition(0, 0)
    -- closeBtnItem:setIsSallow(false)
    closeBtnItem:setAnchorPoint(CCPointMake(0.5,0.5))
    -- closeBtnItem:setScaleX(0.81)
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    closeBtn:setPosition(ccp(G_getW(bgSpRight)-43, G_getH(bgSpRight)-33))
    bgSpRight:addChild(closeBtn,9)

    -- 能量字符串 20/20
    local energyStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax
    self.energyLbl = GetTTFLabel(energyStr,G_textSize)
    self.energyLbl:setAnchorPoint(ccp(1,0))
    self.energyLbl:setColor(G_ColorYellow)
    self.energyLbl:setPosition(ccp(self.bgLayer:getContentSize().width-20, 14+5))
    -- isShow6
    self.energyLbl:setVisible(self.isShow)
    self.bgLayer:addChild(self.energyLbl,9)
    -- 添加能量显图标
    local energyIconSp = CCSprite:createWithSpriteFrameName("energyIcon.png")
    energyIconSp:setAnchorPoint(ccp(1,0))
    energyIconSp:setScale(1.1)
    energyIconSp:setTag(10101)
    -- isShow7
    energyIconSp:setVisible(self.isShow)
    energyIconSp:setPosition(ccp(self.energyLbl:getPositionX()-self.energyLbl:getContentSize().width-5,14));
    self.bgLayer:addChild(energyIconSp,9)
    -- 当前章节所获星星数
    local chapterStarNum = checkPointVoApi:getCheckPointVoBySid(self.sid).starNum
    self.starNumLbl = GetTTFLabel(tostring(chapterStarNum),G_textSize)
    self.starNumLbl:setAnchorPoint(ccp(1,0))
    self.starNumLbl:setColor(G_ColorYellow)
    -- isShow8
    self.starNumLbl:setVisible(self.isShow)
    self.starNumLbl:setPosition(ccp(energyIconSp:getPositionX()-energyIconSp:getContentSize().width-15,14+5))
    self.bgLayer:addChild(self.starNumLbl,9)
    -- 星星图标
    local starSp = CCSprite:createWithSpriteFrameName("StarIcon.png")
    starSp:setScale(0.9)
    starSp:setAnchorPoint(ccp(1,0))
    starSp:setTag(10102)
    -- isShow9
    starSp:setVisible(self.isShow)
    starSp:setPosition(ccp(self.starNumLbl:getPositionX()-self.starNumLbl:getContentSize().width-5,14))
    self.bgLayer:addChild(starSp,9)
    
    -- 初始化小关卡
    self:initCheckPoint()
    -- 申请关卡数据
    self:getDataByType()
    --添加云朵
    for num=1,self.cloudNumMax do
        self:addCloud()
    end
    -- 开始刷新云
    self.refreshCloudFlag = true
    -- 隐藏章节layer
    self:hideParentLayer()

    local function energyMaxChanged(event,data)
        self:refreshEnergyLb()
    end
    self.energyChangedListener = energyMaxChanged
    eventDispatcher:addEventListener("playerEnergyMax.changed",energyMaxChanged)

    self:setDisplay(true)
	return self.bgLayer
end

function storyMapDialog:addCloud(minPosX)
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
    -- local rndDis=((self.layerWidth/10)>cloudSp:getContentSize().width*scale/2 and self.layerWidth/10 or cloudSp:getContentSize().width*scale/2)
    -- local posX = rand(minPosX+cloudSp:getContentSize().width*scale/2,self.layerWidth+(minPosX==0 and 0 or rndDis+cloudSp:getContentSize().width*scale/2))
    local posX = rand(minPosX+cloudSp:getContentSize().width*scale/2,self.layerWidth+G_VisibleSizeWidth)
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

-- 实现地图可拖动
function storyMapDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 or newGuidMgr:isNewGuiding()==true then
             return 0
        end
        self.isMoved=false
        self.startDeaccleary=false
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
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true then
            do
                return
            end
        end
        self.isMoved=true
        if self.multTouch==true then --双点触摸

        else --单点触摸
            local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            local moveDisPos=ccpSub(curPos,self.firstOldPos)
            local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
            self.mapMoveDisPos=moveDisPos
            if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<20 then
                self.isMoved=false
                do
                    return
                end
            end
            --self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)
            if self.mapDirection==0 then
                self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,0)
            else
                self.autoMoveAddPos= ccp(0,(curPos.y-self.firstOldPos.y)*3)
            end
             
            local tmpPos
            if self.mapDirection==0 then
                tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(moveDisPos.x,0))
            else
                tmpPos=ccpAdd(ccp(self.clayer:getPosition()),ccp(0,moveDisPos.y))
            end
            self.clayer:setPosition(tmpPos)
            self:checkBound()
            self.firstOldPos=curPos
            self.isMoving=true
        end
    elseif fn=="ended" then
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true then
             do
                return
             end
        end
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
       if  self.isMoving==true then
            self.isMoving=false
            self.startDeaccleary=true

            -- local tmpToPos=ccpAdd(ccp(self.clayer:getPosition()),self.autoMoveAddPos)
            -- tmpToPos=self:checkBound(tmpToPos)

            -- local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            -- local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            -- self.clayer:runAction(cceaseOut)
       end
       -- self:checkBound()
    else
        self.touchArr=nil
        self.touchArr={}
    end
end



-- 添加焦点动画，显示在小关卡上面
function storyMapDialog:addFlicker(parentBg,pos)
    if parentBg then
        local targetSp = CCSprite:createWithSpriteFrameName("target_1.png")
        targetSp:setAnchorPoint(ccp(0.5,0.5))
        --targetSp:setPosition(getCenterPoint(parentBg))
        -- targetSp:setPosition(pos)
        targetSp:setPosition(ccp(pos.x+10,pos.y+5))
        self.targetSp = targetSp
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

-- 聚焦
function storyMapDialog:focusOn()
    -- 当前进行到的小关卡坐标配置的索引
    local checkPointIdx
    -- 已通过的章节，视野聚焦的到最后一个小关卡
    if checkPointVoApi:getUnlockNum()>tonumber(self.sid) or tonumber(checkPointVoApi:getUnlockChapterNum())>(tonumber(checkPointVoApi:getMaxNum())*tonumber(checkPointVoApi:getChapterNum())) then
        -- 不聚焦
        do return end
        checkPointIdx = tonumber(checkPointVoApi:getChapterNum()) + 100000
    else
        checkPointIdx = tonumber(checkPointVoApi:getCfgBySid(checkPointVoApi:getUnlockChapterSid()).index) + 1 + 100000
    end
    local x,y
    if self.mapDirection==0 then
        -- 当前进行到得小关卡的x坐标
        local checkPointPosX = checkPointVoApi:getCfgBySid(tostring(checkPointIdx)).x
        -- x 横向滑动
        x=G_VisibleSize.width/2 - checkPointPosX
        y=G_VisibleSize.height/2 - G_VisibleSizeHeight/2
    else
        --当前进行到得小关卡的y坐标
        local checkPointPosY = checkPointVoApi:getCfgBySid(tostring(checkPointIdx)).y
        -- y 竖向滑动
        x=G_VisibleSize.width/2 - G_VisibleSizeWidth/2
        y=G_VisibleSize.height/2 - checkPointPosY
    end
    if self and self.clayer then
        self.clayer:setPosition(ccp(x,y))
        self:checkBound()
    end
end

-- 聚焦到指定关卡
function storyMapDialog:focusOnPoint(sid, getPos)
    local checkPointIdx = tonumber(checkPointVoApi:getCfgBySid(sid).index) + 1 + 100000
    local x,y
    if self.mapDirection==0 then
        -- 当前进行到得小关卡的x坐标
        local checkPointPosX = checkPointVoApi:getCfgBySid(tostring(checkPointIdx)).x
        -- x 横向滑动
        x=G_VisibleSize.width/2 - checkPointPosX
        y=G_VisibleSize.height/2 - G_VisibleSizeHeight/2
    else
        --当前进行到得小关卡的y坐标
        local checkPointPosY = checkPointVoApi:getCfgBySid(tostring(checkPointIdx)).y
        -- y 竖向滑动
        x=G_VisibleSize.width/2 - G_VisibleSizeWidth/2
        y=G_VisibleSize.height/2 - checkPointPosY
    end
    if self and self.clayer and getPos==nil then
        self.clayer:setPosition(ccp(x,y))
        self:checkBound()
    end
    if getPos then
        return x,y
    end
end

-- 检查滑动边缘，防止地图出界
function storyMapDialog:checkBound(pos)
		local tmpPos
		if pos==nil then
		   	tmpPos= ccp(self.clayer:getPosition())
		else
		   	tmpPos=pos
		end

        if self.mapDirection==0 then
            if tmpPos.x>0 then
                tmpPos.x=0
            elseif tmpPos.x<(G_VisibleSize.width-(self.boundingBoxWidth)) then
                tmpPos.x=G_VisibleSize.width-(self.boundingBoxWidth)
            end
        else
    		if tmpPos.y>0 then
    		    tmpPos.y=0
    		elseif tmpPos.y<(G_VisibleSize.height-(self.boundingBoxHeight)) then
    		   	tmpPos.y=G_VisibleSize.height-(self.boundingBoxHeight)
    		end
     	end
            --[[	
		if tmpPos.y>=self.startPos.y then
		    tmpPos.y=self.startPos.y
		elseif tmpPos.y<(G_VisibleSize.height-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
		    tmpPos.y=G_VisibleSize.height-self.sceneSp:boundingBox().size.height+self.topPos.y
		end
        ]]
		if pos==nil then
		   	self.clayer:setPosition(tmpPos)
		else
		   	return tmpPos
		end
end

function storyMapDialog:updateHeader()
    -- local isShowTech=checkPointVoApi:isShowTech(self.sid)
    local cRewardCfg=checkPointVoApi:getCRewardCfgBySid(self.sid)
    -- if cRewardCfg and SizeOfTable(cRewardCfg)>0 and ((isShowTech==true and checkPointVoApi:getTechFlag()~=-1) or newGuidMgr:isNewGuiding()==true) then
    if cRewardCfg and SizeOfTable(cRewardCfg)>0 and (checkPointVoApi:getTechFlag()~=-1 or newGuidMgr:isNewGuiding()==true) then
        local techData=checkPointVoApi:getTechData()
        local tech={0,0,0}
        local ssid="s"..self.sid
        if techData and techData[ssid] then
            tech=techData[ssid]
        end
        local checkPointVo=checkPointVoApi:getCheckPointVoBySid(self.sid)
        local starNum
        if checkPointVo and checkPointVo.starNum then
            starNum=checkPointVo.starNum
        else
            starNum=0
        end
        if self.rewardBg==nil then
            local capInSet = CCRect(20, 20, 10, 10)
            local function cellClick(hd,fn,idx)
            end
            self.rewardBg=LuaCCScale9Sprite:createWithSpriteFrameName("mainUiTop.png",capInSet,cellClick)
            self.rewardBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width-70,150))
            self.rewardBg:setOpacity(0)

            self.rewardBg:setAnchorPoint(ccp(0,0))
            self.bgLayer:addChild(self.rewardBg,9)

            local content=cRewardCfg.content
            for k,v in pairs(content) do
                local needStar=v.star
                local reward=v.reward
                local rewardTab=FormatItem(reward)
                local item=rewardTab[1]
                local isReward=tech[k]

                local posX=50+(k-1)*75
                local size=60
                local function rewardHandler()
                    local techData1=checkPointVoApi:getTechData()
                    local tech1={0,0,0}
                    local ssid1="s"..self.sid
                    if techData1 and techData1[ssid1] then
                        tech1=techData1[ssid1]
                    end
                    local isReward1=tech1[k]

                    local checkPointVo1=checkPointVoApi:getCheckPointVoBySid(self.sid)
                    local starNum1
                    if checkPointVo1 and checkPointVo1.starNum then
                        starNum1=checkPointVo1.starNum
                    else
                        starNum1=0
                    end
                    if isReward1==0 and starNum1>=needStar then
                        local sid=cRewardCfg.sid
                        local category=k
                        local function challengeGetrewardCallback(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true then
                                if sData and sData.data then
                                    checkPointVoApi:setReward(self.sid,k)

                                    G_addPlayerAward(item.type,item.key,item.id,tonumber(item.num),nil,true)
                                    if item.type=="c" then
                                        if base.storyOptimizeSwitch == 1 then
                                            local function afterFun()
                                                self:closeDialog()
                                            end
                                            checkPointVoApi:showGetReward(nil,nil,self.layerNum+1,afterFun,item)
                                        else
                                            local techStr=getlocal(item.name,{item.num})
                                            local rewardStr=getlocal("challenge_tech_reward_tip",{sid,needStar,techStr})
                                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr,30)
                                        end
                                    else
                                        -- G_showRewardTip({item})
                                        local awardStr=item.name.."*"..item.num
                                        local rewardStr=getlocal("challenge_tech_common_reward_tip",{sid,needStar,awardStr})
                                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),rewardStr,30)
                                    end

                                    self:refresh()
                                    self:updateTech()
                                    -- storyScene:updateHeadTech()
                                    -- 引导下一步
                                    if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==43)then
                                        otherGuideMgr:toNextStep()
                                    end
                                    if newGuidMgr.toNextAfterGetchallengeReward then
                                        newGuidMgr:toNextAfterGetchallengeReward()
                                    end
                                end
                            end
                        end
                        socketHelper:challengeGetreward(sid,category,challengeGetrewardCallback)
                        return false
                    else
                        if newGuidMgr.toNextAfterGetchallengeReward then
                            local booFlag = newGuidMgr:toNextAfterGetchallengeReward()
                            if booFlag == true then
                                return false
                            end
                        end
                        -- 引导下一步 测试
                        if(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==43)then
                            otherGuideMgr:toNextStep()
                        end
                        return true
                    end
                end
                local icon,iconScale=G_getItemIcon(item,size,true,self.layerNum+1,rewardHandler)
                icon:setPosition(ccp(posX,self.rewardBg:getContentSize().height*0.3+26))
                icon:setTouchPriority(-(self.layerNum-1)*20-4)
                self.rewardBg:addChild(icon,1)

                if item.type~="c" then
                    local numLb=GetTTFLabel("x"..item.num,25)
                    numLb:setAnchorPoint(ccp(1,0))
                    numLb:setPosition(ccp(icon:getContentSize().width-5,5))
                    icon:addChild(numLb,1)
                    numLb:setScale(1/iconScale)
                end

                local num=needStar
                local starLb=GetTTFLabel(num,20)
                starLb:setAnchorPoint(ccp(0.5,0.5))
                starLb:setPosition(ccp(posX-15,26))
                self.rewardBg:addChild(starLb,1)
                if starNum<num then
                    starLb:setColor(G_ColorRed)
                end

                local star=CCSprite:createWithSpriteFrameName("StarIcon.png")
                star:setAnchorPoint(ccp(0.5,0.5))
                star:setPosition(ccp(posX+17,26))
                self.rewardBg:addChild(star,1)
                star:setScale(0.7)

                local function tmpFunc()
                end
                local maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
                maskSp:setOpacity(255)
                local spSize=CCSizeMake(icon:getContentSize().width,icon:getContentSize().height)
                maskSp:setContentSize(spSize)
                maskSp:setPosition(getCenterPoint(icon))
                maskSp:setTag(11)
                icon:addChild(maskSp,2)
                
                local textSize=28
                if G_getCurChoseLanguage()=="ru" then
                    textSize=20
                end
                local receivedLbl = GetTTFLabelWrap(getlocal("activity_hadReward"),textSize,CCSizeMake(icon:getContentSize().width,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                receivedLbl:setColor(G_ColorGreen2)
                receivedLbl:setPosition(getCenterPoint(icon))
                icon:addChild(receivedLbl,3)
                if isReward==1 then
                    maskSp:setVisible(true)
                    receivedLbl:setVisible(true)
                else
                    maskSp:setVisible(false)
                    receivedLbl:setVisible(false)
                end

                local flicker
                if starNum>=needStar and isReward==0 then
                    flicker=G_addRectFlicker(icon,0.9/iconScale,0.9/iconScale)
                end
                table.insert(self.iconTab,{icon=icon,iconScale=iconScale,flicker=flicker,starLb=starLb})
            end
        end

        -- local cRewardCfg=checkPointVoApi:getCRewardCfgBySid(self.sid)
        local content=cRewardCfg.content
        if self.iconTab and SizeOfTable(self.iconTab)>0 then
            for k,v in pairs(self.iconTab) do
                if v.icon and v.iconScale then
                    local isReward=tech[k]
                    local icon=tolua.cast(v.icon,"LuaCCSprite")
                    local maskSp=tolua.cast(icon:getChildByTag(11),"LuaCCScale9Sprite")
                    if isReward==1 then
                        maskSp:setVisible(true)
                    else
                        maskSp:setVisible(false)
                    end
                    local iconScale=v.iconScale

                    if content and content[k] then
                        local rCfg=content[k]
                        if rCfg and starNum>=rCfg.star and isReward==0 then
                            if v.flicker==nil then
                                self.iconTab[k].flicker=G_addRectFlicker(icon,0.9/iconScale,0.9/iconScale)
                            end
                        else
                            if v.flicker then
                                G_removeFlicker(icon)
                                self.iconTab[k].flicker=nil
                            end
                        end
                        if v.starLb then
                            local lb=tolua.cast(v.starLb,"CCLabelTTF")
                            if lb then
                                if rCfg and starNum<rCfg.star then
                                    lb:setColor(G_ColorRed)
                                else
                                    lb:setColor(G_ColorWhite)
                                end
                            end
                        end
                    end

                end
            end
        end

        self.rewardBg:setPosition(ccp(0,0))
    else
        if self.rewardBg then
            self.rewardBg:setPosition(ccp(0,999999))
        end
    end
end

function storyMapDialog:fastTick()

    if self.startDeaccleary==true then --缓动减速效果
    
         self.mapMoveDisPos=ccpMult(self.mapMoveDisPos,0.95)
         
         
             local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),self.mapMoveDisPos)
             self.mapMoveDisPos.y=0 
             if tmpPos.x>0 then
                tmpPos.x=0
                self.mapMoveDisPos.x=0
             elseif tmpPos.x<(G_VisibleSize.width-(self.boundingBoxWidth)) then
                tmpPos.x=G_VisibleSize.width-(self.boundingBoxWidth)
                self.mapMoveDisPos.x=0
             end

         
         self.clayer:setPosition(ccpAdd(ccp(self.clayer:getPosition()),self.mapMoveDisPos))
         
         if  (math.abs(self.mapMoveDisPos.x)+math.abs(self.mapMoveDisPos.y))<1 then
                self.startDeaccleary=false
         end
    end

end

-- 初始化章节里面的小关卡节点
function storyMapDialog:initCheckPoint()

    -- self.pointerSp=CCSprite:createWithSpriteFrameName("ArowShape.png")
    --[[
    if newGuidMgr:isNewGuiding()==true then
        self.pointerSp:setVisible(false)
    else
        self.pointerSp:setVisible(true)
    end
    ]]
    -- self.pointerSp:setPosition(ccp(0,0))
    -- self.clayer:addChild(self.pointerSp,3)
    --self.pointerSp:setRotation(180)
    --local up=CCMoveBy:create(0.5,CCPointMake(0,50))
    --local down=CCMoveBy:create(0.5,CCPointMake(0,-50))
    -- local up=CCMoveBy:create(0.35,CCPointMake(0,50/2))
    -- local down=CCMoveBy:create(0.35,CCPointMake(0,-50/2))
    -- local seq=CCSequence:createWithTwoActions(up,down)
    -- self.pointerSp:runAction(CCRepeatForever:create(seq))
    
    local chapterCfg = checkPointVoApi:getCfgBySid(self.sid)
    if chapterCfg==nil then
        return
    end
    local isShow = self.isShow
    -- 所有小关卡的列表
    local checkPointList = Split(chapterCfg.checkPointList,",")
    --小关卡总数
    local checkPointNum = #checkPointList
    -- 小关卡索引 
    local checkPointIdx = 0
    -- 添加小关卡
    for k,v in pairs(checkPointList) do
        -- 小关卡配置
        local checkPointCfg = checkPointVoApi:getCfgBySid(v)
        -- 小关卡数据
        local checkPointData = checkPointVoApi:getUnlockChapter(self.sid,tonumber(checkPointCfg.index)+1)
        self.checkPointTab[checkPointCfg.index]={}
        if checkPointCfg and checkPointCfg.style then
            local function attackHandler(object,name,tag)
                if self.isMoved==true then
                    return
                end
                if checkPointVoApi:getUnlockChapter(self.sid,tonumber(checkPointCfg.index)+1).isUnlock then
                    -- if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    end
                    local needSelectTank = true
                    if newGuidMgr:isNewGuiding()==true then
                        if newGuidMgr:checkIfNeedAllFight(tag) == true then
                            needSelectTank = false
                        elseif newGuidMgr.checkIfNeedSelectTank then
                            needSelectTank = newGuidMgr:checkIfNeedSelectTank(tag)
                        end
                    end
                    
                    if needSelectTank == true then
                        local function showTankStoryDialog()
                            require "luascript/script/game/scene/gamedialog/warDialog/tankStoryDialog"
                            local td=tankStoryDialog:new(tag)

                            local tbArr={getlocal("fleetCard"),getlocal("dispatchCard"),getlocal("repair")}
                            local dialog=td:init("panelBg.png",true,CCSizeMake(600,900),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tbArr,nil,nil,getlocal("goFighting"),true,7)
                            sceneGame:addChild(dialog,7)
                            newGuidMgr:toNextAfterSelectTanks()
                        end
                        if base.storyGuidSwitch == 1 then
                            -- 小关卡数据
                            local checkPointData = checkPointVoApi:getUnlockChapter(self.sid,tonumber(checkPointCfg.index)+1)
                            local starNumber=checkPointData.starNum or 0

                            local slotId
                            if starNumber == 0 then--玩家首次点击关卡时触发
                                if checkPointCfg and checkPointCfg.slottype and checkPointCfg.slotId then
                                    if type(checkPointCfg.slottype) == "number" and checkPointCfg.slottype == 1 then
                                        slotId = checkPointCfg.slotId
                                    elseif type(checkPointCfg.slottype) == "table" then
                                        for k,v in pairs(checkPointCfg.slottype) do
                                            if v and v == 1 then
                                                slotId = checkPointCfg.slotId[k]
                                                break
                                            end 
                                        end
                                    end
                                end
                            end

                            if slotId and slotId > 0 then--玩家首次点击关卡时触发
                                local dataKey="storyGuide@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                                local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
                                local lastGuidSid = 0
                                if(localData~=nil and localData~="")then
                                    lastGuidSid=tonumber(localData)
                                end
                                if lastGuidSid ~= tag then
                                    require "luascript/script/game/newguid/challengeGuideMgr"
                                    challengeGuideMgr:setCurStep(slotId,showTankStoryDialog,self.layerNum+1)
                                    CCUserDefault:sharedUserDefault():setStringForKey(dataKey,tag)
                                    CCUserDefault:sharedUserDefault():flush()
                                else
                                    showTankStoryDialog()
                                end
                            else
                                showTankStoryDialog()
                            end
                        else
                            showTankStoryDialog()
                        end
                    end
                    PlayEffect(audioCfg.mouseClick)
                    -- end
                end
            end 

            -- 小关卡索引
            checkPointIdx = checkPointIdx + 1
            self.nowSmallPoint = checkPointIdx
            -- 获得小关卡图标位置的配置对象
            local pointPosCfg = checkPointVoApi:getCfgBySid(tostring(checkPointIdx+100000))
            --小关卡坐标
            local shipPosX = 0
            local shipPosY = 0
            local shipScale = 0.6
            if pointPosCfg then
                shipPosX = pointPosCfg.x
                shipPosY = pointPosCfg.y
            end
            if G_isIphoneX() == true then
                shipPosY = shipPosY +150
            end
            local shipName = checkPointCfg.style
            if pointPosCfg.style~=nil and pointPosCfg.style~="" then
                shipName = pointPosCfg.style
                shipScale = 1
            end
            -- 小关卡图标
            local shipIcon=LuaCCSprite:createWithSpriteFrameName(shipName,attackHandler)
            shipIcon:setPosition(ccp(shipPosX,shipPosY))
            shipIcon:setTouchPriority(-(self.layerNum-1)*20-2)
            shipIcon:setScale(shipScale)
            shipIcon:setIsSallow(false)
            shipIcon:setTag(v)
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
            -- isShow1
            shipIcon:setVisible(isShow)
            -- shipIcon:setScale(0.6)
            self.clayer:addChild(shipIcon,2)
            self.checkPointTab[checkPointCfg.index].shipIcon = shipIcon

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
            if pointPosCfg.arow and checkPointIdx<checkPointNum then
                directPosX = pointPosCfg.arow.x
                directPosY = pointPosCfg.arow.y
                rotation = pointPosCfg.arow.rotation
                flipX = pointPosCfg.arow.flipX
                flipY = pointPosCfg.arow.flipY
                self.starSpBatchNode:addChild(directIcon,2)
                self.checkPointTab[checkPointCfg.index].directIcon = directIcon
            end
            if G_isIphoneX() == true then
                directPosY = directPosY +150
            end
            directIcon:setPosition(ccp(directPosX,directPosY))
            -- isShow2
            directIcon:setVisible(isShow)
            -- 沿x翻转方向标
            if flipX==1 then
                directIcon:setFlipX(true)
            end
            -- 沿y翻转方向标
            if flipY==1 then
                directIcon:setFlipY(true)
            end
            directIcon:setRotation(rotation)
            
            if newGuidMgr:isNewGuiding() then --新手引导
                        
            else
                -- 添加焦点动画
                local unlockSid=checkPointVoApi:getUnlockChapterSid()
                if tostring(unlockSid)==tostring(v) then
                    local xPos1,yPos1=shipIcon:getPosition()
                    self.flicker=self:addFlicker(self.clayer,ccp(xPos1,yPos1))
                    -- isShow3
                    self.flicker:setVisible(isShow)
                end
            end

            -- local style1=Split(checkPointCfg.style,".png")
            -- local style1Str=style1[1].."_1.".."png"
            -- local tankSp1=CCSprite:createWithSpriteFrameName(style1Str);
            -- self.checkPointTab[checkPointCfg.index].tankSp=tankSp1
            -- if tankSp1~=nil then
                --tankSp1:setPosition(getCenterPoint(shipIcon))
                --shipIcon:addChild(tankSp1)
                --[[
                local unlockSid=checkPointVoApi:getUnlockChapterSid()
                if tostring(unlockSid)==tostring(v) then
                    local fadeOut=CCTintTo:create(0.5,80,80,80)
                    local fadeIn=CCTintTo:create(0.5,255,255,255)
                    local seq=CCSequence:createWithTwoActions(fadeOut,fadeIn)
                    local repeatForever=CCRepeatForever:create(seq)
                    shipIcon:runAction(repeatForever)
                end
                if tostring(unlockSid)==tostring(v) then
                    local fadeOut1=CCTintTo:create(0.5,80,80,80)
                    local fadeIn1=CCTintTo:create(0.5,255,255,255)
                    local seq1=CCSequence:createWithTwoActions(fadeOut1,fadeIn1)
                    local repeatForever1=CCRepeatForever:create(seq1)
                    tankSp1:runAction(repeatForever1)
                end
                ]]
            -- end

            if not checkPointData.isUnlock then
                local lockSp=CCSprite:createWithSpriteFrameName("story_LockIcon.png")
                lockSp:setPosition(ccp(shipPosX,shipPosY+10))
                lockSp:setScaleX(0.7)
                lockSp:setScaleY(0.7)
                self.starSpBatchNode:addChild(lockSp,3)
                self.checkPointTab[checkPointCfg.index].lockSp=lockSp
                -- lockSp4
                lockSp:setVisible(isShow)
            end

            self.checkPointTab[checkPointCfg.index].starTab={}

            local starNumber=checkPointData.starNum or 0
            local chapterStarNum = checkPointVoApi:getChapterStarNum()
            for i=1,chapterStarNum do
                local cStar
                
                local yOffPos = 0
                if i<=starNumber then
                    cStar=CCSprite:createWithSpriteFrameName("story_StarIcon.png")
                else
                    cStar=CCSprite:createWithSpriteFrameName("story_starIconEmpty.png")
                end
                -- 舰队和海盗的标题位置不同
                if shipName==checkPointCfg.style then
                    yOffPos = 15
                else
                    yOffPos = 31
                end
                cStar:setPosition(ccp(shipPosX+cStar:getContentSize().width*(i-2),shipPosY-shipIcon:getContentSize().height*shipScale/2+yOffPos))
                self.starSpBatchNode:addChild(cStar,2)
                table.insert(self.checkPointTab[checkPointCfg.index].starTab,i,cStar)
                -- lockSp5
                cStar:setVisible(isShow)
            end

            -- 添加小关卡标号
            local titleStr = getlocal("check_point_title",{tostring(checkPointIdx)})
            local titleLb = GetTTFLabel(titleStr,20)
            titleLb:setColor(G_ColorYellowPro)    
            titleLb:setVisible(isShow)
            self.clayer:addChild(titleLb,4)
            self.checkPointTab[checkPointCfg.index].titleLb = titleLb
            -- 小关卡标题加背景框
            local titleBgSp = CCSprite:createWithSpriteFrameName("story_building_name.png")
            local titleScaleY = (titleLb:getContentSize().height+5) / titleBgSp:getContentSize().height
            titleBgSp:setScaleY(titleScaleY)
            local titleScaleX = (titleLb:getContentSize().width+10) / titleBgSp:getContentSize().width
            titleBgSp:setScaleX(titleScaleX)
            titleBgSp:setVisible(isShow)
            self.starSpBatchNode:addChild(titleBgSp,2)
            self.checkPointTab[checkPointCfg.index].titleBgSp = titleBgSp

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
            
            --通关奖励图标
            if base.storyOptimizeSwitch == 1 and checkPointCfg.extrareward then 
                local getReward = FormatItem(checkPointCfg.extrareward)    
                local showReward = getReward[1]        
                
                local function showRewardHander( ... )
                    if self.isMoving==true then
                        return
                    end
                    if G_checkClickEnable()==false then
                        do return end
                    end
                    local nowCheckPointData = checkPointVoApi:getUnlockChapter(self.sid,tonumber(checkPointCfg.index)+1)
                    if nowCheckPointData.starNum and nowCheckPointData.starNum < chapterStarNum then
                        --查看奖励
                        local function nilFun( ... )
                            -- body
                        end
                        smallDialog:showChapterPassReward("optimize_panel.png",CCRect(157, 123, 2, 2),getlocal("story_chapterReward"),getlocal("story_chapterReward_getTip"),getReward,{{str=getlocal("ok"),callback=nilFun}},self.layerNum+1)
                        PlayEffect(audioCfg.mouseClick)
                    end
                end
                local passReward = LuaCCSprite:createWithSpriteFrameName("story_passRewardBg.png",showRewardHander)
                passReward:setTouchPriority(-(self.layerNum-1)*20-3)
                passReward:setPosition(ccp(shipPosX,shipPosY+120))
                self.clayer:addChild(passReward,5)
                passReward:setVisible(isShow)

                self.checkPointTab[checkPointCfg.index].passReward = passReward
                
                local rewardIcon = G_getItemIcon(showReward,60)
                passReward:addChild(rewardIcon,1)
                rewardIcon:setPosition(ccp(passReward:getContentSize().width/2, passReward:getContentSize().height - 43))
                rewardIcon:setTag(1)

                local grayPass = GraySprite:createWithSpriteFrameName("story_passRewardBg.png")
                if starNumber < chapterStarNum then
                    grayPass:setVisible(false)
                else
                    grayPass:setVisible(true)
                end
                passReward:addChild(grayPass,2)
                grayPass:setPosition(getCenterPoint(passReward))
                grayPass:setTag(2)


                local getBg = CCSprite:createWithSpriteFrameName("story_passHadRewardBg.png")
                getBg:setAnchorPoint(ccp(0.5,0))
                getBg:setPosition(ccp(passReward:getContentSize().width/2,20))
                passReward:addChild(getBg,3)
                getBg:setTag(3)

                local getPassRewardLb = GetTTFLabel(getlocal("activity_vipAction_had"),20)
                getPassRewardLb:setPosition(getCenterPoint(getBg))
                getBg:addChild(getPassRewardLb)
                getPassRewardLb:setColor(ccc3(103,237,113))
            end
        end
    end
    -- 记录通过的关卡数
    -- self.unLockNum = checkPointVoApi:getUnlockChapterNum()
end

function storyMapDialog:tick()
    if self.refreshCloudFlag==true and self.cloudNum<self.cloudNumMax then
        self:addCloud(self.layerWidth)
    end
    if self.bgLayer and self.bgLayer:isVisible()==true then
        if self.playBombAction==true and self.bombSpPoint then
            -- 标记不许播放
            self.playBombAction=false
            -----------------------------------
            for k=1,5 do
                local bombSp = CCSprite:createWithSpriteFrameName("story_bomb_1.png")
                bombSp:setOpacity(0)
                bombSp:setAnchorPoint(ccp(0.5,0.5))
                local posX = self.bombSpPoint.x+(k-3)*20*(k%2)-3
                local posY = self.bombSpPoint.y+30*(k%2)-10
                bombSp:setPosition(ccp(posX,posY))
                self.clayer:addChild(bombSp,6)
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
                        if self.playStarNum>0 and self.playStarIndex then
                            if self.checkPointTab[self.playStarIndex] then
                                local starSp = self.checkPointTab[self.playStarIndex].starTab[2]
                                if starSp then
                                    self:showStarAni(self.starSpBatchNode,self.playStarNum,starSp:getContentSize().width,starSp:getPositionX(),starSp:getPositionY(),3)
                                end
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
            ----------------------------------- 
            
            
        end
    end
end

function storyMapDialog:showStarAni(parent,m_starnum,starWidth,posX,posY,zOrder)
    --[[
    local parent=CCSprite:createWithSpriteFrameName("SuccessHeader.png");
    parent:setPosition(320,480)
    sceneGame:addChild(parent,99)
    ]]
    
    -- local starheight=parent:getContentSize().height/2+30;
    if zOrder==nil then
        zOrder = 0
    end

    local star1 = CCSprite:createWithSpriteFrameName("story_gameoverstar_black.png");

    local blackScale = starWidth/star1:getContentSize().width 

    if blackScale > 0.36 then --尝试改变缩放值 [2021/06/09 by wangdongqi]
        blackScale = 0.36
    end

    star1:ignoreAnchorPointForPosition(false);
    star1:setAnchorPoint(ccp(0.5,0.5));
    star1:setPosition(ccp(posX-starWidth,posY));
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
    star3:setPosition(ccp(posX+starWidth,posY));
    star3:setScale(blackScale);
    parent:addChild(star3,zOrder);
    
    local star1_1 = CCSprite:createWithSpriteFrameName("story_gameoverstar_gray.png");

    local grayScale = starWidth/star1_1:getContentSize().width

    star1_1:ignoreAnchorPointForPosition(false);
    star1_1:setAnchorPoint(ccp(0.5,0.5));
    star1_1:setPosition(ccp(posX-starWidth,posY));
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
    star3_1:setPosition(ccp(posX+starWidth,posY));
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

function storyMapDialog:refresh()
    if self and self.bgLayer then
        local chapterCfg = checkPointVoApi:getCfgBySid(self.sid)
        if chapterCfg==nil then
            return
        end
        local isShow = self.isShow
        -- 所有小关卡的列表
        local checkPointList = Split(chapterCfg.checkPointList,",")

        -- 添加小关卡
        for k,v in pairs(checkPointList) do
            -- 小关卡配置
            local checkPointCfg = checkPointVoApi:getCfgBySid(v)
            -- 小关卡数据
            local checkPointData = checkPointVoApi:getUnlockChapter(self.sid,tonumber(checkPointCfg.index)+1)
            -- 刷新焦点动画
            local unlockSid=checkPointVoApi:getUnlockChapterSid()
            local shipIcon = self.checkPointTab[checkPointCfg.index].shipIcon
            local directIcon = self.checkPointTab[checkPointCfg.index].directIcon

            local xPos1,yPos1 = CCPointMake(-999,-999),CCPointMake(-999,-999)
            if shipIcon then
                -- isShow1
                shipIcon:setVisible(isShow)
                xPos1,yPos1 = shipIcon:getPosition()
            end
            if directIcon then
                -- isShow2
                directIcon:setVisible(isShow)
            end
            -- 当前章节未通过，刷新焦点动画
            if checkPointVoApi:getUnlockNum()==tonumber(self.sid) then
                if tostring(unlockSid)==tostring(v) then
                    if self.flicker then
                        self.flicker:removeFromParentAndCleanup(true)
                        self.flicker = nil
                        self.flicker = self:addFlicker(self.clayer,ccp(xPos1,yPos1))
                        -- isShow3
                        self.flicker:setVisible(isShow)
                    end
                end
            else
                -- 如果当前章节是已通过章节，则不显示焦点动画
                if self.flicker then
                    self.flicker:removeFromParentAndCleanup(true)
                    self.flicker = nil
                end
            end

            -- 刷新所有锁头
            if self.checkPointTab[checkPointCfg.index].lockSp then
                if checkPointData.isUnlock then
                    -- isShow4
                    self.checkPointTab[checkPointCfg.index].lockSp:setVisible(false)
                else
                    self.checkPointTab[checkPointCfg.index].lockSp:setVisible(isShow)
                end
            end

            -- 当前已经解锁的小关卡数
            local unLockCheckNum = tonumber(checkPointVoApi:getUnlockChapterNum())-1
            -- 每章节包含的小关卡数
            local checkNumPerChapter = tonumber(checkPointVoApi:getChapterNum())
            -- 获得刚刚通过的小关卡index
            local unLockIndex = unLockCheckNum>checkNumPerChapter and (unLockCheckNum%checkNumPerChapter==0 and 16 or unLockCheckNum%checkNumPerChapter) or unLockCheckNum
            -- print("++++++",unLockIndex,tonumber(checkPointCfg.index+1),self.unLockNum,checkPointVoApi:getUnlockChapterNum())
            -- 如果刚通过此关卡，则播放爆炸动画
            if unLockIndex==tonumber(checkPointCfg.index+1) then
                if self.unLockNum~=0 and self.unLockNum~=checkPointVoApi:getUnlockChapterNum() then
                    self.bombSpPoint = CCPointMake(xPos1,yPos1)
                    self.playBombAction = true
                end
            end

            --刷新所有星星
            if checkPointData.isUnlock and self.checkPointTab[checkPointCfg.index].starTab then
                -- 当前刚通过的关卡播放动画刷新星星
                if unLockIndex==tonumber(checkPointCfg.index+1) and self.playBombAction==true then
                    self.playStarNum = checkPointData.starNum
                    self.playStarIndex = checkPointCfg.index
                    -- print("playStarNum="..self.playStarNum.."  playStarIndex"..self.playStarIndex)
                else
                    for i=1,checkPointVoApi:getChapterStarNum() do
                        if self.checkPointTab[checkPointCfg.index].starTab[i] then
                            local starNumber=checkPointData.starNum or 0
                            if i<=starNumber then
                                local starSpSize = CCSprite:createWithSpriteFrameName("story_starIconEmpty.png")
                                starSpSize = starSpSize:getContentSize()

                                local starGraySp = CCSprite:createWithSpriteFrameName("story_gameoverstar_black.png")
                                starGraySp:setPosition(ccp(self.checkPointTab[checkPointCfg.index].starTab[i]:getPositionX(),self.checkPointTab[checkPointCfg.index].starTab[i]:getPositionY()))
                                starGraySp:setScale(starSpSize.width/starGraySp:getContentSize().width)
                                self.starSpBatchNode:addChild(starGraySp,3)

                                local starSp = CCSprite:createWithSpriteFrameName("story_gameoverstar_gray.png")
                                starSp:setPosition(ccp(starGraySp:getContentSize().width/2,starGraySp:getContentSize().height/2))
                                -- starSp:setScale(starSpSize.width/starSp:getContentSize().width)
                                starGraySp:addChild(starSp,1)
                                self.checkPointTab[checkPointCfg.index].starTab[i]:removeFromParentAndCleanup(true)
                                self.checkPointTab[checkPointCfg.index].starTab[i] = starGraySp
                            else
                                local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName("story_starIconEmpty.png")
                                if frame then
                                    self.checkPointTab[checkPointCfg.index].starTab[i]:setDisplayFrame(frame)
                                end
                            end
                        end
                        -- isShow5
                        self.checkPointTab[checkPointCfg.index].starTab[i]:setVisible(isShow)
                    end
                end
            end

            --刷新小关卡标题
            if self.checkPointTab[checkPointCfg.index].titleLb then
                self.checkPointTab[checkPointCfg.index].titleLb:setVisible(isShow)
            end
            --刷新小关卡标题背景图片
            if self.checkPointTab[checkPointCfg.index].titleBgSp then
                self.checkPointTab[checkPointCfg.index].titleBgSp:setVisible(isShow)
            end

            -- 刷新所有通关奖励
            if self.checkPointTab[checkPointCfg.index].passReward then
                local passReward = self.checkPointTab[checkPointCfg.index].passReward
                -- local rewardIcon = tolua.cast(passReward:getChildByTag(1),"CCSprite")
                local grayPass = tolua.cast(passReward:getChildByTag(2),"CCSprite")
                local getBg = tolua.cast(passReward:getChildByTag(3),"CCSprite")
                if checkPointData.starNum and checkPointData.starNum < checkPointVoApi:getChapterStarNum() then
                    grayPass:setVisible(false)
                    getBg:setVisible(false)
                else
                    grayPass:setVisible(true)
                    getBg:setVisible(true)
                end
                passReward:setVisible(isShow)
            end
        end
        self:refreshEnergyLb(isShow)
        -- 刷新星星数的label
        if self.starNumLbl then
            local chapterStarNum = checkPointVoApi:getCheckPointVoBySid(self.sid).starNum
            self.starNumLbl:setString(tostring(chapterStarNum))
            -- isShow
            self.starNumLbl:setVisible(isShow)
        end
        -- 刷新能量与星星图标的位置
        if self.bgLayer then
            local energyIconSp = tolua.cast(self.bgLayer:getChildByTag(10101),"CCSprite")
            if energyIconSp and self.energyLbl then
                energyIconSp:setPosition(ccp(self.energyLbl:getPositionX()-self.energyLbl:getContentSize().width-5,14))
                -- isShow
                energyIconSp:setVisible(isShow)
            end
            local starSp = tolua.cast(self.bgLayer:getChildByTag(10102),"CCSprite")
            if starSp and self.starNumLbl then
                starSp:setPosition(ccp(self.starNumLbl:getPositionX()-self.starNumLbl:getContentSize().width-5,14))
                -- isShow
                starSp:setVisible(isShow)
            end
        end

        -- 记录关卡数
        self.unLockNum = checkPointVoApi:getUnlockChapterNum()
        self:focusOn()
        self:updateHeader()
    end
end

function storyMapDialog:refreshEnergyLb(isShow)
    -- 刷新剩余能量的label
    if self and self.energyLbl then
        local energyStr = playerVoApi:getEnergy().."/"..G_playerEnergyMax
        self.energyLbl:setString(energyStr)
        -- isShow
        self.energyLbl:setVisible(isShow)
    end
end

function storyMapDialog:updateTech()
    if self.parent then
        self.parent:updateTech()
    end
end

function storyMapDialog:getDataByType()
    -- if newGuidMgr:isNewGuiding() then
    --     self.isShow=true
    --     self:refresh()
    --     do return end
    -- end
    local checkPointVo=checkPointVoApi:getCheckPointVoBySid(self.sid)
    if checkPointVo.chapterTab==nil or SizeOfTable(checkPointVo.chapterTab)==0 or (checkPointVo.sid==1 and checkPointVo.chapterTab[1].starNum==0) then
        local function showStoryScene(fn,data)
            if base:checkServerData(data)==true then
                if self and self.bgLayer then
                    self:initShow()
                    self:showGuidePanel()
                end
            end
        end
        local maxsid=self.sid*16
        local minsid=maxsid-15
        if self.sid==nil or self.sid==0 then
            maxsid=16
            minsid=1
        end
        socketHelper:challengelist(minsid,maxsid,showStoryScene)
    else
        self:initShow()
    end
end

function storyMapDialog:initShow()
    self.isShow=true
    self:refresh()

    if self.isShowEff==true then
        self.isShowEff=false
        newGuidMgr:toNextStep()
        newGuidMgr:setHide2()
        local curPos=G_getP(self.clayer)
        local tx,ty=self:focusOnPoint("10016", true)

        local function handerStopFunc()
            newGuidMgr:setShow()
        end
        -- local moveDelay = CCDelayTime:create(0.05)
        local moveToRight = CCMoveTo:create(3.2,ccp(tx+200,ty))
        local moveToLeft = CCMoveTo:create(1,curPos)
        local callFunc = CCCallFunc:create(handerStopFunc)
        local acArr = CCArray:create()
        acArr:addObject(moveToRight)
        acArr:addObject(moveToLeft)
        acArr:addObject(callFunc)
        local seq = CCSequence:create(acArr)
        self.clayer:runAction(seq)

        local planeSp=G_addSp(self.clayer, ccp(300, G_SH*0.6), "hcgc_guid_plane.png", {anchorCcp=ccp(0,0.5), childNum=100})
        local pw=G_getW(planeSp)*0.5
        local ph=G_getH(planeSp)*0.5
        G_addSp(planeSp, ccp(G_getW(planeSp), -300), "hcgc_guid_plane2.png", {anchorCcp=ccp(1,0)})

        G_addOneEff(planeSp, ccp(-115.5, 149), 10, "hcgc_guide_yan", {delay = 0.08, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        G_addOneEff(planeSp, ccp(-6.5, 98), 10, "hcgc_guide_yan", {delay = 0.08, blendInfo={GL_SRC_ALPHA, GL_ONE}})
        G_addOneEff(planeSp, ccp(-143.5, 37), 10, "hcgc_guide_yan", {delay = 0.08, blendInfo={GL_SRC_ALPHA, GL_ONE}})

        E_moveTo(planeSp, ccp(500-tx, G_SH*0.6), 3)        
    end

    -- local function showFun()
    --     local isx=checkPointCfg[self.hcgcShowIdx].index
    --     local sp=self.checkPointTab[isx].shipIcon
    --     if sp then
    --         sp:setVisible(true)
    --     end
    --     if self.hcgcShowIdx==16 then
    --         self.isShow=true
    --         self:refresh()
    --     else
    --         self.hcgcShowIdx=self.hcgcShowIdx+1
    --         E_dealyFun(sp, 0.5, showFun)
    --     end
    -- end

    -- self.hcgcShowIdx=1
    -- local isx=checkPointCfg[self.hcgcShowIdx].index
    -- local sp=self.checkPointTab[isx].shipIcon
    -- E_dealyFun(sp, 0.5, showFun)
end

function storyMapDialog:closeDialog()
    G_removeFlicker(sceneGame)
    if newGuidMgr.checkIfEndStoryAfterCloseMap and newGuidMgr:checkIfEndStoryAfterCloseMap() == true then
        storyScene:disposeForNewGuid()
        newGuidMgr:toNextAfterDone()
    elseif(otherGuideMgr.isGuiding and otherGuideMgr.curStep and otherGuideMgr.curStep==44)then
        storyScene:disposeForNewGuid()
        -- 引导下一步
        if skillVoApi:checkCanUpgrade("s101") == 0 then--玩家技能"命中"可以升级
            otherGuideMgr:toNextStep()
        else
            otherGuideMgr:toNextStep(50)
        end
    else
        self:showParentLayer()
        self:dispose()
    end
end

function storyMapDialog:setDisplay(bool)
    if self.bgLayer then
        if bool==true then
            self.bgLayer:setVisible(true)
            if self.targetSp and tolua.cast(self.targetSp,"CCSprite") then
                self.targetSp:setOpacity(255)
            end
            -- self:hideParentLayer()

            if self.sid == 1 and (checkPointVoApi:getUnlockChapterSid()-10000) < 17 and newGuidMgr:isNewGuiding() == false then
                chapterTaskVoApi:setCurIdx("storyMapDialog")
                chapterTaskGuide:toNextStep({index=self.sid},nil,checkPointVoApi:getUnlockChapterSid()-10000,nil)
            end

            print("fjdsljffslfjfsldf", self.chapterIdx, hcgcVoApi:getCurTask1Idx())
            if self.chapterIdx and self.chapterIdx ~= 5 and self.chapterIdx ~= 7 and self.chapterIdx ~= 10 then
                self.chapterIdx = checkPointVoApi:getUnlockChapterSid()-10000
                if  hcgcVoApi:isOpen()==true and hcgcVoApi:getCurTask1Idx()==4 and self.chapterIdx==5 then

                elseif self.chapterIdx == 5 then
                    chapterTaskVoApi:stopCurStep()
                    chapterTaskVoApi:setCurIdx("otherStep")
                    chapterTaskGuide:toNextStep({index=3},nil,1,nil)
                    if self.targetSp and tolua.cast(self.targetSp,"CCSprite") then
                        self.targetSp:setOpacity(0)
                    end
                elseif self.chapterIdx == 7 then
                    chapterTaskVoApi:stopCurStep()
                    chapterTaskVoApi:setCurIdx("otherStep")
                    chapterTaskGuide:toNextStep({index=5},nil,1,nil)
                    if self.targetSp and tolua.cast(self.targetSp,"CCSprite") then
                        self.targetSp:setOpacity(0)
                    end
                elseif self.chapterIdx == 10 then
                    chapterTaskVoApi:stopCurStep()
                    chapterTaskVoApi:setCurIdx("otherStep")
                    chapterTaskGuide:toNextStep({index=6},nil,1,nil)
                    if self.targetSp and tolua.cast(self.targetSp,"CCSprite") then
                        self.targetSp:setOpacity(0)
                    end
                end
            end
            self.chapterIdx = checkPointVoApi:getUnlockChapterSid()-10000

        else
            self.bgLayer:setVisible(false)
            -- self:showParentLayer()
        end
    end
end

function storyMapDialog:hideParentLayer()
    if self.parent~=nil then
        self.parent:setHide()
    end
end

function storyMapDialog:showParentLayer()
    if self.parent~=nil then
        self.parent:setShow()
    end
end

function storyMapDialog:showGuidePanel()
    if self.sid == 1 and base.storyOptimizeSwitch == 1 and otherGuideMgr:checkGuide(43) == false and newGuidMgr:isNewGuiding() == false then
        local checkPointVo=checkPointVoApi:getCheckPointVoBySid(self.sid)
        local starNum
        if checkPointVo and checkPointVo.starNum then
            starNum=checkPointVo.starNum
        else
            starNum=0
        end

        local techData=checkPointVoApi:getTechData()
        local tech={0,0,0}
        local ssid="s"..self.sid
        if techData and techData[ssid] then
            tech=techData[ssid]
        end

        local cRewardCfg=checkPointVoApi:getCRewardCfgBySid(self.sid)
        local needStar = cRewardCfg.content[1].star

        -- if starNum >= needStar and tech[1] == 0 then
        if starNum >= needStar then 
           otherGuideMgr:showGuide(43)
        end
    end
end

function storyMapDialog:dispose()
    local state,taskCfg,step = chapterTaskVoApi:getGuideState()
    if state and state ~= "false" and chapterTaskVoApi:getCurIdx() == "otherStep" and taskCfg.index == 2 then
        chapterTaskVoApi:stopCurStep()
    end
    

    eventDispatcher:removeEventListener("playerEnergyMax.changed",self.energyChangedListener)
    self.energyChangedListener = nil

    -- 清理父节点的数据
    if self.parent~=nil then
        self.parent:clearMapDialog()
    end

    if self.clayer then
        self.clayer:stopAllActions()
    end

	self.sid=nil
    self.chapterIdx=nil
    self.parent=nil
    self.layerNum=nil
    self.clayer=nil
    self.touchArr=nil
    self.multTouch=nil
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.startPos=nil
    self.isMoving=nil
    self.autoMoveAddPos=nil
    self.touchEnable=nil
    self.isMoved=nil
    self.lastTouchDownPoint=nil
    self.checkPointTab=nil 
    self.isShow=nil
    self.rewardBg=nil
    self.iconTab=nil
    self.layerWidth=nil
    self.layerHeight=nil
    self.boundingBoxWidth=nil
    self.boundingBoxHeight=nil
    self.flicker = nil
    self.energyLbl = nil
    self.starNumLbl = nil

    self.mapDirection = nil
    self.cloudNum = nil
    self.cloudNumMax = nil
    self.refreshCloudFlag = nil
    self.unLockNum = nil 
    self.playStarNum = nil
    self.playBombAction = nil
    self.bombSpPoint = nil

    self.lastTouchDownPoint = ccp(0,0)
    self.mapMoveDisPos = ccp(0,0)
    self.startDeaccleary = false
    self.starSpBatchNode = nil -- 星星、锁头、方向标、云彩等图片优化

    -- 从刷新队列中移除
    base.allNeedRefreshDialogs[8088] = nil    

    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end

	self=nil
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/story_star_batch_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/story_star_batch_image.png")

    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/elite_story_image.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/elite_story_image.pvr.ccz")



end

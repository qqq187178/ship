portScene={
    clayer,
    sceneSp,
    touchArr={},
    multTouch=false,
    firstOldPos,
    secondOldPos,
    startPos=ccp(0,110),
    topPos=ccp(0,-38),
    minScale=0.75,
    -- minScale=1.5,
    maxScale=1.3,
    isMoving=false,
    isZooming=false,
    autoMoveAddPos,
    zoomMidPosForWorld,
    zoomMidPosForSceneSp,
    touchEnable=true,
    isMoved=false,
    tanksSpTab={},
    lastShowCloudTime=0,
    nextShowCloudTime=0,
    
    
    lastShowBirdTime=0,
    nextShowBirdTime=0,
    
    nextShowCarTime=0,
    lastTouchDownPoint=ccp(0,0),
    toHomeBuildId=nil,
    toOilBuildId=nil,
    lastTankTime=0,

    lastTouchDownPoint=ccp(0,0),
    
    mapMoveDisPos=ccp(0,0),

    startDeaccleary=false,

    floaterTable = nil,--漂浮物图标集合
    floaterTable_ac = nil,--活动漂浮物图标集合
    floater_hc = nil,--合成漂浮物图标集合

    lastShowCopterTime = 0, -- 直升机上一次飞过时间
    nextShowCopterTime = 0, -- 直升机下一次飞过时间
    copterMusicID = nil, -- 直升机音效的id，用于关闭直升机音效

    buildBatchNode = nil, -- 资源建筑的batchNode，节省重复渲染
    buildBatchNode2 = nil, -- 资源建筑的batchNode，节省重复渲染
    buildBatchNode3 = nil, -- 资源建筑的batchNode，节省重复渲染
    animBatchNode = nil, -- 资源建筑动画的batchNode，节省重复渲染
    animBatchNode2 = nil, -- 资源建筑动画的batchNode，节省重复渲染
    animBatchNode3 = nil, -- 资源建筑动画的batchNode，节省重复渲染
    nameBgBatchNode = nil, -- 建筑名称背景的batchNode,节省重复渲染
    nightBatchNode = nil, -- 夜晚效果的batchNode, 用于显示灯光
    cloudEffBatchNode = nil, -- 主基地顶层的云、海鸥、飞机等动画的batchNode
    carEffBatchNode = nil, -- 地面上跑着的小车的batchNode
    showNightFlag = false, -- 是否显示夜晚效果的标记
    nightSpriteBg = nil, -- 夜晚效果的背景精灵，用于显示夜晚或隐藏
    nightLightTb = nil, -- 存储所有灯光的table

    hideBuildLvTip=nil, 
    showBuildNameWhenMove = nil,
    showsqhxBuff=false,
    showOtherEffFlag = false, -- 是否加载过主城动画的一个标识
}
--convertToWorldSpace
--convertToNodeSpace
--ccpMidpoint
function portScene:show()

    G_ap("boatImage/pressedPkg/buildingAnimForMecha")

    --加载资源
    self.hideBuildLvTip = true
    if G_isArab() == true then
        self.showBuildNameWhenMove = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_hideBuildNameWhenMove")==2 and true or false
    else
        self.showBuildNameWhenMove = true
    end
    self.clayer=CCLayer:create()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- 夜景灯光图片
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/building_night_image.plist")
    -- 远洋中心 新增灯光
    --CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/newBuild/newLight_ocean_center.plist")
    
    local skinVersion = G_getSkinVersion()
    local homeMap
    if skinVersion == 0 then
        homeMap = "boatImage/homeMap.jpg"
    else
        homeMap = "boatImage/newUI/homeMap.jpg"
    end
    self.sceneSp=CCSprite:create(homeMap)
     --self.sceneSp=CCSprite:create("boatImage/homeMap.png")
    -- self.sceneSp:setContentSize(CCSizeMake(1536,1536))
    -- self.sceneSp:setScale(1.5)
    local realMapSp=CCSprite:create(homeMap)
    local realMapSp2=CCSprite:create("boatImage/newUI/homeMap2.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- 初始化资源建筑batchNode1
    self.buildBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/homeBuilding.png")
    self.sceneSp:addChild(self.buildBatchNode,2000)
    -- 初始化资源建筑batchNode2
    self.buildBatchNode2 = CCSpriteBatchNode:create("boatImage/pressedPkg/homeBuilding2.png")
    self.sceneSp:addChild(self.buildBatchNode2,2001)

    -- 初始化资源建筑batchNode3
    self.buildBatchNode3 = CCSpriteBatchNode:create("boatImage/pressedPkg/homeBuilding3.png")
    self.sceneSp:addChild(self.buildBatchNode3,2002)

    -- 初始化建筑动画batchNode
    self.animBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/buildingAnim.png")
    self.sceneSp:addChild(self.animBatchNode,2500)
    self.animBatchNode2 = CCSpriteBatchNode:create("boatImage/pressedPkg/buildingAnim2.png")
    self.sceneSp:addChild(self.animBatchNode2,2501)
    self.animBatchNode3 = CCSpriteBatchNode:create("boatImage/pressedPkg/buildingAnim3.png")
    self.sceneSp:addChild(self.animBatchNode3,2502)
    -- 初始化建筑名称背景的batchNode
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/build_name_bg_image.plist")
    self.nameBgBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/build_name_bg_image.png")
    self.sceneSp:addChild(self.nameBgBatchNode,4001)

    -- 主基地后加的一些动画的资源
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/mianCityOtherEff.plist")
    self.cloudEffBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/mianCityOtherEff.pvr.ccz")
    self.sceneSp:addChild(self.cloudEffBatchNode,5001)

    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/mianCityOtherEff2.plist")
    self.carEffBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/mianCityOtherEff2.pvr.ccz")
    self.sceneSp:addChild(self.carEffBatchNode,1999)
    
    -- realMapSp:setContentSize(CCSizeMake(1536,1536))
    realMapSp:setAnchorPoint(ccp(0,0))
    -- realMapSp:setScale(1.5)
    self.sceneSp:addChild(realMapSp)

    realMapSp2:setAnchorPoint(ccp(0,0))
    realMapSp2:setPosition(realMapSp:getContentSize().width,0)
    self.sceneSp:addChild(realMapSp2)

    self.sceneSp:setAnchorPoint(ccp(0,0))
    self.sceneSp:setPosition(ccp(0,0))
    self.clayer:addChild(self.sceneSp)
    self.clayer:setContentSize(self.sceneSp:getContentSize())
    sceneGame:addChild(self.clayer,1)
    self.clayer:setTouchEnabled(true)
    self.sceneSp:setScale(self.minScale)
    self.sceneVisibleWidth = realMapSp:boundingBox().size.width + realMapSp2:boundingBox().size.width

    -- 存储已经初始化的灯光精灵
    self.nightLightTb = {}
    -- 判断夜晚开关
    self.showNightFlag = CCUserDefault:sharedUserDefault():getIntegerForKey("gameSettings_showNightScene")==2 and true or false
    -- 第一个自然日不显示夜景
    if base.nightSceneSwitch==0 or self:isFirstDay()==true then
        self.showNightFlag = false
    end
    -- 初始化夜景
    self:displayNightScene(self.showNightFlag)
    -- 初始化夜景的路灯
    self:showNightLight(self.showNightFlag)
    -- 刷新夜景
    self:checkNightState()
    
    local function tmpHandler(...)
       return self:touchEvent(...)
    end

    self.clayer:registerScriptTouchHandler(tmpHandler,false,-2,false)

    self.clayer:setTouchPriority(-1)
    self:focusOnCenter()
    self:initPortBuilding()
    self:initHomeBuilding()
    self:initTanks()
    self:showWater()
    

    --海面波纹
    -- self:showOceanWave()

    -- 瀑布
    self:showWaterfall1()

    -- -- 海边的水波
    self:showSeaWave(-37,1023,1329,0.69,0.69)
    self:showSeaWave(143,1030,1352,0.69,0.48)


    --self:addSeaWave()
    
    -- if newGuidMgr:isNewGuiding()==true then
    --     self.clayer:setPosition(ccp(-650,-20))
    -- else
    --     self.clayer:setPosition(ccp(-450,-20))
    -- end

    self.clayer:setPosition(ccp(0,-470))
    self:checkBound()

    self:showVerticraft()

    --显示路灯
    -- self:showtreetlights()
    
    --显示山洞
    self:showCaves()

    self:showFloater()
    self:showHcFX()

    -- 新地图的相关动画
    self:showMainCityOtherEff()

    self:focus(-262, -438-G_is5x(0, 170))
end

function portScene:addSeaWave()
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- -- 静态图片叠加
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/worldMap/worldMap.plist")
    -- local worldSpBatchNode = CCSpriteBatchNode:create("boatImage/worldMap/worldMap.png")
    -- self.sceneSp:addChild(worldSpBatchNode,100)
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- local worldMap=CCSprite:createWithSpriteFrameName("worldMap_1.png")
    -- -- 海面小图片真实大小
    -- local spRealSize = worldMap:getContentSize()
    -- -- 海面小图片可视大小
    -- local spSize = CCSizeMake(172,110)

    -- local seaSpBuff={}
    -- local x=1
    -- local y=1
    -- local xDiff = (spRealSize.width - spSize.width) / 2
    -- local yDiff = (spRealSize.height - spSize.height) / 2 
    -- local icount = 32953
    -- -- 初始化海面精灵
    -- for k=1,13*11 do
    --     local rand = math.random(1,14) 
    --     -- 随机第一帧
    --     local tmpSp = CCSprite:createWithSpriteFrameName("worldMap_"..rand..".png")
    --     tmpSp:setAnchorPoint(ccp(0,0))
    --     -- tmpSp:setPosition(ccp((x-1)*172-xDiff,(y-1)*110-yDiff))
    --     seaSpBuff[icount] = tmpSp
    --     icount=icount+1
    --     x=x+1
    --     if k%13==0 then
    --         x=1
    --         y=y+1
    --     end
    --     -- worldSpBatchNode:addChild(tmpSp)
    --     -- 图片名
    --     local nameStr
    --     -- 每一帧
    --     local frame
    --     -- 添加海水动画
    --     local seaArr=CCArray:create()
    --     -- 随机动画第一帧
    --     for i=rand,14 do
    --         nameStr="worldMap_"..i..".png"
    --         frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
    --         seaArr:addObject(frame)
    --     end
    --     if rand > 1 then
    --         for i=1,rand-1 do
    --             nameStr="worldMap_"..i..".png"
    --             frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
    --             seaArr:addObject(frame)
    --         end
    --     end
    --     local animation=CCAnimation:createWithSpriteFrames(seaArr)
    --     animation:setDelayPerUnit(0.1)
    --     local animate=CCAnimate:create(animation)
    --     local actionRepeat=CCRepeatForever:create(animate)
    --     tmpSp:runAction(actionRepeat)
    -- end

    -- x=1
    -- y=1
    -- local kCount = 1
    -- for k,v in pairs(seaSpBuff) do
    --     v:setPosition((ccp((x-1)*172-xDiff,(y-1)*110-yDiff)))
    --     worldSpBatchNode:addChild(v)
    --     x=x+1
    --     if kCount%13==0 then
    --         x=1
    --         y=y+1
    --     end
    --     kCount = kCount + 1
    -- end
end

function portScene:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 or newGuidMgr:isNewGuiding()==true then
             return 0
        end
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            return 0
        end
        if otherGuideMgr and otherGuideMgr.isGuiding==true then
            return 0
        end
        if touch==nil then
            return 0
        end
        self.startDeaccleary=false
        self.isMoved=false
        self.touchArr[touch]=touch
        local touchIndex=0
        for k,v in pairs(self.touchArr) do
            if touchIndex==0 then
                 self.firstOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
            else
                 self.secondOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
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
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            do
                return
             end
        end
        if otherGuideMgr and otherGuideMgr.isGuiding==true then
            do
                return
            end
        end
        self.isMoved=true
        local skinVersion = G_getSkinVersion()
        if skinVersion == 0 then
            if self.hideBuildLvTip==false then
                self.hideBuildLvTip=true
                self:buildLvTipController(false)
            end
        elseif skinVersion == 1 and self.showBuildNameWhenMove == true then
            if self.hideBuildLvTip==true then
                self.hideBuildLvTip=false
                self:buildLvTipController(true)
            end
        end

        if self.multTouch==true then --双点触摸
             self.zoomMidPosForSceneSp=self.sceneSp:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
             self.zoomMidPosForWorld=ccpMidpoint(self.firstOldPos,self.secondOldPos)
             local beforeZoomDis=ccpDistance(self.firstOldPos,self.secondOldPos)
             local pIndex=0
             local curFirstPos
             local curSecondPos
             for  k,v in pairs(self.touchArr) do
                 if v==touch then
                      if pIndex==0 then
                            curFirstPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                      else 
                            curSecondPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                      end
                      do
                          break
                      end
                 end
                 pIndex=pIndex+1
             end
             local afterZoomDis
             if curFirstPos~=nil then
                afterZoomDis=ccpDistance(curFirstPos,self.secondOldPos)
                self.firstOldPos=curFirstPos
             elseif curSecondPos~=nil then
                afterZoomDis=ccpDistance(self.firstOldPos,curSecondPos)
                self.secondOldPos=curSecondPos
             end
             local subDis=0
             local sl=1
             
             if afterZoomDis==nil or beforeZoomDis==nil then
                   afterZoomDis=0
                   beforeZoomDis=0
             end
             if afterZoomDis>beforeZoomDis then --放大
                 subDis=afterZoomDis-beforeZoomDis  
                 sl=(subDis/200)*0.2
                 self.sceneSp:setScale(math.min(self.maxScale,sl+self.sceneSp:getScale()))
             else --缩小
                 subDis=afterZoomDis-beforeZoomDis  
                 sl=(subDis/200)*0.2
                 self.sceneSp:setScale(math.max(self.minScale,sl+self.sceneSp:getScale()))   
             end
             --self.zoomMidPosForSceneSp=self.sceneSp:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
             --self.zoomMidPosForWorld=ccpMidpoint(self.firstOldPos,self.secondOldPos)
             local newPosForSceneSpToWorld=self.sceneSp:convertToWorldSpace(self.zoomMidPosForSceneSp)
             local newAddPos=ccpSub(newPosForSceneSpToWorld,self.zoomMidPosForWorld)
             local newClayerPos=ccpSub(ccp(self.clayer:getPosition()),newAddPos)
             self.clayer:setPosition(newClayerPos)
             self:checkBound()
        else --单点触摸
             local curPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(touch))
             local moveDisPos=ccpSub(curPos,self.firstOldPos)
             local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
             self.mapMoveDisPos=moveDisPos
             if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<5 then
                 self.isMoved=false
                 do
                    return
                 end
             end
             
             self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,(curPos.y-self.firstOldPos.y)*3)

            if self.clayer then
                local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
                self.clayer:setPosition(tmpPos)
            end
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
        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            do
                return
             end
        end
        if otherGuideMgr and otherGuideMgr.isGuiding==true then
            do
                return
            end
        end
        local skinVersion = G_getSkinVersion()
        if skinVersion == 0 then
            if self.hideBuildLvTip==true and self.showBuildNameWhenMove == true then
                self.hideBuildLvTip=false
                self:buildLvTipController(true)
            end
        elseif skinVersion == 1 then
            if self.hideBuildLvTip==false then
                self.hideBuildLvTip=true
                self:buildLvTipController(false)
            end
        end

           
       if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
           local touchIndex=0
            for k,v in pairs(self.touchArr) do
                if touchIndex==0 then
                     self.firstOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
                else
                     self.secondOldPos=CCDirector:sharedDirector():convertToGL(self:getLocationInViewNew(v))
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
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function portScene:fastTick()

    if self.startDeaccleary==true then --缓动减速效果
    
         self.mapMoveDisPos=ccpMult(self.mapMoveDisPos,0.95)
         
         
             local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),self.mapMoveDisPos)

             if tmpPos.x>0 then
                tmpPos.x=0
                self.mapMoveDisPos.x=0
             elseif tmpPos.x<(G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()) then
                tmpPos.x=G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()
                self.mapMoveDisPos.x=0
             end
             if tmpPos.y>=self.startPos.y then
                 tmpPos.y=self.startPos.y
                 self.mapMoveDisPos.y=0
             elseif tmpPos.y<(G_VisibleSize.height-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
                 tmpPos.y=G_VisibleSize.height-self.sceneSp:boundingBox().size.height+self.topPos.y
                 self.mapMoveDisPos.y=0
             end

         
         self.clayer:setPosition(ccpAdd(ccp(self.clayer:getPosition()),self.mapMoveDisPos))
         
         if  (math.abs(self.mapMoveDisPos.x)+math.abs(self.mapMoveDisPos.y))<1 then
                self.startDeaccleary=false
         end
    end

end


function portScene:checkBound(pos)
    if self.clayer and tolua.cast(self.clayer, "CCLayer") then
        local tmpPos
        if pos==nil then
           tmpPos= ccp(self.clayer:getPosition())
        else
           tmpPos=pos
        end
        if tmpPos.x>0 then
            tmpPos.x=0
        elseif tmpPos.x<(G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()) then
            tmpPos.x=G_VisibleSize.width-self.sceneVisibleWidth*self.sceneSp:getScale()
        end
        if tmpPos.y>=self.startPos.y then
            tmpPos.y=self.startPos.y
        elseif tmpPos.y<(G_VisibleSize.height-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
            tmpPos.y=G_VisibleSize.height-self.sceneSp:boundingBox().size.height+self.topPos.y
        end
        --  print("tmpPos: ",tmpPos.x, tmpPos.y)
        if pos==nil then
            self.clayer:setPosition(tmpPos)
        else
            return tmpPos
        end
    end
end

function portScene:focusOnCenter()
    local y=G_VisibleSize.height/2-self.sceneSp:boundingBox().size.height/2
    local x=G_VisibleSize.width/2-self.sceneSp:boundingBox().size.width/2
    y=y+100
    self.clayer:setPosition(ccp(x,y))
    self:checkBound()
end

function portScene:focus(x,y)
    self.clayer:setPosition(ccp(x,y))
    self:checkBound()
end

function portScene:setShow()
    if self.clayer==nil then
        self:show()
    end
    self.touchEnable=true
    self.isMoved=false 
    self.clayer:setVisible(true)

    buildingVoApi:hideLockBuildSpByTb()

    if self.savePoint~=nil then
        print(self.savePoint.x,self.savePoint.y)
        self.clayer:setPosition(self.savePoint)
        self.savePoint=nil
    end
end

function portScene:setHide()
    if self.copterMusicID~=nil then
        SimpleAudioEngine:sharedEngine():stopEffect(self.copterMusicID)
    end
    if self.clayer~=nil then
        self.touchArr=nil
        self.touchArr={}
        self.touchEnable=false
        self.clayer:setVisible(false)
        if self.savePoint==nil then
            self.savePoint=ccp(self.clayer:getPosition())
            self.clayer:setPosition(ccp(-10000,10000))

        end
    end
end

-- 舰队需要刷新
function portScene:needRefreshFleet(fleetId)
    if self.tanksSpTab and self.tanksSpTab[fleetId] then
        self.tanksSpTab[fleetId]:stopAllActions()
        self.tanksSpTab[fleetId]:removeFromParentAndCleanup(true)
        self.tanksSpTab[fleetId] = nil
    end
end

function portScene:initTanks(reInit)
    if self.sceneSp==nil then
        do
          return
        end
    end
    if self.tanksSpTab==nil then
        self.tanksSpTab={}
    else
        if reInit==true then
            for k,v in pairs(self.tanksSpTab) do
                v:stopAllActions()
                v:removeFromParentAndCleanup(true)
                self.tanksSpTab[k] = nil
            end
        end
    end
    local tanksTb = tankVoApi:getAllTanksInBase()
    local newTanks={}
    for k,v in pairs(tanksTb) do
        if self.tanksSpTab[k]~=nil then --图片已经显示在地图上
            local numLb=tolua.cast(self.tanksSpTab[k]:getChildByTag(3),"CCLabelTTF")
            local lbSpBg4=tolua.cast(self.tanksSpTab[k]:getChildByTag(4),"LuaCCScale9Sprite")
            if numLb~=nil then
                numLb:setString(v[1])
                lbSpBg4:setContentSize(CCSizeMake(numLb:getContentSize().width+12,numLb:getContentSize().height+6))
            end
        else
            newTanks[k]=v
        end
    end

    for k,v in pairs(self.tanksSpTab) do
        if tanksTb[k]==nil then --删除图片
             v:stopAllActions()
             v:removeFromParentAndCleanup(true)
             self.tanksSpTab[k]=nil
        end
    end
    
    local skinVersion = G_getSkinVersion()
    

    for k,v in pairs(newTanks) do
        if v[1]~=0 then
            local order = GetTankOrderByTankId(k)
            local strtank,showSkinFlag = boatSkinVoApi:getFleetPicWithSkin(3,"a"..k)
            if showSkinFlag==true then
                boatSkinVoApi:loadInfoSkinPlist("a"..k)
            end
            -- local strtank1="t"..order.."_1_1.png"
            local clickImg = "Opacity.png"
            -- local clickImgScaleY = 1

            -- local clickImg = "xuanqu_small_A.png"
            -- local clickImgScale = 0.5
            -- if order > 15 then
            --     clickImg = "xuanqu_small_B.png"
            --     if order > 17 then
            --         clickImgScale = 1.2
            --     else
            --         clickImgScale = 1.1
            --     end
            -- end

            if self.sceneSp:getChildByTag(k)==nil then

                local function tmpFunc()
                end

                local function pbUIhandler()
                    if self.isMoved==true or self.touchEnable==false then
                      do
                        return
                      end
                    end
                    if (G_getCurDeviceMillTime()-self.lastTankTime) >200 then
                        self.lastTankTime = G_getCurDeviceMillTime()
                    else
                        do return end
                    end
                    -- if G_checkClickEnable()==false then
                    --     do
                    --         return
                    --     end
                    -- else
                    --     base.setWaitTime=G_getCurDeviceMillTime()
                    -- end
                    require "luascript/script/componet/tankInfoDialog"
                    tankInfoDialog:create(sceneGame,k,4)
                end
                local tankSp =LuaCCSprite:createWithSpriteFrameName(strtank,tmpFunc)
                if skinVersion == 1 then
                    tankSp:setScale(0.55)
                end
                tankSp:setTag(k)
                tankSp:setAnchorPoint(ccp(0.5,0.5));


                local skinVersion = G_getSkinVersion()
                local tankPositionY
                if skinVersion == 0 then
                    tankPositionY=tonumber(tankCfg[k].homey)
                    tankSp:setPosition(tonumber(tankCfg[k].homex),tonumber(tankCfg[k].homey))                    
                else
                    tankPositionY=tonumber(homeCfg.tankPosition[k].homey)
                    tankSp:setPosition(tonumber(homeCfg.tankPosition[k].homex),tonumber(homeCfg.tankPosition[k].homey))
                end
                self.sceneSp:addChild(tankSp,base:getBuildingOrderIDByBid(tankPositionY));
                tankSp:setIsSallow(true)
                tankSp:setTouchPriority(0)
                self.tanksSpTab[k]=tankSp
                local skinVersion = G_getSkinVersion()
                for i=0,4 do
                    local tankClickSp = LuaCCSprite:createWithSpriteFrameName(clickImg,pbUIhandler)
                    tankClickSp:setAnchorPoint(ccp(0.5,0.5))
                    tankClickSp:setPosition(getCenterPoint(tankSp))
                    tankClickSp:setScale(2.2)
                    -- tankClickSp:setScaleX(tankSp:getContentSize().width/tankClickSp:getContentSize().width)
                    -- tankClickSp:setRotation(-35)
                    tankClickSp:setTouchPriority(-1)
                    tankClickSp:setOpacity(0)
                    tankClickSp:setVisible(false)
                    tankClickSp:setIsSallow(false)
                    local posx,posy = tankSp:getPosition()
                    if skinVersion == 0 then
                        tankClickSp:setPosition(posx-60+i*35,posy-50+i*30)
                    elseif skinVersion == 1 then
                        tankClickSp:setPosition(posx-70+i*35,posy-40+i*18)
                    end

                    self.sceneSp:addChild(tankClickSp)
                end
                
                
                --tankSp:addChild(tankClickSp,1)

                --table.insert(self.tanksSpTab,tankSp)

                if order<=15 and order~=33 then
                    --[[local tankSp1=CCSprite:createWithSpriteFrameName(strtank1);
                    tankSp1:setPosition(getCenterPoint(tankSp))
                    tankSp:addChild(tankSp1)--]]
                end
                
                local numX = tankSp:getContentSize().width/2 - 50--260 --tankSp:getContentSize().width
                local numY = tankSp:getContentSize().height/2 - 25--216 --tankSp:getContentSize().height  
                local numLb= GetTTFLabel(v[1],24);
                numLb:setAnchorPoint(ccp(0.5,0.5))
                numLb:setTag(3)
                numLb:setPosition(numX,numY)
                tankSp:addChild(numLb,3)

                
                local posCfg = homeCfg.tankPosition[k]
                if posCfg and posCfg.level then
                  local lbColor
                  local tLevel = tonumber(posCfg.level)
                  if tLevel == 1 then
                      lbColor = ccc3(61,180,55)
                  elseif tLevel == 2 then
                      lbColor = ccc3(48,151,230)
                  elseif tLevel == 3 then
                      lbColor = ccc3(154,79,255)
                  elseif tLevel == 4 then
                      lbColor = ccc3(208,111,17)
                  elseif tLevel == 5 then
                      lbColor = ccc3(231,34,44)
                  end 

                  if lbColor then
                    numLb:setColor(lbColor)
                  end
                end
                
                local capInSet = CCRect(5, 5, 1, 1);
                local function touchClick()
                
                end
                local lbSpBg4 =LuaCCScale9Sprite:createWithSpriteFrameName("IconBgNum.png",capInSet,touchClick)
                lbSpBg4:setContentSize(CCSizeMake(numLb:getContentSize().width+12,numLb:getContentSize().height+6))
                lbSpBg4:setPosition(ccp(numX,numY))
                lbSpBg4:setAnchorPoint(ccp(0.5,0.5))
                tankSp:addChild(lbSpBg4,2)
                lbSpBg4:setTouchPriority(0)
                lbSpBg4:setTag(4)
                
                local skinVersion = G_getSkinVersion()
                if skinVersion == 1 then
                    lbSpBg4:setScale(1.7)
                    numLb:setScale(1.7)
                end

                local posx,posy = tankSp:getPosition()
                local delay=CCDelayTime:create(math.random() * 5)
                local moveto = CCMoveTo:create(1.0,ccp(posx,posy + 3))
                local moveback = CCMoveTo:create(1.0,ccp(posx,posy))
                local moveArr = CCArray:create()
                moveArr:addObject(delay)
                moveArr:addObject(moveto)
                moveArr:addObject(moveback)
                local moveSeq = CCSequence:create(moveArr)
                tankSp:runAction(CCRepeatForever:create(moveSeq))
            end
        end
    end

end

function portScene:initPortBuilding()
    require "luascript/script/game/scene/building/baseBuilding"
    local allBuildsVo=buildingVoApi:getPortBuilding()  --buildingVoApi.allBuildings
    local allNightLights = homeCfg.nightLights
    for k,v in pairs(allBuildsVo) do
        if buildings.allBuildings[v.id]==nil then
            local tmpBuild=baseBuilding:new(v.id)
            -- print("v.id=",v.id,v.type)
            tmpBuild:show(self)
            buildings.allBuildings[v.id]=tmpBuild
        elseif buildings.allBuildings[v.id]:getLastStatus() ~= v:getStatus() then
            buildings.allBuildings[v.id]:show(self,true)
        end
    end
end

function portScene:initHomeBuilding()
    require "luascript/script/game/scene/building/baseBuilding" 
    local allBuildsVo=buildingVoApi:getHomeBuilding()
    if self.toHomeBuildId and buildings.allBuildings[self.toHomeBuildId]:getStatus()>0 then
       self.toHomeBuildId=nil
    end

    if self.toOilBuildId and buildings.allBuildings[self.toOilBuildId]:getStatus()>0 then
       self.toOilBuildId=nil
    end
    local allNightLights = homeCfg.nightLights
    for k,v in pairs(allBuildsVo) do
            if buildings.allBuildings[v.id]==nil then
                local tmpBuild=baseBuilding:new(v.id)
                buildings.allBuildings[v.id]=tmpBuild
                tmpBuild:show(self)
                --self.mainLandBuilds[v.id]=tmpBuild
            elseif buildings.allBuildings[v.id]:getNeedChange()   then --已经建造过了但是需要换图片
                --buildings.allBuildings[v.id]:show(self,true) 
            end

            if buildings.allBuildings[v.id] then
                if buildings.allBuildings[v.id]:getStatus()==0 then
                    if v.id >=16 and v.id <=45 then
                        if self.toHomeBuildId==nil then
                            self.toHomeBuildId=v.id
                        end
                        if self.toHomeBuildId>=v.id then
                            self.toHomeBuildId=v.id
                        end
                    else
                        if self.toOilBuildId==nil then
                            self.toOilBuildId=v.id
                        end
                        if self.toOilBuildId>=v.id then
                            self.toOilBuildId=v.id
                        end
                    end
                end
            end
    end 

    if self.toHomeBuildId then
        buildings.allBuildings[self.toHomeBuildId]:showNotice()
    end
    if self.toOilBuildId then
        buildings.allBuildings[self.toOilBuildId]:showNotice()
    end

end

--有资源矿点要移动时，所有资源地块都添加可选择图标，等待玩家选择移动位置
function portScene:allResBuildingWaitMove()
    if buildings.allBuildings then
        for i=16,45 do
            local tmpBuild = buildings.allBuildings[i]
            if tmpBuild then
                tmpBuild:addMoveBoxForResBuilding()
            end
        end
    end
end

function portScene:allResBuildingNotWaitMove()
    if buildings.allBuildings then
        for i=16,45 do
            local tmpBuild = buildings.allBuildings[i]
            if tmpBuild then
                tmpBuild:removeMoveBoxForResBuilding()
            end
        end
    end
end

function portScene:createMainBuildAnimBatchForSkin(skinIndex)
    if skinIndex then
        self.animBatchNodeForSkin = CCLayer:create()
        if skinIndex >= 4 then
            self.sceneSp:addChild(self.animBatchNodeForSkin,3002)
        else
            self.sceneSp:addChild(self.animBatchNodeForSkin,2002)
        end
    end
end

function portScene:removeMainBuildAnimBatch()
    if self.animBatchNodeForSkin then
        self.animBatchNodeForSkin:removeFromParentAndCleanup(true)
        self.animBatchNodeForSkin = nil
    end
end

--更改指挥中心外观
-- function portScene:updateMainBuildSp()
--     if buildings.allBuildings[1] then
--         buildings.allBuildings[1]:show(self,true)
--     end
-- end

function portScene:checkSqhx()
    local sqhxVo = activityVoApi:getActivityVo("sqhx")
    local isOpen = sqhxVo and activityVoApi:isStart(sqhxVo)==true
    if isOpen then
        local function callFun(isRefresh)
            if isRefresh then
                self:showFloater_ac()
            else
                local canShow = acSqhxVoApi:checkShowHx()
                if self.showsqhxBuff==false and canShow==true then
                    self:showFloater_ac()
                elseif self.showsqhxBuff==true and canShow==false then
                    self.showsqhxBuff=false
                    self:showFloater_ac()
                end
            end
        end

        local function reqFun(isRefresh)
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.sqhx then
                    acSqhxVoApi:updateData(sData.data.sqhx)
                    callFun(isRefresh)
                end
            end
            socketHelper:sqhx_refresh(realSwitchSubTab)
            print("is req........")
        end
        if sqhxVo.b==nil then
            reqFun()
        elseif acSqhxVoApi:isNeedReset() then
            reqFun(true)
        else
            callFun()
        end
    end
end

function portScene:tick()
    self:checkSqhx()
    self:checkNightState()
    --self:initBuilds()
    if self  and self.sceneSp then
        self:initHomeBuilding()
        local runFirst=false
        if self.lastShowBirdTime==0 then
            runFirst=true
            self.lastShowBirdTime=base.serverTime
            self.nextShowBirdTime=base.serverTime+math.ceil(60+(deviceHelper:getRandom()/100)*60)
        end
        if self.nextShowBirdTime<=base.serverTime or runFirst then
            local direct=1
            if  deviceHelper:getRandom()%2==0 then
                direct=2
            end
            if self:getTimeDeep()~=10 then
                for i=1,math.ceil((deviceHelper:getRandom()/100)*2) do
                    self:showBirds(direct)
                end
            end
            self.lastShowBirdTime=base.serverTime
            self.nextShowBirdTime=base.serverTime+math.ceil(30+(deviceHelper:getRandom()/100)*60)
        end
        -- 显示直升机
        if self.lastShowCopterTime==0 then
            self.lastShowCopterTime=base.serverTime
            self.nextShowCopterTime=base.serverTime+math.ceil(90+(deviceHelper:getRandom()/100)*60)
        end
        if self.nextShowCopterTime<=base.serverTime then
            local direct=1
            if  deviceHelper:getRandom()%2==0 then
                direct=2
            end
            self:showCopterFly(direct)
            self.lastShowCopterTime=base.serverTime
            self.nextShowCopterTime=base.serverTime+math.ceil(90+(deviceHelper:getRandom()/100)*60)
        end
    end
end

function portScene:showWaterfall1()
    local skinVersion = G_getSkinVersion()
    if skinVersion == 0 then
        local particleCfg = {
                  --x,y,rotation,scalex,scaley,水平倾斜,垂直倾斜
            [1] = {-3,1980, -25, 0.3,  0.6,  0,  0},
            [2] = {15,1955, -10.17, 0.31, 0.52,  -10,  24.43},
            [3] = {75,1970, -23.48, 0.4,  0.5,   -20,  -10},
            [4] = {100,2000,-45, 0.42,  1.0,  0,  0},-----
            [5] = {33,1894,  -1.17, 0.49,  0.63,  0,  -10},
            
            -- [20] = {145,1938,  -8.69,  0.5, 0.5, -5,  -5},--新加6号右边
            [6] = {112,1925,  -8.69,  0.5, 0.8, 0,  -5},
            [19] = {130,1876,  -20,  0.7, 0.6, 10,  0},--新加6号下边
            
            [7] = {60,1845,  -4.99, 0.5,  0.6,  10,  -10},
            [8] = {79,1783,  -42,  1.0,  0.7,  0,  0},
            [9] = {153,1835,  -31,  1.0,  0.5,   0,  0},

            [10] = {390,1595,-32,1,0.8,10,10},
            [11] = {414,1548,-45,0.4,0.6,0.45,0.39},
            
            [12] = {1378,2026,  30,   1,   1.5,   20,  9.17},
            
            [15] = {1335,1780,  40,  0.9,  1.37,  10,  20},

            [16] = {1320,1990,  12.99,  1.0,  1.5,  10,  -10},--13号左边
            -- [21] = {1300,1950,  0,  0.5,  2.0,  0,  0},--16号下边-
            [21] = {1300,1940,  0,  0.5,  2.0,  0,  0},--16号下边-
            -- [23] = {1300,1940,  0,  0.5,  1.8,  0,  0},
            [13] = {1361,1990,  12.99,  1.0,  1.5,  5,  -5},
            [22] = {1338,1925,  0,  0.4,  1.5,  0,  0},--13号下边-
            [17] = {1410,1990,  20,  1.0,  1.5,  5,  -5},--13号右边 
            
            [14] = {1376,1864,  19.33,  1,  1.5,   0,  5.33},
            [18] = {1390,1890,  19.33,  0.8,  1.5,   0,  0},--新加14上边
        } 
        
        local particle
        local cfg
        for i=1,23 do
            if i == 11 then
                particle = CCParticleSystemQuad:create("boatImage/shui23.plist")
            elseif i == 8 or i == 9 or i == 12 or i == 15 then
                particle = CCParticleSystemQuad:create("boatImage/shui22.plist")
            else
                particle = CCParticleSystemQuad:create("boatImage/ssea03.plist")
            end
            cfg = particleCfg[i]
            if cfg ~= nil then
                particle:setPositionType(kCCPositionTypeGrouped)
                particle:setAnchorPoint(ccp(0.5,0.5))
                particle:setPosition(cfg[1],cfg[2])
                particle:setRotation(cfg[3])
                particle:setScaleX(cfg[4])
                particle:setScaleY(cfg[5])
                particle:setSkewX(cfg[7])
                particle:setSkewY(cfg[6])
                self.sceneSp:addChild(particle,50 + i)
            end
        end
    elseif skinVersion == 1 then
        local frameName="pubu_1.png"
        local nameStr,frame
        local animArr = CCArray:create()
        for kk=1,10 do
                nameStr="pubu_"..kk..".png"
                frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                if frame then
                    animArr:addObject(frame)
                end
        end
        -- 瀑布动画
        local pubu =CCSprite:createWithSpriteFrameName(frameName)
        pubu:setAnchorPoint(ccp(0.5,0.5))
        pubu:setPosition(ccp(1151, 1930))
        self.sceneSp:addChild(pubu)
        pubu:setScale(1.3)

        local animation=CCAnimation:createWithSpriteFrames(animArr)
        animation:setDelayPerUnit(0.05)
        local animate=CCAnimate:create(animation)
        local repeatForever=CCRepeatForever:create(animate)
        pubu:runAction(repeatForever)

        local pubuLang = CCParticleSystemQuad:create("boatImage/newUI/pubuLang.plist")
        pubuLang:setPositionType(kCCPositionTypeGrouped)
        pubuLang:setScale(1.2)
        pubuLang:setSkewX(-2.35)
        pubuLang:setSkewY(-2.36)
        pubuLang:setRotation(-5)
        pubuLang:setPosition(1140, 1880)
        self.sceneSp:addChild(pubuLang)
    end
end

function portScene:showOceanWave()
    local particleCfg = {--plist,x,y,rotation,scaleX,scaleY,X,Y
        -- [1]={"sea01",330,190,      60,  2.6,  2.6,  0,  0},
        [1]={"x_shui04",230,100,   130,  2.9,  2,  0,  0},
        
        [2]={"wave03",350,120,     140,  2,  2,  -10,  0},
        [3]={"x_shui04",430,-100,   130,  2.9,  2,  0,  0},

        -- [4]={"sea",1000,180,       50,  2.3,  2.3,  0,  0},
        [5]={"wave03",1050,180,    135,  1.5,  1.5,  0,  0},
        [6]={"x_shui04",1043,50,  135,  2.9,  2,  -5,  0}, 

        -- [7]={"sea01",1600,500,     50,  2.8,  2.8,  0,  0},
        [8]={"wave03",1600,300,    135,  2,  2,  0,  0},
        [9]={"x_shui04",1600,400,  120,  3,  2.5,  0,  -20},

        [10]={"x_shui04",1920,150, 120,  3,  2.5,  0,  0},
    }

    local particle
    local cfg
    for i=1,10 do
        cfg = particleCfg[i]
        if cfg ~= nil then
            particle = CCParticleSystemQuad:create("boatImage/"..cfg[1]..".plist")
            particle:setPositionType(kCCPositionTypeGrouped)
            particle:setAnchorPoint(ccp(0.5,0.5))
            particle:setPosition(cfg[2],cfg[3])
            particle:setRotation(cfg[4])
            particle:setScaleX(cfg[5])
            particle:setScaleY(cfg[6])
            particle:setSkewX(cfg[7])
            particle:setSkewY(cfg[8])
            self.sceneSp:addChild(particle,1 + i)
        end
    end
end


function portScene:showSeaWave(rotation,x,y,scalex,scaley)
    local skinVersion = G_getSkinVersion()
    if skinVersion == 1 then
        do
          return
        end
    end

    local frameName
    local animArr=CCArray:create()
    local stIndex=math.random(1,15)--math.ceil((deviceHelper:getRandom()/100)*14)
    if stIndex>15 then
        stIndex=1
    end
    frameName="hl_"..stIndex..".png"
    for kk=stIndex + 1,15 do
            local nameStr="hl_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                animArr:addObject(frame)
            end
    end
    for kk=1,stIndex do
            local nameStr="hl_"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            if frame then
                animArr:addObject(frame)
            end
    end

    local seaWave=CCSprite:createWithSpriteFrameName(frameName)
    seaWave:setAnchorPoint(ccp(0.5,0.5))
    self.sceneSp:addChild(seaWave,100)
    seaWave:setPosition(x,y)
    seaWave:setScaleX(scalex)
    seaWave:setScaleY(scaley)
    seaWave:setRotation(rotation)
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.05)
    local animate=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate)
    seaWave:runAction(repeatForever)
end



function portScene:showWater()
 do
    return
 end

   local waterSp1=CCSprite:createWithSpriteFrameName("radarCar.png")
   waterSp1:setAnchorPoint(ccp(0.5,0.5))
   waterSp1:setPosition(ccp(919,709))
   self.sceneSp:addChild(waterSp1,9)

   local waterFrameName="radarCar_1.png" --喷泉效果
   local waterSp=CCSprite:createWithSpriteFrameName(waterFrameName)
   local waterArr=CCArray:create()
   for kk=1,21 do
        local nameStr="radarCar_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            waterArr:addObject(frame)
        end
   end
   local animation=CCAnimation:createWithSpriteFrames(waterArr)
   animation:setDelayPerUnit(0.1)
   local animate=CCAnimate:create(animation)
   local repeatForever=CCRepeatForever:create(animate)
   waterSp:setAnchorPoint(ccp(0.5,0.5))
   waterSp:setPosition(ccp(919,706))
   waterSp:runAction(repeatForever)
   self.sceneSp:addChild(waterSp,10) --喷泉效果
end

-- function portScene:showCloud()
    
   -- local shadowPos=ccp(-300,50+(deviceHelper:getRandom()/100)*600)
   -- local spPos=ccp(-300,shadowPos.y+400)
   -- --local yunIndex=math.ceil(math.random()*5)
   -- local cloudSp= CCSprite:createWithSpriteFrameName("feiji2_1.png")
   -- --cloudSp:setScale(2)
   -- --cloudSp:setOpacity(200)
   -- local cloudSp2= CCSprite:createWithSpriteFrameName("feiji2_shadow_1.png")
   -- --cloudSp2:setScale(2)
   -- cloudSp:setPosition(spPos)
   -- cloudSp2:setPosition(shadowPos)
   -- local AimPos=ccp(0,0)
   -- AimPos.y=math.sin(math.rad(20))*2500+shadowPos.y
   -- AimPos.x=math.cos(math.rad(20))*2500+shadowPos.x

   -- local mvTo=CCMoveTo:create(5,ccp(AimPos.x,AimPos.y+400))
   -- local mvTo2=CCMoveTo:create(5,AimPos)
   -- local function spCallBack()
   --      cloudSp:removeFromParentAndCleanup(true)
   -- end
   -- local function spCallBack2()
   --      cloudSp2:removeFromParentAndCleanup(true)
   -- end
   -- local funcHandler=CCCallFunc:create(spCallBack)
   -- local funcHandler2=CCCallFunc:create(spCallBack2)
   -- local seq=CCSequence:createWithTwoActions(mvTo,funcHandler)
   -- local seq2=CCSequence:createWithTwoActions(mvTo2,funcHandler2)
   -- cloudSp:runAction(seq)
   -- cloudSp2:runAction(seq2)
   -- self.sceneSp:addChild(cloudSp,101)
   -- self.sceneSp:addChild(cloudSp2,100)
-- end


function portScene:showCloud(type)
    local stPos=ccp(-20,-20)
    local edPos=ccp(2048,2048)
    local cloudPic = "public/test/cloud_"..type..".png"--"public/tankShape.png"
    print("显示云朵：",cloudPic)
    local cloudSp=CCSprite:create(cloudPic)
    cloudSp:setPosition(stPos)
    cloudSp:setOpacity(100)
    cloudSp:setScale(6)
    self.sceneSp:addChild(cloudSp,100)

    local mvTo=CCMoveTo:create(20,edPos)
     local function spCallBack()
        cloudSp:stopAllActions()
        cloudSp:removeFromParentAndCleanup(true)
        print("云朵移除")
     end
    local funcHandler=CCCallFunc:create(spCallBack)
    local seq=CCSequence:createWithTwoActions(mvTo,funcHandler)  
    cloudSp:runAction(seq) 
end

function portScene:showVerticraft()
   --  do
   --      return
   --  end
   --    local zsfjSP= CCSprite:createWithSpriteFrameName("feiji1_body_1.png")
   -- local jySp=CCSprite:createWithSpriteFrameName("feiji1_anim_1.png")

   -- local animArr=CCArray:create()
   
   --   for kk=1,4 do
   --      local nameStr="feiji1_anim_"..kk..".png"
   --      local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
   --      animArr:addObject(frame)
   --   end
   --   local animation=CCAnimation:createWithSpriteFrames(animArr)
   --   animation:setDelayPerUnit(0.1)
   --   local animate=CCAnimate:create(animation)
   --   local repeatForever=CCRepeatForever:create(animate)
   --   jySp:runAction(repeatForever)
   --   zsfjSP:addChild(jySp)
   --   jySp:setPosition(ccp(zsfjSP:getContentSize().width/2,zsfjSP:getContentSize().height/2))
   --   zsfjSP:setPosition(ccp(1080,1100))
   --   self.sceneSp:addChild(zsfjSP,99) 
end

function portScene:showCars(direct)
    local stPos
    local edPos
    local carIndex
    if direct==1 then
        if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
            
            stPos=ccp(1717,1065)
            edPos=ccp(0,208)
        else
            -- stPos=ccp(-83,160)
            -- edPos=ccp(1797,1069)
            -- stPos=ccp(0,963)
            -- edPos=ccp(1101,1814)
            stPos=ccp(1140,1879)
            edPos=ccp(-20,984)
        end
        carIndex= ((math.ceil(deviceHelper:getRandom())%2==0) and 3 or 1)
    else
        if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
            stPos=ccp(0,190)
            edPos=ccp(1717,1046)
        else
            -- stPos=ccp(1797,1054)
            -- edPos=ccp(-83,145)
            stPos=ccp(-20,962)
            edPos=ccp(1140,1853)
        end
        carIndex= ((math.ceil(deviceHelper:getRandom())%2==0) and 4 or 2)
    end
    local carSp=CCSprite:createWithSpriteFrameName("car"..carIndex..".png")
    carSp:setPosition(stPos)
    if direct==1 then
        if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
            self.sceneSp:addChild(carSp,2)
        else
            self.sceneSp:addChild(carSp,1)
        end
    else
        if platCfg.platUseUIWindow[G_curPlatName()]~=nil and platCfg.platUseUIWindow[G_curPlatName()]==2 then
            self.sceneSp:addChild(carSp,1)
        else
            self.sceneSp:addChild(carSp,2)
        end
    end
    local mvTo=CCMoveTo:create(20,edPos)
     local function spCallBack()
        carSp:stopAllActions()
        carSp:removeFromParentAndCleanup(true)
     end
    local funcHandler=CCCallFunc:create(spCallBack)
    local seq=CCSequence:createWithTwoActions(mvTo,funcHandler)  
    carSp:runAction(seq) 
end

function portScene:showBirds(direct)
   
   local birdsPos
   local AimPos=ccp(0,0)
   if direct==2 then
        birdsPos=ccp(-100-deviceHelper:getRandom()*4,10+deviceHelper:getRandom()*9)

        AimPos.y=math.sin(math.rad(20))*3000+birdsPos.y
        AimPos.x=math.cos(math.rad(20))*3000+birdsPos.x
   else
        birdsPos=ccp(2000+deviceHelper:getRandom()*4,1000+deviceHelper:getRandom()*9)
        AimPos.y=math.sin(math.rad(200))*3000+birdsPos.y
        AimPos.x=math.cos(math.rad(200))*3000+birdsPos.x
   end
   



   local stIndex=math.ceil((deviceHelper:getRandom()/100)*11)

   if stIndex>=11 then
      stIndex=10
   end
   if stIndex==0 then
      stIndex=1
   end
   local birdSp=CCSprite:createWithSpriteFrameName("bird_"..direct.."_"..stIndex..".png")

   local animArr=CCArray:create()
   
     for kk=stIndex+1,11 do
        
        local nameStr="bird_"..direct.."_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            animArr:addObject(frame)
        end
     end
     for kk=1,stIndex do
        local nameStr="bird_"..direct.."_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            animArr:addObject(frame)
        end
     end
     birdSp:setPosition(birdsPos)

     local mvTo=CCMoveTo:create(60,AimPos)
     local function spCallBack()
        birdSp:stopAllActions()
        birdSp:removeFromParentAndCleanup(true)
     end
     local funcHandler=CCCallFunc:create(spCallBack)
     
     self.sceneSp:addChild(birdSp,2500)
     
     local animation=CCAnimation:createWithSpriteFrames(animArr)
     animation:setDelayPerUnit(0.1)
     local animate=CCAnimate:create(animation)
     local repeatForever=CCRepeatForever:create(animate)
     local seq=CCSequence:createWithTwoActions(mvTo,funcHandler)   
     birdSp:runAction(seq)
     birdSp:runAction(repeatForever)
end

-- 显示路灯
-- function portScene:showtreetlights()
--     local streetLight = nil
--     for i=1,6 do
--         streetLight = CCSprite:createWithSpriteFrameName("home_lu_deng.png")
--         streetLight:setPosition(ccp(homeCfg.furnishings[1001+i].pos[1],homeCfg.furnishings[1001+i].pos[2]))
--         self.sceneSp:addChild(streetLight,3)
--     end
-- end

-- 显示山洞
function portScene:showCaves()
    local skinVersion = G_getSkinVersion()
    if skinVersion == 1 then
        do
          return
        end
    end
    local cave = CCSprite:createWithSpriteFrameName("home_cave.png")
    cave:setPosition(ccp(homeCfg.furnishings[1001].pos[1],homeCfg.furnishings[1001].pos[2]))
    self.sceneSp:addChild(cave,3)
end

function portScene:buildLvTipController(disPlay)
    for k,v in pairs(buildings.allBuildings) do
         if v.lvTip~=nil and v.lvLb~=nil then
              if disPlay==true and self.showBuildNameWhenMove == true then
                  v.lvTip:setVisible(true)
                  v.lvLb:setVisible(true)
              else
                  v.lvTip:setVisible(false)
                  v.lvLb:setVisible(false)
              end
         end
    end
end

function portScene:hideHcFX()
    -- if self.floater_hc~=nil then
    --     self.floater_hc:removeFromParentAndCleanup(true)
    --     self.floater_hc=nil
    -- end
end

function portScene:showHcFX()

    if base.floater ~= 1 or self.clayer == nil or self.sceneSp == nil then
        do return end
    end

    if hcgcVoApi:taskIsOpen()==false then
        do return end
    end

    local curIdx=hcgcVoApi:getCurTask1Idx()
    local cfgTb=mergeFactoryCfg.taskList1
    local tCfg={}

    for i=curIdx,#cfgTb do
        if cfgTb[i].type==4 and i==curIdx then
            table.insert(tCfg, cfgTb[i])
        end
    end
    
    local function removeSp()
        if self.floater_hc~=nil then
            self.floater_hc:removeFromParentAndCleanup(true)
            self.floater_hc=nil
        end
    end

    removeSp()

    G_ap("public/hcgc/hcgc_chEff")

    for k,v in pairs(tCfg) do
        local sx,sy=v.location[1], v.location[2]
        local floaterPosition = ccp(sx,sy)

        function iconCallBack(object,fn,tag)
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            hcgcVoApi:showCleanPanel(3, v, removeSp)
        end
        local floaterIcon = LuaCCSprite:createWithSpriteFrameName("hcgc_ch.png",iconCallBack)
        floaterIcon:setAnchorPoint(ccp(0.5,0.5))
        floaterIcon:setPosition(ccp(sx-2,sy+9))
        self.sceneSp:addChild(floaterIcon)
        floaterIcon:setTag(k)

        G_addSp(floaterIcon, ccp(G_getW(floaterIcon)*0.5, 160), "hcgc_clean_icon.png", {anchorCcp=ccp(0.5,0), layerNum=-2, touchNum=2, callFun=iconCallBack})

        self.floater_hc = floaterIcon
    end
end

-- 新主城地图上的一些特效
function portScene:showMainCityOtherEff()
    if self.cloudEffBatchNode == nil or self.showOtherEffFlag == true or tolua.cast(self.cloudEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end

    self.showOtherEffFlag = true
    -- 飞机
    local beginPos = ccp(-273.5, 2048-1023.5)
    local targetPos = ccp(2207.5,2048-2203.5)
    local planePanel = G_addSp(self.cloudEffBatchNode, beginPos, "mainCityEff_plane.png", {anchorCcp=ccp(0.5,0.5), childNum=1})
    local flyTimeCfg = {15, 15, 10, 10}
    local planePosCfg = {getCenterPoint(planePanel), ccp(G_getW(planePanel)/2+170, G_getH(planePanel)/2+116), ccp(G_getW(planePanel)/2+222, G_getH(planePanel)/2-34)}
    for i = 1, 3, 1 do
        G_addSp(planePanel, planePosCfg[i], "mainCityEff_plane.png", {anchorCcp=ccp(0.5,0.5)})
    end

    local acArr_plane = CCArray:create()
    for i = 1, 4, 1 do
        local function resetPos()
            if planePanel and tolua.cast(planePanel, "LuaCCScale9Sprite") then
                planePanel:setPosition(beginPos)
            end
        end
        local move_plane = CCMoveTo:create(5, targetPos)
        local callFunc_plane = CCCallFunc:create(resetPos)
        local delay_plane = CCDelayTime:create(flyTimeCfg[i])
        acArr_plane:addObject(move_plane)
        acArr_plane:addObject(callFunc_plane)
        acArr_plane:addObject(delay_plane)
    end
    planePanel:runAction(CCRepeatForever:create(CCSequence:create(acArr_plane)))

    -- 云
    self:showCloudMove()

    -- 海鸥
    local delayTimeCfg = {0, 100, 200, 0, 100, 300, 300}
    local offsetCfg = {{0, 0}, {-60, 240}, {-120, 160}, {-60, 70}, {-100, 0}, {-60, 80}, {0, 0}}
    for i = 1, SizeOfTable(delayTimeCfg), 1 do
        self:showFirstRouteSeagullMove(offsetCfg[i][1], offsetCfg[i][2], delayTimeCfg[i])
    end

    -- 第二部分海鸥
    local offsetCfg2 = {{0, 0}, {-20, 60}, {80, 30}}
    for i = 1, SizeOfTable(offsetCfg2), 1 do
        self:showSecondRouteSeagullMove(offsetCfg2[i][1], offsetCfg2[i][2])
    end

    -- 小车的四条路径
    self:showCarMove1()
    self:showCarMove2()
    self:showCarMove3()
    self:showCarMove4()

end

function portScene:showCloudMove()
    if self.cloudEffBatchNode == nil or tolua.cast(self.cloudEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local cloudPosCfg = {ccp(2428, 2048-308), ccp(1940, 2048-1016), ccp(660, 2048-1292)}
    local scaleCfg = {0.6, 1.0, 0.7}
    for i = 1, 3, 1 do
        -- 第一部分
        local cloudSp1 = CCSprite:createWithSpriteFrameName("mainCityEff_cloud.png")
        cloudSp1:setOpacity(255)
        cloudSp1:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp1:setPosition(ccp(cloudPosCfg[i].x-50, cloudPosCfg[i].y))
        cloudSp1:setScale(scaleCfg[i])
        self.cloudEffBatchNode:addChild(cloudSp1, 2)

        local acArr1 = CCArray:create()
        local fadeOut1 = CCFadeOut:create(effSpeed*75)
        local move1 = CCMoveBy:create(effSpeed*75, CCPointMake(-50, 0))
        local spawn1 = G_getActionSpawn({fadeOut1, move1})
        local delay1 = CCDelayTime:create((1500-75)*effSpeed)
        acArr1:addObject(spawn1)
        acArr1:addObject(delay1)
        local function moveEndFunc1()
            if cloudSp1 and tolua.cast(cloudSp1, "LuaCCSprite") then
                cloudSp1:setPosition(cloudPosCfg[i])
                cloudSp1:setOpacity(255)
            end
        end
        local moveEnd1 = CCCallFuncN:create(moveEndFunc1)
        acArr1:addObject(moveEnd1)
        local seq1=CCSequence:create(acArr1)
        cloudSp1:runAction(CCRepeatForever:create(seq1))

        -- 第二部分
        local cloudSp2 = CCSprite:createWithSpriteFrameName("mainCityEff_cloud.png")
        cloudSp2:setOpacity(0)
        cloudSp2:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp2:setPosition(cloudPosCfg[i])
        cloudSp2:setScale(scaleCfg[i])
        self.cloudEffBatchNode:addChild(cloudSp2, 2)

        local acArr2 = CCArray:create()
        for j = 1, 9, 1 do
            local fadeIn = CCFadeTo:create(75*effSpeed,255)
            local fadeOut = CCFadeTo:create(75*effSpeed,0)

            local function moveEndFunc()
                if cloudSp2 and tolua.cast(cloudSp2, "LuaCCSprite") then
                    cloudSp2:setPosition(cloudPosCfg[i])
                end
            end

            -- 渐显渐隐
            local fadeSeq = CCSequence:createWithTwoActions(fadeIn, fadeOut)
            local moveTo = CCMoveTo:create(150*effSpeed,CCPointMake(cloudPosCfg[i].x - 100, cloudPosCfg[i].y))
            local moveAndFade = CCSpawn:createWithTwoActions(moveTo,fadeSeq)
            local moveEndCall = CCCallFuncN:create(moveEndFunc)
            acArr2:addObject(moveAndFade)
            acArr2:addObject(moveEndCall)
        end

        local fadeIn2 = CCFadeIn:create(effSpeed*75)
        local move2 = CCMoveTo:create(effSpeed*75, CCPointMake(cloudPosCfg[i].x - 50, cloudPosCfg[i].y))
        local spawn2 = G_getActionSpawn({fadeIn2, move2})
        acArr2:addObject(spawn2)
        local delay2 = CCDelayTime:create(75*effSpeed)
        acArr2:addObject(delay2)
        local seq2=CCSequence:create(acArr2)
        cloudSp2:runAction(CCRepeatForever:create(seq2))

        -- 第三部分
        local cloudSp3 = CCSprite:createWithSpriteFrameName("mainCityEff_cloud.png")
        cloudSp3:setOpacity(0)
        cloudSp3:setAnchorPoint(ccp(0.5, 0.5))
        cloudSp3:setPosition(cloudPosCfg[i])
        cloudSp3:setScale(scaleCfg[i])
        self.cloudEffBatchNode:addChild(cloudSp3, 2)

        local acArr3 = CCArray:create()
        local fadeIn3 = CCFadeIn:create(effSpeed*75)
        local move3 = CCMoveBy:create(effSpeed*75, CCPointMake(-50, 0))
        local spawn3 = G_getActionSpawn({fadeIn3, move3})
        local delay3 = CCDelayTime:create((1500-75)*effSpeed)
        acArr3:addObject(delay3)
        acArr3:addObject(spawn3)
        local function moveEndFunc3()
            if cloudSp3 and tolua.cast(cloudSp3, "LuaCCSprite") then
                cloudSp3:setPosition(cloudPosCfg[i])
                cloudSp3:setOpacity(0)
            end
        end
        local moveEnd3 = CCCallFuncN:create(moveEndFunc3)
        acArr3:addObject(moveEnd3)

        local seq3=CCSequence:create(acArr3)
        cloudSp3:runAction(CCRepeatForever:create(seq3))
    end
end

-- 小车路线1动画
function portScene:showCarMove1()
    if self.carEffBatchNode == nil or tolua.cast(self.carEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local delayCfg1 = {0, 550*effSpeed}
    local carTb = {}
    local keyTb = {0, 1, 2, 3, 4, 5, 7, 8, 12, 13, 14, 15, 17, 18, 19, 21, 22, 24, 29}
    for k=1, #keyTb, 1 do
        carTb["car"..keyTb[k]] = G_addSp(self.carEffBatchNode, ccp(-100, -100) , "mianCityEff_car_"..keyTb[k]..".png", {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})
    end
    for i = 1, #delayCfg1, 1 do
        local acArr = CCArray:create()
        local moveDelay = CCDelayTime:create(delayCfg1[i])
        acArr:addObject(moveDelay)
        
        local moveSeq = G_getActionSequence(
            {
                CCMoveTo:create(15*effSpeed, ccp(709, 2048-214)),
                CCMoveTo:create(35*effSpeed, ccp(744.5, 2048-230.5)),
                CCMoveTo:create(39*effSpeed, ccp(855.5, 2048-286)),
                CCMoveTo:create(8*effSpeed, ccp(886.5, 2048-306.5)),
                CCMoveTo:create(8*effSpeed, ccp(925.5, 2048-341.5)),
                CCMoveTo:create(11*effSpeed, ccp(1006.5, 2048-396)),
            }
        )

        local fadeIn = CCFadeIn:create(15*effSpeed)
        local spawnArr = CCArray:create()
        spawnArr:addObject(moveSeq)
        spawnArr:addObject(fadeIn)

        local function totalMoveEnd()
            carTb.car19:setRotationY(180)
        end

        -- 第27段
        local function stage26moveEnd()
            carTb.car12:setOpacity(0)

            carTb.car19:setPosition(ccp(1193, 2048-639.5))
            carTb.car19:setOpacity(255)
            carTb.car19:setRotationY(180)

            local acArr = CCArray:create()
            local moveSeq = G_getActionSequence(
                {
                    CCMoveTo:create(24*effSpeed, ccp(1017.5, 2048-556.5)),
                    CCMoveTo:create(15*effSpeed, ccp(929, 2048-493.5)),
                    CCMoveTo:create(11*effSpeed, ccp(856.5, 2048-460)),
                    CCFadeOut:create(14*effSpeed),
                    CCCallFuncN:create(totalMoveEnd)
                }
            )
            carTb.car19:runAction(moveSeq)
        end

        -- 第26段
        local function stage25moveEnd()
            carTb.car14:setOpacity(0)
            carTb.car12:setPosition(ccp(1197.5, 2048-638.5))
            carTb.car12:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage26moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car12:runAction(seq)
        end


        -- 第25段
        local function stage24moveEnd()
            carTb.car15:setOpacity(0)
            carTb.car14:setPosition(ccp(1205, 2048-637))
            carTb.car14:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage25moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car14:runAction(seq)
        end

        -- 第24段
        local function stage23moveEnd()
            carTb.car1:setOpacity(0)
            carTb.car15:setPosition(ccp(1210, 2048-637))
            carTb.car15:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage24moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car15:runAction(seq)
        end

        -- 第23段
        local function stage22moveEnd()
            carTb.car2:setOpacity(0)
            carTb.car1:setPosition(ccp(1260, 2048-614))
            carTb.car1:setOpacity(255)
            local move = CCMoveTo:create(14*effSpeed, ccp(1219.5, 2048-634))
            local moveEnd = CCCallFuncN:create(stage23moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car1:runAction(seq)
        end

        -- 第22段
        local function stage21moveEnd()
            carTb.car3:setOpacity(0)
            carTb.car2:setPosition(ccp(1264.5, 2048-609))
            carTb.car2:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage22moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car2:runAction(seq)
        end

        -- 第21段
        local function stage20moveEnd()
            carTb.car17:setOpacity(0)
            carTb.car3:setPosition(ccp(1266, 2048-608))
            carTb.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage21moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car3:runAction(seq)
        end

        -- 第20段
        local function stage19moveEnd()
            carTb.car3:setOpacity(0)
            carTb.car17:setPosition(ccp(1266.5, 2048-557.5))
            carTb.car17:setOpacity(255)
            local move = CCMoveTo:create(18*effSpeed, ccp(1267.5, 2048-610))
            local moveEnd = CCCallFuncN:create(stage20moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car17:runAction(seq)
        end

        -- 第19段
        local function stage18moveEnd()
            carTb.car2:setOpacity(0)
            carTb.car3:setPosition(ccp(1268.5, 2048-541.5))
            carTb.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage19moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car3:runAction(seq)
        end

        -- 第18段
        local function stage17moveEnd()
            carTb.car1:setOpacity(0)
            carTb.car2:setPosition(ccp(1274.5, 2048-535))
            carTb.car2:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage18moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car2:runAction(seq)
        end

        -- 第17段
        local function stage16moveEnd()
            carTb.car0:setOpacity(0)
            carTb.car1:setPosition(ccp(1279.5, 2048-528.5))
            carTb.car1:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage17moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car1:runAction(seq)
        end

        -- 第16段
        local function stage15moveEnd()
            carTb.car1:setOpacity(0)
            carTb.car0:setPosition(ccp(1377, 2048-477))
            carTb.car0:setOpacity(255)
            local move = CCMoveTo:create(29*effSpeed, ccp(1282.5, 2048-526.5))
            local moveEnd = CCCallFuncN:create(stage16moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car0:runAction(seq)
        end
        
        -- 第15段
        local function stage14moveEnd()
            carTb.car2:setOpacity(0)
            carTb.car1:setPosition(ccp(1381.5, 2048-473.5))
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage15moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car1:runAction(seq)
        end

        -- 第14段
        local function stage13moveEnd()
            carTb.car3:setOpacity(0)
            carTb.car2:setPosition(ccp(1382, 2048-471))
            carTb.car2:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage14moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car2:runAction(seq)
        end

        -- 第13段
        local function stage12moveEnd()
            carTb.car17:setOpacity(0)
            carTb.car3:setPosition(ccp(1387.5, 2048-464.5))
            carTb.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage13moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car3:runAction(seq)
        end

        -- 第12段
        local function stage11moveEnd()
            carTb.car4:setOpacity(0)
            carTb.car17:setPosition(ccp(1385.5, 2048-386))
            carTb.car17:setOpacity(255)
            local move = CCMoveTo:create(33*effSpeed, ccp(1387.5, 2048-467.5))
            local moveEnd = CCCallFuncN:create(stage12moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car17:runAction(seq) 
        end

        -- 第11段
        local function stage10moveEnd()
            carTb.car5:setOpacity(0)
            carTb.car4:setPosition(ccp(1384, 2048-373))
            carTb.car4:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage11moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car4:runAction(seq) 
        end

        -- 第10段
        local function stage9moveEnd()
            carTb.car29:setOpacity(0)
            carTb.car29:setRotationY(180)

            carTb.car5:setPosition(ccp(1378, 2048-366.5))
            carTb.car5:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage10moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car5:runAction(seq) 
        end

        -- 第9段
        local function stage8moveEnd()
            carTb.car22:setOpacity(0)
            carTb.car22:setRotationY(180)

            carTb.car29:setPosition(ccp(1263.5, 2048-309.5))
            carTb.car29:setOpacity(255)
            carTb.car29:setRotationY(180)
            local moveArr = CCArray:create()
            
            local move = CCMoveTo:create(48*effSpeed, ccp(1372.5, 2048-361))
            local moveEnd = CCCallFuncN:create(stage9moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car29:runAction(seq)
        end

        -- 第8段
        local function stage7moveEnd()
            carTb.car21:setOpacity(0)
            carTb.car21:setRotationY(180)
            carTb.car22:setPosition(ccp(1254.5, 2048-306))
            carTb.car22:setOpacity(255)
            carTb.car22:setRotationY(180)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage8moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car22:runAction(seq) 
        end

        -- 第7段
        local function stage6moveEnd()
            carTb.car7:setOpacity(0)
            carTb.car21:setPosition(ccp(1242, 2048-305))
            carTb.car21:setOpacity(255)
            carTb.car21:setRotationY(180)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage7moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car21:runAction(seq) 
        end

        -- 第6段
        local function stage5moveEnd()
            carTb.car8:setOpacity(0)
            carTb.car7:setPosition(ccp(1228, 2048-305))
            carTb.car7:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage6moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car7:runAction(seq) 
        end

        -- 第5段
        local function stage4moveEnd()
            carTb.car7:setOpacity(0)
            carTb.car8:setPosition(ccp(1034, 2048-399))
            carTb.car8:setOpacity(255)
            local move = CCMoveTo:create(58*effSpeed, ccp(1220.5, 2048-305))
            local moveEnd = CCCallFuncN:create(stage5moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car8:runAction(seq) 
        end

        -- 第4段
        local function stage3moveEnd()
            carTb.car13:setOpacity(0)
            carTb.car13:setRotationY(180)
            carTb.car7:setPosition(ccp(1029.5, 2048-399))
            carTb.car7:setOpacity(255)
            local delay = CCDelayTime:create(3*effSpeed)
            local dealyEnd = CCCallFuncN:create(stage4moveEnd)

            local seq = CCSequence:createWithTwoActions(delay, dealyEnd)
            carTb.car7:runAction(seq) 
        end

        -- 第3段
        local function stage2moveEnd()
            carTb.car21:setOpacity(0)
            carTb.car21:setRotationY(180)

            carTb.car13:setPosition(ccp(1022.5, 2048-399))
            carTb.car13:setOpacity(255)
            carTb.car13:setRotationY(180)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage3moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car13:runAction(seq) 
        end
        -- 第2段
        local function stage1moveEnd()
            carTb.car18:setOpacity(0)
            carTb.car18:setRotationY(180)

            carTb.car21:setPosition(ccp(1016, 2048-399))
            carTb.car21:setOpacity(255)
            carTb.car21:setRotationY(180)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage2moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb.car21:runAction(seq) 
        end

        local function showCar()
            carTb.car18:setPosition(ccp(694, 2048-207))
            carTb.car18:setRotationY(180)
        end
        local moveAndRotation = CCSpawn:create(spawnArr)
        acArr:addObject(CCCallFuncN:create(showCar))
        acArr:addObject(moveAndRotation)
        acArr:addObject(CCCallFuncN:create(stage1moveEnd))
        acArr:addObject(CCDelayTime:create(effSpeed*(1500-477)))

        local seq = CCSequence:create(acArr)
        carTb.car18:runAction(CCRepeatForever:create(seq))
    end
end

-- 小车路线2动画
function portScene:showCarMove2()
    if self.carEffBatchNode == nil or tolua.cast(self.carEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local delayCfg2 = {100*effSpeed, 600*effSpeed, 1000*effSpeed}
    local carTb2 = {}
    local keyTb = {2, 3, 4, 15, 18}
    for k=1, #keyTb, 1 do
        carTb2["car"..keyTb[k]] = G_addSp(self.carEffBatchNode, ccp(-100, -100) , "mianCityEff_car_"..keyTb[k]..".png", {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})
    end

    for i = 1, #delayCfg2, 1 do
        -- 第5段
        local function stage4moveEnd()
            carTb2.car2:setOpacity(0)

            carTb2.car15:setPosition(ccp(538, 2048-327.5))
            carTb2.car15:setOpacity(255)
            local move = CCMoveTo:create(130*effSpeed, ccp(13, 2048-591))
            local fadeOut = CCFadeOut:create(10*effSpeed)

            local acArrEnd = CCArray:create()
            acArrEnd:addObject(move)
            acArrEnd:addObject(fadeOut)

            local seq = CCSequence:create(acArrEnd)
            carTb2.car15:runAction(seq)
        end

        -- 第4段
        local function stage3moveEnd()
            carTb2.car3:setOpacity(0)

            carTb2.car2:setPosition(ccp(545, 2048-320))
            carTb2.car2:setOpacity(255)
            local delay = CCDelayTime:create(3*effSpeed)
            local dealyEnd = CCCallFuncN:create(stage4moveEnd)

            local seq = CCSequence:createWithTwoActions(delay, dealyEnd)
            carTb2.car2:runAction(seq) 
        end

        -- 第3段
        local function stage2moveEnd()
            carTb2.car4:setOpacity(0)

            carTb2.car3:setPosition(ccp(550.5, 2048-316))
            carTb2.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage3moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb2.car3:runAction(seq) 
        end
        -- 第2段
        local function stage1moveEnd()
            carTb2.car18:setOpacity(0)
            carTb2.car18:setRotationY(180) 

            carTb2.car4:setPosition(ccp(550.5, 2048-306.5))
            carTb2.car4:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage2moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb2.car4:runAction(seq) 
        end

        local function showCar()
            carTb2.car18:setPosition(ccp(534, 2048-291.5))
            carTb2.car18:setOpacity(255)
            carTb2.car18:setRotationY(180)
        end
        local acArr = CCArray:create()
        local showFunc = CCCallFuncN:create(showCar)
        local moveDelay = CCDelayTime:create(delayCfg2[i])
        local move = CCMoveTo:create(18*effSpeed, ccp(548.5, 2048-298.5))
        local moveEnd = CCCallFuncN:create(stage1moveEnd)
        local moveDelay_route2 = CCDelayTime:create(effSpeed*(1500-161))
        acArr:addObject(moveDelay)
        acArr:addObject(showFunc)
        acArr:addObject(move)
        acArr:addObject(moveEnd)
        acArr:addObject(moveDelay_route2)

        local seq = CCSequence:create(acArr)

        carTb2.car18:runAction(CCRepeatForever:create(seq))
    end
end

-- 小车路线3动画
function portScene:showCarMove3()
    if self.carEffBatchNode == nil or tolua.cast(self.carEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local delayCfg3 = {480*effSpeed, 1050*effSpeed}
    local carTb3 = {}
    local keyTb = {0, 2, 3, 4, 15, 18}
    for k=1, #keyTb, 1 do
        carTb3["car"..keyTb[k]] = G_addSp(self.carEffBatchNode, ccp(-100, -100) , "mianCityEff_car_"..keyTb[k]..".png", {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})
    end

    for i = 1, #delayCfg3, 1 do
        -- 第13段
        local function stage12moveEnd()
            carTb3.car3:setOpacity(0)

            carTb3.car0:setPosition(ccp(489, 2048-986))
            carTb3.car0:setOpacity(255)
            local acArrEnd = CCArray:create()
            local lastMove = CCMoveTo:create(150*effSpeed, ccp(14.5, 2048-1222.5))
            local fadeOut = CCFadeOut:create(6*effSpeed)
            acArrEnd:addObject(lastMove)
            acArrEnd:addObject(fadeOut)

            local seq = CCSequence:create(acArrEnd)
            carTb3.car0:runAction(seq) 
        end 

        -- 第12段
        local function stage11moveEnd()
            carTb3.car3:setOpacity(0)

            carTb3.car3:setPosition(ccp(499, 2048-979.5))
            carTb3.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage12moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car3:runAction(seq) 
        end 


        -- 第11段
        local function stage10moveEnd()
            carTb3.car4:setOpacity(0)

            carTb3.car3:setPosition(ccp(500.5, 2048-973.5))
            carTb3.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage11moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car3:runAction(seq) 
        end 

        -- 第10段
        local function stage9moveEnd()
            carTb3.car15:setOpacity(0)
            carTb3.car15:setRotationY(180)

            carTb3.car4:setPosition(ccp(500.5, 2048-965.5))
            carTb3.car4:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage10moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car4:runAction(seq) 
        end  

        -- 第9段
        local function stage8moveEnd()
            carTb3.car4:setOpacity(0)

            carTb3.car15:setPosition(ccp(413, 2048-919))
            carTb3.car15:setRotationY(180)
            carTb3.car15:setOpacity(255)
            local move = CCMoveTo:create(25*effSpeed, ccp(485, 2048-953.5))
            local moveEnd = CCCallFuncN:create(stage9moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car15:runAction(seq) 
        end      

        -- 第8段
        local function stage7moveEnd()
            carTb3.car3:setOpacity(0)

            carTb3.car4:setPosition(ccp(399.5, 2048-909))
            carTb3.car4:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage8moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car4:runAction(seq) 
        end

        -- 第7段
        local function stage6moveEnd()
            carTb3.car2:setOpacity(0)

            carTb3.car3:setPosition(ccp(396.5, 2048-901.5))
            carTb3.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage7moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car3:runAction(seq) 
        end

        -- 第6段
        local function stage5moveEnd()
            carTb3.car0:setOpacity(0)

            carTb3.car2:setPosition(ccp(397, 2048-891))
            carTb3.car2:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage6moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car2:runAction(seq) 
        end

        -- 第5段
        local function stage4moveEnd()
            carTb3.car2:setOpacity(0)

            carTb3.car0:setPosition(ccp(1007.5, 2048-580.5))
            carTb3.car0:setOpacity(255)
            local move = CCMoveTo:create(170*effSpeed, ccp(399, 2048-887))
            local moveEnd = CCCallFuncN:create(stage5moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car0:runAction(seq) 
        end

        -- 第4段
        local function stage3moveEnd()
            carTb3.car3:setOpacity(0)

            carTb3.car2:setPosition(ccp(1012.5, 2048-575.5))
            carTb3.car2:setOpacity(255)
            local delay = CCDelayTime:create(3*effSpeed)
            local dealyEnd = CCCallFuncN:create(stage4moveEnd)

            local seq = CCSequence:createWithTwoActions(delay, dealyEnd)
            carTb3.car2:runAction(seq) 
        end

        -- 第3段
        local function stage2moveEnd()
            carTb3.car4:setOpacity(0)

            carTb3.car3:setPosition(ccp(1017.5, 2048-571))
            carTb3.car3:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage3moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car3:runAction(seq) 
        end

        -- 第2段
        local function stage1moveEnd()
            carTb3.car18:setOpacity(0)
            carTb3.car18:setRotationY(180) 

            carTb3.car4:setPosition(ccp(1019, 2048-564.5))
            carTb3.car4:setOpacity(255)
            local move = CCDelayTime:create(3*effSpeed)
            local moveEnd = CCCallFuncN:create(stage2moveEnd)

            local seq = CCSequence:createWithTwoActions(move, moveEnd)
            carTb3.car4:runAction(seq) 
        end

        -- 第1段
        local function showCar()
            carTb3.car18:setPosition(ccp(854.5, 2048-462.5))
            carTb3.car18:setOpacity(0)
            carTb3.car18:setRotationY(180)
        end
        local acArr = CCArray:create()
        local showFunc = CCCallFuncN:create(showCar)
        local moveDelay = CCDelayTime:create(delayCfg3[i])
        acArr:addObject(moveDelay)
        acArr:addObject(showFunc)

        local spawnArr = CCArray:create()
        local moveSeq = G_getActionSequence(
            {
                CCMoveTo:create(30*effSpeed, ccp(956, 2048-510.5)),
                CCMoveTo:create(19*effSpeed, ccp(1016, 2048-556.5)),
            }
        )
        local fadeIn = CCFadeIn:create(15*effSpeed)
        spawnArr:addObject(moveSeq)
        spawnArr:addObject(fadeIn)
        local moveAndFade = CCSpawn:create(spawnArr)
        acArr:addObject(moveAndFade)

        local moveEnd = CCCallFuncN:create(stage1moveEnd)
        local moveDelay_route3 = CCDelayTime:create(effSpeed*(1500-440))
        acArr:addObject(moveEnd)
        acArr:addObject(moveDelay_route3)
        local seq = CCSequence:create(acArr)
        carTb3.car18:runAction(CCRepeatForever:create(seq))
    end
end

-- 小车路线4动画  18、29、30、31=15； 19、20、28=8；21、22、23=14；24、25、26、27=13；
function portScene:showCarMove4()
    if self.carEffBatchNode == nil or tolua.cast(self.carEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local delayCfg4 = {50*effSpeed, 592*effSpeed}
    local carTb4 = {}
    local keyTb = {0, 1, 2, 3, 4, 5, 7, 8, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31}
    for k=1, #keyTb, 1 do
        carTb4["car"..keyTb[k]] = G_addSp(self.carEffBatchNode, ccp(-100, -100) , "mianCityEff_car_"..keyTb[k]..".png", {anchorCcp=ccp(0.5,0.5), childNum=1, opacity=0})
    end

    for i = 1, #delayCfg4, 1 do
        -- 第54段
        local function stage53moveEnd()
            carTb4.car12:setOpacity(0)

            carTb4.car28:setPosition(ccp(1193, 2048-639.5))
            carTb4.car28:setOpacity(255)
            carTb4.car28:setRotationY(180)

            local function move4EndFunc()
                carTb4.car28:setRotationY(180)
            end

            local move4Seq = G_getActionSequence(
                {
                    CCMoveTo:create(24*effSpeed, ccp(1017.5, 2048-556.5)),
                    CCMoveTo:create(15*effSpeed, ccp(929, 2048-493.5)),
                    CCMoveTo:create(11*effSpeed, ccp(856.5, 2048-460)),
                    CCFadeOut:create(15*effSpeed),
                    CCCallFuncN:create(move4EndFunc)
                }
            )
            carTb4.car28:runAction(move4Seq) 
        end

        -- 第53段
        local function stage52moveEnd()
            carTb4.car14:setOpacity(0)

            carTb4.car12:setPosition(ccp(1197.5, 2048-638.5))
            carTb4.car12:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage53moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car12:runAction(seq) 
        end

        -- 第52段
        local function stage51moveEnd()
            carTb4.car15:setOpacity(0)

            carTb4.car14:setPosition(ccp(1205, 2048-637))
            carTb4.car14:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage52moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car14:runAction(seq) 
        end

        -- 第51段
        local function stage50moveEnd()
            carTb4.car1:setOpacity(0)

            carTb4.car15:setPosition(ccp(1210, 2048-637))
            carTb4.car15:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage51moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car15:runAction(seq) 
        end

        -- 第50段
        local function stage49moveEnd()
            carTb4.car2:setOpacity(0)

            carTb4.car1:setPosition(ccp(1260, 2048-614))
            carTb4.car1:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage50moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(14*effSpeed, ccp(1219.5, 2048-634)), moveEnd})
            carTb4.car1:runAction(seq) 
        end

        -- 第49段
        local function stage48moveEnd()
            carTb4.car3:setOpacity(0)

            carTb4.car2:setPosition(ccp(1264.5, 2048-609))
            carTb4.car2:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage49moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car2:runAction(seq) 
        end

        -- 第48段
        local function stage47moveEnd()
            carTb4.car17:setOpacity(0)

            carTb4.car3:setPosition(ccp(1266, 2048-608))
            carTb4.car3:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage48moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car3:runAction(seq) 
        end

        -- 第47段
        local function stage46moveEnd()
            carTb4.car3:setOpacity(0)

            carTb4.car17:setPosition(ccp(1266.5, 2048-557.5))
            carTb4.car17:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage47moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(18*effSpeed, ccp(1267.5, 2048-610)), moveEnd})
            carTb4.car17:runAction(seq) 
        end

        -- 第46段
        local function stage45moveEnd()
            carTb4.car2:setOpacity(0)

            carTb4.car3:setPosition(ccp(1268.5, 2048-541.5))
            carTb4.car3:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage46moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car3:runAction(seq) 
        end

        -- 第45段
        local function stage44moveEnd()
            carTb4.car1:setOpacity(0)

            carTb4.car2:setPosition(ccp(1274.5, 2048-535))
            carTb4.car2:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage45moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car2:runAction(seq) 
        end

        -- 第44段
        local function stage43moveEnd()
            carTb4.car0:setOpacity(0)

            carTb4.car1:setPosition(ccp(1279.5, 2048-528.5))
            carTb4.car1:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage44moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car1:runAction(seq) 
        end

        -- 第43段
        local function stage42moveEnd()
            carTb4.car14:setOpacity(0)

            carTb4.car0:setPosition(ccp(1298, 2048-516.5))
            carTb4.car0:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage43moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(12*effSpeed, ccp(1282.5, 2048-526.5)), moveEnd})
            carTb4.car0:runAction(seq) 
        end

        -- 第42段
        local function stage41moveEnd()
            carTb4.car13:setOpacity(0)

            carTb4.car14:setPosition(ccp(1314, 2048-513))
            carTb4.car14:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage42moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car14:runAction(seq) 
        end

        -- 第41段
        local function stage40moveEnd()
            carTb4.car12:setOpacity(0)

            carTb4.car13:setPosition(ccp(1331.5, 2048-510))
            carTb4.car13:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage41moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car13:runAction(seq) 
        end

        -- 第40段
        local function stage39moveEnd()
            carTb4.car20:setOpacity(0)
            carTb4.car20:setRotationY(180)

            carTb4.car12:setPosition(ccp(1353, 2048-512.5))
            carTb4.car12:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage40moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car12:runAction(seq) 
        end

        -- 第39段
        local function stage38moveEnd()
            carTb4.car10:setOpacity(0)

            carTb4.car20:setPosition(ccp(1587.5, 2048-619.5))
            carTb4.car20:setOpacity(255)
            carTb4.car20:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage39moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(47*effSpeed, ccp(1380.5, 2048-521.5)), moveEnd})
            carTb4.car20:runAction(seq) 
        end

        -- 第38段
        local function stage37moveEnd()
            carTb4.car16:setOpacity(0)
            carTb4.car10:setPosition(ccp(1587.5, 2048-626.5))
            carTb4.car10:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage38moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car10:runAction(seq) 
        end

        -- 第37段
        local function stage36moveEnd()
            carTb4.car10:setOpacity(0)

            carTb4.car16:setPosition(ccp(1595, 2048-788))
            carTb4.car16:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage37moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(44*effSpeed, ccp(1592, 2048-644)), moveEnd})
            carTb4.car16:runAction(seq) 
        end

        -- 第36段
        local function stage35moveEnd()
            carTb4.car19:setOpacity(0)
            carTb4.car19:setRotationY(180)

            carTb4.car10:setPosition(ccp(1604, 2048-798))
            carTb4.car10:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage36moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car10:runAction(seq) 
        end

        -- 第35段
        local function stage34moveEnd()
            carTb4.car11:setOpacity(0)

            carTb4.car19:setPosition(ccp(1808, 2048-897.5))
            carTb4.car19:setOpacity(255)
            carTb4.car19:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage35moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(45*effSpeed, ccp(1627, 2048-811)), moveEnd})
            carTb4.car19:runAction(seq) 
        end

        -- 第34段
        local function stage33moveEnd()
            carTb4.car12:setOpacity(0)

            carTb4.car11:setPosition(ccp(1817.5, 2048-901))
            carTb4.car11:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage34moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car11:runAction(seq) 
        end

        -- 第33段
        local function stage32moveEnd()
            carTb4.car13:setOpacity(0)

            carTb4.car12:setPosition(ccp(1830, 2048-899.5))
            carTb4.car12:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage33moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car12:runAction(seq) 
        end

        -- 第32段
        local function stage31moveEnd()
            carTb4.car0:setOpacity(0)

            carTb4.car13:setPosition(ccp(1843, 2048-899))
            carTb4.car13:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage32moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car13:runAction(seq) 
        end

        -- 第31段
        local function stage30moveEnd()
            carTb4.car2:setOpacity(0)

            carTb4.car0:setPosition(ccp(2170, 2048-736))
            carTb4.car0:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage31moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(59*effSpeed, ccp(1858.5, 2048-895.5)), moveEnd})
            carTb4.car0:runAction(seq) 
        end

        -- 第30段
        local function stage29moveEnd()
            carTb4.car3:setOpacity(0)

            carTb4.car2:setPosition(ccp(2175.5, 2048-729.5))
            carTb4.car2:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage30moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car2:runAction(seq) 
        end

        -- 第29段
        local function stage28moveEnd()
            carTb4.car4:setOpacity(0)

            carTb4.car3:setPosition(ccp(2178, 2048-719))
            carTb4.car3:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage29moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car3:runAction(seq) 
        end

        -- 第28段
        local function stage27moveEnd()
            carTb4.car31:setOpacity(0)
            carTb4.car31:setRotationY(180)

            carTb4.car4:setPosition(ccp(2174, 2048-712))
            carTb4.car4:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage28moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car4:runAction(seq) 
        end

        -- 第27段
        local function stage26moveEnd()
            carTb4.car12:setOpacity(0)

            carTb4.car31:setPosition(ccp(1832, 2048-548))
            carTb4.car31:setOpacity(255)
            carTb4.car31:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage27moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(69*effSpeed, ccp(2171, 2048-705.5)), moveEnd})
            carTb4.car31:runAction(seq) 
        end

        -- 第26段
        local function stage25moveEnd()
            carTb4.car24:setOpacity(0)
            carTb4.car24:setRotationY(180)

            carTb4.car12:setPosition(ccp(1817, 2048-545.5))
            carTb4.car12:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage26moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car12:runAction(seq) 
        end

        -- 第25段
        local function stage24moveEnd()
            carTb4.car7:setOpacity(0)

            carTb4.car24:setPosition(ccp(1800.5, 2048-543.5))
            carTb4.car24:setOpacity(255)
            carTb4.car24:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage25moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car24:runAction(seq) 
        end

        -- 第24段
        local function stage23moveEnd()
            carTb4.car8:setOpacity(0)

            carTb4.car7:setPosition(ccp(1779.5, 2048-544.5))
            carTb4.car7:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage24moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car7:runAction(seq) 
        end

        -- 第23段
        local function stage22moveEnd()
            carTb4.car7:setOpacity(0)

            carTb4.car8:setPosition(ccp(1620, 2048-620.5))
            carTb4.car8:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage23moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(39*effSpeed, ccp(1759, 2048-551.5)), moveEnd})
            carTb4.car8:runAction(seq) 
        end

        -- 第22段
        local function stage21moveEnd()
            carTb4.car25:setOpacity(0)
            carTb4.car25:setRotationY(180)

            carTb4.car7:setPosition(ccp(1611.5, 2048-619.5))
            carTb4.car7:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage22moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car7:runAction(seq) 
        end

        -- 第21段
        local function stage20moveEnd()
            carTb4.car21:setOpacity(0)
            carTb4.car21:setRotationY(180)

            carTb4.car25:setPosition(ccp(1602, 2048-619))
            carTb4.car25:setRotationY(180)
            carTb4.car25:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage21moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car25:runAction(seq) 
        end

        -- 第20段
        local function stage19moveEnd()
            carTb4.car30:setOpacity(0)
            carTb4.car30:setRotationY(180)

            carTb4.car21:setPosition(ccp(1595.5, 2048-619))
            carTb4.car21:setRotationY(180)
            carTb4.car21:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage20moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car21:runAction(seq) 
        end

        -- 第19段
        local function stage18moveEnd()
            carTb4.car4:setOpacity(0)

            carTb4.car30:setPosition(ccp(1386, 2048-521))
            carTb4.car30:setRotationY(180)
            carTb4.car30:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage19moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(49*effSpeed, ccp(1587.5, 2048-615)), moveEnd})
            carTb4.car30:runAction(seq) 
        end

        -- 第18段
        local function stage17moveEnd()
            carTb4.car3:setOpacity(0)

            carTb4.car4:setPosition(ccp(1368, 2048-502))
            carTb4.car4:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage18moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car4:runAction(seq) 
        end

        -- 第17段
        local function stage16moveEnd()
            carTb4.car2:setOpacity(0)

            carTb4.car3:setPosition(ccp(1365, 2048-494.5))
            carTb4.car3:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage17moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car3:runAction(seq) 
        end

        -- 第16段
        local function stage15moveEnd()
            carTb4.car1:setOpacity(0)

            carTb4.car2:setPosition(ccp(1365.5, 2048-484))
            carTb4.car2:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage16moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car2:runAction(seq) 
        end

        -- 第15段
        local function stage14moveEnd()
            carTb4.car2:setOpacity(0)

            carTb4.car1:setPosition(ccp(1375.5, 2048-476.5))
            carTb4.car1:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage15moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car1:runAction(seq) 
        end

        -- 第14段
        local function stage13moveEnd()
            carTb4.car3:setOpacity(0)

            carTb4.car2:setPosition(ccp(1382, 2048-471))
            carTb4.car2:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage14moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car2:runAction(seq) 
        end

        -- 第13段
        local function stage12moveEnd()
            carTb4.car17:setOpacity(0)

            carTb4.car3:setPosition(ccp(1387.5, 2048-464.5))
            carTb4.car3:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage13moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car3:runAction(seq) 
        end

        -- 第12段
        local function stage11moveEnd()
            carTb4.car4:setOpacity(0)

            carTb4.car17:setPosition(ccp(1385.5, 2048-386))
            carTb4.car17:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage12moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(33*effSpeed, ccp(1387.5, 2048-467.5)), moveEnd})
            carTb4.car17:runAction(seq) 
        end

        -- 第11段
        local function stage10moveEnd()
            carTb4.car5:setOpacity(0)

            carTb4.car4:setPosition(ccp(1384, 2048-373))
            carTb4.car4:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage11moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car4:runAction(seq) 
        end

        -- 第10段
        local function stage9moveEnd()
            carTb4.car29:setOpacity(0)
            carTb4.car29:setRotationY(180)

            carTb4.car5:setPosition(ccp(1378, 2048-366.5))
            carTb4.car5:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage10moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car5:runAction(seq) 
        end

        -- 第9段
        local function stage8moveEnd()
            carTb4.car22:setOpacity(0)
            carTb4.car22:setRotationY(180)

            carTb4.car29:setPosition(ccp(1263.5, 2048-309.5))
            carTb4.car29:setOpacity(255)
            carTb4.car29:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage9moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(48*effSpeed, ccp(1372.5, 2048-361)), moveEnd})
            carTb4.car29:runAction(seq) 
        end

        -- 第8段
        local function stage7moveEnd()
            carTb4.car26:setOpacity(0)
            carTb4.car26:setRotationY(180)

            carTb4.car22:setPosition(ccp(1254.5, 2048-306))
            carTb4.car22:setOpacity(255)
            carTb4.car22:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage8moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car22:runAction(seq) 
        end

        -- 第7段
        local function stage6moveEnd()
            carTb4.car7:setOpacity(0)

            carTb4.car26:setPosition(ccp(1242, 2048-305))
            carTb4.car26:setOpacity(255)
            carTb4.car26:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage7moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car26:runAction(seq) 
        end

        -- 第6段
        local function stage5moveEnd()
            carTb4.car8:setOpacity(0)

            carTb4.car7:setPosition(ccp(1228, 2048-305))
            carTb4.car7:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage6moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car7:runAction(seq) 
        end

        -- 第5段
        local function stage4moveEnd()
            carTb4.car7:setOpacity(0)

            carTb4.car8:setPosition(ccp(1034, 2048-399))
            carTb4.car8:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage5moveEnd)
            local seq = G_getActionSequence({CCMoveTo:create(58*effSpeed, ccp(1220.5, 2048-305)), moveEnd})
            carTb4.car8:runAction(seq) 
        end

        -- 第4段
        local function stage3moveEnd()
            carTb4.car27:setOpacity(0)
            carTb4.car27:setRotationY(180) 

            carTb4.car7:setPosition(ccp(1029.5, 2048-399))
            carTb4.car7:setOpacity(255)
            local moveEnd = CCCallFuncN:create(stage4moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car7:runAction(seq) 
        end

        -- 第3段
        local function stage2moveEnd()
            carTb4.car23:setOpacity(0)
            carTb4.car23:setRotationY(180) 

            carTb4.car27:setPosition(ccp(1022.5, 2048-399))
            carTb4.car27:setOpacity(255)
            carTb4.car27:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage3moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car27:runAction(seq) 
        end

        -- 第2段
        local function stage1moveEnd()
            carTb4.car18:setOpacity(0)
            carTb4.car18:setRotationY(180) 

            carTb4.car23:setPosition(ccp(1016, 2048-399))
            carTb4.car23:setOpacity(255)
            carTb4.car23:setRotationY(180)
            local moveEnd = CCCallFuncN:create(stage2moveEnd)
            local seq = G_getActionSequence({CCDelayTime:create(3*effSpeed), moveEnd})
            carTb4.car23:runAction(seq) 
        end

        -- 第1段
        local function showCar()
            carTb4.car18:setPosition(ccp(694, 2048-207))
            carTb4.car18:setOpacity(0)
            carTb4.car18:setRotationY(180)
        end
        local acArr = CCArray:create()
        local showFunc = CCCallFuncN:create(showCar)
        local moveDelay = CCDelayTime:create(delayCfg4[i])
        acArr:addObject(moveDelay)
        acArr:addObject(showFunc)

        local spawnArr = CCArray:create()
        local moveSeq = G_getActionSequence(
            {
                CCMoveTo:create(15*effSpeed, ccp(709, 2048-214)),
                CCMoveTo:create(35*effSpeed, ccp(744.5, 2048-230.5)),
                CCMoveTo:create(39*effSpeed, ccp(855.5, 2048-286)),
                CCMoveTo:create(8*effSpeed, ccp(886.5, 2048-306.5)),
                CCMoveTo:create(8*effSpeed, ccp(925.5, 2048-341.5)),
                CCMoveTo:create(11*effSpeed, ccp(1006.5, 2048-396)),
            }
        )
        local fadeIn = CCFadeIn:create(15*effSpeed)
        spawnArr:addObject(moveSeq)
        spawnArr:addObject(fadeIn)
        local moveAndFade = CCSpawn:create(spawnArr)
        acArr:addObject(moveAndFade)

        local moveEnd = CCCallFuncN:create(stage1moveEnd)
        local moveDelay_route4 = CCDelayTime:create(effSpeed*(1500-886))
        acArr:addObject(moveEnd)
        acArr:addObject(moveDelay_route4)
        local seq = CCSequence:create(acArr)
        carTb4.car18:runAction(CCRepeatForever:create(seq))
    end

end

-- 单个海鸥的第一个路径的曲线动画   offsetX -- x轴偏移量 offsetY -- y轴偏移量 showDelay -- 延迟展示的时间
function portScene:showFirstRouteSeagullMove(offsetX, offsetY, showDelay)
    if self.cloudEffBatchNode == nil or tolua.cast(self.cloudEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local keyPoint = {ccp(519.5+offsetX, 2048+13+offsetY), ccp(1112.5+offsetX, 2048-498+offsetY), ccp(-29.5+offsetX, 2048-800+offsetY)}

    -- 第二段运动
    local function showSecondRoute()
        if self.cloudEffBatchNode == nil or tolua.cast(self.cloudEffBatchNode, "CCSpriteBatchNode") == nil then
            do return end
        end
        local seagullSp2=G_addOneEff(self.cloudEffBatchNode, keyPoint[2], 24, "mainCityEff_seagull90_", {anchorCcp=ccp(0.5,0.5), isblend=false, childNum=5001})
        local acArr = CCArray:create()
        local beginPos = keyPoint[2]
        local endPos = keyPoint[3]
        local bezier=ccBezierConfig()
        bezier.endPosition=endPos
        bezier.controlPoint_1=ccp(beginPos.x-200,beginPos.y-280)
        bezier.controlPoint_2=ccp(beginPos.x+300,beginPos.y-200)
        local bezierForward=CCBezierTo:create(effSpeed*650, bezier)
        acArr:addObject(bezierForward)
    
        local function flyEnd()
            if seagullSp2 and tolua.cast(seagullSp2, "CCSprite") then
                seagullSp2:removeAllChildrenWithCleanup(true)
                seagullSp2 = nil
            end
        end
        local flyEndCallFunc=CCCallFunc:create(flyEnd)

        acArr:addObject(flyEndCallFunc)
    
        local seq = CCSequence:create(acArr)
        seagullSp2:runAction(seq)
    end

    -- 第一段运动
    local seagullSp1=G_addOneEff(self.cloudEffBatchNode, keyPoint[1], 24, "mainCityEff_seagull_", {anchorCcp=ccp(0.5,0.5), isblend=false, childNum=5001})
    local acArr1 = CCArray:create()
    local showDelay = CCDelayTime:create(showDelay*effSpeed)
    acArr1:addObject(showDelay)
    local beginPos1 = keyPoint[1]
    local endPos1 = keyPoint[2]
    local bezier1=ccBezierConfig()
    bezier1.endPosition=endPos1
    bezier1.controlPoint_1=ccp(beginPos1.x-200,beginPos1.y-280)
    bezier1.controlPoint_2=ccp(beginPos1.x+300,beginPos1.y-200)
    local bezierForward1=CCBezierTo:create(effSpeed*550, bezier1)
    acArr1:addObject(bezierForward1)

    local function flyEnd()
        -- 还原位置
        seagullSp1:setPosition(keyPoint[1])
        -- 展示第二段运动
        showSecondRoute()
    end
    local delay=CCDelayTime:create(effSpeed*300)
    local flyEndCallFunc=CCCallFunc:create(flyEnd)
    acArr1:addObject(flyEndCallFunc)
    acArr1:addObject(delay)

    local seq = CCSequence:create(acArr1)
    seagullSp1:runAction(CCRepeatForever:create(seq))
end

-- 海鸥第二个路径的曲线动画
function portScene:showSecondRouteSeagullMove(offsetX, offsetY)
    if self.cloudEffBatchNode == nil or tolua.cast(self.cloudEffBatchNode, "CCSpriteBatchNode") == nil then
        do return end
    end
    local effSpeed = 1/30
    local keyPoint = {ccp(3018+offsetX, 2048-908+offsetY), ccp(2170+offsetX, 2048-2022+offsetY), ccp(1698+offsetX, 2048-2112+offsetY)}
    local seagullSp=G_addOneEff(self.cloudEffBatchNode, ccp(-100, -100), 24, "mainCityEff_seagull90_", {anchorCcp=ccp(0.5,0.5), isblend=false, childNum=5001, opacity=0})
    local acArr = CCArray:create()
    local delay = CCDelayTime:create(200*effSpeed)
    acArr:addObject(delay)
    -- 海鸥出现
    local function showSeagull()
        seagullSp:setOpacity(255)
        seagullSp:setPosition(keyPoint[1])
    end
    acArr:addObject(CCCallFunc:create(showSeagull))

    for i=1, 2, 1 do
        local beginPos = keyPoint[i]
        local endPos = keyPoint[i+1]
        local bezier=ccBezierConfig()
        local bezierForward
        if i == 1 then
            bezier.controlPoint_1=ccp(beginPos.x-266,beginPos.y-10)
            bezier.controlPoint_2=ccp(beginPos.x-240,beginPos.y-600)
            bezierForward=CCBezierTo:create(effSpeed*600, bezier)
            acArr:addObject(bezierForward)
        elseif i == 2 then
            -- bezier.controlPoint_1=ccp(beginPos.x-188,beginPos.y-60)
            -- bezier.controlPoint_2=ccp(beginPos.x-282,beginPos.y-10)
            -- bezierForward=CCBezierTo:create(effSpeed*200, bezier)
        end
    end

    local function flyEnd()
        seagullSp:setOpacity(0)
    end
    local flyEndCallFunc=CCCallFunc:create(flyEnd)
    local delay=CCDelayTime:create(effSpeed*500)
    acArr:addObject(flyEndCallFunc)
    acArr:addObject(delay)

    local seq = CCSequence:create(acArr)
    seagullSp:runAction(CCRepeatForever:create(seq))
end

function portScene:showFloater()

    if base.floater ~= 1 or self.clayer == nil or self.sceneSp == nil then
        do
          return
        end
    end

    local floaterTableData = floaterApi:getFloaterTable()
    if floaterTableData == nil then
        floaterTableData = {}
    end
    
    if self.floaterTable ~= nil then
        for k,v in pairs(self.floaterTable) do
            if v ~= nil and type(v) == "table" then
                for kv,vv in pairs(v) do
                    if vv ~= nil then
                       vv:removeFromParentAndCleanup(true)
                       vv = nil
                    end
                end
                v = nil
            end
        end
    end
    self.floaterTable = {}

    for k,v in pairs(floaterTableData) do
        local floaterPosition = ccp(v[1],v[2])

        local p1 = CCParticleSystemQuad:create("public/piaofuwu/1.plist")
        p1:setAnchorPoint(ccp(0.5,0.5))
        p1:setPositionType(kCCPositionTypeGrouped)
        p1:setPosition(floaterPosition)
        self.sceneSp:addChild(p1)
        
        local floaterIcon
        local searchEasterEggVo = activityVoApi:getActivityVo("searchEasterEgg")
        if searchEasterEggVo and activityVoApi:isStart(searchEasterEggVo) == true then
            function iconCallBack(object,fn,tag)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                floaterApi:pickUpFloater(tag)
                guidMgrForTip.lastClickTaskBtnTime = base.serverTime
            end
            if G_isArab() == true then
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("ar/acSearchEasterEgg_ar.plist")
            else
                CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/acSearchEasterEgg.plist")
            end
            floaterIcon = LuaCCSprite:createWithSpriteFrameName("searchEasterEggForFloater.png",iconCallBack)
            floaterIcon:setAnchorPoint(ccp(0.5,0.5))
            floaterIcon:setPosition(ccp(v[1]-2,v[2]+9))
        else
            function iconCallBack(hd,fn,idx)
                if G_checkClickEnable()==false then
                    do
                        return
                    end
                else
                    base.setWaitTime=G_getCurDeviceMillTime()
                end
                PlayEffect(audioCfg.mouseClick)
                floaterApi:pickUpFloater(idx)
                guidMgrForTip.lastClickTaskBtnTime = base.serverTime
            end
            floaterIcon = LuaCCSprite:createWithFileName("public/piaofuwu/31231.png",iconCallBack)
            floaterIcon:setAnchorPoint(ccp(0.5,0.5))
            floaterIcon:setPosition(floaterPosition)
        end
        self.sceneSp:addChild(floaterIcon)
        floaterIcon:setTag(k)

        local p2 = CCParticleSystemQuad:create("public/piaofuwu/2.plist")
        p2:setAnchorPoint(ccp(0.5,0.5))
        p2:setPositionType(kCCPositionTypeGrouped)
        p2:setPosition(floaterPosition)
        self.sceneSp:addChild(p2,5000)

        self.floaterTable[k] = {p1,floaterIcon,p2}
    end  
end

function portScene:showFloater_ac()

    if base.floater ~= 1 or self.clayer == nil or self.sceneSp == nil then
        do
          return
        end
    end
    print("refresh....sqhx...floater.....")
    local floaterTableData = acSqhxVoApi:getFloaterTable()
    
    if self.floaterTable_ac ~= nil then
        for k,v in pairs(self.floaterTable_ac) do
            if v ~= nil and type(v) == "table" then
                for kv,vv in pairs(v) do
                    if vv ~= nil then
                       vv:removeFromParentAndCleanup(true)
                       self.floaterTable_ac[k][kv]=nil
                    end
                end
                v = nil
            end
        end
    end
    self.floaterTable_ac = {}

    local sqhxVo = activityVoApi:getActivityVo("sqhx")
    if sqhxVo and activityVoApi:isStart(sqhxVo)==true and acSqhxVoApi:checkShowHx() then
        local function showFun(pfTbNum)
            local posTb={}
            for i=1,pfTbNum do
                table.insert(posTb,floaterTableData[i])
            end
            for k,v in pairs(posTb) do
                local floaterPosition = ccp(v[1],v[2])

                local p1 = CCParticleSystemQuad:create("public/piaofuwu/1.plist")
                p1:setAnchorPoint(ccp(0.5,0.5))
                p1:setPositionType(kCCPositionTypeGrouped)
                p1:setPosition(floaterPosition)
                self.sceneSp:addChild(p1)
                
                function iconCallBack(object,fn,tag)
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function removeSp()
                        local data=self.floaterTable_ac[tag]
                        for k,v in pairs(data) do
                            v:removeFromParentAndCleanup(true)
                            self.floaterTable_ac[tag][k]=nil
                        end
                    end
                    acSqhxVoApi:pickUpFloater(removeSp)
                end
                local imgTb={"ac_sqhx_buff_img1.png", "ac_sqhx_buff_img2.png"}
                local imgStr=imgTb[math.random(1,2)]
                local floaterIcon = LuaCCSprite:createWithSpriteFrameName(imgStr,iconCallBack)
                floaterIcon:setAnchorPoint(ccp(0.5,0.5))
                floaterIcon:setPosition(ccp(v[1]-2,v[2]+9))
                self.sceneSp:addChild(floaterIcon)
                floaterIcon:setTag(k)

                local p2 = CCParticleSystemQuad:create("public/piaofuwu/2.plist")
                p2:setAnchorPoint(ccp(0.5,0.5))
                p2:setPositionType(kCCPositionTypeGrouped)
                p2:setPosition(floaterPosition)
                self.sceneSp:addChild(p2,5000)

                self.floaterTable_ac[k] = {p1,floaterIcon,p2}
            end
        end
        showFun(acSqhxVoApi:getHxNum())
        self.showsqhxBuff=true
    end
end

function portScene:afterPickUp(idx,isGold,rewardStr,rewardNum,eggNum)
    local floaterData = self.floaterTable[idx]
    if floaterData ~= nil then
        local p1 = floaterData[1]
        local floaterIcon = floaterData[2]
        local p2 = floaterData[3]

        self.sceneSp:removeChild(p1,true)
        self.sceneSp:removeChild(p2,true)

        local posx,posy = floaterIcon:getPosition()

        local p3 = CCParticleSystemQuad:create("public/piaofuwu/1313131.plist")--1313131--31312
        p3:setAnchorPoint(ccp(0.5,0.5))
        -- p3:setScale(0.35)
        p3:setPositionType(kCCPositionTypeGrouped)
        p3:setPosition(ccp(posx,posy))
        self.sceneSp:addChild(p3)

        
        local function update()
            self.sceneSp:removeChild(p3,true)
            self:showFloater()
        end
        local fadeOutIcon = CCFadeTo:create(0.4,0)
        local fun = CCCallFunc:create(update)
        local seq = CCSequence:createWithTwoActions(fadeOutIcon,fun)

        floaterIcon:runAction(seq)

        self.floaterTable[idx] = nil
        
        local pos2 = self.sceneSp:convertToWorldSpace(ccp(posx,posy))

        mainUI:showFloaterAnim(pos2,isGold,rewardStr,rewardNum,eggNum)
    end
end

-- 随机 直升机飞过
function portScene:showCopterFly(direct)
    if self.clayer==nil or self.clayer:isVisible()==false then
        do return end
    end
    local birdsPos
    local AimPos=ccp(0,0)
    if direct==2 then
        birdsPos=ccp(-100-deviceHelper:getRandom()*4,10+deviceHelper:getRandom()*9)
        AimPos.y=math.sin(math.rad(20))*3000+birdsPos.y
        AimPos.x=math.cos(math.rad(20))*3000+birdsPos.x
   else
        birdsPos=ccp(2000+deviceHelper:getRandom()*4,1000+deviceHelper:getRandom()*9)
        AimPos.y=math.sin(math.rad(200))*3000+birdsPos.y
        AimPos.x=math.cos(math.rad(200))*3000+birdsPos.x
   end
    -- if direct==2 then
    --     birdsPos=ccp(-105,10+deviceHelper:getRandom()*90)
    --     AimPos.y=math.sin(math.rad(20))*3000+birdsPos.y
    --     AimPos.x=math.cos(math.rad(20))*3000+birdsPos.x
    -- else
    --     birdsPos=ccp(G_VisibleSize.width+105,900+deviceHelper:getRandom()*100)
    --     AimPos.y=math.sin(math.rad(200))*3000+birdsPos.y
    --     AimPos.x=math.cos(math.rad(200))*3000+birdsPos.x
    -- end
    -- 直升机主体
    -- local copterColorSp = CCSprite:createWithSpriteFrameName("copter_color_"..direct..".png")
    local copterColorSp = CCSprite:createWithSpriteFrameName("copter_ani_"..direct.."_1.png")
    -- copterColorSp:setScale(0.55)
    -- 直升机螺旋桨
    -- local copterAniSp = CCSprite:createWithSpriteFrameName("copter_ani_"..direct.."_1.png")
    -- copterAniSp:setPosition(ccp(copterColorSp:getContentSize().width/2-3,copterColorSp:getContentSize().height/2))
    -- copterColorSp:addChild(copterAniSp,1)
    local animArr=CCArray:create()
    for kk=1,3 do
        local nameStr="copter_ani_"..direct.."_"..kk..".png"
        local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
        if frame then
            animArr:addObject(frame)
        end
    end
    local animation=CCAnimation:createWithSpriteFrames(animArr)
    animation:setDelayPerUnit(0.1)
    local animate=CCAnimate:create(animation)
    local repeatForever=CCRepeatForever:create(animate)
    copterColorSp:runAction(repeatForever)
    -- 直升机阴影
    local copterShadowSp = CCSprite:createWithSpriteFrameName("copter_shadow_"..direct..".png")
    copterShadowSp:setAnchorPoint(ccp(0.5,1))
    copterShadowSp:setScale(0.6)
    copterShadowSp:setPosition(ccp(copterColorSp:getContentSize().width/2+75,-300))
    copterColorSp:addChild(copterShadowSp,-1)

    copterColorSp:setPosition(birdsPos)
    self.sceneSp:addChild(copterColorSp,2500)
    local mvTo=CCMoveTo:create(7,AimPos)
    local musicId
    local function playCopterEffect()
        self.copterMusicID = PlayEffect(audioCfg.copter_fly)
    end 
    local function spCallBack()
        copterColorSp:stopAllActions()
        copterColorSp:removeFromParentAndCleanup(true)
        copterColorSp = nil
    end
    local delayTime = CCDelayTime:create(3)
    local playMusicCall = CCCallFunc:create(playCopterEffect)
    local musicSeq = CCSequence:createWithTwoActions(delayTime,playMusicCall)
    local funcHandler=CCCallFunc:create(spCallBack)
    local acArr = CCArray:create()
    acArr:addObject(musicSeq)
    acArr:addObject(mvTo)
    acArr:addObject(funcHandler)
    local seq=CCSequence:create(acArr)   
    copterColorSp:runAction(seq)
end

-- 显示夜晚效果
function portScene:displayNightScene(isShow)
    -- 老版本不支持
    if G_getSkinVersion()~=1 then
        do return end 
    end
    -- 判断是否生成背景了
    if self.nightSpriteBg==nil then
        self.nightSpriteBg = CCSprite:createWithSpriteFrameName("night_image_color.png")
        if self.nightSpriteBg then
            self.nightSpriteBg:setScaleX((self.sceneVisibleWidth+50)/self.nightSpriteBg:getContentSize().width)
            self.nightSpriteBg:setScaleY((self.sceneSp:getContentSize().height+50)/self.nightSpriteBg:getContentSize().height)
            self.nightSpriteBg:setAnchorPoint(ccp(0, 0))
            self.nightSpriteBg:setPosition(ccp(0,0))
            self.nightSpriteBg:setOpacity(30)
            self.nightSpriteBg:setColor(ccc3(20,10,10))
            local blendFunc = ccBlendFunc:new()
            blendFunc.src = GL_DST_COLOR
            blendFunc.dst = GL_ONE_MINUS_SRC_ALPHA
            self.nightSpriteBg:setBlendFunc(blendFunc)
            self.sceneSp:addChild(self.nightSpriteBg,3000)
        end
    end
    -- 显示或隐藏
    if isShow~=nil then
        self.nightSpriteBg:setVisible(false)
    end
end

-- 显示灯光效果
function portScene:showNightLight(isShow)
    -- 老版本不支持
    if G_getSkinVersion()~=1 then
        do return end 
    end
    -- 是否加载图片
    if self.nightBatchNode==nil then
        self.nightBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/building_night_image.pvr.ccz")
        self.sceneSp:addChild(self.nightBatchNode,3001)
        -- 添加夜景灯光
        self:showNightLandLight()
    end
    -- 如果有新加的特殊建筑，需要特殊处理显示或不显示灯光
    if isShow~=nil then
        self.nightBatchNode:setVisible(isShow)
        -- 远洋中心
        if self:getBuildLightSp(102)~=nil then
            if base.oceanCenterSwitch~=1 then
                isShow = false
            end
            self:getBuildLightSp(102):setVisible(isShow)
        end
        -- 超级装备
        if self:getBuildLightSp(103)~=nil then
            if base.superEquipSwitch~=1 then
                isShow = false
            end
            self:getBuildLightSp(103):setVisible(isShow)
        end
        -- 异星科技的建筑灯光
        if self:getBuildLightSp(8)~=nil then
            if base.alien~=1 then
                isShow = false
            end
            self:getBuildLightSp(8):setVisible(isShow)
        end
        -- 异星武器的建筑灯光
        if self:getBuildLightSp(104)~=nil then
            if base.alienWeaponSwitch~=1 then
                isShow = false
            end
            self:getBuildLightSp(104):setVisible(isShow)
        end
        -- 异星武器的建筑灯光
        if self:getBuildLightSp(105)~=nil then
            if base.armor~=1 then
                isShow = false
            end
            self:getBuildLightSp(105):setVisible(isShow)
        end
        -- 飞机场的建筑灯光
        if self:getBuildLightSp(106)~=nil then
            if planeVoApi:planeIsOpen()==false then
                isShow = false
            end
            self:getBuildLightSp(106):setVisible(isShow)
        end
        -- 精锐训练场场的建筑灯光
        if self:getBuildLightSp(112)~=nil then
            if eliteShipVoApi:isOpen()==false then
                isShow = false
            end
            self:getBuildLightSp(112):setVisible(isShow)
        end
    end
end

-- 显示灯光
function portScene:showNightLandLight()
    local allNightLights = homeCfg.nightLights -- 路灯配置
    local portBuilds = buildingVoApi:getPortBuilding() -- 功能建筑
    local resBuilds = buildingVoApi:getHomeBuilding() -- 资源建筑
    if allNightLights==nil then
        do return end
    end
    if portBuilds~=nil then
        -- 添加功能建筑灯光
        for k,v in pairs(portBuilds) do
            if v:getStatus()>0 and self.nightLightTb[v.id]==nil then
                if G_getBHVersion()==2 then
                else
                    -- 船厂和仓库有两个，则加特殊处理
                    local voType = v.type
                    if voType==6 or voType==10 then
                        voType = ((voType%9)*1000)+v.id
                    end
                    if allNightLights[voType]~=nil then
                        if self.nightBatchNode~=nil then
                            local pos = CCPointMake(allNightLights[voType].x,allNightLights[voType].y)
                            local lightSp = self:addNightLight(self.nightBatchNode,v.type,pos)
                            if lightSp~=nil then
                                if v.type==19 then
                                    lightSp:setScale(0.9)
                                end
                                self.nightLightTb[v.id] = lightSp
                            end
                        end
                    end
                end
            end
        end
    end
    -- 主基地的vo
    local mainBuildVo = buildingVoApi:getBuildiingVoByBId(1)
    -- 军团的灯光单独添加
    if mainBuildVo~=nil and mainBuildVo.level>=5 and self.nightLightTb[7]==nil then
        local pos = CCPointMake(allNightLights[15].x,allNightLights[15].y)
        local lightSp = self:addNightLight(self.nightBatchNode,15,pos)
        if lightSp~=nil then
            self.nightLightTb[7] = lightSp
        end
    end

    if resBuilds~=nil then
        -- 添加资源建筑灯光
        for k,v in pairs(resBuilds) do
            if v.status>0 and self.nightLightTb[v.id]==nil then
                -- 添加资源建筑
                if v.type>=1 and v.type<=4 then
                    local x,y = homeCfg:getBuildingPosById(v.id)
                    if allNightLights[v.type]~=nil then
                        x = x + allNightLights[v.type].x-10
                        y = y + allNightLights[v.type].y-15
                    end
                    if self.nightBatchNode~=nil then
                        local lightSp = self:addNightLight(self.nightBatchNode,v.type,ccp(x,y))
                        if lightSp~=nil then
                            self.nightLightTb[v.id] = lightSp
                        end
                    end
                end
            end
        end
    end
    -- 添加路灯
    for k,v in pairs(allNightLights) do
        if k>200 and (k<300) then
            local lightSp = self:addNightLight(self.nightBatchNode,k,ccp(v.x,v.y))
            if lightSp~=nil then
                self.nightLightTb[k] = lightSp
            end 
        end
    end
end

-- 添加灯光精灵
function portScene:addNightLight(parent,type,pos,order)
    local lightSpPic = "night_light_image_"..math.floor(type)..".png"
    if type==7 then
        local pic = baseSkinVoApi:getUseBuildingPic()
        if pic then
            if pic == "mainBuild_forSkin_1.png" then
                do return nil end
            elseif pic == "mainBuild_forSkin_2.png" then
                do return nil end
            elseif pic == "mainBuild_forSkin_3.png" then
                lightSpPic = "night_light_image_7_forSkin_3.png"
                pos.x = pos.x - 10
                pos.y = pos.y + 41
            elseif pic == "mainBuild_forSkin_4.png" then
                do return nil end
            elseif pic == "mainBuild_forSkin_5.png" then
                do return nil end
            elseif pic == "mainBuild_forSkin_6.png" then
                do return nil end
            elseif pic == "mainBuild_forSkin_7.png" then
                do return nil end
            elseif pic == "mainBuild_forSkin_8.png" then
                do return nil end
            else
                for i = 9, 100, 1 do -- 特殊的基地皮肤
                    if pic == "mainBuild_forSkin_"..i..".png" then
                        do return nil end
                    end
                end
            end
        elseif base.worldCupSwitch == 1 then
            if base.worldCupVersion ==3 then
                lightSpPic = "night_light_image_7_worldCup.png"
                pos.x = pos.x + 15
                pos.y = pos.y + 16
            elseif base.worldCupVersion == 4 then
                -- lightSpPic = "night_light_image_7_worldCup_v4.png"
                -- pos.x = pos.x + 19.5
                -- pos.y = pos.y + 36.5
                do return nil end
            end  
        end
    end
    local lightSp = CCSprite:createWithSpriteFrameName(lightSpPic)
    if lightSp~=nil then
        lightSp:setPosition(pos)
        if parent~=nil then
            if order==nil then
                parent:addChild(lightSp)
            else
                parent:addChild(lightSp,order)
            end
            return lightSp
        end
    end
end

-- 移除一个建筑的灯光
function portScene:removeNightLight(bid)
    if self.nightLightTb~=nil then
        if self.nightLightTb[bid]~=nil then
            self.nightLightTb[bid]:removeFromParentAndCleanup(true)
            self.nightLightTb[bid] = nil
        end
    end
end

-- 初始化一个建筑的灯光
function portScene:initNightLight(bid,type)
    if self.nightLightTb~=nil then
        if self.nightLightTb[bid]==nil then
            local allNightLights = homeCfg.nightLights -- 路灯配置
            local x,y = 0,0
            if type>0 and type<5 then
                x,y = homeCfg:getBuildingPosById(bid)
                x = x + allNightLights[type].x-10
                y = y + allNightLights[type].y-15
            else
                local voType = type
                if voType==6 or voType==10 then
                    voType = ((voType%9)*1000)+bid
                end
                if allNightLights[voType]~=nil then
                    x = allNightLights[voType].x
                    y = allNightLights[voType].y
                end
            end
            if x > 0 and y > 0 then
                local lightSp = self:addNightLight(self.nightBatchNode,type,ccp(x,y))
                if lightSp~=nil then
                    self.nightLightTb[bid] = lightSp
                    return true
                end
            end
        end
    end
end

function portScene:getTimeDeep()

    if base.nightSceneSwitch==0 then
        return 0,0,ccc3(0,0,0)
    end

    local sOpacity = 0 -- 白天透明度
    local eOpacity = 90 -- 夜晚透明
    local sRGB = ccc3(0,0,0) -- 白天颜色
    local eRGB = ccc3(30,50,90) -- 夜晚颜色
    local times = 10 -- 分几次变换
    -- 分10次线性变化
    local opacityDiff = (eOpacity-sOpacity)/times
    local rDiff = (eRGB.r-sRGB.r)/10
    local gDiff = (eRGB.g-sRGB.g)/10
    local bDiff = (eRGB.b-sRGB.b)/10

    local clock5 = 21000 -- 早上五点五十分的时间戳
    local clock6 = 21600 -- 早上六点的时间戳
    local clock17 = 64200 -- 下午17点五十分的时间戳
    local clock18 = 64800 -- 下午18点的时间戳

    local nowTime = base.serverTime - G_getWeeTs(base.serverTime)
    -- 夜晚深度  0为白天  10为深夜
    local nightDeep = 0
    if nowTime>=clock18 then
        nightDeep = 10
    elseif nowTime>=clock17 then
        local time = nowTime-clock17
        nightDeep = math.floor(time/((clock18-clock17)/times))
    elseif nowTime>=clock6 then
        nightDeep = 0
    elseif nowTime>=clock5 then
        local time = nowTime-clock5
        nightDeep = -math.floor(time/((clock6-clock5)/times))
    else
        nightDeep = 10
    end

    -- 深度换算
    local deep = nightDeep>=0 and nightDeep or (10+nightDeep)
    -- 当前需要显示的透明度
    local nowOpacity = sOpacity + (opacityDiff*deep)
    -- 当前需要显示的颜色
    local nowRGB = ccc3(sRGB.r+(rDiff*deep),sRGB.g+(gDiff*deep),sRGB.b+(bDiff*deep))
    return nightDeep,nowOpacity,nowRGB
end

function portScene:checkNightState()
    -- 老版本不支持
    if G_getSkinVersion()~=1 then
        do return end 
    end
    -- 如果是第一个自然日，则不显示夜景
    if base.nightSceneSwitch==0 or self:isFirstDay()==true then
        self.showNightFlag = false
    end
    -- 判断开关
    if self.showNightFlag==false then
        if self.nightSpriteBg~=nil and self.nightSpriteBg:isVisible()==true then
            self.nightSpriteBg:setVisible(false)
            -- 刷新远洋中心的LED
            self:refreshLedDayOrNight()
        end
        if self.nightBatchNode~=nil and self.nightBatchNode:isVisible()==true then
            self:showNightLight(false)
        end
        do return  end
    end
    -- 夜晚深度，透明度，和颜色  (nightDeep可能是负数，需要夜晚渐变状态)
    local nightDeep,nowOpacity,nowRGB = self:getTimeDeep()
    -- nightDeep为0是白天
    if nightDeep==0 then
        if self.nightSpriteBg~=nil and self.nightSpriteBg:isVisible()==true then
            self.nightSpriteBg:setVisible(false)
            -- 刷新远洋中心的LED
            self:refreshLedDayOrNight()
        end
        if self.nightBatchNode~=nil and self.nightBatchNode:isVisible()==true then
            self:showNightLight(false)
        end
    -- 黑夜
    elseif nightDeep==10 then
        if self.nightSpriteBg~=nil and self.nightSpriteBg:isVisible()==false then
            self.nightSpriteBg:setVisible(true)
            self.nightSpriteBg:setOpacity(nowOpacity)
            self.nightSpriteBg:setColor(nowRGB)
        end
        if self.nightBatchNode~=nil then
            if self.nightBatchNode:isVisible()==false then
                self:showNightLight(true)
            end
        end
    -- 天色过度期
    else
        -- 过度期显示夜景，但透明度和颜色随时间变换
        if self.nightSpriteBg~=nil then
            if self.nightSpriteBg:isVisible()==false then 
                self.nightSpriteBg:setVisible(true)
                
            end
            local fadeTo = CCFadeTo:create(4,nowOpacity)
            local tintTo = CCTintTo:create(4,nowRGB.r,nowRGB.g,nowRGB.b)
            local seq = CCSpawn:createWithTwoActions(fadeTo,tintTo)
            self.nightSpriteBg:runAction(seq)
        end
        -- 接近深夜的时候，开灯
        if (nightDeep>6 and nightDeep<10) or (nightDeep>-4 and nightDeep<0) then
            if self.nightBatchNode~=nil then
                if self.nightBatchNode:isVisible()==false then
                    self:showNightLight(true)
                end
            end
        -- 接近白天的时候不显示灯光
        else
            if self.nightBatchNode~=nil then
                if self.nightBatchNode:isVisible()==true then
                    self:showNightLight(false)
                end
            end
        end 
    end
end



-- 获取某一个建筑的灯光精灵
function portScene:getBuildLightSp(bid)
    if self.nightLightTb~=nil and self.nightLightTb[bid]~=nil then
        return self.nightLightTb[bid]
    end
end

-- 判断是否为注册之后的第一个自然日
function portScene:isFirstDay()
    if G_isToday(playerVoApi:getRegdate())==true then
        return true
    else
        return false
    end
end

-- 判断当前是否显示夜景灯光
function portScene:checkNightLight()
    -- 老版本不支持
    if G_getSkinVersion()~=1 then
        return false
    end
    -- 如果是第一个自然日，则不显示夜景
    if base.nightSceneSwitch==0 or self:isFirstDay()==true then
        return false
    end
    if self.showNightFlag==false then
        return false
    end
    local nightDeep=self:getTimeDeep()
    if nightDeep==0 then
        return false
    else
        return true
    end
end

-- 刷新远洋中心的LED白天或夜晚效果
function portScene:refreshLedDayOrNight()
    serverWarPersonalVoApi:refreshOceanCenterLED()
    worldWarVoApi:refreshOceanCenterLED()
    serverWarTeamVoApi:refreshOceanCenterLED()
    -- 刷新指挥中心的led
    if(buildings.allBuildings)then
        if G_mainBaseShowLED and G_mainBaseShowLED~="" then
            for k,v in pairs(buildings.allBuildings) do
                if(v:getType()==7) then
                    -- 显示LED时，2：白天LED 3：夜晚LED
                    local showFlag = (self:checkNightLight()==false and 2 or 3)
                    v:setSpecialIconVisible(4,true,7,showFlag)
                    do break end
                end
            end
        end
    end
end

function portScene:getHomeBuildCfg(bid)
    return homeCfg.buildingUnlock[bid]
end

-- 新手引导第三版开始需要显示敌军驻扎在基地内矿区域
function portScene:initNewGuide3EnemyBuild()

    buildingVoApi:hideLockBuildSpByTb(true)

    self.enemySpFoNewGuid3 = CCSprite:createWithSpriteFrameName("guide3_enemy_build.png")
    self.enemySpFoNewGuid3:setPosition(2048 + 317, 2048 - 1060)
    self.sceneSp:addChild(self.enemySpFoNewGuid3, 2002)
end

function portScene:checkNewGuid3EnemyValid()
    if self.enemySpFoNewGuid3 and tolua.cast(self.enemySpFoNewGuid3, "CCSprite") then
        return true
    else
        return false
    end
end

function portScene:stopMoving()
    self.startDeaccleary = false
end
-- 显示爆炸之后移除敌军驻扎
function portScene:removeNewGuide3EnemyBuild(callback, removeFlag)

    if self.enemySpFoNewGuid3 and tolua.cast(self.enemySpFoNewGuid3, "CCSprite") then

        if removeFlag == true then
            self.enemySpFoNewGuid3:removeFromParentAndCleanup(true)
            self.enemySpFoNewGuid3 = nil
            do return end
        end

        local function addOneFireEffect(posX, posY)
            local parent = tolua.cast(self.enemySpFoNewGuid3, "CCSprite")
            if parent then
                local sp = G_addOneEff(parent, ccp(posX, posY), 10, "guide3_fire", {isblend=false, opacity=0})
                sp:runAction(CCFadeIn:create(0.2))
            end
        end

        local function hideEnemySp()
            local fadeOut = CCFadeOut:create(0.5)
            local function removeSelfHandler()
                local targetSp = tolua.cast(self.enemySpFoNewGuid3, "CCSprite")
                if targetSp then
                    targetSp:removeFromParentAndCleanup(true)
                    self.enemySpFoNewGuid3 = nil
                end
            end
            local removeFunc = CCCallFunc:create(removeSelfHandler)
            local targetSp = tolua.cast(self.enemySpFoNewGuid3, "CCSprite")
            if targetSp then
                targetSp:runAction(G_getActionSequence({fadeOut, removeFunc}))
                targetSp:removeAllChildrenWithCleanup(true)
            end
        end

        for k = 1, 10 do
            local bombSp = CCSprite:createWithSpriteFrameName("guide3_bomb1.png")
            local width, height = self.enemySpFoNewGuid3:getContentSize().width / 2, self.enemySpFoNewGuid3:getContentSize().height / 2
            bombSp:setPosition( width + math.pow(-1, math.random(1, 10)) * math.random(20, 45) * k, height + math.pow(-1, math.random(1, 10)) * math.random(5, 20) * k)
            bombSp:setScale(1.3)
            self.enemySpFoNewGuid3:addChild(bombSp)

            local fade = CCFadeIn:create(0.1)
            local action = G_getImageSequenceAnimate("guide3_bomb", 1, 16)
            local function audioHandler()
                PlayEffect(audioCfg.tankHit)
            end
            local audioFunc = CCCallFunc:create(audioHandler)
            local function removeSelf()
                if k >= 10 then

                    hideEnemySp()
                
                    buildingVoApi:hideLockBuildSpByTb()

                    if callback then
                        callback()
                    end
                elseif k < 6 then
                    addOneFireEffect(bombSp:getPositionX(), bombSp:getPositionY())
                end
            end
            local removeFunc = CCCallFunc:create(removeSelf)
            bombSp:runAction(G_getActionSequence({CCDelayTime:create(0.1 * k), fade, audioFunc, action, removeFunc}))
        end
    else
        if callback then
            callback()
        end
    end
end

function portScene:getLocationInViewNew(touch)
    if G_isNull(touch) == false then
        return touch:getLocationInView()
    end
    return ccp(0,0)
end

function portScene:dispose()
    self.clayer=nil
    self.sceneSp=nil
    self.touchArr={}
    self.multTouch=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.startPos=ccp(0,110)
    self.topPos=ccp(0,-35)
    self.minScale=0.75
    self.maxScale=1.3
    self.isMoving=false
    self.isZooming=false
    self.autoMoveAddPos=nil
    self.zoomMidPosForWorld=nil
    self.zoomMidPosForSceneSp=nil
    self.touchEnable=true
    self.isMoved=false
    self.tanksSpTab={}
    self.savePoint=nil
    self.hideBuildLvTip=nil
    self.toHomeBuildId=nil
    self.toOilBuildId=nil
    self.lastTankTime=0

    self.lastTouchDownPoint=ccp(0,0)
    self.mapMoveDisPos=ccp(0,0)
    self.startDeaccleary=false

    self.floaterTable = nil
    self.floaterTable_ac = nil
    self.floater_hc = nil
    self.lastShowCopterTime = 0  -- 直升机间隔时间
    self.nextShowCopterTime = 0
    self.copterMusicID = nil -- 直升机音效的id，用于关闭直升机音效

    self.buildBatchNode = nil -- 资源建筑的batchNode，节省重复渲染
    self.buildBatchNode2 = nil -- 资源建筑的batchNode，节省重复渲染
    self.buildBatchNode3 = nil -- 资源建筑的batchNode，节省重复渲染
    self.animBatchNode = nil -- 资源建筑动画的batchNode，节省重复渲染
    self.animBatchNode2 = nil -- 资源建筑动画的batchNode，节省重复渲染
    self.animBatchNode3 = nil -- 资源建筑动画的batchNode，节省重复渲染
    self.nameBgBatchNode = nil -- 建筑名称背景的batchNode,节省重复渲染
    self.nightBatchNode = nil -- 夜晚效果的batchnode
    self.cloudEffBatchNode = nil -- 云、海鸥、飞机等动画的batchNode
    self.carEffBatchNode = nil -- 地面上跑着的小车的batchNode
    self.showNightFlag = false -- 是否显示夜晚效果的标记
    self.nightSpriteBg = nil -- 夜晚效果的背景精灵，用于显示夜晚或隐藏
    self.nightLightTb = nil -- 存储所有灯光的table
    self.showBuildNameWhenMove = nil
    self.animBatchNodeForSkin = nil
    self.showsqhxBuff=false
    self.showOtherEffFlag = false

    G_rp("boatImage/pressedPkg/buildingAnimForMecha")
end

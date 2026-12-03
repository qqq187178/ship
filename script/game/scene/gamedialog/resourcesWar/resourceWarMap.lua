resourceWarMap={}

function resourceWarMap:new(cell, layerNum, mapDataCfg)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.mapDataCfg=mapDataCfg

    self:initBigMap(cell)
    return nc
end

function resourceWarMap:initBigMap(cell)
    self.tvW=G_SW
    self.tvH=G_SH-120
    local function callBack(...)
      return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.tvW,self.tvH),nil)
    tv:setAnchorPoint(ccp(0,0))
    tv:setPosition(ccp(0,0))
    cell:addChild(tv)
    self.tv=tv
end

function resourceWarMap:resetMap(mapDataCfg)
    self.mapDataCfg=mapDataCfg

    if self.tv then
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
end

function resourceWarMap:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.tvW,self.tvH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initBigMap2(cell)

    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function resourceWarMap:initBigMap2(cell)
    self.clayer=nil
    self.sceneSp=nil
    self.mapEffNode=nil
    self.mapTowerNode=nil
    self.touchArr={}
    self.multTouch=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.topPos=ccp(0,0)
    self.isMoving=false
    self.autoMoveAddPos=nil
    self.zoomMidPosForWorld=nil
    self.zoomMidPosForSceneSp=nil
    self.touchEnable=true
    self.isMoved=false
    self.lastTouchDownPoint=ccp(0,0)
    self.mapMoveDisPos=ccp(0,0)
    self.startDeaccleary=false

    self.startPos=ccp(0,0)

    --加载资源
    self.clayer=CCLayer:create()

    local mapW=self.mapDataCfg.mapW
    local mapH=self.mapDataCfg.mapH
    self.sceneSp=CCNode:create()
    self.sceneSp:setContentSize(CCSizeMake(mapW, mapH))
    self.sceneSp:setAnchorPoint(ccp(0,0))
    self.clayer:addChild(self.sceneSp)

    
    self.minScale=0.68--math.max(G_SW/mapW, G_SH/mapH)
    self.maxScale=1

    self.sceneScale=1
    self.sceneSp:setScale(self.sceneScale)

    self.mapBkgNode=CCNode:create()
    self.sceneSp:addChild(self.mapBkgNode,1)
    resourcesWarVoApi:setMapBkgNode(self.mapBkgNode)

    self.mapBkgNode2=CCNode:create()
    self.sceneSp:addChild(self.mapBkgNode2,2)
    resourcesWarVoApi:setMapBkgNode2(self.mapBkgNode2)

    self.mapCellnode = CCSpriteBatchNode:create("public/resourcesWar/resourceWarCell.png")
    self.sceneSp:addChild(self.mapCellnode,3)
    resourcesWarVoApi:setMapCellNode(self.mapCellnode)

    self.mapMainNode=CCNode:create()
    self.sceneSp:addChild(self.mapMainNode,4)
    resourcesWarVoApi:setMapMainNode(self.mapMainNode)

    self.mapEffNode=G_getLayer()
    self.sceneSp:addChild(self.mapEffNode,5)
    resourcesWarVoApi:setMapEffNode(self.sceneSp)

    self.clayer:setContentSize(self.sceneSp:getContentSize())
    
    cell:addChild(self.clayer)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end

    self.clayer:registerScriptTouchHandler(tmpHandler,false,(-(self.layerNum - 1) * 20 - 3),false)
    self:focus()

    self:initMap3(cell)
end

function resourceWarMap:showFocus(sx, sy)
    self.curPos=ccp(-1*sx+G_SW*0.5, -1*sy+G_SH*0.5)
    self.clayer:setPosition(self.curPos)
    self:checkBound()
end

function resourceWarMap:initMap3()
    self:showWave()
    -- local function attHandler(a,b,tag)
        
    -- end
    -- G_addSp(self.mapMainNode, ccp(cfg.location[1],cfg.location[2]), self.hasChapter==0 and "ac_hglx_chapter3.png" or "ac_hglx_chapter4.png" , {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=attHandler, childNum=2, scale=2})

    local mapX=self.startPos.x
    local mapY=self.startPos.y
    self.cellTb={}

    local curMapIdx=resourcesWarVoApi:getVo().curMapIdx
    local mapCfg=resourcesWarVoApi:randomMapCfg()[curMapIdx]
    
    local lNum=self.mapDataCfg.mapCellLNum
    for i=1,self.mapDataCfg.mapCellHNum do
        for j=1,lNum do
            local idx=(i-1)*lNum+j

            local newVo=resourcesWarCellVo:new(mapCfg[idx], i, j, mapX, mapY)
            local cell=resourceWarCell:new(newVo)
            local cellSp=cell:init(self.layerNum)
            self.cellTb[idx]=cell
        end
    end
end

function resourceWarMap:tick()
    
end

function resourceWarMap:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 then
            return 0
        end
        if touch==nil then
            return 0
        end
        resourcesWarVoApi:setCanClk(true)
        self.startDeaccleary=false
        self.isMoved=false
        self.touchArr[touch]=touch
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
             do
                return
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
                            curFirstPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
                      else 
                            curSecondPos=CCDirector:sharedDirector():convertToGL(v:getLocationInView())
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
             self.sceneScale=self.sceneSp:getScale()
             --self.zoomMidPosForSceneSp=self.sceneSp:convertToNodeSpace(ccpMidpoint(self.firstOldPos,self.secondOldPos))
             --self.zoomMidPosForWorld=ccpMidpoint(self.firstOldPos,self.secondOldPos)
             local newPosForSceneSpToWorld=self.sceneSp:convertToWorldSpace(self.zoomMidPosForSceneSp)
             local newAddPos=ccpSub(newPosForSceneSpToWorld,self.zoomMidPosForWorld)
             local newClayerPos=ccpSub(ccp(self.clayer:getPosition()),newAddPos)
             self.clayer:setPosition(newClayerPos)
             self:checkBound()
        else --单点触摸
             local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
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

             local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),moveDisPos)
             self.clayer:setPosition(tmpPos)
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
            resourcesWarVoApi:setCanClk(false)
       end
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function resourceWarMap:fastTick()

    if self.startDeaccleary==true then --缓动减速效果
    
         self.mapMoveDisPos=ccpMult(self.mapMoveDisPos,0.95)
         
         
             local tmpPos=ccpAdd(ccp(self.clayer:getPosition()),self.mapMoveDisPos)

             if tmpPos.x>0 then
                tmpPos.x=0
                self.mapMoveDisPos.x=0
             elseif tmpPos.x<(G_VisibleSize.width-self.sceneSp:boundingBox().size.width) then
                tmpPos.x=G_VisibleSize.width-self.sceneSp:boundingBox().size.width
                self.mapMoveDisPos.x=0
             end
             if tmpPos.y>=self.startPos.y then
                 tmpPos.y=self.startPos.y
                 self.mapMoveDisPos.y=0
             elseif tmpPos.y<(self.tvH-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
                 tmpPos.y=self.tvH-self.sceneSp:boundingBox().size.height+self.topPos.y
                 self.mapMoveDisPos.y=0
             end

         self.curPos=ccpAdd(ccp(self.clayer:getPosition()),self.mapMoveDisPos)
         self.clayer:setPosition(self.curPos)
         if  (math.abs(self.mapMoveDisPos.x)+math.abs(self.mapMoveDisPos.y))<1 then
                self.startDeaccleary=false
         end
    end

end


function resourceWarMap:checkBound(pos)
    local tmpPos
    if pos==nil then
       tmpPos= ccp(self.clayer:getPosition())
    else
       tmpPos=pos
    end
    if tmpPos.x>0 then
        tmpPos.x=0
     elseif tmpPos.x<(G_VisibleSize.width-self.sceneSp:boundingBox().size.width) then
        tmpPos.x=G_VisibleSize.width-self.sceneSp:boundingBox().size.width
     end
     if tmpPos.y>=self.startPos.y then
         tmpPos.y=self.startPos.y
     elseif tmpPos.y<(self.tvH-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
         tmpPos.y=self.tvH-self.sceneSp:boundingBox().size.height+self.topPos.y
     end
     --print("tmpPos: ",tmpPos.x, tmpPos.y)
     self.curPos=tmpPos
     if pos==nil then
        self.clayer:setPosition(tmpPos)
     else
        return tmpPos
     end
end

function resourceWarMap:focus()
    -- self.clayer:setPosition(self.curPos)
    -- self:checkBound()
end

function resourceWarMap:showWave()
    local parentSp=resourcesWarVoApi:getMapBkgNode()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/worldMap.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    local worldSpBatchNode = CCSpriteBatchNode:create("boatImage/pressedPkg/worldMap.png")
    parentSp:addChild(worldSpBatchNode,1)
    local sceneSp=CCSprite:createWithSpriteFrameName("worldMap_1.png")
    -- -- 海面小图片真实大小
    -- local spRealSize = self.sceneSp:getContentSize()
    -- 海面小图片可视大小
    local cellW=resourcesWarVoApi:getCurMapData().cellW
    local cellH=resourcesWarVoApi:getCurMapData().cellH
    local mapCellHNum=resourcesWarVoApi:getCurMapData().mapCellHNum+2
    local mapCellLNum=resourcesWarVoApi:getCurMapData().mapCellLNum+5
    local spSize = CCSizeMake(cellW,cellH)
    for k=1,mapCellHNum*mapCellLNum do
        local rand = math.random(1,14) 
        -- 随机第一帧
        local tmpSp = CCSprite:createWithSpriteFrameName("worldMap_"..rand..".png")
        tmpSp:setOpacity(100)
        tmpSp:setAnchorPoint(ccp(0,0))
        local x = (k%mapCellHNum-1)*spSize.width
        local y = math.floor(k/mapCellHNum)*spSize.height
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
end


function resourceWarMap:dispose()
    self.clayer=nil
    self.sceneSp=nil
    self.touchArr={}
    self.multTouch=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.startPos=ccp(0,0)
    self.topPos=ccp(0,0)
    self.minScale=0.75
    self.maxScale=1
    self.isMoving=false
    self.autoMoveAddPos=nil
    self.zoomMidPosForWorld=nil
    self.zoomMidPosForSceneSp=nil
    self.touchEnable=true
    self.isMoved=false
    self.curPos=nil
    self.sceneScale=nil

    self.lastTouchDownPoint=ccp(0,0)
    self.mapMoveDisPos=ccp(0,0)
    self.startDeaccleary=false
    
    self.mapDataCfg=nil
    self.chapterId=nil
    self.cellTb=nil

end

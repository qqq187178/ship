TDMap={}

function TDMap:new(cell, layerNum, mapDataCfg)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerNum=layerNum
    self.mapDataCfg=mapDataCfg
    self.chapterId=mapDataCfg.chapterId

    self:initBigMap(cell)
    return nc
end

function TDMap:initBigMap(cell)
    self.tvW=G_SW
    self.tvH=G_SH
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

function TDMap:eventHandler(handler,fn,idx,cel)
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

function TDMap:initBigMap2(cell)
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

    -- if self.mapDataCfg.chapterId==3 then
        for i=1,9 do
            local xNum=(i-1)%3
            local sx=mapW/3*xNum-xNum
            local sy=mapH-mapH/3*math.ceil(i/3)
            -- 这张图拼上有黑缝，特殊处理下

            print("sdljflsfjdlf", self.mapDataCfg.chapterId, i)
            if self.mapDataCfg.chapterId==20004 then
                if i==1 or i==2 or i==3 then
                    sy=sy-8
                elseif i==7 or i==8 or i==9 then
                    sy=sy+6
                end
            end
            local mapName="map"..self.mapDataCfg.chapterId
            local picPath="public/towerDefence/map/"..mapName.."/"..mapName.."_"..i..".jpg"
            G_addSp_noPlist(self.sceneSp, picPath, ccp(sx,sy))
        end
    -- else
    --     G_addSp_noPlist(self.sceneSp, "public/towerDefence/map/map"..self.mapDataCfg.chapterId..".jpg", ccp(0,0))
    -- end
    self.minScale=math.max(G_SW/mapW, G_SH/mapH)
    self.maxScale=1

    local curChapterCfg=TDSelectChapterVoApi:getChaptInfoById(self.chapterId).cfg
    self.sceneScale=curChapterCfg.mapRate
    self.sceneSp:setScale(self.sceneScale)
    self.curPos=self.curPos or ccp(-1*curChapterCfg.initCenter[1], -1*curChapterCfg.initCenter[2]-G_SH)

    self.mapCellnode = CCSpriteBatchNode:create("public/towerDefence/tdMapCell.pvr.ccz")
    self.sceneSp:addChild(self.mapCellnode)
    TDMapVoApi:setMapCellNode(self.mapCellnode)

    self.mapMainNode=CCNode:create()
    self.sceneSp:addChild(self.mapMainNode,2)
    TDMapVoApi:setMapMainNode(self.mapMainNode)

    self.mapTowerNode=CCNode:create()
    self.sceneSp:addChild(self.mapTowerNode,3)
    TDMapVoApi:setMapTowerNode(self.mapTowerNode)

    self.mapEffNode=G_getLayer()
    self.sceneSp:addChild(self.mapEffNode,4)
    TDMapVoApi:setMapEffNode(self.sceneSp)

    self.clayer:setContentSize(self.sceneSp:getContentSize())
    
    cell:addChild(self.clayer)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end

    self.clayer:registerScriptTouchHandler(tmpHandler,false,(-(self.layerNum - 1) * 20 - 2),false)
    self:focus()

    self:initMap3(cell)
end

function TDMap:showFocus(sx, sy)
    self.curPos=ccp(sx, sy)
    self.clayer:setPosition(self.curPos)
    self:checkBound()
end

function TDMap:initMap3()
    -- local function attHandler(a,b,tag)
        
    -- end
    -- G_addSp(self.mapMainNode, ccp(cfg.location[1],cfg.location[2]), self.hasChapter==0 and "ac_hglx_chapter3.png" or "ac_hglx_chapter4.png" , {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=attHandler, childNum=2, scale=2})

    local mapX=self.startPos.x
    local mapY=self.startPos.y
    local cellW=self.mapDataCfg.mapGridW
    local cellH=self.mapDataCfg.mapGridH
    local totalLen=#self.mapDataCfg.mapFlagArr
    self.cellTb={}
    local mapArr=TDMapSceneVoApi:getCurMapData().mapFlagArr
    for idx=1,totalLen do
        if mapArr[idx]~=0 then
            local newVo=TDCellVo:new(idx, mapX, mapY, cellW, cellH)
            local cell=TDCell:new(newVo)
            local cellSp=cell:init(self.layerNum)
            -- table.insert(self.cellTb, cell)
            self.cellTb[idx]=cell

            -- --test--
            -- cell.lb=G_addLb(self.sceneSp, ccp(mapX+newVo.sx, mapY+newVo.sy), newVo.id.."\n"..newVo.hNum.."-"..newVo.lNum, 16, {anchorCcp=ccp(0.5,0.5), childNum=100, fColor=G_ColorRed})
            -- --test--
        end
    end
    TDMapVoApi:setMapCell(self.cellTb)
end

function TDMap:tick()
    
end

function TDMap:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=2 then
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
             if TDGuideMgr.preStep<TDGuideMgr.stepNum_end and TDMapSceneVoApi:getIsOther()==nil then
                do return end
             end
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
       end
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function TDMap:fastTick()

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


function TDMap:checkBound(pos)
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

function TDMap:focus()
    self.clayer:setPosition(self.curPos)
    self:checkBound()
end


function TDMap:dispose()
    for i=1,9 do
        local mapName="map"..self.mapDataCfg.chapterId
        local picPath="public/towerDefence/map/"..mapName.."/"..mapName.."_"..i..".jpg"
        G_rj(picPath)
        print("remove......", picPath)
    end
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

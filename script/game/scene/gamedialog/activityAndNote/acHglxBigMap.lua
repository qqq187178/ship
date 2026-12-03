function acHglxDialog:initBigMap(cell)
    self.clayer=nil
    self.sceneSp=nil
    self.touchArr={}
    self.multTouch=false
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.topPos=ccp(0,0)
    self.curPos=self.curPos or ccp(-1150+320,0)
    self.minScale=0.5
    self.maxScale=1
    self.isMoving=false
    self.autoMoveAddPos=nil
    self.zoomMidPosForWorld=nil
    self.zoomMidPosForSceneSp=nil
    self.touchEnable=true
    self.isMoved=false
    self.lastTouchDownPoint=ccp(0,0)
    self.mapMoveDisPos=ccp(0,0)
    self.startDeaccleary=false
    self.sceneScale=self.sceneScale or 1
    self.isShowSuper=false

    self.startPos=ccp(0,0)

    self.isInit=false

    --加载资源
    self.clayer=CCLayer:create()

    self.sceneSp=G_addSp_noPlist(self.clayer, "public/achglx/acHglxMap.jpg", ccp(0,0))
    
    -- spriteController:addPlist("boatImage/pressedPkg/accessoryImageNew.plist")
    -- spriteController:addTexture("boatImage/pressedPkg/accessoryImageNew.pvr.ccz")
    -- local cityTexture=spriteController:getTexture("boatImage/pressedPkg/accessoryImageNew.pvr.ccz")
    -- cityTexture:setAliasTexParameters()
    -- self.chapterNode=CCSpriteBatchNode:createWithTexture(cityTexture,25)
    -- self.chapterNode:setAnchorPoint(ccp(0,0))
    -- self.chapterNode:setPosition(ccp(0,0))
    -- self.sceneSp:addChild(self.chapterNode)

    self.chapterNode = CCSpriteBatchNode:create("public/achglx/achglxMap.png")
    self.sceneSp:addChild(self.chapterNode,2)

    self.clayer:setContentSize(self.sceneSp:getContentSize())
    
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(G_SW,G_SH-270))
    clipper:setAnchorPoint(ccp(0,0))
    clipper:setPosition(0,0)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(G_SW,G_SH-270),1,1)
    clipper:setStencil(stencil) --遮罩
    clipper:addChild(self.clayer)

    cell:addChild(clipper)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end

    self.clayer:registerScriptTouchHandler(tmpHandler,false,(-(self.layerNum - 1) * 20 - 2),false)
    self:focus()
    self:initChapter()
end

function acHglxDialog:initSuperChapter()
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg.superChapter
    self.isShowSuper=true
    local function attHandler(a,b,tag)
        if self.hasChapter==0 then
            if vo.a1>0 or vo.a2>0 or vo.a3>0 or vo.a4>0 then
                local function refreshFun()
                    self:update()
                end

                acHglxChapter1Dialog:showDialog(self.layerNum, cfg.chapterId, refreshFun)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb31"),30)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_superBoss_tip"),30)
        end
    end

    if cfg then
        if acHglxVoApi:getUiVersion() == 2 then
            G_addSp(self.chapterNode, ccp(cfg.location[1],cfg.location[2]), self.hasChapter==0 and "ac_hglx_chapter3_2.png" or "ac_hglx_chapter4_2.png" , {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=attHandler, childNum=2, scale=2})  
        else
            G_addSp(self.chapterNode, ccp(cfg.location[1],cfg.location[2]), self.hasChapter==0 and "ac_hglx_chapter3.png" or "ac_hglx_chapter4.png" , {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=attHandler, childNum=2, scale=2})
        end  
    end
end

function acHglxDialog:tick()
    local vo=acHglxVoApi:getAcVo()
    if vo.level[vo.acCfg.bigBoss]<=0 and self.isShowSuper==false and self.isInit==true then
        self:initSuperChapter()
    end
end

function acHglxDialog:getMapPic(chapterId, ctype)
    local imgTb1
    local imgTb2
    if acHglxVoApi:getUiVersion() == 2 then
        imgTb1={"ac_hglx_chapter1_2.png", "ac_hglx_chapter3_2.png", "ac_hglx_chapter5_2.png"}
        imgTb2={"ac_hglx_chapter2_2.png", "ac_hglx_chapter4_2.png", "ac_hglx_chapter6_2.png"}
    else
        imgTb1={"ac_hglx_chapter1.png", "ac_hglx_chapter3.png", "ac_hglx_chapter5.png"}
        imgTb2={"ac_hglx_chapter2.png", "ac_hglx_chapter4.png", "ac_hglx_chapter6.png"}
    end

    
    if chapterId==1 then
        return "ac_hglx_start.png",true
    elseif chapterId==999 then
        return imgTb1[ctype]
    end
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg
    local condition=cfg.mapList[chapterId].condition
    local isPass=false
    for k,v in pairs(condition) do
        if vo.level[v]<cfg.passHp then
            isPass=true
        end
    end
    if isPass then
        return imgTb1[ctype],true
    else
        return imgTb2[ctype],false
    end
end

function acHglxDialog:initChapter()
    self.isInit=true
    local vo=acHglxVoApi:getAcVo()
    local cfg=vo.acCfg

    local clkTb={}
    for k2,v2 in pairs(cfg.cloudList) do
        local isLock=true
        for k3,v3 in pairs(v2.condition) do
            local pic,isPass=self:getMapPic(v3, 1)
            if isPass==true then
                isLock=false
            end
        end

        if isLock==true then
            for k4,v4 in pairs(v2.unlock) do
                local obj={}
                obj['a'..v4]=1
                table.insert(clkTb, obj)
            end
            G_addSp(self.chapterNode, ccp(v2.location[1],v2.location[2]), "ac_hglx_cloud.png", {anchorCcp=ccp(0.5,0.5), scale=2, childNum=3})  
        end
    end

    local function chapterHandler(a,b,tag)
        -- acHglxVoApi:goFight(tag,function()end)
        -- do return end
        local pic,isPass=self:getMapPic(tag, 1)
        local chapterCfg=cfg.mapList[tag]
        if tag==1 or clkTb['a'..tag] then
            return
        elseif vo.level[tag]<=0 and cfg.mapList[tag].isboss==nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb17"),30)
            do return end
        elseif isPass==false then
            if cfg.mapList[tag].isboss==2 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb25",{cfg.passHp*100}),30)
            else
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb16",{cfg.passHp*100}),30)
            end
            do return end
        elseif isPass==true and cfg.mapList[tag].isboss==2 then
            local isPass2=true
            for k,v in pairs(cfg.littleBoss) do
                if vo.level[v]>0 then
                    isPass2=false
                end
            end
            if isPass2==false then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_hglx_lb25",{cfg.passHp*100}),30)
                do return end
            end
        end
        local function refreshFun()
            self:update()
        end

        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.hglx then
                acHglxVoApi:updateData(sData.data.hglx)
                acHglxChapter1Dialog:showDialog(self.layerNum, tag, refreshFun, sData.data.hglx.rank)
            end
        end
        socketHelper:hglx_rank(4, realSwitchSubTab)
    end
    self.hasChapter=0
    self.hasNum1=0
    self.hasNum2=0
    self.hasNum3=0
    local uiVersion = acHglxVoApi:getUiVersion()
    for k,v in pairs(cfg.mapList) do
        local posTb=ccp(v.location[1], v.location[2])
        local ctype=v.isboss and v.isboss+1 or 1
        local zType=v.matchBomb and v.matchBomb or 0
        local pic,isPass=self:getMapPic(k, ctype)
        if vo.level[k]>0 then
            self.hasChapter=self.hasChapter+1
            self["hasNum"..ctype]=self["hasNum"..ctype]+1
        end
        if isPass and vo.level[k]<cfg.passHp and v.unLock then
            for k2,v2 in pairs(v.unLock) do
                local x1,y1=v.location[1],v.location[2]
                local x2,y2=cfg.mapList[v2].location[1],cfg.mapList[v2].location[2]
                local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))
                local rotationNum=90-math.atan2(y2-y1,x2-x1)*180/math.pi
                -- local midX,midY=(x2-x1)*0.5,(y1-y2)*0.5
                local lineSp=G_addSp(self.chapterNode, ccp(x1,y1), "ac_hglx_line.png", {anchorCcp=ccp(0.5,0)})
                lineSp:setScaleY(disNum/10)
                lineSp:setRotation(rotationNum)
            end
        end

        local areaSp=G_addSp(self.chapterNode, posTb, pic, {anchorCcp=ccp(0.5,0.5), layerNum=self.layerNum, touchNum=2, callFun=chapterHandler, tag=k, childNum=2, scale=(ctype==3 and 1.5 or 1)})  

         --test
        -- G_addLb(self.sceneSp, posTb, k, 20, {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed, childNum=100})
        --test

        if k~=1 then
            if vo.level[k]<=0 then
                G_addSp(areaSp, ccp(areaSp:getContentSize().width*0.5,areaSp:getContentSize().height*0.5), "ac_hglx_gou.png", {anchorCcp=ccp(0.5,0.5), childNum=3})
            else
                if isPass then
                    G_addPro(areaSp, ccp(0,-5), "ac_hglx_small_pro.png", "ac_hglx_small_proBkg.png", vo.level[k], 1, {anchorCcp=ccp(0.5,1), childNum=2})
                end
                if zType>0 then
                    local bulletPic = "ac_hglx_bullet"..zType..".png"
                    if uiVersion == 2 or uiVersion == 3 then
                        bulletPic = "ac_hglx_bullet"..zType.."_2.png"
                    end
                    G_addSp(areaSp, ccp(areaSp:getContentSize().width,areaSp:getContentSize().height), bulletPic, {anchorCcp=ccp(0.5,0.5), childNum=3, scale=0.5})
                end
            end
        end
    end

end

function acHglxDialog:touchEvent(fn,x,y,touch)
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
             -- if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<5 then
             --     self.isMoved=false
             --     do
             --        return
             --     end
             -- end

            -- 部分安卓设备可能存在灵敏度问题
            if G_isIOS()==false then
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<13 then
                    do return end
                end
            else
                if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<50 then
                    do return end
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

function acHglxDialog:fastTick()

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


function acHglxDialog:checkBound(pos)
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
     elseif tmpPos.y<(self.tvH-270-self.sceneSp:boundingBox().size.height+self.topPos.y)  then
         tmpPos.y=self.tvH-270-self.sceneSp:boundingBox().size.height+self.topPos.y
     end
     --print("tmpPos: ",tmpPos.x, tmpPos.y)
     self.curPos=tmpPos
     if pos==nil then
        self.clayer:setPosition(tmpPos)
     else
        return tmpPos
     end
end

function acHglxDialog:focus()
    self.clayer:setPosition(self.curPos)
    self:checkBound()
end


function acHglxDialog:dispose()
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

    self.lastTouchDownPoint=ccp(0,0)
    self.mapMoveDisPos=ccp(0,0)
    self.startDeaccleary=false
    self.isShowSuper=false
    self.isInit=false

end

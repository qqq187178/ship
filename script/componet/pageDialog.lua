pageDialog={}
function pageDialog:new()
    local nc={
            container,
            layerNum,
            leftBtn,
            rightBtn,
            page,
            list,
            isAnimation,
            turnInterval=0.3,   --翻页时间
            callback,

            bgLayer,
            sceneSp,
            touchArr={},
            multTouch=false,
            firstOldPos,
            secondOldPos,
            startPos=ccp(0,0),
            isMoving=false,
            autoMoveAddPos,
            zoomMidPosForWorld,
            zoomMidPosForSceneSp,
            touchEnable=true,
            isMoved=false, 
            lastTouchDownPoint=ccp(0,0),
            touchEnabledSp=nil,
            moveMinDis=50,     --翻页手指滑动距离
            notCheckListLen = nil, -- 是否检测list的长度
          }
    setmetatable(nc,self)
    self.__index=self
    return nc
end

--param callback: 翻页完毕之后的回调函数,可以为nil
--param leftBtnPos: 左按钮的位置,可以为nil
--param rightBtnPos: 右按钮的位置,可以为nil
--specialShowTb:特殊显示 特殊动画使用，第一个位置：判定是否不触发触摸动画，第二个位置：告知使用效果ID，如有添加 自行新增ID (目前ID有：2,3)，第三个位置：传入自己使用的参数   specialShowTb[3][3]：不使用循环切页（true）
function pageDialog:create(bgSrc,size,inRect,container,pos,layerNum,page,list,isShowBg,isShowPageBtn,callback,leftBtnPos,rightBtnPos,movedCallback,priority,touchRect,btnSrc,isRotation,specialShowTb,moveMinDis,notCheckListLen,zOrder)
    self.container=container
    self.layerNum=layerNum
    self.page=page or 1
    self.list=list or {}
    self.startPos=pos
    self.bgSize=size
    self.callback=callback
    self.touchRect=touchRect
    self.specialShowTb = specialShowTb
    self.notCheckListLen = notCheckListLen
    if specialShowTb and specialShowTb[1] then
        self.isNoTouch =specialShowTb[1]
    end
    self.movedCallback = movedCallback
    if moveMinDis then
        self.moveMinDis=moveMinDis
    end
    if specialShowTb and specialShowTb[4] then
        self.turnInterval = specialShowTb[4]
    end

    local function touchHander()
        
    end
    -- self.bgLayer=LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    -- self.bgSize=size
    -- self.bgLayer:setContentSize(size)
    -- self.bgLayer:setIsSallow(false)
    -- self.bgLayer:setTouchPriority(-(layerNum-1)*20-1)
    -- self.bgLayer:setPosition(pos)
    -- container:addChild(self.bgLayer)

    -- self.bgLayer=CCLayer:create()
    self.bgLayer=CCLayer:create()
    self.sceneSp=LuaCCScale9Sprite:createWithSpriteFrameName(bgSrc,inRect,touchHander)
    self.sceneSp:setContentSize(size)
    self.sceneSp:setIsSallow(false)
    -- self.sceneSp:setTouchPriority(-(layerNum-1)*20-1)
    -- self.sceneSp:setPosition(self.startPos)
    -- container:addChild(self.sceneSp)

    self.sceneSp:setAnchorPoint(ccp(0,0))
    self.sceneSp:setPosition(ccp(0,0))
    self.bgLayer:addChild(self.sceneSp,1)
    if isShowBg==false then
        self.sceneSp:setOpacity(0)
    end

    if G_isIphone5()==true then
        -- self.sceneSp:setScaleY(1.17)
    end
    self.bgLayer:setContentSize(CCSizeMake(self.sceneSp:getContentSize().width,self.sceneSp:getContentSize().height))
    -- self.bgLayer:setAnchorPoint(ccp(0.5,0.5))
    self.bgLayer:setPosition(self.startPos)
    -- self.bgLayer:addChild(self.bgLayer,3)
    
    self.bgLayer:setTouchEnabled(true)
    --self.sceneSp:setScale(self.minScale)

    local function tmpHandler(...)
       if self.isNoTouch ==nil or self.isNoTouch ==false then
           return self:touchEvent(...)
       end
    end

    --self.bgLayer:registerScriptTouchHandler(tmpHandler,false,-1,false)
    if priority then
        self.bgLayer:registerScriptTouchHandler(tmpHandler,false,priority,false)
        self.bgLayer:setTouchPriority(priority)
    else
        self.bgLayer:registerScriptTouchHandler(tmpHandler,false,-(self.layerNum-1)*20-2,false)
        self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-2)
    end
    
    if zOrder then
        self.container:addChild(self.bgLayer, zOrder)
    else
        self.container:addChild(self.bgLayer)
    end

    -- self.container:addChild(self.bgLayer,3)
    -- self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    
    local function touch()
    end
    --self.touchEnabledSp=CCLayer:create()
    self.touchEnabledSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
    self.touchEnabledSp:setAnchorPoint(ccp(0,0))
    self.touchEnabledSp:setContentSize(G_VisibleSize)
    self.touchEnabledSp:setPosition(self.startPos)
    self.touchEnabledSp:setIsSallow(true)
    self.touchEnabledSp:setTouchPriority(-(self.layerNum-1)*20-6)
    self.container:addChild(self.touchEnabledSp,3)
    self.touchEnabledSp:setOpacity(0)
    self.touchEnabledSp:setPosition(ccp(10000,0))



    local px,py=pos.x,pos.y

    local tx,ty
    for k,v in pairs(list) do
        if self.page==k then
            v:setVisible(true)
            -- v:setPosition(getCenterPoint(self.bgLayer))
            tx,ty=v:getPosition()
        else
            v:setVisible(false)
            v:setPosition(ccp(10000,0))
        end
    end

    -- local lPos=ccp(self.bgLayer:getContentSize().width/2-self.bgSize.width,self.bgLayer:getContentSize().height/2)
    -- local rPos=ccp(self.bgLayer:getContentSize().width/2+self.bgSize.width,self.bgLayer:getContentSize().height/2)
    self.lPos=ccp(tx-G_VisibleSizeWidth,ty)
    self.rPos=ccp(tx+G_VisibleSizeWidth,ty) 
    self.cPos=ccp(tx,ty)

    if isShowPageBtn==nil then
        isShowPageBtn=true
    end
    if isShowPageBtn==true then
        local function leftPageHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if self.isAnimation==true or (battleScene and battleScene.isBattleing==true) then
                do return end
            end

            PlayEffect(audioCfg.mouseClick)

            self:leftPage()

        end
        local scale=1
        if btnSrc then
            if type(btnSrc) == "table" then
                self.leftBtn=GetButtonItem(btnSrc[1],btnSrc[1],btnSrc[1],leftPageHandler,11,nil,nil)
            else
                self.leftBtn=GetButtonItem(btnSrc,btnSrc,btnSrc,leftPageHandler,11,nil,nil)
            end
        else
            self.leftBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",leftPageHandler,11,nil,nil)
        end
        self.leftBtn:setScale(scale)
        local leftMenu=CCMenu:createWithItem(self.leftBtn)
        leftMenu:setAnchorPoint(ccp(0.5,0.5))
        leftMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        container:addChild(leftMenu,1)
        if(leftBtnPos~=nil)then
            leftMenu:setPosition(leftBtnPos)
        else
            leftMenu:setPosition(ccp(px,py+size.height/2))
        end

        

        local tipSpL = CCSprite:createWithSpriteFrameName("NumBg.png")
        tipSpL:setAnchorPoint(ccp(0.5,0.5))
        self.leftBtn:addChild(tipSpL)
        tipSpL:setTag(444)
        tipSpL:setPosition(self.leftBtn:getContentSize().width-5,self.leftBtn:getContentSize().height-5)
        tipSpL:setVisible(false)

        local posX,posY=leftMenu:getPosition()
        local posX2=posX+20

        local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(mvTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        leftMenu:runAction(CCRepeatForever:create(seq))

        local function rightPageHandler()
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end

            if self.isAnimation==true or (battleScene and battleScene.isBattleing==true) then
                do return end
            end

            PlayEffect(audioCfg.mouseClick)
            
            self:rightPage()

        end
        if btnSrc then 
            if type(btnSrc) == "table" then
                self.rightBtn=GetButtonItem(btnSrc[2],btnSrc[2],btnSrc[2],rightPageHandler,11,nil,nil)
            else
                self.rightBtn=GetButtonItem(btnSrc,btnSrc,btnSrc,rightPageHandler,11,nil,nil)
                self.rightBtn:setRotation(180)
            end
        else
            self.rightBtn=GetButtonItem("leftBtnGreen.png","leftBtnGreen.png","leftBtnGreen.png",rightPageHandler,11,nil,nil)
            self.rightBtn:setRotation(180)
        end
        

        self.rightBtn:setScale(scale)
        local rightMenu=CCMenu:createWithItem(self.rightBtn)
        rightMenu:setAnchorPoint(ccp(0.5,0.5))
        rightMenu:setTouchPriority(-(self.layerNum-1)*20-4)
        -- self.bgLayer:addChild(rightMenu,1)
        container:addChild(rightMenu,1)
        -- rightMenu:setPosition(ccp(px+size.width/2,py))
        if(rightBtnPos~=nil)then
            rightMenu:setPosition(rightBtnPos)
        else
            rightMenu:setPosition(ccp(px+size.width,py+size.height/2))
        end

        local tipSpR = CCSprite:createWithSpriteFrameName("NumBg.png")
        tipSpR:setAnchorPoint(ccp(0.5,0.5))
        tipSpR:setRotation(180)
        self.rightBtn:addChild(tipSpR)
        tipSpR:setTag(444)
        tipSpR:setPosition(self.rightBtn:getContentSize().width-5,5)
        tipSpR:setVisible(false)

        local posX,posY=rightMenu:getPosition()
        local posX2=posX-20

        local mvTo=CCMoveTo:create(0.5,ccp(posX,posY))
        local fadeIn=CCFadeIn:create(0.5)
        local carray=CCArray:create()
        carray:addObject(mvTo)
        carray:addObject(fadeIn)
        local spawn=CCSpawn:create(carray)

        local mvTo2=CCMoveTo:create(0.5,ccp(posX2,posY))
        local fadeOut=CCFadeOut:create(0.5)
        local carray2=CCArray:create()
        carray2:addObject(mvTo2)
        carray2:addObject(fadeOut)
        local spawn2=CCSpawn:create(carray2)

        local seq=CCSequence:createWithTwoActions(spawn2,spawn)
        rightMenu:runAction(CCRepeatForever:create(seq))


    end

    self.touchEnable=true
    self.isMoved=false 

    if specialShowTb then 
        if specialShowTb[3][3] == true then
            if self.page == 1 then
                self.leftBtn:setEnabled(false)
                self.leftBtn:setVisible(false)
                self.rightBtn:setEnabled(true)
                self.rightBtn:setVisible(true)
            end
            if self.page == specialShowTb[3][2] then
                self.rightBtn:setEnabled(false)
                self.rightBtn:setVisible(false)
                self.leftBtn:setEnabled(true)
                self.leftBtn:setVisible(true)
            end
        end
        if specialShowTb[2] ==2 then
            self:UseIconBtnChoosePage()
        elseif specialShowTb[2] ==3 then
            self:UseIconBtnChooseSecondPage()
        elseif specialShowTb[2] ==4 then
            self:AllUseChoosePage()
        end
        if specialShowTb[3][5] == true then
            self.leftBtn:setEnabled(self.page > 1)
            self.leftBtn:setVisible(self.page > 1)
            self.rightBtn:setEnabled(self.page < SizeOfTable(self.list))
            self.rightBtn:setVisible(self.page < SizeOfTable(self.list))
        end
    end

    return self.bgLayer
end

function pageDialog:UseIconBtnChoosePage( )--self.sceneSp
    if self.specialShowTb[3][1] =="double11" or self.specialShowTb[3][1] =="sgshop" or self.specialShowTb[3][1] =="double112018" or self.specialShowTb[3][1] =="double112019" then
        self.menuItemTb_up ={}
        self.menuItemTb_down ={}
        local ownIdx = self.specialShowTb[3][2]
        local midFun = self.callback
        local function callback2()
            if midFun then
                midFun(self.page)
            end
            for i=1,ownIdx do
                if i == self.page then
                    self.menuItemTb_up[i]:setVisible(false)
                    self.menuItemTb_down[i]:setVisible(true)
                else
                    self.menuItemTb_up[i]:setVisible(true)
                    self.menuItemTb_down[i]:setVisible(false)
                end
            end
        end
        self.callback = callback2
        local function btnIconCallback(tag,object)
            print("tag===>>>",tag)
            if self.isAnimation==true then
                do return end
            end
            for i=1,ownIdx do
                if i == tag then
                    self.menuItemTb_up[i]:setVisible(false)
                    self.menuItemTb_down[i]:setVisible(true)
                else
                    self.menuItemTb_up[i]:setVisible(true)
                    self.menuItemTb_down[i]:setVisible(false)
                end
            end
            if tag >self.page then
                self:rightPage(nil,tag)
            elseif tag < self.page then
                self:leftPage(nil,tag)
            end
        end
        local sw=116
        local scale=1
        if ownIdx==6 then
            sw=sw*0.8
            scale=0.8
        elseif ownIdx==7 then
            sw=sw*0.7
            scale=0.7
        end
        local btnUp,btnDown="double11_pic_up_","double11_pic_down_"
        if self.specialShowTb[3][1] =="double112019" then
            local vo=acDouble112019VoApi:getAcVo()

            btnUp = "ac_double112019_up_"
            btnDown = "ac_double112019_down_"
            -- if self.specialShowTb[3][3] and self.specialShowTb[3][3] >= 4 and self.specialShowTb[3][4] ~= 2 then
            --     btnUp = "ac_double112019_up_new_"
            --     btnDown = "ac_double112019_down_new_"
            --     if self.specialShowTb[3][3] == 12 or self.specialShowTb[3][3] == 13 then
            --         btnUp = "ac_double112023_up_"
            --         btnDown = "ac_double112023_down_"
            --     end
            -- end
            -- if self.specialShowTb[3][4] == 2 then
            --     btnUp = "ac_double112021_up_"
            --     btnDown = "ac_double112021_down_"
            -- end

            -- sw = 75
            -- if ownIdx==10 then
            --     sw=sw*0.8
            --     scale=0.8
            -- end
            -- if self.specialShowTb[3][4] == 3 then
            --     btnUp = "ac_double112022_up_"
            --     btnDown = "ac_double112022_down_"
            --     sw = 70
            --     scale = 1
            -- end
            -- local descVer = acDouble112019VoApi:getDescVer()
            -- if vo and vo.version >= 17 and descVer then
            --     btnUp = "ac_double112024_up"..descVer.."_"
            --     btnDown = "ac_double112024_down"..descVer.."_"
            --     sw = 70
            --     scale = 1
            -- end
            sw = 70
            scale = 1
            if self.specialShowTb[3][5] == 1 then
                btnUp = "ac_double112022_up_"
                btnDown = "ac_double112022_down_"
                sw = 70
                scale = 1
            elseif self.specialShowTb[3][5] == 5 then
            elseif self.specialShowTb[3][5] == 6 then
                btnUp = "ac_double112019_d6_up_"
                btnDown = "ac_double112019_d6_down_"
            end

        end

        for i=1,ownIdx do
            local otherData,whiShop
            if self.specialShowTb[3][1] =="sgshop" then
                otherData,whiShop = acSgshopVoApi:getwhiSelfShop(i)
                if acSgshopVoApi:getVersion()>2 and whiShop==3 then
                    whiShop=99
                end
            elseif self.specialShowTb[3][1] =="double112018" then
                otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(i)
                if whiShop==3 then
                    whiShop=99
                end
            elseif self.specialShowTb[3][1] =="double112019" then
                otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(i)
            else
                otherData,whiShop = acDouble11VoApi:getwhiSelfShop(i)
                if acDouble11VoApi:getVersion()>2 and whiShop==3 then
                    whiShop=99
                end
            end

            local btnIcon1 = CCSprite:createWithSpriteFrameName(btnDown..whiShop..".png") 
            local btnIcon2 = CCSprite:createWithSpriteFrameName(btnDown..whiShop..".png") 
            local btnIcon3 = CCSprite:createWithSpriteFrameName(btnDown..whiShop..".png") 
            local menuItemTb_up = CCMenuItemSprite:create(btnIcon1,btnIcon2,btnIcon3)
            table.insert(self.menuItemTb_up,menuItemTb_up)
            menuItemTb_up:registerScriptTapHandler(btnIconCallback)
            menuItemTb_up:setAnchorPoint(ccp(0,0))
            if self.specialShowTb[3][1] =="double112019" then
                menuItemTb_up:setAnchorPoint(ccp(0.5,0.5))
            end

            upMenu = CCMenu:createWithItem(menuItemTb_up)
            menuItemTb_up:setTag(i)
            upMenu:setScale(scale)
            upMenu:setAnchorPoint(ccp(0,0))
            upMenu:setTouchPriority(-(self.layerNum-1)*20-20)
            upMenu:setPosition(ccp(G_VisibleSizeWidth*0.5-ownIdx*sw*0.5+sw*(i-1),G_VisibleSizeHeight-300))
            self.sceneSp:addChild(upMenu)

            if self.specialShowTb[3][1] =="sgshop" or self.specialShowTb[3][1] =="double112018" then
                upMenu:setPositionY(G_VisibleSizeHeight-535)
            elseif self.specialShowTb[3][1] =="double112019" then
                upMenu:setPositionY(G_VisibleSizeHeight-515)
                upMenu:setPositionX(G_VisibleSizeWidth*0.5-ownIdx*sw*0.5+sw*(i-0.5))
            end

            local btnIcon1 = CCSprite:createWithSpriteFrameName(btnUp..whiShop..".png") 
            local btnIcon2 = CCSprite:createWithSpriteFrameName(btnUp..whiShop..".png") 
            local btnIcon3 = CCSprite:createWithSpriteFrameName(btnUp..whiShop..".png") 
            local menuItemTb_down = CCMenuItemSprite:create(btnIcon1,btnIcon2,btnIcon3)
            table.insert(self.menuItemTb_down,menuItemTb_down)
            menuItemTb_down:registerScriptTapHandler(btnIconCallback)
            menuItemTb_down:setAnchorPoint(ccp(0,0))
            if self.specialShowTb[3][1] =="double112019" then
                menuItemTb_down:setAnchorPoint(ccp(0.5,0.5))
            end
            
            downMenu = CCMenu:createWithItem(menuItemTb_down)
            menuItemTb_down:setTag(i)
            downMenu:setScale(scale)
            downMenu:setAnchorPoint(ccp(0,0))
            downMenu:setTouchPriority(-(self.layerNum-1)*20-20)
            downMenu:setPosition(ccp(G_VisibleSizeWidth*0.5-ownIdx*sw*0.5+sw*(i-1),upMenu:getPositionY()))
            self.sceneSp:addChild(downMenu)
            if self.specialShowTb[3][1] =="double112019" then
                downMenu:setPositionX(G_VisibleSizeWidth*0.5-ownIdx*sw*0.5+sw*(i-0.5))
            end

            if i ==1 then
                menuItemTb_down:setVisible(true)
                menuItemTb_up:setVisible(false)
            else
                menuItemTb_down:setVisible(false)
                menuItemTb_up:setVisible(true)
            end
        end
    end
    if self.specialShowTb[3][1] == "sjhx2" then
        
    end
end

function pageDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false or SizeOfTable(self.touchArr)>=1 or newGuidMgr:isNewGuiding()==true or self.isAnimation==true or (battleScene and battleScene.isBattleing==true) then
             return 0
        end
        if self.touchRect and self.touchRect.origin and self.touchRect.size and touch then
            local curTouchPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
            if curTouchPos.x>(self.touchRect.origin.x-self.touchRect.size.width/2) and curTouchPos.x<(self.touchRect.origin.x+self.touchRect.size.width/2) and curTouchPos.y>(self.touchRect.origin.y-self.touchRect.size.height/2) and curTouchPos.y<(self.touchRect.origin.y+self.touchRect.size.height/2) then
            else
                return 0
            end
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
        -- if self.touchEnable==false or newGuidMgr:isNewGuiding()==true or self.isAnimation==true then
        --      do
        --         return
        --      end
        -- end
        -- self.isMoved=true
        -- if self.multTouch==true then --双点触摸

        -- else --单点触摸
        --      local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        --      local moveDisPos=ccpSub(curPos,self.firstOldPos)
        --      local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)
        --       if (math.abs(moveDisTmp.y)+math.abs(moveDisTmp.x))<3 then
        --          self.isMoved=false
        --          do
        --             return
        --          end
        --      end
        --      self.autoMoveAddPos= ccp((curPos.x-self.firstOldPos.x)*3,0)
        --      -- local tmpPos=ccpAdd(ccp(self.bgLayer:getPosition()),ccp(moveDisPos.x,0))
        --      -- self.bgLayer:setPosition(tmpPos)
        --      self.firstOldPos=curPos
        --      self.isMoving=true
        -- end
    elseif fn=="ended" then
        if self.touchEnable==false or newGuidMgr:isNewGuiding()==true or self.isAnimation==true then
             do
                return
             end
        end
       if self.touchArr[touch]~=nil then
           self.touchArr[touch]=nil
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
            end
            if SizeOfTable(self.touchArr)>1 then
                self.multTouch=true
            else
                self.multTouch=false
            end
       end

       if self.multTouch==true then --双点触摸

       else --单点触摸
           local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
           local moveDisTmp=ccpSub(curPos,self.lastTouchDownPoint)

           if moveDisTmp.x>self.moveMinDis then
                self:leftPage(true)
           elseif moveDisTmp.x<-self.moveMinDis then
                self:rightPage(true)
           end
       end

       --[[
       if  self.isMoving==true then
            self.isMoving=false
            local tmpToPos=ccpAdd(ccp(self.bgLayer:getPosition()),self.autoMoveAddPos)
            -- tmpToPos=self:checkBound(tmpToPos)
            print("~~~~",tmpToPos.x,tmpToPos.y)
            local ccmoveTo=CCMoveTo:create(0.15,tmpToPos)
            local cceaseOut=CCEaseOut:create(ccmoveTo,3)
            self.bgLayer:runAction(cceaseOut)
       end
       ]]
    else
        self.touchArr=nil
        self.touchArr={}
    end
end

function pageDialog:AllUseChoosePage()
    if self.specialShowTb[3][1] =="vipDaily" then
        self.menuItemTb_up ={}
        self.menuItemTb_down ={}
        local ownIdx = self.specialShowTb[3][2]
        local midFun = self.callback
        
        local function callback2()
            if midFun then
                midFun(self.page)
            end
            
            if self.tvBtn then
                local cellwidth = 50
                local tableViewMoveNum = 0
                local limitNum = 9
                local milddleNum = math.ceil(limitNum/2)
                if self.page>(self.specialShowTb[3][2]-milddleNum) then
                    tableViewMoveNum = self.specialShowTb[3][2] - limitNum
                elseif self.page > milddleNum then
                    tableViewMoveNum = self.page - milddleNum
                end
                self:refreshTv(self.tvBtn,ccp(-cellwidth*tableViewMoveNum,0))
            end
        end
        self.callback = callback2
        self:initBottom()
    end
end

function pageDialog:initBottom()
  --底部按钮
    local function callbackBtn( ... )
    return self:eventHandlerBtns(...)
    end
    local cellwidth = 50
    local tableViewMoveNum = 0
    local limitNum = 9
    local milddleNum = math.floor(limitNum/2)
    if self.page>(self.specialShowTb[3][2]-milddleNum) then
        tableViewMoveNum = self.specialShowTb[3][2] - limitNum
    elseif self.page > milddleNum then
        tableViewMoveNum = self.page - milddleNum
    end

    local hdBtn= LuaEventHandler:createHandler(callbackBtn)
    self.tvBtn=LuaCCTableView:createHorizontalWithEventHandler(hdBtn,CCSizeMake(G_VisibleSizeWidth-180,60),nil)
    self.tvBtn:setPosition(ccp(80,10))
    self.tvBtn:setTableViewTouchPriority(-(self.layerNum-1)*20-22)
    self.bgLayer:addChild(self.tvBtn,5)
    self:refreshTv(self.tvBtn,ccp(-cellwidth*tableViewMoveNum,0))
end

function pageDialog:refreshTv(tv,newPos)
    local tableView = tolua.cast(tv,"LuaCCTableView")
    if tableView then
        tableView:reloadData()
        tableView:recoverToRecordPoint(newPos)
    end
end

function pageDialog:eventHandlerBtns(handler,fn,idx,cel)
   if fn=="numberOfCellsInTableView" then
        return playerVoApi:getMaxLvByKey("maxVip")+1
   elseif fn=="tableCellSizeForIndex" then
        return CCSizeMake(52,60)
   elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local selectedBg = CCSprite:createWithSpriteFrameName("newVip_btn_daily.png")
        selectedBg:setAnchorPoint(ccp(0.5,0.5))
        selectedBg:setPosition(ccp(0,25))
        cell:addChild(selectedBg)
        selectedBg:setVisible(false)

        local ownIdx = self.specialShowTb[3][2]

        local function btnIconCallback(tag,object)
            if self.isAnimation==true then
                do return end
            end
            if (tag+1) >self.page then
                self:rightPage(nil,tag+1)
            elseif (tag+1) < self.page then
                self:leftPage(nil,tag+1)
            end
        end

        local btnIcon1 = CCSprite:createWithSpriteFrameName("newVip_btn_daily.png") 
        local btnIcon2 = CCSprite:createWithSpriteFrameName("newVip_btn_daily.png") 
        local btnIcon3 = CCSprite:createWithSpriteFrameName("newVip_btn_daily.png") 
        local menuItemTb_up = CCMenuItemSprite:create(btnIcon1,btnIcon2,btnIcon3)
        table.insert(self.menuItemTb_up,menuItemTb_up)
        menuItemTb_up:registerScriptTapHandler(btnIconCallback)
        menuItemTb_up:setAnchorPoint(ccp(0,0))

        upMenu = CCMenu:createWithItem(menuItemTb_up)
        menuItemTb_up:setTag(idx)
        -- upMenu:setScale(scale)
        upMenu:setAnchorPoint(ccp(0,0))
        upMenu:setTouchPriority(-(self.layerNum-1)*20-22)
        upMenu:setPosition(ccp(0,0))
        cell:addChild(upMenu)

        local btnIcon1 = CCSprite:createWithSpriteFrameName("newVip_selectedBg_daily.png") 
        local btnIcon2 = CCSprite:createWithSpriteFrameName("newVip_selectedBg_daily.png") 
        local btnIcon3 = CCSprite:createWithSpriteFrameName("newVip_selectedBg_daily.png") 
        local menuItemTb_down = CCMenuItemSprite:create(btnIcon1,btnIcon2,btnIcon3)
        table.insert(self.menuItemTb_down,menuItemTb_down)
        menuItemTb_down:registerScriptTapHandler(btnIconCallback)
        menuItemTb_down:setAnchorPoint(ccp(0,0))
        menuItemTb_down:setAnchorPoint(ccp(0,0))
        
        downMenu = CCMenu:createWithItem(menuItemTb_down)
        menuItemTb_down:setTag(idx)
        -- downMenu:setScale(scale)
        downMenu:setAnchorPoint(ccp(0,0))
        downMenu:setTouchPriority(-(self.layerNum-1)*20-22)
        downMenu:setPosition(ccp(0,0))
        cell:addChild(downMenu)

        local vipLevelStr = GetTTFLabel(idx,20)
        vipLevelStr:setAnchorPoint(ccp(0.5,0.5))
        vipLevelStr:setPosition(ccp(cell:getContentSize().width/2+16,cell:getContentSize().height/2+16))
        cell:addChild(vipLevelStr,5)

        if idx+1 ==self.page then
            menuItemTb_down:setVisible(true)
            -- menuItemTb_up:setVisible(false)
        else
            menuItemTb_down:setVisible(false)
            -- menuItemTb_up:setVisible(true)
        end
        return cell
   elseif fn=="ccTouchBegan" then
       self.isMoved=false
       return true
   elseif fn=="ccTouchMoved" then
       self.isMoved=true
   elseif fn=="ccTouchEnded"  then
       
   end
end


function pageDialog:leftPage(isTouch,nextPage)
    if self.movedCallback then
        if self.movedCallback(1,isTouch)==false then
            do return end
        end
    end
    if self.isAnimation==true then
        do return end
    end
    self.touchEnabledSp:setPosition(self.startPos)
    -- if self.page>1 then
        self.isAnimation=true
        
        local turnPage=self.page-1
        if nextPage then
            turnPage =nextPage
        end
        if turnPage<=0 then
            turnPage=SizeOfTable(self.list)
        end
        local newItem=self.list[turnPage]
        local item=self.list[self.page]

        newItem:setVisible(true)
        newItem:setPosition(self.lPos)

        local function playEndCallback()
            item:setVisible(false)
            item:setPosition(ccp(10000,0))
            self.isAnimation=false
            self.page=turnPage
            if self.callback then
                self.callback(self.page)
            end
            self.touchEnabledSp:setPosition(ccp(10000,0))
        end
        
        local mvTo1=CCMoveTo:create(self.turnInterval,self.rPos)
        local mvTo2=CCMoveTo:create(self.turnInterval,self.cPos)
        local tempPos=ccp(self.cPos.x+50,self.cPos.y)
        local mvTo3=CCMoveTo:create(0.06,tempPos)
        local mvTo4=CCMoveTo:create(0.06,self.cPos)
        local callFunc=CCCallFuncN:create(playEndCallback)

        local acArr=CCArray:create()
        -- acArr:addObject(delay)
        acArr:addObject(mvTo1)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        item:runAction(seq)

        local acArr1=CCArray:create()
        acArr1:addObject(mvTo2)
        acArr1:addObject(mvTo3)
        acArr1:addObject(mvTo4)
        local seq1=CCSequence:create(acArr1)
        newItem:runAction(seq1)

        if self.specialShowTb and self.specialShowTb[3] and self.specialShowTb[3][3] then
            if self.specialShowTb[3][3] == true then
                if turnPage == 1 then
                    self.leftBtn:setEnabled(false)
                    self.leftBtn:setVisible(false)
                    self.rightBtn:setEnabled(true)
                    self.rightBtn:setVisible(true)
                else
                    self.leftBtn:setEnabled(true)
                    self.leftBtn:setVisible(true)
                    self.rightBtn:setEnabled(true)
                    self.rightBtn:setVisible(true)
                end
            end
        end

        if self.specialShowTb and self.specialShowTb[3] and self.specialShowTb[3][5] then
            if self.specialShowTb[3][5] == true then
                local lEnabled = (turnPage > 1)
                self.leftBtn:setEnabled(lEnabled)
                self.leftBtn:setVisible(lEnabled)
                local rEnabled = (turnPage < SizeOfTable(self.list))
                self.rightBtn:setEnabled(rEnabled)
                self.rightBtn:setVisible(rEnabled)
            end
        end
end

function pageDialog:rightPage(isTouch,nextPage,customCallback)
    if self.movedCallback then
        if self.movedCallback(2,isTouch)==false then
            do return end
        end
    end
    if self.isAnimation==true then
        do return end
    end
    self.touchEnabledSp:setPosition(self.startPos)
    -- if self.page<SizeOfTable(self.list) then
        self.isAnimation=true
        
        local turnPage=self.page+1
        if nextPage then
            turnPage =nextPage
        end
        if self.notCheckListLen~=true then
            if turnPage>SizeOfTable(self.list) then
                turnPage=1
            end
        end
        local newItem=self.list[turnPage]
        local item=self.list[self.page]

        newItem:setVisible(true)
        newItem:setPosition(self.rPos)

        local function playEndCallback()
            item:setVisible(false)
            item:setPosition(ccp(10000,0))
            self.isAnimation=false
            self.page=turnPage
            if self.callback then
                self.callback(self.page)
            end
            if customCallback then
                customCallback()
            end
            self.touchEnabledSp:setPosition(ccp(10000,0))
        end

        local mvTo1=CCMoveTo:create(self.turnInterval,self.lPos)
        local mvTo2=CCMoveTo:create(self.turnInterval,self.cPos)
        local tempPos=ccp(self.cPos.x-50,self.cPos.y)
        local mvTo3=CCMoveTo:create(0.06,tempPos)
        local mvTo4=CCMoveTo:create(0.06,self.cPos)
        local callFunc=CCCallFuncN:create(playEndCallback)

        local acArr=CCArray:create()
        -- acArr:addObject(delay)
        acArr:addObject(mvTo1)
        acArr:addObject(callFunc)
        local seq=CCSequence:create(acArr)
        item:runAction(seq)

        local acArr1=CCArray:create()
        acArr1:addObject(mvTo2)
        acArr1:addObject(mvTo3)
        acArr1:addObject(mvTo4)
        local seq1=CCSequence:create(acArr1)
        newItem:runAction(seq1)

        if self.specialShowTb and self.specialShowTb[3] and self.specialShowTb[3][3] then
            if self.specialShowTb[3][3] == true then
                if turnPage == SizeOfTable(self.list) then
                    self.rightBtn:setEnabled(false)
                    self.rightBtn:setVisible(false)
                    self.leftBtn:setEnabled(true)
                    self.leftBtn:setVisible(true)
                else
                    self.rightBtn:setEnabled(true)
                    self.rightBtn:setVisible(true)
                    self.leftBtn:setEnabled(true)
                    self.leftBtn:setVisible(true)
                end
            end
        end

        if self.specialShowTb and self.specialShowTb[3] and self.specialShowTb[3][5] then
            if self.specialShowTb[3][5] == true then
                local lEnabled = (turnPage > 1)
                self.leftBtn:setEnabled(lEnabled)
                self.leftBtn:setVisible(lEnabled)
                local rEnabled = (turnPage < SizeOfTable(self.list))
                self.rightBtn:setEnabled(rEnabled)
                self.rightBtn:setVisible(rEnabled)
            end
        end

    -- end

end

function pageDialog:hide()
    if self then
        self.touchEnable=false
    end
end
function pageDialog:show()
    if self then
        self.touchEnable=true
    end
end

function pageDialog:setEnabled(enabled)
    if(self)then
        self.leftBtn:setEnabled(enabled)
        self.leftBtn:setVisible(enabled)
        self.rightBtn:setEnabled(enabled)
        self.rightBtn:setVisible(enabled)
        self.touchEnable=enabled
    end
end

-- 屏蔽左滑按钮
function pageDialog:setBtnEnabled(btnType,flag)
    if btnType==1 then
        if self.leftBtn then
            self.leftBtn:setEnabled(flag)
            self.leftBtn:setVisible(flag)
        end
    else
        if self.rightBtn then
            self.rightBtn:setEnabled(flag)
            self.rightBtn:setVisible(flag)
        end
    end
end

function pageDialog:setBtnIconShow(btnType,flag)
    if btnType==1 then
        if self.leftBtn then
            local tipSp = tolua.cast(self.leftBtn:getChildByTag(444),"CCSprite")
            if tipSp then
                tipSp:setVisible(flag)
            end
        end
    else
        if self.rightBtn then
            local tipSp = tolua.cast(self.rightBtn:getChildByTag(444),"CCSprite")
            if tipSp then
                tipSp:setVisible(flag)
            end
        end
    end
end

function pageDialog:UseIconBtnChooseSecondPage( )--self.sceneSp "double11new"
    if self.specialShowTb[3][1] =="double11" or self.specialShowTb[3][1] =="sgshop" or self.specialShowTb[3][1] =="double112018" then
        self.menuItemTb ={}
        local ownIdx = self.specialShowTb[3][2]
        local btnMenu = CCMenu:create()
        local function btnIconCallback(tag,object)
            -- print("tag===>>>",tag)
            if self.isAnimation==true then
                do return end
            end
            for i=1,ownIdx do
                if i == tag then
                    self.menuItemTb[i]:setColor(ccc3(255,255,255))
                    self.menuItemTb[i]:setScale(1.2)
                else
                    self.menuItemTb[i]:setColor(ccc3(136,136,136))
                    self.menuItemTb[i]:setScale(1)
                end
            end
            if tag >self.page then
                self:rightPage(true,tag)
            elseif tag < self.page then
                self:leftPage(true,tag)
            end
        end
        for i=1,ownIdx do
            local otherData,whiShop
            if self.specialShowTb[3][1] =="sgshop" then
                otherData,whiShop = acSgshopVoApi:getwhiSelfShop(i)
            elseif self.specialShowTb[3][1] =="double112018" then
                otherData,whiShop = acDouble112018VoApi:getwhiSelfShop(i)
            elseif self.specialShowTb[3][1] =="double112019" then
                otherData,whiShop = acDouble112019VoApi:getwhiSelfShop(i)
            else
                otherData,whiShop = acDouble11NewVoApi:getwhiSelfShop(i)
            end
            local btnIcon1 = CCSprite:createWithSpriteFrameName("double11_pic_"..whiShop..".png") 
            local btnIcon2 = CCSprite:createWithSpriteFrameName("double11_pic_"..whiShop..".png") 
            local btnIcon3 = CCSprite:createWithSpriteFrameName("double11_pic_"..whiShop..".png") 
            local menuItem = CCMenuItemSprite:create(btnIcon1,btnIcon2,btnIcon3)
            table.insert(self.menuItemTb,menuItem)
            menuItem:setColor(ccc3(136,136,136))
            if i ==1 then
                menuItem:setColor(ccc3(255,255,255))
                menuItem:setScale(1.2)
            end
            menuItem:registerScriptTapHandler(btnIconCallback)
            menuItem:setAnchorPoint(ccp(0.5,0.5))
            btnMenu:addChild(menuItem,0,i)
        end
        btnMenu:alignItemsHorizontallyWithPadding(-4)
        btnMenu:setTouchPriority(-(self.layerNum-1)*20-20)
        btnMenu:setBSwallowsTouches(true)
        btnMenu:setPositionY(G_VisibleSizeHeight-255)        
        self.sceneSp:addChild(btnMenu)

        if self.specialShowTb[3][1] =="sgshop" or self.specialShowTb[3][1] =="double112018" or self.specialShowTb[3][1] =="double112019" then
            btnMenu:setPositionY(G_VisibleSizeHeight-490)
        end
    end
end


function pageDialog:refresh(page)
    if page>self.page then
        self:leftPage(nil,page)
    elseif page<self.page then
        self:rightPage(nil,page)
    end
end


function pageDialog:dispose() --释放方法
    if self.touchEnabledSp then
        self.touchEnabledSp:removeFromParentAndCleanup(true)
        self.touchEnabledSp=nil
    end
    self.callback=nil
    self.bgLayer=nil
    self.sceneSp=nil
    self.touchArr=nil
    self.multTouch=nil
    self.firstOldPos=nil
    self.secondOldPos=nil
    self.startPos=nil
    self.isMoving=nil
    self.autoMoveAddPos=nil
    self.zoomMidPosForWorld=nil
    self.zoomMidPosForSceneSp=nil
    self.touchEnable=nil
    self.isMoved=nil
    self.lastTouchDownPoint=nil

    self.layerNum=nil
    self.page=nil
    self.leftBtn=nil
    self.rightBtn=nil      
    self.isAnimation=nil
    self.turnInterval=nil
    self.moveMinDis=nil
    self.touchRect=nil
    self.isTouch =nil
    self.specialShowTb =nil
    self.menuItemTb =nil
    self.isNoTouch=nil
end

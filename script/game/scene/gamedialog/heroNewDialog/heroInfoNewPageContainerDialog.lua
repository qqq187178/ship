heroInfoNewPageContainerDialog=commonDialog:new()

function heroInfoNewPageContainerDialog:new(heroVo,parent,layerNum,selectedIndex,heroVoList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerTab1=nil    
    self.accessoryTab1=nil
    self.leftECNum=0

    self.layerNum=layerNum
    self.heroVo=heroVo
    self.parent=parent
    self.selectedIndex=selectedIndex
    self.heroVoList=heroVoList

    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage3.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage2.plist")
    -- CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    -- CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryImage.plist")

    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/pressedPkg/accessoryNew/accessoryImage5.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/ladder/ladderImage.plist")
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/serverWarLocal/serverWarLocalImage1.plist")

    -- require "luascript/script/game/newguid/accessoryGuideMgr"
    return nc
end

function heroInfoNewPageContainerDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
        v:removeFromParentAndCleanup(true)
        v = nil
    end

    self.panelLineBg:setVisible(false)

    if accessoryVoApi.dataNeedRefresh==true then
    else
        self:getDataByType(1)
    end
end

function heroInfoNewPageContainerDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==1) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
        elseif (self.selectedTabIndex==0) then
            self.topforbidSp:setContentSize(CCSizeMake(0, 0))
            self.bottomforbidSp:setContentSize(CCSizeMake(0, 0))
        elseif (self.selectedTabIndex==2) then
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-210))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 210))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 130))
        end
    end
end

function heroInfoNewPageContainerDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- local function callBack(...)
    -- end
    -- local hd= LuaEventHandler:createHandler(callBack)
    -- self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    -- self.tv:setPosition(ccp(30,165))

    -- local leftNum=accessoryVoApi:getLeftECNum()
    -- if(accessoryVoApi.unusedNum2~=nil and accessoryVoApi.unusedNum2>0)then
    --     self:setTipsVisibleByIdx(true,1,accessoryVoApi.unusedNum2)
    -- else
    --     self:setTipsVisibleByIdx(false,1,0)
    -- end

    G_WeakTb.heroInfoNewPageContainerDialog=self
end

function heroInfoNewPageContainerDialog:tabClick(idx,isEffect)
    if isEffect==false then
    else
        PlayEffect(audioCfg.mouseClick)
    end
    for k,v in pairs(self.allTabs) do
        if v:getTag()==idx then
            v:setEnabled(false)
            self.selectedTabIndex=idx
            self:getDataByType(idx+1)
        else
            v:setEnabled(true)
        end
    end
    self:resetForbidLayer()
end
function heroInfoNewPageContainerDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function heroInfoNewPageContainerDialog:getDataByType(type)
    -- self:hideTabAll()
    if type==nil then
        type=1
    end 
    if accessoryVoApi.dataNeedRefresh==true then
        local function onRequestEnd(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.accessory then
                    if self and self.bgLayer then
                        accessoryVoApi:onRefreshData(sData.data.accessory)
                        -- self:tabClick(type-1,false)
                        self:switchTab(type)
                    end
                end
            end
        end
        socketHelper:getAllAccesory(onRequestEnd)
    else
        -- for k,v in pairs(self.allTabs) do
        --     if v:getTag()==type-1 then
        --         v:setEnabled(false)
        --         self.selectedTabIndex=type-1
        --     else
        --         v:setEnabled(true)
        --     end
        -- end
        self:switchTab(type)
    end
end

function heroInfoNewPageContainerDialog:refresh( ... )
    self.parent:refresh()
end

function heroInfoNewPageContainerDialog:switchTab(type)
    if type==nil then
        type=1
    end
   	if self["accessoryTab"..type]==nil then
   		local tab
   		if(type==1)then
            require "luascript/script/game/scene/gamedialog/heroNewDialog/heroInfoNewPageListDialog"
	   		tab=heroInfoNewPageListDialog:new(self.heroVoList[self.selectedIndex],self,self.layerNum+1,self.selectedIndex,self.heroVoList)
	   	end
	   	self["accessoryTab"..type]=tab
	   	self["layerTab"..type]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..type])
   	end
    for i=1,1 do
    	if(i==type)then
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(0,0))
    			self["layerTab"..i]:setVisible(true)
    		end
    	else
    		if(self["layerTab"..i]~=nil)then
    			self["layerTab"..i]:setPosition(ccp(999333,0))
    			self["layerTab"..i]:setVisible(false)
    		end
    	end
    end
    if self and self.accessoryTab1 then
        if type==1 then
            self.accessoryTab1:showPageLayer()
        else
            self.accessoryTab1:hidePageLayer()
        end
    end
end


function heroInfoNewPageContainerDialog:tick()
    -- if self and self.bgLayer then
    --     if(accessoryVoApi.unusedNeedRefresh)then
    --         if(accessoryVoApi.unusedNum2~=nil and accessoryVoApi.unusedNum2>0)then
    --             self:setTipsVisibleByIdx(true,1,accessoryVoApi.unusedNum2)
    --         else
    --             self:setTipsVisibleByIdx(false,1,0)
    --         end
    --         accessoryVoApi.unusedNeedRefresh=false
    --         if(self.accessoryTab1~=nil)then
    --             self.accessoryTab1:refresh()
    --         end
    --     end
    -- end
end

-- --显示面板,加效果
-- function heroInfoNewPageContainerDialog:show()
--     if self.doorLayer~=nil then
--         self.doorLayer:setVisible(true)
--     end
--     local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
--     local function callBack()

--         self:resetTab()
--         self:doUserHandler()
--         self:initTableView()
--         self:resetForbidLayer()

--         if self and self.isCloseing==false then
--             if portScene.clayer~=nil then
--                 if sceneController.curIndex==0 then
--                     portScene:setHide()
--                 elseif sceneController.curIndex==1 then
--                     mainLandScene:setHide()
--                 elseif sceneController.curIndex==2 then
--                     worldScene:setHide()
--                 end
--                 mainUI:setHide()
--                 self:getDataByType()
--             end
--         end
--         base:cancleWait()

--         self:removeDoorSp(0.4)
--     end
--     base.allShowedCommonDialog=base.allShowedCommonDialog+1
--     table.insert(base.commonDialogOpened_WeakTb,self)
--     local delayTime = CCDelayTime:create(0.05)
--     local callFunc=CCCallFunc:create(callBack)
--     local acArr = CCArray:create()
--     acArr:addObject(moveTo)
--     acArr:addObject(delayTime)
--     acArr:addObject(callFunc)
--     local seq=CCSequence:create(acArr)
--     self.bgLayer:runAction(seq)
-- end

function heroInfoNewPageContainerDialog:removeDoorSp(delayTime)
    if self.doorLayer~= nil then
        if  delayTime==nil then
            delayTime = 0
        end
        --上半门向上移除屏幕
        local upDoorSp = tolua.cast(self.doorLayer:getChildByTag(1001),"CCSprite")
        if upDoorSp~=nil then
            -- 门把手
            local hander = tolua.cast(upDoorSp:getChildByTag(1003),"CCSprite")
            local function handerStopFunc()
                if hander then
                    hander:stopAllActions()
                    if littleHelperGuide and littleHelperGuide.isGuiding==true then
                        littleHelperGuide:toNextStep()
                    end
                end
            end
            local moveDelay = CCDelayTime:create(delayTime)
            local callFunc = CCCallFunc:create(handerStopFunc)
            local moveToUp1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,G_VisibleSize.height-50))
            local moveToUp2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,G_VisibleSize.height+10))
            local acArr = CCArray:create()
            acArr:addObject(moveDelay)
            acArr:addObject(callFunc)
            acArr:addObject(moveToUp1)
            acArr:addObject(moveToUp2)
            local seq = CCSequence:create(acArr)
            upDoorSp:runAction(seq)
        end
        --下半门向下移除屏幕
        local downDoorSp = tolua.cast(self.doorLayer:getChildByTag(1002),"CCSprite")
        if downDoorSp~=nil then
            local moveDelay = CCDelayTime:create(delayTime)
            local moveToDown1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,50))
            local moveToDown2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,20))
            local acArr = CCArray:create()
            acArr:addObject(moveDelay)
            acArr:addObject(moveToDown1)
            acArr:addObject(moveToDown2)
            local seq = CCSequence:create(acArr)
            downDoorSp:runAction(seq)
        end
    end
    -- 停止计时
    -- self.openDoorTime = -1
end

-- -- 重写次方法，则在init的时候不加载数据
-- function heroInfoNewPageContainerDialog:loadingData()

-- end

function heroInfoNewPageContainerDialog:needDoor()
    return true
end

function heroInfoNewPageContainerDialog:dispose()
    if self.accessoryTab1 then
        self.accessoryTab1:dispose()
    end
    -- if self.accessoryTab2 then
    --     self.accessoryTab2:dispose()
    -- end
    -- if self.accessoryTab3 then
    --     self.accessoryTab3:dispose()
    -- end

    self.layerTab1=nil
    -- self.layerTab2=nil
    -- self.layerTab3=nil
    
    self.accessoryTab1=nil
    -- self.accessoryTab2=nil
    -- self.accessoryTab3=nil

    self.leftECNum=nil
    if G_WeakTb and G_WeakTb.heroInfoNewPageContainerDialog then
        G_WeakTb.heroInfoNewPageContainerDialog=nil
    end

    self.parent:refresh()

    -- 停止计时
    -- self.openDoorTime = nil

    -- if G_isPressedPkg()==false then
    --     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
    --     CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage.pvr.ccz")
    --     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage3.plist")
    --     CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage3.pvr.ccz")
    --     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage4.plist")
    --     CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage4.pvr.ccz")
    -- else
    --     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/accessoryImage.plist")
    --     CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/accessoryImage.png")
    --     CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/accessoryImage3.plist")
    --     CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/accessoryImage3.png")
    -- end
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/pressedPkg/accessoryImage2.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/pressedPkg/accessoryImage2.pvr.ccz")

    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/ladder/ladderImage.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/ladder/ladderImage.pvr.ccz")
    
    -- CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/serverWarLocal/serverWarLocalImage1.plist")
    -- CCTextureCache:sharedTextureCache():removeTextureForKey("public/serverWarLocal/serverWarLocalImage1.pvr.ccz")
end

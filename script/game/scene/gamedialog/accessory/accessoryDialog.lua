accessoryDialog=commonDialog:new()

function accessoryDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.accessoryTab1=nil
    self.accessoryTab2=nil
    self.accessoryTab3=nil

    self.isToday=true
    self.leftECNum=0

    G_ap("boatImage/pressedPkg/accessoryImage3", 1)

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage4.plist")
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage3.plist")
    else
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/accessoryImage.plist")
    else
    end

    -- self.openDoorTime =- 1 --开门动画等待时间

    require "luascript/script/game/newguid/accessoryGuideMgr"
    return nc
end

function accessoryDialog:resetTab()
    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v

         if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
    else
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
         end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end
         index=index+1
    end
    if accessoryVoApi.dataNeedRefresh==true then
    else
        self:tabClick(0,false)
    end
end

function accessoryDialog:resetForbidLayer()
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

function accessoryDialog:initTableView()
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    local function callBack(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(self.bgLayer:getContentSize().width-10,self.bgLayer:getContentSize().height-85-120),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20)
    self.tv:setPosition(ccp(30,165))
    -- self.tv:setPosition(ccp(30,130))
    -- self.bgLayer:addChild(self.tv)

    local leftNum=accessoryVoApi:getLeftECNum()
    -- if self.leftECNum~=leftNum then
    --     if leftNum>0 then
    --         self:setTipsVisibleByIdx(true,2,leftNum)
    --     else
    --         self:setTipsVisibleByIdx(false,2,leftNum)
    --     end
    --     self.leftECNum=leftNum
    -- end
    if(accessoryVoApi.unusedNum2~=nil and accessoryVoApi.unusedNum2>0)then
        self:setTipsVisibleByIdx(true,1,accessoryVoApi.unusedNum2)
    else
        self:setTipsVisibleByIdx(false,1,0)
    end

    G_WeakTb.accessoryDialog=self
end

function accessoryDialog:tabClick(idx,isEffect)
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
function accessoryDialog:hideTabAll()
    for i=1,3 do
        if self then
            if (self["layerTab"..i]~=nil) then
                self["layerTab"..i]:setPosition(ccp(999333,0))
                self["layerTab"..i]:setVisible(false)
            end
        end
    end
end
function accessoryDialog:getDataByType(type)
    self:hideTabAll()
    if type==nil then
        type=1
    end 
    if type==2 then
        if accessoryVoApi.dataNeedRefresh==true then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.accessory then
                        if self and self.bgLayer then
                            accessoryVoApi:onRefreshData(sData.data.accessory)
                            self:tabClick(type-1,false)
                        end
                    end
                end
            end
            socketHelper:getAllAccesory(onRequestEnd)
        else
            for k,v in pairs(self.allTabs) do
                if v:getTag()==type-1 then
                    v:setEnabled(false)
                    self.selectedTabIndex=type-1
                else
                    v:setEnabled(true)
                end
            end
            self:switchTab(type)
        end
    else
        if accessoryVoApi.dataNeedRefresh==true then
            local function onRequestEnd(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if sData and sData.data and sData.data.accessory then
                        if self and self.bgLayer then
                            accessoryVoApi:onRefreshData(sData.data.accessory)
                            self:tabClick(type-1,false)
                        end
                    end
                end
            end
            socketHelper:getAllAccesory(onRequestEnd)
        else
            for k,v in pairs(self.allTabs) do
                if v:getTag()==type-1 then
                    v:setEnabled(false)
                    self.selectedTabIndex=type-1
                else
                    v:setEnabled(true)
                end
            end
            self:switchTab(type)
        end
    end
end

function accessoryDialog:switchTab(type)
    if type==nil then
        type=1
    end
   	if self["accessoryTab"..type]==nil then
    
   		local tab
   		if(type==1)then
            require "luascript/script/game/scene/gamedialog/accessory/accessoryDialogTab1"
	   		tab=accessoryDialogTab1:new()
	   	elseif(type==2)then
	   		require "luascript/script/game/scene/gamedialog/accessory/accessoryDialogTab3"
            tab=accessoryDialogTab3:new()
	   	-- else
	   	-- 	tab=accessoryDialogTab3:new()
	   	end
	   	self["accessoryTab"..type]=tab
	   	self["layerTab"..type]=tab:init(self.layerNum,self)
	   	self.bgLayer:addChild(self["layerTab"..type])
   	end
    for i=1,2 do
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


function accessoryDialog:tick()
    if self and self.bgLayer then
        if(accessoryVoApi.unusedNeedRefresh)then
            if(accessoryVoApi.unusedNum2~=nil and accessoryVoApi.unusedNum2>0)then
                self:setTipsVisibleByIdx(true,1,accessoryVoApi.unusedNum2)
            else
                self:setTipsVisibleByIdx(false,1,0)
            end
            accessoryVoApi.unusedNeedRefresh=false
            if(self.accessoryTab1~=nil)then
                self.accessoryTab1:refresh()
            end
        end
        -- if(accessoryVoApi.abagNeedRefresh or accessoryVoApi.fbagNeedRefresh or accessoryVoApi.pbagNeedRefresh)then
        --     if(self.accessoryTab2~=nil)then
        --         self.accessoryTab2:refresh()
        --     end
        -- end
        -- if(accessoryVoApi.equipNeedRefresh)then
        --     if(self.accessoryTab1~=nil)then
        --         self.accessoryTab1:refresh()
        --     end
        -- end
        -- if accessoryVoApi:getFlag()==0 or accessoryVoApi:isToday()~=self.isToday then
        --     if self.accessoryTab2~=nil and self.bgLayer:isVisible()==true then
        --         if accessoryVoApi:isToday()~=self.isToday then
        --             accessoryVoApi:resetECData()
        --             self.isToday=accessoryVoApi:isToday()
        --         end
        --         self.accessoryTab2:refresh()
        --         accessoryVoApi:setFlag(1)
        --     end
        -- end

        -- local leftNum=accessoryVoApi:getLeftECNum()
        -- if self.leftECNum~=leftNum then
        --     if leftNum>0 then
        --         self:setTipsVisibleByIdx(true,2,leftNum)
        --     else
        --         self:setTipsVisibleByIdx(false,2,leftNum)
        --     end
        --     self.leftECNum=leftNum
        -- end

        -- 如果开门等待开始，则openDoorTime为0
        -- if self.openDoorTime ~= -1 then
        --     self.openDoorTime = self.openDoorTime + 1
        --     -- 与通讯超时的面板一起执行
        --     if self.openDoorTime > 11 then
        --         self:close()
        --         -- self:removeDoorSp()
        --     end
        -- end
    end
end

--显示面板,加效果
function accessoryDialog:show()
    if self.doorLayer~=nil then
        self.doorLayer:setVisible(true)
    end
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    -- if self:needDoor()==true then
    --     -- 开门等待计时开始
    --     self.openDoorTime = 0
    -- end
    local function callBack()

        self:resetTab()
        self:doUserHandler()
        self:initTableView()
        self:resetForbidLayer()

        if self and self.isCloseing==false then
            if portScene.clayer~=nil then
                if sceneController.curIndex==0 then
                    portScene:setHide()
                elseif sceneController.curIndex==1 then
                    mainLandScene:setHide()
                elseif sceneController.curIndex==2 then
                    worldScene:setHide()
                end
                mainUI:setHide()
                self:getDataByType()
            end
        end
        base:cancleWait()

        self:removeDoorSp(0.4)
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local delayTime = CCDelayTime:create(0.05)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    acArr:addObject(delayTime)
    acArr:addObject(callFunc)
    -- local seq=CCSequence:createWithTwoActions(moveTo,callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function accessoryDialog:removeDoorSp(delayTime)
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

-- 重写次方法，则在init的时候不加载数据
function accessoryDialog:loadingData()
    -- local flag=self:needDoor()
    -- if flag==false then
    --     self:resetTab()
    --     self:doUserHandler()
    --     self:initTableView()
    --     self:resetForbidLayer()
    -- end
end

function accessoryDialog:needDoor()
    return true
end

function accessoryDialog:dispose()
    if self.accessoryTab1 then
        self.accessoryTab1:dispose()
    end
    if self.accessoryTab2 then
        self.accessoryTab2:dispose()
    end
    if self.accessoryTab3 then
        self.accessoryTab3:dispose()
    end

    self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.accessoryTab1=nil
    self.accessoryTab2=nil
    self.accessoryTab3=nil

    self.isToday=nil
    self.leftECNum=nil
    if G_WeakTb and G_WeakTb.accessoryDialog then
        G_WeakTb.accessoryDialog=nil
    end

    -- 停止计时
    -- self.openDoorTime = nil

    G_rp("boatImage/pressedPkg/accessoryImage3", 1)

    if G_isPressedPkg()==false then
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage3.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage3.pvr.ccz")
        CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("public/accessoryImage4.plist")
        CCTextureCache:sharedTextureCache():removeTextureForKey("public/accessoryImage4.pvr.ccz")
    else
    end

end

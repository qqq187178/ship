taskDialog=commonDialog:new()

function taskDialog:new(selectedTabIndex,autoToCompleted)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.selectedTabIndex=selectedTabIndex or 0
    self.autoToCompleted = autoToCompleted

	self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.taskTab1=nil
    self.taskTab2=nil
    self.taskTab3=nil

    self.openDoorTime=-1 --开门动画等待时间

    self.openDoor = nil -- 是否已经开门

    self.fymmTs = 0

    require "luascript/script/game/scene/gamedialog/taskDialogTab1"
    require "luascript/script/game/newguid/guidMgrForTask"
    require "luascript/script/game/scene/gamedialog/taskDialogTab3"
    G_ap("public/acNewUI")
    return nc
end

--设置或修改每个Tab页签
function taskDialog:resetTab()

    if self.closeBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end
    if self.specialTabBtn then
        self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-6)
    end

    local index=0
    for k,v in pairs(self.allTabs) do
         local  tabBtnItem=v
         if index==0 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+20,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==1 then
            tabBtnItem:setPosition(tabBtnItem:getContentSize().width/2+24+tabBtnItem:getContentSize().width,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        elseif index==2 then
            tabBtnItem:setPosition(521,self.bgSize.height-tabBtnItem:getContentSize().height/2-80)
        end
         if index==self.selectedTabIndex then
             tabBtnItem:setEnabled(false)
         end 
         index=index+1
    end

    local flag=taskVoApi:getDaliyFlag()
    if taskVoApi:checkIsShowDailyTaskNew()==true then
        local function requestCallBack(ret)
            if ret == true then
                local currentNum=taskVoApi:hadCurrentCompletedTask()
                local dailyNum=taskVoApi:hadDailyCompletedTask()
                if self.autoToCompleted and dailyNum>0 and currentNum==0 and self.selectedTabIndex ~= 1 then
                    self.selectedTabIndex = 1
                    self:tabClick(self.selectedTabIndex)
                else
                    self:switchTab(self.selectedTabIndex)
                    self:doUserHandler()
                end  
            end
            -- 数据加载完成后，开门
            self:removeDoorSp(0.5)
        end
        taskVoApi:dailyTaskRefreshRequest(requestCallBack)
    elseif taskVoApi:isShowNew()==false and flag==-1 then
        local function dailytaskGetHandler(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then
                taskVoApi:setDaliyFlag(1)
                local currentNum=taskVoApi:hadCurrentCompletedTask()
                local dailyNum=taskVoApi:hadDailyCompletedTask()
                if self.autoToCompleted and dailyNum>0 and currentNum==0 and self.selectedTabIndex ~= 1 then
                    self.selectedTabIndex = 1
                    self:tabClick(self.selectedTabIndex)
                else
                    self:switchTab(self.selectedTabIndex)
                    self:doUserHandler()
                end  
            end
            -- 数据加载完成后，开门
            self:removeDoorSp(0.5)
        end
        socketHelper:dailytaskGet(dailytaskGetHandler)
    else
        local currentNum=taskVoApi:hadCurrentCompletedTask()
        local dailyNum=taskVoApi:hadDailyCompletedTask()
        if self.autoToCompleted  and dailyNum>0 and currentNum==0 and self.selectedTabIndex ~= 1 then
            self.selectedTabIndex = 1
            self:tabClick(self.selectedTabIndex)
        else
            self:switchTab(self.selectedTabIndex)
            self:doUserHandler()
        end
        -- 数据加载完成后，开门
        self:removeDoorSp(0.2)
    end
end

--设置对话框里的tableView
function taskDialog:initTableView()
    G_addSp(self.bgLayer, ccp(0,0), "ac_newBkg.jpg", {anchorCcp=ccp(0,0), childNum=0})
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end

    -- 记一个原始的值
    local fymmVo = activityVoApi:getActivityVo("fymm")
    if fymmVo and fymmVo.buySt and fymmVo.buySt > 0 then
        self.fymmTs = fymmVo.buySt
    end
end

function taskDialog:switchTab(idx)
    if idx==0 then
        if self.taskTab1==nil then
            self.taskTab1=taskDialogTab1:new()
            self.layerTab1=self.taskTab1:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab1,1);
        end

        if self.layerTab1 then
            self.layerTab1:setVisible(true)
            self.layerTab1:setPosition(ccp(0,0))
        end
        
        if self.layerTab2 then
            self.layerTab2:setVisible(false)
            self.layerTab2:setPosition(ccp(99930,0))
        end

        if self.layerTab3 then
            self.layerTab3:setVisible(false)
            self.layerTab3:setPosition(ccp(99930,0))
        end

    elseif idx==1 then
        if self.taskTab2==nil then
            self.taskTab2=taskVoApi:getTabByDailyTaskVersion()
            self.layerTab2=self.taskTab2:init(self.layerNum,self)
            self.bgLayer:addChild(self.layerTab2,1);
        end
        guidMgrForTask:clear()
        if self.layerTab2 then
            self.layerTab2:setVisible(true)
            self.layerTab2:setPosition(ccp(0,0))
        end
        if self.layerTab1 then
            self.layerTab1:setVisible(false)
            self.layerTab1:setPosition(ccp(10000,0))
        end

        if self.layerTab3 then
            self.layerTab3:setVisible(false)
            self.layerTab3:setPosition(ccp(10000,0))
        end

        if littleHelperGuide and littleHelperGuide.isGuiding==true then
            littleHelperGuide:toNextStep()
        end
    elseif idx==2 then
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData and sData.data then
                if self.taskTab3==nil then
                    self.taskTab3=taskDialogTab3:new(self)
                    self.layerTab3=self.taskTab3:init(self.layerNum,self.bgLayer,sData.data)
                    self.bgLayer:addChild(self.layerTab3,1);
                end
                if self.layerTab3 then
                    self.layerTab3:setVisible(true)
                    self.layerTab3:setPosition(ccp(0,0))
                end
                if self.layerTab1 then
                    self.layerTab1:setVisible(false)
                    self.layerTab1:setPosition(ccp(10000,0))
                end
                
                if self.layerTab2 then
                    self.layerTab2:setVisible(false)
                    self.layerTab2:setPosition(ccp(10000,0))
                end
            end
        end
        socketHelper:user_funmerge(realSwitchSubTab)
    end
end

--点击tab页签 idx:索引
function taskDialog:tabClick(idx)
    if newGuidMgr:isNewGuiding()==true then
        if idx==1 then
            do
                return
            end
        end
    end
    PlayEffect(audioCfg.mouseClick)
	for k,v in pairs(self.allTabs) do
		if v:getTag()==idx then
			v:setEnabled(false)
			self.selectedTabIndex=idx
		else
			v:setEnabled(true)
		end
	end
    -- self:getDataByType(idx)
    self:switchTab(idx)
    self:doUserHandler()

    self:resetForbidLayer()
end

function taskDialog:resetForbidLayer()
    if self and self.selectedTabIndex and self.topforbidSp and self.bottomforbidSp then
        if (self.selectedTabIndex==0) then
        	local mainBgHeight=0
        	local mainTask=taskVoApi:getMainTask()
        	if newGuidMgr:isNewGuiding()==false and mainTask then
        		mainBgHeight=185
        	end
            self.bottomforbidSp:setPosition(ccp(-9999,0))
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-165-mainBgHeight))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 165+mainBgHeight))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 65))
        elseif (self.selectedTabIndex==1) then
            local extraBgHeight=140
            self.bottomforbidSp:setPosition(ccp(-9999,0))
            self.topforbidSp:setPosition(ccp(0,self.bgLayer:getContentSize().height-220-extraBgHeight))
            self.topforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 220+extraBgHeight))
            self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 65))
        elseif (self.selectedTabIndex==2) then
            self.bottomforbidSp:setPosition(ccp(-9999,0))
            self.topforbidSp:setPosition(ccp(0,G_VisibleSizeHeight-200))
            self.topforbidSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,200))
            -- self.topforbidSp:setVisible(true)
            -- self.bottomforbidSp:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width, 65))
        end
    end
end
--用户处理特殊需求,没有可以不写此方法
function taskDialog:doUserHandler()
	local currentNum=taskVoApi:hadCurrentCompletedTask()
	if currentNum>0 then
		self:setTipsVisibleByIdx(true,1,currentNum)
		--self.newsIconTab[0]:setVisible(true)
	else
		self:setTipsVisibleByIdx(false,1)
		--self.newsIconTab[0]:setVisible(false)
	end
	local dailyNum=taskVoApi:hadDailyCompletedTask()
	if dailyNum>0 then
		self:setTipsVisibleByIdx(true,2,dailyNum)
		--self.newsIconTab[1]:setVisible(true)
	else
		self:setTipsVisibleByIdx(false,2)
		--self.newsIconTab[1]:setVisible(false)
	end
    -- self:initTableView()
end

--子页签刷新红点
function taskDialog:refreshNumBg()
	local currentNum=taskVoApi:hadCurrentCompletedTask()
	if currentNum>0 then
		self:setTipsVisibleByIdx(true,1,currentNum)
		--self.newsIconTab[0]:setVisible(true)
	else
		self:setTipsVisibleByIdx(false,1)
		--self.newsIconTab[0]:setVisible(false)
	end
	local dailyNum=taskVoApi:hadDailyCompletedTask()
	if dailyNum>0 then
		self:setTipsVisibleByIdx(true,2,dailyNum)
		--self.newsIconTab[1]:setVisible(true)
	else
		self:setTipsVisibleByIdx(false,2)
		--self.newsIconTab[1]:setVisible(false)
	end
    -- self:initTableView()
end

--刷新板子
function taskDialog:refresh()
	if self==nil then
		do return end
	end

	if self.taskTab1~=nil then
        if self.selectedTabIndex == 0 and self.openDoor == true then 
    		self.taskTab1:refresh()
        else
            self.taskTab1:refresh(false)
        end
	end
	if self.taskTab2~=nil and self.taskTab2.refresh and taskVoApi:checkIsShowDailyTaskNew()==false then
        self.taskTab2:refresh()
    end
    if self.taskTab3~=nil then
        self.taskTab3:refresh()
    end

	-- self.tv:reloadData()
	self:doUserHandler()
	mainUI:switchTaskIcon()
end

function taskDialog:tick()
	local flag=taskVoApi:getRefreshFlag()
	local isUpdate=taskVoApi:updateDailyTaskNum()
	if flag==0 then
		-- local recordPoint = self.tv:getRecordPoint()
		self:refresh()
		-- self.tv:recoverToRecordPoint(recordPoint)
	elseif isUpdate==true then
		self:refresh()
	end

    if self.taskTab2~=nil then
        self.taskTab2:tick()
    end

    if self.taskTab3~=nil then
        self.taskTab3:tick()
    end

    -- 如果开门等待开始，则openDoorTime为0
    if self.openDoorTime ~= -1 then
        self.openDoorTime = self.openDoorTime + 1
        -- 与通讯超时的面板一起执行
        if self.openDoorTime > 11 then
            self:close()
            -- self:removeDoorSp()
        end
    end
end

function taskDialog:dispose()

	-- self.cancelBtn=nil
 --    self.refreshBtn=nil
	-- self.resetBtn=nil
	-- self.resetCountLabel=nil

    -- 福运满满界面的弹出
    local fymmVo = activityVoApi:getActivityVo("fymm")
    if fymmVo and fymmVo.buySt and activityVoApi:isStart(fymmVo) == true 
        and fymmVo.acCfg and fymmVo.acCfg["levelLimit"] and playerVoApi:getPlayerLevel() >= fymmVo.acCfg["levelLimit"] then
        local nowFymmTs = fymmVo.buySt
        if self.fymmTs == 0 and nowFymmTs > 0 then
            mainUiQuickBtn:showFymmDialog()
        end
    end

	if self.taskTab1~=nil then
        self.taskTab1:dispose()
    end
    if self.taskTab2~=nil then
        self.taskTab2:dispose()
    end
    if self.taskTab3~=nil then
        self.taskTab3:dispose()
    end

	self.layerTab1=nil
    self.layerTab2=nil
    self.layerTab3=nil
    
    self.taskTab1=nil
    self.taskTab2=nil
    self.taskTab3=nil

    self.openDoorTime=nil
    self.openDoor = nil

    self.bgLayer=nil
    if guidMgrForTip.noShowDialog == false then
       guidMgrForTip.lastClickTaskBtnTime = base.serverTime
    end
    G_rp("public/acNewUI")
end

-- 重写次方法，则在init的时候不加载数据
function taskDialog:loadingData()
    local flag=taskVoApi:getDaliyFlag()
    if flag==-1 then
    else
        self:resetTab()
        self:doUserHandler()
        self:initTableView()
        self:resetForbidLayer()
    end
end

function taskDialog:removeDoorSp(delayTime)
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
            local function guidForTask()
                self.openDoor = true
                if self.selectedTabIndex == 0 then 
                    local step = guidMgrForTask:getCurrentStep()
                    if step ~= nil then
                        guidMgrForTask:showGuid(self.layerNum + 1,step)
                    end
                end
            end
            
            local moveDelay = CCDelayTime:create(delayTime)
            local callFunc = CCCallFunc:create(handerStopFunc)
            local guidFunc = CCCallFunc:create(guidForTask)
            local moveToUp1 = CCMoveTo:create(0.2,ccp(G_VisibleSize.width/2,G_VisibleSize.height-50))
            local moveToUp2 = CCMoveTo:create(0.1,ccp(G_VisibleSize.width/2,G_VisibleSize.height+10))
            local acArr = CCArray:create()
            acArr:addObject(moveDelay)
            acArr:addObject(callFunc)
            acArr:addObject(moveToUp1)
            acArr:addObject(moveToUp2)
            acArr:addObject(guidFunc)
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
    self.openDoorTime = -1
end

--显示面板,加效果
function taskDialog:show()
    if self.panelLineBg then
        self.panelLineBg:setVisible(false)
    end
    if self.doorLayer~=nil then
        self.doorLayer:setVisible(true)
    end
    if self:needDoor()==true then
        -- 开门等待计时开始
        self.openDoorTime = 0
    end
    local moveTo=CCMoveTo:create(0.2,CCPointMake(G_VisibleSize.width/2,G_VisibleSize.height/2))
    local function callBack()
        -- moveTo之后调用init
        --local flag=taskVoApi:getDaliyFlag()
        if self:needDoor()==true then
            self:resetTab()
            self:doUserHandler()
            self:initTableView()
            self:resetForbidLayer()
        else
            if littleHelperGuide and littleHelperGuide.isGuiding==true then
                littleHelperGuide:toNextStep()
            end
            if self.selectedTabIndex == 0 then 
                local step = guidMgrForTask:getCurrentStep()
                if step ~= nil then
                    guidMgrForTask:showGuid(self.layerNum + 1,step)
                end
            end
        end
        --------------------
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
                self:getDataByType() --只有Email使用这个方法
            end
        end
        base:cancleWait()
    end
    base.allShowedCommonDialog=base.allShowedCommonDialog+1
    table.insert(base.commonDialogOpened_WeakTb,self)
    local delay = CCDelayTime:create(0.05)
    local callFunc=CCCallFunc:create(callBack)
    local acArr = CCArray:create()
    acArr:addObject(moveTo)
    -- if self.needDoor() then
    acArr:addObject(delay)
    -- end
    acArr:addObject(callFunc)
    local seq=CCSequence:create(acArr)
    self.bgLayer:runAction(seq)
end

function taskDialog:needDoor()
    local flag=taskVoApi:getDaliyFlag()
    if flag==-1 then
        return true
    else
        return false
    end
    -- return true
end

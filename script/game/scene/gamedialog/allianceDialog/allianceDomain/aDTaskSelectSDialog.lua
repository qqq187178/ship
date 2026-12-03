--公海领地军团任务发布小面板（展示当前可发布的所有任务）
aDTaskSelectSDialog=smallDialog:new()

function aDTaskSelectSDialog:new(taskList)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.dialogHeight=600
    self.dialogWidth=600

    self.tv = nil
    self.taskList = taskList
    self.refreshItem = nil--刷新按钮
    self.iconGold = nil -- 钻石图标
    self.costLb = nil--钻石花费
    return nc
end

function aDTaskSelectSDialog:init(layerNum)
	self.layerNum=layerNum
	local function nilFunc()
	end

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("aD_smallBg.png",CCRect(134,100,2,1),nilFunc)
    dialogBg:setContentSize(CCSizeMake(self.dialogWidth,self.dialogHeight))
    dialogBg:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer=dialogBg

    self.dialogLayer=CCLayer:create()
    self.dialogLayer:addChild(self.bgLayer,2)
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true)
    self:show()
    local function close()
		PlayEffect(audioCfg.mouseClick)
		return self:close()
	end
	local closeBtnItem = GetButtonItem("aD_close.png","aD_closeDown.png","aD_closeDown.png",close,nil,nil,nil)
	closeBtnItem:setPosition(0,0)
	closeBtnItem:setAnchorPoint(CCPointMake(0,0))
         
	self.closeBtn = CCMenu:createWithItem(closeBtnItem)
	self.closeBtn:setTouchPriority(-(self.layerNum-1)*20-5)
	self.closeBtn:setPosition(ccp(self.dialogWidth-closeBtnItem:getContentSize().width,self.dialogHeight-closeBtnItem:getContentSize().height))
	dialogBg:addChild(self.closeBtn)
    
    local titleLb=GetTTFLabel(getlocal("allianceDomain_task_releaseTitle"),26)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
    titleLb:setPosition(ccp(self.dialogWidth/2,self.dialogHeight-23))
    dialogBg:addChild(titleLb)
    titleLb:setColor(ccc3(183,247,255))

    --遮罩层
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),close)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    touchDialogBg:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg,1)

    if self.taskList and SizeOfTable(self.taskList) > 0 then
        self:initTableView()
    end
        
    sceneGame:addChild(self.dialogLayer,self.layerNum)
    self.dialogLayer:setPosition(ccp(0,0))
end


function aDTaskSelectSDialog:initTableView()
    local cellW = self.dialogWidth-40
    local posY = self.dialogHeight-80

    local tipLb=GetTTFLabelWrap(getlocal("allianceDomain_task_releaseTip"),20,CCSizeMake(cellW,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    tipLb:setAnchorPoint(ccp(0.5,0.5))
    tipLb:setPosition(ccp(self.dialogWidth/2,posY))
    self.bgLayer:addChild(tipLb)
    tipLb:setColor(ccc3(101,227,254))


    local function click(hd,fn,idx)
    end
    local tvBg =LuaCCScale9Sprite:createWithSpriteFrameName("aD_black.png",CCRect(9,9,2,2),click)
    tvBg:setContentSize(CCSizeMake(self.dialogWidth-4, posY-170))
    tvBg:ignoreAnchorPointForPosition(false)
    tvBg:setAnchorPoint(ccp(0.5,0))
    tvBg:setPosition(ccp(self.dialogWidth/2, 140))
    self.bgLayer:addChild(tvBg)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(cellW,posY-170),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(ccp(20,140))
    self.bgLayer:addChild(self.tv)
    self.tv:setMaxDisToBottomOrTop(120)

    
    local num,cost = allianceDomainVoApi:getTaskRefreshNum()
    
    local function afterRefresh(taskList)
        self.taskList = taskList
        if self.tv then
            self.tv:reloadData()
        end
        self:refresh()
    end

    local function onRefresh()
        allianceDomainVoApi:refreshTaskList(afterRefresh,self.layerNum+1)
    end
    self.refreshItem=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",onRefresh,nil,getlocal("dailyTaskFlush").."("..num..")",24,11)
    local lb=tolua.cast(self.refreshItem:getChildByTag(11),"CCLabelTTF")
    if(lb)then
        lb:setColor(ccc3(205,253,255))
    end
    if num == 0 then
        self.refreshItem:setEnabled(false)
    end
    local refreshBtn=CCMenu:createWithItem(self.refreshItem)
    refreshBtn:setTouchPriority(-(self.layerNum-1)*20-5)
    refreshBtn:setPosition(ccp(self.dialogWidth/2,60))
    self.bgLayer:addChild(refreshBtn)

    self.iconGold=CCSprite:createWithSpriteFrameName("IconGold.png")
    self.iconGold:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(self.iconGold)

    if cost > 0 then
        self.costLb = GetTTFLabel(tostring(cost),20)
        local totalW = self.iconGold:getContentSize().width+self.costLb:getContentSize().width
        self.iconGold:setPosition(ccp((self.dialogWidth-totalW)/2,120))
        self.costLb:setPosition(ccp(self.iconGold:getPositionX() + self.iconGold:getContentSize().width,120))
    else
        self.costLb = GetTTFLabel(getlocal("daily_lotto_tip_2"),20)
        self.iconGold:setVisible(false)
        self.costLb:setPosition(ccp(self.dialogWidth/2 - self.costLb:getContentSize().width/2,120))
    end
    self.costLb:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(self.costLb)
end

function aDTaskSelectSDialog:refresh()
    local num,cost = allianceDomainVoApi:getTaskRefreshNum()
    local lb=tolua.cast(self.refreshItem:getChildByTag(11),"CCLabelTTF")
    if(lb)then
        lb:setString(getlocal("dailyTaskFlush").."("..num..")")
    end
    if num == 0 then
        self.refreshItem:setEnabled(false)
    else
        self.refreshItem:setEnabled(true)
    end
    if cost > 0 then
        self.costLb:setString(tostring(cost))
        self.iconGold:setVisible(true)
        local totalW = self.iconGold:getContentSize().width+self.costLb:getContentSize().width
        self.iconGold:setPosition(ccp((self.dialogWidth-totalW)/2,120))
        self.costLb:setPosition(ccp(self.iconGold:getPositionX() + self.iconGold:getContentSize().width,120))
    else
        self.costLb:setString(getlocal("daily_lotto_tip_2"))
        self.iconGold:setVisible(false)
        self.costLb:setPosition(ccp(self.dialogWidth/2 - self.costLb:getContentSize().width/2,120))
    end    
end


function aDTaskSelectSDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return SizeOfTable(self.taskList)
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.dialogWidth-40,130)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    local posY = 65

    local taskData = self.taskList[idx+1]
    local fontSize = 20

    local cellW = self.dialogWidth-40
    local cellH = 130

    local lineSp=CCSprite:createWithSpriteFrameName("aD_line.png")
    lineSp:setScaleX(self.dialogWidth/lineSp:getContentSize().width)
    lineSp:setPosition(ccp(self.dialogWidth/2,0))
    cell:addChild(lineSp)

    local descStr,taskIcon = allianceDomainVoApi:getTaskDescAndIcon(taskData)

    taskIcon:setAnchorPoint(ccp(0.5,0.5))
    taskIcon:setScale(80/math.max(taskIcon:getContentSize().width,taskIcon:getContentSize().height))
    taskIcon:setPosition(ccp(50,posY))
    cell:addChild(taskIcon)


    local taskDesc=GetTTFLabelWrap(descStr,fontSize,CCSizeMake(G_VisibleSizeWidth - 280,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    taskDesc:setAnchorPoint(ccp(0,0))
    taskDesc:setPosition(ccp(95,posY + 5))
    cell:addChild(taskDesc)


    local taskLb=GetTTFLabel(getlocal("schedule_count",{0,FormatNumber(taskData.num)}),fontSize)
    taskLb:setAnchorPoint(ccp(0,1))
    taskLb:setPosition(ccp(95,posY - 5))
    cell:addChild(taskLb)


    local function afterRelease()
        self:close()
    end

    local function onRelease(tag,object)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            local function sureRelease(selectedNotTipAgain)
                if selectedNotTipAgain == true then
                  local dataKey="allianceDomainRelease@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
                  CCUserDefault:sharedUserDefault():setStringForKey(dataKey,1)
                  CCUserDefault:sharedUserDefault():flush()
                end
                local taskData = self.taskList[tag]
                allianceDomainVoApi:releaseAllianceTask(taskData.sid.."_"..taskData.sIndex,taskData.num,afterRelease)
            end

            local dataKey="allianceDomainRelease@"..tostring(playerVoApi:getUid()).."@"..tostring(base.curZoneID)
            local localData=CCUserDefault:sharedUserDefault():getStringForKey(dataKey)
            if(localData~=nil and localData~="")then
                sureRelease(false)
            else
                smallDialog:showADResRefreshSureDialog("aD_smallBg.png",CCSizeMake(530,400),CCRect(134,100,2,1),nil,self.layerNum+1,getlocal("dialog_title_prompt"),getlocal("allianceDomain_task_releaseSureTip"),sureRelease)
            end
        end
    end
    local releaseItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",onRelease,idx+1,getlocal("allianceDomain_task_release"),fontSize)
    local releaseBtn=CCMenu:createWithItem(releaseItem)
    releaseBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    releaseBtn:setPosition(cellW - 50,posY - 30)
    cell:addChild(releaseBtn)



    local function onViewReward(tag,object)
        PlayEffect(audioCfg.mouseClick)
        if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
            if G_checkClickEnable()==false then
                do
                    return
                end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            local task=self.taskList[tag]
            if task then
                --查看奖励
                local aTaskReward,pTaskReward = allianceDomainVoApi:getTaskRewardTb(task.type,task.sid,task.sIndex)
                require "luascript/script/game/scene/gamedialog/allianceDialog/allianceDomain/aDTaskRewardSDialog"
                local taskRewardSmallDialog=aDTaskRewardSDialog:new(taskList)
                taskRewardSmallDialog:init(self.layerNum+1,FormatItem(aTaskReward,true),FormatItem(pTaskReward,true))
            end
        end
    end
    local viewRewardItem=GetButtonItem("aD_btn.png","aD_btnDown.png","aD_btnDown.png",onViewReward,idx+1,getlocal("award"),fontSize,11)
    local viewRewardBtn=CCMenu:createWithItem(viewRewardItem)
    viewRewardBtn:setPosition(ccp(cellW - 50,posY+30))
    viewRewardBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    cell:addChild(viewRewardBtn)
    return cell
  elseif fn=="ccTouchBegan" then
    return true
  elseif fn=="ccTouchMoved" then
  elseif fn=="ccTouchEnded"  then
  end
end

function aDTaskSelectSDialog:dispose()
    self.dialogHeight=nil
    self.dialogWidth=nil

    self.tv = nil
    self.taskList = nil
    self.refreshItem = nil--刷新按钮
    self.iconGold = nil -- 钻石图标
    self.costLb = nil--钻石花费
    self = nil
end
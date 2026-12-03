-- 活动 新手冲级送礼
acBaseLevelingDialog=commonDialog:new()

function acBaseLevelingDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acBaseLevelingDialog:initTableView()
    self.taskList = self:getTaskList()
    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.panelLineBg:setAnchorPoint(ccp(0.5, 0))
    self.panelLineBg:setContentSize(CCSizeMake(G_VisibleSizeWidth-20, G_VisibleSizeHeight - 360))
    self.panelLineBg:setPosition(ccp(G_VisibleSizeWidth/2, 10))
  
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth - 20,G_VisibleSizeHeight - 380),nil)
    self.bgLayer:addChild(self.tv)
    self.tv:setPosition(ccp(10,20))
    self.tv:setAnchorPoint(ccp(0,0))
    self.bgLayer:setTouchPriority(-(self.layerNum-1) * 20 - 1)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setMaxDisToBottomOrTop(120)
end

function acBaseLevelingDialog:doUserHandler()
    local titleW = G_VisibleSizeWidth - 20
    local titileH = 260
    local function cellClick(hd,fn,idx)
    end
    
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("CorpsLevel.png",CCRect(65, 25, 1, 1),cellClick)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(G_VisibleSizeWidth/2, G_VisibleSizeHeight - 90));
    self.bgLayer:addChild(backSprie)
  
    local function touch(tag,object)
      self:openInfo()
    end
  
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(1,1))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 10, titileH -10))
    backSprie:addChild(menuDesc,1)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),28)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW/2, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acBaseLevelingVoApi:getAcVo()
    if vo then
        local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
        local timeLb=GetTTFLabel(timeStr,25)
        timeLb:setAnchorPoint(ccp(0.5,1))
        timeLb:setPosition(titleW/2, titileH - 50)
        backSprie:addChild(timeLb,3)
    end

    local desLabel = GetTTFLabelWrap(getlocal("activity_baseLeveling_des"),28,CCSizeMake(G_VisibleSizeWidth-230, 0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    desLabel:setAnchorPoint(ccp(0,0.5))
    desLabel:setPosition(ccp(200, titileH/2-30))
    backSprie:addChild(desLabel,5)
  
    local sp=CCSprite:createWithSpriteFrameName("zhu_ji_di_building.png")
    sp:setScale(0.5)
    sp:setPosition(ccp(100, titileH/2))
    backSprie:addChild(sp,7)
end

function acBaseLevelingDialog:openInfo()
    local sd=smallDialog:new()
    local labelTab={"",getlocal("activity_baseLeveling_ruleTip"),"\n",getlocal("activity_baseLeveling_rule")}
    local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,labelTab,25,nil,getlocal("activity_baseLeveling_ruleTitle"))
    sceneGame:addChild(dialogLayer,self.layerNum+1)
    dialogLayer:setPosition(ccp(0,0))  
end

function acBaseLevelingDialog:updateCd()
end

function acBaseLevelingDialog:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return SizeOfTable(self.taskList)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSizeWidth - 40,120)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local CenterY = 60
        local function cellClick(hd,fn,idx)
        end
        local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),cellClick)
        backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth - 40, 116))
        backSprie:setAnchorPoint(ccp(0,0))
        backSprie:setPosition(ccp(10,4))
        cell:addChild(backSprie,1)

        local taskData = self.taskList[idx + 1]
  
        -- 是否可以领奖
        local canReward = taskData.canReward
        -- 是否领过奖励
        local hadReward = taskData.hadReward
        -- 领奖需要的指挥中心等级
        local needLv = taskData.taskCfg.lv
        
        local posX=20
        local lvSize=25
        if G_getCurChoseLanguage()=="ar" then
            posX=10
            lvSize=20
        end
        local lvLabel = GetTTFLabel(getlocal("fightLevel",{needLv}),lvSize)
        lvLabel:setAnchorPoint(ccp(0,0.5))
        lvLabel:setPosition(ccp(posX,CenterY))
        backSprie:addChild(lvLabel,2)
  
        if hadReward == true then
            local rightIcon=CCSprite:createWithSpriteFrameName("7daysCheckmark.png")
            rightIcon:setAnchorPoint(ccp(1,0.5))
            rightIcon:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
            backSprie:addChild(rightIcon)
  
        else
            local function rewardHandler(tag,object)
                PlayEffect(audioCfg.mouseClick)
                self:getReward(tag)
            end   
            local rewardBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",rewardHandler,taskData.taskIndex,getlocal("daily_scene_get"),25)
            rewardBtn:setAnchorPoint(ccp(1,0.5))
            local rewardMenu=CCMenu:createWithItem(rewardBtn)
            rewardMenu:setPosition(ccp(backSprie:getContentSize().width - 10,CenterY))
            rewardMenu:setTouchPriority(-(self.layerNum-1)*20-2)
            backSprie:addChild(rewardMenu)
            if canReward == true then 
                rewardBtn:setEnabled(true)
            else
                rewardBtn:setEnabled(false)
            end
        end
   
      
        local award=FormatItem(taskData.taskCfg.award,true)
  
        local function showInfoHandler(hd,fn,idx)
            if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                local item=award[idx]
                if item and item.name and item.pic and item.num and item.desc then
                    propInfoDialog:create(sceneGame,item,self.layerNum+1)
                end
            end
        end
      
        if award ~= nil then
            for k,v in pairs(award) do
                local icon
                local pic=v.pic
                local iconScaleX=1
                local iconScaleY=1
                icon = LuaCCSprite:createWithSpriteFrameName(pic,showInfoHandler)
                if icon:getContentSize().width>100 then
                    iconScaleX=0.78*100/150
                    iconScaleY=0.78*100/150
                else
                    iconScaleX=0.78
                    iconScaleY=0.78
                end
                icon:setScaleX(iconScaleX)
                icon:setScaleY(iconScaleY)
                icon:ignoreAnchorPointForPosition(false)
                icon:setAnchorPoint(ccp(0,0.5))
                icon:setPosition(ccp(100+(k-1)*85 ,CenterY))
                icon:setIsSallow(false)
                icon:setTouchPriority(-(self.layerNum-1)*20-2)
                backSprie:addChild(icon,1)
                icon:setTag(k)
  
                if v.iconbg and v.iconbg~="" then
                    local iconBgSp = CCSprite:createWithSpriteFrameName(v.iconbg)
                    iconBgSp:setPosition(icon:getPositionX()+icon:getContentSize().width*iconScaleX/2,icon:getPositionY())
                    backSprie:addChild(iconBgSp)
                end
  
                if tostring(v.name)~=getlocal("honor") then
                    local numLabel=GetTTFLabel("x"..v.num,25)
                    numLabel:setAnchorPoint(ccp(1,0))
                    numLabel:setPosition(icon:getContentSize().width-10,0)
                    icon:addChild(numLabel,1)
                    numLabel:setScaleX(1/iconScaleX)
                    numLabel:setScaleY(1/iconScaleY)
                end
            end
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

-- 获取任务列表数据（排序之后的）
function acBaseLevelingDialog:getTaskList()
    local taskDataTb = {}
    local taskCfg = acBaseLevelingVoApi:getAcCfg()
    -- 可领奖的 条件不够的 已经领过的
    for k, v in pairs(taskCfg) do
        local taskOriginIndex = k
        local sortIdx

        local canReward = acBaseLevelingVoApi:checkIfCanRewardById(k)
        local hadReward = acBaseLevelingVoApi:checkIfHadRewardById(k)

        if hadReward == true then -- 领过的
            sortIdx = 2*10000 + k
        else
            if canReward == true then -- 可领奖的
                sortIdx = 0*10000 + k
            else -- 条件不够的
                sortIdx = 1*10000 + k
            end
        end
        table.insert(taskDataTb, {taskCfg=v, taskIndex=taskOriginIndex, sortIdx=sortIdx, canReward=canReward, hadReward=hadReward})

    end

    local function sortFunc(a,b)
        if a and b and a.sortIdx and b.sortIdx then
            return a.sortIdx<b.sortIdx
        end
    end
    table.sort(taskDataTb,sortFunc)
    return taskDataTb
end

function acBaseLevelingDialog:getReward(id)
    if self and self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
        local function getRawardCallback(fn,data)
            if base:checkServerData(data)==true then
                local award=FormatItem(acBaseLevelingVoApi:getRewardById(id),true)
                for k,v in pairs(award) do
                    G_addPlayerAward(v.type, v.key, v.id,tonumber(v.num))
                end
                G_showRewardTip(award,true)
                acBaseLevelingVoApi:afterGetReward(id)

                self.taskList = self:getTaskList() -- 更新任务数据
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
        socketHelper:getBaseLevelingReward(acBaseLevelingVoApi:getNeedCenterLevById(id), getRawardCallback)
    end
end

function acBaseLevelingDialog:tick()
    self:updateCd()
end
 
function acBaseLevelingDialog:update()
   local acVo = acBaseLevelingVoApi:getAcVo()
   if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
            local recordPoint = self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end
 
 
function acBaseLevelingDialog:dispose()
    self.taskList = nil
    self.tv = nil
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
   self=nil
end
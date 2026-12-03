-- 夺海奇兵 每日奖励
killRaceRewardDialogTab1={}

function killRaceRewardDialogTab1:new(layerNum)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.rewardTv = nil
    nc.layerNum = nil
    nc.parent = nil
    nc.rewardData = nil -- 奖励数据
    nc.rewardNum = 0 -- 奖励数量
    return nc
end
    
function killRaceRewardDialogTab1:initRewardData()
    local cfg = killRaceVoApi:getDailyTaskCfg()
    self.rewardData = cfg[killRaceVoApi:getDayGrade()]
    self.rewardNum = SizeOfTable(self.rewardData)
end

function killRaceRewardDialogTab1:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local fontSize = 25
    if G_isLongLanguage()==true then
        fontSize = 22
    end

    local promptLb = GetTTFLabelWrap(getlocal("killRace_reward_daily_prompt"),G_t5,CCSizeMake(G_VisibleSizeWidth-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    promptLb:setAnchorPoint(ccp(0.5,0.5))
    promptLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-190))
    self.bgLayer:addChild(promptLb)

    local function infoHandler()
        local td=smallDialog:new()
        local str1 = getlocal("killRace_reward_daily_info_1")
        local str2 = getlocal("killRace_reward_daily_info_2")
        local str3 = getlocal("killRace_reward_daily_info_3")
        local str4 = getlocal("killRace_reward_daily_info_4")
        local tabStr = {" ",str4,str3,str2,str1," "}
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local infoItem = GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",infoHandler,11)
    infoItem:setPosition(ccp(G_VisibleSizeWidth-60,promptLb:getPositionY()))
    infoItem:setScale(0.9)
    local menu = CCMenu:createWithItem(infoItem)
    menu:setPosition(ccp(0,0))
    menu:setTouchPriority(-(self.layerNum-1)*20-2)
    self.bgLayer:addChild(menu)

    self:initRewardData()
    self:initTableView()

    return self.bgLayer
end

function killRaceRewardDialogTab1:initTableView()
	local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    local height=0
    self.rewardTv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth-50,G_VisibleSizeHeight-250),nil)
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.rewardTv:setPosition(ccp(25,30))
    self.bgLayer:addChild(self.rewardTv)
    self.rewardTv:setMaxDisToBottomOrTop(120)
end

--这里是tableView的详细逻辑 handler:方法索引  fn:方法名 idx:cell索引 cel:cell
function killRaceRewardDialogTab1:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.rewardNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth-50,150)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rewardItem = self.rewardData[idx+1]
        if rewardItem then
    		local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
    		backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,150-6))
    		backSprie:ignoreAnchorPointForPosition(false)
    		backSprie:setAnchorPoint(ccp(0,0))
    		cell:addChild(backSprie,1)

            local bgWidth,bgHeight = backSprie:getContentSize().width,backSprie:getContentSize().height

            local fontSize = 25
            if G_isLongLanguage()==true then
                fontSize = 18
            end
            local completeNum = killRaceVoApi:getDayTaskSchedule(idx+1)
            completeNum = completeNum>rewardItem[1] and rewardItem[1] or completeNum
            -- 任务描述
            local taskDescLb = GetTTFLabelWrap(getlocal("killRace_reward_daily_desc_"..(idx+1),{completeNum,rewardItem[1]}),G_t4,CCSizeMake(bgWidth/2+50,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            taskDescLb:setAnchorPoint(ccp(0,0.5))
            taskDescLb:setPosition(ccp(20,bgHeight-taskDescLb:getContentSize().height/2-15))
            -- taskDescLb:setColor(G_ColorServerLocalBlue)
            backSprie:addChild(taskDescLb)

            -- 奖励文字
            local rewardLb = GetTTFLabelWrap(getlocal("award")..":",G_t6,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rewardLb:setAnchorPoint(ccp(0,0.5))
            rewardLb:setPosition(ccp(taskDescLb:getPositionX(),(bgHeight-taskDescLb:getContentSize().height-20)/2))
            -- rewardLb:setColor(G_ColorServerLocalBlue)
            backSprie:addChild(rewardLb)

            local iconWidth = 70
            -- 奖励K币
            local kCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
            kCoinSp:setAnchorPoint(ccp(0,0.5))
            kCoinSp:setPosition(ccp(rewardLb:getPositionX()+rewardLb:getContentSize().width,rewardLb:getPositionY()))
            kCoinSp:setScale(iconWidth/kCoinSp:getContentSize().width)
            backSprie:addChild(kCoinSp)

            local coinNumLb = GetTTFLabelWrap("x"..rewardItem[2],G_t11,CCSizeMake(100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            coinNumLb:setAnchorPoint(ccp(0,0.5))
            coinNumLb:setPosition(ccp(kCoinSp:getPositionX()+iconWidth,kCoinSp:getPositionY()))
            backSprie:addChild(coinNumLb)

            -- 首胜标识
            if idx==0 then
                local firstVictorySp = CCSprite:createWithSpriteFrameName("killRace_reward_first_victory.png")
                firstVictorySp:setAnchorPoint(ccp(1,1))
                firstVictorySp:setPosition(ccp(bgWidth,bgHeight))
                backSprie:addChild(firstVictorySp)

                local firstVictoryLb = GetTTFLabelWrap(getlocal("killRace_reward_daily_first"),G_t5,CCSizeMake(firstVictorySp:getContentSize().width-40,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
                firstVictoryLb:setPosition(getCenterPoint(firstVictorySp))
                firstVictorySp:addChild(firstVictoryLb)
            end

            local function getHandler()
                if self.rewardTv and self.rewardTv:getScrollEnable()==true and self.rewardTv:getIsScrolled()==false then
                    if G_checkClickEnable()==false then
                        do
                            return
                        end
                    else
                        base.setWaitTime=G_getCurDeviceMillTime()
                    end
                    PlayEffect(audioCfg.mouseClick)
                    local function getCallBack()
                        if self.rewardTv then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),28)
                            local recordPoint = self.rewardTv:getRecordPoint()
                            self.rewardTv:reloadData()
                            self.rewardTv:recoverToRecordPoint(recordPoint)
                        end
                        if self.parent then
                            self.parent:refreshTabRedIcon()
                        end
                    end
                    killRaceVoApi:requestDayRewardGet(getCallBack,idx+1)
                end
            end
            local canReceive = 0
            local btnStr = ""
            -- 完成
            if killRaceVoApi:getDayTaskSchedule(idx+1)>=rewardItem[1] then
                if killRaceVoApi:getDayRewardFlag(idx+1)==1 then
                    btnStr = getlocal("activity_hadReward")
                    canReceive = 2
                else
                    btnStr = getlocal("daily_scene_get")
                end
            else
                btnStr = getlocal("noReached") -- 未完成
                canReceive = 1
            end
            if canReceive==2 then
                local finishedSp=CCSprite:createWithSpriteFrameName("daily_active_reward_ok.png")
                finishedSp:setPosition(ccp(bgWidth-90,rewardLb:getPositionY()))
                backSprie:addChild(finishedSp,1)
            else
                local getItem = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",getHandler,nil,btnStr,25)
                getItem:setPosition(ccp(bgWidth-90,rewardLb:getPositionY()))
                getItem:setScale(0.8)
                if canReceive==0 then
                    getItem:setEnabled(true)
                else
                    getItem:setEnabled(false)
                end
                local menu = CCMenu:createWithItem(getItem)
                menu:setPosition(ccp(0,0))
                menu:setTouchPriority(-(self.layerNum-1)*20-2)
                cell:addChild(menu,3)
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

function killRaceRewardDialogTab1:dispose()
    
    if self.bgLayer then
	    self.bgLayer:removeFromParentAndCleanup(true)
	  	self.bgLayer = nil
	end

	self.layerNum = nil
	self.parent = nil
	self.rewardTv = nil
    self.rewardData = nil -- 奖励数据
    self.rewardNum = nil -- 奖励数量
end



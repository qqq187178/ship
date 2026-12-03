-- 夺海奇兵 段位奖励
killRaceRewardDialogTab2={}

function killRaceRewardDialogTab2:new(layerNum)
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
    
function killRaceRewardDialogTab2:initRewardData()

    self.rewardData = killRaceCfg.levelTask
    self.rewardNum = SizeOfTable(self.rewardData)
end

function killRaceRewardDialogTab2:init(layerNum,parent)

    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local fontSize = 25
    if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
        fontSize = 22
    end

    local promptLb = GetTTFLabelWrap(getlocal("killRace_reward_grade_prompt"),G_t5,CCSizeMake(G_VisibleSizeWidth-150,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    promptLb:setAnchorPoint(ccp(0.5,0.5))
    promptLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-190))
    self.bgLayer:addChild(promptLb)

    local function infoHandler()
        local td=smallDialog:new()
        local str1 = getlocal("killRace_reward_grade_info_1")
        local str2 = getlocal("killRace_reward_grade_info_2")
        local str3 = getlocal("killRace_reward_grade_info_3")
        local str4 = getlocal("killRace_reward_grade_info_4")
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

function killRaceRewardDialogTab2:initTableView()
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
function killRaceRewardDialogTab2:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return self.rewardNum
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize
        tmpSize=CCSizeMake(G_VisibleSizeWidth-50,150)
        return tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local rewardItem = self.rewardData[idx+2]
        rewardItem = rewardItem.r
        if rewardItem then
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_task_item_bg.png",CCRect(25, 25, 5, 5),function()end)
            backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-50,150-6))
            backSprie:ignoreAnchorPointForPosition(false)
            backSprie:setAnchorPoint(ccp(0,0))
            cell:addChild(backSprie,1)

            local bgWidth,bgHeight = backSprie:getContentSize().width,backSprie:getContentSize().height

            local gradeWidth = 120
            local gradeIconSp = killRaceVoApi:getGradeIcon(idx+2)
            gradeIconSp:setScale(gradeWidth/gradeIconSp:getContentSize().width)
            gradeIconSp:setAnchorPoint(ccp(0.5,0.5))
            gradeIconSp:setPosition(ccp(20+gradeWidth/2,bgHeight/2))
            backSprie:addChild(gradeIconSp)

            local fontSize = 25
            if G_isLongLanguage()==true then
                fontSize = 20
            end
            -- 任务描述
            local taskDescLb = GetTTFLabelWrap(getlocal("killRace_reward_grade_desc",{killRaceVoApi:getGradeName(idx+2)}),G_t4,CCSizeMake(bgWidth-170,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            taskDescLb:setAnchorPoint(ccp(0,0.5))
            taskDescLb:setPosition(ccp(gradeIconSp:getPositionX()+gradeWidth/2+10,bgHeight-taskDescLb:getContentSize().height/2-15))
            -- taskDescLb:setColor(G_ColorServerLocalBlue)
            backSprie:addChild(taskDescLb)

            -- 奖励文字
            local rewardLb = GetTTFLabelWrap(getlocal("award")..":",G_t6,CCSizeMake(120,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
            rewardLb:setAnchorPoint(ccp(0,0.5))
            rewardLb:setPosition(ccp(taskDescLb:getPositionX(),(bgHeight-taskDescLb:getContentSize().height-20)/2))
            -- rewardLb:setColor(G_ColorServerLocalBlue)
            backSprie:addChild(rewardLb)

            local iconWidth = 60
            -- 奖励K币
            local kCoinSp = CCSprite:createWithSpriteFrameName("killRace_k_coin.png")
            kCoinSp:setAnchorPoint(ccp(0,0.5))
            kCoinSp:setPosition(ccp(rewardLb:getPositionX()+rewardLb:getContentSize().width,rewardLb:getPositionY()))
            kCoinSp:setScale((iconWidth-4)/kCoinSp:getContentSize().width)
            backSprie:addChild(kCoinSp)

            local coinNumLb = GetTTFLabelWrap("x"..rewardItem[1],G_t11,CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
            coinNumLb:setAnchorPoint(ccp(0.5,1))
            coinNumLb:setPosition(ccp(kCoinSp:getPositionX()+iconWidth/2,kCoinSp:getPositionY()-iconWidth/2+10))
            backSprie:addChild(coinNumLb)

            local rewardTb = FormatItem(rewardItem[2])
            if rewardTb[1] then
                -- 图片
                local rewardPic = rewardTb[1].pic
                if rewardPic=="resourse_normal_gem.png" then
                    rewardPic = "killRace_big_gem.png"
                end
                -- 奖励钻石
                local gemSp = CCSprite:createWithSpriteFrameName(rewardPic)
                gemSp:setAnchorPoint(ccp(0,0.5))
                gemSp:setPosition(ccp(kCoinSp:getPositionX()+iconWidth+10,kCoinSp:getPositionY()+3))
                gemSp:setScale(iconWidth/kCoinSp:getContentSize().width)
                backSprie:addChild(gemSp)

                local gemNumLb = GetTTFLabelWrap("x"..rewardTb[1].num,G_t11,CCSizeMake(80,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                gemNumLb:setAnchorPoint(ccp(0.5,1))
                gemNumLb:setPosition(ccp(gemSp:getPositionX()+iconWidth/2,gemSp:getPositionY()-iconWidth/2+7))
                backSprie:addChild(gemNumLb)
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
                        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("receivereward_received_success"),28)
                        if self.rewardTv then
                            local recordPoint = self.rewardTv:getRecordPoint()
                            self.rewardTv:reloadData()
                            self.rewardTv:recoverToRecordPoint(recordPoint)
                        end
                        if rewardTb[1].num and rewardTb[1].num>0 then
                            playerVoApi:setGems(playerVoApi:getGems()+rewardTb[1].num)
                        end
                        if self.parent then
                            self.parent:refreshTabRedIcon()
                        end
                    end
                    killRaceVoApi:requestGradeRewardGet(getCallBack,idx+2)
                end
            end
            local canReceive = 0
            local btnStr = ""
            -- 完成
            if killRaceVoApi:getMaxGrade()>=(idx+2) then
                if killRaceVoApi:getGradeRewardFlag(idx+2)==1 then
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

function killRaceRewardDialogTab2:dispose()
    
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



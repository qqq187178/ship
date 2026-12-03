acRoulette2DialogTab1ForKo={}

function acRoulette2DialogTab1ForKo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
	
    self.bgLayer=nil -- 层
    self.playBtn=nil -- 抽奖按钮
    self.freeBtn = nil
    self.playTenBtn = nil -- 十连抽按钮
    self.layerNum=nil
    self.acRouletteDialog=nil
    self.reward=nil -- 抽奖得到的奖励
    self.report = nil -- 十连抽返回
    self.touchEnabledSp=nil --  动画播放过程中界面上遮一层不让玩家点击，只能等待动画完成

    self.descH = nil  -- 上方描述文字区域的高度

    self.rewardPoolIconTable = nil--奖励池中奖励图标的集合
    self.isLockReward = nil -- 是否锁定了获得的奖励
    self.lockRewardIndex = nil -- 获得的奖励的索引
    self.lockSelectedWay = nil--获得的奖励所在路线
    self.wayIndex = nil--每条路上最近显示的奖励图标的index
    self.movePerTime = nil -- 移动时间
    self.perTime = nil-- 奖励图标出现时间
    self.isEndAction = nil--动画是否终止
    self.paodan = nil
    self.rewardIcon = nil --奖励图标
    self.tvForAction = nil
    self.lineBgTable = nil

    self.hideThisTab = nil --当前页签是否被隐藏（隐藏的话所有的动画移除）
    self.diffPoint = nil --开炮1次得到的物资数
    self.maskSp = nil
    self.nameLb = nil
    self.itemDescLb = nil
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("boatImage/mainUi/activity/wheelfortune2ForKo.plist")

    return nc
end

function acRoulette2DialogTab1ForKo:init(layerNum,selectedTabIndex,acRouletteDialog)
    self.layerNum=layerNum
    self.acRouletteDialog=acRouletteDialog
    self.bgLayer=CCLayer:create()
    self.movePerTime = 0.003
    self.perTime = 0.4
    self:initDesc()
    self:initRoulette()
    return self.bgLayer
end

    

--初始化上半部的今日抽奖信息
function acRoulette2DialogTab1ForKo:initDesc()
    self.descH = 250

    local capInSet = CCRect(20, 20, 10, 10);
    local function bgClick(hd,fn,idx)
    end
    self.titleBg=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",capInSet,bgClick)
    self.titleBg:setContentSize(CCSizeMake(G_VisibleSize.width-40, self.descH))
    self.titleBg:setAnchorPoint(ccp(0,1));
    self.titleBg:setPosition(ccp(20,G_VisibleSize.height-85-80))
    self.bgLayer:addChild(self.titleBg,1)

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSize.width-80,self.descH - 40),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    self.tv:setPosition(10,20)
    self.titleBg:addChild(self.tv,2)
    self.tv:setMaxDisToBottomOrTop(50)

end



function acRoulette2DialogTab1ForKo:eventHandler(handler,fn,idx,cel)
    if fn=="numberOfCellsInTableView" then
        return 1
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(G_VisibleSize.width-80,self.descH + 50)
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()

        local vo=acRoulette2VoApi:getAcVo()
        local cellHeight = self.descH + 50

        self.descLb=GetTTFLabel(getlocal("activity_wheelFortune_cost"),25)
        self.descLb:setAnchorPoint(ccp(0,0.5));
        self.descLb:setPosition(ccp(10,cellHeight-20));
        cell:addChild(self.descLb,2);
        self.descLb:setColor(G_ColorGreen)

        -- self.numLb=GetBMLabel(vo.consume or 0,G_GoldFontSrc,15)
        self.numLb=GetTTFLabel(vo.consume or 0,30)
        self.numLb:setAnchorPoint(ccp(0,0.5));
        self.numLb:setPosition(ccp(15+self.descLb:getContentSize().width,cellHeight-20));
        cell:addChild(self.numLb,2);
        self.numLb:setColor(G_ColorYellow)

        self.gemIcon = CCSprite:createWithSpriteFrameName("IconGold.png")
        local scale=1.5
        self.gemIcon:setScale(scale)
        self.gemIcon:setAnchorPoint(ccp(0.5,0.5))
        self.gemIcon:setPosition(ccp(15+self.descLb:getContentSize().width+self.numLb:getContentSize().width+self.gemIcon:getContentSize().width/2*scale,cellHeight-20))
        cell:addChild(self.gemIcon,1)


        self.descLb1=GetTTFLabel(getlocal("activity_wheelFortune2_reward_countForKo",{acRoulette2VoApi:getUsedNum()}),25)
        self.descLb1:setAnchorPoint(ccp(0,1));
        self.descLb1:setPosition(ccp(10,cellHeight-self.numLb:getContentSize().height-10));
        cell:addChild(self.descLb1,2);
        self.descLb1:setColor(G_ColorGreen)


        local rouletteCfg=acRoulette2VoApi:getRouletteCfg()
        local descStr=getlocal("activity_wheelFortune2_tip_1ForKo",{rouletteCfg.lotteryConsume})..getlocal("activity_wheelFortune2_tip_1add")
        self.descLb2=GetTTFLabelWrap(descStr,22,CCSizeMake(G_VisibleSizeWidth-100,cellHeight),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        self.descLb2:setAnchorPoint(ccp(0,1));
        self.descLb2:setPosition(ccp(10,cellHeight-self.numLb:getContentSize().height-self.descLb1:getContentSize().height-20));
        cell:addChild(self.descLb2,2);

        local descSLb=GetTTFLabelWrap(descStr,22,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        
        local descStr1=getlocal("activity_wheelFortune2_tip_2ForKo")
        self.descLb3=GetTTFLabelWrap(descStr1,22,CCSizeMake(G_VisibleSizeWidth-100,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentTop)
        self.descLb3:setAnchorPoint(ccp(0,1));
        self.descLb3:setPosition(ccp(10,cellHeight-self.numLb:getContentSize().height-self.descLb1:getContentSize().height-20-descSLb:getContentSize().height));
        cell:addChild(self.descLb3,2);
        self.descLb3:setColor(G_ColorRed)

        return cell
    elseif fn=="ccTouchBegan" then
        self.isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        self.isMoved=true
    elseif fn=="ccTouchEnded"  then

    end
end

--初始化赌博机
function acRoulette2DialogTab1ForKo:initRoulette()
    local leftChips=GetTTFLabelWrap(getlocal("activity_wheelFortune_rest_count"),24,CCSizeMake(180,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    leftChips:setAnchorPoint(ccp(0.5,0.5))
    leftChips:setPosition(ccp(100,125))
    self.bgLayer:addChild(leftChips,1)

    local leftNum=acRoulette2VoApi:getLeftNum()
    self.chipNumLb=GetTTFLabel(leftNum,30)
    self.chipNumLb:setAnchorPoint(ccp(0.5,0));
    self.chipNumLb:setPosition(ccp(100,50));
    self.bgLayer:addChild(self.chipNumLb,2)

    local function touch()
        if (self.reward or self.report) and self.isEndAction == nil then
            self:showGetReward()
        end
    end
    self.touchEnabledSp=LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 10, 10),touch)
    self.touchEnabledSp:setAnchorPoint(ccp(0,0))
    self.touchEnabledSp:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight))
    self.touchEnabledSp:setIsSallow(false)
    self.touchEnabledSp:setTouchPriority(-(self.layerNum-1)*20-7)
    -- sceneGame:addChild(self.touchEnabledSp,self.layerNum)
    self.bgLayer:addChild(self.touchEnabledSp,self.layerNum)
    self.touchEnabledSp:setOpacity(0)
    self.touchEnabledSp:setPosition(ccp(0,0))
    self.touchEnabledSp:setVisible(false)

    local function onPlay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.reward or self.report then
            do
              return
            end
        end
        if (acRoulette2VoApi:checkCanPlay())==true then
            local function wheelfortuneCallback(fn,data)
                self.touchEnabledSp:setVisible(true)
                self.touchEnabledSp:setPosition(ccp(0,0))
                if self.acRouletteDialog then
                    self.acRouletteDialog.canClickTab=false
                end
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if self and self.bgLayer then
                        if sData and sData.data and sData.data.wheelFortune2 and sData.data.wheelFortune2.active then
                            local vo=acRoulette2VoApi:getAcVo()
                            local oldPoint=vo.point

                            local updateData=sData.data.wheelFortune2.active
                            acRoulette2VoApi:updateData(updateData)
                            if self and self.acRouletteDialog then
                                self.acRouletteDialog:refresh()
                            end

                            local newVo=acRoulette2VoApi:getAcVo()
                            local newPoint=newVo.point

                            self.diffPoint=newPoint-oldPoint
                            if self.diffPoint<0 then
                                self.diffPoint=0
                            end
                        end
                        self.playBtn:setEnabled(false)
                        self.freeBtn:setEnabled(false)
                        self.playTenBtn:setEnabled(false)
                        if sData and sData.data and sData.data.wheelFortune2 and sData.data.wheelFortune2.reward then
                            self.reward=FormatItem(sData.data.wheelFortune2.reward) or {}
                            self.isEndAction = nil
                            -- for k,v in pairs(self.reward) do
                            --     G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),nil,true)
                            -- end
                            local rouletteCfg=acRoulette2VoApi:getRouletteCfg()
                            local rewardPool=FormatItem(rouletteCfg.pool,nil,true) or {}
                            for a,b in pairs(self.reward) do
                                for k,v in pairs(rewardPool) do
                                    if v and v.type == b.type and v.key == b.key and v.etype == b.etype and v.id == b.id then
                                        self.lockRewardIndex = v.index
                                    end
                                end
                            end
                            
                            local random = math.random(1,10)
                            self.lockSelectedWay  = 1
                            if random > 5 then
                                self.lockSelectedWay  = 2
                            end

                            -- local nowIndex = self.wayIndex[self.lockSelectedWay]
                            local jiangeNum = 1
                            -- if self.lockRewardIndex > nowIndex then
                            --     jiangeNum = self.lockRewardIndex - nowIndex
                            -- else
                            --     jiangeNum = 12 - nowIndex + self.lockRewardIndex
                            -- end

                            self:play(jiangeNum,self.lockSelectedWay)

                        end
                    end
                else
                    if self and self.touchEnabledSp then
                        self.touchEnabledSp:setVisible(false)
                        self.touchEnabledSp:setPosition(ccp(10000,0))
                    end
                    if self.acRouletteDialog then
                        self.acRouletteDialog.canClickTab=true
                    end
                end
            end

            socketHelper:activeWheelfortune2(1,wheelfortuneCallback)
        end
    end
    local textSize = 25 
    if platCfg.platCfgBMImage[G_curPlatName()]~=nil or G_curPlatName()=="androidzhongshouyouru" or G_curPlatName()=="12" then
        textSize=20
    end
    self.playBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onPlay,nil,getlocal("activity_wheelFortune2_reward_btnForKo"),textSize)
    self.playBtn:setAnchorPoint(ccp(1,0))
    local playBtnMenu=CCMenu:createWithItem(self.playBtn)
    playBtnMenu:setAnchorPoint(ccp(1,0))
    playBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width - 20 ,115))
    playBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(playBtnMenu,5)
    self.playBtn:setEnabled(false)

    self.freeBtn = GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall_Down.png",onPlay,nil,getlocal("daily_lotto_tip_2"),textSize)
    self.freeBtn:setAnchorPoint(ccp(1,0))
    local freeBtnMenu=CCMenu:createWithItem(self.freeBtn)
    freeBtnMenu:setAnchorPoint(ccp(1,0))
    freeBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width - 20 ,115))
    freeBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(freeBtnMenu,5)
    self.freeBtn:setVisible(false)
    self.freeBtn:setEnabled(false)
    if (acRoulette2VoApi:checkCanPlay())==true then
        local leftNum1,freeNum=acRoulette2VoApi:getLeftNum()
        if freeNum>0 then
            self.playBtn:setVisible(false)
            self.freeBtn:setVisible(true)
            self.freeBtn:setEnabled(true)
        else
            self.playBtn:setVisible(true)
            self.playBtn:setEnabled(true)
        end
    end

    local function onTenPlay()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        if self.reward or self.report then
            do
              return
            end
        end
        if (acRoulette2VoApi:checkCanTenPlay())==true then
            if (acRoulette2VoApi:checkCanPlay())==true then
                local leftNum1,freeNum=acRoulette2VoApi:getLeftNum()
                if freeNum>0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_wheelFortune2_has_free"),28)
                    do return end
                end
            end

            local function wheelfortuneCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true then
                    if self and self.bgLayer then

                        if sData and sData.data and sData.data.wheelFortune2 and sData.data.wheelFortune2.active then
                            local updateData=sData.data.wheelFortune2.active
                            acRoulette2VoApi:updateData(updateData)
                        end

                        if sData and sData.data and sData.data.wheelFortune2 and sData.data.wheelFortune2.report then
                            self.report = sData.data.wheelFortune2.report or {}
                            self.isEndAction = nil
                            local random = math.random(1,10)
                            local selectedWay  = 1
                            if random > 5 then
                                selectedWay  = 2
                            end

                            local jiangeNum = 1--math.random(1,12)
                            self:play(jiangeNum,selectedWay, true)
                        end

                        if self.acRouletteDialog then
                            self.acRouletteDialog:refresh()
                        end
                    end
                end
            end
            socketHelper:activeWheelfortune2(5,wheelfortuneCallback)
        end
    end

    self.playTenBtn = GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall_Down.png",onTenPlay,nil,getlocal("ten_roulette_btnForKo"),textSize)
    self.playTenBtn:setAnchorPoint(ccp(1,0))
    local playTenBtnMenu=CCMenu:createWithItem(self.playTenBtn)
    playTenBtnMenu:setAnchorPoint(ccp(1,0))
    playTenBtnMenu:setPosition(ccp(self.bgLayer:getContentSize().width - 20 ,30))
    playTenBtnMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(playTenBtnMenu,6)
    self.playTenBtn:setEnabled(false)

    if (acRoulette2VoApi:checkCanTenPlay())==true then
        self.playTenBtn:setEnabled(true)
    end

    --船图片
    local ship = CCSprite:createWithSpriteFrameName("wheelFortune2_ship.png")
    ship:setAnchorPoint(ccp(0.5,0))
    ship:setPosition(self.bgLayer:getContentSize().width/2, 30)
    self.bgLayer:addChild(ship,4)
    
    local rewardStartY = G_VisibleSizeHeight-170-self.descH - 10

    local function callBackForAction(...)
        return self:eventHandlerForAction(...)
    end
    local hdForAction= LuaEventHandler:createHandler(callBackForAction)
    self.tvForAction=LuaCCTableView:createWithEventHandler(hdForAction,CCSizeMake(self.bgLayer:getContentSize().width-40,400),nil)
    self.bgLayer:addChild(self.tvForAction,3)
    self.tvForAction:setAnchorPoint(ccp(0,0))
    self.tvForAction:setPosition(ccp(20,rewardStartY - 400))
    self.tvForAction:setMaxDisToBottomOrTop(20)

end

function acRoulette2DialogTab1ForKo:resetTvForAction()
    if self.tvForAction then
        self.tvForAction:reloadData()
    end
end

function acRoulette2DialogTab1ForKo:eventHandlerForAction(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(self.bgLayer:getContentSize().width-40,400)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease() 
    local rouletteCfg=acRoulette2VoApi:getRouletteCfg()
    local rewardPool=FormatItem(rouletteCfg.pool,nil,true) or {}

    self.rewardPoolIconTable = {}
    self.lineBgTable = {}
    
    local wayNum = {0,0} -- 每条路上创建的奖励图标的个数
    self.wayIndex = {0,0}-- 每条路上最近显示的奖励图标的index
    local delayTime1 = CCDelayTime:create(self.perTime)
    local delayTime2 = CCDelayTime:create(self.perTime)
    local rewardStartY = 400

    local function checkIfNeedCreate(way)--是否需要创建新图标
        local num = wayNum[way]
        if num < SizeOfTable(rewardPool) then
            return true
        end
        return false
    end

    local function addRewardForWay(way)
        local playLockAction
        local bool = checkIfNeedCreate(way)
        local index = self.wayIndex[way]
        local nowIndex
        if index < SizeOfTable(rewardPool) then
            nowIndex = index + 1
        else
            nowIndex = 1
        end
        if self.isEndAction == nil and self.isLockReward == nil then--没有立即显示结果并且没有锁定奖励
            if self.lockSelectedWay and self.lockSelectedWay == way then
                playLockAction = true
            end
        end


        local icon
        local startX,endX,Y
        if way == 1 then
            startX = -100
            endX = self.bgLayer:getContentSize().width+100
            Y = rewardStartY
        else
            startX = self.bgLayer:getContentSize().width+100
            endX = -100
            Y = rewardStartY - 150
        end
        if playLockAction  == true then
            icon = self:createRewardIconForWay(way, rewardPool[self.lockRewardIndex],true)
            icon:setPosition(startX,Y)
            cell:addChild(icon)
        else
            if bool == true then
                icon = self:createRewardIconForWay(way, rewardPool[nowIndex])
                icon:setPosition(startX,Y)
                cell:addChild(icon)
                wayNum[way] = wayNum[way] + 1
            else
                if self.rewardPoolIconTable[way][nowIndex] and self.rewardPoolIconTable[way][nowIndex][1] then
                    icon = self.rewardPoolIconTable[way][nowIndex][1]
                else
                    print("没有对应的已加载图标，报错啦啦啦啦啦啦啦啦啦~~")
                end
            end
            self.wayIndex[way] = nowIndex
        end

        if playLockAction == true then
            self.isLockReward = true
            self:rewardLockedActionForWay(icon, startX, (self.bgLayer:getContentSize().width-40)/2, Y, self.movePerTime,endX)
        else
            self:rewardActionForWay(icon, startX, endX, Y, self.movePerTime)
        end
    end

    local function addRewardForWay1()
        addRewardForWay(1)
    end

    local function addRewardForWay2()
       addRewardForWay(2)
    end
    local addFun1 = CCCallFuncN:create(addRewardForWay1)
    local addFun2 = CCCallFuncN:create(addRewardForWay2)

    for i=1,2 do
        self.rewardPoolIconTable[i] = {}
        local rect = CCRect(0, 0, 50, 50)
        local capInSet = CCRect(10, 10, 10, 10)
        local function cellClick(hd,fn,idx)
        end
        local lineBg =LuaCCScale9Sprite:createWithSpriteFrameName("wheelFortune2_bg2.png",capInSet,cellClick)

        lineBg:setContentSize(CCSizeMake(self.bgLayer:getContentSize().width - 40, 50))
        lineBg:ignoreAnchorPointForPosition(false)
        lineBg:setAnchorPoint(ccp(0,1))
        lineBg:setIsSallow(false)
        lineBg:setTouchPriority(-(self.layerNum-1)*20-2)
        cell:addChild(lineBg)
        
        local seq
        if i == 1 then
            lineBg:setPosition(ccp(0,rewardStartY))
            seq = CCSequence:createWithTwoActions(delayTime1,addFun1)
        else
            lineBg:setPosition(ccp(0,rewardStartY - 150))
            seq = CCSequence:createWithTwoActions(delayTime2,addFun2)
        end
        if self.hideThisTab == nil then
            lineBg:runAction(CCRepeatForever:create(seq))
        end
        self.lineBgTable[i] = lineBg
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

function acRoulette2DialogTab1ForKo:clearTotalActions()
    self.hideThisTab = true

    if self.lineBgTable then
       for k,v in pairs(self.lineBgTable) do
            local lineBg = tolua.cast(v,"CCSprite")
            if lineBg then
                lineBg:stopAllActions()
                lineBg:removeFromParentAndCleanup(true)
                lineBg = nil
            end
            v = nil
       end
       self.lineBgTable = nil
    end

    if self.paodan  then
        self.paodan:stopAllActions()
        self.paodan:removeFromParentAndCleanup(true)
        self.paodan = nil
    end

    if self.rewardIcon then
        self.rewardIcon:stopAllActions()
        self.rewardIcon:removeFromParentAndCleanup(true)
        self.rewardIcon = nil
    end

    if self.rewardPoolIconTable then
        for k,v in pairs(self.rewardPoolIconTable) do
            if v and v[1] then
                local icon = tolua.cast(v[1],"CCSprite")
                if icon then
                    icon:stopAllActions()
                    icon:removeFromParentAndCleanup(true)
                    icon = nil
                end
                v[1] = nil
                v = nil
            end
        end
        self.rewardPoolIconTable = nil--奖励池中奖励图标的集合
    end
end
--为某道上添加新奖励way哪条路上的 startX开始坐标 endX结束坐标 shipY Y坐标 moveSpeed移动速度 theParent 父容器
function acRoulette2DialogTab1ForKo:createRewardIconForWay(way, v, isLocked)
    local icon=G_getItemIcon(v,80, true, self.layerNum,nil,nil,nil,nil,nil,true)
    icon:setIsSallow(false)
    icon:setTouchPriority(-(self.layerNum-1)*20-4)

    local bg = CCSprite:createWithSpriteFrameName("wheelFortune2_bg1.png")
    bg:setAnchorPoint(ccp(0,1))
    icon:setPosition(bg:getContentSize().width/2, bg:getContentSize().height/2 - 12)
    bg:addChild(icon,1)
    
    if isLocked == nil then
        table.insert(self.rewardPoolIconTable[way],{bg,v})
    end
    return bg
end

--为某条路上的奖励图标添加动画
function acRoulette2DialogTab1ForKo:rewardActionForWay(icon, startX, endX, shipY, moveSpeed)
    local moveTime = moveSpeed * math.abs(endX - startX)
    local moveTo = CCMoveTo:create(moveTime,CCPointMake(endX,shipY))
    local function next()
        icon:stopAllActions()
        icon:setPosition(startX,shipY)
    end
    local ccfun = CCCallFuncN:create(next)
    local seq = CCSequence:createWithTwoActions(moveTo,ccfun)
    if self.hideThisTab == nil then
        icon:runAction(seq)
    end
end


--为某条路上已锁定的奖励图标添加动画
function acRoulette2DialogTab1ForKo:rewardLockedActionForWay(icon, startX, endX, shipY, moveSpeed,realEndX)
    
    local moveTime = moveSpeed * math.abs(endX - startX)
    local moveTo = CCMoveTo:create(moveTime,CCPointMake(endX,shipY))
    local function next()
        if self.isEndAction == nil then
            self:showGetReward()--展示得到的奖励
        end
        icon:stopAllActions()
        icon:removeFromParentAndCleanup(true)
        icon = nil
    end
    local ccfun = CCCallFuncN:create(next)
    local seq = CCSequence:createWithTwoActions(moveTo,ccfun)
    if self.hideThisTab == nil then
        icon:runAction(seq)
    end
end

--播放开炮动画
function acRoulette2DialogTab1ForKo:play(jiangeNum,lockSelectedWay,ten)
    if jiangeNum == nil then
        jiangeNum = 1
    end
    local fireParticle = CCParticleSystemQuad:create("boatImage/mainUi/activity/acRoulette2ForKoFire.plist")
    fireParticle:setPositionType(kCCPositionTypeGrouped)
    fireParticle:setPosition(self.bgLayer:getContentSize().width/2,100)
    fireParticle:setAutoRemoveOnFinish(true) -- 自动移除
    self.bgLayer:addChild(fireParticle,9)

    self.paodan = CCSprite:createWithSpriteFrameName("wheelFortune2_pao.png")
    self.bgLayer:addChild(self.paodan,3)
    self.paodan:setPosition(self.bgLayer:getContentSize().width/2,200)

    local moveTime = self.movePerTime * (self.bgLayer:getContentSize().width/2 +100) + (jiangeNum - 1) * self.perTime -- 0.6两个图标之间的时间间隔
    local moveTo = CCMoveTo:create(moveTime, CCPointMake(self.bgLayer:getContentSize().width/2,G_VisibleSizeHeight-170-self.descH - 90 - (lockSelectedWay - 1) * 150))
    local scaleTo = CCScaleTo:create(moveTime,0.4)
    local function showReward()
        if self.paodan  then
            self.paodan:stopAllActions()
            self.paodan:removeFromParentAndCleanup(true)
            self.paodan = nil
        end
        if ten and self.isEndAction == nil then -- 是否是十连抽
            self:showGetReward()
        end
    end
    local ccfun = CCCallFuncN:create(showReward)

    local fadeArr=CCArray:create()
    fadeArr:addObject(moveTo)
    fadeArr:addObject(scaleTo)
    local spawn=CCSpawn:create(fadeArr)

    local seq = CCSequence:createWithTwoActions(spawn,ccfun)
    self.paodan:runAction(seq)
end

function acRoulette2DialogTab1ForKo:showGetReward(rx,ry)
    self.isEndAction = true

    if self.paodan  then
        self.paodan:stopAllActions()
        self.paodan:removeFromParentAndCleanup(true)
        self.paodan = nil
    end

    if rx == nil or ry == nil then
        rx = self.bgLayer:getContentSize().width/2
        ry = G_VisibleSizeHeight-170-self.descH - 10 - 12-40
        if self.lockSelectedWay == 2 then
            startX = self.bgLayer:getContentSize().width+100
            endX = -100
            ry = ry - 150
        end
    end

    local fireParticle2 = CCParticleSystemQuad:create("boatImage/mainUi/activity/acRoulette2ForKoB.plist")
    fireParticle2:setPositionType(kCCPositionTypeGrouped)
    fireParticle2:setPosition(rx, ry)
    fireParticle2:setAutoRemoveOnFinish(true) -- 自动移除
    self.bgLayer:addChild(fireParticle2,20)

    if self.reward then
        for k,v in pairs(self.reward) do
            G_addPlayerAward(v.type,v.key,v.id,tonumber(v.num),nil,true)
        end

        local item = self.reward[1]
        self.rewardIcon = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
        local itemIcon = G_getItemIcon(item, 100, false, nil,nil,nil,nil,nil,nil,true)
        itemIcon:setAnchorPoint(ccp(0.5,0.5))
        self.rewardIcon:addChild(itemIcon)
        itemIcon:setPosition(getCenterPoint(self.rewardIcon))
        self.rewardIcon:setScale(0.4)
        self.rewardIcon:setPosition(rx,ry)
        self.bgLayer:addChild(self.rewardIcon,22)
        local scaleTo = CCScaleTo:create(0.2, 1)
        local scaleTo2 = CCScaleTo:create(0.2, 0.4)

        local delayTime = CCDelayTime:create(2)
        local delayTime2 = CCDelayTime:create(2)
        local function removeTheReward()
            if self.rewardIcon then
                self.rewardIcon:stopAllActions()
                self.rewardIcon:removeFromParentAndCleanup(true)
                self.rewardIcon = nil
            end

            local str=G_showRewardTip(self.reward,false)
            if self.diffPoint and self.diffPoint>0 then
                str=str..","..getlocal("activity_wheelFortune_subTitle_3").." x"..self.diffPoint
            end
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),str,28)
            
            self.reward = nil
            self.isLockReward = nil
            self.lockRewardIndex = nil
            self.lockSelectedWay = nil--选择的奖励路线
            self.diffPoint = nil
            
            self:doSomeReset()

            if self.maskSp then
                self.maskSp:setPosition(ccp(10000,0))
                self.maskSp:setVisible(false)
            end

            if self.nameLb then
                self.nameLb:setVisible(false)
            end
            if self.itemDescLb then
                self.itemDescLb:setVisible(false)
            end
            
        end

        local function showDesc()
            if self.maskSp==nil then
                local function tmpFunc()
                    removeTheReward()
                end
                self.maskSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tmpFunc)
                self.maskSp:setOpacity(255)
                local size=CCSizeMake(G_VisibleSize.width-20,G_VisibleSizeHeight-170-self.descH - 20)
                self.maskSp:setContentSize(size)
                self.maskSp:setAnchorPoint(ccp(0.5,0))
                self.maskSp:setPosition(ccp(G_VisibleSize.width/2,20))
                self.maskSp:setIsSallow(true)
                self.maskSp:setTouchPriority(-(self.layerNum-1)*20-5)
                self.bgLayer:addChild(self.maskSp,21)
            else
                self.maskSp:setPosition(ccp(G_VisibleSize.width/2,20))
                self.maskSp:setVisible(true)
            end

            local pointStr=getlocal("activity_wheelFortune_subTitle_3").." x"..self.diffPoint
            if self.nameLb==nil then
                self.nameLb=GetTTFLabel(item.name.." x"..item.num..","..pointStr,25)
                self.nameLb:setAnchorPoint(ccp(0.5,1))
                self.nameLb:setPosition(ccp(rx,ry-90))
                self.bgLayer:addChild(self.nameLb,23)
            else
                self.nameLb:setVisible(true)
                self.nameLb:setPosition(ccp(rx,ry-90))
                self.nameLb:setString(item.name.." x"..item.num..","..pointStr)
            end

            local isShowDesc=true
            for i=1,4 do
                if item.key=="r"..i then
                    isShowDesc=false
                end
            end
            if isShowDesc==true then
                if self.itemDescLb==nil then
                    self.itemDescLb=GetTTFLabelWrap(getlocal(item.desc),22,CCSizeMake(G_VisibleSizeWidth-180,300),kCCTextAlignmentCenter,kCCVerticalTextAlignmentTop)
                    self.itemDescLb:setAnchorPoint(ccp(0.5,1))
                    self.itemDescLb:setPosition(ccp(rx,ry-130))
                    self.bgLayer:addChild(self.itemDescLb,24)
                else
                    self.itemDescLb:setVisible(true)
                    self.itemDescLb:setPosition(ccp(rx,ry-130))
                    self.itemDescLb:setString(getlocal(item.desc))
                end
            else
                if self.itemDescLb then
                    self.itemDescLb:setVisible(false)
                end
            end
        end

        
        local showDescFun = CCCallFuncN:create(showDesc)
        local ccfun = CCCallFuncN:create(removeTheReward)
        local acArr = CCArray:create()
        acArr:addObject(scaleTo)
        acArr:addObject(showDescFun)
        acArr:addObject(delayTime)
        acArr:addObject(scaleTo2)
        acArr:addObject(ccfun)
        local seq = CCSequence:create(acArr)
        self.rewardIcon:runAction(seq)

    elseif self.report then
        local cfg=acRoulette2VoApi:getRouletteCfg()
        local content={}
        for k,v in pairs(self.report) do
            local awardTb=FormatItem(v[1],nil,true) or {}
            for m,n in pairs(awardTb) do
                local award=n or {}
                local index=acRoulette2VoApi:getIndexByNameAndType(award.name,award.type,award.num)
                if index and index>0 then
                    table.insert(content,{award=award,point=v[2],index=index})
                end
                G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
            end
        end
        if content and SizeOfTable(content)>0 then
            local function confirmHandler(awardIdx)
                self.report = nil
                self:doSomeReset()
            end
            smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_equipSearch_total"),content,nil,true,self.layerNum+1,confirmHandler,true,true)
        end
    
    else
        self:doSomeReset()        
    end
end


function acRoulette2DialogTab1ForKo:doSomeReset()

    self:refresh()

    if self.touchEnabledSp then
        self.touchEnabledSp:setVisible(false)
        self.touchEnabledSp:setPosition(ccp(10000,0))
    end

    if self.acRouletteDialog then
        self.acRouletteDialog.canClickTab=true
    end
end

function acRoulette2DialogTab1ForKo:fastTick()
    -- body
end

function acRoulette2DialogTab1ForKo:tick()
end

function acRoulette2DialogTab1ForKo:subtick()
end

function acRoulette2DialogTab1ForKo:refresh()
    if self and self.bgLayer then
        local leftNum=acRoulette2VoApi:getLeftNum()
        if self.chipNumLb and leftNum then
            self.chipNumLb:setString(leftNum)
        end
        
        if (acRoulette2VoApi:checkCanPlay())==true then
            local leftNum1,freeNum=acRoulette2VoApi:getLeftNum()
            if freeNum>0 then
                if self.playBtn then
                    self.playBtn:setVisible(false)
                    self.playBtn:setEnabled(false)
                end
                if self.freeBtn then
                    self.freeBtn:setVisible(true)
                    self.freeBtn:setEnabled(true)
                end
            else
                if self.playBtn then
                    self.playBtn:setVisible(true)
                    self.playBtn:setEnabled(true)
                end
                if self.freeBtn then
                    self.freeBtn:setVisible(false)
                    self.freeBtn:setEnabled(false)
                end
            end
        else
            if self.playBtn then
                self.playBtn:setVisible(true)
                self.playBtn:setEnabled(false)
            end
            if self.freeBtn then
                self.freeBtn:setVisible(false)
                self.freeBtn:setEnabled(false)
            end
        end

        if self.playBtn and (acRoulette2VoApi:checkCanPlay())==true then
            self.playBtn:setEnabled(true)
        else
            self.playBtn:setEnabled(false)
        end

        if self.playTenBtn and (acRoulette2VoApi:checkCanTenPlay())==true then
            self.playTenBtn:setEnabled(true)
        else
            self.playTenBtn:setEnabled(false)
        end

        local vo=acRoulette2VoApi:getAcVo()
        if self.titleBg then
            if self.numLb and vo and vo.consume then
                self.numLb:setString(vo.consume or 0)
            end
            if self.gemIcon and self.descLb and self.numLb then
                local scale=1.5
                local oldx,oldy = self.gemIcon:getPosition()
                self.gemIcon:setPosition(ccp(15+self.descLb:getContentSize().width+self.numLb:getContentSize().width+self.gemIcon:getContentSize().width/2*scale,oldy))
            end
            if self.descLb1 then
                local usedNum=acRoulette2VoApi:getUsedNum()
                if usedNum then
                    self.descLb1:setString(getlocal("activity_wheelFortune2_reward_countForKo",{usedNum}))
                end
            end
        end

    end
    
end

function acRoulette2DialogTab1ForKo:dispose()
    CCSpriteFrameCache:sharedSpriteFrameCache():removeSpriteFramesFromFile("boatImage/mainUi/activity/wheelfortune2ForKo.plist")
    CCTextureCache:sharedTextureCache():removeTextureForKey("boatImage/mainUi/activity/wheelfortune2ForKo.pvr.ccz")
    --base:removeFromNeedRefresh(self)
    
    self:clearTotalActions()
    if self.touchEnabledSp then
        self.touchEnabledSp:removeFromParentAndCleanup(true)
        self.touchEnabledSp=nil
    end
    self.tv=nil
    self.bgLayer=nil
    self.layerNum=nil
    self.reward=nil
    self.report = nil

    self.playBtn=nil
    self.freeBtn = nil
    self.playTenBtn = nil
    self.acRouletteDialog=nil
    self.descH = nil  -- 上方描述文字区域的高度
    self.isLockReward = nil
    self.lockRewardIndex = nil
    self.lockSelectedWay = nil--选择的奖励路线
    self.wayIndex = nil
    self.movePerTime = nil -- 移动时间
    self.perTime = nil-- 奖励图标出现时间
    self.isEndAction = nil--动画是否终止
    self.paodan = nil
    self.tvForAction = nil
    self.hideThisTab = nil
    self.diffPoint = nil
    self.maskSp = nil
    self.nameLb = nil
    self.itemDescLb = nil
    self=nil
end







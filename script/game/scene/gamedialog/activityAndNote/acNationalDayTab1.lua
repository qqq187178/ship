acNationalDayTab1=commonDialog:new()

function acNationalDayTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self

    self:init()
	return nc
end	

function acNationalDayTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.count = 0
    self.pointR = 0
    self.speed = 0
    self.state = 1
    self:initView()
    return self.bgLayer
end

function acNationalDayTab1:initView()
    local function touchDialog()
        print("click black"..self.state)
        if self.state==2 then
            self.state=3
        end
    end
    self.touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    self.touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    self.touchDialogBg:setContentSize(rect)
    self.touchDialogBg:setOpacity(0)
    self.touchDialogBg:setIsSallow(false) -- 点击事件透下去
    self.touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(self.touchDialogBg,1)

    local lastNum = acNationalDayVoApi:lastRefreshNum()
    local lastLb=GetTTFLabel(getlocal("activity_nationalDay_tab1_lastDesc",{lastNum}),28)
    lastLb:setAnchorPoint(ccp(0.5,0.5))
    lastLb:setPosition(ccp(G_VisibleSizeWidth*0.5,160))
    self.bgLayer:addChild(lastLb)
    self.lastLb = lastLb

    local function touchReward()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local award = FormatItem(acNationalDayVoApi:getShowAward(),nil, true)
        -- --排序的算法
        -- function comps(a,b)
        --     return a.key < b.key
        -- end

        -- --应用
        -- table.sort(award,comps);
        local sd=acNationalDayAwardDialog:new()
        sd:init(true,true,self.layerNum+1,getlocal("super_weapon_challenge_reward_preview"),"TankInforPanel.png",CCSizeMake(600,800),CCRect(130, 50, 1, 1),award)
    end
    -- local awardBtn=GetButtonItem("olympic_worldBtnadd.png","olympic_worldBtnadd.png","olympic_worldBtnadd.png",touchReward,nil,getlocal("BossBattle_lookReward"),25,11)
    local awardBtn=GetButtonItem("acNationalDay_worldBtnadd.png","acNationalDay_worldBtnadd.png","acNationalDay_worldBtnadd.png",touchReward,nil,"",25,11)
    awardBtn:setAnchorPoint(ccp(0.5,0))
    local awardMenu=CCMenu:createWithItem(awardBtn)
    awardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    awardMenu:setPosition(ccp(G_VisibleSizeWidth-80,G_VisibleSizeHeight-390))
    self.bgLayer:addChild(awardMenu)

    local lastLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),25)
    lastLb:setAnchorPoint(ccp(0.5,0))
    lastLb:setPosition(ccp(awardMenu:getPositionX(),awardMenu:getPositionY()-20))
    self.bgLayer:addChild(lastLb)

    local function onceTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        -- 判断是不是免费
        local freeFlag=acNationalDayVoApi:isFree()
        self:clkHandler(1,freeFlag)
    end
    local oneTrainBtn=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",onceTrainHandler,nil,getlocal("activity_nationalDay_tab1_btn1"),25,11)
    oneTrainBtn:setAnchorPoint(ccp(0.5,0))
    local oneTrainMenu=CCMenu:createWithItem(oneTrainBtn)
    oneTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneTrainMenu:setPosition(ccp(G_VisibleSizeWidth/2-150,30))
    self.bgLayer:addChild(oneTrainMenu)
    self.oneTrainBtn=oneTrainBtn

    local oneCostNode=CCNode:create()
    oneCostNode:setAnchorPoint(ccp(0.5,0))
    oneTrainBtn:addChild(oneCostNode)
    self.oneCostNode=oneCostNode
    local oneCost=acNationalDayVoApi:getCostOne()
    local oneCostLb=GetTTFLabel(tostring(oneCost),25)
    oneCostLb:setAnchorPoint(ccp(0,0))
    oneCostLb:setColor(G_ColorYellowPro)
    oneCostNode:addChild(oneCostLb)
    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(0,0))
    oneCostNode:addChild(oneGemsSp)
    local lbWidth=oneCostLb:getContentSize().width+oneGemsSp:getContentSize().width
    oneCostNode:setContentSize(CCSizeMake(lbWidth,1))
    oneCostLb:setPosition(ccp(0,0))
    oneGemsSp:setPosition(ccp(oneCostLb:getContentSize().width,0))
    oneCostNode:setPosition(ccp(oneTrainBtn:getContentSize().width/2,oneTrainBtn:getContentSize().height))

    local function tenTrainHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:clkHandler(10,false)
    end
    local tenTrainBtn=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",tenTrainHandler,nil,getlocal("activity_nationalDay_tab1_btn2"),25,11)
    tenTrainBtn:setAnchorPoint(ccp(0.5,0))
    local tenTrainMenu=CCMenu:createWithItem(tenTrainBtn)
    tenTrainMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    tenTrainMenu:setPosition(ccp(G_VisibleSizeWidth/2+150,30))
    self.bgLayer:addChild(tenTrainMenu)
    self.tenTrainBtn=tenTrainBtn

    local tenCostNode=CCNode:create()
    tenCostNode:setAnchorPoint(ccp(0.5,0))
    tenTrainBtn:addChild(tenCostNode)
    local tenCost=acNationalDayVoApi:getCostTen()
    local tenCostLb=GetTTFLabel(tostring(tenCost),25)
    tenCostLb:setAnchorPoint(ccp(0,0))
    tenCostLb:setColor(G_ColorYellowPro)
    tenCostNode:addChild(tenCostLb)
    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(0,0))
    tenCostNode:addChild(tenGemsSp)
    local lbWidth=tenCostLb:getContentSize().width+tenGemsSp:getContentSize().width
    tenCostNode:setContentSize(CCSizeMake(lbWidth,1))
    tenCostLb:setPosition(ccp(0,0))
    tenGemsSp:setPosition(ccp(tenCostLb:getContentSize().width,0))
    tenCostNode:setPosition(ccp(tenTrainBtn:getContentSize().width/2,tenTrainBtn:getContentSize().height))

    local freeFlag=acNationalDayVoApi:isFree()
    if freeFlag==true then
        if self.oneTrainBtn and self.tenTrainBtn then
            tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            if self.oneCostNode then
                self.oneCostNode:setVisible(false)
            end
            self.tenTrainBtn:setEnabled(false)
        end
    end

    self:initTrun()
end



function acNationalDayTab1:initTrun()
    local mh1 = 50
    local mh2 = 80
    local scale = 0.9
    if G_isIphone5()==true or G_isIphoneX() == true then
        mh1 = 0
        mh2 = 0
        scale = 1
    end

    local girlImg = CCSprite:createWithSpriteFrameName("acNationalDay_gril.png")
    -- girlImg:setAnchorPoint(ccp(0,1))
    girlImg:setScaleX(-1)
    girlImg:setPosition(ccp(-20,G_VisibleSizeHeight-680+mh1))
    self.bgLayer:addChild(girlImg,1)

    local circleBg = CCSprite:createWithSpriteFrameName("acNationalDay_trunBkg.png")
    circleBg:setAnchorPoint(ccp(0.5,0.5))
    circleBg:setPosition(ccp(self.bgLayer:getContentSize().width*0.5,G_VisibleSizeHeight-620+mh2))
    self.bgLayer:addChild(circleBg,1)
    self.circleBg = circleBg
    circleBg:setScale(scale)

    local p = CCParticleSystemQuad:create("boatImage/mainUi/activity/acNationalDayPic.plist")
    p:setAnchorPoint(ccp(0,0))
    p.positionType = kCCPositionTypeFree
    p:setPosition(ccp(circleBg:getContentSize().width*0.5, circleBg:getContentSize().height*0.5))
    circleBg:addChild(p)

    local pointImg = CCSprite:createWithSpriteFrameName("acNationalDay_trunPoint.png")
    pointImg:setAnchorPoint(ccp(0.5,0))
    pointImg:setPosition(ccp(circleBg:getPositionX(),circleBg:getPositionY()))
    self.bgLayer:addChild(pointImg,1)
    self.pointImg = pointImg

    local function rechargeCallback()
        local function refreshFun()
            local function callFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.nationalDay then
                    acNationalDayVoApi:updata(sData.data.nationalDay)
                    self:updateUI()
                    local useGems = acNationalDayVoApi:getReshCost()
                    local diffGems = playerVoApi:getGems()-useGems
                    playerVoApi:setValue("gems",diffGems)
                end
            end
            socketHelper:nationDayRequest(1,1,1,callFun)
        end
        --刷新之前先判断当前任务有没有未领取的奖励
        local cost = acNationalDayVoApi:getReshCost()
        local title=getlocal("dialog_title_prompt")
        local content=getlocal("activity_nationalDay_tab1_centerBtnTip",{cost})
        local tipDialog=smallDialog:new()
        tipDialog:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0,0,400,350),CCRect(168,86,10,10),refreshFun,title,content,nil,self.layerNum+1)
    end
    self.startItem=GetButtonItem("acNationalDay_centerBtn.png","acNationalDay_centerBtn_down.png","acNationalDay_centerBtn.png",rechargeCallback,nil,getlocal("activity_nationalDay_tab1_centerBtnLab"),25,111)
    self.startItem:setAnchorPoint(ccp(0.5,0.5))
    local startMenu=CCMenu:createWithItem(self.startItem)
    startMenu:setPosition(ccp(circleBg:getPositionX(),circleBg:getPositionY()))
    startMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(startMenu,1)

    local x1 = 90
    local x2 = 190
    local x3 = 310
    local x4 = 400
    local y1 = 90
    local y2 = 190
    local y3 = 305
    local y4 = 420
    local awardList = acNationalDayVoApi:turnPool()
    self.poolIconList = {}
    for k=1,8 do
        local award = FormatItem(awardList[k])[1]
        local picIcon,iconScale = G_getItemIcon(award,80, true, self.layerNum)
        picIcon:setAnchorPoint(ccp(0.5,0.5))
        circleBg:addChild(picIcon,2)
        local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(picIcon:getContentSize().width-5,5)
        picIcon:addChild(numLb)

        local itemBkg = CCSprite:createWithSpriteFrameName("acNationalDay_itemBkg.png")
        itemBkg:setAnchorPoint(ccp(0.5,0.5))
        circleBg:addChild(itemBkg,1)

        if k==1 then
            itemBkg:setPosition(x3,y4)
        elseif k==2 then
            itemBkg:setPosition(x4,y3)
        elseif k ==3 then
            itemBkg:setPosition(x4,y2)
        elseif k==4 then
            itemBkg:setPosition(x3,y1)
        elseif k==5 then
            itemBkg:setPosition(x2,y1)
        elseif k==6 then
            itemBkg:setPosition(x1,y2)
        elseif k==7 then
            itemBkg:setPosition(x1,y3)
        elseif k==8 then
            itemBkg:setPosition(x2,y4)
        end
        picIcon:setPosition(ccp(itemBkg:getPositionX(),itemBkg:getPositionY()))
        table.insert(self.poolIconList,picIcon)
    end
end

function acNationalDayTab1:clkHandler(num,isFree)
    local function callFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            if num==1 then
                if isFree==false then
                    local useGems = acNationalDayVoApi:getCostOne()
                    local diffGems = playerVoApi:getGems()-useGems
                    playerVoApi:setValue("gems",diffGems)
                end
            else
                local useGems = acNationalDayVoApi:getCostTen()
                local diffGems = playerVoApi:getGems()-useGems
                playerVoApi:setValue("gems",diffGems)
            end

            if sData.data and sData.data.nationalDay then
                acNationalDayVoApi:updata(sData.data.nationalDay)
            end

            if sData.data==nil then
                do return end
            end

            local tipStr=""
            local getTank1=false
            local getTank2=false
            local getAward = {}
            if sData.data and sData.data.reward then
                local awardData=sData.data.reward

                local str = ""
                local nameStr 
                local content = {}
                for k,v in pairs(awardData) do
                    local award = FormatItem(v)[1]
                    getAward = award
                    table.insert(content,{award=award,point=0,index=award.index})
                    
                    if award.type=="h" then
                      heroVoApi:addSoul(award.key,award.num)
                    else
                       G_addPlayerAward(award.type,award.key,award.id,award.num,nil,true)
                    end
                end
                self.content = content
                --G_dayin(awardData)
                --G_dayin(getAward)
            end

            self.pointIdx = 1
            if num==1 then
                if sData.data and sData.data.nationalDay and sData.data.nationalDay.pool then
                    local itemData = sData.data.nationalDay.pool
                    if self.itemPool==nil then
                        self.itemPool = itemData
                    end
                    for i=1,SizeOfTable(self.itemPool) do
                        local award = FormatItem(self.itemPool[i])[1]
                        if award.key==getAward.key and award.num==getAward.num then
                            self.pointIdx = i
                            break
                        end
                        print(i.."/"..award.key)
                    end
                    self.itemPool = itemData
                end
                print("find"..self.pointIdx)
                self:playEffect()
            else
                self:getReward2()
            end
        end
    end
    socketHelper:nationDayRequest(2,num,"",callFun)
end

function acNationalDayTab1:playEffect()
    self.oneTrainBtn:setEnabled(false)
    self.tenTrainBtn:setEnabled(false)
    self.startItem:setEnabled(false)
    self.state = 2
end

function acNationalDayTab1:fastTick()
    --1正常 2播放 3显示结果
    if self.state==1 then   
    elseif self.state==2 or self.state==3 then
        self.count = self.count+1
        if self.count<100 then
            self.speed = math.min(self.speed+0.1, 10)
        else   
            self.speed = math.max(self.speed-0.1, 1)
        end
        
        self.pointR = (self.pointR+self.speed)%360
        self.pointImg:setRotation(self.pointR)

        if self.count>200 then
            self.state=3
        end

        if self.state==3 then
            local targetNum = self.pointIdx
            local randomNum = math.random(10,35)
            local targetMinR = 45*(targetNum-1)+randomNum
            local targetMaxR = 45 * targetNum
            if self.pointR>targetMinR and self.pointR<targetMaxR then
                self.state = 1
                self.count = 1
                self.speed = 1
                self.oneTrainBtn:setEnabled(true)
                self.tenTrainBtn:setEnabled(true)
                self.startItem:setEnabled(true)
                self:getReward()
            end
        end
    end
end

function acNationalDayTab1:playEffectEnd()
    self:getReward()
end

function acNationalDayTab1:getReward()
    local reward={self.content[1].award}
    local function callFun()
        self:updateUI()
    end
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showRewardItemDialog("TankInforPanel.png",CCSizeMake(550,450),CCRect(130, 50, 1, 1),getlocal("BossBattle_lookReward"),reward,false,self.layerNum+1,callFun)
end

function acNationalDayTab1:getReward2()
    smallDialog:showSearchEquipDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_wheelFortune4_reward"),self.content,nil,true,self.layerNum+1,nil,true,true,nil,true)  
    self:updateUI()
end

function acNationalDayTab1:updateUI()
    if self.poolIconList then
        local awardList = acNationalDayVoApi:turnPool()
        self.itemPool = awardList
        for k=1,8 do
            local icon = self.poolIconList[k]
            local sx = icon:getPositionX()
            local sy = icon:getPositionY()
            self.circleBg:removeChild(self.poolIconList[k],true)

            local award = FormatItem(awardList[k])[1]
            print(k.."---"..sx.."=="..sy.."[[["..award.key)
            local picIcon,iconScale = G_getItemIcon(award,80, true, self.layerNum)
            picIcon:setTouchPriority(-(self.layerNum-1)*20-5)
            picIcon:setAnchorPoint(ccp(0.5,0.5))
            self.circleBg:addChild(picIcon,2)
            local numLb=GetTTFLabel("x"..FormatNumber(award.num),25/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(picIcon:getContentSize().width-5,5)
            picIcon:addChild(numLb)
            picIcon:setPosition(ccp(sx,sy))
            self.poolIconList[k] = picIcon
        end
        local lastNum = acNationalDayVoApi:lastRefreshNum()
        self.lastLb:setString(getlocal("activity_nationalDay_tab1_lastDesc",{lastNum}))


        if self.oneTrainBtn and self.tenTrainBtn then
            local freeFlag=acNationalDayVoApi:isFree()
            if freeFlag==true then
                tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                if self.oneCostNode then
                    self.oneCostNode:setVisible(false)
                end
                self.tenTrainBtn:setEnabled(false)
            else
                self.oneCostNode:setVisible(true)
                self.tenTrainBtn:setEnabled(true)
                tolua.cast(self.oneTrainBtn:getChildByTag(11),"CCLabelTTF"):setString(getlocal("activity_nationalDay_tab1_btn1"))
            end
        end
    end
end

function acNationalDayTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self.state = 1
    self.count = 1
    self.speed = 1
    self.itemPool = nil
end
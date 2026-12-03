acHappydayTab1=commonDialog:new()

function acHappydayTab1:new()
	local nc={}
    setmetatable(nc, self)
	self.__index=self
    self.award={}
    self.boxBg={{},{},{}}
    self.boxs={{},{},{}}
    self.curSpeed = {} -- 当前速度
    self.curLeft = {} -- 当前剩余移动距离
    self.slotBg={}
    self.slotBg2={}
    self.curIdx={} --记录当前位置,为下次转盘补偿坐标
    self.isInit=false
    self.curSlot = {{},{},{}} -- 盘面数据
    self.slotLine = {}

	return nc
end	

function acHappydayTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.closeBtnItem = parent.closeBtnItem

    self:initView()
    return self.bgLayer
end

function acHappydayTab1:initView()
    local acVo=acHappydayVoApi:getAcVo()
    local yPosOffset = 0
    local height1 = 430
    local height2 = 895
    local height3 = 832
    local height4 = 630
    local width1 = 85
    if G_isIphone5()==true or G_isIphoneX() == true then
        yPosOffset=1136-960
    end

    local version = acHappydayVoApi:getVersion(  )
    local gap = 0
    local desLabelColor = ccc3(254,246,206)
    local desTvWidth = 435
    local desTvPosX = 100
    local menuItemDescScale = 1
    local menuItemDescPos = ccp(G_VisibleSizeWidth-88,G_VisibleSizeHeight-230)
    local boxName = "acChunjiepansheng_box_suiji.png"
    local boxScale = 0.6
    local logName = "acCollect_history.png"
    local btnName1Up = "BtnRechargeSmall.png"
    local btnName1Down = "BtnRechargeSmall_Down.png"
    local btnName2Up = "BtnRechargeSmall.png"
    local btnName2Down = "BtnRechargeSmall_Down.png"
    local slotFrameName = "acHappyday_midFrame.png"
    local slotLineName = "acHappyday_line.png"
    local desLabelStr = getlocal("activity_happyday_desc")
    if version>1 then
        gap = 100
        desLabelColor = G_ColorWhite
        desTvWidth = 390
        desTvPosX = 130
        menuItemDescScale = 0.8
        menuItemDescPos = ccp(G_VisibleSizeWidth-50,G_VisibleSizeHeight-200)
        height1 = 375
        height2 = 920
        height3 = 867
        height4 = 610
        width1 = 60
        boxName = "ac_tzdh_view.png"
        logName = "adj_icon_record.png"
        boxScale = 1
        btnName1Up = "ac_common_btn1.png"
        btnName1Down = "ac_common_btn2.png"
        btnName2Up = "ac_common_btn3.png"
        btnName2Down = "ac_common_btn4.png"
        slotFrameName = "acHappyday_midFrame_v"..version..".png"
        slotLineName = "acHappyday_line_v"..version..".png"
        desLabelStr = getlocal("activity_happyday_desc_v"..version)


        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
        local bigBg=CCSprite:create("public/acHappyday_bigBg_v"..version..".jpg")
        CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
        bigBg:setAnchorPoint(ccp(0.5,1))
        self.bgLayer:addChild(bigBg)
        bigBg:setScaleX(G_VisibleSizeWidth/bigBg:getContentSize().width)
        -- bigBg:setScaleY((G_VisibleSizeHeight-160)/bigBg:getContentSize().height)
        bigBg:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160))

        local patch = LuaCCScale9Sprite:createWithSpriteFrameName("acHappyday_patch.png",CCRect(350,15,1,1),function (  )end)
        patch:setContentSize(CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-160-bigBg:getContentSize().height))
        patch:setAnchorPoint(ccp(0.5,0))
        patch:setPosition(ccp(G_VisibleSizeWidth/2,0))
        self.bgLayer:addChild(patch)

        local awardLb=GetTTFLabel(getlocal("activity_timeLabel"),G_getLS(22,18))
        awardLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(awardLb)
        awardLb:setPosition(ccp(G_VisibleSizeWidth/2+100,G_VisibleSizeHeight-197+5))

    else
        local function bgClick( ... )
            -- body
        end
        local backSprite=LuaCCScale9Sprite:createWithSpriteFrameName("acHappyday_listBg.png",CCRect(15, 15, 20, 20),bgClick)
        backSprite:setContentSize(CCSizeMake(536,145))
        backSprite:setAnchorPoint(ccp(0.5,1))
        backSprite:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-194))
        self.bgLayer:addChild(backSprite)

        local pointBg=LuaCCScale9Sprite:createWithSpriteFrameName("acChunjiepansheng_caidai.png",CCRect(85,26,2,2),function()end)
        pointBg:setContentSize(CCSizeMake(400,60))
        pointBg:setAnchorPoint(ccp(0.5,1))
        pointBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-170))
        self.bgLayer:addChild(pointBg)

        local awardLb=GetTTFLabel(getlocal("activity_timeLabel"),20)
        awardLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(awardLb)
        awardLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-197+5))
        awardLb:setColor(ccc3(243,209,92))

        
    end

    local acVo=acHappydayVoApi:getAcVo()
    local timeStr=activityVoApi:getActivityTimeStr(acVo.st,acVo.acEt)
    local messageLabel=GetTTFLabel(timeStr,22)
    messageLabel:setAnchorPoint(ccp(0.5,0.5))
    messageLabel:setPosition(ccp(G_VisibleSizeWidth/2+gap, G_VisibleSizeHeight-230))
    self.bgLayer:addChild(messageLabel)
    
    local desTv,desLabel=G_LabelTableView(CCSizeMake(desTvWidth,70),desLabelStr,20,kCCTextAlignmentLeft)
    self.bgLayer:addChild(desTv)
    desTv:setPosition(ccp(desTvPosX+gap,G_VisibleSizeHeight-316))
    -- desTv:setAnchorPoint(ccp(0.5,1))
    desTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    desTv:setMaxDisToBottomOrTop(100)
    desLabel:setColor(desLabelColor)

    local function touch(tag,object)
        PlayEffect(audioCfg.mouseClick)
        local tabStr={}
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acHappydayVoApi.name)
            local reward = FormatItem(rewardData)[1]
            if version>1 then
                tabStr={" ",getlocal("sh_activity_happyday_notice5")," ",getlocal("sh_activity_happyday_notice4_v"..version,{reward.name})," ",getlocal("sh_activity_happyday_notice3_v"..version)," ",getlocal("sh_activity_happyday_notice2_v"..version,{reward.name})," ",getlocal("sh_activity_happyday_notice1_v"..version,{reward.name})," "}
            else
                tabStr={" ",getlocal("sh_activity_happyday_notice5")," ",getlocal("sh_activity_happyday_notice4",{reward.name})," ",getlocal("sh_activity_happyday_notice3")," ",getlocal("sh_activity_happyday_notice2",{reward.name})," ",getlocal("sh_activity_happyday_notice1",{reward.name})," "}
            end
        else
            if version>1 then
                tabStr={" ",getlocal("activity_happyday_notice4_v"..version)," ",getlocal("activity_happyday_notice3_v"..version)," ",getlocal("activity_happyday_notice2_v"..version)," ",getlocal("activity_happyday_notice1_v"..version)," "}
            else
                tabStr={" ",getlocal("activity_happyday_notice4")," ",getlocal("activity_happyday_notice3")," ",getlocal("activity_happyday_notice2")," ",getlocal("activity_happyday_notice1")," "}
            end
        end
        local tabColor={nil, nil, nil, nil, nil,nil, nil,nil,nil}      
        local td=smallDialog:new()
        local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,20,tabColor,nil,nil,true)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    local menuItemDesc=GetButtonItem("acHappyday_info.png","acHappyday_info_down.png","acHappyday_info.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    menuItemDesc:setScale(menuItemDescScale)
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(menuItemDescPos)
    self.bgLayer:addChild(menuDesc)

    local function touchDialog()
        if(next(self.award)~=nil)then
            PlayEffect(audioCfg.mouseClick)
            print("跳过动画")
            for i=1,self.slotMachineNum do
                self.curLeft[i]=0
            end
            local showNum = 5 -- 显示部分为5列
            for i=1,self.slotMachineNum do
                for j=1,showNum do
                    self.curSlot[i][j]=G_clone(self.curSlot)[i][self.boxNum-showNum+j]
                end
                self.curIdx[i] = 3-- 只是改变盘面,不改变次序,所以当前位置复位
            end
            self:initSlotUI()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setIsSallow(false) -- 点击事件透下去
    touchDialogBg:setPosition(getCenterPoint(self.bgLayer))
    self.bgLayer:addChild(touchDialogBg,10)

    
    


    local function clickBoxHandler()
        if version >1 then
            G_showReward2(acVo.basePool,self.layerNum+1,CCSizeMake(600,650),true,getlocal("activity_happyday_award_title1_v"..version),"",nil,nil,getlocal("activity_happyday_award_title2_v"..version),acVo.pool[1],getlocal("activity_happyday_award_title3_v"..version),acVo.pool[2],getlocal("activity_happyday_award_title4_v"..version),acVo.pool[3],getlocal("activity_happyday_award_title5_v"..version),acVo.pool[4],getlocal("activity_happyday_award_title6_v"..version),acVo.pool[5],1)
        else
            G_showReward2(acVo.basePool,self.layerNum+1,CCSizeMake(600,650),true,getlocal("activity_happyday_award_title1"),"",nil,nil,getlocal("activity_happyday_award_title2"),acVo.pool[1],getlocal("activity_happyday_award_title3"),acVo.pool[2],getlocal("activity_happyday_award_title4"),acVo.pool[3],getlocal("activity_happyday_award_title5"),acVo.pool[4],getlocal("activity_happyday_award_title6"),acVo.pool[5],1)
        end
    end
    local boxSp=LuaCCSprite:createWithSpriteFrameName(boxName,clickBoxHandler)
    boxSp:setTouchPriority(-(self.layerNum-1)*20-2)
    boxSp:setAnchorPoint(ccp(0.5,0))
    boxSp:setPosition(570,G_VisibleSizeHeight-height1-5-yPosOffset*(1/4))
    self.bgLayer:addChild(boxSp)
    boxSp:setScale(boxScale)
    
    local awardLb=GetTTFLabel(getlocal("activity_happyday_award"),20)
    awardLb:setAnchorPoint(ccp(0.5,1))
    -- awardLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(awardLb)
    awardLb:setPosition(ccp(570,G_VisibleSizeHeight-height1+5-yPosOffset*(1/4)))

    local function clickLogHandler()
        local function getReportLogCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true then 
                if sData.data.report ==nil or #sData.data.report ==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end

                local record={}
                if sData.data.report then
                    for k,v in pairs(sData.data.report) do
                        if v[3] and v[3]==1 then
                            if(base.harmonyversion==1)then
                                desc=getlocal("sh_activity_happyday_one")--.."("..getlocal("activity_happyday_big_reward_num",{v[5]})..")"
                            else
                                desc=getlocal("activity_happyday_one")--.."("..getlocal("activity_happyday_big_reward_num",{v[5]})..")"
                                if version> 1 then
                                    desc=getlocal("activity_happyday_one_v"..version)
                                end
                            end
                        else
                            if(base.harmonyversion==1)then
                                desc=getlocal("sh_activity_happyday_multi")--.."("..getlocal("activity_happyday_big_reward_num",{v[5]})..")"
                            else
                                desc=getlocal("activity_happyday_multi")--.."("..getlocal("activity_happyday_big_reward_num",{v[5]})..")"
                                if version> 1 then
                                    desc=getlocal("activity_happyday_multi_v"..version)
                                end
                            end
                        end
                        reward={}
                        if v[4] then
                            table.insert(reward,FormatItem(v[4][1])[1])
                        end
                        for m,n in pairs(v[2]) do
                            if n.se then
                                n.se2=n.se
                                n.se=nil
                            end
                            table.insert(reward,FormatItem(n)[1])
                        end
                        local colorTb={nil,G_ColorYellowPro,nil}
                        table.insert(record,{award=reward,time=v[1],desc=desc,colorTb=colorTb})
                    end
                end
                local function sortFunc(a,b)
                    if a and b and a.time and b.time then
                        return tonumber(a.time)>tonumber(b.time)
                    end
                end
                table.sort(record,sortFunc)
                local recordCount=SizeOfTable(record)
                if recordCount==0 then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                    do return end
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:happyday_getReportLog(getReportLogCallback)
    end
    local logSp=LuaCCSprite:createWithSpriteFrameName(logName,clickLogHandler)
    logSp:setTouchPriority(-(self.layerNum-1)*20-2)
    logSp:setAnchorPoint(ccp(0.5,0))
    logSp:setPosition(width1,G_VisibleSizeHeight-height1-5-yPosOffset*(1/4))
    self.bgLayer:addChild(logSp)
    
    local logLb=GetTTFLabel(getlocal("activity_happyday_log"),20)
    logLb:setAnchorPoint(ccp(0.5,1))
    -- logLb:setColor(G_ColorYellowPro)
    self.bgLayer:addChild(logLb)
    logLb:setPosition(ccp(width1,G_VisibleSizeHeight-height1+5-yPosOffset*(1/4)))

    if version>1 then
        awardLb:setVisible(false)
        logLb:setVisible(false)
    end

    local oneGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    oneGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(oneGemsSp)
    oneGemsSp:setPosition(ccp(165,G_VisibleSizeHeight-height3-yPosOffset))
    
    local oneCostLb=GetTTFLabel(tostring(acVo.cost1),22)
    oneCostLb:setAnchorPoint(ccp(0,0.5))
    oneCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(oneCostLb)
    oneCostLb:setPosition(ccp(165,G_VisibleSizeHeight-height3-yPosOffset))
    self.oneCostLb=oneCostLb

    local function oneCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function happydayLottery()
            local free = 0
            if(acHappydayVoApi:isFree()==true)then
                free = 1
            end
            local function happydayLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"happydayLotteryCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.happyday)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.happyday.hReward then
                        local rd=FormatItem(sData.data.happyday.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.happyday.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end
                    
                    acHappydayVoApi:daDian(1)
                    if(free==0)then
                        playerVoApi:setGems(playerVoApi:getGems()-acVo.cost1)
                    end
                    self:startSlot(sData.data.happyday.bignum,sData.data.happyday.post)
                end
            end
            socketHelper:happyday_lottery(free,1,happydayLotteryCallback)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            happydayLottery()
        end

        if playerVo.gems<tonumber(acVo.cost1) and acHappydayVoApi:isFree()==false then
            local num=tonumber(acVo.cost1)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost1),playerVo.gems,num}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end  
    local oneCostBtnStr = "activity_happyday_one"
    if version>1 then
        oneCostBtnStr = "activity_happyday_one_v"..version
    end
    local oneCostBtn=GetButtonItem(btnName1Up,btnName1Down,btnName1Down,oneCost,6,getlocal(oneCostBtnStr),22,7)
    oneCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.oneCostBtn=oneCostBtn
    local oneCostMenu=CCMenu:createWithItem(oneCostBtn)
    oneCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    oneCostMenu:setPosition(ccp(170,G_VisibleSizeHeight-height2-yPosOffset))
    self.bgLayer:addChild(oneCostMenu)

    local tenGemsSp=CCSprite:createWithSpriteFrameName("IconGold.png")
    tenGemsSp:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(tenGemsSp)
    tenGemsSp:setPosition(ccp(470,G_VisibleSizeHeight-height3-yPosOffset))
    
    local tenCostLb=GetTTFLabel(tostring(acVo.cost2),22)
    tenCostLb:setAnchorPoint(ccp(0,0.5))
    tenCostLb:setColor(ccc3(255,255,255))
    self.bgLayer:addChild(tenCostLb)
    tenCostLb:setPosition(ccp(470,G_VisibleSizeHeight-height3-yPosOffset))
    self.tenCostLb=tenCostLb

    local function multiCost()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        local function happydayLottery()
            local function happydayLotteryCallback(fn,data)
                local ret,sData=base:checkServerData(data)
                print_r(sData,"happydayLotteryCallback")
                if ret==true then
                    acVo:updateSpecialData(sData.data.happyday)
                    self.award={}
                    if base.harmonyversion==1 and sData.data.happyday.hReward then
                        local rd=FormatItem(sData.data.happyday.hReward[1])[1]
                        table.insert(self.award,rd)
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    end
                    for k,v in pairs(sData.data.happyday.reward) do
                        local obj=FormatItem(v)[1]
                        table.insert(self.award,obj)
                        G_addPlayerAward(obj.type, obj.key, obj.id,tonumber(obj.num),nil,true)
                    end

                    acHappydayVoApi:daDian(2)
                    playerVoApi:setGems(playerVoApi:getGems()-acVo.cost2)
                    self:startSlot(sData.data.happyday.bignum/5,sData.data.happyday.post)
                end
            end
            local free = 0
            if(acHappydayVoApi:isFree()==true)then
                free = 1
            end
            socketHelper:happyday_lottery(free,5,happydayLotteryCallback)
        end

        local function buyGems()
            if G_checkClickEnable()==false then
                do
                    return
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end

        local function touchBuy()
            happydayLottery()
        end

        local acVo=acHappydayVoApi:getAcVo()
        if acHappydayVoApi:isFree()==true then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_Gqlh_has_free"),30)
            do return end
        end

        if playerVo.gems<tonumber(acVo.cost2) then
            local num=tonumber(acVo.cost2)-playerVo.gems
            local smallD=smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGems,getlocal("dialog_title_prompt"),getlocal("gemNotEnough",{tonumber(acVo.cost2),playerVo.gems,num}),nil,self.layerNum+1)
        else
            touchBuy()
        end
    end
    local multiCostBtnStr = "activity_happyday_multi"
    if version>1 then
        multiCostBtnStr = "activity_happyday_multi_v"..version
    end
    local multiCostBtn=GetButtonItem(btnName2Up,btnName2Down,btnName2Up,multiCost,8,getlocal(multiCostBtnStr),22,9)
    multiCostBtn:setAnchorPoint(ccp(0.5,0.5))
    self.multiCostBtn=multiCostBtn
    local multiCostMenu=CCMenu:createWithItem(multiCostBtn)
    multiCostMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    multiCostMenu:setPosition(ccp(480,G_VisibleSizeHeight-height2-yPosOffset))
    self.bgLayer:addChild(multiCostMenu)

    local slotFrameLeft=CCSprite:createWithSpriteFrameName(slotFrameName)
    slotFrameLeft:setAnchorPoint(ccp(1,0.5))
    self.bgLayer:addChild(slotFrameLeft,12)
    slotFrameLeft:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-height4-yPosOffset*(2/4)))

    local slotFrameRight=CCSprite:createWithSpriteFrameName(slotFrameName)
    slotFrameRight:setAnchorPoint(ccp(0,0.5))
    self.bgLayer:addChild(slotFrameRight,12)
    slotFrameRight:setFlipX(true)
    slotFrameRight:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-height4-yPosOffset*(2/4)))

    local slotBgStr  = "acHappyday_migBg.png"

    if version>1 then
        slotBgStr = "acHappyday_migBg_v2.jpg"
    else
        
    end
    local slotBg=CCSprite:createWithSpriteFrameName(slotBgStr)
    slotBg:setAnchorPoint(ccp(0.5,0.5))
    slotBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-height4-yPosOffset*(2/4)))
    self.bgLayer:addChild(slotBg)
    slotBg:setTag(88)
    

    self.boxHeight = 110
    self.boxWidth = 120 -- 每个轮盘单位宽度
    if version>1 then
        self.boxHeight = 135
        self.boxWidth = 135 -- 每个轮盘单位宽度
    end
    

    local posX = {320-self.boxWidth,320,320+self.boxWidth}
    for i=1,3 do
        local slotLine
        if version>1 then
            slotLine = LuaCCScale9Sprite:createWithSpriteFrameName(slotLineName,CCRect(11,15,1,1),function()end)
            slotLine:setContentSize(CCSizeMake(slotLine:getContentSize().width,280))
        else
            slotLine=CCSprite:createWithSpriteFrameName(slotLineName)
            slotLine:setScaleX(0.6)
            slotLine:setScaleY(self.boxHeight*2/slotLine:getContentSize().height)
        end
        slotLine:setAnchorPoint(ccp(0.5,1))
        -- self.bgLayer:addChild(slotLine)
        slotLine:setPosition(ccp(posX[i],G_VisibleSizeHeight-height4-yPosOffset*(2/4)+self.boxHeight)) 
        self.slotLine[i] = slotLine
    end
    self:initSlotMachine(G_VisibleSizeHeight-height4+self.boxHeight-yPosOffset*(2/4))
    self:updateUI()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acHappydayVoApi.name)
        local reward = FormatItem(rewardData)[1]

        -- local shenHeBg=CCSprite:createWithSpriteFrameName("acGqlh_descBg.png")
        -- shenHeBg:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(shenHeBg)
        -- shenHeBg:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-930-yPosOffset))
        -- shenHeBg:setScaleX(300/shenHeBg:getContentSize().width)
        -- shenHeBg:setScaleY(30/shenHeBg:getContentSize().height)
        local shenHeLbStr = "sh_activity_happyday_shenHeDesc"
        if version>1 then
            shenHeLbStr = "sh_activity_happyday_shenHeDesc_v"..version
        end
        local shenHeLb=GetTTFLabel(getlocal(shenHeLbStr,{reward.name}),20)
        shenHeLb:setAnchorPoint(ccp(0.5,0.5))
        self.bgLayer:addChild(shenHeLb)
        shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-944-yPosOffset+13))
        -- shenHeLb:setColor(ccc3(112,148,163))

        -- local btnOne = tolua.cast(self.bgLayer:getChildByTag(6),"CCMenuItemSprite")
        local btnLbOne = tolua.cast(self.oneCostBtn:getChildByTag(7),"CCLabelTTF")
        btnLbOne:setString(getlocal("sh_activity_happyday_one"))

        -- local btnMulti = tolua.cast(self.bgLayer:getChildByTag(8),"CCMenuItemSprite")
        local btnLbMulti = tolua.cast(self.multiCostBtn:getChildByTag(9),"CCLabelTTF")
        btnLbMulti:setString(getlocal("sh_activity_happyday_multi"))

        if version>1 then
            shenHeLb:setPosition(ccp(G_VisibleSizeWidth/2,G_VisibleSizeHeight-944-yPosOffset+11))
            oneGemsSp:setPositionY(oneGemsSp:getPositionY()+20)
            oneCostLb:setPositionY(oneCostLb:getPositionY()+20)
            tenGemsSp:setPositionY(tenGemsSp:getPositionY()+20)
            tenCostLb:setPositionY(tenCostLb:getPositionY()+20)
            oneCostMenu:setPositionY(oneCostMenu:getPositionY()+25)
            multiCostBtn:setPositionY(multiCostBtn:getPositionY()+25)
        else
            oneGemsSp:setPositionY(oneGemsSp:getPositionY()+8)
            oneCostLb:setPositionY(oneCostLb:getPositionY()+8)
            tenGemsSp:setPositionY(tenGemsSp:getPositionY()+8)
            tenCostLb:setPositionY(tenCostLb:getPositionY()+8)
            oneCostMenu:setPositionY(oneCostMenu:getPositionY()+13)
            multiCostBtn:setPositionY(multiCostBtn:getPositionY()+13)
        end
    end
    self.isInit = true
end


function acHappydayTab1:slotCallback()
    self.multiCostBtn:setEnabled(true)
    self.oneCostBtn:setEnabled(true)
    self.closeBtnItem:setEnabled(true)
    G_showRewardTip(self.award,true,_,_,_,self.bgLayer)
    self:updateUI()
    self.award={}
    local version = acHappydayVoApi:getVersion()

    -- 寻找大奖列
    for i=1,3 do
        if(self.curSlot[1][self.boxNum-4+i] == self.curSlot[2][self.boxNum-4+i] and self.curSlot[2][self.boxNum-4+i] == self.curSlot[3][self.boxNum-4+i])then
            self.slotLine[i]:stopAllActions()
            self.slotLine[i]:setScale(1)
            self.slotLine[i]:setVisible(true)
            local scaleX = 0.7
            if version > 1 then
                scaleX = 1
            end
            local scaleTo = CCScaleTo:create(0.5,scaleX,self.boxHeight*2/self.slotLine[i]:getContentSize().height)
            self.slotLine[i]:runAction(scaleTo)
        end
    end
end

function acHappydayTab1:initSlotMachine(posY)
    local version = acHappydayVoApi:getVersion()
    self.boxNum = 10-- 每个轮盘单位数量
    local slotSize = CCSizeMake(self.boxWidth*self.boxNum,self.boxHeight)
    self.maxSpeed = 20 -- 最大移动速度
    self.minSpeed = 1 -- 最小移动速度
    self.slotMachineNum = 3 --轮盘机数量
    self.curSpeed = {0,0,0} -- 当前速度
    self.curLeft = {0,0,0} -- 当前剩余移动距离
    self.speedDownFlag = 230 --剩余距离达到此值则开始减速

    local bgStr= "acHappyday_migBg.png"
    if version >1 then
        bgStr = "acHappyday_migBg_v2.jpg"
    end  

    local sight=CCSprite:createWithSpriteFrameName(bgStr)
    sight:setAnchorPoint(ccp(0.5,0.5))
    sight:setPosition(ccp(G_VisibleSizeWidth/2,posY-self.boxHeight))
    self.bgLayer:addChild(sight,12)
    sight:setOpacity(0)

    -- -- 裁切节点
    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0.5,0.5))
    clipper:setInverted(false)
    clipper:setStencil(sight) --遮罩
    clipper:setPosition(ccp(0,0))
    self.bgLayer:addChild(clipper,11)
    clipper:setTag(89)


    for i=1,3 do
        clipper:addChild(self.slotLine[i],2)
    end

    for i=1,self.slotMachineNum do
        -- local sight=CCSprite:createWithSpriteFrameName("acHappyday_mask.png")
        -- sight:setAnchorPoint(ccp(0.5,0.5))
        -- self.bgLayer:addChild(sight,12)
        -- sight:setPosition(ccp(G_VisibleSizeWidth/2,posY-(i-1)*slotSize.height))
        -- sight:setOpacity(0)
        -- -- 裁切节点
        -- local clipper=CCClippingNode:create()
        -- clipper:setAnchorPoint(ccp(0.5,0.5))
        -- clipper:setInverted(false)
        -- -- local stencilLeft=CCDrawNode:getAPolygon(CCSizeMake(panelLineBg1:getContentSize().width-16,panelLineBg1:getContentSize().height-16), 1 , 1)
        -- clipper:setStencil(sight) --遮罩
        -- clipper:setPosition(ccp(0,0))
        -- self.bgLayer:addChild(clipper,11)
        -- clipper:addChild(self.slotLine[i],2)
        

        local slotBg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
        slotBg:setContentSize(slotSize)
        slotBg:setAnchorPoint(ccp(0.5,0.5))
        slotBg:setPosition(ccp(G_VisibleSizeWidth/2,posY-(i-1)*slotSize.height))
        -- self.bgLayer:addChild(slotBg)
        clipper:addChild(slotBg,3)
        self.slotBg[i]=slotBg

        if version >1 then
            local slotBg2=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
            slotBg2:setContentSize(slotSize)
            slotBg2:setAnchorPoint(ccp(0.5,0.5))
            slotBg2:setPosition(ccp(G_VisibleSizeWidth/2,posY-(i-1)*slotSize.height))
            -- self.bgLayer:addChild(slotBg2)
            clipper:addChild(slotBg2,1)
            self.slotBg2[i]=slotBg2
        end
        

        self.curIdx[i] = 3 -- 记录当前位置,为下次转盘补偿坐标
    end

    self:initSlotData() --初始化盘面数据
    self:initSlotUI() --初始化盘面界面

    -- if version>1 then
    --     for i=1,self.slotMachineNum do
    --         for j=1,self.boxNum do
    --             local pos = self.boxs[i][j]:getParent():convertToWorldSpace(ccp(self.boxs[i][j]:getPositionX(), self.boxs[i][j]:getPositionY()))
    --             local boxStr = "acHappyday_boxBg_"..self.curSlot[i][j].."_v"..version..".png"
    --             local boxBg=CCSprite:createWithSpriteFrameName(boxStr)
    --             boxBg:setAnchorPoint(ccp(0.5,0.5))
    --             -- boxBg:setScale(boxScale)
    --             clipper:addChild(boxBg,1)
    --             boxBg:setPosition(pos)
    --             self.boxBg[i][j]=boxBg
    --         end
    --     end
    -- end
    
end

function acHappydayTab1:fastTick()
    local needEnableBtn = true
    local version = acHappydayVoApi:getVersion()
    for i=1,self.slotMachineNum do
        if(self.slotBg[i] and self.curLeft[i]>0)then
            -- print(self.curLeft[i],self.curSpeed[i])
            local boxs = self.boxs[i] -- 轮盘单位集合
            local boxBg = self.boxBg[i]
            for j=1,self.boxNum do
                if(i==2)then
                    boxs[j]:setPositionX(boxs[j]:getPositionX()+self.curSpeed[i] )
                    if version>1 and boxBg then
                        boxBg[j]:setPositionX(boxBg[j]:getPositionX()+self.curSpeed[i] )
                    end
                else
                    boxs[j]:setPositionX(boxs[j]:getPositionX()-self.curSpeed[i] )
                    if version>1 and boxBg then
                        boxBg[j]:setPositionX(boxBg[j]:getPositionX()-self.curSpeed[i] )
                    end
                end
            end

            -- 专门开一个循环处理位置变化,写在一个循环里会距离不均
            for j=1,self.boxNum do
                if(i==2)then
                    if(boxs[j]:getPositionX()>self.boxWidth*self.boxNum)then
                        local posIdx = j+1
                        if(posIdx>self.boxNum)then
                            posIdx = 1
                        end
                        boxs[j]:setPositionX(boxs[posIdx]:getPositionX()-self.boxWidth)
                        if version>1 and boxBg then
                            boxBg[j]:setPositionX(boxBg[posIdx]:getPositionX()-self.boxWidth )
                        end
                    end
                else
                    if(boxs[j]:getPositionX()<self.boxWidth/2)then
                        local posIdx = j-1
                        if(posIdx<1)then
                            posIdx = self.boxNum
                        end
                        boxs[j]:setPositionX(boxs[posIdx]:getPositionX()+self.boxWidth)
                        if version>1 and boxBg then
                            boxBg[j]:setPositionX(boxBg[posIdx]:getPositionX()+self.boxWidth)
                        end
                    end
                end
            end

            -- 剩余距离
            self.curLeft[i] = self.curLeft[i] - self.curSpeed[i] 
            -- 减速
            if(self.curLeft[i] < self.speedDownFlag)then
                self.curSpeed[i] = self.curSpeed[i]-1
            end
            if(self.curSpeed[i]<self.minSpeed)then
                self.curSpeed[i]=self.minSpeed
            end

            needEnableBtn = false
        end
    end

    if self.isInit == true and needEnableBtn==true and ((self.multiCostBtn and self.multiCostBtn:isEnabled()==false) or (self.oneCostBtn and self.oneCostBtn:isEnabled()==false))then
        self:slotCallback()
    end
end

-- 返回目标idx
function acHappydayTab1:initSlotData(bignum,post)
    -- 备份上次的盘面
    local lastSlot = G_clone(self.curSlot)
    self.curSlot = {{},{},{}}

    local version = acHappydayVoApi:getVersion(  )
    local rewardSign = {"A","B","C","D","E"}
    if version>1 then
        rewardSign = {1,2,3,4,5}
    end
    -- 初始盘面
    for i=1,self.slotMachineNum do
        for j=1,self.boxNum do
            local idx = j
            if(idx%#rewardSign==0)then
                idx = #rewardSign
            else
                idx = idx%#rewardSign
            end
            self.curSlot[i][j]=rewardSign[idx]
        end
    end
    if(bignum==nil)then -- 初始状态
        return 3
    end

    -- 打乱盘面
    for i=2,self.slotMachineNum do
        local idxOffset = math.random(#rewardSign-1)
        for j=1,self.boxNum do
            local idx = j+idxOffset
            if(idx%#rewardSign==0)then
                idx = #rewardSign
            else
                idx = idx%#rewardSign
            end
            self.curSlot[i][j]=rewardSign[idx]
        end
    end

    if(next(lastSlot[1])~=nil)then
        -- 开始新一轮之前,先将上次的盘面的获奖部分拷贝到新盘面的起始部分,获奖部分在盘面的后半部分(从后往前数5个)
        local showNum = 5 -- 显示部分为5列
        for i=1,self.slotMachineNum do
            for j=1,showNum do
                self.curSlot[i][j]=lastSlot[i][self.boxNum-showNum+j]
            end
        end
    end

    if(bignum==0)then -- 未获奖
        -- local idx = math.random(self.boxNum)
        -- return idx
        return self.boxNum-2
    end
    local rewardIdx1 = post[1]--math.random(#rewardSign)
    -- 第1个大奖盘面(获奖部分为最后5列)
    for i=1,self.slotMachineNum do
        self.curSlot[i][self.boxNum-2]=rewardSign[rewardIdx1]
    end
    -- table.remove(rewardSign,rewardIdx1)
    if(bignum==1)then -- 获得1个大奖
        return self.boxNum-2
    end

    local random = math.random(2)
    local rewardIdx2 = post[2]--math.random(#rewardSign)
    -- 第2个大奖盘面
    if(random==1)then
        for i=1,self.slotMachineNum do
            self.curSlot[i][self.boxNum-1]=rewardSign[rewardIdx2]
        end
    else
        for i=1,self.slotMachineNum do
            self.curSlot[i][self.boxNum-3]=rewardSign[rewardIdx2]
        end
    end
    -- table.remove(rewardSign,rewardIdx2)
    if(bignum==2)then -- 获得2个大奖
        return self.boxNum-2
    end

    local rewardIdx3 = post[3]--math.random(#rewardSign)
    -- 第3个大奖盘面
    if(random==2)then
        for i=1,self.slotMachineNum do
            self.curSlot[i][self.boxNum-1]=rewardSign[rewardIdx3]
        end
    else
        for i=1,self.slotMachineNum do
            self.curSlot[i][self.boxNum-3]=rewardSign[rewardIdx3]
        end
    end
    -- table.remove(rewardSign,rewardIdx3)
    if(bignum==3)then -- 获得2个大奖
        return self.boxNum-2
    end
end

function acHappydayTab1:initSlotUI()
    local version = acHappydayVoApi:getVersion(  )
    local slotSize = CCSizeMake(self.boxWidth*self.boxNum,self.boxHeight)
    local startPosX,startPosY = slotSize.width/2,slotSize.height/2
    -- local clipper= tolua.cast(self.bgLayer:getChildByTag(89),"CCClippingNode")
    for i=1,self.slotMachineNum do
        local slotBg = self.slotBg[i]
        slotBg:removeAllChildrenWithCleanup(true)
        local slotBg2
        if version>1 then
            slotBg2 = self.slotBg2[i]
            slotBg2:removeAllChildrenWithCleanup(true)
        end
        for j=1,self.boxNum do
            local boxStr = "acHappyday_"..self.curSlot[i][j]..".png"
            local boxScale = 1
            if version>1 then
                boxScale = 0.6
                if self.curSlot[i][j] == 5 then
                    boxStr = "acHappyday_plane_icon_p"..self.curSlot[i][j]..".png"
                else
                    boxStr = "plane_icon_p"..self.curSlot[i][j]..".png"
                end
            end
            local box=CCSprite:createWithSpriteFrameName(boxStr)
            box:setAnchorPoint(ccp(0.5,0.5))
            box:setScale(boxScale)
            slotBg:addChild(box,3)
            box:setPosition(ccp(startPosX-(self.curIdx[i]-1)*self.boxWidth+self.boxWidth*(j-1),startPosY))
            self.boxs[i][j]=box


            -- if self.boxBg[i][j] then
            --     self.boxBg[i][j]:setPosition(box:getParent():convertToWorldSpace(ccp(box:getPositionX(), box:getPositionY())))
            -- end

            if version>1 and slotBg2 then
                local pos = box:getParent():convertToWorldSpace(ccp(box:getPositionX(), box:getPositionY()))
                local boxStr = "acHappyday_boxBg_"..self.curSlot[i][j].."_v"..version..".png"
                local boxBg=CCSprite:createWithSpriteFrameName(boxStr)
                boxBg:setAnchorPoint(ccp(0.5,0.5))
                -- boxBg:setScale(boxScale)
                slotBg2:addChild(boxBg,3)
                boxBg:setPosition(ccp(startPosX-(self.curIdx[i]-1)*self.boxWidth+self.boxWidth*(j-1),startPosY))
                self.boxBg[i][j]=boxBg
            end

            -- local lb=GetTTFLabel(self.curSlot[i][j],70)
            -- lb:setAnchorPoint(ccp(0.5,0.5))
            -- box:addChild(lb)
            -- lb:setPosition(getCenterPoint(box))

            -- local lb=GetTTFLabel(j,30)
            -- lb:setAnchorPoint(ccp(0,1))
            -- box:addChild(lb)
            -- lb:setPosition(getCenterPoint(box))
        end
    end
end

function acHappydayTab1:startSlot(bigRewardNum,post)
    for i=1,3 do
        self.slotLine[i]:setVisible(false)
    end
    local g = self:initSlotData(bigRewardNum,post)
    self:initSlotUI()
    local goal = {g,g,g}
    for i=1,self.slotMachineNum do
        if(self.curLeft[i]<=0)then
            -- print("goal",goal[i],"curIdx",self.curIdx[i])
            -- 空转距离+初始位置(向左则为1,向右则为最大值)到目标位置距离-已经到达某位置的补偿距离
            if(i==2)then
                self.curLeft[i] = self.boxNum*self.boxWidth*(i+1)+self.boxWidth*(self.boxNum-goal[i])-self.boxWidth*(self.boxNum-self.curIdx[i])
            else
                self.curLeft[i] = self.boxNum*self.boxWidth*(i+1)+self.boxWidth*(goal[i]-1)-self.boxWidth*(self.curIdx[i]-1) 
            end
            self.curSpeed[i] = self.maxSpeed
            self.curIdx[i] = goal[i]
        end
    end

    self.multiCostBtn:setEnabled(false)
    self.oneCostBtn:setEnabled(false)
    self.closeBtnItem:setEnabled(false)
end

function acHappydayTab1:updateUI()
    local acVo=acHappydayVoApi:getAcVo()

    if(acHappydayVoApi:isFree()==true)then
        self.oneCostLb:setString(getlocal("daily_lotto_tip_2"))
    else
        self.oneCostLb:setString(tostring(acVo.cost1))
    end
end

function acHappydayTab1:dispose()
    if self.bgLayer then
        self.bgLayer:stopAllActions()
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
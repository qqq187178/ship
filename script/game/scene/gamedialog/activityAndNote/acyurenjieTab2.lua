acyurenjieTab2=commonDialog:new()

function acyurenjieTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acyurenjieTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    local vo=acyurenjieVoApi:getAcVo()
    self.cfg=foolday2018Cfg["cfg"..vo.cfg]

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),function()end)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-9)
    local rect=CCSizeMake(640,G_VisibleSizeHeight-160)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(200)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    local endLab = GetTTFLabel(getlocal("activity_banzhangshilian_time_end"),G_getLS(30,22))
    endLab:setAnchorPoint(ccp(0.5,0.5))
    endLab:setPosition(ccp(touchDialogBg:getContentSize().width*0.5,touchDialogBg:getContentSize().height*0.5))
    touchDialogBg:addChild(endLab)

    self:initTableView()
    self:updateUI()
    return self.bgLayer
end

function acyurenjieTab2:initTableView()
    local midH=0
    local midH2=0
    if G_isIphone5()==true or G_isIphoneX() == true then
        midH=30
        midH2=20
    end

    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acBeerDay_bkg2.png",CCRect(50, 25, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0.5,1))
    backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, 415+midH*3.5))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-170))
    self.bgLayer:addChild(backSprie,2)
    self.backSprie=backSprie

    local vo=acyurenjieVoApi:getAcVo()
    local taskCfg=self.cfg.allianceTask[vo.atask.id]
    local maxNum=taskCfg.num
    local taskCurNum=vo.atask.num
    local bkgW=backSprie:getContentSize().width
    local bkgH=backSprie:getContentSize().height

    local groupSelf = CCSprite:createWithSpriteFrameName("TeamHeaderBg.png")
    groupSelf:setPosition(ccp(bkgW*0.5, bkgH-10))
    groupSelf:setAnchorPoint(ccp(0.5,1))
    backSprie:addChild(groupSelf)

    local titlelb = GetTTFLabel(getlocal("allianceDomain_task_alliance"),30)
    titlelb:setAnchorPoint(ccp(0.5,1))
    titlelb:setColor(G_ColorYellowPro)
    titlelb:setPosition(ccp(bkgW*0.5, bkgH-20))
    backSprie:addChild(titlelb,3)

    local taskTitleLb,taskTLb = G_LabelTableView(CCSizeMake(bkgW-20,60),getlocal("activity_chunjiepansheng_"..taskCfg.type.."_title",{taskCurNum,maxNum}),25,kCCTextAlignmentCenter)
    taskTitleLb:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    taskTitleLb:setMaxDisToBottomOrTop(70)
    taskTitleLb:setPosition(ccp(10, titlelb:getPositionY()-100))
    backSprie:addChild(taskTitleLb,3)
    self.taskTitleLb=taskTLb

    local percentStr=taskCurNum.."/"..maxNum
    local per=(taskCurNum/maxNum)*100
    AddProgramTimer(backSprie,ccp(bkgW*0.5,taskTitleLb:getPositionY()-30-midH2),11,12,percentStr,"player_barBgGreen.png","player_barGreen.png",13,1,1)
    self.timerSpriteLv=tolua.cast(backSprie:getChildByTag(11),"CCProgressTimer")
    self.progressLb=tolua.cast(self.timerSpriteLv:getChildByTag(12),"CCLabelTTF")
    local loadingBarBg = tolua.cast(backSprie:getChildByTag(13),"CCSprite")

    self.timerSpriteLv:setScaleX(1.6)
    self.progressLb:setScaleX(0.6)
    loadingBarBg:setScaleX(1.6)
    self.timerSpriteLv:setScaleY(1.3)
    self.progressLb:setScaleY(0.8)
    loadingBarBg:setScaleY(1.3)

    self:updateRewardShow()

    local function taskFun(tag,object)
        local taskCfg=self.cfg.allianceTask[vo.atask.id]
        G_goToDialog(taskCfg.type,self.layerNum+1,true)
    end
    local taskBtn=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",taskFun,nil,getlocal("ac_lighttower_tab1_btn2"),25,0)
    taskBtn:setAnchorPoint(ccp(0.5,0))
    taskBtn:setScale(0.8)
    local payMenu=CCMenu:createWithItem(taskBtn)
    payMenu:setTouchPriority(-(self.layerNum-1)*20-2)
    payMenu:setPosition(ccp(bkgW*0.5, 10+midH2))
    backSprie:addChild(payMenu)
    self.taskBtn=taskBtn

    local function taskFun2(tag,object)
        local taskCfg=self.cfg.allianceTask[vo.atask.id]
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local acData=sData.data.foolday2018
                if acData then
                    acyurenjieVoApi:updata(acData)
                    FormatItem2(taskCfg.reward,true,true)
                end
                self:updateUI()
            end
        end
        socketHelper:foolday2018_aTaskReward(taskCfg.type,getRawardCallback)
    end
    local taskBtn2=GetButtonItem("BtnRecharge.png","BtnRecharge_Down.png","BtnRecharge_Down.png",taskFun2,nil,getlocal("ac_anniversary2_btn_get"),25,0)
    taskBtn2:setAnchorPoint(ccp(0.5,0))
    taskBtn2:setScale(0.8)
    local payMenu2=CCMenu:createWithItem(taskBtn2)
    payMenu2:setTouchPriority(-(self.layerNum-1)*20-2)
    payMenu2:setPosition(ccp(bkgW*0.5, 10+midH2))
    backSprie:addChild(payMenu2)
    self.taskBtn2=taskBtn2

    local taskTipsLb = GetTTFLabel("",22)
    taskTipsLb:setAnchorPoint(ccp(0.5,0))
    taskTipsLb:setPosition(ccp(bkgW*0.5, 10+midH2+65))
    backSprie:addChild(taskTipsLb)
    taskTipsLb:setColor(G_ColorRed)
    self.taskTipsLb=taskTipsLb

    local line2 = CCSprite:createWithSpriteFrameName("acBeerDay_line.png")
    line2:setAnchorPoint(ccp(0.5,0))
    line2:setScaleX(0.75)
    line2:setPosition(ccp(backSprie:getContentSize().width*0.5,100+midH2*2))
    backSprie:addChild(line2)

    local bkgH=160+midH
    local descH=100+midH
    local bkg3 =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 1, 1),function()end)
    bkg3:setAnchorPoint(ccp(0.5,0))
    bkg3:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, bkgH))
    bkg3:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    self.bgLayer:addChild(bkg3)

    local titlelb1 = GetTTFLabelWrap(getlocal("ac_yurenjie_lab1"),25,CCSizeMake(bkg3:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    titlelb1:setAnchorPoint(ccp(0,1))
    titlelb1:setPosition(ccp(20, bkgH-15))
    bkg3:addChild(titlelb1)

    local iconW=80
    local beer1=FormatItem(self.cfg.recharge1,true,true)
    for k1,v1 in pairs(beer1) do
        local icon_beer1,iconScale1=G_getItemIcon(v1,iconW,true,self.layerNum)
        icon_beer1:setTouchPriority(-(self.layerNum-1)*20-2)
        icon_beer1:setAnchorPoint(ccp(0,0))
        icon_beer1:setPosition(20+iconW*(k1-1),15)
        bkg3:addChild(icon_beer1)

        local numLb=GetTTFLabel("x"..v1.num,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon_beer1:getContentSize().width-5,0)
        numLb:setScale(1/iconScale1)
        icon_beer1:addChild(numLb)
    end

    local function buyFun(tag,object)
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local acData=sData.data.foolday2018
                if acData then
                    acyurenjieVoApi:updata(acData)
                    playerVoApi:setGems(playerVoApi:getGems()-self.cfg.cost)
                    FormatItem2(self.cfg.recharge1,true,true)
                end
                self:daDian(2)
                self:updateUI()
            end
        end
        local function callFun()
            socketHelper:foolday2018_buy(getRawardCallback)
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),callFun,getlocal("dialog_title_prompt"),getlocal("ac_lighttower_tab2_buy_tip",{self.cfg.cost}),nil,self.layerNum+1)
    end
    local btn1=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",buyFun,nil,getlocal("buy"),25,0)
    btn1:setAnchorPoint(ccp(1,0))
    btn1:setScale(0.8)
    local Menu1=CCMenu:createWithItem(btn1)
    Menu1:setTouchPriority(-(self.layerNum-1)*20-2)
    Menu1:setPosition(ccp(bkgW-10, 35))
    bkg3:addChild(Menu1)
    self.buyBtn=btn1

    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btn1:getContentSize().width/2+10,btn1:getContentSize().height+20)
    btn1:addChild(goldIcon1)

    local costLb1 = GetTTFLabel(self.cfg.cost, 30)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btn1:getContentSize().width/2,btn1:getContentSize().height+20))
    btn1:addChild(costLb1)
    self.costLb1=costLb1

    local bkg4 =LuaCCScale9Sprite:createWithSpriteFrameName("panelItemBg.png",CCRect(20, 20, 1, 1),function()end)
    bkg4:setAnchorPoint(ccp(0.5,0))
    bkg4:setContentSize(CCSizeMake(G_VisibleSizeWidth-60, bkgH))
    bkg4:setPosition(ccp(G_VisibleSizeWidth*0.5,35+bkgH+10))
    self.bgLayer:addChild(bkg4)

    local titlelb2 = GetTTFLabelWrap("",25,CCSizeMake(bkg4:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentBottom)
    titlelb2:setAnchorPoint(ccp(0,1))
    titlelb2:setPosition(ccp(20, bkgH-15))
    bkg4:addChild(titlelb2)
    self.payLb=titlelb2

    local beer2=FormatItem(self.cfg.recharge2,true,true)
    for k2,v2 in pairs(beer2) do
        local icon_beer2,iconScale2=G_getItemIcon(v2,iconW,true,self.layerNum)
        icon_beer2:setAnchorPoint(ccp(0,0))
        icon_beer2:setTouchPriority(-(self.layerNum-1)*20-2)
        icon_beer2:setPosition(20+iconW*(k2-1),15)
        bkg4:addChild(icon_beer2)

        local numLb=GetTTFLabel("x"..v2.num,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon_beer2:getContentSize().width-5,0)
        numLb:setScale(1/iconScale2)
        icon_beer2:addChild(numLb)
    end

    local function payFun(tag,object)
        vipVoApi:showRechargeDialog(self.layerNum+1)
    end
    local btn2=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",payFun,nil,getlocal("recharge"),25,0)
    btn2:setAnchorPoint(ccp(1,0))
    btn2:setScale(0.8)
    local Menu2=CCMenu:createWithItem(btn2)
    Menu2:setTouchPriority(-(self.layerNum-1)*20-2)
    Menu2:setPosition(ccp(bkgW-10, 35))
    bkg4:addChild(Menu2)
    self.payBtn=btn2

    local function payFun2(tag,object)
        local maxPayNum=self.cfg.rechargeNum
        local curPayNum=vo.gem-maxPayNum*vo.tn
        local canDrawNum=math.floor(curPayNum/maxPayNum)

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                local acData=sData.data.foolday2018
                if acData then
                    acyurenjieVoApi:updata(acData)
                    -- print("fffccccc...",canDrawNum)
                    FormatItem2(self.cfg.recharge2,true,true,canDrawNum)
                end
                self:updateUI()
                self:daDian(1)
            end
        end

        socketHelper:foolday2018_rechargeReward(canDrawNum,getRawardCallback)
    end
    local btn3=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",payFun2,nil,getlocal("ac_anniversary2_btn_get"),25,0)
    btn3:setAnchorPoint(ccp(1,0))
    btn3:setScale(0.8)
    local Menu3=CCMenu:createWithItem(btn3)
    Menu3:setTouchPriority(-(self.layerNum-1)*20-2)
    Menu3:setPosition(ccp(bkgW-10, 35))
    bkg4:addChild(Menu3)
    self.payBtn2=btn3

    local payDrawLb=GetTTFLabel("",22)
    payDrawLb:setAnchorPoint(ccp(0.5,0))
    payDrawLb:setPosition(bkgW-70, 100)
    bkg4:addChild(payDrawLb)
    self.payDrawLb=payDrawLb
end

function acyurenjieTab2:updateRewardShow()
    local vo=acyurenjieVoApi:getAcVo()
    if self.iconTb then
        for m,n in pairs(self.iconTb) do
            if n then
                n:removeFromParentAndCleanup(true)
                n=nil
                print("remove.......",m)
            end
        end
    end
    self.iconTb={}
    local midH2=-50
    if G_isIphone5()==true or G_isIphoneX() == true then
        midH2=0
    end
    local taskCfg=self.cfg.allianceTask[vo.atask.id]
    local payRd=FormatItem(taskCfg.reward,true,true)
    local len=SizeOfTable(payRd)
    for k,v in pairs(payRd) do
        print("add..........",k)
        local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum)
        icon:setTouchPriority(-(self.layerNum-1)*20-2)
        icon:setAnchorPoint(ccp(0.5,1))
        icon:setPosition(self.backSprie:getContentSize().width*0.5+(k-1)*85-(len-1)*85*0.5,280+midH2)
        self.backSprie:addChild(icon)
        local numLb=GetTTFLabel("x"..v.num,25)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setPosition(icon:getContentSize().width-5,0)
        numLb:setScale(1/iconScale)
        icon:addChild(numLb)
        self.iconTb[k]=icon
        -- print(icon:getPositionX(),icon:getPositionY(),"9999")
    end
end

function acyurenjieTab2:updateUI()
    if self.taskBtn then
        local vo=acyurenjieVoApi:getAcVo()
        local taskCfg=self.cfg.allianceTask[vo.atask.id]
        local maxNum=taskCfg.num
        local taskCurNum=vo.atask.num

        -- G_dayin(vo.atask)
        -- print("xxfdxxx")
        -- G_dayin(taskCfg)

        --任务进度
        local percentStr=taskCurNum.."/"..maxNum
        local per=(taskCurNum/maxNum)*100
        self.timerSpriteLv:setPercentage(per)
        self.progressLb:setString(percentStr)

        self.taskTitleLb:setString(getlocal("activity_chunjiepansheng_"..taskCfg.type.."_title",{taskCurNum,maxNum}))

        --刷新任务按钮
        self.taskBtn:setVisible(true)
        self.taskBtn:setEnabled(true)
        self.taskBtn2:setVisible(false)
        self.taskTipsLb:setColor(G_ColorWhite)
        -- print("xxxxccc...",vo.atask.r)
        self.taskTipsLb:setString(getlocal("ac_yurenjie_lab16",{vo.atask.r,self.cfg.aTaskLimit}))
        if vo.c>=self.cfg.aTaskLimit then
            -- print("1111")
            --达到领取上线，不能领取了
            self.taskBtn:setEnabled(false)
            self.taskTipsLb:setColor(G_ColorRed)
            -- self.taskTipsLb:setString(getlocal("backstage8301"))
        elseif vo.draw_r5==true then
            -- print("11112222")
            --已经领取了
            self.taskBtn:setEnabled(false)
            self.taskTipsLb:setColor(G_ColorRed)
            self.taskTipsLb:setString(getlocal("backstage8301"))
        else
            -- print("1111333")
            if playerVoApi:getPlayerAid()==0 then
                -- print("1111444")
                --没有军团
                self.taskBtn:setEnabled(false)
                self.taskTipsLb:setColor(G_ColorRed)
                self.taskTipsLb:setString(getlocal("ac_allianceshare_lab5"))
            else
                -- print("111155")
                if taskCurNum>=maxNum then
                    -- print("1111666")
                    --领取奖励
                    self.taskBtn:setVisible(false)
                    self.taskBtn2:setVisible(true)
                else
                    -- print("111177")
                    --去做任务
                end
            end
        end
        --刷新充值状态
        local maxPayNum=self.cfg.rechargeNum
        local curPayNum=vo.gem-maxPayNum*vo.tn
        local canDrawNum=math.floor(curPayNum/maxPayNum)
        local candrawPay=canDrawNum>0

        self.payBtn:setVisible(not candrawPay)
        self.payBtn2:setVisible(candrawPay)
        if candrawPay then
            self.payDrawLb:setString(getlocal("ac_allianceshare_lab4",{canDrawNum}))
        else
            self.payDrawLb:setString("")
        end
        self.payLb:setString(getlocal("ac_lighttower_tab2_tkTitle1",{curPayNum,maxPayNum}))
        --刷新购买状态
        if playerVoApi:getGems()<self.cfg.cost then
           self.buyBtn:setEnabled(false)
           self.costLb1:setColor(G_ColorRed)
        else
            self.buyBtn:setEnabled(true)
            self.costLb1:setColor(G_ColorWhite) 
        end
    end

    if acyurenjieVoApi:acIsDrawTime()==true then
        self.touchDialogBg:setPosition(ccp(0,0))
    else
        self.touchDialogBg:setPosition(ccp(9999,0))
    end
    -- self:updateRewardShow()
end

function acyurenjieTab2:daDian(type)
    -- 充值的次数。（ac_yurenjie_1）
    -- 消费礼包的次数（ac_ yurenjie_2）

    local events={}
    if type==1 then
        events={ac_yurenjie_1={type=1,value=1}}
    elseif type==2 then
        events={ac_yurenjie_2={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acyurenjieTab2:dispose()
    if self.bgLayer and self.bgLayer.parent then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

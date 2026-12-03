acPjyzTab1=commonDialog:new()

function acPjyzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    return nc
end 

function acPjyzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.guangSpTb={}
    self.guangLbTb={}
    self.taSpTb={}
    self.iconBtnTb={}
    self.cellBkgTb={}
    self.isPlay=false

    self:initView()
    return self.bgLayer
end

function acPjyzTab1:initView()
    self.posY=G_VisibleSizeHeight - 160
    self:initShenHe()
    self:initInfo()
    self:initMid()
    self:initBtn()
    self:updataShenHe()
    self:updateUI()
end

function acPjyzTab1:initInfo()
    local addH=5
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, self.posY))
    self.bgLayer:addChild(backSprie,2)

    self.posY=backSprie:getPositionY()-backSprie:getContentSize().height-addH

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acPjyzVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80),getlocal("ac_pjyz_tab1_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,self.tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titileH - 35))
    backSprie:addChild(menuDesc,1)
end

function acPjyzTab1:initMid()
    -- self.itemTb={}
    -- self.posTb={ccp(100,100),ccp(200,100),ccp(300,100),ccp(400,100),ccp(500,100)}
    -- local vo=acPjyzVoApi:getAcVo()
    -- local rewardTb=vo.lightRewardTb or {}
    -- for k,v in pairs(rewardTb) do
    --     local award=FormatItem(rewardTb[k])[1]
    --     local icon=G_getItemIcon(award,100,true,self.layerNum)
    --     icon:setAnchorPoint(ccp(0.5,0.5))
    --     icon:setPosition(self.posTb[k])
    --     icon:setTouchPriority(-(self.layerNum-1)*20-2)
    --     self.iconScale=60/icon:getContentSize().width
    --     icon:setScale(self.iconScale)
    --     self.bgLayer:addChild(icon,5)
    --     local numLb=GetTTFLabel("x"..FormatNumber(award.num),20/self.iconScale)
    --     numLb:setAnchorPoint(ccp(1,0))
    --     numLb:setPosition(icon:getContentSize().width-5,5)
    --     icon:addChild(numLb)

    --     self.itemTb[k]=icon
    -- end
    

    local vo=acPjyzVoApi:getAcVo()
    local posTb={ccp(185.5, 340.5),ccp(330.5, 242.5),ccp(279.5, 59.5),ccp(88.5, 59.5),ccp(38.5, 242.5)}
    local bkgSp = CCSprite:createWithSpriteFrameName("acPjyz_bkg3.png")
    bkgSp:setAnchorPoint(ccp(0.5,0.5))
    local sy=bkgSp:getContentSize().height*0.5+260
    if G_isIphoneX() == true then
        sy=bkgSp:getContentSize().height*0.5+360
    elseif G_isIphone5()==false then
        sy=180+bkgSp:getContentSize().height*0.5
    end
    bkgSp:setPosition(G_VisibleSizeWidth*0.5,sy)
    self.bgLayer:addChild(bkgSp,2)
    bkgSp:setOpacity(0)
    self.bkgSp=bkgSp


    local function showListHandler()
        for k,v in pairs(vo.showList.p) do
            for m,n in pairs(v) do
                if m~="index" then
                    vo.showList.p[k][m]=vo.times
                end
            end
        end
        G_showReward(vo.showList,self.layerNum,CCSizeMake(600,800),true,getlocal("ac_pjyz_tab1_shoAward_Title"),getlocal("ac_pjyz_tab1_ttip"))
    end
    local giftSp = LuaCCSprite:createWithSpriteFrameName("giftBox.png",showListHandler)
    giftSp:setAnchorPoint(ccp(0.5,0.5))
    giftSp:setScale(0.6)
    giftSp:setTouchPriority(-(self.layerNum-1)*20-4);
    giftSp:setPosition(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height*0.5)
    bkgSp:addChild(giftSp,10)

    local libaoNum=vo.times
    if(libaoNum>1) then
        local discountValue = GetBMLabel('*'..libaoNum,G_FontAlliance)
        discountValue:setScale(0.5)
        discountValue:setAnchorPoint(ccp(0.5,0.5))
        discountValue:setPosition(giftSp:getContentSize().width/2+45,giftSp:getContentSize().height/2-30)
        giftSp:addChild(discountValue,3)
    end

    local fontSize=22
    if G_isLongLanguage()==true then
        fontSize=16
    end
    local tipLb2 = GetTTFLabel(getlocal("ac_pjyz_tab1_tip2",{vo.li}), fontSize)
    tipLb2:setAnchorPoint(ccp(1,0))
    tipLb2:setPosition(ccp(G_VisibleSizeWidth-30,bkgSp:getPositionY()+bkgSp:getContentSize().height*0.5-10))
    self.bgLayer:addChild(tipLb2)
    self.tipLb2=tipLb2

    local bkgSp5 = CCSprite:createWithSpriteFrameName("acPjyz_bkg5.png")
    bkgSp5:setAnchorPoint(ccp(0.5,0))
    bkgSp5:setPosition(bkgSp:getPositionX(),bkgSp:getPositionY()+bkgSp:getContentSize().height*0.5+20)
    self.bgLayer:addChild(bkgSp5,2)
    self.bkgSp5=bkgSp5

    local totalW=bkgSp5:getContentSize().width-30-36
    local showW=vo.faultRange*2/100*totalW
    -- local showX2=vo.fn/100*totalW
    -- local showX1=vo.jd/100*totalW
    local bkgSp66 = LuaCCScale9Sprite:createWithSpriteFrameName("acPjyz_bkg6.png",CCRect(5, 10, 1, 1),function()end)
    bkgSp66:setAnchorPoint(ccp(0.5,0))
    bkgSp66:setContentSize(CCSizeMake(totalW,bkgSp66:getContentSize().height))
    bkgSp66:setPosition(ccp(bkgSp5:getContentSize().width*0.5,bkgSp5:getContentSize().height*0.5))
    bkgSp5:addChild(bkgSp66)
    bkgSp66:setOpacity(0)
    self.bkgSp66=bkgSp66

    local bkgSp6 = LuaCCScale9Sprite:createWithSpriteFrameName("acPjyz_bkg6.png",CCRect(5, 10, 1, 1),function()end)
    bkgSp6:setAnchorPoint(ccp(0.5,0))
    bkgSp6:setContentSize(CCSizeMake(showW,bkgSp66:getContentSize().height))
    bkgSp6:setPosition(ccp(0,0))
    bkgSp66:addChild(bkgSp6)
    self.bkgSp6=bkgSp6

    local fade1 = CCFadeTo:create(1,55)
    local fade2 = CCFadeTo:create(1,255)
    local seq = CCSequence:createWithTwoActions(fade1,fade2)
    local repeatEver = CCRepeatForever:create(seq)
    bkgSp6:runAction(repeatEver)

    local line2 = CCSprite:createWithSpriteFrameName("acPjyz_line0.png")
    line2:setAnchorPoint(ccp(0.5,0.5))
    line2:setPosition(ccp(bkgSp6:getContentSize().width*0.5,bkgSp6:getContentSize().height*0.5))
    -- bkgSp6:addChild(line2)

    local line1 = CCSprite:createWithSpriteFrameName("acPjyz_line1.png")
    line1:setAnchorPoint(ccp(0.5,0.5))
    line1:setPosition(ccp(0,line2:getPositionY()))
    bkgSp66:addChild(line1)
    self.line1=line1

    local bkgSp4 = CCSprite:createWithSpriteFrameName("acPjyz_bkg4.png")
    bkgSp4:setAnchorPoint(ccp(0.5,0))
    bkgSp4:setPosition(bkgSp:getPositionX()-bkgSp:getContentSize().width*0.5+120,bkgSp:getPositionY()+bkgSp:getContentSize().height*0.5-20)
    self.bgLayer:addChild(bkgSp4)

    local tipLb1 = GetTTFLabel(getlocal("ac_pjyz_tab1_tip1"), fontSize)
    tipLb1:setAnchorPoint(ccp(0.5,0))
    tipLb1:setPosition(ccp(bkgSp5:getContentSize().width*0.5-60,10))
    bkgSp5:addChild(tipLb1)
    tipLb1:setColor(G_ColorYellowPro)
    self.tipLb1=tipLb1

    local tipLb1_1 = GetTTFLabel("00", fontSize)
    tipLb1_1:setAnchorPoint(ccp(0,0))
    bkgSp5:addChild(tipLb1_1)
    tipLb1_1:setColor(G_ColorYellowPro)
    self.tipLb1_1=tipLb1_1

    local tipLb1_2 = GetTTFLabel("/", fontSize)
    tipLb1_2:setAnchorPoint(ccp(0,0))
    bkgSp5:addChild(tipLb1_2)
    tipLb1_2:setColor(G_ColorYellowPro)
    self.tipLb1_2=tipLb1_2

    local tipLb1_3 = GetTTFLabel("100", fontSize)
    tipLb1_3:setAnchorPoint(ccp(0,0))
    bkgSp5:addChild(tipLb1_3)
    self.tipLb1_3=tipLb1_3

    local bkgSp3 = CCSprite:createWithSpriteFrameName("acPjyz_bkg3.png")
    bkgSp3:setAnchorPoint(ccp(0.5,0.5))
    bkgSp3:setPosition(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height*0.5)
    bkgSp:addChild(bkgSp3)
    self.bkgSp3=bkgSp3

    local bkgSp2 = CCSprite:createWithSpriteFrameName("acPjyz_bkg2.png")
    bkgSp2:setAnchorPoint(ccp(0.5,0.5))
    bkgSp2:setPosition(bkgSp:getContentSize().width*0.5,bkgSp:getContentSize().height*0.5)
    bkgSp:addChild(bkgSp2,2)
    self.bkgSp2=bkgSp2

    local bkgSp1 = CCSprite:createWithSpriteFrameName("acPjyz_bkg1.png")
    bkgSp1:setAnchorPoint(ccp(0.5,0.5))
    bkgSp1:setPosition(bkgSp2:getPositionX(),bkgSp2:getPositionY())
    bkgSp:addChild(bkgSp1,3)

    self.lightSpTb={}
    for i=1,5 do
        local light1 = CCSprite:createWithSpriteFrameName("acPjyz_light0.png")
        light1:setAnchorPoint(ccp(0.5,0.5))
        light1:setPosition(posTb[i])
        bkgSp:addChild(light1,4)

        local light2 = CCSprite:createWithSpriteFrameName("acPjyz_light"..i..".png")
        light2:setAnchorPoint(ccp(0.5,0.5))
        light2:setPosition(posTb[i])
        bkgSp:addChild(light2,5)
        self.lightSpTb[i]=light2
    end

    if G_isIphone5()==true or G_isIphoneX() == true then
        bkgSp:setScale(1.2)
        bkgSp:setPosition(ccp(bkgSp:getPositionX(),bkgSp:getPositionY()-50))
        bkgSp5:setScale(1.2)
    end
end

function acPjyzTab1:initBtn()
    local vo=acPjyzVoApi:getAcVo()
    local function btnClick(tag,object)
        -- if G_checkClickEnable()==false then
        --     do
        --         return
        --     end
        -- else
        --     base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        -- end
        -- PlayEffect(audioCfg.mouseClick)

        local cost
        local isFree=acPjyzVoApi:isFree()
        if tonumber(tag)==1 then
            cost=vo.cost1
        elseif tonumber(tag)==2 then
            cost=vo.cost2
        elseif tonumber(tag)==3 then
            cost=vo.cost3
        end
        if playerVoApi:getGems()<cost and isFree==false then
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost)
            return
        end

        local function realSwitchSubTab(fn,data)
            self:addForbidLayer()
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.pjyz then
                local isFree=acPjyzVoApi:isFree()
                if isFree==false then
                    local playerGem=playerVoApi:getGems()
                    playerGem=playerGem - cost
                    playerVoApi:setGems(playerGem)
                else
                    local vo=acPjyzVoApi:getAcVo()
                    if vo and vo.t then
                        vo.t=G_getWeeTs(base.serverTime)
                    end
                end
                acPjyzVoApi:updata(sData.data.pjyz)
                -- self:updateUI()


                self.content={}
                self.msgContent={}
                if base.harmonyversion==1 and sData.data.pjyz and sData.data.pjyz.hReward then
                    local rd=FormatItem(sData.data.pjyz.hReward[1])[1]
                    -- G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                    table.insert(self.content,{award=rd})
                    table.insert(self.msgContent,"")
                end
                if sData.data.pjyz.reward then
                    for k,v in pairs(sData.data.pjyz.reward) do
                        table.insert(self.content,{award=FormatItem(v,true)[1]})
                        table.insert(self.msgContent,"")
                    end
                end
                if sData.data.pjyz.reward1 then
                    
                    for k,v in pairs(sData.data.pjyz.reward1) do
                        table.insert(self.content,{award=FormatItem(v,true)[1]})
                        table.insert(self.msgContent,getlocal("ac_pjyz_tab1_shoAward_Tip2"))
                    end
                end
                if sData.data.pjyz.reward2 then
                    for k,v in pairs(sData.data.pjyz.reward2) do
                        table.insert(self.content,{award=FormatItem(v,true)[1]})
                        table.insert(self.msgContent,getlocal("ac_pjyz_tab1_shoAward_Tip3"))
                    end
                end
                -- G_showRewardTip(award,true)
                for k,v in pairs(self.content) do
                    local addReward=v.award
                    G_addPlayerAward(addReward.type, addReward.key, addReward.id,tonumber(addReward.num),nil,true)
                end

                local function realSwitchSubTab(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.pjyz then
                        acPjyzVoApi:updata(sData.data.pjyz)
                    end
                end
                socketHelper:pjyz_refresh(realSwitchSubTab)

                self:startEffs(tag==3)
            else
                self:removeForbidLayer()
            end
        end
        local free=0
        if isFree==true then
            free=1
        end

        socketHelper:pjyz_rand(free,tag,realSwitchSubTab)
    end

    local btnFontSize = 25
    if G_isLongLanguage()==true then
        btnFontSize = 18
    end

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,btnFontSize,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth*0.2,35))
    self.bgLayer:addChild(btn1)

    -- local function btnCall1()
    --     btnClick(1)
    -- end
    -- self.shBtn1=G_getShenHe_btn1(2,self.btnLab1,self.btnLab11,vo.cost1,btnCall1)
    -- self.shBtn1.btn:setAnchorPoint(ccp(0.5,0))
    -- self.menuDesc1=CCMenu:createWithItem(self.shBtn1.btn)
    -- self.menuDesc1:setTouchPriority(-(self.layerNum-1)*20-3)
    -- self.menuDesc1:setPosition(ccp(btn1:getPositionX(),btn1:getPositionY()))
    -- self.bgLayer:addChild(self.menuDesc1,2)

    local goldIconAddH=18
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(vo.cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    self.freeLb1=GetTTFLabel(getlocal("daily_lotto_tip_2"),22)
    btnItem1:addChild(self.freeLb1)
    self.freeLb1:setAnchorPoint(ccp(0.5,0.5))
    self.freeLb1:setPosition(ccp(btnItem1:getContentSize().width*0.5,costLb1:getPositionY()))
    self.freeLb1:setVisible(false)



    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,btnFontSize,12)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth*0.5,35))
    self.bgLayer:addChild(btn2)

    -- local function btnCall2()
    --     btnClick(2)
    -- end
    -- self.shBtn2=G_getShenHe_btn1(2,self.btnLab2,self.btnLab22,vo.cost2,btnCall2)
    -- self.shBtn2.btn:setAnchorPoint(ccp(0.5,0))
    -- self.menuDesc2=CCMenu:createWithItem(self.shBtn2.btn)
    -- self.menuDesc2:setTouchPriority(-(self.layerNum-1)*20-3)
    -- self.menuDesc2:setPosition(ccp(btn2:getPositionX(),btn2:getPositionY()))
    -- self.bgLayer:addChild(self.menuDesc2,2)

    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)
    self.goldIcon2=goldIcon2

    local costLb2 = GetTTFLabel(vo.cost2, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)
    self.costLb2=costLb2

    self.freeLb2=GetTTFLabel(getlocal("daily_lotto_tip_2"),22)
    btnItem2:addChild(self.freeLb2)
    self.freeLb2:setAnchorPoint(ccp(0.5,0.5))
    self.freeLb2:setPosition(ccp(btnItem2:getContentSize().width*0.5,costLb2:getPositionY()))
    self.freeLb2:setVisible(false)

    local btnItem3=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,3,self.btnLab3,btnFontSize)
    btnItem3:setAnchorPoint(ccp(0.5,0))
    self.btnItem3=btnItem3
    local btn3=CCMenu:createWithItem(btnItem3);
    btn3:setTouchPriority(-(self.layerNum-1)*20-4);
    btn3:setPosition(ccp(G_VisibleSizeWidth*0.8,35))
    self.bgLayer:addChild(btn3)

    -- local function btnCall3()
    --     btnClick(3)
    -- end
    -- self.shBtn3=G_getShenHe_btn1(2,self.btnLab3,self.btnLab33,vo.cost3,btnCall3)
    -- self.shBtn3.btn:setAnchorPoint(ccp(0.5,0))
    -- self.menuDesc3=CCMenu:createWithItem(self.shBtn3.btn)
    -- self.menuDesc3:setTouchPriority(-(self.layerNum-1)*20-3)
    -- self.menuDesc3:setPosition(ccp(btn3:getPositionX(),btn3:getPositionY()))
    -- self.bgLayer:addChild(self.menuDesc3,2)

    local goldIcon3 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon3:setAnchorPoint(ccp(0,0.5))
    goldIcon3:setPosition(btnItem3:getContentSize().width/2+15,btnItem3:getContentSize().height+goldIconAddH)
    btnItem3:addChild(goldIcon3)
    self.goldIcon3=goldIcon3

    local costLb3 = GetTTFLabel(vo.cost3, 25)
    costLb3:setAnchorPoint(ccp(1,0.5))
    costLb3:setPosition(ccp(btnItem3:getContentSize().width/2+5,btnItem3:getContentSize().height+goldIconAddH))
    btnItem3:addChild(costLb3)
    self.costLb3=costLb3

    local sy=G_VisibleSizeHeight-350
    if G_isIphone5()==true or G_isIphoneX() == true then
        sy=G_VisibleSizeHeight-550
    end

    local function rewardRecordsHandler()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        self:recordHandler()
    end
    local recordBtn=GetButtonItem("acPjyz_history.png","acPjyz_history.png","acPjyz_history.png",rewardRecordsHandler,11,nil,nil)
    recordBtn:setScale(0.8)
    local recordMenu=CCMenu:createWithItem(recordBtn)
    recordMenu:setAnchorPoint(ccp(0,1))
    recordMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    recordMenu:setPosition(ccp(80,sy))
    self.bgLayer:addChild(recordMenu)
    local recordLb=GetTTFLabelWrap(getlocal("serverwar_point_record"),22,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    recordLb:setAnchorPoint(ccp(0.5,1))
    recordLb:setPosition(recordBtn:getContentSize().width*recordBtn:getScale()/2,-5)
    recordLb:setScale(1/recordBtn:getScale())
    recordBtn:addChild(recordLb)
end

function acPjyzTab1:recordHandler()
    local function callback(fn,data)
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
                    desc=self.logStr1
                  else
                    desc=self.logStr2
                  end
                  reward={}
                  if v[4] then
                    table.insert(reward,FormatItem(v[4][1])[1])
                  end
                  if v[2] and SizeOfTable(v[2])>0 then
                    for m,n in pairs(v[2]) do
                          table.insert(reward,FormatItem(n)[1])
                      end
                  end
                  if v[5] and SizeOfTable(v[5])>0 then
                    for m2,n2 in pairs(v[5]) do
                          table.insert(reward,FormatItem(n2)[1])
                      end
                  end
                  if v[6] and SizeOfTable(v[6])>0 then
                    for m3,n3 in pairs(v[6]) do
                          table.insert(reward,FormatItem(n3)[1])
                      end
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
    socketHelper:pjyz_getReportLog(callback)
end

function acPjyzTab1:startEffs(isTen)
    if isTen==true then
        self:showBigAward()
        do return end
    end

    self.isPlay=true
    self.r=1
    self.isz=1

    local vo=acPjyzVoApi:getAcVo()
    local totalW=self.bkgSp5:getContentSize().width-30-36
    local showX1=vo.jd/100*totalW
    local mvTo=CCMoveTo:create(0.5,ccp(showX1,self.line1:getPositionY()))
    local acArr=CCArray:create()
    acArr:addObject(mvTo)
    local seq=CCSequence:create(acArr)
    self.line1:runAction(seq)
end

function acPjyzTab1:rOver()
    local vo = acPjyzVoApi:getAcVo()
    local function callFun()
        if vo.actall==1 then
            self:showBigAward()
        else
            self:overEffs()
        end
    end

    local baoTime=0.06
    local acDelay = CCDelayTime:create(baoTime*18)
    local acCallFunc = CCCallFunc:create(callFun)
    local acArr=CCArray:create()
    acArr:addObject(acDelay)
    acArr:addObject(acCallFunc)
    local seq=CCSequence:create(acArr)

    if vo.actone==1 then
        local showLi=vo.li
        if vo.li<=0 then
            showLi=5
        end
        local curLightSp=self.lightSpTb[showLi]
        curLightSp:setVisible(true)
        curLightSp:runAction(seq)

        self.baoZhaEff=CCSprite:createWithSpriteFrameName("acPjyz_eff1.png")
        local dustArr=CCArray:create()
        for kk=1,18 do
            local nameStr="acPjyz_eff"..kk..".png"
            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
            dustArr:addObject(frame)
        end
        local animation=CCAnimation:createWithSpriteFrames(dustArr)
        animation:setDelayPerUnit(baoTime)
        local animate=CCAnimate:create(animation)
        local acArr2=CCArray:create()
        acArr2:addObject(animate)
        local seq2=CCSequence:create(acArr2)
        self.baoZhaEff:runAction(seq2)
        self.baoZhaEff:setAnchorPoint(ccp(0.5,0.5))
        self.baoZhaEff:setPosition(ccp(curLightSp:getContentSize().width*0.5,curLightSp:getContentSize().height*0.5))
        curLightSp:addChild(self.baoZhaEff,2)
    else
        callFun()
    end
end

function acPjyzTab1:showBigAward()
    local particleName = "public/superEquip/superEquipGetwhite.plist"
    if self.starParticleS then
        self.starParticleS:removeFromParentAndCleanup(true)
        self.starParticleS=nil
    end
    local starParticleS = CCParticleSystemQuad:create(particleName)
    starParticleS:setAnchorPoint(ccp(0.5,0.5))
    starParticleS:setPosition(ccp(self.bkgSp:getContentSize().width*0.5,self.bkgSp:getContentSize().height*0.5))
    self.bkgSp:addChild(starParticleS,5)
    self.starParticleS=starParticleS
    
    local function callFun()
        self:overEffs()
    end
    local acCallFunc = CCCallFunc:create(callFun)
    local scaleToBig =  CCScaleTo:create(1,6)
    local acArr=CCArray:create()
    acArr:addObject(scaleToBig)
    acArr:addObject(acCallFunc)
    local seq=CCSequence:create(acArr)
    starParticleS:runAction(seq)
end

function acPjyzTab1:overEffs()
    self.isPlay=false
    if self.starParticleS then
        self.starParticleS:stopAllActions()
        self.starParticleS:removeFromParentAndCleanup(true)
        self.starParticleS=nil
    end
    if self.baoZhaEff then
        self.baoZhaEff:stopAllActions()
        self.baoZhaEff:removeFromParentAndCleanup(true)
        self.baoZhaEff=nil
    end
    for k,v in pairs(self.lightSpTb) do
        v:stopAllActions()
    end
    self.line1:stopAllActions()
    
    self:removeForbidLayer()
    self:showAward()
    self:updateUI()
end

function acPjyzTab1:fastTick()
    if self.isPlay==true then
        if self.r>7200 then
            self.isz=-1
        end
        self.r=self.r+self.r*0.1*self.isz
        -- print(self.r)
        if self.r<1 then
            self.isPlay=false
            self.r=0
            self:rOver()
        end
        self.bkgSp2:setRotation(self.r)
        self.bkgSp3:setRotation(720-self.r)

        local vo=acPjyzVoApi:getAcVo()
        local totalW=self.bkgSp5:getContentSize().width-30-36
        local curNum=0
        local targetNum=vo.nextjd or vo.jd
        if curNum<1 then
            curNum=math.ceil(self.line1:getPositionX()/totalW*100)
        else
            curNum=math.floor(self.line1:getPositionX()/totalW*100)
        end
        if curNum==targetNum-1 or curNum==targetNum+1 then
            curNum=targetNum
        end
        self.tipLb1_1:setString(curNum)
        if curNum and vo.totalRange and vo.totalRange[1] and vo.totalRange[2] and  (curNum>=vo.totalRange[2] or curNum<=vo.totalRange[1]) then
            self.tipLb1_1:setColor(G_ColorGreen)
        else
            self.tipLb1_1:setColor(G_ColorYellowPro)
        end
        self.tipLb1_1:setPosition(ccp(self.tipLb1:getPositionX()+self.tipLb1:getContentSize().width*0.5,10))
        self.tipLb1_2:setPosition(ccp(self.tipLb1_1:getPositionX()+self.tipLb1_1:getContentSize().width,10))
        self.tipLb1_3:setPosition(ccp(self.tipLb1_2:getPositionX()+self.tipLb1_2:getContentSize().width,10))
    end
end

function acPjyzTab1:addForbidLayer()
    local function touch()
        self:overEffs()
    end
    if self.forbidLayer==nil then
        self.forbidLayer=LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touch)
        self.forbidLayer:setTouchPriority(-(self.layerNum-1)*20-8)
        self.forbidLayer:setContentSize(G_VisibleSize)
        self.forbidLayer:setOpacity(0)
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
        self.bgLayer:addChild(self.forbidLayer,10);
    else
        self.forbidLayer:setPosition(getCenterPoint(self.bgLayer))
    end
end

function acPjyzTab1:removeForbidLayer()
    if self.forbidLayer then
        self.forbidLayer:setPosition(ccp(9999,0))
    end
end

function acPjyzTab1:showAward(item)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
    acMingjiangpeiyangSmallDialog:showSearchRewardsDialog("TankInforPanel.png",CCSizeMake(550,650),CCRect(0, 0, 400, 350),CCRect(130, 50, 1, 1),getlocal("activity_chunjiepansheng_getReward"),self.content,nil,true,self.layerNum+1,nil,true,true,nil,true,nil,nil,nil,nil,nil,nil,nil,nil,self.msgContent)
end

function acPjyzTab1:tick()
    local isFree=acPjyzVoApi:isFree()
    if isFree then
        if self.freeLb1 and self.costLb1 and self.goldIcon1 then
            -- tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            self.costLb1:setVisible(false)
            self.goldIcon1:setVisible(false)
            self.freeLb1:setVisible(true)
        end
        if self.freeLb2 and self.costLb2 and self.goldIcon2 then
            -- tolua.cast(self.btnItem2:getChildByTag(12),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
            self.costLb2:setVisible(false)
            self.goldIcon2:setVisible(false)
            self.freeLb2:setVisible(true)
        end
        if self.btnItem3 then
            self.btnItem3:setEnabled(false)
        end
    else
        if self.freeLb1 and self.costLb1 and self.goldIcon1 then
            -- tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
            self.costLb1:setVisible(true)
            self.goldIcon1:setVisible(true)
            self.freeLb1:setVisible(false)
        end
        if self.freeLb2 and self.costLb2 and self.goldIcon2 then
            -- tolua.cast(self.btnItem2:getChildByTag(12),"CCLabelTTF"):setString(self.btnLab2)
            self.costLb2:setVisible(true)
            self.goldIcon2:setVisible(true)
            self.freeLb2:setVisible(false)
        end
        if self.btnItem3 then
            self.btnItem3:setEnabled(true)
        end
    end

    -- self.shBtn1:setCostFree(isFree)
    -- self.shBtn2:setCostFree(isFree)
    -- self.shBtn3:setEnabled(not isFree)
end

function acPjyzTab1:updateUI()
    print("isFree...",acPjyzVoApi:isFree())

    self:tick()
    local vo=acPjyzVoApi:getAcVo()
    for i=1,5 do
        if i<=vo.li then
            self.lightSpTb[i]:setVisible(true)
        else
            self.lightSpTb[i]:setVisible(false)
        end
    end

    local line1Y=self.line1:getPositionY()
    self.line1:removeFromParentAndCleanup(true)
    self.line1=nil
    local lineType=vo.li+1
    if lineType>5 then
        lineType=5
    end
    self.line1 = CCSprite:createWithSpriteFrameName("acPjyz_line"..lineType..".png")
    self.line1:setAnchorPoint(ccp(0.5,0.5))
    self.line1:setPosition(ccp(0,line1Y))
    self.bkgSp66:addChild(self.line1)

    local totalW=self.bkgSp5:getContentSize().width-30-36
    local showX2=(vo.nextfn or vo.fn)/100*totalW
    local showX1=(vo.nextjd or vo.jd)/100*totalW
    self.line1:setPosition(ccp(showX1,self.line1:getPositionY()))
    self.bkgSp6:setPosition(ccp(showX2,0))
    local curNum=vo.nextjd or vo.jd
    self.tipLb1_1:setString(curNum)
    if curNum and vo.totalRange and vo.totalRange[1] and vo.totalRange[2] and  (curNum>=vo.totalRange[2] or curNum<=vo.totalRange[1]) then
        self.tipLb1_1:setColor(G_ColorGreen)
    else
        self.tipLb1_1:setColor(G_ColorYellowPro)
    end
    local nextNum=vo.nextfn or vo.fn
    self.tipLb1_3:setString("("..(nextNum-vo.faultRange).."-"..(nextNum+vo.faultRange)..")")
    self.tipLb1_1:setPosition(ccp(self.tipLb1:getPositionX()+self.tipLb1:getContentSize().width*0.5,10))
    self.tipLb1_2:setPosition(ccp(self.tipLb1_1:getPositionX()+self.tipLb1_1:getContentSize().width,10))
    self.tipLb1_3:setPosition(ccp(self.tipLb1_2:getPositionX()+self.tipLb1_2:getContentSize().width,10))
    self.tipLb2:setString(getlocal("ac_pjyz_tab1_tip2",{vo.li}))

    --test-------
    -- if self.dlb==nil then
    --     self.dlb = GetTTFLabel("", 22)
    --     self.dlb:setAnchorPoint(ccp(0.5,0.5))
    --     self.dlb:setPosition(ccp(G_VisibleSizeWidth*0.5,200))
    --     self.bgLayer:addChild(self.dlb,10)

    --     self.dlb2 = GetTTFLabel("", 22)
    --     self.dlb2:setAnchorPoint(ccp(0.5,0.5))
    --     self.dlb2:setPosition(ccp(G_VisibleSizeWidth*0.5,250))
    --     self.bgLayer:addChild(self.dlb2,10)

    --     self.dlb3 = GetTTFLabel("", 22)
    --     self.dlb3:setAnchorPoint(ccp(0.5,0.5))
    --     self.dlb3:setPosition(ccp(G_VisibleSizeWidth*0.5,300))
    --     self.bgLayer:addChild(self.dlb3,10)

    -- end
    -- if vo.jd and vo.fn and vo.li then
    --     self.dlb:setString("绿线值（提升或下降影响）:"..vo.jd)
    --     self.dlb2:setString(" 白线值（点亮灯需要达到）:"..vo.fn)
    --     self.dlb3:setString(" 当前点亮灯数:"..vo.li)
    -- end
end

function acPjyzTab1:updataShenHe()
    if base.harmonyversion==1 then
        local goldIcon1 = CCSprite:createWithSpriteFrameName("acPjyz_btn1.png")
        goldIcon1:setAnchorPoint(ccp(0,0.5))
        goldIcon1:setPosition(20,self.btnItem1:getContentSize().height*0.5)
        self.btnItem1:addChild(goldIcon1)

        local goldIcon2 = CCSprite:createWithSpriteFrameName("acPjyz_btn2.png")
        goldIcon2:setAnchorPoint(ccp(0,0.5))
        goldIcon2:setPosition(20,self.btnItem2:getContentSize().height*0.5)
        self.btnItem2:addChild(goldIcon2)
    end
end

function acPjyzTab1:initShenHe()
    local vo=acPjyzVoApi:getAcVo()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acPjyzVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("harmony_equiplabBuy",{1})
        self.btnLab2=getlocal("harmony_equiplabBuy",{1})
        self.btnLab3=getlocal("harmony_equiplabBuy",{5})
        self.logStr1=self.btnLab1
        self.logStr2=self.btnLab3
        self.tabStr = {"\n",getlocal("sh_ac_pjyz_tab1_info7"),"\n",getlocal("sh_ac_pjyz_tab1_info6",{reward.name}),"\n",getlocal("sh_ac_pjyz_tab1_info5"),"\n",getlocal("sh_ac_pjyz_tab1_info4"),"\n",getlocal("sh_ac_pjyz_tab1_info3",{vo.faultRange}),"\n",getlocal("sh_ac_pjyz_tab1_info2",{reward.name}),"\n",getlocal("sh_ac_pjyz_tab1_info1",{reward.name}),"\n"}
        -- self.descStr=getlocal("sh_activity_junshijiangtan_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(getlocal("sh_ac_pjyz_tab1_tip",{reward.name}),25)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,140))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb)
    else
        self.btnLab1=getlocal("ac_pjyz_tab1_btn1")
        self.btnLab2=getlocal("ac_pjyz_tab1_btn2")
        self.btnLab3=getlocal("ac_pjyz_tab1_btn3")
        self.logStr1=getlocal("ac_pjyz_tab1_logStr1")
        self.logStr2=getlocal("ac_pjyz_tab1_logStr2")
        -- self.shenheLb=""
        self.tabStr={"",getlocal("ac_pjyz_tab1_info6"),"\n",getlocal("ac_pjyz_tab1_info5"),"\n",getlocal("ac_pjyz_tab1_info4"),"\n",getlocal("ac_pjyz_tab1_info3",{vo.faultRange}),"\n",getlocal("ac_pjyz_tab1_info2"),"\n",getlocal("ac_pjyz_tab1_info1")}
        -- self.descStr=getlocal("activity_junshijiangtan_desc")
    end
end

function acPjyzTab1:dispose()
    self.isPlay=false
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
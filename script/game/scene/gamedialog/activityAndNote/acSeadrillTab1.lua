acSeadrillTab1 ={}
function acSeadrillTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;

end

function acSeadrillTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self.isPlayIng=false
    local function touchLuaSpr()
        self:stopEff()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(0,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    self:initTableView()
    return self.bgLayer
end

function acSeadrillTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg=CCSprite:create("public/acSeadrillBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setAnchorPoint(ccp(0.5,1))
    bg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-300)
    self.bgLayer:addChild(bg)


    local bgH=bg:getContentSize().height
    if G_isIphone5() then
        bgH=bg:getContentSize().height*1.3
    end
    local midX=bg:getPositionX()
    local bgY=bg:getPositionY()
    local bgY2=bg:getPositionY()-bgH
    local bgW=bg:getContentSize().width
    self.bgH=bgH
    self.bgY2=bgY2
    local sp1 = CCSprite:createWithSpriteFrameName("acSeadrill_kuang.png")
    sp1:setAnchorPoint(ccp(0.5,0))
    sp1:setPosition(midX,bgY2+30)
    sp1:setOpacity(0)
    self.bgLayer:addChild(sp1,10)

    local kuang_ling_sp = CCSprite:createWithSpriteFrameName("acSeadrill_kuang_light.png")
    kuang_ling_sp:setAnchorPoint(ccp(0.5,0.5))
    kuang_ling_sp:setPosition(149,79)
    sp1:addChild(kuang_ling_sp)

    local kuangSp = CCSprite:createWithSpriteFrameName("acSeadrill_kuang.png")
    kuangSp:setAnchorPoint(ccp(0,0))
    sp1:addChild(kuangSp)

    local fade1 = CCFadeTo:create(1,55)
    local fade2 = CCFadeTo:create(1,255)
    local seq = CCSequence:createWithTwoActions(fade1,fade2)
    local repeatEver = CCRepeatForever:create(seq)
    kuang_ling_sp:runAction(repeatEver)

    local sp2 = CCSprite:createWithSpriteFrameName("acSeadrill_foot.png")
    sp2:setAnchorPoint(ccp(0.5,1))
    sp2:setPosition(midX+30,bgY)
    self.bgLayer:addChild(sp2,8)

    local lightSp = CCSprite:createWithSpriteFrameName("acSeadrill_light.png")
    lightSp:setAnchorPoint(ccp(0,0))
    lightSp:setPosition(105,sp2:getContentSize().height-342)
    sp2:addChild(lightSp)

    local fade1 = CCFadeTo:create(1,55)
    local fade2 = CCFadeTo:create(1,255)
    local seq = CCSequence:createWithTwoActions(fade1,fade2)
    local repeatEver = CCRepeatForever:create(seq)
    lightSp:runAction(repeatEver)

    local zuanSp=CCNode:create()
    zuanSp:setAnchorPoint(ccp(0.5,0))
    self.zuanSp=zuanSp

    local zuanW=zuanSp:getContentSize().width
    local zuanH=zuanSp:getContentSize().height
    
    local clipper=CCClippingNode:create()
    clipper:setContentSize(CCSizeMake(bgW,bgH-50))
    clipper:setAnchorPoint(ccp(0.5,0))
    clipper:setPosition(midX+20,bgY2+50)
    self.bgLayer:addChild(clipper,7)
    clipper:addChild(zuanSp)
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(bgW,bgH-50),1,1)
    clipper:setStencil(stencil) --遮罩

    local sx=50
    local touSp = CCSprite:createWithSpriteFrameName("acSeadrill_head.png")
    touSp:setAnchorPoint(ccp(0.5,0))
    touSp:setPosition(zuanW*0.5-sx,0)
    zuanSp:addChild(touSp)

    local sy=touSp:getContentSize().height-2
    for i=1,30 do
        local sp = CCSprite:createWithSpriteFrameName("acSeadrill_body.png")
        sp:setAnchorPoint(ccp(0.5,0))
        sp:setPosition(zuanW*0.5-sx,sy)
        zuanSp:addChild(sp)
        sy=sy+sp:getContentSize().height-1
    end
    zuanSp:setPosition(midX-20,self.bgH*0.5)

    if G_isIphone5() then
        bg:setScaleY(1.3)
        sp2:setScaleY(1.3)
    end

    self:initShenHe()
    self:initTitle()
    self:initBtn()
    self:updateUI()
end

function acSeadrillTab1:initTitle()
    local addY=0
    if G_isIphone5()==false and G_isIphoneX() == false then
        addY=-20
    end
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acSeadrillVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_seadrill_desc"),25,kCCTextAlignmentLeft)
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

function acSeadrillTab1:initBtn()
    local vo=acSeadrillVoApi:getAcVo()

    --two btn
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)

        local isFree=acSeadrillVoApi:isFree() and 1 or 0
        local num=tag==1 and 1 or 10
        local costNum=0
        if tag==1 then
            self:daDian(1)
            costNum=vo.cost1
        else
            self:daDian(2)
            costNum=vo.cost2
        end

        if isFree==0 and costNum>playerVoApi:getGems() then
            GemsNotEnoughDialog(nil,nil,costNum-playerVoApi:getGems(),self.layerNum+1,costNum,nil)
            return
        end

        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.seadrill then
                acSeadrillVoApi:updateData(sData.data.seadrill)

                local showReward=sData.data.seadrill.reward
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    local costNum=(tag==1 and vo.cost1 or vo.cost2)
                    playerVoApi:setGems(playerGem-costNum)
                end

                if base.harmonyversion==1  and sData.data.seadrill.hReward then
                    local rd2=FormatItem(sData.data.seadrill.hReward[1])
                    local rd=rd2[1]
                    table.insert(showReward,sData.data.seadrill.hReward[1])
                end

                self.showReward=showReward
                self:playEff()
            end
        end
        socketHelper:seadrill_lottery(isFree,num,getRawardCallback)
    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,25,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,40))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18
    local cost1=vo.cost1
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1)
    self.costLb1=costLb1

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,25)
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,40))
    self.bgLayer:addChild(btn2)

    local cost2=vo.cost2
    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2)

    local costLb2 = GetTTFLabel(cost2, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2)

    --history
    -- 添加抽奖记录
    local function callback()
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

    local heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
    heroInfoItem:setAnchorPoint(ccp(0,0))
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(50,G_VisibleSizeHeight-400))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    self.bgLayer:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

    --reward
    local PosY2 = 20
    local function rewardShowHandler()
        local vo=acSeadrillVoApi:getAcVo()
        G_showReward(vo.showList,self.layerNum,CCSizeMake(600,650),true,nil,"")
    end
    local rewardShowBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardShowHandler,11,nil,nil)
    rewardShowBtn:setScale(0.6)
    rewardShowBtn:setAnchorPoint(ccp(0.5,0))
    local rewardShowMenu=CCMenu:createWithItem(rewardShowBtn)
    rewardShowMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    rewardShowMenu:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-400))
    self.bgLayer:addChild(rewardShowMenu)
    local rewardShowLb=GetTTFLabelWrap(getlocal("award"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    rewardShowLb:setPosition(G_VisibleSizeWidth-70,G_VisibleSizeHeight-400)
    rewardShowLb:setAnchorPoint(ccp(0.5,1))
    rewardShowLb:setColor(ccc3(12,255,0))
    self.bgLayer:addChild(rewardShowLb)
end

function acSeadrillTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.report and #sData.data.report==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                  if v[3] and v[3]==1 then
                    desc=self.btnLab1
                  else
                    desc=self.btnLab2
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
    socketHelper:seadrill_getReportLog(callback)
end

function acSeadrillTab1:initShenHe()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acSeadrillVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_active_Tankjianianhua_btnLab",{10})
        self.shenheLb=getlocal("sh_ac_seadrill_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,150))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_seadrill_info5"),"\n",getlocal("sh_ac_seadrill_info4",{reward.name}),"\n",getlocal("sh_ac_seadrill_info3"),"\n",getlocal("sh_ac_seadrill_info2",{reward.name}),getlocal("sh_ac_seadrill_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_seadrill_btn1")
        self.btnLab2=getlocal("ac_seadrill_btn2")
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_seadrill_info4"),getlocal("ac_seadrill_info3"),getlocal("ac_seadrill_info2"),getlocal("ac_seadrill_info1"),"\n"}
    end
end

function acSeadrillTab1:updateUI()
    local vo = acSeadrillVoApi:getAcVo()
    local acVo = acSeadrillVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
            if self.btnItem1 then
                self.btnItem1:setEnabled(true)
                if acSeadrillVoApi:isFree()==true then
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                    self.costLb1:setVisible(false)
                    self.goldIcon1:setVisible(false)
                    self.btnItem2:setEnabled(false)
                else
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                    self.goldIcon1:setVisible(true)
                    self.costLb1:setVisible(true)
                    self.btnItem2:setEnabled(true)
                end
            end
            if isPlayIng==true then
                self.touchDialogBg:setPosition(0,0)
            else
                self.touchDialogBg:setPosition(9999,0)
            end
        end
    end
end

function acSeadrillTab1:playEff()
    self.isPlayIng=true
    self.touchDialogBg:setPosition(ccp(0,0))
    -- self.btnItem1:setEnabled(false)
    -- self.btnItem2:setEnabled(false)

    local sx=self.zuanSp:getPositionX()
    local sy=self.zuanSp:getContentSize().height-self.bgH
    local function callfun()
        local function cfun()
            self:stopEff()
        end
        self:flyAward(cfun)
    end
    self.zuanSp:setPosition(sx,self.bgH*0.5)
    local acArr = CCArray:create()
    local callBackFun = CCCallFunc:create(callfun)
    local delayTime = CCDelayTime:create(0.3)
    local moveTo = CCMoveTo:create(2,ccp(sx,sy))
    -- acArr:addObject(delayTime)
    acArr:addObject(moveTo)
    acArr:addObject(callBackFun)
    local seq = CCSequence:create(acArr)
    self.zuanSp:runAction(seq)
end

function acSeadrillTab1:flyAward(callFun)
    -- callFun(showReward)
    local sx=self.zuanSp:getPositionX()
    local sy=self.bgY2+80
    self.iconTb={}
    for k,v in pairs(self.showReward) do
        local function cllfun1()
            if icon then
                --icon:removeFromParentAndCleanup(true)
                icon=nil
            end
        end

        local callBackFun2
        if k==#self.showReward then
            local function cllfun2()
                callFun()
            end
            callBackFun2 = CCCallFunc:create(cllfun2)
        end

        local itemData=FormatItem(v)[1]
        local icon,iconScale
        icon,iconScale,iconBg=G_getItemIcon(itemData,80,false,self.layerNum)
        icon:setAnchorPoint(ccp(0.5,0.5))
        icon:setPosition(sx,sy)
        self.bgLayer:addChild(icon,9)
        local numLb=GetTTFLabel("x"..FormatNumber(itemData.num),20)
        numLb:setAnchorPoint(ccp(1,0))
        numLb:setTag(88)
        numLb:setScale(1/iconScale)
        numLb:setPosition(icon:getContentSize().width-5,5)
        icon:addChild(numLb)

        if icon.setCascadeColorEnabled then
            icon:setCascadeColorEnabled(true)
        end

        icon:setScale(60/icon:getContentSize().width)
        
        local acArr = CCArray:create()
        local delayTime = CCDelayTime:create(0.2*k)
        local bezier=ccBezierConfig()
        local randNum=math.random(1,2)==1 and 0.2 or 0.8
        local addX=randNum==0.2 and -100 or 100
        bezier.controlPoint_1=ccp(sx+addX,sy+180)
        bezier.controlPoint_2=ccp(sx+addX,sy+180)
        bezier.endPosition=ccp(G_VisibleSizeWidth*randNum,sy)
        local bezierForward=CCBezierTo:create(0.5, bezier)
        local fadeOut=CCFadeOut:create(0.2)
        local callBackFun=CCCallFunc:create(cllfun1)
        acArr:addObject(delayTime)
        acArr:addObject(bezierForward)
        acArr:addObject(fadeOut)
        acArr:addObject(callBackFun)
        if callBackFun2 then
            acArr:addObject(callBackFun2)
        end
        local seq = CCSequence:create(acArr)
        icon:runAction(seq)
        table.insert(self.iconTb,icon)
    end
end

function acSeadrillTab1:stopEff()
    if self.zuanSp then
        self.zuanSp:stopAllActions()
    end
    -- for k,v in pairs(self.iconTb) do
    --     if v then
    --         v:stopAllActions()
    --         v:removeFromParentAndCleanup(true)
    --         v=nil
    --     end
    -- end

    self.isPlayIng=false
    FormatItem2(self.showReward,true,true)
    self:updateUI()
    local sx=self.zuanSp:getPositionX()
    self.zuanSp:setPosition(sx,self.bgH*0.5)
end

function acSeadrillTab1:daDian(type)
    -- 单次抽奖次数。（ac_haidikantan_1）
    -- 连续抽奖次数。（ac_ haidikantan_2）
    local events={}
    if type==1 then
        events={ac_haidikantan_1={type=1,value=1}}
    elseif type==2 then
        events={ac_haidikantan_2={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acSeadrillTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

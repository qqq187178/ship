acDeminingTab1 ={}
function acDeminingTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/expeditionImage.plist")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    G_addFlickerPlist()
    return nc;

end

function acDeminingTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acDeminingTab1:initTableView()
    self:initShenHe()
    self:initTitle()
    self:initBtn()
    self:initCard()
    self:updateUI()
end

function acDeminingTab1:initCard()
    local addY=0
    local bkgScale=1
    if G_isIphone5()==false and G_isIphoneX() == false then
        addY=-36
        bkgScale=0.9
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local backSprie=CCSprite:create("public/acDeminigBkg.jpg")
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    backSprie:setAnchorPoint(ccp(0.5,0))
    backSprie:setPosition(ccp(G_VisibleSizeWidth*0.5,200+addY))
    self.bgLayer:addChild(backSprie,10)
    backSprie:setScale(bkgScale)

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
    heroMenu:setPosition(ccp(backSprie:getContentSize().width-95,460))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    backSprie:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    lastLb2:setAnchorPoint(ccp(0.5,1))
    lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
    backSprie:addChild(lastLb2)
    lastLb2:setColor(ccc3(12,255,0))

    local vo=acDeminingVoApi:getAcVo()
    local function itemClkFun(a1,a2,tag)
        print("tag...",tag)
        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.demining then
                    acDeminingVoApi:updateData(sData.data.demining)
                end
                
                if sData and sData.data and sData.data.demining and sData.data.demining.reward then
                    local awardTb = sData.data.demining.reward
                    FormatItem2(awardTb,true,true)
                end

                local bkg=self.itemBkgTb[tag]
                if  SizeOfTable(sData.data.demining.reward)<=0 then
                    local leiSp=CCSprite:createWithSpriteFrameName("acDeminig_lei.png")
                    leiSp:setAnchorPoint(ccp(0.5,0.5))
                    leiSp:setPosition(bkg:getContentSize().width*0.5,bkg:getContentSize().height*0.5)
                    leiSp:setTag(99)
                    bkg:addChild(leiSp)

                    local effSpeed=0.06
                    local function callFun1()
                        local effSp=CCSprite:createWithSpriteFrameName("acDeminig_eff1.png")
                        effSp:setAnchorPoint(ccp(0.5,0.5))
                        effSp:setPosition(bkg:getPositionX(),bkg:getPositionY())
                        backSprie:addChild(effSp,10)
                        
                        local pzArr=CCArray:create()
                        for kk=1,19 do
                            local nameStr="acDeminig_eff"..kk..".png"
                            local frame = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(nameStr)
                            pzArr:addObject(frame)
                        end
                        local animation=CCAnimation:createWithSpriteFrames(pzArr)
                        animation:setDelayPerUnit(effSpeed)
                        local animate=CCAnimate:create(animation)
                        -- local seq = CCSequence:create(animate)
                        effSp:runAction(animate)
                        self.effSp=effSp
                    end
                    local function overFun()
                        self:cleanEff()
                        self:updateUI()
                    end
                    local delayTime1 = CCDelayTime:create(0.2)
                    local delayTime2 = CCDelayTime:create(effSpeed*19)
                    local callBackFun1 = CCCallFunc:create(callFun1)
                    local callBackFun2 = CCCallFunc:create(overFun)
                    local pzArr2=CCArray:create()
                    pzArr2:addObject(delayTime1)
                    pzArr2:addObject(callBackFun1)
                    pzArr2:addObject(delayTime2)
                    pzArr2:addObject(callBackFun2)
                    local seq2 = CCSequence:create(pzArr2)
                    self.bgLayer:runAction(seq2)
                else
                    -- 抽奖的爆炸特效
                    local bombParticleS = CCParticleSystemQuad:create("public/btnParticle/lotteryBombParticle.plist")
                    bombParticleS.positionType=kCCPositionTypeFree
                    bombParticleS:setAutoRemoveOnFinish(true) -- 自动移除
                    bombParticleS:setPosition(bkg:getPositionX(),bkg:getPositionY())
                    bombParticleS:setScale(0.5)
                    backSprie:addChild(bombParticleS)

                    self:updateUI()
                end
            end
        end

        if vo.status==1 then
            if self.itemBkgTb[tag]:getChildByTag(99)==nil then
                socketHelper:demining_gamestart(tag,getRawardCallback)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_demining_lb2"),30)
        end
    end

    self.itemBkgTb={}
    local seTb={"armorMatrix_color_5","armorMatrix_color_6","armorMatrix_color_3","armorMatrix_color_2","armorMatrix_color_4"}
    local itemBkgPos={ccp(300, 465),ccp(300, 371),ccp(300, 277),ccp(300, 183),ccp(382, 418),ccp(382, 324),ccp(382, 230),ccp(382, 136),ccp(218, 418),ccp(218, 324),ccp(218, 230),ccp(218, 136),ccp(136, 371),ccp(136, 277),ccp(136, 183),ccp(464, 371),ccp(464, 277),ccp(464, 183),ccp(300, 89)}
    local quPos={ccp(91.5, 495),ccp(35.5, 495),ccp(147.5, 495)}
    local function awardShowFun(a1,a2,tag)
        local vo=acDeminingVoApi:getAcVo()
        local titleStr=getlocal(seTb[vo.partNameTb[tag]])..getlocal("super_weapon_challenge_reward_preview")
        G_showReward(vo["showList"..tag],self.layerNum+1,CCSizeMake(600,550),true,titleStr)
    end
    local awardLb=GetTTFLabel(getlocal("super_weapon_challenge_reward_preview"),20)
    awardLb:setAnchorPoint(ccp(0.5,0))
    awardLb:setPosition(ccp(92,525))
    backSprie:addChild(awardLb)
    for i2=1,3 do
        local bkgIdx=vo.partNameTb[i2]
        local quBtn = LuaCCSprite:createWithSpriteFrameName("acDeminig_bkg"..bkgIdx..".png",awardShowFun)
        quBtn:setScale(55/quBtn:getContentSize().width)
        quBtn:setAnchorPoint(ccp(0.5,0.5))
        quBtn:setTag(i2)
        quBtn:setTouchPriority(-(self.layerNum-1)*20-3)
        quBtn:setPosition(quPos[i2])
        backSprie:addChild(quBtn)
    end
    for i=1,19 do
        local bkgIdx=vo.partNameTb[ self:getIdxByNum(i) ]
        local itemBkg = LuaCCSprite:createWithSpriteFrameName("acDeminig_bkg"..bkgIdx..".png",itemClkFun)
        itemBkg:setScale(100/itemBkg:getContentSize().width)
        itemBkg:setAnchorPoint(ccp(0.5,0.5))
        itemBkg:setTag(i)
        itemBkg:setTouchPriority(-(self.layerNum-1)*20-2)
        -- local hang=(i-1)%5
        -- local lie=math.floor((i-1)/5)
        itemBkg:setPosition(itemBkgPos[i])
        backSprie:addChild(itemBkg)
        self.itemBkgTb[i]=itemBkg

        -- local lb = GetTTFLabel(i,35)
        -- lb:setAnchorPoint(ccp(0.5,0.5))
        -- lb:setColor(G_ColorYellowPro)
        -- lb:setPosition(ccp(itemBkg:getContentSize().width*0.5, itemBkg:getContentSize().height -10))
        -- itemBkg:addChild(lb,3)
    end

    local fontSize = 25
    if G_isLongLanguage() then
        fontSize = 20
    end

    local nextLb = GetTTFLabel(getlocal("ac_demining_lb1",{0}),fontSize)
    nextLb:setAnchorPoint(ccp(0.5,0))
    nextLb:setPosition(ccp(backSprie:getContentSize().width*0.5,10))
    backSprie:addChild(nextLb)
    self.nextLb=nextLb
end

function acDeminingTab1:getPartCellTb()
    local vo=acDeminingVoApi:getAcVo()
    local oldInfo=vo.partCellTb
    local oldObj=vo.partNameTb
    local newObj=vo.randPart
    local newInfo={}

    for k,v in pairs(oldObj) do
        for m,n in pairs(newObj) do
            if v==n then
                newInfo[k]=oldInfo[m]
            end
        end
    end

    -- print("oldObj.......")
    -- G_dayin(oldObj)
    -- print("newObj.......")
    -- G_dayin(newObj)
    -- print("oldInfo.......")
    -- G_dayin(oldInfo)
    -- print("newInfo.......")
    -- G_dayin(newInfo)

    return newInfo
end

function acDeminingTab1:getIdxByNum(num)
    local vo=acDeminingVoApi:getAcVo()
    local partCell=self:getPartCellTb()
    for k,v in pairs(partCell) do
        for j=1,#v do
            if tostring(v[j])==tostring(num) then
                return k
            end
        end
    end
    return 1
end

function acDeminingTab1:initTitle()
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
    local vo = acDeminingVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_demining_desc"),25,kCCTextAlignmentLeft)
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

function acDeminingTab1:initBtn()
    local vo=acDeminingVoApi:getAcVo()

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

        local cost
        local num
        local tipParam
        if tag==1 then
            cost = vo.cost1
            num = 1
            tipParam = getlocal("ac_demining_tab1")
        elseif tag==2 then
            cost = vo.cost2
            num=5
            tipParam = getlocal("ac_demining_lab1")
        else
            cost=0
            num=0
            tipParam = ""
        end
        if acDeminingVoApi:isFree()==false then
            self:daDian(3)--点击直接抽奖次数。（ac_saoleidazuozhan_3）

            
            -- local keyStr="demining"..tostring(playerVoApi:getUid())
            -- local senData=CCUserDefault:sharedUserDefault():getIntegerForKey(keyStr)
            -- if senData and senData==1 then
            --     deviceHelper:luaPrint("demining_log1.....")
            -- else
            --     deviceHelper:luaPrint("demining_log2.....")
            --     CCUserDefault:sharedUserDefault():setIntegerForKey(keyStr,1)
            --     CCUserDefault:sharedUserDefault():flush()
            --     self:daDian(1)--参与活动人数。（ac_saoleidazuozhan_1）
            -- end
        end
        deviceHelper:luaPrint("demining_log3.....")
        if cost>playerVoApi:getGems() and acDeminingVoApi:isFree()==false then
            local function goToFun()
                self:daDian(5)--点击直接抽奖钻石不足跳入充值界面次数。（ac_saoleidazuozhan_5）
            end
            local function payFun()
                self:daDian(6)--点击直接抽奖钻石不足跳入充值界面且成功。（ac_saoleidazuozhan_6）
            end
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,goToFun,payFun)
            return
        end
        local isFree = 1
        if acDeminingVoApi:isFree()==false then
            isFree = 0
            self:daDian(4)--点击直接抽奖并成功次数。（ac_saoleidazuozhan_4）
        end

        local function getRawardCallback(fn,data)
            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.demining then
                    acDeminingVoApi:updateData(sData.data.demining)
                end
                
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-cost)
                end

                if sData and sData.data and sData.data.demining then
                    local report = sData.data.report
                    local reward = {}
                   
                    if base.harmonyversion==1 and sData.data.demining and sData.data.demining.hReward then
                        local rd=FormatItem(sData.data.demining.hReward[1])[1]
                        G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                        -- G_showReward(rd,true)
                    end
                   
                end

                self:updateUI()
            end
        end

        local tipStr = getlocal("ac_demining_lb3", {cost, tipParam})
        if base.harmonyversion==1 then
            local rewardData = G_getShenHeAward(acDeminingVoApi.name)
            local reward = FormatItem(rewardData)[1]
            tipStr = getlocal("sh_heroMiniSter_lb70", {cost, num, reward.name})
        end
        local function confirm()
            socketHelper:demining_lottery(isFree,num,getRawardCallback)
        end
        if isFree==0 then
            smallDialog:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), confirm, getlocal("dialog_title_prompt"), tipStr , nil, self.layerNum + 1)
        else
            confirm()
        end

    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,25,11)
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,30))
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
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,30))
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
end

function acDeminingTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data.demining and sData.data.demining.reward ==nil or #sData.data.demining.reward ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            if sData.data.demining.reward then
                for k,v in pairs(sData.data.demining.reward) do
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
    socketHelper:demining_getReportLog(callback)
end

function acDeminingTab1:initShenHe()
    if base.harmonyversion==1 then
    local rewardData = G_getShenHeAward(acDeminingVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_equipSearch_once_btn")
        self.btnLab2=getlocal("sh_ac_jjhd_multi")
        self.shenheLb=getlocal("sh_ac_demining_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_demining_info5"),"\n",getlocal("sh_ac_demining_info4",{reward.name}),"\n",getlocal("sh_ac_demining_info3"),"\n",getlocal("sh_ac_demining_info2",{reward.name}),getlocal("sh_ac_demining_info1",{reward.name}),"\n"}
    else
        self.btnLab1=getlocal("ac_demining_tab1")
        self.btnLab2=getlocal("ac_demining_lab1")
        self.shenheLb=""
        -- self.againBuyStr=getlocal("train_again")
        self.tabStr = {"\n",getlocal("ac_demining_info4"),getlocal("ac_demining_info3"),getlocal("ac_demining_info2"),getlocal("ac_demining_info1"),"\n"}
    end
end

function acDeminingTab1:cleanEff()
    if self.effSp then
        self.effSp:stopAllActions()
        self.effSp:removeFromParentAndCleanup(true)
        self.effSp=nil
    end
end

function acDeminingTab1:updateUI()
    local vo = acDeminingVoApi:getAcVo()
    local acVo = acDeminingVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
            if self.btnItem1 then
                if acDeminingVoApi:isFree()==true then
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
                    self.costLb1:setVisible(false)
                    self.goldIcon1:setVisible(false)
                    self.btnItem2:setEnabled(false)

                    if acVo.status==1 then
                        self.btnItem1:setEnabled(false)
                        self.btnItem2:setEnabled(false)
                    else
                        self.btnItem1:setEnabled(true)
                    end
                else
                    tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
                    self.goldIcon1:setVisible(true)
                    self.costLb1:setVisible(true)
                    self.btnItem2:setEnabled(true)

                    if acVo.status==1 then
                        self.btnItem1:setEnabled(false)
                        self.btnItem2:setEnabled(false)
                    else
                        self.btnItem1:setEnabled(true)
                        self.btnItem2:setEnabled(true)
                    end
                end
            end

            --刷新扫雷区域
            if self.itemBkgTb then 
                local itemTb=vo.cell
                for i=1,19 do
                    local item=nil
                    if itemTb[i] and itemTb[i]~=0 then
                        item=FormatItem(itemTb[i])
                    end
                    local itemBkg=self.itemBkgTb[i]
                    if itemBkg then
                        local bkgIdx=vo.partNameTb[ self:getIdxByNum(i) ]
                        itemBkg:initWithSpriteFrameName("acDeminig_bkg"..bkgIdx..".png")
                        local old_icon=itemBkg:getChildByTag(99)
                        if old_icon then
                            old_icon:removeFromParentAndCleanup(true)
                            old_icon=nil
                        end
                        if item then
                            local icon,iconScale = G_getItemIcon(item[1],56,true,self.layerNum)
                            icon:ignoreAnchorPointForPosition(false)
                            icon:setAnchorPoint(ccp(0.5,0.5))
                            icon:setPosition(ccp(itemBkg:getContentSize().width*0.5,itemBkg:getContentSize().height*0.5))
                            icon:setIsSallow(false)
                            icon:setTag(99)
                            icon:setTouchPriority(-(self.layerNum-1)*20-3)
                            itemBkg:addChild(icon)

                            local numLb=GetTTFLabel("x"..FormatNumber(item[1].num),20)
                            numLb:setAnchorPoint(ccp(1,0))
                            numLb:setTag(88)
                            numLb:setScale(1/iconScale)
                            numLb:setPosition(icon:getContentSize().width-5,5)
                            icon:addChild(numLb)
                        end
                    end
                end
            end

            if self.nextLb then
                self.nextLb:setString(getlocal("ac_demining_lb1",{vo.showRate[vo.count+1]}))
            end
        end
    end
end

function acDeminingTab1:daDian(type)
    -- 参与活动人数。（ac_saoleidazuozhan_1）
    -- 点击直接抽奖次数。（ac_saoleidazuozhan_3）
    -- 点击直接抽奖并成功次数。（ac_saoleidazuozhan_4）
    -- 点击直接抽奖钻石不足跳入充值界面次数。（ac_saoleidazuozhan_5）
    -- 点击直接抽奖钻石不足跳入充值界面且成功。（ac_saoleidazuozhan_6）
    local events={}
    if type==1 then
        events={ac_saoleidazuozhan_1={type=1,value=1}}
    elseif type==2 then
        events={ac_saoleidazuozhan_2={type=1,value=1}}
    elseif type==3 then
        events={ac_saoleidazuozhan_3={type=1,value=1}}
    elseif type==4 then
        events={ac_saoleidazuozhan_4={type=1,value=1}}
    elseif type==5 then
        events={ac_saoleidazuozhan_5={type=1,value=1}}
    elseif type==6 then
        events={ac_saoleidazuozhan_6={type=1,value=1}}
    end
    statisticsHelper:behaviorEvents(events)
end

function acDeminingTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

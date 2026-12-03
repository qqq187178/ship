acJqqfTab1 ={}
function acJqqfTab1:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc;
end

function acJqqfTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acJqqfTab1:initTableView()
    self.isPlayIng=false
    local function touchLuaSpr()
        self:stopEff()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-10)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(0)
    touchDialogBg:setAnchorPoint(ccp(0,0))
    touchDialogBg:setPosition(ccp(9999,0))
    self.bgLayer:addChild(touchDialogBg,20)
    self.touchDialogBg=touchDialogBg

    if G_isIphone5() or G_isIphoneX() then
        self.effectEndPos={340,G_VisibleSizeHeight-568}
    else
        self.effectEndPos={340,G_VisibleSizeHeight-390}
    end
    self.endScale = 15

    self:initTitle()
end

function acJqqfTab1:initTitle()
    local vo = acJqqfVoApi:getAcVo()

    if vo and vo.appear and vo.appear > 1 then
        self.effectEndPos={295,490}
        self.endScale = 30
    end

    local bgPic = "public/acjjqfBkg.jpg"
    local addBkg2 = true
    if vo and vo.appear and vo.appear > 1 then
        bgPic = "public/acjjqfBkg_v"..vo.appear..".jpg"
        -- addBkg2 = false
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local upBg=CCSprite:create(bgPic)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    upBg:setAnchorPoint(ccp(0.5,1))
    upBg:setScaleX((G_VisibleSizeWidth - 40)/upBg:getContentSize().width)
    upBg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-300)
    self.bgLayer:addChild(upBg)
    self.moonBkg=upBg

    if addBkg2 == true and (G_isIphone5() or G_isIphoneX()) then
        local upBg2=CCSprite:create("public/acjjqfBkg2.jpg")
        upBg2:setAnchorPoint(ccp(0.5,0))
        upBg2:setScaleX((G_VisibleSizeWidth - 40)/upBg2:getContentSize().width)
        upBg2:setScaleY((upBg:getPositionY()-upBg:getContentSize().height-30)/upBg2:getContentSize().height)
        upBg2:setPosition(G_VisibleSizeWidth*0.5,30)
        self.bgLayer:addChild(upBg2)
    end

    local titleW = G_VisibleSizeWidth-40
    local titleH = 150
    local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("ac_common_infoBkg2.png",CCRect(50,40,1,1),function () end)
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titleH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(G_ColorYellowPro)
    timeTime:setPosition(ccp(titleW*0.5, titleH -10))
    backSprie:addChild(timeTime,3)
    
    if vo then
      local timeStr=acJqqfVoApi:getTimeStr()
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titleH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(G_ColorYellow)
    end

    local desLabel = G_LabelTableView(CCSizeMake(titleW-20,60),getlocal("ac_jqqf_tab1_desc"),22,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)

    local function touch(tag,object)
        local sd=smallDialog:new()
        local tabStr={"\n",getlocal("ac_jqqf_tab1_info3"),"\n",getlocal("ac_jqqf_tab1_info2"),"\n",getlocal("ac_jqqf_tab1_info1")}
        local dialogLayer=sd:init("TankInforPanel.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,nil,nil,nil,true)
        sceneGame:addChild(dialogLayer,self.layerNum+1)
        dialogLayer:setPosition(ccp(0,0))
    end
    local menuItemDesc=GetButtonItem("ac_common_info.png","ac_common_info_down.png","ac_common_info_down.png",touch,nil,nil,0)
    menuItemDesc:setAnchorPoint(ccp(0.5,0.5))
    local menuDesc=CCMenu:createWithItem(menuItemDesc)
    menuDesc:setTouchPriority(-(self.layerNum-1)*20-5)
    menuDesc:setPosition(ccp(titleW - 50, titleH - 35))
    backSprie:addChild(menuDesc,1)

    self:initShenHe()
    self:initBtn()

    self:updateUI()
end

function acJqqfTab1:initBtn()
    local vo=acJqqfVoApi:getAcVo()

    local btnSy=-30
    if G_isIphone5() or G_isIphoneX() then
        btnSy=0
    end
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

        local isFree=acJqqfVoApi:isFree() and 1 or 0
        local num=tag==1 and 1 or tonumber(vo.costMul)
        local costNum=tag==1 and vo.cost1 or vo.cost2

        local function buyGems()
            G_closeAllCommonDialog()
            vipVoApi:showRechargeDialog(self.layerNum + 1)
        end

        if isFree==0 and costNum>playerVoApi:getGems() then
            local num = costNum - playerVo.gems
            local smallD = smallDialog:new()
            smallD:initSureAndCancle("PanelHeaderPopup.png", CCSizeMake(550, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10), buyGems, getlocal("dialog_title_prompt"), getlocal("gemNotEnough", {costNum, playerVo.gems, num}), nil, self.layerNum + 1)
            return
        end

        local function getRawardCallback(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.jqqf then
                acJqqfVoApi:updata(sData.data.jqqf)

                if tag==1 then
                    self:daDian(1)
                    costNum=vo.cost1
                else
                    self:daDian(2)
                    costNum=vo.cost2
                end

                local showReward=sData.data.jqqf.reward
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    local costNum=(tag==1 and vo.cost1 or vo.cost2)
                    playerVoApi:setGems(playerGem-costNum)
                end

                if base.harmonyversion==1  and sData.data.jqqf.hReward then
                    local rd2=FormatItem(sData.data.jqqf.hReward[1])
                    local rd=rd2[1]
                    table.insert(showReward,sData.data.jqqf.hReward[1])
                end

                self.showReward=showReward

                -- FormatItem2(showReward,true,true)
                self:playEff(tag==1 and 1 or 2)
            end
        end
        socketHelper:jqqf_lottery(isFree,num,getRawardCallback)
    end 

    local btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,25,11)
    if vo and vo.appear and vo.appear > 1 then
        btnItem1=GetButtonItem("alienArms_btnBlue.png","alienArms_btnBlue_Down.png","alienArms_btnBlue_Down.png",btnClick,1,self.btnLab1,25,11)
    end
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,40+btnSy))
    self.bgLayer:addChild(btn1)

    local goldIconAddH=18

    local cost1=vo.cost1
    local goldIcon1 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon1:setAnchorPoint(ccp(0,0.5))
    goldIcon1:setPosition(btnItem1:getContentSize().width/2+10,btnItem1:getContentSize().height+goldIconAddH)
    btnItem1:addChild(goldIcon1,2)
    self.goldIcon1=goldIcon1

    local costLb1 = GetTTFLabel(cost1, 25)
    costLb1:setAnchorPoint(ccp(1,0.5))
    costLb1:setPosition(ccp(btnItem1:getContentSize().width/2,btnItem1:getContentSize().height+goldIconAddH))
    btnItem1:addChild(costLb1,3)
    self.costLb1=costLb1

    if vo and vo.appear and vo.appear > 1 then
        local costBg = CCSprite:createWithSpriteFrameName("acjjqf_lbBg.png")
        costBg:setAnchorPoint(ccp(0.5,0.5))
        costBg:setScaleX((costLb1:getContentSize().width+6)/costBg:getContentSize().width)
        costBg:setPosition(costLb1:getPositionX()-costLb1:getContentSize().width*0.5,costLb1:getPositionY())
        btnItem1:addChild(costBg,1)
    end

    local btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,25)
    if vo and vo.appear and vo.appear > 1 then
        btnItem2=GetButtonItem("alienArms_btnGold.png","alienArms_btnGold_Down.png","alienArms_btnGold_Down.png",btnClick,2,self.btnLab2,25)
    end
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,40+btnSy))
    self.bgLayer:addChild(btn2)

    local cost2=vo.cost2
    local goldIcon2 = CCSprite:createWithSpriteFrameName("IconGold.png")
    goldIcon2:setAnchorPoint(ccp(0,0.5))
    goldIcon2:setPosition(btnItem2:getContentSize().width/2+15,btnItem2:getContentSize().height+goldIconAddH)
    btnItem2:addChild(goldIcon2,2)

    local costLb2 = GetTTFLabel(cost2, 25)
    costLb2:setAnchorPoint(ccp(1,0.5))
    costLb2:setPosition(ccp(btnItem2:getContentSize().width/2+5,btnItem2:getContentSize().height+goldIconAddH))
    btnItem2:addChild(costLb2,3)
    self.costLb2=costLb2

    if vo and vo.appear and vo.appear > 1 then
        local costBg = CCSprite:createWithSpriteFrameName("acjjqf_lbBg.png")
        costBg:setAnchorPoint(ccp(0.5,0.5))
        costBg:setScaleX((costLb2:getContentSize().width+6)/costBg:getContentSize().width)
        costBg:setPosition(costLb2:getPositionX()-costLb2:getContentSize().width*0.5,costLb2:getPositionY())
        btnItem2:addChild(costBg,1)
    end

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
    heroInfoItem:setScale(0.8)
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabelWrap(getlocal("activity_customLottery_RewardRecode"),20,CCSizeMake(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(lastLb2)

    --reward
    local function rewardShowHandler()
        local vo=acJqqfVoApi:getAcVo()
        G_showReward(vo.pool,self.layerNum,CCSizeMake(600,650),true,nil,"")
    end
    local rewardShowBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardShowHandler,11,nil,nil)
    if vo and vo.appear and vo.appear > 1 then
        rewardShowBtn=GetButtonItem("giftBox.png","giftBox.png","giftBox.png",rewardShowHandler,11,nil,nil)
    end
    rewardShowBtn:setScale(0.6)
    local rewardShowMenu=CCMenu:createWithItem(rewardShowBtn)
    rewardShowMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(rewardShowMenu)
    local rewardShowLb=GetTTFLabelWrap(getlocal("award"),20,CCSize(100,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    self.bgLayer:addChild(rewardShowLb)

    if vo and vo.appear and vo.appear > 1 then
        heroInfoItem:setAnchorPoint(ccp(0.5,0))
        heroMenu:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-400))
        lastLb2:setAnchorPoint(ccp(0.5,1))
        lastLb2:setPosition(G_VisibleSizeWidth-70,G_VisibleSizeHeight-400)
        
        rewardShowBtn:setAnchorPoint(ccp(0,0))
        rewardShowMenu:setPosition(ccp(50,G_VisibleSizeHeight-400))
        rewardShowLb:setAnchorPoint(ccp(0.5,1))
        rewardShowLb:setPosition(ccp(rewardShowMenu:getPositionX()+rewardShowBtn:getContentSize().width*0.6*0.5,rewardShowMenu:getPositionY()))
    else
        heroInfoItem:setAnchorPoint(ccp(0,0))
        heroMenu:setPosition(ccp(50,G_VisibleSizeHeight-400))
        lastLb2:setAnchorPoint(ccp(0.5,1))
        lastLb2:setPosition(ccp(heroMenu:getPositionX()+heroInfoItem:getContentSize().width*0.5-15,heroMenu:getPositionY()))
        rewardShowBtn:setAnchorPoint(ccp(0.5,0))
        rewardShowMenu:setPosition(ccp(G_VisibleSizeWidth-65,G_VisibleSizeHeight-400))
        rewardShowLb:setAnchorPoint(ccp(0.5,1))
        rewardShowLb:setPosition(G_VisibleSizeWidth-70,G_VisibleSizeHeight-400)

        lastLb2:setColor(ccc3(12,255,0))
        rewardShowLb:setColor(ccc3(12,255,0))
    end
end

function acJqqfTab1:recordHandler()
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
    socketHelper:jqqf_getReportLog(callback)
end

function acJqqfTab1:initShenHe()
    local vo=acJqqfVoApi:getAcVo()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acJqqfVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_activity_gsgc_multi",{1})
        self.btnLab2=getlocal("sh_activity_gsgc_multi",{vo.costMul})
        self.shenheLb=getlocal("sh_ac_jqqf_desc",{reward.name})

        local shenHedescLb=GetTTFLabel(self.shenheLb,G_getLS(22,18))
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,120))
        shenHedescLb:setColor(G_ColorYellowPro)
        self.bgLayer:addChild(shenHedescLb,10)
        self.tabStr = {"\n",getlocal("sh_ac_jqqf_info3"),"\n",getlocal("sh_ac_jqqf_info2",{reward.name}),getlocal("sh_ac_jqqf_info1",{reward.name}),"\n"}
        
        if G_isIphone5() or G_isIphoneX() then
            shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,150))
        end

        if vo and vo.appear and vo.appear > 1 then
            local lbBg = CCSprite:createWithSpriteFrameName("acjjqf_lbBg.png")
            lbBg:setAnchorPoint(ccp(0.5,0.5))
            lbBg:setPosition(shenHedescLb:getPositionX(),shenHedescLb:getPositionY()+shenHedescLb:getContentSize().height*0.5)
            lbBg:setScaleX((shenHedescLb:getContentSize().width+10)/lbBg:getContentSize().width)
            lbBg:setScaleY((shenHedescLb:getContentSize().height+10)/lbBg:getContentSize().height)
            self.bgLayer:addChild(lbBg,9)
        end
    else
        self.btnLab1=getlocal("ac_jqqf_btn1")
        self.btnLab2=getlocal("ac_jqqf_btn2")
        self.shenheLb=""
        self.tabStr = {"\n",getlocal("ac_jqqf_tab1_info3"),getlocal("ac_jqqf_tab1_info2"),getlocal("ac_jqqf_tab1_info1"),"\n"}
    end
end

function acJqqfTab1:playEff(idx)
    if self.actionNode then
        do return end
    end
    self.touchDialogBg:setPosition(0,0)
    local btn1x=G_VisibleSizeWidth/2-120
    local btn2x=G_VisibleSizeWidth/2+120
    local btny=65
    local effectPosTb={{btn1x,btny,89,218,173,252},{btn2x,btny,494,227,369,258}}
    local endX=self.effectEndPos[1]
    local endY=self.effectEndPos[2]
    local lightTime=1
    local actionNodeSize=self.moonBkg:getContentSize()
    local actionNode=CCNode:create()
    actionNode:setAnchorPoint(ccp(0.5,0.5))
    actionNode:setContentSize(actionNodeSize)
    actionNode:setPosition(ccp(actionNodeSize.width/2,actionNodeSize.height/2))
    actionNode:setTag(1001)
    self.moonBkg:addChild(actionNode,5)
    self.actionNode=actionNode
    
    local function addPaile()
        local startX=effectPosTb[idx][1]
        local startY=effectPosTb[idx][2]
        local control_x1=effectPosTb[idx][3]+math.random(-200,200)
        local control_y1=effectPosTb[idx][4]+math.random(-200,200)
        local control_x2=effectPosTb[idx][5]+math.random(-200,200)
        local control_y2=effectPosTb[idx][6]+math.random(-200,200)

        local lightSp=CCSprite:createWithSpriteFrameName("acmidautumn_light.png")
        lightSp:setPosition(ccp(startX,startY))
        actionNode:addChild(lightSp)
        local bezier=ccBezierConfig()
        bezier.controlPoint_1=ccp(control_x1,control_y1)
        bezier.controlPoint_2=ccp(control_x2,control_y2)
        bezier.endPosition=ccp(endX,endY)
        local bezierEffect=CCBezierTo:create(lightTime,bezier)
        local function clearLight()
            if lightSp then
                lightSp:removeFromParentAndCleanup(true)
                lightSp=nil
            end
        end
        local funcCall=CCCallFuncN:create(clearLight)
        local acArrary=CCArray:create()
        -- local scaleTo=CCScaleTo:create(lightTime,180/lightSp:getContentSize().width)
        local reduceAc=CCScaleTo:create(lightTime,80/lightSp:getContentSize().width)
        local spwanArr=CCArray:create()
        spwanArr:addObject(bezierEffect)
        spwanArr:addObject(reduceAc)
        local swpanAc=CCSpawn:create(spwanArr)
        acArrary:addObject(swpanAc)
        acArrary:addObject(funcCall)
        local acseq=CCSequence:create(acArrary)
        lightSp:runAction(acseq)
    end

    addPaile()
    if idx==2 then
        addPaile()
        addPaile()
        addPaile()
        addPaile()
    end

    local haloSp
    local nodeSize=self.moonBkg:getContentSize()
    local clipper=CCClippingNode:create()
    clipper:setAnchorPoint(ccp(0.5,0.5))
    clipper:setContentSize(CCSizeMake(nodeSize.width,nodeSize.height-20))
    clipper:setPosition(ccp(nodeSize.width/2,nodeSize.height/2+5))
    local stencil=CCDrawNode:getAPolygon(CCSizeMake(nodeSize.width,nodeSize.height-20),1,1)
    clipper:setStencil(stencil)
    actionNode:addChild(clipper,6)
    local function actionEndHandler()
        self:stopEff()
    end
    local function callback()
        if haloSp then
            haloSp:removeFromParentAndCleanup(true)
            haloSp=nil
        end
        if clipper then
            clipper:removeFromParentAndCleanup(true)
            clipper=nil
        end
    end
    local function playHalo()
        haloSp=CCSprite:createWithSpriteFrameName("acmidautumn_light2.png")
        haloSp:setOpacity(98)
        haloSp:setPosition(ccp(endX,endY-20))
        clipper:addChild(haloSp)

        local acArr1=CCArray:create()
        local scaleTo=CCScaleTo:create(0.8,self.endScale)
        local effect=CCEaseBounceInOut:create(scaleTo)
        local funcCall=CCCallFuncN:create(callback)
        acArr1:addObject(effect)
        acArr1:addObject(funcCall)
        local subseq1=CCSequence:create(acArr1)
        haloSp:runAction(subseq1)
    end
    local acArr=CCArray:create()
    local delay=CCDelayTime:create(lightTime)
    local funcCall2=CCCallFuncN:create(playHalo)
    local funcCall3=CCCallFuncN:create(actionEndHandler)
    local delay2=CCDelayTime:create(lightTime)

    acArr:addObject(delay)
    acArr:addObject(funcCall2)
    acArr:addObject(delay2)
    acArr:addObject(funcCall3)
   
    local subseq=CCSequence:create(acArr)
    self.moonBkg:runAction(subseq)
end

function acJqqfTab1:stopEff()
    if self.moonBkg and self.actionNode then
        self.actionNode:stopAllActions()
        self.actionNode:removeFromParentAndCleanup(true)
        self.actionNode=nil
        self.moonBkg:stopAllActions()
        self.touchDialogBg:setPosition(9999,0)
        FormatItem2(self.showReward,true,true)
        self:updateUI()
    end
end

function acJqqfTab1:checkCost()
    local vo=acJqqfVoApi:getAcVo()
    local haveCost = playerVoApi:getGems()
    if acJqqfVoApi:isFree()==true then
        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(getlocal("daily_lotto_tip_2"))
        if self.btnItem2 then
            self.btnItem2:setEnabled(false)
        end
    else
        tolua.cast(self.btnItem1:getChildByTag(11),"CCLabelTTF"):setString(self.btnLab1)
        if self.btnItem2 then
            self.btnItem2:setEnabled(true)
        end

        if self.costLb1 then
            if vo.cost1>haveCost then
                self.costLb1:setColor(G_ColorRed)
            else
                self.costLb1:setColor(G_ColorWhite)
            end
        end
        
    end

    if self.costLb2 then
        if vo.cost2>haveCost then
            self.costLb2:setColor(G_ColorRed)
        else
            self.costLb2:setColor(G_ColorWhite)
        end
    end
    
end

function acJqqfTab1:updateUI()
    local acVo = acJqqfVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == true then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          self:checkCost()
        end
    end
end

function acJqqfTab1:daDian(type)
    local events={}
    local oneKey="ac_jinqiuqifu_a"..type
    events[oneKey]={type=2,value=1}
    G_dadian(events)
end

function acJqqfTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

acSnowmanTab1 ={}
function acSnowmanTab1:new()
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

function acSnowmanTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acSnowmanTab1:initTableView()
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888) 
    local bg
    local version = acSnowmanVoApi:getVersion()
    if version == 1 then
        bg=CCSprite:create("public/acSnowman_bkg.jpg")
    else
        bg=CCSprite:create("public/acSnowman_bkg_v"..version..".jpg")
    end
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    bg:setScaleY((G_VisibleSizeHeight-160-35)/bg:getContentSize().height)
    bg:setPosition(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-160)
    bg:setAnchorPoint(ccp(0.5,1))
    self.bgLayer:addChild(bg)

    -- acSnow_eff
    local snowEff=CCParticleSystemQuad:create("public/acSnow_eff.plist")
    snowEff.positionType=kCCPositionTypeFree
    snowEff:setPosition(ccp(G_VisibleSizeWidth*0.5,G_VisibleSizeHeight-180))
    self.bgLayer:addChild(snowEff,10)

    self.cellH2=G_VisibleSizeHeight-350
    local function callBack(...)
      return self:eventHandler2(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv2=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.cellH2),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv2:setAnchorPoint(ccp(0,0))
    self.tv2:setPosition(ccp(0,50))
    -- self.tv:setMaxDisToBottomOrTop(150)
    self.bgLayer:addChild(self.tv2)

    self:initShenHe()
    self:initTitle()
    self:initBtn()

    self:updateUI()
end

function acSnowmanTab1:eventHandler2(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    local tmpSize = CCSizeMake(G_VisibleSizeWidth,self.cellH2)
    return  tmpSize
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()
    
    self.snowmanTb={}
    local version = acSnowmanVoApi:getVersion()
    if version > 1 then
        local shadowSp = CCSprite:createWithSpriteFrameName("acSnowman_shadow.png")
        shadowSp:setAnchorPoint(ccp(0.5,0.5))
        cell:addChild(shadowSp)
        local addSy=50
        if G_isIphone5()==true or G_isIphoneX() == true then
            addSy=10
        end
        shadowSp:setPosition(260+33+20,370-119-50-addSy)
    end
    for i=1,3 do
        local sp
        if version == 1 then
            sp = CCSprite:createWithSpriteFrameName("acSnowman_man"..i..".png")
        else
            sp = CCSprite:createWithSpriteFrameName("acSnowman_man"..i.."_v"..version..".png")
        end
        sp:setAnchorPoint(ccp(0.5,0.5))
        -- sp:setPosition(posTb[i])
        cell:addChild(sp)
        self.snowmanTb[i]=sp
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

function acSnowmanTab1:initTitle()
    local addY=0
    if G_isIphone5()==false and G_isIphoneX() == false then
        addY=-20
    end
    local version = acSnowmanVoApi:getVersion()
    local titleW = G_VisibleSizeWidth-40
    local titileH = 150+addY
    local backSprie
    if version == 1 then
        backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(10, 10, 1, 1),function()end)
    else
        backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("common_infoBg1.png",CCRect(46, 39, 1, 1),function()end)
    end
    backSprie:setAnchorPoint(ccp(0,1))
    backSprie:setContentSize(CCSizeMake(titleW, titileH))
    backSprie:setPosition(ccp(20, G_VisibleSizeHeight-160))
    self.bgLayer:addChild(backSprie,2)
    -- backSprie:setOpacity(0)

    local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),24)
    timeTime:setAnchorPoint(ccp(0.5,1))
    timeTime:setColor(ccc3(243,209,92))
    timeTime:setPosition(ccp(titleW*0.5, titileH -10))
    backSprie:addChild(timeTime,3)
    local vo = acSnowmanVoApi:getAcVo()
    if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      local timeLb=GetTTFLabel(timeStr,24)
      timeLb:setAnchorPoint(ccp(0.5,1))
      timeLb:setPosition(timeTime:getPositionX(), titileH - 35)
      backSprie:addChild(timeLb,3)
      timeLb:setColor(ccc3(243,209,92))
    end

    local desLabel,llb = G_LabelTableView(CCSizeMake(titleW-20,80+addY),getlocal("ac_snowman_desc"),25,kCCTextAlignmentLeft)
    desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    desLabel:setMaxDisToBottomOrTop(70)
    desLabel:setAnchorPoint(ccp(0,0))
    desLabel:setPosition(ccp(10, 5))
    backSprie:addChild(desLabel,5)
    if version == 1 then
        llb:setColor(ccc3(254,246,206))
    else
        llb:setColor(G_ColorBlue)
    end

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

    self.cellH=130
    if version > 1 then
        local tvBg =CCSprite:createWithSpriteFrameName("acSnowman_jianbian.png")
        tvBg:setAnchorPoint(ccp(0,1))
        tvBg:setScaleX(titleW/tvBg:getContentSize().width)
        tvBg:setPosition(ccp(20, backSprie:getPositionY()-titileH))
        self.bgLayer:addChild(tvBg)
    end

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,self.cellH),nil)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setAnchorPoint(ccp(0,0))
    self.tv:setPosition(ccp(0,backSprie:getPositionY()-titileH - self.cellH - 10))
    -- self.tv:setMaxDisToBottomOrTop(120)
    self.bgLayer:addChild(self.tv)
end

function acSnowmanTab1:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth-40,self.cellH)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    self:initProgress(cell)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acSnowmanTab1:initProgress(cell)
    -- CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/daily_task_image_2016.plist")
    local posY=self.cellH-5
    local vo=acSnowmanVoApi:getAcVo()
    local version = acSnowmanVoApi:getVersion()
    local barWidth=450
    local needLuck=vo.supportNeed
    local centerWidth=(G_VisibleSizeWidth-60)/2
    local acPoint=vo.s

    local eatLab = GetTTFLabel(getlocal("ac_snowman_lab1",{vo.s}),25)
    eatLab:setAnchorPoint(ccp(0,1))
    eatLab:setPosition(ccp(30,posY))
    cell:addChild(eatLab)

    posY = posY - eatLab:getContentSize().height - 5 - 20

    local percentStr=""
    local totalNum = needLuck[SizeOfTable(needLuck)]
    local per=acPoint/totalNum*100
    local totalWidth,totalHeight
    if version == 1 then
        AddProgramTimer(cell,ccp(centerWidth+15,posY),11,12,percentStr,"acWsjkh_proBkg.jpg","acWsjkh_pro.jpg",13,1,1)
        local timerSpriteBg=cell:getChildByTag(13)
        timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

        totalWidth=timerSpriteBg:getContentSize().width
        totalHeight=timerSpriteBg:getContentSize().height
    else
        AddProgramTimer(cell,ccp(centerWidth+15,posY),11,12,percentStr,"acSnowman_barBg.png","acSnowman_bar.png",13,1,1)
        totalWidth=549
        totalHeight=26

        local timerSpriteBg=cell:getChildByTag(13)
        timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")
        timerSpriteBg:setScaleX(totalWidth/timerSpriteBg:getContentSize().width)
        timerSpriteBg:setScaleY(totalHeight/timerSpriteBg:getContentSize().height)
    end
    local timerSpriteLv=cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)

    -- 每一段进度值
    for k,v in pairs(needLuck) do
        local sx = v/totalNum*totalWidth
        local keDuLb=GetTTFLabel(v,22)
        keDuLb:setAnchorPoint(ccp(0.5,1))
        keDuLb:setPosition(sx,-10)
        timerSpriteLv:addChild(keDuLb,5)

        local flag=vo.giftrecord[k]
        local function clickBoxHandler(tag,object)  
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local function drawCallFun()
                local function callFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.snowman then
                        acSnowmanVoApi:updateData(sData.data.snowman) 
                        FormatItem2(sData.data.snowman.reward,true,true)
                        self:updateUI()
                    end
                end

                -- if playerVoApi:getPlayerAid()~=0 then
                    socketHelper:snowman_gift(tag,callFun)
                -- else
                -- end
            end

            local state=vo.giftrecord[tag] or 1
            local btnStr,btnCall
            if state==0 and vo.s>=vo.supportNeed[tag] then
                btnStr=getlocal("ac_anniversary2_btn_get")
                btnCall=drawCallFun
            else
                btnStr=getlocal("ok")
                btnCall=nil
            end

            local reward={vo.gift[tag].gift}
            local titleStr=getlocal("ac_snowman_lab3")
            local desStr=getlocal("activity_openyear_allreward_des")
            -- activity_openyear_baoxiang1
            local titleColor
            if k==1 then
                titleColor=G_ColorWhite
            elseif k==2 then
                titleColor=G_ColorGreen
            elseif k==3 then
                titleColor=G_ColorBlue
            elseif k==4 then
                titleColor=G_ColorPurple
            elseif k==5 then
                titleColor=G_ColorOrange
            end
            require "luascript/script/game/gamemodel/activity/acOpenyearVoApi"
            acOpenyearVoApi:showRewardKu(titleStr,self.layerNum+1,reward,desStr,titleColor,btnStr,btnCall)
        end

        local canDraw= (flag==0 and acPoint>=v)
        local boxSpStr
        if version == 1 then
            boxSpStr="acSnowman_gift2.png"
            if canDraw then
                boxSpStr="acSnowman_gift1.png"
            end
        else
            if flag == 1 then
                boxSpStr="ac_jtczyl_box"..k..k..".png"
            else
                boxSpStr="ac_jtczyl_box"..k..".png"
            end

            keDuLb:setPositionY(-20)
        end
        local boxSp=GetButtonItem(boxSpStr,boxSpStr,boxSpStr,clickBoxHandler,k,nil,0)
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        local boxBtn=CCMenu:createWithItem(boxSp)
        boxBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        boxBtn:setPosition(ccp(sx,12))
        timerSpriteLv:addChild(boxBtn,2)
        boxSp:setScale(0.8)

      if flag==1 then
        -- boxSp:setEnabled(false)
      elseif canDraw==true then
        local lightSp = CCSprite:createWithSpriteFrameName("AperturePhoto.png")
          lightSp:setPosition(sx,boxBtn:getPositionY())
          lightSp:setAnchorPoint(ccp(0.5,0.5))
          lightSp:setScale(0.6)
          timerSpriteLv:addChild(lightSp)

          local time = 0.5--0.07
          local rotate1=CCRotateTo:create(time, 180)
          local rotate2=CCRotateTo:create(time, 360)
          local acArr=CCArray:create()
          acArr:addObject(rotate1)
          acArr:addObject(rotate2)
          local seq=CCSequence:create(acArr)
          local repeatForever=CCRepeatForever:create(seq)
          lightSp:runAction(repeatForever)
        elseif flag==3 then
          local lbBg=LuaCCScale9Sprite:createWithSpriteFrameName("openYear_box_draw_bkg.png",CCRect(20, 20, 1, 1),function ()end)
          lbBg:setPosition(sx,totalHeight+45)
          timerSpriteLv:addChild(lbBg,4)
          lbBg:setScale(1.2)

          local gsize = 20
        if G_getCurChoseLanguage()~="cn" and G_getCurChoseLanguage()~="tw" then
            gsize = 16
            end
            if G_getCurChoseLanguage()=="in" then
                gsize = 13
            end

            local hasRewardLb=GetTTFLabel(getlocal("activity_hadReward"),gsize)
            hasRewardLb:setPosition(sx,totalHeight+45)
            timerSpriteLv:addChild(hasRewardLb,5)
      end
      
    end
end

function acSnowmanTab1:addMask()
    local function tfun()
        
    end
    local touchBkgSp = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),tfun)
    touchBkgSp:setTouchPriority(-(self.layerNum-1)*20-11)
    local rect=CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight)
    touchBkgSp:setContentSize(rect)
    touchBkgSp:setOpacity(0)
    touchBkgSp:setAnchorPoint(ccp(0,0))
    touchBkgSp:setPosition(ccp(0,0))
    self.touchBkgSp = touchBkgSp
    self.bgLayer:addChild(touchBkgSp,10)
end

function acSnowmanTab1:removeMask()
    if self.touchBkgSp then
        self.touchBkgSp:removeFromParentAndCleanup(true)
        self.touchBkgSp=nil
    end
    self:updateUI()
end

function acSnowmanTab1:initBtn()
    local vo=acSnowmanVoApi:getAcVo()
    local version = acSnowmanVoApi:getVersion()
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

    local heroInfoItem
    if version == 1 then
        heroInfoItem = GetButtonItem("acdsvr_history.png","acdsvr_history.png","acdsvr_history.png",callback,11,nil,nil)
        heroInfoItem:setScale(0.8)
    else
        heroInfoItem = GetButtonItem("ac_common_log2.png","ac_common_log2.png","ac_common_log2.png",callback,11,nil,nil)
    end
    heroInfoItem:setAnchorPoint(ccp(0.5,0.5))
    local heroMenu = CCMenu:createWithItem(heroInfoItem)
    heroMenu:setPosition(ccp(100,240))
    heroMenu:setTouchPriority(-(self.layerNum-1)*20-4)
    self.bgLayer:addChild(heroMenu)

    local lastLb2=GetTTFLabel(getlocal("activity_customLottery_RewardRecode"),G_getLS(20,18))
    lastLb2:setAnchorPoint(ccp(0.5,0.5))
    lastLb2:setPosition(ccp(heroMenu:getPositionX(),heroMenu:getPositionY()-50))
    self.bgLayer:addChild(lastLb2)

    --奖励展示
    local function showAward()
        G_showReward(vo.showList,self.layerNum,CCSizeMake(600,650),true,nil,"")
    end
    local awardBtn
    if version == 1 then 
        awardBtn=LuaCCSprite:createWithSpriteFrameName("giftBox.png",showAward)
        awardBtn:setScale(0.6)
    else
        awardBtn=LuaCCSprite:createWithSpriteFrameName("tacLottery_reward.png",showAward)
    end
    awardBtn:setAnchorPoint(ccp(0.5,0.5))
    awardBtn:setTouchPriority(-(self.layerNum-1)*20-3)
    awardBtn:setPosition(ccp(G_VisibleSizeWidth-100,240))
    self.bgLayer:addChild(awardBtn,2)

    local awardLb=GetTTFLabelWrap(getlocal("super_weapon_challenge_reward_preview"),G_getLS(20,18),CCSizeMake(160,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    awardLb:setAnchorPoint(ccp(0.5,0.5))
    awardLb:setPosition(ccp(awardBtn:getPositionX(),awardBtn:getPositionY()-50))
    self.bgLayer:addChild(awardLb,3)

    if version == 1 then
        lastLb2:setColor(ccc3(12,255,0))
        awardLb:setColor(ccc3(12,255,0))
    end

    local function gotoLottery(tag)
        local cost
        local num
        if tag==1 then
            cost = vo.cost1
            num = 1
        elseif tag==2 then
            cost = vo.cost2
            num=acSnowmanVoApi:getMul()
        else
            cost=0
            num=0
        end
        if cost>playerVoApi:getGems() and acSnowmanVoApi:isFree()==false then
            local function goToFun()
                -- self:daDian(5)--通过活动抽奖跳转充值的人数。（ac_shengdanxueren_4）
            end
            local function payFun()
                -- self:daDian(6)--点击直接抽奖钻石不足跳入充值界面且成功。（ac_saoleidazuozhan_6）
            end
            GemsNotEnoughDialog(nil,nil,cost-playerVoApi:getGems(),self.layerNum+1,cost,goToFun,payFun)
            return
        end
        local isFree = 1
        if acSnowmanVoApi:isFree()==false then
            isFree = 0
            -- self:daDian(4)--点击直接抽奖并成功次数。（ac_saoleidazuozhan_4）
        end

        local function getRawardCallback(fn,data)
            local function overFun(sData)
                local showReward={}
                if sData and sData.data and sData.data.snowman then
                    acSnowmanVoApi:updateData(sData.data.snowman)

                    if sData.data.snowman.reward then
                        showReward=sData.data.snowman.reward
                    end
                end
                
                if isFree==0 then
                    local playerGem=playerVoApi:getGems()
                    playerVoApi:setGems(playerGem-cost)
                end

                if sData and sData.data and sData.data.snowman then
                    if base.harmonyversion==1 and sData.data.snowman and sData.data.snowman.hReward then
                        local rd2=FormatItem(sData.data.snowman.hReward[1])
                        local rd=rd2[1]
                        -- G_addPlayerAward(rd.type,rd.key,rd.id,rd.num,nil,true)
                        -- G_showRewardTip(rd2,true)
                        table.insert(showReward,sData.data.snowman.hReward[1])
                    end
                   
                end
                FormatItem2(showReward,true,true)
                self:updateUI()
            end

            local ret,sData = base:checkServerData(data)
            if ret==true then
                if sData and sData.data and sData.data.snowman then
                    acSnowmanVoApi:updateData(sData.data.snowman)
                end
                self:playerEff(overFun,sData)   
            else
                self:removeMask() 
            end    
        end
        self:addMask()
        socketHelper:snowman_lottery(isFree,num,getRawardCallback)
    end

    --抽奖
    local function btnClick(tag,object)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime() -- 防止两个按钮同时被点击
        end
        PlayEffect(audioCfg.mouseClick)
        if version > 1 then
            local selfAlliance=allianceVoApi:getSelfAlliance()
            if selfAlliance and selfAlliance.aid then
                gotoLottery(tag)
            elseif acSnowmanVoApi:getTipFlag() == true then
                gotoLottery(tag)
            else
                acSnowmanVoApi:setTipFlag()
                local function sureFun( ... )
                    gotoLottery(tag)
                end 
                smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_snowman_noAllianceTip"),nil,self.layerNum+1)
            end
        else
            gotoLottery(tag)
        end
    end 

    local btnItem1
    if version == 1 then
        btnItem1=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,1,self.btnLab1,25,11)
    else
        btnItem1=GetButtonItem("common_bb_btn.png","common_bb_btnDown.png","common_bb_btnDown.png",btnClick,1,self.btnLab1,25,11)
    end
    btnItem1:setAnchorPoint(ccp(0.5,0))
    self.btnItem1=btnItem1
    local btn1=CCMenu:createWithItem(btnItem1);
    btn1:setTouchPriority(-(self.layerNum-1)*20-4);
    btn1:setPosition(ccp(G_VisibleSizeWidth/2-150,35))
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

    local btnItem2
    if version == 1 then
        btnItem2=GetButtonItem("BtnCancleSmall.png","BtnCancleSmall_Down.png","BtnCancleSmall.png",btnClick,2,self.btnLab2,25)
    else
        btnItem2=GetButtonItem("common_bb_btn.png","common_bb_btnDown.png","common_bb_btnDown.png",btnClick,2,self.btnLab2,25)
    end
    btnItem2:setAnchorPoint(ccp(0.5,0))
    self.btnItem2=btnItem2
    local btn2=CCMenu:createWithItem(btnItem2);
    btn2:setTouchPriority(-(self.layerNum-1)*20-4);
    btn2:setPosition(ccp(G_VisibleSizeWidth/2+150,35))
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

function acSnowmanTab1:recordHandler()
    local function callback(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then 
            if sData.data and sData.data.report ==nil or #sData.data.report ==0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("activity_huoxianmingjiang_log_tip0"),30)
                do return end
            end

            local record={}
            local reward
            local vo=acSnowmanVoApi:getAcVo()
            if sData.data.report then
                for k,v in pairs(sData.data.report) do
                    local desc=""

                    if v[3]==1 then
                        desc=getlocal("ac_snowman_history_lb1",{self.btnLab1, v[5]})
                    else
                        desc=getlocal("ac_snowman_history_lb1",{self.btnLab2, v[5]})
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
    socketHelper:snowman_getReportLog(callback)
end

function acSnowmanTab1:initShenHe()
    local mul=acSnowmanVoApi:getMul()
    local version = acSnowmanVoApi:getVersion()
    if base.harmonyversion==1 then
        local rewardData = G_getShenHeAward(acSnowmanVoApi.name)
        local reward = FormatItem(rewardData)[1]
        self.btnLab1=getlocal("sh_tactical__getBtn",{1})
        self.btnLab2=getlocal("sh_tactical__getBtn",{mul})
        if version == 1 then
            self.shenheLb=getlocal("sh_ac_snowman_desc",{reward.name})
        else
            self.shenheLb=getlocal("sh_ac_snowman_desc_v"..version,{reward.name})
        end

        local shenHedescLb=GetTTFLabel(self.shenheLb,22)
        shenHedescLb:setAnchorPoint(ccp(0.5,0))
        shenHedescLb:setPosition(ccp(G_VisibleSizeWidth*0.5,135))
        
        if version == 1 then
            shenHedescLb:setColor(G_ColorYellowPro)
        else
            shenHedescLb:setColor(ccc3(0,0,0))
        end
        self.shenHedescLb=shenHedescLb
        self.bgLayer:addChild(shenHedescLb,10)
        if version == 1 then
            self.tabStr = {"\n",getlocal("sh_ac_snowman_info4"),"\n",getlocal("sh_ac_snowman_info3"),"\n",getlocal("sh_ac_snowman_info2",{reward.name}),getlocal("sh_ac_snowman_info1",{reward.name}),"\n"}
        else
            self.tabStr = {"\n",getlocal("sh_ac_snowman_info4"),"\n",getlocal("sh_ac_snowman_info3_v"..version),"\n",getlocal("sh_ac_snowman_info2",{reward.name}),getlocal("sh_ac_snowman_info1",{reward.name}),"\n"}
        end
    else
        self.btnLab1=getlocal("ac_snowman_btnNew",{1})
        self.btnLab2=getlocal("ac_snowman_btnNew",{mul})
        self.shenheLb=""
        if version == 1 then
            self.tabStr = {getlocal("ac_snowman_info3"),getlocal("ac_snowman_info2"),getlocal("ac_snowman_info1"),"\n"}
        else
            self.tabStr = {getlocal("ac_snowman_info3_v"..version),getlocal("ac_snowman_info2"),getlocal("ac_snowman_info1"),"\n"}
        end
    end
end

function acSnowmanTab1:playerEff(callFun,data)
    local vo=acSnowmanVoApi:getAcVo()
    local version = acSnowmanVoApi:getVersion()
    local function callBack()
        if callFun then
            callFun(data)
        end
    end

    local function overCall()
        self:removeMask()
        callBack()
    end

    local function diaoFun(idxTb,delay,rcallFun)
        for i=1,3 do
            self.snowmanTb[i]:setPosition(ccp(self.snowmanTb[i]:getPositionX(),2000))
        end
        local sy1Tb
        local sy2Tb
        local sy3Tb
        local spIdx1=idxTb[1]
        local spIdx2=idxTb[2]
        local spIdx3=idxTb[3]
        local sp1 = self.snowmanTb[spIdx1]
        local sp2 = self.snowmanTb[spIdx2]
        local sp3 = self.snowmanTb[spIdx3]
        local sx1,sx2,sx3,sy1,sy2,sy3
        local addSy=50
        if G_isIphone5()==true or G_isIphoneX() == true then
            addSy=10
        end
        if version == 1 then
            -- posTb={ccp(303,461.5),ccp(308.5,342.5),ccp(299.5,218.5)}

            sy1Tb={ccp(303,461.5),ccp(303,342.5),ccp(303,208.5)}
            sy2Tb={ccp(308.5,461.5),ccp(308.5,342.5),ccp(308.5,218.5)}
            sy3Tb={ccp(299.5,461.5),ccp(299.5,342.5),ccp(299.5,218.5)}
            
            local spPosTb={sy1Tb,sy2Tb,sy3Tb}
            

            sx1 = spPosTb[spIdx1][3].x+20
            sx2 = spPosTb[spIdx1][2].x+20
            sx3 = spPosTb[spIdx1][1].x+20
            sy1 = spPosTb[spIdx1][3].y-addSy
            sy2 = spPosTb[spIdx2][2].y-addSy
            sy3 = spPosTb[spIdx3][1].y-addSy

        else
            local centerX,centerY = 260,370
             -- posTb={ccp(centerX+3,centerY+53),ccp(centerX,centerY),ccp(centerX+33,centerY-119)}
            -- sy1Tb={ccp(centerX+3,centerY+53),ccp(centerX+3,centerY),ccp(centerX+3,centerY-119)}--1 放到下中上三个位置的坐标
            -- sy2Tb={ccp(centerX,centerY+53),ccp(centerX,centerY),ccp(centerX,centerY-119)} -- 2 放到下中上三个位置的坐标
            -- sy3Tb={ccp(centerX+33,centerY+53),ccp(centerX+33,centerY),ccp(centerX+33,centerY-119)}--3放到下中上三个位置的坐标
            sy1Tb={ccp(centerX+3,centerY+53),ccp(centerX+3,centerY-40),ccp(centerX+3,centerY-119)}--1 放到上中下三个位置的坐标
            sy2Tb={ccp(centerX,centerY+130),ccp(centerX,centerY),ccp(centerX,centerY-100)} -- 2 放到上中下三个位置的坐标
            sy3Tb={ccp(centerX+33,centerY+100),ccp(centerX+33,centerY),ccp(centerX+33,centerY-119)}--3放到上中下三个位置的坐标

            local spPosTb={sy1Tb,sy2Tb,sy3Tb}
            
            sx1 = spPosTb[spIdx1][3].x+20
            sx2 = spPosTb[spIdx2][2].x+20
            sx3 = spPosTb[spIdx3][1].x+20
            sy1 = spPosTb[spIdx1][3].y-addSy
            sy2 = spPosTb[spIdx2][2].y-addSy
            sy3 = spPosTb[spIdx3][1].y-addSy
        end
        
        local parentSp=sp1:getParent()
        parentSp:reorderChild(sp1,1)
        parentSp:reorderChild(sp2,2)
        parentSp:reorderChild(sp3,3)

        local function downFun1()
            local function downFun2()
                local function downFun3()
                    rcallFun()
                end
                local callFunc3 = CCCallFunc:create(downFun3)
                local moveTo3 = CCMoveTo:create(delay,ccp(sx3,sy3))
                local delay3 = CCDelayTime:create(0.5)
                local acArr3 = CCArray:create()
                acArr3:addObject(moveTo3)
                acArr3:addObject(delay3)
                acArr3:addObject(callFunc3)
                local seq3 = CCSequence:create(acArr3)
                sp3:runAction(seq3)
            end
            local callFunc2 = CCCallFunc:create(downFun2)
            local moveTo2 = CCMoveTo:create(delay,ccp(sx2,sy2))
            local acArr2 = CCArray:create()
            acArr2:addObject(moveTo2)
            acArr2:addObject(callFunc2)
            local seq2 = CCSequence:create(acArr2)
            sp2:runAction(seq2)
        end
        local callFunc1 = CCCallFunc:create(downFun1)
        local moveTo1 = CCMoveTo:create(delay,ccp(sx1,sy1))
        local acArr1 = CCArray:create()
        acArr1:addObject(moveTo1)
        acArr1:addObject(callFunc1)
        local seq1 = CCSequence:create(acArr1)
        sp1:runAction(seq1)
        
    end

    local function xunFun()
        local len=SizeOfTable(vo.manTb)
        if len>1 then
            if self.effIdx<len then
                self.effIdx=self.effIdx+1
                diaoFun(vo.manTb[self.effIdx],0.1,xunFun)
            else
                overCall()
            end
        else
            diaoFun(vo.manTb[1],0.2,overCall)
        end
    end

    self.effIdx=0
    xunFun()
end

function acSnowmanTab1:updateUI()
    local vo = acSnowmanVoApi:getAcVo()
    local acVo = acSnowmanVoApi:getAcVo()
    if acVo ~= nil then
        if activityVoApi:isStart(acVo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
          if self ~= nil then
            self:close()
          end
        else
            local version = acSnowmanVoApi:getVersion()
            if self.btnItem1 then
                if acSnowmanVoApi:isFree()==true then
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

                local addSy=50
                if G_isIphone5()==true or G_isIphoneX() == true then
                    addSy=10
                end
                local posTb
                if version == 1 then
                    posTb={ccp(303,461.5),ccp(308.5,342.5),ccp(299.5,218.5)}
                else
                    local centerX,centerY = 260,370
                    posTb={ccp(centerX+3,centerY+53),ccp(centerX,centerY),ccp(centerX+33,centerY-119)}--1 2 3
                    -- local sy1Tb={ccp(centerX+3,centerY+53),ccp(centerX+3,centerY-40),ccp(centerX+3,centerY-119)}--1 放到上中下三个位置的坐标
                    -- local sy2Tb={ccp(centerX,centerY+130),ccp(centerX,centerY),ccp(centerX,centerY-100)} -- 2 放到上中下三个位置的坐标
                    -- local sy3Tb={ccp(centerX+33,centerY+100),ccp(centerX+33,centerY),ccp(centerX+33,centerY-119)}--3放到上中下三个位置的坐标

                    -- local spPosTb={sy1Tb,sy2Tb,sy3Tb}
                    -- --下中上 1,2,3-1,3,2-2,3,1-2,1,3-3,1,2-3,2,1
                    -- local spIdx1,spIdx2,spIdx3=1,3,2
                    -- local sx1 = spPosTb[spIdx1][3].x+20
                    -- local sx2 = spPosTb[spIdx2][2].x+20
                    -- local sx3 = spPosTb[spIdx3][1].x+20

                    -- local sy1 = spPosTb[spIdx1][3].y-addSy
                    -- local sy2 = spPosTb[spIdx2][2].y-addSy
                    -- local sy3 = spPosTb[spIdx3][1].y-addSy


                    -- local sp1 = self.snowmanTb[spIdx1]
                    -- local sp2 = self.snowmanTb[spIdx2]
                    -- local sp3 = self.snowmanTb[spIdx3]
                    -- sp1:setPosition(sx1,sy1)
                    -- sp2:setPosition(sx2,sy2)
                    -- sp3:setPosition(sx3,sy3)
                    -- local parentSp=sp1:getParent()
                    -- parentSp:reorderChild(sp1,1)
                    -- parentSp:reorderChild(sp2,2)
                    -- parentSp:reorderChild(sp3,3)
                end
                for i=1,3 do
                    local sp=self.snowmanTb[i]
                    sp:setPosition(ccp(posTb[i].x+20,posTb[i].y-addSy))
                    sp:getParent():reorderChild(sp,4-i)
                end
            end
            if self.tv then
                local recordPoint = self.tv:getRecordPoint()
                self.tv:reloadData()
                self.tv:recoverToRecordPoint(recordPoint)
            end
        end
    end
end

function acSnowmanTab1:dispose()
    G_removeFlickerPlist()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end

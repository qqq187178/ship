acThanksgivingDialog=commonDialog:new()

function acThanksgivingDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    self.lastTime = 0

    self.boxSpTb={}
    self.lightEffTb={}
    self.lightSpTb={}
    self.lbBgTb={}
    self.hasRewardLbTb={}
    self.isReq=false
    return nc
end

-- function acThanksgivingDialog:doUserHandler()
--     self:showActivityBg(100)
--     -- self:initShenHe()
-- end

function acThanksgivingDialog:initTableView()
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
  local bkg =CCSprite:create("public/acThanksgivingBkg.jpg")
  CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
  CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)  
  bkg:setAnchorPoint(ccp(0.5,1))
  bkg:setScaleY((G_VisibleSizeHeight-100)/bkg:getContentSize().height)
  bkg:setPosition(G_VisibleSizeWidth/2,G_VisibleSizeHeight-80)
  self.bgLayer:addChild(bkg)

  -- local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 10, 10),function()end)
  -- labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,180))
  -- labBkg:setAnchorPoint(ccp(0,1))
  -- labBkg:setPosition(ccp(20,G_VisibleSizeHeight-90))
  -- self.bgLayer:addChild(labBkg)

  local function showInfo()
    local tabColor={nil,nil,nil,nil,nil}
    PlayEffect(audioCfg.mouseClick)
    local td=smallDialog:new()
    local tabStr={"\n",getlocal("ac_thanksgiving_info3"),"\n",getlocal("ac_thanksgiving_info2"),"\n",getlocal("ac_thanksgiving_info1")}
    local dialog=td:init("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,tabStr,25,tabColor,nil,nil,true)
    sceneGame:addChild(dialog,self.layerNum+1)
  end
  local menuItemDesc=GetButtonItem("BtnInfor.png","BtnInfor_Down.png","BtnInfor_Down.png",showInfo,nil,nil,0)
  menuItemDesc:setScale(0.9)
  local menuDesc=CCMenu:createWithItem(menuItemDesc)
  menuDesc:setTouchPriority(-(self.layerNum-1)*20-2)
  menuDesc:setPosition(ccp(G_VisibleSizeWidth-70, G_VisibleSizeHeight-120))
  self.bgLayer:addChild(menuDesc)

  local titileH = G_VisibleSizeHeight - 90
  local timeTime = GetTTFLabel(getlocal("activity_timeLabel"),25)
  timeTime:setAnchorPoint(ccp(0,1))
  timeTime:setColor(G_ColorYellowPro)
  timeTime:setPosition(ccp(300, titileH - 25))
  self.bgLayer:addChild(timeTime,3)
  local vo = acThanksgivingVoApi:getAcVo()
  if vo then
      local timeStr=activityVoApi:getActivityTimeStr(vo.st,vo.acEt)
      self.timeLb=GetTTFLabel(timeStr,25)
      self.timeLb:setAnchorPoint(ccp(0,1))
      self.timeLb:setPosition(timeTime:getPositionX(), titileH - 55)
      self.bgLayer:addChild(self.timeLb,3)
      self.timeLb:setColor(G_ColorYellowPro)
  end

  local desLabel = G_LabelTableView(CCSizeMake(300,120),getlocal("ac_thanksgiving_desc"),22,kCCTextAlignmentLeft)
  desLabel:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
  desLabel:setMaxDisToBottomOrTop(70)
  desLabel:setAnchorPoint(ccp(0,1))
  desLabel:setPosition(ccp(300, titileH-220))
  self.bgLayer:addChild(desLabel,5)

  local function callBack(...)
    return self:eventHandler(...)
  end
  local hd= LuaEventHandler:createHandler(callBack)
  self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_VisibleSizeWidth,G_VisibleSizeHeight-350),nil)
  self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
  self.tv:setAnchorPoint(ccp(0,0))
  self.tv:setPosition(ccp(0,25))
  self.tv:setMaxDisToBottomOrTop(120)
  self.bgLayer:addChild(self.tv)

  self:update()
end

function acThanksgivingDialog:tick()
    local vo=acThanksgivingVoApi:getAcVo()
    if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
        if self then
            self:close()
            do return end
        end
    end
end

function acThanksgivingDialog:eventHandler(handler,fn,idx,cel)
  if fn=="numberOfCellsInTableView" then
    return 1
  elseif fn=="tableCellSizeForIndex" then
    return  CCSizeMake(G_VisibleSizeWidth-40,900)
  elseif fn=="tableCellAtIndex" then
    local cell=CCTableViewCell:new()
    cell:autorelease()

    -- local backSprie=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20,20,10,10),function () end)
    -- backSprie:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,G_VisibleSizeHeight-160))
    -- backSprie:setPosition(ccp((G_VisibleSizeWidth)/2,(G_VisibleSizeHeight-160)*0.5))
    -- backSprie:setTouchPriority(-(self.layerNum-1)*20-1)
    -- cell:addChild(backSprie)

    local sy=self:initBottom(cell)
    sy=self:initMid(cell,sy)

    sy=sy+250
    self:initProgress(cell,sy)
    return cell
  elseif fn=="ccTouchBegan" then
    self.isMoved=false
    return true
  elseif fn=="ccTouchMoved" then
    self.isMoved=true
  elseif fn=="ccTouchEnded"  then
  end
end

function acThanksgivingDialog:initBottom(cell)
    local ceH=160
    local vo=acThanksgivingVoApi:getAcVo()
    local function clkHandler(tag,object)
        if vo["payDrawNum"..tag]>0 then
            local function callFun(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.thanksgiving then
                    acThanksgivingVoApi:updata(sData.data.thanksgiving) 
                    FormatItem2(sData.data.thanksgiving.reward,true,true)
                    self:updateUI()
                end
            end
            socketHelper:thanksgiving_pay(callFun,tag,vo["payDrawNum"..tag])
        else
            vipVoApi:showRechargeDialog(self.layerNum+1)
        end
    end
    for i=1,2 do
        local sy=ceH*3-ceH*i

        local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("speedupDiscItemBg.png",CCRect(40, 70, 10, 10),function()end)
        bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,ceH-10))
        bkg:setAnchorPoint(ccp(0,1))
        bkg:setPosition(ccp(20,sy))
        cell:addChild(bkg)

        local maxNum=vo.rechargeNum[i]
        local curNum=vo.curRechargeNum%maxNum
        local rlbstr=""
        if i==1 then
            rlbstr=getlocal("ac_thanksgiving_lab1",{maxNum})
        else
            rlbstr=getlocal("ac_thanksgiving_lab2",{curNum,maxNum})
        end
        local resourceLb=GetTTFLabelWrap(rlbstr,22,CCSizeMake(500,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
        resourceLb:setAnchorPoint(ccp(0,1))
        resourceLb:setColor(ccc3(229,223,136))
        resourceLb:setPosition(ccp(20,ceH-20))
        bkg:addChild(resourceLb)

        local award = FormatItem(vo["recharge"..i],true,true)
        for k,v in pairs(award) do
            local icon,iconScale=G_getItemIcon(v,80,true,self.layerNum+1)
            icon:setTouchPriority(-(self.layerNum-1)*20-2)
            icon:setAnchorPoint(ccp(0,0))
            icon:setPosition(30+(k-1)*90,10)
            bkg:addChild(icon)
            local numLb=GetTTFLabel("x"..FormatNumber(v.num),25/iconScale)
            numLb:setAnchorPoint(ccp(1,0))
            numLb:setPosition(icon:getContentSize().width-5,5)
            icon:addChild(numLb)
        end

        local btnStr=getlocal("recharge")
        local darwNum=vo["payDrawNum"..i]
        if darwNum and darwNum>0 then
            btnStr=getlocal("superEquipLimit_tab1_drawBtn")

            local drawLb=GetTTFLabel(getlocal("ac_allianceshare_lab4",{darwNum}),20)
            drawLb:setPosition(ccp(G_VisibleSizeWidth-125,ceH*0.5+30))
            bkg:addChild(drawLb,5)
        end
        local buyItem=GetButtonItem("BtnRechargeSmall.png","BtnRechargeSmall_Down.png","BtnRechargeSmall_Down.png",clkHandler,i,btnStr,25)
        buyItem:setScale(0.8)
        buyItem:setAnchorPoint(ccp(0.5,0.5))
        local buyBtn = CCMenu:createWithItem(buyItem)
        buyBtn:setPosition(ccp(G_VisibleSizeWidth-125,ceH*0.5-20))
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        bkg:addChild(buyBtn)
    end
    return ceH*2+20
end

function acThanksgivingDialog:initMid(cell,sy2)
    local vo=acThanksgivingVoApi:getAcVo()
    local ceH=150
    for i=1,2 do
        local rd=FormatItem(vo["exchange"..i],true,true)
        local rd1=rd[1]
        local rd2=rd[2]
        local sy=sy2+ceH*3-ceH*i

        local bkg=LuaCCScale9Sprite:createWithSpriteFrameName("acTopBkg.png",CCRect(20, 20, 10, 10),function()end)
        bkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-40,ceH))
        bkg:setAnchorPoint(ccp(0,1))
        bkg:setOpacity(0)
        bkg:setPosition(ccp(20,sy))
        cell:addChild(bkg)
        local bkgW=bkg:getContentSize().width
        local bkgH=bkg:getContentSize().height

        local picIcon=G_getItemIcon(rd1,80,true,self.layerNum,function()end)
        picIcon:setAnchorPoint(ccp(0.5,0.5))
        picIcon:setTouchPriority(-(self.layerNum-1) * 20 - 2)
        picIcon:setPosition(ccp(50, bkgH*0.5))
        bkg:addChild(picIcon,1)
        local iconLabel = GetTTFLabel(vo.a1.."/"..rd1.num,25)
        iconLabel:setAnchorPoint(ccp(1,0))
        iconLabel:setPosition(ccp(picIcon:getContentSize().width-4,4))
        picIcon:addChild(iconLabel,1)

        local plusSp = LuaCCSprite:createWithSpriteFrameName("acWqyf_plus.png",function()end)
        plusSp:setAnchorPoint(ccp(0.5,0.5))
        plusSp:setScale(0.8)
        plusSp:setPosition(picIcon:getPositionX()+picIcon:getContentSize().width-20,bkgH*0.5)
        bkg:addChild(plusSp)

        local picIcon2 =G_getItemIcon(rd2,80,true,self.layerNum,function()end)
        picIcon2:setAnchorPoint(ccp(0.5,0.5))
        picIcon2:setTouchPriority(-(self.layerNum-1) * 20 - 2)
        picIcon2:setPosition(ccp(plusSp:getPositionX()+plusSp:getContentSize().width+10, bkgH*0.5))
        bkg:addChild(picIcon2,1)
        local iconLabel2 = GetTTFLabel(vo["a"..(i+1)].."/"..rd2.num,25)
        iconLabel2:setAnchorPoint(ccp(1,0))
        iconLabel2:setPosition(ccp(picIcon2:getContentSize().width-4,4))
        picIcon2:addChild(iconLabel2,1)
        -- iconLabel2:setScale(1/25)

        local dengSp = LuaCCSprite:createWithSpriteFrameName("acWqyf_deng.png",function()end)
        dengSp:setAnchorPoint(ccp(0.5,0.5))
        dengSp:setScale(0.8)
        dengSp:setPosition(picIcon2:getPositionX()+picIcon2:getContentSize().width-20,bkgH*0.5)
        bkg:addChild(dengSp)

        local function showInfoHandler(hd,fn,idx)
            G_showReward(vo.poolTb[idx],self.layerNum+1,CCSizeMake(600,550),true)
        end
        local picIcon3,scale3 = LuaCCSprite:createWithSpriteFrameName("actksgiving_icon2.png",showInfoHandler)
        picIcon3:setAnchorPoint(ccp(0.5,0.5))
        picIcon3:setTag(i)
        picIcon3:setScale(0.8)
        picIcon3:setTouchPriority(-(self.layerNum-1) * 20 - 2)
        picIcon3:setPosition(ccp(dengSp:getPositionX()+dengSp:getContentSize().width+10, bkgH*0.5))
        bkg:addChild(picIcon3,1)

        -- local descLb2 =GetTTFLabel(getlocal("ac_wqyf_lab3",{vo["cn"..i],}),25)
        -- descLb2:setAnchorPoint(ccp(0,0))
        -- descLb2:setPosition(20, 10)
        -- descLb2:setColor(ccc3(112,148,163))
        -- bkg:addChild(descLb2,2)

        local function buyHandler(tag,object)
          if self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
              if G_checkClickEnable()==false then
                  do
                      return
                  end
              else
                  base.setWaitTime=G_getCurDeviceMillTime()
              end

              local function callBack(fn,data)
                  local ret,sData = base:checkServerData(data)
                  if ret==true then
                      local reward={}
                      if sData and sData.data then
                          if sData.data.thanksgiving then
                            acThanksgivingVoApi:updata(sData.data.thanksgiving)
                            FormatItem2(sData.data.thanksgiving.reward,true,true)
                          end
                      end
                      self:updateUI()
                  end
              end
              local canDuiNum_a1=math.floor(vo.a1/rd1.num)
              local canDuiNum_b1=math.floor(vo["a"..(tag+1)]/rd2.num)
              local canDuiNum=math.min(canDuiNum_a1,canDuiNum_b1)
              socketHelper:thanksgiving_exchange(callBack,tag,canDuiNum) 
          end
        end
        local buyItem=GetButtonItem("BtnOkSmall.png","BtnOkSmall_Down.png","BtnOkSmall.png",buyHandler,i,getlocal("activity_loversDay_tab2"),25)
        buyItem:setScale(0.8)
        local buyBtn=CCMenu:createWithItem(buyItem);
        buyBtn:setTouchPriority(-(self.layerNum-1)*20-2);
        buyBtn:setAnchorPoint(ccp(1,0.5))
        buyBtn:setPosition(ccp(bkgW-90,bkgH*0.5))
        bkg:addChild(buyBtn)

        local canDuiNum_a1=math.floor(vo.a1/rd1.num)
        local canDuiNum_b1=math.floor(vo["a"..(i+1)]/rd2.num)
        local canDuiNum=math.min(canDuiNum_a1,canDuiNum_b1)
        if canDuiNum>0 then
          buyItem:setEnabled(true)
        else
          buyItem:setEnabled(false)
        end
    end
    return sy2+ceH*2
end

function acThanksgivingDialog:initProgress(cell,cellH)
    CCSpriteFrameCache:sharedSpriteFrameCache():addSpriteFramesWithFile("public/daily_task_image_2016.plist")
    local posY=cellH-60
    if G_isIphone5()==false and G_isIphoneX()==false then
        posY=posY+10
    end
    local vo=acThanksgivingVoApi:getAcVo()
    local barWidth=450
    local needLuck=vo.supportNeed
    local centerWidth=(G_VisibleSizeWidth-60)/2
    local acPoint=vo.eatNum

    local percentStr=""
    local totalNum = needLuck[SizeOfTable(needLuck)]
    local per=acPoint/totalNum*100
    AddProgramTimer(cell,ccp(centerWidth+15,posY),11,12,percentStr,"acWsjkh_proBkg.jpg","acWsjkh_pro.jpg",13,1,1)
    local timerSpriteLv=cell:getChildByTag(11)
    timerSpriteLv=tolua.cast(timerSpriteLv,"CCProgressTimer")
    timerSpriteLv:setPercentage(per)
    local timerSpriteBg=cell:getChildByTag(13)
    timerSpriteBg=tolua.cast(timerSpriteBg,"CCSprite")

    local totalWidth=timerSpriteBg:getContentSize().width
    local totalHeight=timerSpriteBg:getContentSize().height

    local eatLab = GetTTFLabel(getlocal("ac_thanksgiving_lab4",{vo.eatNum}),25)
    eatLab:setAnchorPoint(ccp(0,0))
    eatLab:setPosition(ccp(30,posY+30))
    cell:addChild(eatLab)

    local lkW=120
    if G_isLongLanguage()==true then
        lkW=150
    end
    local labBkg=LuaCCScale9Sprite:createWithSpriteFrameName("actksgiving_labBkg.png",CCRect(20, 20, 10, 10),function()end)
    labBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth-60,lkW))
    labBkg:setAnchorPoint(ccp(0,0.5))
    labBkg:setPosition(ccp(30,posY-130))
    cell:addChild(labBkg)

    local descSize=22
    if G_isLongLanguage() then
        descSize=18
    end
    local descLab=GetTTFLabelWrap(getlocal("ac_thanksgiving_lab3"),descSize,CCSizeMake(labBkg:getContentSize().width-20,0),kCCTextAlignmentLeft,kCCVerticalTextAlignmentCenter)
    descLab:setAnchorPoint(ccp(0.5,0.5))
    descLab:setPosition(ccp(labBkg:getContentSize().width*0.5,labBkg:getContentSize().height*0.5))
    descLab:setColor(ccc3(34,182,231))
    labBkg:addChild(descLab)

    -- 每一段进度值
    for k,v in pairs(needLuck) do
        local sx = v/totalNum*totalWidth
        local keDuLb=GetTTFLabel(v,22)
        keDuLb:setAnchorPoint(ccp(0.5,1))
        keDuLb:setPosition(sx,-10)
        timerSpriteLv:addChild(keDuLb)

        local flag=vo.boxStateTb[k]
        local function clickBoxHandler(tag,object)  
            if G_checkClickEnable()==false then
                do return end
            else
                base.setWaitTime=G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)

            local state=vo.boxStateTb[tag] or 1
            if state==0 and vo.eatNum>=vo.supportNeed[tag] then
                local function callFun(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.thanksgiving then
                        acThanksgivingVoApi:updata(sData.data.thanksgiving) 
                        FormatItem2(sData.data.thanksgiving.reward,true,true)
                        self:updateUI()
                    end
                end
                socketHelper:thanksgiving_gift(callFun,tag)
            else
                local reward={vo.gift[tag].gift}
                local titleStr=getlocal("activity_openyear_baoxiang" .. k)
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
                acOpenyearVoApi:showRewardKu(titleStr,self.layerNum+1,reward,desStr,titleColor)
            end
        end

        local boxSpStr="daily_active_box_"..k..".png"
        local boxSp=GetButtonItem(boxSpStr,boxSpStr,boxSpStr,clickBoxHandler,k,nil,0)
        boxSp:setAnchorPoint(ccp(0.5,0.5))
        local boxBtn=CCMenu:createWithItem(boxSp)
        boxBtn:setTouchPriority(-(self.layerNum-1)*20-2)
        boxBtn:setPosition(ccp(sx,12))
        timerSpriteLv:addChild(boxBtn,2)
        boxSp:setScale(0.8)

      local canDraw= flag==0 and acPoint>=v
      if flag==1 then
        -- boxSp:setEnabled(false)
      elseif canDraw==true then
        local lightSp = CCSprite:createWithSpriteFrameName("acWsjkh_box_bkg.png")
          lightSp:setPosition(sx,boxBtn:getPositionY())
          lightSp:setAnchorPoint(ccp(0.5,0.5))
          lightSp:setScale(0.8)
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

function acThanksgivingDialog:update()
    local function callFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.thanksgiving then
            self.isReq=false
            acThanksgivingVoApi:updata(sData.data.thanksgiving) 
            self:updateUI()
        end
    end
    if self.isReq==false then
        self.isReq=true
        socketHelper:thanksgiving_init(callFun)
    end
end

function acThanksgivingDialog:updateUI()
    local recordPoint = self.tv:getRecordPoint()
    self.tv:reloadData()
    self.tv:recoverToRecordPoint(recordPoint)
end

function acThanksgivingDialog:dispose()
  self=nil
end





